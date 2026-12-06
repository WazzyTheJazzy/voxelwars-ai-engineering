--!strict
--[[
	MapPrint (Studio only)
	======================
	Fingerprints of Workspace.Map for slice 5's checks, C114 and C115. It requires nothing and changes nothing, so an Edit
	chunk can read the saved place with it and a Server chunk the same during play, and the two compare.
	  Zones(map, runtime?, tidy?)     { [zone] = { parts, hash } }: djb2 over every BasePart's path, class, CFrame and
	                                  Size, sorted
	  Lines(zone, map, skip?)         those lines
	  Contract(map, runtime?, tidy?)  the contract's items as sorted lines: path, class, a part's CFrame and Size, every
	                                  tag and every attribute. An item is anything tagged, anything with one of ATTRIBUTES
	                                  or a Look* attribute, anything named in NAMES or like PATTERNS, and every
	                                  SpawnLocation. The list is the slice brief's, kept apart from HubDress's rules on
	                                  purpose: a check built on HubDress's own rules could not catch a wrong one. Also
	                                  returns how often each RUNTIME row excused something.
	  Diff(saved, live)               the lines only one side has, each side as a multiset: lost (or changed) and added
	  Source(root)                    { [zone] = { children, parts, hash } } of a ServerStorage root, for the switch-off
	                                  check; Sources(storage) does it for every root in SOURCES (MapV2 and MapTown)
	  Looks(map, tag)                 { lines, parts, lights, hash }: how everything tagged `tag` looks (each part's
	                                  Transparency, CastShadow, CanCollide, CanQuery, CanTouch, each Light's Enabled),
	                                  for C114's read of the kept display chests
	  Expected(map, layout, runtime?) the town (Config.Meta.Hub.World.Layout) applied to a reading of `map` as it stands:
	                                  { contract, zones, uncovered } as they will read once HubDress has laid the town
	                                  out. contract is every item's line; zones the fingerprints of the zones the town
	                                  does not dress; uncovered every part item inside a Layout zone that no Moves row
	                                  reaches. Worked out from the rows and the map's own placements alone, never from
	                                  HubDress. Read it in Edit, where the map is still as saved
	  Hash(text)                      djb2, the sum the tree tools use
	tidy writes every -0.000 as 0.000: a part a pivot moved can come back with a zero's sign flipped. Expected's lines are
	tidy, so a town reading to hold against them is read with tidy too.
	RUNTIME names what the game itself writes on the saved map while it runs. Passed as `runtime`, those rows and nothing
	else are left out of a reading: an attribute only by its name on the one instance at its path, a subtree only at its
	path and with its class. Anything else that differs from the saved place stays a difference.
]]

local CollectionService = game:GetService("CollectionService")

export type Runtime = {
	Attributes: { { Path: string, Name: string, Writer: string } },
	Subtrees: { { Path: string, Class: string, Writer: string } },
}
type Box = { CFrame: CFrame, Size: Vector3 }
-- A reading of the map as it will stand: instances gone, parts in other boxes, attributes set, numbers tidied.
type View = {
	Gone: { [Instance]: boolean },
	Placed: { [BasePart]: Box },
	Attributes: { [Instance]: { [string]: any } },
	Tidy: boolean,
}

local MapPrint = {}

local ATTRIBUTES = { "NpcName", "Role", "Facing", "Station", "Board", "TrainingDummy", "ZoneName" }
local LOOK_PREFIX = "Look"
local NAMES: { [string]: boolean } = {
	StationPrompt = true,
	PortalFace = true,
	SpawnLocation = true,
	PromptAnchor = true,
	EntrancePromptAnchor = true,
	Beam = true,
	Coals = true,
	Bays = true,
	Pedestal = true,
	Plate = true,
	Screen = true,
	Statue = true,
	BoardGui = true,
}
local PATTERNS = { "^Board_", "^Bay_" }
local DIGITS = "%.3f"
local NEGATIVE_ZERO = "%-0%.000" -- a pattern: -0.000, the only number tidy rewrites
local TIDY_ZERO = "0.000"

-- The ServerStorage roots HubDress may dress from; with the switch off neither may change.
MapPrint.SOURCES = { "MapV2", "MapTown" } :: { string }

-- Paths are under Workspace.Map. Each row says who writes it, read from that service's code.
MapPrint.RUNTIME = {
	Attributes = {
		{
			Path = "LeaderboardRow.Board_TopKills.StatueSlot",
			Name = "StatueChanged",
			Writer = "LeaderboardService.placeStatue",
		},
		{
			Path = "LeaderboardRow.Board_BestStreak.StatueSlot",
			Name = "StatueChanged",
			Writer = "LeaderboardService.placeStatue",
		},
		{
			Path = "LeaderboardRow.Board_FastestWin.StatueSlot",
			Name = "StatueChanged",
			Writer = "LeaderboardService.placeStatue",
		},
		{ Path = "CrateStage", Name = "LastBigRoll", Writer = "CrateService.announce" },
	},
	Subtrees = {
		{
			Path = "LeaderboardRow.Board_TopKills.Statue",
			Class = "Model",
			Writer = "LeaderboardService.placeStatue",
		},
		{
			Path = "LeaderboardRow.Board_BestStreak.Statue",
			Class = "Model",
			Writer = "LeaderboardService.placeStatue",
		},
		{
			Path = "LeaderboardRow.Board_FastestWin.Statue",
			Class = "Model",
			Writer = "LeaderboardService.placeStatue",
		},
		{
			Path = "LeaderboardRow.Board_TopKills.Screen.BoardGui",
			Class = "SurfaceGui",
			Writer = "LeaderboardService.buildGui",
		},
		{
			Path = "LeaderboardRow.Board_BestStreak.Screen.BoardGui",
			Class = "SurfaceGui",
			Writer = "LeaderboardService.buildGui",
		},
		{
			Path = "LeaderboardRow.Board_FastestWin.Screen.BoardGui",
			Class = "SurfaceGui",
			Writer = "LeaderboardService.buildGui",
		},
		{
			Path = "TrainingYard.TrainingGate",
			Class = "Model",
			Writer = "TrainingService.buildGate",
		},
	},
} :: Runtime

function MapPrint.Hash(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local function pathOf(inst: Instance, map: Instance): string
	local full = inst:GetFullName()
	local prefix = map:GetFullName() .. "."
	return if string.sub(full, 1, #prefix) == prefix then string.sub(full, #prefix + 1) else full
end

local function numbersOf(list: { number }): string
	local out: { string } = {}
	for _, n in list do
		table.insert(out, string.format(DIGITS, n))
	end
	return table.concat(out, ",")
end

local function tidied(text: string): string
	return (string.gsub(text, NEGATIVE_ZERO, TIDY_ZERO))
end

local function placement(part: BasePart, view: View?): string
	local box = if view then view.Placed[part] else nil
	local cf = if box then box.CFrame else part.CFrame
	local size = if box then box.Size else part.Size
	local text = numbersOf({ cf:GetComponents() }) .. "|" .. numbersOf({ size.X, size.Y, size.Z })
	return if view and view.Tidy then tidied(text) else text
end

local function tidyView(): View
	return { Gone = {}, Placed = {}, Attributes = {}, Tidy = true }
end

-- Whether `inst` or anything it stands in is gone in the view.
local function isGone(inst: Instance, view: View?): boolean
	if not view then
		return false
	end
	local at: Instance? = inst
	while at do
		if view.Gone[at] then
			return true
		end
		at = at.Parent
	end
	return false
end

-- The instances a runtime's Subtrees rows name, found at exactly their path and class, with the row each matched.
local function subtreeRoots(map: Instance, runtime: Runtime?): { [Instance]: string }
	local roots: { [Instance]: string } = {}
	if not runtime then
		return roots
	end
	for _, d in map:GetDescendants() do
		for _, row in runtime.Subtrees do
			if d.ClassName == row.Class and d.Name == string.match(row.Path, "([^.]+)$") then
				if pathOf(d, map) == row.Path then
					roots[d] = row.Path .. "#" .. row.Class
				end
			end
		end
	end
	return roots
end

local function under(inst: Instance, roots: { [Instance]: string }): string?
	for root, key in roots do
		if inst == root or inst:IsDescendantOf(root) then
			return key
		end
	end
	return nil
end

local function linesOf(
	zone: Instance,
	map: Instance,
	skip: { [Instance]: string }?,
	view: View?
): { string }
	local lines: { string } = {}
	for _, d in zone:GetDescendants() do
		if d:IsA("BasePart") and not (skip and under(d, skip)) and not isGone(d, view) then
			table.insert(lines, pathOf(d, map) .. "|" .. d.ClassName .. "|" .. placement(d, view))
		end
	end
	table.sort(lines)
	return lines
end

function MapPrint.Lines(zone: Instance, map: Instance, skip: { [Instance]: string }?): { string }
	return linesOf(zone, map, skip, nil)
end

function MapPrint.Zones(
	map: Instance,
	runtime: Runtime?,
	tidy: boolean?
): { [string]: { parts: number, hash: number } }
	local skip = subtreeRoots(map, runtime)
	local view = if tidy then tidyView() else nil
	local out: { [string]: { parts: number, hash: number } } = {}
	for _, zone in map:GetChildren() do
		local lines = linesOf(zone, map, skip, view)
		out[zone.Name] = { parts = #lines, hash = MapPrint.Hash(table.concat(lines, "\n")) }
	end
	return out
end

local function isItem(inst: Instance): boolean
	if #CollectionService:GetTags(inst) > 0 or inst:IsA("SpawnLocation") or NAMES[inst.Name] then
		return true
	end
	for _, pattern in PATTERNS do
		if string.find(inst.Name, pattern) then
			return true
		end
	end
	for key in inst:GetAttributes() do
		if table.find(ATTRIBUTES, key) or string.sub(key, 1, #LOOK_PREFIX) == LOOK_PREFIX then
			return true
		end
	end
	return false
end

-- One item's line, at `path`: its attributes, with any the view sets and without any a runtime row excuses.
local function itemLine(
	d: Instance,
	path: string,
	names: { [string]: boolean }?,
	excused: { [string]: number },
	view: View?
): string
	local tags = CollectionService:GetTags(d)
	table.sort(tags)
	local values = d:GetAttributes()
	for key, value in if view then view.Attributes[d] or {} else {} do
		values[key] = value
	end
	local attributes: { string } = {}
	for key, value in values do
		if names and names[key] then
			local row = path .. "@" .. key
			excused[row] = (excused[row] or 0) + 1
		else
			table.insert(attributes, key .. "=" .. tostring(value))
		end
	end
	table.sort(attributes)
	local where = if d:IsA("BasePart") then placement(d, view) else "-"
	return path
		.. "|"
		.. d.ClassName
		.. "|"
		.. where
		.. "|tags="
		.. table.concat(tags, ",")
		.. "|attrs="
		.. table.concat(attributes, ",")
end

local function contractOf(
	map: Instance,
	runtime: Runtime?,
	view: View?
): ({ string }, { [string]: number })
	local skip = subtreeRoots(map, runtime)
	local excused: { [string]: number } = {}
	local leaveOut: { [string]: { [string]: boolean } } = {}
	for _, row in if runtime then runtime.Attributes else {} do
		local names = leaveOut[row.Path] or {}
		leaveOut[row.Path] = names
		names[row.Name] = true
	end
	local lines: { string } = {}
	for _, d in map:GetDescendants() do
		local inSubtree = under(d, skip)
		if inSubtree then
			if isItem(d) then
				excused[inSubtree] = (excused[inSubtree] or 0) + 1
			end
		elseif isItem(d) and not isGone(d, view) then
			local path = pathOf(d, map)
			table.insert(lines, itemLine(d, path, leaveOut[path], excused, view))
		end
	end
	table.sort(lines)
	return lines, excused
end

function MapPrint.Contract(
	map: Instance,
	runtime: Runtime?,
	tidy: boolean?
): ({ string }, { [string]: number })
	return contractOf(map, runtime, if tidy then tidyView() else nil)
end

-- The lines only one side has, counting repeats: lost holds the saved lines the live reading lacks (a changed item is
-- one lost and one added), added the live lines the saved place lacks.
function MapPrint.Diff(saved: { string }, live: { string }): ({ string }, { string })
	local count: { [string]: number } = {}
	for _, line in live do
		count[line] = (count[line] or 0) + 1
	end
	local lost: { string } = {}
	for _, line in saved do
		if (count[line] or 0) > 0 then
			count[line] -= 1
		else
			table.insert(lost, line)
		end
	end
	local added: { string } = {}
	for _, line in live do
		if (count[line] or 0) > 0 then
			count[line] -= 1
			table.insert(added, line)
		end
	end
	return lost, added
end

function MapPrint.Source(
	root: Instance
): { [string]: { children: number, parts: number, hash: number } }
	local out: { [string]: { children: number, parts: number, hash: number } } = {}
	for _, zone in root:GetChildren() do
		local lines = MapPrint.Lines(zone, root)
		out[zone.Name] = {
			children = #zone:GetChildren(),
			parts = #lines,
			hash = MapPrint.Hash(table.concat(lines, "\n")),
		}
	end
	return out
end

--[[
	How every instance tagged `tag` under the map looks (C114: the Vault's kept display chests, tag CrateDisplay): each
	BasePart's Transparency, CastShadow, CanCollide, CanQuery and CanTouch and each Light's Enabled, as sorted lines
	with their hash. Read in Edit and in a switch-off boot, the two must be equal: a hide that leaked into Polish off
	shows here, where the contract (no Transparency) cannot see it.
]]
function MapPrint.Looks(
	map: Instance,
	tag: string
): { lines: { string }, parts: number, lights: number, hash: number }
	local lines: { string } = {}
	local parts, lights = 0, 0
	for _, root in CollectionService:GetTagged(tag) do
		if root:IsDescendantOf(map) then
			local reach = root:GetDescendants()
			table.insert(reach, root)
			for _, d in reach do
				if d:IsA("BasePart") then
					parts += 1
					table.insert(
						lines,
						string.format(
							"%s|%s|%.3f|%s|%s|%s|%s",
							pathOf(d, map),
							d.ClassName,
							d.Transparency,
							tostring(d.CastShadow),
							tostring(d.CanCollide),
							tostring(d.CanQuery),
							tostring(d.CanTouch)
						)
					)
				elseif d:IsA("Light") then
					lights += 1
					table.insert(
						lines,
						pathOf(d, map) .. "|" .. d.ClassName .. "|" .. tostring(d.Enabled)
					)
				end
			end
		end
	end
	table.sort(lines)
	return {
		lines = lines,
		parts = parts,
		lights = lights,
		hash = MapPrint.Hash(table.concat(lines, "\n")),
	}
end

-- Source of every root in SOURCES that `storage` holds, by root name.
function MapPrint.Sources(storage: Instance): { [string]: { [string]: any } }
	local out: { [string]: { [string]: any } } = {}
	for _, name in MapPrint.SOURCES do
		local root = storage:FindFirstChild(name)
		if root then
			out[name] = MapPrint.Source(root)
		end
	end
	return out
end

-- The instance at a dot path under the map, or nil.
local function find(map: Instance, path: string): Instance?
	local at: Instance? = map
	for name in string.gmatch(path, "[^.]+") do
		at = if at then at:FindFirstChild(name) else nil
	end
	return at
end

function MapPrint.Expected(
	map: Instance,
	layout: { [string]: any },
	runtime: Runtime?
): { [string]: any }
	local view = tidyView()
	for _, path in layout.Drops do
		local inst = find(map, path)
		if inst then
			view.Gone[inst] = true
		end
	end
	local covered: { [Instance]: boolean } = {}
	local function now(part: BasePart): Box
		return view.Placed[part] or { CFrame = part.CFrame, Size = part.Size }
	end
	for _, row in layout.Moves do
		local target = find(map, row.Path)
		local offset: Vector3? = row.Offset
		if target then
			covered[target] = true
			if offset then
				local turn: CFrame? = nil
				if row.Yaw and target:IsA("Model") then
					local pivot = target:GetPivot()
					local moved = CFrame.new(pivot.Position + offset)
						* CFrame.Angles(0, math.rad(row.Yaw), 0)
						* pivot.Rotation
					turn = moved * pivot:Inverse()
				end
				for _, d in target:GetDescendants() do
					if d:IsA("BasePart") then
						local was = now(d)
						view.Placed[d] = {
							CFrame = if turn then turn * was.CFrame else was.CFrame + offset,
							Size = was.Size,
						}
					end
				end
			elseif target:IsA("BasePart") then
				view.Placed[target] = { CFrame = row.CFrame, Size = row.Size or now(target).Size }
				if row.Attributes then
					view.Attributes[target] = row.Attributes
				end
			end
		end
	end
	local contract, excused = contractOf(map, runtime, view)
	-- Each Add is a clone of the template beside it: the template's tags, attributes, class and size, at its CFrame.
	local template = find(map, layout.WaypointTemplate)
	local holder = if template then template.Parent else nil
	local added: { [string]: { string } } = {}
	if template and template:IsA("BasePart") and holder then
		local zone = string.match(pathOf(holder, map), "^[^.]+") or holder.Name
		local zoneLines = added[zone] or {}
		added[zone] = zoneLines
		for _, add in layout.Adds do
			local path = pathOf(holder, map) .. "." .. add.Name
			local box = view.Placed[template]
			view.Placed[template] = { CFrame = add.CFrame, Size = template.Size }
			if isItem(template) then
				table.insert(contract, itemLine(template, path, nil, excused, view))
			end
			table.insert(
				zoneLines,
				path .. "|" .. template.ClassName .. "|" .. placement(template, view)
			)
			view.Placed[template] = box :: Box
		end
	end
	table.sort(contract)
	local dressedZones: { [string]: boolean } = {}
	for _, name in layout.Zones do
		dressedZones[name] = true
	end
	local skip = subtreeRoots(map, runtime)
	local zones: { [string]: { parts: number, hash: number } } = {}
	local uncovered: { string } = {}
	for _, zone in map:GetChildren() do
		if not dressedZones[zone.Name] then
			local lines = linesOf(zone, map, skip, view)
			for _, line in added[zone.Name] or {} do
				table.insert(lines, line)
			end
			table.sort(lines)
			zones[zone.Name] = { parts = #lines, hash = MapPrint.Hash(table.concat(lines, "\n")) }
		else
			for _, d in zone:GetDescendants() do
				if
					d:IsA("BasePart")
					and isItem(d)
					and not under(d, skip)
					and not isGone(d, view)
				then
					local at: Instance? = d
					while at and at ~= zone and not covered[at] do
						at = at.Parent
					end
					if not at or at == zone then
						table.insert(uncovered, pathOf(d, map))
					end
				end
			end
		end
	end
	table.sort(uncovered)
	return { contract = contract, zones = zones, uncovered = uncovered }
end

return MapPrint
