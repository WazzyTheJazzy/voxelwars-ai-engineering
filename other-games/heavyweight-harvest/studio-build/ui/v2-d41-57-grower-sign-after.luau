-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), read chunk 57: the SHIPPED GrowerSign after chunk 55 (no overrides).
-- Clones of ReplicatedStorage.Assets.Ui.GrowerSign in CoreGui (not saved, not replicated, destroyed at the end), adorned to Bed4's
-- BedSign at the template's own PixelsPerStud (80, the density GrowerBeds restores after every ScaleTo): the six owners' lines
-- with the longest days line, then every days line with the longest owner. Prints each label's text width against its label,
-- the spare in px and %, TextFits, the right edge of GrowerMark against the panel, and that no two pieces of the sign meet.
local CoreGui = game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")
local UI = RS.Assets.Ui
local old = CoreGui:FindFirstChild("ZZ_D41UiDesigner")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41UiDesigner"
root.Parent = CoreGui
local signPart = workspace.Map.FestivalField.PrizeBeds.Bed4.BedSign
local OWNERS = { "Pip's Prize Pumpkin", "Fern's Prize Pumpkin", "Theo's Prize Pumpkin", "Rosie's Prize Pumpkin", "Bert's Prize Pumpkin", "Mabel's Prize Pumpkin" }
local DAYS = { "Tended 1 day", "Tended 7 days · Bronze", "Tended 1 day · Bronze", "Tended 36 days · Champion", "Tended 37 days · Champion", "Final weight: 16,570 lbs", "Final weight: 35,880 lbs" }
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
	local y0 = p.Y + (s.Y - tb.Y) / 2
	return { x0 = x0, y0 = y0, x1 = x0 + tb.X, y1 = y0 + tb.Y }
end
local function hits(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 - 0.5 and a.x1 > b.x0 + 0.5 and a.y0 < b.y1 - 0.5 and a.y1 > b.y0 + 0.5
end
local function signOn(owner: string, days: string): SurfaceGui
	local g = UI.GrowerSign:Clone()
	g.Adornee = signPart
	g.Panel.OwnerLabel.Text = owner
	g.Panel.GrowerMark.Text = "Fair grower"
	g.Panel.DaysLabel.Text = days
	g.Parent = root
	return g
end
local sets: { { owner: string, days: string, gui: SurfaceGui } } = {}
for _, owner in OWNERS do
	table.insert(sets, { owner = owner, days = DAYS[5], gui = signOn(owner, DAYS[5]) })
end
for _, days in DAYS do
	table.insert(sets, { owner = OWNERS[6], days = days, gui = signOn(OWNERS[6], days) })
end
task.wait()
task.wait()
task.wait()
local out: { string } = {}
local problems = 0
local minOwner, minMark, minDays = 1e9, 1e9, 1e9
local meets = 0
local markRight, panelRight = 0, 0
for _, e in sets do
	local o, m, d = e.gui.Panel.OwnerLabel :: TextLabel, e.gui.Panel.GrowerMark :: TextLabel, e.gui.Panel.DaysLabel :: TextLabel
	minOwner = math.min(minOwner, (o.AbsoluteSize.X - o.TextBounds.X) / o.TextBounds.X * 100)
	minMark = math.min(minMark, (m.AbsoluteSize.X - m.TextBounds.X) / m.TextBounds.X * 100)
	minDays = math.min(minDays, (d.AbsoluteSize.X - d.TextBounds.X) / d.TextBounds.X * 100)
	if not (o.TextFits and m.TextFits and d.TextFits) then
		problems += 1
		table.insert(out, string.format("  FAIL does not fit: %q / %q (owner %d of %d, mark %d of %.1f, days %d of %d)", o.Text, d.Text, o.TextBounds.X, o.AbsoluteSize.X, m.TextBounds.X, m.AbsoluteSize.X, d.TextBounds.X, d.AbsoluteSize.X))
	end
	local hat = rectOf(e.gui.Panel.SunHat)
	local pieces = { textRect(o), textRect(m), textRect(d), hat }
	for i = 1, #pieces do
		for j = i + 1, #pieces do
			if hits(pieces[i], pieces[j]) then
				meets += 1
			end
		end
	end
	markRight = rectOf(m).x1
	panelRight = rectOf(e.gui.Panel).x1
end
if meets > 0 then
	problems += 1
	table.insert(out, "  FAIL pieces of the sign meet: " .. meets)
end
if markRight > panelRight then
	problems += 1
	table.insert(out, "  FAIL GrowerMark leaves the panel")
end
local g = sets[6].gui
local m = g.Panel.GrowerMark :: TextLabel
table.insert(out, 1, string.format("v2-d41-57-grower-sign-after: %d problem(s) over %d signs (PixelsPerStud %g, canvas %s)", problems, #sets, g.PixelsPerStud, tostring(g.AbsoluteSize)))
table.insert(out, string.format("GrowerMark \"%s\": text %d px in a label %.1f px wide (Size %s) = %.1f px spare (%.1f%%); label ends at x %.0f of the panel's %.0f", m.Text, m.TextBounds.X, m.AbsoluteSize.X, tostring(m.Size.X), m.AbsoluteSize.X - m.TextBounds.X, (m.AbsoluteSize.X - m.TextBounds.X) / m.TextBounds.X * 100, markRight, panelRight))
table.insert(out, string.format("least spare over all %d signs: OwnerLabel %.1f%%, GrowerMark %.1f%%, DaysLabel %.1f%% (the owner and days labels were not changed)", #sets, minOwner, minMark, minDays))
table.insert(out, "pieces meeting: " .. meets)
root:Destroy()
return table.concat(out, "\n")
