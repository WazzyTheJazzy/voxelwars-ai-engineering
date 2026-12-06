--!strict
--[[
	CosmeticService
	===============
	The Locker (remote Locker_Equip) and everything other players see:
	  Dress(p, character, teamColor?, context?)   hat (ServerStorage.Cosmetics.Head.<Id>),
	                                    cape (ServerStorage.Cosmetics.Cape.<Id>, else
	                                    one coloured part), drop trail, name tag.
	                                    With Theme.Voxel3D on, hat and cape are the filed
	                                    meshes in Assets.Models, placed by its Worn rows.
	                                    With Theme.KitArt on (Studio until Release 2), hat,
	                                    cape, trail and tag come from Shared.Wear and
	                                    Shared.NameTag, the code the dressing room's clone uses.
	                                    Slice 10: there it also wears a kit class outfit, and
	                                    context (a Shared.Wear Options; nil = the hub) says
	                                    where: MatchService passes Context "Match" and this
	                                    life's ClassId, so an outfit shows in a match only on
	                                    its own class (amendment A3)
	  AttachNameTag(p, character, teamColor?)  BillboardGui NameTag (TitleLabel, NameLabel, VipBadge)
	  DressBotLook(bot, character, lookIndex)  hub bot looks from Config rows only
	  KillLine(killer, victim)          the killer's equipped kill message
	Every Dress also sets the blocky rig's look (CharacterRig.ApplyLook): Look*
	attributes from the equipped Skin/Hair/Eyes ("" = Meta.Character.DefaultLook;
	bots: Meta.Character.BotLooks), TeamColor (the chest band) and fallback colours.
	The cape hangs from a Motor6D CapeJoint so clients can sway it.
	Cos_<Slot> attributes mirror the equipped ids ("" for none). Bots get a
	plain name tag and are never dressed from a player's items.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local NameTag = require(Shared:WaitForChild("NameTag"))
local Wear = require(Shared:WaitForChild("Wear"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local Participant = require(Services.Parent:WaitForChild("Participant"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

local META = Config.Meta
local COS = META.Cosmetics
local TAG = META.NameTag
local SLOT_SET: { [string]: boolean } = {}
for _, slot in META.Slots do
	SLOT_SET[slot] = true
end
local HAT_NAME = META.Character.HatName
local WORN = { HAT_NAME, "Cosmetic_Cape", "Cosmetic_Trail" }
-- Slice 10: a kit class outfit can be worn only while Theme.KitArt is on (Studio until K3b), so only then does
-- clearWorn look for one; a live server keeps today's three passes.
if Theme.KitArt.Enabled then
	table.insert(WORN, Wear.WornName("Outfit") :: string)
end
local TRAIL_ATTACH_A = "CosmeticTrailA"
local TRAIL_ATTACH_B = "CosmeticTrailB"
local CAPE_JOINT = Config.Anim.CapeJointName
local BOT_LOOKS = META.Character.BotLooks
local VOXEL3D = Theme.Voxel3D

local CosmeticService = {}

local function equippedOf(p: any): { [string]: string }
	if not Participant.IsPlayer(p) then
		return {}
	end
	local profile = StatsService.Read(p :: Player)
	return if profile then profile.Equipped else {}
end

local function row(id: string?): any
	return if id and id ~= "" then COS.Rows[id] else nil
end

local function weldTo(part: BasePart, anchor: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = anchor
	weld.Part1 = part
	weld.Parent = part
end

local function prepare(part: BasePart)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
end

-- The cape's swing joint: Torso top-back to the cape's top edge.
local function capeJoint(torso: BasePart, handle: BasePart, c1: CFrame?)
	local motor = Instance.new("Motor6D")
	motor.Name = CAPE_JOINT
	motor.Part0 = torso
	motor.Part1 = handle
	motor.C0 = COS.CapeJointC0
	motor.C1 = c1 or COS.CapeJointC1
	motor.Parent = handle
end

--[[
	Clones ServerStorage.Cosmetics.<Slot>.<Id> (a Model with a Handle) onto
	`anchor`. With `jointed`, the Handle hangs from a CapeJoint Motor6D and every
	other part is welded to the Handle; otherwise everything is welded to `anchor`.
]]
local function attachModel(
	slot: string,
	id: string,
	anchor: BasePart,
	default: CFrame,
	name: string,
	jointed: boolean
): boolean
	local folder = ServerStorage:FindFirstChild("Cosmetics")
	local slotFolder = folder and folder:FindFirstChild(slot)
	local template = slotFolder and slotFolder:FindFirstChild(id)
	if not template then
		return false
	end
	local model = template:Clone()
	local handle = if model:IsA("BasePart") then model else model:FindFirstChild("Handle", true)
	if not handle or not handle:IsA("BasePart") then
		model:Destroy()
		return false
	end
	local target: CFrame
	if jointed then
		target = anchor.CFrame * COS.CapeJointC0 * COS.CapeJointC1:Inverse()
	else
		local offsetAttr = handle:GetAttribute("AttachOffset")
		local offset = if typeof(offsetAttr) == "CFrame"
			then offsetAttr
			elseif typeof(offsetAttr) == "Vector3" then CFrame.new(offsetAttr)
			else default
		target = anchor.CFrame * offset
	end
	if model:IsA("Model") then
		local delta = handle.CFrame:ToObjectSpace(model:GetPivot())
		model:PivotTo(target * delta)
	else
		handle.CFrame = target
	end
	local weldBase = if jointed then handle else anchor
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			prepare(part)
			if part ~= handle or not jointed then
				weldTo(part, weldBase)
			end
		end
	end
	if model:IsA("BasePart") then
		prepare(model)
		if not jointed then
			weldTo(model, anchor)
		end
	end
	if jointed then
		capeJoint(anchor, handle)
	end
	model.Name = name
	model.Parent = anchor.Parent
	return true
end

local function filedMesh(name: string): BasePart?
	local template = KitAssets.Model(name)
	return if template and template:IsA("BasePart") then template:Clone() else nil
end

local function attachFiledHat(head: BasePart, id: string): boolean
	local offset = VOXEL3D.Worn.Head[id]
	local hat = if offset then filedMesh(id) else nil
	if not hat then
		return false
	end
	prepare(hat)
	hat:PivotTo(head.CFrame * offset)
	weldTo(hat, head)
	hat.Name = HAT_NAME
	hat.Parent = head.Parent
	return true
end

local function attachFiledCape(torso: BasePart, id: string): boolean
	local hangPoint = VOXEL3D.Worn.Cape[id]
	local cape = if hangPoint then filedMesh((string.gsub(id, "^Cape_", "CapeMesh_"))) else nil
	if not cape then
		return false
	end
	-- The hang point in the mesh's own frame, which is turned from its pivot's.
	local c1 = cape.CFrame:ToObjectSpace(cape:GetPivot()) * hangPoint
	prepare(cape)
	cape.CFrame = torso.CFrame * COS.CapeJointC0 * c1:Inverse()
	capeJoint(torso, cape, c1)
	cape.Name = "Cosmetic_Cape"
	cape.Parent = torso.Parent
	return true
end

local function attachCape(character: Model, id: string, context: Wear.Options?)
	local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
	local r = row(id)
	if not torso or not torso:IsA("BasePart") or not r then
		return
	end
	if KitAssets.IsKitOnly(id) then
		Wear.Attach(character, "Cape", id, context)
		return
	end
	if VOXEL3D.Enabled and attachFiledCape(torso, id) then
		return
	end
	if attachModel("Cape", id, torso, COS.CapeOffset, "Cosmetic_Cape", true) then
		return
	end
	local cape = Instance.new("Part")
	cape.Name = "Cosmetic_Cape"
	cape.Size = COS.CapeSize
	cape.Color = r.Color or Color3.new(1, 1, 1)
	cape.Material = Enum.Material.SmoothPlastic
	cape.CFrame = torso.CFrame * COS.CapeJointC0 * COS.CapeJointC1:Inverse()
	prepare(cape)
	capeJoint(torso, cape)
	cape.Parent = character
end

local function attachHead(character: Model, id: string, context: Wear.Options?)
	local head = character:FindFirstChild("Head")
	local r = row(id)
	if not head or not head:IsA("BasePart") or not r then
		return
	end
	if KitAssets.IsKitOnly(id) then
		Wear.Attach(character, "Head", id, context)
		return
	end
	if VOXEL3D.Enabled and attachFiledHat(head, id) then
		return
	end
	if attachModel("Head", id, head, COS.HeadOffset, HAT_NAME, false) then
		return
	end
	local hat = Instance.new("Part")
	hat.Name = HAT_NAME
	hat.Size = COS.FallbackHatSize
	hat.Color = r.Color or Color3.new(1, 1, 1)
	hat.Material = Enum.Material.SmoothPlastic
	hat.CFrame = head.CFrame * COS.HeadOffset
	prepare(hat)
	weldTo(hat, head)
	hat.Parent = character
end

-- A kit class outfit (Slice 10): kit art only, so there is no voxel or plain-part path. Wear.Attach decides
-- from the context whether it shows (Wear.OutfitShows).
local function attachOutfit(character: Model, id: string, context: Wear.Options?)
	if KitAssets.IsKitOnly(id) then
		Wear.Attach(character, "Outfit", id, context)
	end
end

local function attachTrail(character: Model, id: string)
	local root = character:FindFirstChild("HumanoidRootPart")
	local r = row(id)
	if not root or not root:IsA("BasePart") or not r then
		return
	end
	if Wear.Enabled() then
		Wear.AttachTrail(character, id)
		return
	end
	local a = Instance.new("Attachment")
	a.Name = TRAIL_ATTACH_A
	a.Position = Vector3.new(0, 0.8, 0.5)
	a.Parent = root
	local b = Instance.new("Attachment")
	b.Name = TRAIL_ATTACH_B
	b.Position = Vector3.new(0, -0.8, 0.5)
	b.Parent = root
	local trail = Instance.new("Trail")
	trail.Name = "Cosmetic_Trail"
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = COS.TrailLifetime
	trail.MinLength = 0.1
	trail.FaceCamera = true
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Transparency = NumberSequence.new(0.2, 1)
	local c1 = r.Color or Color3.new(1, 1, 1)
	trail.Color = ColorSequence.new(c1, r.Color2 or c1)
	trail.Parent = root
end

local function clearWorn(character: Model)
	for _, name in WORN do
		for _, inst in character:GetDescendants() do
			if inst.Name == name then
				inst:Destroy()
			end
		end
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		for _, name in { TRAIL_ATTACH_A, TRAIL_ATTACH_B } do
			local att = root:FindFirstChild(name)
			if att then
				att:Destroy()
			end
		end
	end
end

-- The VIP tag beside the title row, or centred in that row when there is no title. It follows
-- the Pass_VIP attribute (PassService), and TitleLabel is never touched.
local function refreshVipBadge(p: any, character: Model?)
	local head = if character then character:FindFirstChild("Head") else nil
	local tag = if head then head:FindFirstChild("NameTag") else nil
	if not tag then
		return
	end
	if Wear.Enabled() then
		NameTag.SetVip(tag, Participant.IsPlayer(p) and p:GetAttribute(TAG.VipAttribute) == true)
		return
	end
	local badge = tag:FindFirstChild(TAG.VipBadgeName)
	if not Participant.IsPlayer(p) or p:GetAttribute(TAG.VipAttribute) ~= true then
		if badge then
			badge:Destroy()
		end
		return
	end
	local position = if tag:FindFirstChild("TitleLabel")
		then TAG.VipPositionWithTitle
		else TAG.VipPositionAlone
	if badge and badge:IsA("TextLabel") then
		badge.Position = position
		return
	end
	local label = Instance.new("TextLabel")
	label.Name = TAG.VipBadgeName
	label.BackgroundTransparency = 1
	label.Position = position
	label.Size = TAG.VipSize
	label.FontFace = Theme.Fonts.Title.Face
	label.TextSize = TAG.VipTextSize
	label.TextStrokeTransparency = 0.3
	label.TextColor3 = TAG.VipColor
	label.Text = TAG.VipText
	label.Parent = tag
end

function CosmeticService.AttachNameTag(p: any, character: Model, teamColor: Color3?)
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid then
		return
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local old = head:FindFirstChild("NameTag")
	if old then
		old:Destroy()
	end
	local equipped = equippedOf(p)
	local nameRow = row(equipped.NameColor)
	local titleRow = row(equipped.Title)
	if Wear.Enabled() then
		NameTag.Build(head, {
			Name = Participant.DisplayName(p),
			Color = teamColor or (if nameRow then nameRow.Color else nil) or Color3.new(1, 1, 1),
			Title = if Participant.IsPlayer(p) and titleRow then titleRow.Name else nil,
		})
		refreshVipBadge(p, character)
		return
	end
	local tag = Instance.new("BillboardGui")
	tag.Name = "NameTag"
	tag.Size = UDim2.fromOffset(TAG.Size.X, TAG.Size.Y)
	tag.StudsOffset = Vector3.new(0, TAG.StudsOffsetY, 0)
	tag.AlwaysOnTop = false
	tag.MaxDistance = TAG.MaxDistance
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.BackgroundTransparency = 1
	nameLabel.AnchorPoint = Vector2.new(0, 1)
	nameLabel.Position = UDim2.fromScale(0, 1)
	nameLabel.Size = UDim2.fromScale(1, 0.55)
	nameLabel.FontFace = Theme.Fonts.Body.Face
	nameLabel.TextSize = TAG.NameTextSize
	nameLabel.TextStrokeTransparency = 0.3
	nameLabel.Text = Participant.DisplayName(p)
	nameLabel.TextColor3 = teamColor
		or (if nameRow then nameRow.Color else nil)
		or Color3.new(1, 1, 1)
	nameLabel.Parent = tag
	if Participant.IsPlayer(p) and titleRow then
		local titleLabel = Instance.new("TextLabel")
		titleLabel.Name = "TitleLabel"
		titleLabel.BackgroundTransparency = 1
		titleLabel.Size = UDim2.fromScale(1, 0.45)
		titleLabel.FontFace = Theme.Fonts.Body.Face
		titleLabel.TextSize = TAG.TitleTextSize
		titleLabel.TextStrokeTransparency = 0.3
		titleLabel.TextColor3 = TAG.TitleColor
		titleLabel.Text = titleRow.Name
		titleLabel.Parent = tag
	end
	tag.Parent = head
	refreshVipBadge(p, character)
end

-- The look a participant wears: a player's equipped look slots, a bot's Config row.
local function lookFor(p: any): { [string]: any }
	if Participant.IsBot(p) then
		local id = (p :: any).Id
		local index = if type(id) == "number" then (id - 1) % #BOT_LOOKS + 1 else 1
		return BOT_LOOKS[index]
	end
	return equippedOf(p)
end

local function applyLook(p: any, character: Model, teamColor: Color3?)
	CharacterRig.ApplyLook(character, lookFor(p), teamColor)
end

-- Re-dresses a character from the player's equipped cosmetics (bots: look and tag). context is where it is
-- worn (a Shared.Wear Options; nil = the hub); only the kit-art paths read it.
function CosmeticService.Dress(
	p: any,
	character: Model?,
	teamColor: Color3?,
	context: Wear.Options?
)
	if not character then
		return
	end
	clearWorn(character)
	applyLook(p, character, teamColor)
	if Participant.IsPlayer(p) then
		local equipped = equippedOf(p)
		if row(equipped.Head) then
			attachHead(character, equipped.Head, context)
		end
		if row(equipped.Cape) then
			attachCape(character, equipped.Cape, context)
		end
		-- Equipped.Outfit exists only while Meta.Slots has Outfit (Studio until Release 2); absent, row(nil) is nil
		if row(equipped.Outfit) then
			attachOutfit(character, equipped.Outfit, context)
		end
		if row(equipped.DropTrail) then
			attachTrail(character, equipped.DropTrail)
		end
	end
	CosmeticService.AttachNameTag(p, character, teamColor)
end

-- Hub bots: a cape and a hat from Config.Meta.HubBots.Looks, never a player's items.
function CosmeticService.DressBotLook(bot: any, character: Model, lookIndex: number)
	clearWorn(character)
	applyLook(bot, character, nil)
	local look = META.HubBots.Looks[lookIndex]
	if look then
		if row(look.Head) then
			attachHead(character, look.Head)
		end
		if row(look.Cape) then
			attachCape(character, look.Cape)
		end
	end
	CosmeticService.AttachNameTag(bot, character, nil)
end

function CosmeticService.KillLine(killer: any, victim: any): string
	local equipped = equippedOf(killer)
	local r = row(equipped.KillMessage)
	local template = if r and r.Text then r.Text else COS.DefaultKillLine
	local out = string.gsub(template, "{killer}", function()
		return Participant.DisplayName(killer)
	end)
	out = string.gsub(out, "{victim}", function()
		return Participant.DisplayName(victim)
	end)
	return out
end

local function mirror(player: Player)
	local profile = StatsService.Read(player)
	if not profile then
		return
	end
	for _, slot in META.Slots do
		local id = profile.Equipped[slot]
		player:SetAttribute("Cos_" .. slot, if type(id) == "string" then id else "")
	end
end

local function inHub(player: Player): boolean
	return player:GetAttribute("Mode") == nil
end

local function equip(player: Player, slot: unknown, cosmeticId: unknown)
	if not RateLimiter.Guard(player, "Locker_Equip", true, true) then
		return
	end
	if type(slot) ~= "string" or not SLOT_SET[slot] then
		return
	end
	local profile = StatsService.Read(player)
	if not profile then
		return
	end
	local value: string
	if cosmeticId == false then
		value = "" -- a look slot's "" is the default look
	elseif RateLimiter.IsId(cosmeticId) then
		local id = cosmeticId :: string
		local r = COS.Rows[id]
		if not r or r.Slot ~= slot then
			return
		end
		if not profile.Owned.Cosmetics[id] and r.Free ~= true then
			StatsService.Result(player, "Error", { code = "notowned", cosmeticId = id })
			return
		end
		value = id
	else
		return
	end
	if profile.Equipped[slot] == value then
		return
	end
	if
		StatsService.Apply(
			player,
			{ { Op = "Set", Path = "Equipped." .. slot, Value = value } },
			"Locker_Equip"
		)
	then
		if inHub(player) then
			CosmeticService.Dress(player, player.Character, nil)
		end
	end
end

-- Studio only (MetaHarness C40): the path a Locker_Equip remote takes.
function CosmeticService._TestEquip(player: Player, slot: string, cosmeticId: string | boolean)
	assert(Config.IsStudio, "_TestEquip runs in Studio only")
	equip(player, slot, cosmeticId)
end

function CosmeticService.Init()
	Net.Get("Locker_Equip").OnServerEvent:Connect(equip)
	StatsService.OnChanged(function(player, reason)
		mirror(player)
		if reason == "load" and inHub(player) and player.Character then
			CosmeticService.Dress(player, player.Character, nil)
		end
		refreshVipBadge(player, player.Character)
	end)
	for _, player in Players:GetPlayers() do
		mirror(player)
	end
end

return CosmeticService
