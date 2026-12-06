--!strict
-- KiteHill: Kite Hill on this client (architecture-v2-drop5 A3, A6; Drop 5.1: report 239 sections
-- 4.2 and 6.6, report 239b ruling 2, review 244 #3; experience handoff 243b sections 1, 2.1, 2.2,
-- 2.4, 2.5, 5, 6 and 7). It decides nothing: KiteService owns the flyer spots, the look check, the
-- flight's height on the published wind and its mark; this module draws them.
-- - FairPlay (kind "Round", control "Slider", mode "Kite", layout "Kite"): offered while fewer than
--   Kite.Flyers players fly, worded "Fly", the Slider's Cue saying "Ready", 3, 2, 1 and "Fly!";
--   Fair_Start's option is the chosen look (option()), the plain look (1) until another is picked.
--   The bubble's LookButton shows the chosen look's kite (lookPicture()) while two or more looks
--   are owned (ClientState.ownedLooks(): the plain look, and each other with a card found in its
--   Index column); a press (or F) picks the next owned look (extra()) and its picture pops. The
--   phases come from the own KiteStartsAt (Countdown to GO, Playing from it; FairPlay sets Result
--   with row 34, and no phase follows). There is no pin and no exit: at the start this client
--   stands its own flyer on its FlyerSpot once, facing downwind, and the round's camera stands at
--   the stand's GameCamera looking Kite.CameraLookShare of the way from the flyer to the own kite.
-- - The kites (Workspace.ClientFx.Games.KiteHill, client-local): for each flyer (KiteSpot) whose
--   kite is within Kite.RenderWithinStuds of the camera, an Assets.Games.Kite with its Sail in the
--   flyer's KiteLooks sailHex, Kite.VisualBaseStuds + ft x VisualStudsPerFt over the FlyerSpot and
--   DownwindStuds + ft x DownwindPerFt downwind (the spot's facing), its front turned to the flyer,
--   bobbing gently, and its Line (a Beam) from the flyer's right hand to its Bridle. The own height
--   is predicted (FairRules.kiteStep on the published wind with lag 0) and drawn toward the
--   server's 5-Hz KiteFt; another flyer's is its KiteFt, smoothed. While the own result shows, the
--   own kite stays at its last height. Every kite part goes in one BulkMoveTo a frame.
-- - The wind's life: the windmill's sails turn Kite.SailBoost times faster
--   (CountrysideLife.setSailBoost) while any kite flies and a gust is warned or blowing; for the
--   own kite, GustStreaks stream off its Sail during a gust (at most Kite.GustStreaksPerSecond),
--   KiteFlutter loops at it from GO to the result (louder in a gust); CountryGust is the warning.
-- - The panel (GameGui.Panel.Kite): HeightLabel (the shown height), TimeLabel (KiteLeft, the
--   flight's time left; empty in the countdown), GoalLabel (the next mark: the punch's while
--   today's is open, then the pennants' above the kept one, else the best; the card bumps as the
--   height passes one) and GustCue ("Gust coming!", Kite.GustWarnSeconds before each gust, popping
--   in and leaving as the gust begins).
-- - The Slider (FairPlay owns its input and the Thumb): the Band stands on the wind's centre now
--   (FairRules.windAt) +- Kite.BandHalfWidth, and the Thumb pops with a soft UiTap as it enters the
--   band from outside, at most once a second.
-- Everything is dark while the kite's FairGames row is not enabled (Drop 5.1's switch): init
-- registers nothing and the steps return at once. Test hook: Kites (the kites drawn) on
-- Workspace.ClientFx.Games.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local ActionBubble = require(script.Parent.ActionBubble)
local ClientState = require(script.Parent.ClientState)
local CountrysideLife = require(script.Parent.CountrysideLife)
local FairPlay = require(script.Parent.FairPlay)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Round = FairPlay.Round

