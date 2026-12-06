--!strict
-- SeatStation: HelmService's proven seat protocol (cycles 4-6), keyed by seat, for any ship seat a
-- prompt fills (the four CannonSeats from M2). HelmService keeps its own copy until next_planned
-- moves it here; the reviewer diffs the two line by line.
-- The protocol: a claim (onClaim, then a watch on Died and CharacterRemoving that releases first and
-- then unseats), Sit, setNetworkOwnerCheck, and a deferred undo if the engine refused the Sit. When
-- the occupant leaves, one deferred thread waits for the SeatWeld to go, places the character at the
-- seat's exit with the deck's velocity and hands its root back. Every other release (death, removal,
-- the undo, a sink, a despawn, the player leaving) only hands back, never places.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local BoardingService = require(script.Parent.BoardingService)
local CrewService = require(script.Parent.CrewService) -- [cycle 19] the re-claim's crew test
local ShipController = require(script.Parent.ShipController)

local SEAT_WELD_NAME = "SeatWeld"

-- One try of a seat exit: "wait" while the SeatWeld still joins the character to the ship, "done"
-- once the character is placed and handed back or the exit no longer applies.
type ExitTry = "wait" | "done"

export type SeatOptions = {
	-- The seat's exit in world space; the character stands there plus its stand height. nil: the
	-- exit hands back without placing.
	exitCFrame: () -> CFrame?,
	onClaim: (player: Player) -> (),
	onRelease: (player: Player) -> (),
}

type Binding = {
	seat: Seat,
	ship: Model,
	opts: SeatOptions,
	connection: RBXScriptConnection,
}

local SeatStation = {}

local _bindings: { [Seat]: Binding } = {}
local _claimPlayer: { [Seat]: Player } = {}
local _claimHumanoid: { [Seat]: Humanoid } = {}
-- The claimant's Humanoid.Died and Player.CharacterRemoving connections, per seat.
local _watch: { [Seat]: { RBXScriptConnection } } = {}

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

-- "CannonPort2.CannonSeat": the seat's name in warnings.
local function labelOf(seat: Seat): string
	local parent = seat.Parent
	return (if parent then parent.Name .. "." else "") .. seat.Name
end

local function destroySeatWeld(seat: Seat)
	local weld = seat:FindFirstChild(SEAT_WELD_NAME)
	if weld then
		weld:Destroy()
	end
end

-- The SeatWeld made the character server-owned; give the root back to its player once the weld is
-- gone, or their input stops moving it and DeckFollow's writes are ignored. SetNetworkOwner acts
-- on a whole assembly, so the root must head its own: a character still welded to the ship would
-- hand the ship itself to the client. Returns whether it handed back.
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

-- Every release that is not a seat exit hands back on the next resumption point and never places.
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

local function callOption(label: string, callback: (Player) -> (), player: Player)
	local ok, err = pcall(callback, player)
	if not ok then
		warn("SeatStation: " .. label .. " failed for " .. player.Name .. ": " .. tostring(err))
	end
end

-- One try of a seat exit. A player who left, a dead, removed or replaced character, or the same
-- Humanoid claiming this seat again ends the exit unplaced. A ship that is gone hands back unplaced.
-- A Sinking ship (cycle 9) is treated like a ship that is gone, but the thread still waits for the
-- SeatWeld to let go, so a gunner who left just before a sink is handed back, never frozen.
local function tryExit(binding: Binding, player: Player, humanoid: Humanoid): ExitTry
	local seat = binding.seat
	if player.Parent ~= Players or _claimHumanoid[seat] == humanoid then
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
	local ship = binding.ship
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil or not ship:IsDescendantOf(workspace) then
		handBackNow(player) -- the ship is gone: nothing to stand on, never placed
		return "done"
	end
	local root = parts.root
	local waiting = humanoid.SeatPart ~= nil or root.AssemblyRootPart ~= root
	if ship:GetAttribute("Sinking") == true then
		if waiting then
			return "wait"
		end
		handBackNow(player) -- the deck no longer holds anyone: hand back, never placed
		return "done"
	end
	if waiting then
		return "wait"
	end
	local exit = binding.opts.exitCFrame()
	if exit == nil then
		handBackNow(player)
		return "done"
	end
	local standOffset = CFrame.new(0, standHeightOf(parts.character, humanoid, root), 0)
	local exitCFrame = exit * standOffset
	parts.character:PivotTo(exitCFrame)
	root.AssemblyLinearVelocity = hullRoot:GetVelocityAtPosition(exitCFrame.Position)
	if not handBackNow(player) then
		-- Still server-owned; Characters never collide with Ships here, so it would sink.
		warn(
			"SeatStation: the "
				.. labelOf(seat)
				.. " exit for "
				.. player.Name
				.. " placed, not handed back"
		)
	end
	return "done"
