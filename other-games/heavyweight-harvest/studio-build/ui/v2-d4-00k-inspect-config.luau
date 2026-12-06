local src = game.ReplicatedStorage.Shared.Config.Portraits.Source
local out = {}
local s = src:find("Prize =", 1, true)
table.insert(out, src:sub(s - 200, s + 1400))
local crops = src:find("porcelain = {", 1, true)
table.insert(out, src:sub(crops, crops + 900))
local bal = game.ReplicatedStorage.Shared.Config.Balance.Source
local a = bal:find("Audio = {", 1, true)
local b = bal:find("} :: { [string]: AudioRow }", a, true)
local audio = bal:sub(a, b)
local keys = {}
for k in audio:gmatch("\n%s+([%w_]+) = {") do table.insert(keys, k) end
table.insert(out, "Audio keys (" .. #keys .. "): " .. table.concat(keys, ", "))
local seasonA = bal:find("Season = {", 1, true)
table.insert(out, seasonA and bal:sub(seasonA, seasonA + 1800) or "no Season table")
return table.concat(out, "\n----\n")
