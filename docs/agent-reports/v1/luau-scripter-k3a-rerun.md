<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids report files). 2026-11-13. Condensed; evidence strings verbatim. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3a, C150 rerun after the R2-K3-TITLELOCK fix and the K3b rehearsal, 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); re-listed, same id, no Team Create drop
Architecture: roblox-architect-class-kits-k3.md (Check C150, Build Order K3a step 5, walkthrough Part 1) + game-master-class-kits-amendments.md "K3 corrections" 1-5; method from luau-scripter-k3a-play.md
Mode: checks only. No script edits, no save, no publish, no commit.

RESULT:
- C150 PASSES 8 of 8. The title-lock fix is proven at runtime: C150ShelfSale reads "Title 9 shown 8 locked", kitJudge pass true, Proof "8 true". R2-K3-TITLELOCK can close.
- The rehearsal with both switches on is green for everything on the sheet: C133 13/13, C94, C97, C100, C101, C125 Cards, C130 8/8. The C53 panels half and C57Cards were sent and accepted.
- Switches off: C133 13/13 again. C130 did not run: the display went to sleep at about 00:42:45 (ISSUES #2).
- End state: publish-safe, profile at the baseline, every hash unchanged.

PC CHECK: 00:23:04 UTC foreground RobloxStudioBeta pid 10756 "VoxelWars - Roblox Studio"; no deadlock, project8 or Bodycam; RobloxPlayerBeta pid 2132 MainWindowHandle 0; no LogonUI; idle 3444 s; visible windows ApplicationFrameHost, chrome, claude, Discord, opera, RobloxStudioBeta, steamwebhelper, SystemSettings, TextInputHost, WindowsTerminal (no game). 00:42:56 UTC: same; idle 1096 s (last OS input about 00:24:40 UTC; this run sends no OS input). No power setting touched; the display was not woken.
SESSION: lock "k3a-rerun 1794529425" claimed 00:23:46 UTC; play about 00:23:55 to 00:48:30; lock cleared 00:48:41. Session-only ReplicatedStorage.TestCall (forwards clientEvidence and kitJudge) destroyed before stop. kitBegin once. Baseline as luau-scripter-k3a-play.md (AccountLevel 5, HubGold 38982, Gems 2765, Xp 1706, Builder; Cos_ and Pass_ as there).
RENDERSTEPPED: 31 from 00:23:46 through about 00:39 (C101Idle 29.75 / 30.25 fps); 0 from about 00:42:45 (00:44:22, 00:46:16, 00:47:09, 00:48:01; Heartbeat 60).

A. C150 (frames on)
1. Start: `loaded 0.0 s ProfileLoaded=true os.time 1794529480 ClassKit_Buy=RemoteEvent DevKitSale=nil DevBundleSale=nil`; metaPing `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`; console the three ready lines.
2. Shelf C150ShelfShipped (6.1 s): mode "off"; everything hidden; room Cape [Cape_Starter], Title [Title_Starter], nothing locked; unprompted 0. kitJudge: `{"ok":true,"controlFailed":true,"id":"C150ShelfShipped","mode":"off","pass":true,"evidence":"mode off; cards 0 of 8 shown as the oracle; champion false (label 199, price nil); room Outfit 0 shown 0 locked, Head 0 shown 0 locked, Cape 1 shown 0 locked, Title 1 shown 0 locked; unprompted 0; controls applicable [preview,sourceAlways], differ [preview,sourceAlways]"}`
3. kitBegin: `{"ok":true,"devBundleSale":true,"pinned":false,"gems":1000,"eligibleBy":"starter"}`.
4. C150RoomOutfit (4.3 s): ok, controlFailed, control {"rule":"Release1","outfitCards":0}, devSale true, inIndex 0, productOnly 20, fromClasses landed (ClassKit_Scout, returnedTo ClassesPanel); all 8 outfits card, locked, lineOk, mainOk, main, offerShown, filled, offerOk true, gemButton "220 gems".
5. C150RoomHead (1.3 s): `{"ok":true,"controlFailed":true,"slot":"Head","id":"C150RoomHead","control":{"rule":"Release1","cards":0},"real":{"shownOk":true,"shown":true,"onOffer":true,"line":"comes with the champion bundle","owned":false,"lineOk":true,"lineRuleShown":true,"roomOpen":true,"mainOk":true,"mainLabel":"champion bundle ›"}}`; C150RoomCape (1.4 s) the same with slot "Cape".
6. Shelf C150ShelfSale (6.3 s, RenderStepped 31): probePrice 160; mode "on"; all 8 cards, kitsTitle, kitGrid, champion, all 8 classButtons true; championLabel "160"; unprompted 0; room `"Cape":{"shown":["Cape_Champion","Cape_Starter"],"locked":["Cape_Champion"]},"Outfit":{8 shown, the same 8 locked},"Title":{"shown":["Title_Bulwark","Title_Hedgewalker","Title_Lamplighter","Title_Lifeline","Title_Scrapper","Title_SiteBoss","Title_Squire","Title_Starter","Title_Trailblazer"],"locked":["Title_Bulwark","Title_Hedgewalker","Title_Lamplighter","Title_Lifeline","Title_Scrapper","Title_SiteBoss","Title_Squire","Title_Trailblazer"]},"Head":{"shown":["Head_ChampionHat"],"locked":["Head_ChampionHat"]}`.
   kitJudge: `{"ok":true,"controlFailed":true,"id":"C150ShelfSale","mode":"on","pass":true,"evidence":"mode on; cards 8 of 8 shown as the oracle; champion true (label 160, price 160); room Outfit 8 shown 8 locked, Head 1 shown 1 locked, Cape 2 shown 1 locked, Title 9 shown 8 locked; unprompted 0; controls applicable [release1,priceHeld], differ [release1,priceHeld]"}`
7. C150Unprompted: `{"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}`
8. kitGemPath (0.1 s): `{"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: disabled on a stand-in row; junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}`
9. kitReceipts (0.8 s): `{"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 promptedId=3730470072 prompts=1 of 1; switch off disabled, on none; Kits disabled 8/8; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}`
10. check C150: `{"ok":true,"evidence":"KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=pass | RoomSource=pass","pass":true,"id":"C150"}`; Proof "8 true".
11. kitEnd: `{"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":8}`.

B. K3b REHEARSAL (Client RenderStepped 31). metaGrant { snapshot = true } `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706}`; DevKitSale and DevBundleSale true at 00:29:02 (eligible by Starter).
- C133 (RoomOn): every reading ok and accepted (Off 2.5 s, Open 1.6, Trail 3.0, Turn 5.6, TryOn 13.8, KitOnly 7.4, Wear 5.4, Parity 1.5, Phone 3.0); CloseArm armed; t133Exits `{"ok":true,"steps":{"q":true,"respawned":true,"backInHub":true,"match":true},"exits":3}`; C133Close reasons button, close, match (swapped), died, control {"droppedAfter":true,"stageKept":true}; check C133 `{"ok":true,"evidence":"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass","pass":true,"id":"C133"}`; t133End clones 0, restored true.
- RoomOff: C94Client (16.3 s) fails [] (iconsAfterReopen 7, iconsAfterClose 0, cutscene true); C97Client (13.8 s) fails [] (longest 44 cards 0.25 s); C100Client (5.7 s) done; C53 panels half (40.6 s) every panel liveAfter 0, rigsAfter 0 (peakLive Locker 7, Index 16, Shop 3), accepted; C57Cards `{"cards":{"Frame_Iron":"d8d8d8","Frame_Oak":"a8743f","Frame_Diamond":"5ae6e6","Frame_Ember":"ff7a2e"},"id":"C57Cards"}` accepted.
- C94 HUD clicks: real clicks on the 7 HUD openers and each TitleBar.CloseButton; C94Clicks rows 22, fails []. No Robux button clicked.
- C125: t125Begin { final = true } Rows "pieces=23 standIns=0 final=true copied=23 indexAll=44 …failed=[]"; t125Tally Cards `{"pass":true,"evidence":"cards=8 worstMs=0.297 controlFailed=true knightClip=Class_Knight_Card clipControl=Class_Knight/true locker=0 closedRigs=0 failed=[]"}`; t125End ok.
- C130 (switches on): real clicks LockerButton, HeadTab, HeadSections.HatChip (#3), ItemCard_Head_Beanie, CapeTab, ItemCard_Cape_Red; C130Client wear mounted 7, rollback offDiff 0, serverOnly serverStorage 0; C130Worn head Head_Beanie and cape Cape_Red worn with models, bots kit 4 worn 4; check C130 `{"ok":true,"evidence":"KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass","pass":true,"id":"C130"}`; t130End restored Head_Crown and Cape "".
- C101: C101Client (8.9 s) fails [] (tweens 1, binds 208, gui 4864 before = after); C101Idle fails [] (29.75 / 30.25 fps).
- Training: Enter, C94Menus (6.7 s) fails [] cells 6 shopOpened true, Leave.
- check C94 `{"ok":true,"evidence":"C94Clicks clean | C94Client clean | C94Menus clean","pass":true,"id":"C94"}`; check C97 `… "C97Client clean","pass":true …`; check C100 `… "C100Client clean","pass":true …`; check C101 `… "C101Client clean | C101Idle clean","pass":true …`; check C53 `… "no client evidence: run CutsceneProbe.Run:Invoke(\"C53Hotbar\"), then clientEvidence","pass":false …` and check C57 `… "no client evidence: run CutsceneProbe.Run:Invoke(\"C57\"), then clientEvidence","pass":false …` (their match halves, #4).
- Cleared both switches; metaGrant { restore = true } `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true}`.
- Switches off: C133 13/13 again (check C133 the same string, pass true; t133End restored). C130: needs frames (the real LockerButton click timed out at 00:42:5x; RenderStepped 0 until the 5-minute limit at 00:48:01); t130End `{"ok":true,"restored":{"Cape":"","Head":"Head_Crown"},"marks":0,"probesLeft":0}`.

LOGS: no error lines. Server the three ready lines only; no [ClassKit], StoreService, ReceiptService, MetaUI, KitProbe or KitHarness line; no second ProcessReceipt. Client: 3 × "[KitAssets] no Wearables template Head_Beanie" (expected), 5 × "The execute_luau changed camera type. Resetting…" (#1). No real purchase prompt; no Robux button clicked.

SCRIPTS CREATED/MODIFIED: none. REMOTES: none. INSTANCES CREATED: ReplicatedStorage.TestCall (play server only, destroyed); DevPlayLock claimed and cleared.

VERIFICATION:
- [x] Hashes before (00:23) and after (00:48) identical: Wardrobe 56595/3203633868, MetaConfig 113696/1910526095, ClassKits 4540/1569207499, StoreService 6501/1796087618, MetaUI 94617/317919905, WardrobeProbe 49186/1101680677, KitProbe 33203/2939199446, KitHarness 102420/2339749719, Theme 74025/1713140608, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, StatsService 40407/1721791440, UIKit 88782/3233901202; 144 scripts.
- [x] Rows as shipped before and after.
- [x] Profile at the baseline (wallet, level, Xp, class, every Pass_* and Cos_*).
- [x] Play stopped, Edit; DevPlayLock nil; no TestCall, AgentHelpers, WardrobeClone or VW_KitProbeScratch; VoxelTest attributes WardrobeUi99 only; no Dev* attribute.
- [ ] Owned.Cosmetics not read back: t133Begin and t130Begin grant Head_Beanie, Cape_Red, Title_Rookie, Frame_Oak, Kill_Bonk and Trail_Leaves and never take them back (every earlier C133/C130 run does the same).
- [ ] C130 with the switches off: not run (display asleep).

ISSUES (no game defect found):
#1 [LOW, test fix] The execute_luau camera guard leaves the hub camera Scriptable after C133Close; a 0.6 s task.delay hand-back was itself reverted; a 4 s delay held (Custom from 00:35:23). The UI-only readings that ran meanwhile came back clean. Run-sheet fix: after every chunk that ends a room it started with open, a Client chunk `if workspace.CurrentCamera.CameraType ~= Enum.CameraType.Custom then task.delay(4, function() workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end) end`, then a Server chunk `task.wait(7)`, then read Custom in a fresh Client chunk.
#2 [MEDIUM, K3b blocker pending frames] C130 with the switches off not run. Fix: about 3 minutes with the display awake: RoomOff; t130Begin; real clicks LockerButton, Body.Tabs.HeadTab, Body.HeadSections.HatChip, ItemGrid.ItemCard_Head_Beanie, Body.Tabs.CapeTab, ItemGrid.ItemCard_Cape_Red; C130Client; TitleBar.CloseButton; C130ArrowArm; t130Arrow; C130ArrowRead; C130Worn; t130Server; t130Tally; check C130; t130End; RoomOn.
#3 [LOW, test fix] The play run's C130 sheet missed the HatChip click (HeadTab opens the legacy Locker on Skin; MetaConfig LockerTabs Head Sections {Skin, Hair, Eyes, Head}).
#4 [LOW, test logistics] check C53 and check C57 still want their match halves (C53Hotbar, C53Shop in Bed Wars; C57 frameFeed); no switch reaches them.

PLAY SESSION STOPPED: yes
WAITING ON AIDEN: none new (#2 needs about 3 minutes of play with the display awake; not a gate)
TOTAL: 0 scripts (checks only)
READY FOR REVIEW

---
GAME MASTER VERIFICATION AND DECISION (2026-11-13, Edit, after the run):
- Verified: not running; 144 scripts; the 13 hashes unchanged; DevPlayLock nil; no AgentHelpers, TestCall, WardrobeClone or VW_KitProbeScratch; VoxelTest attributes WardrobeUi99 only.
- The unchecked Owned.Cosmetics item affects the Studio profile only: StatsService saves to Config.StudioDataStoreName ("VoxelWarsStats_Studio_v1") whenever Config.IsStudio (StatsService:652; Config:74-77), never to the live "VoxelWarsStats_v1".
- DECISION: accepted. C150 8 of 8 proves the R2-K3-TITLELOCK fix in play. The rehearsal is green except C130 with the switches off (needs frames) and the C53/C57 match halves, which the switches never reach: they stay with R2-K3-REHEARSAL and fold into the next session with the display awake. #1 is recorded in the studio-play-stills memory (4 s, not 0.6 s); #3 is on the C130 sheet above.