-- A kite drawn for a flyer: its model, its parts' places on its pivot, its line and the look and
-- height shown.
type KiteDraw = {
	userId: number,
	look: number,
	model: Model,
	parts: { BasePart },
	offsets: { CFrame },
	sail: BasePart?,
	line: Beam?,
	shown: number,
}

-- The own flight from FairPlay's begin to its finish.
type RoundState = {
	token: number,
	spot: number, -- the own FlyerSpot (0 until known; kept after the flight)
	phase: string, -- the phase this module set last
	locked: boolean, -- the result shows: no other phase this flight
	stood: boolean, -- the flyer stands on its spot
	ft: number, -- the predicted height
	notch: number, -- the slider as FairPlay set it
	goals: { number }, -- the flight's marks in order (handoff 243b 2.2)
	punchGoal: boolean, -- the first of them is today's punch's
	reached: number, -- the most goals passed this flight
	inBand: boolean, -- the Thumb was in the band last frame
	popAt: number, -- os.clock() the Thumb last popped
	warned: boolean, -- the GustCue shows
}

local Attr = Content.Attributes
local Fair = Balance.Fair
local Kite = Balance.Kite
local Motion = Balance.Motion

local GAME_ID = "kite"
local ROUND_KIND = "Round" -- FairPlay's kind for a game whose round is the server's
local CONTROL = "Slider" -- FairPlay's Slider control
local OFFER_MODE = "Kite" -- ActionBubble's mode: the GameButton and the LookButton
local LAYOUT = "Kite" -- GameGui.Panel.Kite
local PLAIN_LOOK = 1 -- Content.KiteLooks[1], everyone's (FairRules.kiteLookOwned)
local PHASE = table.freeze({
	None = "",
	Countdown = "Countdown",
	Playing = "Playing",
	Result = "Result",
})
local STAND_PATH = { "Countryside", "Middle", "KiteHill", "KiteStand" } -- under Workspace.Map
local SPOT_NAME, CAMERA_NAME = "FlyerSpot%d", "GameCamera"
local ASSETS, GAMES_FOLDER, KITE_TEMPLATE = "Assets", "Games", "Kite"
local SAIL_NAME, FRAME_NAME, BRIDLE_NAME, LINE_NAME = "Sail", "Frame", "Bridle", "Line"
local GRIP_NAME = "RightGripAttachment" -- the flyer's hand (R15's RightHand, R6's Right Arm)
local FOLDER_NAME, KITE_NAME = "KiteHill", "Kite_%d" -- under Workspace.ClientFx.Games
local POP_NAME = "PopScale"
local FLOOR_PROBE_STUDS = 6 -- the floor under a FlyerSpot is looked for this far down
local HALF = 0.5
-- The kite's presentation (handoff 243b 2.2, 2.4, 2.5, 7; facts of the kite and its moments):
local KITE_BOB_STUDS = 0.6 -- a kite floats this far either way, a float token each way
local KITE_BOB_SPOT_RADIANS = 1.3 -- between neighbouring spots, so the kites never bob as one
local CORRECT_SECONDS = 1 -- the own predicted height eases toward the server's KiteFt over this
local THUMB_PEAK, THUMB_POP_GAP_SECONDS = 1.12, 1 -- the Thumb's pop entering the band, at most 1/s
local THUMB_TAP: Sfx.PlayOptions = { volume = 0.5 } -- its soft UiTap
local LOOK_PEAK = 1.15 -- the LookButton's portrait pops on a new look
local CARD_BUMP = 1.06 -- the card bumps as the height passes a mark
local GUST_FLUTTER = 1.3 -- KiteFlutter's volume during a gust
local CUE_POP_FROM, CUE_LEAVE_TO = 0.01, 0.9 -- the GustCue pops in from and leaves to these

local localPlayer = Players.LocalPlayer

local KiteHill = {}

