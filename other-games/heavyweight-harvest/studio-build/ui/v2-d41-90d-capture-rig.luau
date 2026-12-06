-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): the capture rig, fourth version (90c plus the world
-- modes for the templates: badge, badgehost, sign, signpair, trolley; the Studio camera is kept on the first world call and put back by
-- "cleanup"). The third version's note follows. It installs _G.D41Capture(mode)
-- and changes nothing in the place: every frame is built in CoreGui (not saved, not replicated) from CLONES of the
-- ReplicatedFirst guis and the Assets.Ui templates, filled with sample words; the real guis stay empty. Device modes draw a
-- device at its size (UIScale to fit the 2554 x 1153 viewport) with the Roblox top bar and, on landscape phones, the
-- thumbstick and jump button ghosted in. The backdrop's clones fill the whole device (ScreenInsets None); the LoadingGui's
-- clones fill the device's safe area (CoreUISafeInsets: the top bar, plus the notch and home-indicator insets of the
-- phones that have them). arrange() is the layout step the handoff gives LoadingScreen (arrangement, Fit, cap, places).
-- Modes: phone844, phone667, phone800, desktop, tablet, portraitphone, splash844, plain844, cleanup (the world modes
-- come with v2-d41-90d). Every call is recorded in v2-d41-91-capture-calls.luau.
local CoreGui = game:GetService("CoreGui")
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local src = RS.Shared.Config.Portraits.Source
local function image(key: string): string
	local family, a, b = string.match(key, "^(%a+)%.([%w_]+)%.?([%w_]*)$")
	local id
	if family == "Items" then
		id = string.match(src, "\n%s*" .. a .. " = (%d+)")
	elseif family == "Crops" then
		local s = string.find(src, "\n%s*" .. a .. " = {")
		id = if s then string.match(src, b .. " = (%d+)", s) else nil
	end
	return if id then "rbxassetid://" .. id else ""
