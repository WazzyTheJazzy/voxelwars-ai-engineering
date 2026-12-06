assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 3: RB11 camera acceptance for Booth4 by projection (report 09 lines 171-192). Writes only Workspace.P0_CamCheck, destroyed before this call returns.
-- Scene (temporary): the 11 gear templates cloned at the Booth4 anchors with StageService's rule PivotTo(Anchor_<id>.WorldCFrame) (level 1 = the template as built),
--   a ray-query copy (CanQuery true) of the Booth4 deck, NamePlate, GlowStrip and Backdrop parts, and the DJ torso box (R15 LowerTorso + UpperTorso read from
--   ServerStorage.AuthoringRigs.DJ_R15Rig) with the root at DeckSpot + (0, Stage.RootHeightOffset = 3, 0).
-- Camera = CFrame.lookAt((cx, y, z), (cx, y, -40)) at the candidate's Fov (vertical, as Roblox's Camera.FieldOfView). Projection is computed here (Camera:WorldToViewportPoint's maths), so the
-- viewport aspect is exact: 16:9 and 844x390. Fractions: x 0 = left, y 0 = top, of the full viewport (the architect's "pt" = fraction x 390).
-- Visibility: rays are cast through a pixel grid at the First hit only, against the query copies (box fidelity = each part's oriented box).
local ServerStorage = game:GetService("ServerStorage")

local BOOTH = 4
local CAM_TARGET_Z = -40
local ROOT_HEIGHT_OFFSET = 3 -- Balance Stage.RootHeightOffset
-- Run 1 of this file: { y = 11, z = 10, fov = 50, rays = true } = the RB11 start (C1a failed for the full torso box: bottom 0.629 > 0.62).
-- Run 2 (below): the sweep that chose y 10.5. The torso box bottom stays inside 0.62 for y <= 10.697 at z 10 and Fov 50.
local CANDIDATES = {
	{ y = 11, z = 10, fov = 50, rays = false },
	{ y = 10.6, z = 10, fov = 50, rays = false },
	{ y = 10.5, z = 10, fov = 50, rays = true },
	{ y = 10.4, z = 10, fov = 50, rays = false },
}
local CONFIGS = {
	{ name = "16:9", w = 1920, h = 1080, step = 8 },
	{ name = "844x390", w = 844, h = 390, step = 4 },
}
-- Run 3 of this file (report-only aspects, RB11 risk "other aspects"): the two constants above were swapped for
--   CANDIDATES = { { y = 10.5, z = 10, fov = 50, rays = false } } and
--   CONFIGS = { { name = "4:3", w = 1024, h = 768, step = 8 }, { name = "19.5:9", w = 2340, h = 1080, step = 8 } }; nothing else changed.
local GEAR_IDS = { "lightbars", "haze", "speakers", "confetti", "lasers", "ledpanels", "mirrorball", "sparks", "fireworks", "jumbotrons", "hologram" }
local WINDOW = { x0 = 0.45, x1 = 0.55, y0 = 0.45, y1 = 0.62 } -- criterion 1: where the DJ torso must project
local HUD_TOP = 0.31 -- criterion 3
local FAN_TOP, FAN_HEAD = 5.2, 1.3 -- fan card height and the head's share of it (studs)

local cx = -84 + 24 * (BOOTH - 1)
local booth = workspace.Map.Booths["Booth" .. BOOTH]
local anchorRoot = booth.AnchorRoot
local spot = booth.DeckSpot
local out = {}
local function add(s)
	out[#out + 1] = s
end
local function f3(x)
	return string.format("%.3f", x)
end

local temp = Instance.new("Folder")
temp.Name = "P0_CamCheck"
temp.Parent = workspace

local function cornersOf(part)
	local h = part.Size / 2
	local pts = {}
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				pts[#pts + 1] = part.CFrame * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)
			end
		end
	end
	return pts
end
local function partsOf(inst)
	local list = {}
	if inst:IsA("BasePart") then
		list[1] = inst
	end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			list[#list + 1] = d
		end
	end
	return list
end

local ok, err = pcall(function()
	-- ---- scene
	local gearFolder = Instance.new("Folder")
	gearFolder.Name = "Gear"
	gearFolder.Parent = temp
	local queryFolder = Instance.new("Folder")
	queryFolder.Name = "Query"
	queryFolder.Parent = temp
	local gear = {}
	for _, id in ipairs(GEAR_IDS) do
		local m = ServerStorage.Templates.Gear[id]:Clone()
		m.Parent = gearFolder
		m:PivotTo(anchorRoot["Anchor_" .. id].WorldCFrame)
		gear[id] = m
		for _, p in ipairs(partsOf(m)) do
			p.CanQuery = true
			p:SetAttribute("Owner", id)
		end
	end
	local function queryCopy(part, owner)
		local c = part:Clone()
		c:ClearAllChildren()
		c.CanQuery = true
		c.Transparency = 0
		c:SetAttribute("Owner", owner)
		c.Parent = queryFolder
	end
	for _, p in ipairs(booth.DJDeck:GetChildren()) do
		if p:IsA("BasePart") then
			queryCopy(p, "deck." .. p.Name)
		end
	end
	queryCopy(booth.NamePlate, "NamePlate")
	queryCopy(booth.GlowStrip, "GlowStrip")
	for _, p in ipairs(booth.Backdrop:GetChildren()) do
		if p:IsA("BasePart") then
			queryCopy(p, "backdrop." .. p.Name)
		end
	end

	-- DJ torso boxes, in HRP space from the authoring rig
	local rig = ServerStorage.AuthoringRigs.DJ_R15Rig
	local hrp = rig.HumanoidRootPart
	local function boxIn(hrpSpaceNames)
		local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		for _, n in ipairs(hrpSpaceNames) do
			local p = rig[n]
			local rel = hrp.CFrame:ToObjectSpace(p.CFrame)
			for _, c in ipairs(cornersOf({ Size = p.Size, CFrame = rel })) do
				lo, hi = lo:Min(c), hi:Max(c)
			end
		end
		return lo, hi
	end
	local rootCF = spot.CFrame + Vector3.new(0, ROOT_HEIGHT_OFFSET, 0)
	local function torsoPart(names, owner)
		local lo, hi = boxIn(names)
		local p = Instance.new("Part")
		p.Name = owner
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = true
		p.Size = hi - lo
		p.CFrame = rootCF * CFrame.new((lo + hi) / 2)
		p:SetAttribute("Owner", owner)
		return p, lo, hi
	end
	local torsoFull, tLo, tHi = torsoPart({ "LowerTorso", "UpperTorso" }, "DJTorso")
	torsoFull.Parent = queryFolder
	local torsoUpper = torsoPart({ "UpperTorso" }, "DJTorsoUpper")
	torsoUpper.Parent = temp -- not in the ray scene
	add(string.format("DJ root (%.2f, %.2f, %.2f); torso box Lower+Upper x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f (HRP space) = world y %.3f..%.3f; UpperTorso only world y %.3f..%.3f",
		rootCF.X, rootCF.Y, rootCF.Z, tLo.X, tHi.X, tLo.Y, tHi.Y, tLo.Z, tHi.Z,
		torsoFull.Position.Y - torsoFull.Size.Y / 2, torsoFull.Position.Y + torsoFull.Size.Y / 2,
		torsoUpper.Position.Y - torsoUpper.Size.Y / 2, torsoUpper.Position.Y + torsoUpper.Size.Y / 2))

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = { queryFolder, gearFolder }
	local torsoParams = RaycastParams.new()
	torsoParams.FilterType = Enum.RaycastFilterType.Include
	torsoParams.FilterDescendantsInstances = { torsoFull }

	local arenaScreen = workspace.Map.Arena.HeadlineScreen

	for _, cand in ipairs(CANDIDATES) do
		local camPos = Vector3.new(cx, cand.y, cand.z)
		local camCF = CFrame.lookAt(camPos, Vector3.new(cx, cand.y, CAM_TARGET_Z))
		local tanHalf = math.tan(math.rad(cand.fov) / 2)
		add(string.format("==== CAMERA y %.2f z %.2f Fov %.1f  (cx %d, target z %d)", cand.y, cand.z, cand.fov, cx, CAM_TARGET_Z))
		for _, cfg in ipairs(CONFIGS) do
			local aspect = cfg.w / cfg.h
			local function proj(p)
				local rel = camCF:PointToObjectSpace(p)
				local d = -rel.Z
				return 0.5 + 0.5 * (rel.X / d) / (tanHalf * aspect), 0.5 - 0.5 * (rel.Y / d) / tanHalf, d
			end
			local function rectOf(points)
				local r = { x0 = math.huge, y0 = math.huge, x1 = -math.huge, y1 = -math.huge, dmin = math.huge }
				for _, p in ipairs(points) do
					local sx, sy, d = proj(p)
					r.x0, r.x1 = math.min(r.x0, sx), math.max(r.x1, sx)
					r.y0, r.y1 = math.min(r.y0, sy), math.max(r.y1, sy)
					r.dmin = math.min(r.dmin, d)
				end
				return r
			end
			local function rectOfParts(list)
				local pts = {}
				for _, p in ipairs(list) do
					for _, c in ipairs(cornersOf(p)) do
						pts[#pts + 1] = c
					end
				end
				return rectOf(pts)
			end
			add(string.format("-- %s (%dx%d, aspect %.3f)", cfg.name, cfg.w, cfg.h, aspect))

			-- C1: torso boxes
			local rf, ru = rectOfParts({ torsoFull }), rectOfParts({ torsoUpper })
			local function inWindow(r)
				return r.x0 >= WINDOW.x0 and r.x1 <= WINDOW.x1 and r.y0 >= WINDOW.y0 and r.y1 <= WINDOW.y1
			end
			add(string.format("C1a torso Lower+Upper x %s..%s y %s..%s -> %s | UpperTorso only x %s..%s y %s..%s -> %s | window x %.2f..%.2f y %.2f..%.2f",
				f3(rf.x0), f3(rf.x1), f3(rf.y0), f3(rf.y1), inWindow(rf) and "INSIDE" or "OUTSIDE",
				f3(ru.x0), f3(ru.x1), f3(ru.y0), f3(ru.y1), inWindow(ru) and "INSIDE" or "OUTSIDE", WINDOW.x0, WINDOW.x1, WINDOW.y0, WINDOW.y1))

			-- C2 geometry: each gear piece's projected box
			local geo = {}
			for _, id in ipairs(GEAR_IDS) do
				local r = rectOfParts(partsOf(gear[id]))
				geo[id] = r
			end

			-- rays
			local vis, win, torso = nil, nil, nil
			if cand.rays then
				vis, win, torso = {}, { total = 0, blocked = {}, blockedTotal = 0 }, { inRect = 0, seen = 0, hiddenBy = {} }
				local torsoMinDist = math.huge
				for _, c in ipairs(cornersOf(torsoFull)) do
					torsoMinDist = math.min(torsoMinDist, (c - camPos).Magnitude)
				end
				for py = cfg.step / 2, cfg.h, cfg.step do
					for px = cfg.step / 2, cfg.w, cfg.step do
						local ndcX = px / cfg.w * 2 - 1
						local ndcY = 1 - py / cfg.h * 2
						local dir = camCF:VectorToWorldSpace(Vector3.new(ndcX * tanHalf * aspect, ndcY * tanHalf, -1)).Unit
						local res = workspace:Raycast(camPos, dir * 400, rayParams)
						local owner = res and res.Instance:GetAttribute("Owner") or "none"
						local v = vis[owner]
						if not v then
							v = { n = 0, x0 = math.huge, x1 = -math.huge, y0 = math.huge, y1 = -math.huge }
							vis[owner] = v
						end
						v.n += 1
						v.x0, v.x1 = math.min(v.x0, px), math.max(v.x1, px)
						v.y0, v.y1 = math.min(v.y0, py), math.max(v.y1, py)
						local fx, fy = px / cfg.w, py / cfg.h
						if fx >= WINDOW.x0 and fx <= WINDOW.x1 and fy >= WINDOW.y0 and fy <= WINDOW.y1 then
							win.total += 1
							if res and owner ~= "DJTorso" and res.Distance < torsoMinDist then
								win.blocked[owner] = (win.blocked[owner] or 0) + 1
								win.blockedTotal += 1
							end
						end
						if fx >= rf.x0 and fx <= rf.x1 and fy >= rf.y0 and fy <= rf.y1 then
							local t = workspace:Raycast(camPos, dir * 400, torsoParams)
							if t then
								torso.inRect += 1
								if owner == "DJTorso" then
									torso.seen += 1
								else
									torso.hiddenBy[owner] = (torso.hiddenBy[owner] or 0) + 1
								end
							end
						end
					end
				end
			end

			-- C1b report
			if win then
				local parts = {}
				for owner, n in pairs(win.blocked) do
					parts[#parts + 1] = owner .. " " .. n
				end
				table.sort(parts)
				local hid = {}
				for owner, n in pairs(torso.hiddenBy) do
					hid[#hid + 1] = owner .. " " .. n
				end
				table.sort(hid)
				add(string.format("C1b window samples %d; covered by a mesh in front of the DJ: %d (%.1f%%) [%s]; torso box samples %d, visible %d (%.1f%%), hidden behind [%s]",
					win.total, win.blockedTotal, 100 * win.blockedTotal / math.max(1, win.total), table.concat(parts, ", "),
					torso.inRect, torso.seen, 100 * torso.seen / math.max(1, torso.inRect), table.concat(hid, ", ")))
			end

			-- C2 report
			local lines2 = {}
			local worstGeo, worstVis = math.huge, math.huge
			for _, id in ipairs(GEAR_IDS) do
				local r = geo[id]
				local gpx = math.max((r.x1 - r.x0) * cfg.w, (r.y1 - r.y0) * cfg.h)
				worstGeo = math.min(worstGeo, gpx)
				local txt = string.format("%s %.0fpx (%.0fx%.0f)", id, gpx, (r.x1 - r.x0) * cfg.w, (r.y1 - r.y0) * cfg.h)
				if vis then
					local v = vis[id]
					local vpx = v and math.max(v.x1 - v.x0, v.y1 - v.y0) + cfg.step or 0
					worstVis = math.min(worstVis, vpx)
					txt ..= string.format(" vis %.0fpx", vpx)
				end
				lines2[#lines2 + 1] = txt
			end
			add(string.format("C2 gear largest dimension (geometric%s): min %.0fpx -> %s at 844x390 rule (>= 20)", vis and ", then ray-visible" or "", vis and math.min(worstGeo, worstVis) or worstGeo, (cfg.name == "844x390") and ((vis and math.min(worstGeo, worstVis) or worstGeo) >= 20 and "PASS" or "FAIL") or "n/a"))
			add("   " .. table.concat(lines2, " | "))

			-- C3: ScreenL/ScreenR of ledpanels and jumbotrons
			local c3 = {}
			local c3min = math.huge
			for _, id in ipairs({ "ledpanels", "jumbotrons" }) do
				for _, n in ipairs({ "ScreenL", "ScreenR" }) do
					local s = gear[id]:FindFirstChild(n, true)
					local r = rectOfParts({ s })
					c3min = math.min(c3min, r.y0)
					c3[#c3 + 1] = string.format("%s.%s top %s (%.0fpt of 390)", id, n, f3(r.y0), r.y0 * 390)
				end
			end
			add(string.format("C3 screens' highest edge: min %s (limit %.2f) -> %s | %s", f3(c3min), HUD_TOP, c3min >= HUD_TOP and "PASS" or "FAIL", table.concat(c3, "; ")))

			-- C4: crowd heads (rows z -6, -10, -14 at x = cx)
			local c4 = {}
			local c4ok = true
			for _, z in ipairs({ -6, -10, -14 }) do
				local _, syTop = proj(Vector3.new(cx, FAN_TOP, z))
				local _, syHead = proj(Vector3.new(cx, FAN_TOP - FAN_HEAD, z))
				c4[#c4 + 1] = string.format("z %d head %s..%s", z, f3(syTop), f3(syHead))
				if syTop < 0.7 or syHead > 1 then
					c4ok = false
				end
			end
			local fanRect = rectOf({ Vector3.new(cx - 7.3, FAN_TOP, -6), Vector3.new(cx + 7.3, FAN_TOP, -6) })
			add(string.format("C4 crowd heads (card top y %.1f, head %.1f studs): %s | Fan01-04 x %s..%s -> %s (all three rows' head tops >= 0.70 and the near row's head bottom <= 1.00)", FAN_TOP, FAN_HEAD, table.concat(c4, "; "), f3(fanRect.x0), f3(fanRect.x1), c4ok and "PASS" or "FAIL"))

			-- C5: HeadlineScreen top band y 26..34 on the wall's front face (z = Position.Z + Size.Z/2)
			local wallZ = arenaScreen.Position.Z + arenaScreen.Size.Z / 2
			local bandPts = {}
			for _, dx in ipairs({ -40, 0, 40 }) do
				for _, y in ipairs({ 26, 34 }) do
					bandPts[#bandPts + 1] = Vector3.new(cx + dx, y, wallZ)
				end
			end
			local br = rectOf(bandPts)
			local hudCover = math.clamp((HUD_TOP - br.y0) / math.max(1e-6, br.y1 - br.y0), 0, 1)
			add(string.format("C5 HeadlineScreen top band y 26..34: sy %s..%s (visible if inside 0..1: %s); the part above the HUD row %.2f is %.0f%% of the band (phones: accepted)", f3(br.y0), f3(br.y1), (br.y0 >= 0 and br.y1 <= 1) and "YES" or "NO", HUD_TOP, 100 * hudCover))

			-- C6: front gear row = the Bass Stack outer edges
			local sr = rectOfParts({ gear.speakers.StackL, gear.speakers.StackR })
			local need = (cfg.name == "16:9") and 0.40 or 0.35
			add(string.format("C6 Bass Stack row spans x %s..%s = %.1f%% of the width (need >= %.0f%%) -> %s", f3(sr.x0), f3(sr.x1), 100 * (sr.x1 - sr.x0), 100 * need, (sr.x1 - sr.x0) >= need and "PASS" or "FAIL"))

			-- cross-check of RB11's quoted numbers (844x390 only)
			if cfg.name == "844x390" then
				local lb = geo.lightbars
				add(string.format("   RB11 cross-check: Light Bar %.0f..%.0f pt from the top | jumbotron screens %.0f..%.0f pt", lb.y0 * 390, lb.y1 * 390, rectOfParts({ gear.jumbotrons.ScreenL }).y0 * 390, rectOfParts({ gear.jumbotrons.ScreenL }).y1 * 390))
			end
		end
	end
end)
temp:Destroy()
if not ok then
	add("ERROR: " .. tostring(err))
end
add("Workspace.P0_CamCheck present after the call: " .. tostring(workspace:FindFirstChild("P0_CamCheck") ~= nil))
return table.concat(out, "\n")
