--!strict
-- Main: server boot and the player lifecycle for HYPE DROP (architecture.md revision 2 A:254-298;
-- revision 3 A1 #7 and A3; revision 3.1 RB14 and F11).
-- Boot: the config loads, then the build checks run in order and the first failure stops the server
-- (the build itself is broken): the store name, the 10 remotes, every track's Good windows under half
-- a beat, the gear and venue templates (BaseParts, footprint), the A2 part flags on every template and
-- GearPreview part, every Assets.Sockets name, the Neon contract and the screens (PixelsPerStud,
-- Eq bars, the jumbotron labels), the pulse parts, the asset id format, the Content.Anims rows, the
-- 12 x 12 rival pixels, the Assets.Fx templates and Booth1..8, the venue grade tints, the top gear
-- cost, Showtime's Moments, Shots and FanMilestones rows (reports/c2 FD7), and the story's rows
-- (reports/c4: Cast portraits 12 x 12, every scene within a hold, every sfx step an Audio.Sfx key).
-- Revision 3 A3's three warnings (a rival rig, a crowd tier, an unpublished clip) only warn: the
-- game degrades to its stand-ins. So do Showtime's templates (Assets.ShowtimeOptional and the
-- arena's ShowLayer): one missing only warns, and its moment degrades. So do the story's props, its
-- rig actors' templates (missing, or without an Animator: cycle 5), and the setlists whose anthem
-- is still a stand-in. In Studio, lightFloor() warns on its first failing check.
-- StarterGui.ScreenOrientation is LandscapeSensor. Then ModeService.detect (the server's mode, before
-- any profile loads) -> PlayerData.init -> Analytics.init -> StageService.init -> SetService.init
-- (with the mode) -> RhythmService.init -> ProgressionService.init -> MonetizationService.init ->
-- StoryService.init -> ModeService.init, then PlayerAdded and PlayerRemoving (and every player
-- already present).
-- Join: leaderstats (IntValue Cheers, IntValue Venue, IntValue Tour), ModeService.onJoin (the title,
-- or the arena or story booth at once), CharacterAdded -> StageService.placeAtDeck, then the profile
-- in its own thread (joinData), each step through safeCall: PlayerData.load (failSession on a throw)
-- -> markReady -> MonetizationService.onJoin -> ProgressionService.onJoin ->
-- StageService.applyProfile -> RhythmService.onJoin -> StoryService.onJoin -> Analytics Spawn (only
-- for a profile created this session).
-- Leave: RateLimiter.clear -> RhythmService.clear -> ProgressionService.clear ->
-- MonetizationService.clear -> StoryService.clear -> ModeService.clear -> StageService.clear ->
-- PlayerData.release last.
-- In Studio play sessions only, ServerStorage.DevHooks (a BindableFunction no client can reach)
-- drives the drills and the play-test walkthrough; every op returns a short string. Its Showtime op
-- sets the player attribute DevShowtime for the client's moment director (reports/c2 FD2); Mode goes
-- to ModeService and Scene, LoopHold, Chapter, BossTest and StoryState to StoryService (reports/c4).

local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)

local Attr = Content.Attributes
local Stage = Balance.Stage

local EXPECTED_STORE_NAME = "HypeDropPlayer_v1" -- the launch store; never renamed (A:258)
local HALF_BEAT = 0.5 -- every Good window stays under half a beat (A:257)
local PIXEL_GRID = 12 -- rival portraits are 12 x 12 letters (A:265)
local ASSET_ID_PATTERN = "^rbxassetid://%d+$" -- rev 3 A3 #7
local EQ_BAR_PATTERN = "^Bar%d%d$" -- the equaliser bars among the ledpanels sockets
local MIN_BEATS_PER_LOOP = 1 -- rev 3 A3 #8
local MIN_GRADE_BRIGHTNESS = 0 -- VenueGrade never darkens the scene (A:285)
local CORNER_SIGNS = { -1, 1 }
local NO_OWNER = 0
local FIRST_VENUE = 1 -- the Garage, whose backdrop lights lightFloor checks
local OK = "ok"
local SCREEN_OWNER_BOOTH = "booth" -- Assets.ScreenGuis owners that are not gear ids
local SCREEN_OWNER_ARENA = "arena"
local PANEL_GUI = "PanelGui"
local JUMBO_GUI = "JumboGui"
local EQ_FRAME = "Eq"
local SAFE_FRAME = "Safe"
local HEADSHOT = "Headshot"
local JUMBO_TEXT_LABELS = { "DisplayName", "Combo" }
local DEV_HOOKS_NAME = "DevHooks"
local RAW_SEED_MODE = "raw" -- DevHooks Rejoin: store the seed verbatim (PlayerData SeedRaw)
local ANALYTICS_LOG = "Log"
local MAX_FIELD_OF_VIEW = 120 -- Camera.FieldOfView's upper limit (engine)
local SHOT_COORDINATES = 3 -- a Content.Shots eye or look: x offset, world y, world z
local DEV_SHOWTIME_SEPARATOR = "|" -- DevShowtime = "<moment id>|<version>|<n>"

-- Instance names the checks and lightFloor read.
local NAME = table.freeze({
	Remotes = "Remotes",
	Templates = "Templates",
	GearTemplates = "Gear",
	VenueTemplates = "Venues",
	AssetsFolder = "Assets",
	GearPreview = "GearPreview",
	Fx = "Fx",
	Rigs = "Rigs",
	Crowd = "Crowd",
	Map = "Map",
	Booths = "Booths",
	Arena = "Arena",
	BoothPrefix = "Booth",
	Gear = "Gear",
	Backdrop = "Backdrop",
	AnchorRoot = "AnchorRoot",
	FillAtt = "FillAtt",
	FrontFill = "FrontFill",
	VenueGrade = "VenueGrade",
	StageBloom = "StageBloom",
})

-- DevHooks ops (Studio only).
local OP = table.freeze({
	MathCheck = "MathCheck",
	LightFloor = "LightFloor",
	AssetAudit = "AssetAudit",
	Showcase = "Showcase",
	Analytics = "Analytics",
	Rejoin = "Rejoin",
	SaveNow = "SaveNow",
	Session = "Session",
	UpdateProbe = "UpdateProbe",
	Showtime = "Showtime",
	Mode = "Mode",
})
-- The versions DevHooks Showtime may ask for (none = the director chooses, "auto").
local SHOWTIME_VERSIONS: { [string]: boolean } = {
	[Content.Values.VersionLong] = true,
	[Content.Values.VersionShort] = true,
	[Content.Values.VersionRm] = true,
	[Content.Values.VersionCard] = true,
}
-- Showtime's templates and sockets: a missing one is a boot warning, never a failure.
local SHOWTIME_OPTIONAL: { [string]: boolean } = {}
for _, optionalName in Assets.ShowtimeOptional do
	SHOWTIME_OPTIONAL[optionalName] = true
