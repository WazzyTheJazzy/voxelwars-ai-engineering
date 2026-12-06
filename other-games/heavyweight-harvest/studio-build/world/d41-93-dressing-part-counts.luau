assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-93-dressing-part-counts.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D4Install (d4-90); READ ONLY apart from the dressing, put back and asserted)
-- The Map and Hub BaseParts in each dressing with the 4.1 install applied (it adds no part: the architecture's Part Budget says Map 827, 838 in the Halloween dressing, of 880), and the FolkMark count in each.
local D4: any = (_G :: any).D4Install
assert(D4 and D4.dress, "load d4-90-install first")
local CS = game:GetService("CollectionService")
local function parts(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end
local out = {}
local ok, err = pcall(function()
	for _, st in { "halloween", "open", "preopen" } do
		table.insert(out, D4.dress(st):split("\n")[1])
		task.wait()
		table.insert(out, string.format("  %s: Map %d, Hub %d, FolkMark %d, SeasonParked children %d", st, parts(workspace.Map), parts(workspace.Map.Hub), #CS:GetTagged("FolkMark"), #game:GetService("ServerStorage").SeasonParked:GetChildren()))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
	table.insert(out, D4.dress("preopen"):split("\n")[1])
end
assert(parts(workspace.Map) == 827 and #game:GetService("ServerStorage").SeasonParked:GetChildren() == 14, "the dressing is not back at preopen")
return table.concat(out, "\n")
