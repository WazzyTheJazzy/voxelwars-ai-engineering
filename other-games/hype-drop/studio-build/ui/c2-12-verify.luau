assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 12 (read-only): verifies chunks 1-11.
-- 1. ui-designer step 8 rules on every new GuiObject in StarterGui (ShowGui, and the three new DropGui hooks):
--    no TextBox, Active false, TextScaled false, TextSize >= Ui.MinTextPx, no invisible text, no default
--    font, one UI modifier per class per element, no Offset-sized major element, a backdrop or a stroke
--    behind every text (a Contextual UIStroke counts as a stroke) with luma contrast >= 0.4.
-- 2. Template = preview: the eight Show subtrees, property by property.
-- 3. Main's boot checks that walk names (checkNeon over Templates, GearPreview and Map; checkPulseParts;
--    checkScreens' screen names) find nothing new to fail on.
-- 4. The six new Fx templates: no Light, bursts <= Fx.MaxBurstParticles, emitters off, part flags.
-- 5. ShowGui's FD6 hook attributes and the expected names exist.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Balance = fresh(ReplicatedStorage.Shared.Config.Balance)
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Assets = fresh(ReplicatedStorage.Shared.Config.Assets)

local issues = {}
local notes = {}
local function flag(tag, o)
	table.insert(issues, tag .. ": " .. (typeof(o) == "Instance" and o:GetFullName() or tostring(o)))
