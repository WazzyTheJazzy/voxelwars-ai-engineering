--!strict
--[[
	HubLighting (client, Theme.Polish.Enabled only)
	===============================================
	The lighting this client sees. The server applies Config.Meta.Hub.LightPreset once (LobbyService) and nothing
	writes it after; this module writes only this client's copies of the same properties, so the server's Lighting
	never changes, and it never touches the camera, where the cutscene and RewardFx put their own effects.
	  The hub (Mode nil)            World.Lighting.Hub, AutumnDusk
	  The town's hub (Mode nil)     World.Lighting.HubTown, SunnyDay, while Workspace.Map's Layout attribute is true
	  A match or Training (Mode)    World.Lighting.Match, BrightNoon
	  The chest cutscene            World.Lighting.Cutscene, GoldenHour, while the cutscene attribute is true
	At start it waits, with no deadline, for the VW_* instances the server's preset makes, then takes a snapshot of
	every property any of these presets sets. The server's own preset is that snapshot, exactly. Another preset is its
	rows over the snapshot, so a row one preset lacks takes the server's value, and no state leaves another's behind.
	A Mode change tweens over World.Lighting.TweenSeconds; true/false rows and the sky faces switch at DiscreteAt. The
	cutscene's changes are instant: on under its wipe, off with its cut back. A change mid-tween starts from what is on
	screen and still ends exactly on its own values.
	It owns the kit's Glow lights (World.Glow), picked up as the map streams in: on outside a match (the cutscene
	included: the hub is the same when it ends, and a world light can take seconds to show once switched on), off in a
	match and Training, and on the low-end path only the rows with LowEnd. Rows with Wobble flicker (Glow.Wobble): the
	brazier's coals, the candles, the forge's embers, and the town rooms' chandeliers and wall sconces.
	API: Init(), State(), Expected(name), Glows(), Costs(clear?), and in Studio _SetLowEnd(on?), _SetPaused(on).
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))

local player = Players.LocalPlayer
local HUB = Config.Meta.Hub
local WORLD = HUB.World :: { [string]: any }
local LIGHT = WORLD.Lighting
local LAYOUT = WORLD.Layout :: { [string]: any }?
local GLOW = WORLD.Glow
local WOBBLE = GLOW.Wobble
local NAMES = HUB.PostFxNames
local PRESETS = HUB.LightPresets :: { [string]: any }
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode"
local IS_STUDIO = RunService:IsStudio()
local TAU = 2 * math.pi
local POST_FX_SLOTS = { "Bloom", "Grade", "SunRays", "Sky", "Clouds" }

type Values = { [Instance]: { [string]: any } }
type Tween = { From: Values, To: Values, Started: number }
type GlowRow = { LowEnd: boolean, Wobble: boolean }
type Glow = { Light: PointLight, Row: GlowRow, Base: number, Phase: number }

local HubLighting = {}

local initialized = false
local snapshot: Values = {}
local slotOf: { [Instance]: string } = {}
local targets: { [string]: Values } = {}
local current: string? = nil
local tween: Tween? = nil
local glows: { [PointLight]: Glow } = {}
local lowEnd = false
local lowEndOverride: boolean? = nil
local paused = false
local nextEval = 0
local nextWobble = 0
local spent = 0
local frames = 0

-- ─── Presets ───────────────────────────────────────────────────────────────

-- A preset's rows by slot: Lighting (its plain rows and PostFx.Lighting), Atmosphere, and the PostFx slots.
local function rowsOf(preset: { [string]: any }): { [string]: { [string]: any } }
	local rows: { [string]: { [string]: any } } =
		{ Lighting = {}, Atmosphere = preset.Atmosphere or {} }
	for key, value in preset do
		if type(value) ~= "table" then
			rows.Lighting[key] = value
		end
	end
	local postFx = preset.PostFx or {}
	for key, value in postFx.Lighting or {} do
		rows.Lighting[key] = value
	end
	for _, slot in POST_FX_SLOTS do
		rows[slot] = postFx[slot] or {}
	end
	return rows
