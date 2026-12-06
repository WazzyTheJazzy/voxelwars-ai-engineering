=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, Minecraft bow
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place name and placeId not given; no Studio call made)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-bow.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md (line 6 is the Polish-off rule)
Task: hard review of the Minecraft bow rebuild on the Polish path, against base 7840285, uncommitted tree, mirror stamped 2026-11-04T20:58:24Z
Scope: MEDIUM — the 4 new scripts (920 lines), CombatService and Interact read in full, diffs of the other 13 changed game scripts, 9 integration points checked (AnimationCues, Action listeners, Commands.Tick, Murder Mystery mode and brain, InventoryService, ViewModel's clone, StanceService, the engine's TransparencyController, the Studio gates); out of scope: combat numbers and the scripter's listed choices (Aiden's), TrainingHarness and TrainingProbe line by line (test code: I read their live gating and the server-driven draws only)
Completeness: every script above read to its last line. Partial by intent: Modes/MurderMystery lines 160-399, Brains/MurderMystery lines 90-169.
Play session: none started, no Studio call, no code ran. Everything below is from reading the mirror, plus stills 01-07 (08-bot-draw not viewed). No game file changed; I wrote this report and one crop sheet in my scratchpad.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit reported handlers:0 (buglist #21), so it saw none of the handlers on this path. Combat_BowDraw, Combat_Shoot and Move_Stance are audited by hand under VERIFIED CORRECT.

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 1, LOW 2)

#1 [HIGH]: A quick second press at real ping strands a draw on the server
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Interact:258-261   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau:258)
Expected: no press leaves WalkSpeed at 20%, BowDrawing set, or a bow that can never draw again.
Actual: a second press can take the first press's stale yes as its own, lose it, and end without telling the server. Its own request then lands and starts a draw nobody on the client is holding. Traced by hand, not run. Round trip .2 s:

  t     client                                              server
  0     press: draw 1, sends true (A)
  .05   button up, unconfirmed: cancels, sends false (B)
  .10                                                       A: draw starts, attribute true
  .12   press 2: attribute still nil, draw 2, sends true (C)
  .15                                                       B: draw ends, attribute nil
  .20   attribute true (from A): draw 2 takes it as its yes
  .22                                                       C: .12 s after A, the limiter passes, draw starts, attribute true
  .25   attribute nil (from B): endDraw(false), nothing sent
  .32   attribute true (from C): the client has no draw, and stepDraw has no branch for that

Condition: a press and let-go inside one round trip, then a second press inside the same round trip and at least .1 s after the first, which is ordinary double-click speed at around 100 ms ping or more. It assumes the two attribute changes replicate separately, which a normal click's should.
Impact: the player walks at 20%, shows a drawn bow to everyone, cannot sprint, and every press does nothing, because the start branch needs `not onServer` and no false is ever sent. Only switching item or dying ends it. In Murder Mystery that is usually death, and players coming from the click bow will double-click. C87 could not see it: at Studio's .04 s the second request has to land .1 s after the first to pass the limiter, and by then the stale yes has come and gone.
Fix: luau-scripter — tell the server here too. Every way the client's draw ends then sends something that ends the server's (false, or the shot), after every true of that draw, so none is left in flight. With the fix: false goes at .25, the server ends C's draw at .35, the attribute clears at .45, and the next press draws. The cost is one harmless false when the server ended a draw itself. `tell` is then true at every call and can go. I first drafted a branch that lets go of any draw the client isn't holding, and dropped it: it would cancel the harness's server-driven draws (TrainingHarness:937, 3428, 3776). This fix only fires when the client had a draw.
A check, if the tool can set it: a C87 row with NetworkSettings.IncomingReplicationLag raised to about .1 (not tried), press, up, press, then the attribute must be nil and a new press must draw. I don't know that setting works in this harness.
Current code:
```lua
		elseif current.ConfirmedAt then
			if not onServer then
				endDraw(false)
			end
```
Replacement code (complete block, paste as-is):
```lua
		elseif current.ConfirmedAt then
			if not onServer then
				-- The server has no draw now, but a request of ours may still be on its way: a quick second press can be
				-- confirmed by the first press's stale yes. Tell it, or that request starts a draw nobody here is holding.
				endDraw(true)
			end
```

