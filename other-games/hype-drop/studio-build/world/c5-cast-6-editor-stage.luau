assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 6: WRITE (temporary move). The Clip Editor only accepts a rig that is in Workspace (it ignored
-- Assets.Rigs.Hoopla and even Assets.Rigs.Volt when selected under ReplicatedStorage). So the two TEMPLATES themselves (not clones, so the
-- editor's RBX_ANIMSAVES entry and the AnimSaves pointer it writes point at the template, as Volt's do) move to Workspace for the editor
-- session, clear of the Map (Map parts span x -128..128, z -120..100.5): HOOPLA at (-4, 0, 160), KNOX at (4, 0, 160), both still facing
-- +Z. A later chunk puts them back into Assets.Rigs at the pivot they had (origin, facing +Z) and checks nothing else changed.
local rigs = game.ReplicatedStorage.Assets.Rigs
local SPOTS = { Hoopla = Vector3.new(-4, 0, 160), Knox = Vector3.new(4, 0, 160) }
local out = {}
for name, spot in SPOTS do
	local rig = rigs:FindFirstChild(name) or workspace:FindFirstChild(name)
	assert(rig and rig:IsA("Model"), name .. " template missing")
	local rotation = rig:GetPivot().Rotation
	rig.Parent = workspace
	rig:PivotTo(CFrame.new(spot) * rotation)
	table.insert(out, string.format("%s -> %s, pivot %s, Root.LookVector %s", name, rig:GetFullName(), tostring(rig:GetPivot().Position), tostring(rig.PrimaryPart.CFrame.LookVector)))
end
return table.concat(out, "\n")
