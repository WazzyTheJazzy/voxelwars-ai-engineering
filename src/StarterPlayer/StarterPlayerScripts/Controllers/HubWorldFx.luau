--!strict
--[[
	HubWorldFx (client, Theme.Polish.Enabled only)
	==============================================
	The hub's living world, from Config.Meta.Hub.World.Effects. Display only and local to this client; nothing here
	reaches the server. HubFx keeps the portal shimmer, the falling leaves and the statue dust; this adds:
	  Fire                  on every Attachment named Fire.Attachment under a part Fire.Parents names, that row's
	                        emitters (Brazier_A: BrazierFlame, Embers; Forge_Hearth: ForgeFlame, ForgeEmbers). With
	                        the row's Tag the Attachment is tagged Config.Audio.World.FireTag here, so AudioWorld
	                        gives it its crackle
	  GroundFog             on every part or Attachment named GroundFog.Anchor (world-builder places them), from
	                        GroundFog.FromClockTime on in the town (its noon has none); the slice 5 hub as before
	  Fireflies             on every part or Attachment named Fireflies.Anchor, from Fireflies.FromClockTime on
	  Banner sway           every part named like Banner.Pattern with an Attachment named Banner.Hinge sways about the
	                        hinge's own X, within Banner.Range, at most Banner.Max at once
	  Point                 on every Attachment or part whose name matches a Points.Anchors pattern (the first that
	                        matches wins), that row's emitters: the Vault's glints, motes and well dust. Only within
	                        Points.Range of the camera, at most Points.MaxSources (LowEndSources on the low-end path);
	                        an anchor on a moving lid emits from where it is now
	A part anchor holds its emitter itself, so the effect fills the part; an Attachment anchor emits from its point.
	Only in the hub: no Mode and no cutscene. Every EvalSeconds the emitters nearest the camera within Range are
	switched on, nearest first, while their expected live particles (Rate times mean Lifetime) stay within ParticleCap;
	every other emitter is off. A match or Training switches them all off, clears what is alive and puts every banner
	back exactly; the cutscene does the same but lets what is alive finish. RewardFx.IsLowEnd() picks each row's
	LowEnd values; a row with none is off there, and so is the sway. Picked up as the map streams in, as HubFx does.
	Only the nearest win: with more fog or firefly anchors than their limit, the nearest that many run, the rest are off.
	API: Init(), Debug(), Banners(), Costs(clear?), MakeEmitter(row, parent) (an emitter from a row, as these are made;
	HubShowpieces makes its puffs with it), and in Studio _SetLowEnd(on?), _SetPaused(on), _Choose(from, low?, cap?).
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))

local player = Players.LocalPlayer
local HUB = Config.Meta.Hub
local WORLD = HUB.World :: { [string]: any }
local FX = WORLD.Effects
local FIRE = FX.Fire
local FOG = FX.GroundFog
local FLIES = FX.Fireflies
local BANNER = FX.Banner
local POINTS = FX.Points
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode"
local AUDIO = Config.Audio :: { [string]: any }?
local FIRE_TAG: string? = if AUDIO then AUDIO.World.FireTag else nil
local IS_STUDIO = RunService:IsStudio()
local TAU = 2 * math.pi

-- Each fire parent's emitter rows, looked up once.
local FIRE_ROWS: { [string]: { Rows: { { [string]: any } }, Tag: boolean } } = {}
for parentName, entry in FIRE.Parents :: { [string]: { Emitters: { string }, Tag: boolean } } do
	local rows: { { [string]: any } } = {}
	for _, key in entry.Emitters do
		table.insert(rows, FIRE[key])
	end
	FIRE_ROWS[parentName] = { Rows = rows, Tag = entry.Tag }
end

-- Each point pattern's emitter rows, in the order a name is tried against them.
local POINT_ROWS: { { Pattern: string, Rows: { { [string]: any } } } } = {}
for _, anchor in POINTS.Anchors :: { { Pattern: string, Emitters: { string } } } do
	local rows: { { [string]: any } } = {}
	for _, key in anchor.Emitters do
		table.insert(rows, POINTS[key])
	end
	table.insert(POINT_ROWS, { Pattern = anchor.Pattern, Rows = rows })
