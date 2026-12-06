assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 5 (READ ONLY): buglist #16 (b), the WideShot retune - where would each candidate camera put the LED wall, the deck front and the things that must stay in frame?
-- Run through execute_luau (Edit). Writes nothing; the real Arena.WideShot is NOT changed by this run (see the report: the spec'd framing crops the outer booths and the Wings at 16:9).
-- Projection: camera space from CFrame.lookAt(pos, target); forward = -z; ndcX = x / (forward * tan(fov/2) * aspect); ndcY = y / (forward * tan(fov/2)); frame y = 0.5 - 0.5 * ndcY (0 = top, 1 = bottom).
-- Vertical FOV is what Roblox uses by default, so frame y is the same at 16:9 and 844x390; only the horizontal extent differs. |ndcX| > 1 means outside the frame.
-- "Must stay in frame" = every corner of: all BaseParts of Booth1 and Booth8 that show (Transparency < 1, or a visible Decal / Texture) plus every CrowdPit card (all 18 fan slots show in the WideShot),
-- every Wings part (the headline turns the WingLights gold) and the HeadlineScreen ends. Points behind the camera are reported as out of frame.
local Balance = require(game:GetService("ReplicatedStorage").Shared.Config.Balance)
local FOV = Balance.Camera.WideFov
local arena = workspace.Map.Arena
local screen, deck, wide = arena.HeadlineScreen, arena.StageDeck, arena.WideShot

local function corners(part)
	local out = {}
	local s = part.Size / 2
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			for sz = -1, 1, 2 do
				out[#out + 1] = part.CFrame:PointToWorldSpace(Vector3.new(sx * s.X, sy * s.Y, sz * s.Z))
			end
		end
	end
	return out
end
local function shows(part)
	if part.Transparency < 1 then
		return true
	end
	for _, c in ipairs(part:GetChildren()) do
		if (c:IsA("Decal") or c:IsA("Texture")) and c.Transparency < 1 then
			return true
		end
	end
	return false
end

-- point sets (world space), from the real parts
local wallTop = Vector3.new(0, screen.Position.Y + screen.Size.Y / 2, screen.Position.Z + screen.Size.Z / 2)
local wallBottom = Vector3.new(0, screen.Position.Y - screen.Size.Y / 2, screen.Position.Z + screen.Size.Z / 2)
local deckFront = Vector3.new(0, deck.Position.Y + deck.Size.Y / 2, deck.Position.Z + deck.Size.Z / 2) -- top front edge
local sets = { wall = {}, wings = {}, boothEnds = {} }
for _, p in ipairs(corners(screen)) do
	table.insert(sets.wall, { p, "HeadlineScreen" })
end
for _, d in ipairs(workspace.Map.Wings:GetDescendants()) do
	if d:IsA("BasePart") then
		for _, p in ipairs(corners(d)) do
			table.insert(sets.wings, { p, d:GetFullName():gsub("^Workspace%.Map%.Wings%.", "") })
		end
	end
end
local fanCards = { 0, 0 }
for k, i in ipairs({ 1, 8 }) do
	local booth = workspace.Map.Booths["Booth" .. i]
	for _, d in ipairs(booth:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "AnchorRoot" and (shows(d) or d.Parent.Name == "CrowdPit") and d.Parent.Name ~= "CrowdField" then
			if d.Parent.Name == "CrowdPit" then
				fanCards[k] += 1
			end
			for _, p in ipairs(corners(d)) do
				table.insert(sets.boothEnds, { p, "Booth" .. i .. "." .. d:GetFullName():gsub("^Workspace%.Map%.Booths%.Booth%d%.", "") })
			end
		end
	end
end

local CAMERAS = {
	{ "CURRENT (built: lookAt((0,30,100),(0,16,-40)))", wide.Position, Vector3.new(0, 16, -40) },
	{ "SPEC (wall .25..45, deck front .62; solved for WideFov 60)", Vector3.new(0, 49.5454, 52.4752), Vector3.new(0, 6.5276, -40) },
	{ "NO-CROP best (all booths + Wings in frame, deck front .62)", Vector3.new(0, 41, 82.5), Vector3.new(0, 14.2475, -40) },
}
local ASPECTS = { { "16:9", 16 / 9 }, { "844x390", 844 / 390 } }
local out = { string.format("WideFov %s, wall y %.1f..%.1f at z %.1f, deck front top edge (y %.1f, z %.1f); fan cards Booth1 %d, Booth8 %d", tostring(FOV), wallBottom.Y, wallTop.Y, wallTop.Z, deckFront.Y, deckFront.Z, fanCards[1], fanCards[2]) }
for _, cam in ipairs(CAMERAS) do
	local cf = CFrame.lookAt(cam[2], cam[3])
	local pitch = math.deg(math.asin(-cf.LookVector.Y))
	out[#out + 1] = string.format("%s  pos %s  pitch %.2f deg down", cam[1], tostring(cam[2]), pitch)
	local t = math.tan(math.rad(FOV) / 2)
	local function view(p)
		local o = cf:PointToObjectSpace(p)
		local fwd = -o.Z
		return o.X / (fwd * t), o.Y / (fwd * t), fwd -- ndcX per unit aspect, ndcY, forward
	end
	local _, nyTop = view(wallTop)
	local _, nyBot = view(wallBottom)
	local _, nyDeck = view(deckFront)
	out[#out + 1] = string.format("   frame y: wall %.3f..%.3f (height %.3f) | deck front %.3f", 0.5 - 0.5 * nyTop, 0.5 - 0.5 * nyBot, (0.5 - 0.5 * nyBot) - (0.5 - 0.5 * nyTop), 0.5 - 0.5 * nyDeck)
	for _, asp in ipairs(ASPECTS) do
		local line = {}
		for _, name in ipairs({ "wall", "wings", "boothEnds" }) do
			local worst, worstName, outside, total = 0, "", 0, 0
			for _, pn in ipairs(sets[name]) do
				local nx, _, fwd = view(pn[1])
				local m = fwd > 0 and math.abs(nx) / asp[2] or math.huge
				total += 1
				if m > 1 then
					outside += 1
				end
				if m > worst then
					worst, worstName = m, pn[2]
				end
			end
			line[#line + 1] = string.format("%s max|ndcX| %.3f (%d of %d corners outside; worst %s)", name, worst, outside, total, worstName)
		end
		out[#out + 1] = "   " .. asp[1] .. ": " .. table.concat(line, " | ")
	end
end
return table.concat(out, "\n")
