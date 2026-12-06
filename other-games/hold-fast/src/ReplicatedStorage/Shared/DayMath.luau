--!strict
-- DayMath [M4]: the pure UTC day helper. It requires nothing and touches no instance or clock.
-- Callers pass only the server's os.time(); no client time is ever used (PlayerData.today adds the
-- Studio-only DevDayOffset).

local SECONDS_PER_DAY = 86400 -- a calendar fact, not a tunable

local DayMath = {}

-- The UTC day number of a Unix time: floor(t / 86400).
function DayMath.utcDay(t: number): number
	return math.floor(t / SECONDS_PER_DAY)
end

return table.freeze(DayMath)
