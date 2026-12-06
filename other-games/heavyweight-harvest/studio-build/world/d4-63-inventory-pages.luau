assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-63-inventory-pages.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109; Edit, READ ONLY)
-- world/d3-01-inventory.luau as a function that takes the WHOLE snapshot in one pass and keeps its pages in memory, so a round trip can be undo -> snapshot -> apply inside ONE call
-- (the Drop 4 world is shared with the experience-designer now: the undone state is on screen for about a second, not for the five calls that one page per call would need),
-- and every page of a snapshot comes from the same instant (the page files can never disagree about mapCount).
--   _G.D4Inv.take(name)       walks Workspace.Map once (the d3-01 format: [path, class, pivot|0, size|0, tags|0, attrs|0] for every instance), packs the pages (at most 90,000 characters
--                             of entries, padded with spaces to 95,000 so that the MCP always returns them as a file) and keeps them under _G.D4Inv.snapshots[name]; returns "<name>: <entries> entries, <pages> pages"
--   _G.D4Inv.page(name, k)    page k of that snapshot, exactly what d3-01 returns for PAGE = k: join the page files with `node tools/d3-inventory.mjs assemble` and compare with
--                             `node tools/d3-inventory.mjs compare`
local PAGE_CHARS = 90000
local PAD_TO = 95000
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

local D4Inv: any = { snapshots = {} }

function D4Inv.take(name: string): string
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
	local bodies = {}
	for k, p in pages do
		local body = string.format('{"page":%d,"pages":%d,"meta":%s,"entries":[%s]}', k, #pages, meta, table.concat(p, ","))
		table.insert(bodies, body .. string.rep(" ", math.max(0, PAD_TO - #body)))
	end
	D4Inv.snapshots[name] = bodies
	return string.format("%s: %d entries, %d pages, layout %s", name, #entries, #bodies, tostring(workspace.Map:GetAttribute("Layout")))
end

function D4Inv.page(name: string, k: number): string
	local s = assert(D4Inv.snapshots[name], "no snapshot " .. name)
	return assert(s[k], "snapshot " .. name .. " has " .. #s .. " pages")
end

;(_G :: any).D4Inv = D4Inv
local t0 = os.clock()
local res = D4Inv.take("patched")
return string.format("loaded _G.D4Inv (take, page, snapshots); a first snapshot of the patched applied world took %.2f s: %s", os.clock() - t0, res)
