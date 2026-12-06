# BUGS

## CRITICAL
- None open

## HIGH PRIORITY
- None open

## MEDIUM PRIORITY
- [ ] #61: At the helm with GuideCue Button:AnchorButton, ShipHud.HelmPanel.AnchorButton.GuidePointer (the R key plate and arrow, 75x75 at (1481,193)) overlaps CargoLabel (231x69 at (1387,167)) at 1651x1153 while two chests are racked. First read in cycle 17 (cycle 11 never read it); not caused by cycle 17 (no GuiObject changed). Found by computer-player, cycle 17 call T (#1) — ui-designer (the recorded fallback: hide CargoLabel while AtHelm or AtCannon, or move one so the rects never intersect at desktop and phone sizes), then re-read with the walkthrough step-9 overlap snippet (cycle 18: not folded; any fix changes the live Harbor HUD; next Harbor-visible slot)

## LOW PRIORITY
- [ ] #64: SplashButton's hover tint is invisible while the button is ready: ShipHud.UIAnimations tints the button's own BackgroundColor3 (#23262A), and a full CooldownFill (#2E8BC0, same corner radius) covers the face, so only the 0.97 press scale shows on desktop (phones have no hover). Found by ui-designer, cycle 18 (#1) — luau-scripter in a later Harbor-visible slot (UiSkipAnim on SplashButton and let StealView tint CooldownFill, or extend UIAnimations to tint the fill; ShipHud.UIAnimations had to stay byte-identical in cycle 18)
- [ ] #62: A ship's ladder TrussPart (e.g. Rival_1.LadderStarboard; the same build on every Sloop) is climbed by walking into it, and its top ledge is 8.7 studs from the ClimbPrompt (reach 8), so a walker ends on a ledge about 1 stud under deck height, not aboard, and must drop back into the water and press E. Pre-existing since M1. Found by computer-player, cycle 17 call S (#1) — world-builder (decide: the prompt reach/placement so the ladder top is inside reach, or a non-climbable truss so E is the only way up), then re-probe both ladders by walking into them and stepping from the top onto the deck

- [ ] #46: HelmPanel.LeaveHelmButton ignored the first click 2 of 4 times in call 3 (AtHelm stayed true; a second click worked); not deterministic, possibly the MCP click path or a UIAnimations press tween. Found by computer-player, cycle 12 call 3 (#2) — ui-designer (check whether the button is briefly non-interactive after a helm command) Cycle 13 call 3: 0 of 4 first clicks missed (every click 4-25 s after the last helm command, so the fast case was not re-created); kept open one more regression. Cycle 14: L10 was not part of call H (dropped by the M5a Build Order); call O's first LeaveHelmButton click worked; still one more regression.
- [ ] #47: While the ship is moored at the isle, GuideRules counts any BoardPrompt as the isle bollard's: a carrier on land far from the isle (only reachable by a ~900-stud swim with a chest; ReturnButton hides while carrying and a reset ends the carry) can be cued to their own berth's refused Board or the far IsleLanding marker. Pre-existing, not a regression; not exploitable. Proven fix (gate both isle clauses on s.nearIsle ~= false) and treasure rows 40-42 in gamemaster/reports/cycle-013/luau-reviewer-guide.md #1. Found by luau-reviewer, cycle 13 — luau-scripter at the next GuideRules touch, with the #36-residual guide item
- [ ] #48: While seated at the helm (AtHelm true, SeatPart HelmSeat), the engine's own "E Take helm" billboard for HelmPrompt still draws (HelmPrompt.Enabled true; ActionButton correctly hidden); visible in gamemaster/reports/cycle-013/c13-x-isle.png. Pre-existing. Found by the Game Master's session S, cycle 13 — luau-scripter (ui-designer cycle 13 #1: in HudController conditionsAllow return false for HelmPrompt while AtHelm and CannonPrompt while atCannon(), and call refilterAll() from the AtHelm/AtCannon branches of onPlayerAttribute; applyFilter restores only what it hid)
- [ ] #49: The selected Shipwright tab's colour-emoji glyph almost disappears on the amber selected fill (palette glyph 1.03:1 on SELECTED_FILL 255,180,59; c13-shipwright-open.png). Pre-existing; the amber look dates from text tabs. Found by ui-designer, cycle 13 (#2) — ui-designer (keep the tab dark and carry selection with the amber SELECTED_STROKE at 3 px in ShipwrightGui UIAnimations; capture with Render > 0)
- [ ] #50 (optional): The practice ship's plank pips float with no backing and lit-vs-lost contrast 2.54:1 (PIP_LIT_COLOR A8743F, PIP_LOST_COLOR 5A3A22), unlike the HelmPanel gauge pips. Pre-existing, judged from code. Found by ui-designer, cycle 13 (#3) — luau-scripter at the next ShipVisuals touch (PRACTICE_BACK backing + UICorner; lift PIP_LIT_COLOR toward the game amber)

