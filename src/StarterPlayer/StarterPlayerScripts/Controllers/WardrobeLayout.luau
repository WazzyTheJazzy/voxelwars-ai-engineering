--!strict
--[[
	WardrobeLayout (client)
	=======================
	The dressing room's layout rows on LockerPanel (architecture-wardrobe.md section 6, 2a): Theme.Wardrobe.Layout's
	Enter rows, then one element row set per layout, Side (desktop) or the phone sheet, Collapsed or Expanded (which
	applies over Collapsed). It keeps every property a row touches before the first change and puts each one back
	exactly at Leave, so today's Locker is untouched by a visit. It requires only Theme and Shared.WardrobeRules (no
	LocalPlayer, no UIKit), so ui/99 runs it on clones in fixed frames. PH-2: the phone's side column, mode
	"PhoneSide", is one row set on the kept values, as Side is (no sheet, so the Sheet attribute stays nil). PH-2b:
	Choose names the group tab you are on with Theme.Wardrobe.Layout.Chosen's rows, which only the side column has.
	  Enter(panel)                        keeps every row property's value, then applies the Enter rows
	  Apply(panel, mode, sheet, content?) mode "Side" | "Sheet" | "PhoneSide", sheet "Collapsed" | "Expanded" (read
	                                      for Sheet only); content is the panel's size in px (default: its parent's
	                                      measured size, else Theme.Wardrobe.Camera.NominalViewport). Sets
	                                      LockerPanel's Layout and Sheet
	  Choose(panel, chosen)               PH-2b, after Apply: every element row under Chosen.Strip back to the applied
	                                      layout's own rows, then the Chosen rows of that layout on the tab `chosen`
	                                      (a child of the strip). Nothing without Chosen rows for the applied layout
	                                      (Side, the sheet, a Theme from before PH-2b) or before Enter
	  Leave(panel)                        every kept value back, the Layout and Sheet attributes cleared
	  Kept(panel)                         how many properties are kept (for the checks)
	A row path is relative to LockerPanel; a segment "@Class" is the first child of that class. FreeAt places an
	element at a share of WardrobeRules.FreeRect plus an offset; Copy applies another Theme table's rows.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))

local ROOM = Theme.Wardrobe
local LAYOUT = ROOM.Layout
local ATTR = ROOM.Attributes
local UNSET = Theme.Kit.ViewportUnsetMax
local SPECIAL: { [string]: boolean } = { FreeAt = true, Copy = true }
local SIDE = "Side"
local SHEET = "Sheet"
local COLLAPSED = "Collapsed"
local EXPANDED = "Expanded"
local PHONE_SIDE = "PhoneSide"
local CLASS_MARK = "@"

type Kept = { [Instance]: { [string]: any } }

local WardrobeLayout = {}

local kept: { [Instance]: Kept } = {}
local warned: { [string]: boolean } = {}

