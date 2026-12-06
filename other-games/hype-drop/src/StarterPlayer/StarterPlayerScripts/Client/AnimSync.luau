--!strict
-- AnimSync: beat-locked animation clips (revision 3 E2, E3 and E6 in reports/06; luau-scripter
-- run 4). Every animated character on this client plays its library clips through here: the
-- crowd's near rigs (CrowdFx), DJ VOLT in the LED wall's RivalView and your own DJ (StageFx).
-- - bind(animator) returns a Binding; unbind(binding) stops and drops its tracks.
-- - playLoop(binding, key, phaseBeats?) cross-fades (Anim.FadeSeconds) to a looped clip at speed
--   s = (L / b) x bpm / 60 for its track length L and beats per loop b (Content.Anims): b starts
--   doubled from Motion.BeatHalveFromBpm (half time, never halved back), doubles again while
--   s > Anim.MaxSpeed and halves (when even) while s < Anim.MinSpeed. Its phase follows the heard
--   beat: TimePosition = ((beatNow - phaseBeats) mod b) / b x L, set when it starts and again every
--   Anim.ResyncBeats beats (on the bar line) once it has drifted more than Anim.ResyncToleranceBeats
--   beats (Animator throttling, hitches). A new bpm (each track's clock) re-times every loop.
-- - cue(binding, key, beat?) plays a one-shot so its row's hitSeconds frame lands on that heard
--   beat (at once without a beat); cueFrom(binding, key, fromBeat) starts it at or after fromBeat
--   with its hit on the next whole beat; stopShot ends one early (DJ_Hush on the downbeat).
-- - freeze(binding, true) holds every playing track (AdjustSpeed 0: the crowd's held breath in the
--   hush); false resumes and re-phases the loop.
-- - Reduced Motion plays each row's rmKey instead, at Anim.RmWeight when the row is rmDamped, else at
--   full weight; turning it on or off re-plays every loop. Every track's Priority is its played
--   row's (Enum.AnimationPriority[row.priority]); the clip asset's own priority never decides.
-- - A key whose id is "" or whose LoadAnimation fails returns nil, and the
--   caller falls back (the DJ nods, VOLT shows his pixel portrait).
-- - The story cast's acting (reports/c5/roblox-architect-cast-actors.md, StoryCast): act(binding,
--   key, fromSeconds, fadeIn, fadeOut) plays a one-shot of the played row at its own speed (1, off
--   the beat grid) from fromSeconds (0 when Reduced Motion maps it to another row), fading in over
--   fadeIn; it is a binding shot (freeze, stopShot and unbind apply; a new track clock never drops
--   it) and fades out over fadeOut so it ends at its clip end. hold(binding, key, atSeconds) stops
--   the loop and holds one frame of key on its own track (Priority Idle, speed 0; Reduced Motion
--   leaves it alone: a still frame has no motion); unhold(binding) lets it go. unbind and stopAll
--   unhold too.
-- Through a Gap every loop keeps its phase on the coming track's grid (ClientState keeps a clock).
-- Every track is this client's own; nothing here reads or writes a remote.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)

type AnimRow = Content.Anim

-- One animator's clips: its loaded tracks, the loop it plays and its pending or playing one-shots.
export type Binding = {
	animator: Animator,
	tracks: { [string]: AnimationTrack }, -- loaded tracks by played key
	failed: { [string]: boolean }, -- keys whose load failed on this animator
	loopKey: string?, -- the key asked for (before Reduced Motion)
	loopRow: AnimRow?, -- the row playing (after Reduced Motion)
	loopTrack: AnimationTrack?,
	loopPhase: number, -- phaseBeats
	loopBeats: number, -- the effective beats per loop (after doubling or halving)
	loopSpeed: number,
	loopWeight: number,
	loopTimed: boolean, -- its speed came from a loaded length (false until Length > 0)
	shots: { Shot },
	frozen: boolean,
	alive: boolean,
	holdTrack: AnimationTrack?, -- hold's own track (a story actor's still pose), never in tracks
	holdAt: number, -- the clip time hold keeps
}

