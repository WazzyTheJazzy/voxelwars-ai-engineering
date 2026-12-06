--!strict
-- ShowFx: the world and LED-wall side of Showtime's moments (reports/c2/roblox-architect-showtime.md
-- FD1, FD3, FD6; reports/c2/experience-designer-build.md HANDOFF; experience-spec-showtime.md 4.3-4.5;
-- luau-scripter run S4). The director (Client.Showtime) calls it; it requires no Showtime code and
-- nothing requires it. Everything here changes this client's copy of the world only.
-- - The wall: Workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer, docked every frame at
--   ClientState.wallDockX() (the X StageFx gives the RivalPanel). The between-songs line (NextPlate,
--   Title, Sub), the 3-2-1 Count, VOLT's entrance (Glitch: the section fades to black over the given
--   seconds while Slice1..Slice6 step sideways at most StepHz times a second at steady brightness and
--   fade out; Eyes, his pixel shades; the reveal) and his short-circuit Sparks (Spark1..8 drifting
--   outward from his head and fading, in Showtime.SparkPasses passes). Every element keeps the
--   section's visible band as built.
-- - Screen close-ups (FD3.4): the Show frame on both screens of your landed jumbotrons (else your LED
--   Wall), with one pooled Assets.GearPreview clone per ShowView, framed by the Hud icon rule
--   (Ui.IconFov, IconFill, IconPitchDegrees) and turning at the view's TurnRevPerSecond; a hard cut
--   in and out.
-- - Venue Unlock's build (FD3.1; decision 1, Balance.Showtime.VenueBuildStyle): when a swap is
--   pending (venuePrepare) a hidden client copy of the old Backdrop waits in Booth<i>.ClientFx; the
--   new Backdrop is hidden (LocalTransparencyModifier) in the very frame it arrives and the copy
--   takes its place. "Print": Assets.Fx.ScanPlane sweeps down the copy (each part takes the
--   hologram look of HoloShop and fades as the plane passes its centre), then rises through
--   hologram copies of the new parts, each turning real as the plane passes it. "Shutter":
--   Assets.Fx.VenueShutter rolls down over the facade (its Door grows from its RolledStuds attribute
--   with the top edge fixed), rolls up again, and the new parts pop in one per step (Size from
--   Ui.PopFromScale over Motion.Pop with a fade). Your booth's parts play BuildPop and BuildPopAlt in
--   turn, Audio.BuildPopSpeedStep faster each, up to Audio.BuildPopSpeedMax.
-- - The trophy (FD3.3): Assets.Fx.TrophyRise rising Showtime.TrophyRiseStuds onto the NamePlate's
--   top over Showtime.TrophyRiseSeconds, one Burst on landing (its BurstCount x the quality scale,
--   at most Fx.MaxBurstParticles), held until the given time (the count-in), then faded out.
-- - Phone lights (FD3.7): up to Showtime.PhoneLightsMax pooled Assets.Fx.PhoneLight parts held
--   Showtime.PhoneLiftStuds above CrowdFx.backRowHands (every AltEvery-th one in AltPalette).
-- Photosensitivity: every switch a player could read as a flash (a wall digit, the glitch, the eyes,
-- the sparks, a screen cut, the shutter, the scan plane, a hologram, a burst, the phones) goes through
-- StageFx.flashSoon ("booth0" the wall, "booth<i>" a booth); fades and the glitch's sideways steps
-- keep steady brightness. Reduced Motion: fades only (no slices, sparks, pops, turns, plane, roll or
-- rise; phones stand still). Clones and pools are made when a moment starts; each frame walks them
-- and moves every part in one BulkMoveTo. A missing template, socket or booth skips that effect.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local CrowdFx = require(script.Parent.CrowdFx)
local Sfx = require(script.Parent.Sfx)
local StageFx = require(script.Parent.StageFx)

type MotionToken = Balance.MotionToken

-- One transparency a fade moves: a GuiObject's background, a TextLabel's text or a UIStroke's line,
-- between its value as built (base) and clear.
type Shade = { instance: Instance, kind: number, base: number }

-- Wall elements that fade together: hidden 0 shows them as built, 1 clears them; their roots go
-- Visible false once fully clear and Visible true when a fade toward showing starts.
type Group = {
	shades: { Shade },
	roots: { GuiObject },
	hidden: number,
	from: number,
	to: number,
	at: number,
	seconds: number,
	token: MotionToken,
	moving: boolean,
}

type Slice = { frame: GuiObject, restX: number }

type Spark = {
	frame: GuiObject,
	rest: UDim2,
	base: number, -- its BackgroundTransparency as built
	dirX: number, -- its way out from VOLT's head (Scale per stud of drift)
	dirY: number,
	drift: number, -- this pass's drift in studs
	at: number, -- os.clock its pass starts
}

type Wall = {
	layer: GuiObject,
	plate: Group,
	words: Group,
	count: Group,
	countLabel: TextLabel?,
	countScale: UIScale?,
	title: TextLabel?,
	sub: TextLabel?,
	glitch: Group,
	slices: Group,
	sliceList: { Slice },
	eyes: Group,
	groups: { Group }, -- the six above, for the per-frame walk
	sparksRoot: GuiObject?,
	sparks: { Spark },
	stepScale: number,
	stepHz: number,
	eyeFadeSeconds: number,
	driftMin: number,
	driftMax: number,
	driftSeconds: number,
}

-- A ShowView and its pooled GearPreview clone (FD1: one clone per viewport).
type ScreenView = {
	viewport: ViewportFrame,
	model: Model?,
	gearId: string,
	camera: Camera,
	focus: Vector3,
	distance: number,
	turn: number, -- rev/s (0: still)
}

type ScreenShow = {
	booth: number,
	shows: { GuiObject },
	views: { ScreenView },
	at: number, -- os.clock it cut in
	untilClock: number,
	rm: boolean,
	live: boolean, -- cut in (flashSoon ran)
}

-- One part of the old Backdrop's client copy.
type OldPart = {
	part: BasePart,
	faces: { Decal },
	centreY: number,
	fadeAt: number, -- os.clock its fade began (math.huge: not yet)
	swapping: boolean, -- the plane passed it: its swap to the hologram look waits on the governor
}

-- One part of the new Backdrop as it builds.
type Piece = {
	part: BasePart,
	size: Vector3, -- as built
	faces: { Decal },
	centreY: number,
	order: number, -- Shell, props, then Neon parts (FD3.1)
	shown: boolean,
	holo: BasePart?,
	popAt: number, -- os.clock its pop or fade began (-inf: none)
	pop: boolean, -- a scale pop (else a fade)
}

type Build = {
	booth: number,
	key: string, -- the flash governor's key of its booth
	model: Model,
	state: number,
	style: string,
	rm: boolean,
	own: boolean, -- your booth: its parts play BuildPop
	old: Instance?, -- the Backdrop the swap replaces
	copy: Model?, -- its hidden client copy
	oldParts: { OldPart },
	copyShown: boolean,
	pieces: { Piece },
	cx: number,
	centreZ: number,
	frontZ: number,
	oldTop: number,
	newTop: number,
	swappedClock: number,
	pops: number, -- parts built so far (BuildPop's pitch)
	-- the shutter (style Shutter)
	shutter: Model?,
	door: BasePart?,
	ribs: SurfaceGui?,
	doorWidth: number,
	doorDepth: number,
	doorFull: number,
	doorRolled: number,
	shutterPivot: CFrame,
	shutterFrom: number, -- door height (or, under Reduced Motion, door transparency) at the start
	shutterTo: number,
	shutterAt: number, -- os.clock (math.huge: waiting for flashSoon)
	shutterSeconds: number,
	shutterUp: boolean,
	shutterMoving: boolean,
	-- the scan plane (style Print)
	plane: BasePart?,
	planeFrom: number,
	planeTo: number,
	planeAt: number,
	planeSeconds: number,
	planeUp: boolean,
	planeMoving: boolean,
	-- the step-by-step build (Shutter pops, Reduced Motion fades)
	stepAt: number, -- os.clock of the next part (math.huge: none)
	stepSeconds: number,
	nextPiece: number,
	-- the down sweep under Reduced Motion: the copy fades out
	copyFadeAt: number,
	copyFadeSeconds: number,
}

type Trophy = {
	booth: number,
	model: Model,
	parts: { BasePart },
	offsets: { CFrame },
	from: CFrame,
	to: CFrame,
	at: number,
	seconds: number,
	rm: boolean,
	landed: boolean,
	holdUntil: number, -- server time it starts to fade
	fadeAt: number, -- os.clock its fade began (math.huge: not yet)
	burst: ParticleEmitter?,
	burstBase: number,
}

type Phones = { booth: number, untilClock: number, rm: boolean, placed: boolean, live: boolean }

local Fx = Balance.Fx
local Motion = Balance.Motion
local Showtime = Balance.Showtime
local Stage = Balance.Stage
local Audit = Balance.Audit
local Audio = Balance.Audio
local Ui = Balance.Ui
local Attr = Content.Attributes
local Values = Content.Values

local SHADE_BACKGROUND = 1
local SHADE_TEXT = 2
local SHADE_STROKE = 3
local SHOWN = 0 -- hidden fractions and LocalTransparencyModifier
local HIDDEN = 1
local ARENA_KEY = "booth0" -- the flash governor's key of the LED wall
local BOOTH_KEY = "booth" -- .. index
local STATE_PREPARED = 1 -- a swap is pending: the old Backdrop's copy waits hidden
local STATE_OPEN = 2 -- the window opened (the shutter may be rolling)
local STATE_SWAPPED = 3 -- the new Backdrop arrived and is hidden until it builds
local SFX_POP = "BuildPop" -- Balance.Audio.Sfx keys
local SFX_POP_ALT = "BuildPopAlt"
local PREVIEW_NAME = "Preview" -- the pooled GearPreview clone in a ShowView (cleared by name only)
local PREVIEW_CAMERA = "PreviewCamera"
local FULL_TURN = 2 * math.pi
local CENTRE = 0.5 -- a GuiObject's centre in Scale (a geometry fact)
-- The close-up screens, your best first: the Jumbotrons, else the LED Wall (FD3.4).
local SCREEN_GEAR = { "jumbotrons", "ledpanels" }
local NAME = table.freeze({
	Map = "Map",
	Arena = "Arena",
	ClientFx = "ClientFx",
	Backdrop = "Backdrop",
	Gear = "Gear",
	NamePlate = "NamePlate",
	NextPlate = "NextPlate",
	Edge = "Edge",
	Glitch = "Glitch",
	Slice = "Slice",
	Eyes = "Eyes",
	Sparks = "Sparks",
	Spark = "Spark",
	Title = "Title",
	Sub = "Sub",
	Count = "Count",
	Stroke = "Stroke",
	PopScale = "PopScale",
	Show = "Show",
	ShowView = "ShowView",
	ShowCaption = "ShowCaption",
	Door = "Door",
	Ribs = "Ribs",
	Burst = "Burst",
	OldCopy = "ShowOldBackdrop",
	Hologram = "ShowHologram",
	Trophy = "ShowTrophy",
	Shutter = "ShowShutter",
	ScanPlane = "ShowScanPlane",
	Phone = "ShowPhone",
})
local ATTR = table.freeze({
	RestX = "RestX",
	StepScale = "StepScale",
	StepHz = "StepHz",
	FadeSeconds = "FadeSeconds",
	DriftMin = "DriftMinStuds",
	DriftMax = "DriftMaxStuds",
	DriftSeconds = "DriftSeconds",
	TurnRev = "TurnRevPerSecond",
	Rolled = "RolledStuds",
	BurstCount = "BurstCount",
	AltPalette = "AltPalette",
	AltEvery = "AltEvery",
})
local FX = table.freeze({
	TrophyRise = "TrophyRise",
	VenueShutter = "VenueShutter",
	PhoneLight = "PhoneLight",
	ScanPlane = "ScanPlane",
})
local HOLO_COLOUR = "Ultraviolet" -- the hologram look's colour (Content.Palette; HoloShop's)

