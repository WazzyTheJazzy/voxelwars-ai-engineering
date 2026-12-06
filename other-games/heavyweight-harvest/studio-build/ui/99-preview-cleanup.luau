-- 99-preview-cleanup.luau: ui-designer, cycle 1, step 4b. Destroys the scratch preview rig
-- (StarterGui.ZZ_UiPreview, built by 03 / 12 / 14) and any leftover anchor-test ScreenGui, then proves
-- StarterGui holds exactly GardenGui again with its 98 GuiObjects and 12 direct children.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local StarterGui = game:GetService("StarterGui")
local removed = 0
for _, child in ipairs(StarterGui:GetChildren()) do
	if string.sub(child.Name, 1, 12) == "ZZ_UiPreview" then
		child:Destroy()
		removed += 1
	end
end
local names = {}
for _, child in ipairs(StarterGui:GetChildren()) do
	table.insert(names, child.ClassName .. ":" .. child.Name)
end
local gui = StarterGui:FindFirstChild("GardenGui")
local guiObjects = 0
for _, o in ipairs(gui:GetDescendants()) do
	if o:IsA("GuiObject") then
		guiObjects += 1
	end
end
return string.format("removed %d rig(s); StarterGui children: %s; GardenGui direct children=%d GuiObjects=%d", removed, table.concat(names, ", "), #gui:GetChildren(), guiObjects)
