<!-- Filed by the Game Master from roblox-playtester's returned message (it wrote no file this run). 2026-11-18. Verbatim in substance. -->

=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, fix round 1 recheck, 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), unchanged all run
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s12-fix1-recheck.md
Architecture: roblox-architect-slice12-loot.md (C135) and roblox-architect-slice11-vfx.md (C134)
Task: A first-reveal watch, B C135 on the new build, C C134 on the new build
Foreman gate: PASS (mirror-gate b5c07d1f: 155 scripts, all gates 0)
Change scope: CODE (verification only; no edit, save or publish)

MANIFEST: 155 scripts, digest 2611656116, 43 remotes, pools Wood 43 / Gem 53, 12 C135 marks, 12 C134 marks.

Test 1. Game Structure: PASS. Edit before play: scripts=155, digest=2611656116, DevPlayLock nil, no AgentHelpers. After boot: 43 remotes, ProfileLoaded true, pools 43/53.
Test 2. Scripts Substance: PASS. The two changed test scripts (LootProbe and FxHarness) ran live with no script error. The digest matches the expected value.
Test 3. RemoteEvents: PASS. Crate_Open fired by real click (Gem x1). Meta_Result listener caught ["Roll", Head_StargazerHat, crateId Gem]. Store_Buy by real click (Workshop). The Index claim worked by real click. KillFx_Play and WinFx_Play fired via t134Kill and t134Win.
Test 4. World/Spatial/Path: PASS. character_navigation reached CrateStage.PromptAnchor and IndexLibrary.PromptAnchor, and E opened both panels. A geometric/observed judgment only; no world change this slice.
Test 5. UI Structure: PASS. Sheet 53 rows, Kill_Yeet 7.00%, Head_PrismHalo 0.17%. Both cards show BlockedNote with OpenButton hidden under policy false. The Workshop title and the "Buy 500 Gems" button were present.
Test 6. Tags/Config Wiring: PASS. C135 12/12 and C134 12/12.
Test 7. Performance/Content: PASS. C134 caps held (Hub 107.55/120, Match fight 67.72/80, win 24/80). C135Reveal live worst 26.87 vs cap 120. C134Room live most 53.2 vs cap 120. No texture-memory reading was taken this run (part 2 took it: peak 101.99 MB of 150).
Test 8. Server Boots Clean: PASS. Server and Client present, "[VoxelWars] Server ready with 6 modes", 0 game errors. Warnings were the known ones: ContentId "No asset content representation" (rbxassetid 109111180943749, 117429025047407, 92027388328219, 129592655247742) and five "[ChestCutscene] no 3D model for <id>, showing its icon" lines from the probe. Play stopped: yes, Edit confirmed.

A. FIRST-REVEAL WATCH: NOT REPRODUCED
Sequence as the first chest action of the session: t135Begin (pools 43/53), navigate to CrateStage.PromptAnchor, E, click CrateCard_Gem.SeeItemsButton (sheet visible, 53 rows), click ItemsSheet.CloseButton, 0.5 s later click CrateCard_Gem.OpenButton. A background sampler in Client ran every 0.25 s from before the clicks, logging CrateReveal.Visible, CameraType, CratesPanel.Visible and the Gems attribute, with a Meta_Result OnClientEvent listener and an InputBegan click log alongside it.
- Click times: 0.54 s (Close) and 1.60 s (Open).
- Roll event at 1.78 s (Head_StargazerHat, Gem chest). Gems 3610 -> 3510 at 1.83 s (-100, not a duplicate, no refund).
- CrateReveal.Visible turned true at 1.83 s, 0.23 s after the click, and stayed true through every later sample (about 11 s of samples before NICE was clicked). The Custom to Scriptable camera change came at 2.10 s (0.5 s after the click). CratesPanel.Visible stayed true behind the reveal.
- Stills: ScreenCapture_1, about 1 s after the click, showed the Chests panel still on screen (tool latency put it before the reveal). ScreenCapture_2, once the reveal was up, showed the reveal scene: Stargazer Hat, EPIC, Wear and Nice buttons, chest open. Shots at exactly 1.5 s and 4 s were not possible because of tool latency. No screen_capture timed out.
- NiceButton clicked by mouse: CrateReveal.Visible went false and the camera returned to Custom. Gems stayed 3510.
- Conclusion: on this build the first Gem open of the session revealed normally; the missing-reveal symptom was not seen, so no second repeat was needed. R2-S12-FIRSTREVEAL stays unconfirmed (one clean sample, not proof it is gone). A possible cause not tested is the Roll arriving while the sheet had been open just before.

