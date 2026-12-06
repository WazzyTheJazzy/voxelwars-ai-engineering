=== REVIEW REPORT ===" on. VERDICT: NEEDS FIXES. Changes: #1 is now HIGH, #8 [MEDIUM] (holdVenueLights) and #9 [LOW] (venueSwapped) are new, and #1-#7 keep their numbers.

=== REVIEW REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), review round 3, part a. A second reviewer covers Client.ShowFx's internals (luau-reviewer-3b-showfx.md).
- This is the final version. It folds in review 3b's five items for Showtime, as the Game Master asked.
- #1 is raised to HIGH. #8 and #9 are new. #1-#7 keep their numbers from the first delivery.
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/luau-reviewer-3a-showtime.md. The Write tool refused report files in this run, so this message is the report; the Game Master files it.
Architecture:
- reports/c2/roblox-architect-showtime.md (FD1-FD8, Decisions, PLAY-TEST WALKTHROUGH)
- reports/c2/experience-designer-build.md (HANDOFF)
- experience-spec-showtime.md
- architecture.md (base)
Task: Client.Showtime (new), its Balance and Content rows, and every contract it calls; run S3's Phase 2 items beyond review round 2; S4's issues #1-#3; review 3b's items 1-5 for Showtime.
Scope: MEDIUM.
- Read in full, 4,285 lines:
  - Client.Showtime 1-3060 (94,629 B, FNV-1a 14518f42)
  - DropClient 367
  - CameraRig 524
  - BeatInput 334
- Read in part:
  - Balance and Content: the S4 diff and every key Showtime reads
  - ClientState: signals, readers, clock, setters
  - StageFx: venue binding, glow writes, holds and snaps, DJ, rival, stepRival
  - CrowdFx: moods, run-in, settle
  - Notify; Hud.cinematicHides; Sfx; MusicSync
  - SetService: the start and end of a track
  - ShowFx: only as called (API, wall, trophy, phones, copy and onSwap)
  - review 3b's report
- 33 integration points checked.
- Out of scope: ShowFx's internals (review 3b).
Completeness: every in-scope script was read to its last line, and the counts match.
- When this review began, Studio and the offline review tree had the same FNV for Showtime, ShowFx, Balance and Content.
- During this round the Game Master's rebased tree (s4/gate-s4/src-mirror) took my fixes #1-#7 and 3b's: Showtime 7bf2307d, ShowFx 1b25171c, Balance f3287384.
- #8 below is checked against that rebased tree.
Play session: none (get_studio_state shows Edit only). Four read-only Studio calls; nothing was written.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
Checked by hand, because the gates cannot see these:
- Showtime makes no remote, purchase or PolicyService call.
- S4 changed only Balance and Content against S3's final tree.
- Studio's ShowGui has 20 GuiObjects, none Active and none a TextBox.
- Fix checks: every current block occurs exactly once, StyLua 2.5.2 --check and Selene 0.29.0 report 0 errors and 0 warnings with the drop's configs, and --!strict stays on line 1.
  - #1-#7 were applied to the review tree. Patched copy: ...\scratchpad\review3a\patched\ (Showtime 98,619 B, e079bc7c). Edit list: ...\scratchpad\review3a\edits.txt. The rebased tree equals this copy minus ShowFxApi.venueSwapped (#9).
  - #8 was applied on top of the rebased tree. Patched copy: ...\scratchpad\review3a\patched-r3b\ (StageFx e165eed1 -> b75292a7, 121,977 B; Showtime 7bf2307d -> 67c18cc2, 98,840 B). Edit list: ...\scratchpad\review3a\edits-r3b.txt.
  - The source is tab-indented. If whitespace differs, the edit files and patched copies win.

ISSUES: 9 (CRITICAL 0, HIGH 1, MEDIUM 2, LOW 6)

#1 [HIGH]: The NEXT plate covers VOLT's held reaction for the whole Gap after a boss row
Raised from MEDIUM on 3b's agreement:
- It hides, on every boss result for every player, what FD3.3's hold exists to show.
- Walkthrough step 7 (RivalPanel.Visible) passes anyway.
- The fix is already in the rebased tree.
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:1986 (BUILDERS.BetweenSongs, step 0)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Showtime.luau:1986)
Expected: FD3.3 holds the RivalPanel through the after-boss Gap so that VOLT's reaction is seen. The HANDOFF keeps the NEXT plate off the wall while VOLT owns the band.
Actual:
- wallNext runs whenever `not bossGap`. bossGap is BossActive of the coming row, so it is false after a boss row, while StageFx still holds VOLT.
- Studio:
  - ShowLayer (z 6) sits over RivalPanel (z 3) under ZIndexBehavior Sibling, at the same docked X.
  - NextPlate covers the whole layer at BackgroundTransparency 0.10, and VOLT's head (y 0.29) is inside it.
- wallCount keeps the plate until beat 0.
Impact: VOLT's win spin, wobble and bow, and his loss dance, play behind a nearly opaque plate for the whole 8 s Gap. The sparks fly over the plate.
Fix: luau-scripter — no NEXT line on the wall while StageFx.rivalShown() is true.
- The count keeps its plate: VOLT's hold ends at countInStart, the same heard beat -3 that the count starts on. StageFx.onRender runs earlier in the frame, and the plate fades in.
- 3b's variant (carry gap.afterBoss, count with the plate off) is rejected:
  - rivalShown keys on the actual state;
  - both versions suppress the line for a 0-hit player;
  - 3b's would leave a bare count on an empty section at -3, unlike every other set Gap.
