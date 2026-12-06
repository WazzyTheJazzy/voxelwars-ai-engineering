<!-- Filed by the Game Master from computer-player's returned message (its harness writes no report files). 2026-11-12. Condensed; markers and readings verbatim in substance. Run 1 stopped at the precondition (OpenFront in front); run 2 ran on Aiden's "Run it anyway" (this run only). -->

=== TEST REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2 (Class Kits, client half), step 6 play-test
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Architecture: reports/v1/roblox-architect-class-kits.md PLAY-TEST WALKTHROUGH, amended by the Game Master (A1-A4; the real-click buy on the Builder Kit; kitGemPath before kitReceipts; the tagged Hidden for the Classes reading; Unprompted at the end)

RUN 1: stopped at the precondition. The foreground was "OpenFront (ALPHA) - Opera", a browser game. No play session started. Aiden then answered "Run it anyway" (this run only).

RUN 2:
Level completed: no

GOAL VERIFICATION:
- Win signal: ServerStorage.VoxelTest KitMarks = 8 and Check_C150 true.
- Observed (Server, step 15): "KitMarks=6 Check_C150=false"; check C150 pass false.
- Evidence verbatim: "KitMarks 6 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Hidden=FAIL config: product-only rows shown 0; line rule outfits 8 of 8; control failed as expected | client: Shop cards 0 of 8, title false, champion false; class buttons 0 of 8; room product-only 0; unprompted 0; controls: preview cards 8, champion true, buttons 8, line rule outfits 8; control failed as expected; failed=[C150Unprompted counted an unprompted offer] | RoomSource=FAIL config: 20 product-only rows, 0 in the Index; Release 1 rule outfits 0; control failed as expected | client: outfits 7 of 8 with line, button and sheet; from Classes true (ClassKit_Scout, ClassesPanel); Champion lines true/true; control Release1 outfits 0, hat 0, cape 0; control failed as expected; failed=[ClassKit_Builder: line epic · owned]"

MOVEMENT AUDIT:
- Real input: character_navigation to the stations and back; E and Q by user_keyboard_input; every button click by user_mouse_input with the "LocalPlayer.PlayerGui…" path (the "game.Players.LocalPlayer…" form returned "Instance not found"); the room close by a real click on StageControls.CloseButton.
- Chunk stand-ins: the Shop scroll via ShopPanel.Body.Scroll.CanvasPosition (steps 7, 9, 10); all probe reads and clientEvidence calls; kitBegin, kitGems, kitGemPath, kitReceipts, kitEnd, check.
- No AgentControl fallback, no teleport.
- RenderStepped alive at each check (2435 frames over 84 s; 1073 over 70 s; 1852 over 122 s).
- No "Target is not reachable". State reads after a click or E often lagged a few seconds; a re-read fixed them.

PER-STEP RESULTS:
1. Play; ProfileLoaded true; Remotes.ClassKit_Buy exists; console clean.
2. metaPing {"ok":true,"profileLoaded":true,"persistent":true,"schema":3}.
3. Shop by E: ShopPanel visible. C150Hidden ok true, controlFailed true; cards 0, kitsTitle false, champion false, kitGrid false; accepted.
4. Classes by E: C150HiddenClasses (tagged call) ok true, controlFailed true, classButtons 0 of 8 visible; accepted.
5. kitBegin {"ok":true,"gems":1000}; DevKitSale true.
6. Shop: KitsTitle visible. KitCard_Builder.GemButton's own Text is empty, and its child Label reads "220 Gems". ClassLine "You own the Builder".
7. Real click on the Builder GemButton: Pass_ClassKit_Builder true and Gems 780 (on a re-read a few seconds later; replication lag). The Label reads OWNED. The "Builder Kit" toast was not seen (it may have faded before the read).
8. Second click: OWNED, Gems 780, Pass still true.
9. Tank GemButton: Active=false, AutoButtonColor=false; ClassLine "Needs the Tank class first". After the click: Gems 780, Pass_ClassKit_Tank false, no local notice (the tap did not reach the button, as A4 says).
10. kitGems 100 → real click on Medic: Moments.Notice "120 more Gems needed"; Gems 100; Pass_ClassKit_Medic false.
11. Classes:
    - ClassCard_Builder BuyButton "EQUIPPED", ClassKitButton "KIT OWNED".
    - Knight BuyButton "4,500g", ClassKitButton "Kit" (kitBegin took the Knight class).
    - Real click on the Scout ClassKitButton: LockerPanel visible, camera Scriptable, WardrobeOffer visible with OfferId "ClassKit_Scout" (on a re-read).
