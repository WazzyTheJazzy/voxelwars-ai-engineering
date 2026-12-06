--!strict
-- TreasureSpawner [M4]: fills the ChestSpawn points on TreasureIsle from Content.TreasureTypes.
-- Each tick (Treasure.CheckHz) fills one free point whose timer has run out, while fewer than
-- Treasure.MaxActive points hold a chest. The point is random and the tier is weighted (a server
-- Random; Weight 0, the Streak gift, never spawns), but the tier is fixed and visible from the
-- moment the chest appears. A point's timer starts at its pickup (Treasure.RespawnSeconds), and
-- spawned chests never expire. Every chest turns in yaw only, its lock toward Treasure.FacePoint.
-- It requires CargoService (spawnChest, onSpawnTaken), Balance and Content.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local CargoService = require(script.Parent.CargoService)

local CHEST_SPAWN_TAG = "ChestSpawn"
local EXPECTED_POINTS = 8 -- ChestSpawn1..8 (World Layout, TreasureIsle)

type SpawnPoint = {
	part: BasePart,
	occupied: boolean,
	readyAt: number,
}

local TreasureSpawner = {}

local _points: { SpawnPoint } = {}
local _rows: { Content.TreasureType } = {} -- the spawnable rows (Weight > 0), in Id order
local _totalWeight = 0
local _random = Random.new()
local _accumulator = 0
local _initialized = false

-- The base-bottom pivot on the point's top face, turned (yaw only) so the lock faces FacePoint.
local function pivotFor(part: BasePart): CFrame
	local base = part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0)
	local face = Balance.Treasure.FacePoint
	local position = base.Position
	return CFrame.lookAt(position, Vector3.new(face.X, position.Y, face.Z))
end

-- A row by Weight among the spawnable rows.
local function pickRow(): Content.TreasureType?
	if _totalWeight <= 0 then
		return nil
	end
	local roll = _random:NextNumber(0, _totalWeight)
	for _, row in _rows do
		roll -= row.Weight
		if roll < 0 then
			return row
		end
	end
	return _rows[#_rows]
end

local function fillOne()
	local now = os.clock()
	local active = 0
	local candidates: { number } = {}
	for index, point in _points do
		if point.occupied then
			active += 1
		elseif point.readyAt <= now and point.part.Parent ~= nil then
			table.insert(candidates, index)
		end
	end
	if active >= Balance.Treasure.MaxActive or #candidates == 0 then
		return
	end
	local row = pickRow()
	if row == nil then
		return
	end
	local index = candidates[_random:NextInteger(1, #candidates)]
	local point = _points[index]
	if CargoService.spawnChest(row, index, pivotFor(point.part)) then
		point.occupied = true
	end
end

local function onSpawnTaken(pointIndex: number)
	local point = _points[pointIndex]
	if point then
		point.occupied = false
		point.readyAt = os.clock() + Balance.Treasure.RespawnSeconds
	end
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Treasure.CheckHz then
		return
	end
	_accumulator = 0
	local ok, err = pcall(fillOne)
	if not ok then
		warn("TreasureSpawner: fill failed: " .. tostring(err))
	end
end

-- Collects the ChestSpawn points (by name, so indices are stable), registers the spawn-taken
-- listener and starts the fill tick: the first chests appear within 1 / Treasure.CheckHz s.
function TreasureSpawner.init()
	if _initialized then
		return
	end
	_initialized = true
	local parts: { BasePart } = {}
	for _, tagged in CollectionService:GetTagged(CHEST_SPAWN_TAG) do
		if tagged:IsA("BasePart") then
			table.insert(parts, tagged)
		end
	end
	table.sort(parts, function(a: BasePart, b: BasePart): boolean
		return a.Name < b.Name
	end)
	for _, part in parts do
		table.insert(_points, { part = part, occupied = false, readyAt = 0 })
	end
	if #_points ~= EXPECTED_POINTS then
		warn(
			string.format(
				"TreasureSpawner: %d ChestSpawn-tagged Parts, expected %d",
				#_points,
				EXPECTED_POINTS
			)
		)
	end
	-- A chest from a point farther than Cargo.MaxStowFromPickupStuds - Landing.MoorStuds (flat) from
	-- the isle mooring could never be stowed from a ship moored there: the anti-teleport check would
	-- refuse it silently and hold the chain at StowChest. Say so at boot.
	local stowReach = Balance.Cargo.MaxStowFromPickupStuds - Balance.Landing.MoorStuds
	for _, point in _points do
		local offset = (point.part.Position - Balance.Landing.IsleMoorPoint) * Vector3.new(1, 0, 1)
		if offset.Magnitude > stowReach then
			warn(
				string.format(
					"TreasureSpawner: %s is %.0f studs from Landing.IsleMoorPoint, beyond the %.0f a moored ship can stow from",
					point.part.Name,
					offset.Magnitude,
					stowReach
				)
			)
		end
	end
	local ids: { string } = {}
	for id, row in Content.TreasureTypes do
		if row.Weight > 0 then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	for _, id in ids do
		local row = Content.TreasureTypes[id]
		table.insert(_rows, row)
		_totalWeight += row.Weight
	end
	CargoService.onSpawnTaken(onSpawnTaken)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(TreasureSpawner)
