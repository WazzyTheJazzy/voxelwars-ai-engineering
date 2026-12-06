--!strict
-- BoardingService: who is aboard, who is in the water, and every way back onto your ship
-- (the berth BoardPrompt, the ladder ClimbPrompts, and the Ship_ReturnRequest rescue).
-- Owns the character guard every server path runs before it reads a character, and puts every
-- character part in the Characters collision group, which never collides with Ships (bug #14).
-- Writes the player attributes AboardShipId, InWater and InWaterSeconds.
-- [M2] Nobody is aboard, boards or climbs a Sinking ship (HullService owns Sinking), AI ships have
-- no ladders to bind, and a ship that comes back after a sink boards its owner (ShipBack).
-- [M4] The landing verb: landingOf / rangeOf, the ship attributes MooredAt and LandingInRange (this
-- module is their only writer), the HoldHatch AshorePrompt, the IsleLanding BoardPrompt, and the
-- harbor-moored berth board. Every landing teleport goes only to a server attachment and needs your
-- own anchored ship at that landing. boardTo refuses a carrier unless the caller is a
-- location-bound prompt (allowCarry): Ship_ReturnRequest and the sink-respawn board never pass it.
-- It reads the player attribute Carrying (CargoService) and requires nothing new.
-- [cycle 19, M5d1] The serve sites ask CrewService (requires it): AboardShipId, the berth and landing boards and
-- Ship_ReturnRequest follow shipFor, the AshorePrompt takes canCommand Ashore, StopWhenEmpty counts membersOf,
-- and an ownerless crew ship's landing attributes come from its members' loop. On a Harbor server each is the
-- old owner expression.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ShipMath = require(ReplicatedStorage.Shared.ShipMath)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)

local BERTH_TAG = "Berth"
local OPEN_SEA_MODE = "OpenSea"
local LADDER_NAMES = { "LadderPort", "LadderStarboard" }
local CHARACTERS_COLLISION_GROUP = "Characters" -- registered by Main, non-colliding with Ships
-- [M4] The landing verb.
local LANDING_TAG = "Landing" -- TreasureIsle.IsleLanding.Bollard (attribute LandingId)
local BANK_ZONE_TAG = "BankZone" -- HarborCove.BankZone: the harbor mooring and banking area
local LANDING_HARBOR = "Harbor"
local LANDING_ISLE = "Isle"
local LANDING_NONE = ""
local HOLD_HATCH_NAME = "HoldHatch"
local ASHORE_PROMPT_NAME = "AshorePrompt"
local ASHORE_POINT_NAME = "AshorePoint"

export type CharacterParts = {
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
}

