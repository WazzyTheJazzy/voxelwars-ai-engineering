--!strict
--[[
	AudioWorld (client)
	===================
	What the world sounds like from where it stands: the portal, generators, fire and the keeper's hammer. Required only with
	Theme.Polish.Enabled.

	Placed loops: every source is an emitter, and every EvalSeconds the nearest Limits.PlacedLoops inside their rows' RollMax
	play. Past RollMax, or past the limit, an emitter's loop fades and its voice goes back. A generator's pad going, at a
	match's end or out of streaming range, ends its loop with it.
	  AmbPortal     Map.ArenaPortal.PortalFace, found as HubFx finds it
	  AmbGenerator  a part named <Resource>Generator in an arena's Props, as BedWars makes them, only with
	                World.GeneratorLoops. The pads are known either way, for NearGenerator
	  AmbFire       anything tagged World.FireTag. The fire that exists today (World.FireSeeds) is tagged here at run time;
	                anything else only needs the tag

	The keeper's clink follows Keeper_Hammer through Strikes. AnimationPlayer does not step a rig that is off screen, so its
	clip stops there. While the rig is stale this module keeps the clip's time itself, so the hammer can still be heard from
	behind; on screen it takes the rig's own time, and a jump between the two makes no strike.

	API: Init(animationPlayer), NearGenerator(position), Debug().
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))

local AUDIO = Config.Audio :: { [string]: any }
local WORLD = AUDIO.World
local KEEPER = WORLD.Keeper
local LIMITS = AUDIO.Limits
local PICKUP_RADIUS = Config.Modes.BedWars.GeneratorPickupRadius
local PICKUP_HEIGHT = Config.Modes.BedWars.GeneratorPickupHeight
local RIG_TAG = Config.Character.Rig.Tag
local FIRE_ROW = "AmbFire"
local PORTAL_ROW = "AmbPortal"
local GENERATOR_ROW = "AmbGenerator"
local LOOP_NAME = "AudioLoop_"

type Emitter = {
	Source: Instance,
	Row: string,
	Position: Vector3,
	Loop: Loop?,
	Gone: RBXScriptConnection?,
}

type Loop = {
	Anchor: Attachment,
	Sounds: { [string]: Sound },
	Sound: Sound?,
	Emitter: Emitter?,
}

type Hammer = {
	Model: Model,
	Time: number,
	Seen: boolean,
}

local AudioWorld = {}

local initialized = false
local animationApi: any = nil
local emitters: { [Instance]: Emitter } = {}
local pads: { [Instance]: Vector3 } = {}
local loops: { Loop } = {}
local hammers: { [Model]: Hammer } = {}
local nextEval = 0
local nextScan = 0
local random = Random.new()
local arenaConnections: { [Instance]: { RBXScriptConnection } } = {}
local strikes = 0

local function positionOf(source: Instance): Vector3?
	if source:IsA("BasePart") then
		return source.Position
	elseif source:IsA("Model") then
		return source:GetPivot().Position
	elseif source:IsA("Attachment") then
		return source.WorldPosition
	end
	return nil
end

local function stopLoop(loop: Loop)
	local emitter = loop.Emitter
	if emitter then
		emitter.Loop = nil
	end
	loop.Emitter = nil
	local sound = loop.Sound
	loop.Sound = nil
	if sound then
		AudioMix.Fade(sound, 0, WORLD.LoopFadeSeconds, function()
			sound:Stop()
		end)
	end
end

local function removeEmitter(source: Instance)
	local emitter = emitters[source]
	if emitter then
		emitters[source] = nil
		if emitter.Gone then
			emitter.Gone:Disconnect()
		end
		local loop = emitter.Loop
		if loop then
			stopLoop(loop)
		end
	end
end

local function addEmitter(source: Instance, row: string)
	if emitters[source] then
		return
	end
	local position = positionOf(source)
	if not position then
		return
	end
	local emitter: Emitter = {
		Source = source,
		Row = row,
		Position = position,
		Loop = nil,
		Gone = nil,
	}
	emitter.Gone = source.AncestryChanged:Connect(function(_, parent)
		if not parent then
			removeEmitter(source)
		end
	end)
	emitters[source] = emitter
	nextEval = 0
end

local function freeLoop(): Loop?
	for _, loop in loops do
		if not loop.Emitter then
			return loop
		end
	end
	return nil
end

local function startLoop(loop: Loop, emitter: Emitter)
	local sound = loop.Sounds[emitter.Row]
	if not sound then
		sound = AudioMix.NewLong(emitter.Row, loop.Anchor)
		loop.Sounds[emitter.Row] = sound
	end
	local chosen = sound :: Sound
	local row = AudioMix.Row(emitter.Row) :: AudioMix.Row
	loop.Anchor.WorldPosition = emitter.Position
	loop.Emitter = emitter
	loop.Sound = chosen
	emitter.Loop = loop
	chosen.Volume = 0
	if not chosen.IsPlaying then
		if chosen.TimeLength > 0 then
			chosen.TimePosition = random:NextNumber(0, chosen.TimeLength) -- so two of one row do not sound as one
		end
		chosen:Play()
	end
	AudioMix.Fade(chosen, row.Volume, WORLD.LoopFadeSeconds)
