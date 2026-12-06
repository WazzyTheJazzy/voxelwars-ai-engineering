=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), phase two: the rest of the hub
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-hub.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md and T-Interactive/games/voxelwars/ui/CONTRACT-polish.md "Slice 5: world"
Task: review this phase's code (ModeStatues, HubWalks, Brains.Hub, HubWorldFx fire rows, MetaConfig rows, ClientMain, MapPrint, WorldHarness, WorldProbe, DressControls) before it is saved in Studio.
Scope: MEDIUM — 11 scripts read in full (3,537 lines: ModeStatues 521, HubWalks 293, Brains.Hub 181, HubWorldFx 532, HubDress 318, QueueService 273, MapPrint 297, DressControls 256, ClientMain diff, MetaConfig changed block 1534-1865, Brains.Hub HEAD diff), 16 integration points checked; out of scope: the rest of MetaConfig (unchanged), HubLighting (unchanged; rows only), the world data itself (world-builder's), how anything looks.
Completeness: GAP: WorldHarness (1,176 lines) and WorldProbe (1,247 lines) are Studio-only test code; I read their guards, every write (grep of Destroy/SetAttribute/Parent), the check definitions C115-C121 (WorldHarness 900-1176), the probe's header, constants, scan/fx/fire marks (WorldProbe 1-110, 241-410) and its dispatch and Init (1143-1247), not every oracle line. Every game-code script was read to its last line. All 19 in-scope sources are hash-identical between Studio and the mirror (djb2 and bytes read in Edit this run, 120 scripts), so mirror line numbers below are Studio Source lines.
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Confirmed on disk: reports/last-gate.json, 120 files, 0 findings, 0 blocking, mirror 2026-11-06T05:31:30Z. My replacement code for #1 was drafted on scratch copies and passes the game's own StyLua (stylua.toml, --check exit 0) and Selene (selene.toml: 0 errors, 0 warnings), so applying it keeps the tree gate-clean.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 1)

#1 [MEDIUM]: Hub bots start each walk up to 2 studs off the waypoint, on a line the box test never checked
Location: ServerScriptService.Server.Bots.Brains.Hub:49-56 and :73-136 (tickOpenWalks), ServerScriptService.Server.Bots.HubWalks:15-16, :121-138, :225-254   (mirror: ServerScriptService/Server/Bots/Brains/Hub.luau:49, HubWalks.luau:225)
Expected: the contract's rule, "Brains.Hub starts only a walk ... that no CanCollide part of Workspace.Map stands on".   Actual: HubWalks tests the walk from waypoint centre to waypoint centre, but a bot "arrives" when it is within Config.Bots.ArriveDistance (2 studs, Config:1003) and starts the next walk from root.Position, wherever it stopped. That start point is not on the tested box (2 wide). Read-only geometry in Edit, the same separating-axis test on the saved map plus every MapV2 part at its place: of the 272 real chains P>A>B (arrive at A along the open walk P>A, stop 2 studs short, walk to B), 48 clip a solid that the centre-line test of A>B missed (35 at 1.5 studs short, 19 at 1 stud). Examples: Waypoint_09>Waypoint_02>Waypoint_10 hits MapV2.Plaza.ModeStatues.ModeStatue_Spleef.Collision_1; Waypoint_07>Waypoint_02>Waypoint_10 hits Plaza.Trees.TreeRed_SouthWest.Collision_1; Waypoint_09>Waypoint_05>Waypoint_07 hits Plaza.Lights.BackLamp_West.Collision_1; others hit ArenaPortal.StepLower, Spine lamps, rocks. C121's oracle samples only the centre lines, so it cannot see this.
Impact: about one walk in five near the plaza can send a hub bot into a statue plinth, a tree or a lamp post, where it rubs until BotNav's MoveTimeout flags it stuck and it turns back. That is the T41 behaviour this module exists to remove, and the visible "bot walks into a tree" in the dressed hub.
Fix: luau-scripter — test the next walk from where the bot really stands (HubWalks.Options gets a position, a public ClearFrom, NearestClear an avoid), and choose through one chooseWalk in Brains.Hub; _PickFrom keeps the pair semantics, so C121's two controls still mean what they meant. Simulated on the same geometry: with this change every one of the 60 real stop points keeps at least one clear walk (the walk back to P is always clear, because the stop point lies on the open walk P>A), so the fallback never strands a bot.
Current code (HubWalks:15-16):
```lua
	API: Open(a, b), Options(from), NearestClear(position), Waypoints(), and for the checks Pairs(), Builds(), and in
	Studio _ForceOpen(a, b, on).
```
Replacement code (HubWalks header lines, paste as-is):
```lua
	A bot arriving at a waypoint stops up to Config.Bots.ArriveDistance short of it, so Options(from, position) and
	ClearFrom test the next walk again from where the bot really stands.
	API: Open(a, b), Options(from, position?), ClearFrom(position, to), NearestClear(position, avoid?), Waypoints(), and
	for the checks Pairs(), Builds(), and in Studio _ForceOpen(a, b, on).
```
Current code (HubWalks:132-138, the end of blockersOf; the new local goes right after it):
```lua
		then
			table.insert(found, solid.Part)
		end
	end
	return found
end
```
Replacement code (paste as-is):
```lua
		then
			table.insert(found, solid.Part)
		end
	end
	return found
end

-- True when the walk from `position` to waypoint `to` meets no solid: the pair test, from where a bot stands.
local function clearFrom(position: Vector3, to: BasePart): boolean
	local box = walkBox(position, to.Position, floorOf(to))
	return box == nil or #blockersOf(box) == 0
end
```
Current code (HubWalks:225-254):
```lua
-- Every waypoint a bot standing at `from` may walk to.
function HubWalks.Options(from: BasePart): { BasePart }
	ready()
	local out: { BasePart } = {}
	for _, b in waypoints do
		if b ~= from and HubWalks.Open(from, b) then
			table.insert(out, b)
		end
	end
	return out
end

-- The nearest waypoint a bot standing at `position` reaches by a straight walk nothing blocks, or nil.
function HubWalks.NearestClear(position: Vector3): BasePart?
	ready()
	local function flatDistance(w: BasePart): number
		return Vector3.new(w.Position.X - position.X, 0, w.Position.Z - position.Z).Magnitude
	end
	local order = table.clone(waypoints)
	table.sort(order, function(a, b)
		return flatDistance(a) < flatDistance(b)
	end)
	for _, w in order do
		local box = walkBox(position, w.Position, floorOf(w))
		if not box or #blockersOf(box) == 0 then
			return w
		end
	end
	return nil
end
```
Replacement code (complete block, paste as-is):
```lua
-- Every waypoint a bot at waypoint `from` may walk to. With `position` (where the bot really stands: arrival leaves it
-- up to Config.Bots.ArriveDistance off `from`), only those whose walk from there is clear too. A forced pair (a
-- check's control) skips that second test, as it skips the first.
function HubWalks.Options(from: BasePart, position: Vector3?): { BasePart }
	ready()
	local forcedRow = forced[from]
	local out: { BasePart } = {}
	for _, b in waypoints do
		if b ~= from and HubWalks.Open(from, b) then
			local isForced = forcedRow ~= nil and forcedRow[b] == true
			if position == nil or isForced or clearFrom(position, b) then
				table.insert(out, b)
			end
		end
	end
	return out
end

-- True when a bot standing at `position` may walk straight to waypoint `to`.
function HubWalks.ClearFrom(position: Vector3, to: BasePart): boolean
	ready()
	return clearFrom(position, to)
end

-- The nearest waypoint other than `avoid` that a bot standing at `position` reaches by a straight walk nothing
-- blocks, or nil.
function HubWalks.NearestClear(position: Vector3, avoid: BasePart?): BasePart?
	ready()
	local function flatDistance(w: BasePart): number
		return Vector3.new(w.Position.X - position.X, 0, w.Position.Z - position.Z).Magnitude
	end
	local order = table.clone(waypoints)
	table.sort(order, function(a, b)
		return flatDistance(a) < flatDistance(b)
	end)
	for _, w in order do
		if w ~= avoid and clearFrom(position, w) then
			return w
		end
	end
	return nil
end
```
Current code (Brains.Hub:49-56):
```lua
-- One of the waypoints a bot at `from` can walk to straight, at random; nil when there is none.
local function pickOpen(rng: Random, from: BasePart): BasePart?
	local options: { BasePart } = HubWalks.Options(from)
	if #options == 0 then
		return nil
	end
	return options[rng:NextInteger(1, #options)]
end
```
Replacement code (complete block, paste as-is; _PickFrom at the end of the file still calls pickOpen(rng, from), unchanged):
```lua
-- One of the waypoints a bot at `from` can walk to straight, at random; nil when there is none. With `position`,
-- only walks that are clear from where the bot really stands (HubWalks.Options).
local function pickOpen(rng: Random, from: BasePart, position: Vector3?): BasePart?
	local options: { BasePart } = HubWalks.Options(from, position)
	if #options == 0 then
		return nil
	end
	return options[rng:NextInteger(1, #options)]
end

-- The next walk for a bot that counts as at waypoint `at` (or at none) and stands at `position`: an open walk from
-- `at` that is clear from `position` too, else the nearest other waypoint it reaches straight from `position`.
-- Returns the goal and the waypoint the walk starts from (nil for a walk from no waypoint).
local function chooseWalk(rng: Random, at: BasePart?, position: Vector3): (BasePart?, BasePart?)
	if at and at.Parent then
		local goal = pickOpen(rng, at, position)
		if goal then
			return goal, at
		end
	end
	return HubWalks.NearestClear(position, at), nil
end
```
Current code (Brains.Hub:98-134, inside tickOpenWalks):
```lua
	if not goal then
		local at: BasePart? = brain.HubAt
		goal = if at and at.Parent
			then pickOpen(bot.Rng, at)
			else HubWalks.NearestClear(root.Position)
		brain.HubGoal = goal
		brain.HubFrom = root.Position
		if not goal then
			pause(brain, ctx) -- nowhere open from here: it waits, then looks again
			return
		end
	end
	local target = (goal :: BasePart).Position
	local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	if flat.Magnitude <= Config.Bots.ArriveDistance then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		brain.HubAt = goal
		brain.HubGoal = pickOpen(bot.Rng, goal :: BasePart)
		brain.HubFrom = root.Position
		return
	end
	if brain.Stuck then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		local came: BasePart? = brain.HubAt
		if came and came.Parent then
			-- Back the way it came: that walk was open, and the bot stands on it.
			brain.HubAt, brain.HubGoal = goal, came
		else
			brain.HubAt, brain.HubGoal = nil, nil -- its first walk: it chooses again from where it stands
		end
		brain.HubFrom = root.Position
		return
	end
```
Replacement code (the complete tickOpenWalks function, Brains.Hub:72-136, paste as-is):
```lua
-- brain.HubAt: the waypoint this walk started from (nil when it started from none); brain.HubFrom: where it started.
local function tickOpenWalks(bot: any, ctx: { [string]: any })
	local brain = bot.Brain
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local now: number = ctx.now
	if brain.HubPauseUntil and now < brain.HubPauseUntil then
		return
	end
	local walks = WALKS :: { [string]: any }
	local goal: BasePart? = brain.HubGoal
	if
		goal
		and (
			not goal.Parent
			or typeof(brain.HubFrom) ~= "Vector3"
			or offWalk(root.Position, brain.HubFrom, goal.Position) > walks.ResyncStuds
		)
	then
		-- Its walk is gone, or it was pushed off it: it chooses again from where it stands.
		BotNav.Stop(bot)
		goal = nil
		brain.HubAt = nil
	end
	if not goal then
		goal, brain.HubAt = chooseWalk(bot.Rng, brain.HubAt, root.Position)
		brain.HubGoal = goal
		brain.HubFrom = root.Position
		if not goal then
			pause(brain, ctx) -- nowhere open from here: it waits, then looks again
			return
		end
	end
	local target = (goal :: BasePart).Position
	local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	if flat.Magnitude <= Config.Bots.ArriveDistance then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		-- It stopped up to ArriveDistance short of the waypoint: the next walk is tested from here.
		brain.HubGoal, brain.HubAt = chooseWalk(bot.Rng, goal, root.Position)
		brain.HubFrom = root.Position
		return
	end
	if brain.Stuck then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		local came: BasePart? = brain.HubAt
		if came and came.Parent and HubWalks.ClearFrom(root.Position, came) then
			-- Back the way it came, when that is clear from where it stands.
			brain.HubAt, brain.HubGoal = goal, came
		else
			-- Else, and on a first walk: the nearest other waypoint it reaches straight from here, never the one
			-- it stuck on, so a blocker the box test cannot see is not walked into again and again.
			brain.HubAt, brain.HubGoal = nil, HubWalks.NearestClear(root.Position, goal)
		end
		brain.HubFrom = root.Position
		return
	end
	BotNav.MoveTo(bot, target)
end
```
Also update the header sentence at Brains.Hub:10 to "Stuck, it goes back the way it came when that is clear from where it stands, else to the nearest other waypoint it reaches straight." The switch-off Tick body (Hub:138-170) and pickWaypoint stay byte-identical.
Verification: add to C121 (WorldHarness wHubWalks) a chain mark: for every P>A>B with P>A open, S = A + ArriveDistance along A>P on the ground; every waypoint in `HubWalks.Options(A, S)` must have no oracle grid point inside a solid on S>B, and `HubWalks.NearestClear(S, A)` must not be nil where Options is empty. Keep the 150-choice and both controls on `_PickFrom` (pair semantics, unchanged). Then one Polish-on session with `HarnessCall hubBots { count = 2 }` for 120 s, counting `brain.Stuck` flips (expected 0 on map geometry); no frame is needed for either.

#2 [MEDIUM]: A stuck walk from no waypoint is retried at the same blocker forever
Location: ServerScriptService.Server.Bots.Brains.Hub:121-134 (stuck branch) and :98-109   (mirror: ServerScriptService/Server/Bots/Brains/Hub.luau:121)
Expected: "no bot can get permanently stuck" (review focus 3); stuck, a bot goes another way.   Actual: after a resync (pushed more than 3 studs off) a bot walks to `NearestClear(root.Position)`. If that walk sticks, the branch sets `HubAt, HubGoal = nil, nil`, and the next tick calls `NearestClear` from almost the same spot, which returns the same waypoint, so the bot walks into the same thing again after every pause. HubWalks only sees CanCollide parts under Workspace.Map; keepers, mannequins and NPCs live in Workspace.HubActors (BotService:438-449), other bots and players are outside it too, so a static blocker it cannot see makes this loop permanent. The old stroll escaped because it picked a random waypoint. Separately, a bot whose `HubAt` has no open walk pauses and re-asks `pickOpen(at)` forever without trying `NearestClear`.
Impact: a hub bot pacing into a keeper or a mannequin indefinitely (MoveTimeoutSeconds, a pause, repeat). Not a CPU spin (every round trips a pause), not confirmed in play.
Fix: luau-scripter — apply #1's tickOpenWalks and chooseWalk: the stuck branch now avoids the waypoint it stuck on (`HubWalks.NearestClear(root.Position, goal)`) and only walks back when that is clear from where it stands, and chooseWalk falls back to NearestClear when `at` has no walk. Nothing more to paste.
Current code (Brains.Hub:121-134):
```lua
	if brain.Stuck then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		local came: BasePart? = brain.HubAt
		if came and came.Parent then
			-- Back the way it came: that walk was open, and the bot stands on it.
			brain.HubAt, brain.HubGoal = goal, came
		else
			brain.HubAt, brain.HubGoal = nil, nil -- its first walk: it chooses again from where it stands
		end
		brain.HubFrom = root.Position
		return
	end
```
Replacement code (already inside #1's tickOpenWalks; shown here so the change is visible on its own):
```lua
	if brain.Stuck then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		local came: BasePart? = brain.HubAt
		if came and came.Parent and HubWalks.ClearFrom(root.Position, came) then
			-- Back the way it came, when that is clear from where it stands.
			brain.HubAt, brain.HubGoal = goal, came
		else
			-- Else, and on a first walk: the nearest other waypoint it reaches straight from here, never the one
			-- it stuck on, so a blocker the box test cannot see is not walked into again and again.
			brain.HubAt, brain.HubGoal = nil, HubWalks.NearestClear(root.Position, goal)
		end
		brain.HubFrom = root.Position
		return
	end
```

#3 [LOW]: HubLighting's header still says only the brazier's coals wobble
Location: StarterPlayer.StarterPlayerScripts.Controllers.HubLighting:19   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/HubLighting.luau:19)
Expected: the header names every Wobble row.   Actual: `match and Training, and on the low-end path only the rows with LowEnd. The brazier's coals wobble (Glow.Wobble).`; behaviour is row-driven (HubLighting:250, :274), so the candles and the forge's embers do wobble.
Impact: documentation only (the scripter's own issue #5).
Fix: luau-scripter — at the next HubLighting touch, replace that sentence with `match and Training, and on the low-end path only the rows with LowEnd. Rows with Wobble flicker (Glow.Wobble): the brazier's coals, the library's candles, the forge's embers.`

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74; nothing in this change touches a purchase path (PassService's PromptGamePassPurchaseFinished handler is server-side, re-checks ownership, unchanged)
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74
- PolicyService: not applicable to this change; no paid random or trading path was added or changed (CrateService untouched)
- Free text between players: none; no TextBox in the place (the only one is a Studio plugin's MaterialPicker); the statue label shows the server's DisplayName and numbers only
- Client-supplied amount/reward/position/outcome: none; the statue prompt sends intent only, ("Join", a mode id taken from the statue's name and checked against Config's ModeIds) or ("Leave"); HubWalks and Brains.Hub take no client input at all

VERIFIED CORRECT:
- Security:
  - Queue_Request (QueueService:231-249) answers a forged statue press exactly as it answers the picker today: a 0.25 s per-player gap (Config.Remote.QueueActionGap, cleared on PlayerRemoving :253), "Join" needs a string of at most 32 characters (ModeIdMaxLength) and a known mode (modeById :143), and is refused in any match (MatchService.GetMatch :144; Training starts through MatchService.Start, so a Training player is refused, and Training is not in the mode list); "Leave" only acts if queued. No new remote; no server change.
  - ModeStatues (client) fires only those two shapes (ModeStatues:201-211), only in the hub, only once a snapshot has the mode; the prompt is client-made, so its Triggered never reaches the server.
  - Honesty: the statue's words and counts are the picker's word for word: "%d in queue" from `Queued = #q.Players + q.Bots` (QueueService:69), "Bots fill in", " · starting in %ds", "%d-%d · %d playing" (MetaUI:550-565 against MetaConfig Statues.Words); the "Finding players" clock starts at the first snapshot that shows a queue, as MetaUI:1811-1815. So the statue is exactly as honest as the picker; naming bots separately stays the open wording question.
- Data: no DataStore call, profile field or schema touched (schema version 3 unchanged); no saved data in any new module.
- Memory and lifecycle:
  - ModeStatues: Map DescendantAdded/Removing and the two attribute signals connect once (initialized guard :459-462); untrack (:369-381) drops the table entry and destroys the label and prompt (the prompt's Triggered goes with it); the deferred pass returns when its statue was untracked meanwhile (:338, the previous issue #5, applied); all six real statues are ModelStreamingMode Atomic, so a stream-out removes the Model (untrack) and a stream-in tracks it afresh; `warned` is keyed by statue path and bounded.
  - HubWalks: its two Map signals and two tag signals connect once (watchedMap and tagWatched guards :146-162); a BasePart entering or leaving only sets a flag, and the rebuild runs once, on the next query (debounced by construction). Rebuild cost measured read-only in Edit on a superset (saved map plus all of MapV2, 4,059 descendants, 505 solids, 66 pairs): about 4 ms. In play it is dirtied only by LeaderboardService.placeStatue when a board's top player changes (LeaderboardService:339) and the Training gate's build at boot; match blocks go under workspace.Arenas (MatchService:638-642), bots and keepers under their own workspace folders, so match play never dirties it.
  - HubDress (unchanged, now fed all fifteen zones): the five island parts cannot be dropped. Read in Edit: Workspace.Map.HubIsland.GrassTop and EdgeWall_N/S/E/W are direct children of HubIsland with Keep = true (Anchored, CanCollide). keptBy tries Keep first (HubDress:115); refusal() runs before any Destroy (:230-237), so a refused zone keeps everything; MapV2.HubIsland holds Rim, Spur, Ledge, Roots, no name collision, no tag or Keep attribute; the only caller that drops the Keep rule is DressControls, on clones parented to an unparented Folder (DressControls:46, :75-76), never the live map; HubDress.Run is pcall-wrapped in Main (:141-150).
  - HubWorldFx: fire rows are built once from Fire.Parents (:51-58); forget() drops a streamed-out source; the fog cap ranks every source by camera distance and keeps the nearest under the limit (choose :258-291), so "the nearest 8, never the first 8" holds in code.
- Cross-system:
  - Snapshot fields ModeStatues reads (Id, Name, Min, Max, Queued, Playing, Countdown, MyQueue) match QueueService.snapshotFor (:62-78); readRow type-checks each.
  - The six real statues (read in Edit, ServerStorage.MapV2.Plaza.ModeStatues): each PrimaryPart carries Attachments LabelPoint and PromptPoint, nothing on them carries a prompt, a gui or a tag, and the nearest StationPrompt is 15.4 to 29.7 studs from each PromptPoint (more than the 10 the contract asks).
  - The forge's `Tag = false` is right; keep it. Config.Audio.World.FireSeeds is `{ Parent = "Forge", Name = "Coals" }` (Config:2123), "Coals" is a keep name, so the old coals survive dressing and AudioWorld already gives the forge one AmbFire; a tag on the Fire would add a second loop. An undressed or refused UpgradesStall keeps its crackle the same way.
  - Hub waypoints: 12, all CanCollide false, all at Y 202; my independent box test on the superset map also finds 30 of 66 walks open, the scripter's number.
- Switch and reachability:
  - Theme: POLISH_ENABLED = IS_STUDIO (Theme:21), Polish = POLISH and VOXEL3D (:696); Meta.Hub.World is assigned only inside MetaConfig's `if Theme.Polish.Enabled` block (:1534-1865), with Statues and HubWalks rows inside it.
  - ClientMain requires ModeStatues inside its Polish block; Brains.Hub requires HubWalks only when World.HubWalks exists (Hub:25-29), and its switch-off Tick is the HEAD body byte for byte (the diff adds lines only); Main requires HubDress only under Polish.
  - Studio-only: ServerStorage.VoxelTest never replicates and is required only under Config.IsStudio (Main:171), through MetaHarness.Init's assertStudio, with WorldHarness only under Polish (MetaHarness:4057-4070); WorldProbe is required only in HubWorldFx.Init under Config.IsStudio (:430) and asserts it (WorldProbe:1238); `_ForceOpen`, `_PickFrom`, `_Choose`, `_SetLowEnd`, `_SetPaused` all assert IS_STUDIO; DressControls changes nothing in the DataModel. WorldHarness's planted controls (SetAttribute, a planted part, stand-ins) run only inside play handlers and are undone in the same handler.
  - Pending is pending: C117 = C117Sources + C117Client and C118 = C118Server + C118Client (WorldHarness:968-972), and C120 needs C120Client, C120Labels, C120Server and C120Queue (:1011-1099), so without the client's evidence each reads "no C117Client" and fails, never passes. Every probe command the PENDING list names exists in WorldProbe's dispatch (:1145-1213: Fx, LowEnd, StatueSet, Fire, Leaves, Wobble, Cost, Mark, Client, Statues, StatuesPicker, StatueTrigger, StatueLabels), and fireMark counts the forge's loop from its FireSeed (:395-405). The code for C117Client, C118Client and the real-statue C120 presses is ready; none of them has passed yet.
- Conventions: `--!strict` on every touched script; task.* only; Instance.new then Parent last; every tunable a MetaConfig row (Statues, HubWalks, the forge rows); Studio slacks named constants; descriptive names.
- Not confirmed:
  - A Polish-on session with real hub bots walking (scripter's issue #6): after #1, `HarnessCall hubBots { count = 2 }` for 120 s with a Stuck count. HubWalks cannot see Workspace.HubActors (keepers, mannequins), other bots or players.
  - C117Client, C118Client and the real six statues' presses and TextBounds: they wait on the Studio restart (RenderStepped above 0 first).
  - The forge flame under its hood, the candles' and forge's glow, the statue labels at dusk and on a phone: eyes only (experience-designer, Aiden).

WAITING ON AIDEN:
- None new. The studio_ui ask to restart Studio so it renders already stands and gates every pending check. Whether "N in queue" should name bots separately is the scripter's existing wording question; the statue does not change it.

FIX ORDER: #1 (its tickOpenWalks also carries #2) in HubWalks first, then Brains.Hub, then C121's chain mark and the Polish-on hub-bot session; #3 at the next HubLighting touch.

VERDICT: NEEDS FIXES