end

type Kind = "Fire" | "Fog" | "Flies" | "Point"
type Source = {
	Kind: Kind,
	Anchor: Instance,
	Position: Vector3,
	Emitters: { { Emitter: ParticleEmitter, Row: { [string]: any } } },
	On: boolean,
}
type Banner = {
	Cloth: BasePart,
	Base: CFrame,
	Pivot: CFrame,
	Phase: number,
	Moving: boolean,
}

local HubWorldFx = {}

local initialized = false
local hubMap: Instance? = nil
local sources: { [Instance]: Source } = {}
local banners: { [BasePart]: Banner } = {}
local swaying: { [BasePart]: boolean } = {}
local lowEndOverride: boolean? = nil
local lowEnd = false
local active = false
local paused = false
local dirty = true
local nextEval = 0
local expectedLive = 0
local spent = 0
local frames = 0

-- ─── Emitters ──────────────────────────────────────────────────────────────

local function numbers(points: { { number } }): NumberSequence
	local keys: { NumberSequenceKeypoint } = {}
	for _, point in points do
		table.insert(keys, NumberSequenceKeypoint.new(point[1], point[2]))
	end
	return NumberSequence.new(keys)
end

local function colours(points: { { any } }): ColorSequence
	local keys: { ColorSequenceKeypoint } = {}
	for _, point in points do
		table.insert(keys, ColorSequenceKeypoint.new(point[1], point[2]))
	end
	return ColorSequence.new(keys)
end

local function makeEmitter(row: { [string]: any }, parent: Instance): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = row.Name
	emitter.Enabled = false
	emitter.Texture = row.Texture
	emitter.Rate = row.Rate
	emitter.Lifetime = NumberRange.new(row.Lifetime[1], row.Lifetime[2])
	emitter.Speed = NumberRange.new(row.Speed[1], row.Speed[2])
	emitter.SpreadAngle = Vector2.new(row.Spread, row.Spread)
	emitter.Size = numbers(row.Size)
	emitter.Transparency = numbers(row.Transparency)
	emitter.Color = colours(row.Color)
	emitter.LightEmission = row.LightEmission
	emitter.LightInfluence = row.LightInfluence
	emitter.ZOffset = row.ZOffset or 0
	emitter.Drag = row.Drag or 0
	emitter.Acceleration = row.Acceleration or Vector3.zero
	if row.RotSpeed then
		emitter.RotSpeed = NumberRange.new(row.RotSpeed[1], row.RotSpeed[2])
	end
	if row.Orientation then
		emitter.Orientation = row.Orientation
	end
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Parent = parent
	return emitter
end
HubWorldFx.MakeEmitter = makeEmitter

-- What one emitter keeps alive on average: its rate times its mean lifetime. 0 when the row has nothing low-end.
local function expectedOf(row: { [string]: any }, low: boolean): number
	local rate = if low then row.LowEndRate or 0 else row.Rate
	return rate * (row.Lifetime[1] + row.Lifetime[2]) / 2
end

local function positionOf(anchor: Instance): Vector3?
	if anchor:IsA("Attachment") then
		return anchor.WorldPosition
	elseif anchor:IsA("BasePart") then
		return anchor.Position
	end
	return nil
end

local function addSource(kind: Kind, anchor: Instance, rows: { { [string]: any } })
	if sources[anchor] then
		return
	end
	local position = positionOf(anchor)
	if not position then
		return
	end
	local source: Source =
		{ Kind = kind, Anchor = anchor, Position = position, Emitters = {}, On = false }
	for _, row in rows do
		table.insert(source.Emitters, { Emitter = makeEmitter(row, anchor), Row = row })
	end
	sources[anchor] = source
	dirty = true
end