local _initialized = false
local _enabled = false -- the kite's FairGames row is enabled (Drop 5.1 open)
local _gameIndex = 0
local _games: Folder? = nil
local _folder: Folder? = nil
local _stand: Instance? = nil
local _spots: { [number]: Attachment } = {}
local _cameraMark: Attachment? = nil
local _template: Model? = nil
local _templatePivot = CFrame.identity
local _looks: { number } = { PLAIN_LOOK } -- the owned looks (ClientState.ownedLooks)
local _look = PLAIN_LOOK -- the chosen look
local _kites: { [Player]: KiteDraw } = {}
local _grips: { [Player]: Attachment? } = {} -- each flyer's right hand, as last found
local _round: RoundState? = nil
local _token = 0
local _flutter: Sound? = nil
local _streaks: Attachment? = nil
local _sailBoost = 1
local _heightLabel: TextLabel? = nil
local _timeLabel: TextLabel? = nil
local _goalLabel: TextLabel? = nil
local _panelPop: UIScale? = nil
local _gustCue: GuiObject? = nil
local _gustPop: UIScale? = nil
local _band: GuiObject? = nil
local _thumbPop: UIScale? = nil
local _lookPop: UIScale? = nil
local _moveParts: { BasePart } = {}
local _moveFrames: { CFrame } = {}
local _kitesHook = -1
local _cueToken = 0
local _warned: { [string]: boolean } = {}

-- Small helpers -----------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("KiteHill: " .. message)
	end
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(element: GuiObject?, on: boolean)
	if element and element.Visible ~= on then
		element.Visible = on
	end
end

-- The share of a frame's step toward a target for a smoothing of seconds.
local function follow(dt: number, seconds: number): number
	return 1 - math.exp(-dt / seconds)
end

local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
end

-- A height in words ("312 ft"), whole feet.
local function feetWords(ft: number): string
	return FairRules.markText(_gameIndex, FairRules.kiteMark(ft))
end

-- The windmill's sails turn faster while multiplier is above 1 (CountrysideLife.setSailBoost, the
-- countryside's own hook). On change only.
local function setSailBoost(multiplier: number)
	if multiplier == _sailBoost then
		return
	end
	_sailBoost = multiplier
	CountrysideLife.setSailBoost(multiplier)
end

-- The world and the template ----------------------------------------------------------------------

-- The kite stand's flyer spots and camera (once they are there; the world may still stream in).
local function resolveStand()
	local known = _stand
	if known and known.Parent then
		return
	end
	local stand = ClientState.mapChild(STAND_PATH)
	_stand = stand
	table.clear(_spots)
	if stand == nil then
		return
	end
	local missing: { string } = {}
	for spot = 1, Kite.Flyers do
		local mark: Attachment? =
			ClientState.find(stand, string.format(SPOT_NAME, spot), "Attachment")
		if mark then
			_spots[spot] = mark
		else
			table.insert(missing, tostring(spot))
		end
	end
	if #missing > 0 then
		warnOnce("spots", "KiteStand has no FlyerSpot " .. table.concat(missing, "/"))
	end
	_cameraMark = ClientState.find(stand, CAMERA_NAME, "Attachment")
end

local function template(): Model?
	local known = _template
	if known then
		return known
	end
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	local games = if assets then assets:FindFirstChild(GAMES_FOLDER) else nil
	local found: Model? = ClientState.find(games, KITE_TEMPLATE, "Model")
	if found == nil then
		warnOnce("template", "ReplicatedStorage.Assets.Games.Kite is missing: no kites")
		return nil
	end
	_template, _templatePivot = found, found:GetPivot()
	return found
end

-- The looks ---------------------------------------------------------------------------------------

-- The owned looks now (Section Index), the chosen one kept while it is owned.
local function refreshLooks()
	local owned = ClientState.ownedLooks()
	_looks = if #owned > 0 then owned else { PLAIN_LOOK }
	if table.find(_looks, _look) == nil then
		_look = PLAIN_LOOK
	end
end

-- Fair_Start's option: the chosen look's index.
local function chosenLook(): number
	return _look
end

