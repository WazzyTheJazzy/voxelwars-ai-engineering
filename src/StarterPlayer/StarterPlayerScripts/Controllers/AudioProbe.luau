--!strict
--[[
	AudioProbe (client, Studio only)
	================================
	The client's half of C104-C113 (ServerStorage.VoxelTest.AudioHarness), and the loudness measure. A chunk the test tool
	runs on the Client has its own copy of every module, so it asks this one through Run:Invoke(id, a, b), which answers in
	JSON. Nothing here runs unless a check asks.

	It can only say what a sound did: that it was in its group, started, stopped, and how loud the engine read it. It
	cannot say whether a sound is any good.

	C153 (R2-S10-FEEL; its server half is VoxelTest.FeelHarness): "C153RowsStart" then "C153Rows" until done, the
	wardrobe's 4 wear rows and the room's carried rows that are filed: group and space, each loaded in a parented
	Sound (IsLoaded and TimeLength, never the PreloadAsync callback alone), its heard length against W0's, and the
	measure's onset and peak x Volume; control a BAD_ID fixture row, which must read not loaded. FEEL fix round 1:
	Wear is not judged on onset (it plays layered behind Equip, which answers the press in the same frame), only on
	loudness; a loop row (RoomTone) is judged on Loop and length only (loaded, TimeLength above 0). "C153FlapArm" marks
	the log before the walkthrough's sprints, and "C153Flap" reads AudioCharacters.FlapDue's fixtures (control
	AudioMix._Break("FlapEverySprint")) and the local character's CapeFlap plays since the arm.
]]

