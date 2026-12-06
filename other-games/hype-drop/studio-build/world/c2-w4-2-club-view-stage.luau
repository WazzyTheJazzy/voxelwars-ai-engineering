assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 2: stage the Club view of Booth4's nameplate on a TEMPORARY clone and measure what hides the labels.
-- Run through execute_luau (Edit). Run twice: once BEFORE the PlateGui inset (c2-w4-3) and once AFTER it. Idempotent: the clone is rebuilt from the real Booth4 each run.
-- Everything it makes lives in Workspace.WB4_TempStage (outside Workspace.Map, +2000 studs east of the arena, every tag stripped so nothing can find it by tag);
-- c2-w4-4 destroys it and puts the Studio camera back. The folder also stashes the camera as found (attributes CamCFrame / CamFocus / CamFov / CamType).
-- Staged exactly as StageService would: Backdrop = Templates.Venues.club pivoted at (cx, Stage.DeckTopY 4, Stage.VenuePivotZ -42); gear = Templates.Gear.confetti
-- (CannonL / CannonR) pivoted to AnchorRoot.Anchor_confetti.WorldCFrame. Plate texts are Club-state samples (a 12-char name, "Club", 5-digit fans, 2-digit trophies).
-- Occlusion: for sample points on the plate's Back face (where PlateGui draws) the segment camera -> point is tested against every visible part's oriented box
-- (exact for boxes, conservative for meshes: CanQuery is false on the cannons, so a Raycast could not see them). Camera = the clone's CameraPoint, Fov 50.
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local TextService = game:GetService("TextService")

local STAGE = "WB4_TempStage"
local OFFSET = Vector3.new(2000, 0, 0)
local BOOTH_FOV = 50 -- Balance.Camera.Fov
local DECK_TOP_Y, VENUE_PIVOT_Z = 4, -42 -- Balance.Stage
local CANVAS_W, CANVAS_H = 800, 200 -- PlateGui canvas in px (8 x 2 studs at 100 px per stud)
local TEXT = {
	NameLabel = "DJ_Player123",
	VenueLabel = "Club",
	FansLabel = utf8.char(0x1F465) .. " 12,345",
	TrophyLabel = utf8.char(0x1F3C6) .. " 99",
}
local LABELS = { "NameLabel", "VenueLabel", "FansLabel", "TrophyLabel" }

local stage = workspace:FindFirstChild(STAGE)
if not stage then
	stage = Instance.new("Folder")
	stage.Name = STAGE
	local c = workspace.CurrentCamera
	stage:SetAttribute("CamCFrame", c.CFrame)
	stage:SetAttribute("CamFocus", c.Focus)
	stage:SetAttribute("CamFov", c.FieldOfView)
	stage:SetAttribute("CamType", c.CameraType.Name)
	stage.Parent = workspace
end
local old = stage:FindFirstChild("Booth4_ClubStage")
if old then
	old:Destroy()
end

local function stripTags(inst)
	for _, t in ipairs(CollectionService:GetTags(inst)) do
		CollectionService:RemoveTag(inst, t)
	end
end
local function stripAll(root)
	stripTags(root)
	for _, d in ipairs(root:GetDescendants()) do
		stripTags(d)
	end
end

local clone = workspace.Map.Booths.Booth4:Clone()
clone.Name = "Booth4_ClubStage"
stripAll(clone)
local gui = clone.NamePlate.PlateGui
for name, text in pairs(TEXT) do
	gui[name].Text = text
end
clone.Parent = stage
clone:PivotTo(clone:GetPivot() + OFFSET)

local root = clone.AnchorRoot
local oldBackdrop = clone:FindFirstChild("Backdrop")
if oldBackdrop then
	oldBackdrop:Destroy()
end
local backdrop = ServerStorage.Templates.Venues.club:Clone()
backdrop.Name = "Backdrop"
backdrop:PivotTo(CFrame.new(root.Position.X, DECK_TOP_Y, VENUE_PIVOT_Z))
backdrop:SetAttribute("VenueId", "club")
stripAll(backdrop)
backdrop.Parent = clone

local function addGear(id)
	local att = root:FindFirstChild("Anchor_" .. id)
	local g = ServerStorage.Templates.Gear[id]:Clone()
	g:PivotTo(att.WorldCFrame)
	stripAll(g)
	g.Parent = clone.Gear
	return g
end
addGear("confetti")

local plate = clone.NamePlate
local camPoint = clone.CameraPoint
local camPos = camPoint.Position
local faceZ = plate.Position.Z + plate.Size.Z / 2

local function visible(part)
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

local function segmentHitsBox(a, b, part)
	local cf = part.CFrame
	local o = cf:PointToObjectSpace(a)
	local d = cf:PointToObjectSpace(b) - o
	local h = part.Size * 0.5
	local t0, t1 = 0, 1
	for _, ax in ipairs({ "X", "Y", "Z" }) do
		local oa, da, ha = o[ax], d[ax], h[ax]
		if math.abs(da) < 1e-9 then
			if math.abs(oa) > ha then
				return false
			end
		else
			local u, v = (-ha - oa) / da, (ha - oa) / da
			if u > v then
				u, v = v, u
			end
			if u > t0 then
				t0 = u
			end
			if v < t1 then
				t1 = v
			end
			if t0 > t1 then
				return false
			end
		end
	end
	return true