-- The LookButton's picture: the chosen look's kite, while two or more looks are owned.
local function lookPicture(): string?
	if #_looks < 2 then
		return nil
	end
	local look = Content.KiteLooks[_look]
	return if look then ClientState.itemKey(look.portrait) else nil
end

-- A press on the bubble's LookButton (or F): the next owned look, its picture popping.
local function nextLook(button: string)
	if button ~= "LookButton" or #_looks < 2 then
		return
	end
	local at = table.find(_looks, _look) or 0
	_look = _looks[at % #_looks + 1]
	Fx.bump(_lookPop, LOOK_PEAK)
	ActionBubble.refresh()
end

-- The kites ---------------------------------------------------------------------------------------

local function releaseKite(player: Player)
	local draw = _kites[player]
	if draw then
		_kites[player] = nil
		draw.model:Destroy()
	end
end

local function releaseAll()
	for player in _kites do
		releaseKite(player)
	end
end

-- The flyer's right hand (the line's end), or nil; looked up again only when the character changed.
local function gripOf(player: Player): Attachment?
	local character = player.Character
	local known = _grips[player]
	if known and character and known:IsDescendantOf(character) then
		return known
	end
	local grip = if character then character:FindFirstChild(GRIP_NAME, true) else nil
	local found = if grip and grip:IsA("Attachment") then grip else nil
	_grips[player] = found
	return found
end

-- A kite for a flyer in look: a clone of the template, its parts quiet, its Sail painted, its Line
-- from the flyer's hand to its Bridle.
local function buildKite(player: Player, look: number): KiteDraw?
	local source, folder = template(), _folder
	if source == nil or folder == nil then
		return nil
	end
	local model = source:Clone()
	model.Name = string.format(KITE_NAME, player.UserId)
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			quiet(item)
			table.insert(parts, item)
			table.insert(offsets, _templatePivot:ToObjectSpace(item.CFrame))
		end
	end
	local sail: BasePart? = ClientState.find(model, SAIL_NAME, "BasePart")
	local row = Content.KiteLooks[look] or Content.KiteLooks[PLAIN_LOOK]
	if sail and row then
		sail.Color = Color3.fromHex(row.sailHex)
	end
	local frame = model:FindFirstChild(FRAME_NAME)
	local bridle: Attachment? = ClientState.find(frame, BRIDLE_NAME, "Attachment")
	local line: Beam? = ClientState.find(model, LINE_NAME, "Beam")
	if line then
		line.Attachment1 = bridle
		line.Attachment0 = gripOf(player)
		line.Enabled = line.Attachment0 ~= nil and bridle ~= nil
	end
	model.Parent = folder
	return {
		userId = player.UserId,
		look = look,
		model = model,
		parts = parts,
		offsets = offsets,
		sail = sail,
		line = line,
		shown = 0,
	}
end

-- The kite's place for a flyer's spot and height: up and downwind of the spot (its facing), its
-- front to the flyer's hand, bobbing on the server's clock.
local function kiteFrame(
	spot: Attachment,
	index: number,
	ft: number,
	hand: Vector3,
	serverNow: number
): CFrame
	local look = spot.WorldCFrame.LookVector
	local downwind = Vector3.new(look.X, 0, look.Z).Unit
	local bob = KITE_BOB_STUDS
		* math.sin(math.pi * serverNow / Motion.FloatSeconds + index * KITE_BOB_SPOT_RADIANS)
	local at = spot.WorldPosition
		+ Vector3.yAxis * (Kite.VisualBaseStuds + ft * Kite.VisualStudsPerFt + bob)
		+ downwind * (Kite.DownwindStuds + ft * Kite.DownwindPerFt)
	return CFrame.lookAt(at, hand)
end

local function setKitesHook(count: number)
	local games = _games
	if games and count ~= _kitesHook then
		_kitesHook = count
		ClientState.setHook(games, Attr.Kites, count)
	end
end

