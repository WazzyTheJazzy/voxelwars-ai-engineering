# VoxelWars Release 3 Wave 1: the cross-file contract

This contract is the only source of truth for every name that crosses a file in Wave 1. It sits on top of `design.md`, which is the brief. Where this contract decides something the brief left open, or changes it, section 9 says so and gives the reason.

- **MIRROR:** `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror`. It holds 155 scripts, digest 2423447168, live v757.
- **Config:** `ROOT\new\ReplicatedStorage\Shared\Config.luau` is written, StyLua-clean and Selene-clean. Every row named below exists there with the type shown.
- **Use the names exactly.** Never invent a cross-file name. A builder who needs a new Config row asks for it through `configRequests`. A builder who finds this contract wrong reports it under `issues` and does not work around it.

---

## 0. Rules for every file

1. **The switch.**
   - While `Config.Gameplay.Enabled == false`, every file behaves exactly like the live build. That means the same remote arguments, the same MatchEvents payloads, the same instances, the same numbers and the same requires that have side effects.
   - The master switch is written last, in Studio, by the Game Master.
   - **Studio preview.** In a Studio session only, the ReplicatedStorage attribute named by `Config.Gameplay.PreviewAttribute` (`"GameplayPreview"`) set to `true` makes Config load with `Config.Gameplay.Enabled = true`. Live servers and clients never read it. No other file reads the row or the attribute: every file keeps reading `Config.Gameplay.Enabled`, so it needs no code for the preview. Section 4, step 13 says when it is set and cleared.
2. **Read at use time.**
   - A feature reads its predicate (section 1) and its rows each time it acts: per hit, per input, per tick. It never copies them into a module-scope local.
   - A module may cache the table itself, for example `local GAMEPLAY = Config.Gameplay`. That is the same table, so `tKnockSweep`'s runtime writes are seen.
   - **Exceptions, read once at boot:**
     - Config's own Studio preview check (the attribute is read once, when Config loads).
     - Config's own `HitCrit` row.
     - Main.server's gravity write and FallService init.
     - ClientMain's FeelFx require.
3. **Module scope stays clean.**
   - The new modules (KnockbackHold, FallService, FeelFx, GameplayHarness) create nothing and connect nothing at require time. All their work is in `Init` or in the call.
   - Existing files do not gain a new module-scope `require` of a Polish-only module. StanceService, AudioEvents, Stance, AudioCombat and AudioMix are required only when `Theme.Polish.Enabled`.
   - Requiring `Shared.KnockbackHold` at module scope is allowed, because it has no side effects.
4. **No new remotes.**
   - Two existing server-to-client remotes gain one optional trailing argument each. Section 2 gives the exact shapes.
   - Nothing new goes from client to server.
5. **Server authority.**
   - The server decides every knockback vector, crit, fall damage amount, refill time and loot roll.
   - The client's `KnockbackHold` moves only its own character, which the client already simulates. FeelFx is client-only decoration.
   - No client argument is trusted. The only client input Wave 1 adds is the local double-tap of W, which sends the existing `Move_Stance("Sprint")`. That remote is already validated and rate-limited.
6. **Polish dependency.**
   - The live build runs with `Theme.Polish.Enabled = true`.
   - A Wave 1 path inside a Polish-only module (StanceService, AudioEvents, AudioCombat, Stance) simply does not exist with Polish off. This is acceptable, and nothing may require those modules to make it run.
7. **Studio controls.**
   - Every `_Break(name: string, on: boolean)`:
     - starts with `assert(Config.IsStudio, "<Module>._Break is Studio only")`;
     - stores `broken[name] = if on then true else nil`;
     - makes its feature behave exactly like today's build while it is on.
   - A control is a runtime override of the code path, never a Config write.
8. **Format.**
   - `--!strict` on line 1 and a final `return`.
   - LF line endings, no BOM, a final LF.
   - StyLua with `games/voxelwars/stylua.toml` (tabs, 100 columns) and Selene with `games/voxelwars/selene.toml`, run from `T-Interactive/pipeline/vendor/`.
   - Every Source stays under 200,000 characters.
9. **No magic numbers.**
   - Every tunable is a Config row.
   - Harness bands live as UPPER_SNAKE constants at the top of the harness file. That is the existing harness convention, and the brief allows it.
10. **Text.**
    - Mechanics only: no Minecraft names, mobs, textures, sounds or music, and no borrowed upgrade names.
    - Player-facing strings come from Config rows: `Modes.SkyWars.RefillCopy`.

## 1. The feature predicate

Use exactly `Config.Gameplay.Enabled and Config.Gameplay.<Feature>.Enabled`. A module-level table alias such as `GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled` is the same expression. Do not use a string-keyed helper: `(GAMEPLAY :: any)[name]` loses the types.

