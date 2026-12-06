--!strict
--[[
	MatchCamera (client)
	====================
	Forced first person in a match (ui/CONTRACT-polish.md). Required only with Theme.Polish.Enabled. It is the one
	writer of player.CameraMode, the zoom limits, MouseIconEnabled and the crosshair while it runs. Display only:
	nothing here reaches the server.

	  Hub    Mode is nil: Classic, at the zoom the player had before the match.
	  First  in a match: LockFirstPerson, through death and respawn. The arrow is hidden and the crosshair shown while
	         the player is alive with no menu open.
	  Third  Training's view button, or Studio's clip viewer: Classic, with the zoom held still so the wheel only
	         changes the hotbar. The mouse is free.
	  Over   the match has ended and Mode is still set: Classic, so the player sees their own end clip and can click.

	A menu is ClientMain's to report (SetModal): its Modal button frees the mouse, and this brings the arrow back.
	Indoors (the town's rooms, InteriorFade's to report with SetIndoor) the hub's most zoom is IndoorMaxZoom and the
	hub's zoom is not read; on leaving, the hub's limits come back with the zoom chosen outside pushed back, as after a
	match. A Mode change ends indoors.

	API: Init(), SetModal(open), SetThirdPerson(on), IsThirdPerson(), ViewClip(on), SetIndoor(on), Debug(), _LetGo(on),
	_OldHubRead(on).
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))

local player = Players.LocalPlayer
local CAMERA = Config.Anim.Polish.MatchCamera
local CROSS = CAMERA.Crosshair
local END_TITLES = Config.Meta.MatchHud.EndTitles
local TRAINING_MODE = Config.Training.ModeId
local CHARACTER_WAIT_SECONDS = 5

type View = "Hub" | "First" | "Third" | "Over"

local MatchCamera = {}

local view: View = "Hub"
local thirdPerson = false -- Training's button, for this session
local clipView = false -- Studio's clip viewer
local matchOver = false
local modal = false
local indoor = false -- in a town room, in the hub only
local alive = false
local hubMin, hubMax = 0.5, 128
local hubZoom: number = CAMERA.DefaultHubZoom
local zoomToken = 0
local crosshair: ScreenGui? = nil
local lifeConnection: RBXScriptConnection? = nil
local initialized = false
local letGo = false -- a check's control: as though this module forced nothing
local settledAt = 0 -- before this, a restored zoom may not have arrived
local lastRead = -1 -- the distance at the last read, to tell a camera at rest from one on its way
local oldHubRead = false -- a check's control: the camera's distance as the hub is left, whatever stands behind it

-- The limits move one at a time, and Min may not pass Max on the way.
local function setLimits(low: number, high: number)
	if low > player.CameraMaxZoomDistance then
		player.CameraMaxZoomDistance = high
		player.CameraMinZoomDistance = low
	else
		player.CameraMinZoomDistance = low
		player.CameraMaxZoomDistance = high
	end
end

-- Whether something stands where the engine's camera would stop. The rule is its own (PlayerModule's Popper): a part
-- counts if it is collidable, not a truss, and under a quarter transparent; no player's character counts. This looks a
-- little past the camera, because a pulled-in camera sits just in front of what stopped it.
local function somethingBehind(focus: Vector3, offset: Vector3): boolean
	local ignore: { Instance } = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	params.RespectCanCollide = true
	local reach = offset.Unit * (offset.Magnitude + CAMERA.PopSlack)
	for _ = 1, CAMERA.PopPartsPassed do
		params.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(focus, reach, params)
		if not hit then
			return false
		end
		local part = hit.Instance
		local clear = 1 - (1 - part.Transparency) * (1 - part.LocalTransparencyModifier)
		if clear < CAMERA.PopMaxClear and not part:IsA("TrussPart") then
			return true
		end
		table.insert(ignore, part)
	end
	return true
end

