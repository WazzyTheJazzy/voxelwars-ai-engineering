=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", play proof of build steps K1 (Class Kits, server half) and 8a (kit art resolver), plus three LOW review fixes
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). Re-listed first and unchanged; Edit mode, 134 scripts.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k1-8a-play.md
Architecture: T-Interactive/games/voxelwars/architecture-kit.md (8a); reports/v1/roblox-architect-class-kits.md + reports/v1/game-master-class-kits-amendments.md (K1); play lists from reports/v1/luau-scripter-k1.md and reports/v1/luau-scripter-8a.md; fixes from reports/v1/luau-reviewer-k1-8a.md
Mode: B targeted fixes (review #2, #3, #4), then one play session
Task: apply review fixes #2-#4 in Edit, then prove K1 (steps 1-10), 8a (steps 1-16) and the regression set in one play session.
Filed: by the Game Master from the scripter's returned message (2026-11-11); the scripter's harness rule forbade writing report files. Game Master check after the run: Studio in Edit, DevPlayLock nil, no Remotes/Wearables/AgentHelpers in Edit, 134 scripts, the three edited harnesses at the hashes below; mirrored (mirror-gate PASSED, 134 scripts, 2026-11-11T23:43:05Z).

HEADLINE
- Part 1 is done. All three fixes are in. Before each write, the Source matched the mirror's hash, and each write was refused unless the result matched a locally built, StyLua- and Selene-clean file.
- K1 passes as expected. KitMarks = 6. C150 reads "KitMarks 6 of 8", with Hidden and RoomSource "not built (K2)". Rows, Ledger, Live, Class, GemPath and Reconcile all pass.
- 8a passes fully. KitArtMarks = 8 and controls = 8/8. C130 passes.
- Regressions passing: C30, C31, C33, C40, C46, C47, C50, C51, C62, C81 and C127. c114Gear's on-state reading is as expected.
- C52 fails exactly as predicted (the 18 product-only ids). Nothing was changed.
- Not finished, because the display went to sleep mid-session (Aiden idle about 15 minutes; RenderStepped 0 while Heartbeat 60; the PC was not locked). C125 reached 4 of 9 marks; C53's shop half, C87 and C89 were not run. All of these are PENDING FRAMES (ISSUES #1).
- Clean finish. Play stopped and get_studio_state shows Edit. The DevPlayLock is cleared. All 134 scripts in Studio match the expected tree.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 134032 / 4075266164 -> 134210 bytes / djb2 2392078955). Review #2: KitHarness loaded with FindFirstChild + IsA("ModuleScript") inside the warn-only pcall, plus `else warn("[MetaHarness] KitHarness is missing; C150 is not registered")`; the review's replacement text pasted as-is. [surgical]
- ServerStorage.VoxelTest.KitHarness (ModuleScript, 43753 / 4062282467 -> 43859 bytes / djb2 754944267). Review #3: `local POLL_SECONDS = 0.1 -- waitFor's test interval` after `local FAIL_LIST_MAX = 8`, and `task.wait(POLL_SECONDS)`. Review #4: kitBegin runs `table.clear(opsLog)` and `table.clear(resultLog)` directly after `table.clear(marks)`. [surgical]
- ServerStorage.VoxelTest.KitArtHarness (ModuleScript, 47037 / 1744364636 -> 47098 bytes / djb2 3195068781). Review #3, the same constant and wait. [surgical]
- Nothing else touched. Review issue #1 is left for K2.

REMOTES:
- None added, changed or removed in Studio.
- Play-session only: ReplicatedStorage._ScripterProbeBridge (RemoteEvent), created by a Server chunk to hand probe JSON strings unchanged from the Client chunk to HarnessCall "clientEvidence"; destroyed before the stop; Edit has none.

INSTANCES CREATED:
- None persist. Edit: the DevPlayLock attribute "k1-8a-proof 1794439608", set at 23:26:48Z and cleared after the stop.

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged: 40407 / 1721791440)

FIXES APPLIED:
- #2 [LOW] MetaHarness — VERIFIED: pre-write Source = mirror; post-write 134210 / 2392078955 = local file; new block at 4173-4186; `WaitForChild("KitHarness")` count 0. In play: "[MetaHarness] ready", no KitHarness warn, C150 registered.
- #3 [LOW] KitHarness and KitArtHarness — VERIFIED: POLL_SECONDS line 1, `task.wait(POLL_SECONDS)` 1, `task.wait(0.1)` 0 in each; tails `return KitHarness` / `return KitArtHarness`.
- #4 [LOW] KitHarness — VERIFIED: `table.clear(marks) / table.clear(opsLog) / table.clear(resultLog) / run.active = true` present once; in play kitBegin, kitGemPath, kitReceipts and C150 all passed.
- Scratch copies: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\k18aplay\edited\ (StyLua --check exit 0; Selene 0/0).

