assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-51-lock-check.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The shared-session facts before a play session: ServerStorage.DevPlayLock (set and how old), every Dev* attribute on ServerStorage / ReplicatedStorage / ReplicatedFirst / Workspace / Lighting,
-- what ReplicatedFirst, StarterGui and ServerScriptService hold now (other builders are at work), the script count.
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local out = {}
local lock = SS:GetAttribute("DevPlayLock")
table.insert(out, "DevPlayLock = " .. tostring(lock) .. (if type(lock) == "string" then (function() local t = tonumber(string.match(lock, "(%d+)%s*$")) return if t then string.format(" (age %d s; os.time %d)", os.time() - t, os.time()) else "" end)() else ""))
for _, inst in { SS, RS, game:GetService("ReplicatedFirst"), workspace, game:GetService("Lighting"), game:GetService("StarterGui"), game:GetService("StarterPlayer") } do
	local list = {}
	for k, v in inst:GetAttributes() do
		table.insert(list, k .. "=" .. tostring(v))
	end
	table.insert(out, inst.Name .. " attributes: " .. (if #list == 0 then "none" else table.concat(list, ", ")))
end
local function kids(inst: Instance, depth: number, prefix: string)
	for _, c in inst:GetChildren() do
		table.insert(out, prefix .. c.Name .. " (" .. c.ClassName .. ")")
		if depth > 1 then
			kids(c, depth - 1, prefix .. "  ")
		end
	end
end
table.insert(out, "ReplicatedFirst:")
kids(game:GetService("ReplicatedFirst"), 1, "  ")
table.insert(out, "ReplicatedStorage.Assets:")
kids(RS.Assets, 1, "  ")
table.insert(out, "ReplicatedStorage.Shared:")
kids(RS.Shared, 1, "  ")
local n = 0
for _, d in game:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		n += 1
	end
end
table.insert(out, "scripts in the place: " .. n)
return table.concat(out, "\n")
