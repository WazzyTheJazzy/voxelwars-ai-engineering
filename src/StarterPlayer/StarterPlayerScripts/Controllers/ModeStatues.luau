--!strict
--[[
	ModeStatues (client, Theme.Polish.Enabled only)
	===============================================
	The hub's mode statues (ui/CONTRACT-polish.md, "Slice 5: world"). World-builder's kit Models, named
	Statues.ModelPrefix .. <mode id> under Workspace.Map, carry two Attachments on their PrimaryPart and no text, prompt
	or tag (MapV2's rules). This client adds to each, at run time:
	  at LabelPoint   a label: the mode's name and its live counts, in the mode picker's own words and numbers
	  at PromptPoint  a prompt in the hub stations' style. It sends what a mode card sends: Queue_Request "Leave" when
	                  this player is queued for that mode, else "Join" with the mode's id (the server moves a player who
	                  is queued for another mode). QueueService validates and rate-limits both; its notice and the HUD
	                  answer, as they answer the picker.
	Both change only when a Lobby_Snapshot arrives, never in a loop, and stay hidden until one names the mode. Shown only
	in the hub: no Mode attribute (a match or Training) and not in the chest cutscene. Picked up as the map streams in, as
	HubFx does. An unknown mode id, a missing Attachment or a mode the snapshot lacks gets one warning; nothing else in
	the map is ever touched.
	On a phone (UIKit.IsPhone()) a label is the compact Statues.Label.Phone: title and status only, and only one shows,
	the nearest within its MaxDistance of the camera, chosen again every CheckSeconds. Another takes over only when it is
	SwitchStuds nearer, so two at about the same distance do not flicker. Off a phone every label is the full one again.
	API: Init(), Debug() (what the Studio checks read).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local HUB = Config.Meta.Hub
local WORLD = HUB.World :: { [string]: any }
local STATUES = WORLD.Statues
local LABEL = STATUES.Label
local PHONE_LABEL = LABEL.Phone
local PROMPT = STATUES.Prompt
local WORDS = STATUES.Words
local PREFIX: string = STATUES.ModelPrefix
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode"

-- One mode's row of the snapshot, as QueueService.snapshotFor builds it.
type Row = {
	Id: string,
	Name: string,
	Min: number,
	Max: number,
	Queued: number,
	Playing: number,
	Countdown: number?,
}
type Lines = {
	Title: TextLabel,
	Status: TextLabel,
	Players: TextLabel,
	Shown: { [string]: string },
}
type Statue = {
	Model: Model,
	ModeId: string,
	Label: BillboardGui?,
	Lines: Lines?,
	Prompt: ProximityPrompt?,
	Pending: boolean,
}

local ModeStatues = {}

local initialized = false
local map: Instance? = nil
local queueRemote: RemoteEvent? = nil
local statues: { [Model]: Statue } = {}
local rows: { [string]: Row } = {}
local snapshots = 0
local myQueue: string? = nil
local queuedSince: number? = nil
local knownIds: { [string]: boolean } = {}
for _, id in STATUES.ModeIds :: { string } do
	knownIds[id] = true
end
local warned: { [string]: boolean } = {}
local warnings: { string } = {}
local phone = false
local nearest: Statue? = nil -- on a phone, the one label that may show
local phoneToken = 0

local function warnOnce(key: string, text: string)
	if warned[key] then
		return
	end
	warned[key] = true
	table.insert(warnings, text)
	warn("[ModeStatues] " .. text)
end

local function inHub(): boolean
	return player:GetAttribute(MODE_ATTRIBUTE) == nil
		and player:GetAttribute(CUTSCENE_ATTRIBUTE) ~= true
end

-- ─── What a statue says ────────────────────────────────────────────────────

-- A mode card's status line (MetaUI renderers.ModePicker), word for word and counted the same way. Queued is the
-- queue's real players plus the [BOT] seats QueueService has promised it, as on the card.
local function statusOf(row: Row): string
	local status: string
	if myQueue == row.Id then
		local waited = if queuedSince then os.clock() - queuedSince else 0
		status = string.format(WORDS.Finding, waited // 60, waited % 60)
	elseif row.Queued > 0 then
		status = string.format(WORDS.InQueue, row.Queued)
	else
		status = WORDS.Empty
	end
	if row.Countdown then
		status ..= string.format(WORDS.Countdown, row.Countdown)
	end
	return status
end

local function readRow(raw: unknown): Row?
	if type(raw) ~= "table" then
		return nil
	end
	local fields = raw :: { [string]: unknown }
	local id, name, min, max = fields.Id, fields.Name, fields.Min, fields.Max
	local queued, playing, countdown = fields.Queued, fields.Playing, fields.Countdown
	if
		type(id) ~= "string"
		or type(name) ~= "string"
		or type(min) ~= "number"
		or type(max) ~= "number"
		or type(queued) ~= "number"
		or type(playing) ~= "number"
	then
		return nil
	end
	return {
		Id = id,
		Name = name,
		Min = min,
		Max = max,
		Queued = queued,
		Playing = playing,
		Countdown = if type(countdown) == "number" then countdown else nil,
	}
end

-- A line is written only when its words change, so a snapshot that changed nothing moves nothing.
local function setLine(lines: Lines, label: TextLabel, key: string, text: string)
	if lines.Shown[key] ~= text then
		lines.Shown[key] = text
		UIKit.SetText(label, text) -- the title's face is upper case only
	end
end

local function render(statue: Statue)
	local row = rows[statue.ModeId]
	local shown = row ~= nil and inHub()
	local gui, lines, prompt = statue.Label, statue.Lines, statue.Prompt
	if gui and lines then
		if row then
			setLine(lines, lines.Title, "Title", row.Name)
			setLine(lines, lines.Status, "Status", statusOf(row))
			setLine(
				lines,
				lines.Players,
				"Players",
				string.format(WORDS.Players, row.Min, row.Max, row.Playing)
			)
		end
		local labelShown = shown and (not phone or nearest == statue)
		if gui.Enabled ~= labelShown then
			gui.Enabled = labelShown
		end
	end
	if prompt then
		if row then
			local action = if myQueue == statue.ModeId then PROMPT.LeaveText else PROMPT.JoinText
			if prompt.ObjectText ~= row.Name then
				prompt.ObjectText = row.Name
			end
			if prompt.ActionText ~= action then
				prompt.ActionText = action
			end
		end
		if prompt.Enabled ~= shown then
			prompt.Enabled = shown
		end
	end
	if not row and snapshots > 0 then
		warnOnce(
			"queue|" .. statue.ModeId,
			"the lobby snapshot has no " .. statue.ModeId .. " queue: its statues stay dark"
		)
	end
end

local function renderAll()
	for _, statue in statues do
		render(statue)
	end
end

-- ─── What a statue carries ─────────────────────────────────────────────────

-- A mode card's press (MetaUI wirePanels, ModeCard_<id>): leave the queue this mode holds you in, else join it.
local function choose(statue: Statue)
	local remote = queueRemote
	if not remote or not inHub() or not rows[statue.ModeId] then
		return
	end
	if myQueue == statue.ModeId then
		remote:FireServer("Leave")
	else
		remote:FireServer("Join", statue.ModeId)
	end
end

local function line(
	parent: Instance,
	name: string,
	fontKey: string,
	tier: string,
	size: number,
	order: number
): TextLabel
	return UIKit.ThickText(parent, {
		Name = name,
		FontKey = fontKey,
		SizeTier = tier,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, size + LABEL.LinePadding),
		-- A fixed size: a TextScaled billboard label written while off screen can stay blank.
		TextScaled = false,
		TextWrapped = false,
		TextSize = size,
	})
end

-- How far a label shows: on a phone the compact label's MaxDistance; TownMaxDistance while HubDress has laid the town out
-- (Workspace.Map's Layout attribute), so from the spawn only the nearest pair shows; else MaxDistance.
local function labelReach(): number
	if phone then
		return PHONE_LABEL.MaxDistance
	end
	local layout = WORLD.Layout
	local found = workspace:FindFirstChild(WORLD.Dress.MapName)
	if
		layout
		and LABEL.TownMaxDistance
		and found
		and found:GetAttribute(layout.AppliedAttribute) == true
	then
		return LABEL.TownMaxDistance
	end
	return LABEL.MaxDistance
end

local function sizeLine(label: TextLabel, size: number)
	label.Size = UDim2.new(1, 0, 0, size + LABEL.LinePadding)
	label.TextSize = size
end

-- A label's size, lines and reach for the layout now: the full three lines, or on a phone the compact two.
local function styleLabel(gui: BillboardGui, lines: Lines)
	local look = if phone then PHONE_LABEL else LABEL
	local height = look.TitleSize + look.StatusSize + 2 * LABEL.LinePadding
	if not phone then
		height += LABEL.PlayersSize + LABEL.LinePadding
	end
	gui.Size = UDim2.fromOffset(look.Width, height)
	gui.MaxDistance = labelReach()
	sizeLine(lines.Title, look.TitleSize)
	sizeLine(lines.Status, look.StatusSize)
	lines.Players.Visible = not phone -- the mode picker shows it
end

local function makeLabel(point: Attachment): (BillboardGui, Lines)
	local gui = Instance.new("BillboardGui")
	gui.Name = LABEL.Name
	gui.Adornee = point
	gui.SizeOffset = LABEL.SizeOffset
	gui.AlwaysOnTop = false -- walls and the statue itself hide it, as they hide the map's signs
	gui.LightInfluence = LABEL.LightInfluence
	gui.ClipsDescendants = false
	gui.Active = false
	gui.Enabled = false
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Parent = gui
	local lines: Lines = {
		Title = line(gui, "Title", "Title", "Title", LABEL.TitleSize, 1),
		Status = line(gui, "Status", "Body", "Body", LABEL.StatusSize, 2),
		Players = line(gui, "Players", "Body", "Body", LABEL.PlayersSize, 3),
		Shown = {},
	}
	styleLabel(gui, lines)
	gui.Parent = point
	return gui, lines
end

local function makePrompt(statue: Statue, point: Attachment): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT.Name
	prompt.KeyboardKeyCode = PROMPT.Key
	prompt.GamepadKeyCode = PROMPT.GamepadKey
	prompt.HoldDuration = PROMPT.HoldSeconds
	prompt.MaxActivationDistance = PROMPT.Range
	prompt.RequiresLineOfSight = PROMPT.LineOfSight
	prompt.Exclusivity = PROMPT.Exclusivity
	prompt.Enabled = false
	prompt.Triggered:Connect(function()
		choose(statue)
	end)
	prompt.Parent = point
	return prompt
end

-- The contract puts both points on the PrimaryPart; one found anywhere else in the statue still serves.
local function pointOf(model: Model, name: string): Attachment?
	local primary = model.PrimaryPart
	local found = (if primary then primary:FindFirstChild(name) else nil)
		or model:FindFirstChild(name, true)
	return if found and found:IsA("Attachment") then found else nil
end

local function bind(statue: Statue)
	local model = statue.Model
	if statues[model] ~= statue then
		return
	end
	local labelPoint = pointOf(model, STATUES.LabelPoint)
	local promptPoint = pointOf(model, STATUES.PromptPoint)
	local gui = statue.Label
	if gui and gui.Parent ~= labelPoint then -- its point streamed out or went
		gui:Destroy()
		statue.Label, statue.Lines = nil, nil
	end
	if labelPoint and not statue.Label then
		statue.Label, statue.Lines = makeLabel(labelPoint)
	end
	local prompt = statue.Prompt
	if prompt and prompt.Parent ~= promptPoint then
		prompt:Destroy()
		statue.Prompt = nil
	end
	if promptPoint and not statue.Prompt then
		statue.Prompt = makePrompt(statue, promptPoint)
	end
	-- Only a PrimaryPart that has streamed in can say what the statue lacks.
	if model.PrimaryPart then
		local path = model:GetFullName()
		if not labelPoint then
			warnOnce(
				path .. "|" .. STATUES.LabelPoint,
				path .. " has no Attachment " .. STATUES.LabelPoint .. ": no label"
			)
		end
		if not promptPoint then
			warnOnce(
				path .. "|" .. STATUES.PromptPoint,
				path .. " has no Attachment " .. STATUES.PromptPoint .. ": no prompt"
			)
		end
	end
end

-- A part and its Attachments arrive together; one deferred pass sees them all.
local function schedule(statue: Statue)
	if statue.Pending then
		return
	end
	statue.Pending = true
	task.defer(function()
		statue.Pending = false
		if statues[statue.Model] ~= statue then
			return -- untracked while this pass waited: its label and prompt are gone, so nothing is drawn again
		end
		bind(statue)
		render(statue)
	end)
end

-- ─── Finding the statues ───────────────────────────────────────────────────

local function track(model: Model)
	if statues[model] then
		return
	end
	local modeId = string.sub(model.Name, #PREFIX + 1)
	if not knownIds[modeId] then
		warnOnce("mode|" .. modeId, model:GetFullName() .. " names no mode id: skipped")
		return
	end
	local statue: Statue = {
		Model = model,
		ModeId = modeId,
		Label = nil,
		Lines = nil,
		Prompt = nil,
		Pending = false,
	}
	statues[model] = statue
	schedule(statue)
end

local function untrack(model: Model)
	local statue = statues[model]
	if not statue then
		return
	end
	statues[model] = nil
	if nearest == statue then
		nearest = nil
	end
	if statue.Label then
		statue.Label:Destroy()
	end
	if statue.Prompt then
		statue.Prompt:Destroy()
	end
end

local function statueModel(d: Instance): Model?
	if d:IsA("Model") and string.sub(d.Name, 1, #PREFIX) == PREFIX then
		return d
	end
	return nil
end

-- The tracked statue a part or Attachment sits in, if any.
local function statueAbove(d: Instance): Statue?
	local node = d.Parent
	while node and node ~= map do
		if node:IsA("Model") then
			local statue = statues[node]
			if statue then
				return statue
			end
		end
		node = node.Parent
	end
	return nil
end

local function onAdded(d: Instance)
	local model = statueModel(d)
	if model then
		track(model)
	elseif d:IsA("Attachment") or d:IsA("BasePart") then
		local statue = statueAbove(d)
		if statue then
			schedule(statue)
		end
	end
end

local function onRemoving(d: Instance)
	if d:IsA("Model") and statues[d] then
		untrack(d)
	elseif d:IsA("Attachment") or d:IsA("BasePart") then
		local statue = statueAbove(d)
		if statue then
			schedule(statue)
		end
	end
end

local function onSnapshot(info: unknown)
	if type(info) ~= "table" then
		return
	end
	local snapshot = info :: { [string]: unknown }
	local list = snapshot.Modes
	if type(list) ~= "table" then
		return
	end
	local fresh: { [string]: Row } = {}
	for _, raw in (list :: any) :: { unknown } do
		local row = readRow(raw)
		if row then
			fresh[row.Id] = row
		end
	end
	local queue = snapshot.MyQueue
	local nextQueue = if type(queue) == "string" then queue else nil
	-- The picker's clock: from the snapshot that first shows a queue, cleared by one that shows none.
	if nextQueue and not myQueue then
		queuedSince = os.clock()
	elseif not nextQueue then
		queuedSince = nil
	end
	myQueue = nextQueue
	rows = fresh
	snapshots += 1
	renderAll()
end

-- ─── Phone ─────────────────────────────────────────────────────────────────

-- The one label a phone shows: the nearest to the camera within reach. The shown one keeps its place until it leaves
-- reach or another is SwitchStuds nearer. Only the label that changes is drawn again.
local function pickNearest()
	local camera = workspace.CurrentCamera
	if not camera or not inHub() then
		return
	end
	local from = camera.CFrame.Position
	local reach = PHONE_LABEL.MaxDistance
	local best: Statue? = nil
	local bestDistance = math.huge
	local shownDistance = math.huge
	for _, statue in statues do
		local gui = statue.Label
		local point = gui and gui.Adornee
		if point and point:IsA("Attachment") and rows[statue.ModeId] then
			local distance = (point.WorldPosition - from).Magnitude
			if statue == nearest then
				shownDistance = distance
			end
			if distance <= reach and distance < bestDistance then
				best, bestDistance = statue, distance
			end
		end
	end
	local switch = best ~= nil and bestDistance <= shownDistance - PHONE_LABEL.SwitchStuds
	local pick = if shownDistance > reach or switch then best else nearest
	if pick ~= nearest then
		local was = nearest
		nearest = pick
		if was then
			render(was)
		end
		if pick then
			render(pick)
		end
	end
end

local function setPhone(on: boolean)
	if phone == on then
		return
	end
	phone = on
	phoneToken += 1
	nearest = nil
	for _, statue in statues do
		local gui, lines = statue.Label, statue.Lines
		if gui and lines then
			styleLabel(gui, lines)
		end
	end
	renderAll()
	if on then
		local token = phoneToken
		task.spawn(function()
			while token == phoneToken do
				pickNearest()
				task.wait(PHONE_LABEL.CheckSeconds)
			end
		end)
	end
end

function ModeStatues.Init()
	if initialized then
		return
	end
	initialized = true
	queueRemote = Net.Get("Queue_Request")
	Net.Get("Lobby_Snapshot").OnClientEvent:Connect(onSnapshot)
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(renderAll)
	player:GetAttributeChangedSignal(CUTSCENE_ATTRIBUTE):Connect(renderAll)
	UIKit.WatchPhone(setPhone)
	local found = workspace:WaitForChild(WORLD.Dress.MapName, HUB.MapWaitSeconds)
	if not found then
		warnOnce("map", "no Workspace." .. WORLD.Dress.MapName .. ": no statues")
		return
	end
	map = found
	found.DescendantAdded:Connect(onAdded)
	found.DescendantRemoving:Connect(onRemoving)
	-- HubDress sets the town's attribute after it has dressed the Plaza, so a label made in between took slice 5's reach.
	local layout = WORLD.Layout
	if layout then
		found:GetAttributeChangedSignal(layout.AppliedAttribute):Connect(function()
			local reach = labelReach()
			for _, statue in statues do
				local gui = statue.Label
				if gui then
					gui.MaxDistance = reach
				end
			end
		end)
	end
	for _, d in found:GetDescendants() do
		onAdded(d)
	end
end

-- What every statue shows now, read from its instances.
function ModeStatues.Debug(): { [string]: any }
	local list: { { [string]: any } } = {}
	for model, statue in statues do
		local entry: { [string]: any } = { path = model:GetFullName(), mode = statue.ModeId }
		local gui, lines, prompt = statue.Label, statue.Lines, statue.Prompt
		if gui and lines then
			local adornee = gui.Adornee
			entry.label = {
				enabled = gui.Enabled,
				point = if adornee then adornee.Name else nil,
				parent = if gui.Parent then gui.Parent.Name else nil,
				title = lines.Title.Text,
				status = lines.Status.Text,
				players = lines.Players.Text,
				playersShown = lines.Players.Visible,
				maxDistance = gui.MaxDistance,
				width = gui.Size.X.Offset,
				height = gui.Size.Y.Offset,
				widest = math.max(
					lines.Title.TextBounds.X,
					lines.Status.TextBounds.X,
					lines.Players.TextBounds.X
				),
			}
		end
		if prompt then
			entry.prompt = {
				enabled = prompt.Enabled,
				action = prompt.ActionText,
				object = prompt.ObjectText,
				parent = if prompt.Parent then prompt.Parent.Name else nil,
			}
		end
		table.insert(list, entry)
	end
	local shown = nearest
	return {
		snapshots = snapshots,
		myQueue = myQueue,
		statues = list,
		warnings = table.clone(warnings),
		phone = if phone
			then { nearest = if shown then shown.ModeId else nil, reach = PHONE_LABEL.MaxDistance }
			else nil,
	}
end

return ModeStatues
