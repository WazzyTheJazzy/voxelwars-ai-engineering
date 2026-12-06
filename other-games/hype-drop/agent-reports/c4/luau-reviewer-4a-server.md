=== REVIEW REPORT ===
Cycle: 4 (HYPE DROP story build "The Forever Loop"), review round 4a: the story SERVER foundation (run S5)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c4/luau-reviewer-4a-server.md
Architecture: T-Interactive/games/drop/reports/c4/roblox-architect-story.md (background: C:\Users\aiden\.claude\plans\indexed-wandering-wigderson.md, not needed beyond the spec)
Task: review S5's 13 files (Content, Balance, Assets, PlayerSchema, PlayerData, Analytics, StageService, RhythmService, SetService, Main, DropClient fallback, new ModeService and StoryService), first review of this change set
Scope: MEDIUM — 4 scripts read in full (ModeService 481, StoryService 998, SetService 1005, PlayerSchema 153 = 2,637 lines); the other 9 reviewed as complete diffs against the committed cycle-2 mirror plus every function each hunk touches or calls (PlayerData reconcile/acquire/update/saveNow/canWrite/load/markReady/init, RhythmService scoring/beat/track-end/lifecycle, StageService public API, Main checks/boot/join/leave/DevHooks, Content story rows 1443-1620, 1872-2116, 2232-2501 and asserts 2640-2876, Balance 185-240, DropClient 250-281); 14 integration points checked; out of scope: the S6 client modules (review 4b) and the unchanged ProgressionService, MonetizationService, RateLimiter (byte-equal to the mirror; only their calls into SetService were checked)
Completeness: GAP: the unchanged regions of the 9 modified scripts were not re-read (cycle 2 round 3 PASS, byte-equal outside the hunks). Content Cast pixel rows 1621-1871 were checked only through Content's load asserts and Main.checkStory (which S5's load test ran). All 13 offline files match Studio per the Game Master's FNV-1a proof.
Play session: none (get_studio_state: Edit only); Edit and offline reads only

FOREMAN FINDINGS: 2 received (2 blocking)
- R1 ServerScriptService/Services/StoryService.luau:994 (Story_Begin) — FIX → issue #3 (the gate is right for this tree: no client sender exists. The fix is S6's ClientState.beginChapter, already in S6's tree, and the GM's combined scratch gate shows it cleared. Not a false positive)
- R1 ServerScriptService/Services/StoryService.luau:995 (Story_SceneDone) — FIX → issue #3 (same: S6's ClientState.sceneDone)
- exploit-lint, content-lint, schema-guard, selene, stylua: 0 findings. schema-guard proof by reading: SCHEMA_VERSION 2 with MIGRATIONS[1], and the migration keeps every v1 field (VERIFIED CORRECT, Data)

ISSUES: 8 (CRITICAL 0, HIGH 3, MEDIUM 3, LOW 2)

#1 [HIGH]: A freed pit can still fail the "free" goal (a miss after LoopHold hit 0 undoes it)
Location: ServerScriptService.Services.StoryService:455-469 (goalMet) and :603-611 (onMiss)   (mirror: ServerScriptService/Services/StoryService.luau:460, :608)
Expected: spec Core Loop 3. The free goal succeeds when the pit reaches LoopHold 0, and the song then ends at the next phrase.   Actual: checkFree cuts the song when loopHold hits 0. During the up-to-16 beats before that phrase cut (plus the ScoreLagBeats closing beats), every unscored tap beat and every mistimed tap still calls onMiss, which raises loopHold to 0.006. goalMet then tests `session.loopHold <= LOOP_FREE` only when the track ends.
Impact: an 80% player misses roughly one tap in five, so about 1 in 5 Prologue runs that saw "FREE!" and the cut then get R_Free ("So close!") and replay "groove". The LOOP bar also flips from FREE! back to LOOP. Walkthrough step 7 runs under AutoGroove (no misses), so the playtest cannot see this.
Fix: luau-scripter — latch the free goal on `session.cut`, which checkFree sets only when the pit reaches 0, and stop the creep once it is latched.
Current code:
```lua
	elseif goal == Values.GoalFree then
		return session.loopHold <= LOOP_FREE
```
```lua
local function onMiss(player: Player)
	local session = activeGoal(player)
	if session == nil then
		return
	end
	local crept = math.min(session.loopHold + StoryCfg.LoopCreepPerMiss, StoryCfg.LoopCreepMax)
	session.loopHold = math.max(session.loopHold, crept)
	publishLoop(session)
end
```
Replacement code (complete functions, paste as-is):
```lua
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
```
```lua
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
```

