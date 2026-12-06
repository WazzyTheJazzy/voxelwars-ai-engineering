--!strict
-- GameStateBridge — what the computer-player "sees".
--
-- A ModuleScript the Game Master installs at ServerStorage.AgentHelpers.GameStateBridge
-- for play-tests (scripts/build-install.mjs emits the execute_luau chunk). The
-- computer-player agent queries it from the SERVER datamodel of a running play
-- session:
--
--   execute_luau  datamodel_type = "Server"
--   return require(game.ServerStorage.AgentHelpers.GameStateBridge).snapshotJson()
--
-- It never sends anything anywhere (no HttpService, no localhost bridge), never
-- moves anything, and refuses to run outside Studio. It is removed before staging
-- (scripts/Uninstall.luau). Keep every read cheap: it runs many times per session.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LogService = game:GetService("LogService")

local INTERACTABLE_RADIUS = 60 -- studs around the player to report prompts/buttons
local MAX_INTERACTABLES = 25
local MAX_MARKERS = 40
local MAX_ERRORS = 20
local MARKER_TAGS = { "AgentMarker", "Goal", "Checkpoint", "Interactable" }

export type Vec = { x: number, y: number, z: number }
export type PlayerState = {
	name: string,
	userId: number,
	position: Vec?,
	lookVector: Vec?,
	health: number?,
	maxHealth: number?,
	isAlive: boolean,
	humanoidState: string?,
	walkSpeed: number?,
	tools: { string },
	equipped: string?,
	attributes: { [string]: any },
	leaderstats: { [string]: any },
}
export type Interactable = {
	path: string,
	className: string,
	position: Vec?,
	distance: number?,
	promptText: string?,
	tags: { string },
}
export type Snapshot = {
	format: string,
	timestamp: number,
	clock: number,
	placeId: number,
	players: { PlayerState },
	interactables: { Interactable },
	markers: { { path: string, tags: { string }, position: Vec? } },
	gameAttributes: { replicatedStorage: { [string]: any }, workspace: { [string]: any } },
	recentErrors: { string },
}

local Bridge = {}

local recentErrors: { string } = {}
local errorConnection: RBXScriptConnection? = nil

local function assertStudio()
	if not RunService:IsStudio() then
		error("GameStateBridge is Studio-only tooling and must not exist in a published place")
	end
end

local function vec(v: Vector3?): Vec?
	if not v then
		return nil
	end
	return {
		x = math.round(v.X * 10) / 10,
		y = math.round(v.Y * 10) / 10,
		z = math.round(v.Z * 10) / 10,
	}
end

local function positionOf(inst: Instance): Vector3?
	if inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		local ok, cf = pcall(function()
			return inst:GetPivot()
		end)
		return ok and cf.Position or nil
	elseif inst:IsA("Attachment") then
		return inst.WorldPosition
	end
	local parent = inst.Parent
	if parent then
		return positionOf(parent)
	end
	return nil
end

local function serializable(value: any): any
	local t = typeof(value)
	if t == "Vector3" then
		return vec(value)
	elseif t == "Color3" then
		return { r = value.R, g = value.G, b = value.B }
	elseif t == "CFrame" then
		return vec(value.Position)
	elseif t == "Instance" then
		return value:GetFullName()
	elseif t == "EnumItem" then
		return value.Name
	elseif t == "number" or t == "string" or t == "boolean" then
		return value
	end
	return tostring(value)
end

local function attributesOf(inst: Instance): { [string]: any }
	local out = {}
	for k, v in inst:GetAttributes() do
		out[k] = serializable(v)
	end
	return out
end

local function playerState(player: Player): PlayerState
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local tools = {}
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then
		for _, tool in backpack:GetChildren() do
			if tool:IsA("Tool") then
				table.insert(tools, tool.Name)
			end
		end
	end
	local equipped = character and character:FindFirstChildOfClass("Tool")
	local leaderstats = {}
	local statsFolder = player:FindFirstChild("leaderstats")
	if statsFolder then
		for _, stat in statsFolder:GetChildren() do
			if stat:IsA("ValueBase") then
				leaderstats[stat.Name] = serializable((stat :: any).Value)
			end
		end
	end
	return {
		name = player.Name,
		userId = player.UserId,
		position = root and root:IsA("BasePart") and vec(root.Position) or nil,
		lookVector = root and root:IsA("BasePart") and vec(root.CFrame.LookVector) or nil,
		health = humanoid and humanoid.Health or nil,
		maxHealth = humanoid and humanoid.MaxHealth or nil,
		isAlive = humanoid ~= nil and humanoid.Health > 0,
		humanoidState = humanoid and humanoid:GetState().Name or nil,
		walkSpeed = humanoid and humanoid.WalkSpeed or nil,
		tools = tools,
		equipped = equipped and equipped.Name or nil,
		attributes = attributesOf(player),
		leaderstats = leaderstats,
	}
end

