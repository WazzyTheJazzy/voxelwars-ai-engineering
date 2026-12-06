assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-40-inspect-union-parts.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit, READ ONLY): the parts the d5-39 walk family still crosses after the patch blockers:
-- FestivalField.PrizeRaceBoard.Posts, WeekRaceBoard.Posts, Entrance.FarmGate.Posts, Hub.Decor.BuntingPoleColliders, the four Hub.Decor lantern posts, Hub.RecordsBoard parts.
-- For each: class, size, position, collision and render fidelity, CanCollide, CanQuery, attributes D4 and ShowWhen, parent; and for a union a coarse map of what is SOLID to the physics (a probe part overlapping test through GetPartsInPart,
-- 0.5-stud cells over the footprint, rows printed north to south, # solid . free), so a Box-fidelity hull spanning a gap shows as a filled gap.
local map = workspace.Map
local out = {}
local function find(path: string): Instance?
	local cur: Instance? = map
	for _, name in string.split(path, ".") do
		cur = if cur then cur:FindFirstChild(name) else nil
	end
	return cur
end
local probe = Instance.new("Part")
probe.Name = "D5Probe"
probe.Anchored = true
probe.CanCollide = true
probe.Transparency = 1
probe.Size = Vector3.new(0.3, 0.3, 0.3)
probe.Parent = workspace
local function solidMap(p: BasePart, y: number): string
	local lo, hi = p.Position - p.Size / 2, p.Position + p.Size / 2
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { p }
	op.RespectCanCollide = false
	local rows = {}
	local z = hi.Z - 0.25
	while z > lo.Z do
		local row = {}
		local x = lo.X + 0.25
		while x < hi.X do
			probe.Position = Vector3.new(x, y, z)
			local hits = workspace:GetPartsInPart(probe, op)
			table.insert(row, if #hits > 0 then "#" else ".")
			x += 0.5
		end
		table.insert(rows, table.concat(row))
		z -= 0.5
	end
	return table.concat(rows, "\n      ")
end
local paths = {
	"FestivalField.PrizeRaceBoard.Posts",
	"FestivalField.WeekRaceBoard.Posts",
	"FestivalField.Entrance.FarmGate.Posts",
	"Hub.Decor.BuntingPoleColliders",
	"Hub.Decor.LanternPost_01.Post",
	"Hub.Decor.LanternPost_04.Post",
	"Hub.RecordsBoard.BoardFace",
	"Hub.RecordsBoard.BoardFrame",
	"Hub.RecordsBoard.RecordsBoardRearFill",
}
for _, path in paths do
	local inst = find(path)
	if not inst or not inst:IsA("BasePart") then
		table.insert(out, `{path}: {if inst then inst.ClassName else "MISSING"}`)
	else
		local p = inst :: BasePart
		local fid = if p:IsA("TriangleMeshPart") then `collision {p.CollisionFidelity.Name} render {p.RenderFidelity.Name}` else "n/a (plain part)"
		table.insert(out, string.format("%s: %s size (%.2f, %.2f, %.2f) at (%.2f, %.2f, %.2f) rot Y %.0f; %s; CanCollide %s CanQuery %s CanTouch %s; D4 %s ShowWhen %s; parent %s", path, p.ClassName, p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, select(2, p.CFrame:ToOrientation()) * 180 / math.pi, fid, tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p:GetAttribute("D4")), tostring(p:GetAttribute("ShowWhen")), p.Parent and p.Parent.Name or "nil"))
		if p:IsA("UnionOperation") and p.Size.X < 20 and p.Size.Z < 20 then
			table.insert(out, "      " .. solidMap(p, p.Position.Y - p.Size.Y / 2 + 1.5))
		end
	end
end
probe:Destroy()
table.insert(out, "Workspace.D5Probe left: " .. tostring(workspace:FindFirstChild("D5Probe") ~= nil))
return table.concat(out, "\n")
