assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, run S1 (FD4 DJ clips), chunk 0: read-only probe. Where the authoring rig and the
-- Clip Editor's DJ entry are now, what the entry holds, and the rig's joints and part sizes.
local ServerStorage = game:GetService("ServerStorage")
local out = {}
local function p(s: string)
	table.insert(out, s)
end

local rigs = ServerStorage:FindFirstChild("AuthoringRigs")
local rig = rigs and rigs:FindFirstChild("DJ_R15Rig")
p("AuthoringRigs: " .. tostring(rigs and rigs.ClassName) .. ", DJ_R15Rig: " .. tostring(rig and rig.ClassName))
if rig then
	local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	local scripts, motors, constraints, sockets = 0, 0, 0, 0
	local offIdentity = 0
	for _, d in rig:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			scripts += 1
		elseif d:IsA("Motor6D") then
			motors += 1
		elseif d.ClassName == "AnimationConstraint" then
			constraints += 1
			local tf = (d :: any).Transform :: CFrame
			offIdentity = math.max(offIdentity, tf.Position.Magnitude, (tf.LookVector - Vector3.new(0, 0, -1)).Magnitude, (tf.UpVector - Vector3.new(0, 1, 0)).Magnitude)
		elseif d:IsA("BallSocketConstraint") then
			sockets += 1
		end
	end
	p(string.format("rig root %s look %s anchored %s hipHeight %.3f animator %s scripts %d motors %d animConstraints %d ballSockets %d jointOffIdentity %.5f descendants %d",
		tostring(root.Position), tostring(root.CFrame.LookVector), tostring(root.Anchored), humanoid and humanoid.HipHeight or -1,
		tostring(humanoid and humanoid:FindFirstChildOfClass("Animator") ~= nil), scripts, motors, constraints, sockets, offIdentity, #rig:GetDescendants()))
	local sizes = {}
	for _, c in rig:GetChildren() do
		if c:IsA("BasePart") then
			table.insert(sizes, string.format("%s(%.3f,%.3f,%.3f)", c.Name, c.Size.X, c.Size.Y, c.Size.Z))
		end
	end
	table.sort(sizes)
	p("parts: " .. table.concat(sizes, " "))
end

local saves = ServerStorage:FindFirstChild("RBX_ANIMSAVES")
p("RBX_ANIMSAVES: " .. tostring(saves and saves.ClassName) .. " children " .. tostring(saves and #saves:GetChildren()))
if saves then
	for _, entry in saves:GetChildren() do
		local value = if entry:IsA("ObjectValue") then entry.Value else nil
		local kids = {}
		for _, k in entry:GetChildren() do
			local frames = 0
			for _, kf in k:GetChildren() do
				if kf:IsA("Keyframe") then
					frames += 1
				end
			end
			table.insert(kids, string.format("%s[%s,%dkf]", k.Name, k.ClassName, frames))
		end
		p(string.format("  %s %q -> %s (isDJRig %s): %s", entry.ClassName, entry.Name, value and value:GetFullName() or "nil",
			tostring(rig ~= nil and value == rig), table.concat(kids, ", ")))
	end
end
local ws = {}
for _, c in workspace:GetChildren() do
	table.insert(ws, c.ClassName .. ":" .. c.Name)
end
p("Workspace: " .. table.concat(ws, ", "))
return table.concat(out, "\n")