-- The zoom the player has chosen, read all the while they are in the hub. Near something the engine has pulled the
-- camera in, and a restored zoom takes a moment to arrive. Either way the distance is not their choice, so the last
-- good reading stands, and it is only moments old.
local function readHubZoom()
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType ~= Enum.CameraType.Custom or os.clock() < settledAt then
		return
	end
	local focus = camera.Focus.Position
	local offset = camera.CFrame.Position - focus
	local zoom = offset.Magnitude
	local still = math.abs(zoom - lastRead) <= CAMERA.ZoomStillStuds
	lastRead = zoom
	if still and zoom > 0 and not somethingBehind(focus, offset) then
		hubZoom = math.clamp(zoom, hubMin, hubMax)
	end
end

local function readHubZoomOldWay()
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Custom then
		local zoom = (camera.CFrame.Position - camera.Focus.Position).Magnitude
		hubZoom = math.clamp(zoom, hubMin, hubMax)
	end
end

-- Classic keeps the old zoom until a limit moves it, so Min pushes it out, and the hub's limits come back after.
local function backToHub()
	zoomToken += 1
	local mine = zoomToken
	settledAt = os.clock() + CAMERA.ZoomSettleSeconds
	player.CameraMode = Enum.CameraMode.Classic
	setLimits(hubZoom, hubZoom)
	task.spawn(function()
		for _ = 1, CAMERA.ZoomPushFrames do
			task.wait()
		end
		if zoomToken == mine then
			setLimits(hubMin, hubMax)
		end
	end)
end

local function refreshMouse()
	local aiming = view == "First" and alive and not modal
	UserInputService.MouseIconEnabled = not aiming
	if crosshair then
		crosshair.Enabled = aiming
	end
end

local function wanted(): View
	local mode = player:GetAttribute("Mode")
	if mode == nil or letGo then
		return "Hub"
	elseif matchOver then
		return "Over"
	elseif mode == TRAINING_MODE and (thirdPerson or clipView) then
		return "Third"
	end
	return "First"
end

local function apply()
	local now = wanted()
	if now ~= view then
		if view == "Hub" and oldHubRead then
			readHubZoomOldWay()
		end
		view = now
		if now == "First" then
			zoomToken += 1
			setLimits(hubMin, hubMax)
			player.CameraMode = Enum.CameraMode.LockFirstPerson
		elseif now == "Hub" then
			backToHub()
		else
			zoomToken += 1
			player.CameraMode = Enum.CameraMode.Classic
			setLimits(CAMERA.ThirdPersonZoom, CAMERA.ThirdPersonZoom)
		end
	end
	refreshMouse()
end

local function bindCharacter(character: Model)
	if lifeConnection then
		lifeConnection:Disconnect()
		lifeConnection = nil
	end
	alive = false
	refreshMouse()
	local humanoid = character:WaitForChild("Humanoid", CHARACTER_WAIT_SECONDS)
	if humanoid and humanoid:IsA("Humanoid") and player.Character == character then
		alive = humanoid.Health > 0
		lifeConnection = humanoid.Died:Connect(function()
			alive = false
			refreshMouse()
		end)
		refreshMouse()
	end
end

local function buildCrosshair()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Crosshair"
	gui.DisplayOrder = CROSS.DisplayOrder
	gui.Enabled = false
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	for _, size in
		{
			Vector2.new(CROSS.Length, CROSS.Thickness),
			Vector2.new(CROSS.Thickness, CROSS.Length),
		}
	do
		local bar = Instance.new("Frame")
		bar.Name = "Bar"
		bar.Active = false
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.BackgroundColor3 = CROSS.Color
		bar.BorderSizePixel = 0
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = UDim2.fromOffset(size.X, size.Y)
		local edge = Instance.new("UIStroke")
		edge.Color = CROSS.EdgeColor
		edge.Thickness = CROSS.EdgeThickness
		edge.Parent = bar
		bar.Parent = gui
	end
	gui.Parent = player:WaitForChild("PlayerGui")
	crosshair = gui
end

