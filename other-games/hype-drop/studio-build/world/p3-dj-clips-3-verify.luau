assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, chunk 3: numeric check of the four DJ clips. Plays each
-- KeyframeSequence in ServerStorage.RBX_ANIMSAVES.DJ_R15Rig on Workspace.DJ_R15Rig's own Animator
-- (KeyframeSequenceProvider:RegisterKeyframeSequence + Animator:StepAnimations, Edit) with the root
-- where the game puts the DJ (DeckSpot + Stage.RootHeightOffset, booth x 200), reads hands, head and
-- shoulder, then resets every joint and stands the rig back at (200, 0, 0), feet on y 0, facing +Z.
-- No camera, no selection, no play session. It changes nothing but the rig's pose and position.
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local ServerStorage = game:GetService("ServerStorage")

local rig = workspace:FindFirstChild("DJ_R15Rig")
assert(rig and rig:IsA("Model"), "Workspace.DJ_R15Rig is missing: run chunk 1")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
assert(humanoid and animator, "DJ_R15Rig has no Humanoid or Animator")
local root = rig:FindFirstChild("HumanoidRootPart")
assert(root and root:IsA("BasePart"), "DJ_R15Rig has no HumanoidRootPart")
local saves = ServerStorage:FindFirstChild("RBX_ANIMSAVES")
local holder = saves and saves:FindFirstChild("DJ_R15Rig")
assert(holder, "ServerStorage.RBX_ANIMSAVES.DJ_R15Rig is missing: run chunk 2")

