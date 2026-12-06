--!strict
--[[
	ArenaHarness (Studio only)
	==========================
	C124, slice 6's match-map decor (architecture-arenas.md section 7), added to BotHarness the way WorldHarness adds
	its own. Loaded by MetaHarness only with Theme.Polish.Enabled. ServerStorage.VoxelTest's ArenaMarks counts the
	nine marks passed (9 is a full pass); each mark's control must fail first.
	  Sets      every set ok with 0 issues and inside its caps; ValidateSet on copies in VoxelTest.C124Scratch finds
	            exactly one issue for each of five planted faults
	  Dressed   every start made without an override has a Decor whose tier and groups are Admit's answer and whose
	            parts, pivot and sampled pivots are right, with nothing under Blocks or Props; the ten required starts
	            are among them; a start at ceiling 0 leaves none (DecorSkipped "budget")
	  Clear     each real map against its non-Placed blocks, with two planted probes that must fail
	  Inert     rays and overlaps never return decor; a Wool block placed on a flower cell, the flower unchanged
	  PathSame  one path through a dressed and a bare Murder Mystery; a door in the way changes it
	  BedOut    a bot breaks a bed: that team's cloths hide and its lantern darkens; with react off nothing does
	  Budget    pure Admit cases, and real starts at ceiling 0, at count 0 and restored
	  Shed      Extra first under pressure, everything at ceiling 0, the counter right; nothing with shed off
	  Close     nothing left after reset, the counter right, every set as it was at t124Begin
	REVISION 2 (block isles, architecture-arenas.md sections 1a and 7), read here on the sets and the dressed maps:
	Sets counts each set's isles against ISLES_EXPECTED and holds every isle to its class, its id, no map-block
	attribute on any part and Reach, with three controls of its own (h, i, j); control (b) moves a Pillar_Stone.
	Dressed samples at least one isle pivot; Inert's Bed Wars rays include a Home top box and a Diag box; Clear
	holds Duels' Slab to the bottom of the map's lowest blocks, with a control. Sets also holds each set's
	Report().sets[mode].isles to the count read here, and runs ValidateSet's item 7 controls on copies: (f) a
	Diag isle's S1 box 1 stud in x and (g) a Home top box's TopFace destroyed, each exactly one issue.
	Commands: t124Begin, t124Start { mode, bots?, brains?, seed?, player?, allowOthers? } (mode "Training" starts
	the player's own arena), t124Report, t124Inert, t124PathSame, t124BedOut, t124Shed, t124Budget, t124Close,
	t124End. While t124 is active a MatchStarted listener records every start: harness, queue or Training.
	Transports, said so in the evidence: BedOut's control breaks a bed for the player server-side, and Inert and
	BedOut move characters with PivotTo. Every override, probe and scratch copy is undone before a command returns.
	Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): Sets also judges the B store (ServerStorage.ArenaDecorB,
	MapRows.StoreModes()) against ISLES_EXPECTED_B and REACH_FLOOR_B, with B_CONTROLS; every start records its map
	variant (MapRows.VariantOf) and a B session (MapRows.On() at t124Begin) also requires REQUIRED_B; t124Start passes
	map, merge and angle to BotHarness's start (Training excepted); t124PathSame { skipWait? } runs the bare twin in
	A's own slot (R4-PATHSAME-TWIN) and refuses, neither passing nor failing, when it cannot.
]]

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local Participant = require(Server:WaitForChild("Participant"))
local MapRows = require(Server:WaitForChild("MapRows"))
local ArenaDecor = require(Services:WaitForChild("ArenaDecor")) :: any
local MatchService = require(Services:WaitForChild("MatchService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local BotService = require(Services:WaitForChild("BotService"))
local TrainingService = require(Services:WaitForChild("TrainingService"))
local BotHarness = require(script.Parent:WaitForChild("BotHarness"))

type Check = { pass: boolean, evidence: string }
type Box = { Min: Vector3, Max: Vector3 }
type Command = (args: { [string]: any }) -> { [string]: any }
type ClearResult = {
	pass: boolean,
	fails: { string },
	inBuild: { count: number, maxHalf: number },
	slab: number?,
}
type StartRecord = {
	MatchId: number,
	Mode: string,
	Teams: number,
	Override: boolean,
	Decor: boolean,
	Skipped: string?,
	Tier: string?,
	Expected: string?,
	Live: number?,
	Pass: boolean,
	Fails: { string },
	Line: string,
	Clear: ClearResult?,
	Variant: string,
}

local ROWS: any = (Config.Meta :: any).ArenaDecor
local B: number = Config.BLOCK
local HALF = B / 2
local EPS: number = ROWS.OverlapEpsilon
local SLACK: number = ROWS.ZoneSlack
local FOLDER: string = ROWS.FolderName
local CLASS_ATTRIBUTE: string = ROWS.ClassAttribute
local CHECK_IDS = { "C124" }
local MARKS =
	{ "Sets", "Dressed", "Clear", "Inert", "PathSame", "BedOut", "Budget", "Shed", "Close" }
local MARKS_ATTRIBUTE = "ArenaMarks" -- on ServerStorage.VoxelTest
local SCRATCH_NAME = "C124Scratch"
local PROBE_NAME = "C124_Probe"
local PROBE_SIZE = Vector3.new(1, 1, 1)
local PROBE_RISE = 30 -- studs over the Bed Wars frame: inside its keep-out box
local DOOR_NAME = "C124_Door"
local DOOR_SIZE = Vector3.new(3, 9, 3)
local DOOR_WALL = 5 -- Murder Mystery's room walls stand at local cells x or z = +-5
local DOOR_REACH = 15 -- and run inside +-15
local SHOWN = 6 -- failures kept in the evidence
local PIVOT_SLACK = 0.001 -- studs: the Decor's pivot on the frame
local SAMPLE_SLACK = 0.01 -- studs: a sampled model's pivot on the frame times its template's
local SAMPLE_DOT = 0.9999
local SAMPLES = 5
local RAYS = 12
local RAY_FROM = 20 -- studs from a sampled part that each ray starts
local RAY_PAST = 1.25 -- rays run this far past the part's centre
local RAY_DIRECTIONS = {
	Vector3.new(1, 0.5, 0),
	Vector3.new(-1, 0.5, 0),
	Vector3.new(0, 0.5, 1),
	Vector3.new(0, 0.5, -1),
	Vector3.new(0, 1, 0),
	Vector3.new(0.7, 0.7, 0.7),
}
local NEIGHBOURS =
	{ Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }
local REACT_SECONDS = 1
local SHED_SECONDS = 1
local START_WAIT = 10 -- seconds for a start's evidence and its Clear
local LOBBY_WAIT = 5
local BED_WAIT = 20 -- seconds for a bed to break
local SETTLE_SECONDS = 0.3 -- after a character is moved
local BREAK_SLACK = 0.2 -- seconds past a block's break time
local WOOL_ID = "Wool"
local WOOL_GIVEN = 4
local PATH_SLACK = 0.5 -- studs: frame-relative waypoints that count as the same
local PATH_FROM = Vector3.new(-12, 0, -12) -- Murder Mystery floor cells
local PATH_TO = Vector3.new(12, 0, 12)
local PATH_BOTS = 2
local STAND_HEIGHT = B / 2 + 2.6 -- a root over a cell centre (MatchService)
local POLL = 0.1
local HASH_SEED = 5381
local HASH_MOD = 4294967296
local HASH_MUL = 33
local WALL_BLOCKS: { [string]: boolean } = { Brick = true, Quartz = true }
local SKIN_PREFIX = "Skin_"
local SKIN_GROW = 0.15 -- a Skin_* box stays within its furniture's + this a side
-- Block isles (REVISION 2): placed models whose KitArt is ISLE_KIT, one Part per merged box of whole cells.
local ISLE_KIT = "BlockIsle"
local ISLE_ID_ATTRIBUTE = "IsleId"
local ISLE_ROLE_ATTRIBUTE = "IsleRole"
local ISLE_TOP_ROLE = "top"
local ISLE_TOP_FACE = "TopFace" -- the Texture VoxelService.SetBlock puts on a top face (item 7e)
local ISLE_CLASSES: { [string]: boolean } = { Backdrop = true, Underside = true }
local MAP_BLOCK_ATTRIBUTES = { "Block", "Key" } -- what game code reads off a map block; no isle part has one
local ISLES_EXPECTED: { [string]: { models: number, parts: number } } = {
	BedWars = { models = 8, parts = 36 },
	SkyWars = { models = 16, parts = 68 },
	Duels = { models = 7, parts = 28 },
	TNTRun = { models = 14, parts = 54 },
	Spleef = { models = 14, parts = 54 },
	MurderMystery = { models = 0, parts = 0 },
	Training = { models = 7, parts = 28 },
}
-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): the B store's sets (MapRows.StoreModes()), recounted
-- from the B generator (tools/world/make_town_art.py --arenas-b), and the Reach floor their isles must keep.
local ISLES_EXPECTED_B: { [string]: { models: number, parts: number } } = {
	BedWars = { models = 8, parts = 36 },
	Training = { models = 7, parts = 28 },
}
local REACH_FLOOR_B = 1.5 -- studs of Reach margin a B set's Backdrop isle keeps (critic finding 8)
local REQUIRED_B = { "SkyWars:2", "SkyWars:8" } -- a B session's starts on top of REQUIRED (the design's D4)
local PATH_CLEAR_WAIT = 30 -- seconds the bare twin waits for A's slot to clear (R4-PATHSAME-TWIN)
-- Reach (section 1a): a Backdrop isle whose surface is under the reachable top lies at least Reach(drop) from the
-- reachable box in XZ. That box is the keep-out box (the build bounds); its top is the build top, or the map's top
-- cells where REACH_TOP names it. Duels and Murder Mystery are walled and have none.
local REACH_MODES: { [string]: boolean } =
	{ BedWars = true, SkyWars = true, Training = true, TNTRun = true, Spleef = true }
local REACH_TOP: { [string]: number } = { TNTRun = 0, Spleef = 0 }
local REACH_SPEED: number = Config.Stance.MaxSpeed -- the fastest class at a sprint
local REACH_JUMP: number = Config.Character.JumpHeight
local SLAB_MODE = "Duels" -- its Underside isle meets the bottom of the map's lowest blocks
local SLAB_CONTROL_DROP = 1 -- studs: Clear's Duels control lowers the Slab this far, then puts it back
local REQUIRED = {
	"BedWars:1",
	"BedWars:2",
	"BedWars:3",
	"BedWars:4",
	"SkyWars",
	"Duels",
	"TNTRun",
	"Spleef",
	"MurderMystery",
	"Training",
}
-- Budget: Bed Wars at 2 teams, full 98 and core 58 parts, headroom 100, ceiling 5,000.
local BUDGET_INFO = {
	Groups = {
		{ Name = "Core", Tier = "Core", Parts = 58 },
		{ Name = "Extra", Tier = "Extra", Parts = 40 },
	},
}
local BUDGET_HEADROOM = 100
local BUDGET_TEAMS = 2
local BUDGET_CASES = {
	{ live = 4000, expect = "Full" },
	{ live = 4803, expect = "Core" },
	{ live = 4842, expect = "Core" },
	{ live = 4803, coreFallback = false, expect = "none" },
	{ live = 4820, reclaim = 40, expect = "Full", need = 18 },
}
local BUDGET_CONTROL_LIVE = 4843 -- one past the boundary: "Core" here fails the mark
local BUDGET_MODE = "Duels" -- the real starts: a small map and one idle bot
local PER_CHARACTER_PLAYERS = 7 -- measured on the 6-bot Bed Wars start
local PER_CHARACTER_WAIT = 2 -- seconds for every character to spawn

