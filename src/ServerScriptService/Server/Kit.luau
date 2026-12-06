--!strict
--[[
	Kit
	===
	Shared building blocks for mode modules: island shapes, cages, rich-text
	helpers. Coordinates are arena-local cells.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Theme"))
local VoxelService = require(script.Parent:WaitForChild("Services"):WaitForChild("VoxelService"))

local Kit = {}

-- "#rrggbb" for RichText <font color>.
function Kit.Hex(c: Color3): string
	return string.format(
		"#%02x%02x%02x",
		math.floor(c.R * 255),
		math.floor(c.G * 255),
		math.floor(c.B * 255)
	)
end

function Kit.Colored(text: string, c: Color3): string
	return string.format("<font color='%s'>%s</font>", Kit.Hex(c), text)
end

Kit.Green = Color3.fromRGB(85, 255, 85)
Kit.Red = Color3.fromRGB(255, 85, 85)
Kit.Yellow = Color3.fromRGB(255, 255, 85)
Kit.Gray = Color3.fromRGB(170, 170, 170)
Kit.Aqua = Color3.fromRGB(85, 255, 255)
Kit.Gold = Color3.fromRGB(255, 170, 0)

-- Release 4 Wave C (scratchpad r4wb/contract.md section 5.2): Kit.Island's footprint and pick (Kit.luau:50-69 before
-- Wave B, unchanged): the inclusive Fill box and the block id of an arena-local cell. Kit.Island fills it one Part a
-- block; Kit.IslandMerged as merged boxes; MapRows.Records simulates it. One rule, so the three agree by construction.
function Kit.IslandPick(
	cx: number,
	cy: number,
	cz: number,
	radius: number,
	top: string?,
	under: string?,
	depth: number?
): (Vector3, Vector3, (Vector3) -> string?)
	local d = depth or math.max(2, math.floor(radius * 0.8))
	local r2 = (radius + 0.4) ^ 2
	return Vector3.new(cx - radius, cy - d, cz - radius),
		Vector3.new(cx + radius, cy, cz + radius),
		function(cell: Vector3): string?
			local dx, dz = cell.X - cx, cell.Z - cz
			local layer = cy - cell.Y -- 0 = surface
			-- Each layer down shrinks the radius, giving a cone underneath.
			local shrink = math.max(0, layer - 1) * (radius / d)
			if dx * dx + dz * dz > math.max(0.5, (math.sqrt(r2) - shrink)) ^ 2 then
				return nil
			end
			if layer == 0 then
				return top or "Grass"
			elseif layer <= 2 then
				return under or "Dirt"
			end
			return "Stone"
		end
end

--[[
	A rounded floating island centered on (cx, cy, cz): `top` on the surface,
	`under` for the next layers, then a stone cone underneath. Radius in cells.
]]
function Kit.Island(
	match: any,
	cx: number,
	cy: number,
	cz: number,
	radius: number,
	top: string?,
	under: string?,
	depth: number?
)
	local lo, hi, pick = Kit.IslandPick(cx, cy, cz, radius, top, under, depth)
	match:Fill(lo, hi, pick)
end

-- Release 4 Wave C (scratchpad r4wb/contract.md section 5.2): Kit.Island's cells as merged boxes
-- (VoxelService.FillMerged), one record a cell. The origin shift and the local pick are Match.Fill's
-- (MatchService.luau:310-318), so MatchService is not written. Called only by Bed Wars' B Build pinned merged.
function Kit.IslandMerged(
	match: any,
	cx: number,
	cy: number,
	cz: number,
	radius: number,
	top: string?,
	under: string?,
	depth: number?
)
	local lo, hi, pick = Kit.IslandPick(cx, cy, cz, radius, top, under, depth)
	local origin: Vector3 = match.Arena.OriginCell
	VoxelService.FillMerged(match.Arena, origin + lo, origin + hi, function(cell: Vector3): string?
		return pick(cell - origin)
	end)
end

-- Square platform (inclusive) of a single block type.
function Kit.Platform(
	match: any,
	x1: number,
	z1: number,
	x2: number,
	z2: number,
	y: number,
	block: string,
	opts: any?
)
	match:Fill(Vector3.new(x1, y, z1), Vector3.new(x2, y, z2), block, opts)
end

-- Glass cage around a 1x1 spawn cell at (x, y, z) where y is the floor block.
function Kit.Cage(match: any, x: number, y: number, z: number): { Vector3 }
	local cells = {}
	for dx = -1, 1 do
		for dz = -1, 1 do
			for dy = 0, 3 do
				local wall = dx ~= 0 or dz ~= 0
				if (dy == 0) or (dy == 3) or wall then
					local c = Vector3.new(x + dx, y + dy, z + dz)
					if not match:GetBlock(c.X, c.Y, c.Z) then
						match:SetBlock(c.X, c.Y, c.Z, "Glass")
						table.insert(cells, c)
					end
				end
			end
		end
	end
	return cells
end

function Kit.RemoveCells(match: any, cells: { Vector3 })
	for _, c in cells do
		match:RemoveBlock(c.X, c.Y, c.Z)
	end
end

-- Points evenly spaced on a circle (local cells, rounded).
function Kit.Ring(count: number, radius: number, angleOffset: number?): { Vector3 }
	local pts = {}
	for i = 0, count - 1 do
		local a = (angleOffset or 0) + i / count * math.pi * 2
		table.insert(
			pts,
			Vector3.new(math.round(math.cos(a) * radius), 0, math.round(math.sin(a) * radius))
		)
	end
	return pts
end

-- A floating text label prop at a world position. size (studs) makes the label
-- shrink with distance instead of keeping a fixed pixel size.
function Kit.Hologram(
	match: any,
	worldPos: Vector3,
	text: string,
	color: Color3?,
	size: { Width: number, Height: number, MaxDistance: number }?
): TextLabel
	local anchor = Instance.new("Part")
	anchor.Name = "Hologram"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = worldPos
	local gui = Instance.new("BillboardGui")
	if size then
		gui.Size = UDim2.fromScale(size.Width, size.Height)
		gui.MaxDistance = size.MaxDistance
	else
		gui.Size = UDim2.fromOffset(220, 60)
		gui.MaxDistance = 80
	end
	gui.AlwaysOnTop = false
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = Theme.Fonts.Body.Face
	label.TextScaled = true
	label.RichText = true
	label.TextStrokeTransparency = 0.3
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.Text = text
	label.Parent = gui
	gui.Parent = anchor
	match:AddProp(anchor)
	return label
end

return Kit