12. BackButton: offer hidden. Real clicks on WardrobeList.Sections.OutfitChip, HeadChip and CapeChip, each followed by its probe:
    - C150RoomOutfit: ok false (controlFailed true). The Builder row reads offerOk false, lineOk false, filled false, line "epic · owned"; the other 7 rows pass. Step 7 bought the Builder Kit.
    - C150RoomHead: {"ok":true,"controlFailed":true,"slot":"Head",… "line":"comes with the champion bundle",… "mainLabel":"champion bundle ›"}.
    - C150RoomCape: the same shape with slot "Cape", ok true.
    - All three were accepted.
13. Real click on StageControls.CloseButton:
    - LockerPanel closed; 0 WardrobeClone. The camera still read Scriptable, with the console line "The execute_luau changed camera type. Resetting from Custom back to Scriptable" (the known execute_luau artifact).
    - C150Unprompted: ok false, count 10. Events: KitGrid and KitsTitle at inputAge 9.88; ClassKitButton_Tank, Medic, Forager, Knight, Scout, Miner, Builder and Brawler, all at inputAge 16.55.
14. kitGemPath {"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}. kitReceipts {"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 prompts=0; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}.
15. check C150: pass false (above).
16. kitEnd {"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":6}. DevKitSale nil; Gems 2765; Pass_ClassKit_Builder false; Mode nil. Play stopped; Edit.

