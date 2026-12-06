--!strict
-- StealView [cycle 18, M5c2]: the steal layer's client half on an open-sea server (UI Brief, "M5c2 splash
-- and chase UI"). Visual and input only; the server decides every splash, shield and chase.
-- - Dark gate: it waits for game.Loaded and returns before any wait, connection, bind or GUI write unless
--   ReplicatedStorage.ServerMode is "OpenSea" (fixed at boot by Main). Until the first valid Steal_State, and
--   after a malformed one, everything stays hidden (fail closed).
-- - Steal_State (server -> this client only): shieldUntil (0 = none), protected, voyages left, chase uid.
-- - SplashButton and key F: fires Crew_Splash with no payload, at most once per Splash.CooldownSeconds, and
--   plays a client-only water burst. ReadyRing is a cosmetic "in range and facing" cue.
-- - ShieldBadge: Protected (voyages left) and the raid shield (a draining bar, no digits).
-- - ChaseMarker: adorned to the chased chest's Base (Chest tag, Uid attribute) while it is carried.
-- - Hint: while you are Protected, a shown StealPrompt's ObjectText reads Content.StealHints.EndsProtection
--   on this client only (a local write never replicates).
-- Nothing here moves, damages or pushes any avatar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OPEN_SEA_MODE = "OpenSea"
local SERVER_MODE_ATTRIBUTE = "ServerMode"

-- 1. The dark gate.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
if ReplicatedStorage:GetAttribute(SERVER_MODE_ATTRIBUTE) ~= OPEN_SEA_MODE then
	return
end

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local function waitFor(parent: Instance, name: string, className: string): Instance
	local child = parent:WaitForChild(name)
	assert(child:IsA(className), "StealView: " .. child:GetFullName() .. " is not a " .. className)
	return child
end

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {
	Crew_Splash = waitFor(remotesFolder, "Crew_Splash", "RemoteEvent") :: RemoteEvent,
	Steal_State = waitFor(remotesFolder, "Steal_State", "RemoteEvent") :: RemoteEvent,
}
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))

