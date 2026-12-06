assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (story build), ui-designer N6, chunk u2 (read-only): the mobile arithmetic for the story UI
-- at 844x390 (the phone reference) and 1920x1080 (desktop). The MCP has no device emulation, so each element's
-- pixel rect is solved from Scale, Offset, AnchorPoint, SizeConstraint (RelativeXX / YY), UISizeConstraint and
-- UIAspectRatioConstraint (ScreenGui DeviceSafeInsets = the full screen on a phone with no notch, the worst
-- case for the top band). Rules at 844x390: nothing but the Letterbox bars in the top 58 px band, no content in
-- the bottom-right 180x180 zone, every button at least 44 px each way, the Dialogue at y >= 0.70.
-- Run it before and after the pass (it reads, it writes nothing).
local StarterGui = game:GetService("StarterGui")

local TOP_BAND = 58
local JUMP = 180
local MIN_TARGET = 44

local function solve(root: Instance, object: Instance, screen: Vector2): (Vector2, Vector2)
	local chain = {}
	local node: Instance? = object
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
			local aspect = o:FindFirstChildOfClass("UIAspectRatioConstraint")
			if aspect and aspect.AspectRatio > 0 then
				if aspect.DominantAxis == Enum.DominantAxis.Width then
					h = w / aspect.AspectRatio
				else
					w = h * aspect.AspectRatio
				end
			end
			local x = pos.X + size.X * o.Position.X.Scale + o.Position.X.Offset - w * o.AnchorPoint.X
			local y = pos.Y + size.Y * o.Position.Y.Scale + o.Position.Y.Offset - h * o.AnchorPoint.Y
			pos, size = Vector2.new(x, y), Vector2.new(w, h)
		end
	end
	return pos, size
end

local function hits(pos: Vector2, size: Vector2, x0: number, y0: number, x1: number, y1: number): boolean
	return pos.X < x1 and pos.X + size.X > x0 and pos.Y < y1 and pos.Y + size.Y > y0
end

local function overlap(p1: Vector2, s1: Vector2, p2: Vector2, s2: Vector2): number
	local w = math.min(p1.X + s1.X, p2.X + s2.X) - math.max(p1.X, p2.X)
	local h = math.min(p1.Y + s1.Y, p2.Y + s2.Y) - math.max(p1.Y, p2.Y)
	if w > 0 and h > 0 then
		return w * h
	end
	return 0
end

local titleGui = StarterGui.TitleGui
local showGui = StarterGui.ShowGui
local dropGui = StarterGui.DropGui

-- { root, path under root, kind } kind: "content" (counts against the zones), "button" (44 px rule), "frame"
local items = {
	{ titleGui, "Title.Logo", "content" },
	{ titleGui, "Title.StoryButton", "button" },
	{ titleGui, "Title.ArenaButton", "button" },
	{ titleGui, "Title.TourButton", "button" },
	{ titleGui, "Title.Status", "content" },
	{ titleGui, "StoryMenu", "frame" },
	{ titleGui, "StoryMenu.Heading", "content" },
	{ titleGui, "StoryMenu.Status", "content" },
	{ titleGui, "StoryMenu.Cards", "frame" },
	{ titleGui, "StoryMenu.Cards.CardTemplate", "frame" },
	{ titleGui, "StoryMenu.Cards.CardTemplate.PlayButton", "button" },
	{ titleGui, "StoryMenu.Footer", "frame" },
	{ titleGui, "StoryMenu.Footer.FreePlayButton", "button" },
	{ titleGui, "TourLog", "frame" },
	{ titleGui, "TourLog.Heading", "content" },
	{ titleGui, "TourLog.BackButton", "button" },
	{ titleGui, "TourLog.Tabs", "frame" },
	{ titleGui, "TourLog.Tabs.TabTemplate", "button" },
	{ titleGui, "TourLog.Pages", "frame" },
	{ titleGui, "TourLog.Records", "content" },
	{ titleGui, "TourLog.Records.RecordsTitle", "content" },
	{ titleGui, "TourLog.Records.RecordsList", "content" },
	{ titleGui, "TourMenuButton", "button" },
	{ showGui, "Dialogue", "content" },
	{ showGui, "Dialogue.Portrait", "content" },
	{ showGui, "Dialogue.NameTag", "content" },
	{ showGui, "Dialogue.LineLabel", "content" },
	{ showGui, "Dialogue.TapHint", "content" },
	{ showGui, "Dialogue.SkipButton", "button" },
	{ dropGui, "Hud.LoopBar", "content" },
	{ dropGui, "Hud.HypeMeter", "content" },
	{ dropGui, "Hud.HoloTagButton", "button" },
	{ dropGui, "Hud.GearButton", "button" },
	{ dropGui, "Hud.PayoutCard", "content" },
	{ showGui, "VsCard", "content" },
	{ showGui, "ShowCard", "content" },
	{ showGui, "Ticker", "content" },
	{ showGui, "Letterbox.BottomBar", "frame" },
}