- [ ] #51: The aim coach can flip AimUp/AimDown at a pitch between two 3-degree steps (cycle 13 call 3, Fight step 5: AimUp at pitch 0, AimDown at pitch 3; firing at 0 hit). Intermittent. Found by computer-player, cycle 13 (#1) — luau-scripter (pitch-deadband hysteresis in GuideRules.aimCoach: keep Fire while |error| is under one aim step) Recurred cycle 14 call H (Fight steps 4-5: Fire at yaw 0/pitch 0 turned to AimUp with no input; at pitch 3 AimDown, then AimUp at 0, then Fire at 3; converged in two clicks both times; the cue follows something that moves, e.g. the AI's heading).

- [ ] #53: The berth numerals are small on all eight BerthSigns (about 10 percent of the 3-stud board: BerthLabel TextScaled caps at 100 px on an 800x600 FixedSize canvas), and the left-facing signs (Berth2, 4, 6, 7) read about 2.6:1 white on the lit blue face. Pre-existing since Berth1-4; Pier2/Pier3 make kids read them from farther away. Cosmetic: the berth is chosen by the BoardPrompt, not the sign. Found by ui-designer, cycle 14 (#1) — world-builder (all eight BerthGui.CanvasSize 400x300; BerthLabel TextStrokeColor3 12,40,84 at TextStrokeTransparency 0.5; one capture per face direction), at the M5b/M5e world touch
- [ ] #54: At the port moved slots 2/5 stand point (ship-local (-6.80, 8.64, 0.55)), the ActionButton stayed hidden for 10.7 s before the sink with a slot-2 hole open about 7 studs away (holes=2, water 0.79-0.8); the starboard mirror (pass 3) showed "Patch hole" continuously until the sink. Not reproduced; no prompt Enabled state was captured in pass 2. At worst a late patcher on the port side cannot patch in a doomed ship's last 10 s. Found by computer-player, cycle 14 (call H #3) — architect (add the read-only prompt observer to Fight step 9 as a designed transport and repeat the port slot-2 read once); luau-scripter only if it reproduces