local ArenaHarness = {}

local evidence: { [string]: any } = {}
local mark: () -> () = function() end
local handlers: { [string]: Command } = {}
local bot: { [string]: Command } = {} -- BotHarness's merged commands (start, stop, reset)
local active = false
local starts: { StartRecord } = {}
local startsById: { [number]: StartRecord } = {}
local passed: { [string]: boolean } = {}
local notes: { [string]: string } = {}
local base0: number? = nil
local perCharacter: number? = nil
local baseline: { [string]: { parts: number, hash: number } } = {}
local ownMatches: { any } = {} -- Training arenas started here; BotHarness's reset never closes them
local clearControls: { [string]: boolean } = {} -- a planted probe failed Clear on this mode's live map
local inert: { [string]: { ok: boolean, line: string } } = {}
local sessionVariant = "A" -- the map variant this C124 session proves (t124Begin: MapRows.On())
local sessionBedWarsB = false -- t124Begin: a seamless Bed Wars start pins B (Pin's interlock: master and Merge)

-- ─── Helpers ─────────────────────────────────────────────────────────────────

local function waitFor(seconds: number, pred: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if pred() then
			return true
		end
		task.wait(POLL)
	end
	return pred()
end

local function testPlayer(): Player?
	return Players:GetPlayers()[1]
end

local function decorOf(match: any): Model?
	local decor = match.Arena.Folder:FindFirstChild(FOLDER)
	return if decor and decor:IsA("Model") then decor else nil
end

-- Every placed model under a Decor (a Model carrying DecorClass), planted probes included.
local function decorModels(decor: Instance): { Model }
	local out: { Model } = {}
	for _, d in decor:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute(CLASS_ATTRIBUTE) ~= nil then
			table.insert(out, d)
		end
	end
	return out
end

local function decorParts(decor: Instance): { BasePart }
	local out: { BasePart } = {}
	for _, d in decor:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

local function liveArenas(): { string }
	local names: { string } = {}
	local root = workspace:FindFirstChild("Arenas")
	for _, child in if root then root:GetChildren() else {} do
		table.insert(names, child.Name)
	end
	return names
end

local function decorsLeft(): { string }
	local out: { string } = {}
	local root = workspace:FindFirstChild("Arenas")
	for _, d in if root then root:GetDescendants() else {} do
		if d.Name == FOLDER and d:IsA("Model") then
			table.insert(out, d:GetFullName())
		end
	end
	return out
end

local function restoreOverrides()
	ArenaDecor._SetCeiling(nil)
	ArenaDecor._SetMaxDressed(nil)
	ArenaDecor._SetMaxTraining(nil)
	ArenaDecor._SetReact(nil)
	ArenaDecor._SetShed(nil)
end

local function tally(): number
	local n = 0
	local list: { string } = {}
	for _, name in MARKS do
		if passed[name] then
			n += 1
			table.insert(list, name)
		end
	end
	script.Parent:SetAttribute(MARKS_ATTRIBUTE, n)
	evidence.C124Server = { id = "C124Server", done = n == #MARKS, passed = list, notes = notes }
	return n
end

-- A mark keeps a pass from earlier in the session (as BotHarness's checks do).
local function judge(name: string, ok: boolean, note: string)
	notes[name] = (if ok then "PASS " else "FAIL ") .. note
	if ok then
		passed[name] = true
	end
	tally()
end

local function hashSet(set: Instance): (number, number)
	local h, parts = HASH_SEED, 0
	local function feed(text: string)
		for i = 1, #text do
			h = (h * HASH_MUL + string.byte(text, i)) % HASH_MOD
		end
	end
	for _, d in set:GetDescendants() do
		feed(d.Name .. d.ClassName)
		if d:IsA("BasePart") then
			parts += 1
			local p, s = d.Position, d.Size
			feed(
				string.format(
					"%.3f,%.3f,%.3f|%.3f,%.3f,%.3f|%.2f",
					p.X,
					p.Y,
					p.Z,
					s.X,
					s.Y,
					s.Z,
					d.Transparency
				)
			)
		end
	end
	return parts, h
end

local function store(): Instance?
	return ServerStorage:FindFirstChild(ROWS.StoreName)
end

local function startKey(rec: StartRecord): string
	return if rec.Mode == "BedWars" or rec.Mode == "SkyWars"
		then rec.Mode .. ":" .. rec.Teams
		else rec.Mode
end

local function bedOf(match: any, teamName: string): any?
	local found: any = nil
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		if not found and record.Type == "Bed" and record.Team == teamName then
			found = record
		end
	end)
	return found
end

local function solid(match: any, x: number, y: number, z: number): any?
	local record = match:GetBlock(x, y, z)
	return if record and not record.Placed then record else nil
end

local function moveTo(p: any, match: any, x: number, z: number): boolean
	local character = Participant.Character(p)
	local root = Participant.Root(p)
	if not character or not root then
		return false
	end
	character:PivotTo(CFrame.new(match:WorldAt(x, 0, z) + Vector3.new(0, STAND_HEIGHT, 0)))
	root.AssemblyLinearVelocity = Vector3.zero
	task.wait(SETTLE_SECONDS)
	return true
end

-- The match a command acts on: its matchId, else the newest recorded start of one of `modes` still playing.
local function currentMatch(args: { [string]: any }, modes: { [string]: boolean }): any?
	local id = tonumber(args.matchId)
	if id then
		return MatchService.GetMatchById(id)
	end
	for i = #starts, 1, -1 do
		local rec = starts[i]
		local match = MatchService.GetMatchById(rec.MatchId)
		if modes[rec.Mode] and match and match.State == "Playing" then
			return match
		end
	end
	return nil
end

local function firstBot(match: any): any?
	for _, p in match.Players do
		if Participant.IsBot(p) and match:IsAlive(p) then
			return p
		end
	end
	return nil
end

local function startTraining(): (any?, string?)
	local p = testPlayer()
	if not p then
		return nil, "no player"
	end
	if MatchService.GetMatch(p) then
		MatchService.LeaveMatch(p)
	end
	waitFor(LOBBY_WAIT, function()
		return MatchService.GetMatch(p) == nil and Participant.Humanoid(p) ~= nil
	end)
	local ok, match = pcall(TrainingService.StartArena, p, "training")
	if not ok or not match then
		return nil, "training start failed: " .. tostring(match)
	end
	table.insert(ownMatches, match)
	return match, nil
end

-- ─── Sets ────────────────────────────────────────────────────────────────────

local function modelBy(set: Instance, pred: (Model) -> boolean): Model?
	for _, d in set:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute(CLASS_ATTRIBUTE) ~= nil and pred(d) then
			return d
		end
	end
	return nil
end

-- Each plants one fault in a copy and returns nil, or why it could not be planted.
local CONTROLS: { { name: string, mode: string, plant: (Instance) -> string? } } = {
	{
		name = "a CanQuery",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local part = copy:FindFirstChildWhichIsA("BasePart", true)
			if not part then
				return "no part"
			end
			part.CanQuery = true
			return nil
		end,
	},
	{
		name = "b a Pillar_Stone Backdrop 40 into the keep-out",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			-- REVISION 2: a Pillar_Stone, not an isle (an isle moved off the grid would add item 7's issue)
			local model = modelBy(copy, function(m: Model): boolean
				return m:GetAttribute(CLASS_ATTRIBUTE) == "Backdrop"
					and ArenaDecor.KeyOf(m) == "Pillar_Stone"
			end)
			if not model then
				return "no Pillar_Stone Backdrop"
			end
			local pivot = model:GetPivot()
			local flat = Vector3.new(pivot.X, 0, pivot.Z)
			local edge = ArenaDecor.KeepOut(ROWS.Modes.BedWars, 0).Max.X
			model:PivotTo(pivot - flat.Unit * (flat.Magnitude - (edge - 40)))
			return nil
		end,
	},
	{
		name = "c PointLight",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local part = copy:FindFirstChildWhichIsA("BasePart", true)
			if not part then
				return "no part"
			end
			local light = Instance.new("PointLight")
			light.Name = PROBE_NAME
			light.Parent = part
			return nil
		end,
	},
	{
		name = "d Skin_Table_2x1 0.5 in x",
		mode = "MurderMystery",
		plant = function(copy: Instance): string?
			local model = modelBy(copy, function(m: Model): boolean
				return ArenaDecor.KeyOf(m) == "Skin_Table_2x1"
			end)
			if not model then
				return "no Skin_Table_2x1"
			end
			model:PivotTo(model:GetPivot() + Vector3.new(0.5, 0, 0))
			return nil
		end,
	},
	{
		name = "e drip at half-width 2",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local model = modelBy(copy, function(m: Model): boolean
				return ArenaDecor.KeyOf(m) == "Shrine_Drip"
			end)
			if not model then
				return "no Shrine_Drip"
			end
			local b = ArenaDecor.ModelBox(model)
			local half = math.max(b.Max.X - b.Min.X, b.Max.Z - b.Min.Z) / 2
			model:ScaleTo(model:GetScale() * 2 / half)
			return nil
		end,
	},
}

-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): the B store's control, on its Bed Wars set. A B team root
-- at x -3 moves to x 37, outside every team Underside zone (Team1's spans x -28.5..28.5): one "not inside a zone" issue.
local B_CONTROLS: { { name: string, mode: string, plant: (Instance) -> string? } } = {
	{
		name = "k a B team Roots_Hanging 40 studs in x",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local model = modelBy(copy, function(m: Model): boolean
				local group = m.Parent
				return ArenaDecor.KeyOf(m) == "Roots_Hanging"
					and group ~= nil
					and string.sub(group.Name, 1, 4) == "Team"
			end)
			if not model then
				return "no team Roots_Hanging"
			end
			model:PivotTo(model:GetPivot() + Vector3.new(40, 0, 0))
			return nil
		end,
	},
}

-- ─── Block isles (REVISION 2) ───────────────────────────────────────────────────────

local function isIsle(model: Instance): boolean
	return model:IsA("Model") and model:GetAttribute(ROWS.KitAttribute) == ISLE_KIT
end

-- An isle's surface: the highest top of its top-role parts, in the frame its parts are read in.
local function isleSurface(isle: Model): number?
	local surface: number? = nil
	for _, part in isle:GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute(ISLE_ROLE_ATTRIBUTE) == ISLE_TOP_ROLE then
			local top = part.Position.Y + part.Size.Y / 2
			surface = if surface then math.max(surface, top) else top
		end
	end
	return surface
end

-- Reach(drop) = MaxSpeed * (v / g + sqrt(2 (JumpHeight + drop) / g)), with v = sqrt(2 g JumpHeight).
local function reachOf(drop: number): number
	local g = workspace.Gravity
	local v = math.sqrt(2 * g * REACH_JUMP)
	return REACH_SPEED * (v / g + math.sqrt(2 * (REACH_JUMP + drop) / g))
end

-- A set isle's horizontal gap to its mode's reachable box, the Reach it needs, and whether the rule applies. The
-- caller passes the mode's decor rows (Release 4 Wave B: the A row or the B row, MapRows.DecorRows).
local function isleReach(isle: Model, modeId: string, rows: any): (number, number, boolean)
	local surface = isleSurface(isle)
	if not REACH_MODES[modeId] or not rows or not surface then
		return 0, 0, false
	end
	local reach = ArenaDecor.KeepOut(rows, 0)
	local top = REACH_TOP[modeId] or reach.Max.Y
	if surface >= top then
		return 0, 0, false
	end
	local b = ArenaDecor.ModelBox(isle)
	local dx = math.max(reach.Min.X - b.Max.X, b.Min.X - reach.Max.X, 0)
	local dz = math.max(reach.Min.Z - b.Max.Z, b.Min.Z - reach.Max.Z, 0)
	return math.sqrt(dx * dx + dz * dz), reachOf(top - surface), true
end

-- The isle readings on one set or a copy of one: the count against ISLES_EXPECTED, each isle's id and class, no
-- map-block attribute on any part, and Reach. Returns the faults, the counts and the tightest Reach margin. Release 4
-- Wave B: variant "B" reads a B set (ISLES_EXPECTED_B, the B decor rows, and a Reach margin of REACH_FLOOR_B).
local function isleFaults(
	set: Instance,
	modeId: string,
	variant: string?
): ({ string }, number, number, string)
	local rows = MapRows.DecorRows(modeId, variant or "A")
	local faults: { string } = {}
	local models, parts, checked = 0, 0, 0
	local tightest, tightLine = math.huge, "none"
	for _, d in set:GetDescendants() do
		if not isIsle(d) then
			continue
		end
		local isle = d :: Model
		models += 1
		local id = isle:GetAttribute(ISLE_ID_ATTRIBUTE)
		local class = isle:GetAttribute(CLASS_ATTRIBUTE)
		if type(id) ~= "string" or type(class) ~= "string" or not ISLE_CLASSES[class] then
			table.insert(faults, isle:GetFullName() .. ": no IsleId, or not Backdrop or Underside")
		end
		for _, part in isle:GetDescendants() do
			if part:IsA("BasePart") then
				parts += 1
				for _, name in MAP_BLOCK_ATTRIBUTES do
					if part:GetAttribute(name) ~= nil then
						table.insert(faults, part:GetFullName() .. " carries " .. name)
					end
				end
			end
		end
		local gap, need, applies = isleReach(isle, modeId, rows)
		if class == "Backdrop" and applies then
			checked += 1
			if gap - need < tightest then
				tightest = gap - need
				tightLine = string.format("%s %.1f of %.1f", tostring(id), gap, need)
			end
			if variant == "B" then
				if gap - need < REACH_FLOOR_B then
					table.insert(
						faults,
						string.format(
							"%s: margin %.2f is under the B floor %.1f",
							tostring(id),
							gap - need,
							REACH_FLOOR_B
						)
					)
				end
			elseif gap < need then
				table.insert(
					faults,
					string.format("%s: gap %.1f is inside Reach %.1f", tostring(id), gap, need)
				)
			end
		end
	end
	local want = (if variant == "B" then ISLES_EXPECTED_B else ISLES_EXPECTED)[modeId]
	if not want or want.models ~= models or want.parts ~= parts then
		table.insert(faults, string.format("%s: isles %d / %d parts", modeId, models, parts))
	end
	return faults, models, parts, string.format("reach %d, tightest %s", checked, tightLine)
end

local function isleBy(set: Instance, pattern: string): Model?
	return modelBy(set, function(m: Model): boolean
		local id = m:GetAttribute(ISLE_ID_ATTRIBUTE)
		return isIsle(m) and type(id) == "string" and string.find(id, pattern) ~= nil
	end)
end

-- The harness's own isle controls: each plants one fault that isleFaults must find exactly once.
local ISLE_CONTROLS: { { name: string, mode: string, plant: (Instance) -> string? } } = {
	{
		name = "h a Diag isle removed",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "^Diag")
			if not isle then
				return "no Diag isle"
			end
			isle:Destroy()
			return nil
		end,
	},
	{
		name = "i the Quarry moved inside Reach",
		mode = "TNTRun",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "^Quarry")
			if not isle then
				return "no Quarry isle"
			end
			local gap, need = isleReach(isle, "TNTRun", ROWS.Modes.TNTRun)
			local pivot = isle:GetPivot()
			local flat = Vector3.new(pivot.X, 0, pivot.Z)
			isle:PivotTo(pivot - flat.Unit * (gap - need / 2))
			return nil
		end,
	},
	{
		name = "j an isle part given a Block attribute",
		mode = "SkyWars",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "")
			local part = isle and isle:FindFirstChildWhichIsA("BasePart")
			if not part then
				return "no isle part"
			end
			part:SetAttribute(MAP_BLOCK_ATTRIBUTES[1], "Grass")
			return nil
		end,
	},
}

-- REVISION 2 controls (f) and (g): ValidateSet's item 7 must find each exactly once.
local ITEM7_CONTROLS: { { name: string, mode: string, plant: (Instance) -> string? } } = {
	{
		name = "f a Diag isle's S1 box 1 stud in x",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "^Diag")
			for _, part in if isle then isle:GetChildren() else {} do
				if
					part:IsA("BasePart")
					and part:GetAttribute(ISLE_ROLE_ATTRIBUTE) == ISLE_TOP_ROLE
				then
					part.CFrame += Vector3.new(1, 0, 0)
					return nil
				end
			end
			return "no Diag S1 box"
		end,
	},
	{
		name = "g a Home top box's TopFace destroyed",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "%.Home$")
			for _, part in if isle then isle:GetChildren() else {} do
				local face = part:FindFirstChild(ISLE_TOP_FACE)
				if face then
					face:Destroy()
					return nil
				end
			end
			return "no Home TopFace"
		end,
	},
}

