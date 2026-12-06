assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-74-capture-clear.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112, item 4; Edit; changes nothing in the place)
-- Removes what d4-73-capture-boards.luau (MODE "boards") put in CoreGui for the capture of the race boards: the ScreenGui ZZ_D4Capture112 with its two SurfaceGui clones (the same effect as that file's
-- MODE "clear", saved as a chunk of its own so that every chunk that ran is a file). The Studio camera is left where the capture put it.
local CoreGui = game:GetService("CoreGui")
local gui = CoreGui:FindFirstChild("ZZ_D4Capture112")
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
return string.format("ZZ_D4Capture112 destroyed (%d SurfaceGui clones, %d descendants); ZZ_D4 objects left in CoreGui: %d", kids, had, #left)
