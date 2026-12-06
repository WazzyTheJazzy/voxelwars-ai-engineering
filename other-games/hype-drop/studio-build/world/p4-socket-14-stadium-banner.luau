assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 follow-up, chunk 14: adds ONE Part, BannerPanel, to ServerStorage.Templates.Venues.stadium (nothing else in the template or the place is touched).
-- Why: the imported stadium.Shell banner has only thin, stretched UV islands, so its paint is smeared (diagonal seam, washed-out upper-left half); a retexture keeps the UVs.
-- BannerPanel hides it: a thin SmoothPlastic Part with Color 28,18,54 (the image background) holding Decal "Banner" (rbxassetid://121345486595023, a 1024 x 688 equaliser)
-- on its Back face (+Z for an unrotated Part).
-- Measured by chunk 14a (EditableMesh ray casts on the template's Shell, template frame): the banner is a flat plane, its front-most point at z -0.764 (part-local z_native
-- 0.021..0.031, spread 0.010); the opening inside the frame runs x -8.38..+8.38 and y 1.42..12.36 (16.76 x 10.94, aspect 1.532 against the image's 1.488, so the decal stretches
-- 3 %); the bezel lips stand only 0.06-0.07 (sides), 0.08 (bottom) and 0.15-0.21 (top) in front of the plane; the two grille lamp plates stand 1.26 in front of it at |x| 7.05..8.38,
-- y 11.1..12.4 (they hide the panel's top corners, which is intended).
-- Panel: 16.90 x 11.00 x 0.02, centre (0, 6.89, -0.734): the opening plus about 0.05 under each bezel lip so no sliver of smeared paint shows; the back face is 0.02 and the front face
-- 0.04 in front of the banner plane (z -0.744 and -0.724), so no coincident surfaces; the front face stays 0.02-0.03 behind the side lips (0.06-0.07 in front of the plane).
-- Run through execute_luau (Edit). Idempotent: rebuilds only BannerPanel.
local ServerStorage = game:GetService("ServerStorage")
local tpl = ServerStorage.Templates.Venues.stadium
local old = tpl:FindFirstChild("BannerPanel")
if old then old:Destroy() end

local PLANE_Z = tpl.Shell.CFrame:PointToWorldSpace(Vector3.new(0, 0, 0.021)).Z -- front-most point of the banner plane in the template frame (-0.764)
local BACK_OFFSET, FRONT_OFFSET = 0.02, 0.04
local THICK = FRONT_OFFSET - BACK_OFFSET

local panel = Instance.new("Part")
panel.Name = "BannerPanel"
panel.Size = Vector3.new(16.90, 11.00, THICK)
panel.CFrame = CFrame.new(0, 6.89, PLANE_Z + (BACK_OFFSET + FRONT_OFFSET) / 2) -- unrotated: its Back face is +Z
panel.Material = Enum.Material.SmoothPlastic
panel.Color = Color3.fromRGB(28, 18, 54)
panel.Anchored = true
panel.CanCollide = false
panel.CanQuery = false
panel.CanTouch = false
panel.CastShadow = false

local decal = Instance.new("Decal")
decal.Name = "Banner"
decal.Texture = "rbxassetid://121345486595023"
decal.Face = Enum.NormalId.Back
decal.Parent = panel

panel.Parent = tpl
return string.format("BannerPanel size (%.3f, %.3f, %.3f) pos (%.3f, %.3f, %.3f); stadium BaseParts now %d",
	panel.Size.X, panel.Size.Y, panel.Size.Z, panel.Position.X, panel.Position.Y, panel.Position.Z,
	(function() local n = 0 for _, d in ipairs(tpl:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end return n end)())