end

-- The nearest emitters inside their rows' RollMax, up to the limit.
local function evaluate()
	local listener = AudioMix.Listener()
	local ranked: { { Emitter: Emitter, Distance: number } } = {}
	for _, emitter in emitters do
		local row = AudioMix.Row(emitter.Row) :: AudioMix.Row
		local distance = (emitter.Position - listener).Magnitude
		if distance <= (row.RollMax or math.huge) or AudioMix.Broken("LoopsAnyDistance") then
			table.insert(ranked, { Emitter = emitter, Distance = distance })
		end
	end
	table.sort(ranked, function(a, b)
		return a.Distance < b.Distance
	end)
	local keep: { [Emitter]: boolean } = {}
	for index, entry in ranked do
		if index > LIMITS.PlacedLoops then
			break
		end
		keep[entry.Emitter] = true
	end
	for _, loop in loops do
		local emitter = loop.Emitter
		if emitter and not keep[emitter] then
			stopLoop(loop)
		end
	end
	for emitter in keep do
		if not emitter.Loop then
			local loop = freeLoop()
			if loop then
				startLoop(loop, emitter)
			end
		end
	end
end

-- ─── Finding the sources ───────────────────────────────────────────────────

local function onMapPart(d: Instance)
	if d.Name == WORLD.PortalFace and d:IsA("BasePart") then
		addEmitter(d, PORTAL_ROW)
		return
	end
	for _, seed in WORLD.FireSeeds do
		local parent = d.Parent
		if d.Name == seed.Name and parent and parent.Name == seed.Parent then
			CollectionService:AddTag(d, WORLD.FireTag)
		end
	end
end

local function watchMap(map: Instance)
	for _, d in map:GetDescendants() do
		onMapPart(d)
	end
	map.DescendantAdded:Connect(onMapPart)
	map.DescendantRemoving:Connect(function(d)
		if emitters[d] then
			removeEmitter(d)
		end
	end)
end

local function addPad(prop: BasePart)
	if pads[prop] then
		return
	end
	pads[prop] = prop.Position
	local gone: RBXScriptConnection
	gone = prop.AncestryChanged:Connect(function(_, parent)
		if not parent then
			pads[prop] = nil
			gone:Disconnect()
		end
	end)
end

local function onProp(prop: Instance)
	if prop:IsA("BasePart") and string.find(prop.Name, WORLD.GeneratorSuffix) then
		addPad(prop)
		if WORLD.GeneratorLoops then
			addEmitter(prop, GENERATOR_ROW)
		end
	end
end

local function watchArena(arena: Instance)
	local props = arena:WaitForChild(WORLD.PropsName, 10)
	if not props or arenaConnections[arena] then
		return
	end
	for _, child in props:GetChildren() do
		onProp(child)
	end
	arenaConnections[arena] = {
		props.ChildAdded:Connect(onProp),
		props.ChildRemoved:Connect(removeEmitter),
		arena.Destroying:Once(function()
			local list = arenaConnections[arena]
			arenaConnections[arena] = nil
			if list then
				for _, connection in list do
					connection:Disconnect()
				end
			end
		end),
	}
end

local function watchArenas(root: Instance)
	for _, arena in root:GetChildren() do
		task.spawn(watchArena, arena)
	end
	root.ChildAdded:Connect(function(arena)
		task.spawn(watchArena, arena)
	end)
end

-- True when this point is where a generator's pickup could happen.
function AudioWorld.NearGenerator(position: Vector3): boolean
	for _, at in pads do
		local d = position - at
		if
			Vector3.new(d.X, 0, d.Z).Magnitude < PICKUP_RADIUS + AUDIO.Blocks.PickupSlackStuds
			and math.abs(d.Y) < PICKUP_HEIGHT + AUDIO.Blocks.PickupSlackStuds
		then
			return true
		end
	end
	return false
end

-- ─── The keeper's hammer ───────────────────────────────────────────────────

local function scanHammers()
	for _, model in CollectionService:GetTagged(RIG_TAG) do
		if
			model:IsA("Model")
			and not hammers[model]
			and model:GetAttribute(KEEPER.IdleAttribute) == KEEPER.Clip
			and model:IsDescendantOf(workspace)
		then
			hammers[model] = { Model = model, Time = 0, Seen = false }
		end
	end
	for model in hammers do
		if not model:IsDescendantOf(workspace) then
			hammers[model] = nil
		end
	end
end

