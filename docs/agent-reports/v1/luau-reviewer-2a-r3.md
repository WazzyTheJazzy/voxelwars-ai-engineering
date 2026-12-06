<!-- Filed by the Game Master verbatim from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-11. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, slice 2a, re-review after fix round 2
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-2a-r3.md (not written: my harness forbids report files; returned for the Game Master to file)
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md
Task: FOCUSED re-review of fix round 2 (0a298e98..3d3bb887): WardrobeRules.FollowCamera, WardrobeStage.stepCamera, the WardrobeHarness Shots sweep and mark, and WardrobeProbe.feedText. Also rule on the scripter's exact-return deviation and on the 88.9% worst case at 667×375, and confirm nothing else moved.
Scope: FOCUSED.
- Read the whole diff in context: WardrobeRules 393-446, WardrobeStage 743-779, WardrobeHarness 132-146 and 332-470, WardrobeProbe 648-658.
- Re-ran the Follow math off-Studio with the shortcut included, sampling every 0.5° at 844×390 and 667×375, at zoom 0.6, 1.0 and 1.6. The port is the same 1:1 port of SolveShot, FollowCamera and Project that matched the scripter's earlier figures.
- Ran one read-only Edit chunk: hashes, plus an engine test of the shortcut's float equality.
- Out of scope: everything outside the diff.
Completeness: every changed function was read to its end.
- The numstat is exactly WardrobeRules +45/-5, WardrobeHarness +46/-10, WardrobeProbe +2/-2, WardrobeStage +11/-3, plus the manifest.
- The mirror did not change between 337a7026 and 0a298e98.
- Studio hashes match the 3d3bb887 manifest for the changed files, and the other five are unchanged since round 1:

| Script | bytes / djb2 | Status |
|---|---|---|
| WardrobeRules | 24139 / 1877051182 | changed |
| WardrobeHarness | 46375 / 34391982 | changed |
| WardrobeProbe | 47685 / 2559637496 | changed |
| WardrobeStage | 39955 / 1675295098 | changed |
| Wardrobe | 54744 / 3579998245 | unchanged |
| Theme | 70830 / 2879674340 | unchanged |
| MetaUI | 69386 / 3183157612 | unchanged |
| CosmeticService | 16943 / 2494150656 | unchanged |
| StatsService | 40407 / 1721791440 | unchanged |

- The place has 143 scripts.
Play session: none. Studio was in Edit only, and every read was in Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (master at 3d3bb887). Plus the 2 unmerged remote-audit findings, which are unchanged.
- R1 ServerScriptService/Server/Services/ClassKitService.luau:257 — FIX (deferred to K2) → issue #1. It stays below HIGH for the reasons given in rounds 1 and 2: pre-existing, fully validated, and the Gem path is off until K3.
- R1 ServerStorage/VoxelTest/TrainingHarness.luau:4564 — FALSE POSITIVE. It is a Studio-only, log-only counter, loaded only under Config.IsStudio (Main.server.luau:208, MetaHarness.luau:4154). It is not blocking, so no GATE-CLEAN.

ROUND 2 FIXES:
- r2 #1 (Follow camera re-aimed with no roll, FOV widened at the cage, ease toward the moving target): VERIFIED.
  - FollowCamera is my r2 block plus one deviation, judged below. stepCamera is my r2 block verbatim.
  - My port reproduces the scripter's numbers exactly:
    - centre error 0.000 px at every angle;
    - FOV 52 to 60;
    - 0 cameras outside the cage;
    - worst inside, on its measure (area of the 8-corner bounding rect), 95.3% at 844/772 and 88.9% at 667.
  - My round-2 99/99/96% figures were a 6×6×6 volume sample of the box, which is a looser measure. Both measures agree that the worst frame is lap angle 180° at FOV 60.
