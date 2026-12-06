-- 26-moments.luau (VoxelWars cartoon UI round, rollout, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent: destroys and rebuilds every moment in StarterGui.Moments but
-- CrateReveal (ui/23). Contract: ui/CONTRACT-rollout.md. Instances only, no scripts.
-- Rays carry the kit's spin attribute, so UIKit.BindTree(moments) spins them while they show.
-- Rays sit behind a moment's plate: the root is transparent and Plate is its sibling, so light spills past the card.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()

local moments = game:GetService("StarterGui"):FindFirstChild("Moments")
assert(moments, "missing Moments")
assert(game:GetService("ServerStorage"):FindFirstChild("UIBackup_Pixel"), "run ui/21-backup.luau first")

local RYY = Enum.SizeConstraint.RelativeYY
local CENTER = Vector2.new(0.5, 0.5)
local TOP_CENTER = Vector2.new(0.5, 0)
local LEFT_MIDDLE = Vector2.new(0, 0.5)
local BANNER_SLOT_PX = 56 -- top centre, clear of the wallet, the station grid and the right column
local OVER_POSITION = UDim2.fromOffset(-80, -100)
local OVER_SIZE = UDim2.new(1, 160, 1, 200)
local POP_POOL = 12
local FLY_POOL = Theme.Fx.MaxBurstSprites
local Z = { Moment = 1, Banner = 6, Pop = 40, Fly = 50 }

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function plate(parent: Instance, key: string, surface: string?, zIndex: number): Frame
	local frame = make("Frame", {
		Name = "Plate",
		BackgroundColor3 = Theme.Colors.GradientBase,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = zIndex,
	}, parent)
	make("UIGradient", { Color = Theme.Gradients[key], Rotation = Theme.GradientRotation.Default }, frame)
	make("UICorner", { CornerRadius = UDim.new(0, Theme.Corners.Card) }, frame)
	make("UIStroke", {
		Name = "Border",
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Colors.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Thickness = Theme.Strokes.Border.Card,
	}, frame)
	if surface then
		local layers = make("Frame", {
			Name = "Layers",
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1),
		}, frame)
		UIKit.Overlays(layers, surface, Theme.Corners.Card)
	end
	return frame
end

local function root(name: string, props: { [string]: any }, maxSize: Vector2?, minSize: Vector2?): Frame
	local frame = make("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = Z.Moment })
	for key, value in props do
		frame[key] = value
	end
	if maxSize or minSize then
		make("UISizeConstraint", {
			MaxSize = maxSize or Vector2.new(math.huge, math.huge),
			MinSize = minSize or Vector2.zero,
		}, frame)
	end
	return frame
end

local function rays(parent: Instance, position: UDim2, size: number, color: Color3, transparency: number, zIndex: number, maxPx: number?)
	local image = UIKit.RayBurst(parent, {
		Name = "Rays",
		ImageColor3 = color,
		ImageTransparency = transparency,
		Position = position,
		Size = UDim2.fromScale(size, size),
		SizeConstraint = RYY,
		ZIndex = zIndex,
	}).Instance
	if maxPx then
		make("UISizeConstraint", { MaxSize = Vector2.new(maxPx, maxPx) }, image)
	end
	return image
end

for _, name in { "LevelUp", "RewardToast", "QueueFound", "Notice", "Countdown", "Victory", "Defeated", "MediumBanner", "PopLayer", "FlyLayer" } do
	local old = moments:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- End of match: full-size, staged like the chest. Victory celebrates, Defeated stays calm with no rainbow -------------
local function endMoment(name: string, title: string, dim: number, raysColor: Color3, raysAlpha: number, titleGradient: string, goldGradient: string, xpGradient: string)
	local frame = root(name, { Size = UDim2.fromScale(1, 1) })
	make("Frame", {
		Name = "Dim",
		BackgroundColor3 = Color3.fromHex("#0A0C1A"),
		BackgroundTransparency = dim,
		BorderSizePixel = 0,
		Position = OVER_POSITION,
		Size = OVER_SIZE,
		ZIndex = 1,
	}, frame)
	rays(frame, UDim2.fromScale(0.5, 0.38), 1.25, raysColor, raysAlpha, 3, 900)
	UIKit.ThickText(frame, {
		Name = "Title",
		AnchorPoint = CENTER,
		FontKey = "Title",
		GradientKey = titleGradient,
		Position = UDim2.fromScale(0.5, 0.3), -- with its width, clear of the jump zone at 844x390
		Size = UDim2.fromScale(0.6, 0.26),
		SizeTier = "Hero",
		Text = title,
		ZIndex = 4,
	})
	UIKit.ThickText(frame, {
		Name = "GoldLine",
		AnchorPoint = CENTER,
		GradientKey = goldGradient,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.11),
		SizeTier = "Title",
		Text = "+120g",
		ZIndex = 4,
	})
	UIKit.ThickText(frame, {
		Name = "XpLine",
		AnchorPoint = CENTER,
		GradientKey = xpGradient,
		Position = UDim2.fromScale(0.5, 0.61),
		Size = UDim2.fromScale(0.5, 0.11),
		SizeTier = "Title",
		Text = "+80 XP",
		ZIndex = 4,
	})
	return frame
