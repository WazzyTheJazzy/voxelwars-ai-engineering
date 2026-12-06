--!strict
-- LoadingScreen: the loading programme at the join (architecture-v2-drop4-1 A2-A6, Scripts Detail;
-- the experience handoff 143, section 2). It runs once per join from ReplicatedFirst and drives the
-- experience-designer's two ScreenGuis there, LoadingBackdrop and LoadingGui, by the handoff's
-- Names (the built tree is the truth: each row's label is NameLabel).
-- 1. The cap first: leave("Cap") is scheduled at HARD_CAP_SECONDS before anything can fail, and
--    everything after it runs inside pcall. Studio only, this script's own DevSkipLoading attribute
--    leaves at once ("Dev") and DevLoadingIgnoreLoaded never treats the game as loaded (the cap's
--    drill). They sit on the script because ReplicatedFirst's own attributes never reach a client.
-- 2. show(): PlayerGui (waited for, never forever), LoadingBackdrop then LoadingGui parented with
--    the Splash showing (text and colour only), and only then RemoveDefaultLoadingScreen. The
--    backdrop is owned the moment it is parented, so a failure after it still takes it down.
-- 3. The Skip from SKIP_AFTER_SECONDS: it pops in (PressScale from Loading.SkipPopFrom on the pop
--    token) and is the gamepad's selection while it shows. Activated (touch, mouse), Enter or
--    Space, gamepad A or B (the character's jump binding marks them processed; only typing in a
--    TextBox keeps them from skipping), never Escape. After game.Loaded it leaves at once; before,
--    the Plain card hides the programme until Loaded fires (then "Skip") or the cap.
-- 4. loadConfig(): Shared, Config and FairShowcase's modules, each waited for with the time left
--    to the cap. Then the layout step (arrange: Wide or Tall by the safe area's aspect, the Fit
--    scale, the arrangement's cap and places), the rows (FairShowcase.programmeAt on the season
--    clock: server time plus the Studio-only SeasonClockOffset, drawn again when that changes),
--    and the programme settles in over the Splash. A frame later the Skip moves to the programme's
--    bottom-right corner at the Fit scale, and the overflow rule hides any row whose bottom passes
--    the Skip's top, with its dot. With no config the Splash stays until the screen leaves.
-- 5. Each row's picture and icon preload as ImageLabels (LoadingGui.Preload), never strings. The
--    lead shows its row's icon (Glyph) until its picture arrives, then cross-fades it in. Every
--    Loading.LeadCycleSeconds it moves on to the next row shown: the picture cross-fades through
--    PictureNext on the ease-cam token (Sine InOut), and the words, the dot and the row's outline
--    swap at Loading.LeadSwapAt of it.
-- 6. Until game.Loaded the progress track shimmers (Loading.ShimmerSeconds, Sine InOut). At
--    Loaded: "Almost there", then the first-minute preload (firstMinute: the NPC animations and
--    the folk walk as Animations, the arrival's Sounds unparented, StarterGui's first-minute guis,
--    the Map's arrival zones, and the ReplicatedStorage.Assets templates the arrival clones its
--    people, pumpkins, trail, badges and faces from), its progress honest: n of N items, then the
--    request queue's quiet as one more step, the fill counting up on the count token, full with
--    "Ready" only once every wait is met, never parked short of full (fix round 7).
-- 7. leave("Ready") once every wait is met: the preload done or Loading.PreloadSeconds since
--    Loaded; FairClient started (ModulesStarted above 0) or Loading.ClientWaitSeconds since
--    Loaded; and ContentProvider.RequestQueueSize at 0 for Loading.QueueQuietSeconds in a row, so
--    the world's meshes and textures, which the engine keeps fetching after Loaded, are in, or
--    else Loading.QueueWaitMaxSeconds since the first two held, whatever the queue (a live
--    server's queue also carries other players' avatars as they join; fix 7b). Then the full fill
--    shows its count, and the programme, once drawn (the Splash does not count), stays up
--    Loading.MinProgrammeSeconds (fix round 7). A Skip and the cap wait for neither.
-- leave(by) runs once and cannot error: Phase "Leaving", LoadingGui off at once (the words and the
-- Skip go first), the backdrop lifts over Loading.FadeSeconds (Quad In: mostly opaque through its
-- first half, while the engine still builds the world, fix 7c) and lets every tap and click through
-- to the HUD and the world from the start, then Phase "Done" (FairClient's Loading moment ends on
-- it) and both guis are destroyed.
-- Accessibility (A6): text is authored at fixed sizes; at PreferredTextSize Larger and Largest
-- every row drops its when line; ReducedMotionEnabled makes every tween 0 s or skipped (the lead
-- swaps at once, the shimmer rests still at Loading.ShimmerRestAt of the track, the Skip shows
-- without its pop, the leave is instant); PreferredTransparency scales the backgrounds of the
-- lead's chip, its dots and the rows' outlines, never the scrim. Silent: it plays no sound.
-- Test hooks on this script (Content.Attributes' names, written before Content can arrive):
-- LoadingPhase, ClosedBy, ShownSeconds, Rows (the rows shown), FirstRow, PreloadDone,
-- PreloadTotal, and at the leave ProgrammeSeconds (the programme's own time up), LeaveQueue (the
-- request queue then), LeaveQuietSeconds (how long it had read 0) and LeaveQueueWaited ("quiet" or
-- "timeout": how the queue's wait ended; "" when it had not); on LoadingGui its Phase, and on the
-- Programme its Arrangement.
-- Its only tunables are the two boot literals below; every other number is 0 or 1 (counts,
-- indexes, transparency ends) or comes from Balance or the gui.

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local HARD_CAP_SECONDS = 15 -- the screen always leaves by then, whatever else happens
local SKIP_AFTER_SECONDS = 1 -- the Skip button shows from then

local startedAt = os.clock()

local BACKDROP, LOADING_GUI = "LoadingBackdrop", "LoadingGui"
local SHARED, CONFIG = "Shared", "Config"
local CONFIG_MODULES = { "Balance", "Content", "Portraits" }
local SHARED_MODULES = { "SeasonCalendar", "DayMath", "FairRules", "FairShowcase" }
local FAIR_CLIENT, MAP, ASSETS = "FairClient", "Map", "Assets"
local DEV_SKIP, DEV_IGNORE_LOADED = "DevSkipLoading", "DevLoadingIgnoreLoaded"
local GUI_PHASE = "Phase" -- Content.Attributes.Phase on LoadingGui, read by FairClient
local HOOK = table.freeze({
	Phase = "LoadingPhase",
	ClosedBy = "ClosedBy",
	ShownSeconds = "ShownSeconds",
	Rows = "Rows",
	FirstRow = "FirstRow",
	PreloadDone = "PreloadDone",
	PreloadTotal = "PreloadTotal",
	ProgrammeSeconds = "ProgrammeSeconds",
	LeaveQueue = "LeaveQueue",
	LeaveQuietSeconds = "LeaveQuietSeconds",
	LeaveQueueWaited = "LeaveQueueWaited",
})
local PHASE = table.freeze({
	Splash = "Splash",
	Programme = "Programme",
	Plain = "Plain",
	Leaving = "Leaving",
	Done = "Done",
})
local CLOSED = table.freeze({ Ready = "Ready", Skip = "Skip", Cap = "Cap", Dev = "Dev" })
local QUEUE_WAITED = table.freeze({ Quiet = "quiet", Timeout = "timeout" }) -- how its wait ended
local SKIP_KEYS: { [Enum.KeyCode]: boolean } = {
	[Enum.KeyCode.Return] = true,
	[Enum.KeyCode.KeypadEnter] = true,
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.ButtonA] = true,
	[Enum.KeyCode.ButtonB] = true,
}
local LARGE_TEXT = { "Larger", "Largest" } -- PreferredTextSize names that drop a row's when line
local ROW_PATTERN, DOT_PATTERN = "^Row(%d+)$", "^Dot(%d+)$"
local SLOT_FORMAT = "Slot%02d"
local ASSET_FORMAT = "rbxassetid://%d"
local ASSET_ID_PATTERN = "(%d+)$"
local PORTRAIT_KEY = "PortraitKey"
local ARRANGEMENT, TALL_BELOW, MAX_SCALE = "Arrangement", "TallBelowAspect", "MaxScale"
local WIDE, TALL = "Wide", "Tall"
local REFERENCE, MAX_SIZE, POSITION, SIZE = "Reference", "MaxSize", "Position", "Size"
local CONFIG_PENDING, CONFIG_READY, CONFIG_FAILED = "Pending", "Ready", "Failed"
local OPAQUE, CLEAR = 0, 1 -- transparency ends
local IMAGE_FADED, STROKE_FADED = "ImageTransparency", "Transparency"
local FOREVER = -1 -- a tween's RepeatCount that never ends

type SkipAuthored = { min: Vector2, max: Vector2, textSize: number }

local Balance = nil :: any -- the shared config, once it arrives (loadConfig)
local Content = nil :: any
local FairShowcase = nil :: any

local localPlayer = Players.LocalPlayer

local _left, _finished = false, false
local _shown = false
local _loaded = false
local _loadedAt = 0
local _plain = false
local _skipShown = false
local _configState = CONFIG_PENDING
local _firstMinuteStarted = false
local _preloadDone, _preloadTotal = 0, 0
local _programmeAt: number? = nil -- os.clock() once the programme is drawn (not the Splash)
local _quietSince: number? = nil -- os.clock() since RequestQueueSize has read 0 (nil above 0)
local _heldAt: number? = nil -- os.clock() once the preload and FairClient conditions both held
local _queueWaited = "" -- how the queue's wait ended (QUEUE_WAITED), "" until it has
local _complete = false -- every wait met: the fill is full and reads "Ready"
local _completeAt = 0 -- os.clock() when it completed
local _backdrop: ScreenGui? = nil
local _gui: ScreenGui? = nil
local _connections: { RBXScriptConnection } = {}
local _tweens: { Tween } = {}
local _authored: { [Instance]: { [string]: number } } = {}
local _authoredSize: UDim2? = nil -- the Programme's authored Size: the safe area less its margins
local _skipAuthored: SkipAuthored? = nil -- the Skip's authored size limits and text size
local _fit = 1 -- the layout step's last Fit scale
local _layoutToken = 0
local _rows: { any } = {}
local _shownRows = 0
local _leadIndex = 0
local _leadSince = 0
local _swapToken = 0
local _ready: { [string]: boolean } = {} -- asset ids whose preload reported Success
local _crossfade: Tween? = nil
local _shimmer: Tween? = nil
local _fill: Tween? = nil

local function timeLeft(): number
	return HARD_CAP_SECONDS - (os.clock() - startedAt)
end

local function setHook(name: string, value: any)
	pcall(function()
		script:SetAttribute(name, value)
	end)
end

-- A Studio-only dev hook, read off this script (an instance's attributes replicate with it).
local function devFlag(name: string): boolean
	return RunService:IsStudio() and script:GetAttribute(name) == true
end

local function child(parent: Instance?, name: string): Instance?
	return if parent then parent:FindFirstChild(name) else nil
end

local function guiChild(parent: Instance?, name: string): GuiObject?
	local found = child(parent, name)
	return if found and found:IsA("GuiObject") then found else nil
end

local function labelChild(parent: Instance?, name: string): TextLabel?
	local found = child(parent, name)
	return if found and found:IsA("TextLabel") then found else nil
end

local function imageChild(parent: Instance?, name: string): ImageLabel?
	local found = child(parent, name)
	return if found and found:IsA("ImageLabel") then found else nil
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setShown(element: GuiObject?, shown: boolean)
	if element and element.Visible ~= shown then
		element.Visible = shown
	end
end

local function programme(): Instance?
	return child(_gui, "Programme")
end

local function lead(): Instance?
	return child(programme(), "Lead")
end

local function list(): Instance?
	return child(programme(), "List")
end

local function shimmerBar(): GuiObject?
	return guiChild(child(child(programme(), "Footer"), "Progress"), "Shimmer")
end

local function reducedMotion(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on == true
end

-- A tween's info, or nil when it should not move: reduced motion, no time, or no config yet.
local function motion(
	seconds: number?,
	style: Enum.EasingStyle,
	direction: Enum.EasingDirection
): TweenInfo?
	if seconds == nil or seconds <= 0 or reducedMotion() then
		return nil
	end
	return TweenInfo.new(seconds, style, direction)
end

-- The lead's cross-fade (the ease-cam token, Sine InOut), or nil when it should not move.
local function easeCam(animate: boolean): TweenInfo?
	if not animate or Balance == nil then
		return nil
	end
	return motion(Balance.Motion.EaseCamSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
end

local function play(node: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(node, info, goal)
	table.insert(_tweens, tween)
	tween:Play()
	return tween
end

-- The phase, on the script's hook and on LoadingGui (FairClient's Loading moment reads "Done").
local function setPhase(phase: string)
	setHook(HOOK.Phase, phase)
	local gui = _gui
	if gui then
		pcall(function()
			gui:SetAttribute(GUI_PHASE, phase)
		end)
	end
end

-- Fades ----------------------------------------------------------------------------------------

-- Every fading property of root and its descendants as authored, so a fade can return to it.
local function record(root: Instance)
	for _, node in { root, table.unpack(root:GetDescendants()) } do
		local values: { [string]: number } = {}
		if node:IsA("GuiObject") then
			values.BackgroundTransparency = node.BackgroundTransparency
			if node:IsA("TextLabel") or node:IsA("TextButton") then
				values.TextTransparency = node.TextTransparency
				values.TextStrokeTransparency = node.TextStrokeTransparency
			elseif node:IsA("ImageLabel") or node:IsA("ImageButton") then
				values[IMAGE_FADED] = node.ImageTransparency
			end
		elseif node:IsA("UIStroke") then
			values[STROKE_FADED] = node.Transparency
		end
		if next(values) ~= nil then
			_authored[node] = values
		end
	end
end

-- Fades root's tree to clear (toAuthored false) or back to as authored, with info (nil: at once);
-- skip names nodes the script fades itself.
local function fade(
	root: Instance?,
	toAuthored: boolean,
	info: TweenInfo?,
	skip: { [Instance]: boolean }?
)
	if root == nil then
		return
	end
	for _, node in { root, table.unpack(root:GetDescendants()) } do
		local values = _authored[node]
		if values and not (skip and skip[node]) then
			local goal: { [string]: number } = {}
			for property, authored in values do
				goal[property] = if toAuthored then authored else CLEAR
			end
			if info then
				play(node, info, goal)
			else
				for property, value in goal do
					(node :: any)[property] = value
				end
			end
		end
	end
end

-- Sets root's tree to clear at once (before a fade-in).
local function clearNow(root: Instance?, skip: { [Instance]: boolean }?)
	if root == nil then
		return
	end
	for _, node in { root, table.unpack(root:GetDescendants()) } do
		local values = _authored[node]
		if values and not (skip and skip[node]) then
			for property in values do
				(node :: any)[property] = CLEAR
			end
		end
	end
end

-- Leave -----------------------------------------------------------------------------------------

local function releaseSelection()
	local gui = _gui
	pcall(function()
		local selected = GuiService.SelectedObject
		if selected and gui and selected:IsDescendantOf(gui) then
			GuiService.SelectedObject = nil
		end
	end)
end

-- Fix 7c: the curtain stays up while it fades, but none of it sinks input any more (its Fill is
-- authored Active, which would swallow taps and clicks meant for the HUD and the world below).
local function passInput(root: Instance)
	for _, node in { root, table.unpack(root:GetDescendants()) } do
		if node:IsA("GuiObject") then
			node.Active = false
		end
	end
end

local function finish()
	if _finished then
		return
	end
	_finished = true
	table.clear(_authored)
	setPhase(PHASE.Done)
	local gui, backdrop = _gui, _backdrop
	pcall(function()
		if gui then
			gui:Destroy()
		end
	end)
	pcall(function()
		if backdrop then
			backdrop:Destroy()
		end
	end)
end

-- Leaves once, by "Ready", "Skip", "Cap" or "Dev"; it cannot error. The words go at once and the
-- backdrop lifts (handoff 143, 2.1 step 5).
local function leave(by: string)
	if _left then
		return
	end
	_left = true
	local ok = pcall(function()
		local now = os.clock()
		local drawnAt, quietSince = _programmeAt, _quietSince
		setHook(HOOK.ClosedBy, by)
		setHook(HOOK.ShownSeconds, now - startedAt)
		setHook(HOOK.ProgrammeSeconds, if drawnAt then now - drawnAt else 0)
		setHook(HOOK.LeaveQueue, ContentProvider.RequestQueueSize)
		setHook(HOOK.LeaveQuietSeconds, if quietSince then now - quietSince else 0)
		setHook(HOOK.LeaveQueueWaited, _queueWaited)
		setPhase(PHASE.Leaving)
		for _, connection in _connections do
			connection:Disconnect()
		end
		table.clear(_connections)
		for _, tween in _tweens do
			tween:Cancel()
		end
		table.clear(_tweens)
		releaseSelection()
		local gui = _gui
		if gui then
			gui.Enabled = false
		end
		local backdrop = _backdrop
		if backdrop then
			passInput(backdrop)
		end
		local info = if _shown and Balance
			then motion(Balance.Loading.FadeSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			else nil
		if info and _backdrop then
			fade(_backdrop, false, info, nil)
			task.delay(info.Time, finish)
		else
			finish()
		end
	end)
	if not ok then
		finish()
	end
end

-- The layout (handoff 143, 2.2) ----------------------------------------------------------------

local function attribute(node: Instance, name: string, kind: string): any
	local value = node:GetAttribute(name)
	return if typeof(value) == kind then value else nil
end

-- Wide or Tall by the safe area's aspect, the Fit scale, the arrangement's cap and the places.
local function arrange()
	local gui, page, authored = _gui, guiChild(_gui, "Programme"), _authoredSize
	if gui == nil or page == nil or authored == nil then
		return
	end
	local area = gui.AbsoluteSize
	local tallBelow = attribute(page, TALL_BELOW, "number")
	if area.X <= 0 or area.Y <= 0 or tallBelow == nil then
		return
	end
	local key = if area.X / area.Y < tallBelow then TALL else WIDE
	local box = Vector2.new(area.X + authored.X.Offset, area.Y + authored.Y.Offset)
	local reference = attribute(page, key .. REFERENCE, "Vector2")
	local maxScale = attribute(page, MAX_SCALE, "number")
	local scale = 1
	if reference and maxScale and maxScale >= 1 and reference.X > 0 and reference.Y > 0 then
		scale = math.clamp(math.min(box.X / reference.X, box.Y / reference.Y), 1, maxScale)
	end
	_fit = scale
	local fit = child(page, "Fit")
	if fit and fit:IsA("UIScale") then
		fit.Scale = scale
	end
	page.Size = UDim2.new(
		authored.X.Scale / scale,
		authored.X.Offset / scale,
		authored.Y.Scale / scale,
		authored.Y.Offset / scale
	)
	local bounds = child(page, "Bounds")
	local cap = attribute(page, key .. MAX_SIZE, "Vector2")
	if bounds and bounds:IsA("UISizeConstraint") and cap then
		bounds.MaxSize = cap
	end
	for _, name in { "Lead", "List", "Footer" } do
		local part = guiChild(page, name)
		if part then
			local position = attribute(part, key .. POSITION, "UDim2")
			local size = attribute(part, key .. SIZE, "UDim2")
			if position then
				part.Position = position
			end
			if size then
				part.Size = size
			end
		end
	end
	page:SetAttribute(ARRANGEMENT, key)
end

-- Once the programme shows: the Skip at its bottom-right corner, its limits and text at Fit.
local function placeSkip()
	local gui, page, button = _gui, guiChild(_gui, "Programme"), guiChild(_gui, "SkipButton")
	local authored = _skipAuthored
	if gui == nil or page == nil or button == nil or authored == nil or not page.Visible then
		return
	end
	local corner = page.AbsolutePosition + page.AbsoluteSize - gui.AbsolutePosition
	button.Position = UDim2.fromOffset(corner.X, corner.Y)
	local limit = button:FindFirstChildOfClass("UISizeConstraint") :: UISizeConstraint?
	if limit then
		limit.MinSize =
			Vector2.new(math.round(authored.min.X * _fit), math.round(authored.min.Y * _fit))
		limit.MaxSize =
			Vector2.new(math.round(authored.max.X * _fit), math.round(authored.max.Y * _fit))
	end
	local label = labelChild(button, "Label")
	if label then
		label.TextSize = math.round(authored.textSize * _fit)
	end
end

-- The dots and the Rows hook follow the rows shown.
local function renderDots()
	local dots = guiChild(lead(), "Dots")
	setShown(dots, _shownRows > 1)
	if dots then
		for _, dot in dots:GetChildren() do
			local k = tonumber(string.match(dot.Name, DOT_PATTERN))
			if k and dot:IsA("GuiObject") then
				setShown(dot, k <= _shownRows)
			end
		end
	end
	setHook(HOOK.Rows, _shownRows)
end

-- The overflow rule: a row whose bottom edge passes the Skip's top is hidden, with every row
-- after it (a list's rows only grow downward) and their dots.
local function applyOverflow()
	local page, button, rowList = guiChild(_gui, "Programme"), guiChild(_gui, "SkipButton"), list()
	if page == nil or button == nil or rowList == nil or not page.Visible then
		return
	end
	local limitY = button.AbsolutePosition.Y
	local firstOver = #_rows + 1
	for _, slot in rowList:GetChildren() do
		local k = tonumber(string.match(slot.Name, ROW_PATTERN))
		if k and k <= #_rows and slot:IsA("GuiObject") and slot.Visible then
			if slot.AbsolutePosition.Y + slot.AbsoluteSize.Y > limitY then
				firstOver = math.min(firstOver, k)
			end
		end
	end
	for _, slot in rowList:GetChildren() do
		local k = tonumber(string.match(slot.Name, ROW_PATTERN))
		if k and k >= firstOver and slot:IsA("GuiObject") then
			setShown(slot, false)
		end
	end
	_shownRows = firstOver - 1
	renderDots()
end

-- A frame after a layout (AbsolutePosition and AbsoluteSize are current then): the Skip's place,
-- then a frame later the overflow rule. A newer layout cancels an older one.
local function settleLayout()
	_layoutToken += 1
	local token = _layoutToken
	task.spawn(function()
		task.wait()
		if token ~= _layoutToken or _left or _plain then
			return
		end
		pcall(placeSkip)
		task.wait()
		if token ~= _layoutToken or _left or _plain then
			return
		end
		pcall(applyOverflow)
	end)
end

-- The programme ---------------------------------------------------------------------------------

local function assetId(image: string): string
	return string.match(image, ASSET_ID_PATTERN) or image
end

local function isReady(image: string): boolean
	return image ~= "" and _ready[assetId(image)] == true
end

-- The lead picture: straight in, or cross-faded through PictureNext on the ease-cam token.
local function crossFade(image: string, animate: boolean)
	local leadFrame = lead()
	local picture, nextPicture =
		imageChild(leadFrame, "Picture"), imageChild(leadFrame, "PictureNext")
	if picture == nil then
		return
	end
	local running = _crossfade
	if running then
		_crossfade = nil
		running:Cancel()
		if nextPicture then
			picture.Image = nextPicture.Image
			nextPicture.ImageTransparency = CLEAR
		end
	end
	if picture.Image == image then
		return
	end
	local info = easeCam(animate)
	if info == nil or nextPicture == nil then
		picture.Image = image
		return
	end
	local layer = nextPicture :: ImageLabel
	layer.Image = image
	layer.ImageTransparency = CLEAR
	local tween = play(layer, info, { ImageTransparency = OPAQUE })
	_crossfade = tween
	tween.Completed:Once(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed and _crossfade == tween then
			_crossfade = nil
			picture.Image = image
			layer.ImageTransparency = CLEAR
		end
	end)
end

-- The lead's words, its dot and its row's outline.
local function showWords(index: number)
	local row = _rows[index]
	local leadFrame = lead()
	if row == nil or leadFrame == nil then
		return
	end
	setText(labelChild(leadFrame, "Headline"), row.name)
	setText(labelChild(leadFrame, "Line"), row.lead)
	local chip = labelChild(leadFrame, "Chip")
	setText(chip, row.when)
	setShown(chip, row.when ~= "")
	local dots = guiChild(leadFrame, "Dots")
	if dots then
		for _, dot in dots:GetChildren() do
			local k = tonumber(string.match(dot.Name, DOT_PATTERN))
			if k and dot:IsA("GuiObject") then
				dot.BackgroundTransparency = if k == index then OPAQUE else CLEAR
			end
		end
	end
	for _, slot in (list() or leadFrame):GetChildren() do
		local k = tonumber(string.match(slot.Name, ROW_PATTERN))
		if k then
			setShown(guiChild(slot, "Highlight"), k == index)
		end
	end
end

-- Shows row index as the lead: its picture cross-fades in (or its icon stands in while the
-- picture loads), and its words, dot and outline swap at Loading.LeadSwapAt of the cross-fade.
local function showLead(index: number, animate: boolean)
	local row = _rows[index]
	local leadFrame = lead()
	if row == nil or leadFrame == nil then
		return
	end
	_leadIndex, _leadSince = index, os.clock()
	_swapToken += 1
	local token = _swapToken
	local picture, glyph = imageChild(leadFrame, "Picture"), imageChild(leadFrame, "Glyph")
	if picture then
		picture:SetAttribute(PORTRAIT_KEY, row.pictureKey)
	end
	local ready = isReady(row.picture)
	local fading = ready and easeCam(animate) ~= nil
	if ready then
		crossFade(row.picture, animate)
	end
	local function swap()
		if token ~= _swapToken or _left then
			return
		end
		showWords(index)
		if ready then
			setShown(glyph, false)
		else
			crossFade("", false)
			if glyph then
				glyph.Image = row.icon
				glyph:SetAttribute(PORTRAIT_KEY, row.iconKey)
				setShown(glyph, row.icon ~= "")
			end
		end
	end
	if fading then
		task.delay(Balance.Motion.EaseCamSeconds * Balance.Loading.LeadSwapAt, swap)
	else
		swap()
	end
end

-- A picture or icon arrived: the lead takes it if it is the lead's.
local function onAsset(contentId: string, status: Enum.AssetFetchStatus)
	if status ~= Enum.AssetFetchStatus.Success then
		return
	end
	_ready[assetId(contentId)] = true
	local row = _rows[_leadIndex]
	if not _left and row and assetId(row.picture) == assetId(contentId) then
		setShown(imageChild(lead(), "Glyph"), false)
		crossFade(row.picture, true)
	end
end

-- Every row's picture and icon, as ImageLabels in LoadingGui.Preload, preloaded with the per-asset
-- callback.
local function preloadRows()
	local holder = child(_gui, "Preload")
	if holder == nil then
		return
	end
	local images: { string } = {}
	local seen: { [string]: boolean } = {}
	for _, row in _rows do
		for _, image in { row.picture, row.icon } do
			if image ~= "" and not seen[image] and not isReady(image) then
				seen[image] = true
				table.insert(images, image)
			end
		end
	end
	local slots: { Instance } = {}
	for index, image in images do
		local name = string.format(SLOT_FORMAT, index)
		local slot = imageChild(holder, name)
		if slot == nil then
			local made = Instance.new("ImageLabel")
			made.Name = name
			made.BackgroundTransparency = CLEAR
			made.Parent = holder
			slot = made
		end
		local label = slot :: ImageLabel
		label.Image = image
		table.insert(slots, label)
	end
	if #slots == 0 then
		return
	end
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(slots, onAsset)
		end)
	end)
end

-- Whether the player asked for Larger or Largest text (read by name: older engines lack the enum).
local function largeText(): boolean
	local ok, large = pcall(function(): boolean
		local size = (GuiService :: any).PreferredTextSize
		return table.find(LARGE_TEXT, size.Name) ~= nil
	end)
	return ok and large == true
end

local function seasonNow(): number
	local offset = ReplicatedStorage:GetAttribute(Content.Attributes.SeasonClockOffset)
	local shift = if typeof(offset) == "number" and offset == offset then offset else 0
	return workspace:GetServerTimeNow() + shift
end

-- Draws the programme at the season clock: the heading, the rows, the lead on row 1. The overflow
-- rule trims the rows a frame later (settleLayout).
local function renderProgramme()
	local page = programme()
	if page == nil or FairShowcase == nil then
		return
	end
	local shown = FairShowcase.programmeAt(seasonNow())
	_rows = shown.rows
	_shownRows = #_rows
	local rowList = list()
	setText(labelChild(rowList, "Heading"), shown.heading)
	local dropWhen = largeText()
	setShown(labelChild(lead(), "Line"), not dropWhen) -- the lead's line too (decision 10 Q4)
	for _, slot in (rowList or page):GetChildren() do
		local k = tonumber(string.match(slot.Name, ROW_PATTERN))
		local row = if k then _rows[k] else nil
		if k and slot:IsA("GuiObject") then
			setShown(slot, row ~= nil)
		end
		if row then
			local icon = imageChild(slot, "Icon")
			if icon then
				icon.Image = row.icon
				icon:SetAttribute(PORTRAIT_KEY, row.iconKey)
			end
			setText(labelChild(slot, "NameLabel"), row.name)
			local when = labelChild(slot, "When")
			setText(when, row.when)
			setShown(when, not dropWhen)
		end
	end
	setHook(HOOK.FirstRow, if _rows[1] then _rows[1].id else "")
	renderDots()
	showLead(1, false)
	preloadRows()
end

local function setStatus(key: string)
	if Content == nil then
		return
	end
	local footer = child(programme(), "Footer")
	setText(labelChild(footer, "Status"), Content.Copy[key] or "")
end

-- The progress fill: the first-minute preload's n of N items, then the request queue's wait (its
-- quiet or its time-out) as one more step, counting up on the count token; full, with "Ready",
-- only once every wait is met (complete), so it never parks short of full when the screen leaves.
local function renderProgress()
	local fill = guiChild(child(child(programme(), "Footer"), "Progress"), "Fill")
	if fill and _preloadTotal > 0 then
		local steps = _preloadTotal + 1
		local done = if _complete then steps else math.min(_preloadDone, _preloadTotal)
		local goal = UDim2.fromScale(done / steps, fill.Size.Y.Scale)
		local running = _fill
		if running then
			_fill = nil
			running:Cancel()
		end
		local info =
			motion(Balance.Motion.CountMinSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if info then
			_fill = play(fill, info, { Size = goal })
		else
			fill.Size = goal
		end
	end
	if _complete then
		setStatus("LoadStatusReady")
	end
end

-- Until Loaded the track shimmers (a glow sliding across, or resting still with reduced motion).
local function startShimmer()
	local bar = shimmerBar()
	if bar == nil or _loaded or _shimmer then
		return
	end
	local width = bar.Size.X.Scale
	local y = bar.Position.Y.Scale
	setShown(bar, true)
	local info =
		motion(Balance.Loading.ShimmerSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	if info == nil then
		bar.Position = UDim2.fromScale((1 - width) * Balance.Loading.ShimmerRestAt, y)
		return
	end
	bar.Position = UDim2.fromScale(-width, y)
	local loop = TweenInfo.new(info.Time, info.EasingStyle, info.EasingDirection, FOREVER)
	_shimmer = play(bar, loop, { Position = UDim2.fromScale(1, y) })
end

local function stopShimmer()
	local running = _shimmer
	if running then
		_shimmer = nil
		running:Cancel()
	end
	setShown(shimmerBar(), false)
end

-- PreferredTransparency (A6, handoff 2.6): the lead's chip, its dots and every row's outline wash
-- grow more opaque; the scrim, which protects the words, keeps its own.
local function applyPreferredTransparency()
	local ok, preferred = pcall(function(): number
		return GuiService.PreferredTransparency
	end)
	if not ok or typeof(preferred) ~= "number" or preferred < 0 or preferred >= 1 then
		return
	end
	local leadFrame = lead()
	local targets: { GuiObject } = {}
	for _, name in { "Chip", "Dots" } do
		local found = guiChild(leadFrame, name)
		if found then
			table.insert(targets, found)
		end
	end
	local rowList = list()
	if rowList then
		for _, slot in rowList:GetChildren() do
			if string.match(slot.Name, ROW_PATTERN) then
				local outline = guiChild(slot, "Highlight")
				if outline then
					table.insert(targets, outline)
				end
			end
		end
	end
	for _, node in targets do
		local value = node.BackgroundTransparency * preferred
		node.BackgroundTransparency = value
		local values = _authored[node]
		if values and values.BackgroundTransparency ~= nil then
			values.BackgroundTransparency = value
		end
	end
end

-- The programme settles in over the Splash, which then goes; the Skip and the rows settle a
-- frame later.
local function revealProgramme()
	local page = guiChild(_gui, "Programme")
	if page == nil or _left or _plain then
		return
	end
	arrange()
	renderProgramme()
	setStatus(if _loaded then "LoadStatusAlmost" else "LoadStatusLoading")
	local skipLabel = labelChild(child(_gui, "SkipButton"), "Label")
	setText(skipLabel, Content.Copy.LoadSkip or (if skipLabel then skipLabel.Text else ""))
	local own: { [Instance]: boolean } = {}
	local nextPicture = child(lead(), "PictureNext")
	if nextPicture then
		own[nextPicture] = true
	end
	local settle =
		motion(Balance.Motion.SettleSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	clearNow(page, own)
	page.Visible = true
	fade(page, true, settle, own)
	local splash = guiChild(_gui, "Splash")
	fade(splash, false, settle, nil)
	task.delay(if settle then settle.Time else 0, function()
		if not _left and not _plain then
			setShown(splash, false)
		end
	end)
	if not _loaded then
		startShimmer()
	end
	_programmeAt = os.clock() -- Loading.MinProgrammeSeconds counts from here
	setPhase(PHASE.Programme)
	settleLayout()
end

-- Config ----------------------------------------------------------------------------------------

local function loadConfig()
	local shared = ReplicatedStorage:WaitForChild(SHARED, math.max(timeLeft(), 0))
	local config = if shared then shared:WaitForChild(CONFIG, math.max(timeLeft(), 0)) else nil
	if shared == nil or config == nil then
		_configState = CONFIG_FAILED
		return
	end
	for _, name in CONFIG_MODULES do
		if config:WaitForChild(name, math.max(timeLeft(), 0)) == nil then
			_configState = CONFIG_FAILED
			return
		end
	end
	for _, name in SHARED_MODULES do
		if shared:WaitForChild(name, math.max(timeLeft(), 0)) == nil then
			_configState = CONFIG_FAILED
			return
		end
	end
	Balance = require(ReplicatedStorage.Shared.Config.Balance) :: any
	Content = require(ReplicatedStorage.Shared.Config.Content) :: any
	FairShowcase = require(ReplicatedStorage.Shared.FairShowcase) :: any
	_configState = CONFIG_READY
	if _left then
		return
	end
	applyPreferredTransparency()
	revealProgramme()
	table.insert(
		_connections,
		ReplicatedStorage:GetAttributeChangedSignal(Content.Attributes.SeasonClockOffset)
			:Connect(function()
				if not _left and not _plain then
					pcall(renderProgramme)
					settleLayout()
				end
			end)
	)
end

-- Loaded and the first minute --------------------------------------------------------------------

local function clientStarted(): boolean
	local scripts = localPlayer:FindFirstChildOfClass("PlayerScripts")
	local fairClient = child(scripts, FAIR_CLIENT)
	local started = if fairClient
		then fairClient:GetAttribute(Content.Attributes.ModulesStarted)
		else nil
	return typeof(started) == "number" and started > 0
end

-- The arrival's assets, as instances, preloaded one item at a time in parallel (A3), with the
-- ReplicatedStorage.Assets templates its clones come from (Loading.FirstMinuteAssets, fix round 7).
local function firstMinute()
	local loading = Balance.Loading
	local items: { Instance } = {}
	local animationIds: { number } = { Balance.Folk.WalkAnimationId }
	for _, id in Balance.NpcAnimations do
		table.insert(animationIds, id)
	end
	for _, id in animationIds do
		local animation = Instance.new("Animation")
		animation.AnimationId = string.format(ASSET_FORMAT, id)
		table.insert(items, animation)
	end
	for _, key in loading.FirstMinuteSounds do
		local row = Balance.Audio[key]
		if row then
			local sound = Instance.new("Sound")
			sound.SoundId = string.format(ASSET_FORMAT, row.id)
			table.insert(items, sound)
		end
	end
	for _, name in loading.FirstMinuteGuis do
		local found = StarterGui:FindFirstChild(name)
		if found then
			table.insert(items, found)
		end
	end
	local map = workspace:FindFirstChild(MAP)
	for _, name in loading.FirstMinuteMap do
		local found = child(map, name)
		if found then
			table.insert(items, found)
		end
	end
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	for _, name in loading.FirstMinuteAssets do
		local found = child(assets, name)
		if found then
			table.insert(items, found)
		end
	end
	_preloadTotal, _preloadDone = #items, 0
	setHook(HOOK.PreloadTotal, _preloadTotal)
	setHook(HOOK.PreloadDone, _preloadDone)
	renderProgress()
	for _, item in items do
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ item })
			end)
			_preloadDone += 1
			setHook(HOOK.PreloadDone, _preloadDone)
			if not _left then
				pcall(renderProgress)
			end
		end)
	end
end

local function onLoaded()
	if _left or _loaded then
		return
	end
	_loaded, _loadedAt = true, os.clock()
	if _plain then
		leave(CLOSED.Skip)
		return
	end
	setStatus("LoadStatusAlmost")
	stopShimmer()
end

-- Skip ------------------------------------------------------------------------------------------

local function skip()
	if _left or not _skipShown or _plain then
		return
	end
	if _loaded then
		leave(CLOSED.Skip)
		return
	end
	_plain = true
	releaseSelection()
	setShown(guiChild(_gui, "Programme"), false)
	setShown(guiChild(_gui, "Splash"), false)
	setShown(guiChild(_gui, "SkipButton"), false)
	setShown(guiChild(_gui, "Plain"), true)
	setPhase(PHASE.Plain)
end

-- The Skip pops in, and is the selection for a gamepad while it shows.
local function showSkip()
	local button = guiChild(_gui, "SkipButton")
	if _left or _plain or button == nil then
		return
	end
	_skipShown = true
	button.Visible = true
	local press = child(button, "PressScale")
	local info = if Balance
		then motion(Balance.Motion.PopSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else nil
	if info and press and press:IsA("UIScale") then
		press.Scale = Balance.Loading.SkipPopFrom
		play(press, info, { Scale = 1 })
	end
	if UserInputService.GamepadEnabled then
		pcall(function()
			GuiService.SelectedObject = button
		end)
	end
end

local function bindInput()
	local button = child(_gui, "SkipButton")
	if button and button:IsA("GuiButton") then
		table.insert(_connections, button.Activated:Connect(skip))
		local press = child(button, "PressScale")
		if press and press:IsA("UIScale") then
			table.insert(
				_connections,
				button.InputBegan:Connect(function(input: InputObject)
					local touch = input.UserInputType == Enum.UserInputType.Touch
					if
						Balance
						and (touch or input.UserInputType == Enum.UserInputType.MouseButton1)
					then
						press.Scale = Balance.Ui.ButtonPressScale
					end
				end)
			)
			table.insert(
				_connections,
				button.InputEnded:Connect(function()
					press.Scale = 1
				end)
			)
		end
	end
	table.insert(
		_connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if not SKIP_KEYS[input.KeyCode] then
				return
			end
			-- The character's controls bind Space and ButtonA through ContextActionService, which
			-- marks them processed: only typing (a focused TextBox, the chat bar) keeps a skip key
			-- from skipping. skip() is idempotent, so Activated and this both firing is harmless.
			if processed and UserInputService:GetFocusedTextBox() ~= nil then
				return
			end
			skip()
		end)
	)
end

-- The frame ---------------------------------------------------------------------------------------

-- The loads the screen waits for after game.Loaded: the first-minute preload done (or
-- Loading.PreloadSeconds since Loaded) and FairClient started (or Loading.ClientWaitSeconds since
-- Loaded); then the request queue: RequestQueueSize at 0 for Loading.QueueQuietSeconds in a row
-- ("quiet"), or Loading.QueueWaitMaxSeconds since the first two held, whatever the queue
-- ("timeout"; fix rounds 7 and 7b). Returns how the queue's wait ended, or nil while it runs.
local function loadsMet(now: number): string?
	local loading = Balance.Loading
	local since = now - _loadedAt
	local preloaded = (_preloadTotal > 0 and _preloadDone >= _preloadTotal)
		or since >= loading.PreloadSeconds
	if not (preloaded and (clientStarted() or since >= loading.ClientWaitSeconds)) then
		return nil
	end
	local heldAt = _heldAt or now
	_heldAt = heldAt
	local quietSince = _quietSince
	if quietSince ~= nil and now - quietSince >= loading.QueueQuietSeconds then
		return QUEUE_WAITED.Quiet
	elseif now - heldAt >= loading.QueueWaitMaxSeconds then
		return QUEUE_WAITED.Timeout
	end
	return nil
end

-- Once every load is met: the full fill has shown its count (Motion.CountMinSeconds, none with
-- reduced motion) and the programme has been up Loading.MinProgrammeSeconds since it was drawn
-- (with no programme drawn, only the Splash, nothing holds).
local function readyToLeave(now: number): boolean
	local counted = if reducedMotion() then 0 else Balance.Motion.CountMinSeconds
	local drawnAt = _programmeAt
	local held = drawnAt == nil or now - drawnAt >= Balance.Loading.MinProgrammeSeconds
	return now - _completeAt >= counted and held
end

local function step()
	if _left then
		return
	end
	local now = os.clock()
	if ContentProvider.RequestQueueSize > 0 then
		_quietSince = nil
	elseif _quietSince == nil then
		_quietSince = now
	end
	if _loaded and _configState ~= CONFIG_PENDING and not _firstMinuteStarted then
		_firstMinuteStarted = true
		if _configState ~= CONFIG_READY then
			leave(CLOSED.Ready) -- nothing to preload and nothing to wait for
			return
		end
		task.spawn(function()
			pcall(firstMinute)
		end)
	end
	if _configState ~= CONFIG_READY or _plain then
		return
	end
	if _loaded and not _complete then
		local waited = loadsMet(now)
		if waited then
			_complete, _completeAt, _queueWaited = true, now, waited
			pcall(renderProgress)
		end
	end
	if _complete and readyToLeave(now) then
		leave(CLOSED.Ready)
		return
	end
	if _shownRows > 1 and now - _leadSince >= Balance.Loading.LeadCycleSeconds then
		showLead(_leadIndex % _shownRows + 1, true)
	end
end

-- Show ------------------------------------------------------------------------------------------

-- PlayerGui and both guis (never waited for past the cap), parented with the Splash showing, and
-- only then the default screen's removal.
local function show(): boolean
	local playerGui = localPlayer:WaitForChild("PlayerGui", math.max(timeLeft(), 0))
	local backdropFound = ReplicatedFirst:WaitForChild(BACKDROP, math.max(timeLeft(), 0))
	local guiFound = ReplicatedFirst:WaitForChild(LOADING_GUI, math.max(timeLeft(), 0))
	if
		playerGui == nil
		or _left
		or not (backdropFound and backdropFound:IsA("ScreenGui"))
		or not (guiFound and guiFound:IsA("ScreenGui"))
	then
		return false
	end
	local backdrop = backdropFound :: ScreenGui
	local gui = guiFound :: ScreenGui
	record(backdrop)
	record(gui)
	local page = guiChild(gui, "Programme")
	if page then
		_authoredSize = page.Size
	end
	local button = guiChild(gui, "SkipButton")
	local limit = if button
		then button:FindFirstChildOfClass("UISizeConstraint") :: UISizeConstraint?
		else nil
	local label = labelChild(button, "Label")
	if limit and label then
		_skipAuthored = { min = limit.MinSize, max = limit.MaxSize, textSize = label.TextSize }
	end
	backdrop.ResetOnSpawn = false
	gui.ResetOnSpawn = false
	backdrop.Parent = playerGui
	_backdrop = backdrop -- owned from here: if anything below fails, leave() takes the curtain down
	_shown = true
	gui.Parent = playerGui
	_gui = gui
	ReplicatedFirst:RemoveDefaultLoadingScreen()
	setPhase(PHASE.Splash)
	table.insert(
		_connections,
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Balance and not _plain then
				pcall(arrange)
				settleLayout()
			end
		end)
	)
	return true
end

task.delay(HARD_CAP_SECONDS, leave, CLOSED.Cap)
if devFlag(DEV_SKIP) then
	ReplicatedFirst:RemoveDefaultLoadingScreen()
	leave(CLOSED.Dev)
	return
end
local shownOk, shownNow = pcall(show)
if not (shownOk and shownNow) then
	if _shown then
		leave(CLOSED.Ready) -- shown, then failed: take it down at once
	else
		-- Nothing to show (the guis are missing): the default screen keeps the join, as before 4.1.
		_left = true
		setHook(HOOK.Phase, PHASE.Done)
	end
	return
end
task.delay(SKIP_AFTER_SECONDS, function()
	pcall(showSkip)
end)
pcall(bindInput)
table.insert(
	_connections,
	RunService.Heartbeat:Connect(function()
		local ok, problem = pcall(step)
		if not ok then
			warn("LoadingScreen: left early after an error: " .. tostring(problem))
			leave(CLOSED.Ready)
		end
	end)
)
local function onLoadedGuarded()
	local ok, problem = pcall(onLoaded)
	if not ok then
		warn("LoadingScreen: the Loaded step failed: " .. tostring(problem))
	end
end
if not devFlag(DEV_IGNORE_LOADED) then
	if game:IsLoaded() then
		task.defer(onLoadedGuarded)
	else
		table.insert(_connections, game.Loaded:Connect(onLoadedGuarded))
	end
end
task.spawn(function()
	local ok, problem = pcall(loadConfig)
	if not ok then
		_configState = CONFIG_FAILED
		warn("LoadingScreen: the programme did not load: " .. tostring(problem))
	end
end)
