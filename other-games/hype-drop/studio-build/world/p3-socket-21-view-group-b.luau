assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 21: aim the Studio camera at group B of the clip view stage (chunk 20): Crowd_Groove on FanRig_A,
-- Rival_Wave and Rival_Bow on VOLT. Camera only; nothing else is touched.
local STAGE = Vector3.new(400, 80, 400)
assert(workspace:FindFirstChild("P3_FixView"), "run chunk 20 first")
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 16
cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(42, 3.2, -45), STAGE + Vector3.new(42, 3.2, 0))
return "camera aimed at group B"
