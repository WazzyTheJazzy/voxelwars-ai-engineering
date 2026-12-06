--!strict
--[[
	InteriorFade (client, Theme.Polish.Enabled and the town only)
	=============================================================
	The town's six rooms (architecture-town.md section 5), from Config.Meta.Hub.World.InteriorFade. Each is
	Workspace.Map.<Zone>.Building, a Model holding the folders Walls, Ceiling and Upper and the part InteriorVolume.
	Nothing runs until Workspace.Map's Layout attribute (TownLayout) is true, which only HubDress writes.
	Every CheckSeconds, in the hub only (no Mode; it holds still while the chest cutscene's camera is away), it finds
	the room whose InteriorVolume holds this player's root. While one does:
	  Upper     every part under it fades to UpperTransparency
	  Ceiling   every part under it fades to CeilingTransparency, only while the camera is over the volume's top less
	            CeilingCameraMargin (mostly while you walk in)
	  Walls     a part whose box meets the segment from the camera to your head (HeadHeight over the root, as thick as
	            SegmentRadius) fades to WallTransparency. A box test, no raycast, so CanQuery does not matter
	and MatchCamera.SetIndoor(true) keeps the zoom in the room. Out of every room, everything fades back to 0 and
	SetIndoor(false). Each fade takes FadeSeconds. Interior and Collision never fade, and no character is touched.
	Every value is LocalTransparencyModifier, this client's own: nothing reaches the server and the map is not changed.
	A Mode puts everything back at once. Rooms are found again whenever the map streams a part in or out.
	API: Init(), Debug(), and in Studio _Faded() (every faded part and its value, for the checks).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local MatchCamera = require(script.Parent:WaitForChild("MatchCamera"))

local player = Players.LocalPlayer
local HUB = Config.Meta.Hub
local WORLD = HUB.World :: { [string]: any }
local FADE = WORLD.InteriorFade
local LAYOUT = WORLD.Layout
local MAP_NAME: string = WORLD.Dress.MapName
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode"
local IS_STUDIO = RunService:IsStudio()
local NEAR_ZERO = 1e-3 -- a fade this close to its value has arrived

type Room = {
	Zone: string,
	Volume: BasePart?,
	Walls: { BasePart },
	Ceiling: { BasePart },
	Upper: { BasePart },
}

local InteriorFade = {}

local initialized = false
local started = false
local map: Instance? = nil
local zoneSet: { [string]: boolean } = {}
local rooms: { [string]: Room } = {}
local stale: { [string]: boolean } = {}
local inside: Room? = nil
local wanted: { [BasePart]: number } = {}
local shown: { [BasePart]: number } = {}
local nextCheck = 0

for _, zone in FADE.Zones :: { string } do
	zoneSet[zone] = true
	stale[zone] = true
end

-- ─── Rooms ─────────────────────────────────────────────────────────────────

local function partsUnder(holder: Instance?): { BasePart }
	local parts: { BasePart } = {}
	if holder then
		for _, d in holder:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(parts, d)
			end
		end
	end
	return parts
end

local function readRoom(zone: string): Room?
	local m = map
	local zoneFolder = if m then m:FindFirstChild(zone) else nil
	local building = if zoneFolder then zoneFolder:FindFirstChild(FADE.BuildingName) else nil
	if not building then
		return nil
	end
	local volume = building:FindFirstChild(FADE.VolumeName)
	return {
		Zone = zone,
		Volume = if volume and volume:IsA("BasePart") then volume else nil,
		Walls = partsUnder(building:FindFirstChild(FADE.WallsName)),
		Ceiling = partsUnder(building:FindFirstChild(FADE.CeilingName)),
		Upper = partsUnder(building:FindFirstChild(FADE.UpperName)),
	}
end

-- The zone a map descendant stands in, if it is one of the rooms' zones.
local function zoneOf(d: Instance): string?
	local m = map
	local at: Instance? = d
	while at and at.Parent ~= m do
		at = at.Parent
	end
	if at and zoneSet[at.Name] then
		return at.Name
	end
	return nil
end

local function markStale(d: Instance)
	if d:IsA("BasePart") then
		local zone = zoneOf(d)
		if zone then
			stale[zone] = true
		end
	end
end

local function refreshRooms()
	for zone in stale do
		rooms[zone] = readRoom(zone)
	end
	table.clear(stale)
end

-- ─── Tests ─────────────────────────────────────────────────────────────────

local function holds(volume: BasePart, point: Vector3): boolean
	local at = volume.CFrame:PointToObjectSpace(point)
	local half = volume.Size / 2
	return math.abs(at.X) <= half.X and math.abs(at.Y) <= half.Y and math.abs(at.Z) <= half.Z
end

-- One axis of a segment-against-box slab test: the part of [low, high] of the segment's t inside the slab.
local function slab(
	from: number,
	step: number,
	half: number,
	low: number,
	high: number
): (number, number)
	if math.abs(step) < NEAR_ZERO then
		if math.abs(from) > half then
			return 1, 0 -- outside the slab and running along it: nothing inside
		end
		return low, high
	end
	local t1, t2 = (-half - from) / step, (half - from) / step
	if t1 > t2 then
		t1, t2 = t2, t1
	end
	return math.max(low, t1), math.min(high, t2)
end

-- Whether the segment a..b, made `radius` thick, meets the part's box.
local function meets(part: BasePart, a: Vector3, b: Vector3, radius: number): boolean
	local cf = part.CFrame
	local from = cf:PointToObjectSpace(a)
	local step = cf:PointToObjectSpace(b) - from
	local half = part.Size / 2 + Vector3.one * radius
	local low, high = slab(from.X, step.X, half.X, 0, 1)
	low, high = slab(from.Y, step.Y, half.Y, low, high)
	low, high = slab(from.Z, step.Z, half.Z, low, high)
	return low <= high
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- ─── Fading ────────────────────────────────────────────────────────────────

local function write(part: BasePart, value: number)
	if part.LocalTransparencyModifier ~= value then
		part.LocalTransparencyModifier = value
	end
end

-- Everything back to 0 at once, and the camera let out.
local function reset()
	for part in shown do
		write(part, 0)
	end
	table.clear(shown)
	table.clear(wanted)
	inside = nil
	MatchCamera.SetIndoor(false)
end

local function choose(now: number)
	nextCheck = now + FADE.CheckSeconds
	refreshRooms()
	local position = rootPosition()
	local room: Room? = nil
	if position then
		for _, candidate in rooms do
			local volume = candidate.Volume
			if volume and holds(volume, position) then
				room = candidate
				break
			end
		end
	end
	local was = inside
	inside = room
	if (if room then room.Zone else nil) ~= (if was then was.Zone else nil) then
		MatchCamera.SetIndoor(room ~= nil)
	end
	table.clear(wanted)
	if not room or not position then
		return
	end
	for _, part in room.Upper do
		wanted[part] = FADE.UpperTransparency
	end
	local camera = workspace.CurrentCamera
	local volume = room.Volume :: BasePart
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local top = volume.Position.Y + volume.Size.Y / 2
	if eye.Y > top - FADE.CeilingCameraMargin then
		for _, part in room.Ceiling do
			wanted[part] = FADE.CeilingTransparency
		end
	end
	local head = position + Vector3.new(0, FADE.HeadHeight, 0)
	for _, part in room.Walls do
		if meets(part, eye, head, FADE.SegmentRadius) then
			wanted[part] = FADE.WallTransparency
		end
	end
end

-- Every faded or fading part one frame further toward what it wants (0 when it wants nothing).
local function stepFades(dt: number)
	local reach = if FADE.FadeSeconds > 0 then dt / FADE.FadeSeconds else 1
	for part in wanted do
		if not shown[part] then
			shown[part] = 0
		end
	end
	for part, value in shown do
		local goal = wanted[part] or 0
		local nextValue = if value < goal
			then math.min(goal, value + reach)
			else math.max(goal, value - reach)
		if math.abs(nextValue - goal) < NEAR_ZERO then
			nextValue = goal
		end
		if part.Parent == nil then
			shown[part] = nil -- streamed out or gone; a new copy starts clear
		elseif nextValue == 0 and goal == 0 then
			write(part, 0)
			shown[part] = nil
		else
			write(part, nextValue)
			shown[part] = nextValue
		end
	end
end

local function step(dt: number)
	if player:GetAttribute(MODE_ATTRIBUTE) ~= nil then
		if inside or next(shown) then
			reset()
		end
		return
	elseif player:GetAttribute(CUTSCENE_ATTRIBUTE) == true then
		return -- the cutscene's camera is at the Vault scene: the rooms stay as they are until it cuts back
	end
	local now = os.clock()
	if now >= nextCheck then
		choose(now)
	end
	if next(wanted) or next(shown) then
		stepFades(dt)
	end
end

local function start(found: Instance)
	if started then
		return
	end
	started = true
	found.DescendantAdded:Connect(markStale)
	found.DescendantRemoving:Connect(markStale)
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(function()
		if player:GetAttribute(MODE_ATTRIBUTE) ~= nil then
			reset()
		end
	end)
	RunService.Heartbeat:Connect(step)
end

function InteriorFade.Init()
	if initialized then
		return
	end
	initialized = true
	local found = workspace:WaitForChild(MAP_NAME, HUB.MapWaitSeconds)
	if not found or not LAYOUT then
		return
	end
	map = found
	local attribute: string = LAYOUT.AppliedAttribute
	if found:GetAttribute(attribute) == true then
		start(found)
		return
	end
	-- HubDress writes it at boot, before anyone joins; this only covers a client that sees the map first.
	local waiting: RBXScriptConnection? = nil
	waiting = found:GetAttributeChangedSignal(attribute):Connect(function()
		if found:GetAttribute(attribute) == true then
			if waiting then
				waiting:Disconnect()
			end
			start(found)
		end
	end)
end

-- What the checks read.
local function count(set: { [any]: any }): number
	local n = 0
	for _ in set do
		n += 1
	end
	return n
end

function InteriorFade.Debug(): { [string]: any }
	local room = inside
	return {
		started = started,
		rooms = count(rooms),
		inside = if room then room.Zone else nil,
		wanted = count(wanted),
		shown = count(shown),
	}
end

-- Every part this client has faded and its value now. Studio only.
function InteriorFade._Faded(): { [BasePart]: number }
	assert(IS_STUDIO, "InteriorFade._Faded is Studio only")
	return table.clone(shown)
end

return InteriorFade
