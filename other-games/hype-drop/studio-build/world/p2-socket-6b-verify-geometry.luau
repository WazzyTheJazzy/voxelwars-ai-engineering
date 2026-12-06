-- HYPE DROP Phase 2 socketing, verify 6b (read-only): do the sockets sit on the real mesh geometry? Uses EditableMesh exact ray casts
-- (AssetService:CreateEditableMeshAsync + RaycastLocal) against the built template parts, so it is a numeric stand-in for an eye check.
-- Run through execute_luau (Edit). Part 1: lightbars, ledpanels, jumbotrons, deck, headphones.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local AssetService = game:GetService("AssetService")
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local gear = SS.Templates.Gear

local function loadMesh(part) return AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId)) end

-- ray in template space against one MeshPart; the ray vector's length is the ray length in studs; returns the hit position or nil
local function rayHit(em, part, originW, dirW)
	local sc = part.Size / part.MeshSize
	local oL = part.CFrame:PointToObjectSpace(originW)
	local dL = part.CFrame:VectorToObjectSpace(dirW)
	local face, pos = em:RaycastLocal(Vector3.new(oL.X / sc.X, oL.Y / sc.Y, oL.Z / sc.Z), Vector3.new(dL.X / sc.X, dL.Y / sc.Y, dL.Z / sc.Z))
	if not face then return nil end
	return part.CFrame:PointToWorldSpace(Vector3.new(pos.X * sc.X, pos.Y * sc.Y, pos.Z * sc.Z))
end
local function fmt(v) return v and string.format("%.3f", v) or "open" end

local out = {}

