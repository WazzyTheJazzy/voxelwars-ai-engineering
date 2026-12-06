--!strict
--[[
	KitArt (server)
	===============
	Release 2 kit art (architecture-kit.md sections 4 and 5, Slice 8a). ServerStorage.KitArt holds the saved
	templates the Edit-mode filing chunks write (world/43..46; world/46a's stand-ins today), one Folder per
	family Source plus Armor. Main calls Init before StatsService, so the boot copy is in every joining
	client's first snapshot and exists before anyone is dressed. Only with Theme.KitArt on.
	  Init(): Report        once (a second call returns the first Report); a running server only. With the
	                        switch off it copies nothing and creates no folder. Each family's source folder is
	                        cloned to ReplicatedStorage.Assets.<Target> (a leftover there is replaced). A
	                        non-Studio server destroys every KitStandIn template first, so a stand-in can never
	                        reach a live player. Armor is not a family and is never copied
	  Armor(key)            server only: ServerStorage.KitArt.Armor.<key> while KitAssets.Enabled(), else nil
	  Validate(root?, final?)  the problems against the template contracts (section 5) and the stand-in count;
	                        pure. Slice 10's shape rules hold in both modes (decisions 6 and 10): a hat has one
	                        Shell, at most one Shell_Glow and at most one Spin (a unit KitSpinAxis, a Vector3
	                        KitSpinPivot, KitSpinSeconds > 0); a cape has one Collar, at most one Collar_Glow and
	                        Row1..Row5 all or none, each with a Vector3 KitHinge within Theme.KitArt.HingeTolerance
	                        of its row's top face and Z extent, and RowN_Glow only with RowN; an outfit has each
	                        slot once; any other part name is a problem. With final there may be no stand-in,
	                        every visible part that is not a Glow is a textured MeshPart, and every visible part
	                        names its mesh in KitMesh (the Release 2 preflight). Slice 11's Fx family (the Template
	                        contract, roblox-architect-slice11-vfx.md): a template is a Folder holding only Attachments
	                        (any name, each a direct child), ParticleEmitters on them, and Trails and Beams between its
	                        own attachments, never a BasePart; KitKey is its name, KitFamily "Fx", KitSlot one of the
	                        five effect slots, FxAnchor one of the four anchors and every Fx* budget a number. Every
	                        emitter is disabled and carries its slot's attributes (a burst: EmitCount, EmitAt,
	                        LowCount; a loop: Rate, LowRate; an item: RateFull, RateQuiet, Role); every Texture is an
	                        rbxassetid, or with KitStandIn the stand-in; a DropTrail has one Trail from TrailA to TrailB
	                        and at most one Stream; an item's attachments name their host (Shell, Row1..Row5). No
	                        attribute outside the contract. With final: no stand-in and no stand-in texture
	  Debug()               { ran, families, skippedStandIns, ms }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))

