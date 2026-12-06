=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 3 "room to breathe", a fix from the structural test (buglist #50)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/87-luau-scripter-drop3-cart.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop3.md (B6, Signature Moment 2, D, C4, GM decision 38; issue #1 of reports/v2/85)
Mode: B targeted fixes
Task: fix buglist #50 (the seed cart drives home in reverse) in Client.SeedCart and change nothing else.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.SeedCart (ModuleScript, 269 -> 346 lines) — the facing now turns by yaw, with a defined side for a half turn, a scheduled turn-round at the stall and a first-frame snap (details below). [rewrite]
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 514 -> 515 lines) — one row `Cart.TurnSeconds = 2` (the one new tunable the task allowed). [surgical]

REMOTES:
- None (no remote touched; SeedCart is client-only and reads the replicated NextRestockAt)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None (the test probes lived only in play-session Client datamodels and were removed)

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- #1 [MEDIUM] StarterPlayer.StarterPlayerScripts.Client.SeedCart — the cart now turns round on the spot at the stall and leaves pony first, in both layouts. VERIFIED: three real cycles in play, 0 frames with the pony trailing in APPROACH or LEAVE (tables below).

IDENTITY
- SeedCart: 269 -> 346 lines (manifest convention), 9270 -> 12627 bytes, djb2 200293132 -> 1443857106.
- Balance: 514 -> 515 lines, 19838 -> 19931 bytes, djb2 2906017761 -> 387193640.
- Studio now has 41 scripts, djb2 sum 94790277271 -> 93515017124. The other 39 scripts are byte-identical to the repo mirror.
- Both writes were guarded chunks: each asserted GameId and PlaceId and assigned Source only if the assembled text matched the local draft's bytes and djb2. That draft had passed StyLua and Selene.

THE DIFF IN WORDS (SeedCart)
1. Header: the original sentences are unchanged, so "unloads ..., turns, rolls back" stays true. Three lines are added: it turns round on the spot over the unload's last Cart.TurnSeconds, with the pony swinging out on the side away from Hub.SeedStall; it eases by yaw at TURN_RATE; and it faces its way on the first frame it shows.
2. Two named constants beside TURN_RATE:
   - `HALF_TURN_SLACK = math.rad(5)`: the "nearly opposite" band.
   - `FALLBACK_SIDE = 1`: turn from +X toward +Z first. Used when there is no stall, or the stall is dead ahead or behind.
3. `pointAt` now returns `Vector3?`: nil on a leg with no flat length (it used to return `_facing`). Otherwise LEAVE's negation would fake an exact opposite and trigger a turn-round mid-route. `init` guards the nil.
4. New helpers:
   - `yawOf` and `facingAt`: convert between a flat direction and its yaw.
   - `turnSide`: finds Hub.SeedStall by name (`ClientState.mapChild`, like the Counter), takes its bounding-box centre, and picks the side from the sign of the stall's offset across the facing.
   - `turnToward`: turns by `share` of the shortest signed yaw. Within 5 degrees of a half turn it goes turnSide's way. `share >= 1` returns the target exactly.
   - `easeInOut`: a smoothstep.
5. `phaseAt` returns a 4th value: how far the turn-round has got (0..1) over the unload's last `min(Cart.TurnSeconds, Cart.UnloadSeconds)`. It is 0 when TurnSeconds <= 0, and the half-turn rule then turns the cart at the start of LEAVE.
6. `onRender`: the vector-Lerp, Magnitude and Unit lines are gone. The facing now works like this:
   - It eases toward the route heading (negated on LEAVE) at TURN_RATE, by yaw.
   - In the turn window the target is the arrival yaw + side·π·smoothstep, and the facing follows it exactly.
   - On the first frame after the cart was hidden (`_lastDistance == nil`), the facing is set straight to the target.
7. Everything else is byte-identical: crates, alpha, sound, dust, onRestock, the BulkMoveTo frame build, and init's part and route collection.

The module still finds everything by name and attribute (C4). It contains no world position.

WHY THE TURN IS IN THE LAST 2 S OF UNLOAD (requirement 4)
- The cart is standing still at the stall then, so it reads as turning round at the stall. LEAVE starts pony first, so the pony leads for all of APPROACH and LEAVE with no exception.
- Turning in the first seconds of LEAVE would make the wagon roll backwards while the pony swings, which a pony cart can't do.
- An exponential ease at TURN_RATE does half of a 180-degree turn in 0.23 s, with the pony's nose moving at about 100 studs/s: that reads as a snap. A 2 s smoothstep starts and ends at rest and peaks at 135 degrees/s.
- The turn is a pure function of server time, like the cart's position. Every player sees the same turn, and someone who joins mid-turn sees the right angle.

