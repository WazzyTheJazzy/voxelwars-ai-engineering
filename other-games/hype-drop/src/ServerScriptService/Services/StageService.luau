--!strict
-- StageService: the 8 booths and everything physical on them (architecture.md revision 2 A:393-413;
-- revision 3 A4 and C4; revision 3.1 RB1, RB5, F6 and F8). It assigns booths, places and anchors each
-- owner's character on its DeckSpot wearing the DJ headphones, clones gear templates onto the booth's
-- anchors, swaps venue backdrops, recolours the glow parts, shows the pit fans and the crowd field
-- rows, and writes the NamePlate. Sole writer of the player attribute BoothIndex, the booth
-- attributes OwnerUserId, Venue, SwapBeat, FansVisible, Glow and BossWins, the gear model attributes
-- Level and SpawnBeat and the backdrop attribute VenueId (RhythmService writes the booth's
-- DropStartBeat, DropEndBeat and Combo). Booths are found by their Booth tag and BoothIndex
-- attribute. Requires PlayerData (get only) and the config, never another service, so every service
-- may require it.
--
-- Gear (F6, RB1): a first level clones Templates.Gear.<id> with
-- PivotTo(AnchorRoot.Anchor_<id>.WorldCFrame) (never WorldPivot), then wires every Beam named
-- LightCone<n> to AnchorRoot.ConeTarget<n> and every LaserBeam<n> to AnchorRoot.LaserTarget<n> by
-- name (rev 3 A4). Later levels only raise the model's Level; the part count never changes.
-- SpawnBeat is the beat of the current track the piece lands on (the client drops it on its cable
-- then), or -1 when it is already on stage; markLanded sets it back to -1 once it has landed, so a
-- late joiner never replays an old landing.
-- Venues (reports/c2/roblox-architect-showtime.md FD2): applyVenue sets the booth's SwapBeat, then
-- Venue, at once. A SwapBeat of 0 or more (the current track's last closing beat; in a Gap, the
-- coming track's) books a pending swap: the Backdrop (a clone of Templates.Venues.<id> pivoted at
-- (cx, Stage.DeckTopY, Stage.VenuePivotZ), attribute VenueId), the pit fans, the CrowdField rows and
-- the NamePlate change when SetService ends that track (flushSwaps), and SwapBeat goes back to -1
-- in the same frame. SwapBeat -1 swaps at once (join, dev Venue, Showcase). A venue swap never
-- touches the gear. Leaving or a re-applied profile drops a pending swap; the Showcase skin ignores
-- pending swaps.
-- Fans (rev 3 A4; Showtime FD2): FansVisible = min(Stage.FansMax, pitBase + floor(total gear levels
-- / Stage.LevelsPerFan) + the pitBonus of every Content.FanMilestones row the owner's lifetime Fans
-- have reached). A visible card shows its Impostor Decal (Decal Transparency 0; the card Part
-- stays at 1 unless its Decal has no texture, the stand-in case); a hidden card hides both.
-- CrowdField.Row<k>.Strip shows for k <= the venue's crowdRows. The NamePlate's four labels always
-- show the booth's state: DisplayName or "OPEN", the venue, the Fans and the boss trophies; the
-- booth's BossWins attribute carries the trophy count (0 on an empty booth) for every client.
-- Headphones (F8, RB6): a clone of Assets.Accessories.DJHeadphones through Humanoid:AddAccessory
-- inside pcall on every placement; no SurfaceAppearance or EmissiveTint write. An avatar that
-- rejects it plays on without it.
-- The story (reports/c4/roblox-architect-story.md): ModeService claims the booth after a mode choice
-- (assignBooth in the arena, assignBoothAt(Story.SoloBooth) on a story server) and marks a player who
-- waits without one with markBoothless (BoothIndex 0).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)

type Profile = PlayerData.Profile

type FanCard = {
	part: BasePart,
	decal: Decal?,
	fanIndex: number,
}

type BoothRef = {
	index: number,
	model: Model,
	anchorRoot: BasePart,
	deckSpot: BasePart,
	gearFolder: Instance,
	deckLights: BasePart,
	glowStrip: BasePart,
	nameLabel: TextLabel,
	venueLabel: TextLabel,
	fansLabel: TextLabel,
	trophyLabel: TextLabel,
	fans: { FanCard }, -- ordered by FanIndex
	strips: { [number]: Texture }, -- CrowdField row k -> its Strip
	backdropPivot: CFrame,
	owner: Player?,
	appliedVenue: number, -- the venue whose backdrop shows now
	pendingVenue: number?, -- a booked venue whose backdrop lands at the track's end (flushSwaps)
}

