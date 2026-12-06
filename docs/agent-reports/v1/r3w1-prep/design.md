# VoxelWars Release 3, Wave 1: technical design (the brief for every Workflow A agent)

The approved plan is `C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md`. Its requirements C1-C7 and S1-S2 are Wave 1.

Inputs:
- **Code:** the mirror at `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror`, from here on `MIRROR`. It equals Studio exactly: 155 scripts, digest 2423447168, live v757.
- **Line numbers** below are approximate. Re-read the code before relying on any of them.

## Aiden's choices that shape the numbers

- **Speeds:** keep Roblox speeds (WalkSpeed 16, SprintMult 1.3, unchanged).
- **Jump:** classic floaty arc. `workspace.Gravity = 115` with JumpHeight 4.3 unchanged gives about 0.55 s in the air (2 × sqrt(2 × 4.3 / 115) = 0.547 s), and a 1-block (3-stud) step still clears.
- **Fall damage:** on in BedWars, SkyWars, Duels and Training. Duels is a flat floor, so its row changes nothing today. Training must not hurt players on spawn or on harness teleports; the SpawnSafe mark proves that.
- **Cut from Wave 1:** sprint FOV kick and hurt camera tilt (ViewModel and ChestCutscene already own FOV and the camera), Fireball and Snowball (each needs a mesh, C55 and C65 pin items), and TNT (Wave 3).

## Rules for every file

- **Switch:** while `Config.Gameplay.Enabled == false`, every changed file must behave exactly like today's build. The master switch `Config.Gameplay.Enabled = true` is the LAST write of the wave.
- **Per-feature switches:** each feature also checks its own `Enabled`, so one feature can be turned off with a one-row write.
- **Feature predicate:** use exactly `Config.Gameplay.Enabled and Config.Gameplay.<Feature>.Enabled`.
- **Pinned rows stay:** the existing top-level rows `KnockbackHorizontal 38`, `KnockbackVertical 26` and `HitInvulnerability 0.45` keep their values; they are the switched-off behaviour, and the MetaHarness C56/C58 pins check them. New values live only under `Config.Gameplay`.
- **Format:** `--!strict` on line 1, a final `return`, LF only, no BOM, a final LF, StyLua-formatted (`games/voxelwars/stylua.toml`) and Selene-clean (`games/voxelwars/selene.toml`).
- **Constants:** no magic numbers. Every tunable is a Config row.
- **Text and assets:** mechanics only. No Minecraft name, mobs, textures, sounds or music, and no borrowed upgrade names. Player-facing text is our own wording. The crit sound reuses HitSword's existing asset at Speed 1.4, so nothing is uploaded.
- **Server authority:** every remote stays validated. No client-supplied amount or outcome is trusted.

## Config (the Contract agent owns Config.luau)

```
Gameplay = {
  Enabled = false,
  HitImmunity = 0.5,
  Gravity = { Enabled = true, Value = 115 },
  Knockback = { Enabled = true, Horizontal = 30, Vertical = 26, SprintBonus = 26, KeepOld = 0.5,
                AirKeepPerSecond = 0.15, MinHoldSeconds = 0.08, MaxHoldSeconds = 0.45, MaxForce = 1e5 },
  Crit = { Enabled = true, Multiplier = 1.5, MinFallSpeed = 3, MinAirSeconds = 0.1, MinDrop = 0.5 },
  Fall = { Enabled = true, SafeBlocks = 3, PerBlock = 5, SampleSeconds = 0.05, SpawnGraceSeconds = 2,
           TeleportStuds = 20, Epsilon = 0.05 },
  Sprint = { Enabled = true, DoubleTapW = true, DoubleTapSeconds = 0.3 },
  Debris = { Enabled = true, BreakPieces = 10, ChipPieces = 2, ChipSeconds = 0.15, Size = 0.45, Speed = 14,
             Gravity = 120, Life = 0.7, MaxParts = 90 },
  Refill = { Enabled = true },
}
```

