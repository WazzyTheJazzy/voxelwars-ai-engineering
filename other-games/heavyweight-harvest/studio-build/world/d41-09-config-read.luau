assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-09-config-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- What Balance.NpcAnimations holds in the live place and whether the scripter's Folk and Loading rows exist yet (the five tracks of the template play test).
local out = {}
local cfg = game.ReplicatedStorage.Shared.Config
for _, c in cfg:GetChildren() do table.insert(out, c.Name .. " (" .. c.ClassName .. ")" .. (c:IsA("LuaSourceContainer") and (" " .. #c.Source .. " bytes") or "")) end
local src = cfg.Balance.Source
local s, e = src:find("NpcAnimations = {", 1, true)
table.insert(out, "NpcAnimations block: " .. src:sub(s, s + 260))
local fs, fe = src:find("Folk = {", 1, true)
table.insert(out, "Folk block found: " .. tostring(fs ~= nil))
if fs then table.insert(out, src:sub(fs, fs + 1800)) end
local ls = src:find("Loading = {", 1, true)
table.insert(out, "Loading block found: " .. tostring(ls ~= nil))
local ws = src:find("WalkAnim", 1, true)
table.insert(out, "WalkAnim mentioned: " .. tostring(ws ~= nil))
return table.concat(out, "\n")
