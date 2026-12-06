--!strict
-- StoryService: the story's only writer (reports/c4/roblox-architect-story.md, Scripts Detail:
-- StoryService): the chapter flow, the loop pressure (LoopHold), scene acks, records and the chapter
-- open rule. One Session per story server, for its owner (ModeService.ownerUserId).
--
-- A chapter (Content.Chapters[i]) opens once it is ready, the owner has booked its venue and has
-- cleared the chapter before it. begin runs its flow from the saved checkpoint (story.active ==
-- i and checkpoint > 0) or from step 1, with LoopHold at Story.ChapterStartHold. A scene step holds
-- the clock (SetService.hold: the scene's seconds, plus Venue Unlock's longSeconds when that track
-- end swapped a venue) until the owner's Story_SceneDone for that hold or the clock's timeout; then
-- the flow moves on (the scene is marked seen and the checkpoint saved). A track step plays the
-- track with a goal, judged when it ends: drop (a drop started; the song ends at the bar after the
-- drop), free (LoopHold reached 0; the song ends at the next Story.FreeCutPhraseBeats line), win
-- (RhythmService.beatRival), song (at least Story.FreeMinHits hits), ring (the boss's clearHits
-- before the broadcast ring completes). A failed goal holds a retry scene (R_Boss after win or ring,
-- which also re-loops the pit; R_Free otherwise) and plays the same track again. The last step
-- clears the chapter: cleared, the anthem's record (keyed by anthemKey), active and checkpoint 0 in
-- one update, an immediate save, ChapterCleared (and RecordFreed for a new record), Analytics
-- ChapterClear, and the menu. Free play (chapter 0 from the menu) loops the venue's setlist with the
-- pit free and returns to the menu once a new chapter opens; the menu interrupts it at any time (a
-- Story_Begin during free play ends it and starts the choice: the Game Master's decision on review 4a
-- #6). A free goal latches once the pit reaches 0: misses before its phrase cut never undo it.
-- Loop pressure (owner, a chapter or BossTest, the goal track playing): every judged hit frees
-- Story.FreePerHit, a drop's first beat Story.FreePerDrop, and every miss lets the loop creep back
-- Story.LoopCreepPerMiss, never above Story.LoopCreepMax. Outcomes come only from RhythmService's
-- judgements: the client sends a chapter index, or a scene index with the live hold serial and a
-- skipped flag. Handlers fail silently: RateLimiter -> typeof and whole numbers -> range -> owner
-- and story server -> PlayerData.canWrite -> state (Story_Begin: 0 or an open chapter, at the menu
-- (a session left at an idle clock by a failed hook is dropped) or during the owner's free play;
-- Story_SceneDone: the Cold Open's ack on any server (P0, serial 0, marks introSeen), else the live
-- hold's scene and serial).
-- Sole writer of profile.story; the player attributes StoryIntroSeen, StoryCleared, StoryActive,
-- StoryCheckpoint, LoopHold (0 outside an active chapter, rounded to Story.LoopPublishStep), Scene_<id>
-- and Record_<anthemKey>; leaderstats.Tour; and the ReplicatedStorage BroadcastStart and BroadcastEnd.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local Analytics = require(script.Parent.Analytics)
local ModeService = require(script.Parent.ModeService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local RhythmService = require(script.Parent.RhythmService)
local SetService = require(script.Parent.SetService)
local StageService = require(script.Parent.StageService)

type Profile = PlayerData.Profile
type FlowStep = Content.FlowStep
type TrackRow = Content.Track

type Session = {
	player: Player,
	chapter: number, -- the Content.Chapters index; 0 = free play, a BossTest or a one-off scene
	flow: { FlowStep }, -- the chapter's flow (BossTest: its one step)
	flowIndex: number,
	pressure: boolean, -- the loop pressure runs (a chapter or BossTest; never free play)
	test: boolean, -- BossTest: nothing is saved, and the end returns to the menu
	retrying: boolean, -- the live hold is a retry: its release plays the same step again
	loopHold: number, -- 0..1: the share of the pit still looped
	holdSerial: number, -- the live hold's SceneSerial (0 none)
	holdScene: number, -- the live hold's Content.Scenes index
	oneOff: boolean, -- DevHooks Scene: the hold ends at the menu
	pendingScene: number, -- DevHooks Scene: held once the playing track ends (0 none)
	trackSerial: number, -- the goal track's SetService serial (0 none)
	rowIndex: number, -- the goal track's Content.Tracks index
	goal: string, -- the goal track's Values.Goal* ("" outside a goal track and in free play)
	hits: number,
	dropSeen: boolean,
	cut: boolean, -- the goal track was cut short (once per play)
	won: boolean, -- ring: clearHits came before the ring completed
	broadcastEnd: number, -- ring: BroadcastEnd (server time), 0 before its beat 0
	setlist: number, -- free play: the Content.Setlists index
	freeCursor: number, -- free play: the next setlist position
	openedSeen: { [number]: boolean }, -- chapters open when the session began
}

local Attr = Content.Attributes
local Values = Content.Values
local StoryCfg = Balance.Story

local REMOTE_STORY_BEGIN = "Story_Begin"
local REMOTE_STORY_SCENE_DONE = "Story_SceneDone"
local MESSAGE_CHAPTER_CLEARED = "ChapterCleared"
local MESSAGE_RECORD_FREED = "RecordFreed"
local INTRO_SCENE = "P0" -- the Cold Open: client-only, its ack marks introSeen
local RETRY_FREE_SCENE = "R_Free" -- the retry after a drop, free or song goal
local RETRY_BOSS_SCENE = "R_Boss" -- the retry after a win or ring goal
local VENUE_UNLOCK = "VenueUnlock" -- a hold after a venue swap lasts this moment's longSeconds more
local BOSS_TEST_TRACK = "frostset" -- DevHooks BossTest's one win goal
local FREE_PLAY = 0 -- chapter 0: free play (from the menu), or the default chapter (Mode_Choose)
local NO_ACTIVE = 0 -- story.active and story.checkpoint: none
local NO_SERIAL = 0
local NO_SCENE = 0
local NO_TIME = 0
local FIRST_SCENE = 1
local FIRST_FLOW_STEP = 1
local FIRST_BEAT = 0
local NEXT_BEAT = 1
local ANTHEM_SLOT = 1 -- free play loops the setlist's tracks, then its anthem
local INTRO_SEEN = 1
local LOOP_FREE = 0 -- LoopHold: every fan free
local LOOP_FULL = 1 -- LoopHold: every fan looped
local ROUND_HALF = 0.5
local DEV_SCENE = "Scene"
local DEV_LOOP_HOLD = "LoopHold"
local DEV_CHAPTER = "Chapter"
local DEV_BOSS_TEST = "BossTest"
local DEV_STORY_STATE = "StoryState"

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("StoryService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Story_Begin = remoteEvent(REMOTE_STORY_BEGIN),
	Story_SceneDone = remoteEvent(REMOTE_STORY_SCENE_DONE),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local StoryService = {}

local _initialized = false
local _session: Session? = nil
local _introIndex = NO_SCENE
local _retryFree = NO_SCENE
local _retryBoss = NO_SCENE

-- Helpers ----------------------------------------------------------------------------------------------

local function isWhole(value: unknown): boolean
	return typeof(value) == "number"
		and value == value
		and math.abs(value :: number) ~= math.huge
		and (value :: number) % 1 == 0
end

local function setIfChanged(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

-- The one writer of _session and of RS StoryFreePlay: true only for beginFreePlay's session (the
-- client offers the menu over it), false when any other session begins and when a session ends or
-- is dropped (the menu included).
local function setSession(session: Session?, freePlay: boolean)
	_session = session
	setIfChanged(ReplicatedStorage, Attr.StoryFreePlay, session ~= nil and freePlay)
end

local function notify(player: Player, messageId: string, a: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, a)
	end
end

local function setLeaderTour(player: Player, cleared: number)
	local folder = player:FindFirstChild(Attr.LeaderstatsFolder)
	local stat = if folder then folder:FindFirstChild(Attr.LeaderTour) else nil
	if stat and stat:IsA("IntValue") and stat.Value ~= cleared then
		stat.Value = cleared
	end
end

-- The LoopHold attribute's value: the session's, rounded, while its loop pressure runs; else 0.
local function loopValue(session: Session?): number
	if session == nil or not session.pressure then
		return LOOP_FREE
	end
	local step = StoryCfg.LoopPublishStep
	return math.floor(session.loopHold / step + ROUND_HALF) * step
end

local function publishLoop(session: Session)
	setIfChanged(session.player, Attr.LoopHold, loopValue(session))
end

local function currentSerial(): number
	local track = SetService.current()
	return if track then track.serial else NO_SERIAL
end

local function newSession(
	player: Player,
	chapter: number,
	flow: { FlowStep },
	pressure: boolean
): Session
	return {
		player = player,
		chapter = chapter,
		flow = flow,
		flowIndex = FIRST_FLOW_STEP,
		pressure = pressure,
		test = false,
		retrying = false,
		loopHold = LOOP_FREE,
		holdSerial = NO_SERIAL,
		holdScene = NO_SCENE,
		oneOff = false,
		pendingScene = NO_SCENE,
		trackSerial = NO_SERIAL,
		rowIndex = 0,
		goal = "",
		hits = 0,
		dropSeen = false,
		cut = false,
		won = false,
		broadcastEnd = NO_TIME,
		setlist = 0,
		freeCursor = 1,
		openedSeen = {},
	}
end

-- Public: state the menu and ModeService read --------------------------------------------------------

-- Every attribute this module writes (unchanged values are skipped): the story fields, a Scene_<id>
-- per seen scene and a Record_<anthemKey> per freed record (known rows only), leaderstats.Tour and
-- LoopHold.
function StoryService.publish(player: Player)
	if player.Parent ~= Players then
		return
	end
	local profile = PlayerData.get(player)
	if profile then
		local story = profile.story
		setIfChanged(player, Attr.StoryIntroSeen, story.introSeen)
		setIfChanged(player, Attr.StoryCleared, story.cleared)
		setIfChanged(player, Attr.StoryActive, story.active)
		setIfChanged(player, Attr.StoryCheckpoint, story.checkpoint)
		-- Every known row, true / os.time or nil: a DevHooks Rejoin onto a seed with less progress (the
		-- same Player instance) leaves no stale Scene_ or Record_ attribute behind.
		for _, row in Content.Scenes do
			setIfChanged(
				player,
				Attr.ScenePrefix .. row.id,
				if story.scenesSeen[row.id] then true else nil
			)
		end
		for _, row in Content.Setlists do
			setIfChanged(player, Attr.RecordPrefix .. row.anthemKey, story.records[row.anthemKey])
		end
		setLeaderTour(player, story.cleared)
	end
	local session = _session
	setIfChanged(
		player,
		Attr.LoopHold,
		if session and session.player == player then loopValue(session) else LOOP_FREE
	)
end

-- True when chapter chapterIndex is ready, its venue is booked and the chapter before is cleared.
function StoryService.isOpen(profile: Profile, chapterIndex: number): boolean
	local row = Content.Chapters[chapterIndex]
	return row ~= nil
		and row.ready
		and profile.venue >= row.venue
		and profile.story.cleared >= chapterIndex - 1
end

-- The chapter Mode_Choose(2, 0) starts: the active one, else the lowest open uncleared one, else 0
-- (free play).
function StoryService.defaultChapter(profile: Profile): number
	local story = profile.story
	if story.active > NO_ACTIVE and Content.Chapters[story.active] ~= nil then
		return story.active
	end
	for index in Content.Chapters do
		if index > story.cleared and StoryService.isOpen(profile, index) then
			return index
		end
	end
	return FREE_PLAY
end

local function openChapters(profile: Profile): { [number]: boolean }
	local open: { [number]: boolean } = {}
	for index in Content.Chapters do
		if StoryService.isOpen(profile, index) then
			open[index] = true
		end
	end
	return open
end

-- The flow -----------------------------------------------------------------------------------------------

local function markSeen(player: Player, sceneId: string)
	local profile = PlayerData.get(player)
	if profile == nil or profile.story.scenesSeen[sceneId] then
		return
	end
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.story.scenesSeen[sceneId] = true
	end)
	if ok then
		setIfChanged(player, Attr.ScenePrefix .. sceneId, true)
	end
end

local function saveCheckpoint(session: Session)
	if session.test or not session.pressure or session.flowIndex > #session.flow then
		return
	end
	local chapter, flowIndex = session.chapter, session.flowIndex
	PlayerData.update(session.player, function(draft: Profile)
		draft.story.active = chapter
		draft.story.checkpoint = flowIndex
	end)
	StoryService.publish(session.player)
end

-- The session is over: LoopHold 0 and the menu.
local function endSession(session: Session)
	if _session == session then
		setSession(nil, false)
	end
	StoryService.publish(session.player)
	SetService.idle()
end

-- The chapter's last step is done (a BossTest or free play only returns to the menu).
local function clearChapter(session: Session)
	local player = session.player
	if session.test or session.chapter == FREE_PLAY then
		endSession(session)
		return
	end
	local chapterIndex = session.chapter
	local chapterRow = Content.Chapters[chapterIndex]
	local setlistIndex = Content.SetlistIndex[chapterRow.setlist]
	local anthemKey = Content.Setlists[setlistIndex].anthemKey
	local newRecord = false
	local now = os.time()
	local cleared = PlayerData.update(player, function(draft: Profile)
		newRecord = false
		local story = draft.story
		story.cleared = math.max(story.cleared, chapterIndex)
		if story.records[anthemKey] == nil then
			story.records[anthemKey] = now
			newRecord = true
		end
		story.active = NO_ACTIVE
		story.checkpoint = NO_ACTIVE
	end)
	if cleared then
		task.spawn(PlayerData.saveNow, player)
		notify(player, MESSAGE_CHAPTER_CLEARED, chapterIndex)
		if newRecord then
			notify(player, MESSAGE_RECORD_FREED, setlistIndex)
		end
		local profile = PlayerData.get(player)
		Analytics.custom(
			player,
			Analytics.Custom.ChapterClear,
			if profile then profile.stats.playSeconds else nil,
			chapterRow.venue
		)
	end
	endSession(session)
end

-- A goal track's fields, fresh for one play; returns the row to play.
local function prepareGoal(session: Session, rowIndex: number, goal: string): number
	session.rowIndex = rowIndex
	session.goal = goal
	session.hits = 0
	session.dropSeen = false
	session.cut = false
	session.won = false
	session.broadcastEnd = NO_TIME
	session.holdSerial = NO_SERIAL
	session.holdScene = NO_SCENE
	setIfChanged(ReplicatedStorage, Attr.BroadcastStart, NO_TIME)
	setIfChanged(ReplicatedStorage, Attr.BroadcastEnd, NO_TIME)
	return rowIndex
end

local function holdScene(session: Session, sceneIndex: number, swapped: boolean)
	local extra = if swapped then Content.MomentById[VENUE_UNLOCK].longSeconds else 0
	session.trackSerial = NO_SERIAL
	session.goal = ""
	session.holdScene = sceneIndex
	session.holdSerial = SetService.hold(sceneIndex, Content.Scenes[sceneIndex].seconds + extra)
	publishLoop(session)
end

-- Free play: the setlist's next track (its tracks, then its anthem, round and round).
local function playFree(session: Session)
	local setlist = Content.Setlists[session.setlist]
	local count = #setlist.tracks + ANTHEM_SLOT
	local position = (session.freeCursor - 1) % count + 1
	session.freeCursor = position + 1
	local trackId = if position <= #setlist.tracks then setlist.tracks[position] else setlist.anthem
	SetService.play(prepareGoal(session, Content.TrackIndex[trackId], ""))
	session.trackSerial = currentSerial()
end

-- The step at flowIndex: a scene holds the clock, a track plays with its goal, none clears.
local function run(session: Session, swapped: boolean)
	local step = session.flow[session.flowIndex]
	if step == nil then
		clearChapter(session)
		return
	end
	if step.kind == Values.FlowScene then
		holdScene(session, Content.SceneIndex[step.ref], swapped)
		return
	end
	SetService.play(prepareGoal(session, Content.TrackIndex[step.ref], step.goal))
	session.trackSerial = currentSerial()
end

-- The live hold (serial) is done, by the owner's ack or the clock's timeout.
local function finishScene(session: Session, serial: number)
	if serial == NO_SERIAL or serial ~= session.holdSerial then
		return
	end
	local sceneRow = Content.Scenes[session.holdScene]
	session.holdSerial = NO_SERIAL
	if sceneRow and not session.test then
		markSeen(session.player, sceneRow.id)
	end
	if session.oneOff then
		session.oneOff = false
		SetService.release(serial)
		endSession(session)
		return
	end
	if session.retrying then
		session.retrying = false
		local step = session.flow[session.flowIndex]
		SetService.queue(prepareGoal(session, Content.TrackIndex[step.ref], step.goal))
		SetService.release(serial)
		session.trackSerial = currentSerial()
		return
	end
	session.flowIndex += 1
	saveCheckpoint(session)
	local step = session.flow[session.flowIndex]
	if step == nil then
		SetService.release(serial)
		clearChapter(session)
	elseif step.kind == Values.FlowTrack then
		SetService.queue(prepareGoal(session, Content.TrackIndex[step.ref], step.goal))
		SetService.release(serial)
		session.trackSerial = currentSerial()
	else
		SetService.release(serial)
		holdScene(session, Content.SceneIndex[step.ref], false)
	end
end

local function goalMet(session: Session, serial: number): boolean
	local goal = session.goal
	if goal == Values.GoalDrop then
		return session.dropSeen
	elseif goal == Values.GoalFree then
		-- Latched: checkFree sets cut the moment the pit reaches 0 (on a free goal, only then), so a miss
		-- in the bars before the phrase cut never undoes a freed pit.
		return session.cut or session.loopHold <= LOOP_FREE
	elseif goal == Values.GoalWin then
		return RhythmService.beatRival(session.player, serial)
	elseif goal == Values.GoalSong then
		return session.hits >= StoryCfg.FreeMinHits
	elseif goal == Values.GoalRing then
		return session.won
	end
	return false
end

-- Free play: a ready chapter opened since the session began.
local function newlyOpened(session: Session): boolean
	local profile = PlayerData.get(session.player)
	if profile == nil then
		return false
	end
	for index in Content.Chapters do
		if not session.openedSeen[index] and StoryService.isOpen(profile, index) then
			return true
		end
	end
	return false
end

-- SetService's story hooks ---------------------------------------------------------------------------

local function onTrackEnd(_row: TrackRow, serial: number, swapped: boolean)
	local session = _session
	if session == nil then
		return -- the clock idles
	end
	if session.pendingScene ~= NO_SCENE then
		local sceneIndex = session.pendingScene
		session.pendingScene = NO_SCENE
		session.retrying = false
		session.oneOff = true
		holdScene(session, sceneIndex, swapped)
		return
	end
	if serial ~= session.trackSerial then
		endSession(session) -- not this session's track: back to the menu
		return
	end
	session.trackSerial = NO_SERIAL
	if not session.pressure then
		if newlyOpened(session) then
			endSession(session)
		else
			playFree(session)
		end
		return
	end
	if goalMet(session, serial) then
		session.flowIndex += 1
		saveCheckpoint(session)
		run(session, swapped)
		return
	end
	session.retrying = true
	if session.goal == Values.GoalWin or session.goal == Values.GoalRing then
		session.loopHold = StoryCfg.ChapterStartHold -- the boss looped everyone again
		holdScene(session, _retryBoss, swapped)
	else
		holdScene(session, _retryFree, swapped)
	end
end

local function onSceneTimeout(serial: number)
	local session = _session
	if session then
		finishScene(session, serial)
	end
end

-- The ring goal (the finale): the broadcast ring starts at beat 0; clearHits first wins and ends the
-- song at the next bar, the ring completing first ends it at the next beat.
local function onBeat(k: number, serial: number)
	local session = _session
	if session == nil or session.goal ~= Values.GoalRing or serial ~= session.trackSerial then
		return
	end
	local track = SetService.current()
	if track == nil then
		return
	end
	if k == FIRST_BEAT and session.broadcastEnd == NO_TIME then
		session.broadcastEnd = track.startTime + StoryCfg.BroadcastSeconds
		setIfChanged(ReplicatedStorage, Attr.BroadcastStart, track.startTime)
		setIfChanged(ReplicatedStorage, Attr.BroadcastEnd, session.broadcastEnd)
	end
	if session.won or session.cut then
		return -- decided: a win, or the ring completed first (hits in its closing beats never win)
	end
	if RhythmService.bossHitsOf(session.player) >= Content.Tracks[session.rowIndex].clearHits then
		session.won = true
		session.cut = true
		-- the next bar the clock can still reach
		SetService.cutAt(RhythmMath.nextBar(SetService.cutFloor()))
	elseif
		session.broadcastEnd ~= NO_TIME and workspace:GetServerTimeNow() >= session.broadcastEnd
	then
		session.cut = true
		SetService.cutAt(k + NEXT_BEAT)
	end
end

-- RhythmService's judge hook -------------------------------------------------------------------------

-- The owner's session while its loop pressure runs and its goal track is the one playing.
local function activeGoal(player: Player): Session?
	local session = _session
	if session == nil or session.player ~= player or not session.pressure then
		return nil
	end
	if session.trackSerial == NO_SERIAL or session.trackSerial ~= currentSerial() then
		return nil
	end
	return session
end

-- A free goal whose pit just reached 0 ends the song at the next phrase line.
local function checkFree(session: Session)
	if session.goal ~= Values.GoalFree or session.cut or session.loopHold > LOOP_FREE then
		return
	end
	session.cut = true
	local phrase = StoryCfg.FreeCutPhraseBeats
	SetService.cutAt(math.ceil(SetService.cutFloor() / phrase) * phrase)
end

local function onHit(player: Player, _inDrop: boolean)
	local session = activeGoal(player)
	if session == nil then
		return
	end
	session.loopHold = math.max(LOOP_FREE, session.loopHold - StoryCfg.FreePerHit)
	session.hits += 1
	checkFree(session)
	publishLoop(session)
end

local function onMiss(player: Player)
	local session = activeGoal(player)
	if session == nil then
		return
	end
	if session.goal == Values.GoalFree and session.cut then
		return -- the pit is free: the song plays out to its phrase cut and the LOOP bar stays FREE!
	end
	local crept = math.min(session.loopHold + StoryCfg.LoopCreepPerMiss, StoryCfg.LoopCreepMax)
	session.loopHold = math.max(session.loopHold, crept)
	publishLoop(session)
end

local function onDropStart(player: Player)
	local session = activeGoal(player)
	if session == nil then
		return
	end
	session.loopHold = math.max(LOOP_FREE, session.loopHold - StoryCfg.FreePerDrop)
	session.dropSeen = true
	if session.goal == Values.GoalDrop and not session.cut then
		local booth = StageService.boothModel(player)
		local dropEnd = if booth then booth:GetAttribute(Attr.DropEndBeat) else nil
		if type(dropEnd) == "number" and dropEnd >= FIRST_BEAT then
			session.cut = true
			SetService.cutAt(RhythmMath.nextBar(dropEnd))
		end
	end
	checkFree(session)
	publishLoop(session)
end

-- Starting a session ---------------------------------------------------------------------------------

local function setlistForVenue(venue: number): number?
	for index, row in Content.Setlists do
		if row.venue == venue then
			return index
		end
	end
	return nil
end

local function beginFreePlay(player: Player, profile: Profile): boolean
	local setlistIndex = setlistForVenue(profile.venue)
	if setlistIndex == nil then
		return false
	end
	local session = newSession(player, FREE_PLAY, {}, false)
	session.setlist = setlistIndex
	session.openedSeen = openChapters(profile)
	setSession(session, true)
	StoryService.publish(player)
	playFree(session)
	return true
end

-- Starts chapter chapterIndex for the story server's owner (0: the default chapter, or free play
-- when freePlayOnZero, which only the menu's Story_Begin passes). A chapter resumes at its saved
-- checkpoint. False when this is not a story server, the player is not the owner or cannot write, or
-- the chapter is not open.
function StoryService.begin(player: Player, chapterIndex: number, freePlayOnZero: boolean): boolean
	if
		not SetService.isStory()
		or ModeService.ownerUserId() ~= player.UserId
		or not PlayerData.canWrite(player)
	then
		return false
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return false
	end
	local chapter = chapterIndex
	if chapter == FREE_PLAY and not freePlayOnZero then
		chapter = StoryService.defaultChapter(profile)
	end
	if chapter == FREE_PLAY then
		return beginFreePlay(player, profile)
	end
	local row = Content.Chapters[chapter]
	if row == nil or not StoryService.isOpen(profile, chapter) then
		return false
	end
	local story = profile.story
	local flowIndex = if story.active == chapter
			and story.checkpoint > NO_ACTIVE
			and story.checkpoint <= #row.flow
		then story.checkpoint
		else FIRST_FLOW_STEP
	local saved = PlayerData.update(player, function(draft: Profile)
		draft.story.active = chapter
		draft.story.checkpoint = flowIndex
	end)
	if not saved then
		return false
	end
	local session = newSession(player, chapter, row.flow, true)
	session.flowIndex = flowIndex
	session.loopHold = StoryCfg.ChapterStartHold
	session.openedSeen = openChapters(profile)
	setSession(session, false)
	StoryService.publish(player)
	run(session, false)
	return true
end

-- The handlers -------------------------------------------------------------------------------------------

local function markIntroSeen(player: Player)
	local profile = PlayerData.get(player)
	if profile == nil or profile.story.introSeen == INTRO_SEEN then
		return
	end
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.story.introSeen = INTRO_SEEN
		draft.story.scenesSeen[INTRO_SCENE] = true
	end)
	if ok then
		StoryService.publish(player)
	end
end

local function onStoryBegin(player: Player, chapterIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_STORY_BEGIN) then
		return
	end
	if not isWhole(chapterIndex) then
		return
	end
	local chapter = chapterIndex :: number
	if chapter < FREE_PLAY or chapter > #Content.Chapters then
		return
	end
	if not SetService.isStory() or ModeService.ownerUserId() ~= player.UserId then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or (chapter ~= FREE_PLAY and not StoryService.isOpen(profile, chapter)) then
		return
	end
	local session = _session
	if SetService.isIdle() then
		if session ~= nil then
			-- A live session always holds a scene or plays a track: a session at an idle clock is one a
			-- failed story hook left behind when SetService fell back to the menu.
			warn("StoryService: dropped a stale session at the menu")
			setSession(nil, false)
		end
	elseif
		session ~= nil
		and session.player == player
		and not session.pressure
		and not session.oneOff
		and session.pendingScene == NO_SCENE
	then
		setSession(nil, false) -- free play: the menu's choice ends it (begin stops its track)
	else
		return
	end
	StoryService.begin(player, chapter, true)
end

local function onStorySceneDone(
	player: Player,
	sceneIndex: unknown,
	holdSerial: unknown,
	skipped: unknown
)
	if not RateLimiter.allow(player, REMOTE_STORY_SCENE_DONE) then
		return
	end
	if not isWhole(sceneIndex) or not isWhole(holdSerial) or typeof(skipped) ~= "boolean" then
		return
	end
	local index = sceneIndex :: number
	local serial = holdSerial :: number
	if index < FIRST_SCENE or index > #Content.Scenes or serial < NO_SERIAL then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	if index == _introIndex and serial == NO_SERIAL then
		markIntroSeen(player) -- the Cold Open, on any server (a no-op once introSeen is 1)
		return
	end
	local session = _session
	if session == nil or session.player ~= player or not SetService.isStory() then
		return
	end
	local liveScene, liveSerial = SetService.scene()
	if liveScene ~= index or liveSerial ~= serial then
		return -- not the live hold
	end
	finishScene(session, serial)
end

-- DevHooks (Studio only) -----------------------------------------------------------------------------

local function devScene(player: Player, sceneId: unknown): string
	local sceneIndex = if type(sceneId) == "string" then Content.SceneIndex[sceneId] else nil
	if sceneIndex == nil then
		return "no scene"
	end
	local session = _session
	if session == nil or session.player ~= player then
		session = newSession(player, FREE_PLAY, {}, false)
		setSession(session, false)
	end
	local live = session :: Session
	live.retrying = false
	if SetService.current() ~= nil then
		live.pendingScene = sceneIndex -- held as a one-off once the track ends at the next bar
		SetService.cutAt(RhythmMath.nextBar(SetService.cutFloor()))
	else
		live.oneOff = true
		holdScene(live, sceneIndex, false)
	end
	return "ok " .. tostring(sceneId)
end

local function devLoopHold(player: Player, value: unknown): string
	local session = _session
	if session == nil or session.player ~= player or not session.pressure then
		return "no chapter"
	end
	if typeof(value) ~= "number" or value ~= value then
		return "bad arguments"
	end
	local hold = value :: number
	if hold < LOOP_FREE or hold > LOOP_FULL then
		return "bad arguments"
	end
	session.loopHold = hold
	checkFree(session)
	publishLoop(session)
	return "ok " .. tostring(hold)
end

local function devChapter(player: Player, index: unknown, beginNow: unknown): string
	if not isWhole(index) or (index :: number) < 1 or (index :: number) > #Content.Chapters then
		return "bad arguments"
	end
	if beginNow ~= nil and type(beginNow) ~= "boolean" then
		return "bad arguments"
	end
	if not PlayerData.canWrite(player) then
		return "not ready"
	end
	local chapter = index :: number
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.story.cleared = math.max(draft.story.cleared, chapter - 1)
		draft.story.active = NO_ACTIVE
		draft.story.checkpoint = NO_ACTIVE
	end)
	if not ok then
		return "refused"
	end
	StoryService.publish(player)
	if beginNow ~= true then
		return "ok chapter " .. chapter
	end
	local row = Content.Chapters[chapter]
	local profile = PlayerData.get(player)
	if profile and profile.venue < row.venue then
		return "locked venue"
	end
	if not row.ready then
		return "chapter not ready"
	end
	if not SetService.isStory() then
		return "story mode only"
	end
	return if StoryService.begin(player, chapter, false)
		then "ok begin " .. chapter
		else "not begun"
end

local function devBossTest(player: Player): string
	if not PlayerData.canWrite(player) then
		return "not ready"
	end
	local step: FlowStep = { kind = Values.FlowTrack, ref = BOSS_TEST_TRACK, goal = Values.GoalWin }
	local session = newSession(player, FREE_PLAY, { step }, true)
	session.test = true
	session.loopHold = StoryCfg.ChapterStartHold
	setSession(session, false)
	StoryService.publish(player)
	run(session, false)
	return "ok " .. BOSS_TEST_TRACK
end

local function devStoryState(): string
	local session = _session
	if session == nil then
		return "no session"
	end
	return HttpService:JSONEncode({
		chapter = session.chapter,
		flowIndex = session.flowIndex,
		goal = session.goal,
		loopHold = session.loopHold,
		hits = session.hits,
		dropSeen = session.dropSeen,
		cut = session.cut,
		holdSerial = session.holdSerial,
		retrying = session.retrying,
	})
end

-- Studio only; only Main's DevHooks reaches it. Scene(player, sceneId): a one-off hold of that scene
-- (after the playing track, cut at the next bar), then the menu. LoopHold(player, 0..1). Chapter(
-- player, index, begin?): cleared = max(cleared, index - 1), active and checkpoint 0, and with begin
-- true that chapter begins ("locked venue" when the venue is short: DevHooks Venue first).
-- BossTest(player): frostset as a one-step win goal with R_Boss retries, then the menu. StoryState():
-- the session as JSON. Scene and BossTest need a story server's owner. Returns a short string.
function StoryService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("StoryService.dev is Studio only")
	end
	if op == DEV_STORY_STATE then
		return devStoryState()
	elseif op == DEV_LOOP_HOLD then
		return devLoopHold(player, first)
	elseif op == DEV_CHAPTER then
		return devChapter(player, first, second)
	elseif op ~= DEV_SCENE and op ~= DEV_BOSS_TEST then
		return "unknown op"
	end
	if not SetService.isStory() then
		return "story mode only"
	end
	if ModeService.ownerUserId() ~= player.UserId then
		return "not the owner"
	end
	if op == DEV_SCENE then
		return devScene(player, first)
	end
	return devBossTest(player)
end

-- Lifecycle ------------------------------------------------------------------------------------------

-- Join (Main's joinData, after RhythmService.onJoin): every attribute; a story server's owner then
-- starts the teleport's chapter hint when it is 0 or open (else the menu).
function StoryService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	StoryService.publish(player)
	if not SetService.isStory() or ModeService.ownerUserId() ~= player.UserId then
		return
	end
	local profile = PlayerData.get(player)
	Analytics.custom(
		player,
		Analytics.Custom.StoryEntered,
		nil,
		if profile then profile.venue else nil
	)
	local hint = ModeService.takeHint(player)
	if
		hint ~= nil
		and profile ~= nil
		and (hint == FREE_PLAY or StoryService.isOpen(profile, hint))
		and StoryService.begin(player, hint, false)
	then
		return
	end
	SetService.idle()
end

-- Leave (Main, before ModeService.clear): the owner's session goes and the clock returns to the menu.
function StoryService.clear(player: Player)
	local session = _session
	if session and session.player == player then
		setSession(nil, false)
		SetService.idle()
	end
end

-- Binds Story_Begin and Story_SceneDone and installs the judge and clock hooks. Main runs it after
-- MonetizationService.init, before ModeService.init.
function StoryService.init()
	if _initialized then
		return
	end
	_initialized = true
	setIfChanged(ReplicatedStorage, Attr.StoryFreePlay, false)
	_introIndex = Content.SceneIndex[INTRO_SCENE]
	_retryFree = Content.SceneIndex[RETRY_FREE_SCENE]
	_retryBoss = Content.SceneIndex[RETRY_BOSS_SCENE]
	assert(
		_introIndex ~= nil and _retryFree ~= nil and _retryBoss ~= nil,
		"StoryService: Content.Scenes needs P0, R_Free and R_Boss"
	)
	assert(
		Content.TrackIndex[BOSS_TEST_TRACK] ~= nil,
		"StoryService: Content.Tracks needs " .. BOSS_TEST_TRACK
	)
	assert(
		Content.MomentById[VENUE_UNLOCK] ~= nil,
		"StoryService: Content.Moments needs " .. VENUE_UNLOCK
	)
	RhythmService.setJudgeHook({ onHit = onHit, onMiss = onMiss, onDropStart = onDropStart })
	SetService.setStoryHooks({
		onTrackEnd = onTrackEnd,
		onBeat = onBeat,
		onSceneTimeout = onSceneTimeout,
	})
	Remotes.Story_Begin.OnServerEvent:Connect(onStoryBegin)
	Remotes.Story_SceneDone.OnServerEvent:Connect(onStorySceneDone)
end

return table.freeze(StoryService)
