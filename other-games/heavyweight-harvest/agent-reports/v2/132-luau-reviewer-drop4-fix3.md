=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", the focused re-review of fix round 3
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/132-luau-reviewer-drop4-fix3.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (Game Master decision 29; decisions 27-28 and report 129 for context; scripter report reports/v2/131-luau-scripter-drop4-fix3.md)
Task: review fix round 3 against 420b66a (report 129 PASS). It adds the Prize Pumpkin camera turn (Trail.faceToward under the PrizeBanner moment, ClientState.momentRunning(except), Balance Trail.FaceAsideDegrees 20) and sets Stall.OpenStuds to 15.
Scope: FOCUSED.
- Read in full: 3 scripts, 1,475 lines (Client.Trail 456, Client.Season 746, FairClient 273).
- Read in part: the changed regions of Client.ClientState (125-138, 300-320, 420-480, 990-1104 to its tail) and Config.Balance (350-406, 545-566 to its tail).
- 16 integration points checked; they are listed under Cross-system and Q1-Q5.
- Out of scope: the other 43 scripts, which are byte-identical to 420b66a (report 129 PASS). Also runtime behaviour: I started no play session, so report 131's four sessions are the runtime evidence.
Completeness: every in-scope script read to its last line, counts matched (Trail 456, Season 746, FairClient 273, ClientState 1104, Balance 566).
- Studio equals the mirror: 47 scripts, 28,022 lines, djb2 sum 103,833,270,786.
- All 47 manifest rows and all 47 mirror files hash-equal to Studio, with 0 extra and 0 missing. AgentHelpers' 2 modules are excluded, as the dump excludes them.
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Nothing to judge. gate-d4-fix3.json: 47/47 files, blocking 0, findings [], on the mirror dated 2026-10-16T04:45:01.289Z (the manifest's own "at").

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: developer products are granted only in ProcessReceipt (ServerScriptService.Services.MonetizationService:385 binds processReceipt at 301). Passes go through the server-side PromptGamePassPurchaseFinished (MonetizationService:188, 386). No client PurchaseFinished handler exists; Satchel 6 and 269 are comments. All unchanged since 420b66a.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385
- PolicyService: not applicable. There are no paid random items and no trading, and this round touches no product.
- Free text between players: none. The only TextBox is Studio's MaterialPicker plugin GUI (RobloxPluginGuiService), not the game.
- Client-supplied amount/reward/position/outcome: none.
  - No remote or handler changed (remote-audit: 9 handlers, 10 callers), and Season_Tend still fires with no payload (Season:263-265).
  - The turn's target is the server's own model (Runtime.Prize.Prize_<UserId>.Body) or the bed's Soil. It moves only the local camera.

VERIFIED CORRECT:
- Nothing else moved:
  - `git diff 420b66a -- src-mirror` changes exactly 4 scripts, their 4 manifest rows and the manifest's "at". There is no untracked mirror file.
    - Config.Balance: Trail.FaceAsideDegrees 20 with its comment (367-369); Stall.OpenStuds 12 -> 15 (401).
    - Client.ClientState: momentRunning(except) (458-467).
    - Client.Trail: header 13-18, Face type 48-56, faceAllowed 213-217, newFace 219-245, beginFace 247-260, dropTrailFace 262-269, stepFace 276-278 and 288-294, show 353, hide 370, faceToward 389-413.
    - Client.Season: header 22-24, the Trail require 47, faceGiant 464-475, and its call at 484.
  - Studio script_read matches: Trail 1-456, Season 1-746, ClientState 420-480 and 990-1104, Balance 350-406 and 545-566.
  - ActionBubble (899 / 32543 / 3859963217) and Stall (567 / 19311 / 1254617361) are unchanged, as the report says.
  - Edit holds no Dev* attribute, no SeasonClockOffset and no DevHooks.
- Security:
  - No server code, remote or handler changed.
  - SeasonService.onTend (901-955) is unchanged: RateLimiter, patch, canWrite, season Open, bed, reach.
- Data: no data path changed. Schema v3 is unchanged (schema-guard 0, 63511b45536c0867).
- Memory and lifecycle:
  - No new connection, task, tween or instance.
  - `_face` holds one table for at most FaceSeconds (0.4 s). It is cleared on landing (stepFace 288-289) or when its rule fails (276-278), dropped by dropTrailFace (a trail's own turn), or replaced by a newer turn.
  - faceToward builds one table per tend. Tends are at least 1 s apart (RemoteCooldowns.Season_Tend 1). Outside a UTC midnight they are also 3 h apart (Season.ExtraTendGapSeconds 10800). So two turns never overlap in production.
- Cross-system:
  - The require graph is Season -> Trail -> ClientState, Fx, and Fx -> ClientState. Neither ClientState nor Fx requires Season or Trail, so there is no cycle. FairClient requires Trail (80) before Season (89) and inits it first (138, 165).
  - Every Trail caller uses the unchanged API (show, hide, target, reason, init): ActionBubble 442, GoalPicker 533-649, Hud 790, Satchel 147 and 616, SeasonPage 510. faceToward has one caller (Season:473).
  - Each Balance row has one reader: `Trail.FaceAsideDegrees` at Trail:406, and `Stall.OpenStuds` at ActionBubble:245.
  - "PrizeBanner" (Season:74) is the one string Season passes to beginMoment (384), endMoment (414) and faceToward (473).
  - WeighIn's moment is "WeighIn" (WeighIn:91, 676). These two are the place's only moments.
  - Notify:265-266 routes row 29 to Season.prizeTended.
- Conventions:
  - `--!strict` is line 1 of all four scripts.
  - No new magic number: the aside comes from Balance, and MIN_SEGMENT_STUDS and MIN_FLAT_LOOK are existing named constants.
  - The new functions have typed signatures and descriptive names.
  - StyLua 0 and Selene 0.
- Q1. The moment rule:
  - **No argument behaves as before.** `_moments` is `{ [string]: boolean }` and only ever holds `true` (ClientState 306, 447, 452). So with no argument the loop returns true on the first key, which is exactly `next(_moments) ~= nil`. The existing callers pass nothing and are unchanged: FairLife:292, ContestCard:788, CountrysideLife:789 and 875, FairEvents:116.
  - **Find seeds:** beginFace asks faceAllowed(nil) (252), and its turn carries moment nil into stepFace (276), so any moment, PrizeBanner included, refuses or stops it, as before. newFace with lead 0 gives turn = sign(off)*|off| = off behind the same >60° test, with landed = popDots. The press is unchanged; report 131 test 5 shows it in play.
  - **The Prize turn:**
    - faceGiant runs before queueBanner (484 vs 567), so the turn starts with no moment running, or with an earlier PrizeBanner; the banner's moment begins just after.
    - On every later frame faceAllowed("PrizeBanner") holds while the only moment is its own.
    - "WeighIn", or any CameraType other than Custom, stops the turn where it is, and it does not resume (b1-b3).
  - **The contest card is not a moment.** ContestCard never calls beginMoment and never writes the camera. It waits for the lock (545) and steps aside during moments (787-788), so a turn behind the card fights nothing.
  - **Render order:**
    - FairClient binds one step at RenderPriority.Camera + 1 (257), after the PlayerModule camera (Camera = 200).
    - Inside it Trail runs second (215), after Fx and before PatchView, ActionBubble, WeighIn and Podium.
    - So the camera module cannot overwrite a turn in the same frame, and the bubble places itself from the turned view.
    - On the next frame the Custom camera continues from the turned look; report 131's keys and wheel worked at once.
  - **WeighIn's ease-cam:** WeighIn writes the camera only while `_run` exists (onRender 791-826).
    - `_run` is set in the same synchronous call that begins "WeighIn" and sets Scriptable (beginFull 675, 676, 695).
    - done() clears it after restoreCamera sets Custom, and ends the moment in the same call (302-319).
    - So no frame has both a WeighIn write and a live Prize turn.
  - **Podium** has no camera code at all.
  - **PatchView's spawn view** (616-632) is the only other Custom-camera writer: once per spawn, at the player's own ArrivalPoint, within 3 s of CharacterAdded. It could meet a turn only if a respawn fell inside the 0.4 s after a tend notice, and then it would cost a partial yaw: cosmetic.
- Q2. newFace and the aside geometry (Trail 219-245, 398-413):
  - **Guards:**
    - A target at the focus (flat reach of 0.01 or less) returns false before any division.
    - A camera looking straight down (flat look of 0.01 or less) gives nil.
    - The asin argument is at least 0 and capped at 1.
  - **The law of sines is right.** In the camera-focus-giant triangle, the exterior angle at the focus is aside + asin(zoom*sin(aside)/reach). The code takes the smaller of the two bearings that put the giant 20° off. That lands the giant beside the avatar, not between the camera and the avatar, where #70's view hung it below the frame.
  - **My pure-math replay:** read-only, in Edit, on a mock camera, using the code's formulas and Sine InOut over 24 frames, across 16 cases.
    - Every uncapped turn ended with the giant exactly 20.0° (flat) off the camera's look:
      - the blind pose: off -161.6°, lead 45.8°, turn -115.8°;
      - 90° at r 30;
      - 120° at r 15, zoom 7.4: lead 29.4°, in line with b4's 29.7;
      - dead behind at r 20: turn -148.1°;
      - zoom 0.5: lead 20.7°;
      - zoom 30.6 at 75.6°: lead 50.4°;
      - 65° ahead: 33.9° to 20.0°;
      - a camera inside the giant: -180° to -20°.
    - Capped cases (reach under zoom*sin 20°) take lead 110° and end at the widest angle the geometry allows: -3.3° to -14.3° at r 3, zoom 12.5; -2.2° to -5.8° at r 10, zoom 100.
    - No turn in four cases: a target at the focus, a straight-down camera, 10° ahead, and 100° at zoom 100 (already within 6° of centre).
    - Every turn reduced the focus bearing on every frame, so it never turned away. The 3D zoom was kept to 3 decimals, and no NaN or inf appeared.
  - **The bounds hold.** The eased shares sum to exactly `turn`, so there is no overshoot. The turn stops at least 20° short of the bearing, and turns at most 160°. Report 131's 18.8°-19.2° on screen is the 20° flat angle seen through pitch and the giant's height.
- Q3. Season.prizeTended (480-569):
  - **Every row 29 turns.** faceGiant(body) runs first after body/top/foot (484) and is unconditional. The server sends row 29 only after an applied, committed tend (SeasonService 939-949).
  - **The target is the Body, else bed.soil, else no turn.** The Body comes from prizeBody (137-139: FindFirstChild through ClientState.find, never WaitForChild).
    - The server builds and parents the model in present -> renderPrize -> buildPrize (676) before notify (onTend 934 vs 942), so the Body is normally already there.
    - The Soil fallback is the same flat point: PumpkinLook.slotPivot pivots at the Soil's top centre (232-239), and faceToward uses only the flat bearing.
  - **No yield and no error path.** prizeBed is cached and does not yield, and neither does faceToward. Balance.Trail.FaceAsideDegrees exists in the Source (369). So the banner, sounds and FX after the turn always run.
  - **Rejoin:** no turn, because row 29 is sent only from onTend, never on join.
  - **Two quick tends cannot overlap** (see Memory and lifecycle). If they did, the second faceToward would replace or leave the first, both toward the same giant and ending at the same framing.
  - **A notice for a bed the player no longer sees:** the tend was reach-checked one round trip earlier.
    - If the player turned away, the notice turns them back; that is #70 itself.
    - If the patch changed in between, the model is gone (renderPrize 698-699), so the turn targets the new bed's soil or nothing: one 0.4 s yaw, cosmetic.
  - **Unchanged:** the banner, float, sounds and FX are as at 420b66a. The diff's only Season hunks are the header, the require, faceGiant and its call.
- Q4. Stale turns:
  - Trail.show for a new target (353) and Trail.hide (370) drop only turns with moment nil. Those are Find seeds turns, the only ones whose landed is popDots. So a pop never fires for a trail that changed.
  - A Prize turn survives show and hide by design (decision 4), and its landed is nil, so it fires nothing.
  - The same-target path (340-347) keeps a Find seeds turn, as at 420b66a, and its pop is for the same dots.
  - One pop can be lost: a Prize turn that replaces a Find seeds turn in the 0.4 s after a press. The bubble offers no Find seeds in mode Prize, so this is practically unreachable and cosmetic.
  - beginFace no longer clears `_face` when it is refused. The same rule then stops any leftover turn at the next stepFace, so nothing stale survives a moment.
  - onRender steps the turn before its target check (418-421), so a Prize turn runs even with no trail shown.
- Q5. Stall.OpenStuds 15:
  - **Studio geometry:**
    - Counter (-39, 2.5, 0), 14x3x2, rotY 90; CustomerMark (-35, 1.1, 0).
    - ShopPrompt: Max 15, LOS false, Custom, E.
    - SeedStall bounding box: x -45..-29, z ±9.
  - **The zone:** mode Stall needs two conditions (ActionBubble 242-249, 182-191). The character must be within 15 flat of the mark, and within 15 in 3D of the Counter's centre. At the standing root height (y 4.64), the 3D condition is 14.85 flat around (-39, 0).
  - **East edge:** the reach, at x -24.15. It is unchanged from 420b66a and sits at the green's flower border (x -24.5..-22.5).
  - **North and south ends:** OpenStuds, then the reach. The zone's extreme is (-37.6, ±14.78).
  - **Behind the stall:**
    - The edge is OpenStuds, out to x -50 at z 0. Just behind the back face (x -46), the zone reaches |z| 9.8, so the whole back of the stall is now in, on the walkable WestYard (x -62..-35, z -14..21).
    - The bubble and E agree there whenever the counter is on screen (scripter's (-48, 7)). At 1408c4c E worked there silently.
  - **The North Walk's centre line** (z -41.5) is 26.7 studs north of the extreme.
  - **The cart road** comes from the west and ends at its CartStop (-46, 15), 18.6 from the mark. No waypoint lies east of x -46.
  - The scripter's spot table matches these edges at every row.
  - **One new side effect:** a straight walk from the hub's spawn to the CartStop skirts the stall's south end. The stall bubble, with its UiTap, now shows along about 17 studs of that walk instead of about 10. This is harmless, because it is the stall and E or a tap there opens it.
  - **The first-visit auto-open** (Stall.openOnce, unchanged: TutorialStep 3, once a session) now fires at the zone's edge at the ends.
    - That is about 6-7 studs (0.4 s at WalkSpeed 16) before the CustomerMark trail's own end (ArriveStuds 8).
    - Acceptable: it fires at the stall's own end, where both blind players stopped and recognised the stall, for the step whose goal is the stall. The panel is client-only, buying stays server-validated, and report 131 shows it fires once a session.
    - Behind the stall it can now fire along the whole back side. As report 129 said of the old sliver, that is rare and harmless.
- Q6. The scripter's three LOW issues. I agree with all three, and none needs code in this round:
  - **#1 (dead ahead, the avatar hides the sprout): agree, LOW.**
    - Decision 29's test 2 asks for no turn there. The Trail's two approaches do turn, so blind play's route and the first planting are fixed.
    - What remains is head-on repeat tends while the giant is shorter than the avatar (until about Bronze). The banner, the float above the top and the sounds still mark those tends.
    - A sideways nudge on every head-on tend would add camera motion to the most repeated action and reverse test 2. That is a design call for the Game Master, not a defect.
  - **#2 (E reaches the stall only while the counter is on screen): agree, LOW, pre-existing.**
    - All 97 prompts in the place are Custom with LOS false: 6 TendPrompt and 30 each of Action, Water and Boost at reach 12, plus the ShopPrompt at 15. So the engine's on-screen rule has applied to every bubble mode since Drop 1, slots and the Prize bed included.
    - The bubble's own button still works.
    - If it is ever fixed, make it one rule in ActionBubble for every prompt-backed mode, not a stall-only condition; otherwise the stall would behave unlike the slots and the bed.
    - It also corrects my report 129, Q1: "bubble with E doing nothing: never" held only for the engine's distance rule.
  - **#3 (the "Tended today" bubble covers the giant's upper right after an extra tend): agree, LOW.**
    - It is the slot bubbles' existing placement rule, now visible because the giant is on screen.
    - Banners hide it, since the bubble is off while busy.
    - Any placement change belongs to the experience-designer.
- The scripter's decisions 1-6 are accepted:
  - **1, the 20° aside:** the math holds (Q2), and the avatar evidence supports it.
  - **2, measuring from the focus:** this is what makes #70's own case turn (52.7° from the camera, hanging below the frame). Two consequences are harmless because every turn goes toward the giant:
    - a giant already on screen whose focus bearing is over 60° gets a short turn to 20° (23.5° to 19.2° at zoom 30.6);
    - at max zoom (128) a capped turn can yaw up to 70° for a few degrees on screen.
  - **3 to 6 are accepted:** the moment rule (3), trail changes leaving the Prize turn alone (4), every PrizeTended turning to the Body or else the Soil (5), and OpenStuds 15 (6).
- Not confirmed:
  1. **Touch, gamepad and Follow mode:** a touch camera drag, the gamepad right stick and Follow camera mode (UserChoice allows it) during and just after a turn cannot be driven through the MCP.
     - The turn never binds input or changes CameraType, and Follow's auto-rotate pulls only while the character moves. The exposure is the same as the Find seeds turn's.
     - Fresh eyes on a phone shows it.
  2. **#2's on-screen rule** is report 131's measurement (PromptShown/PromptHidden); a static read cannot see the engine.
  3. **What a newcomer sees:** fresh eyes frames 10 (the stall) and 18 (the planting banner), per decision 29.
  4. **Doc:** decision 29 does not yet name `Trail.FaceAsideDegrees` (scripter decision 1, accepted in the commit message). The next decision should record it, next to test 2's "no turn".
  5. **AgentHelpers:** ServerStorage.AgentHelpers (2 modules) is still installed. Remove it before the preflight; staging with it would be HIGH.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
