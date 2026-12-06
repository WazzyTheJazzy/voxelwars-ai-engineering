<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; evidence strings verbatim. Ran on Aiden's "Yes, run it" (K3a play session). -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3a, Build Order K3a step 5: play run plus the K3b rehearsal, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); re-listed first, same id, no Team Create drop
Architecture: roblox-architect-class-kits-k3.md (Check C150, Check C151, Build Order K3a step 5, walkthrough Part 1) + game-master-class-kits-amendments.md "K3 corrections" 1-4
Mode: checks only. No script edits, no save, no publish, no commit.

RESULT: PARTIAL.
- C150 reached KitMarks 7 of 8 with controls 8/8 failed as expected. Shelf FAILS on C150ShelfSale with "Title locked []": a real defect, not a probe fault (ISSUES #1). C31, C46 and C47 PASS; they ran inside kitBegin's window with both DevKitSale and DevBundleSale on, so they also count as the server part of the rehearsal.
- Not run: C130, C133 and the client half of the K3b rehearsal. Aiden's display went to sleep about 2 minutes after the sale-state reading (RenderStepped 0/1 s, Heartbeat 60, PC idle past the 900 s AC display timeout, not locked). Every frame-free check was done, then about 10 minutes passed with no input, then clean-up and stop.
- End state: profile back at the snapshot, publish-safe, every hash unchanged.

PC CHECK:
- 23:37:46 UTC: foreground RobloxStudioBeta "VoxelWars - Roblox Studio"; no deadlock, project8 or Bodycam; RobloxPlayerBeta pid 2132 MainWindowHandle 0; PC idle 727 s.
- 23:44:21 UTC: same foreground, idle 1122 s, no LogonUI. 23:54:01 UTC: idle 1701 s.
- powercfg VIDEOIDLE: AC 0x384 (900 s), DC 0x258 (read only).
- Client RenderStepped 31/1 s at play start (viewport 1651x1153, camera Custom); 0/1 s at about 23:44 and at 23:45:57 (Heartbeat 60).

SESSION: one play session, lock "k3a-play 1794526685" claimed 23:38:05 UTC, play 23:38:24 to about 23:54:30, lock cleared in Edit after the stop. Session-only ReplicatedStorage.TestCall (forwarding clientEvidence and kitJudge only) created at start, destroyed before stop.
Baseline: AccountLevel 5, HubGold 38982, Gems 2765, EquippedClass Builder, Xp 1706; Cos_ Head_Crown, Cape "", Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, NameColor "", Skin_Default, Hair_CurlyBlack, Eyes_Green; Pass_VIP, Pass_Gold2x, Pass_Starter true; every Pass_ClassKit_* and Pass_Bundle_Champion false; DevKitSale and DevBundleSale nil.

A. ORDINARY CHECKS (every clientEvidence answered {"ok":true,"id":"<id>"})
1. Start: `loaded 0.0 s ProfileLoaded=true os.time 1794526704 ClassKit_Buy=RemoteEvent DevKitSale=nil DevBundleSale=nil`; metaPing `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`; console the three ready lines only.
2. Shelf C150ShelfShipped (no switch), 6.1 s: mode "off"; state {bundleOnSale false, kitsGemOnSale 0, devBundleSale false, bundleOn false, devSale false, preview false}; real cards all false, kitsTitle false, kitGrid false, champion false, classButtons all false (8 found); room Cape shown [Cape_Starter], Title shown [Title_Starter], Outfit and Head empty, nothing locked; unprompted 0; championLabel "199".
   kitJudge: `{"ok":true,"controlFailed":true,"id":"C150ShelfShipped","mode":"off","pass":true,"evidence":"mode off; cards 0 of 8 shown as the oracle; champion false (label 199, price nil); room Outfit 0 shown 0 locked, Head 0 shown 0 locked, Cape 1 shown 0 locked, Title 1 shown 0 locked; unprompted 0; controls applicable [preview,sourceAlways], differ [preview,sourceAlways]"}`
3. kitBegin: `{"ok":true,"devBundleSale":true,"pinned":false,"gems":1000,"eligibleBy":"starter"}`; DevKitSale true, DevBundleSale true, Gems 1000, AccountLevel 5; Pass_ClassKit_Knight, Builder, Scout and Pass_Bundle_Champion false.
4. Room probes (camera Custom after; no panel visible):
   - C150RoomOutfit (4.4 s): ok true, controlFailed true, control {"rule":"Release1","outfitCards":0}, devSale true, fromClasses {"landed":true,"offerId":"ClassKit_Scout","returnedTo":"ClassesPanel","openedFrom":"Classes","offerSource":"Kit"}, inIndex 0, productOnly 20; all 8 outfit entries offerOk, lineOk, filled, card, offerShown, locked, mainOk and main true, gemButton "220 gems" (e.g. `"line":"epic · comes with the knight kit","mainLabel":"knight kit ›","offerId":"ClassKit_Knight"`).
   - C150RoomHead (1.3 s): `{"ok":true,"controlFailed":true,"slot":"Head","id":"C150RoomHead","control":{"rule":"Release1","cards":0},"real":{"shownOk":true,"shown":true,"onOffer":true,"line":"comes with the champion bundle","owned":false,"lineOk":true,"lineRuleShown":true,"roomOpen":true,"mainOk":true,"mainLabel":"champion bundle ›"}}`
   - C150RoomCape (1.4 s): the same shape with slot "Cape", shown true, onOffer true, shownOk true.
5. Shelf C150ShelfSale (both switches on, eligible by Starter), 6.4 s: probePrice 160; mode "on"; state {bundleOnSale false, kitsGemOnSale 0, devBundleSale true, bundleOn true, devSale true}; real cards all 8 true, kitsTitle true, kitGrid true, champion true, championLabel "160", classButtons all 8 true; room Outfit 8 shown 8 locked; Head shown [Head_ChampionHat] locked [Head_ChampionHat]; Cape shown [Cape_Champion, Cape_Starter] locked [Cape_Champion]; **Title shown [Title_Bulwark, Title_Hedgewalker, Title_Lamplighter, Title_Lifeline, Title_Scrapper, Title_SiteBoss, Title_Squire, Title_Starter, Title_Trailblazer] locked []**; unprompted 0.
   kitJudge: `{"ok":true,"controlFailed":true,"id":"C150ShelfSale","mode":"on","pass":false,"evidence":"mode on; cards 8 of 8 shown as the oracle; champion true (label 160, price 160); room Outfit 8 shown 8 locked, Head 1 shown 1 locked, Cape 2 shown 1 locked, Title 9 shown 8 locked; unprompted 0; controls applicable [release1,priceHeld], differ [release1,priceHeld]; failed=[Title locked []]"}`
6. C150Unprompted (frame-free): `{"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}`
7. kitGemPath (0.1 s): `{"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: disabled on a stand-in row; junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}`; Mode nil, Gems 780, Pass_ClassKit_Knight true.
8. kitReceipts (0.8 s): `{"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 promptedId=3730470072 prompts=1 of 1; switch off disabled, on none; Kits disabled 8/8; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}`; Pass_Bundle_Champion true, Gems 1280. No Roblox purchase window.
9. check C150: `{"ok":true,"evidence":"KitMarks 7 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=FAIL config: 6 records x 4 switch states, 720 comparisons, 0 disagree; controls disagree: no eligibility 4, SourceAlways 188, Release1 172; control failed as expected | client: C150ShelfShipped mode off; … || C150ShelfSale mode on; cards 8 of 8 shown as the oracle; champion true (label 160, price 160); room Outfit 8 shown 8 locked, Head 1 shown 1 locked, Cape 2 shown 1 locked, Title 9 shown 8 locked; unprompted 0; controls applicable [release1,priceHeld], differ [release1,priceHeld]; failed=[Title locked []] || C150Unprompted sent; control failed as expected; failed=[C150ShelfSale: …] | RoomSource=pass","pass":false,"id":"C150"}`; Proof "7 false".
10. check C31: `{"ok":true,"evidence":"first=PurchaseGranted second=PurchaseGranted Gems +100 ledger=true","pass":true,"id":"C31"}`
11. check C46: `{"ok":true,"evidence":"ledger granted/already/granted live +100 race +200 prompts=0 wasOwned=true failed=[]","pass":true,"id":"C46"}`
12. check C47: `{"ok":true,"evidence":"temporary rows=6 prompts on them=0 control prompts=1 failed=[]","pass":true,"id":"C47"}` (the control prompt is the stand-in)
13. kitEnd: `{"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":7}`; DevKitSale and DevBundleSale nil; every Pass_* and Cos_* equals the baseline (re-read 23:54:26).
14. C130 and C133 (switches off): NOT RUN, pending frames. Two real clicks on HubHud.LeftGrid.LockerButton returned "Request timed out"; nothing opened (no panel visible, camera Custom); RenderStepped then read 0.

B. K3b REHEARSAL
- List: required C53 (panels half: CutsceneProbe "C53" under RoomOff; see #4), C94 (C94Client, C94LogStart + real HUD clicks + C94Clicks, C94Menus in Training), C97 (C97Client), C100 (C100Client), C130 (C130Client, Locker on Cape), C133 (WardrobeProbe). Added by the grep: C57 (C57Cards, Locker Frame tab, RoomOff; the full check also needs the frameFeed match half), C125 (C125Cards: t125Begin { final = true }, C125Cards, t125Tally Cards, t125End). Excluded: C114Gear (the Theme.Polish-off reading), KitProbe (C150/C151 only), WardrobeProbe (C133 only). Outside the grep scope but opening these panels (TrainingProbe): C101 (C101Client, MENU_PANELS) and C83 (runMenuPlan) — worth adding.
- Results: server half with both switches on inside kitBegin's window PASS (C31, C46, C47 and C150's Rows, Ledger, Live, Class, GemPath, Reconcile, RoomSource). C150ShelfSale is the on-sale client reading and found #1. Every client rehearsal check: NOT RUN (display asleep).

LOGS: server the three ready lines; 0 [ClassKit], StoreService or ReceiptService lines; no second ProcessReceipt; 0 warnings. Client: one error "IconRects:15: attempt to index nil with 'WaitForChild'" caused by the scripter's own chunk (it required a nil-parented clone of Shared.IconRects; aborted before changing anything). No Roblox purchase window.

SCRIPTS CREATED: none. SCRIPTS MODIFIED: none. REMOTES: none. INSTANCES CREATED: ReplicatedStorage.TestCall on the play server only, destroyed before stop; DevPlayLock claimed and cleared in Edit.

VERIFICATION:
- [x] Hashes before and after identical (MetaConfig 113696/1910526095, ClassKits 4540/1569207499, StoreService 6501/1796087618, MetaUI 94617/317919905, Wardrobe 56002/1704242837, WardrobeProbe 49186/1101680677, KitProbe 33203/2939199446, KitHarness 102420/2339749719, Theme 74025/1713140608, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, StatsService 40407/1721791440); 144 scripts.
- [x] Rows as shipped before and after (GemEnabled false ×8).
- [x] No Roblox prompt; every prompt to the stand-in.
- [x] Profile back at the snapshot; snapshot key forgotten.
- [x] Play stopped, Edit; DevPlayLock nil; no TestCall, AgentHelpers or WardrobeClone; VoxelTest attributes WardrobeUi99 only; no Dev* attribute in Edit.
- [ ] The rehearsal and C130/C133: not run (display asleep).

ISSUES:
#1 [HIGH] The 8 Kit titles show on the room's Title chip with no Lock, so C150 Shelf fails ("Title locked []").
- Game defect, a K3b blocker; also blocks the computer-player walkthrough Part 1 (step 8 kitJudge, step 17 KitMarks). The probe and the oracle are right.
- Location: Controllers.Wardrobe renderCards `mountIcon(icon, row, …)` then `setVisible(find(icon, "Lock"), not owned)` (mirror :643-645); Controllers.UIKit showIcon (mirror :489-497) sets the Icon label Visible false for a key with no Theme.Icons row, IconFallback, IconRects cell or IconMarks mark; HubPanels.Templates.WardrobeCard's Lock is an ImageLabel inside Icon (ItemCard nests the same way).
- Expected 9 shown, 8 locked (Title_Scrapper, SiteBoss, Lamplighter, Trailblazer, Squire, Hedgewalker, Lifeline, Bulwark are not owned). Actual 9 shown, 0 locked.
- None of the 18 product-only ids has a 2D icon source (0 hits in Theme Icons, IconFallback, IconMarks and IconRects for the Kit titles, Cos_Head_ChampionHat, Cos_Cape_Champion or the 8 outfits). Outfits, hat and cape keep their Lock because Icon3D mounts their 3D templates; titles are not a KIT_SLOT.
- Impact: after the K3b flip a player sees 8 unowned titles as blank, lock-less cards. No player sees it in K3a (rows off).
- Fix (a, root): R2-C52 content — a 2D icon source per Cos_Title_<Kit title> (a verified Theme.Icons id or an IconRects cell; a Theme.IconMarks text mark as a stopgap). Fix (b, code guard) in Wardrobe renderCards:
  ```
  		local icon = card:FindFirstChild("Icon")
  		mountIcon(icon, row, current ~= nil and current.Id == row.Id)
  		if not owned and icon and icon:IsA("GuiObject") and not icon.Visible then
  			icon.Visible = true -- no art for this key yet: the tile still carries the Lock
  		end
  		setVisible(find(icon, "Lock"), not owned)
  ```
  Then rerun C150 in play: expect "Title 9 shown 8 locked" and KitMarks 8 of 8.
#2 [MEDIUM] The rehearsal and Part A's C130 and C133 did not run (display asleep). Test logistics; blocks K3b ("the K3a rehearsal is green"). Rerun sheet:
  1. PC check; DevPlayLock "k3a-rehearsal <t>"; Play; TestCall bridge; RenderStepped > 0.
  2. Server: metaGrant { snapshot = true }, then DevKitSale and DevBundleSale true on the Player (the baseline owns no Kit or bundle and is eligible by Starter, so this is the full on-sale state without kitBegin).
  3. RoomOn: C133 (t133Begin … t133End).
  4. RoomOff: C94Client, C97Client, C100Client, C53 (panels) and C57Cards; then C94LogStart, the 7 HUD openers and their close buttons by user_mouse_input, and C94Clicks; t125Begin { final = true }, C125Cards, t125Tally (Cards), t125End; C130: t130Begin, the Locker with real HeadTab, ItemCard_Head_Beanie, CapeTab and ItemCard_Cape_Red, C130Client, Close, C130ArrowArm, t130Arrow, C130ArrowRead, C130Worn, t130Server, t130Tally, check C130, t130End. Then RoomOn.
  5. Training: C94Menus. Then check C94, C97, C100 (and C101 if added).
  6. Clear both switches; metaGrant { restore = true }.
  7. Switches off: C130 and C133 again, plus C150 after the #1 fix (kitBegin once, Unprompted read before any code-driven Shop open).
#3 [LOW] While hidden, the Champion row's BuyButton reads "199" (PreviewRobux) after KitProbe's ShopPreview control; with the switch on it read 160 = probePrice before showing. Test note, no player impact.
#4 [LOW] The run sheet's "C53 (shop half)" should read the panels half (CutsceneProbe "C53", RoomOff); C53Shop is the in-match ItemShop. check C53 needs all three halves.

WAITING ON AIDEN (as the scripter proposed): the rehearsal needs one session of about 35 minutes with Studio in front and the display awake; it can fold into ask 45.
TOTAL: 0 scripts, 0 lines (checks only)
PLAY SESSION STOPPED: yes
READY FOR REVIEW

---
GAME MASTER VERIFICATION AND DECISION (2026-11-13 00:0x UTC, Edit):
- Verified: not running; 144 scripts; the 12 hashes unchanged; DevPlayLock nil; no AgentHelpers, TestCall or WardrobeClone; VoxelTest attributes WardrobeUi99 only.
- #1 confirmed in the mirror: Wardrobe.luau:643-645 mounts the icon, then sets the Lock inside it; UIKit showIcon ends `target.Visible = false` when no art or mark exists. Recorded as R2-K3-TITLELOCK (HIGH). Fix (b) goes to luau-scripter now; (a) stays with R2-C52.
- #2 recorded as R2-K3-REHEARSAL (MEDIUM). The scripter's suggestion that Aiden lengthen the display timeout is not taken up: changing his power settings is not the Game Master's to do or to ask for; the rerun waits for a session with Aiden at the PC.
- #4 recorded as K3 correction 5 in game-master-class-kits-amendments.md.
- DECISION: rework — fix #1, review, then rerun C150 and the rehearsal.
