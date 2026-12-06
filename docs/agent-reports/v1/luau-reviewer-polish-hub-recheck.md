=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), phase two: the rest of the hub (recheck after fixes)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-hub-recheck.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md and T-Interactive/games/voxelwars/ui/CONTRACT-polish.md "Slice 5: world"
Task: recheck the scripter's fixes for #1-#3 (luau-scripter-polish-hub-fixes.md) and judge its two additions in Brains.Hub: the hub walk's own deadline (HubDeadline) and the Studio-only counters (_Stats).
Scope: FOCUSED — 3 scripts read in full (Brains.Hub 252 lines; HubWalks 313 lines, diffed byte for byte against my draft; HubLighting comment diff), plus the changed MetaConfig block (1854-1869) and WorldHarness's changed parts (constants 72-80, oracle 625-700, chain mark 807-859, wHubBots 987-1081); 7 integration points checked; out of scope: everything unchanged since the first review (ModeStatues, HubWorldFx, HubDress, QueueService, MapPrint, DressControls, WorldProbe: their hashes are unchanged in Studio).
Completeness: every in-scope game script was read to its last line. In Studio this run, all 5 changed sources match the mirror (mirrored 2026-11-06T06:19:44Z), byte count and djb2: HubWalks 10632 / 251985683, Brains.Hub 9306 / 3736589963, MetaConfig 58328 / 1963492492, WorldHarness 45881 / 3951525835, HubLighting 14612 / 2715120069. 120 scripts. No DevPlayLock and no WorldBaseline left. WorldHarness is Studio-only test code; I read only the parts that changed.
Play session: none (Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Confirmed on disk: reports/last-gate.json at 2026-11-06T06:19:48Z, 120 files, 0 findings, 0 blocking. The one-line fix in #1 below passes the game's StyLua (--check exit 0) and Selene (0 errors, 0 warnings) on a scratch copy.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: After a resync, BotNav's leftover Stuck flag turns the bot's brand-new walk into a "stuck" turn
Location: ServerScriptService.Server.Bots.Brains.Hub:133-144 (with :160-164)   (mirror: ServerScriptService/Server/Bots/Brains/Hub.luau:133)
Expected: a walk that has just been chosen has had no time to stick.   Actual: once a walk is more than Bots.MoveTimeoutSeconds (4 s) old, BotNav.MoveTo sets `brain.Stuck = true` on every call (BotNav:97-102). Before the deadline, the brain clears that flag at the start of each tick (:160-163), but MoveTo sets it again at the end of the same tick. If the next tick resyncs (pushed more than ResyncStuds off, or the goal is gone), this happens:
  1. The resync branch (:119-132) and the new-walk branch (:133-144) run, and leave the flag set.
  2. `HubDeadline` is nil, so `now < (nil or 0)` is false.
  3. `if brain.Stuck` (:164) treats the new walk as stuck: an extra pause, and it avoids the nearest waypoint for no reason.
This was a one-tick window in my draft. With the deadline it is open for the whole remainder of any walk longer than 4 s, and players shove hub bots.
Impact: after a shove, a hub bot pauses again and heads for its second-nearest waypoint, and `_Stats` counts a false "stuck" (C121's live run lists it as notMap; it does not fail). The bot is never stranded and nothing spins.
Fix: luau-scripter — in the new-walk branch, clear BotNav's flag next to the deadline: after `brain.HubDeadline = nil` at :137, add `brain.Stuck = false -- a new walk: BotNav's flag, if any, was the old walk's`. This fits on the Fix line. The block, for exact placement:
```lua
	if not goal then
		goal, brain.HubAt = chooseWalk(bot.Rng, brain.HubAt, root.Position)
		brain.HubGoal = goal
		brain.HubFrom = root.Position
		brain.HubDeadline = nil
		brain.Stuck = false -- a new walk: BotNav's flag, if any, was the old walk's
		if not goal then
			note("nowhere", root.Position, nil)
			pause(brain, ctx) -- nowhere open from here: it waits, then looks again
			return
		end
		note("walk", root.Position, goal)
	end
```
Verification: in a Polish-on session, push a hub bot more than 3 studs at least 5 s into a long walk (AgentControl.teleport on the bot's root, or a Server chunk through the harness). `_Stats` should show resync +1 and stuck +0.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74; nothing in this round touches purchases
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74
- PolicyService: not applicable; no paid random or trading path changed
- Free text between players: none; no TextBox added; nothing in this round shows text to another player
- Client-supplied amount/reward/position/outcome: none; HubWalks and Brains.Hub take no client input, no remote was added or changed

VERIFIED CORRECT:
- Security: no remote, handler or client path changed. `BotService.SetHubBotsOverride` asserts Config.IsStudio and is reached only from the Studio harness. `Hub._Stats`, `Hub._PickFrom` and `HubWalks._ForceOpen` assert IS_STUDIO.
- Data: none touched; schema version 3.
- The review's #1 and #2 (now applied):
  - HubWalks is my draft byte for byte (file diff empty): clearFrom, Options(from, position?) with forced pairs skipping only the stand-point test, ClearFrom, and NearestClear(position, avoid?).
  - Brains.Hub carries my pickOpen, chooseWalk and tickOpenWalks.
  - _PickFrom still calls `pickOpen(rng, from)` (:234) with pair semantics, so C121's forced and planted controls mean what they meant.
  - The chain mark (WorldHarness:807-859) calls the real `HubWalks.Options(a, stop)` and `NearestClear(stop, a)` from each stop, and checks them against the oracle with HubWalks' own floor rule (`b.Position.Y - FloorBelow`), so it tests the code path the bots use.
- The review's #3: the HubLighting diff against HEAD is the two comment lines only (:19-20).
- The deadline (judged: keep it):
  - The cause is real. BotNav flags Stuck after MoveTimeoutSeconds 4 s (Config:1002), and hub bots walk at HubBots.WalkSpeed 10 (MetaConfig:941, set every tick by BotService:274). So any hub walk longer than 40 studs was abandoned mid-way while walking freely. That matches the scripter's 10 false stucks in 31 walks.
  - It is bounded. Effective give-up time is max(4 s, 1.5 x length / 10 + 2 s) plus one tick. Measured in Edit: the longest waypoint pair in the hub is 96.2 studs (Waypoint_11 to Waypoint_12), so the bound is 16.4 s for any waypoint walk. The scripter's longest open walk, about 70 studs, gives 12.5 s, against 4 s before.
  - The deadline is finite: WalkSpeed is a constant 10, it is set once per walk at the walk's first step (:185-192, after any pause, in step with BotNav's MoveStarted), and it is cleared on every new choice (:137, :154, :179). A truly blocked bot hops against the wall for at most that long. Its turn then goes to another waypoint, never the one it stuck on (#2), so the wait does not repeat.
  - The rows WalkTimeFactor 1.5 and WalkTimeSlack 2 sit inside the Polish-only `Meta.Hub.World.HubWalks` (MetaConfig:1856-1867, in the block that closes at :1869).
- Switch-off: Hub.Tick's switch-off body and pickWaypoint are character-identical to HEAD. I compared them programmatically, removing only the `if HubWalks then tickOpenWalks ... end` dispatch. The module-scope additions are inert without HubWalks: STUDIO_LOG_MAX, the Note type, and the counters.
- Studio counters:
  - `note` returns at once outside Studio (:96-99), so nothing is recorded live.
  - `studioCounts` has four fixed keys, and only those four are ever passed.
  - `studioLog` stops at STUDIO_LOG_MAX 200 entries (:101).
  - `_Stats(true)` clears both.
  - Nothing grows without bound, in Studio or live.
- The oracle inset (judged: correct, hides nothing real):
  - `WALK_SAMPLE_INSET` 0.01 moves only the test oracle's sample points inside the walk box (WorldHarness:636-638). HubWalks' own separating-axis test is unchanged and still counts touching as meeting.
  - The only overlaps the inset can excuse are under 0.01 stud deep: exact touches such as ArenaPortal.StepLower, whose top is exactly the box bottom at 202.0, a ledge of exactly StepHeight that a humanoid steps over.
  - The oracle already samples on a grid and lists grazes rather than failing them, so the inset does not weaken the soundness check for any overlap a bot could feel.
  - I agree with the scripter's LOW #2 (an exact touch decided by float noise) as no-change.
- wHubBots (Studio-only): it sets the override, samples for the given seconds, releases with `SetHubBotsOverride(nil)`, and checks every logged walk and stuck turn against the oracle. Play-only state; nothing persists in the place.
- Not confirmed:
  - The resync path above in a live run: the scripter's run had resyncs 0.
  - A stuck turn on a keeper in Workspace.HubActors, a player or another bot (HubWalks cannot see them; the contract now says so).
  - Everything still pending the Studio restart: C117Client, C118Client, C120's presses and picker, and the looks.

WAITING ON AIDEN:
- None new. The studio_ui restart ask still gates C117Client, C118Client and C120's presses.

FIX ORDER: #1 at the next Brains.Hub touch (or now; it is one line, gate-clean); n/a otherwise.

VERDICT: PASS
