--!strict
--[[
	FxHarness (Studio only)
	=======================
	C134, Slice 11's effects (roblox-architect-slice11-vfx.md, Checks), added to BotHarness the way FeelHarness adds
	C153. Loaded by MetaHarness. With Theme.KitArt on it adds C134: twelve marks, each running its control first, and
	ServerStorage.VoxelTest's FxMarks counts those passed (a mark passes only when its control failed and its real path
	passed). With it off nothing is added. The client halves come from Controllers.FxProbe and WardrobeProbe through
	clientEvidence.
	Commands:
	  t134Begin   from the hub: metaGrant { snapshot = true }, StatsService._Test.Grant of the 34 ids (the 21 Slice 11
	              rows, the 5 older trails and the 8 item hosts), then metaGrant's wear: Trail_Void and Head_PrismHalo
	  t134Match   a harness match (BotHarness's start: BedWars, one idle bot) with the bot moved BOT_OFFSET studs from
	              you onto ground
	  t134Kill    real damage through CombatService credited to you until the bot dies: the real Damage, GetKiller and
	              Death chain; it records what CosFxService sent
	  t134Win     match:End({ you }, "test"); it records what CosFxService sent
	  t134End     metaGrant { restore = true }, then Owned and Equipped compared with t134Begin's copy
	  check C134  the 12 marks: Rows, Caps, Trail, KillRange, KillRate, KillWho, KillClient, Aura, WinFx, Items, Room and
	              SwitchOff. The server's own readings run here, with fixture participants through
	              CosFxService._TestDeath and _TestEnd (dry: nothing is sent); every override is reset after
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local Wear = require(Shared:WaitForChild("Wear"))

-- Found, never waited for: a missing module fails MetaHarness's pcall at once instead of holding its Init.
local marksModule = script.Parent:FindFirstChild("WearHarnessMarks")
assert(
	marksModule and marksModule:IsA("ModuleScript"),
	"FxHarness needs VoxelTest.WearHarnessMarks"
)
local Marks = require(marksModule :: ModuleScript) :: any

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Kept = { cosmetics: { [string]: boolean }, equipped: { [string]: string } }
type Session = {
	kept: Kept,
	match: { Id: number, Bot: any }?,
	kill: { [string]: any }?,
	win: { [string]: any }?,
}

local META = Config.Meta
local COS = META.Cosmetics
local CHECK_ID = "C134"
local MARK_ATTRIBUTE = "FxMarks" -- on ServerStorage.VoxelTest: the C134 marks passed
local MARK_NAMES = {
	"Rows",
	"Caps",
	"Trail",
	"KillRange",
	"KillRate",
	"KillWho",
	"KillClient",
	"Aura",
	"WinFx",
	"Items",
	"Room",
	"SwitchOff",
}
local PROBES = {
	"C134Caps",
	"C134Trail",
	"C134Aura",
	"C134Items",
	"C134Kill",
	"C134Win",
	"C134Off",
	"C134Room",
	"C134RoomFlash",
}
-- The spec's 21 rows (Feature Design, Rows): Id, Slot, Name, Rarity, Set ("" for none), in table order.
local ROWS = {
	"Trail_Bubbles|DropTrail|Soap Bubbles|Common|",
	"Trail_Snow|DropTrail|Snow Flurry|Uncommon|Frost",
	"Trail_Petals|DropTrail|Blossom|Rare|",
	"Trail_Starlight|DropTrail|Starlight|Epic|Star",
	"Trail_Storm|DropTrail|Storm|Legendary|Storm",
	"KillFx_Poof|KillFx|Poof|Common|",
	"KillFx_Confetti|KillFx|Confetti Pop|Uncommon|",
	"KillFx_Leaves|KillFx|Leaf Pile|Rare|Autumn",
	"KillFx_Pumpkin|KillFx|Pumpkin Pop|Epic|Autumn",
	"KillFx_Thunder|KillFx|Thunderclap|Legendary|Storm",
	"KillFx_Star|KillFx|Starburst|Mythic|Star",
	"Aura_Fireflies|Aura|Fireflies|Uncommon|",
	"Aura_Leaves|Aura|Leaf Swirl|Rare|Autumn",
	"Aura_Frost|Aura|Frost Ring|Epic|Frost",
	"Aura_Ember|Aura|Hearth Glow|Legendary|Ember",
	"Aura_Void|Aura|Void Ring|Mythic|Void",
	"WinFx_Confetti|WinFx|Confetti Shower|Uncommon|",
	"WinFx_Fireworks|WinFx|Fireworks|Rare|",
	"WinFx_Gold|WinFx|Gold Rush|Epic|",
	"WinFx_Beam|WinFx|Victory Beam|Legendary|",
	"WinFx_Starfall|WinFx|Starfall Crown|Mythic|Star",
}
local OLD_TRAILS = { "Trail_Leaves", "Trail_Sparks", "Trail_Emerald", "Trail_Ember", "Trail_Void" }
-- Meta.Cosmetics.ItemFx (Feature Design): wear id, template, tier, name.
local ITEMS = {
	"Head_FlameHalo|Fx_Mythic_FlameHalo|Mythic|Ember Spiral",
	"Head_PrismHalo|Fx_Mythic_PrismHalo|Mythic|Prism Rays",
	"Cape_Starfall|Fx_Mythic_Starfall|Mythic|Meteor Shower",
	"Cape_Void|Fx_Mythic_Void|Mythic|Starwell",
	"Head_Crown|Fx_Legendary_Crown|Legendary|Gilded Gleam",
	"Head_EmberLanternCrown|Fx_Legendary_EmberLantern|Legendary|Lantern Drift",
	"Cape_Phoenix|Fx_Legendary_Phoenix|Legendary|Firefeathers",
	"Cape_Thunder|Fx_Legendary_Thunder|Legendary|Static Crackle",
}
-- The Budgets table (Feature Design, with roblox-architect-s11-f2-budgets.md's F2 rows): FxLive, FxQuiet, FxLow,
-- FxLowQuiet by template, then MIN, CosFx.TemplateLive(template, "Min", lowEnd) on both paths (D1). A template not
-- listed (Trail_Leaves, Sparks, Emerald, Ember and Starlight) is 0 throughout.
local BUDGETS: { [string]: { number } } = {
	Fx_KillFx_Poof = { 13, 13, 7, 7, 0 },
	Fx_KillFx_Confetti = { 17, 17, 9, 9, 0 },
	Fx_KillFx_Leaves = { 16, 16, 8, 8, 0 },
	Fx_KillFx_Pumpkin = { 17, 17, 8, 8, 0 },
	Fx_KillFx_Thunder = { 18, 18, 10, 10, 0 },
	Fx_KillFx_Star = { 18, 18, 10, 10, 0 },
	Fx_Aura_Fireflies = { 8, 8, 3.01, 3.01, 1 },
	Fx_Aura_Leaves = { 8, 8, 3.01, 3.01, 1 },
	Fx_Aura_Frost = { 8, 8, 3.01, 3.01, 1 },
	Fx_Aura_Ember = { 8, 8, 3, 3, 1 },
	Fx_Aura_Void = { 8, 8, 3.01, 3.01, 1 },
	Fx_WinFx_Confetti = { 22, 22, 10, 10, 0 },
	Fx_WinFx_Fireworks = { 24, 24, 15, 15, 0 },
	Fx_WinFx_Gold = { 23, 23, 11, 11, 0 },
	Fx_WinFx_Beam = { 21, 21, 11, 11, 0 },
	Fx_WinFx_Starfall = { 21, 21, 11, 11, 0 },
	Fx_Trail_Void = { 3, 3, 0, 0, 0 },
	Fx_Trail_Bubbles = { 3, 3, 0, 0, 0 },
	Fx_Trail_Snow = { 3, 3, 0, 0, 0 },
	Fx_Trail_Petals = { 3, 3, 0, 0, 0 },
	Fx_Trail_Storm = { 2.8, 2.8, 0, 0, 0 },
	Fx_Mythic_FlameHalo = { 12.87, 4.12, 6.44, 2.06, 0.96 },
	Fx_Mythic_PrismHalo = { 12.2, 3.6, 6.1, 1.8, 0.9 },
	Fx_Mythic_Starfall = { 11.6, 3.92, 5.8, 1.96, 1 },
	Fx_Mythic_Void = { 10.75, 3.95, 5.38, 1.98, 1 },
	Fx_Legendary_Crown = { 5.63, 1.7, 2.81, 0.85, 0.5 },
	Fx_Legendary_EmberLantern = { 5.32, 1.9, 2.66, 0.95, 0.5 },
	Fx_Legendary_Phoenix = { 5.95, 1.91, 2.97, 0.95, 0.5 },
	Fx_Legendary_Thunder = { 5.92, 1.5, 2.96, 0.75, 0.5 },
}
local MIN_COLUMN = 5 -- BUDGETS' MIN
-- CosFx.SceneSum by crowd (the players in range, you among them; R2-S11-F2 D3): live and low-end. The Room's one row
-- is its quotas' (crowd 1, the clone).
local CROWD: { [string]: { [number]: { number } } } = {
	Hub = {
		[6] = { 108.22, 39.18 },
		[8] = { 118.46, 45.30 },
		[12] = { 118.94, 57.54 },
		[16] = { 119.94, 59.51 },
		[24] = { 117.34, 59.47 },
	},
	MatchFight = { [8] = { 104.22, 45.24 }, [12] = { 105.10, 52.42 } },
	MatchWin = { [8] = { 104.22, 52.68 }, [12] = { 105.10, 52.44 } },
	Room = { [1] = { 89.87, 46.45 } },
}
-- CosFx.MaxCrowd: live and low-end.
local MAXCROWD: { [string]: { number } } = {
	Hub = { 49, 26 },
	MatchFight = { 55, 27 },
	MatchWin = { 34, 12 },
}
local CONTROL_CROWD = 24
local CONTROL_NOLEDGER = 200.38 -- SceneSum("Hub", false, CONTROL_CROWD) with CosFx._SetLedger(false)
local CLIENT_CROWDS = { "8", "12", "16", "24" } -- C134Caps' crowds (its evidence keys)
-- Test values (none is a game tunable).
local TOLERANCE = 0.011
local RANGE_FIXTURES = { 0, 60, 119.9, 120.1, 300 }
local RANGE_IN = 3 -- the first three are within KillFx.Range
local SPOT_TOLERANCE = 0.5
local MATCH_MODE = "BedWars" -- a death respawns while the bed stands, so the match outlives t134Kill
local BOT_OFFSET = 8
local GROUND_PROBE = 12 -- studs: how far down t134Match and t134Kill look for the floor
local KILL_DAMAGE = 1000
local WAIT_SECONDS = 5
local SETTLE = 0.3
local RATE_TIMES = { 0, 0.2, 0.6 } -- seconds: one killer's deaths for KillRate
local SECOND_KILLER_AT = 0.1
local FIXTURE_KILL = "KillFx_Poof"
local FIXTURE_WIN = "WinFx_Confetti"
local WIN_A, WIN_B, LOSER_C = 0, 30, 20 -- studs along X: two fixture winners and a fixture loser
-- Rows' control (CosFx.Validate on a broken copy): at least this many problems, one of them the Shape that is no
-- board volume (V1, R2-S11-MOTEPOINT).
local CONTROL_PROBLEMS = 4
local CONTROL_SHAPE = "Torus"
local SERVICE_BREAKS = { "NoKillGap", "RangeAll", "SkipBotVictims", "WinFxToAll" } -- CosFxService._Break's names

local FxHarness = {}

local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local session: Session? = nil
local deps: any = nil

local mark = Marks.Mark
local brief = Marks.Brief
local grant = Marks.Grant

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function player(): Player?
	return Players:GetPlayers()[1]
end

-- The services, on first use (Marks.Live's, plus the three C134 reads).
local function live(): any
	if not deps then
		local base = Marks.Live()
		local services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")
		deps = {
			Base = base,
			CosFxService = require(services:WaitForChild("CosFxService")) :: any,
			CombatService = require(services:WaitForChild("CombatService")) :: any,
			Participant = base.Participant,
			MatchService = base.MatchService,
			StatsService = base.StatsService,
			KitArt = base.KitArt,
		}
	end
	return deps
end

local function split(text: string): { string }
	return string.split(text, "|")
end

local function setOf(value: any): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for key, flag in if type(value) == "table" then value else {} do
		if type(key) == "string" and flag == true then
			out[key] = true
		end
	end
	return out
end

local function keptOf(profile: any): Kept
	local equipped: { [string]: string } = {}
	for slot, id in profile.Equipped do
		if type(slot) == "string" and type(id) == "string" then
			equipped[slot] = id
		end
	end
	return { cosmetics = setOf(profile.Owned.Cosmetics), equipped = equipped }
end

local function keptFaults(kept: Kept, profile: any): { string }
	local now = keptOf(profile)
	local fails: { string } = {}
	for id in now.cosmetics do
		if not kept.cosmetics[id] then
			table.insert(fails, "Cosmetics gained " .. id)
		end
	end
	for id in kept.cosmetics do
		if not now.cosmetics[id] then
			table.insert(fails, "Cosmetics lost " .. id)
		end
	end
	local slots: { [string]: boolean } = {}
	for slot in kept.equipped do
		slots[slot] = true
	end
	for slot in now.equipped do
		slots[slot] = true
	end
	for slot in slots do
		if (kept.equipped[slot] or "") ~= (now.equipped[slot] or "") then
			table.insert(fails, "Equipped." .. slot)
		end
	end
	table.sort(fails)
	return fails
end

-- The 34 ids t134Begin owns: the 21 rows, the 5 older trails and the 8 item hosts.
local function grantIds(): { string }
	local out: { string } = {}
	for _, text in ROWS do
		table.insert(out, split(text)[1])
	end
	for _, id in OLD_TRAILS do
		table.insert(out, id)
	end
	for _, text in ITEMS do
		table.insert(out, split(text)[1])
	end
	return out
end

local function floorUnder(position: Vector3, exclude: { Instance }): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	local hit = workspace:Raycast(position, Vector3.new(0, -GROUND_PROBE, 0), params)
	return if hit then hit.Position else nil
end

-- A fixture participant: a bot-shaped table with a fresh rig at `at` (unparented, so nothing sees it).
local function fixture(name: string, at: Vector3): any
	local rig = CharacterRig.Build()
	rig.Name = name
	rig:PivotTo(CFrame.new(at))
	return { IsBot = true, Name = name, Character = rig }
end

local function dropFixtures(list: { any })
	for _, p in list do
		live().CosFxService._ClearFixture(p)
		if p.Character then
			p.Character:Destroy()
		end
	end
end

local FIXTURE_MATCH = {
	Mode = {},
	Players = {},
	PlayerStates = {},
	IsAlive = function(): boolean
		return true
	end,
}

-- ─── Marks ─────────────────────────────────────────────────────────────────

local function clientEvidence(id: string): { [string]: any }?
	local e = evidence[id]
	return if type(e) == "table" then e else nil
end

local function controlOf(e: { [string]: any }?): boolean
	return e ~= nil and type(e.control) == "table" and e.control.failed == true
end

local function missing(id: string): Mark
	return mark(
		false,
		false,
		"no %s evidence: run its probe's Run:Invoke(%q), then clientEvidence",
		id,
		id
	)
end

local function rowsMark(): Mark
	-- The control: a detached copy of Fx_KillFx_Leaves (Rare) with a 41 burst, glow 0.8, FxLive 99 and (R2-S11-MOTEPOINT
	-- V1) Shape CONTROL_SHAPE, no board volume; it passes with CONTROL_PROBLEMS or more, the volume's among them.
	local controlProblems = 0
	local controlVolume = false
	local source = CosFx.Template("KillFx_Leaves")
	if source then
		local root = Instance.new("Folder")
		local copy = source:Clone()
		copy.Parent = root
		local emitter = copy:FindFirstChildWhichIsA("ParticleEmitter", true)
		if emitter then
			emitter:SetAttribute("EmitCount", 41)
			emitter.LightEmission = 0.8
			emitter:SetAttribute("Shape", CONTROL_SHAPE)
		end
		copy:SetAttribute("FxLive", 99)
		local problems = CosFx.Validate(root)
		controlProblems = #problems
		for _, problem in problems do
			controlVolume = controlVolume
				or string.find(problem, "Shape " .. CONTROL_SHAPE, 1, true) ~= nil
		end
		root:Destroy()
	end
	local fails: { string } = {}
	-- Slice 12 (R2-S12-C134ROWS): Slice 11's "no chest, not in the Index" is gone. MetaConfig's SLICE12_LOOT pools all
	-- 21 rows and lists them in the Index, and C135 mark 1 (LootHarness poolsMark) holds each row's Crates against
	-- APPROVED_POOLS and its InIndex, so that column is checked there and not here.
	for _, text in ROWS do
		local w = split(text)
		local row = COS.Rows[w[1]]
		if
			not row
			or row.Slot ~= w[2]
			or row.Name ~= w[3]
			or row.Rarity ~= w[4]
			or (row.Set or "") ~= w[5]
		then
			table.insert(fails, "row " .. w[1])
		end
	end
	for _, text in ITEMS do
		local w = split(text)
		local item = CosFx.ItemFx(w[1])
		if not item or item.Fx ~= w[2] or item.Tier ~= w[3] or item.Name ~= w[4] then
			table.insert(fails, "ItemFx " .. w[1])
		end
	end
	for _, slot in { "KillFx", "Aura", "WinFx" } do
		if not table.find(META.Slots, slot) then
			table.insert(fails, "Meta.Slots has no " .. slot)
		end
	end
	for _, slot in { "KillFx", "WinFx" } do
		local want: { string } = {}
		for _, text in ROWS do
			local w = split(text)
			if w[2] == slot then
				table.insert(want, w[1])
			end
		end
		if table.concat(CosFx.Order(slot), ",") ~= table.concat(want, ",") then
			table.insert(fails, "Order " .. slot)
		end
	end
	local resolved = 0
	for _, want in CosFx.Expected() do
		local template = CosFx.Template(want.Id)
		if template and template:GetAttribute(Theme.KitArt.Attributes.Slot) == want.Slot then
			resolved += 1
		end
		local budget = BUDGETS[want.Key] or { 0, 0, 0, 0, 0 }
		if template then
			local b = CosFx.Budget(template)
			for index, value in { b.Live, b.Quiet, b.Low, b.LowQuiet } do
				if math.abs(value - budget[index]) > TOLERANCE then
					table.insert(
						fails,
						string.format("%s budget %d is %s", want.Key, index, tostring(value))
					)
				end
			end
			for _, lowEnd in { false, true } do
				local min = CosFx.TemplateLive(template, CosFx.Tiers.Min, lowEnd)
				if math.abs(min - budget[MIN_COLUMN]) > TOLERANCE then
					table.insert(
						fails,
						string.format(
							"%s Min%s is %s",
							want.Key,
							if lowEnd then " (low-end)" else "",
							tostring(min)
						)
					)
				end
			end
		end
	end
	if resolved ~= #CosFx.Expected() or resolved ~= #grantIds() then
		table.insert(fails, string.format("%d templates resolve of %d", resolved, #grantIds()))
	end
	local validate = CosFx.Validate()
	for _, problem in validate do
		table.insert(fails, "CosFx.Validate: " .. problem)
	end
	local kitProblems =
		live().KitArt.Validate(ServerStorage:FindFirstChild(Theme.KitArt.SourceFolder), false)
	for _, problem in kitProblems do
		if string.sub(problem, 1, 3) == "Fx." then
			table.insert(fails, "KitArt.Validate: " .. problem)
		end
	end
	local caps = clientEvidence("C134Caps")
	local orders = if caps and type(caps.real) == "table" then caps.real.orders else nil
	for _, slot in { "DropTrail", "KillFx", "Aura", "WinFx" } do
		local client = if type(orders) == "table" and type(orders[slot]) == "table"
			then orders[slot]
			else {}
		if table.concat(client, ",") ~= table.concat(CosFx.Order(slot), ",") then
			table.insert(fails, "client Order " .. slot .. " differs (C134Caps evidence)")
		end
	end
	return mark(
		#fails == 0,
		controlProblems >= CONTROL_PROBLEMS and controlVolume,
		"Rows %s | control problems %d (volumes %s)",
		if #fails == 0
			then "21 rows, 8 items, 34 templates, budgets, Min and volumes, 0 problems"
			else Marks.FailList(fails),
		controlProblems,
		tostring(controlVolume)
	)
end

local function capsMark(): Mark
	-- The control: with the ledger off every step is granted whatever the cap.
	CosFx._SetLedger(false)
	local controlSum, controlCap = CosFx.SceneSum("Hub", false, CONTROL_CROWD)
	CosFx._SetLedger(nil)
	local fails: { string } = {}
	for name, rows in CROWD do
		for crowd, want in rows do
			local live1, cap = CosFx.SceneSum(name, false, crowd)
			local low, lowCap = CosFx.SceneSum(name, true, crowd)
			if math.abs(live1 - want[1]) > TOLERANCE or math.abs(low - want[2]) > TOLERANCE then
				table.insert(
					fails,
					string.format("%s at %d %s / %s", name, crowd, tostring(live1), tostring(low))
				)
			end
			if live1 > cap or low > lowCap then
				table.insert(fails, string.format("%s at %d over its cap", name, crowd))
			end
		end
	end
	for name, want in MAXCROWD do
		local most, mostLow = CosFx.MaxCrowd(name, false), CosFx.MaxCrowd(name, true)
		if math.abs(most - want[1]) > TOLERANCE or math.abs(mostLow - want[2]) > TOLERANCE then
			table.insert(
				fails,
				string.format("MaxCrowd %s %s / %s", name, tostring(most), tostring(mostLow))
			)
		end
	end
	local caps = clientEvidence("C134Caps")
	local kill = clientEvidence("C134Kill")
	local real = caps and caps.real
	local readings: { [string]: any } = {
		mixed = real and real.mixed,
		flash = real and real.flash,
		previews = real and real.previews,
		fight = kill and kill.real and kill.real.live and kill.real.live.fight,
		win = kill and kill.real and kill.real.live and kill.real.live.win,
	}
	for _, n in CLIENT_CROWDS do
		local row = real and type(real.crowds) == "table" and real.crowds[n]
		readings["crowd" .. n] = row
		readings["crowd" .. n .. "Low"] = if type(row) == "table" then row.low else nil
	end
	for name, reading in readings do
		if type(reading) ~= "table" or reading.within ~= true then
			table.insert(fails, "client live " .. name .. " " .. brief(reading))
		end
	end
	if not caps or caps.ok ~= true then
		table.insert(fails, "C134Caps ok=" .. tostring(caps and caps.ok))
	end
	table.sort(fails)
	return mark(
		#fails == 0,
		math.abs(controlSum - CONTROL_NOLEDGER) <= TOLERANCE
			and controlSum > controlCap
			and controlOf(caps),
		"Caps %s | control no ledger Hub %d: %s of %s",
		if #fails == 0
			then "every crowd and MaxCrowd as D3, within its cap, live and low-end"
			else Marks.FailList(fails),
		CONTROL_CROWD,
		tostring(controlSum),
		tostring(controlCap)
	)
end

local function trailMark(): Mark
	local e = clientEvidence("C134Trail")
	if not e then
		return missing("C134Trail")
	end
	local p = player()
	local worn = if p and p.Character then Wear.Worn(p.Character).Trail else nil
	local client = e.real and e.real.own and e.real.own.client
	local same = worn ~= nil
		and type(client) == "table"
		and type(worn.Width) == "number"
		and math.abs(worn.Width - (client.width or -1)) <= TOLERANCE
		and worn.Texture == client.texture
		and worn.Color == client.color
	return mark(
		e.ok == true and same,
		controlOf(e),
		"Trail client ok=%s server=%s | %s",
		tostring(e.ok),
		brief(
			if worn then { width = worn.Width, texture = worn.Texture, color = worn.Color } else nil
		),
		brief(e.real)
	)
end

local function killRangeMark(): Mark
	local service = live().CosFxService
	local spot = Vector3.zero
	local candidates = {}
	for index, distance in RANGE_FIXTURES do
		table.insert(
			candidates,
			{ Player = "R" .. index, Position = spot + Vector3.new(distance, 0, 0) }
		)
	end
	service._Break("RangeAll", true)
	local all = service.Recipients(spot, candidates)
	service._Break("RangeAll", false)
	local real = service.Recipients(spot, candidates)
	local inRange = #real == RANGE_IN and real[1] == "R1" and real[2] == "R2" and real[3] == "R3"
	local p = player()
	local open = session
	local kill = if open then open.kill else nil
	local fails: { string } = {}
	if not inRange then
		table.insert(fails, "Recipients " .. table.concat(real :: { any }, ","))
	end
	if not kill or not p then
		table.insert(fails, "run t134Kill first")
	else
		local toYou = 0
		for _, row in kill.rows do
			if row.to == p.UserId then
				toYou += 1
				if row.index ~= kill.wantIndex then
					table.insert(
						fails,
						"index " .. tostring(row.index) .. ", expected " .. tostring(kill.wantIndex)
					)
				end
				if not kill.floor or (row.spot - kill.floor).Magnitude > SPOT_TOLERANCE then
					table.insert(
						fails,
						"spot " .. tostring(row.spot) .. ", floor " .. tostring(kill.floor)
					)
				end
			end
		end
		if kill.sent ~= 1 or toYou ~= 1 then
			table.insert(fails, string.format("sent %d, to you %d", kill.sent, toYou))
		end
	end
	return mark(
		#fails == 0,
		#all == #RANGE_FIXTURES,
		"KillRange %s | control RangeAll %d of %d",
		if #fails == 0
			then "first three in range; t134Kill sent 1 at the floor"
			else Marks.FailList(fails),
		#all,
		#RANGE_FIXTURES
	)
end

local function killRateMark(): Mark
	local service = live().CosFxService
	local p = player()
	local root = if p and p.Character then p.Character:FindFirstChild("HumanoidRootPart") else nil
	local at = if root and root:IsA("BasePart") then root.Position else Vector3.zero
	local victim = fixture("FxRateVictim", at)
	local k1, k2, k3 = fixture("FxRateK1", at), fixture("FxRateK2", at), fixture("FxRateK3", at)
	local function death(killer: any): string
		local result = service._TestDeath({
			match = FIXTURE_MATCH,
			victim = victim,
			killer = killer,
			cause = "damage",
			Fixtures = { [killer] = { KillFx = FIXTURE_KILL } },
			Candidates = { { Player = killer, Position = at } },
		})
		return result.reason
	end
	-- The control: with NoKillGap, three deaths in 0.6 s all play.
	service._Break("NoKillGap", true)
	local controlSends = 0
	local started = os.clock()
	for _, t in RATE_TIMES do
		task.wait(math.max(0, started + t - os.clock()))
		controlSends += if death(k3) == "ok" then 1 else 0
	end
	service._Break("NoKillGap", false)
	local gapBefore = service.Debug().skipped.gap or 0
	local reasons: { string } = {}
	started = os.clock()
	local second = "?"
	for index, t in RATE_TIMES do
		task.wait(math.max(0, started + t - os.clock()))
		table.insert(reasons, death(k1))
		if index == 1 then
			task.wait(math.max(0, started + SECOND_KILLER_AT - os.clock()))
			second = death(k2)
		end
	end
	local gaps = (service.Debug().skipped.gap or 0) - gapBefore
	dropFixtures({ victim, k1, k2, k3 })
	local pass = reasons[1] == "ok"
		and reasons[2] == "gap"
		and reasons[3] == "ok"
		and second == "ok"
		and gaps == 1
	return mark(
		pass,
		controlSends == #RATE_TIMES,
		"KillRate %s; second killer %s; skipped.gap +%d | control NoKillGap sends %d",
		table.concat(reasons, ","),
		second,
		gaps,
		controlSends
	)
end

local function killWhoMark(): Mark
	local service = live().CosFxService
	local p = player()
	local root = if p and p.Character then p.Character:FindFirstChild("HumanoidRootPart") else nil
	local at = if root and root:IsA("BasePart") then root.Position else Vector3.zero
	local made: { any } = {}
	local function new(name: string): any
		local f = fixture(name, at)
		table.insert(made, f)
		return f
	end
	local function decide(e: { [string]: any }, killer: any, isPlayer: boolean): { [string]: any }
		e.match = e.match or FIXTURE_MATCH
		e.killer = killer
		e.cause = e.cause or "damage"
		e.Fixtures = if isPlayer then { [killer] = { KillFx = FIXTURE_KILL } } else {}
		e.Candidates = { { Player = killer, Position = at } }
		return service._TestDeath(e)
	end
	-- The control: SkipBotVictims gives a bot victim none.
	service._Break("SkipBotVictims", true)
	local controlReason = decide({ victim = new("FxWhoBot0") }, new("FxWhoA0"), true).reason
	service._Break("SkipBotVictims", false)
	local cases: { [string]: string } = {}
	cases.botVictim = decide({ victim = new("FxWhoBot1") }, new("FxWhoA1"), true).reason
	cases.botKiller = decide({ victim = new("FxWhoBot2") }, new("FxWhoC2"), false).reason
	local selfKiller = new("FxWhoA3")
	cases.selfKill = decide({ victim = selfKiller }, selfKiller, true).reason
	cases.hideKiller = decide({
		victim = new("FxWhoBot4"),
		match = { Mode = { HideKiller = true }, Players = {}, PlayerStates = {} },
	}, new("FxWhoA4"), true).reason
	local voidVictim = new("FxWhoBot5")
	local hitSpot = at
	local voidHit = decide({
		victim = voidVictim,
		cause = "void",
		Hit = { Spot = hitSpot, Age = 1 },
	}, new("FxWhoA5"), true)
	cases.voidHit = voidHit.reason
	cases.voidNoHit =
		decide({ victim = new("FxWhoBot6"), cause = "void" }, new("FxWhoA6"), true).reason
	local wantSpot = service.KillSpot(hitSpot, { voidVictim.Character })
	local spotOk = typeof(voidHit.spot) == "Vector3"
		and (voidHit.spot - wantSpot).Magnitude <= SPOT_TOLERANCE
	dropFixtures(made)
	local pass = cases.botVictim == "ok"
		and cases.botKiller == "notplayer"
		and cases.selfKill == "self"
		and cases.hideKiller == "hidekiller"
		and cases.voidHit == "ok"
		and spotOk
		and cases.voidNoHit == "nospot"
	return mark(
		pass,
		controlReason ~= "ok",
		"KillWho %s spotOk=%s | control %s",
		brief(cases),
		tostring(spotOk),
		controlReason
	)
end

local function killClientMark(): Mark
	local e = clientEvidence("C134Kill")
	local caps = clientEvidence("C134Caps")
	if not e then
		return missing("C134Kill")
	end
	local kill = e.real and e.real.kill or {}
	local malformed = e.real and e.real.malformed or {}
	local duck = e.real and e.real.duck or {} -- the flash duck (D6; the Game Master's amendment, option a)
	local hubDropped = caps and caps.real and caps.real.killInHub and caps.real.killInHub.dropped
	local positions = kill.positions or {}
	local pass = kill.played == 2
		and kill.capped == 2
		and kill.sets == 2
		and positions.ok == true
		and kill.gone == true
		and kill.lowEmitted == kill.wantLow
		and malformed.dropped == 5
		and malformed.played == 0
		and hubDropped == 1
		and duck.ok == true
	local control = e.control and e.control.kill
	local duckControl = e.control and e.control.duck
	return mark(
		pass,
		type(control) == "table"
			and control.failed == true
			and type(duckControl) == "table"
			and duckControl.failed == true,
		"KillClient %s malformed %s hub dropped %s duck %s | control %s duck %s",
		brief(kill),
		brief(malformed),
		tostring(hubDropped),
		brief(duck),
		brief(control),
		brief(duckControl)
	)
end

local function auraMark(): Mark
	local e = clientEvidence("C134Aura")
	local roomE = clientEvidence("C134Room")
	if not e then
		return missing("C134Aura")
	end
	local townOn = roomE and roomE.real and roomE.real.live and roomE.real.live.townOn
	return mark(
		e.ok == true and townOn == 0,
		controlOf(e),
		"Aura ok=%s room townOn=%s | %s",
		tostring(e.ok),
		tostring(townOn),
		brief(e.real)
	)
end

local function winMark(): Mark
	local service = live().CosFxService
	local p = player()
	local open = session
	local fails: { string } = {}
	local win = if open then open.win else nil
	if not win or not p then
		table.insert(fails, "run t134Win first")
	else
		local toYou = 0
		for _, row in win.rows do
			if row.to == p.UserId then
				toYou += 1
				if row.host ~= win.host or row.index ~= win.wantIndex then
					table.insert(fails, "sent " .. brief(row))
				end
			end
		end
		if toYou ~= 1 then
			table.insert(fails, string.format("WinFx_Play to you %d", toYou))
		end
	end
	-- Two fixture winners and a fixture loser: each recipient gets at most one, its own first; every host a winner.
	local function run(toAll: boolean): ({ string }, number)
		local a = fixture("FxWinA", Vector3.new(WIN_A, 0, 0))
		local b = fixture("FxWinB", Vector3.new(WIN_B, 0, 0))
		local c = fixture("FxWinC", Vector3.new(LOSER_C, 0, 0))
		local match = {
			Mode = {},
			Players = { a, b, c },
			PlayerStates = {},
			IsAlive = function(): boolean
				return true
			end,
		}
		service._Break("WinFxToAll", toAll)
		local result = service._TestEnd({
			match = match,
			winners = { a, b },
			Fixtures = { [a] = { WinFx = FIXTURE_WIN }, [b] = { WinFx = FIXTURE_WIN } },
			Candidates = {
				{ Player = a, Position = Vector3.new(WIN_A, 0, 0) },
				{ Player = c, Position = Vector3.new(LOSER_C, 0, 0) },
			},
		})
		service._Break("WinFxToAll", false)
		dropFixtures({ a, b, c })
		local losersShown = 0
		for _, text in result.to or {} do
			if string.find(text, "<FxWinC", 1, true) then
				losersShown += 1
			end
		end
		return result.to or {}, losersShown
	end
	local controlTo, controlLosers = run(true)
	local to = run(false)
	table.sort(to)
	if table.concat(to, ",") ~= "FxWinA<FxWinA,FxWinC<FxWinB" then
		table.insert(fails, "fixture sends " .. table.concat(to, ","))
	end
	local client = clientEvidence("C134Win")
	local kill = clientEvidence("C134Kill")
	local clientWin = kill and kill.real and kill.real.win
	if not client or client.ok ~= true then
		table.insert(fails, "C134Win " .. brief(client))
	end
	if
		type(clientWin) ~= "table"
		or clientWin.streamsOff ~= true
		or clientWin.itemsKept ~= true
		or clientWin.killDropped ~= 1
		or clientWin.secondDropped ~= 1
	then
		table.insert(fails, "C134Kill win " .. brief(clientWin))
	end
	local clientControl = kill and kill.control and kill.control.win
	return mark(
		#fails == 0,
		controlLosers > 0 and type(clientControl) == "table" and clientControl.failed == true,
		"WinFx %s | control WinFxToAll %s",
		if #fails == 0
			then "one to you on your character; fixtures own first, at most one"
			else Marks.FailList(fails),
		table.concat(controlTo, ",")
	)
end

local function itemsMark(): Mark
	local e = clientEvidence("C134Items")
	local kill = clientEvidence("C134Kill")
	local roomE = clientEvidence("C134Room")
	if not e then
		return missing("C134Items")
	end
	local winKept = kill and kill.real and kill.real.win and kill.real.win.itemsKept
	local townOn = roomE and roomE.real and roomE.real.live and roomE.real.live.townOn
	return mark(
		e.ok == true and winKept == true and townOn == 0,
		controlOf(e),
		"Items ok=%s winKept=%s room townOn=%s | %s",
		tostring(e.ok),
		tostring(winKept),
		tostring(townOn),
		brief(e.real)
	)
end

local function roomMark(): Mark
	local e = clientEvidence("C134Room")
	if not e then
		return missing("C134Room")
	end
	-- G5: the room's flash pass (FxProbe C134RoomFlash), the slot tried on last first, within the screen's budget
	local flash = clientEvidence("C134RoomFlash")
	if not flash then
		return missing("C134RoomFlash")
	end
	return mark(
		e.ok == true and flash.ok == true,
		controlOf(e) and controlOf(flash),
		"Room ok=%s flash ok=%s | %s | flash %s",
		tostring(e.ok),
		tostring(flash.ok),
		brief(e.real),
		brief(flash.real)
	)
end

local function switchOffMark(): Mark
	local service = live().CosFxService
	local p = player()
	local root = if p and p.Character then p.Character:FindFirstChild("HumanoidRootPart") else nil
	local at = if root and root:IsA("BasePart") then root.Position else Vector3.zero
	local function readings(): { [string]: any }
		local killer, victim = fixture("FxOffK", at), fixture("FxOffV", at)
		local winner = fixture("FxOffW", at)
		local death = service._TestDeath({
			match = FIXTURE_MATCH,
			victim = victim,
			killer = killer,
			cause = "damage",
			Fixtures = { [killer] = { KillFx = FIXTURE_KILL } },
			Candidates = { { Player = killer, Position = at } },
		})
		local ended = service._TestEnd({
			match = {
				Mode = {},
				Players = { winner },
				PlayerStates = {},
				IsAlive = FIXTURE_MATCH.IsAlive,
			},
			winners = { winner },
			Fixtures = { [winner] = { WinFx = FIXTURE_WIN } },
			Candidates = { { Player = winner, Position = at } },
		})
		local rig = CharacterRig.Build()
		local ribbon = Wear.AttachTrail(rig, "Trail_Void")
		local out = {
			death = death.reason,
			deathSends = #(death.to or {}),
			ended = ended.reason,
			endSends = #(ended.to or {}),
			template = CosFx.Template(FIXTURE_KILL) ~= nil,
			flat = ribbon ~= nil and ribbon.Texture == "",
		}
		rig:Destroy()
		dropFixtures({ killer, victim, winner })
		return out
	end
	local on = readings()
	KitAssets._SetEnabled(false)
	local off = readings()
	KitAssets._SetEnabled(nil)
	local client = clientEvidence("C134Off")
	local serverOff = off.death == "off"
		and off.deathSends == 0
		and off.ended == "off"
		and off.endSends == 0
		and not off.template
		and off.flat
	local controlFailed = on.deathSends > 0
		and on.endSends > 0
		and on.template
		and controlOf(client)
	return mark(
		serverOff and client ~= nil and client.ok == true,
		controlFailed,
		"SwitchOff server %s client ok=%s | control (override nil) %s",
		brief(off),
		tostring(client and client.ok),
		brief(on)
	)
end

local MARKS: { [string]: () -> Mark } = {
	Rows = rowsMark,
	Caps = capsMark,
	Trail = trailMark,
	KillRange = killRangeMark,
	KillRate = killRateMark,
	KillWho = killWhoMark,
	KillClient = killClientMark,
	Aura = auraMark,
	WinFx = winMark,
	Items = itemsMark,
	Room = roomMark,
	SwitchOff = switchOffMark,
}

-- Every override a mark sets, back to nil. Marks.Safe catches a mark that stopped part way, and this leaves none of
-- its overrides behind (a stuck KitAssets override would turn the effects off for every later check).
local function resetOverrides()
	pcall(function()
		local service = live().CosFxService
		for _, name in SERVICE_BREAKS do
			service._Break(name, false)
		end
	end)
	pcall(CosFx._SetLedger, nil)
	pcall(KitAssets._SetEnabled, nil)
end

-- Marks passed, controls that failed, and every mark.
local function tally(): (number, number, { [string]: Mark })
	local all: { [string]: Mark } = {}
	local passed, controls = 0, 0
	for _, name in MARK_NAMES do
		local m = Marks.Safe(name, MARKS[name])
		resetOverrides()
		all[name] = m
		if m.controlFailed then
			controls += 1
		end
		if m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, all
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.t134Begin = function(): { [string]: any }
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	if session then
		return { ok = false, error = "a C134 session is open: run t134End first" }
	end
	if not Marks.InHub(p) or not Marks.Alive(p) then
		return { ok = false, error = "t134Begin runs from the hub, with a live character" }
	end
	if not KitAssets.Enabled() then
		return { ok = false, error = "kit art is off" }
	end
	local profile = live().StatsService.Read(p)
	if not profile then
		return { ok = false, error = "no profile" }
	end
	local snapshot = api.metaGrant({ snapshot = true })
	if snapshot.ok ~= true then
		return { ok = false, error = "snapshot: " .. tostring(snapshot.error) }
	end
	session = { kept = keptOf(profile), match = nil, kill = nil, win = nil }
	for _, id in PROBES do
		evidence[id] = nil
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	local ids = grantIds()
	local ops: { any } = {}
	for _, id in ids do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	local faults: { string } = {}
	if not grant(p, ops) then
		table.insert(faults, "grant refused")
	end
	local wear = { DropTrail = "Trail_Void", Head = "Head_PrismHalo" }
	local worn = api.metaGrant({ wear = wear })
	if worn.ok ~= true then
		table.insert(faults, "metaGrant wear refused")
	end
	markBaseline()
	local ok = #faults == 0
	return {
		ok = ok,
		error = if ok then nil else "t134Begin changed the profile: run t134End to restore it",
		granted = #ids,
		wear = wear,
		snapshot = snapshot,
		faults = faults,
	}
end

handlers.t134Match = function(): { [string]: any }
	local open = session
	local p = player()
	if not open or not p then
		return { ok = false, error = "run t134Begin first" }
	end
	local started = api.start({ mode = MATCH_MODE, bots = 1, brains = "idle" })
	if started.ok ~= true then
		return started
	end
	local d = live()
	local match = d.MatchService.GetMatchById(started.matchId)
	local bot: any = nil
	for _, participant in if match then match.Players else {} do
		if d.Participant.IsBot(participant) then
			bot = participant
		end
	end
	if not match or not bot then
		return { ok = false, error = "no bot in the match" }
	end
	local ready = Marks.WaitFor(WAIT_SECONDS, function()
		return d.Participant.Root(bot) ~= nil and d.Participant.Root(p) ~= nil
	end)
	local botRoot, myRoot = d.Participant.Root(bot), d.Participant.Root(p)
	local placed: Vector3? = nil
	if ready and botRoot and myRoot then
		local exclude = { p.Character :: Instance, d.Participant.Character(bot) :: Instance }
		for turn = 0, 7 do
			local direction = CFrame.Angles(0, turn * math.pi / 4, 0).LookVector
			local floor = floorUnder(myRoot.Position + direction * BOT_OFFSET, exclude)
			if floor then
				placed = floor + Vector3.new(0, CharacterRig.RootCenterY(), 0)
				botRoot.CFrame = CFrame.new(placed :: Vector3)
				break
			end
		end
	end
	open.match = { Id = match.Id, Bot = bot }
	markBaseline()
	return { ok = placed ~= nil, matchId = match.Id, placed = placed ~= nil, mode = MATCH_MODE }
end

handlers.t134Kill = function(): { [string]: any }
	local open = session
	local p = player()
	local m = if open then open.match else nil
	if not open or not p or not m then
		return { ok = false, error = "run t134Match first" }
	end
	local d = live()
	local match = d.MatchService.GetMatchById(m.Id)
	local botRoot = d.Participant.Root(m.Bot)
	if not match or match.State ~= "Playing" or not botRoot then
		return { ok = false, error = "the match is not playing, or the bot has no root" }
	end
	local floor = floorUnder(
		botRoot.Position,
		{ p.Character :: Instance, d.Participant.Character(m.Bot) :: Instance }
	)
	local before = d.CosFxService.Debug().sent.KillFx
	local startedAt = os.clock()
	d.CombatService.Damage(m.Bot, KILL_DAMAGE, p, true, "melee")
	Marks.WaitFor(WAIT_SECONDS, function()
		return d.CosFxService.Debug().sent.KillFx > before
	end)
	task.wait(SETTLE)
	local debug = d.CosFxService.Debug()
	local rows: { any } = {}
	for _, row in debug.log do
		if row.kind == "KillFx" and row.at >= startedAt then
			table.insert(rows, row)
		end
	end
	local own = p:GetAttribute("Cos_KillFx")
	open.kill = {
		sent = debug.sent.KillFx - before,
		rows = rows,
		floor = floor,
		wantIndex = CosFx.IndexOf("KillFx", if type(own) == "string" then own else nil),
	}
	markBaseline()
	return { ok = open.kill.sent == 1, sent = open.kill.sent, wantIndex = open.kill.wantIndex }
end

handlers.t134Win = function(): { [string]: any }
	local open = session
	local p = player()
	local m = if open then open.match else nil
	if not open or not p or not m then
		return { ok = false, error = "run t134Match first" }
	end
	local d = live()
	local match = d.MatchService.GetMatchById(m.Id)
	if not match or match.State ~= "Playing" then
		return { ok = false, error = "the match is not playing" }
	end
	local before = d.CosFxService.Debug().sent.WinFx
	local startedAt = os.clock()
	local host = if p.Character then p.Character.Name else nil
	match:End({ p }, "test")
	Marks.WaitFor(WAIT_SECONDS, function()
		return d.CosFxService.Debug().sent.WinFx > before
	end)
	local debug = d.CosFxService.Debug()
	local rows: { any } = {}
	for _, row in debug.log do
		if row.kind == "WinFx" and row.at >= startedAt then
			table.insert(rows, row)
		end
	end
	local own = p:GetAttribute("Cos_WinFx")
	open.win = {
		sent = debug.sent.WinFx - before,
		rows = rows,
		host = host,
		wantIndex = CosFx.IndexOf("WinFx", if type(own) == "string" then own else nil),
	}
	markBaseline()
	return { ok = open.win.sent == 1, sent = open.win.sent, wantIndex = open.win.wantIndex }
end

handlers.t134End = function(): { [string]: any }
	local p = player()
	local open = session
	if p and open and open.match then
		local match = live().MatchService.GetMatchById(open.match.Id)
		if match and match.State ~= "Closed" then
			live().MatchService.Close(match)
		end
		Marks.BackToHub(p)
	end
	local restore = api.metaGrant({ restore = true })
	local profile = if p then live().StatsService.Read(p) else nil
	local differences: { string } = {}
	if open and profile then
		differences = keptFaults(open.kept, profile)
	elseif open then
		differences = { "no profile" }
	end
	local restored = restore.ok == true and open ~= nil and #differences == 0
	if restored then
		session = nil
	end
	local recovered = open == nil and restore.ok == true
	markBaseline()
	return {
		ok = restored or recovered,
		restored = restored,
		recovered = recovered,
		restore = if restore.ok == true then "ok" else tostring(restore.error),
		differences = differences,
	}
end

local function c134(): Check
	local n, controls, all = tally()
	local partsText: { string } = {}
	for _, name in MARK_NAMES do
		local m = all[name]
		table.insert(
			partsText,
			name .. "=" .. (if m.pass and m.controlFailed then "pass" else "FAIL " .. m.evidence)
		)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format(
			"FxMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#MARK_NAMES,
			controls,
			#MARK_NAMES
		) .. table.concat(partsText, " | "),
	}
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function FxHarness.Init(tools: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"FxHarness runs in Studio only"
	)
	evidence = tools.Evidence
	markBaseline = tools.Mark
	if not Theme.KitArt.Enabled then
		return -- C134 reads the effects, which exist only with kit art on
	end
	local checks: { [string]: (any) -> Check } = {
		[CHECK_ID] = function(): Check
			local ok, r = pcall(c134)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({ checkIds = { CHECK_ID }, checks = checks, handlers = handlers })
end

return FxHarness
