-- d41-166-edge-marks-check.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; READ ONLY)
-- (The FIRST placement, with the t marks 0.5 stud beyond the face; they moved to 1.0 stud and more beyond it after d41-169's first run and d41-170: X_B1t (95.12, -152.03), X_V2at (95.02, -85).)
-- Before the install: the four edge marks as typed in d41-90's table (X_B1e, X_B1t on the leg X_B1 > X_V4; X_V2ae, X_V2at on X_V2a > X_V2b) against the real edge d41-165 read: the floor a ray down finds under each
-- (part and y), how far it stands from the leg's straight line, from the slab's face and from its neighbour, and the heading of each of the three pieces of each leg against the yaw typed for the marks.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
local MAP = workspace:WaitForChild("Map")
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { MAP.Hub:FindFirstChild("People") }
params.RespectCanCollide = true
local function floorAt(x: number, z: number): (number, Instance?)
	local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -20, 0), params)
	if r then
		return r.Position.Y, r.Instance
	end
	return -math.huge, nil
end
local function yawOf(dx: number, dz: number): number
	return math.deg(math.atan2(-dx, -dz))
end
local M = {
	X_B1 = { 94, -148 }, X_B1e = { 94.83, -150.99 }, X_B1t = { 94.96, -151.47 }, X_V4 = { 96.5, -157 },
	X_V2a = { 92.5, -85 }, X_V2ae = { 93.99, -85 }, X_V2at = { 94.49, -85 }, X_V2b = { 101, -85 },
}
local LEGS = {
	{ "X_B1", "X_B1e", "X_B1t", "X_V4", -15.5 },
	{ "X_V2a", "X_V2ae", "X_V2at", "X_V2b", -90 },
}
local out = {}
for _, leg in LEGS do
	local a, e, t, b = M[leg[1]], M[leg[2]], M[leg[3]], M[leg[4]]
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local len = math.sqrt(dx * dx + dz * dz)
	table.insert(out, string.format("leg %s > %s: length %.4f, heading yaw %.3f (typed yaw %.1f)", leg[1], leg[4], len, yawOf(dx, dz), leg[5]))
	for _, id in { leg[1], leg[2], leg[3], leg[4] } do
		local m = M[id]
		local y, inst = floorAt(m[1], m[2])
		-- distance of the mark from the straight line a > b
		local off = math.abs((m[1] - a[1]) * dz - (m[2] - a[2]) * dx) / len
		local along = ((m[1] - a[1]) * dx + (m[2] - a[2]) * dz) / len
		table.insert(out, string.format("  %-7s (%.2f, %.2f): floor y %.3f on %s; %.4f off the line, %.3f along it", id, m[1], m[2], y, inst and inst.Name or "NONE", off, along))
	end
	local function piece(p: string, q: string)
		local pa, qa = M[p], M[q]
		local ddx, ddz = qa[1] - pa[1], qa[2] - pa[2]
		return string.format("%s>%s %.3f studs, yaw %.2f", p, q, math.sqrt(ddx * ddx + ddz * ddz), yawOf(ddx, ddz))
	end
	table.insert(out, "  pieces: " .. piece(leg[1], leg[2]) .. "; " .. piece(leg[2], leg[3]) .. "; " .. piece(leg[3], leg[4]))
end
-- how far each e stands inside the slab's face and each t beyond it (the faces: BedWalk south face z -151; FieldPath east face x 94)
table.insert(out, string.format("X_B1e is %.3f inside the BedWalk's south face (z -151), X_B1t %.3f beyond it", M.X_B1e[2] + 151, -151 - M.X_B1t[2]))
table.insert(out, string.format("X_V2ae is %.3f inside the FieldPath's east face (x 94), X_V2at %.3f beyond it", 94 - M.X_V2ae[1], M.X_V2at[1] - 94))
return table.concat(out, "\n")
