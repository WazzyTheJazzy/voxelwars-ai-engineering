--!strict
--[[
	InventoryService
	================
	Server-authoritative 9-slot hotbar per player. The client only ever sends
	which slot is selected; every item change happens here and is synced back
	with the Inventory_Sync remote.

	The held item (one part named HeldItem, welded to the Right Arm) is the
	item's imported mesh when ServerStorage.ItemModels has it (recoloured from
	ReplicatedStorage.Assets.ItemSkins), a block's own textured cube for blocks,
	and a coloured box otherwise. While Theme.Voxel3D.Enabled it is the filed voxel
	mesh Assets.Models.Item_<Id> instead, and a block's cube carries its top face.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local BlockCube = require(Shared:WaitForChild("BlockCube"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))

type Participant = Participant.Participant

local INV = Config.Inventory
local SLOT_COUNT = INV.SlotCount
local HELD_REFRESH_DELAY = INV.HeldRefreshDelay
local VOXEL = Theme.Voxel3D

type Slot = { Id: string, Count: number }
type Inventory = {
	Slots: { [number]: Slot? },
	Selected: number,
	SyncQueued: boolean,
	HeldQueued: boolean,
}

local InventoryService = {}

local inventories: { [any]: Inventory } = {}
-- Players whose PlayerRemoving already ran. Weak keys, so this never holds a Player.
local departed: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local inventoryRemote = Net.Get("Inventory_Sync")

local function get(player: Participant): Inventory
	local inv = inventories[player]
	if not inv then
		local fresh: Inventory =
			{ Slots = {}, Selected = 1, SyncQueued = false, HeldQueued = false }
		if not departed[player] then
			inventories[player] = fresh -- a late call for a departed player gets a throwaway table
		end
		return fresh
	end
	return inv
end

-- ─── Held item visual ──────────────────────────────────────────────────────

local HELD_SIZES: { [string]: Vector3 } = {
	Block = Vector3.new(1, 1, 1),
	Sword = Vector3.new(0.22, 0.22, 3),
	Tool = Vector3.new(0.3, 0.3, 2.2),
	Food = Vector3.new(0.9, 0.9, 0.9),
	Knife = Vector3.new(0.18, 0.3, 2),
	Gun = Vector3.new(0.35, 0.7, 2),
}

-- The imported mesh for an item, scaled and recoloured, or nil when it is not there.
local function heldModel(item: Items.ItemDef): BasePart?
	if not item.Model then
		return nil
	end
	local folder = ServerStorage:FindFirstChild(INV.HeldModelFolder)
	local template = folder and folder:FindFirstChild(item.Model)
	if not template or not template:IsA("BasePart") then
		return nil
	end
	local part = template:Clone()
	part:ClearAllChildren()
	part.Size *= INV.HeldModelScale
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local skins = assets and assets:FindFirstChild(INV.ItemSkinsFolder)
	local carrier = skins and skins:FindFirstChild(item.Id)
	if part:IsA("MeshPart") and carrier and carrier:IsA("Decal") and carrier.Texture ~= "" then
		part.TextureID = carrier.Texture
	end
	return part
end

-- A held block: a small cube with the block's own MaterialVariant (or its colour).
local function heldBlock(item: Items.ItemDef): BasePart?
	return if item.Block then BlockCube.Build(item.Block, INV.HeldBlockSize, VOXEL.Enabled) else nil
end

-- The grip row of a filed voxel item: by item id, Tool, then Kind.
local function voxelRow<T>(rows: { [string]: T }, item: Items.ItemDef): T?
	return rows[item.Id] or (if item.Tool then rows[item.Tool] else nil) or rows[item.Kind]
end

-- The filed voxel mesh for an item, sized for the hand, and its grip. Nil with the switch off or for a block.
local function voxelHeld(item: Items.ItemDef): (BasePart?, CFrame?, CFrame?)
	if not VOXEL.Enabled or item.Kind == "Block" then
		return nil, nil, nil
	end
	-- With the Minecraft bow the hand holds the bow alone. Its string and arrow are the client's, and Item_Gun stays the icon.
	local stave = Theme.Polish.Enabled and item.Kind == "Gun"
	local template =
		KitAssets.Model(if stave then Config.Combat.Bow.StaveModel else "Item_" .. item.Id)
	local grip = voxelRow(INV.HeldGripsVoxel, item)
	if not template or not template:IsA("BasePart") or not grip then
		return nil, nil, nil
	end
	local part = template:Clone()
	local scale = voxelRow(VOXEL.HeldScale, item) or VOXEL.HeldScale.Default
	part.Size *= scale
	-- C1 is the pivot, and the bow alone sits where it sat in Item_Gun, so the grip row still fits.
	local pivot = part.PivotOffset
	if stave then
		pivot *= CFrame.new(-Config.Combat.Bow.StaveCentre * scale, 0, 0)
	end
	return part, grip, pivot
end

local function heldBox(item: Items.ItemDef): BasePart
	local part = Instance.new("Part")
	part.Size = HELD_SIZES[item.Kind] or Vector3.new(0.5, 0.5, 0.5)
	part.Color = item.Color
	part.Material = Enum.Material.Metal
	return part
end

local function updateHeld(player: Participant)
	local character = Participant.Character(player)
	if not character then
		return
	end
	local old = character:FindFirstChild("HeldItem")
	if old then
		old:Destroy()
	end
	local itemId = InventoryService.GetSelected(player)
	local item = if itemId then Items[itemId] else nil
	local hand = character:FindFirstChild("Right Arm") or character:FindFirstChild("RightHand")
	if not item or not hand or not hand:IsA("BasePart") then
		return
	end
	local voxel, voxelGrip, voxelPivot = voxelHeld(item)
	local model = if voxel then nil else heldModel(item)
	local part: BasePart = voxel
		or model
		or (if item.Kind == "Block" then heldBlock(item) else nil)
		or heldBox(item)
	part.Name = "HeldItem"
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part:SetAttribute("Item", item.Id)
	local weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = part
	if voxel and voxelGrip and voxelPivot then
		-- C1 is the pivot, so the grip row places the model's own frame and its filed half turn stays out of it.
		weld.C0 = CFrame.new(0, -hand.Size.Y / 2, -INV.HeldGripForward) * voxelGrip
		weld.C1 = voxelPivot
	elseif model then
		weld.C0 = CFrame.new(0, -hand.Size.Y / 2, -INV.HeldGripForward)
			* CFrame.Angles(math.rad(INV.HeldGripPitchDeg), 0, 0)
			* (item.GripOffset or (item.Model and INV.HeldGrips[item.Model]) or CFrame.identity)
	else
		weld.C0 = CFrame.new(0, -hand.Size.Y / 2, -part.Size.Z / 2 + INV.HeldGripForward)
	end
	weld.Parent = part
	part.Parent = character
end

-- Rebuilds the held item at most once per HELD_REFRESH_DELAY per player.
local function queueHeld(player: Participant, inv: Inventory)
	if inv.HeldQueued then
		return
	end
	inv.HeldQueued = true
	task.delay(HELD_REFRESH_DELAY, function()
		inv.HeldQueued = false
		if Participant.IsPresent(player) then
			updateHeld(player)
		end
	end)
end

-- ─── Sync ──────────────────────────────────────────────────────────────────

function InventoryService.Sync(player: Participant)
	local inv = get(player)
	if inv.SyncQueued then
		return
	end
	inv.SyncQueued = true
	task.defer(function()
		inv.SyncQueued = false
		if not Participant.IsPresent(player) then
			return
		end
		Participant.FireClient(
			inventoryRemote,
			player,
			InventoryService.Snapshot(player),
			inv.Selected
		)
		updateHeld(player) -- bots too, so their held sword or knife is visible
	end)
end

-- ─── Queries ───────────────────────────────────────────────────────────────

function InventoryService.GetSelected(player: Participant): (string?, number)
	local inv = get(player)
	local slot = inv.Slots[inv.Selected]
	return if slot then slot.Id else nil, inv.Selected
end

function InventoryService.Count(player: Participant, itemId: string): number
	local total = 0
	for _, slot in get(player).Slots do
		if slot and slot.Id == itemId then
			total += slot.Count
		end
	end
	return total
end

function InventoryService.HasKind(player: Participant, kind: string): string?
	for _, slot in get(player).Slots do
		local item = if slot then Items[slot.Id] else nil
		if slot and item and item.Kind == kind then
			return slot.Id
		end
	end
	return nil
end

-- True when `count` of `itemId` fits in the hotbar (stacks first, then empty slots).
function InventoryService.CanFit(player: Participant, itemId: string, count: number): boolean
	local item = Items[itemId]
	if not item then
		return false
	end
	local inv = get(player)
	local room = 0
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		if not slot then
			room += item.MaxStack
		elseif slot.Id == itemId then
			room += item.MaxStack - slot.Count
		end
		if room >= count then
			return true
		end
	end
	return false
end

-- ─── Mutations ─────────────────────────────────────────────────────────────

-- Adds items, stacking first. Returns how many did not fit.
function InventoryService.Give(player: Participant, itemId: string, count: number?): number
	local item = Items[itemId]
	if not item then
		warn("[Inventory] unknown item", itemId)
		return count or 1
	end
	local remaining = count or 1
	local inv = get(player)
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		if remaining <= 0 then
			break
		end
		if slot and slot.Id == itemId and slot.Count < item.MaxStack then
			local add = math.min(item.MaxStack - slot.Count, remaining)
			slot.Count += add
			remaining -= add
		end
	end
	for i = 1, SLOT_COUNT do
		if remaining <= 0 then
			break
		end
		if not inv.Slots[i] then
			local add = math.min(item.MaxStack, remaining)
			inv.Slots[i] = { Id = itemId, Count = add }
			remaining -= add
		end
	end
	InventoryService.Sync(player)
	return remaining
end

-- Removes `count` of an item. Returns false (and removes nothing) if short.
function InventoryService.Take(player: Participant, itemId: string, count: number?): boolean
	local need = count or 1
	if InventoryService.Count(player, itemId) < need then
		return false
	end
	local inv = get(player)
	-- Take from the selected slot first so placing blocks drains the held stack.
	local order = { inv.Selected }
	for i = 1, SLOT_COUNT do
		if i ~= inv.Selected then
			table.insert(order, i)
		end
	end
	for _, i in order do
		local slot = inv.Slots[i]
		if need <= 0 then
			break
		end
		if slot and slot.Id == itemId then
			local take = math.min(slot.Count, need)
			slot.Count -= take
			need -= take
			if slot.Count <= 0 then
				inv.Slots[i] = nil
			end
		end
	end
	InventoryService.Sync(player)
	return true
end

-- Replaces the first item of `kind` in place (e.g. sword upgrades), or gives it.
function InventoryService.ReplaceKind(player: Participant, kind: string, itemId: string)
	local inv = get(player)
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		local item = if slot then Items[slot.Id] else nil
		if item and item.Kind == kind then
			inv.Slots[i] = { Id = itemId, Count = 1 }
			InventoryService.Sync(player)
			return
		end
	end
	InventoryService.Give(player, itemId, 1)
end

function InventoryService.RemoveItem(player: Participant, itemId: string)
	local inv = get(player)
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		if slot and slot.Id == itemId then
			inv.Slots[i] = nil
		end
	end
	InventoryService.Sync(player)
end

function InventoryService.Clear(player: Participant)
	local inv = get(player)
	table.clear(inv.Slots)
	inv.Selected = 1
	InventoryService.Sync(player)
end

-- Called after a respawn so the held item reappears.
function InventoryService.RefreshHeld(player: Participant)
	updateHeld(player)
end

-- Slot contents for the client hotbar and the harness report.
function InventoryService.Snapshot(player: Participant): { { Id: string, Count: number } | false }
	local inv = get(player)
	local payload: { { Id: string, Count: number } | false } = {}
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		payload[i] = if slot then { Id = slot.Id, Count = slot.Count } else false
	end
	return payload
end

-- Total count of items of one Kind ("Block", "Sword", ...).
function InventoryService.CountKind(player: Participant, kind: string): number
	local total = 0
	for _, slot in get(player).Slots do
		local item = if slot then Items[slot.Id] else nil
		if slot and item and item.Kind == kind then
			total += slot.Count
		end
	end
	return total
end

-- Selects hotbar slot `index` (1..SlotCount). The remote handler's body.
function InventoryService.Select(player: Participant, index: number): boolean
	if index ~= index or index < 1 or index > SLOT_COUNT then
		return false
	end
	index = math.floor(index)
	local inv = get(player)
	if inv.Selected ~= index then
		inv.Selected = index -- combat, placing and eating read this immediately
		queueHeld(player, inv)
	end
	return true
end

-- Selects the first slot holding `itemId`.
function InventoryService.SelectItem(player: Participant, itemId: string): boolean
	local inv = get(player)
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		if slot and slot.Id == itemId then
			return InventoryService.Select(player, i)
		end
	end
	return false
end

-- Selects the first slot holding an item of `kind`; returns its item id.
function InventoryService.SelectKind(player: Participant, kind: string): string?
	local inv = get(player)
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		local item = if slot then Items[slot.Id] else nil
		if slot and item and item.Kind == kind then
			InventoryService.Select(player, i)
			return slot.Id
		end
	end
	return nil
end

function InventoryService.Init()
	Net.Get("Inventory_SelectSlot").OnServerEvent:Connect(function(player: Player, slot: unknown)
		if typeof(slot) ~= "number" or slot ~= slot then
			return
		end
		InventoryService.Select(player, math.floor(slot))
	end)

	Participant.OnRemoving(function(player)
		departed[player] = true
		-- Other PlayerRemoving handlers (a mode's OnLeave dropping the bow) still
		-- read this inventory; drop it once they have run.
		task.defer(function()
			inventories[player] = nil
		end)
	end)
end

return InventoryService