local CHEST_TAG = "Chest"
local UID_ATTRIBUTE = "Uid"
local HOLDER_ATTRIBUTE = "Holder"
local HOLDER_CARRIED = "carried"
local STEAL_PROMPT_NAME = "StealPrompt"
local AT_HELM_ATTRIBUTE = "AtHelm"
local AT_CANNON_ATTRIBUTE = "AtCannon"
local SPLASH_ACTION = "HoldFastSplash"
local SPLASH_KEY = Enum.KeyCode.F -- the cannon's Fire key; the button never shows at a cannon
local FX_ATTACHMENT_NAME = "StealSplashFx"
local BURST_NAME = "Burst"
local SPLASH_COLOR = Color3.fromRGB(120, 200, 255) -- water blue: no glow, no reward look
local BURST_SPREAD_DEG = 45
local BLOCKING_GUI_NAMES = { "ShipwrightGui", "CrewGui", "VoyageCurtain" }
local MIN_FLAT = 0.001 -- studs: a flat vector shorter than this has no direction (StealRules' rule)
local NO_HINT = ""
local CARRY_INVERSE = Balance.Cargo.CarryOffset:Inverse() -- a carried chest sits at root x CarryOffset

type View = { shieldUntil: number, protected: boolean, left: number, chase: number }

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local shipHud = waitFor(playerGui, "ShipHud", "ScreenGui") :: ScreenGui
local splashButton = waitFor(shipHud, "SplashButton", "TextButton") :: TextButton
local cooldownFill = waitFor(splashButton, "CooldownFill", "Frame") :: Frame
local keyLabel = waitFor(splashButton, "KeyLabel", "TextLabel") :: TextLabel
local readyRing = waitFor(splashButton, "ReadyRing", "Frame") :: Frame
local shieldBadge = waitFor(shipHud, "ShieldBadge", "Frame") :: Frame
local badgeCount = waitFor(shieldBadge, "CountLabel", "TextLabel") :: TextLabel
local shieldFill = waitFor(shieldBadge, "ShieldFill", "Frame") :: Frame
local chaseMarker = waitFor(playerGui, "ChaseMarker", "BillboardGui") :: BillboardGui
chaseMarker.MaxDistance = Balance.Splash.ChaseMarkerMaxStuds

local _view: View? = nil -- the last valid Steal_State; nil = fail closed
local _readyAt = 0 -- os.clock() before which a press does nothing (the local cooldown)
local _bound = false
local _shownSteal: { [ProximityPrompt]: boolean } = {}
local _chaseBase: BasePart? = nil
local _fx: Attachment? = nil
local _accumulator = 0

local function isWhole(value: unknown): boolean
	return typeof(value) == "number"
		and value == value
		and value >= 0
		and value < math.huge
		and value % 1 == 0
end

local function humanoidOf(): Humanoid?
	local character = localPlayer.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function rootOf(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function blockedByPanel(): boolean
	for _, name in BLOCKING_GUI_NAMES do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") and gui.Enabled then
			return true
		end
	end
	return false
end

-- A cosmetic mirror of StealRules.splashMiss's range and cone, measured to the carrier (the chest model's
-- pivot x CarryOffset^-1, the inverse of CargoService's PivotTo); the server decides.
local function lined(root: BasePart, chest: BasePart): boolean
	local model = chest.Parent
	local pivot = if model and model:IsA("Model") then model:GetPivot() else chest.CFrame
	local holder = (pivot * CARRY_INVERSE).Position
	local offset = Vector3.new(holder.X - root.Position.X, 0, holder.Z - root.Position.Z)
	local distance = offset.Magnitude
	if distance > Balance.Splash.Range then
		return false
	elseif distance < MIN_FLAT then
		return true
	end
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	return look.Magnitude >= MIN_FLAT
		and look.Unit:Dot(offset.Unit) >= math.cos(math.rad(Balance.Splash.ConeDeg / 2))
end

local function findChaseBase(uid: number): BasePart?
	local current = _chaseBase
	if
		current
		and current:IsDescendantOf(workspace)
		and current:GetAttribute(UID_ATTRIBUTE) == uid
	then
		return current
	end
	for _, tagged in CollectionService:GetTagged(CHEST_TAG) do
		if tagged:IsA("BasePart") and tagged:GetAttribute(UID_ATTRIBUTE) == uid then
			return tagged
		end
	end
	return nil -- not streamed in, or gone
end

local function burstEmitter(): ParticleEmitter
	local attachment = _fx
	if attachment == nil or attachment.Parent == nil then
		attachment = Instance.new("Attachment")
		attachment.Name = FX_ATTACHMENT_NAME
		attachment.Parent = workspace.Terrain
		_fx = attachment
	end
	local existing = (attachment :: Attachment):FindFirstChild(BURST_NAME)
	if existing and existing:IsA("ParticleEmitter") then
		return existing
	end
	local burst = Instance.new("ParticleEmitter")
	burst.Name = BURST_NAME
	burst.Enabled = false
	burst.Color = ColorSequence.new(SPLASH_COLOR)
	burst.Lifetime = NumberRange.new(Balance.Ui.EffectSeconds)
	burst.Speed = NumberRange.new(Balance.Ui.EffectSpeed)
	burst.SpreadAngle = Vector2.new(BURST_SPREAD_DEG, BURST_SPREAD_DEG)
	burst.Parent = attachment
	return burst
end

local function press()
	if not splashButton.Visible or os.clock() < _readyAt then
		return -- never during the local cooldown, so mashing never reaches the server
	end
	_readyAt = os.clock() + Balance.Splash.CooldownSeconds
	Remotes.Crew_Splash:FireServer()
	local root = rootOf()
	if root then
		local emitter = burstEmitter()
		local attachment = _fx
		if attachment then
			attachment.WorldPosition = root.Position
				+ root.CFrame.LookVector * (Balance.Splash.Range / 2)
		end
		emitter:Emit(Balance.Ui.SplashCount)
	end
end

local function onSplashAction(
	_name: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		press()
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end

local function refreshMarker()
	local view = _view
	local base = if view and view.chase ~= 0 then findChaseBase(view.chase) else nil
	if base and base:GetAttribute(HOLDER_ATTRIBUTE) ~= HOLDER_CARRIED then
		base = nil -- let go, stowed or banked: no longer chased
	end
	_chaseBase = base
	if chaseMarker.Adornee ~= base then
		chaseMarker.Adornee = base
	end
	local enabled = base ~= nil
	if chaseMarker.Enabled ~= enabled then
		chaseMarker.Enabled = enabled
	end
end

local function refreshSplash()
	local view = _view
	local humanoid = humanoidOf()
	local visible = view ~= nil
		and view.chase ~= 0
		and humanoid ~= nil
		and humanoid.Health > 0
		and humanoid.SeatPart == nil
		and localPlayer:GetAttribute(AT_HELM_ATTRIBUTE) ~= true
		and localPlayer:GetAttribute(AT_CANNON_ATTRIBUTE) ~= true
		and not blockedByPanel()
	if splashButton.Visible ~= visible then
		splashButton.Visible = visible
	end
	if visible ~= _bound then
		_bound = visible
		if visible then
			ContextActionService:BindAction(SPLASH_ACTION, onSplashAction, false, SPLASH_KEY)
		else
			ContextActionService:UnbindAction(SPLASH_ACTION)
		end
	end
	if not visible then
		return
	end
	local keyboard = UserInputService.KeyboardEnabled
	if keyLabel.Visible ~= keyboard then
		keyLabel.Visible = keyboard
	end
	local fill = math.clamp(1 - (_readyAt - os.clock()) / Balance.Splash.CooldownSeconds, 0, 1)
	cooldownFill.Size = UDim2.fromScale(1, fill)
	local root = rootOf()
	local base = _chaseBase
	local ready = fill >= 1 and root ~= nil and base ~= nil and lined(root, base)
	if readyRing.Visible ~= ready then
		readyRing.Visible = ready
	end
end

local function refreshBadge()
	local view = _view
	local shieldLeft = if view then view.shieldUntil - workspace:GetServerTimeNow() else 0
	local protected = view ~= nil and view.protected
	local shielded = shieldLeft > 0
	local visible = protected or shielded
	if shieldBadge.Visible ~= visible then
		shieldBadge.Visible = visible
	end
	if not visible then
		return
	end
	local count = if view and protected and view.left > 0 then tostring(view.left) else ""
	if badgeCount.Text ~= count then
		badgeCount.Text = count
	end
	if shieldFill.Visible ~= shielded then
		shieldFill.Visible = shielded
	end
	if shielded then
		local scale = math.clamp(shieldLeft / Balance.Steal.ShieldSeconds, 0, 1)
		shieldFill.Size = UDim2.fromScale(scale, shieldFill.Size.Y.Scale)
	end
end

local function refreshAll()
	refreshMarker() -- first: refreshSplash's ReadyRing reads _chaseBase
	refreshSplash()
	refreshBadge()
end

local function applyHint(prompt: ProximityPrompt)
	local view = _view
	local text = if view ~= nil and view.protected
		then Content.StealHints.EndsProtection
		else NO_HINT
	if prompt.ObjectText ~= text then
		prompt.ObjectText = text -- this client only; the server's ObjectText stays ""
	end
end

local function refreshHints()
	for prompt in _shownSteal do
		if prompt.Parent == nil then
			_shownSteal[prompt] = nil
		else
			applyHint(prompt)
		end
	end
end

local function onStealState(shieldUntil: unknown, protected: unknown, left: unknown, chase: unknown)
	if
		typeof(shieldUntil) == "number"
		and shieldUntil == shieldUntil
		and shieldUntil >= 0
		and shieldUntil < math.huge
		and typeof(protected) == "boolean"
		and isWhole(left)
		and isWhole(chase)
	then
		_view = {
			shieldUntil = shieldUntil,
			protected = protected,
			left = left :: number,
			chase = chase :: number,
		}
	else
		_view = nil -- malformed: everything off
	end
	refreshHints()
	refreshAll()
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Splash.ViewHz then
		return
	end
	_accumulator = 0
	refreshAll()
end

Remotes.Steal_State.OnClientEvent:Connect(onStealState)
ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
	if prompt.Name == STEAL_PROMPT_NAME then
		_shownSteal[prompt] = true
		applyHint(prompt)
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
	_shownSteal[prompt] = nil
end)
splashButton.Activated:Connect(press)
RunService.Heartbeat:Connect(onHeartbeat)
refreshAll()
