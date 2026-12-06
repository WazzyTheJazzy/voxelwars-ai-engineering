assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 04: SatchelGui...RibbonsPage.FairCard (Visible
-- false: holes, the printed prize, Open card; no countdown) and the page's second layout as attributes on its existing rows.
-- Rest* = today's Position/Size (kept exactly); Card* = the layout while the compact card shows (the ladder and rosettes keep
-- full width at 14 px+ labels; the two section titles step out: CardVisible false). Needs v2-d5-00-kit.
local K = _G.XDKit
assert(K, "run v2-d5-00-kit.luau first")
local C, F = K.C, K.F
local page = game:GetService("StarterGui").SatchelGui.Satchel.Pages.RibbonsPage
assert(page:FindFirstChild("FairCard") == nil, "FairCard already exists")
local card = K.frame("FairCard", nil, { Position = UDim2.fromScale(0.012, 0.015), Size = UDim2.fromScale(0.976, 0.235), Visible = false, ZIndex = 5 })
local face = K.frame("Face", card, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 5 })
K.corner(face, 0, 8)
K.stroke(face, 2, C.red)
local holes = K.frame("Holes", card, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.012, 0.5), Size = UDim2.fromScale(0.29, 0.86), ZIndex = 6 })
K.list(holes, "Horizontal", UDim.new(0.04, 0), "Left", "Center")
for i, key in { "Game_guess", "Game_regatta", "Game_ducks" } do
	local h = K.hole("Hole" .. i, holes, key, 6)
	h.Size = UDim2.fromScale(0.29, 0)
	h.LayoutOrder = i
	h.Picture.Visible = i <= 2
	h.Empty.Visible = i > 2
end
K.label("TitleLabel", card, "Fair Card", F.LG, 14, 18, { Position = UDim2.fromScale(0.32, 0.08), Size = UDim2.fromScale(0.4, 0.42),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, TextColor3 = C.red, ZIndex = 6 })
K.label("PrizeLabel", card, "Full card: 3 Lumina seeds", F.NH, 14, 15, { Position = UDim2.fromScale(0.32, 0.52), Size = UDim2.fromScale(0.42, 0.4),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6 })
K.pill("OpenButton", card, "Open card", C.cream, C.ink, false, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(0.99, 0.5), Size = UDim2.fromScale(0.25, 0.96), ZIndex = 6 })
local CARD = {
	Ladder = { UDim2.fromScale(0.012, 0.265), UDim2.fromScale(0.976, 0.285) },
	Rosettes = { UDim2.fromScale(0.012, 0.565), UDim2.fromScale(0.976, 0.285) },
	Heaviest = { UDim2.fromScale(0.012, 0.862), UDim2.fromScale(0.976, 0.123) },
}
for name, v in CARD do
	local row = page[name] :: GuiObject
	row:SetAttribute("RestPosition", row.Position)
	row:SetAttribute("RestSize", row.Size)
	row:SetAttribute("CardPosition", v[1])
	row:SetAttribute("CardSize", v[2])
end
for _, name in { "BestTitle", "ContestTitle" } do
	page[name]:SetAttribute("CardVisible", false)
end
card.Parent = page
return "RibbonsPage.FairCard " .. #card:GetDescendants() .. " desc, Visible " .. tostring(card.Visible) .. "; card layout attributes on Ladder, Rosettes, Heaviest, BestTitle, ContestTitle"
