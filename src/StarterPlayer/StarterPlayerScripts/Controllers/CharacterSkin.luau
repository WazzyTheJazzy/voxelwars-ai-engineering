--!strict
--[[
	CharacterSkin (client)
	======================
	Paints every VW_Rig with client-local Texture instances from its server-set
	LookSkin / LookHair / LookEyes / TeamColor attributes (architecture-fidelity
	section 5). The server only sets the attributes and the fallback part colours,
	so a rig with no textures, or a far one, still reads right.

	Images come from Decal carriers, ReplicatedStorage.Assets.Character.
	{Skins, Hair, Eyes, Band}.<RowId> (.Texture holds the id). A missing carrier
	skips that layer: Hair_Default and Eyes_Default have none (baked into the skin).
	A rig wearing a hat (Meta.Character.HatName), or a class gear head piece marked GearHidesHair (a brim
	or a rim; Theme.Polish only), gets no hair on HairHiddenUnderHat faces. With Theme.KitArt on, a kit hat
	whose KitHidesHair attribute is false (a crown, a halo) leaves the hair on; a hat with no such attribute
	(every voxel hat) hides it as before (Slice 10 decision 12).
	With Theme.KitArt on, a worn kit outfit (Cosmetic_Outfit) takes the Skin and Band layers off the
	SkinLayout.HiddenUnderOutfit faces of every part one of its pieces sits on (its KitPart): a Texture
	draws through the garment's thin sides (R2-S10-OUTFITGAP). An outfit the phone cull hides (its KitCulled,
	set by AnimationPlayer) counts as not worn; pieces that stream in later and the cull mark both repaint.
	With the switch off every face is painted and nothing here watches an outfit.
	All crop math lives in Shared.SkinLayout.

	Textures exist only within SkinDistance of the camera or the local character
	(SkinHysteresis beyond it they go). A HitFlinch cue tints the rig for Anim.HitTintSeconds; Statue
	rigs are gilded with Meta.Character.StatueTint.

	API: Init(), Apply(model) paints a local clone at once, Count(model).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local SkinLayout = require(Shared:WaitForChild("SkinLayout"))
local Theme = require(Shared:WaitForChild("Theme"))

local ANIM = Config.Anim
local LOOKS = Config.Meta.Character
local RIG_TAG = Config.Character.Rig.Tag
local TEXTURE_NAME = LOOKS.TextureName
-- Art px off every edge of a cell (R2-S10-SKINEDGE). Every layer takes the same inset, so the hair,
-- eyes and band stay on the skin pixels they were drawn over.
local SKIN_CROP_INSET: number = LOOKS.SkinCropInsetPixels
local WATCHED = { "LookSkin", "LookHair", "LookEyes", "TeamColor", "Statue" }
local WHITE = Color3.new(1, 1, 1)
local PART_COUNT = 6
local GEAR = Config.Meta.ClassGear -- nil with Theme.Polish off, and then neither name below exists
local GEAR_HEAD: string? = if GEAR then GEAR.Prefix .. "Head" else nil
local GEAR_HIDES_HAIR: string? = if GEAR then GEAR.HidesHairAttribute else nil
-- A kit hat's own word on hair (Theme.KitArt only). Nil with the switch off, and then every worn hat hides it.
local KIT_HIDES_HAIR: string? = if Theme.KitArt.Enabled
	then Theme.KitArt.Attributes.HidesHair
	else nil
-- A worn kit outfit, the attribute naming the rig part each piece sits on, and the phone cull's mark (Theme.KitArt
-- only). Nil with the switch off, and then no outfit is looked for and every face keeps its skin and band.
local OUTFIT_NAME: string? = if Theme.KitArt.Enabled then Theme.Wardrobe.Wear.OutfitName else nil
local KIT_PART: string? = if Theme.KitArt.Enabled then Theme.KitArt.Attributes.Part else nil
local OUTFIT_CULLED: string? = if Theme.KitArt.Enabled then Theme.KitArt.Attributes.Culled else nil

type Painted = { Texture: Texture, Color: Color3 }
type Tracked = {
	Model: Model,
	Built: boolean,
	Parts: number,
	Painted: { Painted },
	Connections: { RBXScriptConnection },
	Dirty: boolean,
	TintToken: number,
	PartColors: { [BasePart]: Color3 }?,
}

