--!strict
-- GrowerBeds: the fair growers' giants in the free Prize beds (architecture-v2-drop4-1 B3, Scripts
-- Detail). Each Content.FairFolk row with a bed keeps a client-local giant in it while no player
-- holds that bed (its OwnerUserId is 0, and it is not this player's own: Bed k is Patch k's) and
-- the season has planted it. The giant is a copy of Assets.PumpkinPreview set up as SeasonService
-- builds a player's Prize: no stem rosette, the season row's prizePalette in SmoothPlastic, the
-- plain face, or in Halloween week its grower's own lantern face (S4: the row's face, a copy of
-- its Assets.LanternFaces piece in the plain face's place, as SeasonService wears a Prize's; the
-- Jack face in Neon, Content.MutationById.jack.faceHex, without one; a face that changes rebuilds
-- the giant, as SeasonService rebuilds a Prize), scaled to SeasonCalendar.prizeDiameter over
-- Visual.TemplateDiameterStuds, pivoted by
-- PumpkinLook.slotPivot, with the template's own collision. Its weight is FolkRules.growerLbs: the
-- players' own tend rules on the row's schedule, never a purchase. An Assets.Ui.GrowerSign overlay
-- covers the bed's sign one ZOffset over the server's SignGui: the grower's name (Text.
-- PrizeBedOwner), "Fair grower" and the server's own tend-days wording, the final weight after the
-- finale. A bed that is taken hides its overlay at once and shrinks its giant out (leave) with a
-- DirtPuff; a freed or newly planted bed pops one in. At a grower's scheduled tend a shown giant
-- within Folk.TendFxStuds of the camera splashes (WaterSplash at its rim toward the bed's
-- TendAnchor, report 155 #20; a re-scale pop; the Water take at TEND_ROLL_OFF_STUDS), and the
-- onTend handlers hear of it (FairFolk's tend gesture). Nothing here
-- reaches the server: StandingsService, StageService and ContestService never see a giant, so the
-- boards stay players only.
-- After a season's end the latest opened season's giants stay on show at their final weights, as
-- players' Prizes do, until a newer season opens (review 147 #5). The overlay rides in the giant's
-- model but is adorned to the bed's BedSign, which never scales, so after every ScaleTo its
-- PixelsPerStud goes back to the template's own (review 147 #1).
-- Hooks: Giants (the giants shown) on Workspace.ClientFx.Growers; on each Grower_<id> FolkId,
-- BedIndex, Lbs, TendDays, Medal (a PrizeMedals tier, 0 = none) and Face (as SeasonService writes a
-- Prize's: a LanternFaces index, 0 for the plain or the Jack face).
-- Drop 5 (report 217 F1; handoff 228b section 5; report 231c): the overlay's StoryLabel carries the
-- grower's routine (its FairFolk row's story, a Copy key) while ReplicatedStorage FairOpen is
-- true, and is empty and hidden otherwise, so a build published before the live switch keeps
-- today's sign.
-- Drop 5.2 (report 260 F1): a lantern face built on the body's surface (its FaceFit attribute
-- "Surface", the world-builder's) keeps the template frame it was authored in, which the giant's
-- pivot carries to its bed, and the plain face stays under it as FaceFill in the body's colour, as
-- SeasonService wears a Prize's; an older union takes the plain face's place, as before.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FolkRules = require(ReplicatedStorage.Shared.FolkRules)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type FolkPerson = Content.FolkPerson
type Season = Content.Season

-- A Prize bed (tag PrizeBed): its pieces and whether a player holds it now.
export type Bed = {
	index: number,
	model: Model,
	soil: BasePart,
	anchor: BasePart,
	sign: BasePart?,
	taken: boolean,
}

-- A scale change in flight: from, through peak (a swell) when set, to; then done.
type ScaleMotion = {
	from: number,
	peak: number?,
	to: number,
	startAt: number,
	seconds: number,
	style: Enum.EasingStyle,
	direction: Enum.EasingDirection,
	done: (() -> ())?,
}

type Giant = {
	person: FolkPerson,
	name: string,
	bed: Bed,
	model: Model?,
	face: BasePart?,
	sign: SurfaceGui?,
	ownerLabel: TextLabel?,
	daysLabel: TextLabel?,
	seasonId: number, -- the season row the model was painted for
	shown: boolean, -- standing in the bed (or popping in)
	leaving: boolean, -- shrinking out
	scale: number, -- the scale it stands at now
	motion: ScaleMotion?,
	lanternIndex: number, -- its grower's Content.LanternFaces index (S4), 0 without one
	faceIndex: number, -- the face it wears: a LanternFaces index, FACE_JACK or FACE_NONE
	lastTendAt: number, -- the last tend shown (season clock)
}

local Folk = Balance.Folk
local Motion = Balance.Motion
local Attr = Content.Attributes
local Text = Content.Text
local States = SeasonCalendar.States

local ASSETS, ASSETS_UI = "Assets", "Ui"
local TEMPLATE = "PumpkinPreview" -- the Podium's template, as players' Prizes use the server's
local SIGN_TEMPLATE = "GrowerSign"
local MODEL_FORMAT = "Grower_%s"
local SIGN_NAME = "Sign" -- the walkthrough reads Grower_<id>.Sign.Panel
local PANEL, OWNER_LABEL, GROWER_MARK, DAYS_LABEL = "Panel", "OwnerLabel", "GrowerMark", "DaysLabel"
local STORY_LABEL = "StoryLabel" -- Drop 5 (217 F1): the grower's routine, with the fair's games
local SOIL, TEND_ANCHOR, BED_SIGN = "Soil", "TendAnchor", "BedSign"
local BODY, RIBS, FACE, ROSETTE, WEIGHT_TAG = "Body", "Ribs", "Face", "Rosette", "WeightTag"
local COPY_GROWER_MARK = "PlateGrowerMark" -- "Fair grower"
local HALLOWEEN = "halloween" -- the Content.Seasons dressing window of Halloween week
local JACK_LOOK = "jack" -- the Jack face's colour comes from this look's faceHex (SeasonService's)
local LANTERN_FACES = "LanternFaces" -- Assets.LanternFaces: the six faces' copies (S4)
local FACE_NONE = 0 -- the plain face (the Face hook without a lantern face)
local FACE_JACK = -1 -- the Jack face in Neon, for a grower without a lantern face
local FACE_FILL = "FaceFill" -- Drop 5.2 (F1): the plain face kept under a surface lantern
local FACE_FIT_SURFACE = "Surface" -- Drop 5.2 (F1): the FaceFit of a lantern on the surface
local MIN_SCALE = 0.05 -- a giant shrinks to this scale before it parks, and pops in from it
local SCALE_EPSILON = 1e-4 -- a smaller change of scale is not worth a ScaleTo
local TEND_ROLL_OFF_STUDS = 40 -- B3: the Water take at roll-off 40
local FRESH_TEND_SECONDS = 3 -- only a tend this recent splashes (a dev clock jump stays quiet)

local GrowerBeds = {}

local _folder: Folder? = nil
local _template: Model? = nil
local _signTemplate: SurfaceGui? = nil
local _faces: Instance? = nil -- Assets.LanternFaces (S4); without it each giant wears the Jack face
local _jackColor = Color3.new()
local _giants: { Giant } = {}
local _byId: { [string]: Giant } = {}
local _moving: { Giant } = {} -- giants with a scale motion, stepped every frame
local _tendHandlers: { (string) -> () } = {}
local _started = false -- the first pass places the giants without a pop or a splash
local _handlerWarned = false
local _storyOpen = false -- Drop 5: FairOpen as the stories were last written

-- Pieces ---------------------------------------------------------------------------------------

local function paint(target: Instance?, color: Color3, material: Enum.Material)
	if target == nil then
		return
	end
	local list = target:GetDescendants()
	table.insert(list, target)
	for _, item in list do
		if item:IsA("BasePart") then
			if item:IsA("UnionOperation") then
				item.UsePartColor = true
			end
			item.Color = color
			item.Material = material
		end
	end
end

-- The Assets.LanternFaces piece of a Content.LanternFaces index, or nil (no row or no copy).
local function lanternPiece(index: number): BasePart?
	local row = Content.LanternFaces[index]
	local folder = _faces
	local found = if row and folder then folder:FindFirstChild(row.templateName) else nil
	return if found and found:IsA("BasePart") then found else nil
end

-- The face a giant wears at t, as SeasonService's faceAt: in its season's Halloween dressing its
-- grower's own lantern face (S4), the Jack face without one, else the plain face.
local function faceFor(giant: Giant, row: Season, t: number): number
	if not SeasonCalendar.dressingOn(row, HALLOWEEN, t) then
		return FACE_NONE
	end
	local index = giant.lanternIndex
	return if index >= 1 and lanternPiece(index) ~= nil then index else FACE_JACK
end

local function scaleFor(lbs: number): number
	return SeasonCalendar.prizeDiameter(lbs) / Balance.Visual.TemplateDiameterStuds
end

-- The sign's tend-days line in the server's own words (SeasonService's daysLine).
local function daysLine(tendDays: number, medal: number): string
	local medalRow = Content.PrizeMedals[medal]
	if medalRow and tendDays == 1 then
		return string.format(Text.PrizeBedDayMedal, medalRow.displayName)
	elseif medalRow then
		return string.format(
			Text.PrizeBedDaysMedal,
			ClientState.formatWhole(tendDays),
			medalRow.displayName
		)
	elseif tendDays == 1 then
		return Text.PrizeBedDay
	end
	return string.format(Text.PrizeBedDays, ClientState.formatWhole(tendDays))
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

-- Drop 5 (217 F1): the grower's routine on its overlay while the fair's games are open.
local function writeStory(giant: Giant)
	local sign = giant.sign
	local panel = if sign then sign:FindFirstChild(PANEL) else nil
	local story: TextLabel? = ClientState.find(panel, STORY_LABEL, "TextLabel")
	if story == nil then
		return
	end
	local key = giant.person.story
	local text = if _storyOpen and key then ClientState.copy(key) else ""
	setText(story, text)
	if story.Visible ~= (text ~= "") then
		story.Visible = text ~= ""
	end
end

-- A giant's model and overlay for its season row, wearing face (faceFor), standing on its soil,
-- parked (Parent nil) until it shows.
local function build(giant: Giant, row: Season, face: number)
	local old = giant.model
	if old then
		old:Destroy()
	end
	giant.shown = false
	giant.leaving = false
	giant.motion = nil
	local template = _template :: Model
	local model = template:Clone()
	model.Name = string.format(MODEL_FORMAT, giant.person.id)
	model:PivotTo(PumpkinLook.slotPivot(giant.bed.soil, giant.bed.anchor))
	local body = model:FindFirstChild(BODY)
	local tag = if body then body:FindFirstChild(WEIGHT_TAG) else nil
	if tag then
		tag:Destroy()
	end
	local rosette = model:FindFirstChild(ROSETTE)
	if rosette then
		rosette:Destroy()
	end
	paint(body, Color3.fromHex(row.prizePalette.body), Enum.Material.SmoothPlastic)
	paint(
		model:FindFirstChild(RIBS),
		Color3.fromHex(row.prizePalette.ribs),
		Enum.Material.SmoothPlastic
	)
	-- S4: a lantern face takes the plain face's place, as SeasonService's buildPrize wears one (the
	-- model still stands at scale 1, so the copy takes the plain face's own CFrame)
	-- Drop 5.2 (report 260 F1): a lantern built on the body's surface (FaceFit "Surface") keeps the
	-- template frame it was authored in, which the giant's pivot carries to the bed (it is pivoted,
	-- not yet scaled), and the plain face stays under it as FaceFill in the body's colour, as
	-- buildPrize does: no cell floats off, none sinks in, no pit opens. An older union swaps as
	-- before.
	local plain = model:FindFirstChild(FACE)
	local lantern = if face >= 1 then lanternPiece(face) else nil
	if lantern and plain and plain:IsA("BasePart") then
		local worn = lantern:Clone()
		if lantern:GetAttribute(Attr.FaceFit) == FACE_FIT_SURFACE then
			worn.CFrame = model:GetPivot() * lantern.CFrame
			plain.Name = FACE_FILL
			paint(plain, Color3.fromHex(row.prizePalette.body), Enum.Material.SmoothPlastic)
		else
			worn.CFrame = plain.CFrame
			plain:Destroy()
		end
		worn.Name = FACE
		worn.Parent = model
		giant.face = worn
	else
		giant.face = if plain and plain:IsA("BasePart") then plain else nil
		if face == FACE_JACK then
			paint(giant.face, _jackColor, Enum.Material.Neon)
		else
			paint(giant.face, Color3.fromHex(row.prizePalette.body), Enum.Material.SmoothPlastic)
		end
	end
	giant.faceIndex = face
	giant.model = model
	giant.seasonId = row.id
	ClientState.setHook(model, Attr.Face, if face >= 1 then face else FACE_NONE)
	local sign = (_signTemplate :: SurfaceGui):Clone()
	sign.Name = SIGN_NAME
	sign.Adornee = giant.bed.sign
	sign.Enabled = true
	local panel = sign:FindFirstChild(PANEL)
	giant.ownerLabel = ClientState.find(panel, OWNER_LABEL, "TextLabel")
	giant.daysLabel = ClientState.find(panel, DAYS_LABEL, "TextLabel")
	setText(ClientState.find(panel, GROWER_MARK, "TextLabel"), ClientState.copy(COPY_GROWER_MARK))
	setText(giant.ownerLabel, string.format(Text.PrizeBedOwner, giant.name))
	sign.Parent = model
	giant.sign = sign
	writeStory(giant)
	ClientState.setHook(model, Attr.FolkId, giant.person.id)
	ClientState.setHook(model, Attr.BedIndex, giant.bed.index)
	giant.scale = 1
end

-- Model:ScaleTo scales every descendant SurfaceGui's PixelsPerStud with the giant (report 148 #16:
-- 80 / scale), but the Sign is adorned to the bed's BedSign, which never scales. Its density goes
-- back to the template's own (80, the server SignGui's: a 480 x 240 canvas on the 6 x 3 sign, the
-- one its labels are laid out for) after every ScaleTo.
local function keepSignDensity(giant: Giant)
	local sign, template = giant.sign, _signTemplate
	if sign and template and sign.PixelsPerStud ~= template.PixelsPerStud then
		sign.PixelsPerStud = template.PixelsPerStud
	end
end

-- Model:ScaleTo scales about the pivot, the soil's top centre, so the giant keeps its footing.
local function setScale(giant: Giant, scale: number)
	local model = giant.model
	if model and scale > 0 and math.abs(scale - giant.scale) > SCALE_EPSILON then
		model:ScaleTo(scale)
		giant.scale = scale
		keepSignDensity(giant)
	end
end

local function startMotion(giant: Giant, motion: ScaleMotion)
	giant.motion = motion
	if not table.find(_moving, giant) then
		table.insert(_moving, giant)
	end
end

-- Showing and hiding ---------------------------------------------------------------------------

local function foot(giant: Giant): Vector3
	local soil = giant.bed.soil
	return soil.Position + Vector3.new(0, soil.Size.Y / 2, 0)
end

-- Where a tend's WaterSplash bursts (report 155 #20): on the soil at the giant's rim nearest its
-- bed's TendAnchor, the side its visitors see, so it shows on any size of giant (at the foot it
-- burst inside the body, unseen on a giant over about 7 studs); the foot without a body.
local function splashAt(giant: Giant): Vector3
	local base = foot(giant)
	local model = giant.model
	local body = if model then model:FindFirstChild(BODY) else nil
	local anchor = giant.bed.anchor.Position
	local toward = Vector3.new(anchor.X - base.X, 0, anchor.Z - base.Z)
	if body == nil or not body:IsA("BasePart") or toward.Magnitude == 0 then
		return base
	end
	return base + toward.Unit * math.max(body.Size.X, body.Size.Z) / 2
end

local function cameraNear(position: Vector3, studs: number): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - position).Magnitude <= studs
end

