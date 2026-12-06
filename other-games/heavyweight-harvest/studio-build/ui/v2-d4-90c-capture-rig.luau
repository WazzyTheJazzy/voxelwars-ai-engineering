-- Version 3 (v2-d4-90c): as version 2, with the face ring's new Name (PickedRing, replay file 16).
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): the capture rig, version 2 (Edit). As v2-d4-90 (which ran first),
-- plus two fixes: (1) a UIScale does not scale UITextSizeConstraint limits (they cap the drawn pixels), so under the device's
-- UIScale 2 every TextScaled label drew at half its phone size; every UITextSizeConstraint in the rig's clones is now doubled
-- with the device, so the frames show true phone proportions; (2) CanvasPosition is in drawn pixels, so the races scroll uses the
-- drawn distance. It installs _G.D4Capture(mode) and changes nothing in the place: every frame is built in CoreGui (not saved,
-- not replicated) from CLONES of the new templates filled with sample words, and only the Studio camera moves (its CFrame and
-- FieldOfView are kept on the first call and put back by mode "cleanup"). Phone modes draw an 844 x 390 device at UIScale 2 in
-- the middle of the viewport with the Roblox top bar, thumbstick and jump button ghosted in, and widen the camera to FOV 92 so
-- the device shows a phone's 70 degrees. World modes put SurfaceGui or BillboardGui clones (ZOffset 1) on the real parts by
-- Adornee. Modes: hud, banner, season, races, faces, stall, boards, beds, arch, moon, cleanup. The calls that ran are in
-- v2-d4-91-capture-calls.luau; each frame was saved by world/d4-capture.ps1.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local src = RS.Shared.Config.Portraits.Source
local function image(key: string): string
	local family, a, b = string.match(key, "^(%a+)%.([%w_]+)%.?([%w_]*)$")
	local id
	if family == "Items" then
		id = string.match(src, "\n%s*" .. a .. " = (%d+)")
	else
		local s = string.find(src, "\n%s*" .. a .. " = {")
		id = if s then string.match(src, b .. " = (%d+)", s) else nil
	end
	return if id then "rbxassetid://" .. id else ""
end
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function set(root: Instance, path: string, text: string): TextLabel
	local cur: Instance = root
	for part in string.gmatch(path, "[^%.]+") do cur = (cur :: any)[part] end
	(cur :: TextLabel).Text = text
	return cur :: TextLabel
end
local camera = workspace.CurrentCamera
if _G.D4CaptureView == nil then
	_G.D4CaptureView = { cframe = camera.CFrame, fov = camera.FieldOfView }
end
local function look(from: Vector3, at: Vector3, fov: number)
	camera.CFrame = CFrame.lookAt(from, at)
	camera.FieldOfView = fov
end
local W, H, INSET = 844, 390, 58

-- the player's view at Bed1 (feet on its TendAnchor, the Classic camera 12.5 studs behind the head, 15 degrees down)
local function bedView(fov: number)
	local focus = Vector3.new(116, 5.5, -142)
	local dir = Vector3.new(0, -math.sin(math.rad(15)), math.cos(math.rad(15)))
	look(focus - dir * 12.5, focus, fov)
end

local function device(root: ScreenGui): (Frame, Frame, Frame)
	local dev = make("Frame", { Name = "Device", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), ZIndex = 1 }, root)
	make("UIScale", { Scale = 2 }, dev)
	make("UIStroke", { Color = hex("#1b1b1b"), Thickness = 5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, dev)
	-- dim the viewport outside the device (the device covers the centre 2W x 2H on screen)
	local function dim(name: string, anchor: Vector2, position: UDim2, size: UDim2)
		make("Frame", { Name = name, BackgroundColor3 = hex("#1b1b1b"), BackgroundTransparency = 0.25, BorderSizePixel = 0,
			AnchorPoint = anchor, Position = position, Size = size, ZIndex = 0 }, root)
	end
	dim("DimTop", Vector2.zero, UDim2.fromScale(0, 0), UDim2.new(1, 0, 0.5, -H))
	dim("DimBottom", Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(1, 0, 0.5, -H))
	dim("DimLeft", Vector2.zero, UDim2.new(0, 0, 0.5, -H), UDim2.new(0.5, -W, 0, 2 * H))
	dim("DimRight", Vector2.new(1, 0), UDim2.new(1, 0, 0.5, -H), UDim2.new(0.5, -W, 0, 2 * H))
	-- the Roblox top bar, thumbstick and jump button, ghosted
	local bar = make("Frame", { Name = "TopBar", BackgroundColor3 = hex("#000000"), BackgroundTransparency = 0.72, BorderSizePixel = 0, Size = UDim2.fromOffset(W, INSET), ZIndex = 50 }, dev)
	for i, x in { 16, 64 } do
		local b = make("Frame", { Name = "Icon" .. i, BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.55, BorderSizePixel = 0, Position = UDim2.fromOffset(x, 11), Size = UDim2.fromOffset(36, 36), ZIndex = 51 }, bar)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	end
	local stick = make("Frame", { Name = "Thumbstick", BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.82, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(110, 300), Size = UDim2.fromOffset(120, 120), ZIndex = 50 }, dev)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, stick)
	make("UIStroke", { Color = hex("#ffffff"), Transparency = 0.35, Thickness = 2 }, stick)
	local jump = make("Frame", { Name = "Jump", BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0.8, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(W - 95, H - 95), Size = UDim2.fromOffset(78, 78), ZIndex = 50 }, dev)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, jump)
	make("UIStroke", { Color = hex("#ffffff"), Transparency = 0.35, Thickness = 2 }, jump)
	local safe = make("Frame", { Name = "Safe", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, INSET), Size = UDim2.fromOffset(W, H - INSET), ZIndex = 1 }, dev)
	local full = make("Frame", { Name = "Full", BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H), ZIndex = 1 }, dev)
	return dev, safe, full