| Feature | Exact predicate | Also requires | What it governs | Read at |
|---|---|---|---|---|
| Gravity | `Config.Gameplay.Enabled and Config.Gameplay.Gravity.Enabled` | none | Main.server writes `workspace.Gravity = Config.Gameplay.Gravity.Value` | boot |
| Knockback | `Config.Gameplay.Enabled and Config.Gameplay.Knockback.Enabled` | CombatService: `not broken.Knockback` | H, V and SprintBonus; `HitImmunity` in place of `HitInvulnerability` (so C2's 0.5 s rides on this row: fix3); `StanceService.EndSprint` after a sprint hit; the held knockback (server for bots, client for its own character); Stance.luau dropping its local sprint | each hit, each Combat_Knockback, each attribute change |
| Crit | `Config.Gameplay.Enabled and Config.Gameplay.Crit.Enabled` | CombatService: `not broken.Crit` | the crit decision and multiplier; the `HitCrit` row and `Audio.Combat.CritRow` (Config, at boot); AudioCombat playing it; FeelFx sparks, which also need the Debris predicate (fix3) | each hit, each Combat_Hit |
| Fall | `Config.Gameplay.Enabled and Config.Gameplay.Fall.Enabled` | FallService: `not broken.Fall`; the mode's `FallDamage == true` (section 6) | landing damage | each landing |
| Sprint | `Config.Gameplay.Enabled and Config.Gameplay.Sprint.Enabled` | `Config.Gameplay.Sprint.DoubleTapW == true` | double-tap W | each W press |
| Debris | `Config.Gameplay.Enabled and Config.Gameplay.Debris.Enabled` | none | ClientMain requiring FeelFx (boot); every FeelFx effect, crit sparks included (fix3); Interact firing its `OnMining` listeners | boot, then each event or frame |
| Refill | `Config.Gameplay.Enabled and Config.Gameplay.Refill.Enabled` | SkyWars: `match.Data.NoRefill ~= true` | island chest guarantees (S1) and chest refills (S2), one row for both (fix3); the "Refill in" scoreboard line | each chest open, each tick, each scoreboard |

- **FallService sampling** runs while `Config.Gameplay.Enabled and (Config.Gameplay.Fall.Enabled or Config.Gameplay.Crit.Enabled)`. Main.server inits FallService under that same expression.
- **Forwarders vs deciders:**
  - Forwarders do not re-decide. CombatService puts `crit` in the payload only when it decided a crit, and AudioEvents forwards it as-is.
  - Deciders and players-of-effects check the predicate. AudioCombat and FeelFx check the Crit predicate before acting on the flag, and FeelFx checks the Debris predicate before that (fix3).
- **Shared rows and two strikes** (fix3, critic #5). The plan's two-strikes rule turns one failing feature off with a one-row write. Three rows carry more than one requirement, so that write takes the others with it. The Game Master reads this list before using a switch, and records what else goes off:
  - `Debris.Enabled = false` (C7 failed twice): no mining chips and no break burst, and no crit sparks either. FeelFx's crit handler returns on the Debris predicate, and ClientMain does not require FeelFx at all. C3 keeps its 1.5x damage and its HitCrit sound, and loses only the visible spark.
  - `Refill.Enabled = false` (S2 failed twice): no refills and no "Refill in" line, and no island guarantee either, so S1 goes too. S1 failing twice takes S2 with it the same way.
  - `Knockback.Enabled = false` (C1 failed twice): the held push, the sprint bonus, `EndSprint` and Stance.luau's sprint drop go. The immunity goes back to `HitInvulnerability` 0.45 s, so C2 and its Immunity mark go too. C2 failing twice takes C1 with it the same way.
  - `Crit.Enabled = false` takes the crit damage, the HitCrit sound and the sparks together. They are one requirement (C3).
  - `Gravity.Enabled = false` takes only C4 off, but C170's knockback bands were set at gravity 115. At 196.2 a plain hit rises 26² / (2 × 196.2) = 1.7 studs, under KnockBot's 2-4 band, so KnockBot reads a band failure while the push itself works. Rerun C170 and judge the bands, not the feature.
  - `Fall.Enabled = false` (C5) and `Sprint.Enabled = false` (C6) take only their own requirement. With Fall off, FallService keeps sampling while Crit is on, so crits stay.
  - Splitting a shared row (a `Guarantee.Enabled`, crit sparks outside the Debris check, or an immunity row of its own) is a code change for a later wave, not this one.

## 2. Cross-file names and signatures

`Participant` below is `Participant.Participant`, which is `Player | Bot` (section 7).

### 2.1 `ReplicatedStorage/Shared/Config.luau` (Contract owner, written)

**Exported types,** used as `Config.<Type>`:

```lua
export type FeatureSwitch = { Enabled: boolean }
export type GravityRows = { Enabled: boolean, Value: number }
export type KnockbackRows = { Enabled: boolean, Horizontal: number, Vertical: number, SprintBonus: number,
	KeepOld: number, AirKeepPerSecond: number, MinHoldSeconds: number, MaxHoldSeconds: number, MaxForce: number }
export type CritRows = { Enabled: boolean, Multiplier: number, MinFallSpeed: number, MinAirSeconds: number, MinDrop: number }
export type FallRows = { Enabled: boolean, SafeBlocks: number, PerBlock: number, SampleSeconds: number,
	SpawnGraceSeconds: number, TeleportStuds: number, Epsilon: number, RayUpStuds: number, RayDownStuds: number,
	GroundStuds: number, FootprintStuds: number }
export type SprintRows = { Enabled: boolean, DoubleTapW: boolean, DoubleTapSeconds: number, DoubleTapKey: Enum.KeyCode }
export type DebrisRows = { Enabled: boolean, BreakPieces: number, ChipPieces: number, ChipSeconds: number, Size: number,
	Speed: number, Gravity: number, Life: number, MaxParts: number, CritPieces: number, CritColor: Color3,
	ReducedScale: number, FolderName: string, ModuleWaitSeconds: number }
export type GameplayRows = { Enabled: boolean, PreviewAttribute: string, HitImmunity: number, Gravity: GravityRows,
	Knockback: KnockbackRows, Crit: CritRows, Fall: FallRows, Sprint: SprintRows, Debris: DebrisRows, Refill: FeatureSwitch }
export type SkyWarsGuarantee = { Sword: boolean, Blocks: number, Armour: boolean }
export type RefillCopy = { Title: string, Subtitle: string, Line: string, Seconds: number }
```

**`Config.Gameplay: GameplayRows`.** It sits right after `Config.Stance`.

| Row | Value |
|---|---|
| `Enabled` | `false` |
| `PreviewAttribute` | `"GameplayPreview"` (Studio only; see the Studio preview below) |
| `HitImmunity` | `0.5` |
| `Gravity` | `{ Enabled = true, Value = 115 }` |
| `Knockback` | `{ Enabled = true, Horizontal = 30, Vertical = 26, SprintBonus = 26, KeepOld = 0.5, AirKeepPerSecond = 0.15, MinHoldSeconds = 0.08, MaxHoldSeconds = 0.45, MaxForce = 1e5 }` |
| `Crit` | `{ Enabled = true, Multiplier = 1.5, MinFallSpeed = 3, MinAirSeconds = 0.1, MinDrop = 0.5 }` |
| `Fall` | `{ Enabled = true, SafeBlocks = 3, PerBlock = 5, SampleSeconds = 0.05, SpawnGraceSeconds = 2, TeleportStuds = 20, Epsilon = 0.05, RayUpStuds = 1, RayDownStuds = 8, GroundStuds = 0.6, FootprintStuds = 0.8 }` |
| `Sprint` | `{ Enabled = true, DoubleTapW = true, DoubleTapSeconds = 0.3, DoubleTapKey = Enum.KeyCode.W }` |
| `Debris` | `{ Enabled = true, BreakPieces = 10, ChipPieces = 2, ChipSeconds = 0.15, Size = 0.45, Speed = 14, Gravity = 120, Life = 0.7, MaxParts = 90, CritPieces = 6, CritColor = Color3.fromRGB(255, 236, 150), ReducedScale = 0.3, FolderName = "FeelFxDebris", ModuleWaitSeconds = 5 }` |
| `Refill` | `{ Enabled = true }` |

The design.md values are unchanged. Rows added beyond design.md are listed in section 9.

**Studio preview of the master switch.** Right after the Config table's closing `}`, and before the clip rows and the Polish block, Config runs:

```lua
if
	IS_STUDIO
	and game:GetService("ReplicatedStorage"):GetAttribute(Config.Gameplay.PreviewAttribute)
		== true
then
	Config.Gameplay.Enabled = true
end
```

- `IS_STUDIO` is Config's own `RunService:IsStudio()`. On a live server or client it is false, so the attribute is never read there.
- It runs before the Polish block, so `HitCrit` and `Audio.Combat.CritRow` follow the preview like every other reader.
- It is read once, when Config loads. A play session already running keeps what it loaded; a change to the attribute counts from the next session.
- The attribute is plain place data, not a script, so it never moves the script digest.

**Mode rows:**
- `Config.Modes.BedWars.FallDamage = true`
- `Config.Modes.SkyWars.FallDamage = true`
- `Config.Modes.Duels.FallDamage = true`
- `Config.Training.FallDamage = true`. Training is not a `Modes` row. Adding a `Modes.Training` row would add a `Mode_Training` key to CutsceneProbe's `for id in Config.Modes` icon check.

**Sky Wars rows:**
- `Config.Modes.SkyWars.RefillAt: { number } = { 180, 330 }`. These are seconds counted from `match.StartedAt`, the match start, on the same clock CageTime and Duration count on (section 9, decision 1).
- `Config.Modes.SkyWars.RefillCopy: RefillCopy = { Title = "CHESTS REFILLED", Subtitle = "Every chest has new loot.", Line = "Refill in ", Seconds = 2 }`.
- `Config.Modes.SkyWars.Guarantee: SkyWarsGuarantee = { Sword = true, Blocks = 32, Armour = true }`.

**Audio rows.** These exist only when, at Config load, `Theme.Polish.Enabled` and `Config.Gameplay.Enabled and Config.Gameplay.Crit.Enabled` are all true:
- `Config.Audio.Rows.HitCrit` is HitSword's row with `Speed = 1.4`: Id `rbxassetid://9113500009`, Volume 0.75, Group Sfx, 3D, Gap 0.05, RollMin 8, RollMax 70, Self2D, Jitter 0.05.
- `Config.Audio.Combat.CritRow = "HitCrit"`.
- With the switch off, neither key exists. AudioMix does not preload the row, the sound board does not list it, and AudioProbe does not load it.

**Unchanged and pinned:** `KnockbackHorizontal 38`, `KnockbackVertical 26`, `HitInvulnerability 0.45`, `Character.JumpHeight 4.3`, `Character.WalkSpeed 16`, `Stance.SprintMult 1.3`.

### 2.2 `ReplicatedStorage/Shared/KnockbackHold.luau` (NEW ModuleScript, Combat owner)

```lua
--!strict
local KnockbackHold = {}
function KnockbackHold.Apply(root: BasePart, kb: Vector3, rows: Config.KnockbackRows?): ()
function KnockbackHold.Clear(root: BasePart): ()
function KnockbackHold.Held(root: BasePart): boolean
return KnockbackHold
```

**`Apply`:**
- **Rows:** `rows` defaults to `Config.Gameplay.Knockback`, read at the call.
- **Velocity:** with `old = root.AssemblyLinearVelocity`, the new velocity is:
  - X = `old.X * rows.KeepOld + kb.X`
  - Y = `math.min(old.Y * rows.KeepOld + kb.Y, kb.Y)`
  - Z = `old.Z * rows.KeepOld + kb.Z`
- **The hold:**
  - The new X/Z are held by one `LinearVelocity` named `"KnockbackHold"`, on an `Attachment` named `"KnockbackHoldAttachment"`, both parented to `root`. There is at most one of each per root.
  - Its settings: `VelocityConstraintMode = Plane`, `PrimaryTangentAxis = Vector3.xAxis`, `SecondaryTangentAxis = Vector3.zAxis`, `RelativeTo = World`, `MaxForce = rows.MaxForce`, `PlaneVelocity = Vector2.new(x, z)`.
- **Decay:** on each `RunService.Heartbeat`, `PlaneVelocity *= rows.AirKeepPerSecond ^ dt`.
- **Removal:** the hold (both instances and its connections) is removed on the first of:
  - landing (fix 4): a Heartbeat on which the root's Humanoid has `FloorMaterial ~= Enum.Material.Air`, once a Heartbeat since the push has read `Air`, after `MinHoldSeconds`, with `root.Position.Y` at most its Y at the push plus `LANDING_RISE_STUDS` (0.5, a commented local constant in KnockbackHold). FloorMaterial goes on reading the floor through the first frames of the rise (C170, 2026-11-23: every hold ended at `MinHoldSeconds`), so a floor reading before the body was seen in the air, or high above where it was pushed from, is no landing. A body that never reads `Air` (a push along the floor) or comes down higher than it was pushed from (onto a block) holds until `MaxHoldSeconds`;
  - `MaxHoldSeconds`;
  - `Humanoid.Died`;
  - `root.Destroying`;
  - `Clear(root)`.
- **No Humanoid:** with no Humanoid under `root.Parent`, the hold lasts until `MaxHoldSeconds`.
- **A new Apply on a held root** replaces the hold: new velocity, new start time, one set of instances.

**`Clear(root)`:** removes the hold now. It is safe when there is none.

**`Held(root)`:** true while a hold exists. The harness uses it to prove removal. Root keys are weak or cleaned on removal, so nothing grows per root.

**Users:**
- CombatService, on the server, for bots only.
- Interact, on the client, for its own character only.

### 2.3 `ServerScriptService/Server/Services/StanceService.luau` (Combat owner)

```lua
function StanceService.EndSprint(player: any): ()
```

- **Behaviour:** the model is `SetDrawing`. `local state = states[player]`; if `state` and `state.Stance == "Sprint"`, then `setStance(state, "Walk")`, which writes the attribute and the speed.
- **No state:** a bot, a missing state or a non-sprinting stance is a no-op.
- **Attribute:** StanceService stays the one writer of the character attribute `Config.Stance.Attribute` (`"Stance"`).

### 2.4 `ServerScriptService/Server/Services/CombatService.luau` (Combat owner)

```lua
function CombatService.Damage(victim: Participant, amount: number, attacker: Participant?, ignoreArmor: boolean?,
	source: string?, itemId: string?, crit: boolean?): ()
function CombatService.SetAirProbe(fn: ((Participant) -> boolean)?): ()
function CombatService._Break(name: string, on: boolean): ()   -- name: "Knockback" | "Crit"
```

**`Damage`:**
- `crit` is the new seventh parameter. The real signature has six today: `(victim, amount, attacker?, ignoreArmor?, source?, itemId?)`.
- The "Damage" MatchEvents payload becomes `{ victim = victim, attacker = attacker, dealt = dealt, source = source or "other", itemId = itemId, crit = if crit == true then true else nil }`. With no crit, the table is exactly today's.
- **Credit:** an `attacker` of nil leaves `lastHits[victim]` alone (today's code, `if attacker and attacker ~= victim then`). A fall therefore never overwrites the last hitter, and `GetKiller` credits them within `KillCreditWindow` (10 s). Nothing else is needed for void or fall kill credit.

**`SetAirProbe(fn)`:**
- Stores the probe. `nil` clears it.
- FallService.Init calls `CombatService.SetAirProbe(FallService.Falling)`. CombatService never requires FallService, so there is no cycle.

**The `attack` path, in order:**
1. `local kbOn = <Knockback predicate> and not broken.Knockback`.
2. **Immunity:** `invulnerableUntil[victim] = now + (if kbOn then Config.Gameplay.HitImmunity else Config.HitInvulnerability)`.
3. **The crit:**
   - `local crit = <Crit predicate> and not broken.Crit and airProbe ~= nil and <pcall(airProbe, attacker) returned true>`.
   - The probe is about the attacker. A probe error counts as false.
   - When `crit` is true, `damage *= Config.Gameplay.Crit.Multiplier` before `Damage`. Armour still applies inside `Damage`.
4. `CombatService.Damage(victim, damage, attacker, false, "melee", itemId, if crit then true else nil)`.
5. **The push.** When `not match.Mode.NoKnockback`:
   - **kbOn:**
     - `local rows = Config.Gameplay.Knockback`.
     - `local sprinting = <the attacker character's attribute Config.Stance.Attribute == "Sprint">`, read before the hit.
     - `H = rows.Horizontal + (if sprinting then rows.SprintBonus else 0)`, and the vector is `dir * H + Vector3.new(0, rows.Vertical, 0)`.
     - Bots: `KnockbackHold.Apply(root, vector)`.
     - Players: `Participant.FireClient(knockbackRemote, victim, vector, true)`.
     - Then, if `sprinting`, call `StanceService.EndSprint(attacker)`.
   - **not kbOn:** today's code exactly: `dir * Config.KnockbackHorizontal + Vector3.new(0, Config.KnockbackVertical, 0)`, `root.AssemblyLinearVelocity = velocity` for bots and `FireClient(knockbackRemote, victim, velocity)` with one argument for players.
   - The `MatchEvents.Fire("Knockback", { victim = victim, attacker = attacker })` payload is unchanged.
6. **StanceService** is resolved lazily on the first `EndSprint` call: `script.Parent:FindFirstChild("StanceService")`, then `require`, then cache. It is never required at module scope (rule 0.3). With `Theme.Polish.Enabled` false, or with the module missing, there is no EndSprint.

**`_Break`:**
- `"Knockback"` restores today's push, immunity and no EndSprint.
- `"Crit"` makes no crit.
- The pattern is the house one (rule 0.7).

### 2.5 `ServerScriptService/Server/Services/AudioEvents.luau` (Combat owner)

**Combat_Hit:**
- Today's arguments are `(victim: Model, kind: string, armoured: boolean, attacker: Model?)`, where `attacker` is non-nil only for the client that landed the hit.
- **New:** a fifth argument `crit: true`, only when the Damage payload's `e.crit == true`.
- With no crit, fire exactly today's four arguments (branch on it; do not pass a trailing nil).
- Nothing else changes.

### 2.6 `StarterPlayer/StarterPlayerScripts/Controllers/AudioCombat.luau` (Combat owner)

- `onHit(victim: unknown, kind: unknown, armoured: unknown, attacker: unknown, crit: unknown)`.
- When `crit == true`, the Crit predicate holds and `COMBAT.CritRow ~= nil`, it plays `COMBAT.CritRow` after the hit row (and after HitArmour when armoured), with the same `options`.
- `HitCrit` is a layer and never replaces the hit row. It is not in `COMBAT.HitRows`, so AudioProbe's `hitEval` counts are unchanged.

### 2.7 `StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau` (Client owner)

**Combat_Knockback:**
- The handler reads `(velocity: unknown, hold: unknown)`.
- If `typeof(velocity) == "Vector3"` and the root exists:
  - when `hold == true` and the Knockback predicate holds, call `KnockbackHold.Apply(root, velocity)`;
  - otherwise use today's `root.AssemblyLinearVelocity = velocity`.

**`OnMining`:**

```lua
function Interact.OnMining(fn: (position: Vector3, normal: Vector3, blockId: string) -> ()): ()
```

- Registers a listener (a list, like `OnLocalAction`).
- **When it fires:** once per `RenderStepped` update while a timed break is in progress. That is the `breaking` branch of hold-to-break, `needed` neither `0` nor `math.huge`, after the progress line, and only while the Debris predicate holds.
- **Arguments:**
  - `position` is this frame's hover ray hit point on the block, in world space. Interact keeps it beside `hoverBlock` and `hoverNormal`.
  - `normal` is `hoverNormal`.
  - `blockId` is the block's `"Block"` attribute.
- Instant breaks and finished breaks are not chips. The server's Block_Changed "Break" draws those.
- FeelFx owns the pacing (`ChipSeconds`). Interact never throttles.

### 2.8 `StarterPlayer/StarterPlayerScripts/Controllers/FeelFx.luau` (NEW ModuleScript, Client owner)

```lua
function FeelFx.Init(interact: any): ()   -- idempotent
```

**Feeds:**
- `interact.OnMining`: chips, `ChipPieces` every `ChipSeconds`, at `position`, thrown along `normal`.
- `Net.Get("Block_Changed").OnClientEvent`: `(kind: string, position: Vector3, blockId: string, actor: Model?)`; `kind == "Break"` gives `BreakPieces` at `position`, the block's centre.
- `Net.Get("Combat_Hit").OnClientEvent`: the fifth argument `== true` and the Crit predicate give `CritPieces` of `CritColor` at the victim Model's root.

**Every effect** first checks the Debris predicate. Crit sparks also check the Crit predicate, so they need both (section 1, fix3).

**Parts:**
- Anchored cubes of `Size`, moved by its own Heartbeat integrator using `Speed` and `Gravity`, and gone after `Life`.
- `CanCollide`, `CanQuery` and `CanTouch` are all false, so no ray, the bridge assist or the edge guard ever meets them.
- They live in a client Folder `workspace[Config.Gameplay.Debris.FolderName]` (`"FeelFxDebris"`), never under the camera (C69).

**Pool:** at most `MaxParts` parts at once. With `UIKit.Reduced()`, every count is `math.max(1, math.floor(n * ReducedScale))`.

**Colour:** block chips use the Color, Material and Transparency of `Blocks[blockId]` (Shared.Blocks). A block id with no Shared.Blocks row draws no chips or crumbs. No part reaches FeelFx, so there is no part colour to fall back on (fix3). Crit sparks are `CritColor` in Neon.

### 2.9 `StarterPlayer/StarterPlayerScripts/ClientMain.client.luau` (Client owner)

- Requires `Config`: `require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))`.
- When the Debris predicate holds at boot, in a `task.spawn`:
  - `Controllers:WaitForChild("FeelFx", Config.Gameplay.Debris.ModuleWaitSeconds)`;
  - if it is a ModuleScript, `pcall(function() (require(module) :: any).Init(Interact) end)`;
  - `warn("[ClientMain] FeelFx failed:", err)` on failure.
- A missing module never blocks the boot.

### 2.10 `StarterPlayer/StarterPlayerScripts/Controllers/Stance.luau` (Movement owner)

**Sprint ends with the server's.**
- While the Knockback predicate holds, a change of this character's `Config.Stance.Attribute` from `"Sprint"` to `"Walk"`, while local `sprinting` is true, sets `sprinting = false`. `sendLatest` then wants Walk and sends nothing new.
- Watch the attribute with `GetAttributeChangedSignal` on each new character. Disconnect it with the character's other connections.
- This follows `StanceService.EndSprint` exactly, so `_Break("Knockback")` leaves the client as today. See section 9, decision 3, for why this replaces design.md's "on a Combat_Hit whose attacker is ours".

**Double-tap W.**
- In `onInputBegan`, before its `processed` guard (fix3). A press counts unless `hidden()`, not `alive()`, or processed while a TextBox or the TextChatService chat bar has focus (`typing()`).
  - The engine's movement binding can mark W as processed, so a processed W still counts unless the player is typing. Chat typing is still ignored.
  - Do not move the double tap back behind the `processed` guard: double-tap W would stop working (build-movement #2).
- When the Sprint predicate holds, `Config.Gameplay.Sprint.DoubleTapW` is true and `input.KeyCode == Config.Gameplay.Sprint.DoubleTapKey`:
  - a second press within `DoubleTapSeconds` of the first calls `startSprint()` and clears the first-press time;
  - otherwise the press time is recorded.
- The existing SprintKey and CrouchKey branches are unchanged.

### 2.11 `ServerScriptService/Server/Services/FallService.luau` (NEW ModuleScript, Movement owner)

```lua
function FallService.Init(): ()                          -- idempotent
function FallService.Falling(p: Participant): boolean
function FallService.Debug(p: Participant): { [string]: any }   -- read-only, for the harness's evidence
function FallService._Break(name: string, on: boolean): ()     -- name: "Fall" | "Grace"
```

**Requires:**
- `script.Parent:WaitForChild(...)` for `CombatService`, `MatchService` and `MatchEvents`;
- `script.Parent.Parent:WaitForChild("Participant")`;
- `Shared.CharacterRig` and `Shared.Config`.

None of these requires FallService.

**`Init`:**
- Calls `CombatService.SetAirProbe(FallService.Falling)`.
- Connects `MatchEvents.Connect("Spawned", fn)`. The payload is `{ match = match, participant = p }`.
- Starts one sampler every `Fall.SampleSeconds`. The sampler runs only while `Config.Gameplay.Enabled and (Fall.Enabled or Crit.Enabled)`, so it idles with both off.
- `Participant.OnRemoving` clears the per-participant state.

**Sampled set:** for each `match` in `MatchService.ListMatches()` with `match.State == "Playing"`, each `p` in `match.Players` with `match:IsAlive(p)` and a character.

**Floor:**
- Five downward `workspace:Raycast` calls from `feet + RayUpStuds` over `RayUpStuds + RayDownStuds`: one at the root's middle (its X and Z), and four `FootprintStuds` out from it along +X, -X, +Z and -Z. A body that overhangs a block's edge still finds the floor it stands on.
- **The level-ray rule:** a side ray runs only when a level `workspace:Raycast` from the middle ray's start (`feet + RayUpStuds` at the root's X/Z) out to that side ray's start meets nothing. Only the torso collides (CharacterRig.Build; the Hitbox and the root do not). It is 1.5 by 0.75 studs, so a wall face can stand as near as 0.375 studs to the middle, nearer than `FootprintStuds`. A side ray that started inside that wall block would see through it and read the block under it as a floor. The middle ray always runs.
- The highest hit Y among the rays that ran is `floorTopY`. With no hit, there is no floor.
- `RaycastParams`, the same for the level and the downward rays: `Exclude` `Participant.AllCharacters()` (refreshed each sample) and `RespectCanCollide = true`. FeelFx parts are client-only and never on the server anyway.
- Feet come from `CharacterRig.FeetY(character)`.
- Grounded when a ray hits and `feet - floorTopY <= GroundStuds`.
- The cost is at most nine rays per participant per sample: five down and four level.

**Track, per participant:**
- `airborne`, `airSince`, `peakY` (the highest feet while airborne), `lastFeetY` and `vy`.
- `vy` is measured from sample deltas: `(feet - lastFeetY) / dt`. It is not taken from `AssemblyLinearVelocity`, so a client-owned player and a server-owned bot read alike.

**Resets.** Each sets `peakY = feet` and `airSince = now`, and the fall starts over from here:
- on "Spawned", which drops the track (fix3);
- on a move of more than `TeleportStuds` between two samples;
- every sample during `SpawnGraceSeconds` from the life's first sample (fix3).
- A track, and its grace, starts at the first sample with no track for that character: after "Spawned", after a character change, or after a tick that did not sample the participant (fix3).

**`Falling(p)`:**
- True when the participant is sampled and airborne, `now - airSince >= Crit.MinAirSeconds`, `vy < -Crit.MinFallSpeed` and `peakY - feet >= Crit.MinDrop`.
- Otherwise false, including for a participant that is not tracked.
- It does not check the Crit predicate. CombatService does.

**Landing** (an airborne sample turns grounded):
- `blocks = (peakY - floorTopY) / Config.BLOCK`, where `floorTopY` is the highest hit Y among the floor rays that ran (Floor, above).
- `damage = math.max(0, math.floor(blocks - Fall.SafeBlocks + Fall.Epsilon)) * Fall.PerBlock`.
- **Applied only when all of these hold:**
  - the Fall predicate;
  - `not broken.Fall`;
  - the mode's fall row (section 6) is true;
  - `match.Data.Released ~= false` (Sky Wars before its cages open: section 6);
  - `damage > 0`.
- The call is `CombatService.Damage(p, damage, nil, true, "fall")`. That is five arguments: no attacker, armour ignored, source `"fall"`.
- Landings are dealt after the tick has read every participant, and only to a body still alive in a match still `"Playing"` (fix3: the code's order, now written down).

**Fault isolation** (fix3, review-security-r0 #2):
- Each participant's sample runs in its own `pcall(sample, match, p, now, params, landings)`. Each landing's damage runs in its own pcall too, through a helper that makes exactly the five-argument `CombatService.Damage` call above.
- A fault costs only that body's step that tick. The walk goes on to everyone after it, and the landings after it are still dealt.
- A failing participant warns at most once every `WARN_REPEAT_SECONDS` (a FallService log constant, 30 s; not a gameplay row). Its entry is cleared in `Participant.OnRemoving` with its track.
- The outer `pcall(tick, now)` in the Heartbeat handler stays, for what lies outside every participant's step (the ray filter, the match list). It warns at most once in the same period, under its own key.
- With the switch off nothing changes: Main does not require FallService, and GameplayHarness returns at Init.

**`_Break`:**
- `"Fall"`: no landing damage at all. That is the feature's control, today's build. `Falling` keeps working.
- `"Grace"`: no grace window and no teleport reset. The reset at "Spawned" itself stays, since a new life is always a new track. This is SpawnSafe's control.

**`Debug(p)`:** returns `{ tracked: boolean, airborne: boolean, airSeconds: number, peakY: number?, feetY: number?, vy: number, graceLeft: number, lastDamage: number? }`.

### 2.12 `ServerScriptService/Server/Main.server.luau` (Movement owner)

These go after the `StanceService` init block (about line 186-188) and before `BotService.Init()`:

```lua
if Config.Gameplay.Enabled and Config.Gameplay.Gravity.Enabled then
	workspace.Gravity = Config.Gameplay.Gravity.Value
end
if Config.Gameplay.Enabled and (Config.Gameplay.Fall.Enabled or Config.Gameplay.Crit.Enabled) then
	local module = Services:FindFirstChild("FallService")
	if module and module:IsA("ModuleScript") then
		local ok, err = pcall(function()
			(require(module) :: any).Init()
		end)
		if not ok then
			warn("[Main] FallService failed; no crits or fall damage:", err)
		end
	end
end
```

- The place's saved `workspace.Gravity` is 196.2, read in Studio Edit on 2026-11-23 and not changed. That is today's value and the Gravity mark's control value.
- Main writes no attribute for it.
- The boot-order comment in Main's header gains "Gravity, Fall (Gameplay)".

### 2.13 `ServerScriptService/Server/Services/ArenaDecor.luau` (Movement owner, only if C124 needs code)

- The reach at the new gravity is computed by the Movement owner.
- Decor moves through rows. Config, Theme and MetaConfig rows go through `configRequests` to the Contract owner.

### 2.14 `ServerScriptService/Server/Modes/SkyWars.luau` (Sky Wars owner)

**Chest records** (`export type Chest`) gain:
- `Color: Color3`, the part's colour, captured in `addChest`;
- `Island: boolean`, true only for chests that `Mode.Build`'s island loop adds.

**`Mode.AddChest(match, x, y, z, loot, facing?, island?)`:**
- `island: boolean?` is a new optional seventh parameter.
- Training's call passes six arguments, so its chest has `Island = false` and never gets a guarantee.

**The guarantee:**
- **Applies when** all hold:
  - the Refill predicate;
  - `match.Mode.Id == "SkyWars"`;
  - `match.Data.NoRefill ~= true`;
  - `chest.Island`.
- **Contents,** given first and in this order. Each is a weighted pick from the chest's own `Loot` rows, using the existing `pick` weights:
  1. one row whose `Items[row.Item].Kind == "Sword"`, given as that item × 1;
  2. one row whose `Items[row.Item].Kind == "Block"`, given as that item × `Guarantee.Blocks`;
  3. one row with `Armor`, applied as today's armour rule.
- Then the `LootRollsMin..LootRollsMax` rolls run exactly as today. The guarantee does not use up a roll.

**`giveLoot` becomes `give(rollLoot(match, chest))`:**

```lua
function Mode._RollLoot(match: any, index: number): { { Item: string?, Armor: string?, Amount: number } }
```

- Studio only, under `assert(Config.IsStudio, ...)`.
- Returns what chest `index` would give right now, guarantee entries first, without giving, opening or tinting.
- It is the same `rollLoot` that `OpenChest` uses, so the Refill mark tests the real roll.

**Refill:**
- **Times:** `local times = match.Data.RefillAt or Config.Modes.SkyWars.RefillAt`, in seconds after `match.StartedAt`. `match.Data.RefillAt` reaches `match.Data` only in Studio, through `MatchService.Start`'s `opts.Data`.
- **Counter:** `match.Data.RefillsDone: number`, set to `0` in `Build` only when the Refill predicate holds. A missing value counts as 0.
- **Each tick,** while the Refill predicate holds, `match.Data.NoRefill ~= true` and `match.Data.Released`:
  - for the next time `t = times[RefillsDone + 1]` with `os.clock() - match.StartedAt >= t`, do once:
    - `RefillsDone += 1`;
    - every chest: `Opened = false`, `Prompt.Enabled = true`, `Mode.TintChest(chest.Record, chest.Color)`;
    - for every bot participant `p` in `match.Players` (`Participant.IsBot(p)`), set `p.Brain.Looted = nil` and `p.Brain.LootTries = nil` (section 9, decision 5);
    - `match:Title(nil, RefillCopy.Title, RefillCopy.Subtitle, <an existing Kit colour>, RefillCopy.Seconds)`;
    - `MatchEvents.Fire("ChestsRefilled", { match = match, refill = RefillsDone, reopened = <number of chests that were Opened> })`.
  - Times are taken in order, and each fires once.
- **Scoreboard:**
  - While the Refill predicate holds, `NoRefill ~= true`, `Released`, `match.State == "Playing"` (fix3) and a time remains, add one line right after the phase line: `RefillCopy.Line .. Kit.Colored(MatchService.FormatTime(t - elapsed), Kit.Green)`.
  - Otherwise the lines are exactly today's.

**Off:** with the predicate off or `Data.NoRefill == true`, the match is today's build. There is no guarantee, no refill, no line and no `RefillsDone`.

### 2.15 `ServerStorage/VoxelTest/GameplayHarness.luau` (NEW ModuleScript, Tests owner)

```lua
function GameplayHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () }): ()
```

**Init:**
- Asserts `Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest")`.
- With `Config.Gameplay.Enabled` false, it returns and adds nothing, as FeelHarness does.
- Otherwise it calls `require(script.Parent:WaitForChild("BotHarness")).Extend({ checkIds = { "C170" }, checks = { C170 = fn }, handlers = handlers })`.

**Marks.** In this order: `KnockBot`, `KnockPlayer`, `SprintHit`, `Immunity`, `Crit`, `Fall`, `SpawnSafe`, `Gravity`, `Refill`. That is 9 marks: fix3 adds `Immunity`, the fourth.
- A mark passes only when its control ran first and FAILED, and its real path passed.
- **Immunity** (fix3, critic #3) proves C2 at run time.
  - In a Duels harness match, the player swings at an idle bot through `CombatService.Attack` until `IMMUNITY_HITS` (6) hits have landed. The first swing is at once; after each landed hit, it swings every frame from `Config.HitInvulnerability` (0.45 s) past that hit. The bot goes back to its spot, healed, after each hit.
  - It passes when all of them land and the smallest gap between two landed hits is at least `IMMUNITY_MIN_GAP` (0.47 s). With `Config.Gameplay.HitImmunity` in force, the swing made 0.45 s past a hit is refused ("invulnerable"). That refusal also sets CombatService's rate gate, so the next hit lands about 0.53-0.55 s after the last. The mark therefore proves that HitImmunity is in force and above about 0.47 s; it does not measure 0.5 s exactly.
  - Under its control (`_Break("Knockback")`, so the immunity is `HitInvulnerability` again) the swing made 0.45 s past a hit lands at once. The smallest gap is then under 0.47 s, and the control fails.
  - Its constants are UPPER_SNAKE harness values at the top of the file (rule 0.9).
- **Crit** (fix 4, fix4-crit #1). In a Duels harness match the player hits the bot down the lane twice: standing, then lifted `CRIT_LIFT_STUDS` (8) by the server's `PivotTo` and swinging on the way down. The lifted hit must crit at `Gameplay.Crit.Multiplier` times the grounded one, which must not crit.
  - Before the lift it waits out the spawn grace, as the Fall mark does: until FallService tracks the player with the grace spent (`Debug(p).tracked` and `graceLeft <= 0`), `CRIT_GRACE_DEADLINE` = `Gameplay.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK` (2 + 1 s) at the latest. Inside the grace every sample starts the fall over, so no swing there can be falling.
  - After the lift it waits `CRIT_HIT_DELAY` (0.15 s), then swings on the first frame `FallService.Falling(p)` is true, and at the latest `PLAYER_SETTLE_SECONDS + math.sqrt(2 * CRIT_LIFT_STUDS / workspace.Gravity)` after the lift (0.6 + sqrt(16 / 115), about 0.97 s at `Gravity.Value` 115). The lift is the server's move of a client-owned root, so the server can see its fall up to `PLAYER_SETTLE_SECONDS` late. Past that deadline it swings anyway, falling or not, so a fall the server never saw fails the mark as a plain hit. The fixed `CRIT_HIT_DEADLINE` (0.3 s) is gone.
  - Evidence: each hit's line adds `grace at lift=` (the grace FallService held at the lift; `untracked`; or `none` on the grounded hit) and `at swing` (FallService.Debug read with no yield before the swing: `airborne`, `air`, `vy` and `drop`, or `untracked`). The `Hit` record carries them as `lifted`, `graceLeft` and `air`.
  - Its control (`_Break("Crit")`) cannot crit, so it fails. The judge (`critJudge`) and the grounded hit are unchanged.
- **Fall** (fix3, critic #4, review-correctness-r2 #1). Each run plays three legs, each in its own matches. Every leg first needs its mode's FallDamage row true, and Duels' row must be true too (a flat floor, so no drop):
  - Bed Wars: a FALL_DROP_BLOCKS (7) drop is one "fall" hit of 20 with no attacker. Then the player's hit, and a 25-block drop whose one "fall" hit, with no attacker, comes before the bot's death. That death has cause "damage" (never "void") and is credited to the player.
  - Training (skipped without Polish, but its row is still required): the first dummy's 7-block drop at its post is the same one hit of 20.
  - Sky Wars (idle bots, after `Data.Released`): a bot's 7-block drop onto its own island top, under its removed cage, is the same one hit.
  - The run takes about 80-100 s, so it runs with `background = true`.
- **SpawnSafe** (fix3, review-publish-r2 #2) also needs `Modes.SkyWars.FallDamage` and `Training.FallDamage` true. A false row fails it instead of passing it vacuously. A false Bed Wars row already fails its control.
- **Attribute:** `ServerStorage.VoxelTest:SetAttribute("GameplayMarks", n)`, a number from 0 to 9 of marks passed (fix3: 9 marks).

**Controls:**

| Mark | Control |
|---|---|
| KnockBot, KnockPlayer, SprintHit, Immunity (fix3) | `CombatService._Break("Knockback", true)`. For Immunity it puts `HitInvulnerability` back (decision 4) |
| Crit | `CombatService._Break("Crit", true)` |
| Fall | `FallService._Break("Fall", true)`; the control counts as failed only when every leg it measured failed (fix3) |
| SpawnSafe | `FallService._Break("Grace", true)`, then a lift of `SafeBlocks + 2` blocks inside the grace window, which must deal damage |
| Gravity | `workspace.Gravity = 196.2` for the control, then back to `Config.Gameplay.Gravity.Value` |
| Refill | `match.Data.NoRefill = true` |

Every control is switched back off in a `pcall`-protected finally step.

**Commands** (through `ServerStorage.VoxelTest.HarnessCall:Invoke(name, args)`):
- `t170Mark { mark = "<Name>" }`. It runs that mark (control, then real) and returns `{ ok, mark, pass, controlFailed, evidence }`.
- `tKnockSweep { horizontal = { number }?, vertical = { number }?, sprintBonus = { number }?, trials = number? }`.
  - Studio only. It writes the server's `Config.Gameplay.Knockback.Horizontal`, `.Vertical` and `.SprintBonus` for each value.
  - It measures a KnockBot-style throw and returns `{ ok, rows = { { horizontal, vertical, sprintBonus, travel, rise } } }`.
  - It restores the three rows to their values before the call, on success and on error.
- `check C170` (BotHarness's existing `check`) passes when GameplayMarks is 9, every mark (fix3).

**Bands** are UPPER_SNAKE constants at the top of the file, from the design.md table.

### 2.16 Harness pins (Tests owner)

- **Files:**
  - `ServerStorage/VoxelTest/AudioHarness.luau`: C108Damage and its log.
  - `BotHarness.luau`: C02/C04 `MELEE_DEALT` and the damage log.
  - `TrainingHarness.luau`: `damageSince`, `dummyDrive` and `useHit`.
- **What changes:** each logs the Damage payload's `crit` and expects `Multiplier ×` the damage when `crit == true`.
- **Waits:** a harness wait derived from `Config.HitInvulnerability` (TrainingHarness `INVULNERABLE_WAIT = HitInvulnerability + 0.05`) must use `Config.Gameplay.HitImmunity` while the Knockback predicate holds. Otherwise a 0.50 s wait meets a 0.50 s immunity on the boundary.
- **MetaHarness** gets the guarded loader block for `GameplayHarness`, the same shape as FeelHarness's (`FindFirstChild`, `IsA("ModuleScript")`, `pcall`, `warn`), after the LootHarness block (about line 4878).
- **Unchanged:** C55, C56, C58, C59, and C65's item list and pass rule (fix3).
  - C65 and C67 judge their hits through the crit-aware `useHit` and `dummyDrive`, and add `crits=` to the evidence only on a crit. With no crit their behaviour and evidence are today's.
  - C56 reads the top-level rows, which stay. Its smallest-gap test passes at 0.5 ≥ 0.42.
- **Risk to watch: C59** (fix3, review-publish-r2 #6).
  - C59 measures its own client-side blow (CutsceneProbe's `C59_KNOCK`, set straight on the root), not the held push. It never passes through CombatService, Combat_Knockback or KnockbackHold.
  - Only gravity 115 reaches it. Its read windows (0.6 s, and a 0.45 s settle) cover a 0.55 s jump and a 0.23 s step-off with little margin. Its rise stays safe: 26² / (2 × 115) = 2.9 studs against `C59_MIN_RISE` 1.
  - A failing rerun points at gravity timing, not at the hold or the knockback rows.

## 3. Owner table

| Owner | Files (mirror-relative) | New? |
|---|---|---|
| contract | `ReplicatedStorage/Shared/Config.luau` | no |
| combat | `ReplicatedStorage/Shared/KnockbackHold.luau` | NEW ModuleScript |
| combat | `ServerScriptService/Server/Services/CombatService.luau` | no |
| combat | `ServerScriptService/Server/Services/StanceService.luau` | no |
| combat | `ServerScriptService/Server/Services/AudioEvents.luau` | no |
| combat | `StarterPlayer/StarterPlayerScripts/Controllers/AudioCombat.luau` | no |
| movement | `ServerScriptService/Server/Services/FallService.luau` | NEW ModuleScript |
| movement | `ServerScriptService/Server/Main.server.luau` | no |
| movement | `StarterPlayer/StarterPlayerScripts/Controllers/Stance.luau` | no |
| movement | `ServerScriptService/Server/Services/ArenaDecor.luau` (only if C124 needs a code change) | no |
| client | `StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau` | no |
| client | `StarterPlayer/StarterPlayerScripts/Controllers/FeelFx.luau` | NEW ModuleScript |
| client | `StarterPlayer/StarterPlayerScripts/ClientMain.client.luau` | no |
| skywars | `ServerScriptService/Server/Modes/SkyWars.luau` | no |
| tests | `ServerStorage/VoxelTest/GameplayHarness.luau` | NEW ModuleScript |
| tests | `ServerStorage/VoxelTest/AudioHarness.luau`, `BotHarness.luau`, `TrainingHarness.luau`, `MetaHarness.luau` | no |

- **Unowned, so unchanged:** `Modes/Training.luau`, `MatchService.luau`, `MatchEvents.luau`, `Bots/Brains/SkyWars.luau`, `AudioMix.luau`, `AudioAlternates.luau`, `Shared/Theme.luau`, `Shared/MetaConfig.luau`.
- A row needed in Theme or MetaConfig goes through `configRequests`.

## 4. Write order

Every prefix behaves like the live v757 build. This follows design.md, with ArenaDecor as step 9 and the C124 isle rebuild as step 12b (fix3). Step 12b moves backdrop decor only and writes no Source, so the gameplay is still v757's.

| Step | Write | Parent path | ClassName |
|---|---|---|---|
| 1 | Config (master switch off) | `ReplicatedStorage.Shared` | ModuleScript (exists) |
| 2a | KnockbackHold (NEW) | `ReplicatedStorage.Shared` | ModuleScript |
| 2b | FallService (NEW) | `ServerScriptService.Server.Services` | ModuleScript |
| 2c | FeelFx (NEW) | `StarterPlayer.StarterPlayerScripts.Controllers` | ModuleScript |
| 3 | GameplayHarness (NEW, Studio only) | `ServerStorage.VoxelTest` | ModuleScript |
| 4 | StanceService | `ServerScriptService.Server.Services` | ModuleScript |
| 5 | CombatService | `ServerScriptService.Server.Services` | ModuleScript |
| 6 | AudioEvents | `ServerScriptService.Server.Services` | ModuleScript |
| 7 | AudioCombat, Stance, Interact | `StarterPlayer.StarterPlayerScripts.Controllers` | ModuleScript ×3 |
| 8 | SkyWars | `ServerScriptService.Server.Modes` | ModuleScript |
| 9 | ArenaDecor (only if it changes) | `ServerScriptService.Server.Services` | ModuleScript |
| 10 | Main | `ServerScriptService.Server` | Script (`Main.server.luau`) |
| 11 | ClientMain | `StarterPlayer.StarterPlayerScripts` | LocalScript (`ClientMain.client.luau`) |
| 12 | Harness pins: AudioHarness, BotHarness, TrainingHarness, MetaHarness (the loader) | `ServerStorage.VoxelTest` | ModuleScript ×4 |
| 12b | C124 isle rebuild, world data with no Source write (fix3). In Studio Edit, with no play session and the preview attribute nil, after X1 releases `r3w1-apply` and before K18 claims it again for 13a, under the rebuild's own DevPlayLock (`r3w1-isles <digits>`). It rebuilds the three sets with the moved isles and the rows seated on them, from the placement rows and `reach.gravity` 115. The calls, rows and files are in ROOT\fix3\world\plan.md | `ServerStorage.ArenaDecor.<BedWars, SkyWars, Training>` | Models (no script; the script digest does not move) |
| 13 | LAST, in Studio by the Game Master, in two parts (below). 13a: the preview attribute on, with no Source write, for C170, tuning, the reruns and the test play. 13b: once all of them pass, one chunk writes the switch line `Config.Gameplay.Enabled = true` and clears the attribute | `ReplicatedStorage.Shared` (Config); `ReplicatedStorage` (the attribute) | ModuleScript; attribute |

**Step 12b in detail** (fix3, critic #1, review-publish-r2 #4).
- **What:** at gravity 115, C124's reach grows from 10.05 to 13.13 studs flat, and 19 Backdrop isles in Bed Wars, Sky Wars and Training come within it (build-movement.md, "C124 at gravity 115"). The rebuild moves them outward by whole cells, with the rows seated on them. The rows, the files and the steps are in ROOT\fix3\world\plan.md.
- **World data, not code:** no Config, Theme or MetaConfig row holds an isle position, and ArenaDecor.luau clones whatever the sets hold. So step 9 stays unwritten, no Source moves, and the script digest does not move: each rebuild call checks it. The repo's changed files (the three `art/world` placement files, `arena-isle-shapes.json` and `architecture-arenas.md`) are staged as copies under ROOT\fix3\repo. The Game Master copies them in and regenerates `world/91`-`97` (plan.md, "After the calls").
- **When:** before 13a. C170, the reruns and the test play in 13a run at gravity 115, and C124's Sets mark fails there until the isles move.
- **Checks:** each rebuild call proves its set reads exactly as planned and keeps a reach margin at both gravities. Then rerun C124 at 196.2 (gaps only grow, so it must still pass), and again in 13a's play window with the preview on, after K18 and P1. ArenaHarness reads `workspace.Gravity`, so only a play session at 115 tests the new reach.
- **Lock:** the rebuild claims its own `r3w1-isles <digits>` lock and refuses while any other DevPlayLock is set. So it can run only in the gap between X1 and K18, and it releases its lock before K18.
- **Rollback:** the rebuild has its own per-mode undo (ROOT\fix3\world\plan.md). Neither one-write rollback undoes it (P0 during 13a, the switch line after 13b), and neither needs to: the moved isles pass at both gravities. A full restore of the scripts to S0 leaves them moved too, which is still v757's gameplay with the decor further out.

**Step 13 in detail.** C170, FallService and gravity exist only while `Config.Gameplay.Enabled` is true when the session boots (GameplayHarness.Init, Main). The preview lets every test run before the Source says so. A publish anywhere in this window therefore ships the step-12 Source, which behaves like v757.

- **13a, preview on.** In Edit, under DevPlayLock, with no Source write:
  - run `game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", true)` and read it back as `true`;
  - then start a new play session. Config reads the attribute once, when it loads.
  - With the preview on, run C170 (`t170Mark` for each mark, then `check C170`), the `tKnockSweep` tuning, the reruns and the computer-player test play.
  - Every Studio play session in this place sees the preview while it is set, including Team Create collaborators and side sessions. Hold DevPlayLock for the whole window, and clear the attribute when the window pauses or ends.
  - The lock is held as `r3w1-apply` for the whole 13a window (fix3, review-publish-r2 #3). Every play session in it runs under that lock. The Game Master and every test-play agent (C170, `tKnockSweep`, the reruns, computer-player) are told the lock is held as `r3w1-apply`, and test-play agents never set or clear DevPlayLock. If its value ever changes, P0, S13 and X1 refuse; the fallback is the one Edit line `game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", nil)`.
- **13b, the switch.** After everything in 13a passes, one Edit chunk does both:
  - writes the switch line: `Enabled = false, -- the master switch: the wave's last write` becomes `Enabled = true, -- ...` (the integrate chain's SWITCH_OLD to SWITCH_NEW). Any Knockback rows that tuning changed go into the same Config write, and the chain's step-13 hash is then recomputed for them;
  - runs `game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", nil)`.
  - The chunk reads back the switch line and `GetAttribute("GameplayPreview") == nil`, and the script digest must equal the chain's step-13 digest.
- **Clean-up and preflight** both confirm `game:GetService("ReplicatedStorage"):GetAttribute("GameplayPreview") == nil`.
- **Rollback.**
  - During 13a, the one-write rollback is clearing the attribute (`SetAttribute("GameplayPreview", nil)`). No Source moved, so the script digest is the step-12 digest throughout.
  - After 13b, the one-write rollback is the switch line back to `false` (the chain's rollback). The attribute stays nil.
- **If the attribute is left set,** a publish is still safe, because live servers and clients never read it. It still has to be cleared, or a later Studio session would run Wave 1 over a Source that says it is off, for example after a rollback.

**Why each prefix is safe:**
- **Step 2:** nothing requires the new modules, and their module scope has no side effects.
- **Step 3:** MetaHarness does not load GameplayHarness until step 12, and with the switch off it returns at Init.
- **Step 5:** needs step 2a (KnockbackHold) and step 4 (EndSprint).
- **Step 7:** Interact needs 2a.
- **Step 10:** FallService needs `CombatService.SetAirProbe` (step 5).
- **Step 11:** FeelFx needs `Interact.OnMining` (step 7).
- **Steps 1 to 12:** none of them has an effect with the switch off.
- **Step 12b:** world data only, and every gap only grows, so C124 passes at 196.2 as well as at 115. No Source moves, so the script digest does not move (fix3).
- **Step 13a:** the Source is the step-12 Source. Only a Studio session runs Wave 1; a published place behaves like v757 with or without the attribute.

There are four new scripts (KnockbackHold, FallService, FeelFx, GameplayHarness), all ModuleScripts. The task text said "all three new ones"; GameplayHarness is the fourth.

## 5. Names, attributes and events in one place

| Name | Kind | Writer | Readers |
|---|---|---|---|
| `Combat_Knockback (velocity: Vector3, hold: true?)` | RemoteEvent, server→client (existing) | CombatService | Interact |
| `Combat_Hit (victim: Model, kind: string, armoured: boolean, attacker: Model?, crit: true?)` | RemoteEvent, server→client (existing) | AudioEvents | AudioCombat, FeelFx |
| `Block_Changed (kind: string, position: Vector3, blockId: string, actor: Model?)` | RemoteEvent, server→client (existing, unchanged) | AudioEvents | AudioBlocks, FeelFx |
| `Move_Stance (stance: string)` | RemoteEvent, client→server (existing, unchanged) | Stance | StanceService (RateLimiter, accepted set) |
| MatchEvents `"Damage"` gains `crit = true \| nil` | server bus | CombatService | AudioEvents, harnesses, AnimationCues (ignores it) |
| MatchEvents `"ChestsRefilled" { match, refill: number, reopened: number }` | server bus (NEW event) | SkyWars | GameplayHarness |
| MatchEvents `"Spawned" { match, participant }` (existing) | server bus | MatchService | FallService (new listener) |
| Character attribute `Stance` (`Config.Stance.Attribute`) | string | StanceService only | Stance.luau, CombatService (sprint bonus), every client |
| `ServerStorage.VoxelTest` attribute `GameplayMarks` | number 0..9 (fix3: 9 marks) | GameplayHarness | Game Master, `check C170` |
| `ReplicatedStorage` attribute `GameplayPreview` (`Config.Gameplay.PreviewAttribute`) | `true` or nil; Studio only | the Game Master, in Edit (step 13a sets it, 13b clears it) | Config, once at load, only when `RunService:IsStudio()` |
| `root.KnockbackHold` (LinearVelocity), `root.KnockbackHoldAttachment` (Attachment) | instances | KnockbackHold | KnockbackHold.Held, the harness |
| `workspace.FeelFxDebris` | client Folder | FeelFx | nobody (C69 counts the camera, not this) |
| `match.Data.RefillAt: { number }?`, `match.Data.NoRefill: boolean?` | match data (Studio, through `StartOptions.Data`) | GameplayHarness | SkyWars |
| `match.Data.RefillsDone: number?` | match data | SkyWars | SkyWars, GameplayHarness |
| `match.Data.Released: boolean?` (existing; nil in modes without cages) | match data | SkyWars, Training (true) | FallService (`~= false`) |

## 6. How FallService finds a participant's match and mode

1. **The match:** `local match = MatchService.GetMatch(p)`, which returns `Match?` from MatchService's `playerMatch[p]`. The sampler walks `MatchService.ListMatches()` and each `match.Players`, so it already holds the match.
2. **The state:** `match.State == "Playing"` and `match:IsAlive(p)`, which is `PlayerStates[p].Alive and .InMatch`.
3. **The mode:** `local modeId = match.Mode.Id`. The ids are `"BedWars"`, `"SkyWars"`, `"Duels"`, `"TNTRun"`, `"Spleef"`, `"MurderMystery"` and `"Training"` (= `Config.Training.ModeId`).
4. **The fall row,** with exactly this lookup:

   ```lua
   local function fallDamageOn(modeId: string): boolean
   	if modeId == Config.Training.ModeId then
   		return Config.Training.FallDamage == true
   	end
   	local row = (Config.Modes :: { [string]: any })[modeId]
   	return type(row) == "table" and row.FallDamage == true
   end
   ```

   It is true for BedWars, SkyWars, Duels and Training, and false for the rest, whose rows have no `FallDamage`.
5. **Cages:** `match.Data.Released ~= false`. Sky Wars sets `false` in Build and `true` at release. Training sets `true`. Other modes leave it nil, which counts as released.
6. **Spawn heights,** all covered by the spawn grace:
   - Bed Wars and Duels stand on cell y 0 with `Character.SpawnLift` 3.
   - Sky Wars stands on the cage floor at cell y 3. That is 3 blocks over the island, so 0 damage after release.
   - Training stands on `Arena.Spawn` (0, 0, 0).

## 7. How a participant is identified

- **The type:** `Participant.Participant = Player | Bot`, from `ServerScriptService/Server/Participant.luau`.
  - It is opaque. Use it as a table key and compare with `==`. Never read Player APIs on it directly.
  - Use the helpers: `Participant.IsPlayer(p)`, `IsBot(p)`, `Character(p): Model?`, `Root(p): BasePart?`, `Humanoid(p): Humanoid?` (alive only), `GetAttribute` / `SetAttribute` (a bot's live on `bot.Identity`), `FireClient(remote, p, ...)` (players only; a bot is counted and skipped), `FromCharacter(model)` and `FromInstance(v)` (a bot resolves through its server-set `BotId` attribute) and `AllCharacters()`.
- **Bots:** `bot.IsBot == true`, `bot.Id: number`, `bot.Character: Model?`, `bot.Brain: { [string]: any }`, and their roots are server-owned (MatchService claims them).
- **Players:** Player instances whose roots the client owns. The server sees replicated positions only, which is why FallService measures `vy` from samples.
- **Cleanup:** per-participant tables are cleared in `Participant.OnRemoving(fn)`, which fires on PlayerRemoving and on a bot's release. A new life fires "Spawned", and FallService starts a new track on it.

## 8. Schema, assets, gates

- **Schema:** no saved data changes, so the schema-guard baseline should come back UNCHANGED. Nothing in Wave 1 touches StatsService or the profile.
- **Assets:** `HitCrit` reuses `rbxassetid://9113500009` (HitSword's). No new asset id.
- **Remotes:** no new remote. One new optional trailing argument on Combat_Knockback and one on Combat_Hit, both server→client.
- **Gates:** the existing handlers keep their RateLimiter and type checks. E1, E2, E3, C1 and S0-S3 are untouched.

## 9. Decisions this contract makes beyond design.md

1. **RefillAt counts from the match start** (`match.StartedAt`), not the cage release.
   - It is the clock `CageTime`, the Duration timer and the scoreboard already use, so Sky Wars keeps one clock and no new `ReleasedAt` field.
   - The release is `StartedAt + CageTime` (5 s), so `{ 180, 330 }` are 175 s and 325 s after the cages open.
   - A time only fires once `Released` is true.
2. **Combat_Knockback carries `hold = true`** when the server wants a held push. With `_Break("Knockback")` the server sends today's single argument, so even the client side of the control is today's build. design.md had players "still get FireClient(velocity)". The flag keeps the server the one that decides.
3. **Stance.luau drops its sprint on the server's Sprint→Walk attribute change,** not on a Combat_Hit whose attacker is ours.
   - StanceService is the attribute's one writer, and today the server never turns Sprint into Walk while the client is sprinting (bow draw and death are handled first).
   - So the rule fires only for `EndSprint`, and under `_Break("Knockback")` the client behaves as today.
   - Combat_Hit also exists only under Polish, and it arrives before the knockback code runs.
4. **HitImmunity** belongs to the Knockback predicate and to `_Break("Knockback")`. design.md said "with the switch on"; this makes it one feature that a one-row write can turn off. So C1 and C2 share one row (section 1), and the Immunity mark's control is `_Break("Knockback")` (fix3).
5. **Bots do not re-loot on their own:** `Brains/SkyWars.luau` latches `brain.Looted = true` after the first loot. design.md says they "re-loot by themselves (reads Opened)". So SkyWars clears `Looted` and `LootTries` on each bot's `Brain` at each refill. Brains/SkyWars stays unowned and unchanged. With Refill off, nothing touches a brain.
6. **The guarantee applies only to `Island` chests in a SkyWars match.** Training reuses `SkyWars.AddChest` with IslandLoot and `SkyWars.OpenChest`, so a loot-table test would have changed Training.
7. **`SkyWars._RollLoot`, `FallService.Debug`, `KnockbackHold.Held` and `FallService._Break("Grace")`** were added so the C170 marks test the real paths and every mark has a control that fails. Without "Grace", SpawnSafe has no failing control. The Immunity mark was added in fix3 because no check failed at 0.45 s: C56 passes at 0.45 and at 0.5 alike (critic #3).
8. **Rows added beyond design.md**, so no builder writes a magic number:
   - `Gameplay.PreviewAttribute` (decision 10);
   - `Sprint.DoubleTapKey`;
   - `Fall.RayUpStuds`, `RayDownStuds`, `GroundStuds`, `FootprintStuds`;
   - `Debris.CritPieces`, `CritColor`, `ReducedScale`, `FolderName`, `ModuleWaitSeconds`;
   - `Modes.SkyWars.RefillCopy`;
   - `Audio.Combat.CritRow`.
9. **HitCrit and CritRow exist only when the Crit predicate held at Config load.** They are not placed beside HitSword unconditionally, which design.md's line references suggest. An unconditional row would add a button to the sound board and a load to AudioProbe on today's build.
10. **The master switch has a Studio-only preview** (review round 0, publish lens, #1).
    - design.md's step 13 could not run as written: C170, FallService and gravity exist only with the switch on at boot. So the switch would have been written into Studio before C170, the tuning, the reruns and the test play.
    - For that whole window, the place Aiden can publish would have been an untested Wave 1 build: untuned knockback, live fall damage, gravity 115 and C124's isles in reach.
    - The preview runs those tests from a ReplicatedStorage attribute that only Studio reads. The Source keeps `Enabled = false` until 13b, so every publishable state before 13b behaves like v757.
    - The switch line stays unique and unchanged, so the integrate chain's SWITCH_OLD still matches it.

## 10. Fix round 3 changes (text only)

Fix round 3 (F9) changed this text, never code. Each change is marked "fix3" where it stands.

| Where | Change | Source |
|---|---|---|
| 1 | The Crit, Debris, Refill and Knockback rows name what they share. A new "Shared rows and two strikes" list says what each one-row switch-off takes with it | critic #5 |
| 2.8 | Every effect checks Debris, and crit sparks check Crit too. Chip colour comes from the Shared.Blocks row; an id with no row draws nothing | critic #6, review-correctness-r2 #2 |
| 2.10 | Double-tap W runs before the `processed` guard and counts a processed W unless the player is typing | critic #6, review-correctness-r2 #2 |
| 2.11 | The grace counts from the life's first sample. Landings are dealt after the walk. New "Fault isolation": a pcall per sample and per landing | critic #6, review-correctness-r2 #2, review-security-r0 #2 |
| 2.14 | The "Refill in" line also needs `match.State == "Playing"` | review-correctness-r2 #2 |
| 2.15 | A ninth mark, Immunity (fourth in the order), with `_Break("Knockback")` as its control. GameplayMarks counts 0 to 9, and `check C170` wants 9 | critic #3 |
| 2.16 | The C65 "unchanged" wording and the C59 cause | review-publish-r2 #5, #6 |
| 4 | Row 12b (the C124 isle rebuild, before 13a), its detail, and its line in "Why each prefix is safe". The 13a lock sentence | critic #1, review-publish-r2 #3, #4 |
| 5, 9 | GameplayMarks 0..9. Decisions 4 and 7 name the Immunity mark | critic #3 |

## 11. Fix 4 changes (text only)

Fix 4 changed two Sources (KnockbackHold and GameplayHarness) and this text. Each text change is marked "fix 4" where it stands, except the two filed fix3 texts, which keep their own marks.

| Where | Change | Source |
|---|---|---|
| 2.2 | The landing that ends a hold: a floor reading counts only after an `Air` reading since the push, after `MinHoldSeconds`, with the root back within `LANDING_RISE_STUDS` of its height at the push | fix4-kh #1, review-fix4-publish-r0 #1, review-fix4-physics-r0 #1 |
| 2.15 | Crit waits out the spawn grace before the lift, its swing deadline is `PLAYER_SETTLE_SECONDS` plus the lift's fall time, and its evidence reads FallService at the lift and at the swing | fix4-crit #1 |
| 2.15 | The Immunity line says what the mark proves (HitImmunity in force, above about 0.47 s) | critic-fix3 #4 (review-fix3-correctness-r0 #2) |
| 2.15 | The Fall and SpawnSafe bullets and the Fall control row | critic-fix3 #5 (review-fix3-correctness-r0 #3) |