-- A menu opened or closed. ClientMain knows them all.
function MatchCamera.SetModal(open: boolean)
	modal = open
	refreshMouse()
end

-- Training's view button. It lasts for this session, and only does anything in Training.
function MatchCamera.SetThirdPerson(on: boolean)
	thirdPerson = on
	apply()
end

function MatchCamera.IsThirdPerson(): boolean
	return thirdPerson
end

-- InteriorFade's report: the player's root is in a town room. Only the hub has rooms, so anywhere else this is
-- ignored. In, the most zoom is IndoorMaxZoom (never above the hub's own); out, the hub's limits come back.
function MatchCamera.SetIndoor(on: boolean)
	local want = on and view == "Hub"
	if want == indoor then
		return
	end
	indoor = want
	if view ~= "Hub" then
		return
	end
	if indoor then
		zoomToken += 1 -- a push still on its way would put the hub's limits back
		local most = math.min(hubMax, CAMERA.IndoorMaxZoom)
		setLimits(math.min(hubMin, most), most)
	else
		backToHub()
	end
end

-- Studio's clip viewer: third person while a clip is on, whatever the button says.
function MatchCamera.ViewClip(on: boolean)
	clipView = on
	apply()
end

-- A check's control: on, nothing is forced until it goes off again.
function MatchCamera._LetGo(on: boolean)
	letGo = on
	apply()
end

-- A check's control: on, the hub's zoom is read the way that lost it to a wall. Studio only.
function MatchCamera._OldHubRead(on: boolean)
	oldHubRead = on and Config.IsStudio
end

-- What a check can read.
function MatchCamera.Debug(): { [string]: any }
	local camera = workspace.CurrentCamera
	local offset = if camera then camera.CFrame.Position - camera.Focus.Position else Vector3.zero
	local bar = if crosshair then crosshair:FindFirstChild("Bar") else nil
	local inset = GuiService:GetGuiInset()
	local centre = if bar and bar:IsA("GuiObject")
		then bar.AbsolutePosition
			+ bar.AbsoluteSize / 2
			+ inset -- in the mouse's and the camera's viewport pixels
		else Vector2.zero
	return {
		view = view,
		thirdPerson = thirdPerson,
		clipView = clipView,
		matchOver = matchOver,
		modal = modal,
		indoor = indoor,
		alive = alive,
		cameraMode = player.CameraMode.Name,
		min = player.CameraMinZoomDistance,
		max = player.CameraMaxZoomDistance,
		hubZoom = hubZoom,
		zoom = if camera then offset.Magnitude else -1,
		behind = offset.Magnitude > 0 and somethingBehind(camera.Focus.Position, offset),
		mouseIcon = UserInputService.MouseIconEnabled,
		mouseBehavior = UserInputService.MouseBehavior.Name,
		crosshair = crosshair ~= nil and crosshair.Enabled,
		crosshairX = centre.X,
		crosshairY = centre.Y,
	}
end

function MatchCamera.Init()
	if initialized then
		return
	end
	initialized = true
	hubMin, hubMax = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
	buildCrosshair()
	player:GetAttributeChangedSignal("Mode"):Connect(function()
		if player:GetAttribute("Mode") == nil then
			matchOver = false
			clipView = false
		end
		indoor = false -- a match or Training starts outside any room, and so does the hub after one
		apply()
	end)
	Net.Get("Hud_Title").OnClientEvent:Connect(function(text: unknown)
		if
			type(text) == "string"
			and END_TITLES[text] ~= nil
			and player:GetAttribute("Mode") ~= nil
		then
			matchOver = true
			apply()
		end
	end)
	player.CharacterAdded:Connect(bindCharacter)
	if player.Character then
		task.spawn(bindCharacter, player.Character)
	end
	apply()
	task.spawn(function()
		while true do
			task.wait(CAMERA.ZoomSampleSeconds)
			if view == "Hub" and not oldHubRead and not indoor then
				readHubZoom()
			end
		end
	end)
end

return MatchCamera
