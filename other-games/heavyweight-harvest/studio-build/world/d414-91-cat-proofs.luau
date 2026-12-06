assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d414-91-cat-proofs.luau (world-builder, giant-pumpkin v2 Drop 4.1.4 "Marmalade's rounds", report 209; Edit via execute_luau; reads the world d414-90-cat-install.luau built; changes nothing: its only writes are scratch clones and probes
-- that are made and destroyed inside ONE non-yielding block, so an Alt+P can never see them). Four proofs, each from the PLACED marks (the CatMark Attachments), not from a table:
--   1 floors      every mark's floor ray (d41-90's: from y 8 down 20 studs, the people left out, CanCollide respected) hits y 1.00 (CAT_SEAT and CAT_LOAF: the Counter at 4.00), on the part the mark sits under
--   2 corridors   report 206's method along every leg of every round (lantern, cornyard, wash, each from CAT_LAND to CAT_TAKEOFF): 5 heights (y 1.1 to 4.0) x 5 offsets across his 1.4-stud width, every part counting (CanCollide
--                 ignored; the ray is cast again past each hit until it meets nothing more). Allowed: LanternPost_06.Post on the lantern round's A2 > A3 (the intended rub) and the invisible PlannerGuards.Guard_LanternPost_06
--                 (CanQuery false: a ray cannot meet it, so the marks inside its box are listed instead)
--   3 clones      a clone of the template at CAT_SEAT, CAT_LAND, CAT_LOAF and (report 209b) CAT_TAKEOFF meets 0 Map parts (the rest pose only: the POSED hop up is world/d414-92-cat-hopup-sweep.luau): GetPartsInPart on a probe of each of his eight parts (its oriented box shrunk 0.05 on every face: a probe that only touches a face counts as a hit, and
--                 GetPartBoundsInBox tests bounding boxes only, luau-notes), plus a separating-axis test of the same boxes against every visible Map part with CanQuery false (a spatial query cannot see those: the stall's mat, say); the clone is
--                 destroyed. A control proves the test can fail: the clone sunk 0.5 into the counter must meet the Counter.
--   4 soles       the Host's soles at the seven FairLife marks (buglist #109), simulated as FairLife.poseOn places her on a parentless clone: lift = pivot.Y - bounding box bottom at home, pose = the mark's top + lift; her soles must be 1.00 +- 0.01
-- Prints one line per leg and a count of FAILs; "PROOFS: all pass" or "PROOFS: n FAIL".
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local V3 = Vector3.new
assert(not RunService:IsRunning(), "Studio is running: Edit only")
local out: { string } = {}
local fails = 0
local function say(s: string)
	table.insert(out, s)
end
local function fail(s: string)
	fails += 1
	table.insert(out, "FAIL " .. s)
end
local ROUTES = {
	{ name = "lantern", ids = { "CAT_A1", "CAT_A2", "CAT_A3", "CAT_A4", "CAT_A5", "CAT_A6", "CAT_A7", "CAT_TAKEOFF" } },
	{ name = "cornyard", ids = { "CAT_B1", "CAT_B2", "CAT_B3", "CAT_B4", "CAT_B5", "CAT_B6", "CAT_TAKEOFF" } },
	{ name = "wash", ids = { "CAT_C1", "CAT_TAKEOFF" } },
}
local HEIGHTS = { 1.1, 1.825, 2.55, 3.275, 4.0 }
local OFFSETS = { -0.7, -0.35, 0, 0.35, 0.7 }
local POST, GUARD = "Workspace.Map.Hub.Decor.LanternPost_06.Post", "Workspace.Map.PlannerGuards.Guard_LanternPost_06"
local HOST_MARKS = {
	"Map/Patches/Patch1/Gate/HostMark",
	"Map/Patches/Patch2/Gate/HostMark",
	"Map/Patches/Patch3/Gate/HostMark",
	"Map/Patches/Patch4/Gate/HostMark",
	"Map/Patches/Patch5/Gate/HostMark",
	"Map/Patches/Patch6/Gate/HostMark",
	"Map/Hub/Podium/PodiumMark",
}
local function resolve(path: string): Instance?
	local cur: Instance? = workspace
	for seg in string.gmatch(path, "[^/]+") do
		cur = if cur then cur:FindFirstChild(seg) else nil
	end
	return cur
end
local marks: { [string]: Attachment } = {}
for _, inst in CS:GetTagged("CatMark") do
	if inst:IsA("Attachment") then
		marks[tostring(inst:GetAttribute("MarkId"))] = inst
	end
end
local nMarks = 0
for _ in marks do
	nMarks += 1
end
say(string.format("CatMark attachments found: %d (21 expected)", nMarks))
if nMarks ~= 21 then
	fail("the world holds " .. nMarks .. " CatMark attachments, not 21")
end
local function markCF(id: string): CFrame
	return assert(marks[id], "no CatMark " .. id).WorldCFrame
end

-- ------------------------------------------------------------------------------------------------ 1 floors
local function floorRay(x: number, z: number): RaycastResult?
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex: { Instance } = {}
	local people = resolve("Map/Hub/People")
	if people then
		table.insert(ex, people)
	end
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = true
	return workspace:Raycast(V3(x, 8, z), V3(0, -20, 0), rp)
end
do
	local ids: { string } = {}
	for id in marks do
		table.insert(ids, id)
	end
	table.sort(ids)
	local at1, at4, byPart = 0, 0, {}
	for _, id in ids do
		local att = marks[id]
		local w = att.WorldCFrame
		local hit = floorRay(w.X, w.Z)
		local wantY = w.Y
		if hit == nil then
			fail(id .. ": the floor ray hits nothing")
		else
			local y = hit.Position.Y
			local name = hit.Instance.Name
			byPart[name] = (byPart[name] or 0) + 1
			if math.abs(y - wantY) > 0.005 then
				fail(string.format("%s: the floor ray hits %s at y %.4f, the mark is at y %.4f", id, hit.Instance:GetFullName(), y, wantY))
			elseif math.abs(y - 1.0) <= 0.005 and (name == "WestYard" or name == "GreenFloor") then
				at1 += 1
			elseif math.abs(y - 4.0) <= 0.005 and name == "Counter" and (id == "CAT_SEAT" or id == "CAT_LOAF") then
				at4 += 1
			else
				fail(string.format("%s: the floor ray hits %s at y %.4f (want WestYard or GreenFloor at 1.00, the Counter at 4.00 for the seat and the loaf)", id, hit.Instance:GetFullName(), y))
			end
			if att.Parent == nil or not att.Parent:IsA("BasePart") then
				fail(id .. " is not under a part")
			elseif att.Parent ~= hit.Instance and not ((att.Parent.Name == "WestYard" or att.Parent.Name == "GreenFloor") and (name == "WestYard" or name == "GreenFloor")) then
				fail(string.format("%s sits under %s, its ray hits %s", id, att.Parent:GetFullName(), hit.Instance:GetFullName()))
			end
		end
	end
	local parts = {}
	for name, n in byPart do
		table.insert(parts, name .. " " .. n)
	end
	table.sort(parts)
	say(string.format("1 floors: %d marks; %d floor rays at y 1.00 on WestYard/GreenFloor, %d at y 4.00 on the Counter; by part: %s", #ids, at1, at4, table.concat(parts, ", ")))
	if at1 ~= 19 or at4 ~= 2 then
		fail(string.format("expected 19 floor rays at 1.00 and 2 at 4.00, got %d and %d", at1, at4))
	end
end

-- ------------------------------------------------------------------------------------------------ 2 corridors
-- every instance one ray meets between origin and origin + dir: cast again with each hit excluded, until nothing more
local function rayAll(origin: Vector3, dir: Vector3): { Instance }
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.RespectCanCollide = false
	local excluded: { Instance } = {}
	local found: { Instance } = {}
	for _ = 1, 24 do
		rp.FilterDescendantsInstances = excluded
		local hit = workspace:Raycast(origin, dir, rp)
		if hit == nil then
			break
		end
		table.insert(found, hit.Instance)
		table.insert(excluded, hit.Instance)
	end
	return found
end
local function insideBox(part: BasePart, p: Vector3): boolean
	local r = part.CFrame:PointToObjectSpace(p)
	local h = part.Size / 2
	return math.abs(r.X) <= h.X and math.abs(r.Y) <= h.Y and math.abs(r.Z) <= h.Z
end
do
	local legs, rays, allowedHits, strays = 0, 0, 0, 0
	for _, route in ROUTES do
		local from = "CAT_LAND"
		for _, to in route.ids do
			local p, q = markCF(from).Position, markCF(to).Position
			local flat = V3(q.X - p.X, 0, q.Z - p.Z)
			local len = flat.Magnitude
			local label = string.format("%s %s>%s", route.name, (string.gsub(from, "CAT_", "")), (string.gsub(to, "CAT_", "")))
			if len < 0.01 then
				fail(label .. " has no length")
			else
				local u = flat / len
				local side = V3(-u.Z, 0, u.X)
				local hits: { [string]: number } = {}
				local n = 0
				for _, h in HEIGHTS do
					for _, o in OFFSETS do
						n += 1
						for _, inst in rayAll(V3(p.X, h, p.Z) + side * o, flat) do
							local path = inst:GetFullName()
							hits[path] = (hits[path] or 0) + 1
						end
					end
				end
				legs += 1
				rays += n
				local names = {}
				for path, c in hits do
					local isRub = path == POST and route.name == "lantern" and from == "CAT_A2" and to == "CAT_A3"
					local verdict = if isRub then "the intended rub" elseif path == GUARD then "the planner guard, by design" else "UNEXPECTED"
					if verdict == "UNEXPECTED" then
						strays += 1
						fail(string.format("%s meets %s (%d of %d rays)", label, path, c, n))
					else
						allowedHits += 1
					end
					table.insert(names, string.format("%s x%d (%s)", (string.gsub(path, "^Workspace%.Map%.", "")), c, verdict))
				end
				table.sort(names)
				say(string.format("   %-18s %.2f studs, %d rays: %s", label, len, n, if #names == 0 then "meets nothing" else table.concat(names, "; ")))
			end
			from = to
		end
	end
	say(string.format("2 corridors: %d legs, %d rays (5 heights y 1.1-4.0 x 5 offsets across 1.4 studs, every part counting); %d allowed meets (the rub), %d unexpected", legs, rays, allowedHits, strays))
	local guard = resolve("Map/PlannerGuards/Guard_LanternPost_06")
	if guard and guard:IsA("BasePart") then
		local inside = {}
		for id, att in marks do
			if insideBox(guard :: BasePart, att.WorldCFrame.Position + V3(0, 2, 0)) then
				table.insert(inside, (string.gsub(id, "CAT_", "")))
			end
		end
		table.sort(inside)
		say(string.format("   the guard (CanQuery %s, CanCollide %s) holds the marks at 2 studs up: %s (report 206: A1-A6, the lantern round runs inside it by design)", tostring((guard :: BasePart).CanQuery), tostring((guard :: BasePart).CanCollide), table.concat(inside, " ")))
	end
end

-- ------------------------------------------------------------------------------------------------ 3 clones
-- separating axes of two oriented boxes: the minimal overlap in studs (0 where they are apart; report 209b: the depth, not only whether)
local function overlapDepth(cfA: CFrame, sA: Vector3, cfB: CFrame, sB: Vector3): number
	local hA, hB = sA / 2, sB / 2
	local A = { cfA.RightVector, cfA.UpVector, cfA.LookVector }
	local B = { cfB.RightVector, cfB.UpVector, cfB.LookVector }
	local t = cfB.Position - cfA.Position
	local axes: { Vector3 } = {}
	for _, v in A do
		table.insert(axes, v)
	end
	for _, v in B do
		table.insert(axes, v)
	end
	for _, a in A do
		for _, b in B do
			local c = a:Cross(b)
			if c.Magnitude > 1e-6 then
				table.insert(axes, c.Unit)
			end
		end
	end
	local best = math.huge
	for _, L in axes do
		local rA = hA.X * math.abs(A[1]:Dot(L)) + hA.Y * math.abs(A[2]:Dot(L)) + hA.Z * math.abs(A[3]:Dot(L))
		local rB = hB.X * math.abs(B[1]:Dot(L)) + hB.Y * math.abs(B[2]:Dot(L)) + hB.Z * math.abs(B[3]:Dot(L))
		local overlap = rA + rB - math.abs(t:Dot(L))
		if overlap <= 0 then
			return 0
		end
		best = math.min(best, overlap)
	end
	return best
end
do
	local people = assert(resolve("Map/Hub/People"), "no Hub.People")
	local template = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("People") and RS.Assets.People:FindFirstChild("Marmalade")
	if template == nil then
		fail("3 clones: no ReplicatedStorage.Assets.People.Marmalade to clone")
	else
		local oldCat = resolve("Map/Hub/SeedStall/Marmalade") -- today's 3-part cat sits on the seat: while it is home it is the thing being replaced, so it is not counted against the clone
		-- the visible Map parts a spatial query cannot see (CanQuery false), once
		local quiet: { BasePart } = {}
		for _, d in workspace.Map:GetDescendants() do
			if d:IsA("BasePart") and not d.CanQuery and d.Transparency < 1 and not (oldCat and d:IsDescendantOf(oldCat)) and not d:IsDescendantOf(people) then
				table.insert(quiet, d)
			end
		end
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { workspace.Map }
		local function meets(clone: Model): ({ string }, number, { string })
			local names: { string } = {}
			local allowed: { string } = {}
			local probes = 0
			for _, part in clone:GetChildren() do
				if part:IsA("BasePart") then
					local probe = Instance.new("Part")
					probe.Anchored = true
					probe.CanCollide = false
					probe.Transparency = 1
					probe.Size = part.Size - V3(0.1, 0.1, 0.1)
					probe.CFrame = part.CFrame
					probe.Parent = workspace
					local hits = workspace:GetPartsInPart(probe, params)
					probe:Destroy()
					probes += 1
					for _, h in hits do
						if oldCat == nil or not h:IsDescendantOf(oldCat) then
							if h:GetFullName() == GUARD then
								-- the invisible planner guard keeps PLAYERS off his round; a client-local cat touching its edge is by design (as in the corridors)
								table.insert(allowed, string.format("%s meets the planner guard by design, %.2f studs deep (box)", part.Name, overlapDepth(part.CFrame, part.Size, h.CFrame, h.Size)))
							else
								table.insert(names, part.Name .. " meets " .. h:GetFullName())
							end
						end
					end
					for _, other in quiet do
						if (other.Position - part.Position).Magnitude <= (other.Size.Magnitude + part.Size.Magnitude) / 2 and overlapDepth(part.CFrame, part.Size - V3(0.1, 0.1, 0.1), other.CFrame, other.Size) > 0 then
							table.insert(names, part.Name .. " meets (CanQuery false) " .. other:GetFullName())
						end
					end
				end
			end
			return names, probes, allowed
		end
		local results: { string } = {}
		local ok, err = pcall(function()
			for _, id in { "CAT_SEAT", "CAT_LAND", "CAT_LOAF", "CAT_TAKEOFF" } do
				local clone = template:Clone() :: Model
				clone.Name = "D414ProofClone"
				clone.Parent = workspace
				clone:PivotTo(markCF(id))
				local got = clone:GetPivot()
				if (got.Position - markCF(id).Position).Magnitude > 0.001 then
					fail(id .. ": the clone's pivot did not land on the mark")
				end
				local names, probes, allowed = meets(clone)
				clone:Destroy()
				table.insert(results, string.format("%s: %d probes, %d Map parts met%s%s", id, probes, #names, if #names > 0 then " (" .. table.concat(names, "; ") .. ")" else "", if #allowed > 0 then " [allowed: " .. table.concat(allowed, "; ") .. "]" else ""))
				if #names > 0 then
					fail(id .. ": the clone meets " .. table.concat(names, "; "))
				end
			end
			-- the control: sunk 0.5 into the counter, the clone must meet the Counter
			local clone = template:Clone() :: Model
			clone.Name = "D414ProofClone"
			clone.Parent = workspace
			clone:PivotTo(markCF("CAT_SEAT") * CFrame.new(0, -0.5, 0))
			local names, probes = meets(clone)
			clone:Destroy()
			local sawCounter = false
			for _, n in names do
				if string.find(n, "SeedStall.Counter", 1, true) then
					sawCounter = true
				end
			end
			table.insert(results, string.format("control (the seat pose sunk 0.5 into the counter): %d probes, %d meets, Counter %s", probes, #names, if sawCounter then "met" else "NOT met"))
			if not sawCounter then
				fail("the control did not meet the Counter: the overlap test cannot fail")
			end
		end)
		local stray = workspace:FindFirstChild("D414ProofClone")
		while stray do
			stray:Destroy()
			stray = workspace:FindFirstChild("D414ProofClone")
		end
		if not ok then
			fail("3 clones raised: " .. tostring(err))
		end
		say(string.format("3 clones (GetPartsInPart on boxes shrunk 0.05 per face; %d visible CanQuery-false Map parts also tested by separating axes): %s", #quiet, table.concat(results, " | ")))
	end
end

-- ------------------------------------------------------------------------------------------------ 4 soles
do
	local host = resolve("Map/Hub/People/Host")
	if host == nil or not host:IsA("Model") then
		fail("4 soles: no Hub.People.Host")
	else
		local clone = (host :: Model):Clone() -- parentless: nothing in the world moves
		local pivot = clone:GetPivot()
		local boxCF, boxSize = clone:GetBoundingBox()
		local lift = pivot.Position.Y - (boxCF.Position.Y - boxSize.Y / 2) -- FairLife.setup
		local rows = {}
		for _, path in HOST_MARKS do
			local mark = resolve(path)
			if mark == nil or not mark:IsA("BasePart") then
				fail("4 soles: no " .. path)
			else
				local m = mark :: BasePart
				-- FairLife.poseOn
				local top = m.Position + V3(0, m.Size.Y / 2 + lift, 0)
				local look = V3(m.CFrame.LookVector.X, 0, m.CFrame.LookVector.Z)
				clone:PivotTo(if look.Magnitude < 0.01 then CFrame.new(top) else CFrame.lookAt(top, top + look))
				local soleY = math.huge
				for _, n in { "RightFoot", "LeftFoot" } do
					local foot = clone:FindFirstChild(n) :: BasePart
					soleY = math.min(soleY, foot.Position.Y - foot.Size.Y / 2)
				end
				local floorHit = floorRay(m.Position.X, m.Position.Z)
				local floorY = if floorHit then floorHit.Position.Y else 0 / 0
				local label = (string.gsub((string.gsub(path, "^Map/", "")), "/Gate/HostMark", ""))
				table.insert(rows, string.format("%s soles %.4f (floor %.4f, mark top %.4f)", label, soleY, floorY, m.Position.Y + m.Size.Y / 2))
				if math.abs(soleY - 1.0) > 0.01 or math.abs(soleY - floorY) > 0.01 then
					fail(string.format("4 soles: %s: her soles stand at y %.4f over a floor at %.4f", path, soleY, floorY))
				end
			end
		end
		clone:Destroy()
		say(string.format("4 soles: lift %.4f; %s", lift, table.concat(rows, "; ")))
	end
end

if workspace:FindFirstChild("D414ProofClone") or workspace:FindFirstChild("D414Temp") then
	fail("a scratch instance is left in the Workspace")
end
say(if fails == 0 then "PROOFS: all pass" else "PROOFS: " .. fails .. " FAIL")
return table.concat(out, "\n")
