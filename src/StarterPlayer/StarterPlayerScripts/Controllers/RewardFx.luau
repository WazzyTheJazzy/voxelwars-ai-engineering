--!strict
--[[
	RewardFx (client)
	=================
	Budgeted effects for reward moments. Display only, local to this client.
	  Pools    sprites come from a saved frame of ImageLabels, capped at Theme.Fx.MaxBurstSprites
	           (ReducedSprites on a low-end device); nothing is created during a burst
	  Flash    a one-second window holds it to Theme.Fx.MaxFlashesPerSecond; off under reduced motion
	  PostPulse  Bloom and ColorCorrection under workspace.CurrentCamera, never in Lighting, so the
	           server's lighting stack (LobbyService, harness C43) is untouched; it counts against
	           the same window and is off under reduced motion
	  Drive    an eased value over time, on Heartbeat, that ends itself and can be stopped
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Theme"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

export type Pool = { Frame: GuiObject?, Sprites: { ImageLabel }, Generation: number }

local FX = Theme.Fx
local rng = Random.new()

local RewardFx = {}

function RewardFx.IsReducedMotion(): boolean
	return UIKit.Reduced()
end

-- A player who chose a low graphics level. Automatic says nothing about the device, so it counts
-- as not low-end.
function RewardFx.IsLowEnd(): boolean
	local ok, level = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	if not ok or level == Enum.SavedQualitySetting.Automatic then
		return false
	end
	return level.Value <= FX.LowQualityLevel
end

function RewardFx.MaxSprites(): number
	return if RewardFx.IsLowEnd() then FX.ReducedSprites else FX.MaxBurstSprites
end

function RewardFx.CenterOf(gui: GuiObject): Vector2
	return gui.AbsolutePosition + gui.AbsoluteSize / 2
end

function RewardFx.ScaleOf(gui: GuiObject): UIScale
	local existing = gui:FindFirstChildOfClass("UIScale")
	if existing then
		return existing
	end
	local created = Instance.new("UIScale")
	created.Name = "FxScale"
	created.Parent = gui
	return created
end

-- Calls onAlpha with the eased progress of a Theme motion row's curve until seconds pass. Back
-- curves overshoot 1. Returns a stop function; stopping skips onDone.
function RewardFx.Drive(
	seconds: number,
	row: any,
	onAlpha: (number) -> (),
	onDone: (() -> ())?
): () -> ()
	local started = os.clock()
	local connection: RBXScriptConnection? = nil
	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	connection = RunService.Heartbeat:Connect(function()
		local progress = math.clamp((os.clock() - started) / seconds, 0, 1)
		local finished = progress >= 1
		if finished then
			stop() -- first, so a throwing callback cannot repeat for ever
		end
		onAlpha(TweenService:GetValue(progress, row.Style, row.Direction))
		if finished and onDone then
			onDone()
		end
	end)
	return stop
end

local flashTimes: { number } = {}

local function takeFlash(): boolean
	local now = os.clock()
	while flashTimes[1] and now - flashTimes[1] >= 1 do
		table.remove(flashTimes, 1)
	end
	if #flashTimes >= FX.MaxFlashesPerSecond then
		return false
	end
	table.insert(flashTimes, now)
	return true
end

-- Fades a frame's background out from a transparency. Returns whether it flashed.
function RewardFx.Flash(frame: Instance?, from: number, row: any): boolean
	if not frame or not frame:IsA("GuiObject") then
		return false
	end
	if RewardFx.IsReducedMotion() or not takeFlash() then
		return false
	end
	frame.BackgroundTransparency = from
	frame.Visible = true
	local tween = TweenService:Create(frame, row.Info, { BackgroundTransparency = 1 })
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			frame.Visible = false
		end
	end)
	tween:Play()
	return true
end

local bloom: BloomEffect? = nil
local grade: ColorCorrectionEffect? = nil
local pulseToken = 0

local function postEffects(camera: Camera): (BloomEffect, ColorCorrectionEffect)
	local tokens = FX.PostPulse
	local madeBloom = bloom
	if not madeBloom then
		madeBloom = Instance.new("BloomEffect")
		madeBloom.Name = "RewardBloom"
		madeBloom.Enabled = false
		madeBloom.Intensity = 0
		madeBloom.Size = tokens.BloomSize
		madeBloom.Threshold = tokens.BloomThreshold
		bloom = madeBloom
	end
	local madeGrade = grade
	if not madeGrade then
		madeGrade = Instance.new("ColorCorrectionEffect")
		madeGrade.Name = "RewardGrade"
		madeGrade.Enabled = false
		grade = madeGrade
	end
	madeBloom.Parent = camera
	madeGrade.Parent = camera
	return madeBloom :: BloomEffect, madeGrade :: ColorCorrectionEffect
end

-- A short rise and fall of bloom and brightness, which counts as a flash. A nil or zero peak does
-- nothing.
function RewardFx.PostPulse(peak: number?)
	local camera = workspace.CurrentCamera
	if not peak or peak <= 0 or not camera or RewardFx.IsReducedMotion() or not takeFlash() then
		return
	end
	local tokens = FX.PostPulse
	local currentBloom, currentGrade = postEffects(camera)
	pulseToken += 1
	local token = pulseToken
	currentBloom.Enabled = true
	currentGrade.Enabled = true
	TweenService:Create(currentBloom, tokens.Rise.Info, { Intensity = peak }):Play()
	TweenService:Create(currentGrade, tokens.Rise.Info, {
		Brightness = peak * tokens.BrightnessShare,
	}):Play()
	task.delay(tokens.Rise.Duration, function()
		if token ~= pulseToken then
			return
		end
		TweenService:Create(currentBloom, tokens.Fall.Info, { Intensity = 0 }):Play()
		TweenService:Create(currentGrade, tokens.Fall.Info, { Brightness = 0 }):Play()
		task.delay(tokens.Fall.Duration, function()
			if token == pulseToken then
				currentBloom.Enabled = false
				currentGrade.Enabled = false
			end
		end)
	end)
end

-- Ends a pulse at once, for a shot that is over.
function RewardFx.ClearPulse()
	pulseToken += 1
	if bloom then
		bloom.Intensity = 0
		bloom.Enabled = false
	end
	if grade then
		grade.Brightness = 0
		grade.Enabled = false
	end
end

-- A pool over a saved frame's ImageLabels, up to the sprite cap. A missing frame gives an empty
-- pool, so a burst simply shows nothing.
function RewardFx.NewPool(frame: Instance?): Pool
	local sprites: { ImageLabel } = {}
	for _, child in if frame then frame:GetChildren() else {} do
		if child:IsA("ImageLabel") and #sprites < FX.MaxBurstSprites then
			child.Visible = false
			table.insert(sprites, child)
		end
	end
	return {
		Frame = if frame and frame:IsA("GuiObject") then frame else nil,
		Sprites = sprites,
		Generation = 0,
	}
end

function RewardFx.ClearPool(pool: Pool)
	pool.Generation += 1
	for _, sprite in pool.Sprites do
		sprite.Visible = false
	end
end

local function takeSprite(pool: Pool): ImageLabel?
	for _, sprite in pool.Sprites do
		if not sprite.Visible then
			return sprite
		end
	end
	return nil
end

local function poolPoint(pool: Pool, absolute: Vector2): UDim2
	local origin = if pool.Frame then pool.Frame.AbsolutePosition else Vector2.zero
	return UDim2.fromOffset(absolute.X - origin.X, absolute.Y - origin.Y)
end

local function hideWhenDone(tween: Tween, sprite: ImageLabel)
	tween.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			sprite.Visible = false
		end
	end)
