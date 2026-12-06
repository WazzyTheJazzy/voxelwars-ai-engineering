=== PUBLISHER REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/roblox-publisher-verify.md
Architecture: gamemaster/architecture.md
Task: Path B follow-up for Hold Fast M1 "Sail" (cycle 4). Verify through the Open Cloud probe what the test experience now holds after Aiden's reported Publish, and compare it with the build (16 scripts, 156 Workspace parts excluding Terrain / 157 raw, 1 SpawnLocation at Workspace.Map.HarborCove.HarborSpawn, no AgentHelpers).
Stage target: universe 94771938 / place 210134422

STAGE FAILED
Path: B
Failed at: verify
Version: none  (previous 13)
Universe: 94771938
Place: 210134422
Pre-flight:
- studio be87d6ba-5fed-4ac1-bb26-b39699f84a8d, Edit mode confirmed, no play session running (get_studio_state).
- Studio pre-flight chunk: name=HOLD FAST, placeId=111785691949117 (matches Studio: line); scripts=16;
  helperScripts=0; parts=157 (156 excluding Terrain, matches the task's claim); spawnLocations=1;
  agentHelpers=false. Removed this run: no (already absent).
- search_game_tree under ServerStorage: only ShipTemplates.Sloop present — no AgentHelpers folder, confirms
  agentHelpers=false above.
- ProcessReceipt handlers: 0 (script_grep "ProcessReceipt%s*=", no matches) — at most one, fine (M1 has no
  monetization).
- Mirror committed: `git status --porcelain -- gamemaster/src-mirror` printed nothing; `git log -1` sha
  0637d55, matches the input.
- Mirror gate: re-ran `foreman.mjs mirror-gate` this run -> MIRROR GATE PASSED — 16 mirrored script(s),
  0 findings (remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0).
  16 equals the pre-flight scripts count.
- Playtest: gamemaster/reports/cycle-004/roblox-playtester-round2.md VERDICT: PASS (trailer confirmed).
  gamemaster/reports/cycle-004/computer-player-round3.md: Level completed: yes, GOAL VERIFICATION present,
  Issues Found: 1 LOW (screen_capture rendering-tool quirk, not a build defect), 0 CRITICAL, PLAY SESSION
  STOPPED: yes.

Verification: PROBE OK — place version 13, 71 script(s), 1 part(s); spawnLocations 0; agentHelpersPresent
false; matches pre-flight: no.
  Pre-flight (this Studio build)          | Staged (Open Cloud probe, universe 94771938/place 210134422)
  ---------------------------------------- | ----------------------------------------------------------
  placeVersion: n/a (not yet staged)       | placeVersion 13  (identical to the pre-cycle rollback point —
                                            |   no new version was created at all)
  scripts: 16                              | scripts 71
  parts: 157 raw / 156 excl. Terrain       | parts 1
  spawnLocations: 1                        | spawnLocations 0
  agentHelpersPresent: false               | agentHelpersPresent: false

  The probe ran once (task state COMPLETE — Open Cloud itself did not error) and returned exactly the same
  content this run's own step-5 probe on the first pass reported for the *rollback* point: placeVersion 13,
  71 scripts, 1 part, 0 spawn locations. That is the unrelated content the test experience held before this
  cycle touched it. Nothing about it matches Hold Fast M1 (16 scripts, ~156-157 parts, 1 SpawnLocation).

Error: none from the tooling — the probe command completed cleanly. The failure is that the claimed human
Publish did not land on universe 94771938 / place 210134422: the version number did not advance past 13 and
the content is unchanged from before Aiden's reported action. Either the Publish was not actually completed,
it was completed against the wrong place (most likely Hold Fast's own place, placeId 111785691949117 /
universe 10767863521, or the currently-open HOLD FAST session was never switched to the test-experience place
before Alt+P), or it has not yet propagated (Open Cloud can take a minute or two, but a version bump would
still show once it does — this shows no bump at all, so propagation delay alone would not explain a probe
result this early or later).

Action: Aiden confirms, in Studio, that the *currently open* place is the test experience (File > Open from
Roblox > universe 94771938 > place 210134422 — the title bar / File menu should show that place, not "HOLD
FAST" locally saved as Hold Fast's own place), then File > Publish to Roblox (Alt+P), and watches for Studio's
own "Successfully published" confirmation before reporting done again. Owner: Aiden (gate studio_ui). Once
confirmed, re-invoke roblox-publisher with `Human publish: done` and `Previous version: 13` to probe again
(one Open Cloud execution; respect the 2-concurrent-per-universe limit).

Rollback: not applicable — no new version was created this run; the test experience remains exactly at
version 13 with its pre-existing content. Hold Fast M1 itself is unaffected: it still lives only in the open
HOLD FAST Studio session (script mirror at commit 0637d55; the 157-part world and 158-part Sloop template
exist only in that Studio session and have not yet been saved anywhere but that session, per Aiden's own
earlier save step).

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Hold Fast M1 has NOT reached the test experience: the Open Cloud probe (this run) shows universe 94771938 / place 210134422 unchanged at version 13 with 71 scripts / 1 part / 0 SpawnLocations -- the same unrelated content as before this cycle, not Hold Fast's 16 scripts / ~156-157 parts / 1 SpawnLocation. Please redo the publish: open the test experience place itself in Studio (File > Open from Roblox > universe 94771938 > place 210134422) and confirm the title bar/File menu shows that place before pressing File > Publish to Roblox (Alt+P); wait for Studio's 'Successfully published' message. Then tell the Game Master so roblox-publisher can be re-invoked with `Human publish: done` and `Previous version: 13` to verify again through a single Open Cloud probe.", "since": "2026-09-25" }
- { "gate": "live_publish", "ask": "Hold Fast M1 \"Sail\" still passes the full quality gate (reviewer PASS round 5; mirror-gate PASSED 16 scripts / 0 findings; playtester PASS 8/8; computer-player round 3 Level completed: yes) and is ready to stage, but as of this verification run it has not actually reached the test experience (universe 94771938 / place 210134422 is still at version 13, unrelated content). This gate stays open until a probe after a confirmed Publish shows a version above 13 with Hold Fast's content.", "since": "2026-09-25" }
