--!strict
--[[
	FxProbe (client, Studio only)
	=============================
	The client half of C134, Slice 11's effects (roblox-architect-slice11-vfx.md, Checks); its server half is
	ServerStorage.VoxelTest.FxHarness, after t134Begin. No remote reaches the harness, so the walkthrough carries each
	answer across, as the other probes do:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.FxProbe.Run:Invoke("C134Aura")
	  Server chunk: call:Invoke("clientEvidence", { id = "C134Aura", json = <the string above> })
	Controllers.CosmeticFx loads it in Studio. Each reading runs its control first and returns JSON { id, ok, control =
	{ failed }, real }; every override it used is reset to nil, and every fixture rig it built is gone. A reading that
	needs a scene says so in why. Fixture rigs are fresh CharacterRig rigs dressed through Shared.Wear on a ring round
	you, at your height, in Workspace.FxProbeRigs, and handed to CosmeticFx._AddFixture.
	  "C134Caps"   in the hub (R2-S11-F2 D3, the ledger): Shared.CosFx.SceneSum at each Ladder.DesignCrowd and the
	               Room within their caps, MaxCrowd, the client's Order lists (the harness compares them with the
	               server's); CROWDS of players in range (you and HUB_WORST rigs on rings at 5-55 studs, one more at 61),
	               normal and low-end, each settled and sampled every SAMPLE_GAP: live and ledger.spent within the cap,
	               every rig within Range showing its aura and item, the one at 61 nothing, and at 24 each Min entry its
	               lead alone at MinRate (driven: Rate 0 with the MinRate as its DrivenRate, R2-S11-QUALITYTHIN) with no
	               orbit moving and Debug().volumes.town the attached auras' joiners (their templates' emitters with a
	               CosFx.Volume plan, R2-S11-MOTEPOINT); the mixed ring (Ember Spiral and
	               Static Crackle wearers alternating): once the Quiet step refuses one, no farther item rises above a
	               nearer one (break-on-fail); the flash crowd (FLASH_DRESS): flashes.used at most MaxFlashesPerSecond at every
	               sample and the muted entries exactly the walk's; the room previews' composite on a scratch rig; a kill
	               effect received in the hub dropped. Control CosFx._SetLedger(false): SceneSum("Hub", false, 24) and
	               the 24 crowd's live over the cap, no item at Min in the mixed ring; then _Break("NoFlashGuard"): the
	               flash crowd over MaxFlashesPerSecond
	  "C134Trail"  in the hub: each DropTrail row through Shared.Wear.AttachTrail on a scratch rig against its template and
	               the rarity table (width, lifetime, length, Wrap, texture, keys, white, glow, FaceCamera), Trail_Sparks
	               wider than 1.6, the client streams per STREAMS (their emitters and Rates, all off on low-end; read
	               with NoFlashGuard so your own item's flashes do not mute Trail_Storm's bolts: C134 Caps proves the
	               pass), and your own server-built trail as the client builds it; control
	               KitAssets._SetEnabled(false): a flat ribbon
	  "C134Aura"   by scene, kept across calls: the hub (the Feet frame: each attachment of your aura and of a FEET_WIN
	               preview played on you at the floor under you plus its template height, within FEET_SLACK, control
	               CosmeticFx._SetFeet(OLD_FEET), Slice 11's frame that buried the auras (R2-S11-AURAFEET); your
	               aura's emitters (CosmeticFx._HoldersOf: its holders and volume parts), LockedToPart, the template's
	               rates and LowRate on low-end (rateOf, each on its pathOk path); of the AURA_RING fixture wearers 5-25
	               Full with you, 40 and 55 Min (one enabled emitter, the AuraRing_ lead at its LowRate, driven), 61 Off;
	               the driven lead (R2-S11-QUALITYTHIN): your ring at Rate 0, Enabled, its Full rate as its DrivenRate,
	               its first card out within LEAD_BEATS Heartbeats and its leadEmits up by that rate x LEAD_WINDOW
	               seconds within LEAD_SLACK, control _Break("RateLeads") (your ring back on the engine's Rate at its
	               Full rate, no DrivenRate); the volumes (R2-S11-MOTEPOINT): each
	               aura row on a VOLUME_RIGS fixture wearer has exactly its joiners as volume parts, each in
	               Workspace.CosFx_Volumes, anchored, no collision, touch, query or shadow, invisible, named
	               CosFx_Volume_<attachment>, one emitter with CosFx.Volume's Shape, ShapePartial, ShapeStyle and
	               ShapeInOut, its Size, at the rig's soles plus its attachment and Lift, control
	               _Break("PointMotes") (the first rig's joiner back on an Attachment, no part); the follow: that rig
	               moved FOLLOW_STEP studs, its volume at the new spot after 2 Heartbeats), the match (no aura enabled on
	               any character within 1 s; control _Break("AuraInMatch") keeps yours), and back in the hub (yours on
	               again within 2 s). ok needs every phase, and control.failed all four controls
	  "C134Items"  by scene, kept across calls, hub and match alike (Mythic full in matches): fixture rigs as ITEM_RIGS
	               places them, you in Prism Halo: you and the 5-stud rig Full, 20-50 Quiet, 70 Off; rates RateFull or
	               RateQuiet, x0.5 on low-end, Enabled = rate > 0 (read with NoFlashGuard, as C134Trail), each lead
	               driven (Rate 0, that rate its DrivenRate: R2-S11-QUALITYTHIN) and every other emitter on its Rate;
	               no Clear; orbit moves equal the orbit attachments of the Full and Quiet entries; control
	               _Break("ItemFullEveryone"): the 40-stud rig Full
	  "C134Kill"   in a match (after t134Kill): four _Receive("KillFx") within 0.1 s play 2 and drop 2, gone by FxSeconds
	               + ClearPad, each copy straight under Terrain at the spot plus its template offset (step 2 issue #2),
	               low-end bursts emit LowCount, malformed payloads dropped; a WinFx (_Receive) turns the streams off and
	               clears them until FxSeconds + PauseExtra while the items keep their win-ledger tiers (yours Full), and
	               drops a later kill effect and a second WinFx; live particles within the match cap with 8 fixture Void
	               trails and 2 Mythic wearers, fighting and at the win; the flash duck (D6): a Cape_Thunder wearer at
	               DUCK_THUNDER (Full, muted behind your item) and a Head_Crown wearer at DUCK_CROWN (Quiet, its Flash
	               emitters on: 2 + 1 fits), then a _Receive of KillFx_Thunder lowers flashes.budget by 1 and mutes the
	               Crown in the same frame, and it comes back within DUCK_SLACK of FxSeconds + ClearPad; controls
	               _Break("NoKillCap") (4 play), _Break("NoWinPause") (the streams keep playing) and
	               _Break("NoFlashGuard") (the Crown keeps its rate through the Thunderclap)
	  "C134Win"    after t134Win: the server's WinFx_Play arrived and played on your own character, with your row's index
	  "C134Off"    in the hub: KitAssets._SetEnabled(false): within 1 s no town entry, every Debug().volumes count 0 and
	               the Folder empty, and no new CosFx_ instance, a flat Wear.AttachTrail and CosFx.Template nil; control:
	               the same readings with the override nil (entries > 0, and volume parts from a fixture wearing
	               HUB_WORST's aura)
	  "C134RoomFlash" in the hub (mark 11's flash part, G5): a scratch clone in Trail_Storm and Cape_Thunder dressed
	               through CosmeticFx.SyncPreview as the room does. With the cape tried on last, the cape's crackle
	               shows and the Storm bolts are muted; with the trail tried on last, the reverse; in the frame a
	               KillFx_Thunder preview starts, roomFlashes.budget is MaxFlashesPerSecond less its FxFlashes and the
	               unmuted room flashes are within it; when it ends the slot tried on last shows again; control
	               _Break("NoFlashGuard"): over MaxFlashesPerSecond
	Readings that are not marks (no control; ok means they were read):
	  "C134Frames" in the hub, with RenderStepped above 0 (else why): RenderStepped's dt mean and p95 over
	               FRAME_SECONDS, with Stats' RenderCPUFrameTime, RenderGPUFrameTime and SceneDrawcallCount (each under
	               pcall), for the switch off, 8 spread, 24 spread and 24 dense (within 15 studs): this PC's cost, not a
	               phone's (D5)
	  "C134CrowdHold" in the hub: the 24 crowd (23 rigs wearing every aura, trail and item effect among them, one more
	               at 61) settled and left in place for captures and Test 7; C134Reset clears it
	Each reading waits for the ledger's tiers (settle: none held for Ladder.UpgradeHoldSeconds, none waiting to attach)
	before it reads a fixture's tier. An emitter's rate is read through rateOf (R2-S11-QUALITYTHIN): a driven lead's
	DrivenRate (Theme.Fx.Cos.Lead.RateAttribute), else its Rate; pathOk: the lead of a Lead.Driven kind runs at Rate 0
	with a DrivenRate, and every other emitter (and a lead of another kind) has none.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local Wear = require(Shared:WaitForChild("Wear"))
local CosmeticFx = require(script.Parent:WaitForChild("CosmeticFx"))

local player = Players.LocalPlayer
local COS = Config.Meta.Cosmetics
local COS_FX = Theme.Fx.Cos
local LADDER = COS_FX.Ladder
local LEAD = COS_FX.Lead -- R2-S11-QUALITYTHIN: the lead kinds CosmeticFx's clock emits, and its attribute
local MAX_FLASHES = Theme.Fx.MaxFlashesPerSecond
local TRAIL = COS_FX.Trail
local PREFIX = COS_FX.Prefix
local TRAIL_NAME = Theme.Wardrobe.Wear.Trail.Name
local ROOT_NAME = "HumanoidRootPart"
local RIG_FOLDER = "FxProbeRigs"
-- Waits and tolerances for the readings (test code: none of these is a game tunable).
local SETTLE = 0.3
local SAMPLE_GAP = 0.1
local SAMPLE_SECONDS = 1.2
local CROWD_SAMPLE = 0.5 -- seconds each crowd is sampled once its tiers are applied
local HOLD_SLACK = 2 -- seconds past Ladder.UpgradeHoldSeconds for the ledger's tiers to apply
local FRAMES = 12
local EPSILON = 0.001
local AURA_OFF_SECONDS = 1
local AURA_BACK_SECONDS = 2
local KILL_GAP = 0.02 -- the four receives land within 0.1 s
local SPARKS_FLAT = 1.6 -- V8: the old ribbon's width
-- C134 Trail: each stream trail's client emitters by their template Rates (world/43f, 43g); Trail_Leaves, Sparks,
-- Emerald, Ember and Starlight have none.
local STREAMS: { [string]: { number } } = {
	Trail_Bubbles = { 2.5 },
	Trail_Snow = { 2 },
	Trail_Petals = { 2 },
	Trail_Void = { 6 },
	Trail_Storm = { 2.5, 3 },
}
local HUB_WORST = { Aura = "Aura_Fireflies", DropTrail = "Trail_Void", Head = "Head_FlameHalo" }
local AURA_RING = { 5, 10, 15, 20, 25, 40, 55, 61 } -- studs: you and the first five Full, 40 and 55 Min, 61 out
local AURA_WANT = { "Full", "Full", "Full", "Full", "Full", "Min", "Min", "Off" } -- AURA_RING's tiers in the hub
local TIER_RANK: { [string]: number } = { Off = 0, Min = 1, Quiet = 2, Full = 3 }
-- C134 Caps' crowds (R2-S11-F2 D3): players in range with you; the rest are HUB_WORST rigs on the rings, and one
-- more stands at OUT_RIG.
local CROWDS = { 8, 12, 16, 24 }
local CONTROL_CROWD = 24 -- the crowd the ledger-off control reads, and where every Min entry is checked
local RING_NEAR, RING_STEP, RING_COUNT = 5, 5, 11 -- studs: rings at 5, 10, ..., 55
local DENSE_NEAR, DENSE_STEP, DENSE_COUNT = 3, 2, 7 -- C134Frames' dense crowd: rings at 3, 5, ..., 15
local OUT_RIG = 61 -- studs: past Range
local GOLDEN = 137.5 -- degrees round you from one rig to the next
-- C134 Caps' mixed ring (the break-on-fail vector, ladder-checks.json vectors.breakOnFail): MIXED_RIGS rigs from
-- MIXED_NEAR studs, MIXED_STEP apart, alternating these items, each with HUB_WORST's aura and trail.
local MIXED_RIGS = 23
local MIXED_NEAR, MIXED_STEP = 5, 2
local MIXED_ITEMS: { { [string]: string } } =
	{ { Head = "Head_FlameHalo" }, { Cape = "Cape_Thunder" } }
-- C134 Caps' flash crowd: FLASH_RIGS rigs from FLASH_NEAR studs, FLASH_STEP apart, alternating these dresses.
local FLASH_RIGS = 12
local FLASH_NEAR, FLASH_STEP = 6, 4
local FLASH_DRESS: { { [string]: string } } = {
	{ DropTrail = "Trail_Storm", Cape = "Cape_Thunder" },
	{ Head = "Head_Crown" },
}
-- C134Frames
local FRAME_SECONDS = 3
local FRAME_WAIT = 1 -- seconds for a first RenderStepped (none: the display sleeps)
local P95 = 0.95
local FRAME_STATS = { "RenderCPUFrameTime", "RenderGPUFrameTime", "SceneDrawcallCount" }
-- C134 Aura's Feet frame (R2-S11-AURAFEET): attachments against the floor under you.
local FEET_SLACK = 0.05 -- studs; Slice 11's frame sat 0.15 too deep
local OLD_FEET = 3.4 -- the control: Slice 11's Theme.Fx.Cos.RootAboveFeet, the effect tool's rig
local FEET_WIN = "WinFx_Beam" -- the WinFx played on you for its Feet frame (BeamBase is at the feet)
local FLOOR_PROBE = 8 -- studs under your root to look for the floor
local STAND_SECONDS = 2 -- for you to stand on it (a jump would read the air under you)
local NOT_READ = -1
-- C134 Aura's volumes (R2-S11-MOTEPOINT): a fixture wearer per aura row at these studs, the first moved FOLLOW_STEP
-- studs for the follow; positions within FOLLOW_SLACK, sizes and ShapePartial within SIZE_SLACK.
local VOLUME_RIGS = { 6, 9, 12, 15, 18 }
local FOLLOW_STEP = 6
local FOLLOW_SLACK = 0.01
local SIZE_SLACK = 0.001
local FOLLOW_BEATS = 2 -- Heartbeats after the move: CosmeticFx's follow has run at least once
local VOLUME_PREFIX = PREFIX .. "Volume_" -- CosmeticFx's volume parts: then the template Attachment's name
local VOLUME_FOLDER = PREFIX .. COS_FX.Volume.Folder -- and their client Folder under Workspace
-- C134 Aura's driven lead (R2-S11-QUALITYTHIN): your ring's first card within LEAD_BEATS Heartbeats of its attach, then
-- its cards over LEAD_WINDOW seconds within LEAD_SLACK of its rate x LEAD_WINDOW (3 +- 1 at 0.5/s; the clock's carry,
-- held at Lead.MaxCarry, keeps it at or a little under that rate).
local LEAD_BEATS = 2
local LEAD_WINDOW = 6
local LEAD_SLACK = 1
-- C134 Items (the Checks table): each fixture's distance, worn hat and cape, the effect that plays and its tier, the
-- same in the hub and a match (R2-S11-F2: Mythic full in matches).
local ITEM_RIGS: { { D: number, Head: string?, Cape: string?, Plays: string, Tier: string } } = {
	{ D = 5, Head = "Head_FlameHalo", Plays = "Head_FlameHalo", Tier = "Full" },
	{ D = 20, Cape = "Cape_Starfall", Plays = "Cape_Starfall", Tier = "Quiet" },
	{
		D = 30,
		Head = "Head_PrismHalo",
		Cape = "Cape_Void",
		Plays = "Head_PrismHalo",
		Tier = "Quiet",
	},
	{
		D = 35,
		Head = "Head_Crown",
		Cape = "Cape_Starfall",
		Plays = "Cape_Starfall",
		Tier = "Quiet",
	},
	{ D = 40, Head = "Head_Crown", Plays = "Head_Crown", Tier = "Quiet" },
	{ D = 45, Head = "Head_Crown", Cape = "Cape_Phoenix", Plays = "Head_Crown", Tier = "Quiet" },
	{ D = 50, Cape = "Cape_Phoenix", Plays = "Cape_Phoenix", Tier = "Quiet" },
	{ D = 70, Head = "Head_FlameHalo", Plays = "Head_FlameHalo", Tier = "Off" },
}
local CONTROL_RIG = 40 -- the rig ItemFullEveryone must make Full
local MATCH_TRAILS = 8
local MATCH_MYTHICS = { "Head_FlameHalo", "Cape_Void" }
-- C134 Kill's flash duck (D6; the Game Master's amendment, option a): studs from you, and the kill effect that flashes.
local DUCK_THUNDER = 4 -- a Cape_Thunder wearer: the nearest, Full, 3 flashes, muted behind your item's 2
local DUCK_CROWN = 6 -- a Head_Crown wearer: Quiet, 1 flash, fits (2 + 1 = 3) until the Thunderclap takes 1
local DUCK_KILL = "KillFx_Thunder"
local DUCK_SLACK = 0.5 -- seconds past FxSeconds + ClearPad for the Crown to come back
-- C134RoomFlash (G5): the scratch clone's two flashing slots and the flashing preview.
local ROOM_TRAIL = "Trail_Storm"
local ROOM_CAPE = "Cape_Thunder"
local ROOM_OTHER_TRAIL = "Trail_Void" -- a trail with no flash, worn first so the Storm trail is the one tried on last
local ROOM_KILL = "KillFx_Thunder"
local FLASH_CEIL_SLACK = 1e-9 -- as CosmeticFx's ceil of FxFlashes

local FxProbe = {}

local parts: { [string]: { [string]: any } } = {}
local baseline: { [string]: any }? = nil

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function encode(out: { [string]: any }): string
	local ok, json = pcall(HttpService.JSONEncode, HttpService, out)
	return if ok then json else HttpService:JSONEncode({ ok = false, why = "encode failed" })
end

local function scene(): string
	return CosmeticFx.Debug().scene
end

local function rootOf(model: Instance?): BasePart?
	local r = if model then model:FindFirstChild(ROOT_NAME) else nil
	return if r and r:IsA("BasePart") then r else nil
end

local function myRoot(): BasePart?
	return rootOf(player.Character)
end

local function waitUntil(test: () -> boolean, seconds: number): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait()
	end
	return test()
end

local function rigFolder(): Folder
	local found = workspace:FindFirstChild(RIG_FOLDER)
	if found and found:IsA("Folder") then
		return found
	end
	local folder = Instance.new("Folder")
	folder.Name = RIG_FOLDER
	folder.Parent = workspace
	return folder
end

-- A fresh rig at `distance` studs from you round a ring (angle in degrees), dressed through Shared.Wear.
local function makeRig(
	name: string,
	distance: number,
	angle: number,
	dress: { [string]: string }
): Model?
	local here = myRoot()
	if not here then
		return nil
	end
	local rig = CharacterRig.Build()
	rig.Name = name
	local spot = CFrame.new(here.Position)
		* CFrame.Angles(0, math.rad(angle), 0)
		* CFrame.new(0, 0, -distance)
	rig:PivotTo(spot)
	local r = rootOf(rig)
	if r then
		r.Anchored = true
	end
	rig.Parent = rigFolder()
	if dress.Head then
		Wear.Attach(rig, "Head", dress.Head)
	end
	if dress.Cape then
		Wear.Attach(rig, "Cape", dress.Cape)
	end
	if dress.DropTrail then
		Wear.AttachTrail(rig, dress.DropTrail)
	end
	CosmeticFx._AddFixture(rig, dress)
	return rig
end

local function clearRigs()
	CosmeticFx._ClearFixtures()
	local folder = workspace:FindFirstChild(RIG_FOLDER)
	if folder then
		folder:Destroy()
	end
end

local function resetAll()
	clearRigs()
	CosmeticFx._SetLowEnd(nil)
	CosmeticFx._SetFeet(nil)
	for _, name in
		{
			"AuraInMatch",
			"ItemFullEveryone",
			"NoKillCap",
			"NoWinPause",
			"NoFlashGuard",
			"PointMotes",
			"RateLeads",
		}
	do
		CosmeticFx._Break(name, false)
	end
	CosFx._SetLedger(nil)
	KitAssets._SetEnabled(nil)
	CosmeticFx._ResetPlays()
	CosmeticFx._ScanNow()
end

-- Readings every scan (settleFirst: until the ledger's tiers are applied, none held for Ladder.UpgradeHoldSeconds and
-- none waiting to attach, within HOLD_SLACK more), then every SAMPLE_GAP for `seconds`: the most live particles and
-- ledger.spent against the least cap any reading reports, and the most flash events the flash pass used.
local function watch(seconds: number, settleFirst: boolean): { [string]: any }
	local out: { [string]: any } =
		{ most = 0, spent = 0, flashes = 0, cap = math.huge, samples = 0, settled = true }
	local function read(d: { [string]: any })
		out.most = math.max(out.most, d.live)
		out.spent = math.max(out.spent, if d.ledger then d.ledger.spent else 0)
		out.flashes = math.max(out.flashes, d.flashes.used)
		out.cap = math.min(out.cap, d.cap)
		out.samples += 1
	end
	if settleFirst then
		local settled = false
		local deadline = os.clock() + LADDER.UpgradeHoldSeconds + HOLD_SLACK
		repeat
			CosmeticFx._ScanNow()
			local d = CosmeticFx.Debug()
			read(d)
			settled = d.held == 0 and d.attachWaiting == 0
			if not settled then
				task.wait()
			end
		until settled or os.clock() >= deadline
		out.settled = settled
	end
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		read(CosmeticFx.Debug())
		task.wait(SAMPLE_GAP)
	end
	out.within = out.most <= out.cap and out.spent <= out.cap
	return out
end

-- The live particles' most over SAMPLE_SECONDS, against the cap each sample reports.
local function sampleLive(seconds: number?): { [string]: any }
	return watch(seconds or SAMPLE_SECONDS, false)
end

-- The ledger's tiers applied (see watch); false when they are not within HOLD_SLACK more.
local function settle(): boolean
	return watch(0, true).settled
end

local function entriesFor(host: Instance?, kind: string): { { [string]: any } }
	local out: { { [string]: any } } = {}
	for _, e in CosmeticFx.Debug().entries do
		if e.kind == kind and not e.room and (host == nil or e.host == host.Name) then
			table.insert(out, e)
		end
	end
	return out
end

local function tierOf(host: Instance?, kind: string): string
	local list = entriesFor(host, kind)
	return if #list > 0 then list[1].tier else "none"
end

-- The town rows of one Debug by host name, then kind.
local function townRows(d: { [string]: any }): { [string]: { [string]: { [string]: any } } }
	local out: { [string]: { [string]: { [string]: any } } } = {}
	for _, e in d.entries do
		if not e.room and e.token == nil and type(e.host) == "string" then
			local byKind = out[e.host] or {}
			byKind[e.kind] = e
			out[e.host] = byKind
		end
	end
	return out
end

-- A template emitter's Min rate (D1): its LowRate, else its RateQuiet (or Rate) x Item.LowEndRate.
local function minRateOf(source: ParticleEmitter): number
	local low, quiet, rate =
		source:GetAttribute("LowRate"),
		source:GetAttribute("RateQuiet"),
		source:GetAttribute("Rate")
	if type(low) == "number" then
		return low
	end
	local base = if type(quiet) == "number"
		then quiet
		elseif type(rate) == "number" then rate
		else source.Rate
	return base * COS_FX.Item.LowEndRate
end

-- A template emitter's Full rate on this path, as CosmeticFx takes it: RateFull, else Rate (the attribute, else the
-- property); on low-end its LowRate, else that x Item.LowEndRate.
local function fullRateOf(source: ParticleEmitter, lowEnd: boolean): number
	local full, loop, low =
		source:GetAttribute("RateFull"), source:GetAttribute("Rate"), source:GetAttribute("LowRate")
	local base = if type(full) == "number"
		then full
		elseif type(loop) == "number" then loop
		else source.Rate
	if lowEnd then
		return if type(low) == "number" then low else base * COS_FX.Item.LowEndRate
	end
	return base
end

-- An emitter's rate (R2-S11-QUALITYTHIN): a driven lead's DrivenRate (the clock's), else its Rate.
local function rateOf(e: ParticleEmitter): number
	local driven = e:GetAttribute(LEAD.RateAttribute)
	return if type(driven) == "number" then driven else e.Rate
end

-- Whether an emitter runs on its path (R2-S11-QUALITYTHIN): the lead of a Lead.Driven kind on the clock (Rate 0 and a
-- DrivenRate); every other emitter, and a lead of another kind, on the engine's Rate (no DrivenRate).
local function pathOk(e: ParticleEmitter, lead: boolean, kind: string): boolean
	local driven = e:GetAttribute(LEAD.RateAttribute)
	if lead and LEAD.Driven[kind] == true then
		return e.Rate == 0 and type(driven) == "number"
	end
	return driven == nil
end

local function prefixed(under: Instance?, name: string): { Instance }
	local out: { Instance } = {}
	for _, inst in if under then under:GetDescendants() else {} do
		if string.sub(inst.Name, 1, #name) == name then
			table.insert(out, inst)
		end
	end
	return out
end

-- Where an entry of `kind` on a host emits from: CosmeticFx._HoldersOf (its holder Attachments and volume parts, which
-- live outside the host); none without a host.
local function holdersOf(host: Instance?, kind: string): { Instance }
	local model = if host and host:IsA("Model") then host else nil
	return if model then CosmeticFx._HoldersOf(model, kind) else {}
end

local function enabledEmitters(host: Instance?, kind: string): number
	local n = 0
	for _, holder in holdersOf(host, kind) do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") and e.Enabled then
				n += 1
			end
		end
	end
	return n
end

-- A template's joiners in a slot (R2-S11-MOTEPOINT): the emitters on its Attachments with a CosFx.Volume plan, by
-- "<attachment>|<emitter>", how many, and their emitters' names.
local function joinersOf(
	template: Instance?,
	slot: string
): ({ [string]: CosFx.VolumePlan }, number, { [string]: boolean })
	local plans: { [string]: CosFx.VolumePlan } = {}
	local names: { [string]: boolean } = {}
	local n = 0
	for _, source in if template then template:GetChildren() else {} do
		if source:IsA("Attachment") then
			for _, e in source:GetChildren() do
				local plan = CosFx.Volume(e, slot)
				if plan then
					plans[source.Name .. "|" .. e.Name] = plan
					names[e.Name] = true
					n += 1
				end
			end
		end
	end
	return plans, n, names
end

-- A Min entry on a rig (D1): exactly one enabled emitter, its template's lead, at the lead's Min rate (rateOf) on its
-- kind's path (pathOk: a driven lead at Rate 0 with the Min rate as its DrivenRate, R2-S11-QUALITYTHIN).
local function minOk(rig: Instance, kind: string, id: string): (boolean, number)
	local template = CosFx.Template(id)
	local on, ok = 0, template ~= nil
	for _, holder in holdersOf(rig, kind) do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") and e.Enabled then
				on += 1
				local source = if template then template:FindFirstChild(e.Name, true) else nil
				ok = ok
					and source ~= nil
					and source:IsA("ParticleEmitter")
					and CosFx.IsLead(source)
					and math.abs(rateOf(e) - minRateOf(source :: ParticleEmitter)) <= EPSILON
					and pathOk(e, true, kind)
			end
		end
	end
	return ok and on == 1, on
end

-- The orbit attachments the town's Full and Quiet item entries carry: what orbitMoves reads (Min and Off move none).
local function orbitWant(): number
	local n = 0
	for _, e in CosmeticFx.Debug().entries do
		if
			not e.room
			and e.token == nil
			and e.kind == "Item"
			and (e.tier == "Full" or e.tier == "Quiet")
		then
			local template = CosFx.Template(e.id)
			for _, child in if template then template:GetChildren() else {} do
				if child:IsA("Attachment") and type(child:GetAttribute("OrbitR")) == "number" then
					n += 1
				end
			end
		end
	end
	return n
end

local function orbitMost(): number
	local most = 0
	for _ = 1, FRAMES do
		RunService.Heartbeat:Wait()
		most = math.max(most, CosmeticFx.Debug().orbitMoves)
	end
	return most
end

local function killSets(): number
	local tokens: { [string]: boolean } = {}
	local n = 0
	for _, child in workspace.Terrain:GetChildren() do
		local token = string.match(child.Name, "^" .. PREFIX .. "Kill_(%d+)_")
		if token and not tokens[token] then
			tokens[token] = true
			n += 1
		end
	end
	return n
end

local function shotsOf(kind: string): { { [string]: any } }
	local out: { { [string]: any } } = {}
	for _, e in CosmeticFx.Debug().entries do
		if e.kind == kind and e.token ~= nil and not e.room then
			table.insert(out, e)
		end
	end
	return out
end

local function dropped(): { [string]: number }
	return CosmeticFx.Debug().dropped
end

-- ─── C134Caps ──────────────────────────────────────────────────────────────

-- A rig's distance on the crowd rings (dense: C134Frames' rings within 15 studs).
local function ringSpot(index: number, dense: boolean): number
	if dense then
		return DENSE_NEAR + ((index - 1) % DENSE_COUNT) * DENSE_STEP
	end
	return RING_NEAR + ((index - 1) % RING_COUNT) * RING_STEP
end

-- One crowd, settled and sampled: live and ledger.spent within the cap, you and every rig within Range showing its aura
-- and item (n of each), the rig past Range nothing, and at CONTROL_CROWD every Min entry its lead alone at its Min rate
-- with the orbits moving on the Full and Quiet entries only.
local function crowdReading(rigs: { Model }, far: Model?, n: number): { [string]: any }
	local r = watch(CROWD_SAMPLE, true)
	local d = CosmeticFx.Debug()
	local rows = townRows(d)
	local function tier(host: Instance?, kind: string): string
		local byKind = if host then rows[host.Name] else nil
		local row = if byKind then byKind[kind] else nil
		return if row then row.tier else "none"
	end
	local hosts: { Instance } = {}
	if player.Character then
		table.insert(hosts, player.Character)
	end
	for _, rig in rigs do
		table.insert(hosts, rig)
	end
	local shown = { aura = 0, item = 0, stream = 0 }
	local hidden = 0
	for _, host in hosts do
		local aura, item, stream = tier(host, "Aura"), tier(host, "Item"), tier(host, "Stream")
		shown.aura += if aura ~= "Off" and aura ~= "none" then 1 else 0
		shown.item += if item ~= "Off" and item ~= "none" then 1 else 0
		shown.stream += if stream ~= "Off" and stream ~= "none" then 1 else 0
		if aura == "Off" or aura == "none" or item == "Off" or item == "none" then
			hidden += 1
		end
	end
	local farOff = far ~= nil
	for _, kind in { "Aura", "Item", "Stream" } do
		local t = tier(far, kind)
		farOff = farOff and (t == "Off" or t == "none")
	end
	local minFails, mins = 0, 0
	local orbit = { moves = 0, want = 0 }
	-- the volumes (R2-S11-MOTEPOINT): the town's parented volume parts against the attached auras' joiners
	local volumes, volumesWant = d.volumes.town, 0
	if n == CONTROL_CROWD then
		for _, rig in rigs do
			for _, kind in { "Aura", "Item" } do
				local byKind = rows[rig.Name]
				local row = if byKind then byKind[kind] else nil
				if row and row.tier == "Min" then
					mins += 1
					if not minOk(rig, kind, row.id) then
						minFails += 1
					end
				end
			end
		end
		orbit = { moves = orbitMost(), want = orbitWant() }
		for _, e in d.entries do
			if not e.room and e.token == nil and e.kind == "Aura" and (e.attached or 0) > 0 then
				local _, joiners = joinersOf(CosFx.Template(e.id), "Aura")
				volumesWant += joiners
			end
		end
	end
	return {
		ok = r.within
			and r.settled
			and shown.aura == n
			and shown.item == n
			and hidden == 0
			and farOff
			and minFails == 0
			and orbit.moves == orbit.want
			and (n ~= CONTROL_CROWD or (volumesWant > 0 and volumes == volumesWant)),
		live = r.most,
		spent = r.spent,
		cap = r.cap,
		within = r.within,
		settled = r.settled,
		samples = r.samples,
		shown = shown,
		hidden = hidden,
		farOff = farOff,
		mins = mins,
		minFails = minFails,
		orbit = orbit,
		volumes = volumes,
		volumesWant = if n == CONTROL_CROWD then volumesWant else nil,
		ledger = d.ledger,
		tiers = d.tiers,
		inRange = d.inRange,
		emittersOn = d.emittersOn,
		largeCards = d.largeCards,
		leads = d.leads,
	}
end

-- The mixed ring's item tiers in distance order: with break-on-fail they only fall (Full, Quiet, then Min) once the
-- Quiet step refuses one; a step that skipped a refusal would put a farther, cheaper item above a nearer one.
local function mixedReading(rigs: { Model }): { [string]: any }
	local r = watch(SETTLE, true)
	local d = CosmeticFx.Debug()
	local rows = townRows(d)
	local tiers: { string } = {}
	local falling, mins, last = true, 0, math.huge
	for _, rig in rigs do
		local byKind = rows[rig.Name]
		local row = if byKind then byKind.Item else nil
		local t = if row then row.tier else "none"
		table.insert(tiers, t)
		local rank = TIER_RANK[t] or -1
		falling = falling and rank <= last
		last = rank
		mins += if t == "Min" then 1 else 0
	end
	return {
		ok = r.within and r.settled and falling and mins > 0,
		tiers = tiers,
		falling = falling,
		mins = mins,
		live = r.most,
		cap = r.cap,
		within = r.within,
		settled = r.settled,
		granted = if d.ledger then d.ledger.granted else nil,
	}
end

-- The flash pass's walk over the town rows, as CosmeticFx makes it (yours first, then by distance, one character's in
-- Ladder.FlashKinds order): each row that flashes fits the budget left or is muted. true when every row's muted flag
-- and the used total are the walk's.
local function flashWalk(d: { [string]: any }): (boolean, number)
	local rows: { { [string]: any } } = {}
	for _, e in d.entries do
		if not e.room and e.token == nil then
			table.insert(rows, e)
		end
	end
	local kinds = LADDER.FlashKinds
	table.sort(rows, function(a: { [string]: any }, b: { [string]: any }): boolean
		if a.own ~= b.own then
			return a.own == true
		end
		if a.distance ~= b.distance then
			return (a.distance or 0) < (b.distance or 0)
		end
		return (table.find(kinds, a.kind) or (#kinds + 1))
			< (table.find(kinds, b.kind) or (#kinds + 1))
	end)
	local budget = d.flashes.budget
	local used, ok = 0, true
	for _, e in rows do
		local cost = e.flashes or 0
		if cost > 0 then
			local fits = used + cost <= budget
			if fits then
				used += cost
			end
			ok = ok and e.muted == not fits
		end
	end
	return ok and used == d.flashes.used, used
end

local function c134Caps(): string
	if scene() ~= "Hub" then
		return encode({ ok = false, why = "C134Caps runs in the hub" })
	end
	local aura = player:GetAttribute("Cos_Aura")
	if type(aura) ~= "string" or aura == "" or tierOf(player.Character, "Item") == "none" then
		-- each crowd counts you among the players in range: your aura and item effect show too
		return encode({
			ok = false,
			why = "wear an aura and Head_PrismHalo first (t134Begin, then the room)",
		})
	end
	-- The control first: with the ledger off every step is granted whatever the cap.
	CosFx._SetLedger(false)
	local controlSum, controlCap = CosFx.SceneSum("Hub", false, CONTROL_CROWD)
	CosFx._SetLedger(nil)
	local sums: { [string]: any } = {}
	local sumsOk = true
	for _, name in { "Hub", "MatchFight", "MatchWin" } do
		local rows: { [string]: any } = {}
		for _, crowd in LADDER.DesignCrowd[if name == "Hub" then "Hub" else "Match"] or {} do
			local live, cap = CosFx.SceneSum(name, false, crowd)
			local low, lowCap = CosFx.SceneSum(name, true, crowd)
			rows[tostring(crowd)] = { live = live, cap = cap, low = low, lowCap = lowCap }
			sumsOk = sumsOk and live <= cap and low <= lowCap
		end
		sums[name] = {
			crowds = rows,
			maxCrowd = CosFx.MaxCrowd(name, false),
			maxCrowdLow = CosFx.MaxCrowd(name, true),
		}
	end
	local roomLive, roomCap = CosFx.SceneSum("Room", false)
	local roomLow, roomLowCap = CosFx.SceneSum("Room", true)
	sums.Room = { live = roomLive, cap = roomCap, low = roomLow, lowCap = roomLowCap }
	sumsOk = sumsOk and roomLive <= roomCap and roomLow <= roomLowCap
	local orders: { [string]: { string } } = {}
	for _, slot in { "DropTrail", "KillFx", "Aura", "WinFx" } do
		orders[slot] = CosFx.Order(slot)
	end
	-- The crowds: you and n - 1 HUB_WORST rigs on the rings, the rig at OUT_RIG, normal and low-end.
	local far = makeRig("FxCapsFar", OUT_RIG, 0, HUB_WORST)
	local rigs: { Model } = {}
	local crowds: { [string]: any } = {}
	local crowdsOk = far ~= nil
	for _, n in CROWDS do
		for index = #rigs + 1, n - 1 do
			local rig =
				makeRig("FxCaps" .. index, ringSpot(index, false), index * GOLDEN, HUB_WORST)
			if rig then
				table.insert(rigs, rig)
			end
		end
		CosmeticFx._SetLowEnd(nil)
		local row = crowdReading(rigs, far, n)
		CosmeticFx._SetLowEnd(true)
		row.low = crowdReading(rigs, far, n)
		CosmeticFx._SetLowEnd(nil)
		crowds[tostring(n)] = row
		crowdsOk = crowdsOk and row.ok and row.low.ok
	end
	-- The control's client half: the same CONTROL_CROWD with the ledger off passes the cap.
	CosFx._SetLedger(false)
	local unledgered = watch(CROWD_SAMPLE, true)
	CosFx._SetLedger(nil)
	settle()
	local clientControl = {
		failed = unledgered.most > unledgered.cap,
		live = unledgered.most,
		cap = unledgered.cap,
	}
	clearRigs()
	-- The mixed ring: control first (the ledger off grants every Quiet, so no item stays at Min), then the ledger.
	local mixedRigs: { Model } = {}
	for index = 1, MIXED_RIGS do
		local dress = table.clone(MIXED_ITEMS[(index - 1) % #MIXED_ITEMS + 1])
		dress.Aura = HUB_WORST.Aura
		dress.DropTrail = HUB_WORST.DropTrail
		local rig = makeRig(
			"FxMixed" .. index,
			MIXED_NEAR + (index - 1) * MIXED_STEP,
			index * GOLDEN,
			dress
		)
		if rig then
			table.insert(mixedRigs, rig)
		end
	end
	CosFx._SetLedger(false)
	local mixedOff = mixedReading(mixedRigs)
	CosFx._SetLedger(nil)
	local mixed = mixedReading(mixedRigs)
	clearRigs()
	-- The flash crowd: control first (no guard: the screen passes MaxFlashesPerSecond), then the pass.
	for index = 1, FLASH_RIGS do
		makeRig(
			"FxFlash" .. index,
			FLASH_NEAR + (index - 1) * FLASH_STEP,
			index * GOLDEN,
			FLASH_DRESS[(index - 1) % #FLASH_DRESS + 1]
		)
	end
	CosmeticFx._Break("NoFlashGuard", true)
	local unguarded = watch(SETTLE, true)
	CosmeticFx._Break("NoFlashGuard", false)
	local guarded = watch(SAMPLE_SECONDS, true)
	local guardedDebug = CosmeticFx.Debug()
	local walked, walkUsed = flashWalk(guardedDebug)
	local flash = {
		ok = guarded.within and guarded.settled and guarded.flashes <= MAX_FLASHES and walked,
		used = guarded.flashes,
		budget = guardedDebug.flashes.budget,
		muted = guardedDebug.flashes.muted,
		walk = walked,
		walkUsed = walkUsed,
		within = guarded.within,
		settled = guarded.settled,
	}
	clearRigs()
	-- The room's previews on a scratch rig: aura, stream and item at Full, the worst KillFx and WinFx.
	local scratch = makeRig("FxCapsRoom", 8, 0, HUB_WORST)
	local previews: { [string]: any } = { played = false }
	if scratch then
		CosmeticFx._ClearFixtures()
		CosmeticFx.SyncPreview(scratch, HUB_WORST)
		local kill =
			CosmeticFx.PlayPreview("KillFx", "KillFx_Star", (rootOf(scratch) :: BasePart).CFrame)
		local win = CosmeticFx.PlayPreview("WinFx", "WinFx_Fireworks", scratch)
		previews = sampleLive(SETTLE * 2)
		previews.played = kill and win
		CosmeticFx.ClearPreview()
	end
	clearRigs()
	-- A kill effect in the hub is dropped.
	local before = dropped().Hub or 0
	CosmeticFx._Receive("KillFx", 1, (myRoot() :: BasePart).Position)
	local hubDropped = (dropped().Hub or 0) - before
	resetAll()
	local control = {
		failed = controlSum > controlCap
			and clientControl.failed
			and mixedOff.mins == 0
			and unguarded.flashes > MAX_FLASHES,
		sum = controlSum,
		cap = controlCap,
		client = clientControl,
		mixed = { failed = mixedOff.mins == 0, mins = mixedOff.mins, tiers = mixedOff.tiers },
		flash = { failed = unguarded.flashes > MAX_FLASHES, used = unguarded.flashes },
	}
	local ok = control.failed
		and sumsOk
		and crowdsOk
		and mixed.ok
		and flash.ok
		and previews.within == true
		and previews.played == true
		and hubDropped == 1
	return encode({
		ok = ok,
		control = control,
		real = {
			sums = sums,
			orders = orders,
			crowds = crowds,
			mixed = mixed,
			flash = flash,
			previews = previews,
			killInHub = { dropped = hubDropped },
		},
	})
end

-- ─── C134Trail ─────────────────────────────────────────────────────────────

local function keysOf(sequence: NumberSequence): { number }
	local out: { number } = {}
	for _, key in sequence.Keypoints do
		table.insert(out, key.Time)
		table.insert(out, key.Value)
	end
	return out
end

local function sameKeys(sequence: NumberSequence, want: { { number } }): boolean
	local keys = sequence.Keypoints
	if #keys ~= #want then
		return false
	end
	for index, key in keys do
		local row = want[index]
		if math.abs(key.Time - row[1]) > EPSILON or math.abs(key.Value - row[2]) > EPSILON then
			return false
		end
	end
	return true
end

-- One row's ribbon on the rig against its template and the rarity table.
local function trailFaults(rig: Model, id: string): ({ string }, { [string]: any })
	local fails: { string } = {}
	local row = COS.Rows[id]
	local look = CosFx.TrailLook(id)
	local r = rootOf(rig)
	local ribbon = if r then r:FindFirstChild(TRAIL_NAME) else nil
	if not row or not look or not ribbon or not ribbon:IsA("Trail") then
		return { id .. ": no row, template or ribbon" }, {}
	end
	local a0, a1 = ribbon.Attachment0, ribbon.Attachment1
	local gap = if a0 and a1 then (a0.Position - a1.Position).Magnitude else -1
	local width = TRAIL.WidthByRarity[row.Rarity]
	local white = Color3.new(1, 1, 1)
	local colors = ribbon.Color.Keypoints
	local checks = {
		width = math.abs(gap - width) <= EPSILON,
		lifetime = math.abs(ribbon.Lifetime - TRAIL.LifetimeByRarity[row.Rarity]) <= EPSILON,
		length = math.abs(ribbon.TextureLength - TRAIL.LengthPerWidth * width) <= EPSILON,
		wrap = ribbon.TextureMode == Enum.TextureMode.Wrap,
		texture = ribbon.Texture == look.Texture and ribbon.Texture ~= "",
		widthScale = sameKeys(
			ribbon.WidthScale,
			{ { 0, TRAIL.WidthScale[1] }, { 1, TRAIL.WidthScale[2] } }
		),
		transparency = sameKeys(ribbon.Transparency, TRAIL.Transparency),
		white = colors[1].Value == white and colors[#colors].Value == white,
		glow = math.abs(ribbon.LightEmission - look.LightEmission) <= EPSILON,
		faceCamera = ribbon.FaceCamera,
	}
	for name, passed in checks do
		if not passed then
			table.insert(fails, id .. " " .. name)
		end
	end
	return fails, { gap = gap, texture = ribbon.Texture, keys = keysOf(ribbon.WidthScale) }
end

-- A rig's client stream: its emitters, their Rates (sorted), whether all are on and whether any is.
local function streamOf(rig: Model): (number, { number }, boolean, boolean)
	local emitters, all, any = 0, true, false
	local rates: { number } = {}
	for _, holder in prefixed(rootOf(rig), PREFIX .. "Stream") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				emitters += 1
				table.insert(rates, e.Rate)
				all = all and e.Enabled
				any = any or e.Enabled
			end
		end
	end
	table.sort(rates)
	return emitters, rates, emitters > 0 and all, any
end

-- Two Rate lists alike (both sorted), within EPSILON.
local function sameRates(got: { number }, want: { number }): boolean
	if #got ~= #want then
		return false
	end
	local sorted = table.clone(want)
	table.sort(sorted)
	for index, rate in sorted do
		if math.abs(got[index] - rate) > EPSILON then
			return false
		end
	end
	return true
end

local function c134Trail(): string
	if scene() ~= "Hub" then
		return encode({ ok = false, why = "C134Trail runs in the hub" })
	end
	local rig = makeRig("FxTrail", 8, 90, {})
	if not rig then
		return encode({ ok = false, why = "no character" })
	end
	CosmeticFx._ClearFixtures()
	-- The control: with kit art off this VM wears today's flat ribbon.
	KitAssets._SetEnabled(false)
	Wear.RemoveTrail(rig)
	Wear.AttachTrail(rig, "Trail_Sparks")
	local rigRoot = rootOf(rig)
	local found = if rigRoot then rigRoot:FindFirstChild(TRAIL_NAME) else nil
	local flat: Trail? = if found and found:IsA("Trail") then found else nil
	local flatGap = -1
	local flatTexture = "?"
	if flat and flat.Attachment0 and flat.Attachment1 then
		flatGap = (flat.Attachment0.Position - flat.Attachment1.Position).Magnitude
		flatTexture = flat.Texture
	end
	KitAssets._SetEnabled(nil)
	local control = {
		failed = flatTexture == "" and math.abs(flatGap - SPARKS_FLAT) <= EPSILON,
		gap = flatGap,
	}
	local fails: { string } = {}
	local rows: { [string]: any } = {}
	local streams: { [string]: any } = {}
	-- The streams' emitters and Rates are the template's: no flash pass here (your own item's flashes come first in it
	-- and would mute Trail_Storm's bolts; C134 Caps proves the pass).
	CosmeticFx._Break("NoFlashGuard", true)
	for _, id in CosFx.Order("DropTrail") do
		Wear.RemoveTrail(rig)
		Wear.AttachTrail(rig, id)
		local rowFails, reading = trailFaults(rig, id)
		for _, fault in rowFails do
			table.insert(fails, fault)
		end
		rows[id] = reading
		-- The stream: the rig as a fixture wearing this trail.
		CosmeticFx._AddFixture(rig, { DropTrail = id })
		settle()
		local emitters, rates, allOn = streamOf(rig)
		CosmeticFx._SetLowEnd(true)
		CosmeticFx._ScanNow()
		local _, lowRates, _, lowAnyOn = streamOf(rig)
		CosmeticFx._SetLowEnd(nil)
		CosmeticFx._ClearFixtures()
		CosmeticFx.Strip(rig)
		local look = CosFx.TrailLook(id)
		local want = STREAMS[id]
		streams[id] = { emitters = emitters, rates = rates, lowRates = lowRates }
		local lowZero = true
		for _, rate in lowRates do
			lowZero = lowZero and rate == 0
		end
		if want then
			if
				look == nil
				or not look.Stream
				or emitters ~= #want
				or not sameRates(rates, want)
				or not allOn
				or lowAnyOn
				or not lowZero
			then
				table.insert(fails, id .. " stream")
			end
		elseif emitters ~= 0 or (look ~= nil and look.Stream) then
			table.insert(fails, id .. " has a stream")
		end
	end
	CosmeticFx._Break("NoFlashGuard", false)
	local sparks = rows.Trail_Sparks and rows.Trail_Sparks.gap or 0
	if sparks <= SPARKS_FLAT then
		table.insert(fails, "Trail_Sparks is not wider than the flat ribbon")
	end
	-- Your own trail as the server built it, beside the same row built here.
	local worn = Wear.Worn(player.Character :: Model).Trail
	local ownId = player:GetAttribute("Cos_DropTrail")
	Wear.RemoveTrail(rig)
	if type(ownId) == "string" and ownId ~= "" then
		Wear.AttachTrail(rig, ownId)
	end
	local built = Wear.Worn(rig).Trail
	local server = {
		id = ownId,
		width = if worn then worn.Width else nil,
		texture = if worn then worn.Texture else nil,
		color = if worn then worn.Color else nil,
	}
	local client = {
		width = if built then built.Width else nil,
		texture = if built then built.Texture else nil,
		color = if built then built.Color else nil,
	}
	local same = worn ~= nil
		and built ~= nil
		and math.abs((worn.Width or -1) - (built.Width or -2)) <= EPSILON
		and worn.Texture == built.Texture
		and worn.Color == built.Color
	resetAll()
	return encode({
		ok = control.failed and #fails == 0 and same,
		control = control,
		real = {
			fails = fails,
			rows = rows,
			streams = streams,
			own = { server = server, client = client, same = same },
		},
	})
end

-- ─── C134Aura ──────────────────────────────────────────────────────────────

-- Your aura's emitters, on its holders and in its volumes: how many, how many enabled, all LockedToPart, and every
-- rate (rateOf) the template's (its LowRate on low-end), each on its path (pathOk: the ring driven).
local function ownAura(): (number, number, boolean, boolean)
	local holders = holdersOf(player.Character, "Aura")
	local emitters, enabled, locked, rates = 0, 0, true, true
	local id = player:GetAttribute("Cos_Aura")
	local template = if type(id) == "string" then CosFx.Template(id) else nil
	local lowEnd = CosmeticFx.Debug().lowEnd
	for _, holder in holders do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				emitters += 1
				enabled += if e.Enabled then 1 else 0
				locked = locked and e.LockedToPart
				local source = if template then template:FindFirstChild(e.Name, true) else nil
				if source and source:IsA("ParticleEmitter") then
					local want = if lowEnd
						then source:GetAttribute("LowRate")
						else source:GetAttribute("Rate")
					rates = rates
						and type(want) == "number"
						and math.abs(rateOf(e) - want) <= EPSILON
						and pathOk(e, CosFx.IsLead(source), "Aura")
				end
			end
		end
	end
	return emitters, enabled, locked, rates
end

-- The floor under you: a CanCollide ray down from your root, past your character and the fixture rigs; nil unless you
-- stand (a jump would read the air under you) and it lands within FLOOR_PROBE.
local function floorUnder(): number?
	local character = player.Character
	local r = myRoot()
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not r or not humanoid or humanoid.FloorMaterial == Enum.Material.Air then
		return nil
	end
	local exclude: { Instance } = { character }
	local rigs = workspace:FindFirstChild(RIG_FOLDER)
	if rigs then
		table.insert(exclude, rigs)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	local hit = workspace:Raycast(r.Position, Vector3.new(0, -FLOOR_PROBE, 0), params)
	return if hit then hit.Position.Y else nil
end

-- The worst gap between a Feet frame's attachments, each measured up from the floor, and its template's attachment
-- heights (the manifest's y, feet at 0), both in height order; NOT_READ when there are none or the counts differ.
local function feetGap(holders: { Instance }, template: Instance?, floorY: number): number
	local got: { number } = {}
	for _, holder in holders do
		if holder:IsA("Attachment") then
			table.insert(got, holder.WorldPosition.Y - floorY)
		end
	end
	local want: { number } = {}
	for _, source in if template then template:GetChildren() else {} do
		if source:IsA("Attachment") then
			table.insert(want, source.CFrame.Position.Y)
		end
	end
	if #got == 0 or #got ~= #want then
		return NOT_READ
	end
	table.sort(got)
	table.sort(want)
	local worst = 0
	for index, y in want do
		worst = math.max(worst, math.abs(got[index] - y))
	end
	return math.floor(worst * 1000 + 0.5) / 1000
end

-- Your aura and a FEET_WIN preview on you, each against the floor under you, as gaps in studs (NOT_READ: not there).
local function feetNow(auraId: string): { [string]: any }
	CosmeticFx._ScanNow()
	local character = player.Character
	local r = myRoot()
	local floorY = floorUnder()
	local out: { [string]: any } = { floor = floorY, aura = NOT_READ, win = NOT_READ }
	if not character or not r or not floorY then
		return out
	end
	out.aura = feetGap(prefixed(r, PREFIX .. "Aura"), CosFx.Template(auraId), floorY)
	if CosmeticFx.PlayPreview("WinFx", FEET_WIN, character) then
		-- The preview's own holders: its token's name (a WinFx shot still playing on you has another).
		local token = 0
		for _, e in CosmeticFx.Debug().entries do
			if e.kind == "WinFx" and e.room == true and type(e.token) == "number" then
				token = math.max(token, e.token)
			end
		end
		local holders: { Instance } = {}
		for _, child in r:GetChildren() do
			if child:IsA("Attachment") and child.Name == PREFIX .. "Win_" .. token then
				table.insert(holders, child)
			end
		end
		out.win = feetGap(holders, CosFx.Template(FEET_WIN), floorY)
	end
	CosmeticFx.ClearPreview()
	return out
end

local function thousandths(value: number): number
	return math.floor(value * 1000 + 0.5) / 1000
end

-- Where a volume of a rig's aura belongs (D3): the rig's soles (CharacterRig.RootCenterY() under its root, at its
-- scale), then its template Attachment's frame, then the plan's Lift.
local function volumeSpot(rig: Model, source: Attachment, plan: CosFx.VolumePlan): Vector3?
	local r = rootOf(rig)
	if not r then
		return nil
	end
	local soles = CFrame.new(0, -CharacterRig.RootCenterY() * rig:GetScale(), 0)
	return (r.CFrame * soles * source.CFrame * CFrame.new(0, plan.Lift, 0)).Position
end

-- One rig's aura volumes against its template's joiners (D3): exactly that many parts, each in the Folder under
-- Workspace (so outside every Model), anchored, with no collision, touch, query or shadow, invisible, named
-- VOLUME_PREFIX .. its Attachment, with one emitter that has the plan's Shape, ShapePartial, ShapeStyle and ShapeInOut,
-- the plan's Size, at its spot. Each part's faults by name; gap: the worst distance from a spot (NOT_READ: none read).
local function auraVolumes(rig: Model, auraId: string): { [string]: any }
	local template = CosFx.Template(auraId)
	local plans, want = joinersOf(template, "Aura")
	local faults: { [string]: { string } } = {}
	local partCount, worst = 0, NOT_READ
	for _, inst in holdersOf(rig, "Aura") do
		if not inst:IsA("BasePart") then
			continue
		end
		partCount += 1
		local bad: { string } = {}
		local emitters: { ParticleEmitter } = {}
		for _, child in inst:GetChildren() do
			if child:IsA("ParticleEmitter") then
				table.insert(emitters, child)
			end
		end
		local named = string.sub(inst.Name, 1, #VOLUME_PREFIX) == VOLUME_PREFIX
		local attachmentName = string.sub(inst.Name, #VOLUME_PREFIX + 1)
		local found = if named and template then template:FindFirstChild(attachmentName) else nil
		local source = if found and found:IsA("Attachment") then found else nil
		local e = emitters[1]
		local plan = if e and source then plans[attachmentName .. "|" .. e.Name] else nil
		local folder = inst.Parent
		if
			not folder
			or not folder:IsA("Folder")
			or folder.Name ~= VOLUME_FOLDER
			or folder.Parent ~= workspace
		then
			table.insert(bad, "folder")
		end
		if
			not inst.Anchored
			or inst.CanCollide
			or inst.CanTouch
			or inst.CanQuery
			or inst.CastShadow
		then
			table.insert(bad, "physics")
		end
		if inst.Transparency ~= 1 then
			table.insert(bad, "visible")
		end
		if not plan or not e or not source or #emitters ~= 1 then
			table.insert(bad, "not a planned volume")
		else
			if
				e.Shape ~= plan.Shape
				or math.abs(e.ShapePartial - plan.Partial) > SIZE_SLACK
				or e.ShapeStyle ~= plan.Style
				or e.ShapeInOut ~= plan.InOut
			then
				table.insert(bad, "shape")
			end
			local d = inst.Size - plan.Size
			if math.max(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) > SIZE_SLACK then
				table.insert(bad, "size")
			end
			local spot = volumeSpot(rig, source, plan)
			local gap = if spot then (inst.Position - spot).Magnitude else nil
			if gap == nil or gap > FOLLOW_SLACK then
				table.insert(bad, "spot")
			end
			if gap then
				worst = math.max(worst, thousandths(gap))
			end
		end
		if #bad > 0 then
			faults[inst.Name] = bad
		end
	end
	return {
		ok = next(faults) == nil and partCount == want and want > 0,
		parts = partCount,
		want = want,
		faults = faults,
		gap = worst,
	}
end

-- The volumes' control: with PointMotes, a rig's joiners are back on its holder Attachments and it has no part.
local function pointReading(rig: Model, auraId: string): { [string]: any }
	local _, want, names = joinersOf(CosFx.Template(auraId), "Aura")
	local partCount, onAttachment = 0, 0
	for _, inst in holdersOf(rig, "Aura") do
		if inst:IsA("BasePart") then
			partCount += 1
		elseif inst:IsA("Attachment") then
			for _, e in inst:GetChildren() do
				if e:IsA("ParticleEmitter") and names[e.Name] then
					onAttachment += 1
				end
			end
		end
	end
	return {
		failed = want > 0 and partCount == 0 and onAttachment == want,
		parts = partCount,
		onAttachment = onAttachment,
		want = want,
	}
end

-- The follow (D3): the rig moved FOLLOW_STEP studs; FOLLOW_BEATS Heartbeats later its volumes are at their new spots.
local function followReading(rig: Model, auraId: string): { [string]: any }
	local before = auraVolumes(rig, auraId)
	rig:PivotTo(rig:GetPivot() * CFrame.new(FOLLOW_STEP, 0, 0))
	for _ = 1, FOLLOW_BEATS do
		RunService.Heartbeat:Wait()
	end
	local after = auraVolumes(rig, auraId)
	return {
		ok = before.ok and after.ok,
		step = FOLLOW_STEP,
		beats = FOLLOW_BEATS,
		before = before.gap,
		gap = after.gap,
		parts = after.parts,
		faults = after.faults,
	}
end

-- C134 Aura's volumes (R2-S11-MOTEPOINT): one VOLUME_RIGS fixture wearer per aura row. The control first: PointMotes on,
-- the first rig's joiners back on its Attachments; then off, every row's volumes as planned, then the first rig's follow.
local function volumeReadings(): ({ [string]: any }, { [string]: any }, { [string]: any })
	local auraRows = CosFx.Order("Aura")
	local rigs: { [number]: Model } = {}
	for index, auraId in auraRows do
		local distance = VOLUME_RIGS[index]
		local rig = if distance
			then makeRig("FxVolume" .. index, distance, index * GOLDEN, { Aura = auraId })
			else nil
		if rig then
			rigs[index] = rig
		end
	end
	local first, firstId = rigs[1], auraRows[1]
	CosmeticFx._Break("PointMotes", true)
	local pointSettled = settle()
	local points: { [string]: any } = if first and firstId
		then pointReading(first, firstId)
		else { failed = false, why = "no first rig" }
	CosmeticFx._Break("PointMotes", false)
	local settled = settle()
	local rows: { [string]: any } = {}
	local passed = 0
	for index, auraId in auraRows do
		local rig = rigs[index]
		local row: { [string]: any } = if rig
			then auraVolumes(rig, auraId)
			else { ok = false, why = "no rig" }
		rows[auraId] = row
		passed += if row.ok then 1 else 0
	end
	local follow: { [string]: any } = if first and firstId
		then followReading(first, firstId)
		else { ok = false, why = "no first rig" }
	resetAll()
	points.failed = points.failed == true and pointSettled
	points.settled = pointSettled
	return {
		ok = settled and #auraRows > 0 and passed == #auraRows,
		passed = passed,
		of = #auraRows,
		settled = settled,
		rows = rows,
	},
		follow,
		points
end

-- Your aura's lead (CosFx.IsLead) among its emitters (CosmeticFx._HoldersOf), with its template source; nil when it is
-- not there.
local function ownLead(): (ParticleEmitter?, ParticleEmitter?)
	local id = player:GetAttribute("Cos_Aura")
	local template = if type(id) == "string" then CosFx.Template(id) else nil
	if not template then
		return nil, nil
	end
	for _, holder in holdersOf(player.Character, "Aura") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				local source = template:FindFirstChild(e.Name, true)
				if source and source:IsA("ParticleEmitter") and CosFx.IsLead(source) then
					return e, source
				end
			end
		end
	end
	return nil, nil
end

-- Your aura's town row's leadEmits (the cards CosmeticFx's clock emitted for it); NOT_READ without one.
local function ownLeadEmits(): number
	local row = entriesFor(player.Character, "Aura")[1]
	return if row and type(row.leadEmits) == "number" then row.leadEmits else NOT_READ
end

-- C134 Aura's driven lead (R2-S11-QUALITYTHIN, D8): the control first, RateLeads on (a change drops the town, so yours
-- attaches again on the engine's Rate): your ring at its Full rate with no DrivenRate, as before the clock. Then off
-- (attached again, driven): your ring at Rate 0 and Enabled with its Full rate as its DrivenRate, its first card out
-- within LEAD_BEATS Heartbeats (a lead leaving rate 0 starts at Lead.MaxCarry), then its leadEmits up by that rate x
-- LEAD_WINDOW within LEAD_SLACK over LEAD_WINDOW seconds (the seconds read are reported). With Lead.Driven.Aura off
-- there is no driven lead to read.
local function leadReadings(): ({ [string]: any }, { [string]: any })
	local lowEnd = CosmeticFx.Debug().lowEnd == true
	local lever = LEAD.Driven.Aura == true
	CosmeticFx._Break("RateLeads", true)
	local controlSettled = settle()
	local off, offSource = ownLead()
	local offWant = if offSource then fullRateOf(offSource, lowEnd) else NOT_READ
	local offDriven = if off then off:GetAttribute(LEAD.RateAttribute) else nil
	-- the readers' own test (pathOk, as minOk and itemRates use it) must reject this ring
	local offPath = if off then pathOk(off, true, "Aura") else nil
	local control = {
		failed = controlSettled
			and off ~= nil
			and offWant > 0
			and math.abs(off.Rate - offWant) <= EPSILON
			and offDriven == nil
			and offPath == false,
		rate = if off then off.Rate else nil,
		drivenRate = offDriven,
		want = offWant,
		pathOk = offPath,
		settled = controlSettled,
	}
	CosmeticFx._Break("RateLeads", false)
	local settled = settle()
	for _ = 1, LEAD_BEATS do
		RunService.Heartbeat:Wait()
	end
	local lead, source = ownLead()
	local want = if source then fullRateOf(source, lowEnd) else NOT_READ
	local rate = if lead then lead.Rate else nil
	local enabled = if lead then lead.Enabled else nil
	local drivenRate = if lead then lead:GetAttribute(LEAD.RateAttribute) else nil
	local before, started = ownLeadEmits(), os.clock()
	task.wait(LEAD_WINDOW)
	local after, seconds = ownLeadEmits(), os.clock() - started
	local rose = if before >= 0 and after >= 0 then after - before else NOT_READ
	local wantRose = if want > 0 then want * LEAD_WINDOW else NOT_READ
	resetAll()
	return {
		ok = lever
			and settled
			and lead ~= nil
			and rate == 0
			and enabled == true
			and type(drivenRate) == "number"
			and want > 0
			and math.abs(drivenRate - want) <= EPSILON
			and before >= 1
			and rose >= 0
			and math.abs(rose - wantRose) <= LEAD_SLACK,
		why = if lever then nil else "Theme.Fx.Cos.Lead.Driven.Aura is off: no driven lead to read",
		settled = settled,
		rate = rate,
		drivenRate = drivenRate,
		want = want,
		enabled = enabled,
		first = before,
		emits = rose,
		wantEmits = if wantRose >= 0 then thousandths(wantRose) else wantRose,
		seconds = thousandths(seconds),
		slack = LEAD_SLACK,
	},
		control
end

local function c134Aura(): string
	local here = scene()
	local mine = parts.C134Aura or {}
	parts.C134Aura = mine
	local id = player:GetAttribute("Cos_Aura")
	if type(id) ~= "string" or id == "" then
		return encode({ ok = false, why = "wear an aura first (Cos_Aura is empty)" })
	end
	if here == "Hub" and mine.match then
		-- Back from the match: yours on again.
		local back = waitUntil(function()
			local _, enabled = ownAura()
			return enabled > 0
		end, AURA_BACK_SECONDS)
		mine.back = { ok = back }
	elseif here == "Hub" then
		-- The Feet frame on the floor under you. The control first: Slice 11's frame, OLD_FEET under the root.
		waitUntil(function()
			return floorUnder() ~= nil
		end, STAND_SECONDS)
		CosmeticFx._SetFeet(OLD_FEET)
		local old = feetNow(id)
		CosmeticFx._SetFeet(nil)
		local feet = feetNow(id)
		mine.feetControl = {
			failed = old.aura > FEET_SLACK and old.win > FEET_SLACK,
			aura = old.aura,
			win = old.win,
			above = OLD_FEET,
		}
		mine.feet = {
			ok = feet.floor ~= nil
				and feet.aura >= 0
				and feet.aura <= FEET_SLACK
				and feet.win >= 0
				and feet.win <= FEET_SLACK,
			stood = feet.floor ~= nil,
			floor = feet.floor,
			aura = feet.aura,
			win = feet.win,
			slack = FEET_SLACK,
		}
		local template = CosFx.Template(id)
		local wantEmitters = 0
		for _, inst in if template then template:GetDescendants() else {} do
			if inst:IsA("ParticleEmitter") then
				wantEmitters += 1
			end
		end
		CosmeticFx._ScanNow()
		local emitters, enabled, locked, rates = ownAura()
		CosmeticFx._SetLowEnd(true)
		CosmeticFx._ScanNow()
		local _, _, _, lowRates = ownAura()
		CosmeticFx._SetLowEnd(nil)
		local rigs: { [number]: Model } = {}
		for index, distance in AURA_RING do
			local rig = makeRig("FxAura" .. index, distance, index * 40, { Aura = id })
			if rig then
				rigs[index] = rig
			end
		end
		local settled = settle()
		local ownTier = tierOf(player.Character, "Aura")
		local on = if ownTier == "Full" then 1 else 0
		local wantOn = 1 -- yours
		local tiersOk, minsOk = ownTier == "Full", true
		local tiers: { [string]: string } = {}
		local minEmitters: { [string]: number } = {}
		for index, distance in AURA_RING do
			local rig = rigs[index]
			local tier = if rig then tierOf(rig, "Aura") else "none"
			tiers[tostring(distance)] = tier
			on += if tier == "Full" then 1 else 0
			wantOn += if AURA_WANT[index] == "Full" then 1 else 0
			tiersOk = tiersOk and tier == AURA_WANT[index]
			if rig and tier == "Min" then
				-- the ring alone: one enabled emitter, the AuraRing_ lead at its LowRate
				local fine, count = minOk(rig, "Aura", id)
				minEmitters[tostring(distance)] = count
				minsOk = minsOk and fine
			end
		end
		resetAll()
		mine.volumes, mine.follow, mine.points = volumeReadings()
		mine.lead, mine.leadControl = leadReadings()
		mine.hub = {
			ok = emitters == wantEmitters
				and enabled == wantEmitters
				and locked
				and rates
				and lowRates
				and settled
				and on == wantOn
				and tiersOk
				and minsOk,
			emitters = emitters,
			want = wantEmitters,
			locked = locked,
			rates = rates,
			lowRates = lowRates,
			settled = settled,
			on = on,
			wantOn = wantOn,
			own = ownTier,
			tiers = tiers,
			minEmitters = minEmitters,
		}
	elseif here == "Match" then
		-- The control: AuraInMatch keeps yours in the match.
		CosmeticFx._Break("AuraInMatch", true)
		CosmeticFx._ScanNow()
		local _, kept = ownAura()
		CosmeticFx._Break("AuraInMatch", false)
		CosmeticFx._ScanNow()
		mine.control = { failed = kept > 0, kept = kept }
		local clear = waitUntil(function()
			for _, other in Players:GetPlayers() do
				if enabledEmitters(other.Character, "Aura") > 0 then
					return false
				end
			end
			return true
		end, AURA_OFF_SECONDS)
		mine.match = { ok = clear }
	else
		return encode({ ok = false, why = "C134Aura runs in the hub or a match, not " .. here })
	end
	local inMatch = mine.control or { failed = false, why = "run C134Aura in a match too" }
	local feetControl = mine.feetControl
		or { failed = false, why = "run C134Aura in the hub first" }
	local points = mine.points or { failed = false, why = "run C134Aura in the hub first" }
	local leads = mine.leadControl or { failed = false, why = "run C134Aura in the hub first" }
	local control = {
		failed = inMatch.failed == true
			and feetControl.failed == true
			and points.failed == true
			and leads.failed == true,
		inMatch = inMatch,
		feet = feetControl,
		points = points,
		leads = leads,
	}
	local ok = mine.hub ~= nil
		and mine.hub.ok
		and mine.feet ~= nil
		and mine.feet.ok
		and mine.volumes ~= nil
		and mine.volumes.ok
		and mine.follow ~= nil
		and mine.follow.ok
		and mine.lead ~= nil
		and mine.lead.ok
		and mine.match ~= nil
		and mine.match.ok
		and mine.back ~= nil
		and mine.back.ok
		and control.failed
	return encode({
		ok = ok,
		control = control,
		real = {
			hub = mine.hub,
			feet = mine.feet,
			volumes = mine.volumes,
			follow = mine.follow,
			lead = mine.lead,
			match = mine.match,
			back = mine.back,
		},
	})
end

-- ─── C134Items ─────────────────────────────────────────────────────────────

-- Each emitter of the rig's item effect against its template: the tier's rate (x Item.LowEndRate on low-end), and
-- Enabled exactly when that rate is above 0. Every template emitter must be there: a tier with nothing attached (a
-- host part the worn piece lacks) is no effect, however its rates read.
-- Min: the lead alone at its Min rate (D1), never halved again on low-end. Every rate is read through rateOf, and each
-- emitter runs on its path (pathOk: the lead driven at Rate 0, R2-S11-QUALITYTHIN; the others on their Rate).
local function itemRates(rig: Model, plays: string, tier: string, lowEnd: boolean): boolean
	local template = CosFx.Template(plays)
	if not template then
		return false
	end
	local wantEmitters = 0
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") then
			wantEmitters += 1
		end
	end
	local ok = true
	local found = 0
	for _, holder in holdersOf(rig, "Item") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				found += 1
				local source = template:FindFirstChild(e.Name, true)
				local full = if source then source:GetAttribute("RateFull") else nil
				local quiet = if source then source:GetAttribute("RateQuiet") else nil
				local base = if tier == "Full" then full elseif tier == "Quiet" then quiet else 0
				local lead = source ~= nil
					and source:IsA("ParticleEmitter")
					and CosFx.IsLead(source)
				local rate = rateOf(e)
				if tier == "Min" then
					local want = if lead then minRateOf(source :: ParticleEmitter) else 0
					ok = ok
						and source ~= nil
						and math.abs(rate - want) <= EPSILON
						and e.Enabled == (want > 0)
				elseif type(base) ~= "number" then
					ok = false
				else
					local want = if lowEnd then base * COS_FX.Item.LowEndRate else base
					ok = ok and math.abs(rate - want) <= EPSILON and e.Enabled == (want > 0)
				end
				ok = ok and pathOk(e, lead, "Item")
			end
		end
	end
	return ok and found == wantEmitters
end

local function c134Items(): string
	local here = scene()
	local mine = parts.C134Items or {}
	parts.C134Items = mine
	local hat = player.Character and player.Character:FindFirstChild(Config.Meta.Character.HatName)
	if not hat or hat:GetAttribute(Theme.KitArt.Attributes.Key) ~= "Head_PrismHalo" then
		return encode({ ok = false, why = "wear Head_PrismHalo first (t134Begin)" })
	end
	if here ~= "Hub" and here ~= "Match" then
		return encode({ ok = false, why = "C134Items runs in the hub or a match, not " .. here })
	end
	local rigs: { [number]: Model } = {}
	for index, row in ITEM_RIGS do
		local dress: { [string]: string } = {}
		dress.Head = row.Head
		dress.Cape = row.Cape
		local rig = makeRig("FxItem" .. row.D, row.D, index * 40, dress)
		if rig then
			rigs[row.D] = rig
		end
	end
	local clearsBefore = CosmeticFx.Debug().clears
	-- The rates are the tiers' (no flash pass here, as C134Trail; C134 Caps proves the pass).
	CosmeticFx._Break("NoFlashGuard", true)
	local settled = settle()
	if here == "Hub" then
		-- The control: ItemFullEveryone makes the 40-stud rig Full.
		CosmeticFx._Break("ItemFullEveryone", true)
		settle()
		local controlTier = tierOf(rigs[CONTROL_RIG], "Item")
		CosmeticFx._Break("ItemFullEveryone", false)
		settled = settle() and settled
		mine.control = { failed = controlTier == "Full", tier = controlTier }
	end
	local tiers: { [string]: any } = {}
	local fails: { string } = {}
	if not settled then
		table.insert(fails, "the tiers did not settle")
	end
	local own = tierOf(player.Character, "Item")
	local wantOwn = "Full"
	if own ~= wantOwn then
		table.insert(fails, "yours is " .. own .. ", expected " .. wantOwn)
	end
	local lowRatesOk = true
	for _, row in ITEM_RIGS do
		local rig = rigs[row.D]
		local want = row.Tier
		local entry = entriesFor(rig, "Item")[1]
		local tier = if entry then entry.tier else "none"
		local playing = if entry then entry.id else nil
		tiers[tostring(row.D)] = { tier = tier, plays = playing }
		if tier ~= want or playing ~= row.Plays then
			table.insert(
				fails,
				string.format(
					"%d: %s %s, expected %s %s",
					row.D,
					tostring(playing),
					tier,
					row.Plays,
					want
				)
			)
		elseif rig and tier ~= "Off" and not itemRates(rig, row.Plays, tier, false) then
			table.insert(fails, string.format("%d: rates", row.D))
		end
	end
	local moves, wantMoves = orbitMost(), orbitWant()
	if moves ~= wantMoves then
		table.insert(fails, string.format("orbit moves %d, expected %d", moves, wantMoves))
	end
	-- Low-end: each tier at its low-end rates.
	CosmeticFx._SetLowEnd(true)
	settle()
	for _, row in ITEM_RIGS do
		local rig = rigs[row.D]
		local entry = entriesFor(rig, "Item")[1]
		if rig and entry and entry.tier ~= "Off" then
			lowRatesOk = lowRatesOk and itemRates(rig, row.Plays, entry.tier, true)
		end
	end
	CosmeticFx._SetLowEnd(nil)
	CosmeticFx._ScanNow()
	CosmeticFx._Break("NoFlashGuard", false)
	local clears = CosmeticFx.Debug().clears - clearsBefore
	if not lowRatesOk then
		table.insert(fails, "low-end rates")
	end
	if clears ~= 0 then
		table.insert(fails, "a tier change cleared particles")
	end
	resetAll()
	mine[if here == "Hub" then "hub" else "match"] = {
		ok = #fails == 0,
		fails = fails,
		own = own,
		tiers = tiers,
		orbitMoves = moves,
		wantMoves = wantMoves,
		clears = clears,
	}
	local control = mine.control or { failed = false, why = "run C134Items in the hub" }
	local ok = mine.hub ~= nil
		and mine.hub.ok
		and mine.match ~= nil
		and mine.match.ok
		and control.failed
	return encode({ ok = ok, control = control, real = { hub = mine.hub, match = mine.match } })
end

-- ─── C134Kill (and the client's WinFx rules) ───────────────────────────────

local function spotNear(): Vector3
	return (myRoot() :: BasePart).Position + Vector3.new(4, 0, 0)
end

-- A rig's item effect emitters that flash (their template source carries Flash), and how many of them are on.
local function flashEmitters(rig: Instance, id: string): (number, number)
	local template = CosFx.Template(id)
	local count, on = 0, 0
	for _, holder in prefixed(rig, PREFIX .. "Item") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				local source = if template then template:FindFirstChild(e.Name, true) else nil
				local flash = if source then source:GetAttribute("Flash") else nil
				if type(flash) == "number" and flash > 0 then
					count += 1
					on += if e.Enabled and e.Rate > 0 then 1 else 0
				end
			end
		end
	end
	return count, on
end

-- C134 Kill's flash duck (D6): a flashing KillFx counts against the screen's flash budget before its first Emit, so the
-- Crown that fit before it is muted in the same frame and comes back when it ends. Control first: NoFlashGuard keeps
-- the Crown's rate through the Thunderclap.
local function flashDuck(): ({ [string]: any }, { [string]: any })
	local thunder = makeRig("FxDuckThunder", DUCK_THUNDER, 60, { Cape = "Cape_Thunder" })
	local crown = makeRig("FxDuckCrown", DUCK_CROWN, 200, { Head = "Head_Crown" })
	local index = CosFx.IndexOf("KillFx", DUCK_KILL)
	local template = CosFx.Template(DUCK_KILL)
	if not thunder or not crown or not index or not template then
		return { ok = false, why = "no duck rigs, or no " .. DUCK_KILL }, { failed = false }
	end
	local crownRig, thunderRig = crown :: Model, thunder :: Model
	local function now(): { [string]: any }
		local d = CosmeticFx.Debug()
		local rows = townRows(d)
		local crownRows, thunderRows = rows[crownRig.Name], rows[thunderRig.Name]
		local row = if crownRows then crownRows.Item else nil
		local thunderRow = if thunderRows then thunderRows.Item else nil
		local count, on = flashEmitters(crownRig, "Head_Crown")
		return {
			budget = d.flashes.budget,
			tier = if row then row.tier else "none",
			muted = if row then row.muted == true else nil,
			flashEmitters = count,
			flashOn = on,
			thunderTier = if thunderRow then thunderRow.tier else "none",
			thunderMuted = if thunderRow then thunderRow.muted == true else nil,
		}
	end
	-- The control: no guard, so the Thunderclap mutes nothing.
	CosmeticFx._Break("NoFlashGuard", true)
	settle()
	CosmeticFx._Receive("KillFx", index, spotNear())
	local unguarded = now()
	CosmeticFx._Break("NoFlashGuard", false)
	CosmeticFx._ResetPlays()
	local control = {
		failed = unguarded.flashEmitters > 0 and unguarded.flashOn == unguarded.flashEmitters,
		during = unguarded,
	}
	-- The duck: read before, then in the same frame as the receive, then until the Crown is back.
	local settled = settle()
	local before = now()
	local receivedAt = os.clock()
	CosmeticFx._Receive("KillFx", index, spotNear())
	local during = now()
	local limit = CosFx.Budget(template).Seconds + COS_FX.ClearPad + DUCK_SLACK
	local back = waitUntil(function()
		local reading = now()
		return reading.muted == false
			and reading.flashOn == reading.flashEmitters
			and reading.budget == before.budget
	end, limit)
	local seconds = math.floor((os.clock() - receivedAt) * 1000 + 0.5) / 1000
	local ok = settled
		and before.tier == "Quiet"
		and before.muted == false
		and before.flashEmitters > 0
		and before.flashOn == before.flashEmitters
		and before.thunderTier == "Full"
		and before.thunderMuted == true
		and during.budget == before.budget - 1
		and during.muted == true
		and during.flashOn == 0
		and back
		and seconds <= limit
	return {
		ok = ok,
		settled = settled,
		before = before,
		during = during,
		back = { ok = back, seconds = seconds, limit = limit },
	},
		control
end

local function c134Kill(): string
	if scene() ~= "Match" then
		return encode({ ok = false, why = "C134Kill runs in a match (t134Match, then t134Kill)" })
	end
	local own = player:GetAttribute("Cos_KillFx")
	local index = CosFx.IndexOf("KillFx", if type(own) == "string" then own else nil) or 1
	CosmeticFx._ResetPlays()
	-- Control first: with NoKillCap, four in a row all play.
	CosmeticFx._Break("NoKillCap", true)
	local playedBefore = CosmeticFx.Debug().played.KillFx
	for _ = 1, 4 do
		CosmeticFx._Receive("KillFx", index, spotNear())
		task.wait(KILL_GAP)
	end
	local controlPlayed = CosmeticFx.Debug().played.KillFx - playedBefore
	CosmeticFx._Break("NoKillCap", false)
	CosmeticFx._ResetPlays()
	local control = { failed = controlPlayed == 4, played = controlPlayed }
	-- 8 fixture Void trails and 2 Mythic wearers round you, for the fight's live particles.
	for n = 1, MATCH_TRAILS do
		makeRig("FxMatchTrail" .. n, 4 + n * 3, n * 45, { DropTrail = "Trail_Void" })
	end
	for n, id in MATCH_MYTHICS do
		local dress: { [string]: string } = {}
		dress[if string.sub(id, 1, 5) == "Head_" then "Head" else "Cape"] = id
		makeRig("FxMatchMythic" .. n, 6 + n * 2, n * 120, dress)
	end
	settle()
	-- Four within 0.1 s at one spot: two play, two are dropped.
	local before = CosmeticFx.Debug()
	local spot = spotNear()
	for _ = 1, 4 do
		CosmeticFx._Receive("KillFx", index, spot)
		task.wait(KILL_GAP)
	end
	local after = CosmeticFx.Debug()
	local played = after.played.KillFx - before.played.KillFx
	local capped = (after.dropped.Cap or 0) - (before.dropped.Cap or 0)
	local sets = killSets()
	local template = CosFx.Template(CosFx.IdAt("KillFx", index))
	-- Step 2 issue #2: every copy sits straight under Terrain, at the spot plus its template attachment's offset.
	local placed, worst = 0, 0
	for _, source in if template then template:GetChildren() else {} do
		if source:IsA("Attachment") then
			for _, child in workspace.Terrain:GetChildren() do
				local suffix = "_" .. source.Name
				if
					child:IsA("Attachment")
					and string.sub(child.Name, 1, #PREFIX + 5) == PREFIX .. "Kill_"
					and string.sub(child.Name, -#suffix) == suffix
				then
					placed += 1
					worst =
						math.max(worst, (child.WorldPosition - (spot + source.Position)).Magnitude)
				end
			end
		end
	end
	local positions = { placed = placed, worst = worst, ok = placed > 0 and worst <= EPSILON }
	local fight = sampleLive(SETTLE)
	local seconds = if template then CosFx.Budget(template).Seconds else 0
	local gone = waitUntil(function()
		return killSets() == 0
	end, seconds + COS_FX.ClearPad + SETTLE)
	-- Low-end: a burst emits its LowCount.
	CosmeticFx._SetLowEnd(true)
	CosmeticFx._Receive("KillFx", index, spotNear())
	local low = shotsOf("KillFx")[1]
	local wantLow = if template then CosFx.Budget(template).Low else -1
	task.wait(seconds)
	local lowEmitted = if low then low.emitted else -1
	for _, e in CosmeticFx.Debug().entries do
		if e.token == (low and low.token) then
			lowEmitted = e.emitted
		end
	end
	CosmeticFx._SetLowEnd(nil)
	CosmeticFx._ResetPlays()
	-- Malformed payloads, dropped silently.
	local malformedBefore = dropped().Malformed or 0
	local playedMalformed = CosmeticFx.Debug().played.KillFx
	for _, payload in
		{
			{ 0, spotNear() },
			{ #CosFx.Order("KillFx") + 1, spotNear() },
			{ 1.5, spotNear() },
			{ 1, Vector3.new(0 / 0, 0, 0) },
			{ "KillFx_Poof", spotNear() },
		} :: { { any } }
	do
		CosmeticFx._Receive("KillFx", payload[1], payload[2])
	end
	local malformed = (dropped().Malformed or 0) - malformedBefore
	local malformedPlayed = CosmeticFx.Debug().played.KillFx - playedMalformed
	-- The WinFx rules: control NoWinPause first (your stream keeps playing), then the real pause.
	local winId = player:GetAttribute("Cos_WinFx")
	local winIndex = CosFx.IndexOf("WinFx", if type(winId) == "string" then winId else nil) or 1
	CosmeticFx._Break("NoWinPause", true)
	CosmeticFx._Receive("WinFx", winIndex, player.Character)
	CosmeticFx._ScanNow()
	local unpausedTier = tierOf(player.Character, "Stream")
	CosmeticFx._Break("NoWinPause", false)
	CosmeticFx._ResetPlays()
	CosmeticFx._ScanNow()
	local winControl = {
		failed = unpausedTier ~= "Off" and unpausedTier ~= "none",
		tier = unpausedTier,
	}
	local winBefore = CosmeticFx.Debug()
	CosmeticFx._Receive("WinFx", winIndex, player.Character)
	CosmeticFx._ScanNow()
	local paused = CosmeticFx.Debug()
	local winOn = #prefixed(myRoot(), PREFIX .. "Win_") > 0
	-- The streams off; the items keep their win-ledger tiers (yours Full, none in range Off: Item.PauseAtWin false).
	local streamsOff, itemsKept = true, true
	for _, e in paused.entries do
		if not e.room and e.token == nil then
			if e.kind == "Stream" and e.tier ~= "Off" then
				streamsOff = false
			elseif e.kind == "Item" then
				local inRange = (e.distance or math.huge) <= COS_FX.Range
				local kept = if e.own then e.tier == "Full" else not inRange or e.tier ~= "Off"
				itemsKept = itemsKept and kept
			end
		end
	end
	local streamsCleared = paused.clears > winBefore.clears or #entriesFor(nil, "Stream") == 0
	CosmeticFx._Receive("KillFx", index, spotNear())
	CosmeticFx._Receive("WinFx", winIndex, player.Character)
	local afterWin = CosmeticFx.Debug()
	local killAfterWin = (afterWin.dropped.Win or 0) - (winBefore.dropped.Win or 0)
	local secondWin = (afterWin.dropped.Cap or 0) - (winBefore.dropped.Cap or 0)
	local win = sampleLive(SETTLE)
	local winTemplate = CosFx.Template(CosFx.IdAt("WinFx", winIndex))
	local pause = (if winTemplate then CosFx.Budget(winTemplate).Seconds else 0)
		+ COS_FX.WinFx.PauseExtra
	local resumed = waitUntil(function()
		CosmeticFx._ScanNow()
		local tier = tierOf(player.Character, "Stream")
		return tier ~= "Off" and tier ~= "none"
	end, pause + SETTLE)
	local winPart = {
		on = winOn,
		streamsOff = streamsOff,
		itemsKept = itemsKept,
		streamsCleared = streamsCleared,
		killDropped = killAfterWin,
		secondDropped = secondWin,
		resumed = resumed,
		live = win,
	}
	resetAll()
	local duck, duckControl = flashDuck()
	resetAll()
	-- C134Win counts the server's WinFx_Play from here (this reading's own receives are behind it).
	baseline =
		{ received = CosmeticFx.Debug().received.WinFx, played = CosmeticFx.Debug().played.WinFx }
	local killOk = played == 2
		and capped == 2
		and sets == 2
		and positions.ok
		and gone
		and lowEmitted == wantLow
	local malformedOk = malformed == 5 and malformedPlayed == 0
	local winOk = winOn
		and streamsOff
		and itemsKept
		and streamsCleared
		and killAfterWin == 1
		and secondWin == 1
		and resumed
	return encode({
		ok = control.failed
			and winControl.failed
			and duckControl.failed
			and killOk
			and malformedOk
			and winOk
			and duck.ok
			and fight.within
			and win.within,
		control = {
			failed = control.failed and winControl.failed and duckControl.failed,
			kill = control,
			win = winControl,
			duck = duckControl,
		},
		real = {
			kill = {
				played = played,
				capped = capped,
				sets = sets,
				positions = positions,
				gone = gone,
				lowEmitted = lowEmitted,
				wantLow = wantLow,
			},
			malformed = { dropped = malformed, played = malformedPlayed },
			win = winPart,
			duck = duck,
			live = { fight = fight, win = win },
		},
	})
end

-- ─── C134RoomFlash (G5) ────────────────────────────────────────────────────

-- The room's flash pass now, from Debug's room rows: the unmuted flashes, the budget and the slot tried on last, and
-- each kind's tier, flashes and muted flag.
local function roomFlashNow(): { [string]: any }
	local d = CosmeticFx.Debug()
	local out: { [string]: any } = {
		used = 0,
		budget = d.roomFlashes.budget,
		recent = d.roomFlashes.recent,
	}
	for _, e in d.entries do
		if e.room == true and e.token == nil then
			local flashes = e.flashes or 0
			out[e.kind] = { tier = e.tier, flashes = flashes, muted = e.muted == true }
			if flashes > 0 and e.muted ~= true then
				out.used += flashes
			end
		end
	end
	return out
end

-- One try-on order on the scratch clone: a new room session dressed `first`, then `last` (the slot tried on last is
-- `recentKind`'s); read with no preview, in the frame a ROOM_KILL preview starts, and once it has ended.
local function roomOrder(
	clone: Model,
	first: { [string]: string },
	last: { [string]: string },
	recentKind: string,
	otherKind: string
): { [string]: any }
	CosmeticFx.ClearPreview() -- a new room session
	CosmeticFx.SyncPreview(clone, first)
	if last.Cape and not first.Cape then
		Wear.Attach(clone, "Cape", last.Cape)
	end
	CosmeticFx.SyncPreview(clone, last)
	local quiet = roomFlashNow()
	local template = CosFx.Template(ROOM_KILL)
	local fx = if template then template:GetAttribute("FxFlashes") else nil
	local previewFlashes = if type(fx) == "number" and fx > 0
		then math.ceil(fx - FLASH_CEIL_SLACK)
		else 0
	CosmeticFx.PlayPreview("KillFx", ROOM_KILL, (rootOf(clone) :: BasePart).CFrame)
	local during = roomFlashNow()
	local limit = (if template then CosFx.Budget(template).Seconds else 0)
		+ COS_FX.ClearPad
		+ DUCK_SLACK
	local back = waitUntil(function()
		local r = roomFlashNow()
		local row = r[recentKind]
		return row ~= nil and row.muted == false and r.budget == MAX_FLASHES
	end, limit)
	local after = roomFlashNow()
	local recentRow, otherRow = quiet[recentKind], quiet[otherKind]
	local ok = quiet.budget == MAX_FLASHES
		and recentRow ~= nil
		and recentRow.flashes > 0
		and recentRow.muted == false
		and otherRow ~= nil
		and otherRow.flashes > 0
		and otherRow.muted == true
		and quiet.used <= quiet.budget
		and previewFlashes > 0
		and during.budget == MAX_FLASHES - previewFlashes
		and during.used <= during.budget
		and back
	return {
		ok = ok,
		quiet = quiet,
		during = during,
		after = after,
		back = { ok = back, limit = limit },
		previewFlashes = previewFlashes,
	}
end

local function c134RoomFlash(): string
	if scene() ~= "Hub" then
		return encode({
			ok = false,
			why = "C134RoomFlash runs in the hub (a scratch clone, as C134Caps' previews)",
		})
	end
	local rig = makeRig("FxRoomFlash", 8, 0, { DropTrail = ROOM_TRAIL })
	if not rig then
		return encode({ ok = false, why = "no character" })
	end
	local clone = rig :: Model
	CosmeticFx._ClearFixtures() -- the room's entries only, not a town wearer
	CosmeticFx._SetLowEnd(false) -- the normal path's flashes (Storm 3, Static Crackle 3)
	local capeLast = roomOrder(
		clone,
		{ DropTrail = ROOM_TRAIL },
		{ DropTrail = ROOM_TRAIL, Cape = ROOM_CAPE },
		"Item",
		"Stream"
	)
	local trailLast = roomOrder(
		clone,
		{ DropTrail = ROOM_OTHER_TRAIL, Cape = ROOM_CAPE },
		{ DropTrail = ROOM_TRAIL, Cape = ROOM_CAPE },
		"Stream",
		"Item"
	)
	-- The control: no guard, so both slots flash.
	CosmeticFx._Break("NoFlashGuard", true)
	CosmeticFx.SyncPreview(clone, { DropTrail = ROOM_TRAIL, Cape = ROOM_CAPE })
	local unguarded = roomFlashNow()
	CosmeticFx._Break("NoFlashGuard", false)
	CosmeticFx.ClearPreview()
	resetAll()
	local control = { failed = unguarded.used > MAX_FLASHES, used = unguarded.used }
	return encode({
		ok = control.failed and capeLast.ok and trailLast.ok,
		control = control,
		real = { capeLast = capeLast, trailLast = trailLast },
	})
end

-- ─── C134Win ───────────────────────────────────────────────────────────────

local function c134Win(): string
	local d = CosmeticFx.Debug()
	local before = baseline or { received = 0, played = 0 }
	local last = d.lastWin
	local winId = player:GetAttribute("Cos_WinFx")
	local wantIndex = CosFx.IndexOf("WinFx", if type(winId) == "string" then winId else nil)
	local real = {
		received = d.received.WinFx - before.received,
		played = d.played.WinFx - before.played,
		last = last,
		wantIndex = wantIndex,
		onYou = #prefixed(myRoot(), PREFIX .. "Win_") > 0,
	}
	-- The server's own control (WinFxToAll) is FxHarness's; the client counts what arrived.
	local ok = real.received >= 1
		and real.played >= 1
		and last ~= nil
		and last.own == true
		and last.index == wantIndex
	return encode({
		ok = ok,
		control = { failed = true, why = "the server's WinFxToAll (FxHarness)" },
		real = real,
	})
end

-- ─── C134Off ───────────────────────────────────────────────────────────────

local function townEntries(): number
	local n = 0
	for _, e in CosmeticFx.Debug().entries do
		if not e.room and e.token == nil then
			n += 1
		end
	end
	return n
end

local function c134Off(): string
	if scene() ~= "Hub" then
		return encode({ ok = false, why = "C134Off runs in the hub" })
	end
	-- The rig wears HUB_WORST's aura for the control (a volume, whatever you wear), and is no fixture after it.
	local probeRig = makeRig("FxOff", 8, 200, { Aura = HUB_WORST.Aura })
	if not probeRig then
		return encode({ ok = false, why = "no character" })
	end
	-- The control: with the override nil the effects are on, so "off" would fail: town entries, and volume parts.
	settle()
	local controlEntries = townEntries()
	local controlVolumes = CosmeticFx.Debug().volumes.town
	CosmeticFx._ClearFixtures()
	CosmeticFx._ScanNow()
	local controlTemplate = CosFx.Template("Trail_Void") ~= nil
	local control = {
		failed = controlEntries > 0 and controlTemplate and controlVolumes > 0,
		entries = controlEntries,
		volumes = controlVolumes,
	}
	-- An earlier reading's one-shot (a match's WinFx) goes first, so what is read below is the switch's own clear-up.
	CosmeticFx._ResetPlays()
	KitAssets._SetEnabled(false)
	-- Within AURA_OFF_SECONDS: no town entry, and (R2-S11-MOTEPOINT) no volume anywhere and the Folder empty.
	local volumes: { [string]: any } = {}
	local function volumesGone(): boolean
		local v = CosmeticFx.Debug().volumes
		volumes = { town = v.town, room = v.room, shots = v.shots, folder = v.folder }
		return v.town == 0 and v.room == 0 and v.shots == 0 and v.folder == 0
	end
	waitUntil(function()
		CosmeticFx._ScanNow()
		local entriesGone = townEntries() == 0
		return volumesGone() and entriesGone
	end, AURA_OFF_SECONDS)
	local cleared = townEntries() == 0
	local volumesOff = volumesGone()
	-- Counted once the town's own effects are gone, so their removal cannot hide an instance made below.
	local before = #prefixed(workspace, PREFIX)
	-- Nothing new while off: a kill effect, a room preview and a fixture wearer all make no instance.
	CosmeticFx._Receive("KillFx", 1, (myRoot() :: BasePart).Position)
	CosmeticFx.SyncPreview(probeRig, HUB_WORST)
	CosmeticFx._AddFixture(probeRig, HUB_WORST)
	CosmeticFx._ScanNow()
	CosmeticFx._ClearFixtures()
	local made = math.max(0, #prefixed(workspace, PREFIX) - before)
	Wear.RemoveTrail(probeRig)
	Wear.AttachTrail(probeRig, "Trail_Void")
	local probeRoot = rootOf(probeRig)
	local ribbon = if probeRoot then probeRoot:FindFirstChild(TRAIL_NAME) else nil
	local flat = ribbon ~= nil and ribbon:IsA("Trail") and ribbon.Texture == ""
	local noTemplate = CosFx.Template("Trail_Void") == nil and CosFx.Template("KillFx_Star") == nil
	KitAssets._SetEnabled(nil)
	resetAll()
	return encode({
		ok = control.failed and cleared and volumesOff and made == 0 and flat and noTemplate,
		control = control,
		real = {
			cleared = cleared,
			volumes = { ok = volumesOff, counts = volumes },
			leftAfterOff = before,
			newInstances = made,
			flat = flat,
			noTemplate = noTemplate,
		},
	})
end

-- ─── C134Frames and C134CrowdHold (readings, not marks) ────────────────────

-- The 24 crowd's dress: each rig in turn wears the next aura, trail and item effect (every one among them).
local function crowdDress(index: number): { [string]: string }
	local auras, trails = CosFx.Order("Aura"), CosFx.Order("DropTrail")
	local items: { string } = {}
	for wearId in (COS :: any).ItemFx or {} do
		table.insert(items, wearId)
	end
	table.sort(items)
	local dress: { [string]: string } = {}
	if #auras > 0 then
		dress.Aura = auras[(index - 1) % #auras + 1]
	end
	if #trails > 0 then
		dress.DropTrail = trails[(index - 1) % #trails + 1]
	end
	if #items > 0 then
		local item = items[(index - 1) % #items + 1]
		dress[if string.sub(item, 1, 5) == "Head_" then "Head" else "Cape"] = item
	end
	return dress
end

-- The 24 crowd: CONTROL_CROWD - 1 rigs on the rings (or the dense rings), then one at OUT_RIG.
local function crowdHold(dense: boolean): { Model }
	local rigs: { Model } = {}
	for index = 1, CONTROL_CROWD - 1 do
		local rig =
			makeRig("FxCrowd" .. index, ringSpot(index, dense), index * GOLDEN, crowdDress(index))
		if rig then
			table.insert(rigs, rig)
		end
	end
	makeRig("FxCrowdFar", OUT_RIG, 0, crowdDress(CONTROL_CROWD))
	return rigs
end

-- RenderStepped's dt over FRAME_SECONDS (mean and p95, ms) with Stats' render readings, each under pcall.
local function frameReading(): { [string]: any }
	local dts: { number } = {}
	local connection = RunService.RenderStepped:Connect(function(dt: number)
		table.insert(dts, dt)
	end)
	task.wait(FRAME_SECONDS)
	connection:Disconnect()
	table.sort(dts)
	local sum = 0
	for _, dt in dts do
		sum += dt
	end
	local out: { [string]: any } = {
		frames = #dts,
		meanMs = if #dts > 0 then math.floor(sum / #dts * 1e5 + 0.5) / 100 else nil,
		p95Ms = if #dts > 0
			then math.floor(dts[math.max(1, math.ceil(#dts * P95))] * 1e5 + 0.5) / 100
			else nil,
	}
	for _, name in FRAME_STATS do
		local read, value = pcall(function(): any
			return (Stats :: any)[name]
		end)
		out[name] = if read then value else nil
	end
	local d = CosmeticFx.Debug()
	out.live = d.live
	out.emittersOn = d.emittersOn
	out.largeCards = d.largeCards
	return out
end

local function c134Frames(): string
	if scene() ~= "Hub" then
		return encode({ ok = false, why = "C134Frames runs in the hub" })
	end
	local rendered = false
	local probe = RunService.RenderStepped:Connect(function()
		rendered = true
	end)
	waitUntil(function()
		return rendered
	end, FRAME_WAIT)
	probe:Disconnect()
	if not rendered then
		return encode({
			ok = false,
			why = "RenderStepped is 0: the display sleeps (skip C134Frames)",
		})
	end
	local readings: { [string]: any } = {}
	local rigs = crowdHold(false)
	-- the switch off: the same rigs, no effects
	KitAssets._SetEnabled(false)
	CosmeticFx._ScanNow()
	task.wait(SETTLE)
	readings.off = frameReading()
	KitAssets._SetEnabled(nil)
	-- 8 spread: the first 7 rigs and the far one
	CosmeticFx._ClearFixtures()
	for index = 1, math.min(#rigs, CROWDS[1] - 1) do
		CosmeticFx._AddFixture(rigs[index], crowdDress(index))
	end
	settle()
	readings.spread8 = frameReading()
	-- 24 spread
	for index = CROWDS[1], #rigs do
		CosmeticFx._AddFixture(rigs[index], crowdDress(index))
	end
	settle()
	readings.spread24 = frameReading()
	-- 24 dense: the same rigs within 15 studs
	clearRigs()
	crowdHold(true)
	settle()
	readings.dense24 = frameReading()
	resetAll()
	return encode({
		ok = true,
		control = { failed = true, why = "a reading, not a mark" },
		real = readings,
	})
end

local function c134CrowdHold(): string
	if scene() ~= "Hub" then
		return encode({ ok = false, why = "C134CrowdHold runs in the hub" })
	end
	clearRigs()
	local rigs = crowdHold(false)
	local r = watch(CROWD_SAMPLE, true)
	local d = CosmeticFx.Debug()
	return encode({
		ok = r.settled and r.within,
		control = { failed = true, why = "a reading, not a mark" },
		real = {
			rigs = #rigs + 1,
			live = r.most,
			cap = r.cap,
			spent = r.spent,
			settled = r.settled,
			tiers = d.tiers,
			ledger = d.ledger,
			flashes = d.flashes,
			emittersOn = d.emittersOn,
			largeCards = d.largeCards,
			inRange = d.inRange,
			left = "the rigs stay for captures: run C134Reset after",
		},
	})
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

local READINGS: { [string]: () -> string } = {
	C134Caps = c134Caps,
	C134Trail = c134Trail,
	C134Aura = c134Aura,
	C134Items = c134Items,
	C134Kill = c134Kill,
	C134Win = c134Win,
	C134Off = c134Off,
	C134RoomFlash = c134RoomFlash,
	C134Frames = c134Frames,
	C134CrowdHold = c134CrowdHold,
	-- Forget the kept parts (a fresh C134 run), and C134CrowdHold's rigs.
	C134Reset = function(): string
		table.clear(parts)
		baseline = nil
		resetAll()
		return encode({ ok = true })
	end,
}

local function run(id: unknown): string
	local name = tostring(id)
	local reading = if type(id) == "string" then READINGS[id] else nil
	if not reading then
		return encode({ id = name, ok = false, why = "unknown reading " .. name })
	end
	local ok, result = pcall(reading)
	if not ok then
		pcall(resetAll) -- a reading that stopped part way leaves no override or rig behind
		return encode({ id = name, ok = false, why = tostring(result) })
	end
	local decoded, out = pcall(HttpService.JSONDecode, HttpService, result)
	if not decoded or type(out) ~= "table" then
		return encode({ id = name, ok = false, why = "the reading did not encode" })
	end
	out.id = name
	return encode(out)
end

function FxProbe.Init()
	assert(Config.IsStudio, "FxProbe runs in Studio only")
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return FxProbe
