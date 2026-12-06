=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Slice 10 phase (b), B3 part 2 (play on stand-ins v2), 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). Re-listed at the start: same id, no Team Create drop.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-b3b.md
Architecture: reports/v1/roblox-architect-wardrobe-s10.md (Build Order (b) B3, Checks 546-598, PLAY-TEST WALKTHROUGH 746-797) + reports/v1/game-master-s10-amendments.md (wins where they differ)
Mode: checks only. One play session. No script edits, no world edits, no save, no publish, no commit.
Task: C127, C30, C40, C50 and C51, C52 (icon census), then C150 by the K3a method (luau-scripter-k3a-rerun.md). C151 not run (it needs Aiden's real test purchase).

RESULT:
- The display was asleep for the whole session. Client RenderStepped read 0 every time (four readings, Heartbeat 60, viewport 1x1). The PC had been idle 1110 s at the PC check, past the 900 s AC display timeout. As the task says, I ran only frame-free checks. I did not wake the display, did not send OS input and did not ask anyone to wake it.
- PASS: C127, C30, C40, C50, C51.
- C52 failed as expected, the known R2-C52:
  - noCell is exactly the 34 expected ids: the 18 product-only ids plus the 16 SLICE10_WEAR ids. No other id is noCell.
  - missing is the 8 Kit titles. That is R2-C52's second half (buglist R2-C52: "and the 8 titles as missing"). No other id is missing (ISSUES #2).
- C150 reached 6 of 8, which is PENDING FRAMES, not a defect.
  - The server marks pass: Rows, Ledger, Live, Class, GemPath, Reconcile.
  - Shelf and RoomSource lack their client readings. ShelfShipped, RoomOutfit, RoomHead, RoomCape and ShelfSale open the Shop, the Classes hall and the dressing room, all render-driven, so I skipped them (ISSUES #1).
  - C150Unprompted, kitGemPath and kitReceipts ran.
- No game defect was found. The end state is proven below.

PC CHECK (its own call, right before play, 13:01:39 UTC):
- Foreground: RobloxStudioBeta pid 10756 "VoxelWars - Roblox Studio".
- Processes:
  - no deadlock, project8 or Bodycam process;
  - RobloxPlayerBeta pid 20408 has MainWindowHandle 0;
  - no LogonUI.
- Idle 1110 s.
- Visible windows: ApplicationFrameHost, chrome, claude, Discord, explorer, mystnodes_flutter, opera, RobloxStudioBeta, steamwebhelper, SystemSettings, TextInputHost, WindowsTerminal. None of them is a game.
- 13:05:22 UTC, read-only: the foreground was the same, idle 1333 s, powercfg VIDEOIDLE AC 0x384 (900 s) and DC 0x258. Nothing was changed.

SESSION:
- Pre-check in Edit at 13:01:26 UTC:
  - get_studio_state read Edit and DevPlayLock was nil.
  - Workspace, ReplicatedStorage and ServerStorage carry no attributes. VoxelTest holds WardrobeUi99 only.
  - No strays.
  - 146 scripts, 11210 chars, aggregate 3059338621. StatsService 40407/1721791440.
  - Workspace has 2012 BaseParts. Wearables hold 38 templates and 204 parts, all 38 KitStandIn.
- Lock "s10-b3b 1794574906" was claimed at 13:01:46 UTC. Play ran from about 13:01:50 to 13:06:40 UTC. I cleared the lock in Edit at 13:06:55.
- A session-only ReplicatedStorage.TestCall (a RemoteFunction) was made in the play server at 13:02:49. It forwards only clientEvidence and kitJudge to HarnessCall. I destroyed it at 13:06:25, before stop.
- No game module was required from execute_luau:
  - every server command went through ServerStorage.VoxelTest.HarnessCall:Invoke;
  - every client reading went through the Run BindableFunctions of CutsceneProbe and KitProbe;
  - C30's four Locker_Equip fires were sent from a Client chunk straight to ReplicatedStorage.Remotes.Locker_Equip (the hub walkthrough's C() transport).
- Baseline (Server, 13:02:42 UTC):
  - metaPing `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`.
  - Wallet and class: HubGold 38982, Gems 2765, AccountLevel 5, EquippedClass Builder, Mode nil.
  - Cos_: Head_Crown, Cape "", Outfit "", Title_Mythic, DropTrail Trail_Sparks, Frame_Diamond, Kill_Thunder, NameColor "", Skin_Default, Hair_CurlyBlack, Eyes_Green.
  - Passes: Pass_VIP, Pass_Gold2x and Pass_Starter true; every Pass_ClassKit_* and Pass_Bundle_Champion false.
  - No Dev* attribute on the player. Assets.Wearables holds 38 templates. VoxelTest (the play copy) holds ArenaMarks, ChecksFailed, ChecksPassed and WardrobeUi99.
- metaGrant { snapshot = true } (13:02:49): `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706}`

RENDERSTEPPED (Client):
- 13:02:02: `RenderStepped 0/1s Heartbeat 60 viewport 1, 1 camera Custom subject Humanoid char true`
- 13:05:01: `RenderStepped 0/1s Heartbeat 60 viewport 1, 1 camera Custom`
- 13:05:45: `RenderStepped 0/1s`, in the C150Unprompted chunk.
- 13:06:33: `RenderStepped 0/1s Heartbeat 60 viewport 1, 1 camera Custom subject Humanoid`
- It never read above 0.

A. C127 (BotHarness; the order its header names)
1. t127Owner { mode = "Duels", control = true } (1.2 s): `{"ok":true,"run":{"gearOnPlayer":0,"ownedAtEnd":true,"rows":[{"firstClient":1,"unreadable":0,"client":2,"kind":"start","frames":45,"botId":1}],"spawnedListeners":2,"polish":true,"control":true,"mode":"Duels","seq":1,"killed":0}}`
2. t127Owner { mode = "BedWars" } (7.9 s, Mode nil after): `{"ok":true,"run":{"gearOnPlayer":2,"ownedAtEnd":true,"rows":[{"unreadable":0,"client":0,"kind":"start","frames":45,"botId":2},{"unreadable":0,"client":0,"kind":"start","frames":45,"botId":3},{"unreadable":0,"client":0,"kind":"respawn","frames":45,"botId":2},{"unreadable":0,"client":0,"kind":"respawn","frames":45,"botId":3}],"spawnedListeners":2,"polish":true,"control":false,"mode":"BedWars","seq":2,"killed":2}}`
3. t127Owner { mode = "BedWars" } (7.7 s, Mode nil after): `{"ok":true,"run":{"gearOnPlayer":2,"ownedAtEnd":true,"rows":[{"unreadable":0,"client":0,"kind":"start","frames":45,"botId":4},{"unreadable":0,"client":0,"kind":"start","frames":45,"botId":5},{"unreadable":0,"client":0,"kind":"respawn","frames":45,"botId":5},{"unreadable":0,"client":0,"kind":"respawn","frames":45,"botId":4}],"spawnedListeners":2,"polish":true,"control":false,"mode":"BedWars","seq":3,"killed":2}}`
4. t127Owner { mode = "Duels" } ×4 (0.8 s, 0.9 s, 1.0 s, 0.9 s; Mode nil after):
   - Seq 4-7, each with one start row of 45 frames, client 0 and unreadable 0, ownedAtEnd true. The bots were 6, 7, 8 and 9.
   - Seq 4 as an example: `{"ok":true,"run":{"gearOnPlayer":0,"ownedAtEnd":true,"rows":[{"unreadable":0,"client":0,"kind":"start","frames":45,"botId":6}],"spawnedListeners":2,"polish":true,"control":false,"mode":"Duels","seq":4,"killed":0}}`
5. t127Owner { mode = "Hub" } (4.6 s; afterwards the player stood within 0.00 studs of where it started): `{"ok":true,"run":{"gearOnPlayer":0,"ownedAtEnd":true,"rows":[{"near":15.329370498657227,"unreadable":0,"client":0,"kind":"hub","frames":45,"botId":28},{"near":15.329370498657227,"unreadable":0,"client":0,"kind":"hub","frames":45,"botId":100},{"near":13.374707221984864,"unreadable":0,"client":0,"kind":"hub","frames":45,"botId":176},{"near":13.374707221984864,"unreadable":0,"client":0,"kind":"hub","frames":45,"botId":203}],"near":15,"spawnedListeners":2,"polish":true,"control":false,"mode":"Hub","seq":8,"killed":0}}`
6. check C127 (13:03:40): `{"ok":true,"evidence":"control client=2/45 | Bed Wars starts=4 respawns=4, Duels starts=4, Hub spawns=4 (client=0, player within 15.3 studs): frames=720 client=0 unreadable=0 | player owned 7/7 | polish=true spawnedListeners=2 gearRuns=2 | failed=[]","pass":true,"id":"C127"}`
   - The spec's reason for re-running C127 is that bot capes now carry CapeRow motors. This run did not read whether the sampled bots wore hinged capes (ISSUES #3).

B. C30 (hub walkthrough step 28)
1. metaGrant { cosmetics = { "Cape_Red", "Title_Rookie" } } (13:03:48): `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765}`. Then Cos_Cape read "", Cos_Title "Title_Mythic" and Mode nil.
2. Client chunk (transport): four Remotes.Locker_Equip:FireServer calls, 0.5 s apart: (Cape, Cape_Red), (Title, Title_Rookie), (Title, Title_Completionist), (Cape, Title_Rookie). Afterwards the client read Cos_Cape "Cape_Red" and Cos_Title "Title_Rookie".
3. check C30 (13:04:02): `{"ok":true,"evidence":"Cos_Cape=Cape_Red Cos_Title=Title_Rookie capePart=true title=\"Rookie\" lockerOps=2","pass":true,"id":"C30"}`
   - Same chunk: Cosmetic_Cape is a Model with KitKey Cape_Red and 5 CapeRow motors (the stand-in hinges). CapeJoint Part0 is Torso.

C. C40
- check C40 (2.6 s, 13:04:10): `{"ok":true,"evidence":"schema=3 hatHeight=0.75 indexAll=44 failed=[]","pass":true,"id":"C40"}`
- INDEX_ALL_TOTAL holds at 44.
- C40 put back what was worn: Head_Crown, Cape_Red and Title_Rookie (C30's picks), Outfit "", Skin_Default, Hair_CurlyBlack, Eyes_Green.

D. C50, C51, C52 (CutsceneProbe; evidence forwarded through TestCall clientEvidence; the camera read Custom before and after each)
- C50 (0.5 s, 6005 chars). Head: id C50, stageMissing nil, stalled nil, times 10, mismatch nil. Ack `{"ok":true,"id":"C50"}`.
  - check C50: `{"ok":true,"evidence":"samples=460 times=10 failed=[] first difference: nil","pass":true,"id":"C50"}`
- C51 (0.5 s), ack `{"ok":true,"id":"C51"}`. Reading: `{"id":"C51","touchAfter":true,"fallback":{"Cutscene":false,"Crate2D":true,"Reveal":true},"stageMissing":false,"exits":{"Skip":{"ok":true,"difference":"","enteredStage":true,"midFrame":true},"Character":{"ok":true,"difference":"","enteredStage":true},"Timeout":{"ok":true,"difference":"","enteredStage":true},"NewRoll":{"ok":true,"difference":"","enteredStage":true,"midFrame":true},"Wear":{"ok":true,"difference":"","enteredStage":true},"Mode":{"ok":true,"difference":"","enteredStage":true},"Error":{"ok":true,"difference":"","enteredStage":true,"midFrame":true},"Nice":{"ok":true,"difference":"","enteredStage":true}}}`
  - check C51: `{"ok":true,"evidence":"exits=8 fallback2D=true failed=[]","pass":true,"id":"C51"}`
- C52 (0.00 s), ack `{"ok":true,"id":"C52"}`. Reading: `{"atlas":"rbxassetid://131432723560294","missing":["Cos_Title_Scrapper","Cos_Title_SiteBoss","Cos_Title_Lamplighter","Cos_Title_Trailblazer","Cos_Title_Squire","Cos_Title_Hedgewalker","Cos_Title_Lifeline","Cos_Title_Bulwark"],"v4Cells":31,"fellTo":{"other":0,"hidden":0,"row":0,"v3":0},"v3Live":0,"id":"C52","noCell":[...the 34 below...],"keys":165,"notOnAtlas":[],"counts":{"cube":16,"head":20,"atlas":7,"mesh":106,"rig":8},"onAtlas":31}`
  - check C52 (13:04:41): `{"ok":true,"evidence":"keys=165 mesh=106 cube=16 head=20 rig=8 atlas=7 v3Live=0 v4Only=31 onAtlas=31 row=0 hidden=0 v3=0 other=0 noCell=[Cos_Head_ChampionHat,Cos_Title_Scrapper,Cos_Title_SiteBoss,Cos_Title_Lamplighter,Cos_Title_Trailblazer,Cos_Title_Squire,Cos_Title_Hedgewalker,Cos_Title_Lifeline,Cos_Title_Bulwark,Cos_Cape_Champion,Cos_Outfit_Brawler_ScrappersGi,Cos_Outfit_Builder_SiteOveralls,Cos_Outfit_Miner_LamplightCoveralls,Cos_Outfit_Scout_TrailRanger,Cos_Outfit_Knight_SquiresGambeson,Cos_Outfit_Forager_HedgerowSmock,Cos_Outfit_Medic_FieldMedic,Cos_Outfit_Tank_BulwarkBrigandine,Cos_Head_AcornCap,Cos_Head_StrawSunHat,Cos_Head_Nightcap,Cos_Head_BoleteCap,Cos_Head_TrapperHat,Cos_Head_CaptainsTricorn,Cos_Head_StargazerHat,Cos_Head_AntlerCrown,Cos_Head_EmberLanternCrown,Cos_Head_PrismHalo,Cos_Cape_PlaidCloak,Cos_Cape_Thunder,Cos_Cape_Void,Cos_Cape_Patchwork,Cos_Cape_Banner,Cos_Cape_Frost] missing=[Cos_Title_Scrapper,Cos_Title_SiteBoss,Cos_Title_Lamplighter,Cos_Title_Trailblazer,Cos_Title_Squire,Cos_Title_Hedgewalker,Cos_Title_Lifeline,Cos_Title_Bulwark]","pass":false,"id":"C52"}`
  - The census as the spec has it:
    - keys rose from 149 (K1-8a) to 165, which is +16 Cos_ ids.
    - noCell has 34 entries:
      - Cos_Head_ChampionHat, Cos_Cape_Champion, the 8 Kit titles and the 8 outfits, which are the 18 product-only ids;
      - the 16 SLICE10_WEAR ids, matched one by one against spec :515-545: Head_AcornCap, StrawSunHat, Nightcap, BoleteCap, TrapperHat, CaptainsTricorn, StargazerHat, AntlerCrown, EmberLanternCrown and PrismHalo, then Cape_PlaidCloak, Thunder, Void, Patchwork, Banner and Frost.
    - No other noCell.
    - v3Live 0, v4Only 31 = onAtlas 31, fellTo all 0.
    - The control (v4 cells through the real SetIcon) is unchanged.
    - missing is only the 8 Kit titles (ISSUES #2).

E. Restore before C150
- metaGrant { restore = true } (13:04:55): `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true}`
- Every player attribute I listed then equalled the 13:02:42 baseline: wallet, level, class, Mode nil, every Cos_ (Cape "", Title_Mythic again) and every Pass_. No Dev* attribute.

F. C150 (KitProbe and KitHarness; frame-free half only, because RenderStepped read 0)
1. Start (13:05:34): `ProfileLoaded=true os.time 1794575134 ClassKit_Buy=RemoteEvent DevKitSale=nil DevBundleSale=nil Mode=nil`
2. Shelf C150ShelfShipped and its kitJudge were skipped (needs frames: the Shop and Classes hall panels and the room's chips).
3. kitBegin (1.2 s): `{"ok":true,"devBundleSale":true,"pinned":false,"gems":1000,"eligibleBy":"starter"}`
   - Afterwards DevKitSale true, DevBundleSale true, Gems 1000, AccountLevel 5.
   - Pass_ClassKit_Knight, Builder, Scout, Tank and Medic false; Pass_Bundle_Champion false.
4. C150RoomOutfit, C150RoomHead, C150RoomCape and Shelf C150ShelfSale with its kitJudge were skipped (needs frames: they open the dressing room, with its camera hold and Icon3D cards, and the Shop).
5. C150Unprompted (0.1 s, frame-free; RenderStepped 0/1s in the same chunk): `{"ok":true,"controlFailed":true,"control":{"counted":1},"id":"C150Unprompted","real":{"watched":12,"count":0,"events":[]}}`. Ack `{"ok":true,"id":"C150Unprompted"}`. The camera read Custom.
6. kitGemPath (0.1 s): `{"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: disabled on a stand-in row; junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"}`. Afterwards Mode nil, Gems 780, Pass_ClassKit_Knight true, HubGold 38982.
7. kitReceipts (0.6 s): `{"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 promptedId=3730470072 prompts=1 of 1; switch off disabled, on none; Kits disabled 8/8; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}`
   - Afterwards Pass_Bundle_Champion true, Gems 1280.
   - The prompt went to the stand-in. No Roblox purchase window appeared.
8. check C150 (13:06:00): `{"ok":true,"evidence":"KitMarks 6 of 8; controls=6/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=FAIL config: 6 records x 4 switch states, 720 comparisons, 0 disagree; controls disagree: no eligibility 4, SourceAlways 188, Release1 172; control failed as expected | client: C150Unprompted sent; CONTROL PASSED; failed=[no judgment: send C150ShelfShipped, then kitJudge { id = \"C150ShelfShipped\" }; no judgment: send C150ShelfSale, then kitJudge { id = \"C150ShelfSale\" }] | RoomSource=FAIL config: 20 product-only rows, 0 in the Index; Release 1 rule outfits 0; control failed as expected | client: client; CONTROL PASSED; failed=[no client evidence: run KitProbe RoomOutfit, RoomHead and RoomCape, then clientEvidence C150RoomOutfit, C150RoomHead, C150RoomCape]","pass":false,"id":"C150"}`
   - Proof (VoxelTest KitMarks, Check_C150), read in the same chunk: "6 false".
   - The two "CONTROL PASSED" phrases mean only that no client reading arrived, since the client controls run inside the skipped readings. They are not a control fault (ISSUES #4).
   - Config halves: Shelf "720 comparisons, 0 disagree"; RoomSource "20 product-only rows, 0 in the Index".
9. kitTally, per-mark evidence for the six passing marks:
   - Rows `8 Kits, 0 problems; stand-in outfit in a chest caught=true, stand-in Kit Enabled caught=true, stand-in half flip caught=true; control failed as expected`
   - Ledger `bundle granted/already/granted, +250 Gems a receipt; Kits refused disabled 8/8; control failed as expected`
   - Live: the kitReceipts string above.
   - Class `owning Knight: -220 Gems, Gold +-0; Medic added; ClassKit_Tank classfirst; control failed as expected`
   - GemPath: the kitGemPath string above.
   - Reconcile `records: stand-in id added, chest id refused, non-owner untouched; control failed as expected | live: stand-in added; Title_Squire back at load; control failed as expected`
10. kitEnd (13:06:08): `{"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true},"marks":6}`
    - Afterwards DevKitSale nil, DevBundleSale nil and Mode nil.
    - Every listed player attribute equals the 13:02:42 baseline.
- C151 was not run, as the task says.

CLOSE-OUT IN PLAY (13:06:25):
- TestCall was destroyed.
- Server strays 0: no TestCall, AgentHelpers, WardrobeClone, WearProbe*, VW_*Scratch, C152LeftoverControl or C152Card.
- The player carries no Dev* attribute. Mode nil. VoxelBots empty.
- VoxelTest (play copy) carries ArenaMarks, Check_C127, Check_C150, Check_C30, Check_C40, Check_C50, Check_C51, Check_C52, ChecksFailed, ChecksPassed, KitMarks and WardrobeUi99. These are play-session copies, and Edit afterwards reads WardrobeUi99 only.
- Client at 13:06:33: camera Custom, subject Humanoid, client strays 0, no visible HubPanels child, no TestCall.

LOGS (get_console_output before stop, whole session):
- `[BotHarness] ready (Studio only)`, `[MetaHarness] ready (Studio only)`, `[VoxelWars] Server ready with 6 modes`
- `[ChestCutscene] Players.<player>.PlayerScripts.Controllers.ChestCutscene:899: CutsceneProbe: a planned error`. The player name is replaced here. This is C51's planned Error exit, and it is expected.
- `[ChestCutscene] Assets.Models.Chest_Wood is missing, using the 2D reveal`. This is C51's fallback run, which renames the chest on the client only, and it is expected.
- Nothing else:
  - no error;
  - no [KitAssets] line, because no hidden-template control ran this session;
  - no [ClassKit], StoreService, ReceiptService, KitProbe or KitHarness line;
  - no camera-reset notice;
  - no purchase window.

SCRIPTS CREATED:
- None
SCRIPTS MODIFIED:
- None
REMOTES:
- None. No remote was added or changed. ReplicatedStorage.TestCall was a play-server-only test bridge, destroyed before stop.
INTERFACE CONTRACT:
- N/A
INSTANCES CREATED:
- ReplicatedStorage.TestCall (RemoteFunction, play server only): forwards clientEvidence and kitJudge; destroyed before stop.
- Workspace attribute DevPlayLock "s10-b3b 1794574906" (Edit): claimed and cleared.
ASSETS USED:
- None
SCHEMA MODULE: N/A
FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Scripts unchanged. The recipe is the B3a one: every LuaSourceContainer in dump-scripts' service list, AgentHelpers excluded, one line per script "path|ClassName|bytes|djb2", sorted, joined with "\n", then djb2.
  - Before (13:01:26) and after (13:06:55 UTC), Studio read 146 scripts, 11210 chars, aggregate 3059338621.
  - The same recipe over the committed src-mirror/.mirror-manifest.json gives 146 / 11210 / 3059338621. StatsService reads 40407/1721791440 on both sides.
- [x] Play stopped and get_studio_state reads Edit (Edit only). DevPlayLock was "s10-b3b 1794574906"; it is cleared and now nil.
- [x] No strays in Edit: no TestCall, AgentHelpers, WardrobeClone, WearProbe*, VW_*Scratch or C152LeftoverControl.
  - Workspace, ReplicatedStorage and ServerStorage carry no attributes. VoxelTest holds WardrobeUi99 only, as before.
  - No Dev* attribute is on the player (play) or on VoxelTest (Edit).
- [x] The profile is back at the snapshot baseline.
  - My metaGrant snapshot (13:02:49) was restored by a full replace at 13:04:55 (forgotten true). That restore took back C30's and C40's grants and picks, and C127's Bed Wars meta payouts.
  - kitBegin's own snapshot, taken of that restored profile, was restored by kitEnd (forgotten true).
  - The player attributes read after each restore equal the 13:02:42 baseline.
- [x] Every Studio-only override was reset to nil after use:
  - DevKitSale and DevBundleSale (set by kitBegin, nil after kitEnd);
  - the hub-bots override, which t127Owner Hub resets to nil itself.
  - No Wardrobe RoomOff, AnimationPlayer, Icon3D, UIKit, Wear or PolicyGate override was used.
- [x] Edit world unchanged: 2012 Workspace BaseParts; Wearables 38 templates, 204 parts, 38 KitStandIn.
- [x] Every check ran once; none was retried.
- [ ] Owned.Cosmetics was not dumped key by key.
  The proof is the two full-replace restores plus the attribute reads. No field-level diff of the final profile was read.
- [ ] C150 8/8 was not reached: 6 of 8, with the frame-dependent readings skipped (display asleep).

ISSUES (no game defect found):
#1 [MEDIUM]: C150 is at 6 of 8, pending frames. The display slept through the whole session.
Location: Client RenderStepped 0/1s at 13:02:02, 13:05:01, 13:05:45 and 13:06:33 (Heartbeat 60, viewport 1x1). PC idle 1110 s at 13:01:39 and 1333 s at 13:05:22; AC display timeout 900 s.
Expected: C150 8 of 8 by the K3a method.   Actual: KitMarks 6 of 8. Rows, Ledger, Live, Class, GemPath and Reconcile pass; Shelf and RoomSource lack their client readings.
- Skipped, needing frames: C150ShelfShipped with its kitJudge, C150RoomOutfit, C150RoomHead, C150RoomCape, and C150ShelfSale with its kitJudge.
- Run frame-free: C127, C30, C40, C50, C51, C52, C150Unprompted, kitBegin, kitGemPath, kitReceipts, check C150 and kitEnd.
Impact: none on players. Test logistics only. B3's "C150 8/8" stays open.
Fix: Game Master. Run the C150 block again in a session with the display awake, about 3 minutes. Each step is one call:
1. ShelfShipped, clientEvidence and kitJudge, before kitBegin.
2. kitBegin.
3. RoomOutfit, RoomHead and RoomCape, each with clientEvidence.
4. ShelfSale, clientEvidence and kitJudge.
5. Unprompted.
6. kitGemPath.
7. kitReceipts.
8. check C150.
9. kitEnd.
Read the camera after each room reading. This run sends no wake request to anyone.

#2 [LOW, the known R2-C52, nothing new]: C52 has the 8 Kit titles in missing as well as in noCell.
Location: CutsceneProbe runC52 (missing = no Icon3D kind and no IconRects cell); MetaHarness CHECKS.C52; IconRects ATLAS_V6 "" and KIT_CELLS {}.
Expected (task): noCell 34 and no missing id.   Actual: noCell is exactly the 34 expected. missing is Cos_Title_Scrapper, SiteBoss, Lamplighter, Trailblazer, Squire, Hedgewalker, Lifeline and Bulwark. These are the same 8 that R2-C52 has recorded since K1 ("and the 8 titles as missing").
- The 26 wear ids are not missing, because Icon3D gives them a mesh kind.
- The 8 titles have neither a kind nor a cell until atlas-v6's 8 title cells (decision 17).
Impact: Studio check only. No live player sees these rows.
Fix: none now. D3 (atlas-v6 with the 8 title cells) clears both lists; expect noCell 0 and missing 0 then.

#3 [LOW, not confirmed]: C127 passed, but this run did not read whether the sampled bots wore hinged capes.
Location: BotHarness t127Owner (rows carry no cape data); spec :587 "C127 (bot capes now carry CapeRow motors: network ownership)".
Expected: the spec says the bot capes now carry CapeRow motors, which is the reason for the re-run.   Actual: 720 frames, client 0 and owned 7/7 across Bed Wars, Duels and Hub spawns. The player's worn Cape_Red stand-in does carry 5 CapeRow motors (read at C30). The bots' capes were not counted.
Impact: none known. The ownership result holds for whatever the bots wore.
Fix: optional, luau-scripter test note. At the next C127 run, count CapeRow motors on one Hub bot's Cosmetic_Cape in the same session.

#4 [LOW, test wording]: with no client reading sent, C150's Shelf and RoomSource client halves print "CONTROL PASSED".
Location: KitHarness check C150 evidence: Shelf "client: C150Unprompted sent; CONTROL PASSED; failed=[no judgment ...]", RoomSource "client: client; CONTROL PASSED; failed=[no client evidence ...]".
Expected: a plain "not sent".   Actual: "CONTROL PASSED", which a reader can take for a control fault.
Impact: none. The mark fails either way, and failed=[...] names the missing readings.
Fix: optional, luau-scripter (test code). Word the client half as "client readings not sent" when no reading arrived.

PLAY SESSION STOPPED: yes
WAITING ON AIDEN:
- None new. C150's frame-dependent readings need a session with the display awake. That is test logistics, not a gate, and this run asks no one to wake it. Ask V (the save after the stand-in session) and Ask U are already filed and are Aiden's.

TOTAL: 0 scripts, 0 lines (checks only)
READY FOR REVIEW
