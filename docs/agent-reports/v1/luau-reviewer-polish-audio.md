=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 4 (audio)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (Edit, build 0.746, per your message and the scripter's report)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-audio.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md, "Slice 4: audio"; ui/audio-kit-polish.json
Task: review slice 4 against base f2b545d, uncommitted tree, mirror stamped 2026-11-05T16:03:43Z, plus your three hand changes
Scope: MEDIUM — AudioEvents, AudioMix, AudioMusic, AudioCharacters, AudioCombat, AudioBlocks, AudioWorld, AudioToggles and Audio read in full; every changed line of Net, Main, ClientMain, Sfx, UIKit, MetaUI, Interact, AnimationPlayer, TrainingPanel, VoxelService, BowService and the four modes; Config's Polish block outside the Rows; out of scope: AudioProbe, AudioHarness and SoundBoard beyond their gating and first lines, each sound's quality (nobody has heard one)
Completeness: every script named as read in full was read to its last line. For G, I read only the paths named below.
Play session: none. **A review reads code and runs none of it.** Nothing here was played or heard. I made one state read and two read-only chunks on the saved tree, which assign nothing. All the scripter's passes are its claims.

BOTTOM LINE FOR A PUBLISH: with Polish off nothing below can run. Part A found no difference, so none of these issues should hold Aiden's Publish. The verdict is about the Polish path, which stays Studio-only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- reports/last-gate.json: 111 files, blocking 0, findings empty, on the mirror stamped 16:03:43Z. remote-audit is blind here (buglist #21), so the handlers are audited by hand under part B. The slice adds no client-to-server handler.

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 4, LOW 1)

#1 [MEDIUM]: Combat_Hit tells every client in a match who landed the hit, which in Murder Mystery is the round's secret
Location: ServerScriptService.Server.Services.AudioEvents:53-74; Controllers.AudioCombat:109
Expected: an exploiter learns nothing new. Murder Mystery's OnDeath names no killer to anyone (Modes/MurderMystery:358-374).
Actual: every stab sends the attacker's Model to every player in the match, at any distance. A plain remote listener reads off the murderer at the first hit.
Impact: the mode's secret, for anyone with an exploit client. It isn't HIGH because such a client could already scan HeldItem attributes for a knife in hand. But this hands it over as a statement of who hit whom, and no sound needs it: the client only uses attacker as the Gap's source and to tell its own hit.
Fix: luau-scripter — send the attacker only to whoever landed the hit. Others use the victim as the Gap's source, which sounds the same. Update the note on Combat_Hit in Net and the contract: attacker is the recipient's own character, or nil.
Current code (AudioEvents):
```lua
local function onDamage(e: { [string]: any })
	if e.source ~= MELEE or type(e.dealt) ~= "number" or e.dealt <= 0 then
		return
	end
	local victim = Participant.Character(e.victim)
	local match = getMatch(e.victim)
	if not victim or not match then
		return
	end
	local item = if type(e.itemId) == "string" then (Items :: any)[e.itemId] else nil
	local kind = if type(item) == "table" then COMBAT.HitKinds[item.Kind] else nil
	local armor = Participant.GetAttribute(e.victim, ARMOR_ATTRIBUTE)
	fired.Hit += 1
	toMatch(
		match,
		hitRemote,
		victim,
		kind or COMBAT.HitDefault,
		typeof(armor) == "number" and armor > 0,
		if e.attacker then Participant.Character(e.attacker) else nil
	)
end
```
Replacement code (complete function, paste as-is):
```lua
local function onDamage(e: { [string]: any })
	if e.source ~= MELEE or type(e.dealt) ~= "number" or e.dealt <= 0 then
		return
	end
	local victim = Participant.Character(e.victim)
	local match = getMatch(e.victim)
	if not victim or not match then
		return
	end
	local item = if type(e.itemId) == "string" then (Items :: any)[e.itemId] else nil
	local kind = if type(item) == "table" then COMBAT.HitKinds[item.Kind] else nil
	local armor = Participant.GetAttribute(e.victim, ARMOR_ATTRIBUTE)
	local armoured = typeof(armor) == "number" and armor > 0
	local attacker = if e.attacker then Participant.Character(e.attacker) else nil
	fired.Hit += 1
	for _, p in match.Players do
		if Participant.IsPlayer(p) and getMatch(p) == match then
			-- Whose hit it was goes only to whoever landed it. In Murder Mystery it is the round's secret.
			Participant.FireClient(
				hitRemote,
				p,
				victim,
				kind or COMBAT.HitDefault,
				armoured,
				if p == e.attacker then attacker else nil
			)
		end
	end
end
```
Current code (AudioCombat):
```lua
	local own = attacker == character or victim == character
```
Replacement code (attacker is now usually nil, and character can be nil too, between lives):
```lua
	local own = victim == character or (attacker ~= nil and attacker == character)
```

