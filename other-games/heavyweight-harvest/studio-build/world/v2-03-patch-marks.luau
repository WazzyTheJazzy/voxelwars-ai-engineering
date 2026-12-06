-- v2-03-patch-marks.luau  (world-builder, giant-pumpkin v2 drop 1, part A)  -- idempotent
-- For each of the 6 patches (west 1-3 use the v1 frame, east 4-6 mirror x; centres cz -40, 0, 40; gate at |x| 36, interior beyond):
--   Frame used here: u = distance into the patch from the gate line (world x = s * (36 + u), s = -1 west / +1 east), v = z - cz (v < 0 toward Slot1/3/5, v > 0 toward Slot2/4).
--   Gate.ArrivalPoint  moved to the aisle opposite Slot1's centre (u 8, v 0, y 4 as v1), facing Slot1's soil, yawed 20 degrees toward the patch interior.
--   Gate.SpawnCameraMark (new, inert Part): the pose the default camera settles into at the arrival: focus = arrival character head (y 5.69), look yaw 30 degrees toward the interior of Slot1's
--     direction, pitch 16 degrees down, 12.5 studs behind the focus along the look = about u 2, v +10.4, y 9.1 (above the plot-2 side, inside the fence), looking between Slot1 and Slot3.
--   Gate.HostMark (new, inert Part): on the aisle beside Slot1 toward the gate (u 4.5, v -3.0), flat at floor level, facing the arrival; every body point is in line of sight of the spawn camera (u 3.5 hid her feet behind the lantern post).
--   PriceSign + PriceSignStakes of slots 2-5: moved beside each plot's gate-side edge (u, v = 5.5, 13.5 / 20, -11 / 20, 14 / 36, -11), rotated so the sign face (Front, -Z) looks at the gate centre; SignGui.Face = Front.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local patches = workspace.Map.Patches

local PATCHES = {
	{ idx = 1, s = -1, cz = -40 },
	{ idx = 2, s = -1, cz = 0 },
	{ idx = 3, s = -1, cz = 40 },
	{ idx = 4, s = 1, cz = -40 },
	{ idx = 5, s = 1, cz = 0 },
	{ idx = 6, s = 1, cz = 40 },
}
local SIGN_UV = { [2] = { 5.5, 13.5 }, [3] = { 20, -11 }, [4] = { 20, 14 }, [5] = { 36, -11 } } -- sign centre (u, v) per slot; the south-row signs sit behind the spawn camera (v > 10.4) so they never crowd the first view
local ARRIVAL_YAW, CAM_YAW, CAM_PITCH, CAM_DIST, FOCUS_Y = math.rad(20), math.rad(30), math.rad(16), 12.5, 5.69

local function inert(p, transparency)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = transparency
end
local function markPart(parent, name)
	local p = parent:FindFirstChild(name)
	if not p then
		p = Instance.new("Part")
		p.Name = name
		p.Parent = parent
	end
	return p
end
local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude

for _, P in ipairs(PATCHES) do
	local s, cz = P.s, P.cz
	local patch = patches["Patch" .. P.idx]
	local gate = patch.Gate
	local function W(u, v, y)
		return Vector3.new(s * (36 + u), y, cz + v)
	end
	local function D(du, dv)
		return Vector3.new(s * du, 0, dv)
	end

	-- 1. ArrivalPoint
	local arrival = gate.ArrivalPoint
	local A = W(8, 0, 4)
	local aLook = D(math.sin(ARRIVAL_YAW), -math.cos(ARRIVAL_YAW))
	arrival.CFrame = CFrame.lookAt(A, A + aLook)

	-- 2. SpawnCameraMark
	local F = W(8, 0, FOCUS_Y)
	local h = D(math.sin(CAM_YAW), -math.cos(CAM_YAW))
	local L = Vector3.new(h.X * math.cos(CAM_PITCH), -math.sin(CAM_PITCH), h.Z * math.cos(CAM_PITCH))
	local C = F - L * CAM_DIST
	local cam = markPart(gate, "SpawnCameraMark")
	cam.Size = Vector3.new(1, 1, 1)
	cam.CFrame = CFrame.lookAt(C, C + L)
	inert(cam, 1)

	-- 3. HostMark
	local hp = W(4.5, -3.0, 1.1)
	local host = markPart(gate, "HostMark")
	host.Size = Vector3.new(2, 0.2, 2)
	host.CFrame = CFrame.lookAt(hp, Vector3.new(A.X, hp.Y, A.Z))
	inert(host, 1)

	-- 4. signs
	local gateCentre = W(0, 0, 3.5)
	local arrivalFlat = W(8, 0, 3.5)
	local line = string.format("Patch%d: arrival %s yaw %.1f | cam %s | host %s", P.idx, f(arrival.Position), arrival.Orientation.Y, f(C), f(hp))
	for k = 2, 5 do
		local slot = patch["Slot" .. k]
		local sign = slot.PriceSign
		local stakes = slot.PriceSignStakes
		local uv = SIGN_UV[k]
		local pos = W(uv[1], uv[2], 3.5)
		local toGate = gateCentre - pos
		local n = Vector3.new(toGate.X, 0, toGate.Z).Unit
		sign.CFrame = CFrame.lookAt(pos, pos + n)
		local sp = Vector3.new(pos.X, 1.5, pos.Z)
		stakes.CFrame = CFrame.lookAt(sp, sp + n)
		local gui = sign:FindFirstChild("SignGui")
		if gui then
			gui.Face = Enum.NormalId.Front
		end
		local toArrival = (arrivalFlat - pos).Unit
		line ..= string.format(" | S%d dotGate %.2f dotArrival %.2f", k, sign.CFrame.LookVector:Dot(toGate.Unit), sign.CFrame.LookVector:Dot(toArrival))
		-- overlap check (precise): anything else touching the sign or its stakes (the bed it stands on and its own parts excluded)
		overlapParams.FilterDescendantsInstances = { sign, stakes, slot.Soil, slot.PromptAnchor }
		local hits = {}
		for _, part in ipairs(workspace:GetPartsInPart(sign, overlapParams)) do
			hits[(part:GetFullName():gsub("Workspace.Map.", ""))] = true
		end
		for _, part in ipairs(workspace:GetPartsInPart(stakes, overlapParams)) do
			hits[(part:GetFullName():gsub("Workspace.Map.", ""))] = true
		end
		local names = {}
		for n2 in pairs(hits) do
			table.insert(names, n2)
		end
		if #names > 0 then
			line ..= " OVERLAP[" .. table.concat(names, ",") .. "]"
		end
	end
	out[#out + 1] = line
end
return table.concat(out, "\n")
