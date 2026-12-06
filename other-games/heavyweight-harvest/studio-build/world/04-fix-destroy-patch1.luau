-- 04-fix-destroy-patch1.luau  (world-builder, cycle 1)
-- Patch1 from the first 04-patches run had PromptAnchor / PriceSign / Slot pivots at +x (the mirror helper was applied to west-frame coordinates).
-- 04-patches.luau is corrected (WX helper); this destroys my own faulty Patch1 so the corrected file rebuilds it.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local patches = workspace.Map.Patches
local p = patches:FindFirstChild("Patch1")
if p then
	p:Destroy()
end
local scratch = workspace:FindFirstChild("UnionScratch_Temp")
if scratch then
	scratch:Destroy()
end
return "Patch1 destroyed: " .. tostring(p ~= nil) .. "; Patches children left: " .. #patches:GetChildren()
