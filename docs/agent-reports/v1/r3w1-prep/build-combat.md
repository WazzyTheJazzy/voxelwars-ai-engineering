=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). READ ONLY: no Studio call was made (the mirror equals Studio)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\build-combat.md
Architecture: scratchpad r3w1\design.md (parts 1 and 2), plan published-i-am-testing-rippling-moon.md ("Wave 1: the fight and the fall"), contract scratchpad r3w1\contract.md (sections 2.2-2.6)
Mode: E cross-cutting (the Combat owner's share; offline, full new Sources under ROOT\new, nothing written to Studio)
Task: Held knockback, the sprint bonus, EndSprint and HitImmunity, plus crits (multiplier, SetAirProbe, the crit flag in Damage and Combat_Hit, the HitCrit layer) and CombatService._Break.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.KnockbackHold (ModuleScript, 125 lines): the held push, Apply / Clear / Held (contract 2.2). Nothing runs or connects at require time. Written to ROOT\new\ReplicatedStorage\Shared\KnockbackHold.luau.

SCRIPTS MODIFIED:
(Each file's orig is in ROOT\orig and is byte-identical to the mirror (`cmp`). Each full new Source is in ROOT\new.)
- ServerScriptService.Server.Services.CombatService (ModuleScript, 426 -> 528 lines) [rewrite]
  - The Knockback predicate, HitImmunity, the sprint bonus, the held push, EndSprint, the Crit predicate, the multiplier, the seventh Damage parameter, SetAirProbe and _Break.
  - Changed lines: 8 (one header line, the Damage parameter list's comma, the immunity line, the Damage call, and the old knockback() call moved one indent into its else branch). Everything else is an insertion.
- ServerScriptService.Server.Services.StanceService (ModuleScript, 195 -> 207 lines) [surgical]
  - Adds EndSprint, modelled on SetDrawing, and one header paragraph. Insertions only: 0 lines changed.
- ServerScriptService.Server.Services.AudioEvents (ModuleScript, 165 -> 179 lines) [surgical]
  - A crit sends Combat_Hit with a fifth argument, true. Today's four-argument call is kept byte-identical as the non-crit path.
- StarterPlayer.StarterPlayerScripts.Controllers.AudioCombat (ModuleScript, 200 -> 213 lines) [surgical]
  - onHit takes a fifth parameter, crit, and layers Combat.CritRow over the hit row under the Crit predicate.

CHANGED FUNCTIONS (reason / off-path argument / how a play test sees it):
- KnockbackHold.Apply(root, kb, rows?)
  - Reason: B1. The Humanoid brakes a velocity set on its own at once, so a throw is about 1 stud today. Apply sets the velocity as old x KeepOld + kb, with the rise capped at kb.Y. One plane-mode LinearVelocity (X/Z, World, MaxForce) then holds the horizontal, and each Heartbeat decays it by AirKeepPerSecond^dt.
  - Ends: a landing after MinHoldSeconds, MaxHoldSeconds, Died, Destroying, or Clear. A new Apply replaces the hold. A body that is already dead keeps the push but gets no hold.
  - Off: nothing calls it. CombatService calls it only under kbOn, and Interact only with hold == true (Client owner).
  - Play test: hit an idle bot. It travels 6-11 studs and rises about one block. `HumanoidRootPart.KnockbackHold` (LinearVelocity) and `KnockbackHoldAttachment` exist until it lands, and `KnockbackHold.Held(root)` is then false.
- KnockbackHold.Clear(root) / KnockbackHold.Held(root)
  - Reason: the removal path and the harness's proof of removal.
  - Off: never called.
  - Play test: Held is true at once after a hit and false after the landing or by 0.45 s at most.
- CombatService.attack (local)
  - Reason, in contract 2.4's order:
    - `kbOn` = Knockback predicate and not broken.Knockback.
    - Immunity is HitImmunity when kbOn, else HitInvulnerability.
    - `crit` from isCrit; the amount is multiplied by Crit.Multiplier before Damage.
    - `sprinting` is read before the hit.
    - Damage gets a seventh argument, `if crit then true else nil`.
    - kbOn: H = Horizontal (+ SprintBonus when sprinting), V = Vertical, through heldKnockback, then endSprint when sprinting.
    - The "Knockback" MatchEvents payload is unchanged.
  - Off (Gameplay.Enabled false, or a feature's Enabled false, or _Break):
    - kbOn is false, so the immunity is `now + Config.HitInvulnerability` and the push is today's `knockback(victim, dir * KnockbackHorizontal + (0, KnockbackVertical, 0))` exactly.
    - isCrit returns false before the probe is called, so the amount equals the damage and the seventh argument is nil.
  - Play test:
    - A second swing within 0.5 s is refused "invulnerable".
    - A sprint hit throws at least 4 studs further, and the attacker's character attribute Stance turns "Walk".
    - A falling attacker's hit has crit = true and 1.5x dealt in the "Damage" event.
- CombatService.Damage(..., itemId?, crit?)
  - Reason: the crit flag reaches the bus.
  - The payload gains `crit = if crit == true then true else nil`. A nil value adds no key.
  - Credit: an attacker of nil leaves lastHits alone, as today, so a fall keeps the last hitter's kill credit.
  - Off: every caller passes six or fewer arguments, or nil, so the payload table is exactly today's.
  - Play test: the AudioHarness / BotHarness "Damage" logs show crit = true only on airborne hits.
- CombatService.SetAirProbe(fn?) (new)
  - Reason: FallService registers Falling without a require cycle.
  - Off: stored only. isCrit never reads it while the Crit predicate is false.
  - Play test: with FallService.Init run, jump-hits crit and grounded hits do not.
- CombatService._Break(name, on) (new)
  - The house pattern: `assert(Config.IsStudio, ...)`, then `broken[name] = if on then true else nil`.
  - "Knockback" gives today's push, immunity and no EndSprint; "Crit" gives no crit.
  - Off: never called live.
  - Play test: the C170 controls must FAIL under it.
- CombatService local helpers (new):
  - heldKnockback: bots get KnockbackHold.Apply; players get FireClient(Combat_Knockback, vector, true).
  - isSprinting: the attacker character's Config.Stance.Attribute == "Sprint". Bots never have the attribute.
  - endSprint: only with Theme.Polish.Enabled. It looks StanceService up lazily with `script.Parent:FindFirstChild("StanceService")` and caches it, never at module scope.
  - isCrit: the predicate, not broken.Crit, a probe present, and `pcall(probe, attacker)` returning true. A probe error is false.
- StanceService.EndSprint(player) (new)
  - `states[player]` with Stance == "Sprint" goes to setStance(state, "Walk"), which writes the attribute and the speed. A bot, a missing state or another stance is a no-op.
  - Off: only CombatService's kbOn branch calls it.
  - Play test: sprint (Ctrl) and land a hit. The attribute flips Sprint -> Walk and WalkSpeed drops back to the class speed.
- AudioEvents onDamage (local)
  - A crit (`e.crit == true`) fires Combat_Hit with today's arguments plus `true`, then `continue`. The non-crit call is the original text, untouched.
  - Off: e.crit is never true, so every hit takes today's call. No trailing nil is added.
  - Play test: AudioProbe's hit watch still logs four fields. A listener with five parameters sees `true` only on crits.
- AudioCombat onHit (local)
  - A fifth parameter, crit: unknown. When `crit == true`, the Crit predicate holds and COMBAT.CritRow is non-nil, it plays CritRow with the same options. The order is: hit row, then HitArmour, then CritRow.
  - Off: crit is nil, and the CritRow row does not exist, so nothing new plays. HitRows is untouched, so AudioProbe's hitEval counts do not move.
  - Play test: a crit sounds as the sword hit plus a higher-pitched copy (HitSword's asset at 1.4).

REMOTES:
- Combat_Knockback (RemoteEvent, server->client, payload: velocity: Vector3, hold: true?)
  - Fired by ServerScriptService.Server.Services.CombatService; handled by StarterPlayer.StarterPlayerScripts.Controllers.Interact.
  - The second argument is sent only under kbOn. Interact's handling of `hold` is the Client owner's change (contract 2.7).
- Combat_Hit (RemoteEvent, server->client, payload: victim: Model, kind: string, armoured: boolean, attacker: Model?, crit: true?)
  - Fired by ServerScriptService.Server.Services.AudioEvents; handled by Controllers.AudioCombat (and FeelFx, AudioProbe).
  - The fifth argument goes only on a crit.
- No new remote. No client->server change. Combat_Attack keeps its attackLog rate gate and the Participant.FromInstance resolve.

INTERFACE CONTRACT:
- Attributes:
  - Character `Stance` (string): written by StanceService only (EndSprint now included). Read by CombatService (sprint bonus), Stance.luau (Movement owner: drops its sprint on Sprint->Walk) and every client.
- Instances:
  - root.KnockbackHold (LinearVelocity) and root.KnockbackHoldAttachment (Attachment): written by Shared.KnockbackHold, read by KnockbackHold.Held and the harness.
- Config keys read (all already in ROOT\new Config.luau; none requested):
  - Gameplay.Enabled
  - Gameplay.HitImmunity = 0.5
  - Gameplay.Knockback.{Enabled, Horizontal 30, Vertical 26, SprintBonus 26, KeepOld 0.5, AirKeepPerSecond 0.15, MinHoldSeconds 0.08, MaxHoldSeconds 0.45, MaxForce 1e5}
  - Gameplay.Crit.{Enabled, Multiplier 1.5}
  - Stance.Attribute = "Stance"
  - Audio.Combat.CritRow = "HitCrit" (exists only when Config loads with crits on)
  - IsStudio
  - The pinned off values: KnockbackHorizontal 38, KnockbackVertical 26, HitInvulnerability 0.45.
- Cross-file signatures, exactly as contract 2.2-2.6:
  - KnockbackHold.Apply(root: BasePart, kb: Vector3, rows: Config.KnockbackRows?)
  - KnockbackHold.Clear(root)
  - KnockbackHold.Held(root): boolean
  - CombatService.Damage(victim, amount, attacker?, ignoreArmor?, source?, itemId?, crit: boolean?)
  - CombatService.SetAirProbe(fn: ((Participant) -> boolean)?)
  - CombatService._Break(name: string, on: boolean)
  - StanceService.EndSprint(player: any)
- Authority: the server decides every knockback vector, the hold flag, the sprint bonus, immunity, crit and multiplier.
  - The client's KnockbackHold moves only its own character, with the vector the server chose.
  - Sounds decide nothing.

INSTANCES CREATED:
- None in Studio. At run time KnockbackHold creates root.KnockbackHold (LinearVelocity) and root.KnockbackHoldAttachment (Attachment), at most one each per root, gone within MaxHoldSeconds.

ASSETS USED:
- None new. HitCrit reuses rbxassetid://9113500009, HitSword's asset, through the Contract owner's Config row.

SCHEMA MODULE: N/A (no saved data touched)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every file: --!strict on line 1, a final `return <Module>`, LF only (0 CR), no BOM, one final LF, ASCII only.
  - Sizes: KnockbackHold 4,149 chars; CombatService 18,508; StanceService 6,406; AudioEvents 6,097; AudioCombat 7,200. All are under 200,000.
- [x] StyLua 2.5.2 `--check` exit 0 with games/voxelwars/stylua.toml.
  - It reformatted only one statement, the seven-argument Damage call.
  - Run from T-Interactive/pipeline/vendor, the binaries Foreman's lib/lint.mjs resolves.
- [x] Selene 0.29.0 exit 0 (0 errors, 0 warnings) with games/voxelwars/selene.toml.
  - A deliberate control file (an unused local and an undefined global) failed with 1 error and 1 warning, so the roblox std and the rules were really applied.
  - The orig CombatService and AudioCombat also lint clean.
- [x] The off path was walked line by line for every changed function (above).
  - StanceService: insertions only.
  - AudioEvents: the non-crit FireClient text is unchanged.
  - CombatService: the off-branch knockback() call and its numbers are identical.
- [x] Purchase-finished handlers (R2): none touched. ProcessReceipt assignments in place: 0 in these files.
- [x] Handlers: no new handler.
  - Combat_Attack keeps attackLog and the FromInstance resolve.
  - Both changed remotes are server->client, and every client argument is narrowed with typeof/== true (E5, R3 unchanged).
- [x] No DataStore call (E4 N/A). No magic number: every new tunable is a Config row; the only new literals are instance and stance names. No loadstring (E3). No permission flag (E2).
- [x] The repo is untouched (`git status` clean). The mirror is read only, and no Studio call was made.
- [ ] The Luau type check was not run.
  No luau-analyze or luau-lsp is on this machine. The types were checked by hand:
  - `damage` is refined to number after its early return.
  - `amount: number` replaces a compound assignment on a `number?` local.
  - The KnockbackRows type comes through `Config.KnockbackRows`, the same way the code already uses `Participant.Participant`.
- [ ] Instances proved in Studio, and get_console_output.
  Offline prep. Nothing was written to Studio; the integrate step proves these.

ISSUES:
#1 [LOW]: Net.luau's remote list still shows the old payloads
Location: ReplicatedStorage/Shared/Net.luau:41 and :50 (comments only)
Expected: `Combat_Knockback (velocity: Vector3, hold: true?)` and `Combat_Hit (..., attacker: Model?, crit: true?)`.   Actual: the pre-Wave-1 shapes.
Impact: none at run time. A reader of Net.luau misses the optional arguments.
Fix: contract owner (Net.luau is in no owner's list). Update the two comment lines, or leave them for a docs pass. No code change.

#2 [LOW]: A harness teleport during a hold carries the held speed
Location: ServerStorage/VoxelTest/GameplayHarness.luau (Tests owner), e.g. a placeBot right after a throw
Expected: each mark starts still.   Actual: a hold lives up to MaxHoldSeconds (0.45 s). A PivotTo inside it keeps the PlaneVelocity until the body lands.
Impact: a flaky KnockBot / SprintHit / tKnockSweep trial when trials run back to back.
Fix: luau-scripter (tests). Call `KnockbackHold.Clear(root)` (and zero AssemblyLinearVelocity) before placing a bot between trials. A respawn is a new character, so it is already safe through Destroying.

#3 [LOW]: A short throw from an early landing is tuned by data
Location: Config.Gameplay.Knockback.MinHoldSeconds (0.08)
Expected: the hold survives take-off.   Actual: untested in Studio. If FloorMaterial still reads a floor 0.08 s after the push (about 1.5-1.7 studs up), the hold ends at once and KnockBot measures short.
Impact: KnockBot / KnockPlayer below the 6-stud band.
Fix: Game Master in Studio. Raise MinHoldSeconds (for example 0.15) as a data write before any code change. The code fallback, ending a landing only after Air was seen once, is a one-line change in KnockbackHold.Apply.

#4 [INFO]: Write order dependency
Location: CombatService.luau line 33, `require(Shared:WaitForChild("KnockbackHold"))` at module scope (contract rule 0.3 allows it)
Expected: KnockbackHold (step 2a) lands before CombatService (step 5).   Actual: that is the contract's write order.
Impact: if the order slipped, the server boot would wait on CombatService's require.
Fix: Game Master. Keep step 2a before step 5, and prove KnockbackHold's Source in Studio before writing CombatService.

#5 [INFO]: Other owners complete the wiring
Location: Interact.luau (Client owner), Stance.luau and FallService.luau (Movement owner)
Expected: Interact reads `(velocity, hold)` and calls KnockbackHold.Apply under the Knockback predicate when hold == true (contract 2.7). Stance drops its local sprint on the Sprint->Walk attribute change (2.10). FallService.Init calls `CombatService.SetAirProbe(FallService.Falling)` (2.11).   Actual: not in this owner's files.
Impact: without them, a player victim's push is today's unheld set, the client re-requests Sprint after EndSprint, and no hit is a crit.
Fix: those owners, as contracted. No contract change is needed.

WAITING ON AIDEN:
- None

TOTAL: 5 scripts (1 new, 4 modified), 1252 lines
READY FOR REVIEW
