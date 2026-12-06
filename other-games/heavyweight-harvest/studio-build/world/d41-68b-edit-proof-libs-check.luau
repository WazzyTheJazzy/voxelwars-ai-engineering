assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-68b-edit-proof-libs-check.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- Is _G.D41 (the proof libraries d41-30, d41-32, d41-35) still loaded in this Edit VM, what does it hold, and which WB* leftovers are in Workspace.
local g = _G :: any
local D41 = g.D41
local out = { "D41: " .. tostring(D41 ~= nil) }
if D41 then
	local keys = {}
	for k in D41 do table.insert(keys, tostring(k)) end
	table.sort(keys)
	table.insert(out, "keys: " .. table.concat(keys, " "))
	table.insert(out, "marks: " .. tostring(D41.marks ~= nil) .. " order: " .. tostring(D41.markOrder and #D41.markOrder))
end
table.insert(out, "D4Install.dress: " .. tostring(g.D4Install and g.D4Install.dress ~= nil))
table.insert(out, "WB141Scratch: " .. tostring(workspace:FindFirstChild("WB141Scratch") ~= nil) .. ", WB141Test: " .. tostring(workspace:FindFirstChild("WB141Test") ~= nil) .. ", WB141Build: " .. tostring(workspace:FindFirstChild("WB141Build") ~= nil))
for _, c in workspace:GetChildren() do
	if string.sub(c.Name, 1, 2) == "WB" then table.insert(out, "workspace child " .. c.Name .. " " .. c.ClassName) end
end
return table.concat(out, "\n")
