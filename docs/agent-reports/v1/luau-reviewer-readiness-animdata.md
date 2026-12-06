<!-- Filed by the Game Master, 2026-11-10, from workflow wf_63ddeb43-06f (release readiness, lens "animdata", read-only on git edf52257..ecd29008). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: PASS

## FINDINGS

### [MEDIUM] C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau 368-378 (callers 467, 697-711, 703-707; bodyParams 136-137)

The bridge assist's client-side bodyIn checks the live animated body, but the server's occupancy check sees the rest pose. The new crouch draws the legs 0.84 studs back, right over the cell the assist fills. On most Crouch_Walk frames the assist and its ghost outline therefore drop out, which probably turns smooth bridging into a stop at every block. Not confirmed in play: C161 has never run with this AnimationData. This does not block the publish because the server stays authoritative, but it should be verified in B8.

Evidence: Interact.luau:369-378 runs GetPartBoundsInBox over his own character parts (Include filter, box B*0.96). VoxelService.luau:322-341 runs the same test on the server. AnimationPlayer is a client module that writes Motor6D.Transform directly (AnimationPlayer.luau:1037-1039), and Transform does not replicate, so the server's box meets rest-pose legs under the root. The new clips set hip P z to 0.8438 (AnimationData.luau:3915, 3936, 4002-4007), and the legs hang from the root (CharacterRig.luau:17). I ran a geometry pass on the clip keys with rigid 0.75x2.25x0.75 legs and the pivots at Config.luau:177-186. That pass gives two results. Crouch_Walk has leg geometry below feetY-0.06 (the top of the 0.96 box of the support-level cell) on 12 of 16 frames, reaching 0.62 to 1.52 studs behind the root centre; the only clear frames are 4, 5, 12 and 13. Crouch_Idle has 0 such frames. The old crouch walk was clear on 6 of every 10 frames, which explains why C161 bridged without stopping (19/19) on the old pose. The assist target is cell+normal at the support's level behind him (Interact.luau:466-467). Its band is about 0.37 studs from the back edge at a 78 degree look, crossed in about 0.05 s at 7.2 studs/s, and the drawn legs hang exactly there. So bridgeAim usually returns nil, and showGhost hides the outline (697-711), until the edge guard stops him and the 0.2 s Crouch_Idle fade clears the dip: expect a stop of 0.1-0.2 s per block. The same mismatch at 703-707 refuses a crouched ordinary place into the cell behind him at foot or torso height when his root is more than 0.34 studs off his cell's centre toward it; the server would accept that place. The C160-C162 proofs ran before the install (roblox-playtester-release1.md:72; commit 209a6c3b at 16:45, then a6ffaaf3 at 16:54). The correctness review's statement that bodyIn mirrors cellOccupiedByCharacter exactly (luau-reviewer-controls-correctness.md:93) is true of the code, not of the pose each side sees. Confidence: 85% that the mismatch exists (it rests on Motor6D.Transform not replicating), about 50% that the per-block stop is noticeable in hand. If the server does see the animated legs, the fix below costs only a few refused sends (the cell resend is 0.5 s).

Fix: luau-scripter: make bodyIn test the rest pose the server sees, and delete the now-unused bodyParams (Interact.luau:136-137). Replace Interact.luau:368-378 with:

-- His own body is in the cell, by the server's own box: a place there is refused. The server never sees this
-- client's Motor6D.Transform, so its box meets his rest pose (each part at root * C0 * C1:Inverse()), not the drawn
-- one: the crouch draws his legs 0.84 studs back, over the very cell the bridge fills.
local REST_RIG = Config.Character.Rig
local REST_BOXES: { { Offset: CFrame, Half: Vector3 } } = {}
do
	local frames = CharacterRig.JointFrames()
	local function restOf(name: string): CFrame
		for motor, joint in REST_RIG.Pivots do
			if joint.Part1 == name then
				local frame = frames[motor]
				return restOf(joint.Part0) * frame.C0 * frame.C1:Inverse()
			end
		end
		return CFrame.identity -- the HumanoidRootPart
	end
	table.insert(REST_BOXES, { Offset = CFrame.identity, Half = REST_RIG.RootSize / 2 })
	for name, row in REST_RIG.Parts do
		table.insert(REST_BOXES, { Offset = restOf(name), Half = row.Size * REST_RIG.PxStuds / 2 })
	end
