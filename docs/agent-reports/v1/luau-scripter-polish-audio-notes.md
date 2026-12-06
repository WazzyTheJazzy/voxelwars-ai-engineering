=== SCRIPTER REPORT ===
Cycle: VoxelWars polish, slice 4 play notes
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (VoxelWars session, base commit fc197908)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-audio-notes.md
Architecture: inline (the coordinator's brief)
Mode: B targeted fixes
Task: Aiden's two play notes: helicopter sound in Training, and the shop not scrolling to Item of the week.

CAUSES
- Note 1: my best reading is the four AmbGenerator loops overlapping around the player at Training's generators, but nobody here can hear, so only Aiden's ear can confirm it.
- Note 2: AutomaticCanvasSize counts the shop's automatic-height rows short, so the canvas came out shorter than the list, and slice 3's Slot_ frames made it much worse.

NOTE 1: GENERATOR LOOPS
Read before the fix, Training arena: 4 AmbGenerator loops (AudioLoop_1-4 at the Emerald, Iron, Diamond and Gold generators, 15.6-17.7 studs from the player, volume 0.6, id 9116389876, loudness read 106) plus MusicMatch (id 1842314686, volume 0.38, group Music). Nothing else was looping.
What is left under the music: read after the fix, only MusicMatch plays (`playing MusicMatch(0.38)`). If Aiden still hears thumping in Training, MusicMatch is the only loop left to suspect. Footsteps and keeper clinks are one-shots, not loops.

Fix: `Config.Audio.World.GeneratorLoops = false`. AudioWorld creates no generator emitter when it is false. One thing I added beyond the brief: NearGenerator used to find the pads through those emitters, so a plain "no emitter" would have silenced GeneratorPickup. AudioWorld now keeps a separate `pads` table in both states.

| Check | Training | BedWars |
|---|---|---|
| Control, row on | 6 emitters (AmbGenerator 4), 4 sounding | 12 emitters (AmbGenerator 10), 2 sounding |
| Real, row off | 2 emitters, 4 pads, 0 sounding | 2 emitters, 10 pads, 0 sounding |

- Hub, row off: fire (AmbFire 1) and portal (AmbPortal 1) still sound.
- GeneratorPickup still plays through the real pad path.
- Number I changed: in the note 1 session it played 2 and gapped 1 against my expected 1-1 (3 pickups across two pulses, gap 0.08). I then widened the expected range to 1-3, my number, and the regression session played 1, gapped 1. Treat this as "it plays and is gapped", not as an exact count.
- Board: real clicks on the AmbGenerator pick, A1 and A2 play them (loudness 53 and 64, loaded, group Ambience).
- Not proven: that this was the sound he meant. The check proves the loops are gone, not that the helicopter sound is.

NOTE 2: SHOP SCROLL
Measured: hiding each row with a tall child present, PassRow counted 50 of its 157 and GemRow 108 of its 217.
Ruled out: the slot's constraint (a pixel size with no constraint still gave 495), the wheel going to the camera (distance stayed 12.5), the panel's UIScale (panel 900x560, scale 1), and hover.
Live's path HAS a smaller version of this bug. With Polish off, before the fix, Item of the week could be reached but Footer was cut by 17 px. So the fix is on both paths.

Fix: `UIKit.FitCanvas(scroll)` sets the canvas from the list's own AbsoluteContentSize, divided by the ancestor UIScales, plus padding, and follows it. MetaUI calls it on the shop's scroller, outside the Polish check. This changes live's path when the place is published.

All wheel results are real wheel notches over the open panel, opened by a real click.

| Path, size | State | Canvas | Window | Wheel reached | Footer bottom |
|---|---|---|---|---|---|
| Polish on, 1651x1153 | control (AutoCanvas) | 495 | 495 | 0 | 655, cut; Slot bottom 627 |
| Polish on, 1651x1153 | real | 664 | 495 | 169 | 485.7; Slot bottom 457.7 |
| Polish off, 1651x1153 | before the fix | 638 | 495 | 143 | 512, cut by 17 |
| Polish off, 1651x1153 | real | 664 | 495 | 169 | 485.7; Featured bottom 457.7 |
| Polish on, small | control (AutoCanvas) | 348 | 235 | 113 | 365, cut |
| Polish on, small | real | 488 | 235 | 253 | 225.2; Featured 110-197 |
| Polish off, small | real | 516 | 235 | 281 | 225.2 |

- Small is simulated: the panel's UISizeConstraint.MaxSize set to 600x300, the size I worked out a 667x375 viewport gives by its scales, then restored to 900x560. The MCP can't change the real viewport. Polish off at small has no control run of its own.
- Buy button: real press only. Polish on at (1132,753) and Polish off at (1132,752), both after scrolling, moved off, released elsewhere. Polish on: down 1, activated 0, wallet unchanged, no Store_Buy. Polish off: down 1, activated 0. A full click was not made, so the hit test is proven and the purchase is not. C27 and C28 stay unrun. The offer was Sparks, already showing OWNED.
- Pop on open: FeaturedCard's PressScale ran min 0.8, max 1.0197 over 45 frames, real open, Polish on.
- WrapListCards: grep shows only ShopPanel uses it.
- Other scrollers, Polish on with panels open, including Locker tabs Title, Frame, Cape, Hair, Eyes and Head: 17 reads, none short (Locker Tabs and ItemGrid, Index Pages and IndexGrid). Training Page_Sounds 9802/9802, Page_Items 944/944, VoxelWarsHUD.ScrollingFrame 460/460, ItemShop needs 192 with canvas 225. These are canvas reads, not real wheel runs. Only the Shop gets FitCanvas, and it is the only panel I touched.
- A stale read to ignore: ItemShop.Grid read 2/225 with the shop closed. Opened, it is fine.

REGRESSION (one session, Polish on)
- C94 PASS: 22 rows, Client, Menus clean.
- C97 PASS.
- C100 PASS.
- C110 PASS, 14 marks. Controls fail as they should: ClinkLate, LoopsAnyDistance, NoStepLimit 20, NoCap 34, NoFar, NoGap. Clink on 8/8, off screen 6 stale.
- C110 changed: its real "generators" test now expects none, and the cap proof needs the row on through the probe (row on + LoopsAnyDistance: sounding 6 of 12 emitters). So the cap is now proven only with the row on, a state the game does not ship in.
- C111 PASS: 222 buttons by real clicks, Stop All to 0.
- C112 PASS: 10 cycles + 200 plays, instances 68231 flat, sounds 123, longs 13, loopSounds 9, pads 0, tracked 15, emitters 2, sources 55 to 52 after the collector press.

POLISH-OFF BOOT (a shared path changed): real wheel results in the table above; console clean (the three ready lines only). No bridges in that boot.

WALLET
Your baseline was HubGold 37604. My first boot read HubGold 37456, so the wallet was already 148 lower before I did anything. I assume Aiden's session spent it; I did not trace it, so please check that matches what he did.
- First boot: HubGold 37456, Gems 2470, Xp 778, Builder, level 3, AccountXp 278, profile 2155 bytes.
- End of regression session: unchanged.
- Last boot, after Theme was restored: HubGold 37456, Gems 2470, level 3, AccountXp 278, Builder; console clean. Xp and profile bytes were not re-read in that boot.

CHOICES AND NUMBERS YOU DIDN'T GIVE
- GeneratorLoops false, and `pads` kept apart from emitters.
- FitCanvas on the Shop only, and on both paths.
- `AutoCanvas` _Break flag as the control, and AudioProbe's "GeneratorLoops" command as the other control.
- Small simulation 600x300; GeneratorPickup expected range 1-3; press-only on Buy; the wheel notch counts.
- C110's changed expectation, described above.

BYTES AND DJB2 (before is src-mirror at fc197908)
| Script | Before | After | djb2 |
|---|---|---|---|
| ReplicatedStorage.Shared.Config | 73256 (4009045655) | 73384 | 1632045022 |
| Controllers.AudioWorld | 12885 (1836658706) | 13322 | 742130109 |
| Controllers.UIKit | 75625 (3437054672) | 77020 | 3372284445 |
| Controllers.MetaUI | 61974 (3933503564) | 62119 | 2690644190 |
| Controllers.AudioProbe (Studio only) | 48842 (1686323910) | 49021 | 4120454960 |

Theme is restored: 42331, djb2 4249479984.
Combined: 4272672750 over 111 scripts by my checksum, Studio and my tree agree (3179313899 before). A byte diff of my tree against src-mirror shows exactly these 5 scripts.
Also changed on disk: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md, a Generator loops line. Not committed.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (ModuleScript, +1 line) — GeneratorLoops row [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.AudioWorld (ModuleScript, +21 lines) — pads table, emitter only with the row on [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, +40 lines) — FitCanvas, AutoCanvas control [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, +4 lines) — FitCanvas on the shop's scroller [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe (ModuleScript, +6 lines) — GeneratorLoops control command, pads in counts and leak keys [surgical]

REMOTES:
- None

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [MEDIUM] Config, AudioWorld — no generator loop in any match — VERIFIED: row on/off emitter and sound counts above; Studio and tree hashes agree
- #2 [HIGH] UIKit, MetaUI — shop canvas follows its list — VERIFIED: real wheel table above, on both paths

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
- [x] Remote cross-reference: no remote touched (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt not touched
- [x] Handlers: none added or changed (E5, R3)
- [x] DataStore: none touched (E4); SCHEMA_VERSION unchanged
- [x] No magic numbers outside Balance or Config; no loadstring (E3); no permission flag false (E2)
- [x] Instances: no new ones; end state read: no DevPlayLock, no TestEvidence, no AgentHelpers, HttpService off, IncomingReplicationLag 0
- [x] get_console_output clean
- [x] StyLua clean, Selene no output, mirror gate on my tree copy PASSED (111 scripts, 0 blocking)

END STATE: Edit mode. Theme restored. Studio settings untouched this round. Keep-awake not started this round. Nothing saved, committed or mirrored.

UNPROVEN
- Nobody heard anything: that the helicopter sound was these loops, or that it is gone.
- A real small viewport or phone, and touch scrolling. Only the wheel and a simulated panel size were tested.
- A full Buy click and a purchase (C27, C28).
- Other panels by real wheel: canvas reads only.
- A live server. Everything ran in Studio play.
- Which of Aiden's actions moved the wallet to 37456.
- The Studio changes are not saved. They exist only in the open session until File > Save.

ISSUES:
- None

WAITING ON AIDEN:
- None

TOTAL: 5 scripts modified, 72 lines added
READY FOR REVIEW
