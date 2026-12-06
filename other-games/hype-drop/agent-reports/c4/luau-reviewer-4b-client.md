=== REVIEW REPORT ===
Cycle: 4 (HYPE DROP story build "The Forever Loop"), review round 4b: the story client (run S6)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c4/luau-reviewer-4b-client.md (not written by me: this session's harness forbids report files, so this message is the report. Game Master, please file it there.)
Architecture: T-Interactive/games/drop/reports/c4/roblox-architect-story.md (Build Order 4, UI Brief, Scenes, Walkthrough, Data Flow)
Task: review run S6's 12 client files (StoryCast, StoryClient new; ClientState, CameraRig, MusicSync, CrowdFx, StageFx, Hud, Showtime, Notify, ButtonFeel, DropClient changed) and the GUI chunks c4-1..c4-4
Scope: MEDIUM. Read in full: the 2 new modules (1,247 lines) and the 4 GUI chunks (886 lines). Read in full: every changed hunk of the 10 modified scripts, diffed against the cycle-2 mirror (2,374 diff lines). Checked 22 integration points: the BeatInput→Prediction→Showtime.onTap tap path; DropClient boot and render order; ShowFx.bindWall against StageFx's ShowLayer move; the ClientState.showLayer cache; StageFx flashAllowed/flashSoon/deferred flush; Showtime endPlay/startPlay/walkPlay/stepSafety/onPlaying/onGapStart/playCutscene/onResult/showVs; the Hud gate/reveal/fade; MusicSync's clock path; ModeService joinArena/_chosen/clear/onModeChoose; StoryService.begin/beginFreePlay; RhythmService passive pay; every Content Copy/Values/Attributes key and every Balance.Story key used; Cast, Shots and Moments rows; Notify; ButtonFeel; Panels and MonetizationService for the purchase checks. Out of scope: the server (review 4a), and S6 #2 (buglist #30, not reproduced).
Completeness: GAP: the unchanged regions of Showtime (3,934 lines), StageFx, CrowdFx, Hud and ClientState were read only where changed code calls into them (named above). Every changed line and both new files were read to their last line (StoryClient 706/706, StoryCast 541/541).
Play session: running per get_studio_state (Play; Client and Server; S5's session, not started by me). No Edit datamodel was available, so every check used the offline tree the Game Master proved byte-identical to Studio.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (scratch mirror-gate on the combined tree; R1 is clear because Story_Begin and Story_SceneDone now have senders in ClientState). Everything below is outside what the gates can see.

ISSUES: 8 (CRITICAL 0, HIGH 1, MEDIUM 2, LOW 5)

#1 [HIGH]: An Unsaved profile gets no title, and an Unsaved story owner cannot leave (the client half of server review 4a #2)
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState:2166-2173 (canChooseMode); Client.StoryClient:460-473 (wantedState, arena branch) and :399-412 (refreshTitle)   (offline: StarterPlayer/StarterPlayerScripts/Client/ClientState.luau:2171, StoryClient.luau:467)
Expected: per 4a #2 (S5 is applying the server half now), a resolved profile (Ready, or Unsaved during a DataStore outage) can take the arena on both server kinds. The arena writes nothing; only the story needs a profile that saves.
Actual: the Title state requires DataState == Ready, and canChooseMode refuses every mode unless the profile is Ready. With StoryClient running, DropClient's fallback (S5's Unsaved path) never fires (`if not storyClientRuns`).
Impact: during a DataStore outage every arena joiner sits with no booth and no title for Story.ChooseTimeoutSeconds (120 s), with nothing on screen to explain it. On a story server, an Unsaved owner sees the menu, but LIVE ARENA is refused locally (NotReady). They have no exit except quitting, even after S5's server fix lands.
Fix: luau-scripter — let canChooseMode accept Unsaved for the arena mode, show the Title for Ready or Unsaved, and hide STORY unless the profile is Ready.
Current code (ClientState, unique with its first lines):
```lua
function ClientState.canChooseMode(modeIndex: number, chapterIndex: number): (boolean, string)
	local mode = ClientState.rowAt(Content.Modes, modeIndex)
	if mode == nil or ClientState.whole(chapterIndex, 0, #Content.Chapters) == nil then
		return false, Refusals.Range
	end
	if ClientState.dataState() ~= States.DataReady then
		return false, Refusals.NotReady
	end
```
Replacement code (ClientState; the rest of the function is unchanged):
```lua
function ClientState.canChooseMode(modeIndex: number, chapterIndex: number): (boolean, string)
	local mode = ClientState.rowAt(Content.Modes, modeIndex)
	if mode == nil or ClientState.whole(chapterIndex, 0, #Content.Chapters) == nil then
		return false, Refusals.Range
	end
	-- The arena takes any resolved profile: Ready, or Unsaved in a DataStore outage (a booth writes
	-- nothing; server review 4a #2). The story needs a profile that saves.
	local data = ClientState.dataState()
	local resolved = data == States.DataReady
		or (data == States.DataUnsaved and mode.id == States.ModeArena)
	if not resolved then
		return false, Refusals.NotReady
	end
```
Current code (StoryClient wantedState):
```lua
		if
			ClientState.awaitingMode()
			and ClientState.dataState() == Values.DataReady
			and not storyOnStage()
			and not coldWaits
		then
			base = STATE_TITLE
		end
```
Replacement code:
```lua
		local data = ClientState.dataState()
		if
			ClientState.awaitingMode()
			and (data == Values.DataReady or data == Values.DataUnsaved)
			and not storyOnStage()
			and not coldWaits
		then
			base = STATE_TITLE -- Unsaved (a DataStore outage) gets LIVE ARENA only (refreshTitle)
		end
```
Current code (StoryClient refreshTitle, its last statement):
```lua
	setText(
		ui.storyLabel,
		if chapter
			then ClientState.copy("TitleStoryContinue", { chapter = chapter.displayName })
			else ClientState.copy("TitleStoryStart")
	)
end
```
Replacement code:
```lua
	setText(
		ui.storyLabel,
		if chapter
			then ClientState.copy("TitleStoryContinue", { chapter = chapter.displayName })
			else ClientState.copy("TitleStoryStart")
	)
	-- the story needs a profile that saves; an Unsaved one (a DataStore outage) gets LIVE ARENA only
	setVisible(ui.storyButton, ClientState.dataState() == Values.DataReady)
end
```
(refreshTitle already re-runs on a Data section change through _contentDirty. Also update StoryClient's header line 13, "your profile is Ready", to "resolved (Ready or Unsaved)".)

#2 [MEDIUM]: The Cold Open can start for a player who already holds an arena booth, and can hold the camera through a count-in
Location: Client.StoryClient:498-505 (stepColdOpen guard); Client.Showtime:3211-3215 (onPlaying)   (offline: StoryClient.luau:498, Showtime.luau:3212)
Expected: P0 "plays booth-less" (spec). No story or Cold Open path takes the camera on a playable beat, and StoryCameraInPlay stays 0.
Actual: stepColdOpen checks Ready, intro unseen, Showtime ready and an arena server, but not AwaitingMode or BoothIndex. ModeService keeps _chosen[UserId] across a leave, so a player who rejoins the same server gets their booth at once (joinArena → claimArena). If their StoryIntroSeen is 0 at that point (the leave-save after the ack failed), the client requests P0 for a booth-holder. In a Gap the safety cuts it at the window. If the request lands in the count-in (SetState Playing, beat < 0), three things hold it: onPlaying skips story plays, tapDue() is false until beat 0, and client plays have no stored window. The Cold Open's world shot then holds the camera through the count-in. At beat 0 CameraRig counts StoryCameraInPlay +1 and eases home over SkipReturnSeconds while the first beats are due. (Mid-track it is a no-op only because stepPlays runs before stepSafety in the same frame.)
Impact: on rare reconnects, the camera swings away from the booth around a track's first beats, and walkthrough A3's hook trips.
Fix: luau-scripter — request the Cold Open only while awaiting the title with no booth. As defence in depth, end a client story play at Playing whenever the player holds a booth.
Current code (StoryClient):
```lua
	if
		ClientState.dataState() ~= Values.DataReady
		or ClientState.storyIntroSeen()
		or not ClientState.showtimeReady()
		or ClientState.serverMode() ~= Values.ModeArena
	then
		return
	end
```
Replacement code:
```lua
	if
		ClientState.dataState() ~= Values.DataReady
		or ClientState.storyIntroSeen()
		or not ClientState.showtimeReady()
		or ClientState.serverMode() ~= Values.ModeArena
		or not ClientState.awaitingMode()
		or ClientState.boothIndex() > 0
	then
		return -- booth-less at the title only (a reconnect that kept its booth sees it next time)
	end
```
Current code (Showtime onPlaying):
```lua
	local stage = _stage
	if stage and stage.scene == nil then
		-- a story play is the safety's (it ends once a beat must be tapped: never booth-less)
		endPlay(stage, false)
	end
```
Replacement code:
```lua
	local stage = _stage
	if stage and (stage.scene == nil or (stage.client and ClientState.boothIndex() > 0)) then
		-- a server hold is the story clock's (endStaleHolds); a booth-less Cold Open plays on (no tap
		-- is due); a client play at a booth (a late Cold Open, a replay) never holds a count-in
		endPlay(stage, false)
	end
```
(Inside a function: no new Showtime module-scope register.)

#3 [MEDIUM]: An open Tour Log rebuilds every page on every beat during free play
Location: Client.StoryClient:129, :307-320 (openTour), :648-652 (init), :695-702 (onRender)   (offline: StoryClient.luau:699)
Expected: the Tour Log rebuilds when what a page shows changes (a scene seen, a record freed, WATCH's menu state).
Actual: _contentDirty is set by the Economy, Venue, Data and Story sections, and every _contentDirty frame in the Tour state calls buildTour. That destroys and re-clones every page, panel and pixel portrait (about 1,000 Frames for the Prologue's 4 pages). Over free play (THE TOUR → TOUR LOG), Cheers move on every beat: RhythmService pays passive gear every beat for ActiveWindowSeconds (30 s) after the last tap, and Space still taps under the Backdrop. openTour also builds once more than needed (onRender builds again on the state change).
Impact: about 2,000 instance creations a second on phones for up to 30 s, and the page list flickers on each beat.
Fix: luau-scripter — keep _contentDirty for the title and cards; rebuild the tour only on a Story or Track section change, and only from onRender.
Current code (line 129):
```lua
local _contentDirty = true -- the title, the cards or the Tour Log need their words again
```
Replacement code:
```lua
local _contentDirty = true -- the title or the cards need their words again
local _tourDirty = false -- an open Tour Log needs its pages again (a scene seen, a record, the menu)
```
Current code (openTour):
```lua
local function openTour()
	local ui = _ui
	if ui == nil then
		return
	end
	_tourOpen = true
	if _tabChapter == 0 then
		_tabChapter = ClientState.storyActive()
	end
	if ClientState.chapterRow(_tabChapter) == nil then
		_tabChapter = 1
	end
	buildTour(ui)
end
```
Replacement code:
```lua
local function openTour()
	if _ui == nil then
		return
	end
	_tourOpen = true -- onRender builds the pages when the Tour state shows
	if _tabChapter == 0 then
		_tabChapter = ClientState.storyActive()
	end
	if ClientState.chapterRow(_tabChapter) == nil then
		_tabChapter = 1
	end
end
```
Current code (init):
```lua
	for _, section in { Section.Story, Section.Economy, Section.Venue, Section.Data } do
		ClientState.on(section, function()
			_contentDirty = true
		end)
	end
```
Replacement code:
```lua
	for _, section in { Section.Story, Section.Economy, Section.Venue, Section.Data } do
		ClientState.on(section, function()
			_contentDirty = true -- the title's and the cards' words (Cheers and Fans move every beat)
		end)
	end
	for _, section in { Section.Story, Section.Track } do
		ClientState.on(section, function()
			_tourDirty = true -- a page's content: seen scenes, freed records, WATCH at the idle menu
		end)
	end
```
Current code (onRender):
```lua
	if _contentDirty and state ~= STATE_HIDDEN then
		_contentDirty = false
		refreshTitle(ui)
		refreshCards()
		if state == STATE_TOUR and not changed then
			buildTour(ui)
		end
	end
```
Replacement code:
```lua
	if _contentDirty and state ~= STATE_HIDDEN then
		_contentDirty = false
		refreshTitle(ui)
		refreshCards()
	end
	if _tourDirty then
		_tourDirty = false
		if state == STATE_TOUR and not changed then
			buildTour(ui)
		end
	end
```
(The tab buttons' own buildTour calls stay.)

#4 [LOW]: CrowdFx's LoopVisor toggles bypass the flash governor
Location: Client.CrowdFx:1719-1738 (setLooped), :1774-1781 (stepLoops)   (offline: CrowdFx.luau:1731, :1735)
Expected: every new brightness or colour change goes through StageFx's governor (the brief names the visors).
Actual: the cards' LoopTint is governed, but setVisor runs ungoverned in setLooped. A mass loop (P0's "all", P1's Looped) turns on up to 24 unlit LaserCyan bands in one frame. Your booth's fans can flip on LoopHold thresholds (a hit −0.009 against a miss +0.006), and the visor then flips unpaced, out of step with the governed tint. The measured worst case stays at or below 3 per second, and the band is small, so this is consistency, not a hazard.
Fix: luau-scripter — move the visor into the tint's governed block (one flash per booth per frame covers both). A capped visor (Story.VisorMax) spends no flash. LOD swaps (parkRig, rig assignment) stay as they are.
Current code (setLooped):
```lua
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
			setVisor(rig, true)
		end
	else
		slot.freedAt = if ClientState.reducedMotion() then NOT_FREED else now
		if rig then
			setVisor(rig, false)
		end
	end
end
```
Replacement code:
```lua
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
```
Current code (stepLoops):
```lua
				local decal = slot.decal
				if decal and slot.tinted ~= slot.looped then
					local flash = _flash
					if flash == nil or flash(FLASH_KEYS[booth]) then
						slot.tinted = slot.looped
						decal.Color3 = if slot.looped then _loopTint else slot.decalColour
					end
				end
```
Replacement code:
```lua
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
```
(StoryCast's actor visors change only on scene steps, at most once per actor per step, so they stay as they are.)

#5 [LOW]: A boss row's result survives a story scene and plays in the next Gap
Location: Client.Showtime:3786-3795 (SetState handler), :3235-3236 (onResult)   (offline: Showtime.luau:3788, :3235)
Expected: SetService's track state outlives a track into a Scene, and every client reader gates on Scene (4a note 1). A scene follows the boss row: R_Boss, or the scene that "replaces BossVictory" (C3_3).
Actual: _result and _bossRow are cleared only at Playing. After a lost boss → R_Boss (Scene) → Gap, onGapStart sees afterBoss and plays BossLost (lightWins included) before the retry, 9+ s late. Reachable this cycle only through DevHooks BossTest (L2); from Chapter 2 on in normal play.
Fix: luau-scripter — drop both on entering a Scene, and ignore a result that arrives during one (both arrival orders). This also shortens S6 #8's 100+ column comment.
Current code:
```lua
	ClientState.SetState:Connect(whenReady(function(state: string)
		if state ~= Values.SetScene then
			StoryFlow.endStaleHolds(-1) -- the story clock let its hold go (a timeout, or the scene's release)
		end
```
Replacement code:
```lua
	ClientState.SetState:Connect(whenReady(function(state: string)
		if state ~= Values.SetScene then
			StoryFlow.endStaleHolds(-1) -- the story clock let its hold go (a timeout or a release)
		else
			-- the scene after a boss row carries its result (R_Boss, or the scene that replaces it)
			_result = nil
			_bossRow = nil
		end
```
Current code:
```lua
local function onResult(won: boolean, cheers: number, fans: number, rival: number)
	local rivalIndex = if Content.Rivals[rival] then rival else 1
```
Replacement code:
```lua
local function onResult(won: boolean, cheers: number, fans: number, rival: number)
	if ClientState.inScene() then
		return -- a story scene carries this boss row's result (its GlowUnlocked toast stays a toast)
	end
	local rivalIndex = if Content.Rivals[rival] then rival else 1
```

#6 [LOW]: TitleGui.TourMenuButton reaches into the bottom-right reserved zone
Location: StarterGui.TitleGui.TourMenuButton (ui/c4-4-tourmenubutton.luau:30-32, 37-41)
Expected: nothing in the bottom-right 180×180 zone (y ≥ 0.538 at 844×390; UI Brief, Mobile Checklist).
Actual: AnchorPoint (1,0), Position (0.981, 0.48), Size (0.15, 0.1) with MinSize 44 px spans y 187-231 px, 21 px inside the zone (from 210 px). The right column has no 44 px gap: PayoutCard covers 0.3-0.47, GearButton 0.308-0.462, and the zone starts at 0.538. Touch controls are off, so nothing is blocked today. This is a rule break, not a broken feature.
Fix: ui-designer (N6) — move it into the CrowdMeter/LoopBar slot, which free play never uses on a solo story server: AnchorPoint (0.5, 0), Position (0.5, 0.251), Size (0.15, 0.1), y 98-142 px. Check it against HoloTagButton with a capture.

#7 [LOW]: The Tour Log's BackButton overlaps RECORDS FREED at 844×390
Location: StarterGui.TitleGui.TourLog.BackButton vs TourLog.Records.RecordsTitle (ui/c4-1-titlegui.luau:318-323, 419-430)
Expected: no overlapping controls.   Actual: the 44 px minimum makes BackButton span 7-51 px of the panel's 242 px. Records starts at 0.16 (39 px), so both share x 467-573 px over y 39-51 px. RecordsTitle draws later and covers part of the button.
Fix: ui-designer — Records Position (0.67, 0.22) and Size (0.3, 0.75), so its title starts at 53 px.

#8 [LOW]: Free play chosen with a chapter in progress has no way back to the menu, and the LOOP bar reads FREE!
Location: Client.ClientState:2048-2055 (freePlay); Client.Hud:599-603 (refreshLoop); ServerScriptService.Services.StoryService:643-655 (beginFreePlay)
Expected: THE TOUR shows in any free play (Game Master's decision after 4a #6), and the LOOP bar shows only in a chapter.
Actual: beginFreePlay leaves profile.story.active unchanged, so StoryActive stays > 0. S6's post-play edit (freePlay requires StoryActive == 0) hides THE TOUR, so the owner has no exit but leaving. The LOOP bar also shows "FREE!" through the whole session. This agrees with S6 #4. It is reachable only when the idle menu shows with StoryActive > 0 (an S5 #4 hook error, a hint for a locked chapter, a DevHooks Rejoin).
Fix: architect / luau-scripter (S5) — publish a session flag (for example RS `StoryFreePlay`, StoryService the only writer, true in beginFreePlay, false otherwise). On the client, freePlay() becomes `isStory() and storyOwner() and (state == SetPlaying or state == SetGap) and sbool(Attr.StoryFreePlay)`, and refreshLoop's `shown` adds `and not ClientState.freePlay()`.

KID SAFETY:
- Paid grants: no S6 file touches purchases. The only PurchaseFinished user is Panels (unchanged, R2 clean), and grants happen only in ProcessReceipt in MonetizationService.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464
- PolicyService: not applicable (no paid random items or paid trading in the story client)
- Free text between players: none. No TextBox in TitleGui, ShowGui.Dialogue, LoopBar or any client script (c4-1 and c4-4 read back 0). Every word is a Content.Copy row or a row's displayName (all 31 Copy keys the new code uses exist). The story never names the player, and the VS card still says YOU (Copy ShowYou, showVs unchanged).
- Client-supplied amount/reward/position/outcome: none. Mode_Choose(modeIndex, chapterIndex), Story_Begin(chapterIndex) and Story_SceneDone(sceneIndex, holdSerial, skipped) send indexes and intents only. Each is pre-checked with the server's own rule, and the server decides everything (story clock, LoopHold, rewards, intro flag).
- Looks: looped faces swap the eyes for a calm cyan band (Cast loopedPixels) and in-world rigs wear the LoopVisor band (LightInfluence 0), never glowing eyes. Mouths stay neutral and freed actors dance at once. towerDown is a 1.5 s fade, with nothing breaking or falling.

VERIFIED CORRECT:
- Security:
  - ClientState is the only sender of Mode_Choose, Story_Begin and Story_SceneDone, besides S5's DropClient fallback, which runs only when StoryClient did not start.
  - Each send goes through claimSend (RemoteCooldowns + SendGapMarginSeconds).
  - Acks go only from endPlay, and only when play.ack is set: server holds (onScene; serial checked server-side) and the Cold Open (requestScene ack true, serial 0). Tour Log replays pass ack false. endStaleHolds clears ack before ending a hold the server let go, and standDown clears without acking.
  - An ack held back by the 0.5 s limit goes on the next allowed frame. A newer ack replaces it, and a stale one is refused by the server's serial check.
  - The Cold Open is requested on arena servers only, so it can no longer collide with a hold ack on a story server.
  - chooseMode, beginChapter and sceneDone send only whole indexes and a boolean.
- Data: no client DataStore use. Scene_*/Record_*/StoryIntroSeen are read-only on the client. A refused send changes nothing.
- Memory and lifecycle:
  - StoryClient, StoryCast, Showtime and CrowdFx connect once at init. Tour WATCH connections die with their clones (Destroy), and tab and card connections live as long as their once-built clones.
  - PlayerGui.HeadlineRival is created once per client: it reuses an existing host, has ResetOnSpawn false, copies HeadlineGui's face, canvas, PixelsPerStud, light and AlwaysOnTop, and sets ZOffset +1.
  - RivalPanel moves at init. ShowLayer moves on StageFx's first onRender, after ShowFx.start's bindWall has cached its references, and ClientState.showLayer() cached it at init. Streaming is off, so it cannot stream back.
  - Inside the host ShowLayer (ZIndex 6) sits over RivalPanel (3), so the glitch, sunglasses and Eyes stay over VOLT's face. dockRival and stepRival keep their Scale values because the canvas is identical.
  - StoryCast:
    - at most Story.ActorMax rigs (counted by binding; props are not counted);
    - placed by PivotTo on the mark;
    - cleared on a StoryActive change, on a booth change, at the idle menu (when no replay runs and StoryActive is 0) and at a replay's end;
    - a skip applies the remaining actor, crowd and wall steps instantly with moves cut (finishStory);
    - every deferred fx closure checks Parent or model.Parent.
  - CrowdFx's _visors count stays balanced (parkRig turns it off; rigs are pooled and never destroyed).
  - Per frame: StoryClient.onRender, StoryCast.onRender, stepLoops, MusicSync.stepStory, stepDialogue and ClientState's scene check allocate nothing. Allocation happens only per line, per move or per held ack. Every loop is bounded.
- Safeties (the brief's arena check):
  - windowEnd() branches on boothIndex() at every call. Hud.cinematicHides and CameraRig.shotOverdue read it live, and a booth-holding arena player is never inScene and has boothIndex > 0, so they get countInStart − HudReturnSeconds.
  - tapDue() (booth, Playing, heard beat in [0, length)) ends every stage play, returns the camera and shows the HUD on any playable beat, whatever windowEnd holds.
  - Non-story arena plays planned while booth-less (math.huge) still end at onPlaying.
  - Story server holds use windowEnd = SceneUntil and end at SetState ≠ Scene (endStaleHolds(-1)). Waiting holds start only while still live.
  - Story shots are refused while a panel is open or the lineup is held.
  - CameraRig's StoryCameraInPlay counts only a Showtime shot held while tapDue(), once per shot. It stays 0 except in the #2 path.
- Photosensitivity:
  - StoryCast's loopPulse, towerPulse, towerFlicker (four governed steps at the 1/3 s gap, i.e. 3 Hz), towerDown (one governed 1.5 s colour fade), tvOn/tvOff and freeGlow all go through StageFx.flashSoon on your booth key.
  - deckGlow governs both its change and its return; LoopTint is governed per booth key (same-frame batching through flashAllowed). Visors: #4.
  - Reduced Motion: story shots cross-fade (fadeShot), lines show whole, there is no TapHint pulse, actor moves cut, there is no nod or hop, and the LOOP bar does not tween.
- Cross-system:
  - Every Values, Attributes, Copy, Balance.Story, Content table (ShotById, AnimByKey, TrackIndex, ModeIndex, CrowdMoodById) and Assets key used exists.
  - P0's three shots are frame "world". StoryScene and ColdOpen are cutscenes (they take the stage); ChapterCard is a flourish (it never takes the stage).
  - buildStoryFlow references only locals declared before line 2224 (fadeShot 1352 … BUILDERS 1496).
  - Note 1: isBossTrack()/trackRival() read false/0 in a Scene, and the only direct BossActive readers (Showtime bossGap, StageFx bossRowShowing) also need trackRival() > 0.
  - Notes 2/3: readers call lengthBeats() per use, and nil track attributes read 0 or math.huge.
  - Note 4: StageFx skips rigKey "", and castPixels falls back to the Rivals pixels.
  - Note 8: Notify's NAMED_LISTS has chapter and setlist, and ChapterCleared is in SHOWTIME_TOASTS.
  - DropClient boots StoryCast after ShowFx (optional) and StoryClient after Showtime, so the Cold Open request from onRender sees showtimeReady.
- Showtime register refactor (S6 #1): purely mechanical. No old name remains: 0 hits for _boxAmount … _sweepRest. Every read and write maps one-to-one onto _box, _leaving, _ticker and _icon, with the same initial values (arrived/cardHideAt/vsHideAt math.huge, phase TICKER_IDLE). setLetterbox, stepLetterbox, skipArmed, showCard, hideCard, showVs, hideVs, stepCards, iconFor, aimIcon, popOutIcon, restoreIcon, showTicker, stepTicker and stepSafety's letterbox clear behave as in cycle 2.
- ClientState.freePlay's late edit (StoryActive == 0): the narrowing is correct (it hides THE TOUR during a chapter's anthem at LoopHold 0). It feeds only canBeginChapter and StoryClient. Side effect: #8.
- UI:
  - Scale sizing at 844×390 with caps.
  - Every TitleGui button has MinSize 44×44 (WatchButton 90×44 offset); SkipButton is 44 minimum.
  - TextSize ≥ 14 everywhere (Dialogue 16-18, LoopBar 14, title 14-40), TextScaled false.
  - The top 58 px band is clear (Logo from 66 px, panels from 74 px, LoopBar 98 px). The StoryMenu and TourLog right edge is 0.78 and the Title Status 0.22-0.78.
  - The Dialogue spans y 0.70-0.905 and x 0.03-0.77, clear of the letterbox's bottom bar.
  - Active flags: TitleGui is disabled in Hidden (the arena after a choice). FreePlay shows only TourMenuButton (no Backdrop, no full-screen frame). Dialogue and LoopBar are Active false, so taps reach TapZone.
- Mobile: every title, menu, card, tab, WATCH, Back, THE TOUR and SKIP control uses .Activated (touch, mouse and gamepad). Dialogue taps go TapZone/Space/ButtonA → Prediction → Showtime.onTap → storyTap, booth or not (BeatInput publishes a Prediction for every tap). ButtonFeel wires ShowGui and TitleGui.
- Not confirmed (static read; Edit was unavailable all run):
  - Whether the Active Backdrop stops TapZone.InputBegan. If not, clicks on the menu over free play also count as beats, which is harmless. Playtest: open THE TOUR over free play, click FREE PLAY, read TapGui TapsSent.
  - HeadlineGui children above ZIndex 6 (BurstLayer and others) now draw under the host. Capture a headline drop during a boss row.
  - StoryClient's Connecting timeout (8 s) against a live save plus reserve plus teleport (gate #32).
  - A venue swap on the anthem's last beat could make VenueUnlock and ChapterCard share ShowCard.
  - Gamepad users get no initial SelectedObject on TitleGui (ui-designer).
  - Pip standing at PitFront during the chapter's tracks: whether he hides the beat ring. Capture during "warmup".

WAITING ON AIDEN:
- None (the studio_ui save is already filed)

FIX ORDER: #1 first (it pairs with S5's 4a #2 server change, but works independently: a send stays refused until that lands). Then #2 and #3 (StoryClient, different functions; #2's Showtime part is in onPlaying). Then the LOWs in any order: #5 (Showtime SetState handler and onResult) and #4 (CrowdFx) are luau-scripter's; #6 and #7 are ui-designer's in N6; #8 waits for the architect's flag. Re-run the scratch mirror-gate afterwards.

VERDICT: NEEDS FIXES

=== REVIEW REPORT ===
Cycle: 4 (HYPE DROP story build "The Forever Loop"), round 4b re-check (S6 fix round 4b)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c4/luau-reviewer-4b-client.md (addendum; not written by me because this session's harness forbids report files, so the Game Master files it)
Architecture: T-Interactive/games/drop/reports/c4/roblox-architect-story.md
Task: confirm that my 4b blocks #1-#5 and #8 landed, review StoryService.setSession (#8's server half), and judge S6's #9.
Scope: FOCUSED. I diffed the fix tree (scratchpad\s6\fix, the Game Master's FNV-equal copy of live) against the tree I reviewed: ClientState, StoryClient, Showtime, CrowdFx, Hud, Content, StoryService and DropClient, plus targeted reads of every StoryService session path (setSession, endSession, beginFreePlay, begin, onStoryBegin, finishScene, onTrackEnd, devScene, devBossTest, onJoin, clear, init). Out of scope: ModeService and DropClient (S5's 4a fix round, reviewed in the 4a re-check). I confirmed S6's DropClient boot order is untouched (only S5's Unsaved fallback lines changed).
Completeness: every changed hunk read to its end; no whole-file rereads, as asked.
Play session: none started by me; offline tree only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (S6's scratch mirror-gate on the rebased tree: 36 scripts, 0 findings; Selene 0/0, StyLua clean on the 7 files)

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)
- #6 [LOW] (open from 4b): TitleGui.TourMenuButton reaches 21 px into the bottom-right reserved zone. Fix: ui-designer in N6, as routed.
- #7 [LOW] (open from 4b): the Tour Log's BackButton overlaps RECORDS FREED at 844×390. Fix: ui-designer in N6, as routed.
- #9 [LOW] (S6's): #2 and #5 are proven by read-back and compile only. Judgement: accepted, non-blocking.
  - Both changes can only end or drop things, never extend them. The StoryClient guard only adds return conditions before `_coldRequested` is set, so a late AwaitingMode just delays the request.
  - onPlaying now ends a client story play when you hold a booth. No legitimate path has one on stage at Playing: replays run only at the idle menu, and the Cold Open is booth-less by the new guard.
  - The #5 gates fire only on SetState "Scene", which an arena server never has.
  - Each block matches my replacement verbatim and compiled in Studio (S6's loadstring check covers the 200-register limit).
  - Fix: roblox-playtester (N6) — drill #5 with walkthrough check L2 (BossTest: after frostset, R_Boss must not be followed by a BossLost card in the next Gap). Drill #2 with a real leave and rejoin of the same Studio server on a StoryIntroSeen 0 profile: expect BoothIndex 4, ShowtimeState Idle and StoryCameraInPlay 0.
- #10 [LOW] (S6's): the Unsaved title leaves STORY's slot empty. Fix: ui-designer, optional, with #6 and #7.

BLOCKS LANDED (fix tree against my 4b text):
- #1: landed verbatim. canChooseMode takes Unsaved for the arena only. StoryClient's Title shows for Ready or Unsaved, refreshTitle hides StoryButton unless Ready, and the header is updated. S6's Unsaved drill (FailNext → Rejoin → LIVE ARENA → BoothIndex 4) proves it end to end with S5's server half.
- #2: landed verbatim. stepColdOpen also needs awaitingMode() and BoothIndex 0, and Showtime.onPlaying ends a client story play when you hold a booth (inside the function; no new module-scope local).
- #3: landed verbatim. There is a separate _tourDirty (Story and Track sections), openTour no longer builds, and the onRender blocks are split. S6's play proof: Page_P1 was the same instance across 133 samples while Cheers rose.
- #4: landed verbatim. setLooped no longer toggles visors. stepLoops applies the tint and the visor in one governed block, and a capped visor spends no flash.
- #5: landed verbatim. The SetState handler clears _result and _bossRow on entering a Scene, onResult returns while inScene(), and S6's over-100-column comment is shortened.
- #8: landed. ClientState.freePlay() is now isStory, owner, Playing or Gap, and sbool(StoryFreePlay), and SHARED_EXACT maps StoryFreePlay to Section.Story. Hud.refreshLoop adds `and not ClientState.freePlay()`. The Content.Attributes row StoryFreePlay exists, with its header comment. The late `StoryActive == 0` edit is gone, so free play chosen mid-chapter now offers THE TOUR and hides the LOOP bar.

VERIFIED CORRECT (#8 server half, StoryService 84aa75a8):
- The only writer: `_session =` appears once in the file, inside setSession (line 157). RS StoryFreePlay is written only by setSession (line 158: `session ~= nil and freePlay`, through setIfChanged) and by init (line 1008, false, on every server kind, so an arena reads false).
- Begins:
  - beginFreePlay writes setSession(session, true) (:667).
  - a chapter begin writes setSession(session, false) (:717).
  - devScene's new session (:827) and devBossTest (:906) write false.
- Ends:
  - endSession writes setSession(nil, false) (:329). It covers the one-off end, clearChapter, a free play whose newly opened chapter idles the clock, and the foreign-serial track end.
  - clear on the owner's leave writes false (:996).
- Drops:
  - onStoryBegin's stale session at an idle clock writes false (:766).
  - the free-play interrupt writes false (:775). It is allowed only when the session is not pressure, not oneOff and has no pendingScene, so a BossTest or a pending devScene is refused, and begin(…, true) then writes the new session's flag.
- Edge cases (both harmless):
  - devScene reusing a live free-play session keeps the flag true through the one-off scene. The client's freePlay() still reads false there, because it needs Playing or Gap, and endSession clears it at the scene's end. Studio only.
  - A stale session left by a failed SetService hook keeps the flag while the clock idles at the menu (SetState "Scene"). freePlay() still reads false, and Story_Begin's stale drop clears it.
- No schema impact: StoryFreePlay is a ReplicatedStorage attribute and is never saved (SCHEMA_VERSION unchanged).
- Kid safety is unchanged by this round. No TextBox; indexes and intents only. The one Copy change in the diff, P2_Pip2 "The rest of the garage is looped. Keep hitting the beat!", is S5's; it is mild and has no peril.

WAITING ON AIDEN:
- None (the studio_ui save is already filed)

FIX ORDER: n/a for luau-scripter. #6, #7 and #10 go to ui-designer in N6; the #9 drills go to roblox-playtester in N6. Re-run mirror-gate on the live tree before the commit.

VERDICT: PASS

=== REVIEW REPORT ===
Cycle: 4 (HYPE DROP story build "The Forever Loop"), round 4b: animator cap (S6 "FIX ROUND playtest")
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c4/luau-reviewer-4b-client.md (addendum; the harness forbids report files, so the Game Master files it)
Architecture: T-Interactive/games/drop/reports/c4/roblox-architect-story.md
Task: confirm the Low animator-cap change: ClientState's StoryRigs seam, StoryCast publishing its count, CrowdFx's Low near cap and the one reassign on a count change.
Scope: FOCUSED. Diffed scratchpad\s6\fixpt against scratchpad\s6\fix. Only ClientState, StoryCast and CrowdFx differ (cmp over every .luau). Then targeted reads: CrowdFx capFor, pick, reassign entry, the onRender reassign gate, init connections, and the Qualities local. Out of scope: everything else, unchanged since round 4b.
Completeness: every changed hunk read in full (ClientState +16 lines, StoryCast +2, CrowdFx +7).
Play session: none started by me; offline tree only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (S6's scratch mirror-gate on the full tree: 36 scripts, 0 findings; Selene 0/0/0 and StyLua clean on the 3 files)

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: requestScene's doc comment now sits above setStoryRigs
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState:2155-2169   (offline fixpt: Client/ClientState.luau:2155)
Expected: each function keeps its own comment.   Actual: the two lines "-- A client-only story play (Showtime plays it): the Cold Open (serial 0, ack true: the intro is / -- marked seen at its end) or a Tour Log replay (ack false)." now precede setStoryRigs's comment, and requestScene has none.
Fix: luau-scripter — on the next ClientState touch, move those two lines down to sit directly above `function ClientState.requestScene`.

VERIFIED CORRECT:
- No per-frame work or allocation added:
  - The Low cap adjustment runs inside reassign() (the pick block at line 1294; reassign starts at line 1261). reassign runs only when _reassignPending is set (onRender line 1824), so per frame there is one boolean test, as before.
  - setStoryRigs fires only on a change (`count ~= _storyRigs`).
  - StoryCast calls it only at a rig's bind (spawnActor) and in destroyActor, which also covers leave and clear.
- No reassign storm:
  - A StoryRigs change only sets _reassignPending, on Low only. StoryCast.clear's up-to-3 decrements in one frame collapse into a single reassign on the next CrowdFx frame.
  - The count changes only on scene actor steps, a StoryActive change, a booth change or the menu idle. That is at most Story.ActorMax changes per step and never per beat. The arena keeps 0 actors, so it never fires: StoryCast.place returns at booth 0, and arena booth-holders get no actor steps.
- Deviation from "reassign on bar lines": accepted. It follows the existing CameraMode, OwnBooth and Quality pattern (each also requests an off-bar reassign), and scenes have no Beat past the track's length. The change only lowers the near cap, so the existing near fans keep their tier: pick()'s rank hysteresis (Crowd.LodHysteresisRanks) is untouched. A near fan stepping to its mid pose during a cinematic scene is the intended trade. A count change made inside Showtime's frame (place runs from stepPlays) lands on the next CrowdFx frame, so the overlap is at most one frame.
- Mid and High unaffected: capFor's Mid and High values are untouched, the subtraction is inside `if ClientState.quality() == Qualities.Low`, and the StoryRigs handler is gated the same way. Switching to Low mid-scene goes through the existing Quality handler (settleAll plus reassign), which then reads storyRigs().
- No require cycle: no new require anywhere. CrowdFx and StoryCast already required ClientState, and ClientState requires neither.
- No new module-scope local in CrowdFx: `Qualities` is the existing line 184 and nearCap is a function local. ClientState gains one module-scope local (`_storyRigs`); S6's Studio compile (loadstring) of ClientState covers the 200-register limit.
- Counting is sound: StoryCast's _rigs moves only for actors whose AnimSync binding exists (actor.rig = binding ~= nil). Increment and decrement are symmetric, so the published count cannot go negative or drift. `math.max(0, …)` guards anyway.
- Measured by S6 on Low (the playtester's metric): C1_1 holds 7 steady and 8 at the VOLT peak, so it now stays at the cap of 8 (was 9 and 10). P1 holds 7 (5 near fans + the DJ + PIP); the arena is unchanged at 7.
- Kid safety and photosensitivity: unaffected (no visual, text or remote change).

WAITING ON AIDEN:
- None (the studio_ui save is already filed)

FIX ORDER: n/a. #1 waits for the next ClientState touch. Re-run the playtester's Test 7 on Low for C1_1 to close playtest #1.

VERDICT: PASS
