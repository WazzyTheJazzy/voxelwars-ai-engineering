=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.2 "the player's feel", release R-A, the DRILLS (GM decision 94). Live is v867 (Drop 5.1). The R-A build is in Studio, reviewed (264 PASS) and mirrored at 8f66904.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/265-drills-d52a.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md, section 11 (D42, D43, D45). Also read: reports 261-264 (264's "Not confirmed" list is the drill list), 252-drills-d51.md and drills/d5-fair-drills.md (lock, E2/E4, seeds).
Mode: drills only (none of A-E). Read and test; no script, GUI or world change.
Task: run R-A's drills in Studio play and report each item PASS or FAIL with its evidence.

RESULT: 20 of 21 items PASS. 1 FAIL: D43.3, a move key during the walk does not let the seat go (MEDIUM, owner luau-scripter). Not run: the touch check, because touch cannot be emulated through the MCP. Studio ended in Edit with no Dev* attribute anywhere, and its 71 scripts equal mirror 8f66904.

## How it ran

- **When.** Mon 26 Oct 2026, 18:25-18:57 UTC: four play sessions, all Memory mode, each under 5 minutes.
- **Build pinned (E1, 18:31).** Studio had 71 scripts whose djb2 sum is 158766686512, equal to mirror 8f66904's manifest. No Dev* attribute was on any of 10,540 instances. Not running. AgentHelpers absent. Undo52 present with 2 folders.
- **Lock protocol, every session.**
  - E2 (Edit) asserted the place and checked: not running, DevPlayLock nil, no Dev* attribute anywhere (8 services, every descendant).
  - It then set DevPlayLock "drills-265 <iso>", DevDataMode "Memory" and DevSeedJson. In S3 it also set DevD52Dark = true on the Balance ModuleScript.
  - E4 was the next Edit call after each stop. It cleared exactly those attributes, then scanned 11 services (every descendant) and found no Dev* left.
  - No foreign lock or play session was met, so there was no wait.
- **Seeds.** Each seed is DevSeedJson `{"tutorialStep":6,"coins":1000,"daily":{"lastDay":20752,"tile":1}}`, so no tutorial or gift panel runs. S2 adds a planted Prize block (D42.3).
- **No DevSeasonClock.** It was not needed: real time (Mon 26 Oct, about 18:42 UTC) is inside fall2026's Halloween dressing window, 26 Oct 00:00 to 2 Nov 00:00 UTC. The server read Dressing "halloween".
- **Transport.**
  - Character pivots (Client execute_luau) to each start point, standing at ground + HipHeight 2.64 + 1.
  - Every E, Space, W and F was a real key through user_keyboard_input. The face pick was a real left click through user_mouse_input.
  - DevHooks Rejoin with a season-lbs seed changed the Prize size (Main.devRejoin: leave, Seed merge, join).
  - D45 used raw Fair_Leave and Fair_Guess from the Client VM. The regatta start was E at the dock.
- **Measurement.**
  - Client: a recorder on Workspace.ClientFx.Games SitPhase and PropSeated changes and UserInputService keys. A Heartbeat sampler measures the seated root against the nearest SitSpot's pose (mark × (0, Prop.SitRootLiftStuds 1.5, 0)).
  - Server: an OnServerEvent counter on all 15 RemoteEvents (0 RemoteFunctions) for D43.7. Times below are seconds from the E press.

## Results

| # | Drill | Item | Verdict | Evidence (numbers read) |
|---|---|---|---|---|
| 1 | D42.1 | world/d52-02 proof: cell fronts | PASS | `RESULT: PASS`. 18 of 18 scratch clones took CanQuery true and PreciseConvexDecomposition. Both Pumpkin templates' fronts match DEPTH on 40 of 40 voxels (worst 0.0000), flat on 40 of 40. Every union's lit pattern equals its design: smile 12, wink 12, stars 14, kitty 12, wow 12, sleepy 8 (Templates and Assets). Front and back errors are 0.0000 worst. Templates equal Assets on all six. Scratch destroyed in the chunk (true). |
| 2 | D42.2 | no cell more than 0.03 proud | PASS | Same run: every lit cell of all 12 unions stands 0.0200 to 0.0200 in front of the template surface (allowed 0.01-0.03). |
| 3 | D42.3 | seeded Prize, face 4 (kitty), 3/10/20 studs | PASS | Server, Workspace.Runtime.Prize.Prize_45671162 (Dressing "halloween", PrizeFace 4). 125 lbs gives scale 0.4286 (D 3.000, bbox 3.00×2.79×3.01). 4,630 lbs gives scale 1.4286 (D 10.000). 37,040 lbs gives scale 2.8571 (D 20.000). At all three: 6 BaseParts (Body, Ribs, FaceFill, Stem, Leaf, Face). `Face` is a UnionOperation, FaceFit "Surface", Neon #ffd35c, at template-frame (0, 2.750, −2.750). `FaceFill` is #f5a43a (prizePalette.body) SmoothPlastic at (0, 2.750, −2.750). Model Face=4, Lbs 125/4630/37040. |
| 4 | D42.5 | JackGlow bursts at Face on a pick | PASS | UI path: F opened SeasonGui.FacePicker (Visible true), then a mouse click on FacePicker.Faces.Face1. PrizeFace went 4 → 1, the ring moved to 1 and the model rebuilt with Face=1 (Surface union plus FaceFill). The JackGlow pool (4 Terrain attachments) was created; one moved to (116.00, 8.86, −136.86), 0.000 studs from the Face union's position. The other three stayed idle at the origin. |
| 5 | D42.7 | front three-quarter captures, kitty, 3/10/20 | PASS (by eye) | Three captures (below). Every cell lies in the stepped front. No slab stands past the outline and no pit shows; the face area between cells is body-coloured. The Neon bloom spills a few pixels past the right-hand silhouette at 20 studs (glow, not geometry; item 2 measures the geometry). |
| 6 | D43.1 | Hub hay stack (HayBaleStack_01) | PASS | E at 9.00 flat from the mark (Mode "Prop"). Walk at once, Hop +0.394, Seated +0.822 s (limit 4.6). Sit true on 47 of 47 seated frames. Root to pose max 0.109. PropSeated "Stack01" = SitGroup. Facing dot 1.000. |
| 7 | D43.1 | Prize Field bench (HayBench_1.SitSpot2, FieldBench1) | PASS | From (102.3, −116.2), 9.00 flat. Hop +0.517, Seated +0.871. Sit true on all 45 frames. Max 0.109. PropSeated "FieldBench1". The start is 29 studs from bed 1's TendAnchor, so no Prize focus (262 #7). |
| 8 | D43.1 | Mill Pond bench (HayBenches.SitSpot2, MillBench1) | PASS | From (122.2, 66.3), 9.00 flat. Hop +0.579, Seated +0.971. Sit true on all 43 frames. Max 0.123. PropSeated "MillBench1". |
| 9 | D43.1 | Hub picnic (Green_Picnic_South.SitSpot2) | PASS | From (19.2, 19.0), 9.00 flat. Hop +0.351, Seated +0.740. Sit true on all 44 frames. Max 0.187. PropSeated "PicnicSouth". |
| 10 | D43.1 | Orchard blanket (Picnic_North.Blanket.SitSpot1, walk-on) | PASS | From (−151.2, −6.0), 9.00 flat. Walk onto the mark, then Hop (the settle) +0.507, Seated +0.857. Sit true on all 46 frames. Max 0.187. PropSeated "OrchardNorth". |
| 11 | D43.1 | KiteBench (SitSpot1) | PASS | From the front-right, (329.1, 129.6), 6.93 flat. Hop +0.312, Seated +0.703. Sit true on all 50 frames. Max 0.109. PropSeated "KiteBench". (The corridor starts north of SitSpot2 offer Kite, rank 1, not Sit: see Notes.) |
| 12 | D43.2 | Stack03 from behind (the stall hop) | PASS | From (29, 0), 9.00 behind. The walk toward the aim (16.5, 0) stopped against Guard_HayBaleStack_03 at (23.18, 0.04), 3.18 flat from the mark. Stall hop +0.861, Seated +1.289. Max 0.123. PropSeated "Stack03". |
| 13 | D43.3 | a move key mid-walk lets the seat go | **FAIL** | Twice (S1 and S2), from 9 behind Green_Picnic_North.SitSpot1. W was held from +0.40 to +0.71 s. The root steered 4.8 studs sideways; S2's frame log reads MoveDirection 1.00 on 8 frames, with WalkToPoint still the aim (0.75, −12). SitPhase stayed "Walk". The next stall check (5.2 flat from the mark) hopped the player at +0.834 / +0.863 and seated them on PicnicNorth at +1.224 / +1.213. Issue #1. |
| 14 | D43.4 | Space mid-walk lets it go | PASS | Space at +0.442 → SitPhase "" at +0.443 (one frame), Sit false, PropSeated "". The walk stopped and the player jumped free, landing 1.9 studs on at (−4.87, −12). |
| 15 | D43.5 | seated: Space stands up; a move after the grace stands up | PASS | Space stood the player up on the six seats of items 6 and 8-12, each within 1 ms of the press (for example Stack01: Space +2.649, Sit false +2.650), and again on Stack01 in S3. A move: W pressed on FieldBench1 (item 7) 1.75 s after Seated (grace 0.3) stood up at +2.622 (Sit false), and the player walked free. |
| 16 | D43.6 | the trailer ride (D38's figures) | PASS | Ride 1 (S2): E at 7.4 studs from the moving RideSpot (Mode "Prop"). PropSeated "Ride" for 36.01 s (lap 36). After the hop, the pin stayed within 0.463 studs over 920 Heartbeat frames (252: 0.52). Set down on Terrain with the root 3.64 over the ground (252: 3.64), Sit false, state Running. Ride 2 (S4): Space 1.637 s into the ride released it in 0.001 s, one frame (252: 0.05 s). Set down on Terrain, root 3.64, Sit false. |
| 17 | D43.7 | no FireServer during any of it | PASS | Server counter on all 15 RemoteEvents: 0 events from the player in S1 (230 s: items 6-13 and 15), in S2's ride window (75 s) and in S4's ride and jump (52 s). |
| — | D43 touch | a blocked walk under touch ends in the stall hop | NOT RUN | Touch cannot be emulated. The MCP has no touch input or device emulation. Studio's Device Emulator is a Studio UI toggle the MCP cannot press. UserInputService.TouchEnabled is read-only. 262 #6 stays open (Notes). |
| 18 | D45 | Drop52Open false on server and client | PASS | With DevD52Dark = true on the Balance ModuleScript, the server read Fair.Drop52Open false, Drop52Enabled false and Drop51Open true; the client read the same three values. |
| 19 | D45 | F1 and B1 still work dark | PASS | F1: all five growers' giants (fern, theo, mabel, rosie, bert) have Face as a UnionOperation, FaceFit "Surface", with FaceFill #f5a43a SmoothPlastic, 6 parts each. B1: Stack01 with real E: Walk, Hop +0.392, Seated +0.820, max 0.109, PropSeated "Stack01"; Space stood up. |
| 20 | D45 | regatta start, guess refusal, Fair_* as 5.1 | PASS | Regatta: E at the dock (Mode "Game", GameId "regatta") → server log `Fair_Start 3 0` → FairRound "regatta", FairRoundId 1. Fair_Leave → FairRound "" in 0.23 s. Guess at 6.66 studs from the GuessAnchor: notch 100 was taken (GuessDay 0 → 20752, GuessRevealAt 1793040750; profile fair.guess lbs 1000, trueLbs 1140). Notch 150, 2.2 s later (past the 1-s cooldown), reached the server and was refused: GuessDay and RevealAt unchanged, profile lbs still 1000, not 1500. Two earlier guesses from 181 studs (out of reach 16) wrote nothing. |
| 21 | D45 | DevD52Dark cleared and proved gone | PASS | E4 S3, the next Edit call after the stop: "Balance.DevD52Dark removed", Balance attributes now 0, Dev* left on 10,540 instances: none. |

## Captures

Copied from the session's tool-results folder to `T-Interactive/games/giant-pumpkin/reports/v2/265-captures/`. Each is a front three-quarter view (the face looks along the Prize pivot's −Z; the camera is 45° to its right, above the face centre):

| File | Size | Camera → look-at |
|---|---|---|
| d42-kitty-03-studs-front-three-quarter.jpg (230 KB) | 3 studs, 125 lbs | (121.5, 3.9, −134.5) → (116, 2.0, −129.9) |
| d42-kitty-10-studs-front-three-quarter.jpg (348 KB) | 10 studs, 4,630 lbs | (129.0, 9.5, −142.0) → (116, 4.6, −130.8) |
| d42-kitty-20-studs-front-three-quarter.jpg (384 KB) | 20 studs, 37,040 lbs | (140.0, 17.0, −153.0) → (116, 8.5, −133.5) |

The 3D view drew in all three, and each capture returned on its first try. These are the first on-screen pictures of the kitty face on the surface (263 #3).

## Sessions (UTC, 2026-10-26)

| Session | Lock set → cleared | Play (about) | Dev* set | Drills |
|---|---|---|---|---|
| S1 | "drills-265 2026-10-26T18:35:37Z" 18:35:37 → 18:40:00 | 18:35:45-18:39:50 (4.1 min) | DevPlayLock, DevDataMode Memory, DevSeedJson | D43.1 ×6, D43.2, D43.3 (1st), D43.5, D43.7 |
| S2 | "drills-265 2026-10-26T18:41:51Z" 18:41:51 → 18:46:37 | 18:41:55-18:46:30 (4.6 min) | the same, seed with a planted Prize (face 4, 125 lbs) | D42.3, D42.7, D42.5, D43.4, D43.3 (2nd), PlayerModule location, D43.6 ride 1, D43.7 |
| S3 | "drills-265 2026-10-26T18:47:51Z" 18:47:51 → 18:51:10 | 18:47:55-18:51:00 (3.1 min) | the same, plus Balance DevD52Dark true | D45 |
| S4 | "drills-265 2026-10-26T18:52:46Z" 18:52:46 → 18:54:05 | 18:52:50-18:53:55 (1.1 min) | DevPlayLock, DevDataMode Memory, DevSeedJson | D43.6 ride 2 (jump), D43.7 |

D42.1 and D42.2 ran in Edit at about 18:51:30 with no lock held: world/d52-02 verbatim, sha256 1b014ea3…07d4, the file of commit 8b9a236.

Console (read at the end of S3): the designed "PlayerData: mode Memory" notice and 5 CorePackages UIBlox "FoundationProvider not found" engine warnings. Nothing from Main, a Service or a Client module. I did not read the console in S1, S2 or S4.

## Clean-up proof

- **After every session.** E4 removed exactly what its E2 set ("DevPlayLock removed (drills-265 …); DevDataMode removed; DevSeedJson removed", plus "Balance.DevD52Dark removed" in S3). Each E4 then found Dev* left anywhere: none (10,529-10,540 instances).
- **Final E4 (S4, 18:54:05).**
  - Dev* left anywhere: none on 10,540 instances, and the Balance ModuleScript carries 0 attributes.
  - Scripts: 71, djb2 sum 158766686512, EQUAL to mirror 8f66904.
  - Scratch folders (D52Temp, D52ProofScratch, D52Diag): none.
  - Undo52: 2 folders (untouched). AgentHelpers: absent.
  - running false.
- **get_studio_state:** Edit; DataModels: Edit only.
- **Not done.** No save, no publish and no commit. I did not touch gamemaster/, the HOLD FAST place or .secrets. No script, GUI, tag or world part was changed. The only Studio writes were the session attributes above and the proof's own scratch folder, which it destroyed in the same chunk.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None

REMOTES:
- None (no remote added or changed; Fair_Leave and Fair_Guess were fired raw from the Client VM for D45 only)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None kept. Transient ones: ServerStorage DevPlayLock, DevDataMode and DevSeedJson, and the Balance ModuleScript's DevD52Dark (S3), each removed by E4. workspace.D52ProofScratch was created and destroyed inside the d52-02 chunk.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no data change; saves stay v4; every session ran in Memory mode)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. N/A: no script was written. All 71 scripts are hash-equal to mirror 8f66904 before (E1) and after (final E4).
- [x] Remote cross-reference: N/A (no remote touched). D43.7: 0 player remote events while sitting and riding.
- [x] Purchase-finished handlers UI-only (R2); ProcessReceipt assignments in place: 1 (untouched, not exercised)
- [x] Every handler: RateLimiter, typeof, range, existence, state. N/A: no handler touched. D45 saw Fair_Guess's day rule refuse the second guess and its reach rule refuse two from 181 studs.
- [x] Every DataStore write has a literal pcall( (E4): N/A. Memory mode only. SCHEMA_VERSION = 4 (unchanged)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). N/A: no code written.
- [x] Instances proved: E1 and E4 scans, the Prize model read on the server, the giants read on the client, get_studio_state Edit
- [x] get_console_output clean (S3 read: the Memory notice plus 5 engine UIBlox warnings; S1, S2 and S4 were not read)

ISSUES:
#1 [MEDIUM]: A move key during the walk to a seat does not let the seat go, and the stall rule then hops the player onto it
Location: StarterPlayer.StarterPlayerScripts.Client.PropLife, controls() / moveInput() / stepWalk (mirror PropLife.luau:341-372 and 487-507)
Expected: D43.3 / 260 section 4.2: a move input during the walk lets the seat go (SitPhase "", Sit false, no pin, the player free).   Actual: W was held for 0.31 s mid-walk on two runs. The humanoid steered (MoveDirection 1.00, 4.8 studs sideways), but SitPhase stayed "Walk". At the next 0.4-s stall check (within 5.5 of the mark, no progress toward the aim) PropLife hopped the player onto the seat: Seated at +1.224 s and +1.213 s.
Cause: in this Studio build (version-7aaa6838d36c4448) the engine's PlayerModule is not under PlayerScripts.
- The client's PlayerScripts holds only FairClient, RbxCharacterSounds and Client.
- The PlayerModule is StarterPlayer.PlayerModule (a ModuleScript with a PlayerScriptsLoader Script and a ControlModule). This is the new Input-Action layout. The install's own file (ExtraContent/scripts/PlayerScripts/StarterPlayer/PlayerModule/init.lua) returns a table with no GetControls.
- So controls() returns nil and moveInput() reads false on every frame.
- The other check, WalkToPoint ≠ aim, misses keyboard steering: Humanoid:Move leaves WalkToPoint at the MoveTo goal (read: the aim on every walk frame).
- This is the case 264 flagged ("If it ever did not, moveInput() would read false"). With the stall rule it is worse than "only a jump or the 4-s timeout": a player who walks away within 5.5 studs of the mark is grabbed within 0.4 s.
Impact: a keyboard or stick player who presses Sit and changes their mind gets hopped onto the seat if they are still within 5.5 studs. Beyond that, the walk holds the seat until SitWalkSeconds (4 s) ends it. A jump still cancels (D43.4 PASS). No data, remote, purchase or security effect. B1 is lit, so this ships with R-A.
Fix: luau-scripter — base the walk's move-input check on something that does not need PlayerScripts.PlayerModule:GetControls(), then re-run D43.3 and drill both PlayerModule layouts.
- One option is the steering test ActionBubble's tapped-slot walk already uses: humanoid.MoveDirection against the walk's direction, WALK_KEEP_DOT.
- Measured in this build: MoveDirection 0.00 on every MoveTo frame and 1.00 while W was held. PropLife's own comment says MoveDirection "cannot tell" under the classic module, so prove it there too.
- Related, unverified effect: FairPlay.controls() (FairPlay.luau:548) uses the same lookup, so in this build FairPlay.setControls() returns silently and never disables the controls during a round. The round's pin holds the rider.
- Whether live clients load the same PlayerModule layout is not verified here.

## Notes (no action needed unless the GM rules otherwise)

- **Touch (262 #6) stays open.** The new ControlModule still writes `humanoid.Jump = playerData.isJumping` in its update (ControlModule/init.lua 700-730), so 264's argument (Jump is overwritten each render step before PropLife reads it) plausibly carries over. 264 cited the classic module's lines, which this build does not load. A device with touch, or Studio's Device Emulator pressed by a person, is the remaining test.
- **KiteBench.** From the open corridor north of SitSpot2 the bubble offers Kite (OfferRank 1) rather than Sit (Prop 3), so E there starts a kite flight. The sit works from the front and front-right. This matches 252 #6's lookout seat and the OfferRank table.
- **Ride set-down figures.** The distance from the trailer's centre read 7.48 studs (0.3 s after the release) and 6.12 (0.9 s after), against 252's 5.2. Both were read while the trailer kept moving at 3.1-3.5 studs/s, so they do not compare with 252's figure. The rule held both times: on Terrain beside the trailer, root 3.64 over the ground, Sit false. In S3 the jump-release ride did not run. A first E started no ride (no PropSeated change; the focused Prop offer was not the RideSpot). On the next try the RideSpot read 1,000,003 studs away (the tractor off the map between laps, CountrysideLife). S4 repeated the ride.
- **Untracked folder.** `reports/v2/aiden-play-notes-2026-10-26/` is untracked in the worktree. It is not mine and I left it alone.

WAITING ON AIDEN:
- None

TOTAL: 0 scripts, 0 lines (drills only)
READY FOR REVIEW

GAME MASTER (2026-10-26): 20 of 21 accepted.
- D43.3 FAIL is real (MEDIUM, lit with B1), so it is fixed before R-A. The fix:
  - stepWalk lets the seat go when the humanoid's MoveDirection heads more than 60 degrees off the aim. This is ActionBubble's WALK_KEEP_DOT rule, which needs no PlayerModule lookup.
  - It folds in review 264 #2's comment.
  - Then D43.3, D43.4 and one D43.1 seat are re-drilled.
- The touch check stays open (no emulation through the MCP). 264's argument holds for the new ControlModule too: Jump is written each update.
- FairPlay.controls() shares the failing lookup, so in this build setControls() returns silently and the round's pin holds the rider. This is pre-existing (live since Drop 5). It goes to R-B's W3, which edits FairPlay for `fov`.
- KiteBench: the corridor north of SitSpot2 offers Kite before Sit, by OfferRank (as 252 #6). Accepted.
