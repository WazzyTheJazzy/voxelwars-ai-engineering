-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): the read-only probes around the FacePicker title (replay
-- files 17 b and 18), in order, each block verbatim. They read the place and measure clones under CoreGui that they destroy.
-- Call 071 also read the bed signs' layout and the moon template's Brightness before file 17.
-- Finding: setting TextWrapped false on a TextScaled label also turned TextScaled off (call 078: scaled=false after file 17);
-- the audit (call 079) found no other new screen label with TextScaled off by accident (the 60 race-row labels are a fixed
-- 15 px on purpose).

-- ==== call 071 at 2026-10-15T17:00:13.568Z (execute_luau, Edit; verbatim below) ====
-- returned: Title scaled=true wrapped=true limits 14-20 abs 217.140015, 47.4622955 text "Pick a lantern face" xAlign Left | Panel P {0.0333000012, 0}, {0.06669...
local t = game:GetService("StarterGui").SeasonGui.FacePicker.Title
local c = t:FindFirstChildOfClass("UITextSizeConstraint")
local g = workspace.Map.FestivalField.PrizeBeds.Bed1.BedSign.SignGui
local function d(o: GuiObject) return string.format("%s P %s S %s A %s Z %d", o.Name, tostring(o.Position), tostring(o.Size), tostring(o.AnchorPoint), o.ZIndex) end
return string.format("Title scaled=%s wrapped=%s limits %s-%s abs %s text %q xAlign %s\n%s\n%s\n%s\n%s\nmoon brightness %.2f",
	tostring(t.TextScaled), tostring(t.TextWrapped), tostring(c and c.MinTextSize), tostring(c and c.MaxTextSize), tostring(t.AbsoluteSize), t.Text, t.TextXAlignment.Name,
	d(g.Panel), d(g.PanelShadow), d(g.OwnerLabel) .. " ts " .. g.OwnerLabel.TextSize .. " y " .. g.OwnerLabel.TextYAlignment.Name, d(g.DaysLabel) .. " ts " .. g.DaysLabel.TextSize,
	game:GetService("ReplicatedStorage").Assets.Ui.MoonBillboard.Brightness)

-- ==== call 077 at 2026-10-15T17:04:12.062Z (execute_luau, Edit; verbatim below) ====
-- returned: LG 14: 142.0 x 14.0 | LG 15: 151.0 x 15.0 | LG 16: 160.0 x 16.0 | LG 18: 181.0 x 18.0 | LG 20: 199.0 x 20.0 | Title children: UIStroke:Outline, UIT...
local TS = game:GetService("TextService")
local SG = game:GetService("StarterGui")
local t = SG.SeasonGui.FacePicker.Title
local out = {}
for _, size in { 14, 15, 16, 18, 20 } do
	local p = Instance.new("GetTextBoundsParams")
	p.Text = "Pick a lantern face"
	p.Font = t.FontFace
	p.Size = size
	p.Width = 10000
	local b = TS:GetTextBoundsAsync(p)
	out[#out + 1] = string.format("LG %d: %.1f x %.1f", size, b.X, b.Y)
end
local kids = {}
for _, c in t:GetChildren() do kids[#kids + 1] = c.ClassName .. ":" .. c.Name end
out[#out + 1] = "Title children: " .. table.concat(kids, ", ") .. " | font " .. tostring(t.FontFace.Family) .. " | truncate " .. t.TextTruncate.Name .. " | lineHeight " .. t.LineHeight
-- a live test: one-line TextScaled in three box sizes
local CoreGui = game:GetService("CoreGui")
local g = Instance.new("ScreenGui")
g.Name = "ZZ_D4TitleProbe"
g.Parent = CoreGui
for i, w in { 161, 217 } do
	for _, wrapped in { false, true } do
		local c = t:Clone()
		c.TextWrapped = wrapped
		c.Text = "Pick a lantern face"
		c.Position = UDim2.fromOffset(10, 10 + 60 * i + (if wrapped then 30 else 0))
		c.Size = UDim2.fromOffset(w, if w == 161 then 35 else 47)
		c.Parent = g
	end
end
task.wait()
task.wait()
for _, c in g:GetChildren() do
	out[#out + 1] = string.format("box %dx%d wrapped=%s -> bounds %.0f x %.0f fits %s", c.AbsoluteSize.X, c.AbsoluteSize.Y, tostring(c.TextWrapped), c.TextBounds.X, c.TextBounds.Y, tostring(c.TextFits))
end
g:Destroy()
return table.concat(out, "\n")

-- ==== call 078 at 2026-10-15T17:04:27.074Z (execute_luau, Edit; verbatim below) ====
-- returned: as is: box 217x47 bounds 142 x 14 scaled=false limits 14-20 | no outline: box 217x47 bounds 142 x 14 scaled=false limits 14-20 | no constraint: box...
local SG = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local t = SG.SeasonGui.FacePicker.Title
local g = Instance.new("ScreenGui")
g.Name = "ZZ_D4TitleProbe"
g.Parent = CoreGui
local cases = {
	{ "as is", function(c) end },
	{ "no outline", function(c) c.Outline:Destroy() end },
	{ "no constraint", function(c) c.UITextSizeConstraint:Destroy() end },
	{ "neither", function(c) c.Outline:Destroy(); c.UITextSizeConstraint:Destroy() end },
}
local made = {}
for i, case in cases do
	local c = t:Clone()
	c.Name = case[1]
	c.TextWrapped = false
	c.Position = UDim2.fromOffset(10, 60 * i)
	c.Size = UDim2.fromOffset(217, 47)
	case[2](c)
	c.Parent = g
	made[#made + 1] = c
end
task.wait()
task.wait()
local out = {}
for _, c in made do
	local k = c:FindFirstChildOfClass("UITextSizeConstraint")
	out[#out + 1] = string.format("%s: box %dx%d bounds %.0f x %.0f scaled=%s limits %s", c.Name, c.AbsoluteSize.X, c.AbsoluteSize.Y, c.TextBounds.X, c.TextBounds.Y, tostring(c.TextScaled), k and (k.MinTextSize .. "-" .. k.MaxTextSize) or "none")
end
g:Destroy()
return table.concat(out, "\n")

-- ==== call 079 at 2026-10-15T17:04:54.779Z (execute_luau, Edit; verbatim below) ====
-- returned: screen text: 46 TextScaled, 62 fixed | fixed: StarterGui.SeasonGui.FacePicker.Title TextSize 8 wrapped false constraint true | fixed: StarterGui.Sa...
local SG = game:GetService("StarterGui")
local roots = {
	SG.HudGui.EventChip, SG.ActionGui.Bubble.Buttons.TendButton, SG.ActionGui.Bubble.Buttons.FaceButton, SG.MomentGui.PrizeBanner,
	SG.SeasonGui, SG.SatchelGui.Satchel.Tabs.SeasonTab, SG.SatchelGui.Satchel.Pages.SeasonPage,
	SG.StallGui.Stall.Cards.RowTemplate.NewBadge, SG.StallGui.Stall.Cards.RowTemplate.UntilLabel, SG.HudGui.RoundMarker.Caption,
}
local out, scaled, fixed = {}, 0, 0
for _, r in roots do
	local list = r:GetDescendants()
	table.insert(list, r)
	for _, d in list do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			if d.TextScaled then
				scaled += 1
			else
				fixed += 1
				out[#out + 1] = string.format("fixed: %s TextSize %d wrapped %s constraint %s", d:GetFullName(), d.TextSize, tostring(d.TextWrapped), tostring(d:FindFirstChildOfClass("UITextSizeConstraint") ~= nil))
			end
		end
	end
end
table.insert(out, 1, string.format("screen text: %d TextScaled, %d fixed", scaled, fixed))
return table.concat(out, "\n")

-- ==== call 081 at 2026-10-15T17:05:22.166Z (execute_luau, Edit; verbatim below) ====
-- returned: box 161x35 -> bounds 151 x 15 fits true scaled true | box 217x47 -> bounds 151 x 15 fits true scaled true
local t = game:GetService("StarterGui").SeasonGui.FacePicker.Title
local g = Instance.new("ScreenGui")
g.Name = "ZZ_D4TitleProbe"
g.Parent = game:GetService("CoreGui")
local made = {}
for i, s in { Vector2.new(161, 35), Vector2.new(217, 47) } do
	local c = t:Clone()
	c.Text = "Pick a lantern face"
	c.Position = UDim2.fromOffset(10, 60 * i)
	c.Size = UDim2.fromOffset(s.X, s.Y)
	c.Parent = g
	made[#made + 1] = c
end
task.wait()
task.wait()
local out = {}
for _, c in made do out[#out + 1] = string.format("box %dx%d -> bounds %.0f x %.0f fits %s scaled %s", c.AbsoluteSize.X, c.AbsoluteSize.Y, c.TextBounds.X, c.TextBounds.Y, tostring(c.TextFits), tostring(c.TextScaled)) end
g:Destroy()
return table.concat(out, "\n")