local CharacterSkin = {}

local tracked: { [Model]: Tracked } = {}
local initialized = false

local function carrier(kind: string, rowId: string?): string?
	if not rowId then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local root = assets and assets:FindFirstChild(LOOKS.AssetsFolder)
	local folder = root and root:FindFirstChild(LOOKS.CarrierFolders[kind])
	local decal = folder and folder:FindFirstChild(rowId)
	if decal and decal:IsA("Decal") and decal.Texture ~= "" then
		return decal.Texture
	end
	return nil
end

local function stringAttr(model: Model, name: string): string?
	local value = model:GetAttribute(name)
	return if type(value) == "string" then value else nil
end

local function clear(model: Model)
	for partName in SkinLayout.PartIndex do
		local part = model:FindFirstChild(partName)
		if part then
			for _, child in part:GetChildren() do
				if child:IsA("Texture") and child.Name == TEXTURE_NAME then
					child:Destroy()
				end
			end
		end
	end
end

-- The rig parts a worn kit outfit's pieces sit on (each piece's KitPart), or nil: no outfit, one the phone cull
-- hides (AnimationPlayer marks it KitCulled), or the switch off.
local function outfitParts(model: Model): { [string]: boolean }?
	if not OUTFIT_NAME or not KIT_PART or not OUTFIT_CULLED then
		return nil
	end
	local outfit = model:FindFirstChild(OUTFIT_NAME)
	if not outfit or outfit:GetAttribute(OUTFIT_CULLED) == true then
		return nil
	end
	local parts: { [string]: boolean } = {}
	for _, inst in outfit:GetDescendants() do
		if inst:IsA("BasePart") then
			local partName = inst:GetAttribute(KIT_PART)
			if type(partName) == "string" then
				parts[partName] = true
			end
		end
	end
	return if next(parts) ~= nil then parts else nil
end

--[[
	One layer over every face it has a cell for. The Texture is fully set up
	before it is parented, and its crop always comes from SkinLayout.Crop.
	`outfit` (outfitParts) leaves the faces a worn outfit piece covers bare.
]]
local function paintLayer(
	model: Model,
	kind: string,
	image: string?,
	color: Color3,
	out: { Painted },
	skipFaces: { [string]: boolean }?,
	outfit: { [string]: boolean }?
)
	if not image then
		return
	end
	for partName in SkinLayout.PartIndex do
		local part = model:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			local covered = outfit ~= nil and outfit[partName] == true
			for _, face in SkinLayout.FaceOrder do
				local region = SkinLayout.Region(kind, partName, face)
				local skipped = skipFaces ~= nil and skipFaces[face.Name] == true
				if covered and SkinLayout.IsHiddenUnderOutfit(partName, face) then
					skipped = true
				end
				if region and not skipped and not SkinLayout.IsHidden(partName, face) then
					local faceSize = SkinLayout.FaceSize(part.Size, face)
					local crop = SkinLayout.Crop(region, faceSize, SKIN_CROP_INSET)
					local texture = Instance.new("Texture")
					texture.Name = TEXTURE_NAME
					texture.Texture = image
					texture.Face = face
					texture.StudsPerTileU = crop.StudsPerTileU
					texture.StudsPerTileV = crop.StudsPerTileV
					texture.OffsetStudsU = crop.OffsetStudsU
					texture.OffsetStudsV = crop.OffsetStudsV
					texture.ZIndex = LOOKS.ZIndex[kind]
					texture.Color3 = color
					texture.Parent = part
					table.insert(out, { Texture = texture, Color = color })
				end
			end
		end
	end
end

-- A worn hat, or a gear head piece that hides hair, keeps the hair off the faces under it. A kit hat whose
-- KitHidesHair is false leaves it on; a hat without the attribute (a voxel hat) hides it, as it always did.
local function hidesHair(model: Model): boolean
	local hat = model:FindFirstChild(LOOKS.HatName)
	if hat then
		return KIT_HIDES_HAIR == nil or hat:GetAttribute(KIT_HIDES_HAIR) ~= false
	end
	local piece = if GEAR_HEAD then model:FindFirstChild(GEAR_HEAD) else nil
	return piece ~= nil and GEAR_HIDES_HAIR ~= nil and piece:GetAttribute(GEAR_HIDES_HAIR) == true
