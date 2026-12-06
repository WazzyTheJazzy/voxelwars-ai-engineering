-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), chunk 58: the capture rig. It installs _G.D41UiCapture(mode) and
-- changes nothing in the place: every frame is built in CoreGui (not saved, not replicated) from CLONES of the ReplicatedFirst guis
-- and the Assets.Ui templates, filled with the longest real words (chunk 52); the real guis stay empty. Device modes draw a device at
-- its size (UIScale 2 on phones) with the Roblox top bar and the thumbstick and jump button ghosted in; the backdrop's clones fill the
-- whole device (ScreenInsets None), the LoadingGui's the safe area (CoreUISafeInsets). The layout is LoadingScreen's: arrange(),
-- render (the rows' When and the lead's Line dropped from F 1.3), placeSkip(), applyOverflow(). The world mode puts a grower's
-- sign beside a player's on two BedSigns and moves the Studio camera there (kept, and put back by "cleanup").
-- Modes: load844 (844 x 390, Medium text), load667L (667 x 375, text emulated at 1.3x), sign, cleanup.
local CoreGui = game:GetService("CoreGui")
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local Portraits = require(RS.Shared.Config.Portraits) :: any
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	if parent then
		i.Parent = parent
	end
	return i
end
type Device = { w: number, h: number, scale: number, left: number, right: number, top: number, bottom: number, f: number }
local DEVICES: { [string]: Device } = {
	load844 = { w = 844, h = 390, scale = 2, left = 47, right = 47, top = 58, bottom = 21, f = 1 },
	load667L = { w = 667, h = 375, scale = 2, left = 0, right = 0, top = 58, bottom = 0, f = 1.3 },
}
local WORDS = {
	heading = "Today at the fair · Sat 28 Nov",
	headline = "Grand Weigh-Off results",
	chip = "Lantern Night every other hour",
	line = "Tend your free giant once a day at the Prize Pumpkin Field.",
	rows = {
		{ "Items.Medal_Gold", "Grand Weigh-Off results", "Lantern Night every other hour" },
		{ "Items.Event_LanternNight", "Grand Weigh-Off today", "Next: Lantern Night, 12:07 AM" },
		{ "Items.Prize", "Thanks for the season!", "Grand Weigh-Off in 37 days" },
		{ "Items.SeedBag", "Prize Pumpkin Season", "Opens Fri 23 Oct, 12:00 PM" },
		{ "Items.Contest_1st", "Fall varieties are back", "Medals for every grower" },
	},
}
local function icon(key: string): string
	local family, name = string.match(key, "^(%a+)%.([%w_]+)$")
	if family == "Items" and Portraits.Items and Portraits.Items[name] then
		return Portraits.image(Portraits.Items[name])
	end
	return ""
end
local function scaleText(container: Instance, f: number)
	if f == 1 then
		return
	end
	for _, g in container:GetDescendants() do
		if g:IsA("TextLabel") then
			g.TextSize = math.floor(g.TextSize * f + 0.5)
		end
	end