end

local function instancesOf(slot: string): { Instance }
	if slot == "Lighting" then
		return { Lighting }
	elseif slot == "Atmosphere" then
		local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
		return if atmosphere then { atmosphere } else {}
	elseif slot == "Sky" then
		-- Only one Sky renders, so the server gives every Sky the rows; this does the same.
		local skies: { Instance } = {}
		for _, child in Lighting:GetChildren() do
			if child:IsA("Sky") then
				table.insert(skies, child)
			end
		end
		return skies
	elseif slot == "Clouds" then
		local clouds = workspace.Terrain:FindFirstChild(NAMES.Clouds)
		return if clouds then { clouds } else {}
	end
	local inst = Lighting:FindFirstChild(NAMES[slot])
	return if inst then { inst } else {}
end

local function read(inst: Instance, key: string): (boolean, any)
	return pcall(function()
		return (inst :: any)[key]
	end)
end

local function write(inst: Instance, key: string, value: any)
	local ok, have = read(inst, key)
	if ok and have ~= value then
		pcall(function()
			(inst :: any)[key] = value
		end)
	end
end

-- The hub's preset: the town's day while HubDress has laid the town out (Workspace.Map's Layout attribute), else Hub.
local function hubPreset(): string
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	local town = LIGHT.HubTown
	if
		town
		and PRESETS[town]
		and LAYOUT
		and map
		and map:GetAttribute(LAYOUT.AppliedAttribute) == true
	then
		return town
	end
	return LIGHT.Hub
end

-- Every property any state's preset (and the server's) sets, read as the server left it.
local function takeSnapshot()
	local presetNames = { LIGHT.Hub, LIGHT.Match, LIGHT.Cutscene, HUB.LightPreset, LIGHT.HubTown }
	local keysBySlot: { [string]: { [string]: boolean } } = {}
	for _, name in presetNames do
		local preset = PRESETS[name]
		if preset then
			for slot, rows in rowsOf(preset) do
				local keys = keysBySlot[slot] or {}
				keysBySlot[slot] = keys
				for key in rows do
					keys[key] = true
				end
			end
		end
	end
	for slot, keys in keysBySlot do
		for _, inst in instancesOf(slot) do
			local values: { [string]: any } = {}
			for key in keys do
				local ok, value = read(inst, key)
				if ok then
					values[key] = value
				end
			end
			snapshot[inst] = values
			slotOf[inst] = slot
		end
	end
end

local function targetOf(name: string): Values
	local preset = PRESETS[name]
	local rows = if preset and name ~= HUB.LightPreset then rowsOf(preset) else nil
	local out: Values = {}
	for inst, base in snapshot do
		local values = table.clone(base)
		if rows then
			for key, value in rows[slotOf[inst]] or {} do
				if base[key] ~= nil then
					values[key] = value
				end
			end
		end
		out[inst] = values
	end
	return out
end

local function assign(values: Values)
	for inst, rows in values do
		for key, value in rows do
			write(inst, key, value)
		end
	end
end

local function onScreen(): Values
	local out: Values = {}
	for inst, base in snapshot do
		local values: { [string]: any } = {}
		for key, value in base do
			local ok, have = read(inst, key)
			values[key] = if ok then have else value
		end
		out[inst] = values
	end
	return out
end

local function blend(from: any, to: any, alpha: number, discrete: boolean): any
	if typeof(to) == "number" and typeof(from) == "number" then
		return from + (to - from) * alpha
	elseif typeof(to) == "Color3" and typeof(from) == "Color3" then
		return (from :: Color3):Lerp(to, alpha)
	end
	return if discrete then to else from
end