end

local function measure(label)
	local p = Instance.new("GetTextBoundsParams")
	p.Text = label.Text
	p.Font = label.FontFace
	p.Size = label.TextSize
	p.Width = 100000
	p.RichText = false
	return TextService:GetTextBoundsAsync(p)
end

local function analyse(tag)
	local occluders = {}
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") and d ~= plate and d.Name ~= "AnchorRoot" and visible(d) and d.Position.Z + d.Size.Magnitude / 2 > faceZ then
			table.insert(occluders, d)
		end
	end
	local function blockerAt(fx, fy)
		local p = plate.CFrame:PointToWorldSpace(Vector3.new((fx - 0.5) * plate.Size.X, (0.5 - fy) * plate.Size.Y, plate.Size.Z * 0.5 + 0.001))
		for _, occ in ipairs(occluders) do
			if segmentHitsBox(camPos, p, occ) then
				return occ
			end
		end
		return nil
	end
	local lines = { string.format("[%s] %d candidate occluders", tag, #occluders) }
	for _, fy in ipairs({ 0.3, 0.77 }) do
		local zones, cur = {}, nil
		for k = 0, 500 do
			local fx = k / 500
			local b = blockerAt(fx, fy)
			if b then
				if cur and cur.by == b.Name then
					cur.hi = fx
				else
					cur = { lo = fx, hi = fx, by = b.Name }
					table.insert(zones, cur)
				end
			else
				cur = nil
			end
		end
		local parts = {}
		for _, z in ipairs(zones) do
			parts[#parts + 1] = string.format("[%.3f..%.3f by %s]", z.lo, z.hi, z.by)
		end
		lines[#lines + 1] = string.format("  hidden plate x at row y=%.2f: %s", fy, #parts > 0 and table.concat(parts, " ") or "none")
	end
	for _, name in ipairs(LABELS) do
		local label = gui[name]
		local size = measure(label)
		local boxL, boxW = label.Position.X.Scale * CANVAS_W, label.Size.X.Scale * CANVAS_W
		local textW = math.min(size.X, boxW)
		local x0 = label.TextXAlignment == Enum.TextXAlignment.Left and boxL or (label.TextXAlignment == Enum.TextXAlignment.Right and boxL + boxW - textW or boxL + (boxW - textW) / 2)
		local boxT, boxH = label.Position.Y.Scale * CANVAS_H, label.Size.Y.Scale * CANVAS_H
		local y0 = boxT + (boxH - size.Y) / 2
		local blockedCols, minB, maxB = 0, nil, nil
		local by = {}
		local x = x0
		while x <= x0 + textW do
			local colBlocked = false
			for r = 0, 4 do
				local y = y0 + size.Y * r / 4
				local b = blockerAt(x / CANVAS_W, y / CANVAS_H)
				if b then
					colBlocked = true
					by[b.Name] = true
				end
			end
			if colBlocked then
				blockedCols += 1
				minB = minB or x
				maxB = x
			end
			x += 2
		end
		local names = {}
		for n in pairs(by) do
			names[#names + 1] = n
		end
		table.sort(names)
		lines[#lines + 1] = string.format(
			"  %-11s '%s' box px %.0f..%.0f text %.1f px%s at px %.0f..%.0f (fx %.3f..%.3f): blocked %d px%s %s",
			name, label.Text, boxL, boxL + boxW, size.X, size.X > boxW and " TRUNCATED" or "", x0, x0 + textW, x0 / CANVAS_W, (x0 + textW) / CANVAS_W,
			blockedCols * 2, blockedCols > 0 and string.format(" (px %.0f..%.0f)", minB, maxB) or "", table.concat(names, ",")
		)
	end
	return table.concat(lines, "\n")
end

local out = {}
local geo = {}
for _, name in ipairs(LABELS) do
	local l = gui[name]
	geo[#geo + 1] = string.format("%s x %.3f w %.3f", name, l.Position.X.Scale, l.Size.X.Scale)
end
out[#out + 1] = "STAGED Booth4_ClubStage (+2000 x), plate layout: " .. table.concat(geo, " | ")
out[#out + 1] = analyse("cannons only (the capture state)")

-- superset for the numeric test only: every other gear template on its anchor, removed again before the capture
local extras = {}
for _, template in ipairs(ServerStorage.Templates.Gear:GetChildren()) do
	if template.Name ~= "confetti" and root:FindFirstChild("Anchor_" .. template.Name) then
		table.insert(extras, addGear(template.Name))
	end
end
out[#out + 1] = analyse("all 11 gear pieces present (numeric test only)")
for _, g in ipairs(extras) do
	g:Destroy()
end

local cam = workspace.CurrentCamera
cam.CFrame = camPoint.CFrame
cam.FieldOfView = BOOTH_FOV
out[#out + 1] = string.format("CAMERA set to the clone's CameraPoint: pos %s fov %.1f viewport %s", tostring(cam.CFrame.Position), cam.FieldOfView, tostring(cam.ViewportSize))
local parts = 0
for _, d in ipairs(clone:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
	end
end
out[#out + 1] = "stage clone BaseParts: " .. parts .. "; Gear children: " .. #clone.Gear:GetChildren()
return table.concat(out, "\n")
