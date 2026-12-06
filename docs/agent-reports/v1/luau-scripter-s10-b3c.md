<!-- Filed by the Game Master from luau-scripter's returned report (its harness forbids report files). 2026-11-13. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Slice 10 phase (b), B3 part 3: the C150 re-run with the display awake, 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). I listed it again first: same id, no Team Create drop.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-b3c.md. I did not write the file because this run's harness forbids report files. This text is for the Game Master to file.
Architecture: reports/v1/roblox-architect-class-kits-k3.md (PLAY-TEST WALKTHROUGH, Part 1 rules) + reports/v1/roblox-architect-wardrobe-s10.md:586 ("C150 (KitProbe): re-run 8/8"). Method: luau-scripter-k3a-rerun.md section A.
Mode: checks only. One play session. No script edits, no world edits, no save, no publish, no commit.
Task: Bring C150 to 8 of 8 in one play session with the display awake. I did not run C151.

RESULT:
- C150 PASSES 8 of 8.
  - check C150 evidence: "KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=pass | RoomSource=pass".
  - Proof (VoxelTest KitMarks, Check_C150): "8 true".
- All five frame readings that B3b skipped ran this time, and every one passed: C150ShelfShipped (kitJudge pass true), C150RoomOutfit, C150RoomHead, C150RoomCape and C150ShelfSale (kitJudge pass true).
- The display was awake for the whole session. Client RenderStepped read 31/1s at play start and 31/1s at the close-out. It read 16/0.5s twice in between.
- No game defect was found. The end state is proven below. B3's "C150 8/8" can close.

PC CHECK (its own call, before play):
- 13:28:49 UTC. The first poll already found the foreground RobloxStudioBeta pid 10756 "VoxelWars - Roblox Studio", so I made no further polls and ran no Start-Sleep.
- Processes:
  - no deadlock, project8 or Bodycam process;
  - RobloxPlayerBeta pid 20408 has MainWindowHandle 0;
  - no LogonUI.
- Visible windows: ApplicationFrameHost, chrome, claude, Discord, explorer, mystnodes_flutter, opera, RobloxStudioBeta, steamwebhelper, SystemSettings, TextInputHost, WindowsTerminal. None of them is a game.
- GetLastInputInfo idle:
  - 52.1 s at 13:28:49 (PC check);
  - 141.6 s at 13:30:18 (play start);
  - 362.6 s at 13:33:59 (end).
  - The display sleeps at 900 s; the session ended well below that.
- At the end (13:33:59) the foreground was the same, with no game process and RobloxPlayerBeta pid 20408 still at MainWindowHandle 0.
- I sent no OS input, did not move the mouse, did not wake the display and changed no setting.

SESSION:
- Pre-check in Edit (13:29:30 UTC):
  - get_studio_state read Edit and DevPlayLock was nil.
  - 146 scripts, 11210 chars, aggregate 3059338621. StatsService 40407/1721791440.
  - Workspace has 2012 BaseParts.
  - Strays 0. VoxelTest holds WardrobeUi99 only. Workspace, ReplicatedStorage and ServerStorage carry 0 attributes each.
- Lock: "s10-b3c 1794576577", claimed at 13:29:37 UTC.
  - Play ran from about 13:29:45 to about 13:33:40 UTC.
  - I cleared the lock in Edit at 13:33:58.
- Display at play start (Client, 13:30:01): `RenderStepped 31/1s Heartbeat 30 viewport 1651, 1153 camera Custom subject Humanoid char true`
- Start (Server, 13:30:17): `loaded 0.0 s ProfileLoaded=true os.time 1794576617 ClassKit_Buy=RemoteEvent DevKitSale=nil DevBundleSale=nil Mode=nil TestCall=false`
- metaPing (13:30:31): `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`
- Baseline (13:30:31):
  - Wallet and class: AccountLevel 5, Gems 2765, HubGold 38982, EquippedClass Builder.
  - Cos_: Cape "", DropTrail Trail_Sparks, Eyes_Green, Frame_Diamond, Hair_CurlyBlack, Head_Crown, KillMessage Kill_Thunder, NameColor "", Outfit "", Skin_Default, Title_Mythic.
  - Passes: Pass_Bundle_Champion false, every Pass_ClassKit_* false, Pass_Gold2x, Pass_Starter and Pass_VIP true.
  - No Dev* attribute; Mode nil.
