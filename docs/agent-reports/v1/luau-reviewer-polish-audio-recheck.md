=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 4 (audio), recheck of the five fixes
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (Edit; no Studio call made this round)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-audio-recheck.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md, "Slice 4: audio"
Task: recheck fixes #1-#5 from luau-reviewer-polish-audio.md and answer your five questions; not a re-review of the slice
Scope: FOCUSED — the changed lines of AudioEvents, AudioCombat, Net, AudioBlocks, AudioMix and UIKit.SlideOut; every writer of the flags; AudioProbe's step stream; AnimationCues at f2b545d; the slice's diff stat against what I reviewed
Completeness: the above read to its end. TrainingProbe and the harnesses were read only for how the flags and the stream are reached.
Play session: none. **A review reads code and runs none of it.** The scripter's measurements are its claims, and my answer to question 4 takes them as given.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- reports/last-gate.json: 111 files, blocking 0, findings empty, on the mirror stamped 16:58:24Z. No handler was added, so remote-audit's blind spot (#21) has nothing new to miss.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)
- The scripter's two new LOWs stand, with no fix asked (question 5). Three of my own claims are corrected under question 4. Nothing blocks.

KID SAFETY:
- Paid grants: not touched this round.
- ProcessReceipt count: not touched this round (1, in ReceiptService).
- PolicyService: not applicable. Nothing paid or random changed.
- Free text between players: not touched. No TextBox added.
- Client-supplied amount/reward/position/outcome: none. No client-to-server payload changed.

VERIFIED CORRECT:
- Question 1, the fixes. All five match my blocks apart from the flag beside each, and each flag only restores the old behaviour.
  #1: AudioEvents:80 sends the attacker only when `p == e.attacker`. AudioCombat:111 is my line. Net's change sits in its header comment.
  #2: AudioBlocks' test is in place, before `pending` is rewritten.
  #3: AudioMix:387, `(not options or broken.ClickAnyRow)`.
  #4: UIKit:1958-1960, stopSlide before gone(), inside the token test. stopSlide is defined above it.
  #5: AudioMix:684.
- Question 1, the flags stay false live. Each `broken` is a module local that nothing returns or exports, and a grep finds one write in each file, inside `_Break`, after its assert: UIKit:2530, AudioMix:696, AudioEvents:157. So UIKit's `broken` can only be written in Studio.
  AudioEvents.broken can't be reached from a remote. Its one caller is AudioHarness' aBreakServer, reached through BotHarness' HarnessCall, a BindableFunction on the server, not a remote. The harness loads only under Main's Config.IsStudio. On a live server _Break would throw even if something called it. The other two callers are TrainingProbe's UiBreak and AudioProbe, both Studio only. AudioMix.Broken and UIKit.Broken only read.
- Question 2, is anything else telling clients who landed a hit? Not from this slice. Combat_Hit no longer does, and AudioCombat's use of it is client-side only. AudioCharacters' Hurt reads a health drop and names nobody. The Swing cue does predate it: AnimationCues has no change against f2b545d. At that commit, onAction cues `CueByAction.Attack` ("Swing") on the actor's character for the results ok, invulnerable, los, reach and nodamage, through an attribute every client gets. The victim's HitFlinch comes through the same attribute in the same frame. So the correlation the scripter describes was already there, and the slice adds no data to it. It also goes to clients on a miss, so it's weaker than what I removed.
- Question 2, two things to know, neither made worse by a fix here:
  One is stronger than Swing and predates the slice: onDeath at AnimationCues:163-167 cues Kill_Flex on the killer, whenever the voxel pack is on. In Murder Mystery that names the killer to every client, and it is a visible flex to anyone looking. Nothing excludes that mode. It isn't live today, since Voxel3D is Studio only, but it's worth a look before that switch is thrown. It doesn't play a sound. Not fixed, as you asked; the owner is the Game Master's call.
  The other is new with the slice, though it is sound and not data: AudioCombat.onCue plays a swing from the swinger's position, so a player's ears now locate a nearby swing through a wall, within the row's RollMax. It gives a position, not a name. That is what 3D audio does, and it's Aiden's to judge by feel.
- Question 3, Polish off. Confirmed: SlideOut's first lines, UIKit:1937-1940, set Visible false and return, before the new line. Nothing else on the off path changed. The diff stat against f2b545d is line for line what I reviewed for Config, Main, the four modes, BowService, VoxelService, MetaHarness, ClientMain, AnimationPlayer, Interact, MetaUI, Sfx and TrainingPanel. Net's count is the same, and its change is the comment. UIKit is 3 lines longer, all in that timer. TrainingProbe and TrainingHarness grew, and both are Studio only. AudioEvents, AudioCombat, AudioBlocks and AudioMix don't load with Polish off. Part A of my review stands.
- Question 4, why steps don't lose a click. `frame` moves inside AudioMix's own Heartbeat body. That connection is made when Sfx first requires AudioMix, at module load, early in ClientMain's requires. AudioCharacters, AudioBlocks, AudioCombat, AudioWorld and the probe's stream all connect later, in or after Audio.Init. The scripter's stream, connected last, lost no click. That only fits if it ran before Mix's body: it stamps the old frame, Mix then advances, and the next frame's press sees a different number. So on this evidence later-connected handlers ran first. That agrees with what I recall of Roblox signals, though Roblox doesn't promise an order. Every real Heartbeat-driven row, steps included, sits in the same place as that stream.
- Question 4, what to correct in my #3.
  I wrote that "anything played on the previous Heartbeat cancels a click". I had assumed Mix's body ran first. That was wrong for Heartbeat rows.
  So "one click in five" and "one in three" are withdrawn. They rested on steps, and steps don't do it.
  The bug is real but narrower, as the scripter's second stream shows: only a row that plays after Mix's body and before the next frame's input can cancel a click. From the code I can name the candidates, though not prove the window: rows played from a remote or a replicated attribute (Combat_Hit, Block_Changed, Combat_ArrowHit, a Swing cue through OnCue). All of those are match sounds with options, so the hub loses few clicks.
  On what we know now it was LOW, not MEDIUM. The new line is still the better one, because it doesn't lean on an order nobody promises.
- Question 4, my #4 and #5.
  #4: "C98 would go red" was an over-claim. Withdrawn: 0 of 24. The fix stays as cover that costs nothing. HideScrim's race was seen on a close with heavy work in the same frame, and a banner has none. That difference may be why, but like the scripter's, that is a guess. On what we know, LOW.
  #5: the scripter is right, and I was wrong at today's numbers. The duck stays between .5 and 1, and two numbers within a factor of two subtract exactly, so `from + (to - from)` lands exactly on `to`. It could only go wrong with a DuckLevel under .5. Withdrawn as a defect; the line stays and costs nothing.
- Question 5, the scripter's LOWs. I agree with both.
  Its #3: a row with no options (GeneratorPickup, a moment's CoinTick) landing in a click's window can still cancel that click. It is one missing tick, needs a coincidence inside one frame, and the same order point above removes most of them. The dummy pop plays from a press, so it isn't a stray.
  Its #5: two attackers on one victim inside HitSword's Gap of .05 s play once. Two hits .05 s apart are hard to tell from one. Your own hit still has its own source, so it isn't merged with someone else's.
  Its #4 is covered under question 2, with Kill_Flex added.
- The earlier Issue 4 now has its read: the scripter reports C83's new `openBeforeReveal` control giving exactly the bad row with a panel open before the reveal, and none in the real run. That fits my account and proves nothing further, since the bug didn't repeat.
- Not confirmed: nothing was run by me. Also: the engine's Heartbeat order, the window for rows after Mix's body, Murder Mystery played through, and a real network for #2, where Studio's lag setting is the only evidence. C110, C111 and C112 weren't rerun; of this round's lines only AudioMix's two could reach them, and neither changes a voice or a count.

WAITING ON AIDEN:
- None. StepWood and StepSand still wait on his ears.

FIX ORDER: n/a

VERDICT: PASS