- [ ] #56: `Infinite yield possible on 'Players.<name>.PlayerGui:WaitForChild("ChartBeacon")'` (ChartController line 24) at the start of slow local Play sessions (cycle 13 session S run 1; cycle 14 session H; cycle 15 sessions D, V and R, V rendering 29/s; not in B, the playtester's boot or calls H and V). ChartBeacon always exists moments later and the controller proceeds, so nothing is lost; the warning is noise in the boot console. Reopened per cycle 14's rule (it recurred on a normal start). Found by the Game Master's drill runner, cycle 15 — luau-scripter (wait for ChartBeacon with PlayerGui.ChildAdded or a WaitForChild timeout loop that does not warn)
- [ ] #57: The anchor ⚓, person 👤 and two-person 👥 emoji draw in one fixed blue with near-zero luminance contrast on dark surfaces (toast anchor 1.08:1; berths anchor on a tile 1.23:1; Fallback 👤 1.27:1; Stay ⚓ on brown 1.36:1); colour emoji ignore TextColor3 and draw no text stroke. The meaning is always carried by text or a number too. Found by ui-designer, cycle 15 step 7c (#1) — architect/luau-scripter (a copy sweep: end those toasts with ⛵ or 🏠 and use ⛵ in the berths label; keep ⚓ on Stay; capture any new glyph first)
- [ ] #58: The VoyageBeacon reads by hue only against sky (sail 1.02:1, base 1.12:1 in luminance) and, from the spawn pier, its glyph rests on the left lamp roof, so it can read as a lamp topper. It renders (c15-beacon-check.png). Found by ui-designer, cycle 15 step 7c (#2) — luau-scripter (Balance.Voyage.BeaconPosition Vector3.new(21, 18, 252)) and optionally a shared beacon disc for ChartBeacon/ShipwrightBeacon/VoyageBeacon (Glyph background RGB 58,63,69 at 0.25, UICorner 28 px) (the disc sets BackgroundTransparency on a script-owned billboard, so the Game Master assigns it to the scripter)
- [ ] #59: On large or near-square windows the CrewGui glyphs and labels stop growing at their UITextSizeConstraint caps while their boxes grow, and the curtain glyphs are fixed-size, so the panel and curtain look sparse at 1652x1153 (legible; phones unaffected). Found by ui-designer, cycle 15 step 7c (#3) — ui-designer (raise the caps: Close X, HeaderIcon, FriendsIcon 14..64; Go/Stay Glyph 14..80; NameLabels 14..36; Fallback 14..72; curtain ShipGlyph and WaveGlyph TextScaled with MaxTextSize 120 and 80), then re-capture at a phone aspect
- [ ] #60: A party harbor's withdraw (MatchmakingService closeIfIdle :350-351 and startReservation :409-411 → HarborRegistry.withdraw) removes the reserver's u_ unconditionally. If the reserver's own JoinParty hand failed and it later sailed a ReserveSolo from the board within the 45 s watchdog of the last other member, its new listing is deleted until the next refresh (self-heals; no data, lock or shared-harbor impact; dark until M5g). Found by luau-reviewer (handoff-registry), cycle 16 #1 LOW — luau-scripter (add HarborRegistry.withdrawParty(psid, userId) = forget(userId, psid) then remove s_ and h_; call it from both party sites; exact code in gamemaster/reports/cycle-016/luau-reviewer-handoff.md #1), with the architect folding it into Script Modifications and any registry-count drill at the next M5 touch

