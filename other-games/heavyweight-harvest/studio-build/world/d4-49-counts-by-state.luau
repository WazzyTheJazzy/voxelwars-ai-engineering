assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-49-counts-by-state.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; READ ONLY apart from the dressing it switches; needs _G.D4Install)
-- Part counts (and the tag census) in each dressing state SeasonService will produce: preopen (the build's final state), open, halloween, after. Ends back in "preopen".
-- Caps: Map 880 (task), Hub 200 (B8), FestivalField 75 (architecture). The architecture planned 824 for the worst state.
local D = _G.D4Install
assert(D, "run d4-90-install first")
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local map = workspace.Map
local function n(root: Instance): number
	local c = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			c += 1
		end
	end
	return c
end
local out = {}
local worst = 0
for _, st in { "preopen", "open", "halloween", "after", "preopen" } do
	local line = D.dress(st)
	local pk = SS:FindFirstChild("SeasonParked")
	local pn, pp = 0, 0
	if pk then
		for _, c in pk:GetChildren() do
			pn += 1
			pp += n(c)
		end
	end
	local tagsInStorage = 0
	for _, d in SS:GetDescendants() do
		if #CS:GetTags(d) > 0 then
			tagsInStorage += 1
		end
	end
	local total, hub, ff = n(map), n(map.Hub), n(map.FestivalField)
	worst = math.max(worst, total)
	table.insert(out, string.format("%-9s Map %d (cap 880%s), Hub %d (cap 200%s), FestivalField %d (cap 75%s); parked %d pieces / %d parts; SeasonalDecor tags %d, PrizeBed %d; tags under ServerStorage %d; %s", st, total, if total <= 880 then " ok" else " OVER", hub, if hub <= 200 then " ok" else " OVER", ff, if ff <= 75 then " ok" else " OVER", pn, pp, #CS:GetTagged("SeasonalDecor"), #CS:GetTagged("PrizeBed"), tagsInStorage, line))
end
table.insert(out, `worst state Map {worst} (architecture planned 824, task cap 880)`)
return table.concat(out, "\n")