- r2 #3 (WardrobeProbe.feedText): VERIFIED. Both patterns are wrapped as `(string.gsub(token, "%p", "%%%0"))`, the same escape as Wardrobe.literal. The parentheses keep only the string, and the function replacements are unchanged.
- Harness sweep and mark: VERIFIED.
  - The sweep asserts:
    - FollowCamera's camera inside the cage;
    - the Follow box centre within FOLLOW_CENTRE_PX (1) of the free rect's centre, through Project (a target behind the camera reads as huge, so it fails);
    - the FOV inside [FovMin, FovMax] ± EPSILON.
  - Controls: the unclamped lap offset leaves the cage, and the clamp-only camera (round 1's) lands off centre. The mark's control needs all three: corners, unclamped and off-centre.
  - The real centre assertion can now fail, and the new control does fail it: about 39-44 px off at 135°, 180° and 225°, on 4 cases, giving 12.
  - In scope at the sweep: `cf`, `fov` (SolveShot's), `free`, `fixture`, `camera`, `EPSILON`.
  - Evidence as the Game Master reports it: "105 cases, 32 follow angles, 0 fail | control 8 corners outside, 12 unclamped follow cameras outside the cage, 12 clamped-only follow cameras off centre". This matches my expectation word for word.

RULINGS:
- Deviation `if position == raw then return cf + offset, fov end`: ACCEPT, and the exact equality is sound.
  - Both sides come from the same float32 addition:
    - `raw` is the Vector3 sum `cf.Position + offset`.
    - `(cf + offset).Position` adds the same two operands.
    - clampToBox's `p:Max(cage.Min):Min(cage.Max)` returns each in-range component unchanged.
    - `cf.Rotation + clamped` puts exactly `clamped` in the position.
  - The engine agrees: I ran 20,000 random poses and offsets inside the cage in Studio's Edit VM, comparing `(cf + offset).Position` with `cf.Position + offset`. Mismatches: 0.
  - If equality ever failed, the fallback is the re-aim branch, which returns the same pose up to rounding: 0.0000° deviation at lap angle 0 with an unclamped, centred shot. So the shortcut can only make the result more exact, never wrong.
  - One edge, harmless: at zoom 1.6 SolveShot itself clamps the solved shot, which is then 17.6 px / 11.7 px off centre at lap angle 0. The shortcut returns that pose only at exactly angle 0, and every later frame re-aims to the centre.
  - This cannot show as a jump:
    - SetChip resets Zoom to 1, so a 1.6 zoom can only be set mid-lap, where the angle is not 0.
    - LapAngle is exactly 0 only on the chip-select frame, and that frame starts a 0.6 s ease.
- 88.9% worst case at 667×375: acceptable for 2a. No change is needed now.
  - At lap angle 180° and FOV 60 on 667×375, the strip is y 66..157 and the Upper box's projected rect is y 60.8..163.2. That puts 5 px of the box's empty air above the head and 6 px of lower chest outside.
  - The clone's head (y 5.35..7.15 in stage space) projects to y 78.8..116.4, fully inside with 12 px above it, and the shoulders are inside too.
  - The crop lasts only for the frames near the front of the lap, on the smallest phone landscape size, at the FOV cap.
  - If the frames session still finds it tight, the fallback is one row for the architect: a phone-only FovMax for the Follow shot (about 66°), or a smaller Solve.FollowBox. That is a tuning decision, not a code defect.
  - What the frames session must check is listed under Not confirmed.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: ClassKit_Buy has a handler and no client caller (R1, carried from K1)
Location: ServerScriptService.Server.Services.ClassKitService:257 (mirror: ServerScriptService/Server/Services/ClassKitService.luau:257)
Expected: every handler has a caller.   Actual: none until K2.
Impact: none live. The handler validates everything (Guard, IsId, row Kind, GemRefusal), and GemEnabled stays false until K3.
Fix: luau-scripter (K2) — wire WardrobeOffer.PriceRow.GemButton to `Net.Get("ClassKit_Buy"):FireServer(pack.Key)` (architecture-wardrobe.md section 8). If K2 drops the Gem path, delete the handler.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82. This round adds no purchase path.
- ProcessReceipt count: 1, at ReceiptService:82. This round does not touch it.
- PolicyService: not applicable. No paid random item or trading path changed; the room's chest lines are unchanged since round 1.
- Free text between players: none. The probe's feed sample still uses only Cosmetics row text, DisplayName and "Practice Dummy", and no TextBox was added.
- Client-supplied amount/reward/position/outcome: none. No remote changed; Locker_Equip is unchanged.

VERIFIED CORRECT:
- Security: no remote, handler or FireServer added or changed in this round. FollowCamera is pure, and the harness and probe stay Studio-only.
- Data: no data code touched; StatsService is 40407 / 1721791440 in Studio.
- Memory and lifecycle:
  - stepCamera adds only locals. No connection, instance or table was added.
  - The ease now runs CamFrom → toCf. CamFrom is the pose that was on screen, so the doubled lap offset during an ease is gone.
  - Under reduced motion there is still no follow (the camera holds, per contract).
- Cross-system:
  - FollowCamera's two callers both use the new signature: WardrobeStage:759 and the harness sweep.
  - Everything FollowCamera uses is defined above it: FollowBox, LapPoint, Project, clampToBox, focalPx, SOLVE and ROOM.
  - viewportOf is defined at WardrobeStage:175.
  - Camera.Focus still frames BoxFor(row, free, lapAngle).Center, which equals FollowBox(angle).Center, the point FollowCamera centres.
  - The camera is never inside the clone or podium, nor past the subject:
    - at least 14.8 studs from the Upper box centre;
    - Y at least 11.8 against the head top at about 7.2;
    - depth to the target positive at every sampled angle.
- Conventions: --!strict kept, task.* only. FOLLOW_CENTRE_PX is a named test tolerance, and no magic numbers were added to game code.
- Not confirmed:
  - The Follow framing on screen. In the frames session, on Drop Trail with the sheet expanded:
    - at 844×390, take stills near lap angle 0 and 180°: the clone's upper body centred in the strip, with no wall or prop (corner rack, chair, side beams) in the way;
    - at 667×375, take a still near 180°: the head top and shoulders inside the strip.
  - Still pending from earlier rounds:
    - walkthrough steps 4-10 and 12 by real input;
    - the regression set under WardrobeProbe RoomOff: C30, C50-C53, C57, C60, C62, C81, C87, C89, C125 and C127 not run; C130 at 6/8 and C150 at 3/8; C162's id unknown;
    - C133 Frames: Light, Test 7 memory, the glyphs `›` `×` `·`, and the Look stills.

WAITING ON AIDEN:
- None new. The two standing studio_ui asks remain as filed: the place save now that 2a's review passes (pending its play proof), and the display-awake frames session that covers the checks above.

FIX ORDER: n/a for 2a. #1 is in K2.

VERDICT: PASS

---
GAME MASTER DECISION (2026-11-11): accepted. 2a code review loop closed at round 3 (rounds: NEEDS FIXES → NEEDS FIXES → PASS). Next: step 4b ui-designer on the room GUI (visual only), ui/99 again, then the frames session with Aiden, roblox-playtester and computer-player. Follow-shot stills (844 at 0 and 180 degrees, 667 at 180 degrees) added to the frames session list.