local function setOn(source: Source, on: boolean, clear: boolean)
	for _, entry in source.Emitters do
		local emitter = entry.Emitter
		if on then
			local rate = if lowEnd then entry.Row.LowEndRate or 0 else entry.Row.Rate
			if emitter.Rate ~= rate then
				emitter.Rate = rate
			end
		end
		if emitter.Enabled ~= on then
			emitter.Enabled = on
		end
		if clear then
			emitter:Clear()
		end
	end
	source.On = on
end

-- ─── Banners ───────────────────────────────────────────────────────────────

local function addBanner(cloth: BasePart)
	if banners[cloth] then
		return
	end
	local hinge = cloth:FindFirstChild(BANNER.Hinge)
	if not hinge or not hinge:IsA("Attachment") then
		return
	end
	local base = cloth.CFrame
	banners[cloth] = {
		Cloth = cloth,
		Base = base,
		Pivot = base * hinge.CFrame,
		Phase = BANNER.PhasePerStud * (base.Position.X + base.Position.Z),
		Moving = false,
	}
	dirty = true
end

local function restoreBanner(banner: Banner)
	if banner.Moving then
		banner.Moving = false
		banner.Cloth.CFrame = banner.Base
	end
	swaying[banner.Cloth] = nil
end

local function stepBanners(now: number)
	for cloth in swaying do
		local banner = banners[cloth]
		if banner then
			local angle = math.rad(BANNER.Degrees) * math.sin(TAU * BANNER.Hz * now + banner.Phase)
			cloth.CFrame = banner.Pivot
				* CFrame.Angles(angle, 0, 0)
				* banner.Pivot:Inverse()
				* banner.Base
			banner.Moving = true
		end
	end
end

-- ─── Choosing what runs ────────────────────────────────────────────────────

local function readLowEnd(): boolean
	if lowEndOverride ~= nil then
		return lowEndOverride
	end
	return RewardFx.IsLowEnd()
end

local function hubActive(): boolean
	return not paused
		and player:GetAttribute(MODE_ATTRIBUTE) == nil
		and player:GetAttribute(CUTSCENE_ATTRIBUTE) ~= true
end

-- Whether HubDress has laid the town out: Workspace.Map's Layout attribute.
local function townLaid(): boolean
	local layout, map = WORLD.Layout, hubMap
	return layout ~= nil and map ~= nil and map:GetAttribute(layout.AppliedAttribute) == true
end

local function limitOf(kind: Kind, low: boolean): number?
	if kind == "Fog" then
		return if low then FOG.LowEndEmitters else FOG.MaxEmitters
	elseif kind == "Flies" then
		return if low then FLIES.LowEndEmitters else FLIES.MaxEmitters
	elseif kind == "Point" then
		return if low then POINTS.LowEndSources else POINTS.MaxSources
	end
	return nil
end

-- What runs seen from `from`: every source within its range (Points.Range for a point, else Range), nearest first,
-- while its kind is under its limit and the expected live particles stay within `cap`. The chosen sources, and their
-- expected live particles.
local function choose(from: Vector3, low: boolean, cap: number): ({ [Source]: boolean }, number)
	local ranked: { { Source: Source, Distance: number } } = {}
	for _, source in sources do
		local distance = (source.Position - from).Magnitude
		if distance <= (if source.Kind == "Point" then POINTS.Range else FX.Range) then
			table.insert(ranked, { Source = source, Distance = distance })
		end
	end
	table.sort(ranked, function(a, b)
		return a.Distance < b.Distance
	end)
	local wantOn: { [Source]: boolean } = {}
	local counts: { [Kind]: number } = {}
	local total = 0
	local fliesAwake = Lighting.ClockTime >= FLIES.FromClockTime
	-- In the town the fog comes only at dusk, as the fireflies do, so its noon has none. The slice 5 hub keeps its fog
	-- from the first frame, a tween back from a match's noon included, exactly as before.
	local fogAwake = FOG.FromClockTime == nil
		or not townLaid()
		or Lighting.ClockTime >= FOG.FromClockTime
	for _, entry in ranked do
		local source = entry.Source
		local limit = limitOf(source.Kind, low)
		local cost = 0
		for _, emitter in source.Emitters do
			cost += expectedOf(emitter.Row, low)
		end
		local allowed = cost > 0
			and (limit == nil or (counts[source.Kind] or 0) < limit)
			and total + cost <= cap
			and (source.Kind ~= "Flies" or fliesAwake)
			and (source.Kind ~= "Fog" or fogAwake)
		if allowed then
			wantOn[source] = true
			counts[source.Kind] = (counts[source.Kind] or 0) + 1
			total += cost
		end
	end
	return wantOn, total
