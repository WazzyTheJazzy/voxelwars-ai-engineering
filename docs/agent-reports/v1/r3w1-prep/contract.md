=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). READ ONLY: one read of workspace.Gravity, nothing written
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\contract.md
Architecture: scratchpad r3w1\design.md + plan published-i-am-testing-rippling-moon.md ("Wave 1: the fight and the fall")
Mode: E cross-cutting (contract step: the shared Config plus the interface contract; offline, no Studio writes)
Task: Write the new Config.luau and the cross-file contract for Wave 1.

SCRIPTS CREATED:
- None (offline prep; nothing written to Studio)

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (ModuleScript, 2612 -> 2799 lines) [insertions only]
  - Where it was written: ROOT\new\ReplicatedStorage\Shared\Config.luau. The orig is in ROOT\orig, byte-identical to the mirror.
  - What was added:
    - The exported types (FeatureSwitch, GravityRows, KnockbackRows, CritRows, FallRows, SprintRows, DebrisRows, GameplayRows, SkyWarsGuarantee, RefillCopy).
    - Config.Gameplay after Config.Stance, with the master Enabled = false and each feature's Enabled = true.
    - FallDamage = true in Modes.BedWars, Modes.SkyWars and Modes.Duels, and in Config.Training. Training is not a Modes row.
    - Modes.SkyWars.RefillAt = {180, 330}, RefillCopy and Guarantee = {Sword = true, Blocks = 32, Armour = true}.
    - Audio.Rows.HitCrit (HitSword's asset at Speed 1.4) and Audio.Combat.CritRow, both built only when the Crit predicate holds at load.
  - Proof that no existing line changed: `diff` shows 7 hunks, all "a" (added), and 0 lines removed. KnockbackHorizontal 38, KnockbackVertical 26 and HitInvulnerability 0.45 are untouched.

REMOTES:
- No new remotes. Two existing server->client remotes gain an optional trailing argument (the contract, section 2):
- Combat_Knockback (RemoteEvent, server->client, payload: velocity: Vector3, hold: true?)
  - Fired by ServerScriptService.Server.Services.CombatService; handled by StarterPlayer.StarterPlayerScripts.Controllers.Interact.
  - `hold` is sent only when the Knockback predicate holds and the control is off.
- Combat_Hit (RemoteEvent, server->client, payload: victim: Model, kind: string, armoured: boolean, attacker: Model?, crit: true?)
  - Fired by ServerScriptService.Server.Services.AudioEvents; handled by Controllers.AudioCombat and Controllers.FeelFx.
  - The fifth argument is sent only on a crit.

INTERFACE CONTRACT:
- Written to C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\contract.md. It holds:
  - the predicate;
  - every signature;
  - the owner table;
  - the write order with each parent and ClassName;
  - participant identity, and how FallService finds the match and mode;
  - the names table;
  - the decisions this contract makes beyond design.md.
- Attributes:
  - The character attribute Stance (string) has one writer, StanceService. Its readers are Stance.luau and CombatService (the sprint bonus).
  - ServerStorage.VoxelTest.GameplayMarks (number 0..8) is set by GameplayHarness and read by the Game Master and `check C170`.
- Config keys (the full list is in contract section 2.1):
  - Balance.Gameplay.Enabled = false
  - Gameplay.HitImmunity = 0.5
  - Gameplay.Gravity = {Enabled = true, Value = 115}
  - Gameplay.Knockback = {Enabled = true, Horizontal = 30, Vertical = 26, SprintBonus = 26, KeepOld = 0.5, AirKeepPerSecond = 0.15, MinHoldSeconds = 0.08, MaxHoldSeconds = 0.45, MaxForce = 1e5}
  - Gameplay.Crit = {Enabled = true, Multiplier = 1.5, MinFallSpeed = 3, MinAirSeconds = 0.1, MinDrop = 0.5}
  - Gameplay.Fall = {Enabled = true, SafeBlocks = 3, PerBlock = 5, SampleSeconds = 0.05, SpawnGraceSeconds = 2, TeleportStuds = 20, Epsilon = 0.05, RayUpStuds = 1, RayDownStuds = 8, GroundStuds = 0.6}
  - Gameplay.Sprint = {Enabled = true, DoubleTapW = true, DoubleTapSeconds = 0.3, DoubleTapKey = W}
  - Gameplay.Debris = {Enabled = true, BreakPieces = 10, ChipPieces = 2, ChipSeconds = 0.15, Size = 0.45, Speed = 14, Gravity = 120, Life = 0.7, MaxParts = 90, CritPieces = 6, CritColor, ReducedScale = 0.3, FolderName = "FeelFxDebris", ModuleWaitSeconds = 5}
  - Gameplay.Refill = {Enabled = true}
- Authority: the server decides every knockback vector, hold flag, crit, fall damage amount, refill time and loot roll.
  - The client's KnockbackHold moves only its own character.
  - FeelFx is client-only decoration.
  - No new client->server input.
- RefillAt is counted from match.StartedAt, the match start (contract section 9, decision 1).

INSTANCES CREATED:
- None in Studio. The contract names the runtime instances its owners create:
  - root.KnockbackHold (LinearVelocity) and root.KnockbackHoldAttachment (Attachment);
  - workspace.FeelFxDebris (a client Folder).

ASSETS USED:
- rbxassetid://9113500009: HitSword's existing asset, reused by the new HitCrit row at Speed 1.4. No new id.

SCHEMA MODULE: N/A (no saved-data change; the schema baseline should come back UNCHANGED)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Config: --!strict on line 1, a final `return Config`, 90,769 characters (under 200,000), 2,799 lines, LF only, no BOM, a final LF
- [x] StyLua 2.5.2 --check exit 0 and Selene 0.29.0 exit 0, both from T-Interactive/pipeline/vendor, the binaries Foreman's lib/lint.mjs resolves, with games/voxelwars stylua.toml and selene.toml. The original passed both the same way first.
- [x] Insertions only (`diff`: 0 lines removed); the orig copy is byte-identical to the mirror (`cmp`)
- [x] No magic numbers. Every new tunable is a typed row: Gameplay is cast to GameplayRows, Guarantee to SkyWarsGuarantee, RefillCopy to RefillCopy, RefillAt to { number }
- [x] Switch-off: with Gameplay.Enabled false the Config adds data only. HitCrit and CritRow do not exist, so AudioMix, the sound board and AudioProbe see today's rows
- [ ] The Luau type check was not run
  No luau-analyze or luau-lsp binary is on this machine. The types were checked by hand: no post-literal property added to a sealed table, and the HitCrit write goes through the existing `{ [string]: any }` Audio table.
- [ ] Remote cross-reference (R1) and runtime behaviour
  Not applicable in this step. The builders implement against the contract, and the integrate step runs the mirror-gate on every prefix.
- [x] The repo is untouched (`git status` clean). Studio was read once (workspace.Gravity = 196.2, StarterPlayer.CharacterJumpHeight = 7.2) and nothing was written

ISSUES:
#1 [MEDIUM]: Bots do not re-loot after a refill with today's brain
Location: ServerScriptService/Server/Bots/Brains/SkyWars.luau:60-79
Expected: design.md says bots "re-loot by themselves (reads Opened)".   Actual: brain.Looted latches true after the first loot, and nearestChest only looks 12 studs out.
Impact: in bot matches a refill would do nothing for bots.
Fix: luau-scripter (skywars). Per contract 2.14, SkyWars.luau clears p.Brain.Looted and p.Brain.LootTries for each bot at each refill. Brains/SkyWars stays unchanged and unowned.
#2 [MEDIUM]: Training's chest shares SkyWars' chest code and loot table
Location: ServerScriptService/Server/Modes/Training.luau:153-163
Expected: the guarantee applies to Sky Wars island chests only.   Actual: Training calls SkyWars.AddChest with IslandLoot and opens through SkyWars.OpenChest.
Impact: a guarantee keyed on the loot table would change Training's chest and its pins.
Fix: luau-scripter (skywars). Per contract 2.14, add a new optional `island` parameter to AddChest and the Chest.Island field, and gate the guarantee on match.Mode.Id == "SkyWars".
#3 [MEDIUM]: The C59 throw slack may not hold with held knockback
Location: ServerStorage/VoxelTest/MetaHarness.luau:3670, 3798
Expected: design.md lists C59 as unchanged.   Actual: C59 compares crouched against standing throw within 0.5 studs; today's throw is about 1 stud, and a held throw is 6-11 studs.
Impact: C59 could fail on the switched-on rerun.
Fix: luau-scripter (tests). Rerun C59 with the switch on and, if it fails, report it against the contract. The fix is not a change to the knockback rows.
#4 [LOW]: A harness wait meets the new immunity on the boundary
Location: ServerStorage/VoxelTest/TrainingHarness.luau:77
Expected: the wait is longer than the immunity.   Actual: INVULNERABLE_WAIT = HitInvulnerability + 0.05 = 0.50, which equals HitImmunity 0.5 with the switch on.
Impact: Training pins flake ("invulnerable").
Fix: luau-scripter (tests). Derive the wait from Gameplay.HitImmunity while the Knockback predicate holds (contract 2.16).
#5 [LOW]: The task text counts three new scripts; there are four
Location: task step 2(d)
Expected: three.   Actual: KnockbackHold, FallService, FeelFx and GameplayHarness, all ModuleScripts.
Impact: none.
Fix: none. The contract section 4 lists all four.

WAITING ON AIDEN:
- None

TOTAL: 1 script (Config), 2799 lines; contract.md 1 file
READY FOR REVIEW