- TestCall:
  - I made a session-only ReplicatedStorage.TestCall (a RemoteFunction) in the play server at 13:30:31. It forwards only clientEvidence and kitJudge to ServerStorage.VoxelTest.HarnessCall; any other command answers "not forwarded".
  - At 13:30:41, before its first use, I set its handler again so that it returns the harness's JSON string raw instead of encoding it a second time.
  - I destroyed it at 13:33:32, before stop.
- No game module was required from execute_luau:
  - every server command went through HarnessCall:Invoke;
  - every client reading went through the Run BindableFunctions of KitProbe and WardrobeProbe.
- Room switch:
  - RoomOn (WardrobeProbe, Wardrobe._SetEnabled(nil), the reset state) ran at the start of the first client chunk: `{"ok":true,"on":true,"id":"RoomOn"}`.
  - RoomOff was not used: C150 needs the room on, and C53 and C125 were not part of this run.
- The camera read Custom, with no HubPanels child visible, in a fresh chunk before each reading and after the last one.
- No chunk ran across a real room close. The probes open and close the room themselves inside each reading.

A. C150, by the K3a method (the answers are verbatim)
1. C150ShelfShipped (Client, 13:31:07, 6.2 s; before it: camera Custom, panels []).
   - Answer: `{"ok":true,"control":{"release1":{"shown":["Cape_Starter","Title_Starter"]},"preview":{"cards":{"ClassKit_Scout":true,"ClassKit_Tank":true,"ClassKit_Brawler":true,"ClassKit_Miner":true,"ClassKit_Knight":true,"ClassKit_Builder":true,"ClassKit_Forager":true,"ClassKit_Medic":true},"classButtons":{"Builder":true,"Tank":true,"Knight":true,"Medic":true,"Brawler":true,"Forager":true,"Miner":true,"Scout":true},"kitsTitle":true,"champion":true,"kitGrid":true},"sourceAlways":{"outfits":["Outfit_Brawler_ScrappersGi","Outfit_Builder_SiteOveralls","Outfit_Forager_HedgerowSmock","Outfit_Knight_SquiresGambeson","Outfit_Medic_FieldMedic","Outfit_Miner_LamplightCoveralls","Outfit_Scout_TrailRanger","Outfit_Tank_BulwarkBrigandine"]},"priceHeld":{"champion":false}},"id":"C150ShelfShipped","mode":"off","state":{"bundleOnSale":false,"kitsGemOnSale":0,"devBundleSale":false,"bundleOn":false,"mode":"off","devSale":false,"preview":false},"real":{"cards":{"ClassKit_Scout":false,"ClassKit_Tank":false,"ClassKit_Brawler":false,"ClassKit_Miner":false,"ClassKit_Knight":false,"ClassKit_Builder":false,"ClassKit_Forager":false,"ClassKit_Medic":false},"kitsTitle":false,"classButtonsFound":8,"classButtons":{"Builder":false,"Tank":false,"Knight":false,"Medic":false,"Brawler":false,"Forager":false,"Miner":false,"Scout":false},"room":{"Cape":{"shown":["Cape_Starter"],"locked":[]},"Outfit":{"shown":[],"locked":[]},"Title":{"shown":["Title_Starter"],"locked":[]},"Head":{"shown":[],"locked":[]}},"cardsFound":8,"championLabel":"199","unprompted":0,"roomOpen":true,"kitGrid":false,"champion":false}}`
   - clientEvidence: `{"ok":true,"id":"C150ShelfShipped"}`
   - kitJudge: `{"ok":true,"controlFailed":true,"id":"C150ShelfShipped","mode":"off","pass":true,"evidence":"mode off; cards 0 of 8 shown as the oracle; champion false (label 199, price nil); room Outfit 0 shown 0 locked, Head 0 shown 0 locked, Cape 1 shown 0 locked, Title 1 shown 0 locked; unprompted 0; controls applicable [preview,sourceAlways], differ [preview,sourceAlways]"}`
2. Client check before kitBegin (13:31:16): camera Custom, panels [], RenderStepped 16/0.5s.
3. kitBegin (Server, 13:31:25, 1.2 s): `{"ok":true,"devBundleSale":true,"pinned":false,"gems":1000,"eligibleBy":"starter"}`
   - Afterwards: DevKitSale true, DevBundleSale true, Gems 1000, AccountLevel 5.
   - Pass_ClassKit_Knight, Builder, Scout, Tank and Medic false; Pass_Bundle_Champion false.