end

local function evaluate()
	local wasActive = active
	active = hubActive()
	lowEnd = readLowEnd()
	if not active then
		if wasActive or dirty then
			-- A match or Training clears what is alive. The cutscene only stops new particles: it lasts a few seconds,
			-- far away at the Vault, and the fog is still standing when the camera cuts back, as the Glow lights are.
			local clear = player:GetAttribute(MODE_ATTRIBUTE) ~= nil
			for _, source in sources do
				setOn(source, false, clear)
			end
			for _, banner in banners do
				restoreBanner(banner)
			end
		end
		expectedLive = 0
		return
	end
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local from = camera.CFrame.Position
	local wantOn, total = choose(from, lowEnd, FX.ParticleCap)
	for _, source in sources do
		local on = wantOn[source] == true
		if on ~= source.On or on then
			setOn(source, on, false)
		end
	end
	expectedLive = total
	-- The sway: the nearest within range, at most Max, and none on the low-end path.
	local near: { { Banner: Banner, Distance: number } } = {}
	if not lowEnd then
		for _, banner in banners do
			local distance = (banner.Base.Position - from).Magnitude
			if distance <= BANNER.Range then
				table.insert(near, { Banner = banner, Distance = distance })
			end
		end
		table.sort(near, function(a, b)
			return a.Distance < b.Distance
		end)
	end
	local keep: { [BasePart]: boolean } = {}
	for index, entry in near do
		if index > BANNER.Max then
			break
		end
		keep[entry.Banner.Cloth] = true
	end
	for cloth, banner in banners do
		if keep[cloth] then
			swaying[cloth] = true
		else
			restoreBanner(banner)
		end
	end
end

local function step()
	if paused then
		return
	end
	local started = os.clock()
	if dirty or started >= nextEval then
		nextEval = started + FX.EvalSeconds
		evaluate()
		dirty = false
	end
	if active then
		stepBanners(started)
	end
	if IS_STUDIO then
		spent += os.clock() - started
		frames += 1
	end
end

-- ─── Finding the sources ───────────────────────────────────────────────────

local function isAnchor(d: Instance, name: string): boolean
	return d.Name == name and (d:IsA("Attachment") or d:IsA("BasePart"))
end

-- A point anchor's rows: the first Points.Anchors pattern its name matches, or nil.
local function pointRowsOf(d: Instance): { { [string]: any } }?
	if not (d:IsA("Attachment") or d:IsA("BasePart")) then
		return nil
	end
	for _, point in POINT_ROWS do
		if string.find(d.Name, point.Pattern) then
			return point.Rows
		end
	end
	return nil
end

local function onMapDescendant(d: Instance)
	if d:IsA("Attachment") and d.Name == FIRE.Attachment then
		local parent = d.Parent
		local fire = if parent then FIRE_ROWS[parent.Name] else nil
		if fire then
			addSource("Fire", d, fire.Rows)
			if fire.Tag and FIRE_TAG then
				CollectionService:AddTag(d, FIRE_TAG)
			end
		end
	elseif isAnchor(d, FOG.Anchor) then
		addSource("Fog", d, { FOG.Emitter })
	elseif isAnchor(d, FLIES.Anchor) then
		addSource("Flies", d, { FLIES.Emitter })
	elseif d:IsA("BasePart") and string.find(d.Name, BANNER.Pattern) then
		addBanner(d)
	else
		local rows = pointRowsOf(d)
		if rows then
			-- The cached position only ranks it: an anchor on a moving lid moves under a stud.
			addSource("Point", d, rows)
		end
	end
