--!strict
--[[
	TrainingProbe (Studio only)
	===========================
	The client's half of the harness's Training checks (ServerStorage.VoxelTest.TrainingHarness), as CutsceneProbe is
	for the others: Controllers.TrainingProbe.Run:Invoke(id, a, b) in a Client chunk, its JSON handed to the server's
	clientEvidence. It fires the real remotes and presses the real prompt, and reads what the player would see.
]]

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimationData = require(Shared:WaitForChild("AnimationData"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local BlockCube = require(Shared:WaitForChild("BlockCube"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local ArrowFlight = require(script.Parent:WaitForChild("ArrowFlight"))
local BowRig = require(script.Parent:WaitForChild("BowRig"))
local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local Icon3D = require(script.Parent:WaitForChild("Icon3D"))
local Interact = require(script.Parent:WaitForChild("Interact"))
local ItemShop = require(script.Parent:WaitForChild("ItemShop"))
local MatchCamera = require(script.Parent:WaitForChild("MatchCamera"))
local MetaUI = require(script.Parent:WaitForChild("MetaUI"))
local Rewards = require(script.Parent:WaitForChild("Rewards"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))
local ViewModel = require(script.Parent:WaitForChild("ViewModel"))

local player = Players.LocalPlayer
local TRAINING = Config.Training
local WAIT_STEP = 0.1
local ENTER_WAIT = 8
local SETTLE = 0.4
local CLIP_GAP = 0.05
local LOBBY_SETTLE = 1.5 -- for the hub's new character to arrive
local WALK_PROBE = 12 -- studs ahead, more than a second's walk
local LIMIT_WATCH_SECONDS = 60
local CAMERA_SETTLE = 1.2 -- for the camera to reach its new distance
local ZOOM_PUSH_SECONDS = 0.2 -- for the engine's target to take a limit
local ART_WIDE = 0.62 -- how far along the box's other diagonal a tool's art reaches: a pickaxe's head, 1.4 of 2.26 studs
local SWING_SAMPLES = { 0.017, 0.033, 0.05, 0.083, 0.117, 0.15, 0.2, 0.25, 0.283 }
local FLIGHT_MIN_MOVE = 0.5 -- studs in a frame before a part counts as an arrow in the air
local BOW_POSES = {
	{ "BowDraw", 0.2 },
	{ "BowDraw", 0.5 },
	{ "BowDraw", 1 },
	{ "BowDraw", 1.33 },
	{ "BowRelease", 0.07 },
	{ "BowRelease", 0.15 },
}
local MENU_PANELS = {
	"UpgradesPanel",
	"CratesPanel",
	"ClassesPanel",
	"ModePicker",
	"LockerPanel",
	"IndexPanel",
	"ShopPanel",
}
local MENU_STATIONS = {
	{ "ClassesHall", "EntrancePromptAnchor" },
	{ "ArenaPortal", "PromptAnchor" },
	{ "ShopStall", "PromptAnchor" },
	{ "CrateStage", "PromptAnchor" },
	{ "UpgradesStall", "PromptAnchor" },
	{ "IndexLibrary", "PromptAnchor" },
	{ "LockerBooth", "PromptAnchor" },
}
local PLAZA = Vector3.new(0, 0, 20) -- open ground the stations all face
local TOWN_ATTRIBUTE = "TownLayout" -- on Workspace.Map: the town's stations face Layout.ProbePlaza instead
local STATION_STAND = 6 -- studs from a prompt, on the plaza's side
local REVEAL_CRATE = "Wood"
local REVEAL_RARITY = "Rare"
local REVEAL_END_SECONDS = 0.8 -- for the end pose's buttons to land
local PROMPT_SETTLE = 0.3
local OTHER_REMOTES =
	{ "Training_Give", "Training_SetClass", "Training_ResetDummies", "Training_SetAttacker" }
local ARGS_FOR: { [string]: any } = {
	Training_Give = "WoodSword",
	Training_SetClass = "Tank",
	Training_SetAttacker = true,
}

local TrainingProbe = {}

local panelApi: any = nil
local notices: { string } = {}
local noticeWatch: RBXScriptConnection? = nil
local limitSeen = false
local cameraRows: { { [string]: any } } = {}
local cameraWatch: RBXScriptConnection? = nil
local deathRow: { [string]: any } = {}
local placed = 0
local holdRow: { [string]: any } = {}
local zoomRows: { { [string]: any } } = {}
local swingRows: { { [string]: any } } = {}
local menuRows: { { [string]: any } } = {}
local menuDone = false
local swingWatch: RBXScriptConnection? = nil

local function untilTrue(test: () -> boolean, seconds: number): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(WAIT_STEP)
	end
	return test()
end

local function watchNotices()
	table.clear(notices)
	if not noticeWatch then
		noticeWatch = Net.Get("Hud_Notice").OnClientEvent:Connect(function(text: unknown)
			if type(text) == "string" then
				table.insert(notices, text)
			end
		end)
	end
end

local function hotbarCount(): number
	local state = Hotbar.GetState()
	local n = 0
	for _, slot in state do
		n += slot.Count
	end
	return n
end

local function fire(name: string, ...: any)
	Net.Get(name):FireServer(...)
end

-- Every other remote's plain request, from wherever he is.
local function fireAll()
	for _, name in OTHER_REMOTES do
		local arg = ARGS_FOR[name]
		if arg ~= nil then
			fire(name, arg)
		else
			fire(name)
		end
	end
end

local function gatePrompt(): ProximityPrompt?
	local map = workspace:FindFirstChild("Map")
	local yard = map and map:FindFirstChild(TRAINING.Gate.Parent)
	local gate = yard and yard:FindFirstChild(TRAINING.Gate.Name)
	local found = gate and gate:FindFirstChild(TRAINING.Gate.PromptName, true)
	return if found and found:IsA("ProximityPrompt") then found else nil
end

local function pressPrompt(): boolean
	local prompt = gatePrompt()
	if prompt then
		-- A prompt off the screen is not live, so the view turns to it first, as a player's would.
		local anchor = prompt.Parent
		if anchor and anchor:IsA("BasePart") then
			local camera = workspace.CurrentCamera
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, anchor.Position)
			task.wait(PROMPT_SETTLE)
		end
		prompt:InputHoldBegin()
		task.wait()
		prompt:InputHoldEnd()
	end
	return prompt ~= nil
end

local function mode(): any
	return player:GetAttribute("Mode")
end

local function bannerText(): string?
	local moments = player:WaitForChild("PlayerGui"):FindFirstChild("Moments")
	local banner = moments and moments:FindFirstChild("Notice")
	local label = banner and banner:FindFirstChild("Text")
	if
		banner
		and banner:IsA("GuiObject")
		and banner.Visible
		and label
		and label:IsA("TextLabel")
	then
		return label.Text
	end
	return nil
end

local function attributes(): { [string]: any }
	local out: { [string]: any } = {}
	for _, name in
		{
			"Mode",
			TRAINING.ClassAttribute,
			TRAINING.AttackerAttribute,
			"Iron",
			"Gold",
			"Diamond",
			"Emerald",
			"Armor",
		}
	do
		out[name] = player:GetAttribute(name)
	end
	return out
end

-- In the hub: every remote refused, entry refused while queued, then entry by the prompt.
local function runHub(): { [string]: any }
	watchNotices()
	local out: { [string]: any } = { startMode = mode(), before = hotbarCount() }
	fireAll()
	task.wait(SETTLE)
	out.afterRemotes = attributes()
	out.hotbarAfterRemotes = hotbarCount()
	fire("Queue_Request", "Join", "Duels")
	task.wait(SETTLE)
	task.wait(Config.Meta.Remote.Gaps.Training_Enter)
	out.pressedQueued = pressPrompt()
	task.wait(SETTLE * 2)
	out.modeWhileQueued = mode()
	out.queuedNotices = table.clone(notices)
	fire("Queue_Request", "Leave")
	task.wait(Config.Meta.Remote.Gaps.Training_Enter)
	out.pressed = pressPrompt()
	out.entered = untilTrue(function()
		return mode() == TRAINING.ModeId
	end, ENTER_WAIT)
	out.mode = mode()
	task.wait(SETTLE)
	out.attributes = attributes()
	return out
end

-- In his own arena: junk first, then the rate limit, on the real remotes.
local function runInside(): { [string]: any }
	local out: { [string]: any } = {}
	local state, selected = Hotbar.GetState()
	out.startHotbar = hotbarCount()
	out.startSelected = selected
	out.startState = state
	for _, junk in { 1, true, {}, "NoSuchItem", "BreakTime", string.rep("x", 40) } do
		fire("Training_Give", junk)
		task.wait(Config.Meta.Remote.Gaps.Training_Give + 0.05)
	end
	fire("Training_Give")
	task.wait(Config.Meta.Remote.Gaps.Training_Give + 0.05)
	for _, junk in { 1, true, {}, "NoSuchClass", string.rep("x", 40) } do
		fire("Training_SetClass", junk)
		task.wait(Config.Meta.Remote.Gaps.Training_SetClass + 0.05)
	end
	fire("Training_SetClass")
	task.wait(Config.Meta.Remote.Gaps.Training_SetClass + 0.05)
	for _, junk in { 1, "yes", {} } do
		fire("Training_SetAttacker", junk)
		task.wait(Config.Meta.Remote.Gaps.Training_SetAttacker + 0.05)
	end
	fire("Training_SetAttacker")
	task.wait(SETTLE)
	out.afterJunk = hotbarCount()
	out.attributesAfterJunk = attributes()
	-- The rate limit: three in one frame, of which only the first counts.
	task.wait(Config.Meta.Remote.Gaps.Training_Give + 0.05)
	fire("Training_Give", "Steak")
	fire("Training_Give", "Steak")
	fire("Training_Give", "Steak")
	task.wait(SETTLE)
	out.afterBurst = hotbarCount()
	return out
end

local function runDuels(): { [string]: any }
	watchNotices()
	local out: { [string]: any } = { startMode = mode(), before = attributes() }
	out.hotbarBefore = hotbarCount()
	task.wait(Config.Meta.Remote.Gaps.Training_Enter)
	fireAll()
	fire("Training_Enter")
	task.wait(SETTLE * 2)
	out.after = attributes()
	out.hotbarAfter = hotbarCount()
	return out
end

local function runCap(): { [string]: any }
	watchNotices()
	local out: { [string]: any } = { startMode = mode() }
	task.wait(Config.Meta.Remote.Gaps.Training_Enter)
	out.pressed = pressPrompt()
	out.banner = nil
	untilTrue(function()
		out.banner = bannerText()
		return out.banner ~= nil
	end, 2)
	out.notices = table.clone(notices)
	out.mode = mode()
	return out
end

-- ─── The camera and the hold ───────────────────────────────────────────────

local function cameraRow(label: string?): { [string]: any }
	local row = MatchCamera.Debug()
	row.label = label
	row.mode = mode()
	row.shown = ViewModel.Debug().shown
	row.slot = select(2, Hotbar.GetState())
	row.placed = placed
	local _, yaw = workspace.CurrentCamera.CFrame:ToOrientation()
	row.yaw = math.deg(yaw)
	row.mouseX = UserInputService:GetMouseLocation().X
	row.mouseY = UserInputService:GetMouseLocation().Y
	local camera = workspace.CurrentCamera
	local ray = camera:ViewportPointToRay(row.crosshairX, row.crosshairY)
	local look = camera.CFrame.LookVector
	row.aimOffDeg = math.deg(math.acos(math.clamp(ray.Direction:Dot(look), -1, 1)))
	row.aimRayOffDeg = math.deg(math.acos(math.clamp(Interact.DebugAim():Dot(look), -1, 1)))
	return row
end

-- Turns the real camera: the camera module starts each frame from where it left the view.
local function turnCamera(degrees: number, seconds: number)
	local spent = 0
	while spent < seconds do
		local dt = math.min(RunService.RenderStepped:Wait(), seconds - spent)
		spent += dt
		local camera = workspace.CurrentCamera
		local frame = camera.CFrame
		camera.CFrame = CFrame.new(frame.Position)
			* CFrame.Angles(0, math.rad(degrees * dt / seconds), 0)
			* frame.Rotation
	end
end

local function mouseDown(): boolean
	return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

local function placedOver(seconds: number): number
	local from = placed
	task.wait(seconds)
	return placed - from
end

-- Waits for a real press of the place button, then turns the view through it, and counts what the client sent.
local function runHoldPlan(row: { [string]: any })
	untilTrue(mouseDown, 20)
	row.pressed = mouseDown()
	row.hold = placedOver(0.8)
	local from = placed
	turnCamera(10, 0.4)
	turnCamera(-20, 0.8)
	turnCamera(10, 0.4)
	row.corrections = placed - from
	row.bridgingBefore = Interact.IsBridging()
	from = placed
	turnCamera(40, 1.6) -- slowly, so it stops at the press's limit and not on a jump
	row.turning = placed - from
	row.after = placedOver(1)
	row.bridgingAfter = Interact.IsBridging()
	row.heldThrough = mouseDown()
	untilTrue(function()
		return not mouseDown()
	end, 10)
	untilTrue(mouseDown, 10)
	row.repressed = placedOver(0.6)
	row.done = true
end

local function watchPlaced()
	Interact.OnLocalAction(function(clipId: string)
		if clipId == "BlockPlace" then
			placed += 1
		end
	end)
end

-- Which corner of the item's flat box is its tip: the one furthest along the blade at rest.
local function tipCorner(frames: { [string]: any }): Vector3
	local size: Vector3 = frames.size
	local blade = (Config.Anim.Polish.ViewModel.ItemTip :: Vector3).Unit
	local best, bestAlong = Vector3.zero, -math.huge
	for _, x in { -1, 1 } do
		for _, y in { -1, 1 } do
			local corner = Vector3.new(x * size.X / 2, y * size.Y / 2, 0)
			local along = frames.item:VectorToWorldSpace(corner):Dot(blade)
			if along > bestAlong then
				best, bestAlong = corner, along
			end
		end
	end
	return best
end

local function rounded(value: number): number
	return math.round(value * 1000) / 1000
end

-- The item's numbers, at rest or held at a point of a motion, as ratios to depth, so they hold at any window shape:
-- where the handle leaves the hand, where the tip is, how far its flat is off the line to the eye, and how near and
-- how far its art comes. Art here is the tip, the handle's end and the widest a tool's head goes, not the box's corners.
local function itemNumbers(): { [string]: any }
	local frames = ViewModel.DebugFrames()
	if not frames then
		return { shown = false }
	end
	local frame: CFrame = frames.item
	local toEye = (-frame.Position).Unit
	local flat = frame.ZVector
	local corner = tipCorner(frames)
	local across = Vector3.new(corner.X, -corner.Y, 0) * ART_WIDE
	local tip = frame:PointToWorldSpace(corner)
	local fist: Vector3 = frames.fist
	local nearest, deepest, widest, highest = math.huge, 0, 0, 0
	for _, point in
		{
			tip,
			frame:PointToWorldSpace(-corner),
			frame:PointToWorldSpace(across),
			frame:PointToWorldSpace(-across),
		}
	do
		nearest = math.min(nearest, -point.Z)
		deepest = math.max(deepest, -point.Z)
		if point.Y / -point.Z > fist.Y / -fist.Z then -- below the hand it runs off the screen on purpose
			widest = math.max(widest, math.abs(point.X / -point.Z))
			highest = math.max(highest, point.Y / -point.Z)
		end
	end
	return {
		shown = true,
		id = frames.id,
		flatOffDeg = math.deg(math.acos(math.clamp(math.abs(flat:Dot(toEye)), 0, 1))),
		partZToEye = flat:Dot(toEye),
		nearest = nearest,
		deepest = deepest,
		widest = widest,
		highest = highest,
		handleX = fist.X / -fist.Z,
		handleY = fist.Y / -fist.Z,
		tipX = tip.X / -tip.Z,
		tipY = tip.Y / -tip.Z,
		position = tostring(frame.Position),
	}
end

-- The bow as the player sees it: where its art's ends are, as ratios to depth.
local function bowNumbers(drawn: number?): { [string]: any }
	local frames = ViewModel.DebugFrames()
	local set = if frames then frames.bow else nil
	if not frames or not set then
		return { shown = false }
	end
	local frame: CFrame = frames.item
	-- The arrow's two ends where the draw has them; with no draw, the rest it would come back to and the nock.
	local back = set.Pull * (drawn or 0)
	local nockX: number = set.NockAt.X - back
	local headX = if drawn
		then nockX + set.ArrowLength
		else set.NockAt.X + set.ArrowLength - set.Pull
	local head = frame:PointToWorldSpace(Vector3.new(headX, 0, 0))
	local fletching = frame:PointToWorldSpace(Vector3.new(nockX, 0, 0))
	local limbs = {
		frame:PointToWorldSpace(set.TopAt),
		frame:PointToWorldSpace(set.BottomAt),
	}
	local nearest, deepest, widest, highest, lowest = math.huge, 0, 0, -math.huge, math.huge
	for _, point in { head, fletching, limbs[1], limbs[2] } do
		local depth = -point.Z
		nearest = math.min(nearest, depth)
		deepest = math.max(deepest, depth)
		widest = math.max(widest, math.abs(point.X / depth))
		highest = math.max(highest, point.Y / depth)
		lowest = math.min(lowest, point.Y / depth)
	end
	local toEye = (-frame.Position).Unit
	local fist: Vector3 = frames.fist
	return {
		shown = true,
		id = frames.id,
		limbTiltDeg = math.deg(math.acos(math.clamp(math.abs(frame.YVector.Y), 0, 1))),
		flatOffDeg = math.deg(math.acos(math.clamp(math.abs(frame.ZVector:Dot(toEye)), 0, 1))),
		partZToEye = frame.ZVector:Dot(toEye),
		headX = head.X / -head.Z,
		headY = head.Y / -head.Z,
		headDepth = -head.Z,
		fletchingDepth = -fletching.Z,
		fistX = fist.X / -fist.Z,
		fistY = fist.Y / -fist.Z,
		nearest = nearest,
		deepest = deepest,
		widest = widest,
		highest = highest,
		lowest = lowest,
	}
end

-- The bow at rest, then held at each pose of its draw and release.
local function runBowNumbers(): { [string]: any }
	ViewModel.DebugPose(nil)
	task.wait(0.15)
	local out: { [string]: any } = { rest = bowNumbers(), poses = {} }
	for _, pose in BOW_POSES do
		ViewModel.DebugPose(pose[1], pose[2])
		task.wait(0.15)
		local row = bowNumbers(if pose[1] == "BowDraw" then math.min(pose[2], 1) else nil)
		row.pose = pose[1]
		row.at = pose[2]
		table.insert(out.poses, row)
	end
	ViewModel.DebugPose(nil)
	return out
end

-- ─── The Minecraft bow ─────────────────────────────────────────────────────

local bowRowsSeen: { { [string]: any } } = {}
local flightsSeen = { steps = 0, minDot = 1 }

-- Watches every arrow in the air for `seconds`: which way it goes frame to frame against which way it points.
local function watchFlights(seconds: number)
	flightsSeen.steps, flightsSeen.minDot = 0, 1
	local last: { [Instance]: Vector3 } = {}
	local deadline = os.clock() + seconds
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		if os.clock() > deadline then
			connection:Disconnect()
			return
		end
		local box = workspace:FindFirstChild("ArrowFlights")
		for _, part in if box then box:GetChildren() else {} do
			if part:IsA("BasePart") then
				local was = last[part]
				if was and (part.Position - was).Magnitude > FLIGHT_MIN_MOVE then
					flightsSeen.steps += 1
					flightsSeen.minDot = math.min(
						flightsSeen.minDot,
						part.CFrame.XVector:Dot((part.Position - was).Unit)
					)
				end
				last[part] = part.Position
			end
		end
	end)
end

-- One moment of a bow check: what this client shows, and what the server has seen.
local function bowRow(label: string): { [string]: any }
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local draw = Interact.DebugDraw()
	local rig = BowRig.Debug()
	local frames = ViewModel.DebugFrames()
	local set = if frames then frames.bow else nil
	local camera = workspace.CurrentCamera
	local highlight = camera:FindFirstChild("BlockHighlight")
	local call = ReplicatedStorage:FindFirstChild("TestCall")
	local row: { [string]: any } = {
		label = label,
		drawing = Interact.IsDrawing(),
		confirmed = draw.confirmed,
		seconds = draw.seconds,
		spent = draw.spent,
		button = draw.button,
		sinceShot = draw.sinceShot,
		breaking = Interact.IsBreaking(),
		hover = highlight ~= nil and (highlight :: SelectionBox).Adornee ~= nil,
		attr = character ~= nil and character:GetAttribute(Config.Combat.Bow.DrawAttribute) == true,
		fov = camera.FieldOfView,
		walk = if humanoid then humanoid.WalkSpeed else -1,
		strung = rig.strung,
		nocked = rig.nocked,
		vmBow = set ~= nil,
		vmArrow = set ~= nil and set.Arrow ~= nil,
		stringDot = if set
			then set.Top.CFrame.LookVector:Dot(set.Bottom.CFrame.LookVector)
			else nil,
		flight = ArrowFlight.Debug(),
		item = Hotbar.GetSelected(),
		motion = ViewModel.Debug().motion,
		server = if call
			then HttpService:JSONDecode((call :: RemoteFunction):InvokeServer("tBowRow", {}))
			else nil,
	}
	table.insert(bowRowsSeen, row)
	return row
end

-- ─── A roll in a match ─────────────────────────────────────────────────────

local rollRows: { { [string]: any } } = {}
local bannerTitles: { string } = {}

local function rollRow(label: string): { [string]: any }
	local api = Rewards._TestApi()
	local moment = api.Moment()
	local gui = player.PlayerGui:FindFirstChild("MenuMouse")
	local row = {
		label = label,
		mode = player:GetAttribute("Mode"),
		reveal = api.Current() ~= nil,
		missed = api.Missed(),
		held = WalletDisplay.IsHeld(),
		awaiting = WalletDisplay.IsAwaitingOpen(),
		momentUp = moment ~= nil and moment.Visible,
		guard = gui ~= nil and gui:IsA("ScreenGui") and gui.Enabled,
	}
	table.insert(rollRows, row)
	return row
end

-- Which titles the hub's banner shows over the next `seconds`.
local function watchBanner(seconds: number)
	table.clear(bannerTitles)
	local moments = player.PlayerGui:FindFirstChild("Moments")
	local banner = moments and moments:FindFirstChild("MediumBanner", true)
	local title = banner and banner:FindFirstChild("Title")
	task.spawn(function()
		local deadline = os.clock() + seconds
		while os.clock() < deadline do
			if
				banner
				and banner:IsA("GuiObject")
				and banner.Visible
				and title
				and title:IsA("TextLabel")
				and not table.find(bannerTitles, title.Text)
			then
				table.insert(bannerTitles, title.Text)
			end
			task.wait(0.05)
		end
	end)
end

-- ─── The mouse in a menu ───────────────────────────────────────────────────

-- How far from the screen's centre the mouse gets while the tool moves it. A locked mouse stays at the centre, whatever
-- MouseBehavior says: it reads LockCenter in first person with a Modal button up as well.
local function mouseFar(seconds: number): number
	local centre = workspace.CurrentCamera.ViewportSize / 2
	local far = 0
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		far = math.max(far, (UserInputService:GetMouseLocation() - centre).Magnitude)
		RunService.RenderStepped:Wait()
	end
	return far
end

local function panelUp(): string?
	local panels = player.PlayerGui:FindFirstChild("HubPanels")
	for _, name in MENU_PANELS do
		local panel = panels and panels:FindFirstChild(name)
		if panel and panel:IsA("GuiObject") and panel.Visible and not UIKit.IsLeaving(panel) then
			return name
		end
	end
	return nil
end

-- Which panel was open just before each reveal started, for C83.
local revealBefore: { { [string]: any } } = {}

local function menuRow(label: string, seconds: number, extra: { [string]: any }?): { [string]: any }
	local gui = player.PlayerGui:FindFirstChild("MenuMouse")
	local row: { [string]: any } = extra or {}
	row.label = label
	row.far = rounded(mouseFar(seconds))
	row.guard = gui ~= nil and gui:IsA("ScreenGui") and gui.Enabled
	row.behavior = UserInputService.MouseBehavior.Name
	row.panel = panelUp()
	table.insert(menuRows, row)
	return row
end

local function turnTo(at: Vector3)
	local camera = workspace.CurrentCamera
	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, at)
end

-- Stands the player on the plaza's side of a prompt and turns the view to it: an off-screen prompt is not live.
local function standAtPrompt(anchor: BasePart)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local world = Config.Meta.Hub.World :: { [string]: any }?
	local layout = if world then world.Layout else nil
	local map = workspace:FindFirstChild("Map")
	local town = layout ~= nil and map ~= nil and map:GetAttribute(TOWN_ATTRIBUTE) == true
	local plaza: Vector3 = if town and layout then layout.ProbePlaza else PLAZA
	local toPlaza = plaza - Vector3.new(anchor.Position.X, 0, anchor.Position.Z)
	-- The portal stands on the plaza's own centre, where there is no side to take.
	local flat = if toPlaza.Magnitude > 1 then toPlaza.Unit else Vector3.zAxis
	local at = anchor.Position + flat * STATION_STAND
	root.CFrame = CFrame.lookAt(
		Vector3.new(at.X, root.Position.Y, at.Z),
		Vector3.new(anchor.Position.X, root.Position.Y, anchor.Position.Z)
	)
	root.AssemblyLinearVelocity = Vector3.zero
	task.wait(0.2)
	turnTo(anchor.Position)
	task.wait(0.2)
end

local function stationAnchor(row: { string }): BasePart?
	local map = workspace:FindFirstChild("Map")
	local place = map and map:FindFirstChild(row[1])
	local anchor = place and place:FindFirstChild(row[2])
	return if anchor and anchor:IsA("BasePart") then anchor else nil
end

-- The tool moves the mouse all through this. Every panel by MetaUI.Open, then every station by its prompt.
local function runMenuPlan()
	menuDone = false
	table.clear(menuRows)
	table.clear(revealBefore)
	menuRow("none", 0.8)
	for _, name in MENU_PANELS do
		MetaUI.Open(name)
		task.wait(0.2)
		menuRow(name, 0.7)
	end
	for _, row in MENU_STATIONS do
		local anchor = stationAnchor(row)
		local prompt = anchor and anchor:FindFirstChildOfClass("ProximityPrompt")
		if anchor and prompt then
			standAtPrompt(anchor)
			prompt:InputHoldBegin()
			task.wait(prompt.HoldDuration + 0.1)
			prompt:InputHoldEnd()
			task.wait(0.3)
			menuRow("E_" .. tostring(anchor:GetAttribute("Station")), 0.6)
		end
	end
	menuDone = true
end

local function guiButtonCentre(button: GuiObject): (number, number)
	local gui = button:FindFirstAncestorWhichIsA("ScreenGui")
	local inset = if gui and gui.IgnoreGuiInset then GuiService:GetGuiInset().Y else 0
	local centre = button.AbsolutePosition + button.AbsoluteSize / 2
	return math.floor(centre.X), math.floor(centre.Y - inset)
end

-- A chest reveal at its end pose, buttons up, waiting for a real click. twoD: hides the chest model on this client for
-- as long as it takes to start, so it plays the storyboard, which is all a client with no cutscene ever sees.
local function startReveal(twoD: boolean): { [string]: any }
	table.insert(revealBefore, { twoD = twoD, panel = panelUp() or "none" })
	local api = Rewards._TestApi()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	local chest = if twoD and models then models:FindFirstChild("Chest_" .. REVEAL_CRATE) else nil
	local realName = if chest then chest.Name else ""
	if chest then
		chest.Name = realName .. "_ProbeHidden"
	end
	api.SetProbe(false, nil)
	api.Preview(REVEAL_CRATE, REVEAL_RARITY, false)
	local current = api.Current()
	local out: { [string]: any } = { cutscene = current ~= nil and current.Cutscene == true }
	if chest then
		chest.Name = realName
	end
	task.wait(0.4)
	api.Skip()
	task.wait(REVEAL_END_SECONDS)
	local moment = api.Moment()
	local nice = moment and moment:FindFirstChild("NiceButton", true)
	if nice and nice:IsA("GuiObject") then
		out.niceVisible = nice.Visible
		out.toolX, out.toolY = guiButtonCentre(nice)
	end
	return out
end

-- Every clickable thing the moments screen holds: a reveal's two buttons and nothing else.
local function momentButtons(): { string }
	local names: { string } = {}
	local moments = player.PlayerGui:FindFirstChild("Moments")
	for _, button in if moments then moments:GetDescendants() else {} do
		if button:IsA("GuiButton") then
			table.insert(names, button.Name)
		end
	end
	table.sort(names)
	return names
end

local function chestIconHost(): Instance?
	local hud = player.PlayerGui:FindFirstChild("TrainingHud")
	local cell = hud and hud:FindFirstChild("Give_Chest", true)
	return cell and cell:FindFirstChild("Icon")
end

-- The cube a held chest is, and what the panel's row really has mounted.
local function chestCube(): { [string]: any }
	local function facesOf(root: Instance?): { [string]: string }
		local faces: { [string]: string } = {}
		for _, face in if root then root:GetDescendants() else {} do
			if face:IsA("Texture") then
				faces[face.Face.Name] = face.Texture
			end
		end
		return faces
	end
	local cube = BlockCube.BuildTextured("Chest", 2)
	local held = facesOf(cube)
	if cube then
		cube:Destroy()
	end
	local host = chestIconHost()
	return {
		held = held,
		faces = facesOf(host and host:FindFirstChildWhichIsA("ViewportFrame", true)),
	}
end

-- Every frame for `seconds`: is the hand up, what plays, where the tip is in camera space, was anything made anew.
local function watchSwing(seconds: number)
	table.clear(swingRows)
	if swingWatch then
		swingWatch:Disconnect()
	end
	local started = os.clock()
	local rest = ViewModel.DebugFrames()
	local corner = if rest then tipCorner(rest) else Vector3.zero
	local camera = workspace.CurrentCamera
	local lastTip: Vector3? = nil
	local lastItem: Instance? = nil
	local lastModel: Instance? = nil
	local remade = 0
	swingWatch = RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock() - started
		if now > seconds then
			if swingWatch then
				swingWatch:Disconnect()
				swingWatch = nil
			end
			return
		end
		local state = ViewModel.Debug()
		local character = player.Character
		local head = if character then character:FindFirstChild("Head") else nil
		local row: { [string]: any } = {
			t = rounded(now),
			dt = rounded(dt),
			shown = state.shown,
			motion = state.motion,
			zoom = rounded((camera.CFrame.Position - camera.Focus.Position).Magnitude),
			head = if head and head:IsA("BasePart")
				then rounded((camera.CFrame.Position - head.Position).Magnitude)
				else -1,
		}
		local model = camera:FindFirstChild("ViewModel")
		local item = if model then model:FindFirstChild("ViewItem") else nil
		if
			(lastModel and model and model ~= lastModel) or (lastItem and item and item ~= lastItem)
		then
			remade += 1
		end
		lastModel, lastItem = model or lastModel, item or lastItem
		row.remade = remade
		local frames = ViewModel.DebugFrames()
		if frames then
			local tip: Vector3 = frames.item:PointToWorldSpace(corner)
			row.x, row.y, row.z = rounded(tip.X), rounded(tip.Y), rounded(tip.Z)
			row.move = if lastTip then rounded((tip - lastTip).Magnitude) else 0
			lastTip = tip
		end
		table.insert(swingRows, row)
	end)
