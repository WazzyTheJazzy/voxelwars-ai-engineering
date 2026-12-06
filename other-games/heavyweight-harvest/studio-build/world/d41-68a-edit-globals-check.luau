assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-68a-edit-globals-check.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- Which of the proof and install helpers live in this Studio session's Edit VM (_G), the ServerStorage children, the play lock and the dressing's parked count, before the round trip (the VM had lost _G.D4Inv).
local inv = (_G :: any).D4Inv
local d = (_G :: any).D4Install
local lines = {}
table.insert(lines, "_G.D4Inv: " .. tostring(inv ~= nil) .. (if inv then " (snapshots: " .. (function() local t = {} for k in inv.snapshots do table.insert(t, k) end return table.concat(t, ",") end)() .. ")" else ""))
table.insert(lines, "_G.D4Install: " .. tostring(d ~= nil) .. (if d then (" retired(): " .. tostring(select(1, d.retired()))) else ""))
table.insert(lines, "_G.D41Install: " .. tostring((_G :: any).D41Install ~= nil))
local ss = game:GetService("ServerStorage")
local names = {}
for _, c in ss:GetChildren() do table.insert(names, c.Name .. ":" .. c.ClassName) end
table.sort(names)
table.insert(lines, "ServerStorage: " .. table.concat(names, ", "))
table.insert(lines, "DevPlayLock: " .. tostring(ss:GetAttribute("DevPlayLock")))
local lay = workspace.Map:GetAttribute("Layout")
table.insert(lines, "Map Layout attr: " .. tostring(lay))
local parked = ss:FindFirstChild("SeasonParked")
table.insert(lines, "SeasonParked children: " .. (parked and #parked:GetChildren() or -1))
return table.concat(lines, "\n")
