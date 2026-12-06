--!strict
--[[
	Stance (client)
	===============
	Sprint and crouch input (ui/CONTRACT-polish.md). Required only with Theme.Polish.Enabled.

	  Tap Left Ctrl     sprint, until movement stops for Stance.StopSeconds or crouch starts. Ctrl is not held,
	                    so Ctrl+S and Ctrl+W never reach Studio during a test.
	  Hold Left Shift   crouch.
	  Phones            two ContextActionService buttons; crouch toggles, since a held thumb cannot also steer. While
	                    UIKit.IsPhone() they take Stance.Phone's size and places, clear of the jump button.
	  Gamepad           stick clicks, the same way.

	It sends only a stance's name, and the latest one again until the character's Stance attribute agrees, so a
	send the server's limiter refused costs nothing. The server works out the speed. Everything resets on death,
	on a new character and in the chest cutscene.

	Edge guard, client only, while crouched and on the ground: walking input that would carry him over a drop
	deeper than Stance.EdgeDrop is removed, axis by axis, so he can still slide along the edge. It changes only
	the walking direction, after the engine's control script sets it each frame. Velocity is never touched, so
	jumps, knockback and being pushed all work as they do. If the rays find no floor where he stands, the guard
	stands aside: a floor they cannot see must never trap him. Letting go of Shift always frees him.

	While crouched this client's view drops by Stance.CrouchCameraDrop (Humanoid.CameraOffset, tweened, set at once with
	reduced motion) and comes back up standing, in the cutscene and on death. Local only: nothing is sent for it.

	Shift lock leaves Shift at run time, and the camera's gamepad zoom gives up the stick clicks: the engine's camera
	input is ordinary InputAction instances in its PlayerModule, and a binding's KeyCode can be changed.

	API: Init(), Current() -> stance, Debug(), _Filter(move, dt) -> what the guard leaves of `move`.

	Release 3 Wave 1 (scratchpad r3w1/contract.md 2.10), each only while Config.Gameplay.Enabled and its own Enabled:
	  Sprint     two presses of Gameplay.Sprint.DoubleTapKey (W) within DoubleTapSeconds start a sprint, as a tap of
	             SprintKey does. The engine's movement binding can mark W as processed, so a processed press is
	             refused only while a TextBox or the chat bar has focus: typing never sprints.
	  Knockback  StanceService.EndSprint ends a sprint after a landed sprint hit. The character's Stance attribute
	             turning Sprint into Walk while the last stance this client sent was Sprint ends the local sprint, so
	             sendLatest asks for nothing new; a Walk this client asked for is its own. It is read on the
	             attribute's change and again just before each send.
]]

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local STANCE = Config.Stance
local GAMEPLAY = Config.Gameplay -- read at each use, never copied (Release 3 Wave 1)
local RIG_TAG = Config.Character.Rig.Tag
local HIDDEN_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local DRAW_ATTRIBUTE = Config.Combat.Bow.DrawAttribute
local WALK = "Walk"
local SPRINT = "Sprint"
local CROUCH = "Crouch"
local SPRINT_ACTION = "Stance_Sprint"
local CROUCH_ACTION = "Stance_Crouch"
local GUARD_STEP = "Stance_EdgeGuard"
local CAMERA_CONTEXT = "CameraContext"
local MOUSE_LOCK_ACTION = "MouseLockSwitchAction"
local HINT_GUI = "StanceHint"
local HUMANOID_WAIT_SECONDS = 5
local GROUNDED_ONLY: { [Enum.HumanoidStateType]: boolean } = {
	[Enum.HumanoidStateType.Running] = true,
	[Enum.HumanoidStateType.RunningNoPhysics] = true,
	[Enum.HumanoidStateType.Landed] = true,
}
local PROBE_OFFSETS = {
	Vector3.zero,
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
}

local Stance = {}

