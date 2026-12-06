--!strict
--[[
	WearHarnessMarks (Studio only)
	==============================
	C152's reading marks (C133 part 2: Slice 10's final wear, roblox-architect-wardrobe-s10.md, Checks), for
	VoxelTest.WearHarness. WearHarness owns the commands, the probe rigs, the profile snapshot and the two marks that
	drive the player (Equip and Context); this module holds the marks that read, the client judges and the helpers
	both use. They are two files so each is written in one call. Every mark runs its control first, and a mark
	passes only when its control failed and its real path passed.
	  Final      KitArt.Validate(ServerStorage.KitArt, true): 0 problems and 0 stand-ins; PENDING (counted in
	             neither total) while any stand-in remains. Control: a detached clone of a real template whose
	             Shell's TextureID is cleared has at least 1 problem
	  Hinge      the server half: Cape_Starfall's template has Row1..Row5, each KitHinge within
	             Theme.KitArt.HingeTolerance of its row's top face and Z extent; worn on the town character it
	             hangs on 5 CapeRow motors chained Collar -> Row1 -> ... -> Row4 with exactly 1 CapeJoint, and each
	             hinge's world point is within 0.01 of torso * CapeJointC0 * KitHinge (this proves the wiring
	             only). Control: the same cape attached with Sway = false has no CapeRow motor
	  Mythic     the server half: the Prism Halo probe's HatSpin joins its Head (Part0) to its Spin (Part1), and
	             every Anim.KitMythic.Loops part is on the probes' worn models
	  Schema     StatsService._Test.Migrate, the switch on: a v3 record with no Equipped.Outfit loads "", an owned
	             outfit is kept, an unowned one loads "", every other Equipped key is unchanged, all at
	             the server's SCHEMA_VERSION. Control: a Head id in Outfit is reset to "" (the slot rule ran)
	  Leftovers  Wearables holds 38 templates and 204 parts, Assets.Wearables equals it, and no MeshPart outside the
	             two is named after a manifest mesh. Control: a scratch Workspace folder holding a MeshPart named
	             W1_Hat_AcornCap is flagged (and removed)
	Client marks, judged from Controllers.WardrobeProbe's readings (clientEvidence): Hinge (C152Hinge, joined with
	its server half), Mythic (C152Mythic, joined), Hair (C152Hair), Cards (C152Cards) and Cull (C152Cull). Each
	reading carries ok (its real path) and control.failed.
]]

local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPack = game:GetService("StarterPack")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Wear = require(Shared:WaitForChild("Wear"))

export type Mark = { pass: boolean, controlFailed: boolean, evidence: string, pending: boolean? }

local META = Config.Meta
local COS = META.Cosmetics
local KIT = Theme.KitArt
local ATTR = KIT.Attributes
local PARTS = KIT.Parts
local JOINTS = KIT.Joints
local LOOPS = Config.Anim.KitMythic.Loops
local CAPE_JOINT = Config.Anim.CapeJointName
local HAT_NAME = META.Character.HatName
local WEARABLES = "Wearables" -- Theme.KitArt's worn family: its ServerStorage source and its Assets copy
local OUTFIT_SLOT = "Outfit"

