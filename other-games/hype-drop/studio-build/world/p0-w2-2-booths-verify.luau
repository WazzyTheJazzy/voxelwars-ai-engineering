assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 2: READ-ONLY spec check of Workspace.Map.Booths.Booth<i> against the architecture (no writes).
-- Run through execute_luau (Edit). Edit INDICES, and CAMERA_* if the camera was tuned. Returns "OK ..." or the list of mismatches.
-- Positions are compared within 0.01 stud, orientations by their three axis vectors.
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local INDICES = { 1, 2, 3, 4, 5, 6, 7, 8 }
local CAMERA_Y, CAMERA_Z, CAMERA_TARGET_Z = 10.5, 10, -40 -- the tuned camera (chunks 3 and 4); the RB11 start was y 11
local TOL = 0.01

local templates = ServerStorage.Templates
local problems = {}
local checks = 0
local function bad(msg)
	problems[#problems + 1] = msg
end
local function check(cond, msg)
	checks += 1
	if not cond then
		bad(msg)
	end
end
local function nearV(a, b)
	return (a - b).Magnitude <= TOL
end
local function nearCF(a, b)
	return (a.Position - b.Position).Magnitude <= TOL
		and (a.RightVector - b.RightVector).Magnitude <= 0.001
		and (a.UpVector - b.UpVector).Magnitude <= 0.001
		and (a.LookVector - b.LookVector).Magnitude <= 0.001
end
local function hex(c)
	return string.format("%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
local function describe(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end

local booths = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Booths")
if not booths then
	return "MISSING: Workspace.Map.Booths"
end

local IMPOSTOR_SWAY = { A = 78689112652971, B = 92155984319482, C = 98616445444543, D = 135679424270108 }
local VARIANTS = { "A", "B", "C", "D" }
local ANCHORS = {
	lightbars = Vector3.new(0, 34, -43), haze = Vector3.new(0, 4, -19.25), speakers = Vector3.new(0, 4, -21.25), confetti = Vector3.new(0, 4, -19),
	lasers = Vector3.new(0, 30, -41), ledpanels = Vector3.new(0, 4, -36), mirrorball = Vector3.new(0, 25, -45), sparks = Vector3.new(0, 4, -18.5),
	fireworks = Vector3.new(0, 15.5, -38.2), jumbotrons = Vector3.new(0, 12, -38.2), hologram = Vector3.new(0, 4, -33),
}
-- A:1028-1029 slot lists, as offsets from cx, per row z
local ROW_X = { [-6] = { -10, -6, -2, 2, 6, 10 }, [-10] = { -11, -7, -3, 1, 5, 9 }, [-14] = { -10, -6, -2, 2, 6, 10 } }

local function checkPartFlags(p, label, wantTransparent)
	check(p.Anchored, label .. " not anchored")
	check(not p.CanCollide and not p.CanQuery and not p.CanTouch, label .. " has CanCollide/CanQuery/CanTouch true")
	check(not p.CastShadow, label .. " CastShadow true")
	if wantTransparent then
		check(p.Transparency == 1, label .. " Transparency " .. p.Transparency)
	end
end

for _, i in ipairs(INDICES) do
	local cx = -84 + 24 * (i - 1)
	local b = booths:FindFirstChild("Booth" .. i)
	if not b then
		bad("Booth" .. i .. " missing")
		continue
	end
	local L = "Booth" .. i
	-- model, tag, attributes (name: type = value)
	check(b:IsA("Model"), L .. " is not a Model")
	check(CollectionService:HasTag(b, "Booth"), L .. " lacks tag Booth")
	local wantAttrs = { BoothIndex = i, OwnerUserId = 0, Venue = 1, SwapBeat = -1, DropStartBeat = -1, DropEndBeat = -1, FansVisible = 4, Glow = "magenta", Combo = 0 }
	for k, v in pairs(wantAttrs) do
		check(b:GetAttribute(k) == v and typeof(b:GetAttribute(k)) == typeof(v), L .. " attribute " .. k .. " = " .. tostring(b:GetAttribute(k)))
	end
	local nAttrs = 0
	for _ in pairs(b:GetAttributes()) do
		nAttrs += 1
	end
	check(nAttrs == 9, L .. " has " .. nAttrs .. " attributes (want 9)")
	check(b.PrimaryPart ~= nil and b.PrimaryPart.Name == "AnchorRoot", L .. " PrimaryPart is not AnchorRoot")
	check(nearV(b:GetPivot().Position, Vector3.new(cx, 4, -30)), L .. " pivot " .. describe(b:GetPivot().Position))

	-- the exact child set
	local want = { AnchorRoot = true, DJDeck = true, NamePlate = true, GlowStrip = true, DeckSpot = true, CameraPoint = true, Backdrop = true, Gear = true, CrowdPit = true, CrowdField = true }
	for name in pairs(want) do
		check(b:FindFirstChild(name) ~= nil, L .. "." .. name .. " missing")
	end
	for _, c in ipairs(b:GetChildren()) do
		check(want[c.Name] == true, L .. " has an unexpected child " .. c.Name)
	end
	check(b:FindFirstChild("ClientFx") == nil, L .. " has ClientFx (the client creates it)")
	local gear = b:FindFirstChild("Gear")
	check(gear ~= nil and gear:IsA("Folder") and #gear:GetChildren() == 0, L .. ".Gear is not an empty Folder")

	-- DJDeck: template part CFrame moved by the pivot
	local deck = b:FindFirstChild("DJDeck")
	if deck then
		local deckWorld = CFrame.new(cx, 4, -24.5)
		for _, tp in ipairs(templates.Booth.DJDeck:GetChildren()) do
			if tp:IsA("BasePart") then
				local p = deck:FindFirstChild(tp.Name)
				check(p ~= nil and p:IsA("MeshPart"), L .. ".DJDeck." .. tp.Name .. " missing")
				if p then
					check(nearCF(p.CFrame, deckWorld * tp.CFrame), L .. ".DJDeck." .. tp.Name .. " at " .. describe(p.Position) .. " want " .. describe((deckWorld * tp.CFrame).Position))
					check(nearV(p.Size, tp.Size), L .. ".DJDeck." .. tp.Name .. " size " .. describe(p.Size))
					check(p.MeshId == tp.MeshId, L .. ".DJDeck." .. tp.Name .. " MeshId differs from the template")
				end
			end
		end
		local body = deck:FindFirstChild("DeckBody")
		if body then
			-- RB4: DeckBody x cx-4..cx+4, y 4..8, z -26..-23
			local lo, hi = body.Position - body.Size / 2, body.Position + body.Size / 2
			check(nearV(lo, Vector3.new(cx - 4, 4, -26)) and nearV(hi, Vector3.new(cx + 4, 8, -23)), L .. ".DJDeck.DeckBody AABB " .. describe(lo) .. ".." .. describe(hi))
			local jl, jr = deck:FindFirstChild("JogL"), deck:FindFirstChild("JogR")
			if jl and jr then
				check(nearV(jl.Position, Vector3.new(cx - 2.28, 7.75, -24.5)) and nearV(jr.Position, Vector3.new(cx + 2.28, 7.75, -24.5)), L .. " Jog positions " .. describe(jl.Position) .. " " .. describe(jr.Position))
			end
		end
		check(deck.PrimaryPart ~= nil and deck.PrimaryPart.Name == "DeckBody", L .. ".DJDeck PrimaryPart")
		check(nearV(deck:GetPivot().Position, Vector3.new(cx, 4, -24.5)), L .. ".DJDeck pivot " .. describe(deck:GetPivot().Position))
		local dl = deck:FindFirstChild("DeckLights")
		check(dl ~= nil and dl:IsA("Part"), L .. ".DJDeck.DeckLights missing or not a Part")
		if dl then
			check(nearV(dl.Position, Vector3.new(cx, 7.4, -22.75)) and nearV(dl.Size, Vector3.new(7, 0.5, 0.5)), L .. ".DeckLights " .. describe(dl.Position) .. " size " .. describe(dl.Size))
			check(dl.Material == Enum.Material.Neon and hex(dl.Color) == "FF3DA8", L .. ".DeckLights material/colour")
			checkPartFlags(dl, L .. ".DeckLights")
		end
	end

	-- NamePlate + PlateGui
	local plate = b:FindFirstChild("NamePlate")
	if plate then
		check(plate:IsA("Part") and nearV(plate.Position, Vector3.new(cx, 5, -22.75)) and nearV(plate.Size, Vector3.new(8, 2, 0.5)), L .. ".NamePlate " .. describe(plate.Position) .. " size " .. describe(plate.Size))
		check(hex(plate.Color) == "0B0716", L .. ".NamePlate colour " .. hex(plate.Color))
		checkPartFlags(plate, L .. ".NamePlate")
		local g = plate:FindFirstChild("PlateGui")
		check(g ~= nil and g:IsA("SurfaceGui") and g.Face == Enum.NormalId.Back, L .. ".NamePlate.PlateGui missing or not on Back")
		if g then
			check(g.LightInfluence == 0 and g.Enabled, L .. ".PlateGui LightInfluence/Enabled")
			for _, n in ipairs({ "NameLabel", "VenueLabel", "FansLabel", "TrophyLabel" }) do
				local lab = g:FindFirstChild(n)
				check(lab ~= nil and lab:IsA("TextLabel") and lab.TextScaled == false and lab.TextSize >= 20, L .. ".PlateGui." .. n .. " missing / TextScaled / TextSize")
				if lab then
					check(lab.FontFace.Family == "rbxasset://fonts/families/Sarpanch.json", L .. ".PlateGui." .. n .. " font " .. lab.FontFace.Family)
				end
			end
			local nl = g:FindFirstChild("NameLabel")
			check(nl ~= nil and nl.Text == "OPEN", L .. ".NameLabel text")
		end
	end

	-- GlowStrip
	local strip = b:FindFirstChild("GlowStrip")
	if strip then
		check(strip:IsA("Part") and nearV(strip.Position, Vector3.new(cx, 3.75, -17.75)) and nearV(strip.Size, Vector3.new(22, 0.5, 0.5)), L .. ".GlowStrip " .. describe(strip.Position) .. " size " .. describe(strip.Size))
		check(strip.Material == Enum.Material.Neon and hex(strip.Color) == "FF3DA8", L .. ".GlowStrip material/colour")
		checkPartFlags(strip, L .. ".GlowStrip")
	end

	-- DeckSpot
	local spot = b:FindFirstChild("DeckSpot")
	if spot then
		check(spot:IsA("Part") and nearV(spot.Position, Vector3.new(cx, 4.5, -28)) and nearV(spot.Size, Vector3.new(2, 1, 2)), L .. ".DeckSpot " .. describe(spot.Position) .. " size " .. describe(spot.Size))
		check(nearV(spot.CFrame.LookVector, Vector3.new(0, 0, 1)), L .. ".DeckSpot LookVector " .. describe(spot.CFrame.LookVector))
		local rx, ry, rz = spot.Orientation.X, spot.Orientation.Y, spot.Orientation.Z
		check(math.abs(rx) < 0.01 and math.abs(math.abs(ry) - 180) < 0.01 and math.abs(rz) < 0.01, L .. ".DeckSpot Orientation " .. describe(spot.Orientation))
		checkPartFlags(spot, L .. ".DeckSpot", true)
		check(CollectionService:HasTag(spot, "AgentMarker") and #CollectionService:GetTags(spot) == 1, L .. ".DeckSpot tags")
		check(spot:GetAttribute("BoothIndex") == i, L .. ".DeckSpot BoothIndex")
	end

	-- CameraPoint
	local cam = b:FindFirstChild("CameraPoint")
	if cam then
		local wantCF = CFrame.lookAt(Vector3.new(cx, CAMERA_Y, CAMERA_Z), Vector3.new(cx, CAMERA_Y, CAMERA_TARGET_Z))
		check(cam:IsA("Part") and nearCF(cam.CFrame, wantCF) and nearV(cam.Size, Vector3.new(1, 1, 1)), L .. ".CameraPoint " .. describe(cam.Position) .. " look " .. describe(cam.CFrame.LookVector))
		checkPartFlags(cam, L .. ".CameraPoint", true)
		check(CollectionService:HasTag(cam, "CameraPoint") and #CollectionService:GetTags(cam) == 1, L .. ".CameraPoint tags")
		check(cam:GetAttribute("BoothIndex") == i, L .. ".CameraPoint BoothIndex")
	end

	-- AnchorRoot and its attachments
	local root = b:FindFirstChild("AnchorRoot")
	if root then
		check(root:IsA("Part") and nearV(root.Position, Vector3.new(cx, 4, -30)) and nearV(root.Size, Vector3.new(1, 1, 1)), L .. ".AnchorRoot " .. describe(root.Position))
		checkPartFlags(root, L .. ".AnchorRoot", true)
		local wantAtt = {}
		for id, off in pairs(ANCHORS) do
			wantAtt["Anchor_" .. id] = { pos = off + Vector3.new(cx, 0, 0), identity = true }
		end
		for n = 0, 5 do
			wantAtt["LaserTarget" .. (n + 1)] = { pos = Vector3.new(cx - 10 + 4 * n, 0.5, -8), identity = true }
		end
		for n = 0, 4 do
			wantAtt["ConeTarget" .. (n + 1)] = { pos = Vector3.new(cx - 8 + 4 * n, 0.5, -10), identity = true }
		end
		wantAtt.FillAtt = { pos = Vector3.new(cx, 16, -8), look = Vector3.new(cx, 8, -27) }
		wantAtt.HushAtt = { pos = Vector3.new(cx, 30, -22), look = Vector3.new(cx, 6, -28) }
		local count = 0
		for _, a in ipairs(root:GetChildren()) do
			if a:IsA("Attachment") then
				count += 1
				local w = wantAtt[a.Name]
				check(w ~= nil, L .. ".AnchorRoot has an unexpected attachment " .. a.Name)
				if w then
					check(nearV(a.WorldPosition, w.pos), L .. ".AnchorRoot." .. a.Name .. " at " .. describe(a.WorldPosition) .. " want " .. describe(w.pos))
					if w.identity then
						check(nearCF(a.WorldCFrame, CFrame.new(w.pos)), L .. ".AnchorRoot." .. a.Name .. " is rotated")
					else
						check(nearCF(a.WorldCFrame, CFrame.lookAt(w.pos, w.look)), L .. ".AnchorRoot." .. a.Name .. " aim")
					end
				end
			else
				check(false, L .. ".AnchorRoot has a non-attachment child " .. a.Name)
			end
		end
		check(count == 24, L .. ".AnchorRoot has " .. count .. " attachments (want 24)")
		local fa, ha = root:FindFirstChild("FillAtt"), root:FindFirstChild("HushAtt")
		local fill = fa and fa:FindFirstChild("FrontFill")
		local hush = ha and ha:FindFirstChild("HushSpot")
		check(fill ~= nil and fill:IsA("SpotLight") and fill.Enabled and fill.Face == Enum.NormalId.Front and math.abs(fill.Brightness - 1.2) < 1e-4 and fill.Range == 30 and fill.Angle == 70 and hex(fill.Color) == "FFE6F4" and fill.Shadows == false, L .. " FrontFill spec") -- Brightness is stored as float32 (1.2000000477)
		check(hush ~= nil and hush:IsA("SpotLight") and not hush.Enabled and hush.Face == Enum.NormalId.Front and hush.Brightness == 6 and hush.Range == 36 and hush.Angle == 28 and hex(hush.Color) == "F2EEFF", L .. " HushSpot spec")
	end

	-- Backdrop: the Garage template moved to (cx, 4, -42)
	local backdrop = b:FindFirstChild("Backdrop")
	if backdrop then
		local bw = CFrame.new(cx, 4, -42)
		check(backdrop:IsA("Model") and backdrop:GetAttribute("VenueId") == "garage", L .. ".Backdrop VenueId " .. tostring(backdrop:GetAttribute("VenueId")))
		check(nearV(backdrop:GetPivot().Position, Vector3.new(cx, 4, -42)), L .. ".Backdrop pivot " .. describe(backdrop:GetPivot().Position))
		for _, tp in ipairs(templates.Venues.garage:GetChildren()) do
			if tp:IsA("BasePart") then
				local p = backdrop:FindFirstChild(tp.Name)
				check(p ~= nil, L .. ".Backdrop." .. tp.Name .. " missing")
				if p then
					check(nearCF(p.CFrame, bw * tp.CFrame) and nearV(p.Size, tp.Size), L .. ".Backdrop." .. tp.Name .. " at " .. describe(p.Position) .. " want " .. describe((bw * tp.CFrame).Position))
				end
			end
		end
		local bulb = backdrop:FindFirstChild("BulbLight", true)
		check(bulb ~= nil and bulb:IsA("PointLight") and bulb.Enabled, L .. ".Backdrop.BulbLight missing or not Enabled")
	end

	-- A2 on every MeshPart of the booth
	for _, d in ipairs(b:GetDescendants()) do
		if d:IsA("MeshPart") then
			local lbl = d:GetFullName()
			check(d.Anchored and not d.CanCollide and not d.CanQuery and not d.CanTouch and not d.CastShadow, lbl .. " A2 flags")
			check(d.CollisionFidelity == Enum.CollisionFidelity.Box and d.RenderFidelity == Enum.RenderFidelity.Automatic and d.DoubleSided == false, lbl .. " A2 fidelity")
		end
		check(not d:IsA("LuaSourceContainer"), d:GetFullName() .. " is a script")
	end

	-- CrowdPit
	local pit = b:FindFirstChild("CrowdPit")
	if pit then
		local seen = {}
		local nCards = 0
		for _, c in ipairs(pit:GetChildren()) do
			nCards += 1
			local n = tonumber(string.match(c.Name, "^Fan(%d%d)$"))
			check(n ~= nil and n >= 1 and n <= 18 and c.Name == string.format("Fan%02d", n or 0), L .. ".CrowdPit has a badly named child " .. c.Name)
			if n then
				local lbl = L .. ".CrowdPit." .. c.Name
				local dx, z = c.Position.X - cx, c.Position.Z
				local rowList = ROW_X[math.round(z)]
				local slotOk = false
				if rowList and math.abs(z - math.round(z)) <= TOL then
					for _, x in ipairs(rowList) do
						if math.abs(dx - x) <= TOL then
							slotOk = true
						end
					end
				end
				check(slotOk, lbl .. " is not on an A:1028-1029 slot: dx " .. dx .. " z " .. z)
				local key = string.format("%d/%d", math.round(dx), math.round(z))
				check(seen[key] == nil, lbl .. " shares slot " .. key .. " with " .. tostring(seen[key]))
				seen[key] = c.Name
				check(c:IsA("Part") and nearV(c.Size, Vector3.new(2.6, 5.2, 0.1)), lbl .. " size " .. describe(c.Size))
				check(math.abs(c.Position.Y - 2.6) <= TOL, lbl .. " base is not on y 0 (centre y " .. c.Position.Y .. ")")
				check(nearV(c.CFrame.LookVector, Vector3.new(0, 0, -1)) and nearV(c.CFrame.UpVector, Vector3.new(0, 1, 0)), lbl .. " is not facing -Z")
				checkPartFlags(c, lbl, true)
				check(CollectionService:HasTag(c, "CrowdFan") and #CollectionService:GetTags(c) == 1, lbl .. " tags")
				local v = VARIANTS[(n - 1) % 4 + 1]
				check(c:GetAttribute("BoothIndex") == i and c:GetAttribute("FanIndex") == n and c:GetAttribute("Variant") == v, lbl .. " attributes")
				local nAttr = 0
				for _ in pairs(c:GetAttributes()) do
					nAttr += 1
				end
				check(nAttr == 3, lbl .. " has " .. nAttr .. " attributes (want 3)")
				local decal = c:FindFirstChild("Impostor")
				check(decal ~= nil and decal:IsA("Decal") and not decal:IsA("Texture") and decal.Face == Enum.NormalId.Back, lbl .. ".Impostor missing or not a Decal on Back")
				if decal then
					check(decal.Texture == "rbxassetid://" .. IMPOSTOR_SWAY[v], lbl .. ".Impostor Texture " .. decal.Texture)
					check(decal.Transparency == ((n <= 4) and 0 or 1), lbl .. ".Impostor Transparency " .. decal.Transparency)
				end
				-- Fan01-04: central four slots of the near row
				if n <= 4 then
					check(math.round(z) == -6 and math.abs(dx) <= 6, lbl .. " is not one of the four central near-row slots")
				end
			end
		end
		check(nCards == 18, L .. ".CrowdPit has " .. nCards .. " cards (want 18)")
	end

	-- CrowdField
	local field = b:FindFirstChild("CrowdField")
	if field then
		local fieldZ = { -2, 6, 14, 22 }
		for k = 1, 4 do
			local row = field:FindFirstChild("Row" .. k)
			check(row ~= nil, L .. ".CrowdField.Row" .. k .. " missing")
			if row then
				local lbl = L .. ".CrowdField.Row" .. k
				local h = 4.5 + 0.5 * k
				check(row:IsA("Part") and nearV(row.Size, Vector3.new(22, h, 0.1)) and nearV(row.Position, Vector3.new(cx, 0.5 * (k - 1) + h / 2, fieldZ[k])), lbl .. " at " .. describe(row.Position) .. " size " .. describe(row.Size))
				checkPartFlags(row, lbl, true)
				check(CollectionService:HasTag(row, "CrowdField") and #CollectionService:GetTags(row) == 1 and row:GetAttribute("Row") == k, lbl .. " tag/attribute")
				local t = row:FindFirstChild("Strip")
				check(t ~= nil and t:IsA("Texture") and t.Face == Enum.NormalId.Back and t.StudsPerTileU == 8 and t.Transparency == 1, lbl .. ".Strip spec")
				if t then
					local tpl = (k % 2 == 1) and templates.Arena.CrowdStrip1 or templates.Arena.CrowdStrip2
					check(t.Texture == tpl.Texture, lbl .. ".Strip Texture " .. t.Texture .. " want " .. tpl.Texture)
				end
			end
		end
		check(#field:GetChildren() == 4, L .. ".CrowdField has " .. #field:GetChildren() .. " children (want 4)")
	end

	-- whole booth
	local parts = 0
	for _, d in ipairs(b:GetDescendants()) do
		if d:IsA("BasePart") then
			parts += 1
			check(d.Anchored, d:GetFullName() .. " not anchored")
			check(not d.CanCollide, d:GetFullName() .. " CanCollide true")
			check(d.Name ~= d.ClassName, d:GetFullName() .. " has a default name")
		end
	end
	check(parts == 34, L .. " has " .. parts .. " BaseParts (want 34: DJDeck 4, NamePlate, GlowStrip, DeckSpot, CameraPoint, AnchorRoot, Backdrop 3, fans 18, rows 4)")
end

if #problems == 0 then
	return string.format("OK: %d booths, %d checks, 0 mismatches", #INDICES, checks)
end
local shown = {}
for n = 1, math.min(#problems, 40) do
	shown[n] = problems[n]
end
return string.format("%d MISMATCHES of %d checks (first %d):\n%s", #problems, checks, #shown, table.concat(shown, "\n"))