-- The last positive aboard read for a player: which ship, and when (os.clock()).
type AboardRecord = {
	ship: Model,
	at: number,
}

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("BoardingService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ship_ReturnRequest = remoteEvent("Ship_ReturnRequest"),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local BoardingService = {}

local _lastReturn: { [Player]: number } = {}
local _inWaterSeconds: { [Player]: number } = {}
local _warnedPlayers: { [Player]: boolean } = {}
local _shipConnections: { [Model]: { RBXScriptConnection } } = {}
local _berthConnections: { [BasePart]: RBXScriptConnection } = {}
local _aboardGrace: { [Player]: AboardRecord } = {}
local _characterConnections: { [Model]: { RBXScriptConnection } } = {}
local _landingConnections: { [BasePart]: RBXScriptConnection } = {} -- [M4] the IsleLanding bollards
-- [M4] The AshorePrompt destinations, resolved once at init (server attachments only).
local _ashorePoints: { [string]: Attachment } = {}
local _accumulator = 0
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findPrompt(parent: Instance, name: string): ProximityPrompt?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("ProximityPrompt") then
		return child
	end
	return nil
end

local function notify(player: Player, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function setIfChanged(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- [M2] HullService owns Sinking: a settling hull no longer holds anyone.
local function isSinking(ship: Model): boolean
	return ship:GetAttribute("Sinking") == true
end

-- [cycle 12, bug #32] Studio only: names the ClimbPrompt gate that refused, so a regression run pins it.
local function climbRefused(player: Player, gate: string)
	if RunService:IsStudio() then
		warn("BoardingService: ClimbPrompt refused (" .. gate .. ") for " .. player.Name)
	end
end

-- The character guard. nil while the character is missing, dead or has no root
-- (join before CharacterAdded, LoadCharacter, reset).
function BoardingService.getCharacter(player: Player): CharacterParts?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return { character = character, humanoid = humanoid, root = root }
	end
	return nil
end

-- The server's copy of a standing, client-owned character trails a moving deck by speed x its
-- replication delay (bug #14). The lead point moves it forward by the deck's velocity there x
-- Boarding.LagLeadSeconds. On a stopped ship, or an anchored part, it is the position itself.
local function leadPoint(position: Vector3, deckPart: BasePart): Vector3
	return position + deckPart:GetVelocityAtPosition(position) * Balance.Boarding.LagLeadSeconds
end

-- Server re-check of a prompt's reach: the engine enforces MaxActivationDistance; this adds a
-- latency slack for a moving deck and refuses anything further. The root or its lead point
-- counts; anchored holders (the pier bollards) have no velocity, so they test the root only.
function BoardingService.inReach(root: BasePart, holder: BasePart, maxDistance: number): boolean
	local reach = maxDistance + Balance.Prompts.ServerSlackStuds
	local position = root.Position
	if (position - holder.Position).Magnitude <= reach then
		return true
	end
	if holder.Anchored then
		return false
	end
	return (leadPoint(position, holder) - holder.Position).Magnitude <= reach
end

-- Standing inside the ship's AboardVolume, at the root or at its lead point.
local function standingAboard(ship: Model, root: BasePart): boolean
	local volume = findPart(ship, "AboardVolume")
	if volume == nil then
		return false
	end
	local position = root.Position
	if ShipMath.inBox(volume, position) then
		return true
	end
	local hullRoot = findPart(ship, "HullRoot")
	return hullRoot ~= nil and ShipMath.inBox(volume, leadPoint(position, hullRoot))
end

-- Seated on this ship (welded into the server-owned ship, so exact), or standing inside its
-- AboardVolume at the root or the lead point. A positive read is recorded; a negative one still
-- counts for that ship for Boarding.AboardGraceSeconds while the root is at or above the water
-- line, so one late copy never clears AboardShipId or starts StopWhenEmpty. Nobody is aboard a
-- Sinking ship [M2]: a character inside a settling hull's AboardVolume is in the water.
function BoardingService.isAboard(player: Player, ship: Model): boolean
	if isSinking(ship) then
		return false
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return false
	end
	local now = os.clock()
	local record = _aboardGrace[player]
	local seat = parts.humanoid.SeatPart
	if (seat ~= nil and VoxelParts.shipOf(seat) == ship) or standingAboard(ship, parts.root) then
		if record and record.ship == ship then
			record.at = now -- no table per call: countAboard runs every Heartbeat
		else
			_aboardGrace[player] = { ship = ship, at = now }
		end
		return true
	end
	return record ~= nil
		and record.ship == ship
		and now - record.at <= Balance.Boarding.AboardGraceSeconds
		and parts.root.Position.Y >= Balance.World.SeaLevelY + Balance.Tutorial.OverboardY
end

-- [cycle 17, M5c1] StealService only: standing inside this ship's AboardVolume right now (root or
-- lead point). Seated counts as no. No grace and no record, so a swimmer alongside never passes and
-- the player's own-ship grace record is untouched. Nobody stands on a Sinking ship.
function BoardingService.standingOn(player: Player, ship: Model): boolean
	if isSinking(ship) then
		return false
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return false
	end
	return standingAboard(ship, parts.root)
end

-- Players aboard who count for StopWhenEmpty: the owner, plus [cycle 19, M5d1] every member of the crew this ship
-- carries (CrewService.membersOf is empty without a crew, and always on a Harbor server, so there it is the owner
-- alone, as in M1). A Studio synthetic captain's rival counts its members only.
function BoardingService.countAboard(ship: Model): number
	local count = 0
	local owner = ShipRegistry.getOwner(ship)
	if owner and BoardingService.isAboard(owner, ship) then
		count = 1
	end
	for _, member in CrewService.membersOf(ship) do
		if BoardingService.isAboard(member, ship) then
			count += 1
		end
	end
	return count
end

-- [M4] Where a player ship is, ignoring its anchor: "Harbor" with its HullRoot inside a BankZone
-- (ShipMath.inBox, never Touched), "Isle" within Landing.MoorStuds (flat) of
-- Landing.IsleMoorPoint, else "". An AI ship or a Sinking ship is always "".
function BoardingService.rangeOf(ship: Model): string
	if ship:GetAttribute("OwnerUserId") == 0 or isSinking(ship) then
		return LANDING_NONE
	end
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil then
		return LANDING_NONE
	end
	local position = hullRoot.Position
	for _, zone in CollectionService:GetTagged(BANK_ZONE_TAG) do
		if zone:IsA("BasePart") and ShipMath.inBox(zone, position) then
			return LANDING_HARBOR
		end
	end
	local offset = (position - Balance.Landing.IsleMoorPoint) * Vector3.new(1, 0, 1)
	if offset.Magnitude <= Balance.Landing.MoorStuds then
		return LANDING_ISLE
	end
	return LANDING_NONE
end

-- [M4] The landing a player ship is moored at: rangeOf, but only while its anchor is down.
function BoardingService.landingOf(ship: Model): string
	if ship:GetAttribute("AnchorDown") ~= true then
		return LANDING_NONE
	end
	return BoardingService.rangeOf(ship)
end

-- The only teleport in M1: onto the ship's HullRoot.BoardPoint, a server attachment. Never onto a
-- Sinking ship [M2] (the backstop behind every entry point's own guard). [M4] Never for a carrier
-- unless allowCarry: only the location-bound prompts (the berth bollard, the ladders and the
-- IsleLanding bollard) pass it, so a chest can never skip the voyage.
function BoardingService.boardTo(player: Player, ship: Model, allowCarry: boolean?): boolean
	if isSinking(ship) then
		return false
	end
	if player:GetAttribute("Carrying") == true and allowCarry ~= true then
		return false
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return false
	end
	local hullRoot = findPart(ship, "HullRoot")
	local boardPoint = hullRoot and hullRoot:FindFirstChild("BoardPoint")
	if hullRoot and boardPoint and boardPoint:IsA("Attachment") then
		parts.character:PivotTo(boardPoint.WorldCFrame)
		parts.root.AssemblyLinearVelocity = hullRoot.AssemblyLinearVelocity
		return true
	end
	return false
end

local function setCharacterGroup(instance: Instance)
	if instance:IsA("BasePart") then
		instance.CollisionGroup = CHARACTERS_COLLISION_GROUP
	end
end

local function unbindCharacter(character: Model)
	local connections = _characterConnections[character]
	if connections then
		_characterConnections[character] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

-- On the server no character touches a ship, however far its copy trails the deck (bug #14):
-- every BasePart of the character, and each one added later, joins Characters. Main calls this on
-- CharacterAdded; the binding ends when the character leaves the DataModel or is destroyed.
function BoardingService.bindCharacter(character: Model)
	if _characterConnections[character] then
		return
	end
	for _, descendant in character:GetDescendants() do
		setCharacterGroup(descendant)
	end
	_characterConnections[character] = {
		character.DescendantAdded:Connect(setCharacterGroup),
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(game) then
				unbindCharacter(character)
			end
		end),
		character.Destroying:Connect(function()
			unbindCharacter(character)
		end),
	}
end

local function updatePlayer(player: Player, elapsed: number)
	local parts = BoardingService.getCharacter(player)
	if not parts then
		-- No character this tick: not aboard, not in the water; InWaterSeconds keeps its value.
		setIfChanged(player, "AboardShipId", "")
		setIfChanged(player, "InWater", false)
		return
	end
	local aboardShipId = ""
	local ship = CrewService.shipFor(player) -- [cycle 19] the ship you serve on (your own without a crew)
	if ship and BoardingService.isAboard(player, ship) then
		local shipId = ship:GetAttribute("ShipId")
		aboardShipId = if type(shipId) == "string" then shipId else ""
	end
	local belowSurface = parts.root.Position.Y
		< Balance.World.SeaLevelY + Balance.Tutorial.OverboardY
	local swimming = parts.humanoid:GetState() == Enum.HumanoidStateType.Swimming
	local inWater = aboardShipId == "" and (belowSurface or swimming)
	local seconds = if inWater then (_inWaterSeconds[player] or 0) + elapsed else 0
	_inWaterSeconds[player] = seconds
	setIfChanged(player, "AboardShipId", aboardShipId)
	setIfChanged(player, "InWater", inWater)
	setIfChanged(player, "InWaterSeconds", seconds)
end

-- [M4] MooredAt / LandingInRange: this module is their only writer.
local function setShipAttributeIfChanged(ship: Model, name: string, compute: (Model) -> string)
	local value = compute(ship)
	if ship:GetAttribute(name) ~= value then
		ship:SetAttribute(name, value)
	end
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Boarding.AboardCheckHz then
		return
	end
	local elapsed = _accumulator
	_accumulator = 0
	for _, player in Players:GetPlayers() do
		-- [M4] The landing attributes on the player's own ship, outside and before updatePlayer's
		-- character guard, so a dead or respawning owner's ship still updates. Each write runs in
		-- its own pcall and only on a change.
		local ship = ShipRegistry.getShip(player)
		if ship then
			pcall(setShipAttributeIfChanged, ship, "MooredAt", BoardingService.landingOf)
			pcall(setShipAttributeIfChanged, ship, "LandingInRange", BoardingService.rangeOf)
		end
		-- [cycle 19, M5d1] A crew ship that no Player owns (a Studio synthetic captain's rival) gets the same two
		-- attributes from its members' loop. On a Harbor server shipFor is getShip, so this never runs there.
		local served = CrewService.shipFor(player)
		if served and served ~= ship and ShipRegistry.getOwner(served) == nil then
			pcall(setShipAttributeIfChanged, served, "MooredAt", BoardingService.landingOf)
			pcall(setShipAttributeIfChanged, served, "LandingInRange", BoardingService.rangeOf)
		end
		local ok, err = pcall(updatePlayer, player, elapsed)
		if not ok and not _warnedPlayers[player] then
			_warnedPlayers[player] = true -- one line per player, never a per-tick flood
			warn(
				"BoardingService: aboard check failed for " .. player.Name .. ": " .. tostring(err)
			)
		end
	end
end

-- Berth<N>.Bollard BoardPrompt: boards the owner onto their own moored ship ([cycle 19] or a crew member onto
-- the crew ship at its captain's berth).
local function onBoardPrompt(player: Player, bollard: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, "BoardPrompt") then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	local ship = CrewService.shipFor(player) -- [cycle 19] BOARD: the ship you serve on
	if ship and isSinking(ship) then
		return
	end
	local berthIndex = bollard:GetAttribute("BerthIndex")
	if
		not ship
		or typeof(berthIndex) ~= "number"
		or ship:GetAttribute("BerthIndex") ~= berthIndex
	then
		return
	end
	if not BoardingService.inReach(parts.root, bollard, prompt.MaxActivationDistance) then
		return
	end
	local hullRoot = findPart(ship, "HullRoot")
	local pivot = ShipRegistry.berthPivot(berthIndex)
	if hullRoot == nil or pivot == nil then
		return
	end
	-- [M4] Your own ship anchored anywhere in the BankZone also counts as moored for your berth.
	if
		(hullRoot.Position - pivot.Position).Magnitude > Balance.Boarding.MooredMaxDistance
		and BoardingService.landingOf(ship) ~= LANDING_HARBOR
	then
		return
	end
	BoardingService.boardTo(player, ship, true)
end

-- LadderPort / LadderStarboard ClimbPrompt: from the water back onto the deck.
local function onClimbPrompt(player: Player, ship: Model, ladder: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, "ClimbPrompt") then
		climbRefused(player, "rate")
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		climbRefused(player, "character")
		return
	end
	-- [M2] A swimmer beside a settling hull would pass the climb test and loop: placed on a deck
	-- that no longer collides, then dropped back into the water.
	if isSinking(ship) then
		climbRefused(player, "sinking")
		return
	end
	-- Harbor: only the owner may climb. OpenSea [M5]: anyone at sea.
	if ShipRegistry.getOwner(ship) ~= player and ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		climbRefused(player, "owner")
		return
	end
	local hullRoot = findPart(ship, "HullRoot")
	if not hullRoot then
		climbRefused(player, "hullRoot")
		return
	end
	if parts.root.Position.Y >= hullRoot.Position.Y + Balance.Boarding.ClimbMaxRootAboveHullY then
		climbRefused(player, "height")
		return
	end
	if not BoardingService.inReach(parts.root, ladder, prompt.MaxActivationDistance) then
		climbRefused(player, "reach")
		return
	end
	-- [M4] a ladder is location-bound: carrying is fine
	if not BoardingService.boardTo(player, ship, true) then
		climbRefused(player, "boardTo")
	end
end

-- [M4] TreasureIsle.IsleLanding.Bollard BoardPrompt: boards the owner onto their own ship while it
-- is moored at this landing. A world prompt (no OwnerOnly); carrying is allowed.
local function onLandingBoardPrompt(player: Player, bollard: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, "BoardPrompt") then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	local ship = CrewService.shipFor(player) -- [cycle 19] BOARD: the ship you serve on
	if not ship or isSinking(ship) then
		return
	end
	if not BoardingService.inReach(parts.root, bollard, prompt.MaxActivationDistance) then
		return
	end
	local landingId = bollard:GetAttribute("LandingId")
	if type(landingId) ~= "string" or BoardingService.landingOf(ship) ~= landingId then
		return
	end
	BoardingService.boardTo(player, ship, true)
end

-- [M4] HoldHatch AshorePrompt: from your own anchored ship at a landing to that landing's
-- AshorePoint (the isle jetty, or HarborSpawn). Never while carrying.
local function onAshorePrompt(player: Player, ship: Model, hatch: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, "AshorePrompt") then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	if not CrewService.canCommand(player, ship, CrewService.Verb.Ashore) or isSinking(ship) then -- [cycle 19]
		return
	end
	if player:GetAttribute("Carrying") == true then
		return
	end
	if not BoardingService.isAboard(player, ship) then
		return
	end
	if not BoardingService.inReach(parts.root, hatch, prompt.MaxActivationDistance) then
		return
	end
	local landing = BoardingService.landingOf(ship)
	if landing ~= LANDING_ISLE and landing ~= LANDING_HARBOR then
		return
	end
	local point = _ashorePoints[landing]
	if point == nil or not point:IsDescendantOf(workspace) then
		return
	end
	parts.character:PivotTo(point.WorldCFrame)
	parts.root.AssemblyLinearVelocity = Vector3.zero
end

-- Ship_ReturnRequest: a rescue for a stranded player. The client sends nothing; extra arguments
-- are ignored. Silent on failure, except the cooldown toast for the player who asked.
local function onReturnRequest(player: Player)
	if not RateLimiter.allow(player, "Ship_ReturnRequest") then
		return
	end
	local now = os.clock()
	local cooldown = Balance.Boarding.ReturnCooldownSeconds
	local last = _lastReturn[player]
	if last and now - last < cooldown then
		notify(player, "ReturnCooldown", math.ceil(cooldown - (now - last)))
		return
	end
	local ship = CrewService.shipFor(player) -- [cycle 19] RETURN: the ship you serve on (your own without a crew)
	if not ship then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	if isSinking(ship) then
		return
	end
	if BoardingService.isAboard(player, ship) then
		return
	end
	local hullRoot = findPart(ship, "HullRoot")
	if not hullRoot then
		return
	end
	local longSwim = (_inWaterSeconds[player] or 0) >= Balance.Boarding.ReturnInWaterSeconds
	local farAway = (parts.root.Position - hullRoot.Position).Magnitude
		> Balance.Boarding.ReturnMinDistance
	if not (longSwim or farAway) then
		return
	end
	if BoardingService.boardTo(player, ship) then
		_lastReturn[player] = now
	end
end

local function bindBerth(tagged: Instance)
	if not tagged:IsA("BasePart") then
		return
	end
	if _berthConnections[tagged] then
		return
	end
	local bollard: BasePart = tagged
	local prompt = findPrompt(bollard, "BoardPrompt")
	if not prompt then
		warn("BoardingService: " .. bollard:GetFullName() .. " has no BoardPrompt")
		return
	end
	local boardPrompt: ProximityPrompt = prompt
	boardPrompt.MaxActivationDistance = Balance.Boarding.BoardPromptMaxDistance
	boardPrompt.RequiresLineOfSight = false
	_berthConnections[bollard] = boardPrompt.Triggered:Connect(function(player: Player)
		onBoardPrompt(player, bollard, boardPrompt)
	end)
end

local function unbindBerth(tagged: Instance)
	if not tagged:IsA("BasePart") then
		return
	end
	local connection = _berthConnections[tagged]
	if connection then
		connection:Disconnect()
		_berthConnections[tagged] = nil
	end
end

-- [M4] A Landing-tagged bollard's BoardPrompt, bound like a berth.
local function bindLanding(tagged: Instance)
	if not tagged:IsA("BasePart") or _landingConnections[tagged] then
		return
	end
	local bollard: BasePart = tagged
	local prompt = findPrompt(bollard, "BoardPrompt")
	if not prompt then
		warn("BoardingService: " .. bollard:GetFullName() .. " has no BoardPrompt")
		return
	end
	local boardPrompt: ProximityPrompt = prompt
	boardPrompt.MaxActivationDistance = Balance.Boarding.BoardPromptMaxDistance
	boardPrompt.RequiresLineOfSight = false
	_landingConnections[bollard] = boardPrompt.Triggered:Connect(function(player: Player)
		onLandingBoardPrompt(player, bollard, boardPrompt)
	end)
end

local function unbindLanding(tagged: Instance)
	if not tagged:IsA("BasePart") then
		return
	end
	local connection = _landingConnections[tagged]
	if connection then
		connection:Disconnect()
		_landingConnections[tagged] = nil
	end
end

-- [M4] An AshorePrompt destination: a server Attachment under the given parent path, resolved once.
local function resolveAshorePoint(landing: string, path: { string })
	local current: Instance? = workspace
	for _, name in path do
		current = if current then current:FindFirstChild(name) else nil
	end
	local point = if current then current:FindFirstChild(ASHORE_POINT_NAME) else nil
	if point and point:IsA("Attachment") then
		_ashorePoints[landing] = point
	else
		warn(
			"BoardingService: the " .. landing .. " AshorePoint is missing; Go ashore refuses there"
		)
	end
end

-- Bind both ladders' ClimbPrompts. ShipRegistry calls this through its spawn listener. An AI ship
-- [M2] has no prompts (spawnAi strips them), so there is nothing to bind.
function BoardingService.bindShip(ship: Model)
	if _shipConnections[ship] or ship:GetAttribute("OwnerUserId") == 0 then
		return
	end
	local connections: { RBXScriptConnection } = {}
	for _, ladderName in LADDER_NAMES do
		local ladder = findPart(ship, ladderName)
		local prompt = if ladder then findPrompt(ladder, "ClimbPrompt") else nil
		if ladder and prompt then
			local ladderPart: BasePart = ladder
			local climbPrompt: ProximityPrompt = prompt
			climbPrompt.HoldDuration = Balance.Boarding.ClimbPromptHoldSeconds
			climbPrompt.MaxActivationDistance = Balance.Boarding.ClimbPromptMaxDistance
			climbPrompt.RequiresLineOfSight = false
			table.insert(
				connections,
				climbPrompt.Triggered:Connect(function(player: Player)
					onClimbPrompt(player, ship, ladderPart, climbPrompt)
				end)
			)
		else
			warn("BoardingService: " .. ship.Name .. " has no " .. ladderName .. ".ClimbPrompt")
		end
	end
	-- [M4] HoldHatch.AshorePrompt, bound with the ladders.
	local hatch = findPart(ship, HOLD_HATCH_NAME)
	local ashore = if hatch then findPrompt(hatch, ASHORE_PROMPT_NAME) else nil
	if hatch and ashore then
		local hatchPart: BasePart = hatch
		local ashorePrompt: ProximityPrompt = ashore
		ashorePrompt.HoldDuration = Balance.Landing.AshoreHoldSeconds
		ashorePrompt.MaxActivationDistance = Balance.Landing.AshorePromptMaxDistance
		ashorePrompt.RequiresLineOfSight = false
		table.insert(
			connections,
			ashorePrompt.Triggered:Connect(function(player: Player)
				onAshorePrompt(player, ship, hatchPart, ashorePrompt)
			end)
		)
	else
		warn("BoardingService: " .. ship.Name .. " has no HoldHatch.AshorePrompt")
	end
	_shipConnections[ship] = connections
end

function BoardingService.unbindShip(ship: Model)
	local connections = _shipConnections[ship]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
		_shipConnections[ship] = nil
	end
	-- A despawned ship keeps no grace record alive.
	for player, record in _aboardGrace do
		if record.ship == ship then
			_aboardGrace[player] = nil
		end
	end
end

-- [M2] A ship back at its berth after a sink boards its owner, unless they are aboard another ship
-- or have no live character (then the ship waits at its berth and the usual paths apply).
local function onShipRespawned(player: Player, ship: Model)
	if BoardingService.getCharacter(player) == nil then
		return
	end
	local aboardShipId = player:GetAttribute("AboardShipId")
	if type(aboardShipId) == "string" and aboardShipId ~= "" and aboardShipId ~= ship.Name then
		return
	end
	BoardingService.boardTo(player, ship)
	notify(player, "ShipBack")
end

function BoardingService.clear(player: Player)
	_lastReturn[player] = nil
	_inWaterSeconds[player] = nil
	_warnedPlayers[player] = nil
	_aboardGrace[player] = nil
	local character = player.Character
	if character then
		unbindCharacter(character)
	end
end

function BoardingService.init()
	if _initialized then
		return
	end
	_initialized = true
	for _, tagged in CollectionService:GetTagged(BERTH_TAG) do
		bindBerth(tagged)
	end
	CollectionService:GetInstanceAddedSignal(BERTH_TAG):Connect(bindBerth)
	CollectionService:GetInstanceRemovedSignal(BERTH_TAG):Connect(unbindBerth)
	-- [M4] The IsleLanding bollard(s), and the two AshorePoint destinations.
	for _, tagged in CollectionService:GetTagged(LANDING_TAG) do
		bindLanding(tagged)
	end
	CollectionService:GetInstanceAddedSignal(LANDING_TAG):Connect(bindLanding)
	CollectionService:GetInstanceRemovedSignal(LANDING_TAG):Connect(unbindLanding)
	resolveAshorePoint(LANDING_ISLE, { "Map", "TreasureIsle", "IsleLanding", "Bollard" })
	resolveAshorePoint(LANDING_HARBOR, { "Map", "HarborCove", "HarborSpawn" })
	ShipRegistry.onShipSpawned(function(ship: Model)
		BoardingService.bindShip(ship)
	end)
	ShipRegistry.onShipDespawning(BoardingService.unbindShip)
	ShipRegistry.onShipRespawned(onShipRespawned)
	Remotes.Ship_ReturnRequest.OnServerEvent:Connect(function(player: Player)
		onReturnRequest(player)
	end)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(BoardingService)
