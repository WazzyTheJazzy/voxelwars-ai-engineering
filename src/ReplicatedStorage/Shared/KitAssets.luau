--!strict
--[[
	KitAssets
	=========
	The one lookup for a 3D template (architecture-kit.md section 2, Slice 8a). Every site that read
	ReplicatedStorage.Assets.Models.<key> asks KitAssets.Model(key), and the answer depends on one switch:
	  Theme.KitArt off (every live server and client until Release 2): exactly
	    ReplicatedStorage.Assets.Models:FindFirstChild(key), the lookup the sites made before.
	  On (Studio from 8a): the first Theme.KitArt.Families row with a prefix the key starts with gives the kit
	    key, To .. the rest, in Assets.<Target>. Wearables (hats, capes, outfits) resolve there only: no voxel,
	    saved or plain-part fallback, and a miss warns once per kit key. Items, Chests and Fx fall back to the
	    original key in Assets.Models until their slice files real art. A key no family takes is
	    Assets.Models[key] either way.
	It never yields or throws and keeps no instance, so a folder that replicates late is found on the next
	call. It requires only Theme, so client and server code can both ask it.
	  Model(key)             the template, or nil (a key that is not a string is nil)
	  Enabled()              Theme.KitArt.Enabled, or the Studio override
	  FamilyOf(key, rows?)   the family Name and kit key, or nil when no family takes the key; the same with
	                         the switch on or off (rows: a copy of Theme.KitArt, for the harness)
	  IsKitOnly(key)         Enabled() and the key's family has Fallback = false
	  IsStandIn(inst)        the KitStandIn attribute on inst or an ancestor Model
	  ValidateRows(rows?)    the problems in Theme.KitArt (or a copy of it); pure
	  Debug()                { enabled, overridden, lookups, warned }
	Studio only: _SetEnabled(on?) (nil = Theme's value; this VM only), _Resolve(key, opts) (the same resolve
	on a fixture tree, no warning) and _ClearWarned().
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Theme = require(script.Parent:WaitForChild("Theme"))

local ROWS = Theme.KitArt
-- Assets children the game saved before 8a, and the reveal stands world/40s saved for R2-S10-FEEL. A family whose
-- folder sits directly in Assets may not take one of these names; a deeper Target (Fx.Cos) may pass through one.
local SAVED_ASSETS = {
	"Models",
	"ItemSkins",
	"Vault",
	"Gear",
	"Wardrobe",
	"Fx",
	"BlockFaces",
	"Character",
	"RevealStands",
}
local PREFIX_END = "_"

export type ResolveOptions = { enabled: boolean, assets: Instance?, rows: any? }

local KitAssets = {}

local override: boolean? = nil
local lookups = 0
local warned: { [string]: boolean } = {}
local warnedOrder: { string } = {}

local function assertStudio(name: string)
	assert(RunService:IsStudio(), "KitAssets." .. name .. " runs in Studio only")
end

-- The family row that takes `key`, and the kit key it gives.
local function familyFor(rows: any, key: string): (any, string?)
	for _, family in rows.Families do
		for _, prefix in family.Prefixes do
			if string.sub(key, 1, #prefix.From) == prefix.From then
				return family, prefix.To .. string.sub(key, #prefix.From + 1)
			end
		end
	end
	return nil, nil
end

local function targetFolder(assets: Instance, family: any): Instance?
	local folder: Instance? = assets
	for _, name in family.Target do
		folder = if folder then folder:FindFirstChild(name) else nil
	end
	return folder
end

-- The template for `key`, and for a kit-only miss the family name and kit key to warn about.
local function resolve(
	key: string,
	on: boolean,
	rows: any,
	assets: Instance?
): (Instance?, string?, string?)
	local fallback = if assets then assets:FindFirstChild(rows.FallbackFolder) else nil
	if not on then
		return if fallback then fallback:FindFirstChild(key) else nil, nil, nil
	end
	local family, kitKey = familyFor(rows, key)
	if not family or not kitKey then
		return if fallback then fallback:FindFirstChild(key) else nil, nil, nil
	end
	local folder = if assets then targetFolder(assets, family) else nil
	local template = if folder then folder:FindFirstChild(kitKey) else nil
	if template then
		return template, nil, nil
	end
	if family.Fallback == true then
		return if fallback then fallback:FindFirstChild(key) else nil, nil, nil
	end
	return nil, family.Name, kitKey
end

function KitAssets.Enabled(): boolean
	if override ~= nil then
		return override
	end
	return ROWS.Enabled
end

function KitAssets.Model(key: string): Instance?
	if type(key) ~= "string" then
		return nil
	end
	lookups += 1
	local assets = ReplicatedStorage:FindFirstChild(ROWS.AssetsFolder)
	local template, familyName, kitKey = resolve(key, KitAssets.Enabled(), ROWS, assets)
	if kitKey and not warned[kitKey] then
		warned[kitKey] = true
		table.insert(warnedOrder, kitKey)
		warn("[KitAssets] no " .. tostring(familyName) .. " template " .. kitKey)
	end
	return template
end

function KitAssets.FamilyOf(key: string, rows: any?): (string?, string?)
	if type(key) ~= "string" then
		return nil, nil
	end
	local family, kitKey = familyFor(rows or ROWS, key)
	return if family then family.Name else nil, kitKey
end

function KitAssets.IsKitOnly(key: string): boolean
	if type(key) ~= "string" or not KitAssets.Enabled() then
		return false
	end
	local family = familyFor(ROWS, key)
	return family ~= nil and family.Fallback == false
end

function KitAssets.IsStandIn(inst: Instance?): boolean
	local attribute = ROWS.Attributes.StandIn
	local node: Instance? = inst
	while node do
		if node:GetAttribute(attribute) == true then
			return true
		end
		node = node:FindFirstAncestorWhichIsA("Model")
	end
	return false
end

local function isVector3Map(value: any, names: { string }): boolean
	if type(value) ~= "table" then
		return false
	end
	for _, name in names do
		if typeof(value[name]) ~= "Vector3" then
			return false
		end
	end
	return true
end

-- Every problem in the family rows: duplicate names or sources, an empty Target or one that takes a saved
-- Assets folder, a From or To not ending in "_", a From an earlier From already takes (unreachable), and
-- folder, seat and attribute rows of the wrong type.
function KitAssets.ValidateRows(rows: any?): { string }
	local r: any = rows or ROWS
	local problems: { string } = {}
	local function add(text: string)
		table.insert(problems, text)
	end
	if type(r) ~= "table" or type(r.Families) ~= "table" then
		return { "no Families" }
	end
	for _, field in
		{ "AssetsFolder", "FallbackFolder", "SourceFolder", "ArmorSource", "HandleName" }
	do
		if type(r[field]) ~= "string" or r[field] == "" then
			add(field .. " is not a name")
		end
	end
	if type(r.HandleSize) ~= "number" or r.HandleSize <= 0 then
		add("HandleSize is not a size")
	end
	if type(r.Enabled) ~= "boolean" then
		add("Enabled is not a boolean")
	end
	if not isVector3Map(r.Seats, { "Head", "Cape" }) then
		add("Seats.Head and Seats.Cape are not Vector3")
	end
	if type(r.WearSlots) ~= "table" then
		add("WearSlots is not a set")
	end
	if type(r.Attributes) ~= "table" then
		add("Attributes is not a table")
	else
		for name, value in r.Attributes do
			if type(value) ~= "string" or value == "" then
				add("Attributes." .. tostring(name) .. " is not a name")
			end
		end
	end
	local names: { [string]: boolean } = {}
	local sources: { [string]: boolean } = {}
	local froms: { string } = {}
	for index, family in r.Families do
		local label = "Families[" .. index .. "] " .. tostring(family.Name)
		if type(family.Name) ~= "string" or names[family.Name] then
			add(label .. ": Name missing or repeated")
		else
			names[family.Name] = true
		end
		if type(family.Source) ~= "string" or sources[family.Source] then
			add(label .. ": Source missing or repeated")
		else
			sources[family.Source] = true
		end
		local target = family.Target
		if type(target) ~= "table" or #target == 0 then
			add(label .. ": Target is empty")
		elseif #target == 1 then
			if table.find(SAVED_ASSETS, target[1]) or target[1] == r.FallbackFolder then
				add(label .. ": Target " .. tostring(target[1]) .. " is a saved Assets folder")
			end
		elseif table.find(SAVED_ASSETS, target[#target]) or target[#target] == r.FallbackFolder then
			add(
				label
					.. ": Target leaf "
					.. tostring(target[#target])
					.. " is a saved Assets folder"
			)
		end
		if type(family.Fallback) ~= "boolean" then
			add(label .. ": Fallback is not a boolean")
		end
		if type(family.Prefixes) ~= "table" or #family.Prefixes == 0 then
			add(label .. ": no Prefixes")
		else
			for _, prefix in family.Prefixes do
				local from, to = prefix.From, prefix.To
				if type(from) ~= "string" or string.sub(from, -1) ~= PREFIX_END then
					add(label .. ": From " .. tostring(from) .. " does not end in _")
				elseif type(to) ~= "string" or string.sub(to, -1) ~= PREFIX_END then
					add(label .. ": To " .. tostring(to) .. " does not end in _")
				else
					for _, earlier in froms do
						if string.sub(from, 1, #earlier) == earlier then
							add(label .. ": From " .. from .. " is unreachable after " .. earlier)
						end
					end
					table.insert(froms, from)
				end
			end
		end
	end
	return problems
end

function KitAssets.Debug(): {
	enabled: boolean,
	overridden: boolean,
	lookups: number,
	warned: { string },
}
	return {
		enabled = KitAssets.Enabled(),
		overridden = override ~= nil,
		lookups = lookups,
		warned = table.clone(warnedOrder),
	}
end

function KitAssets._SetEnabled(on: boolean?)
	assertStudio("_SetEnabled")
	override = on
end

function KitAssets._Resolve(key: string, opts: ResolveOptions): Instance?
	assertStudio("_Resolve")
	if type(key) ~= "string" then
		return nil
	end
	local template = resolve(key, opts.enabled == true, opts.rows or ROWS, opts.assets)
	return template
end

function KitAssets._ClearWarned()
	assertStudio("_ClearWarned")
	table.clear(warned)
	table.clear(warnedOrder)
end

return KitAssets
