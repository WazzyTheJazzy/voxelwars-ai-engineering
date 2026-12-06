assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-08-stall-sides.luau (experience-designer, giant-pumpkin v2 drop 3, fixes from fresh eyes run 1 and blind play: W3, decision 53;
-- execute_luau, Edit, in the applied Drop 3 layout; refuses to run twice)
-- Workspace.Map.Hub.SeedStall.StallBody.SideGuiNorth / SideGuiSouth: the stall's front ("SEED STALL" under the awning) faces the green (east),
-- so a player walking down from the north row's gates (or up from the south row's) sees only its side and the keeper's "Pip Furrow" tag
-- (fresh eyes 9). Each side now carries a painted sign in the fair's sign grammar (the Signpost boards' grammar): a cream board with an
-- ink edge, brass nails and a soft shadow, the seed bag (SeedBag, the picture the Signpost's Board_Stall and the stall's own sign show),
-- and a red tip with a cream chevron at the end that points round the corner to the counter (east). No words.
-- Where: the stall body is an open-sided booth. Each side is a lower wall (y 1..6) between two corner posts, an opening (y 6..11) where the
-- keeper and the shelves show, and the roof beam (y 11..12). The raycast grid (2026-10-14) puts the lower wall, the posts and the beam on the
-- union's bounding face (z -8 north, z 8 south), so each SurfaceGui is drawn on that face and paints only the lower wall's panel; the rest of
-- the canvas is empty (the opening stays open).
-- Faces: StallBody's RightVector is world -Z (checked below), so Right = north and Left = south. Canvas 7 x 11 studs at 50 px a stud = 350 x 550;
-- canvas y 0 is the beam's top (world y 12). On the north face the canvas's left end is the stall's east (front) end; on the south face the
-- canvas's right end is. The tip sits at that end and points at it.
-- Readable: LightInfluence 0.25 and Brightness 1.05, like the crates and the signpost, so the north sign (in shade) still reads from the gates.
-- Swap rules: the SeedStall is a Drop 2 piece the swap moves, so each new SurfaceGui carries D3 = true at birth (undo stages it in
-- ServerStorage.Drop3Stage.New/Hub/SeedStall/StallBody, apply installs it). Their children carry no mark.
local Layout = workspace.Map:GetAttribute("Layout")
assert(Layout == "Drop3", "the Drop 3 layout is not applied (Layout " .. tostring(Layout) .. ")")
local body = workspace.Map.Hub.SeedStall.StallBody
assert(body:IsA("BasePart"), "StallBody is not a part")
assert(body:FindFirstChild("SideGuiNorth") == nil and body:FindFirstChild("SideGuiSouth") == nil, "the side signs exist")
assert(body.CFrame.RightVector:Dot(Vector3.new(0, 0, -1)) > 0.999, "StallBody's Right face does not look north")

local SEED_BAG = "rbxassetid://113306955136442" -- art/portraits items/SeedBag.png
local W, H = 350, 550
local INK, CREAM, RED, CHEVRON, BRASS = "#4a2e1a", "#f3e3c3", "#c8473a", "#fbf3df", "#c9a13b"
-- the sign on the lower wall's panel (canvas x 50..300 between the posts, y 300..550 = world y 6..1). It fills the panel: the seed bag is
-- the sign, and from a north-row gate front (37 studs) a 150 px picture drew the bag at only 13 px (v2-d3-99b), so it is 186 px (16-17 px).
-- PumpkinRow_01 (top y 1.5) and the corn (beside the stall) leave the panel's lower edge in view from the gates.
local SX, SY, SW, SH = 59, 314, 232, 210 -- world y 5.72..1.52, 4.64 x 4.2 studs
local TIP, PIC = 34, 186

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function rect(x: number, y: number, w: number, h: number): (UDim2, UDim2) -- canvas pixels as Scale (position, size)
	return UDim2.fromScale(x / W, y / H), UDim2.fromScale(w / W, h / H)
