=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 1 (one-shot folder mode), step 4 review, lens B: CLIENT
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/13-luau-reviewer-client.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md (Drop 1 delta: A1-A5, B3, B4, B5, B9, B12, B13, C1, C4) + T-Interactive/games/giant-pumpkin/architecture.md (v1)
Task: Paranoid review of the Drop 1 CLIENT in a live, phones-first game: FairClient + the 15 Client modules (~7,200 new lines) and the shared modules they use; purchases and trust, the weigh-in camera, phone robustness, UI rules, correctness (incl. the GM's gift-pop decision), kid safety and the calm/honest rules.
Scope: FULL (client lens: first review of a new 16-script subsystem) — 16 client scripts read in full (7,252 lines by Source split) + the 6 shared modules they require read in full (PumpkinLook 226, RibbonLadder 150, Balance 364, Content 701, Products 115, Portraits 91 = 1,647 lines); 15 integration points checked (the 8 FireServer sites against GardenService.onPlant/onWater/onBoost/onHarvest and ShopService.onBuySeed/onBuySlot/onGiftClaim and against v1 db7a338 GardenController:1549-1603; every Ui_Notify sender GardenService:397-410/1592-1627, ShopService:141-166, MonetizationService:182/271, PlayerData:178-181; the scale-show contract GardenService:1191-1240; NextRestockAt ShopService:143; prompt writers on the server (none); Studio instances: ScreenGuis, 91 prompts, TextBoxes, Assets.Ui/Fx/Props, PumpkinPreview, WeighStage marks, SeedCart and CartRoute, Lamp lights, chat config, tab Faces); out of scope: server logic (lens A runs in parallel) and DayMath (no client module requires it)
Completeness: every in-scope script read to its last line; Studio equals the mirror for all 32 scripts (djb2, bytes and Source-split line counts match the 2026-10-12T03:28:41Z manifest, checked by execute_luau); every line cited below re-read in Studio with script_read
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- nothing to judge: remote-audit 0 {handlers 7, callers 8, purchaseRegions 0}, exploit-lint 0, content-lint 0, schema-guard 0 (89926e7981727ccb unchanged), selene 0, stylua 0; 32 files, blocking 0

ISSUES: 5 (CRITICAL 0, HIGH 1, MEDIUM 2, LOW 2)

#1 [HIGH]: The weigh-in does not return the camera, the moment lock and the skip layer on every exit path
Location: StarterPlayer.StarterPlayerScripts.Client.WeighIn:46-65, 86, 224-292, 484-554, 711-715, 826-831   (mirror: StarterPlayer/StarterPlayerScripts/Client/WeighIn.luau same lines)
Expected: B4 "restored to Custom on every exit path, including errors, skips and respawn"; the walkthrough aborts when CameraType is still Scriptable 5 s after a moment; the Game Master's list: normal end, skip, error inside the moment, respawn, a second harvest queued, the moment lock.
Actual: normal end (timeline -> finish), skip (796-812), respawn before the end (826-831) and a queued second harvest (259-269) do restore Custom. Three paths do not:
  (a) startFull sets `_run` (518), the moment lock (519), holds the purse and steps the chip aside (522-523), shows the full-screen SkipButton (530) and sets CameraType Scriptable (536) before its only pcall (547-553), which covers the timeline alone. A throw in 519-546 (Stall.close, Satchel.close, Hud, setHidden, Sfx, Fx) leaves `_run` set with no timeline: ClientState.busy() stays true, so the bubble never shows, every slot prompt stays off, world taps, notices, the gift pop and the come-back beat never run; from 530 on the camera is also driven to the scale every frame. Only a tap on the skip layer (when 530 ran) or a respawn ends it.
  (b) finish sets `run.finished = true` (275) before `cleanup(run)` (277). If cleanup throws, done() never runs: no restoreCamera, `_run` never cleared, the lock never released, `_frame` left visible, and every later finish call returns at 272 — the respawn net (826-831) and the timeline's own error path (551) included. onRender keeps the Scriptable camera frozen at `run.saved` while the character walks out of view, and if cleanup threw before 245 the 1x1-scale SkipButton (TextButton, MomentGui DisplayOrder 40) keeps sinking every touch, so the thumbstick and jump stop working. Reset Character does not recover it; only a rejoin does.
  (c) afterFull starts the next queued full moment with `task.delay(delay, startFull, nextFull)` (267) and startFull never checks `_run`. A full harvest that lands inside that delay starts its own run; the delayed start then overwrites `_run`. The first run's timeline exits at its next waitUntil without finish, so its copy pumpkin stays on ScalePlatform, its opaque ScaleCount overlay (ZOffset 1) stays over the server's display with a frozen number, its RibbonPin stays, and the second run's `saved` is a mid-ease pose near the scale. Rare (the 0.5 s lock tail blocks new input for most of the window; it needs three or more quick weigh-ins queued ahead of the second full one), but permanent for the session when hit.
Impact: a live player on a phone can be left with a frozen camera, no bubble or prompts and a screen that swallows every touch, with no in-game way out. Today's rows do not throw on these lines (every Mutations row has fxKey and soundKey; every C1 Name exists), so the trigger is a future content row, an asset change or an engine error, but nothing in the structure guarantees the B4 contract.
Fix: luau-scripter — apply the six exact-string edits below: the end of a moment becomes an idempotent done(run) that every finish call reaches and that does not depend on cleanup (each step isolated), startFull runs its setup under pcall and refuses a second concurrent start, onRender gets a watchdog, and a respawn resets a leftover Scriptable camera.
Current code (edit 1 of 6, lines 46-65):
```lua
type Run = {
	weigh: Weigh,
	start: number,
	copy: Model?,
	base: CFrame,
	landing: CFrame,
	camFrom: CFrame,
	camTo: CFrame,
	saved: CFrame,
	ticks: number,
	ticksPlayed: number,
	overlay: SurfaceGui?,
	weightLabel: TextLabel?,
	pin: BillboardGui?,
	disabled: { [Instance]: boolean },
	coinsFlown: boolean,
	returnAt: number?,
	skipped: boolean,
	finished: boolean,
}
```
Replacement code (edit 1 of 6):
```lua
type Run = {
	weigh: Weigh,
	start: number,
	copy: Model?,
	base: CFrame,
	landing: CFrame,
	camFrom: CFrame,
	camTo: CFrame,
	saved: CFrame,
	ticks: number,
	ticksPlayed: number,
	overlay: SurfaceGui?,
	weightLabel: TextLabel?,
	pin: BillboardGui?,
	disabled: { [Instance]: boolean },
	coinsFlown: boolean,
	returnAt: number?,
	skipped: boolean,
	finished: boolean,
	closed: boolean, -- done ran: the camera, the lock and the skip layer are back
}
```
Current code (edit 2 of 6, line 86):
```lua
local SHOW_FORMAT = "Show_%d"
```
Replacement code (edit 2 of 6):
```lua
local SHOW_FORMAT = "Show_%d"
local WATCHDOG_SLACK_SECONDS = 2 -- a full moment still open this long past its return + ease is closed
```
Current code (edit 3 of 6, lines 224-292):
```lua
local function restoreCamera(run: Run)
	local camera = workspace.CurrentCamera
	camera.CFrame = run.saved
	camera.CameraType = Enum.CameraType.Custom
end

local function cleanup(run: Run)
	local shows = _shows
	for _, show in if shows then shows:GetChildren() else {} do
		setHidden(show, false, run.disabled)
	end
	for _, item in { run.overlay, run.pin, run.copy } :: { Instance? } do
		if item then
			item:Destroy()
		end
	end
	for name in _banners do
		setBanner(name, false)
	end
	for _, element in { _skip, _hint } :: { GuiObject? } do
		if element then
			element.Visible = false
		end
	end
	if not run.coinsFlown then
		Hud.releasePurse()
	end
	Hud.stepBack()
	ClientState.setHook(_frame, Attr.MomentKind, "")
end

local startFull: (Weigh) -> ()
local playQuick: (Weigh) -> ()

-- After a full moment: the quick ones queued behind it stamp 0.2 s apart, then the next full one.
local function afterFull()
	local delay = 0
	while _queue[1] and not _queue[1].full do
		task.delay(delay, playQuick, table.remove(_queue, 1) :: Weigh)
		delay += STAMP_GAP_SECONDS
	end
	local nextFull = table.remove(_queue, 1)
	if nextFull then
		task.delay(delay, startFull, nextFull)
	end
end

local function finish(run: Run, immediate: boolean)
	if run.finished then
		return
	end
	run.finished = true
	run.returnAt = os.clock()
	cleanup(run)
	local function done()
		restoreCamera(run)
		if _run == run then
			_run = nil
		end
		_frame.Visible = false
		ClientState.endMoment(MOMENT)
		afterFull()
	end
	if immediate then
		done()
	else
		task.delay(Motion.EaseCamSeconds, done)
	end
end
```
Replacement code (edit 3 of 6):
```lua
local function restoreCamera(run: Run)
	local camera = workspace.CurrentCamera
	camera.CFrame = run.saved
	camera.CameraType = Enum.CameraType.Custom
end

-- One step of a moment's exit, isolated: a failing step is reported and the others still run.
local function guarded(label: string, step: () -> ())
	local ok, err = pcall(step)
	if not ok then
		warn("WeighIn: " .. label .. " failed: " .. tostring(err))
	end
end

-- The moment's pieces leave. Cosmetic: each step is isolated, so one failure cannot block the rest.
local function cleanup(run: Run)
	guarded("show unhide", function()
		local shows = _shows
		for _, show in if shows then shows:GetChildren() else {} do
			setHidden(show, false, run.disabled)
		end
	end)
	for _, item in { run.overlay, run.pin, run.copy } :: { Instance? } do
		if item then
			item:Destroy()
		end
	end
	guarded("banners", function()
		for name in _banners do
			setBanner(name, false)
		end
	end)
	for _, element in { _skip, _hint } :: { GuiObject? } do
		if element then
			element.Visible = false
		end
	end
	guarded("purse", function()
		if not run.coinsFlown then
			Hud.releasePurse()
		end
	end)
	guarded("chip", Hud.stepBack)
	ClientState.setHook(_frame, Attr.MomentKind, "")
end

local startFull: (Weigh) -> ()
local playQuick: (Weigh) -> ()

-- After a full moment: the quick ones queued behind it stamp 0.2 s apart, then the next full one.
local function afterFull()
	local delay = 0
	while _queue[1] and not _queue[1].full do
		task.delay(delay, playQuick, table.remove(_queue, 1) :: Weigh)
		delay += STAMP_GAP_SECONDS
	end
	local nextFull = table.remove(_queue, 1)
	if nextFull then
		task.delay(delay, startFull, nextFull)
	end
end

-- The end that must always happen (B4: Custom on every exit path, including errors, skips and
-- respawn): the camera back to Custom, the full-screen skip layer gone, the run cleared and the
-- moment lock released, then the queue. Idempotent, and independent of cleanup succeeding.
local function done(run: Run)
	if run.closed then
		return
	end
	run.closed = true
	guarded("camera", function()
		restoreCamera(run)
	end)
	if _run == run then
		_run = nil
	end
	guarded("skip layer", function()
		if _skip then
			_skip.Visible = false
		end
		_frame.Visible = false
	end)
	ClientState.endMoment(MOMENT)
	guarded("queue", afterFull)
end

-- Ends a full moment: cleanup once, then done at once (immediate) or after the camera's ease back.
-- Every call reaches done, so a respawn during the ease, the watchdog or the timeline's error path
-- still returns the camera even when an earlier call already started the end.
local function finish(run: Run, immediate: boolean)
	if not run.finished then
		run.finished = true
		run.returnAt = os.clock()
		guarded("cleanup", function()
			cleanup(run)
		end)
	end
	if immediate then
		done(run)
	else
		task.delay(Motion.EaseCamSeconds, done, run)
	end
end
```
Current code (edit 4 of 6, lines 484-554):
```lua
function startFull(weigh: Weigh)
	local camera = workspace.CurrentCamera
	local mark = _cameraMark
	local landing = landingCFrame()
	local copy = copyFor(weigh)
	local diameter = PumpkinLook.diameterOf(weigh.lbs)
	local pull = W.CameraBaseStuds + diameter * W.CameraPerDiameterStuds
	local centre = landing.Position
		+ Vector3.new(0, Visual.BodyHeightStuds / 2 * PumpkinLook.scaleFor(weigh.lbs), 0)
	local display = _display
	local focus = if display then (centre + display.Position) / 2 else centre
	local eye = if mark
		then mark.Position - mark.CFrame.LookVector * pull
		else camera.CFrame.Position
	local run: Run = {
		weigh = weigh,
		start = os.clock(),
		copy = copy,
		base = if copy then copy:GetPivot() else landing,
		landing = landing,
		camFrom = camera.CFrame,
		camTo = CFrame.lookAt(eye, focus),
		saved = camera.CFrame,
		ticks = math.min(W.MaxTicks, math.max(1, weigh.lbs)),
		ticksPlayed = 0,
		overlay = nil,
		weightLabel = nil,
		pin = nil,
		disabled = {},
		coinsFlown = false,
		returnAt = nil,
		skipped = false,
		finished = false,
	}
	_run = run
	ClientState.beginMoment(MOMENT)
	Stall.close()
	Satchel.close()
	Hud.holdPurse()
	Hud.stepAside()
	_count += 1
	ClientState.setHook(_frame, Attr.MomentKind, "Full")
	ClientState.setHook(_frame, Attr.MomentCount, _count)
	ClientState.setHook(_frame, Attr.LastRibbons, #weigh.rungs)
	_frame.Visible = true
	if _skip then
		_skip.Visible = true
	end
	local shows = _shows
	for _, show in if shows then shows:GetChildren() else {} do
		setHidden(show, true, run.disabled)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	Sfx.play("Harvest")
	if weigh.mutation then
		Sfx.play(weigh.mutation.soundKey)
	end
	local ref = ClientState.slotRef(weigh.slot)
	if ref and ref.soil then
		local soilTop = ref.soil.Position + Vector3.new(0, ref.soil.Size.Y / 2, 0)
		Fx.burst("DirtPuff", soilTop, nil)
		Fx.burst("LeafBurst", soilTop, nil)
	end
	task.spawn(function()
		local ok, err = pcall(timeline, run)
		if not ok then
			warn("WeighIn: the weigh-in stopped early: " .. tostring(err))
			finish(run, true)
		end
	end)
end
```
Replacement code (edit 4 of 6):
```lua
-- The setup of a full moment, run under startFull's guard.
local function beginFull(weigh: Weigh)
	local camera = workspace.CurrentCamera
	local mark = _cameraMark
	local landing = landingCFrame()
	local copy = copyFor(weigh)
	local diameter = PumpkinLook.diameterOf(weigh.lbs)
	local pull = W.CameraBaseStuds + diameter * W.CameraPerDiameterStuds
	local centre = landing.Position
		+ Vector3.new(0, Visual.BodyHeightStuds / 2 * PumpkinLook.scaleFor(weigh.lbs), 0)
	local display = _display
	local focus = if display then (centre + display.Position) / 2 else centre
	local eye = if mark
		then mark.Position - mark.CFrame.LookVector * pull
		else camera.CFrame.Position
	local run: Run = {
		weigh = weigh,
		start = os.clock(),
		copy = copy,
		base = if copy then copy:GetPivot() else landing,
		landing = landing,
		camFrom = camera.CFrame,
		camTo = CFrame.lookAt(eye, focus),
		saved = camera.CFrame,
		ticks = math.min(W.MaxTicks, math.max(1, weigh.lbs)),
		ticksPlayed = 0,
		overlay = nil,
		weightLabel = nil,
		pin = nil,
		disabled = {},
		coinsFlown = false,
		returnAt = nil,
		skipped = false,
		finished = false,
		closed = false,
	}
	_run = run
	ClientState.beginMoment(MOMENT)
	Stall.close()
	Satchel.close()
	Hud.holdPurse()
	Hud.stepAside()
	_count += 1
	ClientState.setHook(_frame, Attr.MomentKind, "Full")
	ClientState.setHook(_frame, Attr.MomentCount, _count)
	ClientState.setHook(_frame, Attr.LastRibbons, #weigh.rungs)
	_frame.Visible = true
	if _skip then
		_skip.Visible = true
	end
	local shows = _shows
	for _, show in if shows then shows:GetChildren() else {} do
		setHidden(show, true, run.disabled)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	Sfx.play("Harvest")
	if weigh.mutation then
		Sfx.play(weigh.mutation.soundKey)
	end
	local ref = ClientState.slotRef(weigh.slot)
	if ref and ref.soil then
		local soilTop = ref.soil.Position + Vector3.new(0, ref.soil.Size.Y / 2, 0)
		Fx.burst("DirtPuff", soilTop, nil)
		Fx.burst("LeafBurst", soilTop, nil)
	end
	task.spawn(function()
		local ok, err = pcall(timeline, run)
		if not ok then
			warn("WeighIn: the weigh-in stopped early: " .. tostring(err))
			finish(run, true)
		end
	end)
end

-- One full moment at a time: a start while one runs (a queued start racing a fresh harvest) waits
-- at the front of the queue. A setup that throws ends at once, so nothing it changed (the camera,
-- the lock, the skip layer, the purse, the chip) stays behind.
function startFull(weigh: Weigh)
	if _run ~= nil then
		table.insert(_queue, 1, weigh)
		return
	end
	local ok, err = pcall(beginFull, weigh)
	if not ok then
		warn("WeighIn: the weigh-in could not start: " .. tostring(err))
		local started = _run
		if started then
			finish(started, true)
		elseif weigh.copy then
			weigh.copy:Destroy() -- the claimed proxy never flew
		end
	end
end
```
Current code (edit 5 of 6, lines 711-715, inside WeighIn.onRender):
```lua
	local run = _run
	if run == nil then
		return
	end
	local t = now - run.start
```
Replacement code (edit 5 of 6):
```lua
	local run = _run
	if run == nil then
		return
	end
	local t = now - run.start
	if t > W.ReturnAtSeconds + Motion.EaseCamSeconds + WATCHDOG_SLACK_SECONDS then
		warn("WeighIn: a weigh-in outlived its return; it was closed")
		finish(run, true)
		return
	end
```
Current code (edit 6 of 6, lines 826-831, inside WeighIn.init):
```lua
	localPlayer.CharacterAdded:Connect(function()
		local run = _run
		if run then
			finish(run, true) -- a respawn ends the moment at once; the camera goes back to Custom
		end
	end)
```
Replacement code (edit 6 of 6):
```lua
	localPlayer.CharacterAdded:Connect(function()
		local run = _run
		if run then
			finish(run, true) -- a respawn ends the moment at once; the camera goes back to Custom
		elseif workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable then
			-- only WeighIn scripts this camera, so Scriptable with no moment running is a leftover
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		end
	end)
```
Verification after the fix (playtester / computer-player, Client datamodel): a normal full weigh-in, a skip at about 1 s and a Reset Character at about 1.5 s each end with `workspace.CurrentCamera.CameraType == Enum.CameraType.Custom`, `MomentGui.WeighIn.Visible == false`, `MomentGui.WeighIn.SkipButton.Visible == false` and MomentKind "" within 4 s; the bubble shows again at the next plot.

#2 [MEDIUM]: The gift pop can open over onboarding step 3 (the scripter's issue #3; the Game Master's decision)
Location: StarterPlayer.StarterPlayerScripts.Client.Satchel:452-469   (mirror: StarterPlayer/StarterPlayerScripts/Client/Satchel.luau:452)
Expected: A4 puts the Day-1 gift pop (about 2 min) after the stall buy and replant that take TutorialStep to 6 (60-90 s); the Game Master: hold the pop until TutorialStep 6 in a player's first session.
Actual: onSecond pops once the session is 60 s old, PumpkinsSold >= 1 and the player has been idle 3 s, so a new player who pauses 3 s after the first weigh-in (TutorialStep 3, trail to the stall) gets the Gift satchel over the trail; reaching the stall then closes it (one-panel rule), as the scripter saw in session 3.
Impact: two competing calls to action in a brand-new player's first two minutes.
Fix: luau-scripter — replace Satchel.onSecond: hold the pop while TutorialStep < Balance.Tutorial.DoneStep and drop a welcome-back pop timer that fell inside onboarding. TutorialStep is the saved first-session signal, so the hold covers the first session and any return visit that has not replanted yet (the same competing-guidance case); once onboarding is done the A4 rule runs unchanged, and the Gift tab's dot still shows the gift meanwhile.
Current code:
```lua
-- Once per server second: the gift pop rule (A4), once per session.
function Satchel.onSecond()
	if _popped or not ClientState.giftReady() or not ClientState.canAct() then
		return
	end
	if ClientState.busy() or ClientState.openPanelName() ~= nil then
		return
	end
	local Gift = Balance.Gift
	local afterWelcome = _popAfter ~= nil and os.clock() >= _popAfter
	local settled = ClientState.sessionSeconds() >= Gift.PopMinSessionSeconds
		and ClientState.sold() >= 1
		and ClientState.idleSeconds() >= Gift.PopIdleSeconds
	if afterWelcome or settled then
		_popped = true
		Satchel.open("Gift", 0)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- Once per server second: the gift pop rule (A4), once per session. While onboarding runs
-- (TutorialStep below Balance.Tutorial.DoneStep: the plant, weigh, stall buy and replant) the pop
-- waits, so it never competes with the trail to the stall and back; the Gift tab's dot still shows
-- the gift. TutorialStep is saved, so a return visit that has not replanted yet waits the same way;
-- once onboarding is done the A4 rule runs unchanged.
function Satchel.onSecond()
	if _popped or not ClientState.giftReady() or not ClientState.canAct() then
		return
	end
	if ClientState.step() < Balance.Tutorial.DoneStep then
		_popAfter = nil -- a welcome back during onboarding does not pop later; the idle rule does
		return
	end
	if ClientState.busy() or ClientState.openPanelName() ~= nil then
		return
	end
	local Gift = Balance.Gift
	local afterWelcome = _popAfter ~= nil and os.clock() >= _popAfter
	local settled = ClientState.sessionSeconds() >= Gift.PopMinSessionSeconds
		and ClientState.sold() >= 1
		and ClientState.idleSeconds() >= Gift.PopIdleSeconds
	if afterWelcome or settled then
		_popped = true
		Satchel.open("Gift", 0)
	end
end
```
Verification: a fresh Memory-mode session that idles 5 s after the first weigh-in keeps `SatchelGui.Satchel` OpenTab "" until TutorialStep reads 6, then (idle 3 s) OpenTab "Gift".

#3 [MEDIUM]: ButtonFeel's hover restore paints a selected satchel tab back to the unselected colour
Location: StarterPlayer.StarterPlayerScripts.Client.ButtonFeel:75-104 with Client.Satchel:33, 294-316, 634-640   (mirror: StarterPlayer/StarterPlayerScripts/Client/ButtonFeel.luau:91 and Client/Satchel.luau:306, 634)
Expected: the selected tab's Face and BottomCover are #f3e3c3 with ink text, the others #6e4527 with light text (handoff section 5; Satchel.selectTab).
Actual: ButtonFeel stores `rest = Face.BackgroundColor3` on MouseEnter (91) and tweens the Face back to `rest` on MouseLeave (99-101). Hover an unselected tab (rest = #6e4527), click it (selectTab paints the Face #f3e3c3 at 306), move off: the Face goes back to #6e4527 while its BottomCover stays #f3e3c3 and its label turns ink with no outline, so the selected tab reads as unselected with low-contrast text. Deterministic for every mouse click on an unselected tab followed by moving off it (a click inside Ui.ButtonHoverSeconds, 0.12 s, also lets the running hover tween overwrite selectTab's colour before the leave). On touch, if the engine fires MouseEnter for the touch, the same tween race applies to a short tap. Studio check: the four tabs (TextButton) each have a Face with a BottomCover and no UiSkipAnim; no other button has a presenter-written Face colour (the Stall buy buttons and the bubble's NewPlot disc change transparency only).
Impact: the satchel's tab state looks wrong after every mouse click on a tab, and possibly on phones.
Fix: luau-scripter — mark the four tabs UiSkipAnim (ButtonFeel's designed escape hatch, handoff section 0) and play UiTap in Satchel's tab handler; Satchel.init runs before ButtonFeel.init (B9 order), so ButtonFeel skips them when it wires.
Current code (edit 1 of 2, Satchel line 33):
```lua
local PANEL = "Satchel"
```
Replacement code (edit 1 of 2):
```lua
local PANEL = "Satchel"
local SKIP_FEEL_ATTRIBUTE = "UiSkipAnim" -- ButtonFeel leaves a button with this attribute alone (handoff 0)
```
Current code (edit 2 of 2, Satchel lines 634-640, inside Satchel.init):
```lua
	for _, name in TABS do
		local button = need(_tabs, name .. "Tab", "GuiButton")
		setText(button, "Label", ClientState.copy("Tab" .. name))
		button.Activated:Connect(function()
			selectTab(name)
		end)
	end
```
Replacement code (edit 2 of 2):
```lua
	for _, name in TABS do
		local button = need(_tabs, name .. "Tab", "GuiButton")
		-- Satchel owns the tab faces' colours (selected / unselected); ButtonFeel's hover would put a
		-- stale colour back on MouseLeave, so it skips the tabs and the tap sound plays here.
		button:SetAttribute(SKIP_FEEL_ATTRIBUTE, true)
		setText(button, "Label", ClientState.copy("Tab" .. name))
		button.Activated:Connect(function()
			Sfx.play("UiTap")
			selectTab(name)
		end)
	end
```
Verification (not confirmed statically for touch): desktop play, hover IndexTab for 0.5 s, click, move off; `PlayerGui.SatchelGui.Satchel.Tabs.IndexTab.Face.BackgroundColor3` must read #f3e3c3 (today it reads #6e4527). Repeat with taps on a phone.

#4 [LOW]: A quick weigh-in's coin flight releases a purse that a full weigh-in holds
Location: StarterPlayer.StarterPlayerScripts.Client.WeighIn:558, 585-588, 607-609   (mirror: StarterPlayer/StarterPlayerScripts/Client/WeighIn.luau:609)
Expected: A2: during a full moment the purse holds until its coins fly at 2.4 s.
Actual: playQuick ends its 0.5 s coin flight with Hud.releasePurse (609). afterFull starts a queued full moment 0.2 s after the last queued quick stamp (263-267), and a player can also weigh a second ripe pumpkin within 0.5 s of a quick one (Garden_Harvest cooldown 0.4 s, reach 16 studs), so the quick flight releases the purse the full moment holds and the purse counts the full moment's coins before they fly.
Impact: cosmetic; the coins-into-the-purse beat of that full weigh-in is spoiled.
Fix: luau-scripter — release only when no full moment runs (a full moment releases with its own coin flight or in its cleanup). Three exact-string edits:
Current code (edit 1 of 3, line 558):
```lua
function playQuick(weigh: Weigh)
```
Replacement code (edit 1 of 3):
```lua
-- A quick moment hands the purse back only when no full moment holds it: a full moment that
-- started meanwhile releases it with its own coin flight (2.4 s) or in its cleanup.
local function releaseIfIdle()
	if _run == nil then
		Hud.releasePurse()
	end
end

function playQuick(weigh: Weigh)
```
Current code (edit 2 of 3, lines 585-588):
```lua
	if soil == nil then
		Hud.releasePurse()
		return
	end
```
Replacement code (edit 2 of 3):
```lua
	if soil == nil then
		releaseIfIdle()
		return
	end
```
Current code (edit 3 of 3, line 609):
```lua
	Fx.fly(from, Hud.purseIcon(), nil, QUICK_COIN_SPRITES, W.CoinFlySeconds, Hud.releasePurse)
```
Replacement code (edit 3 of 3):
```lua
	Fx.fly(from, Hud.purseIcon(), nil, QUICK_COIN_SPRITES, W.CoinFlySeconds, releaseIfIdle)
```

#5 [LOW]: Five client modules exceed B9's "about 600 lines" (the scripter's issue #2)
Location: Client.WeighIn 838, Client.PatchView 748, Client.ActionBubble 688, Client.Satchel 663, Client.ClientState 658 lines (Source split)
Expected: B9 "each at most about 600 lines"; playtester Test 2 "no module over about 600 lines".   Actual: five modules over (the other 10 and FairClient are under).
Impact: none at runtime; Test 2 can fail a build this review passes.
Fix: architect — record the five Drop 1 sizes as accepted in B9 / the Test 2 manifest (the scripter proposes WeighQueue and PlotSigns splits for Drop 2); no code change now.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (server lens); the client only prompts — Client.Satchel:247 PromptGamePassPurchase only when Pass_<Key> is false, :249 PromptProductPurchase only when DataState is Ready, both pcall — and has no purchase-finished connection (the only one is the server's MonetizationService:386); PurchaseThanks / PassActive notices are presentation after the server's grant.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable, no paid random items or paid trading (mutations roll from real age at harvest; products are fixed coin bags and a growth token; passes are fixed effects).
- Free text between players: none; 0 TextBox in StarterGui, ReplicatedStorage, Workspace, ServerStorage and StarterPlayer; NPC bubbles come only from Content.Lines and filled Content.Messages rows through TextChatService:DisplayBubble (FairLife:152-172); another player's DisplayName appears only inside the four Shout* templates (Notify:259-264); ChatVersion TextChatService, BubbleChatConfiguration.Enabled true.
- Client-supplied amount/reward/position/outcome: none; the 8 call sites send a slot index, a Content.Crops index or nothing, identical to v1 (db7a338 GardenController:1549-1603) and to the handler signatures.

VERIFIED CORRECT:
- Security: every call site is a literal `Remotes.<Name>:FireServer` on ClientState.Remotes (resolved by WaitForChild + IsA("RemoteEvent"), ClientState:119-140): Garden_Plant(slot, crop index) ActionBubble:342 and Satchel:140; Garden_Water/Boost/Harvest(slot) ActionBubble:348/354/360; Shop_BuySlot() :366; Shop_BuySeed(crop index) Stall:238; Gift_Claim() Satchel:619. Each mirrors the server rule first (ClientState.canPlant/canWater/canBoost/canWeigh/canBuySlot, withinReach on Garden.ReachStuds 16 >= the 12-stud focus range, Stall.canBuy) and shows a result only from an attribute or a notify; nothing on the client decides a weight, coin, ribbon, mutation, stock, unlock or tutorial step. Ui_Notify has one listener (Notify:305): whole index 1..24, a-d nil or finite, a DisplayName required on Shout* and ignored elsewhere (same as v1 onNotify, db7a338 GardenController:1449-1497), an unfillable placeholder drops the message; no notify fires a remote. A Robux prompt comes only from a Treat card's BuyButton; TreatButton, the pass sign and E only open the Treats tab.
- Data: no DataStore, profile or schema code on the client; PumpkinLook and RibbonLadder are pure and frozen; RibbonLadder.nextAbove always returns a rung (no divide by nil in GoalPicker).
- Memory and lifecycle: all five ScreenGuis ResetOnSpawn=false, so GUI references survive respawn; every connection is made once at init (CharacterAdded only at PatchView:728 and WeighIn:826; no per-open or per-character connections); ClientState.bindSlots disconnects before rebinding (504-529); cards, rows and treats are cloned once; pools are bounded (Fx bursts 4 per key, FloatText by peak use, 16 trail dots, Sfx 2 per one-shot key + 6 spots, the CartWheels loop stopped and destroyed when the cart stops, SeedCart:121-139); infinite float tweens are cancelled with their element (Hud:317-325, ActionBubble:197-212, PatchView:382-391 and 422-431, Satchel:387-392); the 18 Lamp lights breathe on purpose; facts clear on every Harvest; welcome-back entries expire after 30 s; the normal end, skip, respawn before the end and a queued second harvest restore Custom (WeighIn:271-292, 796-812, 826-831, 259-269). Proxies: the server model is hidden with LocalTransparencyModifier (PatchView:109-117), restored on drop and unbind, re-hidden on Runtime.Pumpkins.ChildAdded; the claimed proxy's server model becomes the scale show (GardenService:1592-1603 renames and reparents the same instance before the notifies) and is unhidden by the full moment's cleanup or the quick moment's 0.7 s timer. Spawn view (PatchView:578-599) writes CFrame once per spawn, only while CameraType is Custom, and never changes CameraType; only WeighIn and PatchView touch the camera. Render-stall fallback (FairClient:193-209): the render step (PreRender) runs before Heartbeat (PostSimulation) in every frame, so lastRender is fresh whenever it ran — no double run — and during a stall the camera module's render step is stopped too, so nothing fights.
- Cross-system: the require graph of the 16 scripts is acyclic; every Balance key, Content.Copy/Lines key and Portraits.Items key the client reads exists; the C1 Names the client needs exist (ClientState.need errors otherwise; ModulesStarted 15 in the scripter's sessions); test hooks are attributes only (GoalChip, Bubble, WeighIn, Stall, Satchel, ClientFx.Trail, FairNpc LastLineKey, SeedCart Phase, Proxy AwayGainLbs), never visible text. 91 ProximityPrompts, all Style Custom; the 90 slot prompts are Enabled=false in the place, PatchView.refOf disables the own ones and ActionBubble.setPrompts (221-230) enables only the focused own slot's; no server script writes a prompt. Bubble clamp (ActionBubble:483-535) at 844x390 (ActionGui area 844x332): bubble 96 px, pushed to y 8-104 above the move zone (from 110) and to 48-144 above the jump square (from 152); with a 21 px home-indicator inset 8-98 above 103. Fact buffer matches the server order (GardenService:1608-1627: WeighSlot, RibbonEarned x n, PersonalBest, FairRecord, IndexNew, FirstWeighIn, RowComplete, Harvest last, no yield) and the A2 full/quick rule; the queue caps full entries at QueueMax 2. SeedCart.phaseAt (66-88) is B9's formula on NextRestockAt = (window + 1) x 300 (ShopService:143); CartRoute RouteIndex 1..7. GoalPicker: candidates, 60 s hold, done lines held for the moment lock, come-back conditions and tap actions per A5.
- Conventions: --!strict on 16 of 16 client scripts; task.* only (the wait/spawn/delay greps match only event :Wait() and task.*); Instance.new then Parent; tunables in Balance and presentational numbers as named module constants; no rbxassetid literal (ids come from Balance, Portraits and NpcAnimations); descriptive names; one module per system. The 12 current-code blocks in this report each occur exactly once in their Source, and all 12 replacements applied to scratch copies of WeighIn and Satchel pass the game's StyLua and Selene configs (0 errors, 0 warnings, 0 parse errors).
- Performance: per frame — the bubble, at most 5 proxies, the camera during moments, 2 bunting lines, the cart (10 parts, BulkMoveTo while visible), NPC steps only while fading, strolling or turning; per second — tags (<= 30 models), the refill ring, goals, the cart road, the gift pop, the keeper; emitters pooled, continuous rates inside B13 during play (the owner's show emitters are disabled while the moment runs).
- Calm and honest: Treats rows show portrait, name, blurb and "R$ {robux}" or Owned, no timer and no "best value"; the cart road shows progress, never a number; Satchel and Stall CloseButton 59x59 px against BuyButton 149x62 / 135x65 px at the same scale (min 44 px), NoticeCard close 59 px; the count-up is linear over WeighIn.CountSeconds to the server's lbs; the copy carries its mutation look and FX from the lift (WeighIn copyFor:203-218), never a reveal; the Index shows faded real art, never odds or silhouettes.
- Not confirmed: real input and tweens (E/R/F through Style Custom prompts, bubble and world taps, every pop and slide) — the scripter's Studio viewport did not render; the computer-player walkthrough with real input confirms them. Touch MouseEnter/MouseLeave behaviour behind #3 — a phone check. The bubble at 844x390 device view (Test 5) and in portrait: StarterGui.ScreenOrientation is Sensor, and in portrait the jump square (180 x ViewportSize.Y / 390, about 390 px) pushes the bubble into the upper half — safe, untested. The cart's unload crates and the welcome-back floats (scripter #4) — playtester at NextRestockAt and with a seeded DevHooks Rejoin. DisplayBubble on NPC heads and the four NpcAnimations ids loading (Test 6 PreloadAsync). A strict type-check of the 16 scripts (no analyzer in the repo; Script Analysis is not readable through the MCP).

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #4 in one WeighIn change (both in WeighIn; #4's helper sits above playQuick, clear of #1's edits), then #2 and #3 in one Satchel change (independent of WeighIn), then mirror + mirror-gate and a FOCUSED re-review of WeighIn and Satchel; #5 is an architecture note with no code.

VERDICT: NEEDS FIXES