#2 [HIGH]: An Unsaved profile can no longer take an arena booth, and a story owner whose profile is Unsaved is trapped
Location: ServerScriptService.Services.ModeService:332-370 (onModeChoose), :222-235 (goArena); StarterPlayer.StarterPlayerScripts.DropClient:262-276 (fallback)   (mirror: ServerScriptService/Services/ModeService.luau:344, :232; StarterPlayer/StarterPlayerScripts/DropClient.client.luau:268)
Expected: a live load that resolves Unsaved (DataStore outage, every attempt errored; a newer-build profile) still plays, as before S5: the booth came at join, with the NotSaved toast. Taking the arena writes nothing to the profile.   Actual: onModeChoose returns at `not PlayerData.canWrite(player)` for every mode, and canWrite is false for Unsaved. The DropClient fallback returns on Unsaved and leaves it to the 120 s timeout. goArena also requires saveNow, which always fails for an unwritable session.
Impact: (a) Arena: during a DataStore outage every joining player sits booth-less for Story.ChooseTimeoutSeconds (120 s), and S6's LIVE ARENA button silently does nothing. (b) Story server: StoryService.begin needs canWrite, so the owner idles at a menu where Story_Begin is refused. Mode_Choose(1) back to the arena is refused too, and goArena would fail on saveNow even if it got through. The player has no exit but quitting the game. (The spec lists canWrite for all of Mode_Choose; this is a resilience gap in the spec. The Game Master records the deviation: the arena path needs a resolved profile, the story path keeps canWrite.)
Fix: luau-scripter — accept the arena choice from any resolved profile (DataState Ready or Unsaved) on both server kinds, skip saveNow for an Unsaved session in goArena, keep canWrite for the story choice, and make the DropClient fallback fire on Unsaved too. Also update ModeService's header lines 22-25 to say so.
Current code (ModeService:332-370):
```lua
local function onModeChoose(player: Player, modeIndex: unknown, chapterIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_MODE_CHOOSE) then
		return
	end
	if not isWhole(modeIndex) or not isWhole(chapterIndex) then
		return
	end
	local modeRow = Content.Modes[modeIndex :: number]
	local chapter = chapterIndex :: number
	if modeRow == nil or chapter < NO_CHAPTER or chapter > #Content.Chapters then
		return
	end
	if not PlayerData.canWrite(player) or _teleporting[player] then
		return
	end
	if _mode == Values.ModeStory then
		if modeRow.id == Values.ModeArena then
			task.spawn(ModeService.goArena, player)
		end
		return
	end
	if modeRow.id == Values.ModeArena then
		if player:GetAttribute(Attr.AwaitingMode) == true then
			ModeService.claimArena(player)
		end
		return
	end
```
(the rest of the function, from `if chapter ~= NO_CHAPTER then`, is unchanged in the replacement)
Current code (ModeService:222-235):
```lua
function ModeService.goArena(player: Player)
	if RunService:IsStudio() then
		notify(player, MESSAGE_TELEPORT_FAILED)
		return
	end
	if _teleporting[player] or player.Parent ~= Players then
		return
	end
	_teleporting[player] = true
	if not PlayerData.saveNow(player) or not teleportWithRetries(player, nil) then
		teleportFailed(player)
	end
end
```
Replacement code (ModeService: insert isResolved right after isWhole at line 110, then replace goArena and onModeChoose whole):
```lua
-- Ready or Unsaved: the profile has resolved (an Unsaved one plays on and is never written).
local function isResolved(player: Player): boolean
	local dataState = player:GetAttribute(Attr.DataState)
	return dataState == Values.DataReady or dataState == Values.DataUnsaved
end
```
```lua
-- From a story server back to a public arena server (Studio: TeleportFailed). Yields. A writable
-- profile saves first (a failed save never teleports); an Unsaved one has nothing to save; one still
-- loading stays.
function ModeService.goArena(player: Player)
	if RunService:IsStudio() then
		notify(player, MESSAGE_TELEPORT_FAILED)
		return
	end
	if _teleporting[player] or player.Parent ~= Players then
		return
	end
	_teleporting[player] = true
	local saved = if PlayerData.canWrite(player)
		then PlayerData.saveNow(player)
		else player:GetAttribute(Attr.DataState) == Values.DataUnsaved
	if not saved or not teleportWithRetries(player, nil) then
		teleportFailed(player)
	end
end
```
```lua
local function onModeChoose(player: Player, modeIndex: unknown, chapterIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_MODE_CHOOSE) then
		return
	end
	if not isWhole(modeIndex) or not isWhole(chapterIndex) then
		return
	end
	local modeRow = Content.Modes[modeIndex :: number]
	local chapter = chapterIndex :: number
	if modeRow == nil or chapter < NO_CHAPTER or chapter > #Content.Chapters then
		return
	end
	if _teleporting[player] then
		return
	end
	if modeRow.id == Values.ModeArena then
		-- The arena writes nothing: any resolved profile (Ready or Unsaved) may take a booth here, or
		-- leave a story server for a public one.
		if not isResolved(player) then
			return
		end
		if _mode == Values.ModeStory then
			task.spawn(ModeService.goArena, player)
		elseif player:GetAttribute(Attr.AwaitingMode) == true then
			ModeService.claimArena(player)
		end
		return
	end
	if _mode == Values.ModeStory or not PlayerData.canWrite(player) then
		return -- a story server takes only the arena; the story needs a writable profile
	end
	if chapter ~= NO_CHAPTER then
		local profile = PlayerData.get(player)
		if profile == nil or not story().isOpen(profile, chapter) then
			return
		end
	end
	if RunService:IsStudio() and #Players:GetPlayers() ~= SOLO_PLAYERS then
		notify(player, MESSAGE_TELEPORT_FAILED)
		return
	end
	task.spawn(ModeService.goStory, player, chapter)
end
```
Current code (DropClient:262-276):
```lua
local function chooseArenaFallback()
	local attributes = Content.Attributes
	if ReplicatedStorage:GetAttribute(attributes.ServerMode) ~= Content.Values.ModeArena then
		return
	end
	while player:GetAttribute(attributes.DataState) ~= Content.Values.DataReady do
		if player:GetAttribute(attributes.DataState) == Content.Values.DataUnsaved then
			return -- the server's choice timeout gives this player a booth
		end
		player:GetAttributeChangedSignal(attributes.DataState):Wait()
	end
	if player:GetAttribute(attributes.AwaitingMode) == true then
		Remotes.Mode_Choose:FireServer(Content.ModeIndex[Content.Values.ModeArena], NO_CHAPTER)
	end
end
```
Replacement code (DropClient; also change the comment at 251-252 to "once the profile has resolved (Ready or Unsaved)"):
```lua
local function chooseArenaFallback()
	local attributes = Content.Attributes
	if ReplicatedStorage:GetAttribute(attributes.ServerMode) ~= Content.Values.ModeArena then
		return
	end
	-- Ready or Unsaved: the server takes the arena choice from any resolved profile.
	local function resolved(): boolean
		local dataState = player:GetAttribute(attributes.DataState)
		return dataState == Content.Values.DataReady or dataState == Content.Values.DataUnsaved
	end
	while not resolved() do
		player:GetAttributeChangedSignal(attributes.DataState):Wait()
	end
	if player:GetAttribute(attributes.AwaitingMode) == true then
		Remotes.Mode_Choose:FireServer(Content.ModeIndex[Content.Values.ModeArena], NO_CHAPTER)
	end
end
```

