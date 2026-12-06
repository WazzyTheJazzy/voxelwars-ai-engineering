assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 5b (temporary stage only): re-pose the chunk 5 lineup with IDENTITY orientation so the camera on
-- the stage's -Z side sees every template's face side: the fans' faces (their template front is -Z) and VOLT's visor face (his
-- template front is +Z, so identity turns him toward the camera). Used to prove the facing of FanPose_A..D and Rigs.Volt by eye.
-- Run after chunk 5; Workspace.P3_Bake is destroyed by chunk 9.
local STAGE = Vector3.new(400, 80, 400)
local folder = workspace.P3_Bake
local order = { "FanRig_A", "FanRig_B", "FanRig_C", "FanRig_D", "Volt", "FanPose_A", "FanPose_B", "FanPose_C", "FanPose_D" }
local spacing = 4
local startX = -spacing * (#order - 1) / 2
for i, name in ipairs(order) do
	local m = folder["Preview_" .. name]
	local lift = name:find("FanPose") and 2.25 or 0
	m:PivotTo(CFrame.new(STAGE + Vector3.new(startX + (i - 1) * spacing, lift, 0)))
end
local cam = workspace.CurrentCamera
cam.FieldOfView = 20
cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(0, 3, -75), STAGE + Vector3.new(0, 3, 0))
return "re-posed " .. #order
