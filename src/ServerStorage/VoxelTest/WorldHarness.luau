--!strict
--[[
	WorldHarness (Studio only)
	==========================
	C115-C121, slice 5's world, added to BotHarness the way AudioHarness adds its own. Loaded by MetaHarness only with
	Theme.Polish.Enabled. The client's half is Controllers.WorldProbe. C114 (the switch off) cannot live here, since
	nothing of slice 5 loads with the switch off: it is MapPrint read in Edit and in a switch-off boot.
	  C115 the contract after dressing, both ways, MapPrint.RUNTIME excused, with planted controls
	  C116 lighting      C117 effects and the fire's sound      C118 cost
	  C119 HubDress's keep rules on copies of every saved zone (DressControls, run in Edit, where every zone is still as
	       saved) and of the zones play leaves undressed, its refusals, and a fixture
	  C120 ModeStatues on stand-ins and the real statues: labels, prompts, the presses' queue, the controls
	  C121 the hub bots' walks: Brains.Hub never chooses one HubWalks found blocked, nor one blocked from where a bot
	       really stops, with controls; and real hub bots for a while (wHubBots), every walk they start held to the oracle
	The Edit reading is one JSON baseline, { zones, contract, controls, source, statues }, which the Edit chunk leaves in
	ServerStorage.VoxelTest's WorldBaseline attribute (play copies it) or a command passes. That chunk is the repo file
	T-Interactive/games/voxelwars/tools/checks/edit-baseline.luau (execute_luau, Edit, before play; it also runs C119's
	Edit half, C119Edit, and leaves WorldBaseline and C114Edit, cleared after the play): it requires fresh clones of
	Shared.Config, MetaConfig and Theme, since a plain require in Edit can read the Edit VM's stale cached Config (T68).
	Commands: wBaseline { json? }, wContract, wContractControls, wServerLight, wControls, wStandIns { set },
	wQueueWatch { seconds }, wStatueServer, wPartCount, wHubWalks { picks?, seed? }, wHubBots { seconds?, count? },
	wHubBotsResult.
	C122 the town walk: t122Begin counts every station press made within reach, the Training gate's and the Hall of Fame,
	     into ServerStorage.VoxelTest's TownVisits, and sets the player attribute that starts WorldProbe's town
	     sampler (C122Client); t122End stops both
	C123 the Vault (architecture-vault.md section 7), seven marks, ServerStorage.VoxelTest's VaultMarks counting those
	     passed. Here: Hidden (every part under the Layout's Hides unseen and not solid, every light off, as many as
	     HubDress reports and the Edit reading counted) and Placed (both new chests, their spills and the well's pieces
	     where the design stands them), each with its control. WorldProbe's: Idle, Near, Answer, Rest and FX, carried
	     here as C123Client evidence. t123Begin runs Hidden and Placed and starts WorldProbe's Vault sampler;
	     t123Policy { allowed } sets the test player's PaidRandomAllowed (nil restores it); t123Rest and t123Fx run
	     those client marks; t123Tally counts VaultMarks; t123End restores the policy, stops the sampler and counts.
	     wPoints counts the map's Vault point anchors for C117's expectation
	In the town (Workspace.Map's TownLayout) C115 holds the live map against the baseline's expected reading (its
	expected = MapPrint.Expected in Edit), C118 aims at TOWN_PART_AIM with the town's source, C121 wants every intended
	walk open and a live run from inside two rooms in which every bot crosses a door and none sticks; with it false
	every check reads as before.
	These prove what was kept, lit, running and chosen. Nobody has judged how any of it looks.
]]

local CollectionService = game:GetService("CollectionService")

