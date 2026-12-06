assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-103-c2-legs-read.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; READ ONLY; needs _G.D41 with the results of the last d41-36 run)
-- The kept results of the d41-36 proof for the board's legs that touch the moved mark C2 (C2>N3, N3>C2, C2>X_C2N3, X_C2N3>C2) and the legs they replace or leave alone (N3>X_C2N3, X_C2N3>N3), in each dressing
-- the proof ran in, with every field the result carries, and the totals per dressing (legs run, failing, worst ratio, longest leg, nearest decor).
local D41: any = (_G :: any).D41
assert(D41 and D41.legResults, "run d41-36 first")
local function fmt(v: any): string
	if typeof(v) == "Vector3" then
		return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
	elseif type(v) == "number" then
		return string.format("%.3f", v)
	elseif type(v) == "table" then
		local n = 0
		for _ in v do
			n += 1
		end
		return "{" .. n .. " entries}"
	end
	return tostring(v)
end
local out = {}
for _, st in { "preopen", "open", "halloween" } do
	local res = D41.legResults[st]
	if not res then
		table.insert(out, st .. ": no kept results")
		continue
	end
	local total, failing, worstRatio, longest, nearest = 0, {}, 0, 0, math.huge
	for id, r in res do
		total += 1
		if r.pass == false or r.ok == false then
			table.insert(failing, id)
		end
		worstRatio = math.max(worstRatio, tonumber(r.ratio) or 0)
		longest = math.max(longest, tonumber(r.len) or tonumber(r.length) or 0)
		if tonumber(r.decor) then
			nearest = math.min(nearest, r.decor)
		end
	end
	table.sort(failing)
	table.insert(out, string.format("%s: %d legs kept, failing [%s], worst ratio %.3f, longest %.1f, nearest decor %.2f", st, total, table.concat(failing, ", "), worstRatio, longest, nearest))
	for _, id in { "C2>N3", "N3>C2", "C2>X_C2N3", "X_C2N3>C2", "N3>X_C2N3", "X_C2N3>N3" } do
		local r = res[id]
		if not r then
			table.insert(out, "  " .. id .. ": not run in this dressing")
		else
			local keys = {}
			for k in r do
				table.insert(keys, tostring(k))
			end
			table.sort(keys)
			local parts = {}
			for _, k in keys do
				table.insert(parts, k .. "=" .. fmt(r[k]))
			end
			table.insert(out, "  " .. id .. ": " .. table.concat(parts, " "))
		end
	end
end
return table.concat(out, "\n")
