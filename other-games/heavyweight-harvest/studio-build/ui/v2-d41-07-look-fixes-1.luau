assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 07: the first look
-- fixes, after the captures 01a-06a (reports/v2/142-design-captures).
-- 1. Bunting: the flags read as a checker strip. They become taller, narrower flags with more air between them, like the
--    world's bunting: cells 1.6% of the width (was 2%), aspect 0.62 (was 0.78), padding to spread 32 across the band.
-- 2. Programme on big screens: at 1x a desktop got a small 1300 x 460 card of 15-17 px text. Programme gains a UIScale
--    "Fit" (Scale 1 as authored) that LoadingScreen's layout step sets, so the whole programme (text, rows, icons) grows
--    with the screen, at most MaxScale 1.8, never below 1 (phones stay exactly as built). Its attributes: MaxScale 1.8,
--    WideReference (718, 299) and TallReference (358, 620) (the box the layout is drawn for), and the design-size caps
--    WideMaxSize (860, 360) and TallMaxSize (520, 900); Bounds.MaxSize is the Wide cap as authored.
-- 3. Plain gets the Splash's pumpkin above its words (a copy named Emblem), so an early Skip still looks like the fair.
-- Idempotent: each step checks before it writes.
local RF = game:GetService("ReplicatedFirst")
local backdrop = RF:FindFirstChild("LoadingBackdrop")
local gui = RF:FindFirstChild("LoadingGui")
if backdrop == nil or gui == nil then
	return "MISSING: ReplicatedFirst.LoadingBackdrop or LoadingGui"
end
local out = {}
-- 1
local flags = backdrop:FindFirstChild("Bunting") and backdrop.Bunting:FindFirstChild("Flags")
local grid = flags and flags:FindFirstChildOfClass("UIGridLayout")
local shape = grid and grid:FindFirstChildOfClass("UIAspectRatioConstraint")
if grid and shape then
	grid.CellSize = UDim2.new(0.016, 0, 1, 0)
	grid.CellPadding = UDim2.new(0.0157, 0, 0, 0)
	shape.AspectRatio = 0.62
	table.insert(out, string.format("flags: cell %s pad %s aspect %g", tostring(grid.CellSize), tostring(grid.CellPadding), shape.AspectRatio))
else
	table.insert(out, "MISSING: Bunting.Flags grid")
end
-- 2
local programme = gui:FindFirstChild("Programme")
if programme then
	if programme:FindFirstChild("Fit") == nil then
		local fit = Instance.new("UIScale")
		fit.Name = "Fit"
		fit.Scale = 1
		fit.Parent = programme
	end
	local bounds = programme:FindFirstChild("Bounds") :: UISizeConstraint
	bounds.MaxSize = Vector2.new(860, 360)
	programme:SetAttribute("MaxScale", 1.8)
	programme:SetAttribute("WideReference", Vector2.new(718, 299))
	programme:SetAttribute("TallReference", Vector2.new(358, 620))
	programme:SetAttribute("WideMaxSize", Vector2.new(860, 360))
	programme:SetAttribute("TallMaxSize", Vector2.new(520, 900))
	table.insert(out, string.format("programme: Fit %s, Bounds %s", tostring(programme:FindFirstChild("Fit") ~= nil), tostring(bounds.MaxSize)))
else
	table.insert(out, "MISSING: LoadingGui.Programme")
end
-- 3
local plain = gui:FindFirstChild("Plain")
local emblem = gui:FindFirstChild("Splash") and gui.Splash:FindFirstChild("Emblem")
if plain and emblem and plain:FindFirstChild("Emblem") == nil then
	local copy = emblem:Clone()
	copy.Position = UDim2.new(0.5, 0, 0.5, -24)
	copy.Parent = plain
	table.insert(out, "plain: Emblem added")
elseif plain and plain:FindFirstChild("Emblem") then
	table.insert(out, "plain: Emblem already there")
end
return table.concat(out, "\n")
