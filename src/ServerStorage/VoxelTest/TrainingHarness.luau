--!strict
--[[
	TrainingHarness (Studio only)
	=============================
	C63-C103, the Training arena's checks, the camera's and the UI motion's, added to BotHarness the way MetaHarness adds its own. Loaded by MetaHarness
	only with Theme.Polish.Enabled. The client's half is Controllers.TrainingProbe. Long drives run in the background:
	tRun { drive = name } starts one, tPoll says how far it has got.

	  C63 entry and refusals     C64 the economy      C65 all items, each used for what it is for
	  C66 the class trial        C67 the dummies      C68 the DPS meter
	  C69 a clean exit           C70 the panel
	  C71 Sharp Start and a chosen sword              C72 the block limit
	  C73 the selected item after a death             C74 a start that throws
	  C75 the camera in every mode                    C76 a held place button and a turn
	  C77 Training's third-person view                C78 the wheel in first person
	  C79 the crosshair and the arrow                 C80 the gate, walked to
	  C81 the sword's rest and swing                  C82 the hub's zoom with something behind the player
	  C83 the mouse in every menu                     C84 one latch on a chest
	  C85 the hand through a swing                    C86 a roll that lands in a match
	  C87 the bow's input                             C88 the bow's authority
	  C89 an arrow's flight, C89b Murder Mystery's rules through one
	  C90 what a draw changes, put back               C91 a detective bot's aim
	  C92 a stale yes from the server                 C93 focus lost mid-draw
	  C94 panels' motion and state, by every path     C95 a closing panel is dead
	  C96 hover: on, off, every way out               C97 a list's pop, and what interrupts it
	  C98 banners, and the feed                       C99 fills
	  C100 reduced motion                             C101 leaks and idle cost
	  C102 a press on the tab already chosen          C103 a scroll in the underline's slide

	Every server step goes through the function behind the real remote or prompt (TrainingService's handlers,
	CombatService.Attack, VoxelService.Request, ShopService.Purchase), the ones bots use. tPatch breaks one rule for
	a session, so a check can be seen to fail: that is its control.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BowFlight = require(Shared:WaitForChild("BowFlight"))
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local SkinLayout = require(Shared:WaitForChild("SkinLayout"))

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local Participant = require(Server:WaitForChild("Participant"))
local RateLimiter = require(Server:WaitForChild("RateLimiter"))
local BotService = require(Services:WaitForChild("BotService"))
local BowService = require(Services:WaitForChild("BowService"))
local Blocks = require(Shared:WaitForChild("Blocks"))
local BlockCube = require(Shared:WaitForChild("BlockCube"))
local CombatService = require(Services:WaitForChild("CombatService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local LobbyService = require(Services:WaitForChild("LobbyService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local StatsService = require(Services:WaitForChild("StatsService"))
local TrainingService = require(Services:WaitForChild("TrainingService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local Modes = Server:WaitForChild("Modes")
local Mode = require(Modes:WaitForChild("Training"))
local SkyWars = require(Modes:WaitForChild("SkyWars"))
local BotHarness = require(script.Parent:WaitForChild("BotHarness"))

local T = Config.Training
local ARENA = T.Arena
local META = Config.Meta
local GAPS = META.Remote.Gaps
local ARMOR_PIN = table.clone(Config.ArmorLevels) -- what the row said at load, so a control can move the live one
local INVULNERABLE_SLACK = 0.05 -- seconds past a victim's melee immunity (invulnerableWait)
local LETHAL = 100000
local STAND_OFF = 7 -- studs from a target, inside reach
local TOOL_BLOCK = { Pickaxe = "Clay", Axe = "Wood", Shears = "Wool", Shovel = "Dirt" }
local CHECK_IDS = {
	"C63",
	"C64",
	"C65",
	"C66",
	"C67",
	"C68",
	"C69",
	"C70",
	"C71",
	"C72",
	"C73",
	"C74",
	"C75",
	"C76",
	"C77",
	"C78",
	"C79",
	"C80",
	"C81",
	"C82",
	"C83",
	"C84",
	"C85",
	"C86",
	"C87",
	"C88",
	"C89",
	"C89b",
	"C90",
	"C91",
	"C92",
	"C93",
	"C94",
	"C95",
	"C96",
	"C97",
	"C98",
	"C99",
	"C100",
	"C101",
	"C102",
	"C103",
}
local TEST_CELL = Vector3.new(2, 0, 0) -- a floor cell with air above it, away from everything
local SETTLE = 0.4 -- for a new life's hotbar and held item to land
local DIAMOND = "DiamondSword"
local PICK = "IronPickaxe"
local ACTION_GAP = 0.08 -- inside MaxBlockActionsPerSecond
local LIMIT_Z = 3 -- a floor row clear of the posts, within reach of the spawn
local LIMIT_CELLS = { -2, 0, 2 } -- what the lowered limit leaves room for
local LIMIT_FREE_X = -1
local LIMIT_NEXT_X = 1
local LIMIT_REAL_X = 4
local LIMIT_BURST = 20
local LIMIT_SAMPLES = 20
local LIMIT_FILL_Y = 10 -- high enough to stay out of the way of the floor row
local LIMIT_FILL_RADIUS = 12
local LIMIT_FILL_BATCH = 100
local TRIAL_PHASES = { early = "C74Early", late = "C74Late", left = "C74Left" }
local WALK_MIN = 3 -- studs in a second, for "can walk"
local HUB_NEAR = 60 -- studs from the hub's spawn
local ModeAny: any = Mode -- the checks swap its functions and put them back
local CAMERA_MODES =
	{ "BedWars", "SkyWars", "Duels", "TNTRun", "Spleef", "MurderMystery", "Training" }
local HUB_ZOOM_SLACK = 1 -- studs; the camera's own pop-in near a wall can take this much
local FLAT_DEG = { 50, 65 } -- how far the flat is off the eye line
local HANDLE_X, HANDLE_Y = { 0.35, 0.6 }, { -0.7, -0.6 } -- where the handle leaves the hand, as ratios to depth
local TIP_X, TIP_Y = { 0.55, 0.8 }, { 0.3, 0.6 }
local SCREEN_TOP = 0.7 -- FOV 70, as a ratio to depth
local ASPECTS = { 1.43, 1.78 } -- the player's window, and a wide one
local WALL_CONTACT = 0.87 -- studs from the camera to a wall the player stands flush against, measured in play
local FIST_SKIN_FROM = (2 + 5 / 16) / 8 -- where the fist's cell stops being sleeve, down the skin atlas
local BOW_LIMB_DEG = 25 -- how far a resting bow's limbs may lean off upright
local BOW_FIST_Y = { -0.75, -0.5 } -- only a piece of fist, at the bottom edge
local BOW_AIM_RADIUS = 0.15 -- how far the arrow's iron end may be from the crosshair at full draw, as a ratio to depth
local ROLL_ITEM = "Cape_Starter" -- a row the reveal can stage; the roll is only display, nothing is granted
local MENU_LOCKED = 5 -- pixels from the centre a locked mouse can read
local MENU_FREE = 100 -- pixels: the tool's mouse goes further than this and a free mouse goes with it
local MENU_LABELS = {
	"UpgradesPanel",
	"CratesPanel",
	"ClassesPanel",
	"ModePicker",
	"LockerPanel",
	"IndexPanel",
	"ShopPanel",
	"E_Classes",
	"E_Portal",
	"E_Shop",
	"E_Crates",
	"E_Upgrades",
	"E_Index",
	"E_Locker",
	"realE",
}
local MENU_WANTS = { -- a row's panel, where its label is not the panel's own name
	E_Classes = "ClassesPanel",
	E_Portal = "ModePicker",
	E_Shop = "ShopPanel",
	E_Crates = "CratesPanel",
	E_Upgrades = "UpgradesPanel",
	E_Index = "IndexPanel",
	E_Locker = "LockerPanel",
	realE = "LockerPanel",
}
local CHEST_FRONT_MAP = "rbxassetid://103259331205815"
local CHEST_SIDE_MAP = "rbxassetid://76709970532500"
local CHEST_OPEN_COLOR = Color3.fromRGB(80, 56, 30)
local SWING_MIN_FRAMES = 15
local SWING_RETURN_AFTER = 0.1 -- seconds from the click: the cut is meant to be fast, the way home is not
local SWING_MOVE_LIMIT = 0.25 -- studs in a frame on the way home: 0.18 at this Studio's 26 fps
local GATE_FLOOR = "YardFloor"
local GATE_OLD_POSITION = Vector3.new(32, 201.5, -45) -- for C80's control only
local GATE_OLD_FACING = Vector3.new(0, 0, 1)
local YARD_ENTRANCE_X = 41
local YARD_ENTRANCE_MIDDLE = Vector3.new(41, 0, -42)
local WALKWAY_EYES = {
	Vector3.new(32, 207, -20),
	Vector3.new(26, 207, -25),
	Vector3.new(20, 207, -30),
}
local WALK_SAMPLE_SECONDS = 0.1
local WALK_MAX_STEP = 6 -- studs between samples: more than the fastest sprint, far less than a teleport
local ZOOM_TOLERANCE = 0.25 -- studs: a chosen zoom, back in the open
local ZOOM_PULLED = 3 -- studs a wall must pull the camera in, for that leg to mean anything
local ZOOM_SPOT = CFrame.new(-2, 204.75, 58) -- in the hub, open air behind a camera looking along -Z
-- C80 and C82 in the town (architecture-town.md section 7), only while Workspace.Map's TownLayout is true.
local TOWN_ATTRIBUTE = "TownLayout" -- on Workspace.Map, HubDress its one writer
local TOWN_GATE_POSITION = Vector3.new(115, 201.5, -123) -- the gate in the yard across the river
local TOWN_GATE_FACING = Vector3.new(-1, 0, 0)
local TOWN_GATE_FLOOR = "YardGround" -- the town art's yard floor; YardFloor is dropped
local TOWN_GATE_OLD_POSITION = Vector3.new(72, 201.5, -110) -- C80's control: on the approach's sight lines
local TOWN_GATE_OLD_FACING = Vector3.new(0, 0, 1)
local TOWN_YARD_ENTRANCE_X = 81
local TOWN_YARD_ENTRANCE_MIDDLE = Vector3.new(81, 0, -110)
local TOWN_WALKWAY_EYES = {
	Vector3.new(58, 207, -107),
	Vector3.new(64, 207, -105),
	Vector3.new(70, 207, -107),
}
local TOWN_ENTRANCE_Z = { -114, -106 } -- C80's aim along the entrance, every 2 studs
local TOWN_ZOOM_SPOT = CFrame.new(-2, 204.75, 30) -- open plaza for 20 studs behind, the camera looking -Z
local ENTRANCE_Z = { -46, -38 }
local TEST_WALL = "C82TestWall"
local TEST_WALL_BEHIND = 2 -- studs behind the player, on the camera's side
local TEST_WALL_KINDS: { [string]: any } = {
	opaque = { size = Vector3.new(30, 30, 1) },
	glass = { size = Vector3.new(30, 30, 1), transparency = 0.5 },
	ghost = { size = Vector3.new(30, 30, 1), noCollide = true },
	truss = { size = Vector3.new(2, 30, 2), truss = true },
	post = { size = Vector3.new(1, 30, 1) },
}

type Check = { pass: boolean, evidence: string }

local TrainingHarness = {}

local handlers: { [string]: (args: { [string]: any }) -> { [string]: any } } = {}
local CHECKS: { [string]: () -> Check } = {}
local evidence: { [string]: any } = {}
local mark: () -> () = function() end
local originals: { [string]: any } = {}
local drive: { [string]: any } = {}
local started: { any } = {} -- every Training match, as it started
local log = {
	damage = {} :: { any },
	deaths = {} :: { any },
	actions = {} :: { any },
	ops = {} :: { any },
	results = {} :: { any },
}
local recording = true

local function player(): Player
	return Players:GetPlayers()[1]
end

local function result(pass: boolean, fmt: string, ...: any): Check
	return { pass = pass, evidence = string.format(fmt, ...) }
end

local function failList(fails: { string }): string
	return table.concat(fails, "; ")
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(0.05)
	end
	return test()
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end

-- Every path where two saved tables differ.
local function diff(a: any, b: any, path: string, out: { string })
	if type(a) == "table" and type(b) == "table" then
		for k, v in a do
			diff(v, b[k], path .. "." .. tostring(k), out)
		end
		for k, v in b do
			if a[k] == nil then
				table.insert(out, path .. "." .. tostring(k) .. " new " .. tostring(v))
			end
		end
	elseif a ~= b then
		table.insert(out, path .. " " .. tostring(a) .. " -> " .. tostring(b))
	end
end

local function saved(p: Player): any
	local session = StatsService._Test.Session(p)
	return { Profile = deepCopy(StatsService.Read(p)), Pending = deepCopy(session.Pending) }
end

local function ownMatch(p: Player): any
	local match = MatchService.GetMatch(p)
	return if match and match.Mode.Id == T.ModeId then match else nil
end

local function standAt(p: any, at: CFrame)
	local character = Participant.Character(p)
	local root = Participant.Root(p)
	if character and root then
		character:PivotTo(at)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

-- Stands him STAND_OFF studs off a world position, on the spawn's side.
local function standNear(p: Player, match: any, target: Vector3)
	local from = match.Data.Spawn.Position
	local flat = Vector3.new(from.X - target.X, 0, from.Z - target.Z)
	local dir = if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis
	local at = target + dir * STAND_OFF
	standAt(
		p,
		CFrame.lookAt(Vector3.new(at.X, from.Y, at.Z), Vector3.new(target.X, from.Y, target.Z))
	)
end

local function give(p: Player, id: string)
	task.wait(GAPS.Training_Give + 0.02)
	TrainingService.Give(p, id)
	task.wait(0.05)
	InventoryService.SelectItem(p, id)
end

local function dummyOf(match: any, tier: string): any
	for _, dummy in match.Data.Dummies do
		if dummy.Tier.Id == tier then
			return dummy
		end
	end
	return nil
end

local function waitUp(match: any, who: any, seconds: number?): boolean
	return waitFor(seconds or 6, function()
		return match:IsAlive(who) and Participant.Humanoid(who) ~= nil
	end)
end

-- Past a victim's melee immunity: Config.Gameplay.HitImmunity while the held knockback is on (Release 3 Wave 1), else
-- HitInvulnerability as before. Read at each wait, so a one-row write moves it.
local function invulnerableWait(): number
	local gameplay = Config.Gameplay
	local immunity = if gameplay.Enabled and gameplay.Knockback.Enabled
		then gameplay.HitImmunity
		else Config.HitInvulnerability
	return immunity + INVULNERABLE_SLACK
end

local function killDummy(p: Player, match: any, dummy: any): boolean
	waitUp(match, dummy.Bot)
	for _ = 1, 40 do
		if not match:IsAlive(dummy.Bot) then
			return true
		end
		local root = Participant.Root(dummy.Bot)
		if root then
			standNear(p, match, root.Position)
			CombatService.Attack(p, dummy.Bot)
		end
		task.wait(invulnerableWait())
	end
	return not match:IsAlive(dummy.Bot)
end

-- The hub's yard as the checks read it: the town's while Workspace.Map's TownLayout is true, else today's.
local function yardRows(): { [string]: any }
	local map = workspace:FindFirstChild("Map")
	if map and map:GetAttribute(TOWN_ATTRIBUTE) == true then
		return {
			GatePosition = TOWN_GATE_POSITION,
			GateFacing = TOWN_GATE_FACING,
			Floor = TOWN_GATE_FLOOR,
			OldPosition = TOWN_GATE_OLD_POSITION,
			OldFacing = TOWN_GATE_OLD_FACING,
			EntranceX = TOWN_YARD_ENTRANCE_X,
			EntranceMiddle = TOWN_YARD_ENTRANCE_MIDDLE,
			Eyes = TOWN_WALKWAY_EYES,
			EntranceZ = TOWN_ENTRANCE_Z,
			ZoomSpot = TOWN_ZOOM_SPOT,
		}
	end
	return {
		GatePosition = T.Gate.Position,
		GateFacing = T.Gate.Facing,
		Floor = GATE_FLOOR,
		OldPosition = GATE_OLD_POSITION,
		OldFacing = GATE_OLD_FACING,
		EntranceX = YARD_ENTRANCE_X,
		EntranceMiddle = YARD_ENTRANCE_MIDDLE,
		Eyes = WALKWAY_EYES,
		EntranceZ = ENTRANCE_Z,
		ZoomSpot = ZOOM_SPOT,
	}
end

local function stage(args: { [string]: any }): { [string]: any }
	local p = player()
	if args.reset ~= false then
		TrainingService.ResetDebug()
	end
	local yard = yardRows()
	local spot = yard.GatePosition
		+ Vector3.new(yard.GateFacing.X, 0, yard.GateFacing.Z).Unit * (args.far and 60 or 8)
		+ Vector3.new(0, 3.5, 0)
	standAt(p, CFrame.new(spot))
	return { ok = true, at = tostring(spot) }
end

-- ─── Controls ──────────────────────────────────────────────────────────────

local PATCHES: { [string]: { On: () -> (), Off: () -> () } } = {}
local function patchField(name: string, tbl: any, key: string, value: any)
	PATCHES[name] = {
		On = function()
			originals[name] = tbl[key]
			tbl[key] = value
		end,
		Off = function()
			tbl[key] = originals[name]
		end,
	}
end
patchField("queue", QueueService, "GetQueue", function()
	return nil
end)
patchField("cap", T, "MaxArenas", 99)
patchField("rate", RateLimiter, "Allow", function()
	return true
end)
patchField("noRewards", Mode, "NoRewards", false)
patchField("nobuild", Mode, "AllowBuilding", false)
patchField("loadout", LoadoutService, "Applies", function()
	return false
end)
patchField("leave", Mode, "OnLeave", function() end)
patchField("armor", Config.ArmorLevels, "Diamond", 0)
patchField("reset", Mode, "ResetDummies", function() end)
patchField("home", T, "DummyHomeDistance", 100000)
local active: { [string]: boolean } = {}

-- { names = { "queue", "cap" } } turns those on; {} turns every one back off.
handlers.tPatch = function(args)
	local names = args.names or {}
	for name in active do
		PATCHES[name].Off()
	end
	table.clear(active)
	for _, name in names do
		if PATCHES[name] then
			PATCHES[name].On()
			active[name] = true
		end
	end
	return { ok = true, active = names }
end

-- ─── Arenas with no real player: the cap, a bot's meter, and the budget ────

local fills: { any } = {}

handlers.trainingFill = function(args)
	local n = math.clamp(tonumber(args.n) or T.MaxArenas, 1, T.MaxArenas)
	for _ = 1, n do
		local owner = BotService.Acquire(1, T.ModeId)[1]
		local match = owner and TrainingService.StartArena(owner, "harness")
		if match then
			table.insert(fills, match)
		end
	end
	return { ok = true, arenas = TrainingService.ArenaCount(), filled = #fills }
end

handlers.trainingClear = function()
	for _, match in fills do
		MatchService.Close(match)
	end
	table.clear(fills)
	return { ok = true, arenas = TrainingService.ArenaCount() }
end

-- Brings every dummy of every Training arena into view of the player's own, for the budget measure.
handlers.trainingGather = function()
	local p = player()
	local root = Participant.Root(p)
	local n = 0
	if root then
		for _, match in fills do
			for _, dummy in match.Data.Dummies do
				n += 1
				local offset = Vector3.new(((n - 1) % 6 - 2.5) * 5, 0, -14 - ((n - 1) // 6) * 5)
				local character = Participant.Character(dummy.Bot)
				if character then
					character:PivotTo(CFrame.new(root.Position + offset))
				end
			end
		end
	end
	return { ok = true, moved = n }
end

handlers.trainingParts = function()
	local p = player()
	local out: { [string]: any } = { ok = true }
	local gate = workspace.Map[T.Gate.Parent]:FindFirstChild(T.Gate.Name)
	local function parts(root: Instance?): number
		local n = 0
		for _, d in if root then root:GetDescendants() else {} do
			if d:IsA("BasePart") then
				n += 1
			end
		end
		return n
	end
	out.gate = parts(gate)
	local match = ownMatch(p)
	if match then
		out.arena = parts(match.Arena.Folder)
		out.blocks = parts(match.Arena.BlockFolder)
		out.props = parts(match.Arena.PropFolder)
		local bots = 0
		for _, dummy in match.Data.Dummies do
			bots += parts(Participant.Character(dummy.Bot))
		end
		out.dummyParts = bots
		out.decor = parts(match.Arena.Folder:FindFirstChild("Decor")) -- slice 6's decor (report only)
	end
	out.workspace = parts(workspace)
	out.map = parts(workspace:FindFirstChild("Map"))
	return out
end

-- ─── C63: entry and refusals ───────────────────────────────────────────────

handlers.t63Stage = stage

-- The hub still refuses a block, with one in his hand.
handlers.t63Place = function()
	local p = player()
	InventoryService.Give(p, "Wool", 1)
	InventoryService.SelectItem(p, "Wool")
	local ok, reason = VoxelService.Request(p, "Place", "0,0,0", Vector3.yAxis)
	InventoryService.Clear(p)
	evidence.C63Place = { ok = ok, reason = reason }
	return { ok = true, placed = ok, reason = reason }
end

-- The cap read in the same frame an entry starts: the arena is registered before the start's first yield, and counted
-- once, so a second entry in that frame reads it as full and a free seat never does.
handlers.t63Race = function()
	local p = player()
	handlers.trainingFill({ n = T.MaxArenas - 1 })
	stage({ reset = false })
	local before = TrainingService.ArenaCount()
	task.spawn(TrainingService.Enter, p)
	evidence.C63Race = { before = before, during = TrainingService.ArenaCount() }
	return { ok = true, evidence = evidence.C63Race }
end

CHECKS.C63 = function()
	local hub, inside, duels, cap =
		evidence.C63Hub, evidence.C63Inside, evidence.C63Duels, evidence.C63Cap
	local place, race = evidence.C63Place, evidence.C63Race
	if not (hub and inside and duels and cap and place and race) then
		return result(
			false,
			"needs C63Hub, C63Inside, C63Duels, C63Cap, t63Race and t63Place first"
		)
	end
	local debug = TrainingService.Debug()
	local refused = debug.refused
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local function count(remote: string, reason: string): number
		return (refused[remote] or {})[reason] or 0
	end
	want(hub.startMode == nil, "not in the hub first")
	want(hub.afterRemotes[T.ClassAttribute] == nil, "class attribute in the hub")
	want(hub.hotbarAfterRemotes == hub.before, "a hub Give reached the hotbar")
	for _, remote in
		{ "Training_Give", "Training_SetClass", "Training_ResetDummies", "Training_SetAttacker" }
	do
		want(count(remote, "state") >= 2, remote .. " not refused outside Training (hub and Duels)")
	end
	if QueueService.TrainWhileQueued() then
		-- Release 4 A2b (Config.Scale.Queue.TrainWhileQueued): a queued player is let in. C175 proves the rest,
		-- each mark after its control; the "queue" patch is this check's control only with the switch off.
		want(hub.modeWhileQueued == T.ModeId, "not let in while queued (A2b)")
	else
		want(hub.modeWhileQueued == nil, "entered while queued")
		want(table.find(hub.queuedNotices, T.Copy.Queued) ~= nil, "no queued message")
	end
	want(hub.entered == true and hub.mode == T.ModeId, "the prompt did not enter")
	want((hub.attributes.Iron or 0) >= T.Resources, "no resources in the arena")
	local real = false
	for _, row in started do
		real = real or row.Source == "training"
	end
	want(real, "no real Training match started")
	want(inside.afterJunk == inside.startHotbar, "junk changed the hotbar")
	want(inside.attributesAfterJunk[T.AttackerAttribute] == false, "junk turned the fighter on")
	want(count("Training_Give", "type") >= 4, "Give's bad types not dropped")
	want(count("Training_Give", "item") >= 2, "Give's bad ids not dropped")
	want(count("Training_SetClass", "type") >= 4, "SetClass's bad types not dropped")
	want(count("Training_SetClass", "class") >= 1, "SetClass's bad id not dropped")
	want(count("Training_SetAttacker", "type") >= 4, "SetAttacker's bad types not dropped")
	want(
		inside.afterBurst == inside.afterJunk + (Items :: any).Steak.MaxStack,
		"rate limit did not hold a burst"
	)
	want(count("Training_Give", "rate") >= 2, "rate limit refused nothing")
	want(duels.startMode == "Duels", "the Duels stage was not in Duels")
	want(
		duels.after.Mode == "Duels" and duels.after[T.ClassAttribute] == nil,
		"a remote changed a Duels match"
	)
	want(duels.hotbarAfter == duels.hotbarBefore, "a Give reached a Duels hotbar")
	want(count("Training_Enter", "match") >= 1, "entry not refused in a match")
	want(count("Training_Enter", "range") >= 1, "entry not refused from far away")
	want(cap.mode == nil, "entered over the cap")
	want(count("Training_Enter", "full") >= 1, "the cap refused nothing")
	want(table.find(cap.notices, T.Copy.Full) ~= nil, "no full message sent")
	want(
		cap.banner ~= nil and string.lower(cap.banner) == string.lower(T.Copy.Full),
		"the full message is not on screen: " .. tostring(cap.banner)
	)
	want(
		place.ok == false and place.reason == "state",
		"the hub took a block: " .. tostring(place.reason)
	)
	want(
		race.before == T.MaxArenas - 1 and race.during == T.MaxArenas,
		"the cap in the entry's own frame read " .. race.before .. "->" .. race.during
	)
	return result(
		#fails == 0,
		"enter=%s queued=%d range=%d match=%d full=%d banner=%q burst=%d->%d give.rate=%d race=%d->%d failed=[%s]",
		tostring(hub.entered),
		count("Training_Enter", "queued"),
		count("Training_Enter", "range"),
		count("Training_Enter", "match"),
		count("Training_Enter", "full"),
		tostring(cap.banner),
		inside.afterJunk or -1,
		inside.afterBurst or -1,
		count("Training_Give", "rate"),
		race.before,
		race.during,
		failList(fails)
	)
end

-- ─── C64: the economy ──────────────────────────────────────────────────────

local economy: { [string]: any } = {}

-- Before he enters: the whole saved profile. { phase = 1 } leaves by [L]; { phase = 2 } is ended with him as winner.
handlers.t64Begin = function(args)
	local p = player()
	stage({})
	economy[args.phase] = { before = saved(p), ops = #log.ops }
	return { ok = true, phase = args.phase, gold = StatsService.Read(p).HubGold }
end

local function economyDrive(p: Player, match: any, row: { [string]: any }, short: boolean)
	local data = match.Data
	local steps: { string } = {}
	row.steps = steps
	row.matchId = match.Id
	row.source = match.Source
	local function done(name: string, ok: boolean)
		table.insert(steps, name .. "=" .. tostring(ok))
	end
	give(p, "DiamondSword")
	give(p, "Wool")
	give(p, "GoldenApple")
	InventoryService.SelectItem(p, "DiamondSword")
	done("dummyKill", killDummy(p, match, dummyOf(match, "None")))
	if not short then
		InventoryService.SelectItem(p, "DiamondSword")
		done("dummyKill2", killDummy(p, match, dummyOf(match, "Chain")))
		task.wait(GAPS.Training_SetAttacker)
		TrainingService.SetAttacker(p, true)
		waitUp(match, data.Attacker)
		BotService.SetCommand(data.Attacker, { Kind = "Idle" })
		InventoryService.SelectItem(p, "DiamondSword")
		done("attackerKill", killDummy(p, match, { Bot = data.Attacker }))
		done("attackerBack", waitUp(match, data.Attacker))
		local deaths = #log.deaths
		CombatService.Damage(p, LETHAL, data.Attacker, true, "melee", nil)
		done(
			"ownDeath",
			waitFor(2, function()
				return #log.deaths > deaths
			end)
		)
		done("ownBack", waitUp(match, p))
		task.wait(GAPS.Training_SetAttacker)
		TrainingService.SetAttacker(p, false)
		deaths = #log.deaths
		local character = Participant.Character(p)
		if character then
			character:PivotTo(
				CFrame.new(match.Arena.Origin - Vector3.new(0, Config.VoidDepth + 8, 0))
			)
		end
		done(
			"voidDeath",
			waitFor(3, function()
				return #log.deaths > deaths and log.deaths[#log.deaths].cause == "void"
			end)
		)
		done("voidBack", waitUp(match, p))
	end
	standAt(p, CFrame.new(data.Spawn.Position))
	local shop = match:WorldAt(ARENA.ShopCell.X, 1, ARENA.ShopCell.Z)
	standNear(p, match, shop)
	for _, entry in { "wool", "ironsword", "diamondarmor" } do
		task.wait(Config.Remote.PurchaseGap + 0.02)
		local ok = ShopService.Purchase(p, entry)
		done("buy_" .. entry, ok)
	end
	local keeper = match:WorldAt(ARENA.UpgradesCell.X, 1, ARENA.UpgradesCell.Z)
	standNear(p, match, keeper)
	-- A level below the top, whatever this profile owns, then the top: free, in this match, and refused past it.
	local up = "ToughSkin"
	data.Trial.Upgrades[up] = META.Upgrades.Rows[up].MaxLevel - 1
	task.wait(Config.Remote.PurchaseGap + 0.02)
	local iron = p:GetAttribute(T.UpgradeCurrency)
	done("freeUpgrade", (ShopService.Purchase(p, "upgrade_" .. up)))
	done("upgradeWasFree", p:GetAttribute(T.UpgradeCurrency) == iron)
	done("upgradeTop", LoadoutService.UpgradeLevel(match, p, up) == META.Upgrades.Rows[up].MaxLevel)
	task.wait(Config.Remote.PurchaseGap + 0.02)
	done("upgradeTopRefused", not (ShopService.Purchase(p, "upgrade_" .. up)))
	task.wait(GAPS.Training_SetClass)
	TrainingService.SetClass(p, "Tank")
	done("classTank", p:GetAttribute(T.ClassAttribute) == "Tank")
	done("classBack", waitUp(match, p))
	local cell = ARENA.BedCells[1]
	local bed = match:GetBlock(cell.X, cell.Y, cell.Z)
	if bed then
		standNear(p, match, bed.Part.Position)
		VoxelService.Request(p, "BreakStart", bed.Key)
		task.wait(Items.BreakTime("Bed", nil) + 0.1)
		done("bed", (VoxelService.Request(p, "Break", bed.Key)))
	else
		done("bed", false)
	end
	local chest = data.Chests[1]
	if chest then
		standNear(p, match, chest.Record.Part.Position)
		done("chest", (SkyWars.OpenChest(match, p, 1)))
	end
	while os.clock() - match.StartedAt < META.Rewards.MinMatchSeconds + 1 do
		task.wait(0.2)
	end
	row.seconds = os.clock() - match.StartedAt
end

-- After he is back in the hub: what changed.
handlers.t64Finish = function(args)
	local p = player()
	local row = economy[args.phase]
	if not row then
		return { ok = false, error = "no t64Begin for this phase" }
	end
	waitFor(8, function()
		return p:GetAttribute("Mode") == nil
	end)
	task.wait(0.3)
	local changes: { string } = {}
	diff(row.before, saved(p), "saved", changes)
	row.changes = changes
	row.newOps = #log.ops - row.ops
	row.finished = true
	return {
		ok = true,
		changes = changes,
		ops = row.newOps,
		seconds = row.seconds,
		steps = row.steps,
	}
end

-- Phase 2's end: the match ends with him as the winner, with the saved-win and bot-kill rules wide open, so the only
-- thing between it and the profile is NoRewards.
handlers.t64End = function()
	local p = player()
	local match = ownMatch(p)
	if not match then
		return { ok = false, error = "not in Training" }
	end
	local bots, opponents = Config.Bots.KillsOnBotsCount, Config.Bots.MinRealOpponentsForWin
	Config.Bots.KillsOnBotsCount = true
	Config.Bots.MinRealOpponentsForWin = 0
	match:AddKill(p, false, dummyOf(match, "Iron").Bot)
	match:End({ p }, "Harness end")
	Config.Bots.KillsOnBotsCount = bots
	Config.Bots.MinRealOpponentsForWin = opponents
	return { ok = true, winCounted = match.WinCounted[p] }
end

CHECKS.C64 = function()
	local one, two = economy[1], economy[2]
	if not (one and one.finished and two and two.finished) then
		return result(
			false,
			"needs both phases: t64Begin, Enter, tRun economy, leave or t64End, t64Finish"
		)
	end
	local fails: { string } = {}
	for phase, row in { one, two } do
		if #row.changes > 0 then
			table.insert(fails, "phase " .. phase .. " changed " .. table.concat(row.changes, ", "))
		end
		if row.newOps > 0 then
			table.insert(fails, "phase " .. phase .. " sent " .. row.newOps .. " profile ops")
		end
		if row.source ~= "training" then
			table.insert(fails, "phase " .. phase .. " source " .. tostring(row.source))
		end
		if (row.seconds or 0) < META.Rewards.MinMatchSeconds then
			table.insert(fails, "phase " .. phase .. " was under the reward floor")
		end
		for _, step in row.steps or {} do
			if string.find(step, "=false", 1, true) then
				table.insert(fails, "phase " .. phase .. " step " .. step)
			end
		end
	end
	return result(
		#fails == 0,
		"[L] %.1fs steps=%d ops=%d changes=%d; end %.1fs steps=%d ops=%d changes=%d; failed=[%s]",
		one.seconds or 0,
		#(one.steps or {}),
		one.newOps,
		#one.changes,
		two.seconds or 0,
		#(two.steps or {}),
		two.newOps,
		#two.changes,
		failList(fails)
	)
end

-- ─── C65: every item given, and used for what it is for ────────────────────

local function testCell(match: any): (Vector3, Vector3)
	local floor = match:Cell(TEST_CELL.X, TEST_CELL.Y, TEST_CELL.Z)
	return floor, floor + Vector3.yAxis
end

local function heal(who: any)
	local humanoid = Participant.Humanoid(who)
	if humanoid then
		humanoid.Health = humanoid.MaxHealth
	end
end

local function freshDummy(match: any): any
	local dummy = dummyOf(match, "None")
	waitUp(match, dummy.Bot)
	standAt(dummy.Bot, dummy.Home)
	heal(dummy.Bot)
	return dummy
end

-- What `attacker` dealt `victim` from `source` since log position mark_, and how many of those hits were crits (the
-- "Damage" event's crit flag, Config.Gameplay.Crit: a crit deals Multiplier times the hit).
local function damageSince(
	mark_: number,
	attacker: any,
	victim: any,
	source: string
): (number, number)
	local total, crits = 0, 0
	for i = mark_ + 1, #log.damage do
		local e = log.damage[i]
		if e.attacker == attacker and e.victim == victim and e.source == source then
			total += e.dealt
			if e.crit == true then
				crits += 1
			end
		end
	end
	return total, crits
end

-- A single hit's expected damage scales by the crit multiplier when it was a crit; 1 otherwise.
local function critScale(crits: number): number
	return if crits > 0 then Config.Gameplay.Crit.Multiplier else 1
end

-- One hit on the bare dummy: the damage the item's own row says (times the crit multiplier on a crit). The second
-- answer says whether the hit was a crit.
local function useHit(p: Player, match: any, id: string, item: any): (string?, boolean)
	local dummy = freshDummy(match)
	task.wait(invulnerableWait())
	local root = Participant.Root(dummy.Bot)
	if not root then
		return "no dummy", false
	end
	standNear(p, match, root.Position)
	local before = #log.damage
	local ok, reason = CombatService.Attack(p, dummy.Bot)
	local want = if id == "Knife"
		then Config.Modes.MurderMystery.KnifeDamage
		else item.Damage or Config.FistDamage
	if want <= 0 then
		local fault = if ok then "hit with no damage row" else nil
		return fault, false
	end
	if not ok then
		return "hit " .. reason, false
	end
	local got, crits = damageSince(before, p, dummy.Bot, "melee")
	want *= critScale(crits)
	local crit = crits > 0
	if math.abs(got - want) < 0.01 then
		return nil, crit
	end
	return string.format("dealt %.1f, want %.1f%s", got, want, if crit then " (crit)" else ""), crit
end

local function clearTestBlock(target: Vector3)
	local record = VoxelService.Get(target)
	if record then
		VoxelService.Remove(record.Key)
	end
end

-- Mines a block of what the tool is for, against the clock its own row gives.
local function useMine(p: Player, match: any, id: string, item: any): string?
	local floor, target = testCell(match)
	clearTestBlock(target)
	local blockId = (TOOL_BLOCK :: any)[item.Tool]
	VoxelService.SetBlock(match.Arena, target, blockId, { Placed = true })
	local record = VoxelService.Get(target)
	if not record or not VoxelService.Get(floor) then
		return "no test block"
	end
	standNear(p, match, record.Part.Position)
	local needed = Items.BreakTime(blockId, id)
	if needed >= Items.BreakTime(blockId, nil) then
		return "tool is no faster than a hand"
	end
	if needed > 0 then
		VoxelService.Request(p, "BreakStart", record.Key)
		task.wait(needed + 0.05)
	end
	local ok, reason = VoxelService.Request(p, "Break", record.Key)
	return if ok then nil else "mine " .. reason
end

-- Places the block on the test floor, then breaks it, or finds it cannot be.
local function usePlace(p: Player, match: any, id: string): string?
	local floor, target = testCell(match)
	clearTestBlock(target)
	standNear(p, match, Grid.Center(target))
	local before = InventoryService.Count(p, id)
	local ok, reason = VoxelService.Request(p, "Place", Grid.Key(floor), Vector3.yAxis)
	if not ok then
		return "place " .. reason
	end
	local record = VoxelService.Get(target)
	if not record or record.Type ~= id then
		return "placed the wrong thing"
	end
	if InventoryService.Count(p, id) ~= before - 1 then
		return "the stack did not go down"
	end
	local needed = Items.BreakTime(id, nil)
	if needed == math.huge then
		clearTestBlock(target)
		return nil
	end
	if needed > 0 then
		VoxelService.Request(p, "BreakStart", record.Key)
		task.wait(needed + 0.05)
	end
	local broke, why = VoxelService.Request(p, "Break", record.Key)
	return if broke then nil else "break " .. why
end

local function useEat(p: Player, id: string, item: any): string?
	local humanoid = Participant.Humanoid(p)
	if not humanoid then
		return "dead"
	end
	task.wait(Config.Remote.EatGap + 0.05)
	humanoid.Health = 10
	local before = InventoryService.Count(p, id)
	local ok, reason = CombatService.UseItem(p)
	if not ok then
		return "eat " .. reason
	end
	if InventoryService.Count(p, id) ~= before - 1 then
		return "the stack did not go down"
	end
	local gained = humanoid.Health - 10
	heal(p)
	return if math.abs(gained - item.Heal) < 0.5 then nil else "healed " .. gained
end

local function useShoot(p: Player, match: any): string?
	local dummy = freshDummy(match)
	local root = Participant.Root(dummy.Bot)
	if not root then
		return "no dummy"
	end
	standNear(p, match, root.Position)
	task.wait(0.15)
	local head = Participant.Head(p)
	local target = Participant.Head(dummy.Bot)
	if not head or not target then
		return "no heads"
	end
	local before = #log.damage
	-- A bow draws, lets go, and the arrow gets there in its own time.
	local drew, why = CombatService.BowDraw(p, true)
	if not drew then
		return "draw " .. why
	end
	task.wait(Config.Combat.Bow.FullDrawSeconds)
	head = Participant.Head(p)
	target = Participant.Head(dummy.Bot)
	if not head or not target then
		return "no heads"
	end
	local ok, reason = CombatService.Shoot(p, target.Position - head.Position)
	if not ok then
		return "shoot " .. reason
	end
	waitFor(1, function()
		return damageSince(before, p, dummy.Bot, "shot") > 0
	end)
	local got = damageSince(before, p, dummy.Bot, "shot")
	return if got == Config.Combat.DefaultShotDamage then nil else "shot dealt " .. got
end

local function itemDrive(p: Player, match: any, row: { [string]: any })
	local ids: { string } = {}
	for id, item in Items :: any do
		if type(item) == "table" then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	row.total = #ids
	row.used = {}
	row.fails = {}
	for i, id in ids do
		row.at = id .. " " .. i .. "/" .. #ids
		local item = (Items :: any)[id]
		InventoryService.Clear(p)
		task.wait(GAPS.Training_Give + 0.02)
		TrainingService.Give(p, id)
		task.wait(0.05)
		local selected = InventoryService.GetSelected(p)
		local fault: string?
		local used: string
		local crit = false
		if selected ~= id then
			fault = "not given: " .. tostring(selected)
			used = "give"
		elseif item.Kind == "Block" then
			used = "place"
			fault = usePlace(p, match, id)
		elseif item.Kind == "Food" then
			used = "eat"
			fault = useEat(p, id, item)
		elseif item.Kind == "Gun" then
			used = "shoot"
			fault = useShoot(p, match)
		elseif item.Kind == "Tool" then
			used = "mine"
			fault = useMine(p, match, id, item)
			if not fault then
				used = "mine+hit"
				fault, crit = useHit(p, match, id, item)
			end
		else
			used = "hit"
			fault, crit = useHit(p, match, id, item)
		end
		row.used[used] = (row.used[used] or 0) + 1
		if crit then
			row.crits = (row.crits or 0) + 1 -- Config.Gameplay.Crit: hits judged at the crit multiplier
		end
		if fault then
			table.insert(row.fails, id .. ": " .. fault)
		end
	end
	-- A full hotbar says so.
	InventoryService.Clear(p)
	local tools = {
		"WoodSword",
		"StoneSword",
		"IronSword",
		"DiamondSword",
		"Shears",
		"WoodPickaxe",
		"IronPickaxe",
		"DiamondPickaxe",
		"IronAxe",
	}
	for _, id in tools do
		InventoryService.Give(p, id, 1)
	end
	TrainingService.ResetDebug()
	task.wait(GAPS.Training_Give + 0.02)
	TrainingService.Give(p, "Knife")
	row.fullRefused = ((TrainingService.Debug().refused.Training_Give or {}).full or 0) == 1
	InventoryService.Clear(p)
end

CHECKS.C65 = function()
	local row = drive.items
	if not row or not row.finished then
		return result(false, "needs tRun { drive = 'items' } in Training, finished")
	end
	local fails = table.clone(row.fails)
	if row.total ~= 37 then
		table.insert(fails, "items " .. tostring(row.total))
	end
	if not row.fullRefused then
		table.insert(fails, "a full hotbar was not told")
	end
	local parts: { string } = {}
	for used, n in row.used do
		table.insert(parts, used .. "=" .. n)
	end
	table.sort(parts)
	if row.crits then
		table.insert(parts, "crits=" .. row.crits)
	end
	return result(
		#fails == 0,
		"items=%d %s failed=[%s]",
		row.total,
		table.concat(parts, " "),
		failList(fails)
	)
end

-- ─── C66: the class trial ──────────────────────────────────────────────────

local function classDrive(p: Player, match: any, row: { [string]: any })
	local before = saved(p)
	local ops = #log.ops
	row.saved = StatsService.Read(p).Equipped.Class
	row.applied = {}
	row.fails = {}
	for _, id in META.Classes.Order do
		row.at = id
		task.wait(GAPS.Training_SetClass + 0.02)
		TrainingService.SetClass(p, id)
		local class = META.Classes.Rows[id]
		task.wait(0.2)
		local humanoid = Participant.Humanoid(p)
		local tough = LoadoutService.UpgradeLevel(match, p, "ToughSkin")
		local wantHealth = math.clamp(
			META.Loadout.BaseHealth
				+ (class.Stats.MaxHealth or 0)
				+ tough * META.Upgrades.HealthPerLevel,
			1,
			META.Loadout.MaxHealthCap
		)
		local wantSpeed = math.clamp(
			Config.Character.WalkSpeed + (class.Stats.WalkSpeed or 0),
			META.Loadout.WalkSpeedMin,
			META.Loadout.WalkSpeedMax
		)
		local faults: { string } = {}
		if p:GetAttribute(T.ClassAttribute) ~= id then
			table.insert(faults, "attribute " .. tostring(p:GetAttribute(T.ClassAttribute)))
		end
		if not humanoid or humanoid.MaxHealth ~= wantHealth then
			table.insert(
				faults,
				"health " .. tostring(humanoid and humanoid.MaxHealth) .. " want " .. wantHealth
			)
		end
		if not humanoid or math.abs(humanoid.WalkSpeed - wantSpeed) > 0.01 then
			table.insert(
				faults,
				"speed " .. tostring(humanoid and humanoid.WalkSpeed) .. " want " .. wantSpeed
			)
		end
		for _, entry in class.StartItems[T.LoadoutMode] or {} do
			if InventoryService.Count(p, entry.Item) < entry.Count then
				table.insert(faults, "no " .. entry.Item)
			end
		end
		if class.Armor and (p:GetAttribute("Armor") or 0) < Config.ArmorLevels[class.Armor] then
			table.insert(faults, "armour floor")
		end
		if StatsService.Read(p).Equipped.Class ~= row.saved then
			table.insert(faults, "saved class moved")
		end
		if #faults > 0 then
			table.insert(row.fails, id .. ": " .. table.concat(faults, ", "))
		else
			table.insert(row.applied, id)
		end
	end
	local changes: { string } = {}
	diff(before, saved(p), "saved", changes)
	row.changes = changes
	row.newOps = #log.ops - ops
end

-- In the hub, after he has left: the saved class is back, and an unowned class is still refused for real.
handlers.t66Outside = function(args)
	local p = player()
	local profile = StatsService.Read(p)
	local unowned: string? = nil
	for _, id in META.Classes.Order do
		if not profile.Owned.Classes[id] then
			unowned = id
			break
		end
	end
	if args.phase == "before" then
		log.results = {}
		return { ok = true, unowned = unowned, class = profile.Equipped.Class }
	end
	local refused = false
	for _, e in log.results do
		if e.kind == "Error" and e.data.code == "notowned" and e.data.classId == unowned then
			refused = true
		end
	end
	evidence.C66Outside = {
		unowned = unowned,
		refused = refused,
		equipped = profile.Equipped.Class,
		kit = LoadoutService.ClassOf({ Data = {} }, p),
		attribute = p:GetAttribute(T.ClassAttribute),
	}
	return { ok = true, evidence = evidence.C66Outside }
end

CHECKS.C66 = function()
	local row, outside = drive.class, evidence.C66Outside
	if not row or not row.finished or not outside then
		return result(false, "needs tRun { drive = 'class' } finished, then t66Outside in the hub")
	end
	local fails = table.clone(row.fails)
	if #row.applied ~= #META.Classes.Order then
		table.insert(fails, "applied " .. #row.applied)
	end
	if #row.changes > 0 or row.newOps > 0 then
		table.insert(fails, "saved: " .. table.concat(row.changes, ", ") .. " ops " .. row.newOps)
	end
	if outside.equipped ~= row.saved or outside.kit ~= row.saved then
		table.insert(fails, "the saved class is not back: " .. tostring(outside.kit))
	end
	if outside.unowned and not outside.refused then
		table.insert(fails, "unowned " .. outside.unowned .. " not refused by Class_Equip")
	end
	if outside.attribute ~= nil then
		table.insert(fails, "class attribute left on")
	end
	return result(
		#fails == 0,
		"applied=%d saved=%s unowned=%s refused=%s failed=[%s]",
		#row.applied,
		tostring(row.saved),
		tostring(outside.unowned),
		tostring(outside.refused),
		failList(fails)
	)
end

-- ─── C67: the dummies ──────────────────────────────────────────────────────

local function dummyDrive(p: Player, match: any, row: { [string]: any })
	local data = match.Data
	row.tiers = {}
	row.fails = {}
	local function fault(text: string)
		table.insert(row.fails, text)
	end
	give(p, "IronSword")
	local swing = (Items :: any).IronSword.Damage
	for _, dummy in data.Dummies do
		row.at = "tier " .. dummy.Tier.Id
		waitUp(match, dummy.Bot)
		standAt(dummy.Bot, dummy.Home)
		heal(dummy.Bot)
		task.wait(invulnerableWait())
		local humanoid = Participant.Humanoid(dummy.Bot)
		local root = Participant.Root(dummy.Bot)
		if humanoid and root then
			standNear(p, match, root.Position)
			local before, mark_ = humanoid.Health, #log.damage
			local ok, reason = CombatService.Attack(p, dummy.Bot)
			local armor = if dummy.Tier.Armor then ARMOR_PIN[dummy.Tier.Armor] else 0
			local dealt, crits = damageSince(mark_, p, dummy.Bot, "melee")
			-- A crit (Config.Gameplay.Crit) deals Multiplier times the swing, armour after.
			local want = swing * critScale(crits) * (1 - math.clamp(armor, 0, 0.8))
			local lost = before - humanoid.Health
			row.tiers[dummy.Tier.Id] = dealt
			if crits > 0 then
				row.crits = row.crits or {}
				table.insert(row.crits, dummy.Tier.Id)
			end
			if not ok then
				fault(dummy.Tier.Id .. " " .. reason)
			elseif math.abs(dealt - want) > 0.01 or math.abs(lost - want) > 0.01 then
				fault(
					string.format(
						"%s dealt %.1f lost %.1f want %.1f%s",
						dummy.Tier.Id,
						dealt,
						lost,
						want,
						if crits > 0 then " (crit)" else ""
					)
				)
			end
		end
	end
	row.at = "walks home"
	local hit = dummyOf(match, "Iron")
	task.wait(invulnerableWait())
	local rootHit = Participant.Root(hit.Bot)
	if rootHit then
		standNear(p, match, rootHit.Position)
		CombatService.Attack(p, hit.Bot)
		task.wait(1)
		local back = waitFor(6, function()
			local r = Participant.Root(hit.Bot)
			if not r then
				return false
			end
			local away = r.Position - hit.Home.Position
			return Vector3.new(away.X, 0, away.Z).Magnitude <= T.DummyHomeDistance + 0.5
		end)
		if not back then
			fault("a knocked dummy did not walk home")
		end
	end
	row.at = "respawn"
	local dummy = dummyOf(match, "None")
	InventoryService.SelectItem(p, "IronSword")
	killDummy(p, match, dummy)
	local died = os.clock()
	for _, e in log.deaths do
		if e.victim == dummy.Bot then
			died = e.at
		end
	end
	local returned = waitUp(match, dummy.Bot, T.DummyRespawn + 2)
	row.respawn = os.clock() - died
	local humanoid = Participant.Humanoid(dummy.Bot)
	if not returned or not humanoid then
		fault("a killed dummy did not come back")
	else
		if row.respawn < T.DummyRespawn - 0.3 then
			fault(string.format("came back in %.2f", row.respawn))
		end
		if humanoid.Health ~= dummy.Tier.MaxHealth then
			fault("came back at " .. humanoid.Health)
		end
	end
	row.at = "reset"
	local diamond = dummyOf(match, "Diamond")
	waitUp(match, diamond.Bot)
	local dh = Participant.Humanoid(diamond.Bot)
	if dh then
		dh.Health = 7
	end
	task.wait(GAPS.Training_ResetDummies)
	TrainingService.ResetDummies(p)
	local reset = waitFor(1, function()
		local h = Participant.Humanoid(diamond.Bot)
		return h ~= nil and h.Health == h.MaxHealth
	end)
	if not reset then
		fault("RESET left a hurt dummy")
	end
	row.at = "fighter"
	task.wait(GAPS.Training_SetAttacker)
	local actions = #log.actions
	standAt(p, data.Spawn)
	TrainingService.SetAttacker(p, true)
	waitUp(match, data.Attacker)
	local hurt = waitFor(8, function()
		for i = actions + 1, #log.actions do
			local e = log.actions[i]
			if e.actor == data.Attacker and e.action == "Attack" and e.result == "ok" then
				return true
			end
		end
		return false
	end)
	if not hurt then
		fault("the fighter never landed a hit")
	end
	row.fighterHit = hurt
	heal(p)
	task.wait(GAPS.Training_SetAttacker)
	TrainingService.SetAttacker(p, false)
	task.wait(0.1)
	actions = #log.actions
	task.wait(2)
	if Participant.Character(data.Attacker) ~= nil or match:IsAlive(data.Attacker) then
		fault("the fighter did not go")
	end
	for i = actions + 1, #log.actions do
		if log.actions[i].actor == data.Attacker then
			fault("the fighter kept acting")
			break
		end
	end
	row.at = "pool"
	local pooled = BotService.ActiveCount()
	row.pooled = pooled
	row.dummiesUp = #Participant.ActiveBots() - pooled
	local seats = BotService.Acquire(Config.Bots.MaxBotsPerServer, "Duels")
	row.seats = #seats
	for _, bot in seats do
		BotService.Release(bot)
	end
	if row.seats ~= Config.Bots.MaxBotsPerServer then
		fault("dummies took seats: " .. row.seats .. " of " .. Config.Bots.MaxBotsPerServer)
	end
	if row.dummiesUp < #T.Tiers then
		fault("dummies are not in their own pool: " .. row.dummiesUp)
	end
	if #BotService.AcquireTraining(T.MaxDummies, T.ModeId) ~= 0 then
		fault("the dummy pool has no ceiling")
	end
end

CHECKS.C67 = function()
	local row = drive.dummies
	if not row or not row.finished then
		return result(false, "needs tRun { drive = 'dummies' } in Training, finished")
	end
	local tiers = row.tiers or {}
	return result(
		#row.fails == 0,
		"none=%.1f chain=%.1f iron=%.1f diamond=%.1f respawn=%.2f fighter=%s seats=%d dummies=%d failed=[%s]%s",
		tiers.None or -1,
		tiers.Chain or -1,
		tiers.Iron or -1,
		tiers.Diamond or -1,
		row.respawn or -1,
		tostring(row.fighterHit),
		row.seats or -1,
		row.dummiesUp or -1,
		failList(row.fails),
		if row.crits then " crits=" .. table.concat(row.crits, ",") else ""
	)
end

-- ─── C68: the meter ────────────────────────────────────────────────────────

local function meterDrive(p: Player, match: any, row: { [string]: any }, control: boolean)
	task.wait(GAPS.Training_ResetDummies)
	TrainingService.ResetDummies(p)
	task.wait(0.3)
	give(p, "IronSword")
	row.start = #log.damage
	local hits = 0
	local dummy = dummyOf(match, "Chain")
	for _ = 1, 3 do
		waitUp(match, dummy.Bot)
		task.wait(invulnerableWait())
		local root = Participant.Root(dummy.Bot)
		if root then
			standNear(p, match, root.Position)
			if CombatService.Attack(p, dummy.Bot) then
				hits += 1
			end
		end
	end
	row.hits = hits
	-- Someone else's hit, in his arena: never on his meter.
	local fighterHit = dummyOf(match, "Iron")
	CombatService.Damage(fighterHit.Bot, 10, match.Data.Attacker, true, "melee", nil)
	if control then
		recording = false -- the meter sees this hit and the sum does not, so the check must fail
		CombatService.Damage(dummy.Bot, 10, p, true, "melee", nil)
		recording = true
	end
	-- A bot's own arena: its meter must reach nobody.
	local skipped = Participant.SkippedBotFires()
	local filled = handlers.trainingFill({ n = 1 })
	row.filled = filled.filled
	local other = fills[#fills]
	if other then
		local otherDummy = other.Data.Dummies[1]
		waitUp(other, otherDummy.Bot)
		CombatService.Damage(otherDummy.Bot, 10, other.Data.Owner, true, "melee", nil)
		row.botFireSkipped = Participant.SkippedBotFires() > skipped
		handlers.trainingClear({})
	end
	local total = 0
	for i = row.start + 1, #log.damage do
		local e = log.damage[i]
		if e.attacker == p then
			total += e.dealt
		end
	end
	row.total = total
end

CHECKS.C68 = function()
	local row, client = drive.meter, evidence.C68Client
	if not row or not row.finished or not client then
		return result(false, "needs tRun { drive = 'meter' } finished, then C68Client's evidence")
	end
	local fails: { string } = {}
	local last = client.lastStats
	if row.hits < 3 then
		table.insert(fails, "hits " .. row.hits)
	end
	if math.abs(last[1] - row.total) > 0.01 then
		table.insert(fails, string.format("meter %.2f, damage events %.2f", last[1], row.total))
	end
	local wantDps = last[1] / math.max(last[3], T.DpsMinSeconds)
	if math.abs(last[2] - wantDps) > 0.01 then
		table.insert(fails, "dps " .. last[2])
	end
	if last[3] <= 0 then
		table.insert(fails, "no time on the meter")
	end
	if not string.find(client.meter.Total, string.format("%.1f", last[1]), 1, true) then
		table.insert(fails, "the label reads " .. tostring(client.meter.Total))
	end
	-- A reset, then one event per hit of his own, so nobody else's hit reached this client.
	if client.statsSeen ~= row.hits + 1 + (row.seenBefore or 0) then
		table.insert(fails, "stats seen " .. client.statsSeen .. " for " .. row.hits .. " hits")
	end
	if not row.botFireSkipped then
		table.insert(fails, "a bot owner's meter fired at nobody and was not skipped")
	end
	return result(
		#fails == 0,
		"total=%.1f events=%.1f dps=%.1f time=%.2f hits=%d seen=%d label=%q failed=[%s]",
		last[1],
		row.total,
		last[2],
		last[3],
		row.hits,
		client.statsSeen,
		tostring(client.meter.Total),
		failList(fails)
	)
end

-- ─── C69: a clean exit ─────────────────────────────────────────────────────

local cleanBefore: { [string]: any }? = nil

local function counts(): { [string]: any }
	local arenas = workspace:FindFirstChild("Arenas")
	local _, store = BotService.Folders()
	local world = workspace:FindFirstChild("VoxelBots")
	local parts = 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	return {
		arenas = if arenas then #arenas:GetChildren() else 0,
		worldBots = if world then #world:GetChildren() else 0,
		identities = if store then #store:GetChildren() else 0,
		bots = #Participant.ActiveBots(),
		matches = #MatchService.ListMatches(),
		damageListeners = MatchEvents.Count("Damage"),
		deathListeners = MatchEvents.Count("Death"),
		starting = TrainingService.Debug().starting,
		trainingArenas = TrainingService.ArenaCount(),
		workspaceParts = parts,
	}
end

handlers.t69Before = function()
	cleanBefore = counts()
	stage({})
	return { ok = true, counts = cleanBefore }
end

-- A busy arena: the fighter up, blocks placed, the bed broken.
handlers.t69Busy = function()
	local p = player()
	local match = ownMatch(p)
	if not match then
		return { ok = false, error = "not in Training" }
	end
	evidence.C69Arena = match.Arena.Id
	task.wait(GAPS.Training_SetAttacker)
	TrainingService.SetAttacker(p, true)
	waitUp(match, match.Data.Attacker)
	give(p, "Wool")
	local floor = testCell(match)
	standNear(p, match, Grid.Center(floor))
	VoxelService.Request(p, "Place", Grid.Key(floor), Vector3.yAxis)
	local cell = ARENA.BedCells[1]
	local bed = match:GetBlock(cell.X, cell.Y, cell.Z)
	if bed then
		standNear(p, match, bed.Part.Position)
		VoxelService.Request(p, "BreakStart", bed.Key)
		task.wait(Items.BreakTime("Bed", nil) + 0.1)
		VoxelService.Request(p, "Break", bed.Key)
	end
	return { ok = true, arena = match.Arena.Id }
end

-- How a player leaving the game reaches the arena: the same call PlayerRemoving's listener makes. It does not take
-- him from the game, so the lobby gets him back for the rest of the session.
handlers.t69Leave = function()
	local p = player()
	MatchService.LeaveMatch(p, true)
	task.wait(0.3)
	evidence.C69LeaveNow = counts()
	LobbyService.SendToLobby(p)
	return { ok = true, counts = evidence.C69LeaveNow }
end

-- A bot owner released: every Participant.OnRemoving listener runs for it, as for a player leaving.
handlers.t69Release = function()
	local filled = handlers.trainingFill({ n = 1 })
	local match = fills[#fills]
	if not match then
		return { ok = false, error = "no arena", filled = filled }
	end
	local up = counts()
	BotService.Release(match.Data.Owner)
	task.wait(0.3)
	table.remove(fills, #fills)
	evidence.C69Release = { up = up, gone = counts() }
	return { ok = true, evidence = evidence.C69Release }
end

handlers.t69Now = function()
	evidence.C69Now = counts()
	local arena = evidence.C69Arena
	local blocks = 0
	if arena then
		VoxelService.ForEachInArena(arena, function()
			blocks += 1
		end)
	end
	evidence.C69Blocks = blocks
	return { ok = true, counts = evidence.C69Now, blocks = blocks }
end

CHECKS.C69 = function()
	local before, now = cleanBefore, evidence.C69Now
	local client = evidence.C69Client
	if not before or not now or not client then
		return result(
			false,
			"needs t69Before, Enter, t69Busy, leave, t69Now and C69Client's evidence"
		)
	end
	local fails: { string } = {}
	local function same(label: string, a: { [string]: any }, b: { [string]: any })
		for key, value in a do
			if key ~= "workspaceParts" and b[key] ~= value then
				table.insert(
					fails,
					label .. " " .. key .. " " .. tostring(value) .. " -> " .. tostring(b[key])
				)
			end
		end
	end
	same("[L]", before, now)
	if evidence.C69LeaveNow then
		same("left", before, evidence.C69LeaveNow)
	else
		table.insert(fails, "t69Leave not run")
	end
	if evidence.C69Release then
		same("released", before, evidence.C69Release.gone)
		if evidence.C69Release.up.bots <= before.bots then
			table.insert(fails, "the released arena never had bots")
		end
	else
		table.insert(fails, "t69Release not run")
	end
	if now.workspaceParts ~= before.workspaceParts then
		table.insert(fails, "parts " .. before.workspaceParts .. " -> " .. now.workspaceParts)
	end
	if evidence.C69Blocks ~= 0 then
		table.insert(fails, "blocks left " .. tostring(evidence.C69Blocks))
	end
	for key, value in client.attributes do
		table.insert(fails, "attribute " .. key .. "=" .. tostring(value))
	end
	if client.hotbar ~= 0 then
		table.insert(fails, "hotbar " .. client.hotbar)
	end
	if client.panel.enabled or client.panel.open then
		table.insert(fails, "the panel stayed up")
	end
	return result(
		#fails == 0,
		"arenas=%d bots=%d parts %d->%d blocks=%d hotbar=%d failed=[%s]",
		now.arenas,
		now.bots,
		before.workspaceParts,
		now.workspaceParts,
		evidence.C69Blocks or -1,
		client.hotbar,
		failList(fails)
	)
end

-- ─── C70: the panel ────────────────────────────────────────────────────────

CHECKS.C70 = function()
	local panel, clips, sounds, hud =
		evidence.C70Panel, evidence.C70Clips, evidence.C70Sounds, evidence.C70Hud
	if not panel or not clips or not sounds or not hud then
		return result(
			false,
			"needs C70Panel, C70Clips, C70Sounds and C70Hud's evidence, in Training"
		)
	end
	local fails: { string } = {}
	local audio = sounds.count -- every row on the sound board
	if not panel.enabled or not panel.open then
		table.insert(fails, "the panel is not up")
	end
	if panel.counts.Give ~= 37 then
		table.insert(fails, "items " .. panel.counts.Give)
	end
	if panel.counts.Set ~= #META.Classes.Order then
		table.insert(fails, "classes " .. panel.counts.Set)
	end
	if panel.counts.Clip ~= clips.count or #clips.missing > 0 then
		table.insert(
			fails,
			"clips " .. panel.counts.Clip .. " missing " .. table.concat(clips.missing, ",")
		)
	end
	if panel.counts.Play ~= audio or #sounds.missing > 0 then
		table.insert(
			fails,
			"sounds " .. panel.counts.Play .. " missing " .. table.concat(sounds.missing, ",")
		)
	end
	if sounds.soundsAfter > sounds.soundsBefore + audio then
		table.insert(fails, "sound instances leak")
	end
	if
		not string.find(string.lower(hud.modeTimer or ""), "training", 1, true)
		or string.find(hud.modeTimer or "", ":", 1, true)
	then
		table.insert(fails, "HUD title " .. tostring(hud.modeTimer))
	end
	if not hud.resources then
		table.insert(fails, "no resources on the HUD")
	end
	return result(
		#fails == 0,
		"items=%d classes=%d clips=%d/%d sounds=%d/%d unloaded=%d hud=%q rows=[%s] failed=[%s]",
		panel.counts.Give,
		panel.counts.Set,
		panel.counts.Clip,
		clips.count,
		panel.counts.Play,
		audio,
		#sounds.unloaded,
		tostring(hud.modeTimer),
		table.concat(hud.rows, " | "),
		failList(fails)
	)
end

-- ─── C71: Sharp Start leaves a chosen sword alone ──────────────────────────

local function handRow(p: Player): { [string]: any }
	local hand, index = InventoryService.GetSelected(p)
	local character = Participant.Character(p)
	local part = if character then character:FindFirstChild("HeldItem") else nil
	return {
		sword = InventoryService.HasKind(p, "Sword"),
		hand = hand,
		index = index,
		held = if part then part:GetAttribute("Item") else nil,
	}
end

-- Kills the player and waits for the next life to settle.
local function dieAndReturn(p: Player, match: any): boolean
	local deaths = #log.deaths
	local humanoid = Participant.Humanoid(p)
	if humanoid then
		humanoid.Health = 0
	end
	local died = waitFor(2, function()
		return #log.deaths > deaths
	end)
	local back = waitUp(match, p, T.PlayerRespawn + 4)
	task.wait(SETTLE)
	return died and back
end

local function sharpDrive(p: Player, match: any, row: { [string]: any })
	local data = match.Data
	row.fails = {}
	row.steps = {}
	local function expect(label: string, sword: string, hand: string)
		local now = handRow(p)
		table.insert(
			row.steps,
			string.format(
				"%s %s/%s/%s",
				label,
				tostring(now.sword),
				tostring(now.hand),
				tostring(now.held)
			)
		)
		if now.sword ~= sword or now.hand ~= hand or now.held ~= hand then
			table.insert(row.fails, label .. " want " .. sword .. "/" .. hand .. "/" .. hand)
		end
	end
	-- A step that fails still leaves the next one something to test.
	local function putBack()
		if InventoryService.HasKind(p, "Sword") ~= DIAMOND then
			InventoryService.ReplaceKind(p, "Sword", DIAMOND)
		end
		InventoryService.SelectItem(p, DIAMOND)
		task.wait(SETTLE)
	end
	-- Sharp Start on for this match, whatever this profile owns, from a fresh life: the start sword is still lifted.
	row.at = "lift"
	data.Trial.Upgrades.SharpStart = META.Upgrades.Rows.SharpStart.MaxLevel
	task.wait(GAPS.Training_SetClass + 0.02)
	TrainingService.SetClass(p, LoadoutService.ClassOf(match, p))
	waitUp(match, p)
	task.wait(SETTLE)
	row.lifted = InventoryService.HasKind(p, "Sword")
	if row.lifted ~= META.Upgrades.SharpStartItem[T.LoadoutMode] then
		table.insert(row.fails, "the start sword was not lifted: " .. tostring(row.lifted))
	end
	row.at = "buy"
	standNear(p, match, match:WorldAt(ARENA.ShopCell.X, 1, ARENA.ShopCell.Z))
	task.wait(Config.Remote.PurchaseGap + 0.02)
	if not ShopService.Purchase(p, "diamondsword") then
		table.insert(row.fails, "the shop refused the Diamond Sword")
	end
	InventoryService.SelectItem(p, DIAMOND)
	task.wait(SETTLE)
	expect("bought", DIAMOND, DIAMOND)
	row.at = "die"
	if not dieAndReturn(p, match) then
		table.insert(row.fails, "no death and return")
	end
	expect("died", DIAMOND, DIAMOND)
	putBack()
	row.at = "upgrades row"
	standNear(p, match, match:WorldAt(ARENA.UpgradesCell.X, 1, ARENA.UpgradesCell.Z))
	data.Trial.Upgrades.ToughSkin = META.Upgrades.Rows.ToughSkin.MaxLevel - 1
	task.wait(Config.Remote.PurchaseGap + 0.02)
	if not ShopService.Purchase(p, "upgrade_ToughSkin") then
		table.insert(row.fails, "the Upgrades row was refused")
	end
	task.wait(SETTLE)
	expect("row", DIAMOND, DIAMOND)
	putBack()
	row.at = "given"
	give(p, "IronSword")
	task.wait(SETTLE)
	expect("given", DIAMOND, "IronSword")
	if not dieAndReturn(p, match) then
		table.insert(row.fails, "no second death and return")
	end
	expect("given died", DIAMOND, "IronSword")
	if InventoryService.Count(p, "IronSword") ~= 1 then
		table.insert(row.fails, "the given sword is gone")
	end
end

-- In a real Bed Wars match, for one call: no Trial, so Sharp Start does what it always did there.
handlers.t71Real = function()
	local p = player()
	local match: any = MatchService.GetMatch(p)
	if not match or match.Mode.Id ~= T.LoadoutMode then
		return { ok = false, error = "not in Bed Wars" }
	end
	local meta = match.Data.Meta
	match.Data.Meta = true
	InventoryService.ReplaceKind(p, "Sword", DIAMOND)
	LoadoutService.ApplySpawn(match, p)
	evidence.C71Real = {
		trial = match.Data.Trial ~= nil,
		level = LoadoutService.UpgradeLevel(match, p, "SharpStart"),
		sword = InventoryService.HasKind(p, "Sword"),
	}
	match.Data.Meta = meta
	return { ok = true, evidence = evidence.C71Real }
end

CHECKS.C71 = function()
	local row, real = drive.sharp, evidence.C71Real
	if not row or not row.finished or not real then
		return result(false, "needs tRun { drive = 'sharp' } finished, then t71Real in Bed Wars")
	end
	local fails = table.clone(row.fails)
	if real.trial then
		table.insert(fails, "the real match has a Trial")
	end
	if real.level > 0 and real.sword ~= META.Upgrades.SharpStartItem[T.LoadoutMode] then
		table.insert(fails, "a real match's Sharp Start changed: " .. tostring(real.sword))
	end
	return result(
		#fails == 0,
		"lifted=%s steps=[%s] real=%s level=%d failed=[%s]",
		tostring(row.lifted),
		table.concat(row.steps, ", "),
		tostring(real.sword),
		real.level,
		failList(fails)
	)
end

-- ─── C72: the block limit ──────────────────────────────────────────────────

local function placedIn(match: any): (number, number)
	local placed, all = 0, 0
	VoxelService.ForEachInArena(match.Arena.Id, function(record: any)
		all += 1
		if record.Placed then
			placed += 1
		end
	end)
	return placed, all
end

local function placeAt(p: Player, match: any, x: number): (boolean, string)
	return VoxelService.Request(p, "Place", Grid.Key(match:Cell(x, 0, LIMIT_Z)), Vector3.yAxis)
end

-- With the limit lowered, for speed: up to it, a held button's worth of refusals, one freed by a break.
local function limitDrive(p: Player, match: any, row: { [string]: any })
	local realLimit = T.MaxPlacedBlocks
	row.fails = {}
	local function fault(text: string)
		table.insert(row.fails, text)
	end
	local ok, err = pcall(function()
		standAt(p, match.Data.Spawn)
		give(p, "Wool")
		row.at = "to the limit"
		local start = placedIn(match)
		row.start = start
		T.MaxPlacedBlocks = start + #LIMIT_CELLS
		row.placedToLimit = 0
		for _, x in LIMIT_CELLS do
			task.wait(ACTION_GAP)
			local placed, reason = placeAt(p, match, x)
			if placed then
				row.placedToLimit += 1
			else
				fault("x=" .. x .. " " .. reason)
			end
		end
		row.at = "held"
		local wool = InventoryService.Count(p, "Wool")
		row.refused = 0
		for _ = 1, LIMIT_BURST do
			task.wait(ACTION_GAP)
			local placed, reason = placeAt(p, match, LIMIT_FREE_X)
			if not placed and reason == "rule" then
				row.refused += 1
			elseif placed then
				fault("placed past the limit")
				break
			else
				fault("refused for " .. reason)
			end
		end
		if InventoryService.Count(p, "Wool") ~= wool and row.refused == LIMIT_BURST then
			fault("a refused block cost wool")
		end
		row.placedAfterBurst = placedIn(match)
		-- Long enough for a second line, then a few more that must not add a third.
		task.wait(T.LimitNoticeSeconds + 0.1)
		for _ = 1, 3 do
			task.wait(ACTION_GAP)
			placeAt(p, match, LIMIT_FREE_X)
		end
		row.at = "break one"
		local record = match:GetBlock(LIMIT_CELLS[2], 1, LIMIT_Z)
		if not record then
			fault("no block to break")
		else
			local needed = Items.BreakTime(record.Type, "Wool")
			VoxelService.Request(p, "BreakStart", record.Key)
			task.wait(needed + 0.05)
			local broke, why = VoxelService.Request(p, "Break", record.Key)
			row.broke = broke
			if not broke then
				fault("break " .. why)
			end
		end
		row.placedAfterBreak = placedIn(match)
		task.wait(ACTION_GAP)
		row.freed = placeAt(p, match, LIMIT_FREE_X)
		task.wait(ACTION_GAP)
		row.heldAgain = not placeAt(p, match, LIMIT_NEXT_X)
		row.placedEnd = placedIn(match)
	end)
	T.MaxPlacedBlocks = realLimit
	if not ok then
		error(err)
	end
end

local function limitSamples(match: any, p: Player, fn: any, cell: Vector3): { [string]: number }
	local total, most = 0, 0
	for _ = 1, LIMIT_SAMPLES do
		local from = os.clock()
		fn(match, p, cell)
		local ms = (os.clock() - from) * 1000
		total += ms
		most = math.max(most, ms)
	end
	return { mean = total / LIMIT_SAMPLES, max = most }
end

-- At the real limit: the last placement it allows and the first it refuses, and what CanPlace costs there.
local function limitRealDrive(p: Player, match: any, row: { [string]: any })
	row.fails = {}
	local realCanPlace = ModeAny.CanPlace
	local lastMs = 0
	ModeAny.CanPlace = function(...: any): any
		local from = os.clock()
		local answer = realCanPlace(...)
		lastMs = (os.clock() - from) * 1000
		return answer
	end
	local ok, err = pcall(function()
		row.at = "filling"
		local need = T.MaxPlacedBlocks - 1 - placedIn(match)
		local made = 0
		for x = -LIMIT_FILL_RADIUS, LIMIT_FILL_RADIUS do
			for z = -LIMIT_FILL_RADIUS, LIMIT_FILL_RADIUS do
				if made < need and not match:GetBlock(x, LIMIT_FILL_Y, z) then
					match:SetBlock(x, LIMIT_FILL_Y, z, "Wool", { Placed = true })
					made += 1
					if made % LIMIT_FILL_BATCH == 0 then
						task.wait()
					end
				end
			end
		end
		row.at = "at the limit"
		standAt(p, match.Data.Spawn)
		InventoryService.SelectItem(p, "Wool")
		task.wait(SETTLE)
		local probe = match:Cell(LIMIT_REAL_X, 1, LIMIT_Z)
		row.before = placedIn(match)
		row.allowedMs = limitSamples(match, p, realCanPlace, probe)
		task.wait(ACTION_GAP)
		local placed, reason = placeAt(p, match, LIMIT_REAL_X)
		row.lastPlaced, row.lastReason, row.lastMs = placed, reason, lastMs
		row.at500, row.records = placedIn(match)
		task.wait(ACTION_GAP)
		local over, why = placeAt(p, match, LIMIT_REAL_X - 1)
		row.overPlaced, row.overReason, row.overMs = over, why, lastMs
		local over2 = match:Cell(LIMIT_REAL_X - 1, 1, LIMIT_Z)
		row.refusedMs = limitSamples(match, p, realCanPlace, over2)
		row.limit = T.MaxPlacedBlocks
	end)
	ModeAny.CanPlace = realCanPlace
	if not ok then
		error(err)
	end
end

CHECKS.C72 = function()
	local row, real, client = drive.limit, drive.limitReal, evidence.C72Client
	if not row or not row.finished or not real or not real.finished or not client then
		return result(
			false,
			"needs C72Watch, tRun limit, C72Client's evidence, then tRun limitReal, all in Training"
		)
	end
	local fails = table.clone(row.fails)
	for _, text in real.fails do
		table.insert(fails, text)
	end
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	want(
		row.placedToLimit == #LIMIT_CELLS,
		"placed " .. tostring(row.placedToLimit) .. " to the limit"
	)
	want(row.refused == LIMIT_BURST, "refused " .. tostring(row.refused) .. " of " .. LIMIT_BURST)
	want(row.placedAfterBurst == row.start + #LIMIT_CELLS, "the count moved past the limit")
	want(client.count == 2, "limit lines " .. tostring(client.count) .. ", want 2")
	want(client.seen == true, "the limit line never showed")
	want(row.broke == true, "breaking one failed")
	want(row.placedAfterBreak == row.start + #LIMIT_CELLS - 1, "a break freed nothing")
	want(row.freed == true, "placing did not come back")
	want(row.heldAgain == true, "the limit did not come back")
	want(real.limit == 500, "the real limit is " .. tostring(real.limit))
	want(real.lastPlaced == true, "the last block was refused: " .. tostring(real.lastReason))
	want(real.at500 == real.limit, "at the limit the count is " .. tostring(real.at500))
	want(
		real.overPlaced == false and real.overReason == "rule",
		"the block past it was not refused"
	)
	return result(
		#fails == 0,
		"start=%d toLimit=%d refused=%d/%d lines=%d seen=%s freed=%s again=%s real=%d last=%s over=%s records=%d allow=%.3fms/%.3fms refuse=%.3fms/%.3fms place=%.3fms overPlace=%.3fms failed=[%s]",
		row.start or -1,
		row.placedToLimit or -1,
		row.refused or -1,
		LIMIT_BURST,
		client.count or -1,
		tostring(client.seen),
		tostring(row.freed),
		tostring(row.heldAgain),
		real.limit or -1,
		tostring(real.lastPlaced),
		tostring(real.overReason),
		real.records or -1,
		real.allowedMs and real.allowedMs.mean or -1,
		real.allowedMs and real.allowedMs.max or -1,
		real.refusedMs and real.refusedMs.mean or -1,
		real.refusedMs and real.refusedMs.max or -1,
		real.lastMs or -1,
		real.overMs or -1,
		failList(fails)
	)
end

-- ─── C73: the selected item after a death ──────────────────────────────────

local function selectedDrive(p: Player, match: any, row: { [string]: any })
	row.fails = {}
	row.at = "the hole"
	InventoryService.Clear(p)
	InventoryService.Give(p, "IronSword", 1)
	InventoryService.Give(p, "Wool", 1)
	InventoryService.Give(p, PICK, 1)
	InventoryService.SelectItem(p, "Wool")
	-- The last wool goes by being placed, which leaves the hole.
	local fault = usePlace(p, match, "Wool")
	if fault then
		table.insert(row.fails, fault)
	end
	InventoryService.SelectItem(p, PICK)
	task.wait(SETTLE)
	row.before = handRow(p)
	local slots = InventoryService.Snapshot(p)
	if slots[1] == false or slots[2] ~= false or slots[3] == false then
		table.insert(row.fails, "no hole in the hotbar to start from")
	end
	if row.before.hand ~= PICK or row.before.index ~= 3 then
		table.insert(row.fails, "the pick is not in hand in slot 3")
	end
	row.at = "die"
	if not dieAndReturn(p, match) then
		table.insert(row.fails, "no death and return")
	end
	row.after = handRow(p)
	local after = InventoryService.Snapshot(p)
	if after[1] == false or after[2] == false or (after[2] :: any).Id ~= PICK then
		table.insert(row.fails, "the hotbar did not come back closed up")
	end
	if row.after.hand ~= PICK or row.after.held ~= PICK then
		table.insert(
			row.fails,
			string.format(
				"hand %s held %s in slot %s",
				tostring(row.after.hand),
				tostring(row.after.held),
				tostring(row.after.index)
			)
		)
	end
end

CHECKS.C73 = function()
	local row, client = drive.selected, evidence.C73Client
	if not row or not row.finished or not client then
		return result(
			false,
			"needs tRun { drive = 'selected' } finished, then C73Client's evidence"
		)
	end
	local fails = table.clone(row.fails)
	if client.selected ~= PICK then
		table.insert(fails, "the client holds " .. tostring(client.selected))
	end
	return result(
		#fails == 0,
		"before=%s@%s after=%s@%s held=%s client=%s@%s failed=[%s]",
		tostring(row.before and row.before.hand),
		tostring(row.before and row.before.index),
		tostring(row.after and row.after.hand),
		tostring(row.after and row.after.index),
		tostring(row.after and row.after.held),
		tostring(client.selected),
		tostring(client.index),
		failList(fails)
	)
end

-- ─── C74: a start that throws ──────────────────────────────────────────────

local trials: { [string]: { [string]: any } } = {}

-- The next entry throws once: early, in Spawning; late, once Playing with the player on the way in; left, in
-- Spawning, after the player has gone.
handlers.t74Arm = function(args)
	local p = player()
	local phase = args.phase
	local row: { [string]: any } = { threw = 0, before = counts() }
	trials[phase] = row
	stage({ reset = false })
	local spawnAll, start = ModeAny.SpawnAll, ModeAny.Start
	local function throw(match: any)
		ModeAny.SpawnAll, ModeAny.Start = spawnAll, start
		row.threw += 1
		row.state = match.State
		error("C74: a planned error")
	end
	if phase == "early" then
		ModeAny.SpawnAll = throw
	elseif phase == "late" then
		ModeAny.Start = throw
	else
		ModeAny.SpawnAll = function(match: any)
			spawnAll(match)
			MatchService.LeaveMatch(p)
			throw(match)
		end
	end
	return { ok = true, phase = phase, before = row.before }
end

handlers.t74After = function(args)
	local p = player()
	local row = trials[args.phase]
	if not row then
		return { ok = false, error = "no t74Arm for this phase" }
	end
	row.queued = QueueService.GetQueue(p)
	row.inMatch = MatchService.GetMatch(p) ~= nil
	row.after = counts()
	local root = Participant.Root(p)
	row.hubDistance = if root
		then (root.Position - LobbyService.SpawnCFrame().Position).Magnitude
		else nil
	QueueService.Leave(p)
	row.done = true
	return { ok = true, queued = row.queued, inMatch = row.inMatch, after = row.after }
end

-- A real entry after them all: the seat and the dummies are free.
handlers.t74Seat = function()
	local p = player()
	evidence.C74Seat = { entered = ownMatch(p) ~= nil, arenas = TrainingService.ArenaCount() }
	return { ok = true, evidence = evidence.C74Seat }
end

-- Control only: what the broken build leaves behind, so the next phase can run.
handlers.t74Clear = function()
	for _, match in MatchService.ListMatches() do
		if match.Mode.Id == T.ModeId then
			MatchService.Close(match)
		end
	end
	return { ok = true, arenas = TrainingService.ArenaCount() }
end

CHECKS.C74 = function()
	local fails: { string } = {}
	local parts: { string } = {}
	for phase, evidenceId in TRIAL_PHASES do
		local row, client = trials[phase], evidence[evidenceId]
		local function want(ok: boolean, text: string)
			if not ok then
				table.insert(fails, phase .. ": " .. text)
			end
		end
		if not row or not row.done or not client then
			want(false, "not run")
		else
			want(row.threw == 1, "threw " .. row.threw)
			want(client.notified == true, "no failure notice")
			want(
				client.banner ~= nil and string.lower(client.banner) == string.lower(T.Copy.Failed),
				"banner " .. tostring(client.banner)
			)
			want(client.back == true and client.mode == nil, "still in " .. tostring(client.mode))
			want((client.walkSpeed or 0) > 0 and client.anchored == false, "cannot move")
			want((client.walked or 0) >= WALK_MIN, "walked " .. tostring(client.walked))
			want((row.hubDistance or math.huge) < HUB_NEAR, "not in the hub")
			want(row.queued == "Duels", "could not queue: " .. tostring(row.queued))
			want(row.inMatch == false, "still has a match")
			for key, value in row.before do
				if key ~= "workspaceParts" and row.after[key] ~= value then
					want(false, key .. " " .. tostring(value) .. " -> " .. tostring(row.after[key]))
				end
			end
			table.insert(
				parts,
				string.format(
					"%s state=%s arenas=%d bots=%d walked=%.1f queue=%s",
					phase,
					tostring(row.state),
					row.after.arenas,
					row.after.bots,
					client.walked or -1,
					tostring(row.queued)
				)
			)
		end
	end
	local seat = evidence.C74Seat
	if not seat or not seat.entered or seat.arenas ~= 1 then
		table.insert(fails, "no real entry afterwards")
	end
	table.sort(parts)
	return result(
		#fails == 0,
		"%s seat=%s failed=[%s]",
		table.concat(parts, "; "),
		tostring(seat and seat.entered),
		failList(fails)
	)
end

-- ─── C75-C81: the camera, the hold, the gate and the hand ──────────────────

local placeMark = 0

-- Stands the player on the arena's spawn with wool in hand, and starts counting what the server placed.
handlers.tPlaceStage = function()
	local p = player()
	local match = ownMatch(p)
	if not match then
		return { ok = false, error = "not in Training" }
	end
	standAt(p, match.Data.Spawn)
	give(p, "Wool")
	placeMark = #log.actions
	return { ok = true, wool = InventoryService.Count(p, "Wool") }
end

handlers.tPlaceCount = function()
	local p = player()
	local placed, refused = 0, 0
	for i = placeMark + 1, #log.actions do
		local e = log.actions[i]
		if e.actor == p and e.action == "Place" then
			if e.result == "ok" then
				placed += 1
			else
				refused += 1
			end
		end
	end
	return { ok = true, placed = placed, refused = refused }
end

handlers.t75Die = function()
	local p = player()
	local match = MatchService.GetMatch(p)
	return { ok = match ~= nil and dieAndReturn(p, match) }
end

handlers.t75End = function()
	local p = player()
	local match: any = MatchService.GetMatch(p)
	if match then
		match:End({ p }, "Harness end")
	end
	return { ok = match ~= nil }
end

local function rowsByLabel(rows: { any }): { [string]: any }
	local out: { [string]: any } = {}
	for _, row in rows do
		if row.label then
			out[row.label] = row
		end
	end
	return out
end

CHECKS.C75 = function()
	local client = evidence.C75Client
	if not client then
		return result(
			false,
			"needs C75Watch, each mode started and stopped, then C75Client's evidence"
		)
	end
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local labels = rowsByLabel(client.rows)
	local start = labels.start
	want(start ~= nil, "no starting row")
	local seen: { string } = {}
	local hubs, worst = 0, 0
	for _, row in client.rows do
		if row.label == "match" then
			table.insert(seen, row.mode)
			want(row.cameraMode == "LockFirstPerson", row.mode .. " camera " .. row.cameraMode)
			want(row.view == "First" and row.shown == true, row.mode .. " hand not up")
			want(row.zoom < 1, row.mode .. " zoom " .. row.zoom)
			want(
				row.mouseIcon == false and row.crosshair == true,
				row.mode .. " arrow or crosshair"
			)
		elseif row.label == "hub" then
			hubs += 1
			want(row.cameraMode == "Classic", "hub camera " .. row.cameraMode)
			want(row.min == start.min and row.max == start.max, "hub limits not restored")
			local off = math.abs(row.zoom - start.zoom)
			worst = math.max(worst, off)
			want(
				off <= HUB_ZOOM_SLACK,
				string.format("hub zoom %.2f, was %.2f", row.zoom, start.zoom)
			)
			want(row.mouseIcon == true and row.crosshair == false, "hub arrow or crosshair")
		end
	end
	for _, id in CAMERA_MODES do
		want(table.find(seen, id) ~= nil, "no row for " .. id)
	end
	local queue = labels.queue
	want(
		queue ~= nil and queue.mode == nil and queue.cameraMode == "Classic",
		"queueing moved the camera"
	)
	local death = client.death
	local dead, back = death and death.dead, death and death.back
	want(dead ~= nil and dead.cameraMode == "LockFirstPerson", "not locked while dead")
	want(dead ~= nil and dead.crosshair == false and dead.mouseIcon == true, "crosshair while dead")
	want(back ~= nil and back.cameraMode == "LockFirstPerson", "not locked after respawn")
	want(back ~= nil and back.shown == true and back.crosshair == true, "no hand after respawn")
	local over = labels.over
	want(over ~= nil and over.view == "Over" and over.mode ~= nil, "no end phase with Mode set")
	want(
		over ~= nil and over.cameraMode == "Classic" and over.shown == false,
		"still first person at the end"
	)
	want(over ~= nil and over.zoom > 5, "the end phase's camera is not out")
	want(over ~= nil and over.mouseIcon == true and over.crosshair == false, "no arrow at the end")
	return result(
		#fails == 0,
		"modes=%d hubs=%d startZoom=%.2f worstHubOff=%.2f queue=%s dead=%s back=%s over=%s failed=[%s]",
		#seen,
		hubs,
		if start then start.zoom else -1,
		worst,
		if queue then queue.cameraMode else "none",
		if dead then dead.cameraMode else "none",
		if back then back.cameraMode else "none",
		if over then over.view else "none",
		failList(fails)
	)
end

CHECKS.C76 = function()
	local row = evidence.C76Client
	if not row or not row.done then
		return result(
			false,
			"needs C76Plan, a real press held through the plan and a real re-press, C76Client"
		)
	end
	local counted = handlers.tPlaceCount({})
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	want(row.hold >= 3, "held still it placed " .. row.hold)
	want(row.corrections >= 5, "small corrections placed " .. row.corrections)
	want(row.bridgingBefore == true, "not bridging before the turn")
	want(row.after == 0, "still placed " .. row.after .. " past the limit")
	want(row.bridgingAfter == false, "still bridging past the limit")
	want(row.heldThrough == true, "the button was let go early")
	want(row.repressed >= 2, "a re-press placed " .. row.repressed)
	want(counted.placed > 0, "the server placed nothing")
	return result(
		#fails == 0,
		"hold=%d corrections=%d turning=%d after=%d repress=%d server=%d/%d failed=[%s]",
		row.hold,
		row.corrections,
		row.turning,
		row.after,
		row.repressed,
		counted.placed,
		counted.refused,
		failList(fails)
	)
end

CHECKS.C77 = function()
	local client = evidence.C77Client
	if not client then
		return result(
			false,
			"needs the t3 rows from the real wheel, click and drags, then C77Client"
		)
	end
	local labels = rowsByLabel(client.rows)
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local s, w, c, d, f, h, b =
		labels.t3start,
		labels.t3wheel,
		labels.t3click,
		labels.t3drag,
		labels.t3fast,
		labels.t3hold,
		labels.t3back
	if not (s and w and c and d and f and h and b) then
		return result(false, "a t3 row is missing")
	end
	want(s.view == "Third" and s.cameraMode == "Classic", "not in the third-person view")
	want(s.min == s.max and math.abs(s.zoom - s.min) < 1, "the zoom is not held")
	want(s.mouseIcon == true and s.crosshair == false, "arrow or crosshair")
	want(s.mouseBehavior ~= "LockCenter", "the mouse is not free")
	want(
		math.abs(w.zoom - s.zoom) < 0.25,
		string.format("the wheel moved the zoom %.2f->%.2f", s.zoom, w.zoom)
	)
	want(w.slot ~= s.slot, "the wheel did not change the slot")
	want(c.placed - w.placed == 1, "a click placed " .. (c.placed - w.placed))
	want(d.placed == c.placed, "a drag placed " .. (d.placed - c.placed))
	want(math.abs(d.yaw - c.yaw) > 5, "the drag did not turn the view")
	want(f.placed == d.placed, "a fast drag placed " .. (f.placed - d.placed))
	want(h.placed == f.placed, "a long still hold placed " .. (h.placed - f.placed))
	want(b.view == "First" and b.cameraMode == "LockFirstPerson", "the button did not come back")
	return result(
		#fails == 0,
		"zoom=%.2f wheel=%.2f slot=%d->%d click=%d drag=%d(%.0fdeg) fast=%d(%.0fdeg) hold=%d failed=[%s]",
		s.zoom,
		w.zoom,
		s.slot,
		w.slot,
		c.placed - w.placed,
		d.placed - c.placed,
		math.abs(d.yaw - c.yaw),
		f.placed - d.placed,
		math.abs(f.yaw - d.yaw),
		h.placed - f.placed,
		failList(fails)
	)
end

CHECKS.C78 = function()
	local client = evidence.C78Client
	if not client then
		return result(false, "needs the w rows from a real wheel in first person, then C78Client")
	end
	local labels = rowsByLabel(client.rows)
	local a, u, d = labels.w_before, labels.w_up, labels.w_down
	if not (a and u and d) then
		return result(false, "a w row is missing")
	end
	local fails: { string } = {}
	if a.view ~= "First" or a.zoom >= 1 then
		table.insert(fails, "not in first person")
	end
	if u.slot == a.slot or d.slot == u.slot then
		table.insert(fails, "the wheel did not change the slot")
	end
	if
		math.abs(u.zoom - a.zoom) > 0.1
		or math.abs(d.zoom - a.zoom) > 0.1
		or not (u.shown and d.shown)
	then
		table.insert(
			fails,
			string.format("the wheel moved the zoom %.2f %.2f %.2f", a.zoom, u.zoom, d.zoom)
		)
	end
	return result(
		#fails == 0,
		"slot=%d->%d->%d zoom=%.2f,%.2f,%.2f failed=[%s]",
		a.slot,
		u.slot,
		d.slot,
		a.zoom,
		u.zoom,
		d.zoom,
		failList(fails)
	)
end

handlers.t79Stage = function()
	local p = player()
	local match = ownMatch(p)
	if not match then
		return { ok = false, error = "not in Training" }
	end
	standNear(p, match, match:WorldAt(ARENA.ShopCell.X, 1, ARENA.ShopCell.Z))
	evidence.C79Wool = { before = InventoryService.Count(p, "Wool") }
	return { ok = true, wool = evidence.C79Wool.before }
end

handlers.t79Bought = function()
	local row = evidence.C79Wool
	if row then
		row.after = InventoryService.Count(player(), "Wool")
	end
	return { ok = row ~= nil, row = row }
end

CHECKS.C79 = function()
	local client, wool = evidence.C79Client, evidence.C79Wool
	if not client or not wool or not wool.after then
		return result(
			false,
			"needs t79Stage, the real shop open, click and close, t79Bought, C79Client"
		)
	end
	local labels = rowsByLabel(client.rows)
	local closed, open, again = labels.s_closed, labels.s_open, labels.s_again
	if not (closed and open and again) then
		return result(false, "an s row is missing")
	end
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	for _, row in { closed, again } do
		want(row.mouseIcon == false and row.crosshair == true, row.label .. " arrow or crosshair")
		want(row.mouseBehavior == "LockCenter", row.label .. " mouse " .. row.mouseBehavior)
		want(row.aimOffDeg < 0.5, row.label .. " crosshair off the view's centre")
		want(row.aimRayOffDeg < 0.5, row.label .. " the aim is off the crosshair")
	end
	want(
		open.modal == true and open.mouseIcon == true and open.crosshair == false,
		"the shop did not free the arrow"
	)
	want(wool.after > wool.before, "the real click bought nothing")
	return result(
		#fails == 0,
		"closed icon=%s cross=%s at %.1f,%.1f crossOff=%.3f aimOff=%.3f; open icon=%s cross=%s; wool %d->%d failed=[%s]",
		tostring(closed.mouseIcon),
		tostring(closed.crosshair),
		closed.crosshairX,
		closed.crosshairY,
		closed.aimOffDeg,
		closed.aimRayOffDeg,
		tostring(open.mouseIcon),
		tostring(open.crosshair),
		wool.before,
		wool.after,
		failList(fails)
	)
end

local walk: { [string]: any } = {}

local function gateModel(): Instance?
	return workspace.Map[T.Gate.Parent]:FindFirstChild(T.Gate.Name)
end

-- What the gate's parts share space with, floors and characters aside.
local function gateClashes(gate: Instance): { string }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { gate, workspace:FindFirstChild("VoxelBots") or gate }
	local floor = yardRows().Floor
	local names: { string } = {}
	for _, part in gate:GetDescendants() do
		if part:IsA("BasePart") then
			for _, other in workspace:GetPartBoundsInBox(part.CFrame, part.Size, params) do
				local character = other:FindFirstAncestorOfClass("Model")
				local human = character and character:FindFirstChildOfClass("Humanoid")
				if other.Name ~= floor and not human then
					table.insert(names, part.Name .. "/" .. other.Name)
				end
			end
		end
	end
	return names
end

-- From points on the walkway to the old entrance's opening: how many of the lines the gate stands on.
local function gateBlocks(gate: Instance): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { gate }
	local hits = 0
	local yard = yardRows()
	for _, eye in yard.Eyes do
		for y = 203, 212, 3 do
			for z = yard.EntranceZ[1], yard.EntranceZ[2], 2 do
				local aim = Vector3.new(yard.EntranceX, y, z)
				if workspace:Raycast(eye, aim - eye, params) then
					hits += 1
				end
			end
		end
	end
	return hits
end

-- A control: the gate moved back to where it stood. It takes the same turn the other way to put it back.
handlers.t80OldGate = function(args)
	local gate = gateModel()
	if not gate or not gate:IsA("Model") then
		return { ok = false, error = "no gate" }
	end
	local yard = yardRows()
	local here = CFrame.lookAt(yard.GatePosition, yard.GatePosition + yard.GateFacing)
	local old = CFrame.lookAt(yard.OldPosition, yard.OldPosition + yard.OldFacing)
	local move = if args.on then old * here:Inverse() else here * old:Inverse()
	gate:PivotTo(move * gate:GetPivot())
	return { ok = true, blocks = gateBlocks(gate) }
end

-- Follows the root from the hub: a real walk moves no further than a walk can between samples.
handlers.t80Begin = function()
	local p = player()
	walk = { samples = 0, maxStep = 0, nearEntrance = math.huge, from = nil, running = true }
	local row = walk
	local entrance = yardRows().EntranceMiddle
	local gate = gateModel()
	row.clashes = if gate then gateClashes(gate) else { "no gate" }
	row.blocks = if gate then gateBlocks(gate) else -1
	task.spawn(function()
		local last: Vector3? = nil
		while row.running do
			local root = Participant.Root(p)
			if root and p:GetAttribute("Mode") == nil then
				local at = root.Position
				row.from = row.from or at
				if last then
					row.maxStep = math.max(row.maxStep, (at - last).Magnitude)
				end
				last = at
				row.samples += 1
				row.nearEntrance =
					math.min(row.nearEntrance, (Vector3.new(at.X, 0, at.Z) - entrance).Magnitude)
				row.last = at
			end
			task.wait(WALK_SAMPLE_SECONDS)
		end
	end)
	return { ok = true, clashes = row.clashes, blocks = row.blocks }
end

handlers.t80End = function()
	local p = player()
	walk.running = false
	local match: any = ownMatch(p)
	walk.entered = match ~= nil and match.Source == "training"
	local gate = gateModel()
	local anchor = gate and gate:FindFirstChild("GatePromptAnchor", true)
	walk.toPrompt = if walk.last and anchor
		then (walk.last - (anchor :: BasePart).Position).Magnitude
		else -1
	walk.done = true
	return {
		ok = true,
		entered = walk.entered,
		samples = walk.samples,
		maxStep = walk.maxStep,
		nearEntrance = walk.nearEntrance,
		toPrompt = walk.toPrompt,
	}
end

CHECKS.C80 = function()
	if not walk.done then
		return result(false, "needs t80Begin in the hub, the real walk and real E, then t80End")
	end
	local fails: { string } = {}
	if #walk.clashes > 0 then
		table.insert(fails, "clashes " .. table.concat(walk.clashes, ", "))
	end
	if walk.blocks ~= 0 then
		table.insert(fails, "stands on " .. walk.blocks .. " sight lines to the old entrance")
	end
	if not walk.entered then
		table.insert(fails, "real E did not enter")
	end
	if walk.nearEntrance > 6 then
		table.insert(fails, string.format("never through the old gate: %.1f", walk.nearEntrance))
	end
	if walk.maxStep > WALK_MAX_STEP then
		table.insert(fails, string.format("not a walk: a step of %.1f", walk.maxStep))
	end
	if walk.toPrompt > T.Gate.PromptRange + T.Gate.PromptRangeSlack then
		table.insert(fails, string.format("out of the prompt's range: %.1f", walk.toPrompt))
	end
	return result(
		#fails == 0,
		"clashes=%d blocks=%d nearEntrance=%.1f maxStep=%.1f samples=%d toPrompt=%.1f entered=%s failed=[%s]",
		#walk.clashes,
		walk.blocks,
		walk.nearEntrance,
		walk.maxStep,
		walk.samples,
		walk.toPrompt,
		tostring(walk.entered),
		failList(fails)
	)
end

CHECKS.C81 = function()
	local client = evidence.C81Client
	if not client then
		return result(false, "needs a sword in hand in first person, then C81Client's evidence")
	end
	local rest = client.rest
	local fails: { string } = {}
	local function within(value: number, range: { number }, text: string)
		if value < range[1] or value > range[2] then
			table.insert(fails, string.format("%s %.2f", text, value))
		end
	end
	if not rest.shown then
		table.insert(fails, "no item up")
	else
		within(rest.handleX, HANDLE_X, "handle x")
		within(rest.handleY, HANDLE_Y, "handle y")
		within(rest.tipX, TIP_X, "tip x")
		within(rest.tipY, TIP_Y, "tip y")
		within(rest.flatOffDeg, FLAT_DEG, "flat")
		if rest.tipX <= rest.handleX then
			table.insert(fails, "the tip leans left of the handle")
		end
		if rest.partZToEye < 0 then
			table.insert(fails, "the art is mirrored: its back faces the eye")
		end
		for _, aspect in ASPECTS do
			if rest.widest > SCREEN_TOP * aspect then
				table.insert(fails, string.format("off the side at aspect %.2f", aspect))
			end
		end
		if rest.highest > SCREEN_TOP then
			table.insert(fails, "off the top")
		end
		if client.nearest <= client.nearPlane then
			table.insert(fails, string.format("a swing cuts the camera: %.3f", client.nearest))
		end
		if client.deepest >= WALL_CONTACT then
			table.insert(fails, string.format("a swing goes through a wall: %.3f", client.deepest))
		end
		-- No Texture on the fist's end is right while SkinLayout.Hidden keeps the arm's hand end
		-- bare: the part's own skin tone shows there (R2-S10-HANDEND).
		local fistV = client.fistFirstV
		if fistV == nil then
			if not SkinLayout.IsHidden("Right Arm", Enum.NormalId.Bottom) then
				table.insert(fails, "the fist has no skin Texture")
			end
		elseif fistV < FIST_SKIN_FROM then
			table.insert(fails, string.format("the fist shows sleeve: %.3f", fistV))
		end
	end
	-- The bow: at rest it stands with the others, and nothing it does leaves the screen or goes through a wall.
	local bow = evidence.C81Bow
	local bowRest = if bow then bow.rest else nil
	local bowFull: { [string]: any }? = nil
	if not bowRest or not bowRest.shown then
		table.insert(fails, "no bow at rest: run C81Bow with a bow in hand")
	else
		local function bowOnScreen(row: { [string]: any }, name: string)
			for _, aspect in ASPECTS do
				if row.widest > SCREEN_TOP * aspect then
					table.insert(fails, string.format("bow %s off the side at %.2f", name, aspect))
				end
			end
			if row.highest > SCREEN_TOP or row.lowest < -SCREEN_TOP then
				table.insert(fails, "bow " .. name .. " off the top or bottom")
			end
			if row.deepest >= WALL_CONTACT or row.nearest <= client.nearPlane then
				table.insert(
					fails,
					string.format("bow %s depth %.3f to %.3f", name, row.nearest, row.deepest)
				)
			end
		end
		within(bowRest.limbTiltDeg, { 0, BOW_LIMB_DEG }, "bow limbs off upright")
		within(bowRest.flatOffDeg, FLAT_DEG, "bow flat")
		within(bowRest.fistY, BOW_FIST_Y, "bow fist y")
		if bowRest.headDepth <= bowRest.fletchingDepth then
			table.insert(fails, "the bow's arrow points back at the player")
		end
		if bowRest.partZToEye < 0 then
			table.insert(fails, "the bow is mirrored: its back faces the eye")
		end
		bowOnScreen(bowRest, "at rest")
		for _, row in bow.poses do
			bowOnScreen(row, string.format("%s %.2f", row.pose, row.at))
			if row.pose == "BowDraw" and row.at == 1 then
				bowFull = row
			end
		end
		if not bowFull then
			table.insert(fails, "no bow at full draw")
		elseif math.sqrt(bowFull.headX ^ 2 + bowFull.headY ^ 2) > BOW_AIM_RADIUS then
			table.insert(
				fails,
				string.format("the drawn arrow aims off: %.2f,%.2f", bowFull.headX, bowFull.headY)
			)
		end
	end
	local bowShown: { [string]: any } = bowRest or {}
	local fullShown: { [string]: any } = bowFull or {}
	return result(
		#fails == 0,
		"item=%s handle=%.2f,%.2f tip=%.2f,%.2f flat=%.1fdeg side=%.2f widest=%.2f nearest=%.3f deepest=%.3f bow limbs=%.1fdeg flat=%.1fdeg side=%.2f fist=%.2f widest=%.2f full head=%.2f,%.2f failed=[%s]",
		tostring(rest.id),
		rest.handleX or -1,
		rest.handleY or -1,
		rest.tipX or -1,
		rest.tipY or -1,
		rest.flatOffDeg or -1,
		rest.partZToEye or 0,
		rest.widest or -1,
		client.nearest or -1,
		client.deepest or -1,
		bowShown.limbTiltDeg or -1,
		bowShown.flatOffDeg or -1,
		bowShown.partZToEye or 0,
		bowShown.fistY or -1,
		bowShown.widest or -1,
		fullShown.headX or -1,
		fullShown.headY or -1,
		failList(fails)
	)
end

-- ─── C83: the mouse in every menu ──────────────────────────────────────────

CHECKS.C83 = function()
	local client = evidence.C83Client
	if not client then
		return result(
			false,
			"needs the plan, the real clicks and the reveals, then C83Client's evidence"
		)
	end
	local fails: { string } = {}
	local rows = rowsByLabel(client.rows)
	local function locked(label: string)
		local row = rows[label]
		if not row then
			table.insert(fails, "no row " .. label)
		elseif row.far > MENU_LOCKED or row.guard then
			table.insert(fails, string.format("%s not locked: far %.0f", label, row.far))
		end
	end
	locked("none")
	locked("after")
	local freeRows = 0
	for _, label in MENU_LABELS do
		local row = rows[label]
		if not row then
			table.insert(fails, "no row " .. label)
		elseif row.panel ~= (MENU_WANTS[label] or label) then
			table.insert(fails, string.format("%s opened %s", label, tostring(row.panel)))
		elseif not row.guard or row.far < MENU_FREE then
			table.insert(fails, string.format("%s mouse stuck: far %.0f", label, row.far))
		else
			freeRows += 1
		end
	end
	local function closed(label: string)
		local row = rows[label]
		if not row or not row.closed then
			table.insert(fails, label .. ": the real click did not land")
		end
	end
	closed("closeClick")
	closed("reveal2d")
	closed("reveal3d")
	-- If a panel is up after a reveal, this says whether it was already open when the reveal began.
	local before: { string } = {}
	for _, row in client.revealBefore or {} do
		table.insert(before, (if row.twoD then "2d:" else "3d:") .. tostring(row.panel))
	end
	return result(
		#fails == 0,
		"free=%d/%d none=%.0f after=%.0f behavior=%s moments=[%s] openBeforeReveal=[%s] openAfter3d=%s failed=[%s]",
		freeRows,
		#MENU_LABELS,
		if rows.none then rows.none.far else -1,
		if rows.after then rows.after.far else -1,
		if rows.LockerPanel then rows.LockerPanel.behavior else "?",
		table.concat(client.moments or {}, ","),
		table.concat(before, ","),
		if rows.reveal3d then tostring(rows.reveal3d.panel or "none") else "?",
		failList(fails)
	)
end

-- ─── C84: one latch on a chest ─────────────────────────────────────────────

local function chestRows(match: any): { { [string]: any } }
	local rows: { { [string]: any } } = {}
	for index, chest in match.Data.Chests or {} do
		local part: BasePart = chest.Record.Part
		local textures: { Texture } = {}
		for _, child in part:GetChildren() do
			if child:IsA("Texture") then
				table.insert(textures, child)
			end
		end
		local want: Vector3
		if match.Mode.Id == T.ModeId then
			want = match.Data.Spawn.Position - part.Position
		else
			local team = match.TeamOrder[index]
			want = if team
				then team.Data.Spawn.Position - part.Position
				else part.Position - match:WorldAt(0, 1, 0)
		end
		want = Vector3.new(want.X, 0, want.Z).Unit
		local front = textures[1]
		rows[index] = {
			variant = part.MaterialVariant,
			textures = #textures,
			map = if front then front.Texture else "",
			face = if front then front.Face.Name else "",
			looks = if front then Vector3.FromNormalId(front.Face):Dot(want) else -1,
			color = part.Color:ToHex(),
			front = if front then front.Color3:ToHex() else "",
		}
	end
	return rows
end

-- Under the evidence table Init hands over, so the check reads what these handlers wrote.
local function chestEvidence(): { [string]: any }
	evidence.C84 = evidence.C84 or {}
	return evidence.C84
end

-- This mode's chests as they stand, under a name for the check.
handlers.t84Read = function(args)
	local match = MatchService.GetMatch(player())
	if not match then
		return { ok = false, error = "no match" }
	end
	chestEvidence()[args.name] = chestRows(match)
	return { ok = true, rows = chestEvidence()[args.name] }
end

-- Opens the first chest, through what the prompt calls, from beside it.
handlers.t84Open = function()
	local p = player()
	local match = MatchService.GetMatch(p)
	local chest = match and match.Data.Chests[1]
	if not chest then
		return { ok = false, error = "no chest" }
	end
	standAt(p, chest.Record.Part.CFrame + Vector3.new(0, 3, 0))
	task.wait(0.2)
	local ok = SkyWars.OpenChest(match, p, 1)
	chestEvidence().opened = chestRows(match)[1]
	chestEvidence().openedOk = ok
	return { ok = ok, row = chestEvidence().opened }
end

-- The server's own cube, for a held chest and Training's previews.
handlers.t84Cube = function()
	local cube = BlockCube.Build("Chest", 1, true)
	local fronts = 0
	for _, child in if cube then cube:GetChildren() else {} do
		if child:IsA("Texture") then
			fronts += 1
		end
	end
	chestEvidence().cubeFronts = fronts
	chestEvidence().cubeVariant = if cube then cube.MaterialVariant else ""
	if cube then
		cube:Destroy()
	end
	return { ok = true, fronts = fronts }
end

local chestPatch: { [string]: any }? = nil

-- A control. art: the chest as it was, the latch in its art on all six sides. tint: opening darkens the Part alone.
handlers.t84Control = function(args)
	local was = chestPatch
	if was then
		Blocks.Chest.Variant = was.Variant
		Blocks.Chest.FrontFace = was.FrontFace
		SkyWars.TintChest = was.TintChest
		chestPatch = nil
	end
	if args.art or args.tint then
		chestPatch = {
			Variant = Blocks.Chest.Variant,
			FrontFace = Blocks.Chest.FrontFace,
			TintChest = SkyWars.TintChest,
		}
		if args.art then
			Blocks.Chest.Variant = "VW_Chest"
			Blocks.Chest.FrontFace = nil
		end
		if args.tint then
			SkyWars.TintChest = function(record: any, color: Color3)
				record.Part.Color = color
			end
		end
	end
	return { ok = true, patched = chestPatch ~= nil }
end

CHECKS.C84 = function()
	local data = chestEvidence()
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local function oneLatch(name: string, rows: { any }?)
		if not rows or #rows == 0 then
			table.insert(fails, "no chests in " .. name)
			return
		end
		for index, row in rows do
			local label = name .. " " .. index
			want(row.variant == "VW_ChestSide", label .. " variant " .. row.variant)
			want(row.textures == 1, label .. " has " .. row.textures .. " faces")
			want(row.map == CHEST_FRONT_MAP, label .. " front " .. row.map)
			want(row.looks > 0.5, string.format("%s looks %.2f off its target", label, row.looks))
		end
	end
	oneLatch("sky", data.sky)
	oneLatch("training", data.training)
	local opened = data.opened
	want(opened ~= nil and data.openedOk == true, "the chest did not open")
	if opened then
		local dark = CHEST_OPEN_COLOR:ToHex()
		want(opened.color == dark, "opened part " .. opened.color)
		want(opened.front == dark, "opened front stayed " .. opened.front)
	end
	local refilled = data.refilled and data.refilled[1]
	want(refilled ~= nil and refilled.color == refilled.front, "the refill left the front apart")
	want(
		refilled ~= nil and refilled.color ~= CHEST_OPEN_COLOR:ToHex(),
		"the refill did not lighten it"
	)
	want(data.cubeFronts == 1, "the server's cube has " .. tostring(data.cubeFronts) .. " fronts")
	local cube = evidence.C84Client
	local function oneFront(faces: { [string]: string }?, text: string): (number, number)
		local fronts, sides = 0, 0
		for _, map in faces or {} do
			if map == CHEST_FRONT_MAP then
				fronts += 1
			elseif map == CHEST_SIDE_MAP then
				sides += 1
			end
		end
		want(
			fronts == 1 and sides == 5,
			string.format("%s: %d fronts %d sides", text, fronts, sides)
		)
		return fronts, sides
	end
	oneFront(cube and cube.held, "the held cube")
	local fronts, sides = oneFront(cube and cube.faces, "the panel's icon")
	return result(
		#fails == 0,
		"sky=%d training=%s opened=%s/%s cube=%s icon=%d+%d failed=[%s]",
		if data.sky then #data.sky else 0,
		if data.training and data.training[1] then data.training[1].face else "?",
		if opened then opened.color else "?",
		if opened then opened.front else "?",
		tostring(data.cubeFronts),
		fronts,
		sides,
		failList(fails)
	)
end

-- ─── C85: the hand through a swing ─────────────────────────────────────────

CHECKS.C85 = function()
	local client = evidence.SwingClient
	if not client then
		return result(false, "needs SwingWatch, a real click, then SwingClient's evidence")
	end
	local fails: { string } = {}
	local rows = client.rows
	local hidden, remade, swingFrames = 0, 0, 0
	local clickAt: number? = nil
	local worstReturn, worstAt = 0, -1
	for _, row in rows do
		if not row.shown then
			hidden += 1
		end
		remade = math.max(remade, row.remade or 0)
		if row.motion == "Swing" then
			swingFrames += 1
			clickAt = clickAt or row.t
		end
		if clickAt and row.t - clickAt >= SWING_RETURN_AFTER and (row.move or 0) > worstReturn then
			worstReturn, worstAt = row.move, row.t - clickAt
		end
	end
	if #rows < SWING_MIN_FRAMES then
		table.insert(fails, "only " .. #rows .. " frames")
	end
	if swingFrames == 0 then
		table.insert(fails, "no swing played")
	end
	if hidden > 0 then
		table.insert(fails, hidden .. " frames with no hand")
	end
	if remade > 0 then
		table.insert(fails, "the hand was made anew " .. remade .. " times")
	end
	if worstReturn > SWING_MOVE_LIMIT then
		table.insert(fails, string.format("the tip jumped %.3f at +%.2f s", worstReturn, worstAt))
	end
	return result(
		#fails == 0,
		"frames=%d swing=%d hidden=%d remade=%d worstReturn=%.3f at +%.2f failed=[%s]",
		#rows,
		swingFrames,
		hidden,
		remade,
		worstReturn,
		worstAt,
		failList(fails)
	)
end

-- ─── C86: a roll that lands in a match ─────────────────────────────────────

-- The Roll the crate service sends, on its own remote. Only the display hears it: nothing is granted.
handlers.t86Roll = function()
	Net.Get("Meta_Result"):FireClient(player(), "Roll", {
		crateId = "Wood",
		itemId = ROLL_ITEM,
		rarity = META.Cosmetics.Rows[ROLL_ITEM].Rarity,
		duplicate = false,
		refund = 0,
		currency = "HubGold",
	})
	return { ok = true }
end

CHECKS.C86 = function()
	local client = evidence.C86Client
	if not client then
		return result(false, "needs the Freeze, the Roll in a match, the return, then C86Client")
	end
	local labels = rowsByLabel(client.rows)
	local frozen, inMatch, back = labels.frozen, labels.inMatch, labels.back
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	want(frozen ~= nil and frozen.held == true, "Open did not hold the wallet")
	if inMatch then
		want(inMatch.mode ~= nil, "the Roll did not land in a match")
		want(not inMatch.reveal, "a reveal opened in the match")
		want(not inMatch.momentUp, "the reveal's moment is up in the match")
		want(not inMatch.guard, "the mouse was freed in the match")
		want(inMatch.missed == 1, "the roll is not waiting: " .. tostring(inMatch.missed))
		want(not inMatch.held and not inMatch.awaiting, "the wallet is still held")
	else
		table.insert(fails, "no row in the match")
	end
	local name = META.Cosmetics.Rows[ROLL_ITEM].Name
	if back then
		want(back.mode == nil, "not back in the hub")
		want(back.missed == 0, "the roll still waits: " .. tostring(back.missed))
		want(not back.reveal, "a reveal opened on the return")
	else
		table.insert(fails, "no row back in the hub")
	end
	local bannerShown = false
	for _, title in client.titles do
		bannerShown = bannerShown or string.lower(title) == string.lower(name) -- the kit sets it in capitals
	end
	want(bannerShown, "the banner never showed " .. name)
	return result(
		#fails == 0,
		"reveal=%s missed=%s held=%s guard=%s back missed=%s banner=[%s] failed=[%s]",
		if inMatch then tostring(inMatch.reveal) else "?",
		if inMatch then tostring(inMatch.missed) else "?",
		if inMatch then tostring(inMatch.held) else "?",
		if inMatch then tostring(inMatch.guard) else "?",
		if back then tostring(back.missed) else "?",
		table.concat(client.titles, ","),
		failList(fails)
	)
end

-- ─── C82: the hub's zoom with something behind the player ──────────────────

handlers.t82Stage = function()
	standAt(player(), yardRows().ZoomSpot)
	return { ok = true }
end

-- A wall of the named kind just behind the player, on the camera's side when it looks along -Z. No kind: it comes down.
handlers.t82Wall = function(args)
	local old = workspace:FindFirstChild(TEST_WALL)
	if old then
		old:Destroy()
	end
	local kind = TEST_WALL_KINDS[args.kind]
	local root = Participant.Root(player())
	if not kind or not root then
		return { ok = kind == nil }
	end
	local wall = if kind.truss then Instance.new("TrussPart") else Instance.new("Part")
	wall.Name = TEST_WALL
	wall.Anchored = true
	wall.Size = kind.size
	wall.Transparency = kind.transparency or 0
	wall.CanCollide = kind.noCollide ~= true
	wall.Position = root.Position + Vector3.new(0, 0, TEST_WALL_BEHIND + kind.size.Z / 2)
	wall.Parent = workspace
	return { ok = true }
end

CHECKS.C82 = function()
	local client = evidence.C82Client
	if not client then
		return result(false, "needs the legs played in the hub, then C82Client's evidence")
	end
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local function near(x: number, y: number): boolean
		return math.abs(x - y) <= ZOOM_TOLERANCE
	end
	local rows = rowsByLabel(client.rows)
	local function read(label: string, key: string): any
		local row = rows[label]
		return if row then row[key] else -1
	end
	-- The chosen zoom is what was asked for, and the camera in the open agrees: never the read being checked.
	for _, name in { "wall", "glass", "plain", "restart", "over0", "over100", "over1100", "first0" } do
		local open, after = rows[name .. "_open"], rows[name .. "_after"]
		if open and after then
			local chose = open.asked
			want(near(open.zoom, chose), string.format("%s not in the open: %.2f", name, open.zoom))
			want(after.view == "Hub", name .. " not back in the hub")
			want(
				near(after.hubZoom, chose),
				string.format("%s remembered %.2f, chose %.2f", name, after.hubZoom, chose)
			)
			want(
				near(after.zoom, chose),
				string.format("%s camera %.2f, chose %.2f", name, after.zoom, chose)
			)
		else
			table.insert(fails, "no rows for " .. name)
		end
	end
	local wall, glass = rows.wall_near, rows.glass_near
	want(
		wall ~= nil and wall.zoom < wall.asked - ZOOM_PULLED,
		"the wall did not pull the camera in"
	)
	want(wall ~= nil and wall.behind == true, "the read did not see the wall")
	want(glass ~= nil and near(glass.zoom, glass.asked), "the engine stopped at glass")
	want(glass ~= nil and glass.behind == false, "the read stopped at glass")
	want(read("restart_over", "view") == "Over", "the restart did not come from an end phase")
	for _, name in { "ghost", "truss" } do
		local row = rows["kind_" .. name]
		want(row ~= nil and near(row.zoom, row.asked), "the engine stopped at " .. name)
		want(row ~= nil and row.behind == false, "the read stopped at " .. name)
	end
	want(workspace:FindFirstChild(TEST_WALL) == nil, "the test wall is still up")
	return result(
		#fails == 0,
		"wall near=%.2f remembered=%.2f camera=%.2f; glass near=%.2f remembered=%.2f; plain remembered=%.2f camera=%.2f; restart over=%.2f remembered=%.2f; flips over0=%.2f over100=%.2f over1100=%.2f first0=%.2f; ghost=%.2f truss=%.2f post=%.2f behind=%s failed=[%s]",
		read("wall_near", "zoom"),
		read("wall_after", "hubZoom"),
		read("wall_after", "zoom"),
		read("glass_near", "zoom"),
		read("glass_after", "hubZoom"),
		read("plain_after", "hubZoom"),
		read("plain_after", "zoom"),
		read("restart_over", "zoom"),
		read("restart_after", "hubZoom"),
		read("over0_after", "hubZoom"),
		read("over100_after", "hubZoom"),
		read("over1100_after", "hubZoom"),
		read("first0_after", "hubZoom"),
		read("kind_ghost", "zoom"),
		read("kind_truss", "zoom"),
		read("kind_post", "zoom"),
		tostring(read("kind_post", "behind")),
		failList(fails)
	)
end

-- ─── Drives ────────────────────────────────────────────────────────────────

-- ─── C87-C91: the Minecraft bow ────────────────────────────────────────────

-- Numbers from the brief, written out here so a change to the rows has to agree with them.
local BOW_FULL_SPEED = 60 * Config.BLOCK
local BOW_GRAVITY = 20 * Config.BLOCK
local BOW_SPEED_TOLERANCE = 0.05 -- of the speed
local BOW_GRAVITY_TOLERANCE = 0.1 -- of gravity
local BOW_RANGE_TOLERANCE = 12 -- studs: an arrow's end is logged a frame after the raycast that found it
local BOW_SKIP_SAMPLES = 2 -- the first may be taken before the arrow's first step
local BOW_SETTLE = 1
local BOW_DRAW_SPEED = 0.2
local BOW_FOV_NARROW = 0.15
local BOW_HALF_SECONDS = 0.5
local BOW_FULL_SECONDS = 1.05
local BOW_COOLDOWN_WAIT = 3.05
local BOW_FLIGHT_WAIT = 8.5
local BOW_HELD_TOLERANCE = 0.15
local BOT_TRIES = 10 -- a detective bot should hit within this many arrows
local BOT_RANGE = 30 -- studs to the target
local BOT_FIRE_WAIT = 8 -- seconds for one arrow to be drawn, loosed and ended
local BOT_LANE_SIDE = 14 -- studs a walking target goes either side of the middle of its lane
local BOT_LANE_FLOOR = 10 -- studs below head height that there must be something to stand on
local BOT_SEARCH_STUDS = 120 -- how far from the arena's origin to look for a lane
local BOT_SEARCH_STEP = 6
local BOT_ROOM = Vector3.new(3, 3, 3) -- clear space around a head
local BOT_WALKING = 8 -- studs per second that count as walking across the line of fire

local bowLog: { { [string]: any } } = {}

local function onBowAction(e: { [string]: any })
	if e.action == "Shoot" then
		table.insert(
			bowLog,
			{ kind = "action", result = e.result, actor = e.actor, target = e.target }
		)
	end
end

local function onBowArrow(e: { [string]: any })
	local row = table.clone(e)
	row.kind = e.phase
	row.at = os.clock()
	table.insert(bowLog, row)
end

-- The Client chunk's row: what the server has seen so far.
handlers.tBowRow = function()
	local p = player()
	local humanoid = Participant.Humanoid(p)
	local results: { [string]: number } = {}
	local shots, ends = 0, 0
	local lastPower, lastHeld, lastHow = -1, -1, ""
	for _, row in bowLog do
		if row.kind == "action" and row.actor == p then
			results[row.result] = (results[row.result] or 0) + 1
		elseif row.kind == "shot" and row.actor == p then
			shots += 1
			lastPower, lastHeld = row.power, row.held
		elseif row.kind == "end" and row.actor == p then
			ends += 1
			lastHow = row.how
		end
	end
	local debug = BowService.Debug()
	return {
		results = results,
		shots = shots,
		ends = ends,
		lastPower = lastPower,
		lastHeld = lastHeld,
		lastHow = lastHow,
		started = debug.started,
		drawing = debug.drawing,
		arrows = debug.arrows,
		held = CombatService.BowHeld(p),
		walk = if humanoid then humanoid.WalkSpeed else -1,
	}
end

-- A check's control: breaks one rule of the bow on the real path, until it is called again with on = false.
local flightWas: { [string]: any }? = nil
handlers.tBowBreak = function(args)
	local name, on = args.name, args.on == true
	if name == "Flight" then
		if on and not flightWas then
			flightWas = { Speed = BowFlight.Speed, Gravity = BowFlight.Gravity }
			BowFlight.Speed *= 1.5
			BowFlight.Gravity = Vector3.zero
		elseif not on and flightWas then
			BowFlight.Speed, BowFlight.Gravity = flightWas.Speed, flightWas.Gravity
			flightWas = nil
		end
	elseif name == "MinDraw" then
		Config.Combat.Bow.MinDrawSeconds = if on then 0 else args.value
	elseif name == "Slack" then
		Config.Remote.ShotCooldownSlack = if on then 100 else args.value
	elseif name == "BotAim" then
		Config.Combat.Bow.BotAimSteps = if on then 0 else args.value
	else
		BowService._Break(name, on)
	end
	return { ok = true }
end

local function bowShot(p: any, seconds: number, aim: Vector3): (boolean, string)
	local ok, reason = CombatService.BowDraw(p, true)
	if not ok then
		return false, "draw " .. reason
	end
	task.wait(seconds)
	return CombatService.Shoot(p, aim)
end

-- The next end logged for this shooter after `mark`.
local function bowEndAfter(p: any, mark_: number, seconds: number): { [string]: any }?
	local found: { [string]: any }? = nil
	waitFor(seconds, function()
		for index = mark_ + 1, #bowLog do
			local row = bowLog[index]
			if row.kind == "end" and row.actor == p then
				found = row
				return true
			end
		end
		return false
	end)
	return found
end

local function lastShotAfter(p: any, mark_: number): { [string]: any }?
	for index = #bowLog, mark_ + 1, -1 do
		local row = bowLog[index]
		if row.kind == "shot" and row.actor == p then
			return row
		end
	end
	return nil
end

-- One arrow sampled from the server's own list until it lands: how fast it goes, and how fast it falls.
local function bowSamples(id: number): { { t: number, position: Vector3 } }
	local samples = {}
	local connection: RBXScriptConnection
	connection = game:GetService("RunService").Heartbeat:Connect(function()
		for _, arrow in BowService.Debug().flying do
			if arrow.id == id then
				table.insert(samples, { t = os.clock(), position = arrow.position })
			end
		end
	end)
	task.wait(BOW_FULL_SECONDS)
	connection:Disconnect()
	return samples
end

local function measure(p: any, seconds: number, direction: Vector3): { [string]: any }
	local mark_ = #bowLog
	local ok, reason = bowShot(p, seconds, direction)
	if not ok then
		return { error = reason }
	end
	local shot = lastShotAfter(p, mark_)
	if not shot then
		return { error = "no shot logged" }
	end
	local samples = bowSamples(shot.id)
	local count = #samples
	if count < 8 then
		return { error = "samples " .. count }
	end
	local a, b, c =
		samples[1 + BOW_SKIP_SAMPLES],
		samples[math.floor((count + BOW_SKIP_SAMPLES) / 2)],
		samples[count]
	local flat = Vector3.new(c.position.X - a.position.X, 0, c.position.Z - a.position.Z)
	local cosine = Vector3.new(direction.X, 0, direction.Z).Magnitude / direction.Magnitude
	local rise1 = (b.position.Y - a.position.Y) / (b.t - a.t)
	local rise2 = (c.position.Y - b.position.Y) / (c.t - b.t)
	-- Where it came down, against the brief's numbers written out.
	local landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
	local rangeOff = -1
	local range = -1
	if landed then
		local t = landed.seconds
		local speed = shot.power * BOW_FULL_SPEED
		local want = shot.origin
			+ direction.Unit * (speed * t)
			- Vector3.yAxis * (0.5 * BOW_GRAVITY * t * t)
		rangeOff = (landed.position - want).Magnitude
		local flew = landed.position - shot.origin
		range = Vector3.new(flew.X, 0, flew.Z).Magnitude
	end
	return {
		rangeOff = rangeOff,
		range = range,
		how = if landed then landed.how else "none",
		held = shot.held,
		power = shot.power,
		samples = count,
		speed = flat.Magnitude / (c.t - a.t) / cosine,
		gravity = -(rise2 - rise1) / ((c.t - a.t) / 2),
		seconds = c.t - a.t,
		drop = 0.5 * BOW_GRAVITY * (c.t - a.t) ^ 2,
	}
end

local function bowFlightDrive(p: Player, match: any, row: { [string]: any })
	give(p, "Gun")
	local spawnAt = match.Data.Spawn
	standAt(p, spawnAt)
	task.wait(0.2)
	local head = Participant.Head(p)
	if not head then
		table.insert(row.fails, "no head")
		return
	end
	local upAndOut = (spawnAt.LookVector + Vector3.new(0, 0.5, 0)).Unit
	row.at = "half"
	row.half = measure(p, BOW_HALF_SECONDS, upAndOut)
	task.wait(BOW_COOLDOWN_WAIT)
	row.at = "full"
	row.full = measure(p, BOW_FULL_SECONDS, upAndOut)
	task.wait(BOW_COOLDOWN_WAIT)

	row.at = "block"
	local mark_ = #bowLog
	local ok, reason = bowShot(p, BOW_FULL_SECONDS, spawnAt.LookVector + Vector3.new(0, -1, 0))
	local landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
	row.block = {
		ok = ok,
		reason = reason,
		how = if landed then landed.how else "none",
		part = if landed then landed.part else "",
	}
	task.wait(BOW_COOLDOWN_WAIT)

	row.at = "character"
	local dummy = freshDummy(match)
	local root = Participant.Root(dummy.Bot)
	if root then
		standNear(p, match, root.Position)
		task.wait(0.2)
	end
	local victimHead = Participant.Head(dummy.Bot)
	head = Participant.Head(p)
	if victimHead and head then
		mark_ = #bowLog
		local before = #log.damage
		ok, reason = bowShot(p, BOW_FULL_SECONDS, victimHead.Position - head.Position)
		landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
		task.wait(0.1)
		row.character = {
			ok = ok,
			reason = reason,
			how = if landed then landed.how else "none",
			victim = if landed then landed.victim == dummy.Bot else false,
			damage = damageSince(before, p, dummy.Bot, "shot"),
		}
		-- A weak arrow that lands still counts in full.
		task.wait(BOW_COOLDOWN_WAIT)
		dummy = freshDummy(match)
		root = Participant.Root(dummy.Bot)
		if root then
			standNear(p, match, root.Position)
			task.wait(BOW_SETTLE) -- it has only just come back, and the aim is taken before the draw
		end
		mark_ = #bowLog
		before = #log.damage
		head = Participant.Head(p)
		victimHead = Participant.Head(dummy.Bot)
		if head and victimHead then
			ok, reason = bowShot(
				p,
				BOW_HALF_SECONDS,
				victimHead.Position - head.Position + Vector3.new(0, 0.5, 0)
			)
			landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
			task.wait(0.1)
			row.weak = {
				ok = ok,
				how = if landed then landed.how else "none",
				damage = damageSince(before, p, dummy.Bot, "shot"),
			}
		end
		-- Aimed at a limb, the kind of part a walk-through rule would miss.
		task.wait(BOW_COOLDOWN_WAIT)
		dummy = freshDummy(match)
		root = Participant.Root(dummy.Bot)
		if root then
			standNear(p, match, root.Position)
			task.wait(0.2)
		end
		local character = Participant.Character(dummy.Bot)
		local limb = character and character:FindFirstChild("Right Leg")
		head = Participant.Head(p)
		if limb and limb:IsA("BasePart") and head then
			mark_ = #bowLog
			ok, reason = bowShot(p, BOW_FULL_SECONDS, limb.Position - head.Position)
			landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
			row.limb = {
				ok = ok,
				collide = limb.CanCollide,
				how = if landed then landed.how else "none",
				part = if landed then landed.part else "",
			}
		end
	end
	task.wait(BOW_COOLDOWN_WAIT)

	row.at = "shooter"
	standAt(p, spawnAt)
	task.wait(0.2)
	local humanoid = Participant.Humanoid(p)
	local healthBefore = if humanoid then humanoid.Health else -1
	mark_ = #bowLog
	ok, reason = bowShot(p, BOW_FULL_SECONDS, Vector3.yAxis)
	landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
	task.wait(0.1)
	humanoid = Participant.Humanoid(p)
	row.shooter = {
		ok = ok,
		reason = reason,
		how = if landed then landed.how else "none",
		seconds = if landed then landed.seconds else -1,
		healthBefore = healthBefore,
		healthAfter = if humanoid then humanoid.Health else -1,
	}
	row.arrowsAfter = BowService.Debug().arrows
end

-- Where along `direction` a character can stand in the open at this height, up to `wanted` studs off.
local function openSpot(from: Vector3, wanted: number): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = game:GetService("CollectionService")
		:GetTagged(Config.Character.Rig.Tag)
	local best, bestRoom = Vector3.xAxis, -1
	for turn = 0, 7 do
		local direction = CFrame.Angles(0, turn * math.pi / 4, 0).LookVector
		local hit = workspace:Raycast(from, direction * wanted, params)
		local room = if hit then hit.Distance else wanted
		if room > bestRoom then
			best, bestRoom = direction, room
		end
	end
	return from + best * math.max(0, math.min(wanted, bestRoom - 4))
end

-- A lane a target can walk across: `wanted` studs off, in sight from `from` and clear from end to end, with a floor.
local function openLane(from: Vector3, wanted: number): (Vector3?, Vector3?)
	local rigs = game:GetService("CollectionService"):GetTagged(Config.Character.Rig.Tag)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = rigs
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = rigs
	-- A ray that starts inside a wall never sees it.
	local function roomAt(point: Vector3): boolean
		return #workspace:GetPartBoundsInBox(CFrame.new(point), BOT_ROOM, overlap) == 0
	end
	if not roomAt(from) then
		return nil, nil
	end
	for turn = 0, 7 do
		local direction = CFrame.Angles(0, turn * math.pi / 4, 0).LookVector
		local spot = from + direction * wanted
		local across = direction:Cross(Vector3.yAxis)
		local clear = workspace:Raycast(
			spot - across * BOT_LANE_SIDE,
			across * (2 * BOT_LANE_SIDE),
			params
		) == nil
		for _, point in { spot, spot + across * BOT_LANE_SIDE, spot - across * BOT_LANE_SIDE } do
			clear = clear
				and roomAt(point)
				and workspace:Raycast(from, point - from, params) == nil
				and workspace:Raycast(point, Vector3.new(0, -BOT_LANE_FLOOR, 0), params) ~= nil
		end
		if clear then
			return spot, across
		end
	end
	return nil, nil
end

local function placeOnGround(who: any, at: Vector3, match: any)
	local root = Participant.Root(who)
	if root then
		standAt(who, CFrame.new(at))
		root.AssemblyLinearVelocity = Vector3.zero
	end
	waitUp(match, who)
end

local function roleIn(match: any, wanted: string): any
	for _, who in match.Players do
		local state = match.PlayerStates[who]
		if state and state.Data.Role == wanted then
			return who
		end
	end
	return nil
end

-- One Murder Mystery case with the player as detective: the murderer's kill, an innocent shot, or the shooter gone.
local function bowMurderDrive(p: Player, row: { [string]: any }, case: string)
	local match = MatchService.GetMatch(p)
	if not match then
		table.insert(row.fails, "no match")
		return
	end
	if case == "matchEnd" then
		-- One arrow stuck in a block and one in the air, for whatever ends the match next.
		InventoryService.SelectItem(p, "Gun")
		task.wait(0.3)
		local mark_ = #bowLog
		bowShot(p, BOW_HALF_SECONDS, Vector3.new(0.3, -1, 0))
		row.floor = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT) ~= nil
		task.wait(BOW_COOLDOWN_WAIT)
		bowShot(p, BOW_FULL_SECONDS, Vector3.yAxis)
		row.loose = BowService.Debug().arrows
		return
	end
	local target: any = nil
	if case == "murderer" then
		target = roleIn(match, "Murderer")
	else
		for _, who in match.Players do
			if who ~= p and match.PlayerStates[who].Data.Role ~= "Murderer" then
				target = who
				break
			end
		end
	end
	InventoryService.SelectItem(p, "Gun")
	task.wait(0.3)
	local head, targetRoot = Participant.Head(p), Participant.Root(target)
	if not head or not targetRoot then
		table.insert(row.fails, "no head or target")
		return
	end
	local spot = openSpot(head.Position, BOT_RANGE / 2)
	placeOnGround(target, spot, match)
	task.wait(0.4)
	head = Participant.Head(p)
	local targetHead = Participant.Head(target)
	if not head or not targetHead then
		table.insert(row.fails, "no heads after placing")
		return
	end
	local mark_ = #bowLog
	local before = #log.damage
	local ok, reason = CombatService.BowDraw(p, true)
	row.drew = ok
	task.wait(BOW_FULL_SECONDS)
	head = Participant.Head(p)
	targetHead = Participant.Head(target)
	local aim = if head and targetHead then targetHead.Position - head.Position else Vector3.zAxis
	ok, reason = CombatService.Shoot(p, aim)
	row.released, row.reason = ok, reason
	if case == "deadShooter" then
		-- Before the arrow can have got there.
		local humanoid = Participant.Humanoid(p)
		if humanoid then
			humanoid.Health = 0
		end
	end
	local landed = bowEndAfter(p, mark_, BOW_FLIGHT_WAIT)
	task.wait(0.6)
	row.how = if landed then landed.how else "none"
	row.damage = damageSince(before, p, target, "shot")
	row.victimAlive = match:IsAlive(target)
	row.shooterAlive = match:IsAlive(p)
	row.state = match.State
	row.headline = match.Headline
	row.arrows = BowService.Debug().arrows
end

handlers.tBowMurder = function(args)
	local p = player()
	local row: { [string]: any } = { fails = {} }
	drive.bowMurder = drive.bowMurder or {}
	drive[args.case] = row
	drive.bowMurder[args.case] = row
	task.spawn(function()
		local ok, err = pcall(bowMurderDrive, p, row, args.case)
		if not ok then
			table.insert(row.fails, "drive error: " .. tostring(err))
			row.error = tostring(err)
		end
		row.finished = true
	end)
	return { ok = true }
end

-- A detective bot and the murderer, standing or walking across its line of fire.
local function bowBotsDrive(p: Player, row: { [string]: any }, walking: boolean)
	local match = MatchService.GetMatch(p)
	local detective = match and roleIn(match, "Detective")
	local murderer = match and roleIn(match, "Murderer")
	if not match or not detective or not murderer then
		table.insert(row.fails, "needs a detective bot and a murderer in a match")
		return
	end
	local head = Participant.Head(detective)
	if not head then
		table.insert(row.fails, "no head")
		return
	end
	-- Somewhere with a clear lane: this map is full of walls, so look over all of it at this height.
	local from: Vector3 = head.Position
	local spot, across = openLane(from, BOT_RANGE)
	local origin = match.Arena.Origin
	for x = -BOT_SEARCH_STUDS, BOT_SEARCH_STUDS, BOT_SEARCH_STEP do
		for z = -BOT_SEARCH_STUDS, BOT_SEARCH_STUDS, BOT_SEARCH_STEP do
			if not spot then
				local candidate = Vector3.new(origin.X + x, head.Position.Y, origin.Z + z)
				if workspace:Raycast(candidate, Vector3.new(0, -BOT_LANE_FLOOR, 0)) then
					from = candidate
					spot, across = openLane(from, BOT_RANGE)
				end
			end
		end
	end
	if not spot or not across then
		table.insert(row.fails, "no clear lane anywhere")
		return
	end
	placeOnGround(detective, from, match)
	placeOnGround(murderer, spot, match)
	row.range = (spot - from).Magnitude
	row.hows = {}
	local ends = { spot + across * BOT_LANE_SIDE, spot - across * BOT_LANE_SIDE }
	local other: any = nil
	for _, who in match.Players do
		if who ~= detective and who ~= murderer and who ~= p then
			other = who
			break
		end
	end
	local leg = 1
	local function walkOn()
		if walking and other then
			placeOnGround(other, ends[leg], match)
			BotService.SetCommand(murderer, { Kind = "Approach", Target = other, Distance = 4 })
		end
	end
	row.tries, row.hit, row.maxWalk = 0, false, 0
	walkOn()
	for try = 1, BOT_TRIES do
		row.at = "try " .. try
		local mark_ = #bowLog
		BotService.SetCommand(detective, { Kind = "Shoot", Target = murderer })
		local fired = waitFor(BOT_FIRE_WAIT, function()
			local root = Participant.Root(murderer)
			if root then
				local v = root.AssemblyLinearVelocity
				row.maxWalk = math.max(row.maxWalk, Vector3.new(v.X, 0, v.Z).Magnitude)
			end
			if walking and murderer.CommandStatus == "done" then
				leg = 3 - leg
				walkOn()
			end
			return detective.CommandStatus == "done"
				or string.sub(detective.CommandStatus or "", 1, 7) == "failed:"
		end)
		row.status = detective.CommandStatus
		local targetRoot = Participant.Root(murderer)
		local moving = if targetRoot
			then Vector3.new(
				targetRoot.AssemblyLinearVelocity.X,
				0,
				targetRoot.AssemblyLinearVelocity.Z
			).Magnitude
			else 0
		if not fired or row.status ~= "done" then
			table.insert(row.fails, "try " .. try .. " " .. tostring(row.status))
			break
		end
		-- BowDrawing seen on the way: the bot visibly draws.
		row.tries = try
		local landed = bowEndAfter(detective, mark_, BOW_FLIGHT_WAIT)
		table.insert(row.hows, if landed then landed.how else "none")
		if landed and landed.how == "character" and landed.victim == murderer then
			row.hit = true
			row.hitSpeed = moving
			break
		end
	end
	task.wait(0.5)
	row.state = match.State
	row.headline = match.Headline
end

handlers.tBowBots = function(args)
	local p = player()
	local row: { [string]: any } = { fails = {} }
	drive[args.name] = row
	task.spawn(function()
		local ok, err = pcall(bowBotsDrive, p, row, args.walking == true)
		if not ok then
			table.insert(row.fails, "drive error: " .. tostring(err))
			row.error = tostring(err)
		end
		row.finished = true
	end)
	return { ok = true }
end

local function bowRows(client: { [string]: any }): { [string]: any }
	local out: { [string]: any } = {}
	for _, row in client.rows do
		out[row.label] = row
	end
	return out
end

local function countResults(row: { [string]: any }): number
	local total = 0
	for _, count in row.server.results do
		total += count
	end
	return total
end

CHECKS.C87 = function()
	local client = evidence.C87Client
	if not client then
		return result(false, "needs the input script's rows, then C87Client's evidence")
	end
	local rows = bowRows(client)
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local seenHold = rows.hold or {}
	local seenBefore = rows.before or {}
	for _, label in
		{
			"before",
			"hold",
			"released",
			"cooling",
			"cooled",
			"released2",
			"tapBefore",
			"tapped",
			"afterTap",
			"released3",
			"switchHold",
			"switched",
			"switchUp",
			"menuHold",
			"menu",
			"menuUp",
			"deathHold",
			"dead",
			"deathUp",
			"endHold",
			"ended",
			"endUp",
			"refusedFlying",
			"refusedGone",
		}
	do
		if not rows[label] then
			return result(
				false,
				"no row %s; the hold: results %d then %d, drawing=%s breaking=%s motion=%s",
				label,
				if seenBefore.server then countResults(seenBefore) else -1,
				if seenHold.server then countResults(seenHold) else -1,
				tostring(seenHold.drawing),
				tostring(seenHold.breaking),
				tostring(seenHold.motion)
			)
		end
	end
	-- Nothing fires during a hold, with a block under the crosshair, and it fires on release.
	want(countResults(rows.hold) == countResults(rows.before), "something fired during the hold")
	want(rows.hold.drawing and rows.hold.attr, "no draw during the hold")
	want(rows.hold.hover, "the hold had no block under the crosshair")
	want(not rows.hold.breaking, "the hold is breaking a block")
	want(rows.hold.motion == "BowDraw", "the hand played " .. tostring(rows.hold.motion))
	want(rows.released.server.shots == rows.hold.server.shots + 1, "no shot on release")
	want(
		(rows.released.server.results.release or 0) == (rows.hold.server.results.release or 0) + 1,
		"no release in the log"
	)
	want(not rows.released.drawing and not rows.released.attr, "still drawn after release")
	-- Through a cooldown: nothing, then the draw, with the button down all along.
	want(not rows.cooling.drawing and not rows.cooling.attr, "drew during the cooldown")
	want(rows.cooling.server.started == rows.released.server.started, "the server started a draw")
	want(rows.cooled.drawing and rows.cooled.attr, "no draw once the cooldown ended")
	want(rows.cooled.sinceShot >= Items.Gun.Cooldown, "drew early")
	want(rows.released2.server.shots == rows.released.server.shots + 1, "no second shot")
	-- A tap: no shot, no cooldown spent, so the next press draws at once.
	want(rows.tapped.server.shots == rows.tapBefore.server.shots, "a tap shot")
	want(not rows.tapped.attr, "a tap left a draw")
	want(rows.tapped.sinceShot > rows.tapBefore.sinceShot, "a tap spent the cooldown")
	want(rows.afterTap.drawing and rows.afterTap.attr, "a tap held up the next draw")
	want(rows.released3.server.shots == rows.tapped.server.shots + 1, "the draw after a tap")
	-- Every cancel: gone at once, and letting go after it does nothing.
	for _, path in
		{
			{ "switchHold", "switched", "switchUp" },
			{ "menuHold", "menu", "menuUp" },
			{ "deathHold", "dead", "deathUp" },
			{ "endHold", "ended", "endUp" },
		}
	do
		local hold, cancelled, up = rows[path[1]], rows[path[2]], rows[path[3]]
		want(hold.drawing and hold.attr, path[1] .. " was not drawn")
		want(not cancelled.drawing and not cancelled.attr, path[2] .. " left it drawn")
		want(cancelled.server.shots == hold.server.shots, path[2] .. " shot")
		want(up.server.shots == hold.server.shots, path[3] .. " shot")
	end
	-- The shooter's arrow leaves at once, and goes away if the server refused it.
	want(rows.refusedFlying.flight.flying == 1, "no arrow left on the release")
	want(rows.refusedFlying.server.arrows == 0, "the server flew a refused arrow")
	want(rows.refusedGone.flight.parts == 0, "a refused arrow stayed")
	return result(
		#fails == 0,
		"results before/hold %d/%d shots %d->%d cooling started %d->%d cooled at %.2f tap shots %d->%d failed=[%s]",
		countResults(rows.before),
		countResults(rows.hold),
		rows.hold.server.shots,
		rows.released.server.shots,
		rows.released.server.started,
		rows.cooling.server.started,
		rows.cooled.sinceShot,
		rows.tapBefore.server.shots,
		rows.tapped.server.shots,
		failList(fails)
	)
end

CHECKS.C88 = function()
	local client = evidence.C88Client
	if not client then
		return result(false, "needs the authority script's rows, then C88Client's evidence")
	end
	local rows = bowRows(client)
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	for _, label in
		{
			"start",
			"noDraw",
			"instant",
			"nan",
			"inf",
			"short",
			"badTypes",
			"p25",
			"cooldown",
			"p50",
			"p100",
			"wrongItem",
			"changedItem",
			"spam",
		}
	do
		if not rows[label] then
			return result(false, "no row " .. label)
		end
	end
	local function server(label: string): { [string]: any }
		return rows[label].server
	end
	local function same(label: string, previous: string)
		want(server(label).shots == server(previous).shots, label .. " shot an arrow")
	end
	local function refused(label: string, previous: string, reason: string, text: string)
		same(label, previous)
		want(
			(server(label).results[reason] or 0) == (server(previous).results[reason] or 0) + 1,
			text
		)
	end
	refused("noDraw", "start", "nodraw", "a shot with no draw: no refusal")
	refused("instant", "noDraw", "early", "an instant release was not refused")
	refused("nan", "instant", "aim", "a NaN aim was not refused")
	want(not rows.nan.attr, "a NaN aim left the draw")
	refused("inf", "nan", "aim", "a huge aim was not refused")
	refused("short", "inf", "aim", "a zero aim was not refused")
	same("badTypes", "short")
	want(server("badTypes").started == server("short").started, "a string started a draw")
	for _, row in { { "p25", 0.25 }, { "p50", 0.5 }, { "p100", 1 } } do
		local s = server(row[1])
		local t = math.min(s.lastHeld, 1)
		local power = (t * t + 2 * t) / 3
		want(math.abs(s.lastPower - power) < 0.001, row[1] .. " power is not the server's clock's")
		want(math.abs(s.lastHeld - row[2]) < BOW_HELD_TOLERANCE, row[1] .. " held " .. s.lastHeld)
	end
	want(not rows.cooldown.attr, "a draw during the cooldown went through")
	want(server("cooldown").started == server("p25").started, "the server started a draw")
	same("wrongItem", "p100")
	want(not rows.wrongItem.attr, "a draw with the wrong item went through")
	same("changedItem", "wrongItem")
	want(
		server("spam").started - server("changedItem").started <= 2,
		"the limiter let through " .. (server("spam").started - server("changedItem").started)
	)
	return result(
		#fails == 0,
		"refused so far nodraw=%d early=%d aim=%d powers %.3f@%.2f %.3f@%.2f %.3f@%.2f spam started %d failed=[%s]",
		server("short").results.nodraw or 0,
		server("short").results.early or 0,
		server("short").results.aim or 0,
		server("p25").lastPower,
		server("p25").lastHeld,
		server("p50").lastPower,
		server("p50").lastHeld,
		server("p100").lastPower,
		server("p100").lastHeld,
		server("spam").started - server("changedItem").started,
		failList(fails)
	)
end

CHECKS.C89 = function()
	local row, client = drive.bowFlight, evidence.C89Client
	if not row or not row.finished or not client then
		return result(
			false,
			"needs tRun { drive = 'bowFlight' } finished, then C89Client's evidence"
		)
	end
	local fails: { string } = {}
	for _, text in row.fails or {} do
		table.insert(fails, text)
	end
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local function flight(name: string, measured: { [string]: any }?)
		if not measured or measured.error then
			table.insert(fails, name .. " " .. tostring(measured and measured.error))
			return
		end
		local t = math.min(measured.held, 1)
		local speed = (t * t + 2 * t) / 3 * BOW_FULL_SPEED
		want(
			math.abs(measured.speed - speed) <= speed * BOW_SPEED_TOLERANCE,
			string.format("%s speed %.1f, the equation says %.1f", name, measured.speed, speed)
		)
		want(
			math.abs(measured.gravity - BOW_GRAVITY) <= BOW_GRAVITY * BOW_GRAVITY_TOLERANCE,
			string.format("%s gravity %.1f", name, measured.gravity)
		)
	end
	flight("half", row.half)
	flight("full", row.full)
	want(row.block ~= nil and row.block.how == "block", "an arrow into the floor did not stop")
	want(
		row.character ~= nil
			and row.character.how == "character"
			and row.character.victim
			and row.character.damage == Config.Combat.DefaultShotDamage,
		"a dummy was not hit for the full damage"
	)
	want(
		row.weak ~= nil
			and row.weak.how == "character"
			and row.weak.damage == Config.Combat.DefaultShotDamage,
		"a weak arrow did not count in full"
	)
	want(row.limb ~= nil and row.limb.how == "character", "an arrow at a limb passed through")
	want(
		row.shooter ~= nil
			and row.shooter.how ~= "character"
			and row.shooter.healthAfter == row.shooter.healthBefore
			and row.shooter.seconds > 4,
		"the arrow straight up was not clean"
	)
	want(client.flight.stuckEver >= 1, "no arrow stuck in a block on the client")
	want(client.seen.steps >= 10, "the arrows were hardly seen to fly: " .. client.seen.steps)
	want(client.seen.minDot > 0.98, "an arrow did not point where it went: " .. client.seen.minDot)
	for _, measured in { row.half or {}, row.full or {} } do
		want(
			measured.rangeOff ~= nil
				and measured.rangeOff >= 0
				and measured.rangeOff <= BOW_RANGE_TOLERANCE,
			"an arrow landed " .. tostring(measured.rangeOff) .. " studs from the equation"
		)
	end
	want(
		type(client.lastStats) == "table" and client.lastStats[1] >= Config.Combat.DefaultShotDamage,
		"the DPS meter never heard of the arrow"
	)
	local half, full = row.half or {}, row.full or {}
	return result(
		#fails == 0,
		"half held=%.2f speed=%.1f g=%.1f range=%.0f off=%.1f full held=%.2f speed=%.1f g=%.1f range=%.0f off=%.1f block=%s dummy=%s/%s weak=%s limb=%s/%s up=%s pointing=%.3f over %d stuck=%d failed=[%s]",
		half.held or -1,
		half.speed or -1,
		half.gravity or -1,
		half.range or -1,
		half.rangeOff or -1,
		full.held or -1,
		full.speed or -1,
		full.gravity or -1,
		full.range or -1,
		full.rangeOff or -1,
		row.block and row.block.how or "?",
		row.character and row.character.how or "?",
		tostring(row.character and row.character.damage),
		tostring(row.weak and (row.weak.how .. "/" .. row.weak.damage)),
		row.limb and row.limb.how or "?",
		tostring(row.limb and row.limb.collide),
		row.shooter and row.shooter.how or "?",
		client.seen.minDot,
		client.seen.steps,
		client.flight.stuckEver,
		failList(fails)
	)
end

-- Murder Mystery's rules through an arrow, and nothing left at the end.
CHECKS.C89b = function()
	local cases = drive.bowMurder
	local client = evidence.C89bClient
	if
		not cases
		or not cases.murderer
		or not cases.innocent
		or not cases.deadShooter
		or not cases.matchEnd
		or not client
	then
		return result(
			false,
			"needs tBowMurder for murderer, innocent, deadShooter and matchEnd, then C89bClient's evidence just after that match ends"
		)
	end
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local killed, wrong, dead = cases.murderer, cases.innocent, cases.deadShooter
	want(killed.how == "character" and not killed.victimAlive, "the murderer was not killed")
	want(killed.state ~= "Playing", "the murderer's death did not end the match")
	want(wrong.how == "character" and not wrong.victimAlive, "the innocent was not hit")
	want(not wrong.shooterAlive, "shooting an innocent did not kill the shooter")
	want(dead.released == true and not dead.shooterAlive, "the shooter did not die mid-flight")
	want(dead.damage == 0 and dead.victimAlive, "a dead shooter got a free kill")
	want((cases.matchEnd.loose or 0) >= 1, "no arrow in the air when the match ended")
	want(client.flight.flying == 0 and client.flight.parts == 0, "arrows left on the client")
	want(BowService.Debug().arrows == 0, "arrows left on the server")
	return result(
		#fails == 0,
		"murderer=%s alive=%s state=%s innocent=%s shooterAlive=%s deadShooter how=%s damage=%.0f victimAlive=%s at the end: arrows %d then %d, client parts=%d failed=[%s]",
		tostring(killed.how),
		tostring(killed.victimAlive),
		tostring(killed.state),
		tostring(wrong.how),
		tostring(wrong.shooterAlive),
		tostring(dead.how),
		dead.damage or -1,
		tostring(dead.victimAlive),
		cases.matchEnd.loose or -1,
		BowService.Debug().arrows,
		client.flight.parts,
		failList(fails)
	)
end

CHECKS.C90 = function()
	local client = evidence.C90Client
	if not client then
		return result(false, "needs the input script's rows, then C90Client's evidence")
	end
	local rows = bowRows(client)
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local before = rows.before
	local hold = rows.hold
	if not before or not hold or not rows.cooled then
		return result(false, "no rows before, hold and cooled")
	end
	want(before.vmBow and not before.vmArrow, "at rest the bow should have its string and no arrow")
	want(math.abs(before.stringDot + 1) < 0.001, "the string is not straight at rest")
	want(hold.vmArrow, "no arrow on the bow during the hold")
	want(hold.stringDot > -0.995, "the string is not pulled during the hold")
	local power = math.min(hold.seconds, 1)
	local t = (power * power + 2 * power) / 3
	want(
		math.abs(hold.fov - before.fov * (1 - BOW_FOV_NARROW * t * t)) < before.fov * 0.03,
		string.format("field of view %.2f during the hold, %.2f at rest", hold.fov, before.fov)
	)
	want(
		math.abs(hold.server.walk - before.server.walk * BOW_DRAW_SPEED) < 0.01,
		string.format(
			"walk %.2f during the hold, %.2f at rest",
			hold.server.walk,
			before.server.walk
		)
	)
	for _, label in { "released", "tapped", "switched", "menu", "dead", "ended" } do
		local row = rows[label]
		if not row then
			table.insert(fails, "no row " .. label)
		else
			want(math.abs(row.fov - before.fov) < 0.01, label .. " field of view " .. row.fov)
			want(not row.vmArrow, label .. " left an arrow on the bow")
			want(row.nocked == 0, label .. " left an arrow on a rig")
			if row.vmBow then
				want(math.abs(row.stringDot + 1) < 0.001, label .. " left the string pulled")
			end
			want(
				row.server.walk > before.server.walk * BOW_DRAW_SPEED + 0.01 or row.server.walk < 0,
				label .. " left the walk slow: " .. row.server.walk
			)
		end
	end
	want(rows.released.server.walk == before.server.walk, "release did not restore the walk")
	return result(
		#fails == 0,
		"fov rest=%.2f hold=%.2f (t=%.2f) walk rest=%.2f hold=%.2f string rest=%.3f hold=%.3f failed=[%s]",
		before.fov,
		hold.fov,
		t,
		before.server.walk,
		hold.server.walk,
		before.stringDot,
		hold.stringDot,
		failList(fails)
	)
end

CHECKS.C91 = function()
	local standing, walking = drive.bowBotsStanding, drive.bowBotsWalking
	if not standing or not standing.finished or not walking or not walking.finished then
		return result(false, "needs tBowBots for standing and walking, finished")
	end
	local fails: { string } = {}
	for _, row in { standing, walking } do
		for _, text in row.fails do
			table.insert(fails, text)
		end
		if not row.hit then
			table.insert(fails, "no hit in " .. row.tries .. " arrows")
		end
		if row.state == "Playing" then
			table.insert(fails, "the murderer's death did not end the match")
		end
	end
	if walking.maxWalk < BOT_WALKING then
		table.insert(fails, "the walking target walked at " .. walking.maxWalk)
	end
	if walking.hit and (walking.hitSpeed or 0) < BOT_WALKING then
		table.insert(
			fails,
			string.format("the hit came with it at %.1f studs/s", walking.hitSpeed or 0)
		)
	end
	return result(
		#fails == 0,
		"limit %d arrows at %.0f studs: standing hit=%s in %d; walking hit=%s in %d, going %.1f at the release (%s) failed=[%s]",
		BOT_TRIES,
		standing.range or -1,
		tostring(standing.hit),
		standing.tries,
		tostring(walking.hit),
		walking.tries,
		walking.hitSpeed or -1,
		table.concat(walking.hows or {}, ","),
		failList(fails)
	)
end

CHECKS.C92 = function()
	local client = evidence.C92Client
	if not client then
		return result(false, "needs the stale-yes script's rows, then C92Client's evidence")
	end
	local rows = bowRows(client)
	local before, after, up, again = rows.before, rows.after, rows.up, rows.again
	if not before or not after or not up or not again then
		return result(false, "needs rows before, after, up and again")
	end
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	want(after.server.drawing == 0, "the server still has a draw nobody holds")
	want(after.server.walk == before.server.walk, "the walk is still slow: " .. after.server.walk)
	want(not after.attr, "BowDrawing is still set")
	want(up.server.shots == before.server.shots, "letting go shot")
	want(again.drawing and again.attr, "a new press could not draw")
	return result(
		#fails == 0,
		"server draws after=%d walk %.1f->%.1f attr=%s new press drawing=%s attr=%s shots %d->%d failed=[%s]",
		after.server.drawing,
		before.server.walk,
		after.server.walk,
		tostring(after.attr),
		tostring(again.drawing),
		tostring(again.attr),
		before.server.shots,
		up.server.shots,
		failList(fails)
	)
end

CHECKS.C93 = function()
	local client = evidence.C93Client
	if not client then
		return result(false, "needs the focus script's rows, then C93Client's evidence")
	end
	local rows = bowRows(client)
	local hold, lost, up = rows.hold, rows.lost, rows.up
	if not hold or not lost or not up then
		return result(false, "needs rows hold, lost and up")
	end
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	want(hold.drawing and hold.attr, "no draw to lose")
	want(not lost.drawing and not lost.attr and not lost.button, "focus lost left the draw on")
	want(lost.server.drawing == 0, "the server still has the draw")
	want(up.server.shots == hold.server.shots, "the next click's mouse-up shot")
	return result(
		#fails == 0,
		"drawing %s->%s button %s->%s server draws %d shots %d->%d failed=[%s]",
		tostring(hold.drawing),
		tostring(lost.drawing),
		tostring(hold.button),
		tostring(lost.button),
		lost.server.drawing,
		hold.server.shots,
		up.server.shots,
		failList(fails)
	)
end

-- ─── C94-C101: UI motion ───────────────────────────────────────────────────
-- The client measures and says what it found; these say whether all of it arrived, and read what only the server can.

local uiCounts: { [string]: number } = {}
local uiMarks: { [string]: number } = {}

handlers.tUiWatch = function(args)
	local name = args.remote
	if uiCounts[name] == nil then
		uiCounts[name] = 0
		Net.Get(name).OnServerEvent:Connect(function()
			uiCounts[name] += 1
		end)
	end
	return { ok = true, count = uiCounts[name] }
end

handlers.tUiMark = function(args)
	uiMarks[args.label] = uiCounts[args.remote] or 0
	return { ok = true, count = uiMarks[args.label] }
end

handlers.tUiFeed = function(args)
	local p = player()
	for index = 1, tonumber(args.count) or 1 do
		Net.Get("Hud_Notice")
			:FireClient(p, string.format("%s %d", args.text or "Line", index), "Kill", false)
		if args.gap then
			task.wait(args.gap)
		end
	end
	return { ok = true }
end

local function clientFails(id: string): (boolean, string)
	local client = evidence[id]
	if not client then
		return false, "no " .. id
	end
	if client.done ~= true then
		return false, id .. " did not finish"
	end
	if #client.fails > 0 then
		return false, id .. ": " .. failList(client.fails)
	end
	return true, id .. " clean"
end

local function uiCheck(ids: { string }): () -> Check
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

CHECKS.C94 = uiCheck({ "C94Clicks", "C94Client", "C94Menus" })
CHECKS.C96 = uiCheck({ "C96Client" })
CHECKS.C97 = uiCheck({ "C97Client" })
CHECKS.C98 = uiCheck({ "C98Client", "C98Feed" })
CHECKS.C99 = uiCheck({ "C99Client" })
CHECKS.C100 = uiCheck({ "C100Client" })
CHECKS.C101 = uiCheck({ "C101Client", "C101Idle" })
CHECKS.C103 = uiCheck({ "C103Client" })

CHECKS.C102 = function()
	local fails: { string } = {}
	local ok, note = clientFails("C102Client")
	if not ok then
		table.insert(fails, note)
	end
	local before, same = uiMarks.indexBefore, uiMarks.indexSame
	if before == nil or same == nil then
		table.insert(fails, "no Index_MarkSeen marks")
	elseif same ~= before + 1 then
		table.insert(fails, "Index_MarkSeen did not fire on the same page")
	end
	return result(
		#fails == 0,
		"Index_MarkSeen %s -> %s on the same page; failed=[%s]",
		tostring(before),
		tostring(same),
		failList(fails)
	)
end

CHECKS.C95 = function()
	local fails: { string } = {}
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local need = {
		"hubOpen",
		"hubOpenClick",
		"hubLeaveClick",
		"hubPressThrough",
		"shopBefore",
		"shopOpenClick",
		"shopLeaveClick",
	}
	for _, label in need do
		want(uiMarks[label] ~= nil, "no mark " .. label)
	end
	if #fails > 0 then
		return result(false, "%s", failList(fails))
	end
	want(
		uiMarks.hubOpenClick == uiMarks.hubOpen + 1,
		"the open panel's click did not land, so this proves nothing"
	)
	want(uiMarks.hubLeaveClick == uiMarks.hubOpenClick, "a click landed during the leave")
	want(
		uiMarks.hubPressThrough == uiMarks.hubLeaveClick,
		"a press begun before the close landed in the leave"
	)
	want(
		uiMarks.shopOpenClick == uiMarks.shopBefore + 1,
		"the open shop's click did not land, so this proves nothing"
	)
	want(
		uiMarks.shopLeaveClick == uiMarks.shopOpenClick,
		"a Buy click landed during the shop's leave"
	)
	return result(
		#fails == 0,
		"hub requests %d open %d click %d leave %d press-through; shop %d open %d leave; failed=[%s]",
		uiMarks.hubOpen,
		uiMarks.hubOpenClick,
		uiMarks.hubLeaveClick,
		uiMarks.hubPressThrough,
		uiMarks.shopOpenClick,
		uiMarks.shopLeaveClick,
		failList(fails)
	)
end

handlers.tRun = function(args)
	local p = player()
	local match = ownMatch(p)
	if not match then
		return { ok = false, error = "not in Training" }
	end
	local name = args.drive
	local row: { [string]: any } = {}
	drive[name] = row
	if name == "meter" then
		row.seenBefore = tonumber(args.seen) or 0
	end
	task.spawn(function()
		local ok, err = pcall(function()
			if name == "economy" then
				local phase = economy[args.phase]
				economyDrive(p, match, phase, args.short == true)
			elseif name == "items" then
				itemDrive(p, match, row)
			elseif name == "class" then
				classDrive(p, match, row)
			elseif name == "dummies" then
				dummyDrive(p, match, row)
			elseif name == "meter" then
				meterDrive(p, match, row, args.control == true)
			elseif name == "sharp" then
				sharpDrive(p, match, row)
			elseif name == "limit" then
				limitDrive(p, match, row)
			elseif name == "limitReal" then
				limitRealDrive(p, match, row)
			elseif name == "selected" then
				selectedDrive(p, match, row)
			elseif name == "bowFlight" then
				row.fails = {}
				bowFlightDrive(p, match, row)
			end
		end)
		if not ok then
			row.fails = row.fails or {}
			table.insert(row.fails, "drive error: " .. tostring(err))
			row.error = tostring(err)
		end
		row.finished = true
	end)
	return { ok = true, drive = name }
end

handlers.tPoll = function(args)
	local row = drive[args.drive]
	if not row then
		return { ok = false, error = "no such drive" }
	end
	return {
		ok = true,
		finished = row.finished == true,
		at = row.at,
		error = row.error,
		fails = row.fails,
	}
end

handlers.tState = function()
	local p = player()
	local match = ownMatch(p)
	return {
		ok = true,
		mode = p:GetAttribute("Mode"),
		source = if match then match.Source else nil,
		class = p:GetAttribute(T.ClassAttribute),
		fighter = p:GetAttribute(T.AttackerAttribute),
		arenas = TrainingService.ArenaCount(),
		debug = TrainingService.Debug(),
		wallet = {
			HubGold = StatsService.Read(p).HubGold,
			Gems = StatsService.Read(p).Gems,
			Xp = StatsService.Read(p).Xp,
			Class = StatsService.Read(p).Equipped.Class,
		},
		hotbar = InventoryService.Snapshot(p),
	}
end

-- ─── Init ──────────────────────────────────────────────────────────────────

function TrainingHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	evidence = deps.Evidence
	mark = deps.Mark
	assert(ServerStorage:FindFirstChild("VoxelTest"), "TrainingHarness runs in Studio only")
	MatchEvents.Connect("Damage", function(e)
		if recording then
			table.insert(log.damage, e)
		end
	end)
	MatchEvents.Connect("Death", function(e)
		table.insert(
			log.deaths,
			{ victim = e.victim, killer = e.killer, cause = e.cause, at = os.clock() }
		)
	end)
	MatchEvents.Connect("Action", function(e)
		table.insert(log.actions, e)
	end)
	MatchEvents.Connect("Action", onBowAction)
	MatchEvents.Connect("Arrow", onBowArrow)
	MatchEvents.Connect("ProfileOps", function(e)
		table.insert(log.ops, e)
	end)
	MatchEvents.Connect("MetaResult", function(e)
		table.insert(log.results, e)
	end)
	MatchEvents.Connect("MatchStarted", function(e)
		if e.match.Mode.Id == T.ModeId then
			table.insert(started, { Id = e.match.Id, Source = e.match.Source })
		end
	end)
	local wrapped: { [string]: (any) -> Check } = {}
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

return TrainingHarness