local function validateIssues(copy: Instance, modeId: string, variant: string?): { string }
	local _, found = ArenaDecor.ValidateSet(copy, modeId, variant)
	return found
end

local function isleIssues(copy: Instance, modeId: string, variant: string?): { string }
	return (isleFaults(copy, modeId, variant))
end

local function runSetControls(
	source: Instance,
	list: { { name: string, mode: string, plant: (Instance) -> string? } },
	inspect: (Instance, string) -> { string }
): ({ string }, number)
	local scratch = Instance.new("Folder")
	scratch.Name = SCRATCH_NAME
	scratch.Parent = script.Parent
	local lines: { string } = {}
	local good = 0
	for _, control in list do
		local set = source:FindFirstChild(control.mode)
		if not set then
			table.insert(lines, control.name .. ": no set")
			continue
		end
		local copy = set:Clone()
		copy.Parent = scratch
		local why = control.plant(copy)
		local issues: { string } = {}
		if not why then
			issues = inspect(copy, control.mode)
		end
		copy:Destroy()
		if not why and #issues == 1 then
			good += 1
		end
		table.insert(
			lines,
			string.format(
				"%s: %s",
				control.name,
				why or (#issues .. " issue(s): " .. (issues[1] or ""))
			)
		)
	end
	scratch:Destroy()
	return lines, good
end

local function setsMark(): { [string]: any }
	local report = ArenaDecor.Report()
	local source = store()
	local fails: { string } = {}
	local standIns: { [string]: string } = {}
	local function fail(text: string)
		if #fails < SHOWN then
			table.insert(fails, text)
		end
	end
	local modes = 0
	local isles: { string } = {}
	for modeId in ROWS.Modes do
		modes += 1
		local row = report.sets[modeId]
		local set = source and source:FindFirstChild(modeId)
		if not row or not set then
			fail(modeId .. ": no set")
			continue
		end
		if not row.ok or #row.issues > 0 then
			fail(
				string.format(
					"%s: %d issues, first %s",
					modeId,
					#row.issues,
					tostring(row.issues[1])
				)
			)
		end
		local sum = 0
		for _, n in row.groups do
			sum += n
		end
		if
			row.parts > ROWS.PartsPerArena
			or row.tris > ROWS.TrisPerArena
			or sum ~= row.parts
			or ArenaDecor.CountParts(set) ~= row.parts
		then
			fail(
				string.format("%s: parts %d (groups %d), tris %d", modeId, row.parts, sum, row.tris)
			)
		end
		for _, d in set:GetDescendants() do
			local refused = false
			for _, class in ROWS.RefuseClasses do
				if d:IsA(class) then
					refused = true
				end
			end
			local loose = d:IsA("BasePart")
				and (not d.Anchored or d.CanCollide or d.CanQuery or d.CanTouch)
			if refused or loose or #d:GetTags() > 0 then
				fail(d:GetFullName() .. ": refused, tagged or not inert")
				break
			end
		end
		standIns[modeId] = string.format("%d (box %d)", row.standIns, row.boxStandIns)
		local isleFails, isleModels, isleParts, reachLine = isleFaults(set, modeId)
		for _, text in isleFails do
			fail(text)
		end
		-- REVISION 2: ArenaDecor's own isle count, Report().sets[mode].isles, read the same set.
		local reported = if type(row.isles) == "table" then row.isles else {}
		if reported.count ~= isleModels or reported.parts ~= isleParts then
			fail(
				string.format(
					"%s: Report isles %s / %s, read %d / %d",
					modeId,
					tostring(reported.count),
					tostring(reported.parts),
					isleModels,
					isleParts
				)
			)
		end
		table.insert(isles, string.format("%s %d/%d %s", modeId, isleModels, isleParts, reachLine))
	end
	table.sort(isles)
	for _, child in if source then source:GetChildren() else {} do
		if not ROWS.Modes[child.Name] then
			fail("extra set " .. child.Name)
		end
	end
	-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): the B store, required in every session (master on or
	-- off), each of its sets by the same rules as above against the B rows, lines prefixed "B ".
	local storeB = ServerStorage:FindFirstChild(Config.MapFit.DecorStore)
	local storeModes = MapRows.StoreModes()
	local setsB = 0
	if not storeB then
		fail("no B store")
	else
		local reportB = if type(report.setsB) == "table" then report.setsB else {}
		for _, modeId in storeModes do
			local row = reportB[modeId]
			local set = storeB:FindFirstChild(modeId)
			if not row or not set then
				fail(modeId .. ": no B set")
				continue
			end
			setsB += 1
			if not row.ok or #row.issues > 0 then
				fail(
					string.format(
						"B %s: %d issues, first %s",
						modeId,
						#row.issues,
						tostring(row.issues[1])
					)
				)
			end
			local sum = 0
			for _, n in row.groups do
				sum += n
			end
			if
				row.parts > ROWS.PartsPerArena
				or row.tris > ROWS.TrisPerArena
				or sum ~= row.parts
				or ArenaDecor.CountParts(set) ~= row.parts
			then
				fail(
					string.format(
						"B %s: parts %d (groups %d), tris %d",
						modeId,
						row.parts,
						sum,
						row.tris
					)
				)
			end
			for _, d in set:GetDescendants() do
				local refused = false
				for _, class in ROWS.RefuseClasses do
					if d:IsA(class) then
						refused = true
					end
				end
				local loose = d:IsA("BasePart")
					and (not d.Anchored or d.CanCollide or d.CanQuery or d.CanTouch)
				if refused or loose or #d:GetTags() > 0 then
					fail("B " .. d:GetFullName() .. ": refused, tagged or not inert")
					break
				end
			end
			standIns["B " .. modeId] = string.format("%d (box %d)", row.standIns, row.boxStandIns)
			local isleFails, isleModels, isleParts, reachLine = isleFaults(set, modeId, "B")
			for _, text in isleFails do
				fail("B " .. text)
			end
			local reported = if type(row.isles) == "table" then row.isles else {}
			if reported.count ~= isleModels or reported.parts ~= isleParts then
				fail(
					string.format(
						"B %s: Report isles %s / %s, read %d / %d",
						modeId,
						tostring(reported.count),
						tostring(reported.parts),
						isleModels,
						isleParts
					)
				)
			end
			table.insert(
				isles,
				string.format("B %s %d/%d %s", modeId, isleModels, isleParts, reachLine)
			)
		end
		for _, child in storeB:GetChildren() do
			if not table.find(storeModes, child.Name) then
				fail("extra B set " .. child.Name)
			end
		end
	end
	local controls: { string } = {}
	local isleControls: { string } = {}
	local item7Controls: { string } = {}
	local good, isleGood, item7Good = 0, 0, 0
	if source then
		controls, good = runSetControls(source, CONTROLS, validateIssues)
		isleControls, isleGood = runSetControls(source, ISLE_CONTROLS, isleIssues)
		item7Controls, item7Good = runSetControls(source, ITEM7_CONTROLS, validateIssues)
	end
	local bControls: { string } = {}
	local bGood = 0
	if storeB then
		bControls, bGood = runSetControls(
			storeB,
			B_CONTROLS,
			function(copy: Instance, m: string): { string }
				return validateIssues(copy, m, "B")
			end
		)
	end
	local ok = #fails == 0
		and good == #CONTROLS
		and isleGood == #ISLE_CONTROLS
		and item7Good == #ITEM7_CONTROLS
		and bGood == #B_CONTROLS
	judge(
		"Sets",
		ok,
		string.format(
			"%d modes, fails [%s], controls %d/%d, item 7 controls %d/%d and isle controls %d/%d with one issue "
				.. "each, isles [%s]; B store %d sets, B control %d/%d",
			modes,
			table.concat(fails, "; "),
			good,
			#CONTROLS,
			item7Good,
			#ITEM7_CONTROLS,
			isleGood,
			#ISLE_CONTROLS,
			table.concat(isles, "; "),
			setsB,
			bGood,
			#B_CONTROLS
		)
	)
	return {
		ok = ok,
		fails = fails,
		controls = controls,
		isleControls = isleControls,
		item7Controls = item7Controls,
		bControls = bControls,
		isles = isles,
		standIns = standIns,
	}