Requirement 2 (which side):
- Drop 3: the stall's centre (-37, 6.5, 0) is on the -Z side of the stop (-46, 1, 15), so the side is +1 and the pony swings through +Z, out to z 23.7.
- Drop 2: the centre (0, 6.5, -15.75) against the stop (-22, 1, -12) also gives +1, the same way the old code swung.

Requirement 5 (APPROACH unchanged): an Edit-mode simulation with the client's float math puts the new APPROACH facing within 0.106 degrees of the old one in Drop 2, and within 0.009 degrees in Drop 3.

Known limit: if a route ever ended on a leg with no flat length, there would be no turn-round at the stall. The cart would turn (by the side rule) at the first real leg of LEAVE, as the old code did. Neither layout has such a leg.

GATE
- MIRROR GATE PASSED, 41 scripts. remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua all report 0 findings. Selene and StyLua actually ran from the vendored binaries (Selene exit 0, StyLua 0 dirty).
- Schema-guard: UNCHANGED, v2 f8bac6048cbe344a, equal to the snapshot.
- The gated copy holds foreman.json, the two toml files, releases/.schema-snapshot.json and src-mirror. I also added content/ so C2 and C3 run, as the previous scripter run did.
- Dump: dump-scripts' own entry walk and djb2, packed into 11 pages by character size and padded so each result landed in a saved file. write-mirror re-hashed all 41 Sources and wrote them with `--prune`; nothing was pruned.
- Against the repo mirror, the only differences are SeedCart, Balance and the manifest file. The repo src-mirror was not written.

WHAT I MEASURED
How it was measured:
- A Heartbeat probe in the Client datamodel recorded CartBody and PonyBody (position and LookVector) every frame (about 26 Hz) and the Phase hook.
- Whenever the cart was within 16 studs of the stop, every frame also ran an oriented-box (separating-axis) test of each cart part against each Hub.SeedStall part and every part within 25 studs.
- "Ahead" below means PonyBody's offset from CartBody along the direction of motion, in studs.