end

-- Sparkles out from an absolute point, tinted in turn from colors. At most the free sprites, and
-- never more than the cap for this device.
function RewardFx.Burst(pool: Pool, origin: Vector2, count: number, colors: { Color3 })
	local tokens = FX.Sparkle
	for index = 1, math.min(count, RewardFx.MaxSprites()) do
		local sprite = takeSprite(pool)
		if not sprite then
			return
		end
		local angle = rng:NextNumber(0, 2 * math.pi)
		local radius = rng:NextNumber(tokens.MinRadius, tokens.MaxRadius)
		local side = rng:NextNumber(tokens.MinSize, tokens.MaxSize)
		local seconds = rng:NextNumber(tokens.MinSeconds, tokens.MaxSeconds)
		local goal = origin + Vector2.new(math.cos(angle), math.sin(angle)) * radius
		sprite.AnchorPoint = Vector2.new(0.5, 0.5)
		sprite.BackgroundTransparency = 1
		sprite.Image = Theme.Art.Sparkle
		sprite.ImageRectOffset = Vector2.zero
		sprite.ImageRectSize = Vector2.zero
		sprite.ResampleMode = Theme.IconResample.Full
		sprite.ImageColor3 = colors[(index - 1) % #colors + 1]
		sprite.ImageTransparency = 0
		sprite.Position = poolPoint(pool, origin)
		sprite.Rotation = 0
		sprite.Size = UDim2.fromOffset(side, side)
		sprite.Visible = true
		local tween = TweenService:Create(
			sprite,
			TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				ImageTransparency = 1,
				Position = poolPoint(pool, goal),
				Rotation = tokens.SpinDegrees,
				Size = UDim2.fromOffset(side * tokens.EndSizeShare, side * tokens.EndSizeShare),
			}
		)
		hideWhenDone(tween, sprite)
		tween:Play()
	end
end