VERIFICATION:
- [x] Every script read back after writing; --!strict on line 1. Final Edit pass: 134 scripts; djb2 of the sorted "path|bytes|djb2" rows = 468115962 = the ad48b5ef manifest with the 3 new hashes substituted.
- [x] R1: no remote changed; ClassKit_Buy R1-pending until K2 (review #1).
- [x] R2: ProcessReceipt assignments 1 (ReceiptService unchanged, 3331 / 2982299489). No purchase prompt appeared.
- [x] E3/E4/E5: no handler or DataStore code touched; SCHEMA_VERSION = 3.
- [x] Instances: Edit after the stop shows no Remotes folder, no bridge, no Assets.Wearables, no AgentHelpers, 0 VoxelTest attributes, DevPlayLock nil.

PRECONDITIONS (all met before play)
- Studio re-listed, same id; Edit only.
- Foreground 23:26 UTC: RobloxStudioBeta "VoxelWars - Roblox Studio"; idle 448 s; no game process; RobloxPlayerBeta pid 47732 windowless leftover; Steam open with no game.
- Studio drawing: Edit RenderStepped 31/s, viewport 1651x1153; after start, Client RenderStepped 30/s.
- DevPlayLock nil before; claimed "k1-8a-proof 1794439608".
- 8a abort list: none true (KitAssets, KitArt, KitArtHarness present; KitArt.Wearables 38; no Assets.Wearables in Edit; t130Begin enabled true; no purchase prompt; no "[Main] KitArt boot copy failed").

PLAY SESSION: start about 23:26:50Z, stop about 23:39Z (about 12.5 minutes; time box 25)
H = `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke` (Server).

K1 play list:
1. start_stop_play true. ProfileLoaded true; Assets.Wearables 38 at run time. Console: "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)", "[VoxelWars] Server ready with 6 modes"; none of "[ClassKit] ... has no Cosmetics row", "KitHarness failed to start", "KitHarness is missing", "[KitArt]", "[KitAssets]".
3. H("metaPing") -> {"ok":true,"profileLoaded":true,"persistent":true,"schema":3}
4. H("kitBegin") -> {"ok":true,"gems":1000}; DevKitSale = true.
5. H("kitGemPath") -> {"ok":true,"pass":true,"evidence":"records: 5 refusals read; control failed as expected | live: junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected"} (owned and inmatch run inside the mark, fails empty).
6. H("kitReceipts") -> {"ok":true,"evidence":"granted=1 replayed=1 changedOnReplay=0 prompts=0; control failed as expected","replayed":1,"pass":true,"changedOnReplay":0,"granted":1}; Pass_Bundle_Champion = true.
7. H("check",{id="C150"}) -> {"ok":true,"evidence":"KitMarks 6 of 8; controls=6/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Hidden=not built (K2) | RoomSource=not built (K2)","pass":false,"id":"C150"}. KitMarks = 6.
8. H("kitEnd") -> {"ok":true,"restore":{"ok":true,"AccountLevel":5,"HubGold":38936,"Gems":2465,"Xp":1682,"forgotten":true},"marks":6}; DevKitSale nil.
9. Regressions below. C29 was not in this task's set and was not run.

8a play list:
1. Boot console clean.
2. H("t130Begin") -> ok true, enabled true, theme true, boot {"ms":2.24,"ran":true,"skippedStandIns":0,"families":{"Wearables":108}}, saved {"Head":"Head_Crown","Cape":""}.
3. character_navigation to Workspace.Map.LockerBooth.PromptAnchor; a real E opened LockerPanel.
4. Real clicks HeadTab, HatChip, ItemCard_Head_Beanie: Cos_Head = "Head_Beanie"; Cosmetic_Head is a Model with KitKey "Head_Beanie", KitStandIn true.
5. Real clicks CapeTab, ItemCard_Cape_Red: Cos_Cape = "Cape_Red"; Cosmetic_Cape a Model with KitKey "Cape_Red"; CapeJoint Part0 = Torso, Part1 = Handle.
6. Client "C130Client" -> enabled true; sites.bowScale 0.5; wear.hiddenMount false; wear.mounted 7 = wear.kitKeyed 7; rollback.offDiff 0 (keys 233, differ 28, headCape 28, themeOk true); serverOnly.serverStorage 0, control 1, armor 0, assetsArmor false; site probes all true; boot.names = the 38 stand-ins.
7. A real Q closed the Locker.
8. Arrow site: C130ArrowArm armed; H("t130Arrow") ok id 990001; C130ArrowRead {"seen":true,"probe":true}.
9. H("t130Server") in 0.9 s, inHub true; Families, Sites, Templates, Boot, WearOnly, Rows and Rollback pass with controlFailed true; ServerOnly pass with its control on the client.
10. Client "C130Worn" -> {"enabled":true,"head":{"worn":true,"kitKey":"Head_Beanie","model":true},"cape":{"worn":true,"kitKey":"Cape_Red","model":true},"bots":{"kit":4,"worn":4,"rigs":2}}.
11. H("t130Tally") -> {"ok":true,"of":8,"controls":8,"marks":8}. Per mark:
    - ServerOnly: "server: fails [] | client ServerStorage 0, Armor 0, Assets.Armor false, control 1"
    - WearOnly: "2 hub bots, 4 bot pieces; hidden: none true, warned true, back true; fails []; control: switch off hat MeshPart | client cards 7 mounted 7 kit 7 hidden false; worn Head_Beanie/Cape_Red bots 4/4"
    - Rollback: "233 keys, off identity fails 0 []; theme true; control: on differs on 28 of 28 Head and Cape keys | client 233 keys, off fails 0, on differs 28 of 28"
    - Templates: "validate 0 []; stand-ins 38; missing 0 []; control problems 2"
    - Boot: "ran true, 38 Wearables templates, 108 parts; fails []; control found 2 | client names match"
    - Rows: "rows problems 0 []; census fails 0 []; control flagged 37 of 37 items, 1 row problems"
    - Sites: "prop true, sword true, bow true; fails []; control: switch off, sword probe false | client item true hat Head_Beanie cape Cape_Red prop true bow true/0.5 chest true/true item Head_Beanie/Cape_Red preload true/true arrow true/true"
    - Families: "14 keys on and off, fails []; control: Fallback Wearables gives Head_C Models.Head_C"
12. H("c114Kit",{start=false}) -> {"ok":true,"wornKit":6,"fails":["KitAssets.Enabled","the boot copy ran","Assets has Wearables","kit Models in Workspace 6"],"enabled":true,"pass":false,"polish":true} (the expected on-state answer).
13. H("check",{id="C130"}) -> {"ok":true,"evidence":"KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass","pass":true,"id":"C130"}. KitArtMarks = 8.
14. H("t130End") -> {"ok":true,"restored":{"Cape":"","Head":"Head_Crown"},"marks":8,"probesLeft":0}; hub bots override reset.

REGRESSION SET
PASS:
- C31: "first=PurchaseGranted second=PurchaseGranted Gems +100 ledger=true".
- C46: "ledger granted/already/granted live +100 race +200 prompts=0 wasOwned=true failed=[]".
- C47: "temporary rows=6 prompts on them=0 control prompts=1 failed=[]".
- C40: "schema=3 hatHeight=0.75 indexAll=44 failed=[]" (the kit Handle 0.75 above the head centre, inside [0.5, 2.25]; Index total still 44).
- C30: "Cos_Cape=Cape_Red Cos_Title=Title_Rookie capePart=true title="Rookie" lockerOps=2" (the cape is a kit Model, CapeJoint Part0 = Torso).
- C33: "IndexClaimed.Head=1 Gems delta=10 unseen Head ids=0 Badge_Index=2"; metaGrant restore put back class Builder, Head_Crown and Title_Mythic.
- C50: "samples=460 times=10 failed=[] first difference: nil".
- C51: "exits=8 fallback2D=true failed=[]".
- C62: "parts=2 item=IronSword followed=GoldenApple bodyHidden=50/50 shownBody=[] ms=0.060 failed=[]".
- C81: "item=IronSword handle=0.44,-0.62 tip=0.63,0.41 flat=63.2deg side=0.45 widest=0.79 nearest=0.222 deepest=0.779 bow limbs=19.3deg flat=56.1deg side=0.56 fist=-0.55 widest=0.68 full head=0.05,-0.08 failed=[]".
- C127: "control client=3/45 | Bed Wars starts=4 respawns=4, Duels starts=4, Hub spawns=4 (client=0, player within 15.2 studs): frames=720 client=0 unreadable=0 | player owned 7/7 | polish=true spawnedListeners=2 gearRuns=2 | failed=[]".
AS EXPECTED (on-state reading):
- c114Gear {start=false}: {"ok":true,"pass":false,"polish":true,"worn":23,"clientEvidence":false,...}.
FAIL, AS PREDICTED (not changed):
- C52: {"ok":true,"evidence":"keys=149 mesh=90 cube=16 head=20 rig=8 atlas=7 v3Live=0 v4Only=31 onAtlas=31 row=0 hidden=0 v3=0 other=0 noCell=[Cos_Head_ChampionHat,Cos_Title_Scrapper,Cos_Title_SiteBoss,Cos_Title_Lamplighter,Cos_Title_Trailblazer,Cos_Title_Squire,Cos_Title_Hedgewalker,Cos_Title_Lifeline,Cos_Title_Bulwark,Cos_Cape_Champion,Cos_Outfit_Brawler_ScrappersGi,Cos_Outfit_Builder_SiteOveralls,Cos_Outfit_Miner_LamplightCoveralls,Cos_Outfit_Scout_TrailRanger,Cos_Outfit_Knight_SquiresGambeson,Cos_Outfit_Forager_HedgerowSmock,Cos_Outfit_Medic_FieldMedic,Cos_Outfit_Tank_BulwarkBrigandine] missing=[Cos_Title_Scrapper,Cos_Title_SiteBoss,Cos_Title_Lamplighter,Cos_Title_Trailblazer,Cos_Title_Squire,Cos_Title_Hedgewalker,Cos_Title_Lifeline,Cos_Title_Bulwark]","pass":false,"id":"C52"}
INCOMPLETE (PENDING FRAMES):
- C53: panels half ("C53" in the hub, liveAfter 0, rigsAfter 0) and hotbar half ("C53Hotbar": filled 2, changed true, loopFrames 0, peakLive 2) collected; the shop half needs the Bed Wars ShopPrompt on screen and a real E.
- C125: GearMarks 4 of 9 (Rows, Mannequins, Redress, Match pass; Hub, Cards, Trial, Hat, FirstPerson not run). At Bay_Knight two real E presses and one hold opened nothing; RenderStepped then read 0 with Heartbeat 60, idle 1114 s; prompts are not live without frames. t125End restored look, class and wallet.
NOT RUN (PENDING FRAMES): C87 (held mouse input across BowRow moments), C89 (Training via its gate prompt, tRun bowFlight, C89Client).

CONSOLE (whole session): the three ready lines; "[KitAssets] no Wearables template Head_Beanie" twice (expected: WearOnly's hidden-template step, server and client); C51's planned-error exit and its 2D fallback line (expected). None of "[KitArt]", "[Main] KitArt boot copy failed", "KitArtHarness failed to start", "KitHarness failed to start", "KitHarness is missing", "[ClassKit]", "[ClassGear] no template", a second ProcessReceipt, or "Unknown remote".

STUDIO TEST PROFILE (Studio store "VoxelWarsStats_Studio_v1" only): Gems 2465 -> 2765 (C31/C46 receipt tests); HubGold +46 (meta Duels for C62/C81); Head_Beanie and Cape_Red stay owned; Equipped back to Head_Crown, no cape, Title_Mythic, class Builder. The live store was never touched.

PLAY SESSION STOPPED: yes (get_studio_state: Edit only)
DevPlayLock cleared: yes.

ISSUES:
#1 [MEDIUM]: The display went to sleep mid-session, so the frame-dependent regressions are PENDING FRAMES. Frames stopped at about 900 s idle (about 23:34Z), a 15-minute display timeout; Studio in front, not minimised, no LogonUI. Not a game defect. Fix: Game Master — rerun with the display awake (ask Aiden; no Studio restart): C125 (t125Begin {final=true}, then steps 2-12 of architecture-gear.md 1243-1264 with the camera live), C53Shop (harness Bed Wars, camera on the ShopPrompt, a real E, Run("C53Shop"); re-collect panels and hotbar in the new session), C87 (luau-scripter-polish-bow.md row C87), C89 (Training, tRun {drive="bowFlight"}, tPoll, C89Client, check C89).
#2 [MEDIUM]: C52 reports the 18 new product-only ids (known: K1 issue #2). Fix: architect / experience-designer — atlas cells for the outfits and Champion items and title cells, or an explicit C52 rule for product-only rows.
#3 [LOW]: C150 is capped at 6 of 8 until K2 (known: review #1). Fix: luau-scripter in K2, before K3, before af6cdc2a merges, before any stage.
#4 [LOW]: Unconfirmed camera observation after the Duels: MouseBehavior read LockCenter in the hub with the camera 1583 studs from the head, very likely because frames had already stopped. Fix: none now; glance at the hub camera after a Duels death on the rerun.

WAITING ON AIDEN:
- studio_ui: save the VoxelWars place once 8a's play proof is complete (KitAssets, KitArt, KitArtHarness, the ten lookups, CosmeticService's guards, the 38 stand-ins, and today's three harness edits). Nothing was saved or published; the MCP cannot.
- studio_ui: ask 45, one Studio test purchase of the Champion Bundle after K3 turns its row on.
- Not a gate, a request: keep the display awake for the frame-dependent rerun.

TOTAL: 3 scripts modified (0 created), +9 lines net
READY FOR REVIEW
