=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.2 "the player's feel", release R-A, waves W1a and W1b (GM decision 94); live is v867 (Drop 5.1)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/261-luau-scripter-drop52-w1a-f1.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md (with architecture-v2-drop5.md, decision 94)
Mode: E cross-cutting (one contract across Balance, Content, SeasonService, GrowerBeds and the world-builder's unions)
Task: W1a, the switch and the config plumbing (M0), as one non-yielding chunk; W1b, F1's code (SeasonService and GrowerBeds' FaceFit branch), lit, as one chunk, inert until world/d52-01.

Both waves are installed in Studio. Neither needed a replay: Studio was free, with no lock and no other session. Nothing was saved or published.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 1193 -> 1231 lines; 59,011 B djb2 2910003786 -> 61,475 B djb2 3935371881) [surgical, 4 hunks, W1a]
  - the DROP52 switch: `local DROP52_ENABLED = false` and DROP52_OPEN, in 5.1's pattern, reading the Studio-only DevD52Dark;
  - Fair.Drop52Enabled and Fair.Drop52Open;
  - B1's lit Prop rows;
  - the header paragraph.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 3381 -> 3404 lines; 126,444 B djb2 501532535 -> 127,950 B djb2 4021546426) [surgical, 2 hunks, W1a]
  - the eight Drop 5.2 Attributes names;
  - the header paragraph.
- ServerScriptService.Services.SeasonService (ModuleScript, 1574 -> 1591 lines; 52,626 B djb2 2246448272 -> 53,762 B djb2 4035816530) [surgical, 4 hunks, W1b]
  - buildPrize's FaceFit branch;
  - FACE_FIT_SURFACE and NAME.FaceFill;
  - the header.
- StarterPlayer.StarterPlayerScripts.Client.GrowerBeds (ModuleScript, 675 -> 692 lines; 24,834 B djb2 3829529427 -> 26,036 B djb2 153480837) [surgical, 3 hunks, W1b]
  - build's FaceFit branch;
  - FACE_FILL and FACE_FIT_SURFACE;
  - the header.

Against mirror a33f84a the diff is 4 files, +100 / -5 lines. The 5 removed lines are, in each of the two builders, the old swap's two lines (the worn CFrame and the plain face's Destroy), which moved into the new else-branch, plus `SitWalkSeconds = 3`. Every other existing line is byte-identical.

Final sources, one file per script at its mirror path:
- T-Interactive/games/giant-pumpkin/scripts-d52/src/ReplicatedStorage/Shared/Config/Balance.luau
- T-Interactive/games/giant-pumpkin/scripts-d52/src/ReplicatedStorage/Shared/Config/Content.luau
- T-Interactive/games/giant-pumpkin/scripts-d52/src/ServerScriptService/Services/SeasonService.luau
- T-Interactive/games/giant-pumpkin/scripts-d52/src/StarterPlayer/StarterPlayerScripts/Client/GrowerBeds.luau

Each file equals the Studio Source: the same bytes and djb2 as above.

The chunks, in T-Interactive/games/giant-pumpkin/scripts-d52/:
- w1a-switch-apply.luau and w1b-faces-apply.luau are the exact chunks that ran.
- w1a-switch-undo.luau and w1b-faces-undo.luau each put their wave back to a33f84a. Neither was run.
  - Both are proved offline: the generator applies the reverse hunks to each result and gets back the base, byte for byte.
  - W1a's undo refuses while any other script reads a W1a name. That includes W1b, B1's PropLife and later waves.
  - W1b's undo refuses while any LanternFaces union carries FaceFit. Undo world/d52-01 first.
- w1a-switch-status.luau and w1b-faces-status.luau are read-only. They report each script as BASE, APPLIED or OTHER, plus the FaceFit census of the unions.

REMOTES:
- None. No remote was added, changed or removed. remote-audit is unchanged: 14 handlers, 15 callers.

