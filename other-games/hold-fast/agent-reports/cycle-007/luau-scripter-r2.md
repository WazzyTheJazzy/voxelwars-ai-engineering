=== SCRIPTER REPORT ===
Cycle: 7
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-007/luau-scripter-r2.md
Architecture: gamemaster/architecture.md (round-2 patches R1-R65; read: roblox-architect-r2.md in full, Scripts Detail GuideTrailRules 1182-1268 and GuideTrail 1270-1424, Config Guide.Trail rows 1732-1750, Script Modifications "Cycle 7 round 2", Build Order "M1 trail round 2" and the GuideTrailRules check 3264-3334)
Mode: E cross-cutting
Task: Build Order "M1 trail round 2" step 2: Balance, GuideTrailRules, GuideTrail: clear-chevron counting, the one-shot look-down tilt, the near-camera/on-screen draw rule, and opaque 5/3/1 arrowheads with row clipping. Plus Aiden's decision (2026-09-26, relayed by the Game Master): TiltSteps = {1, 2}.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 300 -> 319 lines, 11926 -> 13265 bytes) — Guide.Trail becomes 48 keys: FadeStuds and FadeSteps removed; WidthStuds 3 -> 5; RowNarrowStuds 2, NearCameraStuds 9, TiltEnabled true, TiltSteps {1, 2} (Aiden's decision, not the architecture's {1, 2, 5, 6, 7}), TiltPitchDeg 50, TiltSeconds 0.8, TiltDelaySeconds 0.4, TiltHiddenChevrons 3, TiltInputDeg 0.75, TiltKeepDeg 3, TiltMinZoomStuds 2 added, each commented. Guide stays at 47 keys; deepFreeze covers TiltSteps. [3 hash-gated hunks, then 1 hash-gated hunk for TiltSteps]
- ReplicatedStorage.Shared.GuideTrailRules (ModuleScript, 744 -> 827 lines, 24542 -> 27708 bytes) — KEY_TYPES / POSITIVE_KEYS / INTEGER_KEYS / GRID_KEYS follow the rows; new NON_NEGATIVE_KEYS; the round-2 validate rules (Tip row keeps a cell: WidthStuds - 2 x RowNarrowStuds >= 0.5; NearCameraStuds / TiltDelaySeconds / TiltMinZoomStuds >= 0; TiltSteps whole in 1..8; TiltPitchDeg < 75; TiltKeepDeg >= TiltInputDeg; TiltHiddenChevrons <= Chevrons); `fade` becomes `rowsShown`; new pure `tiltEase`, `pitchDeg`, `withPitch`; header comments. Routes, detours, window, slots, band and settle are byte-identical. [rewrite: one hash-gated whole-Source write from 13 plain-find hunks, compile-checked]
- StarterGui.ShipHud.GuideTrail (ModuleScript, 1143 -> 1573 lines, 38279 -> 53258 bytes) — [rewrite: whole Source uploaded in 6 hash-verified pieces through a temporary ServerStorage StringValue (created and destroyed in this cycle), assembled, total hash-gated, compile-checked, then written]
  - Snapshot type gains `step`. Row sizes come from RowNarrowStuds (5/3/1); ROW_WIDTH_STEP_STUDS goes.
  - Per-row visibility: per-part Transparency is only SHOWN (0) or GONE (1), written on change. Placement records each slot's window flags (Mid always; Tip and Base from `rowsShown`).
  - updateVisibility (every frame, after placement; at most 16 projections): the tick's avatar box (8 root-space corners from `character:GetBoundingBox()`, read at the tick only) placed by this frame's root CFrame; a chevron shows only while its Mid centre is visible and at least NearCameraStuds deep; on screen by GuideRules.isOnScreen with the leave margin; clear unless inside the avatar's screen box and deeper than its nearest corner (no box when a corner is nearer than Guide.NearClipStuds). onScreen = clear >= OnScreenMinChevrons with the one-MarchSeconds hold. Writes GuideTrailDrawn, GuideTrailOnScreen, GuideTrailClear and GuideTrailHidden on change.
  - The look-down tilt in one `_tilt` table: eligibility and the helm restore at the tick (tiltTick), the trigger in render (tiltTrigger), the ease in a temporary `HoldFastGuideTilt` binding at Camera+2 (tiltStep in pcall) that writes only workspace.CurrentCamera.CFrame's pitch about Focus; GuideTrailTilt / GuideTrailTiltFrom attributes; Guide.Trail.TiltEnabled switch; UserInputService.VREnabled read once in start.
  - hide() also clears Clear/Hidden and resets the on-screen hold, and never stops an ease; destroy() also unbinds an ease and resets the tilt to Idle.

