=== SCRIPTER REPORT ===
Cycle: VoxelWars polish round, slice 4, review fixes
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "Place5", build 0.746)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-audio-fixes.md
Architecture: reports/v1/luau-reviewer-polish-audio.md; ui/CONTRACT-polish.md, "Slice 4: audio"
Mode: B targeted fixes
Task: The review's 5 issues, a new check for the button click, and C83's read of the open panel. Nothing committed, mirrored or File > Saved.

## READ THIS FIRST

All five fixes are in and every check named passes, but three of the fixes did not behave as the review described. None is wrong, and I would keep all three:

1. **#4 (SlideOut): I could not make the race happen.** The old line left 0 of 24 banners off their place at this frame time, 12 of those with uneven frames. So nothing here shows the fix cures anything. It is safe, and it matches HideScrim.
2. **#5 (duck): the old line landed exactly every time.** 8 reversals rested at exactly 1, and 200,000 random starting points all gave exactly 1. With a DuckLevel of .5 I don't think it can go wrong. The fix guards against a lower level later.
3. **#3 (click): the bug is real, but steps don't seem to cause it.** With the old line and a step on every Heartbeat, 6 of 6 clicks still sounded. With a sound landing after AudioMix's own Heartbeat, 0 of 6 did. The review's "one click in five" from steps isn't supported here. I didn't measure which real rows land in that window.

#1 and #2 went as the review said. #2's old code gave 3 sounds for one block under a delayed echo, and the new code gives 1.

Studio equals the scratch tree: 111 scripts, combined **3179313899**. Gate clean.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (against your mirror: bytes before -> after, lines before -> after, djb2 after; all [surgical])
- ServerScriptService.Server.Services.AudioEvents 4893 -> 5627, 149 -> 165, 394179374 — #1, plus a Studio-only `_Break`
- StarterPlayer.StarterPlayerScripts.Controllers.AudioCombat 6531 -> 6691, 198 -> 200, 3995510036 — #1
- ReplicatedStorage.Shared.Net 4762 -> 4813, 143 -> 143, 1288599791 — #1, the note only
- Controllers.AudioBlocks 11423 -> 11714, 366 -> 376, 980219764 — #2
- Controllers.AudioMix 22424 -> 22644, 836 -> 839, 1246649706 — #3, #5
- Controllers.UIKit 75493 -> 75625, 2569 -> 2572, 3437054672 — #4, on top of your HideScrim
- Controllers.TrainingProbe 92239 -> 93201, 2873 -> 2901, 1850880228 — C83's read; C98 reads every banner's way out. Studio only
- Controllers.AudioProbe 44168 -> 48842, 1410 -> 1545, 1686323910 — payload reads, step stream, reversed duck. Studio only
- ServerStorage.VoxelTest.TrainingHarness 156622 -> 157023, 4768 -> 4775, 2212660301 — C83's evidence. Studio only
- ServerStorage.VoxelTest.AudioHarness 14707 -> 14950, 460 -> 468, 3670419907 — C113, `aBreakServer`. Studio only
- Not changed by me, in step with your mirror: Config 73256, 4009045655; AudioAlternates 16709, 1425941363; Theme 42331, 4249479984
- ui/CONTRACT-polish.md: Combat_Hit's note updated

REMOTES:
- Combat_Hit (RemoteEvent, server->client, payload: victim Model, kind string, armoured boolean, attacker Model?) fired by ServerScriptService.Server.Services.AudioEvents, handled by Controllers.AudioCombat. **Changed: attacker is the recipient's own character, or nil**
- Block_Changed unchanged. No new remote

INTERFACE CONTRACT:
- N/A: mode B. Combat_Hit's change is in Net's note and the contract section

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved shape changed; SCHEMA_VERSION 3)

