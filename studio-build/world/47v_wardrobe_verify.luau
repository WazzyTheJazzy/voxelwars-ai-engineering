-- 47v_wardrobe_verify.luau (VoxelWars Release 2 "Wardrobe", 2a dressing room; architecture-wardrobe.md, Checks, Edit
-- readings). Written by luau-scripter. execute_luau, Edit. Read-only, and no require: the Edit VM caches modules, so
-- every reading is the saved tree or a Source text. Run it after world/47 and ui/33, in roblox-playtester Tests 4-6 and
-- in every release preflight. At the Release 2 preflight set EXPECT_RELEASE2 to true.
--   W1 Stage   ReplicatedStorage.Assets.Wardrobe: the Model, PrimaryPart Origin and every Required child; BaseParts
--              <= PART_CAP and equal to EXPECT_PARTS, WorldKit pieces equal to EXPECT_WORLDKIT; every BasePart Anchored
--              with CanCollide, CanQuery, CanTouch and CastShadow false; no script, Sound, Kit* attribute, tag or
--              enabled Light; WearRing exactly 24; Easel.Board.BoardGui with Header and Row1-3 (Name, Value,
--              FrameStroke); Mannequin.Torso 1.5 x 2.25 x 0.75; the six faces of the interior box lie on Shell parts
--   W2 Gui     StarterGui.HubPanels: LockerPanel's WardrobeList, StageControls and WardrobeOffer and
--              Templates.WardrobeCard exist; the containers (and the parts the contract saves hidden) are hidden; no
--              IconKey or Sample attribute and no TextBox; no name the old Locker code looks up; every button at least
--              44 x 44; WardrobeOffer's children and attributes per the K2 contract; WardrobeList holds no UIListLayout
--              of its own (Groups, Sections and TryOnTray own their lists)
--   W3 Switch  Theme.Source holds the WARDROBE_ENABLED line and the Wardrobe Enabled row once each; MetaUI.Source
--              holds "local Wardrobe = if Theme.Wardrobe.Enabled" once
-- Each reading runs its control first on a detached fixture (a CanCollide part, a room ItemGrid descendant, a switch
-- source with "= true"), and the control must be flagged. Returns JSON { W1, W2, W3, controls, pass }.
assert(
	game.GameId == 10773531246 and game.PlaceId == 102398406188704,
	"47v runs in the VoxelWars place only"
)
assert(
	game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
	"47v runs in Studio, in Edit mode"
)
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local CollectionService = game:GetService("CollectionService")