end

-- A retune for a look or a control: rows of a Config table, a three-number row being a Vector3, deeper tables by key.
local function retune(rows: any, changes: any)
	for key, value in changes do
		if type(value) ~= "table" then
			rows[key] = value
		elseif type(value[1]) == "number" then
			rows[key] = Vector3.new(value[1], value[2], value[3])
		else
			rows[key] = rows[key] or {}
			retune(rows[key], value)
		end
	end
end

local function runSwordNumbers(): { [string]: any }
	local out: { [string]: any } = { rest = itemNumbers() }
	local nearest = out.rest.nearest or math.huge
	local deepest = out.rest.deepest or 0
	for _, at in SWING_SAMPLES do
		ViewModel.DebugPose("Swing", at)
		task.wait(0.15)
		local row = itemNumbers()
		nearest = math.min(nearest, row.nearest or math.huge)
		deepest = math.max(deepest, row.deepest or 0)
	end
	ViewModel.DebugPose(nil)
	out.nearest = nearest
	out.deepest = deepest
	out.nearPlane = -workspace.CurrentCamera.NearPlaneZ
	local hand = workspace.CurrentCamera:FindFirstChild("ViewModel")
	local arm = hand and hand:FindFirstChild("Right Arm")
	for _, child in if arm then arm:GetChildren() else {} do
		if child:IsA("Texture") and child.Face == Enum.NormalId.Bottom then
			out.fistFirstV = child.OffsetStudsV / child.StudsPerTileV
		end
	end
	return out
