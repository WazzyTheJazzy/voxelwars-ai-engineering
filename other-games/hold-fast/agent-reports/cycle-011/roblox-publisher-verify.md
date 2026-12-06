=== PUBLISHER REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/roblox-publisher-verify.md
Architecture: gamemaster/architecture.md (M4 Treasure; Build Order M4 step 8)
Task: step 8 VERIFY run for cycle 11 (M4 Treasure), after the human publish (Path B, build-place stage). Earlier run: gamemaster/reports/cycle-011/roblox-publisher.md (STAGE BLOCKED).
Stage target: universe 10767863521 / place 111785691949117
Human publish: done (Aiden: "published and saved", then "check again"; the first attempts failed during Roblox's "Studio publish issues" incident, a later attempt succeeded)
Version History: v132 marked Published (read by the Game Master, read-only, Creator Hub, about 20:00 EDT 2026-09-28: check mark on v132, September 28, 2026 at 7:18 PM; v133 at 7:53 PM is a later Team Create save with no mark)
Previous version: v105 (last Published, cycle 10); newest save at the first run was v131 (helpers still present in that save, not a publish)
Mirror: committed a8accf9 (mirror 11d, 36 scripts; src-mirror unchanged at HEAD 81b62f7)

STAGED
Path: B (human publish in Studio, verified by probe)
Version: 132  (previous Published 105; previous newest save 131)
Universe: 10767863521
Place: 111785691949117
Pre-flight: studio c87ff585-7e00-4d85-a79e-58f6e67942be; placeId 111785691949117; gameId 10767863521; teamCreate true; scripts 36; parts 215 (Terrain-excluded; a raw workspace BasePart count reads 216, the documented Terrain quirk); SpawnLocation 1 (Workspace.Map.HarborCove.HarborSpawn); AgentHelpers absent (removed this run: no; search_game_tree of ServerStorage shows only ShipTemplates, ProjectileParts, ShipParts, LootModels; helperScripts 0);
            get_studio_state: Edit, no play session; ProcessReceipt handlers 0 (script_grep "ProcessReceipt%s*=": no matches; the M4 buy flow spends earned doubloons only, no Robux path); mirror committed a8accf9 (`git status --porcelain -- gamemaster/src-mirror` prints nothing; `git log -1 -- gamemaster/src-mirror` = a8accf9);
            MIRROR GATE PASSED (36 mirrored script(s), equals scripts 36; 0 findings across remote-audit, exploit-lint, content-lint, schema-guard v2 36631f4f719c5d56 over the v1 baseline da333170be26db25, selene, stylua); playtester VERDICT: PASS (ISSUES FOUND: 0); computer-player A, B and regression each `Level completed: yes` and `PLAY SESSION STOPPED: yes`, CRITICAL: 0 (no CRITICAL string in any of the three reports);
            Studio fingerprint re-run this run (unchanged fingerprint.luau, Edit) and written to gamemaster/reports/cycle-011/studio-fingerprint.json: 36 scripts, all 36 matched the committed mirror manifest by path, class, bytes and hash (stage-diff "studio scripts: 36 matched, 0 differing, 0 unreadable"), agentHelpers false, lighting clockTime 14.5 / brightness 2.5, tags and remotes (7) as built
Verification: FINGERPRINT OK — place version 132, 89 script(s) (89 source-readable), workspace parts 215, spawns 1, agentHelpers false (probe --universe 10767863521 --place 111785691949117 --fingerprint gamemaster/reports/cycle-011/stage-fingerprint.json --version 132; stage guard passed: Private; state=COMPLETE)
              STAGE DIFF IDENTICAL — cloud place version 132 (89 script(s)) vs mirror of "HOLD FAST" (36 script(s)): 36 matched, 0 missing, 0 changed, 0 class mismatch, 0 unreadable; cloud extras: 53 engine default(s), 0 engine changed, 0 engine unreadable, 0 unexpected; engine layout as expected (StarterPlayer; expected for v38, v39, v132); provenance: probe --fingerprint --version 132 of 10767863521/111785691949117; studio scripts: 36 matched, 0 differing, 0 unreadable; fields: 0 difference(s); agentHelpers false (exit 0; engine defaults: StarterPlayer.PlayerModule 51, StarterPlayer.StarterPlayerScripts.RbxCharacterSounds 2; the only expected differences are meta.name "HOLD FAST" vs "Game" and meta.placeVersion 121 vs 132)
              Place version above the rollback point: 132 > 105 (and > 131)
              Build-place stage: publish signal Version History v132 marked Published (= probed version 132; Human publish: done); games API updated 2026-09-28T23:53:33.8377847Z (corroboration only: this is the v133 save at 7:53 PM EDT, so saves move it too); a plain unversioned probe loads v133 (89 scripts, 216 raw parts, agentHelpersPresent false), a later unmarked save, not the Published build
              Note: the first unversioned probe attempt returned Open Cloud 500 {"code":"INTERNAL","message":"unknown exception"}; a retry completed. The pinned probe that STAGED rests on completed on its first attempt.
Rollback: version 105 (the last Published before v132). Path B: Aiden restores version 105 in Creator Hub > place 111785691949117 > Version History (studio_ui). After v2 profiles exist, rolling back to v105 or earlier makes them read-only (Newer) on that build. Restore only with Aiden's approval, knowing that banks made there are lost. This is a build-place stage: restoring any stage version also reverts the team's working place (the HOLD FAST Team Create place, where v133 and later saves already sit), so the restore is Aiden's call, never automatic.
Changed since previous stage: M4 Treasure (cycle 11): Treasure Isle, carry, stow and bank, doubloons, the Shipwright buy flow, the daily gift chest, PlayerSchema v2 (dailyClaims, upgrades, records; MIGRATIONS[1]); 36 scripts, 7 remotes, 215 Workspace parts.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "After the v2 publish (v132 Published), shut down or 'Migrate to latest update' any server still running the pre-v2 build (for example a leftover Team Test server on HOLD FAST), so no v1-build server writes a player profile after v2 exists (architect round 2; state.json waiting #27). Rollback note: once v2 profiles exist, restoring v105 or earlier makes them read-only (Newer) on that build and loses banks made there; restoring also reverts the team's working place. A restore is Aiden's call.", "since": "2026-09-28" }
- { "gate": "questionnaire", "ask": "From M2 and M4: declare cannon combat that damages ships only (no avatar harm, no blood, cartoon sinking); we believe it fits Minimal, but the declaration is yours (state.json waiting #7).", "since": "2026-09-23" }