local ContentProvider = game:GetService("ContentProvider")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AudioAlternates = require(Shared:WaitForChild("AudioAlternates"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local AudioBlocks = require(script.Parent:WaitForChild("AudioBlocks"))
local AudioCharacters = require(script.Parent:WaitForChild("AudioCharacters"))
local AudioCombat = require(script.Parent:WaitForChild("AudioCombat"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))
local AudioMusic = require(script.Parent:WaitForChild("AudioMusic"))
local AudioWorld = require(script.Parent:WaitForChild("AudioWorld"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))

local player = Players.LocalPlayer
local AUDIO = Config.Audio :: { [string]: any }
local MUSIC = AUDIO.Music
local CHAR = AUDIO.Character
local WORLD = AUDIO.World
local KEEPER = WORLD.Keeper
local CUTSCENE = Config.Anim.Polish.CutsceneAttribute
local ENGINE_PREFIX = "rbxasset://"
local LOOP_ANCHOR = "AudioLoop_"
local BAD_ID = "rbxassetid:" .. "//1" -- answers Failure: a control, never a row
local LEVEL_SLACK = 0.002
local VOLUME_SLACK = 0.01
local LOAD_WAIT = 40
local MEASURE_MAX = 3 -- seconds of a long sound are enough
local MEASURE_LOAD = 15
local MEASURE_QUIET = 0.75 -- seconds of silence after the peak that mean it has ended
local MEASURE_THRESHOLD = 1 -- PlaybackLoudness, of 0-1000: anything above this is signal
local CADENCE_SLACK = 0.35 -- steps counted against the distance walked: the first step's half stride, a turn, a frame
local KEEPER_SLACK = 0.12 -- seconds between a clink and the strike it is for
local LOOP_SLACK_STUDS = 6 -- a loop is looked at between two of the world's evaluations; the player may have moved
local HIT_SLACK_STUDS = 4 -- a hit's sound against where the victim stood when its remote came in
local EDGE_SLACK_PX = 0.5 -- a button flush with the board's edge reads a hair past it in float
local STREAM_ROW = "StepGrass1" -- a step on every Heartbeat, at no volume, near the player
local STREAM_SOURCE = "stepStream"
local STREAM_OFFSET = Vector3.new(4, 0, 0)
local DUCK_REVERSALS = { 0.07, 0.11, 0.13, 0.17, 0.19, 0.23, 0.29, 0.31 } -- seconds into the fade
local LEAK_KEYS = {
	"sounds",
	"voices",
	"longs",
	"fades",
	"watchers",
	"sources",
	"tracked",
	"emitters",
	"arenaConnections",
	"pads",
	"loopSounds",
	"otherDraws",
}
local LEAK_INSTANCE_SLACK = 150 -- the engine's own count moves by itself: billboards, effects, the UI
local PLACED = AUDIO.Limits.PlacedLoops
-- C110's expectations live here (T35), not in the chunk that drives it: what each mark of the world's placed loops
-- wants, { row = { min, max } }; a row a mark does not name may sound any number of times. Cap: exactly
-- Limits.PlacedLoops sound. A Control mark fails on purpose and is kept apart from C110Client's evidence. The cap is
-- proven on slice 5's real fires (fireCap), in the state the game ships in, so no mark forces the generator row on.
type LoopWant = { Rows: { [string]: { number } }, Cap: boolean?, Control: boolean? }
local C110_WANTS: { [string]: LoopWant } = {
	fire = { Rows = { AmbFire = { 1, 1 } } }, -- a few studs from the forge's coals
	portal = { Rows = { AmbPortal = { 1, 1 } } }, -- before the portal; slice 5's braziers stand near it, so fire may sound
	far = { Rows = { AmbPortal = { 0, 0 }, AmbFire = { 0, 0 } } }, -- the far edge of the hub
	farControl = { Rows = { AmbPortal = { 0, 0 }, AmbFire = { 0, 0 } }, Control = true }, -- far, with LoopsAnyDistance
	generatorsNone = {
		Rows = { AmbGenerator = { 0, 0 }, AmbFire = { 0, 0 }, AmbPortal = { 0, 0 } },
	}, -- a BedWars base
	training = { Rows = { AmbGenerator = { 0, 0 } } }, -- inside Training
	rowOn = { Rows = { AmbGenerator = { 0, 0 } }, Control = true }, -- a BedWars base with GeneratorLoops on
	-- Slice 5's real fires: beside a brazier, its Fire attachment tagged by HubWorldFx; then among more braziers than
	-- the cap allows, with the portal in reach, where the nearest Limits.PlacedLoops sound.
	brazier = { Rows = { AmbFire = { 1, PLACED } } },
	fireCap = { Rows = { AmbFire = { PLACED - 1, PLACED }, AmbPortal = { 0, 1 } }, Cap = true },
}
local C110_EVALS: { [string]: { [string]: { number } } } = {
	clinkOffScreen = { KeeperClink = { 4, 7 } }, -- 4.8 s behind the keeper: two cycles of three strikes, one may gap
	pickup = { GeneratorPickup = { 1, 3 } }, -- a pickup from two pads at once: one plays, the rest may gap
}
local C110_REAL = {
	"fire",
	"portal",
	"far",
	"generatorsNone",
	"training",
	"brazier",
	"fireCap",
	"clinkOffScreen",
	"pickup",
	"Clink",
}

local AudioProbe = {}

local marks: { [string]: { [string]: any } } = {}
local loadRun: { [string]: any } = { done = false }
local measure: { [string]: any } = { done = false, rows = {} }
local walkStart: { [string]: any } = {}
local hitRows: { { [string]: any } } = {}
local hitWatch: RBXScriptConnection? = nil
local stepStream: RBXScriptConnection? = nil

local function round(value: number): number
	return math.round(value * 1000) / 1000
end

local function near(a: number, b: number, slack: number): boolean
	return math.abs(a - b) <= slack
end

-- ─── Load ──────────────────────────────────────────────────────────────────

local function runLoad(control: boolean)
	loadRun = { done = false, started = os.clock() }
	local rows: { { Key: string, Id: string } } = {}
	for key, row in AudioMix.AllRows() do
		table.insert(rows, { Key = key, Id = row.Id })
	end
	if control then
		table.insert(rows, { Key = "ControlBadId", Id = BAD_ID })
	end
	local folder = Instance.new("Folder")
	folder.Name = "AudioProbeLoad"
	folder.Parent = SoundService
	local sounds: { [string]: Sound } = {}
	local list: { Instance } = {}
	for _, row in rows do
		local sound = Instance.new("Sound")
		sound.Name = row.Key
		sound.SoundId = row.Id
		sound.Parent = folder
		sounds[row.Key] = sound
		table.insert(list, sound)
	end
	local status: { [string]: string } = {}
	pcall(
		ContentProvider.PreloadAsync,
		ContentProvider,
		list,
		function(id: string, state: Enum.AssetFetchStatus)
			status[id] = state.Name
		end
	)
	local deadline = os.clock() + LOAD_WAIT
	local waiting = true
	while waiting and os.clock() < deadline do
		waiting = false
		for _, sound in sounds do
			if not sound.IsLoaded and status[sound.SoundId] ~= "Failure" then
				waiting = true
			end
		end
		task.wait(0.1)
	end
	local fails: { string } = {}
	local engine: { [string]: any } = {}
	local licensed = 0
	local engineCount = 0
	for _, row in rows do
		local sound = sounds[row.Key]
		local ok = sound.IsLoaded and sound.TimeLength > 0
		if string.sub(row.Id, 1, #ENGINE_PREFIX) == ENGINE_PREFIX then
			engineCount += 1
			engine[row.Key] = { loaded = sound.IsLoaded, seconds = round(sound.TimeLength) }
		else
			licensed += 1
		end
		if not ok then
			table.insert(fails, row.Key .. " did not load: " .. tostring(status[row.Id]))
		end
	end
	folder:Destroy()
	loadRun = {
		done = true,
		rows = #rows,
		licensed = licensed,
		engineCount = engineCount,
		engine = engine,
		fails = fails,
		seconds = os.clock() - (loadRun.started or os.clock()),
	}
end

-- ─── Groups and toggles ────────────────────────────────────────────────────

local function levels(): { [string]: number }
	return AudioMix.Debug().levels
end

local function allSounds(): { Sound }
	local list: { Sound } = {}
	for _, d in SoundService:GetDescendants() do
		if d:IsA("Sound") then
			table.insert(list, d)
		end
	end
	for _, child in workspace.Terrain:GetChildren() do
		if child:IsA("Attachment") then
			for _, d in child:GetChildren() do
				if d:IsA("Sound") then
					table.insert(list, d)
				end
			end
		end
	end
	return list
end

local function runGroups(): { [string]: any }
	local fails: { string } = {}
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local at = if root and root:IsA("BasePart") then root.Position else Vector3.zero
	local tested = 0
	local desired = AudioMusic.Debug().desired
	for key, row in AudioMix.AllRows() do
		if not row.Loop then
			tested += 1
			local handle =
				AudioMix.Play(key, { Source = key, Position = at, Self = true, Scale = 0 })
			if not handle then
				table.insert(fails, key .. " did not start")
			else
				local sound = (handle.Voice :: any).Sound :: Sound
				local group = sound.SoundGroup
				if not group or group.Name ~= row.Group then
					table.insert(fails, key .. " in " .. (if group then group.Name else "no group"))
				end
				AudioMix.Stop(handle, 0)
			end
			task.wait()
		end
	end
	AudioMusic._Want(desired) -- playing Victory and Defeat took the music out
	local total = 0
	for _, sound in allSounds() do
		total += 1
		if not sound.SoundGroup then
			table.insert(fails, sound:GetFullName() .. " has no group")
		end
	end
	return { tested = tested, sounds = total, fails = fails, done = true }
end

local function toggleLabel(name: string): string?
	local hud = player.PlayerGui:FindFirstChild("HubHud")
	local holder = hud and hud:FindFirstChild(AUDIO.Toggles.Name)
	local button = holder and holder:FindFirstChild(name)
	local label = button and button:FindFirstChild("Label", true)
	return if label and label:IsA("TextLabel") then label.Text else nil
end

-- Through a crossfade, a duck and a rest, level by level. The tool's clicks come between two of these.
local function runHold(label: string): { [string]: any }
	local rows = {}
	local function mark(step: string)
		rows[step] = levels()
	end
	mark("start")
	local back = AudioMusic.Debug().desired
	AudioMusic._Want(if back == "Hub" then "Match" else "Hub")
	task.wait(MUSIC.CrossfadeSeconds * 0.5)
	mark("midCross")
	task.wait(MUSIC.CrossfadeSeconds * 0.75)
	mark("afterCross")
	AudioMusic._Want(back)
	task.wait(MUSIC.CrossfadeSeconds + 0.3)
	player:SetAttribute(CUTSCENE, true)
	task.wait(MUSIC.DuckFadeSeconds * 0.5)
	mark("midDuck")
	task.wait(MUSIC.DuckFadeSeconds)
	mark("duck")
	player:SetAttribute(CUTSCENE, false)
	task.wait(MUSIC.DuckFadeSeconds + 0.2)
	mark("afterDuck")
	local ended = AudioMusic._EndCue(0.15)
	task.wait(0.6)
	local rested = AudioMusic.Debug().resting
	mark("rest")
	AudioMusic._EndRest(0.05)
	task.wait(0.4)
	mark("afterRest")
	marks["hold" .. label] = {
		rows = rows,
		ended = ended,
		rested = rested,
		restarted = #AudioMusic.Debug().playing == 1,
		music = toggleLabel("MusicToggle"),
		sound = toggleLabel("SoundToggle"),
	}
	return marks["hold" .. label]
end

local function holdFails(fails: { string }, label: string, wanted: { [string]: number })
	local run = marks["hold" .. label]
	if not run then
		table.insert(fails, label .. ": never run")
		return
	end
	if not run.ended or not run.rested then
		table.insert(fails, label .. ": no rest happened, so this proves nothing")
	end
	for step, row in run.rows do
		for name, level in wanted do
			local actual = row[name]
			if step ~= "midDuck" and step ~= "duck" or name ~= "Music" or level == 0 then
				if not near(actual, level, LEVEL_SLACK) then
					table.insert(
						fails,
						string.format(
							"%s/%s: %s reads %.3f, wants %.3f",
							label,
							step,
							name,
							actual,
							level
						)
					)
				end
			end
		end
	end
end

local function evalToggles(): { [string]: any }
	local fails: { string } = {}
	local g = AUDIO.Groups
	holdFails(fails, "MusicOff", { Music = 0, Ambience = g.Ambience, Sfx = g.Sfx, Ui = g.Ui })
	holdFails(fails, "SoundOff", { Music = g.Music, Ambience = 0, Sfx = 0, Ui = 0 })
	holdFails(fails, "On", { Music = g.Music, Ambience = g.Ambience, Sfx = g.Sfx, Ui = g.Ui })
	local off = marks.holdMusicOff
	if off and off.music ~= AUDIO.Toggles.MusicOff then
		table.insert(fails, "the music button reads " .. tostring(off.music))
	end
	local soundOff = marks.holdSoundOff
	if soundOff and soundOff.sound ~= AUDIO.Toggles.SoundOff then
		table.insert(fails, "the sound button reads " .. tostring(soundOff.sound))
	end
	local on = marks.holdOn
	if on and (on.music ~= AUDIO.Toggles.MusicOn or on.sound ~= AUDIO.Toggles.SoundOn) then
		table.insert(fails, "the buttons read " .. tostring(on.music) .. " " .. tostring(on.sound))
	end
	return { fails = fails, done = true, rows = #fails }
end

-- ─── Music ─────────────────────────────────────────────────────────────────

local function musicRow(): { [string]: any }
	local row = AudioMusic.Debug()
	row.group = levels().Music
	return row
end

-- What should be sounding now. kind: Hub or Match.
local function musicFails(fails: { string }, label: string, kind: string)
	local row = musicRow()
	local wantKey = if kind == "Hub" then MUSIC.Hub else MUSIC.Match
	if #row.playing ~= 1 or row.playing[1] ~= wantKey then
		table.insert(
			fails,
			label .. ": playing " .. table.concat(row.playing, ",") .. ", wants " .. wantKey
		)
	end
	local volume = (AudioMix.Row(wantKey) :: any).Volume
	if not near(row.volumes[wantKey] or 0, volume, VOLUME_SLACK) then
		table.insert(fails, label .. ": volume " .. tostring(row.volumes[wantKey]))
	end
	if not near(row.group, AUDIO.Groups.Music, LEVEL_SLACK) then
		table.insert(fails, label .. ": group " .. tostring(row.group))
	end
	local bedsWanted = if kind == "Hub" then #MUSIC.Beds else 0
	if #row.beds ~= bedsWanted then
		table.insert(fails, label .. ": beds " .. #row.beds)
	end
end

local function runFlips(): { [string]: any }
	local fails: { string } = {}
	local home = AudioMusic.Debug().desired
	local other = if home == "Hub" then "Match" else "Hub"
	for index = 1, 20 do
		AudioMusic._Want(if index % 2 == 1 then other else home)
		task.wait(0.03)
	end
	task.wait(MUSIC.CrossfadeSeconds + 0.5)
	musicFails(fails, "flips", home)
	return { fails = fails, done = true }
end

-- A mode change during a rest: the rest must not start the old track.
local function runRestFlip(): { [string]: any }
	local fails: { string } = {}
	local home = AudioMusic.Debug().desired
	local other = if home == "Hub" then "Match" else "Hub"
	local ended = AudioMusic._EndCue(0.15)
	task.wait(0.6)
	local row = AudioMusic.Debug()
	if not ended or not row.resting then
		table.insert(fails, "no rest happened, so this proves nothing")
	end
	if #row.playing ~= 0 then
		table.insert(fails, "a track plays in the rest: " .. table.concat(row.playing, ","))
	end
	local restLeft = row.restLeft or 0
	if restLeft < MUSIC.RestMin - 1 or restLeft > MUSIC.RestMax then
		table.insert(fails, "the rest is " .. tostring(restLeft))
	end
	AudioMusic._EndRest(0.3)
	AudioMusic._Want(other)
	task.wait(MUSIC.CrossfadeSeconds + 0.6)
	musicFails(fails, "after the flip", other)
	AudioMusic._Want(home)
	task.wait(MUSIC.CrossfadeSeconds + 0.5)
	musicFails(fails, "home again", home)
	-- A plain rest then restarts the same track.
	AudioMusic._EndCue(0.15)
	task.wait(0.6)
	local rested = AudioMusic.Debug().resting
	AudioMusic._EndRest(0.05)
	task.wait(0.4)
	if not rested then
		table.insert(fails, "the second rest did not start")
	end
	musicFails(fails, "after a rest", home)
	return { fails = fails, done = true }
end

local function runDuck(): { [string]: any }
	local fails: { string } = {}
	local wanted = AUDIO.Groups.Music
	player:SetAttribute(CUTSCENE, true)
	task.wait(MUSIC.DuckFadeSeconds + 0.2)
	local ducked = levels().Music
	if not near(ducked, wanted * MUSIC.DuckLevel, LEVEL_SLACK) then
		table.insert(fails, "ducked to " .. ducked)
	end
	player:SetAttribute(CUTSCENE, false)
	task.wait(MUSIC.DuckFadeSeconds + 0.2)
	local back = levels().Music
	if not near(back, wanted, LEVEL_SLACK) then
		table.insert(fails, "restored to " .. back)
	end
	-- Reversed in mid-fade: it lands exactly, or the group is written every frame until the next duck.
	local rests: { number } = {}
	for _, seconds in DUCK_REVERSALS do
		player:SetAttribute(CUTSCENE, true)
		task.wait(seconds)
		player:SetAttribute(CUTSCENE, false)
		task.wait(MUSIC.DuckFadeSeconds + 0.2)
		local rest = AudioMix.Debug().duck
		table.insert(rests, rest)
		if rest ~= 1 then
			table.insert(fails, string.format("reversed at %.2f, it rests at %.17g", seconds, rest))
		end
	end
	return { fails = fails, done = true, ducked = ducked, back = back, rests = rests }
end

-- Victory or Defeat fades the match track, and it stays out until the mode changes.
local function runEndRow(key: string): { [string]: any }
	local fails: { string } = {}
	local before = #AudioMusic.Debug().playing
	if before ~= 1 then
		table.insert(fails, "before: " .. before .. " tracks")
	end
	Sfx.Play(key)
	task.wait(MUSIC.EndFadeSeconds + 0.3)
	local row = AudioMusic.Debug()
	if #row.playing ~= 0 then
		table.insert(fails, key .. " left " .. table.concat(row.playing, ",") .. " playing")
	end
	return { fails = fails, done = true, desired = row.desired }
end

-- ─── Steps ─────────────────────────────────────────────────────────────────

local function rootPart(): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function isStep(key: string): boolean
	return string.sub(key, 1, 4) == "Step"
end

local function familyRows(family: string): { [string]: boolean }
	local set: { [string]: boolean } = {}
	for _, key in CHAR.StepRows[family] do
		set[key] = true
	end
	return set
end

local function walkBegin(label: string)
	AudioMix.Log(true)
	local root = rootPart()
	local position = if root then root.Position else Vector3.zero
	walkStart[label] = { At = os.clock(), Position = { position.X, position.Y, position.Z } }
end

-- A walk's steps, against the family and the distance it covered. stride: the row of StrideStuds it should keep to.
local function walkEnd(label: string, family: string, stride: string): { [string]: any }
	local fails: { string } = {}
	local start = walkStart[label]
	local root = rootPart()
	local here = if root then root.Position else Vector3.zero
	local from = Vector3.new(start.Position[1], start.Position[2], start.Position[3])
	local distance = Vector3.new(here.X - from.X, 0, here.Z - from.Z).Magnitude
	local seconds = os.clock() - start.At
	local allowed = familyRows(family)
	local last: string? = nil
	local steps = 0
	local repeats = 0
	local wrong: { [string]: number } = {}
	local spaces: { [string]: number } = {}
	local keys: { [string]: number } = {}
	for _, row in AudioMix.Log() do
		if isStep(row.Key) and row.What ~= "gapped" and row.Source == player.Name then
			steps += 1
			keys[row.Key] = (keys[row.Key] or 0) + 1
			spaces[row.What] = (spaces[row.What] or 0) + 1
			if not allowed[row.Key] then
				wrong[row.Key] = (wrong[row.Key] or 0) + 1
			end
			if row.Key == last then
				repeats += 1
			end
			last = row.Key
		end
	end
	local expected = distance / CHAR.StrideStuds[stride]
	if distance < 10 then
		table.insert(fails, label .. ": only walked " .. round(distance))
	end
	if next(wrong) then
		table.insert(fails, label .. ": a wrong family: " .. HttpService:JSONEncode(wrong))
	end
	if repeats > 0 then
		table.insert(fails, label .. ": the same row twice running, " .. repeats .. " times")
	end
	if math.abs(steps - expected) > math.max(2, expected * CADENCE_SLACK) then
		table.insert(
			fails,
			string.format(
				"%s: %d steps over %.1f studs, wants about %.1f",
				label,
				steps,
				distance,
				expected
			)
		)
	end
	if spaces["3D"] then
		table.insert(fails, label .. ": own steps played 3D")
	end
	local out = {
		fails = fails,
		steps = steps,
		distance = round(distance),
		seconds = round(seconds),
		expected = round(expected),
		perSecond = round(steps / math.max(seconds, 0.01)),
		keys = keys,
	}
	marks["walk" .. label] = out
	return out
end

local function airEval(label: string): { [string]: any }
	local fails: { string } = {}
	local jumpAt: number? = nil
	local landAt: number? = nil
	local inAir = 0
	local jumps = 0
	for _, row in AudioMix.Log() do
		if row.Source == player.Name then
			if row.Key == "Jump" and row.What ~= "gapped" then
				jumps += 1
				jumpAt = jumpAt or row.At
			elseif (row.Key == "LandSoft" or row.Key == "LandHard") and row.What ~= "gapped" then
				landAt = landAt or row.At
			end
		end
	end
	if not jumpAt or not landAt then
		table.insert(fails, label .. ": no jump and landing in the log")
	else
		for _, row in AudioMix.Log() do
			if
				isStep(row.Key)
				and row.Source == player.Name
				and row.At > jumpAt
				and row.At < landAt
			then
				inAir += 1
			end
		end
		if inAir > 0 then
			table.insert(fails, label .. ": " .. inAir .. " steps in the air")
		end
	end
	if jumps ~= 1 then
		table.insert(fails, label .. ": " .. jumps .. " jump sounds")
	end
	return {
		fails = fails,
		jumps = jumps,
		inAir = inAir,
		air = if jumpAt and landAt then round(landAt - jumpAt) else nil,
	}
end

local function engineEval(wantSilent: boolean): { [string]: any }
	local fails: { string } = {}
	local debug = AudioCharacters.Debug()
	local anyPlaying = false
	for name, row in debug.engine do
		if row.playing and row.volume > 0 then
			anyPlaying = true
			if wantSilent then
				table.insert(fails, name .. " plays, loudness " .. round(row.loudness))
			end
		end
	end
	if not wantSilent and not anyPlaying then
		table.insert(fails, "the engine's sounds did not play")
	end
	return {
		fails = fails,
		engine = debug.engine,
		script = debug.engineScript,
		found = debug.engineFound,
	}
end

-- ─── World ─────────────────────────────────────────────────────────────────

local function keeperModel(): Model?
	for _, model in CollectionService:GetTagged(Config.Character.Rig.Tag) do
		if model:IsA("Model") and model:GetAttribute(KEEPER.IdleAttribute) == KEEPER.Clip then
			return model
		end
	end
	return nil
end

-- Clinks in the log against the keeper's own clip clock. The check stands the player in earshot, and it is on screen.
local function clinkEval(
	startedAt: number,
	stopAt: number,
	strikeTimes: { { [string]: number } }
): { [string]: any }
	local fails: { string } = {}
	local clinks = 0
	for _, row in AudioMix.Log() do
		if
			row.Key == KEEPER.Row
			and row.What == "3D"
			and row.At >= startedAt
			and row.At <= stopAt
		then
			clinks += 1
		end
	end
	local matched = 0
	for _, seen in strikeTimes do
		local best = math.huge
		for _, strike in KEEPER.Strikes do
			local d = math.abs(seen.time - strike.At)
			d = math.min(d, KEEPER.Length - d)
			best = math.min(best, d)
		end
		if best <= KEEPER_SLACK then
			matched += 1
		else
			table.insert(fails, "a clink at clip time " .. round(seen.time))
		end
	end
	if clinks == 0 then
		table.insert(fails, "no clink")
	end
	return { fails = fails, clinks = clinks, matched = matched }
end

local function watchClinks(animation: any, seconds: number): { [string]: any }
	local model = keeperModel()
	local times: { { [string]: number } } = {}
	if not model then
		return { fails = { "no keeper with the hammer clip" } }
	end
	local before = #AudioMix.Log()
	local seenCount = before
	local started = os.clock()
	local stopAt = started + seconds
	local stale = 0
	while os.clock() < stopAt do
		RunService.Heartbeat:Wait()
		local log = AudioMix.Log()
		if #log < seenCount then
			seenCount = 0
		end
		for index = seenCount + 1, #log do
			local row = log[index]
			if row.Key == KEEPER.Row and row.What == "3D" then
				local _, time, updatedAt = animation.BaseClip(model)
				if os.clock() - updatedAt <= KEEPER.StaleSeconds then
					table.insert(times, { time = time or 0 })
				else
					stale += 1
				end
			end
		end
		seenCount = #log
	end
	local out = clinkEval(started, stopAt, times)
	out.stale = stale
	return out
end

-- ─── A hit's payload ───────────────────────────────────────────────────────

local function hitWatchStart()
	table.clear(hitRows)
	if hitWatch then
		return
	end
	hitWatch = Net.Get("Combat_Hit").OnClientEvent
		:Connect(function(victim: any, kind: any, armoured: any, attacker: any)
			local root = if typeof(victim) == "Instance"
				then victim:FindFirstChild("HumanoidRootPart")
				else nil
			table.insert(hitRows, {
				victim = if typeof(victim) == "Instance" then victim.Name else "?",
				kind = kind,
				armoured = armoured,
				attacker = if typeof(attacker) == "Instance" then attacker.Name else nil,
				own = attacker ~= nil and attacker == player.Character,
				distance = if root and root:IsA("BasePart")
					then (root.Position - AudioMix.Listener()).Magnitude
					else nil,
			})
		end)
end

-- What came in against what played. want: attacker ("own" or "nil"), space ("2D" or "3D"), source ("own" or "victim"),
-- min, the fewest hits that make the reading mean anything.
local function hitEval(label: string, want: { [string]: any }): { [string]: any }
	local fails: { string } = {}
	local keys: { [string]: boolean } = {}
	for _, key in AUDIO.Combat.HitRows do
		keys[key] = true
	end
	local played: { { [string]: any } } = {}
	local gapped = 0
	for _, row in AudioMix.Log() do
		if keys[row.Key] then
			if row.What == "gapped" then
				gapped += 1
			elseif row.What == "2D" or row.What == "3D" then
				table.insert(played, row)
			end
		end
	end
	local function fail(text: string)
		table.insert(fails, label .. ": " .. text)
	end
	if #hitRows < (want.min or 1) then
		fail(#hitRows .. " hits came in")
	end
	if #played ~= #hitRows then
		fail(#hitRows .. " hits came in and " .. #played .. " sounds played")
	end
	if gapped > 0 then
		fail(gapped .. " gapped")
	end
	for index, hit in hitRows do
		if want.attacker == "own" and not hit.own then
			fail("attacker " .. tostring(hit.attacker) .. ", wants this client's own")
		elseif want.attacker == "nil" and hit.attacker ~= nil then
			fail("attacker " .. tostring(hit.attacker) .. " was sent")
		end
		local row = played[index]
		if row then
			if want.space and row.What ~= want.space then
				fail(row.Key .. " played " .. row.What)
			end
			if want.source == "own" and row.Source ~= player.Name then
				fail("counted its gap by " .. tostring(row.Source))
			elseif want.source == "victim" and row.Source ~= hit.victim then
				fail("counted its gap by " .. tostring(row.Source) .. ", not " .. hit.victim)
			end
			if
				row.What == "3D"
				and hit.distance
				and row.Distance
				and math.abs(row.Distance - hit.distance) > HIT_SLACK_STUDS
			then
				fail(
					string.format(
						"sounded %.1f away, the victim was %.1f",
						row.Distance,
						hit.distance
					)
				)
			end
		end
	end
	return { fails = fails, hits = #hitRows, played = #played, rows = hitRows }
end

-- ─── The measure ───────────────────────────────────────────────────────────

local function measureOne(key: string, index: number, id: string): { [string]: any }
	local row = AudioMix.Row(key) :: any
	local out: { [string]: any } = { key = key, index = index, id = id, gap = row and row.Gap or 0 }
	local sound = AudioMix.NewLong(key, AudioMix.VoiceFolder(), id)
	sound.Name = "Measure_" .. key
	sound.Looped = false
	pcall(ContentProvider.PreloadAsync, ContentProvider, { sound })
	local deadline = os.clock() + MEASURE_LOAD
	while not sound.IsLoaded and os.clock() < deadline do
		task.wait(0.05)
	end
	out.loaded = sound.IsLoaded
	out.length = round(sound.TimeLength)
	if not sound.IsLoaded then
		sound:Destroy()
		return out
	end
	local speed = sound.PlaybackSpeed
	local stopAfter = row and row.StopAfter
	local maxSeconds = math.min(sound.TimeLength / speed + MEASURE_QUIET, MEASURE_MAX)
	sound:Play()
	local started = os.clock()
	local peak, onset, lastSignal = 0, nil, nil
	local peakAt = 0
	local samples = 0
	local connection = RunService.RenderStepped:Connect(function()
		local loud = sound.PlaybackLoudness
		samples += 1
		local t = os.clock() - started
		if loud > peak then
			peak, peakAt = loud, t
		end
		if loud > MEASURE_THRESHOLD then
			onset = onset or t
			lastSignal = t
		end
	end)
	while os.clock() - started < maxSeconds do
		if lastSignal and os.clock() - started - lastSignal > MEASURE_QUIET then
			break
		end
		task.wait()
	end
	connection:Disconnect()
	sound:Destroy()
	out.samples = samples
	out.peak = round(peak)
	out.peakAt = round(peakAt)
	out.onset = if onset then round(onset) else nil
	out.fall = if lastSignal then round(lastSignal) else nil
	out.stopAfter = stopAfter
	out.volume = row and row.Volume
	out.speed = speed
	return out
end

local function runMeasure(fromIndex: number)
	measure = { done = false, rows = {}, started = os.clock() }
	local items: { { Key: string, Index: number, Id: string } } = {}
	for _, section in AudioAlternates.Sections do
		for _, key in section.Rows do
			local row = AudioMix.Row(key) :: any
			table.insert(items, { Key = key, Index = 0, Id = row.Id })
			for index, alt in AudioAlternates.Rows[key].Alts do
				table.insert(items, { Key = key, Index = index, Id = alt.Id })
			end
		end
	end
	measure.total = #items
	-- Controls: a bad id reads nothing, a known full-volume sound reads high. They sit outside the row list.
	local bad = measureOne("UiHover", -1, BAD_ID)
	bad.control = "bad id"
	measure.controlBad = bad
	local loud = measureOne("Victory", -2, (AudioMix.Row("Victory") :: any).Id)
	loud.control = "Victory row"
	measure.controlLoud = loud
	for at = fromIndex, #items do
		local item = items[at]
		table.insert(measure.rows, measureOne(item.Key, item.Index, item.Id))
		measure.at = at
	end
	measure.done = true
end

-- ─── Limits ────────────────────────────────────────────────────────────────

local FLOOD_STEPS = 30
local FLOOD_THREE_D = 40
local FLOOD_TWO_D = {
	"BuyGold",
	"LevelUp",
	"RevealRare",
	"RevealEpic",
	"MatchFound",
	"Kill",
	"BedBroken",
	"Play",
	"CountGo",
	"CountTick",
}
local FLOOD_ROW = "BlockBreakStone" -- a 3D row over a second long, in earshot
local FAR_STUDS = 500

local function runFlood(kind: string): { [string]: any }
	local fails: { string } = {}
	local out: { [string]: any } = { kind = kind }
	local listener = AudioMix.Listener()
	if kind == "steps" then
		-- From the farthest in, so a nearer one must take a farther one's voice.
		for index = FLOOD_STEPS, 1, -1 do
			AudioMix.Play("StepGrass1", {
				Source = "flood" .. index,
				Position = listener + Vector3.new(index, 0, 0),
				Scale = 0,
			})
		end
		local kept = 0
		local farthest = 0
		for _, voice in AudioMix.Voices() do
			if voice.step then
				kept += 1
				farthest = math.max(farthest, voice.distance or 0)
			end
		end
		out.kept, out.farthest = kept, round(farthest)
		if kept > AUDIO.Limits.StepVoices then
			table.insert(fails, kept .. " step voices at once")
		end
		if farthest > AUDIO.Limits.StepVoices + 1 then
			table.insert(fails, "a voice at " .. round(farthest) .. " kept over a nearer one")
		end
	elseif kind == "cap" then
		for _, key in FLOOD_TWO_D do
			AudioMix.Play(key, { Scale = 0 })
		end
		for index = 1, FLOOD_THREE_D do
			AudioMix.Play(FLOOD_ROW, {
				Source = "flood" .. index,
				Position = listener + Vector3.new(index % 30, 0, 0),
				Scale = 0,
			})
		end
		local active = AudioMix.Debug().active
		out.active = active
		if active > AUDIO.Limits.MaxVoices then
			table.insert(fails, active .. " voices at once")
		end
	elseif kind == "far" then
		local started = AudioMix.Play("StepGrass1", {
			Source = "floodFar",
			Position = listener + Vector3.new(FAR_STUDS, 0, 0),
			Scale = 0,
		})
		out.started = started ~= nil
		if started then
			table.insert(fails, "a row past its RollMax started")
		end
	elseif kind == "gap" then
		local first =
			AudioMix.Play("HitFist", { Source = "floodGap", Position = listener, Scale = 0 })
		local second =
			AudioMix.Play("HitFist", { Source = "floodGap", Position = listener, Scale = 0 })
		local other =
			AudioMix.Play("HitFist", { Source = "floodOther", Position = listener, Scale = 0 })
		out.first, out.second, out.other = first ~= nil, second ~= nil, other ~= nil
		if not first or second or not other then
			table.insert(
				fails,
				"gap: "
					.. tostring(first ~= nil)
					.. tostring(second ~= nil)
					.. tostring(other ~= nil)
			)
		end
	end
	out.fails = fails
	marks["evalFlood" .. kind] = out
	return out
end

-- ─── The board ─────────────────────────────────────────────────────────────

local function boardApi(): any
	return require(script.Parent:WaitForChild("SoundBoard"))
end

local function boardKeys(): { string }
	local keys: { string } = {}
	for _, section in AudioAlternates.Sections do
		for _, key in section.Rows do
			table.insert(keys, key)
		end
	end
	local moments: { string } = {}
	for key in AudioMix.AllRows() do
		if not AudioAlternates.Rows[key] then
			table.insert(moments, key)
		end
	end
	table.sort(moments)
	for _, key in moments do
		table.insert(keys, key)
	end
	return keys
end

-- The board's buttons wholly in view at this scroll, for the tool to click.
local function boardScreen(canvasY: number): { [string]: any }
	local board = boardApi()
	local first = board.Button("MusicHub", 0)
	local page = first and first:FindFirstAncestorWhichIsA("ScrollingFrame")
	if not page then
		return { error = "the board is not built" }
	end
	page.CanvasPosition = Vector2.new(0, canvasY)
	task.wait(0.15)
	local top = page.AbsolutePosition.Y
	local bottom = top + page.AbsoluteWindowSize.Y
	local screen = page:FindFirstAncestorWhichIsA("ScreenGui")
	local inset = if screen and screen.IgnoreGuiInset
		then game:GetService("GuiService"):GetGuiInset().Y
		else 0
	local list = {}
	local small = 0
	for _, key in boardKeys() do
		local index = 0
		while true do
			local button = board.Button(key, index)
			if not button then
				break
			end
			local y = button.AbsolutePosition.Y
			if y >= top - EDGE_SLACK_PX and y + button.AbsoluteSize.Y <= bottom + EDGE_SLACK_PX then
				table.insert(list, {
					key = key,
					index = index,
					x = math.floor(button.AbsolutePosition.X + button.AbsoluteSize.X / 2),
					y = math.floor(y + button.AbsoluteSize.Y / 2 - inset),
				})
				if button.AbsoluteSize.Y < 44 or button.AbsoluteSize.X < 44 then
					small += 1
				end
			end
			index += 1
		end
	end
	return {
		buttons = list,
		small = small,
		canvas = page.CanvasPosition.Y,
		window = page.AbsoluteWindowSize.Y,
		height = page.AbsoluteCanvasSize.Y,
	}
end

local function boardEval(): { [string]: any }
	local fails: { string } = {}
	local board = boardApi()
	local seen: { [string]: boolean } = {}
	local rows = 0
	for _, press in board.PressLog() do
		rows += 1
		seen[press.key .. "#" .. press.index] = true
		local row = AudioMix.Row(press.key) :: any
		local note = AudioAlternates.Rows[press.key]
		local alt = if press.index > 0 and note then note.Alts[press.index] else nil
		local wanted = if alt then alt.Id else row.Id
		if press.id ~= wanted then
			table.insert(fails, press.key .. " A" .. press.index .. " played " .. press.id)
		end
		if press.group ~= row.Group then
			table.insert(fails, press.key .. " in " .. press.group)
		end
		if
			math.abs(press.volume - row.Volume) > 0.001
			or math.abs(press.speed - row.Speed) > 0.001
		then
			table.insert(fails, press.key .. " at the wrong level")
		end
		if not press.playing then
			table.insert(fails, press.key .. " A" .. press.index .. " did not play")
		end
	end
	local total = 0
	for _, key in boardKeys() do
		local index = 0
		while board.Button(key, index) do
			total += 1
			if not seen[key .. "#" .. index] then
				table.insert(fails, "never pressed: " .. key .. " #" .. index)
			end
			index += 1
		end
	end
	return { fails = fails, done = true, presses = rows, buttons = total }
end

-- ─── Cost and leaks ────────────────────────────────────────────────────────

local function counts(): { [string]: any }
	local sounds = 0
	for _, _sound in allSounds() do
		sounds += 1
	end
	local mix = AudioMix.Debug()
	local world = AudioWorld.Debug()
	local tracked = 0
	for _ in AudioCharacters.List() do
		tracked += 1
	end
	return {
		sounds = sounds,
		voices = mix.active,
		longs = mix.longs,
		fades = mix.fades,
		watchers = mix.watchers,
		sources = mix.gapSources,
		tracked = tracked,
		emitters = world.emitters,
		arenaConnections = world.arenas,
		pads = world.pads,
		loopSounds = world.loopSounds,
		otherDraws = AudioCombat.Debug().otherDraws,
		instances = game:GetService("Stats").InstanceCount,
	}
end

-- Milliseconds a frame over a stretch: the whole of Heartbeat, the whole frame, and the audio's own bodies.
local function frameCost(seconds: number): { [string]: any }
	local stats = game:GetService("Stats")
	AudioMix.Costs(true)
	local heartbeat, frame, count = 0, 0, 0
	local stopAt = os.clock() + seconds
	while os.clock() < stopAt do
		RunService.Heartbeat:Wait()
		heartbeat += stats.HeartbeatTime
		frame += stats.FrameTime
		count += 1
	end
	local costs = AudioMix.Costs(true)
	return {
		frames = count,
		heartbeatMs = round(heartbeat / math.max(count, 1) * 1000),
		frameMs = round(frame / math.max(count, 1) * 1000),
		audioMs = round(costs.total or 0),
		costs = costs,
	}
end

-- ─── Run ───────────────────────────────────────────────────────────────────

local animationApi: any = nil

-- Rows of the log against wants, { key = { min, max } }: what each played and what was gapped.
local function evalLog(name: string, wants: { [string]: { number } }): { [string]: any }
	local fails: { string } = {}
	local have: { [string]: number } = {}
	local gapped: { [string]: number } = {}
	for _, row in AudioMix.Log() do
		if row.What == "2D" or row.What == "3D" then
			have[row.Key] = (have[row.Key] or 0) + 1
		elseif row.What == "gapped" then
			gapped[row.Key] = (gapped[row.Key] or 0) + 1
		end
	end
	for key, range in wants do
		local count = have[key] or 0
		if count < range[1] or count > range[2] then
			table.insert(
				fails,
				string.format("%s: %s played %d, wants %d-%d", name, key, count, range[1], range[2])
			)
		end
	end
	return { fails = fails, have = have, gapped = gapped }
end

-- The sources AudioWorld could give a placed loop from here: every tagged fire and the portal face inside its row's
-- RollMax. Counted apart from AudioWorld, the way it finds them. A hub-only measure: generator pads are not counted.
local function loopSourcesInReach(): number
	local fireRow, portalRow = "AmbFire", "AmbPortal"
	local listener = AudioMix.Listener()
	local count = 0
	local function consider(source: Instance, rowName: string)
		local row = AudioMix.Row(rowName) :: any
		local position: Vector3? = if source:IsA("Attachment")
			then source.WorldPosition
			elseif source:IsA("BasePart") then source.Position
			elseif source:IsA("Model") then source:GetPivot().Position
			else nil
		if position and (position - listener).Magnitude <= (row.RollMax or math.huge) then
			count += 1
		end
	end
	for _, source in CollectionService:GetTagged(WORLD.FireTag) do
		consider(source, fireRow)
	end
	local map = workspace:FindFirstChild(WORLD.MapName)
	for _, d in if map then map:GetDescendants() else {} do
		if d.Name == WORLD.PortalFace and d:IsA("BasePart") then
			consider(d, portalRow)
		end
	end
	return count
end

-- ─── C153 (R2-S10-FEEL) ────────────────────────────────────────────────────

-- C153 Rows' wants (ui/audio-kit-wear.json; W0's and 2a's lengths): each row's group, space and the length its heard
-- length is judged against (nil: a loop, exempt). A carried room row is judged only while Config files it.
-- FEEL fix round 1 (Game Master, from experience-designer-feel-f3.md): Layered rows are not judged on onset, because
-- another row answers the press in the same frame (Wear behind Equip); their loudness still is. Loop rows are judged
-- on their Loop flag and length (loaded, TimeLength above 0) only: no heard length, onset or loudness.
type FeelWant = {
	Key: string,
	Group: string,
	Space: string,
	Target: number?,
	Carried: boolean,
	Layered: boolean?,
	Loop: boolean?,
}
local C153_ROWS: { FeelWant } = {
	{ Key = "WearCloth", Group = "Ui", Space = "2D", Target = 0.3, Carried = false },
	{ Key = "WearMetal", Group = "Ui", Space = "2D", Target = 0.25, Carried = false },
	{ Key = "WearRare", Group = "Ui", Space = "2D", Target = 0.5, Carried = false },
	{ Key = "CapeFlap", Group = "Sfx", Space = "3D", Target = 0.3, Carried = false },
	{ Key = "WardrobeOpen", Group = "Ui", Space = "2D", Target = 0.6, Carried = true },
	{ Key = "WardrobeClose", Group = "Ui", Space = "2D", Target = 0.3, Carried = true },
	{ Key = "TryOn", Group = "Ui", Space = "2D", Target = 0.4, Carried = true },
	{ Key = "Wear", Group = "Ui", Space = "2D", Target = 0.5, Carried = true, Layered = true },
	{ Key = "TakeOff", Group = "Ui", Space = "2D", Target = 0.25, Carried = true },
	{ Key = "TurnTick", Group = "Ui", Space = "2D", Target = 0.1, Carried = true },
	{ Key = "Swish", Group = "Ui", Space = "2D", Target = 0.3, Carried = true },
	{
		Key = "RoomTone",
		Group = "Ambience",
		Space = "2D",
		Target = nil,
		Carried = true,
		Loop = true,
	},
}
local C153_HEARD_LOW, C153_HEARD_HIGH = 0.5, 1.6 -- heard / target
local C153_ONSET = 0.08 -- seconds to the first signal
local C153_LOUD = 10 -- peak x Volume
local C153_CONTROL_KEY = "ControlBadId"

local feelRows: { [string]: any } = { done = false }
local flapArmedAt: number? = nil

local function runFeelRows()
	feelRows = { done = false, started = os.clock() }
	local entries: { { Want: FeelWant, Row: any } } = {}
	for _, want in C153_ROWS do
		local row = AudioMix.Row(want.Key)
		if row or not want.Carried then
			table.insert(entries, { Want = want, Row = row })
		end
	end
	-- Parented, as MeasureStart's are: an unparented Sound reads Success for any id and never loads (A2 issue #1).
	local folder = Instance.new("Folder")
	folder.Name = "AudioProbeFeel"
	folder.Parent = SoundService
	local sounds: { [string]: Sound } = {}
	local list: { Instance } = {}
	local function addSound(key: string, id: string)
		local sound = Instance.new("Sound")
		sound.Name = key
		sound.SoundId = id
		sound.Volume = 0
		sound.Parent = folder
		sounds[key] = sound
		table.insert(list, sound)
	end
	for _, entry in entries do
		if entry.Row then
			addSound(entry.Want.Key, entry.Row.Id)
		end
	end
	addSound(C153_CONTROL_KEY, BAD_ID)
	local status: { [string]: string } = {}
	pcall(
		ContentProvider.PreloadAsync,
		ContentProvider,
		list,
		function(id: string, state: Enum.AssetFetchStatus)
			status[id] = state.Name
		end
	)
	local deadline = os.clock() + LOAD_WAIT
	local waiting = true
	while waiting and os.clock() < deadline do
		waiting = false
		for _, sound in sounds do
			if not sound.IsLoaded and status[sound.SoundId] ~= "Failure" then
				waiting = true
			end
		end
		task.wait(0.1)
	end
	local controlSound = sounds[C153_CONTROL_KEY]
	local control = {
		loaded = controlSound.IsLoaded and controlSound.TimeLength > 0,
		status = status[BAD_ID],
	}
	local loaded: { [string]: { IsLoaded: boolean, Seconds: number } } = {}
	for key, sound in sounds do
		loaded[key] =
			{ IsLoaded = sound.IsLoaded and sound.TimeLength > 0, Seconds = sound.TimeLength }
	end
	folder:Destroy()
	local rows: { [string]: any } = {}
	local fails: { string } = {}
	for _, entry in entries do
		local want, row = entry.Want, entry.Row
		local key = want.Key
		local out: { [string]: any } = { carried = want.Carried, filed = row ~= nil }
		rows[key] = out
		if not row then
			table.insert(fails, key .. " has no row")
			continue
		end
		local load = loaded[key]
		out.group, out.space, out.id = row.Group, row.Space, row.Id
		out.loaded = load.IsLoaded
		out.status = status[row.Id]
		out.seconds = round(load.Seconds)
		if row.Group ~= want.Group or row.Space ~= want.Space then
			table.insert(fails, key .. " group or space")
		end
		if not load.IsLoaded then
			table.insert(fails, key .. " did not load")
			continue
		end
		if want.Loop then
			-- Fix round 1: a loop is judged on its Loop flag and its length (loaded above) only.
			out.loop = row.Loop == true
			if row.Loop ~= true then
				table.insert(fails, key .. " not looped")
			end
			continue
		end
		if want.Target and not row.Loop then
			local heard = math.min(load.Seconds / row.Speed, row.StopAfter or math.huge)
			out.heard = round(heard)
			out.ratio = round(heard / want.Target)
			if out.ratio < C153_HEARD_LOW or out.ratio > C153_HEARD_HIGH then
				table.insert(fails, key .. " heard length")
			end
		end
		local measured = measureOne(key, 0, row.Id)
		out.onset, out.peak, out.volume = measured.onset, measured.peak, row.Volume
		out.loudness = if measured.peak then round(measured.peak * row.Volume) else nil
		-- Fix round 1: a Layered row's onset is recorded, not judged.
		out.onsetJudged = want.Layered ~= true
		if out.onsetJudged and (not measured.onset or measured.onset > C153_ONSET) then
			table.insert(fails, key .. " onset")
		end
		if not out.loudness or out.loudness < C153_LOUD then
			table.insert(fails, key .. " quiet")
		end
	end
	feelRows = {
		done = true,
		ok = #fails == 0,
		why = if #fails > 0 then table.concat(fails, ", ") else nil,
		control = { failed = not control.loaded, loaded = control.loaded, status = control.status },
		real = { rows = rows, judged = #entries },
		seconds = round(os.clock() - (feelRows.started or os.clock())),
	}
end

-- A scratch rig wearing a Cosmetic_Cape of one kind: a kit Model with a KitKey, a Model with none, or a Part.
local function capeFixture(kind: string): Model
	local rig = Instance.new("Model")
	rig.Name = "AudioProbeCapeRig"
	local cape: Instance = if kind == "part" then Instance.new("Part") else Instance.new("Model")
	cape.Name = Theme.Wardrobe.Wear.CapeName
	if kind == "kit" then
		cape:SetAttribute(Theme.KitArt.Attributes.Key, "Cape_Starfall")
	end
	cape.Parent = rig
	return rig
end

local function runC153Flap(): { [string]: any }
	local due = AudioCharacters.FlapDue
	-- The control first: every sprint flaps, kit cape or not.
	AudioMix._Break("FlapEverySprint", true)
	local controlNoCape = due(false, true, false, false)
	AudioMix._Break("FlapEverySprint", false)
	local kit, keyless, part = capeFixture("kit"), capeFixture("keyless"), capeFixture("part")
	local capes = {
		kit = AudioCharacters.KitCape(kit),
		keyless = AudioCharacters.KitCape(keyless),
		part = AudioCharacters.KitCape(part),
	}
	for _, rig in { kit, keyless, part } do
		rig:Destroy()
	end
	local fixtures = {
		rising = due(false, true, true, false),
		held = due(true, true, true, false),
		noCape = due(false, true, false, false),
		voxelCape = due(false, true, capes.keyless, false),
		quiet = due(false, true, true, true),
	}
	KitAssets._SetEnabled(false)
	local kitOff = due(false, true, true, false)
	KitAssets._SetEnabled(nil)
	local character = player.Character
	local started, gapped = 0, 0
	local whats: { [string]: number } = {}
	for _, entry in AudioMix.Log() do
		if
			entry.Key == CHAR.FlapRow
			and flapArmedAt ~= nil
			and entry.At >= flapArmedAt
			and character ~= nil
			and entry.Source == character.Name
		then
			whats[entry.What] = (whats[entry.What] or 0) + 1
			if entry.What == "2D" then
				started += 1 -- own, and Self2D: the local player's flap plays 2D
			elseif entry.What == "gapped" then
				gapped += 1
			end
		end
	end
	local pure = fixtures.rising
		and not fixtures.held
		and not fixtures.noCape
		and not fixtures.voxelCape
		and not fixtures.quiet
		and not kitOff
		and capes.kit
		and not capes.keyless
		and not capes.part
	return {
		ok = pure and flapArmedAt ~= nil and started == 2,
		why = if flapArmedAt == nil then "run C153FlapArm before the sprints" else nil,
		control = { failed = controlNoCape == true, noCape = controlNoCape },
		real = {
			fixtures = fixtures,
			kitOff = kitOff,
			capes = capes,
			live = started,
			gapped = gapped,
			whats = whats,
			armed = flapArmedAt ~= nil,
		},
	}
end

local function run(id: unknown, a: any?, b: any?): string
	local out: { [string]: any }
	if id == "Log" then
		out = { rows = AudioMix.Log(a == true) }
	elseif id == "LogKeys" then
		-- What played, by row, since the log was last cleared.
		local keys: { [string]: { [string]: number } } = {}
		for _, row in AudioMix.Log(a == true) do
			local entry = keys[row.Key]
			if not entry then
				entry = {}
				keys[row.Key] = entry
			end
			entry[row.What] = (entry[row.What] or 0) + 1
		end
		out = { keys = keys }
	elseif id == "Mix" then
		out = AudioMix.Debug()
	elseif id == "Music" then
		out = musicRow()
	elseif id == "Chars" then
		out = AudioCharacters.Debug()
	elseif id == "World" then
		out = AudioWorld.Debug()
	elseif id == "Combat" then
		out = AudioCombat.Debug()
	elseif id == "Blocks" then
		out = AudioBlocks.Debug()
	elseif id == "Board" then
		out = require(script.Parent:WaitForChild("SoundBoard")).Debug()
	elseif id == "Break" then
		AudioMix._Break(a, b == true)
		out = {}
	elseif id == "Want" then
		AudioMusic._Want(a)
		out = {}
	elseif id == "EndCue" then
		out = { ok = AudioMusic._EndCue(a or 0.15) }
	elseif id == "EndRest" then
		out = { ok = AudioMusic._EndRest(a or 0.05) }
	elseif id == "Engine" then
		AudioCharacters._EngineOn(a == true)
		out = {}
	elseif id == "HearParts" then
		AudioBlocks._HearParts(a == true)
		out = {}
	elseif id == "Sfx" then
		Sfx.Play(a)
		out = {}
	elseif id == "Play" then
		local root = rootPart()
		out = {
			started = AudioMix.Play(a, {
				Source = b or a,
				Position = if root then root.Position else nil,
			}) ~= nil,
		}
	elseif id == "Costs" then
		out = AudioMix.Costs(a == true)
	elseif id == "Pause" then
		AudioMix._SetPaused(a == true)
		out = {}
	elseif id == "Counts" then
		out = counts()
	elseif id == "At" then
		-- A button's tool coordinates: a is a gui's name under PlayerGui, b the button's name.
		local gui = player.PlayerGui:FindFirstChild(a)
		local button = gui and gui:FindFirstChild(b, true)
		out = {}
		if button and button:IsA("GuiObject") then
			local screen = button:FindFirstAncestorWhichIsA("ScreenGui")
			local inset = if screen and screen.IgnoreGuiInset
				then game:GetService("GuiService"):GetGuiInset().Y
				else 0
			local centre = button.AbsolutePosition + button.AbsoluteSize / 2
			out.x = math.floor(centre.X)
			out.y = math.floor(centre.Y - inset)
			out.visible = button.Visible
			out.size = { button.AbsoluteSize.X, button.AbsoluteSize.Y }
		end
	elseif id == "Aim" then
		-- The camera looks at this world point: a is { x, y, z }.
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, Vector3.new(a[1], a[2], a[3]))
		task.wait(0.15)
		out = {}
	elseif id == "ScreenOf" then
		local point = workspace.CurrentCamera:WorldToScreenPoint(Vector3.new(a[1], a[2], a[3]))
		out = { x = math.floor(point.X), y = math.floor(point.Y), front = point.Z > 0 }
	elseif id == "Voices" then
		out = { rows = AudioMix.Voices() }
	elseif id == "VoiceFails" then
		-- A row that must not be sounding now: a is the mark's name, b the row.
		local fails: { string } = {}
		for _, voice in AudioMix.Voices() do
			if voice.key == b then
				table.insert(fails, tostring(a) .. ": " .. b .. " still sounds")
			end
		end
		marks["eval" .. tostring(a)] = { fails = fails }
		out = marks["eval" .. tostring(a)]
	elseif id == "Flood" then
		out = runFlood(a)
	elseif id == "Clear" then
		AudioMix.Log(true)
		out = {}
	elseif id == "BoardScreen" then
		out = boardScreen(a or 0)
	elseif id == "BoardPressClear" then
		boardApi().PressLog(true)
		out = {}
	elseif id == "BoardStop" then
		boardApi().StopAll()
		out = {}
	elseif id == "C111Client" then
		out = boardEval()
	elseif id == "FrameCost" then
		out = frameCost(a or 5)
	elseif id == "C104Start" then
		loadRun = { done = false }
		task.spawn(runLoad, a == true)
		out = {}
	elseif id == "C104Client" then
		out = loadRun
	elseif id == "C105Groups" then
		out = runGroups()
	elseif id == "C105Hold" then
		out = runHold(a)
	elseif id == "C105Client" then
		out = evalToggles()
		out.groups = marks.groups
	elseif id == "C106Row" then
		local fails: { string } = {}
		musicFails(fails, a, b)
		marks["music" .. tostring(a)] = { fails = fails, row = musicRow() }
		out = marks["music" .. tostring(a)]
	elseif id == "C106Flips" then
		marks.flips = runFlips()
		out = marks.flips
	elseif id == "C106RestFlip" then
		marks.restFlip = runRestFlip()
		out = marks.restFlip
	elseif id == "C106Duck" then
		marks.duck = runDuck()
		out = marks.duck
	elseif id == "C106End" then
		marks["end" .. tostring(a)] = runEndRow(a)
		out = marks["end" .. tostring(a)]
	elseif id == "C106Client" then
		local fails: { string } = {}
		local seen = 0
		for name, mark in marks do
			if
				string.sub(name, 1, 5) == "music"
				or name == "flips"
				or name == "restFlip"
				or name == "duck"
				or string.sub(name, 1, 3) == "end"
			then
				seen += 1
				for _, fail in mark.fails do
					table.insert(fails, fail)
				end
			end
		end
		if seen < (a or 1) then
			table.insert(fails, "only " .. seen .. " marks")
		end
		out = { fails = fails, done = true, seen = seen }
	elseif id == "MarksClear" then
		table.clear(marks)
		out = {}
	elseif id == "C107Begin" then
		walkBegin(a)
		out = {}
	elseif id == "C107End" then
		local family, stride = string.match(b, "(%a+):(%a+)")
		out = walkEnd(a, family :: string, stride :: string)
	elseif id == "C107Air" then
		marks.walkAir = airEval(a)
		out = marks.walkAir
	elseif id == "C107Engine" then
		marks.walkEngine = engineEval(a ~= false)
		out = marks.walkEngine
	elseif id == "C107Bot" then
		-- A bot's steps, by what the log saw.
		local rows = { ["2D"] = 0, ["3D"] = 0 }
		for _, row in AudioMix.Log() do
			if isStep(row.Key) and row.Source ~= player.Name and rows[row.What] then
				rows[row.What] += 1
			end
		end
		local fails: { string } = {}
		if rows["3D"] == 0 then
			table.insert(fails, "no 3D step from a bot")
		end
		if rows["2D"] > 0 then
			table.insert(fails, "a bot's step played 2D")
		end
		marks.walkBot = { fails = fails, rows = rows }
		out = marks.walkBot
	elseif id == "C107Client" then
		local fails: { string } = {}
		local seen = 0
		for name, mark in marks do
			if string.sub(name, 1, 4) == "walk" then
				seen += 1
				for _, fail in mark.fails do
					table.insert(fails, fail)
				end
			end
		end
		if seen < (a or 1) then
			table.insert(fails, "only " .. seen .. " marks")
		end
		out = { fails = fails, done = true, seen = seen }
	elseif id == "GeneratorLoops" then
		-- A check's control: the row itself, for the next arena's pads.
		WORLD.GeneratorLoops = a == true
		out = {}
	elseif id == "HitWatch" then
		hitWatchStart()
		out = {}
	elseif id == "C108Hits" then
		marks["eval" .. tostring(a)] = hitEval(a, b or {})
		out = marks["eval" .. tostring(a)]
	elseif id == "StepStream" then
		-- a on: a step on every Heartbeat, as many characters walking nearby would, so every click follows one.
		if stepStream then
			stepStream:Disconnect()
			stepStream = nil
		end
		if a == true then
			stepStream = RunService.Heartbeat:Connect(function()
				AudioMix.Play(STREAM_ROW, {
					Source = STREAM_SOURCE,
					Position = AudioMix.Listener() + STREAM_OFFSET,
					Scale = 0,
				})
			end)
		end
		out = {}
	elseif id == "C110Clink" then
		marks.c110Clink = watchClinks(animationApi, a or 6)
		out = marks.c110Clink
	elseif id == "C110Playing" then
		-- The placed loops sounding now against C110_WANTS[a], the probe's own wants (T35). Any Sound on a loop's anchor
		-- counts, whatever the module thinks it is doing.
		local want = C110_WANTS[tostring(a)]
		local fails: { string } = {}
		if not want then
			table.insert(fails, "no wants for " .. tostring(a))
		end
		local have: { [string]: number } = {}
		for _, entry in AudioWorld.Debug().playing do
			if entry.playing then
				have[entry.row] = (have[entry.row] or 0) + 1
				local row = AudioMix.Row(entry.row) :: any
				if row.RollMax and entry.distance > row.RollMax + LOOP_SLACK_STUDS then
					table.insert(
						fails,
						tostring(a) .. ": " .. entry.source .. " plays at " .. round(entry.distance)
					)
				end
			end
		end
		local sounding = 0
		for _, anchor in workspace.Terrain:GetChildren() do
			if string.sub(anchor.Name, 1, #LOOP_ANCHOR) == LOOP_ANCHOR then
				for _, sound in anchor:GetChildren() do
					if sound:IsA("Sound") and sound.IsPlaying then
						sounding += 1
					end
				end
			end
		end
		if sounding > AUDIO.Limits.PlacedLoops then
			table.insert(fails, tostring(a) .. ": " .. sounding .. " placed loops at once")
		end
		local reach = loopSourcesInReach()
		if want and want.Cap then
			-- "Exactly the cap" proves the cap only when more sources than it are in reach; with fewer, every source
			-- would sound anyway.
			if reach <= AUDIO.Limits.PlacedLoops then
				table.insert(
					fails,
					tostring(a)
						.. ": "
						.. reach
						.. " loop sources in reach, the cap needs more than "
						.. AUDIO.Limits.PlacedLoops
				)
			end
			if sounding ~= AUDIO.Limits.PlacedLoops then
				table.insert(
					fails,
					tostring(a) .. ": " .. sounding .. " placed loops, wants the cap"
				)
			end
		end
		for key, range in if want then want.Rows else {} do
			local count = have[key] or 0
			if count < range[1] or count > range[2] then
				table.insert(
					fails,
					string.format(
						"%s: %s sounds %d, wants %d-%d",
						tostring(a),
						key,
						count,
						range[1],
						range[2]
					)
				)
			end
		end
		local kind = if want and want.Control then "control" else "c110"
		marks[kind .. tostring(a)] =
			{ fails = fails, have = have, sounding = sounding, reach = reach }
		out = marks[kind .. tostring(a)]
	elseif id == "C110Eval" then
		-- What the log played against C110_EVALS[a], the probe's own wants.
		local wants = C110_EVALS[tostring(a)]
		local evaluated = evalLog(tostring(a), wants or {})
		if not wants then
			table.insert(evaluated.fails, "no wants for " .. tostring(a))
		end
		marks["c110" .. tostring(a)] = evaluated
		out = evaluated
	elseif id == "C110Client" then
		-- Every real mark C110_REAL names, present and clean. Controls are left out.
		local fails: { string } = {}
		for _, name in C110_REAL do
			local found = marks["c110" .. name]
			if not found then
				table.insert(fails, "no mark " .. name)
			else
				for _, fail in found.fails do
					table.insert(fails, fail)
				end
			end
		end
		out = { fails = fails, done = true, real = #C110_REAL }
		out.id = "C110Client"
		return HttpService:JSONEncode(out)
	elseif id == "C112Mark" then
		marks["leak" .. tostring(a)] = counts()
		out = marks["leak" .. tostring(a)]
	elseif id == "C112Client" then
		-- Nothing that lasts may have grown between two marks.
		local fails: { string } = {}
		local first, last = marks["leak" .. tostring(a)], marks["leak" .. tostring(b)]
		if not first or not last then
			table.insert(fails, "a mark is missing")
		else
			for _, key in LEAK_KEYS do
				if last[key] > first[key] then
					table.insert(fails, key .. " grew " .. first[key] .. " to " .. last[key])
				end
			end
			if last.instances > first.instances + LEAK_INSTANCE_SLACK then
				table.insert(
					fails,
					"instances grew " .. first.instances .. " to " .. last.instances
				)
			end
		end
		out = { fails = fails, done = true, first = first, last = last }
		out.id = "C112Client"
		return HttpService:JSONEncode(out)
	elseif id == "Eval" then
		-- Rows of the log against a table of wants: { key = { min, max } } for this mark's name.
		marks["eval" .. tostring(a)] = evalLog(tostring(a), b or {})
		out = marks["eval" .. tostring(a)]
	elseif id == "EvalClient" then
		local fails: { string } = {}
		local seen = 0
		for name, mark in marks do
			if string.sub(name, 1, 4) == "eval" then
				seen += 1
				for _, fail in mark.fails do
					table.insert(fails, fail)
				end
			end
		end
		if seen < (b or 1) then
			table.insert(fails, "only " .. seen .. " marks")
		end
		out = { fails = fails, done = true, seen = seen }
		out.id = a
		return HttpService:JSONEncode(out)
	elseif id == "C153RowsStart" then
		feelRows = { done = false }
		task.spawn(function()
			local ran, err = pcall(runFeelRows)
			if not ran then
				local left = SoundService:FindFirstChild("AudioProbeFeel")
				if left then
					left:Destroy()
				end
				feelRows = {
					done = true,
					ok = false,
					why = "C153Rows stopped: " .. tostring(err),
					control = { failed = false },
				}
			end
		end)
		out = {}
	elseif id == "C153Rows" then
		out = table.clone(feelRows)
	elseif id == "C153FlapArm" then
		flapArmedAt = os.clock()
		out = { armed = true }
	elseif id == "C153Flap" then
		local ran, result = pcall(runC153Flap)
		if not ran then
			AudioMix._Break("FlapEverySprint", false)
			KitAssets._SetEnabled(nil)
			result = {
				ok = false,
				why = "C153Flap stopped: " .. tostring(result),
				control = { failed = false },
			}
		end
		out = result
	elseif id == "MeasureStart" then
		measure = { done = false, rows = {} }
		task.spawn(runMeasure, a or 1)
		out = {}
	elseif id == "MeasurePoll" then
		out = {
			done = measure.done,
			at = measure.at,
			total = measure.total,
			controlBad = measure.controlBad,
			controlLoud = measure.controlLoud,
		}
	elseif id == "MeasureRows" then
		-- A page of rows: the answer is JSON and a chunk's answer is limited.
		local rows = {}
		for index = a or 1, math.min((b or 40), #measure.rows) do
			table.insert(rows, measure.rows[index])
		end
		out = { rows = rows, count = #measure.rows }
	else
		out = { error = "unknown probe" }
	end
	out.id = id
	return HttpService:JSONEncode(out)
end

function AudioProbe.Init(animation: any)
	assert(Config.IsStudio, "AudioProbe runs in Studio only")
	animationApi = animation
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return AudioProbe