FIXES APPLIED:
- #1 [MEDIUM] AudioEvents.onDamage, AudioCombat.onHit — only whoever landed a hit gets the attacker. `attacker` has two uses in AudioCombat, both in onHit: the Gap's source, which falls back to the victim when nil, and `own`, now the review's line. No other use in the game code. VERIFIED: payloads below, read on the client
- #2 [MEDIUM] AudioBlocks.onPlaceTry — a cell that has sounded and not come back stays quiet, for BLOCKS.PredictSeconds. VERIFIED: one sound for one block under a delayed echo
- #3 [MEDIUM] AudioMix.Play — only a row with no options can answer a press. Claim confirmed by reading every call site: every press answer goes through `Sfx.Play`, which calls `AudioMix.Play(key)`, from MetaUI, MatchHud, TrainingPanel, ItemShop and Rewards. Every step, hit, block and world row passes options; the hotbar's equip does too, and its buttons are in SilentNames anyway. **No press answer passes options, so nothing different was needed.** The exceptions go the other way: `GeneratorPickup`, the dummy pop and moments such as `CoinTick` pass no options and aren't presses, so one landing in a click's frame can still cancel that click. That is rare, and I left it. VERIFIED: C113
- #4 [MEDIUM] UIKit.SlideOut — stopSlide before gone(). stopSlide is a local defined above SlideOut, so it is in scope. **SlideOut is called with Polish off (MetaUI's banner path), but it returns in its first lines, before the new line, so the off path did not change.** I ran a Polish-off boot anyway. VERIFIED: C98, but see Issue 1
- #5 [LOW] AudioMix's duck — the exact end value. VERIFIED: 8 reversals rest at exactly 1, see Issue 2
- Test only: `startReveal` records `panelUp()` before each reveal, and C83's evidence now says `openBeforeReveal=[...] openAfter3d=...`

## CHECKS: what each proved, and what it didn't

Controls ran first unless a row says otherwise. Real input means the tool's mouse and keyboard. All ran in one session, C94 first, except where noted.

