-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50g (Edit): the real strings the Drop 4 labels show, read
-- from Content's Source text (an Edit-mode require can return a stale table), one line per key, first match in the file.
local src = game:GetService("ReplicatedStorage").Shared.Config.Content.Source
local lines = string.split(src, "\n")
local keys = {
	"EventLeft", "EventSoon", "MarkerCountdown", "MarkerNow", "MarkerSoon", "ButtonPrizePlant", "ButtonTend", "ButtonTended", "TendNext", "TendCount",
	"ButtonFace", "PrizeBannerPlanted", "PrizeBannerPlantedDetail", "PrizeBannerTend", "PrizeBannerMedal", "MedalNext", "DonePrizeTend", "FaceTitle",
	"TabSeason", "SeasonTitle", "SeasonFinale", "SeasonDaysLeft", "SeasonDayLeft", "SeasonClosed", "ResultDetail", "ResultEntry", "PrizeWeight",
	"PrizeDays", "PrizeDay", "PrizeReady", "PrizeNone", "PrizeWaiting", "EventLook", "WeekEncore", "StallUntil", "StallNew", "WeekNext", "RaceEnds",
	"RaceYou", "RaceOut", "PrizeRaceYou", "WeekRaceNote", "SeasonFinale", "StallMoonHint", "FloatLbs",
}
local out = {}
for _, key in keys do
	local found = false
	for i, line in lines do
		if string.match(line, "^%s*" .. key .. "%s*=") then
			table.insert(out, string.format("%4d  %s", i, string.gsub(line, "^%s+", "")))
			found = true
			break
		end
	end
	if not found then table.insert(out, "     MISSING key " .. key) end
end
-- the medal rows and the fair events' display names
for i, line in lines do
	if string.find(line, "displayName", 1, true) and (string.find(line, "Medal", 1, true) or string.find(line, "Bronze", 1, true) or string.find(line, "Champion", 1, true) or string.find(line, "Golden Hour", 1, true) or string.find(line, "Lantern Night", 1, true) or string.find(line, "Harvest Moon", 1, true) or string.find(line, "First Frost", 1, true)) then
		table.insert(out, string.format("%4d  %s", i, string.gsub(line, "^%s+", "")))
	end
end
return table.concat(out, "\n")