Old code (baseline, Drop 2, real restock 1791982200):
- LEAVE: the pony trailed for 1.7 s (+8.01 to +9.72), then the cart swung via +Z at up to 7.6 degrees per frame, through the NPC Fairgoer4 and the Scarecrow.
- Second APPROACH on the same client: the pony trailed for 50.5 of 60 s (-59.95 to -9.44). Facing (0, +1) while moving -Z: the cart came down the whole West Path backwards (ISSUES #2).

New code, Drop 2 (real restock 1791982800):
- APPROACH: 0 of 1542 moving frames trailing.
- Turn: +6.00 to +7.98 s (1.98 s); yaw 0, 9, 33, 65, 102, 136, 164, 179, 180; at most 5.25 degrees per frame and 36.4 per 0.25 s.
- LEAVE: 0 of 1543 frames trailing.
- 0 stall hits in 1975 checked frames.

| t (s after restock) | phase | CartBody x, z | PonyBody x, z | look x, z |
|---|---|---|---|---|
| 5.53 | Unload | -20.00, -12.00 | -13.25, -12.00 | +1.000, -0.000 |
| 6.51 | Unload | -20.24, -11.04 | -14.32, -7.81 | +0.878, +0.479 |
| 7.01 | Unload | -22.05, -10.00 | -22.20, -3.25 | -0.023, +1.000 |
| 7.52 | Unload | -23.79, -11.11 | -29.83, -8.09 | -0.894, +0.447 |
| 8.02 | Leave | -24.03, -12.00 | -30.78, -11.99 | -1.000, +0.001 |
| 9.50 | Leave | -25.85, -11.68 | -32.55, -10.86 | -0.992, +0.123 |
| 14.02 | Leave | -30.01, -7.94 | -34.24, -2.68 | -0.627, +0.779 |
| 20.00 | Leave | -30.50, -0.44 | -30.50, 6.31 | -0.000, +1.000 |
| 40.03 | Leave | -30.50, 24.57 | -30.50, 31.32 | -0.000, +1.000 |
| 67.52 | Leave | -30.50, 58.90 | -30.50, 65.65 | -0.000, +1.000 |

Drop 2 LEAVE moves +Z (home is the route start at z 57.5), so a leading pony has the larger z. Ahead along motion was +6.75 from 8.26 s on.

New code, Drop 3, real restock 1791983400 (probe from -35.8 s):
- APPROACH: 0 of 921 frames trailing.
- Turn: +6.01 to +8.00 s.
- LEAVE: 0 of 1543 frames trailing.
- 0 stall hits in 369 checked frames.

New code, Drop 3, real restock 1791984000 (complete cycle, on a client that had watched the previous LEAVE):
- APPROACH: 0 of 1542 frames trailing; least lead 6.20 studs.
- Turn: 1.98 s; yaw 0, 9, 32, 65, 102, 136, 164, 179, 180; at most 5.27 degrees per frame and 36.4 per 0.25 s.
- LEAVE: 0 of 1543 frames trailing; least lead 6.08 studs.
- 0 stall hits in 370 checked frames.

| t | phase | CartBody x, z | PonyBody x, z | look x, z |
|---|---|---|---|---|
| 5.92 | Unload | -44.00, 15.00 | -37.25, 15.00 | +1.000, -0.000 |
| 6.39 | Unload | -44.09, 15.60 | -37.66, 17.63 | +0.954, +0.301 |
| 6.85 | Unload | -45.32, 16.88 | -43.04, 23.23 | +0.339, +0.941 |
| 7.32 | Unload | -47.33, 16.50 | -51.81, 21.54 | -0.664, +0.748 |
| 7.79 | Unload | -47.99, 15.20 | -54.71, 15.88 | -0.995, +0.101 |
| 8.02 | Leave | -48.09, 15.00 | -54.84, 15.01 | -1.000, +0.001 |
| 10.12 | Leave | -58.62, 15.00 | -65.37, 15.00 | -1.000, 0.000 |
| 20.15 | Leave | -108.89, 15.00 | -115.64, 15.00 | -1.000, -0.000 |
| 35.13 | Leave | -183.99, 15.00 | -190.74, 15.00 | -1.000, -0.000 |
| 40.06 | Leave | -208.62, 16.50 | -215.27, 17.65 | -0.985, +0.170 |
| 50.13 | Leave | -257.88, 27.36 | -264.34, 29.30 | -0.958, +0.287 |
| 60.17 | Leave | -306.94, 38.04 | -313.62, 39.04 | -0.989, +0.148 |
| 65.10 | Leave | -331.51, 39.04 | -338.24, 38.48 | -0.997, -0.083 |

Ahead along motion was +6.75 from 8.25 s to the end. The full 0.25 s table of this cycle is in drop3-cycle-1791984000.csv (path below).

A player who joins during LEAVE:
- Drop 3, real join: play started about 10 s into the LEAVE of restock 1791983700. The earliest sample (client uptime 10.55 s) and the 12 frames after it all face (-1, 0), with the pony 6.75 studs ahead.
- Exact first frame: on one client, the cart was shown facing (+1, 0), toward the stall (as `init` leaves a joiner), hidden, then brought back 20.8 s into a LEAVE. Its first visible frame already faced (-1, 0), with the pony 6.75 studs ahead.
- Drop 2: the same test with a stored (0, +1) and an APPROACH: the first visible frame faced (0, -1).
- Steady state, Drop 3 real cycle: the hidden frame faced (-0.997, -0.083) and the first APPROACH frame faced (+0.997, +0.083).

DEV HOOKS USED
- None. I read Main's DevHooks ops and ShopService: the restock window is `os.time() // 300` and no op moves it (Stock only lists a window's stock). Every acceptance number above comes from real cycles.
- One test transport that is not a Dev hook: `ReplicatedStorage:SetAttribute("NextRestockAt", ...)` on the client only. It never replicates, and the real value was restored every time. I used it for the old-code baseline's second approach, the hide-and-return first-frame tests, and one extra Drop 2 cycle.