end

local function paint(model: Model): { Painted }
	clear(model)
	local out: { Painted } = {}
	local statue = model:GetAttribute("Statue") == true
	local base = if statue then LOOKS.StatueTint else WHITE
	local worn = outfitParts(model) -- nil with Theme.KitArt off
	paintLayer(model, "Skin", carrier("Skin", stringAttr(model, "LookSkin")), base, out, nil, worn)
	local hairSkip = if hidesHair(model) then LOOKS.HairHiddenUnderHat else nil
	paintLayer(model, "Hair", carrier("Hair", stringAttr(model, "LookHair")), base, out, hairSkip)
	paintLayer(model, "Eyes", carrier("Eyes", stringAttr(model, "LookEyes")), base, out)
	local team = model:GetAttribute("TeamColor")
	if typeof(team) == "Color3" then
		paintLayer(model, "Band", carrier("Band", LOOKS.BandCarrier), team, out, nil, worn)
	end
	if statue then
		for partName in SkinLayout.PartIndex do
			local part = model:FindFirstChild(partName)
			if part and part:IsA("BasePart") then
				part.Color = LOOKS.StatueTint
			end
		end
	end
	return out
end

local function presentParts(model: Model): number
	local count = 0
	for partName in SkinLayout.PartIndex do
		if model:FindFirstChild(partName) then
			count += 1
		end
	end
	return count
end

local function rebuild(entry: Tracked)
	-- A repaint during a hit flash still gives the body parts their colours back.
	if entry.PartColors then
		for part, color in entry.PartColors do
			part.Color = color
		end
		entry.PartColors = nil
	end
	entry.Painted = paint(entry.Model)
	entry.Built = true
	entry.Parts = presentParts(entry.Model)
end

local function strip(entry: Tracked)
	clear(entry.Model)
	table.clear(entry.Painted)
	entry.Built = false
	entry.Parts = 0
end

local function restoreTint(entry: Tracked)
	for _, painted in entry.Painted do
		painted.Texture.Color3 = painted.Color
	end
	if entry.PartColors then
		for part, color in entry.PartColors do
			part.Color = color
		end
		entry.PartColors = nil
	end
end

-- Damage flash: every Texture and body part, then back (a later hit extends it).
local function hitTint(entry: Tracked)
	local token = entry.TintToken + 1
	entry.TintToken = token
	if not entry.PartColors then
		local colors: { [BasePart]: Color3 } = {}
		for partName in SkinLayout.PartIndex do
			local part = entry.Model:FindFirstChild(partName)
			if part and part:IsA("BasePart") then
				colors[part] = part.Color
				part.Color = ANIM.HitTint
			end
		end
		entry.PartColors = colors
	end
	for _, painted in entry.Painted do
		painted.Texture.Color3 = ANIM.HitTint
	end
	task.delay(ANIM.HitTintSeconds, function()
		if entry.TintToken == token then
			restoreTint(entry)
		end
	end)
end