end
-- art/loading/uploaded.json (the Game Master's uploads of 2026-10-16; Evening, Grow and Finale are not uploaded yet)
local PICTURES = {
	Opening = "rbxassetid://80168871180682",
	Field = "rbxassetid://115646186862093",
	Weighoff = "rbxassetid://85395617392433",
	Week = "rbxassetid://108970837515983",
	Lantern = "rbxassetid://93176958983400",
}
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

type Device = { w: number, h: number, scale: number, left: number, right: number, top: number, bottom: number, sticks: boolean }
local DEVICES: { [string]: Device } = {
	phone844 = { w = 844, h = 390, scale = 2, left = 47, right = 47, top = 58, bottom = 21, sticks = true },
	phone667 = { w = 667, h = 375, scale = 2, left = 0, right = 0, top = 58, bottom = 0, sticks = true },
	phone800 = { w = 800, h = 360, scale = 2, left = 0, right = 0, top = 58, bottom = 0, sticks = true },
	desktop = { w = 1920, h = 1080, scale = 1, left = 0, right = 0, top = 58, bottom = 0, sticks = false },
	tablet = { w = 768, h = 1024, scale = 1.05, left = 0, right = 0, top = 58, bottom = 20, sticks = false },
	portraitphone = { w = 390, h = 844, scale = 1.3, left = 0, right = 0, top = 105, bottom = 34, sticks = false },
}
DEVICES.splash844 = DEVICES.phone844
DEVICES.plain844 = DEVICES.phone844

-- Sample programmes (words as the handoff's Copy, dates as FairShowcase would write them for US Eastern).
local HALLOWEEN = {
	heading = "Today at the fair · Thu 29 Oct",
	picture = "Lantern",
	headline = "Lantern Nights",
	chip = "Halloween week",
	line = "Pick a lantern face for your Prize Pumpkin.",
	rows = {
		{ "Items.Event_LanternNight", "Lantern Nights", "Halloween week" },
		{ "Items.Prize", "Prize Pumpkin Season", "Grand Weigh-Off in 30 days" },
		{ "Crops.porcelain.plain", "Porcelain Doll week", "Until Fri 30 Oct" },
		{ "Items.Event_FirstFrost", "Fair evenings", "Next: First Frost, 9:07 AM" },
		{ "Items.Contest_1st", "The Weigh-Off", "Every 10 minutes" },
	},
}
local RELEASE = {
	heading = "Today at the fair · Thu 22 Oct",
	picture = "Opening",
	headline = "Prize Pumpkin Season",
	chip = "Opens Fri 23 Oct, 12:00 PM",
	line = "Grow one free giant all autumn.",
	rows = {
		{ "Items.Prize", "Prize Pumpkin Season", "Opens Fri 23 Oct, 12:00 PM" },
		{ "Items.Event_LanternNight", "Lantern Nights", "From Mon 26 Oct" },
		{ "Items.Contest_1st", "The Weigh-Off", "Every 10 minutes" },
		{ "Crops.atlantic.plain", "Grow a giant", "In your own patch" },
	},
}
local OPENING_DAY = {
	heading = "Today at the fair · Fri 23 Oct",
	picture = "Weighoff",
	headline = "Golden Hour now",
	chip = "More Golden pumpkins",
	line = "The sky changes, and so do the pumpkins. Weigh one!",
	rows = {
		{ "Items.Event_GoldenHour", "Golden Hour now", "More Golden pumpkins" },
		{ "Items.Prize", "Prize Pumpkin Season", "Grand Weigh-Off in 36 days" },
		{ "Crops.porcelain.plain", "Porcelain Doll week", "Until Fri 30 Oct" },
		{ "Items.Event_LanternNight", "Lantern Nights", "From Mon 26 Oct" },
		{ "Items.Contest_1st", "The Weigh-Off", "Every 10 minutes" },
	},
}

local function deviceFrame(root: ScreenGui, d: Device): (Frame, Frame, Frame)
	local dev = make("Frame", {
		Name = "Device",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(d.w, d.h),
		BackgroundColor3 = hex("#000000"),
		BackgroundTransparency = 0,
		ClipsDescendants = true,
		ZIndex = 1,
	}, root)
	make("UIScale", { Scale = d.scale }, dev)
	make("UIStroke", { Color = hex("#1b1b1b"), Thickness = 5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, dev)
	local full = make("Frame", { Name = "Full", Size = UDim2.fromOffset(d.w, d.h), BackgroundTransparency = 1, ZIndex = 1 }, dev)
	local safe = make("Frame", {
		Name = "Safe",
		Position = UDim2.fromOffset(d.left, d.top),
		Size = UDim2.fromOffset(d.w - d.left - d.right, d.h - d.top - d.bottom),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, dev)
	-- ghosts, last and on top
	local bar = make("Frame", { Name = "TopBar", Size = UDim2.fromOffset(d.w, 58), BackgroundColor3 = hex("#000000"),
		BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 50 }, dev)
	for i, x in { 16, 64 } do
		local b = make("Frame", { Name = "Icon" .. i, BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.55,
			BorderSizePixel = 0, Position = UDim2.fromOffset(d.left + x, 11), Size = UDim2.fromOffset(36, 36), ZIndex = 51 }, bar)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	end
	if d.sticks then
		local stick = make("Frame", { Name = "Thumbstick", BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.82,
			BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(110, d.h - 90),
			Size = UDim2.fromOffset(120, 120), ZIndex = 50 }, dev)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, stick)
		make("UIStroke", { Color = hex("#ffffff"), Transparency = 0.35, Thickness = 2 }, stick)
		local jump = make("Frame", { Name = "Jump", BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.8,
			BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(d.w - 95, d.h - 95),
			Size = UDim2.fromOffset(78, 78), ZIndex = 50 }, dev)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, jump)
		make("UIStroke", { Color = hex("#ffffff"), Transparency = 0.35, Thickness = 2 }, jump)
	end
	return dev, full, safe
end

-- what the handoff asks LoadingScreen's layout step to do: the arrangement (Tall below TallBelowAspect), the Fit scale
-- (the box over the arrangement's Reference, between 1 and MaxScale), the size that fills the box at that scale, the
-- arrangement's design-size cap and the three pieces' places
local function arrange(programme: any, d: Device): (boolean, number)
	local area = Vector2.new(d.w - d.left - d.right, d.h - d.top - d.bottom)
	local tall = area.X / area.Y < programme:GetAttribute("TallBelowAspect")
	local key = if tall then "Tall" else "Wide"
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
	programme:SetAttribute("Arrangement", key)
	return tall, s
end

local function fillProgramme(safe: Frame, sample: any)
	local splash = safe:FindFirstChild("Splash") :: Frame
	local programme = safe:FindFirstChild("Programme") :: any
	splash.Visible = false
	programme.Visible = true
	local lead = programme.Lead
	lead.Picture.Image = PICTURES[sample.picture]
	lead.Headline.Text = sample.headline
	lead.Chip.Text = sample.chip
	lead.Line.Text = sample.line
	lead.Dots.Visible = true
	for k = 1, 5 do
		local dot = lead.Dots["Dot" .. k]
		dot.Visible = k <= #sample.rows
		dot.BackgroundTransparency = if k == 1 then 0 else 1
	end
	local list = programme.List
	list.Heading.Text = sample.heading
	for k = 1, 5 do
		local row = list["Row" .. k]
		local r = sample.rows[k]
		row.Visible = r ~= nil
		if r then
			row.Icon.Image = image(r[1])
			row.NameLabel.Text = r[2]
			row.When.Text = r[3]
		end
		row.Highlight.Visible = k == 1
	end
	programme.Footer.Progress.Fill.Size = UDim2.fromScale(0.62, 1)
	programme.Footer.Status.Text = "Almost there"
	safe.SkipButton.Visible = true
end

-- World modes: template clones in CoreGui on real parts by Adornee, with sample words; the Studio camera frames them.
local camera = workspace.CurrentCamera
local function look(from: Vector3, at: Vector3, fov: number)
	if _G.D41CaptureView == nil then
		_G.D41CaptureView = { cframe = camera.CFrame, fov = camera.FieldOfView }
	end
	camera.CFrame = CFrame.lookAt(from, at)
	camera.FieldOfView = fov
end
local function setText(root: Instance, path: string, text: string)
	local cur: Instance = root
	for part in string.gmatch(path, "[^%.]+") do
		cur = cur:FindFirstChild(part) :: Instance
	end
	(cur :: TextLabel).Text = text
end
local function badgeOn(root: Instance, rig: Model, name: string, role: string, grower: boolean): BillboardGui
	local b = RS.Assets.Ui.FolkBadge:Clone()
	b.Adornee = rig:FindFirstChild("Head") :: BasePart
	setText(b, "Plate.NameLabel", name)
	setText(b, "Plate.Role", role)
	b.Plate.SunHat.Visible = grower
	b.Parent = root
	return b
end
local function sayOn(root: Instance, rig: Model, line: string): BillboardGui
	local s = RS.Assets.Ui.FolkSay:Clone()
	s.Adornee = rig:FindFirstChild("Head") :: BasePart
	setText(s, "Card.Label", line)
	s.Enabled = true
	s.Parent = root
	return s
end
local function signOn(root: Instance, bed: number, owner: string, days: string): SurfaceGui
	local g = RS.Assets.Ui.GrowerSign:Clone()
	g.Adornee = workspace.Map.FestivalField.PrizeBeds["Bed" .. bed].BedSign
	setText(g, "Panel.OwnerLabel", owner)
	setText(g, "Panel.GrowerMark", "Fair grower")
	setText(g, "Panel.DaysLabel", days)
	g.Parent = root
	return g
end
local function worldMode(mode: string, root: ScreenGui): string?
	local people = workspace.Map.Hub.People
	if mode == "badge" then
		look(Vector3.new(47, 7.2, 20), Vector3.new(58, 6.2, 20), 70)
		badgeOn(root, people.Fairgoer1, "Fern", "Fair grower", true)
		badgeOn(root, people.Fairgoer2, "Theo", "Fair grower", true)
		badgeOn(root, people.Fairgoer3, "Mabel", "Fair grower", true)
		sayOn(root, people.Fairgoer2, "Did you see the scale? I measure everything!")
		return "badge: built on Fairgoer1..3, a FolkSay line on Fairgoer2"
	elseif mode == "badgehost" then
		look(Vector3.new(33, 9, 8), Vector3.new(42.3, 8.2, 8), 70)
		badgeOn(root, people.Host, "Hattie Marrow", "Fair host", false)
		return "badgehost: built on the Host"
	elseif mode == "sign" then
		look(Vector3.new(123, 6.5, -141), Vector3.new(123, 2.2, -152), 70)
		signOn(root, 4, "Rosie's Prize Pumpkin", "Tended 7 days · Bronze")
		signOn(root, 5, "Bert's Prize Pumpkin", "Tended 5 days")
		return "sign: built on Bed4 and Bed5"
	elseif mode == "signpair" then
		look(Vector3.new(123, 6.5, -153), Vector3.new(123, 2.2, -142), 70)
		local player = workspace.Map.FestivalField.PrizeBeds.Bed1.BedSign.SignGui:Clone()
		player.Adornee = workspace.Map.FestivalField.PrizeBeds.Bed1.BedSign
		player.ZOffset = 1
		setText(player, "OwnerLabel", "Partydude896's Prize Pumpkin")
		setText(player, "DaysLabel", "Tended 2 days")
		player.Parent = root
		signOn(root, 2, "Fern's Prize Pumpkin", "Tended 7 days")
		return "signpair: a player's sign on Bed1, a grower's on Bed2"
	elseif mode == "trolley" then
		look(Vector3.new(51, 4.5, 16), Vector3.new(61, 2, 14), 70)
		local t = RS.Assets.Ui.TrolleyCard:Clone()
		t.Adornee = workspace.Map.Hub.GrowerTrolleys.Trolley1.Cart
		t.Enabled = true
		setText(t, "Card.Label", "Back for the bell")
		t.Parent = root
		return "trolley: built on Trolley1.Cart (Face " .. t.Face.Name .. ")"
	end
	return nil
end

local function build(mode: string): string
	local old = CoreGui:FindFirstChild("ZZ_D41Capture")
	if old then
		old:Destroy()
	end
	if mode == "cleanup" then
		local view = _G.D41CaptureView
		if view then
			camera.CFrame = view.cframe
			camera.FieldOfView = view.fov
		end
		_G.D41CaptureView = nil
		_G.D41Capture = nil
		return "cleaned up: rig removed, camera " .. (if view then "restored" else "untouched")
	end
	local world = { badge = true, badgehost = true, sign = true, signpair = true, trolley = true }
	if world[mode] then
		local root = make("ScreenGui", { Name = "ZZ_D41Capture", IgnoreGuiInset = true, DisplayOrder = 1000, ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, CoreGui)
		return worldMode(mode, root) :: string
	end
	local d = DEVICES[mode]
	if d == nil then
		return "unknown mode " .. mode
	end
	local root = make("ScreenGui", { Name = "ZZ_D41Capture", IgnoreGuiInset = true, DisplayOrder = 1000, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, CoreGui)
	local _, full, safe = deviceFrame(root, d)
	for _, c in RF.LoadingBackdrop:GetChildren() do
		c:Clone().Parent = full
	end
	for _, c in RF.LoadingGui:GetChildren() do
		c:Clone().Parent = safe
	end
	local tall, s = false, 1
	if mode == "plain844" then
		safe.Splash.Visible = false
		safe.Plain.Visible = true
		safe.SkipButton.Visible = false
	elseif mode ~= "splash844" then
		local sample = if mode == "phone667" then RELEASE elseif mode == "desktop" then OPENING_DAY else HALLOWEEN
		tall, s = arrange(safe.Programme, d)
		fillProgramme(safe, sample)
	end
	return string.format("%s: built %dx%d at %gx, %s, Fit %.2f", mode, d.w, d.h, d.scale, if tall then "Tall" else "Wide", s)
end
_G.D41Capture = build
return "capture rig installed"
