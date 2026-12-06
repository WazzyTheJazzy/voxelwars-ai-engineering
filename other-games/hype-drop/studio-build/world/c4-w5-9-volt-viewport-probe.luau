assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 9 (TEMPORARY, destroyed by chunk 10): buglist #29 diagnosis, VOLT missing in RivalPanel.RivalView.
-- Builds StarterGui.W5_VoltProbe: four 300x300 ViewportFrames with the place's own RivalView lighting (Ambient / LightColor / LightDirection read from the real RivalView),
-- each holding a clone of ReplicatedStorage.Assets.Rigs.Volt in a WorldModel at rest pose. Nothing in Workspace, nothing saved.
--   A  the CODE camera: StageFx.buildVolt (bbox with the invisible Root part, ViewFov 30, ViewWaistFraction 0.45, ViewPadding 1.15) and the rig as shipped
--   B  the same camera and the rig with Body.SurfaceAppearance.MetalnessMap cleared (the Volt map is the only rig with a MetalnessMap)
--   C  the same camera and the rig with its SurfaceAppearance removed (plain mesh, geometry only)
--   D  the same camera and FanRig_B (no MetalnessMap, the rig that DOES show in the crowd) turned to face +Z, as a control
-- The background is opaque grey so a black figure reads as a silhouette.
local RS = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("StarterGui") -- (named CoreGui from the first attempt: CoreGui GUIs do not render in the Edit capture; StarterGui GUIs do)
local Balance = require(RS.Shared.Config.Balance)
local Boss = Balance.Boss
local real = workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel.RivalView
local old = CoreGui:FindFirstChild("W5_VoltProbe")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "W5_VoltProbe"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ResetOnSpawn = false
local function cameraFor(rig)
	-- identical arithmetic to StageFx.buildVolt, lines 2364-2380
	local boxCFrame, size = rig:GetBoundingBox()
	local bottom = boxCFrame.Position.Y - size.Y / 2
	local top = boxCFrame.Position.Y + size.Y / 2
	local waist = bottom + size.Y * Boss.ViewWaistFraction
	local centreY = (waist + top) / 2
	local height = (top - waist) * Boss.ViewPadding
	local distance = (height / 2) / math.tan(math.rad(Boss.ViewFov) / 2)
	local focus = Vector3.new(boxCFrame.Position.X, centreY, boxCFrame.Position.Z)
	return CFrame.lookAt(focus + Vector3.new(0, 0, distance), focus), string.format("bbox y %.2f..%.2f cam y %.2f dist %.2f", bottom, top, centreY, distance)
end
local function panel(slot, label, makeRig)
	local frame = Instance.new("ViewportFrame")
	frame.Name = "View_" .. label
	frame.Size = UDim2.fromOffset(300, 300)
	frame.Position = UDim2.fromOffset(20 + slot * 320, 100)
	frame.BackgroundColor3 = Color3.fromRGB(128, 128, 128)
	frame.BackgroundTransparency = 0
	frame.Ambient = real.Ambient
	frame.LightColor = real.LightColor
	frame.LightDirection = real.LightDirection
	local wm = Instance.new("WorldModel")
	wm.Parent = frame
	local rig = makeRig()
	rig.Parent = wm
	local cf, info = cameraFor(rig)
	local cam = Instance.new("Camera")
	cam.FieldOfView = Boss.ViewFov
	cam.CFrame = cf
	cam.Parent = frame
	frame.CurrentCamera = cam
	frame.Parent = gui
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromOffset(300, 60)
	text.Position = UDim2.fromOffset(20 + slot * 320, 36)
	text.BackgroundColor3 = Color3.new(0, 0, 0)
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextSize = 14
	text.TextWrapped = true
	text.Text = label .. " | " .. info
	text.Parent = gui
	return info
end
local volt = RS.Assets.Rigs.Volt
local infos = {}
table.insert(infos, panel(0, "A shipped Volt", function() return volt:Clone() end))
table.insert(infos, panel(1, "B Volt, MetalnessMap cleared", function()
	local r = volt:Clone()
	r.Body.SurfaceAppearance.MetalnessMap = ""
	return r
end))
table.insert(infos, panel(2, "C Volt, no SurfaceAppearance", function()
	local r = volt:Clone()
	r.Body.SurfaceAppearance:Destroy()
	return r
end))
table.insert(infos, panel(3, "D FanRig_B control (turned to +Z)", function()
	local r = RS.Assets.Crowd.FanRig_B:Clone()
	r:PivotTo(CFrame.Angles(0, math.pi, 0))
	return r
end))
gui.Parent = CoreGui
return "probe gui in StarterGui: " .. tostring(gui.Parent) .. "\n" .. table.concat(infos, "\n")
