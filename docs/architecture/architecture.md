# VOXELWARS BOTS — Architecture Document
Cycle: voxelwars v1, feature design 1 | Studio: not provided (state.json names 0024ab07-4008-44ca-a220-45f76f21806c, place "VoxelWars", placeId 102398406188704; I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect.md (Game Master writes it)
Architecture: none on disk (no architecture.md; designed, as instructed, from all 27 scripts in T-Interactive/games/voxelwars/src-mirror/, reports/v1/luau-reviewer.md, luau-reviewer-r2.md and buglist.md) | Task: TYPE C feature — server-side bots that join VoxelWars matches as REAL participants.
Task type: C-SYSTEMIC | Genre: Hypixel-style voxel minigame network (Aiden's choice, 2026-10-28). Six modes: Bed Wars, Sky Wars, Duels, TNT Run, Spleef, Murder Mystery.
Feature: Participant abstraction + server bots with per-mode brains + queue fill + Studio bot harness
Kits: T-Interactive/kits/README.md (read; only petsim exists, and it does not fit this genre)
HOOK: Six classic voxel minigames in one lobby, and a match always starts: clearly tagged [BOT]s fill any empty seat, and they play by the same server rules as you.
ORIGINALITY CHECK: RISK
Originality source: online (roblox.com/games/6872265039, Easy.gg BedWars game page; web search "roblox bedwars skywars minigame network bots fill queue")
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 272 (hard limit 3000; actual before this cycle 2)

## Overview

This feature replaces "a match participant is a `Player`" with "a match participant is a `Participant`", which is either a real `Player` or a server-owned `Bot`. Every service and mode keeps its rules. A bot does not get its own rule set. It reaches the same server functions the client remotes reach: `CombatService.Attack`, `VoxelService.Request`, `ShopService.Purchase`, `InventoryService.Select`, and a new `SkyWars.OpenChest`. So a bot's sword hit goes through the same reach, cooldown, line-of-sight, invulnerability and kill-credit checks as a player's hit.

The feature does two jobs:
- **Testing.** A Studio-only harness (`ServerStorage.VoxelTest.BotHarness`, reached through a BindableFunction) lets the Game Master run real multi-participant PvP from a solo MCP play session.
- **Live retention.** A lone player in a queue gets [BOT] opponents after 8 s (FillAfterSeconds), and every queue launch tops its seats up to FillTo whatever it waited (Q1, LaunchFill), so the first match starts within about 18 s of the join instead of never (first-play bounce is under 60 s).

What bots never do: touch DataStore, receive FireClient, count toward lifetime Wins or Kills, appear in `Players` or the player list, or use a real user's name.

**Originality (carried forward: no earlier verdict existed, so I ran the check this cycle).**

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| BedWars (Easy.gg, place 6872265039; the page names Bed Wars, SkyWars, Lucky Block, Infected, Creative, "10+ modes"; visits and concurrent players not shown on the page) | team bed defense, generators, shop, bridging; several modes in one lobby | no: our Bed Wars mode is the same loop | weak: "VoxelWars" with "Bed Wars"/"Sky Wars" mode names in a voxel style | weak: one lobby queueing into mode arenas, like theirs |

Verdict: RISK. The game's Bed Wars and Sky Wars loops plus its multi-mode lobby structure read close to Easy.gg's BedWars. That follows from Aiden's genre choice (a Hypixel-style network), not from this feature.
- I revised the hook once, around "a match always starts". On the re-check it is still RISK, because bot fill does not change the mode loops.
- This feature changes no loop, metadata or place structure, so it is safe to build either way.
- What would move the verdict is a game-level metadata and differentiation decision (title, icon, a signature mode no chart game has), owned by the Game Master and Aiden.

Content label: unchanged by this feature. Bots add no new content category. PvP violence is already pending under the open questionnaire gate (state.json waiting_on_aiden id 1). Bot names come from a fixed Config list, so there is no free text.

## Feature Scope

- **Flavour:** C-SYSTEMIC. Code, Config and two small client edits. No world-builder work: arenas and bot rigs are built at runtime.
- **Agents needed:**
  - luau-scripter, for everything.
  - luau-reviewer, which must hand-audit Combat_Attack because remote-audit is blind to Net.Get handlers (buglist #21).
  - roblox-playtester.
  - computer-player.
  - No world-builder. No ui-designer beyond one status-line format change, which the scripter makes.
- **World changes:** none at edit time. At runtime there are two new folders, `Workspace.VoxelBots` (bot characters) and `ServerStorage.VoxelBots` (bot identities plus the rig template).
- **Current actuals** (state.json verification, 2026-10-28):
  - 27 live scripts, all `--!strict`.
  - 14 Domain_Action remotes, 7 of them client to server.
  - The static Workspace holds 2 parts (Baseplate and SpawnLocation); lobby and arenas are built at runtime.
  - After this feature: 27 + 13 new = 40 live scripts.
- **CPU bound:**
  - At most 16 bots per server and 6 per match.
  - One brain loop at 5 Hz.
  - Pathfinding at most 6 computes per second server-wide. Murder Mystery uses it, and Bed Wars Collect after a MoveTo timeout (Q1-3).
  - About 3 raycasts per bot per tick.
- **Not covered solo (stays on Aiden's waiting id 3):** two real clients seeing each other's knockback and hover, a real second player evicting a queued bot, and two real players launching a queue together with their bots. The eviction and launch rules are proven by pure-function checks (C17 FILL_CASES and LAUNCH_CASES); C128's race run is the Studio stand-in for the two-player launch.

## Feature Design

### The Participant type (new: `ServerScriptService.Server.Participant`, ModuleScript, leaf)

```lua
export type Participant = Player | Bot.Bot   -- Bot from ServerScriptService.Server.Bots.Bot
```

Every service and mode treats a Participant as opaque. It may be used as a table key or compared with `==`. Every Player-API access goes through these helpers. Never index `.Character`, `.Parent` or `:GetAttribute` on a Participant directly in new or changed code.

| Function | Returns / does |
|---|---|
| `IsBot(v: any): boolean` | `type(v) == "table" and v.IsBot == true` |
| `IsPlayer(v: any): boolean` | `typeof(v) == "Instance" and v:IsA("Player")` |
| `Is(v: unknown): boolean` | IsBot or IsPlayer |
| `IsPresent(p): boolean` | a Player has `Parent == Players`; a Bot is registered, `Active` and not `Releasing` |
| `Character(p): Model?` / `Root(p): BasePart?` / `Humanoid(p): Humanoid?` | Root is `HumanoidRootPart`; Humanoid is returned only when Health > 0 for `Humanoid`, otherwise nil |
| `DisplayName(p): string` | `player.DisplayName`, or the bot's `"[BOT] <Name>"` |
| `GetAttribute(p, name): any` / `SetAttribute(p, name, value)` | Player instance, or the bot's `Identity` Configuration |
| `FireClient(remote: RemoteEvent, p, ...)` | fires only when IsPlayer and IsPresent; otherwise increments `_skippedBotFires` (exposed as `SkippedBotFires()` for the harness) |
| `FromCharacter(model: Instance?): Participant?` | `Players:GetPlayerFromCharacter(model)`, or the bot whose `Character == model` (looked up by the model's `BotId` attribute) |
| `FromInstance(v: unknown): Participant?` | Player instance that is present → it; Model → FromCharacter; anything else → nil. **Remote-input resolver for Combat_Attack.** |
| `All(): { Participant }` / `AllCharacters(): { Model }` | real players plus active bots |
| `RegisterBot(bot)` / `UnregisterBot(bot)` / `GetBot(id): Bot?` / `ActiveBots(): { Bot }` | the registry lives here, so nothing below BotService needs BotService (no require cycle) |
| `FindByRef(ref: string, match: any?): Participant?` | harness only: `"@player"` (first real player), `"@<n>"` (the n-th bot of the match, in participant order), a bot `Name` (`Bot_7`), or a player Name |
| `OnRemoving(fn: (Participant) -> ())` | connects `fn` to `Players.PlayerRemoving` AND to bot release, in registration order. Services replace their `Players.PlayerRemoving:Connect` with this. |
| `FireRemoving(bot)` | called once by `BotService.Release`; runs every OnRemoving listener in a pcall |

### The Bot class (new: `ServerScriptService.Server.Bots.Bot`, ModuleScript, leaf)

```lua
export type BotCommand = { Kind: string, Target: any?, Cell: Vector3?, Normal: Vector3?,
	Distance: number?, Direct: boolean?, Entry: string?, Team: string?, Index: number? }
type BotFields = {
	IsBot: true, Id: number,
	Name: string,            -- "Bot_<Id>": instance names
	DisplayName: string,     -- Config.Bots.NamePrefix .. Config.Bots.Names[k]  ("[BOT] Ember")
	UserId: number,          -- always 0, never a key (Studio test players use -1, -2, ...)
	Character: Model?,
	Identity: Configuration, -- ServerStorage.VoxelBots.Bot_<Id>: attribute store (Iron, Gold, Armor, TeamColor, Mode, ...)
	Active: boolean, Releasing: boolean,
	Brain: { [string]: any },      -- per-life state, cleared by LoadCharacter
	Command: BotCommand?,          -- harness override; nil = mode brain
	CommandStatus: string,         -- "none" | "running" | "done" | "failed:<reason>"
	Busy: boolean,                 -- a timed action (break) is in flight
	Rng: Random,                   -- Random.new(seed + Id); seed from Config.Bots.Seed or harness
}
export type Bot = typeof(setmetatable({} :: BotFields, Bot))
```

Methods. These mirror the Player members the existing code uses (Name, DisplayName, UserId, Character, GetAttribute, SetAttribute, LoadCharacter), so a call site someone misses still behaves correctly at runtime. That is a safety net only; the helpers above are the contract.
- `GetAttribute(name)` / `SetAttribute(name, value)` forward to `Identity`.
- `LoadCharacter()`:
  1. Destroy the previous Character.
  2. Clone `ServerStorage.VoxelBots.RigTemplate` and name it `Bot_<Id>`.
  3. Set attributes `BotId: number = Id` and `IsBot: boolean = true`.
  4. Set `Humanoid.DisplayName = DisplayName`.
  5. Color the body: torso `Identity.TeamColor`, or `Config.Bots.BodyColors.Torso` when there is no team. Head and arms use `BodyColors.Skin`, legs `BodyColors.Legs`.
  6. Parent the clone to `Workspace.VoxelBots`.
  7. Call `HumanoidRootPart:SetNetworkOwner(nil)`.
  8. Load the walk animation when `Config.Bots.WalkAnimationId ~= ""`: Animator:LoadAnimation, play while `Humanoid.Running` speed > 0.5.
  9. Clear `Brain`.
- `DestroyCharacter()`.
- No `Parent` field, so any un-migrated `player.Parent == Players` check reads a bot as absent, which fails safe.

Rig template, built at runtime only (never saved into the place), in `BotService.Init` inside `task.spawn` and a pcall:
- `Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)`: a default blocky R15 with no clothing or accessories, which keeps the voxel look.
- Destroy every LuaSourceContainer inside it.
- Store it as `ServerStorage.VoxelBots.RigTemplate`.
- I chose R15 deliberately: TNTRun's feet math (`HipHeight`) and InventoryService's `RightHand` weld match R15 players.
- If the build fails, BotService sets `TemplateReady = false`, fill stays off and the harness `ping` reports it.

### Bot runtime (new: `ServerScriptService.Server.Services.BotService`, ModuleScript)

**Purpose:** bot lifecycle, the fill policy, and the brain loop.

**Key functions:**
- `Init()`:
  - Creates `Workspace.VoxelBots` and `ServerStorage.VoxelBots` (Folders).
  - Builds the rig template.
  - Starts the brain loop.
- `Acquire(count: number, modeId: string): { Bot }`:
  - Creates up to `count` bots without exceeding `Config.Bots.MaxBotsPerServer - ActiveCount()`.
  - Names are unique among active bots: the first free name in `Config.Bots.Names`, then the name plus 2, 3, ...
  - Creates the Identity Configuration and registers each bot.
  - Returns an empty list when `TemplateReady` is false or `Config.Bots.Enabled` is false.
- `Release(bot)` (idempotent):
  1. Set `Releasing = true`.
  2. If the bot is still in a match, call `MatchService.LeaveMatch(bot, true)`.
  3. Call `Participant.FireRemoving(bot)`.
  4. Call `DestroyCharacter`, then `Identity:Destroy()`.
  5. Unregister, and set `Active = false`.
- `ActiveCount(): number`.
- `FillCount(mode, realCount: number, waited: number, current: number): number`. A pure function apart from reading `ActiveCount()`. The rule, in order:
  1. Fill is off (`FillEnabled` false, or Studio without `FillInStudio` and no override) → 0, unless Studio `StudioQueueBots > 0`, which gives `min(StudioQueueBots, MaxPlayers - real)`.
  2. `realCount == 0` → 0. Live queues never start bot-only matches.
  3. `want = 0` when `waited < FillAfterSeconds`; otherwise `want = clamp(FillTo[mode.Id] - realCount, 0, MaxBotsPerMatch)`.
  4. `want = max(want, current)`, so bots already promised stay.
  5. `want = min(want, mode.MaxPlayers - realCount)`. **This is eviction: a real joiner takes a bot's seat.**
  6. `want = min(want, MaxBotsPerServer - ActiveCount())`, and the result is never below 0.
- `LaunchFill(mode, realCount: number, current: number): number` (Q1). Returns `FillCount(mode, realCount, math.huge, current)`: the seats a queue gets at launch, whatever it waited. Every FillCount rule still applies (realCount 0, fill off, MaxBotsPerMatch, `max(want, current)`, the MaxPlayers eviction, the server cap), and the harness overrides reach it through FillCount. It exists because the countdown can end before FillAfterSeconds: two real players start the 10 s countdown at once, and before Q1 the launch read `q.Bots = 0` and started without bots.
- `MinPlayersFor(mode): number`. Returns `mode.MinPlayers` when the harness override `realMinimums` is set; otherwise `Config.MinPlayersFor(mode.MinPlayers)`.
- `SetCommand(bot, cmd: BotCommand?)` / `SetOverrides(o)`. Harness only. The overrides are `{ fillEnabled, fillAfter, realMinimums, seed, aimSpread, activeCountStub }` (`activeCountStub` for fillPolicy only), kept in a module table. Config is never mutated.
- **Brain loop:** `while true do task.wait(Config.Bots.TickInterval)`, then for each active bot:
  1. Skip it if it has no match, the match is not `"Playing"`, it is not alive, or `Busy` is true.
  2. Re-assert server ownership: `if root:GetNetworkOwner() ~= nil then root:SetNetworkOwner(nil) end`.
  3. Under pcall, run `Commands.Tick(bot, match, ctx)` when `bot.Command` is set; otherwise `BRAINS[match.Mode.Id].Tick(bot, match, ctx)`.
  4. On error, warn `"[Bots] brain error <mode> <err>"` and set `bot.Command = nil`.

  `ctx = { dt, now, rng = bot.Rng, aimSpread = overrides.aimSpread or Config.Bots.AimSpreadDegrees }`. Brains must not yield; anything that yields (path compute, timed break) runs in `task.spawn` with `Busy` or `Brain.PathPending` set.
- `BRAINS` is a content table: `{ BedWars = Brains.BedWars, SkyWars = Brains.SkyWars, Duels = Brains.Common, TNTRun = Brains.TNTRun, Spleef = Brains.Spleef, MurderMystery = Brains.MurderMystery }`. A new mode is a new row.

**Depends on:** Participant, Bot, MatchService, CharacterService, InventoryService, Bots.Commands, Bots.Brains.*, Config.
**Interacts with:** QueueService (FillCount while a queue waits, LaunchFill at its launch, Acquire, MinPlayersFor), Main (Release through the MatchService hook), and the harness (C17 calls FillCount and LaunchFill).

### Movement and helpers (new: `ServerScriptService.Server.Bots.BotNav`, ModuleScript)

- `MoveTo(bot, worldPos: Vector3)`:
  - Calls `Humanoid:MoveTo`. A new goal (more than 1 stud from the last) restarts the timeout clock (`MoveStarted`), clears `Brain.Stuck` and drops any sidestep.
  - Stuck detection (Q1-3, `unstick`) judges how far the root really went, not its velocity. Farther than `ArriveDistance` from the goal and under `StuckMoveStuds` across the ground in `StuckSeconds` → `Humanoid.Jump = true`.
    - Why not velocity: a Bed Wars bot pressed against its own bed read 3.07-3.22 studs/s of `AssemblyLinearVelocity` while it did not move (C10 seed 7), so the old rule (`StuckSpeed` 1.5, removed) never fired.
    - The window restarts after a gap in MoveTo calls longer than `StuckSeconds` (the brain paused or did something else), on arriving within `ArriveDistance`, and on `Stop`. Getting more than `StuckMoveStuds` from the window's start opens a new window and resets the jump count.
    - After `StuckJumps` jumps that did not free it, it sidesteps instead: `StuckSidestepCells` whole blocks along the grid axis most square to its way, to the StandPos of the last one, for `StuckSidestepSeconds`. Then it heads for the goal again, and the next stuck starts with a jump.
    - It sidesteps only when it stands on a voxel and every cell the step crosses is standable: a voxel with ceil(`PathAgentHeight` / BLOCK) = 2 free cells above it. It tries the side it stepped to last first, then the other. With no standable side (a one-block bridge, an island edge, a hole on the way, the hub, which has no voxels, or in the air) it jumps again, so a bot never steps over air.
    - Its state is per life, in `bot.Brain`: `StuckFrom`, `StuckSince`, `StuckJumps`, `MoveCalledAt`, `SidestepTo`, `SidestepUntil`, `SidestepSide`. No yield, no raycast.
  - After `MoveTimeoutSeconds` it sets `Brain.Stuck = true` so the brain picks a new goal. The clock runs from the goal's start, so jumps and sidesteps count against it.
- `Stop(bot)`: acts once (repeated calls do nothing, so knockback is never undone). Clears the goal, the stuck window and any sidestep, then `Humanoid:MoveTo(root.Position)`.
- `FeetCell(bot): Vector3?`: the global cell under the feet. It uses `root.Position.Y - root.Size.Y/2 - humanoid.HipHeight - 0.4`, the same as TNTRun.
- `StandPos(cell): Vector3`: `Grid.Center(cell) + (0, B/2 + 2.6, 0)`, the same as Match.StandOn.
- `LineCells(fromCell, toCell): { Vector3 }`: an axis-stepped Bresenham line on X/Z at a fixed Y. Every step changes exactly one of X or Z by 1, so each placement is a face-adjacent bridge block.
- `GroundGap(line): number?`: the index of the first cell with no block (`VoxelService.Get`), or nil.
- `BridgeStep(bot, match, nextCell): "walked" | "placed" | "noblocks" | "blocked" | "wait"`:
  - If `nextCell` has a block, MoveTo onto it.
  - Otherwise:
    1. Hold a block item: `InventoryService.SelectKind(bot, "Block")`, or return `noblocks`.
    2. Stand centred on the current floor cell (within `BridgeCenterTolerance` studs). If not centred, return `wait`.
    3. Call `VoxelService.Request(bot, "Place", Grid.Key(floorCell), nextCell - floorCell)`, at most once per `PlaceInterval`.
  - The server derives the target cell from the clicked key and the snapped normal, exactly as for a client.
  - While bridging, WalkSpeed is `BridgeWalkSpeed`.
- `BreakTimed(bot, cell)`:
  1. `Request(bot, "BreakStart", key)`.
  2. Set `Busy = true`.
  3. `task.delay(Items.BreakTime(block, held) + BreakSlackSeconds)`, then `Request(bot, "Break", key)`.
  4. Set `Busy = false`.
  - When BreakTime is 0, it goes straight to Break.
- `PathTo(bot, worldPos)`:
  - PathfindingService with `{ AgentRadius = PathAgentRadius, AgentHeight = PathAgentHeight, AgentCanJump = true }`.
  - `ComputeAsync` runs in `task.spawn` behind a server-wide token bucket of `PathComputesPerSecond`.
  - Waypoints are followed across ticks.
  - It recomputes when the goal moved more than `PathRepathDistance` or after `PathRecomputeSeconds`.
  - It falls back to MoveTo when no tokens are left.
- `CanSee(bot, target): boolean`: a head-to-head raycast with Include = `{ match.Arena.BlockFolder }`, the same filter as CombatService.hasClearSwing, within `SightRange`.
- `HeldItemOf(p): string?`: reads the `Item` attribute of the `HeldItem` part on `Participant.Character(p)`. That part is a world part every client can see too, so bots get no hidden information.

### Commands (new: `ServerScriptService.Server.Bots.Commands`, ModuleScript)

`Tick(bot, match, ctx)` runs `bot.Command` and sets `CommandStatus`.

| Kind | Behaviour | Done when |
|---|---|---|
| `Idle` | stop; no actions (still holds slot 1) | never (stays running) |
| `Auto` | clears Command → mode brain | at once |
| `Approach` {Target, Distance} | MoveTo the target root, stop within Distance (default `AttackRange`) | within distance |
| `Attack` {Target} | Common.Fight against the target only (select best weapon, chase, `CombatService.Attack` every `SwingInterval`) | the target is not alive in the match |
| `WalkTo` {Cell} | MoveTo StandPos(match:Cell(cell)) | within 2 studs |
| `Bridge` {Cell} | BridgeStep along LineCells toward the arena-local cell | standing on it; `failed:noblocks` |
| `Place` {Cell, Normal} | one `VoxelService.Request(bot, "Place", key(local cell), Normal)` | after one call; the status carries the reason |
| `BreakBed` {Team, Direct} | Direct=true: from where it stands, one BreakTimed on the nearest bed cell of Team (expected `failed:los` behind a shell). Direct=false: if no bed face is visible (VoxelService's own canSee rule, re-run through Request results), BreakTimed the nearest placed block between head and bed, then the bed. | `BedAlive` false, or a failure |
| `Buy` {Entry} | walk to the nearest kiosk (`match.Data.Kiosks`), `ShopService.Purchase(bot, Entry)` | after the call |
| `OpenChest` {Index?} | walk to the chest (nearest unopened when Index is nil), `match.Mode.OpenChest(match, bot, index)` | after the call |
| `Shoot` {Target} | select Gun, `CombatService.Shoot(bot, dir)` toward the target head with ctx.aimSpread | after one accepted shot |
| `Eat` | `CombatService.UseItem(bot)` | after the call |

### Brains (new: `ServerScriptService.Server.Bots.Brains.<Name>`, one ModuleScript each; each exports `Tick(bot, match, ctx)`)

- **Common** (Duels uses it as its brain):
  - `EquipBestWeapon` selects the slot with the highest `Items[id].Damage` of Kind Sword or Tool.
  - `MaybeEat` calls UseItem when health is below `EatBelowHealth`, at most once per `EatCooldown`.
  - `NearestEnemy(bot, match)`: alive participants that `match.Mode.CanDamage` allows (or that are on a different team).
  - `Fight(bot, match, target)`:
    - MoveTo the target.
    - Within `AttackRange`, after `ReactionSeconds` from first sight and every `SwingInterval`, call `CombatService.Attack(bot, target)`.
  - Tick = MaybeEat, then Fight the nearest enemy.
- **BedWars.** Phases live in `Brain.Phase`:
  1. `Collect`: stand on the team's own Iron generator, the nearest `match.Data.Generators` entry with Resource "Iron" to `team.Data.Spawn`, until `Iron >= WoolIronCost * WoolPurchases` (12).
     - It walks there with `BotNav.MoveTo` and stops within `GENERATOR_REACH` (`Modes.BedWars.GeneratorPickupRadius * 0.5` = 2.25 studs).
     - When MoveTo flags `Brain.Stuck` (after `MoveTimeoutSeconds`), Collect clears the flag, sets `Brain.CollectByPath` and walks the rest by `BotNav.PathTo`. Within `GENERATOR_REACH` it clears `CollectByPath` (Q1-3).
  2. `Buy`: walk to the nearest kiosk; `ShopService.Purchase(bot, WoolEntryId)` until wool count reaches `WoolTarget` or the purchase fails.
  3. `Bridge`: target = the nearest enemy team whose `Data.BedAlive` is true, at its bed cell (VoxelService.ForEachInArena: Type "Bed" and Team).
     - Walk the axis line spawn → arena centre → enemy island at y = 0.
     - Use BridgeStep wherever `GroundGap` finds air.
     - Out of blocks: go back to Collect.
  4. `Raid`: BreakBed (Direct=false) on that team.
  5. `Hunt`: Fight the nearest enemy, bridging along LineCells when there is no ground.

  The Defend override applies in any phase: an enemy within `DefendRadius` of the bot or its own bed → Fight. A respawn restarts at Collect, because the inventory was cleared.
- **SkyWars:**
  1. Before `match.Data.Released`, idle.
  2. `Loot`: OpenChest on the nearest unopened chest within `IslandChestRadius` cells; EquipBestWeapon.
  3. If the bot has at least `BridgeMinBlocks` blocks, Bridge toward the centre island (local 0, 0, 0) and then Hunt (as in Bed Wars).
  4. Otherwise `Defend`: Fight any enemy within `DefendRadius`.
- **TNTRun:**
  - Always moving.
  - Every `RepickSeconds`, or on arrival, or when stuck, pick a random cell on its current layer within `WaypointRadiusCells` that has a block, is not a Barrier and is not in `match.Data.Pending`. MoveTo it.
  - Never stands still. Falling is real physics.
- **Spleef:**
  - Target = the nearest alive opponent.
  - If the target is on the same layer: move to within `ChaseDistance`, then every `1/BreaksPerSecond` s call `VoxelService.Request(bot, "Break", key(cell under target feet))`. Snow plus DiamondShovel gives BreakTime 0, so the break is instant.
  - If the target is on a lower layer: break the cell under the bot's own feet to drop down.
  - The bot only steps onto cells that still have a block.
- **MurderMystery.** The role is read from `match:GetState(bot).Data.Role`.
  - **Murderer:**
    - Before the knife: wander between random `match.Data.FloorCells` (PathTo).
    - Once it holds a Knife: Fight the nearest non-murderer (PathTo through the doorways).
  - **Detective, or an innocent holding a Gun:**
    - If any participant's `HeldItemOf == "Knife"` is visible (CanSee), then after `ReactionSeconds` call `CombatService.Shoot` toward that participant's head (ctx.aimSpread).
    - Otherwise wander.
  - **Innocent:**
    - Flee: move directly away from a visible knife holder within `FleeRadius`.
    - Otherwise PathTo the nearest `GoldPickup` part in `match.Arena.PropFolder` within `GoldSearchRadius`.

### Event bus (new: `ServerScriptService.Server.Services.MatchEvents`, ModuleScript)

- `Connect(name: string, fn: ({ [string]: any }) -> ()): () -> ()` returns a disconnect function.
- `Fire(name, payload)` returns at once when there are no listeners, and runs each listener in a pcall.
- `HasListeners(name)`.
- Live code fires the events; only the harness listens, so a live server pays one table lookup.

| Event | Payload | Fired in |
|---|---|---|
| `MatchStarted` | match | MatchService.Start (after State = "Playing") |
| `MatchEnded` | match, winners, headline, winCounted: { [Participant]: boolean } | Match.End |
| `Damage` | victim, attacker?, dealt, source ("melee" / "shot" / "other"), itemId? | CombatService.Damage |
| `Death` | match, victim, killer?, cause ("void" / "damage") | MatchService.HandleDeath |
| `Action` | actor, action ("Attack" / "Shoot" / "UseItem" / "Place" / "BreakStart" / "Break" / "Buy" / "Select"), target?, key?, entryId?, result ("ok" or a reason) | CombatService.Attack/Shoot/UseItem, VoxelService.Request, ShopService.Purchase. Fired for players AND bots, so the remote path shows up too. |
| `ChestOpened` | match, actor, index | SkyWars.OpenChest |
| `GoldCollected` | match, actor, total | MurderMystery gold pickup |
| `BedDestroyed` | match, team, breaker? | BedWars destroyBed |

Rejection reasons (fixed strings, returned to server callers, never sent to clients):
- **VoxelService.Request:** `rate`, `state`, `noblock`, `unbreakable`, `reach`, `los`, `rule`, `time`, `bounds`, `occupied`, `noitem`, `nobuild`, `exists`.
- **CombatService.Attack:** `rate`, `state`, `rule`, `reach`, `los`, `invulnerable`, `nodamage`.
- **CombatService.Shoot:** `state`, `noitem`, `cooldown`, `aim`, `miss`.
- **ShopService.Purchase:** `rate`, `state`, `noentry`, `range`, `rule`, `funds`, `full`.
- **SkyWars.OpenChest:** `state`, `locked`, `opened`, `range`, `noentry`.

### Studio harness (new: `ServerStorage.VoxelTest.BotHarness`, ModuleScript, Studio-only)

**Why a BindableFunction.** A `require()` from `execute_luau` runs in the MCP's own VM, with its own module cache (luau-notes, KNOWN GOTCHAS: the Edit VM caches modules separately). It would get a fresh MatchService with no matches in it. So:
- `Main` requires the harness only when `RunService:IsStudio()` is true.
- `BotHarness.Init(deps)` creates `ServerStorage.VoxelTest.HarnessCall` (BindableFunction).
- Its `OnInvoke(command: string, args: table?)` runs inside the game VM and returns a JSON string (`HttpService:JSONEncode`).
- Every function errors unless IsStudio is true.
- Clients cannot reach ServerStorage.

Call form, `execute_luau` with `datamodel_type: "Server"` during a play session:

```lua
return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("start", { mode = "Duels", bots = 1, brains = "idle" })
```

| Command | Args | Returns / does |
|---|---|---|
| `ping` | none | `{ ok, templateReady, activeBots, players, version = 1 }` |
| `start` | `mode`, `bots` (0..6), `brains` ("auto" default, or "idle"), `roles` (MM only: `{ Murderer = "@1", Detective = "@2" }`), `aimSpread`, `seed`, `player` (default true) | 1. Takes the first real player out of any queue (`QueueService.Leave`) or match (`LeaveMatch`), then waits up to 3 s for the lobby. 2. Snapshots leaderstats Wins and Kills. 3. Acquires bots. 4. `task.spawn(MatchService.Start, mode, list, { Source = "harness", Data = { ForcedRoles = ... } })`. 5. Waits until the match is `"Playing"` (at most `Harness.StartWaitSeconds`). Returns `{ ok, matchId, participants = [{ ref, name, display, isBot, team, role }], hints }`. |
| `script` | `bot` (ref), `cmd` (Command Kind), `target` (ref), `distance`, `cell` {x, y, z}, `normal` {x, y, z}, `direct`, `entry`, `team` (ref of a team member), `index` | `BotService.SetCommand`; returns `{ ok, status }` |
| `place` | `ref`, plus `hint` (a key of `hints`) or `pos` {x, y, z} | Pivots the BOT to the position (setup only). Refuses a real player: players move through `character_navigation`. |
| `shell` | `team` (ref of a team member), `block` (default "Wool") | Places `Placed = true` team-coloured blocks with `match:SetBlock` in every empty cell of the bed's bounding box expanded by 1 on X/Z at y = 1, plus the same footprint at y = 2. Returns `{ ok, cells }`. |
| `kill` | `ref` | sets that Humanoid's Health to 0 (setup only) |
| `report` | `matchId?` (default: last harness match) | `{ match: { id, mode, state, source, winners, headline, winCounted, bots }, participants: [{ ref, display, isBot, team, role, alive, eliminated, kills, finalKills, deaths, health, gold, attrs = { Iron, Gold, Armor }, inventory, commandStatus, pos }], teams: [{ name, bedAlive }], damage (last 50), deaths, actions (last 50), chests, gold, beds }` |
| `check` | `id` ("C01".."C19", "C128" and "C129"), `matchId?` | Evaluates that check against the recorded log (table under PLAY-TEST WALKTHROUGH). Sets attribute `Check_<id>: boolean` on `ServerStorage.VoxelTest`, recomputes `ChecksPassed: number` and `ChecksFailed: number`. Returns `{ id, pass, evidence }`. |
| `setFill` | `enabled`, `fillAfter`, `realMinimums`, or `reset = true` | BotService.SetOverrides |
| `fillPolicy` | none | Runs C17's two tables. FILL_CASES (9 rows) go through `BotService.FillCount`, each under `{ fillEnabled = true, activeCountStub = active or 0 }`. LAUNCH_CASES (10 rows) go through `BotService.LaunchFill`, each under `{ fillEnabled = true, fillAfter = <row's>, activeCountStub = active or 0 }`, or `{ fillEnabled = false }` for the fill-off row. The saved overrides are restored afterwards. Returns `{ passed, failed, cases, launchPassed, launchFailed, launch }`. |
| `t128Queue` | `case` ("default" or "race"), `hubBots` (optional number) | One real queue launch for C128 (Q1). 1. Takes the first real player out of any queue or match and waits up to `Harness.LobbyWaitSeconds` (3) for the hub. 2. With `hubBots = n`, holds n hub bots for the run (`SetHubBotsOverride`); that run is stored as `<case>+hub<n>` and C128 does not judge it. 3. Saves the overrides and sets the case's: default `{}` (Studio's own Config), race `{ fillEnabled = true, fillAfter = 15 }` (live v53's fill, longer than the 10 s countdown). 4. Clears its Bed Wars snapshot record, then calls `QueueService.Join(player, "BedWars")` on the server (the call Queue_Request "Join" makes; the row names it as `transport`). 5. Waits up to QueueCountdown + `Harness.StartWaitSeconds` (25 s) for that queue's MatchStarted. 6. Records `source`, `botCount`, `realCount`, `inMatch`, `queueBotsMax` (the highest Bed Wars `Bots` any LobbySnapshot showed during the wait), `launchedAfter`, `activeBefore` and `hubBots`. 7. Closes the match, releases its bots, leaves the queue, restores the overrides and the hub count. The run and its clean-up each run inside a pcall: a launch that missed the wait is closed once it has finished starting (`strayClosed`, `strayState`; only a queue Bed Wars holding the player), and a throw sets `row.error`, which fails C128. Returns `{ ok, row, error }`. |
| `t129Rule` | none | C129's rule cases (Q1-3), with no match and no world. 1. Clones a pair of stand-in rigs per case (`BotService.CloneRig`: root anchored, nothing collides, never parented to Workspace) at Y 1000, where no voxel record is, so the live rule can only jump. 2. For 3 s, every `TickInterval`, sets both roots' position and velocity from the case, then calls live `BotNav.MoveTo` on one and the harness's copy of the old velocity rule (`t129LegacyStep`, StuckSpeed 1.5) on the other, and records when each sets `Humanoid.Jump`. 3. The cases (velocity read, real motion → the first live jump): pressed (3.1, still → within 1.0 s), stalled (1.1, still → within 1.0 s), walking (14, 14 studs/s → none), bridging (8, 8 studs/s → none), arrived (0, still, 1.5 studs from the goal → none), resumed (0, still, no MoveTo call from 0.4 to 1.4 s → between 1.9 and 2.4 s), stopped (0, still, `BotNav.Stop` at 0.4 s → between 0.9 and 1.4 s). 4. `controlHeld` is true when the copied rule did not jump on pressed while the read-back velocity was at least 1.5. 5. Destroys every stand-in, even after an error. Returns `{ ok, rules = { seq, cases = { [name] = { expect, liveJumps, legacyJumps, sidestep, readBack, pass } }, pass, controlHeld, error }, error }`. |
| `t129Stuck` | `rule` ("live" default, or "velocity"), `fixture` ("pressed" default, "spawn" or "wall"), `seed` (default 7), `gap` (default 0.32), `lateral` (default 0) | One C129 walk (Q1-3). 1. `start` {mode "BedWars", bots 1, brains "idle", seed}: the player and one idle bot. 2. Finds the bot's home Iron generator and its bed cell nearest its spawn, as Brains.BedWars picks them. 3. Places the bot with PivotTo, facing the generator. pressed = centred on that bed cell's line, `gap` studs short of its near face and `lateral` studs across (where Bot_18 stood on C10 seed 7). spawn = at its team spawn. wall = pressed, with Wool set on the bed cell's local layers 2 and 3 (9 studs with the bed, too tall to jump, so only a sidestep gets round). Waits 0.5 s to settle. 4. live: `SetCommand(bot, nil)` hands the bot to its Bed Wars brain (Collect walks it through BotNav.MoveTo). velocity, the copied old rule: the bot stays Idle and the harness walks it with `humanoid:MoveTo` every `TickInterval` under that rule. C129's judged control is velocity on wall; velocity on pressed after it is unjudged data, because PivotTo plus MoveTo does not recreate C10 seed 7's phantom velocity (step 15c). Each row keeps its `seed`, `gap` and `lateral`, and C129 counts the control and its live walks only at the defaults (seed 7, gap 0.32, lateral 0; `t129AtDefaults`). Other values are for probes, never for a counted walk. 5. Samples the root every Heartbeat for the fixture's bound (pressed 6 s, spawn 6 s, wall 12 s). It reaches when the root is past the bed and within GENERATOR_REACH (2.25 studs) of the generator. 6. Records `reached`, `reachedAfter`, `passedBed`, `bedOnWay`, `stalledFrames`, `stalledSpeed` (the velocity range read on frames where the root did not move), `jumps`, `sidesteps`, `longestStill`, `genDistance`, `phase`, `alive` and `transport`. 7. Closes the match and releases the bot. The walk and its clean-up each run inside a pcall; a throw sets `row.error`, which fails C129. Every row is kept for C129 until the play session ends (`reset` does not clear them). Returns `{ ok, row, error }`; a bad `rule` or `fixture` returns `{ ok = false, error }`. |
| `stop` | `matchId?` | `MatchService.Close(match)`. 1. A `matchId` that names a match: that match. 2. Otherwise the last harness match. 3. Q1-4: with no `matchId`, when there is no last harness match or it is already closed, the current match of the server's one player, only when exactly one player is in the server (C01's one player). So step 14's `H("stop", {})` closes C16's queue Duels, and step 14 is the guard's play proof. With no player, more than one, or a player in no match, it takes no player's match. It then returns `{ ok = false, error = "no match" }`, so a refusal never reads as a close (luau-reviewer-q1-3-c129.md #2) (Q1-3 review round 2, #2, resolved 2026-11-10). Returns `{ ok, matchId }`, or `{ ok = false, error = "no match" }`. |
| `reset` | none | closes every harness match, releases every bot, clears overrides and logs |

Hints that `start` returns:
- **SkyWars:**
  - `playerEdge`: the world StandPos of the cell 2 cells out from the player's island centre, along the outward radial (still on the island, radius 3).
  - `botBehind`: the StandPos 2 cells inward from `playerEdge`.
- **BedWars:**
  - `playerBedCells`: local cells.
  - `besideShell`: the StandPos 3 cells from the bed toward the island centre, outside the shell.
- **MurderMystery:** the roles.

The harness keeps its log by subscribing to MatchEvents. Every harness entry is capped at `Config.Bots.Harness.LogLimit`.

## Script Modifications

All existing paths are under `ServerScriptService.Server` unless stated. "Type-only" means changing `Player` annotations to `Participant` (`local Participant = require(Server.Participant)`, `type Participant = Participant.Participant`).

**Main (Script) — Main.server.luau**
- CURRENTLY: requires 9 services and wires hooks. CharacterService's OnDied sends a lobby death back to the lobby.
- CHANGE:
  1. Require `Participant`, `Services.BotService` and `Services.MatchEvents`.
  2. Pass `ReleaseBot = BotService.Release` into `MatchService.Init`.
  3. OnDied(p): `if Participant.IsBot(p) then if not MatchService.HandleDeath(p) then BotService.Release(p) end return end`, then the current lobby code.
  4. Call `BotService.Init()` after `CharacterService.Init` and before `QueueService.Init`.
  5. Last: `if Config.IsStudio then local vt = ServerStorage:FindFirstChild("VoxelTest"); local h = vt and vt:FindFirstChild("BotHarness"); if h and h:IsA("ModuleScript") then require(h).Init({ Modes = modes }) end end`.
- READS: Config.IsStudio.
- EDGE CASES: if the harness is missing in Studio, nothing happens (no error). Live never requires it.
- INTERACTION: boot order now ends Stats, Inventory, Voxel, Combat, Shop, Match, Character, Bot, Queue, Lobby, Harness.

**MatchService — Services/MatchService.luau**
- CURRENTLY: matches keyed by Player everywhere; Title tells one target from a list with `typeof(target) == "Instance"`; End credits Wins to every non-Quit winner; LeaveMatch sends to the lobby.
- CHANGE:
  1. Types: `Players`, `Winners` and `Team.Members` become `{ Participant }`; `PlayerStates` becomes `{ [Participant]: PlayerState }`; `playerMatch` is keyed by Participant. New MatchFields: `Source: string`, `StartRealCount: number`, `BotCount: number`, `StartParticipants: { Participant }`.
  2. `Title`: `elseif Participant.Is(target) then list = { target }`, and send with `Participant.FireClient(titleRemote, p, ...)` for players that are `InMatch`. `Notice` uses the same FireClient. The scoreboard loop sends only to players.
  3. `SpawnPlayer`: `label.Text = Participant.DisplayName(p)`.
  4. `AssignTeams` and `Start` use `Participant.SetAttribute` for `TeamColor` and `Mode`.
  5. `AddKill(self, killer, final, victim: Participant?)`: the match-local ps counters always increment; `MatchService.OnStat(killer, "Kills", 1)` runs only when `Participant.IsPlayer(killer) and (victim == nil or Participant.IsPlayer(victim) or Config.Bots.KillsOnBotsCount)`.
  6. `End`: a winner gets `OnStat(p, "Wins", 1)` only when IsPlayer, not Quit, and `realOpponents >= Config.Bots.MinRealOpponentsForWin`. `realOpponents` = the IsPlayer members of `StartParticipants` that are not in the winner set. Record `winCounted[p]`. Fire `MatchEvents.Fire("MatchEnded", ...)`.
  7. `Start(mode, participants, opts: { Source: string?, Data: { [string]: any }? }?)`:
     - Merge `opts.Data` into `match.Data` before Build, only when `Config.IsStudio`.
     - Set `Source = opts.Source or "queue"`, the counts, and `StartParticipants`.
     - When `BotCount > 0`, call `match:Notice(string.format("%d [BOT] players joined this match. Kills on bots and wins with no real opponent are not saved.", n))`.
     - Fire `MatchStarted`.
     - Return the match, or nil when the build fails.
  8. `LeaveMatch`:
     - Attributes go through Participant.
     - The lobby branch becomes: `if Participant.IsBot(p) then task.spawn(releaseBot, p) elseif not leavingGame and Participant.IsPresent(p) and lobby then task.spawn(lobby, p :: Player) end`.
     - After `CheckWin`: if `Config.Bots.EndWhenNoRealPlayers` and `match.Source ~= "harness"` and the state is still Playing and no IsPlayer participant is `InMatch`, call `match:End({}, "Everyone left.")`.
  9. `HandleDeath`: `local cause = CharacterService.TakeDeathCause(p)`; fire `Death` (match, victim, killer, cause) before mode dispatch; the default branch calls `AddKill(killer, true, p)` with DisplayName from Participant.
  10. `CountPlaying` counts only IsPlayer.
  11. New `GetMatchById(id): Match?` and `ListMatches(): { Match }`.
  12. Init takes `ReleaseBot: (any) -> ()` and uses `Participant.OnRemoving` instead of PlayerRemoving.
- READS: Config.Bots.KillsOnBotsCount, MinRealOpponentsForWin, EndWhenNoRealPlayers.
- EDGE CASES:
  - A bot eliminated during play waits `EliminateDelay`, then LeaveMatch, then is released; its corpse stays until then.
  - On Close, LeaveMatch runs for every bot, then release. Release's own `LeaveMatch(bot, true)` is a no-op because playerMatch is already cleared.
  - A Studio solo match no longer adds a Win (0 real opponents). That is intended and only touches the Studio store.
- INTERACTION: QueueService and the harness call Start. CharacterService provides TakeDeathCause.

**CombatService — Services/CombatService.luau**
- CURRENTLY: `onAttack` takes a Player target; kill credit requires `hit.By.Parent == Players`; shots resolve victims with `Players:GetPlayerFromCharacter`; knockback always uses FireClient.
- CHANGE:
  1. All five maps are keyed by Participant. getHumanoid, getRoot and hasClearSwing use Participant helpers. Armor is read with `Participant.GetAttribute`.
  2. Extract `CombatService.Attack(attacker, victim): (boolean, string)`: today's onAttack body after target resolution, with each `return` turned into `return false, "<reason>"`. Fire `Action`.
     - Knockback when the victim is a bot: `root.AssemblyLinearVelocity = <same vector>` on the server.
     - Knockback when the victim is a player: `Participant.FireClient(knockbackRemote, victim, v)`.
  3. The remote handler: `local victim = Participant.FromInstance(target); if not victim then return end; CombatService.Attack(player, victim)`.
  4. `Damage(victim, amount, attacker?, ignoreArmor?, source?: string)` fires `Damage` with `dealt`. Melee passes `"melee"`, shots pass `"shot"`, MM OnShot passes `"shot"`.
  5. `GetKiller`: `Participant.IsPresent(hit.By)`.
  6. Extract `CombatService.Shoot(shooter, direction: Vector3): (boolean, string)`, including buglist #20 (reject a non-finite magnitude, using the reviewer's replacement in luau-reviewer-r2.md). The victim comes from `Participant.FromCharacter(model)`. The remote handler keeps its typeof check, then calls Shoot.
  7. Extract `CombatService.UseItem(p): (boolean, string)`.
  8. Cleanup goes through `Participant.OnRemoving`.
- READS: unchanged Config keys.
- EDGE CASES:
  - A forged Model (no BotId, or a stale bot character) resolves to nil, so the call is silently dropped.
  - A bot target that belongs to another match is rejected by `sameMatchPlaying`.
- INTERACTION: Bots call Attack, Shoot and UseItem directly; MM's OnShot is unchanged.

**InventoryService — Services/InventoryService.luau**
- CHANGE:
  1. Keys become Participant.
  2. `updateHeld` uses `Participant.Character`.
  3. `queueHeld` and `Sync` presence use `Participant.IsPresent`. Sync skips FireClient for bots but still calls updateHeld, so the bot's held sword or knife is visible.
  4. New `Select(p, index): boolean`: the remote handler's body after the type check.
  5. New `SelectItem(p, itemId): boolean`, `SelectKind(p, kind): string?`, and `Snapshot(p): { { Id: string, Count: number } | false }`.
  6. Cleanup goes through OnRemoving (the deferred drop is kept).
- EDGE CASES: a call for a released bot gets a throwaway table, through the `departed` weak table (bot tables are weak keys).

**CharacterService — Services/CharacterService.luau**
- CHANGE:
  1. `Spawn`: presence uses `Participant.IsPresent`. For a bot, call `bot:LoadCharacter()` and then `setupCharacter(bot, bot.Character)` synchronously; for a player, `player:LoadCharacter()` as today. Keep the pivot and zero-velocity steps.
  2. `setupCharacter` uses WalkSpeed `Config.Bots.WalkSpeed` for bots and `Config.Character.WalkSpeed` for players; JumpHeight is the same for both.
  3. `Despawn`, `IsAlive`, `GetRoot`, `Kill` and `Heal` go through Participant.
  4. The void loop iterates `Participant.All()` and sets `_deathCause[p] = "void"` before Kill.
  5. New `TakeDeathCause(p): string`: returns and clears the cause, default `"damage"`.
  6. OnRemoving clears `spawnTokens` and `_deathCause`.

**VoxelService — Services/VoxelService.luau**
- CHANGE:
  1. Keys become Participant. `headPosition` uses Participant.
  2. `cellOccupiedByCharacter` filters `Participant.AllCharacters()`, so nobody can place a block inside a bot and bots cannot place inside players.
  3. Extract `VoxelService.Request(p, action: string, key: string, normal: Vector3?): (boolean, string)`: today's body from rateLimited onward. handlePlace and handleBreak return `(ok, reason)`. Fire `Action`.
  4. The remote handler keeps its string, length and NaN checks, then calls Request.
  5. Cleanup goes through OnRemoving.
- EDGE CASES: a bot obeys the same 14 actions/s window, reach of 18 studs, canSee, build bounds and break timing.

**ShopService — Services/ShopService.luau**
- CHANGE:
  1. Extract `ShopService.Purchase(p, entryId: string): (boolean, string)`: the onPurchase body after `type(entryId)`.
  2. Notices go through `Participant.FireClient`.
  3. `nearKiosk` uses `Participant.Root`.
  4. Balance reads and writes use `Participant.GetAttribute/SetAttribute`.
  5. Fire `Action` with the entryId.
  6. `lastPurchase` is keyed by Participant and cleaned through OnRemoving.
  7. The kiosk ProximityPrompt stays player-only.

**QueueService — Services/QueueService.luau**
- CURRENTLY: queue `{ Players, EndsAt }`; the match starts when the count reaches `Config.MinPlayersFor`.
- CHANGE:
  1. `type Queue = { Players: { Player }, EndsAt: number?, Bots: number, WaitingSince: number? }`.
  2. `update()`:
     - Drop departed players (as today).
     - `real = #q.Players`. When `real == 0`, set `q.Bots = 0` and `WaitingSince = nil`. Otherwise set `WaitingSince = WaitingSince or now` and `q.Bots = BotService.FillCount(mode, real, now - WaitingSince, q.Bots)`.
     - On an increase, fire a notice to the queued players: `"Filling with N [BOT] players so the match can start."`.
     - `min = BotService.MinPlayersFor(mode)`; `count = real + q.Bots`. The countdown logic is unchanged, using `count`.
     - At zero: `picked` = up to MaxPlayers real players, first in first out. `seats = BotService.LaunchFill(mode, #picked, q.Bots)` (Q1: the launch tops up to FillTo whatever the queue waited), then `bots = BotService.Acquire(min(seats, MaxPlayers - #picked), mode.Id)`.
     - If `#picked + #bots < min` (the server cap or the rig template left too few seats), release those bots, put the players back at the head of the queue, clear `EndsAt`, and return. Under Studio's solo minimum of 1 (AllowSoloInStudio, no realMinimums override) this never fires.
     - Otherwise call `task.spawn(MatchService.Start, mode, list, { Source = "queue" })` and reset `Bots = 0` and `WaitingSince = nil`.
  3. The snapshot entry gains `Bots = q.Bots`; `Queued = real + q.Bots`; `Min = BotService.MinPlayersFor(mode)`.
- READS: Config.Bots via BotService.
- EDGE CASES:
  - A real player who joins a full queue lowers `q.Bots` on the next update (rule step 5): eviction.
  - The countdown ends before FillAfterSeconds (two real players start it at once, or a fillAfter override longer than QueueCountdown): the launch still gets its seats from LaunchFill. The top-up sends no queue notice and never shows in the lobby, because `q.Bots` resets at launch; MatchService's start notice ("%d [BOT] players joined this match") names the count.
  - The MaxPlayers clamp applies on both paths: FillCount on each update and LaunchFill at launch (`MaxPlayers - #picked`).
  - Bots are never queued objects; they exist only from match start, so a queue never holds a bot reference.

**LobbyService**: unchanged. It never receives a bot; MatchService routes bots to release.
**StatsService**: unchanged. Bots never reach `Add`, because MatchService guards OnStat; it keeps its own `sessions[player]` guard. No schema change.
**Kit**: unchanged.

**Modes** (each: type-only, plus the listed lines):
- **BedWars.luau:**
  - `OnDeath` calls `match:AddKill(killer, final, player)`.
  - Notices use `Participant.DisplayName`.
  - `destroyBed` fires `BedDestroyed`.
  - Attribute reads and writes (generators, OnDeath loot, Start, loadout Armor, GrantPurchase Armor) go through Participant.
  - `tickGenerators` uses `CharacterService.GetRoot`, which now accepts bots.
- **SkyWars.luau:**
  - `addChest` stores `{ Index, Record, Prompt, Loot, Opened = false }` in `match.Data.Chests`.
  - New `Mode.OpenChest(match, p, index): (boolean, string)` checks, in order: Playing, alive, Released, entry exists, not Opened, and `Participant.Root` within `ChestRange + ChestRangeSlack` of `Record.Part`. It then sets Opened, disables the prompt, darkens the chest, calls `giveLoot(p, Loot)` and fires `ChestOpened`.
  - `prompt.Triggered` calls `Mode.OpenChest(match, player, index)`.
  - `giveLoot` reads and writes Armor through Participant.
  - EDGE CASE: two openers in one frame cannot both loot, because Opened is set before giveLoot.
- **Duels.luau:** `OnTimeout` and `Scoreboard` use `Participant.Humanoid` and `Participant.DisplayName`.
- **TNTRun.luau:** `Tick` uses `CharacterService.GetRoot` and `Participant.Humanoid`.
- **Spleef.luau:** type-only.
- **MurderMystery.luau:**
  - `playerFromHit` becomes `Participant.FromCharacter(hit:FindFirstAncestorOfClass("Model"))`.
  - `Setup`: if `match.Data.ForcedRoles` (`{ [Participant]: string }`) is set, assign those first. The remaining participants are then shuffled and take the roles still unassigned, by today's rule.
  - `OnDeath` calls `AddKill(killer, true, player)`.
  - The gold pickup fires `GoldCollected`.
  - Notices and titles use DisplayName.

**Client (two edits):**
- **StarterPlayer.StarterPlayerScripts.Controllers.Interact:**
  - `hoverPlayer: Player?` becomes `hoverTarget: Instance?`.
  - In `update()`: `local other = model and (Players:GetPlayerFromCharacter(model) or (if model:GetAttribute("BotId") ~= nil then model else nil))`, and set it when it is not your own character and is within AttackReach.
  - `onPrimary` fires `attackRemote:FireServer(hoverTarget)`.
- **Controllers.Hud** (lobby card, line 288): when `m.Bots` is a number above 0, append `string.format(" (+%d bots)", m.Bots)` after the `Queue %d/%d` part.
- **ReplicatedStorage.Shared.Net:** header comment `Combat_Attack (target: Player | bot character Model)`. No new remote.

## Data Flow

Client to server (no new remotes):

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Combat_Attack | RemoteEvent | C→S | **CHANGED:** `target` = a Player, or a bot character Model (an instance reference: who to swing at) | MaxAttacksPerSecond (12/s) per attacker. `typeof == "Instance"`. Player: must be present. Model: must carry a number `BotId` that resolves to an active, non-releasing registered bot whose current `Character == target`; client-set attributes never replicate, so this cannot be forged. Then the unchanged chain: same match Playing; both alive; mode CanDamage; root distance ≤ AttackReach + ReachSlack (15); hasClearSwing; victim invulnerability 0.45 s; damage from the server-held item (Items or mode.MeleeDamage) | Damage with armor; knockback (FireClient for a player, server velocity for a bot); `lastHits` kill credit; `Damage` and `Action` events |
| Combat_Shoot | RemoteEvent | C→S | direction Vector3 (unchanged) | typeof Vector3; magnitude ≥ 0.5, not NaN, **not infinite (fixes #20)**; Gun held; per-item cooldown; server head origin; ray 300; victim resolved with Participant.FromCharacter, same match, alive | mode.OnShot or default damage |
| Combat_UseItem | RemoteEvent | C→S | none (unchanged) | EatGap 0.8 s; Playing; alive; Food held; health below max; Take from server inventory | heal |
| Block_Action | RemoteEvent | C→S | action string, block key, normal (unchanged) | strings; key ≤ 40 characters; NaN normal rejected; then `VoxelService.Request` (14/s window, Playing, alive, AllowBuilding, block exists in the arena, reach 18, canSee, bounds, CanPlace/CanBreak, occupancy now including bots, break time) | place or remove a block |
| Inventory_SelectSlot | RemoteEvent | C→S | slot index (unchanged) | number, not NaN, floored, 1..9, then `InventoryService.Select` | selection; held item coalesced |
| Shop_Purchase | RemoteEvent | C→S | catalog id (unchanged) | string, then `ShopService.Purchase` (0.12 s gap, Playing, alive, id in the server catalog, kiosk range 20, CanBuy, balance, CanFit) | charge and grant |
| Queue_Request | RemoteEvent | C→S | action word and mode id (unchanged) | 0.25 s gap; literal actions; mode id ≤ 32 characters and must exist | queue join/leave; LeaveMatch; refresh |
| ServerStorage.VoxelTest.HarnessCall | BindableFunction (not a remote; Studio only; ServerStorage is invisible to clients) | server/MCP → server | command string, args table | every function errors unless `RunService:IsStudio()`; refs resolved through Participant.FindByRef; unknown commands return `{ ok = false }` | test control |

Server to client pushes:
- `Lobby_Snapshot` adds `Bots: number` per mode, every QueueRefreshInterval (1 s) or on change.
- `Hud_Title`, `Hud_Notice`, `Hud_Scoreboard`, `Inventory_Sync`, `Combat_Knockback` and `Shop_Toggle` are never fired at a bot: Participant.FireClient filters them out.
- The bot-count notice goes out once at match start, and the fill notice goes to queued players.

## Config (new rows only, in `ReplicatedStorage.Shared.Config`)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Bots.Enabled | boolean | true | BotService.Acquire | master switch |
| Bots.FillEnabled | boolean | true | BotService.FillCount | live queue fill (the retention purpose) |
| Bots.FillInStudio | boolean | true | FillCount (fillOn) | Studio queues fill like live, so a Studio queue plays the shipped path (Q1); for a solo match with no bots, `H("setFill", {enabled=false})` |
| Bots.StudioQueueBots | number | 0 | FillCount | Studio flag: when above 0, every queue join in Studio adds this many bots at once (manual play with bots) |
| Bots.FillAfterSeconds | number | 8 | FillCount | game feel: how long a lone player waits before [BOT] seats show. The launch fills anyway (LaunchFill), so it no longer has to be shorter than QueueCountdown (10). A lone live player waits 8 s plus the 10 s countdown, about 18 s, inside the 60 s bounce window |
| Bots.FillTo | {[modeId]: number} | BedWars 4, SkyWars 4, Duels 2, TNTRun 4, Spleef 4, MurderMystery 5 | FillCount | the smallest match that plays well: two teams of 2; 4 for free-for-all; MM needs murderer + detective + 3 others |
| Bots.MaxBotsPerMatch | number | 6 | FillCount | CPU and feel; real players stay the majority in larger modes |
| Bots.MaxBotsPerServer | number | 16 | Acquire, FillCount | CPU bound: 16 × 5 Hz × ~3 rays |
| Bots.EndWhenNoRealPlayers | boolean | true | MatchService.LeaveMatch | never burn CPU on a bot-only live match |
| Bots.KillsOnBotsCount | boolean | false | Match.AddKill | lifetime Kills cannot be farmed on bots |
| Bots.MinRealOpponentsForWin | number | 1 | Match.End | a saved Win needs at least one real opponent at the start |
| Bots.NamePrefix | string | "[BOT] " | Bot | honest labelling, never impersonation |
| Bots.Names | {string} | Ember, Pixel, Cobble, Flint, Moss, Basalt, Birch, Dusk, Frost, Gravel, Onyx, Pebble, Rook, Slate, Tinder, Ash | BotService.Acquire | 16 fixed names (= MaxBotsPerServer); no real usernames |
| Bots.BodyColors | {Skin, Legs, Torso: Color3} | Skin #F2C9A0, Legs #3A3A52, Torso #8A8A8A | Bot.LoadCharacter | blocky solid colours; the torso takes the team colour when there is a team |
| Bots.WalkAnimationId | string | "rbxassetid://507777826" (Roblox default R15 walk; "" disables) | Bot.LoadCharacter | bots should not slide (Aiden judges game feel) |
| Bots.Seed | number | 0 (0 = time-seeded) | BotService | the harness seeds for repeatable runs |
| Bots.TickInterval | number | 0.2 | brain loop | 5 Hz is responsive and cheap |
| Bots.WalkSpeed | number | 14 | CharacterService.setupCharacter | players at 16 can outrun a bot |
| Bots.BridgeWalkSpeed | number | 8 | BotNav.BridgeStep | 1-wide bridges without falling off |
| Bots.BridgeCenterTolerance | number | 0.6 | BridgeStep | stand centred so the body never occupies the target cell |
| Bots.PlaceInterval | number | 0.3 | BridgeStep | slower than a player's 0.16 hold-place |
| Bots.BreakSlackSeconds | number | 0.05 | BotNav.BreakTimed | covers tick jitter past the real break time |
| Bots.ReactionSeconds | number | 0.35 | Common.Fight, MM | human-like delay between first sight and the first swing or shot |
| Bots.AttackRange | number | 9 | Common.Fight | inside the server's 15-stud reach, so swings are legal |
| Bots.SwingInterval | number | 0.6 | Common.Fight | about 1.7 hits/s, below a clicking player's effective ~2.2/s (0.45 s invulnerability) |
| Bots.EatBelowHealth | number | 35 | Common.MaybeEat | uses golden apples like a player |
| Bots.EatCooldown | number | 5 | MaybeEat | does not chain-eat |
| Bots.AimSpreadDegrees | number | 4 | Commands.Shoot, MM brain | a one-shot bow with perfect aim would be unfair; the harness sets 0 |
| Bots.SightRange | number | 60 | BotNav.CanSee | targets beyond fog-of-interest are ignored |
| Bots.DefendRadius | number | 15 | BedWars, SkyWars brains | fight back when approached |
| Bots.StuckMoveStuds | number | 1 | BotNav.MoveTo (unstick) | flat studs a walking bot must cover in StuckSeconds, or it counts as stuck (Q1-3). It replaced the velocity rule (StuckSpeed 1.5, removed): a root pressed still against its bed read 3.07-3.22 studs/s. A walking bot covers 2.8 studs per 0.2 s tick (1.6 bridging), well over 1 |
| Bots.StuckSeconds | number | 0.6 | MoveTo (unstick) | the stuck window, and the longest gap between MoveTo calls that keeps it open; short enough to hop a 1-block step (JumpHeight 4.3) without a visible stall |
| Bots.StuckJumps | number | 2 | MoveTo (unstick) | jumps in a row that did not free a stuck bot before it sidesteps; most stalls are a 1-block step that a jump clears |
| Bots.StuckSidestepCells | number | 1 | MoveTo (sidestepTarget) | whole blocks a sidestep goes, across the bot's way; every crossed cell must be standable, so a bot never steps over air |
| Bots.StuckSidestepSeconds | number | 0.6 | MoveTo | how long a sidestep walks before the bot heads for its goal again; one block (3 studs) takes 0.2-0.4 s at WalkSpeed 14 or BridgeWalkSpeed 8 |
| Bots.MoveTimeoutSeconds | number | 4 | MoveTo | give up and re-pick a goal (`Brain.Stuck`); jumps and sidesteps count against it; Bed Wars Collect then paths round (Q1-3) |
| Bots.ArriveDistance | number | 2 | MoveTo, Commands, TNTRun, MurderMystery and Hub brains, HubWalks | studs from a goal that count as arrived: no stuck jump and no timeout there (an existing row this table had missed; the Q1-3 rule reads it) |
| Bots.PathAgentRadius | number | 2 | BotNav.PathTo | R15 width |
| Bots.PathAgentHeight | number | 5 | PathTo, BotNav standable | R15 height; a standable block needs ceil(5 / BLOCK 3) = 2 free cells above it (Q1-3 sidestep) |
| Bots.PathRecomputeSeconds | number | 1.5 | PathTo | follows a moving target |
| Bots.PathRepathDistance | number | 6 | PathTo | recompute when the goal moves this many studs |
| Bots.PathComputesPerSecond | number | 6 | PathTo token bucket | server-wide CPU cap |
| Bots.BedWars | table | `{ WoolEntryId = "wool", WoolIronCost = 4, WoolPurchases = 3, WoolTarget = 48 }` | BedWars brain | three wool buys (48 blocks) cover one 2-team route: 2 × 17 gap cells = 34 |
| Bots.SkyWars | table | `{ BridgeMinBlocks = 12, IslandChestRadius = 4 }` | SkyWars brain | only bridges when it can reach the centre (ring 22 to radius 6 is about 13 cells) |
| Bots.TNTRun | table | `{ WaypointRadiusCells = 5, RepickSeconds = 1.2 }` | TNTRun brain | never stands still past the 0.45 s DropDelay |
| Bots.Spleef | table | `{ BreaksPerSecond = 3, ChaseDistance = 9 }` | Spleef brain | far below the 14/s server cap |
| Bots.MurderMystery | table | `{ FleeRadius = 20, GoldSearchRadius = 80 }` | MM brain | innocents run from a visible knife and collect gold |
| Bots.Harness | table | `{ LogLimit = 200, ReportEntries = 50, StartWaitSeconds = 15, LobbyWaitSeconds = 3 }` | BotHarness | bounded memory; Invoke returns in time; LobbyWaitSeconds is how long `start`, `t128Queue` and `t129Stuck` wait for the player to reach the hub |
| Modes.SkyWars.ChestRangeSlack | number | 2 | SkyWars.OpenChest | the server range check for prompt and bot opens (ChestRange 10 + 2) |

Content tables (rows, not systems): `Bots.Names` and `Bots.FillTo` are rows. `BotService.BRAINS` maps mode id to a brain module.

## Existing System Interactions

- **Stats / DataStore.** Bots never reach StatsService: MatchService guards OnStat, and bots are not Players, so they never get `leaderstats` and never appear in a PlayerAdded or PlayerRemoving save. Saved-data schema: unchanged. What counts as a Win or Kill changes: kills on bots and wins with no real opponent are not saved. Not unsure: no flag.
- **Leaderboard / player list.** Bots are not `Player` instances, so the Roblox player list and `leaderstats` never show them. In-match scoreboards (Duels) show `[BOT] Name`.
- **Kill credit.** `lastHits[victim].By` may be a bot. `GetKiller` requires `Participant.IsPresent`. A bot released before its victim dies gives no credit, the same rule as a player who left.
- **Void kills.** The void loop now covers bot characters, and the cause is recorded as "void". Credit uses the unchanged 10 s window.
- **Knockback.** A player victim gets FireClient (the client sets velocity, as today). A bot victim gets the same vector set on the server. Bots are server-owned (SetNetworkOwner(nil), re-asserted every tick), so no client can move a bot.
- **Bed Wars:**
  - Generator pickup counts a bot standing on the pad.
  - The shop needs a bot within kiosk range; the prompt UI stays player-only.
  - On death the killer loots the victim's currency, including bot to player and player to bot. A bot's currency lives on its Identity.
  - Respawn by bed works for bots: `LoadCharacter` destroys the corpse.
- **Sky Wars.** Chests now enforce range on the server for players too: 12 studs against the prompt's 10, so this is no regression for players. Block drops go to bots.
- **TNT Run.** R15 bots trigger the same footprint drops.
- **Spleef.** Bots break through the same Request rules, including Grace (CanBreak).
- **Murder Mystery:**
  - Roles may land on bots, or be forced by the harness in Studio only.
  - Gold Touched works for bots (server-simulated parts fire Touched; the PickupRange check is kept).
  - A detective bot that shoots an innocent dies by the existing friendly-fire rule.
  - A dropped bow can be picked up by an innocent bot.
- **Queue.** The lobby "Playing" count is real players only; the queue line shows bots. A real joiner evicts a queued bot seat.
- **Teams.** AssignTeams deals bots like players, so a real player may get a bot teammate in Bed Wars.
- **Studio queue flow.** Since Q1 a Studio queue fills like live (FillInStudio true). A solo join reaches Studio's minimum of 1 and starts the 10 s countdown. FillCount shows FillTo - 1 [BOT] seats at 8 s, and the launch tops up to FillTo (LaunchFill), so a Studio Bed Wars queue starts with 3 bots. For a solo match with no bots, run `H("setFill", {enabled=false})` before the join and `H("setFill", {reset=true})` after. Either way the Studio Win is not counted (MinRealOpponentsForWin 1).
- **Bot movement (Q1-3).** Every `BotNav.MoveTo` caller gets the displacement rule: the mode brains, Commands, the Hub brain and Training, plus BotNav's own BridgeStep, Travel and PathTo (21 call sites, checked in reports/v1/luau-reviewer-q1-3-r2.md).
  - A walking bot covers 2.8 studs per 0.2 s tick (1.6 bridging), over `StuckMoveStuds` 1, so it never trips the rule.
  - These restart the window, so no bot jumps the moment it resumes: a pause, the Idle command, a Stop (Murder Mystery, Spleef, between bridge placements) and a melee stand (Common.Fight faces instead of walking inside AttackRange × 0.6). Knockback moves the root more than 1 stud, which opens a new window.
  - The `Brain.Stuck` readers (TNTRun, MurderMystery, Hub, Bed Wars Bridge) are unchanged; Bed Wars Collect is the new one. A `Brain.Stuck` left over from Buy or Bridge can start the next Collect on PathTo: one path compute, the same outcome.
  - PathTo calls MoveTo per waypoint, so a path walk still jumps and sidesteps. With no path it falls back to MoveTo, so the Collect fallback never leaves a bot standing.
- **remote-audit (#21).** Still blind to Net.Get handlers, so luau-reviewer hand-audits the changed Combat_Attack and the five handlers whose bodies moved into the extracted functions.

## Build Order

For luau-scripter, all through `multi_edit` / `execute_luau` in Edit, `--!strict`. Rewrite whole sources where there are 3 or more edits.

1. **Config:** add the `Bots` table and `Modes.SkyWars.ChestRangeSlack`. Check by `.Source` text (an Edit-mode require caches).
2. **Leaf modules:** `Server.Bots` (Folder), `Server.Bots.Bot`, `Server.Participant`, `Services.MatchEvents`.
3. **Service refactors, no bots yet, in dependency order:** CharacterService → InventoryService → VoxelService → CombatService (including #20) → ShopService → MatchService. Each one gets the Participant types, OnRemoving, the extracted public function with reason returns, and its event fires. Then a play session: boot clean, all six modes start solo, LeaveMatch returns to the lobby. This is the regression gate before any bot exists.
4. **Modes:** the listed changes (SkyWars.OpenChest, MM ForcedRoles and FromCharacter, AddKill victim argument, events, Participant helpers).
5. **Bot runtime:** `Bots.BotNav`, `Bots.Commands`, `Bots.Brains.Common`, then `Services.BotService` (template, registry, Acquire/Release, FillCount, loop). Main wiring: ReleaseBot hook, OnDied, Init order.
6. **Harness:** `ServerStorage.VoxelTest` (Folder) + `BotHarness`, plus the Main Studio require. Self-check with `ping`, then C02 (Duels, idle bot).
7. **Brains in order:** SkyWars → BedWars → TNTRun → Spleef → MurderMystery (each with its harness check).
8. **QueueService fill** and the snapshot `Bots` field.
9. **Client:** Interact hover target, Hud bots text, Net header comment.
10. **Hand-off:** list the remote handlers touched (all 7) so the reviewer can hand-audit them (#21).
11. **Q1 (2026-11-09, Part A; review PASS):** `BotService.LaunchFill`; `QueueService.launch` takes its seats from it; Config `Bots.FillInStudio` true and `Bots.FillAfterSeconds` 8; the harness gains C17's LAUNCH_CASES and `t128Queue` / C128. Proof: walkthrough steps 15 and 15b.
12. **Q1-3 and Q1-4 (2026-11-10, Part A; review round 2 PASS; play proof pending):** BotNav `standable`, `sidestepTarget` and `unstick` (the displacement stuck rule: jumps, then a sidestep); `Stop` clears the stuck window and any sidestep; Config drops `Bots.StuckSpeed` and adds `StuckMoveStuds`, `StuckJumps`, `StuckSidestepCells` and `StuckSidestepSeconds`; Brains.BedWars Collect falls back to `PathTo` on `Brain.Stuck`; the harness gains `t129Rule`, `t129Stuck` and C129, and `stop` with no matchId falls back to the player's own match (Q1-4). Proof: walkthrough step 15c, then the regression run (steps 1-18 with C10 on seeds 7 and 11; architecture-arenas.md's C124 in its own session). No publish before it.
13. **C129 wall control and the Q1-4 single-player guard (2026-11-10, Part A; BotHarness only, no game script):**
    - CHECKS.C129 takes velocity on wall at the defaults, not reaching, as walk 1.
    - It wants a live walk at the defaults on each of pressed, spawn and wall. Every live walk must reach with `reachedAfter <= bound`.
    - It treats velocity on pressed after walk 1 as unjudged data (step 15c).
    - `stop`'s Q1-4 fallback acts only when exactly one player is in the server; step 14 proves it.
    - Proof: the whole walkthrough in one fresh session, with step 15c's wall control first: ChecksPassed 21, ChecksFailed 0. The first proof run (reports/v1/luau-scripter-q1-3-proof.md) passed everything else, so C10 seed 11 and C124 need not re-run. No publish before it.

## Part Budget impact

| Zone or agent | Parts | Notes |
|---|---|---|
| Static world | 0 | no world-builder change; actual before: 2 (Baseplate, SpawnLocation) |
| Runtime bot rigs | 272 peak | R15 = 16 parts (15 body + HumanoidRootPart) + 1 HeldItem = 17 per bot × MaxBotsPerServer 16 |
| Rig template | 16 | ServerStorage, not in Workspace |
Total 272 runtime peak against the 3,000 limit. Arenas stay as built today (runtime voxels). No generated meshes.

## PLAY-TEST WALKTHROUGH

Goal: prove every multi-participant server path with one real player plus bots: melee damage, kill credit, void-kill credit, bed shell rule, chest loot by a bot, Murder Mystery gold and both win paths, win conditions per mode, queue fill, the queue launch fill (Q1: a queued match starts with its bots whatever it waited), a stuck bot walking free (Q1-3: a bot pressed against a block jumps, then sidesteps), and no bot data leakage.
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 21 (and `ChecksFailed` 0) within 5 s of the last step, in a session that runs only this walkthrough (`recount` counts every registered check that passed in the session, so other run sheets such as C126, C127 or MetaHarness's C20 and up add to it). Read it with `execute_luau`, `datamodel_type: "Server"`: `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. The harness and MatchService write these values, and each is backed by `Check_C01`..`Check_C19`, `Check_C128` and `Check_C129`, every one true.
Controls:
- `H(cmd, args)` means `execute_luau` (Server) returning `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(cmd, args)`.
- Client-side attacks and queue joins use `execute_luau` (Client) calling `game.ReplicatedStorage.Remotes.<Name>:FireServer(...)`. This is the exact path Interact and Hud use; report it as a transport, like `InputHoldBegin`.
- Step 15b's queue joins are made by the harness on the server (`QueueService.Join(player, "BedWars")` inside `t128Queue`, the call Queue_Request "Join" makes); each row names that transport. Each `t128Queue` call yields about 11-14 s (worst case about 31 s), so give its `execute_luau` call that long.
- Step 15c's walks are also made on the server: `t129Rule` runs on stand-ins outside Workspace, and each `t129Stuck` starts its own harness Bed Wars and places the bot with PivotTo. Each `t129Stuck` row names its transport. `t129Rule` yields about 3-4 s. Each `t129Stuck` yields about 10-20 s, at worst about 25 s, or about 31 s for wall (3 s lobby wait, 15 s start wait, 0.5 s settle, then its 6 s or 12 s bound). Give each `execute_luau` call that long.
- Player movement uses `character_navigation`.
- No keys are needed.
Hazards per zone:
- `Workspace.Arenas.Arena<n>_SkyWars`, `_TNTRun`, `_Spleef`, `_BedWars`: void below. "Dying here is expected" in steps 4, 6, 10 and 11.
- `Workspace.Arenas.Arena<n>_BedWars` in step 15b: the player is in a queue Bed Wars match with 3 full-brain bots only until the harness sees the match start and closes it; dying is not expected.
- `Workspace.Arenas.Arena<n>_BedWars` in step 15c: a harness Bed Wars with one bot, which walks only on its own island toward its own generator; the player stays idle at its spawn; dying is not expected.
- `Workspace.Arenas.Arena<n>_Duels`: dying is expected in step 3.
- `Workspace.Lobby`: none.

Steps (start play with `start_stop_play is_start: true`. The player spawns at `Workspace.Lobby.LobbySpawn`. Call `H("check", {id=...})` after each step and expect `pass: true`):
1. `H("ping")`: expect `ok: true`, `templateReady: true`, `activeBots: 0`, `players: 1`. Then `H("check", {id="C01"})`.
2. Duels, player hits a bot through the remote:
   - `H("start", {mode="Duels", bots=1, brains="idle"})`; expect `ok`, participants `@player` and `@1` "[BOT] …".
   - Wait 4 s (Grace 3).
   - `H("script", {bot="@1", cmd="Approach", target="@player", distance=6})`; poll `H("report")` until `@1`'s commandStatus is "done" (≤ 15 s).
   - Client: `local m = workspace.VoxelBots:FindFirstChild("<@1 name>"); game.ReplicatedStorage.Remotes.Combat_Attack:FireServer(m)`.
   - Check **C02**: an Action {actor=player, action="Attack", target=@1, result="ok"}, and a Damage {attacker=player, victim=@1, source="melee", itemId="IronSword", dealt=18}. That is 30 × (1 − 0.4).
   - Client: `for i = 1, 7 do Combat_Attack:FireServer(m) task.wait(0.6) end`.
   - Check **C03**: a Death {victim=@1, killer=player, cause="damage"}; match winners = [player]; `winCounted[player] = false`; player leaderstats Kills and Wins equal the start snapshot.
3. Duels, a bot kills the player:
   - Wait for the lobby (EndScreenTime 6 s).
   - `H("start", {mode="Duels", bots=1, brains="idle"})`; wait 4 s.
   - `H("script", {bot="@1", cmd="Attack", target="@player"})`. The player stays idle; dying is expected.
   - Within 20 s, check **C04**: Damage {attacker=@1, victim=player, dealt=18}; Death {victim=player, killer=@1, cause="damage"}; winners = [@1]; `@1.kills = 1`.
4. Sky Wars, void kill of the player by a bot:
   - `H("start", {mode="SkyWars", bots=2, brains="idle"})`; wait 6 s (CageTime 5).
   - `character_navigation` to `hints.playerEdge`.
   - `H("place", {ref="@1", hint="botBehind"})`, then `H("script", {bot="@1", cmd="Attack", target="@player"})`.
   - Within 20 s, check **C05**: Death {victim=player, killer=@1, cause="void"}.
5. Sky Wars, bot-on-bot void kill (fully server-side):
   - In the same match, `H("place", {ref="@2", hint="botBehind"})`. If the player's island is gone or the match ended, restart with `H("start", {mode="SkyWars", bots=3, brains="idle"})` and use `@2`/`@3`.
   - Place `@2` at the island edge with `pos` = `hints.playerEdge`, and `@3` at `botBehind`.
   - `H("script", {bot="@3", cmd="Attack", target="@2"})`.
   - Within 20 s, check **C06**: Death {victim=@2, killer=@3, cause="void"}; `@3.kills ≥ 1`.
6. Sky Wars, chest loot by a bot:
   - `H("start", {mode="SkyWars", bots=1, brains="auto"})`.
   - Within 15 s, check **C07**: ChestOpened {actor=@1}; `@1.inventory` is non-empty or `attrs.Armor > 0`; that chest's `ChestPrompt.Enabled == false`.
7. Bed Wars, shell blocks a direct break:
   - `H("start", {mode="BedWars", bots=1, brains="idle"})`.
   - `H("shell", {team="@player", block="Wool"})`; `H("place", {ref="@1", hint="besideShell"})`.
   - `H("script", {bot="@1", cmd="BreakBed", team="@player", direct=true})`.
   - Within 5 s, check **C08**: Action {actor=@1, action="Break", key=<bed key>, result="los"}; the player's team `bedAlive = true`.
8. Bed Wars, breaking in after opening the shell:
   - `H("script", {bot="@1", cmd="BreakBed", team="@player", direct=false})`.
   - Within 10 s, check **C09**: Action Break ok on a Wool key, then BedDestroyed {team=player's, breaker=@1}; `bedAlive = false`; `@1.Data.BedsBroken = 1` (reported as `bedsBroken`).
9. Bed Wars, full bot loop:
   - `H("start", {mode="BedWars", bots=1, brains="auto", seed=7})`. The player stays idle at spawn.
   - Within 240 s, check **C10**: at least 2 Action {actor=@1, action="Buy", entryId="wool", result="ok"}; at least 20 Action {actor=@1, action="Place", result="ok"}; BedDestroyed {breaker=@1}.
   - Then `H("stop", {})`.
10. TNT Run win condition:
    - `H("start", {mode="TNTRun", bots=1, brains="auto"})`. The player stands still; dying is expected.
    - Within 30 s, check **C11**: Death {victim=player, cause="void"}; match winners = [@1]; at least one Damage-free Death (no attacker).
11. Spleef:
    - `H("start", {mode="Spleef", bots=1, brains="auto", seed=7})`. The player stands still.
    - Within 90 s, check **C12**: at least 1 Action {actor=@1, action="Break", result="ok"} on a Snow key; Death {victim=player, cause="void"}; winners = [@1].
12. Murder Mystery, gold and the detective win:
    - `H("start", {mode="MurderMystery", bots=3, brains="auto", roles={Murderer="@1", Detective="@2"}, aimSpread=0})`.
    - `H("script", {bot="@1", cmd="Idle"})`. The murderer stands holding its knife from 10 s.
    - Within 25 s, check **C13**: at least 1 GoldCollected {actor=@3}.
    - Within 60 s, check **C14**: Action {actor=@2, action="Shoot", result="ok"}; Death {victim=@1, killer=@2}; headline "The murderer has been stopped!"; winners include player and @3; `winCounted[player] = false`.
13. Murder Mystery, the knife path:
    - `H("start", {mode="MurderMystery", bots=2, brains="auto", roles={Murderer="@1", Detective="@player"}})`. The player stays idle and never shoots.
    - Within 90 s, check **C15**: Death {killer=@1} for both player and @2; winners = [@1]; headline "The murderer killed everyone!".
14. Queue fill (live policy, run in Studio):
    - `H("setFill", {enabled=true, fillAfter=3, realMinimums=true})`.
    - Client: `game.ReplicatedStorage.Remotes.Queue_Request:FireServer("Join", "Duels")`.
    - Within 15 s, check **C16**: a match with `source="queue"`, `mode="Duels"`, `bots=1`, the player in it, and at least one Lobby_Snapshot sent with `Bots=1` (the harness records the last snapshot value from QueueService).
    - Then `H("stop", {})` and `H("setFill", {reset=true})`. C16's match is a queue match, not a harness match, so `stop` falls back to the player's own match and closes the queue Duels (Q1-4). Expect `ok: true` with that `matchId`.
    - This is the play proof of the one-player guard (Q1-3 review round 2, #2):
      - Before the `stop`, `H("ping")` shows `players: 1` and `activeBots: 1`.
      - The returned `matchId` is C16's queue Duels, which C16's evidence names (for example `queue Duels match with 1 bot=20`). The last harness match's id would mean the fallback did not act.
      - After the `stop`, `activeBots: 0`.
      - `t128Queue` cannot prove the guard, because it closes its own match.
15. Fill policy cases: `H("fillPolicy")`, then check **C17**. C17 runs two tables and passes only on both: FILL_CASES `{passed = 9, failed = 0}` and LAUNCH_CASES `{launchPassed = 10, launchFailed = 0}` (fill 9/0, launch 10/0).
    - FILL_CASES, through `BotService.FillCount` (FillAfterSeconds 8, live rules; waited 5 still gives 0 and waited 16 still fills):
      - Duels, real 0, waited 99 → 0.
      - Duels, real 1, waited 5 → 0.
      - Duels, real 1, waited 16 → 1.
      - BedWars, real 1, waited 16 → 3.
      - BedWars, real 2, waited 16 → 2.
      - Duels, real 2, current 1 → 0 (eviction).
      - SkyWars, real 7, current 3 → 1 (MaxPlayers 8 eviction).
      - BedWars, real 1, waited 16, ActiveCount stubbed 15 → 1 (server cap).
      - MurderMystery, real 1, waited 16 → 4.
    - LAUNCH_CASES, through `BotService.LaunchFill` (Q1: the seats a queue gets at launch, whatever it waited):
      - BedWars, real 2 → 2.
      - BedWars, real 1 → 3.
      - Duels, real 1 → 1.
      - Duels, real 2 → 0 (MaxPlayers 2).
      - MurderMystery, real 1 → 4.
      - SkyWars, real 7, current 3 → 1 (MaxPlayers 8 eviction).
      - BedWars, real 1, ActiveCount stubbed 15 → 1 (server cap).
      - BedWars, real 0 → 0 (never a bot-only match).
      - BedWars, real 2, fillAfter 15 → 2 (live v53's fill, which the 10 s countdown beats: launch still fills).
      - BedWars, real 1, fill off → 0 (Studio, StudioQueueBots 0).
15b. Queue launch fill (Q1), two real queue joins of the player into Bed Wars:
    - Controls: `H()` only. The harness makes each join on the server and names the transport in the row; no `character_navigation`, no client FireServer, no keys. Each call yields about 11-14 s (worst case about 31 s: 3 s hub wait, 25 s launch wait, 3 s hub wait).
    - `H("t128Queue", {case="default"})`: Studio's own Config (FillInStudio true, FillAfterSeconds 8). Expect `ok: true`, `row.source = "queue"`, `row.botCount = 3`, `row.inMatch = true` and `row.launchedAfter` about 10.
    - `H("t128Queue", {case="race"})`: overrides `{fillEnabled=true, fillAfter=15}`, live v53's fill against the 10 s countdown. Expect the same values and `row.queueBotsMax = 0`: no lobby snapshot showed a Bed Wars bot seat before the launch, so the run really raced.
    - Optional, a reading C128 does not judge: `H("t128Queue", {case="default", hubBots=2})`. Expect `row.botCount = 3` and `row.activeBefore = 2`.
    - Then check **C128**: for both judged runs, a Bed Wars match with `source="queue"`, the player in it and `BotCount = FillTo.BedWars - 1 = 3`; for race also `queueBotsMax = 0`. Both runs failed on the code before Q1 with `bots=0` at about 10.2-10.3 s, so a pass proves the fix.
    - Each run closes its own match and releases its bots, so step 16 need not wait for EndScreenTime.
15c. Stuck bot walks free (Q1-3): a Bed Wars bot pressed against its own bed (C10 seed 7's Bot_18). A copy of the old rule walks it once into a wall it cannot jump and stays stuck; then the live rule walks it free three times:
    - Controls: `H()` only. The harness starts each Bed Wars itself (the player and 1 idle bot), places the bot with PivotTo and names the transport in each `t129Stuck` row. No `character_navigation`, no client FireServer, no keys. The player stays idle at its own spawn. For timings, see Controls.
    - Order matters. C129 judges the session's first `t129Stuck` walk as the control, which must be velocity on wall, and `reset` does not clear the walks. So run this step in a session where no `t129Stuck` call has run yet (none of steps 1-15b makes one), and run no live walk before the control. The seq numbers below hold when `t129Rule` runs once, first.
    - Defaults matter. Give the control and the three live walks no `seed`, `gap` or `lateral` argument. C129 counts them only at the defaults (seed 7, gap 0.32, lateral 0; `t129AtDefaults`), so a walk at other values cannot stand in for the control or for a required live walk.
    - `H("t129Rule")` runs stand-in rigs through live `BotNav.MoveTo` and through the harness's copy of the old velocity rule, side by side. Expect `ok: true`, `rules.pass = true` and `rules.controlHeld = true`.
      - Live rule: pressed and stalled jump within 1.0 s. Walking, bridging and arrived never jump. Resumed first jumps between 1.9 and 2.4 s, stopped between 0.9 and 1.4 s.
      - Copied rule on pressed: no jump (`legacyJumps = []`) while `readBack` is at least 1.5 (3.1 in the 2026-11-10 proof run). That is the old rule's blind spot. This case is where C129 proves C10 seed 7's: the harness sets the stand-in's velocity, and no physical walk recreates it (every pressed walk in the proof run read 0.00-0.03 studs/s on a still root).
    - `H("t129Stuck", {rule="velocity", fixture="wall"})` is the judged control and runs FIRST, at the defaults. The bot stays Idle, and the harness walks it toward its generator with `humanoid:MoveTo` under the copied old rule (StuckSpeed 1.5), into the wall fixture: Wool on the bed cell's layers 2 and 3, 9 studs high with the bed. The old rule can only jump, and 9 studs is too tall to jump, so it has no way round. Expect `ok: true` and `row.reached = false` after the 12 s bound. `row.jumps` and `row.stalledSpeed` are reported, not judged.
      - Why wall, not pressed (Game Master, 2026-11-10, from reports/v1/luau-scripter-q1-3-proof.md ISSUES #1): on pressed the copied rule reached in 1.20-1.87 s in 4 of 4 walks (gap 0.32, 0.1 and 6; lateral 0 and 1.2). The pressed root read 0.00-0.03 studs/s, so the old rule jumped and cleared the 3-stud bed. PivotTo plus MoveTo does not recreate C10 seed 7's 3.07-3.22 studs/s on a still root. C129 failed closed there (ChecksPassed 20, ChecksFailed 1).
      - What each control proves: `t129Rule`'s pressed case (above) still proves the velocity blind spot. The wall control proves the other half: the old rule has no way round a block that needs a sidestep, and the live rule gets round it.
      - This control is the harness's copy of the old rule, not the old BotNav source. The control on the old source itself was never run, because Studio already held the new BotNav when C129 first could run. luau-reviewer checked the copy against the old `MoveTo` (reports/v1/luau-reviewer-q1-3-r2.md).
      - If the wall control reaches, C129 fails closed. File it for luau-scripter (the wall fixture); it is not a game fault.
      - Documented fallback, decided by the Game Master and never applied automatically: drop the physical control and judge only `t129Rule`'s `controlHeld` for it. It counts only after a contract amendment and a CHECKS.C129 change.
    - `H("t129Stuck", {})` (live, pressed): the bot's own Bed Wars brain walks it (Collect, BotNav.MoveTo). Expect `ok: true`, `row.reached = true` and `row.reachedAfter` at most 6.
    - `H("t129Stuck", {fixture="spawn"})`: the same walk from its team spawn. Expect `row.reached = true` within 6 s.
    - `H("t129Stuck", {fixture="wall"})`: pressed, with Wool on the two cells above the bed cell, 9 studs, too tall to jump. Expect `row.reached = true` within 12 s. `row.sidesteps` is usually at least 1, but C129 does not judge the count.
    - Then the data walk, #6: `H("t129Stuck", {rule="velocity"})`, the copied rule on pressed.
      - C129 marks it `data` and does not judge it. In the 2026-11-10 proof run it reached in about 1.2 s.
      - It is in the expected evidence below, but leaving it out does not fail C129.
      - It is the only velocity walk allowed after walk 1: velocity on spawn, or on wall again, fails C129.
    - Then check **C129**. All of these must hold:
      - Every `t129Rule` case passes and the control held (`controlHeld = true`: the copied rule did not jump on pressed at a `readBack` of 1.5 or more).
      - The first walk is the velocity control on wall at the defaults (seed 7, gap 0.32, lateral 0; `t129AtDefaults`), with `reached = false`, `passedBed = false`, `alive = true` and no error (luau-reviewer-q1-3-c129.md #1). A first walk that is live, on pressed or spawn, or at other values fails C129 (`the first walk is not the velocity control on wall at the defaults`).
      - Every live walk after it reached within its bound, with no error. The bound is checked as `reachedAfter <= bound` (pressed 6, spawn 6, wall 12). A late reach, no reach or an error is reported as `#n live <fixture> did not reach` and fails C129.
      - Among those, at least one live walk at the defaults on each of pressed, spawn and wall (`no live walk on <fixture>` otherwise). A live walk at other values must still reach within its bound, but it does not count toward the three.
      - Every velocity walk after the first is on pressed (at any values), marked `data` and not judged. Any other velocity walk after the first fails C129 (`#n velocity <fixture> after the control`).
      - Expected evidence: `<case> live=[...] velocity=[...]` for each rule case, then `#2 velocity wall reached=false ... | #3 live pressed reached=true ... | #4 live spawn reached=true ... | #5 live wall reached=true ... | #6 velocity pressed reached=... data; failed=[]`.
    - Each walk closes its own Bed Wars and releases its bot, so step 16 need not wait.
16. Isolation audit, check **C18**:
    - `#Players:GetPlayers() == 1`.
    - No `Player` named `Bot_*`.
    - No bot Identity has `leaderstats`.
    - `Participant.SkippedBotFires() > 0` (bots were fired at and filtered).
    - `recentErrors` from LogService contain no `[Bots]` error lines.
17. Clean-up, `H("reset")`, then check **C19**: activeBots 0; `Workspace.VoxelBots` has 0 children; `ServerStorage.VoxelBots` holds only `RigTemplate`; `Workspace.Arenas` has no harness arena (step 15b's and 15c's Bed Wars arenas included) after EndScreenTime + 2 s. Step 15c's stand-in rigs were never in Workspace and were destroyed by `t129Rule`.
18. Read the proof: `game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")` = 21 and `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

Abort if:
- `HarnessCall` is missing, or `ping` reports `templateReady: false`: the build is broken, not the player.
- `start` returns `ok: false`.
- `t128Queue` returns `ok: false`, or `row.found = false` (no Bed Wars match launched within 25 s of the join): the queue launch is broken, not the player.
- `t129Rule` returns `ok: false` (its error names `no RigTemplate` or `no rig parts`), or a `t129Stuck` call returns `ok: false` with an error starting `start:` or naming `no team`, `no iron generator`, `no bed` or `no character`: the build is broken, not the player. A live walk that does not reach within its bound, or a wall control that does reach, is a C129 failure to file, not an abort.
- The Output shows `[Bots] brain error` or `[Match] failed to build`.
- `Workspace.VoxelBots` is empty after a `start` with bots ≥ 1.
- The server does not log `[VoxelWars] Server ready with 6 modes`.

A check that fails on timing alone (C09, C10, C12, C15) may be retried once with `seed=11` before it is filed. C129 is never retried or tuned inside a session, and the `seed=11` retry does not apply to it. Its first walk must be the wall control, and the control and the three counted live walks run at the defaults (seed 7, gap 0.32, lateral 0), so a walk at another seed, gap or lateral cannot stand in for any of them (`t129AtDefaults`). Re-run steps 1 and 15c in a fresh play session before filing it. If the wall control reaches there too, C129 is filed and the Game Master decides on the fallback in step 15c; no agent applies it on its own.

## Risk Areas

- **[HIGH] Bot network ownership:** a client that owned a bot assembly could teleport or fling it. Mitigation: `SetNetworkOwner(nil)` at spawn, re-asserted every brain tick (welding HeldItem can reset ownership). Reviewer check: grep that `SetNetworkOwner(nil)` exists in Bot and BotService.
- **[HIGH] Combat_Attack's new Model payload is unvalidated by tooling (#21):** the reviewer hand-audits `Participant.FromInstance`. It must require the `BotId` attribute, a live registry entry, and `bot.Character == target`.
- **[MEDIUM] Harness module state:** a `require()` from `execute_luau` would get a different module copy. Mitigation: the BindableFunction bridge, created in the game VM. Never document "require the harness" as the call path.
- **[MEDIUM] Missed Player-API sites:** the duck-compatible Bot methods keep behaviour correct. The reviewer greps the changed services for `.Parent == Players`, `GetPlayerFromCharacter`, `Players:GetPlayers()`, `:FireClient(` and `typeof(target) == "Instance"`, and each hit must be a deliberate player-only site.
- **[MEDIUM] Strict mode on a `Player | Bot` union:** all access goes through Participant helpers with explicit casts. Script Analysis is still unseen (#22).
- **[MEDIUM] CreateHumanoidModelFromDescription may yield or fail** (asset fetch for default R15 meshes). Mitigation: built in `task.spawn` under pcall; on failure, fill is off and the harness `ping` shows `templateReady=false`.
- **[MEDIUM] Server-side Humanoid physics on bridges:** bots can fall. That is acceptable (a real death by real rules). BridgeWalkSpeed 8 and the centring tolerance reduce it, and C10's 240 s budget absorbs respawns.
- **[MEDIUM] Honesty and policy:** bots must never look like real users. Mitigation:
  - the `[BOT] ` prefix on every name tag and notice;
  - the lobby shows "(+N bots)";
  - "Playing" counts real players only;
  - a match-start notice;
  - fixed non-user names.
- **[MEDIUM] Shared movement rewrite, C129 still open (Q1-3):** every brain, Commands and the hub brain walk through `BotNav.MoveTo`. The new rule passed static review (luau-reviewer-q1-3-r2.md, PASS) and a first play proof on 2026-11-10 (reports/v1/luau-scripter-q1-3-proof.md):
  - C01-C19, C128, the Q1-4 stop and architecture-arenas.md's C124 (ArenaMarks 9) passed.
  - C10 passed first try on seed 7 (bedsDestroyed 1 in about 40 s, where the code before the fix gave 0 after 241 s) and also on seed 11.
  - The live rule walked free on pressed (1.24 s), spawn (1.67 s) and wall (6.03 s, 4 jumps, 1 sidestep).
  - Only C129 failed, closed, because its pressed control reached.
  Mitigation: before the next publish, run the whole walkthrough again in one fresh session, with step 15c's wall control first (ChecksPassed 21, ChecksFailed 0); step 14 there also proves the one-player `stop` guard. No game script changed, so C10 seed 11 and C124 need not re-run. The reviewer's `live_publish` carry-over holds that publish.
- **[LOW] Content-lint C3** may flag the Roblox default walk animation id (`rbxassetid://507777826`, Roblox-owned) as unverified. Set `WalkAnimationId = ""` if the Game Master rejects it.
- **[LOW] Stats rule change:** Studio solo wins stop counting (MinRealOpponentsForWin 1). That is intended; the defaults are left to economy-designer in Phase 3.
- **[LOW] Studio queues now carry bots (Q1):** a run sheet that assumed a botless Studio queue now gets FillTo - 1 bots on full brains. GearHarness t125Match takes the queue path with bot @1, and its comments were updated to match (Q1 review #3, done 2026-11-09). For the old path, run it under `H("setFill", {enabled=false})`.
- **[LOW] Hub bots count as taken seats in the fill clamp (Q1 review #2):** on a live server holding 14 match bots and 2 hub bots, a lone player gets 0 seats and waits for a match to end. Ruled: fix after Part A with `fillFree()` (design in reports/v1/roblox-architect-q1-amendment.md).
- **[LOW] PathfindingService cost:** capped at 6 computes per second server-wide. Murder Mystery uses it, and Bed Wars Collect after a MoveTo timeout (Q1-3: about one compute per `PathRecomputeSeconds` per such bot, inside the same cap).
- **[LOW] C129's control is a copy of the old rule, and the velocity blind spot is proven on stand-ins only:** the old BotNav source never ran against the fixture, because Studio already held the new one. The 2026-11-10 proof run also showed that PivotTo plus MoveTo does not recreate C10 seed 7's 3.07-3.22 studs/s on a still root: every pressed walk read 0.00-0.03, and the copied rule jumped the bed. Mitigation:
  - luau-reviewer checked `t129LegacyStep` against the old `MoveTo`.
  - `t129Rule` proves the blind spot on stand-ins whose velocity the harness sets (`controlHeld`).
  - The judged physical control is velocity on wall at the defaults, which the old rule cannot jump.
  - C10 seed 7 itself, the original symptom, failed before the fix (bedsDestroyed 0 after 241 s) and passed first try after it.
  - If the wall control reaches, C129 fails closed and never passes falsely. The Game Master then decides on the fallback in step 15c.
- **[LOW] C129 walks survive `reset`:** the control must be the session's first `t129Stuck`. Mitigation: step 15c says so, and a failed C129 is re-run in a fresh session (A19).
- **[LOW, resolved 2026-11-10] The Q1-4 `stop` fallback picked `Players:GetPlayers()[1]` (Q1-3 review round 2, #2):** with two players in a Studio test server it could have closed the other player's match. It is Studio-only, and C01 holds one player.
  - Resolved in BotHarness together with the C129 control change: the fallback takes the player's current match only when exactly one player is in the server (the `stop` row; buglist Q1-4).
  - Its play proof is walkthrough step 14 in the next regression run: the client's `Queue_Request:FireServer("Join", "Duels")`, then `H("stop", {})`, which returns C16's queue matchId. `t128Queue` cannot prove it, because it closes its own match.
  - Its review goes with the C129 change.
- **[LOW] Live harness exposure:** the module ships in ServerStorage, is never required live, every function errors outside Studio, and clients cannot see ServerStorage. The Game Master may move it to an archive StringValue before a public publish.

## Mobile Checklist
- [x] Every action has a touch path. Unchanged; bots add no input.
- [x] UI is Scale-based. The only UI change is text on the existing lobby card.
- [x] Parts are under budget: a 272 runtime peak against 3,000.

## WAITING ON AIDEN
- None

No new gates. Two existing entries in `T-Interactive/games/voxelwars/state.json` stay open and are unchanged in substance:
- id 1, questionnaire (PvP violence). Bots add nothing to it.
- id 3, studio_ui two-player test. Its server paths are now covered by C02-C17 and C128. What remains for a real second client is client-side knockback and hover seen across two clients, live queue eviction by a real joiner, and two real players launching a queue together with their bots (C128's race run is the Studio stand-in).

ARCHITECTURE COMPLETE