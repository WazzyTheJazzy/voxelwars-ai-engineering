assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-04-signpost.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; refuses to run twice)
-- Workspace.Map.Hub.Signpost.Board_<Stall|Stage|Patches|Records>.{FrontGui, BackGui}: each finger board shows, on both broad faces, a red tip with a
-- cream chevron at the end that points at its place, the place's picture beside the tip, and one word (Picture and WordLabel are direct children,
-- the names StageService and the tests use). Signpost is a Drop 3 piece, so these ride with it (no D3 mark).
-- Every board's long axis (+X, RightVector) points at its target (dot 1.00, measured). On the Front face (-Z) the part's +X end shows on the canvas
-- LEFT; on the Back face (+Z) on the canvas RIGHT. So FrontGui reads  < [picture] Word  and BackGui reads  Word [picture] >.
-- Canvas: 3.6 x 1.4 studs at 100 px a stud = 360 x 140. Picture 124 px (1.24 studs) - the picture carries the meaning (principle 2); the word
-- confirms it in Nunito Heavy, as large as its board allows (Weigh-Off is the long one).
-- Pictures (art/portraits/uploaded.json, Portraits.Items): SeedBag (stall), Bell (stage: no scale picture is uploaded; the bell is the weigh-off's
-- own mark on the HUD round marker and hangs on the podium), crops/blend/patch_plain (patches: the plain Patch Pumpkin; Game Master decision 28
-- replaced the first build's Pass_ExtraSlot, a store icon, on 2026-10-14), Rosette_Gold (records: the same rosette the Records Board itself
-- shows). StageService writes the words (Text.Signpost*); the labels hold the same words as samples.
-- As run on 2026-10-14 the three short words were first built at 66 and then set to 64 by a one-line fix-up ("Records" did not fit 186 px at 66);
-- this file now builds 64 directly, which is the state in the place.
local signpost = workspace.Map.Hub.Signpost
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
local BOARDS = {
	-- word sizes: the largest that fits the 186 px word area ("Records" 183 px at 64; "Weigh-Off" 184 px at 48); the three short words share 64
	{ name = "Board_Stall", image = "rbxassetid://113306955136442", word = "Seeds", size = 64 },
	{ name = "Board_Stage", image = "rbxassetid://109597020717522", word = "Weigh-Off", size = 48 },
	{ name = "Board_Patches", image = "rbxassetid://105287566497619", word = "Patches", size = 64 },
	{ name = "Board_Records", image = "rbxassetid://88928224188100", word = "Records", size = 64 },
}
local W, H = 360, 140
local TIP, PIC, GAP, EDGE = 30, 124, 6, 8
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
local function px(x: number, y: number, w: number, h: number): (UDim2, UDim2) -- a canvas-pixel rectangle as Scale (position, size)
	return UDim2.fromScale(x / W, y / H), UDim2.fromScale(w / W, h / H)
end

local function face(board: BasePart, row: { [string]: any }, faceId: Enum.NormalId, tipLeft: boolean): SurfaceGui
	local g = make("SurfaceGui", { Name = if faceId == Enum.NormalId.Front then "FrontGui" else "BackGui", Face = faceId,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 100, LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false,
		ZOffset = 0, ClipsDescendants = true, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, MaxDistance = 0 }, nil)
	-- a painted ink edge round the cream board
	local edge = make("Frame", { Name = "Edge", Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, g)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#6e4527"), Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, edge)
	-- the red tip at the end that points at the place, with a cream chevron
	local tipX = if tipLeft then 0 else W - TIP
	local p, s = px(tipX, 0, TIP, H)
	local tip = make("Frame", { Name = "Tip", Position = p, Size = s, BackgroundColor3 = hex("#c8473a"), BackgroundTransparency = 0, BorderSizePixel = 0,
		ZIndex = 2 }, g)
	-- two 6 x 24 bars at +-45 degrees meeting at a point: "<" (point at x 9.5) on a left tip, ">" (point at x 20.5) on a right tip
	for i, rot in { 45, -45 } do
		local up = i == 1
		local r = if tipLeft then rot else -rot -- "<": upper stroke "/", lower "\"; ">": upper "\", lower "/"
		make("Frame", { Name = if up then "ChevronUpper" else "ChevronLower", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, if tipLeft then 18 else 12, 0.5, if up then -8 else 8), Size = UDim2.fromOffset(6, 24),
			Rotation = r, BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, tip)
	end
	-- the picture next to the tip
	local picX = if tipLeft then TIP + GAP else W - TIP - GAP - PIC
	p, s = px(picX, (H - PIC) / 2, PIC, PIC)
	make("ImageLabel", { Name = "Picture", Image = row.image, ScaleType = Enum.ScaleType.Fit, Position = p, Size = s, BackgroundTransparency = 1,
		BorderSizePixel = 0, ZIndex = 2 }, g)
	-- the word in the rest of the board
	local wordX = if tipLeft then TIP + GAP + PIC + GAP else EDGE
	local wordW = W - TIP - GAP - PIC - GAP - EDGE
	p, s = px(wordX, 6, wordW, H - 12)
	make("TextLabel", { Name = "WordLabel", Text = row.word, FontFace = NH, TextSize = row.size, TextScaled = false, TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = hex("#4a2e1a"), TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2, Position = p, Size = s }, g)
	g.Parent = board
	return g
end

local out = {}
for _, row in BOARDS do
	local board = signpost:FindFirstChild(row.name)
	assert(board and board:IsA("BasePart"), "no " .. row.name)
	assert(board:FindFirstChild("FrontGui") == nil and board:FindFirstChild("BackGui") == nil, row.name .. " already has its GUIs")
	local front = face(board, row, Enum.NormalId.Front, true) -- the +X (target) end is on the Front canvas's left
	local back = face(board, row, Enum.NormalId.Back, false) -- and on the Back canvas's right
	task.wait()
	for _, g in { front, back } do
		local w = g.WordLabel
		table.insert(out, string.format("%s.%s %dx%d word %q %dx%d fits %s", row.name, g.Name, g.AbsoluteSize.X, g.AbsoluteSize.Y, w.Text,
			w.TextBounds.X, w.TextBounds.Y, tostring(w.TextFits)))
	end
end
return "v2-d3-04-signpost:\n" .. table.concat(out, "\n")