type Shot = {
	key: string, -- asked
	row: AnimRow, -- played
	track: AnimationTrack,
	startAt: number, -- server time
	speed: number,
	weight: number,
	started: boolean,
	natural: boolean?, -- act's: it fades itself out at its clip end
	fadeOut: number?, -- act's fade-out seconds
	stopping: boolean?, -- act's fade-out has begun
}

local Anim = Balance.Anim
local Motion = Balance.Motion

local SECONDS_PER_MINUTE = 60
local MAX_STEPS = 8 -- doublings or halvings tried before a speed is kept (a loop bound)
local STOPPED = 0 -- AdjustSpeed while frozen
local ACT_SPEED = 1 -- an acting move plays at its own speed
local HOLD_SLACK_SECONDS = 1 / 30 -- a held frame further off its time is put back (a late length)

local AnimSync = {}

local _animations: { [string]: Animation } = {}
local _bindings: { Binding } = {}
local _priorities: { [string]: Enum.AnimationPriority } = {}
for _, item in Enum.AnimationPriority:GetEnumItems() do
	_priorities[item.Name] = item :: any
end

-- Rows and assets -----------------------------------------------------------------------------------

-- The row that plays for key now (its rmKey row under Reduced Motion) and the weight it plays at.
local function playedRow(key: string): (AnimRow?, number)
	local row = Content.AnimByKey[key]
	if row == nil then
		return nil, 0
	end
	if ClientState.reducedMotion() then
		local rmRow = Content.AnimByKey[row.rmKey]
		if rmRow == nil then
			return nil, 0
		end
		return rmRow, if row.rmDamped then Anim.RmWeight else 1
	end
	return row, 1
end

-- The shared Animation instance of a key, or nil while its id is "" (not published yet).
local function animationFor(key: string): Animation?
	local existing = _animations[key]
	if existing then
		return existing
	end
	local id = Assets.Animations[key]
	if id == nil or id == "" then
		return nil
	end
	local animation = Instance.new("Animation")
	animation.Name = key
	animation.AnimationId = id
	_animations[key] = animation
	return animation
end

-- The binding's track for a played key, loaded once; nil when it cannot load.
local function trackFor(binding: Binding, key: string): AnimationTrack?
	local existing = binding.tracks[key]
	if existing then
		return existing
	end
	if binding.failed[key] then
		return nil
	end
	local animation = animationFor(key)
	if animation == nil then
		return nil
	end
	local ok, loaded = pcall(function(): AnimationTrack
		return binding.animator:LoadAnimation(animation)
	end)
	if not ok then
		binding.failed[key] = true
		return nil
	end
	local track = loaded :: AnimationTrack
	local row = Content.AnimByKey[key]
	local priority = if row then _priorities[row.priority] else nil
	if priority then
		track.Priority = priority
	end
	binding.tracks[key] = track
	return track
end

-- Timing --------------------------------------------------------------------------------------------

-- The playback speed and the effective beats per loop of a clip of length seconds and
-- beatsPerLoop beats at bpm (E2): half time from Motion.BeatHalveFromBpm, then b doubles while the
-- speed is over Anim.MaxSpeed and halves (when even, never below half time) while it is under
-- Anim.MinSpeed. Speed 1 until the length is known.
function AnimSync.speedFor(beatsPerLoop: number, length: number, bpm: number): (number, number)
	if length <= 0 or bpm <= 0 or beatsPerLoop <= 0 then
		return 1, math.max(beatsPerLoop, 1)
	end
	local halfTime = bpm >= Motion.BeatHalveFromBpm
	local beats = if halfTime then beatsPerLoop * 2 else beatsPerLoop
	local fewest = if halfTime then beats else 1
	local function speedAt(count: number): number
		return (length / count) * bpm / SECONDS_PER_MINUTE
	end
	local steps = 0
	while speedAt(beats) > Anim.MaxSpeed and steps < MAX_STEPS do
		beats *= 2
		steps += 1
	end
	while
		speedAt(beats) < Anim.MinSpeed
		and beats % 2 == 0
		and beats / 2 >= fewest
		and steps < MAX_STEPS
	do
		beats /= 2
		steps += 1
	end
	return speedAt(beats), beats
end