#2 [MEDIUM]: Holding the place button sounds one block two or three times at real ping
Location: Controllers.AudioBlocks:163-178
Expected: part C, one sound per block.
Actual: a held button asks again every PlaceRepeat (.16 s) until the new block replicates. The hover ray still finds the old block, so the same cell passes every client test and sounds again, because "exists" can't see a part that hasn't arrived. The server refuses the repeats ("exists") and its one Block_Changed clears one pending entry. At a .2 s round trip that is 2 sounds a block; over .32 s, 3. Traced by hand, not run. Studio's round trip hides it, so C109 can't see it.
Impact: bridging at normal ping machine-guns the place sound.
Fix: luau-scripter — a cell that has already sounded and not come back stays quiet.
Current code:
```lua
	if target then
		pending[Grid.Key(target)] = os.clock()
		AudioMix.Play(rowFor("BlockPlace", item.Block), { Source = player.Character, Self = true })
	end
```
Replacement code (complete block, paste as-is):
```lua
	if target then
		local cell = Grid.Key(target)
		local at = pending[cell]
		-- A held button asks again every PlaceRepeat until the new block comes back. That is one block, and it has sounded.
		if at and os.clock() - at <= BLOCKS.PredictSeconds then
			return
		end
		pending[cell] = os.clock()
		AudioMix.Play(rowFor("BlockPlace", item.Block), { Source = player.Character, Self = true })
	end
```

