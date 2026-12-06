assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 2, experience-designer labels pass (2026-10-13), replay file 9: two label boxes that clipped their
-- Drop 2 copy (reports/v2/59 ISSUES #1 and #2; architecture-v2-drop2 A12, buglist #19). The copy is unchanged; only boxes move.
--
-- 1. SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate (Client.Satchel clones it per crop and writes the texts). The text
--    column becomes one name line over a two-line bonus, so Copy.IndexBonus "Fill row: +{coins} coins" reads whole (14-15 px)
--    for all seven crops at 844x390, 667x375 and 1920x1080. The column is 3.5% wider (it starts 2.8 px right of the rarity
--    bar and ends 3.7 px left of the first card at 667x375). NameLabel sits on the bonus (Bottom aligned), the bonus hangs
--    under it (Top aligned), and the three-line block is centred in the row. A name too long for one line ends in an ellipsis
--    mid-word (SplitWord: "Peanut Pump..." at 667x375 only); every other crop name fits at all three sizes.
--
-- 2. StallGui.Stall.CartRoad. One line of Copy.StallNextCart "Fresh seeds coming" needs 144 px at 14 px; beside the road it
--    would leave the cart about 16 px of travel at 667x375. So the header gets two rows: the caption on one line above the
--    cart road, both right of the "Seed Stall" plate.
--    Client.Stall moves CartIcon by FIXED scales of CartRoad (ROAD_FROM 0.52, ROAD_SPAN 0.35, ROAD_Y 0.62: the icon's centre
--    runs from 52% to 87% of CartRoad's width, on its 62% line, once a second). It never reads Road. So CartRoad's box is
--    re-derived to make those numbers land on the new road, with no code change:
--      - CartRoad is the road row: 0.0756 of the Stall's height (the cart 17-24 px tall), its top 0.1017 down, and it now
--        spans from the panel's left edge (invisible, Active false, under the title plate's ZIndex 6) to 0.9709 wide;
--      - Road (the dashes) runs from the cart's left edge at p = 0 (0.52 - half a cart = 0.4899) to its centre at p = 1 (0.87);
--      - StallMark (the bag) is centred on the cart's right edge at p = 1 (0.9001), so the arriving cart covers half of it;
--      - NextLabel hangs above the road row (Y -1.1336 to -0.3135 of CartRoad), starting where CartRoad started before.
--    The cart's travel is 131 px at 667x375 (was 69). CartIcon itself (Size, AnchorPoint, pieces) is untouched.
--
-- One execute_luau call, Edit. Guarded and idempotent: it refuses a place that is not Giant Pumpkin, skips a property that
-- already has its new value, and stops on a property that holds neither the old nor the new value. Names, Text, Visible,
-- Image, fonts, colours, ZIndex and every modifier stay as they were. Run after v2-d2-01..08.
local SG = game:GetService("StarterGui")
local row = SG.SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate
local road = SG.StallGui.Stall.CartRoad
local U = UDim2.new
type Change = { inst: Instance, prop: string, old: any, new: any }
local CHANGES: { Change } = {
	{ inst = row.NameLabel, prop = "Position", old = U(0.024336, 0, 0.066667, 0), new = U(0.0175, 0, 0.06, 0) },
	{ inst = row.NameLabel, prop = "Size", old = U(0.190265, 0, 0.5, 0), new = U(0.1972, 0, 0.32, 0) },
	{ inst = row.NameLabel, prop = "TextYAlignment", old = Enum.TextYAlignment.Center, new = Enum.TextYAlignment.Bottom },
	{ inst = row.NameLabel, prop = "TextTruncate", old = Enum.TextTruncate.None, new = Enum.TextTruncate.SplitWord },
	{ inst = row.BonusLabel, prop = "Position", old = U(0.024336, 0, 0.6, 0), new = U(0.0175, 0, 0.4, 0) },
	{ inst = row.BonusLabel, prop = "Size", old = U(0.190265, 0, 0.3, 0), new = U(0.1972, 0, 0.56, 0) },
	{ inst = row.BonusLabel, prop = "TextYAlignment", old = Enum.TextYAlignment.Center, new = Enum.TextYAlignment.Top },
	{ inst = road, prop = "Position", old = U(0.40099, 0, 0.034884, 0), new = U(0, 0, 0.1017, 0) },
	{ inst = road, prop = "Size", old = U(0.509901, 0, 0.100775, 0), new = U(0.9709, 0, 0.0756, 0) },
	{ inst = road.NextLabel, prop = "Position", old = U(0, 2, 0.5, 1), new = U(0.413, 2, -0.7236, 0) },
	{ inst = road.NextLabel, prop = "Size", old = U(0.42, 0, 0.615385, 0), new = U(0.4097, 0, 0.8201, 0) },
	{ inst = road.Road, prop = "Position", old = U(0.44, 0, 0.62, 0), new = U(0.4899, 0, 0.62, 0) },
	{ inst = road.Road, prop = "Size", old = U(0.43, 0, 0.153846, 0), new = U(0.3801, 0, 0.2, 0) },
	{ inst = road.StallMark, prop = "Position", old = U(0.95, 0, 0.45, 0), new = U(0.9001, 0, 0.28, 0) },
}
local function same(a: any, b: any): boolean
	if typeof(a) == "UDim2" and typeof(b) == "UDim2" then
		return math.abs(a.X.Scale - b.X.Scale) < 1e-4
			and a.X.Offset == b.X.Offset
			and math.abs(a.Y.Scale - b.Y.Scale) < 1e-4
			and a.Y.Offset == b.Y.Offset
	end
	return a == b
end
-- the pieces this file relies on and never changes
assert(row.NameLabel:IsA("TextLabel") and row.BonusLabel:IsA("TextLabel"), "RowTemplate labels missing")
assert(road.NextLabel:IsA("TextLabel") and road.NextLabel.AnchorPoint == Vector2.new(0, 0.5), "NextLabel anchor changed")
assert(road.CartIcon.AnchorPoint.X == 0.5 and math.abs(road.CartIcon.Size.Y.Scale - 0.916667) < 1e-4, "CartIcon changed")
assert(same(road.StallMark.Size, U(0, 0, 1.05, 0)), "StallMark size changed")
-- check every property first, so a surprise stops the file before anything is written
for _, c in CHANGES do
	local now = (c.inst :: any)[c.prop]
	assert(same(now, c.new) or same(now, c.old), c.inst.Name .. "." .. c.prop .. " is neither the old nor the new value: " .. tostring(now))
end
local log = {}
for _, c in CHANGES do
	local inst = c.inst :: any
	local label = inst.Name .. "." .. c.prop
	if same(inst[c.prop], c.new) then
		table.insert(log, label .. ": already " .. tostring(c.new))
	else
		inst[c.prop] = c.new
		table.insert(log, label .. ": " .. tostring(c.old) .. " -> " .. tostring(c.new))
	end
end
return "v2-d2-09-labels:\n" .. table.concat(log, "\n")