end
local function deviceFrame(root: ScreenGui, d: Device): (Frame, Frame, Frame)
	local dev = make("Frame", { Name = "Device", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(d.w, d.h),
		BackgroundColor3 = hex("#000000"), BackgroundTransparency = 0, ClipsDescendants = true, ZIndex = 1 }, root)
	make("UIScale", { Scale = d.scale }, dev)
	make("UIStroke", { Color = hex("#1b1b1b"), Thickness = 5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, dev)
	local full = make("Frame", { Name = "Full", Size = UDim2.fromOffset(d.w, d.h), BackgroundTransparency = 1, ZIndex = 1 }, dev)
	local safe = make("Frame", { Name = "Safe", Position = UDim2.fromOffset(d.left, d.top), Size = UDim2.fromOffset(d.w - d.left - d.right, d.h - d.top - d.bottom),
		BackgroundTransparency = 1, ZIndex = 2 }, dev)
	local bar = make("Frame", { Name = "TopBar", Size = UDim2.fromOffset(d.w, 58), BackgroundColor3 = hex("#000000"), BackgroundTransparency = 0.78,
		BorderSizePixel = 0, ZIndex = 50 }, dev)
	for i, x in { 16, 64 } do
		local b = make("Frame", { Name = "Icon" .. i, BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.55, BorderSizePixel = 0,
			Position = UDim2.fromOffset(d.left + x, 11), Size = UDim2.fromOffset(36, 36), ZIndex = 51 }, bar)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	end
	local stick = make("Frame", { Name = "Thumbstick", BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.82, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(110, d.h - 90), Size = UDim2.fromOffset(120, 120), ZIndex = 50 }, dev)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, stick)
	make("UIStroke", { Color = hex("#ffffff"), Transparency = 0.35, Thickness = 2 }, stick)
	local jump = make("Frame", { Name = "Jump", BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.8, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(d.w - 95, d.h - 95), Size = UDim2.fromOffset(78, 78), ZIndex = 50 }, dev)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, jump)
	make("UIStroke", { Color = hex("#ffffff"), Transparency = 0.35, Thickness = 2 }, jump)
	return dev, full, safe
end
local function arrange(programme: any, d: Device): (boolean, number)
	local area = Vector2.new(d.w - d.left - d.right, d.h - d.top - d.bottom)
	local key = if area.X / area.Y < programme:GetAttribute("TallBelowAspect") then "Tall" else "Wide"
	local box = area - Vector2.new(32, 12)
	local ref = programme:GetAttribute(key .. "Reference")
	local s = math.clamp(math.min(box.X / ref.X, box.Y / ref.Y), 1, programme:GetAttribute("MaxScale"))
	programme.Fit.Scale = s
	programme.Size = UDim2.new(1 / s, -32 / s, 1 / s, -12 / s)
	programme.Bounds.MaxSize = programme:GetAttribute(key .. "MaxSize")
	for _, name in { "Lead", "List", "Footer" } do
		local e = programme:FindFirstChild(name) :: GuiObject
		e.Position = e:GetAttribute(key .. "Position")
		e.Size = e:GetAttribute(key .. "Size")
	end
	return key == "Tall", s
end
local function fillProgramme(safe: Frame, d: Device, s: number)
	local splash = safe:FindFirstChild("Splash") :: Frame
	local programme = safe:FindFirstChild("Programme") :: any
	splash.Visible = false
	programme.Visible = true
	local large = d.f >= 1.3
	local lead = programme.Lead
	lead.Picture.Image = Portraits.image(Portraits.Loading.Lantern)
	lead.Headline.Text = WORDS.headline
	lead.Chip.Text = WORDS.chip
	lead.Line.Text = WORDS.line
	lead.Line.Visible = not large
	lead.Dots.Visible = true
	for k = 1, 5 do
		lead.Dots["Dot" .. k].Visible = true
		lead.Dots["Dot" .. k].BackgroundTransparency = if k == 1 then 0 else 1
	end
	programme.List.Heading.Text = WORDS.heading
	for k = 1, 5 do
		local row = programme.List["Row" .. k]
		local r = WORDS.rows[k]
		row.Visible = true
		row.Icon.Image = icon(r[1])
		row.NameLabel.Text = r[2]
		row.When.Text = r[3]
		row.When.Visible = not large
		row.Highlight.Visible = k == 1
	end
	programme.Footer.Progress.Fill.Size = UDim2.fromScale(0.62, 1)
	programme.Footer.Status.Text = "Almost there"
	safe.SkipButton.Visible = true
	scaleText(programme, d.f)
	task.wait()
	task.wait()
	task.wait()
	-- placeSkip, then applyOverflow, as LoadingScreen does a frame apart
	local skip = safe.SkipButton :: any
	local corner = programme.AbsolutePosition + programme.AbsoluteSize - safe.AbsolutePosition
	skip.Position = UDim2.fromOffset(corner.X / d.scale, corner.Y / d.scale)
	local limit = skip:FindFirstChildOfClass("UISizeConstraint")
	limit.MinSize = Vector2.new(math.floor(112 * s + 0.5), math.floor(44 * s + 0.5))
	limit.MaxSize = Vector2.new(math.floor(124 * s + 0.5), math.floor(48 * s + 0.5))
	skip.Label.TextSize = math.floor(math.floor(20 * s + 0.5) * d.f + 0.5)
	task.wait()
	task.wait()
	local limitY = skip.AbsolutePosition.Y
	local firstOver = 6
	for k = 1, 5 do
		local row = programme.List["Row" .. k] :: GuiObject
		if row.Visible and row.AbsolutePosition.Y + row.AbsoluteSize.Y > limitY then
			firstOver = math.min(firstOver, k)
		end
	end
	for k = firstOver, 5 do
		programme.List["Row" .. k].Visible = false
		lead.Dots["Dot" .. k].Visible = false
	end
