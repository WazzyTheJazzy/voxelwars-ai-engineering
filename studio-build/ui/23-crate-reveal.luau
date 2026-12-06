-- 23-crate-reveal.luau (VoxelWars cartoon UI round, look slice, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent: destroys and rebuilds Moments.CrateReveal.
-- Spec: reports/v1/experience-designer-ui-art.md section 5. Instances only, no scripts.
-- Saved state is the reveal's end frame with its effects hidden; the script drives everything from there.
-- Crate.Image stays empty: the script sets it from Theme.Art.Chest_<Wood|Gem>_<Closed|Open> at run time.
-- Crate.Beams is a zero-size frame at the chest mouth, so its AbsolutePosition is where the item starts its arc.
-- Beams use LightBeamPivot, whose narrow end is the image's centre, because a GuiObject rotates around its centre
-- whatever its AnchorPoint. Keep AnchorPoint (0.5, 0.5) and Position 0,0, set Rotation freely, and size a beam at run
-- time from the chest: width 0.38 x Crate, height 2 x 0.97 x Crate (the image's lower half is empty). Grow it by
-- tweening Size.Y from 0. A zero-size parent gives scale sizes nothing to work from, hence the offsets.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()

local moments = game:GetService("StarterGui"):FindFirstChild("Moments")
assert(moments, "missing Moments")
assert(game:GetService("ServerStorage"):FindFirstChild("UIBackup_Pixel"), "run ui/21-backup.luau first")

local LIGHT_BEAM_PIVOT = "rbxassetid://91950997458872" -- art/uploaded-ui.json
local SOFT_GLOW = "rbxassetid://100581360299627" -- art/icons/glow-soft.png
local NEUTRAL_GLOW = Color3.fromHex("#FFF2A6")
local DIM = Color3.fromHex("#0A0C1A")
local RYY = Enum.SizeConstraint.RelativeYY
local CENTER = Vector2.new(0.5, 0.5)
local TOP_CENTER = Vector2.new(0.5, 0)
local BOTTOM_CENTER = Vector2.new(0.5, 1)
local MOUTH = UDim2.fromScale(0.457, 0.623) -- the chest mouth in the sprite
local SPARKLE_POOL = Theme.Fx.MaxBurstSprites

local LAYER = {
	Dim = 1,
	Rainbow = 2,
	Glow = 3,
	Rays = 4,
	Crate = 5,
	ItemGlow = 6,
	Item = 7,
	Sparkles = 8,
	Text = 9,
	Buttons = 10,
	Flash = 11,
}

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

local function image(parent: Instance, name: string, props: { [string]: any }, maxSize: Vector2?)
	local label = make("ImageLabel", { Name = name, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit })
	for key, value in props do
		label[key] = value
	end
	if maxSize then
		make("UISizeConstraint", { MaxSize = maxSize }, label)
	end
	label.Parent = parent
	return label
end

local old = moments:FindFirstChild("CrateReveal")
if old then
	old:Destroy()
end

local reveal = make("Frame", {
	Name = "CrateReveal",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
})

-- Dim and Flash overscan past the safe area, so no bright band shows beside a notch or under the top bar.
local OVER_POSITION = UDim2.fromOffset(-80, -100)
local OVER_SIZE = UDim2.new(1, 160, 1, 200)
make("Frame", {
	Name = "Dim",
	BackgroundColor3 = DIM,
	BackgroundTransparency = 0.18,
	BorderSizePixel = 0,
	Position = OVER_POSITION,
	Size = OVER_SIZE,
	ZIndex = LAYER.Dim,
}, reveal)

image(reveal, "Rainbow", {
	AnchorPoint = Vector2.new(0.5, 0.75),
	Image = Theme.Art.RainbowArc,
	Position = UDim2.fromScale(0.5, 0.6),
	Size = UDim2.fromScale(1.9, 0.95),
	SizeConstraint = RYY,
	Visible = false,
	ZIndex = LAYER.Rainbow,
}, Vector2.new(1100, 550))

image(reveal, "Glow", {
	AnchorPoint = CENTER,
	Image = SOFT_GLOW,
	ImageColor3 = NEUTRAL_GLOW,
	ImageTransparency = 0.55,
	Position = UDim2.fromScale(0.5, 0.75),
	Size = UDim2.fromScale(0.9, 0.9),
	SizeConstraint = RYY,
	ZIndex = LAYER.Glow,
}, Vector2.new(640, 640))

local rays = UIKit.RayBurst(reveal, {
	Name = "Rays",
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromScale(1.2, 1.2),
	SizeConstraint = RYY,
	Spin = false,
	Visible = false,
	ZIndex = LAYER.Rays,
}).Instance
make("UISizeConstraint", { MaxSize = Vector2.new(900, 900) }, rays)

local crate = image(reveal, "Crate", {
	AnchorPoint = BOTTOM_CENTER,
	Image = "",
	Position = UDim2.new(0.5, 0, 1, 8), -- the sprite's empty foot sits below the safe area, at any Crate size
	Size = UDim2.fromScale(0.74, 0.74),
	SizeConstraint = RYY,
	ZIndex = LAYER.Crate,
}, Vector2.new(460, 460))

-- Children of Crate, so they drop and shake with it. The saved Size is for the phone's 245 px chest; the script resizes.
local beams = make("Frame", {
	Name = "Beams",
	BackgroundTransparency = 1,
	Position = MOUTH,
	Size = UDim2.fromOffset(0, 0),
	ZIndex = 1,
}, crate)
for index = 1, 5 do
	image(beams, "Beam" .. index, {
		AnchorPoint = CENTER,
		Image = LIGHT_BEAM_PIVOT,
		ScaleType = Enum.ScaleType.Stretch,
		Size = UDim2.fromOffset(93, 475),
		Visible = false,
		ZIndex = index,
	})
end

image(reveal, "ItemGlow", {
	AnchorPoint = CENTER,
	Image = SOFT_GLOW,
	ImageTransparency = 0.1,
	Position = UDim2.fromScale(0.5, 0.42),
	Size = UDim2.fromScale(0.62, 0.62),
	SizeConstraint = RYY,
	Visible = false,
	ZIndex = LAYER.ItemGlow,
}, Vector2.new(440, 440))

local item = image(reveal, "Item", {
	AnchorPoint = CENTER,
	Position = UDim2.fromScale(0.5, 0.42),
	Size = UDim2.fromScale(0.3, 0.3),
	SizeConstraint = RYY,
	ZIndex = LAYER.Item,
}, Vector2.new(220, 220))
UIKit.SetIcon(item, "Cos_Head_Crown")
item.Visible = false

local sparkles = make("Frame", {
	Name = "Sparkles",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	ZIndex = LAYER.Sparkles,
}, reveal)
for index = 1, SPARKLE_POOL do
	image(sparkles, "Sparkle" .. index, {
		AnchorPoint = CENTER,
		Image = Theme.Art.Sparkle,
		Size = UDim2.fromOffset(40, 40),
		Visible = false,
	})
end

UIKit.ThickText(reveal, {
	Name = "ItemName",
	AnchorPoint = TOP_CENTER,
	FontKey = "Title",
	Position = UDim2.fromScale(0.5, 0),
	Size = UDim2.fromScale(0.7, 0.13),
	SizeTier = "Title",
	Text = "Crown",
	TextYAlignment = Enum.TextYAlignment.Bottom, -- stays beside Rarity when a tall screen makes the box tall
	ZIndex = LAYER.Text,
})
UIKit.ThickText(reveal, {
	Name = "Rarity",
	AnchorPoint = TOP_CENTER,
	GradientKey = "Mythic", -- hugs its text; every rarity keeps the hug, so the word stays centred
	Position = UDim2.fromScale(0.5, 0.145),
	Size = UDim2.fromScale(0.5, 0.075),
	SizeTier = "Body",
	Text = "LEGENDARY",
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = LAYER.Text,
})
UIKit.ThickText(reveal, {
	Name = "Refund",
	AnchorPoint = TOP_CENTER,
	Position = UDim2.fromScale(0.5, 0.225),
	Size = UDim2.fromScale(0.5, 0.07),
	SizeTier = "Small",
	Text = "Duplicate: +160g",
	Visible = false,
	ZIndex = LAYER.Text,
})

local function revealButton(name: string, value: string, x: number, state: string)
	local button = UIKit.PriceButton(reveal, {
		Name = name,
		Amount = value,
		AnchorPoint = BOTTOM_CENTER,
		IconKey = "",
		Position = UDim2.fromScale(x, 0.97),
		Size = UDim2.fromScale(0.15, 0.12),
		State = state,
		ZIndex = LAYER.Buttons,
	})
	button:FindFirstChildOfClass("UISizeConstraint").MaxSize = Vector2.new(200, 56)
	button.Label.UITextSizeConstraint.MaxTextSize = 22
	return button
end
revealButton("WearButton", "WEAR", 0.3, "Normal")
revealButton("NiceButton", "NICE", 0.7, "Owned")

make("Frame", {
	Name = "Flash",
	BackgroundColor3 = Theme.Colors.TextWhite,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = OVER_POSITION,
	Size = OVER_SIZE,
	Visible = false,
	ZIndex = LAYER.Flash,
}, reveal)

reveal.Parent = moments
return "CrateReveal rebuilt, " .. #reveal:GetDescendants() .. " descendants"
