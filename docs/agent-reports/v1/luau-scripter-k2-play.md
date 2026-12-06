<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; evidence strings verbatim. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2, play run, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Architecture: roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A1-A4) + architecture-wardrobe.md
Mode: checks only (play run): no script edits, no save, no publish, no commit.

RESULT: C150 reached KitMarks 8 of 8 with "controls=8/8 failed as expected"; C31, C46, C47 and C133 13/13 pass; the review round 1 #1 repro and its regression pass by real clicks. KitProbe's answers carry the wrong evidence id, so the harness refused them until they were re-tagged in transport (ISSUES #1). Everything was restored and play is stopped.

PC CHECK (11:39:39 EST): foreground the Claude app; no deadlock or project8 process; RobloxPlayerBeta MainWindowHandle 0. Client RenderStepped 31/s before each frame-dependent step (one read 15/s, none 0).
SESSION: one play session, about 11:40:38 to 11:51 EST. DevPlayLock "k2-play 1794501638" claimed and cleared. The session-only ReplicatedStorage.TestCall (clientEvidence) was destroyed before stop. metaGrant baseline: HubGold 38982, Gems 2765, Xp 1706, AccountLevel 5, EquippedClass Builder; Cos_* Head_Crown, Cape "", Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, NameColor "", Skin_Default, Hair_CurlyBlack, Eyes_Green; passes VIP, Gold2x, Starter true; every Pass_ClassKit_* and Pass_Bundle_Champion false. (A snapshot taken at the start was restored at once so kitBegin could take its own; kitEnd restored to that one.)

SCRIPTS MODIFIED: none. Hashes before and after: Theme 74025/1713140608, MetaUI 92452/2271069515, MetaConfig 113701/1244387289, Rewards 50417/3295405079, KitProbe 24376/752794633, KitHarness 55856/1972860636, StatsService 40407/1721791440; 144 scripts.
REMOTES: no new remote. ClassKit_Buy was reached through the harness's `_TestBuy` (kitGemPath); Store_PromptProduct prompts=0; the Gems buttons were not clicked.

