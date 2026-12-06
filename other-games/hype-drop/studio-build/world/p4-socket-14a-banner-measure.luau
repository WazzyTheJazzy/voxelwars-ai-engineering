assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 follow-up, chunk 14a (read-only): measures the stadium shell's banner opening with exact EditableMesh ray casts
-- (AssetService:CreateEditableMeshAsync + RaycastLocal) on ServerStorage.Templates.Venues.stadium.Shell, the way the arch and the lamp plates were measured.
-- Part-local frame of the Shell (the native mesh frame, front = -Z); the template frame is shell.CFrame (turned 180 deg about Y): x_t = -x, y_t = shell.Y + y, z_t = shell.Z - z.
-- Reports: the banner plane (mode of the first-hit z over the middle of the panel), its flatness, the plateau run along rows and columns (where the first hit leaves the
-- plane by more than TOL: the bezel rises in front of it, the lamp plates stand in front at the top corners), and the corners. Run through execute_luau (Edit).
local AssetService = game:GetService("AssetService")
local shell = game:GetService("ServerStorage").Templates.Venues.stadium.Shell
local em = AssetService:CreateEditableMeshAsync(Content.fromUri(shell.MeshId))
local sc = shell.Size / shell.MeshSize
local hy, hz = shell.Size.Y / 2, shell.Size.Z / 2
local TOL = 0.06
local out = {}

local function zAt(x, y)
	local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, y / sc.Y, (-hz - 1) / sc.Z), Vector3.new(0, 0, (shell.Size.Z + 2) / sc.Z))
	if not face then return nil end
	return pos.Z * sc.Z
end
local function tpl(x, y, z) return shell.CFrame:PointToWorldSpace(Vector3.new(x, y, z)) end

-- 1. the banner plane: mode of z over the middle of the panel (x +-5, y_ab 4..10)
local hist, best, bestN = {}, nil, 0
local zmin, zmax = math.huge, -math.huge
for xi = -25, 25 do
	for yi = 0, 30 do
		local x, y = xi * 0.2, (4 + yi * 0.2) - hy
		local z = zAt(x, y)
		if z then
			local k = math.floor(z / 0.02 + 0.5)
			hist[k] = (hist[k] or 0) + 1
			if hist[k] > bestN then best, bestN = k, hist[k] end
		end
	end
end
local zb = best * 0.02
out[#out + 1] = string.format("banner plane: part-local z_native %.3f (mode over the middle, %d of 1581 samples) -> template z %.3f; shell front plane z_native %.3f", zb, bestN, tpl(0, 0, zb).Z, -hz)

-- 2. flatness of the plane over the middle (samples within TOL of the mode)
local n, sum = 0, 0
for xi = -25, 25 do
	for yi = 0, 30 do
		local z = zAt(xi * 0.2, (4 + yi * 0.2) - hy)
		if z and math.abs(z - zb) < 0.2 then
			n += 1
			zmin, zmax = math.min(zmin, z), math.max(zmax, z)
			sum += z
		end
	end
end
out[#out + 1] = string.format("plane flatness over x +-5, y_ab 4..10: z_native %.3f .. %.3f (mean %.3f), spread %.3f", zmin, zmax, sum / n, zmax - zmin)

-- 3. plateau run along rows: from x = 0 outward, until the first hit leaves the plane by more than TOL (or misses)
out[#out + 1] = "rows (y_ab: left edge x_t, right edge x_t; template x = -part-local x). Edge = last x still on the plane; 'front' = the thing that stopped it stands in front of the plane"
for _, yab in ipairs({ 2.0, 2.5, 3, 4, 5, 6, 7, 8, 9, 10, 11, 11.5, 12, 12.5, 12.8, 13.0 }) do
	local y = yab - hy
	local function run(dir)
		local last, why = 0, "miss"
		for i = 0, 140 do
			local x = dir * i * 0.1
			local z = zAt(x, y)
			if z and math.abs(z - zb) <= TOL then
				last = x
			else
				why = z and (z < zb and string.format("front %.2f", zb - z) or string.format("behind %.2f", z - zb)) or "miss"
				break
			end
		end
		return last, why
	end
	local lx, lwhy = run(-1)
	local rx, rwhy = run(1)
	-- part-local +x is template -x
	out[#out + 1] = string.format("  y_ab %5.2f: plane from template x %+.2f (%s) to %+.2f (%s)", yab, -rx, rwhy, -lx, lwhy)
end

-- 4. plateau run along columns: from y_ab 7 outward
out[#out + 1] = "columns (template x: bottom edge y_ab, top edge y_ab)"
for _, xt in ipairs({ -8.6, -8.2, -7.8, -7.0, -6, -4, -2, 0, 2, 4, 6, 7.0, 7.8, 8.2, 8.6 }) do
	local x = -xt
	local function run(dir)
		local last, why = 7.0, "miss"
		for i = 0, 100 do
			local yab = 7.0 + dir * i * 0.1
			local z = zAt(x, yab - hy)
			if z and math.abs(z - zb) <= TOL then
				last = yab
			else
				why = z and (z < zb and string.format("front %.2f", zb - z) or string.format("behind %.2f", z - zb)) or "miss"
				break
			end
		end
		return last, why
	end
	local bot, bwhy = run(-1)
	local top, twhy = run(1)
	out[#out + 1] = string.format("  x_t %+5.1f: plane from y_ab %.2f (%s) to %.2f (%s)", xt, bot, bwhy, top, twhy)
end

-- 5. finer: the exact left/right edge at y_ab 7 and the exact bottom/top edge at x_t 0 (0.02 steps)
local function edge1d(fixed, isRow, dir, start)
	local last = start
	for i = 0, 700 do
		local v = start + dir * i * 0.02
		local z
		if isRow then z = zAt(v, fixed - hy) else z = zAt(fixed, v - hy) end
		if z and math.abs(z - zb) <= TOL then last = v else break end
	end
	return last
end
local xl = edge1d(7.0, true, -1, 0)
local xr = edge1d(7.0, true, 1, 0)
local yb = edge1d(0, false, -1, 7.0)
local yt = edge1d(0, false, 1, 7.0)
out[#out + 1] = string.format("fine edges: template x %.2f .. %.2f at y_ab 7 (width %.2f); y_ab %.2f .. %.2f at x_t 0 (height %.2f); aspect %.3f (the image is 1024 x 688 = 1.488)", -xr, -xl, xr - xl, yb, yt, yt - yb, (xr - xl) / (yt - yb))
out[#out + 1] = string.format("template frame: plane z_t %.3f (front of the shell z_t %.3f); the plane is %.3f behind the shell's front plane", tpl(0, 0, zb).Z, tpl(0, 0, -hz).Z, tpl(0, 0, -hz).Z - tpl(0, 0, zb).Z)
em:Destroy()
return table.concat(out, "\n")
