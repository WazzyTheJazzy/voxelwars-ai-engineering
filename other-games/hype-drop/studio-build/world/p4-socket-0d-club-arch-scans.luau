assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0d (inspection only; run as two execute_luau calls, merged here): the club shell's arch alcove and chrome trim measured with
-- EditableMesh ray casts (AssetService:CreateEditableMeshAsync + RaycastLocal) on the identity-orientation clone Workspace.P4_Stage["club.Shell"] (native front -Z,
-- rays travel +Z). Part A: depth profiles across the left arch edge and the crown. Part B: the opening outline (crown height and half-width) used to fit NeonArch.
local AssetService = game:GetService("AssetService")
local part = workspace.P4_Stage["club.Shell"]
local em = AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
local sc = part.Size / part.MeshSize
local hz, hy = part.Size.Z / 2, part.Size.Y / 2
local function depthAt(x, yab) -- depth behind the front plane (studs) of the first surface at x and height-above-base yab
	local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, (yab - hy) / sc.Y, (-hz - 1) / sc.Z), Vector3.new(0, 0, (part.Size.Z + 2) / sc.Z))
	if not face then return nil end
	return pos.Z * sc.Z + hz
end
local out = {}

-- Part A
for _, hAB in ipairs({ 5, 9 }) do
	local row = {}
	for i = 0, 40 do
		local d = depthAt(-7.4 + i * 0.1, hAB)
		row[#row + 1] = d and string.format("%.1f", d) or "."
	end
	out[#out + 1] = string.format("y=%.0f above base, x -7.4..-3.4 step 0.1:\n%s", hAB, table.concat(row, " "))
end
local col = {}
for i = 0, 55 do
	local d = depthAt(0, 11.0 + i * 0.1)
	col[#col + 1] = d and string.format("%.1f", d) or "."
end
out[#out + 1] = "x=0, height above base 11.0..16.5 step 0.1:\n" .. table.concat(col, " ")
local col2 = {}
for i = 0, 55 do
	local d = depthAt(-3, 10.0 + i * 0.1)
	col2[#col2 + 1] = d and string.format("%.1f", d) or "."
end
out[#out + 1] = "x=-3, height above base 10.0..15.5 step 0.1:\n" .. table.concat(col2, " ")

-- Part B
out[#out + 1] = "opening outline (alcove back depth ~3.1-3.2): crown height per x, then the half-width per height"
for xi = 0, 10 do
	local x = xi * 0.5
	local openTop
	for yi = 0, 140 do
		local y = 7.0 + yi * 0.05
		local d = depthAt(x, y)
		if d and d < 2.95 and not openTop then openTop = y end
	end
	out[#out + 1] = string.format("x=%.1f openTop=%s", x, openTop and string.format("%.2f", openTop) or "-")
end
for _, yab in ipairs({ 1, 3, 5, 7, 9, 10, 10.5, 11, 11.5, 12 }) do
	local edge
	for xi = 0, 140 do
		local d = depthAt(xi * 0.05, yab)
		if d and d < 2.95 and not edge then edge = xi * 0.05 end
	end
	out[#out + 1] = string.format("height %.1f: opening half-width %s", yab, edge and string.format("%.2f", edge) or "-")
end
em:Destroy()
return table.concat(out, "\n")