local remote: RemoteEvent? = nil
local humanoid: Humanoid? = nil
local root: BasePart? = nil
local sprinting = false
local crouchHeld = false -- the key
local crouchToggled = false -- a phone button or a stick click
local movedAt = 0
local sentAt = 0
local filterAt = 0
local guardRemoved = 0 -- frames the guard took some input away, for the checks
local muted = false -- the checks drive the server's handler themselves, and a repeat would fight them
local edgeParams = RaycastParams.new()
edgeParams.FilterType = Enum.RaycastFilterType.Exclude
edgeParams.RespectCanCollide = true
local initialized = false
local phoneButtons = false -- the touch buttons take Stance.Phone's size and places
local buttonsKept: { [string]: { Position: UDim2, Size: UDim2 } } = {}
local buttonsToken = 0
local cameraHumanoid: Humanoid? = nil -- the humanoid the crouch's camera drop was last set on
local cameraGoal = 0
local cameraTween: Tween? = nil
local tapAt = -math.huge -- the last unpaired press of Gameplay.Sprint.DoubleTapKey
local lastSent: string? = nil -- the stance this character last asked the server for
local serverStance: string? = nil -- this character's Stance attribute as last read here
local stanceWatch: RBXScriptConnection? = nil -- that attribute's change, on the current character

local function hidden(): boolean
	return player:GetAttribute(HIDDEN_ATTRIBUTE) == true
end

local function alive(): boolean
	local h = humanoid
	return h ~= nil and h.Health > 0
end

function Stance.Current(): string
	if not alive() or hidden() then
		return WALK
	elseif crouchHeld or crouchToggled then
		return CROUCH
	elseif sprinting then
		return SPRINT
	end
	return WALK
end

-- On a phone the two touch buttons sit clear of the jump button (Stance.Phone); off it they go back to the size and
-- place the engine gave them. GetButton is nil until the engine has made a button, so a missing one is asked for again
-- on later frames. A PC has no touch buttons: there this finds none and stops after RetryFrames.
local function placeButtons()
	buttonsToken += 1
	local token = buttonsToken
	local layout = STANCE.Phone
	local function place(): boolean
		local done = true
		for action, position in
			{ [SPRINT_ACTION] = layout.SprintPosition, [CROUCH_ACTION] = layout.CrouchPosition }
		do
			local button = ContextActionService:GetButton(action)
			if button and phoneButtons then
				if not buttonsKept[action] then
					buttonsKept[action] = { Position = button.Position, Size = button.Size }
				end
				button.Size = layout.ButtonSize
				ContextActionService:SetPosition(action, position)
			elseif button then
				local kept = buttonsKept[action]
				if kept then
					buttonsKept[action] = nil
					button.Size = kept.Size
					ContextActionService:SetPosition(action, kept.Position)
				end
			elseif phoneButtons then
				done = false
			end
		end
		return done
	end
	if place() then
		return
	end
	task.defer(function()
		for _ = 1, layout.RetryFrames do
			if token ~= buttonsToken or place() then
				return
			end
			task.wait()
		end
	end)
end

local function setPhoneButtons(on: boolean)
	phoneButtons = on
	placeButtons()
end

local function setCrouchTitle()
	ContextActionService:SetTitle(
		CROUCH_ACTION,
		if crouchToggled then STANCE.StandTitle else STANCE.CrouchTitle
	)
	if phoneButtons then
		placeButtons() -- a new title must not leave the button at the engine's size
	end
end

local function resetInput()
	sprinting = false
	crouchHeld = false
	if crouchToggled then
		crouchToggled = false
		setCrouchTitle()
	end
end

local function startSprint()
	if not (crouchHeld or crouchToggled) then
		sprinting = true
		movedAt = os.clock()
	end
end

-- What the server should hear: the latest stance, repeated until its attribute agrees.
local function sendLatest(now: number)
	local character = player.Character
	local link = remote
	if not character or not link or muted then
		return
	end
	local want = Stance.Current()
	local onServer = character:GetAttribute(STANCE.Attribute)
	if want == (if type(onServer) == "string" then onServer else WALK) then
		return
	end
	if now - sentAt >= STANCE.ResendSeconds then
		sentAt = now
		lastSent = want
		link:FireServer(want)
	end
end

-- The view's drop: down while crouched, back up otherwise. A new character starts at 0, and the tween moves to the goal
-- from wherever the view is.
local function updateCameraDrop()
	local h = humanoid
	if not h then
		return
	end
	local goal = if Stance.Current() == CROUCH then STANCE.CrouchCameraDrop else 0
	if h == cameraHumanoid and goal == cameraGoal then
		return
	end
	cameraHumanoid, cameraGoal = h, goal
	if cameraTween then
		cameraTween:Cancel()
		cameraTween = nil
	end
	local offset = Vector3.new(0, goal, 0)
	if UIKit.Reduced() then
		h.CameraOffset = offset
		return
	end
	local tween = TweenService:Create(
		h,
		TweenInfo.new(STANCE.CrouchCameraSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CameraOffset = offset }
	)
	cameraTween = tween
	tween:Play()
