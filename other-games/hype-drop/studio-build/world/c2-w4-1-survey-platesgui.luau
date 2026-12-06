assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 1 (READ ONLY): the BEFORE state of the 8 PlateGuis and of the Studio viewport camera.
-- Run through execute_luau (Edit). Writes nothing.
-- Finding of the survey that sets the scope: the only PlateGui / NamePlate instances in the whole DataModel are the eight Workspace.Map.Booths.Booth<i>.NamePlate ones;
-- there is no template of either under ServerStorage / ReplicatedStorage, and StageService only writes the four labels' .Text (it finds them by name, never lays them out).
local booths = workspace.Map.Booths
local out = {}
local function f(v)
	return string.format("%.4f", v)
end
for i = 1, 8 do
	local booth = booths:FindFirstChild("Booth" .. i)
	local plate = booth and booth:FindFirstChild("NamePlate")
	local gui = plate and plate:FindFirstChild("PlateGui")
	if not gui then
		out[#out + 1] = "Booth" .. i .. ": MISSING PlateGui"
	else
		out[#out + 1] = string.format(
			"Booth%d PlateGui Face=%s Sizing=%s PPS=%s Canvas=%s Abs=%s Clips=%s plate size=%s",
			i, gui.Face.Name, gui.SizingMode.Name, tostring(gui.PixelsPerStud), tostring(gui.CanvasSize), tostring(gui.AbsoluteSize), tostring(gui.ClipsDescendants), tostring(plate.Size)
		)
		for _, c in ipairs(gui:GetChildren()) do
			if c:IsA("TextLabel") then
				out[#out + 1] = string.format(
					"  %-11s x %s w %s | y %s h %s | offsets(%d,%d,%d,%d) | TextSize %d %s %s | '%s'",
					c.Name, f(c.Position.X.Scale), f(c.Size.X.Scale), f(c.Position.Y.Scale), f(c.Size.Y.Scale),
					c.Position.X.Offset, c.Position.Y.Offset, c.Size.X.Offset, c.Size.Y.Offset, c.TextSize, c.TextXAlignment.Name, c.TextTruncate.Name, c.Text
				)
			else
				out[#out + 1] = "  other child: " .. c.Name .. " [" .. c.ClassName .. "]"
			end
		end
	end
end
local cam = workspace.CurrentCamera
out[#out + 1] = string.format("CAMERA type=%s fov=%.9g cframe=%s focus=%s", cam.CameraType.Name, cam.FieldOfView, table.concat({ cam.CFrame:GetComponents() }, ","), table.concat({ cam.Focus:GetComponents() }, ","))
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do
	kids[#kids + 1] = c.Name
end
out[#out + 1] = "Workspace children: " .. table.concat(kids, ", ")
local parts = 0
for _, d in ipairs(workspace.Map:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
	end
end
out[#out + 1] = "BaseParts under Workspace.Map: " .. parts
return table.concat(out, "\n")