-- Currency icons from one gui to another, one after the other.
function RewardFx.FlyToWallet(
	pool: Pool,
	from: GuiObject?,
	to: GuiObject?,
	iconKey: string,
	count: number
)
	if not from or not to then
		return
	end
	local tokens = FX.Fly
	local generation = pool.Generation
	local start = RewardFx.CenterOf(from)
	local goal = RewardFx.CenterOf(to)
	for index = 1, math.min(count, RewardFx.MaxSprites()) do
		task.delay((index - 1) * tokens.GapSeconds, function()
			local sprite = if generation == pool.Generation then takeSprite(pool) else nil
			if not sprite then
				return
			end
			UIKit.SetIcon(sprite, iconKey)
			sprite.AnchorPoint = Vector2.new(0.5, 0.5)
			sprite.ImageColor3 = Theme.Colors.GradientBase
			sprite.ImageTransparency = 0
			sprite.Position = poolPoint(pool, start)
			sprite.Rotation = 0
			sprite.Size = UDim2.fromOffset(tokens.Size, tokens.Size)
			local tween = TweenService:Create(
				sprite,
				tokens.Motion.Info,
				{ Position = poolPoint(pool, goal) }
			)
			hideWhenDone(tween, sprite)
			tween:Play()
		end)
	end
end

-- A coin tick, held to Theme.Fx.CoinTickPerSecond however many counts are running.
local lastTick = 0
function RewardFx.Tick()
	local now = os.clock()
	if now - lastTick >= 1 / FX.CoinTickPerSecond then
		lastTick = now
		Sfx.Play("CoinTick")
	end
end

-- Pops a gui from a size back to its own.
function RewardFx.Pop(gui: Instance?, fromScale: number)
	if gui and gui:IsA("GuiObject") then
		local scale = RewardFx.ScaleOf(gui)
		if Theme.Polish.Enabled and UIKit.Reduced() then
			scale.Scale = 1
			return
		end
		scale.Scale = fromScale
		TweenService:Create(scale, UIKit.MotionInfo(Theme.Motion.Pop), { Scale = 1 }):Play()
	end
end

function RewardFx.Bump(gui: Instance?)
	RewardFx.Pop(gui, FX.BumpScale)
end

-- Counts a label from one number to another, through format. Returns a stop function.
function RewardFx.CountText(
	label: Instance?,
	from: number,
	to: number,
	format: (number) -> string
): () -> ()
	local motion = Theme.Motion
	if from == to or RewardFx.IsReducedMotion() then
		UIKit.SetText(label, format(to))
		return function() end
	end
	local share = math.min(1, math.abs(to - from) / Theme.Reveal.CountFullAmount)
	local seconds = motion.Count.Duration
		+ (motion.CountMaxDuration - motion.Count.Duration) * share
	return RewardFx.Drive(seconds, motion.Count, function(alpha)
		UIKit.SetText(label, format(math.floor(from + (to - from) * alpha)))
		RewardFx.Tick()
	end, function()
		UIKit.SetText(label, format(to))
	end)
end

-- One burst of an Assets.Fx emitter template on a part, cleaned up afterwards.
function RewardFx.WorldBurst(name: string, part: Instance?)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Fx")
	local template = folder and folder:FindFirstChild(name)
	if not part or not template then
		return
	end
	local copy = template:Clone()
	copy.Parent = part
	for _, emitter in copy:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			local count = emitter:GetAttribute("EmitCount")
			emitter:Emit(if type(count) == "number" then count else FX.DefaultEmit)
		end
	end
	task.delay(FX.WorldBurstSeconds, function()
		copy:Destroy()
	end)
end

-- A word that pops on a layer of saved labels, under any still showing, then drifts up and fades.
function RewardFx.PopText(layer: Instance?, text: string, gradientKey: string?)
	local label: TextLabel? = nil
	local showing = 0
	for _, child in if layer then layer:GetChildren() else {} do
		if child:IsA("TextLabel") then
			if child.Visible then
				showing += 1
			elseif not label then
				label = child
			end
		end
	end
	local pop = label
	if not pop then
		return
	end
	local tokens = Theme.Moments.Small
	local y = tokens.Y + showing * tokens.StepY
	local outline = pop:FindFirstChild("TextOutline")
	UIKit.SetText(pop, text)
	UIKit.SetTextGradient(pop, gradientKey)
	pop.Position = UDim2.fromScale(0.5, y)
	pop.TextTransparency = 0
	if outline and outline:IsA("UIStroke") then
		outline.Transparency = 0
	end
	pop.Visible = true
	RewardFx.Pop(pop, tokens.PopFromScale)
	task.delay(tokens.HoldSeconds, function()
		local fade = TweenService:Create(pop, tokens.Fade.Info, {
			Position = UDim2.fromScale(0.5, y - tokens.Rise),
			TextTransparency = 1,
		})
		if outline and outline:IsA("UIStroke") then
			TweenService:Create(outline, tokens.Fade.Info, { Transparency = 1 }):Play()
		end
		fade.Completed:Once(function()
			pop.Visible = false
		end)
		fade:Play()
	end)
end

return RewardFx
