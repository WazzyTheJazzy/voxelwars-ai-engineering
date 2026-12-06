assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-92-capture-clear-2.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, item 4; Edit; changes nothing in the place)
-- Removes what d4-91-capture-sign-stakes.luau put in CoreGui for the capture of Bed1's sign: the ScreenGui ZZ_D4Capture113 with its one SurfaceGui clone. The Studio camera is left where the capture put it.
local CoreGui = game:GetService("CoreGui")
local gui = CoreGui:FindFirstChild("ZZ_D4Capture113")
local had = if gui then #gui:GetDescendants() else 0
local kids = if gui then #gui:GetChildren() else 0
if gui then
	gui:Destroy()
end
local left = {}
for _, c in CoreGui:GetChildren() do
	if string.find(c.Name, "^ZZ_D4") then
		table.insert(left, c.Name)
	end
end
return string.format("ZZ_D4Capture113 destroyed (%d SurfaceGui clone, %d descendants); ZZ_D4 objects left in CoreGui: %d", kids, had, #left)
