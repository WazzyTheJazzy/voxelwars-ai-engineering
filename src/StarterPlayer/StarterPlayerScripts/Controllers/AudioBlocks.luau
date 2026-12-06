--!strict
--[[
	AudioBlocks (client)
	====================
	Placing, breaking and mining blocks, and a generator's pickup. Required only with Theme.Polish.Enabled. Sounds only.

	Only Block_Changed says a player or bot placed or broke a block. A part appearing or going looks the same for a map
	building, a clear, a TNT Run floor falling and streaming, so nothing here watches the parts.

	The player's own place sounds at once, when everything this client can see says the server will take it: the same
	tests as VoxelService's, in the same order, on the rules the server publishes on the arena's Blocks folder
	(AudioEvents). Then the server's Block_Changed for that cell is only matched to it, so it never plays twice. If the
	server takes one this client thought it would refuse, its word plays the sound, late rather than never.

	Mining ticks once a swing while it lasts, and stops when it stops. Another character's block comes from AudioMineBlock.

	API: Init(interact, hotbar, characters, world), Debug().
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local VoxelCell = require(Shared:WaitForChild("VoxelCell"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))

local player = Players.LocalPlayer
local AUDIO = Config.Audio :: { [string]: any }
local BLOCKS = AUDIO.Blocks
local B = Config.BLOCK
local BLOCK_SIZE = Vector3.new(B, B, B)
local HITBOX_NAME = Config.Character.Rig.HitboxName
local HELD_NAME = "HeldItem"
local PLACE, BREAK = "Place", "Break"
local FACE_OFFSET = 0.49 -- VoxelService's: a fraction of a block from its centre to a face point
local SIGHT_REACH = 1.02 -- VoxelService's: rays run slightly past the face so they hit it
local FACE_NORMALS = {
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.yAxis,
	-Vector3.yAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
}
local MINING_ATTRIBUTE = "AnimMining"

local AudioBlocks = {}

local initialized = false
local charactersApi: any = nil
local worldApi: any = nil
local pending: { [string]: number } = {} -- a cell whose place this client has already sounded
local ownMineAt = 0
local ownMining: AudioMix.Handle? = nil
local wasMining = false
local otherMineAt: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local nextMinePoll = 0
local refusals: { [string]: number } = {}
local late = 0

local function familyOf(blockId: string): string
	return BLOCKS.Families[blockId] or BLOCKS.FamilyFallback
end

local function rowFor(prefix: string, blockId: string): string
	return prefix .. BLOCKS.FamilyRows[familyOf(blockId)]
end

local function inBox(center: Vector3, size: Vector3, list: { Instance }): { BasePart }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = list
	return workspace:GetPartBoundsInBox(CFrame.new(center), size, params)
end

-- Wave C (scratchpad r4wb/contract.md section 8, C10), VoxelService.CanSeeRecord's rule: with `cell` on a
-- merged box, a ray to one of that cell's faces must meet the box inside that cell. A single block: as before.
local function canSee(folder: Instance, head: Vector3, part: BasePart, cell: Vector3?): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	local box = cell ~= nil and VoxelCell.IsBox(part)
	local centre = if box then Grid.Center(cell :: Vector3) else part.Position
	for _, normal in FACE_NORMALS do
		local face = centre + normal * (B * FACE_OFFSET)
		local result = workspace:Raycast(head, (face - head) * SIGHT_REACH, params)
		if
			result
			and result.Instance == part
			and (not box or VoxelCell.Of(result.Instance, result.Position, result.Normal) == cell)
		then
			return true
		end
	end
	return false
end

local function reserved(folder: Instance, target: Vector3): boolean
	local list = folder:GetAttribute("PlaceReserved")
	local origin = folder:GetAttribute("PlaceOrigin")
	if type(list) ~= "string" or typeof(origin) ~= "Vector3" then
		return false
	end
	local at = target - origin
	if at.Y < BLOCKS.ReservedLowY or at.Y > BLOCKS.ReservedHighY then
		return false
	end
	for x, z in string.gmatch(list, "(-?%d+),(-?%d+)") do
		if tonumber(x) == at.X and tonumber(z) == at.Z then
			return true
		end
	end
	return false
end

-- Why the server would refuse this place, or nil. VoxelService.handlePlace's tests, as far as a client can see them.
local function refusal(key: string, normal: Vector3, part: BasePart): (string?, Vector3?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local head = character and character:FindFirstChild("Head")
	if not humanoid or humanoid.Health <= 0 or not head or not head:IsA("BasePart") then
		return "state", nil
	end
	local folder = part.Parent
	if not folder or folder:GetAttribute("PlaceOpen") ~= true then
		return "closed", nil
	end
	local cell = Grid.FromKey(key)
	if not cell then
		return "noblock", nil
	end
	local target = cell + Grid.SnapNormal(normal)
	local center = Grid.Center(target)
	if #inBox(center, BLOCK_SIZE * BLOCKS.OccupancyScale, { folder }) > 0 then
		return "exists", target
	end
	if (head.Position - center).Magnitude > Config.BlockReach + B then
		return "reach", target
	end
	if not canSee(folder, head.Position, part, cell) then
		return "los", target
	end
	local lo, hi = folder:GetAttribute("PlaceMin"), folder:GetAttribute("PlaceMax")
	if typeof(lo) == "Vector3" and typeof(hi) == "Vector3" then
		if
			target.X < lo.X
			or target.X > hi.X
			or target.Y < lo.Y
			or target.Y > hi.Y
			or target.Z < lo.Z
			or target.Z > hi.Z
		then
			return "bounds", target
		end
	end
	if reserved(folder, target) then
		return "rule", target
	end
	for _, other in inBox(center, BLOCK_SIZE * BLOCKS.OccupancyScale, charactersApi.Models()) do
		if other.Name ~= HELD_NAME and other.Name ~= HITBOX_NAME then
			return "occupied", target
		end
	end
	return nil, target
end

local function onPlaceTry(key: string, normal: Vector3, part: BasePart?, hotbar: any)
	local itemId = hotbar.GetSelected()
	local item = if itemId then (Items :: any)[itemId] else nil
	if not part or type(item) ~= "table" or not item.Block then
		return
	end
	local why, target = refusal(key, normal, part)
	if why and not AudioMix.Broken("PlaceNoTests") then
		refusals[why] = (refusals[why] or 0) + 1
		return
	end
	if target then
		local cell = Grid.Key(target)
		local at = pending[cell]
		-- A held button asks again every PlaceRepeat until the new block comes back. That is one block, and it has sounded.
		if
			at
			and os.clock() - at <= BLOCKS.PredictSeconds
			and not AudioMix.Broken("PlaceRepeats")
		then
			return
		end
		pending[cell] = os.clock()
		AudioMix.Play(rowFor("BlockPlace", item.Block), { Source = player.Character, Self = true })
	end
end

local function onChanged(kind: unknown, position: unknown, blockId: unknown, actor: unknown)
	if typeof(position) ~= "Vector3" or type(blockId) ~= "string" then
		return
	end
	local own = actor == player.Character
	local source: any = if typeof(actor) == "Instance" then actor else nil
	if kind == PLACE then
		if own then
			local key = Grid.Key(Grid.ToCell(position))
			local at = pending[key]
			pending[key] = nil
			if
				at
				and os.clock() - at <= BLOCKS.PredictSeconds
				and not AudioMix.Broken("PlaceTwice")
			then
				return -- it sounded at the click
			end
			late += 1
		end
		AudioMix.Play(
			rowFor("BlockPlace", blockId),
			{ Source = source, Position = position, Self = own }
		)
	elseif kind == BREAK then
		AudioMix.Play(
			rowFor("BlockBreak", blockId),
			{ Source = source, Position = position, Self = own }
		)
	end
end

local function stepOwnMine(interact: any, now: number)
	local blockId = interact.MiningBlock()
	if blockId then
		if not wasMining or now >= ownMineAt then
			ownMineAt = now + BLOCKS.MineTickSeconds
			ownMining = AudioMix.Play(
				rowFor("BlockMine", blockId),
				{ Source = player.Character, Self = true }
			)
		end
		wasMining = true
	elseif wasMining then
		wasMining = false
		AudioMix.Stop(ownMining)
		ownMining = nil
	end
end

local function stepOtherMines(now: number)
	if now < nextMinePoll then
		return
	end
	nextMinePoll = now + BLOCKS.MinePollSeconds
	for model, t in charactersApi.List() do
		if model ~= player.Character then
			local root = t.Root
			local blockId = model:GetAttribute(BLOCKS.MineAttribute)
			if
				root
				and model:GetAttribute(MINING_ATTRIBUTE) == true
				and type(blockId) == "string"
			then
				if now >= (otherMineAt[model] or 0) then
					otherMineAt[model] = now + BLOCKS.MineTickSeconds
					AudioMix.Play(
						rowFor("BlockMine", blockId),
						{ Source = model, Position = root.Position }
					)
				end
			else
				otherMineAt[model] = nil
			end
		end
	end
end

local function clearPending(now: number)
	for key, at in pending do
		if now - at > BLOCKS.PredictSeconds then
			pending[key] = nil
		end
	end
end

-- A generator's pickup is the player's own currency going up beside a pad. Anything else that changes it is not.
local function watchPickups()
	local seen: { [string]: number } = {}
	for _, name in BLOCKS.Currencies do
		local value = player:GetAttribute(name)
		seen[name] = if type(value) == "number" then value else 0
		player:GetAttributeChangedSignal(name):Connect(function()
			local now = player:GetAttribute(name)
			local count = if type(now) == "number" then now else 0
			local delta = count - seen[name]
			seen[name] = count
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if
				delta > 0
				and delta < BLOCKS.PickupMaxDelta
				and root
				and root:IsA("BasePart")
				and worldApi.NearGenerator(root.Position)
			then
				AudioMix.Play("GeneratorPickup")
			end
		end)
	end
end

function AudioBlocks.Init(interact: any, hotbar: any, characters: any, world: any)
	if initialized then
		return
	end
	initialized = true
	charactersApi = characters
	worldApi = world
	interact.OnPlaceTry(function(key: string, normal: Vector3, part: BasePart?)
		onPlaceTry(key, normal, part, hotbar)
	end)
	Net.Get("Block_Changed").OnClientEvent:Connect(onChanged)
	watchPickups()
	RunService.Heartbeat:Connect(AudioMix.Timed("Blocks", function()
		local now = os.clock()
		stepOwnMine(interact, now)
		stepOtherMines(now)
		if next(pending) then
			clearPending(now)
		end
	end))
end

-- A check's control: the design this module exists to avoid, where every part that comes or goes sounds.
local heardFolders: { [Instance]: { RBXScriptConnection } } = {}

local function hearFolder(folder: Instance)
	if heardFolders[folder] then
		return
	end
	local function row(prefix: string, part: Instance)
		local blockId = part:GetAttribute("Block")
		if part:IsA("BasePart") and type(blockId) == "string" then
			AudioMix.Play(rowFor(prefix, blockId), { Source = folder, Position = part.Position })
		end
	end
	heardFolders[folder] = {
		folder.ChildAdded:Connect(function(part)
			row("BlockPlace", part)
		end),
		folder.ChildRemoved:Connect(function(part)
			row("BlockBreak", part)
		end),
	}
end

function AudioBlocks._HearParts(on: boolean)
	assert(RunService:IsStudio(), "AudioBlocks._HearParts is Studio only")
	if on then
		local arenas = workspace:WaitForChild(AUDIO.World.ArenasName)
		for _, arena in arenas:GetChildren() do
			local folder = arena:FindFirstChild("Blocks")
			if folder then
				hearFolder(folder)
			end
		end
		heardFolders[arenas] = {
			arenas.ChildAdded:Connect(function(arena)
				hearFolder(arena:WaitForChild("Blocks"))
			end),
		}
	else
		for _, connections in heardFolders do
			for _, connection in connections do
				connection:Disconnect()
			end
		end
		table.clear(heardFolders)
	end
end

function AudioBlocks.Debug(): { [string]: any }
	return { refusals = refusals, late = late, mining = wasMining }
end

return AudioBlocks