B. C135 ON THE NEW BUILD: 12 of 12 PASS
Mark 1 Pools: server, pass. Control failed: yes.
Mark 2 Odds: server, pass. Control failed: yes.
Mark 3 Rolls: server, pass. Control failed: yes.
Mark 4 Pity: server, pass. Control failed: yes.
Mark 5 Season: server, pass. Control failed: yes.
Mark 6 Policy: server, pass. Control failed: yes.
Mark 7 Workshop: server, pass. Control failed: yes.
Mark 8 Index: server and client, pass. C135Index ok true, control failed true (killFx 5), claimed KillFx 1, rewardsClaimed Head, 12 entries.
Mark 9 Reveal: client, pass. See the two runs below.
Mark 10 Sheet: client, pass. C135Sheet ok true, control differs 53, failed true, fails [].
Mark 11 Sources: server, pass. Control failed: yes.
Mark 12 LiveParity: server, pass. Control failed: yes.
- check { id = "C135" }: "LootMarks 12 of 12; controls=12/12 failed as expected; Pools=pass | Odds=pass | Rolls=pass | Pity=pass | Season=pass | Policy=pass | Workshop=pass | Index=pass | Reveal=pass | Sheet=pass | Sources=pass | LiveParity=pass". pass true. The LootMarks attribute on VoxelTest read 12 (the Server read-back).
- t135End: { ok true, restore "ok", differences [], recovered false, restored true }. Gems back to 610.

C135Reveal, both runs (the Invoke timed with os.clock):
- Run 1: 0.237 s, ok true, control {failed true, made 0}, real.entry "none", 0 fails, carried "none" for all five rolls.
- Run 2: 0.232 s, ok true, control {failed true, made 0}, real.entry "at 0.22 s: bloom false 0.500 <> bloom false 0.000", 0 fails, carried "none" for all five rolls.
- This matches the reviewer's prediction: the second run names a bloom line, and the first reads none.
- Cases: KillFx_Poof, WinFx_Beam, Trail_Storm, KillFx_Thunder and Aura_Ember each had after.room 0, scene Hub, wisp false, terrain 0 and stage 0. The card came from atlas 74498086087950. Live worst 18.87, 26.87, 5.87, 23.87 and 19.74 against cap 120, with 0 over.
- Evidence sent: the full run-2 JSON (2453 chars), untrimmed. The Sheet and Index JSONs were trimmed (lists replaced by "<n entries>"; ok, control, fails, counts kept), as in part 1.

Walkthrough steps as run:
- Step 6: the A open counts as the Gem open (Epic Head_StargazerHat, in the Gem pool; its ItemOddsRow exists).
- Step 8: policy false showed BlockedNote on both cards and OpenButton false. The Workshop title read "Workshop: buy any Gem Chest item" and the button read "Buy 500 Gems". The click took Gems 3510 to 3010 and the row read "Owned".
- Step 9: policy restore returned PaidRandomAllowed true.
- Step 10: KillFxTab, then t135Owned of 3 ids (owned 3) gave "Kill Effect: 3 / 6 found" and ClaimButton visible. The click paid Gems +10 (3010 to 3020) and the button hid.

C. C134 ON THE NEW BUILD: 12 of 12 PASS
- Order: t134Begin (granted 34) | C134Room 13.5 s | C134Caps | C134Trail | metaGrant wear KillFx_Star, Aura_Void, WinFx_Fireworks, Trail_Void, Head_PrismHalo | C134Aura hub | C134Items hub | t134Match | C134Aura and C134Items in the match | t134Kill (sent 1, wantIndex 6) | C134Kill | t134Win (sent 1, wantIndex 2) | C134Win (received 1, onYou true, WinFx_Fireworks) | C134Aura again (hub, match, back all ok) | C134Off | check | t134End.
- check { id = "C134" }: "FxMarks 12 of 12; controls=12/12 failed as expected; Rows=pass | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass". pass true. The FxMarks attribute read 12.
- Rows text: the harness answer says only "Rows=pass". The longer string ("21 rows, 8 items, 34 templates, budgets, 0 problems | control problems 5") is not exposed through the check evidence or the VoxelTest attributes; Rows passing is shown, the text and control-problem count were not readable.
- C134Room: closedIn 0.483 s, room 0, onTerrain 0, underCamera 0, cloneGone true, resumed true, 6 of 6 kill cards faults 0 replayed true. Live most 53.2 vs 120.
- C134Caps: Hub 107.55/120, Match fight 68.24 live and 67.72 sampled vs 80, win 24/80, previews 81.07/120.
- t134End: { ok true, restore "ok", differences [], restored true }.
- Evidence note: C134Aura and C134Items first returned ok false (no aura worn, then no match yet). Both were correct on the proper sequence and were forwarded only after that. Their controls failed first.

