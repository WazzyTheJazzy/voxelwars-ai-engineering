assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117), chunk 54 (Edit): decision 17 #2. Entrance.ArchSign.SignGui.Panel.UICorner is the one default-named
-- instance in the field's GUIs (chunk 52b rule 10 found exactly this one: every other modifier there is named Corner, Stroke, Outline or Gradient). Renamed to Corner,
-- the name file 11 gave every other corner in the world GUIs. No script reads a UICorner by name (script_grep "UICorner": no match). Nothing else changes.
-- One execute_luau call, Edit. Refuses to run twice.
local panel = workspace.Map.FestivalField.Entrance.ArchSign.SignGui.Panel
local corner = panel:FindFirstChildOfClass("UICorner")
assert(corner ~= nil and corner.Name == "UICorner", "the arch sign panel's corner is missing or already renamed")
assert(panel:FindFirstChild("Corner") == nil, "a Corner already exists under the arch sign panel")
local radius = corner.CornerRadius
corner.Name = "Corner"
local after = panel:FindFirstChild("Corner")
local count = 0
for _, c in panel:GetChildren() do
	if c:IsA("UICorner") then count += 1 end
end
return string.format("ArchSign.SignGui.Panel: child %s (%s) CornerRadius %s (was %s); UICorners under the panel: %d; UICorner-named child left: %s",
	after and after.Name or "MISSING", after and after.ClassName or "-", after and tostring(after.CornerRadius) or "-", tostring(radius), count, tostring(panel:FindFirstChild("UICorner") ~= nil))