#2 [MEDIUM]: Losing window focus mid-hold can leave the draw on, and the next click shoots
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Interact:540-557   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau:540)
Expected: letting go ends the draw.
Actual: nothing handles focus loss. If the mouse-up is never seen (the scripter's report lists this as unproven), the draw stays on at 20% speed, and the click that brings the player back fires a shot on its mouse-up, wherever the view happens to point.
Impact: a slow character while tabbed out, then a shot nobody meant. In Murder Mystery that shot can kill an innocent, and the shooter with them.
Not confirmed: I don't know whether the engine delivers InputEnded on focus loss. If it always does, this block is simply never reached with a draw on. To confirm: hold, alt-tab, let go in the other window, come back, and read Interact.DebugDraw().
Fix: luau-scripter — cancel on focus loss. It does nothing without a draw, so the Polish-off path and a held mine are untouched.
Current code (the end of the InputEnded connection, for placement):
```lua
				if type(key) == "string" then
					placeBlock(key)
				end
			end
		end)
```
Replacement code (complete block, paste as-is):
```lua
				if type(key) == "string" then
					placeBlock(key)
				end
			end
		end)
		-- A button let go in another window may never come back as InputEnded. Cancel, or the next click shoots.
		UserInputService.WindowFocusReleased:Connect(function()
			if draw then
				lmbDown = false
				endDraw(true)
			end
		end)
```

#3 [LOW]: The player's own string and arrow may show for one frame in first person
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.BowRig:73-84 and 150-155   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/BowRig.luau:73)
Expected: nothing of the third-person bow shows in first person.
Actual: the engine hides new parts under the character on its next camera update, and these parts are made in RenderStepped. If that update has already run this frame, they are drawn once at LocalTransparencyModifier 0. I have not confirmed the frame order, and this is not the red cross (see below).
Fix: luau-scripter — start each part at the stave's value. The first-person bow's stave has 0, and the engine takes over from there.
Current code:
```lua
	setFlags(part)
	part.Parent = stave
	return part
```
```lua
			setFlags(made)
			made.Parent = set.Stave
```
Replacement code (complete blocks, paste as-is):
```lua
	setFlags(part)
	part.LocalTransparencyModifier = stave.LocalTransparencyModifier
	part.Parent = stave
	return part
```
```lua
			setFlags(made)
			made.LocalTransparencyModifier = set.Stave.LocalTransparencyModifier
			made.Parent = set.Stave
```

#4 [LOW]: BowFlight loads with Polish off
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Interact:32 and game.ServerScriptService.Server.Bots.Commands:14   (mirror: same paths)
Expected: contract line 6, "no new module loads".
Actual: both require it unconditionally. It is numbers and pure functions, so behaviour does not change. This is the contract's letter, not a bug.
Fix: luau-scripter — delete those two lines, and add this after `local BOW_PATH = Theme.Polish.Enabled` in each file (Interact:46, Commands:37). Both uses are reached only on the bow path (Interact:313, Commands:68-69).
Current code:
```lua
local BowFlight = require(Shared:WaitForChild("BowFlight"))
```
Replacement code:
```lua
local BowFlight: any = if BOW_PATH then require(Shared:WaitForChild("BowFlight")) else nil
```

KID SAFETY:
- Paid grants: not touched. ProcessReceipt is assigned only in ServerScriptService.Server.Services.ReceiptService; PurchaseFinished appears only in PassService and ReceiptService, both on the server. No client file has it.
- ProcessReceipt count: 1, in ReceiptService.
- PolicyService: not applicable to this change. The bow is not paid and not random.
- Free text between players: none. The search found no TextBox created in game scripts, and this change adds none.
- Client-supplied amount/reward/position/outcome: none. Combat_BowDraw takes a boolean, Combat_Shoot a direction of which only the unit is used, Move_Stance a stance name. Origin, power, hit and damage are the server's.