local function show(giant: Giant, target: number, animate: boolean)
	local model = giant.model :: Model
	giant.shown = true
	giant.leaving = false
	local sign = giant.sign
	if sign then
		sign.Enabled = true
	end
	model.Parent = _folder
	if animate then
		setScale(giant, MIN_SCALE)
		startMotion(giant, {
			from = MIN_SCALE,
			peak = nil,
			to = target,
			startAt = os.clock(),
			seconds = Motion.PopSeconds,
			style = Enum.EasingStyle.Back,
			direction = Enum.EasingDirection.Out,
			done = nil,
		})
	else
		giant.motion = nil
		setScale(giant, target)
	end
end

local function park(giant: Giant)
	giant.shown = false
	giant.leaving = false
	giant.motion = nil
	local model = giant.model
	if model then
		model.Parent = nil
	end
end

-- A taken bed: the overlay goes at once (the server's sign shows the player) and the giant shrinks
-- out with a DirtPuff; a newer season that has not planted it yet parks it quietly.
local function hide(giant: Giant, animate: boolean)
	local sign = giant.sign
	if sign then
		sign.Enabled = false
	end
	if not animate or giant.model == nil then
		park(giant)
		return
	end
	giant.leaving = true
	Fx.burst("DirtPuff", foot(giant), nil)
	startMotion(giant, {
		from = giant.scale,
		peak = nil,
		to = MIN_SCALE,
		startAt = os.clock(),
		seconds = Motion.LeaveSeconds,
		style = Enum.EasingStyle.Quad,
		direction = Enum.EasingDirection.In,
		done = function()
			park(giant)
		end,
	})
end

local function notifyTend(id: string)
	for _, handler in _tendHandlers do
		local ok, err = pcall(handler, id)
		if not ok and not _handlerWarned then
			_handlerWarned = true
			warn("GrowerBeds: a tend handler failed: " .. tostring(err))
		end
	end
end

-- A grower's scheduled tend on a shown giant: the splash, the swell to its new size and the take,
-- near the camera only; the handlers always hear of it.
local function tended(giant: Giant, target: number)
	local model = giant.model :: Model
	if cameraNear(model:GetPivot().Position, Folk.TendFxStuds) then
		local splash = splashAt(giant)
		Fx.burst("WaterSplash", splash, nil)
		Sfx.playAt("Water", splash, { rollOff = TEND_ROLL_OFF_STUDS })
		startMotion(giant, {
			from = giant.scale,
			peak = target * (1 + Motion.SwellOvershoot),
			to = target,
			startAt = os.clock(),
			seconds = Motion.PopSeconds,
			style = Enum.EasingStyle.Quad,
			direction = Enum.EasingDirection.Out,
			done = nil,
		})
	elseif giant.motion == nil then
		setScale(giant, target)
	end
	notifyTend(giant.person.id)
end

-- The season row whose giants stand at t: the open season, or the closed one after its finale;
-- and after a season's end, until a newer one opens, the latest season that opened, its giants
-- at their final weights, as players' Prizes stay on show (SeasonService keeps a planted block's
-- model until a newer season rolls it over: "the field ... stays open, its final Prizes on show").
-- nil before the first opening.
local function seasonFor(t: number): Season?
	local row, state = SeasonCalendar.seasonAt(t)
	if state == States.Open or state == States.Closed then
		return row
	end
	local latest: Season? = nil
	for _, candidate in Content.Seasons do
		if t >= candidate.openAt and (latest == nil or candidate.openAt > latest.openAt) then
			latest = candidate
		end
	end
	return latest
