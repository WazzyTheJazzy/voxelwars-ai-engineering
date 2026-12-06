-- d41-148-time-and-lock-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY): the clock, the next weigh-off boundaries and the lock. It ran several times (to
-- time the ceremony session and to see whether another agent held the lock); the text below is the first run's with the boundaries; the later runs printed only the first line, the lock and "running".
-- (The same file name also covers the one-line variants: "return os.time ... lock ... running" and the one that listed ServerStorage's attribute names.)
local SS = game:GetService("ServerStorage")
local now = os.time()
local out = { "os.time " .. now .. " (" .. os.date("!%a %d %b %H:%M:%S", now) .. " UTC)" }
local lock = SS:GetAttribute("DevPlayLock")
table.insert(out, "lock " .. tostring(lock))
local attrs = {}
for k, v in SS:GetAttributes() do
	table.insert(attrs, k)
end
table.insert(out, "ServerStorage attributes: " .. (if #attrs == 0 then "none" else table.concat(attrs, ", ")))
local first = math.floor((now - 150) / 600) * 600 + 150 + 600
for i = 0, 2 do
	local t = first + 600 * i
	table.insert(out, string.format("boundary %d (%s UTC) in %d s", t, os.date("!%H:%M:%S", t), t - now))
end
return table.concat(out, "\n")