#3 [HIGH]: Story_Begin and Story_SceneDone have no client sender (Foreman R1 ×2)
Location: ServerScriptService.Services.StoryService:994-995   (mirror: ServerScriptService/Services/StoryService.luau:994, :995)
Expected: every server handler has a client sender (R1).   Actual: the handlers bind; no client file in S5's tree fires either remote. The architecture plans this ("Grep check": the senders land in S6), and the Game Master accepted it until S6.
Impact: none for players, but the gate stays FAIL on this tree and the story cannot start or ack a scene from the client. S5 alone cannot PASS; this clears only when S6 merges.
Fix: luau-scripter (S6, already in flight) — land ClientState.beginChapter and ClientState.sceneDone, and call each remote by its own name (no local alias) so remote-audit sees the literal `FireServer`. Server code stays as is.
Current code:
```lua
	Remotes.Story_Begin.OnServerEvent:Connect(onStoryBegin)
	Remotes.Story_SceneDone.OnServerEvent:Connect(onStorySceneDone)
```
Replacement code (the S6 client shape the gate needs; S6 owns the exact ClientState code and its send cooldowns):
```lua
-- ClientState (S6): payloads are an index (and the live hold serial and a skipped flag) only.
function ClientState.beginChapter(chapterIndex: number)
	Remotes.Story_Begin:FireServer(chapterIndex)
end

function ClientState.sceneDone(sceneIndex: number, holdSerial: number, skipped: boolean)
	Remotes.Story_SceneDone:FireServer(sceneIndex, holdSerial, skipped)
end
```

#4 [MEDIUM]: A story hook error leaves a stale session that blocks Story_Begin until the owner leaves
Location: ServerScriptService.Services.StoryService:723-745 (onStoryBegin)   (mirror: ServerScriptService/Services/StoryService.luau:737)
Expected: spec SetService "the hook throws → warn + idle", and the abort rule "SetState stays Scene with SceneIndex 0 while StoryActive > 0" must not happen.   Actual: when onTrackEnd or onSceneTimeout throws, SetService falls back to goIdle, but StoryService's `_session` stays set. onStoryBegin then refuses every chapter (`_session ~= nil`), and the owner is stuck at a dead menu with StoryActive > 0. A live session always holds a scene or plays a track outside synchronous code (traced: endSession, oneOff, clearChapter and the scene→scene path all leave the clock busy or the session nil), so a session at an idle clock is always stale.
Impact: one unexpected error, from a future content row or a nil, ends the owner's story until they leave the server.
Fix: luau-scripter — in onStoryBegin, drop a session found at an idle clock instead of refusing.
Current code:
```lua
	if not PlayerData.canWrite(player) or not SetService.isIdle() or _session ~= nil then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or (chapter ~= FREE_PLAY and not StoryService.isOpen(profile, chapter)) then
		return
	end
	StoryService.begin(player, chapter, true)
end
```
Replacement code (complete function):
```lua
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
	if not PlayerData.canWrite(player) or not SetService.isIdle() then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or (chapter ~= FREE_PLAY and not StoryService.isOpen(profile, chapter)) then
		return
	end
	if _session ~= nil then
		-- A live session always holds a scene or plays a track, so a session at an idle clock is one a
		-- failed story hook left behind when SetService fell back to the menu: drop it.
		warn("StoryService: dropped a stale session at the menu")
		_session = nil
	end
	StoryService.begin(player, chapter, true)
end
```

