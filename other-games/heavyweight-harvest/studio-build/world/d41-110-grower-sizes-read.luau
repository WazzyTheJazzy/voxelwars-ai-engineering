assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-110-grower-sizes-read.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; Edit via execute_luau; READ ONLY)
-- What the growers' giants will be at the two card clocks, before any play session: for every FairFolk row with a bed, FolkRules.growerLbs at each clock (planted, tend days, lbs), the medal tier and the
-- giant's diameter in studs (SeasonCalendar.prizeDiameter; GrowerBeds scales the PumpkinPreview template by that over Balance.Visual.TemplateDiameterStuds), with the bed's soil position and the sign's.
-- The shared modules are pure (they read no clock and touch no Instance), so requiring them in Edit changes nothing.
local RS = game:GetService("ReplicatedStorage")
local Balance = require(RS.Shared.Config.Balance)
local Content = require(RS.Shared.Config.Content)
local FolkRules = require(RS.Shared.FolkRules)
local SeasonCalendar = require(RS.Shared.SeasonCalendar)
local CLOCKS = { { "Field (Tue 10 Nov 12:00 UTC)", 1794312000 }, { "Finale (Sat 21 Nov 12:00 UTC)", 1795262400 } }
local row = Content.Seasons[1]
local out = {}
table.insert(out, string.format("season %s: openAt %d, finaleAt %d; template diameter %.1f studs", row.displayName, row.openAt, row.finaleAt, Balance.Visual.TemplateDiameterStuds))
local beds = {}
for _, b in game:GetService("CollectionService"):GetTagged(Content.Tags.PrizeBed) do
	beds[b:GetAttribute(Content.Attributes.BedIndex)] = b
end
for _, c in CLOCKS do
	table.insert(out, c[1] .. " clock " .. c[2] .. " (days since open " .. string.format("%.2f", (c[2] - row.openAt) / 86400) .. "):")
	for _, person in Content.FairFolk do
		if person.bed > 0 then
			local w = FolkRules.growerLbs(person, row, c[2])
			local bed = beds[person.bed]
			local soil = bed and bed:FindFirstChild("Soil") :: BasePart?
			local sign = bed and bed:FindFirstChild("BedSign") :: BasePart?
			local medal = SeasonCalendar.medalFor(w.lbs)
			table.insert(out, string.format("  %-6s bed %d  planted %s, tendDays %d, lbs %.0f, medal %d, diameter %.1f studs; soil (%.0f, %.1f, %.0f) top y %.1f; sign (%.0f, %.1f, %.0f) look (%.0f, %.0f)",
				person.id, person.bed, tostring(w.planted), w.tendDays, w.lbs, medal, SeasonCalendar.prizeDiameter(w.lbs),
				if soil then soil.Position.X else 0, if soil then soil.Position.Y else 0, if soil then soil.Position.Z else 0, if soil then soil.Position.Y + soil.Size.Y / 2 else 0,
				if sign then sign.Position.X else 0, if sign then sign.Position.Y else 0, if sign then sign.Position.Z else 0,
				if sign then sign.CFrame.LookVector.X else 0, if sign then sign.CFrame.LookVector.Z else 0))
		end
	end
end
return table.concat(out, "\n")
