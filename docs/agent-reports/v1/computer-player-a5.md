<!-- Filed by the Game Master from computer-player's returned message (its harness writes no report files). 2026-11-12. Condensed; strings verbatim. Ran on Aiden's "Run it anyway" (this run only) with Bodycam (behind Studio) and OpenFront open. -->

=== TEST REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits A5, C150 walkthrough run 4, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Walkthrough: roblox-architect-class-kits-a5.md PLAY-TEST WALKTHROUGH, steps 1-17, as written. Win signal: KitMarks 8 and Check_C150 true.

Level completed: yes

GOAL VERIFICATION:
- Observed (Server, step 16, the Proof snippet): "8 true".
- check C150 verbatim: {"ok":true,"evidence":"KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Hidden=pass | RoomSource=pass","pass":true,"id":"C150"}
- Pre-session state fresh: lock "c150-player 1794509241"; no WardrobeClone, TestCall or AgentHelpers.

MOVEMENT AUDIT:
- Real input:
  - character_navigation to the Shop stand (72, 203, -52) and the Classes stand (-72, 203, 16);
  - every E and Q by user_keyboard_input;
  - every click by user_mouse_input with "LocalPlayer.PlayerGui…" paths: the Knight ClassKitButton (6b), WardrobeOffer.BackButton (6d), the Outfit, Head and Cape chips (6e), StageControls.CloseButton (6f), the Builder GemButton twice, the Tank and Medic GemButtons.
- Chunk stand-ins: the Shop scroll via CanvasPosition (steps 8-11; no mouse wheel); probe readings, clientEvidence, the ToastWatch arm and read, kitBegin, kitGems, kitGemPath, kitReceipts, check, kitEnd.
- No chunk spanned a room open or close; no camera stand-in; no AgentControl, no teleport.
- RenderStepped: 549/19.7 s before step 3; 1970/71.4 before step 6; 3286/117.7 and 4111/148.4 before steps 7-8; 6907/249.0 and 7151/257.7 before step 13. Never 0; no freeze, "Error" title or Device removed dialog.
- No deadlock or project8 process; RobloxPlayerBeta windowless; Studio's title "VoxelWars - Roblox Studio".

PER-STEP (probe and harness strings verbatim; every clientEvidence answered {"ok":true,"id":"<id>"} with the answer pasted whole):
1. Play; ProfileLoaded true; Remotes.ClassKit_Buy a RemoteEvent; console clean.
2. metaPing {"ok":true,"profileLoaded":true,"persistent":true,"schema":3}
3. Shop by E: ShopPanel visible; KitsTitle, KitGrid and ChampionBundleRow false. C150Hidden: {"ok":true,"controlFailed":true,"control":{"previewCards":8,"previewChampion":true,"previewTitle":true,"previewClassButtons":8,"sourceAlwaysOutfits":8},"rowsAsShipped":true,"devSale":false,"id":"C150Hidden","real":{"cards":0,"kitsTitle":false,"classButtonsFound":8,"roomOpen":true,"cardsFound":8,"classButtons":0,"unprompted":0,"champion":false,"kitGrid":false,"roomLocked":{"Cape":0,"Outfit":0,"Title":0,"Head":0}}}
4. Classes by E: all 8 ClassKitButtons hidden. C150HiddenClasses the same shape (rowsAsShipped true, devSale false, classButtons 0, unprompted 0). Panels closed after; camera Custom.
5. kitBegin {"ok":true,"gems":1000}; DevKitSale true; Gems 1000; Pass_ClassKit_Knight, Builder and Scout false.
6. a. All 8 ClassKitButtons visible; the Knight's reads "Kit"; the Knight BuyButton reads "4,500g".
   b. Real click: LockerPanel and WardrobeOffer visible; OfferSource "Kit", OfferId "ClassKit_Knight", OpenedFrom "Classes"; camera Scriptable.
   c. OfferName "Knight Kit"; **OfferLine "Same stats as earning the Knight"** (A5 item A); Chip1 "Squire's Gambeson", Chip2 "Title: Squire", Chip3 "Includes the Knight class"; PriceRow.GemButton "220 Gems" (not clicked).
   d. BackButton: offer hidden, WardrobeList visible.
   e. The Outfit chip shows all 8 ItemCard_Outfit_* with Lock visible (Brawler_ScrappersGi, Builder_SiteOveralls, Miner_LamplightCoveralls, Scout_TrailRanger, Knight_SquiresGambeson, Forager_HedgerowSmock, Medic_FieldMedic, Tank_BulwarkBrigandine); no ItemCard_Head_ChampionHat; no ItemCard_Cape_Champion.
   f. CloseButton: LockerPanel hidden, ClassesPanel visible, 0 WardrobeClone.
   g. A fresh chunk: "cam=Enum.CameraType.Custom subj=Humanoid isHum=true".