local ShowFx = {}

local _ready = false -- init ran (its calls are safe)
local _started = false -- start ran too: DropClient runs this module (ShowFx.ready)
local _warned: { [string]: boolean } = {}
local _fx: { [string]: Instance } = {}
local _previews: Instance? = nil
local _wall: Wall? = nil
local _wallTried = false
local _glitchStepAt = math.huge -- os.clock of the next slice step (math.huge: not stepping)
local _glitchRng: Random? = nil
local _sparksOn = false
local _views: { [ViewportFrame]: ScreenView } = {}
local _screens: { [number]: ScreenShow } = {}
local _builds: { [number]: Build } = {}
local _trophies: { [number]: Trophy } = {}
local _phonePool: { BasePart } = {}
local _phones: Phones? = nil
local _moveParts: { BasePart } = {}
local _moveCFrames: { CFrame } = {}
local _hologramMaterial: Enum.Material? = nil

-- Small helpers -------------------------------------------------------------------------------------

local function boothKey(index: number): string
	return BOOTH_KEY .. index
end

-- A failed part of a frame is reported once; the other parts keep running (review round 2).
local function guard(label: string, ok: boolean, err: unknown)
	if not ok and not _warned[label] then
		_warned[label] = true
		warn("ShowFx: " .. label .. " failed: " .. tostring(err))
	end
end