## FIXED
- [x] #63: The Studio-only RivalCarrier dummy's R15 UpperTorso and LowerTorso collide in play (Dummy read `collide=2`, expected 0): StealService.buildCarrier sets CanCollide false, but the R15 Humanoid turns it back on for the torsos, and a colliding part ignores CanQuery false. StealService.rivalSpotBlocked therefore sees an empty-handed carrier left standing on the old rival, and 'SpawnRival (port)' answers `refused blocked` (drill SP3, SP5). Studio drill code only, behind RunService:IsStudio(); no live path. HIGH by the M5c2 drill rule (a miss in SP1-SP9). Found by the Game Master's drill session SP, cycle 18 — luau-scripter (cycle 18 fix round 1, after the architect's decision), then re-run SP1's Dummy read and SP3/SP5's SpawnRival — fixed cycle 18 (fix round 1: the dummy joins the Studio-only DevNoCollide group, and rivalSpotBlocked excludes it; SPR 6/6: group=16/16 pushers=0 seen=0 on Server and Client, SP3/SP5 spawn Rival_2/Rival_3)
- [x] #55: On an open-sea server (Studio only while Server.OpenSeaEnabled is false), with the ship anchored inside the isle's mooring range (MooredAt=Isle), E at CannonPort1's stand point fires the hatch's AshorePrompt ("Go ashore") instead of the CannonPrompt: both are E, OnePerButton, reach 8, and the hatch point (0,5.5,-7) is about 5.9 studs from the forward seats (±5.5,5.5,-9); the engine does not pick the nearer one. The aft cannons (CannonPort2/Starboard2, 13.4 studs from the hatch) work, so call O still reached its goal. Reported HIGH by computer-player call O (#1); the Game Master rates it MEDIUM: it cannot occur on any live server (every live server is a Harbor, where CannonPrompts carry InSparringOnly and the isle moor point (-380,0,-630) is 271 studs from SparringWaters' centre, radius 150; the server refuses too), it does not block the goal, and Stow and Bank share the hatch point without a conflict (cannons need empty hands; banking is inside safe water). It must be fixed before M5g. Found by computer-player, cycle 14 (call O #1) — architect (decide in M5c's prompt-layout work: move HoldHatch 8+ studs from the forward seats, or hide/refuse AshorePrompt while a cannon prompt is in reach) then luau-scripter or world-builder — fixed cycle 17: OpenSea-only client nearest-wins for your own ship's hatch AshorePrompt, BailPrompt, RepairPrompts and CannonPrompts (HudController); session N1-N5; no template change
- [x] #52 (closed, cycle 14): not a game bug but a test-transport artifact. The Under-way walk chunk leaves Humanoid.WalkToPart = HullRoot, and AgentControl.moveTo's world goal is then read in hull space (call H #1: WalkToPart=HullRoot WalkToPoint=(0, 8, 8) after the chunk; moveTo returned 50.999 again, and the swimmer drifted along hull.CFrame * goal). The walkthrough fix (M1 step 8: one more Under-way walk leg instead of moveTo) is in the doc-sync next_planned row
- [x] #36: a carrier off the ship away from the isle is guided aboard like anyone off the ship (a BoardPrompt serves a carrier only where BoardingService boards one; IsleLanding only while moored at the isle) — fixed cycle 13 (L1 rows 29-33 bite on the old code and pass on the new; L7d on the real isle path)
- [x] R1 (cycle-11 U residual): the guide cues the ReturnButton after a reset ashore at steps 3-4 (GuideView nearIsle, Guide.IsleNearStuds 400) — fixed cycle 13 (L1 R1a-R1f, L7a-c; c13-p-l7b-return-cue.png)
- [x] #41: ChartGui ChestLabel on one line (TextScaled false, TextSize 18, TextWrapped false; 172x18 in 180) — fixed cycle 13 (L2, c13-board-zoom.png)
- [x] #42: the chart chest copy reads "Chest worth 150 🟡" (no price shape) — fixed cycle 13 (L2, c13-board-prompt.png)
- [x] #43: the Beacon snippet prints action=(hidden) while ActionButton is hidden; Part A step 8 and C7 read it — fixed cycle 13 (L3a, L3c)
- [x] #44: drill C5b's pin answers GetAttributeChangedSignal("MooredAt"); chunk 3 read seen=...@Dig3 moored=Isle anchor=false — fixed cycle 13 (L4)
- [x] #31: ShipwrightController hides this client's ShipwrightPrompts while the panel is open and restores them on every close path — fixed cycle 13 (L5 open/close/reset, c13-shipwright-open.png)
- [x] #30: plank pips carry a 4 px PipCorner — fixed cycle 13 (call 3 L8: Pip1-3=4/PipCorner)
- [x] #45: Fight step 8 reads exactly one PracticeBack within 0.5 s of added:Ai_1, either order — fixed cycle 13 (call 3 L11: same stamp)
- [x] #33: engine exclusivity (OnePerButton, nearest prompt) documented; step 9.3 three-way read — fixed cycle 13 (L9: "Bail water" twice with BailPrompt.Enabled true and a Bail click dropping water by exactly 0.10, "Patch hole" once)
- [x] #38: Treasure walkthrough drift after step 8b — fixed cycle 12 (architect patches P50-P52 in gamemaster/reports/cycle-012/roblox-architect.md; Charts Part A)
- [x] #39: the steering chunk furls and re-raises between calls — fixed cycle 12 (P50-P52; Charts Part A; cycle 13: "isle reached" on the first call twice)
- [x] #28 (accepted, cycle 13): the slab is the target-end yellow band, NearCameraStuds is the wrong lever, and it is cosmetic (Risk Areas)
- [x] #29 (accepted, cycle 13): visual only; AiShips never collide with Ships, Characters or LocalCharacter (playtester Test 8); patrol avoidance is next_planned for M5 (Risk Areas)
- [x] #32 (closed, cycle 13): not reproduced across 10 climbs with diagnostics (cycle 12: 4; cycle 13: L6 2 + call 3 4), the observer armed; a refused line reopens it
- [x] #37: the four harbor berth BoardPrompts now read "⚓ Board" like the isle bollard (world-builder, cycle 12 step 1c); computer-player call 3 read "⚓ Board" at the gangplank — fixed cycle 12
- [x] #35: the Fight loss drill's slots 2/5 patch stand point moved (Charts walkthrough); call 3 arrived 9.20 studs from CannonStarboard2.CannonSeat (reach 8), ActionButton "Patch hole", HolePatched logged — fixed cycle 12
- [x] #40 (HIGH): the Charts X never drew at the isle after a real take (a TextScaled BillboardGui label whose Text changes off-screen gets no layout, TextBounds 0,0). ui-designer set ChartBeacon.Glyph TextScaled false, TextSize 48; drills 7a proved it on the real path (TextBounds 29x48 after six takes and at the isle; c12-x-isle-fixed.png) — fixed cycle 12; doc sync cycle 13 (L3)
- [x] #34 (MEDIUM): the doubloon glyph U+1FA99 (and U+1FA9C on the Overboard step since M1, U+2715 in the Shipwright StatusIcon since M3) rendered as an empty box; replaced by 🟡, 🏊 and ❌, with a glyph rule and a Test 5 scan — fixed cycle 11 (W)
- [x] (cycle 11, MEDIUM, review): a chest in hand at steps 5-6 was guided to the helm (which refuses a carrier) or to a swim to the ladder; rule 2b now guides a carrier as Stow at every step, proven in play (Part A step 8b) — fixed cycle 11 (V)
- [x] (cycle 11, MEDIUM, ui-designer): HullStripes "Midnight" overflowed its 58 px tile at 844x390; DisplayName "Night", Id unchanged — fixed cycle 11 (X)
- [x] #21 (LOW): edgePlacement's ray starts at the centre clamped into the tightened track (and falls back there), so a
  short layer (< ~194 px) can no longer park the edge arrow mid-screen. Every real layer is bit-identical (20000-case
  sweep); 4 new check cases (167/133 px); 37509 short-layer targets all in 0.255..0.615 and on their ray — fixed cycle 8
