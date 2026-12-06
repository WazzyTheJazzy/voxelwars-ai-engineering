assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 E1 identity (execute_luau, datamodel_type "Edit"; READ ONLY, writes nothing). Every script in
-- the place against the expected build by dot path, bytes and djb2 (the mirror manifest's hash, over
-- the same services as tools/mirror/dump-scripts.luau), the djb2 sum, the ProcessReceipt assignment
-- sites and AgentHelpers. BUILD "v723": live v723 = mirror 2748546, 55 scripts (Part 1, and the
-- revert check; rebased from v586 by GM decision 40). BUILD "d42": the same with the two reviewed Drop 4.2 drafts.
local BUILD = "v723" -- set before the run: "v723" or "d42"
local V723: { [string]: { number } } = {
	["ReplicatedFirst.LoadingScreen"] = { 45104, 3558936368 },
	["ReplicatedStorage.Shared.CatRules"] = { 41344, 2796896091 },
	["ReplicatedStorage.Shared.Config.Balance"] = { 36648, 4000302063 },
	["ReplicatedStorage.Shared.Config.Content"] = { 91557, 3848063940 },
	["ReplicatedStorage.Shared.Config.Portraits"] = { 5305, 8393003 },
	["ReplicatedStorage.Shared.Config.Products"] = { 2647, 540110262 },
	["ReplicatedStorage.Shared.ContestRound"] = { 3281, 3020373265 },
	["ReplicatedStorage.Shared.DayMath"] = { 495, 3223637575 },
	["ReplicatedStorage.Shared.FairShowcase"] = { 17988, 2069741887 },
	["ReplicatedStorage.Shared.FolkRules"] = { 32544, 1148332473 },
	["ReplicatedStorage.Shared.PumpkinLook"] = { 8529, 551947920 },
	["ReplicatedStorage.Shared.RibbonLadder"] = { 4978, 1401989421 },
	["ReplicatedStorage.Shared.SeasonCalendar"] = { 19901, 3155146619 },
	["ServerScriptService.Main"] = { 15885, 3332333289 },
	["ServerScriptService.Services.Analytics"] = { 8430, 2328443870 },
	["ServerScriptService.Services.ContestService"] = { 22449, 2922100486 },
	["ServerScriptService.Services.GardenService"] = { 71354, 2614855040 },
	["ServerScriptService.Services.MonetizationService"] = { 14080, 2016259987 },
	["ServerScriptService.Services.PlayerData"] = { 48877, 2945280752 },
	["ServerScriptService.Services.PlayerSchema"] = { 6543, 2905333482 },
	["ServerScriptService.Services.RateLimiter"] = { 1124, 2139290368 },
	["ServerScriptService.Services.SeasonService"] = { 52626, 2246448272 },
	["ServerScriptService.Services.ShopSecrets"] = { 411, 3512674738 },
	["ServerScriptService.Services.ShopService"] = { 16728, 789195402 },
	["ServerScriptService.Services.StageService"] = { 26256, 821190310 },
	["ServerScriptService.Services.StandingsService"] = { 33337, 516322520 },
	["StarterPlayer.StarterPlayerScripts.Client.ActionBubble"] = { 58181, 3243313750 },
	["StarterPlayer.StarterPlayerScripts.Client.ButtonFeel"] = { 4341, 4053985030 },
	["StarterPlayer.StarterPlayerScripts.Client.ClientState"] = { 42569, 892149810 },
	["StarterPlayer.StarterPlayerScripts.Client.ContestCard"] = { 30779, 2408896751 },
	["StarterPlayer.StarterPlayerScripts.Client.CountrysideLife"] = { 33967, 1518897360 },
	["StarterPlayer.StarterPlayerScripts.Client.FairEvents"] = { 14420, 703181304 },
	["StarterPlayer.StarterPlayerScripts.Client.FairFolk"] = { 69288, 53466083 },
	["StarterPlayer.StarterPlayerScripts.Client.FairLife"] = { 58396, 526752568 },
	["StarterPlayer.StarterPlayerScripts.Client.FolkTalk"] = { 46526, 2779888715 },
	["StarterPlayer.StarterPlayerScripts.Client.Fx"] = { 14196, 4131498329 },
	["StarterPlayer.StarterPlayerScripts.Client.GoalPicker"] = { 25966, 216614226 },
	["StarterPlayer.StarterPlayerScripts.Client.GrowerBeds"] = { 23653, 1456831618 },
	["StarterPlayer.StarterPlayerScripts.Client.Hud"] = { 52928, 270975396 },
	["StarterPlayer.StarterPlayerScripts.Client.Notify"] = { 12190, 873195423 },
	["StarterPlayer.StarterPlayerScripts.Client.PatchView"] = { 27871, 3661511603 },
	["StarterPlayer.StarterPlayerScripts.Client.PlotSigns"] = { 12447, 2204116157 },
	["StarterPlayer.StarterPlayerScripts.Client.Podium"] = { 44032, 332209780 },
	["StarterPlayer.StarterPlayerScripts.Client.RibbonsPage"] = { 7426, 3445521295 },
	["StarterPlayer.StarterPlayerScripts.Client.Satchel"] = { 29045, 481522486 },
	["StarterPlayer.StarterPlayerScripts.Client.Season"] = { 31485, 2762649743 },
	["StarterPlayer.StarterPlayerScripts.Client.SeasonPage"] = { 20225, 1849585167 },
	["StarterPlayer.StarterPlayerScripts.Client.SeedCart"] = { 12627, 1443857106 },
	["StarterPlayer.StarterPlayerScripts.Client.Sfx"] = { 7571, 3766431486 },
	["StarterPlayer.StarterPlayerScripts.Client.Stall"] = { 19695, 3847005642 },
	["StarterPlayer.StarterPlayerScripts.Client.StallCat"] = { 31726, 4141766137 },
	["StarterPlayer.StarterPlayerScripts.Client.Trail"] = { 15497, 1371847917 },
	["StarterPlayer.StarterPlayerScripts.Client.WeighIn"] = { 33870, 1408891025 },
	["StarterPlayer.StarterPlayerScripts.Client.WeighQueue"] = { 10972, 3358594144 },
	["StarterPlayer.StarterPlayerScripts.FairClient"] = { 15789, 3260247166 },
}
local D42: { [string]: { number } } = {
	["ServerScriptService.Services.PlayerSchema"] = { 9233, 2713813554 },
	["ServerScriptService.Services.PlayerData"] = { 49192, 3294303523 },
}
local SUMS = { v723 = 118879002620, d42 = 119036505463 }
local RECEIPT_SITE = "ServerScriptService.Services.MonetizationService"
local SERVICE_NAMES = {
	"Workspace",
	"ReplicatedFirst",
	"ReplicatedStorage",
	"ServerScriptService",
	"ServerStorage",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"Lighting",
	"SoundService",
	"Teams",
	"TextChatService",
	"Chat",
	"MaterialService",
}
assert(SUMS[BUILD] ~= nil, "BUILD must be v723 or d42")

