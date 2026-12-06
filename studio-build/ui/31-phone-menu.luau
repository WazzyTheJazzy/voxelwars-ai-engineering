-- 31-phone-menu.luau (VoxelWars phone layout, experience-designer build, 2026-11-10).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent. Instances only, no scripts.
-- Builds StarterGui.HubHud.MenuButton, saved hidden (reports/v1/experience-designer-phone-look.md, HUB HUD). On a phone
-- the hub folds the four station tiles and the Music/Sound toggles behind it; desktop never shows it. luau-scripter's
-- Theme.Phone rows set Visible on a phone, and MetaUI opens the tray and fills the Badge (Badge_Classes + Badge_Upgrades
-- + Badge_Index).
-- A copy of LeftGrid.ClassesButton (Border, UICorner, UIAspectRatioConstraint, Layers.StudOverlay, Badge, Label, KitPress)
-- on the GoalChip's dark surface with no gradient, so it reads as a container and not as Classes. Its Icon becomes
-- MiniIcons: the four station icons at 0.4 of the tile, keyed through UIKit.SetIcon as ui/20-restyle.luau keys icons.
-- Needs ui/20-restyle.luau first: the tile it copies carries the restyled look. Touches no other instance.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
UIKit.ReloadTheme()

local hud = game:GetService("StarterGui"):FindFirstChild("HubHud")
assert(hud, "missing HubHud")
local grid = hud:FindFirstChild("LeftGrid")
local source = grid and grid:FindFirstChild("ClassesButton")
assert(source and source:FindFirstChild("Layers") and source:FindFirstChild("Badge"), "run ui/20-restyle.luau first")
local chip = hud:FindFirstChild("GoalChip")
assert(chip and chip:IsA("Frame"), "missing HubHud.GoalChip")

local STATIONS = { "Classes", "Locker", "Upgrades", "Index" } -- the LeftGrid order: top row, then bottom row
local CELL = 0.4
local CELL_AT = { Vector2.new(0.08, 0.08), Vector2.new(0.52, 0.08), Vector2.new(0.08, 0.52), Vector2.new(0.52, 0.52) }
local STUD_TRANSPARENCY = 0.6 -- the station tiles use 0.25 on a bright face; light studs on the dark chip stay quiet

local old = hud:FindFirstChild("MenuButton")
if old then
	old:Destroy()
end

local menu = source:Clone() :: TextButton
menu.Name = "MenuButton"
menu.Visible = false -- the phone rows show it; desktop never does
menu.AnchorPoint = Vector2.zero
menu.SizeConstraint = Enum.SizeConstraint.RelativeXY
menu.Position = UDim2.fromOffset(14, 56)
menu.Size = UDim2.fromOffset(52, 52)

-- The GoalChip's surface: flat dark fill, the tile's own Border and corner.
local gradient = menu:FindFirstChildOfClass("UIGradient")
if gradient then
	gradient:Destroy()
end
menu.BackgroundColor3 = chip.BackgroundColor3
menu.BackgroundTransparency = 0
local studs = menu.Layers:FindFirstChild("StudOverlay")
if studs and studs:IsA("ImageLabel") then
	studs.ImageTransparency = STUD_TRANSPARENCY
end

-- The single station icon becomes the four, in the order the tray shows them.
local icon = menu:FindFirstChild("Icon")
if icon then
	icon:Destroy()
end
local mini = Instance.new("Frame")
mini.Name = "MiniIcons"
mini.BackgroundTransparency = 1
mini.BorderSizePixel = 0
mini.Position = UDim2.fromScale(0, 0)
mini.Size = UDim2.fromScale(1, 1)
mini.ZIndex = 1
for index, key in STATIONS do
	local cell = Instance.new("ImageLabel")
	cell.Name = "Icon_" .. key
	cell.BackgroundTransparency = 1
	cell.BorderSizePixel = 0
	cell.Position = UDim2.fromScale(CELL_AT[index].X, CELL_AT[index].Y)
	cell.Size = UDim2.fromScale(CELL, CELL)
	cell.ZIndex = 1
	cell.Parent = mini
	UIKit.SetIcon(cell, key) -- IconKey attribute, Image and ResampleMode from Theme's icon table
	cell.ScaleType = Enum.ScaleType.Fit
end
mini.Parent = menu

UIKit.SetText(menu.Label, "Menu")
menu.Badge.Visible = false -- MetaUI shows it from the badge sum
UIKit.SetText(menu.Badge.Count, "")

menu.Parent = hud

local keys = {}
for _, key in STATIONS do
	local cell = mini:FindFirstChild("Icon_" .. key) :: ImageLabel
	table.insert(keys, string.format("%s=%s", key, if cell.Image ~= "" then cell.Image else "NO IMAGE"))
end
return string.format(
	"MenuButton built: visible=%s pos=%s size=%s descendants=%d; %s",
	tostring(menu.Visible),
	tostring(menu.Position),
	tostring(menu.Size),
	#menu:GetDescendants(),
	table.concat(keys, " ")
)