#3 [MEDIUM]: The button click goes missing whenever any other sound played on the last Heartbeat
Location: Controllers.AudioMix:386-388
Expected: "a press with no other sound gets UiClick" (scripter's report; contract).
Actual: Play marks answeredFrame for every row but UiHover, before any of its own checks, so a step that is then gapped or too far also counts. `frame` only moves on Heartbeat, so anything played on the previous Heartbeat cancels a click in this frame's input. Every character within HearStuds plays steps.
Impact: clicks drop out at random in a busy hub. Roughly, 12 step calls a second is one click in five lost at 60 fps and one in three at 30 fps; those figures are my arithmetic, not a measurement. No check covers UiClick: AudioProbe never names it.
Fix: luau-scripter — only a row with no options can be a press's answer. Press handlers all go through Sfx.Play, which passes none; steps, hits, blocks and world sounds all pass options.
Current code:
```lua
	if key ~= CLICK.Hover then
		answeredFrame = frame
	end
```
Replacement code (complete block, paste as-is):
```lua
	-- A press answers through Sfx.Play, with no options. A step or a hit that happens to land in this frame is no answer.
	if key ~= CLICK.Hover and not options then
		answeredFrame = frame
	end
```

#4 [MEDIUM]: SlideOut has the same race you just fixed in HideScrim
Location: Controllers.UIKit, the timer at the end of `function UIKit.SlideOut` (starts at line 1936)
Expected: rule 3 from slice 3: a hidden banner rests at its place.
Actual: BannerLeave is .12 s, the same as ScrimLeave, and its timer's gone() sets Rest with the tween still alive. So the tween's last step can land after it and leave the hidden banner off the top. The next SlideIn then works out its start from that position: travel comes to about 0, so the banner appears at rest with no slide. Nothing sticks on screen, and SlideStop and the next SlideOut correct it. Read, not run. C98 reads this exact value and would go red at the frame time that failed C94, and it wasn't in this slice's regression list.
Impact: some banners pop in rather than slide; C98 can fail. The other timers I checked are safe: finishLeave cancels through poseRest; ShowScrim, SlideIn, PushDown and EaseFill's end write the tween's own goal; a level-up's fill starts a new tween at once.
Fix: luau-scripter — as in HideScrim.
Current code:
```lua
	task.delay(secondsOf(row), function()
		if token == state.Token then
			gone()
		end
	end)
end

-- Back at its resting place now, with no motion left. One on its way out also hides.
```
Replacement code (complete block, paste as-is):
```lua
	task.delay(secondsOf(row), function()
		if token == state.Token then
			stopSlide(state) -- its last step can land after this and undo the Rest that gone() sets
			gone()
		end
	end)
end

-- Back at its resting place now, with no motion left. One on its way out also hides.
```

#5 [LOW]: A duck reversed mid-fade can write the group every frame until the next duck
Location: Controllers.AudioMix:681-685
Expected: idle costs nothing.
Actual: `from + (to - from) * 1` isn't always exactly `to` in floats, so `duck ~= duckTo` can stay true. It needs a cutscene to start or stop inside a .5 s fade. The level is right to the last digit, so it can't be heard; the only cost is one needless write a frame.
Fix: luau-scripter, at its next touch of this file.
Current code:
```lua
		duck = duckFrom + (duckTo - duckFrom) * t
```
Replacement code:
```lua
		duck = if t >= 1 then duckTo else duckFrom + (duckTo - duckFrom) * t
```

KID SAFETY:
- Paid grants: not touched. No change in ReceiptService or PassService.
- ProcessReceipt count: 1, ReceiptService, unchanged.
- PolicyService: not touched. Nothing paid or random changed.
- Free text between players: none. The Sound board and toggles are buttons, and no TextBox was added.
- Client-supplied amount/reward/position/outcome: none. Both new remotes are server to client, and no client payload changed.

VERIFIED CORRECT:
- A, Polish off. With Theme.Polish.Enabled false, from the code:
  Remotes: Combat_Hit and Block_Changed are only in Net's Polish list, and in game code the only Net.Get of them is in AudioEvents, AudioCombat and AudioBlocks.
  Rows: Config's second hunk sits wholly inside `if theme.Polish.Enabled` (1090-2178), and the first adds `Audio = nil`. Meta.Audio is untouched, so Config.Audio is nil and today's rows stand. The only other reader of Config.Audio outside the audio modules is inside Sfx.Click, which nothing calls.
  Module loads: a grep of every require finds Audio only in ClientMain's Polish block, AudioMix only behind Sfx's `if Theme.Polish.Enabled` and the audio modules, AudioEvents only in Main's Polish block, AudioAlternates only in SoundBoard and AudioProbe, SoundBoard only in TrainingPanel's Studio tab and the probes. TrainingPanel itself isn't loaded (ClientMain:138). Neither Main nor ClientMain walks a folder of modules.
  SoundGroups: made only at AudioMix's load.
  Connections: BindPress's Activated is inside `if Theme.Polish.Enabled`, and nothing else is connected on this path. Interact's placeListeners and dummyListeners and AnimationPlayer's cueListeners stay empty and iterate nothing.
  Interact's T24: BOW_PATH false makes onFocusLost a no-op, exactly as `draw or holdsBow()` was.
  Sounds: Sfx's AudioMix is nil, so Play, FadeOut and Preload take today's lines; UIKit's clickSound stays nil. Engine character sounds: only AudioCharacters touches them. RbxCharacterSounds runs as it does today.
  UIKit.HideScrim: only reached from closePanels' Polish branch.
  AnimationPlayer: one table write per rig step; BaseClip and OnCue have no caller.
  The saved tree, read from Studio: SoundService has no children, no Terrain Audio* attachments, no AudioFire tags, no saved Combat_Hit, Block_Changed or AudioToggles, no fork of RbxCharacterSounds, and POLISH_ENABLED = IS_STUDIO. So nothing of this slice ships as an instance.
- Your point 3, the ungated fires: I agree. MatchEvents.Fire returns at once with no listener, the only connections are AudioEvents' and it's behind Polish, and the cost is one table and a Grid.Center per block action, which the 14-a-second limit bounds. SkyWars has MatchEvents in scope. One correction to your reason: line 492 isn't the whole answer for `record.Part.Position`, because OnBlockBroken runs between them and BedWars' "removes both halves", so on a bed the part is already destroyed there. It is still safe: the field is never cleared, and a destroyed part's Position still reads. As I understand it that is engine behaviour; I didn't run it.
- Your point 1, HideScrim. `play`'s Completed:Once takes tweensRunning down on a Cancel, because Completed fires for a cancelled tween; on a tween already finished it has already fired and gone, so nothing counts twice. ShowScrim during the leave bumps the token, so the timer does neither the Cancel nor gone(), and its own play replaces the leave's tween. HideScrim under Reduced has no tween. Correct as you did it, and #4 is its sibling.
- Your point 2, the six picks. Compared by script: all 70 rows' picks and alternates in Config and AudioAlternates equal the kit file's as a set, so no id was lost and the old picks are on the board (BowRelease's old pick is its A2). mirror-gate's content check has no findings. StopAfter .7 on BowRelease is harmless, as you say. I didn't judge StepWood or StepSand: they're for his ears.
- B, server. Both remotes go through toMatch, or per player under #1, to players in that match only, and carry only what the client replicates anyway apart from the attacker in #1. Nothing comes in from a client, so there's no handler to validate. Cost: one FireClient per player per melee hit (Attack's own limit bounds it) and per block (14 a second per player). publish adds five SetAttribute calls per block, most of them unchanged values, and Training's placedCount walks the arena, as CanPlace already did. BowService's 4th argument is one more string; ArrowFlight ignores it, and AudioCombat maps only "block" and "character". Mode.PlaceRules: BedWars and Spleef only add a function; SkyWars adds one and a Fire before its cages go; Training's placedCount is the old loop moved, with the same `>=`, the same order after Posts, the same notice. No rule moved. Blocks folder attributes: an arena's origin, bounds and spawn columns, all visible in the map, and PlaceOpen; nothing reads them on the server. AudioMineBlock: only the block type a client can already see, read only while AnimMining is on. Murder Mystery's AllowBuilding means Block_Changed doesn't apply there.
- C, prediction. It can decide nothing: Interact fires Block_Action before the listeners, and onPlaceTry only sets `pending` and plays. Doubling: the echo path is one sound because pending is matched and cleared; the held-button path is #2. Silence: every refusal falls back to the server's Block_Changed, so a real place is late at worst, never silent. A row's Gap is .05 against PlaceRepeat .16, so it isn't gapped either. Drift: the tests match handlePlace's order and values today (exists, reach, sight, bounds in world cells, reserved local X, Z at Y 1-2, occupancy names and .96). FACE_OFFSET, SIGHT_REACH and OccupancyScale are copied numbers. If the server changed, the worst is a late sound or one sound with no block, and no game state. The rate limit of 14 a second can't refuse a held button's 6.25. The stock test isn't copied, so the last block in hand can sound once for nothing within a round trip.
- D, AudioMix. Voices are a fixed pool, 30 in all, made once; no Sound is made per play. Stealing: Release bumps the token, so a stale handle and a stale fade do nothing. Gaps are weak-keyed. Fades end or are cleared by release or Destroying, and a new fade replaces the old one with its done. Mute lives on the group; crossfades, rests and ducks only touch Sound.Volume or the duck, and applyGroup applies the mute last, so none can lose it. Nothing plays a destroyed Sound: only auditions are destroyed, and Destroying clears them from `longs` and `fades`. Loops are at most 6 anchors × 3 rows.
- D, AudioMusic. Every change of track takes a new token and clears the rest, so a match ending while resting cannot start the old cue. Victory or Defeat: want(nil) fades all and clears the rest; the mode change later wants Hub or Match, and desired nil differs, so it fades in. I traced both end sounds: Rewards.ShowEnd comes from the match's end title and ShowEliminated from an elimination, both while Mode is still set and before LeaveMatch or Close clears it, so no end sound reaches a player already in the hub and leaves the hub silent. A respawning death in Training plays no Defeat (RespawnTitles).
- D, AudioCharacters. The engine's script runs per client and makes every character's Sounds, so disabling it covers other players and later lives. refresh and ChildAdded silence anything it made first or makes if it arrives after the 10 s wait; a new character is a new tag, a new record. Keepers are skipped. Untrack disconnects.
- D, AudioWorld. The clip clock uses os.clock on both sides (updateRig's `started`). A rig not yet stepped returns nil UpdatedAt, and `or 0` handles it. A jump between clocks makes no strike, and wraps are handled. Emitters go on AncestryChanged, ChildRemoved or DescendantRemoving.
- D, AudioToggles. Short is Active true in Theme, so an Off button still takes the next click. Session only, and nothing is saved. They hide with the hub HUD, so a mute can't be changed in a match; that's the design as written.
- Stray sounds: only AudioMix, AudioProbe and Sfx's off path create a Sound, on client or server, and the saved tree holds none (read from Studio). So the toggles cover everything.
- E. Sound decides nothing. AudioEvents only reads the bus and writes its own attributes. No combat number, Item or Balance row changed (Config's two hunks). CombatService is untouched. StatsService's SCHEMA_VERSION is 3 and no data module changed.
- F, Studio only. _Want, _EndCue, _EndRest, AudioMix._Break, _SetPaused, AudioCharacters._EngineOn and AudioBlocks._HearParts all assert RunService:IsStudio(). AudioMix.Broken reads a table only _Break writes, so it's always false live. Timed returns the bare function live, and `record` returns at once. AudioProbe needs Config.IsStudio and asserts it. SoundBoard is reached only through the IS_STUDIO tab. AudioHarness is reached only through MetaHarness under Main's Config.IsStudio; its own assert only checks that the folder exists, which would pass live, but the gate above it is what holds. None of these is in reach of a remote.
- G, Issue 4 (Locker open after NICE). What I can establish: openPanelNamed is the only way a panel opens, and its live callers are the HUD buttons, the Gems add button, PLAY and the station prompts. Rewards never opens one: NICE calls closeReveal, and WEAR sends its equip and calls closeReveal. During a 3D reveal cutsceneHidden is true from the cut to the stage until ChestCutscene.Stop inside closeReveal, and openPanelNamed refuses in that time. The cut comes FX.Wipe.CutAt after the start, or at once on an instant run. Until then the HUD and prompts are live. And by design (MetaUI's comment on setCutsceneHidden) a panel that was open at the cut stays open underneath and comes back at Stop. So "Locker open after NICE" means it was open before the cut, or was opened after Stop by an E or a prompt click. Slice 3's retry saw the same panel after a real close click that didn't land, and that is my best guess. The window before the cut is real in play: an E in the wipe gives the same result, by design. What I can't establish: which it was in that one run. C83 doesn't read the panel just before the reveal starts; if it did, this would answer itself. During a 2D reveal, cutsceneHidden is false, so E can open a panel under it; MetaUI's comment allows that.
- G, Issue 6 (Health = 0 in Training). A real death can't take that route, from the code. Died → CharacterService.onDeath → Main's OnDied → MatchService.HandleDeath → Training's OnDeath, which sets OwnerBackAt, and Tick respawns in 2 s. It never calls Eliminate, and Mode.CheckWin is empty. The arena closes only through Mode.OnLeave, which needs LeaveMatch, whose callers are Eliminate's delay (not on this route), Close, a player leaving the game, and the Queue_Request "LeaveMatch" remote (MatchHud's lobby button and key, Hud's Leave button, TrainingProbe's "Leave"). BotHarness' kill and AudioHarness' aSetHealth both just set Health. So Health = 0 can't be what closed it. Something in that batch sent LeaveMatch. What I can't establish: what did. A log line in QueueService's LeaveMatch branch would show it on a rerun.
- Not confirmed: nothing was run or heard. Also: that a destroyed part's Position reads and that Completed fires on Cancel are from my knowledge of the engine, though the scripter's slice 3 count of 1 tween fits the second; real network delay for #2; phones; a live server; a real match end's Victory and a real chest's duck (the scripter says the same); the C109 and C112 passes.

WAITING ON AIDEN:
- None. The scripter's issues 1 and 2 are answered by your six swaps; StepWood and StepSand wait on his ears, as you said.

FIX ORDER: #1, #2, #3 and #4 are independent. #5 at the same touch of AudioMix as #3. After them: re-mirror, mirror-gate, and C98 and C108 at least.

VERDICT: NEEDS FIXES
