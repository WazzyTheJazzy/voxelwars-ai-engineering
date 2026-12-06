-- d41-135-play-lock-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; execute_luau with datamodel_type "Server"; READ ONLY; no place assert: it writes nothing)
-- Whose play session is running when Edit is refused ("Edit datamodel is not available in Play mode"): the ServerStorage attributes (the lock and the Dev settings) and the players present. It ran twice, the second
-- time with the shorter text below (the first also listed the player names and the server time): once found "DevPlayLock=luau-scripter 1792198167" (the luau-scripter's session; mine waited), once
-- "DevPlayLock=roblox-playtester 1792201135 ... DevSeasonClock=1792670400" (the roblox-playtester's).
local out = {}
for k, v in game:GetService("ServerStorage"):GetAttributes() do
	table.insert(out, k .. "=" .. string.sub(tostring(v), 1, 60))
end
return "os.time " .. os.time() .. "; ServerStorage attributes: " .. (if #out == 0 then "none" else table.concat(out, ", "))