REMOTES:
- None (no remote added, removed or changed; no server script touched)

INTERFACE CONTRACT:
- Attributes (client-local on PlayerGui.ShipHud.GuideLayer, one writer: GuideTrail; read by the play-test snippets and, through `_trail.onScreen`, GuideView's mode Trail):
  - GuideTrailClear (number, render): chevrons shown, on screen and not behind the avatar's screen box.
  - GuideTrailHidden (number, render): on screen minus clear.
  - GuideTrailOnScreen (boolean, render): clear >= OnScreenMinChevrons, held one MarchSeconds.
  - GuideTrailDrawn (number, render): chevrons with a row shown.
  - GuideTrailTilt (string): Idle, Tilting, Tilted, Restoring, Done or Off; start writes Idle (Off when TiltEnabled is false).
  - GuideTrailTiltFrom (number, 1 dp): the pitch the last tilt started from.
- Camera: only `workspace.CurrentCamera.CFrame`, only inside the bound ease (and the one reduced-motion restore write at the helm); never CameraType, CameraSubject, Focus, FieldOfView, zoom or any Player/UserGameSettings camera property.
- Functions: GuideTrailRules.rowsShown(u, uMin, uMax): (boolean, boolean); tiltEase(t); pitchDeg(look); withPitch(look, pitchDeg). GuideTrail's start/update/render/hide/destroy signatures are unchanged, so GuideView is untouched.
- Config keys: Balance.Guide.Trail.WidthStuds = 5, RowNarrowStuds = 2, NearCameraStuds = 9, TiltEnabled = true, TiltSteps = {1, 2}, TiltPitchDeg = 50, TiltSeconds = 0.8, TiltDelaySeconds = 0.4, TiltHiddenChevrons = 3, TiltInputDeg = 0.75, TiltKeepDeg = 3, TiltMinZoomStuds = 2; FadeStuds and FadeSteps removed; the other 36 rows unchanged. Guide.NearClipStuds (existing) is read for the avatar box.
- Authority: none moves; presentation and the local camera only.

INSTANCES CREATED:
- None persistent. ServerStorage.GuideTrailUploadScratch (StringValue) held the six upload pieces and was destroyed in the writing chunk (verified absent). Edit test instances (clone module trees, a test character with a 4.9 x 8.4 body, a Sloop clone, an unparented test Camera) were destroyed in their chunks. Workspace.Map holds 156 BaseParts; Workspace.CurrentCamera has 0 children. ServerStorage.AgentHelpers (the Game Master's 2 helper modules) was left alone.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A (mode E)

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Read-back djb2/bytes/lines equal the prepared StyLua- and Selene-clean files: Balance 3608842131/13265/319, GuideTrailRules 476960666/27708/827, GuideTrail 172388415/53258/1573. script_read of the tails of all three shows the expected last lines.
  - Whole place: 20 game scripts, 20/20 djb2 as expected, 20/20 compile, 20/20 `--!strict`. Untouched and byte-identical: GuideView 160380790, GuideRules 2142716345 and the other 15 (HudController 4103206372, UIAnimations 3772548571, every server script, ShipVisuals, DeckFollow, Content, ShipMath, VoxelParts). GuideView still compiles with +12 and +13 extra locals and fails at +14 (187 of 200).
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1) — unchanged (2 client fires, 2 handlers).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3) — no handler touched.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2) — the tilt reads only Guide.Trail rows and Guide.NearClipStuds; named structural constants only (ROW_BASE/MID/TIP, SHOWN/GONE, BOX_CORNERS, TILT_* states, FIRST/LAST_GUIDE_STEP, MAX_TILT_PITCH_DEG, MIN_TIP_STUDS, FLAT_EPSILON).
- [x] Instances proved with search_game_tree / inspect_instance — no persistent instance created; scratch StringValue absent; Map 156 BaseParts; Camera 0 children.
- [x] get_console_output clean (or: 0 lines) — empty after both play sessions; the Client LogService history held 0 warnings or errors.
- [x] GuideTrailRules check (the architecture's round-2 chunk verbatim, against unparented clones): `0 failed` — all routes incl. the three round-1 rows, window/march/arrived/settle, band/rows, zone, withPitch, tiltEase, validate. After the TiltSteps {1, 2} change, validate() is still empty (the route rows do not read TiltSteps).
- [x] GuideRules check (architecture chunk verbatim, against clones): `0 failed` (32 resolve, 16 coach, 10 edge); GuideRules.validate() empty; Guide.Trail has 48 keys, no FadeStuds or FadeSteps, frozen (TiltSteps too).
- [x] Negative validate cases on a patched Balance clone, each exactly one line: TiltSteps {0} -> "TiltSteps[1] = 0 is not a GuideStep in 1..8"; TiltPitchDeg 80 -> ">= 75"; TiltKeepDeg 0.5 -> "< TiltInputDeg"; TiltHiddenChevrons 9 -> "> Chevrons"; RowNarrowStuds 2.25 -> "off the 0.5 grid"; WidthStuds 4 -> "WidthStuds - 2 x RowNarrowStuds < 0.5".
- [x] Extended Edit exercise (clone modules; test avatar 4.9 x 8.4 on the spawn box; unparented test Camera, 12.5 studs behind the head, so the Studio viewport never moved):
  - spawn trail, camera 15° behind: drawn 7, clear 0, hidden 7 (round 1's failure reproduced); at 50°: clear 4, hidden 3, onScreen true;
  - camera turned away: drawn 0, every row gone;
  - camera straight down: only the 3 chevrons at least NearCameraStuds deep shown;
  - aboard at BoardPoint facing the bow: drawn 1 (the chevron at the feet, 2 rows), hidden 0; facing the helm at 15°: clear 0, hidden 5; at 50°: clear 3;
  - every read: translucent 0 (every part's Transparency is 0 or 1) and every chevron shows 3 rows, 2 rows or none; Off removes the folder; tilt Idle after start and after Off.
- [x] In-play spawn tilt check (Studio in front: Client RenderStepped 31 per second, Heartbeat 30; no camera input):
  - timeline from a watcher started right after play began: trail Shown, tilt Idle at 15.0° -> Tilting at +0.16 s (hidden 6, clear 1) -> Tilted at +0.98 s (0.82 s ease) at 50.0°, clear 4, hidden 3;
  - Visibility snippet (architecture's, verbatim), three reads 0.3 s apart in the first session: tilt=Tilted from=15 pitch=50.0 dist=12.5 mode=Trail; clear 3 / 4 / 4, each equal to aClear; hidden 3; offScreen 0; translucent 0; avatar box 4.7 x 8.1 x 2.6;
  - pass lines met: Idle -> Tilting -> Tilted within 3 s, pitch 50 ± 1.5, GuideTrailClear >= 3, from 15 ± 2, mode Trail.
  - Both play sessions stopped; get_studio_state: Edit.
- [x] Code audit (grep of the prepared file, byte-identical to Studio): the only camera write is `camera.CFrame = ...` in writePitch; Transparency is written only as GONE at creation and through setPartTransparency with SHOWN or GONE; the binding is unbound through stopTiltEase on every path (end, input/guard cancel, error, helm, destroy); GetBoundingBox only in the tick paths (shape read, avatar box).
- [x] Scratch Foreman pre-check on the prepared 20-file tree (byte-identical to Studio): MIRROR GATE PASSED — remote-audit 0, exploit-lint 0, content-lint 0, selene 0, stylua 0, blocking 0 (written only under my scratchpad).
- [ ] Live checks beyond spawn
  Not exercised in play: the helm restore (Restoring -> Done within TiltKeepDeg), the cancel on camera input, reduced motion, first person, the step-2 boarding tilt, and the Camera yaw snippet at step 2. They are for computer-player's walkthrough (Trail table rows 1-3; there is no tilt on steps 5-7 now).

ISSUES:
#1 [LOW]: Scripter decisions inside the round-2 spec
Location: StarterGui.ShipHud.GuideTrail (tiltTick / restoreTiltAtHelm, destroy, hide, render); ReplicatedStorage.Shared.GuideTrailRules validate
Expected: the spec's wording.   Actual (each a strict reading or a superset):
- (a) At the helm, an ease still Tilting is stopped where it is (state Tilted), and then the restore rule applies. This keeps "never Tilting at the helm" (the snippet's tilt@helm) when a player reaches the wheel within the 0.8 s ease.
- (b) destroy() resets the tilt to Idle unless it is Off: an Off from TiltEnabled = false or from a tilt error stays Off for the session, as the error rule says.
- (c) Every render early return (not Shown, or no folder, root or HullRoot) also restarts the trigger's hiddenSince: the spec's "a frame is skipped".
- (d) The cached Humanoid is re-found when the root changes or the Humanoid leaves the character.
- (e) validate writes one line per failing NON_NEGATIVE key and one per bad TiltSteps entry.
- (f) TiltSteps is {1, 2} (Aiden, 2026-09-26), not the architecture's {1, 2, 5, 6, 7}; the Balance comment records the decision.
Impact: none at the defaults.
Fix: architect — fold (a)-(f) into the GuideTrail/GuideTrailRules spec wording, or name any to revert.

WAITING ON AIDEN:
- None (the TiltSteps decision is already his; applied)

TOTAL: 20 scripts, 8954 lines
READY FOR REVIEW
