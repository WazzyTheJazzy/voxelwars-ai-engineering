assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 11 (TEMPORARY clone only, inside StarterGui.W5_VoltProbe from chunk 9): where do VOLT's bones go while his five clips play?
-- Method (as c4 p3-socket-6c): load the published clip on the clone's real Animator, set TimePosition by hand, Animator:StepAnimations(0), read Bone.WorldPosition,
-- project through the CODE camera of StageFx.buildVolt (cam (0, 4.2125, 7.671) looking down -Z, FOV 30, square panel). Screen y 0 = top of the panel, 1 = bottom.
-- Nothing is written anywhere except the temporary clone; chunk 10 destroys the probe GUI.
local RS = game:GetService("ReplicatedStorage")
local gui = game:GetService("StarterGui"):FindFirstChild("W5_VoltProbe")
assert(gui, "run chunk 9 first")
local frame = gui:FindFirstChild("View_A shipped Volt")
local wm = frame:FindFirstChildOfClass("WorldModel")
local rig = wm:FindFirstChildOfClass("Model")
local animator = rig:FindFirstChildWhichIsA("Animator", true)
local cam = frame.CurrentCamera
local ids = {
	Rival_Challenge = "rbxassetid://124452580362960", Rival_Groove = "rbxassetid://128169389493795", Rival_Spin = "rbxassetid://81315086784648",
	Rival_Dance = "rbxassetid://70429632235655", Rival_Bow = "rbxassetid://95379079645577",
}
local function bone(name) return rig:FindFirstChild(name, true) end
local function project(p)
	local rel = cam.CFrame:PointToObjectSpace(p)
	local depth = -rel.Z
	local t = math.tan(math.rad(cam.FieldOfView) / 2)
	return 0.5 + 0.5 * rel.X / (depth * t), 0.5 - 0.5 * rel.Y / (depth * t)
end
local out = {}
local function f(v) return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
table.insert(out, "camera " .. f(cam.CFrame.Position) .. " FOV " .. cam.FieldOfView)
for _, key in ipairs({ "Rival_Challenge", "Rival_Groove", "Rival_Spin", "Rival_Dance", "Rival_Bow" }) do
	local anim = Instance.new("Animation")
	anim.AnimationId = ids[key]
	local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
	if not ok or not track then
		table.insert(out, key .. ": LoadAnimation failed " .. tostring(track))
	else
		track.Looped = false
		track:Play(0)
		track:AdjustSpeed(0)
		local lines = {}
		for _, frac in ipairs({ 0, 0.25, 0.5, 0.75, 0.99 }) do
			track.TimePosition = track.Length * frac
			animator:StepAnimations(0)
			local head, hips = bone("Head"), bone("Hips")
			local hx, hy = project(head.WorldPosition)
			local px, py = project(hips.WorldPosition)
			local lh, rh = bone("LeftHand"), bone("RightHand")
			local lx, ly = project(lh.WorldPosition)
			local rx, ry = project(rh.WorldPosition)
			table.insert(lines, string.format("   t=%.2f Head %s -> screen (%.2f, %.2f) | Hips %s -> (%.2f, %.2f) | hands y (%.2f, %.2f)", frac, f(head.WorldPosition), hx, hy, f(hips.WorldPosition), px, py, ly, ry))
		end
		table.insert(out, string.format("%s length %.3f s", key, track.Length))
		for _, l in ipairs(lines) do table.insert(out, l) end
		track:Stop(0)
		track:Destroy()
	end
	anim:Destroy()
end
return table.concat(out, "\n")
