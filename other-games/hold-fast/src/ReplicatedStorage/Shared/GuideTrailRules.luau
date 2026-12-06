--!strict
-- GuideTrailRules: the pure rules of the tutorial guide's ground trail, "Ember Path" (cycle 7).
-- - Routes. A route is a polyline from the feet (vertex 1, "Feet") to the end (the last vertex,
--   named after the cue target) through named vias: RampFoot and RampTop between deck levels,
--   GapInner for the jump, <Obstacle>A/B corners around each Guide.Trail.ObstacleNames part,
--   HullA/B around the hull for swimmers, then <Name>A/B around each SwimObstacleNames part (the
--   rudder) on the side away from the hull (cycle 8), and PierEntry from off the pier. shipRoute
--   and swimRoute work in HullRoot-local XZ, worldRoute in world XZ. [M2] A cannon stand point
--   sits CannonStandStuds from its seat toward midships, and an obstacle whose padded box passes
--   the deck edge (the cannons) is detoured on its inboard side, so no via leaves the deck.
-- - The window, the march, row clipping and colour bands. u is measured in studs before the
--   route end, and the chevron slots sit on a grid anchored at the end, so they stay put on the
--   floor while the player walks; the phase in [0, 1) marches them toward the end. At the window
--   ends whole rows appear and vanish (rowsShown), so no chevron is ever translucent (round 2).
-- - settle(): the obstacle rule for height samples (a rise above StepMaxStuds keeps the previous
--   height; any drop is accepted), and cellSpan(): the cells a height sample touches on one axis,
--   both cells of an edge within a slack of it (cycle 8).
-- - The camera tilt's pure helpers (round 2): tiltEase, pitchDeg and withPitch.
-- It requires only Balance (Guide.Trail), touches no service, instance or clock, and allocates only
-- in newRoute (and in validate's answer), so the playtester table-tests it in Edit. GuideTrail
-- draws with it; another renderer could replace GuideTrail's drawing over these same rules.

local Balance = require(script.Parent.Config.Balance)

export type Box = { minX: number, maxX: number, minZ: number, maxZ: number }

export type Shape = {
	deckHalfX: number,
	hull: Box,
	ramp: Box,
	quarterMinZ: number,
	obstacles: { [string]: Box },
	-- SwimObstacleNames parts, outside the hull box (cycle 8); nil or empty gives cycle 7's swims.
	swimObstacles: { [string]: Box }?,
}

-- Capacity Guide.Trail.MaxVertices. seg[i] is the flat length of the segment that ends at vertex
-- i (seg[1] is 0); length is their sum.
export type Route = {
	count: number,
	x: { number },
	z: { number },
	name: { string },
	seg: { number },
	length: number,
}

local Trail = Balance.Guide.Trail

local ZONE_MAIN = "Main"
local ZONE_RAMP = "Ramp"
local ZONE_UPPER = "Upper"

local NAME_FEET = "Feet"
local NAME_RAMP_FOOT = "RampFoot"
local NAME_RAMP_TOP = "RampTop"
local NAME_GAP_INNER = "GapInner"
local NAME_PIER_ENTRY = "PierEntry"
local NAME_HULL_A = "HullA"
local NAME_HULL_B = "HullB"
local VIA_SUFFIX_A = "A" -- the near-face corner of a detour
local VIA_SUFFIX_B = "B" -- the far-face corner

local TARGET_HELM_PEDESTAL = "HelmPedestal"
local TARGET_CAPSTAN = "Capstan"
local TARGET_LADDER_PORT = "LadderPort"
local TARGET_LADDER_STARBOARD = "LadderStarboard"
local CANNON_PREFIX = "Cannon" -- [M2] CannonPort1/2 and CannonStarboard1/2
-- [M2] The box an inboard detour steers away from: this wide outboard of the deck edge.
local DECK_EDGE_BAND_STUDS = 2

local HALF = 0.5
local EPSILON = 1e-9
-- A segment within this distance of a detour box's face only touches it: points read in HullRoot
-- space carry float noise, and a swim leg along the inflated hull face must stay clear.
local TOUCH_STUDS = 1e-3
-- A segment start this close to a box's centre line takes the side of the segment's end instead.
local SIDE_TIE_STUDS = 0.5
-- Default direction of a zero-length route: forward (-Z).
local DEFAULT_DIRECTION_X = 0
local DEFAULT_DIRECTION_Z = -1

-- A look whose flat part is shorter than this has no yaw: withPitch returns it unchanged.
local FLAT_EPSILON = 1e-6

-- validate(): the chevron is 3 rows (WidthStuds, -RowNarrowStuds and -2 x RowNarrowStuds wide) on
-- the 0.5-stud prop grid, so the Tip row keeps at least one cell; a route needs room for the
-- feet, two level vias, GapInner and the end before any detour; TiltSteps are GuideSteps
-- (TutorialSteps has 8 rows); the engine camera clamps pitch at 80 degrees, so the tilt stays
-- under 75.
local CHEVRON_ROWS = 3
local MIN_TIP_STUDS = 0.5
local GRID_STUDS = 0.5
local MIN_ROUTE_VERTICES = 5
local FIRST_GUIDE_STEP = 1
local LAST_GUIDE_STEP = 8
local MAX_TILT_PITCH_DEG = 75

-- Every Guide.Trail key and its type, in Config order.
local KEY_TYPES: { { string } } = {
	{ "Enabled", "boolean" },
	{ "Chevrons", "number" },
	{ "WidthStuds", "number" },
	{ "RowNarrowStuds", "number" },
	{ "RowStuds", "number" },
	{ "ThickStuds", "number" },
	{ "PitchStuds", "number" },
	{ "StartGapStuds", "number" },
	{ "EndGapStuds", "number" },
	{ "ShowStuds", "number" },
	{ "MaxRouteStuds", "number" },
	{ "MarchSeconds", "number" },
	{ "ColorSteps", "number" },
	{ "LiftStuds", "number" },
	{ "WaterLiftStuds", "number" },
	{ "StepMaxStuds", "number" },
	{ "ProfileStepStuds", "number" },
	{ "ProfileMarginStuds", "number" },
	{ "ShipCellStuds", "number" },
	{ "WorldCellStuds", "number" },
	{ "ShipRayTopY", "number" },
	{ "ShipRayLengthStuds", "number" },
	{ "WorldRayTopY", "number" },
	{ "WorldRayLengthStuds", "number" },
	{ "ObstacleNames", "table" },
	{ "ObstaclePadStuds", "number" },
	{ "HullSwimPadStuds", "number" },
	{ "SwimObstacleNames", "table" },
	{ "RampFootStuds", "number" },
	{ "RampTopStuds", "number" },
	{ "StandBackStuds", "number" },
	{ "GapInsetStuds", "number" },
	{ "LadderOutStuds", "number" },
	{ "ViaReachStuds", "number" },
	{ "PierEntry", "Vector3" },
	{ "PierHalfWidthStuds", "number" },
	{ "PierShoreZ", "number" },
	{ "OnScreenMinChevrons", "number" },
	{ "MaxVertices", "number" },
	{ "NearCameraStuds", "number" },
	{ "TiltEnabled", "boolean" },
	{ "TiltSteps", "table" },
	{ "TiltPitchDeg", "number" },
	{ "TiltSeconds", "number" },
	{ "TiltDelaySeconds", "number" },
	{ "TiltHiddenChevrons", "number" },
	{ "TiltInputDeg", "number" },
	{ "TiltKeepDeg", "number" },
	{ "TiltMinZoomStuds", "number" },
	{ "CannonStandStuds", "number" }, -- [M2]
}

-- Keys something divides by, counts, sizes or casts with: each must be above 0.
local POSITIVE_KEYS: { string } = {
	"Chevrons",
	"WidthStuds",
	"RowNarrowStuds",
	"RowStuds",
	"ThickStuds",
	"PitchStuds",
	"ShowStuds",
	"MaxRouteStuds",
	"MarchSeconds",
	"ColorSteps",
	"ProfileStepStuds",
	"ShipCellStuds",
	"WorldCellStuds",
	"ShipRayLengthStuds",
	"WorldRayLengthStuds",
	"OnScreenMinChevrons",
	"MaxVertices",
	"TiltPitchDeg",
	"TiltSeconds",
	"TiltHiddenChevrons",
	"TiltInputDeg",
	"TiltKeepDeg",
	"CannonStandStuds", -- [M2]
}

-- Distances and times that may be 0 but never below it.
local NON_NEGATIVE_KEYS: { string } = { "NearCameraStuds", "TiltDelaySeconds", "TiltMinZoomStuds" }

local INTEGER_KEYS: { string } =
	{ "Chevrons", "ColorSteps", "OnScreenMinChevrons", "MaxVertices", "TiltHiddenChevrons" }

local GRID_KEYS: { string } = { "WidthStuds", "RowNarrowStuds", "RowStuds", "ThickStuds" }

-- Detour via names for ObstacleNames and SwimObstacleNames, built once so no route build
-- concatenates a string.
local VIA_NAME_KEYS: { string } = { "ObstacleNames", "SwimObstacleNames" }
local VIA_A: { [string]: string } = {}
local VIA_B: { [string]: string } = {}
if type(Trail) == "table" then
	for _, key in VIA_NAME_KEYS do
		local names = (Trail :: any)[key]
		if type(names) == "table" then
			for _, obstacle in names do
				if type(obstacle) == "string" then
					VIA_A[obstacle] = obstacle .. VIA_SUFFIX_A
					VIA_B[obstacle] = obstacle .. VIA_SUFFIX_B
				end
			end
		end
	end
end

-- [M2] Scratch for shipRoute's inboard detours: filled per obstacle, never allocated per build.
local _inboardAway: Box = { minX = 0, maxX = 0, minZ = 0, maxZ = 0 }

local GuideTrailRules = {}

local function sign(value: number): number
	if value > 0 then
		return 1
	elseif value < 0 then
		return -1
	end
	return 0
end

local function flatDistance(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	return math.sqrt(dx * dx + dz * dz)
end

function GuideTrailRules.newRoute(): Route
	local capacity = Trail.MaxVertices
	return {
		count = 0,
		x = table.create(capacity, 0),
		z = table.create(capacity, 0),
		name = table.create(capacity, ""),
		seg = table.create(capacity, 0),
		length = 0,
	}
end

-- Route buffer edits. A full buffer (Guide.Trail.MaxVertices) refuses the vertex: the trail may
-- then clip a part, but it never errors.

local function resetRoute(out: Route, fx: number, fz: number)
	out.count = 1
	out.x[1], out.z[1], out.name[1] = fx, fz, NAME_FEET
end

local function pushVertex(out: Route, x: number, z: number, name: string): boolean
	local count = out.count
	if count >= Trail.MaxVertices then
		return false
	end
	count += 1
	out.x[count], out.z[count], out.name[count] = x, z, name
	out.count = count
	return true
end

local function insertVertex(out: Route, at: number, x: number, z: number, name: string): boolean
	local count = out.count
	if count >= Trail.MaxVertices then
		return false
	end
	for index = count, at, -1 do
		out.x[index + 1], out.z[index + 1], out.name[index + 1] =
			out.x[index], out.z[index], out.name[index]
	end
	out.x[at], out.z[at], out.name[at] = x, z, name
	out.count = count + 1
	return true
end

local function removeVertex(out: Route, at: number)
	local count = out.count
	for index = at, count - 1 do
		out.x[index], out.z[index], out.name[index] =
			out.x[index + 1], out.z[index + 1], out.name[index + 1]
	end
	out.count = count - 1
end

local function sumLength(out: Route)
	local total = 0
	for index = 2, out.count do
		total += out.seg[index]
	end
	out.length = total
end

local function measure(out: Route)
	out.seg[1] = 0
	for index = 2, out.count do
		out.seg[index] =
			flatDistance(out.x[index - 1], out.z[index - 1], out.x[index], out.z[index])
	end
	sumLength(out)
end

-- "Upper" on the quarterdeck (z >= quarterMinZ), "Ramp" inside the ramp box, otherwise "Main". A
-- point outboard of the hull counts as Main.
function GuideTrailRules.zone(shape: Shape, x: number, z: number): string
	local hull = shape.hull
	if x < hull.minX or x > hull.maxX or z < hull.minZ or z > hull.maxZ then
		return ZONE_MAIN
	end
	if z >= shape.quarterMinZ then
		return ZONE_UPPER
	end
	local ramp = shape.ramp
	if x >= ramp.minX and x <= ramp.maxX and z >= ramp.minZ and z <= ramp.maxZ then
		return ZONE_RAMP
	end
	return ZONE_MAIN
end

-- The stand point for a ship target, HullRoot-local XZ: in front of the helm pedestal, aft of the
-- capstan, LadderOutStuds outboard of a ladder, [M2] CannonStandStuds from a cannon's seat toward
-- midships (localPoint is the seat centre: (-+5.5, +-5) on the Sloop), else the target's own point.
function GuideTrailRules.shipEnd(
	shape: Shape,
	target: string,
	localPoint: Vector3
): (number, number)
	if string.sub(target, 1, #CANNON_PREFIX) == CANNON_PREFIX then
		return localPoint.X, localPoint.Z - sign(localPoint.Z) * Trail.CannonStandStuds
	end
	if target == TARGET_HELM_PEDESTAL or target == TARGET_CAPSTAN then
		local box = shape.obstacles[target]
		if box then
			local centreX = (box.minX + box.maxX) * HALF
			if target == TARGET_HELM_PEDESTAL then
				return centreX, box.minZ - Trail.StandBackStuds
			end
			return centreX, box.maxZ + Trail.StandBackStuds
		end
	elseif target == TARGET_LADDER_PORT or target == TARGET_LADDER_STARBOARD then
		local outward = if localPoint.X < 0 then -1 else 1
		return localPoint.X + outward * Trail.LadderOutStuds, localPoint.Z
	end
	return localPoint.X, localPoint.Z
end

-- True when segment A->B passes through the open box (minX, maxX) x (minZ, maxZ): a slab clip
-- with positive length strictly inside. Touching an edge or a corner (within TOUCH_STUDS) counts
-- as clear.
local function crossesOpenBox(
	ax: number,
	az: number,
	bx: number,
	bz: number,
	boxMinX: number,
	boxMaxX: number,
	boxMinZ: number,
	boxMaxZ: number
): boolean
	local minX, maxX = boxMinX + TOUCH_STUDS, boxMaxX - TOUCH_STUDS
	local minZ, maxZ = boxMinZ + TOUCH_STUDS, boxMaxZ - TOUCH_STUDS
	local tEnter, tExit = 0, 1
	local dx, dz = bx - ax, bz - az
	if math.abs(dx) < EPSILON then
		if ax <= minX or ax >= maxX then
			return false
		end
	else
		local t0, t1 = (minX - ax) / dx, (maxX - ax) / dx
		if t0 > t1 then
			t0, t1 = t1, t0
		end
		tEnter, tExit = math.max(tEnter, t0), math.min(tExit, t1)
	end
	if math.abs(dz) < EPSILON then
		if az <= minZ or az >= maxZ then
			return false
		end
	else
		local t0, t1 = (minZ - az) / dz, (maxZ - az) / dz
		if t0 > t1 then
			t0, t1 = t1, t0
		end
		tEnter, tExit = math.max(tEnter, t0), math.min(tExit, t1)
	end
	return tExit - tEnter > EPSILON
end

-- True when a segment that starts at A (inside a detour box's pad) heads away from the part itself:
-- A's distance to the part only grows along it (the distance to a box is convex along a segment),
-- so there is nothing to go round. A swimmer beside the hull swimming to its ladder, a player beside
-- the helm pedestal walking off.
local function leavesBox(ax: number, az: number, bx: number, bz: number, box: Box): boolean
	local closestX = math.clamp(ax, box.minX, box.maxX)
	local closestZ = math.clamp(az, box.minZ, box.maxZ)
	return (bx - ax) * (ax - closestX) + (bz - az) * (az - closestZ) > 0
end

-- One side of a detour for segment A->B through the open box (minX, maxX) x (minZ, maxZ), on the
-- travel axis (alongZ) and a side (+1: the box's max face on the other axis, -1: its min face).
-- The first via is the near-face corner while A is before the near face; once A is at or past the
-- near face but not on this side's face (inside the pad), it is the exit straight out to this
-- side's face at A's travel coordinate. The second is the far-face corner when the leg from the
-- first via (or from A) to B still passes through. Returns the via count (0, 1 or 2), the two vias,
-- whether the first via is the near corner or exit (nameA) rather than the far corner (nameB), and
-- whether the leg into B is clear of the box. No allocation.
local function sideVias(
	ax: number,
	az: number,
	bx: number,
	bz: number,
	minX: number,
	maxX: number,
	minZ: number,
	maxZ: number,
	alongZ: boolean,
	side: number
): (number, number, number, number, number, boolean, boolean)
	local count, x1, z1, x2, z2 = 0, 0, 0, 0, 0
	local firstIsNear = false
	local farX, farZ = 0, 0
	if alongZ then
		local sideX = if side > 0 then maxX else minX
		local forward = bz > az
		local nearZ = if forward then minZ else maxZ
		farX, farZ = sideX, if forward then maxZ else minZ
		local pastNear = if forward then az >= nearZ else az <= nearZ
		if not pastNear then
			count, x1, z1, firstIsNear = 1, sideX, nearZ, true
		elseif ax > minX + TOUCH_STUDS and ax < maxX - TOUCH_STUDS then
			count, x1, z1, firstIsNear = 1, sideX, az, true
		end
	else
		local sideZ = if side > 0 then maxZ else minZ
		local forward = bx > ax
		local nearX = if forward then minX else maxX
		farX, farZ = if forward then maxX else minX, sideZ
		local pastNear = if forward then ax >= nearX else ax <= nearX
		if not pastNear then
			count, x1, z1, firstIsNear = 1, nearX, sideZ, true
		elseif az > minZ + TOUCH_STUDS and az < maxZ - TOUCH_STUDS then
			count, x1, z1, firstIsNear = 1, ax, sideZ, true
		end
	end
	local fromX, fromZ = ax, az
	if count == 1 then
		fromX, fromZ = x1, z1
	end
	if crossesOpenBox(fromX, fromZ, bx, bz, minX, maxX, minZ, maxZ) then
		if count == 0 then
			x1, z1 = farX, farZ
		else
			x2, z2 = farX, farZ
		end
		count += 1
		fromX, fromZ = farX, farZ
	end
	local clear = not crossesOpenBox(fromX, fromZ, bx, bz, minX, maxX, minZ, maxZ)
	return count, x1, z1, x2, z2, firstIsNear, clear
end

-- [M2] True when the vias a side would insert (count of them, at x1 and x2) all stay within
-- deckEdge of the centre line; always true without a deckEdge.
local function onDeck(count: number, x1: number, x2: number, deckEdge: number?): boolean
	if deckEdge == nil then
		return true
	end
	local limit = deckEdge + TOUCH_STUDS
	return (count < 1 or math.abs(x1) <= limit) and (count < 2 or math.abs(x2) <= limit)
end

-- The detour rule, for the first segment that passes through the box inflated by pad. A segment
-- that starts inside the pad and heads away from the part (leavesBox) needs none. The travel axis
-- is the segment's larger |delta|; the side is the sign of A minus the box centre on the other axis
-- (near the centre line: the sign of B, then +1). With awayFrom (cycle 8: a swim obstacle outside
-- the hull, awayFrom the hull box), the side is instead the sign of this box's centre minus
-- awayFrom's centre on the other axis, whenever that is not 0, so the vias never fall inside the
-- hull; the other-side fallback is then off. sideVias gives that side's vias; when they cannot
-- reach B clear of the box (B lies across it), the other side is used if it reaches B and its first
-- leg keeps clear of the part itself. Each box is detoured at most once.
-- [M2] deckEdge (shape.deckHalfX, given only for a box whose pad passes the deck edge: a cannon)
-- keeps every via on the deck. A side whose vias would leave it does not count as clear, the
-- other-side fallback stays on while awayFrom gave no side (a detour along X), and a via past the
-- deck edge is never inserted.
local function detour(
	out: Route,
	box: Box,
	pad: number,
	nameA: string,
	nameB: string,
	awayFrom: Box?,
	deckEdge: number?
)
	local minX, maxX = box.minX - pad, box.maxX + pad
	local minZ, maxZ = box.minZ - pad, box.maxZ + pad
	local centreX, centreZ = (box.minX + box.maxX) * HALF, (box.minZ + box.maxZ) * HALF
	for index = 1, out.count - 1 do
		local ax, az = out.x[index], out.z[index]
		local bx, bz = out.x[index + 1], out.z[index + 1]
		local startsInside = ax > minX + TOUCH_STUDS
			and ax < maxX - TOUCH_STUDS
			and az > minZ + TOUCH_STUDS
			and az < maxZ - TOUCH_STUDS
		if
			crossesOpenBox(ax, az, bx, bz, minX, maxX, minZ, maxZ)
			and not (startsInside and leavesBox(ax, az, bx, bz, box))
		then
			local alongZ = math.abs(bz - az) >= math.abs(bx - ax)
			local side = 0
			if awayFrom then
				side = if alongZ
					then sign(centreX - (awayFrom.minX + awayFrom.maxX) * HALF)
					else sign(centreZ - (awayFrom.minZ + awayFrom.maxZ) * HALF)
			end
			local fallback = awayFrom == nil or (deckEdge ~= nil and side == 0)
			if side == 0 then
				local offsetA = if alongZ then ax - centreX else az - centreZ
				side = sign(offsetA)
				if math.abs(offsetA) < SIDE_TIE_STUDS then
					side = sign(if alongZ then bx - centreX else bz - centreZ)
					if side == 0 then
						side = 1
					end
				end
			end
			local count, x1, z1, x2, z2, firstIsNear, clear =
				sideVias(ax, az, bx, bz, minX, maxX, minZ, maxZ, alongZ, side)
			if not (clear and onDeck(count, x1, x2, deckEdge)) and fallback then
				local otherCount, otherX1, otherZ1, otherX2, otherZ2, otherFirstIsNear, otherClear =
					sideVias(ax, az, bx, bz, minX, maxX, minZ, maxZ, alongZ, -side)
				if
					otherClear
					and onDeck(otherCount, otherX1, otherX2, deckEdge)
					and not crossesOpenBox(
						ax,
						az,
						otherX1,
						otherZ1,
						box.minX,
						box.maxX,
						box.minZ,
						box.maxZ
					)
				then
					count, x1, z1, x2, z2, firstIsNear =
						otherCount, otherX1, otherZ1, otherX2, otherZ2, otherFirstIsNear
				end
			end
			if deckEdge ~= nil then
				-- [M2] No via ever leaves the deck: a corner past the deck edge is dropped.
				local limit = deckEdge + TOUCH_STUDS
				if count == 2 and math.abs(x2) > limit then
					count = 1
				end
				if count >= 1 and math.abs(x1) > limit then
					if count == 2 then
						count, x1, z1, firstIsNear = 1, x2, z2, false
					else
						count = 0
					end
				end
			end
			if count >= 1 then
				if
					not insertVertex(out, index + 1, x1, z1, if firstIsNear then nameA else nameB)
				then
					return
				end
				if count == 2 then
					insertVertex(out, index + 2, x2, z2, nameB)
				end
			end
			return
		end
	end
end

-- Drops every via (never the end) within ViaReachStuds (flat) of the feet.
local function dropViasNearFeet(out: Route)
	local fx, fz = out.x[1], out.z[1]
	local index = 2
	while index < out.count do
		if flatDistance(fx, fz, out.x[index], out.z[index]) <= Trail.ViaReachStuds then
			removeVertex(out, index)
		else
			index += 1
		end
	end
end

-- RampFoot and RampTop between deck levels: Main->Upper both, Upper->Main both reversed,
-- Ramp->Upper RampTop, Ramp->Main RampFoot (and Main->Ramp RampFoot, Upper->Ramp RampTop).
local function pushLevelVias(out: Route, shape: Shape, fromZone: string, toZone: string)
	if fromZone == toZone then
		return
	end
	local ramp = shape.ramp
	local rampX = (ramp.minX + ramp.maxX) * HALF
	local footZ = ramp.minZ - Trail.RampFootStuds
	local topZ = shape.quarterMinZ + Trail.RampTopStuds
	if toZone == ZONE_UPPER then
		if fromZone == ZONE_MAIN then
			pushVertex(out, rampX, footZ, NAME_RAMP_FOOT)
		end
		pushVertex(out, rampX, topZ, NAME_RAMP_TOP)
	elseif toZone == ZONE_MAIN then
		if fromZone == ZONE_UPPER then
			pushVertex(out, rampX, topZ, NAME_RAMP_TOP)
		end
		pushVertex(out, rampX, footZ, NAME_RAMP_FOOT)
	elseif fromZone == ZONE_MAIN then
		pushVertex(out, rampX, footZ, NAME_RAMP_FOOT)
	else
		pushVertex(out, rampX, topZ, NAME_RAMP_TOP)
	end
end

-- [M2] The awayFrom box for an obstacle whose padded box reaches past the deck edge (the cannons):
-- a band DECK_EDGE_BAND_STUDS wide just outboard of the deck edge on the obstacle's side, over the
-- obstacle's own z span. A detour along Z then takes the inboard side, with no other-side
-- fallback; one along X keeps the ordinary side rule (their centres share z) and its fallback, and
-- detour's deckEdge keeps every via on the deck. nil for every other obstacle.
local function inboardAwayFrom(shape: Shape, box: Box, pad: number): Box?
	local edge = shape.deckHalfX
	if box.minX - pad >= -edge and box.maxX + pad <= edge then
		return nil
	end
	local side = sign((box.minX + box.maxX) * HALF)
	if side == 0 then
		return nil
	end
	local away = _inboardAway
	if side > 0 then
		away.minX, away.maxX = edge, edge + DECK_EDGE_BAND_STUDS
	else
		away.minX, away.maxX = -(edge + DECK_EDGE_BAND_STUDS), -edge
	end
	away.minZ, away.maxZ = box.minZ, box.maxZ
	return away
end

-- Aboard and standing (HullRoot-local XZ): the feet, the level vias, GapInner for a jump
-- (jumpSide +1 starboard, -1 port), the end, the obstacle detours in ObstacleNames order (inboard
-- for one past the deck edge, [M2]), then the vias near the feet are dropped and the route is
-- measured.
function GuideTrailRules.shipRoute(
	out: Route,
	shape: Shape,
	fx: number,
	fz: number,
	ex: number,
	ez: number,
	jumpSide: number?,
	endName: string
)
	resetRoute(out, fx, fz)
	pushLevelVias(
		out,
		shape,
		GuideTrailRules.zone(shape, fx, fz),
		GuideTrailRules.zone(shape, ex, ez)
	)
	if jumpSide ~= nil and jumpSide ~= 0 then
		pushVertex(
			out,
			sign(jumpSide) * (shape.deckHalfX - Trail.GapInsetStuds),
			ez,
			NAME_GAP_INNER
		)
	end
	pushVertex(out, ex, ez, endName)
	local pad = Trail.ObstaclePadStuds
	for _, obstacle in Trail.ObstacleNames do
		local box = shape.obstacles[obstacle]
		local nameA, nameB = VIA_A[obstacle], VIA_B[obstacle]
		if box and nameA and nameB then
			local away = inboardAwayFrom(shape, box, pad)
			detour(out, box, pad, nameA, nameB, away, if away then shape.deckHalfX else nil)
		end
	end
	dropViasNearFeet(out)
	measure(out)
end

-- In the water (HullRoot-local XZ): the feet, the end, then one detour around the hull box
-- inflated by HullSwimPadStuds (vias HullA, HullB), then one around each SwimObstacleNames box in
-- shape.swimObstacles, inflated the same, on the side away from the hull (cycle 8, #22).
function GuideTrailRules.swimRoute(
	out: Route,
	shape: Shape,
	fx: number,
	fz: number,
	ex: number,
	ez: number,
	endName: string
)
	resetRoute(out, fx, fz)
	pushVertex(out, ex, ez, endName)
	local hull = shape.hull
	detour(out, hull, Trail.HullSwimPadStuds, NAME_HULL_A, NAME_HULL_B)
	local swimObstacles = shape.swimObstacles
	if swimObstacles then
		for _, obstacle in Trail.SwimObstacleNames do
			local box = swimObstacles[obstacle]
			local nameA, nameB = VIA_A[obstacle], VIA_B[obstacle]
			if box and nameA and nameB then
				detour(out, box, Trail.HullSwimPadStuds, nameA, nameB, hull)
			end
		end
	end
	dropViasNearFeet(out)
	measure(out)
end

-- On the pier or the beach (world XZ): the feet, PierEntry when the feet are off the pier, the end.
function GuideTrailRules.worldRoute(
	out: Route,
	fx: number,
	fz: number,
	ex: number,
	ez: number,
	endName: string
)
	resetRoute(out, fx, fz)
	local entry = Trail.PierEntry
	if math.abs(fx - entry.X) > Trail.PierHalfWidthStuds or fz > Trail.PierShoreZ then
		pushVertex(out, entry.X, entry.Z, NAME_PIER_ENTRY)
	end
	pushVertex(out, ex, ez, endName)
	dropViasNearFeet(out)
	measure(out)
end

-- Overwrites vertex 1 with the live feet and re-measures. Called every frame; no allocation.
function GuideTrailRules.setFeet(out: Route, x: number, z: number)
	if out.count < 1 then
		return
	end
	out.x[1], out.z[1] = x, z
	if out.count >= 2 then
		out.seg[2] = flatDistance(x, z, out.x[2], out.z[2])
	end
	sumLength(out)
end

-- The point u studs before the end along the polyline, and the unit direction of its segment
-- toward the end. u clamps to [0, length]; zero-length segments are skipped.
function GuideTrailRules.pointAt(route: Route, u: number): (number, number, number, number)
	local remaining = math.clamp(u, 0, math.max(route.length, 0))
	local directionX, directionZ = DEFAULT_DIRECTION_X, DEFAULT_DIRECTION_Z
	for index = route.count, 2, -1 do
		local length = route.seg[index]
		if length > EPSILON then
			directionX = (route.x[index] - route.x[index - 1]) / length
			directionZ = (route.z[index] - route.z[index - 1]) / length
			if remaining <= length then
				return route.x[index] - directionX * remaining,
					route.z[index] - directionZ * remaining,
					directionX,
					directionZ
			end
			remaining -= length
		end
	end
	return route.x[1], route.z[1], directionX, directionZ
end

-- The visible window of u: from StartGapStuds ahead of the feet back ShowStuds toward the end,
-- never nearer the end than EndGapStuds.
function GuideTrailRules.window(length: number): (number, number)
	local uMax = length - Trail.StartGapStuds
	local uMin = math.max(Trail.EndGapStuds, uMax - Trail.ShowStuds)
	return uMin, uMax
end

-- Slot k's u at a march phase: EndGapStuds + PitchStuds x (k - phase).
function GuideTrailRules.slotU(k: number, phase: number): number
	return Trail.EndGapStuds + Trail.PitchStuds * (k - phase)
end

-- The first slot index inside [uMin, uMax] and how many slots fit (at most Chevrons). The grid is
-- anchored at the route end; when the phase wraps, the same set of positions maps onto itself.
function GuideTrailRules.slots(uMin: number, uMax: number, phase: number): (number, number)
	local endGap, pitch = Trail.EndGapStuds, Trail.PitchStuds
	local kMin = math.ceil((uMin - endGap) / pitch + phase)
	local kMax = math.floor((uMax - endGap) / pitch + phase)
	return kMin, math.min(Trail.Chevrons, math.max(0, kMax - kMin + 1))
end

-- Whether the Tip row (at u - RowStuds) and the Base row (at u + RowStuds) of a chevron centred at
-- u lie inside [uMin, uMax]. The Mid row always does: slots draws only centres inside. So a chevron
-- enters at the feet end and leaves at the target end one opaque row at a time (round 2; replaces
-- round 1's fade).
function GuideTrailRules.rowsShown(u: number, uMin: number, uMax: number): (boolean, boolean)
	local tipU, baseU = u - Trail.RowStuds, u + Trail.RowStuds
	return tipU >= uMin and tipU <= uMax, baseU >= uMin and baseU <= uMax
end

-- Colour band at u: 1 at the feet end of the window, ColorSteps at the far end (1 when the window
-- is empty).
function GuideTrailRules.band(u: number, uMin: number, uMax: number): number
	local steps = Trail.ColorSteps
	if uMax <= uMin then
		return 1
	end
	return math.clamp(math.floor(steps * (uMax - u) / (uMax - uMin)) + 1, 1, steps)
end

-- The obstacle rule: raw when it rises at most StepMaxStuds above previous, else previous. Any
-- drop is accepted.
function GuideTrailRules.settle(previous: number, raw: number): number
	if raw <= previous + Trail.StepMaxStuds then
		return raw
	end
	return previous
end

-- The cells a height sample at coord touches on one axis (cycle 8, #24): floor((coord - slack) /
-- size) to floor((coord + slack) / size). One cell, or both cells of an edge within slack of it;
-- the pair is the same whichever side of the edge float noise puts the sample.
function GuideTrailRules.cellSpan(coord: number, size: number, slack: number): (number, number)
	return math.floor((coord - slack) / size), math.floor((coord + slack) / size)
end

-- Tilt helpers (round 2), used by GuideTrail's camera tilt.

-- Smoothstep, t^2 (3 - 2t), with t clamped to [0, 1].
function GuideTrailRules.tiltEase(t: number): number
	local clamped = math.clamp(t, 0, 1)
	return clamped * clamped * (3 - 2 * clamped)
end

-- A look vector's downward pitch in degrees (positive looks down).
function GuideTrailRules.pitchDeg(look: Vector3): number
	return math.deg(math.asin(math.clamp(-look.Y, -1, 1)))
end

-- The unit vector with look's yaw at the given downward pitch. A look with no flat part (straight
-- up or down) comes back unchanged.
function GuideTrailRules.withPitch(look: Vector3, pitchDeg: number): Vector3
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < FLAT_EPSILON then
		return look
	end
	local radians = math.rad(pitchDeg)
	return flat.Unit * math.cos(radians) - Vector3.new(0, math.sin(radians), 0)
end

-- One line per problem; an empty list means the trail can use Guide.Trail as configured.
function GuideTrailRules.validate(): { string }
	local problems: { string } = {}
	local trail: { [string]: any }? = (Balance.Guide :: any).Trail
	if trail == nil or type(trail) ~= "table" then
		table.insert(problems, "Balance.Guide.Trail is missing")
		return problems
	end
	for _, row in KEY_TYPES do
		local key, wanted = row[1], row[2]
		local actual = typeof(trail[key])
		if actual ~= wanted then
			table.insert(
				problems,
				string.format("Balance.Guide.Trail.%s is a %s, not a %s", key, actual, wanted)
			)
		end
	end
	if #problems > 0 then
		return problems -- the checks below read every key
	end
	for _, key in POSITIVE_KEYS do
		if trail[key] <= 0 then
			table.insert(problems, "Balance.Guide.Trail." .. key .. " must be above 0")
		end
	end
	for _, key in INTEGER_KEYS do
		if trail[key] ~= math.floor(trail[key]) then
			table.insert(problems, "Balance.Guide.Trail." .. key .. " must be a whole number")
		end
	end
	if #problems > 0 then
		return problems -- the checks below divide by these keys
	end
	if trail.Chevrons < math.ceil(trail.ShowStuds / trail.PitchStuds) + 1 then
		table.insert(problems, "Balance.Guide.Trail.Chevrons < ceil(ShowStuds / PitchStuds) + 1")
	end
	if CHEVRON_ROWS * trail.RowStuds >= trail.PitchStuds then
		table.insert(problems, "Balance.Guide.Trail: 3 x RowStuds >= PitchStuds")
	end
	if trail.WidthStuds - 2 * trail.RowNarrowStuds < MIN_TIP_STUDS then
		table.insert(problems, "Balance.Guide.Trail: WidthStuds - 2 x RowNarrowStuds < 0.5")
	end
	for _, key in GRID_KEYS do
		local cells = trail[key] / GRID_STUDS
		if math.abs(cells - math.round(cells)) > EPSILON then
			table.insert(problems, "Balance.Guide.Trail." .. key .. " is off the 0.5 grid")
		end
	end
	if trail.ProfileStepStuds > trail.StepMaxStuds then
		table.insert(problems, "Balance.Guide.Trail.ProfileStepStuds > StepMaxStuds")
	end
	if trail.MaxVertices < MIN_ROUTE_VERTICES then
		table.insert(problems, "Balance.Guide.Trail.MaxVertices < 5")
	end
	local names = trail.ObstacleNames
	if #names == 0 then
		table.insert(problems, "Balance.Guide.Trail.ObstacleNames is empty")
	end
	for index, name in names do
		if type(name) ~= "string" then
			table.insert(
				problems,
				string.format(
					"Balance.Guide.Trail.ObstacleNames[%s] is not a string",
					tostring(index)
				)
			)
		end
	end
	for index, name in trail.SwimObstacleNames do -- may be empty (cycle 8)
		if type(name) ~= "string" then
			table.insert(
				problems,
				string.format(
					"Balance.Guide.Trail.SwimObstacleNames[%s] is not a string",
					tostring(index)
				)
			)
		end
	end
	for _, key in NON_NEGATIVE_KEYS do
		if trail[key] < 0 then
			table.insert(problems, "Balance.Guide.Trail." .. key .. " is below 0")
		end
	end
	for index, step in trail.TiltSteps do
		if
			type(step) ~= "number"
			or step ~= math.floor(step)
			or step < FIRST_GUIDE_STEP
			or step > LAST_GUIDE_STEP
		then
			table.insert(
				problems,
				string.format(
					"Balance.Guide.Trail.TiltSteps[%s] = %s is not a GuideStep in 1..8",
					tostring(index),
					tostring(step)
				)
			)
		end
	end
	if trail.TiltPitchDeg >= MAX_TILT_PITCH_DEG then
		table.insert(problems, "Balance.Guide.Trail.TiltPitchDeg >= 75")
	end
	if trail.TiltKeepDeg < trail.TiltInputDeg then
		table.insert(problems, "Balance.Guide.Trail.TiltKeepDeg < TiltInputDeg")
	end
	if trail.TiltHiddenChevrons > trail.Chevrons then
		table.insert(problems, "Balance.Guide.Trail.TiltHiddenChevrons > Chevrons")
	end
	return problems
end

return table.freeze(GuideTrailRules)
