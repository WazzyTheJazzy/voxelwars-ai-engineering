--!strict
--[[
	GearHarness (Studio only)
	=========================
	C125, Slice 7's class gear (architecture-gear.md section 10), added to BotHarness the way ArenaHarness adds
	C124. Loaded by MetaHarness. With Theme.Polish on it adds C125: nine marks, each with its control run first,
	and ServerStorage.VoxelTest's GearMarks counts those passed. With it off only c114Gear exists.
	  Rows         ClassGear.Validate(Meta.ClassGear, ServerStorage.ClassGearKit, final) finds nothing; 8 classes,
	               the Knight 2 pieces and the others 3 (23); C40's Index arithmetic still holds (81 with
	               Theme.KitArt on, 44 with it off: gear adds no row); in play Assets.Gear holds the same keys.
	               Validate's rules include SheetIds (final) and, always, CardClips (REVISION 2). Control: a kit
	               copy without Gear_Knight_Shield
	  Mannequins   each Mannequin_<Id> wears exactly its rows, welded at the seats, the prop still in its right
	               arm, its feet on the pedestal; 23 in all. Control: a planted ClassGear_Test
	  Hub          the hub character is bare after every hub spawn, after a Locker equip (t125Hat) and after a
	               return from Training, and no gear is worn anywhere but on a mannequin or a class player in a
	               class match (hub bots included). Control: Dress on the hub character
	  Cards        CutsceneProbe's C125Cards readings, judged here. REVISION 2: the Knight card plays
	               Class_Knight_Card and every other card Class_<Id>. The low-end cards show the atlas the build
	               selects (IconRects.Atlas, as C52 reads it), which must be one with the gear Class_ cells (v5,
	               or v6 and v7, which keep them). Controls: the Knight card mounted with no clip plays
	               Class_Knight; the same low-end readings judged on atlas v3 are refused
	  Trial        Training's SetClass through every class: each life wears that class's rows and nothing of the
	               last. Control: the gear cleared after one respawn
	  Hat          the five Head rows planted on a bare rig as attachFiledHat does, every class dressed under
	               each: no head piece, every other row. The real path: the Beanie at its Worn row (t125Hat on;
	               with Theme.KitArt on, its kit Model at Theme.KitArt.Seats.Head)
	               and, once it is off, the head piece back after a respawn (t125Hat off, in Training).
	               Control: a planted ClassGear_Head under a hat
	  FirstPerson  CutsceneProbe's C125FirstPerson readings, judged here
	  Redress      twice the same, the Knight after the Tank, no class and an unknown class, the cap, every
	               GearWeld under a piece, on the live character and a Mannequin_Brawler copy. Control:
	               _TestAttachOnly twice
	  Match        Bed Wars: the player wears the first InMatchMaxPerRig rows of LoadoutService.ClassOf, bots
	               none, again after a death, and a box query finds no gear; a Duels start (meta) wears none;
	               the Workspace part counts. Control: bot @1 dressed. Since Q1 a Studio queue Bed Wars carries
	               its FillTo bots (3), so it keeps transport "queue" and runs the control on its own bot @1;
	               only under setFill { enabled = false } is it botless, and then its player is judged first
	               and a harness Bed Wars start carries the rest
	Commands: t125Begin { final? }, t125Hat { on }, t125Hats, t125Trial, t125Redress, t125Match, t125Tally,
	t125End, and with the switch off too c114Gear { start? } (send CutsceneProbe's C114Gear as client evidence
	first: it also wants the Knight card on Class_Knight). Nothing is written to the profile except
	t125Hat's real Locker equips and the Beanie it grants (it stays owned, as with C40); t125End puts the
	Head slot back as it was.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local IconRects = require(Shared:WaitForChild("IconRects"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local ClassGear: any = if Theme.Polish.Enabled
	then require(Shared:WaitForChild("ClassGear"))
	else nil

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local Participant = require(Server:WaitForChild("Participant"))
local StatsService = require(Services:WaitForChild("StatsService"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local TrainingService: any = if Theme.Polish.Enabled
	then require(Services:WaitForChild("TrainingService"))
	else nil
local BotHarness = require(script.Parent:WaitForChild("BotHarness"))

type Check = { pass: boolean, evidence: string }
type Mark = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }

local META = Config.Meta
local GEAR: any = META.ClassGear -- nil with Theme.Polish off
local CLASSES = META.Classes
local HAT_NAME = META.Character.HatName
local WORN_HEAD: { [string]: CFrame } = Theme.Voxel3D.Worn.Head
local GAPS = META.Remote.Gaps
local TRAINING_CLASS = Config.Training.ClassAttribute
local MARK_ATTRIBUTE = "GearMarks" -- on ServerStorage.VoxelTest: the C125 marks passed
local MARK_NAMES =
	{ "Rows", "Mannequins", "Hub", "Cards", "Trial", "Hat", "FirstPerson", "Redress", "Match" }
local EXPECTED_PIECES = 23
local KNIGHT_PIECES = 2 -- the Knight wears no helm (section 2)
local OTHER_PIECES = 3
-- C40's (MetaHarness INDEX_ALL_TOTAL): the All page's 8 classes and its chest rows, 81 with Theme.KitArt on
-- (Slice 12) and 44 with it off. Gear is not a cosmetic row, so it adds none.
local INDEX_ALL_TOTAL = if Theme.KitArt.Enabled then 81 else 44
local CONTROL_KEY = "Gear_Knight_Shield"
local CARD_CLASS = "Knight" -- the class with a card pose clip (REVISION 2)
local CARD_CLIP = "Class_Knight_Card" -- Meta.ClassGear.CardClips.Knight
local CARD_KEY_PREFIX = "Class_" -- a card with no CardClips row plays its key, Class_<Id>
local REAL_HAT = "Head_Beanie"
local OFFSET_TOLERANCE = 0.001
local PIVOT_TOLERANCE = 0.01
local FEET_TOLERANCE = 0.05
local LTM_HIDDEN = 0.99
local LTM_SHOWN = 0.01
local LOCKER_GAP = 0.3 -- past the Locker_Equip remote gap
local CLASS_GAP = GAPS.Training_SetClass + 0.02
local SPAWN_WAIT = 6
local DEATH_WAIT = 15 -- a Bed Wars death until the new life, bed standing
local HUB_SETTLE = 0.5 -- a hub spawn is read this long after CharacterAdded
local DUELS_SETTLE = 0.3
local C114_PREFIX = "ClassGear_" -- Meta.ClassGear.Prefix: with the switch off there are no rows to read
local C114_ASSETS = "Gear" -- Meta.ClassGear.AssetsFolder
local MANNEQUIN_PREFIX = "Mannequin_"
local LEG_NAMES = { "Left Leg", "Right Leg" }

local GearHarness = {}

local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local CHECKS: { [string]: () -> Check } = {}
local CHECK_IDS: { string } = {}

local marks: { [string]: Mark } = {}
local hub = {
	spawns = 0,
	spawnGear = 0,
	equipChecked = false,
	equipGear = 0,
	sawTraining = false,
	returned = false,
	returnGear = 0,
	controlFailed = false,
	outsiders = 0,
}
local hat: { [string]: any } = { savedHead = nil, beanie = nil, back = nil, synthetic = nil }
local watchers: { RBXScriptConnection } = {}

local function player(): Player?
	return Players:GetPlayers()[1]
end

local function result(pass: boolean, fmt: string, ...: any): Mark
	return { pass = pass, evidence = string.format(fmt, ...) }
end

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, 8), 1, {})
	return table.concat(shown, "; ")
		.. if #fails > 8 then string.format(" (+%d)", #fails - 8) else ""
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(0.1)
	end
	return test()
end

local function isGear(inst: Instance, prefix: string): boolean
	return string.sub(inst.Name, 1, #prefix) == prefix
end

-- The pieces on a rig, in child order: duplicates show as two entries.
local function wornList(rig: Instance): { { slot: string, key: string, part: Instance } }
	local out = {}
	for _, child in rig:GetChildren() do
		if isGear(child, GEAR.Prefix) then
			local key = child:GetAttribute(GEAR.PieceAttribute)
			table.insert(out, {
				slot = string.sub(child.Name, #GEAR.Prefix + 1),
				key = if type(key) == "string" then key else "",
				part = child,
			})
		end
	end
	return out
end

-- What Dress should leave, worked out here from the rows rather than by ClassGear.
local function expected(classId: string?, hatOn: boolean, cap: number): { [string]: string }
	local want: { [string]: string } = {}
	local rows = if classId then GEAR.Pieces[classId] else nil
	local n = 0
	for _, row in rows or {} do
		if n >= math.min(cap, GEAR.MaxPerRig) then
			break
		end
		if not (hatOn and GEAR.HatSkips[row.Slot]) then
			want[row.Slot] = row.Key
			n += 1
		end
	end
	return want
end

local function count(map: { [string]: any }): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end

-- "" when the rig wears exactly `want`, else what differs.
local function setDiff(rig: Instance, want: { [string]: string }): string
	local list = wornList(rig)
	local seen: { [string]: boolean } = {}
	local faults: { string } = {}
	for _, piece in list do
		if seen[piece.slot] then
			table.insert(faults, "twice " .. piece.slot)
		elseif want[piece.slot] ~= piece.key then
			table.insert(faults, "extra " .. piece.slot .. "=" .. piece.key)
		end
		seen[piece.slot] = true
	end
	for slot, key in want do
		if not seen[slot] then
			table.insert(faults, "missing " .. key)
		end
	end
	return table.concat(faults, ",")
end

local function hatOnRig(rig: Instance): boolean
	return rig:FindFirstChild(HAT_NAME) ~= nil
end

local function gearCount(rig: Instance?): number
	return if rig then #wornList(rig) else 0
end

local function cframeNear(a: CFrame, b: CFrame, tolerance: number): boolean
	local relative = a:ToObjectSpace(b)
	local _, angle = relative:ToAxisAngle()
	return relative.Position.Magnitude <= tolerance and math.abs(angle) <= tolerance
end

local function rowByKey(): { [string]: any }
	local out: { [string]: any } = {}
	for _, classId in CLASSES.Order do
		for _, row in GEAR.Pieces[classId] or {} do
			out[row.Key] = row
		end
	end
	return out
end

-- Every GearWeld in the rig is the child of a worn piece, joins it to its slot's part at its row's seat,
-- and holds the piece's pivot there.
local function weldFaults(rig: Instance): { string }
	local faults: { string } = {}
	local rows = rowByKey()
	for _, inst in rig:GetDescendants() do
		if inst:IsA("Weld") and inst.Name == GEAR.WeldName then
			local parent = inst.Parent
			if not parent or parent.Parent ~= rig or not isGear(parent, GEAR.Prefix) then
				table.insert(faults, "weld outside a piece")
			end
		end
	end
	for _, piece in wornList(rig) do
		local part = piece.part
		local row = rows[piece.key]
		local welds: { Weld } = {}
		for _, child in part:GetChildren() do
			if child:IsA("Weld") and child.Name == GEAR.WeldName then
				table.insert(welds, child)
			end
		end
		if not row or not part:IsA("BasePart") or #welds ~= 1 then
			table.insert(faults, piece.slot .. " welds " .. #welds)
			continue
		end
		local weld = welds[1]
		local attach = weld.Part0
		local seat = CFrame.new(row.Offset)
		if
			not attach
			or attach.Parent ~= rig
			or attach.Name ~= GEAR.Slots[row.Slot]
			or weld.Part1 ~= part
		then
			table.insert(faults, piece.slot .. " part0")
		elseif not cframeNear(weld.C0, seat, OFFSET_TOLERANCE) then
			table.insert(faults, piece.slot .. " C0")
		elseif not cframeNear(weld.C1, (part :: BasePart).PivotOffset, OFFSET_TOLERANCE) then
			table.insert(faults, piece.slot .. " C1")
		elseif
			((part :: BasePart):GetPivot().Position - (attach.CFrame * seat).Position).Magnitude
			> PIVOT_TOLERANCE
		then
			table.insert(faults, piece.slot .. " pivot")
		end
	end
	return faults
end

-- Gear worn anywhere but on a mannequin or on a class player's character in a class match.
local function outsiders(): { string }
	local out: { string } = {}
	local allowed: { [Instance]: boolean } = {}
	for _, p in Players:GetPlayers() do
		local match = MatchService.GetMatch(p)
		if p.Character and match and LoadoutService.Applies(match, p) then
			allowed[p.Character] = true
		end
	end
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("BasePart") and isGear(inst, GEAR.Prefix) then
			local owner = inst.Parent
			local mannequin = owner
				and owner.Parent
				and owner.Parent.Name == "HubActors"
				and isGear(owner, MANNEQUIN_PREFIX)
			if not owner or not (mannequin or allowed[owner]) then
				table.insert(out, if owner then owner:GetFullName() else inst:GetFullName())
			end
		end
	end
	return out
end

local function hubActors(): Instance?
	return workspace:FindFirstChild("HubActors")
end

-- ─── Rows ───────────────────────────────────────────────────────────────────

local function rowsMark(final: boolean): Mark
	local fails: { string } = {}
	local kit = ServerStorage:FindFirstChild(GEAR.KitFolder)
	local problems, standIns = ClassGear.Validate(GEAR, kit, final)
	for _, text in problems do
		table.insert(fails, text)
	end
	local total = 0
	for _, classId in CLASSES.Order do
		local n = #ClassGear.Pieces(classId)
		local want = if classId == "Knight" then KNIGHT_PIECES else OTHER_PIECES
		if n ~= want then
			table.insert(fails, classId .. " pieces " .. n)
		end
		total += n
	end
	if #CLASSES.Order ~= 8 or total ~= EXPECTED_PIECES then
		table.insert(fails, string.format("classes %d pieces %d", #CLASSES.Order, total))
	end
	local indexTotal = #CLASSES.Order
	for _, row in META.Cosmetics.List do
		if row.InIndex ~= false then
			indexTotal += 1
		end
	end
	if indexTotal ~= INDEX_ALL_TOTAL then
		table.insert(fails, "index total " .. indexTotal)
	end
	-- c114Gear reads these copies with the switch off, when the rows are nil: they must stay the rows' names.
	if GEAR.Prefix ~= C114_PREFIX or GEAR.AssetsFolder ~= C114_ASSETS then
		table.insert(fails, "c114 names " .. C114_PREFIX .. "/" .. C114_ASSETS)
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local copy = assets and assets:FindFirstChild(GEAR.AssetsFolder)
	local copied = 0
	if not copy then
		table.insert(fails, "no Assets." .. GEAR.AssetsFolder)
	else
		for _, inst in copy:GetDescendants() do
			if inst:IsA("BasePart") then
				copied += 1
			end
		end
		for _, classId in CLASSES.Order do
			local folder = copy:FindFirstChild(classId)
			for _, row in GEAR.Pieces[classId] or {} do
				local found = folder and folder:FindFirstChild(row.Key)
				if not found or not found:IsA("BasePart") then
					table.insert(fails, "copy lacks " .. row.Key)
				end
			end
		end
		if copied ~= total then
			table.insert(fails, "copy holds " .. copied)
		end
	end
	-- Control: the same rows against a kit copy that lacks one template.
	local controlProblems: { string } = {}
	if kit then
		local broken = kit:Clone()
		local knight = broken:FindFirstChild("Knight")
		local shield = knight and knight:FindFirstChild(CONTROL_KEY)
		if shield then
			shield:Destroy()
		end
		controlProblems = ClassGear.Validate(GEAR, broken, false)
		broken:Destroy()
	end
	local controlFailed = table.find(controlProblems, "no template " .. CONTROL_KEY) ~= nil
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	-- REVISION 2: the CardClips rows Validate held to the classes and AnimationDataCard (always).
	local cardClips: { string } = {}
	for classId, clip in if type(GEAR.CardClips) == "table" then GEAR.CardClips else {} do
		table.insert(cardClips, tostring(classId) .. "=" .. tostring(clip))
	end
	table.sort(cardClips)
	return result(
		#fails == 0,
		"pieces=%d standIns=%d final=%s copied=%d indexAll=%d cardClips=[%s] control=[%s] failed=[%s]",
		total,
		standIns,
		tostring(final),
		copied,
		indexTotal,
		table.concat(cardClips, ", "),
		table.concat(controlProblems, "; "),
		failList(fails)
	)
end

-- ─── Mannequins ─────────────────────────────────────────────────────────────

local function lowestY(part: BasePart): number
	local half = part.Size / 2
	local low = math.huge
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local corner = part.CFrame:PointToWorldSpace(half * Vector3.new(sx, sy, sz))
				low = math.min(low, corner.Y)
			end
		end
	end
	return low
end

local function mannequinFaults(rig: Model, classId: string): { string }
	local faults: { string } = {}
	local diff = setDiff(rig, expected(classId, false, GEAR.MaxPerRig))
	if diff ~= "" then
		table.insert(faults, diff)
	end
	for _, text in weldFaults(rig) do
		table.insert(faults, text)
	end
	local prop = rig:FindFirstChild("ClassProp")
	local propWeld = prop and prop:FindFirstChild("PropWeld")
	local arm = if propWeld and propWeld:IsA("Weld") then propWeld.Part0 else nil
	if not arm or arm.Name ~= "Right Arm" or arm.Parent ~= rig then
		table.insert(faults, "prop")
	end
	local map = workspace:FindFirstChild("Map")
	local bay = map and map:FindFirstChild("ClassesHall")
	bay = bay and bay:FindFirstChild("Bays")
	bay = bay and bay:FindFirstChild("Bay_" .. classId)
	local pedestal = bay and bay:FindFirstChild("Pedestal")
	local low = math.huge
	for _, name in LEG_NAMES do
		local leg = rig:FindFirstChild(name)
		if leg and leg:IsA("BasePart") then
			low = math.min(low, lowestY(leg))
		end
	end
	local top = if pedestal and pedestal:IsA("BasePart")
		then pedestal.Position.Y + pedestal.Size.Y / 2
		else nil
	if not top then
		table.insert(faults, "no pedestal")
	elseif math.abs(low - top) > FEET_TOLERANCE then
		table.insert(faults, string.format("feet %.3f off the pedestal", low - top))
	end
	return faults
end

local function mannequinsMark(): Mark
	local folder = hubActors()
	local brawler = folder and folder:FindFirstChild(MANNEQUIN_PREFIX .. CLASSES.Order[1])
	-- Control first: a stray piece on the first mannequin must fail it.
	local controlFailed = false
	if brawler and brawler:IsA("Model") then
		local planted = Instance.new("Part")
		planted.Name = GEAR.Prefix .. "Test"
		planted.Anchored = true
		planted.CanCollide = false
		planted.CanQuery = false
		planted.CanTouch = false
		planted.Parent = brawler
		controlFailed = #mannequinFaults(brawler, CLASSES.Order[1]) > 0
		planted:Destroy()
	end
	local fails: { string } = {}
	local pieces = 0
	for _, classId in CLASSES.Order do
		local rig = folder and folder:FindFirstChild(MANNEQUIN_PREFIX .. classId)
		if not rig or not rig:IsA("Model") then
			table.insert(fails, "no mannequin " .. classId)
			continue
		end
		pieces += gearCount(rig)
		for _, text in mannequinFaults(rig, classId) do
			table.insert(fails, classId .. ": " .. text)
		end
	end
	if pieces ~= EXPECTED_PIECES then
		table.insert(fails, "pieces " .. pieces)
	end
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	return result(
		#fails == 0,
		"mannequins=%d pieces=%d controlFailed=%s failed=[%s]",
		#CLASSES.Order,
		pieces,
		tostring(controlFailed),
		failList(fails)
	)
end

-- ─── Hub ────────────────────────────────────────────────────────────────────

local function observeHubSpawn(p: Player, character: Model)
	task.delay(HUB_SETTLE, function()
		if p.Character ~= character or p:GetAttribute("Mode") ~= nil then
			return
		end
		local n = gearCount(character)
		hub.spawns += 1
		hub.spawnGear += n
		if hub.sawTraining then
			hub.returned = true
			hub.returnGear += n
		end
		hub.outsiders = math.max(hub.outsiders, #outsiders())
	end)
end

local function watch(p: Player)
	for _, connection in watchers do
		connection:Disconnect()
	end
	table.clear(watchers)
	table.insert(
		watchers,
		p.CharacterAdded:Connect(function(character)
			observeHubSpawn(p, character)
		end)
	)
	table.insert(
		watchers,
		p:GetAttributeChangedSignal("Mode"):Connect(function()
			if p:GetAttribute("Mode") == "Training" then
				hub.sawTraining = true
			end
		end)
	)
end

local function hubMark(): Mark
	local fails: { string } = {}
	local now = #outsiders()
	hub.outsiders = math.max(hub.outsiders, now)
	if hub.spawns < 1 or hub.spawnGear > 0 then
		table.insert(fails, string.format("spawns %d gear %d", hub.spawns, hub.spawnGear))
	end
	if not hub.equipChecked or hub.equipGear > 0 then
		table.insert(
			fails,
			"locker equip " .. (if hub.equipChecked then hub.equipGear else "not run")
		)
	end
	if not hub.returned or hub.returnGear > 0 then
		table.insert(
			fails,
			"return from Training " .. (if hub.returned then hub.returnGear else "not seen")
		)
	end
	if hub.outsiders > 0 then
		table.insert(fails, "gear outside " .. hub.outsiders)
	end
	if not hub.controlFailed then
		table.insert(fails, "control")
	end
	return result(
		#fails == 0,
		"hubSpawns=%d equip=%s returned=%s outside=%d controlFailed=%s failed=[%s]",
		hub.spawns,
		tostring(hub.equipChecked),
		tostring(hub.returned),
		hub.outsiders,
		tostring(hub.controlFailed),
		failList(fails)
	)
end

-- ─── Cards and FirstPerson (client readings) ───────────────────────────────

local function cardFaults(reading: any, classId: string): { string }
	local faults: { string } = {}
	if type(reading) ~= "table" or reading.mounted ~= true then
		return { classId .. " not mounted" }
	end
	local want = expected(classId, false, GEAR.MaxPerRig)
	local worn = if type(reading.worn) == "table" then reading.worn else {}
	if reading.count ~= count(want) then
		table.insert(faults, classId .. " count " .. tostring(reading.count))
	end
	for slot, key in want do
		if worn[slot] ~= key then
			table.insert(faults, classId .. " lacks " .. key)
		end
	end
	if reading.added ~= count(want) then
		table.insert(faults, classId .. " GearAdded " .. tostring(reading.added))
	end
	if type(reading.ms) ~= "number" or reading.ms > GEAR.DressBudgetMs then
		table.insert(faults, classId .. " GearMs " .. tostring(reading.ms))
	end
	return faults
end

-- REVISION 2: the clip a card plays, the Knight's its CardClips pose and every other card's Class_<Id>.
local function clipFault(reading: any, classId: string): string?
	local want = if classId == CARD_CLASS then CARD_CLIP else CARD_KEY_PREFIX .. classId
	local clip = if type(reading) == "table" then reading.clip else nil
	return if clip == want then nil else classId .. " clip " .. tostring(clip)
end

-- An atlas whose Class_ cells wear the class gear: v5 (architecture-gear.md section 7) and the two that keep v5's
-- Class_ cells byte for byte, v6 (Slice 10 decision 17) and v7 (Slice 12 decision 10); v4 only as v5's rollback
-- (ATLAS_V5 = "").
local function gearCellAtlas(atlas: string): boolean
	if atlas == "" then
		return false
	end
	if atlas == IconRects.AtlasV5 or atlas == IconRects.AtlasV6 or atlas == IconRects.AtlasV7 then
		return true
	end
	return IconRects.AtlasV5 == "" and atlas == IconRects.AtlasV4
end

-- The low-end cards (no ViewportFrame): each class's icon is `atlas` at its Class_ cell.
local function lowEndFaults(lowEnd: any, atlas: string): { string }
	local faults: { string } = {}
	for _, classId in CLASSES.Order do
		local low = if type(lowEnd) == "table" then lowEnd[classId] else nil
		local rect = IconRects.Rects["Class_" .. classId]
		if
			type(low) ~= "table"
			or low.viewport == true
			or low.image ~= atlas
			or not rect
			or low.x ~= rect[1]
			or low.y ~= rect[2]
		then
			table.insert(faults, "low-end " .. classId)
		end
	end
	return faults
end

local function cardsMark(): Mark
	local e = evidence.C125Cards
	if type(e) ~= "table" or type(e.cards) ~= "table" then
		return result(false, "no client evidence: run CutsceneProbe C125Cards, then clientEvidence")
	end
	local fails: { string } = {}
	local worst = 0
	for _, classId in CLASSES.Order do
		for _, text in cardFaults(e.cards[classId], classId) do
			table.insert(fails, text)
		end
		local clipWhy = clipFault(e.cards[classId], classId)
		if clipWhy then
			table.insert(fails, clipWhy)
		end
		local card = e.cards[classId]
		if type(card) == "table" and type(card.ms) == "number" then
			worst = math.max(worst, card.ms)
		end
	end
	local control = e.control
	local controlFailed = type(control) == "table"
		and #cardFaults(control, tostring(control.classId)) > 0
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	-- The clip control: the Knight card mounted with no clip plays its key, which the Knight's reading refuses.
	local clipControl = e.clipControl
	local clipControlFailed = type(clipControl) == "table"
		and clipControl.clip == CARD_KEY_PREFIX .. CARD_CLASS
		and clipFault(clipControl, CARD_CLASS) ~= nil
	if not clipControlFailed then
		table.insert(fails, "clip control passed")
	end
	local knightCard = e.cards[CARD_CLASS]
	local locker = e.locker
	if type(locker) ~= "table" or locker.found ~= true or locker.gear ~= 0 then
		table.insert(fails, "locker rig " .. tostring(type(locker) == "table" and locker.gear))
	end
	-- The cards follow the atlas the build selects (IconRects.Atlas, the one C52 holds every live label to), which
	-- must carry the gear Class_ cells. Control: the same low-end readings judged on atlas v3 (flat Class_ cells)
	-- are refused for every card.
	local wantAtlas = IconRects.Atlas
	if not gearCellAtlas(wantAtlas) or type(e.atlas) ~= "table" or e.atlas.atlas ~= wantAtlas then
		table.insert(fails, "atlas")
	end
	for _, text in lowEndFaults(e.lowEnd, wantAtlas) do
		table.insert(fails, text)
	end
	local atlasControl = #lowEndFaults(e.lowEnd, IconRects.AtlasV3)
	local atlasControlFailed = not gearCellAtlas(IconRects.AtlasV3)
		and atlasControl == #CLASSES.Order
	if not atlasControlFailed then
		table.insert(fails, "atlas control passed")
	end
	if type(e.closed) ~= "table" or e.closed.rigs ~= 0 then
		table.insert(fails, "rigs after closing")
	end
	if e.names ~= true then
		table.insert(fails, "C114Gear names drifted from Meta.ClassGear")
	end
	return result(
		#fails == 0,
		"cards=%d worstMs=%.3f controlFailed=%s knightClip=%s clipControl=%s/%s locker=%s closedRigs=%s "
			.. "atlas=%s atlasControl=%d/%d failed=[%s]",
		count(e.cards),
		worst,
		tostring(controlFailed),
		tostring(type(knightCard) == "table" and knightCard.clip),
		tostring(type(clipControl) == "table" and clipControl.clip),
		tostring(clipControlFailed),
		tostring(type(locker) == "table" and locker.gear),
		tostring(type(e.closed) == "table" and e.closed.rigs),
		wantAtlas,
		atlasControl,
		#CLASSES.Order,
		failList(fails)
	)
end

local function hiddenFaults(reading: any): { string }
	if type(reading) ~= "table" or type(reading.count) ~= "number" or reading.count < 1 then
		return { "no gear on the character" }
	end
	if type(reading.minLtm) ~= "number" or reading.minLtm < LTM_HIDDEN then
		return { "shown " .. tostring(reading.minLtm) }
	end
	return {}
end

local function firstPersonMark(): Mark
	local e = evidence.C125FirstPerson
	if type(e) ~= "table" then
		return result(
			false,
			"no client evidence: run CutsceneProbe C125FirstPerson, then clientEvidence"
		)
	end
	local fails = hiddenFaults(e.first)
	if e.viewModelGear ~= 0 then
		table.insert(fails, "view model gear " .. tostring(e.viewModelGear))
	end
	local third = e.third
	if type(third) ~= "table" or type(third.maxLtm) ~= "number" or third.maxLtm > LTM_SHOWN then
		table.insert(fails, "third person " .. tostring(type(third) == "table" and third.maxLtm))
	end
	local controlFailed = #hiddenFaults(third) > 0
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	return result(
		#fails == 0,
		"class=%s pieces=%s firstMin=%s thirdMax=%s viewModel=%s controlFailed=%s failed=[%s]",
		tostring(e.trainingClass),
		tostring(type(e.first) == "table" and e.first.count),
		tostring(type(e.first) == "table" and e.first.minLtm),
		tostring(type(third) == "table" and third.maxLtm),
		tostring(e.viewModelGear),
		tostring(controlFailed),
		failList(fails)
	)
end

-- ─── Hat ────────────────────────────────────────────────────────────────────

-- As CosmeticService's attachFiledHat: a filed mesh, pivoted at the head's Worn row and welded on.
local function plantHat(rig: Model, hatId: string): BasePart?
	local head = rig:FindFirstChild("Head")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	local source = models and models:FindFirstChild(hatId)
	if not head or not head:IsA("BasePart") or not source or not source:IsA("BasePart") then
		return nil
	end
	local copy = source:Clone()
	copy.Anchored = false
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy.Massless = true
	copy:PivotTo(head.CFrame * WORN_HEAD[hatId])
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = copy
	weld.Parent = copy
	copy.Name = HAT_NAME
	copy.Parent = rig
	return copy
end

local function hatFaults(rig: Model, classId: string): { string }
	local faults: { string } = {}
	if rig:FindFirstChild(GEAR.Prefix .. "Head") then
		table.insert(faults, classId .. " head piece under a hat")
	end
	local diff = setDiff(rig, expected(classId, true, GEAR.MaxPerRig))
	if diff ~= "" then
		table.insert(faults, classId .. " " .. diff)
	end
	return faults
end

local function sortedHats(): { string }
	local ids: { string } = {}
	for id in WORN_HEAD do
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids
end

local function hatMark(): Mark
	local fails: { string } = {}
	local synthetic = hat.synthetic
	if not synthetic then
		table.insert(fails, "t125Hats not run")
	elseif not synthetic.pass then
		table.insert(fails, "hats: " .. synthetic.evidence)
	end
	if not hat.beanie or not hat.beanie.pass then
		table.insert(fails, "Beanie " .. (if hat.beanie then hat.beanie.evidence else "not run"))
	end
	if not hat.back or not hat.back.pass then
		table.insert(
			fails,
			"head piece back " .. (if hat.back then hat.back.evidence else "not run")
		)
	end
	return result(
		#fails == 0,
		"hats=%s beanie=%s back=%s failed=[%s]",
		if synthetic then synthetic.evidence else "-",
		if hat.beanie then hat.beanie.evidence else "-",
		if hat.back then hat.back.evidence else "-",
		failList(fails)
	)
end

-- ─── Redress ────────────────────────────────────────────────────────────────

local function redressFaults(rig: Model, classId: string?): { string }
	local faults: { string } = {}
	local want = expected(classId, hatOnRig(rig), GEAR.MaxPerRig)
	local diff = setDiff(rig, want)
	if diff ~= "" then
		table.insert(faults, tostring(classId) .. " " .. diff)
	end
	if gearCount(rig) > GEAR.MaxPerRig then
		table.insert(faults, "over the cap")
	end
	for _, text in weldFaults(rig) do
		table.insert(faults, tostring(classId) .. " " .. text)
	end
	return faults
end

local function redressRun(rig: Model, label: string): ({ string }, boolean)
	local fails: { string } = {}
	ClassGear.Clear(rig)
	ClassGear._TestAttachOnly(rig, "Brawler")
	ClassGear._TestAttachOnly(rig, "Brawler")
	local controlFailed = #redressFaults(rig, "Brawler") > 0
	local function step(classId: string?, cap: number?, name: string)
		ClassGear.Dress(rig, classId, cap)
		for _, text in redressFaults(rig, classId) do
			table.insert(fails, label .. " " .. name .. ": " .. text)
		end
	end
	step("Tank", nil, "Tank")
	local first = setDiff(rig, {})
	step("Tank", nil, "Tank again")
	if setDiff(rig, {}) ~= first then
		table.insert(fails, label .. " twice differs")
	end
	step("Knight", nil, "Knight after Tank")
	step(nil, nil, "nil")
	step("Nobody", nil, "Nobody")
	step("Tank", 99, "cap")
	if gearCount(rig) > 0 and gearCount(rig) ~= count(expected("Tank", hatOnRig(rig), 99)) then
		table.insert(fails, label .. " cap count")
	end
	return fails, controlFailed
end

-- ─── Commands ───────────────────────────────────────────────────────────────

local function inHub(p: Player): boolean
	return p:GetAttribute("Mode") == nil and MatchService.GetMatch(p) == nil
end

-- The live character's gear put back as play leaves it: dressed in a class match, bare anywhere else.
local function restoreLive(p: Player)
	local character = p.Character
	local match = MatchService.GetMatch(p)
	if not character then
		return
	end
	if match and LoadoutService.Applies(match, p) then
		ClassGear.Dress(character, LoadoutService.ClassOf(match, p), GEAR.InMatchMaxPerRig)
	else
		ClassGear.Clear(character)
	end
end

handlers.t125Begin = function(args)
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	table.clear(marks)
	for key, value in { spawns = 0, spawnGear = 0, equipGear = 0, returnGear = 0, outsiders = 0 } do
		(hub :: any)[key] = value
	end
	hub.equipChecked, hub.sawTraining, hub.returned, hub.controlFailed = false, false, false, false
	hat.beanie, hat.back, hat.synthetic = nil, nil, nil
	evidence.C125Cards, evidence.C125FirstPerson = nil, nil
	watch(p)
	if inHub(p) and p.Character then
		local character = p.Character
		hub.spawns += 1
		hub.spawnGear += gearCount(character)
		ClassGear.Dress(character, "Brawler")
		hub.controlFailed = #outsiders() > 0
		ClassGear.Clear(character)
	end
	marks.Rows = rowsMark(args.final == true)
	marks.Mannequins = mannequinsMark()
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	return {
		ok = true,
		hubControlFailed = hub.controlFailed,
		rows = marks.Rows,
		mannequins = marks.Mannequins,
	}
end

handlers.t125Hat = function(args)
	local p = player()
	local profile = if p then StatsService.Read(p) else nil
	if not p or not profile then
		return { ok = false, error = "no player" }
	end
	if args.on == true then
		if hat.savedHead == nil then
			hat.savedHead = profile.Equipped.Head or ""
		end
		StatsService._Test.Grant(p, { { Op = "Own", Set = "Cosmetics", Id = REAL_HAT } })
		task.wait(LOCKER_GAP)
		CosmeticService._TestEquip(p, "Head", REAL_HAT)
		task.wait(LOCKER_GAP)
		local character = p.Character
		local head = character and character:FindFirstChild("Head")
		local worn = character and character:FindFirstChild(HAT_NAME)
		local off = math.huge
		-- With Theme.KitArt on the hat is its kit Model, worn by its Handle at the kit seat (architecture-kit.md 7).
		local seat = if KitAssets.Enabled()
			then CFrame.new(Theme.KitArt.Seats.Head)
			else WORN_HEAD[REAL_HAT]
		if
			head
			and head:IsA("BasePart")
			and worn
			and (worn:IsA("BasePart") or worn:IsA("Model"))
		then
			off = ((worn :: PVInstance):GetPivot().Position - (head.CFrame * seat).Position).Magnitude
		end
		local gear = gearCount(character)
		hat.beanie = result(
			off <= PIVOT_TOLERANCE and (not inHub(p) or gear == 0),
			"pivot off %.4f gear %d",
			off,
			gear
		)
		if inHub(p) then
			hub.equipChecked = true
			hub.equipGear = gear
		end
		markBaseline()
		return { ok = true, beanie = hat.beanie, inHub = inHub(p) }
	end
	-- Off. Locker_Equip refuses in a match (RateLimiter.Guard's needsHub), so there the Head slot is emptied
	-- in the profile as metaGrant's wear does; t125End puts the saved hat back either way.
	local match = MatchService.GetMatch(p)
	if match then
		StatsService._Test.Grant(p, { { Op = "Set", Path = "Equipped.Head", Value = "" } })
	else
		CosmeticService._TestEquip(p, "Head", false)
		task.wait(LOCKER_GAP)
	end
	if not match or match.Mode.Id ~= "Training" then
		markBaseline()
		return { ok = true, back = "the head piece shows on the next Training life" }
	end
	local classId = LoadoutService.ClassOf(match, p)
	local before = p.Character
	task.wait(CLASS_GAP)
	TrainingService.SetClass(p, classId)
	waitFor(SPAWN_WAIT, function()
		return p.Character ~= before and p.Character ~= nil and gearCount(p.Character) > 0
	end)
	local character = p.Character
	local want = expected(classId, false, GEAR.InMatchMaxPerRig)
	local diff = if character then setDiff(character, want) else "no character"
	local headWanted = want.Head ~= nil
	hat.back = result(
		character ~= before
			and diff == ""
			and character ~= nil
			and not hatOnRig(character)
			and (not headWanted or character:FindFirstChild(GEAR.Prefix .. "Head") ~= nil),
		"%s head=%s diff=[%s]",
		classId,
		tostring(want.Head),
		diff
	)
	markBaseline()
	return { ok = true, back = hat.back }
end

handlers.t125Hats = function()
	local rig = CharacterRig.Build()
	local fails: { string } = {}
	local combos = 0
	-- Control first: a head piece left under a hat must fail.
	local controlFailed = false
	local first = sortedHats()[1]
	local planted = if first then plantHat(rig, first) else nil
	if planted then
		ClassGear.Dress(rig, CLASSES.Order[1])
		local stray = Instance.new("Part")
		stray.Name = GEAR.Prefix .. "Head"
		stray:SetAttribute(GEAR.PieceAttribute, "Test")
		stray.Parent = rig
		controlFailed = #hatFaults(rig, CLASSES.Order[1]) > 0
		stray:Destroy()
		planted:Destroy()
	end
	for _, hatId in sortedHats() do
		local worn = plantHat(rig, hatId)
		if not worn then
			table.insert(fails, "no model " .. hatId)
			continue
		end
		for _, classId in CLASSES.Order do
			ClassGear.Dress(rig, classId)
			for _, text in hatFaults(rig, classId) do
				table.insert(fails, hatId .. " " .. text)
			end
			combos += 1
		end
		ClassGear.Clear(rig)
		worn:Destroy()
	end
	rig:Destroy()
	local want = count(WORN_HEAD) * #CLASSES.Order
	if combos ~= want then
		table.insert(fails, string.format("combos %d of %d", combos, want))
	end
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	hat.synthetic = result(
		#fails == 0,
		"combos=%d controlFailed=%s failed=[%s]",
		combos,
		tostring(controlFailed),
		failList(fails)
	)
	return { ok = true, hats = hat.synthetic }
end

handlers.t125Trial = function()
	local p = player()
	local match = if p then MatchService.GetMatch(p) else nil
	if not p or not match or match.Mode.Id ~= "Training" then
		return { ok = false, error = "needs the player in Training" }
	end
	local startClass = LoadoutService.ClassOf(match, p)
	local function life(classId: string): (Model?, { [string]: string })
		local before = p.Character
		task.wait(CLASS_GAP)
		TrainingService.SetClass(p, classId)
		local want: { [string]: string } = {}
		waitFor(SPAWN_WAIT, function()
			local character = p.Character
			if not character or character == before then
				return false
			end
			want = expected(classId, hatOnRig(character), GEAR.InMatchMaxPerRig)
			return setDiff(character, want) == ""
		end)
		local character = p.Character
		return if character ~= before then character else nil, want
	end
	-- Control first: one life with its gear cleared before the reading.
	local controlCharacter, controlWant = life(CLASSES.Order[1])
	if controlCharacter then
		ClassGear.Clear(controlCharacter)
	end
	local controlFailed = not controlCharacter or setDiff(controlCharacter, controlWant) ~= ""
	local fails: { string } = {}
	local lives = 0
	for _, classId in CLASSES.Order do
		local character, want = life(classId)
		if not character then
			table.insert(fails, classId .. " no respawn")
			continue
		end
		lives += 1
		local diff = setDiff(character, want)
		if diff ~= "" then
			table.insert(fails, classId .. " " .. diff)
		end
		if p:GetAttribute(TRAINING_CLASS) ~= classId then
			table.insert(
				fails,
				classId .. " attribute " .. tostring(p:GetAttribute(TRAINING_CLASS))
			)
		end
	end
	life(startClass)
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	marks.Trial = result(
		#fails == 0,
		"lives=%d hat=%s controlFailed=%s back=%s failed=[%s]",
		lives,
		tostring(p.Character ~= nil and hatOnRig(p.Character)),
		tostring(controlFailed),
		startClass,
		failList(fails)
	)
	return { ok = true, trial = marks.Trial }
end

handlers.t125Redress = function()
	local p = player()
	local character = if p then p.Character else nil
	local folder = hubActors()
	local source = folder and folder:FindFirstChild(MANNEQUIN_PREFIX .. CLASSES.Order[1])
	if not p or not character or not source then
		return { ok = false, error = "needs a character and Mannequin_" .. CLASSES.Order[1] }
	end
	local archivable = source.Archivable
	source.Archivable = true
	local copy = source:Clone()
	source.Archivable = archivable
	local fails: { string } = {}
	local liveFails, liveControl = redressRun(character, "live")
	restoreLive(p)
	local copyFails, copyControl = {}, false
	if copy and copy:IsA("Model") then
		copyFails, copyControl = redressRun(copy, "mannequin")
		copy:Destroy()
	else
		table.insert(fails, "no mannequin copy")
	end
	table.move(liveFails, 1, #liveFails, #fails + 1, fails)
	table.move(copyFails, 1, #copyFails, #fails + 1, fails)
	if not liveControl or not copyControl then
		table.insert(fails, "control passed")
	end
	marks.Redress = result(
		#fails == 0,
		"live=%d mannequin=%d controlFailed=%s/%s failed=[%s]",
		#liveFails,
		#copyFails,
		tostring(liveControl),
		tostring(copyControl),
		failList(fails)
	)
	return { ok = true, redress = marks.Redress }
end

local function botsBare(match: any): (boolean, number)
	local bots = 0
	for _, member in match.Players do
		if Participant.IsBot(member) then
			bots += 1
			if gearCount(Participant.Character(member)) > 0 then
				return false, bots
			end
		end
	end
	return true, bots
end

local function workspaceCounts(): (number, number)
	local parts, gear = 0, 0
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("BasePart") then
			parts += 1
			if isGear(inst, GEAR.Prefix) then
				gear += 1
			end
		end
	end
	return parts, gear
end

handlers.t125Match = function()
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	local match = MatchService.GetMatch(p)
	local transport = if match and match.Source == "harness" then "harness Bed Wars" else "queue"
	local hasBot = false
	for _, member in if match then match.Players else {} do
		if Participant.IsBot(member) then
			hasBot = true
			break
		end
	end
	local fails: { string } = {}
	local queueJudged = false
	if match and match.Mode.Id == "BedWars" and match.Source ~= "harness" and not hasBot then
		-- A botless queue Bed Wars (only under setFill { enabled = false }: since Q1 the Studio queue carries its
		-- FillTo bots) cannot run the control, so the fallback below takes it.
		-- Its player is judged first: a queue-only dressing failure is never traded for a harness pass.
		local queueClass = LoadoutService.ClassOf(match, p)
		local function queueDressed(): string
			local character = p.Character
			if not character then
				return "no character"
			end
			return setDiff(
				character,
				expected(queueClass, hatOnRig(character), GEAR.InMatchMaxPerRig)
			)
		end
		waitFor(SPAWN_WAIT, function()
			return queueDressed() == ""
		end)
		local queueDiff = queueDressed()
		if queueDiff ~= "" then
			table.insert(fails, "queue player " .. queueDiff)
		end
		queueJudged = true
	end
	-- The control needs a bot: a queue Bed Wars with its FillTo bots keeps transport "queue" and runs it on its
	-- own bot @1; a botless one (setFill { enabled = false }) takes the harness fallback too.
	if not match or match.Mode.Id ~= "BedWars" or not hasBot then
		local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
		if not started.ok then
			return { ok = false, error = "Bed Wars did not start: " .. tostring(started.error) }
		end
		transport = if queueJudged
			then "queue player, then harness Bed Wars"
			else "harness Bed Wars"
		match = MatchService.GetMatch(p)
	end
	if not match then
		return { ok = false, error = "no match" }
	end
	local bedWars = match
	local classId = LoadoutService.ClassOf(bedWars, p)
	local function dressedNow(): string
		local character = p.Character
		if not character then
			return "no character"
		end
		return setDiff(character, expected(classId, hatOnRig(character), GEAR.InMatchMaxPerRig))
	end
	waitFor(SPAWN_WAIT, function()
		return dressedNow() == ""
	end)
	-- Control first: a dressed bot must fail "bots wear none".
	local bot = Participant.FindByRef("@1", bedWars)
	local botCharacter = if bot then Participant.Character(bot) else nil
	local controlFailed = false
	if botCharacter then
		ClassGear.Dress(botCharacter, "Brawler")
		controlFailed = not (botsBare(bedWars))
		ClassGear.Clear(botCharacter)
	end
	local diff = dressedNow()
	if diff ~= "" then
		table.insert(fails, "player " .. diff)
	end
	local bare, bots = botsBare(bedWars)
	if not bare then
		table.insert(fails, "a bot wears gear")
	end
	local character = p.Character
	if character then
		local cf, size = character:GetBoundingBox()
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { character }
		for _, part in workspace:GetPartBoundsInBox(cf, size, params) do
			if isGear(part, GEAR.Prefix) then
				table.insert(fails, "query found " .. part.Name)
				break
			end
		end
	end
	local classPlayers = 0
	for _, member in bedWars.Players do
		if LoadoutService.Applies(bedWars, member) then
			classPlayers += 1
		end
	end
	local workspaceParts, gearParts = workspaceCounts()
	if gearParts > classPlayers * GEAR.InMatchMaxPerRig + EXPECTED_PIECES then
		table.insert(fails, "gear parts " .. gearParts)
	end
	-- A death: the next life is dressed again.
	local humanoid = Participant.Humanoid(p)
	local before = p.Character
	if humanoid then
		humanoid.Health = 0
	end
	local respawned = waitFor(DEATH_WAIT, function()
		return p.Character ~= before and p.Character ~= nil and dressedNow() == ""
	end)
	if not respawned then
		table.insert(fails, "after a death " .. dressedNow())
	end
	-- Duels with meta: not a class mode, so bare.
	local duels = api.start({ mode = "Duels", bots = 1, meta = true, brains = "idle" })
	task.wait(DUELS_SETTLE)
	local duelsGear = gearCount(p.Character)
	if not duels.ok then
		table.insert(fails, "Duels did not start: " .. tostring(duels.error))
	elseif duelsGear > 0 then
		table.insert(fails, "Duels gear " .. duelsGear)
	end
	if duels.ok then
		api.stop({})
	end
	if transport ~= "queue" and bedWars.State ~= "Closed" then
		MatchService.Close(bedWars)
	end
	if not controlFailed then
		table.insert(fails, "control passed")
	end
	marks.Match = result(
		#fails == 0,
		"class=%s bots=%d respawned=%s duelsGear=%d workspaceParts=%d gearParts=%d classPlayers=%d "
			.. "transport=%s controlFailed=%s failed=[%s]",
		classId,
		bots,
		tostring(respawned),
		duelsGear,
		workspaceParts,
		gearParts,
		classPlayers,
		transport,
		tostring(controlFailed),
		failList(fails)
	)
	return {
		ok = true,
		match = marks.Match,
		workspaceParts = workspaceParts,
		gearParts = gearParts,
	}
end

local function allMarks(): { [string]: Mark }
	local out: { [string]: Mark } = table.clone(marks)
	out.Hub = hubMark()
	out.Cards = cardsMark()
	out.FirstPerson = firstPersonMark()
	out.Hat = hatMark()
	return out
end

local function tally(): (number, { [string]: Mark })
	local all = allMarks()
	local n = 0
	for _, name in MARK_NAMES do
		if all[name] and all[name].pass then
			n += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, n)
	return n, all
end

handlers.t125Tally = function()
	local n, all = tally()
	return { ok = true, marks = n, of = #MARK_NAMES, results = all }
end

handlers.t125End = function()
	local p = player()
	if p and hat.savedHead ~= nil then
		StatsService._Test.Grant(
			p,
			{ { Op = "Set", Path = "Equipped.Head", Value = hat.savedHead } }
		)
		if p.Character and inHub(p) then
			CosmeticService.Dress(p, p.Character, nil)
		end
		StatsService._Test.SaveNow(p)
		hat.savedHead = nil
	end
	for _, connection in watchers do
		connection:Disconnect()
	end
	table.clear(watchers)
	local n = tally()
	markBaseline()
	return { ok = true, marks = n }
end

CHECKS.C125 = function(): Check
	local n, all = tally()
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = all[name]
		table.insert(
			parts,
			name
				.. "="
				.. (if m then (if m.pass then "pass" else "FAIL " .. m.evidence) else "not run")
		)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format("GearMarks %d of %d; ", n, #MARK_NAMES)
			.. table.concat(parts, " | "),
	}
end

-- ─── C114: the switch off ───────────────────────────────────────────────────

-- With Theme.Polish off: no gear anywhere, no boot copy, no rows, the v5 atlas unused, the mannequins as before
-- (rig plus ClassProp), and a Bed Wars start with meta dresses no one. With it on the readings name the gear.
handlers.c114Gear = function(args)
	local fails: { string } = {}
	local worn = 0
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("BasePart") and isGear(inst, C114_PREFIX) then
			worn += 1
		end
	end
	if worn > 0 then
		table.insert(fails, "gear worn " .. worn)
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets and assets:FindFirstChild(C114_ASSETS) then
		table.insert(fails, "Assets." .. C114_ASSETS .. " exists")
	end
	if META.ClassGear ~= nil then
		table.insert(fails, "Meta.ClassGear set")
	end
	if IconRects.AtlasV5 ~= "" and IconRects.Atlas == IconRects.AtlasV5 then
		table.insert(fails, "atlas v5 in use")
	end
	local folder = hubActors()
	for _, classId in CLASSES.Order do
		local rig = folder and folder:FindFirstChild(MANNEQUIN_PREFIX .. classId)
		if not rig then
			table.insert(fails, "no mannequin " .. classId)
		elseif not rig:FindFirstChild("ClassProp") then
			table.insert(fails, classId .. " prop")
		else
			for _, child in rig:GetChildren() do
				if isGear(child, C114_PREFIX) then
					table.insert(fails, classId .. " wears " .. child.Name)
				end
			end
		end
	end
	-- REVISION 2: the Knight card plays Class_Knight with the switch off. The reading is CutsceneProbe's C114Gear,
	-- sent as clientEvidence first; with Voxel3D on the card is a 3D rig and must have mounted. No reading passes.
	local client = evidence.C114Gear
	local knightCard = if type(client) == "table" then client.knightCard else nil
	if type(client) ~= "table" then
		table.insert(fails, "no C114Gear client evidence")
	elseif Theme.Voxel3D.Enabled and client.knightMounted ~= true then
		table.insert(fails, "Knight card not mounted")
	elseif client.knightMounted == true and knightCard ~= CARD_KEY_PREFIX .. CARD_CLASS then
		table.insert(fails, "Knight card clip " .. tostring(knightCard))
	end
	local matchGear: number? = nil
	if args.start ~= false then
		local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
		if started.ok then
			local p = player()
			task.wait(DUELS_SETTLE)
			matchGear = 0
			for _, child in if p and p.Character then p.Character:GetChildren() else {} do
				if isGear(child, C114_PREFIX) then
					matchGear += 1
				end
			end
			api.stop({})
		else
			table.insert(fails, "Bed Wars did not start: " .. tostring(started.error))
		end
		if matchGear and matchGear > 0 then
			table.insert(fails, "Bed Wars gear " .. matchGear)
		end
	end
	return {
		ok = true,
		polish = Theme.Polish.Enabled,
		pass = #fails == 0,
		worn = worn,
		matchGear = matchGear,
		clientEvidence = type(client) == "table",
		knightCard = knightCard,
		fails = fails,
	}
end

-- ─── Entry ──────────────────────────────────────────────────────────────────

function GearHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(ServerStorage:FindFirstChild("VoxelTest"), "GearHarness runs in Studio only")
	evidence = deps.Evidence
	markBaseline = deps.Mark
	local mine: { [string]: Handler } = { c114Gear = handlers.c114Gear }
	local checks: { [string]: (any) -> Check } = {}
	if ClassGear and GEAR then
		mine = handlers
		table.insert(CHECK_IDS, "C125")
		checks.C125 = function(): Check
			local ok, r = pcall(CHECKS.C125)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end
	end
	api = BotHarness.Extend({ checkIds = CHECK_IDS, checks = checks, handlers = mine })
end

return GearHarness