ISSUES FOUND: 2

#1 [LOW]: C134 Rows detail text is not readable (informational)
Location: ServerStorage.VoxelTest.FxHarness check output (rowsMark)
Expected: "21 rows, 8 items, 34 templates, budgets, 0 problems | control problems 5" readable in the check evidence.
Actual: the check evidence prints "Rows=pass" only, with no detail. The control-problem count cannot be confirmed from the run.
Impact: none for the verdict (12 of 12 and every control failed as expected); a documentation gap only.
Fix: luau-scripter, optional on the next touch: print the Rows detail in the pass evidence.

#2 [LOW, unconfirmed]: R2-S12-FIRSTREVEAL not reproduced
Location: Controllers.Rewards / ChestCutscene reveal path
Expected: the first Gem open reveals.   Actual: it revealed 0.23 s after the click (see A). Not reproduced in one session.
Impact: none seen.
Fix: none required. Keep the buglist entry open until Aiden or computer-player sees it again.

Not an issue, for the record: the sheet's CloseButton seemed to close the whole CratesPanel when the sheet was already hidden; after the C135Reveal runs the panel was not visible, so E was pressed again before step 8. The earlier Close click after Reveal may have been an extra click on the panel's own X. Sheet ordering was otherwise fine.

WAITING ON AIDEN:
- None

Session conditions
1. Game check: before play start, foreground "VoxelWars - Roblox Studio". RobloxPlayerBeta pid 33160 had no visible window. No game process (no OpenFront, no deadlock). Rechecked at about the 15-minute point (before the Index step) and again after the stop: Studio in front, no game process. No process or window touched; the OS mouse not moved; the display not woken; no application opened; no Studio shortcuts sent.
2. DevPlayLock set to "s12-recheck 1795024690" before play (it was nil) and cleared after play stopped; Edit read nil.
3. Harness and probes only: no game module was required. Evidence was forwarded by hand from the Client printouts. Camera restored to Custom after each Client chunk, but not during the A watch window.
4. Clicks by user_mouse_input at PlayerGui AbsolutePosition centres. E pressed through user_keyboard_input. Navigation by character_navigation.
5. No abort condition hit: pools 43/53; every control failed; the one Roll (Head_StargazerHat) was a Gem pool item (its row exists); the Workshop sold only under policy false; no Robux prompt; the Client was drawing (screenshots rendered and the reveal ran).
6. End state, proved in Edit: play stopped (get_studio_state Edit), t135End and t134End restored true, scripts=155 digest=2611656116, DevPlayLock nil, no ServerStorage.AgentHelpers, 0 CosFx_*, 0 CutsceneTrailWisp, no FxProbeRigs. Gems back to 610, HubGold 39796. Nothing saved or published.
7. Time: about 35 minutes, within the 40-minute box. No MCP timeout and no studio_id change. This report covers these checks only, not Release 2 as a whole.

Studio calls used: about 70.

VERDICT: PASS

---
GAME MASTER VERIFICATION (2026-11-18, execute_luau Edit, read-only, after the run):
- scripts=155, digest=2611656116, DevPlayLock nil, no AgentHelpers, RunService not running, 0 CosFx_* and 0 CutsceneTrailWisp under Workspace, no FxProbeRigs.
- DECISION: accepted. With part 2's reruns (C40, C27, C28, C29, C50, C51, C52, C123, C130, C133, C152, C153 pass; fix round 1 changed only LootProbe, used by C135 alone, and FxHarness, used by C134 alone), C135 12/12 and C134 12/12 make "Slice 12 complete" as the spec defines it. R2-S12-REVEAL and R2-S12-C134ROWS fixed. Issue #1 is buglist R2-S12-ROWSTEXT (LOW).