| Check | Control | Real | It did not prove |
|---|---|---|---|
| #1, inside C108 (PASS, 13 marks) | Server flag AttackerToAll, the old rule. Hit by a bot: "attacker Bot_11 was sent", Gap counted by the bot. Bot on bot: "attacker Bot_12 was sent" | Payloads read on the client through a real remote listener. Own hit, real click: attacker is the own character, HitSword 2D, 1 hit 1 sound. Hit by the Training fighter: attacker nil, 5 hits 5 sounds, 2D, Gap by the victim. BedWars, bot on bot, beside the player: attacker nil, 5 hits 5 sounds, 3D, Gap by the victim, each sounding within 4 studs of where the victim stood | Murder Mystery itself was not run; the rule doesn't look at the mode. Two attackers on one victim was not run |
| #2, inside C109 (PASS, 29 marks) | Flag PlaceRepeats, the old rule, echo delayed: **1 block, 3 sounds at +0, +.193, +.387** | 1 block, 1 sound, no late sound. A second cell with the first still in flight: 2 blocks, sounds at +0 and +.193, the second on the first ask after the camera turned, against a round trip of about .85 s, worked out from the measured ones. Same cell after its block came back and was really broken: 1 sound | See "How the echo was delayed" |
| #3, C113 new (PASS, 4 marks) | Flag ClickAnyRow, the old rule. **Heartbeat stream: 6 of 6 clicks still sounded, so that control did not fail.** Stream landing after AudioMix's Heartbeat: 0 of 6 | Real clicks on MusicToggle. Same stream: 6 of 6, one UiClick each. Upgrades opener: UiOpen 1, UiClick 0. Close X: UiClose 1, UiClick 0. Real W held, 8 real steps: 4 of 4 | How often it happens in a real hub. Only 4 clicks had real steps under them, and those ran on the new line only |
| #4, C98 (PASS) | SlideKeep: "taken back off its place: {0.5, 0}, {0, -43}". **SlideRace, the old line: did not fail, 0 of 12, and 0 of 12 with uneven frames** | Clean, order first, second, QueueFound, last; 0 of 12 off place; feed at rest | That the fix cures a race I never saw |
| #5, C106 (PASS, 11 marks) | RestNoToken: "playing MusicMatch,MusicHub". **DuckInexact, the old line: did not fail, 8 rests all 1** | Duck .175, back .35, 8 reversals all exactly 1. Hub, queue, match, Training, hub | Victory and Defeat are still driven by Sfx.Play, and the duck by the attribute, as in the first run |
| C83 with its read (PASS) | MenuMouseOff: free=0/15. The read itself: Locker open before a 3D reveal gives `3d:LockerPanel`, and after NICE `openAfter3d=LockerPanel`, far 612 | free=15/15, after=0, `openBeforeReveal=[2d:none,3d:none] openAfter3d=none` | Your LOW bug did not repeat, so its cause is still unproven. The control's row matches the bad one exactly, which fits the reviewer's account |
| C94 (PASS) | Not rerun | Real clicks through all 7 openers, 22 rows; C94Client and C94Menus clean, so your HideScrim fix held | |
| C100 (PASS) | Not rerun | Clean | |
| C105 (PASS) | ForgetMute fails at every stage | Real clicks on both toggles; held through crossfade, duck and rest; profile same, 2141 bytes | |
| C108 rest | HitDoubles: Hit played 1. DrawKeeps: BowDraw still sounds | Sword hit and miss, armoured, fist armoured, tool, bow on a character and a block, cancel, bot's bow. Damage check clean | |
| C109 rest | PlaceTwice: 4 sounds for 2. PlaceNoTests: 1 sound, 0 placed (2 sounds before #2, which now dedupes it; it still fails for the right reason). HearParts: clear gapped 351, 177, 67 | Wool, Grass, Dirt, Clay, Wood, Sand, Glass equal the server's counts. Mine stops 3 ticks, 1.48 s quiet. Refused 0. Eat 1 then 0. Equip no reselect. Pickup 1 played, 1 gapped. **Zero Block rows at the TNT Run build (2499), the floor (2499 to 2442), the clear, and a BedWars respawn** | In this control the log rolled past its 600 rows, so the build and floor rows don't show. They did in the first run. A respawn changes no block, so no control can fail there |

### How the echo was delayed

I set Studio's `settings().Network.IncomingReplicationLag` from a Client chunk. It read 0 before and I set it back to 0; I read 0 again in Edit at the end.

Measured control: round trip .12-.15 s at 0, **.544 s at .2**, 1.09 s at .5. So it adds about twice the setting, delaying both directions. I used .2 for one block and the replay in the same cell, .35 for the second cell.

It does **not** prove real network behaviour: it's a fixed delay in one process on one machine, with no jitter or loss. It keeps packets in order, so the case where an echo overtakes its part is not covered. From reading the code, not run: a round trip over PredictSeconds (1 s) sounds again, and a place the server refuses for stock stays quiet for 1 s and then sounds once more.

### Polish off and the end state

- **Polish-off boot:** Polish false, Config.Audio nil, 0 SoundGroups, no Combat_Hit or Block_Changed, AudioProbe.Run absent, RbxCharacterSounds enabled, Notice at rest {0, 56}, a BedWars match with a bot ran, console clean. No slide was timed, because TrainingProbe doesn't exist on that path.
- **Voxel3D-off:** not rerun. Nothing here touches that branch beyond what Polish off covers.
- **End state:** Edit. No bridges, no DevPlayLock, no AgentHelpers, HttpService off, lag 0, Theme 42331 4249479984. Keep-awake was not started this round. Console clean on the last boot.
- **Wallet and level:** same at the first and last boot, and in the final boot: HubGold 37604, Gems 2590, Xp 745, level 3, AccountXp 245, Knight. Head_Crown, Skin_Tan and the other looks unchanged. Profile same, 2141 bytes. No real gold spent; C27 and C28 not run.

### Retries, and why

- **First session dropped:** after C94, C100 and C98 I stopped to add C98's per-banner read, because the old line passed it and C98 only read the final position. Everything was rerun in one new session.
- **C105 first failed on every row:** my order, not the code. C83's zoom leaves the hub in first person, so the mouse was locked and the toggles took no click. I zoomed out and reran control and real. C94 and C100 were unaffected because they ran first.
- **#2's second cell, first try:** the camera turned at +.506 s, after the tool had let go, so 1 block and 1 sound. I moved the turn to the first sound and reran it.
- **C113's first control did not fail,** as in READ THIS FIRST. Its second stream was driven from a Client chunk through the probe, so it is not in the probe's code.
- **One console line in that session is mine:** `SignalBehavior is not a valid member of Workspace`, from my own chunk's last line, after it had set the stream and the flag. The other lines were the 2D chest fallback C83 forces and the tool's camera resets.

CHOICES AND NUMBERS YOU DID NOT GIVE
- Flags, Studio only, each asserting IsStudio or reading a table only that does: AttackerToAll (server), PlaceRepeats, ClickAnyRow, DuckInexact, SlideRace
- `aBreakServer` in AudioHarness; probe commands HitWatch, C108Hits, StepStream
- C113 is the next free number. Its marks are clickPlain, pressOpen, pressClose, clickWalking
- HIT_SLACK_STUDS 4; STREAM_ROW StepGrass1 at Scale 0; STREAM_OFFSET 4 studs; DUCK_REVERSALS .07, .11, .13, .17, .19, .23, .29, .31
- C98, not asked for: UI_SLIDE_TRIES 12, UI_SLIDE_SECONDS .05, and it now fails on any banner hidden off its place
- MusicToggle as the plain kit button: it has no sound of its own, and an even number of clicks leaves it as it was
- The lag values above. The window for #2 is the review's, BLOCKS.PredictSeconds

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (hash compare on each paste; Studio and tree: 111 scripts, combined 3179313899)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1): remote-audit 0 findings; no client-to-server handler added
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1, untouched
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no new handler
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3, no write added
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2): the game's lines add no number; the probe's are named constants
- [x] Instances proved with search_game_tree / inspect_instance: no instance added; read by the end-state chunk
- [x] get_console_output clean, with the one chunk error of mine noted above
- [x] Gate on the tree: stylua, selene, mirror-gate PASSED, 111 scripts, 0 findings. I did not mirror: this ran on my own copy