- [x] #22 (LOW): swim routes detour Guide.Trail.SwimObstacleNames {"RudderBlade"} after the hull, on the side away from
  the hull (swim astern / off stern `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort` 57.4 / 57.9). Check rows 0 failed;
  min chevron clearance from the blade 3.000 (level and rotated); reviewer sweep of 47252 swims: 0 rudder crossings
  — fixed cycle 8
- [x] #23 (LOW): GuideTrail's world rays exclude Workspace.Ships plus every player's character, rebuilt at the World
  tick only on a change (in play: [Ships, 1 character], no rebuild on the next tick) — fixed cycle 8
- [x] #24 (LOW): a height sample within 0.001 of a cell edge reads every touched cell (cellSpan) and takes the highest;
  whole-stud feet on the hull edge read the deck in both poses, buried 0; treads still 6.35/7.35/8.35 — fixed cycle 8
- [x] #25 (LOW): the target ladder is held by GuideRules.ladderSide (the jumpSide hysteresis, ±2 studs); 5 check cases;
  GuideView's single-line change keeps 187 top-level locals — fixed cycle 8
- [x] #26 (LOW): the step-6 ride probe now aims the camera at the capstan first and counts empty frames (pass: samples
  >= 60, empty <= 3). Computer-player cycle 8: samples 206, empty 0, routeDev/yDev/upDev 0 — fixed cycle 8
- [x] #27 (LOW): arrowheads 4/2.5/1 (WidthStuds 4, RowNarrowStuds 1.5): half the width equals ObstaclePadStuds, so no
  wing passes a padded face. ui-designer: no readability loss at a glance or edge-on vs 5/3/1 (spawn, toward the helm,
  before the drop) — fixed cycle 8
