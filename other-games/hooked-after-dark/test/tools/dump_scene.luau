--!nocheck
-- Boots the game in the mock engine WITH a stand-in asset pack (MeshParts named + sized like the
-- real Blender pack), then prints every visible part, asset placement and a terrain height/material
-- grid. test/tools/render_scene.py turns that into Blender renders of the actual layout.
local World = require("../engine/World")
local Engine = World.Engine
local Bundle = require("../build/Bundle")
local Sizes = require("../build/AssetSizes")
local task = Engine.task
local V3 = Engine.datatypes.Vector3

local co = Engine.newThread(Engine.harnessCtx, function()
	local w = World.new(Bundle, {})
	local folder = Engine.newInstance("Folder", w)
	Engine.instData[folder].props.Name = "Assets"
	for name, size in Sizes do
		local m = Engine.newInstance("MeshPart", w)
		Engine.instData[m].props.Name = name
		Engine.instData[m].props.Size = V3.new(size[1], size[2], size[3])
		Engine.instData[m].attrs.AssetName = name
		Engine.setParent(m, folder)
	end
	Engine.setParent(folder, w.services.ReplicatedStorage)
	w:bootServer()
	task.wait(0.5)
	local out = {}
	local function f(n)
		return string.format("%.3f", n)
	end
	for _, d in w.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and d.ClassName ~= "Terrain" then
			local cf = d.CFrame
			local r = { cf:GetComponents() }
			local asset = d:GetAttribute("AssetName")
			local shape = if d:IsA("Part") then d.Shape.Name elseif d:IsA("WedgePart") then "Wedge" else d.ClassName
			local row = { if asset then "M" else "P", asset or d.Name, shape, f(d.Size.X), f(d.Size.Y), f(d.Size.Z) }
			for i = 1, 12 do
				table.insert(row, f(r[i]))
			end
			table.insert(row, f(d.Color.R))
			table.insert(row, f(d.Color.G))
			table.insert(row, f(d.Color.B))
			table.insert(row, f(d.Transparency))
			table.insert(row, d.Material.Name)
			table.insert(out, table.concat(row, "|"))
		end
	end
	-- terrain columns: top of solid ground + its material, and the water surface if any
	for x = -210, 262, 4 do
		for z = -170, 420, 4 do
			local top, mat = -999, "Air"
			local nearTower = (x - 178) ^ 2 + (z - 40) ^ 2 < 34 ^ 2
			for y = if nearTower then 420 else 60, -48, -4 do
				local m = w:materialAt(V3.new(x, y + 0.5, z))
				if m ~= "Air" and m ~= "Water" then
					-- refine to 1 stud
					local yy = y + 3.5
					local surface = m
					while yy > y do
						local m2 = w:materialAt(V3.new(x, yy, z))
						if m2 ~= "Air" and m2 ~= "Water" then
							surface = m2
							break
						end
						yy -= 1
					end
					top, mat = yy + 0.5, surface
					break
				end
			end
			local water = w:materialAt(V3.new(x, -1, z)) == "Water"
			table.insert(out, string.format("T|%d|%d|%.1f|%s|%d", x, z, top, mat, if water then 1 else 0))
		end
	end
	print(table.concat(out, "\n"))
end)
Engine.resume(co)
while coroutine.status(co) ~= "dead" do
	Engine.step(1 / 30)
end
for _, e in Engine.errors do
	io = nil
	print("ERR|" .. e.err)
end
