--!strict
--[[
	HubDress (server, Theme.Polish.Enabled only)
	============================================
	Dresses the finished hub zones before anything reads the map: Main requires it under the switch and calls Run once,
	before LobbyService.Init. Workspace.Map is never replaced, so every script that bound to it, or to a part in it,
	still holds the same instance. For each zone in Config.Meta.Hub.World.Dress.Zones:
	  1. ServerStorage.MapV2.<Zone> must exist, hold something, and be clean: no tag, no script, prompt, seat, spawn or
	     Tool, no part that is not anchored, no keep attribute or keep name, and no child named like a part the zone
	     keeps. Else the zone stays exactly as it is, with one warning.
	  2. Map.<Zone>'s decoration goes: everything that no keep rule keeps and that holds nothing a rule keeps.
	  3. MapV2.<Zone>'s children move into Map.<Zone>, as they are.
	Keep rules, each on its own (Dress rows):
	  Keep        the world-builder's attribute, true
	  Tags        any CollectionService tag
	  Attributes  one of KeepAttributes (Station, Board, NpcName, Role, Facing, TrainingDummy)
	  Names       KeepNames or KeepPatterns (PortalFace, Beam, Coals, Plate, Screen, *PromptAnchor, Board_*, Bay_* ...)
	  Classes     KeepClasses (SpawnLocation)
	  Holders     a part holding a ProximityPrompt or a ClickDetector (a DragDetector is one)
	  Floors      walkable slabs: CanCollide, at most Floor.MaxThickness thick and Floor.MinSide wide both ways, with a
	              top within Floor.Band of the zone's lowest such top (a roof slab is not a floor)
	A kept instance keeps its whole subtree. One that only holds kept things stays as their container, and its other
	children go. Nothing that stays is moved or changed. A zone not listed is not touched.

	The town (World.Layout, architecture-town.md section 4), only with Layout.Enabled, all or nothing:
	  1. Checked before anything changes: every Drop, every Move and the WaypointTemplate resolves (a Part row on a
	     BasePart; a group row on a Folder or a Model, Yaw on a Model only); no Add takes a name already used beside the
	     template; and every Layout zone has a clean, non-empty ServerStorage.<Layout.Source>.<Zone> and keeps no slab
	     by the Floors rule, both judged against the zone as it will stand after the Drops and the Moves. Any failure
	     is one warning, "[HubDress] town layout skipped: <reason>", and then the dressing above, exactly as without
	     the town.
	     Every Hides path must resolve to a Model, a Folder or a BasePart in a Layout zone that no Drop takes, and
	     nothing in its reach may be of a HideRefuseClasses class (a prompt, a seat, a spawn: what a player uses).
	  2. The Drops are destroyed, the Moves applied in order, the Adds cloned from the template beside it.
	  3. The Hides: each instance stays where the Moves put it, tagged and counted, with its CFrame, Size, tags and
	     attributes untouched, but every part in its reach goes Transparency 1, CastShadow, CanCollide, CanQuery and
	     CanTouch false, every light, emitter, beam and trail off, every decal and texture clear, every gui off.
	  4. Every Layout zone is dressed from its town source by the rules above.
	  5. Workspace.Map's Layout.AppliedAttribute (TownLayout) is set true. This module is its one writer.
	API: Run(), DressZone(zone, source?, dropRule?) -> (ok, reason, stats), Dressed(name), Report() (with .Layout when
	the town is on: .hidden counts the parts the Hides hid), LayoutApplied(), CheckLayout(map, root?, layout) for an
	Edit dry run, Hide(target, refuseClasses) for a check's copies, RULES.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local WORLD = Config.Meta.Hub.World :: { [string]: any }
local DRESS = WORLD.Dress
local FLOOR = DRESS.Floor
local LAYOUT: { [string]: any }? = WORLD.Layout

export type Stats = { removed: number, moved: number, kept: { [string]: number } }
export type LayoutReport = {
	applied: boolean,
	reason: string?,
	moved: number, -- Moves rows applied
	parts: number, -- parts those rows moved
	added: number,
	dropped: number,
	hidden: number, -- parts the Hides hid
}

type Box = { CFrame: CFrame, Size: Vector3 }
-- One Moves row, resolved: a Part row has CFrame, a group row has Offset.
type Step = {
	Path: string,
	Target: Instance,
	CFrame: CFrame?,
	Size: Vector3?,
	Attributes: { [string]: any }?,
	Offset: Vector3?,
	Yaw: number?,
}
type Town = {
	Drops: { Instance },
	Steps: { Step },
	Template: BasePart?,
	Adds: { { Name: string, CFrame: CFrame } },
	Hides: { Instance },
	Zones: { { Name: string, Zone: Instance, Source: Instance } },
}

local HubDress = {}

-- In the order they are tried; a check's control drops one by name.
HubDress.RULES =
	{ "Keep", "Tags", "Attributes", "Names", "Classes", "Holders", "Floors" } :: { string }

local ran = false
local dressed: { [string]: boolean } = {}
local report: { [string]: Stats | string | LayoutReport } = {}
local layoutApplied = false

local function nameKept(name: string): boolean
	if DRESS.KeepNames[name] then
		return true
	end
	for _, pattern in DRESS.KeepPatterns do
		if string.find(name, pattern) then
			return true
		end
	end
	return false
end

local function hasKeepAttribute(inst: Instance): string?
	for _, attribute in DRESS.KeepAttributes do
		if inst:GetAttribute(attribute) ~= nil then
			return attribute
		end
	end
	return nil
end

local function holdsInteraction(inst: Instance): boolean
	for _, child in inst:GetChildren() do
		for className in DRESS.KeepHolders do
			if child:IsA(className) then
				return true
			end
		end
	end
	return false
end

-- A box's world-axis extents, so a turned slab still reads as thin and wide.
local function extents(cf: CFrame, size: Vector3): Vector3
	local right, up, look = cf.RightVector, cf.UpVector, cf.LookVector
	return Vector3.new(
		math.abs(right.X) * size.X + math.abs(up.X) * size.Y + math.abs(look.X) * size.Z,
		math.abs(right.Y) * size.X + math.abs(up.Y) * size.Y + math.abs(look.Y) * size.Z,
		math.abs(right.Z) * size.X + math.abs(up.Z) * size.Y + math.abs(look.Z) * size.Z
	)
end

-- Whether `inst` or anything it stands in (up to the zone) is in `gone`.
local function isGone(inst: Instance, zone: Instance, gone: { [Instance]: boolean }?): boolean
	if not gone then
		return false
	end
	local at: Instance? = inst
	while at and at ~= zone do
		if gone[at] then
			return true
		end
		at = at.Parent
	end
	return false
end

-- The zone's floors. With `gone` and `boxes` (the town's check), as the zone will stand: without the gone instances,
-- and with each moved part in its box.
local function floorsOf(
	zone: Instance,
	gone: { [Instance]: boolean }?,
	boxes: { [BasePart]: Box }?
): { [Instance]: boolean }
	local slabs: { { part: BasePart, top: number } } = {}
	local lowest = math.huge
	for _, d in zone:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and not isGone(d, zone, gone) then
			local box = if boxes then boxes[d] else nil
			local cf = if box then box.CFrame else d.CFrame
			local e = extents(cf, if box then box.Size else d.Size)
			if e.Y <= FLOOR.MaxThickness and e.X >= FLOOR.MinSide and e.Z >= FLOOR.MinSide then
				local top = cf.Position.Y + e.Y / 2
				table.insert(slabs, { part = d, top = top })
				lowest = math.min(lowest, top)
			end
		end
	end
	local floors: { [Instance]: boolean } = {}
	for _, slab in slabs do
		if slab.top <= lowest + FLOOR.Band then
			floors[slab.part] = true
		end
	end
	return floors
end

-- The rule that keeps `inst` itself, or nil.
local function keptBy(inst: Instance, floors: { [Instance]: boolean }, drop: string?): string?
	if drop ~= "Keep" and inst:GetAttribute(DRESS.KeepAttribute) == true then
		return "Keep"
	end
	if drop ~= "Tags" and #CollectionService:GetTags(inst) > 0 then
		return "Tags"
	end
	if drop ~= "Attributes" and hasKeepAttribute(inst) then
		return "Attributes"
	end
	if drop ~= "Names" and nameKept(inst.Name) then
		return "Names"
	end
	if drop ~= "Classes" and DRESS.KeepClasses[inst.ClassName] then
		return "Classes"
	end
	if drop ~= "Holders" and holdsInteraction(inst) then
		return "Holders"
	end
	if drop ~= "Floors" and floors[inst] then
		return "Floors"
	end
	return nil
end

-- What would go, without changing anything: the top-most instances to remove, the names of the zone's children that
-- stay, how many each rule kept, and what the Floors rule kept. `gone` and `boxes` as for floorsOf: a gone instance is
-- treated as not there at all.
local function plan(
	zone: Instance,
	drop: string?,
	gone: { [Instance]: boolean }?,
	boxes: { [BasePart]: Box }?
): ({ Instance }, { [string]: boolean }, { [string]: number }, { Instance })
	local floors = floorsOf(zone, gone, boxes)
	local removals: { Instance } = {}
	local kept: { [string]: number } = {}
	local floorKeepers: { Instance } = {}
	local function visit(inst: Instance): boolean
		local rule = keptBy(inst, floors, drop)
		if rule then
			kept[rule] = (kept[rule] or 0) + 1
			if rule == "Floors" then
				table.insert(floorKeepers, inst)
			end
			return true
		end
		local holds = false
		local loose: { Instance } = {}
		for _, child in inst:GetChildren() do
			if gone and gone[child] then
				continue
			end
			if visit(child) then
				holds = true
			else
				table.insert(loose, child)
			end
		end
		if holds then
			for _, child in loose do
				table.insert(removals, child)
			end
		end
		return holds
	end
	local staying: { [string]: boolean } = {}
	for _, child in zone:GetChildren() do
		if gone and gone[child] then
			continue
		end
		if visit(child) then
			staying[child.Name] = true
		else
			table.insert(removals, child)
		end
	end
	return removals, staying, kept, floorKeepers
end

-- Why a MapV2 zone may not go in, or nil.
local function refusal(source: Instance, staying: { [string]: boolean }): string?
	for _, child in source:GetChildren() do
		if staying[child.Name] then
			return child:GetFullName() .. " has the name of a part the zone keeps"
		end
	end
	local descendants = source:GetDescendants()
	for _, d in descendants do
		if #CollectionService:GetTags(d) > 0 then
			return d:GetFullName() .. " has a tag"
		end
		for _, class in DRESS.RefuseClasses do
			if d:IsA(class) then
				return d:GetFullName() .. " is a " .. class
			end
		end
		local attribute = hasKeepAttribute(d)
		if attribute or d:GetAttribute(DRESS.KeepAttribute) ~= nil then
			return d:GetFullName() .. " has the attribute " .. (attribute or DRESS.KeepAttribute)
		end
		if nameKept(d.Name) then
			return d:GetFullName() .. " has a kept name"
		end
	end
	-- After every other check, so a refusal names the worst thing first. A loose part in Workspace goes to a nearby
	-- client's physics, and an exploiting client moves what it owns: onto a prompt, a walkway, another player.
	if DRESS.RefuseUnanchored then
		for _, d in descendants do
			if d:IsA("BasePart") and not d.Anchored then
				return d:GetFullName() .. " is not anchored"
			end
		end
	end
	return nil
end

--[[
	Dresses one zone from one source. With no source the zone is left as it is. dropRule skips one keep rule: a check's
	control, run on copies. Returns whether it dressed, why not, and what it did.
]]
function HubDress.DressZone(
	zone: Instance,
	source: Instance?,
	dropRule: string?
): (boolean, string?, Stats?)
	if not source then
		return false, "no source for " .. zone:GetFullName(), nil
	end
	local removals, staying, kept = plan(zone, dropRule)
	local refused = refusal(source, staying)
	if refused then
		return false, refused, nil
	end
	for _, inst in removals do
		inst:Destroy()
	end
	local moved = 0
	for _, child in source:GetChildren() do
		child.Parent = zone
		moved += 1
	end
	return true, nil, { removed = #removals, moved = moved, kept = kept }
end

-- ─── The town ──────────────────────────────────────────────────────────────

-- The instance at a dot path under the map, or nil.
local function resolve(map: Instance, path: string): Instance?
	local at: Instance? = map
	for name in string.gmatch(path, "[^.]+") do
		at = if at then at:FindFirstChild(name) else nil
	end
	return at
end

-- A dot path under the map, as the Layout rows write them.
local function pathOf(inst: Instance, map: Instance): string
	local full = inst:GetFullName()
	local prefix = map:GetFullName() .. "."
	return if string.sub(full, 1, #prefix) == prefix then string.sub(full, #prefix + 1) else full
end

local function droppedUnder(inst: Instance, gone: { [Instance]: boolean }): boolean
	local at: Instance? = inst
	while at do
		if gone[at] then
			return true
		end
		at = at.Parent
	end
	return false
end

-- What a hide switches off in its reach: lights, emitters, beams, trails, the old effects and guis.
local HIDE_SWITCHES = {
	"Light",
	"ParticleEmitter",
	"Beam",
	"Trail",
	"Fire",
	"Smoke",
	"Sparkles",
	"SurfaceGui",
	"BillboardGui",
}

-- The first instance in a hide's reach (the target or anything under it) of one of `classes`, or nil.
local function hideRefusal(target: Instance, classes: { string }): Instance?
	local function used(inst: Instance): boolean
		for _, class in classes do
			if inst:IsA(class) then
				return true
			end
		end
		return false
	end
	if used(target) then
		return target
	end
	for _, d in target:GetDescendants() do
		if used(d) then
			return d
		end
	end
	return nil
end

-- One instance in a hide's reach made unseen, not solid and quiet: 1 for a part, else 0. Never its CFrame, Size, tags
-- or attributes.
local function hideOne(inst: Instance): number
	if inst:IsA("BasePart") then
		inst.Transparency = 1
		inst.CastShadow = false
		inst.CanCollide = false
		inst.CanQuery = false
		inst.CanTouch = false
		return 1
	elseif inst:IsA("Decal") then -- a Texture is a Decal too
		inst.Transparency = 1
	else
		for _, class in HIDE_SWITCHES do
			if inst:IsA(class) then
				local switch: any = inst -- every one of these classes has Enabled
				switch.Enabled = false
				break
			end
		end
	end
	return 0
end

-- Every target and everything under it hidden; returns the parts hidden.
local function hideAll(targets: { Instance }): number
	local parts = 0
	for _, target in targets do
		parts += hideOne(target)
		for _, d in target:GetDescendants() do
			parts += hideOne(d)
		end
	end
	return parts
end

-- An unparented scratch instance: the engine itself says whether an attribute name and value can be set, so no Layout
-- row is found bad by a throw halfway through the town.
local attributeProbe = Instance.new("Configuration")

local function attributeProblem(name: string, value: any): string?
	local ok, err = pcall(function()
		attributeProbe:SetAttribute(name, value)
	end)
	if not ok then
		return "the attribute " .. name .. " cannot be set (" .. tostring(err) .. ")"
	end
	attributeProbe:SetAttribute(name, nil)
	return nil
end

-- Where a Yaw row puts its Model: about its own pivot, moved by the row's Offset.
local function turnedPivot(model: Model, offset: Vector3, yaw: number): CFrame
	local pivot = model:GetPivot()
	return CFrame.new(pivot.Position + offset) * CFrame.Angles(0, math.rad(yaw), 0) * pivot.Rotation
end

-- Every moved part's box once the steps have run, without moving anything.
local function boxesAfter(steps: { Step }): { [BasePart]: Box }
	local boxes: { [BasePart]: Box } = {}
	local function current(part: BasePart): Box
		return boxes[part] or { CFrame = part.CFrame, Size = part.Size }
	end
	for _, step in steps do
		local target = step.Target
		local cframe, offset = step.CFrame, step.Offset
		if cframe and target:IsA("BasePart") then
			boxes[target] = { CFrame = cframe, Size = step.Size or current(target).Size }
		elseif offset then
			local yaw = step.Yaw
			local turn: CFrame? = nil
			if yaw and target:IsA("Model") then
				turn = turnedPivot(target, offset, yaw) * target:GetPivot():Inverse()
			end
			for _, d in target:GetDescendants() do
				if d:IsA("BasePart") then
					local now = current(d)
					boxes[d] = {
						CFrame = if turn then turn * now.CFrame else now.CFrame + offset,
						Size = now.Size,
					}
				end
			end
		end
	end
	return boxes
end

-- One Moves row against the map: its step, or why it cannot run.
local function stepOf(
	map: Instance,
	row: { [string]: any },
	gone: { [Instance]: boolean }
): (Step?, string?)
	local path = row.Path
	local target = if type(path) == "string" then resolve(map, path) else nil
	if not target then
		return nil, "no " .. tostring(path) .. " to move"
	elseif droppedUnder(target, gone) then
		return nil, tostring(path) .. " is dropped before it moves"
	end
	local offset = row.Offset
	if offset ~= nil then
		if typeof(offset) ~= "Vector3" then
			return nil, path .. ": Offset is not a Vector3"
		elseif not (target:IsA("Folder") or target:IsA("Model")) then
			return nil,
				path
					.. " is a "
					.. target.ClassName
					.. ", and a group row needs a Folder or a Model"
		elseif row.Yaw ~= nil and (type(row.Yaw) ~= "number" or not target:IsA("Model")) then
			return nil, path .. ": Yaw needs a number and a Model, not a " .. target.ClassName
		end
		return { Path = path, Target = target, Offset = offset, Yaw = row.Yaw }, nil
	end
	if typeof(row.CFrame) ~= "CFrame" then
		return nil, path .. ": a row needs a CFrame or an Offset"
	elseif not target:IsA("BasePart") then
		return nil, path .. " is a " .. target.ClassName .. ", and a Part row needs a BasePart"
	elseif row.Size ~= nil and typeof(row.Size) ~= "Vector3" then
		return nil, path .. ": Size is not a Vector3"
	elseif row.Attributes ~= nil and type(row.Attributes) ~= "table" then
		return nil, path .. ": Attributes is not a table"
	end
	-- Every attribute the row sets, tried on the probe: SetAttribute throws on a bad name or value, and after the Drops
	-- a throw would leave the map half moved.
	for key, value in row.Attributes or {} do
		local problem = if type(key) == "string"
			then attributeProblem(key, value)
			else "an attribute name is not a string"
		if problem then
			return nil, path .. ": " .. problem
		end
	end
	return {
		Path = path,
		Target = target,
		CFrame = row.CFrame,
		Size = row.Size,
		Attributes = row.Attributes,
	},
		nil
end

-- Every check of the town against the map as it is now, changing nothing: the resolved town, and every problem found
-- (the first is the warning's reason). Everything runTown does that could throw is tried here first.
local function checkTown(
	map: Instance,
	root: Instance?,
	layout: { [string]: any }
): (Town, { string })
	local problems: { string } = {}
	local town: Town = { Drops = {}, Steps = {}, Template = nil, Adds = {}, Hides = {}, Zones = {} }
	if not root then
		table.insert(problems, "no ServerStorage." .. tostring(layout.Source))
	end
	local applied = layout.AppliedAttribute
	local appliedProblem = if type(applied) == "string"
		then attributeProblem(applied, true)
		else "it is not a string"
	if appliedProblem then
		table.insert(problems, "AppliedAttribute: " .. appliedProblem)
	end
	local gone: { [Instance]: boolean } = {}
	for _, path in layout.Drops do
		local inst = if type(path) == "string" then resolve(map, path) else nil
		if inst then
			table.insert(town.Drops, inst)
			gone[inst] = true
		else
			table.insert(problems, "no " .. tostring(path) .. " to drop")
		end
	end
	for _, row in layout.Moves do
		local step, why = stepOf(map, row, gone)
		if step then
			table.insert(town.Steps, step)
		else
			table.insert(problems, tostring(why))
		end
	end
	local templatePath = layout.WaypointTemplate
	local template = if type(templatePath) == "string" then resolve(map, templatePath) else nil
	local holder = if template then template.Parent else nil
	if not template or not template:IsA("BasePart") or not holder then
		table.insert(problems, "no BasePart " .. tostring(templatePath) .. " to clone")
	elseif not template.Archivable then
		-- Clone() returns nil for it, and the first Add would throw after the Drops.
		table.insert(
			problems,
			tostring(templatePath) .. " is not Archivable, so it cannot be cloned"
		)
	elseif droppedUnder(template, gone) then
		table.insert(problems, tostring(templatePath) .. " is dropped before it is cloned")
	else
		town.Template = template
		local taken: { [string]: boolean } = {}
		for _, child in holder:GetChildren() do
			taken[child.Name] = true
		end
		for _, add in layout.Adds do
			if type(add.Name) ~= "string" or typeof(add.CFrame) ~= "CFrame" then
				table.insert(problems, "an Add needs a Name and a CFrame: " .. tostring(add.Name))
			elseif taken[add.Name] then
				table.insert(problems, "the Add " .. add.Name .. " takes a name already used")
			else
				taken[add.Name] = true
				table.insert(town.Adds, { Name = add.Name, CFrame = add.CFrame })
			end
		end
	end
	local hides = layout.Hides or {}
	local refuse = layout.HideRefuseClasses
	if #hides > 0 and (type(refuse) ~= "table" or #refuse == 0) then
		-- An absent or empty list of what a player uses proves no hide safe.
		table.insert(problems, "Hides needs HideRefuseClasses")
	end
	local listedZones: { [string]: boolean } = {}
	for _, name in layout.Zones do
		listedZones[name] = true
	end
	for _, path in if type(refuse) == "table" then hides else {} do
		local target = if type(path) == "string" then resolve(map, path) else nil
		local zoneName = if type(path) == "string" then string.match(path, "^[^.]+") else nil
		if not target then
			table.insert(problems, "no " .. tostring(path) .. " to hide")
		elseif droppedUnder(target, gone) then
			table.insert(problems, tostring(path) .. " is dropped before it is hidden")
		elseif not zoneName or not listedZones[zoneName] then
			-- C115 compares undressed zones by CFrame and Size only, so it could not see a hide there: refuse it.
			table.insert(problems, tostring(path) .. " is not in a Layout zone")
		elseif not (target:IsA("Model") or target:IsA("Folder") or target:IsA("BasePart")) then
			table.insert(
				problems,
				tostring(path)
					.. " is a "
					.. target.ClassName
					.. ", and a hide needs a Model, a Folder or a BasePart"
			)
		else
			local used = hideRefusal(target, refuse)
			if used then
				table.insert(
					problems,
					tostring(path) .. " holds " .. used:GetFullName() .. ", which a player uses"
				)
			else
				table.insert(town.Hides, target)
			end
		end
	end
	local boxes = boxesAfter(town.Steps)
	local listed: { [string]: boolean } = {}
	for _, name in layout.Zones do
		local zone = map:FindFirstChild(name)
		local source = if root then root:FindFirstChild(name) else nil
		if listed[name] then
			-- A second DressZone would find its source empty and strip the town art the first one brought in.
			table.insert(problems, name .. " is listed twice in Layout.Zones")
			continue
		end
		listed[name] = true
		if not zone then
			table.insert(problems, "no " .. map:GetFullName() .. "." .. name)
			continue
		elseif droppedUnder(zone, gone) then
			-- Its dressing would parent the town art into a destroyed folder, after the Drops.
			table.insert(problems, name .. " is a Layout zone and is dropped")
			continue
		end
		local _, staying, _, floorKeepers = plan(zone, nil, gone, boxes)
		if #floorKeepers > 0 then
			table.insert(
				problems,
				name
					.. ": the Floors rule would keep "
					.. pathOf(floorKeepers[1], map)
					.. (if #floorKeepers > 1 then " (+" .. (#floorKeepers - 1) .. ")" else "")
			)
		end
		if not root then
			continue
		elseif not source then
			table.insert(problems, "no " .. root:GetFullName() .. "." .. name)
		elseif #source:GetChildren() == 0 then
			table.insert(problems, source:GetFullName() .. " is empty")
		else
			local refused = refusal(source, staying)
			if refused then
				table.insert(problems, name .. ": " .. refused)
			elseif #floorKeepers == 0 then
				table.insert(town.Zones, { Name = name, Zone = zone, Source = source })
			end
		end
	end
	return town, problems
end

-- Applies a checked town's Moves; returns how many parts they moved.
local function applySteps(steps: { Step }): number
	local parts = 0
	for _, step in steps do
		local target = step.Target
		local cframe, offset = step.CFrame, step.Offset
		if cframe and target:IsA("BasePart") then
			local size = step.Size
			if size then
				target.Size = size
			end
			target.CFrame = cframe -- after Size, so the row's CFrame is exactly what stands
			for key, value in step.Attributes or {} do
				target:SetAttribute(key, value)
			end
			parts += 1
		elseif offset then
			local yaw = step.Yaw
			for _, d in target:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
				end
			end
			if yaw and target:IsA("Model") then
				target:PivotTo(turnedPivot(target, offset, yaw))
			elseif target:IsA("Model") then
				target:PivotTo(target:GetPivot() + offset)
			else
				-- A Folder: each part, and each pivot-only Model's own pivot, so GetPivot still reads true.
				for _, d in target:GetDescendants() do
					if d:IsA("BasePart") then
						d.CFrame += offset
					elseif d:IsA("Model") and not d.PrimaryPart then
						d.WorldPivot += offset
					end
				end
			end
		end
	end
	return parts
end

-- The town, all or nothing: nil once it stands, else why it was skipped (nothing has changed then).
local function runTown(map: Instance?, layout: { [string]: any }): string?
	if not map then
		return "no Workspace." .. DRESS.MapName
	end
	local root = if type(layout.Source) == "string"
		then ServerStorage:FindFirstChild(layout.Source)
		else nil
	-- The checks change nothing, so a row that makes one of them throw is a reason to skip like any other, and the
	-- slice 5 dressing still runs (Main's pcall would otherwise skip both).
	local checked, town, problems = pcall(checkTown, map, root, layout)
	if not checked then
		return "the Layout rows could not be checked: " .. tostring(town)
	end
	if #problems > 0 then
		return problems[1] .. (if #problems > 1 then " (+" .. (#problems - 1) .. " more)" else "")
	end
	-- Nothing below refuses or throws: every check above was made against the zones as they will stand, and every
	-- attribute, the template and the zone list were tried first.
	for _, inst in town.Drops do
		inst:Destroy()
	end
	local parts = applySteps(town.Steps)
	local template = town.Template :: BasePart
	for _, add in town.Adds do
		local clone = template:Clone()
		clone.Name = add.Name
		clone.CFrame = add.CFrame
		clone.Parent = template.Parent
	end
	-- Before the zones are dressed: a hidden instance is kept by its tag, so the dressing leaves it as it is.
	local hidden = hideAll(town.Hides)
	for _, entry in town.Zones do
		local ok, reason, stats = HubDress.DressZone(entry.Zone, entry.Source)
		if ok and stats then
			dressed[entry.Name] = true
			report[entry.Name] = stats
		else
			report[entry.Name] = tostring(reason)
			warn("[HubDress] " .. entry.Name .. " stays as it is: " .. tostring(reason))
		end
	end
	layoutApplied = true
	map:SetAttribute(layout.AppliedAttribute, true)
	report.Layout = {
		applied = true,
		moved = #town.Steps,
		parts = parts,
		added = #town.Adds,
		dropped = #town.Drops,
		hidden = hidden,
	}
	return nil
end

-- The slice 5 hub: every listed zone of Workspace.Map from ServerStorage.MapV2.
local function dressFromDress(map: Instance?)
	local root = ServerStorage:FindFirstChild(DRESS.Source)
	if not root then
		-- Until world-builder files the new art there is nothing to dress: one line, and the map as it is.
		for _, name in DRESS.Zones do
			report[name] = "no source"
		end
		warn("[HubDress] ServerStorage." .. DRESS.Source .. " is missing; no zone dressed")
		return
	end
	for _, name in DRESS.Zones do
		local zone = map and map:FindFirstChild(name)
		local source = root:FindFirstChild(name)
		if not zone then
			report[name] = "no zone"
			warn(
				"[HubDress] Workspace."
					.. DRESS.MapName
					.. "."
					.. name
					.. " is missing; nothing dressed"
			)
		elseif not source then
			report[name] = "no source"
			warn(
				"[HubDress] ServerStorage."
					.. DRESS.Source
					.. "."
					.. name
					.. " is missing; "
					.. name
					.. " stays as it is"
			)
		elseif #source:GetChildren() == 0 then
			-- A world chunk that cleared its zone and stopped would otherwise strip the old art and bring nothing.
			report[name] = "empty source"
			warn(
				"[HubDress] ServerStorage."
					.. DRESS.Source
					.. "."
					.. name
					.. " is empty; "
					.. name
					.. " stays as it is"
			)
		else
			local ok, reason, stats = HubDress.DressZone(zone, source)
			if ok and stats then
				dressed[name] = true
				report[name] = stats
			else
				report[name] = tostring(reason)
				warn("[HubDress] " .. name .. " stays as it is: " .. tostring(reason))
			end
		end
	end
end

-- The town when Layout.Enabled and every check passes; else every listed zone from MapV2, once.
function HubDress.Run()
	if ran then
		return
	end
	ran = true
	local map = workspace:FindFirstChild(DRESS.MapName)
	local layout = LAYOUT
	if layout and layout.Enabled == true then
		local skipped = runTown(map, layout)
		if not skipped then
			return
		end
		report.Layout = {
			applied = false,
			reason = skipped,
			moved = 0,
			parts = 0,
			added = 0,
			dropped = 0,
			hidden = 0,
		}
		warn("[HubDress] town layout skipped: " .. skipped)
	end
	dressFromDress(map)
end

function HubDress.Dressed(name: string): boolean
	return dressed[name] == true
end

function HubDress.Report(): { [string]: Stats | string | LayoutReport }
	return table.clone(report)
end

-- Whether the town stands: the same fact as Workspace.Map's TownLayout attribute.
function HubDress.LayoutApplied(): boolean
	return layoutApplied
end

--[[
	The town's checks on any map, changing nothing (an Edit dry run, a check's control): whether the town would be laid
	out, every problem in order, and what it would do. `root` may be nil to check only the map's side.
]]
function HubDress.CheckLayout(
	map: Instance,
	root: Instance?,
	layout: { [string]: any }
): (boolean, { string }, { [string]: number })
	local town, problems = checkTown(map, root, layout)
	return #problems == 0,
		problems,
		{
			drops = #town.Drops,
			moves = #town.Steps,
			adds = #town.Adds,
			hides = #town.Hides,
			zones = #town.Zones,
		}
end

--[[
	One hide on a check's copy (C119), outside the DataModel: refused, changing nothing, when the target is in the place
	or anything in its reach is of one of refuseClasses; else hidden as the town's Hides rows are. Returns the parts
	hidden, or nil and why not. The town's own rows go through checkTown and runTown, and only there.
]]
function HubDress.Hide(target: Instance, refuseClasses: { string }): (number?, string?)
	if target:IsDescendantOf(game) then
		return nil, target:GetFullName() .. " is in the place; Hide is for a check's copies"
	end
	local used = hideRefusal(target, refuseClasses)
	if used then
		return nil,
			target:GetFullName() .. " holds " .. used:GetFullName() .. ", which a player uses"
	end
	return hideAll({ target }), nil
end

return HubDress