- [x] #19 (LOW): GuideView's 8 ATTR_* and 6 MODE_* constants fold into frozen ATTR and MODE tables (a pure rename at all 23
  use sites): 198 -> 187 of 200 top-level locals. Scripter's loadstring check: +13 extra locals compile, +14 fails
  "Out of local registers"; the reviewer counted 198 (cycle 6) and 187 (now) and diffed the rename — fixed cycle 7
- [x] #20 (LOW): the coach 5° note, the edge track's notch rule and `_edgeHalfHeight`'s Offset term now match the as-built
  code (architect cycle-7 patches P12/P13/P18; the reviewer confirmed GuideRules' resolve/rudderCoach/edgePlacement/
  isOnScreen byte-identical, comments only) — fixed cycle 7
- [x] #7 (LOW): step-done pulse and toast slide built in HudController (TutorialPanel.StepPulse UIScale 1 -> 1.08 -> 1,
  0.2 s each way; every toast slides 0.02 into place, 0.3 s Back Out; reduced motion followed live). Computer-player
  round 3 Motion probe: pulseMax=1.080 toastLift=0.020 rest=(1.000,0.190); Aiden liked both — fixed cycle 6
- [x] #8 (LOW): UIAnimations reads Balance.Ui.ButtonHoverLift/ButtonPressScale/ButtonHoverSeconds/ButtonPressSeconds
  (no literals left); playtester Test 2 — fixed cycle 6
- [x] #15 (LOW): HelmService.handBackNow returns whether it handed back and tryHelmExit warns "placed, not handed back";
  logging only. Computer-player round 3: no such warning at the step-6 and step-8 console checks — fixed cycle 6
- [x] #18 (LOW): edgePlacement uses the arrow's real half height and Guide.EdgeKeepOutTopY/BottomY (0.255..0.615).
  Game Master runtime check on a 320-px layer: arrow bottom at most 0.6089 in all four directions (was 0.6245)
  — fixed cycle 6 (reports/cycle-006/game-master-edge-check.md)
- [x] #6 (LOW): OwnShipMarker.MarkerArrow was static. It now bobs inside its billboard (Ui.MarkerBobScale 0.2 /
  MarkerBobSeconds 0.45, a HudController tween), follows ReducedMotionEnabled live, and is amber #FFB43B. The
  computer-player read arrowY varying in [0, 0.2] (cycle-5 round 1) — fixed cycle 5
- [x] #16 (LOW): the helm-exit spec step 1 now reads as two guard sets (wait on SeatPart/AssemblyRootPart; end
  unplaced on a departed player, failed guard, replaced or Dead Humanoid, character out of Workspace or re-claim),
  matching the as-built code. Doc only — fixed cycle 5 (architect round 1)
- [x] #17 (LOW): ShipHud.ReturnButton moved from screen centre (0.41,0.46) to the lower third, Pos (0.61,0.62)
  Size (0.16,0.13), beside ActionButton; the playtester and ui-designer checked for overlap — fixed cycle 5
- [x] #14 (CRITICAL): A moving server-owned ship saw every player-owned character displaced aft by
  speed x replication delay (3.3-4.5 studs at 12 studs/s); a copy inside stern geometry shoved the
  hull (Speed 0, ~200 studs in 10 s) and a player near the stern left AboardVolume. Architect TYPE C
  (cycle 4): the hull stays Dynamic and server-owned; collision group Characters (server, every
  character part) never collides with Ships, each client keeps its own character in LocalCharacter
  (collides); isAboard/inReach also test a lead point (deck velocity x Boarding.LagLeadSeconds 0.6)
  with Boarding.AboardGraceSeconds 1 of hold. Verified in play by the Game Master: standing at the
  stern lantern under way, the server copy sat 4.2 studs aft (local z 33.9) yet the hull held 12.00
  studs/s at 11/11 reads and AboardShipId held 11/11; anchored, the hull moved 0.01 studs in 10 s;
  computer-player round 3 saw 0.00 drift and a steady 12.0 — fixed cycle 4