RUN 1: the K2 run sheet
- Start: `loaded 2.2 s ProfileLoaded=true os.time 1794501662`; metaPing `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`.
- KitProbe Hidden (rows as shipped, DevKitSale nil): `{"ok":true,"controlFailed":true,"control":{"previewCards":8,"previewChampion":true,"previewTitle":true,"previewClassButtons":8,"sourceAlwaysOutfits":8},"rowsAsShipped":true,"devSale":false,"id":"Hidden","real":{"cards":0,"kitsTitle":false,"classButtonsFound":8,"roomOpen":true,"cardsFound":8,"classButtons":0,"unprompted":0,"champion":false,"kitGrid":false,"roomLocked":{"Cape":0,"Outfit":0,"Title":0,"Head":0}}}`
  - First send refused: `{"ok":false,"error":"not this check's evidence"}` (ISSUES #1).
  - After the transport re-tag: `C150Hidden <- Hidden ok=true | {"ok":true,"id":"C150Hidden"}` (the stored copy is a second Hidden run).
- Unprompted: `{"ok":true,"controlFailed":true,"control":{"counted":1},"id":"Unprompted","real":{"watched":12,"count":0,"events":[]}}` → `{"ok":true,"id":"C150Unprompted"}`.
- C150HiddenClasses: not sent (the Hidden reading already opens the Classes panel; the harness treats it as optional).
- kitBegin: `{"ok":true,"gems":1000}`; DevKitSale=true, Gems=1000.
- C150RoomOutfit: `{"ok":true,"controlFailed":true,"control":{"rule":"Release1","outfitCards":0},"id":"RoomOutfit","devSale":true,"real":{"fromClasses":{"landed":true,"offerId":"ClassKit_Scout","returnedTo":"ClassesPanel","openedFrom":"Classes","offerSource":"Kit"},"inIndex":0,"roomOpen":true,"outfits":[…8 entries…],"productOnly":20}}` → `{"ok":true,"id":"C150RoomOutfit"}`.
  - All 8 outfit entries (Brawler … Tank) have card, locked, lineOk, main, mainOk, offerShown, filled and offerOk true, and gemButton "220 gems".
  - Example: `"line":"epic · comes with the knight kit","mainLabel":"knight kit ›","offerSource":"Kit","offerId":"ClassKit_Knight"`.
- C150RoomHead: `{"ok":true,"controlFailed":true,"slot":"Head","id":"RoomHead","control":{"rule":"Release1","cards":0},"real":{"shownOk":true,"shown":false,"onOffer":false,"line":"comes with the champion bundle","owned":false,"lineOk":true,"lineRuleShown":true,"roomOpen":true,"mainOk":true,"mainLabel":"champion bundle ›"}}` → ok.
- C150RoomCape: the same shape with slot "Cape" → ok.
- kitGemPath (after runs 2 and 3, Gems back to 1000): `{"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}`.
- kitReceipts: `{"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 prompts=0; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}`.
  - Under A4 only the Champion Bundle has a receipt, so 1/1, not the spec's 9/9 (ISSUES #2).
  - Afterwards Pass_Bundle_Champion and Pass_ClassKit_Knight were true; Mode nil.
- check C150: `pass=true KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Hidden=pass | RoomSource=pass`. KitMarks=8, Check_C150=true.
- check C31: `pass=true first=PurchaseGranted second=PurchaseGranted Gems +100 ledger=true`.
- check C46: `pass=true ledger granted/already/granted live +100 race +200 prompts=0 wasOwned=true failed=[]`.
- check C47: `pass=true temporary rows=6 prompts on them=0 control prompts=1 failed=[]` (the control prompt is the harness's stand-in, not a Roblox prompt).

RUN 2: review round 1 #1 repro (kitBegin, DevKitSale on; real clicks through user_mouse_input on the GUI paths; the Shop canvas scrolled to each card first)
- kitGems `{"ok":true,"gems":100}`. HubHud ShopButton → Shop. KitCard_Knight showed TryButton "Try on", GemButton "220 Gems", ClassLine "Includes the Knight class".
- KitCard_Knight.TryButton → `room Open offer {"source":"Kit","key":"ClassKit_Knight"}; sheet visible true OfferSource Kit OfferId ClassKit_Knight OpenedFrom Shop; OfferName 'Knight Kit' OfferLine 'Includes the Knight class'; Gem '220 Gems' visible true; AltLink visible true 'Get Gems'`.
- AltLink → `room Closed; Shop visible true; canvas y 155; GemsTitle 50 px below the scroll top (in view true); sheet visible false; camera Custom`.
- KitCard_Medic.TryButton → `room Open offer {"source":"Kit","key":"ClassKit_Medic"}; … OfferId ClassKit_Medic OpenedFrom Shop; AltLink 'Get Gems'`.
- WardrobeOffer.BackButton, then StageControls.CloseButton → `room Closed; Shop visible true; Locker visible false; sheet visible false; camera Custom`.
- ShopPanel.TitleBar.CloseButton → `1.5 s after the Shop's Close: Wardrobe.Debug().state == "Closed"; WardrobeOffer.Visible false; Shop visible false; camera Custom on humanoid true; offers 28.98 ClassKit_Knight, 88.08 ClassKit_Medic`. PASS: the Medic sheet dropped the older Get Gems return.
- Regression: Shop → Knight Try on → AltLink → close the Shop with no other sheet between, then 3 s plus 1.5 s → `room Open offer {"source":"Kit","key":"ClassKit_Knight"}; sheet visible true OfferId ClassKit_Knight OpenedFrom Shop; Shop visible false; offers 28.98 ClassKit_Knight, 88.08 ClassKit_Medic, 156.76 ClassKit_Knight, 175.32 ClassKit_Knight`. PASS: the Knight sheet came back exactly once (175.32).
- Closed by real input → `room Closed; sheet visible false; visible HubPanels children []; camera Custom subject humanoid true; clones 0`. No further offer opened.

RUN 3: live layout (DevKitSale on, RenderStepped 31/s)
- a. Classes panel (desktop 1651x1153):
  - StartItemsWithKit is Position (0.03, 0.44), Size (0.32, 0.18); all 8 ClassKitButtons show "Kit".
  - Every card: Kit frame = StartItemsWithKit; Perk at its saved size (0.62, 0.42); ClassKitButton clear of the BuyButton; Kit frame clear of the ClassKitButton.
  - Example: `Knight: KitButton true 'Kit' (390,733 81x52); BuyButton '4,500g' (476,733 116x52); overlap none`.
- b. Knight Kit sheet in the room (Layout "Side"): `WardrobeOffer (1131,8 512x1079); Chips (1139,72 496x194); PriceRow (1139,971 496x108); GemButton (1139,971 496x56); AltLink (1139,1035 496x44)`.
  - Chip1 (1139,72 496x44) "Squire's Gambeson"/"Epic"; Chip2 (1139,122) "Title: Squire"/"Epic"; Chip3 (1139,172) "Includes the Knight class"/""; Chip4 hidden.
  - No chip overlaps PriceRow, GemButton or AltLink.

RUN 4: kitEnd `{"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":8}`. DevKitSale nil. All Pass_ClassKit_* and Pass_Bundle_Champion false; VIP, Gold2x, Starter true; Cos_* identical to the baseline.

RUN 5: C133
- t133Begin: `{"ok":true,"trail":"Trail_Leaves","saved":{…baseline…},"on":true,"lockedHead":"Head_FlameHalo","granted":["Head_Beanie","Cape_Red","Title_Rookie","Frame_Oak","Kill_Bonk","Trail_Leaves"]}`.
- Client readings, each ok and accepted:
  - C133Off 2.4 s, C133Open 1.6 s, C133Trail 3.1 s, C133Turn 5.7 s, C133TryOn 13.0 s (this batch at RenderStepped 15/s);
  - C133KitOnly 6.7 s, C133Wear 5.3 s, C133Parity 1.6 s, C133Phone 3.1 s (31/s).
- C133CloseArm `{"ok":true,"id":"C133CloseArm","exits":1,"armed":true}`.
- t133Exits `14.9 s {"ok":true,"steps":{"q":true,"respawned":true,"backInHub":true,"match":true},"exits":3}`.
- C133Close `ok=true exits [button, close, match(swapped), died] control {"droppedAfter":true,"stageKept":true}`; camera Custom on the humanoid.
- t133Server: Sources, TryOnServer, Rows, Shots, WearServer and ParityServer pass with controlFailed. t133Tally 13 of 13, controls 13.
- check C133: `pass=true WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass`.
- t133End `{"ok":true,"clones":0,"clientState":false,"listener":false,"marks":13,"restored":true}`. Cos_* identical to the baseline.

RUN 6: TestCall destroyed; play stopped; get_studio_state Edit; `lock was k2-play 1794501638, cleared true, now nil`.
LOGS: server: 0 [ClassKit] lines, 0 ProcessReceipt mentions, 0 warnings, 0 errors. Client: 0 errors; warnings only execute_luau's camera-reset notices and one expected "[KitAssets] no Wearables template Head_Beanie" after C133KitOnly. No Roblox purchase prompt; no second ProcessReceipt.
END STATE (Edit): DevPlayLock nil; no strays (no TestCall, AgentHelpers, VW_MobileCheck*); VoxelTest attributes WardrobeUi99 only; 144 scripts; hashes as above; profile as at the start; camera Custom; 0 WardrobeClone.

ISSUES:
#1 [MEDIUM]: KitProbe answers carry the wrong id for clientEvidence.
- Location: Controllers.KitProbe `run` (`out.id = name`) vs ServerStorage.VoxelTest.MetaHarness `handlers.clientEvidence` (keeps a reading only when `decoded.id == id`).
- The Hidden answer carries id "Hidden", so `C150Hidden` was refused with "not this check's evidence"; this run re-tagged the decoded id in transport (content unchanged).
- Impact: a walkthrough run as written would leave Hidden and RoomSource without evidence (KitMarks 6 of 8).
- Fix: luau-scripter. KitProbe tags `"C150" .. name`, or maps each reading to its evidence id; then update the walkthrough lines.
#2 [LOW]: the kitReceipts expectation predates A4 (run sheet / spec walkthrough step 14: granted 9, replayed 9). The actual granted=1 replayed=1 changedOnReplay=0 prompts=0 is A4's (only the Champion Bundle has a receipt). Fix: Game Master, use {1, 1, 0} in the walkthrough.

WAITING ON AIDEN: none new (ask 45 stays open).
TOTAL: 0 scripts, 0 lines (checks only)
PLAY SESSION STOPPED: yes
READY FOR REVIEW

---
GAME MASTER DECISION (2026-11-12): accepted.
- C150 8 of 8 in play (with controls), C31, C46, C47 and C133 13/13 in play, and the stale-reopen fix and its regression are proven by real clicks. R2-K2-PLAY is closed for the scripter half; the walkthrough run by computer-player follows.
- #1 → the same scripter now: an optional evidence tag on Run:Invoke, defaulting to "C150" .. name, so `Run:Invoke("Hidden", "C150HiddenClasses")` serves the Classes reading. Then a focused review.
- #2 and walkthrough step 9 are read under A4 in the computer-player brief (buglist R2-K2-STEP9 widened to step 14).
