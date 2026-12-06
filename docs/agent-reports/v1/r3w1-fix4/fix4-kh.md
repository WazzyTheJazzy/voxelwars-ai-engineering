=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 (offline, from the Game Master's first C170 run in Studio)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place not contacted: offline task, Studio not used; placeId not read)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\fix4-kh.md
Architecture: ROOT\design.md, ROOT\contract.md (2.2 KnockbackHold), C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md
Mode: B targeted fixes (offline, one file)
Task: KnockbackHold landing rule: hold the push until the body has really been airborne and come back down

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.KnockbackHold (ModuleScript, 125 -> 146 lines) — the landing that ends a hold now needs Air read since the push, MinHoldSeconds passed, and the root back within LANDING_RISE_STUDS (0.5, a named local constant with a comment) of its height at the push; MaxHoldSeconds, Died, Destroying and Clear are unchanged [rewrite of the Heartbeat block plus header text; every other line byte-identical]
  - orig (byte-exact copy of new-r2, sha256 95c68b7a7935f9626bd044387f3e41e0b85f60248ad2b31d9179b4b047f4cc6e): ROOT\fix4\orig\ReplicatedStorage\Shared\KnockbackHold.luau
  - new (sha256 cba03560da2cd57bc71f7dbf479d9dd1111f9eff2b34e24391ba379417a1985f, 5396 bytes): ROOT\fix4\new\ReplicatedStorage\Shared\KnockbackHold.luau

REMOTES:
- None (Combat_Knockback and its payload are unchanged; CombatService and Interact are unchanged)

INTERFACE CONTRACT: (modes C and E; "- N/A" otherwise)
- N/A (contract 2.2's API is unchanged: Apply(root, kb, rows?), Clear(root), Held(root). The removal rule's "landing" now reads: FloorMaterial not Air after it read Air since the push, after MinHoldSeconds, with the root back down near its push height. Contract 2.2's text should say so; that is the contract owner's edit.)

INSTANCES CREATED: (non-script instances; "- None" if none)
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED: (mode B; "- N/A" otherwise)
- #1 [HIGH] ReplicatedStorage.Shared.KnockbackHold — the Heartbeat landing test was `humanoid ~= nil and elapsed >= MinHoldSeconds and FloorMaterial ~= Air`; it is now: on a heartbeat that reads Air, `leftFloor = true`; on one that reads a floor, `landed = leftFloor and elapsed >= MinHoldSeconds and root.Position.Y <= pushedFromY + LANDING_RISE_STUDS`; then `if landed or elapsed >= MaxHoldSeconds then finish()`. — VERIFIED: diff against orig shows only the header paragraph, the constant, and the Heartbeat block; StyLua 2.5.2 --check exit 0; Selene 0.29.0 0 errors, 0 warnings (roblox std proved active on a sample with an undefined global and an unused local); LF only (0 CR), no BOM (first bytes 2d 2d 21), final byte 0a, line 1 `--!strict`, last line `return KnockbackHold`.

DIAGNOSIS 1 (hold ends at MinHoldSeconds): CONFIRMED by the code and the readings
- The r2 Heartbeat has four exits: MaxHoldSeconds (0.45 s), Died, Destroying, and `landed`. Nothing calls Clear during a throw (the harness's place() clears only before the hit). Died and Destroying do not fire. A 0.45 s hold would carry 9+ studs, so the readings fit only the `landed` exit firing on the first heartbeats past 0.08 s.
- 60 Hz, decay 0.15^dt after each heartbeat: 5 heartbeats (elapsed 0.083) hold 30 studs/s for 2.35 studs and 6 hold it for 2.78 (KnockBot 2.47, KnockPlayer 2.79, SprintHit walk 2.29). For 56 studs/s, 7 heartbeats give 5.95 (SprintHit sprint 5.92), or 5 heartbeats give 4.39 plus the braked rest.
- At 26 studs/s up and gravity 115, the root is 1.77 studs up at 0.083 s and 2.25 studs up at 0.117 s. So Humanoid.FloorMaterial was still reading a floor while the body was 1.8-2.3 studs into its rise. Either the floor sensor reaches that far, or it lags. The fix does not depend on which.

DIAGNOSIS 2 (Crit swings inside FallService's spawn grace): NOT SUPPORTED by the code
- When the track starts: FallService starts the player's track, and its 2 s grace, at the first sample after "Spawned". That fires once per life: MatchService.SpawnPlayer runs it from the task.spawn'd Respawn, just before State = "Playing" and StartedAt. Nothing in critHit resets the track. heal() only sets Health. place() moves the player about 0 studs. The 8-stud PivotTo is under TeleportStuds (20). The player stays alive and sampled, and his character does not change.
- When the swing comes: the Crit mark waits for Duels' damage to open (Config.Modes.Duels.Grace = 3 s after StartedAt) before any swing. The control pair runs first: 0.6 s ground, then 0.6 s + the lift + 0.15-0.3 s. Then the real ground hit takes 0.6 s, and the real lift comes 0.6 s after that. So the real lifted swing is at least about 5.7 s after StartedAt.
- What the grace would need: for the grace to cover that swing, the player's "Spawned" would have to fire more than about 3.7 s after StartedAt. I see no path for that.
- Inside the grace, Falling() is false. The code agrees with the Game Master on that part: AirSince = now and PeakY = feet at every sample.
- A cause the code does point to (unproven): the player's root is client-owned and FallService reads it on the server. A server-side PivotTo of a client-owned character is overwritten by the client's older physics updates until the client applies it, and its fall then reaches the server through replication. Falling() needs, on 20 Hz samples, AirSince at least 0.1 s back, vy < -3 and a drop of at least 0.5. A drop of 0.5 studs takes 0.093 s from rest, and the 8-stud fall lands at 0.373 s. So a lag of about 0.15-0.2 s leaves nothing before the harness's CRIT_HIT_DEADLINE of 0.30 s.
- To settle it: record FallService.Debug(p) at the swing (tracked, graceLeft, airborne, airSeconds, vy, peakY - feetY) in the Crit evidence. If it is lag, lift higher and extend the deadline, or time the fall from the first sample that sees the lift. Those are GameplayHarness and FallService changes, which belong to fix round 3. Neither file is touched here.

PREDICTION AT THE CURRENT ROWS (H 30, V 26, SprintBonus 26, KeepOld 0.5, AirKeepPerSecond 0.15, MinHold 0.08, MaxHold 0.45, gravity 115)
- Push: a placed, settled victim has old velocity about 0, so its horizontal speed is H (30; sprint 30 + 26 = 56) and vy = min(0 x 0.5 + 26, 26) = 26.
- Flight: rise = 26^2 / (2 x 115) = 2.94 studs; airtime = 2 x 26 / 115 = 0.452 s. The hold is plane-only, so the rise is unchanged (r2 read 2.88 and 2.85). KnockBot's rise band is 2-4: PASS.
- Hold length under the new rule: on the way down the root comes back within 0.5 studs of its push height at t = (26 + sqrt(26^2 - 2 x 115 x 0.5)) / 115 = 0.432 s. The floor reading returns at touchdown (0.452 s) at the latest, and MaxHold cuts at 0.45 s plus at most one frame. So the hold lasts 0.432-0.467 s, wherever the floor sensor reaches. If FloorMaterial never reads Air, the hold is 0.45 s.
- Held travel: H x (1 - 0.15^t) / ln(1/0.15), with ln(1/0.15) = 1.897.
  - H 30: t 0.432 gives 30 x 0.2948 = 8.85; t 0.45 gives 9.08; t 0.467 gives 9.29. At 60 Hz with the first frame at full speed, 26-28 heartbeats give 9.00-9.44.
  - H 56: 16.51 / 16.95 / 17.34. At 60 Hz, 16.81-17.62.
- Braked rest after the hold: speed left is 30 x 0.15^0.45 = 12.8, or 23.9 for a sprint hit. The control reading puts the Humanoid's brake at about 0.033-0.035 s of full speed (1.25-1.33 studs from 38 studs/s), which is at most 0.45 studs (walk) or 0.83 (sprint). The r2 walk reading suggests nearer 0.1.
- KnockBot and KnockPlayer: 8.85-9.9 studs against the 6-11 band. PASS, with at least 1.1 studs to the top and 2.8 to the bottom. KnockPlayer is the same push applied by the player's own client, and the 1.2 s watch is far past the 0.47 s hold and the replication lag.
- SprintHit: 16.5-18.5 studs against the 12-19 band. PASS, with 0.5 studs to the top at worst. Sprint minus walk = 26 x (0.2948 to 0.3098) = 7.7-8.1 studs, plus about 0.4 of the braked rest, against the required 4. PASS.
- The rows reach the bands; no row change is needed. If Studio reads the sprint throw over 19, the tKnockSweep change is SprintBonus: each stud/s is about 0.31 studs of travel, so 24 gives at most about 17.9 and still clears walking by 7.4.

CALLERS AND THE SWITCH (read in ROOT\new-r2)
- CombatService: only heldKnockback calls Apply (line 192), only for a bot root, and heldKnockback runs only when kbOn = GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback (lines 273, 294-297). With kbOn false it uses today's knockback(): a velocity set for a bot, and the one-argument FireClient for a player.
- Interact: the Combat_Knockback handler (lines 1231-1245) calls heldPush, and through it pcall(api.Apply, root, velocity) with no rows, only when hold == true and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled. The module is found lazily. Its only early exit is the fallback to `root.AssemblyLinearVelocity = velocity`, taken when the module is missing, fails to load, or Apply errors (each warns).
- No other early stop on the client: in the live mirror's StarterPlayer, nothing else writes the root's velocity or CFrame during a flight, or touches the hold's instances. The only writes found are the Studio probes, the Locker preview anchor and the death anchor.
- The server does not reach into the player's hold during the 1.2 s watch either. CharacterService zeroes the velocity only at spawn and on a non-void death. An idle bot's BotNav.Stop latches once and only calls MoveTo(root.Position).
- GameplayHarness calls Clear and Held only, and returns at Init with the switch off.
- With Config.Gameplay.Enabled false, Apply is never called, so nothing changes. The module scope still creates and connects nothing; the new constant is a number.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (offline file: 146 lines, 5396 bytes, LF, no BOM, final LF, `return KnockbackHold` last)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1) — no remote, payload or handler changed; Combat_Knockback's only listener is Interact
- [ ] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: not re-counted
  Not applicable offline: this file has no purchase code, and the place-wide grep needs Studio, which this task forbids.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3) — this module has no remote handler; Interact's handler is unchanged and still checks typeof(velocity) == "Vector3"
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore in this file)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2) — tunables are Config.Gameplay.Knockback rows read at the call, plus one named local constant with a comment, as the task allows
- [ ] Instances proved with search_game_tree / inspect_instance
  Not run: offline task, Studio not used. The Game Master applies the file and proves it.
