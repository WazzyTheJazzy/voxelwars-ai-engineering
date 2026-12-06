assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (story build), ui-designer N6, chunk u3 (read-only): the step 8 rule check, per ScreenGui,
-- with a true WCAG contrast ratio. Text sits on the nearest ancestor that is at least half opaque, blended
-- over WHITE (the brightest drop frame, the worst case); text with a NightInk-like outline at <= 0.5 passes on
-- the outline. Rules: no TextBox, fixed TextSize >= 14 (TextScaled needs a 14 floor), no default font, no
-- invisible text, contrast >= 4.5 (large text >= 3), every button >= 44 px (UISizeConstraint MinSize or
-- the arithmetic), no duplicate modifier class, no Offset size on a major element.
-- ROOTS is edited per run: { ScreenGui or element, ... }.
local StarterGui = game:GetService("StarterGui")
local ROOTS = { StarterGui.TitleGui, StarterGui.ShowGui, StarterGui.DropGui.Hud.LoopBar }

local function lin(c: number): number
	return if c <= 0.04045 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
end
local function lum(c: Color3): number
	return 0.2126 * lin(c.R) + 0.7152 * lin(c.G) + 0.0722 * lin(c.B)
end
local function blendOverWhite(c: Color3, t: number): Color3
	return Color3.new(c.R * (1 - t) + t, c.G * (1 - t) + t, c.B * (1 - t) + t)
end
local function ratio(a: Color3, b: Color3): number
	local la, lb = lum(a), lum(b)
	if la < lb then
		la, lb = lb, la
	end
	return (la + 0.05) / (lb + 0.05)
end

local issues, texts, buttons, boxes, scaled = {}, 0, 0, 0, 0
local minText, minRatio = 999, 999
local function flag(tag: string, o: Instance, extra: string?)
	table.insert(issues, tag .. ": " .. o:GetFullName():gsub("^StarterGui%.", "") .. (if extra then " " .. extra else ""))
end

for _, root in ROOTS do
	local nodes = root:GetDescendants()
	table.insert(nodes, 1, root)
	for _, o in nodes do
		if o:IsA("TextBox") then
			boxes += 1
			flag("TEXTBOX", o)
		end
		if o:IsA("GuiObject") then
			local counts: { [string]: number } = {}
			for _, c in o:GetChildren() do
				if c:IsA("UIBase") and not c:IsA("UIListLayout") then
					counts[c.ClassName] = (counts[c.ClassName] or 0) + 1
				end
			end
			for cls, n in counts do
				if n > 1 then
					flag("DUPLICATE " .. cls, o)
				end
			end
			if (o:IsA("Frame") or o:IsA("GuiButton")) and o.Size.X.Scale == 0 and o.Size.X.Offset > 32 then
				flag("OFFSET SIZE", o)
			end
		end
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			texts += 1
			local effective = o.TextSize
			if o.TextScaled then
				scaled += 1
				local c = o:FindFirstChildOfClass("UITextSizeConstraint")
				effective = if c then c.MinTextSize else 0
			end
			minText = math.min(minText, effective)
			if effective < 14 then
				flag("SMALL TEXT " .. effective, o)
			end
			local family = o.FontFace.Family
			if string.find(family, "SourceSans") or string.find(family, "legacy") or o.Font == Enum.Font.Legacy then
				flag("DEFAULT FONT", o, family)
			end
			if o.TextTransparency >= 1 then
				flag("INVISIBLE TEXT", o)
			end
			-- contrast: empty text on a transparent button (a hit pad) has nothing to read
			if o.Text ~= "" or o:IsA("TextLabel") then
				local backdrop: Instance? = o
				while backdrop and backdrop:IsA("GuiObject") and backdrop.BackgroundTransparency >= 0.5 do
					backdrop = backdrop.Parent
				end
				if backdrop and not backdrop:IsA("GuiObject") then
					-- TitleGui's text sits on its own full-screen dim (Backdrop, NightInk at 0.35)
					local dim = backdrop:FindFirstChild("Backdrop")
					if dim and dim:IsA("GuiObject") then
						backdrop = dim
					end
				end
				local outlined = o.TextStrokeTransparency <= 0.5
				if backdrop and backdrop:IsA("GuiObject") then
					local bg = blendOverWhite(backdrop.BackgroundColor3, backdrop.BackgroundTransparency)
					local r = ratio(o.TextColor3, bg)
					local large = effective >= 24 or (effective >= 18.66 and o.FontFace.Weight.Value >= 700)
					local need = if large then 3 else 4.5
					if not outlined then
						minRatio = math.min(minRatio, r)
					end
					if r < need and not outlined then
						flag("LOW CONTRAST", o, string.format("%.2f (need %.1f) over %s", r, need, backdrop.Name))
					end
				elseif not outlined then
					flag("NO BACKDROP OR OUTLINE", o)
				end
			end
		end
		if o:IsA("GuiButton") then
			buttons += 1
			local minSize = o:FindFirstChildOfClass("UISizeConstraint")
			if not (minSize and minSize.MinSize.X >= 44 and minSize.MinSize.Y >= 44) then
				-- an unconstrained button: only a fixed offset size can prove 44 px
				if not (o.Size.X.Offset >= 44 and o.Size.Y.Offset >= 44) then
					flag("NO 44 MINSIZE", o)
				end
			end
		end
	end
end
return string.format(
	"issues=%d texts=%d buttons=%d textboxes=%d scaledText=%d minTextSize=%s minUnoutlinedContrast=%.2f\n%s",
	#issues,
	texts,
	buttons,
	boxes,
	scaled,
	tostring(minText),
	minRatio,
	table.concat(issues, "\n")
)
