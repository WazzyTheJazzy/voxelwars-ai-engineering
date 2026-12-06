--[[
	Util — small server helpers: rate limiting, analytics wrappers, notifications.
]]

local Players = game:GetService("Players")
local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Remotes)

local Util = {}

---------------------------------------------------------------------------
-- Rate limiting: every remote handler calls Util.allow(player, "Name", seconds)
-- so exploiters can't spam remotes thousands of times per second.
---------------------------------------------------------------------------
local lastCall: { [Player]: { [string]: number } } = {}

function Util.allow(player: Player, key: string, interval: number): boolean
	local now = os.clock()
	local calls = lastCall[player]
	if not calls then
		calls = {}
		lastCall[player] = calls
	end
	local last = calls[key]
	if last and now - last < interval then
		return false
	end
	calls[key] = now
	return true
end

Players.PlayerRemoving:Connect(function(player)
	lastCall[player] = nil
end)

---------------------------------------------------------------------------
-- Notifications
---------------------------------------------------------------------------
function Util.notify(player: Player, text: string, kind: string?)
	Remotes.Notify:FireClient(player, text, kind or "info")
end

function Util.announce(text: string, color: Color3?)
	Remotes.Announce:FireAllClients(text, color)
end

---------------------------------------------------------------------------
-- Analytics (Creator Dashboard > Analytics). Wrapped in pcall: analytics must never break gameplay.
---------------------------------------------------------------------------
Util.FUNNEL = {
	"Joined",
	"FirstCast",
	"FirstCatch",
	"FirstSell",
	"FirstUpgrade",
}

-- Logs every funnel step up to `step` that hasn't been logged yet for this player.
function Util.funnel(player: Player, data: any, step: number)
	if not data or data.funnel >= step then
		return
	end
	for s = data.funnel + 1, step do
		pcall(function()
			AnalyticsService:LogOnboardingFunnelStepEvent(player, s, Util.FUNNEL[s])
		end)
	end
	data.funnel = step
end

function Util.economy(player: Player, isSource: boolean, amount: number, balance: number, transactionType: Enum.AnalyticsEconomyTransactionType, sku: string)
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			if isSource then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink,
			"Coins",
			amount,
			balance,
			transactionType.Name,
			sku
		)
	end)
end

function Util.custom(player: Player, eventName: string, value: number?)
	pcall(function()
		AnalyticsService:LogCustomEvent(player, eventName, value or 1)
	end)
end

---------------------------------------------------------------------------
-- Character helpers
---------------------------------------------------------------------------
function Util.getRoot(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Is a world position inside a part's box (with padding, and generous vertical range)?
function Util.insidePartXZ(part: BasePart, position: Vector3, pad: number, minY: number, maxY: number): boolean
	local rel = part.CFrame:PointToObjectSpace(position)
	local half = part.Size / 2
	return math.abs(rel.X) <= half.X + pad and math.abs(rel.Z) <= half.Z + pad and rel.Y >= minY and rel.Y <= maxY
end

return Util