ISSUES:
#1 [LOW]: SlideOut's race could not be reproduced
Location: Controllers.UIKit, SlideOut
Expected: the old line sometimes leaves a hidden banner off its place at this frame time.   Actual: 0 of 24.
Impact: none known. The fix stays as harmless cover. HideScrim's race showed on panels with a heavy close, and a banner's close has none, which may be why. That is a guess.
Fix: nothing to do. Tell the reviewer the race is read, not seen.

#2 [LOW]: The duck's old line can't go wrong at today's numbers
Location: Controllers.AudioMix, the duck
Expected: `from + (to - from) * 1` sometimes differs from `to`.   Actual: 0 of 200,000 going up to 1. Going down to .5 was reasoned, not run: start and end are within a factor of two, where the subtraction is exact.
Impact: none today. It matters only if DuckLevel ever drops below .5.
Fix: nothing to do.

#3 [LOW]: A non-press row with no options can still cancel a click in its frame
Location: Controllers.AudioMix.Play; GeneratorPickup, the dummy pop, CoinTick and other moments
Expected: only a press answers a press.   Actual: these also count, as your rule accepts.
Impact: a rare lost click during a coin count-up or a pickup. Not measured.
Fix: Game Master, only if it is ever noticed — a separate `Sfx.Press` that alone marks the answer.

#4 [LOW]: The attacker is gone from Combat_Hit, but a swing is still public
Location: Controllers.AnimationPlayer cues; AudioCombat.onCue
Expected: Murder Mystery's killer can't be read off a remote.   Actual: this remote no longer says it. Every client still gets a Swing cue naming the model, so an exploit client can line a swing up with a hit, as the review said it could already read a held knife.
Impact: the plain statement of who hit whom is gone; an inference remains, and it predates this slice.
Fix: Game Master's call. Out of scope here.

#5 [LOW]: Two attackers on one victim now share a Gap
Location: Controllers.AudioCombat.onHit
Expected: a hit between others sounds the same.   Actual: it does, except that two hits on one victim from two attackers within .05 s now play once rather than twice. Read from the code, not run.
Impact: hard to hear at .05 s.
Fix: none proposed.

NOT PROVEN:
- **Any sound's quality. Nobody has heard anything.** That includes your six swapped picks: I reran the checks on them, I did not re-measure them, and the board was not rerun.
- A real network, phones, a live server.
- Murder Mystery played through.
- A real match end's Victory and Defeat, and a real chest's duck.
- Your LOW bug, the Locker after NICE: it did not repeat in 1 real run.
- C110, C111, C112 and the other regression checks were not in your rerun list and were not rerun. AudioMix's two changed lines are the only ones here that C110 and C112 could feel.

FILES:
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/ui/CONTRACT-polish.md (Combat_Hit's note)
- Scratch tree, equal to Studio: C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/a062a4e4-8948-4a78-82f8-2ead888cd3c3/scratchpad/tree

WAITING ON AIDEN:
- None from this round. StepWood and StepSand wait on his ears, as you said.

TOTAL: 111 scripts in the place; 0 created, 10 modified
READY FOR REVIEW