local function track(model: Instance)
	if not model:IsA("Model") or tracked[model] or not model:IsDescendantOf(workspace) then
		return
	end
	local entry: Tracked = {
		Model = model,
		Built = false,
		Parts = 0,
		Painted = {},
		Connections = {},
		Dirty = false,
		TintToken = 0,
		PartColors = nil,
	}
	tracked[model] = entry
	local flinch = table.find(ANIM.Clips, "HitFlinch")
	local stumble = table.find(ANIM.Clips, "Stumble_Back") -- nil with the voxel pack off
	table.insert(
		entry.Connections,
		model:GetAttributeChangedSignal("AnimCue"):Connect(function()
			local value = model:GetAttribute("AnimCue")
			local clip = if type(value) == "number" then value % ANIM.CueEncodeBase else nil
			if clip and (clip == flinch or clip == stumble) then
				hitTint(entry)
			end
		end)
	)
	-- Several things change together on a Dress: repaint once, after them.
	local function queueRepaint()
		if entry.Built and not entry.Dirty then
			entry.Dirty = true
			task.defer(function()
				entry.Dirty = false
				if entry.Built and tracked[model] == entry then
					rebuild(entry)
				end
			end)
		end
	end
	for _, name in WATCHED do
		table.insert(entry.Connections, model:GetAttributeChangedSignal(name):Connect(queueRepaint))
	end
	-- A hat, or a gear head piece, arriving or going changes which faces get hair; a kit outfit (Theme.KitArt only),
	-- which faces get skin and band.
	local function onChild(child: Instance)
		if child.Name == LOOKS.HatName or child.Name == GEAR_HEAD or child.Name == OUTFIT_NAME then
			queueRepaint()
		end
	end
	-- A kit outfit's pieces that stream in after it, and the phone cull's mark on it, change which faces get skin
	-- (Theme.KitArt only). Only the newest outfit is watched: the last one's two connections go when the next comes,
	-- and every connection goes on untrack.
	local outfitWatch: { RBXScriptConnection } = {}
	local function watchOutfit(child: Instance)
		if not OUTFIT_NAME or not OUTFIT_CULLED or child.Name ~= OUTFIT_NAME then
			return
		end
		for _, connection in outfitWatch do
			connection:Disconnect()
			local index = table.find(entry.Connections, connection)
			if index then
				table.remove(entry.Connections, index)
			end
		end
		local onPiece = child.DescendantAdded:Connect(function(inst: Instance)
			if inst:IsA("BasePart") then
				queueRepaint()
			end
		end)
		local onCull = child:GetAttributeChangedSignal(OUTFIT_CULLED):Connect(queueRepaint)
		outfitWatch = { onPiece, onCull }
		table.insert(entry.Connections, onPiece)
		table.insert(entry.Connections, onCull)
	end
	local function onAdded(child: Instance)
		onChild(child)
		watchOutfit(child)
	end
	local added = if OUTFIT_NAME then onAdded else onChild -- the switch off: exactly today's listener
	table.insert(entry.Connections, model.ChildAdded:Connect(added))
	table.insert(entry.Connections, model.ChildRemoved:Connect(onChild))
	if OUTFIT_NAME then
		local worn = model:FindFirstChild(OUTFIT_NAME)
		if worn then
			watchOutfit(worn)
		end
	end
end

local function untrack(model: Instance)
	local entry = if model:IsA("Model") then tracked[model] else nil
	if entry then
		for _, connection in entry.Connections do
			connection:Disconnect()
		end
		tracked[entry.Model] = nil
	end
end

local function scan()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local cameraPos = camera.CFrame.Position
	local character = Players.LocalPlayer.Character
	local localRoot = character and character:FindFirstChild("HumanoidRootPart")
	local near = LOOKS.SkinDistance
	local far = near + LOOKS.SkinHysteresis
	for model, entry in tracked do
		local root = model:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local distance = (root.Position - cameraPos).Magnitude
			if localRoot and localRoot:IsA("BasePart") then
				distance = math.min(distance, (root.Position - localRoot.Position).Magnitude)
			end
			if not entry.Built then
				if distance <= near then
					rebuild(entry)
				end
			elseif distance > far then
				strip(entry)
			elseif entry.Parts < PART_COUNT then
				-- Parts that replicated after the first paint.
				rebuild(entry)
			end
		end
	end
end

-- Paints a local clone (the Locker preview) right now, whatever its distance.
function CharacterSkin.Apply(model: Model)
	paint(model)
end

function CharacterSkin.Count(model: Model): number
	local count = 0
	for partName in SkinLayout.PartIndex do
		local part = model:FindFirstChild(partName)
		if part then
			for _, child in part:GetChildren() do
				if child:IsA("Texture") and child.Name == TEXTURE_NAME then
					count += 1
				end
			end
		end
	end
	return count
end

function CharacterSkin.Init()
	if initialized then
		return
	end
	initialized = true
	for _, model in CollectionService:GetTagged(RIG_TAG) do
		track(model)
	end
	CollectionService:GetInstanceAddedSignal(RIG_TAG):Connect(track)
	CollectionService:GetInstanceRemovedSignal(RIG_TAG):Connect(untrack)
	task.spawn(function()
		while true do
			scan()
			task.wait(LOOKS.SkinScanSeconds)
		end
	end)
end

return CharacterSkin