VERIFIED CORRECT:
- Security, Combat_BowDraw (CombatService:404-412, BowService:88-128): boolean check; limiter on true; then match Playing, alive, Kind Gun selected, cooldown less slack, character and humanoid. false only ends a draw that exists. Sends no number.
- Security, Combat_Shoot (CombatService:384-392, 253-266, BowService:191-218): limiter, Vector3 check, length not NaN, not infinite, at least .5, else the draw is ended and nothing flies. Release ends the draw first, so one draw is one arrow at most. Same match still Playing, alive, same item, held at least MinDrawSeconds on the server's clock, same character, a head. Origin is the server's head. With BOW_PATH on, the old hitscan is unreachable.
- Security, sooner, harder, more often: power comes only from the server's clock. The shortest possible gap between shots is Cooldown - .1 slack + .15 minimum draw, so 3.05 s against the 3 s cooldown: no gain. Draw toggling is bounded by the limited true, at 10 starts a second at most.
- Security, hurting the wrong person: there is no hit from the client. A hit needs the server's ray, a living participant in this match who isn't the shooter, and then OnShot or canDamage (`land`, unchanged in logic and order from the old code). Bots and players use one path. `_Break`, `_OldClickPath` and `_KeepFov` are gated to Studio and none is reachable from a remote.
- Security, Move_Stance (StanceService:134-146): limiter, string, ACCEPTED, state, health, and Sprint refused while drawing. SetDrawing is server only.
- The exception that only true is limited: I agree. A false with no draw is one table lookup, writes are bounded by the limited true, and a false the limiter ate really would strand a draw. A limited Combat_Shoot can only leave a draw on for a client firing shots under .1 s apart, and that hurts only that client.
- Polish off, every changed line read: BOW_PATH false means no limiter on Combat_Shoot, bowService nil, the old hitscan and the old click (Interact:482-491), no draw step, holdsBow false, endDraw and releaseDraw no-ops. InventoryService keeps Item_<Id> and the same pivot. Net makes no new remotes. BowService, BowRig, ArrowFlight and ViewModel are not required, TrainingProbe needs IS_STUDIO. CueResults.Shoot and Bow_Release_New.Next change only under Polish. The removed config rows (BowHoldsDrawn, BowReleaseSeconds) have no reader left. Issue #4 is the one letter-of-the-contract slip.
- Stuck states: WalkSpeed, BowDrawing and the server's draw all end together in endDraw, called by false, Release, the Heartbeat sweep (left, not Playing, dead, item changed, new character, no humanoid, bot past 5 s) and OnRemoving. A new character gets new stance state. FOV: stepFov only runs with a view, and hide() restores it on every path out of the view (death, cutscene, zoom, leaving, new character). Nothing assigns workspace.CurrentCamera, and the chest cutscene that also saves FOV refuses to start in a match (ChestCutscene:1217). Client: unconfirmed draws resend at 4 a second while held and stop on any end. Client Stance drops `sprinting` on the attribute and sendLatest then asks for Walk, so nothing sticks. Issue #1 is the one stuck state I found.
- Murder Mystery: a delayed arrow gets past stepArrow's check only with the match Playing, the victim alive and in the match, and the shooter alive and in the match, so OnShot's assumptions hold as they did for the hitscan. Shooter dead or gone mid-flight: "noshooter", no Land, no credit, no kill. Roles are written only in Mode.Setup, so they can't change mid-flight. Bow changing hands: it can only leave a hand at death or leaving, the old holder's arrow is then "noshooter", and the sweep or OnRemoving ends the draw. Match end: the arrow ends on the next Heartbeat, and clients are cleared by Combat_ArrowsClear and the Mode change. A throw in OnShot stays on its own thread.
- Bots: `done` at release breaks nothing live. Outside the harnesses CommandStatus is only written, never read, and no live code issues a Shoot command. The Murder Mystery brain ignores BowTick's result, ends the draw when the target goes, and BotHoldMaxSeconds backs that up. A bot's "cooldown" retries as before. No slowdown for bots, since they have no stance state.
- Leaks: `draws` is cleared by every end above; `arrows` end by life, void, match state or a hit, and each holds its shooter 8 s at most; lastShot is cleared at CombatService:421. Client: `rigs` pruned by IsDescendantOf; strings and arrows die with their stave; flights go by 9 s at most; stuck arrows at most 16, for 10 s; all cleared on match end and Mode change. Connections are made once, behind Init guards. A held item's rig parts are CanQuery false, so no aim or camera ray sees them.
- Cross-system: the five remote names and payloads match on both sides. The BowHeld, BowDraw and IsDrawing callers all exist. Limiter gaps exist for Combat_BowDraw and Combat_Shoot. AnimationCues only cues "release".
- The red cross: I don't agree with the suspected cause. I read the cross as an earlier arrow stuck in the wall, seen end-on from the spot that shot it, which would make it not a bug. Unproven, like yours. I mean the small plus under the crosshair; the big red block low on the right is the first-person bow's own fletching.
  1. Size. The plus is 18 px wide in still 03 and 21 in 04. At 59.5 degrees a pixel is about .0013 of the distance, so a stuck arrow's .42 stud cross (3 of 16 voxels, ArrowWorldScale .7) at 21 px is about 15 studs out, and that is my rough estimate of the wall's distance. The own nocked arrow's cross is .48 studs and sits in the hand, a stud or two from the eye, where it would be well over 100 px.
  2. It doesn't move with the draw. From 03 to 04 it grows 1.17 times and the dummies spread 1.16 times, about the screen's centre: that is the FOV alone. The nocked arrow comes back toward the eye as the draw goes on.
  3. A clean plus means looking straight down the arrow. The only arrow on that line is one fired from this eye along this aim (shotDirection aims from the head to the point under the crosshair). No hand pose would line up that exactly. It is absent in still 01 and hidden by the iron head in 02, and I would expect 02's release to have left an arrow there for 03 and 04. The file times can't confirm that order.
  4. The engine should already hide the own arrow. TransparencyController (version-7062aec9dbe74b14, lines 103-107 and 187-205) caches any BasePart added under the character and applies the first-person value, HeldItem isn't under a Tool, the mirror has no fork of it, and C62 read heldHidden=1. And if it weren't hidden, the shaft and iron head would be on screen too, large, and they aren't.
  Weakest point: it sits about 4 px under the crosshair, and I'd expect closer to 10 from a full-power arrow at that range. The eye-to-head offset may account for that; I haven't pinned it down.
  To settle it in play: shoot a wall, turn 30 degrees and draw (a stuck arrow stays in the wall); or wait over 10 s since the last shot and draw (no cross); or read ArrowFlight.Debug().stuck and HeldItem.NockedArrow.LocalTransparencyModifier during a draw (expect at least 1, and 1). If it is the stuck arrow, no fix is needed. If the nocked arrow does read 0, the fix is issue #3 plus copying the stave's value in BowRig.Place every frame.
- Not confirmed: nothing was run, so #1 and every line above are readings. The scripter's C87-C91 passes are its claims and I didn't repeat them. Also unproven: real network delay, a second real client, reduced motion (the code reads right), BotHoldMaxSeconds and the life and void ends firing for real (the conditions read right), and C14, whose filter at BotHarness:1130 still matches, though its wait must allow for flight time. #1's reasoning takes it that sends arrive in order across Combat_BowDraw and Combat_Shoot, which I believe but haven't verified; only the true-then-Shoot order depends on that.

WAITING ON AIDEN:
- None

FIX ORDER: #1, then #2 (same file), then #3 and #4 at the same touch. Re-mirror and re-run mirror-gate after.

VERDICT: NEEDS FIXES