end

-- A seat exit, one deferred thread: one try now, then one per Heartbeat for up to
-- Helm.ExitRetrySeconds. If the weld never goes in time the character is not placed, and the root
-- goes back only if it heads its own assembly (handBackNow's guard), so the ship is never handed to
-- a client.
local function beginExit(binding: Binding, player: Player, humanoid: Humanoid)
	task.defer(function()
		local deadline = os.clock() + Balance.Helm.ExitRetrySeconds
		while tryExit(binding, player, humanoid) == "wait" do
			if os.clock() >= deadline then
				handBackNow(player)
				warn(
					"SeatStation: the "
						.. labelOf(binding.seat)
						.. " exit for "
						.. player.Name
						.. " timed out; not placed"
				)
				return
			end
			RunService.Heartbeat:Wait()
		end
	end)
end

local function stopWatch(seat: Seat)
	local watch = _watch[seat]
	if watch then
		for _, connection in watch do
			connection:Disconnect()
		end
		_watch[seat] = nil
	end
end

-- Forget a seat's claim and tell the owner of the binding. leftSeat is true only when the claimant
-- left the seat (Space, the jump button, LeaveCannon): the exit then places the character and hands
-- it back. Every other release only hands back.
local function release(seat: Seat, leftSeat: boolean?)
	stopWatch(seat)
	local player = _claimPlayer[seat]
	local humanoid = _claimHumanoid[seat]
	_claimPlayer[seat] = nil
	_claimHumanoid[seat] = nil
	if player == nil then
		return
	end
	local binding = _bindings[seat]
	if binding then
		callOption("onRelease", binding.opts.onRelease, player)
	end
	if leftSeat == true and humanoid and binding then
		beginExit(binding, player, humanoid)
	else
		handBack(player)
	end
end

-- Record the claimant, tell the owner of the binding, and watch the character: the claim ends when
-- it dies or is removed while seated, so a stale claim can never lock anyone out of the seat.
local function claim(binding: Binding, player: Player, humanoid: Humanoid)
	local seat = binding.seat
	stopWatch(seat)
	_claimPlayer[seat] = player
	_claimHumanoid[seat] = humanoid
	callOption("onClaim", binding.opts.onClaim, player)
	local function onClaimantGone()
		if _claimHumanoid[seat] ~= humanoid then
			return
		end
		-- Release before emptying the seat: the Occupant handler that follows then finds no claim,
		-- so a dying or removed character never starts the exit.
		release(seat)
		if seat.Occupant == humanoid then
			destroySeatWeld(seat)
		end
	end
	_watch[seat] = {
		humanoid.Died:Connect(onClaimantGone),
		player.CharacterRemoving:Connect(onClaimantGone),
	}
end

local function onOccupantChanged(binding: Binding)
	local seat = binding.seat
	local occupant = seat.Occupant
	local expected = _claimHumanoid[seat]
	if occupant == nil then
		if expected then
			release(seat, true) -- the claimant left the seat: the exit places them
		end
		return
	end
	if occupant == expected then
		ShipController.setNetworkOwnerCheck(binding.ship)
		return
	end
	-- Only a prompt seats anyone (every station seat is CanTouch false). If the seat filled after
	-- the prompt's claim was undone, a player who may man it keeps it unless the ship is Sinking ([cycle 19]
	-- CrewService.canCommand Cannon: every station seat is a cannon seat (M2); the owner, or on an open-sea
	-- server his crew); anyone else is ejected.
	local ship = binding.ship
	local character = occupant.Parent
	local occupantPlayer = if character then Players:GetPlayerFromCharacter(character) else nil
	if
		expected == nil
		and occupantPlayer ~= nil
		and CrewService.canCommand(occupantPlayer, ship, CrewService.Verb.Cannon)
		and ship:GetAttribute("Sinking") ~= true
	then
		claim(binding, occupantPlayer, occupant)
		ShipController.setNetworkOwnerCheck(ship)
		return
	end
	-- An ejected occupant was welded into the server-owned ship: hand the root back once the weld
	-- is gone (as forceRelease does for an unclaimed occupant), never placed.
	if occupantPlayer then
		handBack(occupantPlayer)
	end
	destroySeatWeld(seat)
