assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 02: three phone-sweep fixes from the buglist, each a few property values.
--   #9  MomentGui.WeighIn.SkipHint: UIPadding top and bottom 6 -> 3 px. The text area was 11.7 px at 667x375 (14 px text), now 17.7 px
--       (14.2 at 568x320); at 844x390 the area is 24 px and the text stays at its 18 px maximum, so nothing moves on larger phones.
--   #10 SatchelGui.Satchel.Pages.GiftPage.Tiles.Tile1..7.DayLabel: Size Y 0.14035 -> 0.16 (it was 14.0 px at 844x390 and 13.5 px at 640x360;
--       now 16.0, 16.2 at 667x375 and 15.4). The label ends at 0.21, the portrait starts at 0.29.
--   #62 Workspace.Map.FestivalField.WeekRaceBoard and PrizeRaceBoard, RaceFace.RaceGui.Sub: the note is already 32 px text; its box was 30 px
--       (rows 76-106 of the 420 px canvas), now 32 px (rows 75-107): Position Y 0.181 -> 0.17857, Size Y 0.0714 -> 0.07619.
-- Visual properties only; idempotent.
local done = {}
local SG = game:GetService("StarterGui")
local skip = SG.MomentGui.WeighIn.SkipHint
local pad = skip:FindFirstChildOfClass("UIPadding") :: UIPadding
assert(pad, "SkipHint has no UIPadding")
pad.PaddingTop = UDim.new(0, 3)
pad.PaddingBottom = UDim.new(0, 3)
table.insert(done, string.format("SkipHint UIPadding T=%s B=%s L=%s R=%s", tostring(pad.PaddingTop), tostring(pad.PaddingBottom), tostring(pad.PaddingLeft), tostring(pad.PaddingRight)))
local tiles = SG.SatchelGui.Satchel.Pages.GiftPage.Tiles
for n = 1, 7 do
	local day = tiles["Tile" .. n].DayLabel :: TextLabel
	day.Size = UDim2.new(day.Size.X.Scale, day.Size.X.Offset, 0.16, 0)
end
table.insert(done, "GiftPage Tile1..7 DayLabel size " .. tostring(tiles.Tile1.DayLabel.Size))
local field = workspace.Map.FestivalField
for _, boardName in { "WeekRaceBoard", "PrizeRaceBoard" } do
	local sub = field[boardName].RaceFace.RaceGui.Sub :: TextLabel
	sub.Position = UDim2.new(sub.Position.X.Scale, sub.Position.X.Offset, 75 / 420, 0)
	sub.Size = UDim2.new(sub.Size.X.Scale, sub.Size.X.Offset, 32 / 420, 0)
	table.insert(done, string.format("%s Sub pos %s size %s", boardName, tostring(sub.Position), tostring(sub.Size)))
end
return table.concat(done, "\n")