end

-- Gameplay.Knockback: the server turned Sprint into Walk while this client's last ask was Sprint. That is
-- StanceService.EndSprint after a landed sprint hit (or a draw or a death, which end the sprint here anyway), so the
-- local sprint ends with it. Read on every change, so the transition is seen whatever the frame order.
local function readServerStance(character: Model)
	local value = character:GetAttribute(STANCE.Attribute)
	local stance: string? = if type(value) == "string" then value else nil
	if
		GAMEPLAY.Enabled
		and GAMEPLAY.Knockback.Enabled
		and sprinting
		and lastSent == SPRINT
		and serverStance == SPRINT
		and stance == WALK
	then
		sprinting = false
	end
	serverStance = stance
end

local function onHeartbeat()
	local now = os.clock()
	local h = humanoid
	local character = player.Character
	if sprinting and character and character:GetAttribute(DRAW_ATTRIBUTE) == true then
		sprinting = false -- a drawn bow stops a sprint, and it takes a new tap afterwards
	end
	if sprinting and h then
		if h.MoveDirection.Magnitude > STANCE.MoveEpsilon then
			movedAt = now
		elseif now - movedAt >= STANCE.StopSeconds then
			sprinting = false
		end
	end
	if character and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled then
		readServerStance(character) -- before the send, so a Walk not yet signalled cannot be asked back to Sprint
	end
	sendLatest(now)
	updateCameraDrop()
end

-- ─── Edge guard ────────────────────────────────────────────────────────────

-- Floor within EdgeDrop of his feet, under any part of a small footprint around this point.
local function hasFloor(x: number, z: number, feetY: number): boolean
	local down = Vector3.new(0, -(STANCE.EdgeRayUp + STANCE.EdgeDrop), 0)
	for _, offset in PROBE_OFFSETS do
		local origin = Vector3.new(x, feetY + STANCE.EdgeRayUp, z) + offset * STANCE.EdgeProbeRadius
		if workspace:Raycast(origin, down, edgeParams) then
			return true
		end
	end
	return false
end

-- `move` with whatever would carry him off an edge removed. The world's blocks line up with its axes, so each
-- axis is tested on its own and he can slide along an edge.
function Stance._Filter(move: Vector3, dt: number): Vector3
	local r = root
	local h = humanoid
	local character = player.Character
	if not r or not h or not character then
		return move
	end
	local feetY = CharacterRig.FeetY(character)
	if not feetY then
		return move
	end
	local now = os.clock()
	if now >= filterAt then
		filterAt = now + STANCE.EdgeFilterSeconds
		edgeParams.FilterDescendantsInstances = CollectionService:GetTagged(RIG_TAG)
	end
	local x, z = r.Position.X, r.Position.Z
	if not hasFloor(x, z, feetY) then
		return move -- what he stands on is nothing these rays can see, so they have no say
	end
	local ahead = math.max(STANCE.EdgeLookMin, h.WalkSpeed * dt * STANCE.EdgeLookFrames)
	local stepX = if move.X > 0 then ahead elseif move.X < 0 then -ahead else 0
	local stepZ = if move.Z > 0 then ahead elseif move.Z < 0 then -ahead else 0
	local keepX = stepX == 0 or hasFloor(x + stepX, z, feetY)
	local keepZ = stepZ == 0 or hasFloor(x, z + stepZ, feetY)
	if
		keepX
		and keepZ
		and stepX ~= 0
		and stepZ ~= 0
		and not hasFloor(x + stepX, z + stepZ, feetY)
	then
		-- An outside corner: each axis alone is fine and together they leave. Keep the one he leans on more.
		if math.abs(move.X) >= math.abs(move.Z) then
			keepZ = false
		else
			keepX = false
		end
	end
	if keepX and keepZ then
		return move
	end
	return Vector3.new(if keepX then move.X else 0, 0, if keepZ then move.Z else 0)
end

