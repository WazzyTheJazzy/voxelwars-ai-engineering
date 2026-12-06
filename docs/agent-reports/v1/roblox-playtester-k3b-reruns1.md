=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2, K3b step 4, reruns part 1 (PLAY-TEST WALKTHROUGH Part B, B1-B6 and B8)
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), re-listed after play start, same id
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-k3b-reruns1.md
Foreman gate: PASS (per brief)
Change scope: CODE/CONTENT - K3b state, runtime checks only

Pre-play: game check clean (no game window; Studio in front); Edit digest 3719694705 / 155 scripts, the 8 changed scripts equal the brief's bytes/djb2 (also read again in the play Server); DevPlayLock nil, claimed "k3b-reruns1 1795234929" on ServerStorage.VoxelTest, cleared at end. No TestCall/AgentHelpers/WardrobeClone. Client RenderStepped 45/s.

B1: Server+Client; ProfileLoaded true; DevKitSale nil, DevBundleSale nil; Remotes.ClassKit_Buy RemoteEvent; console: three ready lines + Assistant plugin version note, no errors.
B2 metaPing: {"ok":true,"profileLoaded":true,"persistent":true,"schema":4}
B3 C154 (first): {"ok":true,"evidence":"SchemaMarks 5 of 5; controls=5/5 failed as expected; Step=pass | Fresh=pass | Paths=pass | Keep=pass | Back=pass","pass":true,"id":"C154"}; proof "5 true". (The evidence line does not itself cite C154Old; the reruns table's "..." was not required to.)
B4:
- C21 {"ok":true,"evidence":"migrate cases failed=[] of 5","pass":true}
- C40 {"ok":true,"evidence":"schema=4 hatHeight=0.75 indexAll=81 failed=[]","pass":true}
- C31 {"ok":true,"evidence":"first=PurchaseGranted second=PurchaseGranted Gems +100 ledger=true","pass":true}
- C46 {"ok":true,"evidence":"ledger granted/already/granted live +120 race +240 prompts=0 wasOwned=true failed=[]","pass":true}
- C47 {"ok":true,"evidence":"temporary rows=6 prompts on them=0 control prompts=1 failed=[]","pass":true}
- C52 first call "no client evidence"; after CutsceneProbe Run("C52") + clientEvidence (atlas rbxassetid://74498086087950, noCell [], missing [], keys 186): {"ok":true,"evidence":"keys=186 mesh=106 cube=16 head=20 rig=8 atlas=36 v3Live=0 v4Only=31 onAtlas=31 row=0 hidden=0 v3=0 other=0 noCell=[] missing=[]","pass":true}
B5:
- C152 (t152Begin, client C152Hinge/Hair/Cards/Mythic/Cull forwarded whole, t152Server, t152Tally, check): {"ok":true,"evidence":"WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":true}; Schema evidence: none="" v4, owned="Outfit_Knight_SquiresGambeson" v4, unowned="" v4 | control: a Head id in Outfit loads "". t152End: ok, restored true, differences [], probes 0, lockedHead Head_FlameHalo.
- c114Kit {start=false}: {"ok":true,"fails":["KitAssets.Enabled","the boot copy ran","Assets has Wearables","Assets has Fx","kit Models in Workspace 2","Meta.Slots has Outfit","16 SLICE10_WEAR rows","Equipped.Outfit not kept as written"],"outfitSlot":true,"pass":false,"enabled":true,"wornKit":2,"atlas":"not v6","slice10Rows":16,"schema":{"owned":"Outfit_Knight_SquiresGambeson","untouched":false,"version":4,"unowned":""},"polish":true} -> pass false by design; on readings: outfitSlot true, slice10Rows 16, atlas "not v6" (brief said V5; same on-state reading as the s12 run), schema v4, owned kept, unowned "", untouched false.
B6 (K3 spec Part 1, K3b column):
- 2: schema 4 (B2).
- 3: Shop by real E at (71.44, 204.75, -51.96): ShopPanel visible; KitsTitle, KitGrid, ChampionBundleRow Visible true (no switch). C150ShelfShipped: mode "on", state {bundleOnSale true, kitsGemOnSale 8, devBundleSale false, devSale false}, 8 cards, 8 classButtons, champion true, championLabel "160" (probePrice 160; Aiden's Roblox Plus ~80% of 199), unprompted 0. kitJudge: {"ok":true,"controlFailed":true,"id":"C150ShelfShipped","mode":"on","pass":true,"evidence":"mode on; cards 8 of 8 shown as the oracle; champion true (label 160, price 160); room Outfit 8 shown 8 locked, Head 1 shown 1 locked, Cape 2 shown 1 locked, Title 9 shown 8 locked; unprompted 0; controls applicable [release1,priceHeld], differ [release1,priceHeld]"}
- 4: Classes by real E: all 8 ClassKitButtons Visible true, no switch. Q: panels closed, camera Custom.
- 5: kitBegin {"ok":true,"devBundleSale":true,"pinned":false,"gems":1000,"eligibleBy":"starter"}; DevKitSale true, DevBundleSale true, Gems 1000, AccountLevel 6; Knight, Builder, Scout, Bundle passes false.
- 6: all 8 ClassKitButtons "Kit"; Knight BuyButton "4,500g"; real click ClassCard_Knight.ClassKitButton -> LockerPanel+WardrobeOffer visible, OfferId ClassKit_Knight, OpenedFrom Classes, OfferSource Kit, Prompted true (attribute), camera Scriptable (fresh chunk). OfferName "Knight Kit", OfferLine "Same stats as earning the Knight", chips "Squire's Gambeson", "Title: Squire", "Includes the Knight class", GemButton "220 Gems" (not clicked). BackButton (path under HubPanels.LockerPanel.WardrobeOffer; the spec's path without HubPanels does not exist) ok. 6e: OutfitChip 8 ItemCard_Outfit_* all Lock visible; HeadChip ItemCard_Head_ChampionHat lock visible; CapeChip ItemCard_Cape_Champion lock visible. StageControls.CloseButton: ClassesPanel visible, 0 WardrobeClone; fresh chunk camera Custom, subject Humanoid.
- 7: Q; C150RoomOutfit ok, controlFailed true, all 8 outfits offerOk/lineOk/filled/card/mainOk/main/offerShown/locked true, gemButton "220 gems", productOnly 20; C150RoomHead and C150RoomCape ok true, real.onOffer true, shown true, shownOk true; all sent (ok). After: no panel visible, camera Custom.
- 8: C150ShelfSale: ok, mode "on", devSale true, devBundleSale true, 8 cards, kitsTitle, kitGrid, 8 classButtons, champion true, championLabel "160" = probePrice 160; room Outfit locked 8, Head [Head_ChampionHat], Cape locked [Cape_Champion], Title 9 shown 8 locked; unprompted 0. kitJudge: {"ok":true,"controlFailed":true,"id":"C150ShelfSale","mode":"on","pass":true,"evidence":"mode on; cards 8 of 8 shown as the oracle; champion true (label 160, price 160); room Outfit 8 shown 8 locked, Head 1 shown 1 locked, Cape 2 shown 1 locked, Title 9 shown 8 locked; unprompted 0; controls applicable [release1,priceHeld], differ [release1,priceHeld]"}
- 9: Shop by real E: 8 KitCards; ChampionBundleRow visible, BuyButton label "160" = championLabel (never clicked). Real wheel to canvas 600: KitCard_Builder "220 Gems", ClassLine "You own the Builder".
- 10: Builder buy (real click on KitCard_Builder.GemButton; ToastWatch was a condensed client stand-in of tools/checks/k2-toastwatch-arm.luau, not the file): {"shows":[{"at":3.96,"title":"BUILDER KIT","sub":"Site Overalls, Site Boss"}],"clickAt":3.89,"passBefore":false,"passAt":3.96} one show; Pass_ClassKit_Builder true, Gems 780, label "OWNED".
- 11: Tank (canvas 992): GemButton Active false, ClassLine "Needs the Tank class first", label "220 Gems"; after real click and 3 s Pass_ClassKit_Tank false, Gems 780.
- 12: kitGems {"ok":true,"gems":100}; real click Medic GemButton -> notices [{"text":"120 more Gems needed"}], no banner, Pass_ClassKit_Medic false, Gems 100.
- 13: Q; Classes by real E: Builder ClassKitButton "KIT OWNED", Builder BuyButton "EQUIP" (profile's equipped class is Tank, not Builder as in K3a), Knight kit "Kit", Tank BuyButton "500 Gems".
- 14: C150Unprompted {"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}
- 15: kitGemPath {"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: disabled on a stand-in row; junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}; Mode nil after.
- 16: kitReceipts {"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 promptedId=3730470072 prompts=2 of 2; switch off none, on none; Kits disabled 8/8; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}. No Roblox purchase window was seen by me (no screenshot taken); ChampionBundleRow.BuyButton never clicked.
- 17: check C150: {"ok":true,"evidence":"KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=pass | RoomSource=pass","pass":true,"id":"C150"}; Proof read: "5 true | 8 true".
- 18: kitEnd {"ok":true,"restore":{"ok":true,"AccountLevel":6,"HubGold":39858,"Gems":1120,"Xp":2048,"forgotten":true},"marks":8}; DevKitSale, DevBundleSale nil; Gems 1120, AccountLevel 6, HubGold 39858 (= the start); all Pass_ClassKit_* and Pass_Bundle_Champion false; EquippedClass Tank.

Abort-rule checks: C154 passed; every Shelf mode "on", never "mixed"; no Roblox purchase window seen; console at end: three ready lines and the Assistant plugin version note only, no [Stats] "rejected op", no migrate/normalize error, no [ClassKit]/StoreService/ReceiptService/MetaUI/KitProbe/KitHarness error, no second ProcessReceipt; Theme and MetaConfig equal the L bytes/hashes (read in Edit and in the play Server); camera never stuck Scriptable in a fresh chunk after a real close; Mode nil after step 15.

B8 end state: play stopped, get_studio_state Edit only (Edit); 155 scripts, digest 3719694705 (equal to the L mirror); DevPlayLock was "k3b-reruns1 1795234929", cleared, read back nil; 0 TestCall/AgentHelpers/WardrobeClone/WearProbe; no Dev* or Check_* attributes in Edit; 0 TextBox. Profile at start values (Gems 1120, HubGold 39858, Level 6, Tank). Side note: the Studio store keeps t152Begin's grants? No: t152End restore reported differences [] and restore ok. Nothing saved or published; no Source changed.

Notes (not issues): championLabel 160 is Aiden's Roblox Plus price, equal to probePrice; c114Kit atlas reads "not v6" (brief wrote V5); the ToastWatch was a condensed stand-in; the 4 Head and Cape unlocked states differ from K3a only because this profile owns more from earlier runs.

ISSUES FOUND: 0

WAITING ON AIDEN:
- None

VERDICT: PASS
