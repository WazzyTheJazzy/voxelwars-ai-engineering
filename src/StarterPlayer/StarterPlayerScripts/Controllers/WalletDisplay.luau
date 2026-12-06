--!strict
--[[
	WalletDisplay (client)
	======================
	The wallet numbers a player sees, which can lag the truth while a reward plays. Display only:
	the server's numbers never change here.

	Freeze holds the numbers when Open is pressed, so neither the price nor a refund shows before
	the chest opens. Hold marks that a reveal is really running, and Release lets go at its end,
	counting to the truth. A press the server never answers lets go by itself after
	Theme.Reveal.HoldTimeoutSeconds. While held, MetaUI also holds the CratesPanel re-render, the
	goal line and the HUD badges, because pity and gold in them would give the result away.
	IsAwaitingOpen is narrower than IsHeld: a reward moment also holds the numbers, and that is no
	reason to refuse an Open.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local META = Config.Meta
local FIELDS = { "HubGold", "Gems" }
local WALLET_KEYS: { [string]: string } = { HubGold = "Gold", Gems = "Gems" }

local WalletDisplay = {}

local changed = Instance.new("BindableEvent")
local released = Instance.new("BindableEvent")

WalletDisplay.Changed = changed.Event -- the shown numbers moved
WalletDisplay.Released = released.Event -- the hold ended, so held renders can run

local frozen: { [string]: number }? = nil
local counting: { [string]: number }? = nil
local stopCount: (() -> ())? = nil
local holdToken = 0
local awaitingOpen = false

local function truth(field: string): number
	local value = player:GetAttribute(field)
	return if type(value) == "number" then value else 0
end

-- What to show for a field whose true value is `actual`.
function WalletDisplay.Shown(field: string, actual: number): number
	local held = frozen or counting
	return if held then held[field] or actual else actual
end

function WalletDisplay.IsHeld(): boolean
	return frozen ~= nil
end

-- Open was pressed, and neither a reveal nor a refusal has answered yet.
function WalletDisplay.IsAwaitingOpen(): boolean
	return awaitingOpen
end

function WalletDisplay.Format(amount: number): string
	local digits = tostring(math.floor(amount))
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	return (string.gsub(grouped, "^,", ""))
end

function WalletDisplay.Price(currency: string, amount: number): string
	if currency == "HubGold" then
		return WalletDisplay.Format(amount) .. META.Currencies.Soft.Suffix
	end
	return WalletDisplay.Format(amount) .. " " .. META.Currencies.Premium.DisplayName
end

local function cancelCount()
	if stopCount then
		stopCount()
		stopCount = nil
	end
end

local function startHold()
	if frozen then
		return
	end
	local shown: { [string]: number } = {}
	for _, field in FIELDS do
		shown[field] = WalletDisplay.Shown(field, truth(field))
	end
	cancelCount()
	counting = nil
	frozen = shown
end

-- Runs the numbers from the held values to the truth.
local function countToTruth(from: { [string]: number })
	local motion = Theme.Motion
	local largest = 0
	for _, field in FIELDS do
		largest = math.max(largest, math.abs(truth(field) - from[field]))
	end
	if largest == 0 or RewardFx.IsReducedMotion() then
		changed:Fire()
		return
	end
	local share = math.min(1, largest / Theme.Reveal.CountFullAmount)
	local seconds = motion.Count.Duration
		+ (motion.CountMaxDuration - motion.Count.Duration) * share
	local shown = table.clone(from)
	counting = shown
	stopCount = RewardFx.Drive(seconds, motion.Count, function(alpha)
		for _, field in FIELDS do
			shown[field] = from[field] + (truth(field) - from[field]) * alpha
		end
		changed:Fire()
	end, function()
		counting = nil
		stopCount = nil
		changed:Fire()
	end)
end

function WalletDisplay.Release()
	awaitingOpen = false
	local from = frozen
	if not from then
		return
	end
	holdToken += 1
	frozen = nil
	countToTruth(from)
	released:Fire()
end

-- Open was pressed. Lets go by itself if no reveal takes over.
function WalletDisplay.Freeze()
	awaitingOpen = true
	startHold()
	holdToken += 1
	local token = holdToken
	task.delay(Theme.Reveal.HoldTimeoutSeconds, function()
		if token == holdToken then
			WalletDisplay.Release()
		end
	end)
end

-- A reveal is running: hold until its Release.
function WalletDisplay.Hold()
	awaitingOpen = false
	startHold()
	holdToken += 1
end

-- A reward the truth already includes: the wallet shows it without these amounts until Release, so
-- the count can follow the coins flying in. Already held, the shown numbers already predate it.
function WalletDisplay.HoldMinus(amounts: { [string]: number })
	local wasHeld = frozen ~= nil
	startHold()
	-- An unanswered Open keeps its timer, so a press the server dropped still lets go.
	if not awaitingOpen then
		holdToken += 1
	end
	local held = frozen
	if held and not wasHeld then
		for field, amount in amounts do
			held[field] = math.max(0, (held[field] or 0) - amount)
		end
		changed:Fire()
	end
end

-- Where a refund flies: the wallet pill of an open panel, else the hub wallet.
function WalletDisplay.TargetFor(currency: string): GuiObject?
	local key = WALLET_KEYS[currency]
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not key or not playerGui then
		return nil
	end
	local panels = playerGui:FindFirstChild("HubPanels")
	for _, panel in if panels then panels:GetChildren() else {} do
		if panel:IsA("GuiObject") and panel.Visible and not UIKit.IsLeaving(panel) then
			local bar = panel:FindFirstChild("TitleBar")
			local pills = bar and bar:FindFirstChild("WalletPills")
			local pill = pills and pills:FindFirstChild(key)
			if pill and pill:IsA("GuiObject") then
				return pill
			end
		end
	end
	local hud = playerGui:FindFirstChild("HubHud")
	local wallet = hud and hud:FindFirstChild("Wallet")
	local slot = wallet and wallet:FindFirstChild(key)
	return if slot and slot:IsA("GuiObject") then slot else nil
end

return WalletDisplay
