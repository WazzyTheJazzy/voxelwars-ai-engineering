=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, Minecraft bow, recheck of the four fixes
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704, per the scripter's report; no Studio call made)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-bow-recheck.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Task: recheck fixes #1-#4 from luau-reviewer-polish-bow.md, the scripter's added focus-loss rule, and any other way to strand a draw
Scope: FOCUSED — Interact lines 40-51, 138-184, 250-450 and 545-600; BowRig's two creation sites; the BowFlight require and its uses in Commands; RateLimiter.Allow. The test rows C92 and C93 were not read, only the hooks' callers and the live gating.
Completeness: the ranges above read to their ends. This was not a second full read.
Play session: none started, no Studio call, no code ran. C92, C93 and the regression passes are the scripter's claims; I judged the code, not those runs. I took the seven hash matches from your message and did not re-compare them.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- last-gate.json reads blocking 0, findings empty. buglist #21 still blinds remote-audit to these handlers, but no handler changed this round: CombatService, BowService and StanceService are not among the touched scripts.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: A button stuck by focus loss with another item in hand can still start a draw
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Interact:334-339   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau:334)
Expected: no draw with nobody holding the button, which is the reason for the scripter's addition.
Actual: onFocusLost only clears lmbDown with a draw on or the bow in hand. Hold M1 with a pickaxe, lose focus, let go in the other window, come back and press the bow's number key: if the mouse-up was never delivered, lmbDown is still true and the bow draws by itself.
Impact: 20% speed and a drawn bow until the next click, and that click's mouse-up shoots. It takes four things in a row, one of which (the engine not delivering InputEnded) is still unproven. It need not hold this round.
Fix: luau-scripter — at its next touch of this file, clear the button on any focus loss on the bow path. The cost is on the Polish path only: a held mine stops on focus loss and takes a new press. If the engine withholds the mouse-up, that mine is running unattended today anyway. Polish off stays a no-op.
Current code:
```lua
local function onFocusLost()
	if draw or holdsBow() then
		lmbDown = false
		endDraw()
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function onFocusLost()
	if BOW_PATH then
		lmbDown = false
		endDraw()
	end
end
```

KID SAFETY:
- Paid grants: not touched this round.
- ProcessReceipt count: not touched this round (1, in ReceiptService, at the last review).
- PolicyService: not applicable. The bow is not paid and not random.
- Free text between players: not touched this round.
- Client-supplied amount/reward/position/outcome: none. No payload changed.

VERIFIED CORRECT:
- Your question 1, the added focus-loss rule: it breaks nothing on either path.
  Polish off: BOW_PATH is false, so `draw` is always nil and holdsBow() is false, and onFocusLost does nothing. The connection is made in Init after getSelected is set, so holdsBow() is safe to call.
  Polish on, bow in hand, no draw: with the bow in hand lmbDown has one reader that matters, stepDraw's start branch. Hold-to-break is gated by `not holdsBow()` (Interact:400), and no other script reads lmbDown. Clearing it only stops that waiting press. A button still physically down on return draws nothing until a new press, and its mouse-up goes through InputEnded with no draw, which does nothing. A leftover drawSpent is reset by the next press or mouse-up.
  Polish on, another item in hand: a no-op, so a held mine and swings are as they were. rmbDown is not touched.
  Order: if the engine sends InputEnded first, that is an ordinary let-go, and the focus event then only clears the button. If the focus event comes first, the draw cancels and InputEnded finds nothing. No path fires twice.
  What it fixes is real: a press waiting out the 3 s cooldown would otherwise draw with nobody holding the button.
- Your question 2, other ways to strand a server draw: I find none for an honest client. The reason, from the code rather than from the one C92 sequence:
  `true` is sent in two places (Interact:282, 302), and both have `draw` set.
  `draw` goes nil in three places. endDraw (164) sends false right after. The shot (322) sends Combat_Shoot right after. The third (269) is the Studio-only control, gated by RunService:IsStudio() at 145.
  So the last thing the server hears from any press is something that ends its draw, however the presses interleave. I traced a third press landing between the stale nil and the late yes as well: one more press comes to nothing, and nothing sticks.
  false has no limiter. Combat_Shoot's limiter looks only at its own key's .1 s gap (RateLimiter.Allow), and an honest client's shots are 3 s apart on the bow path, so it can't eat one. Interact:516 is the old click, reached only with Polish off or the Studio control. The Shoot handler's type and length checks pass a real direction, and Release ends the draw before anything else.
  CombatService.BowDraw has no live caller for a real player: only bots and the harness use it. The remote goes straight to the service.
  Two things remain, neither an honest-client route. An exploiter can strand its own draw, which only slows itself. And the one assumption from last time stands: Combat_Shoot must not overtake a `true` sent at least .15 s earlier on another remote, which I believe holds and have not verified.
  The attribute sequence you report for C92 (true, nil, true, nil, then a new press draws) is what this reasoning predicts, and its control showing the old stranded state is good evidence the trace was the real bug. It is still Studio's simulated lag on one machine.
- Fix #1: the confirmed branch tells the server (Interact:272). `tell` is gone and all five callers match. oldSilentEnd defaults false, and its callers are only TrainingProbe:1347.
- Fix #2: connected at Interact:587. As specified, plus the addition judged above. The engine's signal itself is unproven; C93 runs the handler only.
- Fix #3: both parts take the stave's value before they are parented (BowRig:82, 155). The first-person bow's stave has 0 from ViewModel's setFlags, which runs before Build. No per-frame copy was added, and none is needed given your readings of 1.
- Fix #4: Interact:46 and Commands:37 require BowFlight only on BOW_PATH. Each comes after BOW_PATH and uses it nowhere else at load. Its uses are in releaseDraw (326) and BowAim (68-69), and BowAim's live route is through BowTick, whose two live callers are guarded. Contract line 6 now holds for this module.
- Studio hooks and tests: `_OldSilentEnd` and `_TestFocusLost` each check RunService:IsStudio(), and only TrainingProbe calls them. TrainingProbe needs IS_STUDIO (TrainingPanel:548). The harness folder is required under Config.IsStudio (Main.server:160) and TrainingHarness only through MetaHarness. IncomingReplicationLag appears in no script, so nothing in the place can leave it set.
- Temporary edits are gone: Theme.luau shows no change against git, and BowFlight is 1383 bytes with no SetAttribute line.
- Red cross, for the record: settled as an arrow stuck in the wall, no fix beyond #3. I viewed stills 09 (no plus) and 10 (plus under the crosshair) and they match your reading. The "stuck 0, stuck 1" and the LocalTransparencyModifier readings of 1 are the scripter's and yours; I didn't run them. The scripter's 16.9 studs and about 9.5 px are for the arrow's centre. The tail, about 1.1 studs nearer and higher, fits my 15-stud estimate and the 4 px I saw, which closes the weak point in my last report.
- Not confirmed: the engine's behaviour on focus loss; #1 on a real network; the one-frame flash #3 guards against; and, from last time, reduced motion, a second real client, phones, BotHoldMaxSeconds firing and C14. One thing to watch: a real hold in a check now cancels if Studio loses window focus, so a sudden C87 or C90 FAIL on a shared machine may be that, not a regression.

WAITING ON AIDEN:
- None

FIX ORDER: #1 at the next touch of Interact; it does not block this round.

VERDICT: PASS