Current code:
```lua
				if showFx and not bossGap then
```
Replacement code (paste as-is):
```lua
				-- VOLT owns his section of the wall while his panel is up: in a boss Gap, and
				-- in the Gap after his row, where it is held for his reaction until the count-in
				-- (FD3.3). The NEXT plate would cover him there; the ticker still has the line.
				if showFx and not bossGap and not StageFx.rivalShown() then
```

#2 [MEDIUM]: A Showtime whose start failed keeps acting beside the fallbacks
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:2946-2986 and :2990-3008, plus helpers above :2879   (mirror: .../Client/Showtime.luau:2946, :2990)
Expected: round 2 #1 and DropClient's header: "a Showtime that fails anywhere in its boot leaves the game playing as before Showtime".
Actual:
- init connects every handler before start runs. If start throws, DropClient skips Showtime (no onRender, readiness false, fallbacks on), but the handlers stay live:
  - every boss and after-boss Gap takes the stage, and Hud fades the HUD with nothing on screen until countInStart - 0.4;
  - venuePrepare makes ShowFx hide the new room at the swap and leave the old copy standing until its 10 s limit;
  - skipToast drops the first win's glow toast, which no card then carries;
  - every flourish adds a Play that never ends.
- Whatever start began before it threw (a stage, its cinematic flag, a prepared build) is never undone.
- The likely trigger is venuePrepare throwing for a swap that is pending at join.
Impact: a boot failure yields a broken game instead of the clean fallback game.
Fix: luau-scripter — three blocks:
- (a) add whenReady and standDown above init;
- (b) gate the handlers on ClientState.showtimeReady(), which DropClient sets in the same thread right after the start loop;
- (c) make a failed start stand down, then rethrow.
A healthy boot loses nothing: start takes every baseline itself.
(a) Current code:
```lua
function Showtime.init(context: ClientState.Context)
```
(a) Replacement code (paste as-is):
```lua
-- A handler that acts only while DropClient has marked Showtime ready, which it does once this
-- module's start returned: after a failed start DropClient skips Showtime and every fallback
-- plays, and these handlers stay silent instead of taking the HUD or a venue build beside them.
local function whenReady(handler: (...any) -> ()): (...any) -> ()
	return function(...: any)
		if ClientState.showtimeReady() then
			handler(...)
		end
	end
end

-- A start that failed leaves nothing behind: the plays it began (a HUD fade, a light hold), the
-- venue builds it prepared and the zone with its DJ loop are undone before DropClient skips it.
local function standDown()
	for _, play in table.clone(_plays) do
		pcall(endPlay, play, false)
	end
	table.clear(_plays)
	_stage = nil
	_count = nil
	local showFx = fx()
	if showFx then
		for index in _pending do
			pcall(showFx.venueFinish, index)
		end
	end
	table.clear(_pending)
	pcall(ClientState.setShowtime, nil)
	if ClientState.zone() then
		pcall(ClientState.setZone, false)
		pcall(StageFx.djLoop, nil)
	end
end

function Showtime.init(context: ClientState.Context)
```
(b) Current code:
```lua
	ClientState.SetState:Connect(function(state: string)
		if state == Values.SetGap then
			onGapStart(false)
		elseif state == Values.SetPlaying then
			onPlaying()
		end
	end)
	ClientState.Track:Connect(function()
		if not ClientState.playing() then
			onGapStart(false) -- a new clock in a Gap (a Studio Track call keeps SetState "Gap")
		end
	end)
	ReplicatedStorage:GetAttributeChangedSignal(Attr.SetState):Connect(function()
		if ClientState.sstring(Attr.SetState) == Values.SetGap then
			_gapFrame = _frame
		end
	end)
	ClientState.Message:Connect(onMessage)
	ClientState.Shout:Connect(onShout)
	ClientState.Prediction:Connect(function(_prediction: ClientState.Prediction)
		onTap()
	end)
	ClientState.BoothAttribute:Connect(onBoothAttribute)
	ClientState.OwnBooth:Connect(onOwnBooth)
	ClientState.on(Section.Data, function()
		if _fansSeen == nil then
			takeBaselines()
		end
	end)
	ClientState.on(Section.Economy, onEconomy)
	ClientState.on(Section.Gear, onGear)
	ClientState.on(Section.Rhythm, function()
		evaluateZone(true)
	end)
	ClientState.on(Section.Stats, function()
		-- after Rhythm in the same flush: the zone judged its entry against the best combo before
		_bestBefore = ClientState.pnum(Attr.BestCombo)
	end)
	if RunService:IsStudio() then
		Players.LocalPlayer:GetAttributeChangedSignal(Attr.DevShowtime):Connect(onDev)
	end
```
(b) Replacement code (paste as-is):
```lua
	-- Every handler acts only once DropClient has marked Showtime ready (whenReady): a Showtime
	-- whose start failed stays silent while every fallback plays (review round 3 #2).
	ClientState.SetState:Connect(whenReady(function(state: string)
		if state == Values.SetGap then
			onGapStart(false)
		elseif state == Values.SetPlaying then
			onPlaying()
		end
	end))
	ClientState.Track:Connect(whenReady(function()
		if not ClientState.playing() then
			onGapStart(false) -- a new clock in a Gap (a Studio Track call keeps SetState "Gap")
		end
	end))
	ReplicatedStorage:GetAttributeChangedSignal(Attr.SetState):Connect(function()
		if ClientState.sstring(Attr.SetState) == Values.SetGap then
			_gapFrame = _frame
		end
	end)
	ClientState.Message:Connect(whenReady(onMessage))
	ClientState.Shout:Connect(whenReady(onShout))
	ClientState.Prediction:Connect(whenReady(function(_prediction: ClientState.Prediction)
		onTap()
	end))
	ClientState.BoothAttribute:Connect(whenReady(onBoothAttribute))
	ClientState.OwnBooth:Connect(whenReady(onOwnBooth))
	ClientState.on(Section.Data, function()
		if ClientState.showtimeReady() and _fansSeen == nil then
			takeBaselines()
		end
	end)
	ClientState.on(Section.Economy, whenReady(onEconomy))
	ClientState.on(Section.Gear, whenReady(onGear))
	ClientState.on(Section.Rhythm, function()
		if ClientState.showtimeReady() then
			evaluateZone(true)
		end
	end)
	ClientState.on(Section.Stats, function()
		-- after Rhythm in the same flush: the zone judged its entry against the best combo before
		if ClientState.showtimeReady() then
			_bestBefore = ClientState.pnum(Attr.BestCombo)
		end
	end)
	if RunService:IsStudio() then
		Players.LocalPlayer:GetAttributeChangedSignal(Attr.DevShowtime):Connect(whenReady(onDev))
	end
```
(c) Current code:
```lua
function Showtime.start()
	takeBaselines()
	_bestBefore = ClientState.pnum(Attr.BestCombo)
	for index = 1, Stage.BoothCount do
		local model = ClientState.booth(index)
		if model then
			_winsSeen[index] = ClientState.finite(model:GetAttribute(Attr.BossWins)) or 0
		end
		onSwapBeat(index) -- a swap booked before this client started
	end
	if ClientState.hasClock() then
		if ClientState.playing() then
			onPlaying()
		else
			onGapStart(true) -- joined mid-Gap: its moments play without the camera
		end
	end
	evaluateZone(false)
end
```
(c) Replacement code (paste as-is):
```lua
local function startNow()
	takeBaselines()
	_bestBefore = ClientState.pnum(Attr.BestCombo)
	for index = 1, Stage.BoothCount do
		local model = ClientState.booth(index)
		if model then
			_winsSeen[index] = ClientState.finite(model:GetAttribute(Attr.BossWins)) or 0
		end
		onSwapBeat(index) -- a swap booked before this client started
	end
	if ClientState.hasClock() then
		if ClientState.playing() then
			onPlaying()
		else
			onGapStart(true) -- joined mid-Gap: its moments play without the camera
		end
	end
	evaluateZone(false)
end

-- A start that throws stands down first (standDown), then fails, so DropClient skips Showtime.
function Showtime.start()
	local ok, err = pcall(startNow)
	if not ok then
		standDown()
		error(err, 0)
	end
end
```