end
local STORE_OPS: { [string]: boolean } =
	{ Seed = true, SeedRaw = true, SeedLock = true, FailNext = true, PeekStore = true }
local SET_OPS: { [string]: boolean } = { Track = true, FillCrowd = true }
local RHYTHM_OPS: { [string]: boolean } = { Window = true, AutoGroove = true, Snapshot = true }
local PROGRESSION_OPS: { [string]: boolean } =
	{ Cheers = true, Fans = true, Gear = true, Venue = true }
local MONETIZATION_OPS: { [string]: boolean } = { Receipt = true, PassGrant = true }
local STORY_OPS: { [string]: boolean } =
	{ Scene = true, LoopHold = true, Chapter = true, BossTest = true, StoryState = true }

-- Helpers -------------------------------------------------------------------------------------------------

local function child(parent: Instance?, name: string): Instance?
	return if parent then parent:FindFirstChild(name) else nil
end

local function templatesFolder(): Instance?
	return ServerStorage:FindFirstChild(NAME.Templates)
end

local function gearPreviewFolder(): Instance?
	return child(ReplicatedStorage:FindFirstChild(NAME.AssetsFolder), NAME.GearPreview)
end

local function mapFolder(): Instance?
	return workspace:FindFirstChild(NAME.Map)
end

local function boothsFolder(): Instance?
	return child(mapFolder(), NAME.Booths)
end

local function boothModel(index: number): Instance?
	return child(boothsFolder(), NAME.BoothPrefix .. index)
end

-- The arguments that exist (select counts the nils a table constructor would lose).
local function present(...: Instance?): { Instance }
	local found: { Instance } = {}
	for index = 1, select("#", ...) do
		local item = select(index, ...)
		if item then
			table.insert(found, item)
		end
	end
	return found
end

local function luma(colour: Color3): number
	local weights = Balance.LightFloor.LumaWeights
	return weights[1] * colour.R + weights[2] * colour.G + weights[3] * colour.B
end

local function countBaseParts(root: Instance): number
	local count = 0
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

-- A property read that some contexts may refuse; nil when it cannot be read.
local function readProperty(instance: Instance, property: string): any
	local ok, value = pcall(function(): any
		return (instance :: any)[property]
	end)
	return if ok then value else nil
end

-- The template's bounding box corners in its own pivot frame: (low, high).
local function footprint(model: Model): (Vector3, Vector3)
	local pivot = model:GetPivot()
	local box, size = model:GetBoundingBox()
	local half = size / 2
	local low = Vector3.new(math.huge, math.huge, math.huge)
	local high = -low
	for _, sx in CORNER_SIGNS do
		for _, sy in CORNER_SIGNS do
			for _, sz in CORNER_SIGNS do
				local corner = box * Vector3.new(sx * half.X, sy * half.Y, sz * half.Z)
				local point = pivot:PointToObjectSpace(corner)
				low = low:Min(point)
				high = high:Max(point)
			end
		end
	end
	return low, high
end

-- Build checks (each returns nil, or the first failure) ----------------------------------------------------

local function checkStoreName(): string?
	if Balance.Data.StoreName ~= EXPECTED_STORE_NAME then
		return "Balance.Data.StoreName must stay " .. EXPECTED_STORE_NAME
	end
	return nil
end

local function checkRemotes(): string?
	local folder = ReplicatedStorage:FindFirstChild(NAME.Remotes)
	for _, remoteName in Content.RemoteNames do
		local remote = child(folder, remoteName)
		if remote == nil or not remote:IsA("RemoteEvent") then
			return "ReplicatedStorage.Remotes." .. remoteName .. " is missing"
		end
	end
	return nil
end

local function checkTrackWindows(): string?
	local windows = Balance.Rhythm.Windows
	local easy = windows[Content.Values.DifficultyEasy]
	for _, row in Content.Tracks do
		local own = windows[row.difficulty]
		if easy == nil or own == nil then
			return "track " .. row.id .. " has an unknown difficulty " .. row.difficulty
		end
		local halfBeat = RhythmMath.period(row.bpm) * HALF_BEAT
		if not (easy.good < halfBeat and own.good < halfBeat) then
			return "track "
				.. row.id
				.. ": a Good window reaches half a beat at "
				.. row.bpm
				.. " BPM"
		end
	end
	return nil
end

-- rev 3 A3 #1 (gear).
local function checkGearTemplates(): string?
	local folder = child(templatesFolder(), NAME.GearTemplates)
	for _, row in Content.Gear do
		local template = child(folder, row.id)
		if template == nil or not template:IsA("Model") then
			return "ServerStorage.Templates.Gear." .. row.id .. " is missing"
		end
		local count = countBaseParts(template)
		if count > row.parts then
			return "Templates.Gear."
				.. row.id
				.. " has "
				.. count
				.. " BaseParts (at most "
				.. row.parts
				.. ")"
		end
	end
	return nil
end

-- rev 3 A3 #1 (venues) and #6.
local function checkVenueTemplates(): string?
	local folder = child(templatesFolder(), NAME.VenueTemplates)
	local audit = Balance.Audit
	for _, row in Content.Venues do
		local template = child(folder, row.id)
		if template == nil or not template:IsA("Model") then
			return "ServerStorage.Templates.Venues." .. row.id .. " is missing"
		end
		local count = countBaseParts(template)
		if count > audit.VenueMaxParts then
			return "Templates.Venues."
				.. row.id
				.. " has "
				.. count
				.. " BaseParts (at most "
				.. audit.VenueMaxParts
				.. ")"
		end
		local low, high = footprint(template)
		if
			low.X < -audit.VenueHalfWidth
			or high.X > audit.VenueHalfWidth
			or low.Y < audit.VenueMinY
			or high.Y > audit.VenueMaxY
			or low.Z < -audit.VenueHalfDepth
			or high.Z > audit.VenueHalfDepth
		then
			return string.format(
				"Templates.Venues.%s leaves its footprint: x %.2f..%.2f, y %.2f..%.2f, z %.2f..%.2f",
				row.id,
				low.X,
				high.X,
				low.Y,
				high.Y,
				low.Z,
				high.Z
			)
		end
	end
	return nil
