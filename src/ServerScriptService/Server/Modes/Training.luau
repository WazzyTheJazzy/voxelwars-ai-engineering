--!strict
--[[
	Training
	========
	A private arena for one player (ui/CONTRACT-polish.md). Never queued: Services.TrainingService starts it, and
	Main never lists it. It is the Bed Wars and Sky Wars parts themselves, on one island: the same generators, bed,
	shop and chest code. It does not call itself Bed Wars, whose CanPlace needs team spawns and whose Tick runs
	Sudden Death.

	NoRewards: nothing here reaches the saved profile. The class and upgrade trial (match.Data.Trial) lives on the
	match, LoadoutService reads it, and it ends with the match. There is no timer and no winner: only the owner
	leaving ends it, and then the arena closes at once.

	match.Players[1] is always the owner, a real Player in play; every other participant is a dummy or the fighter.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Blocks = require(Shared:WaitForChild("Blocks"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))

local Server = script.Parent.Parent
local Kit = require(Server:WaitForChild("Kit"))
local MapRows = require(Server:WaitForChild("MapRows"))
local Participant = require(Server:WaitForChild("Participant"))
local BotNav = require(Server:WaitForChild("Bots"):WaitForChild("BotNav"))
local Services = Server:WaitForChild("Services")
local BotService = require(Services:WaitForChild("BotService"))
local CharacterService = require(Services:WaitForChild("CharacterService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local BedWars = require(script.Parent:WaitForChild("BedWars"))
local SkyWars = require(script.Parent:WaitForChild("SkyWars"))

type Participant = Participant.Participant

local TRAINING = Config.Training
local ARENA = TRAINING.Arena
local COPY = TRAINING.Copy
local META = Config.Meta
local ARMOR_LEVELS = Config.ArmorLevels
local RESOURCES = META.MatchHud.Resources
local KNIFE = "Knife"
local PRACTICE_TEAM = "Practice" -- the bed's team, with nobody on it
local PURCHASE_FIELDS = { "Armor", "Shears", "Axe", "Pickaxe" } -- what BedWars.CanBuy and GrantPurchase keep

local Mode = {}
Mode.Id = TRAINING.ModeId
Mode.DisplayName = "Training"
Mode.Description = "Everything to try, and nothing saved."
Mode.Color = Color3.fromRGB(85, 255, 170)
Mode.MinPlayers = 1
Mode.MaxPlayers = 1
Mode.AllowBuilding = true
Mode.NoRewards = true
Mode.LoadoutMode = TRAINING.LoadoutMode

-- The Upgrades keeper sells the permanent upgrades' rows for nothing, for this match only.
local upgradeRows: { [number]: any } = {}
for _, id in META.Upgrades.Order do
	local row = META.Upgrades.Rows[id]
	table.insert(upgradeRows, {
		Id = "upgrade_" .. id,
		Category = COPY.UpgradesCategory,
		Name = row.Name,
		Currency = TRAINING.UpgradeCurrency,
		Cost = 0,
		Upgrade = id,
		Color = Mode.Color,
	})
end
Mode.ShopCatalog = table.clone(BedWars.ShopCatalog)
for _, row in upgradeRows do
	table.insert(Mode.ShopCatalog, row)
end

local function standAt(match: any, cell: Vector3, look: Vector3?): CFrame
	return match:StandOn(cell.X, cell.Y, cell.Z, look)
end

local function kioskFrame(match: any, cell: Vector3): CFrame
	local at = match:WorldAt(cell.X, cell.Y, cell.Z) + Vector3.new(0, Config.BLOCK / 2, 0)
	local middle = match:WorldAt(ARENA.Spawn.X, cell.Y, ARENA.Spawn.Z)
		+ Vector3.new(0, Config.BLOCK / 2, 0)
	return CFrame.lookAt(at, middle)
end

local function placeBed(match: any)
	local team = match.Teams[PRACTICE_TEAM]
	for _, cell in ARENA.BedCells do
		match:SetBlock(cell.X, cell.Y, cell.Z, "Bed", { Team = team.Name, Color = team.Color })
	end
	team.Data.BedAlive = true
	match.Data.BedBackAt = nil
end

local function placeMineRow(match: any)
	local row = ARENA.MineRow
	for i, blockId in row.Blocks do
		local x = row.FromX + i - 1
		if not match:GetBlock(x, 1, row.Z) then
			match:SetBlock(x, 1, row.Z, blockId, { Placed = true })
		end
	end
end

local function refillChest(match: any)
	local chest = match.Data.Chests[1]
	if chest then
		chest.Opened = false
		chest.Prompt.Enabled = true
		SkyWars.TintChest(chest.Record, match.Data.ChestColor)
		match.Data.ChestBackAt = nil
	end
end

-- Release 4 Wave B (scratchpad r4wb/contract.md section 6.1): the main island, the void isle VoidGap blocks out, the
-- backstop and the ledge under its ends, from Config.MapFit.Maps.Training.B.
local function buildIslandsB(match: any)
	local rows = MapRows.Rows("Training", "B") :: Config.TrainingMapRows
	local layout = MapRows.Layout("Training", rows, 1, 0)
	for _, isl in layout.Islands do -- Main, then Void
		Kit.Island(
			match,
			isl.Centre.X,
			isl.Centre.Y,
			isl.Centre.Z,
			isl.Radius,
			isl.Top,
			isl.Under,
			isl.Depth
		)
	end
	local back = rows.Backstop
	match:Fill(
		Vector3.new(-back.HalfWidth, 1, back.Z),
		Vector3.new(back.HalfWidth, back.Height, back.Z),
		back.Block
	)
	for _, c in rows.LedgeCells do
		match:SetBlock(c.X, 0, c.Z, "Grass")
		match:SetBlock(c.X, -1, c.Z, "Dirt")
	end
end

function Mode.Build(match: any)
	local variant = MapRows.Pin(match)
	local data = match.Data
	data.Owner = match.Players[1]
	data.Generators = {}
	data.Chests = {}
	data.Released = true -- what SkyWars.OpenChest asks: no cage here
	data.Trial = { Upgrades = {} }
	data.Stats = { Total = 0, StartedAt = 0, LastHit = -math.huge }
	data.AttackerOn = false
	match.Teams[PRACTICE_TEAM] = {
		Name = PRACTICE_TEAM,
		Color = ARENA.BedColor,
		Members = {},
		Index = 1,
		Data = {},
	}

	if variant == "B" then
		buildIslandsB(match)
	else
		Kit.Island(match, 0, 0, 0, ARENA.IslandRadius, "Grass", "Dirt", ARENA.IslandDepth)
		local void = ARENA.VoidIsland
		Kit.Island(match, void.X, 0, void.Z, void.Radius, "Grass", "Dirt", void.Depth)
		local back = ARENA.Backstop
		match:Fill(
			Vector3.new(-back.HalfWidth, 1, back.Z),
			Vector3.new(back.HalfWidth, back.Height, back.Z),
			back.Block
		)
	end
	placeMineRow(match)
	placeBed(match)
	for _, row in ARENA.Generators do
		BedWars.AddGenerator(match, row.X, row.Z, row.Resource)
	end
	local chestCell = ARENA.ChestCell
	SkyWars.AddChest(
		match,
		chestCell.X,
		chestCell.Y,
		chestCell.Z,
		Config.Modes.SkyWars.IslandLoot,
		ARENA.Spawn - chestCell
	)
	local chest = data.Chests[1]
	data.ChestColor = if chest then chest.Record.Part.Color else Blocks.Chest.Color
	ShopService.CreateKiosk(
		match,
		kioskFrame(match, ARENA.ShopCell),
		COPY.ShopLabel,
		BedWars.ShopCatalog
	)
	ShopService.CreateKiosk(
		match,
		kioskFrame(match, ARENA.UpgradesCell),
		COPY.UpgradesLabel,
		upgradeRows
	)
	if variant == "B" then
		local rows = MapRows.Rows("Training", "B") :: Config.TrainingMapRows
		match:SetBuildBounds(rows.BuildMin, rows.BuildMax)
	else
		match:SetBuildBounds(ARENA.BuildMin, ARENA.BuildMax)
	end

	data.Spawn = standAt(match, ARENA.Spawn, ARENA.DummyCells[1] * Vector3.new(0, 0, 1))
	data.Posts = { ARENA.Spawn, ARENA.AttackerCell, ARENA.ShopCell, ARENA.UpgradesCell }
	data.Dummies = {}
	for i, tier in TRAINING.Tiers do
		local bot = match.Players[i + 1]
		local cell = ARENA.DummyCells[i]
		if bot and cell then
			bot.DisplayName = tier.Label
			table.insert(data.Posts, cell)
			table.insert(data.Dummies, {
				Bot = bot,
				Tier = tier,
				Home = standAt(match, cell, Vector3.new(cell.X, cell.Y, ARENA.Spawn.Z)),
				LookAt = match:WorldAt(cell.X, cell.Y, ARENA.Spawn.Z),
				Walking = false,
				BackAt = nil,
			})
		end
	end
	local attacker = match.Players[#TRAINING.Tiers + 2]
	if attacker then
		attacker.DisplayName = TRAINING.AttackerName
		data.Attacker = attacker
	end
end

-- ─── Spawning ──────────────────────────────────────────────────────────────

local function spawnDummy(match: any, dummy: any)
	dummy.BackAt = nil
	dummy.Walking = false
	match:SpawnPlayer(dummy.Bot, dummy.Home, function(bot: Participant)
		local level = if dummy.Tier.Armor then ARMOR_LEVELS[dummy.Tier.Armor] else 0
		Participant.SetAttribute(bot, "Armor", level)
		local humanoid = Participant.Humanoid(bot)
		if humanoid then
			humanoid.MaxHealth = dummy.Tier.MaxHealth
			humanoid.Health = dummy.Tier.MaxHealth
		end
	end)
end

local function armAttacker(match: any)
	local data = match.Data
	if data.AttackerOn and data.Attacker and match:IsAlive(data.Attacker) then
		BotService.SetCommand(data.Attacker, { Kind = "Attack", Target = data.Owner })
	end
end

local function spawnAttacker(match: any)
	local data = match.Data
	data.AttackerBackAt = nil
	match:SpawnPlayer(
		data.Attacker,
		standAt(match, ARENA.AttackerCell, ARENA.Spawn),
		function(bot: Participant)
			InventoryService.Give(bot, TRAINING.AttackerItem, 1)
			InventoryService.SelectItem(bot, TRAINING.AttackerItem)
		end
	)
	armAttacker(match)
end

local function ownerLoadout(match: any, owner: Participant)
	local ps = match:GetState(owner)
	local kept = ps.Data.Hotbar
	if kept then
		-- A death keeps the hotbar: nobody came here to fetch it all again.
		ps.Data.Hotbar = nil
		for _, slot in kept do
			if slot then
				InventoryService.Give(owner, slot.Id, slot.Count)
			end
		end
		if ps.Data.SelectedItem then
			InventoryService.SelectItem(owner, ps.Data.SelectedItem)
		end
	else
		InventoryService.Give(owner, TRAINING.StartItem, 1)
	end
	Participant.SetAttribute(owner, "Armor", ARMOR_LEVELS[ps.Data.Armor or ""] or 0)
end

function Mode.Respawn(match: any, player: Participant)
	local data = match.Data
	if player == data.Owner then
		data.OwnerBackAt = nil
		match:SpawnPlayer(player, data.Spawn, function(p: Participant)
			ownerLoadout(match, p)
		end)
		armAttacker(match)
	end
end

function Mode.SpawnAll(match: any)
	for _, dummy in match.Data.Dummies do
		spawnDummy(match, dummy)
	end
	task.spawn(Mode.Respawn, match, match.Data.Owner)
end

local function fillResources(player: Participant)
	for _, name in RESOURCES do
		local value = Participant.GetAttribute(player, name)
		if type(value) ~= "number" or value < TRAINING.ResourceFloor then
			Participant.SetAttribute(player, name, TRAINING.Resources)
		end
	end
end

function Mode.Start(match: any)
	local owner = match.Data.Owner
	local ps = match:GetState(owner)
	if not ps or not ps.InMatch then
		return -- he left while it loaded
	end
	if Participant.IsPlayer(owner) then
		fillResources(owner)
		Participant.SetAttribute(
			owner,
			TRAINING.ClassAttribute,
			LoadoutService.ClassOf(match, owner)
		)
		Participant.SetAttribute(owner, TRAINING.AttackerAttribute, false)
	end
	match:Title(owner, COPY.StartTitle, COPY.StartSubtitle, Mode.Color, TRAINING.TitleSeconds)
end

-- ─── Panel actions (TrainingService checks who asks) ───────────────────────

function Mode.SetClass(match: any, player: Participant, classId: string)
	match.Data.Trial.Class = classId
	local ps = match:GetState(player)
	for _, field in PURCHASE_FIELDS do
		ps.Data[field] = nil
	end
	ps.Data.Hotbar = nil
	Participant.SetAttribute(player, TRAINING.ClassAttribute, classId)
	Mode.Respawn(match, player)
	LoadoutService.ApplyStartFor(match, player)
	InventoryService.RefreshHeld(player)
	match:Title(
		player,
		COPY.ClassTitle,
		string.format(COPY.ClassSubtitle, META.Classes.Rows[classId].Name),
		Mode.Color,
		TRAINING.TitleSeconds
	)
end

function Mode.ResetDummies(match: any)
	for _, dummy in match.Data.Dummies do
		task.spawn(spawnDummy, match, dummy)
	end
	if not match.Teams[PRACTICE_TEAM].Data.BedAlive then
		placeBed(match)
	end
	refillChest(match)
	placeMineRow(match)
end

function Mode.SetAttacker(match: any, on: boolean)
	local data = match.Data
	local bot = data.Attacker
	if not bot or data.AttackerOn == on then
		return
	end
	data.AttackerOn = on
	Participant.SetAttribute(data.Owner, TRAINING.AttackerAttribute, on)
	if on then
		task.spawn(spawnAttacker, match)
	else
		data.AttackerBackAt = nil
		BotService.SetCommand(bot, nil)
		local ps = match:GetState(bot)
		if ps then
			ps.Alive = false
		end
		CombatService.ClearCredit(bot)
		CharacterService.Despawn(bot)
	end
end

-- ─── Rules ─────────────────────────────────────────────────────────────────

function Mode.CheckWin() end -- nobody wins here; the owner leaving closes it

function Mode.CanDamage(match: any, attacker: Participant, victim: Participant): boolean
	local owner = match.Data.Owner
	return attacker ~= victim and (attacker == owner or victim == owner)
end

-- Every item as its own mode has it. The knife is Murder Mystery's, and the only place it does more than a fist.
function Mode.MeleeDamage(
	_match: any,
	_attacker: Participant,
	_victim: Participant,
	itemId: string?
): number?
	if itemId == KNIFE then
		return Config.Modes.MurderMystery.KnifeDamage
	end
	local item = if itemId then (Items :: any)[itemId] else nil
	return if item and item.Damage then item.Damage else Config.FistDamage
end

local function placedCount(match: any): number
	local placed = 0
	VoxelService.ForEachInArena(match.Arena.Id, function(record: any)
		if record.Placed then
			placed += 1
		end
	end)
	return placed
end

-- What a client can test before the server answers. AudioEvents publishes it; it decides nothing.
function Mode.PlaceRules(match: any): { [string]: any }
	return { Open = placedCount(match) < TRAINING.MaxPlacedBlocks, Reserved = match.Data.Posts }
end

function Mode.CanPlace(match: any, _player: Participant, cell: Vector3): boolean
	local at = cell - match.Arena.OriginCell
	for _, post in match.Data.Posts do
		if at.X == post.X and at.Z == post.Z and at.Y >= 1 and at.Y <= 2 then
			return false -- nobody is entombed where they stand
		end
	end
	if placedCount(match) >= TRAINING.MaxPlacedBlocks then
		local now = os.clock()
		if now >= (match.Data.LimitNoticeAt or 0) then
			match.Data.LimitNoticeAt = now + TRAINING.LimitNoticeSeconds
			match:Notice(COPY.BlockLimit)
		end
		return false
	end
	return true
end

function Mode.CanBreak(_match: any, _player: Participant, record: any): boolean
	return record.Placed or record.Type == "Bed"
end

function Mode.OnBlockBroken(match: any, player: Participant, record: any)
	if record.Type == "Bed" and record.Team == PRACTICE_TEAM then
		BedWars.OnBlockBroken(match, player, record)
		match.Data.BedBackAt = os.clock() + TRAINING.BedRespawn
	end
end

function Mode.OnDeath(match: any, victim: Participant, killer: Participant?)
	local data = match.Data
	if killer and killer ~= victim then
		match:AddKill(killer, false, victim)
		match:Notice(CosmeticService.KillLine(killer, victim), "Kill", killer)
	else
		match:Notice(Participant.DisplayName(victim) .. " died.", "Kill")
	end
	local now = os.clock()
	if victim == data.Owner then
		local ps = match:GetState(victim)
		if ps then
			ps.Data.SelectedItem = (InventoryService.GetSelected(victim))
			ps.Data.Hotbar = InventoryService.Snapshot(victim)
		end
		match:Title(victim, COPY.DiedTitle, COPY.DiedSubtitle, Kit.Red, TRAINING.TitleSeconds)
		data.OwnerBackAt = now + TRAINING.PlayerRespawn
	elseif victim == data.Attacker then
		if data.AttackerOn then
			data.AttackerBackAt = now + TRAINING.DummyRespawn
		end
	else
		for _, dummy in data.Dummies do
			if dummy.Bot == victim then
				dummy.BackAt = now + TRAINING.DummyRespawn
			end
		end
	end
end

-- Knocked off his post, a dummy walks back to it. It has no brain, so nothing else would move him.
local function walkHome(match: any, dummy: any)
	local root = Participant.Root(dummy.Bot)
	if not root or not match:IsAlive(dummy.Bot) then
		return
	end
	local away = root.Position - dummy.Home.Position
	if Vector3.new(away.X, 0, away.Z).Magnitude > TRAINING.DummyHomeDistance then
		dummy.Walking = true
		BotNav.MoveTo(dummy.Bot, dummy.Home.Position)
	elseif dummy.Walking then
		dummy.Walking = false
		BotNav.Stop(dummy.Bot)
		BotNav.Face(dummy.Bot, dummy.LookAt)
	end
end

function Mode.Tick(match: any, dt: number)
	BedWars.TickGenerators(match, dt)
	local data = match.Data
	local now = os.clock()
	for _, dummy in data.Dummies do
		if dummy.BackAt and now >= dummy.BackAt then
			task.spawn(spawnDummy, match, dummy)
		elseif not dummy.BackAt then
			walkHome(match, dummy)
		end
	end
	if data.AttackerBackAt and now >= data.AttackerBackAt then
		task.spawn(spawnAttacker, match)
	end
	if data.OwnerBackAt and now >= data.OwnerBackAt then
		task.spawn(Mode.Respawn, match, data.Owner)
	end
	if Participant.IsPlayer(data.Owner) then
		fillResources(data.Owner)
	end
	if data.BedBackAt and now >= data.BedBackAt then
		placeBed(match)
	end
	local chest = data.Chests[1]
	if chest and chest.Opened then
		if not data.ChestBackAt then
			data.ChestBackAt = now + TRAINING.ChestRefill
		elseif now >= data.ChestBackAt then
			refillChest(match)
		end
	end
end

-- ─── Shop ──────────────────────────────────────────────────────────────────

function Mode.CanBuy(match: any, player: Participant, entry: any): (boolean, string?)
	if entry.Upgrade then
		local row = META.Upgrades.Rows[entry.Upgrade]
		if LoadoutService.UpgradeLevel(match, player, entry.Upgrade) >= row.MaxLevel then
			return false, COPY.UpgradeMax
		end
		return true
	end
	return BedWars.CanBuy(match, player, entry)
end

function Mode.GrantPurchase(match: any, player: Participant, entry: any)
	if entry.Upgrade then
		match.Data.Trial.Upgrades[entry.Upgrade] = LoadoutService.UpgradeLevel(
			match,
			player,
			entry.Upgrade
		) + 1
		LoadoutService.ApplySpawn(match, player)
		match:Title(
			player,
			COPY.UpgradesLabel,
			COPY.UpgradeLasts,
			Mode.Color,
			TRAINING.TitleSeconds
		)
		return
	end
	BedWars.GrantPurchase(match, player, entry)
end

-- ─── HUD and the end ───────────────────────────────────────────────────────

function Mode.Scoreboard(match: any, player: Participant): (string, { string })
	local data = match.Data
	local ps = match:GetState(player)
	local class = META.Classes.Rows[LoadoutService.ClassOf(match, player)]
	local up = 0
	for _, dummy in data.Dummies do
		if match:IsAlive(dummy.Bot) then
			up += 1
		end
	end
	return string.upper(Mode.DisplayName),
		{
			"",
			COPY.RowClass .. ": " .. class.Name,
			COPY.RowDummies .. ": " .. up .. " / " .. #data.Dummies,
			COPY.RowFighter .. ": " .. (if data.AttackerOn then COPY.On else COPY.Off),
			COPY.RowBed .. ": " .. (if match.Teams[PRACTICE_TEAM].Data.BedAlive
				then "✔"
				else COPY.BedBack),
			"",
			"Kills: " .. tostring(ps.Kills),
			"Beds Broken: " .. tostring(ps.Data.BedsBroken or 0),
		}
end

local function clearOwner(match: any)
	local owner = match.Data.Owner
	if Participant.IsPlayer(owner) then
		Participant.SetAttribute(owner, TRAINING.ClassAttribute, nil)
		Participant.SetAttribute(owner, TRAINING.AttackerAttribute, nil)
	end
end

function Mode.OnLeave(match: any, participant: Participant)
	if participant == match.Data.Owner then
		clearOwner(match)
		task.defer(MatchService.Close, match)
	end
end

function Mode.Cleanup(match: any)
	clearOwner(match)
end

return Mode
