=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5.2 R-A, a focused re-review of the fix round after drills 265 (lit lens). Live is v867 (Drop 5.1).
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/267-luau-reviewer-drop52-sit-steer.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md section 4.2 and D43, as the GM amended them under 265: the walk lets the seat go when the heading is more than 60 degrees off the aim. The prompt had no literal "Architecture:" or "Task:" line. I took both from its Cycle, Context and Judge lines and from 266's header, and I guessed nothing else.
Task: re-review report 266's fix to B1's walk (five PropLife hunks, plus Balance.Prop.SitKeepDot) and answer the GM's six questions.
Scope: FOCUSED — 1 script read in full (PropLife, 763 lines). 1 script read as its complete diff plus lines 1165-1237, down to its last line (Balance). 15 integration points checked (listed under Cross-system). Out of scope:
- the 69 unchanged scripts, whose djb2 sum proves them equal to mirror 8f66904;
- FairPlay.controls(), routed to R-B's W3;
- touch (262 #6), which still cannot be drilled.
Completeness: every in-scope script read to its last line; counts matched.
- PropLife: all 763 lines from disk, and lines 329-548 again in Studio. Disk equals Studio: 29,808 B, djb2 1690774339, 764 split lines, last line `return PropLife`.
- Balance: diff -u against 8f66904 shows one hunk of +5 lines. I read lines 1165-1237 in Studio. Disk equals Studio: 61,827 B, djb2 1554202622, 1,237 split lines, last line `return deepFreeze(Balance)`.
- Both base files equal mirror 8f66904: 29,125 / 2940414349 and 61,475 / 3935371881.
- Studio has 71 scripts with djb2 sum 155135877243. I read that at the start and again at 20:06 UTC, so nothing changed during the review.
- The GM committed these exact bytes as 697da1e while I worked.
Play session: none. get_studio_state read Edit (Edit DataModel only) at the start and at the end. I started no session. No Dev* attribute anywhere, no DevPlayLock, no AgentHelpers.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Received as "clean". 266's scratch mirror-gate ran on 8f66904 with the two final files swapped in. It found 0 in all six gates, and schema v4 is unchanged. There is nothing to judge.
- I also linted both final files with the game's configs: StyLua 2.5.2 --check is clean, and Selene 0.29.0 (roblox std) found 0.
- The diff holds no remote, handler, DataStore call, product id, asset id or schema change, so nothing should trip the GM's real run.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: The rule keeps a heading toward the aim, not toward the seat. Near the seat the two differ, and four comments plus Balance's row say "seat"
Location: StarterPlayer.StarterPlayerScripts.Client.PropLife:94, 343, 470-471, 488 and ReplicatedStorage.Shared.Config.Balance:1218   (mirror: StarterPlayer/StarterPlayerScripts/Client/PropLife.luau and ReplicatedStorage/Shared/Config/Balance.luau, once mirrored)
Expected: the comments describe the rule the code applies.
Actual:
- headsOff compares the heading with the way to the aim. The aim is the seat's front, 1.25 studs past the host's face.
- Far from the seat, "toward the seat" and "toward the aim" agree. Near the seat they part. A key held straight at the seat can turn more than 60 degrees off the aim before the root enters the aim's 1-stud circle, and the seat is let go.
- The code does exactly what the GM ruled. But Balance:1218 says "a heading toward the seat keeps the walk", and PropLife:94, 343 and 488 say "seat" where the code means the aim. 266's result line ("W held toward the seat keeps the walk, which goes on and seats") holds only when the key comes up early or the approach is nearly head-on. 266's W drill came straight from behind PicnicNorth/SitSpot1, released at +0.785, which is one of those cases.
Impact: a player who keeps a key held at the seat may lose it in the last few studs. They then press Sit again, and from within SitHopFromStuds that seats them at once.
- How I measured: a 2D model of stepWalk, run in Edit (read-only) over all 21 SitSpots. Each press is at 9 studs; the player then holds a key at the mark, from 72 directions (every 5 degrees), at 16 studs/s and 60 fps. A host whose top stands 2.6 studs or more over the ground blocks the player; a lower host is stepped over.
- Hub picnics (CanCollide-false host; SitSpot1's aim is 4.95 studs out): let go from 58-66 of 72 directions, 0.1-5.5 studs from the mark.
- Field and Kite benches: let go from 54-58 directions, within 3.1 studs.
- Stack02 and Stack03: 28 directions. Stack01 and the Mill Pond benches: 8. In most other directions the player stalls against the host and is hopped on.
- Blankets: 0, because their aim is the mark.
- Holding the key all the way ends standing under any rule: the seated rule stands the player up after SitGraceSeconds while a key is held. So the only player affected is one who holds the key until close and then lets go.
- This stays inside the design envelope. 260 4.2 (line 228) and D43.3 let go on any move at all; the GM's ruling only added the keep within 60 degrees of the aim.
- I also modeled the alternative: let go only when the heading is off the aim AND off the mark. It removes the stacks' let-go. But it turns 224 of 8,163 sideways or backward presses during a walk with no input into stall hops at the stacks and the Mill Pond benches; the installed rule hops 0 of them. That is D43.3's territory. It also barely changes the benches and picnics, because the player walks over the seat and is let go past it.
- So keep the code and fix the words.
Fix: luau-scripter — apply the four PropLife comment hunks with W3's next PropLife touch (A1), and the Balance hunk inside W2's Balance chunk. They change comments only: no behaviour change and no re-drill.
Current code (PropLife hunk 1, line 94):
```lua
	steered: boolean?, -- the player steered toward the seat on the walk's last frame (report 266)
```
Replacement code (PropLife hunk 1, paste as-is):
```lua
	steered: boolean?, -- the walk's last frame had a heading within 60 degrees of the aim (266)
```
Current code (PropLife hunk 2, line 343):
```lua
-- the angle alone, so a stick pushed part way toward the seat keeps it). No heading, or no way
```
Replacement code (PropLife hunk 2, paste as-is):
```lua
-- the angle alone, so a stick pushed part way toward the aim keeps it). No heading, or no way
```
Current code (PropLife hunk 3, lines 470-471):
```lua
--   toward it does not. A move ends the humanoid's MoveTo, so once that heading stops the walk is
--   asked for again.
```
Replacement code (PropLife hunk 3, paste as-is):
```lua
--   toward it does not. The aim is the seat's front, not the seat: a key held at the seat itself
--   can turn more than 60 degrees off the aim in the walk's last studs, and that lets the seat go
--   (review 267). A move ends the humanoid's MoveTo, so once a kept heading stops the walk is
--   asked for again.
```
Current code (PropLife hunk 4, line 488):
```lua
		humanoid:MoveTo(seat.aim) -- the heading toward the seat stopped: the walk goes on
```
Replacement code (PropLife hunk 4, paste as-is):
```lua
		humanoid:MoveTo(seat.aim) -- the kept heading stopped: the walk to the aim goes on
```
Current code (Balance hunk, line 1218):
```lua
		-- rule); a heading toward the seat keeps the walk
```
Replacement code (Balance hunk, paste as-is):
```lua
		-- rule); a heading toward the aim (the seat's front) keeps the walk, so a key held at the
		-- seat itself can let the seat go in the walk's last studs (review 267)
```
Each find string, with its newline, occurs exactly once. Predicted results:
- PropLife, applied to today's bytes (29,808 / 1690774339): 29,998 B, djb2 2383246890, 766 split lines.
- Balance, applied to today's bytes (61,827 / 1554202622): 61,942 B, djb2 4243123108, 1,238 split lines.
- Balance with 264 #1's two hunks in the same W2 chunk: 61,825 B, djb2 4115222220. Adding R-B's release write: 61,824 B, djb2 1668130401.
- StyLua and Selene are clean on every result, and every new line fits in 100 columns.

#2 [LOW]: ActionBubble's tapped-slot rule dots the raw MoveDirection, so a part push straight at the slot can end the tap-walk (266 #1)
Location: StarterPlayer.StarterPlayerScripts.Client.ActionBubble:423-428   (mirror: StarterPlayer/StarterPlayerScripts/Client/ActionBubble.luau:423)
Expected: a tap-walk ends only when the avatar heads more than 60 degrees off the slot, as its own comment at line 218 says.
Actual: `moving:Dot(toward.Unit) < WALK_KEEP_DOT` compares |MoveDirection| x cos(angle) with 0.5. The Input-Action module passes the stick's analog vector to Player:Move (ControlModule/init.lua 699). A part push can therefore give a MoveDirection shorter than 1, though nobody has measured one here. Under half a push straight at the slot would then read below 0.5.
Impact:
- A gamepad or touch-stick player who nudges toward a tapped slot loses its focus early. The slot still focuses once in range (12 studs).
- Keys read 1.00 (266), so keyboard play is unaffected.
- PropLife's new rule compares angles only, so it does not share this.
Fix: luau-scripter (a later wave that touches ActionBubble) — replace the block below. It flattens `moving` the way `toward` already is, and compares by angle alone.
Current code:
```lua
		local moving = humanoid.MoveDirection
		if
			moving.Magnitude > 0
			and toward.Magnitude > 0
			and moving:Dot(toward.Unit) < WALK_KEEP_DOT
		then
```
Replacement code (paste as-is):
```lua
		local moving = humanoid.MoveDirection * Vector3.new(1, 0, 1)
		if
			moving.Magnitude > 0
			and toward.Magnitude > 0
			and moving:Dot(toward) < WALK_KEEP_DOT * moving.Magnitude * toward.Magnitude
		then
```
- The find string occurs once.
- Applied to today's ActionBubble (70,459 B, djb2 2895731347, equal to 8f66904 and to Studio), it gives 70,515 B, djb2 2742599509, 1,772 split lines. StyLua and Selene are clean.
- Proving it needs gamepad input, which the MCP does not offer, so the proof belongs to the later wave.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385. No purchase code was touched. The only purchase-finished connection is the server's PromptGamePassPurchaseFinished (MonetizationService:386).
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385 (script_grep found one assignment).
- PolicyService: not applicable. There are no paid random items and no paid trading, and this change adds none.
- Free text between players: none. An Edit scan of every descendant found 0 TextBoxes, and PropLife adds no GUI.
- Client-supplied amount/reward/position/outcome: none.
  - PropLife fires nothing: the final file has no FireServer, InvokeServer, OnServerEvent or DataStore call.
  - Studio still holds 15 RemoteEvents and 0 RemoteFunctions.
  - The walk moves only the local character.

VERIFIED CORRECT:
- Q1, the heading rule:
  - Angle only. `heading.X*toward.X + heading.Z*toward.Z < SitKeepDot * |heading| * |toward|` (both flattened) scales with both lengths, so only the angle counts. A part push toward the aim counts the same as a full one, and exactly 60 degrees keeps the walk.
  - No NaN. There is no division and no .Unit. A zero heading or a zero distance returns false. A NaN heading (not expected) makes `headingLength > 0` false, so the walk is kept: the rule fails toward keeping, never toward a grab.
  - Both layouts. I read the install's sources (version-7aaa6838d36c4448):
    - Classic: ControlModule.lua binds at RenderPriority.Input (123), calls Player:Move (508) and writes Jump (512). Its click-to-move steers by NextActionMoveDirection (ClickToMoveController.lua 461-465).
    - Input-Action: ControlModule/init.lua calls Player:Move every update (699-730). Its click-to-move writes playerData.moveVector (ClickToMoveController.lua 1080-1085).
    - The server-authority and PCS relays end in humanoid:Move (InputReplication.lua 135 and 264).
    - Neither tree calls Humanoid:MoveTo or writes WalkToPoint (grep). So MoveDirection carries every player input under both layouts, before FairClient's Camera+1 step.
    - The Edit DataModel has no PlayerModule in StarterPlayer or StarterPlayerScripts. The engine inserts it at run time, so live clients get whichever layout the engine ships, and the rule works under either.
  - Can an unsteered walk trip it? No.
    - With no input MoveDirection is 0. 265 and 266 measured 0.00 on every MoveTo frame, so headsOff is false.
    - The only other Humanoid:Move in the place is FairPlay:1659, `Move(Vector3.zero)` at a round's start, which is zero. ClientState:497 only reads MoveDirection.
    - If an engine ever filled MoveDirection during a MoveTo, it would point at WalkToPoint. The same condition requires WalkToPoint to be the aim, so the cosine is 1 and the walk is kept.
    - A walk with no input now takes 265's drilled path exactly. moveInput() read false in this build, headsOff(zero) is false, and seat.steered stays nil, so there is no re-issue.
- Q2, the re-issued MoveTo (stepWalk 486-490):
  - It cannot fight the player.
    - It fires on the first frame with no heading after a kept heading (seat.steered true, MoveDirection 0): once per release, never every frame.
    - The next frame with a key ends it again. A nonzero Move ends a MoveTo: ActionBubble:421 relies on the same fact, and 266's D43.3 trace shows it in this build (the root never went back toward the aim after A came up).
  - It cannot leave a walk running after the seat is let go. Every exit is covered:
    - A heading more than 60 degrees off comes with the player's own Move, which already ended the MoveTo.
    - Another script's MoveTo changes WalkToPoint, and that script's walk is meant to run (Season:304, ActionBubble:1049).
    - A jump, the 4-second timeout, the fair closing, a respawn or a death all go through standUp. For the same living humanoid, standUp stops the walk with MoveTo(root.Position).
    - The re-issue runs after every let-go and stand-up check in its frame. An arrival in the same frame overrides it with startHop's MoveTo(root.Position).
  - It re-grabs nobody, and it is the right call.
    - It runs only while the seat is still held: the player pressed Sit and has not turned away, jumped or run out the 4 seconds.
    - Releasing a key that pointed at the aim returns the player to the walk they asked for with E. Without the re-issue, a toward-steer released beyond SitHopFromStuds would leave the player standing still with the seat held until SitWalkSeconds. No bubble offer would show in that time, because offer() returns nil while _seat is set.
    - A player who wants to stop has three exits: turn more than 60 degrees away (free that frame), jump (the walk stops where it is), or wait at most 4 seconds from the press.
    - A click-to-move click toward the aim counts like W: when the pather arrives, the walk resumes. That is the same call.
  - Where "toward the seat" stops meaning "toward the aim" near the seat, see #1.
- Q3, controls() retired:
  - controls(), moveInput() and _controls are gone. script_grep finds no moveInput anywhere, and GetControls only at FairPlay:559 (routed to R-B's W3).
  - Nothing else in PropLife needed them: the seated stand-up (540) and the ride (648) already read MoveDirection.
  - Players is still used (seatAim 398), and Players.LocalPlayer no longer appears. Selene is clean.
- Q4, the undo order and the chunks:
  - I replayed all four transforms offline from the chunk files:
    - w1d-steer-apply's five hunks on 8f66904's PropLife give 29,808 / 1690774339.
    - w1d-steer-balance-apply on 8f66904's Balance gives 61,827 / 1554202622.
    - w1d-steer-undo gives back 29,125 / 2940414349 and 61,475 / 3935371881.
    - Every find string occurs once.
  - Refusals enforce the order, so the only order that runs is w1d, then w1c, then w1a:
    - w1d-steer-apply refuses unless Balance's Source has SitKeepDot and five other rows.
    - The w1d undo restores PropLife first. It refuses if the restored PropLife still mentions SitKeepDot, and only then removes the row. If the Balance write fails, it puts the row back while PropLife is at W1c, which does not read it.
    - w1c-sit-undo asserts PropLife at 29,125 / 2940414349 (so it refuses at W1d) and that Balance still has SitReachStuds.
    - w1a-switch-undo asserts Balance at 61,475 / 3935371881 (so it refuses at W1d) and refuses while any script still reads one of W1a's names.
  - Every chunk asserts all of this before it writes:
    - the place (GameId and PlaceId, so it cannot touch HOLD FAST);
    - Edit mode and not running;
    - no DevPlayLock;
    - the scripts closed in the editor;
    - the base, by bytes and djb2;
    - each hunk's context exactly once (plain find);
    - the result equal to its prediction.
    Each write is read back, with a rollback on failure. ALREADY makes a re-run harmless, and no chunk yields.
  - One note, not an issue: the undo checks only PropLife for a SitKeepDot reader, which today is the only one. A later wave that adds another reader without touching Balance must be undone first (last in, first out). Balance's byte check already forces that order for every Balance edit, W2's included: W2's undo must give back exactly 61,827 / 1554202622 before w1d's undo can run.
  - 266's downstream numbers are right; I re-derived them:
    - W2 alone: 61,710 / 1597703206.
    - The release write alone: 61,826 / 3845902547.
    - Both: 61,709 / 2150626779.
- Q5, the hop, the pin, the stand-up, the ride, Pat and Splash: nothing broke.
  - Outside the five hunks every byte of PropLife equals 8f66904; diff -u shows exactly five hunks. That covers sit(), seatAim, startHop, the hop and the pin in stepSeat, standUp, letGo, the ride (rideOff, endRide, startRide, stepRide), use (Pat and Splash), tipHats, onRender, onSecond and init.
  - seat.steered is written and read only in stepWalk. Each press builds a new Seat, where it starts nil, and the phase never returns to Walk.
  - The re-issue runs only in the Walk phase, and startHop ends it.
  - The hop, the pin and the ride still set the root's CFrame each frame.
  - A ride cannot start during a walk, because offer() returns nil while _seat is set.
  - The drills 266 did not re-run (the other D43.1 seat kinds, D43.2, D43.5-.7 and D45) all take the unchanged path.
- Q6, 266 #1: real for analog input, LOW, for a later wave that touches ActionBubble (issue #2).
- Security:
  - The change is client presentation only.
  - No handler was added or changed, no loadstring, no permission flag.
  - Balance gains one number, read only by PropLife (script_grep: PropLife 50, 342 and 350; Balance 1217 and 1219).
- Data: no DataStore call and no profile or attribute write. SCHEMA_VERSION is still 4.
- Memory and lifecycle:
  - The change drops one cached module reference (_controls) and adds one boolean field to the per-press Seat, which letGo drops along with the seat.
  - No connection, task, tween or yield is added.
  - A walk frame now costs two flat() calls and some arithmetic. That is cheaper than before: in this build the old lookup never cached, so every frame paid a pcall closure and two FindFirstChild calls.
  - There is at most one MoveTo per key release.
- Cross-system (15 points):
  - ActionBubble 420-431 (the tapped-slot rule) and 1049 (the slot's MoveTo, which lets the seat go).
  - Season:304 (walkWithin, which lets the seat go).
  - FairPlay:559 (GetControls, routed) and 1659 (Move(Vector3.zero)).
  - ClientState:497 (reads MoveDirection only).
  - Classic ControlModule and ClickToMoveController; Input-Action ControlModule and ClickToMoveController; InputReplication.
  - w1c-sit-undo and w1a-switch-undo.
  - The 21 SitSpots' aims, computed in Edit: the blankets aim at the mark; elsewhere the aim stands 2.25-4.95 studs from the mark.
  - SitKeepDot's readers.
  - 266's downstream Balance numbers.
  - Contract note for the GM: 260 section 4.2 (line 228) and D43.3 still say that any move input cancels the walk. Your 265 ruling narrows that to more than 60 degrees off the aim. Record the amendment so R-B's drills test the rule as ruled.
- Conventions:
  - --!strict is line 1 of both scripts, and the threshold is a Balance row (Prop.SitKeepDot).
  - No wait, spawn, delay or Instance.new was added.
  - StyLua --check and Selene are clean on both files (I ran them).
  - New lines fit in 100 columns. The only wider lines (2, 329 and 550) are older comments.
- Not confirmed (each item names the step that would confirm it):
  - The classic layout in play. My finding rests on the sources above and on engine behaviour that does not depend on the layout (266 Notes).
  - Touch (262 #6). The touch stick and tap-to-move reach MoveDirection the way keys do, but the MCP cannot drill touch.
  - A gamepad stick pushed part way toward the aim keeps the walk, since the rule compares angles only. The MCP has no gamepad input.
  - #1 in play. Hold W from 45 degrees front-right of Green_Picnic_North.SitSpot2, starting 9 studs away, until the picnic: SitPhase should read "" before the root reaches the aim. At Stack02 from 45 degrees, the let-go should come 2.3-3.9 studs from the mark. These figures come from a model (stepping over and blocking are its assumptions), not from play.
  - A toward-steer released far from the seat (266 Notes), and a stick hovering at its deadzone, which would re-issue the walk on each zero frame.
  - Engine behaviour, measured in this build only:
    - MoveDirection is 0 during a MoveTo. If that changed, the walk would still be kept, because the heading would point at the aim.
    - A Move leaves WalkToPoint at the goal. If that changed, any steer would let the seat go (the player is free).
    - A nonzero Move ends the MoveTo. If that changed, a walk that was let go would resume to the aim after the key came up, with no seat taken.

WAITING ON AIDEN:
- None (R-A's live_publish ask from report 260 stands as recorded)

FIX ORDER: n/a. Both issues are LOW. #1 rides W3's next PropLife touch (A1) and W2's Balance chunk, where its Balance hunk sits beside 264 #1's two (combined prediction above). #2 rides a later wave that touches ActionBubble.

VERDICT: PASS

GAME MASTER (2026-10-26): PASS accepted.
- The amendment is recorded (GM decision 95): B1's walk lets the seat go on a heading more than 60 degrees off the aim. It is no longer "any move input" (260 section 4.2, line 228, and D43.3). R-B's drills test the rule as ruled.
- #1's comment hunks ride W2's Balance chunk and W3's PropLife touch (A1). #2 rides a later ActionBubble wave.
- The mirror after this review: PropLife 29,808 / 1690774339 and Balance 61,827 / 1554202622; mirror-gate 0 findings.