local CX = 200 -- test booth x (the rig's own x)
local IN_GAME_ROOT = CFrame.new(CX, 4.5 + 3, -28) * CFrame.Angles(0, math.pi, 0) -- DeckSpot (cx, 4.5, -28) + 3, facing +Z
local HOME = CFrame.new(CX, humanoid.HipHeight + root.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0) -- feet on y 0
local JOG_L_TOP = Vector3.new(CX - 2.28, 7.84, -24.5) -- right-hand target (report 09 #F9)
local MIXER_TOP = Vector3.new(CX, 7.95, -24.5) -- left-hand target, on the faders (7.65..8.0)
local CAMERA_EYE = Vector3.new(CX, 13, 10) -- CameraPoint (A:1004)
local DECK_FRONT_Z, DECK_FRONT_TOP = -23, 7.65 -- the deck's front top edge (plateau)

local function part(name: string): BasePart
	return rig:FindFirstChild(name) :: BasePart
end
local function corners(p: BasePart): { Vector3 }
	local out = {}
	for _, x in { -0.5, 0.5 } do
		for _, y in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				table.insert(out, p.CFrame:PointToWorldSpace(p.Size * Vector3.new(x, y, z)))
			end
		end
	end
	return out
end
local function lowestY(p: BasePart): number
	local m = math.huge
	for _, q in corners(p) do
		m = math.min(m, q.Y)
	end
	return m
end
local function highestY(p: BasePart): number
	local m = -math.huge
	for _, q in corners(p) do
		m = math.max(m, q.Y)
	end
	return m
end
-- centre of a hand's lowest face or edge: the point that rests on the deck
local function contact(p: BasePart): Vector3
	local minY = lowestY(p)
	local sum, n = Vector3.zero, 0
	for _, q in corners(p) do
		if q.Y < minY + 0.02 then
			sum += q
			n += 1
		end
	end
	return sum / n
end
local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
-- true when the line from the camera eye to the part's highest point clears the deck's front edge
local function seenOverDeck(p: BasePart): boolean
	local best = -math.huge
	for _, q in corners(p) do
		if q.Z < DECK_FRONT_Z then
			local s = (CAMERA_EYE.Z - DECK_FRONT_Z) / (CAMERA_EYE.Z - q.Z)
			best = math.max(best, CAMERA_EYE.Y + (q.Y - CAMERA_EYE.Y) * s)
		end
	end
	return best > DECK_FRONT_TOP
end
local function pitch(p: BasePart): number -- degrees, negative = looking down
	return math.deg(math.asin(p.CFrame.LookVector.Y))
end

local joints = {}
for _, d in rig:GetDescendants() do
	if d:IsA("Motor6D") or d.ClassName == "AnimationConstraint" then
		table.insert(joints, d)
	end
end

local lines = {}
local function add(s: string)
	table.insert(lines, s)
end

-- the DJ at its in-game spot
rig:PivotTo(IN_GAME_ROOT)
add(string.format("root at test spot %s, look %s (expected (200, 7.5, -28), +Z)", tostring(root.Position), tostring(root.CFrame.LookVector)))

local function play(sequenceName: string, times: { number }, measure: (number) -> string)
	local sequence = holder:FindFirstChild(sequenceName)
	if not sequence or not sequence:IsA("KeyframeSequence") then
		add(sequenceName .. ": MISSING")
		return
	end
	-- the registered sequence loads asynchronously: play, then wait for the track's Length
	local function load(register: string): (AnimationTrack?, Animation?, string)
		local ok, id = pcall(function()
			return (KeyframeSequenceProvider :: any)[register](KeyframeSequenceProvider, sequence)
		end)
		if not ok then
			return nil, nil, register .. " failed: " .. tostring(id)
		end
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local track = animator:LoadAnimation(animation)
		track:Play(0, 1, 1)
		local waited = 0
		while track.Length <= 0 and waited < 5 do
			waited += task.wait()
		end
		if track.Length <= 0 then
			track:Stop(0)
			track:Destroy()
			animation:Destroy()
			return nil, nil, string.format("%s id %s never loaded (%.1f s)", register, tostring(id), waited)
		end
		return track, animation, string.format("%s id %s loaded in %.2f s", register, string.sub(tostring(id), 1, 24), waited)
	end
	local track, animation, how = load("RegisterKeyframeSequence")
	if not track then
		add(sequenceName .. ": " .. how)
		track, animation, how = load("RegisterActiveKeyframeSequence")
	end
	if not track or not animation then
		add(sequenceName .. ": " .. how)
		return
	end
	add(string.format("%s: %s; track Length %.3f Looped %s Priority %s", sequenceName, how, track.Length, tostring(track.Looped), tostring(track.Priority)))
	for _, t in times do
		track.TimePosition = t
		animator:StepAnimations(0)
		add(measure(t))
	end
	track:Stop(0)
	animator:StepAnimations(0)
	track:Destroy()
	animation:Destroy()
end

local function handOnTarget(side: string, target: Vector3): string
	local hand = part(side .. "Hand")
	local c = contact(hand)
	return string.format(
		"%s contact->target %.3f (flat %.3f, dy %+.3f), centre->target %.3f, seen %s",
		side,
		(c - target).Magnitude,
		(flat(c) - flat(target)).Magnitude,
		c.Y - target.Y,
		(hand.Position - target).Magnitude,
		tostring(seenOverDeck(hand))
	)
end

play("DJ_Groove", { 0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 0.999 }, function(t: number): string
	return string.format("  t=%.3f %s | %s | head %+.1f deg", t, handOnTarget("Right", JOG_L_TOP), handOnTarget("Left", MIXER_TOP), pitch(part("Head")))
end)

play("DJ_ArmsUp", { 0, 0.25, 0.5, 0.75, 0.999 }, function(t: number): string
	local headTop = highestY(part("Head"))
	return string.format(
		"  t=%.3f head top y %.2f | RightHand centre %+.2f lowest %+.2f above it | LeftHand centre %+.2f lowest %+.2f | head %+.1f deg",
		t,
		headTop,
		part("RightHand").Position.Y - headTop,
		lowestY(part("RightHand")) - headTop,
		part("LeftHand").Position.Y - headTop,
		lowestY(part("LeftHand")) - headTop,
		pitch(part("Head"))
	)
end)

play("DJ_Point", { 0, 0.2, 0.45, 0.7, 0.999 }, function(t: number): string
	local shoulder = (part("RightUpperArm"):FindFirstChild("RightShoulderRigAttachment") :: Attachment).WorldPosition
	local hand = part("RightHand").Position
	local dir = (hand - shoulder).Unit
	return string.format(
		"  t=%.3f RightHand ahead of shoulder in +Z %+.2f (dir %.2f, %.2f, %.2f) | %s | head %+.1f deg",
		t,
		hand.Z - shoulder.Z,
		dir.X,
		dir.Y,
		dir.Z,
		handOnTarget("Left", MIXER_TOP),
		pitch(part("Head"))
	)
end)

play("DJ_Hush", { 0, 0.2, 0.4, 0.65, 0.999 }, function(t: number): string
	return string.format(
		"  t=%.3f head %+.1f deg | RightHand lowest %+.2f above the jog top, LeftHand lowest %+.2f above the mixer top",
		t,
		pitch(part("Head")),
		lowestY(part("RightHand")) - JOG_L_TOP.Y,
		lowestY(part("LeftHand")) - MIXER_TOP.Y
	)
end)

-- back to rest, standing at home
for _, j in joints do
	pcall(function()
		(j :: any).Transform = CFrame.identity
	end)
end
rig:PivotTo(HOME)
local worst = 0
for _, j in joints do
	local ok, tf = pcall(function()
		return (j :: any).Transform
	end)
	if ok then
		worst = math.max(worst, tf.Position.Magnitude, (tf.LookVector - Vector3.new(0, 0, -1)).Magnitude)
	end
end
local lowest = math.huge
for _, d in rig:GetDescendants() do
	if d:IsA("BasePart") and d ~= root then
		lowest = math.min(lowest, lowestY(d))
	end
end
add(string.format("restored: root %s look %s, joint transforms off identity by %.4f, lowest part y %.3f, anchored %s", tostring(root.Position), tostring(root.CFrame.LookVector), worst, lowest, tostring(root.Anchored)))
return table.concat(lines, "\n")
