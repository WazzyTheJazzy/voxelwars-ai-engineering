assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (correction run), chunk 16: the TEMPORARY bake stage Workspace.P3_Bake for the two card re-bakes, built in the exact
-- state the first bake's chunks 5 + 7 left it in (chunk 7 resizes chunk 5's backdrop and removes the preview lineup): a folder holding one
-- SmoothPlastic chroma backdrop Part, Color (0,255,0), Size 40 x 40 x 0.5, CastShadow false, at STAGE + (0, 2.65, 8), far from the
-- content at STAGE = (400, 80, 400). The Studio camera is saved on the folder (chunk 19 restores it). Lighting is not touched.
-- Chunks 17 and 18 stage the figure and aim the camera (FieldOfView 4 at 88.8 studs, looking at y 2.65: the first bake's camera).
local STAGE = Vector3.new(400, 80, 400)
local LOOK_Y = 2.65

local old = workspace:FindFirstChild("P3_Bake")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "P3_Bake"
folder.Parent = workspace

local cam = workspace.CurrentCamera
folder:SetAttribute("SavedCamCFrame", cam.CFrame)
folder:SetAttribute("SavedCamFov", cam.FieldOfView)
folder:SetAttribute("SavedCamType", cam.CameraType.Name)

local backdrop = Instance.new("Part")
backdrop.Name = "ChromaBackdrop"
backdrop.Size = Vector3.new(40, 40, 0.5)
backdrop.Anchored = true
backdrop.CanCollide = false
backdrop.CanQuery = false
backdrop.CanTouch = false
backdrop.CastShadow = false
backdrop.Material = Enum.Material.SmoothPlastic
backdrop.Color = Color3.fromRGB(0, 255, 0)
backdrop.CFrame = CFrame.new(STAGE + Vector3.new(0, LOOK_Y, 8))
backdrop.Parent = folder

return string.format("stage built: %d child, camera saved (%s, fov %.1f, %s)", #folder:GetChildren(), tostring(cam.CFrame.Position), cam.FieldOfView, cam.CameraType.Name)