-- Every frame: each flyer's kite (the own one predicted, another's smoothed), within the render
-- distance or the own; the own kite stays at its last height while its result shows. Returns the
-- own kite and whether any kite flies.
local function drawKites(serverNow: number, dt: number): (KiteDraw?, boolean)
	table.clear(_moveParts)
	table.clear(_moveFrames)
	local camera = workspace.CurrentCamera
	local state = _round
	local own: KiteDraw? = nil
	local flying = false
	local seen: { [Player]: boolean } = {}
	local count = 0
	for _, player in Players:GetPlayers() do
		local kite = ClientState.kite(player)
		local mine = player == localPlayer
		local spotIndex = kite.spot
		if mine and state and spotIndex == 0 and state.locked then
			spotIndex = state.spot -- the own result shows: the kite stays where it ended
		end
		local spot = _spots[spotIndex]
		if spot == nil then
			continue
		end
		flying = flying or kite.spot > 0
		local draw = _kites[player]
		if draw and draw.look ~= kite.look and kite.spot > 0 then
			releaseKite(player)
			draw = nil
		end
		local ft = if draw then draw.shown else kite.ft
		if mine and state then
			if kite.spot > 0 and serverNow >= kite.startsAt and kite.startsAt > 0 then
				local _, gust = FairRules.windAt(serverNow)
				local inBand = FairRules.inBand(state.notch, serverNow, 0)
				state.ft = FairRules.kiteStep(state.ft, inBand, gust, dt)
				state.ft += (kite.ft - state.ft) * follow(dt, CORRECT_SECONDS)
			end
			ft = state.ft
		elseif kite.spot > 0 then
			ft += (kite.ft - ft) * follow(dt, Fair.PublishSeconds)
		end
		local hand = gripOf(player)
		local handAt = if hand then hand.WorldPosition else spot.WorldPosition
		local frame = kiteFrame(spot, spotIndex, ft, handAt, serverNow)
		local near = (camera.CFrame.Position - frame.Position).Magnitude <= Kite.RenderWithinStuds
		if not (near or mine) then
			continue
		end
		draw = draw or buildKite(player, kite.look)
		if draw == nil then
			continue
		end
		_kites[player] = draw
		seen[player] = true
		draw.shown = ft
		local line = draw.line
		if line and line.Attachment0 ~= hand then
			line.Attachment0 = hand
			line.Enabled = hand ~= nil and line.Attachment1 ~= nil
		end
		for index, part in draw.parts do
			table.insert(_moveParts, part)
			table.insert(_moveFrames, frame * draw.offsets[index])
		end
		count += 1
		if mine then
			own = draw
		end
	end
	for player in _kites do
		if not seen[player] then
			releaseKite(player)
		end
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	setKitesHook(count)
	return own, flying
end

-- The own flight ---------------------------------------------------------------------------------

-- The flight's marks in order (handoff 243b 2.2): the punch's clear mark while today's punch is
-- open (punch true), then each pennant mark above the kept tier.
local function goalsNow(): ({ number }, boolean)
	local row = Content.FairGames[_gameIndex]
	local list: { number } = {}
	if row == nil then
		return list, false
	end
	local punch = not FairRules.isPunched(ClientState.card().punched, _gameIndex)
	if punch then
		table.insert(list, row.clearMark)
	end
	local tier = ClientState.pennant(GAME_ID)
	for position, mark in row.marks do
		if position > tier then
			table.insert(list, mark)
		end
	end
	return list, punch
end

-- The goal line for the next mark above ft (the punch's, a pennant's, else the best) and how many
-- of the flight's marks ft has passed.
local function goalLine(state: RoundState, ft: number): (string, number)
	for index, mark in state.goals do
		if ft < mark then
			if index == 1 and state.punchGoal then
				return ClientState.copy("KiteGoalPunch"), index - 1
			end
			local words = FairRules.markText(_gameIndex, mark)
			return ClientState.copy("KiteGoalPennant", { mark = words }), index - 1
		end
	end
	local best = ClientState.best(GAME_ID)
	local words = if best then FairRules.markText(_gameIndex, best) else ""
	local line = if words == ""
		then ClientState.copy("LinePunchedPlain")
		else ClientState.copy("LinePunched", { mark = words })
	return line, #state.goals
