assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 7: restore the Studio viewport camera to the state it had before the captures (editor state only, no place data).
-- Run through execute_luau (Edit). Values are the ones chunk 6 read at the start: Scriptable, Fov 70, CFrame (0, 14, 30) looking down 18.4 degrees, Focus (0, 7.67543983, 11.0263405).
local cam = workspace.CurrentCamera
cam.FieldOfView = 70
cam.CFrame = CFrame.new(0, 14, 30, 1, 0, 0, 0, 0.948683023, 0.316228002, 0, -0.316228002, 0.948683023)
cam.Focus = CFrame.new(0, 7.67543983, 11.0263405)
return string.format("AFTER type %s fov %.2f cframe %s focus %s", tostring(cam.CameraType), cam.FieldOfView, tostring(cam.CFrame), tostring(cam.Focus))