local function stepTween(now: number)
	local t = tween
	if not t then
		return
	end
	local share = math.clamp((now - t.Started) / LIGHT.TweenSeconds, 0, 1)
	if share >= 1 then
		tween = nil
		assign(t.To)
		return
	end
	local alpha = TweenService:GetValue(share, LIGHT.EasingStyle, LIGHT.EasingDirection)
	local discrete = share >= LIGHT.DiscreteAt
	for inst, rows in t.To do
		local from = t.From[inst] or {}
		for key, value in rows do
			write(inst, key, blend(from[key], value, alpha, discrete))
		end
	end
end

-- ─── Glow lights ───────────────────────────────────────────────────────────

local function readLowEnd(): boolean
	if lowEndOverride ~= nil then
		return lowEndOverride
	end
	return RewardFx.IsLowEnd()
end

local function inHub(): boolean
	return player:GetAttribute(MODE_ATTRIBUTE) == nil
end

local function glowOn(glow: Glow): boolean
	return not paused and inHub() and (not lowEnd or glow.Row.LowEnd)
end

local function settleGlow(glow: Glow)
	local light = glow.Light
	local on = glowOn(glow)
	if light.Enabled ~= on then
		light.Enabled = on
	end
	local wobbles = on and glow.Row.Wobble and not lowEnd
	if not wobbles and light.Brightness ~= glow.Base then
		light.Brightness = glow.Base
	end
end

local function refreshGlows()
	lowEnd = readLowEnd()
	for _, glow in glows do
		settleGlow(glow)
	end
end

local function stepWobble(now: number)
	if now < nextWobble or lowEnd or not inHub() then
		return
	end
	nextWobble = now + WOBBLE.StepSeconds
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local from = camera.CFrame.Position
	for light, glow in glows do
		if glow.Row.Wobble and light.Enabled then
			local part = light.Parent
			local value = glow.Base
			if
				part
				and part:IsA("BasePart")
				and (part.Position - from).Magnitude <= WOBBLE.Range
			then
				local sum = 0
				for index, wave in WOBBLE.Waves do
					sum += wave.Weight * math.sin(TAU * wave.Hz * now + glow.Phase * index)
				end
				value = glow.Base * (1 + WOBBLE.Share * sum)
			end
			if light.Brightness ~= value then
				light.Brightness = value
			end
		end
	end
end

local function onMapDescendant(d: Instance)
	if not d:IsA("PointLight") or d.Name ~= GLOW.Name or glows[d] then
		return
	end
	local parent = d.Parent
	local row = parent and GLOW.Lights[parent.Name]
	if not row then
		return -- the old map's lights, and anything else, are not this module's
	end
	local position = if parent and parent:IsA("BasePart") then parent.Position else Vector3.zero
	local glow: Glow = {
		Light = d,
		Row = row,
		Base = d.Brightness,
		Phase = WOBBLE.PhasePerStud * (position.X + position.Z),
	}
	glows[d] = glow
	settleGlow(glow)
end

local function watchMap()
	local map = workspace:WaitForChild(WORLD.Dress.MapName, HUB.MapWaitSeconds)
	if not map then
		return
	end
	map.DescendantAdded:Connect(onMapDescendant)
	map.DescendantRemoving:Connect(function(d)
		if d:IsA("PointLight") then
			glows[d] = nil
		end
	end)
	for _, d in map:GetDescendants() do
		onMapDescendant(d)
	end
end

-- ─── State ─────────────────────────────────────────────────────────────────

local function wanted(): string
	if player:GetAttribute(CUTSCENE_ATTRIBUTE) == true then
		return LIGHT.Cutscene
	elseif player:GetAttribute(MODE_ATTRIBUTE) ~= nil then
		return LIGHT.Match
	end
	return hubPreset()
end

local function apply(instant: boolean)
	local name = wanted()
	if name ~= current and not paused then
		current = name
		local to = targets[name]
		if instant or LIGHT.TweenSeconds <= 0 then
			tween = nil
			assign(to)
		else
			tween = { From = onScreen(), To = to, Started = os.clock() }
		end
	end
	refreshGlows()