end

-- A cube (centre c, half size h, world axes) against a box, by separating axes on both boxes' faces. The rig turns
-- only about Y, so these six are enough.
local function cubeMeets(c: Vector3, h: number, box: CFrame, half: Vector3): boolean
	local d = box.Position - c
	local r, u, l = box.RightVector, box.UpVector, box.LookVector
	for _, a in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, r, u, l } do
		local reach = half.X * math.abs(r:Dot(a)) + half.Y * math.abs(u:Dot(a)) + half.Z * math.abs(l:Dot(a))
		local cube = h * (math.abs(a.X) + math.abs(a.Y) + math.abs(a.Z))
		if math.abs(d:Dot(a)) >= reach + cube then
			return false
		end
	end
	return true
end

local function bodyIn(cell: Vector3, character: Model): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end
	local c = Grid.Center(cell)
	local h = B * BRIDGE.OccupancyScale / 2
	for _, rest in REST_BOXES do
		if cubeMeets(c, h, root.CFrame * rest.Offset, rest.Half) then
			return true
		end
	end
	return false
end

Then re-run C161 (B8) with real input on the new AnimationData: crouched at the island edge, S held, a 78 degree look down, Use held. Pass condition: Place ok on each block with no stop at each edge (the root's z keeps rising between placements), plus the assist-off control.

### [LOW] C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau 492-551

RootMaxDegCrouch switches all at once on Base.Clip. Standing up or jumping during a swing, a mining loop or a drawn bow snaps the action's body turn by up to 8 degrees in one frame, and crouching during Swing_Heavy snaps it by up to 8.8 degrees.

Evidence: crouchPose (494) reads rig.Layers.Base.Clip, and play() sets Clip to the new clip at once with Blend 0 (379), so `under` is still the full 24-degree crouch while the limit is already 38. Example, a drawn Bow_Draw_New held at 24 degrees yaw: crouched, the limit allows 30-24 = 6 degrees. On the frame he stands up it allows 38-24 = 14 degrees, an 8-degree jump. Swing_Single (22.7 deg peak) and Mine_New (9.2-20.3 deg loop) jump the same way. Going into crouch, Swing_Heavy (38.8 deg, played for fist, block or food swings, 1124-1125) drops from 38 to 30 at once. Lean is not affected: it eases through LeanSmoothing (1001-1003). Only third-person viewers and Training see it. Confidence 80%.

Fix: luau-scripter, next touch: blend the limit along Base's crossfade. Replace 492-496 with isCrouchClip, crouchPose and crouchShare:

local function isCrouchClip(clipId: string?): boolean
	return clipId ~= nil and (clipId == PACK.CrouchIdle or clipId == PACK.CrouchWalk)
end

-- The crouch clips are his Base (Stance Crouch, or bridging): a swing over them tips him less, and he takes no lean.
local function crouchPose(rig: Rig): boolean
	return POLISH_ON and isCrouchClip(rig.Layers.Base.Clip)
end

-- How much of his Base is a crouch, 0 to 1 along Base's crossfade, so a swing's limit moves with the pose under it.
local function crouchShare(rig: Rig): number
	if not POLISH_ON then
		return 0
	end
	local base = rig.Layers.Base
	local now = if isCrouchClip(base.Clip) then 1 else 0
	if base.Prev and base.Blend < 1 then
		local was = if isCrouchClip(base.Prev) then 1 else 0
		return was + (now - was) * base.Blend
	end
	return now
end

In layeredAt, change the last parameter to `crouchAmount: number` and replace the limit lines 513-516 with:
			local limit = row.RootMaxDeg
			if limit and row.RootMaxDegCrouch then
				limit = limit + (row.RootMaxDegCrouch - limit) * crouchAmount
			end
			return under * turnWithin(own, under, limit)

In composeLayered, change line 526 to `local crouchAmount = crouchShare(rig)` and pass crouchAmount at 541 and 543. applyLean keeps `not crouchPose(rig)`. Re-run C60.

### [LOW] C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/Config.luau 2378-2402 (bow rows 2258-2264)

A crouched archer's drawn bow points about 18 degrees off his aim and his head turns about 20 degrees away. RootMaxDegCrouch 30 over the 24-degree crouch leaves only 6 of Bow_Draw_New's 24-degree body yaw, but the Neck keeps its full -26-degree counter-turn. Live v460 already showed this at about 16 degrees.

Evidence: In the Bow_Draw_New held pose (HoldLast, HoldForever, Config.luau:2262-2264), RootJoint's last key is yaw +24.0 and Neck's is yaw -26.0 (AnimationData.luau:152-196). Bow_Release_New starts at the same pose. AnimationPlayer.luau:513-518 scales the root turn by (30-24)/24 = 0.25 but applies the Neck as `under * own` at full strength. Net head yaw: about -2 degrees standing, about -20 crouched (old crouch with limit 38: 10-26 = -16). The shoulders are the clip's own and were aimed for a torso turned 24 degrees. Yaw does not add to the crouch's pitch, so the limit's reason (a chop over a crouch) does not apply here. Only third-person viewers see this. Matches force first person (MatchCamera); Training is third person.

Fix: luau-scripter, next touch: after the loop that ends at Config.luau:2402, add:

			-- The bow turns him about his own up, which a crouch's tip does not add to, and its Neck turns his head back by
			-- the same amount: a limit here leaves his head and bow 18 degrees off his aim.
			for _, id in { "Bow_Draw_New", "Bow_Release_New" } do
				rows[id].RootMaxDeg = nil
				rows[id].RootMaxDegCrouch = nil
			end

Standing nothing changes, because 24-28 degrees plus a lean of at most 7 already stays under 38. Re-run C60.

### [LOW] C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/CharacterRig.luau 90

The Torso is collidable, and the new crouch carries it 0.76 studs past the root's back face. Crouching with your back to a wall pushes the local player forward up to 0.76 studs, and walking backward while crouched stops about 0.76 studs short of a wall. crouch-clips.md flagged this to watch, but nobody has checked it.

Evidence: CharacterRig.luau:90 sets parts.Torso.CanCollide = true. The RootJoint pivot is at (0,12,0) px (Config.luau:161-165), the Torso is 8x12x4 px (153), and Crouch_Idle's RootJoint is P (0,-0.368,0.9152) at -24 degrees (AnimationData.luau:3953). In the root frame the torso's centre is then at (0,-0.34,+0.46) and its bottom-back corner at z +1.257, with the root's back face at +0.5. The crouch-clips report gives the same 0.76 (crouch-clips.md:139-142). Only the local character is affected, because it is the only one this client simulates. This is the mirror image of v460, where the old chest stuck out 1.17 studs past the front face. A 3-stud ledge with a wall behind it still leaves about 1.7 studs to its edge, so I expect no fall. Confidence 70% that the nudge is visible.

Fix: No code change needed now. roblox-playtester or computer-player, in a session that is drawing frames: crouch with your back against a block wall, and read the root's travel (at most 0.76 studs forward, no fall from a 1-block ledge with a wall behind it). Then crouch-walk backward into a wall and check the root stops about 1.26 studs from it.

### [LOW] C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/src-mirror/ServerStorage/VoxelTest/MetaHarness.luau 3330 (checked at 3404-3406)

The C56 Studio check still pins AnimationData version 2ef813e2e35a. The new data is 1a6839b341ed, so its next run will report a false failure ('data 1a6839b341ed'). This affects the Studio harness only, never players.

Evidence: MetaHarness.luau:3330 has `local C56_DATA_VERSION = "2ef813e2e35a"`, and line 3404 fails when e.version differs from it. The harness is Studio only (Main.server.luau:190-192). The pin's own reason, Keeper_Hammer's grip at MetaConfig.luau:305, still holds because Keeper_Hammer is byte-identical between the two versions; only the pin is stale.

Fix: luau-scripter, next touch: change it to `local C56_DATA_VERSION = "1a6839b341ed" -- the keeper's grip (MetaConfig) is keyed to Keeper_Hammer, unchanged since 2ef813e2e35a`, and update the version named in the MetaConfig.luau:305 comment to match.

### [LOW] C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau 371-374

Spamming crouch (Shift tapped faster than the 0.2 s Base fade) snaps the body. play() restarts a Base crossfade from the full previous clip, throwing away the half-finished blend. This is old behaviour, but the new pose's 0.84 to 0.92-stud translations make each snap more visible.

Evidence: play() sets Prev to the current Clip with Blend 0 (371-374), so a half-finished Idle-to-Crouch_Idle blend jumps to full Crouch_Idle before fading back. Stance resends every 0.12 s (Config.luau:540), and Idle and Crouch_Idle fade over 0.2 s (Config.luau:1111, 2372). A double tap within 0.2 s therefore jumps up to half the pose: legs 0.42 studs, torso 0.46 studs and 12 degrees. Remote viewers follow the server attribute, so they see it too. Confidence 60% that it is noticeable.

Fix: luau-scripter, optional next touch: in play(), reverse the crossfade when a Base loop goes back to the clip it is leaving. Replace 371-374 with:

	if layer.Clip and layer.Weight > 0 then
		if layer.Name == "Base" and row.Loop and layer.Prev == clipId and layer.Blend < 1 then
			-- Back to the loop it was leaving (a crouch tapped twice): the crossfade turns round where it stands.
			local backTime = layer.PrevTime
			layer.Prev, layer.PrevTime = layer.Clip, layer.Time
			layer.Clip, layer.Time = clipId, backTime
			layer.Blend = 1 - layer.Blend
			layer.Rate = rate or rateFor(clipId)
			layer.Target = 1
			layer.HoldTime = 0
			return
		end
		layer.Prev = layer.Clip
		layer.PrevTime = layer.Time
		layer.Blend = 0

prev:Lerp(next, b) equals next:Lerp(prev, 1-b), so the pose stays continuous.

## COVERED

Item 1, the AnimationData diff. I parsed both versions in full (edf52257 and ecd29008, 76 clips each) and compared them as data. Only Crouch_Idle, Crouch_Walk and Sneak differ, plus Version 2ef813e2e35a -> 1a6839b341ed; Fps is 30 in both, no clip was added or removed, and the other 73 clips are identical. The diff hunks are only at line 6, old 3911-4170 (Crouch_Idle and Crouch_Walk) and old 11682-11720 (Sneak). The mirror file is 391814 bytes, djb2 1710091370, LF only, and matches .mirror-manifest.json; art/anim/AnimationData.luau is byte-identical to the mirror.

Item 2, the clips are well formed:
- Same keys (Length, Loop, Tracks, Events {}), the same six joints, Loop true.
- Every T starts at 0, ends at Length and strictly increases; Q and P counts equal T counts.
- Quaternion norms within 0.002, no NaN or inf, and the first and last keys are equal on every track of every loop, so Crouch_Walk loops cleanly.
- Frame counts: Crouch_Idle 90 (3.0 s), Crouch_Walk 16 (0.5333 s, was 20 and 0.6667 s), Sneak 40. Sneak gains hip P tracks, which AnimationPlayer reads per track.
- Ranges: RootJoint X -24.0 to -23.4 at idle, and -24.5 to -23.5 walking with yaw up to 1.6 and roll up to 0.7. Neck +23.7 to +24.5, shoulders at most 9.4, hips 0 at idle and up to 26.6 walking. Hip P z is 0.8438, and RootJoint P is (0, -0.368 to -0.345, 0.892 to 0.933).
- These agree with computer-player-release1.md's play read (RootJoint -23.9, Neck +23.9, hips z 0.84, position (0,-0.36,0.91)). That report's crouch-walk RootJoint yaw -5.0 and roll 2.4 are larger than the clip's own sway, which fits a RootAdd action capped at 6 degrees from the C60 run going on at the same time. It is mislabelled as gait sway, but it is not a defect.

Item 3, readers of the three clips:
- AnimationPlayer loads clips at 199-221. strideRate uses RefSpeed 7, which fits 0.5333 s: 0.5333 x 7 / 2 = 1.87 = StrideStuds.Crouch.
- AudioCharacters then steps 3.85 times a second at 7.2 studs/s, against the clip's 3.86 plants a second. AudioProbe reads the same row.
- Sneak plays only with Polish off, and Theme.luau has POLISH_ENABLED true, so it cannot play live.
- CutsceneProbe C59/C60 and MetaHarness are Studio only.
- AnimationDataCard has no crouch names, so no names collide.
- ViewModel depends only on the camera zoom and ViewModelClips.
- Bots never get the Stance attribute (StanceService header). They show the crouch clips to clients only through PlaceTimes while placing (old behaviour).
- Murder Mystery has no crouch code, and cutscenes force Walk through Stance.Current().
- The cape (CapeJointC0) hangs 30 to 48 degrees back and stays behind the back-drawn legs.
- The new pose sits mostly inside the Hitbox: the legs' back face is at 1.215 against the Hitbox's 0.9, while the old chest stuck out 0.77 in front. The view gets no closer to a wall than when standing.

Item 4: I read tools/anim/check_pack.py first; it only reads, needs no Blender and writes nothing. I ran it with python -I from the scratchpad against art/anim/clips.before-polish.json, as crouch-clips.md says. Result: PROBLEMS 0, exit 0, with the same lines as the report. FEET Crouch_Walk: 16 of 16 frames, 5.7 to 7.0 studs/s against 7, deepest 0.00. SNEAK Crouch_Idle 0.0 deg / 0.000 / 0.0 and Crouch_Walk 1.9 / 0.029 / 1.5. HOLD Crouch_Walk: +15 to +19, +12 to +15 and +18 to +21 degrees. Only Keeper_Beckon, Keeper_Hammer, Keeper_Wave and Sneak differ from the saved file, all allowed.

Item 5, AnimationPlayer edge cases:
- Mid-air: airClip is checked before sneaking (668-681), so in the air Base is Jump_New or Fall_New. The crouch limit and the lean switch off and come back on landing, and nothing sticks.
- Sprinting into crouch: Sprint crossfades to Crouch_Walk over 0.15 s, the rate clamps at 1.6 for a few frames, and the lean eases to 0.
- Dying while crouched: the Death mask covers every joint, applyLean zeroes the lean (969-971), and updatePack returns early. Stance resets on Died and on CharacterAdded, and Current() returns Walk while dead, so the camera goal goes to 0.
- Crouch with a bow: HoldItem rest touches the right shoulder only; the drawn bow is the LOW finding above. Crouch speed times the draw scale (1.44 studs/s) clamps the rate at 0.5 and the feet slide, but the standing walk behaves the same way.
- No clip that owns the root without RootAdd, and leaves the hips alone, can play over a player's crouch. The keeper clips are NPC only, and every clip with mask all replaces both root and hips. So the torso and legs never come apart.

Scratch scripts: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\parse_anim.py, check_clips.py, legs.py, legs2.py, root_angles.py, bow.py, necks.py, euler.py.

## NOT CHECKED

- No Studio or MCP call was made (as instructed), so nothing was seen in play. The bodyIn bridging stop, the stand-up snap, the crouched archer's head turn, the back-to-wall push and the crouch-spam snap all come from static analysis and my own geometry on the clip keys.
- Finding 1 rests on Roblox not replicating client-written Motor6D.Transform (about 85% sure) and on GetPartBoundsInBox testing the parts' exact boxes; bounding boxes would make the dips deeper.
- The edge guard's exact stop position and the first-person camera height (taken as root + 1.5 - 0.6) are approximations.
- C59, C60 and C161 were not re-run. B7 (crouch stills) and B8 (C161 on the new AnimationData) stay PENDING FRAMES.
- Out of this lens: TouchActions, MatchHud, Theme, TrainingPanel, UIKit, the Stance camera-drop tween, and the bridge-assist rules other than bodyIn.
- The Sneak visual (the Polish-off path, which cannot play live) and phone performance were not checked.