end

-- the HUD row as Hud lays it out, with sample words; the chip under it
local function hud(safe: Frame, chipShown: boolean)
	local layer = make("Frame", { Name = "Hud", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, safe)
	local c = {}
	for _, name in { "Purse", "GoalChip", "RoundMarker", "BagButton", "EventChip" } do
		c[name] = SG.HudGui[name]:Clone()
		c[name].Visible = true
		c[name].Parent = layer
	end
	c.Purse.AnchorPoint = Vector2.zero
	set(c.Purse, "CoinsLabel", "4,860")
	c.Purse.CoinIcon.Image = image("Items.Coin")
	set(c.GoalChip, "GoalLabel", "Tend your Prize Pumpkin")
	c.GoalChip.Icon.Image = image("Items.Prize")
	c.GoalChip.Progress.Visible = false
	c.GoalChip.Pips.Visible = false
	c.RoundMarker.Bell.Visible = true
	for k = 1, 2 do c.RoundMarker.Lanterns["Lantern" .. k].Flame.Visible = true end
	c.RoundMarker.Caption.Visible = true
	set(c.RoundMarker, "Caption.Face.CaptionLabel", "Weigh-off in 6:42")
	c.BagButton.BagIcon.Image = image("Items.SeedBag")
	c.BagButton.CountBadge.Visible = true
	local count = c.BagButton.CountBadge:FindFirstChild("CountLabel")
	if count then count.Text = "3" end
	c.EventChip.Visible = chipShown
	set(c.EventChip, "NameLabel", "Golden Hour")
	set(c.EventChip, "TimeLabel", "12:34 left")
	c.EventChip.Icon.Image = image("Items.Event_GoldenHour")
	task.wait()
	local pw, cw, mw = c.Purse.AbsoluteSize.X / 2, c.GoalChip.AbsoluteSize.X / 2, c.RoundMarker.AbsoluteSize.X / 2 -- the device's UIScale is 2
	local ph, ch, mh = c.Purse.AbsoluteSize.Y / 2, c.GoalChip.AbsoluteSize.Y / 2, c.RoundMarker.AbsoluteSize.Y / 2
	local gap = 10 * ph / 50
	local total = pw + gap + cw + gap + mw
	local rowY = c.GoalChip.Position.Y
	c.Purse.Position = UDim2.new(UDim.new(0.5, -total / 2), rowY)
	c.GoalChip.Position = UDim2.new(UDim.new(0.5, -total / 2 + pw + gap), rowY)
	c.RoundMarker.AnchorPoint = Vector2.new(0.5, 0.5)
	c.RoundMarker.Position = UDim2.new(0.5, -total / 2 + pw + gap + cw + gap + mw / 2, rowY.Scale, rowY.Offset + mh / 2)
	c.EventChip.Position = UDim2.new(0.019, 0, rowY.Scale, rowY.Offset + math.max(ph, ch, mh) + 6)
	return c
end

local function seasonPage(satchel: Frame)
	local p = satchel.Pages.SeasonPage
	set(p, "Header.TitleLabel", "Prize Pumpkin Season")
	set(p, "Header.FinaleLabel", "Grand Weigh-Off · Sat 28 Nov, 1:00 PM")
	set(p, "Header.DaysLeftLabel", "44 days to go").Visible = true
	set(p, "PrizeCard.WeightLabel", "470 lbs")
	set(p, "PrizeCard.DaysLabel", "Tended 2 days")
	set(p, "PrizeCard.NextMedalLabel", "Bronze at 2,500 lbs")
	set(p, "PrizeCard.StatusLabel", "Next tend in 2h 40m")
	p.PrizeCard.ShowMeButton.Visible = true
	for i, tier in { "Bronze", "Silver", "Gold", "Champion" } do
		set(p.Medals, tier .. ".LbsLabel", ({ "2,500 lbs", "7,500 lbs", "15,000 lbs", "30,000 lbs" })[i])
		p.Medals[tier].Picture.ImageTransparency = 0.62
	end
	p.Medals.Bronze.NextOutline.Visible = true
	local evenings = {
		{ "Golden Hour", "More Golden pumpkins", "Now · 12:34 left", "Items.Event_GoldenHour" },
		{ "First Frost", "More Frosted pumpkins", "5:07 PM", "Items.Event_FirstFrost" },
		{ "Harvest Moon", "More Moonlit pumpkins", "6:07 PM", "Items.Event_HarvestMoon" },
	}
	for k, e in evenings do
		local row = p.Evenings["Evening" .. k]
		set(row, "NameLabel", e[1])
		set(row, "LookLabel", e[2])
		set(row, "TimeLabel", e[3])
		row.Icon.Image = image(e[4])
	end
	p.Evenings.Evening1.NowGlow.Visible = true
	p.WeekCard.Portrait.Image = image("Crops.porcelain.plain")
	set(p, "WeekCard.NameLabel", "Porcelain Doll")
	set(p, "WeekCard.UntilLabel", "Until Fri 30 Oct, 4:00 PM")
	set(p, "WeekCard.NextLabel", "Next: Black Futsu · Fri 30 Oct")
	set(p, "WeekRace.Title", "This week's heaviest Porcelain Doll")
	set(p, "PrizeRace.Title", "Top Prize Pumpkins")
	local week = { { "SunnyGrower", "1,284" }, { "Fernleaf", "1,102" }, { "OakAndAcorn", "980" }, { "HarvestHal", "776" }, { "MossyBoots", "731" }, { "Partydude896", "640" } }
	local prize = { { "SunnyGrower", "2,140" }, { "MossyBoots", "1,960" }, { "Fernleaf", "1,520" }, { "Partydude896", "470" } }
	for k = 1, 10 do
		for _, pair in { { p.WeekRace, week }, { p.PrizeRace, prize } } do
			local row = pair[1]["Row" .. k]
			local entry = pair[2][k]
			set(row, "RankLabel", if entry then tostring(k) else "")
			set(row, "NameLabel", if entry then entry[1] elseif k == #pair[2] + 1 then "Your pumpkin could be here" else "")
			set(row, "LbsLabel", if entry then entry[2] .. " lbs" else "")
			if entry and entry[1] == "Partydude896" then row.NameLabel.TextColor3 = hex("#c8473a") end
		end
	end
	set(p, "WeekRace.YouLabel", "Your best: 640 lbs · #6")
	set(p, "WeekRace.EndsLabel", "Race ends Fri 30 Oct, 4:00 PM")
	set(p, "WeekRace.NoteLabel", "Boosts and passes count in the weekly race")
	set(p, "PrizeRace.YouLabel", "You: 470 lbs · #4")
	-- the Season tab selected (Satchel.selectTab's colours)
	for _, tab in satchel.Tabs:GetChildren() do
		if tab:IsA("GuiButton") then
			local on = tab.Name == "SeasonTab"
			tab.Face.BackgroundColor3 = if on then hex("#f3e3c3") else hex("#6e4527")
			tab.Face.BottomCover.BackgroundColor3 = tab.Face.BackgroundColor3
			tab.Label.TextColor3 = if on then hex("#4a2e1a") else hex("#fff3dc")
			tab.Label.Outline.Enabled = not on
		end
	end
	for _, page in satchel.Pages:GetChildren() do
		if page:IsA("GuiObject") then page.Visible = page.Name == "SeasonPage" end
	end
	return p
end

local function stallCard(list: Instance, template: Frame, order: number, id: string, name: string, rarity: number, price: string, left: number, fall: boolean)
	local card = template:Clone()
	card.Name = "Card_" .. id
	card.LayoutOrder = order
	card.Visible = true
	local color = hex(({ "#c9a46a", "#4fa84a", "#3d7bd9", "#8a5cc8", "#f2c230" })[rarity])
	card.RarityBand.BackgroundColor3 = color
	card.RarityBand.BandBottom.BackgroundColor3 = color
	card.RarityPill.BackgroundColor3 = color
	card.RarityPill.RarityLabel.Text = ({ "Common", "Uncommon", "Rare", "Epic", "Legendary" })[rarity]
	card.Portrait.Image = image("Crops." .. id .. ".plain")
	card.NameLabel.Text = name
	card.MoonBadge.Visible = false
	card.BuyButton.PriceLabel.Text = price
	card.BuyButton.CoinIcon.Image = image("Items.Coin")
	card.StockLeft.Text = left .. " left"
	for k = 1, 6 do card.StockDots["Dot" .. k].Visible = k <= left end
	card.NewBadge.Visible = fall
	card.UntilLabel.Visible = fall
	if fall then
		card.NewBadge.Label.Text = "New this week"
		card.UntilLabel.Text = "Until Fri 4:00 PM"
		card.NameLabel.TextYAlignment = Enum.TextYAlignment.Top
	end
	card.Parent = list
end

local function surfaceClone(gui: Instance, adornee: BasePart, root: Instance): SurfaceGui
	local c = gui:Clone() :: SurfaceGui
	c.Adornee = adornee
	c.ZOffset = 1
	c.Parent = root
	return c
end

-- the device's UIScale 2 doubles fixed TextSize but not UITextSizeConstraint limits: double those in the rig's clones too
local function doubleLimits(root: Instance)
	for _, d in root:GetDescendants() do
		if d:IsA("UITextSizeConstraint") then
			d.MaxTextSize = math.min(100, d.MaxTextSize * 2)
			d.MinTextSize = math.min(d.MaxTextSize, d.MinTextSize * 2)
		end
	end
end

local function build(mode: string): string
	local old = CoreGui:FindFirstChild("ZZ_D4Capture")
	if old then old:Destroy() end
	if mode == "cleanup" then
		local view = _G.D4CaptureView
		if view then
			camera.CFrame = view.cframe
			camera.FieldOfView = view.fov
		end
		_G.D4CaptureView = nil
		_G.D4Capture = nil
		return "cleaned up: camera restored, rig removed"
	end
	local root = make("ScreenGui", { Name = "ZZ_D4Capture", IgnoreGuiInset = true, DisplayOrder = 1000, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, CoreGui)
	local ff = workspace.Map.FestivalField
	if mode == "hud" or mode == "banner" or mode == "faces" then
		bedView(92)
		local _, safe, full = device(root)
		hud(safe, mode == "hud")
		if mode == "hud" then
			local action = make("Frame", { Name = "Action", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, safe)
			local bubble = SG.ActionGui.Bubble:Clone()
			bubble.Visible = true
			bubble.AnchorPoint = Vector2.new(0.5, 0.5)
			bubble.Position = UDim2.fromScale(0.66, 0.52)
			bubble:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = (208 + 6 + 84 + 20) / 96
			for _, b in bubble.Buttons:GetChildren() do
				if b:IsA("GuiButton") then b.Visible = b.Name == "TendButton" or b.Name == "FaceButton" end
			end
			set(bubble.Buttons.TendButton, "Label", "Tend")
			set(bubble.Buttons.TendButton, "StatusLabel", "2 of 4 today")
			bubble.Buttons.TendButton.Glow.Visible = true
			set(bubble.Buttons.FaceButton, "Label", "Lantern face")
			bubble.Buttons.FaceButton.Portrait.Image = image("Items.Face_smile")
			bubble.Parent = action
		elseif mode == "banner" then
			local banner = SG.MomentGui.PrizeBanner:Clone()
			banner.Visible = true
			set(banner, "TitleLabel", "Day 2 · 470 lbs")
			set(banner, "DetailLabel", "+220 lbs for your Prize Pumpkin!")
			banner.Portrait.Image = image("Items.Prize")
			banner.Parent = full
		else
			local picker = SG.SeasonGui.FacePicker:Clone()
			picker.Visible = true
			picker.Faces.Face2.PickedRing.Visible = true
			picker.Parent = make("Frame", { Name = "Season", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, safe)
		end
		doubleLimits(root)
		return mode .. ": built"
	elseif mode == "season" or mode == "races" then
		bedView(92)
		local _, safe = device(root)
		hud(safe, false)
		local satchel = SG.SatchelGui.Satchel:Clone()
		satchel.Visible = true
		local page = seasonPage(satchel)
		satchel.Parent = make("Frame", { Name = "Satchel", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, safe)
		doubleLimits(root)
		task.wait()
		page.CanvasSize = UDim2.fromOffset(0, page.UIListLayout.AbsoluteContentSize.Y / 2 + 8)
		task.wait()
		if mode == "races" then
			page.CanvasPosition = Vector2.new(0, page.CanvasPosition.Y + (page.WeekRace.AbsolutePosition.Y - page.AbsolutePosition.Y) - 8)
		end
		return mode .. ": built, page content " .. math.floor(page.UIListLayout.AbsoluteContentSize.Y / 2) .. " px"
	elseif mode == "stall" then
		bedView(92)
		local _, safe = device(root)
		hud(safe, false)
		local stall = SG.StallGui.Stall:Clone()
		stall.Visible = true
		stall.Title.TitleLabel.Text = "Seed Stall"
		local template = stall.Cards.RowTemplate
		stallCard(stall.Cards, template, 1, "porcelain", "Porcelain Doll", 2, "500", 3, true)
		stallCard(stall.Cards, template, 2, "patch", "Patch Pumpkin", 1, "20", 6, false)
		stallCard(stall.Cards, template, 3, "sugarpie", "Sugar Pie", 1, "150", 4, false)
		stallCard(stall.Cards, template, 4, "lumina", "Lumina", 2, "750", 2, false)
		stall.Parent = make("Frame", { Name = "Stall", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, safe)
		doubleLimits(root)
		return "stall: built"
	elseif mode == "boards" then
		look(Vector3.new(80, 9.5, -106), Vector3.new(99, 6.5, -106), 70)
		local week = surfaceClone(ff.WeekRaceBoard.RaceFace.RaceGui, ff.WeekRaceBoard.RaceFace, root)
		set(week, "Title", "This week's heaviest Porcelain Doll")
		set(week, "Sub", "Boosts and passes count in the weekly race")
		for k, row in { "1. SunnyGrower: 1,284 lbs", "2. Fernleaf: 1,102 lbs", "3. OakAndAcorn: 980 lbs", "4. HarvestHal: 776 lbs", "5. MossyBoots: 731 lbs" } do set(week, "Row" .. k, row) end
		local prize = surfaceClone(ff.PrizeRaceBoard.RaceFace.RaceGui, ff.PrizeRaceBoard.RaceFace, root)
		set(prize, "Title", "Top Prize Pumpkins")
		for k, row in { "1. SunnyGrower: 2,140 lbs", "2. MossyBoots: 1,960 lbs", "3. Fernleaf: 1,520 lbs", "4. Partydude896: 470 lbs", "Your pumpkin could be here" } do set(prize, "Row" .. k, row) end
		return "boards: built"
	elseif mode == "beds" then
		look(Vector3.new(125, 7.5, -160), Vector3.new(130, 2, -142), 70)
		local samples = { { "Partydude896's Prize Pumpkin", "Tended 2 days" }, { "Prize bed", "Plant it here" }, { "SunnyGrower's Prize Pumpkin", "Tended 9 days" } }
		for k = 1, 3 do
			local sign = ff.PrizeBeds["Bed" .. k].BedSign
			local g = surfaceClone(sign.SignGui, sign, root)
			set(g, "OwnerLabel", samples[k][1])
			set(g, "DaysLabel", samples[k][2])
		end
		return "beds: built"
	elseif mode == "arch" then
		look(Vector3.new(90, 8, -38), Vector3.new(90, 10.5, -59), 70)
		local g = surfaceClone(ff.Entrance.ArchSign.SignGui, ff.Entrance.ArchSign, root)
		set(g, "TitleLabel", "Prize Pumpkin Field")
		return "arch: built"
	elseif mode == "moon" then
		local mark = workspace.Map.Hub.WeighStage.WeighCameraMark
		camera.CFrame = mark.CFrame
		camera.FieldOfView = 70
		local windmill = workspace.Map.Countryside.Middle.Windmill
		local anchor = windmill:FindFirstChildWhichIsA("BasePart", true)
		local cf = windmill:GetBoundingBox()
		local flat = Vector3.new(cf.Position.X - mark.Position.X, 0, cf.Position.Z - mark.Position.Z).Unit
		local moonAt = mark.Position + flat * 700 + Vector3.new(0, 700 * math.tan(math.rad(8.5)), 0)
		local moon = RS.Assets.Ui.MoonBillboard:Clone()
		moon.Adornee = anchor
		moon.StudsOffsetWorldSpace = moonAt - anchor.Position
		moon.Parent = root
		return string.format("moon: built at (%.0f, %.0f, %.0f)", moonAt.X, moonAt.Y, moonAt.Z)
	end
	root:Destroy()
	return "unknown mode " .. mode
end
_G.D4Capture = build
return "capture rig installed (camera kept: " .. tostring(_G.D4CaptureView.cframe.Position) .. ", FOV " .. _G.D4CaptureView.fov .. ")"