-- Where a loop of length seconds over beats beats should be now: ((beatNow - phaseBeats) mod
-- beats) / beats x length.
local function phaseTarget(length: number, beats: number, phaseBeats: number): number
	local cycle = (ClientState.beatNow() - phaseBeats) % beats
	return cycle / beats * length
end

-- The distance between two clip times around a loop of length seconds.
local function loopGap(a: number, b: number, length: number): number
	local gap = math.abs(a - b) % length
	return math.min(gap, length - gap)
end

local function alignLoop(binding: Binding)
	local track = binding.loopTrack
	if track == nil or not ClientState.hasClock() or track.Length <= 0 then
		return
	end
	track.TimePosition = phaseTarget(track.Length, binding.loopBeats, binding.loopPhase)
end

-- Re-times a loop to the clock's bpm and its loaded length, and puts it back on phase.
local function retimeLoop(binding: Binding)
	local track = binding.loopTrack
	local row = binding.loopRow
	if track == nil or row == nil then
		return
	end
	local speed, beats = AnimSync.speedFor(row.beatsPerLoop, track.Length, ClientState.bpm())
	binding.loopSpeed = speed
	binding.loopBeats = beats
	binding.loopTimed = track.Length > 0
	if not binding.frozen then
		track:AdjustSpeed(speed)
	end
	alignLoop(binding)
end

-- Every Anim.ResyncBeats beats: a loop more than Anim.ResyncToleranceBeats off its phase jumps back.
local function resync(binding: Binding)
	local track = binding.loopTrack
	if track == nil or binding.frozen or not track.IsPlaying or track.Length <= 0 then
		return
	end
	local target = phaseTarget(track.Length, binding.loopBeats, binding.loopPhase)
	local tolerance = Anim.ResyncToleranceBeats * track.Length / binding.loopBeats
	if loopGap(track.TimePosition, target, track.Length) > tolerance then
		track.TimePosition = target
	end
end

-- Bindings ------------------------------------------------------------------------------------------

-- Starts tracking an Animator (a near fan, VOLT, your DJ).
function AnimSync.bind(animator: Animator): Binding
	local binding: Binding = {
		animator = animator,
		tracks = {},
		failed = {},
		loopKey = nil,
		loopRow = nil,
		loopTrack = nil,
		loopPhase = 0,
		loopBeats = 1,
		loopSpeed = 1,
		loopWeight = 1,
		loopTimed = false,
		shots = {},
		frozen = false,
		alive = true,
		holdTrack = nil,
		holdAt = 0,
	}
	table.insert(_bindings, binding)
	return binding
end

-- Drops the binding's held frame: it fades out over fade seconds, then its track is destroyed.
local function dropHold(binding: Binding, fade: number)
	local track = binding.holdTrack
	if track == nil then
		return
	end
	binding.holdTrack = nil
	track:Stop(fade)
	if fade > 0 then
		task.delay(fade, function()
			track:Destroy()
		end)
	else
		track:Destroy()
	end
end

-- Stops every track of the binding and forgets it (the rig or character is going away).
function AnimSync.unbind(binding: Binding)
	if not binding.alive then
		return
	end
	binding.alive = false
	dropHold(binding, 0)
	for _, track in binding.tracks do
		track:Stop(0)
		track:Destroy()
	end
	table.clear(binding.tracks)
	table.clear(binding.shots)
	binding.loopKey = nil
	binding.loopRow = nil
	binding.loopTrack = nil
	local index = table.find(_bindings, binding)
	if index then
		table.remove(_bindings, index)
	end
end

