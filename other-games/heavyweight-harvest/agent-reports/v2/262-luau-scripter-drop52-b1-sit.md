=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.2 "the player's feel", release R-A, wave W1c: B1, the sit (GM decision 94). Live is v867 (Drop 5.1).
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/262-luau-scripter-drop52-b1-sit.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md (4.2, 3.3, 3.4, section 5 PropLife, 6.4 Prop rows, section 9 W1c and the lock rule, D43/D45), GM decision 94 in architecture-v2-drop5.md
Mode: D extension (one existing script; every line outside the sit flow, the moved `reach` and the ride's hop call is byte-identical)
Task: B1 in Client.PropLife only, lit, one non-yielding chunk: walk to the seat's front, hop onto its pose, sit; prove it by geometry and one short play window.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.PropLife (ModuleScript, 552 -> 768 lines; split count 553 -> 769, the mirror manifest's convention) — B1's lit three-phase sit [rewrite of the sit section as 11 unique-context hunks]
  - Base: 20,372 B, djb2 1394111978 (asserted in Studio and equal to mirror a33f84a's manifest entry before the write).
  - Final: 29,125 B, djb2 2940414349 (predicted offline, asserted in the chunk before the write, read back after it).
  - Written 2026-10-26T17:32:05Z in one non-yielding execute_luau chunk (place, Edit, no play session, no DevPlayLock, base bytes and djb2, every B1 Balance row and Content.Attributes.SitPhase present, each hunk's context found exactly once, result equal to the prediction, then write and read back).
  - What changed:
    - Walk: `seatAim` aims at the seat's front, Prop.SitApproachStuds beyond the host part's face along the mark's flattened facing (`reach` minus the mark's offset along it, at least 0), on the collidable ground a ray finds (3 up, 12 down; every player's character and ClientFx excluded; the root's height with no hit). A seat whose top is within Prop.SitWalkOnStuds of that ground is walked onto (its mark is the aim). The walk ends within Prop.SitArriveStuds (flat) of the aim, or on a stall (less than Prop.SitStallStuds closer in Prop.SitStallSeconds) within Prop.SitHopFromStuds (flat) of the mark. A press that close skips the walk.
    - Walk cancels: a move input (the PlayerModule controls' GetMoveVector, FairPlay's `controls()` pattern), another walk (Humanoid.WalkToPoint no longer the aim: click-to-move), a jump, or Prop.SitWalkSeconds without arriving. The first two let go with nothing moved; the last two stop the walk where it is (`MoveTo(root.Position)`, which the shipped timeout never did).
    - Hop: `startHop` stops the walk and hops from where the root is over Prop.SitHopSeconds + rise × Prop.SitHopPerStudSeconds. Each frame the root is `from:Lerp(pose, sineInOut(share)) + up × Prop.SitHopArcStuds × sin(π share)`, with zero velocity. Inputs are ignored; a respawn or death ends it with no move.
    - Seated: Humanoid.Sit and the pin on `poseOf` (unchanged), PropSeated = SitGroup at landing; a jump, a move after Prop.SitGraceSeconds, or the fair closing stands up (unchanged).
    - Hook SitPhase ("", "Walk", "Hop", "Seated") on Workspace.ClientFx.Games through Content.Attributes.SitPhase, initialised "" in `init`.
    - The ride's hop now calls the shared `hopFrame(from, to, share, arc)`: the same `from:Lerp(to, share) + Vector3.new(0, RIDE_HOP_STUDS * math.sin(math.pi * share), 0)` arithmetic, so S3 is unchanged. Pat, Splash, the hats and the offers are untouched.
    - `reach` moved above the sitting section (it was defined after it); the `Seat` type gained humanoid/phase/aim/stall/hop fields; Prop.SitReachStuds is no longer read.
    - Header: the Sit bullet rewritten (it described the old 2-stud reach) and a "Drop 5.2 (report 260 B1; lit...)" paragraph in the file's voice.
  - Lint: StyLua --check clean, Selene (roblox std) 0 errors 0 warnings. A scratch mirror-gate (release mirror a33f84a with scripts-d52/src's W1a, W1b and W1c files swapped in): 0 findings, PASS; schema v4 hash unchanged.

PROP ROWS READ: (Studio's Balance after W1a: 61,475 B djb2 3935371881; Content 127,950 B djb2 4021546426; read 17:27 UTC. Every row B1 reads is there under the name 6.4 gives; none missing or renamed)
- Balance.Prop.SitApproachStuds = 1.25, SitArriveStuds = 1.0, SitHopFromStuds = 5.5
- Balance.Prop.SitStallSeconds = 0.4, SitStallStuds = 0.25
- Balance.Prop.SitHopSeconds = 0.35, SitHopPerStudSeconds = 0.05, SitHopArcStuds = 1.0, SitWalkOnStuds = 0.8
- Balance.Prop.SitWalkSeconds = 4 (was 3)
- Unchanged rows read: Prop.SitRootLiftStuds 1.5, SitGraceSeconds 0.3, SitClearMaxStuds 3, RideHopSeconds 0.3, RideOffStuds 3, ReactCooldownSeconds 5, HatTipStuds 10, HatTipEverySeconds 20; Ui.PromptDistanceStuds 12
- Content.Attributes.SitPhase = "SitPhase"
- Prop.SitReachStuds = 2 is still in Balance (W1a kept it while the shipped PropLife read it); it now has no reader (issue #4)

SEATS (21): the front point the walk aims at (PropLife's own rule, Balance rows read from Balance's Source), proved read-only in Edit
- Probe: a 1.8 × 4.4 × 1.8 part from 0.4 above the ground, `GetPartsInPart`, collidable parts only. Spread: four ground rays ±0.9 around the aim.
- Hop: from a standing R15 root (HipHeight 2, root half-height 1) on the arrival ring, SitArriveStuds short of the aim on a frontal approach. Columns: rise / seconds / horizontal studs / peak root Y. "Feet at face" is the feet's height against the seat top when the root crosses the seat's front face (negative: the legs pass the edge).
- Walk from 10 studs in front (F), left (L), right (R) and behind (B), D43.1's starts: a character-wide spherecast (radius 0.9 at 1.6 over the ground) along the straight walk.
  - "arrives": it reaches the arrival ring.
  - "hop d": it stops d studs (flat) from the mark, within 5.5, and hops from there.
  - "BLOCKED d": it stops farther out; after SitWalkSeconds the walk gives up and nothing happens.
  - Straight-line and conservative: a humanoid slides round corners and posts and climbs slopes.

| # | Seat | Mark (x, y, z), faces | Host; face beyond mark | Aim (x, y, z), ground | Walk-on | Probe | Spread | Rise / s / dx / peak | Feet at face | Walk F / L / R / B |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | KiteBench/SitSpot1 | (334, 26, 134.5) −X | union 2×2×6 Box; 1.00 | (331.75, 23.93, 134.50) LeafyGrass | no | clear | 23.63..24.02 | 0.57 / 0.378 / 3.25 / 28.26 | −0.75 | BLOCKED 8.8 terrain step / hop 5.5 / BLOCKED 9.2 terrain / hop 1.9 |
| 2 | KiteBench/SitSpot2 | (334, 26, 137.5) −X | same; 1.00 | (331.75, 23.93, 137.50) | no | clear | 23.63..24.02 | 0.57 / 0.378 / 3.25 / 28.26 | −0.75 | BLOCKED 8.8 terrain / hop 2.6 / BLOCKED 9.9 terrain / hop 1.9 |
| 3 | FieldBench1/SitSpot1 | (100, 1.75, −127.1) +X | union 4.5×1.75×3 yaw 90 Box; 1.50 | (102.75, 0.02, −127.10) LeafyGrass | no | clear | 0.02 | 0.23 / 0.362 / 3.75 / 4.14 | −0.61 | hop 5.5 BedFence / hop 2.7 / BLOCKED 8.5 TrailFence_PrizeBoardPost / hop 1.8 |
| 4 | FieldBench1/SitSpot2 | (100, 1.75, −124.9) +X | same; 1.50 | (102.75, 0.02, −124.90) | no | clear | 0.02 | 0.23 / 0.362 / 3.75 / 4.14 | −0.61 | BLOCKED 5.9 BedFence / arrives / BLOCKED 6.4 TrailFence_PrizeBoardPost / hop 1.8 |
| 5 | FieldBench2/SitSpot1 | (100, 1.75, −135.1) +X | union 4.5×1.75×3 yaw 90 Box; 1.50 | (102.75, 0.02, −135.10) | no | clear | 0.02 | 0.23 / 0.362 / 3.75 / 4.14 | −0.61 | hop 5.5 BedFence / BLOCKED 8.8 Posts / arrives / hop 1.8 |
| 6 | FieldBench2/SitSpot2 | (100, 1.75, −132.9) +X | same; 1.50 | (102.75, 0.02, −132.90) | no | clear | 0.02 | 0.23 / 0.362 / 3.75 / 4.14 | −0.61 | BLOCKED 5.9 BedFence / hop 4.5 / hop 2.7 / hop 1.8 |
| 7 | MillBench1/SitSpot1 | (110.5, 2, 64) +Z | union 34×2×2 Precise; 1.00 | (110.50, −0.74, 66.25) Sand | no | clear | −0.44..−0.42 | 1.24 / 0.412 / 3.25 / 4.06 | −0.96 | arrives (swims) / BLOCKED 5.5 bench corner / arrives / BLOCKED 6.7 FenceRun_FrontRight |
| 8 | MillBench1/SitSpot2 | (113.5, 2, 64) +Z | same; 1.00 | (113.50, −0.74, 66.25) | no | clear | −0.44..−0.42 | 1.24 / 0.412 / 3.25 / 4.06 | −0.96 | arrives (swims) / arrives / hop 5.4 / BLOCKED 6.7 fence |
| 9 | MillBench2/SitSpot3 | (138.5, 2, 64) +Z | same; 1.00 | (138.50, −0.74, 66.25) | no | clear | −0.44..−0.42 | 1.24 / 0.412 / 3.25 / 4.06 | −0.96 | arrives (swims) / hop 5.4 / arrives / BLOCKED 6.7 fence |
| 10 | MillBench2/SitSpot4 | (141.5, 2, 64) +Z | same; 1.00 | (141.50, −0.74, 66.25) | no | clear | −0.44..−0.42 | 1.24 / 0.412 / 3.25 / 4.06 | −0.96 | arrives (swims) / arrives / BLOCKED 5.5 bench corner / BLOCKED 6.7 fence |
| 11 | PicnicNorth/SitSpot1 | (−4.2, 2.1, −12) +X | union 5×0.9×4, CanCollide false; 3.70 | (0.75, 1.00, −12.00) GreenFloor | no (top 1.1 over the floor) | clear | 1.00 | 0 / 0.350 / 5.95 / 4.82 | −0.28 | arrives / arrives / BLOCKED 8.9 SpawnLocation / arrives |
| 12 | PicnicNorth/SitSpot2 | (−1.8, 2.1, −12) +X | same; 1.30 | (0.75, 1.00, −12.00) | no | clear | 1.00 | 0 / 0.350 / 3.55 / 4.82 | −0.40 | all arrive |
| 13 | PicnicSouth/SitSpot1 | (7.8, 2.1, 19) +X | same kind; 3.70 | (12.75, 1.00, 19.00) | no | clear | 1.00 | 0 / 0.350 / 5.95 / 4.82 | −0.28 | all arrive |
| 14 | PicnicSouth/SitSpot2 | (10.2, 2.1, 19) +X | same; 1.30 | (12.75, 1.00, 19.00) | no | clear | 1.00 | 0 / 0.350 / 3.55 / 4.82 | −0.40 | all arrive |
| 15 | Stack01/SitSpot | (0, 4.25, −26) +Z | union 4.5×3.25×3 Box; 1.50 | (0.00, 1.00, −23.25) GreenFloor | no | clear | 1.00 | 1.75 / 0.438 / 3.75 / 6.20 | −1.22 | arrives / hop 3.6 / hop 3.6 / hop 2.4 |
| 16 | Stack02/SitSpot | (0, 4.25, 26) −Z | union 3×3.25×4.5 Box; 2.25 | (0.00, 1.00, 22.50) | no | clear | 1.00 | 1.75 / 0.438 / 4.50 / 6.20 | −1.38 | arrives / BLOCKED 7.9 Green_PumpkinCluster_South / hop 3.5 / hop 3.2 |
| 17 | Stack03/SitSpot | (20, 4.25, 0) −X | union 4.5×3.25×3 Box inside Guard_HayBaleStack_03 (5×4.25×5); 2.25 | (16.50, 1.00, 0.00); the guard's face is 1.0 behind it | no | clear | 1.00 | 1.75 / 0.438 / 4.50 / 6.20 | −1.38 | arrives / hop 4.1 guard / hop 4.1 guard / hop 3.4 guard (D43.2's stall rule) |
| 18 | OrchardNorth/SitSpot1 | (−151.2, 0.3, −15) +Z | union 5×0.5×4, CanCollide false; 2.00 | walk-on: the mark (−151.20, 0.30, −15.00), ground 0.02 | yes (0.28) | clear | 0.02 | 0 / 0.350 / 1.00 / 3.58 (a settle) | n/a | all arrive |
| 19 | OrchardNorth/SitSpot2 | (−148.8, 0.3, −15) +Z | same | walk-on: (−148.80, 0.30, −15.00) | yes | clear | 0.02 | 0 / 0.350 / 1.00 / 3.58 | n/a | all arrive |
| 20 | OrchardSouth/SitSpot1 | (−151.2, 0.3, 43) −Z | same kind | walk-on: (−151.20, 0.30, 43.00) | yes | clear | 0.02 | 0 / 0.350 / 1.00 / 3.58 | n/a | all arrive |
| 21 | OrchardSouth/SitSpot2 | (−148.8, 0.3, 43) −Z | same | walk-on: (−148.80, 0.30, 43.00) | yes | clear | 0.02 | 0 / 0.350 / 1.00 / 3.58 | n/a | all arrive |

- Every aim stands on the ground, clear of every collidable part, on flat ground (spread 0.4 or less).
- KiteBench's aim x is 331.75, inside the open summit corridor (330..336), as 4.2 says.
- Hops last 0.350-0.438 s with R15's default HipHeight 2. Measured on Aiden's avatar (HipHeight 2.64): 0.42 s onto Stack01.

REMOTES:
- None (PropLife fires nothing: no FireServer, InvokeServer or DataStore call; D43.7 holds by construction)

INTERFACE CONTRACT:
- N/A (mode D). The one new client hook is SitPhase on Workspace.ClientFx.Games: written by PropLife, read by the drills (D43, D47), never by gameplay.

INSTANCES CREATED:
- None (no Studio instance; the geometry probe was an unparented part, destroyed in the same chunk)

FILES WRITTEN:
- T-Interactive/games/giant-pumpkin/scripts-d52/src/StarterPlayer/StarterPlayerScripts/Client/PropLife.luau (29,125 B, djb2 2940414349: equal to Studio)
- T-Interactive/games/giant-pumpkin/scripts-d52/w1c-sit-apply.luau, w1c-sit-undo.luau, w1c-sit-status.luau (one chunk each, the W1a/W1b scripts' shape).
  - Apply and undo assert the place, Edit, the lock, a closed editor, the base, unique contexts and the predicted result before writing, and read back.
  - Undo refuses if Balance.Prop.SitReachStuds is gone, because the 5.1 PropLife reads it.
  - Status was run in Studio: "PropLife APPLIED 29125 B djb2 2940414349".

ASSETS USED:
- None

SCHEMA MODULE: N/A (PlayerSchema untouched; saves stay v4; B1 is client presentation only)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. The chunk's read-back was 29,125 B djb2 2940414349, 769 split lines. script_read showed line 1 `--!strict` and lines 755-768 ending `return PropLife`. The disk copy hashes the same.
- [x] Remote cross-reference (R1): no remote touched; the scratch mirror-gate's remote-audit had 0 findings (14 handlers, 15 callers).
- [x] Purchase-finished handlers UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): N/A, PropLife has no handler
- [x] Every DataStore write has a literal pcall( (E4): N/A, none in PropLife; SCHEMA_VERSION = 4 (unchanged)
- [x] No magic numbers outside Balance, with one exception: two named ray constants, SIT_RAY_UP_STUDS 3 and SIT_RAY_DOWN_STUDS 12, are 260 4.2's own ray, kept local like the shipped RIDE_RAY_* pair (issue #5). No loadstring (E3), no permission flag (E2), no wait(/spawn(/TODO.
- [x] Instances proved: none created. Content.Attributes.SitPhase and the Balance.Prop rows were proved in Source before the write (the chunk refuses without them).
- [x] get_console_output clean: after the write and after the play window, only the engine's UIBlox "FoundationProvider" warnings and PlayerData's Memory line; nothing from PropLife or any Client module.
- [x] Lint: StyLua --check and Selene clean on PropLife; a scratch mirror-gate (a33f84a plus the W1 files) passed with 0 findings.
- [x] Geometry (read-only, Edit): the 21 aims, probes, hop arcs and 84 straight-walk starts above.
- [x] Lock and play times (UTC 2026-10-26):
  - Edit, not running, DevPlayLock nil at 17:10, 17:16, 17:23, 17:26 and at the write.
  - Dev* attributes before the play window: none, on a scan of 10,518 instances.
  - Set DevPlayLock "scripter-262 2026-10-26T17:36:34Z" and DevDataMode "Memory" at 17:36:34.
  - Play from about 17:36:40 to 17:40:20.
  - Cleared exactly those two at 17:40:28: lock was mine true; a re-scan of 10,518 instances showed Dev* none; Studio in Edit only.
  - Afterwards another session entered Play (seen at 17:43; not mine, not touched).
- [x] Play check (one window, under 4 minutes; real input: E and Space through user_keyboard_input; character_navigation as the transport):
  - Load: RenderStepped 13 frames in 0.5 s (drawing); FairOpen true; SitPhase "" at load (the hook is installed and PropLife booted); R15, HipHeight 2.64, root 2×2×1.
  - Hub picnic, PicnicNorth/SitSpot2: E pressed 4.56 studs (flat) from the mark. The press point is read back from WalkToPoint, which startHop sets to the root's position.
    - The hop started at once and lasted 0.35 s, then Seated.
    - Sit true, PropSeated "PicnicNorth", root 0.153 from the pose.
    - Space: Sit false, SitPhase "", PropSeated "".
    - A second press after navigating toward (0, 1, −19) still found the picnic nearest. It walked first: Walk 0.39 s, Hop 0.35 s, Seated.
  - Hub hay stack, Stack01: E pressed after navigating to (1.5, 1, −20.3), 5.9 studs (flat) from the mark. The trace starts with Walk, so the press was beyond 5.5.
    - Walk 0.20 s, Hop 0.42 s, Seated.
    - Sit true, PropSeated "Stack01", root (0.000, 5.641, −26.000), 0.109 studs from the pose (0, 5.75, −26); facing · look = 1.000.
    - Space stood it up.
  - The walks reached Hop (not a let-go), so Humanoid.WalkToPoint reads back the aim exactly, as the walk's click-to-move check assumes.
- [ ] A bench with real input
  - character_navigation first stopped 17.6 studs short of FieldBench1 (no offer). Then from 7.2 studs out, E was taken by a Prize bed offer: the bubble's Mode read "Prize", and the character ended at (115.7, 3.9, −141.6). SitPhase stayed "".
  - The window was closed before 5 minutes. The bench path is the same code as the stack, with its geometry proved above. D43.1 must seat a bench.
- [ ] Not exercised in play (D43's items):
  - the move and jump cancels (D43.3, .4);
  - the stall hop from behind Stack03 (D43.2: geometry says it stops 3.4 from the mark and hops);
  - a walk-on blanket;
  - a respawn mid-hop;
  - the fair closing;
  - the ride's D38 figures (its hop arithmetic is unchanged by construction: hopFrame with along nil is the shipped expression).

ISSUES:
#1 [LOW]: The hop's legs pass through the seat's front edge
Location: StarterPlayer.StarterPlayerScripts.Client.PropLife, stepSeat's Hop, with Balance.Prop.SitHopArcStuds 1.0
Expected: no limb inside a seat during the hop (260 section 8 names the Hub stacks' climb for this).   Actual: as the root crosses a seat's front face the feet are 0.28 (picnics) to 1.38 (stacks) studs below the seat top with R15 HipHeight 2, and about 1.6 on Stack01 for Aiden's 2.64 avatar. It lasts about a tenth of a second.
Impact: a brief shins-through-the-bale frame on stacks and benches; the sit itself works.
Fix: architect / experience-designer — leave the stacks to A1's climb (ClimbFromStuds 2.0) and judge the benches in the W3-W4 captures. If it reads badly, raising SitHopArcStuds alone fixes it (about 1.7 clears the Prize Field benches, 2.1 the Mill Pond's, 2.4 the stacks).

#2 [LOW]: The far picnic seats leap 6 studs in 0.35 s
Location: PropLife seatAim/startHop; Workspace.Map.Hub.Decor.Green_Picnic_North and Green_Picnic_South, SitSpot1
Expected: "a short hop" (260 4.2's table).   Actual: the non-collidable 5 × 0.9 × 4 union puts SitSpot1 3.7 studs behind the face. Its hop runs 5.95 studs from the arrival ring in 0.35 s (17 studs/s), because the hop's time grows only with rise.
Impact: a quick leap across the blanket for those two seats; they still seat.
Fix: architect — accept, or add a Balance.Prop row for seconds per flat stud that startHop adds.

#3 [LOW]: D43.1's straight starts: 17 of 84 are walled off before the hop radius
Location: report 260 section 11, D43.1; this report's SEATS table, last column
Expected: every start 10 studs in front, left, right and behind seats.   Actual: from 17 starts a straight walk stops farther than SitHopFromStuds (5.5) from the mark:
- Kite summit's terrain step: 4;
- Prize beds' BedFence and trail posts: 5;
- Mill Pond's back fence and bench corners: 6;
- the spawn pad: 1;
- a pumpkin cluster: 1.
Impact: from those spots the walk gives up after SitWalkSeconds and nothing happens, as designed: there is no sitting through a fence. Several are conservative: a walker slides round a corner or post, climbs the slope, or steps onto the pad.
Fix: GM / roblox-playtester — run D43.1 from starts on each seat's open side (the table marks them). Read a fenced start as the walk-gives-up case, not a failure.

#4 [LOW]: Balance.Prop.SitReachStuds has no reader now
Location: ReplicatedStorage.Shared.Config.Balance, Prop.SitReachStuds = 2 and its A10 comment
Expected: removed once B1's PropLife is in (260 6.4; W1a's own comment says so).   Actual: present and unread.
Impact: none at runtime; a stale row.
Fix: luau-scripter A (W2's Balance chunk) — remove the row and its comment lines. After that, an undo of B1 must put the row back first: w1c-sit-undo.luau refuses without it.

#5 [LOW]: Two local ray constants instead of Balance rows
Location: PropLife SIT_RAY_UP_STUDS = 3, SIT_RAY_DOWN_STUDS = 12
Expected: every number a Balance row.   Actual: the seat front's ground ray (260 4.2's "3 studs up, 12 down") is named locals beside the shipped RIDE_RAY_UP_STUDS and RIDE_RAY_DOWN_STUDS. W1a's rows did not include them, and Balance is not mine to edit.
Impact: none; it is a probe's reach, not a tunable.
Fix: luau-reviewer — accept on the file's precedent, or W2's Balance chunk adds Prop rows and PropLife reads them.

#6 [LOW]: Touch auto-jump on a blocked walk is unverified
Location: PropLife stepWalk (`humanoid.Jump` cancels the walk); StarterPlayer.AutoJumpEnabled true
Expected: a touch player's walk into a seat ends in a stall hop.   Actual (unverified): the PlayerModule writes Humanoid.Jump from the jump input every frame, so the engine's auto-jump should not read as a cancel, but no touch device was in the loop.
Impact: at worst, a touch player walking into a seat side from 5.5+ studs gets a jump instead of a sit. A second press within SitHopFromStuds then hops at once.
Fix: roblox-playtester — one D43 blocked walk under touch emulation; if it cancels, luau-scripter reads the jump request instead.

#7 [LOW]: A bench was not sat on in this play window
Location: the play check above
Expected: a bench seated with real input.   Actual: the transport ended at the Prize Field and the Prize offer took E; the window was closed at under 4 minutes.
Impact: the bench path is unproven in play, though its code is the stack's and its geometry is proved.
Fix: GM — D43.1 (any FieldBench or MillBench seat from its open side).

WAITING ON AIDEN:
- None (B1 rides on report 260's R-A live_publish ask, already recorded)

TOTAL: 1 script, 768 lines
READY FOR REVIEW

GAME MASTER (2026-10-26): ACCEPTED.
- Verified in Studio at about 17:45 UTC: PropLife is 29,125 B djb2 2940414349, equal to this report and to the disk file. W1a's Prop rows are present.
- Rulings:
  - #1 (the shins pass the seat's front edge for about 0.1 s): accepted for R-A. A1's climb (R-B) owns the stacks' look. The W4 captures judge the benches; the lever there is SitHopArcStuds.
  - #2 (the far picnic leap): accepted for R-A; a seconds-per-flat-stud row is an R-B option.
  - #3: D43.1 runs from each seat's open side, and a fenced start reads as the designed give-up.
  - #4: W2's Balance chunk removes SitReachStuds.
  - #5: accepted on the file's RIDE_RAY_* precedent.
  - #6 and #7: D43 includes one blocked walk under touch emulation and one bench seated with real input.