end

-- The flyer stands on its FlyerSpot once, on the floor under it, facing downwind.
local function standOnSpot(state: RoundState, spot: Attachment)
	local character = localPlayer.Character
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	if character == nil or humanoid == nil or root == nil then
		return
	end
	state.stood = true
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local from = spot.WorldPosition
	local hit = workspace:Raycast(from, Vector3.new(0, -FLOOR_PROBE_STUDS, 0), params)
	local floor = if hit then hit.Position else from
	local at = floor + Vector3.new(0, humanoid.HipHeight + root.Size.Y * HALF, 0)
	local look = spot.WorldCFrame.LookVector
	character:PivotTo(CFrame.lookAt(at, at + Vector3.new(look.X, 0, look.Z)))
	root.AssemblyLinearVelocity = Vector3.zero
end

-- The GustCue: it pops in with CountryGust as a gust is warned and leaves as the gust begins.
local function setGustCue(state: RoundState, warned: boolean)
	if warned == state.warned then
		return
	end
	state.warned = warned
	local cue, pop = _gustCue, _gustPop
	_cueToken += 1
	local token = _cueToken
	if warned then
		if cue then
			cue.Visible = true
		end
		Fx.popIn(pop, CUE_POP_FROM)
		Sfx.play("CountryGust")
	elseif cue then
		if pop == nil then
			cue.Visible = false
			return
		end
		Fx.tween(pop, "leave", { Scale = CUE_LEAVE_TO })
		task.delay(Motion.LeaveSeconds, function()
			if _cueToken == token then
				cue.Visible = false
				pop.Scale = 1
			end
		end)
	end
end

local function stopFlutter()
	local flutter = _flutter
	if flutter then
		_flutter = nil
		Sfx.stop(flutter)
	end
end

local function stopStreaks()
	local streaks = _streaks
	if streaks then
		_streaks = nil
		Fx.release(streaks)
	end
end

-- Every frame of the own flight: the phase, the stand, the panel, the band and the Thumb's pop,
-- the gust's cue and life, and the flutter.
local function renderOwn(state: RoundState, own: KiteDraw?, serverNow: number)
	local kite = ClientState.kite()
	if kite.spot > 0 then
		state.spot = kite.spot
	end
	local spot = _spots[state.spot]
	if spot and not state.stood and kite.spot > 0 then
		standOnSpot(state, spot)
	end
	if FairPlay.phase() == PHASE.Result then
		state.locked = true
	end
	local flying = kite.spot > 0 and kite.startsAt > 0 and serverNow >= kite.startsAt
	if not state.locked and kite.spot > 0 and kite.startsAt > 0 then
		local phase = if flying then PHASE.Playing else PHASE.Countdown
		if phase ~= state.phase then
			state.phase = phase
			FairPlay.setPhase(phase, kite.startsAt)
		end
	end
	-- the panel
	setText(_heightLabel, feetWords(state.ft))
	local left = kite.startsAt + Kite.RoundSeconds - serverNow
	setText(
		_timeLabel,
		if flying and not state.locked
			then ClientState.copy("KiteLeft", { time = ClientState.formatClock(math.max(0, left)) })
			else ""
	)
	local line, reached = goalLine(state, state.ft)
	setText(_goalLabel, line)
	if reached > state.reached then
		state.reached = reached
		Fx.bump(_panelPop, CARD_BUMP)
	end
	-- the band and the Thumb
	local centre, gust, warn = FairRules.windAt(serverNow)
	local band = _band
	if band then
		local low = math.clamp(centre - Kite.BandHalfWidth, 0, 1)
		local high = math.clamp(centre + Kite.BandHalfWidth, 0, 1)
		local position = UDim2.new(band.Position.X.Scale, band.Position.X.Offset, 1 - high, 0)
		local size = UDim2.new(band.Size.X.Scale, band.Size.X.Offset, high - low, 0)
		if band.Position ~= position then
			band.Position = position
		end
		if band.Size ~= size then
			band.Size = size
		end
	end
	local inBand = FairRules.inBand(state.notch, serverNow, 0)
	local now = os.clock()
	if inBand and not state.inBand and now - state.popAt >= THUMB_POP_GAP_SECONDS then
		state.popAt = now
		Fx.bump(_thumbPop, THUMB_PEAK)
		Sfx.play("UiTap", THUMB_TAP)
	end
	state.inBand = inBand
	-- the gust's cue and life, the flutter, while the own kite flies
	local live = flying and not state.locked
	setGustCue(state, live and warn)
	local sail = if own then own.sail else nil
	local gusting = live and gust > 0 and sail ~= nil
	if gusting and _streaks == nil and sail then
		_streaks = Fx.attach("GustStreaks", sail, CFrame.identity, Kite.GustStreaksPerSecond)
	elseif not gusting then
		stopStreaks()
	end
	if live and sail and _flutter == nil then
		_flutter = Sfx.loop("KiteFlutter", sail)
	elseif not live then
		stopFlutter()
	end
	local flutter = _flutter
	local row = Balance.Audio.KiteFlutter
	if flutter and row then
		local volume = row.volume * (if gust >= Kite.GustFrom then GUST_FLUTTER else 1)
		if flutter.Volume ~= volume then
			flutter.Volume = volume
		end
	end
