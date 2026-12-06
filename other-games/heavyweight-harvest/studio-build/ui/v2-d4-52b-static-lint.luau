-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 52b (Edit): the static lint of all of StarterGui and of the field's eight SurfaceGuis.
-- Rules: (1) one modifier of a type per element (a second UIStroke only when its ApplyStrokeMode differs); (2) fonts are the house two (Luckiest Guy, Nunito), never a
-- default (Legacy, SourceSans, Arial...); (3) screen text: a TextScaled label has a UITextSizeConstraint with MinTextSize 14 or more, a fixed one has TextSize 14 or
-- more (world labels use a fixed size by design and are listed, not judged); (4) TextTransparency under 0.9 on screen labels (a label at 1 draws nothing; the
-- script-driven dim states are 0.35-0.45); (5) every GuiButton has a UISizeConstraint with MinSize 44 x 44 (the six FacePicker faces are grid cells: reported
-- apart); (6) TextScaled never with TextWrapped false (that turns TextScaled off); (7) AutoButtonColor false on buttons (ButtonFeel owns hover and press);
-- (8) BorderSizePixel 0; (9) no child named like a property of its parent that it would shadow; (10) no instance in a world GUI keeps its default name; (11)
-- pixel offsets over 32 on a GuiObject's Size or Position (screen UI), listed. Also the modifier totals for the report.
local SG = game:GetService("StarterGui")
local ff = workspace.Map.FestivalField
local out = {}
local counts: { [string]: number } = {}
local function flag(rule: string, text: string)
	counts[rule] = (counts[rule] or 0) + 1
	if counts[rule] <= 14 then table.insert(out, string.format("  [%s] %s", rule, text)) end
end
local SINGLE = { "UICorner", "UIGradient", "UIPadding", "UIScale", "UISizeConstraint", "UITextSizeConstraint", "UIAspectRatioConstraint", "UIListLayout", "UIGridLayout" }
local SHADOWS = { "Selected", "Active", "Size", "Position", "Visible", "Text", "Image", "Name", "Parent", "Font", "Rotation", "Transparency", "Color", "Style", "Archivable", "ClassName", "Enabled", "Modal", "Interactable" }
local families: { [string]: number } = {}
local totals = { UICorner = 0, UIStroke = 0, UIGradient = 0, UIPadding = 0, UISizeConstraint = 0, UITextSizeConstraint = 0, UIAspectRatioConstraint = 0, UIScale = 0, GuiObject = 0, Button = 0 }
local function short(path: string): string return (string.gsub(path, "^StarterGui%.", "")) end
local function lintOne(o: Instance, world: boolean)
	local path = short(o:GetFullName())
	if o:IsA("GuiObject") then
		totals.GuiObject += 1
		if o.BorderSizePixel ~= 0 then flag("8 border", path .. " BorderSizePixel " .. o.BorderSizePixel) end
		if not world then
			local sx, sy, px, py = o.Size.X.Offset, o.Size.Y.Offset, o.Position.X.Offset, o.Position.Y.Offset
			if math.abs(sx) > 32 or math.abs(sy) > 32 or math.abs(px) > 32 or math.abs(py) > 32 then
				flag("11 offset", string.format("%s Size offset (%g, %g) Position offset (%g, %g)", path, sx, sy, px, py))
			end
		end
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			local fam = string.match(o.FontFace.Family, "([%w]+)%.json") or o.FontFace.Family
			families[fam] = (families[fam] or 0) + 1
			if fam ~= "LuckiestGuy" and fam ~= "Nunito" then flag("2 font", path .. " uses " .. fam) end
			local floor = o:FindFirstChildOfClass("UITextSizeConstraint")
			if not world then
				if o.TextScaled then
					if floor == nil or floor.MinTextSize < 14 then flag("3 text size", path .. " is TextScaled without a 14 px floor") end
					if not o.TextWrapped then flag("6 scaled unwrapped", path .. " TextScaled with TextWrapped false") end
				elseif o.TextSize < 14 then
					flag("3 text size", path .. " fixed TextSize " .. o.TextSize)
				end
				if o.TextTransparency >= 0.9 then flag("4 text transparency", path .. " TextTransparency " .. o.TextTransparency) end
			end
		end
		if o:IsA("GuiButton") then
			totals.Button += 1
			local c = o:FindFirstChildOfClass("UISizeConstraint")
			if o.AutoButtonColor then flag("7 autocolor", path .. " AutoButtonColor true") end
			if not world and not (c and c.MinSize.X >= 44 and c.MinSize.Y >= 44) then
				if o.Parent and o.Parent:FindFirstChildOfClass("UIGridLayout") then
					table.insert(out, "  [5 grid cell, sized by its layout] " .. path)
				else
					flag("5 button floor", path .. " has no 44 x 44 UISizeConstraint")
				end
			end
		end
	end
	for _, c in o:GetChildren() do
		if table.find(SHADOWS, c.Name) and (o:IsA("GuiObject") or o:IsA("LayerCollector")) and c.Name ~= "Archivable" then
			-- a child named like a property of the parent: reading parent.<Name> returns the property, never the child
			local ok = pcall(function() return (o :: any)[c.Name] end)
			if ok and typeof((o :: any)[c.Name]) ~= "Instance" then flag("9 shadowed name", path .. " has a child named " .. c.Name .. " that parent." .. c.Name .. " cannot reach") end
		end
		if world and c.Name == c.ClassName then flag("10 default name", path .. "." .. c.Name .. " keeps its default name") end
	end
	for _, cls in SINGLE do
		local n = 0
		for _, c in o:GetChildren() do if c.ClassName == cls then n += 1 end end
		if n > 1 then flag("1 duplicate", path .. " has " .. n .. " " .. cls) end
	end
	local modes: { [string]: boolean } = {}
	for _, c in o:GetChildren() do
		if c:IsA("UIStroke") then
			if modes[c.ApplyStrokeMode.Name] then flag("1 duplicate", path .. " has two UIStrokes with mode " .. c.ApplyStrokeMode.Name) end
			modes[c.ApplyStrokeMode.Name] = true
		end
	end
	if o:IsA("UICorner") then totals.UICorner += 1
	elseif o:IsA("UIStroke") then totals.UIStroke += 1
	elseif o:IsA("UIGradient") then totals.UIGradient += 1
	elseif o:IsA("UIPadding") then totals.UIPadding += 1
	elseif o:IsA("UISizeConstraint") then totals.UISizeConstraint += 1
	elseif o:IsA("UITextSizeConstraint") then totals.UITextSizeConstraint += 1
	elseif o:IsA("UIAspectRatioConstraint") then totals.UIAspectRatioConstraint += 1
	elseif o:IsA("UIScale") then totals.UIScale += 1 end