end

local function bedTaken(bed: Bed): boolean
	local owner = ClientState.finite(bed.model:GetAttribute(Attr.OwnerUserId)) or 0
	return owner ~= 0 or bed.index == ClientState.patchIndex()
end

-- One giant at season time t: shown or not, its weight, face, sign and size.
local function update(giant: Giant, row: Season?, t: number, animate: boolean)
	local bed = giant.bed
	bed.taken = bedTaken(bed)
	local weight = FolkRules.growerLbs(giant.person, row, t)
	local want = row ~= nil and weight.planted and not bed.taken
	if not want or row == nil then
		if giant.shown and not giant.leaving then
			hide(giant, animate and bed.taken)
		end
		return
	end
	local face = faceFor(giant, row, t)
	if giant.model == nil or giant.seasonId ~= row.id or giant.faceIndex ~= face then
		build(giant, row, face) -- a new face pops the giant back in (show, below)
	end
	local model = giant.model :: Model
	local medal = SeasonCalendar.medalFor(weight.lbs)
	ClientState.setHook(model, Attr.Lbs, weight.lbs)
	ClientState.setHook(model, Attr.TendDays, weight.tendDays)
	ClientState.setHook(model, Attr.Medal, medal)
	setText(
		giant.daysLabel,
		if t >= row.finaleAt
			then string.format(Text.PrizeBedFinal, ClientState.formatWhole(weight.lbs))
			else daysLine(weight.tendDays, medal)
	)
	local target = scaleFor(weight.lbs)
	local freshTend = weight.lastTendAt ~= giant.lastTendAt
		and t - weight.lastTendAt <= FRESH_TEND_SECONDS
	giant.lastTendAt = weight.lastTendAt
	local motion = giant.motion
	if not giant.shown or giant.leaving then
		show(giant, target, animate)
	elseif freshTend and animate then
		tended(giant, target)
	elseif motion then
		motion.to = target -- a pop or a swell still running ends at the latest size
	else
		setScale(giant, target)
	end