end
local camera = workspace.CurrentCamera
local function look(from: Vector3, at: Vector3, fov: number)
	if _G.D41UiCaptureView == nil then
		_G.D41UiCaptureView = { cframe = camera.CFrame, fov = camera.FieldOfView }
	end
	camera.CFrame = CFrame.lookAt(from, at)
	camera.FieldOfView = fov
end
local function build(mode: string): string
	local old = CoreGui:FindFirstChild("ZZ_D41UiCapture")
	if old then
		old:Destroy()
	end
	if mode == "cleanup" then
		local view = _G.D41UiCaptureView
		if view then
			camera.CFrame = view.cframe
			camera.FieldOfView = view.fov
		end
		_G.D41UiCaptureView = nil
		_G.D41UiCapture = nil
		return "cleaned up: rig removed, camera " .. (if view then "restored" else "untouched")
	end
	local root = make("ScreenGui", { Name = "ZZ_D41UiCapture", IgnoreGuiInset = true, DisplayOrder = 1000, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, CoreGui)
	if mode == "sign" then
		look(Vector3.new(123, 6.5, -153), Vector3.new(123, 2.2, -142), 70)
		local beds = workspace.Map.FestivalField.PrizeBeds
		local player = beds.Bed1.BedSign.SignGui:Clone()
		player.Adornee = beds.Bed1.BedSign
		player.ZOffset = 1
		player.OwnerLabel.Text = "Partydude896's Prize Pumpkin"
		player.DaysLabel.Text = "Tended 37 days · Champion"
		player.Parent = root
		local grower = RS.Assets.Ui.GrowerSign:Clone()
		grower.Adornee = beds.Bed2.BedSign
		grower.Panel.OwnerLabel.Text = "Mabel's Prize Pumpkin"
		grower.Panel.GrowerMark.Text = "Fair grower"
		grower.Panel.DaysLabel.Text = "Tended 37 days · Champion"
		grower.Parent = root
		return "sign: a player's sign on Bed1, a grower's (Mabel, the longest owner line, 'Fair grower') on Bed2"
	end
	local d = DEVICES[mode]
	if d == nil then
		root:Destroy()
		return "unknown mode " .. mode
	end
	local _, full, safe = deviceFrame(root, d)
	for _, c in RF.LoadingBackdrop:GetChildren() do
		c:Clone().Parent = full
	end
	for _, c in RF.LoadingGui:GetChildren() do
		c:Clone().Parent = safe
	end
	local tall, s = arrange(safe.Programme, d)
	fillProgramme(safe, d, s)
	return string.format("%s: built %dx%d at %gx, %s, Fit %.2f, text F %.2f", mode, d.w, d.h, d.scale, if tall then "Tall" else "Wide", s, d.f)
end
_G.D41UiCapture = build
return "ui-designer capture rig installed"
