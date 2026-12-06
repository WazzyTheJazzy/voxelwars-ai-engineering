--!strict
--[[
	ClassGear (shared)
	==================
	Class gear (architecture-gear.md sections 4 and 5): two or three pieces per class, welded to the blocky
	rig, so the classes read apart on the cards, on the Classes hall mannequins and in play. Shared, because
	the same attach math dresses server rigs (class players in Bed Wars, Sky Wars and Training; mannequins)
	and client viewport rigs (the class cards). Rows: Meta.ClassGear, which is nil with Theme.Polish off,
	and then no caller requires this module.

	It decides nothing about which class: the caller passes it. Server callers take the class from
	LoadoutService.ClassOf, so gear and stats never disagree. The only client caller dresses rigs in its
	own ViewportFrames. No remote, no player attribute read, no profile write.
	  Init(): number                 server, running, once: ServerStorage.<KitFolder> copied to
	                                 ReplicatedStorage.Assets.<AssetsFolder>; returns the templates copied
	  Pieces(classId)                the class's rows in priority order ({} for an unknown class)
	  Clear(rig): number             destroys the rig's direct children named Prefix..*, welds with them
	  Dress(rig, classId?, max?)     Clear, then up to max pieces (default and ceiling MaxPerRig). A worn
	                                 hat (Meta.Character.HatName) skips the HatSkips slots. Never throws
	                                 or yields, works on an unparented rig, and makes no Accessory,
	                                 CapeJoint or Cosmetic_* (CosmeticService and gear never touch)
	  Worn(rig)                      slot -> key of what the rig wears (checks)
	  Validate(cfg, kit?, final?)    the problems, and the stand-in count (C125 Rows); final also wants
	                                 every template on one of SheetIds, one sheet a class. Always: each
	                                 CardClips key a class, each value a clip of Shared.AnimationDataCard
	  _TestAttachOnly(rig, classId)  Studio only: attaches without Clear (C125 Redress's control)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = script.Parent
local MetaConfig = require(Shared:WaitForChild("MetaConfig"))

type GearPiece = MetaConfig.GearPiece
type GearConfig = MetaConfig.ClassGearConfig
export type Report = { added: number, skipped: { [string]: string }, ms: number }

local META = MetaConfig
local HAT_NAME = META.Character.HatName
local OFFSET_TOLERANCE = 0.001
local CARD_MODULE = "AnimationDataCard" -- Shared: the card pose clips (gear REVISION 2)
local NAME_FIELDS = {
	"KitFolder",
	"AssetsFolder",
	"Prefix",
	"PieceAttribute",
	"StandInAttribute",
	"OffsetAttribute",
	"HidesHairAttribute",
	"AddedAttribute",
	"MsAttribute",
	"WeldName",
}
-- Nothing but the piece itself may sit under a template.
local REFUSED_CLASSES = {
	"Accessory",
	"Tool",
	"LuaSourceContainer",
	"Light",
	"ParticleEmitter",
	"Fire",
	"Smoke",
	"Sparkles",
	"Trail",
	"Beam",
	"JointInstance",
	"WeldConstraint",
	"Constraint",
	"Attachment",
}

local ClassGear = {}

local warned: { [string]: boolean } = {}
local copied: number? = nil

local function isWorn(gear: GearConfig, inst: Instance): boolean
	return string.sub(inst.Name, 1, #gear.Prefix) == gear.Prefix
end

local function template(gear: GearConfig, classId: string, key: string): BasePart?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local kit = assets and assets:FindFirstChild(gear.AssetsFolder)
	local folder = kit and kit:FindFirstChild(classId)
	local found = folder and folder:FindFirstChild(key)
	if found and found:IsA("BasePart") then
		return found
	end
	if not warned[key] then
		warned[key] = true
		warn("[ClassGear] no template " .. key)
	end
	return nil
end

-- One piece welded to its part: C0 is the row's seat and C1 the template's pivot (as the held item's).
local function attach(
	gear: GearConfig,
	rig: Model,
	classId: string,
	row: GearPiece
): (BasePart?, string?)
	local partName = gear.Slots[row.Slot]
	local part = if partName then rig:FindFirstChild(partName) else nil
	if not part or not part:IsA("BasePart") then
		return nil, "no part"
	end
	local source = template(gear, classId, row.Key)
	if not source then
		return nil, "no template"
	end
	local piece = source:Clone()
	piece.Name = gear.Prefix .. row.Slot
	piece:SetAttribute(gear.PieceAttribute, row.Key)
	piece:SetAttribute(gear.HidesHairAttribute, if row.HidesHair then true else nil)
	piece.Anchored = false
	piece.CanCollide = false
	piece.CanQuery = false
	piece.CanTouch = false
	piece.Massless = true
	piece.CastShadow = false
	local weld = Instance.new("Weld")
	weld.Name = gear.WeldName
	weld.Part0 = part
	weld.Part1 = piece
	weld.C0 = CFrame.new(row.Offset)
	weld.C1 = piece.PivotOffset
	piece.CFrame = part.CFrame * weld.C0 * weld.C1:Inverse()
	weld.Parent = piece
	piece.Parent = rig
	return piece, nil
end

function ClassGear.Init(): number
	assert(
		RunService:IsServer() and RunService:IsRunning(),
		"ClassGear.Init runs on a running server"
	)
	local gear = META.ClassGear
	if not gear then
		return 0
	end
	if copied then
		return copied
	end
	local kit = game:GetService("ServerStorage"):FindFirstChild(gear.KitFolder)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not kit or not assets then
		error("no ServerStorage." .. gear.KitFolder .. " or ReplicatedStorage.Assets")
	end
	local old = assets:FindFirstChild(gear.AssetsFolder)
	if old then
		old:Destroy()
	end
	local copy = kit:Clone()
	copy.Name = gear.AssetsFolder
	local count = 0
	for _, inst in copy:GetDescendants() do
		if inst:IsA("BasePart") then
			count += 1
		end
	end
	copy.Parent = assets
	copied = count
	return count
end

function ClassGear.Pieces(classId: string): { GearPiece }
	local gear = META.ClassGear
	local rows = if gear and type(classId) == "string" then gear.Pieces[classId] else nil
	return if rows then table.clone(rows) else {}
end

function ClassGear.Clear(rig: Model): number
	local gear = META.ClassGear
	if not gear then
		return 0
	end
	local cleared = 0
	for _, child in rig:GetChildren() do
		if isWorn(gear, child) then
			child:Destroy()
			cleared += 1
		end
	end
	return cleared
end

function ClassGear.Dress(rig: Model, classId: string?, maxPieces: number?): Report
	local started = os.clock()
	local report: Report = { added = 0, skipped = {}, ms = 0 }
	local gear = META.ClassGear
	if gear and typeof(rig) == "Instance" and rig:IsA("Model") then
		ClassGear.Clear(rig)
		local rows = if type(classId) == "string" then gear.Pieces[classId] else nil
		local cap = math.min(maxPieces or gear.MaxPerRig, gear.MaxPerRig)
		local hat = rig:FindFirstChild(HAT_NAME) ~= nil
		for _, row in rows or {} do
			if report.added >= cap then
				break
			end
			if hat and gear.HatSkips[row.Slot] then
				report.skipped[row.Key] = "hat"
				continue
			end
			local ok, piece, why = pcall(attach, gear, rig, classId :: string, row)
			if ok and piece then
				report.added += 1
			else
				report.skipped[row.Key] = if ok then why or "no piece" else "error"
			end
		end
	end
	report.ms = (os.clock() - started) * 1000
	return report
end

function ClassGear.Worn(rig: Model): { [string]: string }
	local worn: { [string]: string } = {}
	local gear = META.ClassGear
	if not gear then
		return worn
	end
	for _, child in rig:GetChildren() do
		if isWorn(gear, child) then
			local key = child:GetAttribute(gear.PieceAttribute)
			worn[string.sub(child.Name, #gear.Prefix + 1)] = if type(key) == "string"
				then key
				else ""
		end
	end
	return worn
end

local function near(a: Vector3, b: Vector3): boolean
	return math.abs(a.X - b.X) <= OFFSET_TOLERANCE
		and math.abs(a.Y - b.Y) <= OFFSET_TOLERANCE
		and math.abs(a.Z - b.Z) <= OFFSET_TOLERANCE
end

local function refusedClass(inst: Instance): string?
	for _, class in REFUSED_CLASSES do
		if inst:IsA(class) then
			return class
		end
	end
	return nil
end

-- One template against its row; final also wants the filed mesh on the uploaded sheet.
local function templateProblems(cfg: any, row: any, found: Instance, final: boolean?): { string }
	local key = row.Key
	local out: { string } = {}
	if not found:IsA("BasePart") then
		return { key .. " is a " .. found.ClassName }
	end
	local part = found :: BasePart
	if
		not part.Anchored
		or part.CanCollide
		or part.CanQuery
		or part.CanTouch
		or part.CastShadow
	then
		table.insert(out, key .. " flags")
	end
	for _, inst in part:GetDescendants() do
		local class = refusedClass(inst)
		if class then
			table.insert(out, key .. " holds a " .. class)
			break
		end
	end
	local offset = part:GetAttribute(cfg.OffsetAttribute)
	if typeof(offset) ~= "Vector3" or not near(offset, row.Offset) then
		table.insert(out, key .. " offset " .. tostring(offset))
	end
	if final then
		local sheets = if type(cfg.SheetIds) == "table" then cfg.SheetIds else {}
		if not part:IsA("MeshPart") then
			table.insert(out, key .. " is not a mesh")
		elseif not table.find(sheets, (part :: MeshPart).TextureID) then
			table.insert(out, key .. " texture")
		end
	end
	return out
end

local function rowShapeOk(row: any): boolean
	return type(row) == "table"
		and type(row.Key) == "string"
		and type(row.Slot) == "string"
		and typeof(row.Offset) == "Vector3"
		and (row.HidesHair == nil or type(row.HidesHair) == "boolean")
end

-- Always (gear REVISION 2, section 5): each CardClips key is a class row, and each value a clip in
-- Shared.AnimationDataCard. The module is required in a pcall: a missing or broken one is a problem, not a throw.
local function cardClipProblems(cardClips: any): { string }
	if type(cardClips) ~= "table" then
		return { "CardClips" }
	end
	local clips: any = nil
	local module = Shared:FindFirstChild(CARD_MODULE)
	if module and module:IsA("ModuleScript") then
		local ok, data = pcall(require, module)
		if ok and type(data) == "table" and type(data.Clips) == "table" then
			clips = data.Clips
		end
	end
	local out: { string } = {}
	for classId, clip in cardClips do
		if type(classId) ~= "string" or not META.Classes.Rows[classId] then
			table.insert(out, "card clip class " .. tostring(classId))
		end
		if type(clip) ~= "string" or not clips or type(clips[clip]) ~= "table" then
			table.insert(out, "card clip " .. tostring(clip) .. " missing")
		end
	end
	return out
end

function ClassGear.Validate(cfg: any, kit: Instance?, final: boolean?): ({ string }, number)
	local problems: { string } = {}
	local standIns = 0
	local function problem(text: string)
		table.insert(problems, text)
	end
	if
		type(cfg) ~= "table"
		or type(cfg.Pieces) ~= "table"
		or type(cfg.Slots) ~= "table"
		or type(cfg.HatSkips) ~= "table"
	then
		problem("no ClassGear rows")
		return problems, standIns
	end
	for _, field in NAME_FIELDS do
		if type(cfg[field]) ~= "string" or cfg[field] == "" then
			problem("field " .. field)
		end
	end
	local maxPerRig = if type(cfg.MaxPerRig) == "number" then cfg.MaxPerRig else 0
	if maxPerRig < 1 then
		problem("MaxPerRig")
	end
	local inMatch = cfg.InMatchMaxPerRig
	if type(inMatch) ~= "number" or inMatch < 1 or inMatch > maxPerRig then
		problem("InMatchMaxPerRig")
	end
	local sheetIds = cfg.SheetIds
	local sheetsOk = type(sheetIds) == "table"
	if sheetsOk then
		for _, id in sheetIds do
			if type(id) ~= "string" or id == "" then
				sheetsOk = false
			end
		end
	end
	if not sheetsOk or (final and #sheetIds == 0) then
		problem("SheetIds")
	end
	for _, text in cardClipProblems(cfg.CardClips) do
		problem(text)
	end
	for slot, partName in cfg.Slots do
		if type(partName) ~= "string" then
			problem("slot " .. tostring(slot))
		end
	end
	for classId in cfg.Pieces do
		if not META.Classes.Rows[classId] then
			problem("unknown class " .. tostring(classId))
		end
	end
	local keys: { [string]: boolean } = {}
	local filed: { [string]: boolean } = {}
	for _, classId in META.Classes.Order do
		local rows = cfg.Pieces[classId]
		if type(rows) ~= "table" or #rows == 0 then
			problem(classId .. " has no rows")
			continue
		end
		if #rows > maxPerRig then
			problem(classId .. " has " .. #rows .. " rows")
		end
		local slots: { [string]: boolean } = {}
		local classSheet: string? = nil -- final: one class, one sheet
		local folder = if kit then kit:FindFirstChild(classId) else nil
		for _, row in rows do
			if not rowShapeOk(row) then
				problem(classId .. " row " .. tostring(type(row) == "table" and row.Key))
				continue
			end
			local key = row.Key
			if not cfg.Slots[row.Slot] then
				problem(key .. " slot " .. row.Slot)
			end
			if slots[row.Slot] then
				problem(classId .. " two " .. row.Slot)
			end
			slots[row.Slot] = true
			if keys[key] then
				problem("key twice " .. key)
			end
			keys[key] = true
			if META.Cosmetics.Rows[key] then
				problem(key .. " is a cosmetic id")
			end
			filed[classId .. "/" .. key] = true
			local found = if folder then folder:FindFirstChild(key) else nil
			if not found then
				problem("no template " .. key)
				continue
			end
			for _, text in templateProblems(cfg, row, found, final) do
				problem(text)
			end
			if final and found:IsA("MeshPart") then
				local texture = (found :: MeshPart).TextureID
				if classSheet == nil then
					classSheet = texture
				elseif texture ~= classSheet then
					problem(classId .. " on two sheets")
				end
			end
			if found:GetAttribute(cfg.StandInAttribute) == true then
				standIns += 1
			end
		end
	end
	if not kit then
		problem("no kit")
	else
		for _, folder in kit:GetChildren() do
			local inside = if folder:IsA("Folder") then folder:GetChildren() else { folder }
			for _, inst in inside do
				if not filed[folder.Name .. "/" .. inst.Name] then
					problem("kit extra " .. folder.Name .. "." .. inst.Name)
				end
			end
		end
	end
	if final and standIns > 0 then
		problem(standIns .. " stand-ins left")
	end
	return problems, standIns
end

function ClassGear._TestAttachOnly(rig: Model, classId: string): number
	assert(RunService:IsStudio(), "ClassGear._TestAttachOnly is Studio only")
	local gear = META.ClassGear
	local rows = if gear then gear.Pieces[classId] else nil
	if not gear or not rows then
		return 0
	end
	local added = 0
	for index, row in rows do
		if index > gear.MaxPerRig then
			break
		end
		if attach(gear, rig, classId, row) then
			added += 1
		end
	end
	return added
end

return ClassGear