local ROWS = Theme.KitArt
local ATTR = ROWS.Attributes
local SEATS: { [string]: Vector3 } = ROWS.Seats :: any
local CAPE_JOINT_C1 = Config.Meta.Cosmetics.CapeJointC1
local RIG_PARTS = Config.Character.Rig.Parts
local WEARABLES = "Wearables" -- the family row whose templates are worn
local ARMOR_PREFIX = "Armor_"
local PARTS = ROWS.Parts
local GLOW_SUFFIX = PARTS.GlowSuffix
local HINGE_TOLERANCE = ROWS.HingeTolerance
local TOLERANCE = 0.001
-- Section 5: what no template may hold, anywhere under it (ClassGear's refused list plus Accessory and Tool).
local REFUSED = {
	"LuaSourceContainer",
	"JointInstance",
	"WeldConstraint",
	"Constraint",
	"Light",
	"ParticleEmitter",
	"Fire",
	"Smoke",
	"Sparkles",
	"Trail",
	"Beam",
	"Accessory",
	"Tool",
}
-- The Attachments a family's contract names; any other Attachment is refused.
local ATTACHMENTS: { [string]: { string } } = {
	Items = { "LimbTop", "LimbBottom", "Nock", "ArrowRest" }, -- Bow_Stave's
	Chests = { "Hinge", "Mouth", "LockSeat" }, -- the cutscene contract
}
local CHEST_PARTS = { "Body", "Lid" } -- ChestCutscene.newChest needs both
-- A wear kit key's prefix and the slot its KitSlot must name.
local WEAR_SLOTS: { { Prefix: string, Slot: string } } = {
	{ Prefix = "Head_", Slot = "Head" },
	{ Prefix = "Cape_", Slot = "Cape" },
	{ Prefix = "Outfit_", Slot = "Outfit" },
}
local OUTFIT_PIECES = { "Torso", "ArmL", "ArmR", "LegL", "LegR" } -- tools/kit/make_wear.py class_outfit
-- Slice 11's Fx family (the Template contract): the refused classes its templates are made of, and its rules.
local FX_FAMILY = "Fx"
local FX_CLASSES = { "ParticleEmitter", "Trail", "Beam" }
local FX_STAND_IN = Theme.Fx.Cos.StandInTexture
local FX_ASSET = "^rbxassetid://%d+$"
local FX_SLOTS: { [string]: boolean } =
	{ DropTrail = true, KillFx = true, Aura = true, WinFx = true, ItemFx = true }
local FX_ANCHORS: { [string]: boolean } = { Spot = true, Feet = true, Trail = true, Item = true }
local FX_BUDGETS = { "FxLive", "FxQuiet", "FxLow", "FxLowQuiet", "FxSeconds", "FxFlashes" }
local FX_HOSTS: { [string]: boolean } =
	{ Shell = true, Row1 = true, Row2 = true, Row3 = true, Row4 = true, Row5 = true }
local FX_ORBIT_PLANES: { [string]: boolean } = { XZ = true, XY = true }
local FX_ROLES: { [string]: boolean } =
	{ Body = true, Accent = true, Signature = true, Detail = true }
-- The attributes each class may carry (world/43f writes no other): the Folder's Kit* and Fx*, an attachment's host and
-- orbit, an emitter's burst, loop or item rates and its flags, and Win_Beam's fade. Anything else is a fault.
local FX_ATTRIBUTES: { [string]: { [string]: boolean } } = {
	Folder = {
		KitKey = true,
		KitFamily = true,
		KitSlot = true,
		KitStandIn = true,
		KitDigest = true,
		FxSource = true,
		FxAnchor = true,
		FxLive = true,
		FxQuiet = true,
		FxLow = true,
		FxLowQuiet = true,
		FxSeconds = true,
		FxFlashes = true,
	},
	Attachment = {
		Parent = true,
		OrbitR = true,
		OrbitDegs = true,
		OrbitPlane = true,
		Tilt = true,
		Stream = true,
	},
	ParticleEmitter = {
		EmitCount = true,
		EmitAt = true,
		LowCount = true,
		Rate = true,
		LowRate = true,
		RateFull = true,
		RateQuiet = true,
		Role = true,
		Card = true,
		Animated = true,
		Flash = true,
		Shape = true,
		ShapeSize = true,
		Aspect = true,
	},
	Trail = {},
	Beam = { Fade = true, FadeSeconds = true },
}
-- An emitter's rate attributes by slot: the first must be a number, the second a number no larger than it.
local FX_RATES: { [string]: { string } } = {
	KillFx = { "EmitCount", "LowCount" },
	WinFx = { "EmitCount", "LowCount" },
	Aura = { "Rate", "LowRate" },
	DropTrail = { "Rate", "LowRate" },
	ItemFx = { "RateFull", "RateQuiet" },
}
local FX_TRAIL_A, FX_TRAIL_B, FX_STREAM = "TrailA", "TrailB", "Stream"

-- The part names a wear slot's template may hold besides its Handle: each piece and its glow (decision 6).
local function partNames(slot: string): { [string]: boolean }
	local names: { [string]: boolean } = {}
	local function piece(name: string)
		names[name] = true
		names[name .. GLOW_SUFFIX] = true
	end
	if slot == "Head" then
		piece(PARTS.Shell)
		names[PARTS.Spin] = true
	elseif slot == "Cape" then
		piece(PARTS.Collar)
		for index = 1, PARTS.RowCount do
			piece(PARTS.RowPrefix .. index)
		end
	elseif slot == "Outfit" then
		for _, name in OUTFIT_PIECES do
			piece(name)
		end
	end
	return names
end
local PART_NAMES: { [string]: { [string]: boolean } } = {}
for _, row in WEAR_SLOTS do
	PART_NAMES[row.Slot] = partNames(row.Slot)
end

export type Report = {
	ran: boolean,
	families: { [string]: number },
	skippedStandIns: number,
	ms: number,
}

local KitArt = {}

local report: Report? = nil

local function countParts(root: Instance): number
	local n = 0
	for _, inst in root:GetDescendants() do
		if inst:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

function KitArt.Init(): Report
	assert(
		RunService:IsServer() and RunService:IsRunning(),
		"KitArt.Init runs on a running server only"
	)
	local done = report
	if done then
		return done
	end
	local started = os.clock()
	local out: Report = { ran = false, families = {}, skippedStandIns = 0, ms = 0 }
	if not KitAssets.Enabled() then
		report = out
		return out
	end
	local assets = ReplicatedStorage:FindFirstChild(ROWS.AssetsFolder)
	if not assets then
		error("ReplicatedStorage." .. ROWS.AssetsFolder .. " is missing")
	end
	local source = ServerStorage:FindFirstChild(ROWS.SourceFolder)
	local studio = RunService:IsStudio()
	out.ran = true
	for _, family in ROWS.Families do
		local from = if source then source:FindFirstChild(family.Source) else nil
		if from then
			local parent: Instance? = assets
			for index = 1, #family.Target - 1 do
				parent = if parent then parent:FindFirstChild(family.Target[index]) else nil
			end
			if not parent then
				warn(
					"[KitArt] no Assets folder for "
						.. family.Name
						.. "; its keys stay on their fallback"
				)
				continue
			end
			local leaf = family.Target[#family.Target]
			local leftover = parent:FindFirstChild(leaf)
			if leftover then
				leftover:Destroy()
			end
			local copy = from:Clone()
			copy.Name = leaf
			if not studio then
				local stripped = 0
				for _, template in copy:GetChildren() do
					if template:GetAttribute(ATTR.StandIn) == true then
						template:Destroy()
						stripped += 1
					end
				end
				if stripped > 0 then
					out.skippedStandIns += stripped
					warn(
						string.format("[KitArt] %d %s stand-ins not copied", stripped, family.Name)
					)
				end
			end
			out.families[family.Name] = countParts(copy)
			copy.Parent = parent
		end
	end
	out.ms = (os.clock() - started) * 1000
	report = out
	return out
end

function KitArt.Armor(key: string): Instance?
	assert(RunService:IsServer(), "KitArt.Armor runs on the server only")
	if type(key) ~= "string" or not KitAssets.Enabled() then
		return nil
	end
	local source = ServerStorage:FindFirstChild(ROWS.SourceFolder)
	local armor = if source then source:FindFirstChild(ROWS.ArmorSource) else nil
	return if armor then armor:FindFirstChild(key) else nil
end

local function near(a: Vector3, b: Vector3): boolean
	return (a - b).Magnitude <= TOLERANCE
end

local function cframeNear(a: CFrame, b: CFrame): boolean
	if not near(a.Position, b.Position) then
		return false
	end
	for _, axis in { "XVector", "YVector", "ZVector" } do
		if not near((a :: any)[axis], (b :: any)[axis]) then
			return false
		end
	end
	return true
end

-- Section 5's rules for every family: flags, refused classes, and the Attachments only where named. Slice 11: an Fx
-- template is made of emitters, trails and beams on Attachments of any name, and holds no part (fxFaults has the rest).
local function commonFaults(template: Instance, familyName: string, add: (string) -> ())
	local fx = familyName == FX_FAMILY
	local allowed = ATTACHMENTS[familyName] or {}
	local all = template:GetDescendants()
	table.insert(all, template)
	for _, inst in all do
		for _, class in REFUSED do
			if inst:IsA(class) and not (fx and table.find(FX_CLASSES, class)) then
				add(inst.Name .. " is a " .. inst.ClassName)
			end
		end
		if inst:IsA("Attachment") and not fx and not table.find(allowed, inst.Name) then
			add("Attachment " .. inst.Name .. " is not in the " .. familyName .. " contract")
		end
		if inst:IsA("BasePart") and fx then
			add(inst.Name .. " is a part in an " .. FX_FAMILY .. " template")
		elseif inst:IsA("BasePart") then
			if
				not inst.Anchored
				or inst.CanCollide
				or inst.CanQuery
				or inst.CanTouch
				or not inst.Massless
				or inst.CastShadow
			then
				add(inst.Name .. " flags")
			end
		end
	end
end

local function slotFor(kitKey: string): string?
	for _, row in WEAR_SLOTS do
		if string.sub(kitKey, 1, #row.Prefix) == row.Prefix then
			return row.Slot
		end
	end
	return nil
end

-- A part's box in `frame`: its centre and its half extents along the frame's axes.
local function boxIn(frame: CFrame, part: BasePart): (Vector3, Vector3)
	local relative = frame:ToObjectSpace(part.CFrame)
	local half = part.Size / 2
	local x, y, z = relative.XVector, relative.YVector, relative.ZVector
	return relative.Position,
		Vector3.new(
			math.abs(x.X) * half.X + math.abs(y.X) * half.Y + math.abs(z.X) * half.Z,
			math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z,
			math.abs(x.Z) * half.X + math.abs(y.Z) * half.Y + math.abs(z.Z) * half.Z
		)
end

-- A hat's Spin part: a unit axis, a pivot and a positive turn time, all in the seat frame.
local function spinFaults(spin: BasePart, add: (string) -> ())
	local axis = spin:GetAttribute(ATTR.SpinAxis)
	if typeof(axis) ~= "Vector3" or math.abs(axis.Magnitude - 1) > TOLERANCE then
		add(spin.Name .. " " .. ATTR.SpinAxis .. " is not a unit Vector3")
	end
	if typeof(spin:GetAttribute(ATTR.SpinPivot)) ~= "Vector3" then
		add(spin.Name .. " " .. ATTR.SpinPivot .. " is not a Vector3")
	end
	local seconds = spin:GetAttribute(ATTR.SpinSeconds)
	if type(seconds) ~= "number" or seconds <= 0 then
		add(spin.Name .. " " .. ATTR.SpinSeconds .. " is not a time")
	end
end

-- A cape's rows: Row1..RowCount all or none, each hinged on its own top face (decision 10), and a row glow only
-- with its row. KitHinge and the boxes share the cape frame, the seat at the Handle * CapeJointC1.
local function rowFaults(
	frame: CFrame,
	seen: { [string]: number },
	byName: { [string]: BasePart },
	add: (string) -> ()
)
	local present = 0
	for index = 1, PARTS.RowCount do
		local name = PARTS.RowPrefix .. index
		local row = byName[name]
		if (seen[name .. GLOW_SUFFIX] or 0) > 0 and not row then
			add(name .. GLOW_SUFFIX .. " has no " .. name)
		end
		if row then
			present += 1
			local hinge = row:GetAttribute(ATTR.Hinge)
			if typeof(hinge) ~= "Vector3" then
				add(name .. " " .. ATTR.Hinge .. " is not a Vector3")
			else
				local centre, half = boxIn(frame, row)
				local gapTop = math.abs(hinge.Y - (centre.Y + half.Y))
				local gapZ = math.max(0, math.abs(hinge.Z - centre.Z) - half.Z)
				if gapTop > HINGE_TOLERANCE or gapZ > HINGE_TOLERANCE then
					add(
						string.format(
							"%s %s is %.3f from its top face and %.3f outside its Z extent (tolerance %.3f)",
							name,
							ATTR.Hinge,
							gapTop,
							gapZ,
							HINGE_TOLERANCE
						)
					)
				end
			end
		end
	end
	if present ~= 0 and present ~= PARTS.RowCount then
		add(string.format("cape rows %d of %d (all or none)", present, PARTS.RowCount))
	end
end

-- Slice 10's shape rules (decisions 6 and 10). An outfit's five slots are checked once each in wearFaults; here
-- only their glows. Any part name the slot's template may not hold is a problem.
local function shapeFaults(
	slot: string,
	frame: CFrame,
	seen: { [string]: number },
	byName: { [string]: BasePart },
	add: (string) -> ()
)
	local function count(name: string, least: number, most: number)
		local n = seen[name] or 0
		if n < least or n > most then
			add(string.format("%s appears %d times (%d to %d)", name, n, least, most))
		end
	end
	if slot == "Head" then
		count(PARTS.Shell, 1, 1)
		count(PARTS.Shell .. GLOW_SUFFIX, 0, 1)
		count(PARTS.Spin, 0, 1)
		local spin = byName[PARTS.Spin]
		if spin then
			spinFaults(spin, add)
		end
	elseif slot == "Cape" then
		count(PARTS.Collar, 1, 1)
		count(PARTS.Collar .. GLOW_SUFFIX, 0, 1)
		for index = 1, PARTS.RowCount do
			local name = PARTS.RowPrefix .. index
			count(name, 0, 1)
			count(name .. GLOW_SUFFIX, 0, 1)
		end
		rowFaults(frame, seen, byName, add)
	elseif slot == "Outfit" then
		for _, piece in OUTFIT_PIECES do
			count(piece .. GLOW_SUFFIX, 0, 1)
		end
	end
	local allowed = PART_NAMES[slot]
	local strangers: { string } = {}
	for name in seen do
		if not (allowed and allowed[name]) then
			table.insert(strangers, name)
		end
	end
	table.sort(strangers)
	for _, name in strangers do
		add(name .. " is not a " .. slot .. " part name")
	end
end

-- One Wearables template against the table in section 5. Returns whether it is a stand-in.
local function wearFaults(template: Instance, final: boolean, add: (string) -> ()): boolean
	if not template:IsA("Model") then
		add("not a Model")
		return false
	end
	local model = template :: Model
	local slot = slotFor(model.Name)
	if model:GetAttribute(ATTR.Key) ~= model.Name then
		add(ATTR.Key .. " is not the name")
	end
	if model:GetAttribute(ATTR.Family) ~= WEARABLES then
		add(ATTR.Family .. " is not " .. WEARABLES)
	end
	if not slot or model:GetAttribute(ATTR.Slot) ~= slot then
		add(ATTR.Slot .. " " .. tostring(model:GetAttribute(ATTR.Slot)) .. " does not fit the name")
	end
	if type(model:GetAttribute(ATTR.HidesHair)) ~= "boolean" then
		add(ATTR.HidesHair .. " missing")
	end
	local standIn = model:GetAttribute(ATTR.StandIn) == true
	if not standIn and type(model:GetAttribute(ATTR.Digest)) ~= "string" then
		add(ATTR.Digest .. " missing on real art")
	end
	local handle = model.PrimaryPart
	if not handle or handle.Name ~= ROWS.HandleName or handle.Parent ~= model then
		add("PrimaryPart is not its " .. ROWS.HandleName)
		handle = nil
	elseif handle.Transparency < 1 then
		add(ROWS.HandleName .. " is visible")
	end
	if handle and slot == "Head" then
		local offset = handle:GetAttribute("AttachOffset")
		if typeof(offset) ~= "CFrame" or not cframeNear(offset, CFrame.new(SEATS.Head)) then
			add("hat AttachOffset is not Seats.Head")
		end
	elseif handle and slot == "Cape" and not cframeNear(handle.PivotOffset, CAPE_JOINT_C1) then
		add("cape " .. ROWS.HandleName .. " PivotOffset is not CapeJointC1")
	end
	local seen: { [string]: number } = {}
	local byName: { [string]: BasePart } = {}
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") and inst ~= handle then
			local rigPart = inst:GetAttribute(ATTR.Part)
			local offset = inst:GetAttribute(ATTR.Offset)
			if type(rigPart) ~= "string" or not RIG_PARTS[rigPart] then
				add(inst.Name .. " " .. ATTR.Part .. " is not a rig part")
			end
			if typeof(offset) ~= "Vector3" then
				add(inst.Name .. " " .. ATTR.Offset .. " missing")
			elseif slot and SEATS[slot] and not near(offset, SEATS[slot]) then
				add(inst.Name .. " " .. ATTR.Offset .. " is not Seats." .. slot)
			end
			seen[inst.Name] = (seen[inst.Name] or 0) + 1
			byName[inst.Name] = inst
			local glow = string.sub(inst.Name, -#GLOW_SUFFIX) == GLOW_SUFFIX
			if
				final
				and not glow
				and (not inst:IsA("MeshPart") or (inst :: MeshPart).TextureID == "")
			then
				add(inst.Name .. " is not a textured MeshPart")
			end
			local mesh = inst:GetAttribute(ATTR.Mesh)
			if final and (type(mesh) ~= "string" or mesh == "") then
				add(inst.Name .. " " .. ATTR.Mesh .. " is not a mesh name")
			end
		end
	end
	if slot then
		-- the cape frame is the seat (the Handle's pivot); a hat or an outfit needs no frame
		local frame = if handle and slot == "Cape"
			then handle.CFrame * CAPE_JOINT_C1
			else model:GetPivot()
		shapeFaults(slot, frame, seen, byName, add)
	end
	if slot == "Outfit" then
		for _, piece in OUTFIT_PIECES do
			if seen[piece] ~= 1 then
				add(
					"outfit slot " .. piece .. " appears " .. tostring(seen[piece] or 0) .. " times"
				)
			end
		end
	end
	return standIn
end

-- Slice 11's Template contract for one Fx template (commonFaults has its classes and parts).
local function fxFaults(template: Instance, final: boolean, add: (string) -> ())
	if not template:IsA("Folder") then
		add("an " .. FX_FAMILY .. " template is a Folder")
		return
	end
	local slot = template:GetAttribute(ATTR.Slot)
	local standIn = template:GetAttribute(ATTR.StandIn)
	if template:GetAttribute(ATTR.Key) ~= template.Name then
		add(ATTR.Key .. " is not the name")
	end
	if template:GetAttribute(ATTR.Family) ~= FX_FAMILY then
		add(ATTR.Family .. " is not " .. FX_FAMILY)
	end
	if type(slot) ~= "string" or not FX_SLOTS[slot] then
		add(ATTR.Slot .. " " .. tostring(slot) .. " is not an effect slot")
	end
	if type(standIn) ~= "boolean" then
		add(ATTR.StandIn .. " is not a boolean")
	elseif final and standIn then
		add("a stand-in (final)")
	end
	if not FX_ANCHORS[template:GetAttribute("FxAnchor") :: any] then
		add("FxAnchor " .. tostring(template:GetAttribute("FxAnchor")) .. " is not an anchor")
	end
	for _, name in FX_BUDGETS do
		if type(template:GetAttribute(name)) ~= "number" then
			add(name .. " is not a number")
		end
	end
	local rates = if type(slot) == "string" then FX_RATES[slot] else nil
	local trails, streams, beams = 0, 0, 0
	local all = template:GetDescendants()
	table.insert(all, template)
	for _, inst in all do
		local where = inst.Name
		local allowed = if inst == template
			then FX_ATTRIBUTES.Folder
			elseif inst:IsA("Folder") then nil
			else FX_ATTRIBUTES[inst.ClassName]
		if not allowed then
			add(where .. " is a " .. inst.ClassName .. ", not in the " .. FX_FAMILY .. " contract")
			continue
		end
		for name in inst:GetAttributes() do
			if not allowed[name] then
				add(where .. " attribute " .. name .. " is not in the " .. FX_FAMILY .. " contract")
			end
		end
		if inst == template then
			continue
		end
		if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
			local texture = (inst :: any).Texture
			local asset = type(texture) == "string" and string.match(texture, FX_ASSET) ~= nil
			local standInTexture = texture == FX_STAND_IN or texture == ""
			if not asset and not (standIn == true and standInTexture) then
				add(where .. " Texture " .. tostring(texture) .. " is not an rbxassetid")
			end
			if final and texture == FX_STAND_IN then
				add(where .. " has the stand-in texture (final)")
			end
		end
		if inst:IsA("Attachment") then
			if inst.Parent ~= template then
				add(where .. " is not a child of the template")
			end
			if slot == "ItemFx" and not FX_HOSTS[inst:GetAttribute("Parent") :: any] then
				add(
					where
						.. " Parent "
						.. tostring(inst:GetAttribute("Parent"))
						.. " is not a host part"
				)
			end
			local plane = inst:GetAttribute("OrbitPlane")
			if inst:GetAttribute("OrbitR") ~= nil and not FX_ORBIT_PLANES[plane :: any] then
				add(where .. " orbits on no plane")
			end
			if inst:GetAttribute(FX_STREAM) == true then
				streams += 1
			end
		elseif inst:IsA("ParticleEmitter") then
			if inst.Enabled then
				add(where .. " is Enabled")
			end
			local holder = inst.Parent
			if not holder or not holder:IsA("Attachment") or holder.Parent ~= template then
				add(where .. " is not on one of the template's attachments")
			end
			if rates then
				local first, second = inst:GetAttribute(rates[1]), inst:GetAttribute(rates[2])
				if type(first) ~= "number" or type(second) ~= "number" or second > first then
					add(where .. " " .. rates[1] .. " and " .. rates[2] .. " are not two rates")
				end
			end
			if
				(slot == "KillFx" or slot == "WinFx")
				and type(inst:GetAttribute("EmitAt")) ~= "string"
			then
				add(where .. " EmitAt is not a string")
			end
			if slot == "ItemFx" and not FX_ROLES[inst:GetAttribute("Role") :: any] then
				add(where .. " Role " .. tostring(inst:GetAttribute("Role")) .. " is not a role")
			end
		else
			local ribbon = inst :: any
			local a, b = ribbon.Attachment0, ribbon.Attachment1
			if
				inst.Parent ~= template
				or not a
				or not b
				or a.Parent ~= template
				or b.Parent ~= template
			then
				add(where .. " is not between two of the template's attachments")
			end
			if inst:IsA("Trail") then
				trails += 1
				if not a or not b or a.Name ~= FX_TRAIL_A or b.Name ~= FX_TRAIL_B then
					add(where .. " is not from " .. FX_TRAIL_A .. " to " .. FX_TRAIL_B)
				end
			else
				beams += 1
			end
		end
	end
	if slot == "DropTrail" and (trails ~= 1 or streams > 1 or beams > 0) then
		add(
			string.format(
				"a DropTrail has %d trails, %d streams and %d beams",
				trails,
				streams,
				beams
			)
		)
	elseif slot ~= "DropTrail" and (trails > 0 or streams > 0) then
		add("only a DropTrail has a trail or a stream")
	end
end

-- Problems in a KitArt tree (ServerStorage.KitArt, or a detached copy) and its stand-in count.
function KitArt.Validate(root: Instance?, final: boolean?): ({ string }, number)
	local problems: { string } = {}
	local standIns = 0
	if not root then
		return { "no KitArt root" }, 0
	end
	local familyBySource: { [string]: string } = {}
	for _, family in ROWS.Families do
		familyBySource[family.Source] = family.Name
	end
	for _, folder in root:GetChildren() do
		local familyName = familyBySource[folder.Name]
		local isArmor = folder.Name == ROWS.ArmorSource
		if not folder:IsA("Folder") or (not familyName and not isArmor) then
			table.insert(problems, folder.Name .. " is not a family Folder")
			continue
		end
		for _, template in folder:GetChildren() do
			local function add(text: string)
				table.insert(problems, folder.Name .. "." .. template.Name .. ": " .. text)
			end
			if isArmor then
				if string.sub(template.Name, 1, #ARMOR_PREFIX) ~= ARMOR_PREFIX then
					add("not an " .. ARMOR_PREFIX .. " key")
				end
				commonFaults(template, ROWS.ArmorSource, add)
				continue
			end
			local mapped, kitKey = KitAssets.FamilyOf(template.Name)
			if mapped ~= familyName or kitKey ~= template.Name then
				add("the name is not a " .. tostring(familyName) .. " kit key")
			end
			commonFaults(template, familyName :: string, add)
			if familyName == WEARABLES then
				if wearFaults(template, final == true, add) then
					standIns += 1
				end
			elseif template:GetAttribute(ATTR.StandIn) == true then
				standIns += 1
			end
			if familyName == "Items" and not template:IsA("BasePart") then
				add("an Items template is one BasePart")
			elseif familyName == FX_FAMILY then
				fxFaults(template, final == true, add)
			elseif familyName == "Chests" then
				if not template:IsA("Model") then
					add("a Chests template is a Model")
				else
					for _, name in CHEST_PARTS do
						local part = template:FindFirstChild(name)
						if not part or not part:IsA("BasePart") then
							add("no " .. name)
						end
					end
				end
			end
		end
	end
	if final == true and standIns > 0 then
		table.insert(problems, string.format("%d stand-ins left (final)", standIns))
	end
	return problems, standIns
end

function KitArt.Debug(): { [string]: any }
	local r = report
	return {
		ran = if r then r.ran else false,
		families = if r then table.clone(r.families) else {},
		skippedStandIns = if r then r.skippedStandIns else 0,
		ms = if r then r.ms else 0,
	}
end

return KitArt
