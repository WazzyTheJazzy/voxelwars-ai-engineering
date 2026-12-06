assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 13: FolkSay's card
-- wrapped at 98 px (capture 09a, read by v2-d41-00i): a wrapped TextLabel with AutomaticSize XY inside an AutomaticSize
-- parent picks its own narrow width, so "Did you see the scale? I measure everything!" lost its last word. The Label
-- now has a fixed width, 260 px (a 236 px text column after its 12 px side padding, where every measured 50-character
-- line takes at most two lines) and AutomaticSize Y only; the Card still hugs it (AutomaticSize XY), and the billboard
-- widens from 260 to 290 px to hold it. MaxSize (260, 60) keeps it to two lines. Idempotent.
local RS = game:GetService("ReplicatedStorage")
local say = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui") and RS.Assets.Ui:FindFirstChild("FolkSay")
if say == nil then
	return "MISSING: ReplicatedStorage.Assets.Ui.FolkSay"
end
local label = say:FindFirstChild("Card") and say.Card:FindFirstChild("Label")
if label == nil or not label:IsA("TextLabel") then
	return "MISSING: FolkSay.Card.Label"
end
say.Size = UDim2.fromOffset(290, 170)
label.AutomaticSize = Enum.AutomaticSize.Y
label.Size = UDim2.fromOffset(260, 0)
local limit = label:FindFirstChildOfClass("UISizeConstraint")
if limit then
	limit.MaxSize = Vector2.new(260, 60)
end
return string.format("FolkSay %s; Label size %s auto %s; max %s", tostring(say.Size), tostring(label.Size), label.AutomaticSize.Name,
	if limit then tostring(limit.MaxSize) else "none")
