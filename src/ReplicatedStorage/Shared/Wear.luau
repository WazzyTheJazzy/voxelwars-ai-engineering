--!strict
--[[
	Wear
	====
	One way to put a kit hat, cape or outfit and a drop trail on a rig (architecture-wardrobe.md section 2, 2a; Slice
	10). The server's CosmeticService wears through it while Theme.KitArt is on, and the dressing room's clone wears
	through it on the client, so the two always sit the same. With the switch off nothing here is reached:
	CosmeticService runs its own older code. Pure apart from the instances it is handed: it never yields and never
	throws (the Studio-only override below asserts Studio, as KitAssets._SetEnabled does).
	  Enabled()                     KitAssets.Enabled(), the Release 2 switch (server and client)
	  WornName(slot)                Head -> Meta.Character.HatName, Cape -> "Cosmetic_Cape", Outfit -> "Cosmetic_Outfit"
	  Template(id)                  the Assets.Wearables kit Model for id (PrimaryPart Handle, KitKey == id), or nil
	  OutfitShows(id, opts?)        whether an Outfit row shows (amendment A3, Slice 10 decision 13): in the hub and
	                                the dressing room always; in a match per Theme.KitArt.OutfitInMatch (or the
	                                override): "OwnClass" only when opts.ClassId is the row's ClassId, "Any", "Never"
	  Attach(character, slot, id, opts?)  clone, place, weld and parent it, named WornName(slot); nil (nothing added)
	                                with no template, no anchor part, an unknown slot or an outfit OutfitShows hides.
	                                The caller removes first
	  Remove(character, slot)       destroys what is worn there (its motors go with its parts); the count
	  AttachTrail(character, id)    the drop trail exactly as CosmeticService builds it; nil without a row or a root.
	                                Slice 11 (decision 8): while Shared.CosFx has the row's DropTrail template (the
	                                switch on), its TrailA and TrailB are cloned onto the root as the two trail
	                                attachments (their Positions, the rarity's width, kept) and its Trail between them,
	                                named as below; its Stream is never cloned here (Controllers.CosmeticFx's). With no
	                                template, today's flat ribbon from Theme.Wardrobe.Wear.Trail and the row's colours
	  RemoveTrail(character)        the trail and its two root attachments; the count
	  Worn(character)               slot -> what is worn there, in the anchor part's space (C133 Parity), and Trail
	                                (its two colours, Width: the gap between its attachments, and Texture);
	                                a cape's Hinges (its CapeRow motors) and a hat's Spin (its HatSpin motor)
	  Validate()                    the rows Attach and the client's cape and Mythic loops depend on, as problems (and,
	                                R2-S10-FEEL, Theme.Cutscene.Effects.Stands, the reveal stands' rows)
	Studio only: _SetOutfitInMatch(rule?) ("OwnClass" | "Any" | "Never"; nil = the Theme row; this VM only).
	Placement is attachModel's kit branch from 8a: a hat's Handle at head * AttachOffset (else Seats.Head) with every part
	welded to the head; a cape's Handle on the CapeJoint Motor6D with the rest welded to it; an outfit's Handle welded to
	the Torso at its rest centre, and every part moved to and welded on the limb its KitPart attribute names.
	Slice 10, with Options.Sway ~= false (decisions 10 and 11): a cape's Collar and Collar_Glow stay welded to the
	Handle, and Row1..Row5 hang on Motor6Ds CapeRow1..5, each from the row above (Row1: the Collar), with C0 and C1
	from the hinge's world frame (Handle * CapeJointC1 * KitHinge); each RowN_Glow is welded to its row. The first row
	with no part or no KitHinge, and every row after it, is welded to the Handle. A hat's Spin part with its axis,
	pivot and turn time turns on a Motor6D HatSpin from the head. Sway = false keeps both rigid. HidePieces destroys
	the outfit slots it names, with their glows (8c's armor hook; Slice 10 passes nil). SkipSlots is reserved.
]]

local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))