end
local function lum(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

-- 1. GUI rules
local showGui = StarterGui:FindFirstChild("ShowGui")
assert(showGui, "StarterGui.ShowGui is missing")
local hud = StarterGui.DropGui.Hud
local roots = { showGui, hud.BeatRing:FindFirstChild("CountLabel"), hud.BeatRing:FindFirstChild("ZoneTrail"), hud:FindFirstChild("CountHint") }
local checked = 0
for _, root in roots do
	if root == nil then
		flag("MISSING ROOT", "a Hud hook")
		continue
	end
	local list = root:GetDescendants()
	if root:IsA("GuiObject") then
		table.insert(list, root)
	end
	for _, o in list do
		if o:IsA("TextBox") then
			flag("TEXTBOX", o)
		end
		if o:IsA("GuiObject") then
			checked += 1
			if o.Active then
				flag("ACTIVE", o)
			end
			local isText = o:IsA("TextLabel") or o:IsA("TextButton")
			if (o:IsA("Frame") or o:IsA("GuiButton") or isText or o:IsA("ViewportFrame")) and o.Size.X.Scale < 0.01 and o.Size.X.Offset > 32 then
				flag("OFFSET SIZE", o)
			end
			local counts = {}
			for _, c in o:GetChildren() do
				if c:IsA("UIBase") then
					counts[c.ClassName] = (counts[c.ClassName] or 0) + 1
				end
			end
			for cls, n in counts do
				if n > 1 then
					flag("DUPLICATE " .. cls, o)
				end
			end
			if isText then
				if o.TextScaled then
					flag("TEXTSCALED", o)
				end
				if o.TextSize < Balance.Ui.MinTextPx then
					flag("SMALL TEXT " .. o.TextSize, o)
				end
				if o.TextTransparency >= 1 then
					flag("INVISIBLE TEXT", o)
				end
				if o.Font == Enum.Font.SourceSans or o.Font == Enum.Font.Legacy then
					flag("DEFAULT FONT", o)
				end
				local stroke = o:FindFirstChildOfClass("UIStroke")
				local stroked = o.TextStrokeTransparency <= 0.5
					or (stroke ~= nil and stroke.Enabled and stroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual and stroke.Transparency <= 0.5)
				local backdrop = o
				while backdrop and backdrop:IsA("GuiObject") and backdrop.BackgroundTransparency >= 0.5 do
					backdrop = backdrop.Parent
				end
				local bgLum = if backdrop and backdrop:IsA("GuiObject") then lum(backdrop.BackgroundColor3) else nil
				if not stroked and not bgLum then
					flag("NO BACKDROP OR STROKE", o)
				elseif not stroked and bgLum and math.abs(bgLum - lum(o.TextColor3)) < 0.4 then
					flag("LOW CONTRAST", o)
				end
			end
		end
	end
end
table.insert(notes, "GuiObjects checked (StarterGui): " .. checked)

-- 1b. The same text rules on the SurfaceGui hooks (fixed canvas px; no Ui.MinTextPx there, the canvas is world-sized).
local layer = workspace.Map.Arena.HeadlineScreen.HeadlineGui:FindFirstChild("ShowLayer")
if layer == nil then
	flag("MISSING", "HeadlineGui.ShowLayer")
end

-- 2. Template = preview
local PROPS = {
	Frame = { "Name", "Visible", "Size", "Position", "AnchorPoint", "ZIndex", "BackgroundColor3", "BackgroundTransparency" },
	ViewportFrame = { "Name", "Size", "Position", "AnchorPoint", "ZIndex", "BackgroundColor3", "BackgroundTransparency", "SizeConstraint", "Ambient", "LightColor", "LightDirection" },
	TextLabel = { "Name", "Size", "Position", "AnchorPoint", "ZIndex", "Text", "TextSize", "TextColor3", "TextScaled" },
	UICorner = { "Name", "CornerRadius" },
}
local function signature(root)
	local parts = {}
	local list = root:GetDescendants()
	table.insert(list, 1, root)
	for _, o in list do
		local props = PROPS[o.ClassName]
		local line = o.ClassName
		if props then
			for _, p in props do
				line ..= "|" .. tostring(o[p])
			end
		end
		for k, v in o:GetAttributes() do
			line ..= "|@" .. k .. "=" .. tostring(v)
		end
		table.insert(parts, line)
	end
	table.sort(parts)
	return table.concat(parts, "\n")
end
local screens = { { "ledpanels", "PanelGui" }, { "jumbotrons", "JumboGui" } }
local pairsChecked = 0
for _, s in screens do
	for _, screenName in { "ScreenL", "ScreenR" } do
		local tpl = ServerStorage.Templates.Gear[s[1]][screenName][s[2]]:FindFirstChild("Show")
		local pre = ReplicatedStorage.Assets.GearPreview[s[1]][screenName][s[2]]:FindFirstChild("Show")
		if not tpl or not pre then
			flag("MISSING SHOW", s[1] .. "." .. screenName)
		elseif signature(tpl) ~= signature(pre) then
			flag("TEMPLATE != PREVIEW", tpl)
		else
			pairsChecked += 1
		end
	end
end
table.insert(notes, "template = preview pairs: " .. pairsChecked .. "/4")

-- 3. Main's name-walking boot checks
local neon = {}
for _, n in Assets.NeonParts do
	neon[n] = true
end
local pulse = {}
for _, n in Assets.PulseParts do
	pulse[n] = true
end
for _, venue in Content.Venues do
	for _, n in venue.pulseParts do
		pulse[n] = true
	end
end
local screenNames = {}
for _, screensOf in Assets.ScreenGuis do
	for screenName in screensOf do
		screenNames[screenName] = true
	end
end
local walked = 0
for _, root in { ServerStorage:FindFirstChild("Templates"), ReplicatedStorage.Assets:FindFirstChild("GearPreview"), workspace:FindFirstChild("Map") } do
	if root then
		for _, d in root:GetDescendants() do
			walked += 1
			if neon[d.Name] and not (d.ClassName == "Part" and d.Material == Enum.Material.Neon) then
				flag("checkNeon WOULD FAIL", d)
			end
			if pulse[d.Name] and root ~= workspace:FindFirstChild("Map") and not (d:IsA("BasePart") and d.Material == Enum.Material.Neon) then
				flag("checkPulseParts WOULD FAIL", d)
			end
			if screenNames[d.Name] and d.ClassName ~= "Part" then
				flag("checkScreens WOULD FAIL", d)
			end
		end
	end
end
table.insert(notes, "Main name checks walked " .. walked .. " descendants")

-- 4. The six new Fx templates
local fx = ReplicatedStorage.Assets.Fx
for _, name in { "TierRing", "TierGlint", "TrophyRise", "VenueShutter", "PhoneLight", "ScanPlane" } do
	local item = fx:FindFirstChild(name)
	if not item then
		flag("MISSING FX", name)
		continue
	end
	local list = item:GetDescendants()
	table.insert(list, item)
	for _, d in list do
		if d:IsA("Light") then
			flag("LIGHT IN FX", d)
		elseif d:IsA("ParticleEmitter") then
			if d.Enabled then
				flag("EMITTER ON", d)
			end
			local burst = d:GetAttribute("BurstCount")
			if burst and burst > Balance.Fx.MaxBurstParticles then
				flag("BURST > MAX", d)
			end
			if not string.find(d.Texture, "^rbxasset://") then
				flag("NON-BUILT-IN TEXTURE", d)
			end
		elseif d:IsA("BasePart") then
			if not d.Anchored or d.CanCollide or d.CanQuery or d.CanTouch or d.CastShadow then
				flag("PART FLAGS", d)
			end
		elseif d:IsA("Decal") or d:IsA("Texture") or d:IsA("ImageLabel") then
			flag("IMAGE ASSET", d)
		end
	end
end
table.insert(notes, "Assets.Fx children: " .. #fx:GetChildren())

-- 5. FD6 names and hook attributes
local expected = {
	"Letterbox", "Letterbox.TopBar", "Letterbox.BottomBar", "Letterbox.BottomBar.SkipHint",
	"ShowCard", "ShowCard.Title", "ShowCard.Subtitle", "ShowCard.Detail", "ShowCard.AccentBar", "ShowCard.PopScale",
	"ShowCard.Styles.Venue", "ShowCard.Styles.Result", "ShowCard.Styles.Loss",
	"VsCard", "VsCard.YouFace", "VsCard.YouLabel", "VsCard.VsLabel", "VsCard.RivalFace", "VsCard.RivalLabel", "VsCard.PopScale",
	"Ticker", "Ticker.Icon", "Ticker.Glyph", "Ticker.TickerLabel", "Ticker.PopScale", "Ticker.Icon.Sweep",
}
local function at(root, path)
	local node = root
	for part in string.gmatch(path, "[^%.]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end
for _, path in expected do
	if at(showGui, path) == nil then
		flag("MISSING NAME", "ShowGui." .. path)
	end
end
for _, path in { "Glitch.Slice1", "Glitch.Slice6", "Eyes.EyeL", "Eyes.EyeR", "Eyes.Glint", "Sparks.Spark1", "Sparks.Spark8", "Count", "Title", "Sub", "NextPlate" } do
	if layer and at(layer, path) == nil then
		flag("MISSING NAME", "ShowLayer." .. path)
	end
end
local hooks = { ShowtimeLast = "", ShowtimePlayed = 0, ShowtimeState = "Idle", CountInShown = 0, TickerShown = 0, ZoneOn = false, DjLoop = "", TrophiesRisen = 0, CameraShots = 0, CameraFades = 0 }
for name, value in hooks do
	if showGui:GetAttribute(name) ~= value then
		flag("HOOK ATTRIBUTE " .. name .. "=" .. tostring(showGui:GetAttribute(name)), showGui)
	end
end
if not (showGui.DisplayOrder == 2 and showGui.ScreenInsets == Enum.ScreenInsets.DeviceSafeInsets and not showGui.ResetOnSpawn and showGui.Enabled) then
	flag("SHOWGUI PROPERTIES", showGui)
end
for _, child in showGui:GetChildren() do
	if child:IsA("GuiObject") and child.Visible then
		flag("VISIBLE BY DEFAULT", child)
	end
end

return string.format("issues=%d\n%s\n%s", #issues, table.concat(issues, "\n"), table.concat(notes, "\n"))