#5 [MEDIUM]: After a failed teleport, an idle arena player is never given a booth
Location: ServerScriptService.Services.ModeService:142-145 (teleportFailed), :307-328 (joinArena)   (mirror: ServerScriptService/Services/ModeService.luau:143, :317)
Expected: spec Balance "ChooseTimeoutSeconds: an idle title still gets an arena booth"; the GM's "no player is ever stuck booth-less".   Actual: the only choice timeout is armed once in joinArena, and it skips while `_teleporting[player]` is set. If the 120 s pass during goStory (saveNow wait + 3 tries 2 s apart + the async TeleportInitFailed) and the teleport then fails, teleportFailed clears the flag and sends TeleportFailed, but no timeout is armed again.
Impact: a player who pressed STORY, got "The stage door stuck", and walked away stays booth-less on the title for the rest of the session.
Fix: luau-scripter — move the timeout into armChoiceTimeout, call it from joinArena, and arm it again in teleportFailed while an arena player is still awaiting a choice.
Current code:
```lua
local function teleportFailed(player: Player)
	_teleporting[player] = nil
	notify(player, MESSAGE_TELEPORT_FAILED)
end
```
```lua
local function joinArena(player: Player)
	if _chosen[player.UserId] == Values.ModeArena then
		ModeService.claimArena(player)
		return
	end
	StageService.markBoothless(player, false)
	player:SetAttribute(Attr.AwaitingMode, true)
	_tokens += 1
	local token = _tokens
	_awaitToken[player] = token
	task.delay(StoryCfg.ChooseTimeoutSeconds, function()
		if
			player.Parent == Players
			and _awaitToken[player] == token
			and player:GetAttribute(Attr.AwaitingMode) == true
			and not _teleporting[player]
			and _mode == Values.ModeArena
		then
			ModeService.claimArena(player)
		end
	end)
end
```
Replacement code (put armChoiceTimeout directly above teleportFailed at line 142; ModeService.claimArena is read when the delay fires):
```lua
-- The title's default: Story.ChooseTimeoutSeconds from now, a player still awaiting a choice (and not
-- teleporting) on an arena server gets a booth. A newer arm, a claim or a leave cancels it.
local function armChoiceTimeout(player: Player)
	_tokens += 1
	local token = _tokens
	_awaitToken[player] = token
	task.delay(StoryCfg.ChooseTimeoutSeconds, function()
		if
			player.Parent == Players
			and _awaitToken[player] == token
			and player:GetAttribute(Attr.AwaitingMode) == true
			and not _teleporting[player]
			and _mode == Values.ModeArena
		then
			ModeService.claimArena(player)
		end
	end)
end

-- A teleport that failed: the player may choose again, and an arena player still on the title gets
-- the choice timeout again (an idle title never ends without a booth).
local function teleportFailed(player: Player)
	_teleporting[player] = nil
	notify(player, MESSAGE_TELEPORT_FAILED)
	if
		_mode == Values.ModeArena
		and player.Parent == Players
		and player:GetAttribute(Attr.AwaitingMode) == true
	then
		armChoiceTimeout(player)
	end
end
```
```lua
local function joinArena(player: Player)
	if _chosen[player.UserId] == Values.ModeArena then
		ModeService.claimArena(player)
		return
	end
	StageService.markBoothless(player, false)
	player:SetAttribute(Attr.AwaitingMode, true)
	armChoiceTimeout(player)
end
```

