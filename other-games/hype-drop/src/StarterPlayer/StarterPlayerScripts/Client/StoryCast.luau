--!strict
-- StoryCast: the story's actors and props (reports/c4/roblox-architect-story.md, StoryCast; luau-
-- scripter run S6; the cast's actors from reports/c5/roblox-architect-cast-actors.md, run S7).
-- Everything is client-local and lives in your booth's ClientFx as Story_<castId>
-- (Assets.StoryActorName), cloned from ReplicatedStorage.Assets[actor.folder][actor.asset]. A cast
-- row with no asset ("" : VOLT, FROST and PLUME are portraits and wall faces only) or a missing
-- template is warned once and skipped: the wall and the dialogue still carry that character.
-- - place(castId, markId, arg, instant?): stands the actor on a Content.StoryMarks mark (booth-
--   relative: x from your booth's centre x, world y and z), turned mark yaw + the Cast row's
--   actor.facing (the FanRig clones' and the Assets.Rigs templates' pivots face -Z, so PIP, HOOPLA
--   and KNOX have facing 180; props face +Z), so yaw 0 faces +Z, the booth camera.
--   - Rigs (a speaker whose template has an Animator; HOOPLA and KNOX are their Meshy rigs, PIP a
--     FanRig clone): scaled to the template's scale x actor.scale, tinted through a pcall on
--     Body.SurfaceAppearance.Color (skipped on error), pivoted on the mark. At most Story.ActorMax.
--   - Props: pivoted on the mark (their pivot is their feet, GarageTV's its centre).
--   - An actor already on stage walks to the new mark over Story.ActorMoveSeconds (Motion.EaseCam);
--     a cut under Reduced Motion or when instant (a skipped scene's end state).
-- - The rules for the moves (the addendum's M1-M10):
--   - M1 A rig always has a stance: on spawn it loops its idle state; with nothing to play and no
--     loop running it holds its still pose (never the bind pose). PIP has no Content.ActorClips
--     rows: his scene arg (an Anims key) sets his loop as before.
--   - M2 speak(castId), on every line step: the speaker's talk move once, only when it stands on
--     stage as a rig, is not looped, plays no explicit move, and last talked Story.TalkMinSeconds
--     ago or more. Talk has no fallback: PIP, VOLT and absent actors get nothing.
--   - M3 A move arg (gasp, hype, block, yes, talk) plays once over the stance; a newer move or Talk
--     first stops the current one (AnimSync.stopShot), and Talk never cuts an explicit move.
--   - M4 A move fades in over Story.ActFadeSeconds when its played frame starts at rest, else over
--     Story.ActNoRestFadeSeconds, and fades out over ActFadeSeconds at its clip end, at speed 1.
--   - M5 "loop": any move stops, the still state's frame holds (AnimSync.hold; with no still clip
--     the looped path of old: Crowd_Groove looped and frozen), the cyan LoopVisor goes on (at the
--     Cast row's visorDrop, visorWidth and visorFront) and VOLT's rigid nod runs
--     (Story.LoopNodStuds on each beat of Story.LoopBpm, on os.clock: his tempo, not the song's). A
--     looped actor takes no Talk and no move; placed again while looped, nothing changes.
--   - M6 "free": the pose and the visor go, the dance state loops, one hop (Crowd.JumpStuds over
--     Story.FreedHopBeats). A stance id or a raw Anims key also ends the looped look.
--   - M7 instant: marks (cuts), stances, poses, loop, free, visor and leave apply; moves, Talk and
--     the hop are dropped (only seen).
--   - M8 A state's clip: the actor's own row when AnimSync can play it, else the ActorStates
--     fallback (with the row's start and phase when a row exists), else nothing.
--   - M9 A new rig counts at once (ClientState.setStoryRigs: CrowdFx's Low near-rig budget) but its
--     first clip starts on this module's next onRender, after CrowdFx's (DropClient's order), so a
--     near fan is demoted first; until then a non-empty arg replaces the pending one ("" keeps it).
--   - M10 Reduced Motion is AnimSync's (rmKey rows); no nod, no hop.
--   "leave" removes the actor. leave(castId), clear(), has(castId).
-- - fx(op, targetId, arg): tvOn / tvOff (the 12 x 12 portrait of cast arg on the GarageTV's
--   Screen.TvGui.Face), loopPulse (the StreetSpeaker's LoopRing glows up and back), towerPulse (the
--   Loop Tower's Neon dips once and back), towerFlicker (two dips), towerDown (its Neon fades to
--   dark), free (a soft gold glow on a freed actor). Every brightness, colour and Transparency
--   change goes through StageFx.flashSoon on your booth's key (at most Fx.MaxFlashHz extremes; never
--   white or red).
-- - Test hooks (gameplay never reads them): each actor model's CastId, MarkId, ActorTemplate
--   ("Rigs.Hoopla"), ActorState (idle, dance, still or anim) and ActorClip (the last played key);
--   ShowGui's StoryRigs, StoryMoveLog (the newest Story.MoveLogEntries "<castId>:<state>:<key>"
--   entries joined by ";", newest last, never reset; state anim is a raw Anims key) and
--   StoryMoveCount.
-- - It clears itself when StoryActive changes or your booth changes (Showtime clears it when the
--   story clock idles at the menu and when a Tour Log replay ends).
-- Kid safety: looped actors wear the cyan visor band across the eyes (never glowing eyes), keep
-- their calm faces and are never hurt; a freed actor dances at once. The moves are open palms, an
-- overhead welcome, a delighted gasp, a playful finger-wag and fists overhead: no actor touches,
-- pushes or leans toward another.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local AnimSync = require(script.Parent.AnimSync)
local ClientState = require(script.Parent.ClientState)
local StageFx = require(script.Parent.StageFx)

type Binding = AnimSync.Binding

type Actor = {
	castId: string,
	model: Model,
	rig: boolean, -- an animated rig; false: a prop
	binding: Binding?,
	body: BasePart?,
	visor: BillboardGui?,
	facing: number, -- the Cast row's actor.facing, added to every mark's yaw
	base: CFrame, -- where it stands (a move's end)
	from: CFrame?, -- a move's start (nil: standing)
	moveAt: number, -- os.clock the move began
	looped: boolean,
	hopAt: number, -- os.clock the freed hop began (NEVER: none)
	posed: boolean, -- the pivot written last frame is base (nothing moves it now)
	acting: string?, -- the key of the move or Talk playing (AnimSync's shot key)
	actingTrack: AnimationTrack?,
	explicit: boolean, -- acting is a scene's move (Talk never cuts it)
	talkAt: number, -- os.clock of its last Talk (NEVER: none)
	held: boolean, -- AnimSync holds its still pose
	pendingArg: string?, -- a new rig's stance arg until its first clip ("" = idle); then nil
	pendingMove: string?, -- a new rig's move, played after that first stance
	stance: string, -- the ActorState hook: idle, dance, still or anim ("" before the first clip)
	stanceKey: string, -- the clip that stance plays
}

-- The clip chosen for a state (rule M8).
type Pick = { key: string, fromSeconds: number, restStart: boolean, phaseBeats: number }

local Story = Balance.Story
local Motion = Balance.Motion
local Crowd = Balance.Crowd
local Values = Content.Values
local Attr = Content.Attributes
local Section = ClientState.Section

local CLIENT_FX = "ClientFx"
local BODY_NAME = "Body"
local KEY_GROOVE = "Crowd_Groove" -- the looped pose of old (PIP; an unpublished still clip)
local STATE_ANIM = "anim" -- ActorState and the log's state of a raw Anims key arg
local SCREEN_NAME = "Screen" -- GarageTV.Screen.TvGui.Face (world-builder's prop)
local TV_GUI_NAME = "TvGui"
local FACE_NAME = "Face"
local LOOP_RING_NAME = "LoopRing" -- StreetSpeaker's Neon ring (Transparency 1 until it pulses)
local HIGHLIGHT_NAME = "StoryFreeGlow"
local FX_LOOP_PULSE = "loopPulse"
local FX_TOWER_PULSE = "towerPulse"
local FX_TOWER_FLICKER = "towerFlicker"
local FX_TOWER_DOWN = "towerDown"
local FX_TV_ON = "tvOn"
local FX_TV_OFF = "tvOff"
local FX_FREE = "free"
local SECONDS_PER_MINUTE = 60
local FULL_TURN = 2 * math.pi
local HOP_SHAPE = 4 -- u (1 - u) peaks at 1/4: x 4 makes the hop reach its full height
local NEVER = -math.huge
local CLEAR = 1 -- a Transparency that shows nothing
local LOG_SEPARATOR = ";" -- between StoryMoveLog entries
local ENTRY_SEPARATOR = ":" -- inside one entry
local TEMPLATE_SEPARATOR = "." -- ActorTemplate "<folder>.<asset>"
-- The scene notes' own timings (the story spec, C1_2 and C1_3): the flicker is two dips half a
-- second apart (each dip's way back halfway between; the governor spaces them to Fx.MaxFlashHz),
-- the tower's fade to dark lasts 1.5 s, and a pulse dims or glows to these values and back.
local FLICKER_STEP_SECONDS = 0.25
local FLICKER_STEPS = 4 -- down, up, down, up
local TOWER_DOWN_SECONDS = 1.5
local TOWER_DIP_TRANSPARENCY = 0.5
local RING_GLOW_TRANSPARENCY = 0.2
local FREE_GLOW_TRANSPARENCY = 0.6 -- the gold glow's FillTransparency at its brightest
local TOWER_NEON = { "Ring1", "Ring2", "Top" } -- LoopTower's Neon parts (world-builder's prop)
local DARK = "NightInk" -- the tower's Neon fades to this Content.Palette colour
local GOLD = "PerfectGold"

local StoryCast = {}

local _actors: { [string]: Actor } = {}
local _rigs = 0
local _warned: { [string]: boolean } = {}
local _activeSeen = -1
local _boothSeen = -1
local _showGui: ScreenGui? = nil
local _moveLog: { string } = {} -- StoryMoveLog's entries, oldest first
local _moveCount = 0

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn(message)
	end
end

-- Your booth's flash governor key (StageFx's "booth<i>").
local function flashKey(): string
	return "booth" .. ClientState.boothIndex()
end

local function clientFx(): Instance?
	local booth = ClientState.ownBooth()
	if booth == nil then
		return nil
	end
	local existing = booth:FindFirstChild(CLIENT_FX)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = CLIENT_FX
	folder.Parent = booth
	return folder
end

local function beatSeconds(): number
	local period = ClientState.period()
	return if period > 0 then period else SECONDS_PER_MINUTE / Story.LoopBpm
end

-- The rig count: ClientState's (CrowdFx's Low near-rig budget) and ShowGui's StoryRigs hook.
local function publishRigs()
	ClientState.setStoryRigs(_rigs)
	local gui = _showGui
	if gui then
		ClientState.hookAttribute(gui, Attr.StoryRigs, _rigs)
	end
end

local function destroyActor(actor: Actor)
	local binding = actor.binding
	if binding then
		AnimSync.unbind(binding)
	end
	if actor.rig then
		_rigs -= 1
		publishRigs()
	end
	actor.model:Destroy()
end

-- The mark's CFrame for an actor: its pivot on the mark, turned mark yaw + the Cast row's facing
-- (world-builder run 5: every pivot is the spec's local origin).
local function markCFrame(actor: Actor, mark: Content.StoryMark): CFrame?
	local cx = ClientState.boothCentreX(ClientState.boothIndex())
	if cx == nil then
		return nil
	end
	return CFrame.new(cx + mark.x, mark.y, mark.z)
		* CFrame.Angles(0, math.rad(mark.yaw + actor.facing), 0)
end

-- A new actor from its template, or nil (warned once) when it cannot be one. A rig counts at once;
-- its first clip waits for the next onRender (rule M9).
local function spawnActor(castId: string): Actor?
	local cast = ClientState.castRow(castId)
	if cast == nil then
		warnOnce("cast " .. castId, "StoryCast: no Content.Cast row " .. castId)
		return nil
	end
	local actorRow = cast.actor
	if actorRow.asset == "" or actorRow.folder == "" then
		warnOnce(
			"asset " .. castId,
			"StoryCast: " .. castId .. " has no actor asset (portrait only)"
		)
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild(actorRow.folder) else nil
	local template = if folder then folder:FindFirstChild(actorRow.asset) else nil
	if template == nil or not template:IsA("Model") then
		warnOnce(
			"template " .. castId,
			"StoryCast: ReplicatedStorage.Assets."
				.. actorRow.folder
				.. "."
				.. actorRow.asset
				.. " is missing"
		)
		return nil
	end
	local animator = template:FindFirstChildWhichIsA("Animator", true)
	local rig = cast.kind ~= Values.CastProp and animator ~= nil
	if rig and _rigs >= Story.ActorMax then
		warnOnce("rigs", "StoryCast: more than Story.ActorMax rigs asked for; the rest are skipped")
		return nil
	end
	local parent = clientFx()
	if parent == nil then
		return nil
	end
	local model = template:Clone()
	model.Name = string.format(Assets.StoryActorName, castId)
	local scale = model:GetScale() * actorRow.scale
	if scale > 0 and scale ~= model:GetScale() then
		model:ScaleTo(scale)
	end
	local body = model:FindFirstChild(BODY_NAME)
	local bodyPart = if body and body:IsA("BasePart") then body else nil
	if actorRow.tint ~= "" and bodyPart then
		local colour = ClientState.color(actorRow.tint)
		pcall(function()
			local look = bodyPart:FindFirstChildOfClass("SurfaceAppearance") :: any
			look.Color = colour
		end)
	end
	ClientState.hookAttribute(model, Attr.CastId, castId)
	ClientState.hookAttribute(
		model,
		Attr.ActorTemplate,
		actorRow.folder .. TEMPLATE_SEPARATOR .. actorRow.asset
	)
	model.Parent = parent
	local binding: Binding? = nil
	local found = model:FindFirstChildWhichIsA("Animator", true)
	if rig and found then
		binding = AnimSync.bind(found :: Animator)
		_rigs += 1
		publishRigs()
	end
	return {
		castId = castId,
		model = model,
		rig = binding ~= nil,
		binding = binding,
		body = bodyPart,
		visor = nil,
		facing = actorRow.facing,
		base = model:GetPivot(),
		from = nil,
		moveAt = 0,
		looped = false,
		hopAt = NEVER,
		posed = false,
		acting = nil,
		actingTrack = nil,
		explicit = false,
		talkAt = NEVER,
		held = false,
		pendingArg = if binding then "" else nil,
		pendingMove = nil,
		stance = "",
		stanceKey = "",
	}
end

-- The visor across a looped actor's eyes: built while looped, gone the moment the loop breaks.
local function setVisor(actor: Actor, on: boolean)
	local visor = actor.visor
	if on and visor == nil and actor.body then
		local body = actor.body :: BasePart
		local box, size = actor.model:GetBoundingBox()
		local top = box.Position.Y + size.Y / 2
		local cast = ClientState.castRow(actor.castId)
		local row = if cast then cast.actor else nil
		local built = ClientState.buildVisor(
			body,
			top - body.Position.Y,
			if row then row.scale else 1,
			if row then row.visorDrop else nil,
			if row then row.visorWidth else nil,
			if row then row.visorFront else nil
		)
		built.Parent = actor.model
		actor.visor = built
	elseif not on and visor then
		actor.visor = nil
		visor:Destroy()
	end
end

-- Hooks and the move log ---------------------------------------------------------------------------

-- The played clip's key (AnimSync names each Animation after its key).
local function clipKey(track: AnimationTrack): string
	local animation: Animation? = track.Animation
	return if animation then animation.Name else ""
end

-- A clip started: the actor's ActorClip hook and one StoryMoveLog entry.
local function logPlayed(actor: Actor, stateId: string, track: AnimationTrack)
	local key = clipKey(track)
	ClientState.hookAttribute(actor.model, Attr.ActorClip, key)
	table.insert(_moveLog, actor.castId .. ENTRY_SEPARATOR .. stateId .. ENTRY_SEPARATOR .. key)
	while #_moveLog > Story.MoveLogEntries do
		table.remove(_moveLog, 1)
	end
	_moveCount += 1
	local gui = _showGui
	if gui then
		ClientState.hookAttribute(gui, Attr.StoryMoveLog, table.concat(_moveLog, LOG_SEPARATOR))
		ClientState.hookAttribute(gui, Attr.StoryMoveCount, _moveCount)
	end
end

-- The stance or pose the actor stands in now: its ActorState hook, logged when it changed.
local function setStance(actor: Actor, stateId: string, track: AnimationTrack)
	local key = clipKey(track)
	if actor.stance == stateId and actor.stanceKey == key then
		return
	end
	actor.stance = stateId
	actor.stanceKey = key
	ClientState.hookAttribute(actor.model, Attr.ActorState, stateId)
	logPlayed(actor, stateId, track)
end

-- Clips (rules M1-M8) ------------------------------------------------------------------------------

-- The clip an actor plays for a state (M8): its own Content.ActorClips row when that clip can play;
-- else the state's fallback (with the row's start and phase when a row exists); else nil.
local function pick(castId: string, stateId: string): Pick?
	local row = ClientState.actorClip(castId, stateId)
	if row and AnimSync.available(row.key) then
		return {
			key = row.key,
			fromSeconds = row.fromSeconds,
			restStart = row.restStart,
			phaseBeats = row.phaseBeats,
		}
	end
	local state = ClientState.actorState(stateId)
	if state == nil or state.fallback == "" or not AnimSync.available(state.fallback) then
		return nil
	end
	if row then
		return {
			key = state.fallback,
			fromSeconds = row.fromSeconds,
			restStart = row.restStart,
			phaseBeats = row.phaseBeats,
		}
	end
	return { key = state.fallback, fromSeconds = 0, restStart = true, phaseBeats = 0 }
end

-- True while the actor's move or Talk still plays (forgotten once it ended).
local function acting(actor: Actor): boolean
	local binding, key = actor.binding, actor.acting
	if binding and key then
		local _, track = AnimSync.shot(binding, key)
		if track ~= nil and track == actor.actingTrack then
			return true
		end
	end
	actor.acting = nil
	actor.actingTrack = nil
	actor.explicit = false
	return false
end

-- Ends the actor's move or Talk (Anim.FadeSeconds): two Action tracks never blend 50/50 (M3).
local function stopActing(actor: Actor)
	local binding, key = actor.binding, actor.acting
	if binding and key then
		AnimSync.stopShot(binding, key)
	end
	actor.acting = nil
	actor.actingTrack = nil
	actor.explicit = false
end

-- A move state played once over the stance (M3, M4, M8); false when nothing can play.
local function playMove(actor: Actor, stateId: string): boolean
	local binding = actor.binding
	local chosen = if binding then pick(actor.castId, stateId) else nil
	if binding == nil or chosen == nil then
		return false
	end
	stopActing(actor)
	-- Reduced Motion may play another row, from 0: the rest pose, so the short fade
	local row = Content.AnimByKey[chosen.key]
	local mapped = ClientState.reducedMotion() and row ~= nil and row.rmKey ~= chosen.key
	local fadeIn = if chosen.restStart or mapped
		then Story.ActFadeSeconds
		else Story.ActNoRestFadeSeconds
	local track =
		AnimSync.act(binding, chosen.key, chosen.fromSeconds, fadeIn, Story.ActFadeSeconds)
	if track == nil then
		return false
	end
	actor.acting = chosen.key
	actor.actingTrack = track
	actor.explicit = stateId ~= Values.StateTalk
	logPlayed(actor, stateId, track)
	return true
end

-- The still pose (M1, M5): the actor's own still row held at its fromSeconds. With none (or an
-- unpublished clip) a looped actor takes the looped path of old (Crowd_Groove looped and frozen);
-- an unlooped rig holds Crowd_Groove's first frame, so a move still plays over it.
local function holdStill(actor: Actor)
	local binding = actor.binding
	if binding == nil then
		return
	end
	local row = ClientState.actorClip(actor.castId, Values.StateStill)
	local track = if row then AnimSync.hold(binding, row.key, row.fromSeconds) else nil
	if track == nil and actor.looped then
		AnimSync.unhold(binding)
		track = AnimSync.playLoop(binding, KEY_GROOVE, 0)
		AnimSync.freeze(binding, true)
	elseif track == nil then
		track = AnimSync.hold(binding, KEY_GROOVE, 0)
	end
	actor.held = binding.holdTrack ~= nil
	if track then
		setStance(actor, Values.StateStill, track)
	end
end

-- Loops key as the actor's stance (logged as stateId). With nothing playable the loop running stays
-- (idle's ""); with no loop either the rig holds its still pose (M1: never the bind pose).
local function stand(actor: Actor, stateId: string, key: string?, phaseBeats: number)
	local binding = actor.binding
	if binding == nil then
		return
	end
	local track = if key then AnimSync.playLoop(binding, key, phaseBeats) else nil
	if track then
		setStance(actor, stateId, track)
		return
	end
	local _, running = AnimSync.loop(binding)
	if running == nil then
		holdStill(actor)
	end
end

-- A stance state (idle, dance) by rule M8.
local function standIn(actor: Actor, stateId: string)
	local chosen = pick(actor.castId, stateId)
	stand(
		actor,
		stateId,
		if chosen then chosen.key else nil,
		if chosen then chosen.phaseBeats else 0
	)
end

-- The looped look ends: no visor, no nod, the held pose and a frozen loop let go.
local function unloop(actor: Actor)
	actor.looped = false
	setVisor(actor, false)
	local binding = actor.binding
	if binding then
		actor.held = false
		AnimSync.unhold(binding)
		AnimSync.freeze(binding, false)
	end
end

-- "loop" (M5): any move stops, the still pose holds, the visor goes on (onRender nods). Placed
-- again while looped (C1_2 and C1_3 re-place KNOX), nothing changes.
local function setLooped(actor: Actor)
	if actor.looped then
		return
	end
	stopActing(actor)
	actor.looped = true
	actor.hopAt = NEVER
	holdStill(actor)
	setVisor(actor, true)
end

-- "free" (M6): the pose and the visor go, the dance state loops, one hop (none when instant or
-- under Reduced Motion). Moves may follow at once.
local function setFree(actor: Actor, instant: boolean)
	unloop(actor)
	standIn(actor, Values.StateDance)
	actor.hopAt = if instant or ClientState.reducedMotion() then NEVER else os.clock()
end

local function isMove(arg: string): boolean
	local state = ClientState.actorState(arg)
	return state ~= nil and state.kind == Values.ActMove
end

-- An actor step's arg on an actor whose first clip has started (M3, M5-M7).
local function startArg(actor: Actor, arg: string, instant: boolean)
	local state = ClientState.actorState(arg)
	if arg == Values.ActorLoop then
		setLooped(actor)
	elseif arg == Values.ActorFree then
		setFree(actor, instant)
	elseif state and state.kind == Values.ActMove then
		if not actor.looped and not instant then
			playMove(actor, arg)
		end
	elseif state and state.kind == Values.ActStance then
		unloop(actor)
		standIn(actor, arg)
	elseif arg ~= "" and Content.AnimByKey[arg] ~= nil then
		unloop(actor)
		stand(actor, STATE_ANIM, arg, 0)
	end
	actor.posed = false
end

-- A new rig's first clip (M1, M9): its pending stance arg (or idle), then its pending move.
local function firstClip(actor: Actor)
	local arg = actor.pendingArg or ""
	local move = actor.pendingMove
	actor.pendingArg = nil
	actor.pendingMove = nil
	if arg == "" then
		standIn(actor, Values.StateIdle)
	else
		startArg(actor, arg, false)
	end
	if move then
		startArg(actor, move, false) -- dropped when looped (M5)
	end
end

-- A scene's arg: kept for a rig whose first clip has not started (M9: "" keeps the pending one; an
-- instant end state drops a move, M7), else applied now.
local function applyArg(actor: Actor, arg: string, instant: boolean)
	if actor.pendingArg ~= nil then
		if isMove(arg) then
			if not instant then
				actor.pendingMove = arg
			end
		elseif arg ~= "" then
			actor.pendingArg = arg
		end
		actor.posed = false
	else
		startArg(actor, arg, instant)
	end
end

-- Public -------------------------------------------------------------------------------------------

-- Removes an actor (nothing when it is not on stage).
function StoryCast.leave(castId: string)
	local actor = _actors[castId]
	if actor then
		_actors[castId] = nil
		destroyActor(actor)
	end
end

-- Every actor and prop goes.
function StoryCast.clear()
	for castId, actor in _actors do
		_actors[castId] = nil
		destroyActor(actor)
	end
end

-- The actor stands on stage now.
function StoryCast.has(castId: string): boolean
	return _actors[castId] ~= nil
end

-- A scene's actor step: castId on the mark markId with arg ("", loop, free, leave, an ActorStates
-- stance or move id, or an Anims key it loops). instant: a skipped scene's end state (M7).
function StoryCast.place(castId: string, markId: string, arg: string, instant: boolean?)
	if arg == Values.ActorLeave then
		StoryCast.leave(castId)
		return
	end
	if ClientState.boothIndex() <= 0 then
		return -- no booth: nowhere to stand
	end
	local actor = _actors[castId]
	local mark = if markId ~= "" then ClientState.storyMark(markId) else nil
	if markId ~= "" and mark == nil then
		warnOnce("mark " .. markId, "StoryCast: no Content.StoryMarks row " .. markId)
		return
	end
	if actor == nil then
		if mark == nil then
			return -- an arg for an actor not on stage
		end
		local spawned = spawnActor(castId)
		if spawned == nil then
			return
		end
		actor = spawned
		_actors[castId] = spawned
		local target = markCFrame(spawned, mark)
		if target then
			spawned.base = target
			spawned.model:PivotTo(target)
		end
		ClientState.hookAttribute(spawned.model, Attr.MarkId, markId)
	elseif mark then
		local target = markCFrame(actor, mark)
		if target and target ~= actor.base then
			local cut = instant == true
				or ClientState.reducedMotion()
				or Story.ActorMoveSeconds <= 0
			actor.from = if cut then nil else actor.model:GetPivot()
			actor.moveAt = os.clock()
			actor.base = target
			actor.posed = false
		end
		ClientState.hookAttribute(actor.model, Attr.MarkId, markId)
	end
	applyArg(actor :: Actor, arg, instant == true)
end

-- A line's Talk (M2): the speaker's talk move once, when it stands on stage as a rig whose first
-- clip has started, is not looped, plays no explicit move, and last talked Story.TalkMinSeconds
-- ago or more. A speaker with no talk clip (PIP, VOLT) or not on stage gets nothing.
function StoryCast.speak(castId: string)
	local actor = _actors[castId]
	if actor == nil or actor.binding == nil or actor.looped or actor.pendingArg ~= nil then
		return
	end
	if actor.explicit and acting(actor) then
		return -- Talk never cuts an explicit move
	end
	local now = os.clock()
	if now - actor.talkAt < Story.TalkMinSeconds then
		return
	end
	if playMove(actor, Values.StateTalk) then
		actor.talkAt = now
	end
end

-- Builds or clears the GarageTV's face (governed).
local function tv(actor: Actor, castId: string?)
	local screen = actor.model:FindFirstChild(SCREEN_NAME)
	local gui = if screen then screen:FindFirstChild(TV_GUI_NAME) else nil
	local face = if gui then gui:FindFirstChild(FACE_NAME) else nil
	if face == nil or not face:IsA("GuiObject") then
		warnOnce("tv", "StoryCast: GarageTV.Screen.TvGui.Face is missing")
		return
	end
	local faceFrame = face :: GuiObject
	StageFx.flashSoon(flashKey(), function()
		for _, child in faceFrame:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if castId then
			local pixels, letters = ClientState.castPixels(castId, false)
			ClientState.buildPixels(faceFrame, pixels, letters, faceFrame.ZIndex + 1)
		end
	end)
end

local function neonParts(actor: Actor, names: { string }): { BasePart }
	local parts: { BasePart } = {}
	for _, name in names do
		local part = actor.model:FindFirstChild(name, true)
		if part and part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end
	return parts
end

-- Tweens every part's property to value over seconds, through the governor.
local function governedTween(parts: { BasePart }, goal: { [string]: any }, seconds: number)
	if #parts == 0 then
		return
	end
	StageFx.flashSoon(flashKey(), function()
		local info = TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		for _, part in parts do
			if part.Parent then
				TweenService:Create(part, info, goal):Play()
			end
		end
	end)
end

-- One dip of the tower's Neon (down, then back after hold), each change governed.
local function dip(parts: { BasePart }, hold: number)
	governedTween(parts, { Transparency = TOWER_DIP_TRANSPARENCY }, Motion.Beat.seconds)
	task.delay(hold, function()
		governedTween(parts, { Transparency = 0 }, Motion.Beat.seconds)
	end)
end

-- A soft gold glow on a freed actor, fading out (one governed change, never white).
local function freeGlow(actor: Actor)
	StageFx.flashSoon(flashKey(), function()
		if actor.model.Parent == nil then
			return
		end
		local glow = Instance.new("Highlight")
		glow.Name = HIGHLIGHT_NAME
		glow.FillColor = ClientState.color(GOLD)
		glow.FillTransparency = FREE_GLOW_TRANSPARENCY
		glow.OutlineTransparency = CLEAR
		glow.DepthMode = Enum.HighlightDepthMode.Occluded
		glow.Parent = actor.model
		local info = ClientState.tweenInfo(Motion.Settle, Motion.EaseCam.seconds)
		TweenService:Create(glow, info, { FillTransparency = CLEAR }):Play()
		task.delay(Motion.EaseCam.seconds, function()
			glow:Destroy()
		end)
	end)
end

-- A scene's fx step on an actor or prop (op: tvOn, tvOff, loopPulse, towerPulse, towerFlicker,
-- towerDown, free); arg is tvOn's face (a Cast id). Nothing when the target is not on stage.
function StoryCast.fx(op: string, targetId: string, arg: string)
	local actor = _actors[targetId]
	if actor == nil then
		return
	end
	if op == FX_TV_ON then
		tv(actor, if arg ~= "" then arg else nil)
	elseif op == FX_TV_OFF then
		tv(actor, nil)
	elseif op == FX_LOOP_PULSE then
		local ring = neonParts(actor, { LOOP_RING_NAME })
		governedTween(ring, { Transparency = RING_GLOW_TRANSPARENCY }, Motion.Settle.seconds)
		task.delay(Motion.Settle.seconds + Motion.EaseCam.seconds, function()
			governedTween(ring, { Transparency = CLEAR }, Motion.Settle.seconds)
		end)
	elseif op == FX_TOWER_PULSE then
		dip(neonParts(actor, TOWER_NEON), Motion.EaseCam.seconds)
	elseif op == FX_TOWER_FLICKER then
		local parts = neonParts(actor, TOWER_NEON)
		for step = 0, FLICKER_STEPS - 1 do
			local value = if step % 2 == 0 then TOWER_DIP_TRANSPARENCY else 0
			task.delay(step * FLICKER_STEP_SECONDS, function()
				governedTween(parts, { Transparency = value }, Motion.Beat.seconds)
			end)
		end
	elseif op == FX_TOWER_DOWN then
		governedTween(
			neonParts(actor, TOWER_NEON),
			{ Color = ClientState.color(DARK) },
			TOWER_DOWN_SECONDS
		)
	elseif op == FX_FREE then
		freeGlow(actor)
	else
		warnOnce("fx " .. op, "StoryCast: unknown fx " .. op)
	end
end

-- Lifecycle ----------------------------------------------------------------------------------------

function StoryCast.init(context: ClientState.Context)
	_showGui = context.showGui
	_activeSeen = ClientState.storyActive()
	_boothSeen = ClientState.boothIndex()
	publishRigs()
	local gui = _showGui
	if gui then
		ClientState.hookAttribute(gui, Attr.StoryMoveLog, "")
		ClientState.hookAttribute(gui, Attr.StoryMoveCount, _moveCount)
	end
	ClientState.on(Section.Story, function()
		local active = ClientState.storyActive()
		if active ~= _activeSeen then
			_activeSeen = active
			StoryCast.clear()
		end
	end)
	ClientState.OwnBooth:Connect(function(index: number)
		if index ~= _boothSeen then
			_boothSeen = index
			StoryCast.clear() -- the actors stood in the old booth's ClientFx
		end
	end)
end

-- Every frame: a new rig's first clip (after CrowdFx's frame, M9), moves, VOLT's nod on the looped,
-- the freed hop.
function StoryCast.onRender(_dt: number)
	if next(_actors) == nil then
		return
	end
	local now = os.clock()
	local rm = ClientState.reducedMotion()
	local nodPhase = (now * Story.LoopBpm / SECONDS_PER_MINUTE) % 1
	for _, actor in _actors do
		if actor.pendingArg ~= nil then
			firstClip(actor)
		end
		local moving = actor.from ~= nil
		local nodding = actor.looped and not rm and Story.LoopNodStuds > 0
		local hopping = actor.hopAt ~= NEVER
		if moving or nodding or hopping or not actor.posed then
			local cframe = actor.base
			local from = actor.from
			if from then
				local u = (now - actor.moveAt) / Story.ActorMoveSeconds
				if u >= 1 then
					actor.from = nil
				else
					cframe = from:Lerp(actor.base, ClientState.ease(Motion.EaseCam, u))
				end
			end
			local lift = 0
			if nodding then
				lift -= Story.LoopNodStuds * (1 + math.cos(FULL_TURN * nodPhase)) / 2
			end
			if hopping then
				local u = (now - actor.hopAt) / (Story.FreedHopBeats * beatSeconds())
				if u >= 1 or rm then
					actor.hopAt = NEVER
				else
					lift += Crowd.JumpStuds * HOP_SHAPE * u * (1 - u)
				end
			end
			if lift ~= 0 then
				cframe = CFrame.new(0, lift, 0) * cframe
			end
			actor.model:PivotTo(cframe)
			actor.posed = actor.from == nil and lift == 0
		end
	end
end

return StoryCast