--- Everything a player could act on within INTERACTABLE_RADIUS of `origin`.
function Bridge.interactables(origin: Vector3?, radius: number?): { Interactable }
	assertStudio()
	local r = radius or INTERACTABLE_RADIUS
	local found: { Interactable } = {}
	local function consider(inst: Instance, className: string, promptText: string?)
		local pos = positionOf(inst)
		local distance = (origin and pos) and (pos - origin).Magnitude or nil
		if origin and distance and distance > r then
			return
		end
		table.insert(found, {
			path = inst:GetFullName(),
			className = className,
			position = vec(pos),
			distance = distance and math.round(distance * 10) / 10 or nil,
			promptText = promptText,
			tags = CollectionService:GetTags(inst),
		})
	end
	for _, inst in Workspace:GetDescendants() do
		if inst:IsA("ProximityPrompt") then
			consider(inst, "ProximityPrompt", inst.ActionText .. " / " .. inst.ObjectText)
		elseif inst:IsA("ClickDetector") then
			consider(inst, "ClickDetector", nil)
		end
	end
	for _, tag in MARKER_TAGS do
		for _, inst in CollectionService:GetTagged(tag) do
			if
				inst:IsDescendantOf(Workspace)
				and not (inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector"))
			then
				consider(inst, inst.ClassName, nil)
			end
		end
	end
	table.sort(found, function(a, b)
		return (a.distance or math.huge) < (b.distance or math.huge)
	end)
	while #found > MAX_INTERACTABLES do
		table.remove(found)
	end
	return found
end

--- Tagged markers anywhere in Workspace (goals, checkpoints, agent markers), capped.
function Bridge.markers(): { { path: string, tags: { string }, position: Vec? } }
	assertStudio()
	local out = {}
	local seen: { [Instance]: boolean } = {}
	for _, tag in MARKER_TAGS do
		for _, inst in CollectionService:GetTagged(tag) do
			if not seen[inst] and inst:IsDescendantOf(Workspace) then
				seen[inst] = true
				table.insert(out, {
					path = inst:GetFullName(),
					tags = CollectionService:GetTags(inst),
					position = vec(positionOf(inst)),
				})
				if #out >= MAX_MARKERS then
					return out
				end
			end
		end
	end
	return out
end

--- Attributes the game publishes on ReplicatedStorage and Workspace (the usual
--- place for round phase, goal flags and mirrors of server state).
function Bridge.attributes(): { replicatedStorage: { [string]: any }, workspace: { [string]: any } }
	assertStudio()
	return {
		replicatedStorage = attributesOf(ReplicatedStorage),
		workspace = attributesOf(Workspace),
	}
end

--- Instances in Workspace whose Name contains `needle` (plain, case-insensitive).
function Bridge.find(
	needle: string,
	limit: number?
): { { path: string, className: string, position: Vec? } }
	assertStudio()
	local out = {}
	local lower = string.lower(needle)
	for _, inst in Workspace:GetDescendants() do
		if string.find(string.lower(inst.Name), lower, 1, true) then
			table.insert(out, {
				path = inst:GetFullName(),
				className = inst.ClassName,
				position = vec(positionOf(inst)),
			})
			if #out >= (limit or 20) then
				break
			end
		end
	end
	return out
end

--- Server errors and warnings since the bridge was first required this session.
function Bridge.recentErrors(): { string }
	assertStudio()
	if not errorConnection then
		errorConnection = LogService.MessageOut:Connect(
			function(message: string, messageType: Enum.MessageType)
				if
					messageType == Enum.MessageType.MessageError
					or messageType == Enum.MessageType.MessageWarning
				then
					table.insert(recentErrors, string.format("[%s] %s", messageType.Name, message))
					while #recentErrors > MAX_ERRORS do
						table.remove(recentErrors, 1)
					end
				end
			end
		)
	end
	return table.clone(recentErrors)
end

--- One structured picture of the running game. `opts.player` narrows the
--- interactable scan to that player's position (defaults to the first player).
function Bridge.snapshot(opts: { player: string?, radius: number? }?): Snapshot
	assertStudio()
	local players = {}
	local origin: Vector3? = nil
	for _, player in Players:GetPlayers() do
		local state = playerState(player)
		table.insert(players, state)
		local wanted = opts and opts.player
		if (wanted == nil and origin == nil) or wanted == player.Name then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				origin = root.Position
			end
		end
	end
	return {
		format = "t-interactive-bridge/1",
		timestamp = os.time(),
		clock = math.round(os.clock() * 100) / 100,
		placeId = game.PlaceId,
		players = players,
		interactables = Bridge.interactables(origin, opts and opts.radius),
		markers = Bridge.markers(),
		gameAttributes = Bridge.attributes(),
		recentErrors = Bridge.recentErrors(),
	}
end

function Bridge.snapshotJson(opts: { player: string?, radius: number? }?): string
	return HttpService:JSONEncode(Bridge.snapshot(opts))
end

-- Start collecting errors as soon as the module is first required.
Bridge.recentErrors()

return Bridge
