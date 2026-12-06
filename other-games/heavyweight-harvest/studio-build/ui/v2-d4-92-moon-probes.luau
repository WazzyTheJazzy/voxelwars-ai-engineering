-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): the probes behind capture 11 (the Harvest Moon behind the
-- windmill), in order, each block verbatim. All of them only read the place or change CLONES under CoreGui (not saved, not
-- replicated); the probe clones were destroyed by call 066 (v2-d4-91). Finding: the MoonBillboard clone adorned to
-- Countryside.Middle.Windmill.Window (orientation 0, 65.5, 0) drew 1066 px right of where its StudsOffsetWorldSpace pointed,
-- exactly where the same offset turned by the Window's rotation lands (viewport 2726,395 predicted, 2730,395 measured): the
-- offset rode the adornee's rotation. And at Brightness 1.15 the Atmosphere (density 0.35, haze 1.8) greyed the moon 700 studs
-- out; Brightness 2 reads as a lit moon (replay file 17).

-- ==== call 058 at 2026-10-15T16:48:46.722Z (execute_luau, Edit; verbatim below) ====
-- returned: moon=true | adornee=Workspace.Map.Countryside.Middle.Windmill.Window at 356.6077880859375, 36, 154.00355529785156 | moonAt=(657,119,289) viewport=(...
local CoreGui = game:GetService("CoreGui")
local L = game:GetService("Lighting")
local root = CoreGui:FindFirstChild("ZZ_D4Capture")
local out = {}
local moon = root and root:FindFirstChild("MoonBillboard")
out[#out + 1] = "moon=" .. tostring(moon ~= nil)
if moon then
	local a = moon.Adornee :: BasePart
	out[#out + 1] = "adornee=" .. (a and a:GetFullName() or "nil") .. " at " .. tostring(a and a.Position)
	local at = a.Position + moon.StudsOffsetWorldSpace
	local cam = workspace.CurrentCamera
	local v, onScreen = cam:WorldToViewportPoint(at)
	out[#out + 1] = string.format("moonAt=(%.0f,%.0f,%.0f) viewport=(%.0f,%.0f,%.1f) on=%s vp=%s", at.X, at.Y, at.Z, v.X, v.Y, v.Z, tostring(onScreen), tostring(cam.ViewportSize))
	out[#out + 1] = "absSize=" .. tostring(moon.AbsoluteSize) .. " enabled=" .. tostring(moon.Enabled) .. " maxDist=" .. tostring(moon.MaxDistance)
	out[#out + 1] = "imgLoaded=" .. tostring(moon.Moon.IsLoaded) .. " image=" .. moon.Moon.Image
end
out[#out + 1] = string.format("fog %s..%s clock=%.2f bright=%.2f", tostring(L.FogStart), tostring(L.FogEnd), L.ClockTime, L.Brightness)
for _, c in L:GetChildren() do
	if c:IsA("Atmosphere") then
		out[#out + 1] = string.format("Atmosphere density=%.2f offset=%.2f haze=%.2f glare=%.2f", c.Density, c.Offset, c.Haze, c.Glare)
	elseif c:IsA("Sky") then
		out[#out + 1] = "Sky " .. c.Name .. " moonAngular=" .. tostring(c.MoonAngularSize) .. " celestial=" .. tostring(c.CelestialBodiesShown)
	else
		out[#out + 1] = c.ClassName .. " " .. c.Name
	end
end
local cam = workspace.CurrentCamera
out[#out + 1] = "cam=" .. tostring(cam.CFrame.Position) .. " look=" .. tostring(cam.CFrame.LookVector) .. " fov=" .. cam.FieldOfView
return table.concat(out, "\n")

-- ==== call 059 at 2026-10-15T16:49:36.289Z (execute_luau, Edit; verbatim below) ====
-- returned: probe: rig clone AlwaysOnTop true (CoreGui only)
local moon = game:GetService("CoreGui").ZZ_D4Capture.MoonBillboard
moon.AlwaysOnTop = true
return "probe: rig clone AlwaysOnTop true (CoreGui only)"

-- ==== call 060 at 2026-10-15T16:49:58.029Z (execute_luau, Edit; verbatim below) ====
-- returned: probe: moon clone moved to CoreGui as ZZ_D4CaptureMoon, AlwaysOnTop true
local CoreGui = game:GetService("CoreGui")
local moon = CoreGui.ZZ_D4Capture.MoonBillboard
moon.Name = "ZZ_D4CaptureMoon"
moon.Parent = CoreGui
return "probe: moon clone moved to CoreGui as ZZ_D4CaptureMoon, AlwaysOnTop " .. tostring(moon.AlwaysOnTop)

-- ==== call 061 at 2026-10-15T16:50:23.057Z (execute_luau, Edit; verbatim below) ====
-- returned: moon near at viewport (1652,413) abs 113, 113; probe at (1654,495) abs 0, 0
local CoreGui = game:GetService("CoreGui")
local moon = CoreGui.ZZ_D4CaptureMoon
local cam = workspace.CurrentCamera
-- probe A: the same moon clone, pulled to 120 studs from the camera along the same bearing
local a = moon.Adornee :: BasePart
local far = a.Position + moon.StudsOffsetWorldSpace
local dir = (far - cam.CFrame.Position).Unit
local near = cam.CFrame.Position + dir * 120
moon.StudsOffsetWorldSpace = near - a.Position
-- probe B: a plain red 200 x 200 px billboard on the same adornee, no offset
local b = Instance.new("BillboardGui")
b.Name = "ZZ_D4CaptureProbe"
b.Size = UDim2.fromOffset(200, 200)
b.AlwaysOnTop = true
b.Adornee = a
local f = Instance.new("Frame")
f.Size = UDim2.fromScale(1, 1)
f.BackgroundColor3 = Color3.new(1, 0, 0)
f.Parent = b
b.Parent = CoreGui
task.wait()
local v1 = cam:WorldToViewportPoint(near)
local v2 = cam:WorldToViewportPoint(a.Position)
return string.format("moon near at viewport (%.0f,%.0f) abs %s; probe at (%.0f,%.0f) abs %s", v1.X, v1.Y, tostring(moon.AbsoluteSize), v2.X, v2.Y, tostring(b.AbsoluteSize))

-- ==== call 062 at 2026-10-15T16:50:51.619Z (execute_luau, Edit; verbatim below) ====
-- returned: ZZ_D4CaptureMoon size={80, 0}, {80, 0} abs=451, 451 enabled=true ontop=true light=0.00 bright=1.15 maxd=inf offWS=-229.498291015625, -4.26287269592...
local CoreGui = game:GetService("CoreGui")
local m = CoreGui.ZZ_D4CaptureMoon
local p = CoreGui.ZZ_D4CaptureProbe
local out = {}
for _, g in { m, p } do
	out[#out + 1] = string.format("%s size=%s abs=%s enabled=%s ontop=%s light=%.2f bright=%.2f maxd=%s offWS=%s off=%s sizeOff=%s extents=%s/%s adornee=%s lower=%s upper=%s step=%s",
		g.Name, tostring(g.Size), tostring(g.AbsoluteSize), tostring(g.Enabled), tostring(g.AlwaysOnTop), g.LightInfluence, g.Brightness,
		tostring(g.MaxDistance), tostring(g.StudsOffsetWorldSpace), tostring(g.StudsOffset), tostring(g.SizeOffset), tostring(g.ExtentsOffset), tostring(g.ExtentsOffsetWorldSpace),
		tostring(g.Adornee), tostring(g.DistanceLowerLimit), tostring(g.DistanceUpperLimit), tostring(g.DistanceStep))
	for _, c in g:GetDescendants() do
		if c:IsA("GuiObject") then
			out[#out + 1] = string.format("  %s %s vis=%s bt=%.2f abs=%s pos=%s", c.ClassName, c.Name, tostring(c.Visible), c.BackgroundTransparency, tostring(c.AbsoluteSize), tostring(c.AbsolutePosition))
		end
	end
end
return table.concat(out, "\n")

-- ==== call 063 at 2026-10-15T16:51:09.128Z (execute_luau, Edit; verbatim below) ====
-- returned: probes Bright1, Offset300, NoImage, Halo0
local CoreGui = game:GetService("CoreGui")
local cam = workspace.CurrentCamera
local moon = CoreGui.ZZ_D4CaptureMoon
local a = moon.Adornee :: BasePart
local function spot(yawDeg: number, dist: number): Vector3
	local look = cam.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z).Unit
	local d = (CFrame.Angles(0, math.rad(-yawDeg), 0) * flat)
	return cam.CFrame.Position + d * dist + Vector3.new(0, dist * math.tan(math.rad(12)), 0)
end
local made = {}
local function probe(name: string, yaw: number, edit: (BillboardGui) -> ())
	local c = moon:Clone()
	c.Name = "ZZ_D4CaptureProbe" .. name
	c.StudsOffsetWorldSpace = spot(yaw, 150) - a.Position
	edit(c)
	c.Parent = CoreGui
	made[#made + 1] = name
end
probe("Bright1", -25, function(c) c.Brightness = 1 end)
probe("Offset300", -8, function(c) c.Size = UDim2.fromOffset(300, 300) end)
probe("NoImage", 8, function(c) c.Moon:Destroy() end)
probe("Halo0", 25, function(c) c.Halo.BackgroundTransparency = 0; c.Halo.BackgroundColor3 = Color3.new(1, 0, 0) end)
moon.Enabled = false
CoreGui.ZZ_D4CaptureProbe.Enabled = false
return "probes " .. table.concat(made, ", ")

-- ==== call 064 at 2026-10-15T16:52:48.183Z (execute_luau, Edit; verbatim below) ====
-- returned: cam 19, 14, 0 look 0.999444842338562, -0.03331482782959938, -0 vp 2554, 1153 fov 70 | ZZ_D4CaptureMoon enabled=false at (127,32,49) vp (1652,413) d...
local CoreGui = game:GetService("CoreGui")
local cam = workspace.CurrentCamera
local out = { "cam " .. tostring(cam.CFrame.Position) .. " look " .. tostring(cam.CFrame.LookVector) .. " vp " .. tostring(cam.ViewportSize) .. " fov " .. cam.FieldOfView }
for _, g in CoreGui:GetChildren() do
	if g:IsA("BillboardGui") then
		local a = g.Adornee :: BasePart
		local at = a.Position + g.StudsOffsetWorldSpace
		local v, on = cam:WorldToViewportPoint(at)
		out[#out + 1] = string.format("%s enabled=%s at (%.0f,%.0f,%.0f) vp (%.0f,%.0f) depth %.0f on=%s abs %s", g.Name, tostring(g.Enabled), at.X, at.Y, at.Z, v.X, v.Y, v.Z, tostring(on), tostring(g.AbsoluteSize))
	end
end
return table.concat(out, "\n")

-- ==== call 065 at 2026-10-15T16:53:45.812Z (execute_luau, Edit; verbatim below) ====
-- returned: Window orientation (-0.0, 65.5, 0.0) deg; Halo0 if offset were object-space: world (191,46,300) viewport (2726,395) depth 170
local CoreGui = game:GetService("CoreGui")
local a = CoreGui.ZZ_D4CaptureMoon.Adornee :: BasePart
local rx, ry, rz = a.CFrame:ToOrientation()
local intended = CoreGui.ZZ_D4CaptureProbeHalo0.StudsOffsetWorldSpace
local asObject = a.CFrame:VectorToWorldSpace(intended)
local drawn = a.Position + asObject
local v = workspace.CurrentCamera:WorldToViewportPoint(drawn)
return string.format("Window orientation (%.1f, %.1f, %.1f) deg; Halo0 if offset were object-space: world (%.0f,%.0f,%.0f) viewport (%.0f,%.0f) depth %.0f",
	math.deg(rx), math.deg(ry), math.deg(rz), drawn.X, drawn.Y, drawn.Z, v.X, v.Y, v.Z)

-- ==== call 067 at 2026-10-15T16:54:40.476Z (execute_luau, Edit; verbatim below) ====
-- returned: probe (rig clone only): moon at 480 studs (456, 86, 198), size 54.9 studs; windmill 375 studs from the mark
local CoreGui = game:GetService("CoreGui")
local moon = CoreGui.ZZ_D4Capture.MoonBillboard
local a = moon.Adornee :: BasePart
local mark = workspace.Map.Hub.WeighStage.WeighCameraMark
local cf = workspace.Map.Countryside.Middle.Windmill:GetBoundingBox()
local flat = Vector3.new(cf.Position.X - mark.Position.X, 0, cf.Position.Z - mark.Position.Z).Unit
local D = 480
local at = mark.Position + flat * D + Vector3.new(0, D * math.tan(math.rad(8.5)), 0)
moon.StudsOffsetWorldSpace = a.CFrame:VectorToObjectSpace(at - a.Position)
moon.Size = UDim2.fromScale(80 * D / 700, 80 * D / 700)
local windmillDist = (Vector3.new(cf.Position.X, mark.Position.Y, cf.Position.Z) - mark.Position).Magnitude
return string.format("probe (rig clone only): moon at %d studs (%.0f, %.0f, %.0f), size %.1f studs; windmill %.0f studs from the mark", D, at.X, at.Y, at.Z, 80 * D / 700, windmillDist)

-- ==== call 068 at 2026-10-15T16:55:04.719Z (execute_luau, Edit; verbatim below) ====
-- returned: probe (rig clone only): moon back at 700 studs, 80 studs, Brightness 2
local CoreGui = game:GetService("CoreGui")
local moon = CoreGui.ZZ_D4Capture.MoonBillboard
local a = moon.Adornee :: BasePart
local mark = workspace.Map.Hub.WeighStage.WeighCameraMark
local cf = workspace.Map.Countryside.Middle.Windmill:GetBoundingBox()
local flat = Vector3.new(cf.Position.X - mark.Position.X, 0, cf.Position.Z - mark.Position.Z).Unit
local at = mark.Position + flat * 700 + Vector3.new(0, 700 * math.tan(math.rad(8.5)), 0)
moon.StudsOffsetWorldSpace = a.CFrame:VectorToObjectSpace(at - a.Position)
moon.Size = UDim2.fromScale(80, 80)
moon.Brightness = 2
return "probe (rig clone only): moon back at 700 studs, 80 studs, Brightness 2"