end

local victory = endMoment("Victory", "Victory", 0.45, Color3.fromHex("#FFE17A"), 0.25, "Legendary", "Legendary", "Uncommon")
local rainbow = make("ImageLabel", {
	Name = "Rainbow",
	AnchorPoint = Vector2.new(0.5, 0.75),
	BackgroundTransparency = 1,
	Image = Theme.Art.RainbowArc,
	ImageTransparency = 0.2,
	Position = UDim2.fromScale(0.5, 0.52),
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromScale(1.9, 0.95),
	SizeConstraint = RYY,
	ZIndex = 2,
}, victory)
make("UISizeConstraint", { MaxSize = Vector2.new(1100, 550) }, rainbow)
victory.Parent = moments

endMoment("Defeated", "Good fight", 0.35, Color3.fromHex("#5A7FA8"), 0.72, "Rare", "Common", "Common").Parent = moments

-- LevelUp -------------------------------------------------------------------------------------------------------
local levelUp = root("LevelUp", {
	AnchorPoint = CENTER,
	Position = UDim2.fromScale(0.5, 0.36),
	Size = UDim2.fromScale(0.46, 0.3),
}, Vector2.new(560, 170), Vector2.new(300, 90))
rays(levelUp, UDim2.fromScale(0.5, 0.5), 3.2, Color3.fromHex("#FFE17A"), 0.2, 1)
plate(levelUp, "CardStarter", "CardHalftone", 2)
UIKit.ThickText(levelUp, {
	Name = "Title",
	FontKey = "Title",
	Position = UDim2.fromScale(0.05, 0.06),
	Size = UDim2.fromScale(0.9, 0.52),
	SizeTier = "Hero",
	Text = "Level 4",
	ZIndex = 3,
})
UIKit.ThickText(levelUp, {
	Name = "RewardLine",
	Position = UDim2.fromScale(0.05, 0.6),
	Size = UDim2.fromScale(0.9, 0.32),
	SizeTier = "Body",
	Text = "+50g   +5 Gems",
	ZIndex = 3,
})
levelUp.Parent = moments

-- The top-centre banner slot: RewardToast, QueueFound and Notice, one at a time -----------------------------------
local function bannerSlot(name: string, height: number, key: string, surface: string?, maxHeight: number?): Frame
	local frame = root(name, {
		AnchorPoint = TOP_CENTER,
		Position = UDim2.new(0.5, 0, 0, BANNER_SLOT_PX),
		Size = UDim2.fromScale(0.36, height),
	}, Vector2.new(460, maxHeight or 140), Vector2.new(300, 44))
	plate(frame, key, surface, 1)
	return frame
end