end

-- Where a world point is, for the mouse tool.
local function project(at: Vector3): { [string]: any }
	local camera = workspace.CurrentCamera
	local inset = UserInputService:GetMouseLocation().Y - player:GetMouse().Y
	local point, onScreen = camera:WorldToViewportPoint(at)
	return { x = math.floor(point.X), y = math.floor(point.Y - inset), on = onScreen }
end

-- A line of the match's feed, on screen now.
local function feedShows(text: string): boolean
	local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MatchHud")
	local feed = gui and gui:FindFirstChild("KillFeed")
	if not gui or not feed or not (gui :: ScreenGui).Enabled or not (feed :: GuiObject).Visible then
		return false
	end
	for _, label in feed:GetDescendants() do
		if label:IsA("TextLabel") and label.Visible and label.Text == text then
			return true
		end
	end
	return false
end

-- A failed entry, from the gate's prompt to being able to walk and queue again. It leaves the queue joined: the
-- server's half reads it and leaves.
local function runFailedEntry(): { [string]: any }
	watchNotices()
	task.wait(Config.Meta.Remote.Gaps.Training_Enter)
	local out: { [string]: any } = { startMode = mode(), pressed = pressPrompt() }
	out.notified = untilTrue(function()
		return table.find(notices, TRAINING.Copy.Failed) ~= nil
	end, ENTER_WAIT)
	untilTrue(function()
		out.banner = bannerText()
		return out.banner == TRAINING.Copy.Failed
	end, 2)
	out.back = untilTrue(function()
		return mode() == nil
	end, ENTER_WAIT)
	task.wait(LOBBY_SETTLE)
	out.mode = mode()
	out.hotbar = hotbarCount()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and root and root:IsA("BasePart") then
		out.walkSpeed = humanoid.WalkSpeed
		out.anchored = root.Anchored
		local from = root.Position
		humanoid:MoveTo(from + root.CFrame.LookVector * WALK_PROBE)
		task.wait(1)
		out.walked = (root.Position - from).Magnitude
	end
	fire("Queue_Request", "Join", "Duels")
	task.wait(SETTLE)
	return out
end

-- Every clip by name on him, through the panel's own action, and whether it really started.
local function runClips(): { [string]: any }
	panelApi._SetOpen(true)
	panelApi._Tab(TRAINING.Panel.TabClips)
	task.wait(SETTLE)
	AnimationPlayer.DebugLog(true)
	local missing: { string } = {}
	local count = 0
	for name in (AnimationData :: any).Clips do
		count += 1
		if not panelApi._Press("Clip_" .. name) then
			table.insert(missing, "button " .. name)
		end
		task.wait(CLIP_GAP)
	end
	task.wait(SETTLE)
	local seen: { [string]: boolean } = {}
	for _, row in AnimationPlayer.DebugLog(true) do
		seen[row.Clip] = true
	end
	for name in (AnimationData :: any).Clips do
		if not seen["View_" .. name] then
			table.insert(missing, "clip " .. name)
		end
	end
	panelApi._Press("StopClip")
	return { count = count, missing = missing }
end

-- Every Sfx row through the panel's own action, and whether its Sound exists afterwards and has loaded.
local function runSounds(): { [string]: any }
	panelApi._SetOpen(true)
	panelApi._Tab(TRAINING.Panel.TabSounds)
	task.wait(SETTLE)
	local missing: { string } = {}
	local unloaded: { string } = {}
	local count = 0
	local before = #SoundService:GetChildren()
	local board = require(script.Parent:WaitForChild("SoundBoard"))
	for key in require(script.Parent:WaitForChild("AudioMix")).AllRows() do
		count += 1
		if not panelApi._Press("Play_" .. key) then
			table.insert(missing, key)
		end
		task.wait(CLIP_GAP)
		local row = board.Debug().playing[key]
		if not row then
			table.insert(missing, key)
		elseif not row.loaded then
			table.insert(unloaded, key)
		end
		board.StopAll()
	end
	return {
		count = count,
		missing = missing,
		unloaded = unloaded,
		soundsBefore = before,
		soundsAfter = #SoundService:GetChildren(),
	}
end

local function runPanel(): { [string]: any }
	panelApi._SetOpen(true)
	for _, tab in
		{
			TRAINING.Panel.TabDummies,
			TRAINING.Panel.TabClass,
			TRAINING.Panel.TabClips,
			TRAINING.Panel.TabSounds,
			TRAINING.Panel.TabItems,
		}
	do
		panelApi._Tab(tab)
		task.wait(WAIT_STEP)
	end
	local debug = panelApi.Debug()
	local counts = { Give = 0, Set = 0, Clip = 0, Play = 0 }
	for _, name in debug.actions do
		local head = string.match(name, "^(%a+)_")
		if head and counts[head] then
			counts[head] += 1
		end
	end
	debug.counts = counts
	debug.actions = nil
	local itemCount = 0
	for _, item in Items :: any do
		if type(item) == "table" then
			itemCount += 1
		end
	end
	debug.itemRows = itemCount
	return debug
end

local function runStats(): { [string]: any }
	return panelApi.Debug()
end

local function hud(): { [string]: any }
	local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MatchHud")
	local info = gui and gui:FindFirstChild("InfoPanel")
	local out: { [string]: any } = { enabled = gui and (gui :: ScreenGui).Enabled, rows = {} }
	if info then
		local timer = info:FindFirstChild("ModeTimer")
		out.modeTimer = if timer then (timer :: TextLabel).Text else nil
		local stats = info:FindFirstChild("Stats")
		out.stats = if stats then (stats :: TextLabel).Text else nil
		local resources = info:FindFirstChild("Resources")
		out.resources = if resources then (resources :: GuiObject).Visible else nil
		local teams = info:FindFirstChild("Teams")
		for _, row in if teams then teams:GetChildren() else {} do
			if row:IsA("GuiObject") and row.Visible then
				table.insert(
					out.rows,
					(row:FindFirstChild("TeamName") :: TextLabel).Text
						.. " = "
						.. (row:FindFirstChild("BedState") :: TextLabel).Text
				)
			end
		end
	end
	return out
