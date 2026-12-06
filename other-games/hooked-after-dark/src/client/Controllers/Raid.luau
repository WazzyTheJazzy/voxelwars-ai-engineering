--[[
	Raid (client) — the LURKER RAID HUD.
	Tap / click / Space (or the big PULL button) to pull. Pulls are batched and sent 5x a second
	(the server caps everyone at RAID_MAX_PULLS_PER_SECOND). During a THRASH: LET GO!
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local UI = require(script.Parent.UI)

local Raid = {}
Raid.pending = 0
Raid.sent = 0
Raid.pull = function() end -- defined below

local new, label, button, corner = UI.new, UI.label, UI.button, UI.corner
local frame = UI.scaled(new("Frame", {
	Name = "RaidFrame",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 170),
	Size = UDim2.fromOffset(460, 92),
	BackgroundColor3 = Color3.fromRGB(40, 10, 20),
	BackgroundTransparency = 0.1,
	Visible = false,
	Parent = UI.hud,
}, { corner(14), new("UIStroke", { Color = Color3.fromRGB(255, 80, 80), Thickness = 3 }) }))
local title = label({ Name = "RaidTitle", Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 4), Font = Enum.Font.FredokaOne, Text = "🦑 LURKER RAID", Parent = frame })
UI.rainbow(title)
local back = new("Frame", { Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 38), BackgroundColor3 = Color3.fromRGB(20, 20, 30), Parent = frame }, { corner(8) })
local fill = new("Frame", { Name = "RaidHP", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(230, 60, 80), BorderSizePixel = 0, Parent = back }, { corner(8) })
local hpText = label({ Name = "RaidHPText", Size = UDim2.fromScale(1, 1), Font = Enum.Font.FredokaOne, Text = "", ZIndex = 3, Parent = back })
local info = label({ Name = "RaidInfo", Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 68), Text = "", Parent = frame })
local pullButton = UI.scaled(button({
	Name = "RaidPull",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -150),
	Size = UDim2.fromOffset(240, 90),
	BackgroundColor3 = Color3.fromRGB(230, 60, 80),
	Text = "PULL!",
	Visible = false,
	Parent = UI.hud,
}, function()
	Raid.pull()
end))
local letGo = UI.scaled(label({ Name = "RaidLetGo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(600, 90), Font = Enum.Font.FredokaOne, Text = "✋ LET GO! IT'S THRASHING!", TextColor3 = Color3.fromRGB(255, 80, 80), Visible = false, Parent = UI.fx }))
new("UIStroke", { Thickness = 4, Parent = letGo })

local function attr(name: string): any
	return ReplicatedStorage:GetAttribute(name)
end

function Raid.active(): boolean
	return attr("RaidState") == "active"
end

function Raid.thrashing(): boolean
	return (attr("RaidThrash") or 0) > workspace:GetServerTimeNow()
end

local pullTimes: { number } = {}
function Raid.pull()
	if not Raid.active() then
		return
	end
	-- local cap matches the server's
	local now = os.clock()
	while pullTimes[1] and now - pullTimes[1] > 1 do
		table.remove(pullTimes, 1)
	end
	if #pullTimes >= Config.RAID_MAX_PULLS_PER_SECOND then
		return
	end
	table.insert(pullTimes, now)
	Raid.pending += 1
	local sc = pullButton:FindFirstChild("AutoScale")
	if sc and sc:IsA("UIScale") then
		sc.Scale = UI.scale * 0.92
		task.delay(0.06, function()
			sc.Scale = UI.scale
		end)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not Raid.active() then
		return
	end
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA or ((input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not processed) then
		Raid.pull()
	end
end)

-- send batches + draw
task.spawn(function()
	while true do
		task.wait(0.2)
		local st = attr("RaidState") or "idle"
		if Raid.pending > 0 and st == "active" then
			Remotes.RaidPull:FireServer(Raid.pending)
			Raid.sent += Raid.pending
		end
		Raid.pending = 0
		local showing = st == "warning" or st == "active"
		frame.Visible = showing
		pullButton.Visible = st == "active"
		letGo.Visible = st == "active" and Raid.thrashing()
		if st == "warning" then
			title.Text = "🦑 THE LURKER IS RISING…"
			hpText.Text = "Get ready to PULL in " .. UI.fmtTime((attr("RaidEnds") or 0) - workspace:GetServerTimeNow())
			fill.Size = UDim2.fromScale(1, 1)
			info.Text = "Every line in the lake just went taut!"
		elseif st == "active" then
			local hp, maxHp = attr("RaidHP") or 0, math.max(1, attr("RaidMaxHP") or 1)
			fill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
			title.Text = "🦑 LURKER RAID — PULL TOGETHER!"
			hpText.Text = Formulas.short(hp) .. " / " .. Formulas.short(maxHp)
			info.Text = "⏱ " .. UI.fmtTime((attr("RaidEnds") or 0) - workspace:GetServerTimeNow()) .. "   ·   your pulls: " .. Raid.sent
		end
		if not showing then
			Raid.sent = 0
		end
	end
end)

Remotes.RaidResult.OnClientEvent:Connect(function(won: boolean, r: any)
	if won and r.coins then
		UI.banner(string.format("🎉 RAID WON! +$%s, +%d Golden Bait%s", Formulas.short(r.coins), r.bait or 0, if r.fish then (" and a " .. r.fish .. "!!") else ""), Color3.fromRGB(120, 255, 140), 8)
	elseif won then
		UI.banner("🎉 The server won the raid — pull at least " .. Config.RAID_MIN_PULLS .. " times next time to get loot!", Color3.fromRGB(255, 220, 120), 6)
	else
		UI.banner(if (r.lost or 0) > 0 then ("🦷 The Lurker won and swallowed your " .. r.lost .. " unsold fish!") else "🦷 The Lurker got away this time…", Color3.fromRGB(255, 90, 90), 6)
	end
end)

return Raid