local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local Modes = Server:WaitForChild("Modes")
local HubDress = require(Services:WaitForChild("HubDress"))
local BotService = require(Services:WaitForChild("BotService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local Bots = Server:WaitForChild("Bots")
local HubWalks = require(Bots:WaitForChild("HubWalks"))
local HubBrain = require(Bots:WaitForChild("Brains"):WaitForChild("Hub"))
local BotHarness = require(script.Parent:WaitForChild("BotHarness"))
local MapPrint = require(script.Parent:WaitForChild("MapPrint"))
local DressControls = require(script.Parent:WaitForChild("DressControls"))

type Check = { pass: boolean, evidence: string }
type WalkPair = { A: BasePart, B: BasePart, Open: boolean, Blockers: { BasePart } }

local HUB = Config.Meta.Hub
local WORLD = HUB.World :: { [string]: any }
local DRESS = WORLD.Dress
local WALKS = WORLD.HubWalks
local PRESETS = HUB.LightPresets :: { [string]: any }
local CHECK_IDS = { "C115", "C116", "C117", "C118", "C119", "C120", "C121", "C122", "C123" }
local LIGHT_SLOTS = { "Bloom", "Grade", "SunRays", "Sky", "Clouds" }
local SHOWN = 6 -- examples of a failure kept in the evidence
local BASELINE_ATTRIBUTE = "WorldBaseline" -- on ServerStorage.VoxelTest, left by the Edit chunk
-- C115's controls: an attribute no RUNTIME row names, beside an excused one; a RUNTIME attribute's name on a kept item
-- no row names; a Part named Statue where only a Model of that name is excused.
local PLANT_ATTRIBUTE = "WorldHarnessPlanted"
local PLANT_SLOT = "LeaderboardRow.Board_TopKills.StatueSlot"
local PLANT_ITEM = "ShopStall.PromptAnchor"
local PLANT_BOARD = "LeaderboardRow.Board_FastestWin"
local PLANT_PART = "Statue"
local PART_AIM = 3000 -- the plan's aim for Workspace.Map's parts once the whole hub is dressed (its ceiling is 5,000)
local WALK_PICKS = 150 -- C121: choices asked of Brains.Hub from each waypoint
local WALK_SEED = 121
local WALK_SAMPLE_STEP = 0.5 -- studs between the oracle's samples along a walk
-- studs: the oracle samples this far inside a walk's box. ArenaPortal.StepLower's top is exactly StepHeight up, so it
-- only touches the box, and HubWalks reads an exact touch either way within float noise; it is a walkable ledge.
local WALK_SAMPLE_INSET = 0.01
local WALK_PLANT_SIZE = Vector3.new(1, 4, 1) -- C121's planted solid, CanQuery off as a kit Collision box is
local WALK_PLANT_NAME = "WorldHarnessWalkBlock"
local ARRIVE_DISTANCE: number = Config.Bots.ArriveDistance -- a bot counts as arrived this far short of a waypoint
local WALK_STOP_SHARES = { 1, 0.75, 0.5 } -- C121's chains: where short of the waypoint the next walk is tried from
local LIVE_SECONDS = 120 -- C121's live run with real hub bots
local LIVE_BOTS = 2
local LIVE_BOTS_MAX = 3 -- MetaHarness's hubBots allows no more
local LIVE_SAMPLE_SECONDS = 0.5
local LIVE_MIN_PHYSICS_FPS = 40 -- C121-OVERLAP-GUARD: the live run voids itself under this
local LIVE_LOW_PHYSICS_SECONDS = 5 -- for longer than this (S6e: wHubWalks beside it held physics at 12.5-45 FPS)
local STATUES = WORLD.Statues
local STANDIN_ATTRIBUTE = "WorldHarnessStandIn"
local STANDIN_ZONE = "Plaza"
local STANDIN_SIZE = Vector3.new(2, 4, 2)
local STANDIN_TRANSPARENCY = 0.4
local STANDIN_RADIUS = 6 -- studs from the player: every stand-in's prompt inside a station's 10
local STANDIN_DROP = 1 -- the body's centre this far under the player's root, so it stands on the floor
local STANDIN_GONE_WAIT = 0.5 -- seconds: the client sees a stand-in go before it comes back
local CONTROL_FURTHER = 3 -- studs: the controls stand this much further out
local PROMPT_UP = 0.5 -- PromptPoint over the body's centre, on the face toward the player: 2.5 up from its foot
local PROMPT_OUT = 0.5 -- and this far in front of that face
local LABEL_ABOVE = 1.5 -- LabelPoint over the body's top, as the contract asks
local UNKNOWN_ID = "Nope"
local NO_LABEL_ID = "Spleef"
local QUEUE_WATCH_SECONDS = 20
local QUEUE_SAMPLE_SECONDS = 0.05
local QUEUE_PATH = { "none", "BedWars", "SkyWars", "none" } -- C120's presses: join, move to another mode, leave
-- The town (architecture-town.md section 7), only while Workspace.Map's TownLayout is true.
local TOWN_ATTRIBUTE = "TownLayout" -- on Workspace.Map, HubDress its one writer
local TOWN_ZONES: { string } = if WORLD.Layout then WORLD.Layout.Zones else {}
local TOWN_SOURCE: string = if WORLD.Layout then WORLD.Layout.Source else DRESS.Source
local TOWN_PART_AIM = 3500 -- a reviewed change from 3,000
local TOWN_WAYPOINTS = 61
local TOO_FAR = "(beyond MaxWalk)" -- C121's byZone row for pairs HubWalks shut untested
-- Section 3's intended walks, every one of which must be open (other open walks are fine).
local TOWN_WALKS = table.concat({
	"01-02 01-03 01-28 01-29 02-04 02-07 03-05 03-08 04-06 04-09 05-06 05-10 06-11 06-12 06-13",
	"07-09 07-18 07-28 07-58 08-10 08-22 08-29 08-59 09-12 09-14 09-18 09-60 10-13 10-16 10-22",
	"10-61 12-14 12-37 13-16 13-39 14-15 14-60 16-17 16-61 18-19 18-58 18-60 19-20 19-21 20-21",
	"22-23 24-25 24-28 24-30 24-58 26-27 26-29 26-31 26-59 28-30 28-58 29-31 29-59 30-32 31-33",
	"32-34 32-53 33-34 33-57 34-35 35-36 37-38 37-50 38-41 38-42 39-40 39-54 40-41 40-46 42-43",
	"42-45 43-44 44-45 46-47 47-48 48-49 50-51 51-52 52-53 51-60 52-58 54-55 55-56 56-57 55-61",
	"56-59",
}, " ")
local TOWN_WAYPOINT_PREFIX = "Waypoint_"
local TOWN_WAYPOINT_HOLDER = "HubWaypoints"
local TOWN_LIVE_SECONDS = 240 -- C121's live run, at most
local TOWN_LIVE_MIN_SECONDS = 120 -- and at least (slice 5's whole run), so its 0 stuck covers more than the walks out
-- Inside the Shop and the Locker: each one's only open walk is out through its door (C121Server proves 16-17 and 24-25
-- open), so every bot crosses a door on its first walk instead of 1 time in 4 from a door waypoint.
local TOWN_LIVE_AT = { "Waypoint_17", "Waypoint_25" }
local TOWN_BOT_LIFT = 3 -- studs over a waypoint a placed bot starts, to land on the floor
local TOWN_ROOM_ZONES =
	{ "IndexLibrary", "ClassesHall", "LockerBooth", "ShopStall", "UpgradesStall", "CrateStage" }
local TOWN_ROOM_BUILDING = "Building"
local TOWN_ROOM_VOLUME = "InteriorVolume"
-- C122: the walk's ten visits, ServerStorage.VoxelTest's TownVisits counting them.
local TOWN_VISITS_ATTRIBUTE = "TownVisits"
local TOWN_VISIT_KEYS = {
	"Portal",
	"Shop",
	"Upgrades",
	"Crates",
	"Index",
	"ClassesEntrance",
	"ClassesBay",
	"Locker",
	"HallOfFame",
	"TrainingGate",
}
local TOWN_STATION_TAG = "HubStation"
local TOWN_STATION_PROMPT = "StationPrompt"
local TOWN_CLASSES_ENTRANCE = "EntrancePromptAnchor" -- the Classes station's door prompt; every other is a bay's
local TOWN_VISIT_SLACK = 0.5 -- studs past a prompt's range that a press still counts from
local TOWN_HALL_PLATE = "LeaderboardRow.Board_BestStreak.Plate"
local TOWN_HALL_RADIUS = 12 -- studs from the plate that count as at the Hall of Fame
local TOWN_HALL_SAMPLE_SECONDS = 0.25
local TOWN_PROBE_ATTRIBUTE = "WorldProbeTown" -- the player attribute WorldProbe's town sampler listens to
-- C115 in the town: each chest's box on its plinth's top and centre (architecture-town.md, Risk Areas).
local TOWN_PLINTHS = {
	{
		Display = "CrateStage.CrateDisplay_Wood",
		Plinth = "CrateStage.Building.Interior.Plinth_Chest_Wood.Plinth_Chest_Wood",
	},
	{
		Display = "CrateStage.CrateDisplay_Gem",
		Plinth = "CrateStage.Building.Interior.Plinth_Chest_Gem.Plinth_Chest_Gem",
	},
}
local TOWN_PLINTH_RISE_SLACK = 0.05
local TOWN_PLINTH_CENTRE_SLACK = 0.1
-- C123, the Vault (architecture-vault.md sections 1 and 7), only while the town is laid out.
local LAYOUT_ROWS: { [string]: any }? = WORLD.Layout
local POINT_ANCHORS: { { Pattern: string } } = WORLD.Effects.Points.Anchors
local VAULT_MARKS_ATTRIBUTE = "VaultMarks" -- on ServerStorage.VoxelTest: the C123 marks passed
local VAULT_MARK_COUNT = 7
local VAULT_CLIENT_MARKS = { "Idle", "Near", "Answer", "Rest", "FX" } -- WorldProbe's, as C123Client
local VAULT_PROBE_ATTRIBUTE = "WorldProbeVault" -- the player attribute WorldProbe's Vault commands listen to
local VAULT_POLICY_ATTRIBUTE = "PaidRandomAllowed" -- PolicyGate's; t123Policy sets it for the test player only
local VAULT_ROOM = "CrateStage.Building.Interior"
local VAULT_WOOD_PLINTH = "CrateStage.Building.Interior.Plinth_Chest_Wood.Plinth_Chest_Wood"
local VAULT_GEM_PLINTH = "CrateStage.Building.Interior.Plinth_Chest_Gem.Plinth_Chest_Gem"
local VAULT_CHESTS = {
	{
		Name = "Chest_Vault_Wood",
		Plinth = VAULT_WOOD_PLINTH,
		Parts = { "Body", "Lid", "Lock", "Spill_Pane", "Collision_Body" },
	},
	{
		Name = "Chest_Vault_Gem",
		Plinth = VAULT_GEM_PLINTH,
		Parts = { "Body", "Lid", "Lock", "Crest", "Spill_Pane", "Collision_Body" },
	},
}
local VAULT_ATTACHMENTS = { "Hinge", "Mouth", "LockSeat" } -- on each chest's Body
local VAULT_COLLISION = "Collision_Body"
-- The town-art pipeline's mark on every kit model it places (its re-run clears by it): a piece's top may carry it.
local VAULT_KIT_ATTRIBUTE = "KitArt"
local VAULT_SPILLS = {
	{ Name = "Coin_Spill_Plinth", Plinth = VAULT_WOOD_PLINTH },
	{ Name = "Gem_Spill_Plinth", Plinth = VAULT_GEM_PLINTH },
}
local VAULT_FX_PARTS = { "Vault_Well_Light", "FxAnchor_WellDust", "FxGlint_PileN", "FxGlint_PileS" }
local VAULT_WELL_LIGHT = "Vault_Well_Light"
local VAULT_WELL_GLOW = "Glow"
local VAULT_SHAFT = "WellShaft"
local VAULT_SHAFT_TOP = "ShaftTop"
local VAULT_SHAFT_BOTTOM = "ShaftBottom"
local VAULT_TOP_SLACK = 0.05 -- studs: a piece's bottom on its plinth's top
local VAULT_CENTRE_SLACK = 0.1 -- studs: a chest's middle over its plinth's
local VAULT_PLINTH_HALF = 3 -- the plinth's top is 6 x 6
local VAULT_INSIDE_SLACK = 0.05
local VAULT_FRONT = Vector3.new(-1, 0, 0) -- toward the door: a chest's front (its pivot's +Z) faces it
local VAULT_FRONT_DOT = 0.99
local VAULT_WELL_CENTRE = Vector3.new(86, 0, 79) -- the ceiling well, read from Ceiling_Oculus_16
local VAULT_WELL_HALF = 2.6 -- half the well's side: the shaft's Width0 4.4 plus 0.8
local VAULT_WELL_TOP = 221.5 -- nothing new stands above this in the well's column
local VAULT_CONTROL_LIFT = Vector3.new(0, 0.5, 0) -- Placed's control: the Wood chest lifted this much

local WorldHarness = {}

local evidence: { [string]: any } = {}
local c121Running = { walks = false, bots = false } -- each C121 run refuses while either runs
local mark: () -> () = function() end
local baseline: { [string]: any }? = nil
local serverLight: { [Instance]: { [string]: any } } = {}

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, SHOWN), 1, {})
	return table.concat(shown, "; ")
		.. (if #fails > SHOWN then " (+" .. (#fails - SHOWN) .. ")" else "")
end

local function map(): Instance?
	return workspace:FindFirstChild(DRESS.MapName)
end

-- Whether HubDress has laid the town out.
local function townOn(m: Instance): boolean
	return m:GetAttribute(TOWN_ATTRIBUTE) == true
end

-- The ServerStorage root this session's hub was dressed from.
local function sourceName(): string
	local m = map()
	return if m and townOn(m) then TOWN_SOURCE else DRESS.Source
end

-- The instance at a dot path under the map, or nil.
local function find(m: Instance, path: string): Instance?
	local at: Instance? = m
	for name in string.gmatch(path, "[^.]+") do
		at = if at then at:FindFirstChild(name) else nil
	end
	return at
end

-- ─── The server's Lighting: read once at start, never written after ───────

local function lightRows(): { [Instance]: { [string]: any } }
	local keys: { [string]: { [string]: boolean } } = {}
	for _, preset in PRESETS do
		local function add(slot: string, rows: { [string]: any }?)
			local set = keys[slot] or {}
			keys[slot] = set
			for key in rows or {} do
				set[key] = true
			end
		end
		local plain: { [string]: any } = {}
		for key, value in preset do
			if type(value) ~= "table" then
				plain[key] = value
			end
		end
		add("Lighting", plain)
		add("Lighting", preset.PostFx and preset.PostFx.Lighting)
		add("Atmosphere", preset.Atmosphere)
		for _, slot in LIGHT_SLOTS do
			add(slot, preset.PostFx and preset.PostFx[slot])
		end
	end
	local out: { [Instance]: { [string]: any } } = {}
	local function readAll(inst: Instance?, slot: string)
		if not inst then
			return
		end
		local values: { [string]: any } = {}
		for key in keys[slot] do
			local ok, value = pcall(function()
				return (inst :: any)[key]
			end)
			if ok then
				values[key] = value
			end
		end
		out[inst] = values
	end
	readAll(Lighting, "Lighting")
	readAll(Lighting:FindFirstChildOfClass("Atmosphere"), "Atmosphere")
	for _, slot in LIGHT_SLOTS do
		local parent: Instance = if slot == "Clouds" then workspace.Terrain else Lighting
		readAll(parent:FindFirstChild(HUB.PostFxNames[slot]), slot)
	end
	return out
end

local handlers: { [string]: (any) -> any } = {}

handlers.wBaseline = function(args)
	local json = if type(args.json) == "string"
		then args.json
		else script.Parent:GetAttribute(BASELINE_ATTRIBUTE)
	if type(json) ~= "string" then
		return { ok = false, error = "no json and no " .. BASELINE_ATTRIBUTE }
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
	if
		not ok
		or type(decoded) ~= "table"
		or type(decoded.contract) ~= "table"
		or type(decoded.zones) ~= "table"
	then
		return { ok = false, error = "needs json { zones, contract, controls, source, statues }" }
	end
	baseline = decoded
	return { ok = true, items = #decoded.contract, controls = decoded.controls ~= nil }
end

-- ─── C123: the Vault's hides and pieces (and C115's hidden count) ─────────

-- Everything under the Layout's Hides: each part still seen or solid and each light still on, and how many parts.
local function hiddenRead(m: Instance): ({ string }, number)
	local fails: { string } = {}
	local parts = 0
	local rows = LAYOUT_ROWS
	for _, path in if rows and rows.Hides then rows.Hides else {} do
		local target = find(m, path)
		if not target then
			table.insert(fails, "no " .. tostring(path) .. " to be hidden")
			continue
		end
		local reach = target:GetDescendants()
		table.insert(reach, target)
		for _, d in reach do
			if d:IsA("BasePart") then
				parts += 1
				if
					d.Transparency ~= 1
					or d.CastShadow
					or d.CanCollide
					or d.CanQuery
					or d.CanTouch
				then
					table.insert(fails, d:GetFullName() .. " is seen or solid")
				end
			elseif d:IsA("Light") and d.Enabled then
				table.insert(fails, d:GetFullName() .. " is lit")
			end
		end
	end
	return fails, parts
end

-- What HubDress says the Hides hid.
local function reportedHidden(): number?
	local layout = HubDress.Report().Layout
	return if type(layout) == "table" then (layout :: any).hidden else nil
end

-- A box's world-axis extents.
local function worldExtents(cf: CFrame, size: Vector3): Vector3
	local right, up, look = cf.RightVector, cf.UpVector, cf.LookVector
	return Vector3.new(
		math.abs(right.X) * size.X + math.abs(up.X) * size.Y + math.abs(look.X) * size.Z,
		math.abs(right.Y) * size.X + math.abs(up.Y) * size.Y + math.abs(look.Y) * size.Z,
		math.abs(right.Z) * size.X + math.abs(up.Z) * size.Y + math.abs(look.Z) * size.Z
	)
end

-- Every instance named `name` under `root`.
local function named(root: Instance, name: string): { Instance }
	local found: { Instance } = {}
	for _, d in root:GetDescendants() do
		if d.Name == name then
			table.insert(found, d)
		end
	end
	return found
end

-- Those of `found` that count as pieces: a BasePart inside a found Model of its own name is that model's mesh (a kit
-- piece's one mesh carries its model's name), so it is left out; any other found instance counts, nested or not.
local function outermost(found: { Instance }): { Instance }
	local out: { Instance } = {}
	for _, d in found do
		local inner = false
		if d:IsA("BasePart") then
			for _, other in found do
				inner = inner or (other ~= d and other:IsA("Model") and d:IsDescendantOf(other))
			end
		end
		if not inner then
			table.insert(out, d)
		end
	end
	return out
end

-- How many instances under `root` the town-art pipeline placed from kit `key`, whatever it named them (a second row of
-- one key in one folder is named key_2).
local function kitCopies(root: Instance, key: string): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:GetAttribute(VAULT_KIT_ATTRIBUTE) == key then
			n += 1
		end
	end
	return n
end

-- Where a piece stands against its plinth: its bottom over the plinth's top, its middle off the plinth's, and how far
-- its footprint reaches past the plinth's 6 x 6.
local function onPlinth(box: CFrame, size: Vector3, plinth: BasePart): (number, number, number)
	local e = worldExtents(box, size)
	local bottom = box.Position.Y - e.Y / 2
	local top = plinth.Position.Y + plinth.Size.Y / 2
	local dx, dz = box.Position.X - plinth.Position.X, box.Position.Z - plinth.Position.Z
	local past = math.max(math.abs(dx) + e.X / 2, math.abs(dz) + e.Z / 2) - VAULT_PLINTH_HALF
	return bottom - top, Vector3.new(dx, 0, dz).Magnitude, past
