--!strict
--[[
	StanceService
	=============
	Sprint and crouch (ui/CONTRACT-polish.md). Required only with Theme.Polish.Enabled. Players only: a bot's
	character never has the attribute.

	  Move_Stance (stance: string)  through RateLimiter: "Walk", "Sprint" or "Crouch". Anything else, or a
	                                sender with no living character, is refused with no answer.
	  character attribute Stance    its one writer is here; every client reads it to choose the clips.

	A drawn bow (Config.Combat.Bow) multiplies whatever that gives by DrawSpeedScale and stops a sprint; BowService says
	when, through SetDrawing, and Move_Stance cannot sprint until it ends.

	A landed sprint hit ends the sprint (Release 3 Wave 1, Config.Gameplay.Knockback): CombatService says when, through
	EndSprint, and the client's Stance drops its own sprint when the attribute turns Walk. Move_Stance may sprint again.

	WalkSpeed is the class speed times the stance's multiplier. The class speed is whatever another writer last
	put there (CharacterService on a new body, LoadoutService at each match spawn, a harness pin), seen through
	the property's change, so those writers need not know a stance exists. A new life is a new character, so a
	respawn, a match start and the hub all begin at Walk. The chest cutscene is the client's: Stance asks for Walk.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Server = script.Parent.Parent
local Participant = require(Server:WaitForChild("Participant"))
local RateLimiter = require(Server:WaitForChild("RateLimiter"))

local STANCE = Config.Stance
local LOADOUT = Config.Meta.Loadout
local DRAW_SPEED_SCALE = Config.Combat.Bow.DrawSpeedScale
local REMOTE = "Move_Stance"
local WALK = "Walk"
local SPRINT = "Sprint"
local CROUCH = "Crouch"
local ACCEPTED: { [string]: boolean } = { [WALK] = true, [SPRINT] = true, [CROUCH] = true }
local HUMANOID_WAIT_SECONDS = 5

type State = {
	Character: Model,
	Humanoid: Humanoid,
	Stance: string,
	ClassSpeed: number,
	Written: number,
	Drawing: boolean,
	Connections: { RBXScriptConnection },
}

local StanceService = {}

local states: { [Player]: State } = {}
local initialized = false

local function stanceSpeed(state: State): number
	if state.Stance == SPRINT then
		return math.clamp(
			state.ClassSpeed * STANCE.SprintMult,
			LOADOUT.WalkSpeedMin,
			STANCE.MaxSpeed
		)
	elseif state.Stance == CROUCH then
		return math.clamp(state.ClassSpeed * STANCE.CrouchMult, STANCE.MinSpeed, STANCE.MaxSpeed)
	end
	return state.ClassSpeed
end

local function speedOf(state: State): number
	return stanceSpeed(state) * (if state.Drawing then DRAW_SPEED_SCALE else 1)
end

local function writeSpeed(state: State)
	local speed = speedOf(state)
	state.Written = speed -- before the write, so a change signal of any timing recognises it
	state.Humanoid.WalkSpeed = speed
	state.Written = state.Humanoid.WalkSpeed -- what the engine stored
end

local function setStance(state: State, stance: string)
	if state.Stance ~= stance then
		state.Stance = stance
		state.Character:SetAttribute(STANCE.Attribute, stance)
		writeSpeed(state)
	end
end

local function unbind(player: Player)
	local state = states[player]
	if state then
		for _, connection in state.Connections do
			connection:Disconnect()
		end
		states[player] = nil
	end
end

local function bind(player: Player, character: Model)
	unbind(player)
	local humanoid = character:WaitForChild("Humanoid", HUMANOID_WAIT_SECONDS)
	if not humanoid or not humanoid:IsA("Humanoid") or player.Character ~= character then
		return
	end
	unbind(player)
	local state: State = {
		Character = character,
		Humanoid = humanoid,
		Stance = WALK,
		ClassSpeed = humanoid.WalkSpeed,
		Written = humanoid.WalkSpeed,
		Drawing = false,
		Connections = {},
	}
	states[player] = state
	character:SetAttribute(STANCE.Attribute, WALK)
	table.insert(
		state.Connections,
		humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if math.abs(humanoid.WalkSpeed - state.Written) > STANCE.SpeedEpsilon then
				state.ClassSpeed = humanoid.WalkSpeed
				writeSpeed(state)
			end
		end)
	)
	table.insert(
		state.Connections,
		humanoid.Died:Connect(function()
			setStance(state, WALK)
		end)
	)
end

-- The remote's handler: the client sends only the name of a stance, and the server works out the speed.
function StanceService.Request(player: Player, stance: unknown)
	if not RateLimiter.Allow(player, REMOTE) then
		return
	end
	if type(stance) ~= "string" or not ACCEPTED[stance] then
		return
	end
	local state = states[player]
	if not state or state.Humanoid.Health <= 0 or (state.Drawing and stance == SPRINT) then
		return
	end
	setStance(state, stance)
end

-- A drawn bow on or off. Bots have no state here: a bot stands still to shoot.
function StanceService.SetDrawing(player: any, on: boolean)
	local state = states[player]
	if not state or state.Drawing == on then
		return
	end
	state.Drawing = on
	if on and state.Stance == SPRINT then
		state.Stance = WALK
		state.Character:SetAttribute(STANCE.Attribute, WALK)
	end
	writeSpeed(state)
end

-- A sprint hit that landed (CombatService, only with Config.Gameplay.Knockback on): back to Walk, attribute and speed.
-- Bots have no state here, and a stance that is not Sprint is left as it is.
function StanceService.EndSprint(player: any)
	local state = states[player]
	if state and state.Stance == SPRINT then
		setStance(state, WALK)
	end
end

local function watch(player: Player)
	player.CharacterAdded:Connect(function(character)
		bind(player, character)
	end)
	player.CharacterRemoving:Connect(function(character)
		local state = states[player]
		if state and state.Character == character then
			unbind(player)
		end
	end)
	local character = player.Character
	if character then
		task.spawn(bind, player, character)
	end
end

function StanceService.Init()
	if initialized then
		return
	end
	initialized = true
	Net.Get(REMOTE).OnServerEvent:Connect(StanceService.Request)
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Participant.OnRemoving(function(p)
		if Participant.IsPlayer(p) then
			unbind(p)
		end
	end)
end

return StanceService
