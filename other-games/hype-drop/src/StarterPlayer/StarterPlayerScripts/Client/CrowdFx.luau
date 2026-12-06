--!strict
-- CrowdFx: the crowd in three tiers (architecture.md A:556-558; revision 3 D1, D2, E4-E6 in
-- reports/06; luau-scripter run 4). Every CrowdFan card the server shows is a fan slot:
-- - Near: a FanRig_<v> clone (skinned, AnimationController + Animator) in Booth<i>.ClientFx playing
--   beat-locked library clips through AnimSync, for the visible slots within Crowd.NearMaxDistance
--   of the camera, your booth first, at most Crowd.NearRigs<Q>. The Animator never applies the root
--   bone (reports/10 finding 32), so the lost pelvis motion is added back here: Crowd_Jump's hop
--   (Crowd.JumpHopCurve along the clip) and a dip on each of the looped clip's own beats
--   (Crowd.HipBobStuds).
-- - Mid: a FanPose_<v> clone for the next visible slots in your booth +- Crowd.MidBoothRadius, at
--   most Crowd.MidPool<Q>: a beat bob of Crowd.BobStuds, a Motion.Float sway, a hands-up tilt of
--   Crowd.TiltDegrees and a Crowd.JumpStuds hop on drops, all by workspace:BulkMoveTo.
-- - Impostor: the server's card itself, bobbing and hopping the same way, with its Decal swapped
--   from the _Sway to the _Up image for hands-up moments (at most once per beat).
-- - Field: the CrowdField rows bob Crowd.RowBobStuds in alternate phase (x
--   Crowd.ArmedFieldBobFactor while a drop is armed).
-- Bob and sway grow with the booth's combo tier. Tiers are reassigned only on bar lines
-- (Crowd.ReassignBeats), on a camera-mode change and when the quality or your booth changes; a slot
-- keeps its tier until it falls more than Crowd.LodHysteresisRanks out of rank. A clone takes the
-- card's CFrame and the card hides locally (LocalTransparencyModifier); parked clones wait in a pool
-- with no parent. While the camera is on the wide shot or the lineup every slot is an impostor. A
-- missing FanRig or FanPose skips that tier. Sizes and positions come from the cards, never from
-- the spec's numbers.
-- The drop (E4): armed, the near fans cross-fade to Crowd_Cheer and the rest put their hands up; the
-- hush holds every near clip (AdjustSpeed 0) and stops the bob; the downbeat launches Crowd_Jump
-- (landing on a beat) over a Crowd_Dance loop and hops the rest; the end goes back to Crowd_Groove
-- and _Sway. A headline drives every booth at once. Moving Day's roll call cheers (from beat 0 of
-- the next track when the swap lands at a track's end), a boss win fist-pumps your pit until the
-- next track, and a combo step plays one Crowd_FistPump on the next beat. Reduced Motion: bob x
-- Crowd.RmBobFactor, no jumps, static field rows (AnimSync plays the damped clips). Low quality
-- animates only your booth and its neighbours. Everything is client-local.
-- Showtime (reports/c2/roblox-architect-showtime.md FD1, FD3.1, FD3.6-FD3.8, FD7; run S3):
-- - showMood(booth, moodId, untilBeat): a Content.CrowdMoods mood (booth 0: every booth) until that
--   heard beat, a new track clock or a clear: its near clip, hands up by its upOn (every beat, the
--   HEY beats, as the wave passes, or never; Phones raise the impostors' hands on Low, where no phone
--   lights show), and a hop on its beats. Drop moods (armed, hush, dropping) always win; then the
--   show mood, the roll call, In The Zone (your booth: Content.CrowdMoods Hey, with the CrowdHey
--   chant every Showtime.ZoneHeyEvery beats, paused by the hush), a boss win, the groove.
-- - The wave (upOn "wave") crosses the pit left to right over Showtime.WaveBeatsAcross beats; each
--   fan plays the mood's clip, raises its hands and hops for the beat after the front passes it.
-- - Run-ins: fans the server newly shows on an animated booth run in (near rigs on Crowd_Run, moved
--   by BulkMoveTo, facing their way and turning to the stage as they arrive; mid and impostor fans
--   hop in) from the nearest side, x = the booth's centre +- Showtime.RunInStuds, over
--   Showtime.RunInBeats; newly shown field rows rise out of the floor by their own height. Reduced
--   Motion fades them in where they stand. Nothing runs in at a join or an owner change: a booth's
--   rises count only once its owner's profile (the Fans attribute) was there a frame before.
--   holdArrivals(booth, true) keeps new fans and rows hidden until runIn(booth, "back") brings them
--   in from behind (Venue Unlock); runIn with nothing waiting runs the count outermost fans (a
--   milestone at Stage.FansMax). A hold ends at the latest when the next track plays.
-- - backRowHands(booth): where the near back-row fans' raised right hands are (Crowd_Sway raises the
--   right hand), for ShowFx's phone lights.
-- The story (reports/c4/roblox-architect-story.md, run S6): VOLT's loop on the pits.
-- - Who is looped: a story scene's show mood (showMood with sticky true: it outlives a track clock)
--   decides first: Looped loops every fan, any other frees every fan. Else, on a story server, your
--   booth frees floor((1 - LoopHold) x its visible fans + 0.5) in FanIndex order and loops the rest,
--   and every other booth is looped (VOLT's city around you). Else nobody is looped. A moment's
--   own (non-sticky) mood, like the count-in's clap, never changes who is looped.
-- - A looped fan: its near clip frozen on Crowd_Groove (AnimSync.freeze) with VOLT's rigid nod
--   (Story.LoopNodStuds on each beat of Story.LoopBpm, on os.clock), no hands up, hop, tilt or sway,
--   no drop moods; near rigs wear the cyan LoopVisor (at most Story.VisorMax at once), impostor cards
--   take Palette LoopTint on their Decal (governed).
-- - A newly freed fan: the visor comes off, the clip runs again, and it hops once with its hands up
--   over Story.FreedHopBeats. Reduced Motion: no nod and no hop.
-- - Test hooks on ShowGui: LoopedFans and FreedFans (the visible fans of your booth, or of the first
--   AssignOrder booth with none).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local AnimSync = require(script.Parent.AnimSync)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type Binding = AnimSync.Binding
type DropEvent = ClientState.DropEvent
type CrowdMood = Content.CrowdMood

type NearRig = {
	variant: string,
	model: Model,
	root: BasePart,
	body: BasePart,
	bodyOffset: CFrame, -- Root -> Body, as the template is built
	binding: Binding,
	hand: Bone?, -- the RightHand bone (backRowHands)
	slot: Slot?,
	key: string?, -- the loop it was told to play
	frozen: boolean,
	visor: BillboardGui?, -- the story's LoopVisor (built once, shown while its fan is looped)
	visorTop: number, -- the rig's bounding-box top above its Body's centre
}

type MidPose = {
	variant: string,
	model: Model,
	body: BasePart,
	feetToBody: CFrame, -- the card's feet -> the Body CFrame
	slot: Slot?,
}

type Slot = {
	card: BasePart,
	decal: Decal?,
	booth: number,
	fanIndex: number,
	variant: string,
	rest: CFrame, -- the card as built (it bobs from here)
	feet: CFrame, -- the card's bottom centre: where a clone stands
	visible: boolean,
	tier: number,
	rig: NearRig?,
	pose: MidPose?,
	sway: number, -- this fan's sway phase, 0..1
	up: boolean, -- the _Up image shows
	tilt: number, -- the mid pose's tilt now, degrees
	distance: number, -- from the camera at the last reassign
	connections: { RBXScriptConnection },
	wavePos: number, -- 0..1 across its booth's pit, left to right (the wave)
	backRow: boolean, -- in the row furthest from the stage (backRowHands)
	waiting: boolean, -- shown by the server, hidden here until runIn (holdArrivals)
	runAt: number, -- os.clock its run-in began (-inf: none)
	runSeconds: number,
	runFrom: Vector3, -- its offset from rest when the run began
	runYaw: number, -- the turn from its rest facing to its running direction, radians
	runFade: boolean, -- Reduced Motion: it fades in where it stands
	looped: boolean, -- the story: VOLT's loop holds this fan
	freedAt: number, -- os.clock its loop broke (the freed hop; -inf: none)
	tinted: boolean, -- its Decal carries LoopTint now
	decalColour: Color3, -- its Decal's Color3 as built
}

type FieldRow = {
	part: BasePart,
	strip: Texture?,
	booth: number,
	row: number,
	rest: CFrame,
	moved: boolean,
	visible: boolean,
	waiting: boolean,
	riseAt: number, -- os.clock its rise began (-inf: none)
	riseSeconds: number,
	riseFade: boolean,
	connection: RBXScriptConnection?,
}

type Mood = {
	animated: boolean, -- Low quality animates only your booth and its neighbours
	armed: boolean,
	hush: boolean,
	dropping: boolean,
	up: boolean, -- hands up (armed, dropping, a combo step, the roll call)
	amplitude: number, -- combo tier share, x Reduced Motion
	jump: number, -- the hop height now (mid and impostor)
	field: number, -- the field rows' factor
	key: string, -- the near loop
	show: CrowdMood?, -- the Showtime mood in force (never under a drop mood)
	showStart: number, -- the heard beat it began (the wave's start)
	hey: boolean, -- In The Zone's HEY (your booth, no show mood)
}

-- A Showtime mood asked for a booth (or every booth): its row, until which heard beat (nil: until
-- cleared) on which track clock, and the beat it began. A story scene's (sticky) mood keeps no
-- clock: it stands until the scene clears it.
type ShowMood = { row: CrowdMood, untilBeat: number?, startBeat: number, track: number }

-- A roll call's cheer: heard beats from..untilBeat on one track clock (a TrackStartTime). One cued
-- on the old track's closing beats has no clock yet: the next track's Track signal gives it one.
type Cheer = { from: number, untilBeat: number, track: number? }

local Crowd = Balance.Crowd
local Motion = Balance.Motion
local Showtime = Balance.Showtime
local Story = Balance.Story
local Attr = Content.Attributes
local Values = Content.Values
local Modes = ClientState.CameraModes
local Phases = ClientState.Phases
local Qualities = ClientState.Qualities

local TIER_IMPOSTOR = 0
local TIER_MID = 1
local TIER_NEAR = 2
local HEADLINE = 0 -- ClientState's cue index of the shared headline drop
local ALL_BOOTHS = 0 -- showMood's booth for every booth
local SHOWN = 0 -- LocalTransparencyModifier
local HIDDEN = 1
local CLIENT_FX = "ClientFx"
local ROOT_NAME = "Root"
local BODY_NAME = "Body"
local RIGHT_HAND = "RightHand" -- the FanRig bone Crowd_Sway raises
local NEAR_SUFFIX = "_Near"
local MID_SUFFIX = "_Mid"
local FAN_NAME = "Fan%02d%s"
local KEY_GROOVE = "Crowd_Groove"
local KEY_DANCE = "Crowd_Dance"
local KEY_CHEER = "Crowd_Cheer"
local KEY_FIST = "Crowd_FistPump"
local KEY_JUMP = "Crowd_Jump"
local KEY_RUN = "Crowd_Run" -- the run-ins' clip (FD5)
local MOOD_HEY = "Hey" -- the Content.CrowdMoods row In The Zone plays on your booth
local SFX_HEY = "CrowdHey"
local MESSAGE_BOSS_CLEARED = "BossCleared"
local RUN_SIDES = "sides" -- runIn's directions
local RUN_BACK = "back"
local GOLDEN = 0.6180339887 -- spreads the fans' sway phases evenly (a math fact, not a tunable)
local HALF = 0.5 -- the field rows alternate phase by half a beat
local FULL_TURN = 2 * math.pi
local HOP_SHAPE = 4 -- u (1 - u) peaks at 1/4: x 4 makes the hop reach its full height
local NOT_RUNNING = -math.huge
local NOT_FREED = -math.huge
local MOOD_LOOPED = "Looped" -- the Content.CrowdMoods row that loops every fan
local LOOP_TINT = "LoopTint" -- the Content.Palette colour a looped impostor card takes
local LOOP_NONE = 0 -- a booth's loop rule: nobody looped,
local LOOP_ALL = 1 -- everybody looped,
local LOOP_HOLD = 2 -- LoopHold decides (your booth on a story server)
local SECONDS_PER_MINUTE = 60
local HOOK_LOOPED = Attr.LoopedFans
local HOOK_FREED = Attr.FreedFans
-- StageFx's flash governor key per booth ("booth<i>"), built once (no string per frame)
local FLASH_KEYS: { string } = {}
for index = 1, Balance.Stage.BoothCount do
	FLASH_KEYS[index] = "booth" .. index
end

local CrowdFx = {}

-- runIn's directions: from the nearest pit side, or from behind the fans.
CrowdFx.RunFrom = table.freeze({ Sides = RUN_SIDES, Back = RUN_BACK })

local _rigTemplates: { [string]: Model } = {}
local _poseTemplates: { [string]: Model } = {}
local _rigPool: { [string]: { NearRig } } = {}
local _posePool: { [string]: { MidPose } } = {}
local _rigCount = 0
local _poseCount = 0
local _slots: { [BasePart]: Slot } = {}
local _rows: { [BasePart]: FieldRow } = {}
local _hushUntil: { [number]: number } = {} -- cue index -> os.clock when its hush hold ends
local _jumpAt: { [number]: number } = {} -- cue index -> os.clock of its downbeat
local _upUntil: { [number]: number } = {} -- booth -> os.clock when its combo step's hands-up ends
local _cheers: { [number]: Cheer } = {} -- booth -> its roll call's cheer
local _lastTier: { [number]: number } = {} -- booth -> combo tier
local _moods: { [number]: Mood } = {}
local _bossWin = false
local _reassignPending = true
local _flash: ((string) -> boolean)? = nil
local _moveParts: { BasePart } = {}
local _moveCFrames: { CFrame } = {}
local _cueCache: { [number]: ClientState.CueInfo | false } = {} -- cue index -> this beat's cue
local _showMoods: { [number]: ShowMood } = {} -- booth (ALL_BOOTHS: every booth) -> its show mood
local _stickyMoods: { [number]: ShowMood } = {} -- the same for a story scene's moods (no clock)
local _zoneOn = false
local _held: { [number]: boolean } = {} -- booth -> new fans and rows wait for runIn
local _arrivals: { [number]: { Slot } } = {} -- booth -> fans newly shown this frame
local _rowArrivals: { [number]: { FieldRow } } = {}
local _settled: { [number]: number } = {} -- booth -> the owner whose profile was there before
local _settledAt: { [number]: number } = {} -- booth -> os.clock that owner counted as settled
local _layoutDirty = true -- a card came or went: the wave positions and back rows are measured again
local _hands: { Vector3 } = {} -- backRowHands' pooled answer
local _boothSlots: { [number]: { Slot } } = {} -- booth -> its fans in FanIndex order (measureLayout)
local _visors = 0 -- LoopVisors shown now (at most Story.VisorMax)
local _showGui: ScreenGui? = nil
local _loopedSeen = -1 -- the LoopedFans and FreedFans hooks last written
local _freedSeen = -1
local _loopTint = Color3.new(1, 1, 1) -- Palette LoopTint (read at init)

-- Small helpers --------------------------------------------------------------------------------------

local function capFor(low: number, mid: number, high: number): number
	local quality = ClientState.quality()
	if quality == Qualities.Low then
		return low
	elseif quality == Qualities.Mid then
		return mid
	end
	return high
end

-- The booth the crowd centres on: yours, else the first booth a solo player gets.
local function centreBooth(): number
	local own = ClientState.boothIndex()
	return if own > 0 then own else Balance.Stage.AssignOrder[1]
end

local function animatedBooth(booth: number): boolean
	if ClientState.quality() ~= Qualities.Low then
		return true
	end
	return math.abs(booth - centreBooth()) <= Balance.Fx.NeighbourBoothsMid
end

local function clientFx(booth: number): Instance?
	local model = ClientState.booth(booth)
	if model == nil then
		return nil
	end
	local existing = model:FindFirstChild(CLIENT_FX)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = CLIENT_FX
	folder.Parent = model
	return folder
end

-- 1 on the beat (phase 0), 0 half a beat later: the crowd dips on the beat.
local function dipCurve(phase: number): number
	return (1 + math.cos(FULL_TURN * phase)) / 2
end

-- A hop over u in 0..1: 0 at both ends, height at the middle.
local function hopCurve(height: number, u: number): number
	return height * HOP_SHAPE * u * (1 - u)
end

-- curve sampled at u (0..1 along it), linearly between its even samples.
local function curveAt(curve: { number }, u: number): number
	local count = #curve
	if count == 0 then
		return 0
	end
	local position = math.clamp(u, 0, 1) * (count - 1)
	local index = math.floor(position)
	local after = math.min(index + 2, count)
	local alpha = position - index
	return curve[index + 1] + (curve[after] - curve[index + 1]) * alpha
end

local function imageFor(variant: string, up: boolean): string?
	local suffix = if up then Assets.ImpostorUpSuffix else Assets.ImpostorSwaySuffix
	local image = Assets.Images[Assets.ImpostorPrefix .. variant .. suffix]
	return if image ~= nil and image ~= "" then image else nil
end

-- Booth moods ----------------------------------------------------------------------------------------

local function liveCue(info: ClientState.CueInfo?): ClientState.CueInfo?
	return if info ~= nil and info.current then info else nil
end

-- A booth's drop cue (or the headline's, HEADLINE), read once per beat, drop event or track:
-- ClientState builds a new CueInfo on every call, so the per-frame moods read this cache.
local function cachedCue(index: number): ClientState.CueInfo?
	local cached = _cueCache[index]
	if cached == nil then
		local info = if index == HEADLINE
			then ClientState.headlineCue()
			else ClientState.dropCue(index)
		cached = if info then info else false
		_cueCache[index] = cached
	end
	return if cached then cached else nil
end

-- The Showtime mood asked for key (a booth, or ALL_BOOTHS) if it still runs; one whose untilBeat
-- passed, or whose track clock changed, is dropped.
local function liveShowMood(key: number, beat: number, track: number): ShowMood?
	local mood = _showMoods[key]
	if mood == nil then
		return nil
	end
	local untilBeat = mood.untilBeat
	if mood.track ~= track or (untilBeat ~= nil and beat >= untilBeat) then
		_showMoods[key] = nil
		return nil
	end
	return mood
end

-- A story scene's mood on a booth: its own, else every booth's (kept until the scene clears it).
local function stickyMoodOf(booth: number): ShowMood?
	return _stickyMoods[booth] or _stickyMoods[ALL_BOOTHS]
end

-- The Showtime mood in force on a booth now: a story scene's, else its own, else every booth's.
local function showMoodOf(booth: number, beat: number): ShowMood?
	local sticky = stickyMoodOf(booth)
	if sticky then
		return sticky
	end
	local track = ClientState.trackStart()
	return liveShowMood(booth, beat, track) or liveShowMood(ALL_BOOTHS, beat, track)
end

local function moodOf(booth: number, now: number): Mood
	local mood = _moods[booth]
	if mood == nil then
		mood = {
			animated = true,
			armed = false,
			hush = false,
			dropping = false,
			up = false,
			amplitude = 0,
			jump = 0,
			field = 1,
			key = KEY_GROOVE,
			show = nil,
			showStart = 0,
			hey = false,
		}
		_moods[booth] = mood
	end
	local beat = ClientState.beatNow()
	local cue = liveCue(cachedCue(booth))
	local headline = liveCue(cachedCue(HEADLINE))
	local dropping = (cue ~= nil and cue.running) or (headline ~= nil and headline.running)
	local armed = not dropping
		and (
			(cue ~= nil and not cue.running and beat < cue.startBeat)
			or (headline ~= nil and not headline.running and beat < headline.startBeat)
		)
	local hush = (_hushUntil[booth] or 0) > now or (_hushUntil[HEADLINE] or 0) > now
	local cheer = _cheers[booth]
	local rolling = cheer ~= nil
		and cheer.track == ClientState.trackStart()
		and beat >= cheer.from
		and beat < cheer.untilBeat
	local rm = ClientState.reducedMotion()
	local tier = RhythmMath.comboTier(ClientState.boothNum(booth, Attr.Combo))
	local drop = armed or dropping or hush
	local show = if drop then nil else showMoodOf(booth, beat)
	local own = booth == ClientState.boothIndex()
	mood.animated = animatedBooth(booth)
	mood.armed = armed
	mood.hush = hush
	mood.dropping = dropping
	mood.up = armed or dropping or hush or rolling or (_upUntil[booth] or 0) > now
	mood.amplitude = (tier / #Content.ComboTiers) * (if rm then Crowd.RmBobFactor else 1)
	mood.jump = 0
	mood.show = if show then show.row else nil
	mood.showStart = if show then show.startBeat else 0
	mood.hey = not drop and show == nil and own and _zoneOn
	local jumpAt = math.max(_jumpAt[booth] or -math.huge, _jumpAt[HEADLINE] or -math.huge)
	local period = ClientState.period()
	if not rm and period > 0 then
		local u = (now - jumpAt) / period
		if u >= 0 and u < 1 then
			mood.jump = Crowd.JumpStuds * HOP_SHAPE * u * (1 - u)
		end
	end
	mood.field = if hush then 0 elseif armed then Crowd.ArmedFieldBobFactor else 1
	local base = KEY_GROOVE
	if rolling then
		base = KEY_CHEER
	elseif mood.hey then
		local hey = Content.CrowdMoodById[MOOD_HEY]
		base = if hey then hey.nearKey else KEY_FIST
	elseif _bossWin and own then
		base = KEY_FIST
	end
	if dropping then
		mood.key = KEY_DANCE
	elseif armed or hush then
		mood.key = KEY_CHEER
	elseif show then
		-- the wave's clip plays only where it passes: underneath, the booth's own loop
		mood.key = if show.row.upOn == Values.MoodUpWave then base else show.row.nearKey
	else
		mood.key = base
	end
	return mood
end

-- Beats since the wave's front passed this fan (0..1 while it is in the wave), or -1.
local function waveSince(slot: Slot, mood: Mood, beat: number): number
	local show = mood.show
	if show == nil or show.upOn ~= Values.MoodUpWave or Showtime.WaveBeatsAcross <= 0 then
		return -1
	end
	local since = beat - mood.showStart - slot.wavePos * Showtime.WaveBeatsAcross
	return if since >= 0 and since < 1 then since else -1
end

-- A HEY beat of In The Zone (every Showtime.ZoneHeyEvery heard beats).
local function heyBeat(beat: number): boolean
	return Showtime.ZoneHeyEvery > 0 and math.floor(beat) % Showtime.ZoneHeyEvery == 0
end

-- The freed hop's progress, 0..1 over Story.FreedHopBeats from the fan's loop breaking, or -1.
local function freedSince(slot: Slot, now: number): number
	if slot.freedAt == NOT_FREED then
		return -1
	end
	local period = ClientState.period()
	local beat = if period > 0 then period else SECONDS_PER_MINUTE / Story.LoopBpm
	local u = (now - slot.freedAt) / (Story.FreedHopBeats * beat)
	if u >= 1 then
		slot.freedAt = NOT_FREED
		return -1
	end
	return u
end

-- Whether a fan has its hands up now: never while looped; while its freed hop runs; the booth's
-- moment (a drop, the roll call, a combo step), else its Showtime mood's upOn, else the zone's HEY
-- beats.
local function slotUp(slot: Slot, mood: Mood, beat: number): boolean
	if slot.looped then
		return false
	end
	if mood.up or freedSince(slot, os.clock()) >= 0 then
		return true
	end
	local show = mood.show
	local upOn = if show then show.upOn elseif mood.hey then Values.MoodUpHey else nil
	if upOn == Values.MoodUpNever then
		return false
	elseif upOn == Values.MoodUpBeat then
		return true
	elseif upOn == Values.MoodUpHey then
		return heyBeat(beat)
	elseif upOn == Values.MoodUpWave then
		return waveSince(slot, mood, beat) >= 0
	elseif upOn == Values.MoodUpNone then
		-- FD3.7: the phone sway raises the impostors' hands on Low, where no phone lights show
		return ClientState.quality() == Qualities.Low
	end
	return false
end

-- A mid or impostor fan's show hop now: on every beat of a hopping mood, or as the wave passes it.
local function slotHop(slot: Slot, mood: Mood, beat: number, phase: number): number
	local show = mood.show
	if show == nil or not show.hop or ClientState.reducedMotion() then
		return 0
	end
	if show.upOn == Values.MoodUpWave then
		local since = waveSince(slot, mood, beat)
		return if since >= 0 then hopCurve(Crowd.JumpStuds, since) else 0
	end
	return hopCurve(Crowd.JumpStuds, phase)
end

-- The near clip a fan plays now: Crowd_Run while it runs in, the wave's clip where it passes, else
-- its booth's loop.
local function slotKey(slot: Slot, mood: Mood, beat: number): string
	if slot.runAt ~= NOT_RUNNING then
		return KEY_RUN
	end
	local show = mood.show
	if show and show.upOn == Values.MoodUpWave and waveSince(slot, mood, beat) >= 0 then
		return show.nearKey
	end
	return mood.key
end

-- Near rigs and mid poses --------------------------------------------------------------------------

local function newRig(variant: string): NearRig?
	local template = _rigTemplates[variant]
	if template == nil then
		return nil
	end
	local model = template:Clone()
	local root = model:FindFirstChild(ROOT_NAME)
	local body = model:FindFirstChild(BODY_NAME)
	local animator = model:FindFirstChildWhichIsA("Animator", true)
	if
		root == nil
		or not root:IsA("BasePart")
		or body == nil
		or not body:IsA("BasePart")
		or animator == nil
	then
		model:Destroy()
		_rigTemplates[variant] = nil -- a broken template skips the tier (D2)
		return nil
	end
	local hand = model:FindFirstChild(RIGHT_HAND, true)
	local box, size = model:GetBoundingBox()
	_rigCount += 1
	return {
		variant = variant,
		model = model,
		root = root,
		body = body,
		bodyOffset = root.CFrame:ToObjectSpace(body.CFrame),
		binding = AnimSync.bind(animator :: Animator),
		hand = if hand and hand:IsA("Bone") then hand else nil,
		slot = nil,
		key = nil,
		frozen = false,
		visor = nil,
		visorTop = box.Position.Y + size.Y / 2 - body.Position.Y,
	}
end

-- A near rig's LoopVisor on or off (built on first use; at most Story.VisorMax shown at once).
local function setVisor(rig: NearRig, on: boolean)
	local visor = rig.visor
	local shown = visor ~= nil and visor.Enabled
	if on == shown then
		return
	end
	if on then
		if _visors >= Story.VisorMax then
			return
		end
		if visor == nil then
			local built = ClientState.buildVisor(rig.body, rig.visorTop, 1)
			built.Parent = rig.model
			rig.visor = built
			visor = built
		end
		(visor :: BillboardGui).Enabled = true
		_visors += 1
	elseif visor then
		visor.Enabled = false
		_visors -= 1
	end
end

local function newPose(variant: string): MidPose?
	local template = _poseTemplates[variant]
	if template == nil then
		return nil
	end
	local model = template:Clone()
	local body = model:FindFirstChild(BODY_NAME)
	if body == nil or not body:IsA("BasePart") then
		model:Destroy()
		_poseTemplates[variant] = nil
		return nil
	end
	-- The pose's feet: the Body's bottom centre (its pivot sits at the Body centre, 2.25 up).
	local feet = body.CFrame * CFrame.new(0, -body.Size.Y / 2, 0)
	_poseCount += 1
	return {
		variant = variant,
		model = model,
		body = body,
		feetToBody = feet:ToObjectSpace(body.CFrame),
		slot = nil,
	}
end

local function takeRig(variant: string): NearRig?
	local pool = _rigPool[variant]
	if pool and #pool > 0 then
		return table.remove(pool)
	end
	if _rigCount >= Crowd.NearRigsHigh then
		return nil
	end
	return newRig(variant)
end

local function takePose(variant: string): MidPose?
	local pool = _posePool[variant]
	if pool and #pool > 0 then
		return table.remove(pool)
	end
	if _poseCount >= Crowd.MidPoolHigh then
		return nil
	end
	return newPose(variant)
end

local function parkRig(rig: NearRig)
	setVisor(rig, false)
	AnimSync.freeze(rig.binding, false)
	AnimSync.stopAll(rig.binding)
	rig.slot = nil
	rig.key = nil
	rig.frozen = false
	rig.body.LocalTransparencyModifier = SHOWN
	rig.model.Parent = nil
	local pool = _rigPool[rig.variant] or {}
	_rigPool[rig.variant] = pool
	table.insert(pool, rig)
end

local function parkPose(pose: MidPose)
	pose.slot = nil
	pose.body.LocalTransparencyModifier = SHOWN
	pose.model.Parent = nil
	local pool = _posePool[pose.variant] or {}
	_posePool[pose.variant] = pool
	table.insert(pool, pose)
end

-- The near loop of a rig's booth (each fan sits at its own whole beat of the loop).
local function playRigLoop(rig: NearRig, key: string)
	local slot = rig.slot
	if slot == nil or rig.key == key then
		return
	end
	rig.key = key
	AnimSync.playLoop(rig.binding, key, slot.fanIndex)
end

-- The lost pelvis height of a near rig now: the jump's hop while Crowd_Jump plays, else a dip on
-- each beat of its looped clip.
local function pelvisOffset(rig: NearRig): number
	local shotRow, shotTrack = AnimSync.shot(rig.binding, KEY_JUMP)
	if shotRow ~= nil and shotRow.key == KEY_JUMP and shotTrack ~= nil and shotTrack.Length > 0 then
		return curveAt(Crowd.JumpHopCurve, shotTrack.TimePosition / shotTrack.Length)
	end
	local row, track = AnimSync.loop(rig.binding)
	if row == nil or track == nil or track.Length <= 0 or not track.IsPlaying then
		return 0
	end
	local depth = Crowd.HipBobStuds[row.key]
	if depth == nil then
		return 0
	end
	local clipBeat = track.TimePosition / (track.Length / row.beatsPerLoop)
	local offset = -depth * dipCurve(clipBeat % 1)
	return if ClientState.reducedMotion() then offset * Crowd.RmBobFactor else offset
end

-- Cards ---------------------------------------------------------------------------------------------

local function setCardHidden(slot: Slot, hidden: boolean)
	local value = if hidden then HIDDEN else SHOWN
	local decal = slot.decal
	if decal and decal.LocalTransparencyModifier ~= value then
		decal.LocalTransparencyModifier = value
	end
	if slot.card.LocalTransparencyModifier ~= value then
		slot.card.LocalTransparencyModifier = value
	end
end

-- Swaps a card between its _Sway and _Up images (through StageFx's flash governor when it runs).
local function setCardUp(slot: Slot, up: boolean)
	local decal = slot.decal
	if slot.up == up or decal == nil or decal.Texture == "" then
		return
	end
	local image = imageFor(slot.variant, up)
	if image == nil then
		return
	end
	local flash = _flash
	if flash and not flash("booth" .. slot.booth) then
		return
	end
	slot.up = up
	decal.Texture = image
end

-- How see-through a fan is drawn while it fades in (Reduced Motion's run-in): its clone's body, or
-- its card while it is an impostor.
local function setSlotFade(slot: Slot, amount: number)
	local rig, pose = slot.rig, slot.pose
	if rig then
		if rig.body.LocalTransparencyModifier ~= amount then
			rig.body.LocalTransparencyModifier = amount
		end
	elseif pose then
		if pose.body.LocalTransparencyModifier ~= amount then
			pose.body.LocalTransparencyModifier = amount
		end
	else
		local decal = slot.decal
		if decal and decal.LocalTransparencyModifier ~= amount then
			decal.LocalTransparencyModifier = amount
		end
		if slot.card.LocalTransparencyModifier ~= amount then
			slot.card.LocalTransparencyModifier = amount
		end
	end
end

local function setTier(slot: Slot, tier: number)
	if slot.tier == tier then
		return
	end
	local rig = slot.rig
	if rig then
		slot.rig = nil
		parkRig(rig)
	end
	local pose = slot.pose
	if pose then
		slot.pose = nil
		parkPose(pose)
	end
	slot.tier = TIER_IMPOSTOR
	setCardHidden(slot, slot.waiting)
	if tier == TIER_IMPOSTOR then
		return
	end
	local folder = clientFx(slot.booth)
	if folder == nil then
		return
	end
	if tier == TIER_NEAR then
		local taken = takeRig(slot.variant)
		if taken == nil then
			return
		end
		taken.slot = slot
		taken.model.Name = string.format(FAN_NAME, slot.fanIndex, NEAR_SUFFIX)
		taken.root.CFrame = slot.feet
		taken.body.CFrame = slot.feet * taken.bodyOffset
		taken.model.Parent = folder
		slot.rig = taken
		local mood = _moods[slot.booth]
		playRigLoop(
			taken,
			if slot.looped
				then KEY_GROOVE
				elseif slot.runAt ~= NOT_RUNNING then KEY_RUN
				elseif mood then mood.key
				else KEY_GROOVE
		)
		if slot.looped or (mood and mood.hush) then
			taken.frozen = true
			AnimSync.freeze(taken.binding, true)
		end
		setVisor(taken, slot.looped)
	else
		local taken = takePose(slot.variant)
		if taken == nil then
			return
		end
		taken.slot = slot
		taken.model.Name = string.format(FAN_NAME, slot.fanIndex, MID_SUFFIX)
		taken.body.CFrame = slot.feet * taken.feetToBody
		taken.model.Parent = folder
		slot.pose = taken
	end
	slot.tier = tier
	setCardHidden(slot, true)
end

local function isVisible(slot: Slot): boolean
	local decal = slot.decal
	if decal and decal.Transparency < 1 then
		return true
	end
	return slot.card.Transparency < 1
end

-- A run-in ends: the fan stands at rest, fully shown.
local function endRun(slot: Slot)
	if slot.runAt == NOT_RUNNING then
		return
	end
	slot.runAt = NOT_RUNNING
	if slot.runFade then
		slot.runFade = false
		if slot.tier == TIER_IMPOSTOR then
			setCardHidden(slot, false)
		else
			setSlotFade(slot, SHOWN)
		end
	end
end

local function onVisibility(slot: Slot)
	local visible = isVisible(slot)
	if visible == slot.visible then
		return
	end
	slot.visible = visible
	if not visible then
		endRun(slot)
		slot.waiting = false
		setTier(slot, TIER_IMPOSTOR) -- a hidden fan leaves its clone at once, never at the next bar
		slot.card.CFrame = slot.rest
		setCardUp(slot, false)
		return
	end
	local list = _arrivals[slot.booth] or {}
	_arrivals[slot.booth] = list
	table.insert(list, slot) -- onRender decides: a run-in, a wait, or just there (a join)
	_reassignPending = true
end

local function addCard(instance: Instance)
	if not instance:IsA("BasePart") or _slots[instance] ~= nil then
		return
	end
	local booth =
		ClientState.whole(instance:GetAttribute(Attr.BoothIndex), 1, Balance.Stage.BoothCount)
	local fanIndex = ClientState.finite(instance:GetAttribute(Attr.FanIndex))
	local variant = instance:GetAttribute(Attr.Variant)
	if booth == nil or fanIndex == nil or type(variant) ~= "string" then
		return
	end
	local found = instance:FindFirstChild(Assets.ImpostorDecal)
	local decal = if found and found:IsA("Decal") then found else nil
	local slot: Slot = {
		card = instance,
		decal = decal,
		booth = booth,
		fanIndex = fanIndex,
		variant = variant,
		rest = instance.CFrame,
		feet = instance.CFrame * CFrame.new(0, -instance.Size.Y / 2, 0),
		visible = false,
		tier = TIER_IMPOSTOR,
		rig = nil,
		pose = nil,
		sway = (fanIndex * GOLDEN + booth * GOLDEN * GOLDEN) % 1,
		up = false,
		tilt = 0,
		distance = math.huge,
		connections = {},
		wavePos = 0,
		backRow = false,
		waiting = false,
		runAt = NOT_RUNNING,
		runSeconds = 0,
		runFrom = Vector3.zero,
		runYaw = 0,
		runFade = false,
		looped = false,
		freedAt = NOT_FREED,
		tinted = false,
		decalColour = if decal then decal.Color3 else Color3.new(1, 1, 1),
	}
	_slots[instance] = slot
	slot.visible = isVisible(slot)
	local function changed()
		onVisibility(slot)
	end
	table.insert(
		slot.connections,
		instance:GetPropertyChangedSignal("Transparency"):Connect(changed)
	)
	if decal then
		table.insert(
			slot.connections,
			decal:GetPropertyChangedSignal("Transparency"):Connect(changed)
		)
	end
	_reassignPending = true
	_layoutDirty = true
end

local function removeCard(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local slot = _slots[instance]
	if slot == nil then
		return
	end
	_slots[instance] = nil
	slot.waiting = false
	slot.runAt = NOT_RUNNING
	setTier(slot, TIER_IMPOSTOR)
	for _, connection in slot.connections do
		connection:Disconnect()
	end
	_layoutDirty = true
end

-- Each booth's pit measured from its cards: every fan's place across it (the wave runs left to
-- right, world +x being the camera's right) and the back row (furthest behind along the cards' own
-- facing, nearest the camera: FD3.7's z -6 row).
local function measureLayout()
	_layoutDirty = false
	local minX: { [number]: number } = {}
	local maxX: { [number]: number } = {}
	local backmost: { [number]: number } = {}
	for _, slot in _slots do
		local position = slot.rest.Position
		local behind = -position:Dot(slot.rest.LookVector)
		minX[slot.booth] = math.min(minX[slot.booth] or math.huge, position.X)
		maxX[slot.booth] = math.max(maxX[slot.booth] or -math.huge, position.X)
		backmost[slot.booth] = math.max(backmost[slot.booth] or -math.huge, behind)
	end
	for _, list in _boothSlots do
		table.clear(list)
	end
	for _, slot in _slots do
		local position = slot.rest.Position
		local span = maxX[slot.booth] - minX[slot.booth]
		slot.wavePos = if span > 0 then (position.X - minX[slot.booth]) / span else 0
		local behind = -position:Dot(slot.rest.LookVector)
		slot.backRow = backmost[slot.booth] - behind <= slot.card.Size.X / 2
		local list = _boothSlots[slot.booth] or {}
		_boothSlots[slot.booth] = list
		table.insert(list, slot)
	end
	for _, list in _boothSlots do
		table.sort(list, function(a: Slot, b: Slot): boolean
			return a.fanIndex < b.fanIndex
		end)
	end
end

-- Run-ins --------------------------------------------------------------------------------------------

-- A fan runs in from `from` (RUN_SIDES: x = its booth's centre +- Showtime.RunInStuds on its own
-- side; RUN_BACK: Showtime.RunInStuds behind it) over Showtime.RunInBeats; under Reduced Motion it
-- fades in where it stands.
local function startRun(slot: Slot, from: string)
	slot.waiting = false
	local seconds = Showtime.RunInBeats * ClientState.period()
	if seconds <= 0 then
		setCardHidden(slot, slot.tier ~= TIER_IMPOSTOR)
		return -- no clock to run on: it is simply there
	end
	slot.runAt = os.clock()
	slot.runSeconds = seconds
	slot.runFade = ClientState.reducedMotion()
	local rest = slot.rest
	local offset = -rest.LookVector * Showtime.RunInStuds
	if from == RUN_SIDES then
		local cx = ClientState.boothCentreX(slot.booth) or rest.Position.X
		local side = if rest.Position.X < cx then -1 else 1
		offset = Vector3.new(cx + side * Showtime.RunInStuds - rest.Position.X, 0, 0)
	end
	slot.runFrom = Vector3.new(offset.X, 0, offset.Z)
	-- The turn from its rest facing to the way it runs (toward rest): it turns back as it arrives.
	local look = rest.LookVector
	local travel = -slot.runFrom
	slot.runYaw = 0
	if travel.Magnitude > 0 then
		local relative = math.atan2(-travel.X, -travel.Z) - math.atan2(-look.X, -look.Z)
		slot.runYaw = (relative + math.pi) % FULL_TURN - math.pi
	end
	if slot.runFade then
		if slot.tier == TIER_IMPOSTOR then
			setCardHidden(slot, true)
		else
			setSlotFade(slot, HIDDEN)
		end
	elseif slot.tier == TIER_IMPOSTOR then
		setCardHidden(slot, false)
	end
end

-- A field row the server newly shows rises out of the floor by its own height over
-- Showtime.RunInBeats (a fade under Reduced Motion).
local function startRise(row: FieldRow)
	row.waiting = false
	local seconds = Showtime.RunInBeats * ClientState.period()
	local strip = row.strip
	if seconds <= 0 then
		if strip then
			strip.LocalTransparencyModifier = SHOWN
		end
		return
	end
	row.riseAt = os.clock()
	row.riseSeconds = seconds
	row.riseFade = ClientState.reducedMotion()
	if strip then
		strip.LocalTransparencyModifier = if row.riseFade then HIDDEN else SHOWN
	end
end

-- A fan or row shown while its booth holds its arrivals waits hidden for runIn.
local function waitSlot(slot: Slot)
	slot.waiting = true
	setCardHidden(slot, true)
	setTier(slot, TIER_IMPOSTOR)
end

local function waitRow(row: FieldRow)
	row.waiting = true
	local strip = row.strip
	if strip then
		strip.LocalTransparencyModifier = HIDDEN
	end
end

local function showWaiting(booth: number)
	for _, slot in _slots do
		if slot.booth == booth and slot.waiting then
			slot.waiting = false
			setCardHidden(slot, false)
			_reassignPending = true
		end
	end
	for _, row in _rows do
		if row.booth == booth and row.waiting then
			row.waiting = false
			local strip = row.strip
			if strip then
				strip.LocalTransparencyModifier = SHOWN
			end
		end
	end
end

-- A booth's rises count as gameplay once its owner's profile (the Fans attribute) has been there
-- for Showtime.RunInSettleSeconds: a join's or an owner change's own rises land before that.
local function settledOwner(booth: number, owner: number): boolean
	return owner > 0
		and _settled[booth] == owner
		and os.clock() - (_settledAt[booth] or math.huge) >= Showtime.RunInSettleSeconds
end

-- The arrivals of this frame: a booth's newly shown fans and rows run in or wait when its owner's
-- profile was already there (a gameplay rise), and simply stand there at a join or an owner change
-- (run S2's issue #7) or on a booth that is not animated. A fan already running keeps its path
-- through a tier change at a bar line: the run lives on the slot, not on its clone.
local function settleArrivals()
	for booth, list in _arrivals do
		if #list > 0 then
			local owner = ClientState.boothOwner(booth)
			local live = settledOwner(booth, owner) and animatedBooth(booth)
			for _, slot in list do
				if slot.visible and live and slot.runAt == NOT_RUNNING then
					if _held[booth] then
						waitSlot(slot)
					else
						startRun(slot, RUN_SIDES)
					end
				end
			end
			table.clear(list)
		end
	end
	for booth, list in _rowArrivals do
		if #list > 0 then
			local owner = ClientState.boothOwner(booth)
			local live = settledOwner(booth, owner) and animatedBooth(booth)
			for _, row in list do
				if row.visible and live then
					if _held[booth] then
						waitRow(row)
					else
						startRise(row)
					end
				end
			end
			table.clear(list)
		end
	end
	-- A booth's owner counts as settled once the profile's Fans attribute is there; its rises are
	-- gameplay Showtime.RunInSettleSeconds after that (settledOwner).
	for booth = 1, Balance.Stage.BoothCount do
		local owner = ClientState.boothOwner(booth)
		if owner <= 0 then
			_settled[booth] = nil
			_settledAt[booth] = nil
		elseif _settled[booth] ~= owner then
			local player = Players:GetPlayerByUserId(owner)
			if player and player:GetAttribute(Attr.Fans) ~= nil then
				_settled[booth] = owner
				_settledAt[booth] = os.clock()
			end
		end
	end
end

-- Field rows ----------------------------------------------------------------------------------------

local function rowVisible(row: FieldRow): boolean
	local strip = row.strip
	return strip == nil or strip.Transparency < 1
end

local function onRowVisibility(row: FieldRow)
	local visible = rowVisible(row)
	if visible == row.visible then
		return
	end
	row.visible = visible
	if not visible then
		row.waiting = false
		row.riseAt = NOT_RUNNING
		local strip = row.strip
		if strip then
			strip.LocalTransparencyModifier = SHOWN
		end
		return
	end
	local list = _rowArrivals[row.booth] or {}
	_rowArrivals[row.booth] = list
	table.insert(list, row)
end

local function addRow(instance: Instance)
	if not instance:IsA("BasePart") or _rows[instance] ~= nil then
		return
	end
	local rowNumber = ClientState.finite(instance:GetAttribute(Attr.Row))
	local boothModel = instance:FindFirstAncestorWhichIsA("Model")
	local booth = if boothModel
		then ClientState.whole(
			boothModel:GetAttribute(Attr.BoothIndex),
			1,
			Balance.Stage.BoothCount
		)
		else nil
	if rowNumber == nil or booth == nil then
		return
	end
	local strip = instance:FindFirstChildWhichIsA("Texture")
	local row: FieldRow = {
		part = instance,
		strip = strip,
		booth = booth,
		row = rowNumber,
		rest = instance.CFrame,
		moved = false,
		visible = false,
		waiting = false,
		riseAt = NOT_RUNNING,
		riseSeconds = 0,
		riseFade = false,
		connection = nil,
	}
	row.visible = rowVisible(row)
	if strip then
		row.connection = strip:GetPropertyChangedSignal("Transparency"):Connect(function()
			onRowVisibility(row)
		end)
	end
	_rows[instance] = row
end

local function removeRow(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local row = _rows[instance]
	if row then
		_rows[instance] = nil
		local connection = row.connection
		if connection then
			connection:Disconnect()
		end
	end
end

-- Tier assignment (D2) ------------------------------------------------------------------------------

-- Gives tier to the first cap candidates in rank order; a slot already in it keeps it while its rank
-- is within cap + Crowd.LodHysteresisRanks.
local function pick(candidates: { Slot }, cap: number, tier: number, chosen: { [Slot]: boolean })
	local count = 0
	for rank, slot in candidates do
		if count >= cap then
			break
		end
		if slot.tier == tier and rank <= cap + Crowd.LodHysteresisRanks then
			chosen[slot] = true
			count += 1
		end
	end
	for _, slot in candidates do
		if count >= cap then
			break
		end
		if not chosen[slot] then
			chosen[slot] = true
			count += 1
		end
	end
end

local function reassign()
	_reassignPending = false
	local mode = ClientState.cameraMode()
	local wide = mode == Modes.Wide or mode == Modes.Lineup
	local centre = centreBooth()
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local ranked: { Slot } = {}
	for _, slot in _slots do
		if slot.visible and not slot.waiting then
			slot.distance = (slot.feet.Position - eye).Magnitude
			table.insert(ranked, slot)
		end
	end
	table.sort(ranked, function(a: Slot, b: Slot): boolean
		local aCentre, bCentre = a.booth == centre, b.booth == centre
		if aCentre ~= bCentre then
			return aCentre
		end
		if a.distance ~= b.distance then
			return a.distance < b.distance
		end
		if a.booth ~= b.booth then
			return a.booth < b.booth
		end
		return a.fanIndex < b.fanIndex
	end)
	local near: { [Slot]: boolean } = {}
	local mid: { [Slot]: boolean } = {}
	if not wide then
		local nearCandidates: { Slot } = {}
		for _, slot in ranked do
			if slot.distance <= Crowd.NearMaxDistance and _rigTemplates[slot.variant] ~= nil then
				table.insert(nearCandidates, slot)
			end
		end
		-- On effects Low the story's animated actors share the Animator budget: each one on stage
		-- takes a near fan's rig (playtest #1: 6 near fans + the DJ + 2 actors broke the cap of 8).
		local nearCap = capFor(Crowd.NearRigsLow, Crowd.NearRigsMid, Crowd.NearRigsHigh)
		if ClientState.quality() == Qualities.Low then
			nearCap = math.max(0, nearCap - ClientState.storyRigs())
		end
		pick(nearCandidates, nearCap, TIER_NEAR, near)
		local midCandidates: { Slot } = {}
		for _, slot in ranked do
			if
				not near[slot]
				and math.abs(slot.booth - centre) <= Crowd.MidBoothRadius
				and _poseTemplates[slot.variant] ~= nil
			then
				table.insert(midCandidates, slot)
			end
		end
		pick(
			midCandidates,
			capFor(Crowd.MidPoolLow, Crowd.MidPoolMid, Crowd.MidPoolHigh),
			TIER_MID,
			mid
		)
	end
	-- Demote first, so the clones it frees can serve the promotions.
	for _, slot in _slots do
		local want = if near[slot] then TIER_NEAR elseif mid[slot] then TIER_MID else TIER_IMPOSTOR
		if slot.tier ~= want and slot.tier ~= TIER_IMPOSTOR then
			setTier(slot, TIER_IMPOSTOR)
		end
	end
	for slot in near do
		setTier(slot, TIER_NEAR)
	end
	for slot in mid do
		setTier(slot, TIER_MID)
	end
end

-- Events ---------------------------------------------------------------------------------------------

local function boothsOf(event: DropEvent): { number }
	if event.headline then
		local all: { number } = {}
		for index = 1, Balance.Stage.BoothCount do
			table.insert(all, index)
		end
		return all
	end
	return { event.boothIndex }
end

local function onDrop(event: DropEvent)
	table.clear(_cueCache) -- a phase changed: the moods read the cues again
	local key = if event.headline then HEADLINE else event.boothIndex
	local now = os.clock()
	if event.phase == Phases.Hush then
		_hushUntil[key] = now + Balance.Hush.Seconds + Balance.Hush.DimSeconds
	elseif event.phase == Phases.Start then
		_hushUntil[key] = nil
		if not event.late then
			_jumpAt[key] = now
		end
		local booths = boothsOf(event)
		for _, slot in _slots do
			local rig = slot.rig
			if rig and table.find(booths, slot.booth) then
				if rig.frozen then
					rig.frozen = false
					AnimSync.freeze(rig.binding, false)
				end
				playRigLoop(rig, KEY_DANCE)
				if not event.late then
					AnimSync.cueFrom(rig.binding, KEY_JUMP, event.startBeat)
				end
			end
		end
	elseif event.phase == Phases.End then
		_hushUntil[key] = nil
	end
end

-- A booth's combo tier rising: its near fans fist-pump once on the next beat, the rest raise their
-- hands for a beat. Any change of its owner starts the settle window again (settledOwner), also one
-- this client only sees as a flicker within a frame: the owner leaving and taking the booth straight
-- back (Studio's Rejoin) keeps the Fans attribute, so polling alone would miss it.
local function onBoothAttribute(booth: number, name: string)
	if name == Attr.OwnerUserId then
		_settled[booth] = nil
		_settledAt[booth] = nil
		return
	end
	if name ~= Attr.Combo then
		return
	end
	local tier = RhythmMath.comboTier(ClientState.boothNum(booth, Attr.Combo))
	local previous = _lastTier[booth] or tier
	_lastTier[booth] = tier
	if tier <= previous or not ClientState.hasClock() then
		return
	end
	_upUntil[booth] = os.clock() + ClientState.period()
	if ClientState.reducedMotion() then
		return -- Reduced Motion maps Crowd_FistPump onto Crowd_Groove: the raised hands are enough
	end
	local nextBeat = math.floor(ClientState.beatNow()) + 1
	for _, slot in _slots do
		local rig = slot.rig
		if rig and slot.booth == booth then
			AnimSync.cue(rig.binding, KEY_FIST, nextBeat)
		end
	end
end

-- Moving Day: the booth's near fans cheer through the roll call (one gear per beat, or per
-- Fx.RmRollCallBeats under Reduced Motion), on one track clock only. A swap past the old track's
-- end (heard on its closing beats, or in the coming track's Gap when the clock moved first) cheers
-- on beats 0.. of the coming track, as StageFx's roll call does.
local function onSwap(booth: number)
	local model = ClientState.booth(booth)
	local gear = if model then model:FindFirstChild("Gear") else nil
	local pieces = if gear then #gear:GetChildren() else 0
	local step = if ClientState.reducedMotion() then Balance.Fx.RmRollCallBeats else 1
	local beat = ClientState.beatNow()
	if beat >= ClientState.lengthBeats() then
		_cheers[booth] = { from = 0, untilBeat = pieces * step, track = nil } -- the next clock's
		return
	end
	local first = if beat < 0 then 0 else math.floor(beat) + 1
	_cheers[booth] =
		{ from = first, untilBeat = first + pieces * step, track = ClientState.trackStart() }
end

-- Decal swaps land on beats only: at most one per card per beat (D1). In The Zone your crowd chants
-- HEY on its HEY beats (never in the hush).
local function onBeat(k: number)
	table.clear(_cueCache) -- once a beat: a cue cancelled before it starts fires no Drop event
	local now = os.clock()
	for _, slot in _slots do
		if slot.visible and slot.tier == TIER_IMPOSTOR and not slot.waiting then
			local mood = _moods[slot.booth] or moodOf(slot.booth, now)
			local up = mood.animated and slotUp(slot, mood, k)
			if slot.up ~= up and ClientState.pulseBeat(k) then
				setCardUp(slot, up)
			end
		end
	end
	if k % Crowd.ReassignBeats == 0 then
		_reassignPending = true
	end
	local own = ClientState.boothIndex()
	local ownMood = if own > 0 then _moods[own] else nil
	if ownMood and ownMood.hey and not ownMood.hush and heyBeat(k) then
		Sfx.play(SFX_HEY)
	end
end

-- Puts every card, pose and row back at rest (a quality change can leave a booth unanimated).
local function settleAll()
	for _, slot in _slots do
		if slot.tier == TIER_IMPOSTOR and slot.card.CFrame ~= slot.rest then
			slot.card.CFrame = slot.rest
		end
		setCardUp(slot, false)
	end
	for _, row in _rows do
		if row.moved then
			row.part.CFrame = row.rest
			row.moved = false
		end
	end
end

-- Showtime's hooks ---------------------------------------------------------------------------------

-- Showtime: a Content.CrowdMoods mood (moodId; nil clears) on a booth (ALL_BOOTHS, 0: every booth)
-- until heard beat untilBeat on the track clock of the call (nil: until cleared or the clock
-- changes). A booth's own mood outranks the every-booth one; drop moods outrank both. sticky (a
-- story scene's crowd step; nil clears only that kind): kept apart from the moments' moods, it
-- outranks them, outlives a clock change and decides who is looped (Looped loops everyone, any
-- other frees everyone); untilBeat is ignored for it.
function CrowdFx.showMood(booth: number, moodId: string?, untilBeat: number?, sticky: boolean?)
	local store = if sticky then _stickyMoods else _showMoods
	if moodId == nil then
		store[booth] = nil
		return
	end
	local row = Content.CrowdMoodById[moodId]
	if row == nil then
		return
	end
	store[booth] = {
		row = row,
		untilBeat = if sticky then nil else untilBeat,
		startBeat = ClientState.beatNow(),
		track = ClientState.trackStart(),
	}
end

-- Showtime: every story scene mood goes (a story play ended).
function CrowdFx.clearStoryMoods()
	table.clear(_stickyMoods)
end

-- Showtime: the booth's waiting fans (holdArrivals) run in from `from` (CrowdFx.RunFrom: "sides" or
-- "back") and its waiting field rows rise. With none waiting and none of the booth's fans running,
-- its `count` outermost visible fans run in again (a milestone at Stage.FansMax, FD3.7). Returns how
-- many fans started; 0 on a booth that is not animated.
function CrowdFx.runIn(booth: number, from: string, count: number?): number
	if not animatedBooth(booth) then
		showWaiting(booth)
		return 0
	end
	local started = 0
	-- Fans the server showed this very frame (not yet settled by onRender) are this run-in's too,
	-- unless they came with a join or an owner change.
	local owner = ClientState.boothOwner(booth)
	if settledOwner(booth, owner) then
		local pending = _arrivals[booth]
		if pending then
			for _, slot in pending do
				if slot.visible and slot.runAt == NOT_RUNNING then
					startRun(slot, from)
					started += 1
				end
			end
			table.clear(pending)
		end
		local pendingRows = _rowArrivals[booth]
		if pendingRows then
			for _, row in pendingRows do
				if row.visible and row.riseAt == NOT_RUNNING then
					startRise(row)
				end
			end
			table.clear(pendingRows)
		end
	end
	local running = false
	for _, slot in _slots do
		if slot.booth == booth then
			if slot.waiting and slot.visible then
				startRun(slot, from)
				started += 1
			elseif slot.runAt ~= NOT_RUNNING then
				running = true
			end
		end
	end
	for _, row in _rows do
		if row.booth == booth and row.waiting and row.visible then
			startRise(row)
		end
	end
	if started == 0 and not running and count and count > 0 then
		local cx = ClientState.boothCentreX(booth) or 0
		local outer: { Slot } = {}
		for _, slot in _slots do
			if slot.booth == booth and slot.visible then
				table.insert(outer, slot)
			end
		end
		table.sort(outer, function(a: Slot, b: Slot): boolean
			local aOut = math.abs(a.rest.Position.X - cx)
			local bOut = math.abs(b.rest.Position.X - cx)
			if aOut ~= bOut then
				return aOut > bOut
			end
			return a.fanIndex < b.fanIndex
		end)
		for index = 1, math.min(count, #outer) do
			startRun(outer[index], from)
			started += 1
		end
	end
	if started > 0 then
		_reassignPending = true
	end
	return started
end

-- Showtime: while held, the booth's newly shown fans and field rows wait hidden for runIn (Venue
-- Unlock runs them in from the back). Released, any still waiting simply stand there (a skip's
-- crowd at rest). The next track playing releases a hold.
function CrowdFx.holdArrivals(booth: number, held: boolean)
	if held then
		_held[booth] = true
		return
	end
	_held[booth] = nil
	showWaiting(booth)
end

-- ShowFx: where the near back-row fans' right hands are now (Crowd_Sway raises the right hand), for
-- the phone lights. A pooled list: read it before the next call.
function CrowdFx.backRowHands(booth: number): { Vector3 }
	table.clear(_hands)
	for _, slot in _slots do
		local rig = slot.rig
		local hand = if rig then rig.hand else nil
		if hand and slot.booth == booth and slot.backRow and slot.visible and not slot.waiting then
			table.insert(_hands, hand.TransformedWorldCFrame.Position)
		end
	end
	return _hands
end

-- Lifecycle -----------------------------------------------------------------------------------------

function CrowdFx.init(context: ClientState.Context)
	_showGui = context.showGui
	_loopTint = ClientState.color(LOOP_TINT)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local crowd = if assets then assets:FindFirstChild("Crowd") else nil
	for _, variant in Assets.CrowdVariants do
		local rig = if crowd then crowd:FindFirstChild(Assets.CrowdRigPrefix .. variant) else nil
		if rig and rig:IsA("Model") then
			_rigTemplates[variant] = rig
		end
		local pose = if crowd then crowd:FindFirstChild(Assets.CrowdPosePrefix .. variant) else nil
		if pose and pose:IsA("Model") then
			_poseTemplates[variant] = pose
		end
	end
	local ok, stage = pcall(require, script.Parent:FindFirstChild("StageFx") :: ModuleScript)
	if ok and type(stage) == "table" and type((stage :: any).flashAllowed) == "function" then
		_flash = (stage :: any).flashAllowed
	end
	local tags = Content.Tags
	for _, card in CollectionService:GetTagged(tags.CrowdFan) do
		addCard(card)
	end
	CollectionService:GetInstanceAddedSignal(tags.CrowdFan):Connect(addCard)
	CollectionService:GetInstanceRemovedSignal(tags.CrowdFan):Connect(removeCard)
	for _, row in CollectionService:GetTagged(tags.CrowdField) do
		addRow(row)
	end
	CollectionService:GetInstanceAddedSignal(tags.CrowdField):Connect(addRow)
	CollectionService:GetInstanceRemovedSignal(tags.CrowdField):Connect(removeRow)
	for index = 1, Balance.Stage.BoothCount do
		_lastTier[index] = RhythmMath.comboTier(ClientState.boothNum(index, Attr.Combo))
	end
	ClientState.Drop:Connect(onDrop)
	ClientState.Beat:Connect(onBeat)
	ClientState.Swap:Connect(onSwap)
	ClientState.BoothAttribute:Connect(onBoothAttribute)
	ClientState.CameraMode:Connect(function()
		_reassignPending = true
	end)
	ClientState.OwnBooth:Connect(function()
		settleAll() -- on Low the animated booths follow yours
		_reassignPending = true
	end)
	ClientState.Quality:Connect(function()
		settleAll()
		_reassignPending = true
	end)
	ClientState.StoryRigs:Connect(function()
		-- one reassign when the actors change (scenes have no bar lines); Low only
		if ClientState.quality() == Qualities.Low then
			_reassignPending = true
		end
	end)
	ClientState.Track:Connect(function()
		_bossWin = false
		table.clear(_hushUntil)
		table.clear(_cueCache)
		-- A cheer waiting for a clock takes this one; a cheer on an older clock is over for good.
		local track = ClientState.trackStart()
		for booth, cheer in _cheers do
			if cheer.track == nil then
				cheer.track = track
			elseif cheer.track ~= track then
				_cheers[booth] = nil
			end
		end
	end)
	ClientState.SetState:Connect(function()
		if ClientState.playing() then
			for booth in table.clone(_held) do
				CrowdFx.holdArrivals(booth, false) -- a hold never outlives its Gap
			end
		end
	end)
	ClientState.Zone:Connect(function(on: boolean)
		_zoneOn = on
	end)
	ClientState.Message:Connect(function(id: string)
		if id == MESSAGE_BOSS_CLEARED then
			_bossWin = true
		end
	end)
end

-- A running fan's place now: its offset (and its hop when it is no near rig) from rest, eased in as
-- it arrives, and its turn (near rigs face the way they run and turn to the stage as they arrive).
-- Returns nil when it is not running (a run that just ended ends here).
local function runPose(slot: Slot, now: number, beat: number): (Vector3?, number)
	if slot.runAt == NOT_RUNNING then
		return nil, 0
	end
	local u = (now - slot.runAt) / slot.runSeconds
	if u >= 1 then
		endRun(slot)
		return nil, 0
	end
	if slot.runFade then
		setSlotFade(slot, 1 - u)
		return Vector3.zero, 0
	end
	local left = 1 - ClientState.ease(Motion.Settle, u)
	local hop = if slot.rig then 0 else hopCurve(Crowd.JumpStuds, beat % 1)
	return slot.runFrom * left + Vector3.new(0, hop, 0), slot.runYaw * left
end

-- The story: who the loop holds on a booth (the header's rule).
local function loopRule(booth: number, story: boolean, own: number): number
	local sticky = stickyMoodOf(booth)
	if sticky then
		return if sticky.row.id == MOOD_LOOPED then LOOP_ALL else LOOP_NONE
	end
	if story then
		return if booth == own then LOOP_HOLD else LOOP_ALL
	end
	return LOOP_NONE
end

-- A fan's loop starts (its rig frozen on Crowd_Groove behind the visor) or breaks (the visor off,
-- its hop and hands up; the frame loop unfreezes the rig).
local function setLooped(slot: Slot, looped: boolean, now: number)
	slot.looped = looped
	local rig = slot.rig
	if looped then
		slot.freedAt = NOT_FREED
		slot.tilt = 0
		if rig then
			playRigLoop(rig, KEY_GROOVE)
			rig.frozen = true
			AnimSync.freeze(rig.binding, true)
		end
	else
		slot.freedAt = if ClientState.reducedMotion() then NOT_FREED else now
	end
	-- the visor and the card's LoopTint follow in stepLoops, through the booth's flash governor
end

-- Every frame: who is looped on each booth, the cards' LoopTint (governed) and the two hooks.
local function stepLoops(now: number)
	local story = ClientState.isStory()
	local own = ClientState.boothIndex()
	local centre = centreBooth()
	local hold = ClientState.loopHold()
	local loopedCount, freedCount = 0, 0
	for booth = 1, Balance.Stage.BoothCount do
		local list = _boothSlots[booth]
		if list then
			local rule = loopRule(booth, story, own)
			local free = 0
			if rule == LOOP_HOLD then
				local visible = 0
				for _, slot in list do
					if slot.visible then
						visible += 1
					end
				end
				free = math.floor((1 - hold) * visible + 0.5)
			end
			local rank = 0
			for _, slot in list do
				local want = rule == LOOP_ALL
				if rule == LOOP_HOLD then
					if slot.visible then
						rank += 1
						want = rank > free
					else
						want = true -- a hidden fan waits looped; its rank decides when it shows
					end
				end
				if want ~= slot.looped then
					setLooped(slot, want, now)
				end
				local decal = slot.decal
				local rig = slot.rig
				local visor = if rig then rig.visor else nil
				local visorOn = visor ~= nil and visor.Enabled
				local tintDue = decal ~= nil and slot.tinted ~= slot.looped
				-- a visor still to show waits while Story.VisorMax are shown, spending no flash
				local visorDue = rig ~= nil
					and visorOn ~= slot.looped
					and (not slot.looped or _visors < Story.VisorMax)
				if tintDue or visorDue then
					local flash = _flash
					if flash == nil or flash(FLASH_KEYS[booth]) then
						if decal and tintDue then
							slot.tinted = slot.looped
							decal.Color3 = if slot.looped then _loopTint else slot.decalColour
						end
						if rig and visorDue then
							setVisor(rig, slot.looped)
						end
					end
				end
				if booth == centre and slot.visible and not slot.waiting then
					if slot.looped then
						loopedCount += 1
					else
						freedCount += 1
					end
				end
			end
		end
	end
	local showGui = _showGui
	if showGui and (loopedCount ~= _loopedSeen or freedCount ~= _freedSeen) then
		_loopedSeen = loopedCount
		_freedSeen = freedCount
		ClientState.hookAttribute(showGui, HOOK_LOOPED, loopedCount)
		ClientState.hookAttribute(showGui, HOOK_FREED, freedCount)
	end
end

-- Every frame: arrivals, reassign when due, then every animated fan and row moves in one BulkMoveTo.
function CrowdFx.onRender(dt: number)
	if _layoutDirty then
		measureLayout()
	end
	settleArrivals()
	if _reassignPending then
		reassign()
	end
	local now = os.clock()
	local beat = ClientState.beatNow()
	for booth = 1, Balance.Stage.BoothCount do
		moodOf(booth, now)
	end
	stepLoops(now)
	local nodPhase = (now * Story.LoopBpm / SECONDS_PER_MINUTE) % 1
	local nod = if ClientState.reducedMotion() then 0 else -Story.LoopNodStuds * dipCurve(nodPhase)
	local rm = ClientState.reducedMotion()
	local phase = if ClientState.halfTime() then (beat / 2) % 1 else beat % 1
	local dip = if ClientState.hasClock() then dipCurve(phase) else 0
	local swayTime = now / (2 * Motion.Float.seconds)
	local tiltStep = Crowd.TiltDegrees * dt / Motion.Beat.seconds
	table.clear(_moveParts)
	table.clear(_moveCFrames)
	for _, slot in _slots do
		local mood = _moods[slot.booth]
		local rig = slot.rig
		if rig and mood then
			local frozen = mood.hush or slot.looped
			if rig.frozen ~= frozen then
				rig.frozen = frozen
				AnimSync.freeze(rig.binding, frozen)
			end
			if not frozen then
				playRigLoop(rig, slotKey(slot, mood, beat))
			end
		end
		if slot.visible and not slot.waiting and mood and mood.animated and slot.looped then
			-- VOLT's loop: the whole fan dips on his beat; no bob, sway, tilt or hop
			local runOffset, runYaw = runPose(slot, now, beat)
			local pose = slot.pose
			if rig then
				local feet = slot.feet * CFrame.new(0, nod, 0)
				if runOffset then
					feet = CFrame.new(runOffset) * feet * CFrame.Angles(0, runYaw, 0)
				end
				table.insert(_moveParts, rig.root)
				table.insert(_moveCFrames, feet)
				table.insert(_moveParts, rig.body)
				table.insert(_moveCFrames, feet * rig.bodyOffset)
			elseif pose then
				local feet = slot.feet * CFrame.new(0, nod, 0)
				if runOffset then
					feet = CFrame.new(runOffset) * feet
				end
				table.insert(_moveParts, pose.body)
				table.insert(_moveCFrames, feet * pose.feetToBody)
			else
				local card = slot.rest * CFrame.new(0, nod, 0)
				if runOffset then
					card = CFrame.new(runOffset) * card
				end
				table.insert(_moveParts, slot.card)
				table.insert(_moveCFrames, card)
			end
		elseif slot.visible and not slot.waiting and mood and mood.animated then
			local runOffset, runYaw = runPose(slot, now, beat)
			local bob = if mood.hush then 0 else -Crowd.BobStuds * mood.amplitude * dip
			local sway = Crowd.BobStuds
				* mood.amplitude
				* math.sin(FULL_TURN * (swayTime + slot.sway))
			local freedU = freedSince(slot, now)
			local freedHop = if freedU >= 0 then hopCurve(Crowd.JumpStuds, freedU) else 0
			local jump = mood.jump + slotHop(slot, mood, beat, phase) + freedHop
			local pose = slot.pose
			if rig then
				local feet = slot.feet * CFrame.new(0, pelvisOffset(rig) + freedHop, 0)
				if runOffset then
					feet = CFrame.new(runOffset) * feet * CFrame.Angles(0, runYaw, 0)
				end
				table.insert(_moveParts, rig.root)
				table.insert(_moveCFrames, feet)
				table.insert(_moveParts, rig.body)
				table.insert(_moveCFrames, feet * rig.bodyOffset)
			elseif pose then
				local target = if slotUp(slot, mood, beat) then Crowd.TiltDegrees else 0
				slot.tilt = if slot.tilt < target
					then math.min(target, slot.tilt + tiltStep)
					else math.max(target, slot.tilt - tiltStep)
				local feet = slot.feet
					* CFrame.new(sway, bob + jump, 0)
					* CFrame.Angles(math.rad(slot.tilt), 0, 0)
				if runOffset then
					feet = CFrame.new(runOffset) * feet
				end
				table.insert(_moveParts, pose.body)
				table.insert(_moveCFrames, feet * pose.feetToBody)
			else
				local card = slot.rest * CFrame.new(sway, bob + jump, 0)
				if runOffset then
					card = CFrame.new(runOffset) * card
				end
				table.insert(_moveParts, slot.card)
				table.insert(_moveCFrames, card)
			end
		elseif slot.runAt ~= NOT_RUNNING then
			endRun(slot) -- a fan that stopped animating mid-run stands at rest
		end
	end
	for _, row in _rows do
		local mood = _moods[row.booth]
		local shown = row.visible and not row.waiting
		local lift = 0
		if row.riseAt ~= NOT_RUNNING then
			local u = (now - row.riseAt) / row.riseSeconds
			local strip = row.strip
			if u >= 1 then
				row.riseAt = NOT_RUNNING
				if strip then
					strip.LocalTransparencyModifier = SHOWN
				end
			elseif row.riseFade then
				if strip then
					strip.LocalTransparencyModifier = 1 - u
				end
			else
				lift = -row.part.Size.Y * (1 - ClientState.ease(Motion.Settle, u))
			end
		end
		local bob = 0
		if mood and mood.animated and shown and not rm and ClientState.hasClock() then
			local parity = row.row % 2
			bob = -Crowd.RowBobStuds * mood.field * dipCurve((phase + parity * HALF) % 1)
		end
		if shown and (bob ~= 0 or lift ~= 0) then
			table.insert(_moveParts, row.part)
			table.insert(_moveCFrames, row.rest * CFrame.new(0, bob + lift, 0))
			row.moved = true
		elseif row.moved then
			table.insert(_moveParts, row.part)
			table.insert(_moveCFrames, row.rest)
			row.moved = false
		end
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return CrowdFx