end

-- rev 3 A3 #2: the A2 flags on every template and GearPreview part (the DJHeadphones Handle lives
-- in Assets.Accessories and is excepted by design).
local function partFlagFailure(part: BasePart): string?
	for property, expected in Assets.PartFlags do
		local value = readProperty(part, property)
		if value ~= nil and value ~= expected then
			return part:GetFullName() .. "." .. property .. " is " .. tostring(value)
		end
	end
	if part:IsA("MeshPart") then
		for property, expected in Assets.MeshPartFlags do
			local value = readProperty(part, property)
			if value ~= nil and value ~= expected then
				return part:GetFullName() .. "." .. property .. " is " .. tostring(value)
			end
		end
		for property, enumName in Assets.MeshPartEnums do
			local value = readProperty(part, property)
			if typeof(value) == "EnumItem" and (value :: EnumItem).Name ~= enumName then
				return part:GetFullName() .. "." .. property .. " is " .. tostring(value)
			end
		end
	end
	return nil
end

local function checkPartFlags(): string?
	for _, root in present(templatesFolder(), gearPreviewFolder()) do
		for _, descendant in root:GetDescendants() do
			if descendant:IsA("BasePart") then
				local failure = partFlagFailure(descendant)
				if failure then
					return failure
				end
			end
		end
	end
	return nil
end