- [x] #10 (HIGH): Leaving the helm under way dropped the character at the stern (on the colliding
  HelmSeat block / rail, outside AboardVolume). Now HelmSeat is CanCollide/CanQuery false and the
  helm exit is one deferred thread: wait for the SeatWeld to go, place at Helm.ExitOffset + stand
  height with the deck's velocity, hand the root back. Verified in play: client-local exits
  (3.06,11.64,27.30), (2.78,11.63,27.39) under way and (3.00,11.64,29.50) anchored, standing, aboard;
  computer-player round 3 (3.38,11.63,27.46) — fixed cycle 4
- [x] #11 (MEDIUM): The desktop chat window covered HelmPanel.SailColumn.SailUpButton. SailColumn
  moved to (0.72,0.20) and ReturnButton to (0.41,0.46) (UI Brief CoreGui corners rule); ui-designer
  round 2 checked both on desktop and phone; computer-player round 3 clicked SailUpButton by
  instance path first time — fixed cycle 4
- [x] #13 (LOW): The Speed attribute showed the commanded speed. ShipController now publishes the
  measured horizontal HullRoot speed: 0.006 moored, 12.0 under way, 0.0 pinned on the FinishGate
  buoy with sails set (Game Master reproduction and computer-player round 3) — fixed cycle 4
- [x] #12 (LOW): ClimbPrompt reach from a character that auto-climbed the truss. Closed as by design
  by the architect (cycle 4): a character who climbs the truss steps aboard through the gangway gap,
  which completes the step; the walkthrough now swims to the ladder's water point — closed cycle 4
- [x] #9: DeckFollow froze non-keyboard movement on a ship deck and left characters hovering: a
  MoveTo walk (server MoveTo, ClickToMove) leaves MoveDirection 0, so the idle lock snapped it back
  every frame (0.08 studs moved in 3 s vs 5.2 with DeckFollow off), and a lock taken mid-fall
  snapped Y, so the root hovered about 2 studs above the deck. Found by computer-player, cause
  confirmed in the Game Master's diagnostic session. Now: an active walk-to counts as walking, the
  lock is taken only when standing and settled (Deck.SettledSpeed), and drift is corrected in
  deck-local X/Z only (Deck.WalkToArriveStuds). Reviewed PASS (round 4); in play the root settles
  at local Y 8.63 and a MoveTo moves 5.27 studs in 3 s — fixed cycle 4
- [x] #1: ClickService.registerClick called RateLimiter.allow before the `player.Parent ~= Players`
  existence check, so a click arriving after a player left re-created the `_lastCall[player]` bucket
  that PlayerRemoving had already cleared — a permanent strong reference to a departed Player.
  Found by luau-reviewer round 1 (MEDIUM); existence check moved first — fixed cycle 1
- [x] #2: ClickServer's CLICK_DETECTOR_NAME constant read "ClickButtonDetector" while the world
  instance is "ButtonClickDetector"; harmless today (lookup is by class) but the fallback path
  would have created a second spelling. Found by luau-reviewer round 1 (LOW) — fixed cycle 1
- [x] #3: MainSpawn had Orientation (0, 180, 0), spawning the player facing +Z with their back to
  the only interactive object in the game; the world button was behind the camera and unclickable.
  Root cause was an error in the architecture document itself, which asserted that (0,180,0) makes
  the player face -Z — a part's default LookVector is already -Z, so 180 degrees flips it to +Z.
  Symptom found by computer-player round 1, cause found by the Game Master; spawn set to (0,0,0)
  (dot(look, toButton) = +0.983) and the architecture corrected — fixed cycle 1
- [x] #4: Lighting.FogEnd was 100000 against the architecture's 500. Found by roblox-playtester
  (LOW) — fixed cycle 1 by the Game Master
- [x] #5 (tooling, not the game): write-mirror.mjs derived its default output directory from
  `new URL(import.meta.url).pathname`, which is "/C:/..." on Windows, so path.resolve produced
  "C:\C:\Users\..." and the mirror step could never run. Now uses fileURLToPath. This would have
  blocked step 4 of every cycle on Windows — fixed cycle 1
