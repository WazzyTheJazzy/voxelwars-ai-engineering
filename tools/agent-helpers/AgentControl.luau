--!strict
-- AgentControl — last-resort movement helpers for the computer-player.
--
-- The computer-player moves through the Studio MCP's own input simulation
-- (character_navigation, user_keyboard_input, user_mouse_input). This module
-- exists for the cases those cannot cover — a character wedged in geometry, a
-- test that needs the player at a checkpoint without walking the whole map —
-- and every use of it must be reported as a fallback, because a play-test that
-- teleports past a broken door has not tested the door.
--
-- Installed at ServerStorage.AgentHelpers.AgentControl for play-tests only, and
-- removed before staging (scripts/Uninstall.luau). Studio-only by construction.
--
--   execute_luau  datamodel_type = "Server"
--   return require(game.ServerStorage.AgentHelpers.AgentControl).teleport("Player1", Vector3.new(0, 5, 0))
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MOVE_TIMEOUT_SECONDS = 15
local ARRIVE_DISTANCE = 4

local Control = {}

local log: { string } = {}

local function assertStudio()
	if not RunService:IsStudio() then
		error("AgentControl is Studio-only tooling and must not exist in a published place")
	end
end

local function note(message: string)
	table.insert(log, message)
	print("[AgentControl] " .. message)
end

local function playerNames(): string
	local names = {}
	for _, p in Players:GetPlayers() do
		table.insert(names, p.Name)
	end
	return table.concat(names, ", ")
end

local function findPlayer(name: string): Player
	local player = Players:FindFirstChild(name)
	if not player or not player:IsA("Player") then
		error(string.format("no player named %s; players: %s", name, playerNames()))
	end
	return player
end

local function resolveTarget(target: Vector3 | string): Vector3
	if typeof(target) == "Vector3" then
		return target
	end
	local inst: Instance? = Workspace
	for part in string.gmatch(target, "[^%.]+") do
		if part ~= "game" and part ~= "Workspace" then
			inst = inst and inst:FindFirstChild(part)
		end
	end
	if not inst then
		error("target path not found under Workspace: " .. target)
	end
	if inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		return inst:GetPivot().Position
	end
	error(string.format("target %s is a %s, not a BasePart or Model", target, inst.ClassName))
end

local function rootOf(player: Player): BasePart
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		error(player.Name .. " has no character yet")
	end
	return root
end

local function humanoidOf(player: Player): Humanoid
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		error(player.Name .. " has no Humanoid")
	end
	return humanoid
end

--- Where a player is, and how far from a target. Read-only.
function Control.distance(playerName: string, target: Vector3 | string): number
	assertStudio()
	local root = rootOf(findPlayer(playerName))
	return (resolveTarget(target) - root.Position).Magnitude
end

--- Move to `target` with Humanoid:MoveTo, re-issued until arrival or timeout.
--- Returns the final distance. Prefer the MCP's character_navigation.
function Control.moveTo(playerName: string, target: Vector3 | string, timeout: number?): number
	assertStudio()
	local player = findPlayer(playerName)
	local root = rootOf(player)
	local humanoid = humanoidOf(player)
	local goal = resolveTarget(target)
	local deadline = os.clock() + (timeout or MOVE_TIMEOUT_SECONDS)
	note(string.format("moveTo %s -> %s (fallback movement)", playerName, tostring(goal)))
	while os.clock() < deadline do
		humanoid:MoveTo(goal)
		local distance = (goal - root.Position).Magnitude
		if distance <= ARRIVE_DISTANCE then
			return distance
		end
		task.wait(0.2)
	end
	return (goal - root.Position).Magnitude
end

--- Teleport a player's character. Fallback only; always reported.
function Control.teleport(playerName: string, target: Vector3 | string): Vector3
	assertStudio()
	local player = findPlayer(playerName)
	local character = player.Character
	if not character then
		error(playerName .. " has no character yet")
	end
	local goal = resolveTarget(target) + Vector3.new(0, 3, 0)
	character:PivotTo(CFrame.new(goal))
	note(
		string.format(
			"teleport %s -> %s (fallback; the path to here was NOT tested)",
			playerName,
			tostring(goal)
		)
	)
	return goal
end

--- Respawn a stuck character.
function Control.resetCharacter(playerName: string): boolean
	assertStudio()
	local player = findPlayer(playerName)
	player:LoadCharacter()
	note("resetCharacter " .. playerName)
	return true
end

--- Change WalkSpeed for the rest of the session (e.g. to speed up a long walk).
function Control.setWalkSpeed(playerName: string, speed: number): number
	assertStudio()
	local humanoid = humanoidOf(findPlayer(playerName))
	humanoid.WalkSpeed = speed
	note(string.format("setWalkSpeed %s = %d", playerName, speed))
	return speed
end

--- Every fallback action taken this session, for the play-test report.
function Control.log(): { string }
	return table.clone(log)
end

return Control
