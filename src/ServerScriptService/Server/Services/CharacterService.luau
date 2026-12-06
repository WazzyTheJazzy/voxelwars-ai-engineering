--!strict
--[[
	CharacterService
	================
	Manual character spawning (CharacterAutoLoads is off), Minecraft-style
	movement tuning, death routing and void kills, for players and bots alike.
	Everyone is the blocky rig: Init installs StarterPlayer.StarterCharacter
	(CharacterRig) before any spawn and strips avatar instances for the first
	Rig.StripSeconds. On death the Death cue plays; a non-void body is anchored
	where it fell while clients play it.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local AnimationCues = require(script.Parent:WaitForChild("AnimationCues"))

type Participant = Participant.Participant

local CharacterService = {}

local spawnTokens: { [any]: number } = {}
local deathCause: { [any]: string } = {}
local wired: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local onDied: ((Participant, Model) -> ())? = nil
local killYFor: ((Participant) -> number?)? = nil

local JUMP_HEIGHT = Config.Character.JumpHeight
local WALK_SPEED = Config.Character.WalkSpeed
local BOT_WALK_SPEED = Config.Bots.WalkSpeed
local SPAWN_LIFT = Config.Character.SpawnLift
local HUMANOID_WAIT_SECONDS = 5
local RIG = Config.Character.Rig
local STRIP_CLASSES: { [string]: boolean } = {}
for _, className in RIG.StripClasses do
	STRIP_CLASSES[className] = true
end

-- Avatar pieces never belong on the blocky rig (defence in depth: appearance loading is off).
local function isAvatarPiece(inst: Instance): boolean
	if STRIP_CLASSES[inst.ClassName] then
		return true
	end
	return inst:IsA("Decal")
		and inst.Name == "face"
		and inst.Parent ~= nil
		and inst.Parent.Name == "Head"
end

local function stripAvatar(character: Model)
	for _, inst in character:GetDescendants() do
		if isAvatarPiece(inst) then
			inst:Destroy()
		end
	end
	local watch = character.DescendantAdded:Connect(function(inst)
		if isAvatarPiece(inst) then
			task.defer(function()
				inst:Destroy()
			end)
		end
	end)
	task.delay(RIG.StripSeconds, function()
		watch:Disconnect()
	end)
end

local function setupCharacter(p: Participant, character: Model)
	if wired[character] then
		return -- Spawn and CharacterAdded can both reach a new character
	end
	wired[character] = true
	local humanoid = if Participant.IsBot(p)
		then character:FindFirstChildOfClass("Humanoid")
		else character:WaitForChild("Humanoid", HUMANOID_WAIT_SECONDS)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	stripAvatar(character)
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = JUMP_HEIGHT
	humanoid.WalkSpeed = if Participant.IsBot(p) then BOT_WALK_SPEED else WALK_SPEED
	humanoid.BreakJointsOnDeath = false
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		humanoid.HipHeight = RIG.HipHeight
	end
	local handled = false
	local function onDeath()
		if handled then
			return
		end
		handled = true
		AnimationCues.Cue(p, "Death")
		-- A dead body is scenery: no collision, no clicks, no shots, no placement block.
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		if deathCause[p] ~= "void" then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.Anchored = true
			end
		end
		if onDied then
			onDied(p, character)
		end
	end
	humanoid.Died:Once(onDeath)
	-- Died does not reach a handler connected after it fired: a kill before this line would be missed.
	if humanoid.Health <= 0 then
		onDeath()
	end
end

--[[
	Loads a fresh character and places it at `cframe`. Yields for players.
	Returns the character, or nil if a newer spawn request superseded this one.
]]
function CharacterService.Spawn(p: Participant, cframe: CFrame): Model?
	local token = (spawnTokens[p] or 0) + 1
	spawnTokens[p] = token
	deathCause[p] = nil -- a new life starts with no cause
	if not Participant.IsPresent(p) then
		return nil
	end
	if Participant.IsBot(p) then
		local bot = p :: Participant.Bot
		if not bot:LoadCharacter() then
			return nil
		end
		local created = bot.Character
		if created then
			setupCharacter(p, created)
		end
	else
		(p :: Player):LoadCharacter()
		-- PlayerAdded's handlers run in no promised order. Lobby's can load the first character, with no
		-- yield, before ours has connected CharacterAdded, and that life would get no tuning or Died route.
		local loaded = (p :: Player).Character
		if loaded then
			setupCharacter(p, loaded)
		end
	end
	if spawnTokens[p] ~= token or not Participant.IsPresent(p) then
		return nil
	end
	local character = Participant.Character(p)
	if not character then
		return nil
	end
	character:PivotTo(cframe + Vector3.new(0, SPAWN_LIFT, 0))
	local root = Participant.Root(p)
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
	end
	return character
end

-- Cancels pending spawns and removes the character (used for spectators).
function CharacterService.Despawn(p: Participant)
	spawnTokens[p] = (spawnTokens[p] or 0) + 1
	if Participant.IsBot(p) then
		(p :: Participant.Bot):DestroyCharacter()
		return
	end
	local player = p :: Player
	local character = player.Character
	if character then
		character:Destroy()
		player.Character = nil
	end
end

function CharacterService.IsAlive(p: Participant): boolean
	return Participant.Humanoid(p) ~= nil
end

function CharacterService.GetRoot(p: Participant): BasePart?
	return Participant.Root(p)
end

function CharacterService.Kill(p: Participant)
	local humanoid = Participant.Humanoid(p)
	if humanoid then
		humanoid.Health = 0
	end
end

function CharacterService.Heal(p: Participant, amount: number)
	local humanoid = Participant.Humanoid(p)
	if humanoid then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
	end
end

-- Returns and clears how the participant last died: "void" or "damage".
function CharacterService.TakeDeathCause(p: Participant): string
	local cause = deathCause[p]
	deathCause[p] = nil
	return cause or "damage"
end

function CharacterService.Init(h: {
	OnDied: (Participant, Model) -> (),
	KillY: (Participant) -> number?,
})
	onDied = h.OnDied
	killYFor = h.KillY
	CharacterRig.InstallStarterCharacter()
	Players.CharacterAutoLoads = false

	Players.PlayerAdded:Connect(function(player)
		player.CanLoadCharacterAppearance = false
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end)
	for _, player in Players:GetPlayers() do
		-- Already here: they took the StarterPlayer default before Install changed it.
		player.CanLoadCharacterAppearance = false
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end
	Participant.OnRemoving(function(p)
		spawnTokens[p] = nil
		deathCause[p] = nil
	end)

	-- Void check (players and bots)
	task.spawn(function()
		while true do
			task.wait(Config.Character.VoidCheckInterval)
			for _, p in Participant.All() do
				local root = Participant.Root(p)
				local killY = killYFor and killYFor(p)
				if root and killY and root.Position.Y < killY and Participant.Humanoid(p) then
					deathCause[p] = "void"
					CharacterService.Kill(p)
				end
			end
		end
	end)
end

return CharacterService