-- A change handed to the flash governor, guarded here: StageFx runs a deferred one inside its own
-- onRender, where a throw would end StageFx's frame and drop every change still queued on that key
-- (a hush's restore among them).
local function governed(key: string, apply: () -> ())
	StageFx.flashSoon(key, function()
		local ok, err = pcall(apply)
		guard("a governed change", ok, err)
	end)
end

local function clientFx(model: Model): Instance
	local existing = model:FindFirstChild(NAME.ClientFx)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = NAME.ClientFx
	folder.Parent = model
	return folder
end

local function numberAttribute(instance: Instance?, name: string): number?
	if instance == nil then
		return nil
	end
	return ClientState.finite(instance:GetAttribute(name))
end

local function stringAttribute(instance: Instance?, name: string): string?
	if instance == nil then
		return nil
	end
	local value = instance:GetAttribute(name)
	return if type(value) == "string" then value else nil
end

-- The Decals and Textures on a part (LocalTransparencyModifier hides them with it).
local function facesOf(part: BasePart): { Decal }
	local faces: { Decal } = {}
	for _, child in part:GetChildren() do
		if child:IsA("Decal") then
			table.insert(faces, child)
		end
	end
	return faces
end

local function setHidden(part: BasePart, faces: { Decal }, amount: number)
	if part.LocalTransparencyModifier ~= amount then
		part.LocalTransparencyModifier = amount
	end
	for _, face in faces do
		if face.LocalTransparencyModifier ~= amount then
			face.LocalTransparencyModifier = amount
		end
	end
end

-- Lights, emitters, beams, trails and sounds come off a copy (no new Light anywhere, FD1; no second
-- emitter or sound).
local function stripCopy(root: Instance)
	for _, descendant in root:GetDescendants() do
		if
			descendant:IsA("Light")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
			or descendant:IsA("Sound")
		then
			descendant:Destroy()
		end
	end
end

-- HoloShop's hologram look on one part (rev 3 A1 #11): Fx.HologramMaterial in Ultraviolet at
-- Fx.HologramTransparency, or Neon at Fx.HologramFallbackTransparency when the write is refused;
-- nothing that lights, emits, sounds or decals; screens off.
local function holoLook(part: BasePart)
	for _, descendant in part:GetDescendants() do
		if
			descendant:IsA("SurfaceAppearance")
			or descendant:IsA("Light")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Sound")
			or descendant:IsA("Decal")
			or descendant:IsA("Trail")
		then
			descendant:Destroy()
		elseif descendant:IsA("SurfaceGui") then
			descendant.Enabled = false
		end
	end
	local material = _hologramMaterial
	local ok = material ~= nil
	if ok and part:IsA("MeshPart") then
		local meshPart = part :: MeshPart
		ok = pcall(function()
			meshPart.TextureID = ""
		end)
	end
	if ok then
		ok = pcall(function()
			part.Material = material :: Enum.Material
		end)
	end
	if ok then
		part.Transparency = Fx.HologramTransparency
	else
		part.Material = Enum.Material.Neon
		part.Transparency = Fx.HologramFallbackTransparency
	end
	part.Color = ClientState.color(HOLO_COLOUR)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

-- Wall groups ----------------------------------------------------------------------------------------

local function newGroup(): Group
	return {
		shades = {},
		roots = {},
		hidden = HIDDEN,
		from = HIDDEN,
		to = HIDDEN,
		at = 0,
		seconds = 0,
		token = Motion.Settle,
		moving = false,
	}
end

local function addShade(group: Group, instance: Instance?, kind: number)
	if instance == nil then
		return
	end
	local base = 0
	if kind == SHADE_BACKGROUND and instance:IsA("GuiObject") then
		base = instance.BackgroundTransparency
	elseif kind == SHADE_TEXT and instance:IsA("TextLabel") then
		base = instance.TextTransparency
	elseif kind == SHADE_STROKE and instance:IsA("UIStroke") then
		base = instance.Transparency
	else
		return
	end
	table.insert(group.shades, { instance = instance, kind = kind, base = base })
end

local function addRoot(group: Group, object: Instance?)
	if object and object:IsA("GuiObject") then
		table.insert(group.roots, object)
	end
end

local function applyShades(group: Group, hidden: number)
	for _, shade in group.shades do
		local value = shade.base + (1 - shade.base) * hidden
		local instance = shade.instance
		if shade.kind == SHADE_BACKGROUND then
			local object = instance :: GuiObject
			if object.BackgroundTransparency ~= value then
				object.BackgroundTransparency = value
			end
		elseif shade.kind == SHADE_TEXT then
			local label = instance :: TextLabel
			if label.TextTransparency ~= value then
				label.TextTransparency = value
			end
		else
			local stroke = instance :: UIStroke
			if stroke.Transparency ~= value then
				stroke.Transparency = value
			end
		end
	end
end

local function setRoots(group: Group, visible: boolean)
	for _, root in group.roots do
		if root.Visible ~= visible then
			root.Visible = visible
		end
	end
end

-- The group at a hidden fraction now (no fade).
local function setGroup(group: Group, hidden: number)
	group.hidden = hidden
	group.from = hidden
	group.to = hidden
	group.moving = false
	applyShades(group, hidden)
	setRoots(group, hidden < HIDDEN)
end

-- The group fades to `to` over seconds on token's easing (0 seconds: at once).
local function fadeGroup(group: Group, to: number, seconds: number, token: MotionToken)
	if seconds <= 0 then
		setGroup(group, to)
		return
	end
	group.from = group.hidden
	group.to = to
	group.at = os.clock()
	group.seconds = seconds
	group.token = token
	group.moving = true
	if to < HIDDEN then
		setRoots(group, true)
	end
end

local function stepGroup(group: Group, now: number)
	if not group.moving then
		return
	end
	local u = (now - group.at) / group.seconds
	if u >= 1 then
		setGroup(group, group.to)
		return
	end
	local value = group.from + (group.to - group.from) * ClientState.ease(group.token, u)
	group.hidden = value
	applyShades(group, value)
end

local function groupShowing(group: Group): boolean
	return group.moving or group.hidden < HIDDEN
end

-- The wall -------------------------------------------------------------------------------------------

-- Studs of drift -> Scale of the layer: the canvas's pixels per stud over the layer's size in pixels.
local function layerScalePerStud(
	gui: SurfaceGui,
	screen: BasePart,
	layer: GuiObject
): (number, number)
	local width, height = screen.Size.X, screen.Size.Y
	local canvas = if gui.SizingMode == Enum.SurfaceGuiSizingMode.PixelsPerStud
		then Vector2.new(width * gui.PixelsPerStud, height * gui.PixelsPerStud)
		else gui.CanvasSize
	if width <= 0 or canvas.X <= 0 or canvas.Y <= 0 then
		return 0, 0
	end
	local pxPerStud = canvas.X / width
	local layerWidth = layer.Size.X.Scale * canvas.X + layer.Size.X.Offset
	local layerHeight = layer.Size.Y.Scale * canvas.Y + layer.Size.Y.Offset
	if layerWidth <= 0 or layerHeight <= 0 then
		return 0, 0
	end
	return pxPerStud / layerWidth, pxPerStud / layerHeight
end

-- Finds the ShowLayer once the HeadlineScreen has streamed in (nil until then, or when it is missing).
local function bindWall(): Wall?
	if _wall or _wallTried then
		return _wall
	end
	local screen = ClientState.headlineScreen()
	if screen == nil then
		return nil
	end
	_wallTried = true
	local guiName = Assets.ScreenGuis.arena and Assets.ScreenGuis.arena[screen.Name]
	local gui = if guiName then screen:FindFirstChild(guiName) else nil
	local layer = if gui then gui:FindFirstChild(Assets.ShowLayer) else nil
	if gui == nil or not gui:IsA("SurfaceGui") or layer == nil or not layer:IsA("GuiObject") then
		return nil
	end
	local surface: SurfaceGui = gui
	local section: GuiObject = layer
	local wall: Wall = {
		layer = section,
		plate = newGroup(),
		words = newGroup(),
		count = newGroup(),
		countLabel = nil,
		countScale = nil,
		title = ClientState.find(section, NAME.Title, "TextLabel"),
		sub = ClientState.find(section, NAME.Sub, "TextLabel"),
		glitch = newGroup(),
		slices = newGroup(),
		sliceList = {},
		eyes = newGroup(),
		groups = {},
		sparksRoot = ClientState.find(section, NAME.Sparks, "GuiObject"),
		sparks = {},
		stepScale = 0,
		stepHz = 0,
		eyeFadeSeconds = 0,
		driftMin = 0,
		driftMax = 0,
		driftSeconds = 0,
	}
	local plate = ClientState.find(section, NAME.NextPlate, "GuiObject")
	addRoot(wall.plate, plate)
	addShade(wall.plate, plate, SHADE_BACKGROUND)
	addShade(wall.plate, ClientState.find(plate, NAME.Edge, "UIStroke"), SHADE_STROKE)
	for _, label in { wall.title, wall.sub } do
		addRoot(wall.words, label)
		addShade(wall.words, label, SHADE_TEXT)
	end
	local count: TextLabel? = ClientState.find(section, NAME.Count, "TextLabel")
	wall.countLabel = count
	wall.countScale = ClientState.find(count, NAME.PopScale, "UIScale")
	addRoot(wall.count, count)
	addShade(wall.count, count, SHADE_TEXT)
	addShade(wall.count, ClientState.find(count, NAME.Stroke, "UIStroke"), SHADE_STROKE)
	local glitch = ClientState.find(section, NAME.Glitch, "GuiObject")
	addRoot(wall.glitch, glitch)
	addShade(wall.glitch, glitch, SHADE_BACKGROUND)
	wall.stepScale = numberAttribute(glitch, ATTR.StepScale) or 0
	wall.stepHz = math.min(numberAttribute(glitch, ATTR.StepHz) or 0, Showtime.GlitchMaxStepHz)
	if glitch then
		for index = 1, #glitch:GetChildren() do
			local slice = glitch:FindFirstChild(NAME.Slice .. index)
			if slice and slice:IsA("GuiObject") then
				table.insert(wall.sliceList, {
					frame = slice,
					restX = numberAttribute(slice, ATTR.RestX) or slice.Position.X.Scale,
				})
				addShade(wall.slices, slice, SHADE_BACKGROUND)
				addShade(wall.slices, slice:FindFirstChild(NAME.Edge), SHADE_BACKGROUND)
			end
		end
	end
	local eyes = ClientState.find(section, NAME.Eyes, "GuiObject")
	addRoot(wall.eyes, eyes)
	wall.eyeFadeSeconds = numberAttribute(eyes, ATTR.FadeSeconds) or 0
	if eyes then
		for _, descendant in eyes:GetDescendants() do
			-- the coloured pixels; the Glint holder is clear as built and stays so
			if descendant:IsA("GuiObject") and descendant.BackgroundTransparency < HIDDEN then
				addShade(wall.eyes, descendant, SHADE_BACKGROUND)
			end
		end
	end
	local sparksRoot = wall.sparksRoot
	wall.driftMin = numberAttribute(sparksRoot, ATTR.DriftMin) or 0
	wall.driftMax = numberAttribute(sparksRoot, ATTR.DriftMax) or wall.driftMin
	wall.driftSeconds = numberAttribute(sparksRoot, ATTR.DriftSeconds) or 0
	-- VOLT's head is where his shades sit (Eyes, built over the RivalPanel's framing of him)
	local head = if eyes then eyes.Position else UDim2.fromScale(CENTRE, CENTRE)
	local perStudX, perStudY = layerScalePerStud(surface, screen, section)
	if sparksRoot then
		for index = 1, #sparksRoot:GetChildren() do
			local spark = sparksRoot:FindFirstChild(NAME.Spark .. index)
			if spark and spark:IsA("GuiObject") then
				-- its way out from the head, measured in studs on the canvas (no drift on a canvas
				-- of unknown size)
				local dirX, dirY = 0, 0
				if perStudX > 0 and perStudY > 0 then
					local dx = (spark.Position.X.Scale - head.X.Scale) / perStudX
					local dy = (spark.Position.Y.Scale - head.Y.Scale) / perStudY
					local length = math.sqrt(dx * dx + dy * dy)
					if length > 0 then
						dirX, dirY = dx / length * perStudX, dy / length * perStudY
					end
				end
				table.insert(wall.sparks, {
					frame = spark,
					rest = spark.Position,
					base = spark.BackgroundTransparency,
					dirX = dirX,
					dirY = dirY,
					drift = 0,
					at = math.huge,
				})
			end
		end
	end
	wall.groups = { wall.plate, wall.words, wall.count, wall.glitch, wall.slices, wall.eyes }
	for _, group in wall.groups do
		setGroup(group, HIDDEN)
	end
	if sparksRoot then
		sparksRoot.Visible = false
	end
	section.Visible = false
	_wall = wall
	return wall
end

local function restSlices(wall: Wall)
	for _, slice in wall.sliceList do
		local position = slice.frame.Position
		if position.X.Scale ~= slice.restX then
			slice.frame.Position =
				UDim2.new(slice.restX, position.X.Offset, position.Y.Scale, position.Y.Offset)
		end
	end
end

local function restSparks(wall: Wall)
	for _, spark in wall.sparks do
		spark.at = math.huge
		spark.frame.Position = spark.rest
		spark.frame.BackgroundTransparency = HIDDEN
	end
	if wall.sparksRoot then
		wall.sparksRoot.Visible = false
	end
	_sparksOn = false
end

-- Showtime (Between Songs, FD3.8): the next song's line (NextPlate, Title, Sub) fades in.
function ShowFx.wallNext(title: string, sub: string)
	local wall = bindWall()
	if wall == nil then
		return
	end
	local titleLabel, subLabel = wall.title, wall.sub
	if titleLabel then
		titleLabel.Text = title
	end
	if subLabel then
		subLabel.Text = sub
	end
	setGroup(wall.count, HIDDEN)
	fadeGroup(wall.plate, SHOWN, Motion.Settle.seconds, Motion.Settle)
	fadeGroup(wall.words, SHOWN, Motion.Settle.seconds, Motion.Settle)
end

