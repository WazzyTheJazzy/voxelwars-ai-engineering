assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 13 (read-only): the mobile arithmetic check
-- for the new screen hooks at 844x390 (the phone reference) and 1920x1080 (desktop). The MCP has no device
-- emulation, so each element's pixel rect is solved from Scale, Offset, AnchorPoint, SizeConstraint and its
-- UISizeConstraint (ShowGui and DropGui both use DeviceSafeInsets: the full screen on a phone with no notch,
-- the worst case for the top band). Rules at 844x390: nothing but the Letterbox bars in the top 58 px band
-- (the Roblox top bar), no content in the bottom-right 180x180 zone, the Ticker (with its pop-out) clear of
-- the BoostBar; the ShowCard's per-style content height is estimated from TextService line heights.
local StarterGui = game:GetService("StarterGui")
local TextService = game:GetService("TextService")

local TOP_BAND = 58
local JUMP = 180
local showGui = StarterGui.ShowGui
local hud = StarterGui.DropGui.Hud

-- The pixel rect of object (a descendant of root) on a screen of the given size.
local function rect(root, object, screen)
	local chain = {}
	local node = object
	while node and node ~= root do
		table.insert(chain, 1, node)
		node = node.Parent
	end
	local pos, size = Vector2.zero, screen
	for _, o in chain do
		if o:IsA("GuiObject") then
			local w = (if o.SizeConstraint == Enum.SizeConstraint.RelativeYY then size.Y else size.X) * o.Size.X.Scale + o.Size.X.Offset
			local h = (if o.SizeConstraint == Enum.SizeConstraint.RelativeXX then size.X else size.Y) * o.Size.Y.Scale + o.Size.Y.Offset
			local limit = o:FindFirstChildOfClass("UISizeConstraint")
			if limit then
				w = math.clamp(w, limit.MinSize.X, limit.MaxSize.X)
				h = math.clamp(h, limit.MinSize.Y, limit.MaxSize.Y)
			end
			local x = pos.X + size.X * o.Position.X.Scale + o.Position.X.Offset - w * o.AnchorPoint.X
			local y = pos.Y + size.Y * o.Position.Y.Scale + o.Position.Y.Offset - h * o.AnchorPoint.Y
			pos, size = Vector2.new(x, y), Vector2.new(w, h)
		end
	end
	return pos, size
end
local function fmt(pos, size)
	return string.format("x %d..%d y %d..%d (%dx%d)", pos.X, pos.X + size.X, pos.Y, pos.Y + size.Y, size.X, size.Y)
end
local function hits(pos, size, x0, y0, x1, y1)
	return pos.X < x1 and pos.X + size.X > x0 and pos.Y < y1 and pos.Y + size.Y > y0
end
local function lineHeight(text, size, font)
	local ok, bounds = pcall(function()
		return TextService:GetTextSize(text, size, font, Vector2.new(4000, 4000))
	end)
	return if ok then bounds.Y else size
end