local function onGuardStep(dt: number)
	local h = humanoid
	local r = root
	if not h or not r or Stance.Current() ~= CROUCH or r.Anchored then
		return
	end
	if h.FloorMaterial == Enum.Material.Air or not GROUNDED_ONLY[h:GetState()] then
		return
	end
	local move = h.MoveDirection
	if move.Magnitude <= STANCE.MoveEpsilon then
		return
	end
	local kept = Stance._Filter(move, dt)
	if kept ~= move then
		guardRemoved += 1
		h:Move(kept, false)
	end
end

-- ─── Input ─────────────────────────────────────────────────────────────────

-- A TextBox (a game box, or the chat bar's own) has the keyboard.
local function typing(): boolean
	if UserInputService:GetFocusedTextBox() ~= nil then
		return true
	end
	local bar = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	if not bar then
		return false
	end
	local ok, focused = pcall(function(): boolean
		return (bar :: any).IsFocused == true
	end)
	return ok and focused
end

-- Gameplay.Sprint: a second press of DoubleTapKey within DoubleTapSeconds of the first starts a sprint.
local function onDoubleTapKey(input: InputObject, processed: boolean)
	local rows = GAMEPLAY.Sprint
	if not (GAMEPLAY.Enabled and GAMEPLAY.Sprint.Enabled) or rows.DoubleTapW ~= true then
		return
	end
	if
		input.KeyCode ~= rows.DoubleTapKey
		or hidden()
		or not alive()
		or (processed and typing())
	then
		return
	end
	local now = os.clock()
	if now - tapAt <= rows.DoubleTapSeconds then
		tapAt = -math.huge
		startSprint()
	else
		tapAt = now
	end
end

local function onInputBegan(input: InputObject, processed: boolean)
	onDoubleTapKey(input, processed)
	if processed or hidden() or not alive() then
		return
	end
	if input.KeyCode == STANCE.SprintKey then
		startSprint()
	elseif input.KeyCode == STANCE.CrouchKey then
		crouchHeld = true
		sprinting = false
	end
end

local function onInputEnded(input: InputObject)
	-- A release always counts, or typing into a box mid-crouch would leave him stuck crouched.
	if input.KeyCode == STANCE.CrouchKey then
		crouchHeld = false
	end
end

local function sprintAction(
	_action: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin and not hidden() and alive() then
		startSprint()
	end
	return Enum.ContextActionResult.Sink
end

local function crouchAction(
	_action: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin and not hidden() and alive() then
		crouchToggled = not crouchToggled
		if crouchToggled then
			sprinting = false
		end
		setCrouchTitle()
	end
	return Enum.ContextActionResult.Sink
end

local function bindActions()
	local priority = Enum.ContextActionPriority.High.Value
	ContextActionService:BindActionAtPriority(
		SPRINT_ACTION,
		sprintAction,
		true,
		priority,
		STANCE.GamepadSprint
	)
	ContextActionService:SetTitle(SPRINT_ACTION, STANCE.SprintTitle)
	ContextActionService:BindActionAtPriority(
		CROUCH_ACTION,
		crouchAction,
		true,
		priority,
		STANCE.GamepadCrouch
	)
	setCrouchTitle()
end

-- ─── Shift lock and the hint ───────────────────────────────────────────────

-- The engine's camera bindings, moved off the keys above. Only an engine with neither shape leaves Shift bound,
-- and that says so: a LocalScript may not turn DevEnableMouseLock off.
local function moveCameraKeys()
	local scripts = player:WaitForChild("PlayerScripts")
	local deadline = os.clock() + STANCE.CameraKeysWaitSeconds
	while os.clock() < deadline do
		local module = StarterPlayer:FindFirstChild("PlayerModule")
			or scripts:FindFirstChild("PlayerModule")
		local context = module and module:FindFirstChild(CAMERA_CONTEXT, true)
		if context and context:FindFirstChild(MOUSE_LOCK_ACTION) then
			for _, binding in context:GetDescendants() do
				if binding:IsA("InputBinding") then
					local key = binding.KeyCode
					if key == Enum.KeyCode.LeftShift then
						binding.KeyCode = STANCE.ShiftLockKey
					elseif
						key == Enum.KeyCode.RightShift
						or key == STANCE.GamepadSprint
						or key == STANCE.GamepadCrouch
					then
						binding.KeyCode = Enum.KeyCode.None
					end
				end
			end
			return
		end
		local bound = module and module:FindFirstChild("BoundKeys", true)
		if bound and bound:IsA("StringValue") then
			bound.Value = STANCE.ShiftLockKey.Name
			return
		end
		task.wait(STANCE.ResendSeconds)
	end
	warn("[Stance] shift lock is still on Shift: no camera bindings found")
end

-- A small line on PC, so a player can find both keys. A touch device has its two buttons instead.
local function buildHint()
	if not UserInputService.KeyboardEnabled or UserInputService.TouchEnabled then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = HINT_GUI
	gui.ResetOnSpawn = false
	gui.DisplayOrder = STANCE.HintDisplayOrder
	UIKit.ThickText(gui, {
		Name = "Keys",
		SizeTier = "Small",
		Text = STANCE.HintText,
		TextXAlignment = Enum.TextXAlignment.Left,
		AnchorPoint = Vector2.new(0, 1),
		Position = STANCE.HintPosition,
		Size = STANCE.HintSize,
	})
	gui.Enabled = not hidden()
	player:GetAttributeChangedSignal(HIDDEN_ATTRIBUTE):Connect(function()
		gui.Enabled = not hidden()
	end)
	gui.Parent = player:WaitForChild("PlayerGui")
end

-- ─── Character ─────────────────────────────────────────────────────────────

local function onCharacter(character: Model)
	resetInput()
	if stanceWatch then
		stanceWatch:Disconnect()
		stanceWatch = nil
	end
	lastSent = nil
	serverStance = nil
	if phoneButtons then
		placeButtons()
	end
	muted = false
	humanoid = nil
	root = nil
	local h = character:WaitForChild("Humanoid", HUMANOID_WAIT_SECONDS)
	local r = character:WaitForChild("HumanoidRootPart", HUMANOID_WAIT_SECONDS)
	if player.Character ~= character or not h or not h:IsA("Humanoid") then
		return
	end
	if not r or not r:IsA("BasePart") then
		return
	end
	humanoid = h
	root = r
	readServerStance(character)
	stanceWatch = character:GetAttributeChangedSignal(STANCE.Attribute):Connect(function()
		readServerStance(character)
	end)
	h.Died:Once(function()
		if humanoid == h then
			resetInput()
		end
	end)
end

-- As though the crouch key had gone down or up. Studio's checks only.
function Stance._TestCrouch(on: boolean)
	crouchHeld = on and RunService:IsStudio()
	if on then
		sprinting = false
	end
end

-- This client stops asking until its next character. Studio's checks only.
function Stance._TestMute()
	muted = RunService:IsStudio()
end

function Stance.Debug(): { [string]: any }
	local h = humanoid
	return {
		current = Stance.Current(),
		sprinting = sprinting,
		crouchHeld = crouchHeld,
		crouchToggled = crouchToggled,
		guardRemoved = guardRemoved,
		speed = if h then h.WalkSpeed else nil,
		cameraDrop = if h then h.CameraOffset.Y else nil,
		cameraGoal = cameraGoal,
		phoneButtons = phoneButtons,
		sprintButton = ContextActionService:GetButton(SPRINT_ACTION) ~= nil,
		crouchButton = ContextActionService:GetButton(CROUCH_ACTION) ~= nil,
	}
end

function Stance.Init()
	if initialized then
		return
	end
	initialized = true
	remote = Net.Get("Move_Stance")
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	player:GetAttributeChangedSignal(HIDDEN_ATTRIBUTE):Connect(function()
		if hidden() then
			resetInput()
		end
	end)
	UserInputService.InputBegan:Connect(onInputBegan)
	UserInputService.InputEnded:Connect(onInputEnded)
	UserInputService.WindowFocusReleased:Connect(function()
		crouchHeld = false -- the key's release goes to another window
	end)
	RunService.Heartbeat:Connect(onHeartbeat)
	-- Input + 1 is left free for the checks' walker, which stands where a held key would.
	RunService:BindToRenderStep(GUARD_STEP, Enum.RenderPriority.Input.Value + 2, onGuardStep)
	bindActions()
	UIKit.WatchPhone(setPhoneButtons)
	task.spawn(moveCameraKeys)
	task.spawn(buildHint)
end

return Stance
