--!strict
-- GuideTrail: the tutorial guide's ground trail, "Ember Path" (cycle 7). Only GuideView requires
-- it, and only while Balance.Guide.Trail.Enabled.
-- - Up to Guide.Trail.Chevrons stepped voxel chevrons (three opaque Neon boxes each: rows 4, 2.5
--   and 1 wide at the defaults) lie flat on the pier, the deck, the ramp treads or the water, from
--   the feet toward the current World cue's stand point. The colour steps from pink-red at the
--   feet to yellow, and the chevrons march toward the target one PitchStuds per MarchSeconds (still
--   under reduced motion). At the window ends whole rows appear and vanish: nothing is ever
--   translucent.
-- - update(...) runs at GuideView's snapshot tick, for every cue: the mode (a trail only with a
--   standing or swimming World cue; never with a Button or Wait cue, at the helm, or Off), the
--   route (GuideTrailRules), the height profile from cached raycasts, the avatar's bounding box,
--   the tick attributes, and the camera tilt's eligibility and helm restore.
-- - render(...) runs in GuideView's Camera+1 render step for World cues. It places the chevrons
--   from this frame's HullRoot.CFrame with one BulkMoveTo, draws only chevrons whose centre is on
--   screen and at least NearCameraStuds deep, and answers whether at least OnScreenMinChevrons are
--   clear (on screen and not behind the avatar's screen box); GuideView's edge arrow yields only
--   then. Per frame: at most 16 projections, no raycast, no FindFirstChild, no Instance, table or
--   string creation.
-- - The look-down tilt (round 2): on each tutorial leg in TiltSteps (spawn and boarding), once
--   the avatar hides the trail with the camera still, the camera's pitch eases once to
--   TiltPitchDeg, and eases back at the helm. It writes only workspace.CurrentCamera.CFrame,
--   only inside a temporary render binding at Camera+2, and stops for good on camera input.
-- - It writes only its own parts (Folder "GuideTrail" under the local Camera: made at the first
--   Shown tick, destroyed when the guide goes Off), the GuideTrail* attributes on GuideLayer
--   (client-local, never replicated), and the camera pitch inside a tilt ease. It fires nothing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- GuideView's GuideLayer geometry (its _layer table), in pixels.
export type LayerGeometry = { x: number, y: number, width: number, height: number }

-- The parts of GuideView's cue and snapshot this module reads. fight [M2]: the fight chain runs,
-- so no tilt (TiltSteps name TutorialSteps).
type CueView = { kind: string, target: string? }
type SnapshotView = {
	step: number?,
	atHelm: boolean,
	aboard: boolean,
	inWater: boolean,
	fight: boolean?,
}

type GuideTrailModule = {
	start: (layer: Frame) -> boolean,
	update: (
		cue: CueView,
		snapshot: SnapshotView,
		ship: Model?,
		hullRoot: BasePart?,
		root: BasePart?,
		worldKind: string,
		worldLocal: Vector3,
		worldPart: BasePart?,
		shipLocals: { [string]: Vector3 }
	) -> (),
	render: (now: number, camera: Camera, reducedMotion: boolean, layer: LayerGeometry) -> boolean,
	hide: () -> (),
	destroy: () -> (),
}

-- The top level never waits: a module missing here makes this a stub whose start returns false,
-- and GuideView then runs the cycle-6 guide.
local REQUIRED_MODULES: { { string } } = {
	{ "Config", "Balance" },
	{ "GuideRules" },
	{ "GuideTrailRules" },
}

local function missingModules(): { string }
	local missing: { string } = {}
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	for _, path in REQUIRED_MODULES do
		local node: Instance? = shared
		for _, name in path do
			node = if node then node:FindFirstChild(name) else nil
		end
		if node == nil or not node:IsA("ModuleScript") then
			table.insert(missing, "Shared." .. table.concat(path, "."))
		end
	end
	return missing
end

local missingNames = missingModules()
if #missingNames > 0 then
	local stub: GuideTrailModule = {
		start = function(_layer: Frame): boolean
			warn(
				"GuideTrail: ReplicatedStorage is missing "
					.. table.concat(missingNames, ", ")
					.. "; no ground trail"
			)
			return false
		end,
		update = function() end,
		render = function(): boolean
			return false
		end,
		hide = function() end,
		destroy = function() end,
	}
	return table.freeze(stub)
end

-- Every module below exists (checked above), so each WaitForChild returns at once.
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local GuideRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GuideRules"))
local GuideTrailRules =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GuideTrailRules"))

type Box = GuideTrailRules.Box

-- Art constants (the ShipVisuals precedent), stepped per chevron from the feet to the target.
local TRAIL_NEAR_COLOR = Color3.fromHex("FF3B6B") -- pink-red, at the feet
local TRAIL_MID_COLOR = Color3.fromHex("FF7A2F") -- orange
local TRAIL_FAR_COLOR = Color3.fromHex("FFD24A") -- yellow, toward the target

local Trail = Balance.Guide.Trail

local FOLDER_NAME = "GuideTrail"
local PART_NAME_FORMAT = "Chevron%02d%s"
local ROW_NAMES: { string } = { "Base", "Mid", "Tip" } -- back to front
local ROWS = 3
local ROW_BASE = 1
local ROW_MID = 2
local ROW_TIP = 3
local CHEVRON_HALF_ROWS = 1.5 -- a chevron reaches this many RowStuds either side of its centre
local PROFILE_SPARE_SAMPLES = 2 -- the feet sample, and one past the lowest u a chevron can reach
local PROFILE_LABEL = "HoldFastGuideTrail"
local SHOWN = 0 -- a row's Transparency: opaque or gone, never between
local GONE = 1

local KIND_OFF = GuideRules.Kind.Off
local KIND_WORLD = GuideRules.Kind.World

-- GuideView's World cue kinds (its WORLD_* constants) and target names.
local WORLD_KIND_SHIP = "Ship"
local WORLD_KIND_JUMP = "Jump"
local WORLD_KIND_GANGPLANK = "Gangplank"
local TARGET_GANGPLANK = "Gangplank"
local TARGET_LADDER_PORT = "LadderPort"
local TARGET_LADDER_STARBOARD = "LadderStarboard"

-- Own-ship parts the shape is read from (the obstacles come from Guide.Trail.ObstacleNames).
local HULL_BODY_NAME = "HullBody"
local RAMP_NAME = "QuarterdeckRamp"
local QUARTERDECK_NAME = "Quarterdeck"
local SHIPS_FOLDER_NAME = "Ships"

local STATE_OFF = "Off"
local STATE_HIDDEN = "Hidden"
local STATE_SHOWN = "Shown"
local FRAME_NONE = ""
local FRAME_WORLD = "World"
local FRAME_SHIP = "Ship"
local ROUTE_NONE = ""
local ROUTE_NO_SHAPE = "NoShape"
local ROUTE_TOO_FAR = "TooFar"
local ROUTE_SEPARATOR = ">"
local POLYLINE_SEPARATOR = ";"
local POLYLINE_POINT_FORMAT = "%.1f,%.1f"

-- The look-down tilt (round 2): its GuideTrailTilt states and its temporary render binding, which
-- runs after the engine camera (Camera) and the guide's own step (Camera + 1).
local TILT_IDLE = "Idle"
local TILT_TILTING = "Tilting"
local TILT_TILTED = "Tilted"
local TILT_RESTORING = "Restoring"
local TILT_DONE = "Done"
local TILT_OFF = "Off"
local TILT_BINDING = "HoldFastGuideTilt"
local TILT_PRIORITY = Enum.RenderPriority.Camera.Value + 2
local NOT_WATCHING = -1 -- hiddenSince while the trigger is not counting

-- Debug attributes on GuideLayer; this module is their only writer.
local ATTR = table.freeze({
	Trail = "GuideTrail", -- "Shown", "Hidden" or "Off"
	Frame = "GuideTrailFrame", -- "World", "Ship" or ""
	Route = "GuideTrailRoute", -- vertex names joined by ">", or NoShape / TooFar
	Polyline = "GuideTrailPolyline", -- the vias and the end in the route frame, "x,z;x,z"
	Count = "GuideTrailCount", -- slots at phase 0
	Length = "GuideTrailLength", -- route length, 1 decimal
	Start = "GuideTrailStart", -- world point at the window's feet end
	End = "GuideTrailEnd", -- world end at its surface height
	EndLocal = "GuideTrailEndLocal", -- HullRoot-local end, Ship frame only
	Drawn = "GuideTrailDrawn", -- (render) chevrons with a row shown
	OnScreen = "GuideTrailOnScreen", -- (render) at least OnScreenMinChevrons clear, with the hold
	Clear = "GuideTrailClear", -- (render) chevrons on screen and not behind the avatar
	Hidden = "GuideTrailHidden", -- (render) chevrons on screen but behind the avatar
	Phase = "GuideTrailPhase", -- (render) the march phase, 2 decimals
	Tilt = "GuideTrailTilt", -- Idle, Tilting, Tilted, Restoring, Done or Off
	TiltFrom = "GuideTrailTiltFrom", -- the pitch the last tilt started from, 1 decimal
})

local HALF = 0.5
local EPSILON = 1e-9
local SAMPLE_SLACK = 1e-6 -- a profile sample exactly at a chevron's edge counts as under it
-- A height sample within this of a cell edge reads both cells (four at a corner) and takes the
-- highest, so float noise never decides between deck and water (cycle 8, #24). Like
-- GuideTrailRules' TOUCH_STUDS, a float tolerance, not a design tunable.
local CELL_EDGE_SLACK_STUDS = 0.001
local TENTHS = 10
local HUNDREDTHS = 100
local CORNER_SIGNS: { number } = { -HALF, HALF }
local BOX_CORNERS = 8
-- Cell keys: whole cell indices, offset into [0, 2^20) and packed into one exact number.
local CELL_KEY_OFFSET = 2 ^ 19
local CELL_KEY_SPAN = 2 ^ 20
local MISS = -math.huge -- a ship cell whose ray hit nothing: water lies under it
-- The ramp, the quarterdeck and every obstacle must lie inside the hull box (a half-streamed ship
-- reads as NoShape and is tried again next tick).
local SHAPE_SLACK_STUDS = 0.05

type Pool = {
	folder: Folder?,
	parts: { BasePart }, -- Chevrons x ROWS, slot by slot: Base, Mid, Tip
	cframes: { CFrame }, -- BulkMoveTo's targets, same order; hidden slots keep theirs
	transparency: { number }, -- per part, the Transparency last written (SHOWN or GONE)
	band: { number }, -- per slot, the colour band last written
	inWindow: { boolean }, -- per slot: the last move placed a chevron there
	tipShown: { boolean }, -- per slot: its Tip row lies inside the window (rowsShown)
	baseShown: { boolean }, -- per slot: its Base row lies inside the window
}

type Profile = {
	count: number,
	topU: number, -- u of sample 1 (the feet at the tick); sample i sits at topU - (i-1) x step
	height: { number }, -- settled surface height: world Y, or HullRoot-local Y in the Ship frame
	water: { boolean },
}

type ShapeMemo = {
	ship: Model?,
	hullRoot: BasePart?,
	complete: boolean,
	shape: GuideTrailRules.Shape,
	quarterdeck: Box,
}

type RouteMemo = {
	frame: string,
	count: number, -- 0 forces the next Shown tick to rewrite Route and Polyline
	x: { number },
	z: { number },
	name: { string },
	points: { string },
}

type Derived = {
	palette: { Color3 },
	rowOffsets: { CFrame },
	obstacleBoxes: { [string]: Box },
	swimObstacleBoxes: { [string]: Box }, -- one per SwimObstacleNames entry (cycle 8)
	profileCapacity: number,
	worldRay: Vector3,
}

type TrailState = {
	layer: Frame?,
	state: string,
	frame: string,
	swim: boolean, -- a ladder route: every sample is the sea surface
	hullRoot: BasePart?,
	root: BasePart?,
	humanoid: Humanoid?, -- the root's Humanoid, re-found when the root changes (the tilt's subject)
	humanoidRoot: BasePart?,
	hasBox: boolean, -- boxCorners hold this tick's avatar bounding box, in root space
	dirty: boolean, -- the route, profile or pool changed since the last move
	lastPhase: number,
	lastFeetX: number,
	lastFeetZ: number,
	lastHullCFrame: CFrame,
	kMin: number, -- the slots the last move drew
	count: number,
	drawn: number, -- GuideTrailDrawn as last written
	onScreen: boolean, -- GuideTrailOnScreen as last written
	clear: number, -- GuideTrailClear as last written
	hidden: number, -- GuideTrailHidden as last written
	lastOnScreenAt: number, -- (render) when OnScreenMinChevrons were last clear
	lastPhaseWrite: number,
	lastVectorWrite: number,
	bulkFailed: boolean,
	cameraConnection: RBXScriptConnection?, -- lives for the session, like the module
}

type TiltState = {
	state: string, -- TILT_*; mirrored to GuideTrailTilt
	step: number?, -- the GuideStep update last saw
	eligible: boolean, -- set by update each tick; read by the trigger in render
	tiltedStep: number?, -- the GuideStep whose tilt is spent
	hiddenSince: number, -- NOT_WATCHING, or when the trigger's checks started holding
	seenValid: boolean, -- lastSeenPitch holds the pitch the trigger's watch started at
	lastSeenPitch: number,
	fromPitch: number, -- the pitch the tilt started from (the helm restores to it)
	easeFrom: number,
	easeTo: number,
	startedAt: number,
	lastWritten: number, -- the pitch the ease wrote last
	drift: number, -- your pitch input summed over the running ease
	restoring: boolean, -- the running ease is the helm restore
	bound: boolean, -- TILT_BINDING is bound
	camera: Camera?, -- the camera the ease writes
	reducedMotion: boolean, -- as render last saw it
	vr: boolean, -- UserInputService.VREnabled, read in start
}

local function newBox(): Box
	return { minX = 0, maxX = 0, minZ = 0, maxZ = 0 }
end

local _st: TrailState = {
	layer = nil,
	state = "",
	frame = FRAME_NONE,
	swim = false,
	hullRoot = nil,
	root = nil,
	humanoid = nil,
	humanoidRoot = nil,
	hasBox = false,
	dirty = true,
	lastPhase = -1,
	lastFeetX = 0,
	lastFeetZ = 0,
	lastHullCFrame = CFrame.identity,
	kMin = 0,
	count = 0,
	drawn = -1,
	onScreen = false,
	clear = -1,
	hidden = -1,
	lastOnScreenAt = -math.huge,
	lastPhaseWrite = -math.huge,
	lastVectorWrite = -math.huge,
	bulkFailed = false,
	cameraConnection = nil,
}

local _tilt: TiltState = {
	state = TILT_IDLE,
	step = nil,
	eligible = false,
	tiltedStep = nil,
	hiddenSince = NOT_WATCHING,
	seenValid = false,
	lastSeenPitch = 0,
	fromPitch = 0,
	easeFrom = 0,
	easeTo = 0,
	startedAt = 0,
	lastWritten = 0,
	drift = 0,
	restoring = false,
	bound = false,
	camera = nil,
	reducedMotion = false,
	vr = false,
}

local _pool: Pool = {
	folder = nil,
	parts = {},
	cframes = {},
	transparency = {},
	band = {},
	inWindow = {},
	tipShown = {},
	baseShown = {},
}
local _derived: Derived = {
	palette = {},
	rowOffsets = {},
	obstacleBoxes = {},
	swimObstacleBoxes = {},
	profileCapacity = 0,
	worldRay = Vector3.zero,
}
local _shapeMemo: ShapeMemo = {
	ship = nil,
	hullRoot = nil,
	complete = false,
	shape = {
		deckHalfX = 0,
		hull = newBox(),
		ramp = newBox(),
		quarterMinZ = 0,
		obstacles = {},
		swimObstacles = {},
	},
	quarterdeck = newBox(),
}
-- Buffers sized in start, once Guide.Trail has validated.
local _route: GuideTrailRules.Route = { count = 0, x = {}, z = {}, name = {}, seg = {}, length = 0 }
local _profile: Profile = { count = 0, topU = 0, height = {}, water = {} }
local _routeMemo: RouteMemo = { frame = "", count = 0, x = {}, z = {}, name = {}, points = {} }
-- The avatar's bounding-box corners in root space, read at the tick (8 entries).
local _boxCorners: { Vector3 } = table.create(BOX_CORNERS, Vector3.zero)

-- Height caches. Ship cells: HullRoot-local Y (or MISS) per ShipCellStuds cell, cleared with a new
-- ship or HullRoot. World cells: world Y (at least SeaLevelY) per WorldCellStuds cell, kept for the
-- session because the world is anchored. destroy() keeps both.
local _shipCells: { [number]: number } = {}
local _worldCells: { [number]: number } = {}

local _shipParams = RaycastParams.new()
_shipParams.FilterType = Enum.RaycastFilterType.Include
local _worldParams = RaycastParams.new()
_worldParams.FilterType = Enum.RaycastFilterType.Exclude
_worldParams.IgnoreWater = true
-- The world rays' exclusion list as last set: Workspace.Ships, then every player's character in
-- Players:GetPlayers() order (cycle 8, #23). count -1 forces the first build.
local _worldFilter: { count: number, list: { Instance } } = { count = -1, list = {} }

local GuideTrail = {} :: GuideTrailModule

local function roundTo(value: number, scale: number): number
	return math.round(value * scale) / scale
end

local function setLayerAttribute(name: string, value: unknown)
	local layer = _st.layer
	if layer and layer:GetAttribute(name) ~= value then
		layer:SetAttribute(name, value)
	end
end

local function setDrawn(drawn: number)
	local layer = _st.layer
	if drawn ~= _st.drawn and layer then
		_st.drawn = drawn
		layer:SetAttribute(ATTR.Drawn, drawn)
	end
end

local function setOnScreen(onScreen: boolean)
	local layer = _st.layer
	if onScreen ~= _st.onScreen and layer then
		_st.onScreen = onScreen
		layer:SetAttribute(ATTR.OnScreen, onScreen)
	end
end

local function setClearHidden(clear: number, hidden: number)
	local layer = _st.layer
	if layer == nil then
		return
	end
	if clear ~= _st.clear then
		_st.clear = clear
		layer:SetAttribute(ATTR.Clear, clear)
	end
	if hidden ~= _st.hidden then
		_st.hidden = hidden
		layer:SetAttribute(ATTR.Hidden, hidden)
	end
end

-- Pool -------------------------------------------------------------------------------------------

local function setPartTransparency(index: number, transparency: number)
	local pool = _pool
	if pool.transparency[index] ~= transparency then
		pool.transparency[index] = transparency
		pool.parts[index].Transparency = transparency
	end
end

local function setSlotBand(slot: number, band: number)
	local pool = _pool
	if pool.band[slot] == band then
		return
	end
	pool.band[slot] = band
	local color = _derived.palette[band]
	local first = (slot - 1) * ROWS
	for row = 1, ROWS do
		pool.parts[first + row].Color = color
	end
end

-- Destroys the folder and forgets its parts; the next Shown tick builds a new pool.
local function releasePool()
	local pool = _pool
	local folder = pool.folder
	pool.folder = nil
	table.clear(pool.parts)
	table.clear(pool.cframes)
	table.clear(pool.transparency)
	table.clear(pool.band)
	table.clear(pool.inWindow)
	table.clear(pool.tipShown)
	table.clear(pool.baseShown)
	_st.count = 0
	_st.dirty = true
	if folder then
		folder:Destroy()
	end
end

-- The pool: Folder "GuideTrail" under the local Camera with Chevron01Base, Chevron01Mid,
-- Chevron01Tip ... ChevronNNTip. Built at the first Shown tick, never in render.
local function ensurePool(): boolean
	local folder = _pool.folder
	if folder and folder.Parent ~= nil then
		return true
	end
	releasePool() -- a folder an old camera took with it
	local camera = workspace.CurrentCamera
	if camera == nil then
		return false
	end
	local newFolder = Instance.new("Folder")
	newFolder.Name = FOLDER_NAME
	for slot = 1, Trail.Chevrons do
		for row = 1, ROWS do
			local part = Instance.new("Part")
			part.Name = string.format(PART_NAME_FORMAT, slot, ROW_NAMES[row])
			part.Size = Vector3.new(
				Trail.WidthStuds - (row - 1) * Trail.RowNarrowStuds,
				Trail.ThickStuds,
				Trail.RowStuds
			)
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Locked = true
			part.Material = Enum.Material.Neon
			part.Color = _derived.palette[1]
			part.Transparency = GONE
			part.Parent = newFolder
			local index = (slot - 1) * ROWS + row
			_pool.parts[index] = part
			_pool.cframes[index] = part.CFrame
			_pool.transparency[index] = GONE
		end
		_pool.band[slot] = 1
		_pool.inWindow[slot] = false
		_pool.tipShown[slot] = false
		_pool.baseShown[slot] = false
	end
	newFolder.Parent = camera
	_pool.folder = newFolder
	_st.dirty = true
	return true
end

-- A replaced CurrentCamera: the folder follows it, or is rebuilt if the old camera took it.
local function onCameraChanged()
	local folder = _pool.folder
	local camera = workspace.CurrentCamera
	if folder == nil or camera == nil or folder.Parent == camera then
		return
	end
	local moved = pcall(function()
		folder.Parent = camera
	end)
	if not moved then
		releasePool()
	end
end

-- Camera tilt (round 2) --------------------------------------------------------------------------

local function setTiltState(state: string)
	_tilt.state = state
	setLayerAttribute(ATTR.Tilt, state)
end

-- Unbinds a running ease. Every path that ends an ease comes through here.
local function stopTiltEase()
	local tilt = _tilt
	if tilt.bound then
		tilt.bound = false
		RunService:UnbindFromRenderStep(TILT_BINDING)
	end
	tilt.camera = nil
end

local function forgetTiltWatch()
	_tilt.hiddenSince = NOT_WATCHING
	_tilt.seenValid = false
end

-- The engine camera follows your own avatar: Custom, with your Humanoid as its subject.
local function cameraFollowsAvatar(camera: Camera): boolean
	local humanoid = _st.humanoid
	return camera.CameraType == Enum.CameraType.Custom
		and humanoid ~= nil
		and camera.CameraSubject == humanoid
end

-- Not first person: the camera sits at least TiltMinZoomStuds from its Focus.
local function cameraZoomedOut(camera: Camera): boolean
	return (camera.CFrame.Position - camera.Focus.Position).Magnitude >= Trail.TiltMinZoomStuds
end

-- Rotates the camera about its Focus to the given downward pitch, keeping the yaw and the distance
-- (the engine's zoom and occlusion pull-in). The only camera write in this module.
local function writePitch(camera: Camera, pitchDeg: number)
	local focus = camera.Focus.Position
	local distance = (camera.CFrame.Position - focus).Magnitude
	local look = GuideTrailRules.withPitch(camera.CFrame.LookVector, pitchDeg)
	camera.CFrame = CFrame.lookAt(focus - look * distance, focus)
end

-- One eased frame; the binding calls it in pcall. It stops (Done) when the camera changed, stopped
-- following your avatar or went first person, or when your own pitch input since the ease began,
-- summed frame by frame, passes TiltInputDeg: a slow drag adds up and stops it like a fast one.
local function tiltStep()
	local tilt = _tilt
	local camera = workspace.CurrentCamera
	if
		camera == nil
		or camera ~= tilt.camera
		or not cameraFollowsAvatar(camera)
		or not cameraZoomedOut(camera)
	then
		stopTiltEase()
		setTiltState(TILT_DONE)
		return
	end
	tilt.drift += GuideTrailRules.pitchDeg(camera.CFrame.LookVector) - tilt.lastWritten
	if math.abs(tilt.drift) > Trail.TiltInputDeg then
		stopTiltEase()
		setTiltState(TILT_DONE)
		return
	end
	local t = (os.clock() - tilt.startedAt) / Trail.TiltSeconds
	local pitch = tilt.easeFrom + (tilt.easeTo - tilt.easeFrom) * GuideTrailRules.tiltEase(t)
	writePitch(camera, pitch)
	tilt.lastWritten = pitch
	if t >= 1 then
		stopTiltEase()
		setTiltState(if tilt.restoring then TILT_DONE else TILT_TILTED)
	end
end

local function onTiltStep()
	local ok, err = pcall(tiltStep)
	if not ok then
		stopTiltEase()
		setTiltState(TILT_OFF)
		warn("GuideTrail: camera tilt dropped: " .. tostring(err))
	end
end

-- Starts an ease from one pitch to another: a tilt, or the helm restore.
local function beginTiltEase(camera: Camera, from: number, to: number, restoring: boolean)
	local tilt = _tilt
	tilt.easeFrom, tilt.easeTo, tilt.lastWritten = from, to, from
	tilt.drift = 0
	tilt.startedAt = os.clock()
	tilt.restoring = restoring
	tilt.camera = camera
	forgetTiltWatch()
	if not restoring then
		tilt.fromPitch = from
		tilt.tiltedStep = tilt.step
		setLayerAttribute(ATTR.TiltFrom, roundTo(from, TENTHS))
	end
	setTiltState(if restoring then TILT_RESTORING else TILT_TILTING)
	if not tilt.bound then
		tilt.bound = true
		RunService:BindToRenderStep(TILT_BINDING, TILT_PRIORITY, onTiltStep)
	end
end

-- At the helm: a tilt still running stops where it is; a tilted camera eases back to the pitch it
-- started from, unless you re-aimed it (then it stays yours). Under reduced motion it is one write.
local function restoreTiltAtHelm()
	local tilt = _tilt
	if tilt.state == TILT_TILTING then
		stopTiltEase()
		setTiltState(TILT_TILTED)
	end
	if tilt.state ~= TILT_TILTED then
		return
	end
	local camera = workspace.CurrentCamera
	if camera == nil or not cameraFollowsAvatar(camera) then
		setTiltState(TILT_DONE)
		return
	end
	local pitch = GuideTrailRules.pitchDeg(camera.CFrame.LookVector)
	if math.abs(pitch - tilt.lastWritten) > Trail.TiltKeepDeg then
		setTiltState(TILT_DONE) -- you re-aimed: the camera stays as you set it
		return
	end
	if tilt.reducedMotion then
		writePitch(camera, tilt.fromPitch)
		tilt.lastWritten = tilt.fromPitch
		setTiltState(TILT_DONE)
		return
	end
	beginTiltEase(camera, pitch, tilt.fromPitch, true)
end

-- The tilt's tick: eligibility for the trigger, and the helm restore. update calls it on every
-- cue but Off.
local function tiltTick(snapshot: SnapshotView)
	local tilt = _tilt
	local step = snapshot.step
	if step ~= tilt.step then
		tilt.step = step
		forgetTiltWatch()
	end
	if tilt.state == TILT_OFF then
		tilt.eligible = false
		return
	end
	if snapshot.atHelm then
		tilt.eligible = false
		forgetTiltWatch()
		restoreTiltAtHelm()
		return
	end
	tilt.eligible = Trail.TiltEnabled
		and not tilt.bound
		and snapshot.fight ~= true -- [M2] FightSteps 1-2 must not tilt
		and _st.state == STATE_SHOWN
		and not _st.swim
		and step ~= nil
		and step ~= tilt.tiltedStep
		and table.find(Trail.TiltSteps, step) ~= nil
	if not tilt.eligible then
		forgetTiltWatch()
	end
end

-- The trigger, every render frame while eligible: the avatar hides at least TiltHiddenChevrons
-- on-screen chevrons for TiltDelaySeconds in a row, with the camera still, following your avatar,
-- not first person, not under reduced motion or in VR, and not already looking down that far.
-- Still means within TiltInputDeg of the pitch the watch started at, so a slow drag (under
-- TiltInputDeg a frame) keeps restarting the watch instead of passing for a still camera.
local function tiltTrigger(camera: Camera, now: number, reducedMotion: boolean, hidden: number)
	local tilt = _tilt
	if not tilt.eligible or tilt.bound then
		forgetTiltWatch()
		return
	end
	local pitch = GuideTrailRules.pitchDeg(camera.CFrame.LookVector)
	if
		reducedMotion
		or tilt.vr
		or hidden < Trail.TiltHiddenChevrons
		or pitch >= Trail.TiltPitchDeg - Trail.TiltInputDeg
		or not cameraFollowsAvatar(camera)
		or not cameraZoomedOut(camera)
	then
		forgetTiltWatch()
		return
	end
	if
		tilt.hiddenSince == NOT_WATCHING
		or not tilt.seenValid
		or math.abs(pitch - tilt.lastSeenPitch) > Trail.TiltInputDeg
	then
		tilt.hiddenSince, tilt.lastSeenPitch, tilt.seenValid = now, pitch, true
		return
	end
	if now - tilt.hiddenSince >= Trail.TiltDelaySeconds then
		beginTiltEase(camera, pitch, Trail.TiltPitchDeg, false)
	end
end

function GuideTrail.hide()
	for index = 1, #_pool.transparency do
		setPartTransparency(index, GONE)
	end
	for slot = 1, #_pool.inWindow do
		_pool.inWindow[slot] = false
	end
	_st.count = 0
	_st.dirty = true
	_st.lastOnScreenAt = -math.huge
	setDrawn(0)
	setClearHidden(0, 0)
	setOnScreen(false)
end

-- Also ends a running tilt ease and resets the tilt to Idle (Off stays Off for the session), ready
-- for a tutorial restart.
function GuideTrail.destroy()
	releasePool()
	setDrawn(0)
	setClearHidden(0, 0)
	setOnScreen(false)
	_st.lastOnScreenAt = -math.huge
	stopTiltEase()
	local tilt = _tilt
	tilt.eligible = false
	tilt.tiltedStep = nil
	forgetTiltWatch()
	if tilt.state ~= TILT_OFF then
		setTiltState(TILT_IDLE)
	end
end

-- Shape ------------------------------------------------------------------------------------------

-- The XZ bounds of a BasePart or a Model's bounding box in HullRoot space, by its eight corners, so
-- a rotated part still boxes correctly. False while nothing of it has streamed in.
local function readBox(instance: Instance, hullCFrame: CFrame, box: Box): boolean
	local cframe, size = CFrame.identity, Vector3.zero
	if instance:IsA("BasePart") then
		cframe, size = instance.CFrame, instance.Size
	elseif instance:IsA("Model") then
		if instance:FindFirstChildWhichIsA("BasePart", true) == nil then
			return false
		end
		cframe, size = instance:GetBoundingBox()
	else
		return false
	end
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, signX in CORNER_SIGNS do
		for _, signY in CORNER_SIGNS do
			for _, signZ in CORNER_SIGNS do
				local corner = hullCFrame:PointToObjectSpace(
					cframe * Vector3.new(signX * size.X, signY * size.Y, signZ * size.Z)
				)
				minX, maxX = math.min(minX, corner.X), math.max(maxX, corner.X)
				minZ, maxZ = math.min(minZ, corner.Z), math.max(maxZ, corner.Z)
			end
		end
	end
	box.minX, box.maxX, box.minZ, box.maxZ = minX, maxX, minZ, maxZ
	return true
end

local function insideHull(box: Box, hull: Box): boolean
	return box.minX >= hull.minX - SHAPE_SLACK_STUDS
		and box.maxX <= hull.maxX + SHAPE_SLACK_STUDS
		and box.minZ >= hull.minZ - SHAPE_SLACK_STUDS
		and box.maxZ <= hull.maxZ + SHAPE_SLACK_STUDS
end

-- Read once per HullRoot and retried each tick until complete. A new ship or HullRoot clears the
-- shape and the ship cells, and re-aims the ship rays at the new ship.
local function ensureShape(ship: Model, hullRoot: BasePart): boolean
	local memo = _shapeMemo
	if memo.ship ~= ship or memo.hullRoot ~= hullRoot then
		memo.ship, memo.hullRoot, memo.complete = ship, hullRoot, false
		table.clear(_shipCells)
		_shipParams.FilterDescendantsInstances = { ship }
	end
	if memo.complete then
		return true
	end
	local shape = memo.shape
	local hullCFrame = hullRoot.CFrame
	local hullBody = ship:FindFirstChild(HULL_BODY_NAME)
	local ramp = ship:FindFirstChild(RAMP_NAME)
	local quarterdeck = ship:FindFirstChild(QUARTERDECK_NAME)
	if
		hullBody == nil
		or ramp == nil
		or quarterdeck == nil
		or not readBox(hullBody, hullCFrame, shape.hull)
		or not readBox(ramp, hullCFrame, shape.ramp)
		or not readBox(quarterdeck, hullCFrame, memo.quarterdeck)
		or not insideHull(shape.ramp, shape.hull)
		or not insideHull(memo.quarterdeck, shape.hull)
	then
		return false
	end
	shape.deckHalfX = (shape.hull.maxX - shape.hull.minX) * HALF
	shape.quarterMinZ = memo.quarterdeck.minZ
	-- [M2] An obstacle the ship lacks is skipped, as for swim obstacles: the ship streams as one
	-- welded assembly, so missing means absent, not late. One present but not yet streamed in (or
	-- outside the hull) still leaves the shape incomplete, read again next tick.
	for _, name in Trail.ObstacleNames do
		local box = _derived.obstacleBoxes[name]
		local obstacle = ship:FindFirstChild(name)
		if obstacle == nil then
			shape.obstacles[name] = nil
		elseif
			box == nil
			or not readBox(obstacle, hullCFrame, box)
			or not insideHull(box, shape.hull)
		then
			return false
		else
			shape.obstacles[name] = box
		end
	end
	-- Swim obstacles (cycle 8, #22) lie outside the hull box by design (the rudder), so there is no
	-- insideHull test; a part the ship lacks is skipped (it streams as one welded assembly, so
	-- missing means absent, not late).
	local swimObstacles = shape.swimObstacles
	if swimObstacles then
		table.clear(swimObstacles)
		for _, name in Trail.SwimObstacleNames do
			local box = _derived.swimObstacleBoxes[name]
			local part = ship:FindFirstChild(name)
			if box and part and readBox(part, hullCFrame, box) then
				swimObstacles[name] = box
			end
		end
	end
	memo.complete = true
	return true
end

-- Avatar -----------------------------------------------------------------------------------------

-- The root's Humanoid (the tilt's camera subject), found again when the root or its parent changes.
local function refreshHumanoid(root: BasePart)
	local humanoid = _st.humanoid
	local character = root.Parent
	if root == _st.humanoidRoot and humanoid and humanoid.Parent == character then
		return
	end
	_st.humanoidRoot = root
	_st.humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- At the tick: the character's bounding box as 8 corners in root space, so render can place them by
-- this frame's root CFrame without calling GetBoundingBox per frame.
local function readAvatarBox(root: BasePart)
	local character = root.Parent
	if character == nil or not character:IsA("Model") then
		_st.hasBox = false
		return
	end
	local cframe, size = character:GetBoundingBox()
	local rootCFrame = root.CFrame
	local index = 0
	for _, signX in CORNER_SIGNS do
		for _, signY in CORNER_SIGNS do
			for _, signZ in CORNER_SIGNS do
				index += 1
				_boxCorners[index] = rootCFrame:PointToObjectSpace(
					cframe * Vector3.new(signX * size.X, signY * size.Y, signZ * size.Z)
				)
			end
		end
	end
	_st.hasBox = true
end

-- Heights ----------------------------------------------------------------------------------------

local function cellKey(ix: number, iz: number): number
	return (ix + CELL_KEY_OFFSET) * CELL_KEY_SPAN + (iz + CELL_KEY_OFFSET)
end

-- The sea surface's HullRoot-local Y under local (x, z), for this HullRoot pose.
local function seaLocalY(hullCFrame: CFrame, x: number, z: number): number
	local height = Balance.World.SeaLevelY
		- hullCFrame.Position.Y
		- hullCFrame.XVector.Y * x
		- hullCFrame.ZVector.Y * z
	local upY = hullCFrame.YVector.Y
	if math.abs(upY) < EPSILON then
		return height
	end
	return height / upY
end

-- One ship-local ray per new cell, down the hull's up axis, against your own ship only.
local function castShipCell(hullCFrame: CFrame, ix: number, iz: number, key: number): number
	local size = Trail.ShipCellStuds
	local origin = hullCFrame
		* Vector3.new((ix + HALF) * size, Trail.ShipRayTopY, (iz + HALF) * size)
	local result =
		workspace:Raycast(origin, hullCFrame.YVector * -Trail.ShipRayLengthStuds, _shipParams)
	local height = if result then hullCFrame:PointToObjectSpace(result.Position).Y else MISS
	_shipCells[key] = height
	return height
end

-- One world ray per new cell, straight down, past every character and every ship; the seabed or no
-- hit reads as the sea surface.
local function castWorldCell(ix: number, iz: number, key: number): number
	local size = Trail.WorldCellStuds
	local origin = Vector3.new((ix + HALF) * size, Trail.WorldRayTopY, (iz + HALF) * size)
	local result = workspace:Raycast(origin, _derived.worldRay, _worldParams)
	local seaLevel = Balance.World.SeaLevelY
	local height = if result then math.max(result.Position.Y, seaLevel) else seaLevel
	_worldCells[key] = height
	return height
end

-- A raw surface height under (x, z) in the route frame, and whether it is water. The sample reads
-- every cell it touches (cellSpan with CELL_EDGE_SLACK_STUDS: one cell, 2 at an edge, 4 at a
-- corner) and takes the highest (cycle 8, #24); in the Ship frame it is water only when every one
-- of them is MISS. Rays are cast only for new cells.
local function sampleHeight(
	frame: string,
	swim: boolean,
	hullCFrame: CFrame,
	x: number,
	z: number
): (number, boolean)
	if frame == FRAME_SHIP then
		if swim then
			return seaLocalY(hullCFrame, x, z), true
		end
		local size = Trail.ShipCellStuds
		local ixLow, ixHigh = GuideTrailRules.cellSpan(x, size, CELL_EDGE_SLACK_STUDS)
		local izLow, izHigh = GuideTrailRules.cellSpan(z, size, CELL_EDGE_SLACK_STUDS)
		local best = MISS
		for ix = ixLow, ixHigh do
			for iz = izLow, izHigh do
				local key = cellKey(ix, iz)
				local height = _shipCells[key] or castShipCell(hullCFrame, ix, iz, key)
				if height > best then
					best = height
				end
			end
		end
		if best == MISS then
			return seaLocalY(hullCFrame, x, z), true
		end
		return best, false
	end
	local size = Trail.WorldCellStuds
	local ixLow, ixHigh = GuideTrailRules.cellSpan(x, size, CELL_EDGE_SLACK_STUDS)
	local izLow, izHigh = GuideTrailRules.cellSpan(z, size, CELL_EDGE_SLACK_STUDS)
	local best = -math.huge
	for ix = ixLow, ixHigh do
		for iz = izLow, izHigh do
			local key = cellKey(ix, iz)
			local height = _worldCells[key] or castWorldCell(ix, iz, key)
			if height > best then
				best = height
			end
		end
	end
	return best, best <= Balance.World.SeaLevelY
end

-- The world rays skip Workspace.Ships and every player's character (cycle 8, #23). At each
-- World-frame tick the kept list is compared, in order, with the folder and each
-- Players:GetPlayers() Character, and rebuilt only on a difference (a join, a leave, a respawn, the
-- folder arriving): O(players) at the tick, no connection, nothing per frame.
local function refreshWorldFilter()
	local memo = _worldFilter
	local kept = memo.list
	local ships = workspace:FindFirstChild(SHIPS_FOLDER_NAME)
	local players = Players:GetPlayers()
	local count, same = 0, true
	if ships then
		count += 1
		same = kept[count] == ships
	end
	for _, player in players do
		local character = player.Character
		if character then
			count += 1
			same = same and kept[count] == character
		end
	end
	if same and count == memo.count then
		return
	end
	local list: { Instance } = table.create(count)
	if ships then
		table.insert(list, ships)
	end
	for _, player in players do
		local character = player.Character
		if character then
			table.insert(list, character)
		end
	end
	memo.count, memo.list = count, list
	_worldParams.FilterDescendantsInstances = list
end

-- Samples every ProfileStepStuds from the feet (u = length) down to the lowest u a chevron can
-- reach, plus ProfileMarginStuds for feet that move between ticks. From the feet toward the end
-- each height is settle(previous, raw): a rise above StepMaxStuds is an obstacle and keeps the
-- previous height (and its water flag).
local function buildProfile(frame: string, swim: boolean, hullCFrame: CFrame)
	local route, profile = _route, _profile
	local length = route.length
	local uMin = GuideTrailRules.window(length)
	local uLow = math.max(0, uMin - CHEVRON_HALF_ROWS * Trail.RowStuds - Trail.ProfileMarginStuds)
	local step = Trail.ProfileStepStuds
	local count = math.clamp(math.ceil((length - uLow) / step) + 1, 1, _derived.profileCapacity)
	local previous, previousWater = 0, false
	for index = 1, count do
		local x, z = GuideTrailRules.pointAt(route, length - (index - 1) * step)
		local raw, water = sampleHeight(frame, swim, hullCFrame, x, z)
		local height = raw
		if index > 1 then
			height = GuideTrailRules.settle(previous, raw)
			if height ~= raw then
				water = previousWater
			end
		end
		profile.height[index], profile.water[index] = height, water
		previous, previousWater = height, water
	end
	profile.count, profile.topU = count, length
end

-- The highest profile sample under a chevron centred at u (it reaches CHEVRON_HALF_ROWS x
-- RowStuds either way), and whether that sample is water. No allocation.
local function surfaceAt(u: number): (number, boolean)
	local profile = _profile
	local count = profile.count
	if count < 1 then
		return 0, false
	end
	local step = Trail.ProfileStepStuds
	local reach = CHEVRON_HALF_ROWS * Trail.RowStuds
	local first =
		math.clamp(math.ceil((profile.topU - u - reach) / step - SAMPLE_SLACK) + 1, 1, count)
	local last =
		math.clamp(math.floor((profile.topU - u + reach) / step + SAMPLE_SLACK) + 1, first, count)
	local best, bestWater = profile.height[first], profile.water[first]
	for index = first + 1, last do
		local height = profile.height[index]
		if height > best then
			best, bestWater = height, profile.water[index]
		end
	end
	return best, bestWater
end

-- Attributes -------------------------------------------------------------------------------------

local function setState(state: string, frame: string)
	if state ~= _st.state then
		_st.lastVectorWrite = -math.huge -- write the points on the first tick of a new state
	end
	_st.state, _st.frame = state, frame
	setLayerAttribute(ATTR.Trail, state)
	setLayerAttribute(ATTR.Frame, frame)
end

local function routeChanged(frame: string): boolean
	local route, memo = _route, _routeMemo
	if memo.frame ~= frame or memo.count ~= route.count then
		return true
	end
	for index = 2, route.count do
		if
			memo.name[index] ~= route.name[index]
			or memo.x[index] ~= route.x[index]
			or memo.z[index] ~= route.z[index]
		then
			return true
		end
	end
	return false
end

-- GuideTrailRoute and GuideTrailPolyline, rebuilt only when the route's vias or end change.
-- Returns whether they changed.
local function writeRouteAttributes(frame: string): boolean
	if not routeChanged(frame) then
		return false
	end
	local route, memo = _route, _routeMemo
	memo.frame, memo.count = frame, route.count
	for index = 2, route.count do
		local x, z = route.x[index], route.z[index]
		memo.x[index], memo.z[index], memo.name[index] = x, z, route.name[index]
		memo.points[index - 1] = string.format(POLYLINE_POINT_FORMAT, x, z)
	end
	setLayerAttribute(ATTR.Route, table.concat(route.name, ROUTE_SEPARATOR, 1, route.count))
	setLayerAttribute(
		ATTR.Polyline,
		table.concat(memo.points, POLYLINE_SEPARATOR, 1, route.count - 1)
	)
	return true
end

-- A trail with no route: GuideTrailRoute is the reason ("" when no trail belongs to the cue).
local function clearRouteAttributes(label: string, length: number?)
	_routeMemo.count = 0
	setLayerAttribute(ATTR.Route, label)
	setLayerAttribute(ATTR.Polyline, nil)
	setLayerAttribute(ATTR.Count, 0)
	setLayerAttribute(ATTR.Length, if length then roundTo(length, TENTHS) else nil)
	setLayerAttribute(ATTR.Start, nil)
	setLayerAttribute(ATTR.End, nil)
	setLayerAttribute(ATTR.EndLocal, nil)
end

-- GuideTrailStart (the point at uMax), GuideTrailEnd (the end at its surface height) and, in the
-- Ship frame, GuideTrailEndLocal, at Guide.AttributeHz.
local function writePointAttributes(frame: string, hullCFrame: CFrame, uMax: number)
	local now = os.clock()
	if now - _st.lastVectorWrite < 1 / Balance.Guide.AttributeHz then
		return
	end
	_st.lastVectorWrite = now
	local route = _route
	local startX, startZ = GuideTrailRules.pointAt(route, uMax)
	local startY = surfaceAt(uMax)
	local endX, endZ = route.x[route.count], route.z[route.count]
	local endY = sampleHeight(frame, _st.swim, hullCFrame, endX, endZ)
	local startPoint = Vector3.new(startX, startY, startZ)
	local endPoint = Vector3.new(endX, endY, endZ)
	if frame == FRAME_SHIP then
		setLayerAttribute(ATTR.Start, hullCFrame * startPoint)
		setLayerAttribute(ATTR.End, hullCFrame * endPoint)
		setLayerAttribute(ATTR.EndLocal, endPoint)
	else
		setLayerAttribute(ATTR.Start, startPoint)
		setLayerAttribute(ATTR.End, endPoint)
		setLayerAttribute(ATTR.EndLocal, nil)
	end
end

-- Tick -------------------------------------------------------------------------------------------

-- Builds this tick's route into _route. Returns its frame and nil, or a frame and the
-- GuideTrailRoute label of a hidden trail. The first match wins:
-- - not a World cue, at the helm, or no root: hidden (a Gate or "" world kind falls through too);
-- - the Gangplank off the ship and out of the water: the World frame (worldRoute);
-- - aboard and standing with a ship target (HelmPedestal, Capstan, BoardPoint, [M2] a cannon: its
--   stand point beside the seat) or a jump point: the Ship frame (shipRoute);
-- - in the water with a ladder cue: the Ship frame (swimRoute);
-- - anything else (BoardPoint or the Gangplank fallback from off the ship, a ladder from dry
--   land): hidden, for the marker and the edge arrow to carry.
local function buildRoute(
	cue: CueView,
	snapshot: SnapshotView,
	ship: Model?,
	hullRoot: BasePart?,
	root: BasePart?,
	worldKind: string,
	worldLocal: Vector3,
	worldPart: BasePart?,
	shipLocals: { [string]: Vector3 }
): (string, string?)
	_st.swim = false
	if cue.kind ~= KIND_WORLD or snapshot.atHelm or root == nil then
		return FRAME_NONE, ROUTE_NONE
	end
	local target = cue.target or ""
	local rootPosition = root.Position
	if worldKind == WORLD_KIND_GANGPLANK then
		if snapshot.aboard or snapshot.inWater or worldPart == nil then
			return FRAME_NONE, ROUTE_NONE
		end
		refreshWorldFilter()
		local endPosition = worldPart.Position
		GuideTrailRules.worldRoute(
			_route,
			rootPosition.X,
			rootPosition.Z,
			endPosition.X,
			endPosition.Z,
			TARGET_GANGPLANK
		)
		return FRAME_WORLD, nil
	end
	local standing = snapshot.aboard
		and (worldKind == WORLD_KIND_SHIP or worldKind == WORLD_KIND_JUMP)
	local swimming = not standing
		and snapshot.inWater
		and worldKind == WORLD_KIND_SHIP
		and (target == TARGET_LADDER_PORT or target == TARGET_LADDER_STARBOARD)
	if not (standing or swimming) or ship == nil or hullRoot == nil then
		return FRAME_NONE, ROUTE_NONE
	end
	if not ensureShape(ship, hullRoot) then
		return FRAME_SHIP, ROUTE_NO_SHAPE
	end
	local shape = _shapeMemo.shape
	local feet = hullRoot.CFrame:PointToObjectSpace(rootPosition)
	if swimming then
		local ladderLocal = shipLocals[target]
		if ladderLocal == nil then
			return FRAME_NONE, ROUTE_NONE
		end
		local endX, endZ = GuideTrailRules.shipEnd(shape, target, ladderLocal)
		_st.swim = true
		GuideTrailRules.swimRoute(_route, shape, feet.X, feet.Z, endX, endZ, target)
		return FRAME_SHIP, nil
	end
	local endX, endZ = GuideTrailRules.shipEnd(shape, target, shipLocals[target] or worldLocal)
	local jumpSide = if worldKind == WORLD_KIND_JUMP
		then (if worldLocal.X < 0 then -1 else 1)
		else nil
	GuideTrailRules.shipRoute(_route, shape, feet.X, feet.Z, endX, endZ, jumpSide, target)
	return FRAME_SHIP, nil
end

-- The trail half of update: the mode, the route, the profile, the avatar box and the tick
-- attributes.
local function updateTrail(
	cue: CueView,
	snapshot: SnapshotView,
	ship: Model?,
	hullRoot: BasePart?,
	root: BasePart?,
	worldKind: string,
	worldLocal: Vector3,
	worldPart: BasePart?,
	shipLocals: { [string]: Vector3 }
)
	local frame, label = buildRoute(
		cue,
		snapshot,
		ship,
		hullRoot,
		root,
		worldKind,
		worldLocal,
		worldPart,
		shipLocals
	)
	if label ~= nil then
		setState(STATE_HIDDEN, frame)
		GuideTrail.hide()
		clearRouteAttributes(label, nil)
		return
	end
	local route = _route
	if route.length > Trail.MaxRouteStuds then
		setState(STATE_HIDDEN, frame)
		GuideTrail.hide()
		clearRouteAttributes(ROUTE_TOO_FAR, route.length)
		return
	end
	local hullCFrame = if frame == FRAME_SHIP and hullRoot then hullRoot.CFrame else CFrame.identity
	buildProfile(frame, _st.swim, hullCFrame)
	local uMin, uMax = GuideTrailRules.window(route.length)
	local _, count = GuideTrailRules.slots(uMin, uMax, 0)
	local shown = count > 0 and ensurePool()
	setState(if shown then STATE_SHOWN else STATE_HIDDEN, frame)
	if shown and root then
		readAvatarBox(root)
	else
		GuideTrail.hide()
	end
	_st.dirty = true
	if writeRouteAttributes(frame) then
		_st.lastVectorWrite = -math.huge -- a new route writes its points on this tick
	end
	setLayerAttribute(ATTR.Count, count)
	setLayerAttribute(ATTR.Length, roundTo(route.length, TENTHS))
	writePointAttributes(frame, hullCFrame, uMax)
end

-- Called from GuideView's applyCue for every cue (the tick and every refresh).
function GuideTrail.update(
	cue: CueView,
	snapshot: SnapshotView,
	ship: Model?,
	hullRoot: BasePart?,
	root: BasePart?,
	worldKind: string,
	worldLocal: Vector3,
	worldPart: BasePart?,
	shipLocals: { [string]: Vector3 }
)
	if _st.layer == nil then
		return
	end
	if cue.kind == KIND_OFF then
		GuideTrail.destroy()
		setState(STATE_OFF, FRAME_NONE)
		clearRouteAttributes(ROUTE_NONE, nil)
		return
	end
	_st.root, _st.hullRoot = root, hullRoot
	if root then
		refreshHumanoid(root)
	end
	updateTrail(cue, snapshot, ship, hullRoot, root, worldKind, worldLocal, worldPart, shipLocals)
	tiltTick(snapshot)
end

-- Frame ------------------------------------------------------------------------------------------

local function moveParts()
	local pool = _pool
	if not _st.bulkFailed then
		local moved = pcall(
			workspace.BulkMoveTo,
			workspace,
			pool.parts,
			pool.cframes,
			Enum.BulkMoveMode.FireCFrameChanged
		)
		if moved then
			return
		end
		_st.bulkFailed = true
		warn("GuideTrail: BulkMoveTo failed; placing the chevrons part by part")
	end
	for index, part in pool.parts do
		part.CFrame = pool.cframes[index]
	end
end

-- Places every chevron in the window from the live feet. Slot s holds chevron k with
-- k % Chevrons == s - 1, so a chevron keeps its parts while it marches. Each slot records whether
-- it holds a chevron and which of its Tip and Base rows lie inside the window (rowsShown); slots
-- beyond the count keep their CFrame. Visibility then shows or hides the rows every frame.
local function placeChevrons(
	phase: number,
	feetX: number,
	feetZ: number,
	shipFrame: boolean,
	hullCFrame: CFrame
)
	local route, pool, offsets = _route, _pool, _derived.rowOffsets
	GuideTrailRules.setFeet(route, feetX, feetZ)
	local uMin, uMax = GuideTrailRules.window(route.length)
	local kMin, count = GuideTrailRules.slots(uMin, uMax, phase)
	local chevrons = Trail.Chevrons
	for slot = 1, chevrons do
		local k = kMin + (slot - 1 - kMin) % chevrons
		local inWindow = k - kMin < count
		pool.inWindow[slot] = inWindow
		if inWindow then
			local u = GuideTrailRules.slotU(k, phase)
			local x, z, directionX, directionZ = GuideTrailRules.pointAt(route, u)
			local surface, water = surfaceAt(u)
			local y = surface + (if water then Trail.WaterLiftStuds else Trail.LiftStuds)
			local chevron =
				CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(x + directionX, y, z + directionZ))
			if shipFrame then
				chevron = hullCFrame * chevron
			end
			local first = (slot - 1) * ROWS
			for row = 1, ROWS do
				pool.cframes[first + row] = chevron * offsets[row]
			end
			setSlotBand(slot, GuideTrailRules.band(u, uMin, uMax))
			pool.tipShown[slot], pool.baseShown[slot] = GuideTrailRules.rowsShown(u, uMin, uMax)
		end
	end
	moveParts()
	_st.kMin, _st.count = kMin, count
	_st.lastPhase, _st.lastFeetX, _st.lastFeetZ = phase, feetX, feetZ
	_st.lastHullCFrame = hullCFrame
	_st.dirty = false
end

-- Every frame, after placement: which chevrons show, and how many are clear. At most 16
-- projections: the avatar box's 8 corners and one Mid row per chevron in the window.
-- - A chevron shows (all its window rows) only while its centre is visible (in front of the camera
--   and inside the viewport) and at least NearCameraStuds deep; otherwise every row hides.
-- - A shown chevron is on screen by GuideRules.isOnScreen, with the leave margin once the trail
--   counts as on screen; it is clear unless its centre lies inside the avatar's screen box and
--   deeper than the box's nearest corner. With a corner nearer than Guide.NearClipStuds (first
--   person, or a camera inside the avatar) there is no box and every on-screen chevron is clear.
-- - onScreen = clear >= OnScreenMinChevrons, held for one MarchSeconds after the count drops, so
--   a chevron crossing the screen edge, leaving the window or slipping behind the avatar cannot
--   blink the edge arrow. Returns onScreen and the hidden count (on screen - clear).
local function updateVisibility(
	camera: Camera,
	layer: LayerGeometry,
	now: number,
	rootCFrame: CFrame
): (boolean, number)
	local pool = _pool
	local hasBox = _st.hasBox
	local boxMinX, boxMaxX, boxMinY, boxMaxY, boxDepth =
		math.huge, -math.huge, math.huge, -math.huge, math.huge
	if hasBox then
		local nearClip = Balance.Guide.NearClipStuds
		for index = 1, BOX_CORNERS do
			local corner = camera:WorldToScreenPoint(rootCFrame * _boxCorners[index])
			if corner.Z < nearClip then
				hasBox = false
				break
			end
			boxMinX, boxMaxX = math.min(boxMinX, corner.X), math.max(boxMaxX, corner.X)
			boxMinY, boxMaxY = math.min(boxMinY, corner.Y), math.max(boxMaxY, corner.Y)
			boxDepth = math.min(boxDepth, corner.Z)
		end
	end
	local measurable = layer.width > 0 and layer.height > 0
	local nearCamera = Trail.NearCameraStuds
	local wasOn = _st.onScreen
	local drawn, onScreenCount, clear = 0, 0, 0
	for slot = 1, Trail.Chevrons do
		local first = (slot - 1) * ROWS
		local shown = false
		if pool.inWindow[slot] then
			local centre, visible =
				camera:WorldToScreenPoint(pool.cframes[first + ROW_MID].Position)
			shown = visible and centre.Z >= nearCamera
			if shown then
				drawn += 1
				if
					measurable
					and GuideRules.isOnScreen(
						(centre.X - layer.x) / layer.width,
						(centre.Y - layer.y) / layer.height,
						wasOn
					)
				then
					onScreenCount += 1
					local behindAvatar = hasBox
						and centre.Z > boxDepth
						and centre.X >= boxMinX
						and centre.X <= boxMaxX
						and centre.Y >= boxMinY
						and centre.Y <= boxMaxY
					if not behindAvatar then
						clear += 1
					end
				end
			end
		end
		setPartTransparency(
			first + ROW_BASE,
			if shown and pool.baseShown[slot] then SHOWN else GONE
		)
		setPartTransparency(first + ROW_MID, if shown then SHOWN else GONE)
		setPartTransparency(first + ROW_TIP, if shown and pool.tipShown[slot] then SHOWN else GONE)
	end
	setDrawn(drawn)
	setClearHidden(clear, onScreenCount - clear)
	if clear >= Trail.OnScreenMinChevrons then
		_st.lastOnScreenAt = now
		return true, onScreenCount - clear
	end
	return now - _st.lastOnScreenAt < Trail.MarchSeconds, onScreenCount - clear
end

-- Called from GuideView's render step for World cues, before the marker. Returns onScreen.
function GuideTrail.render(
	now: number,
	camera: Camera,
	reducedMotion: boolean,
	layer: LayerGeometry
): boolean
	_tilt.reducedMotion = reducedMotion
	if _st.state ~= STATE_SHOWN then
		forgetTiltWatch()
		return false
	end
	local folder, root = _pool.folder, _st.root
	local hullRoot = _st.hullRoot
	local shipFrame = _st.frame == FRAME_SHIP
	if
		folder == nil
		or folder.Parent == nil
		or root == nil
		or root.Parent == nil
		or (shipFrame and (hullRoot == nil or hullRoot.Parent == nil))
	then
		setOnScreen(false)
		forgetTiltWatch()
		return false
	end
	debug.profilebegin(PROFILE_LABEL)
	-- One HullRoot.CFrame read per frame, reused for the feet and the placement.
	local hullCFrame = if shipFrame and hullRoot then hullRoot.CFrame else CFrame.identity
	local phase = if reducedMotion then 0 else (now / Trail.MarchSeconds) % 1
	local rootCFrame = root.CFrame
	local rootPosition = rootCFrame.Position
	local feetX, feetZ = rootPosition.X, rootPosition.Z
	if shipFrame then
		local feet = hullCFrame:PointToObjectSpace(rootPosition)
		feetX, feetZ = feet.X, feet.Z
	end
	if
		_st.dirty
		or phase ~= _st.lastPhase
		or feetX ~= _st.lastFeetX
		or feetZ ~= _st.lastFeetZ
		or (shipFrame and hullCFrame ~= _st.lastHullCFrame)
	then
		placeChevrons(phase, feetX, feetZ, shipFrame, hullCFrame)
	end
	local onScreen, hidden = updateVisibility(camera, layer, now, rootCFrame)
	setOnScreen(onScreen)
	tiltTrigger(camera, now, reducedMotion, hidden)
	if now - _st.lastPhaseWrite >= 1 / Balance.Guide.AttributeHz then
		_st.lastPhaseWrite = now
		local attributeLayer = _st.layer
		if attributeLayer then
			attributeLayer:SetAttribute(ATTR.Phase, roundTo(phase, HUNDREDTHS))
		end
	end
	debug.profileend()
	return onScreen
end

-- Start ------------------------------------------------------------------------------------------

-- Everything derived from Guide.Trail, built once after it validates.
local function buildDerived()
	local steps = Trail.ColorSteps
	for band = 1, steps do
		-- NEAR to MID over the first half of the bands, MID to FAR over the second.
		local t = if steps > 1 then (band - 1) / (steps - 1) else 0
		_derived.palette[band] = if t <= HALF
			then TRAIL_NEAR_COLOR:Lerp(TRAIL_MID_COLOR, t / HALF)
			else TRAIL_MID_COLOR:Lerp(TRAIL_FAR_COLOR, (t - HALF) / HALF)
	end
	-- -Z is the chevron's look direction: Base (row 1) behind the centre, Tip (row 3) ahead of it,
	-- each raised half its thickness so the rows' bottoms sit on the surface plus the lift.
	for row = 1, ROWS do
		_derived.rowOffsets[row] =
			CFrame.new(0, Trail.ThickStuds * HALF, (ROW_MID - row) * Trail.RowStuds)
	end
	for _, name in Trail.ObstacleNames do
		_derived.obstacleBoxes[name] = newBox()
	end
	for _, name in Trail.SwimObstacleNames do
		_derived.swimObstacleBoxes[name] = newBox()
	end
	_derived.profileCapacity = math.ceil(
		(
			Trail.StartGapStuds
			+ Trail.ShowStuds
			+ CHEVRON_HALF_ROWS * Trail.RowStuds
			+ Trail.ProfileMarginStuds
		) / Trail.ProfileStepStuds
	) + PROFILE_SPARE_SAMPLES
	_derived.worldRay = Vector3.new(0, -Trail.WorldRayLengthStuds, 0)

	_route = GuideTrailRules.newRoute()
	local capacity = _derived.profileCapacity
	_profile = {
		count = 0,
		topU = 0,
		height = table.create(capacity, 0),
		water = table.create(capacity, false),
	}
	local vertices = Trail.MaxVertices
	_routeMemo = {
		frame = "",
		count = 0,
		x = table.create(vertices, 0),
		z = table.create(vertices, 0),
		name = table.create(vertices, ""),
		points = table.create(vertices, ""),
	}
end

-- Validates Guide.Trail (a problem warns once with the list and returns false), keeps the layer,
-- watches CurrentCamera and reads VREnabled once. Creates no part.
function GuideTrail.start(layer: Frame): boolean
	if _st.layer ~= nil then
		return true
	end
	local problems = GuideTrailRules.validate()
	if #problems > 0 then
		warn("GuideTrail: " .. table.concat(problems, "; ") .. "; no ground trail")
		return false
	end
	buildDerived()
	_st.layer = layer
	_st.cameraConnection =
		workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(onCameraChanged)
	_st.drawn, _st.onScreen, _st.clear, _st.hidden = 0, false, 0, 0
	layer:SetAttribute(ATTR.Drawn, 0)
	layer:SetAttribute(ATTR.OnScreen, false)
	layer:SetAttribute(ATTR.Clear, 0)
	layer:SetAttribute(ATTR.Hidden, 0)
	_tilt.vr = UserInputService.VREnabled
	setTiltState(if Trail.TiltEnabled then TILT_IDLE else TILT_OFF)
	return true
end

return table.freeze(GuideTrail)