end

local function updateAll(animate: boolean)
	local folder = _folder
	if folder == nil then
		return
	end
	local t = ClientState.seasonNow()
	local row = seasonFor(t)
	local shown = 0
	for _, giant in _giants do
		update(giant, row, t, animate)
		if giant.shown and not giant.leaving then
			shown += 1
		end
	end
	ClientState.setHook(folder, Attr.Giants, shown)
end

-- Public ---------------------------------------------------------------------------------------

-- Whether that person's giant stands in its bed now.
function GrowerBeds.holds(id: string): boolean
	local giant = _byId[id]
	return giant ~= nil and giant.shown and not giant.leaving
end

-- That person's Prize bed (taken read now), or nil when the row has none.
function GrowerBeds.bedOf(id: string): Bed?
	local giant = _byId[id]
	if giant == nil then
		return nil
	end
	giant.bed.taken = bedTaken(giant.bed)
	return giant.bed
end

-- handler(id) at each grower's scheduled tend on a shown giant (FairFolk's tend gesture).
function GrowerBeds.onTend(handler: (string) -> ())
	table.insert(_tendHandlers, handler)
end

-- Once per server second: owners, weights, faces, signs and the tend splash. The first pass waits
-- for this player's patch (its own bed is never a grower's) and places the giants without a pop.
function GrowerBeds.onSecond()
	if ClientState.patchIndex() == 0 then
		return
	end
	local open = ClientState.fairOpen()
	if open ~= _storyOpen then
		_storyOpen = open
		for _, giant in _giants do
			writeStory(giant)
		end
	end
	updateAll(_started)
	_started = true