#6 [MEDIUM]: Free play never returns to the menu (only booking a venue that opens a chapter ends it)
Location: ServerScriptService.Services.StoryService:505-511 (onTrackEnd free play) and :737 (onStoryBegin refuses while a session exists)   (mirror: ServerScriptService/Services/StoryService.luau:509, :737)
Expected: Walkthrough step 9: "Open the Tour Log from the menu after the track". REPLAY of a cleared chapter is reachable from the menu.   Actual: per Scripts Detail, onTrackEnd plays the next setlist track forever unless newlyOpened. Story_Begin needs an idle clock and no session. For a player at venue 3+ (chapters 3-5 not ready), nothing ever opens. The only exits are LIVE ARENA (live teleport; Studio answers TeleportFailed) or leaving. The spec's Scripts Detail and its walkthrough disagree.
Impact: after FREE PLAY the player cannot replay a chapter or reach the menu again in that server. In Studio, step 9's "menu after the track" never happens.
Fix: architect — choose the exit (the menu interrupts free play, or free play idles after each loop). luau-scripter — if "the menu interrupts free play" (my recommendation: one server branch, and S6's StoryClient shows the menu over free play), use this onStoryBegin. It supersedes #4's block and keeps #4's stale-session drop.
Current code: as quoted in #4.
Replacement code (complete function; use instead of #4's when the architect approves):
```lua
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
			_session = nil
		end
	elseif
		session ~= nil
		and session.player == player
		and not session.pressure
		and not session.oneOff
		and session.pendingScene == NO_SCENE
	then
		_session = nil -- free play: the menu's choice ends it (begin's first step stops its track)
	else
		return
	end
	StoryService.begin(player, chapter, true)
end
```

#7 [LOW]: Ring goal: a win can land after the broadcast completed, and the win's cut can fall off the bar line
Location: ServerScriptService.Services.StoryService:537-566 (onBeat)   (mirror: ServerScriptService/Services/StoryService.luau:554)
Expected: spec onBeat: "the win comes at clearHits before the ring completes"; the GM: cuts land on bar or phrase lines.   Actual: after the ring completes (cut = true, cutAt(k + 1)), the clearHits test still runs on the remaining beats and closing beats, so late hits set won = true. `cutAt(RhythmMath.nextBar(k + 1))` is clamped to cutFloor() = k + 2, so when k + 1 is a bar line the cut lands one beat past it.
Impact: none tonight (chapter 5 is ready = false; only DevHooks could reach a ring goal); wrong when the finale ships.
Fix: luau-scripter — stop at the first decision and take the bar from cutFloor().
Current code:
```lua
	if session.won then
		return
	end
	if RhythmService.bossHitsOf(session.player) >= Content.Tracks[session.rowIndex].clearHits then
		session.won = true
		session.cut = true
		SetService.cutAt(RhythmMath.nextBar(k + NEXT_BEAT))
	elseif
		not session.cut
		and session.broadcastEnd ~= NO_TIME
		and workspace:GetServerTimeNow() >= session.broadcastEnd
	then
		session.cut = true
		SetService.cutAt(k + NEXT_BEAT)
	end
end
```
Replacement code (complete function):
```lua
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
		SetService.cutAt(RhythmMath.nextBar(SetService.cutFloor())) -- the next bar the clock can still reach
	elseif session.broadcastEnd ~= NO_TIME and workspace:GetServerTimeNow() >= session.broadcastEnd then
		session.cut = true
		SetService.cutAt(k + NEXT_BEAT)
	end
end
```

#8 [LOW]: Stale Scene_* / Record_* attributes after a DevHooks Rejoin (S5's own issue #1)
Location: ServerScriptService.Services.StoryService:221-251 (publish)   (mirror: ServerScriptService/Services/StoryService.luau:232-242)
Expected: the attributes mirror the profile.   Actual: publish only writes the rows that are present. A Rejoin keeps the Player instance, so rows from before a less-progressed seed stay set. A real rejoin makes a new Player, so this is Studio-only.
Impact: Studio drills (an S6 Tour Log read after a seeded Rejoin shows old records); none live.
Fix: luau-scripter — write every known row, true/os.time or nil.
Current code:
```lua
		for _, row in Content.Scenes do
			if story.scenesSeen[row.id] then
				setIfChanged(player, Attr.ScenePrefix .. row.id, true)
			end
		end
		for _, row in Content.Setlists do
			local freedAt = story.records[row.anthemKey]
			if freedAt then
				setIfChanged(player, Attr.RecordPrefix .. row.anthemKey, freedAt)
			end
		end
```
Replacement code (block):
```lua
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
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464 (unchanged). The story sells nothing; no chapter, scene or record grants currency.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464. The only client PurchaseFinished mention is a comment in Client.Panels:757 (file unchanged, byte-equal).
- PolicyService: not applicable, no paid random items or trading.
- Free text between players: none. There is no TextBox in any script. The 3 new remotes carry numbers and one boolean. Every dialogue line is a Content.Copy key with no placeholder (asserted). The player is never named.
- Client-supplied amount/reward/position/outcome: none. Mode_Choose takes (mode index, chapter index), Story_Begin (chapter index), Story_SceneDone (scene index, live hold serial, skipped flag; skipped is not used server-side). Goals, LoopHold, cuts, records and clears come only from RhythmService judgements and the server clock.
- Copy (Prologue + Ch.1 + retries, 47 lines, read against the spec, all identical except the new one): menace stays mild (orders and claims of control: "Obey the beat", "Find that DJ", "keep you quiet", "freeze you out"). There are no insults, no harm, no fear words. Looped people are calm ("Can't... stop... nodding..."; KNOX deadpan) and freed people are happy at once. **P2_Pip2 "The whole garage is still looped. Keep hitting the beat!" is fine**: an encouragement that sets up the free goal, using the rhythm verb ("hit the beat") the game already uses in R_Free2. A wording nit, not safety: PIP was just freed, so "The rest of the garage..." reads a little truer. C1_1_Volt1 "The little garage DJ. How very loud of you." is patronising, not an insult; it is acceptable for a villain and stays in gate #30's line read.

VERIFIED CORRECT:
- Security: onModeChoose: RateLimiter (2 s), isWhole on both args (NaN, ±inf and fractions refused), mode row exists, chapter 0..#Chapters, canWrite, not teleporting, then state (arena: mode 1 needs AwaitingMode; mode 2 needs chapter 0 or isOpen, and in Studio one player; story server: mode 1 only). onStoryBegin: rate 1 s, whole 0..#Chapters, story server, owner, canWrite, idle clock, no session, 0 or isOpen. onStorySceneDone: rate 0.5 s, whole scene 1..#Scenes, whole serial ≥ 0, boolean skipped, canWrite. The intro branch (P0, serial 0) only sets introSeen = 1 plus scenesSeen.P0 and touches no clock. The hold branch needs the owner's session, a story server, SetService.scene() == (index, serial), and finishScene re-checks serial == holdSerial. Every handler fails silently. DevHooks: the BindableFunction exists only under RunService:IsStudio (Main:1409), and ModeService.dev, StoryService.dev, SetService.dev/enterStory and convertToStory each error outside Studio. DevServerMode is read only in Studio.
- Data: the v1 → v2 migration, checked by hand against v1 DEFAULTS. A deep copy goes through MIGRATIONS[1], which adds story only when missing and sets version 2. Then reconcile runs: every v1 field passes the same rules and is kept, unknown keys are kept, the lock is stripped, and there are no warnings. A non-table return fails the load without writing (PlayerData:765-773). A newer value is shown and never written. The store name stays HypeDropPlayer_v1 (Main.checkStoreName). Story reconcile: numbers are clamped ≥ 0 and floored by reconcileTable, then reconcileStory clamps introSeen ≤ 1, cleared and active ≤ #Chapters, and checkpoint ≤ #flow (0 when active is 0), with warnings, so update refuses an out-of-range draft. scenesSeen is a SET_FIELD and records a WHOLE_MAP_FIELD; both names are unique in the profile. mergeSeed's top-level guard keeps them nested. checkSchemaAgainstContent requires the 6 story defaults. StoryService writes only draft.story.* (begin, saveCheckpoint, markSeen, markIntroSeen, clearChapter, devChapter), and every draft stays in range. Nothing in S5 writes cheers, fans, gear or venue. convertToStory's RhythmService.clear drops at most the sub-1 Cheers fraction (Studio only). Clear: one update (cleared = max, record if absent, active/checkpoint 0), then task.spawn(saveNow), so no yield in the hook. Checkpoints autosave. No reward for watching.
- Memory and lifecycle: ModeService clears _teleporting, _hints and _awaitToken on leave. _chosen and _hintRead are kept by UserId on purpose (reconnect, the hint read once), a few bytes per unique user. The choice timeout is token-guarded against leave, rejoin and claim. StoryService.clear ends the owner's session and idles the clock. Leave order is RhythmService → … → StoryService → ModeService → StageService → release. The SetService story clock was traced through hold → ack/timeout → release (queued track or idle) → track end → hook (hold / play / nothing → idle) → hook error (idle); the scene heartbeat releases any hold still live after its one timeout. No path leaves a live hold past SceneUntil or a Gap/Playing state without a track. current() is nil in scenes, so taps score nothing. cutAt clamps to [lastBeat + 2, length], and the beat loop re-reads closingBeat. stopTrack settles the track (flushSwaps, headline, RhythmService.onTrackEnd) before every hold, play or idle. No hook yields.
- Cross-system: setStoryHooks and setJudgeHook signatures match their calls. trackEndFor writes lastBoss {serial, won} before its canWrite gate, and storyTrackEnded runs after endTrack, so beatRival(serial) reads the settled result. The judge hooks run after every scoring write and are pcall'd with warnOnce: scoring is unchanged. Free cut: ceil(cutFloor/16)×16 is always a phrase line. Drop cut: nextBar(DropEndBeat), whose attribute is the live drop's (publishDropBeats on arm, carry and track start). Arena shuffle: opener ≤ 110 BPM (warmup), recent list min(3, setRows − 1), boss cursor random, arena ~= false rows only (rows 1-4 set, 5 boss; story rows 6-9 never play). _upcoming is picked at every start, so NextTrackIndex is the next start, and NextBossIn traced 3, 2, 1, 4, 3 (matches S5's proof). The arena Gap rules are byte-identical (boss gap, AfterBoss arena-only, Showtime gap); the story skips AfterBoss as specified. DailyRequestTrack is unchanged (set rows unchanged). StageService.assignBoothAt and markBoothless share claimBooth, and StageService stays BoothIndex's only writer. ProgressionService's SetService calls behave in scenes (nextDownbeat -1, lastClosingBeat -1 swaps at once, isPlaying false gates Crowd Push). Main: detect before PlayerData.init, SetService.init(mode), StoryService.init then ModeService.init last, join → ModeService.onJoin, joinData → StoryService.onJoin, leaderstats Tour, checkStory (portraits, scene ≤ 85 s, sfx keys) in CHECKS. Content asserts cover steps, chapters (setlist, flow refs, boss rows for win/ring), setlists, cast and modes. RemoteNames has 10, matching Main.checkRemotes. Live detection: PrivateServerId ~= "" and PrivateServerOwnerId == 0 is exactly a reserved server (a VIP server has an owner id). One owner per story server: the first joiner, never reassigned. goStory: saveNow must succeed, then TeleportOptions.ShouldReserveServer with {chapter}, 3 pcall'd tries 2 s apart, TeleportFailed on the last failure or on TeleportInitFailed. The chapter hint is whole and in range, and StoryService re-checks isOpen.
- Conventions: --!strict on all 13. task.* only (no wait/spawn/delay/loadstring). Remotes are named Domain_Action. Every tunable is in Balance.Story / Balance.Set / RemoteCooldowns; the 7 new Sfx keys are 0 (silent). Constants are UPPER_SNAKE and privates _leading. Typed public APIs (StoryHooks, JudgeHook, StoryApi). ModeService's lazy require breaks the StoryService ↔ ModeService cycle.
- Not confirmed:
  - live teleport, the reserved-server detection and the save handover: gate #32.
  - whether TeleportInitFailed always fires: a TeleportAsync that returns OK but never moves the player would keep _teleporting set and refuse every Mode_Choose. Watch for it in gate #32; a watchdog would need a new Balance key.
  - the free-goal bug (#1) is invisible under AutoGroove. roblox-playtester should run walkthrough step 7 with AutoGroove off for the last bar before the cut, or with mixed taps.

FOR THE CLIENT REVIEW (4b):
- SetService rewrites TrackIndex, TrackKind, TrackRival, BossActive, TrackStartTime and TrackLengthBeats only at a track start, so they keep the last track's values through story holds and the menu (BossActive stays true through R_Boss). Every client reader must gate on SetState ~= "Scene": the TugBar, the RivalView/VOLT panel, MusicSync, the count-in and the Hud.
- On a story server those track attributes are nil until the first track (init idles without publishing them); NextTrackIndex is the queued row or 0, and NextBossIn is 0.
- TrackLengthBeats can shrink mid-track (story cuts; up to 16 beats early on a free goal). MusicSync and Hud end-of-track logic must re-read it.
- Content.Tracks gained 4 kind = "boss" rows with arena = false and rivals 2/3 (rigKey ""). Any client loop over boss rows or rivals (preloads, the VOLT entrance, rival panels) must skip arena == false rows or tolerate a rig-less rival.
- The DropClient fallback must also fire on DataState Unsaved (issue #2 block). S6 keeps it as the StoryClient-failure path.
- Free play has no exit to the menu (#6); StoryClient needs the architect's chosen path.
- A non-owner on a story server (unreachable live; Studio with 2 players) gets BoothIndex 0, StageFull and TeleportFailed, and no title state covers them.
- Story_SceneDone has a 0.5 s rate limit: two acks inside it (a Cold Open ack right before a hold ack) drop the second, and the hold runs to SceneUntil. Replays must never send sceneDone; serial 0 is only the Cold Open.
- Ui_Notify ChapterCleared a = Chapters index, RecordFreed a = Setlists index, TeleportFailed no args: Notify's NAMED_LISTS needs chapter and setlist (the old Notify drops them).
- Design notes for the architect (no code issue): with 4 arena set rows the no-repeat rule turns the shuffle into a fixed rotation after the first 4 (spec-conformant). A player sent back from story lands on the title again (goArena carries no TeleportData). REPLAY of a cleared chapter overwrites an in-progress chapter's active/checkpoint (spec-conformant).

WAITING ON AIDEN:
- None (no new gate; P2_Pip2 passes this review for kid safety and stays in open gate #30's line read)

FIX ORDER: #1, then #2 (ModeService and DropClient in the same build), then #5 (ModeService; independent of #2), then #4, then #6 only after the architect decides (its onStoryBegin supersedes #4's), then #7 and #8. #3 clears when S6's ClientState senders merge, then re-run mirror-gate on the combined tree.

VERDICT: NEEDS FIXES

=== REVIEW REPORT ===
Cycle: 4 (HYPE DROP story build "The Forever Loop"), review round 4a re-check (S5 fix round on top of S6's committed client)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c4/luau-reviewer-4a-server.md (appended)
Architecture: T-Interactive/games/drop/reports/c4/roblox-architect-story.md
Task: confirm review 4a's blocks landed; judge S5 fix-round issue #1 (the client's arena gate)
Scope: FOCUSED — full diffs s5 → s5fix of the 4 changed files: Content (1 line), ModeService (+35), StoryService (+27), and DropClient's fallback block read on S6's version; S6's ClientState.canChooseMode read (2166-2204) for issue #1. No whole-file rereads.
Completeness: every changed hunk read. The offline copy equals live per the GM's FNVs (Content 538952a0, ModeService 79432588, StoryService a559b540, DropClient e4c67f19).
Play session: none started by me; Edit and offline reads only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (scratch gate on the combined tree, per the GM). The two R1s from round 4a are cleared by S6's ClientState senders (issue #3 closed).

BLOCKS LANDED (diffed against the 4a replacement code):
- #1 free-goal latch: goalMet free = `session.cut or session.loopHold <= LOOP_FREE`, and onMiss returns early on a free goal once cut. Verbatim. S5's L1 proof (3 misses after the freed pit, still P3 rather than R_Free) matches.
- #2 Unsaved: isResolved after isWhole; onModeChoose has the arena branch on isResolved (goArena on a story server, claimArena while AwaitingMode) and the story branch on canWrite and arena servers only; goArena skips saveNow for an unwritable profile and counts Unsaved as saved; the DropClient fallback waits for Ready or Unsaved. Verbatim; header lines 22-30 updated with the recorded deviation.
- #5 re-arm: armChoiceTimeout (token-guarded) is called from joinArena and from teleportFailed while an arena player is still awaiting. Verbatim. The reorder is sound: armChoiceTimeout, teleportFailed and onTeleportInitFailed now sit after claimArena (203) and before their first callers goArena (264) and goStory (315); TeleportInitFailed is still connected in init (513).
- #6 (GM decision: the menu interrupts free play): onStoryBegin is #6's block verbatim and includes #4's stale-session drop (#4 closed by it). Story_Begin during the owner's free play (no pressure, oneOff or pendingScene) ends it and begins. Inside a chapter it is still refused (S5's refusal proof).
- #7 ring: returns once won or cut; the win cut is `nextBar(cutFloor())`. Verbatim.
- #8 publish: every known Scene_ and Record_ row is written, true / os.time or nil. Verbatim.
- P2_Pip2: "The rest of the garage is looped. Keep hitting the beat!" is 56 characters with no placeholder; kid-safe and accepted.

S5 FIX-ROUND ISSUE #1 (client arena gate): the server side is right. ModeService.onModeChoose takes Mode_Choose(1, 0) from any resolved profile on both server kinds and keeps canWrite for the story choice, and S5's raw-remote proofs (a), (b), (c) show exactly that. The gap is client-only: ClientState.canChooseMode:2171 refuses everything but DataReady, and StoryClient shows no title to an Unsaved player.
I would carry it in review 4b at HIGH, not MEDIUM. Its story-server half is 4a #2(b)'s trap: an Unsaved owner on a story server has no exit but quitting. The arena half is bounded at 120 s by the server timeout (proven).
Fix (luau-scripter, S6 files):
- canChooseMode accepts States.DataUnsaved when mode.id == States.ModeArena;
- StoryClient shows an Unsaved player a LIVE ARENA-only title (arena server) and the menu's arena button (story server), or fires the arena choice at once the way DropClient's fallback does;
- canBeginChapter and the story choice stay on Ready.

ISSUES: 0 in this scope (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0). Round 4a's #1-#8 are closed; the client gate above belongs to review 4b.

VERIFIED CORRECT:
- Security: the handler order is unchanged (RateLimiter → whole numbers → range → teleporting → resolved/canWrite → state). The relaxed arena path writes nothing and lets an Unsaved profile do nothing it could not do before S5 (take a booth, or leave). The story path still needs a writable profile.
- Data: goArena still refuses to teleport a writable profile whose saveNow fails. No DataStore code changed. SCHEMA_VERSION 2 is unchanged.
- Lifecycle: the re-armed timeout is token-guarded (a newer arm, a claim or a leave cancels it). The free-play interrupt ends the old session before begin, and begin's first SetService.play or hold stops free play's track through stopTrack (no stray onTrackEnd).
- Not confirmed: the teleportFailed re-arm, and goArena's Unsaved branch past Studio's early return (Studio never teleports): gate #32. The #7 ring path: chapter 5 is not ready (S5's LOW #2 hands it to the playtester through DevHooks).

WAITING ON AIDEN:
- None

FIX ORDER: n/a (the client gate goes to the S6 / review 4b round)

VERDICT: PASS
