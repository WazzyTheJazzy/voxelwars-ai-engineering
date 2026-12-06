assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 1: Workspace.Map.Booths.Booth<i> (A:979-1033; rev 3 A2, C4, D1-D4, A1 #28/#29; rev 3.1 RB3, RB4, RB5, RB11).
-- Run through execute_luau (Edit). Idempotent: an existing Booth<i> in INDICES is destroyed and rebuilt (built by this run, never a template).
-- Run order used: INDICES = {1} (pilot), then {2, 3, 4}, then {5, 6, 7, 8}. Only the INDICES line differs between the runs.
--
-- One booth (cx = -84 + 24 * (i - 1)) is a Model Booth<i>, tag Booth, PrimaryPart AnchorRoot (so GetPivot() is (cx, 4, -30) whatever Gear is added later), attributes
--   BoothIndex i, OwnerUserId 0, Venue 1, SwapBeat -1, DropStartBeat -1, DropEndBeat -1, FansVisible 4, Glow "magenta", Combo 0
-- holding:
--   DJDeck        clone of ServerStorage.Templates.Booth.DJDeck, PivotTo(cx, 4, -24.5); child DeckLights (Neon Part 7x0.5x0.5 at (cx, 7.4, -22.75), #FF3DA8)
--   NamePlate     Part 8x2x0.5 at (cx, 5, -22.75), #0B0716, SurfaceGui PlateGui on Back (NameLabel "OPEN", VenueLabel, FansLabel, TrophyLabel; fixed TextSize, Sarpanch Bold)
--   GlowStrip     Neon Part 22x0.5x0.5 at (cx, 3.75, -17.75), #FF3DA8
--   DeckSpot      Part 2x1x2 at (cx, 4.5, -28), Orientation (0, 180, 0), Transparency 1, tag AgentMarker, attribute BoothIndex
--   CameraPoint   Part 1x1x1, Transparency 1, CFrame lookAt((cx, CAMERA_Y, CAMERA_Z), (cx, CAMERA_Y, CAMERA_TARGET_Z)), tag CameraPoint, attribute BoothIndex
--   AnchorRoot    Part 1x1x1 at (cx, 4, -30), Transparency 1; Attachments Anchor_<id> x11 (identity rotation), LaserTarget1..6, ConeTarget1..5, FillAtt + SpotLight FrontFill, HushAtt + SpotLight HushSpot
--   Backdrop      clone of ServerStorage.Templates.Venues.garage, PivotTo(cx, 4, -42) (keeps VenueId and BulbLight)
--   Gear          empty Folder (StageService fills it at runtime); no ClientFx (the client creates it)
--   CrowdPit      Folder Fan01..Fan18: Part card 2.6x5.2x0.1 (the baked impostor scale), Transparency 1, Decal Impostor on Back (the variant's _Sway image), tag CrowdFan,
--                 attributes BoothIndex, FanIndex, Variant "A".."D" cycling with FanIndex. Fans 1-4 visible (Decal Transparency 0), 5-18 hidden (Decal Transparency 1)
--   CrowdField    Folder Row1..Row4: Part 22 x (4.5 + 0.5k) x 0.1, Transparency 1, Texture Strip on Back (CrowdStrip1/2 alternating, StudsPerTileU 8, Transparency 1), tag CrowdField, attribute Row
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local INDICES = { 1 }

-- Camera (RB11): lookAt((cx, CAMERA_Y, 10), (cx, CAMERA_Y, -40)), Fov 50 (the Fov lives in Balance, not here).
-- The RB11 start is y 11 and the first run of this chunk built y 11; chunk 3 (p0-w2-3) measured it and chunk 4 (p0-w2-4) moved all 8 CameraPoints to y 10.5.
-- 10.5 is the final value, so a rebuild from this file gives the final world.
local CAMERA_Y = 10.5
local CAMERA_Z = 10
local CAMERA_TARGET_Z = -40

local NIGHT_INK = Color3.fromHex("0B0716")
local MAGENTA = Color3.fromHex("FF3DA8") -- Content.Glows magenta = the default glow
local GOLD = Color3.fromHex("FFD34D")
local CYAN = Color3.fromHex("2EF2FF")
local CHROME_WHITE = Color3.fromHex("F2EEFF")
local SARPANCH_BOLD = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local templates = ServerStorage.Templates
local DECK_TEMPLATE = templates.Booth.DJDeck
local GARAGE_TEMPLATE = templates.Venues.garage
local STRIP_TEMPLATES = { templates.Arena.CrowdStrip1, templates.Arena.CrowdStrip2 }

-- assets.json rows crowd.ImpostorA_Sway .. crowd.ImpostorD_Sway
local IMPOSTOR_SWAY = {
	A = "rbxassetid://78689112652971",
	B = "rbxassetid://92155984319482",
	C = "rbxassetid://98616445444543",
	D = "rbxassetid://135679424270108",
}
local VARIANTS = { "A", "B", "C", "D" }

-- A:1005-1022 as amended by RB5; world offsets from (cx, 0, 0). Identity rotation on every Anchor_<id>.
local GEAR_ANCHOR_ORDER = { "lightbars", "haze", "speakers", "confetti", "lasers", "ledpanels", "mirrorball", "sparks", "fireworks", "jumbotrons", "hologram" }
local GEAR_ANCHORS = {
	lightbars = Vector3.new(0, 34, -43),
	haze = Vector3.new(0, 4, -19.25),
	speakers = Vector3.new(0, 4, -21.25),
	confetti = Vector3.new(0, 4, -19),
	lasers = Vector3.new(0, 30, -41),
	ledpanels = Vector3.new(0, 4, -36),
	mirrorball = Vector3.new(0, 25, -45),
	sparks = Vector3.new(0, 4, -18.5),
	fireworks = Vector3.new(0, 15.5, -38.2),
	jumbotrons = Vector3.new(0, 12, -38.2),
	hologram = Vector3.new(0, 4, -33),
}

-- Fan slot order (the architecture gives none): { x offset from cx, z }. Rows z -6 (near the camera), -10 (shifted -1), -14.
--   Fan01-04: the four central slots of the near row, so they sit along the bottom edge of the booth view (FansVisible 4 = the Garage's 4 friends).
--   Then each row's central pair, then its outer pair, rows in the order near, middle, back, so every even count is symmetric about cx.
--   Variant = A..D cycling with the fan number; the slots were picked so no two fans that are neighbours on screen share a shirt colour.
local FAN_SLOTS = {
	{ -6, -6 }, { -2, -6 }, { 2, -6 }, { 6, -6 }, -- 01-04 near row, centre four
	{ -3, -10 }, { 1, -10 }, { 5, -10 }, { -7, -10 }, -- 05-08 middle row, x = cx - 11 + 4j (j = 2, 3, 4, 1)
	{ 2, -14 }, { -2, -14 }, { -6, -14 }, { 6, -14 }, -- 09-12 back row, centre four
	{ 10, -6 }, { -10, -6 }, -- 13-14 near row, the two outer slots
	{ -11, -10 }, { 9, -10 }, -- 15-16 middle row, the two outer slots
	{ -10, -14 }, { 10, -14 }, -- 17-18 back row, the two outer slots
}
local FANS_VISIBLE_START = 4
local FAN_CARD_SIZE = Vector3.new(2.6, 5.2, 0.1) -- Game Master decision for this cycle: the baked impostor scale (report 10 issue table), not C4's 2 x 4.5
local FIELD_Z = { -2, 6, 14, 22 }

local function newPart(name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = color
	return p
end

local function newLabel(parent, name, text, pos, size, textSize, color, xAlign)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Position = pos
	l.Size = size
	l.FontFace = SARPANCH_BOLD
	l.Text = text
	l.TextSize = textSize
	l.TextScaled = false -- fixed TextSize (cycle 12 gotcha)
	l.TextWrapped = false
	l.RichText = false
	l.AutoLocalize = false
	l.TextColor3 = color
	l.TextXAlignment = xAlign
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = parent
	return l
end

local function buildBooth(i)
	local cx = -84 + 24 * (i - 1)
	local booth = Instance.new("Model")
	booth.Name = "Booth" .. i
	booth:SetAttribute("BoothIndex", i)
	booth:SetAttribute("OwnerUserId", 0)
	booth:SetAttribute("Venue", 1)
	booth:SetAttribute("SwapBeat", -1)
	booth:SetAttribute("DropStartBeat", -1)
	booth:SetAttribute("DropEndBeat", -1)
	booth:SetAttribute("FansVisible", FANS_VISIBLE_START)
	booth:SetAttribute("Glow", "magenta")
	booth:SetAttribute("Combo", 0)
	CollectionService:AddTag(booth, "Booth")

	-- AnchorRoot first: it is the PrimaryPart and the parent of every attachment
	local root = newPart("AnchorRoot", Vector3.new(1, 1, 1), CFrame.new(cx, 4, -30), NIGHT_INK)
	root.Transparency = 1
	root.Parent = booth
	booth.PrimaryPart = root

	local function addAttachment(name, worldCFrame)
		local att = Instance.new("Attachment")
		att.Name = name
		att.CFrame = root.CFrame:ToObjectSpace(worldCFrame)
		att.Parent = root
		return att
	end
	for _, id in ipairs(GEAR_ANCHOR_ORDER) do
		addAttachment("Anchor_" .. id, CFrame.new(GEAR_ANCHORS[id] + Vector3.new(cx, 0, 0)))
	end
	for n = 0, 5 do
		addAttachment("LaserTarget" .. (n + 1), CFrame.new(cx - 10 + 4 * n, 0.5, -8))
	end
	for n = 0, 4 do
		addAttachment("ConeTarget" .. (n + 1), CFrame.new(cx - 8 + 4 * n, 0.5, -10))
	end
	local fillAtt = addAttachment("FillAtt", CFrame.lookAt(Vector3.new(cx, 16, -8), Vector3.new(cx, 8, -27)))
	local fill = Instance.new("SpotLight")
	fill.Name = "FrontFill"
	fill.Face = Enum.NormalId.Front
	fill.Brightness = 1.2
	fill.Range = 30
	fill.Angle = 70
	fill.Color = Color3.fromHex("FFE6F4")
	fill.Shadows = false
	fill.Enabled = true
	fill.Parent = fillAtt
	local hushAtt = addAttachment("HushAtt", CFrame.lookAt(Vector3.new(cx, 30, -22), Vector3.new(cx, 6, -28)))
	local hush = Instance.new("SpotLight")
	hush.Name = "HushSpot"
	hush.Face = Enum.NormalId.Front
	hush.Brightness = 6
	hush.Range = 36
	hush.Angle = 28
	hush.Color = Color3.fromHex("F2EEFF")
	hush.Shadows = false
	hush.Enabled = false
	hush.Parent = hushAtt

	-- DJDeck (RB3, RB4)
	local deck = DECK_TEMPLATE:Clone()
	deck.Name = "DJDeck"
	deck.Parent = booth
	deck:PivotTo(CFrame.new(cx, 4, -24.5))
	local deckLights = newPart("DeckLights", Vector3.new(7, 0.5, 0.5), CFrame.new(cx, 7.4, -22.75), MAGENTA, Enum.Material.Neon)
	deckLights.Parent = deck

	-- NamePlate + PlateGui (A:1001)
	local plate = newPart("NamePlate", Vector3.new(8, 2, 0.5), CFrame.new(cx, 5, -22.75), NIGHT_INK)
	plate.Parent = booth
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PlateGui"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 100
	gui.CanvasSize = Vector2.new(800, 200) -- ignored under PixelsPerStud; equal to the derived canvas (8 x 2 studs)
	gui.LightInfluence = 0
	gui.Brightness = 1.2
	gui.AlwaysOnTop = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ClipsDescendants = true
	gui.Parent = plate
	-- Horizontal layout as inset in cycle 2 (buglist #4; applied to the live booths by world/c2-w4-3-platesgui-inset.luau, folded in here so a rebuild from this file gives the final world):
	-- the Confetti Cannon blowers hide the plate's outer 0.12 on each side from the booth camera, so NameLabel spans x 0.10..0.90 and the three bottom labels tile x 0.13..0.87
	-- (Venue 0.13 / 0.29, Fans 0.42 / 0.245, Trophy 0.665 / 0.205; each box holds its widest string at TextSize 48). Phase 0 values were 0.03 / 0.94, 0.04 / 0.30, 0.36 / 0.32, 0.70 / 0.26.
	newLabel(gui, "NameLabel", "OPEN", UDim2.fromScale(0.1, 0.04), UDim2.fromScale(0.8, 0.52), 80, CHROME_WHITE, Enum.TextXAlignment.Center)
	newLabel(gui, "VenueLabel", "Garage", UDim2.fromScale(0.13, 0.6), UDim2.fromScale(0.29, 0.34), 48, GOLD, Enum.TextXAlignment.Left)
	newLabel(gui, "FansLabel", utf8.char(0x1F465) .. " 0", UDim2.fromScale(0.42, 0.6), UDim2.fromScale(0.245, 0.34), 48, CYAN, Enum.TextXAlignment.Center)
	newLabel(gui, "TrophyLabel", utf8.char(0x1F3C6) .. " 0", UDim2.fromScale(0.665, 0.6), UDim2.fromScale(0.205, 0.34), 48, GOLD, Enum.TextXAlignment.Right)

	-- GlowStrip (A:1002)
	local strip = newPart("GlowStrip", Vector3.new(22, 0.5, 0.5), CFrame.new(cx, 3.75, -17.75), MAGENTA, Enum.Material.Neon)
	strip.Parent = booth

	-- DeckSpot (A:1003): LookVector +Z
	local spot = newPart("DeckSpot", Vector3.new(2, 1, 2), CFrame.new(cx, 4.5, -28) * CFrame.Angles(0, math.pi, 0), NIGHT_INK)
	spot.Transparency = 1
	spot:SetAttribute("BoothIndex", i)
	CollectionService:AddTag(spot, "AgentMarker")
	spot.Parent = booth

	-- CameraPoint (A:1004, RB11 start)
	local cam = newPart("CameraPoint", Vector3.new(1, 1, 1), CFrame.lookAt(Vector3.new(cx, CAMERA_Y, CAMERA_Z), Vector3.new(cx, CAMERA_Y, CAMERA_TARGET_Z)), NIGHT_INK)
	cam.Transparency = 1
	cam:SetAttribute("BoothIndex", i)
	CollectionService:AddTag(cam, "CameraPoint")
	cam.Parent = booth

	-- Backdrop (A:1024): the Garage template at build time
	local backdrop = GARAGE_TEMPLATE:Clone()
	backdrop.Name = "Backdrop"
	backdrop.Parent = booth
	backdrop:PivotTo(CFrame.new(cx, 4, -42))

	-- Gear: empty at build time
	local gear = Instance.new("Folder")
	gear.Name = "Gear"
	gear.Parent = booth

	-- CrowdPit: 18 impostor cards (rev 3 C4)
	local pit = Instance.new("Folder")
	pit.Name = "CrowdPit"
	pit.Parent = booth
	for n = 1, 18 do
		local slot = FAN_SLOTS[n]
		local variant = VARIANTS[(n - 1) % 4 + 1]
		local card = newPart(string.format("Fan%02d", n), FAN_CARD_SIZE, CFrame.new(cx + slot[1], FAN_CARD_SIZE.Y / 2, slot[2]), CHROME_WHITE)
		card.Transparency = 1
		card:SetAttribute("BoothIndex", i)
		card:SetAttribute("FanIndex", n)
		card:SetAttribute("Variant", variant)
		CollectionService:AddTag(card, "CrowdFan")
		local decal = Instance.new("Decal")
		decal.Name = "Impostor"
		decal.Face = Enum.NormalId.Back
		decal.Texture = IMPOSTOR_SWAY[variant]
		decal.Transparency = (n <= FANS_VISIBLE_START) and 0 or 1
		decal.Parent = card
		card.Parent = pit
	end

	-- CrowdField: 4 rows (rev 3 C4)
	local field = Instance.new("Folder")
	field.Name = "CrowdField"
	field.Parent = booth
	for k = 1, 4 do
		local height = 4.5 + 0.5 * k
		local baseY = 0.5 * (k - 1)
		local row = newPart("Row" .. k, Vector3.new(22, height, 0.1), CFrame.new(cx, baseY + height / 2, FIELD_Z[k]), CHROME_WHITE)
		row.Transparency = 1
		row:SetAttribute("Row", k)
		CollectionService:AddTag(row, "CrowdField")
		local texture = STRIP_TEMPLATES[(k - 1) % 2 + 1]:Clone()
		texture.Name = "Strip"
		texture.Face = Enum.NormalId.Back
		texture.StudsPerTileU = 8
		texture.Transparency = 1 -- the Garage has crowdRows 0
		texture.Parent = row
		row.Parent = field
	end

	return booth
end

local map = workspace:FindFirstChild("Map")
assert(map, "Workspace.Map is missing")
local booths = map:FindFirstChild("Booths")
if not booths then
	booths = Instance.new("Folder")
	booths.Name = "Booths"
	booths.Parent = map
end

local lines = {}
for _, i in ipairs(INDICES) do
	local old = booths:FindFirstChild("Booth" .. i)
	if old then
		old:Destroy()
	end
	local booth = buildBooth(i)
	booth.Parent = booths
	local parts, decals, textures, attachments, lights = 0, 0, 0, 0, 0
	for _, d in ipairs(booth:GetDescendants()) do
		if d:IsA("BasePart") then
			parts += 1
		elseif d:IsA("Decal") then
			decals += 1
		elseif d:IsA("Texture") then
			textures += 1
		elseif d:IsA("Attachment") then
			attachments += 1
		elseif d:IsA("Light") then
			lights += 1
		end
	end
	lines[#lines + 1] = string.format("Booth%d: %d BaseParts, %d Decals, %d Textures, %d Attachments, %d Lights, pivot %s", i, parts, decals, textures, attachments, lights, tostring(booth:GetPivot().Position))
	task.wait()
end
return table.concat(lines, "\n")