local META = Config.Meta
local COS = META.Cosmetics
local KIT = Theme.KitArt
local ATTR = KIT.Attributes
local PARTS = KIT.Parts
local JOINTS = KIT.Joints
local RIG = Config.Character.Rig
local WEAR = Theme.Wardrobe.Wear
local TRAIL = WEAR.Trail
local ANIM = Config.Anim
local CAPE_JOINT = ANIM.CapeJointName
local ROOT_NAME = "HumanoidRootPart"
local TORSO_NAME = "Torso"
local TORSO_FALLBACK = "UpperTorso"
local WORN_NAMES: { [string]: string } = {
	Head = META.Character.HatName,
	Cape = WEAR.CapeName,
	Outfit = WEAR.OutfitName,
}
local SLOT_ORDER = { "Head", "Cape", "Outfit" }
-- A Slice 11 DropTrail template's KitSlot and its two ribbon attachments (the Template contract, world/43f).
local TRAIL_SLOT = "DropTrail"
local TEMPLATE_A, TEMPLATE_B = "TrailA", "TrailB"
local LIMB_NAMES = { "Torso", "Head", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
-- Options.Context values, and the Theme.KitArt.OutfitInMatch rules (Slice 10 decision 13).
local CONTEXT_HUB = "Hub"
local CONTEXT_MATCH = "Match"
local CONTEXT_ROOM = "Room"
local RULE_OWN_CLASS = "OwnClass"
local RULE_ANY = "Any"
local RULE_NEVER = "Never"
local OUTFIT_RULES: { [string]: boolean } =
	{ [RULE_OWN_CLASS] = true, [RULE_ANY] = true, [RULE_NEVER] = true }
-- The Config.Anim.KitCape rows the client's hinged cape reads (Slice 10 decision 10).
local KIT_CAPE_FIELDS = {
	"HemRestDeg",
	"HemWalkDeg",
	"HemRunDeg",
	"Exponent",
	"PeakSeconds",
	"Overshoot",
	"MaxHz",
	"RangeStuds",
	"LowEndRate",
	"IdleDeg",
	"IdleSeconds",
}
-- The Theme.KitArt.Attributes rows the Slice 10 templates carry.
local KIT_ATTRIBUTE_FIELDS = { "Hinge", "Mesh", "SpinAxis", "SpinPivot", "SpinSeconds" }

export type Options = {
	Context: string?, -- "Hub" (nil = Hub) | "Match" | "Room"
	ClassId: string?, -- Match: the class this life plays (room preview: its match look); nil = a mode without classes
	SkipSlots: { [string]: boolean }?, -- reserved, unused by Slice 10
	HidePieces: { [string]: boolean }?, -- 8c: the outfit slots armor covers ("Torso", "LegL", "LegR"); Slice 10: nil
	Sway: boolean?, -- default true: a cape's rows hinge and a hat's Spin turns; false = rigid (the C152 controls)
}
export type WornInfo = {
	Id: string,
	KitKey: string?,
	Anchor: string,
	Handle: CFrame, -- in the anchor part's space
	Parts: number,
	Joint: { C0: CFrame, C1: CFrame }?,
	Color: string?, -- the trail's two colours
	Width: number?, -- the trail: studs between its two attachments (Slice 11)
	Texture: string?, -- the trail's Texture ("" for the flat ribbon)
	Hinges: number?, -- a cape: its CapeRow motors
	Spin: boolean?, -- a hat: whether its Spin turns on a HatSpin motor
}

local Wear = {}

local outfitInMatch: string? = nil -- the Studio-only override of Theme.KitArt.OutfitInMatch

local function anchorPart(character: Model, name: string): BasePart?
	local part = character:FindFirstChild(name)
	if name == TORSO_NAME and not (part and part:IsA("BasePart")) then
		part = character:FindFirstChild(TORSO_FALLBACK)
	end
	return if part and part:IsA("BasePart") then part else nil
end

local function childPart(model: Model, name: string): BasePart?
	local part = model:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

local function prepare(part: BasePart)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
end

local function weldTo(part: BasePart, anchor: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = anchor
	weld.Part1 = part
	weld.Parent = part
end

local function capeJoint(torso: BasePart, handle: BasePart)
	local motor = Instance.new("Motor6D")
	motor.Name = CAPE_JOINT
	motor.Part0 = torso
	motor.Part1 = handle
	motor.C0 = COS.CapeJointC0
	motor.C1 = COS.CapeJointC1
	motor.Parent = handle
end

-- A Motor6D from part0 to part1 whose joint frame is `world`, so neither part moves at an identity Transform.
local function motorAt(name: string, part0: BasePart, part1: BasePart, world: CFrame)
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = part0
	motor.Part1 = part1
	motor.C0 = part0.CFrame:ToObjectSpace(world)
	motor.C1 = part1.CFrame:ToObjectSpace(world)
	motor.Parent = part1
end

-- Slice 10 decision 10: Row1..RowCount on Motor6Ds HingePrefix..n, each from the row above (Row1: the Collar) at
-- its KitHinge in the cape frame (the seat, Handle * CapeJointC1); a RowN_Glow is welded to its row. Mesh origins
-- are never trusted. Returns the parts it joined: the first row with no part or no KitHinge ends the chain, and the
-- caller welds it and every row after it to the Handle.
local function hingeRows(model: Model, handle: BasePart): { [BasePart]: boolean }
	local joined: { [BasePart]: boolean } = {}
	local seat = handle.CFrame * COS.CapeJointC1
	local above = childPart(model, PARTS.Collar)
	for index = 1, PARTS.RowCount do
		local name = PARTS.RowPrefix .. index
		local row = childPart(model, name)
		local hinge = if row then row:GetAttribute(ATTR.Hinge) else nil
		if not above or not row or typeof(hinge) ~= "Vector3" then
			break
		end
		motorAt(JOINTS.HingePrefix .. index, above, row, seat * CFrame.new(hinge))
		joined[row] = true
		local glow = childPart(model, name .. PARTS.GlowSuffix)
		if glow then
			weldTo(glow, row)
			joined[glow] = true
		end
		above = row
	end
	return joined
end

-- Slice 10 decision 11: a hat's Spin part and its pivot (seat frame) when it carries a usable axis, pivot and turn
-- time; else nil, and it is welded with the rest.
local function spinPart(model: Model): (BasePart?, Vector3)
	local spin = childPart(model, PARTS.Spin)
	if not spin then
		return nil, Vector3.zero
	end
	local axis = spin:GetAttribute(ATTR.SpinAxis)
	local pivot = spin:GetAttribute(ATTR.SpinPivot)
	local seconds = spin:GetAttribute(ATTR.SpinSeconds)
	if
		typeof(axis) ~= "Vector3"
		or axis.Magnitude <= 0
		or typeof(pivot) ~= "Vector3"
		or type(seconds) ~= "number"
		or seconds <= 0
	then
		return nil, Vector3.zero
	end
	return spin, pivot
end

-- An outfit piece's slot: its name without the glow suffix.
local function pieceOf(name: string): string
	local suffix = PARTS.GlowSuffix
	if #name > #suffix and string.sub(name, -#suffix) == suffix then
		return string.sub(name, 1, #name - #suffix)
	end
	return name
end

-- The anchor part's name, the Handle's offset from it, and whether it hangs from the cape joint.
local function placement(slot: string, handle: BasePart): (string?, CFrame, boolean)
	if slot == "Head" then
		local attr = handle:GetAttribute("AttachOffset")
		return "Head",
			if typeof(attr) == "CFrame"
				then attr
				elseif typeof(attr) == "Vector3" then CFrame.new(attr)
				else CFrame.new(KIT.Seats.Head),
			false
	elseif slot == "Cape" then
		return TORSO_NAME, COS.CapeJointC0 * COS.CapeJointC1:Inverse(), true
	elseif slot == "Outfit" then
		return TORSO_NAME, CFrame.identity, false -- the outfit Handle sits at the Torso's rest centre (8a section 5)
	end
	return nil, CFrame.identity, false
end

-- A body part's rest centre from the Torso's, in studs (Config.Character.Rig).
local function restOffset(partName: string): Vector3?
	local row = RIG.Parts[partName]
	local torso = RIG.Parts[TORSO_NAME]
	if not row or not torso then
		return nil
	end
	return (row.Center - torso.Center) * RIG.PxStuds
end

function Wear.Enabled(): boolean
	return KitAssets.Enabled()
end

function Wear.WornName(slot: string): string?
	return WORN_NAMES[slot]
end

function Wear.Template(id: string): Model?
	if type(id) ~= "string" or not Wear.Enabled() then
		return nil
	end
	local template = KitAssets.Model(id)
	if not template or not template:IsA("Model") then
		return nil
	end
	local handle = template.PrimaryPart
	if not handle or handle.Name ~= KIT.HandleName then
		return nil
	end
	if template:GetAttribute(KIT.Attributes.Key) ~= id then
		return nil
	end
	return template
end

function Wear.OutfitShows(id: string, opts: Options?): boolean
	local r = if type(id) == "string" then COS.Rows[id] else nil
	if not r or r.Slot ~= "Outfit" then
		return false
	end
	local context = if type(opts) == "table" and type(opts.Context) == "string"
		then opts.Context
		else CONTEXT_HUB
	if context == CONTEXT_HUB or context == CONTEXT_ROOM then
		return true
	elseif context ~= CONTEXT_MATCH then
		return false
	end
	local rule = outfitInMatch or KIT.OutfitInMatch
	if rule == RULE_ANY then
		return true
	elseif rule == RULE_OWN_CLASS then
		local classId = if type(opts) == "table" then opts.ClassId else nil
		return type(classId) == "string" and classId == r.ClassId
	end
	return false -- RULE_NEVER
end

function Wear.Attach(character: Model, slot: string, id: string, opts: Options?): Model?
	local name = WORN_NAMES[slot]
	if not name or typeof(character) ~= "Instance" then
		return nil
	end
	if slot == "Outfit" and not Wear.OutfitShows(id, opts) then
		return nil
	end
	local template = Wear.Template(id)
	if not template then
		return nil
	end
	local options: Options = if type(opts) == "table" then opts else {}
	local sway = options.Sway ~= false
	local anchorName, offset, jointed = placement(slot, template.PrimaryPart :: BasePart)
	local anchor = if anchorName then anchorPart(character, anchorName) else nil
	if not anchor then
		return nil
	end
	local model = template:Clone()
	local handle = model.PrimaryPart
	if not handle then
		model:Destroy()
		return nil
	end
	model:PivotTo(anchor.CFrame * offset * handle.CFrame:ToObjectSpace(model:GetPivot()))
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			prepare(part)
		end
	end
	if slot == "Head" then
		local spin: BasePart?, pivot: Vector3 = nil, Vector3.zero
		if sway then
			spin, pivot = spinPart(model)
		end
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part ~= spin then
				weldTo(part, anchor)
			end
		end
		if spin then
			motorAt(JOINTS.Spin, anchor, spin, anchor.CFrame * offset * CFrame.new(pivot))
		end
	elseif jointed then
		local joined: { [BasePart]: boolean } = if sway then hingeRows(model, handle) else {}
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part ~= handle and not joined[part] then
				weldTo(part, handle)
			end
		end
		capeJoint(anchor, handle)
	else
		local hide = options.HidePieces
		if type(hide) == "table" then
			for _, part in model:GetDescendants() do
				if part:IsA("BasePart") and part ~= handle and hide[pieceOf(part.Name)] == true then
					part:Destroy()
				end
			end
		end
		weldTo(handle, anchor)
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part ~= handle then
				local limbName = part:GetAttribute(KIT.Attributes.Part)
				local limb = if type(limbName) == "string"
					then anchorPart(character, limbName)
					else nil
				local rest = if type(limbName) == "string" then restOffset(limbName) else nil
				if limb and rest then
					part.CFrame = limb.CFrame
						* CFrame.new(rest):Inverse()
						* handle.CFrame:ToObjectSpace(part.CFrame)
					weldTo(part, limb)
				else
					part:Destroy()
				end
			end
		end
	end
	model.Name = name
	model.Parent = character
	return model
end

function Wear.Remove(character: Model, slot: string): number
	local name = WORN_NAMES[slot]
	if not name or typeof(character) ~= "Instance" then
		return 0
	end
	local count = 0
	for _, inst in character:GetDescendants() do
		if inst.Name == name and inst.Parent then
			inst:Destroy()
			count += 1
		end
	end
	return count
end

function Wear.AttachTrail(character: Model, id: string): Trail?
	local root = if typeof(character) == "Instance"
		then character:FindFirstChild(ROOT_NAME)
		else nil
	local r = if type(id) == "string" and id ~= "" then COS.Rows[id] else nil
	if not root or not root:IsA("BasePart") or not r then
		return nil
	end
	local template = CosFx.Template(id)
	if template and template:GetAttribute(KIT.Attributes.Slot) == TRAIL_SLOT then
		local sourceA = template:FindFirstChild(TEMPLATE_A)
		local sourceB = template:FindFirstChild(TEMPLATE_B)
		local sourceTrail = template:FindFirstChildWhichIsA("Trail")
		if
			sourceA
			and sourceA:IsA("Attachment")
			and sourceB
			and sourceB:IsA("Attachment")
			and sourceTrail
		then
			local cloneA = sourceA:Clone()
			cloneA.Name = TRAIL.AttachA
			cloneA.Parent = root
			local cloneB = sourceB:Clone()
			cloneB.Name = TRAIL.AttachB
			cloneB.Parent = root
			local ribbon = sourceTrail:Clone()
			ribbon.Name = TRAIL.Name
			ribbon.Attachment0 = cloneA
			ribbon.Attachment1 = cloneB
			ribbon.Parent = root
			return ribbon
		end
	end
	local a = Instance.new("Attachment")
	a.Name = TRAIL.AttachA
	a.Position = TRAIL.Top
	a.Parent = root
	local b = Instance.new("Attachment")
	b.Name = TRAIL.AttachB
	b.Position = TRAIL.Bottom
	b.Parent = root
	local trail = Instance.new("Trail")
	trail.Name = TRAIL.Name
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = COS.TrailLifetime
	trail.MinLength = TRAIL.MinLength
	trail.FaceCamera = true
	trail.WidthScale = NumberSequence.new(TRAIL.Width[1], TRAIL.Width[2])
	trail.Transparency = NumberSequence.new(TRAIL.Transparency[1], TRAIL.Transparency[2])
	local c1 = r.Color or TRAIL.DefaultColor
	trail.Color = ColorSequence.new(c1, r.Color2 or c1)
	trail.Parent = root
	return trail
end

function Wear.RemoveTrail(character: Model): number
	if typeof(character) ~= "Instance" then
		return 0
	end
	local count = 0
	for _, inst in character:GetDescendants() do
		if inst.Name == TRAIL.Name and inst.Parent then
			inst:Destroy()
			count += 1
		end
	end
	local root = character:FindFirstChild(ROOT_NAME)
	if root then
		for _, name in { TRAIL.AttachA, TRAIL.AttachB } do
			local att = root:FindFirstChild(name)
			if att then
				att:Destroy()
				count += 1
			end
		end
	end
	return count
end

local function wornModel(character: Model, slot: string): Model?
	local name = WORN_NAMES[slot]
	if not name then
		return nil
	end
	for _, inst in character:GetDescendants() do
		if inst.Name == name and inst:IsA("Model") then
			return inst
		end
	end
	return nil
end

function Wear.Worn(character: Model): { [string]: WornInfo }
	local out: { [string]: WornInfo } = {}
	if typeof(character) ~= "Instance" then
		return out
	end
	for _, slot in SLOT_ORDER do
		local model = wornModel(character, slot)
		local handle = if model then model.PrimaryPart else nil
		local anchorName = if handle then placement(slot, handle) else nil
		local anchor = if anchorName then anchorPart(character, anchorName) else nil
		if model and handle and anchor then
			local parts, hinges, spin = 0, 0, false
			for _, inst in model:GetDescendants() do
				if inst:IsA("BasePart") then
					parts += 1
				elseif inst:IsA("Motor6D") then
					if inst.Name == JOINTS.Spin then
						spin = true
					elseif string.sub(inst.Name, 1, #JOINTS.HingePrefix) == JOINTS.HingePrefix then
						hinges += 1
					end
				end
			end
			local motor = handle:FindFirstChild(CAPE_JOINT)
			local joint = if motor and motor:IsA("Motor6D") then motor else nil
			local key = model:GetAttribute(KIT.Attributes.Key)
			out[slot] = {
				Id = if type(key) == "string" then key else model.Name,
				KitKey = if type(key) == "string" then key else nil,
				Anchor = anchor.Name,
				-- a jointed piece at its rest pose (the Motor6D's Transform aside): a client swings the cape, a server never
				Handle = if joint and joint.Part0 == anchor
					then joint.C0 * joint.C1:Inverse()
					else anchor.CFrame:ToObjectSpace(handle.CFrame),
				Parts = parts,
				Joint = if joint then { C0 = joint.C0, C1 = joint.C1 } else nil,
				Hinges = if slot == "Cape" then hinges else nil,
				Spin = if slot == "Head" then spin else nil,
			}
		end
	end
	local root = character:FindFirstChild(ROOT_NAME)
	local trail = if root then root:FindFirstChild(TRAIL.Name) else nil
	if trail and trail:IsA("Trail") then
		local keys = trail.Color.Keypoints
		local a0, a1 = trail.Attachment0, trail.Attachment1
		out.Trail = {
			Id = "",
			Anchor = ROOT_NAME,
			Handle = CFrame.identity,
			Parts = 0,
			Color = keys[1].Value:ToHex() .. "," .. keys[#keys].Value:ToHex(),
			Width = if a0 and a1 then (a0.Position - a1.Position).Magnitude else nil,
			Texture = trail.Texture,
		}
	end
	return out
end

function Wear._SetOutfitInMatch(rule: string?)
	assert(Config.IsStudio, "Wear._SetOutfitInMatch runs in Studio only")
	assert(
		rule == nil or OUTFIT_RULES[rule] == true,
		"Wear._SetOutfitInMatch takes OwnClass, Any, Never or nil"
	)
	outfitInMatch = rule
end

local function isName(value: any): boolean
	return type(value) == "string" and value ~= ""
end

local function isNumber(value: any): boolean
	return type(value) == "number" and value == value -- NaN is not a number here
end

-- The names a Mythic loop may pulse: Theme.KitArt.Parts' pieces and their glows (Slice 10 decision 6).
local function loopPartNames(parts: any): { [string]: boolean }
	local names: { [string]: boolean } = {}
	local function piece(name: string)
		names[name] = true
		names[name .. parts.GlowSuffix] = true
	end
	piece(parts.Shell)
	names[parts.Spin] = true
	piece(parts.Collar)
	for index = 1, parts.RowCount do
		piece(parts.RowPrefix .. index)
	end
	return names
end

-- Slice 10's rows: the template part names and attributes, the joints, the outfit rule, and the client's hinged
-- cape, Mythic loops and phone outfit cull (Config.Anim.KitCape, KitMythic, KitOutfit).
local function slice10Problems(add: (string) -> ())
	local attributes: any = ATTR
	for _, field in KIT_ATTRIBUTE_FIELDS do
		if not isName(attributes[field]) then
			add("Theme.KitArt.Attributes." .. field .. " is not a name")
		end
	end
	local parts: any = PARTS
	local partsOk = type(parts) == "table"
		and isName(parts.Shell)
		and isName(parts.Collar)
		and isName(parts.Spin)
		and isName(parts.RowPrefix)
		and isName(parts.GlowSuffix)
		and isNumber(parts.RowCount)
		and parts.RowCount >= 1
		and parts.RowCount == math.floor(parts.RowCount)
	if not partsOk then
		add("Theme.KitArt.Parts has an empty name or a RowCount that is not a whole number")
	end
	local joints: any = JOINTS
	if type(joints) ~= "table" or not isName(joints.HingePrefix) or not isName(joints.Spin) then
		add("Theme.KitArt.Joints has an empty name")
	else
		local clash = joints.Spin == CAPE_JOINT or joints.HingePrefix == CAPE_JOINT
		if partsOk then
			for index = 1, parts.RowCount do
				clash = clash or joints.HingePrefix .. index == CAPE_JOINT
			end
		end
		if clash then
			add("Theme.KitArt.Joints names " .. tostring(CAPE_JOINT) .. ", the rigid cape's joint")
		end
	end
	if not OUTFIT_RULES[KIT.OutfitInMatch] then
		add("Theme.KitArt.OutfitInMatch is not OwnClass, Any or Never")
	end
	local cape: any = ANIM.KitCape
	local maxHz = if type(cape) == "table" then cape.MaxHz else nil
	local hzOk = isNumber(maxHz) and maxHz > 0
	if type(cape) ~= "table" then
		add("Config.Anim.KitCape is missing")
	else
		for _, field in KIT_CAPE_FIELDS do
			if not isNumber(cape[field]) then
				add("Config.Anim.KitCape." .. field .. " is not a number")
			end
		end
		local peak, overshoot = cape.PeakSeconds, cape.Overshoot
		if
			hzOk
			and isNumber(peak)
			and peak > 0
			and isNumber(overshoot)
			and overshoot > 0
			and overshoot < 1
		then
			-- an underdamped spring's first peak comes half a period after a step, so it swings at 1 / (2 * peak) Hz
			if 1 / (2 * peak) > maxHz then
				add("Config.Anim.KitCape's spring swings faster than MaxHz")
			end
		else
			add(
				"Config.Anim.KitCape needs MaxHz > 0, PeakSeconds > 0 and Overshoot between 0 and 1"
			)
		end
		if hzOk and isNumber(cape.IdleSeconds) and cape.IdleSeconds < 1 / maxHz then
			add("Config.Anim.KitCape.IdleSeconds is under 1 / MaxHz")
		end
	end
	local mythic: any = ANIM.KitMythic
	if
		type(mythic) ~= "table"
		or not isNumber(mythic.RangeStuds)
		or type(mythic.PauseLowEnd) ~= "boolean"
		or type(mythic.Loops) ~= "table"
	then
		add("Config.Anim.KitMythic needs RangeStuds, PauseLowEnd and Loops")
	else
		local names: { [string]: boolean } = if partsOk then loopPartNames(parts) else {}
		local minSeconds = if hzOk then 1 / maxHz else 0
		for id, loop in mythic.Loops do
			local label = "Config.Anim.KitMythic.Loops." .. tostring(id)
			if type(loop) ~= "table" then
				add(label .. " is not a row")
				continue
			end
			local scaleMin = if loop.ScaleMin == nil then 1 else loop.ScaleMin
			local scaleMax = if loop.ScaleMax == nil then 1 else loop.ScaleMax
			if not (isNumber(loop.Seconds) and loop.Seconds > 0 and loop.Seconds >= minSeconds) then
				add(label .. ".Seconds is under 1 / KitCape.MaxHz")
			end
			if not (isNumber(loop.PhaseStep) and loop.PhaseStep >= 0 and loop.PhaseStep < 1) then
				add(label .. ".PhaseStep is not in [0, 1)")
			end
			if
				not (
					isNumber(loop.DimTransparency)
					and loop.DimTransparency >= 0
					and loop.DimTransparency < 1
				)
			then
				add(label .. ".DimTransparency is not in [0, 1)")
			end
			if
				not (isNumber(scaleMin) and isNumber(scaleMax) and scaleMin <= 1 and scaleMax >= 1)
			then
				add(label .. " needs ScaleMin <= 1 <= ScaleMax")
			end
			if type(loop.Parts) ~= "table" or #loop.Parts == 0 then
				add(label .. ".Parts is empty")
			else
				for _, partName in loop.Parts do
					if not names[partName] then
						add(
							label
								.. " part "
								.. tostring(partName)
								.. " is not a Theme.KitArt.Parts name"
						)
					end
				end
			end
		end
	end
	local outfit: any = ANIM.KitOutfit
	if
		type(outfit) ~= "table"
		or not isNumber(outfit.PhoneCullStuds)
		or outfit.PhoneCullStuds <= 0
	then
		add("Config.Anim.KitOutfit.PhoneCullStuds is not a distance")
	end
	-- R2-S10-FEEL: the chest reveal's stands under a won kit piece (Controllers.ChestCutscene reads them).
	local stands: any = Theme.Cutscene.Effects.Stands
	if type(stands) ~= "table" then
		add("Theme.Cutscene.Effects.Stands is missing")
		return
	end
	local models = stands.Models
	if
		not (
			isName(stands.Folder)
			and type(models) == "table"
			and isName(models.Head)
			and isName(models.Cape)
			and isName(stands.MannequinBase)
			and isName(stands.AnchorName)
			and isName(stands.Name)
		)
	then
		add("Theme.Cutscene.Effects.Stands has an empty name")
	end
	local turn = stands.Turn
	if type(turn) ~= "table" or not isNumber(turn.Duration) or turn.Duration <= 0 then
		add("Theme.Cutscene.Effects.Stands.Turn has no duration")
	end
	if type(stands.MannequinGear) ~= "boolean" then
		add("Theme.Cutscene.Effects.Stands.MannequinGear is not a boolean")
	end
end

function Wear.Validate(): { string }
	local problems: { string } = {}
	local seats = KIT.Seats
	if typeof(seats.Head) ~= "Vector3" or typeof(seats.Cape) ~= "Vector3" then
		table.insert(problems, "Theme.KitArt.Seats.Head and Seats.Cape are not Vector3")
	end
	if typeof(COS.CapeJointC0) ~= "CFrame" or typeof(COS.CapeJointC1) ~= "CFrame" then
		table.insert(problems, "Meta.Cosmetics.CapeJointC0 and CapeJointC1 are not CFrames")
	end
	if type(META.Character.HatName) ~= "string" or META.Character.HatName == "" then
		table.insert(problems, "Meta.Character.HatName is not a name")
	end
	for _, partName in LIMB_NAMES do
		if not RIG.Parts[partName] then
			table.insert(problems, "Config.Character.Rig.Parts has no " .. partName)
		end
	end
	for _, name in { TRAIL.Name, TRAIL.AttachA, TRAIL.AttachB, WEAR.CapeName, WEAR.OutfitName } do
		if type(name) ~= "string" or name == "" then
			table.insert(problems, "Theme.Wardrobe.Wear has an empty name")
		end
	end
	slice10Problems(function(text: string)
		table.insert(problems, text)
	end)
	return problems
end

return Wear