local EXPECT_RELEASE2 = true -- the Release 2 publish sets WARDROBE_ENABLED = true
local ASSETS_FOLDER, STAGE_NAME = "Assets", "Wardrobe" -- Theme.KitArt.AssetsFolder, Theme.Wardrobe.AssetName
local PART_CAP = 300 -- architecture-wardrobe.md Part Budget: target 200, cap 300
local EXPECT_PARTS = 153 -- world/47 as built (experience-designer report, issue #1)
local EXPECT_WORLDKIT = 12 -- 11 props and the dummy
local RING_CUBES = 24
local TORSO_SIZE = Vector3.new(1.5, 2.25, 0.75)
local SIZE_EPS = 1e-3
local REQUIRED = { -- Theme.Wardrobe.Required
	"Origin",
	"Anchor_Clone",
	"Anchor_Dummy",
	"Anchor_Board",
	"Anchor_Mannequin",
	"Turntable",
	"WearRing",
	"Mannequin",
	"Dummy",
	"Easel",
	"Lights",
}
local WORLDKIT_HOLDERS = { "Props" } -- folders whose Models are WorldKit clones
local WORLDKIT_SINGLES = { Dummy = "Training_Post" } -- stage children that are one WorldKit clone
local BOARD_ROWS = { "Row1", "Row2", "Row3" }
local BOARD_ROW_PARTS = { "Name", "Value", "FrameStroke" }
local INTERIOR_LO, INTERIOR_HI = Vector3.new(-18, 0, -18), Vector3.new(18, 22, 11) -- section 5 Frame
local SWEEP_STEP, SWEEP_INSET, COVER_EPS = 0.5, 0.25, 0.01
local ROOM_NAMES = { "WardrobeList", "StageControls", "WardrobeOffer" } -- under LockerPanel
local TEMPLATE_NAME = "WardrobeCard" -- under HubPanels.Templates
local SAVED_HIDDEN = { -- section 6: saved Visible false besides the containers
	"WardrobeList.Handle",
	"StageControls.FeedLine",
	"WardrobeOffer.PriceRow.RobuxButton",
	"WardrobeOffer.PriceRow.GemButton",
	"WardrobeOffer.PriceRow.AltLink",
}
local FORBIDDEN_ATTRIBUTES = { "IconKey", "Sample" }
-- section 6: the names today's Locker code looks up recursively under LockerPanel
local OLD_LOCKER_NAMES = {
	"ItemGrid",
	"Tabs",
	"HeadSections",
	"SeenByOthers",
	"PreviewWorld",
	"AccountLevel",
	"Hint",
	"Footer",
	"Body",
	"TitleBar",
	"HeadTab",
	"NameColorTab",
	"TitleTab",
	"FrameTab",
	"KillMessageTab",
	"DropTrailTab",
	"CapeTab",
}
local MIN_BUTTON = 44
local OFFER_PATHS = { -- the K2 contract (section 6)
	"BackButton",
	"OfferName",
	"OfferLine",
	"Chips",
	"PriceRow",
	"PriceRow.RobuxButton",
	"PriceRow.GemButton",
	"PriceRow.AltLink",
}
local OFFER_CHIPS, OFFER_CHIP_PARTS = 4, { "Icon", "Label", "State" }
local OFFER_ATTRIBUTES = { OfferSource = "", OfferId = "", Prompted = true, OpenedFrom = "" }
local LINE_SWITCH_STUDIO = "local WARDROBE_ENABLED = IS_STUDIO"
local LINE_SWITCH_RELEASE2 = "local WARDROBE_ENABLED = true"
local LINE_ROW =
	"Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,"
local LINE_METAUI = "local Wardrobe = if Theme.Wardrobe.Enabled"
local MAX_LISTED = 20 -- problems listed per reading

local function add(list: { string }, text: string)
	if #list < MAX_LISTED then
		table.insert(list, text)
	elseif #list == MAX_LISTED then
		table.insert(list, "...")
	end
end

local function count(text: string, needle: string): number
	local n, from = 0, 1
	while true do
		local i, j = string.find(text, needle, from, true)
		if not i then
			return n
		end
		n += 1
		from = (j :: number) + 1
	end
end

local function at(root: Instance, path: string): Instance?
	local node: Instance? = root
	for segment in string.gmatch(path, "[^%.]+") do
		node = if node then node:FindFirstChild(segment) else nil
	end
	return node
end

-- ─── W1 Stage ──────────────────────────────────────────────────────────────

-- Every BasePart inert and unshadowed; no script, Sound, Kit* attribute, tag or lit Light. Returns problems, parts.
local function stageFlags(root: Instance): ({ string }, number)
	local problems: { string } = {}
	local parts = 0
	local function visit(d: Instance)
		if d:IsA("BasePart") then
			parts += 1
			if not d.Anchored then
				add(problems, "not Anchored " .. d.Name)
			end
			if d.CanCollide or d.CanQuery or d.CanTouch then
				add(problems, "CanCollide/CanQuery/CanTouch on " .. d.Name)
			end
			if d.CastShadow then
				add(problems, "CastShadow on " .. d.Name)
			end
		elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") then
			add(problems, "forbidden " .. d.ClassName .. " " .. d.Name)
		elseif d:IsA("Light") and d.Enabled then
			add(problems, "Light enabled " .. d:GetFullName())
		end
		for attribute in d:GetAttributes() do
			if string.sub(attribute, 1, 3) == "Kit" then
				add(problems, "Kit attribute " .. attribute .. " on " .. d.Name)
			end
		end
		if #CollectionService:GetTags(d) > 0 then
			add(problems, "tagged " .. d.Name)
		end
	end
	visit(root)
	for _, d in root:GetDescendants() do
		visit(d)
	end
	return problems, parts
end

local function worldKitCount(stage: Instance, kit: Instance?): (number, { string })
	local problems: { string } = {}
	local n = 0
	local function isKey(name: string): boolean
		if not kit then
			return false
		end
		if kit:FindFirstChild(name) then
			return true
		end
		-- "Wardrobe_8_Left" and "Sconce_Candle_1" are clones of "Wardrobe_8" and "Sconce_Candle"
		local stem = string.match(name, "^(.+)_[^_]+$")
		return stem ~= nil and kit:FindFirstChild(stem) ~= nil
	end
	for _, holderName in WORLDKIT_HOLDERS do
		local holder = stage:FindFirstChild(holderName)
		for _, piece in (if holder then holder:GetChildren() else {}) do
			if piece:IsA("Model") then
				if isKey(piece.Name) then
					n += 1
				else
					add(problems, "Props." .. piece.Name .. " is not a WorldKit key")
				end
			end
		end
	end
	for childName, key in WORLDKIT_SINGLES do
		local piece = stage:FindFirstChild(childName)
		if piece and piece:IsA("Model") and kit and kit:FindFirstChild(key) then
			n += 1
		end
	end
	return n, problems
end

-- The six faces of the interior box, sampled on a half-stud grid, each lie on a Shell part (model space).
local function shellHoles(stage: Model): number
	local shell = stage:FindFirstChild("Shell")
	if not shell then
		return -1
	end
	local pivot = stage:GetPivot()
	local boxes = {}
	for _, p in shell:GetChildren() do
		if p:IsA("BasePart") then
			local center = pivot:PointToObjectSpace(p.Position)
			table.insert(boxes, { lo = center - p.Size / 2, hi = center + p.Size / 2 })
		end
	end
	local function covered(q: Vector3): boolean
		for _, b in boxes do
			if
				q.X >= b.lo.X - COVER_EPS
				and q.X <= b.hi.X + COVER_EPS
				and q.Y >= b.lo.Y - COVER_EPS
				and q.Y <= b.hi.Y + COVER_EPS
				and q.Z >= b.lo.Z - COVER_EPS
				and q.Z <= b.hi.Z + COVER_EPS
			then
				return true
			end
		end
		return false
	end
	local holes = 0
	local axes = { X = { "Y", "Z" }, Y = { "X", "Z" }, Z = { "X", "Y" } }
	for axis, others in axes do
		for _, value in { (INTERIOR_LO :: any)[axis], (INTERIOR_HI :: any)[axis] } do
			local a1, a2 = others[1], others[2]
			local u = (INTERIOR_LO :: any)[a1] + SWEEP_INSET
			while u < (INTERIOR_HI :: any)[a1] do
				local v = (INTERIOR_LO :: any)[a2] + SWEEP_INSET
				while v < (INTERIOR_HI :: any)[a2] do
					local c = { X = 0, Y = 0, Z = 0 }
					c[axis], c[a1], c[a2] = value, u, v
					if not covered(Vector3.new(c.X, c.Y, c.Z)) then
						holes += 1
					end
					v += SWEEP_STEP
				end
				u += SWEEP_STEP
			end
		end
	end
	return holes
end

local function readStage(stage: Instance?): { [string]: any }
	local problems: { string } = {}
	if not stage or not stage:IsA("Model") then
		return { pass = false, problems = { "no ReplicatedStorage.Assets.Wardrobe Model" } }
	end
	if not stage.PrimaryPart or stage.PrimaryPart.Name ~= "Origin" then
		add(problems, "PrimaryPart is not Origin")
	end
	for _, name in REQUIRED do
		if not stage:FindFirstChild(name) then
			add(problems, "missing " .. name)
		end
	end
	local flags, parts = stageFlags(stage)
	for _, p in flags do
		add(problems, p)
	end
	if parts > PART_CAP then
		add(problems, string.format("%d parts over the %d cap", parts, PART_CAP))
	end
	if parts ~= EXPECT_PARTS then
		add(problems, string.format("%d parts, expected %d", parts, EXPECT_PARTS))
	end
	local kitPieces, kitProblems = worldKitCount(stage, ServerStorage:FindFirstChild("WorldKit"))
	for _, p in kitProblems do
		add(problems, p)
	end
	if kitPieces ~= EXPECT_WORLDKIT then
		add(problems, string.format("worldkit %d, expected %d", kitPieces, EXPECT_WORLDKIT))
	end
	local ring = stage:FindFirstChild("WearRing")
	local cubes = 0
	for _, c in (if ring then ring:GetChildren() else {}) do
		if c:IsA("BasePart") then
			cubes += 1
		end
	end
	if cubes ~= RING_CUBES or (ring and #ring:GetChildren() ~= RING_CUBES) then
		add(problems, string.format("WearRing %d cubes, expected %d", cubes, RING_CUBES))
	end
	local gui = at(stage, "Easel.Board.BoardGui")
	if not gui or not gui:IsA("SurfaceGui") then
		add(problems, "no Easel.Board.BoardGui SurfaceGui")
	else
		if not gui:FindFirstChild("Header") then
			add(problems, "BoardGui has no Header")
		end
		for _, rowName in BOARD_ROWS do
			local row = gui:FindFirstChild(rowName)
			for _, partName in BOARD_ROW_PARTS do
				if not row or not row:FindFirstChild(partName) then
					add(problems, "BoardGui." .. rowName .. " has no " .. partName)
				end
			end
		end
	end
	local torso = at(stage, "Mannequin.Torso")
	if not torso or not torso:IsA("BasePart") or not torso.Size:FuzzyEq(TORSO_SIZE, SIZE_EPS) then
		add(problems, "Mannequin.Torso is not 1.5 x 2.25 x 0.75")
	end
	local holes = shellHoles(stage)
	if holes ~= 0 then
		add(problems, if holes < 0 then "no Shell" else holes .. " shell holes")
	end
	return {
		pass = #problems == 0,
		parts = parts,
		worldkit = kitPieces,
		ring = cubes,
		shell = if holes == 0 then "closed" else "OPEN",
		problems = problems,
	}
end

-- ─── W2 Gui ────────────────────────────────────────────────────────────────

local function oldNames(root: Instance): { string }
	local problems: { string } = {}
	local lookup: { [string]: boolean } = {}
	for _, name in OLD_LOCKER_NAMES do
		lookup[name] = true
	end
	for _, d in root:GetDescendants() do
		if lookup[d.Name] then
			add(problems, "old Locker name " .. d.Name .. " at " .. d:GetFullName())
		end
	end
	return problems
end

local function guiFlags(root: Instance): { string }
	local problems: { string } = {}
	local function visit(d: Instance)
		for _, attribute in FORBIDDEN_ATTRIBUTES do
			if d:GetAttribute(attribute) ~= nil then
				add(problems, attribute .. " on " .. d:GetFullName())
			end
		end
		if d:IsA("TextBox") then
			add(problems, "TextBox " .. d:GetFullName())
		end
		if d:IsA("GuiButton") then
			-- an Offset axis must be at least 44; a Scale axis is read from its measured size when it has one
			local size, measured = d.Size, d.AbsoluteSize
			local wide = if size.X.Scale == 0
				then size.X.Offset >= MIN_BUTTON
				else measured.X == 0 or measured.X >= MIN_BUTTON
			local tall = if size.Y.Scale == 0
				then size.Y.Offset >= MIN_BUTTON
				else measured.Y == 0 or measured.Y >= MIN_BUTTON
			if not wide or not tall then
				add(problems, "button under 44 x 44: " .. d:GetFullName())
			end
		end
	end
	visit(root)
	for _, d in root:GetDescendants() do
		visit(d)
	end
	return problems
end

local function readGui(hubPanels: Instance?): { [string]: any }
	local problems: { string } = {}
	local panel = if hubPanels then hubPanels:FindFirstChild("LockerPanel") else nil
	if not panel then
		return { pass = false, problems = { "no StarterGui.HubPanels.LockerPanel" } }
	end
	local roots: { Instance } = {}
	for _, name in ROOM_NAMES do
		local node = panel:FindFirstChild(name)
		if not node or not node:IsA("GuiObject") then
			add(problems, "missing LockerPanel." .. name)
		else
			table.insert(roots, node)
			if node.Visible then
				add(problems, "LockerPanel." .. name .. " is saved visible")
			end
		end
	end
	local template = at(hubPanels :: Instance, "Templates." .. TEMPLATE_NAME)
	if not template or not template:IsA("GuiObject") then
		add(problems, "missing HubPanels.Templates." .. TEMPLATE_NAME)
	else
		table.insert(roots, template)
		if template.Visible then
			add(problems, "Templates." .. TEMPLATE_NAME .. " is saved visible")
		end
	end
	for _, path in SAVED_HIDDEN do
		local node = at(panel, path)
		if not node or not node:IsA("GuiObject") then
			add(problems, "missing LockerPanel." .. path)
		elseif node.Visible then
			add(problems, "LockerPanel." .. path .. " is saved visible")
		end
	end
	for _, root in roots do
		for _, p in guiFlags(root) do
			add(problems, p)
		end
		for _, p in oldNames(root) do
			add(problems, p)
		end
	end
	local offer = panel:FindFirstChild("WardrobeOffer")
	if offer then
		for _, path in OFFER_PATHS do
			if not at(offer, path) then
				add(problems, "WardrobeOffer has no " .. path)
			end
		end
		for i = 1, OFFER_CHIPS do
			for _, partName in OFFER_CHIP_PARTS do
				if not at(offer, "Chips.Chip" .. i .. "." .. partName) then
					add(problems, "WardrobeOffer.Chips.Chip" .. i .. " has no " .. partName)
				end
			end
		end
		for attribute, value in OFFER_ATTRIBUTES do
			if offer:GetAttribute(attribute) ~= value then
				add(
					problems,
					"WardrobeOffer attribute "
						.. attribute
						.. " is "
						.. tostring(offer:GetAttribute(attribute))
				)
			end
		end
	end
	local list = panel:FindFirstChild("WardrobeList")
	local ownLists = 0
	for _, child in (if list then list:GetChildren() else {}) do
		if child:IsA("UIListLayout") then
			ownLists += 1
		end
	end
	if ownLists > 0 then
		add(problems, "WardrobeList holds " .. ownLists .. " UIListLayout of its own")
	end
	return { pass = #problems == 0, wardrobeListLayouts = ownLists, problems = problems }
end

-- ─── W3 Switch ─────────────────────────────────────────────────────────────

local function switchCounts(
	themeSource: string,
	metaSource: string
): ({ [string]: number }, boolean)
	local switchLine = if EXPECT_RELEASE2 then LINE_SWITCH_RELEASE2 else LINE_SWITCH_STUDIO
	local counts = {
		switch = count(themeSource, switchLine),
		row = count(themeSource, LINE_ROW),
		metaUI = count(metaSource, LINE_METAUI),
	}
	return counts, counts.switch == 1 and counts.row == 1 and counts.metaUI == 1
end

-- ─── Controls (detached fixtures; each must be flagged) ────────────────────

local w1Control, w2Control, w3Control
do
	local fixture = Instance.new("Model")
	fixture.Name = "VW_47vControl"
	local solid = Instance.new("Part")
	solid.Name = "SolidBlock"
	solid.Anchored = true
	solid.CanCollide = true
	solid.CanQuery = false
	solid.CanTouch = false
	solid.CastShadow = false
	solid.Parent = fixture
	local flags = stageFlags(fixture)
	w1Control = #flags > 0 and string.find(flags[1], "CanCollide", 1, true) ~= nil
	fixture:Destroy()
end
do
	local fixture = Instance.new("Frame")
	fixture.Name = "VW_47vControl"
	local inner = Instance.new("Frame")
	inner.Name = "CardGrid"
	inner.Parent = fixture
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "ItemGrid"
	grid.Parent = inner
	w2Control = #oldNames(fixture) > 0
	fixture:Destroy()
end
do
	local _, pass = switchCounts(
		LINE_SWITCH_RELEASE2 .. "\n" .. LINE_ROW,
		LINE_METAUI .. '\n\tthen require(script.Parent:WaitForChild("Wardrobe"))'
	)
	w3Control = not pass -- "= true" while EXPECT_RELEASE2 is false (the Studio-only build)
	if EXPECT_RELEASE2 then
		local _, studioPass = switchCounts(LINE_SWITCH_STUDIO .. "\n" .. LINE_ROW, LINE_METAUI)
		w3Control = not studioPass
	end
end

-- ─── The real readings ─────────────────────────────────────────────────────

local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
local w1 = readStage(if assets then assets:FindFirstChild(STAGE_NAME) else nil)
local w2 = readGui(StarterGui:FindFirstChild("HubPanels"))
local shared = ReplicatedStorage:FindFirstChild("Shared")
local theme = if shared then shared:FindFirstChild("Theme") else nil
local controllers = at(StarterPlayer, "StarterPlayerScripts.Controllers")
local metaUI = if controllers then controllers:FindFirstChild("MetaUI") else nil
local themeSource = if theme and theme:IsA("ModuleScript") then theme.Source else ""
local metaSource = if metaUI and metaUI:IsA("ModuleScript") then metaUI.Source else ""
local w3Counts, w3Pass = switchCounts(themeSource, metaSource)

local result = {
	W1 = w1,
	W2 = w2,
	W3 = {
		pass = w3Pass and themeSource ~= "" and metaSource ~= "",
		counts = w3Counts,
		expectRelease2 = EXPECT_RELEASE2,
	},
	controls = { W1 = w1Control, W2 = w2Control, W3 = w3Control },
}
result.pass = w1.pass and w2.pass and result.W3.pass and w1Control and w2Control and w3Control
return HttpService:JSONEncode(result)
