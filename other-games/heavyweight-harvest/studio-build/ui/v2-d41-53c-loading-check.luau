-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), read chunk 53c (chunk 53b without the headline's TextFits exemption, which hid
-- the dropped last word that capture 01b showed, and with two more landscape phones, 640 x 360 and 568 x 320; 53b was chunk 53 with textRect
-- fixed: TextBounds is already in screen px under a UIScale, so it is NOT multiplied by the Fit scale again): the LoadingGui mobile check, on the experience-designer's
-- six devices (v2-d41-98b) with the longest REAL words of chunk 52 and with text-geometry checks the build's check did not have.
-- Device frames in CoreGui (not saved, not replicated, destroyed at the end) hold clones of ReplicatedFirst.LoadingBackdrop (the
-- whole device: ScreenInsets None) and LoadingGui (the device's safe area: CoreUISafeInsets), laid out and filled the way
-- ReplicatedFirst.LoadingScreen does it: arrange() (Wide or Tall, the Fit scale, the cap, the places), renderProgramme() (the
-- words; the rows' When and the lead's Line are dropped at Larger and Largest text), placeSkip() (the Skip at the programme's
-- bottom-right corner, limits and label scaled by Fit) and applyOverflow() (a row whose bottom passes the Skip's top is hidden
-- with every row after it). GuiService.PreferredTextSize is read-only, so Large, Larger and Largest are emulated by scaling every
-- TextSize by F (1.15, 1.3, 1.5; 2.0 as a stress case; Roblox publishes no multipliers).
-- It measures, in screen px, per device and per F: the Programme inside the safe area, nothing from LoadingGui in the top 58 px
-- band, the Skip (at least 96 x 44, inside the safe area), every row (at least 44 px, clear of the Skip and of each other), text
-- 14 px or more (F = 1), TextFits, and TEXT RECTANGLES (TextBounds placed by the label's alignment, times the Fit scale above)
-- for: chip vs dots, chip vs headline, headline vs line, row name vs row when, heading vs row 1, text inside its parent piece.
-- Splash and Plain are laid out in a second safe-area copy and measured the same way. WCAG contrast of every text colour
-- on what is under it is computed once. Read-only for the place.
local CoreGui = game:GetService("CoreGui")
local RF = game:GetService("ReplicatedFirst")
local old = CoreGui:FindFirstChild("ZZ_D41UiDesigner")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41UiDesigner"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Parent = CoreGui

type Device = { name: string, w: number, h: number, l: number, r: number, t: number, b: number, phone: boolean }
local DEVICES: { Device } = {
	{ name = "844x390", w = 844, h = 390, l = 47, r = 47, t = 58, b = 21, phone = true },
	{ name = "667x375", w = 667, h = 375, l = 0, r = 0, t = 58, b = 0, phone = true },
	{ name = "800x360", w = 800, h = 360, l = 0, r = 0, t = 58, b = 0, phone = true },
	{ name = "1920x1080", w = 1920, h = 1080, l = 0, r = 0, t = 58, b = 0, phone = false },
	{ name = "768x1024", w = 768, h = 1024, l = 0, r = 0, t = 58, b = 20, phone = false },
	{ name = "390x844", w = 390, h = 844, l = 0, r = 0, t = 105, b = 34, phone = true },
	{ name = "640x360", w = 640, h = 360, l = 0, r = 0, t = 58, b = 0, phone = true }, -- extra: a common low-end Android landscape viewport
	{ name = "568x320", w = 568, h = 320, l = 0, r = 0, t = 58, b = 0, phone = true }, -- extra: the narrowest iPhone landscape viewport
}
local SCALES = { 1, 1.15, 1.3, 1.5, 2 }
local LARGE_FROM = 1.3 -- Larger and Largest: the rows drop their When and the lead drops its Line (LoadingScreen.largeText)
type Words = { label: string, heading: string, headline: string, chip: string, line: string, names: { string }, whens: { string }, status: string }
local EN: Words = {
	label = "en",
	heading = "Today at the fair · Sat 28 Nov",
	headline = "Grand Weigh-Off results",
	chip = "Lantern Night every other hour",
	line = "Tend your free giant once a day at the Prize Pumpkin Field.",
	names = { "Grand Weigh-Off results", "Grand Weigh-Off today", "Thanks for the season!", "Prize Pumpkin Season", "Fall varieties are back" },
	whens = { "Lantern Night every other hour", "Next: Lantern Night, 12:07 AM", "Grand Weigh-Off in 37 days", "Opens Fri 23 Oct, 12:00 PM", "Medals for every grower" },
	status = "Loading the fair",
}
local WORLD: Words = {
	label = "es+ru",
	heading = "Today at the fair · mar. 24 nov.",
	headline = "Grand Weigh-Off results",
	chip = "Next: Lantern Night, 6:07 вечера",
	line = "Tend your free giant once a day at the Prize Pumpkin Field.",
	names = { "Grand Weigh-Off results", "Grand Weigh-Off today", "Thanks for the season!", "Prize Pumpkin Season", "Fall varieties are back" },
	whens = { "Next: Lantern Night, 6:07 вечера", "Next: Golden Hour, 11:07 вечера", "Grand Weigh-Off in 37 days", "Opens Fri 23 Oct, 12:00 PM", "Medals for every grower" },
	status = "Loading the fair",
}

type Rect = { x0: number, y0: number, x1: number, y1: number }
local function rectOf(g: GuiObject): Rect
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x0 = p.X, y0 = p.Y, x1 = p.X + s.X, y1 = p.Y + s.Y }
end
local function hits(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 - 0.5 and a.x1 > b.x0 + 0.5 and a.y0 < b.y1 - 0.5 and a.y1 > b.y0 + 0.5
end
local function inside(a: Rect, b: Rect, tol: number): boolean
	return a.x0 >= b.x0 - tol and a.x1 <= b.x1 + tol and a.y0 >= b.y0 - tol and a.y1 <= b.y1 + tol
end
local function fmt(r: Rect): string
	return string.format("x %.0f-%.0f y %.0f-%.0f (%.0f x %.0f)", r.x0, r.x1, r.y0, r.y1, r.x1 - r.x0, r.y1 - r.y0)
end
local function shown(g: Instance, stop: Instance): boolean
	local cur: Instance? = g
	while cur and cur ~= stop do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		cur = cur.Parent
	end
	return true
end
local function scaleAbove(g: Instance, stop: Instance): number
	local scale = 1
	local cur: Instance? = g.Parent
	while cur and cur ~= stop do
		local us = cur:FindFirstChildOfClass("UIScale")
		if us then
			scale *= us.Scale
		end
		cur = cur.Parent
	end
	return scale
end
-- The rectangle the glyphs occupy: TextBounds (already in screen px, UIScale included; chunk 53 proved it) placed by the alignment.
local function textRect(label: TextLabel, stop: Instance): Rect
	local k = 1
	local p, s, tb = label.AbsolutePosition, label.AbsoluteSize, label.TextBounds * k
	local x0 = if label.TextXAlignment == Enum.TextXAlignment.Left then p.X
		elseif label.TextXAlignment == Enum.TextXAlignment.Center then p.X + (s.X - tb.X) / 2
		else p.X + s.X - tb.X
	local y0 = if label.TextYAlignment == Enum.TextYAlignment.Top then p.Y
		elseif label.TextYAlignment == Enum.TextYAlignment.Center then p.Y + (s.Y - tb.Y) / 2
		else p.Y + s.Y - tb.Y
	return { x0 = x0, y0 = y0, x1 = x0 + tb.X, y1 = y0 + tb.Y }
end

type Rig = { d: Device, dev: Frame, safe: Frame, other: Frame, full: Frame, tall: boolean, s: number, f: number }

-- LoadingScreen.arrange()
local function arrange(safe: Frame, area: Vector2): (boolean, number)
	local programme = safe:FindFirstChild("Programme") :: any
	local key = if area.X / area.Y < programme:GetAttribute("TallBelowAspect") then "Tall" else "Wide"
	local box = area - Vector2.new(32, 12)
	local ref = programme:GetAttribute(key .. "Reference")
	local s = math.clamp(math.min(box.X / ref.X, box.Y / ref.Y), 1, programme:GetAttribute("MaxScale"))
	programme.Fit.Scale = s
	programme.Size = UDim2.new(1 / s, -32 / s, 1 / s, -12 / s)
	programme.Bounds.MaxSize = programme:GetAttribute(key .. "MaxSize")
	for _, name in { "Lead", "List", "Footer" } do
		local e = programme:FindFirstChild(name) :: GuiObject
		e.Position = e:GetAttribute(key .. "Position")
		e.Size = e:GetAttribute(key .. "Size")
	end
	return key == "Tall", s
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

-- LoadingScreen.renderProgramme() for the rig
local function render(rig: Rig, words: Words)
	local safe = rig.safe
	local programme = safe:FindFirstChild("Programme") :: any
	local large = rig.f >= LARGE_FROM
	programme.Visible = true
	local lead = programme.Lead
	lead.Headline.Text = words.headline
	lead.Chip.Text = words.chip
	lead.Line.Text = words.line
	lead.Line.Visible = not large
	lead.Dots.Visible = true
	for k = 1, 5 do
		lead.Dots["Dot" .. k].Visible = true
	end
	programme.List.Heading.Text = words.heading
	for k = 1, 5 do
		local row = programme.List["Row" .. k]
		row.Visible = true
		row.NameLabel.Text = words.names[k]
		row.When.Text = words.whens[k]
		row.When.Visible = not large
		row.Highlight.Visible = k == 1
	end
	programme.Footer.Status.Text = words.status
	programme.Footer.Progress.Fill.Size = UDim2.fromScale(0.5, 1)
	safe.SkipButton.Visible = true
	scaleText(programme, rig.f)
end

-- LoadingScreen.placeSkip()
local function placeSkip(rig: Rig)
	local safe, s = rig.safe, rig.s
	local programme = safe:FindFirstChild("Programme") :: GuiObject
	local button = safe:FindFirstChild("SkipButton") :: any
	local corner = programme.AbsolutePosition + programme.AbsoluteSize - safe.AbsolutePosition
	button.Position = UDim2.fromOffset(corner.X, corner.Y)
	local limit = button:FindFirstChildOfClass("UISizeConstraint")
	limit.MinSize = Vector2.new(math.floor(112 * s + 0.5), math.floor(44 * s + 0.5))
	limit.MaxSize = Vector2.new(math.floor(124 * s + 0.5), math.floor(48 * s + 0.5))
	button.Label.TextSize = math.floor(math.floor(20 * s + 0.5) * rig.f + 0.5)
end

-- LoadingScreen.applyOverflow(): returns the rows shown
local function applyOverflow(rig: Rig): number
	local safe = rig.safe
	local button = safe:FindFirstChild("SkipButton") :: GuiObject
	local list = (safe:FindFirstChild("Programme") :: any).List
	local limitY = button.AbsolutePosition.Y
	local firstOver = 6
	for k = 1, 5 do
		local slot = list["Row" .. k] :: GuiObject
		if slot.Visible and slot.AbsolutePosition.Y + slot.AbsoluteSize.Y > limitY then
			firstOver = math.min(firstOver, k)
		end
	end
	local programme = safe:FindFirstChild("Programme") :: any
	for k = firstOver, 5 do
		local slot = list["Row" .. k] :: GuiObject
		slot.Visible = false
		local dot = programme.Lead.Dots["Dot" .. k] :: GuiObject
		dot.Visible = false
	end
	return firstOver - 1
end

local function buildRig(d: Device, x: number, f: number, words: Words): Rig
	local dev = Instance.new("Frame")
	dev.Name = "Device_" .. d.name
	dev.BackgroundTransparency = 1
	dev.Size = UDim2.fromOffset(d.w, d.h)
	dev.Position = UDim2.fromOffset(x, 0)
	dev.Parent = root
	local full = Instance.new("Frame")
	full.Name = "Full"
	full.BackgroundTransparency = 1
	full.Size = UDim2.fromOffset(d.w, d.h)
	full.Parent = dev
	local safe = Instance.new("Frame")
	safe.Name = "Safe"
	safe.BackgroundTransparency = 1
	safe.Position = UDim2.fromOffset(d.l, d.t)
	safe.Size = UDim2.fromOffset(d.w - d.l - d.r, d.h - d.t - d.b)
	safe.Parent = dev
	for _, c in RF.LoadingBackdrop:GetChildren() do
		c:Clone().Parent = full
	end
	for _, c in RF.LoadingGui:GetChildren() do
		c:Clone().Parent = safe
	end
	local splashInSafe = safe:FindFirstChild("Splash") :: GuiObject
	splashInSafe.Visible = false -- the programme has settled in over it (revealProgramme)
	local other = Instance.new("Frame")
	other.Name = "Other"
	other.BackgroundTransparency = 1
	other.Position = UDim2.fromOffset(d.l, d.h + 20 + d.t)
	other.Size = UDim2.fromOffset(d.w - d.l - d.r, d.h - d.t - d.b)
	other.Parent = dev
	local splash = RF.LoadingGui.Splash:Clone()
	splash.Parent = other
	local plain = RF.LoadingGui.Plain:Clone()
	plain.Visible = true
	plain.Position = UDim2.fromOffset(0, 0)
	plain.Parent = other
	local tall, s = arrange(safe, Vector2.new(d.w - d.l - d.r, d.h - d.t - d.b))
	local rig: Rig = { d = d, dev = dev, safe = safe, other = other, full = full, tall = tall, s = s, f = f }
	render(rig, words)
	scaleText(splash, f)
	scaleText(plain, f)
	return rig
end

local out: { string } = {}
local totalProblems = 0
local function measure(rig: Rig, rowsShown: number, words: Words, detail: boolean): string
	local d, safe, s, f = rig.d, rig.safe, rig.s, rig.f
	local origin = rig.dev
	local o = origin.AbsolutePosition
	local function loc(r: Rect): Rect
		return { x0 = r.x0 - o.X, y0 = r.y0 - o.Y, x1 = r.x1 - o.X, y1 = r.y1 - o.Y }
	end
	local problems: { string } = {}
	local function fail(text: string)
		table.insert(problems, text)
	end
	local safeR: Rect = { x0 = d.l, y0 = d.t, x1 = d.w - d.r, y1 = d.h - d.b }
	local programme = safe:FindFirstChild("Programme") :: any
	local pr = loc(rectOf(programme))
	if not inside(pr, safeR, 0.5) then
		fail("Programme outside the safe area " .. fmt(pr))
	end
	-- the top band: nothing from LoadingGui draws above y = 58
	local band: Rect = { x0 = 0, y0 = 0, x1 = d.w, y1 = 58 }
	for _, g in safe:GetDescendants() do
		if g:IsA("GuiObject") and shown(g, safe) then
			local draws = g.BackgroundTransparency < 1 or (g:IsA("TextLabel") and g.Text ~= "")
			if draws and hits(loc(rectOf(g)), band) then
				fail("draws in the top 58 px band: " .. g.Name)
			end
		end
	end
	-- Skip
	local skip = safe:FindFirstChild("SkipButton") :: GuiObject
	local sr = loc(rectOf(skip))
	if sr.x1 - sr.x0 < 96 - 0.01 or sr.y1 - sr.y0 < 44 - 0.01 then
		fail(string.format("Skip %.1f x %.1f under 96 x 44", sr.x1 - sr.x0, sr.y1 - sr.y0))
	end
	if not inside(sr, safeR, 0.5) then
		fail("Skip outside the safe area " .. fmt(sr))
	end
	local skipLabel = skip:FindFirstChild("Label") :: TextLabel
	if not skipLabel.TextFits then
		fail("Skip label does not fit")
	end
	-- the lead
	local lead = programme.Lead
	local lr = loc(rectOf(lead))
	local chipOn, dotsOn = lead.Chip.Visible, lead.Dots.Visible
	local cr = loc(rectOf(lead.Chip))
	local dr = loc(rectOf(lead.Dots))
	local hr = loc(textRect(lead.Headline, safe))
	local lineOn = lead.Line.Visible
	local ln = loc(textRect(lead.Line, safe))
	if chipOn and dotsOn and hits(cr, dr) then
		fail(string.format("chip meets dots (chip %s, dots %s)", fmt(cr), fmt(dr)))
	end
	if chipOn and hits(cr, hr) then
		fail(string.format("chip meets headline text (chip %s, headline %s)", fmt(cr), fmt(hr)))
	end
	if lineOn and hits(hr, ln) then
		fail(string.format("headline text meets line text (headline %s, line %s)", fmt(hr), fmt(ln)))
	end
	if chipOn and lineOn and hits(cr, ln) then
		fail("chip meets line text")
	end
	if hr.y0 < lr.y0 - 0.5 or hr.x1 > lr.x1 + 0.5 then
		fail("headline text leaves the picture " .. fmt(hr) .. " in " .. fmt(lr))
	end
	if lineOn and (ln.y1 > lr.y1 + 0.5 or ln.x1 > lr.x1 + 0.5) then
		fail("line text leaves the picture " .. fmt(ln) .. " in " .. fmt(lr))
	end
	if chipOn and (cr.x1 > lr.x1 + 0.5 or cr.y1 > lr.y1 + 0.5) then
		fail("chip leaves the picture " .. fmt(cr))
	end
	-- the list
	local list = programme.List
	local heading = loc(textRect(list.Heading, safe))
	local previousBottom = heading.y1
	local minRow = math.huge
	local minTextPx = math.huge
	local rowsLine: { string } = {}
	for k = 1, 5 do
		local row = list["Row" .. k] :: GuiObject
		if row.Visible then
			local rr = loc(rectOf(row))
			minRow = math.min(minRow, rr.y1 - rr.y0)
			if rr.y1 - rr.y0 < 44 - 0.01 then
				fail(string.format("Row%d is %.1f px tall", k, rr.y1 - rr.y0))
			end
			if rr.y0 < previousBottom - 0.5 then
				fail(string.format("Row%d starts at %.1f above the previous bottom %.1f", k, rr.y0, previousBottom))
			end
			previousBottom = rr.y1
			if hits(rr, sr) then
				fail(string.format("Row%d meets the Skip", k))
			end
			local nameT = loc(textRect(row.NameLabel, safe))
			if nameT.y1 > rr.y1 + 0.5 or nameT.x1 > rr.x1 + 0.5 then
				fail(string.format("Row%d name text leaves its row (%s in %s)", k, fmt(nameT), fmt(rr)))
			end
			if row.When.Visible then
				local whenT = loc(textRect(row.When, safe))
				if hits(nameT, whenT) then
					fail(string.format("Row%d name text meets its when text (%s / %s)", k, fmt(nameT), fmt(whenT)))
				end
				if whenT.y1 > rr.y1 + 0.5 or whenT.x1 > rr.x1 + 0.5 then
					fail(string.format("Row%d when text leaves its row (%s in %s)", k, fmt(whenT), fmt(rr)))
				end
			end
			table.insert(rowsLine, string.format("%.0f", rr.y1 - rr.y0))
		end
	end
	if list.Row1.Visible and heading.y1 > loc(rectOf(list.Row1)).y0 + 0.5 then
		fail("heading text meets Row1")
	end
	if not inside(heading, loc(rectOf(list)), 0.5) then
		fail("heading text leaves the list " .. fmt(heading))
	end
	-- the footer
	local footer = programme.Footer
	local fr = loc(rectOf(footer))
	local st = loc(textRect(footer.Status, safe))
	if hits(st, sr) or hits(fr, sr) then
		fail("footer meets the Skip")
	end
	if hits(fr, lr) then
		fail("footer meets the picture")
	end
	if st.x1 > fr.x1 + 0.5 then
		fail("footer status wider than the footer")
	end
	-- fits and rendered size
	local nofit: { string } = {}
	for _, g in safe:GetDescendants() do
		if g:IsA("TextLabel") and g.Text ~= "" and shown(g, safe) then
			local rendered = g.TextSize / f * scaleAbove(g, safe)
			minTextPx = math.min(minTextPx, rendered)
			if f == 1 and rendered < 14 - 0.01 then
				fail(string.format("%s renders at %.1f px", g.Name, rendered))
			end
			if not g.TextFits then -- 53b exempted the headline here, wrongly: the engine draws only the wrapped lines that fit a label's height, so a fixed 26 px headline drops its last word
				table.insert(nofit, string.format("%s %q (%d x %d in %d x %d)", g.Name, g.Text, g.TextBounds.X, g.TextBounds.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y))
			end
		end
	end
	if #nofit > 0 then
		fail("text does not fit: " .. table.concat(nofit, "; "))
	end
	-- Splash and Plain
	for _, piece in { rig.other:FindFirstChild("Splash"), rig.other:FindFirstChild("Plain") } do
		local p = piece :: GuiObject
		local pr2 = rectOf(rig.other)
		local emblem = p:FindFirstChild("Emblem") :: GuiObject
		local emblemR = rectOf(emblem)
		for _, name in { "Title", "Status", "Label" } do
			local label = p:FindFirstChild(name) :: TextLabel?
			if label then
				local tr = textRect(label, rig.other)
				if hits(tr, emblemR) then
					fail(p.Name .. "." .. name .. " meets the emblem")
				end
				if not inside(tr, pr2, 0.5) then
					fail(p.Name .. "." .. name .. " leaves the safe area " .. fmt(tr))
				end
				if not label.TextFits then
					fail(p.Name .. "." .. name .. " does not fit")
				end
			end
		end
		local labels: { Rect } = {}
		for _, name in { "Title", "Status", "Label" } do
			local label = p:FindFirstChild(name) :: TextLabel?
			if label then
				table.insert(labels, textRect(label, rig.other))
			end
		end
		if #labels == 2 and hits(labels[1], labels[2]) then
			fail(p.Name .. ": title meets status")
		end
		if not inside(emblemR, pr2, 0.5) then
			fail(p.Name .. " emblem leaves the safe area")
		end
	end
	totalProblems += #problems
	local header = string.format("%-9s F%.2f %-4s Fit %.2f rows %d/5 (px %s) Skip %.0fx%.0f minText %.1f %s", d.name, f, if rig.tall then "Tall" else "Wide", s, rowsShown,
		table.concat(rowsLine, ","), sr.x1 - sr.x0, sr.y1 - sr.y0, minTextPx, if #problems == 0 then "ok" else string.format("%d PROBLEM(S)", #problems))
	local lines = { header }
	for _, p in problems do
		table.insert(lines, "      FAIL " .. p)
	end
	if detail then
		table.insert(lines, "      Programme " .. fmt(pr) .. " | Lead " .. fmt(lr) .. " | List " .. fmt(loc(rectOf(list))) .. " | Footer " .. fmt(fr))
		table.insert(lines, "      Skip " .. fmt(sr) .. " | chip " .. fmt(cr) .. " | dots " .. fmt(dr) .. " | headline text " .. fmt(hr))
		if lineOn then
			table.insert(lines, "      line text " .. fmt(ln))
		end
	end
	return table.concat(lines, "\n")
end

local function runPass(f: number, words: Words, detail: boolean)
	local rigs: { Rig } = {}
	local x = 0
	for _, d in DEVICES do
		table.insert(rigs, buildRig(d, x, f, words))
		x += d.w + 40
	end
	task.wait()
	task.wait()
	task.wait()
	for _, rig in rigs do
		placeSkip(rig)
	end
	task.wait()
	task.wait()
	local shownRows: { number } = {}
	for _, rig in rigs do
		table.insert(shownRows, applyOverflow(rig))
	end
	task.wait()
	task.wait()
	task.wait()
	for i, rig in rigs do
		table.insert(out, measure(rig, shownRows[i], words, detail))
	end
	if f == 1 and words == EN then
		-- the TextBounds convention under a UIScale: the chip (AutomaticSize XY) is TextBounds + padding, times Fit
		local rig = rigs[4]
		local chip = (rig.safe:FindFirstChild("Programme") :: any).Lead.Chip :: TextLabel
		table.insert(out, string.format("      convention check (1920x1080, Fit %.2f): chip AbsoluteSize.X %.1f vs (TextBounds.X %d + 20) x Fit = %.1f", rig.s, chip.AbsoluteSize.X, chip.TextBounds.X, (chip.TextBounds.X + 20) * rig.s))
	end
	for _, rig in rigs do
		rig.dev:Destroy()
	end
	task.wait()
end

for _, f in SCALES do
	table.insert(out, string.format("== text F = %.2f (%s)", f, if f == 1 then "Medium" elseif f < 1.2 then "Large, assumed" elseif f < 1.4 then "Larger, assumed" elseif f < 1.8 then "Largest, assumed" else "stress case"))
	runPass(f, EN, f == 1)
end
table.insert(out, "== text F = 1.00, the widest date and time forms of 14 other locales (heading 'mar. 24 nov.', chip '6:07 вечера')")
runPass(1, WORLD, false)

-- contrast (WCAG), once: the colours are the same on every device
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
local function blend(top: Color3, under: Color3, transparency: number): Color3
	return under:Lerp(top, 1 - transparency)
end
local gui = RF.LoadingGui
local P = gui.Programme
local BACK_TOP, BACK_BOTTOM = Color3.fromHex("#3a2416"), Color3.fromHex("#5b3a24")
local WASH = P.List.Row1.Highlight
local SCRIM = Color3.fromHex("#1f130a")
local SKIP_TOP, SKIP_BOTTOM = Color3.fromHex("#f7a04a"), Color3.fromHex("#ef7d22")
local rows = {
	{ "Row NameLabel", P.List.Row1.NameLabel.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Row NameLabel on the highlight wash", P.List.Row1.NameLabel.TextColor3, blend(WASH.BackgroundColor3, BACK_TOP, WASH.BackgroundTransparency), blend(WASH.BackgroundColor3, BACK_BOTTOM, WASH.BackgroundTransparency) },
	{ "Row When", P.List.Row1.When.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Row When on the highlight wash", P.List.Row1.When.TextColor3, blend(WASH.BackgroundColor3, BACK_TOP, WASH.BackgroundTransparency), blend(WASH.BackgroundColor3, BACK_BOTTOM, WASH.BackgroundTransparency) },
	{ "Heading", P.List.Heading.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Footer.Status", P.Footer.Status.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Chip ink on paper", P.Lead.Chip.TextColor3, P.Lead.Chip.BackgroundColor3, P.Lead.Chip.BackgroundColor3 },
	{ "Lead Line on the scrim (88% #1f130a)", P.Lead.Line.TextColor3, SCRIM, SCRIM },
	{ "Skip label on its face", gui.SkipButton.Label.TextColor3, SKIP_TOP, SKIP_BOTTOM },
	{ "Splash Title", gui.Splash.Title.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Splash Status", gui.Splash.Status.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Plain Label", gui.Plain.Label.TextColor3, BACK_TOP, BACK_BOTTOM },
}
table.insert(out, "== CONTRAST (WCAG; body text needs 4.5)")
local lowContrast = 0
for _, r in rows do
	local c1, c2 = contrast(r[2], r[3]), contrast(r[2], r[4])
	local ok = math.min(c1, c2) >= 4.5
	if not ok then
		lowContrast += 1
	end
	table.insert(out, string.format("  %s %-40s %.2f / %.2f", if ok then "ok  " else "FAIL", r[1], c1, c2))
end
root:Destroy()
table.insert(out, 1, string.format("v2-d41-53-loading-check: %d geometry problem(s) over %d passes, %d contrast failure(s)", totalProblems, #SCALES + 1, lowContrast))
return table.concat(out, "\n")