end

-- Connect a seat's Occupant. The caller owns the prompt that leads to sit().
function SeatStation.bind(seat: Seat, ship: Model, opts: SeatOptions)
	if _bindings[seat] then
		return
	end
	local binding: Binding
	binding = {
		seat = seat,
		ship = ship,
		opts = opts,
		connection = seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			onOccupantChanged(binding)
		end),
	}
	_bindings[seat] = binding
end

-- Seat a player the caller has already validated (rate limit, character guard, ownership, state,
-- reach). Refuses a bound seat that has an occupant or a claim, and a character already seated.
function SeatStation.sit(seat: Seat, player: Player, parts: BoardingService.CharacterParts): boolean
	local binding = _bindings[seat]
	if binding == nil then
		return false
	end
	if seat.Occupant ~= nil or _claimHumanoid[seat] ~= nil or parts.humanoid.SeatPart ~= nil then
		return false
	end
	local humanoid = parts.humanoid
	claim(binding, player, humanoid)
	seat:Sit(humanoid)
	ShipController.setNetworkOwnerCheck(binding.ship)
	task.defer(function()
		-- Sit seats at once; if the engine refused, undo the claim so the HUD never lies.
		if _claimHumanoid[seat] == humanoid and seat.Occupant ~= humanoid then
			release(seat)
		end
	end)
	return true
end

-- Empty the seat: the Occupant handler that follows runs the exit for a claimant.
function SeatStation.unseat(seat: Seat)
	destroySeatWeld(seat)
end

-- A sink: the claim first (onRelease, a deferred hand-back, never placed), then the SeatWeld goes
-- whenever the seat has an occupant, claimed or not. An unclaimed occupant (the refused-Sit window)
-- no longer rides the sinking hull, so it is handed back too.
function SeatStation.forceRelease(seat: Seat)
	local claimed = _claimHumanoid[seat] ~= nil
	if claimed then
		release(seat)
	end
	local occupant = seat.Occupant
	if occupant ~= nil then
		if not claimed then
			local character = occupant.Parent
			local occupantPlayer = if character
				then Players:GetPlayerFromCharacter(character)
				else nil
			if occupantPlayer then
				handBack(occupantPlayer)
			end
		end
		destroySeatWeld(seat)
	end
end

-- The player holding the seat's claim, or nil.
function SeatStation.occupantOf(seat: Seat): Player?
	return _claimPlayer[seat]
end

-- Disconnect a seat (its ship is despawning); a claim is released and handed back, never placed.
function SeatStation.unbind(seat: Seat)
	local binding = _bindings[seat]
	if binding == nil then
		return
	end
	if _claimHumanoid[seat] ~= nil then
		release(seat)
	end
	binding.connection:Disconnect()
	_bindings[seat] = nil
end

-- The player is leaving: release their claims, never placing them.
function SeatStation.clear(player: Player)
	for seat, claimant in _claimPlayer do
		if claimant == player then
			release(seat)
		end
	end
end

return table.freeze(SeatStation)