end

local function forget(d: Instance)
	if sources[d] then
		sources[d] = nil
		dirty = true
	end
	if d:IsA("BasePart") and banners[d] then
		banners[d] = nil
		swaying[d] = nil
		dirty = true
	end
end

function HubWorldFx.Init()
	if initialized then
		return
	end
	initialized = true
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(function()
		dirty = true
	end)
	player:GetAttributeChangedSignal(CUTSCENE_ATTRIBUTE):Connect(function()
		dirty = true
	end)
	RunService.Heartbeat:Connect(step)
	local map = workspace:WaitForChild(WORLD.Dress.MapName, HUB.MapWaitSeconds)
	if map then
		hubMap = map
		map.DescendantAdded:Connect(onMapDescendant)
		map.DescendantRemoving:Connect(forget)
		for _, d in map:GetDescendants() do
			onMapDescendant(d)
		end
	end
	if Config.IsStudio then
		require(script.Parent:WaitForChild("WorldProbe")).Init()
	end
end

-- ─── For the checks ────────────────────────────────────────────────────────

function HubWorldFx.Debug(): { [string]: any }
	local kinds: { [string]: { sources: number, on: number } } = {}
	local enabled = 0
	for _, source in sources do
		local row = kinds[source.Kind] or { sources = 0, on = 0 }
		kinds[source.Kind] = row
		row.sources += 1
		if source.On then
			row.on += 1
		end
		for _, entry in source.Emitters do
			if entry.Emitter.Enabled then
				enabled += 1
			end
		end
	end
	local bannerCount, moving = 0, 0
	for _, banner in banners do
		bannerCount += 1
		if banner.Moving then
			moving += 1
		end
	end
	return {
		active = active,
		lowEnd = lowEnd,
		paused = paused,
		kinds = kinds,
		enabled = enabled,
		expected = expectedLive,
		banners = bannerCount,
		moving = moving,
	}
end

function HubWorldFx.Banners(): { Banner }
	local list: { Banner } = {}
	for _, banner in banners do
		table.insert(list, banner)
	end
	return list
end

function HubWorldFx.Costs(clear: boolean?): { [string]: number }
	local out = { frames = frames, ms = spent / math.max(frames, 1) * 1000 }
	if clear then
		spent = 0
		frames = 0
	end
	return out
end

function HubWorldFx._SetLowEnd(on: boolean?)
	assert(IS_STUDIO, "HubWorldFx._SetLowEnd is Studio only")
	lowEndOverride = on
	dirty = true
end

-- A check's control: everything off and every banner back, and nothing here runs, for the cost of having none.
function HubWorldFx._SetPaused(on: boolean)
	assert(IS_STUDIO, "HubWorldFx._SetPaused is Studio only")
	paused = on
	if on then
		for _, source in sources do
			setOn(source, false, true)
		end
		for _, banner in banners do
			restoreBanner(banner)
		end
		active = false
		expectedLive = 0
	else
		dirty = true
	end
end

-- A check's question, put to the same choice evaluate() makes: what would run seen from `from`, nearest first. `cap`
-- stands in for ParticleCap (math.huge leaves only Range and the kinds' limits). It changes nothing.
function HubWorldFx._Choose(from: Vector3, low: boolean?, cap: number?): { { [string]: any } }
	assert(IS_STUDIO, "HubWorldFx._Choose is Studio only")
	local wantOn = choose(from, low == true, cap or FX.ParticleCap)
	local out: { { [string]: any } } = {}
	for source in wantOn do
		table.insert(out, {
			Anchor = source.Anchor,
			Kind = source.Kind,
			Distance = (source.Position - from).Magnitude,
		})
	end
	table.sort(out, function(a, b)
		return a.Distance < b.Distance
	end)
	return out
end

return HubWorldFx
