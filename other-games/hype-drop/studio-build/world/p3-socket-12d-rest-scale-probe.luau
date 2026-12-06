assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 12d: probe (a temporary clone, destroyed): does Model:ScaleTo(1) give bone rest frames equal to the
-- template's frames divided by its model scale? Result (2026-10-23): yes. FanRig_A: 23 bones, translation difference 0, rotation 0.0000 deg;
-- Volt: 23 bones, relative translation difference 1.2e-7, rotation 0.028 deg. LeftUpLeg unscaled rest position FanRig_A
-- (6.5288, -7.4378, -0.2507), Volt (9.8657, -7.6402, -0.7028). Also records the Studio camera at the start of the run:
-- Scriptable, (0, 14, 30), FOV 70.
local RS = game.ReplicatedStorage
local out = {}
local cam = workspace.CurrentCamera
out[#out + 1] = string.format("camera now: type %s pos %s fov %.1f", cam.CameraType.Name, tostring(cam.CFrame.Position), cam.FieldOfView)
for _, template in ipairs({ RS.Assets.Crowd.FanRig_A, RS.Assets.Rigs.Volt }) do
	local scale = template:GetScale()
	local probe = template:Clone()
	probe.Name = "P3_ScaleProbe"
	probe.Parent = workspace
	probe:ScaleTo(1)
	task.wait()
	local worst, worstRot, n = 0, 0, 0
	for _, d in ipairs(template:GetDescendants()) do
		if d:IsA("Bone") then
			local twin
			for _, e in ipairs(probe:GetDescendants()) do
				if e:IsA("Bone") and e.Name == d.Name then twin = e break end
			end
			local viaDivision = d.CFrame.Position / scale
			local diff = (viaDivision - twin.CFrame.Position).Magnitude
			local _, ang = (d.CFrame.Rotation:Inverse() * twin.CFrame.Rotation):ToAxisAngle()
			worst = math.max(worst, diff / math.max(1, twin.CFrame.Position.Magnitude))
			worstRot = math.max(worstRot, math.deg(math.abs(ang)))
			n += 1
		end
	end
	out[#out + 1] = string.format("%s scale %.6f -> probe scale %.6f; %d bones; worst relative translation diff (division vs ScaleTo(1)) %.2e; worst rotation diff %.4f deg; LeftUpLeg unscaled rest pos %s",
		template.Name, scale, probe:GetScale(), n, worst, worstRot, tostring(probe.Body.Hips.LeftUpLeg.CFrame.Position))
	probe:Destroy()
end
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do kids[#kids + 1] = c.Name end
out[#out + 1] = "Workspace: " .. table.concat(kids, ", ")
return table.concat(out, "\n")
