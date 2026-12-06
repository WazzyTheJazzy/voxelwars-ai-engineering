-- ToastWatch arm (execute_luau, datamodel_type "Client"). Run it with the Shop open, just before the
-- real click on the Kit's GemButton. It returns at once; nothing in it spans the click. It records every
-- show of Moments.MediumBanner (the Kit toast) and Moments.Notice for WATCH_SECONDS, client-only, in the
-- LocalPlayer attribute ToastWatch (JSON). Re-arming replaces the old watcher. It fires nothing.
local KIT = "Builder"
local WATCH_SECONDS = 20
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local moments = gui:WaitForChild("Moments")
local banner = moments:WaitForChild("MediumBanner")
local title = banner:WaitForChild("Title")
local subtitle = banner:WaitForChild("Subtitle")
local notice = moments:FindFirstChild("Notice")
local noticeText = notice and notice:FindFirstChild("Text")
local panels = gui:FindFirstChild("HubPanels")
local shop = panels and panels:FindFirstChild("ShopPanel")
local card = shop and shop:FindFirstChild("KitCard_" .. KIT, true)
local button = card and card:FindFirstChild("GemButton")
local passName = "Pass_ClassKit_" .. KIT
local token = string.format("%.4f", os.clock())
local t0 = os.clock()
local rec = {
	kit = KIT,
	passBefore = player:GetAttribute(passName) == true,
	clickAt = -1,
	passAt = -1,
	shows = {},
	notices = {},
	done = false,
}
local open = nil
local conns = {}

local function now()
	return math.floor((os.clock() - t0) * 100 + 0.5) / 100
end

local function save()
	player:SetAttribute("ToastWatch", HttpService:JSONEncode(rec))
end

local function stop()
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
end

local function live()
	if player:GetAttribute("ToastWatchToken") ~= token then
		stop()
		return false
	end
	return true
end

player:SetAttribute("ToastWatchToken", token)

table.insert(
	conns,
	banner:GetPropertyChangedSignal("Visible"):Connect(function()
		if not live() then
			return
		end
		if banner.Visible then
			open = {
				shownAt = now(),
				title = title.Text,
				subtitle = subtitle.Text,
				matches = string.find(
					string.lower(title.Text),
					string.lower(KIT) .. " kit",
					1,
					true
				) ~= nil,
				shopOpen = shop ~= nil and shop.Visible,
			}
			table.insert(rec.shows, open)
		elseif open then
			open.hiddenAt = now()
			open.lifetime = math.floor((open.hiddenAt - open.shownAt) * 100 + 0.5) / 100
			open = nil
		end
		save()
	end)
)

if notice and notice:IsA("GuiObject") then
	table.insert(
		conns,
		notice:GetPropertyChangedSignal("Visible"):Connect(function()
			if live() and notice.Visible then
				table.insert(rec.notices, {
					shownAt = now(),
					text = if noticeText and noticeText:IsA("TextLabel")
						then noticeText.Text
						else "",
				})
				save()
			end
		end)
	)
end

if button and button:IsA("GuiButton") then
	table.insert(
		conns,
		button.Activated:Connect(function()
			if live() and rec.clickAt < 0 then
				rec.clickAt = now()
				save()
			end
		end)
	)
end

table.insert(
	conns,
	player:GetAttributeChangedSignal(passName):Connect(function()
		if live() and rec.passAt < 0 and player:GetAttribute(passName) == true then
			rec.passAt = now()
			save()
		end
	end)
)

task.delay(WATCH_SECONDS, function()
	if player:GetAttribute("ToastWatchToken") == token then
		rec.done = true
		save()
		player:SetAttribute("ToastWatchToken", nil)
	end
	stop()
end)

save()
return HttpService:JSONEncode({
	armed = true,
	button = button ~= nil,
	shopOpen = shop ~= nil and shop.Visible,
	passBefore = rec.passBefore,
	bannerVisible = banner.Visible,
})
