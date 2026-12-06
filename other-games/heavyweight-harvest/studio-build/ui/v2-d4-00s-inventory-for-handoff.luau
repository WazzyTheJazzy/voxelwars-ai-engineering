-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), read-only chunk 00s (Edit): the final tree of every element this
-- run built, for the handoff (reports/v2/108): each node's Name, class, ship visibility and hook attributes, compact, two levels
-- deep (SeasonPage: its sections, one race row). Writes nothing.
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local ff = workspace.Map.FestivalField
local out = {}
local function attrs(i: Instance): string
	local t = {}
	for k, v in i:GetAttributes() do table.insert(t, k .. "=" .. tostring(v)) end
	table.sort(t)
	return if #t > 0 then " [" .. table.concat(t, ",") .. "]" else ""
end
local function line(i: Instance, depth: number)
	local vis = if i:IsA("GuiObject") then (if i.Visible then "" else " HIDDEN") else ""
	local extra = ""
	if i:IsA("TextLabel") then
		extra = if i.TextScaled then " scaled" else " ts" .. i.TextSize
		if i.Text ~= "" then extra ..= " '" .. i.Text .. "'" end
	elseif i:IsA("ImageLabel") or i:IsA("ImageButton") then
		if (i :: ImageLabel).Image ~= "" then extra = " img" end
	end
	table.insert(out, string.rep("  ", depth) .. i.Name .. " (" .. i.ClassName .. ")" .. vis .. extra .. attrs(i))
end
local function tree(i: Instance, depth: number, maxDepth: number)
	line(i, depth)
	if depth >= maxDepth then return end
	for _, c in i:GetChildren() do
		if not c:IsA("UIBase") or c:IsA("UIScale") then tree(c, depth + 1, maxDepth) end
	end
end
tree(SG.HudGui.EventChip, 0, 1)
tree(SG.ActionGui.Bubble.Buttons.TendButton, 0, 1)
tree(SG.ActionGui.Bubble.Buttons.FaceButton, 0, 1)
tree(SG.MomentGui.PrizeBanner, 0, 1)
tree(SG.SeasonGui, 0, 2)
tree(SG.SeasonGui.FacePicker.Faces.Face1, 1, 2)
tree(SG.SatchelGui.Satchel.Tabs.SeasonTab, 0, 1)
local page = SG.SatchelGui.Satchel.Pages.SeasonPage
line(page, 0)
for _, section in page:GetChildren() do
	if section:IsA("GuiObject") then
		local order = (section :: GuiObject).LayoutOrder
		table.insert(out, "  #" .. order)
		tree(section, 1, if section.Name == "WeekRace" or section.Name == "PrizeRace" or section.Name == "Evenings" or section.Name == "Medals" then 2 else 2)
	end
end
tree(page.WeekRace.Row1, 2, 3)
tree(page.Evenings.Evening1, 2, 3)
tree(page.Medals.Bronze, 2, 3)
tree(SG.StallGui.Stall.Cards.RowTemplate.NewBadge, 0, 1)
tree(SG.StallGui.Stall.Cards.RowTemplate.UntilLabel, 0, 0)
tree(ff.Entrance.ArchSign.SignGui, 0, 1)
tree(ff.PrizeBeds.Bed1.BedSign.SignGui, 0, 1)
tree(ff.WeekRaceBoard.RaceFace.RaceGui, 0, 1)
tree(RS.Assets.Ui.RipeBeacon, 0, 2)
tree(RS.Assets.Ui.MoonBillboard, 0, 1)
tree(RS.Assets.Fx.TendBurst, 0, 1)
return table.concat(out, "\n")