local toast = bannerSlot("RewardToast", 0.27, "Body")
UIKit.ThickText(toast, {
	Name = "Title",
	FontKey = "Title",
	Position = UDim2.fromScale(0.05, 0.03),
	Size = UDim2.fromScale(0.9, 0.24),
	SizeTier = "Small",
	Text = "Match rewards",
	ZIndex = 2,
})
for _, row in {
	{ "GoldLine", 0.27, "Gold", "+120g", true },
	{ "XpLine", 0.51, "Xp", "+80 XP", true },
	{ "BonusLine", 0.75, "Gold", "First win today +150g", false },
} do
	local line = make("Frame", {
		Name = row[1],
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.05, row[2]),
		Size = UDim2.fromScale(0.9, 0.24),
		Visible = row[5],
		ZIndex = 2,
	}, toast)
	local icon = make("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, 0.05),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(0.9, 0.9),
		SizeConstraint = RYY,
	}, line)
	UIKit.SetIcon(icon, row[3])
	UIKit.ThickText(line, {
		Name = "Text",
		Position = UDim2.fromScale(0.12, 0),
		Size = UDim2.fromScale(0.88, 1),
		SizeTier = "Small",
		Text = row[4],
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end
toast.Parent = moments

local found = bannerSlot("QueueFound", 0.13, "CardGems", "CardStudded", 64) -- 64 keeps it above an open panel's title at desktop
UIKit.ThickText(found, {
	Name = "Text",
	FontKey = "Title",
	Position = UDim2.fromScale(0.05, 0.1),
	Size = UDim2.fromScale(0.9, 0.8),
	SizeTier = "Title",
	Text = "Match found!",
	ZIndex = 2,
})
found.Parent = moments

local notice = bannerSlot("Notice", 0.13, "Body", nil, 64)
UIKit.ThickText(notice, {
	Name = "Text",
	Position = UDim2.fromScale(0.04, 0.1),
	Size = UDim2.fromScale(0.92, 0.8),
	SizeTier = "Body",
	Text = "PixelPike unboxed Crown (Legendary)!",
	ZIndex = 2,
})
notice.Parent = moments

-- Countdown -----------------------------------------------------------------------------------------------------
local countdown = root("Countdown", {
	AnchorPoint = CENTER,
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromScale(0.4, 0.4),
})
local number = UIKit.ThickText(countdown, {
	Name = "Number",
	FontKey = "Title",
	GradientKey = "Legendary",
	SizeTier = "Hero",
	Text = "3",
})
number.UITextSizeConstraint.MaxTextSize = 120
countdown.Parent = moments

-- Medium tier: purchase, class unlock, upgrade, Index claim ---------------------------------------------------------
local medium = root("MediumBanner", {
	AnchorPoint = CENTER,
	Position = UDim2.fromScale(0.5, 0.3),
	Size = UDim2.fromScale(0.46, 0.3),
	ZIndex = Z.Banner,
}, Vector2.new(520, 150), Vector2.new(320, 90))
rays(medium, UDim2.fromScale(0.13, 0.5), 2.6, Color3.fromHex("#FFFFFF"), 0.35, 1)
plate(medium, "HeaderLime", "CardHalftone", 2)
local mediumIcon = make("ImageLabel", {
	Name = "Icon",
	AnchorPoint = LEFT_MIDDLE,
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.03, 0.5),
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromScale(0.78, 0.78),
	SizeConstraint = RYY,
	ZIndex = 3,
}, medium)
UIKit.SetIcon(mediumIcon, "Check")
UIKit.ThickText(medium, {
	Name = "Title",
	FontKey = "Title",
	Position = UDim2.fromScale(0.27, 0.1),
	Size = UDim2.fromScale(0.69, 0.46),
	SizeTier = "Title",
	Text = "Bought!",
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
UIKit.ThickText(medium, {
	Name = "Subtitle",
	Position = UDim2.fromScale(0.27, 0.58),
	Size = UDim2.fromScale(0.69, 0.3),
	SizeTier = "Small",
	Text = "Autumn Cape",
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
})
medium.Parent = moments

-- Small tier and the wallet flight: pools the script reuses, nothing here takes input ----------------------------------
local popLayer = make("Frame", {
	Name = "PopLayer",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	ZIndex = Z.Pop,
})
for index = 1, POP_POOL do
	UIKit.ThickText(popLayer, {
		Name = "Pop" .. index,
		AnchorPoint = CENTER,
		FontKey = "Title",
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.fromScale(0.5, 0.11),
		SizeTier = "Title",
		Text = "",
		Visible = false,
	})
end
popLayer.Parent = moments

local flyLayer = make("Frame", {
	Name = "FlyLayer",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	ZIndex = Z.Fly,
})
for index = 1, FLY_POOL do
	make("ImageLabel", {
		Name = "Fly" .. index,
		AnchorPoint = CENTER,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(32, 32),
		Visible = false,
	}, flyLayer)
end
flyLayer.Parent = moments

return "Moments rebuilt, " .. #moments:GetDescendants() .. " descendants"