end

-- ─── Dressed (every start, from the MatchStarted listener) ──────────────────────────

-- (good, tried, isles): SAMPLES evenly spaced placed models, the last swapped for an isle when none was picked.
local function samplesOk(decor: Model, template: Model, frame: CFrame): (number, number, number)
	local list: { { group: string, model: Model } } = {}
	for _, group in decor:GetChildren() do
		for _, model in group:GetChildren() do
			if model:IsA("Model") then
				table.insert(list, { group = group.Name, model = model })
			end
		end
	end
	local picks: { number } = {}
	for k = 1, math.min(SAMPLES, #list) do
		table.insert(picks, math.max(1, math.floor(#list * k / SAMPLES)))
	end
	local isleIndex: number? = nil
	local isleSampled = false
	for i, entry in list do
		if isIsle(entry.model) then
			isleIndex = isleIndex or i
			isleSampled = isleSampled or table.find(picks, i) ~= nil
		end
	end
	if isleIndex and not isleSampled and #picks > 0 then
		picks[#picks] = isleIndex
	end
	local good, tried, isles = 0, 0, 0
	for _, index in picks do
		local sample = list[index]
		local source = template:FindFirstChild(sample.group)
		local pivot = sample.model:GetPivot()
		tried += 1
		isles += if isIsle(sample.model) then 1 else 0
		for _, t in if source then source:GetChildren() else {} do
			if t:IsA("Model") and t.Name == sample.model.Name then
				local want = frame * t:GetPivot()
				if
					(want.Position - pivot.Position).Magnitude <= SAMPLE_SLACK
					and want.LookVector:Dot(pivot.LookVector) >= SAMPLE_DOT
				then
					good += 1
					break
				end
			end
		end
	end
	return good, tried, isles
end

local function dressedEvidence(match: any): StartRecord
	-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): the match's pinned map variant, its rows and set.
	local variant = MapRows.VariantOf(match)
	local report = ArenaDecor.Report()
	local modeId: string = match.Mode.Id
	local rows = MapRows.DecorRows(modeId, variant)
	local rec: StartRecord = {
		MatchId = match.Id,
		Mode = modeId,
		Teams = #match.TeamOrder,
		Override = report.override == true,
		Decor = false,
		Skipped = nil,
		Tier = nil,
		Expected = nil,
		Live = nil,
		Pass = false,
		Fails = {},
		Line = "",
		Clear = nil,
		Variant = variant,
	}
	local fails = rec.Fails
	local decor = decorOf(match)
	local template, info = ArenaDecor.Set(modeId, variant)
	if not decor or not rows then
		local reason = match.Arena.Folder:GetAttribute(ROWS.SkippedAttribute)
		rec.Skipped = if type(reason) == "string" then reason else nil
		table.insert(fails, "no Decor")
	elseif not template or not info then
		table.insert(fails, "no set")
	else
		rec.Decor = true
		local live = decor:GetAttribute(ROWS.LiveAttribute)
		local reclaim = decor:GetAttribute(ROWS.ReclaimAttribute)
		local tier = decor:GetAttribute("DecorTier")
		rec.Live = if type(live) == "number" then live else nil
		rec.Tier = if type(tier) == "string" then tier else nil
		local expected, groups = ArenaDecor.Admit(
			rec.Live or 0,
			info,
			rec.Teams,
			ROWS.PartCeiling,
			rows.GrowthHeadroom or 0,
			ROWS.CoreFallback,
			if type(reclaim) == "number" then reclaim else 0
		)
		rec.Expected = expected
		if rec.Live == nil or rec.Tier ~= expected or expected == "none" then
			table.insert(fails, "tier")
		end
		if decor:GetAttribute("DecorGroups") ~= table.concat(groups, ",") then
			table.insert(fails, "groups")
		end
		local want = 0
		for _, g in info.Groups do
			if table.find(groups, g.Name) then
				want += g.Parts
			end
		end
		local have = ArenaDecor.CountParts(decor)
		if decor:GetAttribute("DecorParts") ~= want or have ~= want then
			table.insert(fails, string.format("parts %d of %d", have, want))
		end
		local frame = ArenaDecor.Frame(match)
		if (decor:GetPivot().Position - frame.Position).Magnitude > PIVOT_SLACK then
			table.insert(fails, "pivot")
		end
		local good, tried, isles = samplesOk(decor, template, frame)
		if good < tried then
			table.insert(fails, string.format("samples %d/%d", good, tried))
		end
		local holdsIsle = false
		for _, model in decorModels(decor) do
			holdsIsle = holdsIsle or isIsle(model)
		end
		if holdsIsle and isles == 0 then
			table.insert(fails, "no isle sampled")
		end
		for _, root in { match.Arena.BlockFolder, match.Arena.PropFolder } do
			for _, d in root:GetDescendants() do
				if d.Name == FOLDER or d:GetAttribute(CLASS_ATTRIBUTE) ~= nil then
					table.insert(fails, "decor under " .. root.Name)
					break
				end
			end
		end
	end
	rec.Pass = #fails == 0
	rec.Line = string.format(
		"%s [%s] teams %d%s: %s (Admit %s), live %s, %s",
		match.Arena.Folder.Name,
		variant,
		rec.Teams,
		if rec.Override then " [override]" else "",
		if rec.Decor then tostring(rec.Tier) else "none:" .. tostring(rec.Skipped),
		tostring(rec.Expected),
		tostring(rec.Live),
		if rec.Pass then "ok" else table.concat(fails, ", ")
	)
	return rec
end

-- The variant a seamless start of `modeId` pins this session (MapRows.Pin without the Studio seams): A in an A
-- session; in a B session B, except Bed Wars, which is B only while Config.MapFit.Merge held it at t124Begin
-- (Pin's interlock, section 1d; the MO undo).
local function liveVariantOf(modeId: string): string
	if sessionVariant ~= "B" or (modeId == "BedWars" and not sessionBedWarsB) then
		return "A"
	end
	return "B"
end

local function dressedMark()
	local covered: { [string]: boolean } = {}
	local bad: { string } = {}
	local control = false
	for _, rec in starts do
		-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): a start of a mode with B rows on the other
		-- session's variant (a C173 or C177 seam start in the window) covers no key and is not a failure.
		local otherVariant = MapRows.Rows(rec.Mode, "B") ~= nil
			and rec.Variant ~= liveVariantOf(rec.Mode)
		if rec.Override then
			control = control or (not rec.Decor and rec.Skipped == "budget")
		elseif otherVariant then
			continue
		elseif rec.Pass then
			covered[startKey(rec)] = true
			covered[rec.Mode] = true
		elseif #bad < SHOWN then
			table.insert(bad, rec.Line)
		end
	end
	local missing: { string } = {}
	local required = table.clone(REQUIRED)
	if sessionVariant == "B" then
		table.move(REQUIRED_B, 1, #REQUIRED_B, #required + 1, required)
	end
	for _, key in required do
		if not covered[key] then
			table.insert(missing, key)
		end
	end
	judge(
		"Dressed",
		#bad == 0 and #missing == 0 and control,
		string.format(
			"%d starts; failing [%s]; required missing [%s]; ceiling-0 start %s",
			#starts,
			table.concat(bad, " / "),
			table.concat(missing, ","),
			if control then "left no Decor (budget)" else "not seen"
		)
	)
end

-- ─── Clear (each real map, against its non-Placed blocks) ────────────────────────────

local function reservedCells(match: any): { [string]: boolean }
	local out: { [string]: boolean } = {}
	local origin: Vector3 = match.Arena.OriginCell
	local function add(c: Vector3)
		out[c.X .. "," .. c.Z] = true
	end
	for _, team in match.TeamOrder do
		if typeof(team.Data.SpawnCell) == "Vector3" then
			add(team.Data.SpawnCell)
		end
	end
	for _, gen in match.Data.Generators or {} do
		if typeof(gen.Pos) == "Vector3" then
			add(Grid.ToCell(gen.Pos) - origin)
		end
	end
	for _, pos in match.Data.Kiosks or {} do
		if typeof(pos) == "Vector3" then
			add(Grid.ToCell(pos) - origin)
		end
	end
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		if record.Type == "Bed" then
			add(record.Cell - origin)
		end
	end)
	return out
end

local function blockSkinZones(rows: any): { Box }
	local out: { Box } = {}
	for _, z in rows.Zones or {} do
		if z.Class == "BlockSkin" then
			table.insert(out, z.Box)
		end
	end
	return out
end

local function zoneOf(b: Box, zones: { Box }): Box?
	for _, z in zones do
		if ArenaDecor.Inside(b, z, SLACK) then
			return z
		end
	end
	return nil
end

local function unionOf(a: Box?, b: Box): Box
	if not a then
		return b
	end
	return { Min = a.Min:Min(b.Min), Max = a.Max:Max(b.Max) }
end

local function clearUnderside(match: any, rows: any, b: Box, name: string, fail: (string) -> ())
	local lo, hi = ArenaDecor.CellRange(b)
	local hit = false
	for x = lo.X, hi.X do
		for y = lo.Y, hi.Y do
			for z = lo.Z, hi.Z do
				if
					not hit
					and solid(match, x, y, z)
					and ArenaDecor.Overlaps(b, ArenaDecor.CellBox(x, y, z))
				then
					hit = true
					fail(string.format("%s overlaps block %d,%d,%d", name, x, y, z))
				end
			end
		end
	end
	if not rows.UndersideHang then
		return
	end
	local hang = ROWS.UndersideHang
	local size = b.Max - b.Min
	local mx, mz = (b.Min.X + b.Max.X) / 2, (b.Min.Z + b.Max.Z) / 2
	local cx, cz = math.floor((mx + HALF) / B), math.floor((mz + HALF) / B)
	local inset: number = hang.CellInset
	local inCell = b.Min.X >= cx * B - HALF + inset - EPS
		and b.Max.X <= cx * B + HALF - inset + EPS
		and b.Min.Z >= cz * B - HALF + inset - EPS
		and b.Max.Z <= cz * B + HALF - inset + EPS
	local lowest: number? = nil
	for y = rows.KeepOutCells.Min.Y, rows.KeepOutCells.Max.Y do
		if solid(match, cx, y, cz) then
			lowest = y
			break
		end
	end
	local hangs = lowest ~= nil and math.abs(b.Max.Y - (lowest * B - B)) <= hang.TopSlack + EPS
	if not inCell or math.max(size.X, size.Z) / 2 > hang.MaxHalf + EPS or not hangs then
		fail(
			string.format(
				"%s does not hang inside column %d,%d (lowest %s)",
				name,
				cx,
				cz,
				tostring(lowest)
			)
		)
	end
end

local function clearInlay(match: any, rows: any, model: Model, b: Box, fail: (string) -> ())
	local skins = blockSkinZones(rows)
	for _, c in ArenaDecor.CoveredCells(model, b) do
		local floor = solid(match, c.X, 0, c.Z)
		local above = match:GetBlock(c.X, 1, c.Z)
		local aboveOk = above == nil
			or (not above.Placed and zoneOf(ArenaDecor.CellBox(c.X, 1, c.Z), skins) ~= nil)
		if not floor or floor.Type == "Bed" or not aboveOk then
			fail(string.format("%s covers cell %d,%d", model.Name, c.X, c.Z))
			return
		end
	end
end

local function clearWall(match: any, rows: any, b: Box, name: string, fail: (string) -> ())
	local f = ArenaDecor.WallFace(b, rows)
	if not f then
		fail(name .. " is on no wall face")
		return
	end
	local n = math.round((f.At - f.Into * HALF) / B)
	local lat = if f.Axis == "X" then (b.Min.Z + b.Max.Z) / 2 else (b.Min.X + b.Max.X) / 2
	local l = math.floor((lat + HALF) / B)
	local y = math.floor(((b.Min.Y + b.Max.Y) / 2) / B) + 1
	local record = if f.Axis == "X" then solid(match, n, y, l) else solid(match, l, y, n)
	if not record or not WALL_BLOCKS[record.Type] then
		fail(name .. " has no Brick or Quartz behind it")
	end
end

local function clearSkin(match: any, rows: any, b: Box, name: string, fail: (string) -> ())
	local zone = zoneOf(b, blockSkinZones(rows))
	if not zone then
		fail(name .. " is in no BlockSkin zone")
		return
	end
	local lo, hi = ArenaDecor.CellRange(zone)
	local furniture: Box? = nil
	for x = lo.X, hi.X do
		for y = math.max(lo.Y, 1), hi.Y do
			for z = lo.Z, hi.Z do
				local cell = ArenaDecor.CellBox(x, y, z)
				if solid(match, x, y, z) and ArenaDecor.Inside(cell, zone, SLACK) then
					furniture = unionOf(furniture, cell)
				end
			end
		end
	end
	local grow = Vector3.one * SKIN_GROW
	if
		not furniture
		or not ArenaDecor.Inside(furniture, b, EPS)
		or not ArenaDecor.Inside(b, { Min = furniture.Min - grow, Max = furniture.Max + grow }, EPS)
	then
		fail(name .. " does not enclose its furniture within " .. SKIN_GROW)
	end
end

local function clearCheck(match: any, decor: Model): ClearResult
	local rows = MapRows.DecorRows(match.Mode.Id, MapRows.VariantOf(match)) -- Release 4 Wave B: the match's own rows
	local frame = ArenaDecor.Frame(match)
	local origin: Vector3 = match.Arena.OriginCell
	local fails: { string } = {}
	local failed = 0
	local function fail(text: string)
		failed += 1
		if #fails < SHOWN then
			table.insert(fails, text)
		end
	end
	local cells = rows.KeepOutCells
	local outside = 0
	local lowest = math.huge
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		local c = record.Cell - origin
		if c:Min(cells.Min) ~= cells.Min or c:Max(cells.Max) ~= cells.Max then
			outside += 1
		end
		if not record.Placed then
			lowest = math.min(lowest, c.Y)
		end
	end)
	local slab: number? = nil
	if outside > 0 then
		fail(outside .. " blocks outside the keep-out box")
	end
	local keepOut = ArenaDecor.KeepOut(rows, rows.Margin or ROWS.Margin)
	local build = ArenaDecor.KeepOut(rows, 0)
	local reserved = reservedCells(match)
	local inBuild = { count = 0, maxHalf = 0 }
	for _, model in decorModels(decor) do
		local class = model:GetAttribute(CLASS_ATTRIBUTE)
		local b = ArenaDecor.ModelBox(model, frame)
		local name = model.Name
		if class == "Backdrop" then
			if ArenaDecor.Overlaps(b, keepOut) then
				fail(name .. " (Backdrop) is inside the keep-out box")
			end
		elseif class == "Underside" then
			clearUnderside(match, rows, b, name, fail)
			if match.Mode.Id == SLAB_MODE and isIsle(model) and lowest < math.huge then
				-- the Slab's top against the bottom of the lowest map blocks (cell y fills 3y - 3..3y)
				local off = b.Max.Y - (lowest * B - B)
				slab = off
				if math.abs(off) > EPS then
					fail(string.format("%s top is %.3f off the map's bottom", name, off))
				end
			end
			if ArenaDecor.Overlaps(b, build) then
				local size = b.Max - b.Min
				inBuild.count += 1
				inBuild.maxHalf = math.max(inBuild.maxHalf, math.max(size.X, size.Z) / 2)
			end
		elseif class == "Inlay" then
			clearInlay(match, rows, model, b, fail)
		elseif class == "CellSkin" then
			local cx = math.round((b.Min.X + b.Max.X) / 2 / B)
			local cz = math.round((b.Min.Z + b.Max.Z) / 2 / B)
			if
				not solid(match, cx, 0, cz)
				or match:GetBlock(cx, 1, cz)
				or reserved[cx .. "," .. cz]
			then
				fail(string.format("%s's cell %d,%d is not open ground", name, cx, cz))
			end
		elseif class == "WallSkin" then
			clearWall(match, rows, b, name, fail)
		elseif
			class == "BlockSkin"
			and string.sub(ArenaDecor.KeyOf(model), 1, #SKIN_PREFIX) == SKIN_PREFIX
		then
			clearSkin(match, rows, b, name, fail)
		end
	end
	local floorBox = rows.FloorCellBox
	if floorBox and match.Data.FloorCells then
		local boxes: { Box } = {}
		for _, part in decorParts(decor) do
			table.insert(boxes, ArenaDecor.PartBox(part, frame))
		end
		local met = 0
		for _, c in match.Data.FloorCells do
			local i = floorBox.Inset
			local cellBox = {
				Min = Vector3.new(c.X * B - i, floorBox.Low, c.Z * B - i),
				Max = Vector3.new(c.X * B + i, floorBox.High, c.Z * B + i),
			}
			for _, pb in boxes do
				if ArenaDecor.Overlaps(pb, cellBox) then
					met += 1
					break
				end
			end
		end
		if met > 0 then
			fail(met .. " floor cells meet decor")
		end
	end
	return { pass = failed == 0, fails = fails, inBuild = inBuild, slab = slab }
end

-- The planted probes, once per mode on a live map; each must fail Clear. Both are removed before returning.
local function clearControl(match: any, decor: Model)
	local modeId: string = match.Mode.Id
	if clearControls[modeId] ~= nil then
		return
	end
	if modeId == SLAB_MODE then
		-- control: the Slab lowered SLAB_CONTROL_DROP studs must fail; it is put back before returning
		local slab: Model? = nil
		for _, model in decorModels(decor) do
			if isIsle(model) and model:GetAttribute(CLASS_ATTRIBUTE) == "Underside" then
				slab = model
			end
		end
		if slab then
			local pivot = slab:GetPivot()
			slab:PivotTo(pivot - Vector3.new(0, SLAB_CONTROL_DROP, 0))
			local ok, result = pcall(clearCheck, match, decor)
			slab:PivotTo(pivot)
			clearControls[modeId] = ok and not result.pass
		end
		return
	elseif modeId ~= "MurderMystery" and modeId ~= "BedWars" then
		return
	end
	local frame = ArenaDecor.Frame(match)
	local holder: Instance
	local probe = Instance.new("Part")
	probe.Name = PROBE_NAME
	probe.Size = PROBE_SIZE
	probe.Anchored = true
	probe.CanCollide = false
	probe.CanQuery = false
	probe.CanTouch = false
	if modeId == "MurderMystery" then
		local c = match.Data.FloorCells[1]
		probe.CFrame = frame * CFrame.new(c.X * B, 2 * B - HALF, c.Z * B) -- the first floor cell, y 2
		holder = probe
	else
		local model = Instance.new("Model")
		model.Name = PROBE_NAME
		model:SetAttribute(CLASS_ATTRIBUTE, "Backdrop")
		probe.CFrame = frame * CFrame.new(0, PROBE_RISE, 0)
		probe.Parent = model
		holder = model
	end
	holder.Parent = decor
	local ok, result = pcall(clearCheck, match, decor)
	holder:Destroy()
	clearControls[modeId] = ok and not result.pass
end

local function clearMark()
	local modes: { [string]: boolean } = {}
	local bad: { string } = {}
	local inBuild: { string } = {}
	for _, rec in starts do
		local clear = rec.Clear
		if rec.Decor and clear then
			if clear.pass then
				modes[rec.Mode] = true
			elseif #bad < SHOWN then
				table.insert(bad, rec.Mode .. ": " .. table.concat(clear.fails, "; "))
			end
			if clear.inBuild.count > 0 and rec.Mode == "BedWars" then
				table.insert(
					inBuild,
					string.format("%d (max half %.2f)", clear.inBuild.count, clear.inBuild.maxHalf)
				)
			end
		end
	end
	local missing: { string } = {}
	for modeId in ROWS.Modes do
		if not modes[modeId] then
			table.insert(missing, modeId)
		end
	end
	local controls = clearControls.MurderMystery == true
		and clearControls.BedWars == true
		and clearControls[SLAB_MODE] == true
	judge(
		"Clear",
		#bad == 0 and #missing == 0 and controls,
		string.format(
			"failing [%s]; modes missing [%s]; probes failed MM %s BW %s, Slab control %s; "
				.. "Bed Wars Underside in build [%s]",
			table.concat(bad, " / "),
			table.concat(missing, ","),
			tostring(clearControls.MurderMystery),
			tostring(clearControls.BedWars),
			tostring(clearControls[SLAB_MODE]),
			table.concat(inBuild, ", ")
		)
	)
end

local function onStarted(e: { [string]: any })
	if not active then
		return
	end
	local match = e.match
	local ok, result = pcall(dressedEvidence, match)
	local rec: StartRecord = if ok
		then result
		else {
			MatchId = match.Id,
			Mode = match.Mode.Id,
			Teams = #match.TeamOrder,
			Override = false,
			Decor = false,
			Pass = false,
			Fails = { "evidence error" },
			Line = "evidence error: " .. tostring(result),
			-- Release 4 Wave B: the session's own pin, so an evidence error is never skipped as another
			-- variant's start (it always reaches dressedMark's failing list).
			Variant = liveVariantOf(match.Mode.Id),
		}
	table.insert(starts, rec)
	startsById[match.Id] = rec
	local decor = decorOf(match)
	if decor then
		task.spawn(function()
			local start = base0
			if rec.Mode == "BedWars" and #match.Players == PER_CHARACTER_PLAYERS and start then
				-- parts per extra character, once every character has spawned: Workspace less base0 and the arena
				task.wait(PER_CHARACTER_WAIT)
				local arena = ArenaDecor.CountParts(match.Arena.Folder)
				perCharacter = (ArenaDecor.FreshCount() - start - arena) / (#match.Players - 1)
			end
			local cleared, clear = pcall(clearCheck, match, decor)
			rec.Clear = if cleared
				then clear
				else {
					pass = false,
					fails = { "clear error: " .. tostring(clear) },
					inBuild = { count = 0, maxHalf = 0 },
				}
			if cleared and clear.pass then
				clearControl(match, decor)
			end
		end)
	end
end

-- ─── Inert ──────────────────────────────────────────────────────────────────

local function rayAt(part: BasePart, direction: Vector3, params: RaycastParams): RaycastResult?
	local origin = part.Position + direction.Unit * RAY_FROM
	return workspace:Raycast(origin, (part.Position - origin) * RAY_PAST, params)
end

-- A Wool block placed on a flower's cell through VoxelService.Request, then broken; the flower is unchanged.
local function woolOnFlower(match: any, decor: Model): (boolean, string)
	local b = firstBot(match)
	if not b then
		return false, "no bot"
	end
	local frame = ArenaDecor.Frame(match)
	local flower: Model? = nil
	local cx, cz = 0, 0
	for _, model in decorModels(decor) do
		if model:GetAttribute(CLASS_ATTRIBUTE) == "CellSkin" then
			local box = ArenaDecor.ModelBox(model, frame)
			local x = math.round((box.Min.X + box.Max.X) / 2 / B)
			local z = math.round((box.Min.Z + box.Max.Z) / 2 / B)
			if solid(match, x, 0, z) and not match:GetBlock(x, 1, z) then
				flower, cx, cz = model, x, z
				break
			end
		end
	end
	if not flower then
		return false, "no flower on open ground"
	end
	local stand: Vector3? = nil
	for _, n in NEIGHBOURS do
		local x, z = cx + n.X, cz + n.Z
		if
			solid(match, x, 0, z)
			and not match:GetBlock(x, 1, z)
			and not match:GetBlock(x, 2, z)
		then
			stand = Vector3.new(x, 0, z)
			break
		end
	end
	if not stand then
		return false, "no ground beside the flower"
	end
	local function snapshot(): string
		local out: { string } = {}
		for _, part in decorParts(flower :: Model) do
			local p = part.Position
			table.insert(
				out,
				string.format("%.3f,%.3f,%.3f,%.2f", p.X, p.Y, p.Z, part.Transparency)
			)
		end
		return table.concat(out, "|")
	end
	local before = snapshot()
	local flowerBox = ArenaDecor.ModelBox(flower, frame)
	InventoryService.Give(b, WOOL_ID, WOOL_GIVEN)
	InventoryService.SelectKind(b, "Block")
	if not moveTo(b, match, stand.X, stand.Z) then
		return false, "bot has no character"
	end
	local placedOk, placeWhy =
		VoxelService.Request(b, "Place", Grid.Key(match:Cell(cx, 0, cz)), Vector3.yAxis)
	local placed = match:GetBlock(cx, 1, cz)
	if not placedOk or not placed or not placed.Placed then
		return false, "place refused: " .. placeWhy
	end
	-- The cell above the floor, reaching CellSkin.BottomSlack into the floor block: a flower may sit that far down.
	local cell = ArenaDecor.CellBox(cx, 1, cz)
	local reach = { Min = cell.Min - Vector3.new(0, ROWS.CellSkin.BottomSlack, 0), Max = cell.Max }
	local contains = ArenaDecor.Inside(flowerBox, reach, EPS)
	local key = Grid.Key(match:Cell(cx, 1, cz))
	VoxelService.Request(b, "BreakStart", key)
	task.wait(Items.BreakTime(placed.Type, InventoryService.GetSelected(b)) + BREAK_SLACK)
	local broke, breakWhy = VoxelService.Request(b, "Break", key)
	local how = "broken through Request"
	if not broke then
		match:RemoveBlock(cx, 1, cz)
		how = "Request refused the break (" .. breakWhy .. "), removed directly"
	end
	local same = snapshot() == before
	return contains and same,
		string.format(
			"wool on %s's cell %d,%d: placed, box contains the flower %s, %s, flower unchanged %s",
			flower.Name,
			cx,
			cz,
			tostring(contains),
			how,
			tostring(same)
		)
end

handlers.t124Inert = function(args)
	local match = currentMatch(args, { BedWars = true, MurderMystery = true })
	local decor = match and decorOf(match)
	if not match or not decor then
		return { ok = false, error = "no dressed Bed Wars or Murder Mystery playing" }
	end
	local modeId: string = match.Mode.Id
	if modeId == "BedWars" and #match.TeamOrder ~= 2 then
		return { ok = false, error = "Inert runs on Bed Wars at 2 teams" }
	end
	local parts = decorParts(decor)
	local sample: { BasePart } = {}
	for k = 1, math.min(RAYS, #parts) do
		table.insert(sample, parts[math.max(1, math.floor(#parts * k / RAYS))])
	end
	-- REVISION 2: Bed Wars' sample holds a Home top box and a Diag box (sample[1] stays the control's part)
	local islesSampled = 0
	if modeId == "BedWars" then
		local home = isleBy(decor, "%.Home$")
		local diag = isleBy(decor, "^Diag")
		local homeTop: BasePart? = nil
		for _, part in if home then home:GetChildren() else {} do
			if part:IsA("BasePart") and part:GetAttribute(ISLE_ROLE_ATTRIBUTE) == ISLE_TOP_ROLE then
				homeTop = part
			end
		end
		local diagBox = diag and diag:FindFirstChildWhichIsA("BasePart")
		if homeTop and diagBox and #sample >= 3 then
			sample[#sample - 1], sample[#sample] = homeTop, diagBox
			islesSampled = 2
		end
	end
	local params = RaycastParams.new() -- the default: every queryable part
	local rayHits, boxHits = 0, 0
	for i, part in sample do
		local result = rayAt(part, RAY_DIRECTIONS[(i - 1) % #RAY_DIRECTIONS + 1], params)
		if result and result.Instance:IsDescendantOf(decor) then
			rayHits += 1
		end
		for _, hit in workspace:GetPartBoundsInBox(part.CFrame, part.Size) do
			if hit:IsDescendantOf(decor) then
				boxHits += 1
			end
		end
	end
	-- control: one sampled part queryable, so some ray finds it; restored at once
	local target = sample[1]
	local found = false
	if target then
		target.CanQuery = true
		for _, direction in RAY_DIRECTIONS do
			local result = rayAt(target, direction, params)
			if result and result.Instance == target then
				found = true
				break
			end
		end
		target.CanQuery = false
	end
	local woolOk, woolLine = true, ""
	if modeId == "BedWars" then
		woolOk, woolLine = woolOnFlower(match, decor)
	end
	local ok = #sample > 0
		and rayHits == 0
		and boxHits == 0
		and found
		and woolOk
		and (modeId ~= "BedWars" or islesSampled == 2)
	local line = string.format(
		"%s: %d rays and boxes (isle boxes %d), decor hit by rays %d and boxes %d, queryable control found %s. %s",
		modeId,
		#sample,
		islesSampled,
		rayHits,
		boxHits,
		tostring(found),
		woolLine
	)
	inert[modeId] = { ok = ok, line = line }
	local both = inert.BedWars ~= nil
		and inert.BedWars.ok
		and inert.MurderMystery ~= nil
		and inert.MurderMystery.ok
	judge(
		"Inert",
		both == true,
		(if inert.BedWars then inert.BedWars.line else "Bed Wars not run")
			.. " | "
			.. (if inert.MurderMystery then inert.MurderMystery.line else "Murder Mystery not run")
	)
	return { ok = ok, line = line, marks = tally() }
end

-- ─── PathSame ─────────────────────────────────────────────────────────────────

-- Frame-relative waypoints from PATH_FROM to PATH_TO, with BotNav's agent.
local function pathIn(match: any): (boolean, { Vector3 })
	local frame = ArenaDecor.Frame(match)
	local rise = Vector3.new(0, STAND_HEIGHT, 0)
	local path = PathfindingService:CreatePath({
		AgentRadius = Config.Bots.PathAgentRadius,
		AgentHeight = Config.Bots.PathAgentHeight,
		AgentCanJump = true,
	})
	local computed = pcall(function()
		path:ComputeAsync(
			match:WorldAt(PATH_FROM.X, 0, PATH_FROM.Z) + rise,
			match:WorldAt(PATH_TO.X, 0, PATH_TO.Z) + rise
		)
	end)
	if not computed or path.Status ~= Enum.PathStatus.Success then
		return false, {}
	end
	local out: { Vector3 } = {}
	for _, waypoint in path:GetWaypoints() do
		table.insert(out, frame:PointToObjectSpace(waypoint.Position))
	end
	return true, out
end

local function samePath(a: { Vector3 }, b: { Vector3 }): (boolean, number)
	if #a ~= #b then
		return false, math.huge
	end
	local worst = 0
	for i = 1, #a do
		worst = math.max(worst, (a[i] - b[i]).Magnitude)
	end
	return worst <= PATH_SLACK, worst
end

handlers.t124PathSame = function(args)
	local match = currentMatch(args, { MurderMystery = true })
	if not match or not decorOf(match) then
		return { ok = false, error = "no dressed Murder Mystery playing" }
	end
	local frame = ArenaDecor.Frame(match)
	local okA, a = pathIn(match)
	-- control: a solid door in the first doorway A crosses
	local door: Part? = nil
	for _, p in a do
		local c = Grid.ToCell(frame:PointToWorldSpace(p)) - match.Arena.OriginCell
		local onWall = math.abs(c.X) == DOOR_WALL or math.abs(c.Z) == DOOR_WALL
		if
			onWall
			and math.abs(c.X) <= DOOR_REACH
			and math.abs(c.Z) <= DOOR_REACH
			and not match:GetBlock(c.X, 1, c.Z)
		then
			local created = Instance.new("Part")
			created.Name = DOOR_NAME
			created.Size = DOOR_SIZE
			created.Anchored = true
			created.CFrame = CFrame.new(match:WorldAt(c.X, 2, c.Z))
			created.Parent = match.Arena.Folder
			door = created
			break
		end
	end
	local okDoor, withDoor = false, {}
	if door then
		okDoor, withDoor = pathIn(match)
		door:Destroy()
	end
	-- the bare twin, at A's own origin cell (R4-PATHSAME-TWIN): pathfinding differs by place, so the twin must take
	-- A's slot once A4's paced close has cleared it; anywhere else the reading is a harness fault, not a FAIL
	local originA: Vector3 = match.Arena.OriginCell
	local slotA: number = match.Arena.Id
	MatchService.Close(match)
	local freed = args.skipWait == true -- the control: no wait, so the twin takes the next free slot
		or waitFor(PATH_CLEAR_WAIT, function(): boolean
			if MatchService.IsClearing(match) then
				return false
			end
			for _, other in MatchService.ListMatches() do
				if other.Arena.Id == slotA then
					return false
				end
			end
			return true
		end)
	ArenaDecor._SetMaxDressed(0)
	local okB, b, bareDressed = false, {}, true
	local refused: string? = nil
	local ok, started = pcall(bot.start, {
		mode = "MurderMystery",
		bots = PATH_BOTS,
		brains = "idle",
		player = false,
	})
	local bare = ok and started.ok and MatchService.GetMatchById(started.matchId)
	if bare then
		if not freed or bare.Arena.OriginCell ~= originA then
			refused = string.format(
				"harness fault: the bare twin is at %s, not A's %s (slot %d%s)",
				tostring(bare.Arena.OriginCell),
				tostring(originA),
				slotA,
				if freed then "" else ", A's slot still clearing"
			)
		else
			bareDressed = decorOf(bare) ~= nil
			okB, b = pathIn(bare)
		end
		MatchService.Close(bare)
	end
	ArenaDecor._SetMaxDressed(nil)
	if refused then
		notes.PathSame = "REFUSED " .. refused -- not judge(): a refusal neither passes nor fails the mark
		return { ok = false, refused = refused, marks = tally() }
	end
	local same, worst = samePath(a, b)
	local doorSame = okDoor and samePath(withDoor, b)
	local pass = okA and okB and same and not bareDressed and door ~= nil and not doorSame
	local line = string.format(
		"A %s (%d waypoints), B %s (%d, bare %s), worst %.3f; door %s gives %d waypoints, differs from B %s",
		tostring(okA),
		#a,
		tostring(okB),
		#b,
		tostring(not bareDressed),
		worst,
		if door then "placed" else "not placed",
		#withDoor,
		tostring(not doorSame)
	)
	judge("PathSame", pass, line)
	return { ok = pass, line = line, marks = tally() }
end

-- ─── BedOut ───────────────────────────────────────────────────────────────────

local function named(name: string, patterns: { string }): boolean
	for _, pattern in patterns do
		if string.match(name, pattern) then
			return true
		end
	end
	return false
end

-- A team's reacting parts: (state string, cloths, cloths hidden, panes, panes dimmed).
local function teamDecor(decor: Model, team: any): (string, number, number, number, number)
	local rows = ROWS.BedOut
	local out: { string } = {}
	local cloths, hidden, panes, dimmed = 0, 0, 0, 0
	for _, suffix in { "", "Extra" } do
		local group = decor:FindFirstChild("Team" .. team.Index .. suffix)
		for _, d in if group then group:GetDescendants() else {} do
			if d:IsA("BasePart") then
				if named(d.Name, rows.HideNames) then
					cloths += 1
					hidden += if d.Transparency == 1 then 1 else 0
				elseif named(d.Name, rows.DimNames) then
					panes += 1
					local dim = d.Material == rows.DimMaterial
						and d.Color:ToHex() == rows.DimColor:ToHex()
					dimmed += if dim then 1 else 0
				else
					continue
				end
				table.insert(
					out,
					string.format(
						"%s:%.2f:%s:%s",
						d.Name,
						d.Transparency,
						d.Material.Name,
						d.Color:ToHex()
					)
				)
			end
		end
	end
	table.sort(out)
	return table.concat(out, "|"), cloths, hidden, panes, dimmed
end

-- Stands `p` on the cell beside `team`'s first bed cell, away from its spawn.
local function besideBed(match: any, p: any, team: any): any?
	local bed = bedOf(match, team.Name)
	local spawn = team.Data.SpawnCell
	if not bed or typeof(spawn) ~= "Vector3" then
		return nil
	end
	local at = bed.Cell - match.Arena.OriginCell
	local away = Vector3.new(at.X - spawn.X, 0, at.Z - spawn.Z)
	local step = if math.abs(away.X) >= math.abs(away.Z)
		then Vector3.new(math.sign(away.X), 0, 0)
		else Vector3.new(0, 0, math.sign(away.Z))
	if not moveTo(p, match, at.X + step.X, at.Z + step.Z) then
		return nil
	end
	return bed
end

local function reactedFully(decor: Model, team: any): (boolean, string)
	local _, cloths, hidden, panes, dimmed = teamDecor(decor, team)
	local flagged = decor:GetAttribute(string.format(ROWS.BedOut.Attribute, team.Name)) == true
	return cloths > 0 and hidden == cloths and dimmed == panes and flagged,
		string.format(
			"cloths %d/%d hidden, panes %d/%d dimmed, flag %s",
			hidden,
			cloths,
			dimmed,
			panes,
			tostring(flagged)
		)
end

handlers.t124BedOut = function(args)
	local match = currentMatch(args, { BedWars = true })
	local decor = match and decorOf(match)
	local p = testPlayer()
	local b = match and firstBot(match)
	if not match or not decor or not p or not b or MatchService.GetMatch(p) ~= match then
		return { ok = false, error = "no dressed Bed Wars playing with the player and a bot" }
	end
	local mine, theirs = match:GetTeam(p), match:GetTeam(b)
	if
		not mine
		or not theirs
		or mine == theirs
		or not mine.Data.BedAlive
		or not theirs.Data.BedAlive
	then
		return { ok = false, error = "needs two teams with both beds standing" }
	end
	local theirsBefore = teamDecor(decor, theirs)
	-- control: react off, the bot team's bed breaks first (the player's break, run here: a transport); nothing changes
	ArenaDecor._SetReact(false)
	local bed = besideBed(match, p, theirs)
	if bed then
		VoxelService.Request(p, "BreakStart", bed.Key)
		task.wait(Items.BreakTime(bed.Type, InventoryService.GetSelected(p)) + BREAK_SLACK)
		VoxelService.Request(p, "Break", bed.Key)
	end
	local controlBroke = theirs.Data.BedAlive == false
	task.wait(REACT_SECONDS)
	local controlState = teamDecor(decor, theirs)
	local controlFlag = decor:GetAttribute(string.format(ROWS.BedOut.Attribute, theirs.Name))
	local controlQuiet = controlState == theirsBefore and controlFlag == nil
	ArenaDecor._SetReact(nil)
	-- the mark: the bot breaks the player's team's bed through its own BreakBed command
	local atEvent: boolean? = nil
	local disconnect = MatchEvents.Connect("BedDestroyed", function(e)
		if e.match == match and e.team == mine.Name then
			atEvent = (reactedFully(decor, mine)) -- ArenaDecor's listener ran first: it connected at boot
		end
	end)
	local reached = besideBed(match, b, mine) ~= nil
	BotService.SetCommand(b, { Kind = "BreakBed", Team = mine.Name, Direct = false })
	local broke = waitFor(BED_WAIT, function()
		return mine.Data.BedAlive == false
	end)
	BotService.SetCommand(b, { Kind = "Idle" })
	local reacted = broke
		and waitFor(REACT_SECONDS, function()
			return (reactedFully(decor, mine))
		end)
	disconnect()
	local _, state = reactedFully(decor, mine)
	local othersSame = teamDecor(decor, theirs) == controlState
	local ok = controlBroke and controlQuiet and reached and broke and reacted and othersSame
	local line = string.format(
		"control (react off): %s bed broke %s, unchanged %s; %s bed broken by the bot %s, at the event %s, "
			.. "within %ds %s (%s); %s unchanged %s",
		theirs.Name,
		tostring(controlBroke),
		tostring(controlQuiet),
		mine.Name,
		tostring(broke),
		tostring(atEvent),
		REACT_SECONDS,
		tostring(reacted),
		state,
		theirs.Name,
		tostring(othersSame)
	)
	judge("BedOut", ok, line)
	return { ok = ok, line = line, marks = tally() }
end

-- ─── Shed ─────────────────────────────────────────────────────────────────────

handlers.t124Shed = function(args)
	local match = currentMatch(args, { BedWars = true })
	local decor = match and decorOf(match)
	if
		not match
		or not decor
		or decor:GetAttribute("DecorTier") ~= "Full"
		or #match.TeamOrder ~= 2
	then
		return { ok = false, error = "needs a Bed Wars at 2 teams dressed Full" }
	end
	local _, info = ArenaDecor.Set("BedWars", MapRows.VariantOf(match)) -- the dressed set (Release 4 Wave B)
	local core: { [string]: boolean } = {}
	for _, g in if info then info.Groups else {} do
		if g.Tier == "Core" then
			core[g.Name] = true
		end
	end
	local function shedList(): { string }
		local value = decor:GetAttribute(ROWS.ShedAttribute)
		return if type(value) == "string" and value ~= "" then string.split(value, ",") else {}
	end
	-- control: shed off under pressure, so nothing goes and the mark's assertion fails
	ArenaDecor._SetShed(false)
	ArenaDecor._SetCeiling(ArenaDecor.LiveParts() - 1)
	task.wait(SHED_SECONDS)
	local controlShed = #shedList()
	ArenaDecor._SetCeiling(nil)
	ArenaDecor._SetShed(nil)
	-- one part over: an Extra group goes first, no Core group, and the count is back under
	local pressure = ArenaDecor.LiveParts() - 1
	ArenaDecor._SetCeiling(pressure)
	task.wait(SHED_SECONDS)
	local first = shedList()
	local coreGone = 0
	for _, name in first do
		coreGone += if core[name] then 1 else 0
	end
	local live1 = ArenaDecor.LiveParts()
	-- ceiling 0: every group goes and the counter equals a fresh count
	ArenaDecor._SetCeiling(0)
	task.wait(SHED_SECONDS)
	local all = shedList()
	local left = ArenaDecor.CountParts(decor)
	local live2, fresh = ArenaDecor.LiveParts(), ArenaDecor.FreshCount()
	ArenaDecor._SetCeiling(nil)
	local groups = string.split(tostring(decor:GetAttribute("DecorGroups") or ""), ",")
	local ok = controlShed == 0
		and first[1] == "AlwaysExtra"
		and coreGone == 0
		and live1 <= pressure
		and #all == #groups
		and left == 0
		and live2 == fresh
	local line = string.format(
		"control (shed off) shed %d; at ceiling %d shed [%s] (Core %d), live %d; at 0 shed %d of %d groups, "
			.. "%d parts left, live %d vs fresh %d",
		controlShed,
		pressure,
		table.concat(first, ","),
		coreGone,
		live1,
		#all,
		#groups,
		left,
		live2,
		fresh
	)
	judge("Shed", ok, line)
	return { ok = ok, line = line, marks = tally() }
end

-- ─── Budget ───────────────────────────────────────────────────────────────────

-- One real start under `apply`'s override, stopped at once; every override is restored after.
local function budgetStart(apply: () -> ()): StartRecord?
	apply()
	local ok, started = pcall(bot.start, { mode = BUDGET_MODE, bots = 1, brains = "idle" })
	local rec: StartRecord? = nil
	if ok and started.ok then
		local id: number = started.matchId
		waitFor(START_WAIT, function()
			return startsById[id] ~= nil
		end)
		rec = startsById[id]
		local match = MatchService.GetMatchById(id)
		if match then
			MatchService.Close(match)
		end
	end
	restoreOverrides()
	return rec
end

handlers.t124Budget = function()
	if not active then
		return { ok = false, error = "t124Begin first" }
	end
	local cases: { string } = {}
	local good = 0
	for _, c in BUDGET_CASES do
		local tier, _, need = ArenaDecor.Admit(
			c.live,
			BUDGET_INFO,
			BUDGET_TEAMS,
			ROWS.PartCeiling,
			BUDGET_HEADROOM,
			c.coreFallback ~= false,
			c.reclaim or 0
		)
		local right = tier == c.expect and (c.need == nil or need == c.need)
		good += if right then 1 else 0
		table.insert(
			cases,
			string.format(
				"%d -> %s need %d %s",
				c.live,
				tier,
				need,
				if right then "ok" else "WRONG"
			)
		)
	end
	local controlTier = ArenaDecor.Admit(
		BUDGET_CONTROL_LIVE,
		BUDGET_INFO,
		BUDGET_TEAMS,
		ROWS.PartCeiling,
		BUDGET_HEADROOM,
		true,
		0
	)
	local zero = budgetStart(function()
		ArenaDecor._SetCeiling(0)
	end)
	local counted = budgetStart(function()
		ArenaDecor._SetMaxDressed(0)
	end)
	local restored = budgetStart(function() end)
	ArenaDecor._SetMaxTraining(0)
	local training, why = startTraining()
	local trainingRec: StartRecord? = nil
	if training then
		local id: number = training.Id
		waitFor(START_WAIT, function()
			return startsById[id] ~= nil
		end)
		trainingRec = startsById[id]
		MatchService.Close(training)
	end
	ArenaDecor._SetMaxTraining(nil)
	local zeroOk = zero ~= nil and not zero.Decor and zero.Skipped == "budget"
	local countOk = counted ~= nil and not counted.Decor and counted.Skipped == "count"
	local restoredOk = restored ~= nil and restored.Pass
	local trainingOk = trainingRec ~= nil
		and not trainingRec.Decor
		and trainingRec.Skipped == "count"
	local ok = good == #BUDGET_CASES
		and controlTier == "none"
		and zeroOk
		and countOk
		and restoredOk
		and trainingOk
	local line = string.format(
		"pure %d/%d [%s]; control %d -> %s; ceiling 0 %s; max 0 %s; restored %s; Training at max 0 %s",
		good,
		#BUDGET_CASES,
		table.concat(cases, ", "),
		BUDGET_CONTROL_LIVE,
		controlTier,
		if zero then zero.Line else "no start",
		if counted then counted.Line else "no start",
		if restored then restored.Line else "no start",
		if trainingRec then trainingRec.Line else tostring(why)
	)
	judge("Budget", ok, line)
	return { ok = ok, line = line, marks = tally() }
end

-- ─── Close ────────────────────────────────────────────────────────────────────

local function closeState(): (boolean, string)
	local left = decorsLeft()
	local dressedCount = 0
	for _ in ArenaDecor.Report().dressed do
		dressedCount += 1
	end
	local live, fresh = ArenaDecor.LiveParts(), ArenaDecor.FreshCount()
	local changed: { string } = {}
	local source = store()
	local storeB = ServerStorage:FindFirstChild(Config.MapFit.DecorStore)
	for modeId, base in baseline do
		-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): a "B:" key is a set of the B store
		local fromB = string.sub(modeId, 1, 2) == "B:"
		local from = if fromB then storeB else source
		local set = from and from:FindFirstChild(if fromB then string.sub(modeId, 3) else modeId)
		local parts, hash = 0, 0
		if set then
			parts, hash = hashSet(set)
		end
		if parts ~= base.parts or hash ~= base.hash then
			table.insert(changed, modeId)
		end
	end
	local ok = #left == 0
		and dressedCount == 0
		and live == fresh
		and #changed == 0
		and next(baseline) ~= nil
	return ok,
		string.format(
			"Decor left %d, dressed %d, live %d vs fresh %d, sets changed [%s]",
			#left,
			dressedCount,
			live,
			fresh,
			table.concat(changed, ",")
		)
end

handlers.t124Close = function()
	pcall(bot.reset, {})
	for _, match in ownMatches do
		if match.State ~= "Closed" then
			MatchService.Close(match)
		end
	end
	table.clear(ownMatches)
	waitFor(Config.EndScreenTime + 2, function()
		return #decorsLeft() == 0
	end)
	task.wait(POLL) -- deferred counter events
	-- control: a stray Model named Decor under Workspace.Arenas
	local root = workspace:FindFirstChild("Arenas")
	local made: Folder? = nil
	if not root then
		local created = Instance.new("Folder")
		created.Name = "Arenas"
		created.Parent = workspace
		made, root = created, created
	end
	local stray = Instance.new("Model")
	stray.Name = FOLDER
	stray.Parent = root
	local controlPassed = closeState()
	stray:Destroy()
	if made then
		made:Destroy()
	end
	local ok, line = closeState()
	line ..= "; stray Decor control " .. (if controlPassed
		then "PASSED (wrong)"
		else "failed as it must")
	judge("Close", ok and not controlPassed, line)
	return { ok = ok, line = line, marks = tally() }
end

-- ─── Run commands ────────────────────────────────────────────────────────────────

handlers.t124Begin = function()
	active = true
	for _, t in { starts, startsById, passed, notes, clearControls, inert, baseline } :: { any } do
		table.clear(t)
	end
	perCharacter = nil
	restoreOverrides()
	base0 = if #liveArenas() == 0 then ArenaDecor.FreshCount() else nil
	-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.1): the variant this session proves, read once here.
	sessionVariant = if MapRows.On() then "B" else "A"
	local merge = Config.MapFit.Merge
	sessionBedWarsB = sessionVariant == "B" and merge.Enabled and merge.Modes.BedWars == true
	local source = store()
	for modeId in ROWS.Modes do
		local set = source and source:FindFirstChild(modeId)
		if set then
			local parts, hash = hashSet(set)
			baseline[modeId] = { parts = parts, hash = hash }
		end
	end
	local storeB = ServerStorage:FindFirstChild(Config.MapFit.DecorStore)
	for _, modeId in MapRows.StoreModes() do
		local set = storeB and storeB:FindFirstChild(modeId)
		if set then
			local parts, hash = hashSet(set)
			baseline["B:" .. modeId] = { parts = parts, hash = hash }
		end
	end
	local sets = setsMark()
	local report = ArenaDecor.Report()
	return {
		ok = true,
		marks = tally(),
		sets = sets,
		base0 = base0,
		liveParts = report.liveParts,
		store = report.store,
		setRows = report.sets,
		variant = sessionVariant,
		bedWarsB = sessionBedWarsB,
	}
end

handlers.t124Start = function(args)
	if not active then
		return { ok = false, error = "t124Begin first" }
	end
	if args.allowOthers ~= true then
		waitFor(Config.EndScreenTime + 2, function()
			return #liveArenas() == 0
		end)
		local names = liveArenas()
		if #names > 0 then
			return { ok = false, error = "busy:" .. table.concat(names, ",") }
		end
	end
	local result: { [string]: any }
	if args.mode == "Training" then
		local match, why = startTraining()
		if not match then
			return { ok = false, error = why }
		end
		result = { ok = true, matchId = match.Id }
	else
		result = bot.start(args)
		if not result.ok then
			return result
		end
	end
	local id: number = result.matchId
	waitFor(START_WAIT, function()
		local rec = startsById[id]
		return rec ~= nil and (not rec.Decor or rec.Clear ~= nil)
	end)
	local rec = startsById[id]
	local clear = rec and rec.Clear
	result.dressed = if rec then rec.Line else "no MatchStarted evidence"
	result.clear = if clear
		then (if clear.pass then "ok" else table.concat(clear.fails, "; "))
		else nil
	return result
end

handlers.t124Report = function()
	dressedMark()
	clearMark()
	local lines: { string } = {}
	for _, rec in starts do
		local clear = rec.Clear
		local tail = if clear
			then " | clear " .. (if clear.pass then "ok" else table.concat(clear.fails, "; "))
			else ""
		if clear and clear.slab then
			tail ..= string.format(" | slab top off the map's bottom %.3f", clear.slab)
		end
		table.insert(lines, rec.Line .. tail)
	end
	local marks = tally()
	return {
		ok = true,
		marks = marks,
		server = evidence.C124Server, -- the row tally() left in MetaHarness's shared evidence store
		notes = notes,
		starts = lines,
		base0 = base0,
		perCharacter = perCharacter,
		report = ArenaDecor.Report(),
	}
end

handlers.t124End = function()
	restoreOverrides()
	dressedMark()
	clearMark()
	local scratch = script.Parent:FindFirstChild(SCRATCH_NAME)
	if scratch then
		scratch:Destroy()
	end
	active = false
	return { ok = true, marks = tally(), notes = notes }
end

-- ─── Check and entry ────────────────────────────────────────────────────────────────

local CHECKS: { [string]: () -> Check } = {}

CHECKS.C124 = function(): Check
	if active then
		dressedMark()
		clearMark()
	end
	local n = tally()
	local parts: { string } = {}
	for _, name in MARKS do
		table.insert(parts, name .. ": " .. (notes[name] or "not run"))
	end
	return {
		pass = n == #MARKS,
		evidence = string.format("ArenaMarks %d of %d | %s", n, #MARKS, table.concat(parts, " | ")),
	}
end

function ArenaHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"ArenaHarness runs in Studio only"
	)
	evidence = deps.Evidence
	mark = deps.Mark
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
	bot = BotHarness.Extend({ checkIds = CHECK_IDS, checks = wrapped, handlers = handlers })
	MatchEvents.Connect("MatchStarted", onStarted)
	script.Parent:SetAttribute(MARKS_ATTRIBUTE, 0)
end

return ArenaHarness
