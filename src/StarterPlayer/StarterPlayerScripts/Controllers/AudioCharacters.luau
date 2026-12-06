--!strict
--[[
	AudioCharacters (client)
	========================
	What a character's body sounds like: steps, jump, landing, hurt, death and the item coming out. Required only with
	Theme.Polish.Enabled. Everything comes from what any client already sees (position, velocity, health, Stance and the
	HeldItem part), so nothing here takes a remote. Sounds react to what happened and decide nothing.

	R2-S10-FEEL: a character wearing a kit cape (a Cosmetic_Cape Model with a KitKey, so KitAssets on) flaps it once
	(Audio.Character.FlapRow) as it starts a sprint on the ground at FlapMinSpeed or more: players and bots, hub and
	match. The row's Gap holds it to one a second per character; a spawn or teleport is quiet. FlapDue is the rule.

	Own character: Humanoid.FloorMaterial and state. Any other, bots too: a ray down, because a Humanoid this client does
	not simulate says little about its floor. A character past HearStuds is not worked out at all. A character's own
	Hitbox and the others never count as floor.

	A step comes every StrideStuds of real distance, a different row of the floor's family from the last. Nothing in the
	air. A teleport or a spawn makes no step and no landing.

	This also silences the engine's default character sounds, which these rows replace. Only here, so with Polish off a
	character sounds as it always has.

	API: Init(hotbar), List() -> tracked characters, Models() -> their models, Debug(), FlapDue(was, now, kitCape,
	quiet), KitCape(model).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))

local player = Players.LocalPlayer
local AUDIO = Config.Audio :: { [string]: any }
local CHAR = AUDIO.Character
local BLOCKS = AUDIO.Blocks
local ANIM = Config.Anim
local RIG_TAG = Config.Character.Rig.Tag
local STANCE = Config.Stance.Attribute
local IDLE_ATTRIBUTE = AUDIO.World.Keeper.IdleAttribute
local HELD_NAME = "HeldItem"
local HELD_ATTRIBUTE = "Item"
local SPRINT, CROUCH = "Sprint", "Crouch"
local CAPE_NAME = Theme.Wardrobe.Wear.CapeName -- R2-S10-FEEL: Shared.Wear's worn cape
local KIT_KEY = Theme.KitArt.Attributes.Key

export type Tracked = {
	Model: Model,
	Humanoid: Humanoid?,
	Root: BasePart?,
	Stride: number,
	Moving: boolean,
	LastStep: string?,
	InAir: boolean,
	PeakFall: number,
	Health: number?,
	Dead: boolean,
	SpawnAt: number,
	HurtAt: number,
	NextRay: number,
	Grounded: boolean,
	Material: string?,
	LastPos: Vector3?,
	Held: string?,
	HeldSeen: boolean,
	NextHeld: number,
	Engine: RBXScriptConnection?,
	Sprinting: boolean, -- R2-S10-FEEL: at a grounded sprint last step, for the cape flap's rising edge
}

local AudioCharacters = {}

local tracked: { [Model]: Tracked } = {}
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true
local random = Random.new()
local initialized = false
local ownHeld: string? = nil
local ownHeldSeen = false
local engineScript: BaseScript? = nil
local engineOn = false -- a check's control

local function refilter()
	local list: { Instance } = {}
	for model in tracked do
		table.insert(list, model)
	end
	rayParams.FilterDescendantsInstances = list
end

local function silenceSound(sound: Instance)
	if sound:IsA("Sound") and CHAR.EngineSounds[sound.Name] then
		if not engineOn then
			sound.Volume = 0
			sound:Stop()
		end
	end
end

local function refresh(t: Tracked)
	local model = t.Model
	if not t.Humanoid then
		t.Humanoid = model:FindFirstChildOfClass("Humanoid")
	end
	if not t.Root then
		local root = model:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			t.Root = root
			for _, child in root:GetChildren() do
				silenceSound(child)
			end
			t.Engine = root.ChildAdded:Connect(silenceSound)
		end
	end
end

