assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-02-parts-dump.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- One line per BasePart under Workspace.Map, in the d4-63 path format (siblings of the same name get "#n"), so that the offline analysis
-- (world/d5-10-analyse.mjs) can join it with world/d4-drop4-inventory.json:
--   path | class | cx,cy,cz | sx,sy,sz | rot (9 numbers of the rotation matrix, or "-" for none) | flags | tags | ground
-- flags: C = CanCollide, Q = CanQuery, T = CanTouch, A = Anchored, then t<transparency>, m<Material>, #<hex colour>, f<CollisionFidelity>, r<RenderFidelity>, s<Shape>
-- ground: the lowest and highest TERRAIN surface (raycast against Workspace.Terrain only) under five points of the part's footprint (centre and four corners pulled in 10%)
-- The MCP caps a result at about 100,000 characters, so the dump is taken in pages: this chunk was run twice, with FROM, TO = 1, 420 and then 421, 900
-- (the file keeps the second line). Together the two pages hold the 824 parts of the Drop 4 world.
local FROM, TO = 421, 900
local CollectionService = game:GetService("CollectionService")
local map = workspace.Map
local terrain = workspace.Terrain

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { terrain }
rp.IgnoreWater = false

local function groundAt(x: number, z: number): number?
	local hit = workspace:Raycast(Vector3.new(x, 3000, z), Vector3.new(0, -6000, 0), rp)
	if hit then return hit.Position.Y end
	return nil
end

local function r(n: number, dp: number): string
	return string.format("%." .. dp .. "f", n)
end

local lines = {}
local count = 0
local function walk(inst: Instance, path: string)
	local seen: { [string]: number } = {}
	for _, child in inst:GetChildren() do
		local n = (seen[child.Name] or 0) + 1
		seen[child.Name] = n
		local childPath = path .. "/" .. child.Name .. (if n > 1 then "#" .. n else "")
		if child:IsA("BasePart") then
			count += 1
			if count >= FROM and count <= TO then
				local p = child :: BasePart
				local c = { p.CFrame:GetComponents() }
				local ident = true
				local I = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
				for i = 1, 9 do
					if math.abs(c[3 + i] - I[i]) > 0.0001 then ident = false break end
				end
				local rot = "-"
				if not ident then
					local t = {}
					for i = 1, 9 do table.insert(t, r(c[3 + i], 4)) end
					rot = table.concat(t, ",")
				end
				local fl = ""
				if p.CanCollide then fl ..= "C" end
				if p.CanQuery then fl ..= "Q" end
				if p.CanTouch then fl ..= "T" end
				if p.Anchored then fl ..= "A" end
				if p.Transparency ~= 0 then fl ..= " t" .. r(p.Transparency, 2) end
				fl ..= " m" .. string.gsub(tostring(p.Material), "Enum.Material.", "")
				fl ..= " #" .. p.Color:ToHex()
				if p:IsA("TriangleMeshPart") then
					fl ..= " f" .. string.gsub(tostring(p.CollisionFidelity), "Enum.CollisionFidelity.", "")
					fl ..= " r" .. string.gsub(tostring(p.RenderFidelity), "Enum.RenderFidelity.", "")
				end
				if p:IsA("Part") and p.Shape ~= Enum.PartType.Block then fl ..= " s" .. string.gsub(tostring(p.Shape), "Enum.PartType.", "") end
				local tags = CollectionService:GetTags(p)
				table.sort(tags)
				-- ground under the footprint
				local hx, hz = p.Size.X * 0.45, p.Size.Z * 0.45
				local lo, hi = math.huge, -math.huge
				for _, o in ipairs({ Vector3.new(0, 0, 0), Vector3.new(hx, 0, hz), Vector3.new(-hx, 0, hz), Vector3.new(hx, 0, -hz), Vector3.new(-hx, 0, -hz) }) do
					local w = p.CFrame:PointToWorldSpace(o)
					local g = groundAt(w.X, w.Z)
					if g then
						lo = math.min(lo, g)
						hi = math.max(hi, g)
					end
				end
				local ground = if lo == math.huge then "none" else (r(lo, 2) .. "/" .. r(hi, 2))
				table.insert(lines, table.concat({
					string.sub(childPath, 5), p.ClassName,
					r(p.Position.X, 3) .. "," .. r(p.Position.Y, 3) .. "," .. r(p.Position.Z, 3),
					r(p.Size.X, 3) .. "," .. r(p.Size.Y, 3) .. "," .. r(p.Size.Z, 3),
					rot, fl, table.concat(tags, ","), ground,
				}, "|"))
			end
		end
		walk(child, childPath)
	end
end
walk(map, "Map")
return "COUNT " .. count .. " FROM " .. FROM .. " TO " .. TO .. "\n" .. table.concat(lines, "\n")