end

local function step()
	if paused then
		return
	end
	local started = os.clock()
	stepTween(started)
	if started >= nextEval then
		nextEval = started + GLOW.EvalSeconds
		if readLowEnd() ~= lowEnd then
			refreshGlows()
		end
	end
	stepWobble(started)
	if IS_STUDIO then
		spent += os.clock() - started
		frames += 1
	end
end

function HubLighting.Init()
	if initialized then
		return
	end
	initialized = true
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	-- The server applies its preset once (LobbyService.Init) and creates its VW_* instances in that same resumption,
	-- so the ones its preset names being here means its rows are too. Until then this client shows the server's
	-- lighting untouched: a snapshot taken earlier would hold the saved values all session, under the late rows.
	local waitedFrom = os.clock()
	local serverFx = ((PRESETS[HUB.LightPreset] or {}) :: { [string]: any }).PostFx or {}
	for _, slot in POST_FX_SLOTS do
		if serverFx[slot] then
			local parent: Instance = if slot == "Clouds" then workspace.Terrain else Lighting
			while not parent:FindFirstChild(NAMES[slot]) do
				parent.ChildAdded:Wait()
			end
		end
	end
	if os.clock() - waitedFrom > LIGHT.ServerWaitSeconds then
		warn("[HubLighting] the server's lighting came late; this client's lighting starts now")
	end
	task.wait()
	takeSnapshot()
	for _, name in { LIGHT.Hub, LIGHT.Match, LIGHT.Cutscene, LIGHT.HubTown } do
		targets[name] = targetOf(name)
	end
	apply(true)
	player:GetAttributeChangedSignal(CUTSCENE_ATTRIBUTE):Connect(function()
		apply(true)
	end)
	-- HubDress writes the town's attribute at boot, before anyone joins; this covers a map seen before it.
	local map = workspace:FindFirstChild(WORLD.Dress.MapName)
	if map and LAYOUT then
		map:GetAttributeChangedSignal(LAYOUT.AppliedAttribute):Connect(function()
			apply(true)
		end)
	end
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(function()
		apply(false)
	end)
	RunService.Heartbeat:Connect(step)
	task.spawn(watchMap)
end

-- ─── For the checks ────────────────────────────────────────────────────────

function HubLighting.State(): { [string]: any }
	local on = 0
	local count = 0
	for light in glows do
		count += 1
		if light.Enabled then
			on += 1
		end
	end
	return {
		state = current,
		tweening = tween ~= nil,
		lowEnd = lowEnd,
		paused = paused,
		glows = count,
		glowsOn = on,
	}
end

-- What a state's preset writes, instance by instance: the snapshot for the server's own preset.
function HubLighting.Expected(name: string): Values?
	return targets[name]
end

function HubLighting.Glows(): { Glow }
	local list: { Glow } = {}
	for _, glow in glows do
		table.insert(list, glow)
	end
	return list
end

-- Milliseconds a frame the Heartbeat body has taken since the last clear (counted in Studio only).
function HubLighting.Costs(clear: boolean?): { [string]: number }
	local out = { frames = frames, ms = spent / math.max(frames, 1) * 1000 }
	if clear then
		spent = 0
		frames = 0
	end
	return out
end

-- A check's path: the low-end answer this client reads, or nil for the real one.
function HubLighting._SetLowEnd(on: boolean?)
	assert(IS_STUDIO, "HubLighting._SetLowEnd is Studio only")
	lowEndOverride = on
	refreshGlows()
end

-- A check's control: with it paused the server's values come back and nothing here runs.
function HubLighting._SetPaused(on: boolean)
	assert(IS_STUDIO, "HubLighting._SetPaused is Studio only")
	paused = on
	tween = nil
	if on then
		current = nil
		assign(targets[HUB.LightPreset] or targetOf(HUB.LightPreset))
		refreshGlows()
	else
		apply(true)
	end
end

return HubLighting
