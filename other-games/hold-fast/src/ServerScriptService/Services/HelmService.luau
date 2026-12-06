--!strict
-- HelmService: the HelmPrompt, the HelmSeat, the Helm_Command remote, the helm exit and the
-- hand-back of the character's network ownership when the helmsman leaves the seat.
-- Writes the ship attribute Helmsman and the player attribute AtHelm.
-- Sail and rudder notches persist after leaving the helm, so the ship keeps sailing.
-- [M2] SeatStation carries this seat protocol for the cannons; HelmService keeps its own proven
-- copy until next_planned moves it. A Sinking ship refuses the helm, and HullService empties the
-- helm through forceRelease when a sink starts. AI ships have no helm to bind.
-- [cycle 19, M5d1] The HelmPrompt and the seat re-claim ask CrewService.canCommand Helm (the owner; his crew on an
-- open-sea server); a member who leaves a crew lets go of its helm (onMemberLeft, never placed).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BoardingService = require(script.Parent.BoardingService)
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local RateLimiter = require(script.Parent.RateLimiter)
local ShipController = require(script.Parent.ShipController)
local ShipRegistry = require(script.Parent.ShipRegistry)

local LEAVE_HELM_ID = "LeaveHelm"
local SEAT_WELD_NAME = "SeatWeld"