INTERFACE CONTRACT:
- Attributes. One writer each; their names are in Content.Attributes from W1a.
  - FaceFit (string "Surface"):
    - set by the world-builder (world/d52-01) on the 12 LanternFaces unions;
    - read by SeasonService.buildPrize and GrowerBeds.build;
    - a clone keeps it, so a worn `Face` carries it too.
  - DevD52Dark (boolean, Studio only):
    - set by the GM in Edit on the Balance ModuleScript;
    - read by Balance once at load;
    - a live server never reads it;
    - the preflight removes it.
  - GuessRoundEndsAt (number) and GuessShownLbs (number, absent outside the hold):
    - set on ReplicatedStorage by GuessService (W2);
    - read by GuessStand (W2).
  - Client test hooks on Workspace.ClientFx.Games, read by drills only:
    - SitPhase (string), by PropLife (B1);
    - Gesture (string), by Gestures (A1);
    - RaceCam and RaceCallout (string), by Regatta (W3).
- Instance names: `FaceFill` is the plain face kept under a surface lantern, as a child of Workspace.Runtime.Prize.Prize_<UserId> (server) and of Workspace.ClientFx.Growers.Grower_<id> (client).
- Config keys, Balance:
  - the switch:
    - Balance.Fair.Drop52Enabled = DROP52_ENABLED (false);
    - Balance.Fair.Drop52Open = DROP52_ENABLED or (RunService:IsStudio() and script:GetAttribute("DevD52Dark") ~= true), where script is the Balance ModuleScript; read once at load on every VM;
  - B1's Prop rows (lit):
    - Balance.Prop.SitApproachStuds = 1.25
    - Balance.Prop.SitArriveStuds = 1.0
    - Balance.Prop.SitHopFromStuds = 5.5
    - Balance.Prop.SitStallSeconds = 0.4
    - Balance.Prop.SitStallStuds = 0.25
    - Balance.Prop.SitHopSeconds = 0.35
    - Balance.Prop.SitHopPerStudSeconds = 0.05
    - Balance.Prop.SitHopArcStuds = 1.0
    - Balance.Prop.SitWalkOnStuds = 0.8
    - Balance.Prop.SitWalkSeconds = 4 (it was 3)
    - Balance.Prop.SitReachStuds = 2, kept for now (ISSUES #1)
- Authority: unchanged.
  - The server builds the Prize models (SeasonService). The client builds the growers' giants locally; they never reach the server.
  - No client input is read anywhere in this change.
  - The R-B release write is a plain find of `local DROP52_ENABLED = false`, which occurs exactly once in Balance (verified in Studio).

ROWS ADDED:
- Balance:
  - the locals DROP52_ENABLED (false) and DROP52_OPEN;
  - Fair.Drop52Enabled and Fair.Drop52Open;
  - Prop.SitApproachStuds, SitArriveStuds, SitHopFromStuds, SitStallSeconds, SitStallStuds, SitHopSeconds, SitHopPerStudSeconds, SitHopArcStuds and SitWalkOnStuds, all with section 6.4's names and values;
  - Prop.SitWalkSeconds changed from 3 to 4.
  - The B1 scripter can build on exactly these names. They were installed before 17:25:05Z.
  - Cross-check (read only): B1's draft scripts-d52/src/StarterPlayer/StarterPlayerScripts/Client/PropLife.luau (29,125 B djb2 2940414349) was written at 17:33:10Z by the B1 scripter, not by me, and I did not touch it.
    - It reads Prop.SitApproachStuds, SitArriveStuds, SitClearMaxStuds, SitGraceSeconds, SitHopArcStuds, SitHopFromStuds, SitHopPerStudSeconds, SitHopSeconds, SitRootLiftStuds, SitStallSeconds, SitStallStuds, SitWalkOnStuds and SitWalkSeconds, plus Attr.SitPhase.
    - Every one exists in the installed Balance and Content.
    - It no longer reads SitReachStuds.
- Content.Attributes (each value equals its key): FaceFit, DevD52Dark, GuessRoundEndsAt, GuessShownLbs, SitPhase, Gesture, RaceCam, RaceCallout.
- Not in W1a: section 6.4's other rows (Regatta, Guess, Gesture, PlayerAnimations, Kite, Pull, Stall, Audio, FairGames, FairRacers, Text, Copy, Gestures). They belong to W2, as section 9 plans.

WHAT IS LIT AND WHAT IS DARK:
- The switch is dark: DROP52_ENABLED is false.
  - A live server reads Fair.Drop52Open false.
  - In Studio, Drop52Open reads true unless the Balance ModuleScript carries DevD52Dark = true. This is 5.1's pattern, measured: true on the client and server VMs in play, and false on an Edit clone that carries DevD52Dark.
  - Nothing reads Drop52Open or Drop52Enabled yet, so W1a changes no behaviour through the switch on any VM.
- B1's Prop rows are lit by design (section 3.3) and do not read the switch.
  - The nine new rows are unread until B1's PropLife hunk lands, so they are inert.
  - SitWalkSeconds 4 already reaches the shipped PropLife (ISSUES #2).
- F1's FaceFit branch (SeasonService, GrowerBeds) is lit and does not read the switch. It is inert until the world-builder's unions exist:
  - It is decided per union, by that union's own FaceFit attribute, every time a face is built.
  - Today all 12 unions are d4-31's, with no attribute. They take the old swap, which is byte-for-byte today's behaviour: worn at the plain face's CFrame, plain face destroyed. The boot check saw this on all 5 growers' giants.
  - A union with FaceFit "Surface" keeps its template frame (`worn.CFrame = model:GetPivot() * union.CFrame`, before ScaleTo at both sites). The plain face stays under it as `FaceFill`, painted the row's prizePalette.body in SmoothPlastic.
  - A missing union, or one that is not a BasePart, shows the Jack face, as built. SeasonService.faceAt and GrowerBeds.faceFor already fall back, and SeasonService warns once at init.
  - Templates and Assets are independent: a half-done world swap shows each side's own state, and nothing errors.
  - A server already running keeps the model it built. A Prize rebuilds only when its face or bed changes.
- The Content names are data and change no behaviour.
- Dependency: W1b reads Content.Attributes.FaceFit.
  - The W1b apply refused unless W1a's name was present.
  - W1a's undo refuses while W1b, or any later 5.2 reader, is installed.

WORLD-BUILDER CONTRACT (F1, world/d52-01; build these after the code, which is in now):
- Paths. The 12 unions are:
  - ServerStorage.Templates.LanternFaces.Face_smile, .Face_wink, .Face_stars, .Face_kitty, .Face_wow, .Face_sleepy (read by SeasonService);
  - ReplicatedStorage.Assets.LanternFaces.<the same six names> (read by GrowerBeds).
  - The names must be exactly Content.LanternFaces[i].templateName.
  - Each folder holds one child per name.
- Kind: a BasePart (a UnionOperation, as d4-31's). A Model or Folder makes that face fall back to the Jack face.
- Attribute `FaceFit` = "Surface": a string, exact case, on the union itself. This is the only switch the code reads. Without it the union is placed as a d4-31 union: centred on the plain face, with the plain face destroyed.
- CFrame: expressed in the Pumpkin template's pivot frame.
  - ServerStorage.Templates.Pumpkin and ReplicatedStorage.Assets.PumpkinPreview both have their pivot at CFrame.identity (the base centre) and Model scale 1, with identical part offsets. Their Face is at (0, 2.75, -2.75), size 4 x 2.5 x 1.5. Measured 2026-10-26.
  - So the union's CFrame is simply where it sits on an unrotated template standing at the origin.
  - Do not author it beside a template copy that stands elsewhere.
- Geometry and look, per section 4.1:
  - cells 0.54 x 0.54 x 0.54 at the surface voxels of the DEPTH table;
  - counts: smile 12, wink 12, stars 14, kitty 12, wow 12, sleepy 8;
  - Neon #ffd35c with UsePartColor true (the code never paints a worn lantern);
  - CanCollide, CanQuery and CanTouch false;
  - CastShadow true, as the template's Face.
- The Assets six are exact copies of the Templates six: the same CFrame, Size and attribute.
- Leave unchanged:
  - Templates.Pumpkin and Assets.PumpkinPreview: their pivots, and their `Face` part, which becomes `FaceFill`;
  - the folder names and Content.LanternFaces.
- Undo store:
  - the d4-31 unions go to ServerStorage.Undo52.LanternFaces (the Templates six) and ServerStorage.Undo52.AssetsLanternFaces (the Assets six);
  - undo moves them back and removes or parks the surface ones;
  - on the way back, undo the world first: W1b's undo refuses while a FaceFit union exists.
- Granularity: swap each union in one chunk (park the old one and parent the new one together), so a face is never missing. A missing face is harmless (the Jack face shows), but avoid it. Templates and Assets may go in different chunks.
- What D42.3 and D42.4 then read:
  - Prize_<UserId> in Halloween week with a face of 1 or more has Body, Ribs, Stem, Leaf, `Face` (the surface union, FaceFit "Surface") and `FaceFill` (prizePalette.body, SmoothPlastic): 6 parts.
  - Each Grower_<id> giant is built the same way.
  - JackGlow bursts at `Face`.

INSTANCES CREATED:
- None. The boot check set ServerStorage DevPlayLock and DevDataMode and then cleared both; nothing else was created.

ASSETS USED:
- None

SCHEMA MODULE: N/A. PlayerSchema is untouched (byte-identical). Schema v4. schema-guard's shape hash is caffd607e8eae291 before and after. The game's foreman.json already names src-mirror/ServerScriptService/Services/PlayerSchema.luau.

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Before writing, each chunk checked every base: the place, IsEdit true, IsRunning false, DevPlayLock nil, the script not open in an editor, and bytes and djb2 equal to mirror a33f84a.
  - Each hunk's context had to occur exactly once, and each result had to equal the offline prediction. Only then did the chunk write, then read back in the same chunk.
  - The read-backs: Balance 61,475 / 3935371881 (1231 lines), Content 127,950 / 4021546426 (3404), SeasonService 53,762 / 4035816530 (1591), GrowerBeds 26,036 / 153480837 (692). In every file the first line is "--!strict" and the last line is intact.
  - script_read of every changed region and tail matched the files on disk.
  - Messages for refusals and asserts are built only on a failure.
- [x] Remote cross-reference: no remote touched (R1 n/a)
- [x] Purchase-finished handlers untouched (R2 n/a); ProcessReceipt assignments in place: 1 (MonetizationService line 385, untouched)
- [x] No remote handler touched (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 4, unchanged
- [x] No magic numbers outside Balance: the new tunables are Balance rows, and the code constants are names ("Surface", "FaceFill"). No loadstring (E3). No permission flag (E2).
- [x] Instances checked through the MCP:
  - the template pivots and Face offsets;
  - 12 of 12 unions still the old kind (no FaceFit);
  - ServerStorage.Undo52 absent;
  - 71 scripts in the place, none added.
- [x] Static gates:
  - StyLua --check and Selene clean on the four sources, using the vendored binaries and the game's configs. Selene was proven live by catching a planted unused variable.
  - foreman.mjs mirror-gate on a scratch copy of the mirror with the four files substituted: PASSED, 0 findings in remote-audit, exploit-lint, content-lint, schema-guard, selene and stylua. The base copy also passed.
- [x] Load proof in Edit: fresh, unparented clones of Balance and Content load. Rows and names are present, Drop52Open is true, and it is false on a clone carrying DevD52Dark.
- [x] get_console_output clean. Boot check under the lock rule:
  - Dev* attributes before: none (10,514 instances scanned).
  - DevPlayLock "scripter-261 2026-10-26T17:27:41Z" and DevDataMode "Memory" were set; play started.
  - Client: LoadingPhase "Done", ModulesStarted 36; the client Balance had Drop52Open true and SitWalkSeconds 4.
  - The 5 growers' giants (fern 1, theo 5, mabel 3, rosie 2, bert 6) each wear `Face` as a Neon union with no FaceFit and no FaceFill. The changed lines ran through the old-union branch.
  - Server: the fresh server VM loaded the new rows; SeasonState "Open", Dressing "halloween", FairOpen true, DataState "Ready"; no Prize planted, so buildPrize did not run (D42.3 seeds one).
  - Logs:
    - server, LogService: 1 entry, the designed "PlayerData: mode Memory" notice;
    - client: 5 entries, all CorePackages UIBlox warnings;
    - nothing from Main, a Service, FairClient or a Client module.
  - Play stopped. In the next Edit call I cleared exactly my two attributes: Dev* after, none.
  - get_studio_state: Edit only.
  - The session ran from 17:27:41Z to before 17:28:59Z, under 1.5 minutes.
- Times (UTC, 2026-10-26):
  - W1a installed before 17:25:05Z;
  - W1b installed between 17:25:05Z and 17:27:41Z;
  - at 17:31:17Z: DevPlayLock nil, and PropLife still at its base (20,372 B djb2 1394111978). It is the B1 scripter's file, which I never wrote.

ISSUES:
#1 [LOW]: Prop.SitReachStuds is kept, against section 6.4's "removed"
Location: ReplicatedStorage.Shared.Config.Balance, Prop.SitReachStuds (line 1192)
Expected: removed (6.4)   Actual: kept at 2, commented to retire once B1's PropLife is in
Impact: none now. The shipped PropLife reads it every frame of a sit attempt (`if flat <= Prop.SitReachStuds then`, PropLife line 304). Removed before B1's hunk, an early Alt+P would make that line throw on every frame of a sit and leave the walk stuck. That breaks install rule 3.4 (an early Alt+P must find reviewed, working code).
Fix: luau-scripter: drop the row in the next Balance hunk once B1's PropLife is installed and `script_grep "SitReachStuds"` finds only Balance (W2's Balance write, or the GM). B1's draft of 17:33:10Z no longer reads it; the reviewer confirms the installed PropLife does not either.

#2 [LOW]: Prop.SitWalkSeconds 4 reaches the shipped PropLife before B1 does
Location: Balance Prop.SitWalkSeconds; read by the live PropLife at line 311
Expected: B1's longer walk to a seat's front   Actual: until B1's PropLife lands, the shipped sit walk gives up after 4 s instead of 3 s
Impact: only on the seats that already fail (the Hub stacks and the benches, the bug B1 fixes): the character pushes into the seat 1 s longer before the walk gives up. Seats that work today are unchanged. It matters only if Alt+P lands between W1a and W1c.
Fix: none needed. B1's PropLife hunk (W1c) completes it. It is listed so the review judges it on purpose.

#3 [LOW]: D42.1's rays cannot hit CanQuery-false parts
Location: drill D42.1 (report 260 section 11). Measured: Templates.Pumpkin's Body, Ribs and Face have CanQuery false; section 4.1 sets the unions to CanQuery false.
Expected: a ray "first hits the union"   Actual: workspace raycasts skip parts whose CanQuery is false
Impact: the drill would read "no hit" on correct geometry.
Fix: the GM (drill author): cast against clones with CanQuery true in a scratch model, or check each cell's box against DEPTH directly.

WAITING ON AIDEN:
- None new. R-A's live_publish ask from report 260 stands as recorded.

TOTAL: 4 scripts modified (0 created), 6,918 lines (+100 / -5 against mirror a33f84a)
READY FOR REVIEW

GAME MASTER (2026-10-26): ACCEPTED.
- Verified in Studio at about 17:45 UTC. The four scripts match this report and the files on disk byte for byte:
  - Balance 61,475 / 3935371881;
  - Content 127,950 / 4021546426;
  - SeasonService 53,762 / 4035816530;
  - GrowerBeds 26,036 / 153480837.
- `local DROP52_ENABLED = false` occurs once, and so does `local DROP51_ENABLED = true`.
- The place: no Dev* attribute, Studio in Edit, 71 scripts. The 12 LanternFaces unions are still d4-31's (no FaceFit), and Undo52 is absent.
- Issues:
  - #1 and #2: accepted as written.
  - #3: the drill author casts against queryable clones or checks the cells' boxes directly; the world-builder brief (263) says so.
- Next: the world-builder's world/d52-01 (263), the B1 report (262), then the review of W1's hunks.
