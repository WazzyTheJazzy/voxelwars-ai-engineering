assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-140-lantern-night-clocks-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau; READ ONLY)
-- The Lantern Night clocks for the "Lantern Nights" frames: for the Game Master's 1792973310 (Mon 26 Oct 00:08:30 UTC) and four later Halloween-week evenings, which fair evening runs (SeasonCalendar.fairEvent),
-- whether the Halloween dressing is on, and how big the growers' giants are (FolkRules.growerLbs, SeasonCalendar.prizeDiameter, the height 6.5 / 7 x diameter, the medal). The shared modules are pure, so requiring
-- them in Edit changes nothing.
local RS = game:GetService("ReplicatedStorage")
local Content = require(RS.Shared.Config.Content)
local FolkRules = require(RS.Shared.FolkRules)
local SeasonCalendar = require(RS.Shared.SeasonCalendar)
local row = Content.Seasons[1]
local CLOCKS = {
	{ "the Game Master's clock, Mon 26 Oct 00:08:30", 1792973310 },
	{ "Mon 26 Oct 20:08:30", 1793045310 },
	{ "Fri 30 Oct 12:08:30", 1793362110 },
	{ "Sat 31 Oct 20:08:30", 1793477310 },
	{ "Sun 1 Nov 22:08:30 (the last Lantern Night of the window)", 1793570910 },
}
local out = {}
for _, c in CLOCKS do
	local t = c[2]
	local _, state = SeasonCalendar.seasonAt(t)
	local event = SeasonCalendar.fairEvent(row, t)
	local eventRow = Content.FairEvents[event]
	local line = { string.format("%s (%d, %s UTC): season %s, evening %s, halloween dressing %s;", c[1], t, os.date("!%a %d %b %H:%M:%S", t), tostring(state), if eventRow then eventRow.id else "none", tostring(SeasonCalendar.dressingOn(row, "halloween", t))) }
	for _, person in Content.FairFolk do
		if person.bed > 0 then
			local w = FolkRules.growerLbs(person, row, t)
			local d = SeasonCalendar.prizeDiameter(w.lbs)
			table.insert(line, string.format("%s %.0f lbs %.1f wide %.1f tall (medal %d, face %s);", person.id, w.lbs, d, d * 6.5 / 7, SeasonCalendar.medalFor(w.lbs), tostring(person.face)))
		end
	end
	table.insert(out, table.concat(line, " "))
end
return table.concat(out, "\n")
