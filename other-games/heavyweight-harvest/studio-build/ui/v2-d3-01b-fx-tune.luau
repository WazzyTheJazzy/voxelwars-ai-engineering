assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-01b-fx-tune.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit; run after 01)
-- Tune after the Edit look (reports/v2/83-design-captures): the smoke read as a faint haze against the bright sky and would vanish from the patches
-- 120+ studs away; the rings read only from right above the duck. Both stay soft and keep their rates (B8: chimney 2/s, ripples 1/s a duck).
local fx = game:GetService("ReplicatedStorage").Assets.Fx
local function ns(points: { { number } }): NumberSequence
	local keys = {}
	for _, p in points do
		table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0))
	end
	return NumberSequence.new(keys)
end
local smoke = fx.ChimneySmoke.Smoke
smoke.Size = ns({ { 0, 0.9, 0.1 }, { 0.45, 2.4, 0.2 }, { 1, 3.6, 0.3 } })
smoke.Transparency = ns({ { 0, 1 }, { 0.1, 0.38 }, { 0.6, 0.62 }, { 1, 1 } })
smoke.Color = ColorSequence.new(Color3.fromHex("#d2cbbf"), Color3.fromHex("#b3aca1"))
local ring = fx.PondRipple.Ring
ring.Transparency = ns({ { 0, 0.7 }, { 0.15, 0.22 }, { 1, 1 } })
return string.format("v2-d3-01b: smoke rate %d, size %s; ring rate %d, transparency %s", smoke.Rate, tostring(smoke.Size), ring.Rate, tostring(ring.Transparency))
