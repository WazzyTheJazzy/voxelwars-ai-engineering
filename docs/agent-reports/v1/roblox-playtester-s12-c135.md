=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, session part 1 of 3 (build order step 6), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s12-c135.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md
Task: Slice 12 eight tests plus PLAY-TEST WALKTHROUGH steps 1-12 (C135); step 13 reruns and the computer-player walkthrough not run (parts 2 and 3)
Foreman gate: PASS (mirror-gate on a5af3223: 155 scripts, digest 3143621453)
Change scope: CODE (verification only)

MANIFEST: 155 scripts (3 new: LootRules 458 L, LootProbe 1085 L, LootHarness 2448 L), 43 remotes at boot (no new remote), 12 Index pages, 2 chests (Wood 43 / Gem 53 rows), 1 ui/36 sheet (ItemsSheet, ItemOddsRow template, 2 SeeItemsButtons), 12 C135 marks, part budget 5000 (actual 2012)

Test 1. Game Structure:        PASS
   Edit before play: scripts 155 (Script 1, LocalScript 2, ModuleScript 152), digest 3143621453, DevPlayLock nil, no AgentHelpers, VoxelTest present, no CosFx_* or wisp. HubPanels.CratesPanel.ItemsSheet (Frame, Visible false) and HubPanels.Templates.ItemOddsRow exist. After boot: Remotes folder 43, HarnessCall present, Workspace.Map present.
Test 2. Scripts Substance:     PASS
   0 NO-STRICT, 0 TODO/FIXME/PLACEHOLDER, 0 near-empty across 155 scripts. New LootRules 458 L, LootProbe 1085 L, LootHarness 2448 L.
Test 3. RemoteEvents:          PASS
   No new remote: Net.luau last changed in Slice 11 (commit 007b4972, before Slice 12). Store_Buy: handler StoreService (OnServerEvent, rate guard); callers MetaUI (sheet BuyButton at line 1852, featured offer at 2285) and Wardrobe (line 1131), payload one offerId string. Crate_Open answers Error code "closed" for a closed chest (CrateService line 142). Meta_Result is the server-to-client answer. Not observed: a Roll on my own Meta_Result listener (it caught nothing; see session conditions), so the Roll was judged from the reveal and the wallet.
Test 4. World/Spatial/Path:    PASS
   No world change this slice. Crates and Index HubStation anchors reached by character_navigation (CrateStage.PromptAnchor, IndexLibrary.PromptAnchor), E opened both panels (geometric/observed). Parts 2012, unanchored 0.
