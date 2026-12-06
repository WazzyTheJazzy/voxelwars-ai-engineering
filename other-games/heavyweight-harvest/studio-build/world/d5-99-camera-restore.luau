-- d5-99-camera-restore.luau: puts the Studio camera back exactly where the audit found it (d5-01-baseline).
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.new(331.5466003417969, 500.228759765625, -409.9111022949219, -1, 0, -0, 0, 0.6476476788520813, 0.7619398236274719, 0, 0.7619398236274719, -0.6476476788520813)
cam.Focus = CFrame.new(331.5466003417969, 484.9899597167969, -396.9581604003906)
cam.FieldOfView = 70
local c = { cam.CFrame:GetComponents() }
local f = { cam.Focus:GetComponents() }
return string.format("camera restored: CFrame %.4f %.4f %.4f | focus %.4f %.4f %.4f | FOV %d | type %s | Map parts %d", c[1], c[2], c[3], f[1], f[2], f[3], cam.FieldOfView, tostring(cam.CameraType), #(function() local t = {} for _, d in ipairs(workspace.Map:GetDescendants()) do if d:IsA("BasePart") then t[#t + 1] = d end end return t end)())