end

-- Every frame: the pops, swells and shrinks.
function GrowerBeds.onRender(_dt: number)
	if #_moving == 0 then
		return
	end
	local now = os.clock()
	for index = #_moving, 1, -1 do
		local giant = _moving[index]
		local motion = giant.motion
		if motion == nil then
			table.remove(_moving, index)
			continue
		end
		local elapsed = now - motion.startAt
		local alpha = math.clamp(elapsed / motion.seconds, 0, 1)
		local eased = TweenService:GetValue(alpha, motion.style, motion.direction)
		local peak = motion.peak
		if peak and alpha < 1 then
			setScale(giant, motion.from + (peak - motion.from) * eased) -- the swell's rise
		elseif peak then
			-- then it settles to its size on Motion.SettleSeconds (PatchView's swell)
			alpha = math.clamp((elapsed - motion.seconds) / Motion.SettleSeconds, 0, 1)
			local settle =
				TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			setScale(giant, peak + (motion.to - peak) * settle)
		else
			setScale(giant, math.max(MIN_SCALE, motion.from + (motion.to - motion.from) * eased))
		end
		if alpha >= 1 then
			giant.motion = nil
			table.remove(_moving, index)
			if motion.done then
				motion.done()
			end
		end
	end
end

-- The beds by tag PrizeBed, the templates, the FairFolk rows with a bed; each bed's owner change
-- is handled the moment it arrives.
function GrowerBeds.init(folder: Folder)
	_folder = folder
	local assets = ClientState.need(ReplicatedStorage, ASSETS, "Folder")
	_template = ClientState.need(assets, TEMPLATE, "Model")
	_signTemplate =
		ClientState.need(ClientState.need(assets, ASSETS_UI, "Folder"), SIGN_TEMPLATE, "SurfaceGui")
	local jack = Content.MutationById[JACK_LOOK]
	local faceHex = if jack then jack.faceHex else nil
	assert(faceHex, "GrowerBeds: the " .. JACK_LOOK .. " look needs a faceHex")
	_jackColor = Color3.fromHex(faceHex)
	_faces = assets:FindFirstChild(LANTERN_FACES)
	if _faces == nil then
		warn("GrowerBeds: Assets." .. LANTERN_FACES .. " is missing; Halloween keeps the Jack face")
	end
	local beds: { [number]: Bed } = {}
	for _, tagged in CollectionService:GetTagged(Content.Tags.PrizeBed) do
		local index = ClientState.whole(tagged:GetAttribute(Attr.BedIndex), 1, math.huge)
		local soil: BasePart? = ClientState.find(tagged, SOIL, "BasePart")
		local anchor: BasePart? = ClientState.find(tagged, TEND_ANCHOR, "BasePart")
		if tagged:IsA("Model") and index and soil and anchor then
			beds[index] = {
				index = index,
				model = tagged,
				soil = soil,
				anchor = anchor,
				sign = ClientState.find(tagged, BED_SIGN, "BasePart"),
				taken = false,
			}
		end
	end
	for _, person in Content.FairFolk do
		local bed = if person.bed > 0 then beds[person.bed] else nil
		if bed then
			local grower = Content.FairGrowers[person.growerIndex]
			local faceId = person.face
			local lanternIndex = 0
			for index, row in Content.LanternFaces do
				if row.id == faceId then
					lanternIndex = index
				end
			end
			if faceId and lanternIndex == 0 then
				warn("GrowerBeds: " .. person.id .. "'s face is not a LanternFaces id: " .. faceId)
			end
			local giant: Giant = {
				person = person,
				name = person.name or (if grower then grower.name else person.id),
				bed = bed,
				model = nil,
				face = nil,
				sign = nil,
				ownerLabel = nil,
				daysLabel = nil,
				seasonId = 0,
				shown = false,
				leaving = false,
				scale = 1,
				motion = nil,
				lanternIndex = lanternIndex,
				faceIndex = FACE_NONE,
				lastTendAt = 0,
			}
			table.insert(_giants, giant)
			_byId[person.id] = giant
			-- A bed taken or freed shows at once, not on the next second (B3, handoff 143 3.3).
			bed.model:GetAttributeChangedSignal(Attr.OwnerUserId):Connect(function()
				if _started then
					updateAll(true)
				end
			end)
		elseif person.bed > 0 then
			warn("GrowerBeds: no PrizeBed with BedIndex " .. person.bed .. " for " .. person.id)
		end
	end
end

return GrowerBeds
