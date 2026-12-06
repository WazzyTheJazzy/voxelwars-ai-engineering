assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 16: a Name fix to file 4. Each face button's ring was
-- named "Selected", which is also a GuiObject property (a boolean): FaceN.Selected returns the property, not the ring, so a test
-- path or a dotted script path would break. The ring is renamed PickedRing on Face1..Face6 (nothing else changes; it ships hidden).
-- One execute_luau call, Edit. Refuses to run twice.
local faces = game:GetService("StarterGui").SeasonGui.FacePicker.Faces
local renamed = 0
for k = 1, 6 do
	local button = faces["Face" .. k]
	local ring = button:FindFirstChild("Selected")
	assert(ring and ring:IsA("Frame") and button:FindFirstChild("PickedRing") == nil, "Face" .. k .. " ring already renamed")
	ring.Name = "PickedRing"
	renamed += 1
end
return "renamed " .. renamed .. " rings to PickedRing"