#3 [LOW]: Venue Unlock bookkeeping: another booth's re-plan writes your hook and HUD flag; an opened pending with no play blocks that booth's later windows
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:2152-2153 (replanVenue) and :2208-2214 (openPending)   (mirror: .../Client/Showtime.luau:2152, :2208)
Expected: ShowtimeLast and the HUD flag describe your own stage only, and a booth's next SwapBeat opens its own window.
Actual:
- (a) The short switch in replanVenue writes the hook and calls setShowtime for any play, including another booth's light version. It is reachable only below a 4.8 s window.
- (b) After a quality or booth change, openPending's "no light version" branch sets opened with no play.
  - stepPending never clears it.
  - onSwapBeat then ignores that booth for the rest of the session.
  - If that booth becomes yours, neither Venue Unlock nor Moving Day plays.
Impact: polluted hooks, and a booth that never gets a show. Both are rare.
Fix: luau-scripter — two blocks.
(a) Current code:
```lua
	hook(HOOK.Last, play.id .. VERSION_SEPARATOR .. play.version)
	ClientState.setShowtime({ id = play.id, version = play.version, cinematic = true })
```
(a) Replacement code (paste as-is):
```lua
	-- Only your own Venue Unlock names itself, and only the stage's version reaches the HUD
	-- flag (another booth's light version has neither).
	if play.own then
		hook(HOOK.Last, play.id .. VERSION_SEPARATOR .. play.version)
	end
	if _stage == play then
		ClientState.setShowtime({ id = play.id, version = play.version, cinematic = true })
	end
```
(b) Current code:
```lua
	if not own and not fullBooth(index) then
		local showFx = fx()
		if showFx then
			showFx.venueFinish(index)
		end
		return
	end
```
(b) Replacement code (paste as-is):
```lua
	if not own and not fullBooth(index) then
		-- no light version here any more (the quality or your booth changed since the booking):
		-- the prepared copy goes, and the booth's next SwapBeat opens a window of its own
		local showFx = fx()
		if showFx then
			showFx.venueFinish(index)
		end
		if _pending[index] == pending then
			_pending[index] = nil
		end
		return
	end
```

