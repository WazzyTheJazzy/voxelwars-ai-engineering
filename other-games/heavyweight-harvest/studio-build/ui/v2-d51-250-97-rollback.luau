assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250): the undo of chunks 01-07, one Edit chunk. It puts back every value the
-- finisher changed (the "before" values are the ones a full snapshot of StarterGui, ReplicatedStorage.Assets.Ui and the 83 world GUIs
-- read before the first write) and rebuilds the Cheer glyph as 243 built it. It creates and deletes nothing else. Run it only if the
-- finisher's changes must come out; the build's own undo is ui/v2-d51-97-rollback.luau (this file does not touch the build).
-- _G.UI250DryRoot / _G.UI250DryField are for the dry run on a clone (a Folder of ScreenGui clones and a clone of the race boards' parent);
-- unset, as they are in the place, it works on the real StarterGui and Workspace.Map.FestivalField.
local SG = (_G.UI250DryRoot :: any) or game:GetService("StarterGui")
local FIELD = (_G.UI250DryField :: any) or workspace.Map.FestivalField
local done = {}
-- 01 the Fair Card tiles (243 #4)
local games = SG.CardGui.Panel.Games
for _, id in { "guess", "ducks", "regatta", "pull", "kite" } do
	local name = games["Tile_" .. id].NameLabel :: TextLabel
	name.Position = UDim2.new(0.5, 0, 0.285, 0)
	name.Size = UDim2.new(0.92, 0, 0.145, 0)
end
games.Tile_ducks.StatusLabel.Size = UDim2.new(0.92, 0, 0.075, 0)
table.insert(done, "01 tiles")
-- 02 SkipHint, Gift DayLabel, race boards' Sub (the Gift AmountLabel goes back with 05)
local pad = SG.MomentGui.WeighIn.SkipHint:FindFirstChildOfClass("UIPadding") :: UIPadding
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingBottom = UDim.new(0, 6)
local sat = SG.SatchelGui.Satchel
local giftTiles = sat.Pages.GiftPage.Tiles
for n = 1, 7 do
	local tile = giftTiles["Tile" .. n]
	tile.DayLabel.Size = UDim2.new(0.94, 0, 8 / 57, 0)
	tile.AmountLabel.Size = UDim2.new(0.94, 0, 17 / 114, 0)
end
for _, boardName in { "WeekRaceBoard", "PrizeRaceBoard" } do
	local sub = FIELD[boardName].RaceFace.RaceGui.Sub :: TextLabel
	sub.Position = UDim2.new(sub.Position.X.Scale, sub.Position.X.Offset, 76 / 420, 0)
	sub.Size = UDim2.new(sub.Size.X.Scale, sub.Size.X.Offset, 30 / 420, 0)
end
table.insert(done, "02 skip hint, gift day labels and amounts, race boards")
-- 03 the Index's name column
local page = sat.Pages.IndexPage
local tpl = page.Rows.RowTemplate
tpl.NameLabel.Size = UDim2.new(0.1972, 0, tpl.NameLabel.Size.Y.Scale, 0)
tpl.BonusLabel.Size = UDim2.new(0.1972, 0, tpl.BonusLabel.Size.Y.Scale, 0)
local OLD_X = { plain = 0.22124, frosted = 0.37611, golden = 0.53097, moonlit = 0.68584, jack = 0.84071 }
for col, x in OLD_X do
	local card = tpl["Card_" .. col]
	card.Position = UDim2.new(x, 0, card.Position.Y.Scale, 0)
	card.Size = UDim2.new(0.14602, 0, card.Size.Y.Scale, 0)
	card.LbsLabel.Size = UDim2.new(0.96, 0, card.LbsLabel.Size.Y.Scale, 0)
	card.NotYet.Size = UDim2.new(0.96, 0, card.NotYet.Size.Y.Scale, 0)
end
page.Header.Position = UDim2.new(0.22785, 0, page.Header.Position.Y.Scale, 0)
table.insert(done, "03 index name column")
-- 04 the punch card's four-hole attributes
SG.CardGui.Punch:SetAttribute("Size3", nil)
SG.CardGui.Punch:SetAttribute("Size4", nil)
table.insert(done, "04 punch attributes")
-- 05 the Satchel's tab labels
for name, w in { SeedsTab = 0.6, IndexTab = 0.58333, TreatsTab = 0.62963, SeasonTab = 0.64286 } do
	local label = sat.Tabs[name].Label :: TextLabel
	label.Size = UDim2.new(w, 0, label.Size.Y.Scale, label.Size.Y.Offset)
end
table.insert(done, "05 tab labels")
-- 07 the bubble buttons' word boxes
local buttons = SG.ActionGui.Bubble.Buttons
for name, h in { PlantButton = 0.18293, WaterButton = 0.18293, BoostButton = 0.18293, WeighButton = 0.18293, NewPlotButton = 0.18293, TreatButton = 0.18293,
	StallButton = 0.18293, FindSeedsButton = 0.18293, FaceButton = 0.1829, PropButton = 0.19, LookButton = 0.19, CheerButton = 0.19 } do
	local label = buttons[name].Label :: TextLabel
	label.Size = UDim2.new(label.Size.X.Scale, label.Size.X.Offset, h, 0)
end
table.insert(done, "07 bubble labels")
-- 06 the Cheer glyph as 243 built it: two cream mittens with red cuffs (thumb bump, cuff) clapping under three gold sparks
local INK, CREAM, RED, GOLD = Color3.fromHex("#4a2e1a"), Color3.fromHex("#fff3dc"), Color3.fromHex("#c8473a"), Color3.fromHex("#f2c230")
local glyph = buttons.CheerButton.Glyph :: Frame
for _, child in glyph:GetChildren() do
	if child:IsA("GuiObject") then
		child:Destroy()
	end
end
local function box(name: string, parent: Instance, size: UDim2, pos: UDim2, z: number, rot: number, color: Color3, round: number, strokeTh: number?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.BackgroundTransparency = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = size
	f.Position = pos
	f.ZIndex = z
	f.Rotation = rot
	local corner = Instance.new("UICorner")
	corner.Name = "UICorner"
	corner.CornerRadius = UDim.new(round, 0)
	corner.Parent = f
	if strokeTh then
		local stroke = Instance.new("UIStroke")
		stroke.Name = "Stroke"
		stroke.Thickness = strokeTh
		stroke.Color = INK
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.LineJoinMode = Enum.LineJoinMode.Round
		stroke.Parent = f
	end
	f.Parent = parent
	return f
end
local function mitten(name: string, x: number, rot: number, thumbX: number, thumbRot: number)
	local hand = box(name, glyph, UDim2.fromScale(0.27, 0.52), UDim2.fromScale(x, 0.6), 4, rot, CREAM, 0.45, 2)
	box("Thumb", hand, UDim2.fromScale(0.42, 0.22), UDim2.fromScale(thumbX, 0.62), 4, thumbRot, CREAM, 0.5, 2)
	box("Cuff", hand, UDim2.fromScale(1.06, 0.18), UDim2.fromScale(0.5, 0.93), 5, 0, RED, 0.3, nil)
end
mitten("HandLeft", 0.37, 22, -0.12, 40)
mitten("HandRight", 0.63, -22, 1.12, -40)
box("Spark1", glyph, UDim2.fromScale(0.07, 0.17), UDim2.fromScale(0.5, 0.09), 6, 0, GOLD, 0.5, 1.5)
box("Spark2", glyph, UDim2.fromScale(0.07, 0.17), UDim2.fromScale(0.24, 0.17), 6, -38, GOLD, 0.5, 1.5)
box("Spark3", glyph, UDim2.fromScale(0.07, 0.17), UDim2.fromScale(0.76, 0.17), 6, 38, GOLD, 0.5, 1.5)
table.insert(done, "06 cheer glyph")
return table.concat(done, "\n")