- **Placement:** the table goes right after `Config.Stance` (about Config.luau:628).
- **Vertical 26:** at gravity 115 the knockback peak is 26² / (2 × 115) ≈ 2.9 studs, about one block. The horizontal values are tuned in Studio by `tKnockSweep`.
- **Mode rows:**
  - `Modes.BedWars.FallDamage = true`, `Modes.SkyWars.FallDamage = true`, `Modes.Duels.FallDamage = true`, and Training's FallDamage row (wherever Training's mode table lives, about Config.luau:631-800).
  - `Modes.SkyWars.RefillAt = { 180, 330 }` (seconds after the cages open, or after the match start; state which in the contract).
  - `Modes.SkyWars.Guarantee = { Sword = true, Blocks = 32, Armour = true }`, applied to island chests only.
- **Audio row:** `HitCrit` beside HitSword (about Config.luau:1597-1632 and 2164-2174), using HitSword's asset at Speed 1.4.

## What to build

### 1. Knockback (Combat owner)

**New `ReplicatedStorage/Shared/KnockbackHold.luau`,** used by the client for its own character and by the server for bots:
- `Apply(root: BasePart, kb: Vector3, rows)` sets the new velocity:
  - horizontal = old horizontal × KeepOld + kb horizontal
  - vertical = min(old.y × KeepOld + kb.y, kb.y)
- The horizontal is then held by one plane-mode LinearVelocity per root (VelocityConstraintMode Plane on X/Z, RelativeTo World, MaxForce), on its own Attachment.
- The held speed decays by AirKeepPerSecond ^ dt on each Heartbeat.
- The hold is removed:
  - on landing (FloorMaterial not Air, after MinHold)
  - at MaxHold
  - on Died
  - on Destroying
- A new hit replaces the target.
- **Why:** today C59 measures about 1 stud of travel, because the Humanoid brakes horizontal velocity at once. That is bug B1.

**Wiring:**
- **Client:** Interact.luau (about 1165-1171) calls `KnockbackHold.Apply` when the switch is on; otherwise it keeps today's direct velocity set. This file is owned by the Client agent, which makes that one call.
- **CombatService `knockback` (about 148-158):**
  - Bots are server-owned, so the server calls `Apply` for them.
  - Players still get FireClient(velocity).
- **CombatService `attack` (about 160-215):**
  - H = Horizontal, plus SprintBonus when the attacker character's attribute `Stance` is "Sprint". StanceService is that attribute's only writer.
  - After a landed hit by a sprinting attacker, call a new `StanceService.EndSprint(player)`, modelled on SetDrawing (about 149-160).
  - With the switch on, use `Gameplay.HitImmunity` in place of `HitInvulnerability`.
- **Stance.luau:** on a Combat_Hit whose attacker is our own character, set local `sprinting = false`, so `sendLatest` does not re-request Sprint. This is the Movement owner's part.

### 2. Crits (Combat owner, Movement owner)

**New `ServerScriptService/Server/Services/FallService.luau` (Movement owner)** tracks every match participant, players and bots, at 1/SampleSeconds (20 Hz):
- **Floor:** a downward ray that excludes every character and respects CanCollide.
- **Feet:** from `CharacterRig.FeetY` (find it).
- **Peak:** the highest feet position while airborne.
- **Reset** on MatchService "Spawned" (about 411), on any jump of more than TeleportStuds between samples, and during spawn grace.
- `FallService.Falling(p): boolean` is true when all hold:
  - airborne for at least MinAirSeconds
  - vertical speed below -MinFallSpeed
  - dropped at least MinDrop from the peak

**CombatService (Combat owner):**
- `CombatService.SetAirProbe(fn)` registers the probe, so there is no require cycle. FallService.Init calls it.
- At the melee damage (about 189-202), a crit multiplies damage by Crit.Multiplier.
- `Damage` (about 102-132) gains an optional `crit: boolean?` parameter after the existing ones. It is passed on in the "Damage" MatchEvents payload as `crit`, and as a fifth Combat_Hit argument (AudioEvents about 74-81).
- AudioCombat `onHit` (about 99-120) plays `HitCrit` when the crit flag is true.
- FeelFx draws crit sparks (Client owner) from the same Combat_Hit fifth argument.

