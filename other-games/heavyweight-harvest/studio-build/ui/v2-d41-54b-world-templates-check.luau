-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), read chunk 54b (chunk 54 with the viewport camera brought to the
-- people, because a BillboardGui lays out only inside its MaxDistance, and a TextService cross-check): the world templates' check (FolkBadge, FolkSay,
-- GrowerSign). Clones in CoreGui (not saved, not replicated, destroyed at the end) adorned to real parts so they lay out, as the
-- build's v2-d41-98c did, with these additions:
--   GrowerSign: the real texts at the real density (PixelsPerStud 80, the density GrowerBeds restores after every ScaleTo): every
--     owner line, "Fair grower" and the days lines (longest "Tended 37 days · Champion", then "Final weight: 35,880 lbs"), the spare
--     width of each label in px and %, and the GrowerMark candidates 0.30 (shipped) to 0.35 of the panel;
--   FolkBadge: the 7 name/role pairs, with the text rectangles of name and role, at F = 1 and at the emulated larger text sizes;
--   FolkSay: the 48 lines from Content.Lines (compared with the handoff's words), their line counts at F = 1 and larger, and where
--     the card's top lands in the 170 px billboard;
--   contrast (WCAG) of every text colour on what is under it (the plate's wood gradient sampled where each label sits).
-- GuiService.PreferredTextSize is read-only here, so larger text is emulated by scaling TextSize by F (Roblox publishes no
-- multipliers). Read-only for the place.
local CoreGui = game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")
local Content = require(RS.Shared.Config.Content) :: any
local UI = RS.Assets.Ui
local old = CoreGui:FindFirstChild("ZZ_D41UiDesigner")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41UiDesigner"
root.Parent = CoreGui
local head = workspace.Map.Hub.People.Fairgoer2:FindFirstChild("Head") :: BasePart
local signPart = workspace.Map.FestivalField.PrizeBeds.Bed4.BedSign
-- A BillboardGui lays out only while the camera is within its MaxDistance (chunk 54 read the plate as 0 px wide from far away):
-- the viewport camera goes 14 studs from the head for the measurement and is put back before the chunk ends.
local camera = workspace.CurrentCamera :: Camera
local savedCFrame, savedFov = camera.CFrame, camera.FieldOfView
camera.CFrame = CFrame.lookAt(head.Position + Vector3.new(0, 1, 14), head.Position)
local out: { string } = {}
local problems = 0
local function note(ok: boolean, text: string)
	if not ok then
		problems += 1
		table.insert(out, "  FAIL " .. text)
	end
end
type Rect = { x0: number, y0: number, x1: number, y1: number }
local function rectOf(g: GuiObject): Rect
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x0 = p.X, y0 = p.Y, x1 = p.X + s.X, y1 = p.Y + s.Y }
end
local function textRect(label: TextLabel): Rect
	local p, s, tb = label.AbsolutePosition, label.AbsoluteSize, label.TextBounds
	local x0 = if label.TextXAlignment == Enum.TextXAlignment.Left then p.X
		elseif label.TextXAlignment == Enum.TextXAlignment.Center then p.X + (s.X - tb.X) / 2
		else p.X + s.X - tb.X
	local y0 = if label.TextYAlignment == Enum.TextYAlignment.Top then p.Y
		elseif label.TextYAlignment == Enum.TextYAlignment.Center then p.Y + (s.Y - tb.Y) / 2
		else p.Y + s.Y - tb.Y
	return { x0 = x0, y0 = y0, x1 = x0 + tb.X, y1 = y0 + tb.Y }
end
local function hits(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 - 0.5 and a.x1 > b.x0 + 0.5 and a.y0 < b.y1 - 0.5 and a.y1 > b.y0 + 0.5
end
local function fmt(r: Rect): string
	return string.format("x %.0f-%.0f y %.0f-%.0f", r.x0, r.x1, r.y0, r.y1)
end
local function lin(c: number): number
	return if c <= 0.04045 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
end
local function lum(c: Color3): number
	return 0.2126 * lin(c.R) + 0.7152 * lin(c.G) + 0.0722 * lin(c.B)
end
local function contrast(a: Color3, b: Color3): number
	local la, lb = lum(a), lum(b)
	return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end
local function scaleText(container: Instance, f: number)
	if f == 1 then
		return
	end
	for _, g in container:GetDescendants() do
		if g:IsA("TextLabel") then
			g.TextSize = math.floor(g.TextSize * f + 0.5)
		end
	end
end

-- 1. GrowerSign ----------------------------------------------------------------------------------------------
table.insert(out, "== GrowerSign (Face Front, PixelsPerStud " .. UI.GrowerSign.PixelsPerStud .. ", the 6 x 3 BedSign: a " .. 6 * UI.GrowerSign.PixelsPerStud .. " x " .. 3 * UI.GrowerSign.PixelsPerStud .. " canvas)")
local OWNERS = { "Pip's Prize Pumpkin", "Fern's Prize Pumpkin", "Theo's Prize Pumpkin", "Rosie's Prize Pumpkin", "Bert's Prize Pumpkin", "Mabel's Prize Pumpkin" }
local DAYS = { "Tended 1 day", "Tended 7 days · Bronze", "Tended 1 day · Bronze", "Tended 36 days · Champion", "Tended 37 days · Champion", "Final weight: 16,570 lbs", "Final weight: 35,880 lbs" }
local MARK = "Fair grower"
local CANDIDATES = { 0.30, 0.31, 0.32, 0.33, 0.34, 0.35 }
local signs: { SurfaceGui } = {}
local function signOn(owner: string, days: string, markWidth: number): SurfaceGui
	local g = UI.GrowerSign:Clone()
	g.Adornee = signPart
	g.Panel.OwnerLabel.Text = owner
	g.Panel.GrowerMark.Text = MARK
	g.Panel.GrowerMark.Size = UDim2.new(markWidth, 0, g.Panel.GrowerMark.Size.Y.Scale, 0)
	g.Panel.DaysLabel.Text = days
	g.Parent = root
	table.insert(signs, g)
	return g
end
local ownerSigns, daySigns, markSigns = {}, {}, {}
for _, owner in OWNERS do
	table.insert(ownerSigns, signOn(owner, DAYS[1], CANDIDATES[1]))
end
for _, days in DAYS do
	table.insert(daySigns, signOn(OWNERS[6], days, CANDIDATES[1]))
end
for _, w in CANDIDATES do
	table.insert(markSigns, signOn(OWNERS[6], DAYS[5], w))
end
-- FolkBadge and FolkSay clones are built now too, so one wait lays everything out
local PAIRS = { { "Hattie Marrow", "Fair host" }, { "Pip Furrow", "Seed stall" }, { "Fern", "Fair grower" }, { "Theo", "Fair grower" },
	{ "Mabel", "Fair grower" }, { "Rosie", "Fair grower" }, { "Bert", "Fair grower" } }
local FACTORS = { 1, 1.15, 1.3, 1.5, 2 }
local badgeSets: { [number]: { BillboardGui } } = {}
for _, f in FACTORS do
	badgeSets[f] = {}
	for _, pair in PAIRS do
		local b = UI.FolkBadge:Clone()
		b.Adornee = head
		b.Plate.NameLabel.Text = pair[1]
		b.Plate.Role.Text = pair[2]
		b.Plate.SunHat.Visible = pair[2] == "Fair grower"
		scaleText(b, f)
		b.Parent = root
		table.insert(badgeSets[f], b)
	end
end
local KEYS = { "RosieHello", "RosieWait", "RosieTip1", "RosieTip2", "RosieTip3", "RosieTip4", "RosieTip5", "RosieBest", "BertHello", "BertWait",
	"BertTip1", "BertTip2", "BertTip3", "BertTip4", "BertTip5", "BertBest", "MabelHello", "MabelTip1", "MabelTip2", "MabelTip3", "MabelTip4",
	"MabelBest", "MabelBeaten", "TheoHello", "TheoTip1", "TheoTip2", "TheoTip3", "TheoTip4", "TheoBest", "TheoBeaten", "FernHello", "FernTip1",
	"FernTip2", "FernTip3", "FernTip4", "FernBest", "FernBeaten", "FamilyHello1", "FamilyGather", "FamilyHello2", "FamilyGolden", "FamilyLantern",
	"FamilyHello3", "FamilyHello4", "KidHello", "BoardHello", "BoardTip1", "BoardTip2" }
local saySets: { [number]: { { key: string, gui: BillboardGui } } } = {}
for _, f in FACTORS do
	saySets[f] = {}
	for _, key in KEYS do
		local s = UI.FolkSay:Clone()
		s.Enabled = true
		s.Adornee = head
		s.Card.Label.Text = Content.Lines[key] or ""
		scaleText(s, f)
		s.Parent = root
		table.insert(saySets[f], { key = key, gui = s })
	end
end
task.wait()
task.wait()
task.wait()
task.wait()

-- GrowerSign results
local function spare(label: TextLabel): (number, number)
	local room = label.AbsoluteSize.X - label.TextBounds.X
	return room, room / label.TextBounds.X * 100
end
local worstOwner, worstDays = 1e9, 1e9
local ownerLine: { string } = {}
for i, g in ownerSigns do
	local label = g.Panel.OwnerLabel :: TextLabel
	local px, pct = spare(label)
	worstOwner = math.min(worstOwner, pct)
	table.insert(ownerLine, string.format("%s %d of %d px (%.1f%% spare)", label.Text, label.TextBounds.X, label.AbsoluteSize.X, pct))
	note(label.TextFits, "OwnerLabel does not fit: " .. label.Text)
end
table.insert(out, "owner lines (OwnerLabel 52 px, one line): " .. table.concat(ownerLine, "; "))
local dayLine: { string } = {}
for i, g in daySigns do
	local label = g.Panel.DaysLabel :: TextLabel
	local px, pct = spare(label)
	worstDays = math.min(worstDays, pct)
	table.insert(dayLine, string.format("%q %d of %d px (%.1f%%)", label.Text, label.TextBounds.X, label.AbsoluteSize.X, pct))
	note(label.TextFits, "DaysLabel does not fit: " .. label.Text)
end
table.insert(out, "days lines (DaysLabel 44 px): " .. table.concat(dayLine, "; "))
table.insert(out, string.format("worst spare: OwnerLabel %.1f%%, DaysLabel %.1f%%", worstOwner, worstDays))
table.insert(out, "GrowerMark \"" .. MARK .. "\" (32 px ExtraBold) by the label's width, as a share of the 448 px panel:")
for i, g in markSigns do
	local label = g.Panel.GrowerMark :: TextLabel
	local px, pct = spare(label)
	table.insert(out, string.format("   %.2f -> label %.1f px, text %d px, spare %.1f px (%.1f%%)%s", CANDIDATES[i], label.AbsoluteSize.X, label.TextBounds.X, px, pct, if label.TextFits then "" else " TRUNCATES"))
end
-- the shipped sign's layout: no two of its pieces meet
local g0 = markSigns[1]
local own, mark, days, hat = textRect(g0.Panel.OwnerLabel), textRect(g0.Panel.GrowerMark), textRect(g0.Panel.DaysLabel), rectOf(g0.Panel.SunHat)
table.insert(out, string.format("layout at 0.30: owner text %s | hat %s | mark text %s | days text %s | panel %s", fmt(own), fmt(hat), fmt(mark), fmt(days), fmt(rectOf(g0.Panel))))
note(not hits(own, mark) and not hits(own, hat) and not hits(days, mark) and not hits(days, hat) and not hits(hat, mark), "GrowerSign pieces meet")
local g1 = markSigns[4]
table.insert(out, string.format("layout at 0.33: mark label %s (text %s), hat %s", fmt(rectOf(g1.Panel.GrowerMark)), fmt(textRect(g1.Panel.GrowerMark)), fmt(rectOf(g1.Panel.SunHat))))
note(rectOf(g1.Panel.GrowerMark).x1 <= rectOf(g1.Panel).x1, "GrowerMark at 0.33 leaves the panel")
table.insert(out, string.format("GrowerSign contrast: OwnerLabel/GrowerMark #%s on the panel #%s = %.2f; DaysLabel #%s = %.2f; the server's SignGui OwnerLabel is the same #c8473a", g0.Panel.OwnerLabel.TextColor3:ToHex(), g0.Panel.BackgroundColor3:ToHex(),
	contrast(g0.Panel.OwnerLabel.TextColor3, g0.Panel.BackgroundColor3), g0.Panel.DaysLabel.TextColor3:ToHex(), contrast(g0.Panel.DaysLabel.TextColor3, g0.Panel.BackgroundColor3)))

-- FolkBadge results
table.insert(out, "== FolkBadge (150 x 62 px billboard, pixel-sized: it reads the same at 1 stud and at MaxDistance " .. UI.FolkBadge.MaxDistance .. "; plate 132 x 40)")
for _, f in FACTORS do
	local bad: { string } = {}
	local minNameSpare, minRoleSpare = 1e9, 1e9
	for _, b in badgeSets[f] do
		local n, r = b.Plate.NameLabel :: TextLabel, b.Plate.Role :: TextLabel
		minNameSpare = math.min(minNameSpare, n.AbsoluteSize.X - n.TextBounds.X)
		minRoleSpare = math.min(minRoleSpare, r.AbsoluteSize.X - r.TextBounds.X)
		local nt, rt, plate = textRect(n), textRect(r), rectOf(b.Plate)
		if not n.TextFits or not r.TextFits then
			table.insert(bad, string.format("%s/%s truncates or wraps (name %d of %d, role %d of %d px)", n.Text, r.Text, n.TextBounds.X, n.AbsoluteSize.X, r.TextBounds.X, r.AbsoluteSize.X))
		end
		if hits(nt, rt) then
			table.insert(bad, string.format("%s: name text meets role text (%s / %s)", n.Text, fmt(nt), fmt(rt)))
		end
		if nt.y0 < plate.y0 - 0.5 or rt.y1 > plate.y1 + 0.5 then
			table.insert(bad, string.format("%s: text leaves the plate (name %s, role %s, plate %s)", n.Text, fmt(nt), fmt(rt), fmt(plate)))
		end
	end
	table.insert(out, string.format("F %.2f: name %d px, role %d px; least spare name %.0f px, role %.0f px; %s", f, badgeSets[f][1].Plate.NameLabel.TextSize, badgeSets[f][1].Plate.Role.TextSize, minNameSpare, minRoleSpare,
		if #bad == 0 then "all 7 pairs fit" else #bad .. " problem(s): " .. table.concat(bad, " | ")))
	if f == 1 then
		note(#bad == 0, "FolkBadge at Medium text: " .. table.concat(bad, " | "))
	end
end
local plateColors = (UI.FolkBadge.Plate:FindFirstChildOfClass("UIGradient") :: UIGradient).Color
local function plateAt(t: number): Color3
	return plateColors.Keypoints[1].Value:Lerp(plateColors.Keypoints[#plateColors.Keypoints].Value, t)
end
local nameLabel, roleLabel = UI.FolkBadge.Plate.NameLabel, UI.FolkBadge.Plate.Role
local nameTop, roleTop = nameLabel.Position.Y.Offset / 40, roleLabel.Position.Y.Offset / 40
local nameBottom, roleBottom = (nameLabel.Position.Y.Offset + nameLabel.Size.Y.Offset) / 40, (roleLabel.Position.Y.Offset + roleLabel.Size.Y.Offset) / 40
table.insert(out, string.format("FolkBadge contrast: name #%s on the wood %.2f (label top) .. %.2f (bottom); role #%s %.2f .. %.2f", nameLabel.TextColor3:ToHex(), contrast(nameLabel.TextColor3, plateAt(nameTop)), contrast(nameLabel.TextColor3, plateAt(nameBottom)),
	roleLabel.TextColor3:ToHex(), contrast(roleLabel.TextColor3, plateAt(roleTop)), contrast(roleLabel.TextColor3, plateAt(roleBottom))))

-- FolkSay results
table.insert(out, string.format("== FolkSay (290 x 170 px billboard, MaxDistance %g, %d lines from Content.Lines; the card grows up from 66 px above the anchor, so 104 px of the billboard are free above it)", UI.FolkSay.MaxDistance, #KEYS))
for _, f in FACTORS do
	local hist: { [number]: number } = {}
	local tallest, widest, maxLines = 0, 0, 0
	local over: { string } = {}
	for _, e in saySets[f] do
		local label = e.gui.Card.Label :: TextLabel
		local size = label.TextSize
		local lines = math.floor(label.TextBounds.Y / size + 0.5)
		hist[lines] = (hist[lines] or 0) + 1
		maxLines = math.max(maxLines, lines)
		tallest = math.max(tallest, e.gui.Card.AbsoluteSize.Y)
		widest = math.max(widest, label.TextBounds.X)
		if f == 1 and (lines > 2 or not label.TextFits) then
			table.insert(over, string.format("%s %d lines", e.key, lines))
		end
	end
	local parts: { string } = {}
	for lines = 1, maxLines do
		table.insert(parts, string.format("%d x %d-line", hist[lines] or 0, lines))
	end
	table.insert(out, string.format("F %.2f (%d px text): %s; tallest card %d px (room 104), widest text %d of 236 px%s", f, saySets[f][1].gui.Card.Label.TextSize, table.concat(parts, ", "), tallest, widest, if tallest > 104 then " -> the card's top leaves the billboard" else ""))
	if f == 1 then
		note(#over == 0, "FolkSay lines over two lines at Medium text: " .. table.concat(over, ", "))
	end
end
local differs: { string } = {}
for _, key in KEYS do
	if Content.Lines[key] == nil then
		table.insert(differs, key .. " missing")
	elseif #Content.Lines[key] > 50 then
		table.insert(differs, key .. " over 50 characters")
	end
end
note(#differs == 0, "FolkSay line keys: " .. table.concat(differs, ", "))
local card = UI.FolkSay.Card
table.insert(out, string.format("FolkSay contrast: label #%s on the card #%s = %.2f (16 px Nunito Heavy); PopScale ships at %g", card.Label.TextColor3:ToHex(), card.BackgroundColor3:ToHex(), contrast(card.Label.TextColor3, card.BackgroundColor3), UI.FolkSay.PopScale.Scale))
-- the same questions answered by TextService, which needs no camera: the card's lines (236 px column) and the badge's one-line widths
local TextService = game:GetService("TextService")
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local HEAVY, BOLD = Font.new(NUNITO, Enum.FontWeight.Heavy), Font.new(NUNITO, Enum.FontWeight.Bold)
local function boundsOf(text: string, font: Font, size: number, width: number): Vector2
	local params = Instance.new("GetTextBoundsParams")
	params.Text = text
	params.Font = font
	params.Size = size
	params.Width = width
	return TextService:GetTextBoundsAsync(params)
end
table.insert(out, "== TextService cross-check (no camera needed)")
for _, f in FACTORS do
	local size = math.floor(16 * f + 0.5)
	local hist: { [number]: number } = {}
	local maxLines = 0
	for _, key in KEYS do
		local b = boundsOf(Content.Lines[key] or "", HEAVY, size, 236)
		local lines = math.floor(b.Y / size + 0.5)
		hist[lines] = (hist[lines] or 0) + 1
		maxLines = math.max(maxLines, lines)
	end
	local parts: { string } = {}
	for lines = 1, maxLines do
		table.insert(parts, string.format("%d x %d-line", hist[lines] or 0, lines))
	end
	local cardHeight = maxLines * size + 13
	table.insert(out, string.format("FolkSay F %.2f (%d px): %s; tallest card %d px (room 104)%s", f, size, table.concat(parts, ", "), cardHeight, if cardHeight > 104 then " -> the top leaves the billboard" else ""))
	if f == 1 then
		note(maxLines <= 2, "FolkSay: a line takes more than two lines at Medium text (TextService)")
	end
end
for _, f in FACTORS do
	local nameSize, roleSize = math.floor(16 * f + 0.5), math.floor(14 * f + 0.5)
	local cut: { string } = {}
	for _, pair in PAIRS do
		local nameW = boundsOf(pair[1], HEAVY, nameSize, 10000).X
		local roleW = boundsOf(pair[2], BOLD, roleSize, 10000).X
		if nameW > 108 or roleW > 108 then
			table.insert(cut, string.format("%s %dpx/%s %dpx", pair[1], nameW, pair[2], roleW))
		end
	end
	table.insert(out, string.format("FolkBadge F %.2f (name %d px, role %d px, 108 px of label): %s", f, nameSize, roleSize, if #cut == 0 then "all 7 pairs fit one line" else "would truncate: " .. table.concat(cut, "; ")))
	if f == 1 then
		note(#cut == 0, "FolkBadge: a name or role is wider than its label at Medium text")
	end
end
camera.CFrame = savedCFrame
camera.FieldOfView = savedFov
root:Destroy()
table.insert(out, 1, string.format("v2-d41-54b-world-templates-check: %d problem(s)", problems))
return table.concat(out, "\n")
