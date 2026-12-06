=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 3 "room to breathe", review of the cart fix (buglist #50)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/88-luau-reviewer-drop3-cart.md (returned here for the Game Master to file verbatim; I wrote no file)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop3.md (B6, Signature Moment 2, C4, D.5, decisions 38 and 41-43), with reports/v2/85 #1 and reports/v2/87
Task: review luau-scripter's #50 fix (reports/v2/87): Client.SeedCart's facing rewritten (269 -> 346 lines) and one Balance row, Cart.TurnSeconds = 2
Scope: FOCUSED — 2 scripts read in full (SeedCart 346 + FairClient 244 = 590 lines). Also read: Balance through a whole-file diff against the repo mirror (one added line; the Cart table, lines 354-363, read in Studio) and the v173 SeedCart (the repo mirror, 269 lines, unchanged since ac43148). 9 integration points checked: FairClient:163 init; :197 render step; :216-243 render and Heartbeat dispatch; Notify:226 onRestock; ClientState finite/num/setHook/serverNow (218-249), on (312), find/mapChild/mapPart (390-405); Stall:166 and :331; ActionBubble:445; StageService:701; the staged Drop 3 CartRoute and StallMat. Out of scope: the other 38 scripts, which are byte-identical to the reviewed repo mirror (gated-copy diff, plus the hash-sum check below); the world (the decor graze is world-builder's #52); the in-play look (the playtester's re-check, decision 38).
Completeness: every in-scope script read to its last line and every count matched. SeedCart: Studio lines 1-346 (line 345 is `return SeedCart`), equal to the inventory's 346. FairClient: read whole (244). Balance: 515 lines, 19,931 bytes, djb2 387193640 in Studio and in the gated copy; its only diff against the repo mirror is line 358.
Play session: none. get_studio_state showed Edit with only the Edit DataModel. Every execute_luau I ran was Edit and read-only (identity, geometry, timing, and a pure-math simulation that touches no instance).

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Gate file reports/v2/gate-d3-cart.json: files 41, blocking 0, findings [], mirror complete 41/41 (place 94361761899405).
- remote-audit 0 (handlers 7, callers 8). Confirmed: neither file touches a remote. SeedCart still requires only Balance, Content, ClientState, FairLife, Fx, Sfx and Stall (lines 15-21) and fires nothing.
- exploit-lint 0. Confirmed: the change has no DataStore call, loadstring, permission flag or server handler.
- content-lint 0. Confirmed: no asset or product id added.
- schema-guard 0, UNCHANGED v2 f8bac6048cbe344a. Confirmed: no data code touched.
- Selene 0 (exit 0), StyLua 0 dirty. This matches the source I read.
- The gated copy is what Studio holds:
  - SeedCart is 346 lines / 12,627 bytes / djb2 1443857106 in both (my Edit hash and a node hash of the gated file). Balance is 515 / 19,931 / 387193640 in both.
  - `diff -rq` of the gated copy against the repo mirror lists only these two files and the manifest.
  - Studio's 41-script djb2 sum is 93,515,017,124. That equals the repo mirror's 94,790,277,271 minus the two old hashes (200,293,132 + 2,906,017,761) plus the two new ones.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (unchanged). The only PurchaseFinished hit is the server-side PromptGamePassPurchaseFinished at :386; there is no client handler. The change touches no purchase.
- ProcessReceipt count: 1, at MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading (MonetizationService:13), and the change adds none.
- Free text between players: there is no TextBox in the game. search_game_tree finds only Studio's own MaterialPicker plugin GUI, under RobloxPluginGuiService. The change touches no text.
- Client-supplied amount/reward/position/outcome: none. The change is client-only facing math over the replicated NextRestockAt and server time, and it fires no remote.

VERIFIED CORRECT:
- Security:
  - SeedCart writes only its own cart parts (BulkMoveTo :263, LocalTransparencyModifier :181), its crate SurfaceGuis (:157-173), its existing Sfx/Fx calls and the Phase test hook (:215, :339).
  - All 10 cart parts are anchored, with CanCollide, CanQuery and CanTouch false (read in Edit). The new on-the-spot sweep reaches 11.05 studs from the pivot (the pony's nose), so it can push no character and catch no ray.
- Data: no DataStore, profile or schema code touched.
- Memory and lifecycle:
  - No new connection, table, task or instance.
  - `_facing` is always a flat unit vector: every writer is `heading`, `-heading`, `facingAt(...)` or the default (0, 0, -1) at :48.
  - `_lastDistance` is set to nil on every hidden frame (:220-222).
  - init's new guard (:331-334) keeps the default (0, 0, -1) when the first leg has no flat length.
- Diff against v173 (repo mirror, unchanged since ac43148) is exactly:
  - the header, +3 lines;
  - HALF_TURN_SLACK and FALLBACK_SIDE;
  - pointAt's nil heading;
  - yawOf, facingAt, turnSide, turnToward and easeInOut;
  - phaseAt's 4th return;
  - the onRender facing block (:225-240);
  - init's nil guard.
  Crates, alpha, sound, dust, onRestock, the BulkMoveTo frame build and the route collection are byte-identical.
- Facing in every phase (GM ask):
  - PARKED: the function returns before the facing block (:220), so the next frame it is shown, the facing snaps.
  - APPROACH: wanted = heading, eased by yaw at TURN_RATE (:234-240). The first frame shown snaps (:237-239).
  - UNLOAD before the window: turned = 0, so wanted = heading, which it already faces.
  - The window: turned = clamp((since - Unload)/turnSeconds + 1, 0, 1) over the unload's last min(TurnSeconds, UnloadSeconds) (:141-144). Then wanted = facingAt(yaw(heading) + side*pi*smoothstep(turned)) with share 1 (:230-233). turnToward returns `to` unchanged (:106-108), so the facing is exactly the scheduled pose.
  - LEAVE: wanted = -heading, eased. In a simulation with frame times offset from the unload's end, the window leaves a residual of at most 0.08 deg at 26-60 Hz and 0.53 deg at 10 Hz (the bound for a 0.1 s frame is 1.3 deg). LEAVE turns exactly that residual away, in the same direction, and never re-enters the 5-degree band, so it does not turn again. `_facing` is not bit-equal to -heading on LEAVE's first frame, but it is within that residual and converging, so the requirement holds in effect.
  - Yaw wrap: delta = (yaw(to) - yaw + pi) % 2pi - pi (:110). Luau's floored `%` puts it in [-pi, pi).
  - Half-turn band: |delta| > pi - 5 deg (:111). Then `if delta * side < 0 then delta += side*2pi` (:113-115) gives delta the side's sign: -pi with side +1 becomes +pi, and +179 deg with side -1 becomes -181 deg.
  - Signed zero: -heading = (-1, -0, -0) gives atan2 = -pi. The wrap still continues 179.95 deg forward by +0.0009 rad.
  - heading nil: wanted = _facing (:228), so no turn and no NaN.
  - TurnSeconds 0 (or negative or NaN): turned = 0 (:142-144). The band turns the cart at the start of LEAVE, through +Z, with 12 trailing frames (0.20 s) at 60 Hz. This fallback is documented.
  - TurnSeconds larger than UnloadSeconds: clamped, so the turn spans the whole 8 s unload with 0 trailing frames.
  - Zero vectors and NaN: pointAt returns nil for a flat length of 1e-3 or less (:64). finite() filters NextRestockAt and RouteIndex. The leg span is floored at 1e-3 and turnSeconds is guarded `> 0`, so nothing divides by zero.
- Simulation: SeedCart's facing code copied verbatim into a read-only Edit chunk and run on synthetic server time with the real route points; 15 runs, 0 NaN.
  - Drop 3, TurnSeconds 2, at 60, 26 and 10 Hz: trailing frames while moving were APPROACH 0/3599, 0/1559, 0/599 and LEAVE 0/3599, 0/1560, 0/600. In the window, facing.Z goes 0 -> 1 -> 0 with a signed yaw of +180.0 deg, that is through +Z.
  - Drop 2, two cycles: 0/7198 trailing both ways. The second approach is no longer backwards (report 87 #2), and each window turns +180 deg through +Z.
  - The other runs covered TurnSeconds 0, TurnSeconds 20, a 2.5 s hitch over the window, joins, no stall, and vertical first and last legs.
- Join and hide (GM ask): a join snaps through `_lastDistance == nil` -> share 1 (:237-239).
  - Mid-turn, joining with facing -Z, the cart shows the scheduled pose on its first frame.
  - Mid-LEAVE it faces -180.00 deg at once.
  - Mid-APPROACH from the opposite facing there are 0 trailing frames.
  - Hidden and shown again: `_lastDistance` is nil on every hidden frame, so each new approach snaps. This is what fixes #2.
  - The cart cannot be hidden during UNLOAD (alpha is 1, :145).
  - A first leg without a heading leaves a valid default facing. The cart then swings onto the first real leg at TURN_RATE while it fades in. Neither layout has such a leg: Drop 2's first leg is 62.5 studs flat, Drop 3's is 24.1.
- Side rule (GM ask): across = (-facing.Z, 0, facing.X) . (centre - position) is the stall's offset along the +1 quarter-turn direction, since facingAt(yaw + pi/2) = (-sin, 0, cos). So across < 0 gives +1, a swing away from the stall.
  - Drop 3 heading: the staged CartRoute (read in Edit) has Waypoint07 (-62, 1, 15) -> CartStop (-46, 1, 15), so the heading is (1, 0, 0).
  - Drop 3 stall box: I moved the live Drop 2 stall parts by d3-90's UNITS rigid transform (p' = (z - 24, y, -x)) and added the staged StallMat. The box is x -46..-28, y 1..12, z -8..8, centre (-37.0, 6.5, 0.0).
  - Drop 3 result: centre - position = (9, 5.5, -15), so across = -15 and the side is +1. The yaw goes 0 -> +pi through +Z, and the pony's body reaches about z 23.7, away from the stall's south wall at z 8. A -Z swing would put the pony inside the stall's footprint.
  - Drop 2 (live in Studio): Waypoint06 (-23.5, 1, -12) -> CartStop (-22, 1, -12), so the heading is (1, 0, 0). SeedStall's GetBoundingBox centre is (0, 6.5, -15.75) (16 x 11 x 12.5, 8 BaseParts). across = -3.75, so the side is +1, the same side the v173 LEAVE swung.
  - Layout-agnostic: SeedCart's only Vector3 literals are directions or masks: :48, :63, :76, :94 and the bob at :248. It holds no world position and finds every world piece by name: Map.FairPaths.SeedCart and CartRoute, Map.Hub.SeedStall, and .Counter.
- Per-frame cost (GM ask): acceptable on a phone, and no cache is needed.
  - Measured: 1,000 calls of a mapChild-equivalent walk plus GetBoundingBox on Hub.SeedStall took 0.632 ms, about 0.63 us a call (Studio Edit VM).
  - Calls: 120 per restock at 60 fps (52 at 26 fps), all inside the window. Outside it there is one call, only when the LEAVE band is entered. Even at 10 times slower on a low-end phone, that is about 6 us a frame for 2 s every 5 minutes.
  - The side cannot change mid-turn. No script moves a part under Hub.SeedStall at runtime: Stall:164-182 toggles crate SurfaceGuis, ActionBubble:445 uses it as a raycast include, and StageService:701 finds its sign label. StreamingEnabled is false. A per-turn cache would add state to reset and gain nothing.
- Purity (GM ask):
  - Inside the window the facing is a pure function of server time, the route and the static stall (share 1). The simulated deviation from the pure pose is 0.02-0.03 deg (float32) at every frame rate, so every client shows the same turn.
  - Outside the window the per-client yaw ease, as in v173, lags a bend by at most 12.6 deg in Drop 3 (the 13.3 deg bend at Waypoint02) and 21.5 deg in Drop 2 (its 22.5 deg curve), for under a second. That is cosmetic.
  - The one larger disagreement: a client whose frames skip the whole window (its own freeze of 2 s or more) turns at TURN_RATE at the start of LEAVE, on the same side, with about 0.2 s of the pony trailing. Only that client sees it.
- Cross-system:
  - FairClient:163 inits SeedCart. FairClient:197 runs onRender from BindToRenderStep at Camera+1 (:228), and from Heartbeat after a 0.5 s render stall (:234-237). Both go through runSteps' pcall with the frame dt (:216-224). Notify:226 -> onRestock is unchanged.
  - The ClientState helpers behave as SeedCart uses them: finite rejects non-numbers, NaN and inf; num is finite-or-0; setHook writes only on change; serverNow is workspace:GetServerTimeNow(); find and mapChild are nil-safe.
  - Cart.TurnSeconds is read only at SeedCart:141.
  - For the Game Master: C4's "Unchanged" list and Signature Moment 2 ("SeedCart is unchanged") still describe SeedCart as unchanged. Decision 38 supersedes both, so the playtester's Test 2 should now expect 11 files changed against v173 and 30 byte-identical.
- Balance (GM ask): the one row is Balance:358, `TurnSeconds = 2, -- buglist #50: it turns round on the spot over the unload's last seconds`. It sits between UnloadSeconds and LeaveSeconds, which follows the Cart table's phase order. The comment is accurate: the turn is part of UnloadSeconds, not added to it.
- Hotfix safety (GM ask): the change is safe in the Drop 2 layout.
  - Evidence: no world position, the route and stall found by name, Drop 2's side +1 (as v173 swung), 0 trailing frames over two simulated Drop 2 cycles, and non-colliding cart parts.
  - The Drop 2 sweep passes Hub.People.Fairgoer4 (8.5 studs from the stop, inside the 11.05-stud reach), as v173's LEAVE swing did (report 87 #3).
  - Condition: SeedCart and the Balance row are one change. `math.min(Cart.TurnSeconds, ...)` at :141 has no fallback. A hotfix that resets Balance to the v173 mirror under D.5 step 2 without this row would throw on every UNLOAD frame: "FairClient: SeedCart step failed" is reported once, the cart holds its pose through the unload, and it turns at the start of LEAVE instead. Record this with #50: ship both files together.
- Conventions:
  - `--!strict` is line 1 of both scripts, and there are no yields.
  - The new functions have typed signatures, e.g. pointAt (number): (Vector3, Vector3?) and phaseAt (number): (string, number?, number, number).
  - The two new constants are named and commented beside TURN_RATE. The only bare numbers are formula constants (pi, and smoothstep's 3 and 2). The one tunable is in Balance.
- Not confirmed:
  1. Whether the turn looks right to fresh eyes. The pony sweeps a half circle (PonyBody radius about 8.75, about 27 studs in 2 s, peaking near 20 studs/s) with no bob and no wheel spin, because `_rolled` only grows with route distance (:241-245). Whether that reads as a pony turning a cart or as a turntable is a fresh-eyes or blind-play call (decision 40's release review), from a frame sequence of the turn seen from the green.
  2. PonyBody leading for all of APPROACH and LEAVE in play in the Drop 3 layout. That is the playtester's re-check (decision 38). My numbers come from a simulation of the code; the scripter's are play measurements.
  3. Two real clients side by side, which the MCP cannot run (it starts one client).
  4. The 0.9-stud graze of CornStalks_02 and PumpkinRow_02, which is world-builder's #52.

WAITING ON AIDEN:
- None (no new gate; the existing Drop 3 live_publish entry stands)

FIX ORDER: n/a

VERDICT: PASS