-- One try of the helm exit: "wait" while the SeatWeld still joins the character to the ship,
-- "done" once the character is placed and handed back or the exit no longer applies.
type ExitTry = "wait" | "done"

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("HelmService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Helm_Command = remoteEvent("Helm_Command"),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local HelmService = {}

local _helmsman: { [Model]: Player } = {}
local _helmHumanoid: { [Model]: Humanoid } = {}
-- The helmsman's Humanoid.Died and Player.CharacterRemoving connections, per ship.
local _helmWatch: { [Model]: { RBXScriptConnection } } = {}
local _shipConnections: { [Model]: { RBXScriptConnection } } = {}
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findSeat(parent: Instance, name: string): Seat?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("Seat") then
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

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function unseat(seat: Seat)
	local weld = seat:FindFirstChild(SEAT_WELD_NAME)
	if weld then
		weld:Destroy()
	end
end

-- The SeatWeld made the character server-owned; give the root back to its player once the weld is
-- gone, or their input stops moving it and DeckFollow's writes are ignored. SetNetworkOwner acts
-- on a whole assembly, so the root must head its own: a character still welded to the ship would
-- hand the ship itself to the client. Returns whether it handed back (cycle 6, bug #15); only the
-- helm-exit placement reads the result.
local function handBackNow(player: Player): boolean
	local character = player.Parent and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		player.Parent
		and root
		and root:IsA("BasePart")
		and root.Parent
		and root:IsDescendantOf(workspace)
		and root.AssemblyRootPart == root
		and root:CanSetNetworkOwnership()
	then
		local handedBack = pcall(root.SetNetworkOwner, root, player)
		return handedBack
	end
	return false
end

-- Every release that is not a seat exit (death, CharacterRemoving, PlayerRemoving, ship despawn,
-- the refused-Sit undo) hands back on the next resumption point and never places the character.
local function handBack(player: Player)
	task.defer(handBackNow, player)
end

-- R15 stands the root HipHeight above the floor; on R6 HipHeight is an offset over the legs, and
-- the avatar type is not pinned (a Game Settings action), so both are handled.
local function standHeightOf(character: Model, humanoid: Humanoid, root: BasePart): number
	local standHeight = humanoid.HipHeight + root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leg = character:FindFirstChild("Left Leg")
		if leg and leg:IsA("BasePart") then
			standHeight += leg.Size.Y
		end
	end
	return standHeight
end

-- One try of the helm exit (bug #10). When Occupant clears, the SeatWeld can still join the
-- character to the ship, so it waits until the seat has let go and the root heads its own assembly.
-- Then, in one step: stand the character at Helm.ExitOffset (plus its stand height), facing the
-- bow, with the deck's velocity there, and hand the root back. A player who left, a dead, removed
-- or replaced character, or the same Humanoid seated at this helm again ends the exit unplaced.
local function tryHelmExit(ship: Model, player: Player, humanoid: Humanoid): ExitTry
	if player.Parent ~= Players or _helmHumanoid[ship] == humanoid then
		return "done"
	end
	local parts = BoardingService.getCharacter(player)
	if
		not parts
		or parts.humanoid ~= humanoid
		or humanoid:GetState() == Enum.HumanoidStateType.Dead
		or not parts.character:IsDescendantOf(workspace)
	then
		return "done"
	end
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil or not ship:IsDescendantOf(workspace) then
		handBackNow(player) -- the ship is gone: nothing to stand on, never placed
		return "done"
	end
	local root = parts.root
	if humanoid.SeatPart ~= nil or root.AssemblyRootPart ~= root then
		return "wait"
	end
	if ship:GetAttribute("Sinking") == true then
		handBackNow(player) -- [M2] the deck no longer holds anyone: hand back, never placed
		return "done"
	end
	local standOffset = Vector3.new(0, standHeightOf(parts.character, humanoid, root), 0)
	local exitCFrame = hullRoot.CFrame * CFrame.new(Balance.Helm.ExitOffset + standOffset)
	parts.character:PivotTo(exitCFrame)
	root.AssemblyLinearVelocity = hullRoot:GetVelocityAtPosition(exitCFrame.Position)
	if not handBackNow(player) then
		-- Still server-owned; Characters never collide with Ships here, so it would sink.
		warn("HelmService: the helm exit for " .. player.Name .. " placed, not handed back")
	end
	return "done"
end

-- The helm exit, one deferred thread per seat exit (LeaveHelm, Space, the mobile jump button): one
-- try now, then one per Heartbeat for up to Helm.ExitRetrySeconds. If the weld never goes in time
-- the character is not placed, and the root goes back only if it heads its own assembly
-- (handBackNow's guard), so the ship is never handed to a client.
local function beginHelmExit(ship: Model, player: Player, humanoid: Humanoid)
	task.defer(function()
		local deadline = os.clock() + Balance.Helm.ExitRetrySeconds
		while tryHelmExit(ship, player, humanoid) == "wait" do
			if os.clock() >= deadline then
				handBackNow(player)
				warn("HelmService: the helm exit for " .. player.Name .. " timed out; not placed")
				return
			end
			RunService.Heartbeat:Wait()
		end
	end)
end

-- Stop watching the helmsman's character for a ship.
local function stopHelmWatch(ship: Model)
	local watch = _helmWatch[ship]
	if watch then
		for _, connection in watch do
			connection:Disconnect()
		end
		_helmWatch[ship] = nil
	end
end

-- Forget the helmsman of a ship and clear both attributes. leftSeat is true only when the
-- helmsman left the seat (LeaveHelm, Space, the jump button): the helm exit then places the
-- character and hands it back. Every other release only hands back.
local function releaseHelm(ship: Model, leftSeat: boolean?)
	stopHelmWatch(ship)
	local player = _helmsman[ship]
	local humanoid = _helmHumanoid[ship]
	_helmsman[ship] = nil
	_helmHumanoid[ship] = nil
	if ship.Parent then
		ship:SetAttribute("Helmsman", 0)
	end
	if player then
		if player.Parent then
			player:SetAttribute("AtHelm", false)
		end
		if leftSeat == true and humanoid then
			beginHelmExit(ship, player, humanoid)
		else
			handBack(player)
		end
	end
end

-- Record the helmsman and set both attributes. The claim also ends when the helmsman's
-- character dies or is removed while seated (reset, respawn), so a stale claim can never keep
-- AtHelm true or lock the owner out of their own helm.
local function claimHelm(ship: Model, player: Player, humanoid: Humanoid)
	stopHelmWatch(ship)
	_helmsman[ship] = player
	_helmHumanoid[ship] = humanoid
	ship:SetAttribute("Helmsman", player.UserId)
	player:SetAttribute("AtHelm", true)
	local function onHelmsmanGone()
		if _helmHumanoid[ship] ~= humanoid then
			return
		end
		-- Release before emptying the seat: the Occupant handler that follows then finds no claim,
		-- so a dying or removed character never starts the helm exit.
		releaseHelm(ship)
		local seat = findSeat(ship, "HelmSeat")
		if seat and seat.Occupant == humanoid then
			unseat(seat)
		end
	end
	_helmWatch[ship] = {
		humanoid.Died:Connect(onHelmsmanGone),
		player.CharacterRemoving:Connect(onHelmsmanGone),
	}
end

local function onHelmPrompt(
	player: Player,
	ship: Model,
	pedestal: BasePart,
	seat: Seat,
	prompt: ProximityPrompt
)
	if not RateLimiter.allow(player, "HelmPrompt") then
		return
	end
	if ship:GetAttribute("Sinking") == true then -- [M2] HullService owns Sinking
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	if not CrewService.canCommand(player, ship, CrewService.Verb.Helm) then -- [cycle 19] the owner, or his crew
		return
	end
	if seat.Occupant ~= nil or _helmsman[ship] ~= nil or parts.humanoid.SeatPart ~= nil then
		return
	end
	if not BoardingService.inReach(parts.root, pedestal, prompt.MaxActivationDistance) then
		return
	end
	-- [M4] A carrier is refused: the player attribute Carrying has one writer, CargoService, and
	-- HelmService requires nothing new.
	if player:GetAttribute("Carrying") == true then
		return
	end
	local humanoid = parts.humanoid
	claimHelm(ship, player, humanoid)
	seat:Sit(humanoid)
	ShipController.setNetworkOwnerCheck(ship)
	task.defer(function()
		-- Sit seats at once; if the engine refused, undo the claim so the HUD never lies.
		if _helmHumanoid[ship] == humanoid and seat.Occupant ~= humanoid then
			releaseHelm(ship)
		end
	end)
end

local function onOccupantChanged(ship: Model, seat: Seat)
	local occupant = seat.Occupant
	local expected = _helmHumanoid[ship]
	if occupant == nil then
		if expected then
			releaseHelm(ship, true) -- the helmsman left the seat: the helm exit places them
		end
		return
	end
	if occupant == expected then
		ShipController.setNetworkOwnerCheck(ship)
		return
	end
	-- Only the HelmPrompt seats anyone (HelmSeat is CanTouch false). If the seat filled after the
	-- prompt's claim was undone, a player who may take this helm keeps it unless the ship is Sinking [M2]
	-- ([cycle 19] CrewService.canCommand Helm: the owner, or on an open-sea server his crew); anyone else is
	-- ejected.
	local character = occupant.Parent
	local occupantPlayer = if character then Players:GetPlayerFromCharacter(character) else nil
	if
		expected == nil
		and occupantPlayer ~= nil
		and CrewService.canCommand(occupantPlayer, ship, CrewService.Verb.Helm)
		and ship:GetAttribute("Sinking") ~= true
	then
		claimHelm(ship, occupantPlayer, occupant)
		ShipController.setNetworkOwnerCheck(ship)
		return
	end
	-- An ejected occupant was welded into the server-owned ship: hand the root back once the weld
	-- is gone (as forceRelease does for an unclaimed occupant), never placed.
	if occupantPlayer then
		handBack(occupantPlayer)
	end
	unseat(seat)
end

-- Helm_Command: commandIndex into Content.HelmCommands. Silent on every failure.
local function onHelmCommand(player: Player, commandIndex: unknown)
	if not RateLimiter.allow(player, "Helm_Command") then
		return
	end
	if typeof(commandIndex) ~= "number" then
		return
	end
	if commandIndex ~= commandIndex or commandIndex ~= math.floor(commandIndex) then
		return -- NaN or not an integer
	end
	if commandIndex < 1 or commandIndex > #Content.HelmCommands then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	local seatPart = parts.humanoid.SeatPart
	if seatPart == nil then
		return -- standing players are rejected before any lookup
	end
	local ship = ShipRegistry.getShipFromPart(seatPart)
	if not ship then
		return
	end
	local seat = findSeat(ship, "HelmSeat")
	if not seat or seatPart ~= seat or seat.Occupant ~= parts.humanoid then
		return
	end
	if _helmsman[ship] ~= player or ship:GetAttribute("Helmsman") ~= player.UserId then
		return
	end
	if ship:GetAttribute("Sinking") == true then -- [M2] HullService owns Sinking
		return
	end
	local row = Content.HelmCommands[commandIndex]
	if row.Id == LEAVE_HELM_ID then
		unseat(seat) -- the Occupant handler clears the attributes and runs the helm exit
		return
	end
	local applied, messageId = ShipController.applyCommand(ship, commandIndex)
	if applied and messageId then
		notify(player, messageId)
	end
end

-- Bind the HelmPrompt and the HelmSeat. ShipRegistry calls this through its spawn listener. An AI
-- ship [M2] has no HelmPrompt (spawnAi strips it): no binding and no warning.
function HelmService.bindShip(ship: Model)
	if _shipConnections[ship] or ship:GetAttribute("OwnerUserId") == 0 then
		return
	end
	local pedestal = findPart(ship, "HelmPedestal")
	local seat = findSeat(ship, "HelmSeat")
	local prompt = if pedestal then findPrompt(pedestal, "HelmPrompt") else nil
	if pedestal == nil or seat == nil or prompt == nil then
		warn("HelmService: " .. ship.Name .. " is missing HelmPedestal.HelmPrompt or HelmSeat")
		return
	end
	local pedestalPart: BasePart = pedestal
	local helmSeat: Seat = seat
	local helmPrompt: ProximityPrompt = prompt
	helmPrompt.MaxActivationDistance = Balance.Helm.PromptMaxDistance
	helmPrompt.RequiresLineOfSight = false
	_shipConnections[ship] = {
		helmPrompt.Triggered:Connect(function(player: Player)
			onHelmPrompt(player, ship, pedestalPart, helmSeat, helmPrompt)
		end),
		helmSeat:GetPropertyChangedSignal("Occupant"):Connect(function()
			onOccupantChanged(ship, helmSeat)
		end),
	}
end

function HelmService.unbindShip(ship: Model)
	local connections = _shipConnections[ship]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
		_shipConnections[ship] = nil
	end
	if _helmsman[ship] then
		releaseHelm(ship)
	end
end

-- [M2] A sink starts (HullService): the claim first (attributes cleared, a deferred hand-back,
-- never placed), then, claimed or not, the SeatWeld goes whenever the helm has an occupant. An
-- unclaimed occupant (the refused-Sit window) no longer rides the sinking hull, so it is handed
-- back too. With no helmsman and an empty seat it does nothing.
function HelmService.forceRelease(ship: Model)
	local claimed = _helmsman[ship] ~= nil
	if claimed then
		releaseHelm(ship)
	end
	local seat = findSeat(ship, "HelmSeat")
	local occupant = if seat then seat.Occupant else nil
	if seat and occupant then
		if not claimed then
			local character = occupant.Parent
			local occupantPlayer = if character
				then Players:GetPlayerFromCharacter(character)
				else nil
			if occupantPlayer then
				handBack(occupantPlayer)
			end
		end
		unseat(seat)
	end
end

function HelmService.clear(player: Player)
	for ship, helmsman in _helmsman do
		if helmsman == player then
			releaseHelm(ship)
		end
	end
end

function HelmService.init()
	if _initialized then
		return
	end
	_initialized = true
	ShipRegistry.onShipSpawned(function(ship: Model)
		HelmService.bindShip(ship)
	end)
	ShipRegistry.onShipDespawning(HelmService.unbindShip)
	-- [cycle 19, M5d1] A member who leaves a crew lets go of its helm, never placed (forceRelease: the claim first,
	-- then the seat). Never fires on a Harbor server.
	CrewService.onMemberLeft(function(player: Player, ship: Model?)
		if ship ~= nil and _helmsman[ship] == player then
			HelmService.forceRelease(ship)
		end
	end)
	Remotes.Helm_Command.OnServerEvent:Connect(function(player: Player, commandIndex: unknown)
		onHelmCommand(player, commandIndex)
	end)
end

return table.freeze(HelmService)
