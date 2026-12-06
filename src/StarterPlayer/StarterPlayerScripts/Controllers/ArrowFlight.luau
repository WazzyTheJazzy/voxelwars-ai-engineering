--!strict
--[[
	ArrowFlight (client)
	====================
	Arrows as this player sees them. Required only with Theme.Polish.Enabled. Display only: the server flies the arrow
	that counts and decides every hit (BowService). These fly on the same equation (BowFlight), pointed along their
	velocity, and stop when it says so. All are local parts with CanQuery, CanTouch and CanCollide off.

	The player's own arrow leaves at once on release and its echo from the server is only matched to it, so a shot has
	no lag. If no echo comes the arrow is taken away: the server refused that shot.

	An arrow that stops in a block stays there for ArrowStuckSeconds at the angle it came in, at most ArrowStuckMax of
	them, unless its block goes first. One that reaches a character is simply removed. All of them go at match end, and
	on leaving a match for any reason.

	API: Init(interact), Debug().
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BowFlight = require(Shared:WaitForChild("BowFlight"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Net = require(Shared:WaitForChild("Net"))

local player = Players.LocalPlayer
local BOW = Config.Combat.Bow
local FOLDER_NAME = "ArrowFlights"
local ARROW_NAME = "FlyingArrow"
local MODE_ATTRIBUTE = "Mode"
local BLOCK_PROBE = 0.75 -- studs either side of where a stuck arrow's point went in
local QUARTER_TURN = CFrame.Angles(0, math.rad(90), 0) -- the mesh runs along its own +X toward the iron end

type Flight = {
	Part: BasePart,
	Id: number?,
	Own: boolean,
	Origin: Vector3,
	Velocity: Vector3,
	Born: number,
}

type Stuck = {
	Part: BasePart,
	Tip: Vector3,
	Direction: Vector3,
	Until: number,
	NextCheck: number,
}

local ArrowFlight = {}

local flights: { Flight } = {}
local stuck: { Stuck } = {}
local stuckEver = 0
local folder: Folder? = nil
local probeParams = RaycastParams.new()
probeParams.FilterType = Enum.RaycastFilterType.Exclude
local initialized = false

local function newArrow(): BasePart?
	local file = KitAssets.Model(BOW.ArrowModel)
	local box = folder
	if not file or not file:IsA("BasePart") or not box then
		return nil
	end
	local part = file:Clone()
	part.Name = ARROW_NAME
	part.Size *= BOW.ArrowWorldScale
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = box
	return part
end

-- A frame at `position` whose mesh points along `direction`.
local function pointing(position: Vector3, direction: Vector3): CFrame
	return CFrame.lookAlong(position, direction) * QUARTER_TURN
end

local function fly(id: number?, own: boolean, origin: Vector3, velocity: Vector3)
	local part = newArrow()
	if part then
		part.CFrame = pointing(origin, velocity)
		part.Transparency = if own then 1 else 0
		table.insert(flights, {
			Part = part,
			Id = id,
			Own = own,
			Origin = origin,
			Velocity = velocity,
			Born = os.clock(),
		})
	end
end

local function removeFlight(index: number)
	flights[index].Part:Destroy()
	table.remove(flights, index)
end

local function onShot(id: unknown, shooter: unknown, origin: unknown, velocity: unknown)
	if type(id) ~= "number" or typeof(origin) ~= "Vector3" or typeof(velocity) ~= "Vector3" then
		return
	end
	if shooter == player.Character then
		for _, flight in flights do
			if flight.Own and not flight.Id then
				flight.Id = id
				return
			end
		end
	end
	fly(id, false, origin, velocity)
end

local function stick(flight: Flight, tip: Vector3)
	local age = os.clock() - flight.Born
	local direction = BowFlight.Velocity(flight.Velocity, age).Unit
	local half = flight.Part.Size.X / 2
	flight.Part.CFrame = pointing(tip - direction * (half - BOW.ArrowStuckDepth), direction)
	flight.Part.Transparency = 0
	stuckEver += 1
	table.insert(stuck, {
		Part = flight.Part,
		Tip = tip,
		Direction = direction,
		Until = os.clock() + BOW.ArrowStuckSeconds,
		NextCheck = os.clock() + BOW.ArrowStuckCheckSeconds,
	})
	if #stuck > BOW.ArrowStuckMax then
		stuck[1].Part:Destroy()
		table.remove(stuck, 1)
	end
end

local function onHit(id: unknown, position: unknown, isStuck: unknown)
	for index, flight in flights do
		if flight.Id == id then
			if isStuck == true and typeof(position) == "Vector3" then
				table.remove(flights, index)
				stick(flight, position)
			else
				removeFlight(index)
			end
			return
		end
	end
end

local function clear()
	for _, flight in flights do
		flight.Part:Destroy()
	end
	for _, row in stuck do
		row.Part:Destroy()
	end
	table.clear(flights)
	table.clear(stuck)
end

local function blockStillThere(row: Stuck): boolean
	local from = row.Tip - row.Direction * BLOCK_PROBE
	return workspace:Raycast(from, row.Direction * (2 * BLOCK_PROBE), probeParams) ~= nil
end

local function step()
	local now = os.clock()
	for index = #flights, 1, -1 do
		local flight = flights[index]
		local age = now - flight.Born
		if
			(flight.Own and not flight.Id and age > BOW.EchoWaitSeconds)
			or age > BOW.ArrowLifeSeconds + BOW.EchoWaitSeconds
		then
			removeFlight(index)
		else
			local position = BowFlight.Position(flight.Origin, flight.Velocity, age)
			flight.Part.CFrame = pointing(position, BowFlight.Velocity(flight.Velocity, age))
			if flight.Own then
				flight.Part.Transparency = if (position - flight.Origin).Magnitude
						< BOW.ArrowOwnHideStuds
					then 1
					else 0
			end
		end
	end
	for index = #stuck, 1, -1 do
		local row = stuck[index]
		local gone = now >= row.Until
		if not gone and now >= row.NextCheck then
			row.NextCheck = now + BOW.ArrowStuckCheckSeconds
			gone = not blockStillThere(row)
		end
		if gone then
			row.Part:Destroy()
			table.remove(stuck, index)
		end
	end
end

-- What a check can read: arrows up in the air, those stuck in blocks, and every part this module still has.
function ArrowFlight.Debug(): { [string]: any }
	local box = folder
	return {
		flying = #flights,
		stuck = #stuck,
		stuckEver = stuckEver,
		parts = if box then #box:GetChildren() else 0,
	}
end

function ArrowFlight.Init(interact: any)
	if initialized then
		return
	end
	initialized = true
	local box = Instance.new("Folder")
	box.Name = FOLDER_NAME
	box.Parent = workspace
	folder = box
	interact.OnOwnShot(function(origin: Vector3, velocity: Vector3)
		fly(nil, true, origin, velocity)
	end)
	Net.Get("Combat_ArrowShot").OnClientEvent:Connect(onShot)
	Net.Get("Combat_ArrowHit").OnClientEvent:Connect(onHit)
	Net.Get("Combat_ArrowsClear").OnClientEvent:Connect(clear)
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(clear)
	RunService.RenderStepped:Connect(step)
end

return ArrowFlight