4. C150RoomOutfit (Client, 13:31:42, 4.3 s; before it: camera Custom, and the client read DevKitSale true and DevBundleSale true).
   - Answer: `{"ok":true,"controlFailed":true,"control":{"rule":"Release1","outfitCards":0},"id":"C150RoomOutfit","devSale":true,"real":{"fromClasses":{"landed":true,"offerId":"ClassKit_Scout","returnedTo":"ClassesPanel","openedFrom":"Classes","offerSource":"Kit"},"inIndex":0,"roomOpen":true,"outfits":[{"offerOk":true,"key":"ClassKit_Brawler","lineOk":true,"id":"Outfit_Brawler_ScrappersGi","offerId":"ClassKit_Brawler","gemButton":"220 gems","offerSource":"Kit","mainLabel":"brawler kit ›","line":"epic · comes with the brawler kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Builder","lineOk":true,"id":"Outfit_Builder_SiteOveralls","offerId":"ClassKit_Builder","gemButton":"220 gems","offerSource":"Kit","mainLabel":"builder kit ›","line":"epic · comes with the builder kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Miner","lineOk":true,"id":"Outfit_Miner_LamplightCoveralls","offerId":"ClassKit_Miner","gemButton":"220 gems","offerSource":"Kit","mainLabel":"miner kit ›","line":"epic · comes with the miner kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Scout","lineOk":true,"id":"Outfit_Scout_TrailRanger","offerId":"ClassKit_Scout","gemButton":"220 gems","offerSource":"Kit","mainLabel":"scout kit ›","line":"epic · comes with the scout kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Knight","lineOk":true,"id":"Outfit_Knight_SquiresGambeson","offerId":"ClassKit_Knight","gemButton":"220 gems","offerSource":"Kit","mainLabel":"knight kit ›","line":"epic · comes with the knight kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Forager","lineOk":true,"id":"Outfit_Forager_HedgerowSmock","offerId":"ClassKit_Forager","gemButton":"220 gems","offerSource":"Kit","mainLabel":"forager kit ›","line":"epic · comes with the forager kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Medic","lineOk":true,"id":"Outfit_Medic_FieldMedic","offerId":"ClassKit_Medic","gemButton":"220 gems","offerSource":"Kit","mainLabel":"medic kit ›","line":"epic · comes with the medic kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true},{"offerOk":true,"key":"ClassKit_Tank","lineOk":true,"id":"Outfit_Tank_BulwarkBrigandine","offerId":"ClassKit_Tank","gemButton":"220 gems","offerSource":"Kit","mainLabel":"tank kit ›","line":"epic · comes with the tank kit","filled":true,"card":true,"offerShown":true,"locked":true,"mainOk":true,"main":true}],"productOnly":20}}`
   - clientEvidence: `{"ok":true,"id":"C150RoomOutfit"}`
5. C150RoomHead (Client, 13:31:51, 1.4 s; before it: camera Custom, panels []).
   - Answer: `{"ok":true,"controlFailed":true,"slot":"Head","id":"C150RoomHead","control":{"rule":"Release1","cards":0},"real":{"shownOk":true,"shown":true,"onOffer":true,"line":"comes with the champion bundle","owned":false,"lineOk":true,"lineRuleShown":true,"roomOpen":true,"mainOk":true,"mainLabel":"champion bundle ›"}}`
   - clientEvidence: `{"ok":true,"id":"C150RoomHead"}`
6. C150RoomCape (Client, 13:32:15, 1.4 s; before it: camera Custom, panels []).
   - Answer: `{"ok":true,"controlFailed":true,"slot":"Cape","id":"C150RoomCape","control":{"rule":"Release1","cards":0},"real":{"shownOk":true,"shown":true,"onOffer":true,"line":"comes with the champion bundle","owned":false,"lineOk":true,"lineRuleShown":true,"roomOpen":true,"mainOk":true,"mainLabel":"champion bundle ›"}}`
   - clientEvidence: `{"ok":true,"id":"C150RoomCape"}`
