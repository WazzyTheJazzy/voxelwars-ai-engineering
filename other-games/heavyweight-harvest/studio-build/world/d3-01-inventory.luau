assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-01-inventory.luau (Edit, read-only; Game Master tooling, Drop 3 D.2): the world inventory the Drop 3 swap's
-- round trip is checked against. The MCP cuts a result at 100,000 characters, so it returns one page per call:
--   { page, pages, meta, entries }, with entries packed into pages of at most PAGE_CHARS characters.
--   meta:     { at, layout, mapCount, terrainCells, lighting{...}, atmosphere{...}, serverStorage[names] }
--   entries:  [ [path, class, pivot|0, size|0, tags|0, attrs|0], ... ] for every instance under Workspace.Map,
--             depth first. path = names joined by "/" from "Map" (a sibling sharing its name gets "#k", k >= 2,
--             in GetChildren order); pivot = 12 CFrame components (position 3 dp, rotation 5 dp) for PVInstances;
--             size = BasePart.Size (3 dp); tags = CollectionService tags; attrs = attributes with typed values.
-- Run PAGE = 1, then 2 .. pages; join with `node tools/d3-inventory.mjs assemble <out.json> <page files>` and compare
-- runs with `node tools/d3-inventory.mjs compare <a.json> <b.json>`. The Drop 2 baseline is world/d3-drop2-inventory.json.
local PAGE = 1
local PAGE_CHARS = 90000
local PAD_TO = 95000 -- trailing spaces (valid JSON) so even a short last page is over the MCP's inline limit and lands in a file
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")

local function r(n: number, dp: number): number
	local m = 10 ^ dp
	return math.floor(n * m + 0.5) / m
end

local function cframe(cf: CFrame): { number }
	local c = { cf:GetComponents() }
	local out = table.create(12)
	for i, v in c do
		out[i] = r(v, if i <= 3 then 3 else 5)
	end
	return out
end

local function value(v: any): any
	local t = typeof(v)
	if t == "number" or t == "string" or t == "boolean" then
		return v
	elseif t == "Vector3" then
		return { V3 = { r(v.X, 3), r(v.Y, 3), r(v.Z, 3) } }
	elseif t == "CFrame" then
		return { CF = cframe(v) }
	elseif t == "Color3" then
		return { C3 = { r(v.R, 4), r(v.G, 4), r(v.B, 4) } }
	elseif t == "Vector2" then
		return { V2 = { r(v.X, 3), r(v.Y, 3) } }
	elseif t == "EnumItem" then
		return { E = tostring(v) }
	else
		return { T = t, S = tostring(v) }
	end
end

local entries = {}
local function walk(inst: Instance, path: string)
	local seen: { [string]: number } = {}
	for _, child in inst:GetChildren() do
		local n = (seen[child.Name] or 0) + 1
		seen[child.Name] = n
		local childPath = path .. "/" .. child.Name .. (if n > 1 then "#" .. n else "")
		local pivot: any = 0
		if child:IsA("PVInstance") then
			pivot = cframe((child :: PVInstance):GetPivot())
		end
		local size: any = 0
		if child:IsA("BasePart") then
			local s = (child :: BasePart).Size
			size = { r(s.X, 3), r(s.Y, 3), r(s.Z, 3) }
		end
		local tags: any = CollectionService:GetTags(child)
		if #tags == 0 then
			tags = 0
		else
			table.sort(tags)
		end
		local attrs: any = 0
		local raw = child:GetAttributes()
		if next(raw) ~= nil then
			attrs = {}
			for k, v in raw do
				attrs[k] = value(v)
			end
		end
		table.insert(entries, { childPath, child.ClassName, pivot, size, tags, attrs })
		walk(child, childPath)
	end
end
walk(workspace.Map, "Map")

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
local serverStorage = {}
for _, child in game:GetService("ServerStorage"):GetChildren() do
	table.insert(serverStorage, child.Name .. ":" .. child.ClassName)
end
table.sort(serverStorage)

local meta = HttpService:JSONEncode({
	at = DateTime.now():ToIsoDate(),
	layout = workspace.Map:GetAttribute("Layout") or "none",
	mapCount = #entries,
	terrainCells = workspace.Terrain:CountCells(),
	lighting = {
		ClockTime = r(Lighting.ClockTime, 3),
		Brightness = r(Lighting.Brightness, 3),
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		GeographicLatitude = Lighting.GeographicLatitude,
	},
	atmosphere = if atmosphere
		then {
			Density = r(atmosphere.Density, 4),
			Offset = r(atmosphere.Offset, 4),
			Haze = r(atmosphere.Haze, 4),
			Glare = r(atmosphere.Glare, 4),
			Color = value(atmosphere.Color),
			Decay = value(atmosphere.Decay),
		}
		else 0,
	serverStorage = serverStorage,
})

local pages, current, size = {}, {}, 0
for _, entry in entries do
	local text = HttpService:JSONEncode(entry)
	if size + #text + 1 > PAGE_CHARS and #current > 0 then
		table.insert(pages, current)
		current, size = {}, 0
	end
	table.insert(current, text)
	size += #text + 1
end
table.insert(pages, current)
assert(PAGE >= 1 and PAGE <= #pages, "PAGE out of range: 1.." .. #pages)
local body = string.format('{"page":%d,"pages":%d,"meta":%s,"entries":[%s]}', PAGE, #pages, meta, table.concat(pages[PAGE], ","))
return body .. string.rep(" ", math.max(0, PAD_TO - #body))
