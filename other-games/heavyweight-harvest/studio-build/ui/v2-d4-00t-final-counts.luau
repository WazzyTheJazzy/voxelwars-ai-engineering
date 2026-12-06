-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), read-only chunk 00t (Edit): the instance count of every tree this
-- run added (the root plus its descendants), for the report's BUILT block, and the two shipped values it changed. Writes nothing.
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local ff = workspace.Map.FestivalField
local rows, total = {}, 0
local function count(label: string, roots: { Instance })
	local n = 0
	for _, r in roots do n += 1 + #r:GetDescendants() end
	total += n
	table.insert(rows, string.format("%-44s %4d", label, n))
end
count("HudGui.EventChip", { SG.HudGui.EventChip })
count("ActionGui.Bubble.Buttons.TendButton", { SG.ActionGui.Bubble.Buttons.TendButton })
count("ActionGui.Bubble.Buttons.FaceButton", { SG.ActionGui.Bubble.Buttons.FaceButton })
count("MomentGui.PrizeBanner", { SG.MomentGui.PrizeBanner })
count("StarterGui.SeasonGui", { SG.SeasonGui })
count("SatchelGui.Satchel.Tabs.SeasonTab", { SG.SatchelGui.Satchel.Tabs.SeasonTab })
count("SatchelGui.Satchel.Pages.SeasonPage", { SG.SatchelGui.Satchel.Pages.SeasonPage })
local card = SG.StallGui.Stall.Cards.RowTemplate
count("StallGui...RowTemplate.NewBadge + UntilLabel", { card.NewBadge, card.UntilLabel })
local beds = {}
for k = 1, 6 do table.insert(beds, ff.PrizeBeds["Bed" .. k].BedSign.SignGui) end
count("Entrance.ArchSign.SignGui", { ff.Entrance.ArchSign.SignGui })
count("Bed1..6.BedSign.SignGui", beds)
count("Week/PrizeRaceBoard.RaceFace.RaceGui", { ff.WeekRaceBoard.RaceFace.RaceGui, ff.PrizeRaceBoard.RaceFace.RaceGui })
count("Assets.Ui.RipeBeacon", { RS.Assets.Ui.RipeBeacon })
count("Assets.Ui.MoonBillboard", { RS.Assets.Ui.MoonBillboard })
count("Assets.Fx.TendBurst", { RS.Assets.Fx.TendBurst })
table.insert(rows, string.format("%-44s %4d", "TOTAL added", total))
table.insert(rows, "changed: RoundMarker.Caption.Size " .. tostring(SG.HudGui.RoundMarker.Caption.Size))
local order = {}
for _, tab in SG.SatchelGui.Satchel.Tabs:GetChildren() do
	if tab:IsA("GuiButton") then table.insert(order, string.format("%s=%d (%.4f)", tab.Name, tab.LayoutOrder, tab.Size.X.Scale)) end
end
table.sort(order)
table.insert(rows, "changed: tabs " .. table.concat(order, ", "))
return table.concat(rows, "\n")