local function track(model: Instance)
	if not model:IsA("Model") or tracked[model] or not model:IsDescendantOf(workspace) then
		return
	end
	local t: Tracked = {
		Model = model,
		Humanoid = nil,
		Root = nil,
		Stride = 0,
		Moving = false,
		LastStep = nil,
		InAir = false,
		PeakFall = 0,
		Health = nil,
		Dead = false,
		SpawnAt = os.clock(),
		HurtAt = 0,
		NextRay = 0,
		Grounded = true,
		Material = nil,
		LastPos = nil,
		Held = nil,
		HeldSeen = false,
		NextHeld = 0,
		Engine = nil,
		Sprinting = false,
	}
	tracked[model] = t
	refilter()
	refresh(t)
end

local function untrack(model: Instance)
	local t = if model:IsA("Model") then tracked[model] else nil
	if t then
		if t.Engine then
			t.Engine:Disconnect()
		end
		tracked[t.Model] = nil
		refilter()
	end
end

local function playAt(t: Tracked, key: string, own: boolean, position: Vector3, scale: number?)
	AudioMix.Play(key, { Source = t.Model, Position = position, Self = own, Scale = scale })
end

-- The floor's family, from a Material name.
local function familyOf(material: string?): string
	return if material
		then BLOCKS.FamiliesByMaterial[material] or BLOCKS.FamilyFallback
		else BLOCKS.FamilyFallback
end

