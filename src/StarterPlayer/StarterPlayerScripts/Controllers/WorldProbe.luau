--!strict
--[[
	WorldProbe (client, Studio only)
	================================
	The client's half of C116-C118 (ServerStorage.VoxelTest.WorldHarness). A chunk the test tool runs on the Client has
	its own copy of every module, so it asks this one through Run:Invoke(id, a, b), which answers in JSON. Nothing here
	runs unless a check asks. HubWorldFx requires it only under Config.IsStudio.
	  "Light", label, preset, glows?  after any tween, every property HubLighting owns equals that preset's, and every
	                            Glow light is on or off as it should be; with glows ({ [parent name] = count }, read in
	                            Edit from the dressing's source: MapV2, or MapTown in the town) every kit Glow light is a
	                            Glow.Lights row's and HubLighting's: a "light" mark
	  "Sources", label, expect  what HubWorldFx found, read from the instances: each fire and each Vault point with its
	                            row's emitters, a fire tagged as its row says with one AmbFire source near it; fog,
	                            fireflies, banners and points registered; against counts read in Edit (expect.Point is
	                            MapTown's names matching Effects.Points.Anchors). Needs no frame: a "src" mark
	  "VaultFx", label, want    the Vault's points for "hub" (every one registered on, the cap kept), "lowEnd" or "off"
	                            (none on): an "fx" mark, C117's from inside the Vault
	  "FogPick", label, points  HubWorldFx._Choose from each point: the nearest fog anchors run, never merely the first
	                            found, the low-end path none. Needs no frame: a "src" mark
	  "Flips", count, gap       flips this client's Mode attribute count times, ending on nil, as fast mode changes do
	  "Fx", label, want         the effects for "hub", "off" or "lowEnd", read from the instances themselves: an "fx" mark
	  "Fire", label, wanted     every fire anchor tagged for AudioWorld, and at least wanted fire loops sounding from one
	  "Leaves", label, on       HubFx's falling leaves still on (or off)
	  "Wobble", label, seconds  the coals' light: how far and how often it moves
	  "Sun", { { clock, lat } } the sun's direction at each, with HubLighting paused, then everything put back
	  "LowEnd", on?             the low-end path in HubLighting, HubWorldFx and HubShowpieces, nil for the real answer
	  "Pause", on               the three paused: their control for the cost
	  "Cost", seconds           ms a frame: all of Heartbeat, the whole frame, and the three modules' own bodies
	  "Client", id, prefix, n   every mark with that prefix, at least n of them, as one piece of evidence; passed
	                            names the marks that have no fail
	C123, the Vault's chests (the server's half is WorldHarness's t123 commands and VaultMarks):
	  "Vault", command          Start / Stop the sampler (every frame: HubShowpieces.Debug(), the Chests prompt's
	                            shown, hidden and pressed, the player's PaidRandomAllowed, the Crates panel, the
	                            answer sound's plays); and the five "vault" marks, each with its control failing first:
	    Idle    standing out of the prompt's reach, 4 s: each lid from shut to its BreathDegrees at its period, the
	            Gem's crest turning, the pane and the light on the angle, the lid rising as the angle grows
	    Near    from the sampler: the prompt shown, both lids up to NearDegrees in time; PaidRandomAllowed false (the
	            server's t123Policy), the Gem back and the Wood still near; true, the Gem near again. Then, live, the
	            prompt switched off on this client: both back, and no Near while it is off. Slice 12: a Wood row that
	            is PolicyBlocked closes for that player too, so then the Wood goes back with the Gem within
	            VAULT_POLICY_OUT and both are near again when the policy comes back
	    Answer  from the sampler: this player's press, each lid's knock to PeakDegrees (the Gem DelaySeconds later), one
	            answer each, the puff, the sound once, the Crates panel shown; a second press inside the cooldown adds
	            nothing (the player's own second E, else two presses here); paused, a press answers nothing
	    Rest    a Mode and the cutscene: at rest within a frame and no writes; the low-end path: at rest, the lights
	            and the points off; reduced motion: the lid still at ReducedRestDegrees. Each restored
	    FX      every Vault point registered and on, the cap kept, a lid glint moving with its lid, the well's shaft and
	            light, none from the Forge door or the plaza; the low-end path the control
	  started also by the player attribute VAULT_PROBE_ATTRIBUTE ("<command>:<n>", from t123Begin, t123Rest, t123Fx and
	  t123End), which is how the server's commands reach this client with no remote
	C120, ModeStatues (the server's half is WorldHarness's wStandIns, wQueueWatch and wStatueServer):
	  "Statues", label, want, once  at the next Lobby_Snapshot, every ModeStatue_ Model under the map: one label and
	                            one prompt each where it should have them, on their points, "shown" or "hidden", the
	                            label's lines what a mode card makes of that snapshot, the prompt a station's; once
	                            lists warnings each given exactly one time: a "statues" mark
	  "StatuesPicker", label    the open mode picker's cards against the statues' labels, line for line
	  "StatueTrigger", label, ids  each id's prompt pressed in turn (InputHoldBegin then InputHoldEnd, a press's own
	                            path) and the snapshot's MyQueue that answers it
	  "StatueSet", name, value  this client's Mode attribute, or the cutscene attribute for "Cutscene"
	  "StatueLabels", id        the last "hub" mark's lines, as evidence the server holds against its own state
	C122, the town walk (the server's half is WorldHarness's t122Begin, t122End and TownVisits):
	  started and stopped by the player attribute TOWN_PROBE_ATTRIBUTE, which t122Begin sets and t122End clears, or by
	  "TownBegin" / "TownEnd": every TOWN_SAMPLE_SECONDS, for each of the town's rooms, whether InteriorFade put this
	  player inside it, every Upper part faded to TOWN_UPPER_FADED, the zoom held to TOWN_ZOOM_MAX inside, and the
	  Upper back to 0 within TOWN_BACK_SECONDS of leaving; and which station panels showed: a "town" mark
	In the town (Workspace.Map's TownLayout) C117 wants no fog and no fireflies by day, and C120 the town's label reach.
	It says what is on and where; it cannot say whether any of it looks right.
]]

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local HubLighting = require(script.Parent:WaitForChild("HubLighting"))
local HubWorldFx = require(script.Parent:WaitForChild("HubWorldFx"))
local AudioWorld = require(script.Parent:WaitForChild("AudioWorld"))
local MetaUI = require(script.Parent:WaitForChild("MetaUI"))
local ModeStatues = require(script.Parent:WaitForChild("ModeStatues"))
local InteriorFade = require(script.Parent:WaitForChild("InteriorFade"))
local HubShowpieces = require(script.Parent:WaitForChild("HubShowpieces"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

local player = Players.LocalPlayer
local WORLD = Config.Meta.Hub.World :: { [string]: any }
local LIGHT = WORLD.Lighting
local FX = WORLD.Effects
local GLOW = WORLD.Glow
local AUDIO = Config.Audio :: { [string]: any }
local FIRE_TAG = AUDIO.World.FireTag
local EMITTER_NAMES: { [string]: string } = {
	[FX.GroundFog.Emitter.Name] = "Fog",
	[FX.Fireflies.Emitter.Name] = "Flies",
}
-- Every emitter row by its emitter's name: each fire parent's rows, the fog's and the fireflies'.
local ROWS: { [string]: { [string]: any } } = {
	[FX.GroundFog.Emitter.Name] = FX.GroundFog.Emitter,
	[FX.Fireflies.Emitter.Name] = FX.Fireflies.Emitter,
}
for _, entry in FX.Fire.Parents :: { [string]: { Emitters: { string }, Tag: boolean } } do
	for _, key in entry.Emitters do
		local row = FX.Fire[key]
		EMITTER_NAMES[row.Name] = "Fire"
		ROWS[row.Name] = row
	end
end
-- The Vault's points, each pattern with its rows in the order HubWorldFx tries them.
local POINTS = FX.Points
local POINT_ROWS: { { Pattern: string, Rows: { { [string]: any } } } } = {}
for _, anchor in POINTS.Anchors :: { { Pattern: string, Emitters: { string } } } do
	local rows: { { [string]: any } } = {}
	for _, key in anchor.Emitters do
		local row = POINTS[key]
		EMITTER_NAMES[row.Name] = "Point"
		ROWS[row.Name] = row
		table.insert(rows, row)
	end
	table.insert(POINT_ROWS, { Pattern = anchor.Pattern, Rows = rows })
end
local FIRE_SHARE_STUDS = 2 -- every fire has exactly one AmbFire source this near: its own tag, or the forge's Coals
local TIE_SLACK = 1e-3 -- studs: two fog anchors this close in distance are a tie, either may run first
local FLIP_MODE = "BedWars" -- what a flip sets: any mode id reads as a match
local VALUE_SLACK = 1e-4
local SETTLE_SLACK = 1 -- seconds past a tween's length to wait for it to end
local RANGE_SLACK = 6 -- studs: the camera moves between two of HubWorldFx's evaluations
local LEAF_PREFIX = "HubFx_LeafFall"
local SIDE_SLACK = 1e-3 -- a moved banner and its base, compared
local STATUES = WORLD.Statues
local STATUE_PREFIX: string = STATUES.ModelPrefix
local SNAPSHOT_WAIT = 4 -- seconds: QueueService broadcasts at least once a second
local SNAPSHOT_SETTLE = 0.1 -- for every other listener of that snapshot to have run
local PRESS_HOLD = 0.05 -- seconds between a prompt's InputHoldBegin and InputHoldEnd
local PROMPT_SHOW_WAIT = 1 -- seconds for the engine to show a prompt the view has turned to
local STAND_OFF = 2.5 -- studs in front of a prompt's point, where a player stops to press it
local QUEUE_ANSWER_WAIT = 4 -- seconds for the snapshot that answers a press
-- The mode card's words (MetaUI renderers.ModePicker), copied here as the oracle a label is held against.
local CARD_FINDING = "^Finding players %d+:%d%d"
local CARD_IN_QUEUE = "%d in queue"
local CARD_EMPTY = "Bots fill in"
local CARD_COUNTDOWN = " · starting in %ds"
local CARD_PLAYERS = "%d-%d · %d playing"
-- Release 4 A2b: Config.Training.QueueCopy Next and Waiting end alike (MetaUI trainingQueueText, his queue's card).
local CARD_TRAINING = " %- practise while you wait$"
local STATION_PROMPT = "StationPrompt" -- the hub's saved station prompts, whose style a statue's copies
-- The town (architecture-town.md section 7), only while Workspace.Map's TownLayout is true.
local TOWN_ATTRIBUTE = "TownLayout" -- on Workspace.Map, HubDress its one writer
local TOWN_PROBE_ATTRIBUTE = "WorldProbeTown" -- a player attribute only WorldHarness's t122Begin and t122End write
local TOWN_SAMPLE_SECONDS = 0.1
local TOWN_UPPER_FADED = 0.95 -- every Upper part at least this faded, once, while inside
local TOWN_ZOOM_MAX = 12 -- the most zoom inside a room
local TOWN_ZOOM_SETTLE = 0.5 -- seconds inside before the zoom must hold
local TOWN_BACK_SECONDS = 1 -- out of a room, its Upper back to 0 within this
local TOWN_ROOMS =
	{ "CrateStage", "UpgradesStall", "ShopStall", "IndexLibrary", "ClassesHall", "LockerBooth" }
local TOWN_ROOM_BUILDING = "Building"
local TOWN_ROOM_UPPER = "Upper"
local TOWN_PANELS = {
	"CratesPanel",
	"UpgradesPanel",
	"ShopPanel",
	"ModePicker",
	"IndexPanel",
	"ClassesPanel",
	"LockerPanel",
}
local TOWN_PANELS_GUI = "HubPanels"
-- C123, the Vault (architecture-vault.md section 7), only in the town.
local SHOW = WORLD.Showpieces
local VAULT_PROBE_ATTRIBUTE = "WorldProbeVault" -- a player attribute only WorldHarness's t123 commands write
local VAULT_POLICY_ATTRIBUTE = "PaidRandomAllowed" -- PolicyGate's; t123Policy sets it for the test player
local VAULT_WOOD = "Chest_Vault_Wood"
local VAULT_GEM = "Chest_Vault_Gem"
local VAULT_CRATES: { [string]: any } = Config.Meta.Crates.Rows :: any -- each showpiece row's CrateId
local VAULT_PANEL = "CratesPanel"
local VAULT_KEEP_SECONDS = 30 -- the sampler forgets frames older than this
local VAULT_IDLE_SECONDS = 4
local VAULT_CONTROL_SECONDS = 1.5 -- a control's own window: long enough to see nothing happen
local VAULT_ANGLE_SLACK = 0.2 -- degrees: a lid this near shut, its breath's top or its rest counts as there
local VAULT_PERIOD_SHARE = 0.1 -- a breath's period and the crest's turn, against their rows
local VAULT_TRACK_SLACK = 0.02 -- the pane and the light, against the angle
local VAULT_RISE_STUDS = 0.01 -- the lid's middle at its highest breath over its middle shut
local VAULT_NEAR_SLACK = 0.3 -- degrees under NearDegrees that count as near
local VAULT_NEAR_IN = 0.55 -- seconds from the prompt shown to near
local VAULT_POLICY_OUT = 0.7 -- seconds from PaidRandomAllowed false to the Gem back
local VAULT_NEAR_OUT = 0.9 -- seconds from the prompt hidden to both back
local VAULT_SHOW_WAIT = 1.5 -- seconds for the engine to show the prompt again
local VAULT_PEAK_SLACK = 0.5 -- degrees about PeakDegrees
local VAULT_PEAK_WITHIN = 0.25 -- seconds from a knock's start to its peak
local VAULT_DELAY_SLACK = 0.02 -- seconds about the Gem's DelaySeconds
local VAULT_ANSWER_WINDOW = 1 -- seconds after a press its knock and its panel are read in
local VAULT_PUFF_MAX = 22 -- particles a press may puff, both chests
local VAULT_SECOND_PRESS = 0.3 -- seconds between this probe's two presses inside the cooldown
local VAULT_STILL_SECONDS = 2 -- Rest: no writes over this
local VAULT_REDUCED_SLACK = 0.01 -- degrees: reduced motion holds the lid this still
local VAULT_GLINT_ANGLE = 8 -- degrees: a lid glint read at 0 and at this
local VAULT_GLINT_MOVE = 0.1 -- studs it must move between them
local VAULT_POINTS = 16 -- the design's Vault points: 13 glints, 2 motes, 1 well dust
local VAULT_SHAFT = "WellShaft"
local VAULT_WELL_LIGHT = "Vault_Well_Light"
local VAULT_FAR: { Vector3 } = { Vector3.new(58, 207, 12), Vector3.new(0, 207, 40) } -- the Forge door, the plaza
local VAULT_ANSWER_SETTLE = 0.5 -- seconds after a press of this probe for its answer to land

local WorldProbe = {}

local marks: { [string]: { [string]: any } } = {}

local function same(have: any, want: any): boolean
	if typeof(want) == "number" and typeof(have) == "number" then
		return math.abs(have - want) <= VALUE_SLACK * math.max(1, math.abs(want))
	elseif typeof(want) == "Color3" and typeof(have) == "Color3" then
		return math.abs(have.R - want.R) + math.abs(have.G - want.G) + math.abs(have.B - want.B)
			<= VALUE_SLACK * 3
	end
	return have == want
end

local function waitTween()
	local deadline = os.clock() + LIGHT.TweenSeconds + SETTLE_SLACK
	while HubLighting.State().tweening and os.clock() < deadline do
		task.wait()
	end
end

local function lightMark(
	label: string,
	preset: string,
	glows: { [string]: number }?
): { [string]: any }
	task.wait() -- an attribute this chunk just changed reaches HubLighting at the next resumption point
	waitTween()
	local fails: { string } = {}
	local state = HubLighting.State()
	if state.state ~= preset then
		table.insert(fails, label .. ": state " .. tostring(state.state) .. ", wants " .. preset)
	end
	if state.tweening then
		table.insert(fails, label .. ": still tweening")
	end
	local expected = HubLighting.Expected(preset)
	local compared = 0
	if not expected then
		table.insert(fails, label .. ": no values for " .. preset)
	else
		for inst, rows in expected do
			for key, want in rows do
				compared += 1
				local ok, have = pcall(function()
					return (inst :: any)[key]
				end)
				if not ok or not same(have, want) then
					table.insert(
						fails,
						label .. ": " .. inst.Name .. "." .. key .. " is " .. tostring(have)
					)
				end
			end
		end
	end
	local hub = player:GetAttribute("Mode") == nil
	local on = 0
	for _, glow in HubLighting.Glows() do
		local want = hub and not state.paused and (not state.lowEnd or glow.Row.LowEnd)
		if glow.Light.Enabled ~= want then
			table.insert(
				fails,
				label
					.. ": "
					.. glow.Light:GetFullName()
					.. " Enabled "
					.. tostring(glow.Light.Enabled)
			)
		end
		if glow.Light.Enabled then
			on += 1
		end
		local wobbles = want and glow.Row.Wobble and not state.lowEnd
		if not wobbles and glow.Light.Brightness ~= glow.Base then
			table.insert(
				fails,
				label .. ": " .. glow.Light:GetFullName() .. " Brightness off its base"
			)
		end
	end
	-- Every kit Glow light a row of Glow.Lights, and HubLighting's, as many under each mesh as the kit placed.
	local tracked: { [string]: number } = {}
	for _, glow in HubLighting.Glows() do
		local parent = glow.Light.Parent
		local name = if parent then parent.Name else "?"
		tracked[name] = (tracked[name] or 0) + 1
	end
	for name, count in glows or {} do
		if not GLOW.Lights[name] then
			table.insert(
				fails,
				string.format(
					"%s: %d kit Glow lights under %s have no Glow.Lights row",
					label,
					count,
					name
				)
			)
		elseif (tracked[name] or 0) ~= count then
			table.insert(
				fails,
				string.format(
					"%s: %d Glow lights under %s are HubLighting's, the kit has %d",
					label,
					tracked[name] or 0,
					name,
					count
				)
			)
		end
	end
	if glows then
		for name, count in tracked do
			if not glows[name] then
				table.insert(
					fails,
					string.format(
						"%s: %d Glow lights under %s the kit does not have",
						label,
						count,
						name
					)
				)
			end
		end
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	return {
		fails = fails,
		compared = compared,
		glows = state.glows,
		glowsOn = on,
		byMesh = tracked,
		clock = Lighting.ClockTime,
		sky = if sky then sky.SkyboxBk else nil,
	}
end

local function flips(count: number, gap: number): { [string]: any }
	for index = 1, count do
		player:SetAttribute("Mode", if index % 2 == 1 then FLIP_MODE else nil)
		task.wait(gap)
	end
	player:SetAttribute("Mode", nil)
	return { flipped = count }
end

-- Every effect instance under the map, read from the instances, not from HubWorldFx's own table.
local function scan(): { [string]: any }
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local rows: { [string]: { count: number, on: number, rate: number } } = {}
	local expected = 0
	local fires = 0
	local mistagged = 0
	for _, d in if map then map:GetDescendants() else {} do
		if d:IsA("ParticleEmitter") and EMITTER_NAMES[d.Name] then
			local row = rows[d.Name] or { count = 0, on = 0, rate = 0 }
			rows[d.Name] = row
			row.count += 1
			if d.Enabled then
				row.on += 1
				row.rate = d.Rate
				expected += d.Rate * (d.Lifetime.Min + d.Lifetime.Max) / 2
			end
		elseif
			d:IsA("Attachment")
			and d.Name == FX.Fire.Attachment
			and d.Parent
			and FX.Fire.Parents[d.Parent.Name]
		then
			fires += 1
			if CollectionService:HasTag(d, FIRE_TAG) ~= FX.Fire.Parents[d.Parent.Name].Tag then
				mistagged += 1
			end
		end
	end
	return { rows = rows, expected = expected, fires = fires, mistagged = mistagged }
end

local function onCount(seen: { [string]: any }, kind: string): number
	local most = 0
	for name, row in seen.rows do
		if EMITTER_NAMES[name] == kind then
			most = math.max(most, row.on)
		end
	end
	return most
end

-- Whether HubDress has laid the town out.
local function townOn(): boolean
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	return map ~= nil and map:GetAttribute(TOWN_ATTRIBUTE) == true
end

-- The town by day: the fog's own hour has not come (GroundFog.FromClockTime).
local function townDay(): boolean
	local from = FX.GroundFog.FromClockTime
	return townOn() and from ~= nil and Lighting.ClockTime < from
end

local function fxMark(label: string, want: string): { [string]: any }
	local fails: { string } = {}
	task.wait(FX.EvalSeconds * 2)
	local seen = scan()
	local debug = HubWorldFx.Debug()
	local enabled = 0
	for _, row in seen.rows do
		enabled += row.on
	end
	local camera = workspace.CurrentCamera
	local from = if camera then camera.CFrame.Position else Vector3.zero
	local moving, inReach = 0, 0
	for _, banner in HubWorldFx.Banners() do
		if (banner.Base.Position - from).Magnitude <= FX.Banner.Range then
			inReach += 1
		end
		local moved = (banner.Cloth.CFrame.Position - banner.Base.Position).Magnitude > SIDE_SLACK
			or banner.Cloth.CFrame.LookVector:Dot(banner.Base.LookVector) < 1 - SIDE_SLACK
		if moved then
			moving += 1
			if want ~= "hub" then
				table.insert(
					fails,
					label .. ": " .. banner.Cloth:GetFullName() .. " is not at its base"
				)
			elseif (banner.Base.Position - from).Magnitude > FX.Banner.Range + RANGE_SLACK then
				table.insert(fails, label .. ": a banner moves out of range")
			end
		end
	end
	if moving > FX.Banner.Max then
		table.insert(fails, label .. ": " .. moving .. " banners move")
	end
	if seen.mistagged > 0 then
		table.insert(
			fails,
			label
				.. ": "
				.. seen.mistagged
				.. " fires not tagged "
				.. FIRE_TAG
				.. " as their row says"
		)
	end
	if seen.expected > FX.ParticleCap then
		table.insert(fails, label .. ": " .. seen.expected .. " expected particles, over the cap")
	end
	if want == "off" then
		if enabled > 0 or debug.active then
			table.insert(
				fails,
				label .. ": " .. enabled .. " emitters on, active " .. tostring(debug.active)
			)
		end
	else
		if not debug.active then
			table.insert(fails, label .. ": not active in the hub")
		end
		if seen.fires > 0 and onCount(seen, "Fire") == 0 then
			table.insert(fails, label .. ": no fire burns")
		end
		local fogs, flies = onCount(seen, "Fog"), onCount(seen, "Flies")
		local low = want == "lowEnd"
		local fogMax = if low then FX.GroundFog.LowEndEmitters else FX.GroundFog.MaxEmitters
		local fliesMax = if low then FX.Fireflies.LowEndEmitters else FX.Fireflies.MaxEmitters
		if fogs > fogMax or flies > fliesMax then
			table.insert(fails, label .. ": fog " .. fogs .. " flies " .. flies)
		end
		if townDay() and (fogs > 0 or flies > 0) then
			table.insert(
				fails,
				label .. ": the town's day shows fog " .. fogs .. " flies " .. flies
			)
		end
		for name, seenRow in seen.rows do
			local row = ROWS[name]
			local wantRate = if low then row.LowEndRate or 0 else row.Rate
			if seenRow.on > 0 and math.abs(seenRow.rate - wantRate) > VALUE_SLACK then
				table.insert(fails, label .. ": " .. name .. " rate " .. seenRow.rate)
			end
		end
		if low and moving > 0 then
			table.insert(fails, label .. ": banners sway on the low-end path")
		end
		if not low and inReach > 0 and moving == 0 then
			table.insert(fails, label .. ": no banner in reach sways")
		end
	end
	return {
		fails = fails,
		enabled = enabled,
		expected = seen.expected,
		moduleExpected = debug.expected,
		fires = seen.fires,
		rows = seen.rows,
		moving = moving,
		banners = #HubWorldFx.Banners(),
	}
end

local function fireMark(label: string, wanted: number): { [string]: any }
	local fails: { string } = {}
	local seen = scan()
	if seen.fires == 0 then
		table.insert(fails, label .. ": no fire anchors")
	end
	if seen.mistagged > 0 then
		table.insert(fails, label .. ": " .. seen.mistagged .. " mistagged")
	end
	-- A fire's loop sounds from its Fire Attachment, or from a FireSeed (the forge's Coals) where its row has no tag.
	local fireSources: { [string]: boolean } = { [FX.Fire.Attachment] = true }
	for _, seed in AUDIO.World.FireSeeds do
		fireSources[seed.Name] = true
	end
	local loops = 0
	for _, entry in AudioWorld.Debug().playing do
		if entry.row == "AmbFire" and fireSources[entry.source] and entry.playing then
			loops += 1
		end
	end
	if loops < wanted then
		table.insert(fails, label .. ": " .. loops .. " fire loops, wants " .. wanted)
	end
	return { fails = fails, loops = loops, fires = seen.fires }
end

local function positionOf(anchor: Instance): Vector3?
	if anchor:IsA("Attachment") then
		return anchor.WorldPosition
	elseif anchor:IsA("BasePart") then
		return anchor.Position
	end
	return nil
end

local function isAnchor(d: Instance, name: string): boolean
	return d.Name == name and (d:IsA("Attachment") or d:IsA("BasePart"))
end

-- A Vault point's rows: the first Points.Anchors pattern an Attachment's or a part's name matches, or nil.
local function pointRowsOf(d: Instance): { { [string]: any } }?
	if not (d:IsA("Attachment") or d:IsA("BasePart")) then
		return nil
	end
	for _, point in POINT_ROWS do
		if string.find(d.Name, point.Pattern) then
			return point.Rows
		end
	end
	return nil
end

-- Whether an emitter is as its row makes it.
local function asRow(emitter: Instance?, row: { [string]: any }): boolean
	return emitter ~= nil
		and emitter:IsA("ParticleEmitter")
		and same(emitter.Lifetime.Max, row.Lifetime[2])
		and same(emitter.Speed.Max, row.Speed[2])
		and same(emitter.SpreadAngle.X, row.Spread)
		and emitter.Texture == row.Texture
end

-- What HubWorldFx found, read from the instances and held against counts a chunk read in Edit: every fire with its
-- row's emitters as its row makes them, tagged only as its row says, with exactly one AmbFire source near it; every
-- fog and firefly anchor and banner registered. Nothing here waits on the camera.
local function sourcesMark(label: string, expect: { [string]: number }?): { [string]: any }
	local fails: { string } = {}
	local function fail(text: string)
		table.insert(fails, label .. ": " .. text)
	end
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local found: { [string]: number } = { Fire = 0, Fog = 0, Flies = 0, Banners = 0, Point = 0 }
	local byMesh: { [string]: number } = {}
	local fires: { Attachment } = {}
	local points: { Instance } = {}
	for _, d in if map then map:GetDescendants() else {} do
		local parent = d.Parent
		if
			d:IsA("Attachment")
			and d.Name == FX.Fire.Attachment
			and parent
			and FX.Fire.Parents[parent.Name]
		then
			found.Fire += 1
			byMesh[parent.Name] = (byMesh[parent.Name] or 0) + 1
			table.insert(fires, d)
		elseif isAnchor(d, FX.GroundFog.Anchor) then
			found.Fog += 1
		elseif isAnchor(d, FX.Fireflies.Anchor) then
			found.Flies += 1
		elseif
			d:IsA("BasePart")
			and string.find(d.Name, FX.Banner.Pattern)
			and d:FindFirstChild(FX.Banner.Hinge)
		then
			found.Banners += 1
		elseif
			not (d:IsA("BasePart") and string.find(d.Name, FX.Banner.Pattern)) and pointRowsOf(d)
		then
			found.Point += 1
			table.insert(points, d)
		end
	end
	for _, point in points do
		for _, row in pointRowsOf(point) or {} do
			if not asRow(point:FindFirstChild(row.Name), row) then
				fail(
					point:GetFullName()
						.. "."
						.. row.Name
						.. " is missing or not as its row makes it"
				)
			end
		end
	end
	local tagged: { Instance } = {}
	for _, inst in CollectionService:GetTagged(FIRE_TAG) do
		if inst:IsDescendantOf(workspace) then
			table.insert(tagged, inst)
		end
	end
	for _, fire in fires do
		local entry = FX.Fire.Parents[(fire.Parent :: Instance).Name]
		local path = fire:GetFullName()
		if CollectionService:HasTag(fire, FIRE_TAG) ~= entry.Tag then
			fail(path .. " is not tagged as its row says")
		end
		for _, key in entry.Emitters do
			local row = FX.Fire[key]
			local emitter = fire:FindFirstChild(row.Name)
			if not emitter or not emitter:IsA("ParticleEmitter") then
				fail(path .. " has no " .. row.Name)
			elseif
				not same(emitter.Lifetime.Max, row.Lifetime[2])
				or not same(emitter.Speed.Max, row.Speed[2])
				or not same(emitter.SpreadAngle.X, row.Spread)
				or emitter.Texture ~= row.Texture
			then
				fail(path .. "." .. row.Name .. " is not as its row makes it")
			end
		end
		local near = 0
		for _, other in tagged do
			local at = positionOf(other)
			if at and (at - fire.WorldPosition).Magnitude <= FIRE_SHARE_STUDS then
				near += 1
			end
		end
		if near ~= 1 then
			fail(
				string.format(
					"%s has %d %s sources within %d studs, wants 1",
					path,
					near,
					FIRE_TAG,
					FIRE_SHARE_STUDS
				)
			)
		end
	end
	local audio = AudioWorld.Debug()
	local ambFire = audio.rows.AmbFire or 0
	if ambFire ~= #tagged then
		fail(string.format("AudioWorld has %d AmbFire sources for %d tagged", ambFire, #tagged))
	end
	local debug = HubWorldFx.Debug()
	for kind, count in found do
		local registered = if kind == "Banners"
			then debug.banners
			else (debug.kinds[kind] or { sources = 0 }).sources
		if registered ~= count then
			fail(string.format("%s: HubWorldFx has %d, the map %d", kind, registered, count))
		end
		local want = if expect then expect[kind] else nil
		if want ~= nil and want ~= count then
			fail(string.format("%s: the map has %d, Edit read %d", kind, count, want))
		end
	end
	return { fails = fails, found = found, byMesh = byMesh, ambFire = ambFire, tagged = #tagged }
end

-- HubWorldFx._Choose from each point, against this probe's own reading of the fog anchors: with no particle cap the
-- nearest MaxEmitters within Range run, exactly; with the real cap a run is always the nearest few; on the low-end path
-- at most LowEndEmitters. At some point the nearest and the first found must differ, or the check could not tell.
local function fogPickMark(label: string, points: { { number } }): { [string]: any }
	local fails: { string } = {}
	local function fail(text: string)
		table.insert(fails, label .. ": " .. text)
	end
	local FOG = FX.GroundFog
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local anchors: { Instance } = {}
	for _, d in if map then map:GetDescendants() else {} do
		if isAnchor(d, FOG.Anchor) then
			table.insert(anchors, d)
		end
	end
	local function fogOf(chosen: { { [string]: any } }): { Instance }
		local out: { Instance } = {}
		for _, entry in chosen do
			if entry.Kind == "Fog" then
				table.insert(out, entry.Anchor)
			end
		end
		return out
	end
	if townDay() then
		-- The town's noon has no fog: from every point, none is chosen.
		for _, point in points do
			local from = Vector3.new(point[1], point[2], point[3])
			local chosen = #fogOf(HubWorldFx._Choose(from, false, math.huge))
			if chosen > 0 then
				fail(string.format("at %s the town's day runs %d fog", tostring(from), chosen))
			end
		end
		return { fails = fails, anchors = #anchors, points = {}, discriminating = 0, townDay = true }
	end
	local discriminating = 0
	local rows: { { [string]: any } } = {}
	for _, point in points do
		local from = Vector3.new(point[1], point[2], point[3])
		local inRange: { { Anchor: Instance, Distance: number, Index: number } } = {}
		for index, anchor in anchors do
			local at = positionOf(anchor)
			local distance = if at then (at - from).Magnitude else math.huge
			if distance <= FX.Range then
				table.insert(inRange, { Anchor = anchor, Distance = distance, Index = index })
			end
		end
		local count = math.min(FOG.MaxEmitters, #inRange)
		local firstFound: { [Instance]: boolean } = {}
		for index = 1, count do
			firstFound[inRange[index].Anchor] = true
		end
		table.sort(inRange, function(x, y)
			return x.Distance < y.Distance
		end)
		local differs = false
		for index = 1, count do
			differs = differs or not firstFound[inRange[index].Anchor]
		end
		if differs then
			discriminating += 1
		end
		-- The chosen are all in range and none is further than one left out: the nearest that many, in whatever order
		-- two anchors at one distance come (the plaza's pair at x -14 and 14 do, from anywhere on x 0).
		local function nearestFirst(chosen: { Instance }): boolean
			local picked: { [Instance]: boolean } = {}
			for _, anchor in chosen do
				picked[anchor] = true
			end
			local seen, farthestIn, nearestOut = 0, -math.huge, math.huge
			for _, entry in inRange do
				if picked[entry.Anchor] then
					seen += 1
					farthestIn = math.max(farthestIn, entry.Distance)
				else
					nearestOut = math.min(nearestOut, entry.Distance)
				end
			end
			return seen == #chosen and farthestIn <= nearestOut + TIE_SLACK
		end
		local free = fogOf(HubWorldFx._Choose(from, false, math.huge))
		if #free ~= count or not nearestFirst(free) then
			fail(
				string.format(
					"at %s no cap: %d run, not the nearest %d",
					tostring(from),
					#free,
					count
				)
			)
		end
		local capped = fogOf(HubWorldFx._Choose(from, false))
		if #capped > count or not nearestFirst(capped) then
			fail(
				string.format(
					"at %s capped: the %d that run are not the nearest",
					tostring(from),
					#capped
				)
			)
		end
		local low = fogOf(HubWorldFx._Choose(from, true))
		if #low > FOG.LowEndEmitters then
			fail(
				string.format(
					"at %s low-end: %d fog run, at most %d",
					tostring(from),
					#low,
					FOG.LowEndEmitters
				)
			)
		end
		table.insert(rows, {
			at = tostring(from),
			inRange = #inRange,
			noCap = #free,
			capped = #capped,
			lowEnd = #low,
			nearestDiffersFromFirstFound = differs,
		})
	end
	if discriminating == 0 then
		fail(
			"at no point do the nearest "
				.. FOG.MaxEmitters
				.. " differ from the first found: the check proves nothing"
		)
	end
	return { fails = fails, anchors = #anchors, points = rows, discriminating = discriminating }
end

local function leavesMark(label: string, on: boolean): { [string]: any }
	local fails: { string } = {}
	local found, enabled = 0, 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("Attachment") and string.sub(d.Name, 1, #LEAF_PREFIX) == LEAF_PREFIX then
			found += 1
			for _, e in d:GetDescendants() do
				if e:IsA("ParticleEmitter") and e.Enabled then
					enabled += 1
				end
			end
		end
	end
	if found == 0 then
		table.insert(fails, label .. ": no leaf emitter in the world")
	elseif on and enabled == 0 then
		table.insert(fails, label .. ": leaves off")
	elseif not on and enabled > 0 then
		table.insert(fails, label .. ": leaves on")
	end
	return { fails = fails, found = found, enabled = enabled }
end

local function wobbleMark(label: string, seconds: number): { [string]: any }
	local fails: { string } = {}
	local target: { Light: PointLight, Base: number }? = nil
	local camera = workspace.CurrentCamera
	local from = if camera then camera.CFrame.Position else Vector3.zero
	-- HubLighting flickers only lights within Wobble.Range of the camera: watch the nearest one
	local nearest = GLOW.Wobble.Range
	for _, glow in HubLighting.Glows() do
		local part = glow.Light.Parent
		if glow.Row.Wobble and glow.Light.Enabled and part and part:IsA("BasePart") then
			local away = (part.Position - from).Magnitude
			if away <= nearest then
				nearest = away
				target = { Light = glow.Light, Base = glow.Base }
			end
		end
	end
	if not target then
		return { fails = { label .. ": no wobbling light on" } }
	end
	local last: number? = nil
	local rising: boolean? = nil
	local peaks, changes, writes = 0, 0, 0
	local most = 0
	local stopAt = os.clock() + seconds
	while os.clock() < stopAt do
		RunService.Heartbeat:Wait()
		local value = target.Light.Brightness
		most = math.max(most, math.abs(value - target.Base) / target.Base)
		if last and value ~= last then
			writes += 1
			local up = value > last
			if rising ~= nil and rising and not up then
				peaks += 1
			end
			if rising ~= nil and rising ~= up then
				changes += 1
			end
			rising = up
		end
		last = value
	end
	local perSecond = peaks / seconds
	if perSecond >= 3 then
		table.insert(fails, label .. ": " .. perSecond .. " peaks a second")
	end
	if most > GLOW.Wobble.Share + VALUE_SLACK then
		table.insert(fails, label .. ": moved " .. most .. " of its base")
	end
	if writes == 0 then
		table.insert(fails, label .. ": never moved")
	end
	return {
		fails = fails,
		peaksPerSecond = perSecond,
		turnsPerSecond = changes / seconds,
		most = most,
		writes = writes,
	}
end

local function sun(points: { { number } }): { [string]: any }
	HubLighting._SetPaused(true)
	local out: { { [string]: number } } = {}
	local clock, latitude = Lighting.ClockTime, Lighting.GeographicLatitude
	for _, point in points do
		Lighting.ClockTime = point[1]
		Lighting.GeographicLatitude = point[2]
		local d = Lighting:GetSunDirection()
		table.insert(out, {
			clock = point[1],
			lat = point[2],
			x = d.X,
			y = d.Y,
			z = d.Z,
			elevation = math.deg(math.asin(d.Y)),
		})
	end
	Lighting.ClockTime = clock
	Lighting.GeographicLatitude = latitude
	HubLighting._SetPaused(false)
	return { points = out }
end

local function frameCost(seconds: number): { [string]: any }
	local stats = game:GetService("Stats")
	HubLighting.Costs(true)
	HubWorldFx.Costs(true)
	HubShowpieces.Costs(true)
	local heartbeat, frame, count = 0, 0, 0
	local stopAt = os.clock() + seconds
	while os.clock() < stopAt do
		RunService.Heartbeat:Wait()
		heartbeat += stats.HeartbeatTime
		frame += stats.FrameTime
		count += 1
	end
	return {
		frames = count,
		heartbeatMs = heartbeat / math.max(count, 1) * 1000,
		frameMs = frame / math.max(count, 1) * 1000,
		lightingMs = HubLighting.Costs(true).ms,
		fxMs = HubWorldFx.Costs(true).ms,
		showpiecesMs = HubShowpieces.Costs(true).ms,
	}
end

-- ─── C120: the mode statues ───────────────────────────────────────────────

local lastSnapshot: { [string]: any }? = nil
local snapshotCount = 0
local snapshotWatch: RBXScriptConnection? = nil

-- Waits for the next Lobby_Snapshot, then for every other listener of it to have run. False when none came.
local function nextSnapshot(): boolean
	if not snapshotWatch then
		snapshotWatch = Net.Get("Lobby_Snapshot").OnClientEvent:Connect(function(info: unknown)
			if type(info) == "table" then
				lastSnapshot = info :: { [string]: any }
				snapshotCount += 1
			end
		end)
	end
	local seen = snapshotCount
	local deadline = os.clock() + SNAPSHOT_WAIT
	while snapshotCount == seen and os.clock() < deadline do
		task.wait()
	end
	task.wait(SNAPSHOT_SETTLE)
	return snapshotCount > seen
end

local function snapshotRows(): ({ [string]: { [string]: any } }, string?)
	local rows: { [string]: { [string]: any } } = {}
	local snapshot = lastSnapshot or {}
	for _, row in snapshot.Modes or {} do
		rows[row.Id] = row
	end
	return rows, snapshot.MyQueue
end

-- What a mode card says for a row: its status line exactly (nil while it is this player's ticking clock), the
-- countdown that ends it, and its players line.
local function cardLines(row: { [string]: any }, mine: boolean): (string?, string, string)
	local countdown = if row.Countdown then string.format(CARD_COUNTDOWN, row.Countdown) else ""
	local status: string? = nil
	if not mine then
		status = (if row.Queued > 0 then string.format(CARD_IN_QUEUE, row.Queued) else CARD_EMPTY)
			.. countdown
	end
	return status, countdown, string.format(CARD_PLAYERS, row.Min, row.Max, row.Playing)
end

local function statusFits(text: string, status: string?, countdown: string): boolean
	if status then
		return text == status
	end
	if string.match(text, CARD_FINDING) == nil then
		return false
	end
	if countdown == "" then
		return string.find(text, "starting in", 1, true) == nil
	end
	return string.sub(text, -#countdown) == countdown
end

local function textOf(gui: Instance?, name: string): string?
	local label = if gui then gui:FindFirstChild(name) else nil
	return if label and label:IsA("TextLabel") then label.Text else nil
end

local function stationPrompt(): ProximityPrompt?
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	for _, d in if map then map:GetDescendants() else {} do
		if d:IsA("ProximityPrompt") and d.Name == STATION_PROMPT then
			return d
		end
	end
	return nil
end

local PROMPT_STYLE = {
	"KeyboardKeyCode",
	"GamepadKeyCode",
	"HoldDuration",
	"MaxActivationDistance",
	"RequiresLineOfSight",
	"Exclusivity",
	"Style",
	"ClickablePrompt",
}

local function statuesMark(label: string, want: string, once: { string }?): { [string]: any }
	local fails: { string } = {}
	local function fail(text: string)
		table.insert(fails, label .. ": " .. text)
	end
	if not nextSnapshot() then
		fail("no Lobby_Snapshot came")
	end
	local rows, mine = snapshotRows()
	local shown = want == "shown"
	local station = stationPrompt()
	if not station then
		fail("no " .. STATION_PROMPT .. " to hold a prompt's style against")
	end
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local lines: { [string]: { [string]: string } } = {}
	local counted = 0
	for _, d in if map then map:GetDescendants() else {} do
		if d:IsA("Model") and string.sub(d.Name, 1, #STATUE_PREFIX) == STATUE_PREFIX then
			counted += 1
			local id = string.sub(d.Name, #STATUE_PREFIX + 1)
			local known = table.find(STATUES.ModeIds, id) ~= nil
			local labelPoint = d:FindFirstChild(STATUES.LabelPoint, true)
			local promptPoint = d:FindFirstChild(STATUES.PromptPoint, true)
			local guis: { BillboardGui } = {}
			local prompts: { ProximityPrompt } = {}
			for _, x in d:GetDescendants() do
				if x:IsA("BillboardGui") and x.Name == STATUES.Label.Name then
					table.insert(guis, x)
				elseif x:IsA("ProximityPrompt") and x.Name == STATUES.Prompt.Name then
					table.insert(prompts, x)
				end
			end
			local path = d:GetFullName()
			local wantGuis = if known and labelPoint then 1 else 0
			local wantPrompts = if known and promptPoint then 1 else 0
			if #guis ~= wantGuis then
				fail(string.format("%s has %d labels, wants %d", path, #guis, wantGuis))
			end
			if #prompts ~= wantPrompts then
				fail(string.format("%s has %d prompts, wants %d", path, #prompts, wantPrompts))
			end
			local row = rows[id]
			if known and not row then
				fail(path .. ": the snapshot has no row " .. id)
			end
			for _, gui in guis do
				if gui.Parent ~= labelPoint or gui.Adornee ~= labelPoint then
					fail(path .. ": a label off its " .. STATUES.LabelPoint)
				end
				if gui.Enabled ~= shown then
					fail(path .. ": label Enabled " .. tostring(gui.Enabled))
				end
				local reach = if townOn()
					then STATUES.Label.TownMaxDistance
					else STATUES.Label.MaxDistance
				if gui.AlwaysOnTop or gui.MaxDistance ~= reach then
					fail(path .. ": a label seen through walls or from too far")
				end
				local title, status, players =
					textOf(gui, "Title"), textOf(gui, "Status"), textOf(gui, "Players")
				if row then
					local wantStatus, countdown, wantPlayers = cardLines(row, mine == id)
					if title ~= string.upper(row.Name) then
						fail(path .. ": title " .. tostring(title))
					end
					if not status or not statusFits(status, wantStatus, countdown) then
						fail(
							path
								.. ": status "
								.. tostring(status)
								.. ", the card's "
								.. tostring(wantStatus)
						)
					end
					if players ~= wantPlayers then
						fail(
							path
								.. ": players "
								.. tostring(players)
								.. ", the card's "
								.. wantPlayers
						)
					end
					if not lines[id] then
						lines[id] =
							{ title = title or "", status = status or "", players = players or "" }
					end
				end
			end
			for _, prompt in prompts do
				if prompt.Parent ~= promptPoint then
					fail(path .. ": a prompt off its " .. STATUES.PromptPoint)
				end
				if prompt.Enabled ~= shown then
					fail(path .. ": prompt Enabled " .. tostring(prompt.Enabled))
				end
				if station then
					for _, key in PROMPT_STYLE do
						if (prompt :: any)[key] ~= (station :: any)[key] then
							fail(path .. ": prompt " .. key .. " is not a station's")
						end
					end
				end
				if row then
					local action = if mine == id
						then STATUES.Prompt.LeaveText
						else STATUES.Prompt.JoinText
					if prompt.ObjectText ~= row.Name or prompt.ActionText ~= action then
						fail(
							path
								.. ": prompt says "
								.. prompt.ActionText
								.. " / "
								.. prompt.ObjectText
						)
					end
				end
			end
		end
	end
	local debug = ModeStatues.Debug()
	for _, needle in once or {} do
		local times = 0
		for _, text in debug.warnings do
			if string.find(text, needle, 1, true) then
				times += 1
			end
		end
		if times ~= 1 then
			fail(string.format("warning %q given %d times", needle, times))
		end
	end
	return {
		fails = fails,
		statues = counted,
		tracked = #debug.statues,
		myQueue = mine,
		lines = lines,
		warnings = debug.warnings,
	}
end

-- The open mode picker's cards and the statues' labels, read after the same snapshot.
local function pickerMark(label: string): { [string]: any }
	local fails: { string } = {}
	local function fail(text: string)
		table.insert(fails, label .. ": " .. text)
	end
	MetaUI.Open("ModePicker")
	if not nextSnapshot() then
		fail("no Lobby_Snapshot came")
	end
	local _, mine = snapshotRows()
	local panels = player:WaitForChild("PlayerGui"):FindFirstChild("HubPanels")
	local picker = if panels then panels:FindFirstChild("ModePicker") else nil
	local compared = 0
	for _, entry in ModeStatues.Debug().statues do
		local card = if picker then picker:FindFirstChild("ModeCard_" .. entry.mode, true) else nil
		local shown = entry.label
		if not card then
			fail("no card for " .. entry.mode)
		elseif shown then
			compared += 1
			local status, players = textOf(card, "Status"), textOf(card, "Players")
			if entry.mode == mine then
				-- Release 4 A2b (Config.Scale.Queue.TrainWhileQueued under Scale and Scale.Queue): the card of his
				-- queue says when his match starts and that he can practise in Training; the label keeps the clock.
				local scale = Config.Scale
				local trainOn = scale.Enabled
					and scale.Queue.Enabled
					and scale.Queue.TrainWhileQueued
				local cardWant = if trainOn then CARD_TRAINING else CARD_FINDING
				if
					not string.match(shown.status, CARD_FINDING)
					or not string.match(status or "", cardWant)
				then
					fail(entry.mode .. ": " .. shown.status .. " / card " .. tostring(status))
				end
			elseif shown.status ~= status then
				fail(entry.mode .. ": " .. shown.status .. " / card " .. tostring(status))
			end
			if shown.players ~= players then
				fail(entry.mode .. ": " .. shown.players .. " / card " .. tostring(players))
			end
		end
	end
	MetaUI.Close()
	return { fails = fails, compared = compared, myQueue = mine }
end

local function promptFor(id: string): ProximityPrompt?
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	for _, d in if map then map:GetDescendants() else {} do
		if d:IsA("ProximityPrompt") and d.Name == STATUES.Prompt.Name then
			local model = d:FindFirstAncestorOfClass("Model")
			if model and model.Name == STATUE_PREFIX .. id then
				return d
			end
		end
	end
	return nil
end

-- Each id's prompt pressed in turn, as E presses it, and the queue the next snapshots answer with.
local function triggerMark(label: string, ids: { string }): { [string]: any }
	local fails: { string } = {}
	local steps: { { [string]: any } } = {}
	nextSnapshot()
	for _, id in ids do
		local prompt = promptFor(id)
		if not prompt then
			table.insert(fails, label .. ": no prompt for " .. id)
			break
		end
		local _, before = snapshotRows()
		local leaving = before == id
		local wantAction = if leaving then STATUES.Prompt.LeaveText else STATUES.Prompt.JoinText
		local step: { [string]: any } = {
			id = id,
			before = before or "none",
			action = prompt.ActionText,
			enabled = prompt.Enabled,
		}
		if prompt.ActionText ~= wantAction then
			table.insert(fails, label .. ": " .. id .. " offers " .. prompt.ActionText)
		end
		-- A prompt off the screen is not live, so the view turns to it first, as a player's would (TrainingProbe's
		-- pressPrompt), and the press waits for the engine to show it.
		local shownNow = false
		local shownWatch = ProximityPromptService.PromptShown:Connect(
			function(seen: ProximityPrompt)
				if seen == prompt then
					shownNow = true
				end
			end
		)
		local triggered = false
		local triggerWatch = prompt.Triggered:Connect(function()
			triggered = true
		end)
		-- The player walks up to it first: a step in front of its point, away from the statue's middle, so it is the
		-- nearest prompt on E (a teleport of this client's own character, the walk's transport).
		local point = prompt.Parent
		local model = prompt:FindFirstAncestorOfClass("Model")
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if point and point:IsA("Attachment") and model and root and root:IsA("BasePart") then
			local at = point.WorldPosition
			local away = (at - model:GetPivot().Position) * Vector3.new(1, 0, 1)
			local stand = at + (if away.Magnitude > 0 then away.Unit else Vector3.zAxis) * STAND_OFF
			root.CFrame = CFrame.lookAt(
				Vector3.new(stand.X, root.Position.Y, stand.Z),
				Vector3.new(at.X, root.Position.Y, at.Z)
			)
		end
		local camera = workspace.CurrentCamera
		if point and point:IsA("Attachment") and camera then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, point.WorldPosition)
		end
		local shownBy = os.clock() + PROMPT_SHOW_WAIT
		while not shownNow and os.clock() < shownBy do
			task.wait()
		end
		prompt:InputHoldBegin()
		task.wait(PRESS_HOLD)
		prompt:InputHoldEnd()
		task.wait()
		shownWatch:Disconnect()
		triggerWatch:Disconnect()
		step.shown = shownNow
		step.triggered = triggered
		if not triggered then
			table.insert(
				fails,
				label
					.. ": "
					.. id
					.. "'s prompt did not trigger (shown "
					.. tostring(shownNow)
					.. ")"
			)
		end
		local wantAfter: string? = if leaving then nil else id
		local after: string? = before
		local deadline = os.clock() + QUEUE_ANSWER_WAIT
		repeat
			nextSnapshot()
			local _, now = snapshotRows()
			after = now
		until after == wantAfter or os.clock() >= deadline
		step.after = after or "none"
		step.actionAfter = prompt.ActionText
		if after ~= wantAfter then
			table.insert(fails, label .. ": " .. id .. " pressed, the queue is " .. tostring(after))
		end
		table.insert(steps, step)
	end
	return { fails = fails, steps = steps }
end

-- C122: the town walk.

local town: { [string]: any }? = nil

local function upperOf(zone: string): { BasePart }
	local parts: { BasePart } = {}
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local folder = if map then map:FindFirstChild(zone) else nil
	local building = if folder then folder:FindFirstChild(TOWN_ROOM_BUILDING) else nil
	local upper = if building then building:FindFirstChild(TOWN_ROOM_UPPER) else nil
	for _, d in if upper then upper:GetDescendants() else {} do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	return parts
end

local function townSample(row: { [string]: any })
	local now = os.clock()
	local inside = InteriorFade.Debug().inside
	for _, zone in TOWN_ROOMS do
		local room = row.rooms[zone]
		local parts = upperOf(zone)
		if inside == zone then
			room.entered = true
			room.inAt = room.inAt or now
			room.outAt = nil
			local least = 1
			for _, part in parts do
				least = math.min(least, part.LocalTransparencyModifier)
			end
			if #parts > 0 and least >= TOWN_UPPER_FADED then
				room.faded = true
			end
			if
				now - room.inAt >= TOWN_ZOOM_SETTLE
				and player.CameraMaxZoomDistance > TOWN_ZOOM_MAX
			then
				room.zoomOver += 1
			end
		elseif room.inAt then
			room.inAt = nil
			room.outAt = now
		end
		if room.outAt then
			local most = 0
			for _, part in parts do
				most = math.max(most, part.LocalTransparencyModifier)
			end
			if most == 0 then
				room.back = math.max(room.back or 0, now - room.outAt)
				room.outAt = nil
			end
		end
	end
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local panels = if gui then gui:FindFirstChild(TOWN_PANELS_GUI) else nil
	for _, name in TOWN_PANELS do
		local panel = if panels then panels:FindFirstChild(name) else nil
		if panel and panel:IsA("GuiObject") and panel.Visible then
			row.panels[name] = true
		end
	end
end

local function townBegin()
	local row: { [string]: any } = { rooms = {}, panels = {}, running = true }
	for _, zone in TOWN_ROOMS do
		row.rooms[zone] = { entered = false, faded = false, zoomOver = 0 }
	end
	local before = town
	if before then
		before.running = false
	end
	town = row
	task.spawn(function()
		while row.running do
			townSample(row)
			task.wait(TOWN_SAMPLE_SECONDS)
		end
	end)
end

local function townEnd(): { [string]: any }
	local row = town
	local fails: { string } = {}
	if not row then
		marks.town = { fails = { "the town walk never began" }, done = true }
		return marks.town
	end
	row.running = false
	town = nil
	local rooms: { [string]: any } = {}
	for _, zone in TOWN_ROOMS do
		local room = row.rooms[zone]
		if not room.entered then
			table.insert(fails, zone .. " never entered")
		else
			if not room.faded then
				table.insert(fails, zone .. ": its Upper never faded to " .. TOWN_UPPER_FADED)
			end
			if room.zoomOver > 0 then
				table.insert(fails, zone .. ": the zoom went past " .. TOWN_ZOOM_MAX .. " inside")
			end
			if room.outAt or room.back == nil then
				table.insert(fails, zone .. ": its Upper did not come back after leaving")
			elseif room.back > TOWN_BACK_SECONDS then
				table.insert(
					fails,
					string.format("%s: its Upper took %.2f s to come back", zone, room.back)
				)
			end
		end
		rooms[zone] = {
			entered = room.entered,
			faded = room.faded,
			zoomOver = room.zoomOver,
			back = room.back,
		}
	end
	for _, name in TOWN_PANELS do
		if not row.panels[name] then
			table.insert(fails, name .. " never showed")
		end
	end
	marks.town = { fails = fails, done = true, rooms = rooms, panels = row.panels }
	return marks.town
end

-- ─── C123: the Vault ──────────────────────────────────────────────────────

type VaultSample = {
	t: number,
	models: { [string]: { [string]: any } },
	near: boolean,
	writes: number,
	puffs: number,
	plays: number,
	panel: boolean,
}
type VaultEvent = { t: number, kind: string, value: any }
type Vault = {
	samples: { VaultSample },
	events: { VaultEvent },
	connections: { RBXScriptConnection },
	transport: boolean, -- this probe is pressing, not the player
	answeredUpTo: number, -- presses before this were read by an Answer mark
}

local vault: Vault? = nil
-- What a mark changed and has not put back yet: undone in reverse if the mark throws.
local undo: { () -> () } = {}

local function change(apply: () -> (), revert: () -> ()): () -> ()
	apply()
	table.insert(undo, revert)
	local done = false
	return function()
		if not done then
			done = true
			local index = table.find(undo, revert)
			if index then
				table.remove(undo, index)
			end
			revert()
		end
	end
end

local function vaultPrompt(): ProximityPrompt?
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	for _, d in if map then map:GetDescendants() else {} do
		local part = d.Parent
		if
			d:IsA("ProximityPrompt")
			and d.Name == STATION_PROMPT
			and part
			and part:GetAttribute("Station") == SHOW.Station
		then
			return d
		end
	end
	return nil
end

local function cratesPanelShown(): boolean
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local panels = if gui then gui:FindFirstChild(TOWN_PANELS_GUI) else nil
	local panel = if panels then panels:FindFirstChild(VAULT_PANEL) else nil
	return panel ~= nil and panel:IsA("GuiObject") and panel.Visible
end

-- A prompt off the screen is not shown, so the view turns to it first, as a player's would (as triggerMark does).
local function facePrompt(prompt: ProximityPrompt)
	local camera = workspace.CurrentCamera
	local anchor = prompt.Parent
	if camera and anchor and anchor:IsA("BasePart") then
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, anchor.Position)
	end
end

-- Each showpiece's parts on this client, by model name.
local function vaultParts(): {
	[string]: { Lid: BasePart?, Pane: BasePart?, Light: PointLight?, Model: Model },
}
	local out: { [string]: { Lid: BasePart?, Pane: BasePart?, Light: PointLight?, Model: Model } } =
		{}
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	for _, d in if map then map:GetDescendants() else {} do
		if d:IsA("Model") and SHOW.Models[d.Name] and not out[d.Name] then
			local lid = d:FindFirstChild(SHOW.Parts.Lid)
			local pane = d:FindFirstChild(SHOW.Parts.Pane)
			local light = if pane then pane:FindFirstChild(SHOW.Parts.Light) else nil
			out[d.Name] = {
				Model = d,
				Lid = if lid and lid:IsA("BasePart") then lid else nil,
				Pane = if pane and pane:IsA("BasePart") then pane else nil,
				Light = if light and light:IsA("PointLight") then light else nil,
			}
		end
	end
	return out
end

local function vaultStop(): { [string]: any }
	local v = vault
	vault = nil
	if v then
		for _, connection in v.connections do
			connection:Disconnect()
		end
	end
	return { stopped = v ~= nil }
end

-- The sampler: every frame of HubShowpieces, and the prompt's and the policy's moments, for marks read after a real walk
-- or press. It clears the "vault" marks.
local function vaultStart(): { [string]: any }
	vaultStop()
	for name in marks do
		if string.sub(name, 1, 5) == "vault" then
			marks[name] = nil
		end
	end
	local v: Vault = {
		samples = {},
		events = {},
		connections = {},
		transport = false,
		answeredUpTo = os.clock(),
	}
	vault = v
	local function event(kind: string, value: any)
		table.insert(v.events, { t = os.clock(), kind = kind, value = value })
	end
	local prompt = vaultPrompt()
	if prompt then
		table.insert(
			v.connections,
			prompt.PromptShown:Connect(function()
				event("shown", true)
			end)
		)
		table.insert(
			v.connections,
			prompt.PromptHidden:Connect(function()
				event("hidden", true)
			end)
		)
		table.insert(
			v.connections,
			prompt.Triggered:Connect(function()
				event("triggered", v.transport)
			end)
		)
	end
	table.insert(
		v.connections,
		player:GetAttributeChangedSignal(VAULT_POLICY_ATTRIBUTE):Connect(function()
			event("policy", player:GetAttribute(VAULT_POLICY_ATTRIBUTE))
		end)
	)
	table.insert(
		v.connections,
		RunService.Heartbeat:Connect(function()
			local now = os.clock()
			local debug = HubShowpieces.Debug()
			table.insert(v.samples, {
				t = now,
				models = debug.models,
				near = debug.near,
				writes = debug.writes,
				puffs = debug.puffs,
				plays = Sfx.PlayCount(SHOW.AnswerSound),
				panel = cratesPanelShown(),
			})
			if v.samples[1].t < now - VAULT_KEEP_SECONDS - 1 then
				local first = 1
				while v.samples[first].t < now - VAULT_KEEP_SECONDS do
					first += 1
				end
				v.samples = table.move(v.samples, first, #v.samples, 1, {})
			end
		end)
	)
	if HubShowpieces.Debug().near then
		event("shown", true)
	end
	return {
		started = true,
		prompt = prompt ~= nil,
		policy = player:GetAttribute(VAULT_POLICY_ATTRIBUTE),
	}
end

-- The last frame at or before `t`, or nil.
local function sampleAt(v: Vault, t: number): VaultSample?
	local found: VaultSample? = nil
	for _, sample in v.samples do
		if sample.t <= t then
			found = sample
		else
			break
		end
	end
	return found
end

-- When `name` first passes `test` in (from, to], or nil.
local function firstWhen(
	v: Vault,
	name: string,
	from: number,
	to: number,
	test: ({ [string]: any }) -> boolean
): number?
	for _, sample in v.samples do
		local m = sample.models[name]
		if sample.t > from and sample.t <= to and m and test(m) then
			return sample.t
		end
	end
	return nil
end

-- Every frame for `seconds`, with HubShowpieces' state.
local function watchFor(seconds: number, each: (number, { [string]: any }) -> ())
	local stopAt = os.clock() + seconds
	while os.clock() < stopAt do
		RunService.Heartbeat:Wait()
		each(os.clock(), HubShowpieces.Debug())
	end
end

-- Idle: both chests breathing, read from the instances as well as the module.
local function idleRead(seconds: number): ({ string }, { [string]: any })
	local fails: { string } = {}
	local parts = vaultParts()
	local series: { [string]: { [string]: any } } = {}
	local shownAny = false
	watchFor(seconds, function(now: number, debug: { [string]: any })
		shownAny = shownAny or debug.near
		for name, m in debug.models do
			local s = series[name]
			if not s then
				s = { t = {}, angle = {}, yaw = {}, lidY = {}, track = 0, states = {} }
				series[name] = s
			end
			table.insert(s.t, now)
			table.insert(s.angle, m.angle)
			table.insert(s.yaw, m.crestYaw)
			s.states[m.state] = true
			local p, row = parts[name], SHOW.Models[name]
			if p and p.Lid then
				table.insert(s.lidY, p.Lid.Position.Y)
			end
			if p and p.Pane and row then
				local spill = row.Spill
				local k = math.clamp(m.angle / spill.FullAtDegrees, 0, 1)
				local off = math.abs(
					p.Pane.Transparency
						- (spill.PaneClosed + (spill.PaneOpen - spill.PaneClosed) * k)
				)
				if p.Light then
					off = math.max(
						off,
						math.abs(
							p.Light.Brightness
								- (spill.LightMin + (spill.LightMax - spill.LightMin) * k)
						)
					)
				end
				s.track = math.max(s.track, off)
			end
		end
	end)
	if shownAny then
		table.insert(fails, "Idle: the Chests prompt showed; stand out of its reach")
	end
	local facts: { [string]: any } = {}
	for _, name in { VAULT_WOOD, VAULT_GEM } do
		local s, row = series[name], SHOW.Models[name]
		if not s then
			table.insert(fails, "Idle: " .. name .. " is not bound")
			continue
		end
		local low, high, lowAt, highAt = math.huge, -math.huge, 1, 1
		for index, angle in s.angle do
			if angle < low then
				low, lowAt = angle, index
			end
			if angle > high then
				high, highAt = angle, index
			end
		end
		-- The breath's middle crossed, each time between two frames: half a period apart.
		local middle = row.BreathDegrees / 2
		local crossings: { number } = {}
		for index = 2, #s.angle do
			local before, after = s.angle[index - 1] - middle, s.angle[index] - middle
			if (before < 0) ~= (after < 0) then
				local t0, t1 = s.t[index - 1], s.t[index]
				table.insert(crossings, t0 + (t1 - t0) * before / (before - after))
			end
		end
		local period = if #crossings >= 2
			then 2 * (crossings[#crossings] - crossings[1]) / (#crossings - 1)
			else nil
		local turned = 0
		for index = 2, #s.yaw do
			turned += (s.yaw[index] - s.yaw[index - 1]) % 360
		end
		local span = s.t[#s.t] - s.t[1]
		local rise = if s.lidY[highAt] and s.lidY[lowAt] then s.lidY[highAt] - s.lidY[lowAt] else 0
		if low > VAULT_ANGLE_SLACK then
			table.insert(fails, string.format("Idle: %s never shuts (lowest %.2f)", name, low))
		end
		if math.abs(high - row.BreathDegrees) > VAULT_ANGLE_SLACK then
			table.insert(
				fails,
				string.format(
					"Idle: %s breathes to %.2f, wants %.2f",
					name,
					high,
					row.BreathDegrees
				)
			)
		end
		if
			not period
			or math.abs(period - row.BreathSeconds) > VAULT_PERIOD_SHARE * row.BreathSeconds
		then
			table.insert(
				fails,
				string.format(
					"Idle: %s period %s, wants %.2f",
					name,
					tostring(period),
					row.BreathSeconds
				)
			)
		end
		if row.Crest then
			local want = 360 * span / row.Crest.TurnSeconds
			if math.abs(turned - want) > VAULT_PERIOD_SHARE * want then
				table.insert(
					fails,
					string.format("Idle: %s crest turned %.1f, wants %.1f", name, turned, want)
				)
			end
		end
		if s.track > VAULT_TRACK_SLACK then
			table.insert(
				fails,
				string.format("Idle: %s pane or light %.3f off the angle", name, s.track)
			)
		end
		if rise < VAULT_RISE_STUDS then
			table.insert(
				fails,
				string.format("Idle: %s lid does not rise as it opens (%.3f)", name, rise)
			)
		end
		for state in s.states do
			if state ~= "Idle" then
				table.insert(fails, "Idle: " .. name .. " was " .. state)
			end
		end
		facts[name] = {
			low = low,
			high = high,
			period = period,
			crestTurned = turned,
			track = s.track,
			rise = rise,
			frames = #s.angle,
		}
	end
	return fails, facts
end

local function idleMark(): { [string]: any }
	local resume = change(function()
		HubShowpieces._SetPaused(true)
	end, function()
		HubShowpieces._SetPaused(false)
	end)
	local control = idleRead(VAULT_CONTROL_SECONDS)
	resume()
	task.wait(SHOW.EvalSeconds)
	local fails, facts = idleRead(VAULT_IDLE_SECONDS)
	if #control == 0 then
		table.insert(fails, "Idle control: paused, the reading still passed")
	end
	return { fails = fails, control = control, facts = facts }
end

local function nearOf(name: string): number
	return SHOW.Models[name].NearDegrees - VAULT_NEAR_SLACK
end

-- Slice 12 (roblox-architect-slice12-loot.md finding #8): a showpiece whose crate row is PolicyBlocked closes for a
-- player whose PaidRandomAllowed is not true, as a paid random one does (HubShowpieces' rule).
local function policyBlocked(name: string): boolean
	local row = SHOW.Models[name]
	local crate = if row then VAULT_CRATES[row.CrateId] else nil
	return crate ~= nil and crate.PolicyBlocked == true
end

-- Near: the walk-up, the policy's two flips and the prompt hiding, then the prompt off here as the control.
local function nearMark(): { [string]: any }
	local fails: { string } = {}
	local legs: { [string]: any } = {}
	local v = vault
	if not v then
		return { fails = { "Near: the sampler is not running (t123Begin, or Vault Start)" } }
	end
	local offAt, onAt, shownAt = nil :: number?, nil :: number?, nil :: number?
	for _, e in v.events do
		if e.kind == "policy" and e.value ~= true and not offAt then
			offAt = e.t
		elseif e.kind == "policy" and e.value == true and offAt and not onAt then
			onAt = e.t
		end
	end
	for _, e in v.events do
		if e.kind == "shown" and (not offAt or e.t < offAt) then
			shownAt = e.t
		end
	end
	if not shownAt then
		table.insert(fails, "Near: the Chests prompt never showed while the sampler ran")
	else
		local policyThen = sampleAt(v, shownAt)
		for _, name in { VAULT_WOOD, VAULT_GEM } do
			local at = firstWhen(v, name, shownAt - 0.05, shownAt + VAULT_NEAR_IN, function(m)
				return m.base >= nearOf(name)
			end)
			legs["shown" .. name] = if at then at - shownAt else false
			if not at then
				local greeted = policyThen
					and policyThen.models[name]
					and policyThen.models[name].greets
				table.insert(
					fails,
					string.format(
						"Near: %s not near within %.2f s of the prompt (greets %s)",
						name,
						VAULT_NEAR_IN,
						tostring(greeted)
					)
				)
			end
		end
	end
	if not offAt or not onAt then
		table.insert(
			fails,
			"Near: no policy flips seen; run t123Policy {allowed = false}, then {allowed = true}"
		)
	else
		local back = firstWhen(v, VAULT_GEM, offAt, offAt + VAULT_POLICY_OUT, function(m)
			return m.base <= VAULT_ANGLE_SLACK
		end)
		legs.policyOff = if back then back - offAt else false
		if not back then
			table.insert(
				fails,
				string.format(
					"Near: the Gem still near %.2f s after PaidRandomAllowed went off",
					VAULT_POLICY_OUT
				)
			)
		end
		local woodBlocked = policyBlocked(VAULT_WOOD)
		legs.woodBlocked = woodBlocked
		if woodBlocked then
			-- Slice 12: the PolicyBlocked Wood goes back as the Gem does.
			local woodBack = firstWhen(v, VAULT_WOOD, offAt, offAt + VAULT_POLICY_OUT, function(m)
				return m.base <= VAULT_ANGLE_SLACK
			end)
			legs.policyOffWood = if woodBack then woodBack - offAt else false
			if not woodBack then
				table.insert(
					fails,
					string.format(
						"Near: the Wood (PolicyBlocked) still near %.2f s after PaidRandomAllowed went off",
						VAULT_POLICY_OUT
					)
				)
			end
		else
			local woodLeft = firstWhen(
				v,
				VAULT_WOOD,
				offAt,
				math.min(onAt, offAt + VAULT_POLICY_OUT),
				function(m)
					return m.base < nearOf(VAULT_WOOD)
				end
			)
			if woodLeft then
				table.insert(fails, "Near: the Wood left near when the policy went off")
			end
		end
		local again = firstWhen(v, VAULT_GEM, onAt, onAt + VAULT_NEAR_IN, function(m)
			return m.base >= nearOf(VAULT_GEM)
		end)
		legs.policyOn = if again then again - onAt else false
		if not again then
			table.insert(fails, "Near: the Gem not near again after PaidRandomAllowed came back")
		end
		if woodBlocked then
			local woodAgain = firstWhen(v, VAULT_WOOD, onAt, onAt + VAULT_NEAR_IN, function(m)
				return m.base >= nearOf(VAULT_WOOD)
			end)
			legs.policyOnWood = if woodAgain then woodAgain - onAt else false
			if not woodAgain then
				table.insert(
					fails,
					"Near: the Wood (PolicyBlocked) not near again after PaidRandomAllowed came back"
				)
			end
		end
	end
	-- Live: the prompt off on this client is the prompt hidden; both go back, and while it is off nothing is near (the
	-- control); on again, both are near again.
	local prompt = vaultPrompt()
	if not prompt then
		table.insert(fails, "Near: no Chests prompt")
		return { fails = fails, legs = legs }
	end
	local enable = change(function()
		prompt.Enabled = false
	end, function()
		prompt.Enabled = true
	end)
	local hiddenAt = os.clock()
	local backAt: { [string]: number } = {}
	local nearWhileOff = 0
	watchFor(VAULT_NEAR_OUT + VAULT_CONTROL_SECONDS, function(now: number, debug: { [string]: any })
		for _, name in { VAULT_WOOD, VAULT_GEM } do
			local m = debug.models[name]
			if
				m
				and not backAt[name]
				and m.angle <= SHOW.Models[name].BreathDegrees + VAULT_ANGLE_SLACK
			then
				backAt[name] = now - hiddenAt
			end
			if m and now - hiddenAt > VAULT_NEAR_OUT and m.base >= nearOf(name) then
				nearWhileOff += 1
			end
		end
	end)
	for _, name in { VAULT_WOOD, VAULT_GEM } do
		legs["hidden" .. name] = backAt[name] or false
		if not backAt[name] or backAt[name] > VAULT_NEAR_OUT then
			table.insert(
				fails,
				string.format(
					"Near: %s not back within %.2f s of the prompt hiding",
					name,
					VAULT_NEAR_OUT
				)
			)
		end
	end
	-- The control: the shown leg's own test, with the prompt off. It must fail.
	local control: { string } = {}
	if nearWhileOff == 0 then
		table.insert(control, "no Near with the prompt off")
	end
	if #control == 0 then
		table.insert(fails, "Near control: the prompt off, the chests were near anyway")
	end
	enable()
	facePrompt(prompt)
	local shownAgain: number? = nil
	local reached: { [string]: number } = {}
	watchFor(VAULT_SHOW_WAIT + VAULT_NEAR_IN, function(now: number, debug: { [string]: any })
		if debug.near and not shownAgain then
			shownAgain = now
		end
		for _, name in { VAULT_WOOD, VAULT_GEM } do
			local m = debug.models[name]
			local since = shownAgain
			if since and m and not reached[name] and m.base >= nearOf(name) then
				reached[name] = now - since
			end
		end
	end)
	for _, name in { VAULT_WOOD, VAULT_GEM } do
		legs["shownAgain" .. name] = reached[name] or false
		if not reached[name] or reached[name] > VAULT_NEAR_IN then
			table.insert(
				fails,
				string.format(
					"Near: %s not near again within %.2f s of the prompt",
					name,
					VAULT_NEAR_IN
				)
			)
		end
	end
	return { fails = fails, control = control, legs = legs }
end

local function pressPrompt(v: Vault, prompt: ProximityPrompt)
	facePrompt(prompt)
	local shownBy = os.clock() + PROMPT_SHOW_WAIT
	while not HubShowpieces.Debug().near and os.clock() < shownBy do
		task.wait()
	end
	v.transport = true
	prompt:InputHoldBegin()
	task.wait(PRESS_HOLD)
	prompt:InputHoldEnd()
	task.wait()
	v.transport = false
end

local function answersNow(): ({ [string]: number }, number, number)
	local debug = HubShowpieces.Debug()
	local answers: { [string]: number } = {}
	for name, m in debug.models do
		answers[name] = m.answers
	end
	return answers, debug.puffs, Sfx.PlayCount(SHOW.AnswerSound)
end

-- Answer: the player's own press, read from the sampler; then the cooldown and the control.
local function answerMark(): { [string]: any }
	local fails: { string } = {}
	local facts: { [string]: any } = {}
	local v = vault
	local prompt = vaultPrompt()
	if not v or not prompt then
		return { fails = { "Answer: the sampler is not running, or there is no Chests prompt" } }
	end
	local presses: { number } = {}
	for _, e in v.events do
		if e.kind == "triggered" and e.value == false and e.t > v.answeredUpTo then
			table.insert(presses, e.t)
		end
	end
	local t0 = presses[1]
	if not t0 then
		table.insert(
			fails,
			"Answer: the player has not pressed the Chests prompt since the last reading"
		)
	else
		local window = math.max(VAULT_ANSWER_WINDOW, SHOW.AnswerCooldownSeconds)
		while os.clock() < t0 + window + 0.05 do
			task.wait()
		end
		local before, after = sampleAt(v, t0 - 1e-3), sampleAt(v, t0 + window)
		local knocks: { [string]: number } = {}
		for _, name in { VAULT_WOOD, VAULT_GEM } do
			local row = SHOW.Models[name]
			local b = if before then before.models[name] else nil
			local a = if after then after.models[name] else nil
			local answered = if a and b then a.answers - b.answers else 0
			if answered ~= 1 then
				table.insert(
					fails,
					string.format("Answer: %s answered %d times, wants 1", name, answered)
				)
			end
			local knockAt: number? = nil
			for _, sample in v.samples do
				local m = sample.models[name]
				if sample.t >= t0 and sample.t <= t0 + window and m and m.knockAt then
					knockAt = m.knockAt
					break
				end
			end
			local peak, peakAt = -math.huge, nil :: number?
			for _, sample in v.samples do
				local m = sample.models[name]
				if
					knockAt
					and m
					and sample.t >= knockAt
					and sample.t <= knockAt + VAULT_PEAK_WITHIN
					and m.angle > peak
				then
					peak, peakAt = m.angle, sample.t
				end
			end
			if knockAt then
				knocks[name] = knockAt
			end
			facts[name] = {
				answered = answered,
				knockAt = knockAt and knockAt - t0,
				peak = peak,
				peakAt = peakAt and peakAt - t0,
			}
			if not knockAt or math.abs(peak - row.PeakDegrees) > VAULT_PEAK_SLACK then
				table.insert(
					fails,
					string.format(
						"Answer: %s peaked at %.2f within %.2f s, wants %.1f",
						name,
						peak,
						VAULT_PEAK_WITHIN,
						row.PeakDegrees
					)
				)
			end
		end
		local wood, gem = knocks[VAULT_WOOD], knocks[VAULT_GEM]
		local wantDelay = SHOW.Models[VAULT_GEM].DelaySeconds - SHOW.Models[VAULT_WOOD].DelaySeconds
		facts.delay = if wood and gem then gem - wood else nil
		if not wood or not gem or math.abs(gem - wood - wantDelay) > VAULT_DELAY_SLACK then
			table.insert(
				fails,
				"Answer: the Gem did not knock " .. wantDelay .. " s after the Wood"
			)
		end
		local puffed = if before and after then after.puffs - before.puffs else 0
		local played = if before and after then after.plays - before.plays else 0
		facts.puffs = puffed
		facts.plays = played
		facts.presses = #presses
		if puffed <= 0 or puffed > VAULT_PUFF_MAX then
			table.insert(
				fails,
				string.format("Answer: %d puff particles, wants 1 to %d", puffed, VAULT_PUFF_MAX)
			)
		end
		if played ~= 1 then
			table.insert(
				fails,
				string.format("Answer: %s played %d times, wants 1", SHOW.AnswerSound, played)
			)
		end
		local panel = false
		for _, sample in v.samples do
			if sample.t > t0 and sample.t <= t0 + VAULT_ANSWER_WINDOW and sample.panel then
				panel = true
			end
		end
		if not panel then
			table.insert(fails, "Answer: the Crates panel did not show")
		end
		-- A second press inside the cooldown: the player's own, or two here.
		if #presses >= 2 and presses[2] - t0 < SHOW.AnswerCooldownSeconds then
			facts.cooldownBy = "player"
		else
			facts.cooldownBy = "transport"
			local answers0, _, plays0 = answersNow()
			pressPrompt(v, prompt)
			task.wait(VAULT_SECOND_PRESS)
			pressPrompt(v, prompt)
			task.wait(VAULT_ANSWER_SETTLE)
			local answers1, _, plays1 = answersNow()
			for _, name in { VAULT_WOOD, VAULT_GEM } do
				local added = (answers1[name] or 0) - (answers0[name] or 0)
				if added ~= 1 then
					table.insert(
						fails,
						string.format(
							"Answer: two presses inside the cooldown gave %s %d answers, wants 1",
							name,
							added
						)
					)
				end
			end
			if plays1 - plays0 ~= 1 then
				table.insert(
					fails,
					"Answer: two presses inside the cooldown played "
						.. (plays1 - plays0)
						.. " times"
				)
			end
		end
	end
	-- The control: paused, a press answers nothing, so the reading's one-answer test fails.
	task.wait(SHOW.AnswerCooldownSeconds)
	local resume = change(function()
		HubShowpieces._SetPaused(true)
	end, function()
		HubShowpieces._SetPaused(false)
	end)
	local answers0 = answersNow()
	pressPrompt(v, prompt)
	task.wait(VAULT_ANSWER_SETTLE)
	local answers1 = answersNow()
	resume()
	local control: { string } = {}
	for _, name in { VAULT_WOOD, VAULT_GEM } do
		if (answers1[name] or 0) - (answers0[name] or 0) ~= 1 then
			table.insert(control, name .. " did not answer while paused")
		end
	end
	if #control == 0 then
		table.insert(fails, "Answer control: paused, a press still answered")
	end
	v.answeredUpTo = os.clock()
	return { fails = fails, control = control, facts = facts }
end

-- Rest: each pause and switch puts both chests at rest and keeps them still; each comes back.
local function restMark(): { [string]: any }
	local fails: { string } = {}
	local legs: { [string]: any } = {}
	local function restLeg(
		label: string,
		set: () -> (),
		unset: () -> (),
		settle: number
	): { string }
		local legFails: { string } = {}
		local back = change(set, unset)
		if settle > 0 then
			task.wait(settle)
		else
			RunService.Heartbeat:Wait()
		end
		local debug = HubShowpieces.Debug()
		for _, name in { VAULT_WOOD, VAULT_GEM } do
			local m = debug.models[name]
			if not m then
				table.insert(legFails, label .. ": " .. name .. " is not bound")
			elseif m.angle ~= 0 or m.lightOn then
				table.insert(
					legFails,
					string.format(
						"%s: %s not at rest (angle %.2f, light %s)",
						label,
						name,
						m.angle,
						tostring(m.lightOn)
					)
				)
			end
		end
		local writes = debug.writes
		task.wait(VAULT_STILL_SECONDS)
		local moved = HubShowpieces.Debug().writes - writes
		if moved > 0 then
			table.insert(legFails, label .. ": " .. moved .. " writes while at rest")
		end
		legs[label] = { writes = moved, fails = #legFails }
		back()
		task.wait(SHOW.EvalSeconds * 2)
		for name, m in HubShowpieces.Debug().models do
			if m.state == "Dormant" or m.state == "LowEnd" then
				table.insert(legFails, label .. ": " .. name .. " did not come back")
			end
		end
		return legFails
	end
	local function append(list: { string })
		for _, text in list do
			table.insert(fails, "Rest " .. text)
		end
	end
	-- The control: nothing set, so the chests go on moving and the rest test fails.
	local control = restLeg("control", function() end, function() end, 0)
	if #control == 0 then
		table.insert(fails, "Rest control: with nothing set, the chests were at rest")
	end
	append(restLeg("Mode", function()
		player:SetAttribute("Mode", FLIP_MODE)
	end, function()
		player:SetAttribute("Mode", nil)
	end, 0))
	local cutscene = Config.Anim.Polish.CutsceneAttribute
	append(restLeg("cutscene", function()
		player:SetAttribute(cutscene, true)
	end, function()
		player:SetAttribute(cutscene, nil)
	end, 0))
	-- The low-end path, in HubWorldFx too: its points all off.
	local pointsOn = -1
	append(restLeg("lowEnd", function()
		HubShowpieces._SetLowEnd(true)
		HubWorldFx._SetLowEnd(true)
	end, function()
		pointsOn = onCount(scan(), "Point")
		HubShowpieces._SetLowEnd(nil)
		HubWorldFx._SetLowEnd(nil)
	end, FX.EvalSeconds * 2))
	legs.lowEndPointsOn = pointsOn
	if pointsOn ~= 0 then
		table.insert(fails, "Rest lowEnd: " .. pointsOn .. " Vault point emitters on")
	end
	-- Reduced motion: the lid still at ReducedRestDegrees with its light on, the crest still.
	local restore = change(function()
		HubShowpieces._SetReduced(true)
	end, function()
		HubShowpieces._SetReduced(nil)
	end)
	task.wait(SHOW.EvalSeconds * 2)
	local low, high, yaws, dark = math.huge, -math.huge, {} :: { [string]: { number } }, 0
	watchFor(1, function(_now: number, debug: { [string]: any })
		for name, m in debug.models do
			low = math.min(low, m.angle)
			high = math.max(high, m.angle)
			yaws[name] = yaws[name] or {}
			table.insert(yaws[name], m.crestYaw)
			if not m.lightOn or m.state ~= "Reduced" then
				dark += 1
			end
		end
	end)
	restore()
	local want = SHOW.ReducedRestDegrees
	legs.reduced = { low = low, high = high, notReduced = dark }
	if
		math.abs(low - want) > VAULT_REDUCED_SLACK
		or math.abs(high - want) > VAULT_REDUCED_SLACK
		or dark > 0
	then
		table.insert(
			fails,
			string.format(
				"Rest reduced: angle %.2f to %.2f, wants %.2f still and lit",
				low,
				high,
				want
			)
		)
	end
	for name, list in yaws do
		if list[1] ~= list[#list] then
			table.insert(fails, "Rest reduced: " .. name .. "'s crest moved")
		end
	end
	return { fails = fails, control = control, legs = legs }
end

-- The Vault's points as HubWorldFx has them: registered, on, and the hub's expected live particles.
local function pointsNow(): (number, number, number)
	local debug = HubWorldFx.Debug()
	local row = debug.kinds.Point or { sources = 0, on = 0 }
	return row.sources, row.on, debug.expected
end

local function mapPoints(): number
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local n = 0
	for _, d in if map then map:GetDescendants() else {} do
		if
			not (d:IsA("BasePart") and string.find(d.Name, FX.Banner.Pattern)) and pointRowsOf(d)
		then
			n += 1
		end
	end
	return n
end

local function vaultFxMark(label: string, want: string): { [string]: any }
	task.wait(FX.EvalSeconds * 2)
	local fails: { string } = {}
	local registered, on, expected = pointsNow()
	if want == "hub" then
		if registered == 0 or on ~= registered then
			table.insert(
				fails,
				string.format("%s: %d of %d Vault points on", label, on, registered)
			)
		end
		if expected > FX.ParticleCap then
			table.insert(
				fails,
				string.format("%s: %.1f expected particles, over the cap", label, expected)
			)
		end
	elseif on > 0 then
		table.insert(fails, string.format("%s: %d Vault points on, wants none", label, on))
	end
	return {
		fails = fails,
		registered = registered,
		on = on,
		expected = expected,
		map = mapPoints(),
	}
end

local function glintOnLid(parts: {
	[string]: { Lid: BasePart?, Pane: BasePart?, Light: PointLight?, Model: Model },
}): (Attachment?, string?)
	for _, name in { VAULT_WOOD, VAULT_GEM } do
		local p = parts[name]
		for _, d in if p and p.Lid then p.Lid:GetDescendants() else {} do
			if d:IsA("Attachment") and string.find(d.Name, "^FxGlint_") then
				return d, name
			end
		end
	end
	return nil, nil
end

-- FX: every point on from inside the room, a lid glint riding its lid, the shaft and the well's light, nothing from
-- the Forge door or the plaza; the low-end path the control.
local function fxVaultMark(): { [string]: any }
	local fails: { string } = {}
	local facts: { [string]: any } = {}
	task.wait(FX.EvalSeconds * 2)
	local registered, on, expected = pointsNow()
	local inMap = mapPoints()
	facts.registered, facts.on, facts.expected, facts.inMap = registered, on, expected, inMap
	if registered ~= inMap or inMap ~= VAULT_POINTS or on ~= registered then
		table.insert(
			fails,
			string.format(
				"FX: %d of %d points on, %d in the map, the design has %d",
				on,
				registered,
				inMap,
				VAULT_POINTS
			)
		)
	end
	if expected > FX.ParticleCap then
		table.insert(
			fails,
			string.format("FX: %.1f expected particles, over %d", expected, FX.ParticleCap)
		)
	end
	-- A glint on a lid moves with the lid: at rest, then with the lid at VAULT_GLINT_ANGLE or more (stand at the prompt).
	local glint, owner = glintOnLid(vaultParts())
	if not glint or not owner then
		table.insert(fails, "FX: no FxGlint_ Attachment on a lid")
	else
		local resume = change(function()
			HubShowpieces._SetPaused(true)
		end, function()
			HubShowpieces._SetPaused(false)
		end)
		local shut = glint.WorldPosition
		resume()
		local prompt = vaultPrompt()
		if prompt then
			facePrompt(prompt)
		end
		local open: Vector3? = nil
		watchFor(VAULT_SHOW_WAIT + VAULT_NEAR_IN, function(_now: number, debug: { [string]: any })
			local m = debug.models[owner]
			if not open and m and m.angle >= VAULT_GLINT_ANGLE then
				open = glint.WorldPosition
			end
		end)
		facts.glintMoved = if open then (open - shut).Magnitude else false
		if not open or (open - shut).Magnitude < VAULT_GLINT_MOVE then
			table.insert(
				fails,
				"FX: the lid glint did not move with its lid (stand at the Chests prompt)"
			)
		end
	end
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local shaft = if map then map:FindFirstChild(VAULT_SHAFT, true) else nil
	if not shaft or not shaft:IsA("Beam") or not shaft.Enabled then
		table.insert(fails, "FX: no " .. VAULT_SHAFT .. " on")
	end
	local well = if map then map:FindFirstChild(VAULT_WELL_LIGHT, true) else nil
	local glow = if well then well:FindFirstChild(GLOW.Name) else nil
	if not glow or not glow:IsA("Light") then
		table.insert(fails, "FX: no " .. VAULT_WELL_LIGHT .. "." .. GLOW.Name)
	else
		local hubOn = glow.Enabled
		local back = change(function()
			player:SetAttribute("Mode", FLIP_MODE)
		end, function()
			player:SetAttribute("Mode", nil)
		end)
		task.wait(SETTLE_SLACK)
		local matchOn = glow.Enabled
		back()
		task.wait(SETTLE_SLACK)
		facts.wellLight = { hub = hubOn, match = matchOn, back = glow.Enabled }
		if not hubOn or matchOn or not glow.Enabled then
			table.insert(fails, "FX: the well's light is not on in the hub and off in a match")
		end
	end
	for _, from in VAULT_FAR do
		local far = 0
		for _, entry in HubWorldFx._Choose(from) do
			if entry.Kind == "Point" then
				far += 1
			end
		end
		if far > 0 then
			table.insert(
				fails,
				string.format("FX: %d points would run from %s", far, tostring(from))
			)
		end
	end
	-- The control: the low-end path, where no point runs, fails the "all on" test.
	local restore = change(function()
		HubWorldFx._SetLowEnd(true)
	end, function()
		HubWorldFx._SetLowEnd(nil)
	end)
	task.wait(FX.EvalSeconds * 2)
	local _, lowOn = pointsNow()
	restore()
	local control: { string } = {}
	if lowOn ~= registered then
		table.insert(control, lowOn .. " of " .. registered .. " points on")
	end
	if #control == 0 then
		table.insert(fails, "FX control: on the low-end path every point was still on")
	end
	return { fails = fails, control = control, facts = facts }
end

local VAULT_BUILDERS: { [string]: () -> { [string]: any } } = {
	Idle = idleMark,
	Near = nearMark,
	Answer = answerMark,
	Rest = restMark,
	FX = fxVaultMark,
}

-- One Vault command; a mark lands in marks["vault" .. command]. Whatever it changed is put back, even if it throws.
local function vaultCommand(command: string): { [string]: any }
	if command == "Start" then
		return vaultStart()
	elseif command == "Stop" then
		return vaultStop()
	end
	local builder = VAULT_BUILDERS[command]
	if not builder then
		return { error = "unknown Vault command " .. command }
	end
	local ok, mark = pcall(builder)
	for index = #undo, 1, -1 do
		pcall(undo[index])
	end
	table.clear(undo)
	local result: { [string]: any } = if ok
		then mark
		else { fails = { command .. ": " .. tostring(mark) } }
	marks["vault" .. command] = result
	return result
end

local function run(id: unknown, a: any?, b: any?, c: any?): string
	local out: { [string]: any }
	if id == "Light" then
		marks["light" .. tostring(a)] = lightMark(tostring(a), b, c)
		out = marks["light" .. tostring(a)]
	elseif id == "Flips" then
		out = flips(a or 20, b or 0.05)
	elseif id == "Fx" then
		marks["fx" .. tostring(a)] = fxMark(tostring(a), b)
		out = marks["fx" .. tostring(a)]
	elseif id == "Fire" then
		marks["fx" .. tostring(a)] = fireMark(tostring(a), b or 1)
		out = marks["fx" .. tostring(a)]
	elseif id == "Leaves" then
		marks["fx" .. tostring(a)] = leavesMark(tostring(a), b == true)
		out = marks["fx" .. tostring(a)]
	elseif id == "Wobble" then
		marks["fx" .. tostring(a)] = wobbleMark(tostring(a), b or 4)
		out = marks["fx" .. tostring(a)]
	elseif id == "Sources" then
		marks["src" .. tostring(a)] = sourcesMark(tostring(a), b)
		out = marks["src" .. tostring(a)]
	elseif id == "FogPick" then
		marks["src" .. tostring(a)] = fogPickMark(tostring(a), b or {})
		out = marks["src" .. tostring(a)]
	elseif id == "Sun" then
		out = sun(a)
	elseif id == "LowEnd" then
		HubLighting._SetLowEnd(a)
		HubWorldFx._SetLowEnd(a)
		HubShowpieces._SetLowEnd(a)
		out = {}
	elseif id == "Pause" then
		HubLighting._SetPaused(a == true)
		HubWorldFx._SetPaused(a == true)
		HubShowpieces._SetPaused(a == true)
		out = {}
	elseif id == "Cost" then
		out = frameCost(a or 5)
	elseif id == "Mark" then
		-- A cost reading kept as a mark: a is its name, b the table a chunk built from "Cost" readings.
		local given = if type(b) == "table" then b else { fails = { "no reading" } }
		marks["cost" .. tostring(a)] = given
		out = given
	elseif id == "State" then
		out = {
			lighting = HubLighting.State(),
			fx = HubWorldFx.Debug(),
			showpieces = HubShowpieces.Debug(),
		}
	elseif id == "Vault" then
		out = vaultCommand(tostring(a))
	elseif id == "VaultFx" then
		marks["fxVault" .. tostring(a)] = vaultFxMark(tostring(a), tostring(b))
		out = marks["fxVault" .. tostring(a)]
	elseif id == "TownBegin" then
		townBegin()
		out = {}
	elseif id == "TownEnd" then
		out = townEnd()
	elseif id == "MarksClear" then
		table.clear(marks)
		out = {}
	elseif id == "Statues" then
		marks["statues" .. tostring(a)] = statuesMark(tostring(a), b, c)
		out = marks["statues" .. tostring(a)]
	elseif id == "StatuesPicker" then
		marks["statues" .. tostring(a)] = pickerMark(tostring(a))
		out = marks["statues" .. tostring(a)]
	elseif id == "StatueTrigger" then
		marks["statues" .. tostring(a)] = triggerMark(tostring(a), b or {})
		out = marks["statues" .. tostring(a)]
	elseif id == "StatueSet" then
		player:SetAttribute(if a == "Cutscene" then Config.Anim.Polish.CutsceneAttribute else a, b)
		task.wait()
		out = {}
	elseif id == "StatueLabels" then
		local hub = marks.statueshub
		out = {
			fails = if hub then {} else { "no hub mark" },
			done = true,
			lines = if hub then hub.lines else {},
			myQueue = if hub then hub.myQueue else nil,
		}
		out.id = a
		return HttpService:JSONEncode(out)
	elseif id == "Client" then
		local fails: { string } = {}
		local passed: { string } = {}
		local seen = 0
		for name, mark in marks do
			if string.sub(name, 1, #b) == b then
				seen += 1
				for _, fail in mark.fails do
					table.insert(fails, fail)
				end
				if #mark.fails == 0 then
					table.insert(passed, string.sub(name, #b + 1))
				end
			end
		end
		if seen < (c or 1) then
			table.insert(fails, "only " .. seen .. " marks")
		end
		table.sort(passed)
		out = { fails = fails, done = true, seen = seen, passed = passed }
		out.id = a
		return HttpService:JSONEncode(out)
	else
		out = { error = "unknown " .. tostring(id) }
	end
	out.id = id
	return HttpService:JSONEncode(out)
end

function WorldProbe.Init()
	assert(Config.IsStudio, "WorldProbe runs in Studio only")
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
	-- C122: WorldHarness's t122Begin and t122End, on the server, start and stop the walk's sampler with no remote.
	player:GetAttributeChangedSignal(TOWN_PROBE_ATTRIBUTE):Connect(function()
		if player:GetAttribute(TOWN_PROBE_ATTRIBUTE) == true then
			townBegin()
		elseif town then
			townEnd()
		end
	end)
	-- C123: WorldHarness's t123 commands, "<command>:<n>" so the same command twice is still a change.
	player:GetAttributeChangedSignal(VAULT_PROBE_ATTRIBUTE):Connect(function()
		local value = player:GetAttribute(VAULT_PROBE_ATTRIBUTE)
		local command = if type(value) == "string" then string.match(value, "^(%a+)") else nil
		if command then
			task.spawn(vaultCommand, command)
		end
	end)
end

return WorldProbe
