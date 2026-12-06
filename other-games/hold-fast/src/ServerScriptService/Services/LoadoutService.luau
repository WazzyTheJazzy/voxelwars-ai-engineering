--!strict
-- LoadoutService: applies the four look slots (Content.LoadoutSlots) to a player's ship. Two
-- callers apply the whole loadout: ShipRegistry.spawnFor step 7 through onShipPreparing (the
-- anchored, unparented clone) and Main's joinData (the live ship once the load lands);
-- ShipwrightService applies the one changed slot. Colours are Color3.fromHex(row.Color) through
-- VoxelParts.setColor on single Parts; a figurehead or flag emblem is a voxel union cloned from
-- ServerStorage.ShipParts and attached with ShipRegistry.adoptPart, with the new source resolved
-- before the old part is destroyed. It never touches cannons, seats, joints, prompts or the hull,
-- and AI ships never get a loadout (spawnAi never runs onShipPreparing).
-- Writes the ship attributes FigureheadId and FlagId.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Content = require(ReplicatedStorage.Shared.Config.Content)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
local PlayerData = require(script.Parent.PlayerData)
local ShipRegistry = require(script.Parent.ShipRegistry)

local SHIP_PARTS_NAME = "ShipParts"
local FIGUREHEADS_FOLDER_NAME = "Figureheads"
local FLAG_EMBLEMS_FOLDER_NAME = "FlagEmblems"
local FIGUREHEAD_NAME = "Figurehead" -- the union inside each Figureheads model, and on the ship
local EMBLEM_NAME = "Emblem" -- the union inside each FlagEmblems model, and on the ship
local HULL_ROOT_NAME = "HullRoot"
local MAST_FLAG_NAME = "MastFlag"
local HULL_STRIPE_PARTS = { "HullStripePort", "HullStripeStarboard" }
local SAIL_PARTS = { "SailFull", "SailHalf", "SailFurled" }
local FIGUREHEAD_ID_ATTRIBUTE = "FigureheadId"
local FLAG_ID_ATTRIBUTE = "FlagId"
local SLOT_HULL_STRIPE = "HullStripe"
local SLOT_SAIL_PATTERN = "SailPattern"
local SLOT_FIGUREHEAD = "Figurehead"
local SLOT_FLAG = "Flag"

local LoadoutService = {}

local _warned: { [string]: boolean } = {}
local _initialized = false

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("LoadoutService: " .. message)
end

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findSlot(slotId: string): Content.LoadoutSlot?
	local index = Content.LoadoutSlotIndex[slotId]
	return if index then Content.LoadoutSlots[index] else nil
end

local function findOption(slotId: string, optionId: string): Content.LoadoutOption?
	local options = Content.LoadoutOptions[slotId]
	if options == nil then
		return nil
	end
	for _, row in options do
		if row.Id == optionId then
			return row
		end
	end
	return nil
end

-- ServerStorage.ShipParts.<folder>.<id>, when it is a Model holding a <unionName> UnionOperation.
local function resolveSource(folderName: string, id: string, unionName: string): Model?
	local shipParts = ServerStorage:FindFirstChild(SHIP_PARTS_NAME)
	local folder = shipParts and shipParts:FindFirstChild(folderName)
	local source = folder and folder:FindFirstChild(id)
	if source and source:IsA("Model") then
		local union = source:FindFirstChild(unionName)
		if union and union:IsA("UnionOperation") then
			return source
		end
	end
	return nil
end

-- Clone the source, pivot it to the hull frame (its WorldPivot is the Sloop frame), and return the
-- clone with its union. The caller adopts the union in the same frame and destroys the clone.
local function cloneAtHull(source: Model, hullRoot: BasePart, unionName: string): (Model, BasePart)
	local clone = source:Clone()
	clone:PivotTo(hullRoot.CFrame)
	local union = clone:FindFirstChild(unionName)
	if not (union and union:IsA("BasePart")) then
		clone:Destroy()
		error("LoadoutService: the clone lost its " .. unionName)
	end
	return clone, union
end

local function setColors(ship: Model, partNames: { string }, color: Color3)
	for _, name in partNames do
		local part = findPart(ship, name)
		if part then
			VoxelParts.setColor(part, color)
		else
			warnOnce("missing:" .. name, ship.Name .. " has no " .. name .. " Part")
		end
	end
end