#4 [LOW]: A first win's "New glow" line is lost when the result card cannot show
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:1674-1693 (resultCard)   (mirror: .../Client/Showtime.luau:1674)
Expected: build 7.2: the line rides on the card, or the finish puts it on the ticker.
Actual:
- _resultDetail is cleared before showCard runs.
- showCard refuses while FanMailCard shows.
- The finish then adds nothing, and the toast was already dropped.
Impact: in that coincidence the unlock goes unannounced.
Fix: luau-scripter — clear _resultDetail only after the card shows.
Current code:
```lua
local function resultCard(play: Play)
	local detail = play.detail
	local glow = if detail.glow ~= ""
		then ClientState.copy("ShowNewGlow", { glow = detail.glow })
		else ""
	if _resultDetail == detail then
		_resultDetail = nil -- the card shows now: a later glow line stays a toast
	end
	local shown = showCard(
		STYLE.Result,
		ClientState.copy("ShowBossWinTitle", { rival = rivalName(detail.rival) }),
		ClientState.copy("ShowBossWinSub", { cheers = detail.cheers, fans = detail.fans }),
		glow,
		nil,
		play.rm
	)
	if shown then
		Sfx.play(SFX.ShowTitle)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function resultCard(play: Play)
	local detail = play.detail
	local glow = if detail.glow ~= ""
		then ClientState.copy("ShowNewGlow", { glow = detail.glow })
		else ""
	local shown = showCard(
		STYLE.Result,
		ClientState.copy("ShowBossWinTitle", { rival = rivalName(detail.rival) }),
		ClientState.copy("ShowBossWinSub", { cheers = detail.cheers, fans = detail.fans }),
		glow,
		nil,
		play.rm
	)
	if shown then
		if _resultDetail == detail then
			_resultDetail = nil -- the card carries the glow: a later glow line goes to the ticker
		end
		Sfx.play(SFX.ShowTitle)
	end
	-- Not shown (FanMailCard holds the spot): _resultDetail stays, so the finish puts the glow
	-- on the ticker.
end
```

