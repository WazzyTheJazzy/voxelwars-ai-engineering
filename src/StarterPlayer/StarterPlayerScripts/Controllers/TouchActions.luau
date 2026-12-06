--!strict
--[[
	TouchActions (client)
	=====================
	The mouse's two buttons for a thumb (Release 1 "Controls"): two buttons in MatchHud, on any device with a touch
	screen (UserInputService.TouchEnabled: phones and tablets), in a match or in Training only.

	  Action   the left mouse button: a tap swings or hits, a hold breaks the block under the crosshair, and with the
	           bow in hand a hold draws and letting go shoots.
	  Use      the right mouse button: a hold keeps placing the held block (crouched, Interact's bridge assist may
	           place beside the block he stands on), a tap eats the held food.

	Both go through Interact's own handlers (Interact.TouchPrimary and TouchSecondary), so the remotes, the server's
	checks and every client rule are the mouse's: this module sends nothing itself. While the buttons show, a touch aims
	from the middle of the view (Interact.SetTouchAim), where the crosshair is. A finger that slides off its button
	still holds it until it lifts; a lifted or cancelled touch, a lost window focus and hiding all let go. A lost focus
	and hiding go through Interact.TouchCancel first, so a drawn bow is cancelled there, never shot.

	The icons follow the held item: its own icon when its Kind is one the button uses (Config.Input.Touch), else the
	button's own; the Use button is dimmed while nothing in hand can be used. Hidden in the hub, with a menu open
	(ClientMain reports it: SetModal), in the chest cutscene (CutsceneHidden) and while GuiService.TouchControlsEnabled
	is off (MetaUI's panels and the cutscene turn it off). A device with no touch screen builds nothing, so its HUD is
	unchanged. Places: Theme.Touch rows (tablets), and Theme.Phone.MatchHud's TouchActions rows while UIKit.IsPhone().

	Studio: UIKit._SetTouch(true) forces the buttons on a PC. A BindableFunction Run under this script reaches the live
	modules for a check, as the probes do:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.TouchActions.Run:Invoke("State")
	  "SetTouch", on         UIKit._SetTouch(on)
	  "Press", name, down    what a finger on that button does ("Action" or "Use"); refused while the buttons are hidden
	  "SetBridge", on        Interact._SetBridge(on): the bridge assist's control
	  "OldBodyIn", on        Interact._OldBodyIn(on): the body check's control (the drawn body, as before)
	  "BodyIn", cell         Interact._TestBodyIn(cell) as bodyIn: is his body (as the server has it) in that cell
	  "Step"                 Interact._TestStep(): one frame of its update, for a Studio that draws no frames
	  "Crouch", on           Stance._TestCrouch(on): as though the crouch key were held (true) or let go
	  "State"                the buttons, Interact.DebugTouch(), Interact.DebugBridge() and Stance.Debug(), as JSON

	API: Init(interact, hotbar), SetModal(open), Build(parent) -> Frame (safe in an Edit chunk: the mobile check builds
	it), Debug().
]]

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Theme = require(Shared:WaitForChild("Theme"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local TOUCH = Config.Input.Touch
local LOOK = Theme.Touch
local HIDDEN_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode" -- set in a match and in Training, nil in the hub (MatchHud reads the same)
local HUD_NAME = "MatchHud"
local FRAME_NAME = "TouchActions"
local FALLBACK_NAME = "TouchActionsHud"
local ACTION = "Action"
local USE = "Use"

type Row = {
	Name: string,
	Button: TextButton,
	Icon: ImageLabel,
	Label: TextLabel,
	Scale: UIScale,
	Down: boolean,
	Input: InputObject?,
	Watch: RBXScriptConnection?,
}

local TouchActions = {}

local initialized = false
local interactApi: any = nil
local hotbarApi: any = nil
local host: ScreenGui? = nil
local frame: Frame? = nil
local rows: { [string]: Row } = {}
local modalOpen = false
local forced = false
local shown = false

-- One button with its icon and label, at its Theme.Touch row.
local function makeButton(parent: Instance, name: string): Row
	local place = (LOOK :: any)[name]
	local button = Instance.new("TextButton")
	button.Name = name
	button.Active = true
	button.AutoButtonColor = false
	button.Selectable = false
	button.Text = ""
	button.BackgroundColor3 = LOOK.Color
	button.BackgroundTransparency = LOOK.BackgroundTransparency
	button.BorderSizePixel = 0
	button.AnchorPoint = place.AnchorPoint
	button.Position = place.Position
	button.Size = place.Size
	local corner = Instance.new("UICorner")
	corner.CornerRadius = LOOK.Corner
	corner.Parent = button
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = LOOK.StrokeColor
	stroke.Thickness = LOOK.StrokeThickness
	stroke.Parent = button
	local scale = Instance.new("UIScale")
	scale.Name = "PressScale"
	scale.Parent = button
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Active = false
	icon.BackgroundTransparency = 1
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = LOOK.IconPosition
	icon.Size = LOOK.IconSize
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = button
	local label = UIKit.ThickText(button, {
		Name = "Label",
		SizeTier = LOOK.LabelTier,
		Text = "",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = LOOK.LabelPosition,
		Size = LOOK.LabelSize,
	})
	button.Parent = parent
	return {
		Name = name,
		Button = button,
		Icon = icon,
		Label = label,
		Scale = scale,
		Down = false,
		Input = nil,
		Watch = nil,
	}
end

-- The frame and both buttons under `parent`. Touches no player and connects nothing.
local function build(parent: Instance): (Frame, { [string]: Row })
	local holder = Instance.new("Frame")
	holder.Name = FRAME_NAME
	holder.Active = false
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	local built: { [string]: Row } = {}
	for _, name in { ACTION, USE } do
		built[name] = makeButton(holder, name)
	end
	holder.Parent = parent
	return holder, built
end

-- Icons and labels for the item in hand (nil: an empty hand).
local function paint(built: { [string]: Row }, itemId: string?)
	local item = if itemId then (Items :: any)[itemId] else nil
	local kind: string? = if item then item.Kind else nil
	local action, use = built[ACTION], built[USE]
	local ownAction = kind ~= nil and TOUCH.ActionKinds[kind] == true
	UIKit.SetIcon(action.Icon, if ownAction and itemId then "Item_" .. itemId else TOUCH.ActionIcon)
	local actionLabel = if kind then TOUCH.ActionLabels[kind] else nil
	UIKit.SetText(action.Label, actionLabel or TOUCH.ActionLabel)
	local usable = kind ~= nil and TOUCH.UseKinds[kind] == true
	UIKit.SetIcon(use.Icon, if usable and itemId then "Item_" .. itemId else TOUCH.UseIcon)
	UIKit.SetText(use.Label, if usable and kind then TOUCH.UseLabels[kind] else TOUCH.UseLabel)
	local fade = if usable then 0 else LOOK.DimTransparency
	use.Icon.ImageTransparency = fade
	use.Label.TextTransparency = fade
	local outline = use.Label:FindFirstChild("TextOutline")
	if outline and outline:IsA("UIStroke") then
		outline.Transparency = fade
	end
end

-- The buttons as a tablet sees them at rest, under `parent`: what the mobile check measures. Safe in Edit.
function TouchActions.Build(parent: Instance): Frame
	local holder, built = build(parent)
	paint(built, nil)
	return holder
end

local function send(row: Row, down: boolean)
	if not interactApi then
		return
	end
	if row.Name == ACTION then
		interactApi.TouchPrimary(down)
	else
		interactApi.TouchSecondary(down)
	end
end

local function release(row: Row)
	if row.Watch then
		row.Watch:Disconnect()
		row.Watch = nil
	end
	row.Input = nil
	if not row.Down then
		return
	end
	row.Down = false
	row.Scale.Scale = 1
	row.Button.BackgroundColor3 = LOOK.Color
	send(row, false)
end

local function releaseAll()
	if interactApi then
		interactApi.TouchCancel() -- hidden or out of focus: a held draw is cancelled, never shot
	end
	for _, row in rows do
		release(row) -- Interact already let go, so this only resets the button's look
	end
end

-- A finger (or, with touch forced in Studio, the mouse) went down on the button. `input` is nil from a check.
local function press(row: Row, input: InputObject?): boolean
	if not shown or row.Down then
		return false
	end
	row.Down = true
	row.Input = input
	row.Scale.Scale = LOOK.PressedScale
	row.Button.BackgroundColor3 = LOOK.PressedColor
	if input then
		row.Watch = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			local state = input.UserInputState
			if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
				release(row)
			end
		end)
	end
	send(row, true)
	return true
end

local function onInputEnded(input: InputObject)
	for _, row in rows do
		local held = row.Input
		if
			row.Down
			and held
			and (
				held == input
				or (
					held.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseButton1
				)
			)
		then
			release(row)
		end
	end
end

local function refreshIcons()
	if next(rows) and hotbarApi then
		paint(rows, hotbarApi.GetSelected())
	end
end

local function shouldShow(): boolean
	return (UserInputService.TouchEnabled or forced)
		and player:GetAttribute(MODE_ATTRIBUTE) ~= nil
		and not modalOpen
		and player:GetAttribute(HIDDEN_ATTRIBUTE) ~= true
		and GuiService.TouchControlsEnabled
end

-- MatchHud, or with no MatchHud (the legacy HUD) a gui of our own.
local function hostGui(): ScreenGui
	local existing = host
	if existing and existing.Parent then
		return existing
	end
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = playerGui:FindFirstChild(HUD_NAME)
	if hud and hud:IsA("ScreenGui") then
		host = hud
		return hud
	end
	local own = Instance.new("ScreenGui")
	own.Name = FALLBACK_NAME
	own.ResetOnSpawn = false
	own.DisplayOrder = TOUCH.FallbackDisplayOrder
	own.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	own.Parent = playerGui
	host = own
	UIKit.WatchPhone(function(on: boolean)
		if on then
			UIKit.ApplyPhoneRows(own, Theme.Phone.MatchHud)
		else
			UIKit.RestorePhoneRows(own)
		end
	end)
	return own
end

local function ensureBuilt(): Frame
	local existing = frame
	if existing and existing.Parent then
		return existing
	end
	local gui = hostGui()
	local holder, built = build(gui)
	frame, rows = holder, built
	for _, row in built do
		row.Button.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
				press(row, input)
			end
		end)
	end
	if gui.Name == HUD_NAME and UIKit.PhoneApplied(gui) then
		-- MatchHud took its phone rows before these buttons existed: give them theirs. Rows already set are skipped.
		UIKit.ApplyPhoneRows(gui, Theme.Phone.MatchHud)
	end
	refreshIcons()
	return holder
end

local function apply()
	if not initialized then
		return
	end
	local show = shouldShow()
	shown = show
	if show then
		ensureBuilt().Visible = true
		refreshIcons()
	else
		releaseAll()
		if frame then
			frame.Visible = false
		end
	end
	interactApi.SetTouchAim(show)
end

-- A menu opened (true) or closed. ClientMain knows them all.
function TouchActions.SetModal(open: boolean)
	modalOpen = open
	apply()
end

function TouchActions.Debug(): { [string]: any }
	local out: { [string]: any } = {
		shown = shown,
		built = frame ~= nil,
		visible = frame ~= nil and (frame :: Frame).Visible,
		forced = forced,
		touchEnabled = UserInputService.TouchEnabled,
		modal = modalOpen,
		mode = player:GetAttribute(MODE_ATTRIBUTE),
		touchControls = GuiService.TouchControlsEnabled,
		phone = UIKit.IsPhone(),
		host = if host then host:GetFullName() else nil,
	}
	for name, row in rows do
		local p, s = row.Button.AbsolutePosition, row.Button.AbsoluteSize
		out[name] = {
			down = row.Down,
			icon = row.Icon:GetAttribute("IconKey"),
			label = row.Label.Text,
			dim = row.Icon.ImageTransparency,
			box = string.format("%d,%d %dx%d", p.X, p.Y, s.X, s.Y),
		}
	end
	if interactApi then
		out.interact = interactApi.DebugTouch()
		out.bridge = interactApi.DebugBridge()
	end
	if Theme.Polish.Enabled then
		out.stance = require(script.Parent:WaitForChild("Stance") :: any).Debug()
	end
	return out
end

local function run(command: unknown, a: unknown, b: unknown): string
	local out: { [string]: any } = { ok = true }
	if command == "SetTouch" then
		UIKit._SetTouch(a == true)
	elseif command == "Press" then
		local row = if type(a) == "string" then rows[a] else nil
		if not row then
			out.ok, out.error = false, "no such button (or not built)"
		elseif b == true then
			out.pressed = press(row, nil)
		else
			release(row)
		end
	elseif command == "SetBridge" then
		interactApi._SetBridge(a == true)
	elseif command == "OldBodyIn" then
		interactApi._OldBodyIn(a == true)
	elseif command == "BodyIn" then
		if typeof(a) == "Vector3" then
			out.bodyIn = interactApi._TestBodyIn(a)
		else
			out.ok, out.error = false, "a cell (Vector3) is needed"
		end
	elseif command == "Step" then
		interactApi._TestStep()
	elseif command == "Crouch" then
		if Theme.Polish.Enabled then
			require(script.Parent:WaitForChild("Stance") :: any)._TestCrouch(a == true)
		else
			out.ok, out.error = false, "no Stance: Theme.Polish is off"
		end
	elseif command ~= "State" then
		out.ok, out.error = false, "unknown command"
	end
	out.state = TouchActions.Debug()
	return HttpService:JSONEncode(out)
end

function TouchActions.Init(interact: any, hotbar: any)
	if initialized then
		return
	end
	interactApi, hotbarApi = interact, hotbar
	local playerGui = player:WaitForChild("PlayerGui")
	playerGui:WaitForChild(HUD_NAME, Config.Meta.UI.BindWaitSeconds)
	initialized = true
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(apply)
	player:GetAttributeChangedSignal(HIDDEN_ATTRIBUTE):Connect(apply)
	GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(apply)
	pcall(function()
		UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(apply)
	end)
	UserInputService.InputEnded:Connect(onInputEnded)
	UserInputService.WindowFocusReleased:Connect(releaseAll)
	hotbar.Changed:Connect(refreshIcons)
	UIKit.WatchTouchForced(function(on: boolean)
		forced = on and RunService:IsStudio()
		apply()
	end)
	if RunService:IsStudio() and not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
	apply()
end

return TouchActions
