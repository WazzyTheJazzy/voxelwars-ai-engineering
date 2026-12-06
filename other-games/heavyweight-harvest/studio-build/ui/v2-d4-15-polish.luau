assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 15: two look fixes after the first captures.
--   (a) ActionGui.Bubble.Buttons.TendButton.Label: MaxTextSize 20 -> 24, so the short words ("Tend", "Plant") stand up beside the
--       60 px disc; "Tended today" still fits its 126-133 px box at about 18 px (TextScaled picks the size).
--   (b) SatchelGui.Satchel.Pages.SeasonPage.Header.DaysLeftLabel: the pill turns dark wood (#6e4527, the unselected tabs' colour)
--       and narrower (Size X 0.33 -> 0.28, Y 0.62 -> 0.56): "44 days to go" is calm information, and a fair-red pill competed with
--       the red TitleLabel beside it. Still 14-18 px Luckiest Guy cream ("44 days to go" is 95 px at 14 px; the pill is 129 px
--       at 844x390, minus 16 px of padding).
-- One execute_luau call, Edit. Refuses to run twice.
local SG = game:GetService("StarterGui")
local tendLimit = SG.ActionGui.Bubble.Buttons.TendButton.Label:FindFirstChildOfClass("UITextSizeConstraint")
local days = SG.SatchelGui.Satchel.Pages.SeasonPage.Header.DaysLeftLabel
assert(tendLimit and tendLimit.MaxTextSize == 20, "TendButton.Label limit already changed")
assert(days.Size == UDim2.new(0.33, 0, 0.62, 0), "DaysLeftLabel already changed")
tendLimit.MaxTextSize = 24
days.BackgroundColor3 = Color3.fromHex("#6e4527")
days.Size = UDim2.new(0.28, 0, 0.56, 0)
return string.format("TendButton.Label %d-%d; DaysLeftLabel %s %s", tendLimit.MinTextSize, tendLimit.MaxTextSize, days.BackgroundColor3:ToHex(), tostring(days.Size))