#5 [LOW]: S4 #2: ShowCard and VsCard turn invisible only on a TweenService Completed
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:438-440, :739-742, :745-767, :837-839, :844-865, :3046-3049   (mirror: .../Client/Showtime.luau:438)
Expected (decided; 3b confirms the call is Showtime's alone): Visible becomes frame-driven, like the letterbox, the skip hint and the ticker; the scale tween stays.
Actual: TweenService stops while a client does not render, so in S4 session 1 VsCard stayed Visible.
Impact: none on a rendering client; it misleads state checks.
Fix: luau-scripter — six blocks:
- a hide deadline, checked by stepCards;
- the leave tween is held so it can be cancelled;
- the tokens go.
Current code (1):
```lua
-- cards
local _cardToken = 0
local _vsToken = 0
```
Replacement code (1):
```lua
-- cards: a leaving card turns invisible on the frame its Motion.Leave has run (stepCards), so
-- its Visible never waits on TweenService, which stands still while a viewport is not drawn
local _cardLeave: Tween? = nil
local _cardHideAt = math.huge -- os.clock the leaving ShowCard hides (math.huge: not leaving)
local _vsLeave: Tween? = nil
local _vsHideAt = math.huge -- the same for VsCard
```
Current code (2, the tail of showCard):
```lua
	_cardToken += 1
	ui.card.Visible = true
	popIn(ui.cardScale, rm)
	return true
```
Replacement code (2):
```lua
	local leaving = _cardLeave
	if leaving then
		leaving:Cancel() -- a leaving card is taken back
		_cardLeave = nil
	end
	_cardHideAt = math.huge
	ui.card.Visible = true
	popIn(ui.cardScale, rm)
	return true
```
Current code (3):
```lua
-- The card leaves (Motion.Leave back to Ui.PopFromScale), then hides; at once under Reduced Motion.
local function hideCard(rm: boolean)
	local ui = _ui
	if ui == nil or not ui.card.Visible then
		return
	end
	_cardToken += 1
	local token = _cardToken
	local card, scale = ui.card, ui.cardScale
	if rm or scale == nil then
		card.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	tween.Completed:Once(function()
		if _cardToken == token then
			card.Visible = false
			scale.Scale = 1
		end
	end)
	tween:Play()
end
```
Replacement code (3):
```lua
-- The card leaves (Motion.Leave back to Ui.PopFromScale) and stepCards hides it once that has
-- run; at once under Reduced Motion.
local function hideCard(rm: boolean)
	local ui = _ui
	if ui == nil or not ui.card.Visible or _cardHideAt < math.huge then
		return
	end
	local scale = ui.cardScale
	if rm or scale == nil then
		ui.card.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	_cardLeave = tween
	_cardHideAt = os.clock() + Motion.Leave.seconds
	tween:Play()
end
```
Current code (4, in showVs):
```lua
	_vsToken += 1
	ui.vs.Visible = true
	popIn(ui.vsScale, rm)
```
Replacement code (4):
```lua
	local leaving = _vsLeave
	if leaving then
		leaving:Cancel()
		_vsLeave = nil
	end
	_vsHideAt = math.huge
	ui.vs.Visible = true
	popIn(ui.vsScale, rm)
```
Current code (5):
```lua
local function hideVs(rm: boolean)
	local ui = _ui
	if ui == nil or not ui.vs.Visible then
		return
	end
	_vsToken += 1
	local token = _vsToken
	local vs, scale = ui.vs, ui.vsScale
	if rm or scale == nil then
		vs.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	tween.Completed:Once(function()
		if _vsToken == token then
			vs.Visible = false
			scale.Scale = 1
		end
	end)
	tween:Play()
end
```
Replacement code (5, hideVs plus the new stepCards):
```lua
local function hideVs(rm: boolean)
	local ui = _ui
	if ui == nil or not ui.vs.Visible or _vsHideAt < math.huge then
		return
	end
	local scale = ui.vsScale
	if rm or scale == nil then
		ui.vs.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	_vsLeave = tween
	_vsHideAt = os.clock() + Motion.Leave.seconds
	tween:Play()
end

-- Every frame: a leaving card hides once its Motion.Leave has run, its leave tween cancelled and
-- its scale back at 1 for the next show, whether or not TweenService advanced meanwhile.
local function stepCards(ui: Refs, now: number)
	if now >= _cardHideAt then
		_cardHideAt = math.huge
		local tween = _cardLeave
		_cardLeave = nil
		if tween then
			tween:Cancel()
		end
		ui.card.Visible = false
		local scale = ui.cardScale
		if scale then
			scale.Scale = 1
		end
	end
	if now >= _vsHideAt then
		_vsHideAt = math.huge
		local tween = _vsLeave
		_vsLeave = nil
		if tween then
			tween:Cancel()
		end
		ui.vs.Visible = false
		local scale = ui.vsScale
		if scale then
			scale.Scale = 1
		end
	end
end
```
Current code (6, Showtime.onRender):
```lua
	ok, err = pcall(stepSkipHint, ui, now)
	if not ok then
		warnOnce("skip", "Showtime: the skip hint failed: " .. tostring(err))
	end
```
Replacement code (6):
```lua
	ok, err = pcall(stepSkipHint, ui, now)
	if not ok then
		warnOnce("skip", "Showtime: the skip hint failed: " .. tostring(err))
	end
	ok, err = pcall(stepCards, ui, now)
	if not ok then
		warnOnce("cards", "Showtime: the cards failed: " .. tostring(err))
	end
```

#6 [LOW]: S4 #1: one strict-mode error by reading, a for-in over STYLE (named fields, no indexer)
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:2926   (mirror: .../Client/Showtime.luau:2926)
Expected: clean Script Analysis.
Actual: the classic strict checker reports "Cannot iterate over a table without indexer". The code runs correctly.
- This is a reading; there is no analyzer on this machine.
- Everything else reads clean: the union reads, the IsA refinements, the Connect handlers, ShowFxApi and the exported types.
- ClientState:247 has the same pattern.
Fix: luau-scripter — iterate an array instead.
Current code:
```lua
	for _, name in STYLE do
```
Replacement code (paste as-is):
```lua
	-- an array: a for-in over STYLE's named fields is "Cannot iterate over a table without
	-- indexer" to Luau's strict checker
	for _, name in { STYLE.Venue, STYLE.Result, STYLE.Loss } do
```

#7 [LOW]: Balance.Showtime.TitleSeconds (1.6) is read by nothing
Location: ReplicatedStorage.Shared.Config.Balance:577   (mirror: ReplicatedStorage/Shared/Config/Balance.luau:577)
Actual: cards leave on their ShowTimes release step. ZoneTrailRings is also unread, but that is Hud's row.
Fix: luau-scripter — delete `TitleSeconds = 1.6,` at :577 and change the comment at :574 to "-- Boss Victory.". This is already in the rebased Balance (f3287384).

#8 [MEDIUM]: The old room goes dark a beat before the swap, then its lit copy switches back on outside the governor (3b item 4)
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:1469-1489 (BUILDERS.VenueUnlock, play.open; :1501-1521 in the rebased tree) and StarterPlayer.StarterPlayerScripts.Client.StageFx:1841-1865 (holdVenueLights)   (mirror: .../Client/Showtime.luau:1488, .../Client/StageFx.luau:1844)
Expected:
- FD1 (E7, RB15): every brightness change goes through the governor.
- FD3.1: the arriving room waits dark for its light step.
- Nothing blinks.
Actual:
- At the window (heard beat length), play.open calls holdVenueLights(booth, true). StageFx then darkens, through the governor, the room on stage (pulse parts' Color to 0 in writeGlow; lights to brightness 0) and every piece.
- About a beat later the swap lands. ShowFx shows the old room's copy, taken at booking while it was lit, in one ungoverned frame. stripCopy removes only lights, emitters, beams, trails and sounds, so the Neon pulse parts jump from black to full colour.
- The gap between the two switches is period + latency - audio offset. At 145 BPM with a +0.2 s offset that is about 0.26 s, inside 1/MaxFlashHz.
- Print hides the jump only when the plane's governed onset lands in the same frame. Shutter shows it below the half-rolled door.
Decision: option (b). StageFx holds only the arriving room's glows; the room on stage keeps its light.
- Moving the hold to 0.0 is rejected. bindVenue binds the arriving room dark only when lightHold is already set (StageFx:1801-1806). A hold at step 0 would land after bindVenue, through touch, on the next frame. The new room's Light instances would then shine for at least one rendered frame: its parts are hidden, but LocalTransparencyModifier does not stop lights. That is a new ungoverned switch.
- Accepting the look is rejected: it breaches the governor contract in every Venue Unlock.
- Under (b) the hold keeps its timing but darkens only the pieces now. The arriving room binds dark, and the room on stage stays lit until its lit copy replaces it, so nothing switches.
- A late window or a replay (no swap coming) still holds the room on stage, as today. A replay always has its anchor set, so `late` covers it.
Impact: every Venue Unlock, on your booth and on full-fx booths, blinks the old room off and back on, and the governor contract breaks. It is not a strobe.
Fix: luau-scripter — two blocks, applied on top of the rebased tree (patched-r3b).
(a) Current code (StageFx:1841-1865):
```lua
-- Showtime (Venue Unlock, FD3.1): held, the booth's venue lights and pulse parts and every piece's
-- lights, Neon, beams and screens go dark (governed) and wait for snapVenueLight; false releases
-- what is still held (governed). The next track playing releases a hold Showtime forgot.
function StageFx.holdVenueLights(boothIndex: number, held: boolean)
	local booth = _booths[boothIndex]
	if booth == nil then
		return
	end
	if not held then
		releaseHold(booth)
		return
	end
	booth.lightHold = true
	booth.snaps = 0
	table.clear(booth.snapped)
	flashSoon(boothKey(boothIndex), function()
		if not booth.lightHold then
			return
		end
		setHeld(booth.venueGlows, true)
		for _, gear in booth.gear do
			setHeld(gear.glows, true)
		end
	end)
end
```
(a) Replacement code (complete function, paste as-is):
```lua
-- Showtime (Venue Unlock, FD3.1): held, every piece's lights, Neon, beams and screens go dark
-- (governed) and the arriving room binds dark (bindVenue); both wait for snapVenueLight. The room
-- on stage keeps its light until the swap replaces it with ShowFx's lit copy, so it never goes
-- dark and back on a beat later; currentRoom (a late window or a replay: no swap is coming) holds
-- it too. false releases what is still held (governed). The next track playing releases a hold
-- Showtime forgot.
function StageFx.holdVenueLights(boothIndex: number, held: boolean, currentRoom: boolean?)
	local booth = _booths[boothIndex]
	if booth == nil then
		return
	end
	if not held then
		releaseHold(booth)
		return
	end
	booth.lightHold = true
	booth.snaps = 0
	table.clear(booth.snapped)
	flashSoon(boothKey(boothIndex), function()
		if not booth.lightHold then
			return
		end
		if currentRoom then
			setHeld(booth.venueGlows, true)
		end
		for _, gear in booth.gear do
			setHeld(gear.glows, true)
		end
	end)
end
```
(b) Current code (Showtime, play.open):
```lua
	play.open = function()
		if own then
			CrowdFx.holdArrivals(booth, true)
		end
		if showFx then
			local late = play.anchor < math.huge
			local seconds = if late
				then 0
				elseif short then ShowCfg.ShortShutterSeconds
				else ShowCfg.ShutterSeconds
			if play.detail.replay then
				showFx.venueReplay(booth, style, play.rm, own)
			else
				showFx.venueOpen(booth, style, play.rm, own, seconds)
			end
			if own and not print and not late then
				Sfx.play(SFX.ShutterRoll)
			end
		end
		StageFx.holdVenueLights(booth, true)
	end
```
(b) Replacement code (paste as-is):
```lua
	play.open = function()
		-- late: the swap came first, or a replay of the room on stage (no swap is coming)
		local late = play.anchor < math.huge
		if own then
			CrowdFx.holdArrivals(booth, true)
		end
		if showFx then
			local seconds = if late
				then 0
				elseif short then ShowCfg.ShortShutterSeconds
				else ShowCfg.ShutterSeconds
			if play.detail.replay then
				showFx.venueReplay(booth, style, play.rm, own)
			else
				showFx.venueOpen(booth, style, play.rm, own, seconds)
			end
			if own and not print and not late then
				Sfx.play(SFX.ShutterRoll)
			end
		end
		-- the pieces go dark now and the arriving room binds dark; the room on stage keeps its
		-- light until the swap replaces it with its lit copy, unless no swap is coming (late)
		StageFx.holdVenueLights(booth, true, late)
	end
```
Checked:
- Release with false is unchanged; for glows never held it is a no-op.
- giveUp releases the pieces.
- Light versions follow the same rules.
- The card version holds nothing.
- Only Showtime calls holdVenueLights (grep).
Verify (playtester): book the Club mid-song.
- From beat length up to the swap frame, a garage pulse part's Color stays non-black.
- In the swap frame, the Club's Lights read brightness 0 until the 3.6 s snap.

#9 [LOW]: ShowFxApi.venueSwapped names a function nothing calls (3b item 5, with 3b #8)
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:90   (mirror: .../Client/Showtime.luau:90)
Fix: luau-scripter — delete `	venueSwapped: (boothIndex: number) -> boolean,` in the same build as 3b #8. This is already in the rebased Showtime (7bf2307d).

REVIEW 3B FOLD-IN (items for Showtime):
- Item 1, the NEXT plate over VOLT: accepted as #1 and raised to HIGH. Fixed with rivalShown; 3b's afterBoss variant is rejected for the reasons under #1.
- Item 2, S4 #3 (the late trophy): agreed. ShowFx adds no delay. The cause is DropClient's 0.5 s Heartbeat fallback after a render stall. Not yet confirmed: a RenderStepped counter would confirm it.
- Item 3, S4 #2 (the tween hides): agreed. The call is Showtime's alone; see #5.
- Item 4, holdVenueLights at -1 beat: accepted as #8, option (b). Option (a) would let the arriving room's lights shine; option (c) keeps a governor breach.
- Item 5, ShowFxApi.venueSwapped: accepted as #9.
- 3b #1 (HIGH, a skipped Boss Victory never lands its trophy): agreed, and Showtime needs no change.
  - Showtime's finish calls trophy() (built at `from`) and then trophyFinish. With landTrophy's PivotTo the trophy lands at once, whether the skip comes from onTap or from Showtime.onRender.
  - The trophyFinish at a normal end is a no-op once the trophy has landed.
  - W9's "trophy stood on the plate" read only TrophiesRisen.
- 3b #2 and #3 change only ShowFx's internals. Showtime's venueFinish and wallFinish calls stay as they are.

S3 PHASE 2 AND S4 ITEMS:
- Round 2's 12 blocks landed as written.
  - Byte-identical to review2-verify in AnimSync, CameraRig, ClientState, Content, DropClient, Hud, Panels and Sfx.
  - Balance, CrowdFx, MusicSync and StageFx differ only by S3's declared additions.
- BossGapSeconds 6.5 (#9): boss1 runs at 145.13 BPM, so VOLT's window is 4.86 s - latency + offset.
  - The long entrance plays unscaled up to 0.66 s of net latency, scaled (at least 0.94) up to 0.91 s, and short beyond that.
  - Content note: a boss row under about 110 BPM needs a longer gap.
- The P18 intro fix, the MusicSync header comment and CrowdFx commit 3: correct.
- #P2-2: accept #4, #6 and #7 as static. #5 has an optional harness:
  1. Open GearPanel and scroll.
  2. Close it within 0.3 s (G twice).
  3. Reopen it: CanvasPosition is unchanged.
- #P2-3: accept.
- S4 #4: agreed; it goes to the architect.

KID SAFETY:
- Paid grants: no purchases in this scope; the only grant site stays MonetizationService.processReceipt
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464
- PolicyService: not applicable, no paid random items or trading in Showtime or its Config rows
- Free text between players: none.
  - ShowGui has 20 GuiObjects and 0 TextBox.
  - Every string comes from Content.Copy or a row's name.
  - The VS card shows YOU with the player's own headshot.
  - Shouts use the existing ShoutBanner path (decision #10).
  - Minimal holds.
- Client-supplied amount/reward/position/outcome: none. Showtime sends nothing; DevShowtime is read in Studio only.

VERIFIED CORRECT:
- Security:
  - No remote, purchase or yield; fetchHeadshot runs under pcall.
  - DevShowtime is Studio-only twice: the connection, and onDev.
    - Main's DevHooks exists only in Studio, in ServerStorage.
    - The parser is safe for any string: the id must be in MomentById, the version one of five, the style one of two, and repeats are dropped.
  - A skip is never a gameplay tap:
    - BeatInput judges, sounds, publishes and queues every tap.
    - Showtime only listens, synchronously and under pcall, and endPlay never yields.
    - Skips happen only in a Gap or on the closing beats, where predict returns None.
    - Three independent safeties give the screen back by heard beat -3 - 0.4 s and on any playable beat.
- Data: none.
- Memory and lifecycle:
  - 9 connections and 5 section handlers, all made once in init.
  - Plays end by their done step, windowEnd, Playing, an owner change or a booth change.
  - Tables are bounded, and there are no per-frame tables.
  - Steps run under pcall; stepSafety retries leaveStage and clears stale flags.
- Cross-system:
  - setShowtime and setZone are written by Showtime only; setShowtimeReady by DropClient:242 only. Hooks write on change.
  - SetService writes the Gap's attributes in one server frame.
  - Signatures match: CameraRig, StageFx, CrowdFx (fix #1's showMood Celebrate hop), Notify, Sfx (17 keys), and ShowFx's 22 against ShowFxApi (21 after #9).
  - StageFx binds an arriving Backdrop on ChildAdded and holds it dark when lightHold is set; #8 relies on this.
  - Every Balance and Copy key read exists. StreamingEnabled is false.
- Windows and versions:
  - long or rm needs the camera, the long condition, and window + 0.25 >= longSeconds; else short; else card.
  - A short version's done equals its shortSeconds.
  - Scaling: VOLT to 0.94 at most; BossVictory never; Venue Unlock re-plans to 0.75 or falls back to short. Nothing goes below MinTimeScale.
  - One cutscene per Gap.
  - The window opens at beat length; a swap that comes first anchors at once; give-up comes after 0.5 s.
  - The BossWins same-frame rule holds.
  - First times come from stats only.
- Conventions: --!strict, task.*, Parent set last, no magic numbers. StyLua and Selene are clean on both patched copies.
- Not confirmed:
  - #1 on screen: an after-boss read or capture.
  - #8: its Verify step.
  - S4 #3: the RenderStepped counter.
  - A TapZone click in a Gap cutscene: LastJudgement should read "None".
  - #6: Script Analysis.

FOR THE OTHER REVIEW (ShowFx; not fixed here):
- phonesStop is global: overlapping milestones stop each other's phones. Cosmetic.
- ShowFx's init-time handlers stay live if its start fails. Harmless while ready() is false, but check them against #2's contract.
- The wall guard and venueSwapped are settled by #1, and by 3b #8 with #9.

WAITING ON AIDEN:
- None (the existing studio_ui place-save ask covers this build)

FIX ORDER:
- #1-#7 and #9 are already in the rebased tree (Showtime 7bf2307d, Balance f3287384), together with 3b's ShowFx (1b25171c).
- Apply #8's two blocks on top: StageFx -> b75292a7, Showtime -> 67c18cc2. Patched copies are in review3a\patched-r3b.
- Then mirror and mirror-gate, then these play checks:
  - #1: VOLT visible in an after-boss Gap.
  - 3b #1: W9, with ShowTrophy:GetPivot().Y at the plate top.
  - #8: its Verify step.
  - W1-W10.

VERDICT: NEEDS FIXES

=== REVIEW REPORT ===" on.

=== REVIEW REPORT === (addendum: round 3a re-check)
Cycle: 2 (HYPE DROP), review round 3a re-check after FIX ROUND 3
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/luau-reviewer-3a-showtime.md (append as an addendum; Write is refused for reviewers in this run)
Task: confirm that round 3a's blocks landed; judge the scripter's #6; note its #5.
Scope: FOCUSED. One read-only execute_luau in Edit (hashes and string checks), plus the scripter's FIX ROUND 3 #5/#6 and the offline Balance diff. No whole-file rereads.
Completeness: the four changed files were hashed in Studio and the fix markers checked. Nothing else was in scope.
Play session: none. Studio stayed in Edit; nothing was written.

FOREMAN FINDINGS: none received for this re-check (the gate has not run yet on the committed tree).
- The committed sources add no remote, DataStore call, asset id, product or schema field.
- Both patched copies were clean under StyLua 2.5.2 and Selene 0.29.0 before the commit.
- This PASS assumes your step-5 mirror-gate on the live tree passes.

LANDED (Studio, Edit, FNV-1a 32):
- Client.Showtime 67c18cc2 (98,840 B, 3,166 newlines) = review3a\patched-r3b.
- Client.StageFx b75292a7 (121,977 B, 3,932 newlines) = review3a\patched-r3b.
- Client.ShowFx 1b25171c = review 3b's copy.
- Config.Balance f3287384: since S3's tree, the non-comment changes are S4's reviewed rows, #7 (TitleSeconds removed), and 3b #4 (SparkPassGapSeconds 0.3 -> 0.34).
- --!strict is on line 1 of all four.
- Markers found once each in Showtime:
  - #1: `not bossGap and not StageFx.rivalShown()`
  - #2: whenReady, standDown
  - #3: `if _stage == play then`
  - #5: stepCards
  - #6: `{ STYLE.Venue, STYLE.Result, STYLE.Loss }`
  - #8: `holdVenueLights(booth, true, late)`
- StageFx has the `currentRoom: boolean?` parameter (#8).
- `venueSwapped` (#9) and `_cardToken` (#5) are gone.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#10 [LOW]: In a boss Gap, a DevShowtime "VoltEntrance|long" becomes a card (scripter's #6; Studio only; defer to the buglist)
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime:2442-2446 (onGapStart, the dev candidate)
Expected: a dev request plays its forced version.
Actual:
- The boss Gap adds its own VoltEntrance (auto), and the dev request adds a second one with the same priority 85. table.sort is not stable.
- When the auto one comes first, it takes the stage: short after the first win, or once the long has been shown this session. The forced long then becomes the card.
- The cause is confirmed as the scripter describes it.
Impact: Studio tests only. No player can reach DevShowtime.
Fix: luau-scripter, next touch: a dev request replaces this Gap's candidate with the same id.
- In an after-boss Gap, a dev BossVictory would also replace the real result's candidate (with the dev detail). That is acceptable for a Studio test.
Current code:
```lua
	local dev = _devCutscene
	if dev then
		_devCutscene = nil
		table.insert(candidates, dev)
	end
```
Replacement code (paste as-is):
```lua
	local dev = _devCutscene
	if dev then
		_devCutscene = nil
		-- a dev request replaces this Gap's own candidate of the same moment, so its forced
		-- version plays ("VoltEntrance|long" in a boss Gap is long, not the card)
		for index = #candidates, 1, -1 do
			if candidates[index].id == dev.id then
				table.remove(candidates, index)
			end
		end
		table.insert(candidates, dev)
	end
```

SCRIPTER #5 (the Print facade is empty for about 0.13-0.15 s before the hologram handover):
- Noted. It is ShowFx's (stepCopy, venueBuild), and review 3b judges it.
- It is a fade, not a flash. Showtime needs no change: its venueBuild call and timing are as reviewed.

KID SAFETY: unchanged since the round 3a report. No new strings, remotes, purchases, TextBoxes or policy paths. ProcessReceipt count is still 1 (MonetizationService).

VERIFIED CORRECT:
- The scripter's play checks close my open "Not confirmed" items:
  - #1: W1 after-boss, with RivalPanel visible to b -2.89 and NextPlate hidden.
  - 3b #1: W9, trophy pivot Y 6.00 after a skip.
  - #8: X5 in two natural runs. The old room's pulse parts stayed lit to the swap, and the new room stayed dark until its snap.
  - W10: rm.
- Still static only:
  - S4 #1 (strict mode): a Script Analysis pass on Client.Showtime.
  - S4 #3 (a render stall): a RenderStepped counter.
  - A TapZone click during a Gap cutscene.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. #10 is LOW and deferred to the buglist.

VERDICT: PASS
