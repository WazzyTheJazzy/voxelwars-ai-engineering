assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-122-grower-sizes-finale-read.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; Edit via execute_luau; READ ONLY)
-- How big the growers' giants get: d41-110 for the card clock (Sat 21 Nov 12:00 UTC) and the Field clock, plus the last second before the finale (finaleAt - 1, Sat 28 Nov 17:59:59 UTC) and the finale's day
-- start (Sat 28 Nov 00:00 UTC): every FairFolk row with a bed, FolkRules.growerLbs, SeasonCalendar.prizeDiameter and the giant's height (the PumpkinPreview template is 6.5 tall at diameter 7, so height = 6.5 / 7 x
-- diameter) against the Prize bed's room (24 studs of soil, 2 studs kept free each side: 20). The shared modules are pure, so requiring them in Edit changes nothing.
local RS = game:GetService("ReplicatedStorage")
local Content = require(RS.Shared.Config.Content)
local FolkRules = require(RS.Shared.FolkRules)
local SeasonCalendar = require(RS.Shared.SeasonCalendar)
local row = Content.Seasons[1]
local CLOCKS = {
	{ "Field clock, Tue 10 Nov 12:00", 1794312000 },
	{ "Card clock, Sat 21 Nov 12:00", 1795262400 },
	{ "Sat 28 Nov 00:00 UTC (the finale's day starts)", 1795824000 },
	{ "finaleAt - 1, Sat 28 Nov 17:59:59 UTC", row.finaleAt - 1 },
}
local out = {}
for _, c in CLOCKS do
	local line = { c[1] .. " (" .. c[2] .. "):" }
	for _, person in Content.FairFolk do
		if person.bed > 0 then
			local w = FolkRules.growerLbs(person, row, c[2])
			local d = SeasonCalendar.prizeDiameter(w.lbs)
			table.insert(line, string.format("%s %.0f lbs %.1f wide %.1f tall (medal %d)", person.id, w.lbs, d, d * 6.5 / 7, SeasonCalendar.medalFor(w.lbs)))
		end
	end
	table.insert(out, table.concat(line, "; "))
end
return table.concat(out, "\n")
