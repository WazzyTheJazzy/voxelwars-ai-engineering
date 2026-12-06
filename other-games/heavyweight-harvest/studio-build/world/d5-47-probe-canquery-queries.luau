assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- read-only: does each query type see a CanQuery=false, CanCollide=true part? (d5-47-probe-canquery-queries.luau, world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau)
-- Result when it ran (against FairPaths.TrailFence_North, CanQuery false, CanCollide true): Raycast, Raycast with RespectCanCollide, Blockcast, GetPartBoundsInBox and GetPartsInPart ALL return it in Edit mode, so every
-- measurement of d4-98 and d4-99 counts the blockers without a CanQuery switch. (In a play session CanQuery false is the engine's own rule; no play session was run.)
local fence = workspace.Map.FairPaths.TrailFence_North
local out = {}
table.insert(out, string.format("TrailFence_North CanQuery %s CanCollide %s", tostring(fence.CanQuery), tostring(fence.CanCollide)))
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = {}
local r = workspace:Raycast(Vector3.new(8, 3, -44), Vector3.new(0, 0, -10), rp)
table.insert(out, "Raycast from (8, 3, -44) to -z: " .. (if r then `{r.Instance.Name} at z {string.format("%.2f", r.Position.Z)}` else "no hit"))
rp.RespectCanCollide = true
r = workspace:Raycast(Vector3.new(8, 3, -44), Vector3.new(0, 0, -10), rp)
table.insert(out, "Raycast RespectCanCollide: " .. (if r then `{r.Instance.Name} at z {string.format("%.2f", r.Position.Z)}` else "no hit"))
local b = workspace:Blockcast(CFrame.new(8, 3.5, -43), Vector3.new(2, 5, 2), Vector3.new(0, 0, -10), rp)
table.insert(out, "Blockcast RespectCanCollide: " .. (if b then `{b.Instance.Name} at z {string.format("%.2f", b.Position.Z)}` else "no hit"))
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = {}
local names = {}
for _, p in workspace:GetPartBoundsInBox(CFrame.new(8, 3, -46.5), Vector3.new(1, 1, 1), op) do
	table.insert(names, p.Name)
end
table.insert(out, "GetPartBoundsInBox at (8, 3, -46.5): " .. table.concat(names, ", "))
local probe = Instance.new("Part")
probe.Size = Vector3.new(1, 1, 1)
probe.CFrame = CFrame.new(8, 3, -46.5)
probe.Anchored = true
probe.Parent = workspace
local hits = {}
for _, p in workspace:GetPartsInPart(probe, op) do
	table.insert(hits, p.Name)
end
probe:Destroy()
table.insert(out, "GetPartsInPart at (8, 3, -46.5): " .. table.concat(hits, ", "))
return table.concat(out, "\n")
