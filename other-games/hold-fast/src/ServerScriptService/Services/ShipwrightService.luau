--!strict
-- ShipwrightService: the two ShipwrightPrompts (the harbormaster's Counter and the figurehead
-- Plinth), the open state, and Shipwright_Equip. Nothing is sold in M3: an equip changes only
-- profile.loadout (PlayerData.update) and the live ship (LoadoutService.applySlot), never an owned
-- set. [M4] adds Shipwright_Buy (below).
-- Writes the player attribute ShipwrightOpen (its only writer). The server keeps its own record of
-- the Part that opened the panel (_openAt) and checks the distance to it fresh on every equip.
-- [M4] Shipwright_Buy buys and equips an unowned priced row in one tap, paid in earned doubloons
-- only (never Robux) through BankService.spend: the grant into the slot's own owned set runs only
-- inside spend's mutator, which re-checks the price and ownership. Equip is unchanged: an unowned
-- priced row fails its ownership check.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BankService = require(script.Parent.BankService)
local BoardingService = require(script.Parent.BoardingService)
local LoadoutService = require(script.Parent.LoadoutService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)

local PROMPT_NAME = "ShipwrightPrompt"
local EQUIP_KEY = "Shipwright_Equip"
local BUY_KEY = "Shipwright_Buy" -- [M4]
local PROMPT_KEY = "ShipwrightPrompt"
local OPEN_ATTRIBUTE = "ShipwrightOpen"
local HARBOR_MODE = "Harbor"
local EXPECTED_PROMPTS = 2 -- the Counter and the Plinth

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ShipwrightService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Shipwright_Equip = remoteEvent("Shipwright_Equip"),
	Shipwright_Buy = remoteEvent("Shipwright_Buy"), -- [M4]
	Ui_Notify = remoteEvent("Ui_Notify"), -- [M4] Bought, NeedDoubloons
}

local ShipwrightService = {}

local _openAt: { [Player]: BasePart } = {}
local _promptConnections: { [ProximityPrompt]: RBXScriptConnection } = {}
local _accumulator = 0
local _initialized = false

local function setOpen(player: Player, open: boolean)
	if player.Parent == Players then
		player:SetAttribute(OPEN_ATTRIBUTE, open)
	end
end

local function close(player: Player)
	_openAt[player] = nil
	setOpen(player, false)
end

-- Triggered: rate limit, the character guard (alive and not seated), then the reach re-check.
local function onPromptTriggered(player: Player, holder: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, PROMPT_KEY) then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	if not BoardingService.inReach(parts.root, holder, prompt.MaxActivationDistance) then
		return
	end
	_openAt[player] = holder
	setOpen(player, true)
end

local function bindPrompt(prompt: ProximityPrompt): boolean
	local holder = prompt.Parent
	if not (holder and holder:IsA("BasePart")) then
		warn("ShipwrightService: " .. prompt:GetFullName() .. " is not on a Part")
		return false
	end
	if _promptConnections[prompt] then
		return true
	end
	local holderPart: BasePart = holder
	prompt.MaxActivationDistance = Balance.Shipwright.PromptMaxDistance
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	_promptConnections[prompt] = prompt.Triggered:Connect(function(player: Player)
		onPromptTriggered(player, holderPart, prompt)
	end)
	return true
end

-- Shipwright_Equip, in order, silent on failure (Data Flow): 1) rate limit on the raw payload,
-- 2) two integers in range, 3) character guard, alive and not seated, 4) the server's own open
-- record and a fresh distance check, 5) Harbor mode, 6) loaded, writable and Ready, 7) owned,
-- 8) not already equipped, 9) the own ship not Sinking. Then one in-memory update and one live
-- applySlot (a pending respawn gets it at spawnFor step 7).
local function onEquip(player: Player, slotIndex: unknown, optionIndex: unknown)
	if not RateLimiter.allow(player, EQUIP_KEY) then
		return
	end
	if typeof(slotIndex) ~= "number" or typeof(optionIndex) ~= "number" then
		return
	end
	if slotIndex ~= slotIndex or slotIndex % 1 ~= 0 or optionIndex ~= optionIndex then
		return
	end
	if optionIndex % 1 ~= 0 then
		return
	end
	if slotIndex < 1 or slotIndex > #Content.LoadoutSlots then
		return
	end
	local slot = Content.LoadoutSlots[slotIndex]
	local options = Content.LoadoutOptions[slot.Id]
	if options == nil or optionIndex < 1 or optionIndex > #options then
		return
	end
	local row = options[optionIndex]
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	local holder = _openAt[player]
	if
		holder == nil
		or (parts.root.Position - holder.Position).Magnitude > Balance.Shipwright.MaxDistance
	then
		return
	end
	if ShipRegistry.serverMode() ~= HARBOR_MODE then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or not PlayerData.isOwned(profile, slot, row) then
		return
	end
	if (profile.loadout :: any)[slot.Field] == row.Id then
		return -- equipping the equipped option is a no-op
	end
	local ship = ShipRegistry.getShip(player)
	if ship and ship:GetAttribute("Sinking") == true then
		return
	end
	local updated = PlayerData.update(player, function(draft: PlayerData.Profile)
		(draft.loadout :: any)[slot.Field] = row.Id
	end)
	if not updated or ship == nil then
		return
	end
	local applied, err = pcall(LoadoutService.applySlot, ship, slot.Id, row.Id)
	if not applied then
		warn("ShipwrightService: applySlot failed for " .. player.Name .. ": " .. tostring(err))
	end