local function strikeAt(hammer: Hammer, strike: { At: number, Scale: number })
	local prop = hammer.Model:FindFirstChild(KEEPER.Prop, true)
	local position = if prop then positionOf(prop) else nil
	if not position then
		position = hammer.Model:GetPivot().Position
	end
	strikes += 1
	AudioMix.Play(KEEPER.Row, { Source = hammer.Model, Position = position, Scale = strike.Scale })
end

local function stepHammer(hammer: Hammer, dt: number, now: number, listener: Vector3)
	local clip, time, updatedAt = animationApi.BaseClip(hammer.Model)
	local row = AudioMix.Row(KEEPER.Row) :: AudioMix.Row
	local inRange = (hammer.Model:GetPivot().Position - listener).Magnitude
		<= (row.RollMax or math.huge)
	local fresh = clip == KEEPER.Clip
		and type(time) == "number"
		and now - (updatedAt or 0) <= KEEPER.StaleSeconds
	local before = hammer.Time
	local after: number
	local jumped = false
	if fresh then
		after = time
		local ahead = (after - before) % KEEPER.Length
		jumped = hammer.Seen and math.min(ahead, KEEPER.Length - ahead) > KEEPER.ResyncSeconds
	else
		after = (before + dt) % KEEPER.Length
	end
	hammer.Time = after
	if not hammer.Seen or jumped or not inRange then
		hammer.Seen = true
		return
	end
	for _, strike in KEEPER.Strikes do
		local at = strike.At
		if AudioMix.Broken("ClinkLate") then
			at = (at + KEEPER.Length / 4) % KEEPER.Length -- a check's control: not at the strike
		end
		local crossed = if after >= before
			then at > before and at <= after
			else at > before or at <= after
		if crossed then
			strikeAt(hammer, strike)
		end
	end
end

local function step(dt: number)
	local now = os.clock()
	if now >= nextEval then
		nextEval = now + WORLD.EvalSeconds
		evaluate()
	end
	if now >= nextScan then
		nextScan = now + KEEPER.ScanSeconds
		scanHammers()
	end
	local listener = AudioMix.Listener()
	for _, hammer in hammers do
		stepHammer(hammer, dt, now, listener)
	end
end

function AudioWorld.Init(animationPlayer: any)
	if initialized then
		return
	end
	initialized = true
	animationApi = animationPlayer
	for index = 1, LIMITS.PlacedLoops do
		local anchor = Instance.new("Attachment")
		anchor.Name = LOOP_NAME .. index
		anchor.Parent = workspace.Terrain
		loops[index] = { Anchor = anchor, Sounds = {}, Sound = nil, Emitter = nil }
	end
	for _, tagged in CollectionService:GetTagged(WORLD.FireTag) do
		addEmitter(tagged, FIRE_ROW)
	end
	CollectionService:GetInstanceAddedSignal(WORLD.FireTag):Connect(function(tagged)
		addEmitter(tagged, FIRE_ROW)
	end)
	CollectionService:GetInstanceRemovedSignal(WORLD.FireTag):Connect(removeEmitter)
	RunService.Heartbeat:Connect(AudioMix.Timed("World", step))
	task.spawn(function()
		local map = workspace:WaitForChild(WORLD.MapName, 30)
		if map then
			watchMap(map)
		end
	end)
	local arenas = workspace:FindFirstChild(WORLD.ArenasName)
	if arenas then
		watchArenas(arenas)
	else
		local watcher: RBXScriptConnection? = nil
		watcher = workspace.ChildAdded:Connect(function(child)
			if child.Name == WORLD.ArenasName then
				if watcher then
					watcher:Disconnect()
				end
				watchArenas(child)
			end
		end)
	end
end

-- ─── Studio ────────────────────────────────────────────────────────────────

function AudioWorld.Debug(): { [string]: any }
	local rows: { [string]: number } = {}
	local count = 0
	for _, emitter in emitters do
		rows[emitter.Row] = (rows[emitter.Row] or 0) + 1
		count += 1
	end
	local playing: { { [string]: any } } = {}
	local listener = AudioMix.Listener()
	for _, loop in loops do
		local emitter = loop.Emitter
		local sound = loop.Sound
		if emitter and sound then
			table.insert(playing, {
				row = emitter.Row,
				source = emitter.Source.Name,
				playing = sound.IsPlaying,
				volume = sound.Volume,
				distance = (emitter.Position - listener).Magnitude,
			})
		end
	end
	local hammerCount = 0
	for _ in hammers do
		hammerCount += 1
	end
	local loopSounds = 0
	for _, loop in loops do
		for _ in loop.Sounds do
			loopSounds += 1
		end
	end
	local arenas = 0
	for _ in arenaConnections do
		arenas += 1
	end
	local padCount = 0
	for _ in pads do
		padCount += 1
	end
	return {
		arenas = arenas,
		pads = padCount,
		emitters = count,
		rows = rows,
		playing = playing,
		hammers = hammerCount,
		strikes = strikes,
		loopSounds = loopSounds,
	}
end

return AudioWorld
