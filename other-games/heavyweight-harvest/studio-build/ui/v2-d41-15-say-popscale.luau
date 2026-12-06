assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 15: FolkSay gets a
-- UIScale "PopScale" directly under the BillboardGui (as Drop 2's PlaceTag has one), so FolkTalk can pop the whole card,
-- tail and all, in (pop: 0.7 -> 1 over 0.18 s) and out (leave: -> 0.85 over 0.2 s) as one piece. Scale 1 as shipped.
-- Idempotent.
local RS = game:GetService("ReplicatedStorage")
local say = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui") and RS.Assets.Ui:FindFirstChild("FolkSay")
if say == nil then
	return "MISSING: ReplicatedStorage.Assets.Ui.FolkSay"
end
if say:FindFirstChild("PopScale") == nil then
	local pop = Instance.new("UIScale")
	pop.Name = "PopScale"
	pop.Scale = 1
	pop.Parent = say
end
local count = 0
for _, c in say:GetChildren() do
	if c:IsA("UIScale") then
		count += 1
	end
end
return string.format("FolkSay.PopScale %s (UIScales directly under FolkSay: %d)", tostring(say:FindFirstChild("PopScale") ~= nil), count)
