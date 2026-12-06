assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-05-hat-anatomy.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- How the six rigs' hats are built (Fairgoer1.KnitHat: Accessory, Handle union, HatAttachment, AccessoryRigidConstraint), the six CostumeHat twins in SeasonParked, Fairgoer1's Head attachments,
-- its HumanoidRootPart children and all 15 AnimationConstraints (IsKinematic, MaxForce, MaxTorque).
local out = {}
local function fmt(v) return string.format("(%.4f, %.4f, %.4f)", v.X, v.Y, v.Z) end
local function dump(acc, rig)
	table.insert(out, acc:GetFullName() .. " class " .. acc.ClassName .. " AccessoryType " .. acc.AccessoryType.Name .. " attrs " .. game:GetService("HttpService"):JSONEncode(acc:GetAttributes()))
	for _, c in acc:GetDescendants() do
		local extra = ""
		if c:IsA("BasePart") then
			extra = string.format(" size %s cc=%s cq=%s ct=%s an=%s ms=%s mat=%s fid=%s usepc=%s cf=%s", fmt(c.Size), tostring(c.CanCollide), tostring(c.CanQuery), tostring(c.CanTouch), tostring(c.Anchored), tostring(c.Massless), c.Material.Name, c:IsA("UnionOperation") and c.CollisionFidelity.Name or "-", c:IsA("UnionOperation") and tostring(c.UsePartColor) or "-", fmt(c.Position))
		elseif c:IsA("Attachment") then
			extra = " cf " .. fmt(c.CFrame.Position) .. " world " .. fmt(c.WorldPosition)
		elseif c:IsA("RigidConstraint") then
			extra = " A0 " .. tostring(c.Attachment0 and c.Attachment0:GetFullName()) .. " A1 " .. tostring(c.Attachment1 and c.Attachment1:GetFullName()) .. " enabled " .. tostring(c.Enabled)
		end
		table.insert(out, "   " .. c.ClassName .. " " .. c.Name .. extra)
	end
end
local rig = workspace.Map.Hub.People.Fairgoer1
dump(rig.KnitHat, rig)
local ch = game:GetService("ServerStorage").SeasonParked:GetChildren()
for _, c in ch do
	if c.Name == "CostumeHat" then
		table.insert(out, "CostumeHat ParkedFrom=" .. tostring(c:GetAttribute("ParkedFrom")) .. " ShowWhen=" .. tostring(c:GetAttribute("ShowWhen")))
	end
end
-- head attachments
for _, a in rig.Head:GetChildren() do
	if a:IsA("Attachment") then table.insert(out, "Head att " .. a.Name .. " " .. fmt(a.CFrame.Position)) end
end
-- humanoid root attach
table.insert(out, "HRP children: " .. table.concat((function() local t = {} for _, c in rig.HumanoidRootPart:GetChildren() do table.insert(t, c.Name .. ":" .. c.ClassName) end return t end)(), ", "))
-- AnimationConstraint example
local ac = rig.UpperTorso:FindFirstChildOfClass("AnimationConstraint")
if ac then table.insert(out, "UpperTorso AnimationConstraint " .. ac.Name .. " A0 " .. tostring(ac.Attachment0 and ac.Attachment0:GetFullName()) .. " A1 " .. tostring(ac.Attachment1 and ac.Attachment1:GetFullName()) .. " MaxForce " .. ac.MaxForce .. " MaxTorque " .. ac.MaxTorque .. " IsKinematic " .. tostring(ac.IsKinematic)) end
for _, d in rig:GetDescendants() do
	if d:IsA("AnimationConstraint") then
		table.insert(out, "AC " .. d.Parent.Name .. "." .. d.Name .. " kin=" .. tostring(d.IsKinematic) .. " F=" .. d.MaxForce .. " T=" .. d.MaxTorque)
	end
end
return table.concat(out, "\n")