-- Showtime: the count shows `count` (3, 2, 1) on the wall: the line gives way to it; it pops from
-- Ui.PopFromScale (Motion.Pop), or fades in over Motion.Beat under Reduced Motion. plate: on
-- NextPlate (a boss gap's count stands alone over VOLT).
function ShowFx.wallCount(count: number, plate: boolean, rm: boolean)
	local wall = bindWall()
	if wall == nil then
		return
	end
	local label = wall.countLabel
	if label == nil then
		return
	end
	governed(ARENA_KEY, function()
		if groupShowing(wall.words) then
			fadeGroup(wall.words, HIDDEN, Motion.Leave.seconds, Motion.Leave)
		end
		if plate and not groupShowing(wall.plate) then
			fadeGroup(wall.plate, SHOWN, Motion.Settle.seconds, Motion.Settle)
		end
		label.Text = tostring(count)
		local scale = wall.countScale
		if rm or scale == nil then
			setGroup(wall.count, HIDDEN)
			fadeGroup(wall.count, SHOWN, Motion.Beat.seconds, Motion.Beat)
		else
			setGroup(wall.count, SHOWN)
			scale.Scale = Ui.PopFromScale
			TweenService:Create(scale, ClientState.tweenInfo(Motion.Pop), { Scale = 1 }):Play()
		end
	end)
end

-- Showtime: everything on the wall fades out over Motion.Leave (beat 0, a skip, the moment's end).
function ShowFx.wallClear()
	local wall = bindWall()
	if wall == nil then
		return
	end
	for _, group in wall.groups do
		if groupShowing(group) then
			fadeGroup(group, HIDDEN, Motion.Leave.seconds, Motion.Leave)
		end
	end
	_glitchStepAt = math.huge
	restSparks(wall)
end

-- Showtime (VOLT Entrance, FD3.2): the section fades to black over seconds (Motion.Leave's Quad In)
-- while the slices step sideways (at most the Glitch's StepHz a second, by up to its StepScale of
-- the width, a seeded sign) and fade out; Reduced Motion: the plain fade.
function ShowFx.wallGlitch(seconds: number, rm: boolean)
	local wall = bindWall()
	if wall == nil then
		return
	end
	governed(ARENA_KEY, function()
		setGroup(wall.words, HIDDEN)
		setGroup(wall.plate, HIDDEN)
		setGroup(wall.count, HIDDEN)
		setGroup(wall.glitch, HIDDEN)
		fadeGroup(wall.glitch, SHOWN, seconds, Motion.Leave)
		restSlices(wall)
		if rm or #wall.sliceList == 0 then
			setGroup(wall.slices, HIDDEN)
			_glitchStepAt = math.huge
			return
		end
		setGroup(wall.slices, SHOWN)
		fadeGroup(wall.slices, HIDDEN, seconds, Motion.Leave)
		_glitchRng = Random.new(ClientState.trackIndex()) -- every client steps the same way
		_glitchStepAt = if wall.stepHz > 0 then os.clock() else math.huge
	end)
end

-- Showtime: VOLT's pixel shades fade in over the Eyes' FadeSeconds.
function ShowFx.wallEyes()
	local wall = bindWall()
	if wall == nil then
		return
	end
	governed(ARENA_KEY, function()
		setGroup(wall.eyes, HIDDEN)
		fadeGroup(wall.eyes, SHOWN, wall.eyeFadeSeconds, Motion.Settle)
	end)
end

-- Showtime: the black and the shades fade out over seconds and reveal VOLT.
function ShowFx.wallReveal(seconds: number)
	local wall = bindWall()
	if wall == nil then
		return
	end
	governed(ARENA_KEY, function()
		_glitchStepAt = math.huge
		setGroup(wall.slices, HIDDEN)
		restSlices(wall)
		fadeGroup(wall.glitch, HIDDEN, seconds, Motion.Settle)
		fadeGroup(wall.eyes, HIDDEN, seconds, Motion.Settle)
	end)
end

-- Showtime (Boss Victory, FD3.3): VOLT's short-circuit sparks: Showtime.SparkPasses passes
-- Showtime.SparkPassGapSeconds apart, each spark in one pass drifting DriftMinStuds..DriftMaxStuds
-- outward over DriftSeconds (Motion.Settle) while fading. None under Reduced Motion.
function ShowFx.wallSparks(rm: boolean)
	local wall = bindWall()
	if wall == nil or rm or wall.sparksRoot == nil or #wall.sparks == 0 then
		return
	end
	local root: GuiObject = wall.sparksRoot :: GuiObject
	governed(ARENA_KEY, function()
		local rng = Random.new()
		local passes = math.max(1, Showtime.SparkPasses)
		local now = os.clock()
		for index, spark in wall.sparks do
			local pass = (index - 1) % passes
			spark.at = now + pass * math.max(Showtime.SparkPassGapSeconds, 1 / Fx.MaxFlashHz)
			spark.drift = rng:NextNumber(wall.driftMin, math.max(wall.driftMin, wall.driftMax))
			spark.frame.Position = spark.rest
			spark.frame.BackgroundTransparency = HIDDEN
		end
		root.Visible = true
		_sparksOn = true
	end)
end

-- Showtime (a skip, or the moment's end): VOLT's glitch, shades and sparks go. The black, the slices
-- and the shades fade out over Motion.Leave as wallClear's do: a one-frame cut from black to the lit
-- wall would be a brightness extreme the governor never saw (under the VoltWall shot it fills the view).
function ShowFx.wallFinish()
	local wall = bindWall()
	if wall == nil then
		return
	end
	_glitchStepAt = math.huge
	restSlices(wall)
	for _, group in { wall.glitch, wall.slices, wall.eyes } do
		if groupShowing(group) then
			fadeGroup(group, HIDDEN, Motion.Leave.seconds, Motion.Leave)
		end
	end
	restSparks(wall)
end

local function stepSlices(wall: Wall, now: number)
	local rng = _glitchRng
	if now < _glitchStepAt or rng == nil then
		return
	end
	if not groupShowing(wall.slices) then
		_glitchStepAt = math.huge
		return
	end
	_glitchStepAt = now + 1 / wall.stepHz
	for _, slice in wall.sliceList do
		local sign = if rng:NextInteger(0, 1) == 0 then -1 else 1
		local offset = sign * wall.stepScale * rng:NextNumber()
		local position = slice.frame.Position
		slice.frame.Position =
			UDim2.new(slice.restX + offset, position.X.Offset, position.Y.Scale, position.Y.Offset)
	end
end

local function stepSparks(wall: Wall, now: number)
	if not _sparksOn then
		return
	end
	local running = false
	for _, spark in wall.sparks do
		local frame = spark.frame
		if now < spark.at then
			running = true
		elseif wall.driftSeconds > 0 and now < spark.at + wall.driftSeconds then
			running = true
			local u = (now - spark.at) / wall.driftSeconds
			local eased = ClientState.ease(Motion.Settle, u)
			local distance = spark.drift * eased
			frame.Position = UDim2.new(
				spark.rest.X.Scale + spark.dirX * distance,
				spark.rest.X.Offset,
				spark.rest.Y.Scale + spark.dirY * distance,
				spark.rest.Y.Offset
			)
			frame.BackgroundTransparency = spark.base + (1 - spark.base) * eased
		elseif frame.BackgroundTransparency ~= HIDDEN then
			frame.BackgroundTransparency = HIDDEN
		end
	end
	if not running then
		restSparks(wall)
	end
end

local function stepWall(now: number)
	local wall = _wall
	if wall == nil then
		if not _wallTried then
			bindWall()
		end
		return
	end
	for _, group in wall.groups do
		stepGroup(group, now)
	end
	stepSlices(wall, now)
	stepSparks(wall, now)
	local layer = wall.layer
	local visible = groupShowing(wall.plate)
		or groupShowing(wall.words)
		or groupShowing(wall.count)
		or groupShowing(wall.glitch)
		or groupShowing(wall.eyes)
		or _sparksOn
	if layer.Visible ~= visible then
		layer.Visible = visible
	end
	if visible then
		local x = ClientState.wallDockX()
		local position = layer.Position
		if position.X.Scale ~= x then
			layer.Position = UDim2.new(x, position.X.Offset, position.Y.Scale, position.Y.Offset)
		end
	end
end

-- Screen close-ups (FD3.4) ---------------------------------------------------------------------------

-- The booth's landed piece of gearId (SpawnBeat -1: on stage), or nil.
local function landedGear(model: Model, gearId: string): Model?
	local folder = model:FindFirstChild(NAME.Gear)
	local gear = if folder then folder:FindFirstChild(gearId) else nil
	if gear == nil or not gear:IsA("Model") then
		return nil
	end
	local spawnBeat = ClientState.finite(gear:GetAttribute(Attr.SpawnBeat))
	if spawnBeat ~= nil and spawnBeat >= 0 then
		return nil -- still landing
	end
	return gear
end

-- The pooled preview of gearId in a ShowView, framed by the Hud icon rule.
local function viewFor(viewport: ViewportFrame, gearId: string): ScreenView?
	local existing = _views[viewport]
	if existing and existing.gearId == gearId and existing.model and existing.model.Parent then
		return existing
	end
	local previews = _previews
	local template = if previews then previews:FindFirstChild(gearId) else nil
	if template == nil or not template:IsA("Model") then
		return nil
	end
	local view: ScreenView
	if existing then
		local old = existing.model
		if old then
			old:Destroy()
		end
		view = existing
	else
		local camera = Instance.new("Camera")
		camera.Name = PREVIEW_CAMERA
		camera.FieldOfView = Ui.IconFov
		camera.Parent = viewport
		view = {
			viewport = viewport,
			model = nil,
			gearId = gearId,
			camera = camera,
			focus = Vector3.zero,
			distance = 0,
			turn = numberAttribute(viewport, ATTR.TurnRev) or 0,
		}
		_views[viewport] = view
	end
	local model = template:Clone()
	model.Name = PREVIEW_NAME
	local box, size = model:GetBoundingBox()
	view.model = model
	view.gearId = gearId
	view.focus = box.Position
	view.distance = size.Magnitude / 2 / math.sin(math.rad(Ui.IconFov) / 2) / Ui.IconFill
	model.Parent = viewport
	viewport.CurrentCamera = view.camera
	return view
end

local function aimView(view: ScreenView, angle: number)
	local pitch = math.rad(Ui.IconPitchDegrees)
	local flat = math.cos(pitch) * view.distance
	local eye = view.focus
		+ Vector3.new(
			math.sin(angle) * flat,
			math.sin(pitch) * view.distance,
			math.cos(angle) * flat
		)
	view.camera.CFrame = CFrame.lookAt(eye, view.focus)
end

local function stopScreens(index: number)
	local show = _screens[index]
	if show == nil then
		return
	end
	_screens[index] = nil
	local frames = show.shows
	governed(boothKey(index), function()
		for _, frame in frames do
			frame.Visible = false
		end
	end)
end

-- Showtime: the close-up of gearId on both screens of the booth's landed Jumbotrons (else its LED
-- Wall) for seconds ("NEW"); still under Reduced Motion. False when the booth has neither.
function ShowFx.screenShow(
	boothIndex: number,
	gearId: string,
	seconds: number,
	rm: boolean
): boolean
	if not _ready then
		return false
	end
	local model = ClientState.booth(boothIndex)
	if model == nil then
		return false
	end
	local screenGear: Model? = nil
	local screenId = ""
	for _, id in SCREEN_GEAR do
		local found = landedGear(model, id)
		if found then
			screenGear, screenId = found, id
			break
		end
	end
	local guiNames = Assets.ScreenGuis[screenId]
	if screenGear == nil or guiNames == nil then
		return false
	end
	stopScreens(boothIndex)
	local show: ScreenShow = {
		booth = boothIndex,
		shows = {},
		views = {},
		at = os.clock(),
		untilClock = os.clock() + seconds,
		rm = rm,
		live = false,
	}
	for screenName, guiName in guiNames do
		local screen = screenGear:FindFirstChild(screenName)
		local gui = if screen then screen:FindFirstChild(guiName) else nil
		local frame: GuiObject? = ClientState.find(gui, NAME.Show, "GuiObject")
		local viewport: ViewportFrame? = ClientState.find(frame, NAME.ShowView, "ViewportFrame")
		if frame and viewport then
			local view = viewFor(viewport, gearId)
			if view then
				aimView(view, 0)
				table.insert(show.views, view)
			end
			local caption: TextLabel? = ClientState.find(frame, NAME.ShowCaption, "TextLabel")
			if caption then
				caption.Text = ClientState.copy("ShowScreenNew")
			end
			table.insert(show.shows, frame)
		end
	end
	if #show.shows == 0 then
		return false
	end
	_screens[boothIndex] = show
	governed(boothKey(boothIndex), function()
		if _screens[boothIndex] ~= show then
			return
		end
		show.live = true
		for _, frame in show.shows do
			frame.Visible = true
		end
	end)
	return true
end

local function stepScreens(now: number)
	for index, show in _screens do
		if now >= show.untilClock then
			stopScreens(index)
		elseif show.live and not show.rm then
			local angle = FULL_TURN * (now - show.at)
			for _, view in show.views do
				if view.turn > 0 then
					aimView(view, angle * view.turn)
				end
			end
		end
	end
end

-- Venue Unlock's build (FD3.1) -----------------------------------------------------------------------

-- The booth's geometry for the shutter and the plane: its centre x, the backdrop's centre and front z
-- and its top (the Backdrop's bounding box, else the venue rules of Balance.Audit).
local function measure(build: Build, backdrop: Instance?): number
	if backdrop and backdrop:IsA("Model") then
		local box, size = backdrop:GetBoundingBox()
		build.centreZ = box.Position.Z
		build.frontZ = box.Position.Z + size.Z / 2
		return box.Position.Y + size.Y / 2
	end
	build.centreZ = Stage.VenuePivotZ
	build.frontZ = Stage.VenuePivotZ + Audit.VenueHalfDepth
	return Stage.DeckTopY + Audit.VenueMaxY
end

local function newBuild(index: number, model: Model, old: Instance?): Build
	local build: Build = {
		booth = index,
		key = boothKey(index),
		model = model,
		state = STATE_PREPARED,
		style = Values.VenueBuildPrint,
		rm = false,
		own = false,
		old = old,
		copy = nil,
		oldParts = {},
		copyShown = false,
		pieces = {},
		cx = ClientState.boothCentreX(index) or model:GetPivot().Position.X,
		centreZ = Stage.VenuePivotZ,
		frontZ = Stage.VenuePivotZ,
		oldTop = Stage.DeckTopY,
		newTop = Stage.DeckTopY,
		swappedClock = math.huge,
		pops = 0,
		shutter = nil,
		door = nil,
		ribs = nil,
		doorWidth = 0,
		doorDepth = 0,
		doorFull = 0,
		doorRolled = 0,
		shutterPivot = CFrame.identity,
		shutterFrom = 0,
		shutterTo = 0,
		shutterAt = math.huge,
		shutterSeconds = 0,
		shutterUp = false,
		shutterMoving = false,
		plane = nil,
		planeFrom = 0,
		planeTo = 0,
		planeAt = math.huge,
		planeSeconds = 0,
		planeUp = false,
		planeMoving = false,
		stepAt = math.huge,
		stepSeconds = 0,
		nextPiece = 1,
		copyFadeAt = math.huge,
		copyFadeSeconds = 0,
	}
	build.oldTop = measure(build, old)
	build.newTop = build.oldTop
	return build
end

-- The old Backdrop's hidden client copy (no lights, emitters or sounds), ready to stand in for it
-- from the frame the server replaces it.
local function copyOld(build: Build, backdrop: Instance)
	local copy = backdrop:Clone()
	if copy == nil or not copy:IsA("Model") then
		return
	end
	stripCopy(copy)
	copy.Name = NAME.OldCopy
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			local faces = facesOf(descendant)
			setHidden(descendant, faces, HIDDEN)
			table.insert(build.oldParts, {
				part = descendant,
				faces = faces,
				centreY = descendant.Position.Y,
				fadeAt = math.huge,
				swapping = false,
			})
		end
	end
	copy.Parent = clientFx(build.model)
	build.copy = copy
end

local function destroyCopy(build: Build)
	local copy = build.copy
	if copy then
		copy:Destroy()
	end
	build.copy = nil
	table.clear(build.oldParts)
end

local function showCopy(build: Build)
	if build.copyShown then
		return
	end
	build.copyShown = true
	for _, old in build.oldParts do
		setHidden(old.part, old.faces, SHOWN)
	end
end

local function destroyShutter(build: Build)
	local shutter = build.shutter
	if shutter then
		shutter:Destroy()
	end
	build.shutter = nil
	build.door = nil
	build.ribs = nil
	build.shutterAt = math.huge
end

local function destroyPlane(build: Build)
	local plane = build.plane
	if plane then
		plane:Destroy()
	end
	build.plane = nil
	build.planeMoving = false
end

-- One more part of the new Backdrop is built: BuildPop and BuildPopAlt in turn on your booth, each
-- Audio.BuildPopSpeedStep faster than the last (up to Audio.BuildPopSpeedMax).
local function popSound(build: Build)
	build.pops += 1
	if not build.own then
		return
	end
	local speed = math.min(1 + (build.pops - 1) * Audio.BuildPopSpeedStep, Audio.BuildPopSpeedMax)
	Sfx.play(if build.pops % 2 == 1 then SFX_POP else SFX_POP_ALT, {
		speed = speed,
		noJitter = true,
	})
end

local function showPiece(piece: Piece)
	piece.shown = true
	piece.popAt = -math.huge
	if piece.part.Size ~= piece.size then
		piece.part.Size = piece.size
	end
	setHidden(piece.part, piece.faces, SHOWN)
	local holo = piece.holo
	if holo then
		holo:Destroy()
		piece.holo = nil
	end
end

-- The build's stand-ins go and every new part shows as built.
local function settleBuild(build: Build)
	destroyShutter(build)
	destroyPlane(build)
	destroyCopy(build)
	for _, piece in build.pieces do
		showPiece(piece)
	end
end

-- The build ends: it leaves _builds at once, and its end state (the rest of the room on; the plane,
-- the holograms, the shutter and the copy gone) lands as one governed switch: now, or at the latest
-- 1 / Fx.MaxFlashHz later. now: at once, for a booth that is gone, a step that failed, or a Dev
-- replay that hides the same parts again next.
local function finishBuild(build: Build, now: boolean?)
	if _builds[build.booth] == build then
		_builds[build.booth] = nil
	end
	if now then
		settleBuild(build)
		return
	end
	governed(build.key, function()
		local ok, err = pcall(settleBuild, build)
		guard("a venue finish", ok, err)
	end)
end

-- The new Backdrop arrived: hidden at once (its copy stands in) until it builds.
local function onSwap(build: Build, backdrop: Model)
	build.state = STATE_SWAPPED
	build.swappedClock = os.clock()
	local box, size = backdrop:GetBoundingBox()
	build.newTop = box.Position.Y + size.Y / 2
	table.clear(build.pieces)
	for _, descendant in backdrop:GetDescendants() do
		if descendant:IsA("BasePart") then
			local faces = facesOf(descendant)
			setHidden(descendant, faces, HIDDEN)
			local volume = descendant.Size.X * descendant.Size.Y * descendant.Size.Z
			table.insert(build.pieces, {
				part = descendant,
				size = descendant.Size,
				faces = faces,
				centreY = descendant.Position.Y,
				-- FD3.1: the shell first, then the props, then the Neon parts (biggest first)
				order = if descendant.Material == Enum.Material.Neon then -volume else volume,
				shown = false,
				holo = nil,
				popAt = -math.huge,
				pop = false,
			})
		end
	end
	table.sort(build.pieces, function(a: Piece, b: Piece): boolean
		local aNeon, bNeon = a.order < 0, b.order < 0
		if aNeon ~= bNeon then
			return bNeon
		end
		return math.abs(a.order) > math.abs(b.order)
	end)
	showCopy(build)
	if build.door and build.shutterAt < math.huge and not build.shutterMoving then
		destroyCopy(build) -- the door is down already: the copy behind it is not needed
	end
end

-- Showtime: a swap is pending on the booth (its SwapBeat is set): a hidden copy of its Backdrop waits
-- for the frame the server replaces it.
function ShowFx.venuePrepare(boothIndex: number)
	if not _ready then
		return
	end
	local model = ClientState.booth(boothIndex)
	if model == nil then
		return
	end
	local backdrop = model:FindFirstChild(NAME.Backdrop)
	local build = _builds[boothIndex]
	if build then
		if build.state ~= STATE_PREPARED or build.old == backdrop then
			return -- under way, or prepared already
		end
		finishBuild(build)
	end
	local fresh = newBuild(boothIndex, model, backdrop)
	_builds[boothIndex] = fresh
	if backdrop then
		copyOld(fresh, backdrop)
	end
end

-- The shutter (style Shutter) over the facade: rolling down over seconds, or down at once (0 seconds);
-- under Reduced Motion it fades in at full size.
local function openShutter(build: Build, seconds: number)
	local template = _fx[FX.VenueShutter]
	if template == nil or not template:IsA("Model") then
		return
	end
	local shutter = template:Clone()
	local door = shutter:FindFirstChild(NAME.Door)
	if door == nil or not door:IsA("BasePart") then
		shutter:Destroy()
		return
	end
	shutter.Name = NAME.Shutter
	local doorPart: BasePart = door
	build.shutter = shutter
	build.door = doorPart
	build.ribs = ClientState.find(doorPart, NAME.Ribs, "SurfaceGui")
	build.doorWidth = doorPart.Size.X
	build.doorFull = doorPart.Size.Y
	build.doorDepth = doorPart.Size.Z
	build.doorRolled = math.clamp(numberAttribute(shutter, ATTR.Rolled) or 0, 0, build.doorFull)
	-- the pivot is the door's top edge centre (as built), in front of the backdrop's face
	build.shutterPivot = CFrame.new(
		build.cx,
		Stage.DeckTopY + build.doorFull,
		build.frontZ + Showtime.ShutterGapStuds
	)
	build.shutterUp = false
	build.shutterSeconds = seconds
	build.shutterMoving = true
	local height = build.doorFull
	if build.rm then
		build.shutterFrom, build.shutterTo = HIDDEN, SHOWN
		doorPart.Transparency = HIDDEN
		local ribs = build.ribs
		if ribs then
			ribs.Enabled = false -- they show once the door has faded in
		end
	else
		build.shutterFrom = if seconds > 0 then build.doorRolled else build.doorFull
		build.shutterTo = build.doorFull
		height = build.shutterFrom
	end
	doorPart.Size = Vector3.new(build.doorWidth, height, build.doorDepth)
	doorPart.CFrame = build.shutterPivot * CFrame.new(0, -height / 2, 0)
	governed(build.key, function()
		if build.shutter ~= shutter then
			return
		end
		build.shutterAt = os.clock()
		shutter.Parent = clientFx(build.model)
	end)
end

-- Showtime: the window of the booth's Venue Unlock opens (FD3.1): style Shutter rolls its shutter down
-- over shutterSeconds (0: down at once, a late window); style Print waits for the swap. own: your
-- booth (its parts play BuildPop). False with no booth.
function ShowFx.venueOpen(
	boothIndex: number,
	style: string,
	rm: boolean,
	own: boolean,
	shutterSeconds: number
): boolean
	if not _ready then
		return false
	end
	local build = _builds[boothIndex]
	if build == nil then
		ShowFx.venuePrepare(boothIndex)
		build = _builds[boothIndex]
	end
	if build == nil then
		return false
	end
	build.style = if style == Values.VenueBuildShutter
		then Values.VenueBuildShutter
		else Values.VenueBuildPrint
	build.rm = rm
	build.own = own
	if build.state == STATE_PREPARED then
		build.state = STATE_OPEN
	end
	if build.style == Values.VenueBuildShutter and build.shutter == nil then
		openShutter(build, if build.state == STATE_SWAPPED then 0 else shutterSeconds)
	end
	return true
end

-- Showtime (DevHooks Showtime, Studio): the booth's Venue Unlock replays its own Backdrop: the copy
-- stands in for it and the Backdrop builds as if it had just arrived.
function ShowFx.venueReplay(boothIndex: number, style: string, rm: boolean, own: boolean): boolean
	if not _ready then
		return false
	end
	local model = ClientState.booth(boothIndex)
	local backdrop = if model then model:FindFirstChild(NAME.Backdrop) else nil
	if model == nil or backdrop == nil or not backdrop:IsA("Model") then
		return false
	end
	local existing = _builds[boothIndex]
	if existing then
		finishBuild(existing, true)
	end
	local build = newBuild(boothIndex, model, backdrop)
	_builds[boothIndex] = build
	copyOld(build, backdrop)
	ShowFx.venueOpen(boothIndex, style, rm, own, 0)
	onSwap(build, backdrop)
	return true
end

local function startPlane(build: Build, from: number, to: number, seconds: number, up: boolean)
	local template = _fx[FX.ScanPlane]
	if template == nil or not template:IsA("BasePart") then
		return
	end
	local plane = build.plane
	if plane == nil then
		local created = template:Clone()
		created.Name = NAME.ScanPlane
		created.Anchored = true
		created.CanCollide = false
		created.CanQuery = false
		created.CanTouch = false
		created.CFrame = CFrame.new(build.cx, from, build.centreZ)
		build.plane = created
		governed(build.key, function()
			if build.plane == created then
				created.Parent = clientFx(build.model)
			end
		end)
	end
	build.planeFrom = from
	build.planeTo = to
	build.planeAt = os.clock()
	build.planeSeconds = math.max(seconds, 0)
	build.planeUp = up
	build.planeMoving = true
end

-- Showtime (style Print, FD3.1 / spec 7.1): the scan plane sweeps down the old Backdrop's copy over
-- seconds; each part takes the hologram look as the plane passes its centre and fades out. Under
-- Reduced Motion (or with no plane) the copy fades out over seconds.
function ShowFx.venueDown(boothIndex: number, seconds: number)
	local build = _builds[boothIndex]
	if build == nil or build.style ~= Values.VenueBuildPrint then
		return
	end
	showCopy(build)
	if build.rm or _fx[FX.ScanPlane] == nil then
		build.copyFadeAt = os.clock()
		build.copyFadeSeconds = seconds
		return
	end
	startPlane(build, build.oldTop, Stage.DeckTopY, seconds, false)
end

-- Showtime (style Shutter): the shutter rolls up over seconds (a fade under Reduced Motion), then goes.
function ShowFx.venueShutterUp(boothIndex: number, seconds: number)
	local build = _builds[boothIndex]
	if build == nil or build.door == nil then
		return
	end
	destroyCopy(build)
	build.shutterUp = true
	build.shutterAt = os.clock()
	build.shutterSeconds = seconds
	build.shutterMoving = true
	if build.rm then
		build.shutterFrom, build.shutterTo = SHOWN, HIDDEN
		local ribs = build.ribs
		if ribs and ribs.Enabled then
			-- the ribs and their glow go first, as one governed switch; the door fades from that frame
			build.shutterAt = math.huge
			governed(build.key, function()
				ribs.Enabled = false
				if build.ribs == ribs then
					build.shutterAt = os.clock()
				end
			end)
		end
	else
		local door = build.door :: BasePart
		build.shutterFrom = door.Size.Y
		build.shutterTo = build.doorRolled
	end
end

-- Showtime: the new Backdrop builds. Style Print: every part as a hologram copy under the scan plane
-- rising over seconds, each turning real as the plane passes its centre. Style Shutter: one part per
-- stepSeconds pops in (Size from Ui.PopFromScale over Motion.Pop, with a fade). Reduced Motion: one
-- part per stepSeconds fades in over Motion.Settle.
function ShowFx.venueBuild(boothIndex: number, seconds: number, stepSeconds: number)
	local build = _builds[boothIndex]
	if build == nil or build.state ~= STATE_SWAPPED then
		return
	end
	if build.style == Values.VenueBuildPrint and not build.rm and _fx[FX.ScanPlane] ~= nil then
		local holos: { { piece: Piece, holo: BasePart } } = {}
		local folder = clientFx(build.model)
		for _, piece in build.pieces do
			local copy = if not piece.shown and piece.holo == nil then piece.part:Clone() else nil
			if copy then -- nil too for a part that is not Archivable: it turns real as the plane passes
				holoLook(copy)
				copy.Name = NAME.Hologram
				copy.LocalTransparencyModifier = SHOWN
				piece.holo = copy
				table.insert(holos, { piece = piece, holo = copy })
			end
		end
		-- one governed switch: what is left of the old room's copy goes in the frame the holograms
		-- come, so the facade is never empty while the governor holds them
		local oldCopy = build.copy
		governed(build.key, function()
			if oldCopy ~= nil and build.copy == oldCopy then
				destroyCopy(build)
			end
			for _, item in holos do
				if item.piece.holo == item.holo then
					item.holo.Parent = folder
				end
			end
		end)
		startPlane(build, Stage.DeckTopY, build.newTop, seconds, true)
		return
	end
	destroyCopy(build)
	build.stepSeconds = math.max(stepSeconds, 0)
	build.stepAt = os.clock()
	build.nextPiece = 1
end

-- Showtime: the booth's build ends at once (a skip, the moment's end, a swap that never came).
function ShowFx.venueFinish(boothIndex: number)
	local build = _builds[boothIndex]
	if build then
		finishBuild(build)
	end
end

local function stepShutter(build: Build, now: number)
	local door = build.door
	if door == nil or not build.shutterMoving or now < build.shutterAt then
		return
	end
	local u = if build.shutterSeconds > 0 then (now - build.shutterAt) / build.shutterSeconds else 1
	local token = if build.shutterUp then Motion.Leave else Motion.Settle
	local eased = if u >= 1 then 1 else ClientState.ease(token, u)
	local value = build.shutterFrom + (build.shutterTo - build.shutterFrom) * eased
	if build.rm then
		door.Transparency = value -- full size: only its face fades (Reduced Motion)
	else
		local height = math.max(value, 0)
		door.Size = Vector3.new(build.doorWidth, height, build.doorDepth)
		door.CFrame = build.shutterPivot * CFrame.new(0, -height / 2, 0)
	end
	if u < 1 then
		return
	end
	build.shutterMoving = false
	if build.shutterUp then
		destroyShutter(build)
		return
	end
	local ribs = build.ribs
	if ribs and not ribs.Enabled then
		-- the ribs and their BottomGlow (LightInfluence 0) come on: one governed switch
		governed(build.key, function()
			if build.ribs == ribs and not build.shutterUp then
				ribs.Enabled = true
			end
		end)
	end
	if build.state == STATE_SWAPPED and build.copy then
		destroyCopy(build) -- the door is down: the copy behind it is not needed
	end
end

local function stepPlane(build: Build, now: number)
	local plane = build.plane
	if plane == nil or not build.planeMoving then
		return
	end
	local u = if build.planeSeconds > 0 then (now - build.planeAt) / build.planeSeconds else 1
	local y = build.planeFrom + (build.planeTo - build.planeFrom) * math.clamp(u, 0, 1)
	table.insert(_moveParts, plane)
	table.insert(_moveCFrames, CFrame.new(build.cx, y, build.centreZ))
	if build.planeUp then
		for _, piece in build.pieces do
			if not piece.shown and y >= piece.centreY then
				-- counted now; the governor may hold its flash a few frames, and the part turns
				-- real whenever it lands (showPiece is idempotent; a finish may have done it first)
				piece.shown = true
				governed(build.key, function()
					showPiece(piece)
				end)
				popSound(build)
			end
		end
	else
		for _, old in build.oldParts do
			if not old.swapping and y <= old.centreY and old.part.Parent then
				-- counted now; the swap to the hologram look is a colour switch, so it lands
				-- through the governor (one flash with the others of that frame), then fades
				old.swapping = true
				governed(build.key, function()
					if old.part.Parent then
						holoLook(old.part)
						table.clear(old.faces) -- holoLook took its Decals off
						old.fadeAt = os.clock()
					end
				end)
			end
		end
	end
	if u >= 1 then
		build.planeMoving = false
		if build.planeUp then
			-- the Neon plane going is a brightness switch too: governed, after every reveal it passed
			governed(build.key, function()
				if build.plane == plane then
					destroyPlane(build)
				end
			end)
		end
	end
end

local function stepCopy(build: Build, now: number)
	if build.copy == nil then
		return
	end
	local fading = build.copyFadeAt < math.huge
	local whole = 0
	if fading then
		whole = if build.copyFadeSeconds > 0
			then math.clamp((now - build.copyFadeAt) / build.copyFadeSeconds, 0, 1)
			else 1
	end
	local remaining = false
	for _, old in build.oldParts do
		local amount = whole
		if old.fadeAt < math.huge then
			amount = math.max(amount, math.clamp((now - old.fadeAt) / Motion.Leave.seconds, 0, 1))
		end
		if amount > 0 then
			setHidden(old.part, old.faces, amount)
		end
		if amount < 1 then
			remaining = true
		end
	end
	if (fading or not build.planeMoving) and not remaining and build.copyShown then
		destroyCopy(build)
	end
end

local function stepPieces(build: Build, now: number)
	if now >= build.stepAt then
		local piece = build.pieces[build.nextPiece]
		while piece and piece.shown do
			build.nextPiece += 1
			piece = build.pieces[build.nextPiece]
		end
		if piece == nil then
			build.stepAt = math.huge
		else
			local chosen: Piece = piece
			build.nextPiece += 1
			build.stepAt = now + build.stepSeconds
			chosen.shown = true
			chosen.pop = not build.rm and build.style == Values.VenueBuildShutter
			popSound(build)
			governed(build.key, function()
				chosen.popAt = os.clock()
			end)
		end
	end
	for _, piece in build.pieces do
		if piece.popAt > -math.huge then
			local token = if piece.pop then Motion.Pop else Motion.Settle
			local u = (now - piece.popAt) / token.seconds
			if u >= 1 then
				showPiece(piece)
			else
				local eased = ClientState.ease(token, u)
				setHidden(piece.part, piece.faces, 1 - math.clamp(u, 0, 1))
				if piece.pop then
					local scale = Ui.PopFromScale + (1 - Ui.PopFromScale) * eased
					piece.part.Size = piece.size * scale
				end
			end
		end
	end
end

-- One booth's build this frame: the swap hidden in the frame it arrives, then its pieces moving.
local function stepBuild(index: number, build: Build, now: number)
	local model = build.model
	if model.Parent == nil then
		finishBuild(build, true)
		return
	end
	local current = model:FindFirstChild(NAME.Backdrop)
	if build.state ~= STATE_SWAPPED then
		if current ~= build.old then
			if build.old ~= nil and build.copy then
				showCopy(build) -- the old one is gone: its copy stands in at once
			end
			if current and current:IsA("Model") then
				onSwap(build, current)
			end
		end
	else
		-- replaced again mid-build (the newest stands as it is), or a build nobody finished: it
		-- never outlives its Gap
		local first = build.pieces[1]
		local replaced = current ~= nil and first ~= nil and not current:IsAncestorOf(first.part)
		if replaced or now - build.swappedClock > Balance.Set.ShowtimeGapSeconds then
			finishBuild(build)
		end
	end
	if _builds[index] == build then
		stepShutter(build, now)
		stepPlane(build, now)
		stepCopy(build, now)
		stepPieces(build, now)
	end
end

-- Every booth's build, each on its own guard: a failing build is finished (its room shown as it
-- is), so a fault never leaves a backdrop hidden.
local function stepBuilds(now: number)
	for index, build in _builds do
		local ok, err = pcall(stepBuild, index, build, now)
		if not ok then
			guard("a venue build", ok, err)
			pcall(finishBuild, build, true)
			if _builds[index] == build then
				_builds[index] = nil
			end
		end
	end
end

-- The trophy (FD3.3) -------------------------------------------------------------------------------------

local function destroyTrophy(index: number)
	local trophy = _trophies[index]
	if trophy then
		_trophies[index] = nil
		trophy.model:Destroy()
	end
end

local function placeTrophy(trophy: Trophy, pivot: CFrame)
	for index, part in trophy.parts do
		table.insert(_moveParts, part)
		table.insert(_moveCFrames, pivot * trophy.offsets[index])
	end
end

local function landTrophy(trophy: Trophy)
	trophy.landed = true
	for _, part in trophy.parts do
		if part.LocalTransparencyModifier ~= SHOWN then
			part.LocalTransparencyModifier = SHOWN
		end
	end
	-- placed at once, not through the frame's BulkMoveTo list: a skip lands it from outside onRender
	-- (Showtime.onTap, Showtime.onRender), and onRender clears that list before it moves anything
	trophy.model:PivotTo(trophy.to)
	local emitter = trophy.burst
	if emitter == nil or trophy.burstBase <= 0 then
		return
	end
	local factor = ClientState.qualityScale() * (if trophy.rm then Fx.RmBurstFactor else 1)
	local count = math.min(Fx.MaxBurstParticles, math.ceil(trophy.burstBase * factor))
	local burst: ParticleEmitter = emitter
	governed(boothKey(trophy.booth), function()
		if burst.Parent and count > 0 then
			burst:Emit(count)
		end
	end)
end

-- Showtime: Assets.Fx.TrophyRise rises onto the booth's NamePlate (FD3.3): Showtime.TrophyRiseStuds
-- below its top to its top over Showtime.TrophyRiseSeconds (Motion.Settle), one Burst on landing; held
-- until server time holdUntil, then faded out over Motion.Leave. Reduced Motion: it fades in on the
-- plate and bursts x Fx.RmBurstFactor. False when the template or the plate is missing.
function ShowFx.trophy(boothIndex: number, rm: boolean, holdUntil: number): boolean
	if not _ready then
		return false
	end
	local model = ClientState.booth(boothIndex)
	local template = _fx[FX.TrophyRise]
	local plate = if model then model:FindFirstChild(NAME.NamePlate) else nil
	if model == nil or template == nil or not template:IsA("Model") then
		return false
	end
	if plate == nil or not plate:IsA("BasePart") then
		return false
	end
	destroyTrophy(boothIndex)
	local clone = template:Clone()
	clone.Name = NAME.Trophy
	local pivot = clone:GetPivot()
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
			table.insert(offsets, pivot:ToObjectSpace(descendant.CFrame))
		end
	end
	local top = (plate.CFrame * CFrame.new(0, plate.Size.Y / 2, 0)).Position
	local to = CFrame.new(top)
	local from = to - Vector3.new(0, Showtime.TrophyRiseStuds, 0)
	local burstPoint = clone:FindFirstChild(NAME.Burst, true)
	local found = if burstPoint then burstPoint:FindFirstChildWhichIsA("ParticleEmitter") else nil
	local emitter: ParticleEmitter? = if found then found :: ParticleEmitter else nil
	local trophy: Trophy = {
		booth = boothIndex,
		model = clone,
		parts = parts,
		offsets = offsets,
		from = from,
		to = to,
		at = os.clock(),
		seconds = Showtime.TrophyRiseSeconds,
		rm = rm,
		landed = false,
		holdUntil = holdUntil,
		fadeAt = math.huge,
		burst = emitter,
		burstBase = numberAttribute(emitter, ATTR.BurstCount) or 0,
	}
	clone:PivotTo(if rm then to else from)
	if rm then
		for _, part in parts do
			part.LocalTransparencyModifier = HIDDEN
		end
	end
	clone.Parent = clientFx(model)
	_trophies[boothIndex] = trophy
	return true
end

-- Showtime (a skip): the booth's trophy stands on its plate now (it still fades at its time).
function ShowFx.trophyFinish(boothIndex: number)
	local trophy = _trophies[boothIndex]
	if trophy and not trophy.landed then
		landTrophy(trophy)
	end
end

local function stepTrophies(now: number)
	local serverNow = ClientState.serverNow()
	for index, trophy in _trophies do
		if trophy.model.Parent == nil then
			_trophies[index] = nil
		elseif not trophy.landed then
			local u = if trophy.seconds > 0 then (now - trophy.at) / trophy.seconds else 1
			if u >= 1 then
				landTrophy(trophy)
			elseif trophy.rm then
				local hidden = 1 - ClientState.ease(Motion.Settle, u)
				for _, part in trophy.parts do
					part.LocalTransparencyModifier = hidden
				end
			else
				placeTrophy(trophy, trophy.from:Lerp(trophy.to, ClientState.ease(Motion.Settle, u)))
			end
		elseif trophy.fadeAt == math.huge then
			if serverNow >= trophy.holdUntil then
				trophy.fadeAt = now
			end
		else
			local u = (now - trophy.fadeAt) / Motion.Leave.seconds
			if u >= 1 then
				destroyTrophy(index)
			else
				local hidden = ClientState.ease(Motion.Leave, u)
				for _, part in trophy.parts do
					part.LocalTransparencyModifier = hidden
				end
			end
		end
	end
end

-- Phone lights (FD3.7) -------------------------------------------------------------------------------

local function phonePool(): { BasePart }
	if #_phonePool > 0 then
		return _phonePool
	end
	local template = _fx[FX.PhoneLight]
	if template == nil or not template:IsA("BasePart") then
		return _phonePool
	end
	local alt = stringAttribute(template, ATTR.AltPalette)
	local every = numberAttribute(template, ATTR.AltEvery) or 0
	for index = 1, Showtime.PhoneLightsMax do
		local light = template:Clone()
		light.Name = NAME.Phone .. index
		light.Anchored = true
		light.CanCollide = false
		light.CanQuery = false
		light.CanTouch = false
		if alt and every > 0 and index % every == 0 then
			light.Color = ClientState.color(alt)
		end
		table.insert(_phonePool, light)
	end
	return _phonePool
end

-- Showtime: the phones of the booth's back row: pooled PhoneLight parts held above its near fans'
-- right hands (CrowdFx.backRowHands) for seconds, moving with them (standing still under Reduced
-- Motion). Mid and High quality only (the director decides). False with no template.
function ShowFx.phones(boothIndex: number, seconds: number, rm: boolean): boolean
	if not _ready then
		return false
	end
	local model = ClientState.booth(boothIndex)
	local pool = phonePool()
	if model == nil or #pool == 0 then
		return false
	end
	ShowFx.phonesStop()
	local phones: Phones = {
		booth = boothIndex,
		untilClock = os.clock() + seconds,
		rm = rm,
		placed = false,
		live = false,
	}
	_phones = phones
	local folder = clientFx(model)
	governed(boothKey(boothIndex), function()
		if _phones ~= phones then
			return
		end
		phones.live = true
		for _, light in pool do
			light.LocalTransparencyModifier = HIDDEN
			light.Parent = folder
		end
	end)
	return true
end

-- Showtime: the phone lights go (pooled again).
function ShowFx.phonesStop()
	local phones = _phones
	if phones == nil then
		return
	end
	_phones = nil
	local pool = _phonePool
	governed(boothKey(phones.booth), function()
		if _phones ~= nil then
			return -- a new sway took the pool over
		end
		for _, light in pool do
			light.Parent = nil
		end
	end)
end

local function stepPhones(now: number)
	local phones = _phones
	if phones == nil then
		return
	end
	if now >= phones.untilClock then
		ShowFx.phonesStop()
		return
	end
	if not phones.live or (phones.rm and phones.placed) then
		return
	end
	local hands = CrowdFx.backRowHands(phones.booth)
	local lift = Vector3.new(0, Showtime.PhoneLiftStuds, 0)
	for index, light in _phonePool do
		local hand = hands[index]
		if hand then
			table.insert(_moveParts, light)
			table.insert(_moveCFrames, CFrame.new(hand + lift))
			if light.LocalTransparencyModifier ~= SHOWN then
				light.LocalTransparencyModifier = SHOWN
			end
		elseif light.LocalTransparencyModifier ~= HIDDEN then
			light.LocalTransparencyModifier = HIDDEN
		end
	end
	if #hands > 0 then
		phones.placed = true
	end
end

-- Lifecycle ------------------------------------------------------------------------------------------

-- Showtime asks before every call: true once init and start both ran (DropClient runs this module
-- then; one it skipped never takes a moment).
function ShowFx.ready(): boolean
	return _ready and _started
end

-- A booth's owner changed: whatever this module shows on it goes.
local function onOwnerChanged(index: number)
	local build = _builds[index]
	if build then
		finishBuild(build)
	end
	destroyTrophy(index)
	stopScreens(index)
	local phones = _phones
	if phones and phones.booth == index then
		ShowFx.phonesStop()
	end
end

function ShowFx.init(_context: ClientState.Context)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("Fx") else nil
	if fx then
		for _, name in Assets.Fx do
			local template = fx:FindFirstChild(name)
			if template then
				_fx[name] = template
			end
		end
	end
	_previews = if assets then assets:FindFirstChild("GearPreview") else nil
	pcall(function()
		_hologramMaterial = (Enum.Material :: any)[Fx.HologramMaterial]
	end)
	ClientState.BoothAttribute:Connect(function(index: number, name: string)
		if name == Attr.OwnerUserId then
			onOwnerChanged(index)
		end
	end)
	ClientState.SetState:Connect(function()
		if ClientState.playing() then
			-- the next track plays: no build outlives its Gap (a hold Showtime forgot, as StageFx's)
			for _, build in table.clone(_builds) do
				if build.state == STATE_SWAPPED then
					finishBuild(build)
				end
			end
		end
	end)
	_ready = true
end

function ShowFx.start()
	bindWall()
	_started = true
end

local function moveAll()
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Every frame (after StageFx, before Showtime): the swap hiding first, then every running effect,
-- and one BulkMoveTo for the plane, the trophies and the phones. Each part runs on its own guard,
-- and a part that fails takes its clones down (a failing build is finished in stepBuilds).
function ShowFx.onRender(_dt: number)
	if not (_ready and _started) then
		return
	end
	local now = os.clock()
	table.clear(_moveParts)
	table.clear(_moveCFrames)
	stepBuilds(now)
	local ok, err = pcall(stepWall, now)
	if not ok then
		guard("the wall", ok, err)
		_glitchStepAt = math.huge
		local wall = _wall
		if wall then
			wall.layer.Visible = false
		end
	end
	ok, err = pcall(stepScreens, now)
	if not ok then
		guard("the screens", ok, err)
		for index in table.clone(_screens) do
			pcall(stopScreens, index)
		end
	end
	ok, err = pcall(stepTrophies, now)
	if not ok then
		guard("the trophies", ok, err)
		for index in table.clone(_trophies) do
			pcall(destroyTrophy, index)
		end
	end
	ok, err = pcall(stepPhones, now)
	if not ok then
		guard("the phones", ok, err)
		pcall(ShowFx.phonesStop)
	end
	guard("the moves", pcall(moveAll))
end

return ShowFx
