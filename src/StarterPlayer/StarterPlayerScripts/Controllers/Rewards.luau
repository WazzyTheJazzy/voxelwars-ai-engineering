--!strict
--[[
	Rewards (client)
	================
	Every reward moment, and the Meta_Result kinds behind them. Display only: the server has already
	rolled and paid; this shows the real item and amounts and nothing else (no fake items, no rarity
	ladder).
	  Big      Victory, Defeated (calm) and LevelUp: rays, rainbow text, count-ups, coins, a bloom
	           pulse, Confetti and LevelUpRing on the character; the chest reveal below
	  Medium   purchases, class unlocks, upgrades, Index claims, a Reward that arrives in the hub
	           and a chest result cut short: MediumBanner, a 16-sprite burst, currency flying
	  Small    KILL, FINAL KILL and BED on PopLayer, with no numbers
	A Class Kit bought for Gems (Meta_Result Bought with classKit) is a Medium moment naming the Kit and what it gave:
	its outfit, its title and, when the buy added one, its class. A Gem shortfall reads "120 more Gems needed".
	A Workshop item (Slice 12: Bought with workshop, currency and spend) flies the currency and spend the server sent.
	A Reward that arrives during a match waits in pendingRewards for the hub. Eliminated players see
	their title on Defeated and get the Reward later as a Medium moment.

	The storyboard's times and rows live in Theme.Reveal. Until the lid opens at Times.LidOpen every
	rarity runs the same frames and sounds, so nothing gives the result away early. After it the
	rarity stages. A tap after Times.SkipFrom jumps to the end frame and plays the reveal sound once;
	a new Roll does the same to the reveal it interrupts. The wallet is held until the end frame. The
	roller's own BigRoll announcement waits for the overlay to close, because Notice draws under it.
	A result cut short before its end frame, by a match starting or a new Roll, plays as a Medium
	moment once the overlay is gone or the match is over.

	Studio only: setting the player attribute RewardPreview to "<crateId>:<rarity>" or
	"<crateId>:<rarity>:dup" on the client plays a reveal with a real item ("<crateId>:<rarity>::<itemId>"
	or "<crateId>:<rarity>:dup:<itemId>" names the item, and its rarity wins), and "Victory", "Defeat",
	"Eliminated", "LevelUp", "Reward", "Medium", "MediumItem", "Kill", "FinalKill" or "Bed" plays that moment. It
	moves no currency and sends nothing to the server, and a preview's WEAR button only closes.

	While Theme.Cutscene.Enabled, a reveal plays as Controllers.ChestCutscene in real 3D, and this keeps
	the queue, the wallet hold, tap to skip, the text and the buttons; the 2D Dim, Crate, Item, Glow,
	Rays, Rainbow and Beams stay hidden. If the stage or chest is missing the 2D storyboard plays, with
	its own end at Times.End2D, and if the cutscene throws the 2D end frame shows the result.

	Release 3 Wave 2 (scratchpad r3w2/contract.md section 3.8), only while Config.Loop.Enabled and
	Config.Loop.PlayAgain.Enabled: in a match whose mode the hub queues, the Victory and Defeated moments
	and the elimination title show a Play again button (Theme.PlayAgain) for at most
	PlayAgain.ShowSeconds, never past the moment. A click remembers the match's mode. Back in the hub,
	with no queue joined, this sends Queue_Request "Join" with it once, exactly as a mode card does, and
	QueueService validates and rate-limits it. Nothing else reaches the server, and off it is the build
	before it. Studio only: Rewards._PlayAgainFired, also the BindableFunction _PlayAgainFired under this
	module, which C171's PlayAgain mark drives from a Client chunk.
]]

local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local Meta = require(script.Parent:WaitForChild("Meta"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))
local ChestCutscene = if Theme.Cutscene.Enabled
	then require(script.Parent:WaitForChild("ChestCutscene"))
	else nil
local Icon3D = if Theme.Voxel3D.Enabled then require(script.Parent:WaitForChild("Icon3D")) else nil

local player = Players.LocalPlayer
-- A pop spin, then it holds until the banner hides. Motion says it turns all the way round, so it fits that.
local BANNER_ICON = { Static = true, NoHover = true, Motion = "Spin" }
local META = Config.Meta
local MH = META.MatchHud
local REVEAL = Theme.Reveal
local TIMES = REVEAL.Times
local MOMENTS = Theme.Moments
local COPY = MOMENTS.Copy
local KIT_COPY = META.ClassKits.Copy
local GEMS_ID = META.Currencies.Premium.Id
local ERROR_TEXT: { [string]: string } = {
	funds = "Not enough to buy that yet",
	owned = "You already own that",
	notowned = "You don't own that yet",
	level = "Reach a higher level first",
	maxlevel = "Already at max level",
	policy = "Not available in your region",
	disabled = "Coming soon",
	rotation = "That offer has changed, take another look",
	tier = "Find more items to claim this",
	notloaded = "Your profile is still loading",
	inmatch = "Finish your match first",
	classfirst = "Unlock that class first",
}
local PREVIEW_ATTRIBUTE = "RewardPreview"
local SOUND_FADE = Theme.Cutscene.Effects.SoundFade
local PRELOADED_ART = {
	"Chest_Wood_Closed",
	"Chest_Wood_Open",
	"Chest_Gem_Closed",
	"Chest_Gem_Open",
	"RainbowArc",
	"RayBurst",
	"LightBeamPivot",
	"Sparkle",
}
-- Release 3 Wave 2's Play again (contract section 3.8). LOOP is Config's own table: its switches read live.
local LOOP = Config.Loop
local PLAY_AGAIN = Theme.PlayAgain
local PLAY_AGAIN_NAME = "PlayAgainButton"
local PLAY_AGAIN_HOOK = "_PlayAgainFired" -- Studio only: the BindableFunction a Client chunk invokes
local PLAY_AGAIN_EVIDENCE = "C171PlayAgain" -- the id MetaHarness's clientEvidence matches

type Reveal = {
	Data: { [string]: any },
	Row: any,
	Staging: any,
	Preview: boolean,
	StartedAt: number,
	Ended: boolean,
	RevealPlayed: boolean,
	Cutscene: boolean,
	CrateSize: Vector2?,
	Stops: { () -> () },
	Tweens: { Tween },
}

local Rewards = {}

local moment: GuiObject? = nil
local pool: RewardFx.Pool = RewardFx.NewPool(nil)
local current: Reveal? = nil
local notice: (string, Color3?) -> () = function(_text: string, _color: Color3?) end
local heldBigRolls: { { [string]: any } } = {}
local missedRolls: { { [string]: any } } = {}
local oldRollPath = false -- a check's control: a roll opens its reveal even in a match
local flushMissedRolls: () -> ()
local rests: { [string]: UDim2 } = {}
local itemGlowRest = 0
local warned: { [string]: boolean } = {}
local rng = Random.new()
local momentsRoot: Instance? = nil
local showFor: (string, number, (Instance) -> ()) -> () = function(_name, _seconds, _setup) end
local flyPool: RewardFx.Pool = RewardFx.NewPool(nil)
local pendingRewards: { { [string]: any } } = {}
local hubQueue: { () -> number } = {}
local hubBusy = false
local pumpHub: () -> ()
local endMoment: GuiObject? = nil
local endReward: { [string]: any }? = nil
local endRewardAt = 0
local endToken = 0
local dimRests: { [Instance]: number } = {}
local setHudHidden: (boolean) -> () = function(_hidden: boolean) end
local setRevealOpen: (boolean) -> () = function(_open: boolean) end
local probeRun: { Manual: boolean, ThrowAt: number? } = { Manual = false, ThrowAt = nil } -- Studio only
-- Play again. lastMatchMode is the current match's mode; queueModes and lobbyQueue are the last
-- Lobby_Snapshot's mode ids and MyQueue; playAgainMode is the flag a click sets for the return to the
-- hub. Only the one Join leaves this client.
local lastMatchMode: string? = nil
local queueModes: { [string]: true } = {}
local lobbyQueue: string? = nil
local playAgainMode: string? = nil
local playAgainShown: TextButton? = nil
local playAgainToken = 0
local playAgainButtons: { [GuiObject]: TextButton } = {}
local broken: { [string]: boolean } = {} -- Studio only: the hook's "break" sets PlayAgain
type PlayAgainFire = { mode: string, inMatch: boolean, queued: boolean, at: number }
local playAgainFired: { PlayAgainFire } = {} -- Studio only: one row per Join sent
local playAgainPressed: boolean? = nil -- Studio only: the last "press" since "clear"