end

-- ─── UI motion (C94-C101) ──────────────────────────────────────────────────

local HUD_OPENERS: { [string]: string } = {
	UpgradesPanel = "LeftGrid.UpgradesButton",
	CratesPanel = "RightColumn.CratesButton",
	ClassesPanel = "LeftGrid.ClassesButton",
	ModePicker = "PlayButton",
	LockerPanel = "LeftGrid.LockerButton",
	IndexPanel = "LeftGrid.IndexButton",
	ShopPanel = "RightColumn.ShopButton",
}
local UI_REST_Z = 2
local UI_PAD = 0.1 -- seconds past a motion's end before reading its end state
local UI_SCALE_SLACK = 0.002
local UI_SPAM = 30
local UI_LEAK_CYCLES = 50
local UI_IDLE_SECONDS = 4
local UI_WAITS = { 0, 0.03, 0.08, 0.15 }
local UI_SLIDE_TRIES = 12 -- C98: a banner's way out, read each time, since whether a frame lands badly is chance
local UI_SLIDE_SECONDS = 0.05
local uiRows: { { [string]: any } } = {}
local uiLog: { { [string]: any } } = {}
local uiWatch: RBXScriptConnection? = nil
local uiTouchBase = true

local function uiSeconds(row: any): number
	return row.Duration * UIKit.MotionDebug().slow + UI_PAD
end

local function uiPanels(): Instance
	return player.PlayerGui:WaitForChild("HubPanels")
end

local function hubPanel(name: string): GuiObject
	return uiPanels():FindFirstChild(name) :: GuiObject
end

local function uiScaleOf(gui: Instance): number
	local scale = gui:FindFirstChildOfClass("UIScale")
	return if scale then scale.Scale else 1
end

local function uiFacts(name: string): { [string]: any }
	local panel = hubPanel(name)
	local scrim = uiPanels():FindFirstChild("Scrim") :: GuiButton
	local menu = player.PlayerGui:FindFirstChild("MenuMouse") :: ScreenGui
	local debug = UIKit.MotionDebug()
	return {
		visible = panel.Visible,
		leaving = UIKit.IsLeaving(panel),
		scale = rounded(uiScaleOf(panel)),
		x = panel.Position.X.Offset,
		y = panel.Position.Y.Offset,
		z = panel.ZIndex,
		scrim = scrim.Visible,
		scrimT = rounded(scrim.BackgroundTransparency),
		scrimActive = scrim.Active,
		menu = menu.Enabled,
		touch = GuiService.TouchControlsEnabled,
		open = MetaUI._Test().OpenName(),
		dead = debug.dead,
	}
end

-- A panel at rest, open or closed: every number exact, and everything that goes with it.
local function restFails(
	fails: { string },
	label: string,
	name: string,
	open: boolean,
	touch: boolean,
	scrimT: number
)
	local f = uiFacts(name)
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, string.format("%s %s: %s", label, name, text))
		end
	end
	want(f.visible == open, "visible " .. tostring(f.visible))
	want(not f.leaving, "still leaving")
	want(f.scale == 1, "scale " .. f.scale)
	want(f.x == 0 and f.y == 0, string.format("offset %d,%d", f.x, f.y))
	want(f.z == UI_REST_Z, "z " .. f.z)
	want(f.scrim == open, "scrim " .. tostring(f.scrim))
	want(f.scrimT == scrimT, "scrim transparency " .. f.scrimT)
	want(f.scrimActive, "scrim dead")
	want(f.menu == open, "menu mouse " .. tostring(f.menu))
	want(f.touch == if open then false else touch, "touch " .. tostring(f.touch))
	want(f.open == if open then name else nil, "open says " .. tostring(f.open))
	want(f.dead == 0, f.dead .. " buttons left dead")
end

local function uiCardScales(fails: { string }, label: string, root: Instance)
	for _, inst in root:GetDescendants() do
		if
			inst:IsA("UIScale")
			and inst.Name ~= "PanelScale"
			and inst.Name ~= "FxScale"
			and inst.Parent
		then
			local want = 1
			if math.abs(inst.Scale - want) > UI_SCALE_SLACK then
				table.insert(
					fails,
					string.format("%s: %s at %.3f", label, inst.Parent.Name, inst.Scale)
				)
			end
		end
	end
end

local function uiStartLog()
	table.clear(uiLog)
	uiTouchBase = GuiService.TouchControlsEnabled
	if uiWatch then
		uiWatch:Disconnect()
	end
	local last = ""
	uiWatch = RunService.RenderStepped:Connect(function()
		local menu = player.PlayerGui:FindFirstChild("MenuMouse") :: ScreenGui
		local open = MetaUI._Test().OpenName()
		local visible: { string } = {}
		for _, name in MENU_PANELS do
			if hubPanel(name).Visible then
				table.insert(visible, name)
			end
		end
		local text = string.format(
			"%s|%s|%s|%s",
			tostring(open),
			tostring(menu.Enabled),
			tostring(GuiService.TouchControlsEnabled),
			table.concat(visible, ",")
		)
		if text ~= last then
			last = text
			table.insert(uiLog, {
				t = rounded(os.clock()),
				open = open or "",
				menu = menu.Enabled,
				touch = GuiService.TouchControlsEnabled,
				visible = visible,
			})
		end
	end)
end

