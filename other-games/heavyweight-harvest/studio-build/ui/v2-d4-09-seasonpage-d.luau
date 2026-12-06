assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 9: SeasonPage section 8, PrizeRace (AR 1.5; run
-- after file 8; architecture-v2-drop4 A4). Title (Text.PrizeRaceTitle "Top Prize Pumpkins"), Row1..Row10 like WeekRace's (fixed
-- 15 px RankLabel / NameLabel / LbsLabel, PopScale) and YouLabel (fair red: Copy.PrizeRaceYou / RaceOut). Every text ships empty.
-- One execute_luau call, Edit. Refuses to run twice.
local page = game:GetService("StarterGui").SatchelGui.Satchel.Pages.SeasonPage
assert(page:FindFirstChild("PrizeRace") == nil, "PrizeRace already built")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local INK, PAPER, RED = "#4a2e1a", "#fbf3df", "#c8473a"
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function scaled(parent: Instance, name: string, font: Font, color: string, position: UDim2, size: UDim2, minSize: number, maxSize: number): TextLabel
	local t = make("TextLabel", {
		Name = name, Text = "", FontFace = font, TextScaled = true, TextWrapped = true, TextColor3 = hex(color),
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, BorderSizePixel = 0, Position = position, Size = size, ZIndex = 6,
	}, parent)
	make("UITextSizeConstraint", { MinTextSize = minSize, MaxTextSize = maxSize }, t)
	return t
end
local function fixed(parent: Instance, name: string, font: Font, align: Enum.TextXAlignment, x: number, anchorX: number, width: number)
	make("TextLabel", {
		Name = name, Text = "", FontFace = font, TextScaled = false, TextSize = 15, TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = hex(INK), TextXAlignment = align, BackgroundTransparency = 1, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(anchorX, 0.5), Position = UDim2.new(x, 0, 0.5, 0), Size = UDim2.new(width, 0, 0.9, 0), ZIndex = 6,
	}, parent)
end
local function rows(section: Instance, top: number, step: number, height: number)
	for k = 1, 10 do
		local row = make("Frame", {
			Name = "Row" .. k, BackgroundColor3 = hex(PAPER), BorderSizePixel = 0, ZIndex = 5,
			Position = UDim2.new(0, 0, top + (k - 1) * step, 0), Size = UDim2.new(1, 0, height, 0),
		}, section)
		make("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
		make("UIStroke", { Name = "Stroke", Color = hex("#c9b08a"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, row)
		make("UIScale", { Name = "PopScale", Scale = 1 }, row)
		fixed(row, "RankLabel", LG, Enum.TextXAlignment.Center, 0.01, 0, 0.07)
		fixed(row, "NameLabel", NH, Enum.TextXAlignment.Left, 0.09, 0, 0.6)
		fixed(row, "LbsLabel", NH, Enum.TextXAlignment.Right, 0.985, 1, 0.3)
	end
end

local race = make("Frame", { Name = "PrizeRace", LayoutOrder = 8, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5 }, nil)
make("UIAspectRatioConstraint", { AspectRatio = 1.5, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Width }, race)
scaled(race, "Title", LG, INK, UDim2.new(0.01, 0, 0, 0), UDim2.new(0.98, 0, 0.084, 0), 14, 17)
rows(race, 0.095, 0.076, 0.0715)
scaled(race, "YouLabel", NH, RED, UDim2.new(0.01, 0, 0.875, 0), UDim2.new(0.98, 0, 0.08, 0), 14, 16)
race.Parent = page
return string.format("built %s (%d descendants); SeasonPage now %d", race:GetFullName(), #race:GetDescendants(), #page:GetDescendants())