WORLD TOOLS AND ROUND TRIP
- d3-12-terrain was pasted with MODE "clear" (0 -> 0 cells). d3-90-swap status matched your last check.
- apply: Layout "Drop3", 761 parts under Map, 1,513,098 Terrain cells.
- After stopping play (get_studio_state: Edit), undo: worst pivot error 0.0000 studs; status afterwards is identical to before the apply.
- d3-01-inventory pages 1-4, then assemble (3,327 entries), then compare with world/d3-drop2-inventory.json: **ROUND TRIP: EQUAL** (exit 0).
- Final state: Layout Drop2, Terrain 0, no ServerStorage or ReplicatedStorage attributes, no AgentHelpers, my `_G` registrations cleared. `_G.D3Swap` and `_G.D3Terrain` stay as the tools' documented session caches.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (script_read head and tail; bytes and djb2 equal the linted draft)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote touched; R1 0 findings (7 handlers, 8 callers).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService, unchanged)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler touched; 0 findings.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2 (no data code touched; schema-guard UNCHANGED)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The new tunable is Balance.Cart.TurnSeconds. HALF_TURN_SLACK and FALLBACK_SIDE are named definitions beside TURN_RATE; smoothstep's 3 and 2 belong to the formula.
- [x] Instances proved with search_game_tree / inspect_instance (none created; ServerStorage children and attributes as before)
- [x] get_console_output clean (only the expected "PlayerData: mode Memory" after every session; no FairClient "did not start" or "step failed")

ISSUES:
#1 [LOW]: The Drop 3 turn-round grazes two decor pieces
Location: Workspace.Map.Hub.Decor.CornStalks_02 (re-placed by d3-90 ROWS at (-49, 10); box x -50.5..-47.5, z 8.5..11.5) and Workspace.Map.Countryside.Near.Rows.PumpkinRow_02 (box x -60..-44, z 22.2..23.8, top y 1.5)
Expected: a clean turn.   Actual: the wagon's rear corner (4.72 studs from the axle) passes about 0.9 studs into the corn-stalk box (+6.39 to +7.13 s). The pony's legs (lowest point y 1.0) cross the top 0.5 stud of the pumpkin row's box (+6.85 to +7.36 s). The row's union box may overstate the real pumpkins. No stall contact.
Impact: under 1 s of visible clipping on every restock. Cosmetic. The code can't avoid it: any turn about the route point crosses both pieces, the other side runs into the StallBody, and turning while rolling crosses both too (checked by simulation).
Fix: world-builder — in d3-90 ROWS move CornStalks_02 to keep at least 5 studs from the CartStop (for example z 8, giving 5.7 studs; the pair with CornStalks_01 at z -10 is the builder's call). Move PumpkinRow_02 out of the pony's 11.1-stud swing on the +Z side (for example z 26.5 or more, or end the row at x -58 or less). Then re-run the West Yard proofs.

#2 [MEDIUM]: The live game (v173) also brings the cart in backwards, and this change fixes it
Location: StarterPlayer.StarterPlayerScripts.Client.SeedCart (the old facing Lerp)
Expected: the cart comes in pony first.   Actual (old code, measured in Drop 2): on every approach after the first one a player watches, the stored facing is exactly opposite the first leg, so the cart comes 50.5 of 60 s backwards down the West Path. Simulated for Drop 3: about 5 s, far out on the road.
Impact: cosmetic, live now; not exploitable.
Fix: Game Master — log it with #50. It ships with this change, in the Drop 3 release or in a Drop 2 hotfix under D.5. The change is layout-agnostic and safe in both layouts.

#3 [LOW]: In the Drop 2 layout only, the turn passes through Fairgoer4 and the Scarecrow
Location: Workspace.Map.Hub.People.Fairgoer4 and Workspace.Map.Hub.Decor.Scarecrow (Drop 2 poses)
Expected: a clean turn.   Actual: the in-place turn sweeps the same NPC and decor the old LEAVE swing passed through.
Impact: only relevant to a Drop 2 hotfix; the Drop 3 swap moves both pieces away.
Fix: none needed for Drop 3.

WAITING ON AIDEN:
- None (no new gate; the existing Drop 3 live_publish entry stands)

FILES (scratch, C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d3\scripter2\)
- draft\SeedCart.luau, draft\Balance.luau (with .old copies): the linted sources
- seedcart-write.luau: the guarded write chunk
- probe\cart-probe.luau, probe\cart-read.luau: the play probe and its readout
- probe\drop3-cycle-1791984000.csv: the full 0.25 s Drop 3 cycle
- dump\ (manifest + 11 pages), dump-register.luau, gen-dump.mjs, unwrap.mjs: the mirror dump
- gate\ and gate\reports\last-gate.json: the gated copy and its gate result
- inventory-after-undo.json: the round-trip inventory

TOTAL: 2 scripts, 861 lines
READY FOR REVIEW