local out = {}
local issues = 0
for _, screen in { Vector2.new(844, 390), Vector2.new(1920, 1080) } do
	local phone = screen.X == 844
	table.insert(out, string.format("== %dx%d ==", screen.X, screen.Y))
	local items = {
		{ showGui, showGui.Letterbox.TopBar, "decor" },
		{ showGui, showGui.Letterbox.BottomBar, "decor" },
		{ showGui, showGui.Letterbox.BottomBar.SkipHint, "content" },
		{ showGui, showGui.ShowCard, "content" },
		{ showGui, showGui.VsCard, "glass" },
		{ showGui, showGui.VsCard.YouFace, "content" },
		{ showGui, showGui.VsCard.RivalFace, "content" },
		{ showGui, showGui.VsCard.RivalLabel, "content" },
		{ showGui, showGui.Ticker, "content" },
		{ showGui, showGui.Ticker.Icon, "content" },
		{ showGui, showGui.Ticker.TickerLabel, "content" },
		{ StarterGui.DropGui, hud.BeatRing, "content" },
		{ StarterGui.DropGui, hud.BeatRing.CountLabel, "content" },
		{ StarterGui.DropGui, hud.CountHint, "content" },
	}
	for _, item in items do
		local pos, size = rect(item[1], item[2], screen)
		local tags = {}
		if phone and item[3] ~= "decor" and hits(pos, size, 0, 0, screen.X, TOP_BAND) then
			table.insert(tags, "TOP BAND")
			issues += 1
		end
		if phone and hits(pos, size, screen.X - JUMP, screen.Y - JUMP, screen.X, screen.Y) then
			if item[3] == "content" then
				table.insert(tags, "JUMP ZONE")
				issues += 1
			else
				table.insert(tags, "jump zone: " .. item[3] .. " only")
			end
		end
		table.insert(out, string.format("%s: %s %s", item[2]:GetFullName():gsub("^StarterGui%.", ""), fmt(pos, size), table.concat(tags, " ")))
	end
	-- The GearUnbox pop-out: Icon at P x P, anchored at its bottom-right corner.
	local icon = showGui.Ticker.Icon
	local p = math.clamp(math.floor(icon:GetAttribute("PopHeightFraction") * screen.Y + 0.5), icon:GetAttribute("PopMinPx"), icon:GetAttribute("PopMaxPx"))
	local stripPos, stripSize = rect(showGui, showGui.Ticker, screen)
	local slotPos, slotSize = rect(showGui, icon, screen)
	local right, bottom = slotPos.X + slotSize.X, slotPos.Y + slotSize.Y
	local popPos = Vector2.new(right - p, bottom - p)
	local boostRight = (hud.BoostBar.Position.X.Scale + hud.BoostBar.Size.X.Scale) * screen.X
	local clear = popPos.X - boostRight
	table.insert(out, string.format("Ticker pop-out P=%d: %s, %d px clear of the BoostBar (right edge %d)%s", p, fmt(popPos, Vector2.new(p, p)), clear, boostRight, if clear < 0 then " OVERLAP" else ""))
	if clear < 0 then
		issues += 1
	end
	if phone and hits(popPos, Vector2.new(p, p), 0, 0, screen.X, TOP_BAND) then
		issues += 1
	end
	-- ShowCard content per style (line heights from TextService; legacy enum fonts approximate the families).
	local cardPos, cardSize = rect(showGui, showGui.ShowCard, screen)
	for _, styleName in { "Venue", "Result", "Loss" } do
		local s = showGui.ShowCard.Styles[styleName]
		local titleFont = if s:GetAttribute("TitleFont") == "Numbers" then Enum.Font.Michroma else Enum.Font.Sarpanch
		local subFont = if s:GetAttribute("SubtitleFont") == "Numbers" then Enum.Font.Michroma else Enum.Font.Sarpanch
		local h = 20 -- top and bottom padding
		h += lineHeight("THE SPACE STAGE", s:GetAttribute("TitleSize"), titleFont)
		if s:GetAttribute("AccentBar") then
			h += 4 + s:GetAttribute("AccentBarPx")
		end
		h += 4 + lineHeight("60 FANS", s:GetAttribute("SubtitleSize"), subFont)
		if styleName ~= "Loss" then
			h += 4 + lineHeight("New glow", s:GetAttribute("DetailSize"), Enum.Font.Sarpanch) + 6
		end
		local maxW, maxH = s:GetAttribute("MaxWidth"), s:GetAttribute("MaxHeight")
		local w = math.min(s:GetAttribute("CardWidth") * screen.X, maxW)
		local base = math.min(s:GetAttribute("CardHeight") * screen.Y, maxH)
		local height = math.min(math.max(base, h), maxH)
		local centre = 0.4 * screen.Y
		local top, bottomY = centre - height / 2, centre + height / 2
		local tags = {}
		if phone and top < TOP_BAND then
			table.insert(tags, "TOP BAND")
			issues += 1
		end
		if h > maxH then
			table.insert(tags, "CONTENT > CAP")
			issues += 1
		end
		table.insert(out, string.format("ShowCard %s: %dx%d (content %d), y %d..%d %s", styleName, w, height, h, top, bottomY, table.concat(tags, " ")))
	end
end
return string.format("issues=%d\n%s", issues, table.concat(out, "\n"))