end

-- FairPlay's handlers -----------------------------------------------------------------------------

-- A spot is free: fewer than Kite.Flyers players fly (KiteSpot), the fair open.
local function spotFree(): boolean
	if not ClientState.fairOpen() then
		return false
	end
	local flyers = 0
	for _, player in Players:GetPlayers() do
		if ClientState.kite(player).spot > 0 then
			flyers += 1
		end
	end
	return flyers < Kite.Flyers
end

local function hideGustCue()
	_cueToken += 1
	setVisible(_gustCue, false)
	local pop = _gustPop
	if pop then
		pop.Scale = 1
	end
end

local function onBegin(_begun: Round)
	_token += 1
	local goals, punch = goalsNow()
	_round = {
		token = _token,
		spot = 0,
		phase = PHASE.None,
		locked = false,
		stood = false,
		ft = 0,
		notch = Kite.StartNotch,
		goals = goals,
		punchGoal = punch,
		reached = 0,
		inBand = false,
		popAt = -math.huge,
		warned = false,
	}
	setText(_heightLabel, feetWords(0))
	setText(_timeLabel, "")
	hideGustCue()
end

local function onFinish(_ended: Round)
	_round = nil
	hideGustCue()
	stopFlutter()
	stopStreaks()
end

-- The Slider moved (FairPlay owns it and the Thumb).
local function onNotch(notch: number)
	local state = _round
	if state then
		state.notch = notch
	end
end

-- Row 34 for the flight: the result shows; no other phase.
local function onResult(_mark: number, _newBest: boolean, _place: number)
	local state = _round
	if state then
		state.locked = true
	end
end

-- The flight's camera: at the stand's GameCamera, looking Kite.CameraLookShare of the way from the
-- flyer's spot to the own kite.
local function cameraNow(): CFrame?
	local state = _round
	local mark = _cameraMark
	local spot = if state then _spots[state.spot] else nil
	if state == nil or mark == nil or spot == nil then
		return nil
	end
	local draw = _kites[localPlayer]
	local kiteAt = if draw and draw.parts[1] then draw.parts[1].Position else spot.WorldPosition
	local target = spot.WorldPosition:Lerp(kiteAt, Kite.CameraLookShare)
	return CFrame.lookAt(mark.WorldPosition, target)
end

