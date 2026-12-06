<!-- Drop 2 client review A (2026-10-13): luau-reviewer, client lens (Podium, WeighQueue, PlotSigns, FairLife, ClientState,
     Notify, FairClient, client keys), 6ab59b9..0e9a443; filed verbatim by the Game Master from its handback.
     VERDICT: NEEDS FIXES (3 MEDIUM, 3 LOW) -> client fix round 2, merged with review B. -->
=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), client review, part A (client lens): the podium, the fair's people, client state and routing
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/55-luau-reviewer-client-a.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md. Read: A1, A5, A7, A8, B1, B4, B9, B10, B12, B13, C1, C4, E, Game Master decisions 1–17. Also read: the handoff reports/v2/49, review 50's "Step 5 must" items 1–8, and re-review 52's step-5 notes.
Task: Review the step 5a/5b client modules, part A: Podium, WeighQueue, PlotSigns, FairLife, ClientState, Notify, FairClient, and the client keys in Balance and Content (diff 6ab59b9..0e9a443).
Scope: MEDIUM — 7 scripts read in full, 3,907 lines: Podium 1,247, ClientState 789, FairLife 669, PlotSigns 339, Notify 329, WeighQueue 297, FairClient 237.
- Also read: the Balance and Content diffs line by line.
- Also read in full as an integration point: WeighIn (937 lines). It is the other half of the WeighQueue split and the only caller of hopFrom and ownsShow.
- 16 integration points checked: ContestCard rows 26–28 and miniPodium; Hud's purse holders; PatchView's PlotSigns calls; ContestService closeRound and publishPodium; StageService.startShow; GardenService's harvest group and writeRail; ContestRound; PumpkinLook; Sfx and Fx signatures; Content counts; the Studio world pieces.
- Out of scope: the logic of WeighIn, ContestCard, Hud, GoalPicker, PatchView, ActionBubble, Stall, Satchel and RibbonsPage (part B), and the server. The server is byte-identical to the reviewed 6ab59b9.
Completeness: every in-scope script was read to its last line, and the line counts match the manifest.
- I read the mirror at 0e9a443.
- Studio equals that mirror, 40 of 40, by class, lines, bytes and djb2 (my Edit hash run on GameId 10770294697 / PlaceId 94361761899405).
- Every line cited below was confirmed with script_read in Studio.
Play session: one was running at my first get_studio_state (Client and Server: the Game Master's drill). I did not start it. I read the mirror until Studio was back in Edit, and then read Edit only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Confirmed in reports/last-gate.json:
  - The run at 2026-10-13T05:52:24.783Z, on the mirror written at 05:52:23.833Z (complete, 40 of 40), checked 40 files.
  - It found 0 findings and 0 blocking.
- Every replacement block below was applied once to a copy of the Studio source. The copies pass StyLua --check and Selene (0 errors, 0 warnings) with the game's stylua.toml and selene.toml.

ISSUES: 6 (CRITICAL 0, HIGH 0, MEDIUM 3, LOW 3)

#1 [MEDIUM]: hopFrom takes any podium entry of the player, so a later heavier weigh morphs the hop, and a queued full moment loses its copy with no hop
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:627-641 and 927-945, and Client.WeighIn:559-571   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/Podium.luau:930, WeighIn.luau:568)
Expected: A3/B9 say the pumpkin of *this* weigh-in hops from the scale onto its step at 2.4 s, and is never in two places or swapped. hopFrom's contract (report 54) says it returns false "when the shown podium has no entry for that player".
Actual: hopFrom only asks whether the player is listed (`entry.userId == userId and keyOf(entry) ~= nil`). It checks neither the weigh's lbs nor whether that entry is already drawn. Two cases follow:
- (a) A full placed weigh-in A, then a heavier harvest B within 2.4 s, which raises the entry (ContestService.enter).
  - At A + 2.4 s, hopFrom returns true for B's key.
  - applyDiff joins B's entry dressed as B (crop, look, size) and arcing from A's copy.
  - So A's pumpkin turns into B's in mid-air, and LastHop shows A's rank on B's step.
- (b) The same, but B is also full (queued).
  - In the one render frame between A's done() and B's queued start, momentRunning() is false, so ownJoinWaits releases and B's entry pops on.
  - At B + 2.4 s, hopFrom still returns true. WeighIn destroys B's copy with no hop, and `_handOver` is left set for up to 2 s.
