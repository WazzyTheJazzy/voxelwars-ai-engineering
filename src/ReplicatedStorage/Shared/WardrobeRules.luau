--!strict
--[[
	WardrobeRules
	=============
	Every dressing-room decision as a pure function (architecture-wardrobe.md section 4, 2a), so the client room, the
	server harness and ui/99's Edit check all get one answer. It reads Config, Theme and Shared.ClassKits and never
	touches an instance.
	  ValidateRows(theme?, meta?)      C133 Rows: the problems in Theme.Wardrobe and Meta.Wardrobe (or copies of them);
	                                   PH-2b: Layout.Chosen's rows can be kept, reset and restored on every group tab
	  GroupOf(slot)                    the Meta.Wardrobe.Groups Id that holds a chip
	  ChipShown(slot, view, flags?)    at least one row of that slot shows (ClassKits.ShowsInRoom); no rows: hidden
	  Wearable(slot)                   Locker_Equip takes the slot (Meta.Slots: Outfit only while Theme.KitArt is on)
	  ShotFor(slot)                    the Theme.Wardrobe.ChipShots name and its Shots row
	  FreeRect(mode, sheet, viewport, contentOrigin, content)  the stage the list leaves free, in viewport px; mode
	                                   "Side", "Sheet" (sheet "Collapsed" | "Expanded") or "PhoneSide" (PH-2)
	  ShotRow(row, free)               PH-2: the Shots row with its PhoneSide fields merged over a copy on the
	                                   PhoneSide rect (free.Side), else the row itself; BoxFor and SolveShot take it
	  BoxFor(row, free, lapAngle?)     the box a shot frames: its Box, or its Detail on the expanded sheet
	  SolveShot(row, box, viewport, free, zoom?)  camera CFrame in stage model space, vertical FOV, fits
	  Project(cf, fov, viewport, point)  a pinhole projection to viewport px, no Camera instance
	  BoardRowPx(cf, fov, viewport)    the easel's row height on screen
	  LapPoint(angle), FollowBox(angle)  the clone's spot on the Drop Trail lap, and the Follow box (Solve.FollowBox) there
	  FollowCamera(cf, fov, angle, viewport, free)  the Follow shot's camera and FOV at a lap angle: inside
	                                   Room.CameraBox, the Follow box centred on the free rect
	  Pool(crateId, rarity)            Shared.LootRules.Pool (CrateService.Pool's rule) on Config
	  PerItem(id, crateId)             Shared.LootRules.PerItem: percent of one open; nil if not in c
	  ActionCase(row, view, state)     the action bar for a selected card (spec section 6). Slice 12: a chest counts
	                                   only while LootRules.IsOpen at state.Now, and is closed to the player when
	                                   LootRules.Blocked; with none usable and a known "no" (state.PolicyKnown), the
	                                   Workshop's offer (LootRules.WorkshopOffer) is the line and the main button
	  ItemFxNote(row)                  Slice 11: "Mythic effect: Ember Spiral" (Meta.Wardrobe.Copy.ItemFx) for a hat or
	                                   cape with a Meta.Cosmetics.ItemFx row; nil otherwise, and always with the switch off
	R2-S10-FEEL (Theme.Wardrobe.WearFeel, Meta.Wardrobe.WearMaterial); a nil or unknown row never errors:
	  WearMaterial(id)                 the Studio override, else Meta.Wardrobe.WearMaterial[id], else WearMaterialDefault
	  TryOnSounds(row)                 a kit slot: { its material's key }, plus WearFeel.Sounds.Rare from RareFrom up;
	                                   any other row, or a material with no key: Sounds.TryOn
	  WearSounds(row)                  Sounds.Wear, plus the material's key for a kit slot
	  SparkleFor(row, anyRarity?)      Kind "Wear" from WearFeel.Sparkle.From up (Counts, LowEndShare, the rarity's
	                                   colour or Gradient), else Kind "Room" (Sparkle's Count and LowEndCount, no
	                                   colour); anyRarity: every rarity takes the Wear kind (SparkleAnyRarity's control)
	Studio only: _SetWearMaterial(map?) (nil = Meta's table; this VM only).
	A Rect is { X, Y, W, H } with the flags FreeRect sets: Detail (the expanded sheet), Phone (a phone layout: the sheet
	or the side column) and, on the PhoneSide rect only, Side (PH-2: ShotRow reads it).
]]

local Shared = script.Parent
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Theme = require(Shared:WaitForChild("Theme"))

local META = Config.Meta
local COS = META.Cosmetics
local ROOM = Theme.Wardrobe
local SOLVE = ROOM.Solve
local CORNER_SIGNS = {
	Vector3.new(1, 1, 1),
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, 1, 1),
	Vector3.new(-1, 1, -1),
	Vector3.new(-1, -1, 1),
	Vector3.new(-1, -1, -1),
}
local BEHIND = Vector2.new(-math.huge, -math.huge)
local FOLLOW = "Follow"
local SIDE = "Side"
local SHEET = "Sheet"
local EXPANDED = "Expanded"
local COLLAPSED = "Collapsed"
local PHONE_SIDE = "PhoneSide" -- PH-2: the phone's side column (Theme.Wardrobe.Layout.PhoneMode)
-- The Shots fields a row's PhoneSide table may set (ShotRow merges them; ValidateRows refuses any other).
local SIDE_SHOT_FIELDS: { [string]: boolean } =
	{ Yaw = true, Pitch = true, Fov = true, Margin = true, Fill = true, PhoneBox = true }
-- PH-2b: the row sets Layout.Chosen may carry (an Elements row key), and the row names WardrobeLayout.Choose cannot apply
-- on a tab (it has no free rect, and a Copy row names another table, not a property ValidateRows can match).
local CHOSEN_MODES: { [string]: boolean } =
	{ [SIDE] = true, [COLLAPSED] = true, [EXPANDED] = true, [PHONE_SIDE] = true }
local CHOSEN_REFUSED: { [string]: boolean } = { FreeAt = true, Copy = true }
local CHOSEN_STRIP = "Strip"
-- The copy issues #2 and #3 fixed (the Name Color and Drop Trail hints promised more than the game does).
local FIXED_HINTS =
	{ NameColor = "Your name above your head", DropTrail = "Follows you as you run" }

export type Rect = {
	X: number,
	Y: number,
	W: number,
	H: number,
	Detail: boolean?,
	Phone: boolean?,
	Side: boolean?,
}
export type Box = { Center: Vector3, Size: Vector3 }
export type Main = {
	Kind: string,
	Label: string,
	Panel: string?,
	Page: string?,
	Source: string?,
	Key: string?,
}
export type Case = {
	Line: string,
	Note: string?,
	Main: Main,
	Secondary: { Kind: string, Label: string },
}
export type CaseState = {
	TryingOn: boolean,
	OnYou: boolean,
	PaidRandomAllowed: boolean,
	DevSale: boolean,
	OfferHook: boolean,
	PriceText: ((currency: string, amount: number) -> string)?,
	PolicyKnown: boolean?, -- Slice 12: the policy answer has come (PaidRandomAllowed is not nil)
	Now: number?, -- Slice 12: server time for a seasonal chest's window (os.time() when nil)
}
export type Sparkle = { Kind: string, Count: number, LowEndCount: number, Colors: ColorSequence? }

-- SparkleFor's two kinds: WearFeel's box of sparks, or the 2a room burst.
local SPARKLE_WEAR = "Wear"
local SPARKLE_ROOM = "Room"

local WardrobeRules = {}

-- SparkleFor's Kind values, for its callers.
WardrobeRules.SparkleKinds = table.freeze({ Wear = SPARKLE_WEAR, Room = SPARKLE_ROOM })

local wearMaterialOverride: { [string]: string }? = nil -- _SetWearMaterial (Studio): replaces Meta's table

local function rankOf(rarity: any): number
	local row = if type(rarity) == "string" then META.Rarities[rarity] else nil
	return if row then row.Rank else 0
end

-- Problems in a WearFeel row set (theme: Theme.Wardrobe or a copy; rows: Meta.Wardrobe or a copy).
local function wearFeelProblems(room: any, rows: any, add: (string) -> ())
	local feel = room.WearFeel
	if type(feel) ~= "table" then
		add("WearFeel is missing")
		return
	end
	local sounds, sparkle, motion = feel.Sounds, feel.Sparkle, feel.Motion
	if type(sounds) ~= "table" or type(sparkle) ~= "table" or type(motion) ~= "table" then
		add("WearFeel needs Sounds, Sparkle and Motion")
		return
	end
	local materials = sounds.Material or {}
	for id, material in rows.WearMaterial or {} do
		if not materials[material] then
			add(
				"WearMaterial."
					.. tostring(id)
					.. " "
					.. tostring(material)
					.. " is not a Sounds.Material key"
			)
		end
	end
	if not materials[rows.WearMaterialDefault] then
		add("WearMaterialDefault is not a Sounds.Material key")
	end
	for field, value in { RareFrom = sounds.RareFrom, ["Sparkle.From"] = sparkle.From } do
		if rankOf(value) == 0 then
			add("WearFeel." .. field .. " is not a Meta.Rarities key")
		end
	end
	local range = sparkle.CountRange
	local low = if type(range) == "table" then range[1] else nil
	local high = if type(range) == "table" then range[2] else nil
	if type(low) ~= "number" or type(high) ~= "number" or low > high then
		add("WearFeel.Sparkle.CountRange is not a range")
	else
		for rarity, count in sparkle.Counts or {} do
			if rankOf(rarity) == 0 then
				add("WearFeel.Sparkle.Counts." .. tostring(rarity) .. " is not a Meta.Rarities key")
			elseif type(count) ~= "number" or count < low or count > high then
				add("WearFeel.Sparkle.Counts." .. tostring(rarity) .. " is outside CountRange")
			end
		end
		if type(sparkle.Counts) ~= "table" or not sparkle.Counts[sparkle.From] then
			add("WearFeel.Sparkle.Counts has no row for From")
		end
	end
	if type(sparkle.Pad) ~= "number" or sparkle.Pad <= 1 then
		add("WearFeel.Sparkle.Pad is not above 1")
	end
	if
		type(sparkle.LowEndShare) ~= "number"
		or sparkle.LowEndShare <= 0
		or sparkle.LowEndShare > 1
	then
		add("WearFeel.Sparkle.LowEndShare is not in (0, 1]")
	end
	for _, field in { "Template", "HolderName" } do
		if type(sparkle[field]) ~= "string" or sparkle[field] == "" then
			add("WearFeel.Sparkle." .. field .. " is not a name")
		end
	end
	local joint = motion.JointName
	local kitJoints = Theme.KitArt.Joints
	if type(joint) ~= "string" or joint == "" then
		add("WearFeel.Motion.JointName is empty")
	elseif
		joint == Config.Anim.CapeJointName
		or table.find(Config.Anim.Joints, joint) ~= nil
		or joint == kitJoints.Spin
		or string.sub(joint, 1, #kitJoints.HingePrefix) == kitJoints.HingePrefix
	then
		add("WearFeel.Motion.JointName is a joint the rig or the kit wear already uses")
	end
	local maxSeconds = motion.MaxSeconds
	local function seconds(label: string, value: any)
		if type(maxSeconds) ~= "number" or type(value) ~= "number" or value > maxSeconds then
			add("WearFeel.Motion." .. label .. " runs longer than MaxSeconds")
		end
	end
	local hat, cape, outfit = motion.Hat, motion.Cape, motion.Outfit
	if type(hat) ~= "table" or type(cape) ~= "table" or type(outfit) ~= "table" then
		add("WearFeel.Motion needs Hat, Cape and Outfit")
		return
	end
	seconds("Hat", hat.Motion and hat.Motion.Duration)
	local rowCount = Theme.KitArt.Parts.RowCount
	if type(cape.RowGapSeconds) == "number" and cape.Motion then
		seconds("Cape", (rowCount - 1) * cape.RowGapSeconds + cape.Motion.Duration)
	else
		add("WearFeel.Motion.Cape needs RowGapSeconds and Motion")
	end
	local lastOrder = 0
	for _, order in outfit.Order or {} do
		if type(order) == "number" then
			lastOrder = math.max(lastOrder, order)
		end
	end
	if type(outfit.GapSeconds) == "number" and outfit.Motion then
		seconds("Outfit", lastOrder * outfit.GapSeconds + outfit.Motion.Duration)
	else
		add("WearFeel.Motion.Outfit needs GapSeconds and Motion")
	end
	-- FEEL fix round 1: a card's try-on waits at most Load.MaxSeconds (a missing row stalls the room's frame step while
	-- a try-on waits), and the below-Epic burst takes Sparkle.RoomColor.
	local load = feel.Load
	if type(load) ~= "table" or type(load.MaxSeconds) ~= "number" or load.MaxSeconds <= 0 then
		add("WearFeel.Load.MaxSeconds is not above 0")
	end
	-- Fix round 2, revision 2: the wait's two floors are seconds below the cap (a missing one stalls the frame step;
	-- one at the cap makes every first tap wait the cap), each also at least MinFrames drawn frames (1 or more, so the
	-- renderer has drawn the veiled copy before a swap), and the copy is veiled under 1 (at 1 it is not drawn, so it
	-- fetches nothing) in a Folder with a name.
	if type(load) == "table" then
		local cap = load.MaxSeconds
		for _, field in { "MinSeconds", "SettleSeconds" } do
			local floor = load[field]
			if type(floor) ~= "number" or floor < 0 or (type(cap) == "number" and floor >= cap) then
				add("WearFeel.Load." .. field .. " is not from 0 to below MaxSeconds")
			end
		end
		local frames = load.MinFrames
		if type(frames) ~= "number" or frames < 1 or frames ~= math.floor(frames) then
			add("WearFeel.Load.MinFrames is not a whole number of frames from 1")
		end
		local veil = load.VeilTransparency
		if type(veil) ~= "number" or veil <= 0 or veil >= 1 then
			add("WearFeel.Load.VeilTransparency is not between 0 and 1")
		end
		if type(load.WarmName) ~= "string" or load.WarmName == "" then
			add("WearFeel.Load.WarmName is not a name")
		end
	end
	if typeof(sparkle.RoomColor) ~= "Color3" then
		add("WearFeel.Sparkle.RoomColor is not a Color3")
	end
end

-- PH-2b: whether an Elements row set of `mode` on `path` sets `property` (Enter keeps it, Choose's reset puts it back).
local function hasElementRow(elements: any, path: string, mode: string, property: string): boolean
	for _, element in elements do
		local own = if type(element) == "table" and element.Path == path then element[mode] else nil
		if type(own) == "table" and own[property] ~= nil then
			return true
		end
	end
	return false
end

-- PH-2b: problems in Layout.Chosen (WardrobeLayout.Choose's rows on the chosen group tab under Chosen.Strip). Every
-- property it sets on a tab must also have an Elements row of the same mode there, on every tab, so Enter keeps it,
-- Choose's reset puts the other tabs back and Leave restores it. No Chosen row: nothing to judge.
local function chosenProblems(layout: any, rows: any, add: (string) -> ())
	local chosen = if type(layout) == "table" then layout.Chosen else nil
	if chosen == nil then
		return
	end
	local strip = if type(chosen) == "table" then chosen[CHOSEN_STRIP] else nil
	if type(strip) ~= "string" or strip == "" then
		add("Layout.Chosen.Strip is not a path")
		return
	end
	local elements = if type(layout.Elements) == "table" then layout.Elements else {}
	local tabs: { string } = {}
	for _, group in rows.Groups or {} do
		table.insert(tabs, strip .. "." .. tostring(group.Id) .. tostring(rows.GroupTabSuffix))
	end
	for mode, tabRows in chosen do
		if mode == CHOSEN_STRIP then
			continue
		end
		if not CHOSEN_MODES[mode] then
			add(
				string.format(
					"Layout.Chosen.%s is not Side, Collapsed, Expanded or PhoneSide",
					tostring(mode)
				)
			)
			continue
		end
		if type(tabRows) ~= "table" then
			add("Layout.Chosen." .. mode .. " is not a table of rows")
			continue
		end
		for path, row in tabRows do
			local where = string.format("Layout.Chosen.%s[%q]", mode, tostring(path))
			if type(path) ~= "string" or type(row) ~= "table" then
				add(where .. " is not a path and a row")
				continue
			end
			for property in row do
				if CHOSEN_REFUSED[property] then
					add(where .. " sets " .. tostring(property) .. ", which Choose cannot apply")
					continue
				end
				for _, tab in tabs do
					local target = if path == "" then tab else tab .. "." .. path
					if not hasElementRow(elements, target, mode, property) then
						add(
							string.format(
								"%s sets %s with no Elements %s row on %s",
								where,
								tostring(property),
								mode,
								target
							)
						)
					end
				end
			end
		end
		-- Choose re-applies the strip's own rows without a free rect, so none of them may place by FreeAt.
		for _, element in elements do
			local path = if type(element) == "table" then element.Path else nil
			local own = if type(path) == "string" then element[mode] else nil
			if
				type(own) == "table"
				and own.FreeAt ~= nil
				and string.sub(path, 1, #strip + 1) == strip .. "."
			then
				add(
					string.format(
						"Layout.Elements %s %s places by FreeAt under Chosen.Strip",
						path,
						mode
					)
				)
			end
		end
	end
end

-- ─── Rows ──────────────────────────────────────────────────────────────────

function WardrobeRules.ValidateRows(theme: any?, meta: any?): { string }
	local room: any = theme or ROOM
	local rows: any = meta or META.Wardrobe
	local problems: { string } = {}
	local function add(text: string)
		table.insert(problems, text)
	end
	if type(room) ~= "table" or type(rows) ~= "table" then
		return { "no Theme.Wardrobe or Meta.Wardrobe" }
	end
	local seen: { [string]: string } = {}
	local count = 0
	for _, group in rows.Groups or {} do
		for _, chip in group.Chips or {} do
			if seen[chip] then
				add(
					"chip "
						.. tostring(chip)
						.. " is in "
						.. seen[chip]
						.. " and "
						.. tostring(group.Id)
				)
			else
				seen[chip] = tostring(group.Id)
				count += 1
			end
			if not room.ChipShots[chip] then
				add("chip " .. tostring(chip) .. " has no ChipShots row")
			end
			if type(rows.Hints[chip]) ~= "string" then
				add("chip " .. tostring(chip) .. " has no Hint")
			end
			if type(rows.ChipLabels[chip]) ~= "string" then
				add("chip " .. tostring(chip) .. " has no ChipLabels row")
			end
		end
	end
	for chip in room.ChipShots do
		if not seen[chip] then
			add("ChipShots." .. tostring(chip) .. " is in no group")
		end
	end
	if count == 0 then
		add("no chips")
	end
	if rows.DefaultChip and seen[rows.DefaultChip] ~= rows.DefaultGroup then
		add("DefaultChip is not in DefaultGroup")
	end
	local camera = room.Camera
	for name, shot in room.Shots do
		if not room.Boxes[shot.Box] then
			add("Shots." .. name .. ".Box " .. tostring(shot.Box) .. " is not a Boxes key")
		end
		if shot.Detail ~= FOLLOW and not room.Boxes[shot.Detail] then
			add("Shots." .. name .. ".Detail " .. tostring(shot.Detail) .. " is not a Boxes key")
		end
		if shot.PhoneBox and not room.Boxes[shot.PhoneBox] then
			add("Shots." .. name .. ".PhoneBox is not a Boxes key")
		end
		if type(shot.Fov) ~= "number" or shot.Fov < camera.FovMin or shot.Fov > camera.FovMax then
			add(
				"Shots."
					.. name
					.. ".Fov "
					.. tostring(shot.Fov)
					.. " is outside the camera's range"
			)
		end
		if shot.FaceAnchor and not table.find(room.Required, shot.FaceAnchor) then
			add("Shots." .. name .. ".FaceAnchor is not a Required stage child")
		end
	end
	for chip, shotName in room.ChipShots do
		if not room.Shots[shotName] then
			add("ChipShots." .. tostring(chip) .. " names no Shots row")
		end
	end
	-- PH-2: the phone layout's rows. A Theme with no PhoneMode row is one from before it (the sheet): nothing new to judge.
	local layout = room.Layout
	local phoneMode = if type(layout) == "table" then layout.PhoneMode else nil
	if phoneMode ~= nil then
		if phoneMode ~= SHEET and phoneMode ~= PHONE_SIDE then
			add("Layout.PhoneMode " .. tostring(phoneMode) .. " is not Sheet or PhoneSide")
		end
		local margins = if type(layout.Free) == "table" then layout.Free[PHONE_SIDE] else nil
		local fourMargins = type(margins) == "table"
		for _, edge in { "Left", "Top", "Right", "Bottom" } do
			fourMargins = fourMargins and type(margins[edge]) == "number"
		end
		if not fourMargins then
			add("Layout.Free.PhoneSide is not four margins")
		end
	end
	for name, shot in room.Shots do
		local over = shot.PhoneSide
		if over == nil then
			continue
		end
		if type(over) ~= "table" then
			add("Shots." .. name .. ".PhoneSide is not a table")
			continue
		end
		for field in over do
			if not SIDE_SHOT_FIELDS[field] then
				add(
					"Shots."
						.. name
						.. ".PhoneSide."
						.. tostring(field)
						.. " is not a ShotRow field"
				)
			end
		end
		if over.PhoneBox ~= nil and not room.Boxes[over.PhoneBox] then
			add("Shots." .. name .. ".PhoneSide.PhoneBox is not a Boxes key")
		end
		if
			over.Fov ~= nil
			and (type(over.Fov) ~= "number" or over.Fov < camera.FovMin or over.Fov > camera.FovMax)
		then
			add("Shots." .. name .. ".PhoneSide.Fov is outside the camera's range")
		end
	end
	chosenProblems(layout, rows, add)
	for chip, text in FIXED_HINTS do
		if rows.Hints[chip] ~= text then
			add("Hints." .. chip .. " is not the fixed copy")
		end
	end
	local gaps = META.Remote.Gaps
	local gap = gaps.Locker_Equip or gaps.Default
	if type(room.WearAll.GapMargin) ~= "number" or gap + room.WearAll.GapMargin < gap then
		add("WearAll paces under the Locker_Equip gap")
	end
	if type(room.WearAll.ConfirmSeconds) ~= "number" or room.WearAll.ConfirmSeconds <= 0 then
		add("WearAll.ConfirmSeconds is not a time")
	end
	local times = room.Times
	if not (times.Uncover > times.Cut) or not (times.CloseUncover > times.CloseCut) then
		add("an Uncover comes before its Cut")
	end
	if room.Enabled ~= (Config.IsStudio and Theme.KitArt.Enabled) then
		add("Theme.Wardrobe.Enabled is not (Studio and kit art on)")
	end
	wearFeelProblems(room, rows, add)
	return problems
end

function WardrobeRules.GroupOf(slot: string): string?
	for _, group in META.Wardrobe.Groups do
		if table.find(group.Chips, slot) then
			return group.Id
		end
	end
	return nil
end

function WardrobeRules.ChipShown(slot: string, view: any, flags: ClassKits.Flags?): boolean
	for _, row in COS.List do
		if row.Slot == slot and ClassKits.ShowsInRoom(row, view, flags) then
			return true
		end
	end
	return false
end

function WardrobeRules.Wearable(slot: string): boolean
	return table.find(META.Slots, slot) ~= nil
end

function WardrobeRules.ShotFor(slot: string): (string, any)
	local name = ROOM.ChipShots[slot] or ROOM.ChipShots[META.Wardrobe.DefaultChip]
	return name, ROOM.Shots[name]
end

-- ─── Wear feel (R2-S10-FEEL) ───────────────────────────────────────────────

function WardrobeRules.WearMaterial(id: string): string
	local map = wearMaterialOverride or META.Wardrobe.WearMaterial
	local material = if type(id) == "string" then map[id] else nil
	return if type(material) == "string" then material else META.Wardrobe.WearMaterialDefault
end

-- The row's material key, or nil when its slot takes no material (or the material has no key).
local function materialKey(row: any): string?
	local sounds = ROOM.WearFeel.Sounds
	if type(row) ~= "table" or type(row.Id) ~= "string" or not sounds.KitSlots[row.Slot] then
		return nil
	end
	return sounds.Material[WardrobeRules.WearMaterial(row.Id)]
end

function WardrobeRules.TryOnSounds(row: any): { string }
	local key = materialKey(row)
	if not key then
		return table.clone(ROOM.Sounds.TryOn)
	end
	local sounds = ROOM.WearFeel.Sounds
	local keys = { key }
	if rankOf(row.Rarity) >= rankOf(sounds.RareFrom) then
		table.insert(keys, sounds.Rare)
	end
	return keys
end

function WardrobeRules.WearSounds(row: any): { string }
	local keys = table.clone(ROOM.Sounds.Wear)
	local key = materialKey(row)
	if key then
		table.insert(keys, key)
	end
	return keys
end

function WardrobeRules.SparkleFor(row: any, anyRarity: boolean?): Sparkle
	local feel = ROOM.WearFeel.Sparkle
	local rarity = if type(row) == "table" and type(row.Rarity) == "string" then row.Rarity else nil
	local rank = rankOf(rarity)
	if anyRarity == true or (rank > 0 and rank >= rankOf(feel.From)) then
		local count = (if rarity then feel.Counts[rarity] else nil) or feel.Counts[feel.From]
		local gradient: ColorSequence? = if rarity and feel.Gradient[rarity]
			then Theme.RarityGradients[rarity]
			else nil
		local flat = if rarity and META.Rarities[rarity]
			then META.Rarities[rarity].Color
			else Color3.new(1, 1, 1)
		return {
			Kind = SPARKLE_WEAR,
			Count = count,
			LowEndCount = math.max(1, math.floor(count * feel.LowEndShare)),
			Colors = if typeof(gradient) == "ColorSequence"
				then gradient
				else ColorSequence.new(flat),
		}
	end
	local burst = ROOM.Sparkle
	return {
		Kind = SPARKLE_ROOM,
		Count = burst.Count,
		LowEndCount = burst.LowEndCount,
		Colors = nil,
	}
end

function WardrobeRules._SetWearMaterial(map: { [string]: string }?)
	assert(Config.IsStudio, "WardrobeRules._SetWearMaterial runs in Studio only")
	wearMaterialOverride = map
end

-- ─── Framing ───────────────────────────────────────────────────────────────

function WardrobeRules.FreeRect(
	mode: string,
	sheet: string,
	viewport: Vector2,
	contentOrigin: Vector2,
	content: Vector2
): Rect
	local layout = ROOM.Layout
	-- PH-2: the side column's margins hold its width (Free.PhoneSide.Right), so it takes no ListShare.
	local side = mode == PHONE_SIDE
	local key = if side
		then PHONE_SIDE
		elseif mode == SHEET then (if sheet == EXPANDED then EXPANDED else COLLAPSED)
		else SIDE
	local margins = layout.Free[key]
	local list = if key == SIDE
		then math.clamp(content.X * layout.ListShare, layout.ListMin, layout.ListMax)
		else 0
	local x = contentOrigin.X + margins.Left
	local y = contentOrigin.Y + margins.Top
	local w = math.max(1, content.X - margins.Left - margins.Right - list)
	local h = math.max(1, content.Y - margins.Top - margins.Bottom)
	-- Never past the viewport's edge, whatever the content measured.
	w = math.max(1, math.min(w, viewport.X - x))
	h = math.max(1, math.min(h, viewport.Y - y))
	local rect: Rect =
		{ X = x, Y = y, W = w, H = h, Detail = key == EXPANDED, Phone = mode == SHEET or side }
	if side then
		rect.Side = true -- set only here, so every other rect is the table it was before PH-2
	end
	return rect
end

-- PH-2: a Shots row as the PhoneSide rect frames it. Its PhoneSide table (Theme.Wardrobe.Shots.<name>.PhoneSide) is
-- merged over a copy of the row when free.Side; any other rect, or a row with no PhoneSide table, gets the row itself.
function WardrobeRules.ShotRow(row: any, free: Rect): any
	local over = if type(row) == "table" and free.Side == true then row.PhoneSide else nil
	if type(over) ~= "table" then
		return row
	end
	local merged = table.clone(row)
	for field, value in over do
		merged[field] = value
	end
	merged.PhoneSide = nil
	return merged
end

function WardrobeRules.LapPoint(angle: number): Vector3
	local radius = ROOM.Lap.Radius
	return Vector3.new(radius * math.sin(angle), 0, radius * math.cos(angle)) -- angle 0: behind the podium
end

function WardrobeRules.FollowBox(angle: number): Box
	local full = ROOM.Boxes[SOLVE.FollowBox]
	return { Center = full.Center + WardrobeRules.LapPoint(angle), Size = full.Size }
end

function WardrobeRules.BoxFor(row: any, free: Rect, lapAngle: number?): Box
	local name = if free.Detail then row.Detail else row.Box
	if free.Phone and row.PhoneBox and not free.Detail then
		name = row.PhoneBox
	end
	if name == FOLLOW then
		return WardrobeRules.FollowBox(lapAngle or 0)
	end
	return ROOM.Boxes[name] or ROOM.Boxes[row.Box]
end

local function focalPx(fov: number, viewport: Vector2): number
	return (viewport.Y / 2) / math.tan(math.rad(fov) / 2)
end

function WardrobeRules.Project(cf: CFrame, fov: number, viewport: Vector2, point: Vector3): Vector2
	local p = cf:PointToObjectSpace(point)
	local depth = -p.Z
	if depth <= 0 then
		return BEHIND
	end
	local f = focalPx(fov, viewport)
	return Vector2.new(viewport.X / 2 + p.X / depth * f, viewport.Y / 2 - p.Y / depth * f)
end

function WardrobeRules.BoardRowPx(cf: CFrame, fov: number, viewport: Vector2): number
	local center = ROOM.Boxes.Board.Center
	local half = Vector3.new(0, ROOM.Board.RowStuds / 2, 0)
	local top = WardrobeRules.Project(cf, fov, viewport, center + half)
	local bottom = WardrobeRules.Project(cf, fov, viewport, center - half)
	if top == BEHIND or bottom == BEHIND then
		return 0
	end
	return math.abs(bottom.Y - top.Y)
end

local function lookDirection(row: any): Vector3
	local yaw = math.rad(row.Yaw)
	local pitch = math.rad(row.Pitch)
	return Vector3.new(
		math.sin(yaw) * math.cos(pitch),
		math.sin(pitch),
		math.cos(yaw) * math.cos(pitch)
	)
end

-- The camera d studs back along the look, shifted sideways so the box centre lands on the free rect's centre.
local function cameraAt(
	row: any,
	box: Box,
	viewport: Vector2,
	free: Rect,
	fov: number,
	d: number
): CFrame
	local dir = lookDirection(row)
	local basis = CFrame.lookAt(Vector3.zero, dir)
	local f = focalPx(fov, viewport)
	local dx = free.X + free.W / 2 - viewport.X / 2
	local dy = free.Y + free.H / 2 - viewport.Y / 2
	local position = box.Center
		- dir * d
		- basis.RightVector * (dx * d / f)
		+ basis.UpVector * (dy * d / f)
	return CFrame.lookAt(position, position + dir)
end

local function projectedBounds(
	cf: CFrame,
	fov: number,
	viewport: Vector2,
	box: Box
): (Vector2, Vector2, boolean)
	local low = Vector2.new(math.huge, math.huge)
	local high = Vector2.new(-math.huge, -math.huge)
	for _, sign in CORNER_SIGNS do
		local point = WardrobeRules.Project(cf, fov, viewport, box.Center + box.Size * sign / 2)
		if point == BEHIND then
			return low, high, false
		end
		low = low:Min(point)
		high = high:Max(point)
	end
	return low, high, true
end

local function fitsAt(
	row: any,
	cf: CFrame,
	fov: number,
	viewport: Vector2,
	free: Rect,
	box: Box
): boolean
	local low, high, front = projectedBounds(cf, fov, viewport, box)
	if not front then
		return false
	end
	if row.Fill then
		if high.Y - low.Y > row.Fill * free.H then
			return false
		end
		return low.X >= free.X
			and high.X <= free.X + free.W
			and low.Y >= free.Y
			and high.Y <= free.Y + free.H
	end
	local margin = row.Margin or 0
	local insetX = free.W * margin / 2 -- shrunk by Margin: half of it each side
	local insetY = free.H * margin / 2
	return low.X >= free.X + insetX
		and high.X <= free.X + free.W - insetX
		and low.Y >= free.Y + insetY
		and high.Y <= free.Y + free.H - insetY
end

-- The closed form at the box's centre plane: a lower bound, since its near face projects larger.
local function closedForm(row: any, box: Box, viewport: Vector2, free: Rect, fov: number): number
	local basis = CFrame.lookAt(Vector3.zero, lookDirection(row))
	local half = box.Size / 2
	local function extent(axis: Vector3): number
		return math.abs(half.X * axis.X) + math.abs(half.Y * axis.Y) + math.abs(half.Z * axis.Z)
	end
	local f = focalPx(fov, viewport)
	if row.Fill then
		return math.max(extent(basis.UpVector) * 2 * f / (row.Fill * free.H), SOLVE.MinDistance)
	end
	local margin = row.Margin or 0
	local width = free.W * (1 - margin)
	local height = free.H * (1 - margin)
	return math.max(
		extent(basis.RightVector) * f / math.max(width / 2, 1),
		extent(basis.UpVector) * f / math.max(height / 2, 1),
		SOLVE.MinDistance
	)
end

local function inBox(position: Vector3): boolean
	local cage = ROOM.Room.CameraBox
	return position.X >= cage.Min.X
		and position.Y >= cage.Min.Y
		and position.Z >= cage.Min.Z
		and position.X <= cage.Max.X
		and position.Y <= cage.Max.Y
		and position.Z <= cage.Max.Z
end

local function clampToBox(cf: CFrame): CFrame
	local cage = ROOM.Room.CameraBox
	local p = cf.Position
	local clamped = p:Max(cage.Min):Min(cage.Max)
	return cf.Rotation + clamped
end

-- The expanded strip's Follow camera at a lap angle: the shot solved at lap angle 0 (cf, fov), moved with the clone and
-- kept inside Room.CameraBox (the lap carries it up to 2 * Lap.Radius toward the front wall, past the cage's Z). Where
-- the cage stops it, it turns with no roll so the Follow box's centre stays on the free rect's centre, and its FOV widens
-- (to FovMax) by the distance the cage took, so the clone keeps its place and size. Unclamped, it is cf moved, exactly.
function WardrobeRules.FollowCamera(
	cf: CFrame,
	fov: number,
	angle: number,
	viewport: Vector2,
	free: Rect
): (CFrame, number)
	local offset = WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0)
	local raw = cf.Position + offset
	local position = clampToBox(cf + offset).Position
	if position == raw then
		return cf + offset, fov -- the cage did not stop it
	end
	local target = WardrobeRules.FollowBox(angle).Center
	local toTarget = target - position
	local kept = toTarget.Magnitude
	if kept < SOLVE.MinDistance then
		return cf + offset, fov
	end
	local camera = ROOM.Camera
	local half = math.tan(math.rad(fov) / 2) * (target - raw).Magnitude / kept
	local widened = math.clamp(2 * math.deg(math.atan(half)), camera.FovMin, camera.FovMax)
	local f = focalPx(widened, viewport)
	-- The free rect's centre as a camera-space ray (Project's convention: x right, y up, depth forward).
	local u = (free.X + free.W / 2 - viewport.X / 2) / f
	local v = -(free.Y + free.H / 2 - viewport.Y / 2) / f
	-- The no-roll yaw and pitch whose ray (dir + right * u + up * v) points at the target, in closed form.
	local heading = math.atan2(toTarget.X, toTarget.Z)
	local elevation = math.atan2(toTarget.Y, Vector2.new(toTarget.X, toTarget.Z).Magnitude)
	local s = math.sqrt(1 + v * v)
	local alpha = math.asin(math.clamp(math.sin(elevation) * math.sqrt(s * s + u * u) / s, -1, 1))
	local pitch = alpha - math.atan(v)
	local yaw = heading + math.atan2(u, s * math.cos(alpha))
	local look = Vector3.new(
		math.sin(yaw) * math.cos(pitch),
		math.sin(pitch),
		math.cos(yaw) * math.cos(pitch)
	)
	return CFrame.lookAt(position, position + look), widened
end

local function sameBox(a: Box, b: Box?): boolean
	return b ~= nil and a.Center:FuzzyEq(b.Center) and a.Size:FuzzyEq(b.Size)
end

-- The smallest distance that fits, at one FOV: the distance, the camera, and whether it fit.
local function solveAt(
	row: any,
	box: Box,
	viewport: Vector2,
	free: Rect,
	fov: number
): (number, CFrame, boolean)
	local d = closedForm(row, box, viewport, free, fov)
	local cf = cameraAt(row, box, viewport, free, fov, d)
	local fits = fitsAt(row, cf, fov, viewport, free, box)
	local steps = 0
	while not fits and steps < SOLVE.MaxSteps do
		steps += 1
		d *= SOLVE.StepGrowth
		cf = cameraAt(row, box, viewport, free, fov, d)
		fits = fitsAt(row, cf, fov, viewport, free, box)
	end
	return d, cf, fits
end

function WardrobeRules.SolveShot(
	row: any,
	box: Box,
	viewport: Vector2,
	free: Rect,
	zoom: number?
): (CFrame, number, boolean)
	local camera = ROOM.Camera
	local fov = math.clamp(row.Fov, camera.FovMin, camera.FovMax)
	local d, cf, fits = solveAt(row, box, viewport, free, fov)
	while not inBox(cf.Position) and fov + SOLVE.FovStep <= camera.FovMax do
		fov += SOLVE.FovStep
		d, cf, fits = solveAt(row, box, viewport, free, fov)
	end
	-- The phone's Frame shot (the collapsed sheet, or PH-2's side column): close enough that the board's rows read
	-- (MinRowPx), on its PhoneBox.
	if
		row.MinRowPx
		and free.Phone
		and not free.Detail
		and row.PhoneBox
		and sameBox(box, ROOM.Boxes[row.PhoneBox])
	then
		local steps = 0
		while
			WardrobeRules.BoardRowPx(cf, fov, viewport) < row.MinRowPx
			and steps < SOLVE.MaxSteps
		do
			steps += 1
			d /= SOLVE.StepGrowth
			cf = cameraAt(row, box, viewport, free, fov, d)
		end
		fits = fits and fitsAt(row, cf, fov, viewport, free, box)
	end
	local scale = math.clamp(zoom or 1, camera.ZoomMin, camera.ZoomMax)
	if scale ~= 1 then
		cf = cameraAt(row, box, viewport, free, fov, d * scale)
	end
	if not inBox(cf.Position) then
		cf = clampToBox(cf)
		if scale == 1 then
			fits = false
		end
	end
	return cf, fov, fits
end

-- ─── Chances ───────────────────────────────────────────────────────────────

function WardrobeRules.Pool(crateId: string, rarity: string): { string }
	return LootRules.Pool(crateId, rarity)
end

function WardrobeRules.PerItem(id: string, crateId: string): number?
	return LootRules.PerItem(id, crateId)
end

-- ─── The action bar ────────────────────────────────────────────────────────

local function groupDigits(amount: number): string
	local digits = tostring(math.floor(amount))
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	return (string.gsub(grouped, "^,", ""))
end

-- WalletDisplay.Price's words, for a caller with no client (the harness).
local function defaultPrice(currency: string, amount: number): string
	if currency == META.Currencies.Soft.Id then
		return groupDigits(amount) .. META.Currencies.Soft.Suffix
	end
	return groupDigits(amount) .. " " .. META.Currencies.Premium.DisplayName
end

local function rarityText(row: any): string
	return if row.Free == true then META.FreeRarityText else tostring(row.Rarity)
end

local function none(): Main
	return { Kind = "None", Label = "" }
end

local function indexPageOf(id: string): string?
	for _, pageId in META.Index.Order do
		local page = META.Index.Pages[pageId]
		if page then
			for _, reward in page.Rewards do
				if reward.Own == id then
					return pageId
				end
			end
		end
	end
	return nil
end

local function shopOffer(id: string, view: any): any?
	local store = if type(view) == "table" then view.Store else nil
	if type(store) ~= "table" or store.FeaturedOfferId ~= id then
		return nil
	end
	for _, offer in META.Store.Rotation do
		if offer.OfferId == id then
			return offer
		end
	end
	return nil
end

local function outfitNote(row: any): string?
	if row.Slot ~= "Outfit" or type(row.ClassId) ~= "string" then
		return nil
	end
	local class = META.Classes.Rows[row.ClassId]
	return string.format(META.Wardrobe.Copy.OutfitLine, if class then class.Name else row.ClassId)
end

-- A locked row's line and main button: its offer, this week's Shop, its chests, the Index, else its rarity.
local function lockedCase(row: any, view: any, state: CaseState): (string, Main)
	local copy = META.Wardrobe.Copy
	local panels = META.Wardrobe.Panels
	local pack = if type(row.Source) == "string" then ClassKits.Pack(row.Source) else nil
	if pack then
		local line = ClassKits.SourceLine(row) or ""
		local kit = pack.Kind == META.ClassKits.Kind
		local main = if state.OfferHook
			then {
				Kind = "Offer",
				Label = string.format(copy.OfferButton, pack.Name),
				Source = if kit
					then META.Wardrobe.OfferSources.Kit
					else META.Wardrobe.OfferSources.Bundle,
				Key = pack.Key,
			}
			else none()
		return if kit then string.format(copy.SourceKitLine, rarityText(row), line) else line, main
	end
	local offer = shopOffer(row.Id, view)
	if offer then
		local priceText = state.PriceText or defaultPrice
		return string.format(copy.ShopLine, priceText(offer.Currency, offer.Price)),
			{ Kind = "Shop", Label = copy.ShopButton, Panel = panels.Shop, Key = row.Id }
	end
	local chests: { { Crate: any, Chance: number } } = {}
	local blocked: string? = nil
	local now = if type(state.Now) == "number" then state.Now else os.time()
	for _, crateId in META.Crates.Order do
		local crate = META.Crates.Rows[crateId]
		local chance = WardrobeRules.PerItem(row.Id, crateId)
		if crate and chance and LootRules.IsOpen(crate, now) then
			if LootRules.Blocked(crate, state.PaidRandomAllowed) then
				blocked = blocked or crate.Name
			else
				table.insert(chests, { Crate = crate, Chance = chance })
			end
		end
	end
	if #chests == 1 then
		local crate = chests[1].Crate
		return string.format(
			copy.ChestLine,
			crate.Name,
			string.format(copy.Percent, chests[1].Chance)
		),
			{
				Kind = "Crates",
				Label = string.format(copy.ChestButton, crate.Name),
				Panel = panels.Crates,
				Key = crate.Id,
			}
	elseif #chests >= 2 then
		local a, b = chests[1], chests[2]
		local short = META.Wardrobe.ChestShort
		return string.format(
			copy.TwoChestLine,
			short[a.Crate.Id] or a.Crate.Name,
			string.format(copy.Percent, a.Chance),
			short[b.Crate.Id] or b.Crate.Name,
			string.format(copy.Percent, b.Chance)
		),
			{ Kind = "Crates", Label = copy.ChestsButton, Panel = panels.Crates }
	elseif blocked then
		local workshop = if state.PolicyKnown == true and state.PaidRandomAllowed ~= true
			then LootRules.WorkshopOffer(row, false, now)
			else nil
		local workshopLine, workshopButton = copy.WorkshopLine, copy.WorkshopButton
		if workshop and type(workshopLine) == "string" and type(workshopButton) == "string" then
			local price = (state.PriceText or defaultPrice)(workshop.Currency, workshop.Price)
			return string.format(workshopLine, price),
				{ Kind = "Workshop", Label = string.format(workshopButton, price), Key = row.Id }
		end
		return string.format(copy.ChestBlocked, blocked), none()
	end
	local page = indexPageOf(row.Id)
	if page then
		return copy.IndexLine,
			{ Kind = "Index", Label = copy.IndexButton, Panel = panels.Index, Page = page }
	end
	return rarityText(row), none()
end

function WardrobeRules.ActionCase(row: any, view: any, state: CaseState): Case
	local copy = META.Wardrobe.Copy
	local owned = row.Free == true
		or (
			type(view) == "table"
			and type(view.Owned) == "table"
			and view.Owned.Cosmetics[row.Id] == true
		)
	local noSecondary = { Kind = "None", Label = "" }
	if state.OnYou then
		local takeOff = not table.find(COS.LookSlots, row.Slot)
		return {
			Line = string.format(copy.OnYouLine, rarityText(row)),
			Note = outfitNote(row),
			Main = { Kind = "Wearing", Label = copy.Wearing },
			Secondary = if takeOff then { Kind = "TakeOff", Label = copy.TakeOff } else noSecondary,
		}
	end
	if owned then
		return {
			Line = string.format(copy.OwnedLine, rarityText(row)),
			Note = outfitNote(row),
			Main = if WardrobeRules.Wearable(row.Slot)
				then { Kind = "Wear", Label = copy.Wear }
				else none(),
			Secondary = if state.TryingOn
				then { Kind = "BackToMine", Label = copy.BackToMine }
				else noSecondary,
		}
	end
	local line, main = lockedCase(row, view, state)
	return {
		Line = line,
		Note = outfitNote(row),
		Main = main,
		Secondary = noSecondary, -- a locked try-on leaves by its tray chip
	}
end

-- Slice 11 (roblox-architect-slice11-vfx.md, UI): the action bar's note for an item that carries an effect. Both rows
-- exist only while Theme.KitArt is on, so a live client never gets one.
function WardrobeRules.ItemFxNote(row: any): string?
	local items = (COS :: any).ItemFx
	local format = (META.Wardrobe.Copy :: any).ItemFx
	local fx = if type(row) == "table" and type(items) == "table" then items[row.Id] else nil
	if type(fx) ~= "table" or type(format) ~= "string" then
		return nil
	end
	return string.format(format, tostring(fx.Tier), tostring(fx.Name))
end

return WardrobeRules