### 3. Fall damage (Movement owner)

- **On landing,** FallService computes:
  - blocks fallen = (peak − floor top) / 3
  - damage = max(0, floor(blocks − SafeBlocks + Epsilon)) × PerBlock
  - then calls `CombatService.Damage(p, damage, nil, true, "fall")`. Check the real signature.
- **Credit:** damage with no attacker leaves the last-hit record alone (CombatService about 121-123), so MatchService's GetKiller credits the last hitter within KillCreditWindow with no extra code. Verify this.
- **When it acts:** only when `Config.Modes[match mode].FallDamage` is true, and not before cages release (Sky Wars `match.Data.Released` or equivalent).
- **Spawn heights:**
  - Bed Wars respawns 3 studs above the island.
  - The Sky Wars cage floor is 3 blocks above the island, which gives 0 damage.
  - Training spawns: check them.
  - The spawn grace covers all of these anyway.
- **Init:** Main.server, after the services (about 188), requires FallService with FindFirstChild plus a pcall'd Init, guarded by the switch (the same pattern as ArenaDecor, about 136-151).

### 4. Gravity (Movement owner)

- Main.server sets `workspace.Gravity = Config.Gameplay.Gravity.Value` when the switch is on. It replicates to every client, and bots use the server value.
- **Side effect C124** (ArenaHarness about 528-551) computes jump reach from Stance.MaxSpeed 24, JumpHeight and workspace.Gravity. Reach rises from about 10 to about 13 studs, so arena decor islands can come into reach.
  - The Movement owner computes the new reach against the decor layout (ArenaDecor.luau and its rows, wherever they live).
  - It lists any decor that comes within reach, and the row changes that move it out.
  - Config, Theme and MetaConfig rows are requested from the Contract agent through `configRequests`. Changes to ArenaDecor.luau's own code are the Movement owner's.

### 5. Double-tap W (Movement owner)

Stance `onInputBegan` (about 345-355): two W presses within DoubleTapSeconds call `startSprint` (about 189-194). Inputs the game already processed (typing in chat) are ignored.

### 6. Debris (Client owner)

**New `StarterPlayer/StarterPlayerScripts/Controllers/FeelFx.luau`:**
- **Parts:** anchored cubes moved by a Heartbeat integrator, with CanCollide, CanQuery and CanTouch false, so Interact's rays, the bridge assist and the edge guard ignore them.
- **Folder:** a client folder in workspace, NOT under the camera, because C69 counts the camera's children (TrainingProbe about 2688).
- **Pool:** capped at MaxParts, with fewer pieces under reduced motion if the game has that setting.
- **Fed by:**
  - Block_Changed "Break" (position and blockId; AudioEvents about 107-121).
  - A new `Interact.OnMining(fn)`, called in hold-to-break (about 828-840) with the hit position.
  - Crit hits (the Combat_Hit fifth argument).
- **ClientMain** (about 56-92) requires it with a guarded require. ClientMain must also require Config.

### 7. Sky Wars refills and guarantees (Sky Wars owner)

- **Guarantee:** island chests (not the middle) always get a sword, at least `Guarantee.Blocks` blocks and one armour piece. The guarantee is filled first, then the weighted rolls continue (Modes/SkyWars.luau about 53-83 and 140-168).
- **Refill:**
  - The Chest type (about 35-41) keeps its Color (captured in `addChest`).
  - At each RefillAt time, `Tick` (about 232-239) does, once per time:
    - mark every chest unopened
    - re-enable its prompt
    - re-tint it with `TintChest`
    - show the title "CHESTS REFILLED"
    - fire a MatchEvents "ChestsRefilled"
  - The scoreboard (about 271-288) adds a "Refill in m:ss" line.
  - Bots re-loot by themselves (Brains/SkyWars reads `Opened`, about 34-36).