-- ---------------------------------------------------------------- lightbars: lens windows vs bars
do
	local m = gear.lightbars
	local mount = m.Mount
	local em = loadMesh(mount)
	local t = {}
	for _, x in ipairs({ -6, -4.95, 0, 4.95, 6 }) do
		local hit = rayHit(em, mount, Vector3.new(x, -1.0, 4), Vector3.new(0, 0, -8))
		t[#t + 1] = string.format("x=%+.2f:%s", x, hit and ("solid z=" .. fmt(hit.Z)) or "OPEN(lens window)")
	end
	out[#out + 1] = "lightbars: ray through the Mount at y -1.0 -> " .. table.concat(t, "  ")
	local bars = {}
	for i = 1, 3 do
		local b = m["Bar" .. i]
		bars[#bars + 1] = string.format("Bar%d x[%.2f..%.2f] y[%.2f..%.2f] z[%.2f..%.2f]", i, b.Position.X - 2, b.Position.X + 2, b.Position.Y - 0.25, b.Position.Y + 0.25, b.Position.Z - 0.25, b.Position.Z + 0.25)
	end
	out[#out + 1] = "  " .. table.concat(bars, " | ") .. string.format(" ; Mount front plane z=%.3f top y=%.3f", mount.Position.Z + mount.Size.Z / 2, mount.Position.Y + mount.Size.Y / 2)
	em:Destroy()
end

-- ---------------------------------------------------------------- ledpanels / jumbotrons: screen vs frame opening
local function screenCheck(id, frameName, screenName)
	local m = gear[id]
	local frame, screen = m[frameName], m[screenName]
	local em = loadMesh(frame)
	local hw, hh = screen.Size.X / 2, screen.Size.Y / 2
	local frontZ = screen.Position.Z + screen.Size.Z / 2
	local pts = { { "centre", 0, 0 }, { "TL", -hw, hh }, { "TR", hw, hh }, { "BL", -hw, -hh }, { "BR", hw, -hh }, { "top", 0, hh }, { "bottom", 0, -hh }, { "left", -hw, 0 }, { "right", hw, 0 } }
	local t = {}
	local floorZ
	for _, p in ipairs(pts) do
		local hit = rayHit(em, frame, Vector3.new(screen.Position.X + p[2], screen.Position.Y + p[3], 6), Vector3.new(0, 0, -12))
		t[#t + 1] = string.format("%s:%s", p[1], fmt(hit and hit.Z))
		if p[1] == "centre" and hit then floorZ = hit.Z end
	end
	local lip = rayHit(em, frame, Vector3.new(screen.Position.X + hw + 0.08, screen.Position.Y, 6), Vector3.new(0, 0, -12))
	out[#out + 1] = string.format("%s.%s: frame front plane z=%.3f; recess floor z (ray at the screen points) %s; screen front z=%.3f => gap to floor %s; bezel lip just outside the right edge z=%s",
		id, screenName, frame.Position.Z + frame.Size.Z / 2, table.concat(t, " "), frontZ, floorZ and fmt(frontZ - floorZ) or "?", fmt(lip and lip.Z))
	em:Destroy()
end
screenCheck("ledpanels", "FrameL", "ScreenL")
screenCheck("ledpanels", "FrameR", "ScreenR")
screenCheck("jumbotrons", "FrameL", "ScreenL")
screenCheck("jumbotrons", "FrameR", "ScreenR")

-- ---------------------------------------------------------------- deck: surface under each jog
do
	local deck = SS.Templates.Booth.DJDeck
	local body = deck.DeckBody
	local em = loadMesh(body)
	for _, jn in ipairs({ "JogL", "JogR" }) do
		local jog = deck[jn]
		local bottom = jog.Position.Y - jog.Size.Y / 2
		local maxH, minH, n = -1e9, 1e9, 0
		for _, r in ipairs({ 0, 0.5, 0.95 }) do
			local steps = r == 0 and 1 or 16
			for k = 0, steps - 1 do
				local a = k * 2 * math.pi / steps
				local hit = rayHit(em, body, Vector3.new(jog.Position.X + r * math.cos(a), 10, jog.Position.Z + r * math.sin(a)), Vector3.new(0, -10, 0))
				if hit then
					maxH, minH, n = math.max(maxH, hit.Y), math.min(minH, hit.Y), n + 1
				end
			end
		end
		out[#out + 1] = string.format("%s: disc bottom y=%.3f top y=%.3f centre x=%.2f; deck surface under the disc (%d samples): highest %.3f lowest %.3f (a well floor or a hole under the centre) -> %s",
			jn, bottom, jog.Position.Y + jog.Size.Y / 2, jog.Position.X, n, maxH, minH, bottom >= maxH - 0.005 and "disc rests on/above the surface" or "SURFACE POKES THROUGH THE DISC")
	end
	local topHit = rayHit(em, body, Vector3.new(0, 10, 1.2), Vector3.new(0, -10, 0))
	out[#out + 1] = string.format("DeckBody main top surface sample (x 0, z 1.2): y=%s; bbox top %.3f", fmt(topHit and topHit.Y), body.Position.Y + body.Size.Y / 2)
	em:Destroy()
end

-- ---------------------------------------------------------------- headphones: worn on a default R15 head
do
	local acc = RS.Assets.Accessories.DJHeadphones
	local handle = acc.Handle
	local em = loadMesh(handle)
	local HEAD = Vector3.new(1.1589776, 1.1820126, 1.1606383)
	local HAT_Y = 0.58956
	local hat = handle.HatAttachment.CFrame
	local handleInHead = CFrame.new(0, HAT_Y, 0) * hat:Inverse() -- Head.HatAttachment * Handle.HatAttachment^-1
	local sc = handle.Size / handle.MeshSize
	local inside = { band = 0, bandTotal = 0, cup = 0, cupTotal = 0 }
	local deepest, bandLow = 0, 1e9
	local deepList = {}
	for _, v in ipairs(em:GetVertices()) do
		local p = em:GetPosition(v)
		local hp = handleInHead:PointToWorldSpace(Vector3.new(p.X * sc.X, p.Y * sc.Y, p.Z * sc.Z)) -- position in the head frame
		local isCup = math.abs(p.X) > 0.19 and p.Y < 0.0
		local key = isCup and "cup" or "band"
		inside[key .. "Total"] += 1
		local pen = math.min(HEAD.X / 2 - math.abs(hp.X), HEAD.Y / 2 - math.abs(hp.Y), HEAD.Z / 2 - math.abs(hp.Z))
		if pen > 0 then
			inside[key] += 1
			if key == "band" then
				deepest = math.max(deepest, pen)
				if pen > 0.02 then deepList[#deepList + 1] = string.format("(x%.2f y%.2f z%.2f pen%.3f)", hp.X, hp.Y, hp.Z, pen) end
			end
		end
		if not isCup and math.abs(p.X) < 0.04 and p.Y > 0.3 then bandLow = math.min(bandLow, hp.Y) end
	end
	-- the deep band vertices sit at x +-0.50, y 0.54: the upper side corners of the head's bounding box, where the rounded R15 head is not
	out[#out + 1] = string.format("headphones worn on a default R15 head (Head 1.159 x 1.182 x 1.161): handle centre y=%.3f above the head centre; band underside at the centre y=%.3f (head crown %.3f); band vertices inside the head's bounding box %d of %d (deepest %.3f); cup vertices inside %d of %d; deep band vertices: %s",
		handleInHead.Position.Y, bandLow, HAT_Y, inside.band, inside.bandTotal, deepest, inside.cup, inside.cupTotal, table.concat(deepList, " "))
	em:Destroy()
end

return table.concat(out, "\n")
