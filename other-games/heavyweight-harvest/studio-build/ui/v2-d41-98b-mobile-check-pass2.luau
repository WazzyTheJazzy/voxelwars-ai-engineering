-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): the mobile arithmetic check, pass 2 (after chunk 14;
-- the same check as v2-d41-98, reading the Skip label's colour from the gui instead of the old ink). Read-only for the place.
-- Device frames in CoreGui (not saved, not replicated, destroyed at the end), each at its own size with no UIScale, hold
-- clones of ReplicatedFirst.LoadingBackdrop (the whole device: ScreenInsets None) and LoadingGui (the device's safe area:
-- CoreUISafeInsets), laid out by the layout step the handoff gives LoadingScreen (arrangement, Fit, caps, places) and
-- filled with the longest words of the handoff's Copy. Devices: 844x390 (notch 47 a side, home bar 21), 667x375, 800x360,
-- 1920x1080, 768x1024 portrait tablet (bottom 20), 390x844 portrait phone (top 105, bottom 34). It measures, in screen px:
-- the top 58 px band (only the backdrop may draw there), the safe area, Skip (at least 96 x 44, inside the safe area),
-- every row (at least 44 px, clear of Skip and of the picture), text (rendered size = TextSize x Fit, at least 14 on the
-- phones), TextFits on every filled label, the picture's crop, Splash and Plain on every device, and WCAG contrast of
-- each text colour on what is under it. Skip in the jump-button corner is reported as a note, not a fault: the touch
-- controls sit under the curtain while it is up (TouchGui is below DisplayOrder 100, and Fill swallows the touches).
local CoreGui = game:GetService("CoreGui")
local RF = game:GetService("ReplicatedFirst")
local old = CoreGui:FindFirstChild("ZZ_D41MobileCheck")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41MobileCheck"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Enabled = true
root.Parent = CoreGui

type Device = { name: string, w: number, h: number, l: number, r: number, t: number, b: number, phone: boolean }
local DEVICES: { Device } = {
	{ name = "844x390", w = 844, h = 390, l = 47, r = 47, t = 58, b = 21, phone = true },
	{ name = "667x375", w = 667, h = 375, l = 0, r = 0, t = 58, b = 0, phone = true },
	{ name = "800x360", w = 800, h = 360, l = 0, r = 0, t = 58, b = 0, phone = true },
	{ name = "1920x1080", w = 1920, h = 1080, l = 0, r = 0, t = 58, b = 0, phone = false },
	{ name = "768x1024", w = 768, h = 1024, l = 0, r = 0, t = 58, b = 20, phone = false },
	{ name = "390x844", w = 390, h = 844, l = 0, r = 0, t = 105, b = 34, phone = true },
}
-- the longest words of the handoff's Copy for each slot
local LONG = {
	heading = "Today at the fair · Wed 25 Nov",
	headline = "Grand Weigh-Off results",
	chip = "Lantern Night every other hour",
	line = "Tend your free giant once a day at the Prize Pumpkin Field.",
	names = { "Grand Weigh-Off results", "Prize Pumpkin Season", "Fall varieties are back", "Thanks for the season!", "Grand Weigh-Off today" },
	whens = { "Next: Lantern Night, 12:07 PM", "Lantern Night every other hour", "More Jack-o'-Lantern pumpkins", "Opens Fri 23 Oct, 12:00 PM", "Grand Weigh-Off in 30 days" },
	status = "Loading the fair",
}
local out: { string } = {}
local issues = 0
local function note(ok: boolean, text: string)
	if not ok then
		issues += 1
	end
	table.insert(out, (if ok then "  ok   " else "  FAIL ") .. text)
end
type Rect = { x0: number, y0: number, x1: number, y1: number }
local function rect(g: GuiObject): Rect
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x0 = p.X, y0 = p.Y, x1 = p.X + s.X, y1 = p.Y + s.Y }
end
local function hits(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 - 0.01 and a.x1 > b.x0 + 0.01 and a.y0 < b.y1 - 0.01 and a.y1 > b.y0 + 0.01
end
local function fmt(r: Rect): string
	return string.format("x %.1f-%.1f y %.1f-%.1f (%.1f x %.1f)", r.x0, r.x1, r.y0, r.y1, r.x1 - r.x0, r.y1 - r.y0)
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

-- the handoff's layout step, run on a clone inside a safe-area frame of known size
local function layout(safe: Frame, area: Vector2): (boolean, number)
	local programme = safe:FindFirstChild("Programme") :: any
	local tall = area.X / area.Y < programme:GetAttribute("TallBelowAspect")
	local key = if tall then "Tall" else "Wide"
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
	return tall, s
end

type Rig = { d: Device, safe: Frame, full: Frame, tall: boolean, s: number, splash: Frame, plain: Frame }
local rigs: { Rig } = {}
local x = 0
for _, d in DEVICES do
	local dev = Instance.new("Frame")
	dev.Name = "Device_" .. d.name
	dev.BackgroundTransparency = 1
	dev.Size = UDim2.fromOffset(d.w, d.h)
	dev.Position = UDim2.fromOffset(x, 0)
	dev.Parent = root
	x += d.w + 40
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
	local tall, s = layout(safe, Vector2.new(d.w - d.l - d.r, d.h - d.t - d.b))
	local programme = safe:FindFirstChild("Programme") :: any
	programme.Visible = true
	local lead = programme.Lead
	lead.Headline.Text = LONG.headline
	lead.Chip.Text = LONG.chip
	lead.Line.Text = LONG.line
	lead.Dots.Visible = true
	programme.List.Heading.Text = LONG.heading
	for k = 1, 5 do
		local row = programme.List["Row" .. k]
		row.NameLabel.Text = LONG.names[k]
		row.When.Text = LONG.whens[k]
		row.Highlight.Visible = k == 1
	end
	programme.Footer.Status.Text = LONG.status
	programme.Footer.Progress.Fill.Size = UDim2.fromScale(0.5, 1)
	safe.SkipButton.Visible = true
	-- Splash and Plain are checked in a second safe-area copy of their own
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
	table.insert(rigs, { d = d, safe = safe, full = full, tall = tall, s = s, splash = splash, plain = plain })
end
task.wait()
task.wait()
task.wait()
-- what the handoff asks the layout step to do with Skip once the programme shows: its bottom-right corner, scaled by Fit
for _, rig in rigs do
	local programme = rig.safe:FindFirstChild("Programme") :: GuiObject
	local skip = rig.safe:FindFirstChild("SkipButton") :: any
	local limit = skip:FindFirstChildOfClass("UISizeConstraint")
	limit.MinSize = Vector2.new(112, 44) * rig.s
	limit.MaxSize = Vector2.new(124, 48) * rig.s
	skip.Label.TextSize = math.floor(20 * rig.s + 0.5)
	local p, sz, o = programme.AbsolutePosition, programme.AbsoluteSize, rig.safe.AbsolutePosition
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.fromOffset(p.X + sz.X - o.X, p.Y + sz.Y - o.Y)
end
task.wait()
task.wait()

local BACK_TOP, BACK_BOTTOM = Color3.fromHex("#3a2416"), Color3.fromHex("#5b3a24")
for _, rig in rigs do
	local d, safe, s = rig.d, rig.safe, rig.s
	local origin = safe.Parent :: Frame
	local o = origin.AbsolutePosition
	local function local_(r: Rect): Rect
		return { x0 = r.x0 - o.X, y0 = r.y0 - o.Y, x1 = r.x1 - o.X, y1 = r.y1 - o.Y }
	end
	table.insert(out, string.format("DEVICE %s%s: %s, Fit %.2f", d.name, if d.phone then " (phone)" else "", if rig.tall then "Tall" else "Wide", s))
	local band: Rect = { x0 = 0, y0 = 0, x1 = d.w, y1 = 58 }
	local safeR: Rect = { x0 = d.l, y0 = d.t, x1 = d.w - d.r, y1 = d.h - d.b }
	local programme = safe:FindFirstChild("Programme") :: any
	local pr = local_(rect(programme))
	table.insert(out, "  Programme " .. fmt(pr))
	note(pr.x0 >= safeR.x0 - 0.5 and pr.x1 <= safeR.x1 + 0.5 and pr.y0 >= safeR.y0 - 0.5 and pr.y1 <= safeR.y1 + 0.5, "Programme inside the safe area")
	-- nothing from LoadingGui in the top band
	local inBand = 0
	for _, g in safe:GetDescendants() do
		if g:IsA("GuiObject") and shown(g, safe) and g.BackgroundTransparency < 1 or (g:IsA("TextLabel") and g.Text ~= "" and shown(g, safe)) then
			if hits(local_(rect(g :: GuiObject)), band) then
				inBand += 1
			end
		end
	end
	note(inBand == 0, string.format("no LoadingGui piece in the top 58 px band (%d found)", inBand))
	-- Skip
	local skip = safe:FindFirstChild("SkipButton") :: GuiObject
	local sr = local_(rect(skip))
	table.insert(out, "  SkipButton " .. fmt(sr))
	note(sr.x1 - sr.x0 >= 96 and sr.y1 - sr.y0 >= 44, "Skip at least 96 x 44")
	note(sr.x0 >= safeR.x0 and sr.x1 <= safeR.x1 + 0.5 and sr.y0 >= safeR.y0 and sr.y1 <= safeR.y1 + 0.5, "Skip inside the safe area")
	if d.phone and not rig.tall then
		local jump = 180 * d.h / 390
		local jz: Rect = { x0 = d.w - jump, y0 = d.h - jump, x1 = d.w, y1 = d.h }
		table.insert(out, string.format("  note: Skip %s the jump-button corner (covered controls while loading; A5 places it there)", if hits(sr, jz) then "is in" else "is clear of"))
	end
	-- rows
	local lead = programme.Lead
	local lr = local_(rect(lead))
	local fr = local_(rect(programme.Footer))
	table.insert(out, "  Lead " .. fmt(lr) .. string.format(" (picture aspect %.2f: shows %.0f%% of a 16:9 frame)", (lr.x1 - lr.x0) / (lr.y1 - lr.y0),
		100 * math.min(1, ((lr.x1 - lr.x0) / (lr.y1 - lr.y0)) / (16 / 9)) * math.min(1, (16 / 9) / ((lr.x1 - lr.x0) / (lr.y1 - lr.y0)))))
	table.insert(out, "  Footer " .. fmt(fr))
	local list = programme.List
	local fitRows = 0
	for k = 1, 5 do
		local row = list["Row" .. k]
		local rr = local_(rect(row))
		local okHeight = rr.y1 - rr.y0 >= 44 - 0.01
		local clearSkip = not hits(rr, sr)
		local clearLead = not hits(rr, lr) and not hits(rr, fr)
		if okHeight and clearSkip and clearLead and rr.y1 <= safeR.y1 then
			fitRows += 1
		end
		note(okHeight, string.format("Row%d %.1f px tall", k, rr.y1 - rr.y0))
		if not clearSkip then
			table.insert(out, string.format("  note: Row%d meets Skip (%s): the overflow rule hides it on this screen", k, fmt(rr)))
		end
		note(clearLead, string.format("Row%d clear of the picture and the footer", k))
	end
	table.insert(out, string.format("  rows that fit above Skip: %d of 5", fitRows))
	-- text: rendered size and fits
	local small, nofit = {}, {}
	for _, g in safe:GetDescendants() do
		if g:IsA("TextLabel") and g.Text ~= "" and shown(g, safe) then
			local scaleAbove = 1
			local cur: Instance? = g.Parent
			while cur and cur ~= safe do
				local us = cur:FindFirstChildOfClass("UIScale")
				if us and us.Name == "Fit" then
					scaleAbove *= us.Scale
				end
				cur = cur.Parent
			end
			local rendered = g.TextSize * scaleAbove
			local path = (g:GetFullName():gsub("^.-Safe%.", ""))
			if rendered < 14 then
				table.insert(small, string.format("%s %.1f", path, rendered))
			end
			if not g.TextFits then
				table.insert(nofit, string.format("%s %q (%d x %d in %d x %d)", path, g.Text, g.TextBounds.X, g.TextBounds.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y))
			end
		end
	end
	note(#small == 0, "text 14 px or more" .. (if #small > 0 then ": " .. table.concat(small, "; ") else ""))
	note(#nofit == 0, "every filled label fits" .. (if #nofit > 0 then ": " .. table.concat(nofit, "; ") else ""))
	-- Splash and Plain
	for _, piece in { rig.splash, rig.plain } do
		local bad = {}
		for _, g in piece:GetDescendants() do
			if g:IsA("TextLabel") and not g.TextFits then
				table.insert(bad, g.Name)
			end
		end
		local title = piece:FindFirstChild("Title") or piece:FindFirstChild("Label")
		local emblem = piece:FindFirstChild("Emblem")
		local overlap = title and emblem and hits(rect(title :: GuiObject), rect(emblem :: GuiObject))
		note(#bad == 0 and not overlap, string.format("%s: words fit (%s), emblem clear of the words (%s)", piece.Name, if #bad == 0 then "yes" else table.concat(bad, ","),
			if overlap then "no" else "yes"))
	end
end

-- contrast, once (colours are the same on every device)
local sample = rigs[1].safe:FindFirstChild("Programme") :: any
local rows = {
	{ "Row NameLabel #fff3dc on the backdrop (darkest / lightest)", sample.List.Row1.NameLabel.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Row When #e9d3a7 on the backdrop", sample.List.Row1.When.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Heading on the backdrop", sample.List.Heading.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Footer.Status on the backdrop", sample.Footer.Status.TextColor3, BACK_TOP, BACK_BOTTOM },
	{ "Chip ink on paper", sample.Lead.Chip.TextColor3, sample.Lead.Chip.BackgroundColor3, sample.Lead.Chip.BackgroundColor3 },
	{ "Lead Line on the scrim (88% #1f130a)", sample.Lead.Line.TextColor3, Color3.fromHex("#1f130a"), Color3.fromHex("#1f130a") },
	{ "Skip label on its face (#f7a04a top / #ef7d22 bottom)", (rigs[1].safe:FindFirstChild("SkipButton") :: any).Label.TextColor3, Color3.fromHex("#f7a04a"), Color3.fromHex("#ef7d22") },
	{ "Splash Status #ffe7b5 on the backdrop", Color3.fromHex("#ffe7b5"), BACK_TOP, BACK_BOTTOM },
}
table.insert(out, "CONTRAST (WCAG, body text needs 4.5)")
for _, r in rows do
	local c1, c2 = contrast(r[2], r[3]), contrast(r[2], r[4])
	note(math.min(c1, c2) >= 4.5, string.format("%s: %.1f / %.1f", r[1], c1, c2))
end
root:Destroy()
table.insert(out, 1, string.format("v2-d41-98-mobile-check: %d problem(s)", issues))
return table.concat(out, "\n")