7. C150ShelfSale (Client, 13:32:30, 6.4 s; before it: camera Custom, panels [], RenderStepped 16/0.5s).
   - Answer: `{"ok":true,"probePrice":160,"control":{"release1":{"shown":["Cape_Starter","Title_Starter"]},"preview":{"cards":{"ClassKit_Scout":true,"ClassKit_Tank":true,"ClassKit_Brawler":true,"ClassKit_Miner":true,"ClassKit_Knight":true,"ClassKit_Builder":true,"ClassKit_Forager":true,"ClassKit_Medic":true},"classButtons":{"Builder":true,"Tank":true,"Knight":true,"Medic":true,"Brawler":true,"Forager":true,"Miner":true,"Scout":true},"kitsTitle":true,"champion":true,"kitGrid":true},"sourceAlways":{"outfits":["Outfit_Brawler_ScrappersGi","Outfit_Builder_SiteOveralls","Outfit_Forager_HedgerowSmock","Outfit_Knight_SquiresGambeson","Outfit_Medic_FieldMedic","Outfit_Miner_LamplightCoveralls","Outfit_Scout_TrailRanger","Outfit_Tank_BulwarkBrigandine"]},"priceHeld":{"champion":false}},"id":"C150ShelfSale","mode":"on","state":{"bundleOnSale":false,"kitsGemOnSale":0,"devBundleSale":true,"bundleOn":true,"mode":"on","devSale":true,"preview":false},"real":{"cards":{"ClassKit_Scout":true,"ClassKit_Tank":true,"ClassKit_Brawler":true,"ClassKit_Miner":true,"ClassKit_Knight":true,"ClassKit_Builder":true,"ClassKit_Forager":true,"ClassKit_Medic":true},"kitsTitle":true,"classButtonsFound":8,"classButtons":{"Builder":true,"Tank":true,"Knight":true,"Medic":true,"Brawler":true,"Forager":true,"Miner":true,"Scout":true},"room":{"Cape":{"shown":["Cape_Champion","Cape_Starter"],"locked":["Cape_Champion"]},"Outfit":{"shown":["Outfit_Brawler_ScrappersGi","Outfit_Builder_SiteOveralls","Outfit_Forager_HedgerowSmock","Outfit_Knight_SquiresGambeson","Outfit_Medic_FieldMedic","Outfit_Miner_LamplightCoveralls","Outfit_Scout_TrailRanger","Outfit_Tank_BulwarkBrigandine"],"locked":["Outfit_Brawler_ScrappersGi","Outfit_Builder_SiteOveralls","Outfit_Forager_HedgerowSmock","Outfit_Knight_SquiresGambeson","Outfit_Medic_FieldMedic","Outfit_Miner_LamplightCoveralls","Outfit_Scout_TrailRanger","Outfit_Tank_BulwarkBrigandine"]},"Title":{"shown":["Title_Bulwark","Title_Hedgewalker","Title_Lamplighter","Title_Lifeline","Title_Scrapper","Title_SiteBoss","Title_Squire","Title_Starter","Title_Trailblazer"],"locked":["Title_Bulwark","Title_Hedgewalker","Title_Lamplighter","Title_Lifeline","Title_Scrapper","Title_SiteBoss","Title_Squire","Title_Trailblazer"]},"Head":{"shown":["Head_ChampionHat"],"locked":["Head_ChampionHat"]}},"cardsFound":8,"championLabel":"160","unprompted":0,"roomOpen":true,"kitGrid":true,"champion":true}}`
   - clientEvidence: `{"ok":true,"id":"C150ShelfSale"}`
   - kitJudge: `{"ok":true,"controlFailed":true,"id":"C150ShelfSale","mode":"on","pass":true,"evidence":"mode on; cards 8 of 8 shown as the oracle; champion true (label 160, price 160); room Outfit 8 shown 8 locked, Head 1 shown 1 locked, Cape 2 shown 1 locked, Title 9 shown 8 locked; unprompted 0; controls applicable [release1,priceHeld], differ [release1,priceHeld]"}`
8. C150Unprompted (Client, 13:32:39, 0.1 s; before it: camera Custom, panels []; after it: camera Custom).
   - Answer: `{"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}`
   - clientEvidence: `{"ok":true,"id":"C150Unprompted"}`
9. kitGemPath (Server, 13:32:45, 0.1 s): `{"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: disabled on a stand-in row; junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}`
   - Afterwards: Mode nil, Gems 780, HubGold 38982, Pass_ClassKit_Knight true.
10. kitReceipts (Server, 13:32:52, 0.9 s): `{"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 promptedId=3730470072 prompts=1 of 1; switch off disabled, on none; Kits disabled 8/8; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}`
    - Afterwards: Pass_Bundle_Champion true, Gems 1280.
    - The prompt went to the harness stand-in. No Roblox purchase window was raised.
11. check C150 (Server, 13:32:58): `{"ok":true,"evidence":"KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=pass | RoomSource=pass","pass":true,"id":"C150"}`
    - Proof (VoxelTest KitMarks, Check_C150), read in the same chunk: "8 true".
