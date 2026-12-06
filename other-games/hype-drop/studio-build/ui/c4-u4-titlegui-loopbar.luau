assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (story build), ui-designer N6, chunk u4: TitleGui and LoopBar polish (visual only; Position,
-- Size, UISizeConstraint and the LoopLabel outline; no name, class, Visible, Active, Text or attribute changes).
--  1. TourMenuButton out of the bottom-right 180x180 zone into the CrowdMeter/LoopBar slot (review 4b #6):
--     AnchorPoint (0.5, 0), Position (0.5, 0.251), Size (0.15, 0.1); its SizeLimit (96x44 .. 220x64) stays.
--  2. TourLog.Records clear of the BackButton (review 4b #7): Position (0.67, 0.22), Size (0.3, 0.75)
--     (the bottom edge stays at 0.97).
--  3. Desktop proportion: StoryMenu and TourLog get a UISizeConstraint (MaxSize 840 x 340, the phone panel's
--     590 x 241 scaled 1.4) so the cards, tabs and footer buttons stay phone-sized on a 1920x1080 screen;
--     Title.TourButton gets MaxSize 240 x 56 (it was 422 x 118 there). Nothing changes at 844x390.
--  4. DropGui.Hud.LoopBar.LoopLabel: a NightInk text outline. Hud.refreshLoop writes the label's TextColor3
--     (gold at LoopHold 0), and gold on the full gold Fill was unreadable; the outline is not a script-written
--     property. Idempotent: every modifier is found before it is made.
local StarterGui = game:GetService("StarterGui")

local NIGHT_INK = Color3.fromHex("0B0716")
local PANEL_MAX = Vector2.new(840, 340)
local TOUR_BUTTON_MAX = Vector2.new(240, 56)

local titleGui = StarterGui:FindFirstChild("TitleGui")
assert(titleGui, "TitleGui missing")
local out = {}

local function u(v: UDim2): string
	return string.format("(%.3f, %d | %.3f, %d)", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
end

-- 1. TourMenuButton
local tour = titleGui:FindFirstChild("TourMenuButton")
assert(tour and tour:IsA("TextButton"), "TourMenuButton missing")
table.insert(out, string.format("TourMenuButton before: anchor %s pos %s size %s", tostring(tour.AnchorPoint), u(tour.Position), u(tour.Size)))
tour.AnchorPoint = Vector2.new(0.5, 0)
tour.Position = UDim2.fromScale(0.5, 0.251)
tour.Size = UDim2.fromScale(0.15, 0.1)

-- 2. Records
local records = titleGui.TourLog:FindFirstChild("Records")
assert(records and records:IsA("GuiObject"), "TourLog.Records missing")
table.insert(out, string.format("Records before: pos %s size %s", u(records.Position), u(records.Size)))
records.Position = UDim2.fromScale(0.67, 0.22)
records.Size = UDim2.fromScale(0.3, 0.75)

-- 3. desktop caps
local function cap(target: GuiObject, maxSize: Vector2)
	local limit = target:FindFirstChildOfClass("UISizeConstraint")
	if limit == nil then
		limit = Instance.new("UISizeConstraint")
		limit.Name = "SizeLimit"
		limit.Parent = target
	end
	local minSize = limit.MinSize
	limit.MaxSize = maxSize
	table.insert(out, string.format("%s: UISizeConstraint %s (min %s, max %s)", target:GetFullName():gsub("^StarterGui%.", ""), limit.Name, tostring(minSize), tostring(limit.MaxSize)))
end
cap(titleGui.StoryMenu, PANEL_MAX)
cap(titleGui.TourLog, PANEL_MAX)
cap(titleGui.Title.TourButton, TOUR_BUTTON_MAX)

-- 4. LoopLabel outline
local loopLabel = StarterGui.DropGui.Hud.LoopBar:FindFirstChild("LoopLabel")
assert(loopLabel and loopLabel:IsA("TextLabel"), "LoopBar.LoopLabel missing")
loopLabel.TextStrokeColor3 = NIGHT_INK
loopLabel.TextStrokeTransparency = 0
table.insert(out, string.format("LoopLabel outline: %s at %.2f", loopLabel.TextStrokeColor3:ToHex(), loopLabel.TextStrokeTransparency))

-- read back
table.insert(out, string.format("TourMenuButton after: anchor %s pos %s size %s visible %s", tostring(tour.AnchorPoint), u(tour.Position), u(tour.Size), tostring(tour.Visible)))
table.insert(out, string.format("Records after: pos %s size %s", u(records.Position), u(records.Size)))
return table.concat(out, "\n")
