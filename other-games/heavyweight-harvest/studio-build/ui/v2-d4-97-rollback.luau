assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): ROLLBACK of replay files 1-20. NOT RUN in this build; the Game
-- Master runs it (execute_luau, Edit) only to undo this run. It destroys everything the run added and puts back the only two
-- shipped properties it changed (RoundMarker.Caption's size and the Drop 2 tab layout). Undoing the UI also breaks any step 5
-- script that finds these Names, so roll those scripts back with it. Never saves or publishes.
--   added and destroyed here: HudGui.EventChip; ActionGui.Bubble.Buttons.TendButton and FaceButton; MomentGui.PrizeBanner;
--     StarterGui.SeasonGui (FacePicker); SatchelGui.Satchel.Tabs.SeasonTab and Pages.SeasonPage; StallGui.Stall.Cards.RowTemplate
--     NewBadge and UntilLabel; the 9 world GUIs (ArchSign.SignGui, Bed1..6.BedSign.SignGui, both RaceFace.RaceGui), wherever
--     world/d4-90-install.luau has put their units (Workspace.Map or ServerStorage.Drop4Stage); ReplicatedStorage.Assets.Ui.RipeBeacon
--     and MoonBillboard; ReplicatedStorage.Assets.Fx.TendBurst.
--   restored: HudGui.RoundMarker.Caption.Size {1.4, 0, 0.66, 0} (file 1 made it {1.4, 16, 0.66, 0}); the five Drop 2 tabs
--     (v2-d2-04 chunk 8: LayoutOrder Seeds 1, Index 2, Treats 3, Gift 4, Ribbons 5; widths 84, 81, 90, 70, 100 of a 441 px row;
--     icon 0.545 high at 3 / w; label shown at 30 / w, (w - 34) / w wide).
--   restored only when UNDO_SCROLLBAR_FIX is true (file 19, the Game Master's request; undoing it brings the Seeds flicker back):
--     StallGui.Stall.Cards, SatchelGui.Satchel.Pages.SeedsPage.List and .TreatsPage.List HorizontalScrollBarInset ScrollBar and
--     UIPadding.PaddingBottom 5; IndexPage.Rows VerticalScrollBarInset ScrollBar and UIPadding.PaddingRight 2 (SeasonPage goes
--     with its tree). File 20 changed only UntilLabel, which is destroyed here.
-- Files 14-18 and 20 changed only things inside these trees; JackGlow and every other shipped template are untouched.
local UNDO_SCROLLBAR_FIX = false
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local destroyed = {}
local function drop(inst: Instance?)
	if inst then
		table.insert(destroyed, inst:GetFullName())
		inst:Destroy()
	end
end

-- screen UI
drop(SG.HudGui:FindFirstChild("EventChip"))
SG.HudGui.RoundMarker.Caption.Size = UDim2.new(1.4, 0, 0.66, 0)
drop(SG.ActionGui.Bubble.Buttons:FindFirstChild("TendButton"))
drop(SG.ActionGui.Bubble.Buttons:FindFirstChild("FaceButton"))
drop(SG.MomentGui:FindFirstChild("PrizeBanner"))
drop(SG:FindFirstChild("SeasonGui"))
local satchel = SG.SatchelGui.Satchel
drop(satchel.Tabs:FindFirstChild("SeasonTab"))
drop(satchel.Pages:FindFirstChild("SeasonPage"))
local ROW = 441
for name, row in { SeedsTab = { 1, 84 }, IndexTab = { 2, 81 }, TreatsTab = { 3, 90 }, GiftTab = { 4, 70 }, RibbonsTab = { 5, 100 } } do
	local tab = satchel.Tabs[name]
	local order, w = row[1], row[2]
	tab.LayoutOrder = order
	tab.Size = UDim2.new(w / ROW, 0, 1, 0)
	tab.Icon.AnchorPoint = Vector2.new(0, 0.5)
	tab.Icon.Position = UDim2.new(3 / w, 0, 0.52, 0)
	tab.Icon.Size = UDim2.new(0, 0, 0.545, 0)
	tab.Label.Visible = true
	tab.Label.AnchorPoint = Vector2.new(0, 0.5)
	tab.Label.Position = UDim2.new(30 / w, 0, 0.55, 0)
	tab.Label.Size = UDim2.new((w - 34) / w, 0, 0.4, 0)
end
local template = SG.StallGui.Stall.Cards.RowTemplate
drop(template:FindFirstChild("NewBadge"))
drop(template:FindFirstChild("UntilLabel"))
if UNDO_SCROLLBAR_FIX then
	for _, list in { SG.StallGui.Stall.Cards, satchel.Pages.SeedsPage.List, satchel.Pages.TreatsPage.List } do
		local frame = list :: ScrollingFrame
		local pad = frame:FindFirstChildOfClass("UIPadding") :: UIPadding
		frame.HorizontalScrollBarInset = Enum.ScrollBarInset.ScrollBar
		pad.PaddingBottom = UDim.new(0, 5)
	end
	local rows = satchel.Pages.IndexPage.Rows :: ScrollingFrame
	local rowPad = rows:FindFirstChildOfClass("UIPadding") :: UIPadding
	rows.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	rowPad.PaddingRight = UDim.new(0, 2)
end

-- world GUIs: only a SignGui on a part named ArchSign or BedSign, or a RaceGui on a part named RaceFace (the patches' OwnerSign
-- SignGuis are not touched)
local worldFound = 0
local roots: { Instance } = { workspace:FindFirstChild("Map") :: Instance }
local stage = SS:FindFirstChild("Drop4Stage")
if stage then table.insert(roots, stage) end
for _, root in roots do
	for _, d in root:GetDescendants() do
		if d:IsA("SurfaceGui") and d.Parent then
			local p = d.Parent.Name
			if (d.Name == "SignGui" and (p == "ArchSign" or p == "BedSign")) or (d.Name == "RaceGui" and p == "RaceFace") then
				worldFound += 1
				drop(d)
			end
		end
	end
end
assert(worldFound == 9 or worldFound == 0, "expected the 9 world GUIs of this run, found " .. worldFound)

-- templates
drop(RS.Assets.Ui:FindFirstChild("RipeBeacon"))
drop(RS.Assets.Ui:FindFirstChild("MoonBillboard"))
drop(RS.Assets.Fx:FindFirstChild("TendBurst"))

return string.format("rollback: destroyed %d (%d world GUIs); Caption %s; tabs %s", #destroyed, worldFound,
	tostring(SG.HudGui.RoundMarker.Caption.Size), table.concat((function()
		local t = {}
		for _, tab in satchel.Tabs:GetChildren() do
			if tab:IsA("GuiButton") then table.insert(t, tab.Name .. "=" .. tab.LayoutOrder) end
		end
		return t
	end)(), ", "))
