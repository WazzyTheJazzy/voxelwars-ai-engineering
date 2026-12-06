=== REVIEW REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-reviewer-cargo-r2.md
Architecture: gamemaster/architecture.md (commit 3d4bb0a: M4 Treasure + U1-U12 + V1-V22; V patches in gamemaster/reports/cycle-011/roblox-architect-v.md)
Task: code review round 2 (focused re-review) of cycle 11, CARGO AND SERVER scope, after fix round 2 (my round-1 LOW #1 CourseService flow-keyed compass and LOW #2 TreasureSpawner stow-reach boot warning).
Scope: FOCUSED — 2 scripts read in full in Studio (CourseService 356 lines + TreasureSpawner 165 lines = 521 lines). I checked 9 integration points: GuideRules rule 2b (resolveTreasure :440-503, isTreasureStepIndex :390-392), the GuideView snapshot fields (numberAttribute :442-450, the treasure update :926-937), the 6 TreasureStep writers in TutorialService, the CargoCount writer (CargoService.publishCargo :194-202), the MooredAt writer (BoardingService), Main's unprotected `TreasureSpawner.init()` (Main.server.luau:176), the Content TreasureStep type, rows and deepFreeze, and the Balance Cargo/Landing keys. Out of scope: GuideRules and HudController as code under review (the client reviewer's). I read rule 2b only for the server-side lockstep.
Completeness: every in-scope script was read to its last line (CourseService :356 `return table.freeze(CourseService)`, TreasureSpawner :165 `return table.freeze(TreasureSpawner)`). Studio djb2 and bytes equal mirror 11b's manifest: CourseService 1260204828 (13146 bytes, 357 split lines) and TreasureSpawner 2952812724 (5168 bytes, 166 split lines). Mirror line numbers equal Studio line numbers. There are 36 scripts, all --!strict, and no ServerStorage.AgentHelpers.
Play session: none (get_studio_state: Edit, only the Edit datamodel); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Mirror 11b (commit 2bc4d22), 36 scripts. remote-audit 0 (6 handlers, 6 callers; Studio grep shows the same 6 OnServerEvent handlers, none in a changed file), exploit-lint 0, content-lint 0, schema-guard 0 (v2 over the v1 baseline), selene 0, stylua 0. Nothing to judge.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

Round-1 #1 (LOW, CourseService compass on Guide flows) and #2 (LOW, TreasureSpawner stow-reach boot warning) are CLOSED, as applied byte for byte (proof under VERIFIED CORRECT).