-- The panel's and the Slider's pieces (GameGui.Panel.Kite, GameGui.Slider) and the LookButton's
-- portrait; a missing piece is not drawn.
local function bindPanel()
	local layout: Frame? = FairPlay.layout(GAME_ID)
	if layout == nil then
		warnOnce("panel", "GameGui.Panel." .. LAYOUT .. " is missing: no kite panel")
	end
	_heightLabel = ClientState.find(layout, "HeightLabel", "TextLabel")
	_timeLabel = ClientState.find(layout, "TimeLabel", "TextLabel")
	_goalLabel = ClientState.find(layout, "GoalLabel", "TextLabel")
	local cue: GuiObject? = ClientState.find(layout, "GustCue", "GuiObject")
	_gustCue = cue
	_gustPop = ClientState.find(cue, POP_NAME, "UIScale")
	setText(ClientState.find(cue, "Label", "TextLabel"), ClientState.copy("GustComing"))
	setVisible(cue, false)
	_panelPop = ClientState.find(FairPlay.panel(), POP_NAME, "UIScale")
	local slider = ClientState.find(FairPlay.gui(), "Slider", "GuiObject")
	_band = ClientState.find(slider, "Band", "GuiObject")
	local thumb = ClientState.find(slider, "Thumb", "GuiObject")
	_thumbPop = ClientState.find(thumb, POP_NAME, "UIScale")
	local bubble = ClientState.find(ClientState.guis().ActionGui, "Bubble", "GuiObject")
	local buttons = ClientState.find(bubble, "Buttons", "GuiObject")
	local lookButton = ClientState.find(buttons, "LookButton", "GuiObject")
	local portrait = ClientState.find(lookButton, "Portrait", "GuiObject")
	_lookPop = ClientState.find(portrait, POP_NAME, "UIScale")
end

-- FairClient's slot -------------------------------------------------------------------------------

-- Every frame (FairClient's render steps, before FairPlay, which asks camera after it).
function KiteHill.onRender(dt: number)
	if not _initialized or not _enabled then
		return
	end
	if not ClientState.fairOpen() then
		releaseAll()
		setSailBoost(1)
		setKitesHook(0)
		return
	end
	local serverNow = ClientState.serverNow()
	local own, flying = drawKites(serverNow, dt)
	local _, gust, warn = FairRules.windAt(serverNow)
	setSailBoost(if flying and (warn or gust > 0) then Kite.SailBoost else 1)
	local state = _round
	if state then
		renderOwn(state, own, serverNow)
	end
end

-- Once a server second: the stand (it may stream in).
function KiteHill.onSecond(_dt: number)
	if not _initialized or not _enabled then
		return
	end
	resolveStand()
end

-- Registers the kite with FairPlay and finds its pieces (FairClient starts it after Regatta, only
-- with FairPlay running; games is Workspace.ClientFx.Games). Dark (the kite's row not enabled), it
-- does nothing at all.
function KiteHill.init(games: Folder)
	if _initialized then
		return
	end
	_initialized = true
	_gameIndex = FairRules.gameIndex(GAME_ID)
	_enabled = FairRules.isEnabled(_gameIndex)
	if not _enabled then
		return
	end
	_games = games
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = games
	_folder = folder
	FairPlay.register(GAME_ID, {
		kind = ROUND_KIND,
		control = CONTROL,
		mode = OFFER_MODE,
		button = "ButtonFly",
		words = { ready = "BigReady", go = "KiteGo" },
		layout = LAYOUT,
		option = chosenLook,
		extra = nextLook,
		lookPicture = lookPicture,
		offerable = spotFree,
		canStart = spotFree,
		begin = onBegin,
		finish = onFinish,
		notch = onNotch,
		camera = cameraNow,
		result = onResult,
	})
	bindPanel()
	resolveStand()
	template()
	refreshLooks()
	ClientState.on(ClientState.Section.Index, refreshLooks)
	Players.PlayerRemoving:Connect(function(player: Player)
		releaseKite(player)
		_grips[player] = nil
	end)
end

return KiteHill