local Attr = Content.Attributes
local Stage = Balance.Stage

local NO_OWNER = 0 -- OwnerUserId of an empty booth
local NO_BOOTH = 0 -- BoothIndex of a player without a booth
local NO_BEAT = -1 -- SwapBeat / SpawnBeat: applied at once, nothing scheduled
local FIRST_VENUE = 1 -- the Content.Venues index every booth starts in (the Garage)
local SHOWN = 0 -- Transparency
local HIDDEN = 1
local MESSAGE_STAGE_FULL = "StageFull"
local DEV_SHOWCASE = "Showcase"
local PLATE_FANS_KEY = "fans" -- Content.Copy.PlateFans placeholder
local PLATE_COUNT_KEY = "count" -- Content.Copy.PlateTrophies placeholder
local ANCHOR_PREFIX = "Anchor_"
local CONE_BEAM_PATTERN = "^LightCone(%d+)$"
local CONE_TARGET_PREFIX = "ConeTarget"
local LASER_BEAM_PATTERN = "^LaserBeam(%d+)$"
local LASER_TARGET_PREFIX = "LaserTarget"

-- Instance names: the booth and template contract (A:979-1032, rev 3 C4, rev 3.1 RB3-RB5).
local NAME = table.freeze({
	Templates = "Templates",
	GearTemplates = "Gear",
	VenueTemplates = "Venues",
	AssetsFolder = "Assets",
	Accessories = "Accessories",
	AnchorRoot = "AnchorRoot",
	DeckSpot = "DeckSpot",
	Gear = "Gear",
	DJDeck = Assets.DeckTemplate,
	DeckLights = "DeckLights",
	GlowStrip = "GlowStrip",
	NamePlate = "NamePlate",
	PlateGui = "PlateGui",
	NameLabel = "NameLabel",
	VenueLabel = "VenueLabel",
	FansLabel = "FansLabel",
	TrophyLabel = "TrophyLabel",
	CrowdPit = "CrowdPit",
	CrowdField = "CrowdField",
	Strip = "Strip",
	Backdrop = "Backdrop",
	HumanoidRootPart = "HumanoidRootPart",
})

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("StageService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local StageService = {}

local _initialized = false
local _showcase = false -- Studio only (dev Showcase): every booth shows every gear at the top level
local _booths: { [number]: BoothRef } = {}
local _boothOf: { [Player]: BoothRef } = {}
local _gearTemplates: { [string]: Model } = {}
local _venueTemplates: { [string]: Model } = {}
local _headphones: Accessory? = nil

-- Helpers --------------------------------------------------------------------------------------------

local function setIfChanged(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function setText(label: TextLabel, text: string)
	if label.Text ~= text then
		label.Text = text
	end
end

local function setTransparency(target: BasePart | Decal | Texture, value: number)
	if target.Transparency ~= value then
		target.Transparency = value
	end
end

-- The first {key} in a Content.Copy template replaced by value (plain find, no pattern magic).
local function fill(template: string, key: string, value: string): string
	local first, last = string.find(template, "{" .. key .. "}", 1, true)
	if first == nil or last == nil then
		return template
	end
	return string.sub(template, 1, first - 1) .. value .. string.sub(template, last + 1)
end

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function totalLevels(gear: { [string]: number }): number
	local total = 0
	for _, row in Content.Gear do
		local level = gear[row.id]
		if type(level) == "number" and level > 0 then
			total += level
		end
	end
	return total
end

local function ownerProfile(booth: BoothRef): Profile?
	local owner = booth.owner
	if owner == nil then
		return nil
	end
	return PlayerData.get(owner)
end

-- Booth parts ----------------------------------------------------------------------------------------

local function writePlate(booth: BoothRef, profile: Profile?)
	local owner = booth.owner
	local venueRow = Content.Venues[booth.appliedVenue] or Content.Venues[FIRST_VENUE]
	local fans = if profile then profile.fans else 0
	local trophies = if profile then profile.stats.bossClears else 0
	setText(booth.nameLabel, if owner then owner.DisplayName else Content.Copy.PlateOpen)
	setText(booth.venueLabel, venueRow.displayName)
	setText(
		booth.fansLabel,
		fill(Content.Copy.PlateFans, PLATE_FANS_KEY, RhythmMath.formatNumber(fans))
	)
	setText(
		booth.trophyLabel,
		fill(Content.Copy.PlateTrophies, PLATE_COUNT_KEY, RhythmMath.formatNumber(trophies))
	)
	setIfChanged(booth.model, Attr.BossWins, trophies)
end

local function paintGlow(booth: BoothRef, glowId: string)
	local row = Content.GlowById[glowId] or Content.GlowById[PlayerSchema.DEFAULTS.glow]
	local colour = Color3.fromHex(row.hex)
	if booth.deckLights.Color ~= colour then
		booth.deckLights.Color = colour
	end
	if booth.glowStrip.Color ~= colour then
		booth.glowStrip.Color = colour
	end
	setIfChanged(booth.model, Attr.Glow, row.id)
end

local function showFans(booth: BoothRef, visible: number)
	setIfChanged(booth.model, Attr.FansVisible, visible)
	for _, card in booth.fans do
		local shown = card.fanIndex <= visible
		local decal = card.decal
		local partTransparency = HIDDEN
		if decal then
			setTransparency(decal, if shown then SHOWN else HIDDEN)
			if shown and decal.Texture == "" then
				partTransparency = SHOWN -- a stand-in card with no image shows its own colour
			end
		elseif shown then
			partTransparency = SHOWN
		end
		setTransparency(card.part, partTransparency)
	end
end

local function showRows(booth: BoothRef, rows: number)
	for row, strip in booth.strips do
		setTransparency(strip, if row <= rows then SHOWN else HIDDEN)
	end
end

-- The pit fans lifetime Fans add: the pitBonus of every Content.FanMilestones row reached.
local function milestoneFans(fans: number): number
	local bonus = 0
	for _, row in Content.FanMilestones do
		if fans >= row.fans then
			bonus += row.pitBonus
		end
	end
	return bonus
end

local function fansFor(venue: number, profile: Profile?): number
	local venueRow = Content.Venues[venue] or Content.Venues[FIRST_VENUE]
	local fromGear = if profile
		then math.floor(totalLevels(profile.gear) / Stage.LevelsPerFan)
		else 0
	local fromMilestones = if profile then milestoneFans(profile.fans) else 0
	return math.min(Stage.FansMax, venueRow.pitBase + fromGear + fromMilestones)
end

-- The pit fans, the field rows and the NamePlate of the venue that shows now.
local function refreshCrowd(booth: BoothRef)
	local profile = ownerProfile(booth)
	local venueRow = Content.Venues[booth.appliedVenue] or Content.Venues[FIRST_VENUE]
	showRows(booth, venueRow.crowdRows)
	showFans(booth, fansFor(booth.appliedVenue, profile))
	writePlate(booth, profile)
end

-- The venue's backdrop model, cloned only when another venue shows.
local function setBackdrop(booth: BoothRef, venue: number)
	local venueRow = Content.Venues[venue] or Content.Venues[FIRST_VENUE]
	booth.appliedVenue = Content.VenueIndex[venueRow.id]
	local current = booth.model:FindFirstChild(NAME.Backdrop)
	if current and current:GetAttribute(Attr.VenueId) == venueRow.id then
		return
	end
	local template = _venueTemplates[venueRow.id]
	if template == nil then
		return
	end
	local backdrop = template:Clone() :: Model
	backdrop.Name = NAME.Backdrop
	backdrop:PivotTo(booth.backdropPivot)
	backdrop:SetAttribute(Attr.VenueId, venueRow.id)
	if current then
		current:Destroy()
	end
	backdrop.Parent = booth.model
end

-- Every LightCone<n> beam aims at AnchorRoot.ConeTarget<n> and every LaserBeam<n> at
-- AnchorRoot.LaserTarget<n> (rev 3 A4), found by name.
local function wireBeams(model: Model, anchorRoot: BasePart)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("Beam") then
			local cone = string.match(descendant.Name, CONE_BEAM_PATTERN)
			local laser = string.match(descendant.Name, LASER_BEAM_PATTERN)
			local targetName = if cone
				then CONE_TARGET_PREFIX .. cone
				elseif laser then LASER_TARGET_PREFIX .. laser
				else nil
			if targetName then
				local target = anchorRoot:FindFirstChild(targetName)
				if target and target:IsA("Attachment") then
					descendant.Attachment1 = target
				end
			end
		end
	end
end

local function placeGear(booth: BoothRef, gearId: string, level: number, spawnBeat: number)
	local existing = booth.gearFolder:FindFirstChild(gearId)
	if existing then
		setIfChanged(existing, Attr.Level, level)
		return
	end
	local template = _gearTemplates[gearId]
	local anchor = booth.anchorRoot:FindFirstChild(ANCHOR_PREFIX .. gearId)
	if template == nil or anchor == nil or not anchor:IsA("Attachment") then
		warn("StageService: cannot place " .. gearId .. " on Booth" .. booth.index)
		return
	end
	local model = template:Clone() :: Model
	model:PivotTo(anchor.WorldCFrame)
	wireBeams(model, booth.anchorRoot)
	model:SetAttribute(Attr.Level, level)
	model:SetAttribute(Attr.SpawnBeat, spawnBeat)
	model.Parent = booth.gearFolder
end

-- An empty Garage booth: no owner, gear or pending swap; the default glow, the Garage pit, "OPEN".
local function resetBooth(booth: BoothRef)
	booth.pendingVenue = nil
	booth.gearFolder:ClearAllChildren()
	setIfChanged(booth.model, Attr.OwnerUserId, NO_OWNER)
	setIfChanged(booth.model, Attr.SwapBeat, NO_BEAT)
	setIfChanged(booth.model, Attr.Venue, FIRST_VENUE)
	paintGlow(booth, PlayerSchema.DEFAULTS.glow)
	setBackdrop(booth, FIRST_VENUE)
	refreshCrowd(booth)
end

-- Studio only (dev Showcase): every gear at the last venue's cap and the last venue's skin, crowd
-- and rows, for the part-count and performance test.
local function showcaseBooth(booth: BoothRef)
	local lastVenue = #Content.Venues
	local topLevel = Content.Venues[lastVenue].levelCap
	for _, row in Content.Gear do
		placeGear(booth, row.id, topLevel, NO_BEAT)
	end
	setIfChanged(booth.model, Attr.SwapBeat, NO_BEAT)
	setIfChanged(booth.model, Attr.Venue, lastVenue)
	setBackdrop(booth, lastVenue)
	showRows(booth, Content.Venues[lastVenue].crowdRows)
	showFans(booth, Stage.FansMax)
end

-- The owner's whole profile on the booth: venue at once, every owned gear landed, glow, crowd.
local function applyProfileTo(booth: BoothRef, profile: Profile)
	booth.pendingVenue = nil
	setIfChanged(booth.model, Attr.SwapBeat, NO_BEAT)
	setIfChanged(booth.model, Attr.Venue, profile.venue)
	for _, row in Content.Gear do
		local level = profile.gear[row.id]
		if type(level) == "number" and level >= 1 then
			placeGear(booth, row.id, level, NO_BEAT)
		end
	end
	paintGlow(booth, profile.glow)
	if _showcase then
		showcaseBooth(booth)
		return
	end
	setBackdrop(booth, profile.venue)
	refreshCrowd(booth)
end

local function addHeadphones(character: Model, humanoid: Humanoid)
	local template = _headphones
	if template == nil or character:FindFirstChild(Assets.Headphones) then
		return
	end
	local accessory = template:Clone() :: Accessory
	local ok = pcall(function()
		humanoid:AddAccessory(accessory)
	end)
	if not ok then
		accessory:Destroy() -- an avatar that rejects it plays on without it (rev 3 A4)
	end
end

-- Init ------------------------------------------------------------------------------------------------

local function child(parent: Instance, name: string, className: string): Instance
	local found = parent:FindFirstChild(name)
	if found == nil or not found:IsA(className) then
		error(
			"StageService: "
				.. parent:GetFullName()
				.. " needs a "
				.. className
				.. " named "
				.. name
		)
	end
	return found
end

local function makeBooth(model: Model, index: number): BoothRef
	local anchorRoot = child(model, NAME.AnchorRoot, "BasePart") :: BasePart
	local deck = child(model, NAME.DJDeck, "Model")
	local plateGui = child(child(model, NAME.NamePlate, "BasePart"), NAME.PlateGui, "SurfaceGui")
	local fans: { FanCard } = {}
	for _, card in child(model, NAME.CrowdPit, "Folder"):GetChildren() do
		local fanIndex = card:GetAttribute(Attr.FanIndex)
		if card:IsA("BasePart") and type(fanIndex) == "number" then
			local decal = card:FindFirstChild(Assets.ImpostorDecal)
			table.insert(fans, {
				part = card,
				decal = if decal and decal:IsA("Decal") then decal else nil,
				fanIndex = fanIndex,
			})
		end
	end
	table.sort(fans, function(a: FanCard, b: FanCard): boolean
		return a.fanIndex < b.fanIndex
	end)
	local strips: { [number]: Texture } = {}
	for _, rowPart in child(model, NAME.CrowdField, "Folder"):GetChildren() do
		local rowIndex = rowPart:GetAttribute(Attr.Row)
		local strip = rowPart:FindFirstChild(NAME.Strip)
		if type(rowIndex) == "number" and strip and strip:IsA("Texture") then
			strips[rowIndex] = strip
		end
	end
	return {
		index = index,
		model = model,
		anchorRoot = anchorRoot,
		deckSpot = child(model, NAME.DeckSpot, "BasePart") :: BasePart,
		gearFolder = child(model, NAME.Gear, "Folder"),
		deckLights = child(deck, NAME.DeckLights, "BasePart") :: BasePart,
		glowStrip = child(model, NAME.GlowStrip, "BasePart") :: BasePart,
		nameLabel = child(plateGui, NAME.NameLabel, "TextLabel") :: TextLabel,
		venueLabel = child(plateGui, NAME.VenueLabel, "TextLabel") :: TextLabel,
		fansLabel = child(plateGui, NAME.FansLabel, "TextLabel") :: TextLabel,
		trophyLabel = child(plateGui, NAME.TrophyLabel, "TextLabel") :: TextLabel,
		fans = fans,
		strips = strips,
		backdropPivot = CFrame.new(anchorRoot.Position.X, Stage.DeckTopY, Stage.VenuePivotZ),
		owner = nil,
		appliedVenue = FIRST_VENUE, -- init's reset swaps the Garage in if another venue shows
		pendingVenue = nil,
	}
end

local function resolveBooths()
	for _, tagged in CollectionService:GetTagged(Content.Tags.Booth) do
		local index = tagged:GetAttribute(Attr.BoothIndex)
		if
			tagged:IsA("Model")
			and type(index) == "number"
			and index >= 1
			and index <= Stage.BoothCount
			and index % 1 == 0
			and _booths[index] == nil
		then
			_booths[index] = makeBooth(tagged, index)
		end
	end
	for index = 1, Stage.BoothCount do
		if _booths[index] == nil then
			error("StageService: no Booth-tagged Model has BoothIndex " .. index)
		end
	end
end

local function resolveTemplates()
	local templates = child(ServerStorage, NAME.Templates, "Folder")
	local gearFolder = child(templates, NAME.GearTemplates, "Folder")
	for _, row in Content.Gear do
		_gearTemplates[row.id] = child(gearFolder, row.id, "Model") :: Model
	end
	local venueFolder = child(templates, NAME.VenueTemplates, "Folder")
	for _, row in Content.Venues do
		_venueTemplates[row.id] = child(venueFolder, row.id, "Model") :: Model
	end
	local assets = ReplicatedStorage:FindFirstChild(NAME.AssetsFolder)
	local accessories = assets and assets:FindFirstChild(NAME.Accessories)
	local headphones = accessories and accessories:FindFirstChild(Assets.Headphones)
	if headphones and headphones:IsA("Accessory") then
		_headphones = headphones
	else
		warn(
			"StageService: Assets.Accessories."
				.. Assets.Headphones
				.. " is missing; DJs play without"
		)
	end
end

-- Public -----------------------------------------------------------------------------------------------

-- The player owns the booth: BoothIndex, OwnerUserId and the owner's name on the plate.
local function claimBooth(booth: BoothRef, player: Player)
	booth.owner = player
	_boothOf[player] = booth
	setIfChanged(booth.model, Attr.OwnerUserId, player.UserId)
	player:SetAttribute(Attr.BoothIndex, booth.index)
	writePlate(booth, nil)
end

-- The first free booth in Stage.AssignOrder; none free gives BoothIndex 0 and the StageFull toast.
-- A player who already holds a booth keeps it.
function StageService.assignBooth(player: Player)
	if _boothOf[player] ~= nil or player.Parent ~= Players then
		return
	end
	for _, index in Stage.AssignOrder do
		local booth = _booths[index]
		if booth and booth.owner == nil then
			claimBooth(booth, player)
			return
		end
	end
	player:SetAttribute(Attr.BoothIndex, NO_BOOTH)
	notify(player, MESSAGE_STAGE_FULL)
end

-- That booth (a story server's Story.SoloBooth) when it is free, with assignBooth's writes; taken or
-- missing gives BoothIndex 0 and the StageFull toast. A player who already holds a booth keeps it.
function StageService.assignBoothAt(player: Player, index: number)
	if _boothOf[player] ~= nil or player.Parent ~= Players then
		return
	end
	local booth = _booths[index]
	if booth and booth.owner == nil then
		claimBooth(booth, player)
		return
	end
	player:SetAttribute(Attr.BoothIndex, NO_BOOTH)
	notify(player, MESSAGE_STAGE_FULL)
end

-- BoothIndex 0 for a player who holds no booth (an arena player choosing a mode; a story server's
-- guest, with the StageFull toast when stageFull is true). A booth holder is left alone.
function StageService.markBoothless(player: Player, stageFull: boolean)
	if _boothOf[player] ~= nil or player.Parent ~= Players then
		return
	end
	player:SetAttribute(Attr.BoothIndex, NO_BOOTH)
	if stageFull then
		notify(player, MESSAGE_STAGE_FULL)
	end
end

-- The character's root to DeckSpot + Stage.RootHeightOffset, anchored, unable to walk or jump, with
-- the DJ headphones. Runs in its own thread: it waits for the root part and one Heartbeat after the
-- spawn. A player without a booth stays at the SpawnLocation.
function StageService.placeAtDeck(player: Player, character: Model)
	task.spawn(function()
		local root = character:WaitForChild(NAME.HumanoidRootPart, Stage.CharacterWaitSeconds)
		if root == nil or not root:IsA("BasePart") then
			return
		end
		RunService.Heartbeat:Wait()
		local booth = _boothOf[player]
		if booth == nil or character.Parent == nil or player.Character ~= character then
			return
		end
		character:PivotTo(booth.deckSpot.CFrame + Vector3.new(0, Stage.RootHeightOffset, 0))
		root.Anchored = true
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0
			humanoid.UseJumpPower = true
			humanoid.JumpPower = 0
			addHeadphones(character, humanoid)
		end
	end)
end

-- Join: the venue at once, every owned gear on stage, the glow, the crowd and the plate.
function StageService.applyProfile(player: Player)
	local booth = _boothOf[player]
	local profile = PlayerData.get(player)
	if booth == nil or profile == nil then
		return
	end
	applyProfileTo(booth, profile)
end

-- A first level clones the gear onto its anchor (SpawnBeat = spawnBeat); a later level raises Level.
function StageService.applyGear(player: Player, gearId: string, level: number, spawnBeat: number)
	local booth = _boothOf[player]
	if booth == nil or Content.GearById[gearId] == nil then
		return
	end
	placeGear(booth, gearId, level, spawnBeat)
end

-- The piece has landed: SpawnBeat back to -1.
function StageService.markLanded(player: Player, gearId: string)
	local booth = _boothOf[player]
	local model = if booth then booth.gearFolder:FindFirstChild(gearId) else nil
	if model then
		setIfChanged(model, Attr.SpawnBeat, NO_BEAT)
	end
end

-- Venue_Book and dev Venue: SwapBeat and Venue now. A swapBeat of 0 or more books the backdrop, rows,
-- fans and plate for that track's end (flushSwaps); -1 swaps them at once.
function StageService.applyVenue(player: Player, venue: number, swapBeat: number)
	local booth = _boothOf[player]
	if booth == nil or Content.Venues[venue] == nil then
		return
	end
	setIfChanged(booth.model, Attr.SwapBeat, swapBeat)
	setIfChanged(booth.model, Attr.Venue, venue)
	if swapBeat >= 0 then
		booth.pendingVenue = venue
		return
	end
	booth.pendingVenue = nil
	if not _showcase then -- the showcase skin stays until dev Showcase(false) re-applies every profile
		setBackdrop(booth, venue)
		refreshCrowd(booth)
	end
end

-- SetService, at every track end: each pending swap lands (backdrop, rows, fans, plate), then its
-- booth's SwapBeat goes back to -1. Returns how many booths swapped; under the Showcase skin a
-- pending swap is dropped without a swap (dev Showcase(false) re-applies every profile). A swap that
-- throws is warned about and only that booth misses it: its SwapBeat still goes back to -1 and the
-- booths after it still swap.
function StageService.flushSwaps(): number
	local swapped = 0
	for index = 1, Stage.BoothCount do
		local booth = _booths[index]
		local venue = if booth then booth.pendingVenue else nil
		if booth and venue then
			booth.pendingVenue = nil
			if booth.owner and not _showcase then
				local ok, err = pcall(setBackdrop, booth, venue)
				if ok then
					ok, err = pcall(refreshCrowd, booth)
				end
				if ok then
					swapped += 1
				else
					warn(
						"StageService: the venue swap on Booth"
							.. index
							.. " failed: "
							.. tostring(err)
					)
				end
			end
			setIfChanged(booth.model, Attr.SwapBeat, NO_BEAT)
		end
	end
	return swapped
end

-- DeckLights and GlowStrip in the owner's selected glow, and the booth's Glow attribute.
function StageService.applyGlow(player: Player)
	local booth = _boothOf[player]
	local profile = PlayerData.get(player)
	if booth == nil or profile == nil then
		return
	end
	paintGlow(booth, profile.glow)
end

-- FansVisible and the cards, from the venue that shows, the owner's gear levels and Fans milestones.
function StageService.setFans(player: Player)
	local booth = _boothOf[player]
	if booth == nil or _showcase then
		return
	end
	showFans(booth, fansFor(booth.appliedVenue, ownerProfile(booth)))
end

-- The NamePlate's four labels: DisplayName, venue, Fans, boss trophies.
function StageService.writeNamePlate(player: Player)
	local booth = _boothOf[player]
	if booth == nil then
		return
	end
	writePlate(booth, ownerProfile(booth))
end

-- 1..Stage.BoothCount, or 0 without a booth.
function StageService.boothIndexOf(player: Player): number
	local booth = _boothOf[player]
	return if booth then booth.index else NO_BOOTH
end

-- The player's Booth model (RhythmService writes its DropStartBeat, DropEndBeat and Combo).
function StageService.boothModel(player: Player): Model?
	local booth = _boothOf[player]
	return if booth then booth.model else nil
end

-- Every Booth model, in BoothIndex order.
function StageService.boothModels(): { Model }
	local models: { Model } = {}
	for index = 1, Stage.BoothCount do
		local booth = _booths[index]
		if booth then
			table.insert(models, booth.model)
		end
	end
	return models
end

-- Leave: the headphones off, the gear destroyed, the booth back to an empty Garage.
function StageService.clear(player: Player)
	local booth = _boothOf[player]
	_boothOf[player] = nil
	local character = player.Character
	local headphones = if character then character:FindFirstChild(Assets.Headphones) else nil
	if headphones then
		headphones:Destroy()
	end
	if booth == nil then
		return
	end
	booth.owner = nil
	resetBooth(booth)
	if _showcase then
		showcaseBooth(booth)
	end
end

-- Studio only; only Main's DevHooks reaches it. Showcase(true): every booth gets every gear at the
-- last venue's cap and the last venue's skin; Showcase(false) puts every booth back.
function StageService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("StageService.dev is Studio only")
	end
	if op ~= DEV_SHOWCASE then
		return "unknown op"
	end
	if type(first) ~= "boolean" then
		return "bad arguments"
	end
	_showcase = first
	for index = 1, Stage.BoothCount do
		local booth = _booths[index]
		if first then
			showcaseBooth(booth)
		else
			booth.gearFolder:ClearAllChildren()
			local profile = ownerProfile(booth)
			if profile then
				applyProfileTo(booth, profile)
			else
				resetBooth(booth)
			end
		end
	end
	return "ok showcase " .. tostring(first)
end

-- Finds the booths and templates (a missing one is a build error) and empties every booth.
function StageService.init()
	if _initialized then
		return
	end
	_initialized = true
	resolveTemplates()
	resolveBooths()
	for index = 1, Stage.BoothCount do
		resetBooth(_booths[index])
	end
end

return table.freeze(StageService)