end

-- [M4] A Ui_Notify toast to the player who asked.
local function notify(player: Player, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

-- [M4] The slot and option rows for two client indices (Equip's check 2): numbers, not NaN or
-- +-inf, whole, and in range. nil otherwise.
local function lookRow(
	slotIndex: unknown,
	optionIndex: unknown
): (Content.LoadoutSlot?, Content.LoadoutOption?)
	if typeof(slotIndex) ~= "number" or typeof(optionIndex) ~= "number" then
		return nil, nil
	end
	if slotIndex ~= slotIndex or optionIndex ~= optionIndex then
		return nil, nil
	end
	if slotIndex % 1 ~= 0 or optionIndex % 1 ~= 0 then
		return nil, nil
	end
	if slotIndex < 1 or slotIndex > #Content.LoadoutSlots then
		return nil, nil
	end
	local slot = Content.LoadoutSlots[slotIndex]
	local options = Content.LoadoutOptions[slot.Id]
	if options == nil or optionIndex < 1 or optionIndex > #options then
		return nil, nil
	end
	return slot, options[optionIndex]
end

-- [M4] Shipwright_Buy (Data Flow), in order, silent unless noted: 1) rate limit on the raw
-- payload, 2) two whole numbers in range, 3) the character guard (alive, not seated), 4) the
-- server's own open record and a fresh distance check, 5) Harbor mode, 6) loaded, writable and
-- Ready, 7) a priced row (a default or free row is never bought), 8) not owned (a double tap cannot
-- charge twice), 9) enough doubloons (else NeedDoubloons with the shortfall), 10) the own ship not
-- Sinking. The client never sends a price, an amount or an Id. Then BankService.spend, whose grant
-- writes the slot's own owned set and equips; then the live applySlot and Bought.
local function onBuy(player: Player, slotIndex: unknown, optionIndex: unknown)
	if not RateLimiter.allow(player, BUY_KEY) then
		return
	end
	local slot, row = lookRow(slotIndex, optionIndex)
	if slot == nil or row == nil then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	local holder = _openAt[player]
	if
		holder == nil
		or (parts.root.Position - holder.Position).Magnitude > Balance.Shipwright.MaxDistance
	then
		return
	end
	if ShipRegistry.serverMode() ~= HARBOR_MODE then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	local price = row.PriceDoubloons
	if not (price == price and math.abs(price) ~= math.huge and price % 1 == 0 and price > 0) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or PlayerData.isOwned(profile, slot, row) then
		return
	end
	if profile.doubloons < price then
		notify(player, "NeedDoubloons", price - profile.doubloons)
		return
	end
	local ship = ShipRegistry.getShip(player)
	if ship and ship:GetAttribute("Sinking") == true then
		return
	end
	local boughtSlot: Content.LoadoutSlot, boughtRow: Content.LoadoutOption = slot, row
	-- The grant runs only inside spend's mutator: it refuses an owned row, writes the slot's own
	-- owned set (never a hardcoded one), and equips in the same update.
	local function grant(draft: any): boolean
		if PlayerData.isOwned(draft, boughtSlot, boughtRow) then
			return false
		end
		local set = draft[boughtSlot.OwnedSet]
		if type(set) ~= "table" then
			return false
		end
		set[boughtRow.Id] = true
		draft.loadout[boughtSlot.Field] = boughtRow.Id
		return true
	end
	if not BankService.spend(player, price, grant) then
		return
	end
	if ship and ship:GetAttribute("Sinking") ~= true then
		local applied, err = pcall(LoadoutService.applySlot, ship, boughtSlot.Id, boughtRow.Id)
		if not applied then
			warn("ShipwrightService: applySlot failed for " .. player.Name .. ": " .. tostring(err))
		end
	end
	notify(player, "Bought")
end

-- The close poll: close when the character guard fails or the root is farther than MaxDistance
-- from the Part that opened the panel.
local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Shipwright.CheckHz then
		return
	end
	_accumulator = 0
	for player, holder in _openAt do
		local parts = BoardingService.getCharacter(player)
		if
			player.Parent ~= Players
			or parts == nil
			or (parts.root.Position - holder.Position).Magnitude
				> Balance.Shipwright.MaxDistance
		then
			close(player)
		end
	end
end

-- Main's leave (also on a DevHooks Rejoin): no stale open state survives.
function ShipwrightService.clear(player: Player)
	close(player)
end

function ShipwrightService.init()
	if _initialized then
		return
	end
	_initialized = true
	local bound = 0
	local map = workspace:FindFirstChild("Map")
	if map then
		for _, descendant in map:GetDescendants() do
			if descendant:IsA("ProximityPrompt") and descendant.Name == PROMPT_NAME then
				if bindPrompt(descendant) then
					bound += 1
				end
			end
		end
	end
	if bound ~= EXPECTED_PROMPTS then
		warn(
			string.format(
				"ShipwrightService: bound %d ShipwrightPrompts under Workspace.Map, expected %d",
				bound,
				EXPECTED_PROMPTS
			)
		)
	end
	Remotes.Shipwright_Equip.OnServerEvent:Connect(
		function(player: Player, slotIndex: unknown, optionIndex: unknown)
			onEquip(player, slotIndex, optionIndex)
		end
	)
	Remotes.Shipwright_Buy.OnServerEvent:Connect(
		function(player: Player, slotIndex: unknown, optionIndex: unknown)
			onBuy(player, slotIndex, optionIndex)
		end
	)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(ShipwrightService)