local function djb2(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local expected: { [string]: { number } } = table.clone(V723)
if BUILD == "d42" then
	for path, row in D42 do
		expected[path] = row
	end
end
local found: { [string]: boolean } = {}
local problems: { string } = {}
local receiptSites: { string } = {}
local count, sum = 0, 0
for _, serviceName in SERVICE_NAMES do
	local okService, service = pcall(game.GetService, game, serviceName)
	local okList, descendants = false, nil
	if okService and service then
		okList, descendants = pcall(service.GetDescendants, service)
	end
	if okList then
		for _, inst in descendants do
			if inst:IsA("LuaSourceContainer") then
				local path = inst:GetFullName()
				local okSource, source = pcall(function()
					return inst.Source
				end)
				if string.find(path, "^ServerStorage%.AgentHelpers%.") then
					table.insert(problems, "AgentHelpers present: " .. path)
				elseif not okSource or type(source) ~= "string" then
					table.insert(problems, "unreadable: " .. path)
				else
					local hash = djb2(source)
					count += 1
					sum += hash
					for _ in string.gmatch(source, "ProcessReceipt%s*=[^=]") do
						table.insert(receiptSites, path)
					end
					local row = expected[path]
					if found[path] then
						table.insert(problems, "two scripts at " .. path)
					elseif row == nil then
						table.insert(
							problems,
							"extra: " .. path .. " (" .. #source .. " bytes, djb2 " .. hash .. ")"
						)
					elseif row[1] ~= #source or row[2] ~= hash then
						table.insert(
							problems,
							string.format(
								"differs: %s (%d bytes, djb2 %d; expected %d, %d)",
								path,
								#source,
								hash,
								row[1],
								row[2]
							)
						)
					end
					found[path] = true
				end
			end
		end
	end
end
for path in expected do
	if not found[path] then
		table.insert(problems, "missing: " .. path)
	end
end
table.sort(problems)
local pass = #problems == 0
	and count == 55
	and sum == SUMS[BUILD]
	and #receiptSites == 1
	and receiptSites[1] == RECEIPT_SITE
return string.format(
	"E1 %s: %s | %d scripts, djb2 sum %d (expected %d) | ProcessReceipt assignments %d: %s | %s",
	BUILD,
	if pass then "PASS" else "FAIL",
	count,
	sum,
	SUMS[BUILD],
	#receiptSites,
	table.concat(receiptSites, ", "),
	if #problems == 0 then "no difference" else table.concat(problems, "; ")
)
