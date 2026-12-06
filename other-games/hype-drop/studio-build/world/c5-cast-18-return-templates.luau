assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 18: WRITE. Ends the Clip Editor session's temporary move (chunk 6): Workspace.Hoopla and Workspace.Knox
-- (the templates themselves) go back into ReplicatedStorage.Assets.Rigs at the pivot they were built with (origin, turned 180 degrees about Y so
-- they face +Z), every Bone.Transform is reset to identity (the editor poses the rig it is open on), and the editor selection is cleared.
-- The RBX_ANIMSAVES entries the editor made ("Hoopla", "Knox") keep pointing at the same instances, and each template's AnimSaves keeps pointing
-- at its entry, as Rigs.Volt's do. Run only after the Clip Editor is closed (from the ribbon).
local rigs = game.ReplicatedStorage.Assets.Rigs
game:GetService("Selection"):Set({})
local out = {}
for _, name in { "Hoopla", "Knox" } do
	local rig = workspace:FindFirstChild(name)
	if not rig then
		rig = rigs:FindFirstChild(name)
		assert(rig, name .. " is neither in Workspace nor in Assets.Rigs")
	end
	assert(rig:IsA("Model") and rig.PrimaryPart and rig.PrimaryPart.Name == "Root", name .. " is not the template")
	local reset = 0
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") and d.Transform ~= CFrame.identity then
			d.Transform = CFrame.identity
			reset += 1
		end
	end
	rig:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	rig.Parent = rigs
	local entry = game.ServerStorage.RBX_ANIMSAVES:FindFirstChild(name)
	table.insert(out, string.format("%s -> %s, pivot %s, Root.LookVector %s, bones reset %d, AnimSaves -> %s, entry %s -> %s",
		name, rig:GetFullName(), tostring(rig:GetPivot().Position), tostring(rig.PrimaryPart.CFrame.LookVector), reset,
		rig.AnimSaves.Value and rig.AnimSaves.Value:GetFullName() or "nil", entry and entry:GetFullName() or "none",
		entry and entry.Value and entry.Value:GetFullName() or "nil"))
end
return table.concat(out, "\n")
