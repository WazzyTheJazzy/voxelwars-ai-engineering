-- d41-161-season-tuning-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY): the numbers the late-season seed needed: SeasonCalendar.dayGain and extraTendGain for a
-- few tend-days, Balance.Season as JSON and the UTC day numbers of the clocks used (shared modules are pure, so requiring them in Edit changes nothing). Result: dayGain(29) 760, extraTendGain(29) 190, utcDay(1795262400) 20778,
-- utcDay(openAt 1792771200) 20749, Season.ExtraTendGapSeconds 10800, TendsPerDay 4, NeglectLbsPerDay 50, PrizeStudsPerCbrtLb 0.6.
local RS = game:GetService("ReplicatedStorage")
local SeasonCalendar = require(RS.Shared.SeasonCalendar)
local Balance = require(RS.Shared.Config.Balance)
local DayMath = require(RS.Shared.DayMath)
local out = { "os.time " .. os.time() }
for _, k in { 1, 10, 20, 28, 29, 30 } do
	table.insert(out, string.format("dayGain(%d) %d, extraTendGain %d", k, SeasonCalendar.dayGain(k), SeasonCalendar.extraTendGain(k)))
end
table.insert(out, "Season tuning: " .. game:GetService("HttpService"):JSONEncode(Balance.Season))
table.insert(out, "utcDay(1795262400) " .. DayMath.utcDay(1795262400) .. "; utcDay(openAt 1792771200) " .. DayMath.utcDay(1792771200))
return table.concat(out, "\n")