local function warnOnce(name: string)
	if not warned[name] then
		warned[name] = true
		warn("[Rewards] missing " .. name)
	end
end

local function guiPart(name: string): GuiObject?
	local inst = moment and moment:FindFirstChild(name)
	if inst and inst:IsA("GuiObject") then
		return inst
	end
	warnOnce("CrateReveal." .. name)
	return nil
end

local function imagePart(name: string): ImageLabel?
	local inst = guiPart(name)
	return if inst and inst:IsA("ImageLabel") then inst else nil
end

local function hide(name: string)
	local inst = guiPart(name)
	if inst then
		inst.Visible = false
	end
end

local function colorsFor(staging: any): { Color3 }
	if staging.RainbowBeams then
		local colors: { Color3 } = {}
		for _, stop in Theme.RarityGradients.Mythic.Keypoints do
			table.insert(colors, stop.Value)
		end
		return colors
	end
	return { staging.BeamColor }
end

local function play(r: Reveal, inst: Instance, row: any, goal: { [string]: any })
	local tween = TweenService:Create(inst, row.Info, goal)
	table.insert(r.Tweens, tween)
	tween:Play()
end

local function cancelActive(r: Reveal)
	for _, stop in r.Stops do
		stop()
	end
	table.clear(r.Stops)
	for _, tween in r.Tweens do
		tween:Cancel()
	end
	table.clear(r.Tweens)
end

-- Runs a step at a storyboard time, unless the reveal has ended or been replaced by then.
local function at(r: Reveal, seconds: number, step: () -> ())
	task.delay(seconds, function()
		if current == r and not r.Ended then
			step()
		end
	end)
end

local function chestImage(crateId: string, state: string): string?
	local key = "Chest_" .. crateId .. "_" .. state
	local image = Theme.Art[key]
	return if image and image ~= "" then image else nil
end

local function setChest(r: Reveal, state: string)
	local crate = imagePart("Crate")
	local image = chestImage(tostring(r.Data.crateId), state)
	if crate and image then
		crate.Image = image
		crate.ImageRectOffset = Vector2.zero
		crate.ImageRectSize = Vector2.zero
		crate.ResampleMode = Theme.IconResample.Full
	end
end

local function fadeImage(r: Reveal, image: ImageLabel, transparency: number, animated: boolean)
	if animated then
		image.ImageTransparency = 1
		play(r, image, REVEAL.Staging, { ImageTransparency = transparency })
	else
		image.ImageTransparency = transparency
	end
end

