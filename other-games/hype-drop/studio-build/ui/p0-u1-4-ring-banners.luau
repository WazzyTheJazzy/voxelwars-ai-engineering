assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 4: the ring, the two hero banners, the gear dot.
-- 1. BeatRing: a NightInk halo behind the ring. The target ring is Chrome white (Palette.ChromeWhite)
--    and vanishes over a white drop frame, and the approach rings are thin violet. The ring's own
--    box gets a circle UICorner and a centred NightInk UIStroke "Halo" (drawn under TargetRing,
--    ApproachRing and PatternTicks, which are children), so the white ring has a dark inner edge
--    and a thin dark outer edge on any frame. Only the Frame's look changes: its Size and Position
--    (written by Hud every frame), Visible and Active are untouched.
-- 2. The two approach rings: Stroke Thickness 2 -> 3, the target ring's weight, so the cue that closes
--    onto it reads on a phone. Their Stroke Color and Transparency and Scale are Hud's at run time.
-- 3. DropBanner (your drop) takes the PerfectGold accent and HeadlineBanner (the whole crowd) the
--    LaserCyan accent, the CROWD meter's colour: text and a 2 px stroke. Hud writes only their Text,
--    Position and Visible.
-- 4. GearButton.Dot: a NightInk 2 px outline so the gold dot separates from the button's violet
--    stroke it overlaps. Its Visible is Hud's.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Palette = Content.Palette
local NIGHT_INK = Color3.fromHex(Palette.NightInk)
local GOLD = Color3.fromHex(Palette.PerfectGold)
local CYAN = Color3.fromHex(Palette.LaserCyan)

local HALO_THICKNESS = 9 -- centred on the ring's edge: about 4.5 px inside it, 1.5 px beyond the white
local HALO_TRANSPARENCY = 0.4
local APPROACH_THICKNESS = 3
local ACCENT_THICKNESS = 2
local DOT_OUTLINE_THICKNESS = 2

local hud = StarterGui.DropGui.Hud
local out = {}

-- 1. The halo.
local ring = hud.BeatRing
local corner = ring:FindFirstChildOfClass("UICorner")
if corner == nil then
	corner = Instance.new("UICorner")
	corner.Name = "Corner"
	corner.Parent = ring
end
corner.CornerRadius = UDim.new(0.5, 0)
local halo = ring:FindFirstChild("Halo")
if halo == nil then
	halo = Instance.new("UIStroke")
	halo.Name = "Halo"
	halo.Parent = ring
end
assert(halo:IsA("UIStroke"), "BeatRing.Halo is not a UIStroke")
halo.Color = NIGHT_INK
halo.Thickness = HALO_THICKNESS
halo.Transparency = HALO_TRANSPARENCY
halo.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
local positioned = pcall(function()
	halo.BorderStrokePosition = Enum.BorderStrokePosition.Center
end)
table.insert(out, string.format("BeatRing Halo color=%s th=%g tr=%g mode=%s position=%s (set ok=%s) corner=%s", halo.Color:ToHex(), halo.Thickness, halo.Transparency, halo.ApplyStrokeMode.Name, tostring((halo :: any).BorderStrokePosition), tostring(positioned), tostring(corner.CornerRadius)))

-- 2. The approach rings.
for _, name in { "Ring1", "Ring2" } do
	local stroke = ring.ApproachRing[name]:FindFirstChildOfClass("UIStroke")
	assert(stroke, "ApproachRing." .. name .. " has no UIStroke")
	stroke.Thickness = APPROACH_THICKNESS
	table.insert(out, string.format("ApproachRing.%s Stroke th=%g color=%s", name, stroke.Thickness, stroke.Color:ToHex()))
end

-- 3. The hero banners.
for _, row in { { "DropBanner", GOLD }, { "HeadlineBanner", CYAN } } do
	local banner = hud[row[1]] :: TextLabel
	local stroke = banner:FindFirstChildOfClass("UIStroke")
	assert(stroke, row[1] .. " has no UIStroke")
	banner.TextColor3 = row[2]
	stroke.Color = row[2]
	stroke.Thickness = ACCENT_THICKNESS
	table.insert(out, string.format("%s text=%s stroke=%s/%g Text=%q Visible=%s", row[1], banner.TextColor3:ToHex(), stroke.Color:ToHex(), stroke.Thickness, banner.Text, tostring(banner.Visible)))
end

-- 4. The gear dot.
local dot = hud.GearButton.Dot
local outline = dot:FindFirstChildOfClass("UIStroke")
if outline == nil then
	outline = Instance.new("UIStroke")
	outline.Name = "Stroke"
	outline.Parent = dot
end
outline.Color = NIGHT_INK
outline.Thickness = DOT_OUTLINE_THICKNESS
outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
table.insert(out, string.format("GearButton.Dot Stroke color=%s th=%g Visible=%s", outline.Color:ToHex(), outline.Thickness, tostring(dot.Visible)))
return table.concat(out, "\n")
