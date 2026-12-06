assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-96-fairgoer4.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau): report 122 #2 (LOW). Hub.People.Fairgoer4 stood at (-14, 4.19, -43), 1.5 studs from the North Walk's centre line (z -41.5),
-- and his UpperTorso and LowerTorso collide, so a character walking the centre line climbed him.
--   1. UpperTorso.CanCollide and LowerTorso.CanCollide true -> false (his other parts already do not collide; the hat/scarf Handle does not either).
--   2. Hub.People.Fairgoer4:PivotTo the same rotation at (-12.5, 4.1924228668212891, -45.5): beside the Records Board's east end (the board's frame spans x -29..-15, z -47..-44.5, its face looks to +Z, the
--      walk), 4 studs north of the centre line, in the 5-stud pocket between the frame and Patch2's lantern post (x -9..-8). Client.FairLife reads the model's pivot at init as his home (setup: home = model:GetPivot()),
--      turns him about it to watch a landing and returns him to it; the Content.Attributes.Home label ("Board") is declared and never read; no server script touches the People rigs: the Edit pivot IS his runtime place.
-- Asserts the old values first (a rig somebody already changed is never recorded as the original). Undo: world/d4-97-undo-fairgoer4.luau (the old values are hard-coded there).
local OLD = CFrame.new(-14, 4.1924228668212891, -43, 0.35112342238426208, 0, 0.936329185962677, 0, 1, 0, -0.936329185962677, 0, 0.35112348198890686)
local NEW = CFrame.new(-12.5, 4.1924228668212891, -45.5) * OLD.Rotation
local people = workspace:WaitForChild("Map"):WaitForChild("Hub"):WaitForChild("People")
local f4 = people:WaitForChild("Fairgoer4") :: Model
local upper = f4:WaitForChild("UpperTorso") :: BasePart
local lower = f4:WaitForChild("LowerTorso") :: BasePart
local function same(a: CFrame, b: CFrame): boolean
	return (a.Position - b.Position).Magnitude < 0.001 and a.LookVector:Dot(b.LookVector) > 0.99999 and a.UpVector:Dot(b.UpVector) > 0.99999
end
assert(same(f4:GetPivot(), OLD), "Fairgoer4 is not at his Drop 4 place: " .. tostring(f4:GetPivot().Position))
assert(upper.CanCollide and lower.CanCollide, "a torso already does not collide")
local rel: { [BasePart]: CFrame } = {}
for _, d in f4:GetDescendants() do
	if d:IsA("BasePart") then
		rel[d] = OLD:ToObjectSpace(d.CFrame)
	end
end
upper.CanCollide = false
lower.CanCollide = false
f4:PivotTo(NEW)
task.wait()
assert(not upper.CanCollide and not lower.CanCollide, "torsos still collide")
assert(same(f4:GetPivot(), NEW), "the pivot did not take")
local worst = 0
for part, r in rel do
	worst = math.max(worst, (NEW:ToObjectSpace(part.CFrame).Position - r.Position).Magnitude)
end
assert(worst < 0.001, "the rig came apart: " .. worst)
local colliding = {}
for _, d in f4:GetDescendants() do
	if d:IsA("BasePart") and d.CanCollide then
		table.insert(colliding, d.Name)
	end
end
assert(#colliding == 0, "still colliding: " .. table.concat(colliding, ", "))
-- what stands in his box now
local bbCF, bbSize = f4:GetBoundingBox()
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = { f4 }
op.RespectCanCollide = false
local near = {}
for _, p in workspace:GetPartBoundsInBox(bbCF, bbSize, op) do
	if p ~= workspace.Terrain then
		table.insert(near, `{(p:GetFullName():gsub("^Workspace%.Map%.", ""))} (cc {tostring(p.CanCollide)})`)
	end
end
table.sort(near)
local frame = workspace.Map.Hub.RecordsBoard:FindFirstChild("BoardFrame") :: BasePart?
local post = workspace.Map.Patches.Patch2.Decor.LanternPost_02.Post :: BasePart
local function planGap(p: BasePart): number -- plan distance from the new pivot to the part's oriented box (the frame is turned 90 degrees)
	local rel = p.CFrame:PointToObjectSpace(Vector3.new(NEW.X, p.Position.Y, NEW.Z))
	local dx = math.max(math.abs(rel.X) - p.Size.X / 2, 0)
	local dz = math.max(math.abs(rel.Z) - p.Size.Z / 2, 0)
	return math.sqrt(dx * dx + dz * dz)
end
return table.concat({
	string.format("Fairgoer4 pivot (%.3f, %.4f, %.3f) -> (%.3f, %.4f, %.3f), same rotation (look %.3f, 0, %.3f); rig relative offsets kept (worst drift %.5f)", OLD.X, OLD.Y, OLD.Z, f4:GetPivot().X, f4:GetPivot().Y, f4:GetPivot().Z, f4:GetPivot().LookVector.X, f4:GetPivot().LookVector.Z, worst),
	"UpperTorso.CanCollide false, LowerTorso.CanCollide false; colliding parts in the rig: none",
	string.format("bounding box centre (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f)", bbCF.Position.X, bbCF.Position.Y, bbCF.Position.Z, bbSize.X, bbSize.Y, bbSize.Z),
	string.format("pivot to the Records Board frame (plan) %.2f, to Patch2's west lantern post %.2f; distance to the walk's centre line z -41.5: %.2f", if frame then planGap(frame) else -1, planGap(post), math.abs(NEW.Z + 41.5)),
	"queryable parts overlapping his box: " .. (if #near == 0 then "none" else table.concat(near, ", ")),
}, "\n")
