--[[
	FishPose — the one place that decides how a fish model is held in world space.

	Fish model convention (Assets.fish): mouth/front = -Z, dorsal (top) = +Y, pivot = the
	PrimaryPart's centre (the mesh's bounding-box centre). A "Mouth" Attachment on the PrimaryPart
	marks where the hook goes.

	Why this exists: the old thrash pose did CFrame.lookAt(fish, lure) with the lure straight ABOVE
	the fish. A look direction parallel to the default up vector (+Y) is degenerate, so Roblox picks
	an arbitrary roll, and the fish rendered belly-up or on its side. Every pose here:
	  • builds the frame from a HORIZONTAL heading (never degenerate),
	  • then pitches the nose up/down by at most MAX_PITCH (60°),
	  • and only rolls a little (|roll| < 90° always).
	So the dorsal side always has a positive world-up component (UpVector.Y > 0): never upside down.
]]

local FishPose = {}

FishPose.MAX_PITCH = math.rad(60)
FishPose.HANG_PITCH = math.rad(38) -- hooked fish: hangs nose-up from the hook, back still up
FishPose.MAX_ROLL = math.rad(25)

local FALLBACK_HEADING = Vector3.new(1, 0, 0)

local function flat(v: Vector3, fallback: Vector3): Vector3
	local h = Vector3.new(v.X, 0, v.Z)
	if h.Magnitude < 1e-4 then
		local f = Vector3.new(fallback.X, 0, fallback.Z)
		return if f.Magnitude < 1e-4 then FALLBACK_HEADING else f.Unit
	end
	return h.Unit
end

--[[ An upright rotation (at the origin): nose along the horizontal part of `heading`, pitched
	`pitch` radians (positive = nose up), with an optional tail-wag yaw and a small roll. ]]
function FishPose.orient(heading: Vector3, pitch: number, yawWiggle: number?, roll: number?): CFrame
	local h = flat(heading, FALLBACK_HEADING)
	local p = math.clamp(pitch, -FishPose.MAX_PITCH, FishPose.MAX_PITCH)
	local r = math.clamp(roll or 0, -FishPose.MAX_ROLL, FishPose.MAX_ROLL)
	return CFrame.lookAt(Vector3.zero, h) * CFrame.Angles(0, yawWiggle or 0, 0) * CFrame.Angles(p, 0, 0) * CFrame.Angles(0, 0, r)
end

--[[ Facing along a movement direction (works straight up/down too): heading from its horizontal
	part (or `fallbackHeading` when it has none), pitch from its slope, clamped. ]]
function FishPose.along(direction: Vector3, fallbackHeading: Vector3): CFrame
	local horizontal = Vector3.new(direction.X, 0, direction.Z)
	local heading = if horizontal.Magnitude > 1e-4 then horizontal else fallbackHeading
	local pitch = if direction.Magnitude > 1e-4 then math.atan2(direction.Y, horizontal.Magnitude) else 0
	return FishPose.orient(heading, pitch)
end

--[[ The mouth's offset from the model pivot, in the model's own space (from its "Mouth"
	Attachment; falls back to the front of the model). ]]
function FishPose.mouthOffset(model: Model): Vector3
	local primary = model.PrimaryPart
	if primary then
		local mouth = primary:FindFirstChild("Mouth")
		if mouth and mouth:IsA("Attachment") then
			-- pivot = primary.CFrame * PivotOffset, so pivot-space = PivotOffset⁻¹ * part-space
			return (primary.PivotOffset:Inverse() * mouth.CFrame).Position
		end
	end
	local _, size = model:GetBoundingBox()
	return Vector3.new(0, 0, -size.Z / 2)
end

--[[ A hooked fish: the MOUTH sits exactly on `hook`, the body hangs below it nose-up, wriggling
	(intensity 0..1). `mouth` = FishPose.mouthOffset(model). Returns the model pivot CFrame. ]]
function FishPose.hooked(hook: Vector3, heading: Vector3, mouth: Vector3, t: number, intensity: number, pitch: number?): CFrame
	local rot = FishPose.orient(
		heading,
		(pitch or FishPose.HANG_PITCH) + math.sin(t * 9) * 0.12 * intensity,
		math.sin(t * 15) * 0.5 * intensity,
		math.sin(t * 11) * 0.3 * intensity
	)
	return CFrame.new(hook - rot * mouth) * rot
end

return FishPose