Issues Found (the player's):
#1 [HIGH]: C150 RoomSource fails on the owned Builder row ("epic · owned", no offer), because step 7 bought the Builder Kit before step 12. Fix: make the probe accept an owned row, or reorder step 7 after step 12.
#2 [HIGH]: C150 Hidden fails because Unprompted counted 10 surfaces, each appearing just after a panel was opened by E (inputAge 9.88 and 16.55). Fix: luau-scripter: confirm how inputAge is stamped (does an E through user_keyboard_input count?).
#3 [LOW]: an evidence slip by the player (two numbers mistyped in the first C150Unprompted send), caught and resent verbatim before the check.
#4 [LOW]: the "Builder Kit" toast was not observed (the purchase itself worked); not confirmed absent.
#5 [LOW]: the camera read Scriptable after the real room close; explained by the execute_luau reset line, likely a harness artifact.

WHAT WORKED: the Kit buy by real click (Builder, 220 Gems, 1000 → 780, idempotent second click); the Tank Kit disabled until the class is owned; Medic "120 more Gems needed" with Gems unchanged; KIT OWNED and Kit buttons on the class cards; the Scout Kit button opening the room offer ClassKit_Scout; kitGemPath and kitReceipts pass; Rows, Ledger, Live, Class, GemPath and Reconcile pass; all 8 controls failed as expected.

Console: no [ClassKit] error, no second ProcessReceipt, no purchase prompt; only the camera-reset line.
End state: DevPlayLock nil; profile restored (Gems 2765, DevKitSale nil); 0 WardrobeClone; play stopped, Edit; no strays.
WAITING ON AIDEN: none.
PLAY SESSION STOPPED: yes

---
GAME MASTER DIAGNOSIS AND DECISIONS (2026-11-12):
- Level completed: no is accepted; the quality gate for K2 stays shut on C150 in a real-input run.
- #1 is the Game Master's run order, not a game or probe defect. The room correctly shows an owned outfit as "owned" with no offer; RoomOutfit is meant to prove all 8 Kit paths while none is owned. The spec's own step order (buy the Knight Kit in step 7, probe the room in step 12) fails the same way; the scripter's play run passed because no real buy came before RoomOutfit. The rerun does the room steps (Classes → Scout sheet → room probes → close) before any real buy, then a short second Classes visit for KIT OWNED. Added to buglist R2-K2-STEP9 for the architect's rewrite.
- #2 is a gap in the test probe, not the game.
  - KitProbe stamps input only from UserInputService.InputBegan. MetaUI opens station panels on the client's `prompt.Triggered` (MetaUI:2279), and the MCP's E evidently triggers the prompt without an InputBegan the probe sees. The inputAge equals the time since the Q press before the walk; clicks were seen (the click-opened WardrobeOffer was not counted).
  - Every counted surface is a panel the player opened by E, so prompted. No Kit surface can show live (rows as shipped).
  - Fix → luau-scripter: KitProbe also stamps input on ProximityPromptService.PromptTriggered and PromptButtonHoldBegan (luau-scripter-k2-promptinput.md), then a review and the rerun.
- #4 → read the toast at once in the rerun. #5 → known execute_luau artifact (R2-2a-RUNSHEET); read the camera in a chunk started after the real close.

---
RUN 3 (reordered: room steps before the real buy; KitProbe 25736/4254766813 after review r5; Aiden's "Run it anyway" for this rerun, OpenFront open)

Level completed: yes

GOAL VERIFICATION:
- Win signal: VoxelTest KitMarks = 8 and Check_C150 true.
- Observed (Server, step 17): "KitMarks=8 Check_C150=true".
- check C150 verbatim: {"ok":true,"evidence":"KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Hidden=pass | RoomSource=pass","pass":true,"id":"C150"}
- Lock "k2-player2 1794505804" claimed and cleared; pre-session state fresh.

MOVEMENT AUDIT:
- Real input: character_navigation to the Shop (72, 203, -52) and Classes (-72, 203, 16) stations; E and Q by user_keyboard_input; every click by user_mouse_input with "LocalPlayer.PlayerGui…" paths (Scout ClassKitButton, WardrobeOffer.BackButton, the Outfit, Head and Cape chips, StageControls.CloseButton, the Builder GemButton twice, the Tank and Medic GemButtons).
- Chunk stand-ins: the Shop scroll via CanvasPosition (steps 10, 12, 13); every probe read and clientEvidence call; kitBegin, kitGems, kitGemPath, kitReceipts, check, kitEnd; one camera reset (issue #2).
- No AgentControl fallback, no teleport.
- RenderStepped: 239 frames over 16 s; 1097 over 73.9 s; 668 over 45.2 s; never 0.

PER-STEP (probe answers pasted whole to clientEvidence; each submission answered ok:true):
3. Shop by E. C150Hidden: {"ok":true,"controlFailed":true,"control":{"previewCards":8,"previewChampion":true,"previewTitle":true,"previewClassButtons":8,"sourceAlwaysOutfits":8},"rowsAsShipped":true,"devSale":false,"id":"C150Hidden","real":{"cards":0,"kitsTitle":false,"classButtonsFound":8,"roomOpen":true,"cardsFound":8,"classButtons":0,"unprompted":0,"champion":false,"kitGrid":false,"roomLocked":{"Cape":0,"Outfit":0,"Title":0,"Head":0}}}
4. Classes by E. C150HiddenClasses: the same shape (kitGrid false, classButtons 0). It was submitted twice: the first paste reordered two fields, the second was verbatim, and the check passed on it.
5. kitBegin {"ok":true,"gems":1000}; DevKitSale true.
6. Classes by E: all 8 ClassKitButtons visible, reading "Kit". Real click on Scout → LockerPanel visible, camera Scriptable, WardrobeOffer visible, OfferId "ClassKit_Scout".
7. BackButton, then the chip clicks:
   - C150RoomOutfit: ok true, controlFailed true, devSale true, fromClasses {"landed":true,"offerId":"ClassKit_Scout","returnedTo":"ClassesPanel","openedFrom":"Classes","offerSource":"Kit"}. All 8 outfit rows have offerOk, lineOk, filled, offerShown, locked and mainOk true (Builder: "line":"epic · comes with the builder kit","mainLabel":"builder kit ›").
   - C150RoomHead: ok true ("line":"comes with the champion bundle","mainLabel":"champion bundle ›").
   - C150RoomCape: ok true (slot "Cape").
8. Real click on StageControls.CloseButton: LockerPanel closed, 0 WardrobeClone, camera subject the Humanoid, but CameraType read Scriptable. Console: "The execute_luau changed camera type. Resetting from Enum.CameraType.Custom back to Enum.CameraType.Scriptable".
9. Shop by E (after the camera stand-in): KitsTitle visible; Builder GemButton Label "220 Gems"; ClassLine "You own the Builder".
10. Real click on the Builder GemButton: Pass_ClassKit_Builder true, Gems 780, Label OWNED. The "Builder Kit" toast was not found in Moments or elsewhere (two searches).
11. Second click: OWNED, Gems 780.
12. Tank: Active=false, ClassLine "Needs the Tank class first"; after the click Gems 780, Pass_ClassKit_Tank false.
13. kitGems {"ok":true,"gems":100}; real click on Medic → Moments.Notice "120 more Gems needed" (on the re-read); Gems 100; Pass_ClassKit_Medic false.
14. Classes by E: ClassCard_Builder BuyButton "EQUIPPED", ClassKitButton "KIT OWNED".
15. C150Unprompted: {"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}
16. kitGemPath {"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}; kitReceipts {"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 prompts=0; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}
17. check C150: pass (above).
18. kitEnd {"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":8}; DevKitSale nil; Gems 2765; Pass_ClassKit_Builder false. Play stopped; Edit; lock cleared.

Issues Found (the player's):
#1 [LOW]: the "Builder Kit" toast was not seen after the real buy (Moments searched for "Kit", "Builder", "Toast", "Notice" right after the click). The buy worked. The Medic notice did show on a re-read, so a shorter-lived toast is possible.
#2 [MEDIUM]: the Shop prompt did not fire after the real room close while the camera read Scriptable (two E presses); after the camera was set to Custom in a task.delay, E worked at once. Likely the execute_luau camera artifact; not told apart from a game cause.
Console: no [ClassKit] error, no second ProcessReceipt, no purchase prompt; only the camera-reset line.
End state: DevPlayLock nil; profile restored; 0 WardrobeClone; no strays; Edit.
WAITING ON AIDEN: none.
PLAY SESSION STOPPED: yes

---
GAME MASTER VERIFICATION AND DECISIONS (run 3, 2026-11-12, Edit):
- Studio after the run: 144 scripts, 0 TextBox, no strays (TestCall, AgentHelpers, WardrobeClone, VW_ outside MaterialService), DevPlayLock nil. KitProbe 25736/4254766813, MetaUI 92452/2271069515, Theme 74025/1713140608, StatsService 40407/1721791440; VoxelTest attributes WardrobeUi99 only.
- DECISION: Level completed: yes is accepted. C150 is 8 of 8 by real input with every control failing first, and the probe answers were sent untouched. K2's quality gate is met: reviewer PASS (r5), mirror-gate PASS, playtester PASS, computer-player Level completed: yes, no CRITICAL or HIGH open from K2.
- #2: the console line shows the cause. A read chunk was in flight across the real close, and execute_luau restored the Scriptable camera it had seen; with the camera on the room stage, no station prompt is on screen. 2a proved the real close restores Custom within 0.8 s when no chunk spans it (computer-player-2a-rerun.md step 12), and C133's Close mark passed all four exits today. So this is the known artifact (R2-2a-RUNSHEET: no chunk across a real close), not a game defect.
- #1: not seen in two real-input runs, so it becomes MEDIUM R2-K2-TOAST. A luau-scripter check of the Rewards data.classKit toast path (lifetime and text) is due before K3 puts a Kit on sale.
