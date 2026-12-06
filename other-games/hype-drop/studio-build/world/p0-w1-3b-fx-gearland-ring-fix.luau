assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 3b: patch for chunk 3 (already folded into chunk 3). The viewport test (chunks 13) showed that GearLand's SpreadAngle (180, 0) with
-- EmissionDirection Front makes a VERTICAL ring in the YZ plane (from above: one straight line along Z). SpreadAngle (0, 180) makes the flat horizontal ring the dust ring needs
-- (from above: a disc; from the side: one thin horizontal line). Patches only that property, in place, so nothing that already cloned the template is disturbed.
-- Run through execute_luau (Edit). Idempotent.
local e = game:GetService("ReplicatedStorage").Assets.Fx.GearLand.DustRing
e.SpreadAngle = Vector2.new(0, 180)
return string.format("Fx.GearLand.DustRing SpreadAngle %s EmissionDirection %s Enabled %s Rate %g BurstCount %s", tostring(e.SpreadAngle), tostring(e.EmissionDirection), tostring(e.Enabled), e.Rate, tostring(e:GetAttribute("BurstCount")))
