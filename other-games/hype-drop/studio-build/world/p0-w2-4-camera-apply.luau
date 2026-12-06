assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 4: apply the RB11 camera tune to the 8 CameraPoints (chunk 3 chose y 10.5; z 10 and the target z -40 stay, Fov 50 stays in Balance).
-- CameraPoint CFrame = lookAt((cx, 10.5, 10), (cx, 10.5, -40)) for cx = -84 + 24 * (i - 1). Run through execute_luau (Edit). Idempotent.
local CAMERA_Y, CAMERA_Z, CAMERA_TARGET_Z = 10.5, 10, -40
local booths = workspace.Map.Booths
local lines = {}
for i = 1, 8 do
	local cx = -84 + 24 * (i - 1)
	local cam = booths["Booth" .. i].CameraPoint
	cam.CFrame = CFrame.lookAt(Vector3.new(cx, CAMERA_Y, CAMERA_Z), Vector3.new(cx, CAMERA_Y, CAMERA_TARGET_Z))
	lines[#lines + 1] = string.format("Booth%d CameraPoint (%.2f, %.2f, %.2f) look (%.2f, %.2f, %.2f)", i, cam.Position.X, cam.Position.Y, cam.Position.Z, cam.CFrame.LookVector.X, cam.CFrame.LookVector.Y, cam.CFrame.LookVector.Z)
end
return table.concat(lines, "\n")