7. Q; all panels closed.
   - C150RoomOutfit: ok true, controlFailed true, devSale true; fromClasses {"landed":true,"offerId":"ClassKit_Scout","returnedTo":"ClassesPanel","openedFrom":"Classes","offerSource":"Kit"}; all 8 outfit entries with offerOk, lineOk, filled, card, mainOk, offerShown and locked true (ClassKit_Builder "builder kit ›" included); "productOnly":20.
   - C150RoomHead: {"ok":true,"controlFailed":true,"slot":"Head","id":"C150RoomHead","control":{"rule":"Release1","cards":0},"real":{"shownOk":true,"shown":false,"onOffer":false,"line":"comes with the champion bundle","owned":false,"lineOk":true,"lineRuleShown":true,"roomOpen":true,"mainOk":true,"mainLabel":"champion bundle ›"}}
   - C150RoomCape: the same shape with slot "Cape", ok true.
   - After: camera Custom, no panel open.
8. Shop by E: KitsTitle and KitGrid visible, 8 KitCards. The Builder GemButton is in view, Label "220 Gems"; Builder ClassLine "You own the Builder"; Knight ClassLine "Includes the Knight class".
9. a. ToastWatch armed (KIT "Builder"): {"passBefore":false,"armed":true,"button":true,"shopOpen":true,"bannerVisible":false}.
   b-c. Real click, a 1.1 s wait, a real click again, a 5 s wait.
   d. ToastWatch verbatim: {"shows":[{"shownAt":6.06,"title":"BUILDER KIT","lifetime":2.22,"hiddenAt":8.28,"matches":true,"shopOpen":true,"subtitle":"Site Overalls, Site Boss"}],"passBefore":false,"notices":[],"kit":"Builder","done":false,"clickAt":5.93,"passAt":6.06}. Exactly one show, 0.13 s after the click, lifetime 2.22; the second click showed nothing.
   e. Server Pass_ClassKit_Builder true, Gems 780; Label "OWNED".
10. Tank: GemButton.Active false, Label "220 Gems", ClassLine "Needs the Tank class first"; after the click (3 s) Gems 780, Pass_ClassKit_Tank false.
11. kitGems {"ok":true,"gems":100}. ToastWatch re-armed (KIT "Medic"); real click → {"shows":[],"passBefore":false,"notices":[{"text":"120 more Gems needed","shownAt":5.44}],"kit":"Medic","done":false,"clickAt":5.33,"passAt":-1}. Server: Medic pass false, Gems 100.
12. Q; Classes by E: ClassCard_Builder ClassKitButton "KIT OWNED", BuyButton "EQUIPPED"; ClassCard_Knight ClassKitButton "Kit". Q.
13. C150Unprompted: {"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}
14. kitGemPath: {"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}; Mode nil right after.
15. kitReceipts: {"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 prompts=0; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}. No Roblox purchase prompt.
16. check C150: pass (above); Proof "8 true".
17. kitEnd: {"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":8}; DevKitSale nil; Gems 2765; Pass_ClassKit_Builder, Pass_ClassKit_Knight and Pass_Bundle_Champion false. Play stopped; Edit.

Issues Found:
- None

Console: clean, only "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)" and "[VoxelWars] Server ready with 6 modes". No [ClassKit] error, no second ProcessReceipt, no execute_luau camera-reset line.
End state: DevPlayLock nil; profile restored; 0 WardrobeClone; no TestCall or AgentHelpers; Edit.
WAITING ON AIDEN: none
PLAY SESSION STOPPED: yes

---
GAME MASTER VERIFICATION AND DECISION (2026-11-12, Edit):
- Verified: 144 scripts; no strays (TestCall, AgentHelpers, WardrobeClone, VW_ outside MaterialService); DevPlayLock nil; MetaUI 1170984840, MetaConfig 3940595823, KitProbe 4254766813, StatsService 1721791440 (the reviewed build).
- DECISION: Level completed: yes, accepted.
  - A5's walkthrough runs as written and passes C150 8 of 8 with every control failing first, so the walkthrough rewrite (R2-K2-STEP9) is proven.
  - Step 6c proves A5 item A in play (R2-K2-HONEST closes).
  - Step 9d's ToastWatch reading proves the Kit toast ("BUILDER KIT" for 2.22 s, 0.13 s after the click; R2-K2-TOAST closes as not a defect).
  - Step 6g read Custom after a real close with no chunk spanning it, which confirms run 3's camera note was the execute_luau artifact.
