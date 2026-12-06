assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-92-roundtrip-digest.luau (world-builder, giant-pumpkin v2 Drop 4.1.2, report 194b; Edit via execute_luau; READ ONLY; needs _G.D4Inv (world/d4-63-inventory-pages.luau) with a snapshot taken)
-- A bucketed canonical digest of a D4Inv snapshot, so that a round trip (world/d5-91-roundtrip.luau) is compared with the baseline (world/d5-01-baseline.json) WITHOUT reading the five pages of 95,000
-- characters back through the tool result (about 150,000 tokens): the 4,257 entries come back as 67 numbers.
--   1  d5-91 (or its two halves): D4Inv.take("undone") on the undone world
--   2  return _G.D4Inv.digest("undone", 64)       -> "<n> entries; first <path>; last <path>; bucket 64: h1,h2,..." and the meta (terrainCells, lighting, atmosphere, layout)
--   3  node tools/d5-inv-digest.mjs world/d5-01-baseline.json 64     -> the same line for the baseline; EQUAL when the two lists of bucket hashes are the same and the meta fields d3-inventory.mjs
--      compares (terrainCells, lighting, atmosphere) are the same
--   4  a differing bucket b covers the sorted indexes (b-1)*64+1 .. b*64: return _G.D4Inv.range("undone", from, to) and `node tools/d5-inv-digest.mjs <file> --range from to` list "index:path:hash", and
--      _G.D4Inv.entry("undone", path) returns the one entry as JSON
-- The canonical text of an entry is path|class|pivot|size|tags|attributes with every number printed with 5 decimals (-0 as 0), table keys sorted, strings in quotes; its hash is djb2 (32 bit); entries are
-- sorted by path (byte order) so that a different child order inside a parent cannot differ; a bucket hash is the djb2 of the comma-joined entry hashes. The snapshot rounds positions to 3 decimals
-- and rotations to 5 before this, so two snapshots of the same world print the same; d3-inventory.mjs compare allows 0.001 on positions, so EQUAL here implies EQUAL there (a bucket that differs is then
-- looked at entry by entry with the tolerance). Run in report 194b: the undone world of stage A (26 pieces with A30) = d5-01-baseline.json, 67 of 67 buckets, 4257 entries, terrain cells 1513198.
local I: any = (_G :: any).D4Inv
assert(I, "load world/d4-63-inventory-pages.luau first")
local HttpService = game:GetService("HttpService")
local function fmt(n: number): string
	local s = string.format("%.5f", n)
	if s == "-0.00000" then
		s = "0.00000"
	end
	return s
end
local function canon(x: any): string
	local t = typeof(x)
	if t == "number" then
		return fmt(x)
	elseif t == "string" then
		return '"' .. x .. '"'
	elseif t == "boolean" then
		return if x then "true" else "false"
	elseif t == "table" then
		if #x > 0 then
			local parts = {}
			for i, v in x do
				parts[i] = canon(v)
			end
			return "[" .. table.concat(parts, ",") .. "]"
		end
		local keys = {}
		for k in x do
			table.insert(keys, k)
		end
		table.sort(keys)
		local parts = {}
		for _, k in keys do
			table.insert(parts, k .. ":" .. canon(x[k]))
		end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return "?" .. t
end
local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end
I.sorted = {}
I.hashes = {}
function I.digest(name: string, bucket: number): string
	local bodies = assert(I.snapshots[name], "no snapshot " .. name)
	local entries, meta = {}, nil
	for _, body in bodies do
		local page = HttpService:JSONDecode(body)
		meta = meta or page.meta
		for _, e in page.entries do
			table.insert(entries, e)
		end
	end
	table.sort(entries, function(a, b)
		return a[1] < b[1]
	end)
	local hashes = table.create(#entries)
	for i, e in entries do
		hashes[i] = djb2(e[1] .. "|" .. e[2] .. "|" .. canon(e[3]) .. "|" .. canon(e[4]) .. "|" .. canon(e[5]) .. "|" .. canon(e[6]))
	end
	I.sorted[name] = entries
	I.hashes[name] = hashes
	local buckets = {}
	for b = 1, math.ceil(#hashes / bucket) do
		local parts = {}
		for i = (b - 1) * bucket + 1, math.min(b * bucket, #hashes) do
			table.insert(parts, tostring(hashes[i]))
		end
		table.insert(buckets, djb2(table.concat(parts, ",")))
	end
	return `{#entries} entries; first {entries[1][1]}; last {entries[#entries][1]}; bucket {bucket}: {table.concat(buckets, ",")}\nmeta {HttpService:JSONEncode(meta)}`
end
function I.range(name: string, a: number, b: number): string
	local entries, hashes = I.sorted[name], I.hashes[name]
	local out = {}
	for i = a, math.min(b, #entries) do
		table.insert(out, `{i}:{entries[i][1]}:{hashes[i]}`)
	end
	return table.concat(out, "\n")
end
function I.entry(name: string, path: string): string
	for _, e in I.sorted[name] do
		if e[1] == path then
			return HttpService:JSONEncode(e)
		end
	end
	return "no entry " .. path
end
return "D4Inv digest helpers loaded: digest(name, bucket), range(name, from, to), entry(name, path)"
