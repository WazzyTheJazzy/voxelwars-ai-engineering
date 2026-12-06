--!strict
--[[
	ShopService
	===========
	Generic item shop driven by a mode's ShopCatalog. Currencies are player
	attributes (Iron, Gold, Diamond, Emerald) so the client HUD can show them.

	Catalog entry:
	  { Id, Name, Category, Item = itemId, Amount, Currency, Cost, Color, TeamUpgrade, Level }
	  (TeamUpgrade, Level: a Bed Wars team upgrade's row in Config.Loop.Upgrades; no Item)
	Mode hooks:
	  mode.ShopCatalog                      { entry }
	  mode.ExtraCatalog(match) -> { entry }  read at each purchase, after ShopCatalog; its
	                                        entries are bought like the catalog's
	  mode.CanBuy(match, player, entry) -> (boolean, reason?)
	  mode.GrantPurchase(match, player, entry)   (default: give Item x Amount)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Items = require(Shared:WaitForChild("Items"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local MatchService = require(Services:WaitForChild("MatchService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local AnimationCues = require(Services:WaitForChild("AnimationCues"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))

type Participant = Participant.Participant

local SHOP_RANGE = Config.Shop.Range
local SHOP_RANGE_SLACK = Config.Shop.RangeSlack
local PURCHASE_GAP = Config.Remote.PurchaseGap

type ShopEntry = Config.ShopEntry

local ShopService = {}

local shopRemote = Net.Get("Shop_Toggle")
local noticeRemote = Net.Get("Hud_Notice")
local lastPurchase: { [any]: number } = {}

local function catalogPayload(catalog: { ShopEntry })
	local out = {}
	for _, entry in catalog do
		local item = if entry.Item then Items[entry.Item] else nil
		table.insert(out, {
			Id = entry.Id,
			Item = entry.Item, -- nil for armour rows; the icon key is "Item_" .. Item
			Name = entry.Name or (item and item.Name) or entry.Id,
			Category = entry.Category,
			Amount = entry.Amount or 1,
			Currency = entry.Currency,
			Cost = entry.Cost,
			Color = entry.Color or (item and item.Color) or Color3.new(1, 1, 1),
		})
	end
	return out
end

--[[
	Stands a shopkeeper for a match: the hub keepers' blocky rig and idle, feet on
	cframe.Position, facing cframe.LookVector. It lives in the arena's PropFolder, so the
	arena's cleanup removes it. With no rig template it builds one from Config: a team always
	has its shop. `catalog` is the part of the mode's ShopCatalog this keeper shows, by default all of it.
]]
function ShopService.CreateKiosk(
	match: any,
	cframe: CFrame,
	label: string?,
	catalog: { ShopEntry }?
)
	-- Required here, not at the top: BotService -> Bots.Commands -> ShopService is a load cycle.
	local BotService = require(Services:WaitForChild("BotService"))
	local rig: Model = BotService.CloneRig() or CharacterRig.Build()
	BotService.MakeStatic(rig)
	rig.Name = "Shopkeeper"
	CharacterRig.ApplyLook(rig, Config.Meta.Character.NpcLooks.Shop, nil)
	local hub = Config.Meta.Hub
	rig:SetAttribute("AnimIdle", hub.KeeperIdleByRole.Match or hub.KeeperIdleClip)
	BotService.StandRig(rig, cframe.Position, cframe.LookVector)
	BotService.AttachKeeperProps(rig) -- after standing it: a prop must not change the rig's bounds
	local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
	local head = rig:FindFirstChild("Head") :: BasePart

	local tag = Instance.new("BillboardGui")
	tag.Name = "ShopTag"
	tag.Size = UDim2.fromOffset(200, 50)
	tag.StudsOffset = Vector3.new(0, 2.2, 0)
	tag.MaxDistance = 60
	local text = Instance.new("TextLabel")
	text.Name = "ShopLabel"
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.FontFace = Theme.Fonts.Title.Face
	text.TextScaled = true
	text.TextStrokeTransparency = 0.3
	text.TextColor3 = Color3.fromRGB(85, 255, 255)
	text.Text = label or "ITEM SHOP"
	text.Parent = tag
	tag.Parent = head

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShopPrompt"
	prompt.ActionText = "Shop"
	prompt.ObjectText = label or "Item Shop"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = SHOP_RANGE - 2
	prompt.RequiresLineOfSight = false
	prompt.Parent = root
	prompt.Triggered:Connect(function(player: Player)
		if
			MatchService.GetMatch(player) == match
			and match:IsAlive(player)
			and match.Mode.ShopCatalog
		then
			shopRemote:FireClient(player, true, catalogPayload(catalog or match.Mode.ShopCatalog))
		end
	end)

	rig:SetAttribute("Shop", true)
	match:AddProp(rig)
	match.Data.Kiosks = match.Data.Kiosks or {}
	table.insert(match.Data.Kiosks, root.Position)
	match.Data.KioskRigs = match.Data.KioskRigs or {}
	table.insert(match.Data.KioskRigs, rig)
	return rig
end

local function nearKiosk(match: any, p: Participant): boolean
	local root = Participant.Root(p)
	if not root then
		return false
	end
	for _, pos in match.Data.Kiosks or {} do
		if (root.Position - pos).Magnitude <= SHOP_RANGE + SHOP_RANGE_SLACK then
			return true
		end
	end
	return false
end

local function purchase(p: Participant, entryId: string): (boolean, string)
	local now = os.clock()
	if now - (lastPurchase[p] or 0) < PURCHASE_GAP then
		return false, "rate"
	end
	lastPurchase[p] = now

	local match = MatchService.GetMatch(p)
	if not match or match.State ~= "Playing" or not match:IsAlive(p) then
		return false, "state"
	end
	local catalog = match.Mode.ShopCatalog
	if not catalog then
		return false, "noentry"
	end
	local entry: ShopEntry? = nil
	for _, e: ShopEntry in catalog do
		if e.Id == entryId then
			entry = e
			break
		end
	end
	if not entry and match.Mode.ExtraCatalog then
		for _, e: ShopEntry in match.Mode.ExtraCatalog(match) do
			if e.Id == entryId then
				entry = e
				break
			end
		end
	end
	if not entry then
		return false, "noentry"
	end
	if not nearKiosk(match, p) then
		return false, "range"
	end

	if match.Mode.CanBuy then
		local ok, reason = match.Mode.CanBuy(match, p, entry)
		if not ok then
			Participant.FireClient(noticeRemote, p, reason or "You can't buy that.")
			return false, "rule"
		end
	end
	local balance = Participant.GetAttribute(p, entry.Currency)
	if typeof(balance) ~= "number" or balance < entry.Cost then
		Participant.FireClient(noticeRemote, p, "You don't have enough " .. entry.Currency .. "!")
		return false, "funds"
	end
	local itemId = entry.Item
	if
		not match.Mode.GrantPurchase
		and itemId
		and not InventoryService.CanFit(p, itemId, entry.Amount or 1)
	then
		Participant.FireClient(noticeRemote, p, "Your hotbar is full!")
		return false, "full"
	end
	Participant.SetAttribute(p, entry.Currency, balance - entry.Cost)
	if match.Mode.GrantPurchase then
		match.Mode.GrantPurchase(match, p, entry)
	elseif itemId then
		InventoryService.Give(p, itemId, entry.Amount or 1)
	end
	-- The words the shop's card shows (catalogPayload): the row's own Name, else its item's display
	-- Name (a block item's is its Blocks Name); an id only when Shared.Items has no such item.
	local item = if itemId then Items[itemId] else nil
	Participant.FireClient(
		noticeRemote,
		p,
		"You purchased " .. (entry.Name or (item and item.Name) or itemId or entry.Id) .. "."
	)
	return true, "ok"
end

-- Buys catalog entry `entryId` for a player (remote) or a bot (direct call).
-- The nearest shopkeeper answers the buyer: a nod, or a shrug when the player was told no. Display only, and
-- the anti-spam and range refusals get no answer.
local KEEPER_ANSWERS: { [string]: string } = {
	ok = "Keeper_Nod",
	funds = "Keeper_Shrug",
	full = "Keeper_Shrug",
	rule = "Keeper_Shrug",
}

local function keeperAnswers(p: Participant, reason: string)
	local clip = KEEPER_ANSWERS[reason]
	local match = MatchService.GetMatch(p)
	local from = Participant.Root(p)
	if not clip or not match or not from or not match.Data.KioskRigs then
		return
	end
	local nearest: Model? = nil
	local best = math.huge
	for _, rig in match.Data.KioskRigs do
		local distance = (rig:GetPivot().Position - from.Position).Magnitude
		if distance < best then
			nearest, best = rig, distance
		end
	end
	if nearest then
		AnimationCues.CueModel(nearest, clip) -- no such cue with the voxel pack off
	end
end

function ShopService.Purchase(p: Participant, entryId: string): (boolean, string)
	local ok, reason = purchase(p, entryId)
	keeperAnswers(p, reason)
	MatchEvents.Fire("Action", { actor = p, action = "Buy", entryId = entryId, result = reason })
	return ok, reason
end

function ShopService.Init()
	Net.Get("Shop_Purchase").OnServerEvent:Connect(function(player: Player, entryId: unknown)
		if type(entryId) ~= "string" then
			return
		end
		ShopService.Purchase(player, entryId)
	end)
	Participant.OnRemoving(function(p)
		lastPurchase[p] = nil
	end)
end

return ShopService
