assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 14b (capture aid, temporary): puts the LED
-- wall's ShowLayer in one look state for an Edit-mode screen_capture, docked over Booth4 (cx -12 -> X
-- (cx + 96) / 192 = 0.4375). STATE: "next" (NextPlate, Title, Sub), "count" (NextPlate, Count "3") or
-- "entrance" (Glitch black with its slices, Eyes, Sparks). Chunk 15 restores X 0.5 and hides everything.
local STATE = "next"

local layer = workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer
local shown = {
	next = { NextPlate = true, Title = true, Sub = true },
	count = { NextPlate = true, Count = true },
	entrance = { Glitch = true, Eyes = true, Sparks = true },
}
assert(shown[STATE], "unknown STATE")
layer.Position = UDim2.fromScale(0.4375, 0)
layer.Visible = true
for _, child in layer:GetChildren() do
	if child:IsA("GuiObject") then
		child.Visible = shown[STATE][child.Name] == true
	end
end
local on = {}
for _, child in layer:GetChildren() do
	if child:IsA("GuiObject") and child.Visible then
		table.insert(on, child.Name)
	end
end
table.sort(on)
return STATE .. ": " .. table.concat(on, ", ")