KID SAFETY:
- Paid grants: no purchases in the place. Studio script_grep finds 0 hits for MarketplaceService, PurchaseFinished and ProcessReceipt. Doubloons are earned only, and the V changes add no grant path.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no trading. Chest tiers stay free, fixed and visible before pickup, and neither changed file touches tiers or spawning weights.
- Free text between players: none. search_game_tree finds one TextBox in the whole DataModel: RobloxPluginGuiService.MaterialPicker (Studio's plugin UI, not the game).
- Client-supplied amount/reward/position/outcome: none. Neither changed file has a remote handler. CourseService reads server-written attributes only (TreasureStep, TreasureComplete and Carrying on the player; CargoCount and MooredAt on the ship) and fires only Ui_Notify to the client (unchanged). TreasureSpawner reads tagged parts and Balance.

VERIFIED CORRECT:
- Security:
  - Only the two V blocks changed. Neither file gained a remote, a require or a client input.
  - The 6 server handlers (BoardingService Ship_ReturnRequest, HelmService Helm_Command, CannonService Cannon_Command, ShipwrightService Equip and Buy, CargoService Cargo_Drop) are in files byte-identical to mirror 11a. The djb2 values of CargoService 4288644255, BoardingService 785828726, TutorialService 1756705624, Balance 4243922259 and Content 3963883704 are the same in 11a, 11b and Studio.
- Data: neither file touches PlayerData, a DataStore or the schema (schema-guard 0).
- Byte-for-byte application (check 1). This was checked in node on the mirror, which hashes equal to Studio:
  - My round-1 replacement blocks, extracted verbatim from luau-reviewer-cargo.md, are found exactly in 11b: the CourseService constants block at line 35, treasureTarget at line 177, and the TreasureSpawner block at line 123. The round-1 "current code" blocks are absent.
  - Mirror 11a with exactly those three replacements equals mirror 11b byte for byte, for both files (`expected==actual true`). So no other line of either file changed.
  - Tabs and LF are kept (no CR).
  - The scripter kept the header comment (CourseService :12-17) byte-identical, as the task limited the change.
- CourseService (check 2):
  - Removed constants: Studio script_grep finds 0 hits each for ISLE_STEP_LAST, HOME_STEP_FIRST, CHEST_STEP and STOW_STEP.
  - `_FLOWS`: 6 hits, all in CourseService. There is one declaration each (Source :40-42) and one use each (:189, :193, :198).
  - Content is required at :24 (`require(ReplicatedStorage.Shared.Config.Content)`), as before.
  - Index safety: Content is `deepFreeze`d with no metatable (`getmetatable(Content.TreasureSteps) = nil`, `table.isfrozen = true`). A read with a bad key returns nil and never throws. Measured in Edit on a Content clone: `Content.TreasureSteps[0/0] = nil`, `[1.5] = nil`, `[-1] = nil` and `[math.huge] = nil`, and a pcall read of `frozen[0/0]` is `ok=true value=nil`. Only a write with a NaN key errors, and treasureTarget never writes.
  - Non-number TreasureStep values (nil, "3", true) are turned into 0 by :181 before the index.
  - The heartbeat still wraps checkShip in pcall (:310) with a one-line-per-ship warning.
  - Typing, checked by reading (the MCP exposes no analyzer):
    - `Content.TreasureSteps` is `{ TreasureStep }`, and `TreasureStep.Guide: string` (Content.luau:108-114). So `row` is `TreasureStep` and `flow = if row then row.Guide else ""` is a `string`.
    - Each set is `{ [string]: boolean }` indexed by a string and compared `== true`.
    - `step` is a `number` (from :181).
    - A strict type error would not stop runtime anyway, and none is expected.
  - Equivalence, re-run by me independently on clones (read-only harness, Edit):
    - The new constants block and treasureTarget were cut from the live Studio Source by anchors. The old blocks are mirror 11a's text. Each was loaded into its own unparented ModuleScript (never parented), with required clones of Balance and Content. The GuideRules rule 2b transform (live Source :463-472) was loaded the same way.
    - The grid was steps {0,1,2,3,4,5,6,7,-1,1.5,3.5,5.5,NaN,inf,2^40,nil,"3",true} × TreasureComplete {false,true,nil} × Carrying {false,true,nil} × CargoCount {0,1,2,nil} × MooredAt {"","Isle","Harbor",nil} × lane-exit stub {nil, Vector3}. That is 5184 combinations.
    - Result: errors 0. Mismatches: 0 for every integer step 0..7 and every non-number value. The 384 mismatches are all on the non-integer steps 1.5 (192), 3.5 (48) and 5.5 (144), explained under Observations.
    - New tallies per numeric step (Isle/Home/none):
      - step 0: 0/36/252
      - steps 1 and 2: 192/36/60
      - steps 3 and 4: 48/36/204
      - steps 5 and 6: 0/180/108
      - step 7: 0/36/252
    - The 36 "Home" at step 0, step 7, nil, NaN and the other invalid steps are exactly TreasureComplete true with cargo 1-2 and MooredAt not "Harbor" (1×3×2×3×2 = 36). So TreasureComplete true with cargo points Home at every step, as before.
    - The live rows read 1=SailToIsle/Isle, 2=MoorIsle/Anchor, 3=FindChest/Chest, 4=StowChest/Stow, 5=SailHome/Home and 6=BankIt/Bank.
  - Lockstep with GuideRules rule 2b (the task's server-side check):
    - Over the 1152 running, valid-step rows (integer 1..6, not complete), the guide's Chest/Stow→Isle override fired exactly when the compass returned Isle on a Chest/Stow flow: 0 lockstep breaks. I built the guide snapshot the GuideView way: `carrying = attr == true`, `cargoCount` NaN/nil→0, `mooredAt` nil→"".
    - 0 rows had a non-carrier on a sailing flow (Isle/Anchor, or Home not moored at the harbor) with no compass arrow.
    - Statically: rule 2b's override needs original flow ∈ {Chest, Stow}, `s.carrying ~= true` (a carrier is remapped to Stow first, where noChest is false), `(s.cargoCount or 0) < 1` and `s.mooredAt ~= "Isle"`. CourseService :189-192 tests the same four conditions, and GuideRules' comment at :459 still names CourseService.
    - The architecture's V decision ("a carrier's compass keeps its step's bearing; a carrier never holds the helm") holds in code, because CHEST_FLOWS and the other sets are keyed on the row's flow, not on the remapped one.
- TreasureSpawner (check 3):
  - The block runs once, inside `init` after `_initialized = true` (:110), after `_points` is filled (:120-122) and after the count warning (:123-131), and before the rows, the onSpawnTaken listener and the Heartbeat connection (:149-162).
  - It only reads `point.part.Position` and Balance, then calls warn. `_points`, `occupied` and `readyAt` are untouched, and the rest of the file is byte-identical to 11a, so spawning is unchanged.
  - It cannot throw. `point.part` is always a BasePart (the IsA filter at :113; all 8 tagged ChestSpawn are Parts). On a Balance clone, MaxStowFromPickupStuds = 250 (number), MoorStuds = 80 (number) and IsleMoorPoint = (-380, 0, -630) (Vector3). The format string runs cleanly on a synthetic value ("ChestSpawnX is 201 studs … beyond the 170 …").
  - This matters because Main.server.luau:176 calls `TreasureSpawner.init()` outside a pcall.
  - Today's world prints nothing. stowReach = 170, and the flat distances from IsleMoorPoint (all Orientation 0,0,0) are: ChestSpawn1 133.42, 2 133.42, 3 100.00, 4 160.00, 5 111.00, 6 152.45, 7 111.00 and 8 152.45. The max is 160.00 (ChestSpawn4), which leaves a 10.00 stud margin, and the count that would warn is 0.
- Memory and lifecycle: neither file gained a Connect, a table or a yield. CourseService's `_lastPublish` and `_warnedShips` still clear on despawn (:349-352), and `_courseStart` clears in `clear` (:336-338). TreasureSpawner still connects once, behind `_initialized`.
- Cross-system:
  - The TreasureStep writers are TutorialService's 6 SetAttribute calls. They write only integers: 1, 1, nextStep, #TreasureSteps+1 (7), 1 and 0.
  - CargoCount has one writer, CargoService.publishCargo (:194-202), which writes an integer count.
  - MooredAt has one writer, BoardingService (setShipAttributeIfChanged with landingOf).
  - CompassTarget's only writer is still CourseService (setCompassTarget :205-209).
- Conventions: --!strict is line 1 of both files (36/36 in the place). There is no wait(, spawn( or delay(, and no magic number: the new sets are string keys, and the warning reads Balance.Cargo and Balance.Landing. Names are UPPER_SNAKE for the constants, and the typed sets carry `{ [string]: boolean }`. StyLua and Selene are clean (gate).
- Studio untouched: after my harness, the place still has 36 scripts, 36 strict, and unchanged djb2 for all 7 files I hashed. I created only unparented ModuleScripts in the harness, and never parented, saved or destroyed anything in the place.
- Not confirmed (runtime, for the Game Master; a Server datamodel chunk or the Part A snippet unless noted). Round-1 checks (a)-(e) apply unchanged, because CargoService, BoardingService, TutorialService, Balance and Content are byte-identical to 11a:
  - (a) The carry follows a teleport. After a T10 pickup, trigger the IsleLanding BoardPrompt, then read `local r=plr.Character.HumanoidRootPart; local b=<chest>.Base; return b.AssemblyRootPart==r, (b:GetPivot().Position-(r.CFrame*Balance.Cargo.CarryOffset).Position).Magnitude`. Expect `true` and a value under 0.5, and `plr.Character.Humanoid.WalkSpeed == 12.8`.
  - (b) Stow re-roots the chest. After StowPrompt, expect `b.AssemblyRootPart == ship.HullRoot`, `b:FindFirstChild("CarryWeld") == nil`, `b:FindFirstChild("PickupPrompt") == nil`, Holder "rack", WalkSpeed 16 and Carrying false.
  - (c) The death rule. While carrying on the isle ground, run `plr.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)` (a drill write, not game code). DevHooks "Cargo" should read carrying null and floatingOwn 1, Carrying should be false, and the chest's PickupPrompt ForUserId should equal the UserId. Repeat with `plr:LoadCharacter()` for the CharacterRemoving path.
  - (d) Anti-teleport. AgentControl.teleport to (0, 8, 232) while carrying, then board at your berth and trigger StowPrompt. Expect the rack unchanged and Carrying still true. Then Drop, and the chest sits by HarborSpawn. (With V the guide shows the hatch cue here; the refusal stays silent by spec, see round-1 observations.)
  - (e) Refill. After a pickup, a spawn chest appears within 1-2 s at a free point (6 of 8 active). The taken point refills only 60 s after its pickup.
  - (f) NEW, boot. On the Memory-store boot with no Dev attribute, get_console_output shows no line starting `TreasureSpawner:` (neither the count warning nor the stow-reach warning) and no `CourseService: gate check failed` line.
  - (g) NEW, compass reads unchanged (snippet `compass=`):
    - Part A step 2 (tStep 1): `compass=Isle`.
    - Step 4 (tStep 3, moored Isle): `compass=` empty.
    - Step 4b: after the raise, `compass=Isle`; after the drop, `compass=` empty.
    - Steps 6-7 (tStep 4, carrying): `compass=` empty.
    - Step 8, after the stow (tStep 5, moored Isle): `compass=Home`.
    - Step 8b, while carrying the second chest (tStep 5, cargo 1): `compass=Home`. The carrier keeps the step's bearing, per the architect's V decision; the GuideCue is the client reviewer's.
    - Step 9: `compass=Home`.
    - After the bank (tDone true, cargo 0): `compass=` empty.
    - Drill T2: `compass=Isle` once aboard.
    - Any other value is a MEDIUM for luau-scripter (a flow-key regression).
- Observations (not issues):
  - The only behavioural difference between the old and new treasureTarget is a non-integer TreasureStep (1.5, 3.5, 5.5). The old code pointed Isle or Home, and the new code gives no step bearing. This is unreachable, because TutorialService writes integers only. It is also the better match, because GuideRules' isTreasureStepIndex turns such a step Off.
  - CourseService's header comment (:12-17) still describes the compass by today's step numbers ("treasure steps 1-2", "steps 3-4", "steps 5-6"). It is accurate for today's rows, and the scripter noted it too. The architect may reword it at the next touch. It is not a gating convention.
  - Server and client read a NaN CargoCount differently: the server keeps NaN, so `NaN < 1` is false, while GuideView maps NaN to 0. This is unreachable, because publishCargo writes an integer count, and it is unchanged by V.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
