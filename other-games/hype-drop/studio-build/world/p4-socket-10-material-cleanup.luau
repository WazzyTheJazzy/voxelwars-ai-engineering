assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 10: ClubDanceTiles2 (an unused alternate made by this cycle's generate_material call) failed to load its NormalMap
-- (HttpError: NetFail) and logs "Unable to generate ... ClubDanceTiles2"; the club template uses ClubDanceTiles. Destroys only that broken alternate; ClubDanceTiles,
-- ClubDanceTiles1 and ClubDanceTiles3 stay in MaterialService.AssistantMaterials["Material: ClubDanceTiles"]. Run through execute_luau (Edit).
local MS = game:GetService("MaterialService")
local folder = MS:FindFirstChild("AssistantMaterials")
local gen = folder and folder:FindFirstChild("Material: ClubDanceTiles")
assert(gen, "generated material folder not found")
local bad = gen:FindFirstChild("ClubDanceTiles2")
local note = "ClubDanceTiles2 not found"
if bad then
	assert(bad:IsA("MaterialVariant"), "unexpected class")
	bad:Destroy()
	note = "destroyed the broken alternate ClubDanceTiles2"
end
local left = {}
for _, c in ipairs(gen:GetChildren()) do left[#left + 1] = c.Name end
table.sort(left)
return note .. "; remaining variants: " .. table.concat(left, ", ")