-- rev 3 A3 #3 (rev 3.1 RB13 Sockets): each name under the template, and under the gear's preview
-- (Showtime's sockets only warn: showtimeNote).
local function checkSockets(): string?
	local gearFolder = child(templatesFolder(), NAME.GearTemplates)
	local venueFolder = child(templatesFolder(), NAME.VenueTemplates)
	for id, names in Assets.Sockets do
		local roots: { Instance } = {}
		local gearTemplate = child(gearFolder, id)
		local venueTemplate = child(venueFolder, id)
		if gearTemplate then
			local preview = child(gearPreviewFolder(), id)
			if preview == nil then
				return "ReplicatedStorage.Assets.GearPreview." .. id .. " is missing"
			end
			roots = { gearTemplate, preview }
		elseif venueTemplate then
			roots = { venueTemplate }
		else
			return "Assets.Sockets." .. id .. " names no template"
		end
		for _, root in roots do
			for _, socketName in names do
				if
					not SHOWTIME_OPTIONAL[socketName]
					and root:FindFirstChild(socketName, true) == nil
				then
					return root:GetFullName() .. " lacks socket " .. socketName
				end
			end
		end
	end
	return nil
end

-- rev 3 A3 #4: the Neon contract, everywhere a listed name appears.
local function checkNeon(): string?
	local neon: { [string]: boolean } = {}
	for _, partName in Assets.NeonParts do
		neon[partName] = true
	end
	for _, root in present(templatesFolder(), gearPreviewFolder(), mapFolder()) do
		for _, descendant in root:GetDescendants() do
			if
				neon[descendant.Name]
				and not (
					descendant.ClassName == "Part"
					and (descendant :: Part).Material == Enum.Material.Neon
				)
			then
				return descendant:GetFullName() .. " must be a Part with Material Neon"
			end
		end
	end
	return nil
end

local function equaliserBars(): { string }
	local bars: { string } = {}
	for _, socketName in Assets.Sockets.ledpanels or {} do
		if string.match(socketName, EQ_BAR_PATTERN) then
			table.insert(bars, socketName)
		end
	end
	return bars
end

-- rev 3 A3 #4 and rev 3.1 RB14: a screen is a Part with its SurfaceGui; PanelGui and JumboGui use
-- PixelsPerStud Audit.ScreenPixelsPerStud; PanelGui.Eq holds the bar Frames; JumboGui.Safe holds
-- Headshot (ImageLabel), DisplayName and Combo (TextLabels, TextScaled false).
local function screenFailure(screen: Instance, guiName: string): string?
	if screen.ClassName ~= "Part" then
		return screen:GetFullName() .. " is a " .. screen.ClassName .. ", not a Part"
	end
	local gui = screen:FindFirstChild(guiName)
	if gui == nil or not gui:IsA("SurfaceGui") then
		return screen:GetFullName() .. " has no SurfaceGui " .. guiName
	end
	if guiName ~= PANEL_GUI and guiName ~= JUMBO_GUI then
		return nil
	end
	if
		gui.SizingMode ~= Enum.SurfaceGuiSizingMode.PixelsPerStud
		or gui.PixelsPerStud ~= Balance.Audit.ScreenPixelsPerStud
	then
		return gui:GetFullName() .. " must use PixelsPerStud " .. Balance.Audit.ScreenPixelsPerStud
	end
	if guiName == PANEL_GUI then
		local eq = gui:FindFirstChild(EQ_FRAME)
		for _, barName in equaliserBars() do
			local bar = child(eq, barName)
			if bar == nil or not bar:IsA("Frame") then
				return gui:GetFullName() .. "." .. EQ_FRAME .. " lacks the Frame " .. barName
			end
		end
		return nil
	end
	local safe = gui:FindFirstChild(SAFE_FRAME)
	local headshot = child(safe, HEADSHOT)
	if headshot == nil or not headshot:IsA("ImageLabel") then
		return gui:GetFullName() .. "." .. SAFE_FRAME .. " lacks the ImageLabel " .. HEADSHOT
	end
	for _, labelName in JUMBO_TEXT_LABELS do
		local label = child(safe, labelName)
		if label == nil or not label:IsA("TextLabel") or label.TextScaled then
			return gui:GetFullName()
				.. "."
				.. SAFE_FRAME
				.. " needs the TextLabel "
				.. labelName
				.. " with TextScaled false"
		end
	end
	return nil
end

-- The instances each Assets.ScreenGuis owner's screens live under, or nil and a failure.
local function screenRoots(owner: string): ({ Instance }?, string?)
	if owner == SCREEN_OWNER_BOOTH then
		local roots: { Instance } = {}
		for index = 1, Stage.BoothCount do
			local booth = boothModel(index)
			if booth == nil then
				return nil, "Workspace.Map.Booths." .. NAME.BoothPrefix .. index .. " is missing"
			end
			table.insert(roots, booth)
		end
		return roots, nil
	elseif owner == SCREEN_OWNER_ARENA then
		local arena = child(mapFolder(), NAME.Arena)
		if arena == nil then
			return nil, "Workspace.Map.Arena is missing"
		end
		return { arena }, nil
	elseif Content.GearById[owner] then
		return present(
			child(child(templatesFolder(), NAME.GearTemplates), owner),
			child(gearPreviewFolder(), owner)
		),
			nil
	end
	return nil, "Assets.ScreenGuis names an unknown owner " .. owner
end

local function checkScreens(): string?
	for owner, screens in Assets.ScreenGuis do
		local roots, rootFailure = screenRoots(owner)
		if roots == nil then
			return rootFailure
		end
		for _, root in roots do
			for screenName, guiName in screens do
				local found = false
				for _, descendant in root:GetDescendants() do
					if descendant.Name == screenName then
						found = true
						local failure = screenFailure(descendant, guiName)
						if failure then
							return failure
						end
					end
				end
				if not found then
					return root:GetFullName() .. " has no screen " .. screenName
				end
			end
		end
	end
	return nil
end

-- rev 3 A3 #5: pulse parts are Neon with no SurfaceAppearance; a MeshPart one has TextureID ""
-- (BackGlow and SpotLampL/R are Parts, which have no TextureID: reports/11 line 107).
local function checkPulseParts(): string?
	local names: { [string]: boolean } = {}
	for _, partName in Assets.PulseParts do
		names[partName] = true
	end
	for _, venue in Content.Venues do
		for _, partName in venue.pulseParts do
			names[partName] = true
		end
	end
	for _, root in present(templatesFolder(), gearPreviewFolder()) do
		for _, descendant in root:GetDescendants() do
			if names[descendant.Name] then
				if
					not descendant:IsA("BasePart")
					or (descendant :: BasePart).Material ~= Enum.Material.Neon
				then
					return descendant:GetFullName() .. " (a pulse part) must be Neon"
				end
				if descendant:FindFirstChildOfClass("SurfaceAppearance") then
					return descendant:GetFullName()
						.. " (a pulse part) must have no SurfaceAppearance"
				end
				if descendant:IsA("MeshPart") and descendant.TextureID ~= "" then
					return descendant:GetFullName() .. ' (a pulse part) must have TextureID ""'
				end
			end
		end
	end
	return nil
end

-- rev 3 A3 #7.
local function checkAssetIds(): string?
	for _, group in { Assets.Animations, Assets.Images } do
		for key, id in group do
			if id ~= "" and string.match(id, ASSET_ID_PATTERN) == nil then
				return "Assets id " .. key .. ' is neither "" nor rbxassetid://<n>'
			end
		end
	end
	return nil
end

-- rev 3 A3 #8.
local function checkAnims(): string?
	for _, row in Content.Anims do
		if Assets.Animations[row.key] == nil then
			return "Content.Anims " .. row.key .. " has no Assets.Animations entry"
		end
		if not (row.beatsPerLoop >= MIN_BEATS_PER_LOOP) then
			return "Content.Anims "
				.. row.key
				.. " beatsPerLoop must be at least "
				.. MIN_BEATS_PER_LOOP
		end
	end
	return nil
end

-- A portrait of PIXEL_GRID rows of PIXEL_GRID letters, each a key of letters; nil, or the failure.
local function gridFailure(
	label: string,
	pixels: { string },
	letters: { [string]: string }
): string?
	if #pixels ~= PIXEL_GRID then
		return label .. " needs " .. PIXEL_GRID .. " pixel rows"
	end
	for rowIndex, line in pixels do
		if #line ~= PIXEL_GRID then
			return label .. " pixel row " .. rowIndex .. " needs " .. PIXEL_GRID .. " letters"
		end
		for column = 1, #line do
			local letter = string.sub(line, column, column)
			if letters[letter] == nil then
				return label .. " pixel row " .. rowIndex .. " uses unknown letter " .. letter
			end
		end
	end
	return nil
end

-- rev 3 A3 #9 (kept): the mandatory pixel fallback.
local function checkRivals(): string?
	for _, rival in Content.Rivals do
		local failure = gridFailure("rival " .. rival.id, rival.pixels, rival.letters)
		if failure then
			return failure
		end
	end
	return nil
end

local function checkFxAndBooths(): string?
	local fx = child(ReplicatedStorage:FindFirstChild(NAME.AssetsFolder), NAME.Fx)
	for _, fxName in Assets.Fx do
		if not SHOWTIME_OPTIONAL[fxName] and child(fx, fxName) == nil then
			return "ReplicatedStorage.Assets.Fx." .. fxName .. " is missing"
		end
	end
	for index = 1, Stage.BoothCount do
		local booth = boothModel(index)
		if booth == nil or not booth:IsA("Model") then
			return "Workspace.Map.Booths." .. NAME.BoothPrefix .. index .. " is missing"
		end
	end
	return nil
end

local function checkGradeTints(): string?
	for _, row in Content.Venues do
		local value = luma(Color3.fromHex(row.gradeTint))
		if value < Balance.LightFloor.MinTintLuma then
			return string.format(
				"venue %s gradeTint luma %.3f is under %.3f",
				row.id,
				value,
				Balance.LightFloor.MinTintLuma
			)
		end
	end
	return nil
end

local function checkGearCosts(): string?
	local lastCap = Content.Venues[#Content.Venues].levelCap
	for _, row in Content.Gear do
		if not (RhythmMath.gearCost(row, lastCap - 1) < Balance.Economy.CheersCap) then
			return "gear " .. row.id .. " costs more than Economy.CheersCap at its top level"
		end
	end
	return nil
end

-- Showtime's rows (reports/c2 FD7): moment seconds of 0 or more, shots with three coordinates and a
-- field of view the camera takes, milestones in rising whole Fans with a whole bonus and a title,
-- and a venue build style Showtime knows (Content.Values.VenueBuildPrint or VenueBuildShutter).
-- (Content checks the moment kinds and every crowd-mood and rival clip key when it loads.)
local function checkShowtimeRows(): string?
	for _, row in Content.Moments do
		if not (row.longSeconds >= 0 and row.shortSeconds >= 0) then
			return "Content.Moments "
				.. row.id
				.. " needs longSeconds and shortSeconds of 0 or more"
		end
	end
	for _, row in Content.Shots do
		if
			#row.eye ~= SHOT_COORDINATES
			or #row.look ~= SHOT_COORDINATES
			or not (row.fov > 0 and row.fov <= MAX_FIELD_OF_VIEW)
		then
			return "Content.Shots "
				.. row.id
				.. " needs a 3-number eye and look and a fov in 0..120"
		end
	end
	local lastFans = 0
	for index, row in Content.FanMilestones do
		if
			not (row.fans > lastFans and row.fans % 1 == 0)
			or not (row.pitBonus >= 0 and row.pitBonus % 1 == 0)
			or row.title == ""
		then
			return "Content.FanMilestones row "
				.. index
				.. " needs whole Fans above the row before, a whole pitBonus and a title"
		end
		lastFans = row.fans
	end
	local buildStyle = Balance.Showtime.VenueBuildStyle
	if
		buildStyle ~= Content.Values.VenueBuildPrint
		and buildStyle ~= Content.Values.VenueBuildShutter
	then
		return "Balance.Showtime.VenueBuildStyle must be "
			.. Content.Values.VenueBuildPrint
			.. " or "
			.. Content.Values.VenueBuildShutter
	end
	return nil
end

-- The story's rows (reports/c4/roblox-architect-story.md): every speaker's portrait 12 x 12 (its
-- rival's when it has none) and its looped portrait when it has one, every scene within a hold
-- (seconds <= Story.SceneHoldMaxSeconds - Story.SceneGraceSeconds), and every sfx step an Audio.Sfx
-- key. (Content checks the rest when it loads.)
local function checkStory(): string?
	for _, row in Content.Cast do
		if row.kind == Content.Values.CastSpeaker then
			local rival = Content.Rivals[row.rival]
			local failure: string? = nil
			if #row.pixels > 0 then
				failure = gridFailure("cast " .. row.id, row.pixels, row.letters)
			elseif rival then
				failure = gridFailure("cast " .. row.id .. " (rival)", rival.pixels, rival.letters)
			else
				failure = "cast " .. row.id .. " has no portrait"
			end
			if failure == nil and #row.loopedPixels > 0 then
				failure = gridFailure("cast " .. row.id .. " looped", row.loopedPixels, row.letters)
			end
			if failure then
				return failure
			end
		end
	end
	local story = Balance.Story
	for _, row in Content.Scenes do
		if row.seconds > story.SceneHoldMaxSeconds - story.SceneGraceSeconds then
			return "Content.Scenes " .. row.id .. " is longer than a scene hold allows"
		end
		for _, step in row.steps do
			if step.kind == Content.Values.StepSfx and Balance.Audio.Sfx[step.ref] == nil then
				return "Content.Scenes "
					.. row.id
					.. " sfx "
					.. step.ref
					.. " is not an Audio.Sfx key"
			end
		end
	end
	return nil
end

local CHECKS: { () -> string? } = {
	checkStoreName,
	checkRemotes,
	checkTrackWindows,
	checkGearTemplates,
	checkVenueTemplates,
	checkPartFlags,
	checkSockets,
	checkNeon,
	checkScreens,
	checkPulseParts,
	checkAssetIds,
	checkAnims,
	checkRivals,
	checkFxAndBooths,
	checkGradeTints,
	checkGearCosts,
	checkShowtimeRows,
	checkStory,
}

local function firstFailure(): string?
	for index, check in CHECKS do
		local ok, failure = pcall(check)
		if not ok then
			return "check " .. index .. " threw: " .. tostring(failure)
		end
		if failure then
			return failure
		end
	end
	return nil
end

-- Showtime's templates (reports/c2 FD6): the Assets.ShowtimeOptional Fx and screen sockets and the
-- arena's ShowLayer. Each missing one goes into a single note; the moment that needs it degrades.
local function showtimeNote(): string?
	local missing: { string } = {}
	local fx = child(ReplicatedStorage:FindFirstChild(NAME.AssetsFolder), NAME.Fx)
	for _, fxName in Assets.Fx do
		if SHOWTIME_OPTIONAL[fxName] and child(fx, fxName) == nil then
			table.insert(missing, "Assets.Fx." .. fxName)
		end
	end
	local gearFolder = child(templatesFolder(), NAME.GearTemplates)
	for id, names in Assets.Sockets do
		for _, root in present(child(gearFolder, id), child(gearPreviewFolder(), id)) do
			local lacking: { string } = {}
			for _, socketName in names do
				if
					SHOWTIME_OPTIONAL[socketName]
					and root:FindFirstChild(socketName, true) == nil
				then
					table.insert(lacking, socketName)
				end
			end
			if #lacking > 0 then
				table.insert(
					missing,
					root:GetFullName() .. " (" .. table.concat(lacking, ", ") .. ")"
				)
			end
		end
	end
	local arena = child(mapFolder(), NAME.Arena)
	for screenName, guiName in Assets.ScreenGuis[SCREEN_OWNER_ARENA] or {} do
		local screen = if arena then arena:FindFirstChild(screenName, true) else nil
		if child(child(screen, guiName), Assets.ShowLayer) == nil then
			table.insert(missing, guiName .. "." .. Assets.ShowLayer)
		end
	end
	if #missing == 0 then
		return nil
	end
	return "Showtime templates not built yet (their moments degrade): "
		.. table.concat(missing, ", ")
end

-- rev 3 A3 warnings 10-12, and Showtime's templates: the game plays on with its stand-ins.
local function assetWarnings(): { string }
	local notes: { string } = {}
	local assets = ReplicatedStorage:FindFirstChild(NAME.AssetsFolder)
	local rigs = child(assets, NAME.Rigs)
	for _, rival in Content.Rivals do
		if rival.rigKey ~= "" then
			local rig = child(rigs, rival.rigKey)
			if
				rig == nil
				or rig:FindFirstChildWhichIsA("AnimationController", true) == nil
				or rig:FindFirstChildWhichIsA("Animator", true) == nil
			then
				table.insert(
					notes,
					"rival "
						.. rival.id
						.. " has no animated Assets.Rigs."
						.. rival.rigKey
						.. "; its pixel portrait shows"
				)
			end
		end
	end
	local crowd = child(assets, NAME.Crowd)
	for _, variant in Assets.CrowdVariants do
		for _, prefix in { Assets.CrowdRigPrefix, Assets.CrowdPosePrefix } do
			if child(crowd, prefix .. variant) == nil then
				table.insert(
					notes,
					"Assets.Crowd."
						.. prefix
						.. variant
						.. " is missing; that crowd tier is skipped"
				)
			end
		end
	end
	local unpublished: { string } = {}
	for key, id in Assets.Animations do
		if id == "" then
			table.insert(unpublished, key)
		end
	end
	table.sort(unpublished)
	if #unpublished > 0 then
		table.insert(
			notes,
			"animation ids not published yet (their fallback motion plays): "
				.. table.concat(unpublished, ", ")
		)
	end
	local showtime = showtimeNote()
	if showtime then
		table.insert(notes, showtime)
	end
	-- The story (reports/c4): world-builder's props, the speakers' rig templates, stand-in anthems.
	local storyFolder = child(assets, Assets.StoryFolder)
	local missingProps: { string } = {}
	for _, propName in Assets.StoryProps do
		if child(storyFolder, propName) == nil then
			table.insert(missingProps, propName)
		end
	end
	if #missingProps > 0 then
		table.insert(
			notes,
			"story props not built yet (StoryCast skips them): Assets."
				.. Assets.StoryFolder
				.. "."
				.. table.concat(missingProps, ", ")
		)
	end
	for _, row in Content.Cast do
		if row.kind == Content.Values.CastSpeaker and row.actor.asset ~= "" then
			local template = child(child(assets, row.actor.folder), row.actor.asset)
			if template == nil then
				table.insert(
					notes,
					"cast "
						.. row.id
						.. " has no Assets."
						.. row.actor.folder
						.. "."
						.. row.actor.asset
						.. "; it speaks as a portrait only"
				)
			elseif template:FindFirstChildWhichIsA("Animator", true) == nil then
				-- cycle 5: StoryCast animates a speaker only through its template's Animator
				table.insert(
					notes,
					"cast "
						.. row.id
						.. " template Assets."
						.. row.actor.folder
						.. "."
						.. row.actor.asset
						.. " has no Animator; it stands unanimated"
				)
			end
		end
	end
	local standIns: { string } = {}
	for _, row in Content.Setlists do
		if row.standIn then
			table.insert(
				standIns,
				row.id .. " (" .. row.anthem .. " plays " .. row.anthemKey .. ")"
			)
		end
	end
	if #standIns > 0 then
		table.insert(notes, "story anthems still on stand-ins: " .. table.concat(standIns, ", "))
	end
	return notes
end

-- lightFloor (A:281-289): "ok", or the first check the dark scene fails --------------------------------

local function lightFloor(): string
	local floor = Balance.LightFloor
	if Lighting.Brightness < floor.MinBrightness then
		return string.format(
			"Lighting.Brightness %.2f < %.2f",
			Lighting.Brightness,
			floor.MinBrightness
		)
	end
	local ambient = luma(Lighting.Ambient)
	if ambient < floor.MinAmbientLuma then
		return string.format("Lighting.Ambient luma %.3f < %.3f", ambient, floor.MinAmbientLuma)
	end
	local outdoor = luma(Lighting.OutdoorAmbient)
	if outdoor < floor.MinOutdoorLuma then
		return string.format(
			"Lighting.OutdoorAmbient luma %.3f < %.3f",
			outdoor,
			floor.MinOutdoorLuma
		)
	end
	local exposure = Lighting.ExposureCompensation
	if exposure < floor.MinExposure or exposure > floor.MaxExposure then
		return string.format(
			"Lighting.ExposureCompensation %.2f is outside %.2f..%.2f",
			exposure,
			floor.MinExposure,
			floor.MaxExposure
		)
	end
	local grade = Lighting:FindFirstChild(NAME.VenueGrade)
	if grade == nil or not grade:IsA("ColorCorrectionEffect") then
		return "Lighting." .. NAME.VenueGrade .. " is missing"
	end
	if grade.Brightness < MIN_GRADE_BRIGHTNESS or grade.Contrast > floor.MaxGradeContrast then
		return string.format(
			"VenueGrade Brightness %.2f / Contrast %.2f (Contrast at most %.2f)",
			grade.Brightness,
			grade.Contrast,
			floor.MaxGradeContrast
		)
	end
	local bloom = Lighting:FindFirstChild(NAME.StageBloom)
	if bloom == nil or not bloom:IsA("BloomEffect") then
		return "Lighting." .. NAME.StageBloom .. " is missing"
	end
	if bloom.Threshold < floor.MinBloomThreshold then
		return string.format(
			"StageBloom.Threshold %.2f < %.2f",
			bloom.Threshold,
			floor.MinBloomThreshold
		)
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere and atmosphere.Density > floor.MaxAtmosphereDensity then
		return string.format(
			"Atmosphere.Density %.2f > %.2f",
			atmosphere.Density,
			floor.MaxAtmosphereDensity
		)
	end
	local garageId = Content.Venues[FIRST_VENUE].id
	for index = 1, Stage.BoothCount do
		local booth = boothModel(index)
		local fill = child(child(child(booth, NAME.AnchorRoot), NAME.FillAtt), NAME.FrontFill)
		if
			fill == nil
			or not fill:IsA("SpotLight")
			or not fill.Enabled
			or fill.Brightness < floor.MinFillBrightness
		then
			return NAME.BoothPrefix
				.. index
				.. " FrontFill must be on at Brightness "
				.. floor.MinFillBrightness
				.. " or more"
		end
		local backdrop = child(booth, NAME.Backdrop)
		if backdrop and backdrop:GetAttribute(Attr.VenueId) == garageId then
			for _, descendant in backdrop:GetDescendants() do
				if descendant:IsA("Light") and not descendant.Enabled then
					return descendant:GetFullName() .. " (a Garage backdrop light) must be Enabled"
				end
			end
		end
	end
	return OK
end

-- DevHooks AssetAudit (rev 3 A1 #7): the first line is "ok" or the first failing build check; the
-- second a JSON of counts (Workspace.Map BaseParts, MeshParts and enabled lights, gear models, owned
-- booths) and the warnings.
local function assetAudit(): string
	local failure = firstFailure()
	local mapParts = 0
	local meshParts = 0
	local lightsOn = 0
	local map = mapFolder()
	if map then
		for _, descendant in map:GetDescendants() do
			if descendant:IsA("BasePart") then
				mapParts += 1
				if descendant:IsA("MeshPart") then
					meshParts += 1
				end
			elseif descendant:IsA("Light") and descendant.Enabled then
				lightsOn += 1
			end
		end
	end
	local gearModels = 0
	local ownedBooths = 0
	for index = 1, Stage.BoothCount do
		local booth = boothModel(index)
		local gear = child(booth, NAME.Gear)
		if gear then
			gearModels += #gear:GetChildren()
		end
		if booth and booth:GetAttribute(Attr.OwnerUserId) ~= NO_OWNER then
			ownedBooths += 1
		end
	end
	local counts = HttpService:JSONEncode({
		mapBaseParts = mapParts,
		mapMeshParts = meshParts,
		mapLightsEnabled = lightsOn,
		gearModels = gearModels,
		ownedBooths = ownedBooths,
		warnings = assetWarnings(),
	})
	return (failure or OK) .. "\n" .. counts
end

-- Boot ---------------------------------------------------------------------------------------------------

local bootFailure = firstFailure()
if bootFailure then
	error("Main: " .. bootFailure)
end
for _, note in assetWarnings() do
	warn("Main: " .. note)
end
if RunService:IsStudio() then
	local floorResult = lightFloor()
	if floorResult ~= OK then
		warn("Main: lightFloor: " .. floorResult)
	end
end
StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor

-- The services load only after the checks: a broken build stops before anything binds.
local Analytics = require(script.Parent.Services.Analytics)
local ModeService = require(script.Parent.Services.ModeService)
local MonetizationService = require(script.Parent.Services.MonetizationService)
local PlayerData = require(script.Parent.Services.PlayerData)
local ProgressionService = require(script.Parent.Services.ProgressionService)
local RateLimiter = require(script.Parent.Services.RateLimiter)
local RhythmService = require(script.Parent.Services.RhythmService)
local SetService = require(script.Parent.Services.SetService)
local StageService = require(script.Parent.Services.StageService)
local StoryService = require(script.Parent.Services.StoryService)

ModeService.detect() -- Arena or Story (ServerMode), before any profile loads
PlayerData.init() -- the schema check, the store mode, BindToClose and the autosave
Analytics.init() -- the minute flush and the flush on leave
StageService.init() -- the booths and templates; every booth empty
SetService.init(ModeService.mode()) -- the arena's opener, or the story's menu; the beat clock
RhythmService.init() -- Rhythm_TapBatch
ProgressionService.init() -- Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use
MonetizationService.init() -- the ONLY ProcessReceipt, the pass signal and the prices
StoryService.init() -- Story_Begin, Story_SceneDone, the judge and story clock hooks
ModeService.init() -- Mode_Choose and TeleportInitFailed

-- Lifecycle ------------------------------------------------------------------------------------------------

local _joined: { [Player]: boolean } = {}
local _joinToken: { [Player]: number } = {} -- bumped by every join; an older joinData stops
local _characterAdded: { [Player]: RBXScriptConnection } = {}

local function safeCall(label: string, callback: (Player) -> ...any, player: Player)
	local ok, err = pcall(callback, player)
	if not ok then
		warn("Main: " .. label .. " failed for " .. player.Name .. ": " .. tostring(err))
	end
end

local function ensureLeaderstats(player: Player)
	if player:FindFirstChild(Attr.LeaderstatsFolder) then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = Attr.LeaderstatsFolder
	for _, statName in { Attr.LeaderCheers, Attr.LeaderVenue, Attr.LeaderTour } do
		local stat = Instance.new("IntValue")
		stat.Name = statName
		stat.Value = 0
		stat.Parent = folder
	end
	folder.Parent = player
end

local function isCurrentJoin(player: Player, token: number): boolean
	return player.Parent == Players and _joinToken[player] == token
end

-- The profile, in its own thread: load (in pcall, the last guard; load resolves its own errors), one
-- Heartbeat, markReady, then the passes, progression, the booth, the rhythm state and the story.
local function joinData(player: Player, token: number)
	local loadOk, loadResult = pcall(PlayerData.load, player)
	local outcome = if loadOk then loadResult else PlayerData.Outcomes.Failed
	if not loadOk then
		warn("Main: PlayerData.load failed for " .. player.Name .. ": " .. tostring(loadResult))
		safeCall("PlayerData.failSession", PlayerData.failSession, player)
	end
	if outcome == PlayerData.Outcomes.Left or not isCurrentJoin(player, token) then
		return -- load has already cleared its lock
	end
	RunService.Heartbeat:Wait()
	if not isCurrentJoin(player, token) then
		return
	end
	safeCall("PlayerData.markReady", PlayerData.markReady, player)
	safeCall("MonetizationService.onJoin", MonetizationService.onJoin, player)
	if not isCurrentJoin(player, token) then
		return
	end
	safeCall("ProgressionService.onJoin", ProgressionService.onJoin, player)
	safeCall("StageService.applyProfile", StageService.applyProfile, player)
	safeCall("RhythmService.onJoin", RhythmService.onJoin, player)
	safeCall("StoryService.onJoin", StoryService.onJoin, player)
	if outcome == PlayerData.Outcomes.New then
		Analytics.onboarding(player, Analytics.Steps.Spawn) -- a profile created this session
	end
end

local function join(player: Player)
	local token = (_joinToken[player] or 0) + 1
	_joinToken[player] = token
	ensureLeaderstats(player)
	safeCall("ModeService.onJoin", ModeService.onJoin, player)
	task.spawn(joinData, player, token)
end

-- Every service's clear, then the release last: in its own thread (a slow save never holds up the
-- booth for the next player), or inline when awaited (DevHooks Rejoin).
local function leave(player: Player, awaitRelease: boolean)
	RateLimiter.clear(player)
	safeCall("RhythmService.clear", RhythmService.clear, player)
	safeCall("ProgressionService.clear", ProgressionService.clear, player)
	safeCall("MonetizationService.clear", MonetizationService.clear, player)
	safeCall("StoryService.clear", StoryService.clear, player)
	safeCall("ModeService.clear", ModeService.clear, player)
	safeCall("StageService.clear", StageService.clear, player)
	if awaitRelease then
		safeCall("PlayerData.release", PlayerData.release, player)
	else
		task.spawn(safeCall, "PlayerData.release", PlayerData.release, player)
	end
end

local function placeCharacter(player: Player)
	local character = player.Character
	if character then
		StageService.placeAtDeck(player, character)
	end
end

-- PlayerAdded fires before CharacterAdded; a character that already exists is placed at once.
local function onPlayerAdded(player: Player)
	if _joined[player] or player.Parent ~= Players then
		return -- already joined, or left before this ran (nothing would drop its connection)
	end
	_joined[player] = true
	_characterAdded[player] = player.CharacterAdded:Connect(function(character: Model)
		StageService.placeAtDeck(player, character)
	end)
	join(player)
	placeCharacter(player)
end

local function onPlayerRemoving(player: Player)
	_joined[player] = nil
	_joinToken[player] = nil
	local characterAdded = _characterAdded[player]
	if characterAdded then
		characterAdded:Disconnect()
		_characterAdded[player] = nil
	end
	leave(player, false)
end

-- DevHooks (Studio only) ------------------------------------------------------------------------------------
-- It never exists in Edit or on a live server, and no client can reach a BindableFunction. Rejoin holds
-- _devBusy for its whole run, so two Rejoins never interleave on one player.

local _devBusy: { [Player]: boolean } = {}

local function findPlayer(playerName: unknown): Player?
	if type(playerName) ~= "string" then
		return nil
	end
	local found = Players:FindFirstChild(playerName)
	if found and found:IsA("Player") then
		return found
	end
	return nil
end

-- A dev call into a service; an error comes back as a string, never a throw.
local function callDev(label: string, body: () -> string): string
	local ok, result = pcall(body)
	if not ok then
		return "error: " .. label .. ": " .. tostring(result)
	end
	return result
end

-- A simulated rejoin: leave (awaiting the release), seed the stored profile (Seed merges; mode "raw"
-- stores it verbatim with SeedRaw), then join again and place the current character.
local function devRejoin(player: Player, seedJson: unknown, mode: unknown): string
	leave(player, true)
	if player.Parent ~= Players then
		return "left"
	end
	local seedResult: string? = nil
	if seedJson ~= nil then
		local seedOp = if mode == RAW_SEED_MODE then "SeedRaw" else "Seed"
		local seeded, result = pcall(PlayerData.dev, seedOp, player.UserId, seedJson)
		seedResult = if seeded then result else "error: " .. tostring(result)
	end
	join(player)
	placeCharacter(player)
	if seedResult ~= nil and seedResult ~= "seeded" and seedResult ~= "seeded raw" then
		return "started (seed " .. seedResult .. ")"
	end
	return "started"
end

local _devShowtimeCount = 0 -- DevShowtime's <n>: every request changes the attribute

-- Showtime(name, momentId, version?): DevShowtime = "<id>|<version or auto>|<n>" for the client's
-- moment director, which reads it only in Studio; a cutscene also gets the long Gap it plays in
-- (SetService.requestShowtimeGap). version is long, short, rm or card; none lets the director choose.
local function devShowtime(player: Player, momentId: unknown, version: unknown): string
	if type(momentId) ~= "string" then
		return "bad arguments"
	end
	if version ~= nil and not (type(version) == "string" and SHOWTIME_VERSIONS[version]) then
		return "bad arguments"
	end
	local moment = Content.MomentById[momentId]
	if moment == nil then
		return "no moment"
	end
	_devShowtimeCount += 1
	local versionName = if type(version) == "string" then version else Content.Values.VersionAuto
	player:SetAttribute(
		Attr.DevShowtime,
		table.concat(
			{ moment.id, versionName, tostring(_devShowtimeCount) },
			DEV_SHOWTIME_SEPARATOR
		)
	)
	if moment.kind == Content.Values.MomentCutscene then
		SetService.requestShowtimeGap()
	end
	return OK .. " " .. moment.id
end

local function onDevInvoke(op: unknown, first: unknown, second: unknown, third: unknown): string
	if type(op) ~= "string" then
		return "unknown op"
	end
	if op == OP.MathCheck then
		return callDev(op, function(): string
			local passed, failure = RhythmMath.selfTest()
			return failure or (OK .. " " .. passed)
		end)
	elseif op == OP.LightFloor then
		return callDev(op, lightFloor)
	elseif op == OP.AssetAudit then
		return callDev(op, assetAudit)
	elseif op == OP.Showcase then
		return callDev(op, function(): string
			return StageService.dev(op, first)
		end)
	elseif SET_OPS[op] then
		return callDev(op, function(): string
			return SetService.dev(op, first)
		end)
	elseif op == OP.Analytics then
		return callDev(op, function(): string
			return Analytics.dev(ANALYTICS_LOG, first) -- the newest lines of the Studio log
		end)
	elseif STORE_OPS[op] then
		return callDev(op, function(): string
			return PlayerData.dev(op, first, second) -- (userId, json | age) or (n)
		end)
	end
	local isPlayerOp = RHYTHM_OPS[op]
		or PROGRESSION_OPS[op]
		or MONETIZATION_OPS[op]
		or op == OP.Rejoin
		or op == OP.SaveNow
		or op == OP.Session
		or op == OP.UpdateProbe
		or op == OP.Showtime
		or op == OP.Mode
		or STORY_OPS[op]
	if not isPlayerOp then
		return "unknown op"
	end
	local target = findPlayer(first)
	if target == nil then
		return "no player"
	end
	if RHYTHM_OPS[op] then
		return callDev(op, function(): string
			return RhythmService.dev(op, target, second)
		end)
	elseif PROGRESSION_OPS[op] then
		return callDev(op, function(): string
			return ProgressionService.dev(op, target, second, third)
		end)
	elseif MONETIZATION_OPS[op] then
		return callDev(op, function(): string
			return MonetizationService.dev(op, target, second, third)
		end)
	elseif op == OP.Showtime then
		return callDev(op, function(): string
			return devShowtime(target, second, third)
		end)
	elseif op == OP.Mode then
		return callDev(op, function(): string
			return ModeService.dev(op, target, second, third) -- (name, "Story" | "Arena", chapter?)
		end)
	elseif STORY_OPS[op] then
		return callDev(op, function(): string
			return StoryService.dev(op, target, second, third)
		end)
	elseif op == OP.Rejoin then
		if
			_devBusy[target]
			or target:GetAttribute(Attr.DataState) == Content.Values.DataLoading
		then
			return "busy"
		end
		_devBusy[target] = true
		local result = callDev(op, function(): string
			return devRejoin(target, second, third)
		end)
		_devBusy[target] = nil
		return result
	elseif op == OP.UpdateProbe then
		return callDev(op, function(): string
			return PlayerData.dev(op, target, second)
		end)
	end
	return callDev(op, function(): string
		return PlayerData.dev(op, target, nil) -- SaveNow, Session
	end)
end

if RunService:IsStudio() then
	local stale = ServerStorage:FindFirstChild(DEV_HOOKS_NAME)
	if stale then
		stale:Destroy()
	end
	local devHooks = Instance.new("BindableFunction")
	devHooks.Name = DEV_HOOKS_NAME
	devHooks.OnInvoke = onDevInvoke
	devHooks.Parent = ServerStorage
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