- [ ] get_console_output clean
  Not run: offline task, Studio not used.

ISSUES:
#1 [HIGH]: The Crit mark's non-crit is not explained by the spawn grace
Location: ServerStorage.VoxelTest.GameplayHarness critHit (lines 748-788) and ServerScriptService.Server.Services.FallService sample/Falling (lines 148-211, 267-276), in ROOT\new-r2
Expected: Falling(p) true within CRIT_HIT_DEADLINE (0.30 s) of the 8-stud lift.   Actual: falling=false at 0.32 s. Per the code the swing comes at least 5.7 s after StartedAt, while the player's grace ends 2 s after his single "Spawned".
Impact: C170 Crit fails; the crit mechanic itself is untested in Studio.
Fix: luau-scripter (fix round 3, the owner of GameplayHarness and FallService) — add FallService.Debug(p) at the swing to the Crit evidence. If the lag of a server PivotTo on a client-owned root is the cause, lift higher and extend the deadline, or count from the first sample that sees the lift. Do not change the grace on this evidence alone.
#2 [LOW]: SprintHit's predicted top is 0.5 studs under the band's top
Location: ServerStorage.VoxelTest.GameplayHarness SPRINT_TRAVEL { 12, 19 }; Config.Gameplay.Knockback.SprintBonus 26
Expected: 12-19.   Actual (predicted): 16.5-18.5.
Impact: a long frame or a weaker brake could read just over 19.
Fix: Game Master — if C170 reads over 19, run tKnockSweep with sprintBonus { 22, 24 } and take the row that lands mid-band (a data write in 13b, not code).
#3 [LOW]: Holds now last the flight, so other harness checks that hit bots see throws of about 9 studs, not about 2.5
Location: reruns with the preview on (BotHarness C02/C04, TrainingHarness useHit/dummyDrive, the Immunity mark)
Expected: these re-place their target before each hit.   Actual: TrainingHarness (freshDummy, standAt Home) and GameplayHarness (place) do. BotHarness C02/C04 were not read for this.
Impact: a check that swings twice at an unplaced bot could fall out of reach.
Fix: Game Master — watch the reruns; a reach failure there is the intended longer push, not this fix.

WAITING ON AIDEN:
- None

TOTAL: 1 scripts, 146 lines
READY FOR REVIEW