end

-- A visual piece's parts are not solid, a Collision_Body is solid and not queried, and nothing carries a tag or an
-- attribute (so HubDress's refusal test and the map's contract never see them) but the pipeline's KitArt on its top.
local function pieceFails(model: Instance, fails: { string })
	local reach = model:GetDescendants()
	table.insert(reach, model)
	for _, d in reach do
		local attributes = d:GetAttributes()
		if d == model then
			attributes[VAULT_KIT_ATTRIBUTE] = nil
		end
		if #CollectionService:GetTags(d) > 0 or next(attributes) ~= nil then
			table.insert(fails, d:GetFullName() .. " has a tag or an attribute")
		end
		if d:IsA("BasePart") then
			if d.Name == VAULT_COLLISION then
				if not d.CanCollide or d.CanQuery or d.Transparency ~= 1 then
					table.insert(fails, d:GetFullName() .. " is not a solid, unqueried, unseen box")
				end
			elseif d.CanCollide or d.CanQuery or d.CanTouch then
				table.insert(fails, d:GetFullName() .. " is solid, queried or touched")
			end
		end
	end
end

-- Placed: the new chests, their spills and the well's pieces where section 1 stands them.
local function placedRead(m: Instance): { string }
	local fails: { string } = {}
	local room = find(m, VAULT_ROOM)
	if not room then
		return { "no " .. VAULT_ROOM }
	end
	local newParts: { BasePart } = {}
	local function collect(root: Instance)
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(newParts, d)
			end
		end
		if root:IsA("BasePart") then
			table.insert(newParts, root)
		end
	end
	for _, chest in VAULT_CHESTS do
		local found = outermost(named(room, chest.Name))
		local model = found[1]
		local plinth = find(m, chest.Plinth)
		local copies = kitCopies(room, chest.Name)
		if #found ~= 1 or copies > 1 or not model:IsA("Model") then
			table.insert(
				fails,
				string.format(
					"%d %s under %s (%d kit copies), wants one Model",
					#found,
					chest.Name,
					VAULT_ROOM,
					copies
				)
			)
			continue
		elseif not plinth or not plinth:IsA("BasePart") then
			table.insert(fails, "no " .. chest.Plinth)
			continue
		end
		collect(model)
		for _, partName in chest.Parts do
			local part = model:FindFirstChild(partName)
			if not part or not part:IsA("BasePart") then
				table.insert(fails, chest.Name .. " has no part " .. partName)
			end
		end
		local body = model:FindFirstChild("Body")
		for _, attachmentName in VAULT_ATTACHMENTS do
			local attachment = if body then body:FindFirstChild(attachmentName) else nil
			if not attachment or not attachment:IsA("Attachment") then
				table.insert(fails, chest.Name .. ".Body has no Attachment " .. attachmentName)
			end
		end
		local box, size = model:GetBoundingBox()
		local rise, off, past = onPlinth(box, size, plinth)
		if
			math.abs(rise) > VAULT_TOP_SLACK
			or off > VAULT_CENTRE_SLACK
			or past > VAULT_INSIDE_SLACK
		then
			table.insert(
				fails,
				string.format(
					"%s stands %.3f over its plinth, %.3f off its middle, %.3f past its edge",
					chest.Name,
					rise,
					off,
					past
				)
			)
		end
		local front = model:GetPivot():VectorToWorldSpace(Vector3.zAxis)
		if front:Dot(VAULT_FRONT) < VAULT_FRONT_DOT then
			table.insert(
				fails,
				string.format("%s faces %s, not the door", chest.Name, tostring(front))
			)
		end
		pieceFails(model, fails)
	end
	for _, spill in VAULT_SPILLS do
		local found = outermost(named(room, spill.Name))
		local piece = found[1]
		local plinth = find(m, spill.Plinth)
		local copies = kitCopies(room, spill.Name)
		if
			#found ~= 1
			or copies > 1
			or not (piece:IsA("Model") or piece:IsA("BasePart"))
			or not plinth
			or not plinth:IsA("BasePart")
		then
			table.insert(
				fails,
				string.format(
					"%d %s under %s (%d kit copies), wants one on its plinth",
					#found,
					spill.Name,
					VAULT_ROOM,
					copies
				)
			)
			continue
		end
		collect(piece)
		local box: CFrame, size: Vector3
		if piece:IsA("Model") then
			box, size = piece:GetBoundingBox()
		else
			box, size = (piece :: BasePart).CFrame, (piece :: BasePart).Size
		end
		local rise, _, past = onPlinth(box, size, plinth)
		local middle =
			Vector3.new(box.Position.X - plinth.Position.X, 0, box.Position.Z - plinth.Position.Z)
		if
			math.abs(rise) > VAULT_TOP_SLACK
			or math.max(math.abs(middle.X), math.abs(middle.Z)) > VAULT_PLINTH_HALF
		then
			table.insert(
				fails,
				string.format(
					"%s stands %.3f over its plinth, its middle off it (%.2f past)",
					spill.Name,
					rise,
					past
				)
			)
		end
		pieceFails(piece, fails)
	end
	for _, partName in VAULT_FX_PARTS do
		local found = named(room, partName)
		local part = found[1]
		if #found ~= 1 or not part:IsA("BasePart") then
			table.insert(
				fails,
				string.format("%d %s under %s, wants one part", #found, partName, VAULT_ROOM)
			)
			continue
		end
		collect(part)
		if
			part.Transparency ~= 1
			or part.CanCollide
			or part.CanQuery
			or part.CanTouch
			or part.CastShadow
		then
			table.insert(fails, part:GetFullName() .. " is seen or solid")
		end
	end
	local well = room:FindFirstChild(VAULT_WELL_LIGHT, true)
	if well then
		local glow = well:FindFirstChild(VAULT_WELL_GLOW)
		local top, bottom =
			well:FindFirstChild(VAULT_SHAFT_TOP), well:FindFirstChild(VAULT_SHAFT_BOTTOM)
		local shaft = well:FindFirstChild(VAULT_SHAFT)
		if not glow or not glow:IsA("PointLight") or glow.Shadows then
			table.insert(
				fails,
				VAULT_WELL_LIGHT .. " has no shadowless PointLight " .. VAULT_WELL_GLOW
			)
		end
		if
			not top
			or not top:IsA("Attachment")
			or not bottom
			or not bottom:IsA("Attachment")
			or not shaft
			or not shaft:IsA("Beam")
			or shaft.Attachment0 ~= top
			or shaft.Attachment1 ~= bottom
		then
			table.insert(
				fails,
				VAULT_WELL_LIGHT .. " has no " .. VAULT_SHAFT .. " from ShaftTop to ShaftBottom"
			)
		else
			local at = top.WorldPosition
			if
				math.abs(at.X - VAULT_WELL_CENTRE.X) > VAULT_WELL_HALF
				or math.abs(at.Z - VAULT_WELL_CENTRE.Z) > VAULT_WELL_HALF
			then
				table.insert(fails, "ShaftTop at " .. tostring(at) .. " is outside the well")
			end
		end
	end
	-- Nothing new in the well's column above VAULT_WELL_TOP: the kept Beam's big-roll flash shows through it.
	for _, part in newParts do
		local e = worldExtents(part.CFrame, part.Size)
		local p = part.Position
		if
			p.Y + e.Y / 2 > VAULT_WELL_TOP
			and math.abs(p.X - VAULT_WELL_CENTRE.X) < VAULT_WELL_HALF + e.X / 2
			and math.abs(p.Z - VAULT_WELL_CENTRE.Z) < VAULT_WELL_HALF + e.Z / 2
		then
			table.insert(fails, part:GetFullName() .. " stands in the well's column")
		end
	end
	return fails
end

local function hiddenMark(m: Instance): { [string]: any }
	local fails, parts = hiddenRead(m)
	local reported = reportedHidden()
	local base = baseline
	local want = if base and type(base.hidden) == "number" then base.hidden else parts
	if reported ~= want or parts ~= want then
		table.insert(
			fails,
			string.format(
				"HubDress hid %s parts; %d stand under the Hides, the Edit reading %d",
				tostring(reported),
				parts,
				want
			)
		)
	end
	-- The control: one part shown again fails on that part alone.
	local rows = LAYOUT_ROWS
	local first = if rows and rows.Hides and rows.Hides[1] then find(m, rows.Hides[1]) else nil
	local part = if first
		then first:FindFirstChild("Body") or first:FindFirstChildWhichIsA("BasePart", true)
		else nil
	local control: { string } = {}
	if part and part:IsA("BasePart") then
		local was = part.Transparency
		part.Transparency = 0
		control = hiddenRead(m)
		part.Transparency = was
		if #control ~= 1 or not string.find(control[1], part:GetFullName(), 1, true) then
			table.insert(
				fails,
				string.format(
					"Hidden control: %d fails, wants one on %s",
					#control,
					part:GetFullName()
				)
			)
		end
	else
		table.insert(fails, "Hidden control: no part to show")
	end
	return {
		fails = fails,
		parts = parts,
		reported = reported,
		want = want,
		wantFrom = if base and type(base.hidden) == "number" then "baseline" else "live",
		control = control,
	}
end

local function placedMark(m: Instance): { [string]: any }
	local fails = placedRead(m)
	-- The control: the Wood chest lifted, read, put back at once.
	local room = find(m, VAULT_ROOM)
	local wood = if room then named(room, VAULT_CHESTS[1].Name)[1] else nil
	local control: { string } = {}
	if wood and wood:IsA("Model") then
		local pivot = wood:GetPivot()
		wood:PivotTo(pivot + VAULT_CONTROL_LIFT)
		control = placedRead(m)
		wood:PivotTo(pivot)
		local own = false
		for _, text in control do
			own = own or string.find(text, VAULT_CHESTS[1].Name .. " stands", 1, true) ~= nil
		end
		if not own then
			table.insert(
				fails,
				"Placed control: lifted, the Wood chest still read as on its plinth"
			)
		end
	else
		table.insert(fails, "Placed control: no " .. VAULT_CHESTS[1].Name .. " to lift")
	end
	return { fails = fails, control = control }
end

-- Every Vault point anchor in the map, as HubWorldFx would take it (the first pattern a name matches).
local function pointAnchors(m: Instance): number
	local n = 0
	for _, d in m:GetDescendants() do
		if d:IsA("Attachment") or d:IsA("BasePart") then
			for _, anchor in POINT_ANCHORS do
				if string.find(d.Name, anchor.Pattern) then
					n += 1
					break
				end
			end
		end
	end
	return n
end

-- VaultMarks: the server's two marks passed, and the client's as far as their evidence has been carried here.
local function vaultTally(): number
	local n = 0
	local server = evidence.C123Server
	if server then
		for _, key in { "hidden", "placed" } do
			if server[key] and #server[key].fails == 0 then
				n += 1
			end
		end
	end
	local client = evidence.C123Client
	if client and type(client.passed) == "table" then
		for _, name in client.passed do
			if table.find(VAULT_CLIENT_MARKS, name) then
				n += 1
			end
		end
	end
	script.Parent:SetAttribute(VAULT_MARKS_ATTRIBUTE, n)
	return n
end

-- The saved contract against the live one, both ways, with MapPrint.RUNTIME excused and nothing else; every listed zone
-- dressed; every zone not listed part for part as saved, and no zone new. In the town the saved side is the baseline's
-- expected reading (MapPrint.Expected in Edit): the contract and the undressed zones as the Layout rows leave them, read
-- with tidy numbers on both sides, and every kept part of a Layout zone moved by some row.
local function contractFails(m: Instance, base: { [string]: any }): ({ string }, { [string]: any })
	local fails: { string } = {}
	local town = townOn(m)
	local expected: { [string]: any }? = if town then base.expected else nil
	if town and type(expected) ~= "table" then
		table.insert(
			fails,
			"the town stands, and the baseline has no expected reading (MapPrint.Expected)"
		)
		expected = { contract = {}, zones = {}, uncovered = {} }
	end
	local tidy = if town then true else nil
	local saved = if expected then expected.contract else base.contract
	local live, excused = MapPrint.Contract(m, MapPrint.RUNTIME, tidy)
	local lost, added = MapPrint.Diff(saved, live)
	for _, line in lost do
		table.insert(fails, "lost or changed: " .. line)
	end
	for _, line in added do
		table.insert(fails, "added: " .. line)
	end
	local listed: { string } = if town then TOWN_ZONES else DRESS.Zones
	local dressed = 0
	for _, name in listed do
		if HubDress.Dressed(name) then
			dressed += 1
		else
			table.insert(fails, "zone " .. name .. " is listed and not dressed")
		end
	end
	for _, path in if expected then expected.uncovered else {} do
		table.insert(fails, "kept in a Layout zone and moved by no row: " .. path)
	end
	if town then
		-- The two chests on their plinths, from the live map alone (architecture-town.md, Risk Areas): no Layout
		-- arithmetic, so a wrong Yaw or Offset shows here even when HubDress and MapPrint.Expected agree on it.
		for _, pairRow in TOWN_PLINTHS do
			local display, plinth = find(m, pairRow.Display), find(m, pairRow.Plinth)
			if
				not display
				or not display:IsA("Model")
				or not plinth
				or not plinth:IsA("BasePart")
			then
				table.insert(fails, "no " .. pairRow.Display .. " or " .. pairRow.Plinth)
			else
				local box, size = display:GetBoundingBox()
				local rise = (box.Position.Y - size.Y / 2) - (plinth.Position.Y + plinth.Size.Y / 2)
				local off = Vector3.new(
					box.Position.X - plinth.Position.X,
					0,
					box.Position.Z - plinth.Position.Z
				).Magnitude
				if math.abs(rise) > TOWN_PLINTH_RISE_SLACK or off > TOWN_PLINTH_CENTRE_SLACK then
					table.insert(
						fails,
						string.format(
							"%s stands %.2f over its plinth and %.2f off its centre",
							pairRow.Display,
							rise,
							off
						)
					)
				end
			end
		end
		-- The Hides: HubDress hid every part under them, as many as the Edit reading counted (architecture-vault.md), so
		-- a hide that missed a part fails here too; C123's Hidden mark reads how each one looks.
		local _, under = hiddenRead(m)
		local reported = reportedHidden()
		local want = if type(base.hidden) == "number" then base.hidden else under
		if reported ~= want or under ~= want then
			table.insert(
				fails,
				string.format(
					"the Hides hid %s parts; %d stand under them, the Edit reading %d",
					tostring(reported),
					under,
					want
				)
			)
		end
	end
	local zones = MapPrint.Zones(m, MapPrint.RUNTIME, tidy)
	local same: { string } = {}
	for name, savedZone in base.zones do
		local now = zones[name]
		local want = if expected then expected.zones[name] else savedZone
		if not now then
			table.insert(fails, "zone " .. name .. " is gone")
		elseif not table.find(listed, name) then
			if want and now.hash == want.hash and now.parts == want.parts then
				table.insert(same, name)
			else
				table.insert(
					fails,
					string.format(
						"undressed %s changed: %d -> %d parts",
						name,
						if want then want.parts else -1,
						now.parts
					)
				)
			end
		end
	end
	for name in zones do
		if not base.zones[name] then
			table.insert(fails, "zone " .. name .. " is new")
		end
	end
	table.sort(same)
	return fails,
		{
			items = #saved,
			live = #live,
			lost = #lost,
			added = #added,
			excused = excused,
			dressed = dressed,
			listed = #listed,
			undressedSame = same,
			town = town,
			hidden = if town then reportedHidden() else nil,
		}
end

handlers.wContract = function()
	local m, base = map(), baseline
	if not m or not base then
		evidence.C115Server =
			{ id = "C115Server", done = true, fails = { "no map or no baseline" } }
		return evidence.C115Server
	end
	local fails, facts = contractFails(m, base)
	local row: { [string]: any } =
		{ id = "C115Server", done = true, fails = fails, report = HubDress.Report() }
	for key, value in facts do
		row[key] = value
	end
	evidence.C115Server = row
	return row
end

-- C115's controls, each planted, read and taken away at once. Each must fail on exactly its own lines and nothing else,
-- which shows the excusal is by path, name and class and nothing wider.
handlers.wContractControls = function()
	local m, base = map(), baseline
	local row: { [string]: any } = { id = "C115Controls", done = true, fails = {}, results = {} }
	evidence.C115Controls = row
	if not m or not base then
		table.insert(row.fails, "no map or no baseline")
		return row
	end
	local cases = {
		{ name = "slotAttribute", path = PLANT_SLOT, attribute = PLANT_ATTRIBUTE, want = 2 },
		{
			name = "keptAttribute",
			path = PLANT_ITEM,
			attribute = MapPrint.RUNTIME.Attributes[1].Name,
			want = 2,
		},
		{ name = "statuePart", path = PLANT_BOARD, part = PLANT_PART, want = 1 },
	}
	for _, case in cases do
		local target = find(m, case.path)
		if not target then
			table.insert(row.fails, case.name .. ": no " .. case.path)
			continue
		end
		local planted: Part? = nil
		if case.attribute then
			target:SetAttribute(case.attribute, true)
		else
			local part = Instance.new("Part")
			part.Name = case.part
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Transparency = 1
			part.Size = Vector3.one
			part.CFrame = if target:IsA("PVInstance") then target:GetPivot() else CFrame.identity
			part.Parent = target
			planted = part
		end
		local fails = contractFails(m, base)
		if case.attribute then
			target:SetAttribute(case.attribute, nil)
		elseif planted then
			planted:Destroy()
		end
		local own, others = 0, {}
		local ownMark = case.path .. (if case.part then "." .. case.part else "") .. "|"
		for _, text in fails do
			if string.find(text, ownMark, 1, true) then
				own += 1
			else
				table.insert(others, text)
			end
		end
		table.insert(row.results, { name = case.name, own = own, others = #others })
		if own ~= case.want or #others > 0 then
			table.insert(
				row.fails,
				string.format(
					"%s: %d own lines failed (wants %d), %d others",
					case.name,
					own,
					case.want,
					#others
				) .. (if #others > 0 then ": " .. failList(others) else "")
			)
		end
	end
	return row
end

handlers.wServerLight = function()
	local fails: { string } = {}
	local now = lightRows()
	local compared = 0
	for inst, values in serverLight do
		local current = now[inst]
		if not current then
			table.insert(fails, inst.Name .. " is gone")
		else
			for key, value in values do
				compared += 1
				if current[key] ~= value then
					table.insert(fails, inst.Name .. "." .. key .. " changed")
				end
			end
		end
	end
	evidence.C116Server = { id = "C116Server", done = true, fails = fails, compared = compared }
	return evidence.C116Server
end

-- C119 in play: DressControls on the zones play leaves undressed, the refusals and the fixture. The saved place's zones,
-- every one, were run in Edit by the same module; their evidence comes with the baseline.
handlers.wControls = function()
	local m = map()
	if not m then
		evidence.C119Server = { id = "C119Server", done = true, fails = { "no map" } }
		return evidence.C119Server
	end
	local row = DressControls.Run(m, HubDress, function(name: string): boolean
		return not HubDress.Dressed(name)
	end)
	row.id = "C119Server"
	evidence.C119Server = row
	local base = baseline
	local edit = if base and type(base.controls) == "table"
		then base.controls
		else { done = false, fails = { "no Edit run in the baseline" } }
	edit.id = "C119Edit"
	evidence.C119Edit = edit
	return row
end

-- ─── C120: the mode statues, on stand-ins ─────────────────────────────────
-- Stand-ins for world-builder's statues: one part and the contract's two Attachments, around the player so every
-- prompt is in reach. Made and removed here, inside a play session; the saved map never holds one.

local standIns: { Model } = {}

local function testPlayer(): Player?
	return Players:GetPlayers()[1]
end

local function standIn(id: string, at: Vector3, face: Vector3, withLabel: boolean): Model
	local model = Instance.new("Model")
	model.Name = STATUES.ModelPrefix .. id
	model:SetAttribute(STANDIN_ATTRIBUTE, true)
	local body = Instance.new("Part")
	body.Name = "StandInBody"
	body.Size = STANDIN_SIZE
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.CanTouch = false
	body.Transparency = STANDIN_TRANSPARENCY
	body.CFrame = CFrame.lookAt(at, Vector3.new(face.X, at.Y, face.Z))
	local promptPoint = Instance.new("Attachment")
	promptPoint.Name = STATUES.PromptPoint
	promptPoint.Position = Vector3.new(0, PROMPT_UP, -STANDIN_SIZE.Z / 2 - PROMPT_OUT)
	promptPoint.Parent = body
	if withLabel then
		local labelPoint = Instance.new("Attachment")
		labelPoint.Name = STATUES.LabelPoint
		labelPoint.Position = Vector3.new(0, STANDIN_SIZE.Y / 2 + LABEL_ABOVE, 0)
		labelPoint.Parent = body
	end
	body.Parent = model
	model.PrimaryPart = body
	return model
end

-- set: "six" (one per mode id), "controls" (ModeStatue_Nope, and a second Spleef with no LabelPoint), "nope" (the Nope
-- stand-in taken away and put back), "remove" (every stand-in gone, and the player out of any queue).
handlers.wStandIns = function(args)
	local p = testPlayer()
	local character = if p then p.Character else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local m = map()
	if not p or not root or not root:IsA("BasePart") or not m then
		return { ok = false, error = "no player, character or map" }
	end
	if args.set == "remove" then
		for _, model in standIns do
			model:Destroy()
		end
		table.clear(standIns)
		QueueService.Leave(p)
		return { ok = true, removed = true, queue = QueueService.GetQueue(p) }
	end
	local zone = m:FindFirstChild(STANDIN_ZONE) or m
	local from = root.Position
	local placed: { string } = {}
	local function place(id: string, angle: number, radius: number, withLabel: boolean)
		local offset = Vector3.new(math.sin(angle), 0, math.cos(angle)) * radius
		local model = standIn(id, from + offset - Vector3.new(0, STANDIN_DROP, 0), from, withLabel)
		model.Parent = zone
		table.insert(standIns, model)
		table.insert(placed, model:GetFullName())
	end
	local ids: { string } = STATUES.ModeIds
	local step = 2 * math.pi / #ids
	if args.set == "six" then
		for index, id in ids do
			place(id, (index - 1) * step, STANDIN_RADIUS, true)
		end
	elseif args.set == "controls" then
		place(UNKNOWN_ID, step / 2, STANDIN_RADIUS + CONTROL_FURTHER, true)
		place(NO_LABEL_ID, step * 1.5, STANDIN_RADIUS + CONTROL_FURTHER, false)
	elseif args.set == "nope" then
		for index = #standIns, 1, -1 do
			local model = standIns[index]
			if model.Name == STATUES.ModelPrefix .. UNKNOWN_ID then
				model:Destroy()
				table.remove(standIns, index)
			end
		end
		task.wait(STANDIN_GONE_WAIT) -- the client sees it go before it comes back
		place(UNKNOWN_ID, step / 2, STANDIN_RADIUS + CONTROL_FURTHER, true)
	else
		return { ok = false, error = "set is six, controls, nope or remove" }
	end
	return { ok = true, placed = placed, count = #standIns }
end

-- Samples this player's queue on the server for a while, from now: the timeline C120 holds the presses against.
handlers.wQueueWatch = function(args)
	local p = testPlayer()
	if not p then
		return { ok = false, error = "no player" }
	end
	local seconds = tonumber(args.seconds) or QUEUE_WATCH_SECONDS
	local row = { id = "C120Queue", done = false, fails = {}, timeline = {} }
	evidence.C120Queue = row
	task.spawn(function()
		local started = os.clock()
		local last: string? = nil
		while os.clock() - started < seconds do
			local now = QueueService.GetQueue(p) or "none"
			if now ~= last then
				last = now
				table.insert(row.timeline, {
					t = math.floor((os.clock() - started) * 100) / 100,
					queue = now,
					inMatch = MatchService.GetMatch(p) ~= nil,
				})
			end
			task.wait(QUEUE_SAMPLE_SECONDS)
		end
		row.done = true
	end)
	return { ok = true, seconds = seconds }
end

-- What the server itself says of each mode: its name, its players line and its queue, built from its own state.
handlers.wStatueServer = function()
	local p = testPlayer()
	local modes: { [string]: { [string]: any } } = {}
	for _, id in STATUES.ModeIds :: { string } do
		local module = Modes:FindFirstChild(id)
		local mode = if module and module:IsA("ModuleScript") then require(module) :: any else nil
		local queued = 0
		for _, other in Players:GetPlayers() do
			if QueueService.GetQueue(other) == id then
				queued += 1
			end
		end
		modes[id] = {
			name = if mode then mode.DisplayName else nil,
			players = if mode
				then string.format(
					STATUES.Words.Players,
					BotService.MinPlayersFor(mode),
					mode.MaxPlayers,
					MatchService.CountPlaying(id)
				)
				else nil,
			queued = queued,
		}
	end
	-- The real statues in the map, apart from any stand-in.
	local real: { [string]: number } = {}
	local m = map()
	for _, d in if m then m:GetDescendants() else {} do
		if
			d:IsA("Model")
			and string.sub(d.Name, 1, #STATUES.ModelPrefix) == STATUES.ModelPrefix
			and d:GetAttribute(STANDIN_ATTRIBUTE) == nil
		then
			local id = string.sub(d.Name, #STATUES.ModelPrefix + 1)
			real[id] = (real[id] or 0) + 1
		end
	end
	evidence.C120Server = {
		id = "C120Server",
		done = true,
		fails = {},
		modes = modes,
		myQueue = if p then QueueService.GetQueue(p) else nil,
		real = real,
	}
	return evidence.C120Server
end

-- ─── C118: the map's parts ────────────────────────────────────────────────

-- Workspace.Map's parts once dressed, accounted for: the moved-in MapV2 parts the Edit baseline counted, the run-time
-- builds MapPrint.RUNTIME names, and the old map's kept parts. MapV2 must be empty after dressing.
handlers.wPartCount = function()
	local m = map()
	local fails: { string } = {}
	if not m then
		evidence.C118Server = { id = "C118Server", done = true, fails = { "no map" } }
		return evidence.C118Server
	end
	local total = 0
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			total += 1
		end
	end
	local fixed = 0
	for _, zone in MapPrint.Zones(m, MapPrint.RUNTIME) do
		fixed += zone.parts
	end
	local base = baseline
	local moved = 0
	for _, zone in if base and type(base.source) == "table" then base.source else {} do
		moved += zone.parts
	end
	local left = 0
	local source = sourceName()
	local aim = if townOn(m) then TOWN_PART_AIM else PART_AIM
	local root = ServerStorage:FindFirstChild(source)
	for _, zone in if root then root:GetChildren() else {} do
		left += #zone:GetChildren()
	end
	if moved == 0 then
		table.insert(fails, "no " .. source .. " parts in the baseline")
	end
	if left > 0 then
		table.insert(fails, left .. " things left in " .. source .. " after dressing")
	end
	if total > aim then
		table.insert(fails, total .. " parts, over the aim of " .. aim)
	end
	evidence.C118Server = {
		id = "C118Server",
		done = true,
		fails = fails,
		parts = total,
		movedIn = moved,
		runtime = total - fixed,
		keptOld = fixed - moved,
		aim = aim,
	}
	return evidence.C118Server
end

-- ─── C121: the hub bots' walks ────────────────────────────────────────────

local function zoneOfPart(part: Instance, m: Instance): string
	local at: Instance = part
	while at.Parent and at.Parent ~= m do
		at = at.Parent
	end
	return at.Name
end

-- The oracle, its own reading and not HubWalks': points through the walk's box (both edges and the middle; its bottom,
-- middle and top; every WALK_SAMPLE_STEP along) and the first CanCollide part one lies inside. A point inside a part is
-- inside the box, so a walk this finds blocked must be one HubWalks found blocked. The other way a thin or grazing
-- part can slip between the points, which is listed, not failed. The walk runs from `a` to `b` over a floor at `floor`.
-- The points sit WALK_SAMPLE_INSET inside the box: a solid that only touches it is not in it.
local function sampledBlocker(
	a: Vector3,
	b: Vector3,
	floor: number,
	solids: { BasePart }
): BasePart?
	local low = floor + WALKS.StepHeight + WALK_SAMPLE_INSET
	local high = floor + WALKS.Height - WALK_SAMPLE_INSET
	local half = WALKS.Width / 2 - WALK_SAMPLE_INSET
	local from = Vector3.new(a.X, 0, a.Z)
	local line = Vector3.new(b.X, 0, b.Z) - from
	local length = line.Magnitude
	if length <= 0 then
		return nil
	end
	local along = line / length
	local side = along:Cross(Vector3.yAxis)
	local minX, maxX = math.min(a.X, b.X) - half, math.max(a.X, b.X) + half
	local minZ, maxZ = math.min(a.Z, b.Z) - half, math.max(a.Z, b.Z) + half
	local near: { BasePart } = {}
	for _, part in solids do
		local reach = part.Size.Magnitude / 2
		local p = part.Position
		if
			p.X + reach >= minX
			and p.X - reach <= maxX
			and p.Z + reach >= minZ
			and p.Z - reach <= maxZ
			and p.Y + reach >= low
			and p.Y - reach <= high
		then
			table.insert(near, part)
		end
	end
	local steps = math.max(1, math.ceil(length / WALK_SAMPLE_STEP))
	for step = 0, steps do
		local centre = from + along * (length * step / steps)
		for _, lateral in { -half, 0, half } do
			for _, y in { low, (low + high) / 2, high } do
				local point = Vector3.new(centre.X, y, centre.Z) + side * lateral
				for _, part in near do
					local inside = part.CFrame:PointToObjectSpace(point)
					local size = part.Size / 2
					if
						math.abs(inside.X) <= size.X
						and math.abs(inside.Y) <= size.Y
						and math.abs(inside.Z) <= size.Z
					then
						return part
					end
				end
			end
		end
	end
	return nil
end

-- The floor under a walk between two waypoints, as HubWalks reads it.
local function pairFloor(a: BasePart, b: BasePart): number
	return math.min(a.Position.Y, b.Position.Y) - WALKS.FloorBelow
end

local function solidsOf(m: Instance): { BasePart }
	local solids: { BasePart } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then
			table.insert(solids, d)
		end
	end
	return solids
end

local function picksFrom(a: BasePart, rng: Random, picks: number): { [BasePart]: number }
	local seen: { [BasePart]: number } = {}
	for _ = 1, picks do
		local b = HubBrain._PickFrom(a, rng)
		if b then
			seen[b] = (seen[b] or 0) + 1
		end
	end
	return seen
end

-- How the open walks join the waypoints up: the size of each group a bot can stroll round.
local function groupsOf(
	points: { BasePart },
	open: { [BasePart]: { [BasePart]: boolean } }
): { number }
	local seen: { [BasePart]: boolean } = {}
	local sizes: { number } = {}
	for _, start in points do
		if not seen[start] then
			seen[start] = true
			local queue, size = { start }, 0
			while #queue > 0 do
				local at = table.remove(queue) :: BasePart
				size += 1
				for other in open[at] do
					if not seen[other] then
						seen[other] = true
						table.insert(queue, other)
					end
				end
			end
			table.insert(sizes, size)
		end
	end
	table.sort(sizes, function(x, y)
		return x > y
	end)
	return sizes
end

-- The pairs HubWalks tested on the dressed map against the oracle; Brains.Hub's own choices from every waypoint; and
-- two controls: a blocked walk forced open is chosen and, closed again, is not; a solid planted on an open walk (CanQuery
-- off, as the kit's boxes are, so no raycast would see it) blocks it after the rebuild its arrival causes, and taken
-- away opens it again.
local function hubWalksRun(args: any)
	local fails: { string } = {}
	local row: { [string]: any } = { id = "C121Server", done = false, fails = fails }
	evidence.C121Server = row
	local m = map()
	if not m then
		table.insert(fails, "no map")
		row.done = true
		return row
	end
	local picks = tonumber(args.picks) or WALK_PICKS
	local rng = Random.new(tonumber(args.seed) or WALK_SEED)
	local buildsBefore = HubWalks.Builds()
	local walkPairs: { WalkPair } = HubWalks.Pairs()
	local points: { BasePart } = HubWalks.Waypoints()
	local solids = solidsOf(m)
	local open: { [BasePart]: { [BasePart]: boolean } } = {}
	for _, w in points do
		open[w] = {}
	end
	local openCount = 0
	local blockedList: { string } = {}
	local byZone: { [string]: number } = {}
	local grazing: { string } = {}
	for index, pair in walkPairs do
		local label = pair.A.Name .. "-" .. pair.B.Name
		-- A pair shut with no blocker is one HubWalks never tested: in the town, further apart than HubWalks.MaxWalk.
		local untested = not pair.Open and pair.Blockers[1] == nil
		local sampled = if untested
			then nil
			else sampledBlocker(
				pair.A.Position,
				pair.B.Position,
				pairFloor(pair.A, pair.B),
				solids
			)
		if pair.Open then
			openCount += 1
			open[pair.A][pair.B] = true
			open[pair.B][pair.A] = true
			if sampled then
				table.insert(
					fails,
					label .. " found open, but " .. sampled:GetFullName() .. " stands on it"
				)
			end
		else
			local first = pair.Blockers[1]
			if first then
				local zone = zoneOfPart(first, m)
				byZone[zone] = (byZone[zone] or 0) + 1
				table.insert(blockedList, label .. " " .. zone .. "." .. first.Name)
				if not sampled then
					table.insert(grazing, label)
				end
			else
				byZone[TOO_FAR] = (byZone[TOO_FAR] or 0) + 1
			end
		end
		if index % 11 == 0 then
			task.wait()
		end
	end
	local isolated: { string } = {}
	for _, w in points do
		if next(open[w]) == nil then
			table.insert(isolated, w.Name)
		end
	end
	if #isolated > 0 then
		table.insert(fails, "no open walk from " .. table.concat(isolated, ","))
	end
	-- The town: 61 waypoints, and every walk section 3 intends is open.
	if townOn(m) then
		local byName: { [string]: BasePart } = {}
		for _, w in points do
			byName[w.Name] = w
		end
		local shut: { string } = {}
		local intended = 0
		for a, b in string.gmatch(TOWN_WALKS, "(%d+)%-(%d+)") do
			intended += 1
			local wa, wb = byName[TOWN_WAYPOINT_PREFIX .. a], byName[TOWN_WAYPOINT_PREFIX .. b]
			if not wa or not wb or not open[wa][wb] then
				table.insert(shut, a .. "-" .. b)
			end
		end
		row.intended = { walks = intended, shut = shut }
		if #points ~= TOWN_WAYPOINTS then
			table.insert(
				fails,
				string.format("%d waypoints, the town has %d", #points, TOWN_WAYPOINTS)
			)
		end
		if #shut > 0 then
			table.insert(fails, #shut .. " intended walks shut: " .. failList(shut))
		end
	end
	-- The chains a bot really walks: it comes to A along an open walk from P and stops up to ArriveDistance short, so
	-- its next walk starts there (S, tried at each of WALK_STOP_SHARES of the distance). Every waypoint Options(A, S)
	-- offers must be clear from S by the oracle; where it offers none, NearestClear(S, A) must still find one. How many
	-- chains the pair test alone would offer and the oracle finds clipping from S is counted: that is what this guards.
	local chains = { stops = 0, offered = 0, dropped = 0, pairOnlyClips = 0, emptyOptions = 0 }
	for _, p in points do
		for a in open[p] do
			task.wait() -- the town's chains are long: Studio's script timeout cuts a pass that never yields
			local back = Vector3.new(p.Position.X - a.Position.X, 0, p.Position.Z - a.Position.Z)
			local toward = if back.Magnitude > 0 then back.Unit else Vector3.zero
			for _, share in WALK_STOP_SHARES do
				chains.stops += 1
				local stop = a.Position + toward * (ARRIVE_DISTANCE * share)
				local offered: { [BasePart]: boolean } = {}
				for _, b in HubWalks.Options(a, stop) do
					offered[b] = true
					chains.offered += 1
					local hit =
						sampledBlocker(stop, b.Position, b.Position.Y - WALKS.FloorBelow, solids)
					if hit then
						table.insert(
							fails,
							string.format(
								"%s>%s>%s from its stop clips %s",
								p.Name,
								a.Name,
								b.Name,
								hit:GetFullName()
							)
						)
					end
				end
				for b in open[a] do
					if not offered[b] then
						chains.dropped += 1
					end
					if
						sampledBlocker(stop, b.Position, b.Position.Y - WALKS.FloorBelow, solids)
					then
						chains.pairOnlyClips += 1
					end
				end
				if next(offered) == nil then
					chains.emptyOptions += 1
					if HubWalks.NearestClear(stop, a) == nil then
						table.insert(
							fails,
							string.format("%s>%s: no walk at all from its stop", p.Name, a.Name)
						)
					end
				end
			end
		end
		task.wait()
	end
	if chains.pairOnlyClips == 0 then
		table.insert(
			fails,
			"no chain the pair test alone offers clips from its stop: the chain mark proves nothing"
		)
	end
	row.chains = chains
	-- Brains.Hub's choices: never a blocked walk, and every open one sometimes.
	local missed: { string } = {}
	for _, a in points do
		task.wait()
		local seen = picksFrom(a, rng, picks)
		for b, n in seen do
			if not open[a][b] then
				table.insert(
					fails,
					string.format("%s chose %s, a blocked walk, %d times", a.Name, b.Name, n)
				)
			end
		end
		for b in open[a] do
			if not seen[b] then
				table.insert(missed, a.Name .. "-" .. b.Name)
			end
		end
	end
	if #missed > 0 then
		table.insert(fails, "open walks never chosen in " .. picks .. ": " .. failList(missed))
	end
	-- Control: one blocked walk forced open is chosen; closed again, it is not.
	local forced: { [string]: any } = {}
	local shut: WalkPair? = nil
	for _, pair in walkPairs do
		if not pair.Open then
			shut = pair
			break
		end
	end
	if shut then
		HubWalks._ForceOpen(shut.A, shut.B, true)
		local chosenOpen = picksFrom(shut.A, rng, picks)[shut.B] or 0
		HubWalks._ForceOpen(shut.A, shut.B, false)
		local chosenShut = picksFrom(shut.A, rng, picks)[shut.B] or 0
		forced = {
			pair = shut.A.Name .. "-" .. shut.B.Name,
			chosenOpen = chosenOpen,
			chosenShut = chosenShut,
		}
		if chosenOpen == 0 then
			table.insert(
				fails,
				"forced open, " .. forced.pair .. " was never chosen: the control proves nothing"
			)
		end
		if chosenShut > 0 then
			table.insert(fails, "closed again, " .. forced.pair .. " was still chosen")
		end
	else
		table.insert(fails, "no blocked walk to force open: the control cannot run")
	end
	-- Control: a solid planted on an open walk.
	local planted: { [string]: any } = {}
	local clear: WalkPair? = nil
	for _, pair in walkPairs do
		if pair.Open then
			clear = pair
			break
		end
	end
	if clear then
		local a, b = clear.A, clear.B
		local floor = math.min(a.Position.Y, b.Position.Y) - WALKS.FloorBelow
		local middle = (a.Position + b.Position) / 2
		local part = Instance.new("Part")
		part.Name = WALK_PLANT_NAME
		part.Anchored = true
		part.CanCollide = true
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = WALK_PLANT_SIZE
		part.Position =
			Vector3.new(middle.X, floor + WALKS.StepHeight + WALK_PLANT_SIZE.Y / 2, middle.Z)
		local builds = HubWalks.Builds()
		part.Parent = a.Parent or m
		task.wait() -- a deferred DescendantAdded reaches HubWalks here
		local shutNow = not HubWalks.Open(a, b)
		local chosenWhile = picksFrom(a, rng, picks)[b] or 0
		part:Destroy()
		task.wait()
		local openAgain = HubWalks.Open(a, b)
		local chosenAfter = picksFrom(a, rng, picks)[b] or 0
		planted = {
			pair = a.Name .. "-" .. b.Name,
			shut = shutNow,
			chosenWhile = chosenWhile,
			openAgain = openAgain,
			chosenAfter = chosenAfter,
			rebuilds = HubWalks.Builds() - builds,
		}
		if not shutNow or chosenWhile > 0 then
			table.insert(fails, "the planted solid did not shut " .. planted.pair)
		end
		if not openAgain or chosenAfter == 0 then
			table.insert(fails, "taken away, " .. planted.pair .. " did not open again")
		end
	else
		table.insert(fails, "no open walk to plant a solid on: the control cannot run")
	end
	table.sort(blockedList)
	row.done = true
	row.pairs = #walkPairs
	row.open = openCount
	row.blocked = #walkPairs - openCount
	row.byZone = byZone
	row.blockedList = blockedList
	row.grazing = grazing
	row.isolated = isolated
	row.groups = groupsOf(points, open)
	row.solids = #solids
	row.picks = picks
	row.forced = forced
	row.planted = planted
	row.builds = HubWalks.Builds() - buildsBefore
	return row
end

-- C121-OVERLAP-GUARD (scratchpad r4wb/contract.md section 9.4): one C121 run at a time; a refusal writes no evidence.
handlers.wHubWalks = function(args)
	if c121Running.bots or c121Running.walks then
		return {
			ok = false,
			refused = true,
			error = "wHubBots or wHubWalks is running: one at a time (run-sheet.md:30)",
		}
	end
	c121Running.walks = true
	local ok, row = pcall(hubWalksRun, args)
	c121Running.walks = false
	if not ok then
		error(row, 0)
	end
	return row
end

-- C121's live run: real hub bots on the dressed map for a while, then released. Every walk Brains.Hub started (its
-- _Stats log) is held against the oracle from where the bot stood. A turn on a walk the oracle finds clear was stuck on
-- a clear line (a player, another bot, a keeper, or a starved server frame) and is listed; one on a walk it finds
-- blocked fails.
-- The town's rooms, by their InteriorVolume parts.
local function roomVolumes(m: Instance): { BasePart }
	local volumes: { BasePart } = {}
	for _, zone in TOWN_ROOM_ZONES do
		local folder = m:FindFirstChild(zone)
		local building = if folder then folder:FindFirstChild(TOWN_ROOM_BUILDING) else nil
		local volume = if building then building:FindFirstChild(TOWN_ROOM_VOLUME) else nil
		if volume and volume:IsA("BasePart") then
			table.insert(volumes, volume)
		end
	end
	return volumes
end

local function inAny(volumes: { BasePart }, point: Vector3): boolean
	for _, volume in volumes do
		local at = volume.CFrame:PointToObjectSpace(point)
		local half = volume.Size / 2
		if math.abs(at.X) <= half.X and math.abs(at.Y) <= half.Y and math.abs(at.Z) <= half.Z then
			return true
		end
	end
	return false
end

-- Each hub bot in turn stands on the waypoint of that name, as though it had spawned there; its brain then chooses from
-- where it stands (a bot pushed off its walk chooses again).
local function placeBots(m: Instance, names: { any }): { string }
	local holder = m:FindFirstChild(TOWN_WAYPOINT_HOLDER)
	local placed: { string } = {}
	for index, bot in BotService.HubBots() do
		local name = names[index]
		local point = if holder and type(name) == "string" then holder:FindFirstChild(name) else nil
		local character = (bot :: any).Character
		if point and point:IsA("BasePart") and character and character:IsA("Model") then
			character:PivotTo(CFrame.new(point.Position + Vector3.new(0, TOWN_BOT_LIFT, 0)))
			character:SetAttribute("HubSpawnPos", point.Position)
			table.insert(placed, name)
		end
	end
	return placed
end

handlers.wHubBots = function(args)
	local m = map()
	local town = m ~= nil and townOn(m)
	local seconds = tonumber(args.seconds) or (if town then TOWN_LIVE_SECONDS else LIVE_SECONDS)
	local count = math.clamp(math.floor(tonumber(args.count) or LIVE_BOTS), 1, LIVE_BOTS_MAX)
	-- C121-OVERLAP-GUARD (scratchpad r4wb/contract.md section 9.4): refused before C121Bots is written.
	if c121Running.walks or c121Running.bots then
		return {
			ok = false,
			refused = true,
			error = "wHubWalks or wHubBots is running: one at a time (run-sheet.md:30)",
		}
	end
	local row: { [string]: any } = { id = "C121Bots", done = false, fails = {}, seconds = seconds }
	evidence.C121Bots = row
	if not m then
		table.insert(row.fails, "no map")
		row.done = true
		return row
	end
	c121Running.bots = true
	-- C121-OVERLAP-GUARD: the setup runs guarded too (SetHubBotsOverride runs UpdateHubBots, which can throw), so an
	-- error never leaves the one-at-a-time flag set.
	local setOk, setErr = pcall(function()
		HubBrain._Stats(true)
		BotService.SetHubBotsOverride(count)
		if town then
			-- Stood inside a room, a bot's only open walk is out through its door: the crossing is not left to chance,
			-- so a bot that could not be stood there fails the run.
			local placed = placeBots(m, if type(args.at) == "table" then args.at else TOWN_LIVE_AT)
			row.placed = placed
			if #placed < count then
				table.insert(
					row.fails,
					string.format("%d of %d bots stood on their start waypoints", #placed, count)
				)
			end
		end
	end)
	if not setOk then
		pcall(BotService.SetHubBotsOverride, nil)
		table.insert(row.fails, "live run error: " .. tostring(setErr))
		row.done = true
		c121Running.bots = false
		return row
	end
	-- The live body runs inside pcall (C121-OVERLAP-GUARD): an error still releases the bots and the one-at-a-time flag.
	local function liveRun()
		local started = os.clock()
		local last: { [any]: Vector3 } = {}
		local walked, most = 0, 0
		local volumes = if town then roomVolumes(m) else {}
		-- Per bot: in a room at the last sample, its door crossings either way, and how many of them were walks in.
		local trips: { [any]: { inside: boolean, crossed: number, entered: number } } = {}
		-- C121-OVERLAP-GUARD: physics under LIVE_MIN_PHYSICS_FPS since lowSince, and the lowest reading of that stretch.
		local lowSince: number? = nil
		local lowest = math.huge
		while os.clock() - started < seconds do
			local bots = BotService.HubBots()
			most = math.max(most, #bots)
			local done = 0
			for _, bot in bots do
				local character = (bot :: any).Character
				local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
				if root and root:IsA("BasePart") then
					local before = last[bot]
					if before then
						walked += Vector3.new(
							root.Position.X - before.X,
							0,
							root.Position.Z - before.Z
						).Magnitude
					end
					last[bot] = root.Position
					if town then
						local inRoom = inAny(volumes, root.Position)
						local trip = trips[bot]
						if not trip then
							trip = { inside = inRoom, crossed = 0, entered = 0 }
							trips[bot] = trip
						elseif inRoom ~= trip.inside then
							trip.inside = inRoom
							trip.crossed += 1
							if inRoom then
								trip.entered += 1
							end
						end
						if trip.crossed > 0 then
							done += 1
						end
					end
				end
			end
			-- C121-OVERLAP-GUARD (scratchpad r4wb/contract.md section 9.4): a starved server reads clear walks as stuck.
			local physics = workspace:GetRealPhysicsFPS()
			if physics < LIVE_MIN_PHYSICS_FPS then
				lowSince = lowSince or os.clock()
				lowest = math.min(lowest, physics)
				if os.clock() - (lowSince :: number) > LIVE_LOW_PHYSICS_SECONDS then
					row.starved = lowest
					table.insert(
						row.fails,
						string.format(
							"physics under %d FPS for over %d s (lowest %.1f): the walks' clocks read clear walks as stuck, so this run is void",
							LIVE_MIN_PHYSICS_FPS,
							LIVE_LOW_PHYSICS_SECONDS,
							lowest
						)
					)
					break
				end
			else
				lowSince = nil
			end
			-- Every bot has crossed a door, and the run has gone on long enough for 0 stuck to mean something.
			if town and done >= count and os.clock() - started >= TOWN_LIVE_MIN_SECONDS then
				break
			end
			task.wait(LIVE_SAMPLE_SECONDS)
		end
		if town then
			local crossed, entered = 0, 0
			for _, trip in trips do
				if trip.crossed > 0 then
					crossed += 1
				end
				entered += trip.entered
			end
			row.doorCrossers = crossed
			row.roomEntries = entered -- reported, not required (the Game Master's C121 rule, 2026-11-06)
			row.ranSeconds = math.floor(os.clock() - started)
			if crossed < count then
				table.insert(
					row.fails,
					string.format("%d of %d bots crossed a door", crossed, count)
				)
			end
		end
		local counts, log = HubBrain._Stats(false)
		BotService.SetHubBotsOverride(nil)
		local solids = solidsOf(m)
		local notMap: { string } = {}
		for _, entry in log do
			local to = entry.To
			if to and typeof(entry.From) == "Vector3" then
				local hit = sampledBlocker(
					entry.From,
					to.Position,
					to.Position.Y - WALKS.FloorBelow,
					solids
				)
				if entry.Kind == "walk" and hit then
					table.insert(
						row.fails,
						"a walk to "
							.. to.Name
							.. " from "
							.. tostring(entry.From)
							.. " clips "
							.. hit:GetFullName()
					)
				elseif entry.Kind == "stuck" then
					if hit then
						table.insert(
							row.fails,
							"stuck on the map: toward " .. to.Name .. " at " .. hit:GetFullName()
						)
					else
						table.insert(notMap, to.Name)
					end
				end
			end
		end
		if (counts.walk or 0) == 0 then
			table.insert(row.fails, "no walk started")
		end
		if town and (counts.stuck or 0) > 0 then
			table.insert(row.fails, counts.stuck .. " stuck in the town, which wants none")
		end
		if most < count then
			table.insert(row.fails, string.format("only %d of %d hub bots came", most, count))
		end
		row.counts = counts
		row.logged = #log
		row.bots = most
		row.walked = math.floor(walked)
		row.stuckNotMap = notMap
		row.left = #BotService.HubBots()
		row.done = true
	end
	task.spawn(function()
		local okRun, err = pcall(liveRun)
		if not okRun then
			pcall(BotService.SetHubBotsOverride, nil)
			table.insert(row.fails, "live run error: " .. tostring(err))
			row.done = true
		end
		c121Running.bots = false
	end)
	return { ok = true, seconds = seconds, bots = count }
end

handlers.wHubBotsResult = function()
	return evidence.C121Bots or { ok = false, error = "wHubBots has not run" }
end

local function clientFails(id: string): (boolean, string)
	local row = evidence[id]
	if not row then
		return false, "no " .. id
	end
	if row.done ~= true then
		return false, id .. " did not finish"
	end
	if #row.fails > 0 then
		return false, id .. ": " .. failList(row.fails)
	end
	return true, id .. " clean"
end

local function evidenceCheck(ids: { string }): () -> Check
	return function(): Check
		local notes: { string } = {}
		local pass = true
		for _, id in ids do
			local ok, note = clientFails(id)
			pass = pass and ok
			table.insert(notes, note)
		end
		return { pass = pass, evidence = table.concat(notes, " | ") }
	end
end

local CHECKS: { [string]: () -> Check } = {}
-- The contract both ways and its controls, with what every RUNTIME row excused this session.
CHECKS.C115 = function(): Check
	local ok, note = clientFails("C115Server")
	local okControls, noteControls = clientFails("C115Controls")
	local notes = { note, noteControls }
	local server, controls = evidence.C115Server, evidence.C115Controls
	if server and server.items then
		table.insert(
			notes,
			string.format(
				"%d saved items, %d live; %d of %d listed zones dressed; undressed as saved: %s",
				server.items,
				server.live,
				server.dressed,
				server.listed,
				table.concat(server.undressedSame, ",")
			)
		)
		local used: { string } = {}
		for key, n in server.excused do
			table.insert(used, key .. " x" .. n)
		end
		table.sort(used)
		table.insert(
			notes,
			"excused: " .. (if #used > 0 then table.concat(used, ", ") else "nothing")
		)
		if server.hidden ~= nil then
			table.insert(notes, "the Hides hid " .. tostring(server.hidden) .. " parts")
		end
	end
	if controls and controls.results then
		local shown: { string } = {}
		for _, result in controls.results do
			table.insert(
				shown,
				result.name .. " " .. result.own .. " own, " .. result.others .. " others"
			)
		end
		table.insert(notes, "controls: " .. table.concat(shown, "; "))
	end
	return { pass = ok and okControls, evidence = table.concat(notes, " | ") }
end
CHECKS.C116 = evidenceCheck({ "C116Server", "C116Client" })
-- C117Sources (what HubWorldFx found, the fog pick) needs no frame; C117Client (what the camera switches on) does. In the
-- town the server's own count of the Vault's point anchors is the Sources mark's Point expectation (wPoints).
CHECKS.C117 = function(): Check
	local result = evidenceCheck({ "C117Sources", "C117Client" })()
	local m = map()
	if m and townOn(m) then
		result.evidence ..= " | the map has " .. pointAnchors(m) .. " Vault point anchors"
	end
	return result
end
-- C118Server (the parts) needs no frame; C118Client (frame time) does.
CHECKS.C118 = evidenceCheck({ "C118Server", "C118Client" })
CHECKS.C119 = function(): Check
	local okPlay, notePlay = clientFails("C119Server")
	local okEdit, noteEdit = clientFails("C119Edit")
	local notes = { notePlay, noteEdit }
	local pass = okPlay and okEdit
	local edit, base = evidence.C119Edit, baseline
	if okEdit and edit and base then
		-- Every zone of the saved place was tried in Edit.
		local want = 0
		for _ in base.zones do
			want += 1
		end
		local ran = if type(edit.zones) == "table" then #edit.zones else 0
		table.insert(
			notes,
			string.format("the Edit run tried %d of the saved place's %d zones", ran, want)
		)
		if ran ~= want then
			pass = false
		end
		-- A rule whose drop loses nothing anywhere proves nothing by its control; say which those are.
		local quiet: { string } = {}
		for _, rule in HubDress.RULES do
			if (edit.losses[rule] or 0) == 0 and (edit.parts[rule] or 0) == 0 then
				table.insert(quiet, rule)
			end
		end
		table.insert(
			notes,
			"rules whose drop lost nothing in the saved place: "
				.. (if #quiet > 0 then table.concat(quiet, ",") else "none")
		)
	end
	-- The Hides fixtures, as each run read them.
	for _, row in { evidence.C119Server, edit } do
		local hides = if row then row.hides else nil
		if type(hides) == "table" and type(hides.cases) == "table" then
			local cases: { string } = {}
			for name, reason in hides.cases do
				table.insert(cases, name .. ": " .. tostring(reason))
			end
			table.sort(cases)
			table.insert(
				notes,
				string.format(
					"%s hides: %s; the real rows' copies hid %s parts",
					tostring(row.id),
					table.concat(cases, "; "),
					tostring(hides.realParts)
				)
			)
		end
	end
	return { pass = pass, evidence = table.concat(notes, " | ") }
end

-- The client's marks, the server's own reading of every mode against the labels it saw, and the presses' path through
-- QueueService: joined, moved to another mode's queue, left, and never into a match.
CHECKS.C120 = function(): Check
	local notes: { string } = {}
	local pass = true
	for _, id in { "C120Client", "C120Labels", "C120Server", "C120Queue" } do
		local ok, note = clientFails(id)
		pass = pass and ok
		table.insert(notes, note)
	end
	local fails: { string } = {}
	local labels, server, queue = evidence.C120Labels, evidence.C120Server, evidence.C120Queue
	if labels and server then
		if labels.myQueue ~= server.myQueue then
			table.insert(
				fails,
				"the labels' queue "
					.. tostring(labels.myQueue)
					.. ", the server's "
					.. tostring(server.myQueue)
			)
		end
		for id, row in server.modes do
			local shown = labels.lines[id]
			if not shown then
				table.insert(fails, id .. ": no label read")
			else
				if shown.title ~= string.upper(tostring(row.name)) then
					table.insert(
						fails,
						id .. ": title " .. shown.title .. ", the server's " .. tostring(row.name)
					)
				end
				if shown.players ~= row.players then
					table.insert(
						fails,
						id .. ": " .. shown.players .. ", the server's " .. tostring(row.players)
					)
				end
				local empty = STATUES.Words.Empty
				if
					row.queued == 0
					and labels.myQueue ~= id
					and string.sub(shown.status, 1, #empty) ~= empty
				then
					table.insert(fails, id .. ": " .. shown.status .. " with nobody queued")
				end
			end
		end
	end
	-- The real statues world-builder placed: one per mode, as many as the Edit baseline counted in MapV2.
	local base = baseline
	if server and base and type(base.statues) == "table" then
		for _, id in STATUES.ModeIds :: { string } do
			local want = base.statues[id] or 0
			local have = server.real[id] or 0
			if have ~= want or want ~= 1 then
				table.insert(
					fails,
					string.format(
						"%d real ModeStatue_%s in the map, %d in %s, wants 1",
						have,
						id,
						want,
						sourceName()
					)
				)
			end
		end
	end
	if queue then
		local path: { string } = {}
		for _, entry in queue.timeline do
			if path[#path] ~= entry.queue then
				table.insert(path, entry.queue)
			end
			if entry.inMatch then
				table.insert(fails, "a match started at " .. entry.t .. " s")
			end
		end
		local seen, want = table.concat(path, ">"), table.concat(QUEUE_PATH, ">")
		table.insert(notes, "queue " .. seen)
		if seen ~= want then
			table.insert(fails, "the queue went " .. seen .. ", wants " .. want)
		end
	end
	if #fails > 0 then
		pass = false
		table.insert(notes, failList(fails))
	end
	return { pass = pass, evidence = table.concat(notes, " | ") }
end

-- The bots' walks on the dressed map, and the two controls that show the guard is what keeps blocked walks out.
CHECKS.C121 = function(): Check
	local ok, note = clientFails("C121Server")
	local row = evidence.C121Server
	local notes = { note }
	if row and row.done and row.pairs then
		local zones: { string } = {}
		for zone, n in row.byZone do
			table.insert(zones, zone .. " " .. n)
		end
		table.sort(zones)
		local groups: { string } = {}
		for _, size in row.groups do
			table.insert(groups, tostring(size))
		end
		table.insert(
			notes,
			string.format(
				"%d walks, %d open, %d blocked (%s), %d grazing; isolated %d; groups %s",
				row.pairs,
				row.open,
				row.blocked,
				table.concat(zones, ", "),
				#row.grazing,
				#row.isolated,
				table.concat(groups, "+")
			)
		)
		if row.forced.pair then
			table.insert(
				notes,
				string.format(
					"forced %s: chosen %d, shut again %d",
					row.forced.pair,
					row.forced.chosenOpen,
					row.forced.chosenShut
				)
			)
		end
		if row.planted.pair then
			table.insert(
				notes,
				string.format(
					"planted on %s: shut %s, chosen %d; taken away: open %s, chosen %d",
					row.planted.pair,
					tostring(row.planted.shut),
					row.planted.chosenWhile,
					tostring(row.planted.openAgain),
					row.planted.chosenAfter
				)
			)
		end
		local chains = row.chains
		if chains then
			table.insert(
				notes,
				string.format(
					"chains from %d stops: %d offered; %d dropped; %d the pair test alone would offer clip; %d stops offered none",
					chains.stops,
					chains.offered,
					chains.dropped,
					chains.pairOnlyClips,
					chains.emptyOptions
				)
			)
		end
	end
	-- The live run, with real hub bots.
	local okBots, noteBots = clientFails("C121Bots")
	table.insert(notes, noteBots)
	local bots = evidence.C121Bots
	if bots and bots.done and bots.counts then
		table.insert(
			notes,
			string.format(
				"%d bots for %d s: %d walks started; %d studs walked; stuck %d (%d on a clear line); resyncs %d; nowhere %d; %d left",
				bots.bots,
				bots.seconds,
				bots.counts.walk,
				bots.walked,
				bots.counts.stuck,
				#bots.stuckNotMap,
				bots.counts.resync,
				bots.counts.nowhere,
				bots.left
			)
		)
	end
	return { pass = ok and okBots, evidence = table.concat(notes, " | ") }
end

-- The town walk: the server's ten visits (TownVisits) and the client's rooms and panels; only with the town laid out.
CHECKS.C122 = function(): Check
	local m = map()
	local result = evidenceCheck({ "C122Server", "C122Client" })()
	local server = evidence.C122Server
	local notes = { result.evidence }
	if server and server.visits then
		local reached: { string } = {}
		for key, at in server.visits do
			table.insert(reached, key .. "@" .. tostring(at))
		end
		table.sort(reached)
		table.insert(
			notes,
			string.format(
				"TownVisits %s; presses %d; %s",
				tostring(server.count),
				server.presses,
				table.concat(reached, ",")
			)
		)
	end
	local town = m ~= nil and townOn(m)
	if not town then
		table.insert(notes, "the town is not laid out")
	end
	return { pass = result.pass and town, evidence = table.concat(notes, " | ") }
end

-- ─── C122: the town walk ─────────────────────────────────────────────────

local townWalk: { connections: { RBXScriptConnection }, row: { [string]: any }, player: Player }? =
	nil

local function stationKey(anchor: Instance): string
	local station = tostring(anchor:GetAttribute("Station"))
	if station == "Classes" then
		return if anchor.Name == TOWN_CLASSES_ENTRANCE then "ClassesEntrance" else "ClassesBay"
	end
	return station
end

local function stopWalk()
	local walkNow = townWalk
	if not walkNow then
		return
	end
	townWalk = nil
	walkNow.row.running = false
	for _, connection in walkNow.connections do
		connection:Disconnect()
	end
	walkNow.player:SetAttribute(TOWN_PROBE_ATTRIBUTE, nil)
end

-- Every station prompt, the Training gate's and the Hall of Fame, each counted once when this player reaches it: a press
-- from within the prompt's range (and TOWN_VISIT_SLACK), or the root within TOWN_HALL_RADIUS of the board's plate.
handlers.t122Begin = function()
	local m, p = map(), testPlayer()
	if not m or not p then
		return { ok = false, error = "no map or no player" }
	end
	stopWalk()
	local row: { [string]: any } =
		{ id = "C122Server", done = false, fails = {}, visits = {}, presses = 0, running = true }
	evidence.C122Server = row
	local started = os.clock()
	local connections: { RBXScriptConnection } = {}
	townWalk = { connections = connections, row = row, player = p }
	script.Parent:SetAttribute(TOWN_VISITS_ATTRIBUTE, 0)
	local function visit(key: string)
		if row.visits[key] == nil then
			row.visits[key] = math.floor((os.clock() - started) * 10) / 10
			local n = 0
			for _ in row.visits do
				n += 1
			end
			script.Parent:SetAttribute(TOWN_VISITS_ATTRIBUTE, n)
		end
	end
	local function rootOf(): BasePart?
		local character = p.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		return if root and root:IsA("BasePart") then root else nil
	end
	local function listen(prompt: ProximityPrompt, key: string)
		table.insert(
			connections,
			prompt.Triggered:Connect(function(who: Player)
				local anchor, root = prompt.Parent, rootOf()
				if who ~= p or not root or not anchor or not anchor:IsA("BasePart") then
					return
				end
				row.presses += 1
				if
					(root.Position - anchor.Position).Magnitude
					<= prompt.MaxActivationDistance + TOWN_VISIT_SLACK
				then
					visit(key)
				end
			end)
		)
	end
	local stations = 0
	for _, anchor in CollectionService:GetTagged(TOWN_STATION_TAG) do
		local prompt = if anchor:IsDescendantOf(m)
			then anchor:FindFirstChild(TOWN_STATION_PROMPT)
			else nil
		if prompt and prompt:IsA("ProximityPrompt") then
			stations += 1
			listen(prompt, stationKey(anchor))
		end
	end
	local gateRow = Config.Training.Gate
	local yard = m:FindFirstChild(gateRow.Parent)
	local gate = if yard then yard:FindFirstChild(gateRow.Name) else nil
	local gatePrompt = if gate then gate:FindFirstChild(gateRow.PromptName, true) else nil
	if gatePrompt and gatePrompt:IsA("ProximityPrompt") then
		listen(gatePrompt, "TrainingGate")
	else
		table.insert(row.fails, "no " .. gateRow.PromptName)
	end
	local plate = find(m, TOWN_HALL_PLATE)
	if not plate or not plate:IsA("BasePart") then
		table.insert(row.fails, "no " .. TOWN_HALL_PLATE)
	else
		task.spawn(function()
			while row.running do
				local root = rootOf()
				if root and (root.Position - plate.Position).Magnitude <= TOWN_HALL_RADIUS then
					visit("HallOfFame")
				end
				task.wait(TOWN_HALL_SAMPLE_SECONDS)
			end
		end)
	end
	p:SetAttribute(TOWN_PROBE_ATTRIBUTE, true)
	return { ok = true, stations = stations, gate = gatePrompt ~= nil, town = townOn(m) }
end

handlers.t122End = function()
	local walkNow = townWalk
	local row = if walkNow then walkNow.row else evidence.C122Server
	if not row then
		return { ok = false, error = "t122Begin has not run" }
	end
	stopWalk()
	local missing: { string } = {}
	for _, key in TOWN_VISIT_KEYS do
		if row.visits[key] == nil then
			table.insert(missing, key)
		end
	end
	if #missing > 0 then
		table.insert(row.fails, "never reached: " .. table.concat(missing, ","))
	end
	row.count = script.Parent:GetAttribute(TOWN_VISITS_ATTRIBUTE)
	row.done = true
	return row
end

-- ─── C123: the Vault ──────────────────────────────────────────────────────

local vaultSent = 0
-- The test player's PaidRandomAllowed before t123Policy first set it: { value }, so a nil is kept too.
local vaultPolicyWas: { value: any }? = nil

-- A command to WorldProbe on the test player's client, with no remote: "<command>:<n>", so a repeat is a change.
local function vaultSend(command: string): boolean
	local p = testPlayer()
	if not p then
		return false
	end
	vaultSent += 1
	p:SetAttribute(VAULT_PROBE_ATTRIBUTE, command .. ":" .. vaultSent)
	return true
end

local function vaultPolicyRestore()
	local was, p = vaultPolicyWas, testPlayer()
	if was and p then
		p:SetAttribute(VAULT_POLICY_ATTRIBUTE, was.value)
	end
	vaultPolicyWas = nil
end

handlers.t123Begin = function()
	local m = map()
	if not m or not townOn(m) then
		return { ok = false, error = "the town is not laid out" }
	end
	evidence.C123Server = nil
	evidence.C123Client = nil
	script.Parent:SetAttribute(VAULT_MARKS_ATTRIBUTE, 0)
	local hidden, placed = hiddenMark(m), placedMark(m)
	local fails: { string } = {}
	for _, reading in { hidden, placed } do
		for _, text in reading.fails do
			table.insert(fails, text)
		end
	end
	evidence.C123Server =
		{ id = "C123Server", done = true, fails = fails, hidden = hidden, placed = placed }
	local sent = vaultSend("Start")
	return {
		ok = true,
		marks = vaultTally(),
		hidden = hidden,
		placed = placed,
		sampler = sent,
	}
end

handlers.t123Policy = function(args)
	local p = testPlayer()
	if not p then
		return { ok = false, error = "no player" }
	end
	if args.allowed == nil then
		vaultPolicyRestore()
	else
		if not vaultPolicyWas then
			vaultPolicyWas = { value = p:GetAttribute(VAULT_POLICY_ATTRIBUTE) }
		end
		p:SetAttribute(VAULT_POLICY_ATTRIBUTE, args.allowed == true)
	end
	return { ok = true, PaidRandomAllowed = p:GetAttribute(VAULT_POLICY_ATTRIBUTE) }
end

handlers.t123Rest = function()
	return { ok = vaultSend("Rest"), marks = vaultTally() }
end

handlers.t123Fx = function()
	return { ok = vaultSend("FX"), marks = vaultTally() }
end

handlers.t123Tally = function()
	return { ok = true, marks = vaultTally() }
end

handlers.t123End = function()
	vaultPolicyRestore()
	local sent = vaultSend("Stop")
	return { ok = sent, marks = vaultTally(), client = evidence.C123Client ~= nil }
end

handlers.wPoints = function()
	local m = map()
	return { ok = m ~= nil, points = if m then pointAnchors(m) else 0 }
end

-- The Vault: the server's Hidden and Placed and the client's five marks, VaultMarks all seven, in the town.
CHECKS.C123 = function(): Check
	local m = map()
	local marks = vaultTally()
	local result = evidenceCheck({ "C123Server", "C123Client" })()
	local notes = { result.evidence, string.format("VaultMarks %d of %d", marks, VAULT_MARK_COUNT) }
	local server = evidence.C123Server
	if server and server.hidden then
		table.insert(
			notes,
			string.format(
				"hidden %d parts, HubDress %s, wanted %s (%s); controls failed: Hidden %d, Placed %d",
				server.hidden.parts,
				tostring(server.hidden.reported),
				tostring(server.hidden.want),
				tostring(server.hidden.wantFrom),
				#server.hidden.control,
				#server.placed.control
			)
		)
	end
	local client = evidence.C123Client
	if client and type(client.passed) == "table" then
		table.insert(notes, "client marks passed: " .. table.concat(client.passed, ","))
	end
	local town = m ~= nil and townOn(m)
	if not town then
		table.insert(notes, "the town is not laid out")
	end
	return {
		pass = result.pass and town and marks == VAULT_MARK_COUNT,
		evidence = table.concat(notes, " | "),
	}
end

function WorldHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	evidence = deps.Evidence
	mark = deps.Mark
	assert(ServerStorage:FindFirstChild("VoxelTest"), "WorldHarness runs in Studio only")
	serverLight = lightRows()
	local wrapped: { [string]: any } = {}
	for id, fn in CHECKS do
		wrapped[id] = function(): Check
			local ok, r = pcall(fn)
			mark()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end
	end
	BotHarness.Extend({ checkIds = CHECK_IDS, checks = wrapped, handlers = handlers })
end

return WorldHarness
