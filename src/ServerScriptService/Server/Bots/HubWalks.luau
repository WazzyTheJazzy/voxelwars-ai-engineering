--!strict
--[[
	HubWalks (server, Theme.Polish.Enabled only)
	============================================
	Which straight walks between two HubWaypoint parts are open, for Brains.Hub. A hub bot walks a straight
	Humanoid:MoveTo line, so it may start only a walk that no solid of Workspace.Map stands on. A walk is a box
	HubWalks.Width wide, from StepHeight to Height over the floor, swept from one point to the other, and it is open when
	no CanCollide BasePart of the map meets that box. The kit's invisible Collision boxes are CanQuery false, which no
	raycast or shapecast sees, so this tests the parts themselves: each as its oriented box (a wedge or a mesh counts as
	its whole box), against the walk's box, by separating axes.
	Every pair of waypoints is tested on first use, and again on the next use after a BasePart enters or leaves the map
	or a waypoint is tagged or untagged (the dressing, a leaderboard statue, the Training gate). A part that only moves
	or changes CanCollide is not seen until then; the hub's solids do neither. The map is never replaced (slice 5's
	contract), so its two signals and the tag's two live as long as the server.
	A bot arriving at a waypoint stops up to Config.Bots.ArriveDistance short of it, so Options(from, position) and
	ClearFrom test the next walk again from where the bot really stands.
	In the town (Workspace.Map's Layout attribute, HubDress's) a pair further apart than HubWalks.MaxWalk is shut without
	a test and with no blockers: the town has 61 waypoints, and its longest intended walk is shorter than that.
	API: Open(a, b), Options(from, position?), ClearFrom(position, to), NearestClear(position, avoid?), Waypoints(), and
	for the checks Pairs(), Builds(), and in Studio _ForceOpen(a, b, on).
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local WORLD = Config.Meta.Hub.World :: { [string]: any }
local WALK = WORLD.HubWalks
local MAP_NAME: string = WORLD.Dress.MapName
local IS_STUDIO = RunService:IsStudio()

type Box = { Centre: Vector3, Axes: { Vector3 }, Half: { number } }
type Solid = { Part: BasePart, Box: Box, Min: Vector3, Max: Vector3 }
type Walk = { Open: boolean, Blockers: { BasePart } }
export type Pair = { A: BasePart, B: BasePart, Open: boolean, Blockers: { BasePart } }

local HubWalks = {}

local waypoints: { BasePart } = {}
local walks: { [BasePart]: { [BasePart]: Walk } } = {}
local solids: { Solid } = {}
local forced: { [BasePart]: { [BasePart]: boolean } } = {}
local dirty = true
local watchedMap: Instance? = nil
local tagWatched = false
local builds = 0

-- ─── Boxes ─────────────────────────────────────────────────────────────────

local function boxOf(cframe: CFrame, size: Vector3): Box
	return {
		Centre = cframe.Position,
		Axes = { cframe.RightVector, cframe.UpVector, cframe.LookVector },
		Half = { size.X / 2, size.Y / 2, size.Z / 2 },
	}
end

-- The box's world-axis bounds.
local function bounds(box: Box): (Vector3, Vector3)
	local reach = Vector3.zero
	for index, axis in box.Axes do
		reach += Vector3.new(math.abs(axis.X), math.abs(axis.Y), math.abs(axis.Z)) * box.Half[index]
	end
	return box.Centre - reach, box.Centre + reach
end

-- Half the box's extent along `axis`, times the axis's length.
local function radius(box: Box, axis: Vector3): number
	local r = 0
	for index, own in box.Axes do
		r += math.abs(own:Dot(axis)) * box.Half[index]
	end
	return r
end

-- Two oriented boxes meet unless one of the 15 axes separates them. Every term scales with the axis's length, so a
-- cross product is not normalised, and a parallel pair's zero axis separates nothing. Touching counts as meeting.
local function overlaps(a: Box, b: Box): boolean
	local between = b.Centre - a.Centre
	local function separates(axis: Vector3): boolean
		return math.abs(between:Dot(axis)) > radius(a, axis) + radius(b, axis)
	end
	for _, axis in a.Axes do
		if separates(axis) then
			return false
		end
	end
	for _, axis in b.Axes do
		if separates(axis) then
			return false
		end
	end
	for _, x in a.Axes do
		for _, y in b.Axes do
			if separates(x:Cross(y)) then
				return false
			end
		end
	end
	return true
end

-- The box a bot sweeps walking from `from` to `to` over a floor at height `floor`; nil when the two are one spot.
local function walkBox(from: Vector3, to: Vector3, floor: number): Box?
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local length = flat.Magnitude
	if length <= 0 then
		return nil
	end
	local along = flat / length
	local bottom, top = floor + WALK.StepHeight, floor + WALK.Height
	return {
		Centre = Vector3.new((from.X + to.X) / 2, (bottom + top) / 2, (from.Z + to.Z) / 2),
		Axes = { along:Cross(Vector3.yAxis), Vector3.yAxis, along },
		Half = { WALK.Width / 2, (top - bottom) / 2, length / 2 },
	}
end

local function floorOf(waypoint: BasePart): number
	return waypoint.Position.Y - WALK.FloorBelow
end

local function blockersOf(box: Box): { BasePart }
	local low, high = bounds(box)
	local found: { BasePart } = {}
	for _, solid in solids do
		if
			solid.Max.X >= low.X
			and solid.Min.X <= high.X
			and solid.Max.Y >= low.Y
			and solid.Min.Y <= high.Y
			and solid.Max.Z >= low.Z
			and solid.Min.Z <= high.Z
			and overlaps(box, solid.Box)
		then
			table.insert(found, solid.Part)
		end
	end
	return found
end

-- True when the walk from `position` to waypoint `to` meets no solid: the pair test, from where a bot stands.
local function clearFrom(position: Vector3, to: BasePart): boolean
	local box = walkBox(position, to.Position, floorOf(to))
	return box == nil or #blockersOf(box) == 0
end

-- ─── Building ──────────────────────────────────────────────────────────────

local function markDirty()
	dirty = true
end

local function watch(map: Instance)
	if watchedMap ~= map then
		watchedMap = map
		local function changed(d: Instance)
			if d:IsA("BasePart") then
				dirty = true
			end
		end
		map.DescendantAdded:Connect(changed)
		map.DescendantRemoving:Connect(changed)
	end
	if not tagWatched then
		tagWatched = true
		CollectionService:GetInstanceAddedSignal(WALK.WaypointTag):Connect(markDirty)
		CollectionService:GetInstanceRemovedSignal(WALK.WaypointTag):Connect(markDirty)
	end
end

local function build()
	dirty = false
	builds += 1
	table.clear(waypoints)
	table.clear(walks)
	table.clear(solids)
	local map = workspace:FindFirstChild(MAP_NAME)
	if not map then
		return
	end
	watch(map)
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then
			local box = boxOf(d.CFrame, d.Size)
			local low, high = bounds(box)
			table.insert(solids, { Part = d, Box = box, Min = low, Max = high })
		end
	end
	for _, inst in CollectionService:GetTagged(WALK.WaypointTag) do
		if inst:IsA("BasePart") and inst:IsDescendantOf(map) then
			table.insert(waypoints, inst)
		end
	end
	table.sort(waypoints, function(a, b)
		return a.Name < b.Name
	end)
	for _, a in waypoints do
		walks[a] = {}
	end
	local layout = WORLD.Layout
	local reach: number? = if layout
			and WALK.MaxWalk
			and map:GetAttribute(layout.AppliedAttribute) == true
		then WALK.MaxWalk
		else nil
	for index, a in waypoints do
		for other = index + 1, #waypoints do
			local b = waypoints[other]
			local flat = Vector3.new(b.Position.X - a.Position.X, 0, b.Position.Z - a.Position.Z)
			local walk: Walk
			if reach and flat.Magnitude > reach then
				walk = { Open = false, Blockers = {} } -- too far: shut untested
			else
				local box = walkBox(a.Position, b.Position, math.min(floorOf(a), floorOf(b)))
				local blockers = if box then blockersOf(box) else {}
				walk = { Open = #blockers == 0, Blockers = blockers }
			end
			walks[a][b] = walk
			walks[b][a] = walk
		end
	end
end

local function ready()
	if dirty then
		build()
	end
end

-- ─── API ───────────────────────────────────────────────────────────────────

-- True when a bot may walk straight from waypoint `a` to waypoint `b`.
function HubWalks.Open(a: BasePart, b: BasePart): boolean
	ready()
	local forcedRow = forced[a]
	if forcedRow and forcedRow[b] then
		return true
	end
	local row = walks[a]
	local walk = if row then row[b] else nil
	return walk ~= nil and walk.Open
end

-- Every waypoint a bot at waypoint `from` may walk to. With `position` (where the bot really stands: arrival leaves it
-- up to Config.Bots.ArriveDistance off `from`), only those whose walk from there is clear too. A forced pair (a
-- check's control) skips that second test, as it skips the first.
function HubWalks.Options(from: BasePart, position: Vector3?): { BasePart }
	ready()
	local forcedRow = forced[from]
	local out: { BasePart } = {}
	for _, b in waypoints do
		if b ~= from and HubWalks.Open(from, b) then
			local isForced = forcedRow ~= nil and forcedRow[b] == true
			if position == nil or isForced or clearFrom(position, b) then
				table.insert(out, b)
			end
		end
	end
	return out
end

-- True when a bot standing at `position` may walk straight to waypoint `to`.
function HubWalks.ClearFrom(position: Vector3, to: BasePart): boolean
	ready()
	return clearFrom(position, to)
end

-- The nearest waypoint other than `avoid` that a bot standing at `position` reaches by a straight walk nothing
-- blocks, or nil.
function HubWalks.NearestClear(position: Vector3, avoid: BasePart?): BasePart?
	ready()
	local function flatDistance(w: BasePart): number
		return Vector3.new(w.Position.X - position.X, 0, w.Position.Z - position.Z).Magnitude
	end
	local order = table.clone(waypoints)
	table.sort(order, function(a, b)
		return flatDistance(a) < flatDistance(b)
	end)
	for _, w in order do
		if w ~= avoid and clearFrom(position, w) then
			return w
		end
	end
	return nil
end

function HubWalks.Waypoints(): { BasePart }
	ready()
	return table.clone(waypoints)
end

-- Every pair once, with what the geometry found (a forced pair reads as its geometry).
function HubWalks.Pairs(): { Pair }
	ready()
	local out: { Pair } = {}
	for index, a in waypoints do
		for other = index + 1, #waypoints do
			local b = waypoints[other]
			local walk = walks[a][b]
			table.insert(
				out,
				{ A = a, B = b, Open = walk.Open, Blockers = table.clone(walk.Blockers) }
			)
		end
	end
	return out
end

-- How many times the pairs were tested this server.
function HubWalks.Builds(): number
	return builds
end

-- A check's control: this pair reads as open whatever stands on it, until called again with false.
function HubWalks._ForceOpen(a: BasePart, b: BasePart, on: boolean)
	assert(IS_STUDIO, "HubWalks._ForceOpen is Studio only")
	for _, pair in { { a, b }, { b, a } } do
		local row = forced[pair[1]] or {}
		forced[pair[1]] = row
		row[pair[2]] = if on then true else nil
	end
end

return HubWalks
