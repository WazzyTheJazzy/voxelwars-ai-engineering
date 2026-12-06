assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 14: a Name-contract fix to file 4. The UI Brief path
-- is SeasonGui.FacePicker.Faces.Face1..Face6 and the client's ClientState.find is not recursive, so Faces must be a direct child
-- of FacePicker, not of the Inner backdrop. Faces moves up and keeps its exact rect: centre (0.04 + 0.92 / 2, 0.245 + 0.715 / 2) =
-- (0.5, 0.6025) and size (0.92 x 0.94, 0.715 x 0.92) = (0.8648, 0.6578) of FacePicker; ZIndex 4 over Inner's 3. One execute_luau
-- call, Edit. Refuses to run twice.
local picker = game:GetService("StarterGui").SeasonGui.FacePicker
local faces = picker.Inner:FindFirstChild("Faces")
assert(faces and picker:FindFirstChild("Faces") == nil, "Faces already moved")
faces.AnchorPoint = Vector2.new(0.5, 0.5)
faces.Position = UDim2.new(0.5, 0, 0.6025, 0)
faces.Size = UDim2.new(0.8648, 0, 0.6578, 0)
faces.ZIndex = 4
faces.Parent = picker
return string.format("%s now has %d faces", faces:GetFullName(), #faces:GetChildren() - 1)