local function stageBeams(r: Reveal, animated: boolean)
	local crate = imagePart("Crate")
	local beams = crate and crate:FindFirstChild("Beams")
	if not crate or not beams then
		warnOnce("CrateReveal.Crate.Beams")
		return
	end
	local staging = r.Staging
	local colors = colorsFor(staging)
	local rotations = REVEAL.BeamRotations[staging.BeamCount]
	local size = r.CrateSize or crate.AbsoluteSize / RewardFx.ScaleOf(crate).Scale
	-- Pixels, because Crate.Beams is a zero-size frame at the chest mouth. A GuiObject turns around
	-- its centre, so each beam stays centred on the mouth and LightBeamPivot's lower half is empty:
	-- the drawn beam is half the image, which is why the height is doubled.
	local width = size.X * REVEAL.Beam.WidthShare
	local height = 2 * size.X * REVEAL.Beam.HeightShare
	local shown: { ImageLabel } = {}
	for index = 1, REVEAL.Beam.Max do
		local beam = beams:FindFirstChild("Beam" .. index)
		if beam and beam:IsA("ImageLabel") then
			local degrees = rotations[index]
			beam.Visible = degrees ~= nil
			if degrees then
				beam.ImageColor3 = colors[(index - 1) % #colors + 1]
				beam.Rotation = degrees
				table.insert(shown, beam)
			end
		end
	end
	local function grow(alpha: number)
		for _, beam in shown do
			beam.Size = UDim2.fromOffset(width, height * alpha)
		end
	end
	if animated then
		grow(0)
		table.insert(r.Stops, RewardFx.Drive(REVEAL.Staging.Duration, REVEAL.Staging, grow))
	else
		grow(1)
	end
end

-- Everything that depends on the rarity, from the moment the lid opens.
local function stageRarity(r: Reveal, animated: boolean)
	local staging = r.Staging
	local glow = imagePart("Glow")
	if glow then
		if animated then
			play(r, glow, REVEAL.Staging, { ImageColor3 = staging.Glow })
		else
			glow.ImageColor3 = staging.Glow
		end
	end
	stageBeams(r, animated)
	local rays = imagePart("Rays")
	if rays then
		rays.Visible = staging.RaysColor ~= nil
		if staging.RaysColor then
			rays.ImageColor3 = staging.RaysColor
			fadeImage(r, rays, staging.RaysTransparency, animated)
			local spin = UIKit.SpinRays(rays, staging.RaysSpin)
			if RewardFx.IsLowEnd() then
				spin.Stop()
			end
		end
	end
	local rainbow = imagePart("Rainbow")
	if rainbow then
		rainbow.Visible = staging.RainbowTransparency ~= nil
		if staging.RainbowTransparency then
			fadeImage(r, rainbow, staging.RainbowTransparency, animated)
		end
	end
end

local function showItemGlow(r: Reveal, animated: boolean)
	local itemGlow = imagePart("ItemGlow")
	if itemGlow then
		itemGlow.ImageColor3 = r.Staging.Glow
		itemGlow.Visible = true
		if animated then
			itemGlow.ImageTransparency = 1
			play(r, itemGlow, REVEAL.ItemRise, { ImageTransparency = itemGlowRest })
		else
			itemGlow.ImageTransparency = itemGlowRest
		end
	end
end

local function itemIconKey(r: Reveal): string
	return "Cos_" .. r.Row.Id
end

-- The chest mouth as a share of the overlay, from the saved Beams frame when it can be measured.
local function mouthPoint(): Vector2
	local root = moment
	local crate = guiPart("Crate")
	local beams = crate and crate:FindFirstChild("Beams")
	if root and beams and beams:IsA("GuiObject") and root.AbsoluteSize.Y > 0 then
		return (beams.AbsolutePosition - root.AbsolutePosition) / root.AbsoluteSize
	end
	return REVEAL.ItemMouth
end

local function sparkleCounts(r: Reveal): (number, number)
	local total = math.min(r.Staging.Sparkles, RewardFx.MaxSprites())
	local along = math.floor(total * REVEAL.PathSparkleShare)
	return along, total - along
end

-- The item rises from the chest mouth along a curve that bends to one side.
local function riseItem(r: Reveal)
	local item = imagePart("Item")
	local rest = rests.Item
	if not item or not rest then
		return
	end
	local start = mouthPoint()
	local side = if rng:NextNumber() < 0.5 then -1 else 1
	local control = Vector2.new(0.5 + side * REVEAL.ArcControlSide, REVEAL.ArcControlY)
	local goal = Vector2.new(rest.X.Scale, rest.Y.Scale)
	local scale = RewardFx.ScaleOf(item)
	local colors = colorsFor(r.Staging)
	local along = sparkleCounts(r)
	local emitted = 0
	item.Position = UDim2.fromScale(start.X, start.Y)
	item.Rotation = REVEAL.ItemStartRotation
	scale.Scale = REVEAL.ItemStartScale
	item.Visible = true
	showItemGlow(r, true)
	local seconds = REVEAL.ItemRise.Duration
	table.insert(
		r.Stops,
		RewardFx.Drive(seconds, REVEAL.ItemRise, function(alpha)
			local rem = 1 - alpha
			local point = start * (rem * rem) + control * (2 * rem * alpha) + goal * (alpha * alpha)
			item.Position = UDim2.fromScale(point.X, point.Y)
			item.Rotation = REVEAL.ItemStartRotation * rem
			while emitted < along and alpha >= (emitted + 1) / along do
				emitted += 1
				RewardFx.Burst(
					pool,
					RewardFx.CenterOf(item),
					1,
					{ colors[(emitted - 1) % #colors + 1] }
				)
			end
		end)
	)
	table.insert(
		r.Stops,
		RewardFx.Drive(seconds, REVEAL.ItemScale, function(alpha)
			scale.Scale = REVEAL.ItemStartScale + (1 - REVEAL.ItemStartScale) * alpha
		end)
	)
end

local function placeItem()
	local item = imagePart("Item")
	if item then
		item.Position = rests.Item or item.Position
		item.Rotation = 0
		RewardFx.ScaleOf(item).Scale = 1
		item.Visible = true
	end
end

local function popIn(r: Reveal, inst: GuiObject?, animated: boolean)
	if not inst then
		return
	end
	inst.Visible = true
	local scale = RewardFx.ScaleOf(inst)
	if animated then
		scale.Scale = REVEAL.PopFromScale
		play(r, scale, Theme.Motion.Pop, { Scale = 1 })
	else
		scale.Scale = 1
	end
end

local function showName(r: Reveal, animated: boolean)
	local name = guiPart("ItemName")
	UIKit.SetText(name, r.Row.Name)
	popIn(r, name, animated)
end

local function showRarityLine(r: Reveal, animated: boolean)
	local rarity = guiPart("Rarity")
	UIKit.SetText(rarity, string.upper(tostring(r.Data.rarity)))
	UIKit.SetTextGradient(rarity, r.Data.rarity)
	popIn(r, rarity, animated)
	local refund = guiPart("Refund")
	if r.Data.duplicate == true then
		UIKit.SetText(
			refund,
			"Duplicate: +" .. WalletDisplay.Price(r.Data.currency, r.Data.refund or 0)
		)
		popIn(r, refund, animated)
	elseif refund then
		refund.Visible = false
	end
end

local function playRevealSound(r: Reveal)
	if not r.RevealPlayed then
		r.RevealPlayed = true
		Sfx.Play("Reveal" .. tostring(r.Data.rarity))
	end
end

local function settleButton(r: Reveal, name: string, position: UDim2?)
	local button = guiPart(name)
	if not button or not position then
		return
	end
	button.Position = position + UDim2.fromScale(0, REVEAL.SettleDrop)
	button.Visible = true
	play(r, button, Theme.Motion.Settle, { Position = position })
end

-- On a duplicate NICE stays where it is: centred, it would cover the chest's lock.
local function settleButtons(r: Reveal)
	if r.Data.duplicate == true then
		hide("WearButton")
	else
		settleButton(r, "WearButton", rests.WearButton)
	end
	settleButton(r, "NiceButton", rests.NiceButton)
end

local function flashBeam()
	local map = workspace:FindFirstChild("Map")
	local stage = map and map:FindFirstChild("CrateStage")
	local beam = stage and stage:FindFirstChild("Beam")
	if beam and beam:IsA("BasePart") then
		beam.Transparency = REVEAL.WorldBeamTransparency
		task.delay(META.UI.BeamFlashSeconds, function()
			beam.Transparency = 1
		end)
	end
end

local function announce(data: { [string]: any })
	local rarity = META.Rarities[data.rarity]
	local row = META.Cosmetics.Rows[data.itemId]
	notice(
		string.format(
			"%s unboxed %s (%s)!",
			tostring(data.name),
			if row then row.Name else tostring(data.itemId),
			tostring(data.rarity)
		),
		if rarity then rarity.Color else nil
	)
	flashBeam()
end

local function flushBigRolls()
	local waiting = heldBigRolls
	heldBigRolls = {}
	for _, data in waiting do
		announce(data)
	end
end

-- Puts every part at its end position at once, for a reveal that was skipped.
local function applySkippedFrame(r: Reveal)
	hide("Flash")
	if r.Cutscene and ChestCutscene then
		ChestCutscene.SkipToEnd()
		showName(r, false)
		showRarityLine(r, false)
		return
	end
	local dim = guiPart("Dim")
	if dim then
		dim.BackgroundTransparency = REVEAL.DimTransparency
	end
	setChest(r, "Open")
	local crate = imagePart("Crate")
	if crate then
		crate.Position = rests.Crate or crate.Position
		crate.Rotation = 0
		RewardFx.ScaleOf(crate).Scale = 1
	end
	stageRarity(r, false)
	UIKit.SetIcon(imagePart("Item"), itemIconKey(r))
	placeItem()
	showItemGlow(r, false)
	showName(r, false)
	showRarityLine(r, false)
end

-- The end frame. keepHold leaves the wallet held for the Roll that replaced this reveal.
local function enterEnd(r: Reveal, skipped: boolean, keepHold: boolean)
	if r.Ended then
		return
	end
	r.Ended = true
	if skipped then
		cancelActive(r)
		RewardFx.ClearPool(pool)
		applySkippedFrame(r)
	end
	playRevealSound(r)
	if moment then
		moment:SetAttribute("ItemId", r.Row.Id)
	end
	settleButtons(r)
	if not keepHold then
		WalletDisplay.Release()
	end
end

local function closeReveal()
	local r = current
	if r then
		if not r.Ended and not r.Preview then
			table.insert(missedRolls, r.Data)
		end
		r.Ended = true
		cancelActive(r)
		if ChestCutscene then
			ChestCutscene.Stop()
			Sfx.FadeOut(SOUND_FADE.Keys, SOUND_FADE.Seconds)
		end
	end
	current = nil
	setRevealOpen(false)
	RewardFx.ClearPool(pool)
	local rays = imagePart("Rays")
	if rays then
		UIKit.SpinRays(rays).Stop()
	end
	if moment then
		moment.Visible = false
	end
	WalletDisplay.Release()
	if player:GetAttribute("Mode") == nil then
		flushBigRolls()
		flushMissedRolls()
	else
		table.clear(heldBigRolls) -- the hub has heard it; a missed roll waits for the return
	end
	pumpHub()
end

local function hideLateParts()
	for _, name in
		{
			"Rainbow",
			"Rays",
			"ItemGlow",
			"Item",
			"ItemName",
			"Rarity",
			"Refund",
			"WearButton",
			"NiceButton",
			"Flash",
		}
	do
		hide(name)
	end
	local crate = imagePart("Crate")
	local beams = crate and crate:FindFirstChild("Beams")
	for _, beam in if beams then beams:GetChildren() else {} do
		if beam:IsA("GuiObject") then
			beam.Visible = false
		end
	end
	RewardFx.ClearPool(pool)
end

-- The storyboard. Up to LidOpen nothing here reads the rarity, the item or the refund.
local function playStoryboard(r: Reveal)
	hideLateParts()
	local dim = guiPart("Dim")
	if dim then
		dim.BackgroundTransparency = 1
		play(r, dim, REVEAL.Dim, { BackgroundTransparency = REVEAL.DimTransparency })
	end
	local glow = imagePart("Glow")
	if glow then
		glow.ImageColor3 = REVEAL.GlowColor
		glow.ImageTransparency = REVEAL.GlowTransparency
		glow.Visible = true
	end
	local crate = imagePart("Crate")
	local crateRest = rests.Crate
	setChest(r, "Closed")
	if crate and crateRest then
		crate.Position = crateRest - UDim2.fromScale(0, REVEAL.DropHeight)
		crate.Rotation = 0
		RewardFx.ScaleOf(crate).Scale = 1
		crate.Visible = true
	end
	if moment then
		moment.Visible = true
	end

	at(r, TIMES.Drop, function()
		if crate and crateRest then
			play(r, crate, Theme.Motion.Drop, { Position = crateRest })
		end
	end)

	at(r, TIMES.Shake, function()
		Sfx.Play("CrateShake")
		if not crate then
			return
		end
		local scale = RewardFx.ScaleOf(crate)
		r.CrateSize = crate.AbsoluteSize / scale.Scale
		local shake = REVEAL.Shake
		local steps = #shake.Degrees
		local still = RewardFx.IsReducedMotion()
		table.insert(
			r.Stops,
			RewardFx.Drive(steps * shake.StepSeconds, Theme.Motion.Steady, function(alpha)
				scale.Scale = 1 + (shake.Scale - 1) * alpha
				if not still then
					local step = math.min(steps, math.floor(alpha * steps) + 1)
					crate.Rotation = shake.Degrees[step] * math.sin(alpha * steps * 2 * math.pi)
				end
			end, function()
				crate.Rotation = 0
			end)
		)
	end)

	at(r, TIMES.LidOpen, function()
		setChest(r, "Open")
		Sfx.Play("CrateOpen")
		RewardFx.Flash(guiPart("Flash"), REVEAL.FlashFrom, REVEAL.FlashMotion)
		if crate then
			local scale = RewardFx.ScaleOf(crate)
			scale.Scale = REVEAL.SquashScale
			play(r, scale, Theme.Motion.Pop, { Scale = 1 })
		end
		UIKit.SetIcon(imagePart("Item"), itemIconKey(r))
		hide("Item")
		stageRarity(r, true)
	end)

	at(r, TIMES.ItemRise, function()
		riseItem(r)
	end)

	at(r, TIMES.ItemLand, function()
		local item = imagePart("Item")
		if item then
			item.Position = rests.Item or item.Position
			item.Rotation = 0
			local scale = RewardFx.ScaleOf(item)
			scale.Scale = REVEAL.ItemLandScale
			play(r, scale, Theme.Motion.Pop, { Scale = 1 })
			local _, atLanding = sparkleCounts(r)
			RewardFx.Burst(pool, RewardFx.CenterOf(item), atLanding, colorsFor(r.Staging))
		end
		RewardFx.PostPulse(r.Staging.BloomPeak)
		showName(r, true)
		playRevealSound(r)
	end)

	at(r, TIMES.RarityPop, function()
		showRarityLine(r, true)
		if r.Data.duplicate == true then
			Sfx.Play("CoinTick")
			RewardFx.FlyToWallet(
				pool,
				guiPart("Refund"),
				WalletDisplay.TargetFor(r.Data.currency),
				Theme.CurrencyIcons[r.Data.currency],
				REVEAL.RefundCoins
			)
		end
	end)

	at(r, TIMES.End2D, function()
		enterEnd(r, false, false)
	end)

	task.delay(META.UI.RevealHoldSeconds, function()
		if current == r then
			closeReveal()
		end
	end)
end

-- The cutscene threw: the 2D end frame shows the result, so a paid roll always shows.
local function cutsceneFailed(r: Reveal)
	r.Cutscene = false
	if current ~= r then
		return
	end
	for _, name in { "Glow", "Crate" } do
		local part = guiPart(name)
		if part then
			part.Visible = true
		end
	end
	if r.Ended then
		applySkippedFrame(r)
	else
		enterEnd(r, true, false)
	end
end

local function refundCoins(r: Reveal)
	if r.Data.duplicate == true then
		Sfx.Play("CoinTick")
		RewardFx.FlyToWallet(
			pool,
			guiPart("Refund"),
			WalletDisplay.TargetFor(r.Data.currency),
			Theme.CurrencyIcons[r.Data.currency],
			REVEAL.RefundCoins
		)
	end
end

-- The reveal as the 3D cutscene. False sends it to the 2D storyboard. instant: it replaces a cutscene.
local function startCutscene(r: Reveal, instant: boolean): boolean
	if not ChestCutscene then
		return false
	end
	local started = ChestCutscene.Start(r.Data, r.Row, r.Staging, {
		SetHidden = setHudHidden,
		Flash = function()
			RewardFx.Flash(guiPart("Flash"), REVEAL.FlashFrom, REVEAL.FlashMotion)
		end,
		OnItemLand = function()
			playRevealSound(r)
			refundCoins(r)
		end,
		OnRarityPop = function()
			showName(r, true)
			showRarityLine(r, true)
		end,
		OnEnd = function()
			enterEnd(r, false, false)
		end,
		OnAbort = function()
			if current == r then
				closeReveal()
			end
		end,
		OnError = function(_message: string)
			cutsceneFailed(r)
		end,
		Instant = instant,
		Manual = probeRun.Manual,
		ThrowAt = probeRun.ThrowAt,
	})
	if not started then
		return false
	end
	r.Cutscene = true
	hideLateParts()
	hide("Glow")
	hide("Crate")
	local dim = guiPart("Dim")
	if dim then
		dim.BackgroundTransparency = 1
	end
	if moment then
		moment.Visible = true
	end
	if not probeRun.Manual then
		task.delay(META.UI.RevealHoldSeconds, function()
			if current == r then
				closeReveal()
			end
		end)
	end
	return true
end

local function startReveal(data: { [string]: any }, preview: boolean)
	local row = META.Cosmetics.Rows[data.itemId]
	local staging = REVEAL.Rarities[data.rarity]
	if not moment or not row or not staging then
		WalletDisplay.Release()
		return
	end
	local previous = current
	local replacedCutscene = false
	if previous then
		if not previous.Ended and not previous.Preview then
			table.insert(missedRolls, previous.Data)
		end
		if previous.Cutscene and ChestCutscene then
			replacedCutscene = true
			previous.Ended = true
			ChestCutscene.Stop()
			Sfx.FadeOut(SOUND_FADE.Keys, 0)
		else
			enterEnd(previous, true, true)
		end
		cancelActive(previous)
	end
	WalletDisplay.Hold()
	local r: Reveal = {
		Data = data,
		Row = row,
		Staging = staging,
		Preview = preview,
		StartedAt = os.clock(),
		Ended = false,
		RevealPlayed = false,
		Cutscene = false,
		CrateSize = nil,
		Stops = {},
		Tweens = {},
	}
	current = r
	setRevealOpen(true)
	if not startCutscene(r, replacedCutscene) then
		playStoryboard(r)
	end
end

local function onTap(input: InputObject)
	local isPress = input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
	local r = current
	if isPress and r and not r.Ended and os.clock() - r.StartedAt >= TIMES.SkipFrom then
		enterEnd(r, true, false)
	end
end

-- The cutscene freezes the character and takes the camera, so a player with no pointer needs a way
-- out: the first press skips, the next closes. Only while a cutscene runs.
local function onCutsceneKey(input: InputObject, processed: boolean)
	local r = current
	if processed or not r or not r.Cutscene then
		return
	end
	local key = input.KeyCode
	if
		key ~= Enum.KeyCode.ButtonA
		and key ~= Enum.KeyCode.ButtonB
		and key ~= Enum.KeyCode.Return
	then
		return
	end
	if r.Ended then
		closeReveal()
	elseif os.clock() - r.StartedAt >= TIMES.SkipFrom then
		enterEnd(r, true, false)
	end
end

-- One hub moment at a time, never over a chest reveal or in a match. A moment returns how long the
-- next one waits.
pumpHub = function()
	if hubBusy or current or player:GetAttribute("Mode") ~= nil then
		return
	end
	local entry = table.remove(hubQueue, 1)
	if not entry then
		return
	end
	hubBusy = true
	-- A moment that throws must not wedge the queue or leave the wallet held.
	local ok, seconds = pcall(entry)
	if not ok then
		warn("[Rewards] hub moment failed: " .. tostring(seconds))
		if not WalletDisplay.IsAwaitingOpen() then
			WalletDisplay.Release()
		end
	end
	task.delay(if ok then seconds else 0, function()
		hubBusy = false
		pumpHub()
	end)
end

local function queueHub(entry: () -> number)
	table.insert(hubQueue, entry)
	pumpHub()
end

local function momentPart(name: string): GuiObject?
	local inst = momentsRoot and momentsRoot:FindFirstChild(name)
	if inst and inst:IsA("GuiObject") then
		return inst
	end
	warnOnce("Moments." .. name)
	return nil
end

local function characterRoot(): Instance?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function flyCoins(from: Instance?, currency: string, amount: number, count: number)
	if amount > 0 and from and from:IsA("GuiObject") then
		RewardFx.FlyToWallet(
			flyPool,
			from,
			WalletDisplay.TargetFor(currency),
			Theme.CurrencyIcons[currency],
			count
		)
	end
end

-- The wallet starts counting once the coins are on their way in.
local function releaseSoon()
	task.delay(MOMENTS.FlyLandSeconds, function()
		if not current and not WalletDisplay.IsAwaitingOpen() then
			WalletDisplay.Release()
		end
	end)
end

type MediumRow = {
	Title: string,
	Subtitle: string?,
	SubtitleColor: Color3?,
	Icon: string?,
	Sound: string?,
	Currency: string?,
	Gain: number?,
	Spend: number?,
	KeepHold: boolean?,
}

local function playMedium(row: MediumRow): number
	local tokens = MOMENTS.Medium
	if row.Sound then
		Sfx.Play(row.Sound)
	end
	if row.Gain and not row.KeepHold then
		releaseSoon()
	end
	local banner = momentPart("MediumBanner")
	if not banner then
		return 0
	end
	local subtitle = banner:FindFirstChild("Subtitle")
	UIKit.SetText(banner:FindFirstChild("Title"), row.Title)
	UIKit.SetText(subtitle, row.Subtitle or "")
	if subtitle and subtitle:IsA("TextLabel") then
		subtitle.TextColor3 = row.SubtitleColor or Theme.Colors.TextWhite
	end
	local icon = banner:FindFirstChild("Icon")
	UIKit.SetIcon(icon, row.Icon)
	if Icon3D and row.Icon and Icon3D.Mount(icon :: any, row.Icon, BANNER_ICON) then
		Icon3D.Play(icon, "PopSpin")
	end
	banner.Visible = true
	task.delay(tokens.Seconds, function()
		banner.Visible = false
		if Icon3D and icon and icon:IsA("ImageLabel") then
			Icon3D.Release(icon)
		end
	end)
	RewardFx.Pop(banner, tokens.PopFromScale)
	RewardFx.Burst(flyPool, RewardFx.CenterOf(banner), tokens.Sparkles, tokens.SparkleColors)
	local currency = row.Currency
	if currency and row.Gain then
		flyCoins(banner, currency, row.Gain, tokens.Coins)
	elseif currency and row.Spend and row.Spend > 0 then
		RewardFx.FlyToWallet(
			flyPool,
			WalletDisplay.TargetFor(currency),
			banner,
			Theme.CurrencyIcons[currency],
			tokens.Coins
		)
	end
	return tokens.Seconds + tokens.GapSeconds
end

-- A gain holds the wallet from now, so its coins land on the number before it.
local function queueMedium(row: MediumRow)
	if row.Currency and row.Gain then
		WalletDisplay.HoldMinus({ [row.Currency] = row.Gain })
	end
	queueHub(function()
		return playMedium(row)
	end)
end

-- A result whose reveal was cut short before it showed. The reveal's Release already counted any
-- refund into the wallet, so this holds nothing.
flushMissedRolls = function()
	local waiting = missedRolls
	missedRolls = {}
	for _, data in waiting do
		local row = META.Cosmetics.Rows[data.itemId]
		local rarity = META.Rarities[data.rarity]
		local rarityName = tostring(data.rarity)
		if row then
			queueMedium({
				Title = row.Name,
				Subtitle = if data.duplicate == true
					then string.format(
						COPY.MissedDuplicate,
						rarityName,
						WalletDisplay.Price(data.currency, data.refund or 0)
					)
					else string.format(COPY.MissedRoll, rarityName),
				SubtitleColor = if rarity then rarity.Color else nil,
				Icon = "Cos_" .. row.Id,
				Sound = "Reveal" .. rarityName,
			})
		end
	end
end

-- A hugging label shrinks toward its AnchorPoint, so a title stays centred only if anchored there.
local function centreForHug(label: Instance?)
	if label and label:IsA("TextLabel") and label.Size.X.Scale > 0 then
		local shift = 0.5 - label.AnchorPoint.X
		local position, size = label.Position, label.Size
		label.Position = UDim2.new(
			position.X.Scale + size.X.Scale * shift,
			position.X.Offset + size.X.Offset * shift,
			position.Y.Scale,
			position.Y.Offset
		)
		label.AnchorPoint = Vector2.new(0.5, label.AnchorPoint.Y)
	end
end

local function playLevelUp(data: { [string]: any }): number
	local big = MOMENTS.Big
	Sfx.Play("LevelUp")
	releaseSoon()
	local m = momentPart("LevelUp")
	if not m then
		return 0
	end
	local title = m:FindFirstChild("Title")
	local line = m:FindFirstChild("RewardLine")
	local gold, gems = data.levelGold or 0, data.levelGems or 0
	centreForHug(title)
	UIKit.SetText(title, string.format(COPY.Level, data.levelTo))
	UIKit.SetTextGradient(title, big.TitleGradient)
	RewardFx.CountText(line, 0, gold, function(shown: number): string
		return string.format(COPY.LevelReward, WalletDisplay.Price("HubGold", shown), gems)
	end)
	m.Visible = true
	local seconds = META.UI.LevelUpSeconds
	task.delay(seconds, function()
		m.Visible = false
	end)
	RewardFx.Pop(title, big.PopFromScale)
	RewardFx.PostPulse(big.LevelBloom)
	RewardFx.WorldBurst("LevelUpRing", characterRoot())
	flyCoins(line, "HubGold", gold, big.Coins)
	flyCoins(line, "Gems", gems, big.Coins)
	return seconds
end

-- The share of a Reward's gold that came from the pass, in words. Nil when it paid nothing.
local function passGoldNote(data: { [string]: any }): string?
	local passGold = data.passGold or 0
	if passGold <= 0 then
		return nil
	end
	return string.format(
		COPY.PassBonus,
		META.Products.Passes.Gold2x.Name,
		WalletDisplay.Price("HubGold", passGold)
	)
end

local function fillToast(m: Instance, data: { [string]: any })
	local function line(name: string, text: string)
		local row = m:FindFirstChild(name)
		UIKit.SetText(row and row:FindFirstChild("Text"), text)
	end
	local bonus = data.bonusGold or 0
	local bonusRow = m:FindFirstChild("BonusLine")
	local notes: { string } = {}
	if bonus > 0 then
		table.insert(notes, string.format(COPY.FirstWin, WalletDisplay.Price("HubGold", bonus)))
	end
	local passNote = passGoldNote(data)
	if passNote then
		table.insert(notes, passNote)
	end
	line("GoldLine", "+" .. WalletDisplay.Price("HubGold", data.gold or 0))
	line("XpLine", string.format("+%d XP", data.xp or 0))
	line("BonusLine", table.concat(notes, "   "))
	if bonusRow and bonusRow:IsA("GuiObject") then
		bonusRow.Visible = #notes > 0
	end
end

-- A Reward in the hub. Seen on the Victory or Defeated moment already, it is a quiet toast;
-- otherwise, as for a player eliminated before the match ended, a Medium moment.
local function playHubReward(data: { [string]: any })
	local gold = data.gold or 0
	local leveled = (data.levelTo or 0) > (data.levelFrom or 0)
	queueHub(function()
		if data.ShownAtEnd then
			Sfx.Play("BuyGold")
			showFor("RewardToast", META.UI.ToastSeconds, function(m)
				fillToast(m, data)
				flyCoins(m, "HubGold", gold, MOMENTS.Medium.Coins)
			end)
			if not leveled then
				releaseSoon()
			end
			return META.UI.CountSeconds
		end
		local subtitle =
			string.format("+%s   +%d XP", WalletDisplay.Price("HubGold", gold), data.xp or 0)
		local note = passGoldNote(data)
		return playMedium({
			Title = COPY.MatchRewards,
			Subtitle = if note then subtitle .. "   " .. note else subtitle,
			Icon = Theme.CurrencyIcons.HubGold,
			Sound = "BuyGold",
			Currency = "HubGold",
			Gain = gold,
			KeepHold = leveled,
		})
	end)
	if leveled then
		queueHub(function()
			return playLevelUp(data)
		end)
	end
end

-- Play again (Release 3 Wave 2, contract section 3.8) ---------------------------------------------

-- The PlayAgain predicate (contract section 1.1), read at each title, click and return to the hub.
local function playAgainOn(): boolean
	return LOOP.Enabled and LOOP.PlayAgain.Enabled and not broken.PlayAgain
end

-- The current match's mode, kept past the attribute's clearing so a click can name it.
local function rememberMode()
	local mode = player:GetAttribute("Mode")
	if type(mode) == "string" then
		lastMatchMode = mode
	end
end

local function hidePlayAgain()
	playAgainToken += 1
	local button = playAgainShown
	playAgainShown = nil
	if button then
		button.Visible = false
	end
end

-- The fire step. The flag clears first, so a click sends at most one Join. In a match, already queued
-- or switched off it sends nothing, and there is no retry: QueueService validates the mode and
-- rate-limits the request.
local function firePlayAgain()
	local mode = playAgainMode
	playAgainMode = nil
	if type(mode) ~= "string" then
		return
	end
	if player:GetAttribute("Mode") ~= nil or lobbyQueue ~= nil or not playAgainOn() then
		return
	end
	Net.Get("Queue_Request"):FireServer("Join", mode)
	if Config.IsStudio then
		table.insert(playAgainFired, {
			mode = mode,
			inMatch = player:GetAttribute("Mode") ~= nil,
			queued = lobbyQueue ~= nil,
			at = os.clock(),
		})
	end
end

-- The button's click: the flag names the match's mode and the button hides. Already in the hub, the
-- Join goes now; otherwise onModeChanged sends it on the return.
local function onPlayAgainClicked()
	if not playAgainShown then
		return
	end
	if playAgainOn() then
		playAgainMode = lastMatchMode
	end
	hidePlayAgain()
	if player:GetAttribute("Mode") == nil then
		firePlayAgain()
	end
end

-- A moment's button, built on its first show and kept: a kit PriceButton with no icon (Theme.PlayAgain).
local function playAgainButtonFor(m: GuiObject): TextButton
	local existing = playAgainButtons[m]
	if existing and existing.Parent == m then
		return existing
	end
	local button = UIKit.PriceButton(nil, {
		Name = PLAY_AGAIN_NAME,
		Amount = LOOP.PlayAgain.Label,
		IconKey = "",
		State = PLAY_AGAIN.State,
		Studs = PLAY_AGAIN.Studs,
		Visible = false,
		ZIndex = PLAY_AGAIN.ZIndex,
	})
	-- A visible Modal button frees a mouse the match camera locked, as ClientMain's MenuMouse does, so
	-- an eliminated player still in first person can click it. Hidden, it frees nothing.
	button.Modal = true
	button.Activated:Connect(onPlayAgainClicked)
	button.Parent = m
	playAgainButtons[m] = button
	return button
end

-- Shows the button on a moment that has just shown, for at most PlayAgain.ShowSeconds and never past
-- the moment's own seconds. Only in a match whose mode the hub queues, so never in Training or in a
-- Studio preview in the hub.
local function showPlayAgain(m: GuiObject, seconds: number)
	rememberMode()
	local mode = lastMatchMode
	local inMatch = player:GetAttribute("Mode") ~= nil
	if not playAgainOn() or not inMatch or mode == nil or not queueModes[mode] then
		return
	end
	hidePlayAgain()
	local button = playAgainButtonFor(m)
	local place = if UIKit.IsPhone() then PLAY_AGAIN.Phone else PLAY_AGAIN.Desk
	button.AnchorPoint = place.AnchorPoint
	button.Position = place.Position
	button.Size = place.Size
	UIKit.SetPrice(button, LOOP.PlayAgain.Label, "")
	button.Visible = true
	playAgainShown = button
	local token = playAgainToken
	task.delay(math.min(LOOP.PlayAgain.ShowSeconds, seconds), function()
		if token == playAgainToken then
			hidePlayAgain()
		end
	end)
end

-- The hub's queues, from the Lobby_Snapshot QueueService sends every player each
-- QueueRefreshInterval: the modes a click may name, and whether this player is queued already.
local function onLobbySnapshot(info: unknown)
	if type(info) ~= "table" then
		return
	end
	local snapshot = info :: { [string]: any }
	local modes: { [string]: true } = {}
	if type(snapshot.Modes) == "table" then
		for _, row in snapshot.Modes do
			if type(row) == "table" and type(row.Id) == "string" then
				modes[row.Id] = true
			end
		end
	end
	queueModes = modes
	lobbyQueue = if type(snapshot.MyQueue) == "string" then snapshot.MyQueue else nil
end

local function hideEndMoments()
	endToken += 1
	endMoment = nil
	hidePlayAgain()
	for _, name in { "Victory", "Defeated" } do
		local m = momentPart(name)
		if m then
			m.Visible = false
		end
	end
end

-- The same staging for Victory and Defeated: the dim fades in and the title pops.
local function stageEnd(m: GuiObject)
	local dim = m:FindFirstChild("Dim")
	if dim and dim:IsA("GuiObject") then
		local rest = dimRests[dim] or dim.BackgroundTransparency
		dimRests[dim] = rest
		dim.BackgroundTransparency = 1
		TweenService:Create(dim, Theme.Motion.Settle.Info, { BackgroundTransparency = rest }):Play()
	end
	RewardFx.Pop(m:FindFirstChild("Title"), MOMENTS.Big.PopFromScale)
	m.Visible = true
end

local function showLine(m: GuiObject, name: string, visible: boolean): Instance?
	local line = m:FindFirstChild(name)
	if line and line:IsA("GuiObject") then
		line.Visible = visible
	end
	return line
end

-- The gold and XP lines count up once the Reward is here, whichever arrives first.
local function fillEndLines()
	local m = endMoment
	local data = endReward
	if not m or not data or data.ShownAtEnd then
		return
	end
	data.ShownAtEnd = true
	local gold = math.floor(data.gold or 0)
	local goldLine = showLine(m, "GoldLine", true)
	local xpLine = showLine(m, "XpLine", true)
	RewardFx.CountText(goldLine, 0, gold, function(shown: number): string
		return "+" .. WalletDisplay.Price("HubGold", shown)
	end)
	RewardFx.CountText(xpLine, 0, math.floor(data.xp or 0), function(shown: number): string
		return string.format("+%d XP", shown)
	end)
	if m.Name == "Victory" then
		flyCoins(goldLine, "HubGold", gold, MOMENTS.Big.Coins)
	end
end

-- The match-end title. False when the moment is missing, so the caller can keep it on screen.
function Rewards.ShowEnd(title: string): boolean
	local spec = MH.EndTitles[title]
	local m = if spec then momentPart(spec.Moment) else nil
	if not spec or not m then
		return false
	end
	hideEndMoments()
	endMoment = m
	local big = MOMENTS.Big
	local celebrate = spec.Moment == "Victory"
	local label = m:FindFirstChild("Title")
	if celebrate then
		centreForHug(label)
	end
	UIKit.SetText(label, spec.Title)
	if celebrate then
		UIKit.SetTextGradient(label, big.TitleGradient)
		RewardFx.PostPulse(big.VictoryBloom)
		RewardFx.WorldBurst("Confetti", characterRoot())
	end
	showLine(m, "GoldLine", false)
	showLine(m, "XpLine", false)
	stageEnd(m)
	AnimationPlayer.Celebrate(celebrate)
	Sfx.Play(spec.Sound)
	if endReward and os.clock() - endRewardAt <= MH.RewardWaitSeconds then
		fillEndLines()
	end
	local token = endToken
	task.delay(MH.EndMomentSeconds, function()
		if token == endToken then
			m.Visible = false
			endMoment = nil
		end
	end)
	showPlayAgain(m, MH.EndMomentSeconds)
	return true
end

-- An elimination title for the seconds before the lobby. False for any other title, and for a
-- headline that only means a respawn in this mode, so a respawning death never reads as defeat.
function Rewards.ShowEliminated(headline: string, subtitle: string?): boolean
	local respawns = MH.RespawnTitles[tostring(player:GetAttribute("Mode"))]
	local isOut = MH.EliminateTitles[headline] and not (respawns and respawns[headline])
	local m = if isOut then momentPart("Defeated") else nil
	if not m then
		return false
	end
	hideEndMoments()
	UIKit.SetText(m:FindFirstChild("Title"), headline)
	UIKit.SetText(showLine(m, "GoldLine", true), subtitle or "")
	UIKit.SetText(showLine(m, "XpLine", true), COPY.RewardsLater)
	stageEnd(m)
	AnimationPlayer.Celebrate(false)
	Sfx.Play("Defeat")
	local token = endToken
	task.delay(Config.Match.EliminateDelay, function()
		if token == endToken then
			m.Visible = false
		end
	end)
	showPlayAgain(m, Config.Match.EliminateDelay)
	return true
end

function Rewards.PopKill(final: boolean)
	local small = MOMENTS.Small
	RewardFx.PopText(
		momentPart("PopLayer"),
		if final then COPY.FinalKill else COPY.Kill,
		if final then small.FinalKillGradient else small.KillGradient
	)
end

function Rewards.PopBed()
	RewardFx.PopText(momentPart("PopLayer"), COPY.Bed, MOMENTS.Small.BedGradient)
end

local function onReward(data: { [string]: any })
	Sfx.Play("CoinTick")
	WalletDisplay.HoldMinus({
		HubGold = (data.gold or 0) + (data.levelGold or 0),
		Gems = data.levelGems or 0,
	})
	if player:GetAttribute("Mode") ~= nil then
		endReward = data
		endRewardAt = os.clock()
		fillEndLines()
		table.insert(pendingRewards, data)
	else
		playHubReward(data)
	end
end

local function offerOf(offerId: string): any
	for _, offer in META.Store.Rotation do
		if offer.OfferId == offerId then
			return offer
		end
	end
	return nil
end

-- A bundle's line: its Gems (none for a pack of items only), then the items it owns.
local function packContents(gems: number, owns: { string }): string
	local parts: { string } = {}
	if gems > 0 then
		table.insert(parts, string.format(COPY.PackGems, gems))
	end
	for _, id in owns do
		local row = META.Cosmetics.Rows[id]
		if row then
			table.insert(parts, row.Name)
		end
	end
	return table.concat(parts, ", ")
end

-- A Class Kit's line: its outfit and title, then "the <Class> class" for each class this buy added.
local function kitContents(owns: any, classes: any): string
	local parts: { string } = {}
	for _, id in if type(owns) == "table" then owns else {} do
		local row = META.Cosmetics.Rows[id]
		if row then
			table.insert(parts, row.Name)
		end
	end
	for _, classId in if type(classes) == "table" then classes else {} do
		local row = META.Classes.Rows[classId]
		if row then
			table.insert(parts, string.format(KIT_COPY.ToastClass, row.Name))
		end
	end
	return table.concat(parts, ", ")
end

-- A refusal's notice. Short of Gems for a Class Kit, it says how many more.
local function errorText(data: { [string]: any }): string
	if
		data.code == "funds"
		and data.currency == GEMS_ID
		and type(data.short) == "number"
		and data.short > 0
	then
		return string.format(KIT_COPY.ShortGems, data.short)
	end
	return ERROR_TEXT[data.code] or "Not right now"
end

-- "Bought" carries a Class Kit bought for Gems, an offer, an upgrade, a pass, or a pack with its Gems and any items it
-- owns.
local function onBought(data: { [string]: any })
	if data.classKit then
		local pack = META.Products.Packs[data.classKit]
		queueMedium({
			Title = if pack then pack.Name else tostring(data.classKit),
			Subtitle = kitContents(data.owns, data.classes),
			Icon = if pack and pack.ClassId then "Class_" .. pack.ClassId else nil,
			Sound = "BuyGems",
			Currency = GEMS_ID,
			Spend = if type(data.spend) == "number" then data.spend else nil,
		})
	elseif data.offerId then
		local row = META.Cosmetics.Rows[data.offerId]
		local offer = offerOf(data.offerId)
		-- Slice 12: a Workshop sale names its own currency and spend (StoreService), which can differ from the
		-- weekly rotation's row for the same id; every other Bought keeps the rotation's.
		local workshop = data.workshop == true
		local currency = if workshop and type(data.currency) == "string"
			then data.currency
			elseif offer then offer.Currency
			else nil
		local spend = if workshop and type(data.spend) == "number"
			then data.spend
			elseif offer then offer.Price
			else nil
		queueMedium({
			Title = if row then row.Name else tostring(data.offerId),
			Icon = "Cos_" .. tostring(data.offerId),
			Sound = if currency == "Gems" then "BuyGems" else "BuyGold",
			Currency = currency,
			Spend = spend,
		})
	elseif data.upgradeId then
		local row = META.Upgrades.Rows[data.upgradeId]
		queueMedium({
			Title = string.format(
				COPY.UpgradeLevel,
				if row then row.Name else tostring(data.upgradeId),
				data.level or 0
			),
			Icon = "Upgrade_" .. tostring(data.upgradeId),
			Sound = "BuyGold",
			Currency = "HubGold",
			Spend = if row then row.Costs[data.level or 0] else nil,
		})
	elseif data.pass then
		local pass = META.Products.Passes[data.pass]
		queueMedium({
			Title = if pass then pass.Name else tostring(data.pass),
			Subtitle = if pass then pass.Desc else nil,
			Icon = if pass then pass.IconKey else nil,
			Sound = "BuyGems",
		})
	else
		local gems = data.gems or 0
		local pack = META.Products.Packs[data.key]
		local owns = data.owns
		queueMedium({
			Title = if pack and owns then pack.Name else string.format(COPY.PackGems, gems),
			Subtitle = if owns then packContents(gems, owns) else nil,
			Icon = Theme.CurrencyIcons.Gems,
			Sound = "BuyGems",
			Currency = "Gems",
			Gain = gems,
		})
	end
end

local function onUnlocked(data: { [string]: any })
	local row = META.Classes.Rows[data.classId]
	local unlock = if row then row.Unlock else nil
	local currency = if unlock and unlock.Kind == "Gold"
		then "HubGold"
		elseif unlock and unlock.Kind == "Gems" then "Gems"
		else nil
	queueMedium({
		Title = string.format(COPY.Unlocked, if row then row.Name else "Class"),
		Subtitle = if row then row.Desc else nil,
		Icon = "Class_" .. tostring(data.classId),
		Sound = "BuyGold",
		Currency = currency,
		Spend = if currency and unlock then unlock.Amount else nil,
	})
end

local function onClaimed(data: { [string]: any })
	local item = if data.own then META.Cosmetics.Rows[data.own] else nil
	queueMedium({
		Title = COPY.IndexReward,
		Subtitle = if data.gems
			then string.format(COPY.PackGems, data.gems)
			elseif item then item.Name
			else nil,
		Icon = if item then "Cos_" .. item.Id else Theme.CurrencyIcons.Gems,
		Sound = "BuyGems",
		Currency = if data.gems then "Gems" else nil,
		Gain = data.gems,
	})
end

local function onResult(kind: string, data: { [string]: any })
	if kind == "Roll" then
		if player:GetAttribute("Mode") ~= nil and not oldRollPath then
			-- A match started under this roll. It waits for the return, like a reveal a match cut off.
			table.insert(missedRolls, data)
			WalletDisplay.Release()
		else
			startReveal(data, false)
		end
	elseif kind == "BigRoll" then
		if current and data.name == player.DisplayName then
			table.insert(heldBigRolls, data)
		else
			announce(data)
		end
	elseif kind == "Reward" then
		onReward(data)
	elseif kind == "Bought" then
		onBought(data)
	elseif kind == "Unlocked" then
		onUnlocked(data)
	elseif kind == "Claimed" then
		onClaimed(data)
	elseif kind == "PassPending" then
		notice(COPY.PassPending, nil)
	elseif kind == "Error" then
		Sfx.Play("Deny")
		notice(errorText(data), nil)
		if not current then
			WalletDisplay.Release() -- the Open that froze the wallet was refused
		end
	end
end

local function onModeChanged()
	if player:GetAttribute("Mode") ~= nil then
		rememberMode()
		if current then
			closeReveal()
		end
		endReward = nil
	else
		hideEndMoments()
		local waiting = pendingRewards
		pendingRewards = {}
		for _, data in waiting do
			playHubReward(data)
		end
		flushMissedRolls()
		pumpHub()
		firePlayAgain()
	end
end

local function previewEnd(title: string)
	Rewards.ShowEnd(title)
	endReward = table.clone(MOMENTS.PreviewReward)
	endRewardAt = os.clock()
	fillEndLines()
end

local MOMENT_PREVIEWS: { [string]: () -> () } = {
	Victory = function()
		previewEnd("VICTORY!")
	end,
	Defeat = function()
		previewEnd("GAME OVER")
	end,
	Eliminated = function()
		Rewards.ShowEliminated("ELIMINATED", "Your bed was destroyed.")
	end,
	LevelUp = function()
		queueHub(function()
			return playLevelUp(MOMENTS.PreviewReward)
		end)
	end,
	Reward = function()
		onReward(table.clone(MOMENTS.PreviewReward))
	end,
	Medium = function()
		onUnlocked({ classId = META.Classes.Order[1] })
	end,
	MediumItem = function()
		queueMedium({ Title = "Preview", Subtitle = "Crown", Icon = "Cos_Head_Crown" })
	end,
	Kill = function()
		Rewards.PopKill(false)
	end,
	FinalKill = function()
		Rewards.PopKill(true)
	end,
	Bed = Rewards.PopBed,
}

-- A reveal with a real item. Nil, with a warning, for a crate or rarity that does not exist.
local function previewRoll(
	crateId: string,
	rarity: string,
	duplicate: boolean,
	itemId: string?
): { [string]: any }?
	local crate = META.Crates.Rows[crateId]
	local chosen: any = if itemId then META.Cosmetics.Rows[itemId] else nil
	local rarityId = if chosen then chosen.Rarity else rarity
	if not crate or not REVEAL.Rarities[rarityId] then
		warn("[Rewards] preview needs <crateId>:<rarity>, got " .. crateId .. ":" .. rarityId)
		return nil
	end
	if not chosen then
		for _, row in META.Cosmetics.List do
			if row.Rarity == rarityId and (not chosen or table.find(row.Crates, crateId)) then
				chosen = row
			end
		end
	end
	if not chosen then
		warn("[Rewards] no item of rarity " .. rarityId)
		return nil
	end
	return {
		crateId = crateId,
		itemId = chosen.Id,
		rarity = rarityId,
		duplicate = duplicate,
		refund = crate.Refund[rarityId] or 0,
		currency = crate.Currency,
	}
end

local function playPreview()
	local value = player:GetAttribute(PREVIEW_ATTRIBUTE)
	if type(value) ~= "string" or value == "" then
		return
	end
	player:SetAttribute(PREVIEW_ATTRIBUTE, nil)
	local previewMoment = MOMENT_PREVIEWS[value]
	if previewMoment then
		previewMoment()
		return
	end
	local parts = string.split(value, ":")
	local item = if parts[4] and parts[4] ~= "" then parts[4] else nil
	local roll = previewRoll(parts[1], tostring(parts[2]), parts[3] == "dup", item)
	if roll then
		startReveal(roll, true)
	end
end

-- Studio only (Controllers.CutsceneProbe): the reveal's own paths, on a clock the probe turns.
function Rewards._TestApi(): { [string]: any }
	assert(Config.IsStudio, "Rewards._TestApi runs in Studio only")
	return {
		SetProbe = function(manual: boolean, throwAt: number?)
			probeRun.Manual = manual
			probeRun.ThrowAt = throwAt
		end,
		Preview = function(
			crateId: string,
			rarity: string,
			duplicate: boolean,
			item: string?
		): boolean
			local roll = previewRoll(crateId, rarity, duplicate, item)
			if roll then
				startReveal(roll, true)
			end
			local r = current
			return r ~= nil and r.Cutscene
		end,
		Close = closeReveal,
		Skip = function()
			local r = current
			if r and not r.Ended then
				enterEnd(r, true, false)
			end
		end,
		Current = function(): any
			return current
		end,
		Moment = function(): any
			return moment
		end,
		Missed = function(): number
			return #missedRolls
		end,
		OldRollPath = function(on: boolean)
			oldRollPath = on
		end,
	}
end

-- Studio only (C171's PlayAgain mark, contract section 3.8). command: nil or "state" only answers,
-- "press" runs the shown button's own click, "clear" empties the log and the last press, and "break"
-- with a boolean is the mark's control: no button, no Join, and the flag cleared. The answer is JSON
-- for MetaHarness's clientEvidence.
function Rewards._PlayAgainFired(command: string?, arg: any?): string
	assert(Config.IsStudio, "Rewards._PlayAgainFired is Studio only")
	if command == "press" then
		local shown = playAgainShown ~= nil
		playAgainPressed = shown
		if shown then
			onPlayAgainClicked()
		end
	elseif command == "clear" then
		table.clear(playAgainFired)
		playAgainPressed = nil
	elseif command == "break" then
		broken.PlayAgain = if arg then true else nil
		playAgainMode = nil
		hidePlayAgain()
	end
	return HttpService:JSONEncode({
		id = PLAY_AGAIN_EVIDENCE,
		shown = playAgainShown ~= nil,
		pressed = playAgainPressed,
		pending = playAgainMode,
		mode = lastMatchMode,
		broken = broken.PlayAgain == true,
		fired = playAgainFired,
	})
end

local function preloadArt()
	local probes: { Instance } = {}
	for _, key in PRELOADED_ART do
		local image = Theme.Art[key]
		if image and image ~= "" then
			local probe = Instance.new("ImageLabel")
			probe.Image = image
			table.insert(probes, probe)
		end
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, probes)
	for _, probe in probes do
		probe:Destroy()
	end
end

local function saveRest(name: string)
	local inst = guiPart(name)
	if inst then
		rests[name] = inst.Position
	end
end

local function bindMoment(root: GuiObject)
	moment = root
	root.Active = true
	root.InputBegan:Connect(onTap)
	local dim = guiPart("Dim")
	if dim then
		dim.Active = true
		dim.InputBegan:Connect(onTap)
	end
	for _, name in { "Crate", "Item", "WearButton", "NiceButton" } do
		saveRest(name)
	end
	local itemGlow = imagePart("ItemGlow")
	itemGlowRest = if itemGlow then itemGlow.ImageTransparency else 0
	pool = RewardFx.NewPool(guiPart("Sparkles"))
	UIKit.SetButtonState(guiPart("WearButton"), "Normal")
	UIKit.SetButtonState(guiPart("NiceButton"), "Owned")
	local nice = guiPart("NiceButton")
	if nice and nice:IsA("GuiButton") then
		nice.Activated:Connect(closeReveal)
	end
	local wear = guiPart("WearButton")
	if wear and wear:IsA("GuiButton") then
		wear.Activated:Connect(function()
			local r = current
			if r and not r.Preview then
				Net.Get("Locker_Equip"):FireServer(r.Row.Slot, r.Row.Id)
			end
			closeReveal()
		end)
	end
end

-- momentsGui: PlayerGui.Moments. showNotice and showBanner: MetaUI's Notice line and its one
-- top-centre banner slot, which RewardToast shares. hideHud: hides the HUD and panels for the cutscene.
-- revealOpen: a reveal is up or gone, for the menu state that frees the mouse.
function Rewards.Init(
	momentsGui: Instance?,
	showNotice: (string, Color3?) -> (),
	showBanner: (string, number, (Instance) -> ()) -> (),
	hideHud: ((boolean) -> ())?,
	revealOpen: ((boolean) -> ())?
)
	notice = showNotice
	showFor = showBanner
	if hideHud then
		setHudHidden = hideHud
	end
	if revealOpen then
		setRevealOpen = revealOpen
	end
	momentsRoot = momentsGui
	flyPool = RewardFx.NewPool(momentsGui and momentsGui:FindFirstChild("FlyLayer"))
	if momentsGui and RewardFx.IsLowEnd() then
		for _, inst in momentsGui:GetDescendants() do
			if inst:IsA("ImageLabel") and inst.Name == "Rays" then
				UIKit.SpinRays(inst).Stop()
			end
		end
	end
	local root = momentsGui and momentsGui:FindFirstChild("CrateReveal")
	if root and root:IsA("GuiObject") then
		bindMoment(root)
	else
		warnOnce("Moments.CrateReveal")
	end
	Meta.Result:Connect(onResult)
	player:GetAttributeChangedSignal("Mode"):Connect(onModeChanged)
	if ChestCutscene then
		UserInputService.InputBegan:Connect(onCutsceneKey)
	end
	if Config.IsStudio then
		player:GetAttributeChangedSignal(PREVIEW_ATTRIBUTE):Connect(playPreview)
	end
	task.spawn(Sfx.Preload)
	task.spawn(preloadArt)
	if ChestCutscene then
		task.spawn(ChestCutscene.Preload)
	end
	-- Play again's view of the hub's queues. Spawned, so a slow remote never holds up or breaks the
	-- rest of Init.
	task.spawn(function()
		Net.Get("Lobby_Snapshot").OnClientEvent:Connect(onLobbySnapshot)
	end)
	if Config.IsStudio and not script:FindFirstChild(PLAY_AGAIN_HOOK) then
		local hook = Instance.new("BindableFunction")
		hook.Name = PLAY_AGAIN_HOOK
		hook.OnInvoke = function(command: unknown, arg: unknown): string
			return Rewards._PlayAgainFired(if type(command) == "string" then command else nil, arg)
		end
		hook.Parent = script
	end
end

return Rewards
