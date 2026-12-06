-- d41-160-wait-for-lock.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau; READ ONLY): wait (at most 50 s) until ServerStorage.DevPlayLock is gone or older than 600 s, then say what it is.
-- Used while the roblox-playtester's sessions held the lock (its lock was re-set 1792200524, 1792200710, 1792200946 and 1792201135): it changes nothing, and the lock protocol says to wait, not to take the place over.
local SS = game:GetService("ServerStorage")
local t0 = os.clock()
local function free(): boolean
	local lock = SS:GetAttribute("DevPlayLock")
	if type(lock) ~= "string" then
		return true
	end
	local t = tonumber(string.match(lock, "(%d+)%s*$"))
	return t ~= nil and os.time() - t >= 600
end
while not free() and os.clock() - t0 < 50 do
	task.wait(1)
end
local attrs = {}
for k, v in SS:GetAttributes() do
	table.insert(attrs, k .. "=" .. string.sub(tostring(v), 1, 40))
end
return "os.time " .. os.time() .. "; free " .. tostring(free()) .. "; ServerStorage attrs: " .. table.concat(attrs, ", ") .. "; running " .. tostring(game:GetService("RunService"):IsRunning())
