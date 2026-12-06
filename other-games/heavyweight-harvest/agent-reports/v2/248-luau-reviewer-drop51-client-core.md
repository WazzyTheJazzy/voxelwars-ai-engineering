=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 wave 3 review, the core client (fast build; Aiden: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/248-luau-reviewer-drop51-client-core.md (not written by this run: the harness forbids report files, so the Game Master files this hand-back verbatim)
Architecture: rulings reports/v2/239b-roblox-architect-drop51-rulings.md, then delta reports/v2/239-roblox-architect-drop51-delta.md, then handoff reports/v2/243b-experience-handoff-drop51.md, then architecture-v2-drop5.md (GM decisions 1-89)
Task: review luau-scripter 246 (the core client plus 239b's server rows and review 244's fixes) at mirror 8fcc4c1, diffed against 7439f75
Scope: MEDIUM. 4 scripts read in full: TractorPull 1149, KiteHill 857, FairPlay 2273 and TractorPullService 832 (5,111 lines). 11 more read hunk by hunk, with every function a hunk touches read in full: FairCard, ActionBubble, ClientState, Sfx, Regatta (246's three 234b #10 hunks), FairClient (boot and step tables), Balance, Content, FairRules (the pull and kite rules, configProblems' tail), DucklingService and FairCardService. 18 integration points checked. Out of scope: 247's extras (review 249), Season (review 245's exact edits, installed by the GM), and 240's server code outside 246's hunks (review 244).
Completeness: every in-scope script was read to its last line, or hunk by hunk as above. Before the play session began, Studio's Source of all 21 scripts this review relied on equalled the 8fcc4c1 mirror by bytes and djb2 (execute_luau, Edit; 71 scripts), so mirror line numbers are Source lines. Examples: TractorPull 41,685/2822137075, KiteHill 29,648/2629150564, FairPlay 80,606/2803469922, TractorPullService 29,028/3808608564, FairCard 43,667/2040874406, ActionBubble 70,459/2895731347, ClientState 54,329/726468874, Regatta 60,485/2776903099, Sfx 8,369/24411614, FairClient 21,358/1533033922, Balance 58,935/3455765214, Content 126,444/501532535, FairRules 52,355/938399609.
Play session: a play session (Client and Server) was running at the end of this review per get_studio_state. I did not start it and touched nothing. Every Edit read above was taken before it began; two later script_read checks read the Client copy and matched the mirror.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: Pull 3's end never reaches the client: its full pull plays no moment, and its feet can read "49 ft" (246 #2, wider than reported)
Location: ServerScriptService.Services.TractorPullService:400-453 (finishRun, advance), :88-89 (type Round), :601-604 (begin's literal); StarterPlayer.StarterPlayerScripts.Client.TractorPull:860-862 (drawLanes, the carried branch). The moment it misses is TractorPull:751-763 (ownMoments).   (mirror: src-mirror/ServerScriptService/Services/TractorPullService.luau:400; src-mirror/StarterPlayer/StarterPlayerScripts/Client/TractorPull.luau:751 and :860)
Expected: 239 6.6 and handoff 243b section 7. Every full pull plays its moment: the sled under the bunting, Ribbon, Confetti at the cord, the card's bump. The panel reads the pull's feet ("50 ft") until the result card.
Actual: the server clears pull 3's state before the client can see it.
- For pull 3, finishRun sets PullFt to the final feet, then calls finishRound in the same call: record, endRound, closeRound, then clearRoundAttributes. That sets every Pull* attribute to nil in the same server step.
- step()'s 5-Hz publish runs after advance, and the round has already left _byPlayer.
- So the client's last sample of pull 3 is up to 0.2 s old. Next, ClientState.pull() reads lane 0, occupant() returns nil, and onRender stops calling ownMoments (pull.lane ~= state.lane).
- ownMoments' full test reads the server's PullFt (`pull.ft >= Pull.FullPullFt and pull.needleAt >= copy.pullAt`). For pull 3 the client never sees 50, so Ribbon, Confetti and the bump never play for the three-pumpkin pull, the round's climax. Pulls 1 and 2 do play it, because their reset keeps PullFt (246's chunk 3).
- The lane-freed branch then freezes copy.shown at the carried feet. PullFt samples are floored to tenths and the feet offset is still easing, so FeetLabel can floor to "49 ft" for Fair.ResultAfterSeconds (3 s) until the card.
Impact: every round of three full pulls ends its best pull with no celebration, and often with "49 ft" on the panel. The card's mark and every grant are right.
Fix: luau-scripter. Install all six edits below in one non-yielding chunk, with the bases asserted at the bytes and djb2 given here. Both scripts are new modules that do nothing on a dark server.
- Server (five edits): finish the round one tick (Fair.TickSeconds) after pull 3's final PullFt and needle go out. The client then sees that pull end with the lane still intact, and the moment plays from the server's PullFt of 50.
- Client (one edit): show a full pull's 50 ft at once instead of easing the last tenths.
- Side effects: row 34 arrives one tick (0.1 s) later. The backup release still counts from the pull's end (endedAt). A Fair_Leave, respawn, leave or fair close inside that tick ends the round with no result, exactly as one 0.1 s before the end does today.
Current code (1 of 6, TractorPullService:88-89):
```lua
	full: { [number]: boolean }, -- whether each finished pull was a full pull, by load
}
```
Replacement code (1 of 6):
```lua
	full: { [number]: boolean }, -- whether each finished pull was a full pull, by load
	finishedAt: number?, -- review 248 #1: pull 3's end; the round finishes on the next tick
}
```
Current code (2 of 6, TractorPullService:601-604, begin):
```lua
		feet = {},
		full = {},
	}
	_rounds[lane] = round
```
Replacement code (2 of 6):
```lua
		feet = {},
		full = {},
		finishedAt = nil,
	}
	_rounds[lane] = round
```
Current code (3 of 6, TractorPullService:400-414, finishRun's head):
```lua
-- The run's pull is over: its feet and full pull are kept and PullFt shows its final feet; then
-- the next pull waits its reset, or the round ends.
local function finishRun(round: Round)
	local run = round.run
	if run == nil then
		return
	end
	local endedAt = round.startsAt + run.step * Pull.StepSeconds
	round.feet[round.load] = run.state.ft
	round.full[round.load] = run.state.full
	setAttr(round.player, Attr.PullFt, tenths(run.state.ft))
	if round.load >= Pull.Pulls then
		finishRound(round, endedAt)
		return
	end
```
Replacement code (3 of 6):
```lua
-- The run's pull is over: its feet and full pull are kept and PullFt shows its final feet; then
-- the next pull waits its reset, or after pull 3 the round finishes on the next tick (review 248
-- #1: closeRound clears every Pull* attribute, so pull 3's final feet and needle go out a tick
-- before it and the client sees that pull end, its full pull's moment and its feet included).
local function finishRun(round: Round)
	local run = round.run
	if run == nil then
		return
	end
	local endedAt = round.startsAt + run.step * Pull.StepSeconds
	round.feet[round.load] = run.state.ft
	round.full[round.load] = run.state.full
	setAttr(round.player, Attr.PullFt, tenths(run.state.ft))
	if round.load >= Pull.Pulls then
		publishNeedle(round)
		round.finishedAt = endedAt
		return
	end
```
Current code (4 of 6, TractorPullService:422-429, advance's head):
```lua
-- The round to server time now: a waiting pull starts once its GO passes, a running one steps to
-- now on its grid, and each pull that is over is finished (a late tick finishes several).
local function advance(round: Round, now: number)
	for _ = 1, Pull.Pulls + 1 do
		if _byPlayer[round.player] ~= round then
			return -- the round has ended
		end
		if round.run == nil then
```
Replacement code (4 of 6):
```lua
-- The round to server time now: a waiting pull starts once its GO passes, a running one steps to
-- now on its grid, and each pull that is over is finished (a late tick finishes several); a round
-- whose pull 3 is over finishes on the tick after that pull's final feet went out (review 248 #1).
local function advance(round: Round, now: number)
	for _ = 1, Pull.Pulls + 1 do
		if _byPlayer[round.player] ~= round then
			return -- the round has ended
		end
		local finishedAt = round.finishedAt
		if finishedAt then
			finishRound(round, finishedAt)
			return
		end
		if round.run == nil then
```
Current code (5 of 6, TractorPullService:448-453, advance's tail):
```lua
		if not FairRules.pullOver(run) then
			return
		end
		finishRun(round)
	end
end
```
Replacement code (5 of 6):
```lua
		if not FairRules.pullOver(run) then
			return
		end
		finishRun(round)
		if round.finishedAt then
			return -- pull 3 is over: the round finishes on the next tick
		end
	end
end
```
Current code (6 of 6, TractorPull:860-862, the carried branch of drawLanes):
```lua
						state.offset *= keep
						state.feetOffset *= keep
						state.needle = math.clamp(needle + state.offset, 0, MAX_SHARE)
```
Replacement code (6 of 6):
```lua
						state.offset *= keep
						state.feetOffset *= keep
						if sample.ft >= Pull.FullPullFt then
							state.feetOffset = 0 -- review 248 #1: a full pull's 50 ft show at once
						end
						state.needle = math.clamp(needle + state.offset, 0, MAX_SHARE)
```
Predicted results (indentation is tabs). I applied the six edits to scratch copies, and StyLua 2.5.2 --check and Selene 0.29.0 (roblox std) are clean on both.
- TractorPullService: 29,028 B djb2 3808608564 becomes 29,711 B djb2 2646223188 (832 to 846 lines).
- TractorPull: 41,685 B djb2 2822137075 becomes 41,817 B djb2 604103375 (1149 to 1152 lines).
- The exact predicted texts are in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\rev248\src\ (TractorPullService.luau, TractorPull.luau).
Verification (play): run a round of three full pulls (the walkthrough's rhythm). Expect Ribbon three times, and FeetLabel reading "50 ft" from pull 3's end until the card. Row 34 should arrive within 0.2 s of pull 3's end. Then re-run D20.4, D20.5 and D20.10.

#2 [LOW]: A lane another round takes back leaves the rider pinned in mid-air at the last pose
Location: StarterPlayer.StarterPlayerScripts.Client.FairPlay:1117-1137 (renderPin), :209 (Mode.lastPose), :1587 (beginRound) and the header at :72-74.   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairPlay.luau:1117)
Expected: 239 4.3 and 234b #10. The result card holds until Done, Again or Fair.ResultTimeoutSeconds, with the rider on the game's own piece. 246 keeps the pull's copy and the regatta's boat drawn, and keeps posing on them, while the card shows.
Actual: when the game stops posing while a result is pending, renderPin pins the rider to mode.lastPose. Both games keep posing while their piece stands, so this fallback is reached only when the piece is taken away:
- The regatta: a new race fills the kept lane. In Regatta drawBoats, kept becomes 0 on `live and filled(race.lanes[kept])`, and racers fill empty lanes at every gathering. The rider then hovers over the water at the course's end with no boat.
- The pull: another player's round takes the freed lane, and TractorPull rebuilds that lane's copy for its new rider. The rider then hangs at the 50-ft mark while the new tractor drives through it (client-local and non-colliding).
- Either way it lasts until Done, Again or the 10-s timeout.
Impact: cosmetic and transient, but live. FairPlay and Regatta run on live servers, and the regatta case needs only a new race gathering inside a result card's 10 s.
Fix: luau-scripter. Drop the last-pose fallback, so that once the game gives no pose the rider is released onto its exit (the regatta's dock exit, the pull's Lane<k>Exit). There are four exact edits. They may ride with #1's chunk or wait for FairPlay's next touch, since FairPlay is a live module.
Current code (1 of 4, FairPlay:72-74, the header):
```lua
-- - Review 234b #10 and 238: while the result card shows, the rider stays where the game last
--   posed it, whatever the game's pose does, until Done, Again or Fair.ResultTimeoutSeconds. Again
--   releases the rider onto the game's exit first and asks for the next round only
```
Replacement code (1 of 4):
```lua
-- - Review 234b #10 and 238: the result card holds until Done, Again or Fair.ResultTimeoutSeconds,
--   and the rider stays on the seat its game still poses (the pull's copy and the regatta's boat
--   stay drawn while it shows); once the game poses nothing the rider is released onto its exit
--   (review 248 #2: a lane another round took back leaves no seat to hold). Again releases the
--   rider onto the game's exit first and asks for the next round only
```
Current code (2 of 4, FairPlay:209; delete this whole line, its newline included):
```lua
	lastPose: CFrame?, -- Drop 5.1 (234b #10): the game's last pose, held while the result shows
```
Replacement code (2 of 4): nothing (the line goes).
Current code (3 of 4, FairPlay:1117-1137):
```lua
-- The pin each frame: the game's pose; Drop 5.1 (234b #10), while the result card shows, the last
-- pose when the game gives none; after Again (review 244), nothing until the next round begins.
local function renderPin(mode: Mode)
	if mode.againAt > 0 then
		if mode.pinned then
			release(mode)
		end
		return
	end
	local pose = ask(mode.game, "pose", mode.game.handlers.pose)
	local last = mode.lastPose
	if typeof(pose) == "CFrame" then
		mode.pinned = true
		mode.lastPose = pose
		pin(pose)
	elseif mode.pinned and mode.result ~= nil and last then
		pin(last)
	elseif mode.pinned then
		release(mode)
	end
end
```
Replacement code (3 of 4):
```lua
-- The pin each frame: the game's pose (Drop 5.1, 234b #10: the pull and the regatta keep posing
-- the rider on its own copy or boat while the result card shows), released onto the game's exit
-- once the game gives none (review 248 #2); after Again (review 244), nothing until the next round
-- begins.
local function renderPin(mode: Mode)
	if mode.againAt > 0 then
		if mode.pinned then
			release(mode)
		end
		return
	end
	local pose = ask(mode.game, "pose", mode.game.handlers.pose)
	if typeof(pose) == "CFrame" then
		mode.pinned = true
		pin(pose)
	elseif mode.pinned then
		release(mode)
	end
end
```
Current code (4 of 4, FairPlay:1587, beginRound):
```lua
	mode.againReadyAt, mode.cueLeft, mode.lastPose = 0, false, nil
```
Replacement code (4 of 4):
```lua
	mode.againReadyAt, mode.cueLeft = 0, false
```
Predicted FairPlay: 80,606 B djb2 2803469922 becomes 80,664 B djb2 4110393447 (2273 to 2272 lines). StyLua and Selene are clean on the scratch copy (scratchpad\rev248\src\FairPlay.luau, same folder as #1's).
Verification (play): finish a regatta and, with the card still up, start a gathering (DevHooks Race Ghost) so racers fill the kept lane. The rider should be released onto the dock exit, never left over the water. Do the same with a second player starting on the freed pull lane.

SCRIPTER 246 ISSUES, JUDGED:
- #1 [MEDIUM] D20.11 at 88 % under +200 ± 80 ms: I CONCUR with the GM. Keep RemoteCooldowns.Fair_Input at 0.08 for 5.1.
  - It is a shared live row that also caps the live regatta's strokes. Lowering it widens every live player's input budget for a display metric.
  - The judge is unaffected: full pulls are 60 of 60 at that jitter.
  - The independent per-packet jitter model overstates bunching on Roblox's ordered, reliable remote channel.
  - The limiter is the whole shortfall: 96.2 % without drops. A send 0.1 s after the last one lands under 0.08 s about 38 % of the time under that model.
  - Condition: D20.11 as written will FAIL in W4 under its own model. Before the drill runs, the GM must record a re-baselined threshold as a decision, for example at least 95 % at +200 ms ± 40 ms and at least 85 % at ± 80 ms.
  - An optional, dark-only lever for the architect: Fair.InputGapSeconds 0.1 to 0.15, read only by FairPlay's Pedal and Slider sends (strokes keep press()'s own gap). It cuts the 38 % to about 16 %, and needs 246's closed-loop simulation re-run first.
- #2 [LOW] the 49 ft after pull 3: SUPERSEDED by this review's #1 (MEDIUM). The same cause also loses pull 3's full-pull moment.
- #3 [LOW] ClientState leaves out the 5-Hz values: AGREE.
  - PullFt, PullNeedle, PullNeedleAt and KiteFt have readers that sample them every frame, and ClientState only watches the local player's AttributeChanged.
  - Mapped to section Fair, each 5-Hz change would re-run FairCard.onCard (renderPanel plus a re-armed PunchSyncSeconds delay), GoalPicker.evaluate, RibbonsPage.render, PlotSigns.onPennants, FairPlay.onRound and GuessStand.checkSent.
  - Architect: note the deviation from 239 4.3. No code change.
- #4 [LOW] the ease reading: AGREE. It is the faithful reading of 239b ruling 1.
  - The shown needle is the carried target plus an offset. The offset takes up each new sample's jump and decays with time constant Pull.NeedleEaseSeconds, so the gap to the target closes over 0.12 s as ruled. There is no low-pass lag behind the player's own pedal, which is exactly what D20.11 measures.
  - Verified: the needle stays continuous at each new sample (both carries run to the same serverNow), and the offset resets at each GO and reset. A pull's first sample rests at its GO (sampleOf). Each own change takes effect at its send's server time plus half of GetNetworkPing(). The carry runs at most 1 s, on the pull's grid with pullAdvance and GraceShare, clamped to 0..1. The wheel spin shows from PullStallUntil, the red shake follows the shown needle, and the green ticks come from greenBand(load, shown ft, 0).
  - Architect: confirm in one line. No code change.
- #5 [LOW] movers at 87: ACCEPT.
  - Counted from the Studio templates: the own copy is 9 parts (PedalTractor 2, PullSled 1, three SledPumpkins of 2), each other copy 6 (pumpkin Body only), so pulls 21. Boats 24 (PumpkinBoat 3 plus Paddle), kites 12 (Sail, Frame), ducklings 30.
  - Add up to 6 keepsake ducklings that 247's Ducklings moves in its per-frame BulkMoveTo: 93 in the absolute worst case.
  - All of these parts are anchored and CanCollide, CanQuery and CanTouch false, moved once per module per frame. Test 7 measures it.
  - Architect: accept, or trim the other copies' tractors to Body.
- #6 [LOW] the execute_luau camera note: ACCEPT. It belongs in the playtester's and computer-player's briefs.
- #7 [LOW] no second client: ACCEPT. It is carried to "Not confirmed" below, with steps.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (unchanged). No file 246 touched references MarketplaceService. The only PurchaseFinished handler is MonetizationService's server-side PromptGamePassPurchaseFinished (:188, :386).
- ProcessReceipt count: 1, at MonetizationService:385 (script_grep).
- PolicyService: not applicable, because nothing is sold, random or traded.
  - The pull is deterministic from the player's own pedal timing.
  - The wind is one periodic function of server time with no Random.
  - Kite looks come from a fixed list, unlocked by the player's own Index.
- Free text between players: none. There is no TextBox in game content (search_game_tree finds only Studio's RobloxPluginGuiService.MaterialPicker). Every new label is a Content Copy or Text row, or a number.
- Client-supplied amount/reward/position/outcome: none.
  - Fair_Start carries a game index and a look index (whole 0..31). Fair_Input carries a kind index and a pedal state (0/1) or a notch (0..20). Fair_Leave carries nothing.
  - The client's own PivotTo calls (standing on a FlyerSpot, the exit release) move only its own character, which the server reads only for its reach check.
  - The dial is a rev gauge (40 ticks, a green band, a red zone, a needle), never odds.

VERIFIED CORRECT:
- Security:
  - No new remote and no new FireServer site (script_grep: 16 client sites, unchanged in number).
    - Fair_Input has one literal site, FairPlay:501 (fireInput), for Stroke, Pedal and Slider by Content.FairInputIndex.
    - Fair_Start's site is FairPlay:489, with option = ClientState.whole(option(), 0, 31): the kite's owned look 1..5, else 0. Fair_Leave's is at :542.
    - TractorPull and KiteHill fire nothing.
  - Neither new control takes E or ButtonX.
    - Hold binds Space and ButtonA (FairPlay:1247-1255); Slider binds W, S, Up and Down (:1256-1266); Leave binds Backspace and ButtonB; the right stick comes through InputChanged (Thumbstick2).
    - KeyCode.F appears only at ActionBubble:206, ButtonX only in Regatta's CheerPrompt (247), and E nowhere as a literal.
    - #75's keys bind only while the focus is 0 or above, and chooseFocus returns -1 while the round's moment runs.
  - flushInput (FairPlay:514-531):
    - It sends only in Countdown or Playing, at least Fair.InputGapSeconds (0.1) after the last send, with the latest state winning.
    - It repeats the state every Fair.InputRepeatSeconds (0.25), only while Playing.
    - beginRound resets the state (pedal up, or Kite.StartNotch), so the first send repeats it; endMode sets _inputKind to 0.
    - Tap games keep press()'s own RemoteCooldowns gap, and strokes never pass through flushInput.
  - Again (FairPlay:1746-1791):
    - A pinned rider is released onto the game's exit at the press. Fair_Start waits Fair.AgainAfterReleaseSeconds (0.5) plus the round trip, then the next onSecond. renderPin pins nothing while againAt > 0.
    - In Studio, Lane<k>Exit (74, 1, laneZ) is 4 studs from Lane<k>Start (70, 4.02, laneZ), within the pull's reach of 16. The released copy goes as soon as the rider leaves the lane (riderFeet along -11).
    - FlyerSpot1-6 stand 10-30 studs from the kite's anchor, within the reach of 34.
  - The client decides nothing: the dial, the feet and the kite's height are carried from server attributes with FairRules' own functions, for display only.
- Dark on live (Drop51Open false):
  - The new client modules: TractorPull.init and KiteHill.init return before registering, making a folder or connecting anything, and their render and second steps return at once. FairClient requires them (their top level only defines) and starts them after Regatta, only with FairPlay running.
  - FairPlay and ActionBubble:
    - No Hold or Slider game registers, so Space and W/S are never bound for one, _inputKind stays 0 and nothing new is sent. The new UserInputService and Thumb/Track handlers do nothing without such a mode.
    - No provider offers MODE Kite or Cheer. LookButton and CheerButton exist in Studio (ImageButtons, Visible false), so ActionBubble.init's need() holds.
  - FairCard:
    - Holes is 3. All 12 Hole1-4 pieces in the three frames carry Size3/Position3 equal to their shipped Size/Position, and nothing else carries those attributes (checked in Edit), so applyHoleLayout moves nothing.
    - Hole4 stays hidden. The pull and kite tiles stay hidden (row.enabled false). fitCanvas on three tiles (content narrower than the view) gives no scroll.
  - The server half:
    - FairRules.configProblems returns before every 5.1 row, and every check after the guard is 5.1-only (FairRules:1204-1362).
    - DucklingService's keepsake check and FairCardService's 5.1 Text asserts are gated, and writeOwnRail returns before PlayerData.get.
    - TractorPullService.init returns while the row is disabled, so PullNeedle is never written.
  - The switch and the place:
    - `local DROP51_ENABLED = false` occurs once.
    - No Dev* attribute is on Balance, ServerStorage, ReplicatedStorage or Workspace, and there is no ServerStorage.AgentHelpers.
  - What does change on live (reviewed polish):
    - The regatta keeps the own boat and the race camera while its card shows (Regatta:898-973, only once state.locked and the race has left the pond), and its Again releases before it starts.
    - The BigButton's face takes the row's colour; the regatta's #2aa89c equals the template's, so nothing visible changes.
    - Leave pops on its PressScale (it has no PopScale).
    - ActionBubble gains the Copy guard; FairCard gains cardFull and fitCanvas.
- The kite retune (239b ruling 2), checked with my own Node port of windAt, gustAt, inBand, kiteStep and kiteAdvance:
  - Parked maximum 70 ft (notch 16), and each notch's maximum within 2 ft of 246's table.
  - D21.1 gives 535/535/535/535. D21.2 (250 ms late) gives 535 at all four phases. D21.9's median is 151 (range 148-174).
  - The configProblems bounds hold: 0.01 ≥ 0, 0.99 ≤ 1, the gust starts at 2.025 s (≥ 2) and ends at 6.325 s (≤ 11.25).
  - The ruling-1 server rows: PullNeedle (hundredths) and PullNeedleAt (startsAt + step × StepSeconds) go out with PullFt at 5 Hz and at once on a wheel spin; startRun writes 0 and the GO; both are in ROUND_ATTRIBUTES.
  - Review 244's four fixes are its exact replacement code, and 244's header note is applied.
- FairCard:
  - cardFullNow is FairRules.cardFull(_shownHoles, prizeDay only while no punch waits or plays, day), as 239 3.5 states, in showing, renderPanel and renderCompact.
  - renderHoles walks Hole1.. until one is missing, shows a hole only for n ≤ Holes, and hides the unpunched holes on a full card with fewer punched (D36.1).
  - notePunch sets full = (d == 1). heldAt is review 245's exact edit. fitCanvas keeps the canvas's Y (0.9 scale).
  - Ordering: row 31 follows the card attributes in the same server step (FairCardService.announce never yields), and Notify dispatches it at once, while ClientState's section handlers run deferred (task.defer). So the prizeDay half never reads full before the punch is queued.
  - No require cycle across the 36 client modules. FairCard reaches only ClientState, FairLife, Fx, GoalPicker, PatchView, PlotSigns, RibbonsPage, Satchel, SeasonPage, Sfx and Trail.
- ActionBubble:
  - MODE_BUTTONS Kite is {GameButton, LookButton}, and triggered() presses the mode's first button, so E starts the flight.
  - A button listed in two modes is connected once; otherwise a GameButton tap would start twice.
  - The LookButton shows only with view.lookPicture: its Portrait is set through ClientState.setPicture and its built "Look" is kept.
  - F works only when not processed, in mode Kite with the provider focus, the LookButton visible and not busy.
  - Cheer has the CheerButton, WIDTH 58 and rank 2.
- ClientState: pull() and kite() return zeros for missing attributes (whole/num). ownedLooks() is the plain look plus any Idx_<crop>_<column> above 0, which is FairRules.kiteLookOwned's rule; GardenService also publishes the festival column.
- Memory and lifecycle:
  - TractorPull: _copies is keyed by lane (3 at most). A copy is released when its lane frees and the rider has left it, when its rider leaves (GetPlayerByUserId nil), and on fair close or out of range (releaseAll). The creak and dust stop with the own copy, _changes clears per round, and the panel's delay is token-guarded.
  - KiteHill: _kites and _grips are keyed by Player and released each frame for flyers no longer seen, and on PlayerRemoving. The GustCue's delay is token-guarded, and the flutter and streaks stop at finish.
  - FairPlay: _holds and _drag clear at Result, at beginRound and at endMode, and its actions unbind at endMode. A respawn sends Fair_Leave, then endMode(immediate), then finish.
  - FairCard has one AbsoluteContentSize connection, made at init. GameGui, CardGui and ActionGui are ResetOnSpawn false.
- Cross-system:
  - Every GUI path the two modules and FairPlay read exists in Studio: GameGui.Dial (Needle, Stall.Tyre, 40 Ticks each with Value, the three colours, UnlitTransparency 0.55); Slider (Thumb, Track, Band, Cue with Label and PopScale); Panel.Pull and Panel.Kite with their labels and GustCue; Panel.PopScale; LookButton.Portrait.PopScale.
  - Assets.Games holds PedalTractor (Body.RiderSeat at (0, 2.5, 1)), PullSled, SledPumpkin and Kite.
  - FairClient's order puts TractorPull and KiteHill after Regatta and before FairPlay, for both render and second steps.
  - CountrysideLife.setSailBoost (247) is called on change only.
  - Every Copy key read is present: ButtonPull, ButtonFly, ButtonLook, ButtonCheer, KiteGo, PullGo, BigHold, BigReady, PullCount, GustComing, KiteLeft and the goal lines.
  - Sfx GROUP_OF puts PedalCreak, WheelSpin and KiteFlutter in World.
- Conventions:
  - --!strict is on line 1 of every script in scope; only task.* is used.
  - Instance.new is followed by Parent last; presentation constants are named per house precedent, and every tunable is in Balance.
  - StyLua and Selene are clean per the gate.
- Not confirmed:
  - Studio Script Analysis (the strict type check): the MCP cannot read it.
  - The Thumb and Track drag in play: 246 flew only with Fire("slider", n). Drag with the mouse to the Track's ends (notches 20 and 0) and mid-way (10 ± 1), and do a touch drag in a phone emulator. GameGui is IgnoreGuiInset false with ScreenInsets CoreUISafeInsets, so InputObject.Position and Slider.AbsolutePosition must share one space.
  - Two clients (246 #7): one pull in lane 2 watched from lane 1's line (the other copy under its rider, Body-only pumpkins), two kites (the other's smoothing and Line), and the nearest-free-lane move with dev("Pull","Hold",2).
  - The FairCard chip during a 4th-hole punch: the FairCard goal should stay until the punch's done line, with no blink.
  - D20.6 (60 of 60, closed loop) and D20.11 at the re-baselined threshold; Test 7's movers with 3 pulls, 6 kites, a 6-boat race, parades and keepsakes; #1's and #2's play checks above.

WAITING ON AIDEN:
- None. 239's live_publish ask stands as filed.

FIX ORDER: #1 first: TractorPullService and TractorPull in one non-yielding chunk, with the bases asserted at 29,028/3808608564 and 41,685/2822137075; both are new modules and inert on a dark server. Then #2 (FairPlay, a live module), either with #1's chunk or at FairPlay's next touch; it does not depend on #1. Then D20.4, D20.5 and D20.10, and the three-full-pull check.

VERDICT: NEEDS FIXES

GAME MASTER (2026-10-26): #1 and #2 installed by the GM as the reviewer's exact edits, one non-yielding chunk with every base and result asserted: TractorPullService 29,028/3808608564 -> 29,711/2646223188, TractorPull 41,685/2822137075 -> 41,817/604103375, FairPlay 80,606/2803469922 -> 80,664/4110393447, each equal to the prediction and read back. D20.11 is re-baselined before the drills (GM decision 90): at least 95 % within GraceShare at +200 ms +- 40 ms, at least 85 % at +- 80 ms; the live 0.08-s Fair_Input limiter stays. 246 #3, #4 and #5 accepted.
