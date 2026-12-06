--!strict
--[[
	DressControls (Studio only)
	===========================
	C119's work: HubDress run on copies outside the DataModel, which no GetTagged sees. It requires Config and MapPrint, is
	handed HubDress, so an Edit chunk can run it on the saved place (every zone still as saved: the only place a dressed
	zone's keep rules can still be tried once the hub is dressed) and WorldHarness the same in play.
	  Run(map, hubDress, undressed)  for every zone `undressed(name)` allows: the zone with every keep rule, then with each
	                                 rule dropped in turn, a zone's contract read before and after; the refusals on a copy
	                                 of the Shop stall; a fixture that gives each backstop rule a control; and the town's
	                                 Hides on a fixture map (a correct hide, one reaching a prompt, a missing path, one in
	                                 a zone the Layout does not list, one on a light, one under a Drops row, an empty
	                                 HideRefuseClasses), on copies of the real rows, and HubDress.Hide refused on an
	                                 instance inside the place
	It returns C119's evidence. It changes nothing in the DataModel: the in-place fixture stands in ServerStorage for one
	call and goes again in the same frame.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local MapPrint = require(script.Parent:WaitForChild("MapPrint"))

local WORLD = Config.Meta.Hub.World :: { [string]: any }
local DRESS = WORLD.Dress
local LAYOUT: { [string]: any }? = WORLD.Layout

local DressControls = {}

local CONTROL_PART = "WorldHarnessControl" -- a part a refusal's copy of a source carries
local COLLIDING_NAME = "CameraPoint_ShopStall" -- a part the Shop stall keeps by its tag alone
local SHOP = "ShopStall"
local BACKSTOPS: { [string]: string } = {
	Keep = "FixtureKeep",
	Attributes = "FixtureAttribute",
	Classes = "FixtureClass",
	Holders = "FixtureHolder",
}
local LOOSE = "FixtureLoose"
-- The Hides fixture (architecture-vault.md section 7, C119): a map of two zones, only the first a Layout zone.
local HIDE_MAP = "WorldHarnessHideMap"
local HIDE_ZONE = "WorldHarnessHideZone"
local HIDE_OUTSIDE = "WorldHarnessHideOutside"
local HIDE_SOURCE = "WorldHarnessHideSource"
local HIDE_TEMPLATE = "FixtureWaypoint"
local HIDE_SHOW = "FixtureShow" -- tagged as the kept chests are, with a part of every kind a hide switches off
local HIDE_USED = "FixtureUsed" -- holds a prompt
local HIDE_TAG = "WorldHarnessFixture"
local HIDE_LIVE = "WorldHarnessHideLive" -- the in-place fixture, in ServerStorage for one call
-- Each case's Hides path and what CheckLayout must answer ("" laid out); drops and refuse stand in for the Layout's.
type HideCase =
	{ name: string, path: string, want: string, drops: { string }?, refuse: { string }? }
local HIDE_CASES: { HideCase } = {
	{ name = "correct", path = HIDE_ZONE .. "." .. HIDE_SHOW, want = "" },
	{
		name = "dropped",
		path = HIDE_ZONE .. "." .. HIDE_SHOW .. ".Body",
		drops = { HIDE_ZONE .. "." .. HIDE_SHOW },
		want = "is dropped before it is hidden",
	},
	{
		name = "emptyRefuse",
		path = HIDE_ZONE .. "." .. HIDE_SHOW,
		refuse = {},
		want = "Hides needs HideRefuseClasses",
	},
	{ name = "prompt", path = HIDE_ZONE .. "." .. HIDE_USED, want = "which a player uses" },
	{ name = "missing", path = HIDE_ZONE .. ".FixtureNothing", want = "to hide" },
	{
		name = "notListed",
		path = HIDE_OUTSIDE .. "." .. HIDE_SHOW,
		want = "is not in a Layout zone",
	},
	{
		name = "light",
		path = HIDE_ZONE .. "." .. HIDE_SHOW .. ".Body.Glow",
		want = "a hide needs a Model",
	},
}
-- What a hide must leave off, read here on its own list rather than HubDress's.
local HIDE_OFF = { "Light", "ParticleEmitter", "Beam", "Trail", "SurfaceGui", "BillboardGui" }

local function zoneOf(line: string): string
	return string.match(line, "^([^.|]+)") or ""
end

-- Everything in a hide's reach that still shows, or is solid, queried or touched: its names.
local function unhidden(target: Instance): { string }
	local left: { string } = {}
	local reach = target:GetDescendants()
	table.insert(reach, target)
	for _, d in reach do
		if d:IsA("BasePart") then
			if d.Transparency ~= 1 or d.CastShadow or d.CanCollide or d.CanQuery or d.CanTouch then
				table.insert(left, d.Name)
			end
		elseif d:IsA("Decal") then
			if d.Transparency ~= 1 then
				table.insert(left, d.Name)
			end
		else
			for _, class in HIDE_OFF do
				if d:IsA(class) and (d :: any).Enabled then
					table.insert(left, d.Name)
				end
			end
		end
	end
	return left
end

local function partsUnder(target: Instance): number
	local n = if target:IsA("BasePart") then 1 else 0
	for _, d in target:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

-- A kept-looking Model: tagged, with an attribute, and under it a part of every kind a hide must switch off.
local function showModel(parent: Instance, name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	local function part(partName: string, size: Vector3): Part
		local p = Instance.new("Part")
		p.Name = partName
		p.Anchored = true
		p.Size = size
		p.CastShadow = true
		p.CanCollide = true
		p.CanQuery = true
		p.CanTouch = true
		p.Parent = model
		return p
	end
	local body = part("Body", Vector3.new(2, 2, 2))
	local lid = part("Lid", Vector3.new(2, 1, 2))
	lid.Position = Vector3.new(0, 1.5, 0)
	local light = Instance.new("PointLight")
	light.Name = "Glow"
	light.Enabled = true
	light.Parent = body
	local decal = Instance.new("Decal")
	decal.Name = "FixtureDecal"
	decal.Parent = body
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "FixtureEmitter"
	emitter.Enabled = true
	emitter.Parent = body
	local surface = Instance.new("SurfaceGui")
	surface.Name = "FixtureSurface"
	surface.Enabled = true
	surface.Parent = body
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "FixtureBillboard"
	billboard.Enabled = true
	billboard.Parent = lid
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name = "FixtureA0"
	a1.Name = "FixtureA1"
	a0.Parent = lid
	a1.Parent = lid
	local beam = Instance.new("Beam")
	beam.Name = "FixtureBeam"
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Enabled = true
	beam.Parent = lid
	local trail = Instance.new("Trail")
	trail.Name = "FixtureTrail"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Enabled = true
	trail.Parent = lid
	model:SetAttribute("CrateId", HIDE_TAG)
	CollectionService:AddTag(model, HIDE_TAG)
	model.Parent = parent
	return model
end

-- The Hides fixture's map and source, outside the DataModel: a Layout zone holding the template waypoint, a
-- kept-looking Model and a Model holding a prompt, and a second zone the fixture's Layout does not list.
local function hideFixture(holder: Instance): (Folder, Folder)
	local fixtureMap = Instance.new("Folder")
	fixtureMap.Name = HIDE_MAP
	local zone = Instance.new("Folder")
	zone.Name = HIDE_ZONE
	zone.Parent = fixtureMap
	local outside = Instance.new("Folder")
	outside.Name = HIDE_OUTSIDE
	outside.Parent = fixtureMap
	local template = Instance.new("Part")
	template.Name = HIDE_TEMPLATE
	template.Anchored = true
	template.Size = Vector3.one
	template.Parent = zone
	showModel(zone, HIDE_SHOW)
	showModel(outside, HIDE_SHOW)
	local used = Instance.new("Model")
	used.Name = HIDE_USED
	local usedPart = Instance.new("Part")
	usedPart.Name = "FixturePromptPart"
	usedPart.Anchored = true
	usedPart.Size = Vector3.one
	usedPart.Parent = used
	local prompt = Instance.new("ProximityPrompt")
	prompt.Parent = usedPart
	used.Parent = zone
	local root = Instance.new("Folder")
	root.Name = HIDE_SOURCE
	local source = Instance.new("Folder")
	source.Name = HIDE_ZONE
	source.Parent = root
	local art = Instance.new("Part")
	art.Name = "FixtureArt"
	art.Anchored = true
	art.Size = Vector3.one
	art.Parent = source
	fixtureMap.Parent = holder
	root.Parent = holder
	return fixtureMap, root
end

-- A layout that lays out only the fixture's zone and hides `path`, with the case's Drops and refuse list if it has them.
local function hideLayout(
	layout: { [string]: any },
	path: string,
	drops: { string }?,
	refuse: { string }?
): { [string]: any }
	return {
		Source = HIDE_SOURCE,
		AppliedAttribute = layout.AppliedAttribute,
		Zones = { HIDE_ZONE },
		Drops = drops or {},
		Moves = {},
		WaypointTemplate = HIDE_ZONE .. "." .. HIDE_TEMPLATE,
		Adds = {},
		Hides = { path },
		HideRefuseClasses = refuse or layout.HideRefuseClasses,
	}
end

-- C119's Hides: the town's CheckLayout on the fixture, case by case; a correct hide applied, every part in its reach
-- hidden and its contract and placements as before; a hide reaching a prompt refused, changing nothing; and a copy of
-- each real Hides row's target hidden the same way. Its evidence, and its fails added to `fails`.
local function hideControls(
	map: Instance,
	dress: any,
	holder: Instance,
	fails: { string }
): { [string]: any }
	local out: { [string]: any } = { cases = {}, real = {} }
	local layout = LAYOUT
	if not layout or type(layout.Hides) ~= "table" or type(layout.HideRefuseClasses) ~= "table" then
		table.insert(fails, "hides: no Layout.Hides or Layout.HideRefuseClasses")
		return out
	end
	local refuse = layout.HideRefuseClasses
	local fixtureMap, root = hideFixture(holder)
	for _, case in HIDE_CASES do
		local ok, problems, stats = dress.CheckLayout(
			fixtureMap,
			root,
			hideLayout(layout, case.path, case.drops, case.refuse)
		)
		local reason = if ok then "" else tostring(problems[1])
		out.cases[case.name] = if ok then "ok, hides " .. tostring(stats.hides) else reason
		local right = if case.want == ""
			then ok and #problems == 0 and stats.hides == 1
			else not ok and #problems == 1 and string.find(reason, case.want, 1, true) ~= nil
		if not right then
			table.insert(
				fails,
				"hides " .. case.name .. ": " .. (if ok then "laid out" else reason)
			)
		end
	end
	local function contractText(): string
		return table.concat(MapPrint.Contract(holder), "\n")
	end
	local function placements(zone: Instance): string
		return table.concat(MapPrint.Lines(zone, holder), "\n")
	end
	local zone = fixtureMap:FindFirstChild(HIDE_ZONE) :: Instance
	local show = zone:FindFirstChild(HIDE_SHOW) :: Instance
	local used = zone:FindFirstChild(HIDE_USED) :: Instance
	local contractBefore, placedBefore = contractText(), placements(zone)
	local hidden, why = dress.Hide(show, refuse)
	local left = unhidden(show)
	out.hidden = hidden
	if hidden ~= partsUnder(show) or #left > 0 or why then
		table.insert(
			fails,
			string.format(
				"hides correct: %s parts hidden of %d; still showing: %s",
				tostring(hidden),
				partsUnder(show),
				table.concat(left, ",")
			)
		)
	end
	local refusedCount, refusedWhy = dress.Hide(used, refuse)
	out.refused = tostring(refusedWhy)
	if
		refusedCount ~= nil or not string.find(tostring(refusedWhy), "which a player uses", 1, true)
	then
		table.insert(
			fails,
			"hides prompt: hid " .. tostring(refusedCount) .. ", " .. tostring(refusedWhy)
		)
	end
	local usedPart = used:FindFirstChildWhichIsA("BasePart")
	if not usedPart or usedPart.Transparency ~= 0 or not usedPart.CanCollide then
		table.insert(fails, "hides prompt: the refused hide changed its part")
	end
	if contractText() ~= contractBefore or placements(zone) ~= placedBefore then
		table.insert(fails, "hides: a hide changed the fixture's contract or placements")
	end
	fixtureMap:Destroy()
	root:Destroy()
	-- Hide on an instance inside the place: refused, changing nothing. A fresh kept-looking model stands in
	-- ServerStorage for this one call and goes again in the same frame, even if Hide throws, so nothing saved is ever
	-- at stake.
	local live = showModel(ServerStorage, HIDE_LIVE)
	local showingBefore = #unhidden(live)
	local called, liveCount, liveWhy = pcall(dress.Hide, live, refuse)
	local showingAfter = #unhidden(live)
	live:Destroy()
	if not called then
		liveCount, liveWhy = nil, "Hide threw: " .. tostring(liveCount)
	end
	out.inPlace = tostring(liveWhy)
	if
		liveCount ~= nil
		or not string.find(tostring(liveWhy), "is in the place", 1, true)
		or showingBefore == 0
		or showingAfter ~= showingBefore
	then
		table.insert(
			fails,
			string.format(
				"hides inPlace: hid %s, %s; showing %d then %d",
				tostring(liveCount),
				tostring(liveWhy),
				showingBefore,
				showingAfter
			)
		)
	end
	-- Each real row's target, copied beside its zone's name so its contract lines read as the map's.
	local realParts = 0
	for _, path in layout.Hides do
		local target: Instance? = map
		for name in string.gmatch(path, "[^.]+") do
			target = if target then target:FindFirstChild(name) else nil
		end
		local copy = if target then target:Clone() else nil
		if not target or not copy then
			table.insert(fails, "hides: no " .. tostring(path) .. " to copy")
			continue
		end
		local zoneCopy = Instance.new("Folder")
		zoneCopy.Name = string.match(path, "^[^.]+") or path
		copy.Parent = zoneCopy
		zoneCopy.Parent = holder
		local before = contractText()
		local count = dress.Hide(copy, refuse)
		local still = unhidden(copy)
		out.real[path] = count
		realParts += count or 0
		if count ~= partsUnder(copy) or #still > 0 or contractText() ~= before then
			table.insert(
				fails,
				string.format(
					"hides %s: %s of %d parts hidden; still showing: %s; contract same: %s",
					path,
					tostring(count),
					partsUnder(copy),
					table.concat(still, ","),
					tostring(contractText() == before)
				)
			)
		end
		zoneCopy:Destroy()
	end
	out.realParts = realParts
	return out
end

function DressControls.Run(
	map: Instance,
	hubDress: any,
	undressed: (string) -> boolean
): { [string]: any }
	local dress = hubDress
	local fails: { string } = {}
	local holder = Instance.new("Folder")
	holder.Name = map.Name
	local function contractOf(zone: Instance): { [string]: boolean }
		local set: { [string]: boolean } = {}
		local lines = MapPrint.Contract(holder)
		for _, line in lines do
			if zoneOf(line) == zone.Name then
				set[line] = true
			end
		end
		return set
	end
	local function partsOf(zone: Instance): { [string]: boolean }
		local set: { [string]: boolean } = {}
		for _, line in MapPrint.Lines(zone, holder) do
			set[line] = true
		end
		return set
	end
	-- losses: contract items a dressing lost; parts: parts the all-rules dressing kept that this one did not.
	local losses: { [string]: number } = {}
	local parts: { [string]: number } = {}
	local examples: { [string]: string } = {}
	local zones: { string } = {}
	for _, zone in map:GetChildren() do
		if undressed(zone.Name) then
			table.insert(zones, zone.Name)
			local keptAll: { [string]: boolean } = {}
			for _, rule in { "none", table.unpack(dress.RULES) } do
				local copy = zone:Clone()
				copy.Parent = holder
				local before = contractOf(copy)
				local ok, reason = dress.DressZone(
					copy,
					Instance.new("Folder"),
					if rule == "none" then nil else rule
				)
				local after = contractOf(copy)
				local kept = partsOf(copy)
				local lost = 0
				for line in before do
					if not after[line] then
						lost += 1
						examples[rule] = examples[rule] or line
					end
				end
				losses[rule] = (losses[rule] or 0) + lost
				if rule == "none" then
					keptAll = kept
				else
					for line in keptAll do
						if not kept[line] then
							parts[rule] = (parts[rule] or 0) + 1
						end
					end
				end
				if not ok then
					table.insert(fails, zone.Name .. " " .. rule .. ": " .. tostring(reason))
				end
				copy:Destroy()
			end
			task.wait()
		end
	end
	table.sort(zones)
	if (losses.none or 0) > 0 then
		table.insert(fails, "all rules on, a contract item was lost: " .. tostring(examples.none))
	end
	-- The refusals, on a copy of the Shop stall: the zone must come out exactly as it went in.
	local shop = map:FindFirstChild(SHOP)
	local refusals: { [string]: string } = {}
	if shop then
		local cases: { [string]: (Folder) -> () } = {
			missing = function() end,
			tagged = function(source)
				local part = Instance.new("Part")
				part.Name = CONTROL_PART
				part.Parent = source
				CollectionService:AddTag(part, CONTROL_PART)
			end,
			script = function(source)
				local s = Instance.new("Script")
				s.Name = CONTROL_PART
				s.Parent = source
			end,
			prompt = function(source)
				local part = Instance.new("Part")
				part.Name = CONTROL_PART
				local prompt = Instance.new("ProximityPrompt")
				prompt.Parent = part
				part.Parent = source
			end,
			keepName = function(source)
				local part = Instance.new("Part")
				part.Name = "PortalFace"
				part.Parent = source
			end,
			collision = function(source)
				local part = Instance.new("Part")
				part.Name = COLLIDING_NAME
				part.Parent = source
			end,
			unanchored = function(source)
				local part = Instance.new("Part")
				part.Name = CONTROL_PART
				part.Anchored = false
				part.Parent = source
			end,
			tool = function(source)
				local tool = Instance.new("Tool")
				tool.Name = CONTROL_PART
				tool.Parent = source
			end,
		}
		for name, build in cases do
			local copy = shop:Clone()
			copy.Parent = holder
			local before = MapPrint.Hash(table.concat(MapPrint.Lines(copy, holder), "\n"))
			local source: Folder? = nil
			if name ~= "missing" then
				local folder = Instance.new("Folder")
				build(folder)
				source = folder
			end
			local ok, reason = dress.DressZone(copy, source)
			local after = MapPrint.Hash(table.concat(MapPrint.Lines(copy, holder), "\n"))
			refusals[name] = tostring(reason)
			if ok or before ~= after then
				table.insert(
					fails,
					"refusal "
						.. name
						.. ": dressed="
						.. tostring(ok)
						.. " same="
						.. tostring(before == after)
				)
			end
			copy:Destroy()
			if source then
				source:Destroy()
			end
		end
	else
		table.insert(fails, "no " .. SHOP .. " for the refusals")
	end
	-- The backstops keep nothing alone in the map, so a fixture gives each a control that fails for the right reason:
	-- one part only that rule keeps, and a loose part. Every rule on: only the loose part goes. One rule dropped: its
	-- part goes too, and no other.
	local function fixture(): Folder
		local zone = Instance.new("Folder")
		zone.Name = "WorldHarnessFixture"
		local function block(name: string, className: string?): BasePart
			local part = Instance.new(className or "Part") :: BasePart
			part.Name = name
			part.Anchored = true
			part.Size = Vector3.one
			part.Parent = zone
			return part
		end
		block(BACKSTOPS.Keep):SetAttribute(DRESS.KeepAttribute, true)
		block(BACKSTOPS.Attributes):SetAttribute(DRESS.KeepAttributes[1], CONTROL_PART)
		block(BACKSTOPS.Classes, "SpawnLocation")
		local prompt = Instance.new("ProximityPrompt")
		prompt.Parent = block(BACKSTOPS.Holders)
		block(LOOSE)
		zone.Parent = holder
		return zone
	end
	local backstops: { [string]: string } = {}
	for _, rule in { "none", "Keep", "Attributes", "Classes", "Holders" } do
		local zone = fixture()
		local ok, reason =
			dress.DressZone(zone, Instance.new("Folder"), if rule == "none" then nil else rule)
		if not ok then
			table.insert(fails, "backstop " .. rule .. ": " .. tostring(reason))
		end
		local gone: { string } = {}
		for keeper, name in BACKSTOPS do
			local present = zone:FindFirstChild(name) ~= nil
			if not present then
				table.insert(gone, name)
			end
			if present == (keeper == rule) then
				table.insert(
					fails,
					"backstop " .. rule .. ": " .. name .. (if present then " stayed" else " went")
				)
			end
		end
		if zone:FindFirstChild(LOOSE) then
			table.insert(fails, "backstop " .. rule .. ": " .. LOOSE .. " stayed")
		end
		table.sort(gone)
		backstops[rule] = table.concat(gone, ",")
		zone:Destroy()
	end
	local hides = hideControls(map, dress, holder, fails)
	holder:Destroy()
	return {
		done = true,
		fails = fails,
		zones = zones,
		losses = losses,
		parts = parts,
		examples = examples,
		refusals = refusals,
		backstops = backstops,
		hides = hides,
	}
end

return DressControls
