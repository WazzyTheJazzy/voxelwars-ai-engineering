assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-99c-dressing-counts-125.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau): Map BaseParts in each dressing state (preopen, open, halloween, after), ending in preopen.
-- Result (with the three blockers): preopen 827, open 827, halloween 838, after 827 (824, 824, 835, 824 before this follow-up).
local D = (_G :: any).D4Install
local map = workspace.Map
local function partsIn(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local out = {}
local ok, err = pcall(function()
	for _, state in { "preopen", "open", "halloween", "after", "preopen" } do
		local line = D.dress(state):split("\n")[1]
		task.wait()
		table.insert(out, `{line}: Map BaseParts {partsIn(map)}`)
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
	D.dress("preopen")
end
table.insert(out, "ends in: " .. D.dress("preopen"):split("\n")[1] .. `; Map BaseParts {partsIn(map)}; blockers {map.FairPaths.TrailFence_North.Parent.Name}/{map.FestivalField.TrailFence_PrizeBoardPost.Parent.Name} still in place`)
return table.concat(out, "\n")