-- Stops the loop (a nil loop shows the caller's fallback, or the rest pose).
function AnimSync.stopLoop(binding: Binding)
	local track = binding.loopTrack
	binding.loopKey = nil
	binding.loopRow = nil
	binding.loopTrack = nil
	if track then
		track:Stop(Anim.FadeSeconds)
	end
end

-- Stops everything the binding plays and keeps its loaded tracks (a parked rig).
function AnimSync.stopAll(binding: Binding)
	AnimSync.stopLoop(binding)
	for _, shot in binding.shots do
		if shot.started then
			shot.track:Stop(0)
		end
	end
	table.clear(binding.shots)
	binding.frozen = false
	dropHold(binding, Anim.FadeSeconds)
end

-- Loops ---------------------------------------------------------------------------------------------

-- Cross-fades to a beat-locked loop of key (its rmKey under Reduced Motion) and returns its track;
-- nil (and no loop) when the clip cannot play, so the caller falls back. The same key again only
-- moves its phase.
function AnimSync.playLoop(binding: Binding, key: string, phaseBeats: number?): AnimationTrack?
	if not binding.alive then
		return nil
	end
	local phase = phaseBeats or 0
	local row, weight = playedRow(key)
	local track = if row then trackFor(binding, row.key) else nil
	if row == nil or track == nil then
		AnimSync.stopLoop(binding)
		binding.loopKey = key -- kept, so a Reduced Motion change can try the other clip
		return nil
	end
	if binding.loopTrack == track and binding.loopKey == key and track.IsPlaying then
		if binding.loopPhase ~= phase then
			binding.loopPhase = phase
			alignLoop(binding)
		end
		if binding.loopWeight ~= weight then
			binding.loopWeight = weight
			track:AdjustWeight(weight, Anim.FadeSeconds)
		end
		return track
	end
	-- a one-shot holding this track gives it up to the loop
	for index = #binding.shots, 1, -1 do
		if binding.shots[index].track == track then
			table.remove(binding.shots, index)
		end
	end
	local previous = binding.loopTrack
	binding.loopKey = key
	binding.loopRow = row
	binding.loopTrack = track
	binding.loopPhase = phase
	binding.loopWeight = weight
	local speed, beats = AnimSync.speedFor(row.beatsPerLoop, track.Length, ClientState.bpm())
	binding.loopSpeed = speed
	binding.loopBeats = beats
	binding.loopTimed = track.Length > 0
	if previous and previous ~= track then
		previous:Stop(Anim.FadeSeconds)
	end
	track.Looped = true
	track:Play(Anim.FadeSeconds, weight, if binding.frozen then STOPPED else speed)
	alignLoop(binding)
	return track
end

-- The loop playing: its played row and track (CrowdFx's hip dip follows the clip's own beats).
function AnimSync.loop(binding: Binding): (AnimRow?, AnimationTrack?)
	return binding.loopRow, binding.loopTrack
end

-- One-shots -----------------------------------------------------------------------------------------

-- The played row, weight, track and speed of a one-shot of key, or nil when it cannot play.
local function prepareShot(
	binding: Binding,
	key: string
): (AnimRow?, number, AnimationTrack?, number)
	if not binding.alive then
		return nil, 0, nil, 1
	end
	local row, weight = playedRow(key)
	if row == nil then
		return nil, 0, nil, 1
	end
	local track = trackFor(binding, row.key)
	if track == nil then
		return nil, 0, nil, 1
	end
	local speed = AnimSync.speedFor(row.beatsPerLoop, track.Length, ClientState.bpm())
	return row, weight, track, speed
end

local function startShot(binding: Binding, shot: Shot, now: number): boolean
	local track = shot.track
	local late = now - shot.startAt
	if late > 0 and track.Length > 0 and late * shot.speed >= track.Length then
		return false -- the whole clip would already be over
	end
	shot.started = true
	track.Looped = false
	track:Play(Anim.FadeSeconds, shot.weight, if binding.frozen then STOPPED else shot.speed)
	if late > 0 and track.Length > 0 then
		track.TimePosition = late * shot.speed
	end
	return true
end

-- Plays a one-shot of key (its rmKey under Reduced Motion) whose hitSeconds frame lands on heard
-- beat `beat`, or at once without a beat. Nil when the clip cannot play (the caller falls back).
-- A one-shot that Reduced Motion maps onto the loop already playing adds nothing.
function AnimSync.cue(binding: Binding, key: string, beat: number?): AnimationTrack?
	local row, weight, track, speed = prepareShot(binding, key)
	if row == nil or track == nil then
		return nil
	end
	if binding.loopRow == row and binding.loopTrack ~= nil then
		return binding.loopTrack
	end
	local now = workspace:GetServerTimeNow()
	local startAt = now
	if beat ~= nil and ClientState.hasClock() then
		startAt = ClientState.heardTime(beat) - row.hitSeconds / speed
	end
	for index = #binding.shots, 1, -1 do
		local other = binding.shots[index]
		if other.track == track then
			table.remove(binding.shots, index)
		end
	end
	local shot: Shot = {
		key = key,
		row = row,
		track = track,
		startAt = startAt,
		speed = speed,
		weight = weight,
		started = false,
	}
	table.insert(binding.shots, shot)
	if startAt <= now and not startShot(binding, shot, now) then
		table.remove(binding.shots, #binding.shots)
		return nil
	end
	return track
end

-- A one-shot that starts at or after heard beat fromBeat with its hit on the next whole beat that
-- allows it (the crowd's jump launches on the drop and lands on a beat).
function AnimSync.cueFrom(binding: Binding, key: string, fromBeat: number): AnimationTrack?
	local row, _, track, speed = prepareShot(binding, key)
	local period = ClientState.period()
	if row == nil or track == nil or period <= 0 then
		return AnimSync.cue(binding, key, nil)
	end
	local leadBeats = row.hitSeconds / speed / period
	return AnimSync.cue(binding, key, fromBeat + math.ceil(leadBeats))
end

-- Ends a one-shot of key early (pending or playing).
function AnimSync.stopShot(binding: Binding, key: string)
	for index = #binding.shots, 1, -1 do
		local shot = binding.shots[index]
		if shot.key == key then
			table.remove(binding.shots, index)
			if shot.started then
				shot.track:Stop(Anim.FadeSeconds)
			end
		end
	end
end

-- The started one-shot of key still playing: its played row and track.
function AnimSync.shot(binding: Binding, key: string): (AnimRow?, AnimationTrack?)
	for _, shot in binding.shots do
		if shot.key == key and shot.started and shot.track.IsPlaying then
			return shot.row, shot.track
		end
	end
	return nil, nil
end

-- Holds (true) or resumes (false) every playing track of the binding.
function AnimSync.freeze(binding: Binding, frozen: boolean)
	if binding.frozen == frozen then
		return
	end
	binding.frozen = frozen
	local loop = binding.loopTrack
	if loop then
		loop:AdjustSpeed(if frozen then STOPPED else binding.loopSpeed)
		if not frozen then
			alignLoop(binding)
		end
	end
	for _, shot in binding.shots do
		if shot.started then
			shot.track:AdjustSpeed(if frozen then STOPPED else shot.speed)
		end
	end
end

-- True when key (after Reduced Motion) has a published id to play.
function AnimSync.available(key: string): boolean
	local row = playedRow(key)
	return row ~= nil and animationFor(row.key) ~= nil
end

-- Story acting --------------------------------------------------------------------------------------

-- An acting move (a story actor's Talk, Gasp, Block...): a one-shot of key's played row at speed 1
-- from fromSeconds (from 0 when Reduced Motion plays another row), fading in over fadeIn and out
-- over fadeOut at its clip end. Nil when the clip cannot play, or when its track is the loop's.
function AnimSync.act(
	binding: Binding,
	key: string,
	fromSeconds: number,
	fadeIn: number,
	fadeOut: number
): AnimationTrack?
	if not binding.alive then
		return nil
	end
	local row, weight = playedRow(key)
	local track = if row then trackFor(binding, row.key) else nil
	if row == nil or track == nil or track == binding.loopTrack then
		return nil
	end
	for index = #binding.shots, 1, -1 do
		if binding.shots[index].track == track then
			table.remove(binding.shots, index)
		end
	end
	local shot: Shot = {
		key = key,
		row = row,
		track = track,
		startAt = workspace:GetServerTimeNow(),
		speed = ACT_SPEED,
		weight = weight,
		started = true,
		natural = true,
		fadeOut = fadeOut,
		stopping = false,
	}
	table.insert(binding.shots, shot)
	track.Looped = false
	track:Play(fadeIn, weight, if binding.frozen then STOPPED else ACT_SPEED)
	track.TimePosition = if row.key == key then fromSeconds else 0
	return track
end

-- Holds one frame (atSeconds) of key on the binding's own hold track: the loop stops, the frame
-- shows at Priority Idle (a move plays over it). Nil (and the loop untouched) when it cannot load.
function AnimSync.hold(binding: Binding, key: string, atSeconds: number): AnimationTrack?
	if not binding.alive or Content.AnimByKey[key] == nil then
		return nil
	end
	local animation = animationFor(key)
	if animation == nil then
		return nil
	end
	local ok, loaded = pcall(function(): AnimationTrack
		return binding.animator:LoadAnimation(animation)
	end)
	if not ok then
		return nil
	end
	local track = loaded :: AnimationTrack
	dropHold(binding, Anim.FadeSeconds)
	AnimSync.stopLoop(binding)
	track.Priority = Enum.AnimationPriority.Idle
	track.Looped = false
	track:Play(Anim.FadeSeconds, 1, STOPPED)
	track.TimePosition = atSeconds
	binding.holdTrack = track
	binding.holdAt = atSeconds
	return track
end

-- Lets the held frame go (it fades out over Anim.FadeSeconds).
function AnimSync.unhold(binding: Binding)
	dropHold(binding, Anim.FadeSeconds)
end

-- Lifecycle -----------------------------------------------------------------------------------------

-- A new track clock (a new bpm): every loop re-timed; one-shots cued on the old clock are dropped.
local function onTrack()
	for _, binding in table.clone(_bindings) do
		for index = #binding.shots, 1, -1 do
			if not binding.shots[index].started then
				table.remove(binding.shots, index)
			end
		end
		retimeLoop(binding)
	end
end

-- Reduced Motion turned on or off: every loop re-plays with the other clip mapping.
local function onReducedMotion()
	for _, binding in table.clone(_bindings) do
		local key = binding.loopKey
		if key then
			local phase = binding.loopPhase
			AnimSync.stopLoop(binding)
			AnimSync.playLoop(binding, key, phase)
		end
	end
end

function AnimSync.init(_context: ClientState.Context)
	ClientState.Track:Connect(onTrack)
	ClientState.ReducedMotion:Connect(onReducedMotion)
	ClientState.Beat:Connect(function(k: number)
		if k % Anim.ResyncBeats == 0 then
			for _, binding in table.clone(_bindings) do
				resync(binding)
			end
		end
	end)
	-- Typed preload: every published clip loads before its first cue (a bare id string preloads as
	-- an image, reports/07 finding 9).
	local animations: { Instance } = {}
	for key in Assets.Animations do
		local animation = animationFor(key)
		if animation then
			table.insert(animations, animation)
		end
	end
	task.spawn(function()
		local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, animations)
		if not ok then
			warn("AnimSync: preloading the clips failed: " .. tostring(err))
		end
	end)
end

-- Every frame: one-shots start on time, finished ones are dropped, an acting move fades out at its
-- clip end, a held frame stays on its time, and a loop whose length has just loaded is re-timed.
function AnimSync.onRender(_dt: number)
	local now = workspace:GetServerTimeNow()
	for _, binding in _bindings do -- nothing below binds or unbinds: no copy per frame
		if not binding.loopTimed and binding.loopTrack ~= nil and binding.loopTrack.Length > 0 then
			retimeLoop(binding)
		end
		for index = #binding.shots, 1, -1 do
			local shot = binding.shots[index]
			if not shot.started then
				if now >= shot.startAt and not startShot(binding, shot, now) then
					table.remove(binding.shots, index)
				end
			elseif not shot.track.IsPlaying then
				table.remove(binding.shots, index)
			elseif shot.natural and not shot.stopping then
				local track = shot.track
				local fade = shot.fadeOut or 0
				if track.Length > 0 and track.TimePosition >= track.Length - fade then
					shot.stopping = true
					track:Stop(fade)
				end
			end
		end
		local held = binding.holdTrack
		if held and held.Length > 0 then
			local target = math.min(binding.holdAt, held.Length)
			if math.abs(held.TimePosition - target) > HOLD_SLACK_SECONDS then
				held.TimePosition = target
			end
		end
	end
end

return AnimSync