end
for _, gui in SG:GetChildren() do
	lintOne(gui, false)
	for _, d in gui:GetDescendants() do lintOne(d, false) end
end
local starter = {}
for k, v in totals do starter[k] = v end
-- the world GUIs
local worldGuis = { ff.Entrance.ArchSign.SignGui, ff.WeekRaceBoard.RaceFace.RaceGui, ff.PrizeRaceBoard.RaceFace.RaceGui }
for k = 1, 6 do table.insert(worldGuis, ff.PrizeBeds["Bed" .. k].BedSign.SignGui) end
local before = table.clone(counts)
for _, sg in worldGuis do
	lintOne(sg, true)
	for _, d in sg:GetDescendants() do lintOne(d, true) end
end
local summary = {}
for rule, n in counts do table.insert(summary, string.format("%s: %d", rule, n)) end
table.sort(summary)
local fam = {}
for f, n in families do table.insert(fam, string.format("%s %d", f, n)) end
table.sort(fam)
table.insert(out, 1, "findings by rule (screen UI and world GUIs together): " .. (if #summary == 0 then "none" else table.concat(summary, " | ")))
table.insert(out, 2, "font families over every text element: " .. table.concat(fam, ", "))
table.insert(out, 3, string.format("StarterGui totals: %d GuiObjects, %d buttons, UICorner %d, UIStroke %d, UIGradient %d, UIPadding %d, UISizeConstraint %d, UITextSizeConstraint %d, UIAspectRatioConstraint %d, UIScale %d", starter.GuiObject, starter.Button, starter.UICorner, starter.UIStroke, starter.UIGradient, starter.UIPadding, starter.UISizeConstraint, starter.UITextSizeConstraint, starter.UIAspectRatioConstraint, starter.UIScale))
table.insert(out, 4, string.format("world GUIs (8 SurfaceGuis): %d GuiObjects; UICorner %d, UIStroke %d, UIGradient %d in all (StarterGui and world)", totals.GuiObject - starter.GuiObject, totals.UICorner, totals.UIStroke, totals.UIGradient))
return table.concat(out, "\n")
