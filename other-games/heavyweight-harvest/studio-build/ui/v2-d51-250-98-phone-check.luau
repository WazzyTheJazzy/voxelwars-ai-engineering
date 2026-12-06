assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), file 98: the phone check of the screens the finisher touched (read-only for
-- the place; the rigs are in CoreGui and gone at the end of each device). For 844x390 (notch 47 a side, home bar 21), 667x375, 640x360
-- and 568x320 it clones the Fair Card (five tiles), the Index (every crop, the real "Fill row: +n coins", five-digit weights, "Next year"),
-- the Gift page (Day n, the amounts, the tabs), WeighIn (SkipHint and the worst banners), the bubble (every word label) and the punch
-- card at four holes, fills the worst words and reads TextFits on every visible label (14 px or more under the UITextSizeConstraints).
-- Result on 2026-10-26 after chunks 01-07: 844x390 and 667x375 129 of 129 fit; 640x360 2 misfits ("Peanut Pumpkin" 86.8 of 88 px, and the
-- Index header's sample "Harvest Festival", whose real word is "Festival"); 568x320 (below the contract) many.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local Content = require(game.ReplicatedStorage.Shared.Config.Content)
local Balance = require(game.ReplicatedStorage.Shared.Config.Balance)
local old = CoreGui:FindFirstChild("ZZ_UI250Rig")
if old then old:Destroy() end
local function commas(n: number): string
	local s = tostring(math.floor(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if r:sub(1, 1) == "," then r = r:sub(2) end
	return r
end
local DEVICES = {
	{ name = "844x390", w = 844, h = 390, l = 47, r = 47, t = 58, b = 21 },
	{ name = "667x375", w = 667, h = 375, l = 0, r = 0, t = 58, b = 0 },
	{ name = "640x360", w = 640, h = 360, l = 0, r = 0, t = 58, b = 0 },
	{ name = "568x320", w = 568, h = 320, l = 0, r = 0, t = 58, b = 0 },
}
local summary = {}
for _, d in ipairs(DEVICES) do
	local root = Instance.new("ScreenGui")
	root.Name = "ZZ_UI250Rig"
	root.IgnoreGuiInset = true
	root.DisplayOrder = 1000
	root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	root.Parent = CoreGui
	local function layer(name: string, full: boolean?): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.BackgroundTransparency = 1
		if full then
			f.Size = UDim2.fromOffset(d.w, d.h)
		else
			f.Position = UDim2.fromOffset(d.l, d.t)
			f.Size = UDim2.fromOffset(d.w - d.l - d.r, d.h - d.t - d.b)
		end
		f.Parent = root
		return f
	end
	local checked, bad = 0, {}
	local function check(l: TextLabel, tag: string)
		if not l.Visible then return end
		checked += 1
		if not l.TextFits then
			table.insert(bad, string.format("%s %q(b%.0fx%.0f lbl %.1fx%.1f)", tag, l.Text, l.TextBounds.X, l.TextBounds.Y, l.AbsoluteSize.X, l.AbsoluteSize.Y))
		end
	end
	-- the Fair Card tiles
	local card = SG.CardGui.Panel:Clone()
	card.Visible = true
	card.Parent = layer("Card")
	for _, n in ipairs({ "Tile_pull", "Tile_kite" }) do card.Games[n].Visible = true end
	card.Games.Tile_regatta.StatusLabel.Text = "Punched · 41.2 s"
	-- the Index
	local satL = layer("SatIndex")
	local sat = SG.SatchelGui.Satchel:Clone()
	sat.Visible = true
	sat.Parent = satL
	for _, pgf in ipairs(sat.Pages:GetChildren()) do if pgf:IsA("GuiObject") then pgf.Visible = (pgf.Name == "IndexPage") end end
	local list = sat.Pages.IndexPage.Rows
	local tpl = list.RowTemplate
	for i, crop in ipairs(Content.Crops) do
		local row = tpl:Clone()
		row.Name = "Row_" .. crop.id
		row.LayoutOrder = i
		row.Visible = true
		row.NameLabel.Text = crop.displayName
		row.BonusLabel.Text = "Fill row: +" .. commas(crop.seedPrice * Balance.Index.RowRewardMultiplier) .. " coins"
		for _, col in ipairs({ "plain", "frosted", "golden", "moonlit" }) do
			row["Card_" .. col].LbsLabel.Text = "12,345 lbs"
			row["Card_" .. col].LbsLabel.Visible = true
			row["Card_" .. col].NotYet.Visible = false
		end
		row.Card_jack.LbsLabel.Visible = false
		row.Card_jack.NotYet.Text = "Next year"
		row.Card_jack.NotYet.Visible = true
		row.Parent = list
	end
	tpl.Visible = false
	sat.Pages.IndexPage.FoundLabel.Text = "9 of 32 found"
	-- the Gift page and the tabs
	local gl = layer("SatGift")
	local sat2 = SG.SatchelGui.Satchel:Clone()
	sat2.Visible = true
	sat2.Parent = gl
	for _, pgf in ipairs(sat2.Pages:GetChildren()) do if pgf:IsA("GuiObject") then pgf.Visible = (pgf.Name == "GiftPage") end end
	for n = 1, 7 do
		local tile = sat2.Pages.GiftPage.Tiles["Tile" .. n]
		tile.DayLabel.Text = "Day " .. n
		tile.AmountLabel.Text = ({ "150", "×2", "2,500", "×2", "10,000", "×1", "×1" })[n]
	end
	-- WeighIn
	local wl = layer("WeighIn", true)
	local wi = SG.MomentGui.WeighIn:Clone()
	wi.Visible = true
	wi.RibbonBanner.Visible = true
	wi.CardBanner.Visible = true
	wi.SkipHint.Visible = true
	wi.Parent = wl
	-- the bubble
	local bl = layer("Bubble")
	local bub = SG.ActionGui.Bubble:Clone()
	bub.Visible = true
	for _, c in ipairs(bub.Buttons:GetChildren()) do if c:IsA("GuiObject") then c.Visible = true end end
	bub.Parent = bl
	-- the punch card at four holes
	local pl = layer("Punch")
	local pu = SG.CardGui.Punch:Clone()
	pu.Visible = true
	pu.Parent = pl
	for i = 1, 4 do pu.Holes["Hole" .. i].Visible = true pu.Holes["Hole" .. i].Size = pu.Holes["Hole" .. i]:GetAttribute("Size4") end
	pu.Size = pu:GetAttribute("Size4")
	pu.Title.Text = "Punch! 4 of 4"
	pu.Line.Text = "Guess the Weight"
	task.wait(0.35)
	for _, t in ipairs(card.Games:GetChildren()) do
		if t:IsA("Frame") and t.Visible then check(t.NameLabel, t.Name .. ".Name") check(t.StatusLabel, t.Name .. ".Status") end
	end
	for _, row in ipairs(list:GetChildren()) do
		if row:IsA("Frame") and row.Visible and row.Name ~= "RowTemplate" then
			check(row.NameLabel, row.Name .. ".Name")
			check(row.BonusLabel, row.Name .. ".Bonus")
			for _, col in ipairs({ "plain", "frosted", "golden", "moonlit", "jack" }) do
				check(row["Card_" .. col].LbsLabel, row.Name .. "." .. col .. ".lbs")
				check(row["Card_" .. col].NotYet, row.Name .. "." .. col .. ".notyet")
			end
		end
	end
	for _, c in ipairs(sat.Pages.IndexPage.Header:GetChildren()) do if c:IsA("TextLabel") then check(c, "IndexHeader." .. c.Name) end end
	check(sat.Pages.IndexPage.FoundLabel, "FoundLabel")
	for n = 1, 7 do
		local tile = sat2.Pages.GiftPage.Tiles["Tile" .. n]
		check(tile.DayLabel, "Gift" .. n .. ".Day")
		check(tile.AmountLabel, "Gift" .. n .. ".Amount")
	end
	for _, tb in ipairs(sat2.Tabs:GetChildren()) do if tb:IsA("TextButton") then check(tb.Label, "Tab." .. tb.Name) end end
	wi.RibbonBanner.DetailLabel.Text = "22,000 lbs · +22,000 coins"
	wi.CardBanner.TitleLabel.Text = "Jack-o'-Lantern Atlantic Giant!"
	wi.CardBanner.DetailLabel.Text = "5× coins · new in your Index"
	task.wait(0.2)
	for _, n in ipairs({ "RibbonBanner", "CardBanner" }) do
		check(wi[n].TitleLabel, n .. ".Title")
		check(wi[n].DetailLabel, n .. ".Detail")
	end
	check(wi.SkipHint, "SkipHint")
	for _, btn in ipairs(bub.Buttons:GetChildren()) do
		if btn:IsA("GuiObject") and btn:FindFirstChild("Label") and btn.Name ~= "TendButton" and btn.Name ~= "GameButton" then
			local l = btn.Label
			if l.Text ~= "" then check(l, "Bubble." .. btn.Name) end
		end
	end
	check(pu.Title, "Punch.Title")
	check(pu.Line, "Punch.Line")
	table.insert(summary, string.format("== %s: %d labels checked, %d misfits | punch hole4 %.1f px | SkipHint text area %.1f px%s", d.name, checked, #bad, pu.Holes.Hole4.AbsoluteSize.X, wi.SkipHint.AbsoluteSize.Y - 6,
		#bad > 0 and ("\n     " .. table.concat(bad, "\n     ")) or ""))
	root:Destroy()
end
return table.concat(summary, "\n")
