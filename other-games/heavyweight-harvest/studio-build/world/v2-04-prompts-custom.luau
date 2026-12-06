-- v2-04-prompts-custom.luau  (world-builder, giant-pumpkin v2 drop 1, part A)  -- idempotent
-- ProximityPrompt.Style = Custom on the 90 slot prompts (ActionPrompt E, WaterPrompt R, BoostPrompt F on every slot's PromptAnchor, 6 patches x 5 slots x 3)
-- and on Hub.SeedStall.Counter.ShopPrompt (E). The default prompt UI is hidden; the client bubble and stall UI replace it. Keys, texts, distances and Enabled are unchanged.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local expectedKey = { ActionPrompt = Enum.KeyCode.E, WaterPrompt = Enum.KeyCode.R, BoostPrompt = Enum.KeyCode.F }
local slotPrompts, wrongKeys = 0, 0
for _, d in ipairs(workspace.Map.Patches:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		d.Style = Enum.ProximityPromptStyle.Custom
		slotPrompts += 1
		if expectedKey[d.Name] ~= d.KeyboardKeyCode then
			wrongKeys += 1
		end
	end
end
local shop = workspace.Map.Hub.SeedStall.Counter:FindFirstChild("ShopPrompt")
assert(shop and shop:IsA("ProximityPrompt"), "ShopPrompt missing")
shop.Style = Enum.ProximityPromptStyle.Custom
out[#out + 1] = "slot prompts set Custom: " .. slotPrompts .. " (expected 90), keys off-spec: " .. wrongKeys
out[#out + 1] = "ShopPrompt: style=" .. shop.Style.Name .. " key=" .. shop.KeyboardKeyCode.Name .. " enabled=" .. tostring(shop.Enabled)
local notCustom = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") and d.Style ~= Enum.ProximityPromptStyle.Custom then
		notCustom += 1
	end
end
out[#out + 1] = "ProximityPrompts in Workspace not Custom: " .. notCustom
return table.concat(out, "\n")
