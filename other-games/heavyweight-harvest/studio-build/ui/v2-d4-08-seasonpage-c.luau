assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 8: SeasonPage section 7, WeekRace (AR 1.34; run
-- after file 7; architecture-v2-drop4 A4, Game Master decision 2). Title (Text.WeekRaceTitle / WeekRaceAny), Row1..Row10 paper
-- strips (22 px at 844x390, 20.9 px at 667x375), each with PopScale (the A7 pop when the standing changes), RankLabel (Luckiest
-- Guy), NameLabel (Nunito Heavy, the server's DisplayName, ends in "..." when too long) and LbsLabel (right), all a fixed 15 px
-- like the mini podium's names (names never shrink); then YouLabel (fair red: Copy.RaceYou / RaceOut), EndsLabel
-- (Copy.RaceEnds) and NoteLabel (added: Copy.WeekRaceNote "Boosts and passes count in the weekly race"). Every text ships
-- empty. One execute_luau call, Edit. Refuses to run twice.
local page = game:GetService("StarterGui").SatchelGui.Satchel.Pages.SeasonPage
assert(page:FindFirstChild("WeekRace") == nil, "WeekRace already built")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local INK, MUTED, PAPER, RED = "#4a2e1a", "#6b5240", "#fbf3df", "#c8473a"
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

local race = make("Frame", { Name = "WeekRace", LayoutOrder = 7, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5 }, nil)
make("UIAspectRatioConstraint", { AspectRatio = 1.34, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Width }, race)
scaled(race, "Title", LG, INK, UDim2.new(0.01, 0, 0, 0), UDim2.new(0.98, 0, 0.075, 0), 14, 17)
rows(race, 0.085, 0.068, 0.064)
scaled(race, "YouLabel", NH, RED, UDim2.new(0.01, 0, 0.774, 0), UDim2.new(0.98, 0, 0.07, 0), 14, 16)
scaled(race, "EndsLabel", NH, MUTED, UDim2.new(0.01, 0, 0.848, 0), UDim2.new(0.98, 0, 0.065, 0), 14, 15)
scaled(race, "NoteLabel", NH, MUTED, UDim2.new(0.01, 0, 0.918, 0), UDim2.new(0.98, 0, 0.065, 0), 14, 15)
race.Parent = page
return string.format("built %s (%d descendants); SeasonPage now %d", race:GetFullName(), #race:GetDescendants(), #page:GetDescendants())