-- The real clicks' log: each opener opened its panel, and the mouse and touch changed in the frame that said so.
local function uiClicksResult(): { [string]: any }
	if uiWatch then
		uiWatch:Disconnect()
		uiWatch = nil
	end
	local fails: { string } = {}
	local opened: { [string]: boolean } = {}
	for _, row in uiLog do
		if (row.open ~= "") ~= row.menu then
			table.insert(
				fails,
				string.format("menu mouse %s with open %q", tostring(row.menu), row.open)
			)
		end
		if row.touch ~= (row.open == "" and uiTouchBase) then
			table.insert(
				fails,
				string.format("touch %s with open %q", tostring(row.touch), row.open)
			)
		end
		if row.open ~= "" then
			opened[row.open] = true
		end
	end
	for _, name in MENU_PANELS do
		if not opened[name] then
			table.insert(fails, "never opened " .. name)
		end
		local f = uiFacts(name)
		if f.visible or f.scale ~= 1 or f.y ~= 0 then
			table.insert(
				fails,
				string.format(
					"%s ended visible=%s scale=%s y=%d",
					name,
					tostring(f.visible),
					f.scale,
					f.y
				)
			)
		end
	end
	return { rows = #uiLog, log = uiLog, fails = fails, done = true }
end

local function runC94(): { [string]: any }
	local fails: { string } = {}
	local motion = Theme.Motion
	local scrim = uiPanels():FindFirstChild("Scrim") :: GuiObject
	local scrimT = rounded(scrim.BackgroundTransparency)
	local touch = GuiService.TouchControlsEnabled
	local rewards = Rewards._TestApi()
	local out: { [string]: any } = {}

	-- Every panel, each side of its motion: what it means is true at once, and the look lands exact.
	for _, name in MENU_PANELS do
		MetaUI.Open(name)
		local f = uiFacts(name)
		if f.open ~= name or not f.menu or f.touch or not f.visible then
			table.insert(fails, name .. ": the open was not true at once")
		end
		if f.scale == 1 and f.y == 0 then
			table.insert(fails, name .. ": no motion on open")
		end
		task.wait(uiSeconds(motion.PanelOpen))
		restFails(fails, "open", name, true, touch, scrimT)
		MetaUI.Close()
		f = uiFacts(name)
		if f.open ~= nil or f.menu or f.touch ~= touch or not f.leaving or not f.visible then
			table.insert(fails, name .. ": the close was not true at once")
		end
		task.wait(uiSeconds(motion.PanelLeave))
		restFails(fails, "closed", name, false, touch, scrimT)
	end

	-- Fast opens and closes, any which way.
	for index = 1, UI_SPAM do
		MetaUI.Open(MENU_PANELS[index % #MENU_PANELS + 1])
		task.wait(UI_WAITS[index % #UI_WAITS + 1])
		MetaUI.Close()
		task.wait(UI_WAITS[(index + 1) % #UI_WAITS + 1])
	end
	task.wait(uiSeconds(motion.PanelOpen))
	for _, name in MENU_PANELS do
		restFails(fails, "spam", name, false, touch, scrimT)
	end

	-- A reopen during the leave turns it around, and no old timer hides it.
	MetaUI.Open("LockerPanel")
	task.wait(uiSeconds(motion.PanelOpen))
	MetaUI.Close()
	task.wait(motion.PanelLeave.Duration * UIKit.MotionDebug().slow / 2)
	out.midLeave = uiFacts("LockerPanel")
	MetaUI.Open("LockerPanel")
	local reopened = uiFacts("LockerPanel")
	if reopened.leaving or reopened.open ~= "LockerPanel" or not reopened.menu then
		table.insert(fails, "reopen: not open at once")
	end
	task.wait(uiSeconds(motion.PanelOpen) + uiSeconds(motion.PanelLeave))
	restFails(fails, "reopen", "LockerPanel", true, touch, scrimT)
	out.iconsAfterReopen = Icon3D.Debug().live
	if out.iconsAfterReopen == 0 then
		table.insert(fails, "reopen: the icons went")
	end
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))
	out.iconsAfterClose = Icon3D.Debug().live
	if out.iconsAfterClose ~= 0 then
		table.insert(fails, "close: icons left mounted " .. out.iconsAfterClose)
	end

	-- Panel to panel: the scrim never moves, the new one is on top, the old one is dead.
	MetaUI.Open("ClassesPanel")
	task.wait(uiSeconds(motion.PanelOpen))
	local scrimLow, scrimHigh = 1, 0
	local scrimSeen = true
	local watch = RunService.RenderStepped:Connect(function()
		scrimLow = math.min(scrimLow, scrim.BackgroundTransparency)
		scrimHigh = math.max(scrimHigh, scrim.BackgroundTransparency)
		scrimSeen = scrimSeen and scrim.Visible
	end)
	MetaUI.Open("ShopPanel")
	local oldSide, newSide = uiFacts("ClassesPanel"), uiFacts("ShopPanel")
	if not oldSide.leaving or not oldSide.visible then
		table.insert(fails, "cross: the old panel is not leaving")
	end
	if
		not newSide.visible
		or newSide.z <= oldSide.z
		or newSide.open ~= "ShopPanel"
		or not newSide.menu
	then
		table.insert(fails, "cross: the new panel is not on top and open")
	end
	task.wait(uiSeconds(motion.PanelOpen))
	watch:Disconnect()
	if not scrimSeen or rounded(scrimLow) ~= scrimT or rounded(scrimHigh) ~= scrimT then
		table.insert(fails, string.format("cross: the scrim moved %.3f..%.3f", scrimLow, scrimHigh))
	end
	restFails(fails, "cross", "ShopPanel", true, touch, scrimT)
	if hubPanel("ClassesPanel").Visible then
		table.insert(fails, "cross: the old panel stayed")
	end
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))

	-- A match start in mid-motion, either way.
	for _, moment in { "open", "leave" } do
		MetaUI.Open("UpgradesPanel")
		if moment == "leave" then
			task.wait(uiSeconds(motion.PanelOpen))
			MetaUI.Close()
		end
		task.wait()
		player:SetAttribute("Mode", TRAINING.ModeId)
		task.wait() -- the attribute's signal
		local f = uiFacts("UpgradesPanel")
		if f.open ~= nil or f.menu then
			table.insert(fails, "match start at " .. moment .. ": still open")
		end
		player:SetAttribute("Mode", nil)
		task.wait(uiSeconds(motion.PanelLeave))
		restFails(fails, "match start at " .. moment, "UpgradesPanel", false, touch, scrimT)
	end
	task.wait(uiSeconds(motion.BannerIn))

	-- A chest's cutscene arriving in mid-open: the panel stays open under it and comes back as it was.
	MetaUI.Open("CratesPanel")
	task.wait()
	rewards.SetProbe(false, nil)
	out.cutscene = rewards.Preview(REVEAL_CRATE, REVEAL_RARITY, false)
	task.wait(0.3)
	out.panelsDuring = (uiPanels() :: ScreenGui).Enabled
	if out.panelsDuring then
		table.insert(fails, "cutscene: the panels stayed up")
	end
	rewards.Skip()
	task.wait(REVEAL_END_SECONDS)
	rewards.Close()
	task.wait(uiSeconds(motion.PanelOpen))
	if not (uiPanels() :: ScreenGui).Enabled then
		table.insert(fails, "cutscene: the panels did not come back")
	end
	restFails(fails, "cutscene", "CratesPanel", true, touch, scrimT)
	-- And in mid-leave: closed stays closed.
	MetaUI.Close()
	task.wait()
	out.cutscene2 = rewards.Preview(REVEAL_CRATE, REVEAL_RARITY, false)
	task.wait(0.3)
	rewards.Skip()
	task.wait(REVEAL_END_SECONDS)
	rewards.Close()
	task.wait(uiSeconds(motion.PanelOpen))
	restFails(fails, "cutscene at leave", "CratesPanel", false, touch, scrimT)
	out.fails = fails
	out.done = true
	return out
end

-- Training's panel and the Item Shop: a menu toggled in mid-motion, each way, in a match.
local function shopPrompt(): ProximityPrompt?
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("ProximityPrompt") and inst.Name == "ShopPrompt" then
			return inst
		end
	end
	return nil
end

local function uiShopOpen(): boolean
	local prompt = shopPrompt()
	local anchor = prompt and prompt.Parent
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		not prompt
		or not anchor
		or not anchor:IsA("BasePart")
		or not root
		or not root:IsA("BasePart")
	then
		return false
	end
	if (root.Position - anchor.Position).Magnitude > prompt.MaxActivationDistance - 2 then
		local away = anchor.CFrame.LookVector * 5
		root.CFrame = CFrame.lookAt(anchor.Position + away, anchor.Position)
		root.AssemblyLinearVelocity = Vector3.zero
		task.wait(SETTLE)
	end
	turnTo(anchor.Position)
	task.wait(PROMPT_SETTLE)
	prompt:InputHoldBegin()
	task.wait(0.05)
	prompt:InputHoldEnd()
	return untilTrue(ItemShop.IsOpen, ENTER_WAIT)
end

local function runC94Menus(): { [string]: any }
	local fails: { string } = {}
	local motion = Theme.Motion
	local out: { [string]: any } = {}
	local menu = player.PlayerGui:FindFirstChild("MenuMouse") :: ScreenGui
	local hudRoot = player.PlayerGui:FindFirstChild("TrainingHud") :: ScreenGui
	local frame = hudRoot:FindFirstChild("Panel") :: GuiObject
	local close = frame:FindFirstChild("CloseButton", true) :: GuiButton
	-- Toggled fast and in every part of its motion.
	for index = 1, UI_SPAM do
		panelApi._SetOpen(true)
		if not menu.Enabled then
			table.insert(fails, "training open: mouse not free at once")
		end
		task.wait(UI_WAITS[index % #UI_WAITS + 1])
		panelApi._SetOpen(false)
		if menu.Enabled then
			table.insert(fails, "training close: mouse not locked at once")
		end
		if close.Modal then
			table.insert(fails, "training close: its Modal button still frees the mouse")
		end
		task.wait(UI_WAITS[(index + 1) % #UI_WAITS + 1])
	end
	task.wait(uiSeconds(motion.PanelOpen))
	if frame.Visible or uiScaleOf(frame) ~= 1 or panelApi.Debug().open or menu.Enabled then
		table.insert(fails, "training: did not end shut and exact")
	end
	if not close.Modal then
		table.insert(fails, "training: its Modal flag did not come back")
	end
	panelApi._SetOpen(true)
	task.wait(uiSeconds(motion.PanelOpen))
	if not frame.Visible or uiScaleOf(frame) ~= 1 or not menu.Enabled then
		table.insert(fails, "training: did not end open and exact")
	end
	panelApi._SetOpen(false)
	task.wait(uiSeconds(motion.PanelLeave))

	out.shopOpened = uiShopOpen()
	local shop = player.PlayerGui:FindFirstChild("ItemShop") :: ScreenGui
	local shopPanel = shop:FindFirstChild("Panel") :: GuiObject
	local shopClose = shopPanel:FindFirstChild("CloseButton", true) :: GuiButton
	if not out.shopOpened then
		table.insert(fails, "the shop did not open")
	else
		task.wait(uiSeconds(motion.PanelOpen))
		if uiScaleOf(shopPanel) ~= 1 or not menu.Enabled then
			table.insert(fails, "shop: not open and exact")
		end
		out.cells = #UIKit.Cards(shopPanel, { "ItemCell_" })
		-- A close: what it means now, the look after.
		out.rest = tostring(shopPanel.Position)
		ItemShop._Close()
		if menu.Enabled or ItemShop.IsOpen() or shopClose.Modal then
			table.insert(fails, "shop close: not true at once")
		end
		task.wait(uiSeconds(motion.PanelLeave))
		if
			shop.Enabled
			or tostring(shopPanel.Position) ~= out.rest
			or uiScaleOf(shopPanel) ~= 1
		then
			table.insert(fails, "shop close: not exact")
		end
		if not shopClose.Modal then
			table.insert(fails, "shop close: its Modal flag did not come back")
		end
	end
	out.fails = fails
	out.done = true
	return out
end

-- Rows taken while the mouse tool works.
local function uiHoverRow(label: string, path: string?): { [string]: any }
	local debug = UIKit.MotionDebug()
	debug.lifted.PlayButton = nil -- it breathes whenever nothing covers it
	local row: { [string]: any } = {
		label = label,
		hovering = debug.hovering,
		watching = debug.watching,
		ticks = debug.ticks,
		lifted = debug.lifted,
		icons = Icon3D.Debug().live,
	}
	local gui = if path then uiPanels():FindFirstChild(path, true) else nil
	if gui and gui:IsA("GuiObject") then
		row.card = gui.Name
		row.lift = UIKit.LiftDebug(gui)
		local glow = gui:FindFirstChild("HoverGlow")
		row.glow = if glow and glow:IsA("Frame") then rounded(glow.BackgroundTransparency) else nil
	end
	table.insert(uiRows, row)
	return row
end

local function firstCard(prefix: string): GuiObject?
	local best: GuiObject? = nil
	for _, inst in uiPanels():GetDescendants() do
		if
			inst:IsA("GuiObject")
			and string.sub(inst.Name, 1, #prefix) == prefix
			and inst.Visible
		then
			if not best or inst.LayoutOrder < best.LayoutOrder then
				best = inst
			end
		end
	end
	return best
end

local function uiRowOf(label: string): { [string]: any }
	for _, row in uiRows do
		if row.label == label then
			return row
		end
	end
	return {}
end

local function uiHoverResult(): { [string]: any }
	local fails: { string } = {}
	local tokens = Theme.Motion.Hover
	local function want(ok: boolean, text: string)
		if not ok then
			table.insert(fails, text)
		end
	end
	local function near(a: any, b: number): boolean
		return type(a) == "number" and math.abs(a - b) <= UI_SCALE_SLACK
	end
	local on = uiRowOf("on")
	want(on.hovering == 1 and on.watching == true, "no hover on the card")
	local by = on.lift and on.lift.hover or 0
	want(by >= tokens.MinScale and by <= tokens.MaxScale, "no lift: " .. tostring(by))
	want(on.lift ~= nil and near(on.lift.scale, by), "not lifted")
	want(near(on.glow, tokens.Glow), "no glow " .. tostring(on.glow))
	local pressed = uiRowOf("pressed")
	want(
		pressed.lift ~= nil and near(pressed.lift.scale, by * Theme.Motion.PressScale),
		"hover with a press is not the two together"
	)
	local released = uiRowOf("released")
	want(
		released.lift ~= nil and near(released.lift.scale, by),
		"after the press, not back to the hover"
	)
	local off = uiRowOf("off")
	want(off.hovering == 0 and off.watching == false, "still hovering after the mouse left")
	want(off.lift ~= nil and near(off.lift.scale, 1), "after the mouse left, not scale 1")
	want(near(off.glow, 1), "the glow stayed")
	local closed = uiRowOf("closedOn")
	want(closed.hovering == 0 and closed.watching == false, "a close left the hover on")
	want(next(closed.lifted or {}) == nil, "a close left a card lifted")
	local rebuilt = uiRowOf("rebuilt")
	want(rebuilt.hovering == 0 and rebuilt.watching == false, "a rebuild left the hover on")
	want(next(rebuilt.lifted or {}) == nil, "a rebuild left a card lifted")
	local tabbed = uiRowOf("tabbed")
	want(tabbed.hovering == 0 and tabbed.watching == false, "a tab change left the hover on")
	local touch = uiRowOf("touch")
	want(touch.hovering == 0, "a hover on touch")
	want(touch.ticks == uiRowOf("touchBefore").ticks, "a tick on touch")
	local covered = uiRowOf("covered")
	want(covered.hovering == 0, "a hover on the HUD under the scrim")
	local gap = uiRowOf("gap")
	want(gap.ticks == (uiRowOf("gapBefore").ticks or 0) + 1, "two ticks inside the gap")
	return { rows = uiRows, fails = fails, done = true }
end

local function runC97(): { [string]: any }
	local fails: { string } = {}
	local api = MetaUI._Test()
	local motion = Theme.Motion
	local out: { [string]: any } = {}
	local slow = 6
	UIKit._SetSlowdown(slow)
	local function started(): number
		return UIKit.MotionDebug().staggersStarted
	end
	local function settle()
		task.wait(motion.Stagger.TotalSeconds * slow + UI_PAD * 2)
	end

	-- An open pops. A data push in the middle of it does not pop again.
	local before = started()
	MetaUI.Open("LockerPanel")
	out.lockerStarted = started() - before
	if out.lockerStarted ~= 1 then
		table.insert(fails, "an open did not pop the list")
	end
	task.wait(0.15)
	local count = started()
	api.Refresh()
	out.refreshStarted = started() - count
	if out.refreshStarted ~= 0 then
		table.insert(fails, "a refresh popped the list again")
	end
	settle()
	uiCardScales(fails, "after a refresh mid-pop", hubPanel("LockerPanel"))
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))

	-- A panel whose cards stay: the same, and they land.
	MetaUI.Open("ClassesPanel")
	task.wait(0.15)
	count = started()
	api.Refresh()
	if started() ~= count then
		table.insert(fails, "a refresh popped the class cards again")
	end
	settle()
	uiCardScales(fails, "class cards", hubPanel("ClassesPanel"))
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))

	-- A close in the middle: every card at rest that very moment.
	MetaUI.Open("ShopPanel")
	task.wait(0.15)
	local cards = UIKit.Cards(hubPanel("ShopPanel"), motion.Stagger.Panels.ShopPanel)
	local small = 0
	for _, card in cards do
		if uiScaleOf(card) < 1 - UI_SCALE_SLACK then
			small += 1
		end
	end
	out.smallBeforeClose = small
	if small == 0 then
		table.insert(fails, "nothing mid-pop to interrupt in the Shop")
	end
	MetaUI.Close()
	uiCardScales(fails, "a close mid-pop", hubPanel("ShopPanel"))
	task.wait(uiSeconds(motion.PanelLeave))
	uiCardScales(fails, "after the leave", hubPanel("ShopPanel"))

	-- A tab change in the middle: the old ones go and the new ones land.
	MetaUI.Open("LockerPanel")
	task.wait(0.15)
	count = started()
	api.LockerTab("Title")
	if started() ~= count + 1 then
		table.insert(fails, "a tab change did not pop the list")
	end
	task.wait(0.05)
	api.LockerTab("Head")
	settle()
	uiCardScales(fails, "a tab change mid-pop", hubPanel("LockerPanel"))
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))

	-- The longest list holds to the cap.
	MetaUI.Open("IndexPanel")
	task.wait(0.05)
	api.IndexTab("All")
	local last = UIKit.MotionDebug().lastStagger
	out.longest = last
	if last.cards <= motion.Stagger.MaxCards then
		table.insert(fails, "the Index's All page is not longer than the cap")
	end
	if last.moved ~= motion.Stagger.MaxCards then
		table.insert(fails, "moved " .. tostring(last.moved))
	end
	if last.seconds > motion.Stagger.TotalSeconds + 0.001 then
		table.insert(fails, "the whole list took " .. tostring(last.seconds))
	end
	settle()
	uiCardScales(fails, "the longest list", hubPanel("IndexPanel"))
	api.IndexTab(Config.Meta.Index.Order[1])
	settle()
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))
	UIKit._SetSlowdown(1)
	api.RefreshStaggers(false)
	out.fails = fails
	out.done = true
	return out
end

