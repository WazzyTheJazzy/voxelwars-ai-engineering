=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", fix round 5 (playtest re-check 164 #1; decision 36)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/165-luau-scripter-drop4-1-fix5.md (I did not write this file. This message is the report for you to file.)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (decision 36); playtest: reports/v2/164-roblox-playtester-drop4-1-recheck.md
Mode: B targeted fixes
Task: On the player's own tend, change only Season.splashPoint so the WaterSplash lands beside the avatar, not behind it, in the default camera. Keep it on the soil and never inside the body. DirtPuff stays at the foot; GrowerBeds is unchanged. Prove it in play on a small giant and a Gold one.

Short version:
- I changed Season only.
  | Season | lines | bytes | djb2 |
  |---|---|---|---|
  | before (your original, the repo mirror at 726ae45) | 773 | 28788 | 2823962431 |
  | after (in Studio now) | 815 | 30943 | 3877900880 |
- **Which side:** the side of the TendAnchor bearing the camera is on. With the camera straight behind, which is the default after walking up, that is the player's right as they face the giant (−X at Bed1). If the player's own character hides that spot from the camera, the burst tries the other side at the same distance, then moves 1 stud further out on both sides, up to 6 studs.
- **I departed from decision 36 ("about 2 studs, pick a side") in two ways.** Play proved both were needed:
  1. **2 studs is not enough from straight behind with this avatar** (the ice knight with wings, about ±10° of screen):
     - On the small giant, no point on the near half of the rim shows (session S1, frames 00a and 00b).
     - On Gold, 2 and 3 studs are hidden too.
     - So the burst steps outward until a ray from the camera to the splash misses the player's own character.
     - Result: 6 studs on the small giant (2.94 outside the rim, still on the bed's Soil part) and 4 studs on Gold (on the rim).
  2. **A fixed side fails after the decision-29 camera turn.** Trail.faceToward stops the turn about 38° short of the giant, so the camera stays on its own side of the bearing.
     - When the camera starts on the player's left, the turn ends behind-left. The right-hand 2-stud spot is then behind the avatar: 4 of 4 rays blocked on Gold (P3).
     - So the side follows the camera.
- Studio has 53 scripts, 35520 lines, djb2 sum 115539164118, equal to the updated gated copy. mirror-gate PASSED with 0 findings.
- Three play sessions on the final build show the water beside the avatar in every frame: small from behind, Gold from behind, and Gold after a turn from the left. No game-script warning.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (each write was one guarded execute_luau call: the place assert, an expected-original bytes/djb2 check, plain-find hunks each found once, a check of the result against the draft, a loadstring compile, the write, and a bytes/djb2 read-back)
- StarterPlayer.StarterPlayerScripts.Client.Season (ModuleScript, 773 -> 815; 28788/2823962431 -> 30943/3877900880) [surgical]
  - Header lines 26-27: the burst "moved across, to the camera's side first, until the avatar does not hide it (report 164 #1)".
  - Four module-local constants after FLOAT_SECONDS, with a comment, written in the style of Season's other presentation constants. No Balance key:
    - SPLASH_SIDE_STUDS = 2
    - SPLASH_STEP_STUDS = 1
    - SPLASH_MAX_SIDE_STUDS = 6
    - SPLASH_SIGHT_STUDS = 0.6 (how high above the soil the camera's ray aims, into the splash)
  - splashPoint's comment and body (below).
  - Unchanged: Season.prizeTended still calls splashPoint once (line 552) and keeps `Fx.burst("DirtPuff", foot, nil)` at line 563. GrowerBeds is byte-identical (23653/1456831618).
  - Write history this round, chained from your original, with the old chunks kept in scratch d41f3/chunks:
    | step | bytes/djb2 | what it was | chunk |
    |---|---|---|---|
    | 1 | 28788/2823962431 -> 29488/671361944 | decision 36 as written: 2 studs right, at most the radius. S1: hidden. | Season-fix5a-install.luau |
    | 2 | -> 30617/3998657906 | adds the step-out, right side only (S2, S3) | Season-fix5b-install.luau |
    | 3 | -> 30943/3877900880 | the camera's side first, both sides at each step (P1-P3) | Season-install.luau |
  - The final function (load-bearing for the re-check):
```lua
local function splashPoint(body: BasePart): Vector3
	local foot = body.Position - Vector3.new(0, body.Size.Y / 2, 0)
	local bed = ClientState.prizeBed()
	if bed == nil then
		return foot
	end
	local anchor = bed.anchor.Position
	local toward = Vector3.new(anchor.X - foot.X, 0, anchor.Z - foot.Z)
	if toward.Magnitude == 0 then
		return foot
	end
	local radius = math.max(body.Size.X, body.Size.Z) / 2
	local out = toward.Unit
	local right = Vector3.new(out.Z, 0, -out.X) -- the player's right, facing the giant
	local function onRim(offset: number): Vector3
		local along = math.sqrt(math.max(radius * radius - offset * offset, 0))
		return foot + out * along + right * offset
	end
	local root = ClientState.root()
	local character = if root then root.Parent else nil
	if root == nil or character == nil then
		return onRim(SPLASH_SIDE_STUDS)
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local firstSide = if (eye - root.Position):Dot(right) < 0 then -1 else 1
	local sight = RaycastParams.new()
	sight.FilterType = Enum.RaycastFilterType.Include
	sight.FilterDescendantsInstances = { character }
	local across = SPLASH_SIDE_STUDS
	while across <= SPLASH_MAX_SIDE_STUDS do
		for _, side in { firstSide, -firstSide } do
			local point = onRim(side * across)
			local aim = point + Vector3.new(0, SPLASH_SIGHT_STUDS, 0)
			if workspace:Raycast(eye, aim - eye, sight) == nil then
				return point
			end
		end
		across += SPLASH_STEP_STUDS
	end
	return onRim(firstSide * SPLASH_MAX_SIDE_STUDS)
end
```
  - For an offset up to the radius the point sits exactly on the rim circle. Beyond the radius it sits on the soil beside the giant's side. Either way it is at least the radius from the foot centre, so never inside the body.
  - On a small giant the farthest point is 6 studs from the foot. Bed1's Soil is 24 x 24 (X 104 to 128), so the burst stays on the soil.

REMOTES:
- None (unchanged; remote-audit: 9 handlers, 10 callers)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None in Edit.
- The probes' watcher, the ProbeBursts/ProbeFreeze attributes and S1's ProbeMarkers lived only on the play client and were gone at each stop.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 3, hash 63511b45536c0867)

FIXES APPLIED:
- #1 [LOW] (164 #1) Season.splashPoint — the own tend's WaterSplash now lands beside the avatar. VERIFIED:
  - The chunk returned "Season: 4 hunks; 30943 bytes, djb2 3877900880, 815 lines; first line --!strict".
  - script_read of 179-201 (the new body) and of the tail 806-815 (`return Season`).
  - script_grep: the DirtPuff burst is still at `foot` (line 563), and splashPoint has one caller (line 552).
  - Play proof below.

PLAY PROOF, final build (30943/3877900880). Probes are in scratch d41f5/play/ (probe-5-a2, a3, b, c3).
- **Method:**
  - The character stands at Bed1's TendAnchor (116, 3.65, -142), facing the giant.
  - E is pressed via the MCP keyPress.
  - The probe freezes the splash's emitters (TimeScale 0) 0.3 s after the burst so the frame can hold it. Its real life is 0.5-0.9 s.
  - In P3 it waits a further 0.6 s for the 0.4 s turn to end before measuring.
  - Rays: 4 rays from the camera to the burst (0.2, 0.6, 1.0 and 1.4 studs up), tested against the own character only.
- **P1, small giant** (Mon 26 Oct; 800 -> 1060 lbs, radius 3.06). Frame 03.
  - Camera straight behind at (116.00, 8.25, -154.11), 0.02° off the giant, so no turn.
  - Burst at (110.00, 1.00, -129.00): 6 studs to the player's right, 6.00 from the foot centre, 2.94 outside the rim, on the soil and inside the Soil part, 90° off the bearing.
  - 14.32 studs from the anchor and the avatar: 13 ahead, 6 to its right.
  - Screen (1467, 587) against the character's (1277, 669), viewport 2554x1153.
  - Rays blocked: 0 of 4. At the 2-stud spot: 4 of 4.
- **P2, Gold giant** (Sat 21 Nov; 14,500 -> 15,260 lbs, radius 7.44, "Tended 29 days · Gold"). Frame 04.
  - Camera straight behind at (116.00, 6.75, -154.40), no turn.
  - Burst at (112.00, 1.00, -135.27): 4 studs right, on the rim (7.44 from the foot centre), on the soil, 32.52° off the bearing.
  - 7.83 studs from the anchor and the avatar: 6.73 ahead, 4 to its right.
  - Screen (1072, 476) against (957, 463), viewport 1914x793.
  - Rays blocked: 0 of 4. At the 2-stud spot: 4 of 4.
- **P3, Gold giant, camera turn from the left** (the decision-29 case). Frame 05.
  - Before the tend the camera was at (126.05, 9.80, -136.20): 10.05 to the player's left, 120° off the giant.
  - The tend's Trail.faceToward turn ended at (123.11, 9.80, -151.17): 7.11 to the left, looking 37.78° off the giant.
  - Burst at (118.00, 1.00, -136.17): 2 studs LEFT, on the rim, on the soil, 15.59° off the bearing.
  - 6.17 studs from the anchor and the avatar: 5.83 ahead, 2 to its left.
  - Screen (785, 468) against (957, 457).
  - Rays blocked: 0 of 4.
  - From the same camera, the right-hand 2-stud rim spot (the fixed-side rule) was blocked 4 of 4. Its screen point is (898, 432), inside the avatar's outline.
- **Small giant after a turn** (worked out, not played): the turn ends at the same camera spot whatever the size, since the reach is 13 studs. The 2-stud spot on the camera's side then sits about 23° from the avatar's centre, against 19° on Gold in P3.
- I viewed every frame before citing it. Each shows the water beside the avatar: right of the right wing in 03, at the giant's base on the right in 04, at the giant's base on the left in 05.
- Console: only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" in every session. No game-script warning or error.

EARLIER SESSIONS, intermediate builds (why I departed from decision 36):
- **S1** (build 29488, decision 36 as written), small giant, camera straight behind at (116, 8.25, -154.11):
  | marker | studs to the side | rays blocked | in the frame |
  |---|---|---|---|
  | on the bearing | 0 | 4/4 | hidden |
  | 2 studs on the rim | 2 | 4/4 | hidden |
  | the rim's side | 2.78 | 4/4 | hidden |
  | beyond the rim | 3 | blocked | hidden |
  | beyond the rim | 4 | blocked (the ray is conservative) | just visible |
  | beyond the rim | 5 | clear | visible |
  - The real 2-stud burst landed at (114.00, 1.00, -131.31) and was not visible. Frames 00a (markers) and 00b (no water).
- **S2 and S3** (build 30617, right side only): frames 01 and 02. Superseded, but the bursts landed at exactly P1's and P2's points.

SAVED FRAMES: T-Interactive/games/giant-pumpkin/reports/v2/165-scripter-captures/
- Final build:
  - 03-final-small-straight-behind-water-right-of-avatar.jpg (P1)
  - 04-final-gold-straight-behind-water-right-of-avatar.jpg (P2)
  - 05-final-gold-after-turn-camera-left-water-left-of-avatar.jpg (P3)
- Evidence for the departures:
  - 00a-small-markers-straight-behind.jpg (S1)
  - 00b-small-own-tend-2-studs-hidden.jpg (S1)
- Superseded build: 01-small-own-tend-water-beside-avatar.jpg and 02-gold-own-tend-water-beside-avatar.jpg (S2 and S3).
- Every frame shows the bed sign "Partydude896's Prize Pumpkin", which is Aiden's account name. Internal only.

PLAY SESSIONS: 6, each under DevPlayLock and each under 3 minutes.
- Each used DevSeasonClock and DevSeedJson (tutorialStep 6, a season block). Small: clock 1793019300, lbs 800. Gold: clock 1795265700, lbs 14500.
- 12:55 keeps the growers' 13:00 tends out of the window.
- Real tau at the P starts was 130, 242 and 339, clear of the 540-600 ceremony.
  | session | lock | length |
  |---|---|---|
  | S1 | 1792221190 | 151 s |
  | S2 | 1792221792 | 86 s |
  | S3 | 1792221928 | 90 s |
  | P1 | 1792223080, cleared 1792223177 | 97 s |
  | P2 | 1792223192, cleared 1792223274 | 82 s |
  | P3 | 1792223289, cleared 1792223379 | 90 s |
- The lock, DevSeasonClock and DevSeedJson were cleared in the call right after each stop.
- The final Edit sweep found no Dev* or Probe* attribute, no ProbeMarkers, no AgentHelpers, and DevPlayLock is nil. Studio is in Edit.

GATED COPY (scratchpad …/d41f3):
- gate/: 53 scripts, 35520 lines, djb2 sum 115539164118. Its Season row equals Studio.
- mirror-gate PASSED at 2026-10-17T07:50:21.548Z with 0 findings and 0 blocking: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (v3, hash unchanged), selene 0, stylua 0. A copy of the result is at d41f5/gate-d41-fix5.json.
- StyLua --check is clean on the draft, and check-lines reports LINES CLEAN.
- Final inventory: Studio has 53 scripts with a djb2 sum of 115539164118.
  - compare-inventory against the gated copy: 0 problems.
  - Against the repo mirror (726ae45), only Season differs, and 0 server scripts changed.
- Rollback in Studio: a guarded write of the repo mirror's Season (28788/2823962431) over 30943/3877900880.

SELF-REVIEW:
- This is client-only presentation: no remote, no server change, no new connection, no per-player state.
- Cost: at most 10 raycasts per own tend, filtered to the own character.
- No character (respawning): the burst goes 2 studs right on the rim, with no ray. No bed, or the anchor at the foot: the foot, as before.
- First person: the eye is inside the head, and a ray starting inside a part does not hit it, so the first 2-stud spot is normally clear.
- The pre-turn camera is used for the side and the ray. In a turn case that camera is more than 60° off the giant, so its line to the rim misses the avatar. The 2-stud spot on its side is taken, and after the turn it shows beside the avatar (P3).
- The 6-stud cap: an avatar wider than this one, seen from straight behind on a small giant, could still hide the 6-stud spot. The burst then goes 6 studs out on the camera's side anyway. With this avatar, 6 was clear (P1).

VERIFICATION:
- [x] Every script read back after writing; bytes, djb2 and line counts match; --!strict on line 1
- [x] Remote cross-reference unchanged: 9 handlers / 10 callers (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385)
- [x] No handler touched; the server is byte-identical (E5, R3)
- [x] No DataStore change (E4); SCHEMA_VERSION = 3
- [x] No Balance key; the four new values are named module constants; no loadstring in game code (E3); no permission flag (E2)
- [x] Instances proved: the inventory equals the gated copy; the Edit sweep is clean
- [x] get_console_output clean (in play and in Edit)

ISSUES:
#1 [LOW]: Decision 36's wording no longer matches the build
Location: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md, decision 36 (164 #1)
Expected: "about 2 studs sideways along the rim … pick a side"   Actual: the camera's side first, 2 studs, then 1 stud further on either side while the own character hides it, up to 6. On a small giant seen from straight behind it lands just outside the rim, on the soil.
Impact: none for players. The architecture record is out of date.
Fix: architect / Game Master — record the rule as built (evidence: frames 00a, 00b and 05, and the S1 table), or send it back.
#2 [LOW]: After the turn from the left, a hanging lantern on the bed's beam covers part of the avatar's head
Location: frame 05 (P3); the camera is at (123.11, 9.80, -151.17) after Trail.faceToward
Expected: a clear view of the avatar   Actual: the lantern's lit block sits in front of part of the head; the giant and the water are visible
Impact: cosmetic and pitch-dependent. Not caused by this fix.
Fix: Game Master to judge (experience-designer or world-builder). No scripter change.

WAITING ON AIDEN:
- None

TOTAL: 1 script changed (Season 773 -> 815); Studio 53 scripts, 35520 lines
READY FOR REVIEW
