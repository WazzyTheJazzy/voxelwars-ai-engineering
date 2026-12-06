assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 6: put the Studio viewport camera on a CameraPoint for a screen_capture (editor state only, no place data).
-- Run through execute_luau (Edit). Used twice: Booth4's CameraPoint at Fov 50, then the Arena WideShot at Fov 60 (Camera.WideFov). Each use is undone by p0-w2-7-camera-restore.
-- The state before this run (read by the first call): CameraType Scriptable, Fov 70, CFrame (0, 14, 30) with rotation rows (1,0,0 / 0,0.948683023,0.316228002 / 0,-0.316228002,0.948683023), Focus (0, 7.67543983, 11.0263405).
local TARGET = "Booth4" -- or "WideShot"
local FOV = 50 -- 60 for the WideShot
local cam = workspace.CurrentCamera
local before = string.format("BEFORE type %s fov %.2f cframe %s focus %s", tostring(cam.CameraType), cam.FieldOfView, tostring(cam.CFrame), tostring(cam.Focus))
local point = (TARGET == "WideShot") and workspace.Map.Arena.WideShot or workspace.Map.Booths[TARGET].CameraPoint
cam.FieldOfView = FOV
cam.CFrame = point.CFrame
return before .. "\nNOW fov " .. cam.FieldOfView .. " cframe " .. tostring(cam.CFrame.Position) .. " look " .. tostring(cam.CFrame.LookVector) .. " ViewportSize " .. tostring(cam.ViewportSize)