local function find(root: Instance, path: string): Instance?
	local node: Instance? = root
	for part in string.gmatch(path, "[^%.]+") do
		node = if node then node:FindFirstChild(part) else nil
		if node == nil then
			return nil
		end
	end
	return node
end

local out = {}
local issues = 0
for _, screen in { Vector2.new(844, 390), Vector2.new(1920, 1080) } do
	local phone = screen.X == 844
	table.insert(out, string.format("== %dx%d ==", screen.X, screen.Y))
	local rects: { [string]: { Vector2 } } = {}
	for _, item in items do
		local obj = find(item[1], item[2])
		if obj == nil or not obj:IsA("GuiObject") then
			table.insert(out, "MISSING " .. item[2])
			issues += 1
			continue
		end
		local pos, size = solve(item[1], obj, screen)
		rects[item[2]] = { pos, size }
		local tags = {}
		if phone and item[3] == "content" and hits(pos, size, 0, 0, screen.X, TOP_BAND) then
			table.insert(tags, "TOP BAND")
			issues += 1
		end
		if phone and item[3] ~= "frame" and hits(pos, size, screen.X - JUMP, screen.Y - JUMP, screen.X, screen.Y) then
			table.insert(tags, "JUMP ZONE" .. (if item[3] == "button" then " (BUTTON)" else ""))
		end
		if item[3] == "button" and (size.X < MIN_TARGET - 0.5 or size.Y < MIN_TARGET - 0.5) then
			table.insert(tags, "SMALL TARGET")
			issues += 1
		end
		table.insert(out, string.format("%s: x %d..%d y %d..%d (%dx%d) %s", item[2], pos.X, pos.X + size.X, pos.Y, pos.Y + size.Y, size.X, size.Y, table.concat(tags, " ")))
	end
	local function pair(a: string, b: string)
		local ra, rb = rects[a], rects[b]
		if ra and rb then
			local area = overlap(ra[1], ra[2], rb[1], rb[2])
			if area > 0 then
				issues += 1
				table.insert(out, string.format("OVERLAP %s x %s: %d px2", a, b, area))
			end
		end
	end
	pair("TourLog.BackButton", "TourLog.Records")
	pair("TourLog.BackButton", "TourLog.Records.RecordsTitle")
	pair("TourLog.Heading", "TourLog.BackButton")
	pair("TourLog.Tabs", "TourLog.Records")
	pair("TourLog.Pages", "TourLog.Records")
	pair("TourMenuButton", "Hud.HoloTagButton")
	pair("TourMenuButton", "Hud.GearButton")
	pair("TourMenuButton", "Hud.PayoutCard")
	pair("TourMenuButton", "Hud.HypeMeter")
	pair("TourMenuButton", "Hud.LoopBar")
	pair("Hud.LoopBar", "Hud.HypeMeter")
	pair("Dialogue.NameTag", "Dialogue.SkipButton")
	pair("Dialogue.LineLabel", "Dialogue.SkipButton")
	pair("Dialogue.LineLabel", "Dialogue.TapHint")
	pair("Dialogue.LineLabel", "Dialogue.Portrait")
	pair("Dialogue.Portrait", "Dialogue.NameTag")
	pair("Dialogue", "Letterbox.BottomBar")
	local d = rects["Dialogue"]
	if d and d[1].Y / screen.Y < 0.699 then
		issues += 1
		table.insert(out, "DIALOGUE ABOVE y 0.70")
	end
end
return string.format("issues=%d\n%s", issues, table.concat(out, "\n"))
