assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-130-session-end-ads.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau)
-- The end of an ad-capture play session, the very next call after the stop: take off what d41-129 put on ServerStorage (the DevSeasonClock only when it is one of my clocks, the DevSeedJson only when it is my seed
-- or my ceremony seed, the DevPlayLock only when it is mine), list what is left on ServerStorage, scan the other services for Dev attributes and Workspace for WB* leftovers. Edit only: a Studio still in play
-- refuses the call, which is the point (stop play first, never leave a session running).
local MINE_CLOCKS = {
	[1794312000] = "Tue 10 Nov 12:00",
	[1795262400] = "Sat 21 Nov 12:00",
	[1792973310] = "Mon 26 Oct 00:08:30 (Lantern Night)",
}
local MY_SEED = '{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}'
local CEREMONY_PATTERN = '^{"tutorialStep":6,"coins":2000,"goldenDone":true,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000},"slots":{"s1":{"crop":"patch","plantedAt":%d+,"growthSec":60,"accruedAt":%d+}}}$'
local TEND_SEED = '{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000},"season":{"id":1,"startDay":20750,"lbs":14500,"accruedDay":20777,"tendDays":28,"lastTendDay":20777,"tendsToday":1,"lastTendAt":1795183200,"face":0,"finaleAt":0,"finaleLbs":0}}' -- d41-149's (added before the late-season session)
local SS = game:GetService("ServerStorage")
local out = {}
local clock = SS:GetAttribute("DevSeasonClock")
if type(clock) == "number" and MINE_CLOCKS[clock] then
	SS:SetAttribute("DevSeasonClock", nil)
	table.insert(out, "DevSeasonClock " .. clock .. " (" .. MINE_CLOCKS[clock] .. ") removed")
elseif clock ~= nil then
	table.insert(out, "DevSeasonClock " .. tostring(clock) .. " is not mine, left alone")
else
	table.insert(out, "no DevSeasonClock on ServerStorage")
end
local seed = SS:GetAttribute("DevSeedJson")
if seed == MY_SEED then
	SS:SetAttribute("DevSeedJson", nil)
	table.insert(out, "DevSeedJson (my returning-player seed) removed")
elseif seed == TEND_SEED then
	SS:SetAttribute("DevSeedJson", nil)
	table.insert(out, "DevSeedJson (my late-season seed with the planted Prize) removed")
elseif type(seed) == "string" and string.find(seed, CEREMONY_PATTERN) then
	SS:SetAttribute("DevSeedJson", nil)
	table.insert(out, "DevSeedJson (my ceremony seed) removed")
elseif seed ~= nil then
	table.insert(out, "DevSeedJson is not mine, left alone: " .. tostring(seed))
else
	table.insert(out, "no DevSeedJson on ServerStorage")
end
local lock = SS:GetAttribute("DevPlayLock")
if type(lock) == "string" and string.sub(lock, 1, 13) == "world-builder" then
	SS:SetAttribute("DevPlayLock", nil)
	table.insert(out, "play lock cleared (was " .. lock .. ")")
else
	table.insert(out, "play lock is not mine, left alone: " .. tostring(lock))
end
local left = {}
for k, v in SS:GetAttributes() do
	table.insert(left, k .. "=" .. tostring(v))
end
table.insert(out, "ServerStorage attributes now: " .. (if #left == 0 then "none" else table.concat(left, ", ")))
for _, svc in { "Workspace", "ReplicatedStorage", "Lighting", "StarterGui", "StarterPlayer", "ServerScriptService" } do
	local s = game:GetService(svc)
	local devs = {}
	for k in s:GetAttributes() do
		if string.sub(k, 1, 3) == "Dev" then
			table.insert(devs, k)
		end
	end
	if #devs > 0 then
		table.insert(out, svc .. " carries Dev attributes: " .. table.concat(devs, ", "))
	end
end
local stray = {}
for _, c in workspace:GetChildren() do
	if string.sub(c.Name, 1, 2) == "WB" then
		table.insert(stray, c.Name)
	end
end
table.insert(out, "Workspace WB* leftovers: " .. (if #stray == 0 then "none" else table.concat(stray, ", ")))
table.insert(out, "Studio running: " .. tostring(game:GetService("RunService"):IsRunning()))
return table.concat(out, "\n")