local function runC98(): { [string]: any }
	local fails: { string } = {}
	local api = MetaUI._Test()
	local motion = Theme.Motion
	local out: { [string]: any } = {}
	local moments = player.PlayerGui:FindFirstChild("Moments") :: Instance
	local noticeFrame = moments:FindFirstChild("Notice") :: GuiObject
	local queueFound = moments:FindFirstChild("QueueFound") :: GuiObject
	local label = noticeFrame:FindFirstChild("Text") :: TextLabel
	local noticeRest = tostring(noticeFrame.Position)
	local queueRest = tostring(queueFound.Position)
	local function say(text: string, seconds: number)
		api.ShowFor("Notice", seconds, function(m: Instance)
			(m:FindFirstChild("Text") :: TextLabel).Text = text
		end)
	end
	local function idle(): boolean
		return not noticeFrame.Visible and not queueFound.Visible and api.Queue() == 0
	end
	untilTrue(idle, 12)

	-- The queue's order, one slot at a time.
	local seen: { string } = {}
	local watch = RunService.RenderStepped:Connect(function()
		local now = if noticeFrame.Visible
			then label.Text
			elseif queueFound.Visible then "QueueFound"
			else nil
		if now and seen[#seen] ~= now then
			table.insert(seen, now)
		end
	end)
	say("first", 0.4)
	say("second", 0.4)
	api.ShowFor("QueueFound", 0.4, function() end)
	say("last", 0.4)
	untilTrue(idle, 6)
	watch:Disconnect()
	out.order = seen
	if table.concat(seen, ",") ~= "first,second,QueueFound,last" then
		table.insert(fails, "order " .. table.concat(seen, ","))
	end
	if
		tostring(noticeFrame.Position) ~= noticeRest
		or tostring(queueFound.Position) ~= queueRest
	then
		table.insert(fails, "a banner ended off its place")
	end

	-- A cutscene takes the one on screen back, in mid-slide, and it shows in full after.
	UIKit._SetSlowdown(4)
	say("taken", 0.5)
	task.wait(0.1)
	out.midSlide = tostring(noticeFrame.Position)
	if out.midSlide == noticeRest then
		table.insert(fails, "no slide to interrupt")
	end
	api.CutsceneHidden(true)
	out.takenVisible = noticeFrame.Visible
	out.takenAt = tostring(noticeFrame.Position)
	out.queued = api.Queue()
	if noticeFrame.Visible or out.queued ~= 1 then
		table.insert(fails, "the cutscene did not take it back")
	end
	if out.takenAt ~= noticeRest then
		table.insert(fails, "taken back off its place: " .. out.takenAt)
	end
	task.wait(1)
	if noticeFrame.Visible then
		table.insert(fails, "a banner showed under the cutscene")
	end
	api.CutsceneHidden(false)
	out.backVisible = noticeFrame.Visible
	if not noticeFrame.Visible or label.Text ~= "taken" then
		table.insert(fails, "it did not come back")
	end
	UIKit._SetSlowdown(1)
	untilTrue(idle, 6)

	-- Many slides, cut short every way: never any drift.
	for index = 1, 20 do
		say("slide" .. index, UI_WAITS[index % #UI_WAITS + 1])
		task.wait(UI_WAITS[(index + 1) % #UI_WAITS + 1])
	end
	untilTrue(idle, 10)
	task.wait(uiSeconds(motion.BannerLeave))
	out.after = tostring(noticeFrame.Position)
	if out.after ~= noticeRest then
		table.insert(fails, "drift: " .. out.after .. " from " .. noticeRest)
	end

	-- Each banner's own way out, read every time: hidden at its place, wherever the frames fall.
	local offPlace = 0
	for index = 1, UI_SLIDE_TRIES do
		say("out" .. index, UI_SLIDE_SECONDS)
		untilTrue(function(): boolean
			return noticeFrame.Visible
		end, 2)
		untilTrue(idle, 3)
		task.wait(uiSeconds(motion.BannerLeave))
		if tostring(noticeFrame.Position) ~= noticeRest then
			offPlace += 1
		end
	end
	out.offPlace = offPlace
	if offPlace > 0 then
		table.insert(
			fails,
			string.format("%d of %d banners hid off their place", offPlace, UI_SLIDE_TRIES)
		)
	end
	out.fails = fails
	out.done = true
	return out
end

-- The feed in a real match: lines arrive through the real remote from the harness.
local function uiFeedResult(rest: string): { [string]: any }
	local gui = player.PlayerGui:FindFirstChild("MatchHud") :: Instance
	local feed = gui:FindFirstChild("KillFeed") :: GuiObject
	local fails: { string } = {}
	if tostring(feed.Position) ~= rest then
		table.insert(fails, "the feed ended off its place: " .. tostring(feed.Position))
	end
	return { at = tostring(feed.Position), rest = rest, fails = fails, done = true }
end

local function runC99(): { [string]: any }
	local fails: { string } = {}
	local out: { [string]: any } = {}
	local hudGui = player.PlayerGui:FindFirstChild("HubHud") :: Instance
	local fill = hudGui:FindFirstChild("XpBar", true):FindFirstChild("Fill") :: GuiObject
	local xp, xpNext, level =
		player:GetAttribute("AccountXp"),
		player:GetAttribute("AccountXpNext"),
		player:GetAttribute("AccountLevel")
	local slow = 5
	local ease = Theme.Motion.FillEase.Duration * slow + UI_PAD
	UIKit._SetSlowdown(slow)
	local function ratio(): number
		return fill.Size.X.Scale
	end
	local function setXp(share: number)
		player:SetAttribute("AccountXp", share * xpNext)
	end
	setXp(0.2)
	task.wait(ease)
	if math.abs(ratio() - 0.2) > 0.001 then
		table.insert(fails, "did not land on .2: " .. ratio())
	end
	-- It eases, and turns to a new target from where it is.
	setXp(0.9)
	task.wait(ease * 0.4)
	out.mid = rounded(ratio())
	if out.mid <= 0.2 or out.mid >= 0.9 then
		table.insert(fails, "no ease: " .. out.mid)
	end
	setXp(0.4)
	task.wait(0.05)
	out.afterTurn = rounded(ratio())
	task.wait(ease)
	out.retarget = rounded(ratio())
	if out.retarget ~= 0.4 then
		table.insert(fails, "a retarget ended on " .. out.retarget)
	end
	-- A level goes by: up to full, from nothing, onto the true ratio, even with the number changing on the way.
	local top = 0
	local low = 1
	local sawTop = false
	local watch = RunService.RenderStepped:Connect(function()
		top = math.max(top, ratio())
		if top > 0.999 then
			sawTop = true
		end
		if sawTop then
			low = math.min(low, ratio())
		end
	end)
	player:SetAttribute("AccountLevel", (level or 1) + 1)
	setXp(0.3)
	task.wait(Theme.Motion.FillRoll.Duration * slow * 0.5)
	setXp(0.25)
	task.wait(Theme.Motion.FillRoll.Duration * slow + ease)
	watch:Disconnect()
	out.top, out.low, out.ended = rounded(top), rounded(low), rounded(ratio())
	if not sawTop then
		table.insert(fails, "the rollover did not reach full")
	end
	if out.ended ~= 0.25 then
		table.insert(fails, "the rollover ended on " .. out.ended)
	end
	if out.low > 0.26 then
		table.insert(fails, "the rollover did not start again from low: " .. out.low)
	end
	-- Back to the truth: this client's attributes only, and it lands on them exactly.
	player:SetAttribute("AccountLevel", level)
	player:SetAttribute("AccountXp", xp)
	player:SetAttribute("AccountXpNext", xpNext)
	task.wait(ease)
	UIKit._SetSlowdown(1)
	out.truth = rounded(ratio())
	if math.abs(ratio() - (xp :: number) / (xpNext :: number)) > 0.001 then
		table.insert(fails, "did not end on the true ratio " .. out.truth)
	end
	out.fails = fails
	out.done = true
	return out
end

-- One panel through a whole visit: what it did, and what it ended as.
local function uiVisit(name: string): { [string]: any }
	local motion = Theme.Motion
	local before = UIKit.MotionDebug().started
	local staggers = UIKit.MotionDebug().staggersStarted
	MetaUI.Open(name)
	task.wait(motion.Stagger.TotalSeconds * UIKit.MotionDebug().slow + uiSeconds(motion.PanelOpen))
	local open = uiFacts(name)
	MetaUI.Close()
	task.wait(uiSeconds(motion.PanelLeave))
	local closed = uiFacts(name)
	return {
		tweens = UIKit.MotionDebug().started - before,
		staggers = UIKit.MotionDebug().staggersStarted - staggers,
		open = open,
		closed = closed,
	}
end

local function runC100(): { [string]: any }
	local fails: { string } = {}
	local out: { [string]: any } = { normal = {}, reduced = {} }
	local hudGui = player.PlayerGui:FindFirstChild("HubHud") :: Instance
	local play = hudGui:FindFirstChild("PlayButton") :: GuiObject
	local keys = {
		"visible",
		"leaving",
		"scale",
		"x",
		"y",
		"z",
		"scrim",
		"scrimT",
		"scrimActive",
		"menu",
		"touch",
		"open",
		"dead",
	}
	local names = { "LockerPanel", "ShopPanel", "IndexPanel" }
	for _, name in names do
		out.normal[name] = uiVisit(name)
	end
	local beat = UIKit.LiftDebug(play)
	out.beatNormal = beat and beat.beat
	UIKit._SetReduced(true)
	task.wait(0.1)
	for _, name in names do
		local normal, reduced = out.normal[name], uiVisit(name)
		out.reduced[name] = reduced
		if reduced.tweens ~= 0 then
			table.insert(
				fails,
				string.format("%s: %d tweens under reduced motion", name, reduced.tweens)
			)
		end
		if reduced.staggers ~= 0 then
			table.insert(fails, name .. ": a stagger under reduced motion")
		end
		for _, side in { "open", "closed" } do
			for _, key in keys do
				if normal[side][key] ~= reduced[side][key] then
					table.insert(
						fails,
						string.format(
							"%s %s %s: %s vs %s",
							name,
							side,
							key,
							tostring(normal[side][key]),
							tostring(reduced[side][key])
						)
					)
				end
			end
		end
	end
	beat = UIKit.LiftDebug(play)
	out.beatReduced = beat and beat.beat
	out.playScale = beat and rounded(beat.scale)
	if out.beatReduced or out.playScale ~= 1 then
		table.insert(fails, "PLAY pulses under reduced motion")
	end
	-- A badge: no bounce.
	local indexButton = hudGui:FindFirstChild("IndexButton", true) :: Instance
	local badge = indexButton:FindFirstChild("Badge") :: GuiObject
	local was = player:GetAttribute("Badge_Index")
	player:SetAttribute("Badge_Index", (if type(was) == "number" then was else 0) + 3)
	task.wait()
	out.badgeScale = rounded(uiScaleOf(badge))
	if out.badgeScale ~= 1 then
		table.insert(fails, "a badge bounced under reduced motion")
	end
	player:SetAttribute("Badge_Index", was)
	-- A banner lands at once, on its place.
	local moments = player.PlayerGui:FindFirstChild("Moments") :: Instance
	local noticeFrame = moments:FindFirstChild("Notice") :: GuiObject
	local rest = tostring(noticeFrame.Position)
	untilTrue(function()
		return not noticeFrame.Visible and MetaUI._Test().Queue() == 0
	end, 8)
	MetaUI._Test().ShowFor("Notice", 0.2, function() end)
	task.wait()
	out.bannerAt = tostring(noticeFrame.Position)
	if out.bannerAt ~= rest or not noticeFrame.Visible then
		table.insert(fails, "a banner slid under reduced motion: " .. out.bannerAt)
	end
	task.wait(0.4)
	UIKit._SetReduced(false)
	task.wait(0.2)
	out.fails = fails
	out.done = true
	return out
end

local function uiCounts(): { [string]: any }
	local debug = UIKit.MotionDebug()
	local icons = Icon3D.Debug()
	return {
		gui = #player.PlayerGui:GetDescendants(),
		instances = game:GetService("Stats").InstanceCount,
		tweens = debug.tweens,
		hovering = debug.hovering,
		watching = debug.watching,
		binds = debug.binds,
		lifts = debug.lifts,
		dead = debug.dead,
		staggers = debug.staggers,
		ghosts = debug.ghosts,
		spins = debug.spins,
		icons = icons.live,
		looping = icons.looping,
		sounds = #game:GetService("SoundService"):GetChildren(),
	}
end

local function runC101(): { [string]: any }
	local fails: { string } = {}
	local out: { [string]: any } = {}
	local motion = Theme.Motion
	local api = MetaUI._Test()
	local rest = uiSeconds(motion.PanelOpen) + uiSeconds(motion.PanelLeave)
	-- Once round first, so what is built only on first use is not counted.
	local function cycle(index: number)
		MetaUI.Open(MENU_PANELS[index % #MENU_PANELS + 1])
		task.wait(0.03)
		if MENU_PANELS[index % #MENU_PANELS + 1] == "LockerPanel" then
			api.LockerTab("Title")
			task.wait(0.02)
			api.LockerTab("Head")
		end
		api.Refresh()
		MetaUI.Close()
		task.wait(0.02)
	end
	for index = 1, #MENU_PANELS do
		cycle(index)
	end
	task.wait(rest + 1)
	out.before = uiCounts()
	for index = 1, UI_LEAK_CYCLES do
		cycle(index)
	end
	task.wait(rest + 1)
	out.after = uiCounts()
	for key, value in out.before do
		local after = out.after[key]
		if type(value) == "number" and key ~= "instances" and after ~= value then
			table.insert(fails, string.format("%s %d -> %d", key, value, after))
		elseif type(value) == "boolean" and after ~= value then
			table.insert(fails, string.format("%s %s -> %s", key, tostring(value), tostring(after)))
		end
	end
	if out.after.tweens ~= 1 then
		table.insert(
			fails,
			"tweens running in the idle hub: " .. out.after.tweens .. ", PLAY's one expected"
		)
	end
	if out.after.watching then
		table.insert(fails, "a hover watch left on")
	end
	out.fails = fails
	out.done = true
	return out
end

-- Frame times in the idle hub, PLAY's pulse on and off.
local function runC101Idle(): { [string]: any }
	local stats = game:GetService("Stats")
	local function statOf(name: string): number
		local ok, value = pcall(function()
			return (stats :: any)[name]
		end)
		return if ok and type(value) == "number" then value else 0
	end
	local function sample(seconds: number): { [string]: number }
		local started = os.clock()
		local frames, heart, render, frame = 0, 0, 0, 0
		while os.clock() - started < seconds do
			RunService.RenderStepped:Wait()
			frames += 1
			heart += statOf("HeartbeatTime")
			render += statOf("RenderCPUFrameTime")
			frame += statOf("FrameTime")
		end
		return {
			frames = frames,
			fps = rounded(frames / seconds),
			heartbeat = rounded(heart / frames),
			renderCpu = rounded(render / frames),
			frameTime = rounded(frame / frames),
		}
	end
	local out: { [string]: any } = {}
	out.on = sample(UI_IDLE_SECONDS)
	out.running = UIKit.MotionDebug().tweens
	-- The real way to no pulse: the HUD re-asks for it on every attribute, and reduced motion answers no.
	UIKit._SetReduced(true)
	task.wait(0.3)
	out.off = sample(UI_IDLE_SECONDS)
	out.runningOff = UIKit.MotionDebug().tweens
	UIKit._SetReduced(false)
	out.fails = {}
	if out.running ~= 1 then
		table.insert(out.fails, "tweens running with the pulse on: " .. out.running)
	end
	if out.runningOff ~= 0 then
		table.insert(out.fails, "tweens running with the pulse off: " .. out.runningOff)
	end
	out.done = true
	return out
end

-- ─── C102, C103: a press on the tab already chosen, a scroll in the underline's slide ───────

local TAB_STRIPS = { "locker", "chip", "index", "train", "shop" }
local TAB_ROW_DELAY = 0.2 -- past a press, for its deferred signals
local STRIP_CANVAS = 1000 -- px: the Locker's tabs all fit, so a check gives them room to scroll
local LINE_SLACK = 1 -- px
local tabRows: { { [string]: any } } = {}
local tabWatch: { RBXScriptConnection } = {}
local ghostsMade = 0
local lineRows: { [string]: { [string]: any } } = {}

local function tabRow(kind: string)
	table.insert(tabRows, {
		kind = kind,
		staggers = UIKit.MotionDebug().staggersStarted,
		ghosts = ghostsMade,
		plays = Sfx.PlayCount("UiTab"),
	})
end

local function tabStop()
	for _, connection in tabWatch do
		connection:Disconnect()
	end
	table.clear(tabWatch)
end

-- Every press that plays UiTab gets a row of what it did. Ghosts count as they are made, because they live a tenth of a second.
local function tabStart()
	tabStop()
	table.clear(tabRows)
	ghostsMade = 0
	local seen = Sfx.PlayCount("UiTab")
	table.insert(
		tabWatch,
		player.PlayerGui.DescendantAdded:Connect(function(inst: Instance)
			if inst.Name == "TabGhost" or inst.Name == "PageGhost" then
				ghostsMade += 1
			end
		end)
	)
	table.insert(
		tabWatch,
		RunService.Heartbeat:Connect(function()
			local now = Sfx.PlayCount("UiTab")
			if now ~= seen then
				seen = now
				task.delay(TAB_ROW_DELAY, tabRow, "press")
			end
		end)
	)
end

-- Each strip's rows: a base, then a press on the chosen tab, on another, and back.
local function tabResult(): { [string]: any }
	tabStop()
	local fails: { string } = {}
	local at = 1
	for _, strip in TAB_STRIPS do
		local base, same, other, back =
			tabRows[at], tabRows[at + 1], tabRows[at + 2], tabRows[at + 3]
		at += 4
		local function want(ok: boolean, text: string)
			if not ok then
				table.insert(fails, strip .. ": " .. text)
			end
		end
		if not base or not same or not other or not back or base.kind ~= "base" then
			want(false, "rows missing")
		else
			want(same.staggers == base.staggers, "the same tab popped the list")
			want(same.ghosts == base.ghosts, "the same tab faded the list")
			want(same.plays == base.plays + 1, "the same tab played no UiTab")
			want(other.staggers == same.staggers + 1, "another tab did not pop the list")
			want(other.ghosts == same.ghosts + 1, "another tab did not fade the list")
			want(other.plays == same.plays + 1, "another tab played no UiTab")
			want(back.staggers == other.staggers + 1, "going back did not pop the list")
		end
	end
	return { rows = tabRows, fails = fails, done = true }
end

local function lockerStrip(): ScrollingFrame
	return hubPanel("LockerPanel"):FindFirstChild("Tabs", true) :: ScrollingFrame
end

-- How far the underline is from where it belongs on a Locker tab, and how far the strip has scrolled.
local function lineRow(label: string, tabName: string): { [string]: any }
	local tokens = Theme.Motion.Tab
	local panel = hubPanel("LockerPanel")
	local rail = panel:FindFirstChild("TabRail_Tabs", true) :: Instance
	local line = rail:FindFirstChild("Underline") :: GuiObject
	local tab = panel:FindFirstChild(tabName, true) :: GuiObject
	local row = {
		x = rounded(
			line.AbsolutePosition.X
				+ line.AbsoluteSize.X / 2
				- tab.AbsolutePosition.X
				- tab.AbsoluteSize.X / 2
		),
		y = rounded(
			line.AbsolutePosition.Y
				- tab.AbsolutePosition.Y
				- tab.AbsoluteSize.Y
				+ tokens.LineHeight
				+ tokens.LineInset
		),
		canvas = rounded(lockerStrip().CanvasPosition.Y),
	}
	lineRows[label] = row
	return row
end

local function lineResult(): { [string]: any }
	local fails: { string } = {}
	local pressed, scrolled, ended = lineRows.pressed, lineRows.scrolled, lineRows.ended
	if not pressed or not scrolled or not ended then
		table.insert(fails, "rows missing")
	else
		if math.abs(pressed.x) <= LINE_SLACK and math.abs(pressed.y) <= LINE_SLACK then
			table.insert(
				fails,
				"the line was not sliding when the scroll came, so this proves nothing"
			)
		end
		if scrolled.canvas == pressed.canvas then
			table.insert(fails, "the strip did not scroll, so this proves nothing")
		end
		if math.abs(ended.x) > LINE_SLACK or math.abs(ended.y) > LINE_SLACK then
			table.insert(
				fails,
				string.format("the line ended %.2f,%.2f off its tab", ended.x, ended.y)
			)
		end
	end
	return { rows = lineRows, fails = fails, done = true }
end

local function run(id: unknown, a: any?, b: any?): string
	local out: { [string]: any }
	if id == "C63Hub" then
		out = runHub()
	elseif id == "C63Inside" then
		out = runInside()
	elseif id == "C63Duels" then
		out = runDuels()
	elseif id == "C63Cap" then
		out = runCap()
	elseif id == "Press" then
		out = { pressed = pressPrompt() }
	elseif id == "Enter" then
		out = {
			pressed = pressPrompt(),
			entered = untilTrue(function()
				return mode() == TRAINING.ModeId
			end, ENTER_WAIT),
			mode = mode(),
		}
	elseif id == "Leave" then
		fire("Queue_Request", "LeaveMatch")
		out = {
			left = untilTrue(function()
				return mode() == nil
			end, ENTER_WAIT),
		}
	elseif id == "Fire" then
		fire(a :: string, table.unpack(b or {}))
		out = {}
	elseif id == "Camera" then
		out = cameraRow(a)
	elseif id == "Look" then
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.new(camera.CFrame.Position)
			* CFrame.fromOrientation(math.rad(b or 0), math.rad(a or 0), 0)
		task.wait(0.2)
		out = cameraRow()
	elseif id == "Turn" then
		turnCamera(a or 0, b or 0.3)
		out = cameraRow()
	elseif id == "Project" then
		out = project(a)
	elseif id == "Placed" then
		out = { placed = placed, bridging = Interact.IsBridging(), selected = Hotbar.GetSelected() }
	elseif id == "Slot" then
		Hotbar.Select(a)
		out = {}
	elseif id == "VMOffset" then
		local rows = Config.Anim.Polish.ViewModel.ItemOffset :: any
		for key, value in a do
			rows[key] = Vector3.new(value[1], value[2], value[3])
		end
		ViewModel.DebugRebuild()
		task.wait(0.1)
		out = itemNumbers()
	elseif id == "VM" then
		-- Rows of Config.Anim.Polish.ViewModel, then the item built from them.
		retune(Config.Anim.Polish.ViewModel, a)
		ViewModel.DebugRebuild()
		task.wait(0.1)
		out = itemNumbers()
	elseif id == "Pose" then
		ViewModel.DebugPose(a, b)
		task.wait(0.15)
		out = itemNumbers()
	elseif id == "Item" then
		out = itemNumbers()
	elseif id == "C75Watch" then
		table.clear(cameraRows)
		if not cameraWatch then
			cameraWatch = player:GetAttributeChangedSignal("Mode"):Connect(function()
				local now = mode()
				task.delay(CAMERA_SETTLE, function()
					if mode() == now then
						table.insert(cameraRows, cameraRow(if now then "match" else "hub"))
					end
				end)
			end)
		end
		table.insert(cameraRows, cameraRow("start"))
		out = {}
	elseif id == "C75Mark" then
		table.insert(cameraRows, cameraRow(a))
		out = {}
	elseif id == "C75Client" then
		out = { rows = cameraRows, death = deathRow }
	elseif id == "C75DeathWatch" then
		deathRow = {}
		local row = deathRow
		local first = player.Character
		task.spawn(function()
			untilTrue(function()
				local humanoid = first and first:FindFirstChildOfClass("Humanoid")
				return humanoid == nil or humanoid.Health <= 0
			end, 10)
			task.wait(0.2)
			row.dead = cameraRow("dead")
			untilTrue(function()
				return player.Character ~= nil and player.Character ~= first
			end, 10)
			row.handBack = untilTrue(function()
				return ViewModel.Debug().shown
			end, 5)
			task.wait(0.3)
			row.back = cameraRow("back")
		end)
		out = {}
	elseif id == "LetGo" then
		MatchCamera._LetGo(a == true)
		out = {}
	elseif id == "C82Zoom" then
		-- Chooses a hub zoom: the limits move the engine's target, then the hub's limits come back.
		local low, high = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
		player.CameraMinZoomDistance = a
		player.CameraMaxZoomDistance = a
		task.wait(ZOOM_PUSH_SECONDS)
		player.CameraMinZoomDistance = low
		player.CameraMaxZoomDistance = high
		task.wait(CAMERA_SETTLE)
		out = {}
	elseif id == "C83Plan" then
		task.spawn(runMenuPlan)
		out = {}
	elseif id == "C83Done" then
		out = { done = menuDone, rows = #menuRows }
	elseif id == "C83Mark" then
		out = menuRow(a, b or 0.1, { closed = panelUp() == nil })
	elseif id == "C83Client" then
		out = { rows = menuRows, moments = momentButtons(), revealBefore = revealBefore }
	elseif id == "C83Stand" then
		local anchor = stationAnchor(MENU_STATIONS[a])
		if anchor then
			standAtPrompt(anchor)
		end
		out = {}
	elseif id == "C83Close" then
		-- Where a real click closes the open panel, for the mouse tool.
		local name = panelUp()
		local panels = player.PlayerGui:FindFirstChild("HubPanels")
		local panel = name and panels and panels:FindFirstChild(name)
		local close = panel and panel:FindFirstChild("CloseButton", true)
		out = { panel = name }
		if close and close:IsA("GuiObject") then
			out.toolX, out.toolY = guiButtonCentre(close)
		end
	elseif id == "C83Reveal" then
		out = startReveal(a == true)
	elseif id == "C83RevealAfter" then
		-- a label; closes what a click did not.
		local api = Rewards._TestApi()
		local row = menuRow(a, 0.1, { closed = api.Current() == nil })
		api.Close()
		out = row
	elseif id == "MenuMouseOff" then
		-- A control: the button stays where it is and stops being a Modal button.
		local gui = player.PlayerGui:FindFirstChild("MenuMouse")
		local button = gui and gui:FindFirstChild("Button")
		if button and button:IsA("GuiButton") then
			button.Modal = a ~= true
		end
		out = {}
	elseif id == "OldShowRule" then
		ViewModel._OldShowRule(a == true)
		out = {}
	elseif id == "C84Client" then
		out = chestCube()
	elseif id == "ChestIconOff" then
		-- A control: the panel's row goes back to its atlas cell.
		local host = chestIconHost()
		if host and host:IsA("ImageLabel") then
			Icon3D.Release(host)
		end
		out = {}
	elseif id == "SwingWatch" then
		watchSwing(a or 1)
		out = {}
	elseif id == "SwingClient" then
		out = { rows = swingRows }
	elseif id == "C82Flip" then
		-- A hub visit this short, seen on this client: a new match right after the last one, to the camera.
		local now = mode()
		player:SetAttribute("Mode", nil)
		if a then
			task.wait(a)
		else
			RunService.RenderStepped:Wait()
		end
		player:SetAttribute("Mode", now)
		out = {}
	elseif id == "C82Mark" then
		out = cameraRow(a)
		out.asked = b
		table.insert(zoomRows, table.clone(out))
	elseif id == "C82Clear" then
		table.clear(zoomRows)
		out = {}
	elseif id == "C82Client" then
		out = { rows = zoomRows }
	elseif id == "OldHubRead" then
		MatchCamera._OldHubRead(a == true)
		out = {}
	elseif id == "Input" then
		-- A control: rows of Config.Input, read live by the hold.
		local rows = Config.Input :: any
		for key, value in a do
			rows[key] = value
		end
		out = {}
	elseif id == "C77TurnOnPress" then
		-- The tool's mouse does not turn the camera, so the next press turns it here: what a drag does to the view.
		local connection: RBXScriptConnection? = nil
		connection = UserInputService.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				if connection then
					connection:Disconnect()
				end
				-- Deferred, so Interact has read the view at the press first.
				task.defer(function()
					local camera = workspace.CurrentCamera
					camera.CFrame = CFrame.new(camera.CFrame.Position)
						* CFrame.Angles(0, math.rad(a or 0), 0)
						* camera.CFrame.Rotation
				end)
			end
		end)
		out = {}
	elseif id == "C76Plan" then
		holdRow = {}
		task.spawn(runHoldPlan, holdRow)
		out = {}
	elseif id == "C76Client" then
		out = holdRow
	elseif id == "C77Client" or id == "C78Client" or id == "C79Client" then
		out = { rows = cameraRows }
	elseif id == "ClearRows" then
		table.clear(cameraRows)
		out = {}
	elseif id == "C81Client" then
		out = runSwordNumbers()
	elseif id == "C81Bow" then
		out = runBowNumbers()
	elseif id == "BowRow" then
		out = bowRow(a)
	elseif id == "BowClear" then
		table.clear(bowRowsSeen)
		out = {}
	elseif id == "BowOldSilent" then
		Interact._OldSilentEnd(a == true)
		out = {}
	elseif id == "BowFocusLost" then
		Interact._TestFocusLost()
		out = {}
	elseif id == "BowStuckMax" then
		Config.Combat.Bow.ArrowStuckMax = a
		out = {}
	elseif id == "BowWatch" then
		watchFlights(a)
		out = {}
	elseif id == "Bow3rd" then
		MatchCamera.SetThirdPerson(a == true)
		out = {}
	elseif id == "BowOldClick" then
		Interact._OldClickPath(a == true)
		out = {}
	elseif id == "BowKeepFov" then
		ViewModel._KeepFov(a == true)
		out = {}
	elseif
		id == "C87Client"
		or id == "C88Client"
		or id == "C90Client"
		or id == "C92Client"
		or id == "C93Client"
	then
		out = { rows = bowRowsSeen }
	elseif id == "C89Client" or id == "C89bClient" then
		local panel = runStats()
		out = { flight = ArrowFlight.Debug(), lastStats = panel.lastStats, seen = flightsSeen }
	elseif id == "OldRollPath" then
		Rewards._TestApi().OldRollPath(a == true)
		out = {}
	elseif id == "C86Clear" then
		table.clear(rollRows)
		out = {}
	elseif id == "C86Freeze" then
		-- Open was pressed, as MetaUI does just before it fires the remote.
		WalletDisplay.Freeze()
		out = rollRow(a)
	elseif id == "C86Mark" then
		out = rollRow(a)
	elseif id == "C86Close" then
		Rewards._TestApi().Close()
		out = {}
	elseif id == "C86Watch" then
		watchBanner(a)
		out = {}
	elseif id == "C86Client" then
		out = { rows = rollRows, titles = bannerTitles }
	elseif id == "C72Watch" then
		watchNotices()
		limitSeen = false
		local deadline = os.clock() + LIMIT_WATCH_SECONDS
		task.spawn(function()
			while os.clock() < deadline and not limitSeen do
				limitSeen = feedShows(TRAINING.Copy.BlockLimit)
				task.wait(WAIT_STEP)
			end
		end)
		out = {}
	elseif id == "C72Client" then
		local count = 0
		for _, text in notices do
			if text == TRAINING.Copy.BlockLimit then
				count += 1
			end
		end
		out = { count = count, seen = limitSeen }
	elseif id == "C73Client" then
		local _, selected = Hotbar.GetState()
		out = { selected = Hotbar.GetSelected(), index = selected }
	elseif id == "C74Early" or id == "C74Late" or id == "C74Left" then
		out = runFailedEntry()
	elseif id == "C69Client" then
		out = { attributes = attributes(), hotbar = hotbarCount(), panel = panelApi.Debug() }
		out.panel.actions = nil
		out.camera = #workspace.CurrentCamera:GetChildren()
	elseif id == "C70Panel" then
		out = runPanel()
	elseif id == "C70Clips" then
		out = runClips()
	elseif id == "C70Sounds" then
		out = runSounds()
	elseif id == "C68Client" then
		out = runStats()
		out.actions = nil
	elseif id == "Hud" or id == "C70Hud" then
		out = hud()
		out.attributes = attributes()
	elseif id == "Open" then
		panelApi._SetOpen(a == true)
		out = {}
	elseif id == "Tab" then
		panelApi._Tab(a)
		out = {}
	elseif id == "PressPanel" then
		out = { pressed = panelApi._Press(a) }
	elseif id == "Panel" then
		out = panelApi.Debug()
		out.actions = nil
	elseif id == "UiSlow" then
		UIKit._SetSlowdown(a or 1)
		out = {}
	elseif id == "UiReduced" then
		UIKit._SetReduced(a == true)
		out = {}
	elseif id == "UiTouch" then
		UIKit._SetTouch(a == true)
		out = {}
	elseif id == "UiBreak" then
		UIKit._Break(a, b == true)
		out = {}
	elseif id == "UiRefreshStaggers" then
		MetaUI._Test().RefreshStaggers(a == true)
		out = {}
	elseif id == "UiSettle" then
		UIKit._Settle()
		out = {}
	elseif id == "UiDebug" then
		out = UIKit.MotionDebug()
	elseif id == "UiOpen" then
		MetaUI.Open(a)
		out = {}
	elseif id == "UiClose" then
		MetaUI.Close()
		out = {}
	elseif id == "UiRefresh" then
		MetaUI._Test().Refresh()
		out = {}
	elseif id == "UiLockerTab" then
		MetaUI._Test().LockerTab(a)
		out = {}
	elseif id == "UiIndexTab" then
		MetaUI._Test().IndexTab(a)
		out = {}
	elseif id == "UiNotice" then
		MetaUI._Test().ShowFor("Notice", b or 3, function(m: Instance)
			(m:FindFirstChild("Text") :: TextLabel).Text = a
		end)
		out = {}
	elseif id == "UiToast" then
		MetaUI._Test().ShowFor("RewardToast", b or 3, function() end)
		out = {}
	elseif id == "UiFacts" then
		out = uiFacts(a)
	elseif id == "UiWhere" then
		-- Where the mouse tool finds something, by name under the panels or the HUD: { gui, name }.
		local root = player.PlayerGui:FindFirstChild(a)
		local gui = root and root:FindFirstChild(b, true)
		out = {}
		if gui and gui:IsA("GuiObject") then
			out.toolX, out.toolY = guiButtonCentre(gui)
			out.size = tostring(gui.AbsoluteSize)
		end
	elseif id == "UiHudOpeners" then
		-- Each opener's place, and the open panel's X, for the mouse tool.
		out = { openers = {} }
		local hudGui = player.PlayerGui:FindFirstChild("HubHud") :: Instance
		for name, path in HUD_OPENERS do
			local node: Instance? = hudGui
			for part in string.gmatch(path, "[^%.]+") do
				node = node and node:FindFirstChild(part)
			end
			if node and node:IsA("GuiObject") then
				local x, y = guiButtonCentre(node)
				out.openers[name] = { x, y }
			end
		end
	elseif id == "UiFirstCard" then
		local card = firstCard(a)
		out = {}
		if card then
			out.name = card.Name
			out.toolX, out.toolY = guiButtonCentre(card)
		end
	elseif id == "UiRows" then
		table.clear(uiRows)
		out = {}
	elseif id == "UiRow" then
		out = uiHoverRow(a, b)
	elseif id == "UiGapTicks" then
		-- Two hovers' ways in with no time between, the mouse on the card: one tick.
		local card = firstCard(a)
		uiHoverRow("gapBefore", nil)
		if card then
			task.wait(Theme.Motion.Hover.TickGapSeconds + 0.02)
			UIKit._EnterHover(card)
			UIKit._EnterHover(card)
		end
		out = uiHoverRow("gap", nil)
	elseif id == "C94LogStart" then
		uiStartLog()
		out = {}
	elseif id == "C94Clicks" then
		out = uiClicksResult()
	elseif id == "C94Client" then
		out = runC94()
	elseif id == "C94Menus" then
		out = runC94Menus()
	elseif id == "UiShopOpen" then
		out = { opened = uiShopOpen() }
	elseif id == "UiShopClose" then
		ItemShop._Close()
		out = {}
	elseif id == "UiShopCost" then
		-- The first cost button in the open shop, for the mouse tool.
		local shop = player.PlayerGui:FindFirstChild("ItemShop") :: Instance
		local cell = shop:FindFirstChild("Grid", true)
		local button = cell and cell:FindFirstChild("CostButton", true)
		out = { open = ItemShop.IsOpen() }
		if button and button:IsA("GuiObject") then
			out.toolX, out.toolY = guiButtonCentre(button)
		end
	elseif id == "C95Client" then
		-- What the leave looked like from here, as the mouse tool clicked: rows with UiRow.
		out = { dead = UIKit.MotionDebug().dead, phases = UIKit.MotionDebug().phases }
	elseif id == "C96Client" then
		out = uiHoverResult()
	elseif id == "C97Client" then
		out = runC97()
	elseif id == "C98Client" then
		out = runC98()
	elseif id == "C98Feed" then
		out = uiFeedResult(a)
	elseif id == "UiFeedRest" then
		local gui = player.PlayerGui:FindFirstChild("MatchHud") :: Instance
		out = { rest = tostring((gui:FindFirstChild("KillFeed") :: GuiObject).Position) }
	elseif id == "C99Client" then
		out = runC99()
	elseif id == "C100Client" then
		out = runC100()
	elseif id == "C101Client" then
		out = runC101()
	elseif id == "C101Idle" then
		out = runC101Idle()
	elseif id == "UiTabAt" then
		-- A tab by name in a hub panel, or in a gui of its own (ItemShop, TrainingHud).
		local root = uiPanels():FindFirstChild(a) or player.PlayerGui:FindFirstChild(a)
		local gui = root and root:FindFirstChild(b, true)
		out = {}
		if gui and gui:IsA("GuiObject") then
			out.toolX, out.toolY = guiButtonCentre(gui)
		end
	elseif id == "C102Start" then
		tabStart()
		out = {}
	elseif id == "C102Base" then
		tabRow("base")
		out = {}
	elseif id == "C102Client" then
		out = tabResult()
	elseif id == "UiStrip" then
		local strip = lockerStrip()
		if a == true then
			strip.AutomaticCanvasSize = Enum.AutomaticSize.None
			strip.CanvasSize = UDim2.fromOffset(0, STRIP_CANVAS)
			strip.CanvasPosition = Vector2.new(0, b)
		else
			strip.CanvasPosition = Vector2.zero
			strip.CanvasSize = UDim2.new()
			strip.AutomaticCanvasSize = Enum.AutomaticSize.Y
		end
		out = {}
	elseif id == "C103Row" then
		out = lineRow(a, b)
	elseif id == "C103Client" then
		out = lineResult()
	elseif id == "Render" then
		-- RenderStepped reads 0 when Studio is covered, and nothing draws.
		local steps = 0
		local connection = RunService.RenderStepped:Connect(function()
			steps += 1
		end)
		task.wait(0.5)
		connection:Disconnect()
		out = { steps = steps, viewport = tostring(workspace.CurrentCamera.ViewportSize) }
	else
		out = { error = "unknown probe" }
	end
	out.id = id
	return HttpService:JSONEncode(out)
end

function TrainingProbe.Init(api: any)
	assert(Config.IsStudio, "TrainingProbe runs in Studio only")
	panelApi = api
	watchPlaced()
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return TrainingProbe
