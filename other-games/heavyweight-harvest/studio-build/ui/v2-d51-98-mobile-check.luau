assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243): the mobile arithmetic check (read-only for the place).
-- Device rigs in CoreGui (not saved, not replicated, destroyed at the end): 844x390 (notch 47 a side, home bar 21), 667x375,
-- 1920x1080; each holds a Safe frame the size of the CoreUISafeInsets area with clones of the 5.1 GUIs and of what stays on
-- screen in a round (the purse, the bag button, the event chip, Leave, the BigButton), filled with the worst-case copy. It
-- measures in device px: every new element inside the safe area and under the 58 px band; the pull's pieces (Panel in the Pull
-- layout, the Dial, the BigButton, Leave) and the kite's (Panel in the Kite layout with its GustCue, the Slider with its Cue,
-- Leave) clear of each other and of the purse, the bag button and the event chip; the Dial and the kite card clear of the real
-- touch jump button (70 px at W-95, H-90); targets 44 px or more; TextFits on every filled label (14 px or more under the
-- UITextSizeConstraints); the bubble in mode Kite (GameButton + LookButton) and with the CheerButton and the Ride glyph; the Fair
-- Card at four holes (the Size4 attributes applied) with five tiles: the hole sizes, the Games canvas against its content, every
-- tile and its Show me whole in the window's height; the compact card and the punch card at four.
-- Then the world GUIs, adorned to their real parts (nothing in the Map changes): SignGui_pull on PullSign, SignGui_kite on
-- KiteSign, and Patch1's re-laid RailFront with all four slots, five pennants and three stars each: TextFits and sizes in studs.
-- Registers _G.XD51Check (run it again with `return _G.XD51Check()`; v2-d51-99-kit-clear removes it) and runs it once.
local function run(): string
	local CoreGui = game:GetService("CoreGui")
	local SG = game:GetService("StarterGui")
	local RS = game:GetService("ReplicatedStorage")
	local old = CoreGui:FindFirstChild("ZZ_XD51MobileCheck")
	if old then
		old:Destroy()
	end
	local root = Instance.new("ScreenGui")
	root.Name = "ZZ_XD51MobileCheck"
	root.IgnoreGuiInset = true
	root.DisplayOrder = 1000
	root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	root.Parent = CoreGui
	type Device = { name: string, w: number, h: number, l: number, r: number, t: number, b: number, phone: boolean }
	local DEVICES: { Device } = {
		{ name = "844x390", w = 844, h = 390, l = 47, r = 47, t = 58, b = 21, phone = true },
		{ name = "667x375", w = 667, h = 375, l = 0, r = 0, t = 58, b = 0, phone = true },
		{ name = "1920x1080", w = 1920, h = 1080, l = 0, r = 0, t = 58, b = 0, phone = false },
	}
	local out: { string } = {}
	local issues = 0
	local function note(ok: boolean, text: string)
		if not ok then
			issues += 1
			table.insert(out, "  FAIL " .. text)
		end
	end
	type Rect = { x0: number, y0: number, x1: number, y1: number }
	local function hits(a: Rect, b: Rect): boolean
		return a.x0 < b.x1 - 0.5 and a.x1 > b.x0 + 0.5 and a.y0 < b.y1 - 0.5 and a.y1 > b.y0 + 0.5
	end
	local function fmt(r: Rect): string
		return string.format("x %.0f-%.0f y %.0f-%.0f (%.0fx%.0f)", r.x0, r.x1, r.y0, r.y1, r.x1 - r.x0, r.y1 - r.y0)
	end
	local function apply(panel: GuiObject, layout: Instance)
		panel.AnchorPoint = layout:GetAttribute("PanelAnchor")
		panel.Position = layout:GetAttribute("PanelPosition")
		panel.Size = layout:GetAttribute("PanelSize")
		;(panel:FindFirstChild("Aspect") :: UIAspectRatioConstraint).AspectRatio = layout:GetAttribute("PanelAspect")
		local bounds = panel:FindFirstChild("Bounds") :: UISizeConstraint
		bounds.MinSize = layout:GetAttribute("PanelMinSize")
		bounds.MaxSize = layout:GetAttribute("PanelMaxSize")
		local header = layout:GetAttribute("ShowsHeader") == true
		for _, n in { "Portrait", "Title", "Line" } do
			(panel:FindFirstChild(n) :: GuiObject).Visible = header
		end
		for _, c in panel:GetChildren() do
			if c:IsA("Frame") and c:GetAttribute("PanelAnchor") ~= nil then
				c.Visible = c == layout
			end
		end
	end
	local function find(parent: Instance, path: { string }): Instance
		local cur: Instance = parent
		for _, n in path do
			cur = cur:FindFirstChild(n) :: Instance
			assert(cur, "missing " .. n .. " under " .. parent:GetFullName())
		end
		return cur
	end
	local function setText(parent: Instance, path: { string }, text: string)
		(find(parent, path) :: TextLabel).Text = text
	end
	local function applyHoles(rootFrame: Instance, n: number)
		for _, d in rootFrame:GetDescendants() do
			local s = d:GetAttribute("Size" .. n)
			if typeof(s) == "UDim2" then
				(d :: GuiObject).Size = s
			end
			local p = d:GetAttribute("Position" .. n)
			if typeof(p) == "UDim2" then
				(d :: GuiObject).Position = p
			end
		end
	end
	type Rig = { d: Device, dev: Frame, el: { [string]: GuiObject } }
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
		local function safeFrame(name: string): Frame
			local s = Instance.new("Frame")
			s.Name = name
			s.BackgroundTransparency = 1
			s.Position = UDim2.fromOffset(d.l, d.t)
			s.Size = UDim2.fromOffset(d.w - d.l - d.r, d.h - d.t - d.b)
			s.Parent = dev
			return s
		end
		local el: { [string]: GuiObject } = {}
		local function put(name: string, src: Instance, layer: Frame): GuiObject
			local c = src:Clone() :: GuiObject
			c.Visible = true
			c.Parent = layer
			el[name] = c
			return c
		end
		-- what stays on screen in a round (the chip and the round marker step aside)
		local hud = safeFrame("LayerHud")
		put("Purse", SG.HudGui.Purse, hud)
		put("BagButton", SG.HudGui.BagButton, hud)
		put("EventChip", SG.HudGui.EventChip, hud)
		-- the pull: the measure card in the Pull layout, the Dial (stall shown), the BigButton, Leave
		local pullL = safeFrame("LayerPull")
		local pp = put("PullPanel", SG.GameGui.Panel, pullL)
		apply(pp, find(pp, { "Pull" }))
		setText(pp, { "Pull", "FeetLabel" }, "150 ft")
		setText(pp, { "Pull", "PullLabel" }, "Pull 3 of 3 · 3 pumpkins")
		setText(pp, { "Pull", "GoalLabel" }, "Pennant: pull 3 pumpkins")
		local dial = put("Dial", SG.GameGui.Dial, pullL)
		;(find(dial, { "Stall" }) :: GuiObject).Visible = true
		put("BigButton", SG.GameGui.BigButton, pullL)
		put("LeaveP", SG.GameGui.LeaveButton, pullL)
		-- the kite: the card in the Kite layout with the GustCue, the Slider with its Cue, Leave
		local kiteL = safeFrame("LayerKite")
		local kp = put("KitePanel", SG.GameGui.Panel, kiteL)
		apply(kp, find(kp, { "Kite" }))
		setText(kp, { "Kite", "HeightLabel" }, "535 ft")
		setText(kp, { "Kite", "TimeLabel" }, "0:45 left")
		setText(kp, { "Kite", "GoalLabel" }, "Pennant: 400 ft")
		local gust = find(kp, { "Kite", "GustCue" }) :: GuiObject
		gust.Visible = true
		el.GustCue = gust
		local slider = put("Slider", SG.GameGui.Slider, kiteL)
		local cue = find(slider, { "Cue" }) :: GuiObject
		cue.Visible = true
		setText(cue, { "Label" }, "Fly!")
		el.Cue = cue
		el.Thumb = find(slider, { "Thumb" }) :: GuiObject
		put("LeaveK", SG.GameGui.LeaveButton, kiteL)
		-- the pull's and the kite's goal lines in their other words (the punch still open)
		local pp2L = safeFrame("LayerPull2")
		local pp2 = put("PullPanel2", SG.GameGui.Panel, pp2L)
		apply(pp2, find(pp2, { "Pull" }))
		setText(pp2, { "Pull", "FeetLabel" }, "50 ft")
		setText(pp2, { "Pull", "PullLabel" }, "Pull 1 of 3 · 1 pumpkin")
		setText(pp2, { "Pull", "GoalLabel" }, "A full pull for a punch")
		local kp2L = safeFrame("LayerKite2")
		local kp2 = put("KitePanel2", SG.GameGui.Panel, kp2L)
		apply(kp2, find(kp2, { "Kite" }))
		setText(kp2, { "Kite", "HeightLabel" }, "0 ft")
		setText(kp2, { "Kite", "TimeLabel" }, "0:09 left")
		setText(kp2, { "Kite", "GoalLabel" }, "100 ft for a punch")
		-- the bubble: mode Kite (GameButton + LookButton), the CheerButton alone, the PropButton with the Ride glyph
		local function bubble(name: string, shown: { [string]: string }, width: number): GuiObject
			local layer = safeFrame("Layer" .. name)
			local b = put(name, SG.ActionGui.Bubble, layer)
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromScale(0.5, 0.5)
			;(b:FindFirstChildOfClass("UIAspectRatioConstraint") :: UIAspectRatioConstraint).AspectRatio = (width + 20) / 96
			for _, c in (b:FindFirstChild("Buttons") :: Instance):GetChildren() do
				if c:IsA("GuiButton") then
					c.Visible = shown[c.Name] ~= nil
					if shown[c.Name] then
						(c:FindFirstChild("Label") :: TextLabel).Text = shown[c.Name]
						el[name .. "." .. c.Name] = c
					end
				end
			end
			return b
		end
		local bk = bubble("BubbleKite", { GameButton = "Fly", LookButton = "Look" }, 228 + 6 + 84)
		setText(bk, { "Buttons", "GameButton", "StatusLabel" }, "Punched today · best 535 ft")
		bubble("BubbleCheer", { CheerButton = "Cheer" }, 58)
		local br = bubble("BubbleRide", { PropButton = "Ride" }, 58)
		for _, g in (find(br, { "Buttons", "PropButton", "Glyphs" })):GetChildren() do
			if g:IsA("GuiObject") then
				g.Visible = g.Name == "Ride"
			end
		end
		local bp = bubble("BubblePull", { GameButton = "Pull" }, 228)
		setText(bp, { "Buttons", "GameButton", "StatusLabel" }, "Punched today · best 150 ft")
		-- the Fair Card at four holes, five tiles
		local cardL = safeFrame("LayerCard")
		local cp = put("CardPanel", SG.CardGui.Panel, cardL)
		applyHoles(cp, 4)
		for i = 1, 4 do
			(find(cp, { "Holes", "Hole" .. i }) :: GuiObject).Visible = true
		end
		for _, t in (find(cp, { "Games" })):GetChildren() do
			if t:IsA("GuiObject") then
				t.Visible = true
			end
		end
		setText(cp, { "Games", "Tile_pull", "StatusLabel" }, "Punched · 150 ft")
		setText(cp, { "Games", "Tile_kite", "StatusLabel" }, "Punched · 535 ft")
		local punchL = safeFrame("LayerPunch")
		local pu = put("Punch", SG.CardGui.Punch, punchL)
		applyHoles(pu, 4)
		for i = 1, 4 do
			(find(pu, { "Holes", "Hole" .. i }) :: GuiObject).Visible = true
		end
		setText(pu, { "Title" }, "Your Fair Card! 1 of 4")
		setText(pu, { "Line" }, "Guess the Weight")
		local satL = safeFrame("LayerSatchel")
		local sat = put("Satchel", SG.SatchelGui.Satchel, satL)
		local pages = find(sat, { "Pages" })
		for _, p in pages:GetChildren() do
			if p:IsA("GuiObject") then
				p.Visible = p.Name == "RibbonsPage"
			end
		end
		local page = find(pages, { "RibbonsPage" })
		for _, d2 in page:GetDescendants() do
			if d2:GetAttribute("CardPosition") then
				(d2 :: GuiObject).Position = d2:GetAttribute("CardPosition")
				;(d2 :: GuiObject).Size = d2:GetAttribute("CardSize")
			end
			if d2:GetAttribute("CardVisible") == false then
				(d2 :: GuiObject).Visible = false
			end
		end
		local fc = find(page, { "FairCard" }) :: GuiObject
		fc.Visible = true
		applyHoles(fc, 4)
		for i = 1, 4 do
			(find(fc, { "Holes", "Hole" .. i }) :: GuiObject).Visible = true
		end
		el.FairCard = fc
		table.insert(rigs, { d = d, dev = dev, el = el })
	end
	for _ = 1, 5 do
		task.wait()
	end
	local function rectOf(g: GuiObject, dev: Frame): Rect
		local o = dev.AbsolutePosition
		local p, s = g.AbsolutePosition, g.AbsoluteSize
		return { x0 = p.X - o.X, y0 = p.Y - o.Y, x1 = p.X + s.X - o.X, y1 = p.Y + s.Y - o.Y }
	end
	local function shownIn(g: Instance, stop: Instance): boolean
		local cur: Instance? = g
		while cur and cur ~= stop do
			if cur:IsA("GuiObject") and not cur.Visible then
				return false
			end
			cur = cur.Parent
		end
		return true
	end
	local function short(g: Instance): string
		return g:GetFullName():match("ZZ_XD51MobileCheck%.[^%.]+%.[^%.]+%.(.+)$") or g.Name
	end
	for _, rig in rigs do
		local d, dev, el = rig.d, rig.dev, rig.el
		table.insert(out, string.format("DEVICE %s%s", d.name, if d.phone then " (phone)" else ""))
		local safeR: Rect = { x0 = d.l, y0 = d.t, x1 = d.w - d.r, y1 = d.h - d.b }
		local jump: Rect? = if d.phone then { x0 = d.w - 95, y0 = d.h - 90, x1 = d.w - 25, y1 = d.h - 20 } else nil
		local R: { [string]: Rect } = {}
		for name, g in el do
			R[name] = rectOf(g, dev)
		end
		for _, name in { "PullPanel", "Dial", "BigButton", "KitePanel", "GustCue", "Slider", "Thumb", "Cue", "LeaveK", "Purse", "BagButton", "EventChip" } do
			table.insert(out, string.format("  %-10s %s", name, fmt(R[name])))
		end
		-- 1. inside the safe area and under the band
		for _, name in { "PullPanel", "Dial", "KitePanel", "GustCue", "Thumb", "Cue", "PullPanel2", "KitePanel2" } do
			local r = R[name]
			note(r.x0 >= safeR.x0 - 0.5 and r.x1 <= safeR.x1 + 0.5 and r.y0 >= safeR.y0 - 0.5 and r.y1 <= safeR.y1 + 0.5, name .. " outside the safe area: " .. fmt(r))
			note(r.y0 >= 58 - 0.5, name .. " reaches into the top 58 px band")
		end
		-- the thumb at both ends of its travel stays inside the safe area
		local slider = el.Slider
		local travel = R.Slider
		local thumbH = R.Thumb.y1 - R.Thumb.y0
		note(travel.y0 - thumbH / 2 >= safeR.y0 - 0.5 and travel.y1 + thumbH / 2 <= safeR.y1 + 0.5,
			string.format("Thumb leaves the safe area at a travel end: travel y %.0f-%.0f, thumb %.0f", travel.y0, travel.y1, thumbH))
		local thumbTop: Rect = { x0 = R.Thumb.x0, x1 = R.Thumb.x1, y0 = travel.y0 - thumbH / 2, y1 = travel.y0 + thumbH / 2 }
		local thumbBottom: Rect = { x0 = R.Thumb.x0, x1 = R.Thumb.x1, y0 = travel.y1 - thumbH / 2, y1 = travel.y1 + thumbH / 2 }
		local track = rectOf(slider:FindFirstChild("Track") :: GuiObject, dev)
		-- 2. clear of each other and of what stays on screen
		local function clear(a: string, ar: Rect, bs: { string })
			for _, b in bs do
				note(not hits(ar, R[b]), string.format("%s overlaps %s: %s vs %s", a, b, fmt(ar), fmt(R[b])))
			end
		end
		local stay = { "Purse", "BagButton", "EventChip" }
		clear("PullPanel", R.PullPanel, { "Purse", "BagButton", "EventChip", "LeaveP", "Dial", "BigButton" })
		clear("Dial", R.Dial, { "Purse", "BagButton", "EventChip", "LeaveP", "BigButton" })
		clear("KitePanel", R.KitePanel, { "Purse", "BagButton", "EventChip", "LeaveK", "Slider", "Cue" })
		clear("GustCue", R.GustCue, { "Purse", "BagButton", "EventChip", "LeaveK", "Slider", "Cue" })
		clear("Track", track, { "Purse", "BagButton", "EventChip", "LeaveK", "KitePanel", "GustCue" })
		clear("ThumbTop", thumbTop, stay)
		clear("ThumbBottom", thumbBottom, stay)
		clear("Cue", R.Cue, stay)
		if jump then
			for _, name in { "Dial", "KitePanel", "PullPanel", "GustCue", "Cue" } do
				note(not hits(R[name], jump), name .. " covers the touch jump button: " .. fmt(R[name]))
			end
			table.insert(out, string.format("  jump %s; Track %s (the kite round hides the jump button); thumb top %s bottom %s", fmt(jump), fmt(track), fmt(thumbTop), fmt(thumbBottom)))
		end
		-- 3. targets and text under each new element
		local roots = { el.PullPanel, el.PullPanel2, el.Dial, el.KitePanel, el.KitePanel2, el.Slider, el["BubbleKite.GameButton"], el["BubbleKite.LookButton"],
			el["BubbleCheer.CheerButton"], el["BubbleRide.PropButton"], el["BubblePull.GameButton"], el.CardPanel, el.Punch, el.FairCard }
		local small, unfit, checked = 0, 0, 0
		for _, r0 in roots do
			local list = r0:GetDescendants()
			table.insert(list, r0)
			for _, g in list do
				if not g:IsA("GuiObject") or not shownIn(g, dev) then
					continue
				end
				if g:IsA("GuiButton") then
					local s = g.AbsoluteSize
					if s.X < 43.5 or s.Y < 43.5 then
						small += 1
						note(false, string.format("target %s is %.0fx%.0f", short(g), s.X, s.Y))
					end
				elseif g:IsA("TextLabel") and g.Text ~= "" then
					checked += 1
					if not g.TextFits then
						unfit += 1
						note(false, string.format("text %q does not fit in %s (%.0fx%.0f, bounds %.0fx%.0f)", g.Text, short(g), g.AbsoluteSize.X, g.AbsoluteSize.Y, g.TextBounds.X, g.TextBounds.Y))
					end
				end
			end
		end
		table.insert(out, string.format("  %d labels checked, %d do not fit; %d targets under 44 px", checked, unfit, small))
		-- 4. the bubble in mode Kite on screen
		local bk = rectOf(el.BubbleKite, dev)
		note(bk.x1 - bk.x0 <= safeR.x1 - safeR.x0, "the Kite bubble is wider than the safe area: " .. fmt(bk))
		table.insert(out, string.format("  bubble Kite %s; GameButton %s; LookButton %s; CheerButton %s; PropButton(Ride) %s", fmt(bk), fmt(R["BubbleKite.GameButton"]),
			fmt(R["BubbleKite.LookButton"]), fmt(R["BubbleCheer.CheerButton"]), fmt(R["BubbleRide.PropButton"])))
		-- 5. the dial's drawing in px
		local dialEl = el.Dial
		local tick = (dialEl:FindFirstChild("Ticks") :: Instance):FindFirstChild("Tick20") :: GuiObject
		local bar = ((dialEl:FindFirstChild("Needle") :: Instance):FindFirstChild("Bar")) :: GuiObject
		table.insert(out, string.format("  Dial %.0fx%.0f; a tick %.1fx%.1f px; the needle bar %.1fx%.1f px", R.Dial.x1 - R.Dial.x0, R.Dial.y1 - R.Dial.y0,
			tick.AbsoluteSize.X, tick.AbsoluteSize.Y, bar.AbsoluteSize.X, bar.AbsoluteSize.Y))
		-- 6. the Fair Card at four: holes, the five tiles in the sideways list
		local cp = el.CardPanel
		local games = cp:FindFirstChild("Games") :: ScrollingFrame
		local tiles = {}
		local content = 0
		local list = games:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		for _, t in games:GetChildren() do
			if t:IsA("GuiObject") and t.Visible then
				table.insert(tiles, t)
			end
		end
		table.sort(tiles, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		for i, t in tiles do
			content += t.AbsoluteSize.X + (if i > 1 then list.Padding.Offset else 0)
		end
		local window = games.AbsoluteWindowSize
		note(games.AbsoluteCanvasSize.X >= content - 0.5, string.format("Games canvas %.0f is shorter than its five tiles %.0f", games.AbsoluteCanvasSize.X, content))
		for _, t in tiles do
			local show = t:FindFirstChild("ShowMe") :: GuiObject
			local tr, sr = rectOf(t, dev), rectOf(show, dev)
			local gr = rectOf(games, dev)
			note(tr.y0 >= gr.y0 - 0.5 and tr.y1 <= gr.y1 + 0.5, string.format("%s is cut by the window's height: %s in %s", t.Name, fmt(tr), fmt(gr)))
			note(sr.y1 <= gr.y1 + 0.5, string.format("%s.ShowMe is cut at the bottom: %s", t.Name, fmt(sr)))
		end
		local h1 = (cp:FindFirstChild("Holes") :: Instance):FindFirstChild("Hole1") :: GuiObject
		local h4 = (cp:FindFirstChild("Holes") :: Instance):FindFirstChild("Hole4") :: GuiObject
		local holesR = rectOf(cp:FindFirstChild("Holes") :: GuiObject, dev)
		note(rectOf(h4, dev).x1 <= holesR.x1 + 0.5, "the card's Hole4 runs past its Holes frame")
		local ph4 = ((el.Punch:FindFirstChild("Holes") :: Instance):FindFirstChild("Hole4")) :: GuiObject
		local fh4 = ((el.FairCard:FindFirstChild("Holes") :: Instance):FindFirstChild("Hole4")) :: GuiObject
		note(rectOf(ph4, dev).x1 <= rectOf(el.Punch:FindFirstChild("Holes") :: GuiObject, dev).x1 + 0.5, "the punch card's Hole4 runs past its Holes frame")
		note(rectOf(fh4, dev).x1 <= rectOf(el.FairCard:FindFirstChild("Holes") :: GuiObject, dev).x1 + 0.5, "the compact card's Hole4 runs past its Holes frame")
		table.insert(out, string.format("  card holes %.0f px (Hole4 %.0f); punch holes %.0f px; compact holes %.0f px; tiles %.0fx%.0f; Games window %.0fx%.0f canvas %.0f content %.0f: %.1f tiles in view",
			h1.AbsoluteSize.X, h4.AbsoluteSize.X, ph4.AbsoluteSize.X, fh4.AbsoluteSize.X, tiles[1].AbsoluteSize.X, tiles[1].AbsoluteSize.Y, window.X, window.Y,
			games.AbsoluteCanvasSize.X, content, window.X / (tiles[1].AbsoluteSize.X + list.Padding.Offset)))
	end
	-- the world GUIs on their parts (adornee clones in CoreGui)
	local map = workspace.Map
	local ui = RS.Assets.Ui
	local world = {}
	local function adorn(template: Instance, part: BasePart): SurfaceGui
		local g = template:Clone() :: SurfaceGui
		g.Enabled = true
		g.Adornee = part
		g.Parent = root
		table.insert(world, g)
		return g
	end
	local pullSign = map.Countryside.Near.PullLanes.PullSign
	local kiteSign = map.Countryside.Middle.KiteHill.KiteSign
	local sp = adorn(ui.SignGui_pull, pullSign)
	sp.Featured.Visible = true
	local sk = adorn(ui.SignGui_kite, kiteSign)
	sk.TodayLabel.Text = "Today's best here: MegaWeighWonder_2012 · 535 ft"
	local board = map.Patches.Patch1.Gate.RibbonRail.RailBoard
	local rail = adorn(board.RailFront, board)
	for _, n in { "Ribbon", "First", "Second", "Third" } do
		local slot = rail.Items[n]
		slot.Visible = true
		slot.Picture.Image = "rbxassetid://" .. 86355589236929
		slot.CountLabel.Visible = n ~= "Ribbon"
		slot.CountLabel.Text = "×99"
	end
	rail.Pennants.Visible = true
	for _, p in rail.Pennants:GetChildren() do
		if p.Name:match("^Pennant_") then
			p.Flag.Visible = true
			for i = 1, 3 do
				p["Star" .. i].Visible = true
			end
		end
	end
	for _ = 1, 5 do
		task.wait()
	end
	local function studsOf(g: SurfaceGui, px: number): number
		return px / g.PixelsPerStud
	end
	for _, g in world do
		local unfit, checked = 0, 0
		for _, d in g:GetDescendants() do
			if d:IsA("TextLabel") and d.Text ~= "" and shownIn(d, g) then
				checked += 1
				if not d.TextFits then
					unfit += 1
					note(false, string.format("%s: %q does not fit in %s (%.0fx%.0f, bounds %.0fx%.0f)", g.Name, d.Text, d.Name, d.AbsoluteSize.X, d.AbsoluteSize.Y, d.TextBounds.X, d.TextBounds.Y))
				end
				local tall = studsOf(g, if d.TextScaled then d.TextBounds.Y else d.TextSize)
				note(tall >= 0.3 - 0.005, string.format("%s: %q is %.2f studs tall (under 0.30)", g.Name, d.Text, tall))
			end
		end
		table.insert(out, string.format("WORLD %s on %s: %d labels, %d do not fit", g.Name, (g.Adornee :: Instance).Name, checked, unfit))
	end
	local fl = rail.Pennants.Pennant_guess
	table.insert(out, string.format("WORLD rail: slot %.0fx%.0f px, picture %.0f px (%.2f studs), count badge %.0fx%.0f; Pennants %.0fx%.0f; flag %.0fx%.0f px (%.2f studs); stars %.0f/%.0f/%.0f px",
		rail.Items.First.AbsoluteSize.X, rail.Items.First.AbsoluteSize.Y, rail.Items.First.Picture.AbsoluteSize.X, studsOf(rail, rail.Items.First.Picture.AbsoluteSize.X),
		rail.Items.First.CountLabel.AbsoluteSize.X, rail.Items.First.CountLabel.AbsoluteSize.Y, rail.Pennants.AbsoluteSize.X, rail.Pennants.AbsoluteSize.Y,
		fl.AbsoluteSize.X, fl.AbsoluteSize.Y, studsOf(rail, fl.AbsoluteSize.Y), fl.Star1.AbsoluteSize.X, fl.Star2.AbsoluteSize.X, fl.Star3.AbsoluteSize.X))
	-- the rail's items and pennants never meet, and every pennant sits inside the board
	local railOrigin = rail.Items.AbsolutePosition
	local itemsRight = 0
	for _, n in { "Ribbon", "First", "Second", "Third" } do
		local s = rail.Items[n]
		itemsRight = math.max(itemsRight, s.AbsolutePosition.X + s.AbsoluteSize.X - railOrigin.X)
	end
	local pennantsLeft = rail.Pennants.AbsolutePosition.X - railOrigin.X
	note(itemsRight <= pennantsLeft + 0.5, string.format("rail: the slots reach %.0f px, the pennants start at %.0f", itemsRight, pennantsLeft))
	for _, p in rail.Pennants:GetChildren() do
		if p:IsA("GuiObject") and p.Name:match("^Pennant_") then
			local x0, x1 = p.AbsolutePosition.X - railOrigin.X, p.AbsolutePosition.X + p.AbsoluteSize.X - railOrigin.X
			local y0, y1 = p.AbsolutePosition.Y - railOrigin.Y, p.AbsolutePosition.Y + p.AbsoluteSize.Y - railOrigin.Y
			note(x0 >= -0.5 and x1 <= 400.5 and y0 >= -0.5 and y1 <= 100.5, string.format("rail: %s at x %.0f-%.0f y %.0f-%.0f leaves the board", p.Name, x0, x1, y0, y1))
		end
	end
	root:Destroy()
	table.insert(out, 1, string.format("v2-d51-98-mobile-check: %d problem(s)", issues))
	return table.concat(out, "\n")
end
(_G :: any).XD51Check = run
return run()