local function playStep(t: Tracked, own: boolean, stance: any, position: Vector3)
	if AudioMix.Broken("StepWrong") then
		playAt(t, CHAR.StepRows[BLOCKS.FamilyFallback][1], own, position) -- a check's control: any floor, the one row
		return
	end
	local rows = CHAR.StepRows[familyOf(t.Material)]
	local key = rows[random:NextInteger(1, #rows)]
	if key == t.LastStep and #rows > 1 then
		local index = (table.find(rows, key) :: number) % #rows + 1
		key = rows[index]
	end
	t.LastStep = key
	local scale = if type(stance) == "string" then CHAR.StepScale[stance] else nil
	playAt(t, key, own, position + Vector3.new(0, -CHAR.GroundRayStuds + 1, 0), scale)
end

-- Sets t.Grounded and t.Material.
local function readGround(
	t: Tracked,
	own: boolean,
	humanoid: Humanoid,
	root: BasePart,
	vy: number,
	now: number
)
	if own then
		local floor = humanoid.FloorMaterial
		local state = humanoid:GetState()
		t.Grounded = floor ~= Enum.Material.Air
			and state ~= Enum.HumanoidStateType.Jumping
			and state ~= Enum.HumanoidStateType.Freefall
		t.Material = floor.Name
	elseif now >= t.NextRay then
		t.NextRay = now + CHAR.GroundRaySeconds
		local hit =
			workspace:Raycast(root.Position, Vector3.new(0, -CHAR.GroundRayStuds, 0), rayParams)
		t.Grounded = hit ~= nil and math.abs(vy) <= ANIM.JumpVy
		if hit then
			t.Material = hit.Material.Name
		end
	end
end

-- R2-S10-FEEL: a kit cape is a Cosmetic_Cape Model carrying a string KitKey; a voxel cape never is.
function AudioCharacters.KitCape(model: Instance): boolean
	local cape = model:FindFirstChild(CAPE_NAME)
	return cape ~= nil and cape:IsA("Model") and type(cape:GetAttribute(KIT_KEY)) == "string"
end

-- R2-S10-FEEL: whether a step plays the cape flap: KitAssets on, the rising edge of a grounded sprint, a kit cape (or
-- the FlapEverySprint control), and not in a spawn's quiet.
function AudioCharacters.FlapDue(
	was: boolean,
	now: boolean,
	kitCape: boolean,
	quiet: boolean
): boolean
	return KitAssets.Enabled()
		and now
		and not was
		and (kitCape or AudioMix.Broken("FlapEverySprint"))
		and not quiet
end

local function stepOne(t: Tracked, dt: number, now: number, listener: Vector3)
	local model = t.Model
	if model:GetAttribute(IDLE_ATTRIBUTE) ~= nil then
		t.Sprinting = false
		return -- a keeper stands where it stands
	end
	refresh(t)
	local humanoid, root = t.Humanoid, t.Root
	if not humanoid or not root then
		t.Sprinting = false
		return
	end
	local own = model == player.Character
	local position = root.Position
	local health = humanoid.Health
	local before = t.Health
	t.Health = health
	if before and health < before - CHAR.HealthEpsilon and not t.Dead then
		if health <= 0 then
			t.Dead = true
			playAt(t, "Death", own, position)
		else
			t.HurtAt = now
			playAt(t, "Hurt", own, position)
		end
	end
	if health <= 0 then
		t.Dead = true
		t.Sprinting = false
		return
	elseif t.Dead then
		t.Dead = false
		t.SpawnAt = now
	end
	if not own and (position - listener).Magnitude > CHAR.HearStuds then
		t.InAir, t.Moving, t.Stride, t.PeakFall = false, false, 0, 0
		t.LastPos = position
		t.Sprinting = false
		return
	end
	local last = t.LastPos
	t.LastPos = position
	if last and (position - last).Magnitude > CHAR.TeleportStuds then
		t.SpawnAt = now
		t.InAir, t.Moving, t.Stride, t.PeakFall = false, false, 0, 0
	end
	local quiet = now - t.SpawnAt < CHAR.SpawnQuietSeconds
	local velocity = root.AssemblyLinearVelocity
	readGround(t, own, humanoid, root, velocity.Y, now)
	if not t.Grounded then
		if not t.InAir then
			t.InAir = true
			t.PeakFall = 0
			-- A knockback throws a character up as a jump does, but makes no jump sound.
			local jumping = if own
				then humanoid:GetState() == Enum.HumanoidStateType.Jumping
				else velocity.Y > ANIM.JumpVy and now - t.HurtAt > CHAR.KnockQuietSeconds
			if jumping and not quiet then
				playAt(t, "Jump", own, position)
			end
		end
		t.PeakFall = math.max(t.PeakFall, -velocity.Y)
		if not AudioMix.Broken("StepWrong") then
			t.Moving, t.Stride = false, 0
			t.Sprinting = false
			return
		end
	end
	if t.InAir then
		t.InAir = false
		if not quiet then
			if t.PeakFall >= CHAR.LandHardFall then
				playAt(t, "LandHard", own, position)
			elseif t.PeakFall >= CHAR.LandSoftFall then
				playAt(t, "LandSoft", own, position)
			end
		end
		t.PeakFall = 0
	end
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	if speed < CHAR.MinSpeed then
		t.Moving, t.Stride = false, 0
		t.Sprinting = false
		return
	end
	local stance = model:GetAttribute(STANCE)
	-- R2-S10-FEEL: the cape flap on a sprint's rising edge; the cape is looked at only then.
	local sprinting = t.Grounded and stance == SPRINT and speed >= CHAR.FlapMinSpeed
	if
		sprinting
		and not t.Sprinting
		and AudioCharacters.FlapDue(t.Sprinting, sprinting, AudioCharacters.KitCape(model), quiet)
	then
		playAt(t, CHAR.FlapRow, own, position)
	end
	t.Sprinting = sprinting
	local strides = CHAR.StrideStuds
	local stride = if stance == CROUCH
		then strides.Crouch
		elseif stance == SPRINT then strides.Sprint
		elseif speed >= ANIM.RunSpeed then strides.Run
		else strides.Walk
	if AudioMix.Broken("StepWrong") then
		stride /= 2
	end
	if not t.Moving then
		t.Moving = true
		t.Stride = stride * CHAR.FirstStepAt
	end
	t.Stride += speed * dt
	if t.Stride >= stride then
		t.Stride = math.min(t.Stride - stride, stride)
		if not quiet then
			playStep(t, own, stance, position)
		end
	end
end

-- What another character holds is the part the server put in its hand.
local function stepHeld(t: Tracked, now: number, listener: Vector3)
	if t.Model == player.Character or now < t.NextHeld then
		return
	end
	t.NextHeld = now + CHAR.HeldPollSeconds
	local root = t.Root
	if not root then
		return
	end
	local held = t.Model:FindFirstChild(HELD_NAME)
	local value = if held then held:GetAttribute(HELD_ATTRIBUTE) else nil
	local id = if type(value) == "string" then value else nil
	if
		t.HeldSeen
		and id ~= t.Held
		and id
		and (root.Position - listener).Magnitude <= CHAR.HearStuds
	then
		local item = (Items :: any)[id]
		local key = if type(item) == "table" then CHAR.EquipRows[item.Kind] else nil
		if key and now - t.SpawnAt >= CHAR.EquipQuietSeconds then
			playAt(t, key, false, root.Position)
		end
	end
	t.Held = id
	t.HeldSeen = true
end

local function step(dt: number)
	local now = os.clock()
	local listener = AudioMix.Listener()
	for _, t in tracked do
		stepOne(t, dt, now, listener)
		stepHeld(t, now, listener)
	end
end

local function ownEquip(hotbar: any)
	local id = hotbar.GetSelected()
	if ownHeldSeen and id == ownHeld then
		return
	end
	local seen = ownHeldSeen
	ownHeld = id
	ownHeldSeen = true
	if not seen or not id then
		return
	end
	local item = (Items :: any)[id]
	local key = if type(item) == "table" then CHAR.EquipRows[item.Kind] else nil
	local character = player.Character
	local t = if character then tracked[character] else nil
	if key and (not t or os.clock() - t.SpawnAt >= CHAR.EquipQuietSeconds) then
		AudioMix.Play(key, { Source = character, Self = true })
	end
end

-- The engine's script makes a Sound of each name on every player's root. Disabled, it plays none, and Volume 0 covers
-- anything it had already started.
local function silenceEngine()
	local scripts = player:WaitForChild("PlayerScripts")
	local found = scripts:WaitForChild(CHAR.EngineScript, CHAR.EngineWaitSeconds)
	if found and found:IsA("BaseScript") then
		engineScript = found
		found.Enabled = false
	end
	for _, t in tracked do
		local root = t.Root
		if root then
			for _, child in root:GetChildren() do
				silenceSound(child)
			end
		end
	end
end

function AudioCharacters.List(): { [Model]: Tracked }
	return tracked
end

function AudioCharacters.Models(): { Instance }
	local list: { Instance } = {}
	for model in tracked do
		table.insert(list, model)
	end
	return list
end

function AudioCharacters.Init(hotbar: any)
	if initialized then
		return
	end
	initialized = true
	for _, model in CollectionService:GetTagged(RIG_TAG) do
		track(model)
	end
	CollectionService:GetInstanceAddedSignal(RIG_TAG):Connect(track)
	CollectionService:GetInstanceRemovedSignal(RIG_TAG):Connect(untrack)
	RunService.Heartbeat:Connect(AudioMix.Timed("Characters", step))
	hotbar.Changed:Connect(function()
		ownEquip(hotbar)
	end)
	task.spawn(silenceEngine)
end

-- ─── Studio ────────────────────────────────────────────────────────────────

-- A check's control: the engine's script back on, as with Polish off.
function AudioCharacters._EngineOn(on: boolean)
	assert(RunService:IsStudio(), "AudioCharacters._EngineOn is Studio only")
	engineOn = on
	if engineScript then
		engineScript.Enabled = on
	end
	if not on then
		for _, t in tracked do
			local root = t.Root
			if root then
				for _, child in root:GetChildren() do
					silenceSound(child)
				end
			end
		end
	end
end

function AudioCharacters.Debug(): { [string]: any }
	local count = 0
	local engine: { [string]: { [string]: any } } = {}
	local character = player.Character
	local t = if character then tracked[character] else nil
	for _ in tracked do
		count += 1
	end
	local root = t and t.Root
	if root then
		for _, child in root:GetChildren() do
			if child:IsA("Sound") and CHAR.EngineSounds[child.Name] then
				engine[child.Name] = {
					playing = child.IsPlaying,
					volume = child.Volume,
					loudness = child.PlaybackLoudness,
				}
			end
		end
	end
	return {
		tracked = count,
		sprinting = t and t.Sprinting,
		grounded = t and t.Grounded,
		material = t and t.Material,
		inAir = t and t.InAir,
		engine = engine,
		engineScript = engineScript ~= nil and engineScript.Enabled,
		engineFound = engineScript ~= nil,
	}
end

return AudioCharacters