Impact: The signature "taking a place at your weigh-in" moment shows the wrong pumpkin, or a pumpkin vanishing from the scale. This is plausible for a returning player who weighs several ripe plots in a row. It is cosmetic; the standings and the grant are server-side and right.
Fix: luau-scripter, in three parts:
- hopFrom takes the weigh's lbs (an optional third argument, so B9's two-argument call still compiles) and accepts only the not-yet-drawn entry at that lbs.
- ownJoinWaits holds the own entry through the moment lock (ClientState.busy()), so a queued full moment still hops its own pumpkin.
- WeighIn.hop passes run.weigh.lbs.
Current code (Podium:627-641):
```lua
-- This player's own new entry waits while their weigh-in moment runs, unless WeighIn handed its
-- pumpkin over (hopFrom): the moment owns that shot, and a first weigh-in stays quiet.
local function ownJoinWaits(podium: { PodiumPlace }): boolean
	if not ClientState.momentRunning() then
		return false
	end
	local handOver = _handOver
	local handed = handOver ~= nil and os.clock() - handOver.at <= HAND_OVER_KEEP_SECONDS
	for _, entry in newEntries(podium) do
		if entry.userId == localPlayer.UserId then
			return not handed
		end
	end
	return false
end
```
Current code (Podium:927-945):
```lua
-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: it hops onto its step from cframe.
-- False, and nothing is taken, while a ceremony runs (the re-fill takes it then) or when the shown
-- podium holds no entry of that player (pushed off meanwhile): WeighIn keeps its copy.
function Podium.hopFrom(userId: number, cframe: CFrame): boolean
	if Podium.inCeremony() then
		return false
	end
	local listed = false
	for _, entry in ClientState.contest().podium do
		listed = listed or (entry.userId == userId and keyOf(entry) ~= nil)
	end
	if not listed then
		return false
	end
	_handOver = { userId = userId, cframe = cframe, at = os.clock() }
	_diffDueAt = os.clock()
	tryDiff()
	return true
end
```
Current code (WeighIn:559-571):
```lua
-- PodiumHopAtSeconds (2.4 s): a top-three pumpkin hops from the scale onto its podium step (Podium
-- arcs it from the copy's pose; PodiumHop plays on landing). While a ceremony runs it waits for the
-- podium's re-fill instead (A3), and nothing goes when the podium does not take it.
local function hop(run: Run)
	local rank = contestRank(run.weigh)
	local copy = run.copy
	if run.hopped or copy == nil or rank < 1 or rank > PODIUM_PLACES or Podium.inCeremony() then
		return
	end
	if Podium.hopFrom(localPlayer.UserId, copy:GetPivot()) then
		handOver(run, rank)
	end
end
```
Replacement code (Podium, replaces 627-641, paste as-is):
```lua
-- This player's own new entry waits while their weigh-in moment runs, and through the moment lock
-- after it (a full weigh-in queued behind it starts inside the lock and hops its own pumpkin), unless
-- WeighIn handed its pumpkin over (hopFrom): the moment owns that shot, and a first weigh-in stays
-- quiet.
local function ownJoinWaits(podium: { PodiumPlace }): boolean
	if not ClientState.busy() then
		return false
	end
	local handOver = _handOver
	local handed = handOver ~= nil and os.clock() - handOver.at <= HAND_OVER_KEEP_SECONDS
	for _, entry in newEntries(podium) do
		if entry.userId == localPlayer.UserId then
			return not handed
		end
	end
	return false
end
```
Replacement code (Podium, replaces 927-945, paste as-is):
```lua
-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: it hops onto its step from cframe.
-- False, and nothing is taken, while a ceremony runs (the re-fill takes it then), when the shown
-- podium holds no entry of that player at this weigh's lbs (pushed off, or raised by a later weigh
-- meanwhile), or when that entry stands on its step already (it popped on between two queued
-- moments): WeighIn keeps its copy. lbs is the weigh's own weight; without it any entry of the player
-- counts.
function Podium.hopFrom(userId: number, cframe: CFrame, lbs: number?): boolean
	if Podium.inCeremony() then
		return false
	end
	local wanted: string? = nil
	for _, entry in ClientState.contest().podium do
		if entry.userId == userId and (lbs == nil or entry.lbs == lbs) then
			wanted = keyOf(entry)
		end
	end
	if wanted == nil then
		return false
	end
	for index = 1, PLACES do
		if keyOf(_shown[index]) == wanted then
			return false -- drawn already: there is nothing left to hop
		end
	end
	_handOver = { userId = userId, cframe = cframe, at = os.clock() }
	_diffDueAt = os.clock()
	tryDiff()
	return true
end
```
Replacement code (WeighIn, replaces 559-571, paste as-is):
```lua
-- PodiumHopAtSeconds (2.4 s): a top-three pumpkin hops from the scale onto its podium step (Podium
-- arcs it from the copy's pose; PodiumHop plays on landing). While a ceremony runs it waits for the
-- podium's re-fill instead (A3), and nothing goes when the podium does not take it.
local function hop(run: Run)
	local rank = contestRank(run.weigh)
	local copy = run.copy
	if run.hopped or copy == nil or rank < 1 or rank > PODIUM_PLACES or Podium.inCeremony() then
		return
	end
	if Podium.hopFrom(localPlayer.UserId, copy:GetPivot(), run.weigh.lbs) then
		handOver(run, rank)
	end
end
```
Notes:
- The lbs match is exact: the Harvest row's b, the show's Lbs, ContestEntry's b and Podium{N}Lbs all carry the same server `lbs` (GardenService:1321-1368).
- What this changes, by case:
  - In (a), A keeps its copy until its normal return, and B pops on after A's moment lock.
  - In (b), B's own moment arcs B onto its step.
  - The ceremony re-fill path (rehop → arrivalOf(entry, true) → own → WeighIn.onRender's hand-over) does not use hopFrom, so it is unchanged.
- B9's signature line could read `hopFrom(userId, cframe, lbs?)` (a documentation note, not a gate).
- Verify:
  - Drill (DevContestRoundSeconds 120): seed two ripe pumpkins in one round, s1 300 lbs with a mutation (a full moment, placing top 3) and s2 350 lbs. Harvest s1, then s2 within 1 s.
  - Expect MomentGui.WeighIn LastHop 0 for s1's moment, and PodiumPumpkinN never showing Lbs 300.
  - With s2 also full (a mutation), expect LastHop = s2's rank at s2 + 2.4 s, and a frame capture showing the arc from the scale.

#2 [MEDIUM]: A weigh-in in the last ~2.4 s before a weigh-off stands on the scale and on the podium at once through the ceremony
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:504-533 (drawNow)   (mirror: Podium.luau:506)
Expected:
- B9 says a new podium entry hides its scale show locally from the moment it takes its step.
- Podium's own header (19-21) and the part 1 ISSUE #1 fix say a pumpkin is never on the scale and on the podium at once.
Actual:
- A pumpkin weighed in the last ~2.4 s of a round is not yet drawn when the round closes, for two reasons:
  - On other clients its arrival is due at LandAt + 1.8 s, after T.
  - On the harvester's client, ownJoinWaits holds it for the moment.
- Podium.ceremony (897-899) therefore snaps the frozen standings with drawNow. drawNow dresses and places the display but never calls own(show).
- On every client the server's show (Show_<UserId>, which lives 6.6 s after the weigh; StageService:550-556) stays visible on the scale.
- On the harvester's client:
  - WeighIn's copy also stays on the scale until its cleanup (WeighIn.hop is refused while inCeremony).
  - Cleanup then un-hides the show, because it is not owned.
- The same gap shows a joiner's first draw a pumpkin on the scale that already stands on the podium.
Impact: Through the weigh-off's hops, confetti and winners line (0.0–5.6 s), the celebrated pumpkin is visible on its step and on the scale at once, for everyone near the stage. It happens on every boundary that follows a last-seconds weigh.
Fix: luau-scripter — drawNow owns the scale show of every player entry it draws. Once the show is owned, WeighIn.onRender's existing hand-over (WeighIn:797-800, owned show with the same Lbs) removes the harvester's copy.
Current code (Podium:504-533):
```lua
-- The standings at once, without motion: the first data (a joiner's view, a frozen podium too) and a
-- ceremony row that came before the last arrival was drawn.
local function drawNow(podium: { PodiumPlace }, roundEndsAt: number)
	local onPodium: { [number]: boolean } = {}
	for index = 1, PLACES do
		local entry = podium[index]
		local shown = if keyOf(entry) then entry else nil
		local display = _displays[index]
		_shown[index] = shown
		if display then
			display.move = nil
			if shown then
				dress(display, shown)
				put(display, seat(index), displayScale(shown.lbs))
				setFade(display, 0)
				if shown.userId == 0 then
					onPodium[shown.grower] = true
				end
			else
				setFade(display, 1)
			end
			setHooks(display, shown)
		end
		writePlate(index, shown)
	end
	for grower in _trolleys do
		fadeTrolley(grower, if onPodium[grower] then 1 else 0, false)
	end
	setShownRound(roundEndsAt)
end
```
Replacement code (complete function, paste as-is; showOf and own are defined above it, at 335 and 347):
```lua
-- The standings at once, without motion: the first data (a joiner's view, a frozen podium too) and a
-- ceremony row that came before the last arrival was drawn. A player's pumpkin drawn here leaves the
-- scale as a hop's would (its show is hidden here, and WeighIn hands its copy over), so a weigh in the
-- last seconds before a weigh-off never stands on the scale and the podium at once.
local function drawNow(podium: { PodiumPlace }, roundEndsAt: number)
	local onPodium: { [number]: boolean } = {}
	for index = 1, PLACES do
		local entry = podium[index]
		local shown = if keyOf(entry) then entry else nil
		local display = _displays[index]
		_shown[index] = shown
		if display then
			display.move = nil
			if shown then
				dress(display, shown)
				put(display, seat(index), displayScale(shown.lbs))
				setFade(display, 0)
				if shown.userId == 0 then
					onPodium[shown.grower] = true
				else
					local show = showOf(shown)
					if show then
						own(show)
					end
				end
			else
				setFade(display, 1)
			end
			setHooks(display, shown)
		end
		writePlate(index, shown)
	end
	for grower in _trolleys do
		fadeTrolley(grower, if onPodium[grower] then 1 else 0, false)
	end
	setShownRound(roundEndsAt)
end
```
Notes:
- showOf matches by Lbs, so a lighter weigh-in still on the scale (a different pumpkin of the same player) is never hidden.
- Weigh-ins inside the ceremony window are new-round entries and never reach drawNow. Their re-fill path is unchanged.
- Verify:
  - Drill (DevContestRoundSeconds 60): a top-3 harvest at ContestEndsAt − 1.0 s.
  - At T + 3 s on the Client, every part of Workspace.Runtime.ScaleShow.Show_<UserId> has LocalTransparencyModifier 1.
  - MomentGui.WeighIn LastHop equals the rank.
  - A capture shows the pumpkin only on its step.

#3 [MEDIUM]: WeighIn.startFull returns nothing after a moment that began and then failed, so WeighQueue queues the same weigh-in again
Location: StarterPlayer.StarterPlayerScripts.Client.WeighIn:711-737; the caller is Client.WeighQueue:68-72   (mirror: WeighIn.luau:721)
Expected: The split keeps Drop 1's defensive path. A full moment whose setup throws after `_run` is set ends at once, and the queue moves on. startFull's boolean means "started or consumed (true) / a run is going (false)".
Actual:
- The branch `if started then finish(started, true) return end` returns no value.
- WeighQueue's `if not WeighIn.startFull(weigh) then table.insert(_queue, 1, weigh) end` reads nil as false.
- finish(…, true) → done() has already run afterFull, so the failed weigh-in sits at the head of the queue.
- The next moment's end replays it: a second camera move, count and coin flight for an old harvest, with a destroyed copy. If the throw repeats, it replays after every moment.
- `return` with no value in a `: boolean` function is also a --!strict type error that the scripter's compile check does not catch.
Impact: An error path only (beginFull throwing after `_run = run`, inside Stall.close, Satchel.close or Hud.stepAside). When it happens, players see a stale weigh-in replay instead of Drop 1's clean recovery.
Fix: luau-scripter — return true in that branch.
Current code (WeighIn:718-722):
```lua
		local started = _run
		if started then
			finish(started, true)
			return
		end
```
Replacement code (complete function, paste as-is over 711-737):
```lua
function WeighIn.startFull(weigh: Weigh): boolean
	if _run ~= nil then
		return false
	end
	local ok, err = pcall(beginFull, weigh)
	if not ok then
		warn("WeighIn: the weigh-in could not start: " .. tostring(err))
		local started = _run
		if started then
			finish(started, true) -- its moment began and ended at once; done() moved the queue on
			return true -- consumed: WeighQueue must not queue this weigh again
		end
		-- It threw before the moment began: the copy (the claimed proxy or a fresh one) never
		-- flew, and the owner's show, hidden while its proxy stood in the plot, shows as it does
		-- for everyone. done() never runs for it, so the weigh-ins queued behind it start here.
		local copy = weigh.copy
		if copy then
			copy:Destroy()
		end
		local own = ownShow()
		if own then
			unhide(own, nil)
		end
		guarded("queue", _afterFull)
	end
	return true
end
```
Note: WeighIn is also part B's module; this edit and #1's one-line call change should go into the same WeighIn pass as part B's fixes.

#4 [LOW]: Podium.onRender allocates every frame (B13: no per-frame allocation on a phone)
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:1028-1030 and 1063; also 700 and 1181   (mirror: Podium.luau:1028)
Expected: The idle frame allocates nothing.   Actual: `table.clone(_leaving)` builds a new table every frame, even when no spare is moving. The lantern pulse also builds `Color3.fromHex(Tuning.PulseLightHex)` on every pulse frame.
Impact: Steady garbage on phones for the whole session. It is small, but it is the podium's only per-frame cost when nothing moves.
Fix: luau-scripter — walk `_leaving` backwards. Park removes only the display it parks, which is the current one. Cache the lit colour in one module constant.
Current code (Podium:1028-1030, 1063-1064, 700, 1181):
```lua
	for _, display in table.clone(_leaving) do
		stepDisplay(display, now)
	end
```
```lua
		local litColor = Color3.fromHex(Tuning.PulseLightHex)
		local color = litColor:Lerp(LANTERN_CORE, math.sin(alpha * math.pi))
```
```lua
	local litColor = Color3.fromHex(Tuning.PulseLightHex)
```
```lua
	light.Color = Color3.fromHex(Tuning.PulseLightHex)
```
Replacement code (paste as-is):
- (1) Add this line directly under `local LANTERN_CORE = ...` (Podium:116):
```lua
local LIT_COLOR = Color3.fromHex(Tuning.PulseLightHex) -- a lit lantern and the light under 1st (B12)
```
- (2) Replace updateLanterns (Podium:690-728, from its comment line down) with:
```lua
-- Writes the lanterns that changed. A lantern lighting settles to the lantern colour, and LanternLight
-- plucks once when the player stands within Sfx.LanternHearStuds; four to five is the call. quiet:
-- the first draw (no sound and no call).
local function updateLanterns(quiet: boolean)
	local target = lanternTarget()
	local previous = _lit
	if target == previous then
		return
	end
	_lit = target
	local plucked = false
	for index = 1, LANTERNS do
		local lantern = _lanterns[index]
		if lantern then
			local on = index <= target
			local wasOn = previous >= 0 and index <= previous
			if on and not wasOn then
				lantern.part.Material = Enum.Material.Neon
				if quiet then
					lantern.part.Color = LIT_COLOR
				else
					Fx.tween(lantern.part, "settle", { Color = LIT_COLOR })
					local hear = Balance.Sfx.LanternHearStuds
					if not plucked and ClientState.flatDistance(lantern.part.Position) <= hear then
						plucked = true
						Sfx.playAt("LanternLight", lantern.part, { rollOff = hear })
					end
				end
			elseif not on and (wasOn or previous < 0) then
				lantern.part.Material = lantern.material
				lantern.part.Color = lantern.color
			end
		end
	end
	if not quiet and previous == LANTERNS - 1 and target == LANTERNS and _ceremony == nil then
		startCall()
	end
end
```
- (3) Replace Podium.onRender (Podium:1021-1076) with:
```lua
-- Every frame: the display pumpkins' moves, the trolleys' fades, the bell, the pulses, and pending
-- standings coming due. Idle when nothing moves.
function Podium.onRender()
	local now = os.clock()
	for _, display in _displays do
		stepDisplay(display, now)
	end
	for index = #_leaving, 1, -1 do -- backwards: a spare that lands is parked out of the list
		stepDisplay(_leaving[index], now)
	end
	for _, trolley in _trolleys do
		if trolley.startAt > 0 then
			local alpha = math.clamp((now - trolley.startAt) / Tuning.GrowerSwapSeconds, 0, 1)
			local fade = trolley.from + (trolley.to - trolley.from) * alpha
			trolley.pumpkin.LocalTransparencyModifier = fade
			if alpha >= 1 then
				trolley.startAt = 0
			end
		end
	end
	local swingAt, bell = _bellSwingAt, _bell
	if swingAt and bell then
		local alpha = math.clamp((now - swingAt) / Tuning.BellSwingSeconds, 0, 1)
		local wave = math.sin(alpha * Tuning.BellSwings * 2 * math.pi)
		bell:PivotTo(_bellBase * CFrame.Angles(0, 0, Tuning.BellSwingDegrees * DEGREES * wave))
		if alpha >= 1 then
			_bellSwingAt = nil
			bell:PivotTo(_bellBase)
		end
	end
	local pulseAt, light = _pulseAt, _pulseLight
	if pulseAt and light then
		local alpha = math.clamp((now - pulseAt) / Tuning.PulseSeconds, 0, 1)
		light.Brightness = Tuning.PulseLightBrightness * math.sin(alpha * math.pi)
		if alpha >= 1 then
			_pulseAt = nil
			light.Brightness = 0
		end
	end
	local lanternAt = _lanternPulseAt
	if lanternAt then
		local alpha = math.clamp((now - lanternAt) / Tuning.PulseSeconds, 0, 1)
		local color = LIT_COLOR:Lerp(LANTERN_CORE, math.sin(alpha * math.pi))
		for index = 1, math.max(_lit, 0) do
			local lantern = _lanterns[index]
			if lantern then
				lantern.part.Color = color
			end
		end
		if alpha >= 1 then
			_lanternPulseAt = nil
		end
	end
	tryDiff()
end
```
- (4) In makePulseLight (Podium:1181), replace `light.Color = Color3.fromHex(Tuning.PulseLightHex)` with `light.Color = LIT_COLOR`.

#5 [LOW]: A podium line still waiting for its turn survives the host leaving for the player's gate
Location: StarterPlayer.StarterPlayerScripts.Client.FairLife:262-282 (request), 354-373 (greetAt), 385-404 (comeBackStroll)   (mirror: FairLife.luau:275)
Expected: A5 says that on a client where the host greets or strolls at that player's gate, she skips HostCall and HostWinners.
Actual:
- toPodium's or namesBeat's priority line can be pending (blocked by the 6 s line gap) when greetAt or comeBackStroll takes her to the gate.
- The pending priority line is kept, so the greet's own line (`FairLife.say`, non-priority) is dropped by request's guard (275-277).
- The waiting HostCall or HostWinners is then said at the gate once the gap clears.
Impact: A welcome, welcome-back or come-back line can be lost, and the weigh-off line is said at the gate. This needs a greet within the gap after a podium line, so it is rare.
Fix: luau-scripter — add a small helper under FairLife.sayPriority, and call it in greetAt and comeBackStroll. homeFromPodium is left alone: a winners line that waited past the clear is still worth saying.
Current code (FairLife:290-293, then 359-361 in greetAt and 390-392 in comeBackStroll):
```lua
-- A priority line (HostCall, HostWinners): it waits out the line gap instead of being dropped.
function FairLife.sayPriority(role: string, key: string, values: ClientState.Values?)
	request(role, key, values, nil, true)
end
```
```lua
	_greeting = true
	_atPodium = false
	_greetToken += 1
```
```lua
	_greeting = true
	_atPodium = false
	local start = poseOn(host, mark)
```
Replacement code (paste as-is):
- Insert this directly after FairLife.sayPriority's `end`:
```lua

-- The host leaves for this player's gate (a greet or the come-back stroll), so she skips the podium's
-- lines (architecture-v2-drop2 A5): a HostCall or HostWinners still waiting for its turn is dropped,
-- never said at the gate, and never holds back the gate's own line.
local function dropPriorityLine(npc: Npc)
	local line = npc.pending
	if line and line.priority then
		npc.pending = nil
	end
end
```
- Then replace greetAt and comeBackStroll in full:
```lua
function FairLife.greetAt(mark: BasePart?, key: string)
	local host = _host
	if host == nil or mark == nil or _greeting then
		return
	end
	_greeting = true
	_atPodium = false
	dropPriorityLine(host)
	_greetToken += 1
	local token = _greetToken
	host.fade = nil -- a walk still fading (home or to the podium) never ends here
	host.model:PivotTo(poseOn(host, mark))
	setVisible(host, 0)
	play(host, "Wave")
	FairLife.say(ROLE_HOST, key)
	task.delay(Npc.GreetHoldSeconds, function()
		if _greetToken == token then
			FairLife.endGreet()
		end
	end)
end
```
```lua
function FairLife.comeBackStroll(mark: BasePart?)
	local host = _host
	if host == nil or mark == nil or _greeting then
		return
	end
	_greeting = true
	_atPodium = false
	dropPriorityLine(host)
	local start = poseOn(host, mark)
	setVisible(host, 1)
	host.model:PivotTo(start)
	fadeTo(host, 0, nil)
	host.stroll =
		{ from = start, to = start * CFrame.new(0, 0, -STROLL_STUDS), startAt = os.clock() }
	play(host, "Point")
	FairLife.say(ROLE_HOST, "HostComeBack")
	task.delay(Npc.StrollSeconds, function()
		_greeting = false
		sendHome(host)
	end)
end
```

#6 [LOW]: Podium.lanternsLit is exported and has no caller
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:968-971   (mirror: Podium.luau:969)
Expected: No dead API. B9 does not list it, and Hud draws its pips from ContestRound.lanternsLit (Hud:550-561).   Actual: There is no caller in the place or in the repo's drills and tools.
Impact: None at run time. It suggests the pips follow the podium, which they do not.
Fix: luau-scripter — delete these four lines and the blank line after them:
```lua
-- How many lanterns the podium shows lit (the round marker's pips follow them).
function Podium.lanternsLit(): number
	return math.max(_lit, 0)
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385 (byte-identical, djb2 2016259987).
  - The only purchase-finished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:386).
  - None of part A's modules touches purchases.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading; weigh-off prizes are deterministic server coins by weight.
- Free text between players: none. There are 0 TextBoxes in StarterGui, ReplicatedStorage, Workspace, ServerStorage and StarterPlayer (Edit read).
  - DisplayNames come only from `Players:GetPlayerByUserId(userId).DisplayName` (Podium.nameOf, 197-204).
  - They appear only inside fixed templates: PlateGui.NameLabel, the Content.Lines HostWinners template, and the snapshot for the card's mini podium.
  - Grower and NPC names come from Content.FairGrowers and Content.Names.
  - Rows 25–28 carry numbers only. Notify still accepts a string only on Shout* rows (Notify:279-284).
  - Nothing shows a countdown number: the podium shows lanterns, and the plates show weights.
- Client-supplied amount/reward/position/outcome: none.
  - The 8 FireServer sites are unchanged (ActionBubble 358/364/370/376/382, Satchel 147/669, Stall 251). None is in part A's modules.
  - remote-audit counts handlers 7 and callers 8.
  - The client sends nothing new.

VERIFIED CORRECT:
- Security:
  - No remote, handler or FireServer site is in the diff. git diff 6ab59b9 0e9a443 shows ServerScriptService and ContestRound byte-identical.
  - All 11 server scripts in Studio hash equal to the manifest (Main 2018097507, GardenService 1196708099, ContestService 2922100486, StageService 1657245715, PlayerData 3077572947, PlayerSchema 4190857593, MonetizationService 2016259987, ShopService 784110909, RateLimiter 2139290368, ShopSecrets 3512674738, Analytics 213555125).
  - B1: no server code writes a CFrame of the bell, a lantern, the podium copies or an NPC. Server PivotTo calls are only slot pumpkins (GardenService:693, 1608), the arrival (1454) and the scale-show flight (StageService:498, 501).
- Data: the client saves nothing. All new client state is session-only: the rail pops, `_owned`, the spares and the snapshot.
- Memory and lifecycle:
  - Podium's only connection is the section handler (1243).
  - Ceremony beats are token-guarded task.delays (738-748, alive()).
  - Spares are pooled and parked unparented (310-330), and `_owned` is pruned each second (1081-1085).
  - `_handOver` expires after 2 s (1086-1089), and `_snapshot` is replaced per ceremony.
  - Display pumpkins are inert (Anchored, CanCollide, CanTouch and CanQuery false, 235-239) and client-local (ClientFx.Podium). PumpkinPreview has 6 parts, so 3 displays = 18 parts, plus the PulseLight = 19.
  - ClientState's batch is a self-disconnecting Heartbeat:Once (756), and it clears its flag first.
  - FairLife adds no per-round connection. PlotSigns' `_pictureHome` is bounded at 36 rail Pictures.
- Splits, compared line by line with 6ab59b9:
  - WeighQueue against the old WeighIn:
    - harvest (WeighQueue:195-262 = WeighIn:728-792, plus rank from ContestEntry);
    - afterFull (77-87 = 278-288, identical);
    - QueueMax (251-256);
    - playQuick (140-184 = 665-717). noteQuick and hideOwnShow carry the old hook and hide lines. The "Quick" named holder replaces the boolean plus releaseIfIdle with equal behaviour: overlapping quick moments shared one boolean before and share one holder now.
    - the quick-copy flight (265-286 = 801-817).
  - Stamp medal: ranks 1-3, never on a first weigh-in (93-112).
  - Width rule: max(150, 60+w) / max(186, 94+w), 48 tall, from 0.6 (decision 14 #4).
  - PlotSigns against the old PatchView:
    - placeRing (62-87 = 133-158; MIN_SCALE renamed MIN_RING_WIDTH, same 0.02);
    - setInvite and setGlow (= 378-443);
    - render (= renderPlots 446-464);
    - unbind (= bind's 548-554);
    - slotUnlocked (= 654-672).
  - Handlers stay on Data, Coins, Patch and Unlocked in the same relative order. PatchView calls PlotSigns.unbind (476), PlotSigns.render (632) and placeRing (240).
  - Notify routes SlotUnlocked and the ExtraSlot PassActive to PlotSigns.slotUnlocked (234, 254).
  - So invites, the unlock beat and the ripe ring keep Drop 1's behaviour. This agrees with report 53's 75/75 parity. The only regression is #3's error path.
- Routing (review 50 rules 1–3):
  - Rows 26/27/28 go straight to Podium.ceremony, ContestCard and Hud.weighOffPulse. They also call Satchel.noteRosette when a ≥ 1 (Notify:214-224). They never go to FACTS, which gained only ContestEntry (47-56).
  - ContestCard ties 27/28 to the latest 26 within 3 s (452-493), and the mini podium checks snapshot.endsAt == result.endsAt (262-263).
  - Podium.ceremony sets `_ceremony` synchronously, so a ContestEntry that follows row 26 in the same frame takes its tag from that entry, and its hop is deferred (inCeremony, 949-951).
  - The server publishes the frozen podium before FireAllClients (ContestService:309-313), so the fresh readContest at the row matches (868-871).
  - onNotify's validation is unchanged (260-292).
- ClientState:
  - Section Contest (player ContestEntryLbs and ContestPlace; shared Contest* and PodiumRoundEndsAt; prefix Podium) and section Ribbons (the four counts) are in place. Heaviest picks up HeaviestCrop and HeaviestMutation.
  - contest() is one frozen batch read on the next Heartbeat after any change (751-761, rule 5). readContest is fresh. frozen = PodiumRoundEndsAt ~= ContestEndsAt (723, rule 6 and decision 16).
  - ribbons() is nil until ContestEntered exists (737-747). GardenService sets the four counts together, with Entered last (814-817).
  - The init read (776) plus attribute-driven batches mean there is no stale snapshot across a join, a real rejoin or a DevHooks rejoin (clear and onJoin re-write the attributes).
  - waterGain comes from WaterGainLbs (608).
- Podium:
  - Frozen test: tryDiff, lanternTarget, rehop and onContest all read contest.frozen.
  - Standings diff:
    - Keys are "u<id>:<lbs>" and "g<n>" (160-169).
    - An entry that stays keeps its step; one that moves slides with settle; a gone one leaves on a spare (537-589).
    - Another player's new entry arcs from its show at LandAt + 1.8 s, capped at 2.4 s (613-625), and own() hides that show (432-459).
  - Grower fade-swap (decision 10): pop on the step plus the trolley ShowPumpkin fading over GrowerSwapSeconds, and the reverse (394-406, 463-500).
  - ownsShow is used by WeighIn's unhide and hand-over. snapshot and viewMark are in place.
  - Ceremony timeline against A5:
    - Hops at 0.4/0.9/1.4 by place; 1st ×1.15 with Claps, cheer and the PulseLight.
    - Confetti 10/12/18 = 40 (B13).
    - HostWinners at 1.6, as a priority line with names snapshotted at the row.
    - Clear at 6.0, 3rd first, 0.15 s apart; the host goes home.
    - Re-fill at 6.6/7.0/7.4, which waits for the server's unfreeze; lantern 1 at 7.0; phase "" at 8.0.
  - The call: a 4→5 transition outside a ceremony (725-727). The bell swings ±16° ×3 over 1.2 s about its pivot. In Edit the Bell is a union with PivotOffset (0,1,0), its top. WeighOffBell plays at 250 studs rolloff, and the call runs FairLife.toPodium("HostCall").
  - A joiner mid-ceremony: an immediate draw, phase Ceremony, 5 lanterns lit quietly, the host at the podium, and no hops. At the unfreeze the host goes home (1104-1127).
  - Rule 7: PlateNameAway when the UserId has no Player (197-204).
  - Lanterns are lit Neon #ffc46b; dark restores the authored SmoothPlastic #5b4a3a (Edit). LanternLight plays within 30 studs, once per update. The PulseLight is a client Part with a PointLight (range 12, brightness 2 × sin, 0.6 s, no shadows).
  - Plates: the grower name width is 0.53, from the hat's left edge (Edit: NameLabel X 0.285 + 0.69; SunHat right-anchored at 0.975, width 0.15). TextTruncate is AtEnd.
- FairLife:
  - Fairgoer1-3 take Content.FairGrowers names from GrowerIndex (Viewer, NameDisplayStuds). Fairgoer4 stays unnamed.
  - toPodium is refused while greeting or strolling. homeFromPodium is a no-op unless she is at the podium, so a refused call never strands her.
  - The host is never stranded at the podium. Every path that sends her there (the call; a first draw at 5 lanterns) has a matching path home: the clear, a quiet boundary (newRound and hadRound), or a joiner's unfreeze.
  - Priority lines wait out the gap. tryLine checks the gap before the PriorityWaitSeconds deadline, so a priority line always speaks.
  - Head rule #22: WorldToScreenPoint against the HUD row. HudGui IgnoreGuiInset is false (Edit), so both use the inset-relative space. It waits up to 4 s and is skipped during a moment.
  - Idle phase #14: retried each second until Length > 0.
  - Lines come only from Content.Lines and Content.Messages.
- PlotSigns rail pop:
  - Only the owner's patch (ClientState.patch().model).
  - Only when the camera is within RailInViewStuds and WorldToViewportPoint says on screen (304-320).
  - The Picture's Y grows from 0 to its built size, so the Items list does not reflow (decision 14 #5). Edit shows Items.{Ribbon,First,Second,Third}.{Hook,Picture,CountLabel,PopScale} on all six RailFront/RailBack faces.
  - The server writes only the item Visible, the Picture Image and the CountLabel Text (GardenService:842-878), so the client's hidden state holds until the pop.
  - Pending pops are per session; the session's first counts are the baseline.
- FairClient:
  - The init order equals B10 exactly (20 modules, Notify last).
  - Render steps add WeighQueue (before WeighIn) and Podium. Second steps add PlotSigns, Podium and ContestCard.
  - SHARED_NAMES gains ContestRound and CLIENT_FX_FOLDERS gains Podium.
  - Inits and steps are pcall-isolated per module, as Drop 1 is.
- Config:
  - 34 new Balance keys: B12's 33 client keys plus decision 17's Contest.GrowerSwapSeconds. Each has a reader (grep: Podium 22, PlotSigns 2, ContestCard 4, Hud 2, WeighIn 4, FairLife 2, plus Sfx.LanternHearStuds in Podium).
  - Content: Copy 93 (PlateNameAway "A grower"), Lines 10, Text 18, Messages 28, FairGrowers 3, ContestRibbons 4. The FairGrowers comment follows decision 14 #6.
  - No player-facing words outside Content, apart from the medal digit (handoff section 0).
- Conventions:
  - --!strict on line 1 of all 7 in-scope scripts.
  - task.* only; no wait(, spawn(, delay(, loadstring, TODO or two-argument Instance.new.
  - Named module constants for handoff values; descriptive instance names.
- Not confirmed (runtime; for roblox-playtester or the drills):
  - #1 and #2: the drill steps are written under each issue.
  - #3: needs a forced throw in beginFull. Proved by reading.
  - Studio "Local Server" players have negative UserIds. ClientState.readContest's wholeOrZero (693-695, 710) reads them as 0, so player entries draw as empty places there. Two-player podium paths (another player's arc from the scale, slides) need Team Test or real accounts, not a local multi-client test. Live UserIds are positive.
  - Clock skew: lanterns compare os.time()-based bounds with GetServerTimeNow. Only a server where GetServerTimeNow lags os.time() by more than 1 s would relight all 5 lanterns between 7 and 8 s of a ceremony. On a live server, check with `return os.time() - workspace:GetServerTimeNow()` (Server datamodel).
  - The ClientFx part count with spares in flight: each sendOff spare adds 6 parts for 0.3–0.6 s, beyond B13's line. Test 7 measures the 90-part cap during a hop and a ceremony.
  - The rail pop at grant time with the rail on screen: the server shows the item and the client hides it in the same frame's deferred flush. A capture would show any one-frame flicker.
  - The host would stay at the podium past a ceremony only if a frozen podium's row 26 were ignored as stale. The server's send order rules that out (ContestService:309-313). A drill log of Podium CeremonyPhase across a boundary confirms it.
  - FairLife #22 deferral and #14 phase in play; the scripter proved these by reading too.
  - The bell's swing reads side to side from the plaza: about its pivot's Z axis, along the 18-stud beam. Confirm on the before/after board.

WAITING ON AIDEN:
- None:
  - No schema, product, price, pass or questionnaire change.
  - The hopFrom signature note is architecture documentation for the Game Master.
  - Nothing suggests the live v99 game is exploitable, and the Drop 2 build is not published.

FIX ORDER:
1. Podium #2, #1 (hopFrom and ownJoinWaits), #4 and #6, in one Podium pass. They are independent hunks; my scratch application of all of them is lint-clean.
2. WeighIn #1's call change and #3, in one WeighIn pass. Merge these with part B's WeighIn fixes; #1's WeighIn line needs Podium's optional lbs parameter, which is safe either way.
3. FairLife #5, independent.
4. Then the mirror, mirror-gate, and a FOCUSED re-review of Podium (drawNow, hopFrom, ownJoinWaits, onRender, updateLanterns), WeighIn (hop, startFull) and FairLife (greetAt, comeBackStroll).
5. Then the #1 and #2 drills.

VERDICT: NEEDS FIXES