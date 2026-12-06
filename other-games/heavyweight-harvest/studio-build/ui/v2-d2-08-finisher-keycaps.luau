-- Giant Pumpkin v2 Drop 2, ui-designer finisher pass (2026-10-13), replay file 8: the only property change of the pass.
-- The eight key-cap hints of the action bubble (ActionGui.Bubble.Buttons.<Button>.KeyHint) move up to one common height on the
-- disc's left rim, so no cap sits on a price/gain tag, a coin icon or a neighbour's tag any more (report 54 ISSUE #1 and the
-- NewPlot cap over its coin). Position Y scale only; X offset -6 stays; Visible, Text, ZIndex, Size, AnchorPoint untouched.
--   before: Plant/Weigh/NewPlot/Treat/FindSeeds 0.4617, Water/Boost/Stall 0.3641
--   after:  all eight 0.2195 (18 px at the 82 px design button height: below the Boost count badge, above the tag band at 0.5242)
-- One execute_luau call, Edit. Guarded and idempotent: it refuses a place that is not Giant Pumpkin, and skips a cap that is
-- already at the new height. Run after v2-d2-01..07.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local NEW_Y = 0.2195
local OLD_Y: { [string]: number } = {
	PlantButton = 0.4617, WaterButton = 0.3641, BoostButton = 0.3641, WeighButton = 0.4617,
	NewPlotButton = 0.4617, TreatButton = 0.4617, StallButton = 0.3641, FindSeedsButton = 0.4617,
}
local buttons = game.StarterGui.ActionGui.Bubble.Buttons
local log = {}
for name, oldY in OLD_Y do
	local hint = buttons[name]:FindFirstChild("KeyHint")
	assert(hint and hint:IsA("TextLabel"), "missing KeyHint on " .. name)
	local at = hint.Position
	assert(at.X.Scale == 0 and at.X.Offset == -6 and at.Y.Offset == 0, "unexpected KeyHint position on " .. name)
	if math.abs(at.Y.Scale - NEW_Y) < 1e-5 then
		table.insert(log, name .. ": already " .. NEW_Y)
	else
		assert(math.abs(at.Y.Scale - oldY) < 1e-4, "KeyHint on " .. name .. " is neither the old nor the new height")
		hint.Position = UDim2.new(0, -6, NEW_Y, 0)
		table.insert(log, string.format("%s: %.4f -> %.4f", name, oldY, NEW_Y))
	end
end
return "v2-d2-08-finisher-keycaps:\n" .. table.concat(log, "\n")