Test 5. UI Structure:          PASS
   ItemsSheet Size {0.96,0},{0.96,0} (Scale), Title/CloseButton/PityLine/Note/List all Scale sized; no TextBox in ItemsSheet or HubPanels. ItemOddsRow BuyButton 52 px tall x 185 px wide live (>= 44). Row Icon 44x44. Both SeeItemsButtons exist (Wood, Gem), shown in play. CloseButton restyling (today's saved styling) present and clickable.
Test 6. Tags/Config Wiring:    PASS
   Runtime: t135Begin pools Wood 43, Gem 53. Sheet showed 53 ItemOddsRow_* (Kill_Yeet 7.00%, Head_PrismHalo 0.17%). C135 Pools, Odds, Sources and LiveParity marks pass (Validate and Unsourced empty). Index: 12 pages listed in order Classes, Head, NameColor, Title, Frame, KillMessage, DropTrail, Cape, KillFx, Aura, WinFx, All; counts 8/15/5/6/4/5/10/12/6/5/5/81. Meta.Workshop present (MetaConfig 2386), Wood.PolicyBlocked true (MetaConfig 2310; "Chests are closed in your region" shown under restriction). ui/36 instances exist. Remotes count 43, unchanged.
Test 7. Performance/Content:   PASS (partial: see note)
   Parts 2012/5000. GraphicsTexture 92.5 MB at hub baseline and peak 92.5 MB while LootProbe C135Reveal played KillFx_Thunder, WinFx_Beam, Aura_Ember, Trail_Storm and KillFx_Poof reveals; 92.9 MB with the Gem sheet open (53 rows, 53 icons) (limit 150 MB). Enabled emitters in Workspace with the sheet open: 26, combined Rate 75 (cap 80 default). Probe live-particle readings per case: worst 18.87 / 26.87 / 5.87 / 23.87 / 19.74 against cap 120, over 0. NOT measured: the specified scene 3 case (KillFx_Star then WinFx_Fireworks won): I cannot force a win without requiring game modules; that is C134's walkthrough (part 2).
Test 8. Server Boots Clean:    PASS
   Play start: Server and Client datamodels; ProfileLoaded true; boot chunk: remotes 43, HarnessCall and Workspace.Map found, nothing missing. Console: 0 errors from game scripts. Warnings: two ContentId "No asset content representation found" lines repeated 3 times (ids 84294943038494, 123761534607124 = MetaConfig SheetIds; the known buglist S67-3), and 5 "[ChestCutscene] no 3D model for <id>, showing its icon" lines (KillFx_Thunder, KillFx_Poof, WinFx_Beam, Aura_Ember, Trail_Storm; emitted by the Reveal probe). One "AssistantCommand ... attempt to concatenate" line was a bug in my own query chunk, not the game. No `[Meta] crate pool empty`, `[Loot]` or `[MetaUI]` warning. Play stopped: yes; get_studio_state Edit.

STATS:
- Parts: 2012 / 5000
- Scripts: 155 (Script 1, LocalScript 2, ModuleScript 152)
- Remotes: 43 found at boot / unchanged from Slice 11 (no new)
- Zones: not changed this slice
- Tags: not re-audited this slice (no change)
- Sounds: not scanned   Emitters: 26 enabled (hub, sheet open), combined Rate 75 / 80, max Rate not read   Bad asset ids: not scanned
- Console at boot: 0 errors, 2 warning kinds (ContentId S67-3; ChestCutscene no-3D-model, probe-time)
- Studio calls used: about 60

C135 (t135Begin through t135End)
 Evidence read: "LootMarks 11 of 12; controls=12/12 failed as expected" (check ok, pass false)
 Mark  1 Pools       server  control failed: yes  PASS
 Mark  2 Odds        server  control failed: yes  PASS
 Mark  3 Rolls       server  control failed: yes  PASS (Random.new(7), within tolerances)
 Mark  4 Pity        server  control failed: yes  PASS
 Mark  5 Season      server  control failed: yes  PASS
 Mark  6 Policy      server  control failed: yes  PASS
 Mark  7 Workshop    server  control failed: yes  PASS
 Mark  8 Index       server+client (C135Index ok true, control failed true, Head "Rewards claimed", 12 pages)  PASS
 Mark  9 Reveal      client (C135Reveal ok false, control failed true)  FAIL
 Mark 10 Sheet       client (C135Sheet ok true, control differs 53 failed true)  PASS
 Mark 11 Sources     server  control failed: yes  PASS
 Mark 12 LiveParity  server  control failed: yes  PASS
 ServerStorage.VoxelTest LootMarks read-back (Server, right after check) = 11, not 12. Proof NOT met. controls 12/12 failed as expected (met).
 t135End: { ok = true, restored = true, restore = "ok", differences = {} }; Gems back to 610.

Walkthrough steps 1-12 as run
 1 Edit state/lock/digest ok; Studio was not the foreground window (see conditions); no AgentHelpers (not installed).
 2 ProfileLoaded true, no Meta/Loot/MetaUI warnings.
 3 t135Begin ok, pools 43/53.
 4 E at Crates anchor: CratesPanel visible, Gem OddsTable.Header "Chance per open · tap for every item" (= Crates.Copy.OddsHeaderMore), SeeItemsButton visible.
 5 Sheet visible within 0.5 s, 53 rows, Kill_Yeet 7.00%, Head_PrismHalo 0.17%; C135Sheet ok.
 6 Gem open by click: reveal CROWN LEGENDARY (Head_Crown, in the Gem pool, duplicate: Gems -100 + Legendary refund 100 = 3610 net, as the code does); NiceButton visible and clicked. My own Meta_Result listener caught no event, so the "one Roll with crateId Gem" was inferred from the reveal and wallet, not observed on the remote.
 7 C135Reveal ran: FAIL (below).
 8 Policy false: both cards BlockedNote true, OpenButton false (panel reopened first; the 1 s timing was not separately timed). Sheet title "Workshop: buy any Gem Chest item", Head_PrismHalo button "Buy 500 Gems". First click missed (the row was scrolled out of the list; I scrolled the list by script and clicked again): Gems -500, row reads "Owned". Owned.Cosmetics.Head_PrismHalo was read through the row, not the profile.
 9 t135Policy {} restore: PaidRandomAllowed true, known true.
 10 Index: KillFxTab clicked; after t135Owned 3 ids the Progress text "Kill Effect: 3 / 6 found" and ClaimButton visible; click: Gems +10 and the claim button hidden; IndexClaimed.KillFx = 1 shown by the probe's "claimed". C135Index ok.
 11 check C135: pass false (11 of 12).
 12 t135End: restored true.
 Evidence relay note: the Sheet, Reveal and Index client JSONs were trimmed (large lists dropped; fails, counts, control and ok kept as the probes returned them) before clientEvidence, because they are too large to paste. Reveal's fails were summarised into one line.

ISSUES FOUND: 1

#1 [HIGH]: C135 mark 9 Reveal fails: every Gem effect case differs from the NoFxReveal baseline at all five pre-lid frames
Location: StarterPlayer.StarterPlayerScripts.Controllers.LootProbe (c135Reveal / revealCase / preLid, lines about 719 and 850-870) against Controllers.ChestCutscene (fxSlotOf line 766, _Snapshot line 2119)
Expected: frames before LidOpen equal the baseline (spec mark 9), for KillFx_Thunder, WinFx_Beam, Aura_Ember, Trail_Storm (Gem) and KillFx_Poof (Wood)
Actual: C135Reveal ok=false, control.failed=true (made 0), 20 fails, repeated on a second run (deterministic): for the four Gem cases the preLid snapshot at 0.1, 0.35, 0.6, 0.85, 0.99 of LidOpen (0.22, 0.77, 1.32, 1.87, 2.18 s) differs from the Gem baseline; the Wood case KillFx_Poof passes. All other reveal facts read right: card from the v7 cell (atlas rbxassetid://74498086087950, cells [320,768] [960,768] [640,768] [0,768] [64,768]), kill holders 4 and 3 with worst error 0, wisp width 2.2 template 2.2 moved 2.33 studs, replays 1 for kill and win, live worst 26.87 against cap 120, after-close room 0, wisp false, town resumed in 0.00007 s, Head_PrismHalo stand true and fx false. The Gem baseline is taken once with KillFx_Thunder and shared by the four Gem ids; Thunder fails against its own baseline too, so the cause is either a real pre-lid difference between an effect reveal and a NoFxReveal run on the Gem chest (cue, sound, stage census or chest part text in _Snapshot) or the probe's baseline taken in a state that differs from the later runs. I could not read which snapshot line differs without requiring game modules.
Impact: C135 stays 11/12 and "LootMarks = 12" cannot be proven; Slice 12 complete is blocked. No player-visible fault was seen (nothing leaked, scene closed clean).
Fix: luau-scripter — print the first differing _Snapshot line per frame in LootProbe revealCase (or compare per-id baselines), decide with the reviewer whether the effect reveal may change a pre-lid frame (then fix the probe) or must not (then fix ChestCutscene), re-run C135Reveal.

WAITING ON AIDEN:
- None

Session conditions
 - Foreground at the first check (before the play start, 16:2x local): "Claude" (the Claude app), not Studio; Studio was open and not minimised. Processes: RobloxStudioBeta, RobloxPlayerBeta pid 6564 with no window (CPU 656.98 to 658.69 s over about 4 minutes, idle leftover), Steam and Epic launchers, no game process, Discord, Opera, Spotify only. I did not recheck the foreground during play; I did not touch any process or window.
 - RenderStepped 15 per second in the Client (viewport 2554x1153); frames ran, so the full walkthrough was run.
 - No MCP timeout and no studio_id change (0623995e-...c4 throughout).
 - DevPlayLock set to "s12-c135 1795018616" before play, cleared after play stopped; Edit read: nil.
 - Controls were not slowed by the 15 fps render (Reveal uses Seek, deterministic).
 - End state proved in Edit: play stopped (Edit), scripts 155, digest 3143621453, DevPlayLock nil, no CosFx_* or CutsceneTrailWisp in Workspace or Terrain, no AgentHelpers, parts 2012 unanchored 0. Nothing saved or published.
 - Not run: step 13 reruns (C40, C27-C29, C50, C51, C52, C123, C130, C133, C134, C152, C153) and the computer-player walkthrough. No Robux prompt appeared; no abort condition hit (pools 43/53, 12 controls failed, Workshop sold only under policy false).
 - Test 7 scene 3 (KillFx_Star then WinFx_Fireworks) not measured; see Test 7.

VERDICT: NEEDS FIXES
