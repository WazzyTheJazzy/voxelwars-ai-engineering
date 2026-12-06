--!strict
--[[
	LeaderboardService
	==================
	Three seasonal OrderedDataStore boards (Top Kills, Best Streak, Fastest
	Duels win), one per 30-day season, shown on the hub's LeaderboardRow:
	  Board_<Id>.Screen        SurfaceGui BoardGui: Header, Rows.Row1..Row10, You
	  StatueSlot (tag LeaderboardStatueSlot, attribute Board)  the #1 statue
	  Plate (inside Board_<Id>) the #1 name
	Values are submitted when a profile save lands (StatsService.OnSaved) and
	only when they changed; boards refresh every RefreshSeconds, staggered,
	under the request budgets. A new #1 swaps the statue: a static blocky rig
	(CharacterRig) wearing the champion's look (live profile, else
	StatsService.PeekLook, else the default), Statue = true so clients gild it,
	posed Pose_Victory; UserId 0 and the default look when the board is empty.
	Stores are resolved lazily under pcall, so an API-disabled Studio shows empty boards.
]]

local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Progression = require(Shared:WaitForChild("Progression"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local BotService = require(Services:WaitForChild("BotService"))

local LB = Config.Meta.Leaderboards
local META_CHARACTER = Config.Meta.Character
local STATUE_SLOT_TAG = "LeaderboardStatueSlot"
local BOARD_PIXELS_PER_STUD = 25

type Row = { userId: number, value: number, name: string }
type Board = {
	Id: string,
	Model: Instance?,
	Gui: SurfaceGui?,
	Slot: BasePart?,
	Rows: { Row },
	TopUserId: number?,
	Status: string,
	LastError: string?,
}

local LeaderboardService = {}

local boards: { [string]: Board } = {}
local stores: { [string]: OrderedDataStore } = {}
local storeSeason = 0
local submitted: { [Player]: { [string]: number } } = {}
local nameCache: { [number]: string } = {}
local nameCacheCount = 0

local function storeFor(boardId: string): OrderedDataStore?
	local season = StatsService.CurrentSeason()
	if season ~= storeSeason then
		table.clear(stores)
		storeSeason = season
	end
	local existing = stores[boardId]
	if existing then
		return existing
	end
	local names = if Config.IsStudio then LB.StudioStoreNames else LB.StoreNames
	local ok, result = pcall(function()
		return DataStoreService:GetOrderedDataStore(string.format(names[boardId], season))
	end)
	if ok and result then
		stores[boardId] = result
		return result
	end
	return nil
end

local function budget(kind: Enum.DataStoreRequestType): number
	local ok, value = pcall(function()
		return DataStoreService:GetRequestBudgetForRequestType(kind)
	end)
	return if ok and type(value) == "number" then value else 0
end

local function nameOf(userId: number): string
	local cached = nameCache[userId]
	if cached then
		return cached
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	local result = if ok and type(name) == "string" then name else "Player" .. userId
	if nameCacheCount >= LB.NameCacheSize then
		table.clear(nameCache)
		nameCacheCount = 0
	end
	nameCache[userId] = result
	nameCacheCount += 1
	return result
end

local function formatValue(boardId: string, value: number): string
	if boardId == "FastestWin" then
		return string.format("%.1fs", value / 10)
	end
	return tostring(math.floor(value))
end

-- ─── Board faces ───────────────────────────────────────────────────────────

local function label(name: string, parent: Instance, y: number, h: number, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromScale(0.04, y)
	l.Size = UDim2.fromScale(0.92, h)
	l.FontFace = Theme.Fonts.Body.Face
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.4
	l.TextSize = size
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.RichText = true
	l.Text = ""
	l.Parent = parent
	return l
end

local function buildGui(board: Board, screen: BasePart)
	local old = screen:FindFirstChild("BoardGui")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BoardGui"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = BOARD_PIXELS_PER_STUD
	gui:SetAttribute("Board", board.Id)
	local sizes = LB.TextSizes
	local header = label("Header", gui, 0.01, 0.15, sizes.Header)
	header.TextXAlignment = Enum.TextXAlignment.Center
	local rows = Instance.new("Frame")
	rows.Name = "Rows"
	rows.BackgroundTransparency = 1
	rows.Position = UDim2.fromScale(0, 0.16)
	rows.Size = UDim2.fromScale(1, 0.72)
	rows.Parent = gui
	for i = 1, LB.PageSize do
		label("Row" .. i, rows, (i - 1) / LB.PageSize, 1 / LB.PageSize, sizes.Row)
	end
	local you = label("You", gui, 0.89, 0.1, sizes.You)
	you.TextColor3 = Color3.fromRGB(245, 192, 51)
	gui.Parent = screen
	board.Gui = gui
end

local function header(boardId: string): string
	local season = StatsService.CurrentSeason()
	local days = math.max(0, math.ceil((Progression.SeasonEndsAt(season) - os.time()) / 86400))
	return string.format(
		'%s\n<font size="%d">%s · ends in %dd</font>',
		LB.Titles[boardId],
		LB.TextSizes.Subtitle,
		LB.Subtitles[boardId],
		days
	)
end

-- The Frame a player in this server has equipped, around their row. Read from the mirrored equipped data.
local function setRowFrame(rowLabel: TextLabel, present: Player?)
	local token = Theme.Voxel3D.FrameStroke
	local id = if present and Theme.Voxel3D.Enabled then present:GetAttribute("Cos_Frame") else nil
	local row = if type(id) == "string" then Config.Meta.Cosmetics.Rows[id] else nil
	local stroke = rowLabel:FindFirstChild(token.Name)
	if not row or row.Slot ~= "Frame" then
		if stroke then
			stroke:Destroy()
		end
		return
	end
	if not stroke then
		local made = Instance.new("UIStroke")
		made.Name = token.Name
		made.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		made.Thickness = token.Thickness
		made.Parent = rowLabel
		stroke = made
	end
	(stroke :: UIStroke).Color = row.Color
end

local function render(board: Board)
	local gui = board.Gui
	if not gui then
		return
	end
	local h = gui:FindFirstChild("Header")
	if h and h:IsA("TextLabel") then
		h.Text = header(board.Id)
	end
	local rows = gui:FindFirstChild("Rows")
	local ids, values = {}, {}
	for i = 1, LB.PageSize do
		local row = board.Rows[i]
		local l = rows and rows:FindFirstChild("Row" .. i)
		if l and l:IsA("TextLabel") then
			local present = if row then Players:GetPlayerByUserId(row.userId) else nil
			setRowFrame(l, present)
			if row then
				local color = if i == 1 then "#FFC83D" else "#FFFFFF"
				local name = row.name
				if present then
					local nameColor = present:GetAttribute("Cos_NameColor")
					local r = if type(nameColor) == "string"
						then Config.Meta.Cosmetics.Rows[nameColor]
						else nil
					if r and r.Color then
						name = string.format('<font color="#%s">%s</font>', r.Color:ToHex(), name)
					end
				end
				l.Text = string.format(
					'<font color="%s">#%d</font>  %s  <font color="%s">%s</font>',
					color,
					i,
					name,
					color,
					formatValue(board.Id, row.value)
				)
			else
				l.Text = string.format("#%d  %s", i, LB.EmptyRowText)
			end
		end
		if row then
			table.insert(ids, tostring(row.userId))
			table.insert(values, tostring(row.value))
		end
	end
	-- The client builds the YOU line from these (rank = position in TopIds).
	gui:SetAttribute("TopIds", table.concat(ids, ","))
	gui:SetAttribute("TopValues", table.concat(values, ","))
	gui:SetAttribute("Season", StatsService.CurrentSeason())
end

local function fillPlate(board: Board)
	local model = board.Model
	local plate = model and model:FindFirstChild("Plate", true)
	if not plate or not plate:IsA("BasePart") then
		return
	end
	local gui = plate:FindFirstChild("PlateGui")
	if not gui then
		local created = Instance.new("SurfaceGui")
		created.Name = "PlateGui"
		created.Face = Enum.NormalId.Back
		created.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		created.PixelsPerStud = 40
		label("Text", created, 0, 1, 26).TextXAlignment = Enum.TextXAlignment.Center
		created.Parent = plate
		gui = created
	end
	local text = gui and gui:FindFirstChild("Text")
	if text and text:IsA("TextLabel") then
		local top = board.Rows[1]
		text.Text = if top then "#1 " .. top.name else "#1 " .. LB.EmptyRowText
	end
end

-- ─── Statues ───────────────────────────────────────────────────────────────

local function placeStatue(board: Board, userId: number)
	local slot = board.Slot
	if not slot then
		return
	end
	local statue = CharacterRig.Build()
	BotService.MakeStatic(statue)
	local humanoid = statue:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	local actualId = if userId > 0 then userId else 0
	local look = if actualId > 0 then StatsService.PeekLook(actualId) else nil
	CharacterRig.ApplyLook(statue, look, nil)
	statue:SetAttribute("Statue", true)
	statue:SetAttribute("AnimIdle", META_CHARACTER.StatueIdleClip)
	statue.Name = "Statue"
	statue:SetAttribute("UserId", actualId)
	statue:SetAttribute("Board", board.Id)
	local parent = slot.Parent or workspace
	local old = parent:FindFirstChild("Statue")
	if old then
		old:Destroy()
	end
	local ground = slot.Position - Vector3.new(0, slot.Size.Y / 2, 0)
	BotService.StandRig(statue, ground, Vector3.zAxis)
	statue.Parent = parent
	slot:SetAttribute("StatueChanged", os.clock())
	board.TopUserId = userId
end

-- ─── Refresh and submit ────────────────────────────────────────────────────

local function refresh(board: Board)
	local ods = storeFor(board.Id)
	if not ods then
		board.Status = "nodatastore"
	elseif budget(Enum.DataStoreRequestType.GetSortedAsync) < 1 then
		board.Status = "budget"
	else
		local s = ods
		local ok, pages = pcall(s.GetSortedAsync, s, LB.Ascending[board.Id], LB.PageSize, 1)
		if ok and pages then
			local rows: { Row } = {}
			for _, entry in (pages :: DataStorePages):GetCurrentPage() do
				local userId = tonumber(string.match(tostring(entry.key), "^p_(%d+)$"))
				if userId and type(entry.value) == "number" then
					table.insert(
						rows,
						{ userId = userId, value = entry.value, name = nameOf(userId) }
					)
				end
			end
			board.Rows = rows
			board.Status = "refreshed"
			board.LastError = nil
		else
			board.Status = "nodatastore"
			board.LastError = tostring(pages)
		end
	end
	render(board)
	fillPlate(board)
	local top = board.Rows[1]
	local topId = if top then top.userId else 0
	if board.TopUserId ~= topId then
		placeStatue(board, topId)
	end
end

local function submit(player: Player, profile: { [string]: any })
	local season = profile.Season
	if type(season) ~= "table" or season.Id ~= StatsService.CurrentSeason() then
		return
	end
	local last = submitted[player]
	if not last then
		last = {}
		submitted[player] = last
	end
	for _, boardId in LB.Order do
		local value = season[LB.Field[boardId]]
		if type(value) == "number" and value > 0 and last[boardId] ~= value then
			local ods = storeFor(boardId)
			if
				ods
				and budget(Enum.DataStoreRequestType.SetIncrementSortedAsync) >= LB.MinBudget
			then
				local s = ods
				local ok = pcall(s.SetAsync, s, "p_" .. player.UserId, math.floor(value))
				if ok then
					last[boardId] = value
				end
			end
		end
	end
end

local function bind()
	local map = workspace:WaitForChild("Map", Config.Meta.Hub.MapWaitSeconds)
	local row = map and map:FindFirstChild("LeaderboardRow")
	if not row then
		warn("[Meta] LeaderboardRow missing; boards are off")
		return
	end
	local slots: { [string]: BasePart } = {}
	for _, inst in CollectionService:GetTagged(STATUE_SLOT_TAG) do
		local id = inst:GetAttribute("Board")
		if inst:IsA("BasePart") and type(id) == "string" and inst:IsDescendantOf(row) then
			slots[id] = inst
		end
	end
	for _, boardId in LB.Order do
		local model = row:FindFirstChild("Board_" .. boardId, true)
		local screen = model and model:FindFirstChild("Screen", true)
		local board: Board = {
			Id = boardId,
			Model = model,
			Gui = nil,
			Slot = slots[boardId],
			Rows = {},
			TopUserId = nil,
			Status = "new",
			LastError = nil,
		}
		boards[boardId] = board
		if screen and screen:IsA("BasePart") then
			buildGui(board, screen)
		else
			warn("[Meta] leaderboard screen missing", boardId)
		end
	end
	for i, boardId in LB.Order do
		task.spawn(function()
			task.wait((i - 1) * LB.StaggerSeconds / #LB.Order)
			while true do
				local board = boards[boardId]
				local ok, err = pcall(refresh, board)
				if not ok then
					board.Status = "error"
					board.LastError = tostring(err)
					warn("[Leaderboard] refresh failed", boardId, err)
				end
				task.wait(LB.RefreshSeconds)
			end
		end)
	end
end

-- Studio only (MetaHarness C57): puts the player on a board if a test store has no row for them, draws it again,
-- and returns the row's label.
function LeaderboardService._DrawRow(boardId: string, player: Player): TextLabel?
	assert(Config.IsStudio, "_DrawRow runs in Studio only")
	local board = boards[boardId]
	if not board then
		return nil
	end
	local index: number? = nil
	for i, row in board.Rows do
		if row.userId == player.UserId then
			index = i
		end
	end
	if not index then
		table.insert(board.Rows, 1, { userId = player.UserId, value = 1, name = player.Name })
		index = 1
	end
	render(board)
	local rows = board.Gui and board.Gui:FindFirstChild("Rows")
	local row = rows and rows:FindFirstChild("Row" .. tostring(index))
	return if row and row:IsA("TextLabel") then row else nil
end

-- Studio only (MetaHarness C32).
function LeaderboardService.DebugState(): { [string]: any }
	assert(Config.IsStudio, "DebugState runs in Studio only")
	local out = {}
	for id, board in boards do
		out[id] = {
			status = board.Status,
			rows = #board.Rows,
			hasGui = board.Gui ~= nil,
			hasSlot = board.Slot ~= nil,
			topUserId = board.TopUserId,
			lastError = board.LastError,
		}
	end
	return out
end

function LeaderboardService.Init()
	StatsService.OnSaved(function(player, profile)
		local ok, err = pcall(submit, player, profile)
		if not ok then
			warn("[Leaderboard] submit failed", err)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		submitted[player] = nil
	end)
	task.spawn(bind)
end

return LeaderboardService