-- The ids the marks wear (decision 22's grants, made by WearHarness.t152Begin).
local IDS = {
	Cape = "Cape_Starfall", -- the hinged cape, and the Mythic trail
	SpinHat = "Head_PrismHalo",
	PulseHat = "Head_FlameHalo",
	BreathCape = "Cape_Void",
	Outfit = "Outfit_Knight_SquiresGambeson",
	OutfitClass = "Knight", -- the Knight outfit's own class
	OtherClass = "Brawler", -- a class whose match must not show it
	Unowned = "Outfit_Brawler_ScrappersGi", -- stays unowned until Equip's control (t152Begin refuses otherwise)
	Hat = "Head_Beanie", -- Context's hat, and the Head id Equip and Schema send in slot Outfit
	SchemaCape = "Cape_Red", -- an owned cape in the Schema fixtures, kept as it is
}

-- The 166 mesh names of the three wear manifests (art/kit/wear/*/wear-*-manifest.json pieces[].meshes, in that
-- order): world/48's EXPECTED_MESHES. Import 3D names a MeshPart after its mesh.
local MANIFEST_MESHES = {
	"W0B_Hat_PumpkinHat",
	"W0B_Hat_Beanie",
	"W0B_Hat_KnightHelm",
	"W0B_Hat_Crown",
	"W0B_Hat_Crown_Glow",
	"W0B_Hat_FlameHalo",
	"W0B_Hat_FlameHalo_Glow",
	"W1_Hat_PrismHalo",
	"W1_Hat_PrismHalo_Glow",
	"W1_Hat_PrismHalo_Spin",
	"W1_Hat_AcornCap",
	"W1_Hat_StrawSunHat",
	"W1_Hat_Nightcap",
	"W1_Hat_BoleteCap",
	"W1_Hat_TrapperHat",
	"W1_Hat_CaptainsTricorn",
	"W1_Hat_StargazerHat",
	"W1_Hat_StargazerHat_Glow",
	"W1_Hat_AntlerCrown",
	"W1_Hat_AntlerCrown_Glow",
	"W1_Hat_EmberLanternCrown",
	"W1_Hat_EmberLanternCrown_Glow",
	"W1_Hat_ChampionHat",
	"W1_Hat_ChampionHat_Glow",
	"W0_Cape_Red",
	"W0_Cape_Red_Row1",
	"W0_Cape_Red_Row2",
	"W0_Cape_Red_Row3",
	"W0_Cape_Red_Row4",
	"W0_Cape_Red_Row5",
	"W0_Cape_Autumn",
	"W0_Cape_Autumn_Row1",
	"W0_Cape_Autumn_Row2",
	"W0_Cape_Autumn_Row3",
	"W0_Cape_Autumn_Row4",
	"W0_Cape_Autumn_Row5",
	"W0_Cape_Knight",
	"W0_Cape_Knight_Row1",
	"W0_Cape_Knight_Row2",
	"W0_Cape_Knight_Row3",
	"W0_Cape_Knight_Row4",
	"W0_Cape_Knight_Row5",
	"W0_Cape_Emerald",
	"W0_Cape_Emerald_Glow",
	"W0_Cape_Emerald_Row1",
	"W0_Cape_Emerald_Row2",
	"W0_Cape_Emerald_Row3",
	"W0_Cape_Emerald_Row4",
	"W0_Cape_Emerald_Row5",
	"W0_Cape_Phoenix",
	"W0_Cape_Phoenix_Row1",
	"W0_Cape_Phoenix_Row2",
	"W0_Cape_Phoenix_Row3",
	"W0_Cape_Phoenix_Row4",
	"W0_Cape_Phoenix_Row5",
	"W0_Cape_Phoenix_Row5_Glow",
	"W0_Cape_Starfall",
	"W0_Cape_Starfall_Row1",
	"W0_Cape_Starfall_Row1_Glow",
	"W0_Cape_Starfall_Row2",
	"W0_Cape_Starfall_Row2_Glow",
	"W0_Cape_Starfall_Row3",
	"W0_Cape_Starfall_Row3_Glow",
	"W0_Cape_Starfall_Row4",
	"W0_Cape_Starfall_Row4_Glow",
	"W0_Cape_Starfall_Row5",
	"W0_Cape_Starfall_Row5_Glow",
	"W0_Cape_Starter",
	"W0_Cape_Starter_Glow",
	"W0_Cape_Starter_Row1",
	"W0_Cape_Starter_Row2",
	"W0_Cape_Starter_Row3",
	"W0_Cape_Starter_Row4",
	"W0_Cape_Starter_Row5",
	"W0_Cape_PlaidCloak",
	"W0_Cape_PlaidCloak_Row1",
	"W0_Cape_PlaidCloak_Row2",
	"W0_Cape_PlaidCloak_Row3",
	"W0_Cape_PlaidCloak_Row4",
	"W0_Cape_PlaidCloak_Row5",
	"W0_Cape_Thunder",
	"W0_Cape_Thunder_Row1",
	"W0_Cape_Thunder_Row2",
	"W0_Cape_Thunder_Row2_Glow",
	"W0_Cape_Thunder_Row3",
	"W0_Cape_Thunder_Row3_Glow",
	"W0_Cape_Thunder_Row4",
	"W0_Cape_Thunder_Row5",
	"W0_Cape_Void",
	"W0_Cape_Void_Row1",
	"W0_Cape_Void_Row2",
	"W0_Cape_Void_Row2_Glow",
	"W0_Cape_Void_Row3",
	"W0_Cape_Void_Row3_Glow",
	"W0_Cape_Void_Row4",
	"W0_Cape_Void_Row4_Glow",
	"W0_Cape_Void_Row5",
	"W0_Cape_Void_Row5_Glow",
	"W1_Cape_Patchwork",
	"W1_Cape_Patchwork_Row1",
	"W1_Cape_Patchwork_Row2",
	"W1_Cape_Patchwork_Row3",
	"W1_Cape_Patchwork_Row4",
	"W1_Cape_Patchwork_Row5",
	"W1_Cape_Banner",
	"W1_Cape_Banner_Row1",
	"W1_Cape_Banner_Row2",
	"W1_Cape_Banner_Row3",
	"W1_Cape_Banner_Row4",
	"W1_Cape_Banner_Row5",
	"W1_Cape_Frost",
	"W1_Cape_Frost_Row1",
	"W1_Cape_Frost_Row2",
	"W1_Cape_Frost_Row2_Glow",
	"W1_Cape_Frost_Row3",
	"W1_Cape_Frost_Row3_Glow",
	"W1_Cape_Frost_Row4",
	"W1_Cape_Frost_Row4_Glow",
	"W1_Cape_Frost_Row5",
	"W1_Cape_Champion",
	"W1_Cape_Champion_Glow",
	"W1_Cape_Champion_Row1",
	"W1_Cape_Champion_Row2",
	"W1_Cape_Champion_Row3",
	"W1_Cape_Champion_Row4",
	"W1_Cape_Champion_Row5",
	"W1_Outfit_Brawler_ScrappersGi_Torso",
	"W1_Outfit_Brawler_ScrappersGi_ArmL",
	"W1_Outfit_Brawler_ScrappersGi_ArmR",
	"W1_Outfit_Brawler_ScrappersGi_LegL",
	"W1_Outfit_Brawler_ScrappersGi_LegR",
	"W1_Outfit_Builder_SiteOveralls_Torso",
	"W1_Outfit_Builder_SiteOveralls_ArmL",
	"W1_Outfit_Builder_SiteOveralls_ArmR",
	"W1_Outfit_Builder_SiteOveralls_LegL",
	"W1_Outfit_Builder_SiteOveralls_LegR",
	"W1_Outfit_Miner_LamplightCoveralls_Torso",
	"W1_Outfit_Miner_LamplightCoveralls_ArmL",
	"W1_Outfit_Miner_LamplightCoveralls_ArmR",
	"W1_Outfit_Miner_LamplightCoveralls_LegL",
	"W1_Outfit_Miner_LamplightCoveralls_LegR",
	"W1_Outfit_Scout_TrailRanger_Torso",
	"W1_Outfit_Scout_TrailRanger_ArmL",
	"W1_Outfit_Scout_TrailRanger_ArmR",
	"W1_Outfit_Scout_TrailRanger_LegL",
	"W1_Outfit_Scout_TrailRanger_LegR",
	"W1_Outfit_Knight_SquiresGambeson_Torso",
	"W1_Outfit_Knight_SquiresGambeson_ArmL",
	"W1_Outfit_Knight_SquiresGambeson_ArmR",
	"W1_Outfit_Knight_SquiresGambeson_LegL",
	"W1_Outfit_Knight_SquiresGambeson_LegR",
	"W1_Outfit_Forager_HedgerowSmock_Torso",
	"W1_Outfit_Forager_HedgerowSmock_ArmL",
	"W1_Outfit_Forager_HedgerowSmock_ArmR",
	"W1_Outfit_Forager_HedgerowSmock_LegL",
	"W1_Outfit_Forager_HedgerowSmock_LegR",
	"W1_Outfit_Medic_FieldMedic_Torso",
	"W1_Outfit_Medic_FieldMedic_ArmL",
	"W1_Outfit_Medic_FieldMedic_ArmR",
	"W1_Outfit_Medic_FieldMedic_LegL",
	"W1_Outfit_Medic_FieldMedic_LegR",
	"W1_Outfit_Tank_BulwarkBrigandine_Torso",
	"W1_Outfit_Tank_BulwarkBrigandine_ArmL",
	"W1_Outfit_Tank_BulwarkBrigandine_ArmR",
	"W1_Outfit_Tank_BulwarkBrigandine_LegL",
	"W1_Outfit_Tank_BulwarkBrigandine_LegR",
}
local EXPECTED_TEMPLATES = 38 -- the manifests' groups: 16 hats, 14 capes, 8 class outfits
local EXPECTED_PARTS = EXPECTED_TEMPLATES + #MANIFEST_MESHES -- a Handle each and a part per mesh: 204
local MESH_SET: { [string]: boolean } = {}
for _, name in MANIFEST_MESHES do
	MESH_SET[name] = true
end
local CONTROL_MESH = "W1_Hat_AcornCap" -- Leftovers' control: a single-mesh hat's mesh, group and file name
local CONTROL_FOLDER = "C152LeftoverControl"
local OUTFIT_SCHEMA = 3 -- the fixtures' stamp: Release 1 (v3) records; they load at StatsService.SCHEMA_VERSION
local HINGE_WIRING = 0.01 -- studs between a hinge's world point and torso * CapeJointC0 * KitHinge
local COPY_EPSILON = 0.001
-- Waits (test code: none of these is a game tunable).
local HUB_WAIT = 20
local POLL_SECONDS = 0.1
local BRIEF_MAX = 400
local FAIL_LIST_MAX = 8

local Marks = {}

Marks.Ids = IDS
Marks.Names = {
	"Final",
	"Hinge",
	"Mythic",
	"Hair",
	"Context",
	"Equip",
	"Schema",
	"Cards",
	"Cull",
	"Leftovers",
}
Marks.ProbeIds = { "C152Hinge", "C152Mythic", "C152Hair", "C152Cards", "C152Cull" }

local evidence: { [string]: any } = {}
local liveDeps: any = nil

-- The services a play session needs, required on first use (C152 exists only with Theme.KitArt on, which needs
-- Theme.Polish, so ClassGear's rows exist whenever this runs).
local function live(): any
	if not liveDeps then
		local server = ServerScriptService:WaitForChild("Server")
		local services = server:WaitForChild("Services")
		liveDeps = {
			ClassGear = require(Shared:WaitForChild("ClassGear")),
			CosmeticService = require(services:WaitForChild("CosmeticService")),
			KitArt = require(services:WaitForChild("KitArt")),
			MatchEvents = require(services:WaitForChild("MatchEvents")),
			MatchService = require(services:WaitForChild("MatchService")),
			Participant = require(server:WaitForChild("Participant")),
			StatsService = require(services:WaitForChild("StatsService")),
		}
	end
	return liveDeps
end
Marks.Live = live

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, FAIL_LIST_MAX), 1, {})
	return table.concat(shown, "; ")
		.. if #fails > FAIL_LIST_MAX then string.format(" (+%d)", #fails - FAIL_LIST_MAX) else ""
end
Marks.FailList = failList

local function brief(value: any): string
	local ok, json = pcall(HttpService.JSONEncode, HttpService, value)
	local text = if ok then json else tostring(value)
	return if #text > BRIEF_MAX then string.sub(text, 1, BRIEF_MAX) .. "..." else text
end
Marks.Brief = brief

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
Marks.WaitFor = waitFor

local function mark(pass: boolean, controlFailed: boolean, fmt: string, ...: any): Mark
	return { pass = pass, controlFailed = controlFailed, evidence = string.format(fmt, ...) }
end
Marks.Mark = mark

function Marks.Safe(name: string, fn: () -> Mark): Mark
	local ok, result = pcall(fn)
	if ok then
		return result
	end
	return { pass = false, controlFailed = false, evidence = name .. " error: " .. tostring(result) }
end

local function field(t: any, key: string): any
	return if type(t) == "table" then t[key] else nil
end

local function inHub(p: Player): boolean
	return p:GetAttribute("Mode") == nil
end
Marks.InHub = inHub

local function alive(p: Player): boolean
	local character = p.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return humanoid ~= nil and humanoid.Health > 0
end
Marks.Alive = alive

-- Back in the hub with a live character: the player's own match (a harness one) is closed first.
local function backToHub(p: Player): boolean
	local deps = live()
	local match = deps.MatchService.GetMatch(p)
	if match and match.State ~= "Closed" then
		deps.MatchService.Close(match)
	end
	return waitFor(HUB_WAIT, function()
		return inHub(p) and alive(p)
	end)
end
Marks.BackToHub = backToHub

local function grant(p: Player, ops: { any }): boolean
	return live().StatsService._Test.Grant(p, ops) == true
end
Marks.Grant = grant

local function wornInfo(character: Model?, slot: string): Wear.WornInfo?
	return if character then Wear.Worn(character)[slot] else nil
end
Marks.WornInfo = wornInfo

local function templates(): Instance?
	local root = ServerStorage:FindFirstChild(KIT.SourceFolder)
	return if root then root:FindFirstChild(WEARABLES) else nil
end

-- The clientEvidence table MetaHarness keeps (WardrobeProbe's readings land there).
function Marks.Bind(ctx: { Evidence: { [string]: any } })
	evidence = ctx.Evidence
end

-- ─── Final ─────────────────────────────────────────────────────────────────

local function firstRealTemplate(source: Instance?): Model?
	for _, template in if source then source:GetChildren() else {} do
		local shell = template:FindFirstChild(PARTS.Shell)
		if
			template:IsA("Model")
			and template:GetAttribute(ATTR.StandIn) ~= true
			and shell
			and shell:IsA("MeshPart")
		then
			return template
		end
	end
	return nil
end

function Marks.Final(): Mark
	local kitArt = live().KitArt
	local root = ServerStorage:FindFirstChild(KIT.SourceFolder)
	-- The control first: one real template, detached, its Shell untextured.
	local real = firstRealTemplate(templates())
	local controlProblems = 0
	local controlNote = "no real template yet"
	if real then
		local detached = Instance.new("Folder")
		detached.Name = KIT.SourceFolder
		local family = Instance.new("Folder")
		family.Name = WEARABLES
		family.Parent = detached
		local copy = real:Clone()
		local shell = copy:FindFirstChild(PARTS.Shell)
		if shell and shell:IsA("MeshPart") then
			shell.TextureID = ""
		end
		copy.Parent = family
		local problems = kitArt.Validate(detached, true)
		controlProblems = #problems
		controlNote = string.format("%s untextured: %d problems", real.Name, controlProblems)
		detached:Destroy()
	end
	local problems, standIns = kitArt.Validate(root, true)
	local pending = standIns > 0
	return {
		pass = not pending and #problems == 0,
		controlFailed = controlProblems >= 1,
		pending = pending,
		evidence = string.format(
			"%sfinal: %d problems, %d stand-ins%s | control %s",
			if pending then "PENDING (stand-ins remain) " else "",
			#problems,
			standIns,
			if #problems > 0 then ": " .. failList(problems) else "",
			controlNote
		),
	}
end

-- ─── Leftovers ─────────────────────────────────────────────────────────────

-- MeshParts named after a manifest mesh outside the KitArt source and its Assets copy (world/46's search roots).
local function leftovers(skip: { Instance }): { string }
	local found: { string } = {}
	local roots: { Instance } = {
		workspace,
		ReplicatedStorage,
		ServerStorage,
		ReplicatedFirst,
		StarterPack,
		Lighting,
		ServerScriptService,
	}
	for _, root in roots do
		for _, inst in root:GetDescendants() do
			if inst:IsA("MeshPart") and MESH_SET[inst.Name] then
				local inside = false
				for _, kept in skip do
					if inst:IsDescendantOf(kept) then
						inside = true
						break
					end
				end
				if not inside then
					table.insert(found, inst:GetFullName())
				end
			end
		end
	end
	return found
end

local function countParts(root: Instance): number
	local n = 0
	for _, inst in root:GetDescendants() do
		if inst:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

local function sameValue(a: any, b: any): boolean
	if typeof(a) == "Vector3" and typeof(b) == "Vector3" then
		return (a - b).Magnitude <= COPY_EPSILON
	end
	return a == b
end

-- What differs between the source templates and the boot copy: names, attributes, and each part (a clone keeps
-- the source's descendant order) by name, class, size, place in its template and texture.
local function copyFaults(source: Instance, copy: Instance?): { string }
	local fails: { string } = {}
	if not copy then
		return { "no Assets." .. WEARABLES }
	end
	for _, template in source:GetChildren() do
		local twin = copy:FindFirstChild(template.Name)
		if not twin then
			table.insert(fails, template.Name .. " missing")
			continue
		end
		for name, value in template:GetAttributes() do
			if not sameValue(twin:GetAttribute(name), value) then
				table.insert(fails, template.Name .. " attribute " .. name)
			end
		end
		local a, b = template:GetDescendants(), twin:GetDescendants()
		if #a ~= #b then
			table.insert(fails, string.format("%s %d vs %d descendants", template.Name, #a, #b))
			continue
		end
		local pivotA = if template:IsA("Model") then template:GetPivot() else CFrame.identity
		local pivotB = if twin:IsA("Model") then twin:GetPivot() else CFrame.identity
		for index, partA in a do
			local partB = b[index]
			if not partA:IsA("BasePart") then
				continue
			end
			local same = partB:IsA("BasePart")
				and partA.Name == partB.Name
				and partA.ClassName == partB.ClassName
			if same then
				local twinPart = partB :: BasePart
				same = sameValue(partA.Size, twinPart.Size)
					and pivotA
						:ToObjectSpace(partA.CFrame)
						:FuzzyEq(pivotB:ToObjectSpace(twinPart.CFrame), COPY_EPSILON)
			end
			if same and partA:IsA("MeshPart") then
				same = partA.TextureID == (partB :: MeshPart).TextureID
			end
			if not same then
				table.insert(fails, template.Name .. "." .. partA.Name)
			end
		end
	end
	for _, twin in copy:GetChildren() do
		if not source:FindFirstChild(twin.Name) then
			table.insert(fails, twin.Name .. " extra")
		end
	end
	return fails
end

function Marks.Leftovers(): Mark
	local source = templates()
	local assets = ReplicatedStorage:FindFirstChild(KIT.AssetsFolder)
	local copy = if assets then assets:FindFirstChild(WEARABLES) else nil
	local skip: { Instance } = {}
	for _, kept in { source, copy } do
		if kept then
			table.insert(skip, kept)
		end
	end
	-- The control first: a scratch folder with a MeshPart named after a manifest mesh is flagged.
	local scratch = Instance.new("Folder")
	scratch.Name = CONTROL_FOLDER
	local planted = Instance.new("MeshPart")
	planted.Name = CONTROL_MESH
	planted.Anchored = true
	planted.CanCollide = false
	planted.CanQuery = false
	planted.CanTouch = false
	planted.Transparency = 1
	planted.Parent = scratch
	scratch.Parent = workspace
	local controlFound = leftovers(skip)
	scratch:Destroy()
	local found = leftovers(skip)
	local fails: { string } = {}
	local templateCount = if source then #source:GetChildren() else 0
	local partCount = if source then countParts(source) else 0
	if templateCount ~= EXPECTED_TEMPLATES or partCount ~= EXPECTED_PARTS then
		table.insert(
			fails,
			string.format(
				"Wearables %d templates and %d parts (want %d and %d)",
				templateCount,
				partCount,
				EXPECTED_TEMPLATES,
				EXPECTED_PARTS
			)
		)
	end
	local copyFails = if source then copyFaults(source, copy) else { "no ServerStorage source" }
	if #copyFails > 0 then
		table.insert(fails, "Assets copy: " .. failList(copyFails))
	end
	if #found > 0 then
		table.insert(fails, "leftovers: " .. failList(found))
	end
	return mark(
		#fails == 0,
		#controlFound >= 1,
		"templates %d parts %d, copy %s, leftovers %d%s | control flagged %d (%s)",
		templateCount,
		partCount,
		if #copyFails == 0 then "equal" else "differs",
		#found,
		if #fails > 0 then ": " .. failList(fails) else "",
		#controlFound,
		failList(controlFound)
	)
end

-- ─── Schema ────────────────────────────────────────────────────────────────

-- A v3 record: the class, a hat and a cape owned and worn, and Equipped.Outfit as given (absent for nil).
local function schemaRecord(outfit: string?, owned: { string }): { [string]: any }
	local cosmetics: { [string]: boolean } = { [IDS.Hat] = true, [IDS.SchemaCape] = true }
	for _, id in owned do
		cosmetics[id] = true
	end
	local class = META.Profile.DefaultClass
	local equipped: { [string]: string } = { Class = class, Head = IDS.Hat, Cape = IDS.SchemaCape }
	if outfit then
		equipped.Outfit = outfit
	end
	return {
		SchemaVersion = OUTFIT_SCHEMA,
		Owned = { Cosmetics = cosmetics, Classes = { [class] = true } },
		Equipped = equipped,
	}
end

function Marks.Schema(): Mark
	local stats = live().StatsService
	local function migrated(record: { [string]: any }): any
		return stats._Test.Migrate(record)
	end
	-- The control first: a Head id sent as the outfit must not be kept as given.
	local wrong = migrated(schemaRecord(IDS.Hat, {}))
	local wrongOutfit = field(wrong.Equipped, OUTFIT_SLOT)
	local fails: { string } = {}
	local cases = {
		{ label = "none", record = schemaRecord(nil, {}), want = "" },
		{ label = "owned", record = schemaRecord(IDS.Outfit, { IDS.Outfit }), want = IDS.Outfit },
		{ label = "unowned", record = schemaRecord(IDS.Unowned, {}), want = "" },
	}
	local read: { string } = {}
	for _, case in cases do
		local out = migrated(case.record)
		local outfit = field(out.Equipped, OUTFIT_SLOT)
		table.insert(
			read,
			string.format("%s=%q v%s", case.label, tostring(outfit), tostring(out.SchemaVersion))
		)
		if outfit ~= case.want then
			table.insert(fails, string.format("%s outfit %q", case.label, tostring(outfit)))
		end
		if out.SchemaVersion ~= stats.SCHEMA_VERSION then
			table.insert(
				fails,
				string.format("%s SchemaVersion %s", case.label, tostring(out.SchemaVersion))
			)
		end
		for key, value in case.record.Equipped do
			if key ~= OUTFIT_SLOT and field(out.Equipped, key) ~= value then
				table.insert(fails, string.format("%s %s changed", case.label, key))
			end
		end
	end
	return mark(
		#fails == 0,
		wrongOutfit ~= IDS.Hat,
		"%s%s | control: a Head id in Outfit loads %q",
		table.concat(read, ", "),
		if #fails > 0 then "; " .. failList(fails) else "",
		tostring(wrongOutfit)
	)
end

-- ─── Hinge (server half) ───────────────────────────────────────────────────

-- A part's box in `frame`: its centre and half extents along the frame's axes (KitArt.Validate's measure).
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

-- The template's rows with a Vector3 KitHinge, and the worst gap from a row's top face or Z extent.
local function hingeData(template: Instance?): (number, number)
	local handle = if template and template:IsA("Model") then template.PrimaryPart else nil
	if not template or not handle then
		return 0, math.huge
	end
	local frame = handle.CFrame * COS.CapeJointC1
	local rows, worst = 0, 0
	for index = 1, PARTS.RowCount do
		local row = template:FindFirstChild(PARTS.RowPrefix .. index)
		local hinge = if row then row:GetAttribute(ATTR.Hinge) else nil
		if row and row:IsA("BasePart") and typeof(hinge) == "Vector3" then
			rows += 1
			local centre, half = boxIn(frame, row)
			local gapTop = math.abs(hinge.Y - (centre.Y + half.Y))
			local gapZ = math.max(0, math.abs(hinge.Z - centre.Z) - half.Z)
			worst = math.max(worst, gapTop, gapZ)
		end
	end
	return rows, worst
end

function Marks.HingeServer(p: Player): Mark
	local deps = live()
	-- The control first: the same cape with Sway = false hangs rigid, on no CapeRow motor.
	local scratch = CharacterRig.Build()
	local rigid = Wear.Attach(scratch, "Cape", IDS.Cape, { Sway = false })
	local rigidInfo = wornInfo(scratch, "Cape")
	local controlHinges = if rigidInfo then rigidInfo.Hinges or 0 else -1
	scratch:Destroy()
	local fails: { string } = {}
	local source = templates()
	local rows, worst = hingeData(if source then source:FindFirstChild(IDS.Cape) else nil)
	if rows ~= PARTS.RowCount then
		table.insert(fails, string.format("template rows %d of %d", rows, PARTS.RowCount))
	elseif worst > KIT.HingeTolerance then
		table.insert(fails, string.format("hinge gap %.3f > %.3f", worst, KIT.HingeTolerance))
	end
	-- Worn on the town character, in the hub.
	local character = p.Character
	local profile = deps.StatsService.Read(p)
	if character and profile and profile.Equipped.Cape ~= IDS.Cape then
		grant(p, { { Op = "Set", Path = "Equipped.Cape", Value = IDS.Cape } })
	end
	if character then
		deps.CosmeticService.Dress(p, character, nil)
	end
	local capeName = Wear.WornName("Cape")
	local cape = if character and capeName then character:FindFirstChild(capeName) else nil
	local torso = if character then character:FindFirstChild("Torso") else nil
	local motors, chained, wiringWorst = 0, 0, 0
	if cape and torso and torso:IsA("BasePart") then
		for index = 1, PARTS.RowCount do
			local row = cape:FindFirstChild(PARTS.RowPrefix .. index)
			local found = if row then row:FindFirstChild(JOINTS.HingePrefix .. index) else nil
			if found and found:IsA("Motor6D") then
				motors += 1
				local above = cape:FindFirstChild(
					if index == 1 then PARTS.Collar else PARTS.RowPrefix .. (index - 1)
				)
				if found.Part0 == above and found.Part1 == row then
					chained += 1
				end
				local hinge = if row then row:GetAttribute(ATTR.Hinge) else nil
				local part0 = found.Part0
				if typeof(hinge) == "Vector3" and part0 then
					local world = (part0.CFrame * found.C0).Position
					local want = (torso.CFrame * COS.CapeJointC0 * CFrame.new(hinge)).Position
					wiringWorst = math.max(wiringWorst, (world - want).Magnitude)
				else
					wiringWorst = math.huge
				end
			end
		end
	else
		table.insert(fails, "no worn " .. IDS.Cape)
	end
	local capeJoints = 0
	for _, inst in if character then character:GetDescendants() else {} do
		if inst:IsA("Motor6D") and inst.Name == CAPE_JOINT then
			capeJoints += 1
		end
	end
	if motors ~= PARTS.RowCount or chained ~= PARTS.RowCount then
		table.insert(fails, string.format("motors %d chained %d", motors, chained))
	end
	if capeJoints ~= 1 then
		table.insert(fails, string.format("%d %s", capeJoints, CAPE_JOINT))
	end
	if motors > 0 and wiringWorst > HINGE_WIRING then
		table.insert(fails, string.format("wiring %.4f", wiringWorst))
	end
	return mark(
		#fails == 0,
		rigid ~= nil and controlHinges == 0,
		"server: template rows %d worst gap %.3f; worn motors %d chained %d, %s %d, wiring %.4f%s | control: Sway = false hinges %d",
		rows,
		worst,
		motors,
		chained,
		CAPE_JOINT,
		capeJoints,
		wiringWorst,
		if #fails > 0 then "; " .. failList(fails) else "",
		controlHinges
	)
end

-- ─── Mythic (server half) ──────────────────────────────────────────────────

-- The probe rig wearing `id` in `slot`, by its worn KitKey.
local function probeWearing(probes: { [string]: Model }, slot: string, id: string): Model?
	for _, rig in probes do
		local info = wornInfo(rig, slot)
		if rig.Parent and info and info.KitKey == id then
			return rig
		end
	end
	return nil
end
Marks.ProbeWearing = probeWearing

function Marks.MythicServer(probes: { [string]: Model }): Mark
	local fails: { string } = {}
	local spinRig = probeWearing(probes, "Head", IDS.SpinHat)
	local hat = if spinRig then spinRig:FindFirstChild(HAT_NAME) else nil
	local spin = if hat then hat:FindFirstChild(PARTS.Spin) else nil
	local motor = if spin then spin:FindFirstChild(JOINTS.Spin) else nil
	local head = if spinRig then spinRig:FindFirstChild("Head") else nil
	local spinOk = motor ~= nil
		and motor:IsA("Motor6D")
		and head ~= nil
		and motor.Part0 == head
		and motor.Part1 == spin
	if not spinOk then
		table.insert(fails, IDS.SpinHat .. " " .. JOINTS.Spin)
	end
	local present: { string } = {}
	for id, row in LOOPS do
		local cosRow = COS.Rows[id]
		local slot: string = if cosRow then cosRow.Slot else "Cape"
		local rig = probeWearing(probes, slot, id)
		local name = Wear.WornName(slot)
		local model = if rig and name then rig:FindFirstChild(name) else nil
		local n = 0
		for _, partName in row.Parts do
			local part = if model then model:FindFirstChild(partName) else nil
			if part and part:IsA("BasePart") then
				n += 1
			end
		end
		table.insert(present, string.format("%s %d/%d", id, n, #row.Parts))
		if n ~= #row.Parts then
			table.insert(fails, string.format("%s loop parts %d of %d", id, n, #row.Parts))
		end
	end
	table.sort(present)
	return mark(
		#fails == 0,
		false, -- judged by the client's control (_SetMythicRange(0))
		"server: %s %s; loops %s%s",
		JOINTS.Spin,
		if spinOk then "Head -> Spin" else "missing",
		table.concat(present, ", "),
		if #fails > 0 then "; " .. failList(fails) else ""
	)
end

-- ─── Client marks ──────────────────────────────────────────────────────────

-- A WardrobeProbe reading: ok is its real path, control.failed its control.
function Marks.Client(id: string): Mark
	local e = evidence[id]
	if type(e) ~= "table" then
		return mark(
			false,
			false,
			"no %s evidence: run WardrobeProbe.Run:Invoke(%q), then clientEvidence",
			id,
			id
		)
	end
	local control = field(e, "control")
	return mark(
		e.ok == true,
		field(control, "failed") == true,
		"%s ok=%s%s real=%s | control %s",
		id,
		tostring(e.ok),
		if e.why then " why=" .. tostring(e.why) else "",
		brief(e.real),
		brief(control)
	)
end

-- A client reading and its server half. serverControl: the half runs a control of its own that must fail too
-- (Hinge's Sway = false); otherwise the client's control stands for the mark (Mythic's _SetMythicRange(0)).
function Marks.Join(client: Mark, server: Mark?, serverControl: boolean): Mark
	if not server then
		return {
			pass = false,
			controlFailed = client.controlFailed,
			evidence = "server half not run (t152Server) | " .. client.evidence,
		}
	end
	return {
		pass = client.pass and server.pass,
		controlFailed = client.controlFailed and (server.controlFailed or not serverControl),
		evidence = server.evidence .. " | " .. client.evidence,
	}
end

return Marks