12. kitEnd (Server, 13:33:07): `{"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":8}`
    - Afterwards: DevKitSale nil, DevBundleSale nil, Mode nil.
    - Every listed player attribute equals the 13:30:31 baseline: AccountLevel 5, Gems 2765, HubGold 38982, Builder, every Cos_, Pass_Bundle_Champion and every Pass_ClassKit_* false, Gold2x, Starter and VIP true.
- C151 was not run, as the task says.

CLOSE-OUT IN PLAY:
- Client (13:33:24): `RenderStepped 31/1s Heartbeat 30 viewport 1651, 1153 camera Custom subject Humanoid | panels [] | client strays 0 | camera Wardrobe folder false | Dev attrs DevKitSale=nil DevBundleSale=nil`.
  - Wardrobe State: open false, state "Closed", clones 0, stageParented false.
- Server (13:33:32):
  - TestCall destroyed; it now reads nil.
  - Server strays 0: no TestCall, AgentHelpers, WardrobeClone, WearProbe*, VW_*Scratch, C152LeftoverControl or C152Card.
  - Player Dev* none; Mode nil; VoxelBots 0.
  - VoxelTest (the play copy) holds ArenaMarks, Check_C150, ChecksFailed, ChecksPassed, KitMarks and WardrobeUi99. These are play-session copies; Edit afterwards reads WardrobeUi99 only.

LOGS (get_console_output before stop, whole session):
- Exactly these three lines: `[BotHarness] ready (Studio only)`, `[MetaHarness] ready (Studio only)`, `[VoxelWars] Server ready with 6 modes`.
- Nothing else:
  - no error or warning;
  - no [ClassKit], StoreService, ReceiptService, MetaUI, KitProbe or KitHarness line;
  - no camera-reset notice;
  - no second ProcessReceipt;
  - no purchase window.

SCRIPTS CREATED:
- None
SCRIPTS MODIFIED:
- None
REMOTES:
- None. No remote was added or changed. ReplicatedStorage.TestCall was a test bridge on the play server only, destroyed before stop.
INTERFACE CONTRACT:
- N/A
INSTANCES CREATED:
- ReplicatedStorage.TestCall (RemoteFunction, play server only): forwards clientEvidence and kitJudge to HarnessCall; destroyed before stop.
- Workspace attribute DevPlayLock "s10-b3c 1794576577" (Edit): claimed and cleared.
ASSETS USED:
- None
SCHEMA MODULE: N/A
FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Scripts unchanged. The recipe is the B3a/B3b one: every LuaSourceContainer in dump-scripts' service list, AgentHelpers excluded, one line per script "path|ClassName|bytes|djb2", sorted, joined with "\n", then djb2.
  - Before (13:29:30) and after (13:33:58 UTC), Studio read 146 scripts, 11210 chars, aggregate 3059338621. StatsService reads 40407/1721791440.
  - The same recipe in Node over the committed src-mirror/.mirror-manifest.json (last commit c618ec6e, no working-tree change) gives 146 / 11210 / 3059338621, with StatsService 40407/1721791440.
- [x] Play stopped. get_studio_state reads Edit, with Edit the only datamodel. DevPlayLock was "s10-b3c 1794576577"; it is cleared and now nil.
- [x] No strays in Edit: 0 TestCall, AgentHelpers, WardrobeClone, WearProbe*, VW_*Scratch, C152LeftoverControl or C152Card.
  - VoxelTest attributes: WardrobeUi99 only.
  - Workspace, ReplicatedStorage and ServerStorage carry 0 attributes each, so no Dev* attribute remains.
- [x] Every Studio-only override used was reset:
  - DevKitSale and DevBundleSale (set by kitBegin) were nil after kitEnd.
  - The Wardrobe enable override is nil (RoomOn, the reset state). RoomOff was never set.
  - KitProbe puts back its own ShopPreview, Source rule and price hold inside each reading. Both Shelf answers report preview false.
- [x] The profile is at its baseline: kitEnd restore ok, forgotten true, and every listed player attribute equals the 13:30:31 baseline.
- [x] Edit world unchanged: 2012 Workspace BaseParts before and after.
- [x] Every reading and check ran once; none was retried.
- [ ] Owned.Cosmetics was not dumped key by key (as in B3b). The proof is kitEnd's full-replace restore plus the attribute reads. This run used no t133Begin or t130Begin grants.

ISSUES:
- None. No game defect was found and no blocker was hit.

PLAY SESSION STOPPED: yes
WAITING ON AIDEN:
- None new.
TOTAL: 0 scripts, 0 lines (checks only)
READY FOR REVIEW
