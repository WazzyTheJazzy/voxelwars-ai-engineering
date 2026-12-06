=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), step 6: recheck of the fixes for your review
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704). Not called this run, because Aiden is playing. The scripter's scratch tree stands in for Studio until the Game Master's hash check.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-world-recheck.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md; contract T-Interactive/games/voxelwars/ui/CONTRACT-polish.md "Slice 5: world" (its uncommitted diff read); my review reports/v1/luau-reviewer-polish-world.md; the scripter's account reports/v1/luau-scripter-polish-world-fixes.md (read whole, checked as a claim)
Task: Recheck that review issues #1-#9 went in as specified and added nothing new; judge scripter #3 (C112 cold cache).
Scope: FOCUSED — before = src-mirror at HEAD 7129d1c6, after = scratchpad/w5/tree (same layout, same paths). `diff -rq` finds exactly the eight named scripts changed and the other 109 byte-identical. All eight diffs read whole (197 added lines). Read in full: HubLighting (481), HubDress (318) and ClientMain (155), 954 lines. 16 integration points checked. Out of scope: everything outside the eight diffs, which is byte-identical to the code reviewed last round; how anything looks (Gate B).
Completeness: GAP: MetaConfig (1,754), MetaHarness (4,079), WorldHarness (499), AudioProbe (1,667), HubWorldFx (491) and Main (193) were read in every changed hunk plus context, not end to end (WorldHarness 1-60 and 195-424; AudioProbe 56-115, 1132-1158 and 1460-1667; MetaConfig 140-246, 1528-1560, 1584-1620 and 1748-1754). The diff proves the rest unchanged. Bytes and line counts of all eight match the scripter's account (wc). MetaHarness was also diffed against 8e239070 (pre-slice-5).
Play session: none started by me. No Studio tool was called.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (the scripter's run on its scratch tree: 117 scripts, 0 findings, Selene 0 errors and 0 warnings, StyLua 0 dirty). The Game Master re-runs it on the real mirror after the hash check.
- remote-audit blind spot (buglist #21, handlers:0): judged by reading, not from the gate. I scanned all 197 added lines of `diff -ru src-mirror tree` for OnServerEvent, OnServerInvoke, FireServer, InvokeServer, FireClient, RemoteEvent, RemoteFunction, `Net.`, MarketplaceService, ProcessReceipt, PolicyService, DataStore, TextBox, loadstring, `wait(`, `spawn(` and `delay(`: no matches. No remote, handler or grant was added or touched, so R1-R3 have nothing to judge.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: C112 fails on a cold loop cache and on garbage-collector timing (scripter #3, judged)
Location: StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe:74 and 1587-1608   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AudioProbe.luau:1587)
Expected: C112 fails on a leak, and only on a leak.   Actual: it fails if any LEAK_KEYS count grows at all. Two counts grow without leaking:
- AudioWorld's loop cache. A slot makes its Sound for a row the first time it takes that row, and keeps it (AudioWorld.luau:152-156). There are PlacedLoops slots (396-400) and three loop rows (39-41), so the cache stops at 6 x 3 = 18. Each new Sound also adds one to `sounds`, and one to `longs`, because NewLong registers it (AudioMix.luau:570-581).
- AudioMix's gap sources. That table is weak-keyed (AudioMix.luau:114), so a gone character's entry stays until the garbage collector runs. The scripter saw it go 6, 8, 2.
Judgement: allow bounded growth; don't warm up. A warm-up cannot fill the cache for certain. Slots are handed out first-free (AudioWorld.luau:143-150), and which row a slot takes depends on what is in reach during play. A later match can still meet a slot and row that have never met, and fail the same way. The bound, on the other hand, is fixed by the code. Let loopSounds grow up to its cap, and let sounds and longs grow by exactly what loopSounds grew. A cold run then passes, and a real Sound leak still fails. For gap sources, a short wait tells the two apart: GC lag comes back down, a leak stays up.
Impact: none for players. The regression's C112 can fail on its first run and send someone chasing a leak that isn't there.
Fix: luau-scripter — add the constants after line 74, then replace the C112Client branch.
Current code (74):
```lua
local PLACED = AUDIO.Limits.PlacedLoops
```
Replacement code (paste as-is over 74):
```lua
local PLACED = AUDIO.Limits.PlacedLoops
-- AudioWorld's loop cache (C112): each placed-loop slot keeps one Sound per row it has taken, so the cache stops at PLACED
-- slots x these rows; sounds and longs grow with it, one for one. A cache, not a leak.
local LOOP_ROWS = { "AmbFire", "AmbPortal", "AmbGenerator" }
local LOOP_SOUND_CAP = PLACED * #LOOP_ROWS
local CACHE_KEYS: { [string]: boolean } = { loopSounds = true, sounds = true, longs = true }
local GAP_SETTLE_SECONDS = 10 -- AudioMix's gap sources are weak-keyed: a gone source's entry waits for the collector
local GAP_SETTLE_STEP = 0.5
```
Current code (1587-1608):
```lua
	elseif id == "C112Client" then
		-- Nothing that lasts may have grown between two marks.
		local fails: { string } = {}
		local first, last = marks["leak" .. tostring(a)], marks["leak" .. tostring(b)]
		if not first or not last then
			table.insert(fails, "a mark is missing")
		else
			for _, key in LEAK_KEYS do
				if last[key] > first[key] then
					table.insert(fails, key .. " grew " .. first[key] .. " to " .. last[key])
				end
			end
			if last.instances > first.instances + LEAK_INSTANCE_SLACK then
				table.insert(
					fails,
					"instances grew " .. first.instances .. " to " .. last.instances
				)
			end
		end
		out = { fails = fails, done = true, first = first, last = last }
		out.id = "C112Client"
		return HttpService:JSONEncode(out)
```
Replacement code (complete branch, paste as-is over 1587-1608):
```lua
	elseif id == "C112Client" then
		-- Nothing that lasts may have grown between two marks, except two counts that grow without leaking:
		--  - AudioWorld's loop cache: a slot makes its Sound for a row the first time it takes that row, and keeps it. So
		--    loopSounds may grow up to LOOP_SOUND_CAP, and sounds and longs by what loopSounds grew, never more.
		--  - AudioMix's gap sources are weak-keyed: a gone source's entry lasts until the collector runs. A count above
		--    the first mark gets GAP_SETTLE_SECONDS to come back down. A leak never does.
		local fails: { string } = {}
		local first, last = marks["leak" .. tostring(a)], marks["leak" .. tostring(b)]
		local cacheGrowth = 0
		local settledSources: number? = nil
		if not first or not last then
			table.insert(fails, "a mark is missing")
		else
			cacheGrowth = math.max(0, last.loopSounds - first.loopSounds)
			if last.loopSounds > LOOP_SOUND_CAP then
				table.insert(
					fails,
					"loopSounds " .. last.loopSounds .. ", past the loop cache's cap of " .. LOOP_SOUND_CAP
				)
			end
			for _, key in LEAK_KEYS do
				if key == "sources" then
					if last.sources > first.sources then
						local settleBy = os.clock() + GAP_SETTLE_SECONDS
						local now = AudioMix.Debug().gapSources
						while now > first.sources and os.clock() < settleBy do
							task.wait(GAP_SETTLE_STEP)
							now = AudioMix.Debug().gapSources
						end
						settledSources = now
						if now > first.sources then
							table.insert(
								fails,
								"sources grew "
									.. first.sources
									.. " to "
									.. last.sources
									.. " and stayed at "
									.. now
							)
						end
					end
				else
					local allowed = if CACHE_KEYS[key] then cacheGrowth else 0
					if last[key] > first[key] + allowed then
						table.insert(fails, key .. " grew " .. first[key] .. " to " .. last[key])
					end
				end
			end
			if last.instances > first.instances + LEAK_INSTANCE_SLACK then
				table.insert(
					fails,
					"instances grew " .. first.instances .. " to " .. last.instances
				)
			end
		end
		out = {
			fails = fails,
			done = true,
			first = first,
			last = last,
			cacheGrowth = cacheGrowth,
			settledSources = settledSources,
		}
		out.id = "C112Client"
		return HttpService:JSONEncode(out)
```
(Yielding inside the probe's Run is an existing pattern: watchClinks waits on Heartbeat. The other ten LEAK_KEYS keep the strict rule, and the instance slack is unchanged.)

#2 [LOW]: The fireCap proof spot is written down only in a report
Location: StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe:90-91   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AudioProbe.luau:90)
Expected: the next person to run C110 can find the spot that proves the cap.   Actual: the camera at (-15, 205.05, 37) is held by the test chunk and recorded only in luau-scripter-polish-world-fixes.md. Neither the chunk nor the spot is in the repo.
Judgement on the Game Master's question: keeping the spot in the chunk is acceptable. A rerun cannot skip it and still pass: from any spot with PlacedLoops or fewer sources in reach, the reach guard fails the mark out loud. The control at (0, 205.05, 24.6) failed exactly that way: "5 loop sources in reach, the cap needs more than 6". The design is also consistent: the probe holds the wants (T35), the chunk positions the camera, and the brazier mark at (-37, 206, 46.5) works the same way. Moving the camera into the probe would hand a read-only probe the camera (CameraType, putting it back, the Assistant resetting scripted cameras), and the mark would prove nothing more. What is missing is only a record of the spot, so put it beside the want it serves.
Impact: none on gameplay. The next run has to find a spot again, and only on the real plaza.
Fix: luau-scripter — replace the comment at 90-91 with the three lines below. Comment only, no behaviour change.
Current code:
```lua
	-- Slice 5's real fires: beside a brazier, its Fire attachment tagged by HubWorldFx; then among more braziers than
	-- the cap allows, with the portal in reach, where the nearest Limits.PlacedLoops sound.
```
Replacement code:
```lua
	-- Slice 5's real fires: beside a brazier, its Fire attachment tagged by HubWorldFx; then among more braziers than
	-- the cap allows, with the portal in reach, where the nearest Limits.PlacedLoops sound. Spots on the 2026-11-05
	-- MapV2: brazier, camera at (-37, 206, 46.5); fireCap, camera at (-15, 205.05, 37) facing -Z, 7 sources in reach.
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (byte-identical to the mirror). This change adds no purchase, prompt or grant.
- ProcessReceipt count: 1 at ReceiptService.luau:74 (grep across the tree).
- PolicyService: gated at ServerScriptService.Server.Services.PolicyGate (unchanged); not applicable, since this change adds no paid random item or trading.
- Free text between players: none. No TextBox anywhere in the tree, and no added line touches text.
- Client-supplied amount/reward/position/outcome: none. No handler was added or changed.

VERIFIED CORRECT:
- Security: no handler, remote, purchase or text path in the 197 added lines (scan above). The server-side changes (Main, HubDress, MetaConfig Dress rows) only add refusals and a pcall.
- Data: no DataStore call, no saved field, SCHEMA_VERSION 3 untouched.
- #1 (MEDIUM last round), done as specified: loopSourcesInReach (AudioProbe 1210-1237) is my block verbatim, the guard at 1518-1538, `reach` in every mark at 1555-1557. It finds sources the way AudioWorld does: the same positionOf cases (AudioWorld.luau:79-88), fires through GetTagged(FireTag) (402-408), portal faces as Map descendants named PortalFace that are BaseParts (213-216), and the same `distance <= RollMax` cutoff (181). It leaves out generator pads, so where pads are in reach it undercounts, which can only fail a mark, never pass one.
- #2: MetaHarness equals 8e239070 except the (d) comment and the WorldHarness load at 4066, so C43 is the old rule with the switch on and off. `Services` is still used (StanceService, line 68), so nothing is left unbound.
- #3: HubWorldFx 245-257 clears only when a Mode is set; the cutscene only disables (setOn, 156-173). A Mode set during the cutscene marks dirty (393-395), so the next pass clears. The header (13-18) is updated.
- #4 (the focus question): it cannot hang on a preset with no PostFx row, nor on a slot the preset lacks. `serverFx` is the server preset's PostFx or `{}` (HubLighting 388), and the loop waits only for its truthy slots (390). That is the same test the server uses to create them: `if rows then owned(...)` (LobbyService.luau:270-279), and Clouds with a Terrain, which always exists (288-291). GoldenHour names all five slots (MetaConfig 176-190) and PostFxNames has all five (235-241). An unknown preset makes the server return early (LobbyService 295-298), and the client then waits for nothing. Nothing yields between FindFirstChild and ChildAdded:Wait, so no arrival is missed. It waits forever only if the server never runs applyLighting (Main dies before LobbyService.Init, or Init throws before line 322). Then the hub is dead anyway, and the cost is one thread parked on one signal: no polling, nothing grows.
  Nothing waits on Init. ClientMain.client.luau:72-74 runs it in its own task.spawn, and HubWorldFx doesn't require HubLighting. The only other reader is the Studio-only WorldProbe, whose State/Expected/Glows read tables that stay empty until Init ends, and whose tween wait has a deadline (WorldProbe.luau:71). While it waits, this client shows the server's lighting and the kit's Glow lights stay as filed (off): the intended fallback. The attribute handlers connect after the wait, and apply(true) reads the attributes as they are at that moment, so a Mode or cutscene set in the meantime is honoured. The MetaConfig 1596 comment and the header (11-13) are updated.
- #5 (the focus question): yes, LobbyService still runs after a failure. Main 141-150 wraps the require and Run in a pcall; a throw warns and falls through to LobbyService.Init at 151. Luau's pcall can yield, and Run itself doesn't. A require error at the module's top is caught the same way. The only other HubDress require is WorldHarness's (Studio-only).
- #6 (the focus question): holders are matched by IsA (HubDress 69-78), so a DragDetector counts. The refusal order:
  1. A source child with a kept part's name (183-187).
  2. For each descendant: a tag, a RefuseClasses entry (now with BackpackItem), a keep attribute, a kept name (189-205).
  3. Last, any unanchored part (208-214).
  So a refusal names the worst problem first, and the old cases keep their old reasons (their default-unanchored Parts trip an earlier check). Run checks, in order: no MapV2 root, no zone, no source, then the empty source (285-296), all before DressZone. An empty source is therefore neither read nor changed, and the fixture's empty Folders still reach DressZone.
  Checking direct children is enough for the real pipeline. world/50_v2_lib.luau V2.publish (135-149) builds a zone detached and files it in one parent write, and group() makes a sub-folder only when something goes into it (61-70). So the realistic failures are a missing zone or an empty one, and both are refused.
  WorldHarness's new cases are at 310-320. The refusal loop (322-350) requires dressed=false and an unchanged hash, and the scripter's evidence shows each case refused for its own reason ("is not anchored", "is a BackpackItem"). The MetaConfig rows are at 1643-1652. The contract diff matches the code: refusal list, "missing or empty", Holders by IsA. Its +Z facing line agrees with MetaConfig 1539 ("PLAY's face (+Z)"), and no slice 5 script assumes -Z.
- #7: MetaConfig 1722 derives FromClockTime from AutumnDusk. AutumnDusk is assigned at 1540, before Meta.Hub.World at 1586, and both are inside the Polish block (1534-1752).
- #8: AudioProbe 54 and 1065, as specified.
- #9: WorldHarness 354-411, plus `backstops` at 422, as specified. The fixture lives under `holder`, a Folder with no parent (210-211), so its SpawnLocation is never in Workspace and no GetTagged sees it. Each fixture zone is destroyed, then the holder (412).
- Switch off: untouched. Every new or changed line runs only with Polish on:
  - Main's block is under `if Theme.Polish.Enabled` (141).
  - MetaConfig's changes are inside 1534-1752.
  - HubDress, HubLighting, HubWorldFx and WorldHarness load only under Polish (ClientMain 55-78, MetaHarness 4057-4069).
  - AudioProbe is Studio-only, and its only new top-level line is a constant.
  - MetaHarness's off path always used the old (d) rule and still does.
  Theme, ClientMain, LobbyService, HubFx, AudioWorld, AudioMix, WorldProbe and MapPrint are byte-identical to the mirror. This agrees with the scripter's two off-boots (C114).
- Memory and lifecycle: the new HubLighting wait adds no connection; the Init signals are still connected once, after `initialized`. The fixture and the refusal copies are destroyed in the same call. The HubWorldFx change only drops a Clear().
- Conventions: `--!strict` is line 1 of all 117 tree scripts. No `wait(`, `spawn(` or `delay(` in added lines. Instance.new is followed by Parent last in the new cases and the fixture. The new tunables are Dress rows, and the probe's slack is a named constant.
- Not confirmed:
  - Studio equals this tree: the Game Master's hash check (the scripter's combined hash 3603941316, 117 scripts).
  - Saved VW_* instances. If the saved place already holds Lighting.VW_Bloom, VW_Grade, VW_SunRays or VW_Sky, or Terrain.VW_Clouds (or a same-named instance of another class), the #4 wait passes at once for it. On the slow-boot path it then proves nothing about the server's rows. Check in Edit: `FindFirstChild` on each of those five must return nil. If one exists, that is a LOW for luau-scripter: the server sets a marker after applyLighting, and the client waits for the marker.
  - #4's late path, #5's throw path and #6's empty-source path were read, not run, as the scripter says.
  - #3: that live particles finish their lifetimes is proven by reading only. A capture at the cut back (Gate B) would show it.
  - C83 (rerun with Studio in front) and the first Training entry (scripter #1 and #2): the Game Master's reruns. No slice 5 code touches the mouse, the camera or the Training entry.
  - C112 after issue #1: one cold run (the first session after a Studio restart) should pass with cacheGrowth > 0 and settledSources at or below the first mark.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. Both are LOW and independent, for the scripter's next touch of AudioProbe; neither blocks the Game Master's hash check, mirror and mirror-gate.

VERDICT: PASS
