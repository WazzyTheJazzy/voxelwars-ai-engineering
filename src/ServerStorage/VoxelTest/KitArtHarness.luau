--!strict
--[[
	KitArtHarness (Studio only)
	===========================
	C130 part 1, Slice 8a's kit art (architecture-kit.md, Checks), added to BotHarness the way GearHarness adds
	C125. Loaded by MetaHarness with Theme.KitArt on or off. With it on it adds C130: eight marks, each running its
	control inside the mark, and a mark passes only when its control failed and its real path passed.
	ServerStorage.VoxelTest's KitArtMarks counts them. With it off only c114Kit exists.
	  Rows        KitAssets.ValidateRows(Theme.KitArt) finds nothing, and the census holds: every Head, Cape and
	              Outfit row (Id and Cos_<Id>) is a Wearables key, every item, the bow keys and the keeper props
	              are Items keys, every crate's Chest_ a Chests key, the ModelKeys of Cos_Head_/Cos_Cape_ name the
	              Cosmetics id, and no Assets.Models child but Head_/CapeMesh_/Cape_ maps to Wearables. Control:
	              Item_ added to Wearables flags every item
	  Families    KitAssets._Resolve on a fixture tree, switch on and off. Control: Wearables with Fallback on
	              resolves Head_C to the voxel Models.Head_C
	  Boot        the boot copy: KitArt ran, Wearables' part count and names equal the source's (the client's
	              names too, C130Client), only families with a source were copied, Init returns its first Report,
	              no stand-in skipped in Studio. Control: a KitArtControl part added to the source is a mismatch
	  Rollback    with KitAssets._SetEnabled(false) every census key resolves to Assets.Models[key] exactly, here
	              and on the client; Theme.KitArt.Enabled is Studio and Polish and Voxel3D. Control: switch on,
	              every Head and Cape key differs (here and on the client)
	  Sites       all ten lookups read through KitAssets, by KitProbe clones: the worn Locker hat and cape, the
	              keeper prop on a scratch rig, the held sword and bow in a harness Bed Wars start, and on the
	              client Icon3D, RigPreview, BowRig (Scale 0.5), the cutscene chest and rising item, Preload's
	              warm chest and the first FlyingArrow. Control: with the switch off the held sword (here) and
	              the Icon3D item (client) carry no probe
	  WearOnly    every Head, Cape and Outfit row resolves under Assets.Wearables; the player's worn hat, cape and
	              outfit (Slice 10: t130Begin wears Outfit_Knight_SquiresGambeson, and with the Outfit slot and
	              none worn the mark fails) and every hub bot's hat and cape are kit Models; a hidden Head_Beanie
	              template wears nothing and warns, and comes back; on the client the Locker cape cards hold kit
	              Models, a hidden template mounts nothing, the worn pieces carry KitKey. Control: switch off, the
	              hat is the voxel mesh
	  ServerOnly  no Armor anywhere a client can see (client: ServerStorage empty, no KitFamily Armor, no
	              Assets.Armor); KitArt.Armor returns nil without error. Control: the client's detector counts 1
	              on a fixture Armor part
	  Templates   KitArt.Validate(ServerStorage.KitArt) finds nothing, in final mode once no stand-in is left
	              (Slice 10); every Head, Cape and Outfit row has a template in the source and in the copy.
	              Control: a Head_Beanie clone with a Weld and no Handle has at least 2 problems (same mode)
	Client readings arrive as clientEvidence: CutsceneProbe's C130Client (with the Locker open on its Cape tab),
	C130ArrowRead (after C130ArrowArm and this module's t130Arrow) and C130Worn.
	Commands: t130Begin, t130Arrow, t130Server, t130Tally, t130End, check C130, and with the switch on or off
	c114Kit { start? }. Probes are run-time clones carrying KitProbe = true; t130End proves none is left. Nothing
	is written to the profile except the Head_Beanie and Cape_Red it grants (they stay owned, as C40's) and, while
	Meta.Slots has Outfit (Slice 10), Equipped.Outfit = Outfit_Knight_SquiresGambeson, worn by a Set and never
	owned; t130End puts the Head, Cape and Outfit slots back. KitArtHarness.PureMarks() runs Rows, Families and
	Templates for an Edit-mode check.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local IconRects = require(Shared:WaitForChild("IconRects"))
local Items = require(Shared:WaitForChild("Items"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local KitArt = require(Services:WaitForChild("KitArt"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }

local META = Config.Meta
local ROWS = Theme.KitArt
local ATTR = ROWS.Attributes
local BOW = Config.Combat.Bow
local HAT_NAME = META.Character.HatName
local CAPE_NAME = "Cosmetic_Cape" -- CosmeticService's worn cape
local OUTFIT_NAME = Theme.Wardrobe.Wear.OutfitName -- Shared.Wear's worn outfit (Slice 10)
local HELD_NAME = "HeldItem" -- InventoryService's held part
local IDLE_ATTRIBUTE = "AnimIdle" -- BotService.AttachKeeperProps reads it
local MARK_ATTRIBUTE = "KitArtMarks" -- on ServerStorage.VoxelTest: the C130 marks passed
local MARK_NAMES =
	{ "Rows", "Families", "Boot", "Rollback", "Sites", "WearOnly", "ServerOnly", "Templates" }
local PROBE = "KitProbe"
local WEARABLES = "Wearables"
local ITEMS = "Items"
local CHESTS = "Chests"
local REAL_HAT = "Head_Beanie"
local REAL_CAPE = "Cape_Red"
local PROBE_ITEM = "WoodSword"
local PROBE_GUN = "Gun"
local PROBE_PROP = "Prop_Hammer"
local ARMOR_KEY = "Armor_Iron"
local HIDDEN_SUFFIX = "_Hidden"
local CONTROL_PART = "KitArtControl"
local CONTROL_WELD = "KitArtControlWeld"
local FIXTURE_NAME = "KitArtFixture"
local ITEM_PREFIX = "Item_"
local COS_PREFIX = "Cos_"
local CHEST_PREFIX = "Chest_"
local WORN_MODEL_PREFIXES = { "Head_", "CapeMesh_", "Cape_" } -- the Models children that may map to Wearables
local VOXEL_WORN_PREFIXES = { "Head_", "CapeMesh_" } -- a worn part with such a Models name is voxel
local MODEL_KEY_PREFIXES = { "Cos_Head_", "Cos_Cape_" }
local HEAD_CAPE_SLOTS: { [string]: boolean } = { Head = true, Cape = true }
local BOW_SCALE = 0.5 -- C130Client's Bow_Stave probe is twice the voxel's size
local SCALE_TOLERANCE = 0.001
local ARROW_ID = 990001
local ARROW_LIFT = Vector3.new(0, 20, 0)
local ARROW_VELOCITY = Vector3.new(0, 40, 0)
local LOCKER_GAP = 0.3 -- past the Locker_Equip remote gap
local HELD_SETTLE = Config.Inventory.HeldRefreshDelay + 0.1
local MATCH_SETTLE = 0.3
local LOBBY_WAIT = 15
local HUB_BOTS_ON = 2
local HUB_BOT_WAIT = 8
local CONTROL_MIN_PROBLEMS = 2 -- Templates' control: the Weld and the missing Handle
-- c114Kit's Slice 10 readings (decisions 1, 16, 17). MetaConfig's SLICE10_WEAR ids are rows only while Theme.KitArt
-- is on. The switch-on run (the readings' control) finds all 16 in Cosmetics.Rows, so a list drifting from MetaConfig
-- shows there.
local SLICE10_WEAR_IDS = {
	"Head_AcornCap",
	"Head_StrawSunHat",
	"Head_Nightcap",
	"Head_BoleteCap",
	"Head_TrapperHat",
	"Head_CaptainsTricorn",
	"Head_StargazerHat",
	"Head_AntlerCrown",
	"Head_EmberLanternCrown",
	"Head_PrismHalo",
	"Cape_PlaidCloak",
	"Cape_Thunder",
	"Cape_Void",
	"Cape_Patchwork",
	"Cape_Banner",
	"Cape_Frost",
}
local OUTFIT_SLOT = "Outfit"
local OUTFIT_OWNED = "Outfit_Knight_SquiresGambeson" -- the schema fixtures' ids (C152 Schema's)
local OUTFIT_UNOWNED = "Outfit_Brawler_ScrappersGi"
local OUTFIT_SCHEMA = 3 -- the fixtures' stamp: Release 1 (v3) records (they load at v4 since K3b, ask 53)
local FAIL_LIST_MAX = 8
local POLL_SECONDS = 0.1 -- waitFor's test interval

local KitArtHarness = {}

local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local marks: { [string]: Mark } = {}
local serverBootNames: { string }? = nil
local saved: { [string]: string } = {}
local planted: { Instance } = {}
local liveDeps: any = nil

-- The services a play session needs, required on first use so PureMarks can run in Edit on Shared alone.
local function live(): any
	if not liveDeps then
		liveDeps = {
			BotService = require(Services:WaitForChild("BotService")),
			CosmeticService = require(Services:WaitForChild("CosmeticService")),
			InventoryService = require(Services:WaitForChild("InventoryService")),
			MatchService = require(Services:WaitForChild("MatchService")),
			StatsService = require(Services:WaitForChild("StatsService")),
			CharacterRig = require(Shared:WaitForChild("CharacterRig")),
			Net = require(Shared:WaitForChild("Net")),
		}
	end
	return liveDeps
end

local function player(): Player?
	return Players:GetPlayers()[1]
end

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, FAIL_LIST_MAX), 1, {})
	return table.concat(shown, "; ")
		.. if #fails > FAIL_LIST_MAX then string.format(" (+%d)", #fails - FAIL_LIST_MAX) else ""
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(POLL_SECONDS)
	end
	return test()
end

local function startsWith(text: string, prefix: string): boolean
	return string.sub(text, 1, #prefix) == prefix
end

local function startsWithAny(text: string, prefixes: { string }): boolean
	for _, prefix in prefixes do
		if startsWith(text, prefix) then
			return true
		end
	end
	return false
end

local function mark(pass: boolean, controlFailed: boolean, fmt: string, ...: any): Mark
	return { pass = pass, controlFailed = controlFailed, evidence = string.format(fmt, ...) }
end

local function safeMark(name: string, fn: () -> Mark): Mark
	local ok, result = pcall(fn)
	if ok then
		return result
	end
	return { pass = false, controlFailed = false, evidence = name .. " error: " .. tostring(result) }
end

local function familyRow(name: string): any
	for _, family in ROWS.Families do
		if family.Name == name then
			return family
		end
	end
	return nil
end

local WEAR_ROW = familyRow(WEARABLES)

local function assetsFolder(): Instance?
	return ReplicatedStorage:FindFirstChild(ROWS.AssetsFolder)
end

local function modelsFolder(): Instance?
	local assets = assetsFolder()
	return if assets then assets:FindFirstChild(ROWS.FallbackFolder) else nil
end

local function sourceFolder(): Instance?
	return ServerStorage:FindFirstChild(ROWS.SourceFolder)
end

-- A family's run-time copy, ReplicatedStorage.Assets.<Target>.
local function targetOf(family: any): Instance?
	local node: Instance? = assetsFolder()
	for _, name in family.Target do
		node = if node then node:FindFirstChild(name) else nil
	end
	return node
end

local function countParts(root: Instance?): number
	local n = 0
	for _, inst in if root then root:GetDescendants() else {} do
		if inst:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

local function sortedNames(root: Instance?): { string }
	local names: { string } = {}
	for _, child in if root then root:GetChildren() else {} do
		table.insert(names, child.Name)
	end
	table.sort(names)
	return names
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for key, child in value do
		out[key] = deepCopy(child)
	end
	return out
end

-- ─── The census: every key a site can pass today ────────────────────────────

local function itemIds(): { string }
	local ids: { string } = {}
	for id, def in Items :: any do
		if type(def) == "table" and def.Kind ~= nil then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

local function propKeys(): { string }
	local seen: { [string]: boolean } = {}
	local keys: { string } = {}
	for _, rows in META.Hub.KeeperProps :: any do
		for _, row in rows do
			if not seen[row.Prop] then
				seen[row.Prop] = true
				table.insert(keys, row.Prop)
			end
		end
	end
	table.sort(keys)
	return keys
end

local function censusKeys(): { string }
	local seen: { [string]: boolean } = {}
	local keys: { string } = {}
	local function add(key: string)
		if not seen[key] then
			seen[key] = true
			table.insert(keys, key)
		end
	end
	local models = modelsFolder()
	for _, child in if models then models:GetChildren() else {} do
		add(child.Name)
	end
	for _, row in META.Cosmetics.List do
		add(row.Id)
		add(COS_PREFIX .. row.Id)
	end
	for _, id in itemIds() do
		add(ITEM_PREFIX .. id)
	end
	for _, crateId in META.Crates.Order do
		add(CHEST_PREFIX .. crateId)
	end
	add(BOW.StaveModel)
	add(BOW.ArrowModel)
	for _, prop in propKeys() do
		add(prop)
	end
	table.sort(keys)
	return keys
end

-- Every census key whose family or kit key is not the one its rows promise, on Theme.KitArt or a copy.
local function rowsCensus(rows: any?): { [string]: string }
	local fails: { [string]: string } = {}
	local function expect(key: string, family: string, kitKey: string)
		local name, got = KitAssets.FamilyOf(key, rows)
		if name ~= family or got ~= kitKey then
			fails[key] = tostring(name) .. ":" .. tostring(got)
		end
	end
	for _, row in META.Cosmetics.List do
		if ROWS.WearSlots[row.Slot] then
			expect(row.Id, WEARABLES, row.Id)
			expect(COS_PREFIX .. row.Id, WEARABLES, row.Id)
		end
	end
	for _, id in itemIds() do
		expect(ITEM_PREFIX .. id, ITEMS, ITEM_PREFIX .. id)
	end
	expect(BOW.StaveModel, ITEMS, BOW.StaveModel)
	expect(BOW.ArrowModel, ITEMS, BOW.ArrowModel)
	for _, prop in propKeys() do
		expect(prop, ITEMS, prop)
	end
	for _, crateId in META.Crates.Order do
		expect(CHEST_PREFIX .. crateId, CHESTS, CHEST_PREFIX .. crateId)
	end
	for key, value in Theme.Voxel3D.ModelKeys do
		if startsWithAny(key, MODEL_KEY_PREFIXES) then
			expect(value, WEARABLES, string.sub(key, #COS_PREFIX + 1))
		end
	end
	local models = modelsFolder()
	for _, child in if models then models:GetChildren() else {} do
		local name = KitAssets.FamilyOf(child.Name, rows)
		if name == WEARABLES and not startsWithAny(child.Name, WORN_MODEL_PREFIXES) then
			fails[child.Name] = "a Models child maps to " .. WEARABLES
		end
	end
	return fails
end

local function keysOf(map: { [string]: any }): { string }
	local list: { string } = {}
	for key in map do
		table.insert(list, key)
	end
	table.sort(list)
	return list
end

-- ─── Pure marks (Edit or play) ───────────────────────────────────────────────

local function rowsMark(): Mark
	local problems = KitAssets.ValidateRows(ROWS)
	local fails = keysOf(rowsCensus(nil))
	local copy = deepCopy(ROWS)
	for _, family in copy.Families do
		if family.Name == WEARABLES then
			table.insert(family.Prefixes, { From = ITEM_PREFIX, To = ITEM_PREFIX })
		end
	end
	local controlFails = rowsCensus(copy)
	local ids = itemIds()
	local flagged = 0
	for _, id in ids do
		if controlFails[ITEM_PREFIX .. id] then
			flagged += 1
		end
	end
	local controlProblems = #KitAssets.ValidateRows(copy)
	return mark(
		#problems == 0 and #fails == 0,
		#ids > 0 and flagged == #ids and controlProblems > 0,
		"rows problems %d [%s]; census fails %d [%s]; control flagged %d of %d items, %d row problems",
		#problems,
		failList(problems),
		#fails,
		failList(fails),
		flagged,
		#ids,
		controlProblems
	)
end

local function fixturePart(parent: Instance, name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Parent = parent
	return part
end

local function fixtureModel(parent: Instance, name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function fixtureFolder(parent: Instance, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function familiesMark(): Mark
	-- The section's fixture: Models, Items, Wearables, Chests and Fx.Cos, in a Folder that stands in for Assets.
	local root = Instance.new("Folder")
	root.Name = FIXTURE_NAME
	local models = fixtureFolder(root, ROWS.FallbackFolder)
	for _, name in { "Item_A", "Head_A", "Head_C", "CapeMesh_A", "Upgrade_A", "Cos_Title_A" } do
		fixturePart(models, name)
	end
	fixtureModel(models, "Cape_A")
	fixtureModel(models, "Chest_A")
	local itemA = fixturePart(fixtureFolder(root, ITEMS), "Item_A")
	local wear = fixtureFolder(root, WEARABLES)
	local headA, capeA, outfitA =
		fixtureModel(wear, "Head_A"), fixtureModel(wear, "Cape_A"), fixtureModel(wear, "Outfit_A")
	fixtureFolder(root, CHESTS)
	local fxRow = familyRow("Fx")
	local fxA =
		fixtureModel(fixtureFolder(fixtureFolder(root, fxRow.Target[1]), fxRow.Target[2]), "Fx_A")
	local testFolder = ServerStorage:FindFirstChild("VoxelTest")
	if RunService:IsRunning() and testFolder then
		root.Parent = testFolder
	end
	local cases: { { any } } = {
		{ "Item_A", itemA },
		{ "Item_B", false },
		{ "Chest_A", models:FindFirstChild("Chest_A") },
		{ "Head_A", headA },
		{ "Cos_Head_A", headA },
		{ "CapeMesh_A", capeA },
		{ "Cape_A", capeA },
		{ "Cos_Cape_A", capeA },
		{ "Outfit_A", outfitA },
		{ "Cos_Outfit_A", outfitA },
		{ "Head_C", false },
		{ "Upgrade_A", models:FindFirstChild("Upgrade_A") },
		{ "Cos_Title_A", models:FindFirstChild("Cos_Title_A") },
		{ "Fx_A", fxA },
	}
	local fails: { string } = {}
	for _, case in cases do
		local key = case[1] :: string
		local want: Instance? = if case[2] == false then nil else case[2]
		local on = KitAssets._Resolve(key, { enabled = true, assets = root })
		if not rawequal(on, want) then
			table.insert(fails, "on " .. key .. " -> " .. (if on then on:GetFullName() else "nil"))
		end
		local off = KitAssets._Resolve(key, { enabled = false, assets = root })
		if not rawequal(off, models:FindFirstChild(key)) then
			table.insert(
				fails,
				"off " .. key .. " -> " .. (if off then off:GetFullName() else "nil")
			)
		end
	end
	local copy = deepCopy(ROWS)
	for _, family in copy.Families do
		if family.Name == WEARABLES then
			family.Fallback = true
		end
	end
	local headC = models:FindFirstChild("Head_C")
	local control = KitAssets._Resolve("Head_C", { enabled = true, assets = root, rows = copy })
	root:Destroy()
	return mark(
		#fails == 0,
		headC ~= nil and rawequal(control, headC),
		"%d keys on and off, fails [%s]; control: Fallback Wearables gives Head_C %s",
		#cases,
		failList(fails),
		if control then "Models.Head_C" else "nil"
	)
end

local function templatesMark(runtime: boolean): Mark
	local source = sourceFolder()
	-- Slice 10 (decision 15): the Release 2 rules (final mode) once the real art has replaced every stand-in.
	local _, counted = KitArt.Validate(source, false)
	local final = counted == 0
	local problems, standIns = KitArt.Validate(source, final)
	local wearSource = if source then source:FindFirstChild(WEAR_ROW.Source) else nil
	local wearCopy = targetOf(WEAR_ROW)
	local missing: { string } = {}
	for _, row in META.Cosmetics.List do
		if ROWS.WearSlots[row.Slot] then
			if not (wearSource and wearSource:FindFirstChild(row.Id)) then
				table.insert(missing, "source " .. row.Id)
			end
			if runtime and not (wearCopy and wearCopy:FindFirstChild(row.Id)) then
				table.insert(missing, "copy " .. row.Id)
			end
		end
	end
	local controlProblems = 0
	local beanie = if wearSource then wearSource:FindFirstChild(REAL_HAT) else nil
	if beanie then
		local root = Instance.new("Folder")
		root.Name = ROWS.SourceFolder
		local folder = fixtureFolder(root, WEAR_ROW.Source)
		local clone = beanie:Clone()
		local handle = clone:FindFirstChild(ROWS.HandleName)
		if handle then
			handle:Destroy()
		end
		local weld = Instance.new("Weld")
		weld.Name = CONTROL_WELD
		weld.Parent = clone
		clone.Parent = folder
		controlProblems = #KitArt.Validate(root, final)
		root:Destroy()
	end
	return mark(
		#problems == 0 and #missing == 0,
		controlProblems >= CONTROL_MIN_PROBLEMS,
		"validate%s %d [%s]; stand-ins %d; missing %d [%s]%s; control problems %d",
		if final then " (final)" else "",
		#problems,
		failList(problems),
		standIns,
		#missing,
		failList(missing),
		if runtime then "" else " (source only, Edit)",
		controlProblems
	)
end

-- The parts of the marks that need no running server: Config, Theme, the resolver and the saved source.
function KitArtHarness.PureMarks(): { [string]: Mark }
	return {
		Rows = safeMark("Rows", rowsMark),
		Families = safeMark("Families", familiesMark),
		Templates = safeMark("Templates", function()
			return templatesMark(false)
		end),
	}
end

-- ─── Play marks ──────────────────────────────────────────────────────────────

local function bootFaults(): ({ string }, { string })
	local fails: { string } = {}
	local report = KitArt.Debug()
	if not report.ran then
		table.insert(fails, "the boot copy did not run")
	end
	local source = sourceFolder()
	local wearSource = if source then source:FindFirstChild(WEAR_ROW.Source) else nil
	local wearCopy = targetOf(WEAR_ROW)
	local parts = countParts(wearSource)
	if report.families[WEAR_ROW.Name] ~= parts then
		table.insert(
			fails,
			string.format(
				"families.%s %s, source parts %d",
				WEAR_ROW.Name,
				tostring(report.families[WEAR_ROW.Name]),
				parts
			)
		)
	end
	local sourceNames, copyNames = sortedNames(wearSource), sortedNames(wearCopy)
	if table.concat(sourceNames, ",") ~= table.concat(copyNames, ",") then
		table.insert(fails, string.format("names: source %d, copy %d", #sourceNames, #copyNames))
	end
	for _, child in if wearSource then wearSource:GetChildren() else {} do
		local copied = if wearCopy then wearCopy:FindFirstChild(child.Name) else nil
		if copied and rawequal(copied, child) then
			table.insert(fails, child.Name .. " is the source itself")
		end
	end
	for _, family in ROWS.Families do
		local hasSource = source ~= nil and source:FindFirstChild(family.Source) ~= nil
		if hasSource ~= (targetOf(family) ~= nil) then
			table.insert(
				fails,
				family.Name .. (if hasSource then " not copied" else " copied with no source")
			)
		end
	end
	return fails, copyNames
end

local function bootMark(): Mark
	local fails, names = bootFaults()
	serverBootNames = names
	local first, second = KitArt.Init(), KitArt.Init()
	if not rawequal(first, second) then
		table.insert(fails, "a second Init made a new Report")
	end
	if RunService:IsStudio() and first.skippedStandIns ~= 0 then
		table.insert(fails, "stand-ins skipped in Studio")
	end
	local source = sourceFolder()
	local wearSource = if source then source:FindFirstChild(WEAR_ROW.Source) else nil
	local controlFails = 0
	if wearSource then
		local control = fixturePart(wearSource, CONTROL_PART)
		local ok, found = pcall(bootFaults)
		control:Destroy()
		controlFails = if ok then #found else 0
	end
	return mark(
		#fails == 0,
		controlFails > 0,
		"ran %s, %d %s templates, %d parts; fails [%s]; control found %d",
		tostring(KitArt.Debug().ran),
		#names,
		WEAR_ROW.Name,
		countParts(targetOf(WEAR_ROW)),
		failList(fails),
		controlFails
	)
end

local function headCapeKeys(): { string }
	local keys: { string } = {}
	for _, row in META.Cosmetics.List do
		if HEAD_CAPE_SLOTS[row.Slot] then
			table.insert(keys, row.Id)
			table.insert(keys, COS_PREFIX .. row.Id)
		end
	end
	return keys
end

local function rollbackMark(): Mark
	local keys = censusKeys()
	local models = modelsFolder()
	local offDiff: { string } = {}
	KitAssets._SetEnabled(false)
	local ok, err = pcall(function()
		for _, key in keys do
			if
				not rawequal(
					KitAssets.Model(key),
					if models then models:FindFirstChild(key) else nil
				)
			then
				table.insert(offDiff, key)
			end
		end
	end)
	KitAssets._SetEnabled(nil)
	if not ok then
		error(err)
	end
	local themeOk = ROWS.Enabled
		== (RunService:IsStudio() and Theme.Polish.Enabled and Theme.Voxel3D.Enabled)
	local assets = assetsFolder()
	local headCape = headCapeKeys()
	local differ = 0
	for _, key in headCape do
		local on = KitAssets._Resolve(key, { enabled = true, assets = assets })
		if not rawequal(on, if models then models:FindFirstChild(key) else nil) then
			differ += 1
		end
	end
	return mark(
		#offDiff == 0 and themeOk and not KitAssets.Debug().overridden,
		#headCape > 0 and differ == #headCape,
		"%d keys, off identity fails %d [%s]; theme %s; control: on differs on %d of %d Head and Cape keys",
		#keys,
		#offDiff,
		failList(offDiff),
		tostring(themeOk),
		differ,
		#headCape
	)
end

-- A run-time probe: a clone of the voxel template with KitProbe, in its family's run-time folder.
local function plantProbe(familyName: string, key: string): Instance?
	local family = familyRow(familyName)
	local models = modelsFolder()
	local template = if models then models:FindFirstChild(key) else nil
	local parent: Instance? = assetsFolder()
	if not family or not template or not parent then
		return nil
	end
	for _, name in family.Target do
		local node = parent :: Instance
		local child = node:FindFirstChild(name)
		if not child then
			child = fixtureFolder(node, name)
			table.insert(planted, child :: Instance)
		end
		parent = child
	end
	local probe = template:Clone()
	probe:SetAttribute(PROBE, true)
	probe.Parent = parent
	table.insert(planted, probe)
	return probe
end

local function clearProbes()
	for index = #planted, 1, -1 do
		planted[index]:Destroy()
	end
	table.clear(planted)
end

local function heldHasProbe(p: Player): boolean?
	live().InventoryService.RefreshHeld(p)
	local character = p.Character
	local held = if character then character:FindFirstChild(HELD_NAME) else nil
	return if held then held:GetAttribute(PROBE) == true else nil
end

local function holdItem(p: Player, itemId: string): boolean?
	local inventory = live().InventoryService
	inventory.Give(p, itemId, 1)
	inventory.SelectItem(p, itemId)
	task.wait(HELD_SETTLE)
	return heldHasProbe(p)
end

local function inHub(p: Player): boolean
	return p:GetAttribute("Mode") == nil and live().MatchService.GetMatch(p) == nil
end

local function keeperKeyFor(prop: string): string?
	for key, rows in META.Hub.KeeperProps :: any do
		for _, row in rows do
			if row.Prop == prop then
				return key
			end
		end
	end
	return nil
end

local function sitesMark(p: Player): Mark
	local deps = live()
	local fails: { string } = {}
	local character = p.Character
	local hat = if character then character:FindFirstChild(HAT_NAME) else nil
	local cape = if character then character:FindFirstChild(CAPE_NAME) else nil
	if not (hat and hat:IsA("Model") and hat:GetAttribute(ATTR.Key) == REAL_HAT) then
		table.insert(
			fails,
			"worn hat is not the " .. REAL_HAT .. " kit Model (equip it in the Locker)"
		)
	end
	if not (cape and cape:IsA("Model") and cape:GetAttribute(ATTR.Key) == REAL_CAPE) then
		table.insert(
			fails,
			"worn cape is not the " .. REAL_CAPE .. " kit Model (equip it in the Locker)"
		)
	end
	-- BotService.AttachKeeperProps on a scratch rig.
	local keeperKey = keeperKeyFor(PROBE_PROP)
	local propProbe = false
	if plantProbe(ITEMS, PROBE_PROP) and keeperKey then
		local rig = deps.CharacterRig.Build()
		rig:SetAttribute(IDLE_ATTRIBUTE, keeperKey)
		deps.BotService.AttachKeeperProps(rig)
		local prop = rig:FindFirstChild(PROBE_PROP)
		propProbe = prop ~= nil and prop:GetAttribute(PROBE) == true
		rig:Destroy()
	else
		table.insert(fails, "no " .. PROBE_PROP .. " template or keeper row")
	end
	-- InventoryService.voxelHeld in a harness Bed Wars start.
	local swordProbe, swordOff, gunProbe = nil, nil, nil
	local swordPlanted = plantProbe(ITEMS, ITEM_PREFIX .. PROBE_ITEM) ~= nil
	local stavePlanted = plantProbe(ITEMS, BOW.StaveModel) ~= nil
	if not swordPlanted or not stavePlanted then
		table.insert(fails, "no sword or stave template")
	end
	local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
	if started.ok then
		task.wait(MATCH_SETTLE)
		swordProbe = holdItem(p, PROBE_ITEM)
		KitAssets._SetEnabled(false)
		local ok, off = pcall(heldHasProbe, p)
		KitAssets._SetEnabled(nil)
		swordOff = if ok then off else nil
		gunProbe = holdItem(p, PROBE_GUN)
		api.stop({})
	else
		table.insert(fails, "Bed Wars did not start: " .. tostring(started.error))
	end
	clearProbes()
	waitFor(LOBBY_WAIT, function()
		local now = p.Character
		return inHub(p) and now ~= nil and now:FindFirstChild(HAT_NAME) ~= nil
	end)
	return mark(
		#fails == 0 and propProbe and swordProbe == true and gunProbe == true,
		swordOff == false,
		"prop %s, sword %s, bow %s; fails [%s]; control: switch off, sword probe %s",
		tostring(propProbe),
		tostring(swordProbe),
		tostring(gunProbe),
		failList(fails),
		tostring(swordOff)
	)
end

local function wornFault(character: Instance?, who: string, name: string, wantKey: string?): string?
	if type(wantKey) ~= "string" or wantKey == "" then
		return nil
	end
	local piece = if character then character:FindFirstChild(name) else nil
	if not piece then
		return who .. " wears no " .. name
	elseif not piece:IsA("Model") or piece:GetAttribute(ATTR.Key) ~= wantKey then
		return who .. " " .. name .. " is not the " .. wantKey .. " kit Model"
	end
	return nil
end

local function voxelFaults(character: Instance?, who: string, fails: { string })
	local models = modelsFolder()
	for _, inst in if character then character:GetDescendants() else {} do
		if
			inst:IsA("BasePart")
			and startsWithAny(inst.Name, VOXEL_WORN_PREFIXES)
			and models
			and models:FindFirstChild(inst.Name)
		then
			table.insert(fails, who .. " wears the voxel " .. inst.Name)
		end
	end
end

local function redress(p: Player)
	local character = p.Character
	if character then
		pcall(live().CosmeticService.Dress, p, character, nil)
	end
end

local function wearOnlyMark(p: Player): Mark
	local deps = live()
	local fails: { string } = {}
	local wearCopy = targetOf(WEAR_ROW)
	for _, row in META.Cosmetics.List do
		if ROWS.WearSlots[row.Slot] then
			local template = KitAssets.Model(row.Id)
			if not template or not wearCopy or not template:IsDescendantOf(wearCopy) then
				table.insert(fails, row.Id .. " does not resolve under Assets." .. WEAR_ROW.Name)
			end
		end
	end
	local profile = deps.StatsService.Read(p)
	local equipped = if profile then profile.Equipped else {}
	local hatFault = wornFault(p.Character, p.Name, HAT_NAME, equipped.Head)
	local capeFault = wornFault(p.Character, p.Name, CAPE_NAME, equipped.Cape)
	local outfitFault = wornFault(p.Character, p.Name, OUTFIT_NAME, equipped.Outfit)
	if hatFault then
		table.insert(fails, hatFault)
	end
	if capeFault then
		table.insert(fails, capeFault)
	end
	if outfitFault then
		table.insert(fails, outfitFault)
	end
	-- Slice 10: with the Outfit slot the worn outfit is read, so a run that wears none cannot pass unchecked.
	if table.find(META.Slots, OUTFIT_SLOT) and (equipped.Outfit or "") == "" then
		table.insert(fails, "no class outfit worn (t130Begin wears " .. OUTFIT_OWNED .. ")")
	end
	voxelFaults(p.Character, p.Name, fails)
	waitFor(HUB_BOT_WAIT, function()
		return #deps.BotService.HubBots() > 0
	end)
	local bots = deps.BotService.HubBots()
	local botPieces = 0
	for _, bot in bots do
		local character = (bot :: any).Character
		for _, name in { HAT_NAME, CAPE_NAME } do
			local piece = if character then character:FindFirstChild(name) else nil
			if piece then
				botPieces += 1
				if
					not piece:IsA("Model")
					or type(piece:GetAttribute(ATTR.Key)) ~= "string"
					or piece:GetAttribute(ATTR.Family) ~= WEAR_ROW.Name
				then
					table.insert(fails, "a hub bot's " .. name .. " is not a kit Model")
				end
			end
		end
		voxelFaults(character, "a hub bot", fails)
	end
	if #bots == 0 then
		table.insert(fails, "no hub bots (t130Begin turns them on)")
	end
	-- A hidden template wears nothing and warns, then comes back.
	local hiddenNone, hiddenWarned, back = false, false, false
	local beanie = if wearCopy then wearCopy:FindFirstChild(REAL_HAT) else nil
	if equipped.Head ~= REAL_HAT then
		table.insert(fails, "equip " .. REAL_HAT .. " in the Locker first")
	elseif not beanie then
		table.insert(fails, "no " .. REAL_HAT .. " template")
	else
		beanie.Name = REAL_HAT .. HIDDEN_SUFFIX
		KitAssets._ClearWarned()
		redress(p)
		local character = p.Character
		hiddenNone = character ~= nil and character:FindFirstChild(HAT_NAME) == nil
		hiddenWarned = table.find(KitAssets.Debug().warned, REAL_HAT) ~= nil
		beanie.Name = REAL_HAT
		redress(p)
		back = wornFault(p.Character, p.Name, HAT_NAME, REAL_HAT) == nil
	end
	-- Control: with the switch off the hat is the voxel mesh again, so the kit-only assertion must fail.
	KitAssets._SetEnabled(false)
	redress(p)
	local character = p.Character
	local offHat = if character then character:FindFirstChild(HAT_NAME) else nil
	local controlFailed = offHat ~= nil
		and wornFault(character, p.Name, HAT_NAME, equipped.Head) ~= nil
	KitAssets._SetEnabled(nil)
	redress(p)
	return mark(
		#fails == 0 and hiddenNone and hiddenWarned and back,
		controlFailed,
		"outfit %s; %d hub bots, %d bot pieces; hidden: none %s, warned %s, back %s; fails [%s]; control: switch off hat %s",
		if type(equipped.Outfit) == "string" and equipped.Outfit ~= ""
			then equipped.Outfit
			else "none",
		#bots,
		botPieces,
		tostring(hiddenNone),
		tostring(hiddenWarned),
		tostring(back),
		failList(fails),
		if offHat then offHat.ClassName else "none"
	)
end

local function serverOnlyMark(): Mark
	local fails: { string } = {}
	if KitArt.Debug().families[ROWS.ArmorSource] ~= nil then
		table.insert(fails, "the boot copied " .. ROWS.ArmorSource)
	end
	local ok, armor = pcall(KitArt.Armor, ARMOR_KEY)
	if not ok then
		table.insert(fails, "KitArt.Armor errored: " .. tostring(armor))
	elseif armor ~= nil then
		table.insert(fails, "KitArt.Armor returned " .. armor:GetFullName())
	end
	local assets = assetsFolder()
	if assets and assets:FindFirstChild(ROWS.ArmorSource) then
		table.insert(fails, "Assets." .. ROWS.ArmorSource .. " exists")
	end
	local source = sourceFolder()
	for _, family in ROWS.Families do
		local hasSource = source ~= nil and source:FindFirstChild(family.Source) ~= nil
		if targetOf(family) ~= nil and not hasSource then
			table.insert(fails, family.Name .. " in Assets with no source")
		end
	end
	for _, inst in ReplicatedStorage:GetDescendants() do
		if inst:GetAttribute(ATTR.Family) == ROWS.ArmorSource then
			table.insert(fails, inst:GetFullName() .. " is Armor")
		end
	end
	-- The control is the client's detector (C130Client serverOnly.control).
	return mark(#fails == 0, false, "server: fails [%s]", failList(fails))
end

-- ─── Tally: the server marks joined with the client readings ─────────────────

local function clientReading(id: string): any
	local e = evidence[id]
	return if type(e) == "table" then e else nil
end

local function joined(list: any): string
	return if type(list) == "table" then table.concat(list, ",") else ""
end

local function sitesClient(client: any, arrow: any): (boolean, boolean, string)
	local sites = if client then client.sites else nil
	if type(sites) ~= "table" then
		return false, false, "no C130Client sites"
	end
	local cutscene = sites.cutscene or {}
	local hat, cape = cutscene[REAL_HAT] or {}, cutscene[REAL_CAPE] or {}
	local scaleOk = type(sites.bowScale) == "number"
		and math.abs(sites.bowScale - BOW_SCALE) <= SCALE_TOLERANCE
	local ok = sites.itemProbe == true
		and sites.hatKitKey == REAL_HAT
		and sites.capeKitKey == REAL_CAPE
		and sites.propProbe == true
		and sites.bowProbe == true
		and scaleOk
		and hat.chestProbe == true
		and hat.itemKitKey == REAL_HAT
		and cape.chestProbe == true
		and cape.itemKitKey == REAL_CAPE
		and sites.preloadProbe == true
		and sites.preloadClean == true
	local arrowOk = type(arrow) == "table" and arrow.seen == true and arrow.probe == true
	local control = type(sites.control) == "table"
		and sites.control.mounted == true
		and sites.control.probe == false
	local note = string.format(
		"client item %s hat %s cape %s prop %s bow %s/%s chest %s/%s item %s/%s preload %s/%s arrow %s",
		tostring(sites.itemProbe),
		tostring(sites.hatKitKey),
		tostring(sites.capeKitKey),
		tostring(sites.propProbe),
		tostring(sites.bowProbe),
		tostring(sites.bowScale),
		tostring(hat.chestProbe),
		tostring(cape.chestProbe),
		tostring(hat.itemKitKey),
		tostring(cape.itemKitKey),
		tostring(sites.preloadProbe),
		tostring(sites.preloadClean),
		if type(arrow) == "table"
			then tostring(arrow.seen) .. "/" .. tostring(arrow.probe)
			else "none"
	)
	return ok and arrowOk, control, note
end

local function wearClient(client: any, worn: any): (boolean, string)
	local wear = if client then client.wear else nil
	if type(wear) ~= "table" or type(worn) ~= "table" then
		return false, "no C130Client wear or C130Worn"
	end
	local head, cape, bots = worn.head or {}, worn.cape or {}, worn.bots or {}
	local ok = type(wear.mounted) == "number"
		and wear.mounted > 0
		and wear.kitKeyed == wear.mounted
		and wear.hiddenMount == false
		and head.kitKey == REAL_HAT
		and cape.kitKey == REAL_CAPE
		and bots.kit == bots.worn
	return ok,
		string.format(
			"client cards %s mounted %s kit %s hidden %s; worn %s/%s bots %s/%s",
			tostring(wear.cards),
			tostring(wear.mounted),
			tostring(wear.kitKeyed),
			tostring(wear.hiddenMount),
			tostring(head.kitKey),
			tostring(cape.kitKey),
			tostring(bots.kit),
			tostring(bots.worn)
		)
end

local function joinMark(server: Mark?, clientOk: boolean, control: boolean, note: string): Mark
	if not server then
		return { pass = false, controlFailed = false, evidence = "not run (t130Server) | " .. note }
	end
	return {
		pass = server.pass and clientOk,
		controlFailed = control,
		evidence = server.evidence .. " | " .. note,
	}
end

local function allMarks(): { [string]: Mark }
	local out: { [string]: Mark } = table.clone(marks)
	local client = clientReading("C130Client")
	local arrow = clientReading("C130ArrowRead")
	local worn = clientReading("C130Worn")
	local boot = if client then client.boot else nil
	local bootOk = type(boot) == "table" and joined(boot.names) == joined(serverBootNames)
	out.Boot = joinMark(
		marks.Boot,
		bootOk,
		marks.Boot ~= nil and marks.Boot.controlFailed,
		"client names " .. (if bootOk then "match" else "differ or missing")
	)
	local rollback = if client then client.rollback else nil
	local rollbackOk = type(rollback) == "table"
		and rollback.keys > 0
		and rollback.offDiff == 0
		and rollback.themeOk == true
	local rollbackControl = type(rollback) == "table"
		and rollback.headCape > 0
		and rollback.differ == rollback.headCape
	out.Rollback = joinMark(
		marks.Rollback,
		rollbackOk,
		marks.Rollback ~= nil and marks.Rollback.controlFailed and rollbackControl,
		if type(rollback) == "table"
			then string.format(
				"client %d keys, off fails %d, on differs %d of %d",
				rollback.keys,
				rollback.offDiff,
				rollback.differ,
				rollback.headCape
			)
			else "no C130Client rollback"
	)
	local sitesOk, sitesControl, sitesNote = sitesClient(client, arrow)
	out.Sites = joinMark(
		marks.Sites,
		sitesOk,
		marks.Sites ~= nil and marks.Sites.controlFailed and sitesControl,
		sitesNote
	)
	local wearOk, wearNote = wearClient(client, worn)
	out.WearOnly = joinMark(
		marks.WearOnly,
		wearOk,
		marks.WearOnly ~= nil and marks.WearOnly.controlFailed,
		wearNote
	)
	local only = if client then client.serverOnly else nil
	local onlyOk = type(only) == "table"
		and only.serverStorage == 0
		and only.armor == 0
		and only.assetsArmor == false
	out.ServerOnly = joinMark(
		marks.ServerOnly,
		onlyOk,
		type(only) == "table" and only.control == 1,
		if type(only) == "table"
			then string.format(
				"client ServerStorage %s, Armor %s, Assets.Armor %s, control %s",
				tostring(only.serverStorage),
				tostring(only.armor),
				tostring(only.assetsArmor),
				tostring(only.control)
			)
			else "no C130Client serverOnly"
	)
	return out
end

local function tally(): (number, number, { [string]: Mark })
	local all = allMarks()
	local passed, controls = 0, 0
	for _, name in MARK_NAMES do
		local m = all[name]
		if m and m.controlFailed then
			controls += 1
		end
		if m and m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, all
end

-- ─── Commands ────────────────────────────────────────────────────────────────

handlers.t130Begin = function()
	local p = player()
	local deps = live()
	local profile = if p then deps.StatsService.Read(p) else nil
	if not p or not profile then
		return { ok = false, error = "no player" }
	end
	table.clear(marks)
	serverBootNames = nil
	for _, id in { "C130Client", "C130ArrowRead", "C130Worn" } do
		evidence[id] = nil
	end
	local outfitSlot = table.find(META.Slots, OUTFIT_SLOT) ~= nil
	if saved.Head == nil then
		saved.Head = profile.Equipped.Head or ""
		saved.Cape = profile.Equipped.Cape or ""
		if outfitSlot then
			saved.Outfit = profile.Equipped.Outfit or ""
		end
	end
	local ops: { any } = {
		{ Op = "Own", Set = "Cosmetics", Id = REAL_HAT },
		{ Op = "Own", Set = "Cosmetics", Id = REAL_CAPE },
	}
	-- Slice 10: WearOnly reads the worn outfit, so one is worn (a Set: nothing is owned); t130End puts it back.
	if outfitSlot then
		table.insert(ops, { Op = "Set", Path = "Equipped." .. OUTFIT_SLOT, Value = OUTFIT_OWNED })
	end
	deps.StatsService._Test.Grant(p, ops)
	if outfitSlot and p.Character and inHub(p) then
		deps.CosmeticService.Dress(p, p.Character, nil)
	end
	deps.BotService.SetHubBotsOverride(HUB_BOTS_ON)
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	markBaseline()
	return {
		ok = true,
		enabled = KitAssets.Enabled(),
		theme = ROWS.Enabled,
		boot = KitArt.Debug(),
		saved = { Head = saved.Head, Cape = saved.Cape, Outfit = saved.Outfit },
	}
end

-- The real path an echoed shot takes into ArrowFlight.onShot (Combat_ArrowShot, then its Combat_ArrowHit).
handlers.t130Arrow = function()
	local p = player()
	local character = if p then p.Character else nil
	local head = if character then character:FindFirstChild("Head") else nil
	if not p or not head or not head:IsA("BasePart") then
		return { ok = false, error = "no player head" }
	end
	if not Theme.Polish.Enabled then
		return { ok = false, error = "the bow remotes exist only with Theme.Polish on" }
	end
	local net = live().Net
	local origin = head.Position + ARROW_LIFT
	net.Get("Combat_ArrowShot"):FireClient(p, ARROW_ID, nil, origin, ARROW_VELOCITY)
	net.Get("Combat_ArrowHit"):FireClient(p, ARROW_ID, origin, false)
	return { ok = true, id = ARROW_ID }
end

handlers.t130Server = function()
	local p = player()
	if not p or not p.Character then
		return { ok = false, error = "no player character" }
	end
	if not inHub(p) then
		return { ok = false, error = "start in the hub" }
	end
	marks.Rows = safeMark("Rows", rowsMark)
	marks.Families = safeMark("Families", familiesMark)
	marks.Templates = safeMark("Templates", function()
		return templatesMark(true)
	end)
	marks.Boot = safeMark("Boot", bootMark)
	marks.Rollback = safeMark("Rollback", rollbackMark)
	marks.Sites = safeMark("Sites", function()
		return sitesMark(p)
	end)
	clearProbes()
	KitAssets._SetEnabled(nil)
	marks.WearOnly = safeMark("WearOnly", function()
		return wearOnlyMark(p)
	end)
	KitAssets._SetEnabled(nil)
	marks.ServerOnly = safeMark("ServerOnly", serverOnlyMark)
	markBaseline()
	local results: { [string]: { pass: boolean, controlFailed: boolean } } = {}
	for name, m in marks do
		results[name] = { pass = m.pass, controlFailed = m.controlFailed }
	end
	return { ok = true, server = results, inHub = inHub(p) }
end

handlers.t130Tally = function()
	local n, controls, all = tally()
	return { ok = true, marks = n, of = #MARK_NAMES, controls = controls, results = all }
end

local function probesLeft(): number
	local n = 0
	for _, root in { ReplicatedStorage, workspace } do
		for _, inst in root:GetDescendants() do
			if inst:GetAttribute(PROBE) ~= nil then
				n += 1
			end
		end
	end
	return n
end

handlers.t130End = function()
	local p = player()
	local deps = live()
	clearProbes()
	KitAssets._SetEnabled(nil)
	local testFolder = ServerStorage:FindFirstChild("VoxelTest")
	local fixture = if testFolder then testFolder:FindFirstChild(FIXTURE_NAME) else nil
	if fixture then
		fixture:Destroy()
	end
	local source = sourceFolder()
	local wearSource = if source then source:FindFirstChild(WEAR_ROW.Source) else nil
	local control = if wearSource then wearSource:FindFirstChild(CONTROL_PART) else nil
	if control then
		control:Destroy()
	end
	local restored: { [string]: string }? = nil
	if p and saved.Head ~= nil then
		local ops: { any } = {
			{ Op = "Set", Path = "Equipped.Head", Value = saved.Head },
			{ Op = "Set", Path = "Equipped.Cape", Value = saved.Cape or "" },
		}
		if saved.Outfit ~= nil then
			table.insert(
				ops,
				{ Op = "Set", Path = "Equipped." .. OUTFIT_SLOT, Value = saved.Outfit }
			)
		end
		deps.StatsService._Test.Grant(p, ops)
		if p.Character and inHub(p) then
			task.wait(LOCKER_GAP)
			deps.CosmeticService.Dress(p, p.Character, nil)
		end
		deps.StatsService._Test.SaveNow(p)
		restored = { Head = saved.Head, Cape = saved.Cape, Outfit = saved.Outfit }
		table.clear(saved)
	end
	deps.BotService.SetHubBotsOverride(nil)
	local n = tally()
	markBaseline()
	return { ok = true, restored = restored, probesLeft = probesLeft(), marks = n }
end

local function c130(): Check
	local n, controls, all = tally()
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = all[name]
		table.insert(
			parts,
			name
				.. "="
				.. (
					if m
						then (if m.pass and m.controlFailed then "pass" else "FAIL " .. m.evidence)
						else "not run"
				)
		)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format(
			"KitArtMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#MARK_NAMES,
			controls,
			#MARK_NAMES
		) .. table.concat(parts, " | "),
	}
end

-- ─── C114: the switch off ────────────────────────────────────────────────────

-- Slice 10's switch-off schema reading: no slot rule reads Equipped.Outfit, so a v3 record keeps it as written, the
-- owned outfit and an unowned one alike. With the switch on the slot rule keeps the owned one and resets the other.
local function outfitSchema(): { [string]: any }
	local stats = live().StatsService
	local owned = stats._Test.Migrate({
		SchemaVersion = OUTFIT_SCHEMA,
		Owned = { Cosmetics = { [OUTFIT_OWNED] = true } },
		Equipped = { Outfit = OUTFIT_OWNED },
	})
	local unowned = stats._Test.Migrate({
		SchemaVersion = OUTFIT_SCHEMA,
		Owned = { Cosmetics = {} },
		Equipped = { Outfit = OUTFIT_UNOWNED },
	})
	return {
		version = owned.SchemaVersion,
		owned = owned.Equipped.Outfit,
		unowned = unowned.Equipped.Outfit,
		untouched = owned.SchemaVersion == stats.SCHEMA_VERSION
			and unowned.SchemaVersion == stats.SCHEMA_VERSION
			and owned.Equipped.Outfit == OUTFIT_OWNED
			and unowned.Equipped.Outfit == OUTFIT_UNOWNED,
	}
end

-- With Theme.Polish off (so Theme.KitArt off): KitAssets off, no boot copy, no family folder at run time, every
-- census key on Assets.Models exactly, and no worn kit Model anywhere (a Bed Wars start included). Slice 10 adds four
-- readings: no Outfit in Meta.Slots, no SLICE10_WEAR row in Cosmetics.Rows, IconRects.Atlas is not AtlasV6 (when
-- set), and a v3 record's Equipped.Outfit is kept as written (outfitSchema). With the switch on it reports the on
-- state with pass false, as c114Gear does, and the four readings read the other way: their control.
handlers.c114Kit = function(args)
	local fails: { string } = {}
	local enabled = KitAssets.Enabled()
	if enabled then
		table.insert(fails, "KitAssets.Enabled")
	end
	if KitArt.Debug().ran then
		table.insert(fails, "the boot copy ran")
	end
	for _, family in ROWS.Families do
		if targetOf(family) then
			table.insert(fails, "Assets has " .. family.Name)
		end
	end
	local identity = 0
	if not enabled then
		local models = modelsFolder()
		for _, key in censusKeys() do
			if
				not rawequal(
					KitAssets.Model(key),
					if models then models:FindFirstChild(key) else nil
				)
			then
				identity += 1
			end
		end
		if identity > 0 then
			table.insert(fails, identity .. " census keys off Assets.Models")
		end
	end
	local wornKit = 0
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("Model") and inst:GetAttribute(ATTR.Key) ~= nil then
			wornKit += 1
		end
	end
	if wornKit > 0 then
		table.insert(fails, "kit Models in Workspace " .. wornKit)
	end
	local outfitSlot = table.find(META.Slots, OUTFIT_SLOT) ~= nil
	if outfitSlot then
		table.insert(fails, "Meta.Slots has " .. OUTFIT_SLOT)
	end
	local slice10Rows = 0
	for _, id in SLICE10_WEAR_IDS do
		if META.Cosmetics.Rows[id] ~= nil then
			slice10Rows += 1
		end
	end
	if slice10Rows > 0 then
		table.insert(fails, slice10Rows .. " SLICE10_WEAR rows")
	end
	local atlas = if IconRects.AtlasV6 == ""
		then "unset"
		elseif IconRects.Atlas == IconRects.AtlasV6 then "v6"
		else "not v6"
	if atlas == "v6" then
		table.insert(fails, "atlas v6 in use")
	end
	local schemaOk, schema = pcall(outfitSchema)
	if not schemaOk then
		table.insert(fails, "schema reading error: " .. tostring(schema))
	elseif not schema.untouched then
		table.insert(fails, "Equipped.Outfit not kept as written")
	end
	local matchKit: number? = nil
	if args.start ~= false then
		local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
		if started.ok then
			local p = player()
			task.wait(MATCH_SETTLE)
			matchKit = 0
			for _, child in if p and p.Character then p.Character:GetChildren() else {} do
				if child:IsA("Model") and child:GetAttribute(ATTR.Key) ~= nil then
					matchKit += 1
				end
			end
			api.stop({})
		else
			table.insert(fails, "Bed Wars did not start: " .. tostring(started.error))
		end
		if matchKit and matchKit > 0 then
			table.insert(fails, "Bed Wars kit Models " .. matchKit)
		end
	end
	return {
		ok = true,
		polish = Theme.Polish.Enabled,
		enabled = enabled,
		pass = #fails == 0,
		wornKit = wornKit,
		matchKit = matchKit,
		outfitSlot = outfitSlot,
		slice10Rows = slice10Rows,
		atlas = atlas,
		schema = if schemaOk then schema else nil,
		fails = fails,
	}
end

-- ─── Entry ───────────────────────────────────────────────────────────────────

function KitArtHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		RunService:IsStudio() and ServerStorage:FindFirstChild("VoxelTest"),
		"KitArtHarness runs in Studio only"
	)
	evidence = deps.Evidence
	markBaseline = deps.Mark
	local mine: { [string]: Handler } = { c114Kit = handlers.c114Kit }
	local checkIds: { string } = {}
	local checks: { [string]: (any) -> Check } = {}
	if ROWS.Enabled then
		mine = handlers
		table.insert(checkIds, "C130")
		checks.C130 = function(): Check
			local ok, r = pcall(c130)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end
	end
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({ checkIds = checkIds, checks = checks, handlers = mine })
end

return KitArtHarness
