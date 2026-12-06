assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d52-02-lantern-faces-proof.luau (world-builder, giant-pumpkin v2 Drop 5.2, drills D42.1 and D42.2 of report 260 section 11: the geometry proof of world/d52-01-lantern-faces.luau; Edit via execute_luau, ONE chunk)
-- Proves, in Edit, that the twelve unions of d52-01 sit on the pumpkin's real surface. Read-only on the game's own instances: it clones what it needs into workspace.D52ProofScratch and destroys that folder
-- in the same chunk, on success and on failure. It needs d52-01 applied (it refuses otherwise). Run it as one chunk; it yields twice (a union's CollisionFidelity setter applies only after a yield).
-- Why clones: workspace raycasts skip every part whose CanQuery is false, and the Pumpkin template's Body, Ribs and Face and the six unions are CanQuery false (report 261 issue #3). The clones get CanQuery true and
-- CollisionFidelity PreciseConvexDecomposition (a Box union answers a ray with its whole bounding box); every cast uses an Include filter, so nothing else in the place can answer.
-- What it proves, for each of the 40 grid positions (x 3..10, y 3..7) and each of the six designs, on BOTH Templates.LanternFaces and Assets.LanternFaces and on BOTH Pumpkin templates:
--   1. the template's front surface, a ray from z -6 toward +Z through the voxel's centre against Body, Ribs and Face, is at z = -3.5 + 0.5 * DEPTH (+-0.01): the DEPTH table is the real template, not only Pumpkin.json
--   2. that surface is flat under the whole voxel (nine casts, the centre and +-0.2 in x and y, agree to 0.01), so a cell sits on one voxel face and not across a step
--   3. a ray through a lit cell's centre first hits the union at z = -3.5 + 0.5 * DEPTH - 0.02 (+-0.01) and, from z +6 toward -Z, last at z = -3.5 + 0.5 * (DEPTH + 1) + 0.02 (+-0.01): the cell is a 0.54 cube on that voxel
--   4. a ray through an unlit position hits the union nowhere: the lit pattern is the design's, so the cell count is the design's (12, 12, 14, 12, 12, 8)
--   5. the cell's front is 0.01 to 0.03 in front of the template's surface at its column (expected 0.02): none floats off the pumpkin (more than 0.03 proud), none is buried (behind the surface)
--   6. the Templates and Assets unions are equal (CFrame, Size, FaceFit, look, flags, fidelity), and both Pumpkin templates stand in the frame the cells were authored in
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not (RunService:IsEdit() and not RunService:IsRunning()) then
	error("not in Edit, or a play session is running: wait, and never stop another agent's session", 0)
end
local lock = ServerStorage:GetAttribute("DevPlayLock")
if lock ~= nil then
	-- the scratch sits in Workspace for a moment: that is a write for the lock rule
	error("DevPlayLock is set by another agent (" .. tostring(lock) .. "): wait, and never set or clear a lock that is not yours", 0)
end
local SCRATCH = "D52ProofScratch"
if workspace:FindFirstChild(SCRATCH) ~= nil then
	error("workspace." .. SCRATCH .. " exists: scratch from a crashed run; destroy it and run again", 0)
end

-- ===== the spec (the same tables as d52-01) =====
local IDS = { "smile", "wink", "stars", "kitty", "wow", "sleepy" }
local EXPECTED_CELLS: { [string]: number } = { smile = 12, wink = 12, stars = 14, kitty = 12, wow = 12, sleepy = 8 }
local DESIGNS: { [string]: { string } } = {
	smile = { ".X....X.", ".X....X.", "........", "X......X", ".XXXXXX." },
	wink = { ".XX...X.", "......X.", "........", "X......X", ".XXXXXX." },
	stars = { ".X....X.", "XXX..XXX", ".X....X.", "..X..X..", "...XX..." },
	kitty = { "X......X", "XX....XX", "........", ".X.XX.X.", "..X..X.." },
	wow = { "XX....XX", "XX....XX", "........", "...XX...", "...XX..." },
	sleepy = { "X.X..X.X", ".X....X.", "........", "........", "...XX..." },
}
local DEPTH: { [number]: { number } } = {
	[7] = { 2, 2, 2, 1, 1, 2, 2, 2 },
	[6] = { 2, 1, 1, 0, 0, 1, 1, 2 },
	[5] = { 1, 1, 1, 0, 0, 1, 1, 1 },
	[4] = { 1, 1, 1, 0, 0, 1, 1, 1 },
	[3] = { 2, 1, 1, 0, 0, 1, 1, 2 },
}
local VOXEL = 0.5
local ORIGIN = Vector3.new(-3.5, 0, -3.5)
local MARGIN = 0.02 -- a cell is a voxel and this much on every side
local RAY_TOLERANCE = 0.01
local PROUD_MIN, PROUD_MAX = 0.01, 0.03
local FLAT_OFFSET = 0.2 -- the corner casts of the flatness test: inside the 0.5 voxel
local FACE_FIT, FACE_FIT_SURFACE = "FaceFit", "Surface"
local PLAIN_FACE_SIZE = Vector3.new(4, 2.5, 1.5)
local PLAIN_FACE_CENTRE = Vector3.new(0, 2.75, -2.75)

local function fmt(v: Vector3): string
	return string.format("(%.4f, %.4f, %.4f)", v.X, v.Y, v.Z)
end

local function nearV(a: Vector3, b: Vector3, tolerance: number): boolean
	return (a - b).Magnitude <= tolerance
end

-- how two unions (a Templates one and its Assets copy) differ in what the spec fixes
local function pairDifferences(a: Instance, b: Instance): { string }
	local why: { string } = {}
	if not (a:IsA("UnionOperation") and b:IsA("UnionOperation")) then
		table.insert(why, "not both unions")
		return why
	end
	local x, y = a :: UnionOperation, b :: UnionOperation
	if x.CFrame ~= y.CFrame then
		table.insert(why, "CFrame " .. tostring(x.CFrame) .. " vs " .. tostring(y.CFrame))
	end
	if x.Size ~= y.Size then
		table.insert(why, "Size " .. fmt(x.Size) .. " vs " .. fmt(y.Size))
	end
	if x:GetAttribute(FACE_FIT) ~= y:GetAttribute(FACE_FIT) then
		table.insert(why, "FaceFit " .. tostring(x:GetAttribute(FACE_FIT)) .. " vs " .. tostring(y:GetAttribute(FACE_FIT)))
	end
	if x.Material ~= y.Material or x.Color ~= y.Color or x.UsePartColor ~= y.UsePartColor or x.Transparency ~= y.Transparency then
		table.insert(why, "look differs")
	end
	if x.Anchored ~= y.Anchored or x.CanCollide ~= y.CanCollide or x.CanQuery ~= y.CanQuery or x.CanTouch ~= y.CanTouch or x.CastShadow ~= y.CastShadow then
		table.insert(why, "flags differ")
	end
	if x.CollisionFidelity ~= y.CollisionFidelity or x.RenderFidelity ~= y.RenderFidelity then
		table.insert(why, "fidelity differs")
	end
	return why
end

-- ===== the proof =====
local function prove(scratch: Folder): { string }
	local out: { string } = {}
	local failures: { string } = {}
	local function fail(message: string)
		table.insert(failures, message)
	end
	local function finish(): { string }
		table.insert(out, if #failures == 0 then "RESULT: PASS" else string.format("RESULT: FAIL, %d failures", #failures))
		for index, message in failures do
			if index <= 30 then
				table.insert(out, "  FAIL " .. message)
			end
		end
		return out
	end

	local templates = ServerStorage:FindFirstChild("Templates")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sources: { [string]: { faces: Instance?, pumpkin: Instance? } } = {
		T = { faces = if templates then templates:FindFirstChild("LanternFaces") else nil, pumpkin = if templates then templates:FindFirstChild("Pumpkin") else nil },
		A = { faces = if assets then assets:FindFirstChild("LanternFaces") else nil, pumpkin = if assets then assets:FindFirstChild("PumpkinPreview") else nil },
	}
	local label: { [string]: string } = { T = "Templates", A = "Assets" }

	-- the frame the cells were authored in
	for _, side in { "T", "A" } do
		local pumpkin = sources[side].pumpkin
		if pumpkin == nil or not pumpkin:IsA("Model") then
			fail(label[side] .. " Pumpkin template is missing or is not a Model")
			return finish()
		end
		local m = pumpkin :: Model
		local plain = m:FindFirstChild("Face")
		if m:GetPivot() ~= CFrame.identity or m:GetScale() ~= 1 then
			fail(label[side] .. " Pumpkin template pivots at " .. tostring(m:GetPivot()) .. ", scale " .. tostring(m:GetScale()) .. ": not the identity frame at scale 1")
		end
		if plain == nil or not plain:IsA("BasePart") or not (nearV((plain :: BasePart).Position, PLAIN_FACE_CENTRE, 0.001) and nearV((plain :: BasePart).Size, PLAIN_FACE_SIZE, 0.001)) then
			fail(label[side] .. " Pumpkin template's Face is not at (0, 2.75, -2.75), size 4 x 2.5 x 1.5")
		end
	end

	-- clones with CanQuery true: the pumpkin's front (Body, Ribs, Face), and every union
	local ghosts: { [string]: BasePart } = {}
	local pumpkinFolders: { [string]: Folder } = {}
	local function ghost(src: Instance, parent: Instance, name: string): BasePart
		local c = src:Clone() :: BasePart
		for _, child in c:GetChildren() do
			child:Destroy()
		end
		c.Name = name
		c.Parent = parent
		-- parent first: the fidelity setter on a clone that is not in the DataModel yet is ignored (found 2026-10-26); it then applies after a yield
		c.CanQuery = true
		c.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
		return c
	end
	for _, side in { "T", "A" } do
		local folder = Instance.new("Folder")
		folder.Name = "Pumpkin" .. side
		folder.Parent = scratch
		pumpkinFolders[side] = folder
		for _, partName in { "Body", "Ribs", "Face" } do
			local part = (sources[side].pumpkin :: Instance):FindFirstChild(partName)
			if part == nil or not part:IsA("BasePart") then
				fail(label[side] .. " Pumpkin template has no " .. partName)
				return finish()
			end
			ghost(part, folder, partName)
		end
		for _, id in IDS do
			local union = if sources[side].faces then (sources[side].faces :: Instance):FindFirstChild("Face_" .. id) else nil
			if union == nil or not union:IsA("UnionOperation") then
				fail(label[side] .. " Face_" .. id .. " is missing or is not a UnionOperation")
				return finish()
			end
			if (union :: Instance):GetAttribute(FACE_FIT) ~= FACE_FIT_SURFACE then
				fail(label[side] .. " Face_" .. id .. " has no FaceFit Surface: apply d52-01 first")
				return finish()
			end
			ghosts[side .. "_" .. id] = ghost(union, scratch, side .. "_" .. id)
		end
	end
	task.wait()
	task.wait() -- the CollisionFidelity setter applies after a yield
	local fidelityOk = 0
	local fidelityTotal = 0
	for _, descendant in scratch:GetDescendants() do
		if descendant:IsA("BasePart") then
			fidelityTotal += 1
			if (descendant :: BasePart).CollisionFidelity == Enum.CollisionFidelity.PreciseConvexDecomposition and (descendant :: BasePart).CanQuery then
				fidelityOk += 1
			end
		end
	end
	table.insert(out, string.format("scratch clones: %d, of which %d read back CanQuery true and PreciseConvexDecomposition after the yield", fidelityTotal, fidelityOk))
	if fidelityOk ~= fidelityTotal then
		fail("some clones did not take CanQuery or the fidelity")
	end

	local function cast(filter: { Instance }, origin: Vector3, direction: Vector3): RaycastResult?
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = filter
		params.IgnoreWater = true
		return workspace:Raycast(origin, direction, params)
	end
	local function column(x: number): number
		return ORIGIN.X + (x + 0.5) * VOXEL
	end
	local function rowCentre(y: number): number
		return ORIGIN.Y + (y + 0.5) * VOXEL
	end

	-- 1 and 2: the template's own front surface, per voxel, on both templates
	local surface: { [string]: { [string]: number } } = { T = {}, A = {} } -- side -> "x,y" -> measured front z
	for _, side in { "T", "A" } do
		local matched, flat, total = 0, 0, 0
		local worst = 0
		for y = 3, 7 do
			for x = 3, 10 do
				total += 1
				local want = ORIGIN.Z + DEPTH[y][x - 2] * VOXEL
				local hit = cast({ pumpkinFolders[side] }, Vector3.new(column(x), rowCentre(y), -6), Vector3.new(0, 0, 12))
				if hit == nil then
					fail(string.format("%s pumpkin: no front surface at x %d, y %d", label[side], x, y))
				else
					surface[side][x .. "," .. y] = hit.Position.Z
					local err = math.abs(hit.Position.Z - want)
					worst = math.max(worst, err)
					if err <= RAY_TOLERANCE then
						matched += 1
					else
						fail(string.format("%s pumpkin: front at x %d, y %d is z %.4f, DEPTH says %.4f", label[side], x, y, hit.Position.Z, want))
					end
					local isFlat = true
					for _, dx in { -FLAT_OFFSET, FLAT_OFFSET } do
						for _, dy in { -FLAT_OFFSET, FLAT_OFFSET } do
							local corner = cast({ pumpkinFolders[side] }, Vector3.new(column(x) + dx, rowCentre(y) + dy, -6), Vector3.new(0, 0, 12))
							if corner == nil or math.abs(corner.Position.Z - hit.Position.Z) > RAY_TOLERANCE then
								isFlat = false
							end
						end
					end
					if isFlat then
						flat += 1
					else
						fail(string.format("%s pumpkin: the front is not flat under voxel x %d, y %d", label[side], x, y))
					end
				end
			end
		end
		table.insert(out, string.format("%s Pumpkin template front surface: %d of %d voxels equal the DEPTH table (worst %.4f), %d flat under the whole voxel", label[side], matched, total, worst, flat))
	end

	-- 3 to 5: every design on both sides
	for _, id in IDS do
		for _, side in { "T", "A" } do
			local g = ghosts[side .. "_" .. id]
			local lit, patternOk = 0, true
			local frontWorst, backWorst = 0, 0
			local proudMin, proudMax = math.huge, -math.huge
			for row = 1, 5 do
				for col = 1, 8 do
					local x, y = 11 - col, 8 - row
					local d = DEPTH[y][x - 2]
					local wanted = string.sub(DESIGNS[id][row], col, col) == "X"
					local front = cast({ g }, Vector3.new(column(x), rowCentre(y), -6), Vector3.new(0, 0, 12))
					local back = cast({ g }, Vector3.new(column(x), rowCentre(y), 6), Vector3.new(0, 0, -12))
					if wanted then
						if front == nil or back == nil then
							patternOk = false
							fail(string.format("%s Face_%s: no cell at row %d, column %d (x %d, y %d)", label[side], id, row, col, x, y))
						else
							lit += 1
							local frontWant = ORIGIN.Z + d * VOXEL - MARGIN
							local backWant = ORIGIN.Z + (d + 1) * VOXEL + MARGIN
							local frontErr, backErr = math.abs(front.Position.Z - frontWant), math.abs(back.Position.Z - backWant)
							frontWorst, backWorst = math.max(frontWorst, frontErr), math.max(backWorst, backErr)
							if frontErr > RAY_TOLERANCE then
								fail(string.format("%s Face_%s: the cell at row %d, column %d has its front at z %.4f, not %.4f", label[side], id, row, col, front.Position.Z, frontWant))
							end
							if backErr > RAY_TOLERANCE then
								fail(string.format("%s Face_%s: the cell at row %d, column %d has its back at z %.4f, not %.4f", label[side], id, row, col, back.Position.Z, backWant))
							end
							local surfaceZ = surface.T[x .. "," .. y]
							if surfaceZ ~= nil then
								local proud = surfaceZ - front.Position.Z
								proudMin, proudMax = math.min(proudMin, proud), math.max(proudMax, proud)
								if proud < PROUD_MIN or proud > PROUD_MAX then
									fail(string.format("%s Face_%s: the cell at row %d, column %d stands %.4f in front of the template surface (allowed %.2f to %.2f)", label[side], id, row, col, proud, PROUD_MIN, PROUD_MAX))
								end
							end
						end
					elseif front ~= nil or back ~= nil then
						patternOk = false
						fail(string.format("%s Face_%s: geometry at the unlit position row %d, column %d (x %d, y %d)", label[side], id, row, col, x, y))
					end
				end
			end
			if lit ~= EXPECTED_CELLS[id] then
				fail(string.format("%s Face_%s has %d cells, the design has %d", label[side], id, lit, EXPECTED_CELLS[id]))
			end
			table.insert(out, string.format("%s Face_%s: %d cells (design %d), lit pattern equals the design: %s, front error worst %.4f, back error worst %.4f, stands %.4f to %.4f in front of the surface", label[side], id, lit, EXPECTED_CELLS[id], tostring(patternOk), frontWorst, backWorst, proudMin, proudMax))
		end
	end

	-- 6: Templates against Assets, on the real instances
	local differences: { string } = {}
	for _, id in IDS do
		local a = (sources.T.faces :: Instance):FindFirstChild("Face_" .. id)
		local b = (sources.A.faces :: Instance):FindFirstChild("Face_" .. id)
		if a ~= nil and b ~= nil then
			for _, why in pairDifferences(a, b) do
				table.insert(differences, "Face_" .. id .. " " .. why)
			end
		end
	end
	table.insert(out, "Templates against Assets (CFrame, Size, FaceFit, look, flags, fidelity): " .. (if #differences == 0 then "equal, all six" else "DIFFERENT"))
	for _, why in differences do
		fail(why)
	end

	return finish()
end

local scratch = Instance.new("Folder")
scratch.Name = SCRATCH
scratch.Parent = workspace
local ok, result = pcall(prove, scratch)
scratch:Destroy()
local gone = workspace:FindFirstChild(SCRATCH) == nil
if not ok then
	error("the proof raised (scratch destroyed: " .. tostring(gone) .. "): " .. tostring(result), 0)
end
local lines = result :: { string }
table.insert(lines, "scratch workspace." .. SCRATCH .. " destroyed in this chunk: " .. tostring(gone))
return table.concat(lines, "\n")
