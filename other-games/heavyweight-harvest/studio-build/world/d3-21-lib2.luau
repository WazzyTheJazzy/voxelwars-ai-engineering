assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-21-lib2.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit via execute_luau; needs d3-20-lib and d3-22-models)
-- More build helpers for the countryside, added to _G.D3B:
--   B.model(name)                 the decoded concept model (from _G.D3Models, registered by d3-22-models.luau)
--   B.place(name, o)              a Model through VoxelBuilder union mode: o.parent, o.pos (base centre), o.yaw (degrees), o.variant, o.scale, o.name,
--                                 o.all (properties for every part), o.props = { PartName = { Property = value } }, o.tags, o.attrs (D3 = true at birth)
--   B.boxesOf(name, part, dx, dy, dz, variant)   the boxes of one named part as {hex, x, y, z, sx, sy, sz} in studs, shifted, for B.fuse runs
--   B.run(parent, fname, model, part, n, pitch, frame, o)   n copies of a part along local +X at `pitch`, centred on the frame's origin, fused into one union
--   B.route(parent, name, holderPos, points, loop)  one inert 1 x 1 x 1 holder Part with Attachments W01.. (number attribute RouteIndex)
--   B.pivotAt(part, worldPoint)   PivotOffset so the part pivots about worldPoint (axes stay the part's own)
local B = _G.D3B
local VB = _G.VoxelBuilder
assert(B and VB and _G.D3Models, "load d3-20-lib and d3-22-models first")
local V3 = Vector3.new

local decoded: { [string]: any } = {}
function B.model(name: string): any
	if not decoded[name] then
		decoded[name] = VB.decode((_G.D3Models :: any)[name])
	end
	return decoded[name]
end

function B.setProps(inst: Instance, props: any)
	for k, v in props do
		(inst :: any)[k] = v
	end
end

function B.place(name: string, o: any): Model
	local pivot = CFrame.new(o.pos) * CFrame.Angles(0, math.rad(o.yaw or 0), 0)
	local root = VB.build(B.model(name), { parent = o.parent, pivot = pivot, mode = "union", variant = o.variant })
	root.Name = o.name or name
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			B.setProps(d, o.all or {})
			local own = o.props and o.props[d.Name]
			if own then
				B.setProps(d, own)
			end
		end
	end
	if o.scale then
		root:ScaleTo(o.scale)
	end
	B.finish(root, o)
	return root
end

function B.boxesOf(name: string, partName: string, dx: number, dy: number, dz: number, variant: string?): { any }
	local m = B.model(name)
	local vs = m.voxelSize
	local palette = {}
	for k, h in m.palette do
		palette[k] = h
	end
	if variant and m.variants and m.variants[variant] then
		for k, h in m.variants[variant] do
			palette[k] = h
		end
	end
	for _, p in m.parts do
		if p.name == partName then
			local out = {}
			for _, b in p.boxes do
				table.insert(out, {
					palette[b[1]],
					m.origin[1] + (p.offset[1] + b[2]) * vs + dx,
					m.origin[2] + (p.offset[2] + b[3]) * vs + dy,
					m.origin[3] + (p.offset[3] + b[4]) * vs + dz,
					b[5] * vs,
					b[6] * vs,
					b[7] * vs,
				})
			end
			return out
		end
	end
	error("no part " .. partName .. " in " .. name)
end

function B.run(parent: Instance, fname: string, model: string, part: string, n: number, pitch: number, frame: CFrame, o: any): BasePart
	local boxes = {}
	for i = 0, n - 1 do
		for _, b in B.boxesOf(model, part, (i - (n - 1) / 2) * pitch, 0, 0, o and o.variant) do
			table.insert(boxes, b)
		end
	end
	return B.fuse(parent, fname, frame, boxes, o)
end

function B.route(parent: Instance, name: string, holderPos: Vector3, points: { Vector3 }, loop: boolean): Part
	local h = B.mark(parent, name, V3(1, 1, 1), CFrame.new(holderPos), { attrs = { Loop = loop } })
	for i, p in points do
		local a = Instance.new("Attachment")
		a.Name = string.format("W%02d", i)
		a.Position = p - holderPos
		a:SetAttribute("RouteIndex", i)
		a.Parent = h
	end
	return h
end

function B.pivotAt(part: BasePart, worldPoint: Vector3)
	part.PivotOffset = CFrame.new(part.CFrame:PointToObjectSpace(worldPoint))
end

return "lib2 loaded: D3B.model, place, boxesOf, run, route, pivotAt, setProps"