- **Studio hook:** `match.Data.RefillAt` overrides the times (the harness uses 12 s), and `Data.NoRefill` is the control.

## Studio-only controls

`_Break(name)` asserts `Config.IsStudio` (see the existing `Wardrobe._Break` pattern). Each control must make its feature behave exactly like today's build:
- CombatService: `_Break("Knockback")` and `_Break("Crit")`.
- FallService: `_Break("Fall")`.
- SkyWars: `Data.NoRefill`.

## Tests (Tests owner)

**New `ServerStorage/VoxelTest/GameplayHarness.luau`:**
- It plugs into BotHarness the way FeelHarness does (BotHarness about 482-505). MetaHarness loads it with the same guarded block (after about 4856).
- Results go to a "GameplayMarks" attribute. Each mark runs its control first, and the control must FAIL.

**C170 marks:**

| Mark | Asserts |
|---|---|
| KnockBot | An idle bot is thrown 6-11 studs and rises 2-4 |
| KnockPlayer (B1) | A bot's hit moves an idle player's replicated root 6-11 studs |
| SprintHit | Sprint and hit in the same frame throws 12-19 studs, at least KnockBot + 4; the attacker's stance is Walk afterwards |
| Crit | Player lifted 8 studs and hit 0.15 s later: crit true and 1.5x; a grounded hit is not a crit |
| Fall | In Bed Wars, a bot dropped exactly 7 blocks takes one "fall" hit of 20 with no attacker. Hit by the player, then dropped 25 blocks: its death credits the player |
| SpawnSafe | 0 fall damage from Bed Wars spawn and respawn, Sky Wars spawn plus cage release + 3 s, and Training spawn and its harness teleports |
| Gravity | `workspace.Gravity == 115`; a bot jump spends 0.5-0.6 s in the air and clears a 1-block step |
| Refill | With `Data.RefillAt = { 12, 24 }`: each refill fires once, an opened chest opens again, and the guarantee holds on 20 island rolls |

The bands above are starting bands; Studio tuning may move them, and the harness reads them from constants at the top of the file.

- **`tKnockSweep`** (Studio only) temporarily overrides the server's Gameplay.Knockback H, V and SprintBonus, and reports the travel for each value. Tuning then changes data, not code.
- **Pins to update.** Each file logs the crit flag and expects 1.5x on a crit:
  - AudioHarness: C108Damage (about 390-410), the log at about 442-449.
  - BotHarness: C02/C04 (the MELEE_DEALT 18 compare at about 1063 and 1110), the log at about 179-187.
  - TrainingHarness: `damageSince` (about 867-876), dummyDrive (about 1276-1279), useHit.
- **Unchanged:** C56, C58, C59, C55 and C65.

## Write order (every prefix behaves like today's live build)

1. Config, with every switch off.
2. KnockbackHold, FallService and FeelFx (new; nothing requires them yet).
3. GameplayHarness (Studio only).
4. StanceService.
5. CombatService.
6. AudioEvents.
7. AudioCombat, Stance and Interact.
8. SkyWars.
9. ArenaDecor, if it changes.
10. Main.server.
11. ClientMain.
12. The harness pins.
13. LAST: `Gameplay.Enabled = true`, after C170 passes and tuning is done. This is written in Studio by the Game Master, not in this prep.

## Risks to contain

- **The hold fights the Humanoid** (jitter against walls, sliding). Guards: the hard MaxHold cap and removal on landing, Died and Destroying. Fallback: a per-frame velocity write inside the same module.
- **Fall damage on spawn, cage or teleport.** Guards: spawn grace, the teleport reset, the exact floor height from the ray, Epsilon, and the SpawnSafe mark.
- **Harness checks seeing crits.** The minimum airtime plus the teleport reset keep teleport-then-hit patterns from crit-ing, and the pins are crit-aware anyway.
- **More void deaths from bots thrown further.** Rerun BotHarness C01-C19.