end
local function local_(x: number, y: number, w: number, h: number): (UDim2, UDim2) -- sign pixels as Scale of the sign
	return UDim2.fromScale(x / SW, y / SH), UDim2.fromScale(w / SW, h / SH)
end

local function side(name: string, faceId: Enum.NormalId, tipLeft: boolean): SurfaceGui
	local gui = make("SurfaceGui", { Name = name, Face = faceId, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50,
		LightInfluence = 0.25, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, MaxDistance = 0,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false }, nil)
	gui:SetAttribute("D3", true)
	-- square-cornered like the Signpost's finger boards, so the red tip fills its end of the board exactly
	local p, s = rect(SX + 5, SY + 6, SW, SH)
	make("Frame", { Name = "SignShadow", Position = p, Size = s, BackgroundColor3 = hex(INK), BackgroundTransparency = 0.45,
		BorderSizePixel = 0, ZIndex = 1 }, gui)
	p, s = rect(SX, SY, SW, SH)
	local sign = make("Frame", { Name = "Sign", Position = p, Size = s, BackgroundColor3 = hex(CREAM), BackgroundTransparency = 0,
		BorderSizePixel = 0, ZIndex = 2 }, gui)
	make("UIStroke", { Name = "Stroke", Color = hex(INK), Thickness = 4, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sign)
	-- the red tip at the end that points round the corner to the counter, with a cream chevron (the Signpost boards' chevron)
	p, s = local_(if tipLeft then 0 else SW - TIP, 0, TIP, SH)
	local tip = make("Frame", { Name = "Tip", Position = p, Size = s, BackgroundColor3 = hex(RED), BackgroundTransparency = 0, BorderSizePixel = 0,
		ZIndex = 3 }, sign)
	for i, rot in { 45, -45 } do
		local up = i == 1
		make("Frame", { Name = if up then "ChevronUpper" else "ChevronLower", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, if tipLeft then 20 else 14, 0.5, if up then -8 else 8), Size = UDim2.fromOffset(6, 24),
			Rotation = if tipLeft then rot else -rot, BackgroundColor3 = hex(CHEVRON), BackgroundTransparency = 0, BorderSizePixel = 0,
			ZIndex = 4 }, tip)
	end
	-- the seed bag in the rest of the board, and two nails at its top corners
	local restX = if tipLeft then TIP else 0
	local restW = SW - TIP
	p, s = local_(restX + (restW - PIC) / 2, (SH - PIC) / 2, PIC, PIC)
	make("ImageLabel", { Name = "Picture", Image = SEED_BAG, ScaleType = Enum.ScaleType.Fit, Position = p, Size = s, BackgroundTransparency = 1,
		BorderSizePixel = 0, ZIndex = 3 }, sign)
	for i, x in { restX + 10, restX + restW - 22 } do
		p, s = local_(x, 10, 12, 12)
		local nail = make("Frame", { Name = "Nail" .. i, Position = p, Size = s, BackgroundColor3 = hex(BRASS), BackgroundTransparency = 0,
			BorderSizePixel = 0, ZIndex = 4 }, sign)
		make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, nail)
		make("UIStroke", { Name = "Stroke", Color = hex(INK), Thickness = 1.5, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, nail)
	end
	gui.Parent = body
	return gui
end

local north = side("SideGuiNorth", Enum.NormalId.Right, true) -- north face: the front (east) end is the canvas's left
local south = side("SideGuiSouth", Enum.NormalId.Left, false) -- south face: the front (east) end is the canvas's right
task.wait()
local out = {}
for _, g in { north, south } do
	local pic = g.Sign.Picture
	table.insert(out, string.format("%s Face %s canvas %dx%d D3 %s; Picture %dx%d px; tip at the %s end", g.Name, g.Face.Name, g.AbsoluteSize.X,
		g.AbsoluteSize.Y, tostring(g:GetAttribute("D3")), pic.AbsoluteSize.X, pic.AbsoluteSize.Y,
		if g.Sign.Tip.Position.X.Scale < 0.5 then "left" else "right"))
end
return "v2-d3-08-stall-sides:\n" .. table.concat(out, "\n")