local function applyFigurehead(ship: Model, slot: Content.LoadoutSlot, row: Content.LoadoutOption)
	local current = ship:GetAttribute(FIGUREHEAD_ID_ATTRIBUTE) or slot.Default
	if current == row.Id then
		return -- a default spawn costs nothing
	end
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	if hullRoot == nil then
		return
	end
	-- 1. Resolve first, so a missing source never leaves a ship without a figurehead.
	local source = resolveSource(FIGUREHEADS_FOLDER_NAME, row.Id, FIGUREHEAD_NAME)
	if source == nil then
		warnOnce("figurehead:" .. row.Id, "ShipParts.Figureheads." .. row.Id .. " is missing")
		return
	end
	-- 2-5. Clone at the hull frame, drop the old one, adopt the new one in the same frame.
	local clone, union = cloneAtHull(source, hullRoot, FIGUREHEAD_NAME)
	local old = ship:FindFirstChild(FIGUREHEAD_NAME)
	if old then
		old:Destroy() -- its RootWeld is parented to it and goes with it
	end
	ShipRegistry.adoptPart(ship, union)
	clone:Destroy()
	ship:SetAttribute(FIGUREHEAD_ID_ATTRIBUTE, row.Id)
end

local function applyFlag(ship: Model, slot: Content.LoadoutSlot, row: Content.LoadoutOption)
	local current = ship:GetAttribute(FLAG_ID_ATTRIBUTE) or slot.Default
	if current == row.Id then
		return
	end
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local mastFlag = findPart(ship, MAST_FLAG_NAME)
	if hullRoot == nil or mastFlag == nil then
		warnOnce("mastflag:" .. ship.Name, ship.Name .. " has no HullRoot or MastFlag Part")
		return
	end
	-- Resolve and clone the emblem first: a missing one changes nothing in this slot.
	local clone: Model? = nil
	local union: BasePart? = nil
	local emblemId = row.EmblemId
	if emblemId ~= nil then
		local source = resolveSource(FLAG_EMBLEMS_FOLDER_NAME, emblemId, EMBLEM_NAME)
		if source == nil then
			warnOnce("emblem:" .. emblemId, "ShipParts.FlagEmblems." .. emblemId .. " is missing")
			return
		end
		clone, union = cloneAtHull(source, hullRoot, EMBLEM_NAME)
	end
	if row.Color ~= nil then
		VoxelParts.setColor(mastFlag, Color3.fromHex(row.Color))
	end
	local old = ship:FindFirstChild(EMBLEM_NAME)
	if old then
		old:Destroy()
	end
	if clone ~= nil and union ~= nil then
		ShipRegistry.adoptPart(ship, union)
		clone:Destroy()
	end
	ship:SetAttribute(FLAG_ID_ATTRIBUTE, row.Id)
end

-- Apply one slot to a ship. An unknown slot or option Id is ignored with one warning.
function LoadoutService.applySlot(ship: Model, slotId: string, optionId: string)
	local slot = findSlot(slotId)
	if slot == nil then
		warnOnce("slot:" .. tostring(slotId), "unknown slot " .. tostring(slotId))
		return
	end
	local row = if type(optionId) == "string" then findOption(slotId, optionId) else nil
	if row == nil then
		warnOnce(
			"option:" .. slotId .. ":" .. tostring(optionId),
			"unknown " .. slotId .. " option " .. tostring(optionId)
		)
		return
	end
	if slotId == SLOT_HULL_STRIPE then
		if row.Color then
			setColors(ship, HULL_STRIPE_PARTS, Color3.fromHex(row.Color))
		end
	elseif slotId == SLOT_SAIL_PATTERN then
		if row.Color then
			setColors(ship, SAIL_PARTS, Color3.fromHex(row.Color)) -- ShipVisuals owns Transparency
		end
	elseif slotId == SLOT_FIGUREHEAD then
		applyFigurehead(ship, slot, row)
	elseif slotId == SLOT_FLAG then
		applyFlag(ship, slot, row)
	else
		warnOnce("noapply:" .. slotId, "no apply rule for slot " .. slotId)
	end
end

-- Apply every slot of a loadout. A failing slot warns and the others still apply.
function LoadoutService.apply(ship: Model, loadout: PlayerData.Loadout)
	for _, slot in Content.LoadoutSlots do
		local optionId = (loadout :: any)[slot.Field]
		local ok, err = pcall(LoadoutService.applySlot, ship, slot.Id, optionId)
		if not ok then
			warn(
				"LoadoutService: " .. slot.Id .. " failed on " .. ship.Name .. ": " .. tostring(err)
			)
		end
	end
end

function LoadoutService.init()
	if _initialized then
		return
	end
	_initialized = true
	ShipRegistry.onShipPreparing(function(ship: Model, player: Player)
		LoadoutService.apply(ship, PlayerData.getLoadout(player))
	end)
	for _, row in Content.Figureheads do
		if resolveSource(FIGUREHEADS_FOLDER_NAME, row.Id, FIGUREHEAD_NAME) == nil then
			warn("LoadoutService: no ServerStorage.ShipParts.Figureheads." .. row.Id)
		end
	end
	for _, row in Content.Flags do
		local emblemId = row.EmblemId
		if emblemId and resolveSource(FLAG_EMBLEMS_FOLDER_NAME, emblemId, EMBLEM_NAME) == nil then
			warn("LoadoutService: no ServerStorage.ShipParts.FlagEmblems." .. emblemId)
		end
	end
end

return table.freeze(LoadoutService)
