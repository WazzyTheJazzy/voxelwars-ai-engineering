assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (the story), luau-scripter run S6, UI chunk 4: StarterGui.TitleGui.TourMenuButton,
-- the menu over free play (the Game Master's decision after server review 4a #6: "the menu
-- interrupts free play"). StoryClient shows it alone (no Backdrop, DropGui stays on) while you play
-- free play on your story server; it opens THE TOUR menu over the track. Look: DropGui.Hud.GearButton's
-- (cloned: glass fill, stroke, corner, Sarpanch), without its Dot, wider for its label; right column
-- below the gear button (x 0.831..0.981, y 0.48..0.58: clear of the PayoutCard, the beat ring and the
-- top band), at least 96 x 44 px. Its text is Copy.MenuTitle (StoryClient sets it). Idempotent.
local StarterGui = game:GetService("StarterGui")

local MIN_SIZE = Vector2.new(96, 44) -- a 44 px tap target, wide enough for its label
local MAX_SIZE = Vector2.new(220, 64)

local titleGui = StarterGui:FindFirstChild("TitleGui")
assert(titleGui and titleGui:IsA("ScreenGui"), "StarterGui.TitleGui is missing (run c4-1 first)")
local gear = StarterGui.DropGui.Hud:FindFirstChild("GearButton")
assert(gear and gear:IsA("TextButton"), "StarterGui.DropGui.Hud.GearButton is missing")

local old = titleGui:FindFirstChild("TourMenuButton")
if old then
	old:Destroy()
end
local button = gear:Clone()
for _, child in button:GetChildren() do
	if not (child:IsA("UICorner") or child:IsA("UIStroke") or child:IsA("UITextSizeConstraint")) then
		child:Destroy()
	end
end
button.Name = "TourMenuButton"
button.AnchorPoint = Vector2.new(1, 0)
button.Position = UDim2.fromScale(0.981, 0.48)
button.Size = UDim2.fromScale(0.15, 0.1)
button.Text = ""
button.Visible = false
button.Active = true
button.ZIndex = 2
local limit = Instance.new("UISizeConstraint")
limit.Name = "SizeLimit"
limit.MinSize = MIN_SIZE
limit.MaxSize = MAX_SIZE
limit.Parent = button
button.Parent = titleGui

local textBoxes = 0
for _, d in titleGui:GetDescendants() do
	if d:IsA("TextBox") then
		textBoxes += 1
	end
end
return string.format(
	"TitleGui.TourMenuButton built: %s, pos %s, size %s, min %s, children %d, Visible=%s; TextBox in TitleGui: %d",
	button.ClassName,
	tostring(button.Position),
	tostring(button.Size),
	tostring(limit.MinSize),
	#button:GetChildren(),
	tostring(button.Visible),
	textBoxes
)
