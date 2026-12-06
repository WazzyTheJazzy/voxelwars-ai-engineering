-- VoxelWars UI replay, chunk 99: mobile arithmetic check (builds a temporary gui and destroys it).
-- Installs _G.VWUI.check(target, show, ignoreJump) and _G.VWUI.crowd(target, state) and runs them on the ScreenGuis.
-- check clones a ScreenGui's children into fixed frames the size of the content area: under the 58 px top bar and
-- inside the CoreUISafeInsets. Aiden's iPhone (844x390) gives 772x332, a phone with no side insets 844x332, desktop
-- (1920x1080) 1920x1022. It lets the engine lay them out and checks, at each size:
--  * every visible GuiButton is at least 44x44 px;
--  * every non-empty text box is at least 14 px tall and its text fits (TextFits);
--  * nothing (outside ScrollingFrames) leaves the content area, except the overscanned Scrim and Dim;
--  * no icon (ImageLabel with IconKey) overlaps a sibling text label;
--  * on a phone, nothing drawn sits in the jump zone: the content's bottom-right 180x180, x > W-180 and y > H-180,
--    except the touch buttons (descendants of a "TouchActions" frame), which are controls and are judged below.
-- `show` lists Names forced visible (hidden panels and moments); `ignoreJump` lists full-screen overlays.
-- A ScreenGui with Theme.Phone rows (HubHud, MatchHud) takes them in both phone runs through UIKit.ApplyPhoneRows, the
-- code the client runs, so the check and the game cannot drift. The desk run never takes them. HubHud also gets the two
-- Music/Sound toggles AudioToggles builds at run time (the kit's own PriceButton, its Config row, lifted on touch), so
-- their phone row is measured too. MatchHud's phone runs also get the two touch buttons TouchActions builds at run time
-- (Release 1 "Controls"), with their Theme.Phone rows.
-- crowd measures one state of HubHud or MatchHud (reports/v1/experience-designer-phone-look.md, CROWDING BUDGET):
--  * cover: the union of what is drawn (a background, an image, or the text's own bounds) on a 2 px raster, as a share
--    of the content area. On touch it is HUD-only: hub at rest <= 20%, match at rest <= 26%, match with two feed lines
--    <= 30%. HUD plus the two touch buttons may reach the budget + 4 (30% rest, 34% feed). The two buttons alone are
--    <= 4% of the screen. The desk run is reported and never budgeted;
--  * centre window x 28%..72%, y 20%..66% of the content: 0 drawn px on a phone (buttons counted);
--  * touch zone x > W-180, y > H-180: no HUD drawn and no HUD button on a phone (the controls are not HUD);
--  * thumb zone x < 0.4W, y > H/3: no GuiButton on a phone except PlayButton and the Hotbar slots;
--  * controls (our two buttons plus the engine's jump, Sprint and Crouch, modelled from Config): each >= 56 px on a
--    side, inside the screen, >= 8 px from every other control (CONTROLS.MinGap: two tap targets, a mis-tap gap) and
--    >= 4 px from every drawn HUD box (CONTROLS.MinHudGap: a HUD box is not a tap target, so it needs air, not a
--    mis-tap gap; 2026-11-10, Action sits 6 px from the armour row at 772). An overlap counts as a negative gap.
--    Their place is not judged by the touch zone.
-- training(w, h) checks the TrainingHud's two phone places against MatchHud's InfoPanel (see there).
-- The 667x317 run is reported as "info" and never fails the check.
-- The kit is a fresh copy (UIKit, UI, Config, MetaConfig and Theme cloned into ServerStorage.VW_MobileCheckKit,
-- ReloadTheme), since an Edit require keeps the first table it saw. The copy is destroyed at the end. Before ApplyPhoneRows existed, the phone runs measure
-- the saved layout and the line says so.
-- room() (Release 2, the dressing room) lays LockerPanel's room GUI out through WardrobeLayout on clones (WardrobeLayout,
-- WardrobeRules and ClassKits join the kit copy) and saves its verdict on ServerStorage.VoxelTest's WardrobeUi99
-- attribute, which C133 Phone reads in play (see room() below). It also judges the offer sheet's Chips on the phone sheet.
-- PH-2: it judges the configured phone layout (Theme.Wardrobe.Layout.PhoneMode; "PhoneSide", the side column) with checks
-- R1-R10, each with a control that must fail, and keeps the sheet's runs as the rollback's budgets.
-- PH-2b (reports/v1/experience-designer-ph2b-look.md, UI/99 CHECKS): the side column is also laid out at 810x353 (Aiden's
-- phone), 844x372 and 932x372 (judged) and 667x317 (reported), each group through WardrobeLayout.Apply then Choose (the
-- chosen tab's name), and judged on R11 words fit, R12 column fill and R13 tabs, each with a v752 control that must fail
-- (see room()). crates() (C1) judges the Chests odds columns with Theme.Phone.CratesPanel; its line sits beside HubPanels'.
-- What a run puts in Studio, all removed before it returns: ServerStorage.VW_MobileCheckKit (a Folder: ModuleScript copies
-- of UI, UIKit and WardrobeLayout, and Shared with Config, MetaConfig, Theme, WardrobeRules, ClassKits, LootRules and
-- Progression, so the place holds 165 scripts while it runs), one StarterGui.VW_MobileCheck ScreenGui at a time (each block's host, destroyed at the
-- block's end; crates() and room() use the same host) and ItemShop's sample tabs and cells (destroyed after its check). What stays: the WardrobeUi99 attribute
-- on ServerStorage.VoxelTest (the verdict, replaced on each run) and _G.VWUI in the Edit VM (not in the place). A run that
-- errors part-way can leave the kit folder, a host or ItemShop's samples: the next run destroys the first two before it
-- builds; samples left under ItemShop.Panel (Tabs, Grid) are removed by hand.
-- kits() (Release 2, K2, the Class Kits) lays out the Shop's saved-hidden KitGrid and ChampionBundleRow and every ClassCard's
-- ClassKitButton on clones at the phone sizes, with the cells and phone rows MetaUI gives them, and judges every class's
-- Perk fit while its Kit button shows (see kits() below).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
_G.VWUI = _G.VWUI or {}
local P = _G.VWUI
-- Full-screen dims deliberately extend past the safe area (look-1 #4); CrateReveal's light layers and chest bleed on purpose.
local OVERSCAN = {
	Scrim = true, Dim = true, Flash = true, Rainbow = true, Rays = true, Glow = true, ItemGlow = true, Crate = true,
	Beams = true, Beam1 = true, Beam2 = true, Beam3 = true, Beam4 = true, Beam5 = true,
}
local PHONES = { { "Phone772", 772, 332 }, { "Phone844", 844, 332 } }
local INFO_PHONES = { { "Phone667", 667, 317 } } -- reported, never judged
local DESK = { "Desk", 1920, 1022 }
local ZONE = 180 -- px: the touch-control zone's side, from the content's bottom-right corner
local EDGE = 0.5 -- px of float slack on a zone edge
local BUDGET = { HubRest = 20, MatchRest = 26, MatchFeed = 30 } -- % of the content area, HUD only
local WITH_BUTTONS = 4 -- % a match state may add for the two touch buttons (HUD + buttons <= budget + this)
local CONTROLS = { MinSide = 56, MinGap = 8, MinHudGap = 4, MaxShare = 4 } -- px, px (control to control), px (control to HUD box), % (our two buttons)
local ENGINE_JUMP = { Position = UDim2.new(1, -95, 1, -90), Size = UDim2.fromOffset(70, 70) } -- Roblox's own jump button
local TRAIN = { OpenClear = 8, MeterClear = 4 } -- px the TrainingHud button clears Lobby, its meter clears the InfoPanel
local FEED_SAMPLE = "MapleMauler got bonked by PixelPike"

-- A fresh kit and theme, whatever an earlier Edit require cached.
local SS = game:GetService("ServerStorage")
local stale = SS:FindFirstChild("VW_MobileCheckKit")
if stale then
	stale:Destroy()
end
local kitFolder = Instance.new("Folder")
kitFolder.Name = "VW_MobileCheckKit"
local controllers = game:GetService("StarterPlayer").StarterPlayerScripts.Controllers
controllers.UI:Clone().Parent = kitFolder
controllers.UIKit:Clone().Parent = kitFolder
-- Config needs its MetaConfig and Theme beside it; a fresh copy of the three, for the same caching reason.
local sharedCopy = Instance.new("Folder")
sharedCopy.Name = "Shared"
for _, name in { "Config", "MetaConfig", "Theme" } do
	game:GetService("ReplicatedStorage").Shared[name]:Clone().Parent = sharedCopy
end
sharedCopy.Parent = kitFolder
-- The dressing room's layout code and its pure modules, for room(); the WardrobeLayout copy reads the kit's Shared.
-- WardrobeRules requires LootRules (Slice 12), and LootRules requires Progression, so both come too (PH-2 apply #1).
for _, name in { "WardrobeRules", "ClassKits", "LootRules", "Progression" } do
	game:GetService("ReplicatedStorage").Shared[name]:Clone().Parent = sharedCopy
end
local layoutCopy = controllers.WardrobeLayout:Clone()
do
	local src = layoutCopy.Source
	local i, j = string.find(src, 'local Shared = ReplicatedStorage:WaitForChild("Shared")', 1, true)
	assert(i, "WardrobeLayout: its Shared line moved")
	layoutCopy.Source = string.sub(src, 1, i - 1) .. 'local Shared = script.Parent:WaitForChild("Shared")' .. string.sub(src, j + 1)
end
layoutCopy.Parent = kitFolder
kitFolder.Parent = SS
local UIKit = require(kitFolder.UIKit)
local Theme = UIKit.ReloadTheme()
local Config = require(sharedCopy.Config)
local rowsReady = type(UIKit.ApplyPhoneRows) == "function" and type(Theme.Phone) == "table"
P.kit, P.theme = UIKit, Theme

local function phoneRows(target: string)
	return if rowsReady then Theme.Phone[target] else nil
end

-- AudioToggles.build, with the kit's own builders: the toggles exist at run time only.
local function addToggles(f: Frame, touch: boolean)
	local T = Config.Audio.Toggles
	local holder = Instance.new("Frame")
	holder.Name = T.Name
	holder.AnchorPoint = Vector2.new(1, 1)
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.new(1, T.Inset.X.Offset, 1, T.Inset.Y.Offset - (if touch then T.TouchLift else 0))
	holder.Size = UDim2.fromOffset(T.Size.X.Offset * 2 + T.Gap, T.Size.Y.Offset)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, T.Gap)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = holder
	for order, row in { { "MusicToggle", T.MusicOn }, { "SoundToggle", T.SoundOn } } do
		local button = UIKit.PriceButton(holder, {
			Name = row[1], Amount = "", IconKey = "", LayoutOrder = order, AnchorPoint = Vector2.zero,
			Position = UDim2.new(), Size = T.Size, Studs = false,
		})
		UIKit.SetPrice(button, row[2], "")
		UIKit.SetButtonState(button, T.OnState)
	end
	holder.Parent = f
end

-- TouchActions.Build (Controllers.TouchActions), with the kit's fresh Theme rows: the two touch buttons exist at run time
-- only, on touch devices, and an Edit require would hand that module an old Theme. Their phone rows are MatchHud's own
-- (Theme.Phone.MatchHud "TouchActions.*"), so stage applies them with the rest. Keep in step with makeButton there.
local function addTouch(f: Frame)
	local L = Theme.Touch
	if type(L) ~= "table" then
		return -- a Theme from before the touch buttons
	end
	local holder = Instance.new("Frame")
	holder.Name = "TouchActions"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	for _, row in { { "Action", "Sword", "Hit" }, { "Use", "Plus", "Use" } } do
		local place = L[row[1]]
		local button = Instance.new("TextButton")
		button.Name = row[1]
		button.Text = ""
		button.AutoButtonColor = false
		button.BackgroundColor3 = L.Color
		button.BackgroundTransparency = L.BackgroundTransparency
		button.BorderSizePixel = 0
		button.AnchorPoint, button.Position, button.Size = place.AnchorPoint, place.Position, place.Size
		local icon = Instance.new("ImageLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position, icon.Size = L.IconPosition, L.IconSize
		icon.Parent = button
		UIKit.SetIcon(icon, row[2])
		UIKit.ThickText(button, {
			Name = "Label", SizeTier = L.LabelTier, Text = row[3], AnchorPoint = Vector2.new(0.5, 1),
			Position = L.LabelPosition, Size = L.LabelSize,
		})
		button.Parent = holder
	end
	holder.Parent = f
end

-- One content-area frame holding a clone of the gui, phone rows applied when asked.
local function stage(host: ScreenGui, src: Instance, label: string, w: number, h: number, phone: boolean): Frame
	local f = Instance.new("Frame")
	f.Name = label
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundTransparency = 1
	for _, c in src:GetChildren() do
		c:Clone().Parent = f
	end
	if src.Name == "HubHud" then
		addToggles(f, phone)
	elseif src.Name == "MatchHud" and phone then
		addTouch(f) -- a phone shows them; the desk run is a PC, which builds none
	end
	local rows = if phone then phoneRows(src.Name) else nil
	if rows then
		UIKit.ApplyPhoneRows(f, rows)
	end
	f.Parent = host
	return f
end

local function newHost(): ScreenGui
	local SG = game:GetService("StarterGui")
	local old = SG:FindFirstChild("VW_MobileCheck")
	if old then old:Destroy() end
	local host = Instance.new("ScreenGui")
	host.Name = "VW_MobileCheck"
	host.ScreenInsets = Enum.ScreenInsets.None
	host.Parent = SG
	return host
end

function P.check(target: string, show: { string }?, ignoreJump: { [string]: boolean }?)
	local SG = game:GetService("StarterGui")
	local src = SG:FindFirstChild(target)
	assert(src, "missing " .. target)
	local host = newHost()
	local ign = ignoreJump or {}
	local issues, counts = {}, {}
	local function run(label: string, w: number, h: number, jump: boolean)
		local f = stage(host, src, label, w, h, jump)
		for _, n in show or {} do
			for _, x in f:GetDescendants() do
				if x.Name == n and x:IsA("GuiObject") then x.Visible = true end
			end
		end
		local origin = f.AbsolutePosition
		local n = 0
		for _, d in f:GetDescendants() do
			if not d:IsA("GuiObject") then continue end
			local vis, inScroll, ignored = true, false, false
			local a: Instance? = d
			while a and a ~= f do
				if a:IsA("GuiObject") and not a.Visible then vis = false end
				if a ~= d and a:IsA("ScrollingFrame") then inScroll = true end
				if ign[a.Name] then ignored = true end
				a = a.Parent
			end
			if not vis then continue end
			n += 1
			local p = d.AbsolutePosition - origin
			local s = d.AbsoluteSize
			local path = string.gsub(d:GetFullName(), "^.-%." .. label .. "%.", "")
			if d:IsA("GuiButton") and (s.X < 43.5 or s.Y < 43.5) then
				table.insert(issues, string.format("%s target %dx%d <44: %s", label, s.X, s.Y, path))
			end
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and s.Y < 13.5 then
				table.insert(issues, string.format("%s text box %d px tall: %s", label, s.Y, path))
			end
			if d:IsA("TextLabel") and d.Text ~= "" and not d.TextFits then
				table.insert(issues, string.format("%s text does not fit (%dx%d) \"%s\": %s", label, s.X, s.Y, d.Text, path))
			end
			if not d:FindFirstAncestor("CrateReveal") and (d:IsA("ImageLabel") and d:GetAttribute("IconKey") ~= nil) then
				for _, sib in d.Parent:GetChildren() do
					if sib:IsA("TextLabel") and sib.Visible and sib.Text ~= "" and sib.Name ~= "Count" and sib.Name ~= "Key" and sib.Name ~= "Amount" then -- slot corner badges overlay on purpose
						local q, z = sib.AbsolutePosition - origin, sib.AbsoluteSize
						local ox = math.min(p.X + s.X, q.X + z.X) - math.max(p.X, q.X)
						local oy = math.min(p.Y + s.Y, q.Y + z.Y) - math.max(p.Y, q.Y)
						if ox > 1 and oy > 1 then
							table.insert(issues, string.format("%s icon overlaps text (%dx%d px): %s vs %s", label, ox, oy, path, sib.Name))
						end
					end
				end
			end
			if not inScroll and not OVERSCAN[d.Name] and (p.X < -1 or p.Y < -1 or p.X + s.X > w + 1 or p.Y + s.Y > h + 1) then
				table.insert(issues, string.format("%s outside (%d,%d %dx%d): %s", label, p.X, p.Y, s.X, s.Y, path))
			end
			local drawn = d.BackgroundTransparency < 1 or d:IsA("GuiButton")
				or ((d:IsA("TextLabel")) and d.Text ~= "") or (d:IsA("ImageLabel") and d:GetAttribute("IconKey") ~= nil)
			if jump and drawn and not ignored and not inScroll and not OVERSCAN[d.Name]
				and not (d.Name == "TouchActions" or d:FindFirstAncestor("TouchActions") ~= nil)
				and p.X + s.X > w - ZONE + EDGE and p.Y + s.Y > h - ZONE + EDGE then
				table.insert(issues, string.format("%s jump zone (%d,%d %dx%d): %s", label, p.X, p.Y, s.X, s.Y, path))
			end
		end
		counts[label] = n
		f:Destroy()
	end
	for _, size in PHONES do
		run(size[1], size[2], size[3], true)
	end
	run(DESK[1], DESK[2], DESK[3], false)
	host:Destroy()
	local rows = if phoneRows(target) then " (phone rows applied)" else ""
	return string.format("%s%s: phone772 %d, phone844 %d, desk %d visible checked; issues %d%s", target, rows,
		counts.Phone772, counts.Phone844, counts.Desk, #issues,
		if #issues > 0 then "\n" .. table.concat(issues, "\n") else "")
end

-- ─── Crowding ───────────────────────────────────────────────────────────────

local function shownIn(d: GuiObject, f: Frame): (boolean, boolean)
	local a: Instance? = d
	local inScroll = false
	while a and a ~= f do
		if a:IsA("GuiObject") and not a.Visible then return false, false end
		if a ~= d and a:IsA("ScrollingFrame") then inScroll = true end
		a = a.Parent
	end
	return true, inScroll
end

-- What a gui draws, in content px: its box for a background or an image, the text's own bounds for bare text.
local function drawnRect(d: GuiObject, origin: Vector2): (Vector2?, Vector2?)
	local p, s = d.AbsolutePosition - origin, d.AbsoluteSize
	if d.BackgroundTransparency < 1 then
		return p, s
	end
	if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and d.ImageTransparency < 1 then
		return p, s
	end
	if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 1 then
		local b = d.TextBounds
		local pad = d:FindFirstChildOfClass("UIPadding")
		local l, r, t, bt = 0, 0, 0, 0
		if pad then
			l = pad.PaddingLeft.Scale * s.X + pad.PaddingLeft.Offset
			r = pad.PaddingRight.Scale * s.X + pad.PaddingRight.Offset
			t = pad.PaddingTop.Scale * s.Y + pad.PaddingTop.Offset
			bt = pad.PaddingBottom.Scale * s.Y + pad.PaddingBottom.Offset
		end
		local cw, ch = s.X - l - r, s.Y - t - bt
		local x = p.X + l + (if d.TextXAlignment == Enum.TextXAlignment.Left then 0
			elseif d.TextXAlignment == Enum.TextXAlignment.Right then cw - b.X else (cw - b.X) / 2)
		local y = p.Y + t + (if d.TextYAlignment == Enum.TextYAlignment.Top then 0
			elseif d.TextYAlignment == Enum.TextYAlignment.Bottom then ch - b.Y else (ch - b.Y) / 2)
		return Vector2.new(x, y), b
	end
	return nil, nil
end

local function thumbAllowed(d: GuiObject): boolean
	return d.Name == "PlayButton" or d:FindFirstAncestor("PlayButton") ~= nil or d:FindFirstAncestor("Hotbar") ~= nil
end

-- Descendants of a "TouchActions" frame are controls, not HUD.
local function isControl(d: Instance): boolean
	return d.Name == "TouchActions" or d:FindFirstAncestor("TouchActions") ~= nil
end

-- The engine's touch controls as rectangles in content px: jump (Roblox's own, 70x70) and Sprint and Crouch from
-- Config.Stance.Phone, all at anchor 0 inside the engine's ContextButtonFrame.
local function engineRects(w: number, h: number)
	local phone = Config.Stance.Phone
	local out = {}
	for name, row in {
		Jump = ENGINE_JUMP,
		Sprint = { Position = phone.SprintPosition, Size = phone.ButtonSize },
		Crouch = { Position = phone.CrouchPosition, Size = phone.ButtonSize },
	} do
		local pos, size = row.Position, row.Size
		out[name] = {
			x = pos.X.Scale * w + pos.X.Offset, y = pos.Y.Scale * h + pos.Y.Offset,
			w = size.X.Scale * w + size.X.Offset, h = size.Y.Scale * h + size.Y.Offset,
		}
	end
	return out
end

-- Distance between two rects in px; an overlap is negative (its shallowest depth).
local function gapOf(a, b): number
	local dx = math.max(b.x - (a.x + a.w), a.x - (b.x + b.w), 0)
	local dy = math.max(b.y - (a.y + a.h), a.y - (b.y + b.h), 0)
	local ox = math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
	local oy = math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
	if ox > 0 and oy > 0 then
		return -math.min(ox, oy)
	end
	return math.sqrt(dx * dx + dy * dy)
end

local function shortPath(d: Instance, f: Frame): string
	return (string.gsub(d:GetFullName(), "^.-%." .. f.Name .. "%.", ""))
end

-- Returns { hud, all, share, centre, touch, thumb, issues, minCtlGap, minHudGap }: cover is HUD-only (hud), with the
-- two touch buttons (all), and the buttons alone (share), in % of the content area.
local function measure(f: Frame, w: number, h: number, phone: boolean)
	local cw, ch = math.ceil(w / 2), math.ceil(h / 2)
	local grid, cgrid = buffer.create(cw * ch), buffer.create(cw * ch)
	local origin = f.AbsolutePosition
	local touch, thumb, ctl, hudRects = {}, {}, {}, {}
	for _, d in f:GetDescendants() do
		if not d:IsA("GuiObject") or OVERSCAN[d.Name] then continue end
		local shown, inScroll = shownIn(d, f)
		if not shown or inScroll then continue end
		local control = isControl(d)
		local p, s = drawnRect(d, origin)
		if p and s then
			local g = if control then cgrid else grid
			local i0 = math.max(0, math.ceil((p.X - 1) / 2))
			local i1 = math.min(cw - 1, math.ceil((p.X + s.X - 1) / 2) - 1)
			local j0 = math.max(0, math.ceil((p.Y - 1) / 2))
			local j1 = math.min(ch - 1, math.ceil((p.Y + s.Y - 1) / 2) - 1)
			for j = j0, j1 do
				for i = i0, i1 do
					buffer.writeu8(g, j * cw + i, 1)
				end
			end
			if not control then
				table.insert(hudRects, { x = p.X, y = p.Y, w = s.X, h = s.Y, path = shortPath(d, f) })
			end
		end
		local bp, bs = d.AbsolutePosition - origin, d.AbsoluteSize
		if control and d:IsA("GuiButton") then
			ctl[d.Name] = { x = bp.X, y = bp.Y, w = bs.X, h = bs.Y }
		end
		if phone and not control then
			local isButton = d:IsA("GuiButton")
			local zp, zs = p or bp, s or bs
			if (p or isButton) and zp.X + zs.X > w - ZONE + EDGE and zp.Y + zs.Y > h - ZONE + EDGE then
				table.insert(touch, shortPath(d, f))
			end
			if isButton and not thumbAllowed(d) and bp.X < 0.4 * w - EDGE and bp.Y + bs.Y > h / 3 + EDGE then
				table.insert(thumb, shortPath(d, f))
			end
		end
	end
	local hud, all, own, centre = 0, 0, 0, 0
	local cx0, cx1, cy0, cy1 = 0.28 * w, 0.72 * w, 0.20 * h, 0.66 * h
	for j = 0, ch - 1 do
		local y = 2 * j + 1
		for i = 0, cw - 1 do
			local a = buffer.readu8(grid, j * cw + i) == 1
			local b = buffer.readu8(cgrid, j * cw + i) == 1
			if a then hud += 1 end
			if b then own += 1 end
			if a or b then
				all += 1
				local x = 2 * i + 1
				if x >= cx0 and x < cx1 and y >= cy0 and y < cy1 then
					centre += 1
				end
			end
		end
	end
	local issues = {}
	local minCtl, minHud = math.huge, math.huge
	if phone then
		for name, r in engineRects(w, h) do
			ctl[name] = r
		end
		local names = {}
		for name in ctl do
			table.insert(names, name)
		end
		table.sort(names)
		for i, a in names do
			local ra = ctl[a]
			if ra.w < CONTROLS.MinSide - 0.5 or ra.h < CONTROLS.MinSide - 0.5 then
				table.insert(issues, string.format("%s %dx%d <%d", a, ra.w, ra.h, CONTROLS.MinSide))
			end
			if ra.x < -0.5 or ra.y < -0.5 or ra.x + ra.w > w + 0.5 or ra.y + ra.h > h + 0.5 then
				table.insert(issues, a .. " outside")
			end
			for k = i + 1, #names do
				local g = gapOf(ra, ctl[names[k]])
				minCtl = math.min(minCtl, g)
				if g < CONTROLS.MinGap then
					table.insert(issues, string.format("%s~%s gap %.0f", a, names[k], g))
				end
			end
			for _, hr in hudRects do
				local g = gapOf(ra, hr)
				minHud = math.min(minHud, g)
				if g < CONTROLS.MinHudGap then
					table.insert(issues, string.format("%s~%s gap %.0f", a, hr.path, g))
				end
			end
		end
	end
	return {
		hud = hud / (cw * ch) * 100, all = all / (cw * ch) * 100, share = own / (cw * ch) * 100,
		centre = centre * 4, touch = touch, thumb = thumb, issues = issues, minCtlGap = minCtl, minHudGap = minHud,
	}
end

-- The states the budget names. Each gets the gui as the client shows it then.
local STATES = {
	HubRest = { gui = "HubHud", prep = function(_f: Frame) end },
	HubTray = { gui = "HubHud", prep = function(f: Frame)
		for _, name in { "LeftGrid", "AudioToggles" } do
			local part = f:FindFirstChild(name)
			if part and f:GetAttribute("PhoneLayout") == true then part.Visible = true end
		end
	end },
	MatchRest = { gui = "MatchHud", prep = function(f: Frame)
		for _, line in f.KillFeed:GetChildren() do
			if line:IsA("TextLabel") then line.Text = ""; line.Visible = false end
		end
	end },
	MatchFeed = { gui = "MatchHud", prep = function(f: Frame)
		for _, line in f.KillFeed:GetChildren() do
			if line:IsA("TextLabel") then
				local n = tonumber(string.match(line.Name, "^Line(%d+)$")) or 99
				line.Text = if n <= 2 then FEED_SAMPLE else ""
				line.Visible = n <= 2
			end
		end
	end },
}

-- One line per size. Phone sizes in PHONES are judged; INFO_PHONES and the desk run are reported only.
function P.crowd(state: string): string
	local row = STATES[state]
	local src = game:GetService("StarterGui"):FindFirstChild(row.gui)
	assert(src, "missing " .. row.gui)
	local host = newHost()
	local out = {}
	local sizes = table.clone(PHONES)
	table.move(INFO_PHONES, 1, #INFO_PHONES, #sizes + 1, sizes)
	table.insert(sizes, DESK)
	for _, size in sizes do
		local judged = table.find(PHONES, size) ~= nil
		local phone = size ~= DESK
		local f = stage(host, src, size[1], size[2], size[3], phone)
		row.prep(f)
		local m = measure(f, size[2], size[3], phone)
		local budget = BUDGET[state]
		local match = row.gui == "MatchHud"
		local verdict = if phone then "info" else "reported"
		if judged then
			local fails = {}
			if budget and m.hud > budget then table.insert(fails, "hudcover") end
			if budget and match and m.all > budget + WITH_BUTTONS then table.insert(fails, "allcover") end
			if match and m.share > CONTROLS.MaxShare then table.insert(fails, "share") end
			if state ~= "HubTray" and m.centre > 0 then table.insert(fails, "centre") end
			if state ~= "HubTray" and #m.touch > 0 then table.insert(fails, "touch") end
			if state ~= "HubTray" and #m.thumb > 0 then table.insert(fails, "thumb") end
			if #m.issues > 0 then table.insert(fails, "controls") end
			verdict = if #fails == 0 then "PASS" else "FAIL " .. table.concat(fails, "+")
		end
		table.insert(out, string.format(
			"%s %s %dx%d: hud %.2f%%%s, with buttons %.2f%%%s, buttons %.2f%%%s, centre %d px, touch %d%s, thumb %d%s, controls %d%s, min gap %s/%s -> %s",
			state, row.gui, size[2], size[3], m.hud, if phone and budget then string.format(" (<=%d)", budget) else "",
			m.all, if phone and match and budget then string.format(" (<=%d)", budget + WITH_BUTTONS) else "",
			m.share, if phone and match then string.format(" (<=%d)", CONTROLS.MaxShare) else "",
			m.centre, #m.touch, if #m.touch > 0 then " [" .. table.concat(m.touch, ", ") .. "]" else "",
			#m.thumb, if #m.thumb > 0 then " [" .. table.concat(m.thumb, ", ") .. "]" else "",
			#m.issues, if #m.issues > 0 then " [" .. table.concat(m.issues, "; ") .. "]" else "",
			if m.minCtlGap == math.huge then "-" else string.format("%.0f", m.minCtlGap),
			if m.minHudGap == math.huge then "-" else string.format("%.0f", m.minHudGap), verdict))
		f:Destroy()
	end
	host:Destroy()
	return table.concat(out, "\n")
end

-- TrainingHud (Controllers.TrainingPanel) on a phone: OpenButton and DpsMeter sit on Theme.Phone.TrainingHud's floor
-- rows and follow MatchHud's InfoPanel live (place(): the button PhoneButtonGap right of the Lobby button, the meter
-- PhoneMeterGap under the panel, rects rounded up to whole px, relative to the screen). The panel is built in code for
-- one player, so Edit cannot stage it; this stages MatchHud with its phone rows (the real InfoPanel and LobbyButton at
-- this content size), computes the places place() computes, and checks the clearances: the button >= 8 px from Lobby
-- and the meter >= 4 px from the InfoPanel, neither touching any drawn MatchHud box. The sizes are Config.Training.Panel
-- ButtonSize and Theme.Phone.TrainingHud's DpsMeter row. Keep in step with followInfoPanel there.
function P.training(label: string, w: number, h: number, state: string?, judged: boolean?): string
	local row = STATES[state or "MatchRest"]
	local src = game:GetService("StarterGui"):FindFirstChild("MatchHud")
	assert(src, "missing MatchHud")
	local host = newHost()
	local f = stage(host, src, label, w, h, true)
	row.prep(f)
	local origin = f.AbsolutePosition
	local panel = f:FindFirstChild("InfoPanel")
	local lobby = if panel then panel:FindFirstChild("LobbyButton") else nil
	assert(panel and lobby, "InfoPanel or LobbyButton missing")
	local PANEL = Config.Training.Panel
	local rows = Theme.Phone.TrainingHud
	local function rect(d: GuiObject)
		local p, s = d.AbsolutePosition - origin, d.AbsoluteSize
		return { x = p.X, y = p.Y, w = s.X, h = s.Y }
	end
	local pr, lr = rect(panel :: GuiObject), rect(lobby :: GuiObject)
	local openFloor, meterFloor = rows.OpenButton.Position, rows.DpsMeter.Position
	local openX = math.max(openFloor.X.Offset, math.ceil(lr.x + lr.w) + PANEL.PhoneButtonGap)
	local meterY = math.max(meterFloor.Y.Offset, math.ceil(pr.y + pr.h) + PANEL.PhoneMeterGap)
	local open = { x = openX, y = openFloor.Y.Offset, w = PANEL.ButtonSize.X.Offset, h = PANEL.ButtonSize.Y.Offset }
	local meter = {
		x = meterFloor.X.Offset, y = meterY, w = rows.DpsMeter.Size.X.Offset, h = rows.DpsMeter.Size.Y.Offset,
	}
	local fails = {}
	local openGap, meterGap = gapOf(open, lr), gapOf(meter, pr)
	if openGap < TRAIN.OpenClear then table.insert(fails, string.format("open~Lobby %.0f<%d", openGap, TRAIN.OpenClear)) end
	if meterGap < TRAIN.MeterClear then table.insert(fails, string.format("meter~InfoPanel %.0f<%d", meterGap, TRAIN.MeterClear)) end
	for _, d in f:GetDescendants() do
		if d:IsA("GuiObject") and not OVERSCAN[d.Name] and not isControl(d) then
			local shown, inScroll = shownIn(d, f)
			local p, s = drawnRect(d, origin)
			if shown and not inScroll and p and s then
				local r = { x = p.X, y = p.Y, w = s.X, h = s.Y }
				for name, tr in { OpenButton = open, DpsMeter = meter } do
					if gapOf(tr, r) < 0 then table.insert(fails, string.format("%s on %s", name, shortPath(d, f))) end
				end
			end
		end
	end
	for name, tr in { OpenButton = open, DpsMeter = meter } do
		if tr.x < -0.5 or tr.y < -0.5 or tr.x + tr.w > w + 0.5 or tr.y + tr.h > h + 0.5 then
			table.insert(fails, name .. " outside")
		end
	end
	local verdict = if judged == false then "info" elseif #fails == 0 then "PASS" else "FAIL " .. table.concat(fails, "; ")
	local line = string.format("TrainingHud %s %dx%d: panel %.0fx%.0f, Open %.0f..%.0f x %.0f..%.0f (Lobby gap %.0f, need %d), Meter %.0f..%.0f x %.0f..%.0f (InfoPanel gap %.0f, need %d) -> %s",
		state or "MatchRest", w, h, pr.w, pr.h, open.x, open.x + open.w, open.y, open.y + open.h, openGap, TRAIN.OpenClear,
		meter.x, meter.x + meter.w, meter.y, meter.y + meter.h, meterGap, TRAIN.MeterClear, verdict)
	if #fails > 0 and judged == false then
		line ..= " [" .. table.concat(fails, "; ") .. "]"
	end
	host:Destroy()
	return line
end

-- PH-2b (R11, C1): whether a shown text has room in its box at its smallest size. The box is the label's AbsoluteSize less
-- its UIPadding; the size is its UITextSizeConstraint's MinTextSize when TextScaled (it must be TEXT_FLOOR or more), else
-- its TextSize; the need is TextService:GetTextSize at that size in the label's Enum font (a Font struct throws in the
-- Edit sandbox). A box under two lines tall, or a label that never wraps, must hold the text on one line (and be wider
-- than 0); a taller wrapping box must hold every word on a line and the wrapped text in its height. nil: it fits.
local TEXT_FLOOR = 14 -- px: the smallest text the game draws
local function textFault(label: Instance, path: string, slack: number): string?
	if not (label:IsA("TextLabel") or label:IsA("TextButton")) then
		return nil
	end
	local text = if label.RichText then label.ContentText else label.Text
	if text == "" then
		return nil
	end
	local size = label.AbsoluteSize
	local bx, by = size.X, size.Y
	local pad = label:FindFirstChildOfClass("UIPadding")
	if pad then
		bx -= pad.PaddingLeft.Scale * size.X + pad.PaddingLeft.Offset + pad.PaddingRight.Scale * size.X + pad.PaddingRight.Offset
		by -= pad.PaddingTop.Scale * size.Y + pad.PaddingTop.Offset + pad.PaddingBottom.Scale * size.Y + pad.PaddingBottom.Offset
	end
	local floor = label.TextSize
	if label.TextScaled then
		local constraint = label:FindFirstChildOfClass("UITextSizeConstraint")
		floor = if constraint then constraint.MinTextSize else 0
	end
	if floor < TEXT_FLOOR then
		return string.format("%s '%s' may draw at %d px (< %d)", path, text, floor, TEXT_FLOOR)
	end
	local font = if label.Font ~= Enum.Font.Unknown then label.Font else Enum.Font.FredokaOne
	local TS = game:GetService("TextService")
	local need = TS:GetTextSize(text, floor, font, Vector2.new(1e4, 1e4))
	if not (label.TextWrapped or label.TextScaled) or by < 2 * need.Y then
		if bx > 0 and bx >= need.X - slack and by >= need.Y - slack then
			return nil
		end
		return string.format("%s '%s' needs %.0fx%.0f at %d px in a %.0fx%.0f box", path, text, need.X, need.Y, floor, bx, by)
	end
	for word in string.gmatch(text, "%S+") do
		local wide = TS:GetTextSize(word, floor, font, Vector2.new(1e4, 1e4)).X
		if wide > bx + slack then
			return string.format("%s '%s': '%s' needs %.0f px at %d px in a %.0f px box", path, text, word, wide, floor, bx)
		end
	end
	local high = TS:GetTextSize(text, floor, font, Vector2.new(math.max(bx, 1), 1e4)).Y
	if high > by + slack then
		return string.format("%s '%s' wraps %.0f px tall at %d px in a %.0fx%.0f box", path, text, high, floor, bx, by)
	end
	return nil
end

-- PH-2b C1 (experience-designer-ph2b-look.md, CRATES ODDS): HubPanels' CratesPanel is cloned into fixed content frames at
-- 772x332, 844x332 and 810x353 (judged) and 667x317 (reported) with Theme.Phone.CratesPanel applied through the kit's
-- UIKit.ApplyPhoneRows (MetaUI.setKitPhone's call), and every card's Chance text as MetaUI writes it ("not in this chest"
-- for a rarity the chest lacks). Every OddsTable Row_* Rarity and Chance must hold its text at 14 px (textFault, no width
-- slack: the saved box at 772 is 66.0 px for 67 px of "Uncommon", so a 1 px slack would pass the control), and a
-- row's Rarity must end at most 1 px past its Chance's start. A desk frame takes the rows and gives them back
-- (UIKit.RestorePhoneRows, MetaUI's desktop call): every Rarity and Chance must be at its saved Position and Size again.
-- Control: the 772 frame without the rows must report Row_Uncommon.Rarity ("Uncommon" 67 px in a 66 px box).
local function crates(): string
	local hub = game:GetService("StarterGui"):FindFirstChild("HubPanels")
	local source = hub and hub:FindFirstChild("CratesPanel")
	if not source then
		return "crates (C1): FAIL, no HubPanels.CratesPanel"
	end
	local META = Config.Meta
	local rows = phoneRows("CratesPanel")
	local SLACK = 1 -- px of float slack on an edge (a Rarity's end against its Chance's start)
	local FIT_SLACK = 0 -- px: a text's width is judged with none (at 772 the saved Rarity box is 66.0 for 67 px)
	local SIZES = { { "Phone772", 772, 332, true }, { "Phone844", 844, 332, true }, { "PhoneAiden", 810, 353, true },
		{ "Phone667", 667, 317, false } }
	local CONTROL_FAULT = ".Row_Uncommon.Rarity" -- the control's expected fault: 67 px of text in a 66 px box at 772
	local host = newHost()
	local issues, info = {}, {}
	local function stageCrates(label: string, w: number, h: number, withRows: boolean): (Frame, Instance)
		local f = Instance.new("Frame")
		f.Name = label
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundTransparency = 1
		local panel = source:Clone()
		if panel:IsA("GuiObject") then
			panel.Visible = true
		end
		panel.Parent = f
		for _, crateId in META.Crates.Order do -- MetaUI's renderers.CratesPanel Chance text
			local crate = META.Crates.Rows[crateId]
			local card = panel:FindFirstChild("CrateCard_" .. crateId, true)
			local odds = card and card:FindFirstChild("OddsTable")
			if crate and odds then
				local total = 0
				for _, weight in crate.Odds do
					total += weight
				end
				for _, rarity in META.RarityOrder do
					local row = odds:FindFirstChild("Row_" .. rarity)
					local cell = row and row:FindFirstChild("Chance")
					if cell and cell:IsA("TextLabel") then
						local chance = crate.Odds[rarity]
						local pct = if chance then chance / total * 100 else 0
						cell.Text = if chance
							then (if pct == math.floor(pct) then string.format("%d%%", pct) else string.format("%.1f%%", pct))
							else "not in this chest"
					end
				end
			end
		end
		if withRows and rows then
			UIKit.ApplyPhoneRows(panel, rows)
		end
		f.Parent = host
		return f, panel
	end
	-- Every card's odds rows: the faults, and the least room left (box less need, px) for a Rarity and a Chance.
	local function oddsFaults(panel: Instance, where: string): ({ string }, { [string]: any })
		local faults: { string } = {}
		local least = { Rarity = math.huge, RarityText = "", Chance = math.huge, ChanceText = "", RarityBox = -1, ChanceBox = -1 }
		local TS = game:GetService("TextService")
		for _, crateId in META.Crates.Order do
			local card = panel:FindFirstChild("CrateCard_" .. crateId, true)
			local odds = card and card:FindFirstChild("OddsTable")
			if not odds then
				table.insert(faults, string.format("%s no CrateCard_%s.OddsTable", where, crateId))
				continue
			end
			for _, rarity in META.RarityOrder do
				local row = odds:FindFirstChild("Row_" .. rarity)
				local name, chance = row and row:FindFirstChild("Rarity"), row and row:FindFirstChild("Chance")
				if not name or not chance or not name:IsA("GuiObject") or not chance:IsA("GuiObject") then
					table.insert(faults, string.format("%s no CrateCard_%s.OddsTable.Row_%s Rarity and Chance", where, crateId, rarity))
					continue
				end
				local path = string.format("CrateCard_%s.Row_%s", crateId, rarity)
				for key, label in { Rarity = name, Chance = chance } do
					local fault = textFault(label, where .. " " .. path .. "." .. key, FIT_SLACK)
					if fault then
						table.insert(faults, fault)
					end
					if label:IsA("TextLabel") and label.Text ~= "" then
						local font = if label.Font ~= Enum.Font.Unknown then label.Font else Enum.Font.FredokaOne
						local need = TS:GetTextSize(label.Text, TEXT_FLOOR, font, Vector2.new(1e4, 1e4)).X
						local roomLeft = label.AbsoluteSize.X - need
						if roomLeft < least[key] then
							least[key], least[key .. "Text"], least[key .. "Box"] = roomLeft, label.Text, label.AbsoluteSize.X
						end
					end
				end
				local overlap = name.AbsolutePosition.X + name.AbsoluteSize.X - chance.AbsolutePosition.X
				if overlap > SLACK then
					table.insert(faults, string.format("%s %s.Rarity ends %.1f px past its Chance's start", where, path, overlap))
				end
			end
		end
		return faults, least
	end
	local lines = {}
	for _, size in SIZES do
		local label, w, h, judged = size[1], size[2], size[3], size[4]
		local f, panel = stageCrates(label, w, h, true)
		local faults, least = oddsFaults(panel, label)
		for _, text in faults do
			table.insert(if judged then issues else info, text)
		end
		table.insert(lines, string.format("  %s%s: Rarity box %.1f px (least room %.1f, '%s'), Chance box %.1f px (least room %.1f, '%s'), faults %d",
			label, if judged then "" else " (reported)", least.RarityBox, least.Rarity, least.RarityText, least.ChanceBox, least.Chance,
			least.ChanceText, #faults))
		f:Destroy()
	end
	-- The desk takes the rows and gives them back: every Rarity and Chance at its saved place again.
	local deskBack, deskChecked = true, 0
	do
		local f, panel = stageCrates(DESK[1], DESK[2], DESK[3], true)
		UIKit.RestorePhoneRows(panel)
		for _, crateId in META.Crates.Order do
			local card, saved = panel:FindFirstChild("CrateCard_" .. crateId, true), source:FindFirstChild("CrateCard_" .. crateId, true)
			for _, rarity in META.RarityOrder do
				for _, key in { "Rarity", "Chance" } do
					local path = "OddsTable.Row_" .. rarity .. "." .. key
					local a, b = card, saved
					for step in string.gmatch(path, "[^%.]+") do
						a = a and a:FindFirstChild(step)
						b = b and b:FindFirstChild(step)
					end
					if a and b and a:IsA("GuiObject") and b:IsA("GuiObject") then
						deskChecked += 1
						if a.Position ~= b.Position or a.Size ~= b.Size then
							deskBack = false
							table.insert(issues, string.format("Desk CrateCard_%s.%s at %s %s, not its saved %s %s", crateId, path,
								tostring(a.Position), tostring(a.Size), tostring(b.Position), tostring(b.Size)))
						end
					end
				end
			end
		end
		f:Destroy()
	end
	-- The control: no rows at 772.
	local controlFirst = ""
	do
		local f, panel = stageCrates("Control772", 772, 332, false)
		local controlFaults = oddsFaults(panel, "Control772")
		for _, text in controlFaults do
			if controlFirst == "" and string.find(text, CONTROL_FAULT, 1, true) then
				controlFirst = text
			end
		end
		f:Destroy()
	end
	host:Destroy()
	local controlFlagged = controlFirst ~= ""
	local pass = rows ~= nil and #issues == 0 and deskChecked > 0
	local head = string.format("crates (C1, Theme.Phone.CratesPanel via UIKit.ApplyPhoneRows%s): %s; control (no rows at Phone772) %s%s; desk gives the saved places back: %s (%d boxes)",
		if rows then "" else ": NO ROWS", if pass then "PASS" else "FAIL", if controlFlagged then "flagged: " else "NOT FLAGGED",
		controlFirst, if deskBack then "yes" else "NO", deskChecked)
	table.insert(lines, 1, head)
	if #issues > 0 then
		table.insert(lines, "  issues: " .. table.concat(issues, "\n  "))
	end
	if #info > 0 then
		table.insert(lines, "  info (not judged): " .. table.concat(info, "\n  "))
	end
	return table.concat(lines, "\n")
end

local out = {}
table.insert(out, if rowsReady then "phone rows: Theme.Phone via UIKit.ApplyPhoneRows"
	else "phone rows: none yet (UIKit.ApplyPhoneRows or Theme.Phone missing): phone runs measure the saved layout")
table.insert(out, P.check("HubHud"))
table.insert(out, "HubHud tray open: " .. P.check("HubHud", { "LeftGrid", "AudioToggles" }, {}))
for _, panel in { "ModePicker", "ClassesPanel", "UpgradesPanel", "LockerPanel", "ShopPanel", "CratesPanel", "IndexPanel" } do
	table.insert(out, panel .. ": " .. P.check("HubPanels", { panel, "Scrim" }, { [panel] = true, Scrim = true }))
end
table.insert(out, "ShopPanel, every row shown: " .. P.check("HubPanels",
	{ "ShopPanel", "Scrim", "StarterPackRow", "PassesTitle", "PassRow", "PassCard_VIP", "PassCard_Gold2x" },
	{ ShopPanel = true, Scrim = true }))
table.insert(out, P.check("HubPanels", { "CratesPanel", "BlockedNote" }, { CratesPanel = true }))
table.insert(out, crates()) -- PH-2b C1: the odds columns on a phone
for _, m in { { "CrateReveal", "Item", "Refund", "Rainbow", "Rays", "ItemGlow" }, { "LevelUp" }, { "RewardToast", "BonusLine" }, { "QueueFound" }, { "Notice" }, { "Countdown" }, { "Victory" }, { "Defeated" } } do
	table.insert(out, m[1] .. ": " .. P.check("Moments", m, { CrateReveal = true }))
end
table.insert(out, P.check("MatchHud", { "Gain" }, {}))

-- ItemShop is saved empty: fill it with the longest real rows for the check, then empty it again.
local itemShop = game:GetService("StarterGui"):FindFirstChild("ItemShop")
assert(itemShop, "run ui/25-item-shop.luau first")
local panel, templates = itemShop.Panel, itemShop.Templates
local samples = {}
for order, category in { "Blocks", "Melee", "Armor", "Tools", "Utility" } do
	local tab = templates.TabTemplate:Clone()
	tab.Label.Text = category
	tab.LayoutOrder = order
	tab.Visible = true
	tab.Parent = panel.Tabs
	table.insert(samples, tab)
end
for order = 1, 12 do
	local cell = templates.ItemCell:Clone()
	cell.ItemName.Text = "Chainmail Armor"
	cell.Amount.Text = "x16"
	cell.Amount.Visible = true
	cell.CostButton.Label.Text = "100"
	cell.LayoutOrder = order
	cell.Visible = true
	cell.Parent = panel.Grid
	table.insert(samples, cell)
end
table.insert(out, P.check("ItemShop", { "Panel" }, {}))
for _, sample in samples do
	sample:Destroy()
end

table.insert(out, "CROWDING")
for _, state in { "HubRest", "HubTray", "MatchRest", "MatchFeed" } do
	table.insert(out, P.crowd(state))
end
table.insert(out, "TRAINING HUD (computed places, see P.training)")
for _, state in { "MatchRest", "MatchFeed" } do
	for _, size in { { "Phone772", 772, 332 }, { "Phone844", 844, 332 }, { "Phone814x372", 814, 372 }, { "Phone932x442", 932, 442 } } do
		table.insert(out, P.training(size[1], size[2], size[3], state))
	end
	table.insert(out, P.training("Phone667", 667, 317, state, false))
end
-- ─── The dressing room (Release 2, 2a: architecture-wardrobe.md, Checks, the ui/99 room() block) ──────────────────────
-- LockerPanel is cloned into fixed 772x332 and 844x332 content frames and laid out by WardrobeLayout.Enter/Apply (the
-- client's own code, on the kit copy) as the phone sheet, Collapsed then Expanded, with sample run-time text and cards.
-- It checks, at each size:
--  * collapsed cover (what is drawn at rest: the 4 s TurnHint is hidden then) <= 40% of the content area, and the free
--    stage above the sheet >= 55% of the content height;
--  * each chip's shot (WardrobeRules.SolveShot, DevSale on, the phone's real viewport) fits its free rect, all 8 corners
--    inside less the row's Margin, and the collapsed Frame shot's board rows are >= MinRowPx;
--  * nothing outside the content area (outside ScrollingFrames), the TurnHint shown, collapsed and expanded;
--  * the MainButton's centre in the jump zone (x > W-180, y > H-180), allowed here because the room turns touch off;
--  * every shown button >= 44x44, every shown text box >= 14 px tall with TextSize >= 14 (or scaled);
--  * WardrobeOffer at the expanded footprint (W x SheetExpanded, on the bottom edge) with Gem and Robux 196x56 whose
--    centres sit in the jump corner;
--  * the offer's Chips (K2, Theme.Wardrobe.Layout's WardrobeOffer.Chips rows), all four shown on the Collapsed sheet: every
--    Chip inside the sheet and none intersecting PriceRow, GemButton, RobuxButton or AltLink. The Expanded sheet's Chips
--    are measured the same way and reported (info).
-- Control: the collapsed frame with the sheet set 200 px tall must fail both the cover and the free-stage line.
-- Chip control: the same Collapsed offer with every WardrobeOffer.Chips row undone (each property back to the saved
-- LockerPanel's value, which is the layout without those rows) must show chip faults at both phone sizes.
-- OfferLine (Class Kits A5 item A): every Kit that adds a class gets its sheet line, Copy.HonestUnlock filled with the
-- class Name from MetaConfig ("Same stats as earning the Forager"), written into WardrobeOffer.OfferLine at Phone772 and
-- Phone844 (the Collapsed sheet), Desk (Side) and the Side minimum (Side on a 1000x700 content, so the sheet sits at its
-- UISizeConstraint MinSize, 380 px, and the OfferLine at 256 px). Each must stay on one line, measured through the
-- label: TextFits, TextBounds.X <= AbsoluteSize.X, text >= Theme.Text.MinSize in a box as tall. The widest is reported.
-- OfferLine control: the retired K2 sentence for the widest line's class ("Unlocks the Forager if you don't have it,
-- same stats as earning it.") in the same Side-minimum box must not fit. The room's controlFailed needs all three.
-- The verdict is saved as JSON on ServerStorage.VoxelTest's WardrobeUi99 attribute: C133 Phone reads it in play ("ui/99's
-- room block passes, evidence copied from its last Edit run"). The existing runs above are unchanged: they force only
-- the names in their show lists visible, so the room containers stay hidden there.
-- PH-2 (experience-designer-ph2-locker-board.md, spec section 11). The runs above are the sheet's, kept as the rollback's
-- budgets (cover <= 40%, free stage >= 55%). With Theme.Wardrobe.Layout.PhoneMode "PhoneSide" the side column is laid out
-- at 772x332 and 844x332 (the camera on the phone's 844x390 viewport) and judged, each check with a control that must fail:
--  R1 bottom-heavy: drawn raster cells at y >= 0.6H are <= 50% of all drawn cells (at rest, the match switch shown and
--     hidden). Control: the sheet's Collapsed and Expanded frames above, both over 50%;
--  R2 stage height: the PhoneSide free rect's height >= 75% of the content's. Control: the Collapsed sheet's;
--  R3 you are big: the clone's projected height, feet (0,1,0) to head top (0,7.15,0), >= 150 px in the Skin (Full) and
--     Cape (Back) shots. Control: the same shots on the Collapsed sheet's rect;
--  R4 shots fit: every shown chip's shot (through WardrobeRules.ShotRow) fits, all 8 corners inside less its Margin, and
--     the Frame rows >= MinRowPx. Control: the Aura's Wide row without its PhoneSide fields on the same rect;
--  R5 cards read: the CardGrid's cell is the PC card's width (Templates.WardrobeCard, 189) or more, so no more cosmetic
--     names are wider than the card's name box (its Scale share of the cell) at 14 px than at the PC card. Control: the
--     Collapsed sheet's cell;
--  R6 no header pieces: WardrobeList.Header, HeaderFill and HeaderLine are not drawn on any phone layout (the sheet's
--     Collapsed and Expanded frames are judged too). Control: the PhoneSide frame with the HeaderFill and HeaderLine rows
--     undone, both drawn;
--  R7 Close: inside the content, top >= 4, right edge within 24 px of the content's, >= 44x44, >= 8 px from every other
--     shown button, on the list and on the offer. Control: Close moved up into the top band (y -20);
--  R8 thumb corner: MainButton's centre, and the offer's Gem and Robux centres, in the jump corner (x > W-180, y > H-180);
--  R9 sizes: buttons >= 44x44, text >= 14 px, nothing outside the content (as the sheet's runs judge them);
--  R10 offer: WardrobeOffer's footprint is WardrobeList's (within 1 px), its Chips inside and clear of the price row,
--     Gem and Robux 196x56. R8, R9 and R10 keep today's controls (the 200 px sheet, the retired OfferLine, the chip control).
-- The side column's total cover is reported, never judged. With PhoneMode "Sheet" (the rollback) the room's verdict is
-- today's, plus R6 on the sheet; the side column's fields are then the sheet's, reported only.
-- PH-2b (experience-designer-ph2b-look.md, UI/99 CHECKS). The side column's frames are laid out as the room renders them:
-- WardrobeLayout.Apply, then Layout.Choose on the group's tab (the R1-R10 frame on the default group's). Beside the two
-- 332 sizes, PhoneAiden 810x353, Phone844Tall 844x372 and Phone932Tall 932x372 are judged on R11-R13 with R2-R4 reported,
-- and Phone667 667x317 is reported only. Each group's frame takes worst-case words: the widest cosmetic Name, the widest
-- Line, Main and Secondary labels Rules.ActionCase gives over every row (owned or not, trying on or not, on you or not,
-- paid random allowed or not, with and without the offer hook and as the Shop's featured offer), every ChipLabels value
-- on that group's chips, the widest "In a match as <class>" on the match switch (Look group only, as the room shows it),
-- and "Wear all (12)" in the shown tray.
--  R11 words fit: every shown text under WardrobeList and StageControls (and under WardrobeOffer on the R10 offer run)
--     holds its text at its smallest size (textFault). Control: Phone772 with the tab and tab Label rows undone and the
--     strip at v752's 144 px (today's live tabs) must report all three tab Labels (a -2 px box against 28 / 34 / 43);
--  R12 column fill: MainButton ends 6 (+-1) px above the column's bottom, the card grid ends where the action bar starts
--     (+-1), the grid's inner height is >= 56 (rows in view reported); at 332 the grid and bar are v752's rects ((4,100)
--     392x126, (8,226) 384x92). Control: v752's fixed grid and bar rows at Phone844Tall (46 px under the buttons);
--  R13 tabs: the group's tab is 104x44 with its Label shown and fitting, the other two 44x44 with their Labels hidden,
--     the strip and its tabs span column x 8..212, and the shown tray is >= 8 px from the strip and from Close.
--     Control: Phone772 laid out without Choose (rows only) must report "no named tab".
-- The verdict's phone[size] gains labelFaults, tabsChosen (each group's chosen tab width), underButtons and gridRows, and
-- control.side gains words, columnFill and tabs (controlFailed needs them). A Theme with Layout.Chosen and a WardrobeLayout
-- copy without Choose is an issue (write the code before Theme).
local function room(): string
	local SG = game:GetService("StarterGui")
	local hub = SG:FindFirstChild("HubPanels")
	local source = hub and hub:FindFirstChild("LockerPanel")
	local templateFolder = hub and hub:FindFirstChild("Templates")
	local template = templateFolder and templateFolder:FindFirstChild("WardrobeCard")
	if not source or not source:FindFirstChild("WardrobeList") or not template then
		return "room: no room GUI under HubPanels (run ui/33)"
	end
	local Layout = require(layoutCopy)
	local Rules = require(sharedCopy.WardrobeRules)
	local ROOM = require(sharedCopy.Theme).Wardrobe
	local META = Config.Meta
	local COPY = META.Wardrobe.Copy
	local L = ROOM.Layout
	local COVER_MAX, FREE_MIN = 40, 55 -- %, the contract's collapsed budget
	local CONTROL_SHEET = 200 -- px: the control's collapsed sheet
	local PRICE_SIZE = Vector2.new(196, 56)
	local OFFER_CHIPS = 4 -- WardrobeOffer.Chips.Chip1..Chip4
	local CHIP_ROWS = "WardrobeOffer.Chips" -- the Layout rows the chip control undoes (this path and under it)
	local CHIP_CLEAR = { "PriceRow", "PriceRow.GemButton", "PriceRow.RobuxButton", "PriceRow.AltLink" }
	local RASTER = 2 -- px cells for the cover
	local SLACK = 1 -- px of float slack on an edge or a size
	local GEOMETRY = { -- the phone's real viewport, for the camera (Shots' fixtures)
		Phone772 = { Viewport = Vector2.new(844, 390), Origin = Vector2.new(36, 58) },
		Phone844 = { Viewport = Vector2.new(844, 390), Origin = Vector2.new(0, 58) },
		-- PH-2b: the taller phones (Aiden's measured 893x412; two more at 430 tall) and the 667 phone (reported)
		PhoneAiden = { Viewport = Vector2.new(893, 412), Origin = Vector2.new(41, 58) },
		Phone844Tall = { Viewport = Vector2.new(844, 430), Origin = Vector2.new(0, 58) },
		Phone932Tall = { Viewport = Vector2.new(932, 430), Origin = Vector2.new(0, 58) },
		Phone667 = { Viewport = Vector2.new(667, 375), Origin = Vector2.new(0, 58) },
	}
	local CORNERS = {
		Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1),
		Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1),
	}
	-- PH-2: the configured phone layout and the R checks' expectations (spec section 11; test values, not tunables).
	local PHONE_MODE = if L.PhoneMode == "PhoneSide" then "PhoneSide" else "Sheet"
	local SIDE_JUDGED = PHONE_MODE == "PhoneSide"
	local BOTTOM_FROM, BOTTOM_MAX = 0.6, 50 -- R1: cells at y >= 0.6 H, % of the drawn cells
	local STAGE_MIN = 75 -- R2: the free rect's height, % of the content's
	local CLONE_MIN = 150 -- R3: px on screen
	local CLONE_FEET, CLONE_TOP = Vector3.new(0, 1, 0), Vector3.new(0, 7.15, 0) -- R3: the clone in stage model space
	local CLONE_SLOTS = { Full = "Skin", Back = "Cape" } -- R3: the chips whose shots are judged
	local NAME_TEXT = 14 -- R5: px, the card name's smallest text size
	local CLOSE_TOP, CLOSE_RIGHT, CLOSE_GAP = 4, 24, 8 -- R7: px
	local CLOSE_CONTROL_Y = -20 -- R7's control: Close's top in the top band
	local HEADER_PIECES = { "WardrobeList.Header", "WardrobeList.HeaderFill", "WardrobeList.HeaderLine" } -- R6
	local HEADER_ROWS = { ["WardrobeList.HeaderFill"] = true, ["WardrobeList.HeaderLine"] = true } -- R6's control
	local ROW_KEYS = { "Side", "Collapsed", "Expanded", "PhoneSide" } -- every Layout row set an element can carry
	local host = newHost()
	local issues: { string } = {}
	local info: { string } = {}
	local seen: { [string]: boolean } = {}
	local runs = {}
	local function issue(text: string)
		if #issues < 20 and not seen[text] then
			seen[text] = true
			table.insert(issues, text)
		end
	end
	local function setText(node: Instance?, text: string)
		if not node then return end
		-- a kit button draws its text on a child Label (its own Text stays empty), as UIKit.SetText targets it
		local child = node:FindFirstChild("Label")
		local label = if child then child elseif node:IsA("TextLabel") or node:IsA("TextButton") then node else nil
		if label and (label:IsA("TextLabel") or label:IsA("TextButton")) then
			label.Text = text
		end
	end
	local function at(root: Instance, path: string): Instance?
		local node: Instance? = root
		for segment in string.gmatch(path, "[^%.]+") do
			node = node and node:FindFirstChild(segment)
		end
		return node
	end
	-- One content frame holding a clone of LockerPanel with the run-time samples the room writes.
	local function build(label: string, w: number, h: number): (Frame, Instance)
		local f = Instance.new("Frame")
		f.Name = label
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundTransparency = 1
		local lockerCopy = source:Clone()
		if lockerCopy:IsA("GuiObject") then
			lockerCopy.Visible = true -- the room shows the panel it lays out
		end
		lockerCopy.Parent = f
		local grid = at(lockerCopy, "WardrobeList.CardGrid")
		for i, sample in { { "Knight Helm", "Legendary", COPY.Wearing }, { "Pumpkin Hat", "Common", "" },
			{ "Beanie", "Common", "" }, { "Crown", "Legendary", "" } } do
			local card = template:Clone()
			card.Name = ROOM.Cards.Prefix .. "Sample" .. i
			card.LayoutOrder = i
			card.Visible = true
			setText(card:FindFirstChild("ItemName"), sample[1])
			setText(card:FindFirstChild("Rarity"), sample[2])
			setText(card:FindFirstChild("State"), sample[3])
			card.Parent = grid
		end
		setText(at(lockerCopy, "WardrobeList.ActionBar.ItemName"), "Knight Helm")
		setText(at(lockerCopy, "WardrobeList.ActionBar.ItemLine"), "Legendary")
		setText(at(lockerCopy, "WardrobeList.ActionBar.MainButton"), COPY.Wear)
		setText(at(lockerCopy, "WardrobeList.TryOnTray.WearAllButton"), COPY.Wear)
		local hint = at(lockerCopy, "StageControls.TurnHint")
		setText(hint, COPY.TurnHint)
		if hint and hint:IsA("GuiObject") then
			hint.Visible = true -- the room shows it for its first seconds
		end
		setText(at(lockerCopy, "WardrobeOffer.OfferName"), "Knight Kit")
		setText(at(lockerCopy, "WardrobeOffer.OfferLine"), "Comes with the Knight Kit")
		f.Parent = host
		Layout.Enter(lockerCopy)
		return f, lockerCopy
	end
	-- Visible up to the frame, and the first ScrollingFrame above it (its clip).
	local function roomShown(d: GuiObject, f: Frame): (boolean, GuiObject?)
		local a: Instance? = d
		local scroller: GuiObject? = nil
		while a and a ~= f do
			if a:IsA("GuiObject") and not a.Visible then
				return false, nil
			end
			if a ~= d and a:IsA("ScrollingFrame") and not scroller then
				scroller = a
			end
			a = a.Parent
		end
		return true, scroller
	end
	local function drawn(d: GuiObject): boolean
		if d.BackgroundTransparency < 1 then
			return true
		end
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 1 then
			return true
		end
		return (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and d.ImageTransparency < 1
	end
	-- Reads one laid-out frame: cover %, issues found, and the rects it needs. PH-2: also the share of the drawn cells
	-- that sit at y >= BOTTOM_FROM * h (R1), as a second result.
	local function measureRoom(f: Frame, w: number, h: number, tag: string, atRest: boolean): (number, number)
		local origin = f.AbsolutePosition
		local cols, rows = math.ceil(w / RASTER), math.ceil(h / RASTER)
		local filled = table.create(cols * rows, false)
		local count = 0
		local bottom = 0
		for _, d in f:GetDescendants() do
			if not d:IsA("GuiObject") then continue end
			local vis, scroller = roomShown(d, f)
			if not vis then continue end
			local p, s = d.AbsolutePosition - origin, d.AbsoluteSize
			local x0, y0, x1, y1 = p.X, p.Y, p.X + s.X, p.Y + s.Y
			if scroller then
				local sp, ss = scroller.AbsolutePosition - origin, scroller.AbsoluteSize
				x0, y0 = math.max(x0, sp.X), math.max(y0, sp.Y)
				x1, y1 = math.min(x1, sp.X + ss.X), math.min(y1, sp.Y + ss.Y)
			end
			local path = string.gsub(d:GetFullName(), "^.-%." .. f.Name .. "%.", "")
			if x1 - x0 < SLACK or y1 - y0 < SLACK then
				continue -- scrolled out of its clip
			end
			if d:IsA("GuiButton") and (s.X < 44 - SLACK / 2 or s.Y < 44 - SLACK / 2) then
				issue(string.format("%s %s target %.0fx%.0f <44: %s", f.Name, tag, s.X, s.Y, path))
			end
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
				if s.Y < 14 - SLACK / 2 or (not d.TextScaled and d.TextSize < 14) then
					issue(string.format("%s %s text %.0f px box, size %.0f: %s", f.Name, tag, s.Y, d.TextSize, path))
				end
			end
			if not scroller and (p.X < -SLACK or p.Y < -SLACK or p.X + s.X > w + SLACK or p.Y + s.Y > h + SLACK) then
				issue(string.format("%s %s outside (%.0f,%.0f %.0fx%.0f): %s", f.Name, tag, p.X, p.Y, s.X, s.Y, path))
			end
			if drawn(d) and not (atRest and d.Name == "TurnHint") then
				for cy = math.max(0, math.floor(y0 / RASTER)), math.min(rows - 1, math.ceil(y1 / RASTER) - 1) do
					for cx = math.max(0, math.floor(x0 / RASTER)), math.min(cols - 1, math.ceil(x1 / RASTER) - 1) do
						local k = cy * cols + cx + 1
						if not filled[k] then
							filled[k] = true
							count += 1
							if cy * RASTER >= BOTTOM_FROM * h then
								bottom += 1
							end
						end
					end
				end
			end
		end
		return count / (cols * rows) * 100, if count > 0 then bottom / count * 100 else 0
	end
	local function rectIn(inst: Instance?, f: Frame): (Vector2?, Vector2?)
		if not inst or not inst:IsA("GuiObject") then return nil, nil end
		return inst.AbsolutePosition - f.AbsolutePosition, inst.AbsoluteSize
	end
	-- A Layout row's instance, as WardrobeLayout resolves it: a segment "@Class" is the first child of that class.
	local function rowTarget(panel: Instance, path: string): Instance?
		local node: Instance? = panel
		for segment in string.gmatch(path, "[^%.]+") do
			if not node then return nil end
			node = if string.sub(segment, 1, 1) == "@" then node:FindFirstChildOfClass(string.sub(segment, 2)) else node:FindFirstChild(segment)
		end
		return node
	end
	-- Shows the offer sheet with both price buttons and the AltLink (the longest case), and all four Chips.
	local function showOffer(lockerCopy: Instance): Instance?
		local offer = at(lockerCopy, "WardrobeOffer")
		if not offer or not offer:IsA("GuiObject") then return nil end
		offer.Visible = true
		for _, name in { "GemButton", "RobuxButton", "AltLink" } do
			local b = at(offer, "PriceRow." .. name)
			if b and b:IsA("GuiObject") then
				b.Visible = true
				setText(b, "Get it")
			end
		end
		for _, path in { "Chips", "Chips.Chip1", "Chips.Chip2", "Chips.Chip3", "Chips.Chip4" } do
			local node = at(offer, path)
			if node and node:IsA("GuiObject") then
				node.Visible = true
			end
		end
		return offer
	end
	-- Every shown Chip inside the sheet and clear of the price row. Returns the faults and the Chips' sheet-relative spans.
	local function chipFaults(offer: Instance, f: Frame, where: string): ({ string }, string)
		local faults: { string } = {}
		local spans: { string } = {}
		local sp, ss = rectIn(offer, f)
		if not sp or not ss then
			return { where .. " no WardrobeOffer" }, ""
		end
		for index = 1, OFFER_CHIPS do
			local cp, cs = rectIn(at(offer, "Chips.Chip" .. index), f)
			if not cp or not cs then
				table.insert(faults, string.format("%s no WardrobeOffer.Chips.Chip%d", where, index))
				continue
			end
			local x0, y0 = cp.X - sp.X, cp.Y - sp.Y
			table.insert(spans, string.format("Chip%d %.0f-%.0f/%.0f-%.0f", index, x0, x0 + cs.X, y0, y0 + cs.Y))
			if x0 < -SLACK or y0 < -SLACK or x0 + cs.X > ss.X + SLACK or y0 + cs.Y > ss.Y + SLACK then
				table.insert(faults, string.format("%s Chip%d (x %.0f-%.0f, y %.0f-%.0f) leaves the %.0fx%.0f sheet", where, index,
					x0, x0 + cs.X, y0, y0 + cs.Y, ss.X, ss.Y))
			end
			for _, name in CHIP_CLEAR do
				local op, os_ = rectIn(at(offer, name), f)
				if op and os_ then
					local ox = math.min(cp.X + cs.X, op.X + os_.X) - math.max(cp.X, op.X)
					local oy = math.min(cp.Y + cs.Y, op.Y + os_.Y) - math.max(cp.Y, op.Y)
					if ox > SLACK and oy > SLACK then
						table.insert(faults, string.format("%s Chip%d intersects %s by %.0fx%.0f px", where, index, name, ox, oy))
					end
				end
			end
		end
		return faults, table.concat(spans, ", ")
	end
	-- A control's undo: every property of the Layout rows whose Path `wanted` picks, on any row set (ROW_KEYS), set back to
	-- the saved LockerPanel's value. Returns a function that puts the laid-out values back. FreeAt is a Position.
	local function undoRows(lockerCopy: Instance, wanted: (path: string) -> boolean): () -> ()
		local done: { { inst: Instance, property: string, value: any } } = {}
		for _, element in L.Elements do
			if wanted(element.Path) then
				local copy, saved = rowTarget(lockerCopy, element.Path), rowTarget(source, element.Path)
				if copy and saved then
					for _, key in ROW_KEYS do
						for name in element[key] or {} do
							if name ~= "Copy" then -- a Copy row names another Theme table, not a property
								local property = if name == "FreeAt" then "Position" else name
								local target: any = copy
								table.insert(done, { inst = copy, property = property, value = target[property] })
								target[property] = (saved :: any)[property]
							end
						end
					end
				end
			end
		end
		return function()
			for index = #done, 1, -1 do
				local row = done[index]
				local target: any = row.inst
				target[row.property] = row.value
			end
		end
	end
	-- The chip control: every WardrobeOffer.Chips row undone.
	local function undoChipRows(lockerCopy: Instance): () -> ()
		return undoRows(lockerCopy, function(path: string): boolean
			return string.sub(path, 1, #CHIP_ROWS) == CHIP_ROWS
		end)
	end
	-- PH-2: a Shots row as the room frames it (WardrobeRules.ShotRow; a WardrobeRules from before PH-2 has none).
	local function shotRowOf(row: any, free: any): any
		return if type(Rules.ShotRow) == "function" then Rules.ShotRow(row, free) else row
	end
	-- How many of a shot's box corners project outside the free rect less the row's Margin.
	local function cornersOutOf(row: any, cf: CFrame, fov: number, viewport: Vector2, free: any, box: any): number
		local margin = row.Margin or 0
		local cornersOut = 0
		for _, sign in CORNERS do
			local q = Rules.Project(cf, fov, viewport, box.Center + box.Size * sign / 2)
			if q.X < free.X + free.W * margin / 2 - 0.001 or q.X > free.X + free.W * (1 - margin / 2) + 0.001
				or q.Y < free.Y + free.H * margin / 2 - 0.001 or q.Y > free.Y + free.H * (1 - margin / 2) + 0.001 then
				cornersOut += 1
			end
		end
		return cornersOut
	end
	-- Every shown chip's shot at one phone size: "Sheet" on Collapsed and Expanded, "PhoneSide" on its one rect.
	local function shots(label: string, w: number, h: number, mode: string?, note: ((string) -> ())?): (number, number)
		local say = note or issue -- PH-2b: the taller phones report their shots (info) instead of judging them
		local g = GEOMETRY[label]
		local view = { Owned = { Cosmetics = {}, Classes = {} }, Equipped = {}, Level = 1 }
		local layoutMode = mode or "Sheet"
		local fails, framePx = 0, -1
		for _, sheet in (if layoutMode == "Sheet" then { "Collapsed", "Expanded" } else { "Collapsed" }) do
			local free = Rules.FreeRect(layoutMode, sheet, g.Viewport, g.Origin, Vector2.new(w, h))
			local tag = if layoutMode == "Sheet" then sheet else layoutMode
			for _, group in META.Wardrobe.Groups do
				for _, slot in group.Chips do
					if Rules.ChipShown(slot, view, { DevSale = true }) then
						local name, shotRow = Rules.ShotFor(slot)
						local row = shotRowOf(shotRow, free)
						local box = Rules.BoxFor(row, free, 0)
						local cf, fov, fits = Rules.SolveShot(row, box, g.Viewport, free, nil)
						local cornersOut = cornersOutOf(row, cf, fov, g.Viewport, free, box)
						if not fits or cornersOut > 0 then
							fails += 1
							say(string.format("%s %s %s(%s) shot: fits %s, %.0f corners out", label, tag, slot, name, tostring(fits), cornersOut))
						end
						if row.MinRowPx and sheet == "Collapsed" then
							framePx = Rules.BoardRowPx(cf, fov, g.Viewport)
							if framePx < row.MinRowPx then
								say(string.format("%s %s board rows %.1f px < %.0f", label, tag, framePx, row.MinRowPx))
							end
						end
					end
				end
			end
		end
		return fails, framePx
	end
	-- R3: the clone's height on screen in a chip's shot on a free rect (0 when a point is behind the camera).
	local function cloneHeight(slot: string, free: any, g: any): number
		local _, shotRow = Rules.ShotFor(slot)
		local row = shotRowOf(shotRow, free)
		local cf, fov = Rules.SolveShot(row, Rules.BoxFor(row, free, 0), g.Viewport, free, nil)
		local feet = Rules.Project(cf, fov, g.Viewport, CLONE_FEET)
		local top = Rules.Project(cf, fov, g.Viewport, CLONE_TOP)
		if feet.X == -math.huge or top.X == -math.huge then
			return 0
		end
		return math.abs(feet.Y - top.Y)
	end
	-- R4's control: the Aura's Wide row as written, without its PhoneSide fields, on the side column's rect. True when
	-- it does not fit (the control failed, as it must).
	local function rawWideFails(free: any, g: any): boolean
		local row = ROOM.Shots[ROOM.ChipShots.Aura]
		if type(row) ~= "table" then
			return false
		end
		local box = Rules.BoxFor(row, free, 0)
		local cf, fov, fits = Rules.SolveShot(row, box, g.Viewport, free, nil)
		return not fits or cornersOutOf(row, cf, fov, g.Viewport, free, box) > 0
	end
	-- R5: the card's name box is its ItemName's Scale share of the cell (Templates.WardrobeCard); the PC card is the
	-- template's saved width. nameWidths holds every cosmetic name's width at NAME_TEXT px in the card's font.
	local nameLabel = template:FindFirstChild("ItemName")
	local nameShare = if nameLabel and nameLabel:IsA("GuiObject") then nameLabel.Size.X.Scale else 1
	local nameFont = if nameLabel and nameLabel:IsA("TextLabel") and nameLabel.Font ~= Enum.Font.Unknown
		then nameLabel.Font else Enum.Font.FredokaOne
	local pcCard = if template:IsA("GuiObject") then template.Size.X.Offset else 0
	local nameWidths: { number } = {}
	for _, row in META.Cosmetics.List do
		local ok, width = pcall(function()
			return game:GetService("TextService"):GetTextSize(row.Name, NAME_TEXT, nameFont, Vector2.new(10000, 100)).X
		end)
		if ok then
			table.insert(nameWidths, width)
		end
	end
	local function wrappingNames(cell: number): number
		local count = 0
		for _, width in nameWidths do
			if width > nameShare * cell then
				count += 1
			end
		end
		return count
	end
	local function cardCell(lockerCopy: Instance): number
		local grid = at(lockerCopy, "WardrobeList.CardGrid")
		local layout = grid and grid:FindFirstChildOfClass("UIGridLayout")
		return if layout then layout.AbsoluteCellSize.X else -1
	end
	-- R6: the header pieces drawn on a laid-out frame.
	local function headerDrawn(f: Frame, lockerCopy: Instance): { string }
		local shown: { string } = {}
		for _, path in HEADER_PIECES do
			local piece = at(lockerCopy, path)
			if piece and piece:IsA("GuiObject") and roomShown(piece, f) and drawn(piece) then
				table.insert(shown, path)
			end
		end
		return shown
	end
	-- R7: Close's faults on a laid-out frame, and its gap to the nearest other shown button (clipped by its scroller).
	local function closeFaults(f: Frame, lockerCopy: Instance, w: number, h: number, where: string): ({ string }, number, string)
		local faults: { string } = {}
		local close = at(lockerCopy, "StageControls.CloseButton")
		local cp, cs = rectIn(close, f)
		if not close or not cp or not cs then
			return { where .. " no StageControls.CloseButton" }, -1, ""
		end
		if cp.X < -SLACK or cp.Y < CLOSE_TOP - SLACK or cp.X + cs.X > w + SLACK or cp.Y + cs.Y > h + SLACK then
			table.insert(faults, string.format("%s CloseButton at (%.0f,%.0f %.0fx%.0f): outside the content or above y %d", where, cp.X, cp.Y, cs.X, cs.Y, CLOSE_TOP))
		end
		if w - (cp.X + cs.X) > CLOSE_RIGHT + SLACK then
			table.insert(faults, string.format("%s CloseButton's right edge %.0f px from the content's", where, w - (cp.X + cs.X)))
		end
		if cs.X < 44 - SLACK / 2 or cs.Y < 44 - SLACK / 2 then
			table.insert(faults, string.format("%s CloseButton %.0fx%.0f < 44", where, cs.X, cs.Y))
		end
		local a = { x = cp.X, y = cp.Y, w = cs.X, h = cs.Y }
		local origin = f.AbsolutePosition
		local nearest, nearestPath = math.huge, ""
		for _, d in f:GetDescendants() do
			if d:IsA("GuiButton") and d ~= close and not d:IsDescendantOf(close) then
				local vis, scroller = roomShown(d, f)
				if vis then
					local p, s = d.AbsolutePosition - origin, d.AbsoluteSize
					local x0, y0, x1, y1 = p.X, p.Y, p.X + s.X, p.Y + s.Y
					if scroller then
						local sp, ss = scroller.AbsolutePosition - origin, scroller.AbsoluteSize
						x0, y0 = math.max(x0, sp.X), math.max(y0, sp.Y)
						x1, y1 = math.min(x1, sp.X + ss.X), math.min(y1, sp.Y + ss.Y)
					end
					if x1 - x0 >= SLACK and y1 - y0 >= SLACK then
						local gap = gapOf(a, { x = x0, y = y0, w = x1 - x0, h = y1 - y0 })
						if gap < nearest then
							nearest, nearestPath = gap, (string.gsub(d:GetFullName(), "^.-%." .. f.Name .. "%.", ""))
						end
					end
				end
			end
		end
		if nearest < CLOSE_GAP - SLACK then
			table.insert(faults, string.format("%s CloseButton %.0f px from %s (< %d)", where, nearest, nearestPath, CLOSE_GAP))
		end
		return faults, nearest, nearestPath
	end
	-- PH-2b: the taller phones, R11-R13's expectations and controls (test values, not tunables) and the three checks, in
	-- one table so room() keeps its locals.
	local B = {
		TALL = { { "PhoneAiden", 810, 353 }, { "Phone844Tall", 844, 372 }, { "Phone932Tall", 932, 372 } },
		INFO = { "Phone667", 667, 317 }, -- reported, never judged
		TAB_CHOSEN = 104, -- R13: px, the chosen tab's width
		TAB_TILE = 44, -- R13: px, every other tab's width and every tab's height
		GROUPS_FROM = 8, -- R13: column px, the strip's left edge
		GROUPS_TO = 212, -- R13: column px, its right edge
		TRAY_GAP = 8, -- R13: px from the shown tray to the strip and to Close
		UNDER_BUTTONS = 6, -- R12: px from MainButton's bottom to the column's
		GRID_MIN = 56, -- R12: px, the card grid's inner height (one row of cards)
		AT_332 = { grid = { 4, 100, 392, 126 }, bar = { 8, 226, 384, 92 } }, -- R12: v752's rects at 332, column px
		V752 = { -- the controls' rows as v752 has them
			Groups = UDim2.fromOffset(144, 44), -- R11
			GridSize = UDim2.new(1, -8, 0, 126), -- R12
			BarAnchor = Vector2.zero, -- R12
			BarPosition = UDim2.fromOffset(8, 226), -- R12
		},
		TAB_ROWS = "WardrobeList.Groups.", -- R11's control undoes every row under this path (the tabs and their Labels)
		WEAR_ALL = 12, -- R11: the tray's widest count
		WORDS_CONTROL = "Phone772", -- R11's and R13's control size
		FILL_CONTROL = "Phone844Tall", -- R12's control size
	}
	local SUFFIX = META.Wardrobe.GroupTabSuffix
	-- The widest words the room writes (TextService at NAME_TEXT px, the room's font).
	function B.widest(): { [string]: string }
		local TS = game:GetService("TextService")
		local best: { [string]: string } = {}
		local wide: { [string]: number } = {}
		local measured: { [string]: number } = {} -- one TextService call per distinct text
		local function take(key: string, text: any)
			if type(text) ~= "string" or text == "" then
				return
			end
			local x = measured[text]
			if not x then
				x = TS:GetTextSize(text, NAME_TEXT, Enum.Font.FredokaOne, Vector2.new(1e4, 1e4)).X
				measured[text] = x
			end
			if x > (wide[key] or -1) then
				best[key], wide[key] = text, x
			end
		end
		for _, row in META.Cosmetics.List do
			take("Name", row.Name)
			for _, owned in { true, false } do
				for _, featured in { false, true } do
					local view = { Owned = { Cosmetics = { [row.Id] = owned }, Classes = {} }, Equipped = {}, Level = 1,
						Store = if featured then { FeaturedOfferId = row.Id } else nil }
					for _, tryingOn in { true, false } do
						for _, onYou in { true, false } do
							for _, paid in { true, false } do
								for _, hook in { true, false } do
									local ok, case = pcall(Rules.ActionCase, row, view, { TryingOn = tryingOn, OnYou = onYou,
										PaidRandomAllowed = paid, DevSale = false, OfferHook = hook, PolicyKnown = true, Now = os.time() })
									if ok and type(case) == "table" then
										take("Line", case.Line)
										take("Main", case.Main and case.Main.Label)
										take("Secondary", case.Secondary and case.Secondary.Label)
									end
								end
							end
						end
					end
				end
			end
		end
		for _, class in META.Classes.Rows do
			take("MatchLook", string.format(COPY.MatchLook, class.Name))
		end
		take("State", COPY.MatchLookOn)
		take("State", COPY.MatchLookOff)
		return best
	end
	-- One group's run-time words on a laid-out copy: the action bar, the shown tray, the group's tabs and chips, and the
	-- match switch (shown on the default group only, as renderStageControls does).
	function B.fillWords(lockerCopy: Instance, groupId: string, words: { [string]: string })
		setText(at(lockerCopy, "WardrobeList.ActionBar.ItemName"), words.Name or "")
		setText(at(lockerCopy, "WardrobeList.ActionBar.ItemLine"), words.Line or "")
		setText(at(lockerCopy, "WardrobeList.ActionBar.MainButton"), words.Main or "")
		local secondary = at(lockerCopy, "WardrobeList.ActionBar.SecondaryButton")
		if secondary and secondary:IsA("GuiObject") then
			secondary.Visible = true
		end
		setText(secondary, words.Secondary or "")
		setText(at(lockerCopy, "WardrobeList.TryOnTray.WearAllButton"), string.format(COPY.WearAll, B.WEAR_ALL))
		local view = { Owned = { Cosmetics = {}, Classes = {} }, Equipped = {}, Level = 1 }
		for _, group in META.Wardrobe.Groups do
			setText(at(lockerCopy, "WardrobeList.Groups." .. group.Id .. SUFFIX), group.Label)
			for _, slot in group.Chips do
				local chipButton = at(lockerCopy, "WardrobeList.Sections." .. slot .. META.Wardrobe.ChipSuffix)
				if chipButton and chipButton:IsA("GuiObject") then
					chipButton.Visible = group.Id == groupId and Rules.ChipShown(slot, view, { DevSale = true })
				end
				setText(chipButton, META.Wardrobe.ChipLabels[slot] or slot)
			end
		end
		local toggle = at(lockerCopy, "StageControls.MatchLookToggle")
		if toggle and toggle:IsA("GuiObject") then
			toggle.Visible = groupId == META.Wardrobe.DefaultGroup
		end
		setText(at(lockerCopy, "StageControls.MatchLookToggle.Label"), words.MatchLook or "")
		setText(at(lockerCopy, "StageControls.MatchLookToggle.State"), words.State or "")
	end
	-- R11: every shown text under the roots (paths under the copy) in its box at its smallest size; a text scrolled out of
	-- its scroller's clip is not judged.
	function B.words(f: Frame, lockerCopy: Instance, roots: { string }, where: string): { string }
		local faults: { string } = {}
		for _, rootPath in roots do
			local root = at(lockerCopy, rootPath)
			for _, d in (if root then root:GetDescendants() else {}) do
				if not ((d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "") then
					continue
				end
				local vis, scroller = roomShown(d, f)
				if not vis then
					continue
				end
				if scroller then
					local p, s = d.AbsolutePosition, d.AbsoluteSize
					local sp, ss = scroller.AbsolutePosition, scroller.AbsoluteSize
					if math.min(p.X + s.X, sp.X + ss.X) - math.max(p.X, sp.X) < SLACK
						or math.min(p.Y + s.Y, sp.Y + ss.Y) - math.max(p.Y, sp.Y) < SLACK then
						continue
					end
				end
				local fault = textFault(d, where .. " " .. (string.gsub(d:GetFullName(), "^.-%." .. f.Name .. "%.", "")), SLACK)
				if fault then
					table.insert(faults, fault)
				end
			end
		end
		return faults
	end
	-- R13: the group's tab named and full width, the others picture tiles, the strip's span, the tray's gaps.
	function B.tabs(f: Frame, lockerCopy: Instance, groupId: string, where: string): ({ string }, { [string]: any })
		local faults: { string } = {}
		local reading: { [string]: any } = { chosen = -1, named = 0 }
		local lp = rectIn(at(lockerCopy, "WardrobeList"), f)
		local strip = at(lockerCopy, "WardrobeList.Groups")
		local sp, ss = rectIn(strip, f)
		if not lp or not sp or not ss then
			return { where .. " no WardrobeList.Groups (R13)" }, reading
		end
		local from, to = math.huge, -math.huge
		for _, g in META.Wardrobe.Groups do
			local tab = at(strip, g.Id .. SUFFIX)
			local tp, ts = rectIn(tab, f)
			if not tab or not tp or not ts then
				table.insert(faults, string.format("%s no %s%s (R13)", where, g.Id, SUFFIX))
				continue
			end
			from, to = math.min(from, tp.X - lp.X), math.max(to, tp.X - lp.X + ts.X)
			local tabLabel = at(tab, "Label")
			local shown = tabLabel ~= nil and tabLabel:IsA("GuiObject") and roomShown(tabLabel, f)
			if shown then
				reading.named += 1
			end
			if g.Id == groupId then
				reading.chosen = ts.X
				if math.abs(ts.X - B.TAB_CHOSEN) > SLACK or math.abs(ts.Y - B.TAB_TILE) > SLACK then
					table.insert(faults, string.format("%s %s%s %.0fx%.0f, not the chosen %dx%d (R13)", where, g.Id, SUFFIX, ts.X, ts.Y,
						B.TAB_CHOSEN, B.TAB_TILE))
				end
				local fault = if shown then textFault(tabLabel :: Instance, where .. " " .. g.Id .. SUFFIX .. ".Label", SLACK) else nil
				if not shown then
					table.insert(faults, string.format("%s %s%s's name is hidden (R13)", where, g.Id, SUFFIX))
				elseif fault then
					table.insert(faults, fault .. " (R13)")
				end
			else
				if math.abs(ts.X - B.TAB_TILE) > SLACK or math.abs(ts.Y - B.TAB_TILE) > SLACK then
					table.insert(faults, string.format("%s %s%s %.0fx%.0f, not a %dx%d tile (R13)", where, g.Id, SUFFIX, ts.X, ts.Y,
						B.TAB_TILE, B.TAB_TILE))
				end
				if shown then
					table.insert(faults, string.format("%s %s%s's name shows on a tile (R13)", where, g.Id, SUFFIX))
				end
			end
		end
		if reading.named == 0 then
			table.insert(faults, where .. " no named tab (R13)")
		end
		if from == math.huge then
			from, to = -1, -1 -- no tab measured (the verdict is JSON: no infinities)
		end
		local x0, x1 = sp.X - lp.X, sp.X - lp.X + ss.X
		reading.span = { x0, x1, from, to }
		if math.abs(x0 - B.GROUPS_FROM) > SLACK or math.abs(x1 - B.GROUPS_TO) > SLACK or math.abs(from - B.GROUPS_FROM) > SLACK
			or math.abs(to - B.GROUPS_TO) > SLACK then
			table.insert(faults, string.format("%s strip at column x %.0f..%.0f (tabs %.0f..%.0f), not %d..%d (R13)", where, x0, x1, from, to,
				B.GROUPS_FROM, B.GROUPS_TO))
		end
		local tray = at(lockerCopy, "WardrobeList.TryOnTray")
		local tp, ts = rectIn(tray, f)
		if tray and tray:IsA("GuiObject") and roomShown(tray, f) and tp and ts then
			local a = { x = tp.X, y = tp.Y, w = ts.X, h = ts.Y }
			local gaps: { [string]: number } = {}
			for name, other in { Strip = strip, Close = at(lockerCopy, "StageControls.CloseButton") } do
				local op, os_ = rectIn(other, f)
				if op and os_ then
					gaps[name] = gapOf(a, { x = op.X, y = op.Y, w = os_.X, h = os_.Y })
					if gaps[name] < B.TRAY_GAP - SLACK then
						table.insert(faults, string.format("%s tray %.0f px from %s (< %d) (R13)", where, gaps[name], name, B.TRAY_GAP))
					end
				end
			end
			reading.trayGaps = gaps
			local pp, ps = rectIn(at(tray, "WearAllButton"), f)
			if pp and ps then
				reading.pill = { pp.X - lp.X, ps.X } -- the Wear all button's column x and width (reported)
			end
		end
		return faults, reading
	end
	-- R12: the column filled down to its buttons on a laid-out copy (column px). at332: the rects must be v752's too.
	function B.fill(f: Frame, lockerCopy: Instance, at332: boolean, where: string): ({ string }, { [string]: any })
		local grid = at(lockerCopy, "WardrobeList.CardGrid")
		local lp, ls = rectIn(at(lockerCopy, "WardrobeList"), f)
		local gp, gs = rectIn(grid, f)
		local bp, bs = rectIn(at(lockerCopy, "WardrobeList.ActionBar"), f)
		local mp, ms = rectIn(at(lockerCopy, "WardrobeList.ActionBar.MainButton"), f)
		if not grid or not lp or not ls or not gp or not gs or not bp or not bs or not mp or not ms then
			return { where .. " no column, card grid, action bar or MainButton (R12)" }, {}
		end
		local faults: { string } = {}
		local pad = grid:FindFirstChildOfClass("UIPadding")
		local inner = gs.Y - (if pad then pad.PaddingTop.Offset + pad.PaddingBottom.Offset
			+ (pad.PaddingTop.Scale + pad.PaddingBottom.Scale) * gs.Y else 0)
		local layout = grid:FindFirstChildOfClass("UIGridLayout")
		local cell = if layout then layout.AbsoluteCellSize.Y else -1
		local gap = if layout then layout.CellPadding.Y.Offset + layout.CellPadding.Y.Scale * gs.Y else 0
		local reading = {
			underButtons = (lp.Y + ls.Y) - (mp.Y + ms.Y),
			gridHeight = inner,
			gridRows = if cell > 0 then (inner + gap) / (cell + gap) else 0,
			grid = { gp.X - lp.X, gp.Y - lp.Y, gs.X, gs.Y },
			bar = { bp.X - lp.X, bp.Y - lp.Y, bs.X, bs.Y },
		}
		if math.abs(reading.underButtons - B.UNDER_BUTTONS) > SLACK then
			table.insert(faults, string.format("%s MainButton ends %.0f px above the column's bottom, not %d (R12)", where,
				reading.underButtons, B.UNDER_BUTTONS))
		end
		if math.abs(gp.Y + gs.Y - bp.Y) > SLACK then
			table.insert(faults, string.format("%s card grid ends at column y %.0f, the action bar starts at %.0f (R12)", where,
				gp.Y + gs.Y - lp.Y, bp.Y - lp.Y))
		end
		if inner < B.GRID_MIN - SLACK then
			table.insert(faults, string.format("%s card grid %.0f px inside, < %d (R12)", where, inner, B.GRID_MIN))
		end
		if at332 then
			for name, want in B.AT_332 do
				local got = reading[name]
				for index = 1, 4 do
					if math.abs(got[index] - want[index]) > SLACK then
						table.insert(faults, string.format("%s %s at (%.0f,%.0f) %.0fx%.0f, not v752's (%d,%d) %dx%d (R12)", where, name,
							got[1], got[2], got[3], got[4], want[1], want[2], want[3], want[4]))
						break
					end
				end
			end
		end
		return faults, reading
	end
	local before = #issues
	for _, size in PHONES do
		local label, w, h = size[1], size[2], size[3]
		local run = {}
		-- Collapsed, at rest and with the hint shown.
		local f, lockerCopy = build(label, w, h)
		Layout.Apply(lockerCopy, "Sheet", "Collapsed", Vector2.new(w, h))
		measureRoom(f, w, h, "Collapsed", false)
		local hint = at(lockerCopy, "StageControls.TurnHint")
		if hint and hint:IsA("GuiObject") then
			hint.Visible = false
		end
		run.cover, run.bottomShare = measureRoom(f, w, h, "Collapsed", true)
		local listPos = rectIn(at(lockerCopy, "WardrobeList"), f)
		run.freeStage = if listPos then listPos.Y / h * 100 else -1
		-- PH-2: R6 on the sheet (judged), and the sheet's readings the R1, R2, R3 and R5 controls use.
		run.headerPieces = headerDrawn(f, lockerCopy)
		for _, path in run.headerPieces do
			issue(string.format("%s Collapsed draws %s (R6)", label, path))
		end
		local redoHeader = undoRows(lockerCopy, function(path: string): boolean
			return HEADER_ROWS[path] == true
		end)
		run.headerControl = #headerDrawn(f, lockerCopy)
		redoHeader()
		local g = GEOMETRY[label]
		local sheetFree = Rules.FreeRect("Sheet", "Collapsed", g.Viewport, g.Origin, Vector2.new(w, h))
		run.stageHeightShare = sheetFree.H / h * 100
		run.cloneFull = cloneHeight(CLONE_SLOTS.Full, sheetFree, g)
		run.cloneBack = cloneHeight(CLONE_SLOTS.Back, sheetFree, g)
		run.cardCell = cardCell(lockerCopy)
		run.wrappingNames = wrappingNames(run.cardCell)
		if run.cover > COVER_MAX then
			issue(string.format("%s cover %.1f%% > %.0f%%", label, run.cover, COVER_MAX))
		end
		if run.freeStage < FREE_MIN then
			issue(string.format("%s free stage %.1f%% < %.0f%%", label, run.freeStage, FREE_MIN))
		end
		local mp, ms = rectIn(at(lockerCopy, "WardrobeList.ActionBar.MainButton"), f)
		if mp and ms then
			local c = mp + ms / 2
			run.main = { x = c.X, y = c.Y }
			if not (c.X > w - ZONE and c.Y > h - ZONE) then
				issue(string.format("%s MainButton centre (%.0f,%.0f) is outside the jump zone", label, c.X, c.Y))
			end
		else
			issue(label .. " no MainButton")
		end
		-- The offer sheet over the collapsed layout.
		local offer = at(lockerCopy, "WardrobeOffer")
		if offer and offer:IsA("GuiObject") then
			offer.Visible = true
			for _, name in { "GemButton", "RobuxButton", "AltLink" } do
				local b = at(offer, "PriceRow." .. name)
				if b and b:IsA("GuiObject") then
					b.Visible = true
					setText(b, "Get it")
				end
			end
			local list = at(lockerCopy, "WardrobeList")
			if list and list:IsA("GuiObject") then
				list.Visible = false
			end
			-- K2's offer content: all four Chips inside the sheet and clear of the price row (judged), then the chip
			-- control on this same frame (the Chips rows undone, faults expected, the rows' values put back).
			local chips = at(offer, "Chips")
			if chips and chips:IsA("GuiObject") then
				showOffer(lockerCopy)
				local faults, spans = chipFaults(offer, f, label .. " Collapsed")
				for _, text in faults do
					issue(text)
				end
				local redo = undoChipRows(lockerCopy)
				local controlFaults = chipFaults(offer, f, label .. " Control")
				redo()
				run.chips = { faults = #faults, spans = spans, control = #controlFaults, controlFirst = controlFaults[1] or "" }
				chips.Visible = false
			else
				issue(label .. " no WardrobeOffer.Chips")
			end
			measureRoom(f, w, h, "Offer", false)
			local op, os_ = rectIn(offer, f)
			if op and os_ then
				run.offer = { y = op.Y, w = os_.X, h = os_.Y }
				if math.abs(os_.Y - L.SheetExpanded) > SLACK or math.abs(os_.X - w) > SLACK or math.abs(op.Y + os_.Y - h) > SLACK then
					issue(string.format("%s WardrobeOffer at (%.0f,%.0f %.0fx%.0f), not the expanded footprint", label, op.X, op.Y, os_.X, os_.Y))
				end
			end
			for _, name in { "GemButton", "RobuxButton" } do
				local bp, bs = rectIn(at(offer, "PriceRow." .. name), f)
				if bp and bs then
					local c = bp + bs / 2
					run[name] = { x = c.X, y = c.Y, w = bs.X, h = bs.Y }
					if (bs - PRICE_SIZE).Magnitude > SLACK * 2 or not (c.X > w - ZONE and c.Y > h - ZONE) then
						issue(string.format("%s %s %.0fx%.0f at (%.0f,%.0f), not 196x56 in the jump corner", label, name, bs.X, bs.Y, c.X, c.Y))
					end
				else
					issue(label .. " no PriceRow." .. name)
				end
			end
		end
		f:Destroy()
		-- Expanded.
		local fe, pe = build(label, w, h)
		Layout.Apply(pe, "Sheet", "Expanded", Vector2.new(w, h))
		run.expandedCover, run.expandedBottomShare = measureRoom(fe, w, h, "Expanded", false)
		run.expandedHeaderPieces = headerDrawn(fe, pe)
		for _, path in run.expandedHeaderPieces do
			issue(string.format("%s Expanded draws %s (R6)", label, path))
		end
		local offerE = showOffer(pe)
		if offerE then
			local list = at(pe, "WardrobeList")
			if list and list:IsA("GuiObject") then
				list.Visible = false
			end
			local faultsE, spansE = chipFaults(offerE, fe, label .. " Expanded")
			for _, text in faultsE do
				table.insert(info, text)
			end
			run.expandedChips = { faults = #faultsE, spans = spansE }
		end
		fe:Destroy()
		run.shotFails, run.frameRowPx = shots(label, w, h)
		runs[label] = run
	end
	-- PH-2: the configured phone layout, R1-R10 (see the header). With the sheet configured its fields are the sheet's.
	local phone: { [string]: any } = {}
	local sideControls = { bottomHeavy = true, stageHeight = true, cloneSize = true, rawWide = true, cardCell = true,
		headerPieces = true, close = true, words = false, columnFill = false, tabs = false } -- PH-2b's three: set below
	if SIDE_JUDGED then
		if type(Rules.ShotRow) ~= "function" or not string.find(layoutCopy.Source, '"PhoneSide"', 1, true) then
			issue("PhoneSide is configured but WardrobeRules.ShotRow or WardrobeLayout's PhoneSide mode is missing: write them before Theme")
		end
		for _, size in PHONES do
			local label, w, h = size[1], size[2], size[3]
			local g = GEOMETRY[label]
			local sheetRun = runs[label]
			local side: { [string]: any } = { mode = PHONE_MODE }
			local f, lockerCopy = build(label, w, h)
			Layout.Apply(lockerCopy, PHONE_MODE, "Collapsed", Vector2.new(w, h))
			if type(Layout.Choose) == "function" then
				Layout.Choose(lockerCopy, META.Wardrobe.DefaultGroup .. SUFFIX) -- PH-2b: as the room renders the default group
			end
			if lockerCopy:GetAttribute(ROOM.Attributes.Layout) ~= PHONE_MODE or lockerCopy:GetAttribute(ROOM.Attributes.Sheet) ~= nil then
				issue(string.format("%s Layout %s, Sheet %s: not %s with no sheet", label, tostring(lockerCopy:GetAttribute(ROOM.Attributes.Layout)),
					tostring(lockerCopy:GetAttribute(ROOM.Attributes.Sheet)), PHONE_MODE))
			end
			measureRoom(f, w, h, PHONE_MODE, false) -- R9 with the TurnHint shown
			local hint = at(lockerCopy, "StageControls.TurnHint")
			if hint and hint:IsA("GuiObject") then
				hint.Visible = false
			end
			-- R1 at rest: the Look group (the match switch shown), then the other groups (hidden).
			local toggle = at(lockerCopy, "StageControls.MatchLookToggle")
			local lookBottom, otherBottom
			side.cover, lookBottom = measureRoom(f, w, h, PHONE_MODE, true)
			if toggle and toggle:IsA("GuiObject") then
				toggle.Visible = false
				side.coverOther, otherBottom = measureRoom(f, w, h, PHONE_MODE, true)
				toggle.Visible = true
			else
				otherBottom = lookBottom
			end
			side.bottomShare = { look = lookBottom, other = otherBottom }
			if math.max(lookBottom, otherBottom) > BOTTOM_MAX then
				issue(string.format("%s R1 bottom-heavy: %.1f%% (Look) / %.1f%% of the drawn cells at y >= %.0f%% H, > %d%%", label,
					lookBottom, otherBottom, BOTTOM_FROM * 100, BOTTOM_MAX))
			end
			sideControls.bottomHeavy = sideControls.bottomHeavy and sheetRun.bottomShare > BOTTOM_MAX
				and sheetRun.expandedBottomShare > BOTTOM_MAX
			-- R2 and R3 on the side column's rect; the sheet's are their controls.
			local free = Rules.FreeRect(PHONE_MODE, "Collapsed", g.Viewport, g.Origin, Vector2.new(w, h))
			side.free = { x = free.X, y = free.Y, w = free.W, h = free.H }
			side.stageHeightShare = free.H / h * 100
			if side.stageHeightShare < STAGE_MIN then
				issue(string.format("%s R2 stage height %.1f%% < %d%%", label, side.stageHeightShare, STAGE_MIN))
			end
			sideControls.stageHeight = sideControls.stageHeight and sheetRun.stageHeightShare < STAGE_MIN
			side.cloneFull = cloneHeight(CLONE_SLOTS.Full, free, g)
			side.cloneBack = cloneHeight(CLONE_SLOTS.Back, free, g)
			if side.cloneFull < CLONE_MIN or side.cloneBack < CLONE_MIN then
				issue(string.format("%s R3 clone %.0f px (Full) / %.0f px (Back) < %d", label, side.cloneFull, side.cloneBack, CLONE_MIN))
			end
			sideControls.cloneSize = sideControls.cloneSize and sheetRun.cloneFull < CLONE_MIN and sheetRun.cloneBack < CLONE_MIN
			-- R4: every shown chip's shot through ShotRow on this rect (issues come from shots()); control: the raw Wide row.
			side.shotFails, side.frameRowPx = shots(label, w, h, PHONE_MODE)
			side.rawWideFails = rawWideFails(free, g)
			sideControls.rawWide = sideControls.rawWide and side.rawWideFails
			-- R5: the laid-out cell against the PC card; the sheet's 134 px cell is the control.
			side.cardCell = cardCell(lockerCopy)
			side.wrappingNames = wrappingNames(side.cardCell)
			side.pcWrappingNames = wrappingNames(pcCard)
			if side.cardCell < pcCard - SLACK or side.wrappingNames > side.pcWrappingNames then
				issue(string.format("%s R5 card cell %.0f px (PC %d), %d names wider than its name box (PC %d)", label, side.cardCell, pcCard,
					side.wrappingNames, side.pcWrappingNames))
			end
			sideControls.cardCell = sideControls.cardCell and (sheetRun.cardCell < pcCard - SLACK or sheetRun.wrappingNames > side.pcWrappingNames)
			-- R6 and its control (the HeaderFill and HeaderLine rows undone: both drawn).
			side.headerPieces = headerDrawn(f, lockerCopy)
			for _, path in side.headerPieces do
				issue(string.format("%s %s draws %s (R6)", label, PHONE_MODE, path))
			end
			local redoHeader = undoRows(lockerCopy, function(path: string): boolean
				return HEADER_ROWS[path] == true
			end)
			side.headerControl = #headerDrawn(f, lockerCopy)
			redoHeader()
			sideControls.headerPieces = sideControls.headerPieces and side.headerControl >= 2
			-- R7 on the list, then its control (Close up in the top band).
			local closeList, closeGap, closeNearest = closeFaults(f, lockerCopy, w, h, label .. " " .. PHONE_MODE)
			for _, text in closeList do
				issue(text .. " (R7)")
			end
			side.close = { gap = if closeGap == math.huge then -1 else closeGap, nearest = closeNearest } -- -1: no other button
			local close = at(lockerCopy, "StageControls.CloseButton")
			if close and close:IsA("GuiObject") then
				local kept = close.Position
				close.Position = UDim2.new(kept.X.Scale, kept.X.Offset, 0, CLOSE_CONTROL_Y)
				local controlClose = closeFaults(f, lockerCopy, w, h, label .. " Control")
				close.Position = kept
				side.close.control = #controlClose
				sideControls.close = sideControls.close and #controlClose > 0
			else
				sideControls.close = false
			end
			-- R8: the main button in the thumb corner.
			local mp, ms = rectIn(at(lockerCopy, "WardrobeList.ActionBar.MainButton"), f)
			if mp and ms then
				local c = mp + ms / 2
				side.main = { x = c.X, y = c.Y }
				if not (c.X > w - ZONE and c.Y > h - ZONE) then
					issue(string.format("%s %s MainButton centre (%.0f,%.0f) is outside the thumb corner (R8)", label, PHONE_MODE, c.X, c.Y))
				end
			else
				issue(label .. " " .. PHONE_MODE .. " no MainButton")
			end
			-- R10 (and R7, R8, R9 on it): the offer in the column's footprint.
			local listP, listS = rectIn(at(lockerCopy, "WardrobeList"), f)
			local offer = showOffer(lockerCopy)
			local list = at(lockerCopy, "WardrobeList")
			if offer and list and list:IsA("GuiObject") and listP and listS then
				list.Visible = false
				local faults, spans = chipFaults(offer, f, label .. " " .. PHONE_MODE)
				for _, text in faults do
					issue(text .. " (R10)")
				end
				side.chips = { faults = #faults, spans = spans }
				measureRoom(f, w, h, PHONE_MODE .. " Offer", false)
				-- PH-2b R11 on the offer: its texts in their boxes at their smallest size.
				local offerWords = B.words(f, lockerCopy, { "WardrobeOffer" }, label .. " " .. PHONE_MODE .. " Offer")
				for _, text in offerWords do
					issue(text .. " (R11)")
				end
				side.offerLabelFaults = #offerWords
				local op, os_ = rectIn(offer, f)
				if op and os_ then
					side.offer = { x = op.X, y = op.Y, w = os_.X, h = os_.Y }
					if (op - listP).Magnitude > SLACK or (os_ - listS).Magnitude > SLACK then
						issue(string.format("%s %s WardrobeOffer at (%.0f,%.0f %.0fx%.0f), not the column's (%.0f,%.0f %.0fx%.0f) (R10)", label,
							PHONE_MODE, op.X, op.Y, os_.X, os_.Y, listP.X, listP.Y, listS.X, listS.Y))
					end
				end
				for _, name in { "GemButton", "RobuxButton" } do
					local bp, bs = rectIn(at(offer, "PriceRow." .. name), f)
					if bp and bs then
						local c = bp + bs / 2
						side[name] = { x = c.X, y = c.Y, w = bs.X, h = bs.Y }
						if (bs - PRICE_SIZE).Magnitude > SLACK * 2 or not (c.X > w - ZONE and c.Y > h - ZONE) then
							issue(string.format("%s %s %s %.0fx%.0f at (%.0f,%.0f), not 196x56 in the thumb corner (R8, R10)", label, PHONE_MODE,
								name, bs.X, bs.Y, c.X, c.Y))
						end
					else
						issue(label .. " " .. PHONE_MODE .. " no PriceRow." .. name)
					end
				end
				local closeOffer, offerGap = closeFaults(f, lockerCopy, w, h, label .. " " .. PHONE_MODE .. " Offer")
				for _, text in closeOffer do
					issue(text .. " (R7)")
				end
				side.close.offerGap = if offerGap == math.huge then -1 else offerGap
			else
				issue(label .. " " .. PHONE_MODE .. " no WardrobeOffer or WardrobeList")
			end
			f:Destroy()
			phone[label] = side
		end
	else
		for _, size in PHONES do
			local r = runs[size[1]]
			phone[size[1]] = { mode = PHONE_MODE, bottomShare = r.bottomShare, stageHeightShare = r.stageHeightShare,
				cloneFull = r.cloneFull, cloneBack = r.cloneBack, cardCell = r.cardCell, wrappingNames = r.wrappingNames,
				headerPieces = r.headerPieces, headerControl = r.headerControl }
		end
	end
	-- PH-2b: R11-R13 at the two 332 sizes and the taller phones (judged; R2-R4 reported at the taller ones) and at 667x317
	-- (reported), each group laid out as the room renders it, then the three controls (see the header).
	B.sizes = {}
	if SIDE_JUDGED then
		local hasChoose = type(Layout.Choose) == "function"
		if (L :: any).Chosen ~= nil and not hasChoose then
			issue("Layout.Chosen is configured but WardrobeLayout.Choose is missing: write it before Theme")
		end
		local words = B.widest()
		B.widestWords = words
		for _, size in PHONES do
			table.insert(B.sizes, { size[1], size[2], size[3], "332" })
		end
		for _, size in B.TALL do
			table.insert(B.sizes, { size[1], size[2], size[3], "tall" })
		end
		table.insert(B.sizes, { B.INFO[1], B.INFO[2], B.INFO[3], "info" })
		local defaultTab = META.Wardrobe.DefaultGroup .. SUFFIX
		for _, size in B.sizes do
			local label, w, h, kind = size[1], size[2], size[3], size[4]
			local note = if kind == "info"
				then function(text: string)
					table.insert(info, text)
				end
				else issue
			local entry = phone[label] or { mode = PHONE_MODE }
			entry.judged = if kind == "332" then "R1-R13" elseif kind == "tall" then "R11-R13 (R2-R4 reported)" else "reported"
			entry.labelFaults, entry.tabsFaults, entry.tabsChosen = 0, 0, {}
			local f, lockerCopy = build(label, w, h)
			local content = Vector2.new(w, h)
			for index, g in META.Wardrobe.Groups do
				Layout.Apply(lockerCopy, PHONE_MODE, "Collapsed", content)
				if hasChoose then
					Layout.Choose(lockerCopy, g.Id .. SUFFIX)
				end
				B.fillWords(lockerCopy, g.Id, words)
				local where = label .. " " .. g.Id
				for _, text in B.words(f, lockerCopy, { "WardrobeList", "StageControls" }, where) do
					note(text .. " (R11)")
					entry.labelFaults += 1
				end
				local tabFaults, tabs = B.tabs(f, lockerCopy, g.Id, where)
				for _, text in tabFaults do
					note(text)
				end
				entry.tabsFaults += #tabFaults
				entry.tabsChosen[g.Id] = tabs.chosen
				if index == 1 then
					entry.trayGaps, entry.span, entry.pill = tabs.trayGaps, tabs.span, tabs.pill
					local fillFaults, fill = B.fill(f, lockerCopy, kind == "332", label)
					for _, text in fillFaults do
						note(text)
					end
					entry.fillFaults = #fillFaults
					entry.underButtons, entry.gridRows, entry.gridHeight = fill.underButtons, fill.gridRows, fill.gridHeight
					entry.grid, entry.bar = fill.grid, fill.bar
				end
			end
			if label == B.WORDS_CONTROL then
				-- R11's control: today's v752 tabs (the tab and Label rows undone, the strip 144 px, no Choose).
				Layout.Apply(lockerCopy, PHONE_MODE, "Collapsed", content)
				B.fillWords(lockerCopy, META.Wardrobe.DefaultGroup, words)
				local redo = undoRows(lockerCopy, function(path: string): boolean
					return string.sub(path, 1, #B.TAB_ROWS) == B.TAB_ROWS
				end)
				local strip = at(lockerCopy, "WardrobeList.Groups")
				local keptSize = if strip and strip:IsA("GuiObject") then strip.Size else nil
				if strip and strip:IsA("GuiObject") then
					strip.Size = B.V752.Groups
				end
				local controlWords = B.words(f, lockerCopy, { "WardrobeList" }, label .. " Control")
				if strip and strip:IsA("GuiObject") and keptSize then
					strip.Size = keptSize
				end
				redo()
				local everyTab = true
				local tabWords: { string } = {}
				for _, g in META.Wardrobe.Groups do
					local found = nil
					for _, text in controlWords do
						if not found and string.find(text, "Groups." .. g.Id .. SUFFIX .. ".Label", 1, true) then
							found = text
						end
					end
					everyTab = everyTab and found ~= nil
					table.insert(tabWords, found or (g.Id .. SUFFIX .. ".Label NOT REPORTED"))
				end
				sideControls.words = everyTab
				entry.wordsControl = { faults = #controlWords, tabs = tabWords }
				-- R13's control: rows only, no Choose.
				Layout.Apply(lockerCopy, PHONE_MODE, "Collapsed", content)
				local tabControl = B.tabs(f, lockerCopy, META.Wardrobe.DefaultGroup, label .. " Control")
				local noName = false
				for _, text in tabControl do
					noName = noName or string.find(text, "no named tab", 1, true) ~= nil
				end
				sideControls.tabs = noName
				entry.tabsControl = #tabControl
			end
			if label == B.FILL_CONTROL then
				-- R12's control: v752's fixed grid and bar rows.
				Layout.Apply(lockerCopy, PHONE_MODE, "Collapsed", content)
				if hasChoose then
					Layout.Choose(lockerCopy, defaultTab)
				end
				local grid, bar = at(lockerCopy, "WardrobeList.CardGrid"), at(lockerCopy, "WardrobeList.ActionBar")
				if grid and bar and grid:IsA("GuiObject") and bar:IsA("GuiObject") then
					local keptGrid, keptAnchor, keptBar = grid.Size, bar.AnchorPoint, bar.Position
					grid.Size, bar.AnchorPoint, bar.Position = B.V752.GridSize, B.V752.BarAnchor, B.V752.BarPosition
					local controlFill, controlRead = B.fill(f, lockerCopy, false, label .. " Control")
					grid.Size, bar.AnchorPoint, bar.Position = keptGrid, keptAnchor, keptBar
					sideControls.columnFill = controlRead.underButtons ~= nil
						and math.abs(controlRead.underButtons - B.UNDER_BUTTONS) > SLACK
					entry.fillControl = { faults = #controlFill, underButtons = controlRead.underButtons or -1 }
				end
			end
			if kind ~= "332" then
				-- R2-R4 reported (the judged ones are the 332 sizes above).
				local g = GEOMETRY[label]
				local free = Rules.FreeRect(PHONE_MODE, "Collapsed", g.Viewport, g.Origin, content)
				entry.free = { x = free.X, y = free.Y, w = free.W, h = free.H }
				entry.stageHeightShare = free.H / h * 100
				entry.cloneFull = cloneHeight(CLONE_SLOTS.Full, free, g)
				entry.cloneBack = cloneHeight(CLONE_SLOTS.Back, free, g)
				entry.shotFails, entry.frameRowPx = shots(label, w, h, PHONE_MODE, function(text: string)
					table.insert(info, text)
				end)
			end
			f:Destroy()
			phone[label] = entry
		end
	end
	-- A5 item A: the Kit sheet's OfferLine (see the header), every honest-unlock line at four widths, then its control.
	local OFFER_RETIRED = "Unlocks the %s if you don't have it, same stats as earning it." -- the K2 Desc sentence
	local OFFER_SIDE_CONTENT = Vector2.new(1000, 700) -- Side at 31% of 1000 px is under MinSize, so the sheet sits at it
	local offerTextMin = Theme.Text.MinSize
	local offerKits = META.ClassKits
	local honestLines: { { class: string, text: string } } = {}
	for _, key in META.Products.ClassKitOrder do
		local pack = META.Products.Packs[key]
		local classId = if pack and type(pack.OwnsClasses) == "table" then pack.OwnsClasses[1] else nil
		if pack and pack.Kind == offerKits.Kind and type(classId) == "string" then
			local row = META.Classes.Rows[classId]
			local name = if row then row.Name else classId
			table.insert(honestLines, { class = name, text = string.format(offerKits.Copy.HonestUnlock, name) })
		end
	end
	if #honestLines == 0 then
		issue("OfferLine: no Kit with OwnsClasses in MetaConfig")
	end
	local sideMin = -1
	for _, element in L.Elements do
		if element.Path == "WardrobeOffer.@UISizeConstraint" and element.Side and element.Side.MinSize then
			sideMin = element.Side.MinSize.X
		end
	end
	local savedLine = at(source, "WardrobeOffer.OfferLine")
	local lineX = if savedLine and savedLine:IsA("GuiObject") then savedLine.Size.X else UDim.new(1, 0)
	-- PH-2: the phone sizes on the configured phone layout (the side column's OfferLine box is 276 px, the sheet's 648 px).
	local offerLayouts = { { "Phone772", 772, 332, PHONE_MODE }, { "Phone844", 844, 332, PHONE_MODE }, { DESK[1], DESK[2], DESK[3], "Side" },
		{ "SideMin", OFFER_SIDE_CONTENT.X, OFFER_SIDE_CONTENT.Y, "Side" } }
	local offerLine = { lines = #honestLines, sideMin = sideMin, textMin = offerTextMin, runs = {} :: { [string]: any } }
	local offerLineControl = { flagged = false, text = "", fits = true, bounds = -1, natural = -1, box = -1 }
	local function naturalWidth(text: string, size: number): number
		local ok, v = pcall(function()
			return game:GetService("TextService"):GetTextSize(text, size, Enum.Font.FredokaOne, Vector2.new(10000, 100)).X
		end)
		return if ok then v else -1
	end
	for _, layout in offerLayouts do
		local label, w, h, mode = layout[1], layout[2], layout[3], layout[4]
		local f, lockerCopy = build(label, w, h)
		Layout.Apply(lockerCopy, mode, "Collapsed", Vector2.new(w, h))
		local offer = showOffer(lockerCopy)
		local line = at(lockerCopy, "WardrobeOffer.OfferLine")
		if not offer or not offer:IsA("GuiObject") or not line or not line:IsA("TextLabel") then
			issue(label .. " no WardrobeOffer.OfferLine")
			f:Destroy()
			continue
		end
		local boxW, boxH = line.AbsoluteSize.X, line.AbsoluteSize.Y
		local run = { sheet = offer.AbsoluteSize.X, box = boxW, boxH = boxH, fit = 0, widest = "", widestClass = "",
			bounds = -1, natural = -1, size = line.TextSize }
		if not roomShown(line, f) then
			issue(label .. " OfferLine is not shown on the offer sheet")
		end
		if label == "SideMin" then
			local want = sideMin * lineX.Scale + lineX.Offset
			if math.abs(run.sheet - sideMin) > SLACK or math.abs(boxW - want) > SLACK then
				issue(string.format("SideMin sheet %.0f px, OfferLine %.0f px: not the Side minimum %.0f / %.0f", run.sheet, boxW, sideMin, want))
			end
		end
		for _, entry in honestLines do
			line.Text = entry.text
			local px = if line.TextScaled then line.TextBounds.Y else line.TextSize
			local bx = line.TextBounds.X
			if line.TextFits and bx <= boxW + SLACK and px >= offerTextMin and boxH >= offerTextMin - SLACK / 2 then
				run.fit += 1
			else
				issue(string.format("%s OfferLine '%s': TextFits %s, TextBounds %.0f of %.0f px, %d px text in a %.0f px box",
					label, entry.text, tostring(line.TextFits), bx, boxW, px, boxH))
			end
			if bx > run.bounds then
				run.bounds, run.widest, run.widestClass = bx, entry.text, entry.class
			end
		end
		run.natural = naturalWidth(run.widest, line.TextSize)
		if label == "SideMin" and run.widestClass ~= "" then
			-- The control: the retired sentence in the same box must not fit.
			line.Text = string.format(OFFER_RETIRED, run.widestClass)
			offerLineControl.text = line.Text
			offerLineControl.fits = line.TextFits and line.TextBounds.X <= boxW + SLACK
			offerLineControl.bounds = line.TextBounds.X
			offerLineControl.natural = naturalWidth(line.Text, line.TextSize)
			offerLineControl.box = boxW
			offerLineControl.flagged = not offerLineControl.fits
		end
		offerLine.runs[label] = run
		f:Destroy()
	end
	local pass = #issues == before
	-- The control: a 200 px collapsed sheet must fail the cover and the free-stage lines.
	local fc, pc = build("Phone772", 772, 332)
	Layout.Apply(pc, "Sheet", "Collapsed", Vector2.new(772, 332))
	local hintC = at(pc, "StageControls.TurnHint")
	if hintC and hintC:IsA("GuiObject") then
		hintC.Visible = false
	end
	local controlList = at(pc, "WardrobeList")
	if controlList and controlList:IsA("GuiObject") then
		controlList.Size = UDim2.new(1, 0, 0, CONTROL_SHEET)
	end
	local controlCover = measureRoom(fc, 772, 332, "Control", true)
	local cp = rectIn(controlList, fc)
	local controlFree = if cp then cp.Y / 332 * 100 else 100
	fc:Destroy()
	host:Destroy()
	local sheetControlFailed = controlCover > COVER_MAX and controlFree < FREE_MIN
	local chipControlFailed = true
	for _, size in PHONES do
		local chipRun = runs[size[1]].chips
		chipControlFailed = chipControlFailed and chipRun ~= nil and chipRun.control > 0
	end
	-- PH-2: R6's control on every phone layout; with the side column configured, R1-R5 and R7's controls too.
	local sheetHeaderControl = true
	for _, size in PHONES do
		sheetHeaderControl = sheetHeaderControl and runs[size[1]].headerControl >= 2
	end
	local sideControlFailed = sheetHeaderControl
	if SIDE_JUDGED then
		for _, failed in sideControls do
			sideControlFailed = sideControlFailed and failed
		end
	end
	local controlFailed = sheetControlFailed and chipControlFailed and offerLineControl.flagged and sideControlFailed
	local verdict = {
		pass = pass,
		controlFailed = controlFailed,
		at = os.time(),
		runs = runs,
		control = { cover = controlCover, freeStage = controlFree, sheetFailed = sheetControlFailed, chipsFailed = chipControlFailed,
			offerLineFailed = offerLineControl.flagged, sheetHeaderFailed = sheetHeaderControl,
			side = if SIDE_JUDGED then sideControls else nil },
		mode = PHONE_MODE,
		phone = phone,
		offerLine = offerLine,
		issues = issues,
		info = info,
	}
	local testFolder = SS:FindFirstChild("VoxelTest")
	if testFolder then
		testFolder:SetAttribute("WardrobeUi99", game:GetService("HttpService"):JSONEncode(verdict))
	end
	local lines = { string.format("room: %s; control (200 px sheet) cover %.1f%% free %.1f%% %s; chip control (Chips rows undone) %s",
		if pass then "PASS" else "FAIL", controlCover, controlFree, if sheetControlFailed then "flagged" else "NOT FLAGGED",
		if chipControlFailed then "flagged" else "NOT FLAGGED") }
	lines[1] ..= string.format("; OfferLine control (retired sentence at the Side minimum) %s",
		if offerLineControl.flagged then "flagged" else "NOT FLAGGED")
	local function flagged(failed: boolean): string
		return if failed then "flagged" else "NOT FLAGGED"
	end
	table.insert(lines, string.format("  phone layout %s (Theme.Wardrobe.Layout.PhoneMode %s)%s; R6 control on the sheet (header rows undone) %s",
		PHONE_MODE, tostring(L.PhoneMode), if SIDE_JUDGED then ", R1-R10 judged at 332, R11-R13 at five sizes" else ": the sheet's verdict, plus R6",
		flagged(sheetHeaderControl)))
	if SIDE_JUDGED then
		table.insert(lines, string.format("  side controls: R1 sheet bottom-heavy %s, R2 sheet stage %s, R3 sheet clone %s, R4 raw Wide row %s, R5 sheet cell %s, R6 header rows undone %s, R7 Close in the top band %s",
			flagged(sideControls.bottomHeavy), flagged(sideControls.stageHeight), flagged(sideControls.cloneSize), flagged(sideControls.rawWide),
			flagged(sideControls.cardCell), flagged(sideControls.headerPieces), flagged(sideControls.close)))
	end
	for _, size in PHONES do
		local s, r = phone[size[1]], runs[size[1]]
		if s and SIDE_JUDGED then
			table.insert(lines, string.format("  %s %s: R1 bottom %.1f%% Look / %.1f%% other (<= %d; sheet %.1f%% / %.1f%%), cover %.1f%% (info); R2 stage %.1f%% (>= %d; sheet %.1f%%); R3 clone %.0f / %.0f px (>= %d; sheet %.0f / %.0f); R4 shots failing %d, Frame rows %.1f px, raw Wide %s; R5 cell %.0f px (PC %d), %d names wrap (PC %d; sheet %.0f px, %d); R6 drawn %d (control %d); R7 Close gap %.0f px to %s (offer %.0f), control %d faults; R8 MainButton (%.0f,%.0f); R10 offer %s, chips %s faults",
				size[1], s.mode, s.bottomShare.look, s.bottomShare.other, BOTTOM_MAX, r.bottomShare, r.expandedBottomShare, s.cover,
				s.stageHeightShare, STAGE_MIN, r.stageHeightShare, s.cloneFull, s.cloneBack, CLONE_MIN, r.cloneFull, r.cloneBack,
				s.shotFails, s.frameRowPx, if s.rawWideFails then "fails" else "FITS", s.cardCell, pcCard, s.wrappingNames, s.pcWrappingNames,
				r.cardCell, r.wrappingNames, #s.headerPieces, s.headerControl, s.close.gap, s.close.nearest, s.close.offerGap or -1,
				s.close.control or -1, s.main and s.main.x or -1, s.main and s.main.y or -1,
				if s.offer then string.format("%.0fx%.0f at (%.0f,%.0f)", s.offer.w, s.offer.h, s.offer.x, s.offer.y) else "-",
				if s.chips then tostring(s.chips.faults) else "-"))
		elseif s then
			table.insert(lines, string.format("  %s %s (reported): bottom %.1f%%, stage %.1f%%, clone %.0f / %.0f px, cell %.0f px, %d names wrap, header pieces drawn %d (control %d)",
				size[1], s.mode, s.bottomShare, s.stageHeightShare, s.cloneFull, s.cloneBack, s.cardCell, s.wrappingNames, #s.headerPieces,
				s.headerControl))
		end
	end
	-- PH-2b: the three controls, the worst-case words, then R11-R13 per size (and the taller phones' R2-R4, reported).
	if SIDE_JUDGED then
		local wc, fillRun = phone[B.WORDS_CONTROL], phone[B.FILL_CONTROL]
		table.insert(lines, string.format("  PH-2b controls: R11 v752 tabs at %s %s (%s); R12 v752 grid and bar rows at %s %s (%.0f px under the buttons); R13 rows without Choose at %s %s (%d faults)",
			B.WORDS_CONTROL, flagged(sideControls.words), if wc and wc.wordsControl then table.concat(wc.wordsControl.tabs, " | ") else "-",
			B.FILL_CONTROL, flagged(sideControls.columnFill), if fillRun and fillRun.fillControl then fillRun.fillControl.underButtons else -1,
			B.WORDS_CONTROL, flagged(sideControls.tabs), if wc and wc.tabsControl then wc.tabsControl else -1))
		local words = B.widestWords or {}
		table.insert(lines, string.format("  PH-2b words: name '%s', line '%s', main '%s', secondary '%s', match switch '%s' / '%s', tray '%s'",
			words.Name or "", words.Line or "", words.Main or "", words.Secondary or "", words.MatchLook or "", words.State or "",
			string.format(COPY.WearAll, B.WEAR_ALL)))
		for _, size in B.sizes do
			local e = phone[size[1]]
			if e then
				local chosen = e.tabsChosen or {}
				local parts = {}
				for _, g in META.Wardrobe.Groups do
					table.insert(parts, string.format("%s %.0f", g.Id, chosen[g.Id] or -1))
				end
				local gaps = e.trayGaps or {}
				local pill = e.pill or { -1, -1 }
				local reported = if size[4] ~= "332" and e.stageHeightShare
					then string.format("; R2 stage %.1f%%, R3 clone %.0f / %.0f px, R4 shots failing %d, Frame rows %.1f px (reported)",
						e.stageHeightShare, e.cloneFull, e.cloneBack, e.shotFails, e.frameRowPx)
					else ""
				table.insert(lines, string.format("  %s %dx%d (%s): R11 %d label faults%s; R12 %.0f px under the buttons, grid %.0f px inside, %.2f rows in view, %d faults; R13 chosen tab %s px, %d faults, tray %.0f px from the strip / %.0f px from Close (Wear all at x %.0f, %.0f px wide)%s",
					size[1], size[2], size[3], e.judged or "-", e.labelFaults or -1,
					if e.offerLabelFaults then string.format(" (offer %d)", e.offerLabelFaults) else "", e.underButtons or -1,
					e.gridHeight or -1, e.gridRows or -1, e.fillFaults or -1, table.concat(parts, " / "), e.tabsFaults or -1,
					gaps.Strip or -1, gaps.Close or -1, pill[1], pill[2], reported))
			end
		end
	end
	for _, size in PHONES do
		local r = runs[size[1]]
		table.insert(lines, string.format("  %s collapsed cover %.1f%% (<= %.0f), free stage %.1f%% (>= %.0f), expanded cover %.1f%%, MainButton centre (%.0f,%.0f), shots failing %.0f, Frame rows %.1f px%s",
			size[1], r.cover, COVER_MAX, r.freeStage, FREE_MIN, r.expandedCover, r.main and r.main.x or -1, r.main and r.main.y or -1,
			r.shotFails, r.frameRowPx, if r.offer then string.format(", offer %.0fx%.0f at y %.0f, Gem %.0fx%.0f (%.0f,%.0f), Robux %.0fx%.0f (%.0f,%.0f)",
				r.offer.w, r.offer.h, r.offer.y, r.GemButton and r.GemButton.w or -1, r.GemButton and r.GemButton.h or -1,
				r.GemButton and r.GemButton.x or -1, r.GemButton and r.GemButton.y or -1, r.RobuxButton and r.RobuxButton.w or -1,
				r.RobuxButton and r.RobuxButton.h or -1, r.RobuxButton and r.RobuxButton.x or -1, r.RobuxButton and r.RobuxButton.y or -1) else ""))
	end
	for _, size in PHONES do
		local r = runs[size[1]]
		local c, e = r.chips, r.expandedChips
		table.insert(lines, string.format("  %s offer Chips (sheet px): Collapsed %s faults (%s); Expanded %s faults (%s); control %s faults (%s)",
			size[1], c and tostring(c.faults) or "-", c and c.spans or "-", e and tostring(e.faults) or "-", e and e.spans or "-",
			c and tostring(c.control) or "-", c and c.controlFirst or "-"))
	end
	for _, layout in offerLayouts do
		local r = offerLine.runs[layout[1]]
		if r then
			table.insert(lines, string.format("  %s OfferLine: sheet %.0f px, box %.0fx%.0f, TextSize %d; %d/%d honest lines fit; widest '%s' TextBounds %.0f px (TextService %.0f)",
				layout[1], r.sheet, r.box, r.boxH, r.size, r.fit, #honestLines, r.widest, r.bounds, r.natural))
		end
	end
	table.insert(lines, string.format("  OfferLine control at the Side minimum: '%s' TextFits %s, TextBounds %.0f of %.0f px (TextService %.0f) -> %s",
		offerLineControl.text, tostring(offerLineControl.fits), offerLineControl.bounds, offerLineControl.box, offerLineControl.natural,
		if offerLineControl.flagged then "does not fit, flagged" else "FITS, NOT FLAGGED"))
	if #issues > 0 then
		table.insert(lines, "  issues: " .. table.concat(issues, "\n  "))
	end
	if #info > 0 then
		table.insert(lines, "  info (not judged): " .. table.concat(info, "\n  "))
	end
	return table.concat(lines, "\n")
end
table.insert(out, "ROOM (dressing room, phone sheet)")
table.insert(out, room())
-- ─── Class Kits (Release 2, K2: reports/v1/roblox-architect-class-kits.md section 8, amendment A4) ──────────────────────
-- The Shop's KitGrid and ChampionBundleRow and every ClassCard's ClassKitButton are saved hidden, so the runs above never
-- see them. kits() clones ShopPanel and ClassesPanel into fixed 772x332 and 844x332 content frames (judged) and the desk
-- frame (reported), shows the Kit section and the Kit buttons, gives the cards the cells and places MetaUI gives them
-- (Theme.ClassKits.Grid, and on a phone Theme.Phone.ShopPanel through the kit's UIKit.ApplyPhoneRows, the client's code),
-- lays each class card out as MetaUI does while its Kit button shows (the start-item row, its Kit frame, at
-- Theme.ClassKits.StartItemsWithKit; the button at its saved place), writes each card's real and longest copy (the
-- class's own Perk, its row's Desc), and checks at each size:
--  * every KitCard button (TryButton, GemButton), the bundle's BuyButton and every ClassKitButton is >= 44x44 px;
--  * nothing overlaps within a card: a KitCard's Icon, Title, Contents, ClassLine, TryButton and GemButton; on a class
--    card any two of its Icon, ClassName, Perk, Kit, BuyButton and ClassKitButton;
--  * every text on them is in a box >= 14 px tall and draws at 14 px or more: a fixed TextSize >= 14, or scaled text
--    whose UITextSizeConstraint floor is >= 14 and that fits (TextFits); on a class card that is the ClassKitButton's
--    label and all 8 Perks (judged at both phone sizes, reported at the desk).
-- Control: the Knight card with its GemButton moved onto its Title must be flagged as an overlap.
-- Perk control: every Perk at the K2 build's narrowed size, PerkWithKit (0.26, 0.42), must fail to fit for at least one
-- class at each phone size.
local function kits(): string
	local SG = game:GetService("StarterGui")
	local hub = SG:FindFirstChild("HubPanels")
	local shopSource = hub and hub:FindFirstChild("ShopPanel")
	local classSource = hub and hub:FindFirstChild("ClassesPanel")
	if not shopSource or not shopSource:FindFirstChild("KitGrid", true) or not classSource then
		return "kits: no Class Kit GUI under HubPanels (run ui/32)"
	end
	local META = Config.Meta
	local COPY = META.ClassKits.Copy
	local KIT = Theme.ClassKits
	local TEXT_MIN = Theme.Text.MinSize
	local TOUCH = 44
	local SLACK = 0.5
	local CARD_PARTS = { "Icon", "Title", "Contents", "ClassLine", "TryButton", "GemButton" }
	local CARD_BUTTONS = { "TryButton", "GemButton" }
	local CLASS_PARTS = { "Icon", "ClassName", "Perk", "Kit", "BuyButton", "ClassKitButton" }
	local OLD_PERK_WITH_KIT = UDim2.fromScale(0.26, 0.42) -- the K2 build's narrowed Perk: the Perk control
	if not KIT.StartItemsWithKit then
		return "kits: FAIL; Theme.ClassKits.StartItemsWithKit is missing (the Kit button's card layout)"
	end
	local host = newHost()
	local issues: { string } = {}
	local runs: { string } = {}
	local function issue(text: string)
		if #issues < 30 then
			table.insert(issues, text)
		end
	end
	local function rect(d: Instance, origin: Vector2)
		local g = d :: GuiObject
		local p = g.AbsolutePosition - origin
		return { x = p.X, y = p.Y, w = g.AbsoluteSize.X, h = g.AbsoluteSize.Y }
	end
	local function overlap(a, b): number
		local ox = math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
		local oy = math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
		return if ox > 1 and oy > 1 then math.min(ox, oy) else 0
	end
	-- A kit button draws its text on its Label; a ThickText is the label itself.
	local function write(node: Instance?, text: string)
		if node then
			UIKit.SetText(node:FindFirstChild("Label") or node, text)
		end
	end
	-- The longest line a Kit card or the sheet can show for this Kit's class.
	local function longestLine(pack: any): string
		local classId = pack.NeedsClass or (pack.OwnsClasses and pack.OwnsClasses[1])
		local row = classId and META.Classes.Rows[classId]
		if not row then
			return ""
		end
		local best = ""
		for _, format in { COPY.IncludesClass, COPY.OwnsClass, COPY.NeedsClass } do
			local line = string.format(format, row.Name)
			if #line > #best then
				best = line
			end
		end
		return best
	end
	local function itemName(pack: any, slot: string): string
		for _, id in pack.Owns or {} do
			local row = META.Cosmetics.Rows[id]
			if row and row.Slot == slot then
				return row.Name
			end
		end
		return ""
	end
	-- Every shown text under a node: its box, and the size it draws at.
	local minText = math.huge
	local function texts(node: Instance, where: string, origin: Vector2)
		for _, d in node:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.Visible then
				local box = rect(d, origin)
				local floor = if d.TextScaled
					then (function()
						local c = d:FindFirstChildOfClass("UITextSizeConstraint")
						return if c then c.MinTextSize else 1
					end)()
					else d.TextSize
				minText = math.min(minText, floor)
				if box.h < TEXT_MIN - SLACK or floor < TEXT_MIN then
					issue(string.format("%s text %.0f px box, floor %d: %s \"%s\"", where, box.h, floor, d.Name, d.Text))
				end
				if d:IsA("TextLabel") and not d.TextFits then
					issue(string.format("%s text does not fit (%.0fx%.0f): %s \"%s\"", where, box.w, box.h, d.Name, d.Text))
				end
			end
		end
	end
	-- A Perk is scaled text: it fits when TextFits holds at a UITextSizeConstraint floor >= 14 in a box >= 14 px tall.
	local function perkFits(perk: Instance, where: string, origin: Vector2, quiet: boolean): boolean
		if not perk:IsA("TextLabel") then
			if not quiet then
				issue(where .. " Perk is not a TextLabel")
			end
			return false
		end
		local box = rect(perk, origin)
		local c = perk:FindFirstChildOfClass("UITextSizeConstraint")
		local floor = if perk.TextScaled then (if c then c.MinTextSize else 1) else perk.TextSize
		local fits = perk.TextFits and floor >= TEXT_MIN and box.h >= TEXT_MIN - SLACK
		if not quiet then
			minText = math.min(minText, floor)
			if not fits then
				issue(string.format("%s Perk does not fit at %d px (%.0fx%.0f): \"%s\"", where, floor, box.w, box.h, perk.Text))
			end
		end
		return fits
	end
	local function touch(button: Instance?, where: string, origin: Vector2): string
		if not button then
			issue(where .. " missing")
			return "-"
		end
		local r = rect(button, origin)
		if r.w < TOUCH - SLACK or r.h < TOUCH - SLACK then
			issue(string.format("%s %.0fx%.0f < 44", where, r.w, r.h))
		end
		return string.format("%.0fx%.0f", r.w, r.h)
	end
	local function overlaps(card: Instance, parts: { string }, where: string, origin: Vector2): number
		local found = 0
		for i = 1, #parts do
			for j = i + 1, #parts do
				local a, b = card:FindFirstChild(parts[i]), card:FindFirstChild(parts[j])
				if a and b and (a :: GuiObject).Visible and (b :: GuiObject).Visible then
					local depth = overlap(rect(a, origin), rect(b, origin))
					if depth > 0 then
						found += 1
						issue(string.format("%s %s overlaps %s by %.0f px", where, parts[i], parts[j], depth))
					end
				end
			end
		end
		return found
	end
	local controlFlagged = false
	local perkControlFlagged = true -- each judged run must flag it
	local function run(label: string, w: number, h: number, phone: boolean, judged: boolean)
		local before = #issues
		local f = Instance.new("Frame")
		f.Name = label
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundTransparency = 1
		local shop = shopSource:Clone()
		shop.Visible = true
		shop.Parent = f
		local classes = classSource:Clone()
		classes.Visible = false
		classes.Parent = f
		local grid = shop:FindFirstChild("KitGrid", true)
		local layout = grid:FindFirstChildOfClass("UIGridLayout")
		local cells = if phone then KIT.Grid.Phone else KIT.Grid.Desk
		layout.CellSize = cells.CellSize
		layout:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = cells.Ratio
		if phone then
			UIKit.ApplyPhoneRows(shop, Theme.Phone.ShopPanel)
		end
		for _, name in { "KitsTitle", "KitGrid", "ChampionBundleRow" } do
			local x = shop:FindFirstChild(name, true)
			if x and x:IsA("GuiObject") then
				x.Visible = true
			end
		end
		for _, key in META.Products.ClassKitOrder do
			local pack = META.Products.Packs[key]
			local card = grid:FindFirstChild("KitCard_" .. pack.ClassId)
			if card then
				card.Visible = true
				write(card:FindFirstChild("Title"), pack.Name)
				write(card:FindFirstChild("Contents"), string.format(COPY.Contents, itemName(pack, "Outfit"), itemName(pack, "Title")))
				write(card:FindFirstChild("ClassLine"), longestLine(pack))
				write(card:FindFirstChild("TryButton"), COPY.TryOn)
				write(card:FindFirstChild("GemButton"), string.format(COPY.GemPrice, pack.GemPrice))
			end
		end
		f.Parent = host
		local origin = f.AbsolutePosition
		local cardsChecked, sample = 0, ""
		for _, key in META.Products.ClassKitOrder do
			local pack = META.Products.Packs[key]
			local card = grid:FindFirstChild("KitCard_" .. pack.ClassId)
			if not card then
				issue(label .. " KitCard_" .. pack.ClassId .. " missing")
				continue
			end
			cardsChecked += 1
			local where = label .. " KitCard_" .. pack.ClassId
			local sizes = {}
			for _, name in CARD_BUTTONS do
				table.insert(sizes, name .. " " .. touch(card:FindFirstChild(name), where .. "." .. name, origin))
			end
			overlaps(card, CARD_PARTS, where, origin)
			texts(card, where, origin)
			if pack.ClassId == "Knight" then
				local r = rect(card, origin)
				sample = string.format("KitCard %.0fx%.0f, %s", r.w, r.h, table.concat(sizes, ", "))
				-- The control: the Gems button dropped onto the Title must read as an overlap.
				local gem, title = card:FindFirstChild("GemButton"), card:FindFirstChild("Title")
				if judged and gem and title and not controlFlagged then
					local savedAnchor, savedPosition = gem.AnchorPoint, gem.Position
					gem.AnchorPoint, gem.Position = title.AnchorPoint, title.Position
					local quiet = #issues
					controlFlagged = overlap(rect(gem, origin), rect(title, origin)) > 0
					while #issues > quiet do
						table.remove(issues)
					end
					gem.AnchorPoint, gem.Position = savedAnchor, savedPosition
				end
			end
		end
		local champion = shop:FindFirstChild("ChampionBundleRow", true)
		local championButton = touch(champion and champion:FindFirstChild("BuyButton"), label .. " ChampionBundleRow.BuyButton", origin)
		if champion then
			texts(champion, label .. " ChampionBundleRow", origin)
		end
		-- The Classes hall with every Kit button showing its longer state, each card laid out as MetaUI lays it out then.
		shop.Visible = false
		classes.Visible = true
		local classCards, buttonSize, perksFit, perkControlFails = 0, "-", 0, 0
		for _, classId in META.Classes.Order do
			local card = classes:FindFirstChild("ClassCard_" .. classId, true)
			local button = card and card:FindFirstChild("ClassKitButton")
			if not card or not button then
				issue(label .. " ClassCard_" .. classId .. ".ClassKitButton missing")
				continue
			end
			classCards += 1
			button.Visible = true
			write(button, COPY.KitOwned)
			write(card:FindFirstChild("Perk"), META.Classes.Rows[classId].Desc)
			local startItems = card:FindFirstChild("Kit")
			if startItems and startItems:IsA("GuiObject") then
				startItems.Position = KIT.StartItemsWithKit.Position
				startItems.Size = KIT.StartItemsWithKit.Size
			end
		end
		for _, classId in META.Classes.Order do
			local card = classes:FindFirstChild("ClassCard_" .. classId, true)
			local button = card and card:FindFirstChild("ClassKitButton")
			if card and button then
				local where = label .. " ClassCard_" .. classId
				buttonSize = touch(button, where .. ".ClassKitButton", origin)
				overlaps(card, CLASS_PARTS, where, origin)
				texts(button, where .. ".ClassKitButton", origin)
				local perk = card:FindFirstChild("Perk")
				if perk and perk:IsA("GuiObject") then
					if perkFits(perk, where, origin, false) then
						perksFit += 1
					end
					-- The Perk control: the K2 build's narrowed Perk, measured and put back.
					local savedSize = perk.Size
					perk.Size = OLD_PERK_WITH_KIT
					if not perkFits(perk, where, origin, true) then
						perkControlFails += 1
					end
					perk.Size = savedSize
				else
					issue(where .. " Perk missing")
				end
			end
		end
		if judged and perkControlFails == 0 then
			perkControlFlagged = false
		end
		f:Destroy()
		local found = #issues - before
		if not judged and found > 0 then
			-- the desk run is reported, never judged: its lines move to the report
			for _ = 1, found do
				table.insert(runs, "  info: " .. table.remove(issues, before + 1))
			end
		end
		table.insert(runs, string.format("  %s%s: %d KitCards (%s), bundle BuyButton %s, %d ClassKitButtons (%s), Perks fit %d/%d (control: %d/%d do not fit), issues %d",
			label, if judged then "" else " (reported)", cardsChecked, sample, championButton, classCards, buttonSize,
			perksFit, classCards, perkControlFails, classCards, if judged then found else 0))
	end
	for _, size in PHONES do
		run(size[1], size[2], size[3], true, true)
	end
	run(DESK[1], DESK[2], DESK[3], false, false)
	host:Destroy()
	local pass = #issues == 0 and controlFlagged and perkControlFlagged
	local lines = { string.format("kits: %s; control (GemButton on Title) %s; Perk control (PerkWithKit 0.26x0.42) %s; smallest text floor %d px",
		if pass then "PASS" else "FAIL", if controlFlagged then "flagged" else "NOT FLAGGED",
		if perkControlFlagged then "flagged" else "NOT FLAGGED", minText) }
	for _, line in runs do
		table.insert(lines, line)
	end
	if #issues > 0 then
		table.insert(lines, "  issues: " .. table.concat(issues, "\n  "))
	end
	return table.concat(lines, "\n")
end
table.insert(out, "CLASS KITS (Shop KitGrid and ChampionBundleRow, ClassCard ClassKitButton)")
table.insert(out, kits())
kitFolder:Destroy()
return table.concat(out, "\n")