local function warnOnce(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[WardrobeLayout] " .. text)
	end
end

local function resolve(panel: Instance, path: string): Instance?
	if path == "" then
		return panel
	end
	local node: Instance? = panel
	for segment in string.gmatch(path, "[^%.]+") do
		if not node then
			return nil
		end
		if string.sub(segment, 1, 1) == CLASS_MARK then
			node = node:FindFirstChildOfClass(string.sub(segment, 2))
		else
			node = node:FindFirstChild(segment)
		end
	end
	return node
end

local function copyRows(names: { string }): { [string]: any }?
	local node: any = Theme
	for _, name in names do
		node = if type(node) == "table" then node[name] else nil
	end
	return if type(node) == "table" then node else nil
end

-- Every property a row set touches, Copy rows expanded and FreeAt as Position.
local function propertiesOf(rows: { [string]: any }): { string }
	local names: { string } = {}
	for name, value in rows do
		if name == "FreeAt" then
			table.insert(names, "Position")
		elseif name == "Copy" then
			for copied in copyRows(value) or {} do
				table.insert(names, copied)
			end
		elseif not SPECIAL[name] then
			table.insert(names, name)
		end
	end
	return names
end

local function keep(store: Kept, inst: Instance, property: string)
	local entry = store[inst]
	if not entry then
		entry = {}
		store[inst] = entry
	end
	if entry[property] == nil then
		local ok, value = pcall(function(): any
			return (inst :: any)[property]
		end)
		if ok then
			entry[property] = value
		else
			warnOnce(inst.Name .. " has no " .. property)
		end
	end
end

local function set(inst: Instance, property: string, value: any)
	local ok = pcall(function()
		(inst :: any)[property] = value
	end)
	if not ok then
		warnOnce("could not set " .. inst.Name .. "." .. property)
	end
end

local function contentOf(panel: Instance, content: Vector2?): Vector2
	if content then
		return content
	end
	local parent = panel.Parent
	if parent and parent:IsA("GuiBase2d") then
		local size = parent.AbsoluteSize
		if size.X > UNSET and size.Y > UNSET then
			return size
		end
	end
	return ROOM.Camera.NominalViewport
end

local function applyRows(inst: Instance, rows: { [string]: any }, free: WardrobeRules.Rect)
	for name, value in rows do
		if name == "FreeAt" then
			local at: Vector2 = value.At
			local offset: Vector2 = value.Offset or Vector2.zero
			set(
				inst,
				"Position",
				UDim2.fromOffset(
					free.X + at.X * free.W + offset.X,
					free.Y + at.Y * free.H + offset.Y
				)
			)
		elseif name == "Copy" then
			for copied, copiedValue in copyRows(value) or {} do
				set(inst, copied, copiedValue)
			end
		else
			set(inst, name, value)
		end
	end
end

local function restore(store: Kept)
	for inst, properties in store do
		if inst.Parent then
			for property, value in properties do
				set(inst, property, value)
			end
		end
	end
end

function WardrobeLayout.Enter(panel: Instance)
	if kept[panel] then
		restore(kept[panel])
	end
	local store: Kept = {}
	kept[panel] = store
	for path, rows in LAYOUT.Enter do
		local inst = resolve(panel, path)
		if inst then
			for _, property in propertiesOf(rows) do
				keep(store, inst, property)
			end
		end
	end
	for _, element in LAYOUT.Elements do
		local inst = resolve(panel, element.Path)
		if inst then
			for _, key in { SIDE, COLLAPSED, EXPANDED, PHONE_SIDE } do
				if element[key] then
					for _, property in propertiesOf(element[key]) do
						keep(store, inst, property)
					end
				end
			end
		else
			warnOnce("LockerPanel." .. element.Path .. " is missing")
		end
	end
	local free = { X = 0, Y = 0, W = 0, H = 0 }
	for path, rows in LAYOUT.Enter do
		local inst = resolve(panel, path)
		if inst then
			applyRows(inst, rows, free)
		end
	end
end

function WardrobeLayout.Apply(panel: Instance, mode: string, sheet: string, content: Vector2?)
	local store = kept[panel]
	if not store then
		WardrobeLayout.Enter(panel)
		store = kept[panel]
	end
	restore(store)
	local size = contentOf(panel, content)
	local layoutMode = if mode == SHEET
		then SHEET
		elseif mode == PHONE_SIDE then PHONE_SIDE
		else SIDE
	local sheetState = if layoutMode == SHEET and sheet == EXPANDED then EXPANDED else COLLAPSED
	local free = WardrobeRules.FreeRect(layoutMode, sheetState, size, Vector2.zero, size)
	for path, rows in LAYOUT.Enter do
		local inst = resolve(panel, path)
		if inst then
			applyRows(inst, rows, free)
		end
	end
	local keys = if layoutMode == SIDE
		then { SIDE }
		elseif layoutMode == PHONE_SIDE then { PHONE_SIDE }
		elseif sheetState == EXPANDED then { COLLAPSED, EXPANDED }
		else { COLLAPSED }
	for _, key in keys do
		for _, element in LAYOUT.Elements do
			local rows = element[key]
			local inst = if rows then resolve(panel, element.Path) else nil
			if inst and rows then
				applyRows(inst, rows, free)
			end
		end
	end
	panel:SetAttribute(ATTR.Layout, layoutMode)
	panel:SetAttribute(ATTR.Sheet, if layoutMode == SHEET then sheetState else nil)
end

-- PH-2b: the row keys the panel's last Apply used, read back from its Layout and Sheet attributes (Apply's own choice).
local function appliedKeys(panel: Instance): { string }
	local layoutMode = panel:GetAttribute(ATTR.Layout)
	if layoutMode == SIDE or layoutMode == PHONE_SIDE then
		return { layoutMode }
	elseif layoutMode == SHEET then
		return if panel:GetAttribute(ATTR.Sheet) == EXPANDED
			then { COLLAPSED, EXPANDED }
			else { COLLAPSED }
	end
	return {}
end

function WardrobeLayout.Choose(panel: Instance, chosen: string)
	local spec = (LAYOUT :: any).Chosen
	if type(spec) ~= "table" or type(spec.Strip) ~= "string" or not kept[panel] then
		return -- a Theme from before PH-2b, or the room is not entered
	end
	local keys = appliedKeys(panel)
	local named = false
	for _, key in keys do
		named = named or type(spec[key]) == "table"
	end
	if not named then
		return -- Side and the sheet have no Chosen rows: the desktop and the rollback are untouched
	end
	local prefix = spec.Strip .. "."
	local none: WardrobeRules.Rect = { X = 0, Y = 0, W = 0, H = 0 } -- ValidateRows refuses FreeAt here
	for _, key in keys do -- every tab and its parts back to the layout's own rows first
		for _, element in LAYOUT.Elements do
			local own = element[key]
			local inst = if own and string.sub(element.Path, 1, #prefix) == prefix
				then resolve(panel, element.Path)
				else nil
			if inst then
				applyRows(inst, own, none)
			end
		end
	end
	local tab = resolve(panel, prefix .. chosen)
	if not tab then
		return
	end
	for _, key in keys do
		for path, rows in spec[key] or {} do
			local inst = resolve(tab, path)
			if inst then
				applyRows(inst, rows, none)
			end
		end
	end
end

function WardrobeLayout.Leave(panel: Instance)
	local store = kept[panel]
	kept[panel] = nil
	if store then
		restore(store)
	end
	panel:SetAttribute(ATTR.Layout, nil)
	panel:SetAttribute(ATTR.Sheet, nil)
end

function WardrobeLayout.Kept(panel: Instance): number
	local store = kept[panel]
	local count = 0
	for _, properties in store or {} do
		for _ in properties do
			count += 1
		end
	end
	return count
end

return WardrobeLayout
