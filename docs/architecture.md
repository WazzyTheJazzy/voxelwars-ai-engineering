# VoxelWars: system architecture and design decisions

This is the summary. The full blueprints, as the architect agent wrote them, are in
`architecture/` (nine documents, one per major area). Paths under `src/` are the game's scripts.

## 1. Technology

| Layer | Choice |
|---|---|
| Platform | Roblox (one place, one universe) |
| Language | Luau with `--!strict` on every script |
| Build surface | Roblox Studio, driven through the Roblox Studio MCP server |
| Source control | Git. Studio is the source of truth; every script is dumped, hash-checked and committed as a file (the "mirror") |
| Persistence | Roblox DataStore, one profile per player, schema version 4 |
| Static checks | Foreman `mirror-gate` (custom Node tool), Selene, StyLua |
| Art | Blender scripts for models and animation clips; Python scripts for icons and texture sheets |

## 2. Shape of the system

```
                     ReplicatedStorage/Shared  (28 modules)
                     Config, MetaConfig, Theme, Net, Blocks, AnimationData
                              ^                    ^
                              |                    |
   Server (60 modules)        |                    |        Client (57 modules)
   Main.server                |                    |        ClientMain.client
     Services (37)            |                    |          Controllers (55)
       Match, Queue, Lobby    |   43 RemoteEvents  |            HUD, menus, input,
       Voxel, Combat, Bow     +<--- Net.luau ----->+            camera, animation,
       Stats (saved profile)        Domain_Action               audio, cosmetics
       Receipt, PolicyGate, Store
       Crate, Class, Upgrade ...
     Modes (7)   BedWars, SkyWars, Duels, TNTRun, Spleef, MurderMystery, Training
     Bots (11)   one brain per mode, shared navigation
     Participant (a Player or a Bot)
     RateLimiter

   ServerStorage/VoxelTest (21 harnesses, Studio only)
```

Counted in `src/` on 2026-12-06: 166 scripts, 159,272 lines. Shared 35,275; server 23,636; client
55,667; test harnesses 44,694. With the eight client probe modules (18,998 lines), about 40% of the
code is test code.

## 3. Server

`src/ServerScriptService/Server/Main.server.luau` requires each service and calls `Init` in a fixed
order, then loads the test harnesses only when running in Studio.

- **Match core:** `MatchService`, `QueueService`, `LobbyService`, `VoxelService` (the block grid),
  `CombatService`, `BowService`, `ExplosionService`, `FallService`, `InventoryService`,
  `ShopService`, and one module per mode under `Modes/`.
- **Account:** `StatsService` owns the saved profile. `RewardService`, `ClassService`,
  `UpgradeService`, `CosmeticService`, `CrateService`, `StoreService`, `ClassKitService`,
  `PassService`, `ReceiptService`, `PolicyGate`, `IndexService`, `LeaderboardService` sit on it.
- **Participant:** a match participant is either a real `Player` or a server-owned `Bot`. Game
  rules are written against `Participant`, never against `Player`.
- **Events:** `MatchEvents` is a small event bus so sound and effects listen to the game without
  the game knowing about them.

## 4. Client

`ClientMain.client.luau` starts one ModuleScript per concern in `Controllers/`: HUD (`Hud`,
`MatchHud`, `Hotbar`), menus (`MetaUI`, `UIKit`, `ItemShop`, `Rewards`), input (`Interact`,
`Stance`, `TouchActions`, `PhoneLayout`), camera and view model, `AnimationPlayer`, eight audio
modules, and cosmetics (`Wardrobe`, `WardrobeStage`, `CosmeticFx`, `ChestCutscene`). The client
draws and asks. It decides nothing that is saved or scored.

## 5. Remotes

All RemoteEvents are made in one module, `src/ReplicatedStorage/Shared/Net.luau`, and named
`Domain_Action` (`Queue_Request`, `Combat_Attack`, `Crate_Open`). Its header documents each remote
and its payload: 28 base remotes, 13 more for the polish features, 2 more for kit art.

Every handler follows the same order:

1. `RateLimiter.Guard(player, key, needsLoaded, needsHub)`: the per-remote minimum gap, the player
   is still in the game, the profile is loaded, the player is not in a match.
2. Type and size checks on every argument (string length, `Vector3`, NaN).
3. The rule itself, on server state: reach, line of sight, cooldown, funds, ownership.

Remotes that only go from server to client have no server listener, so a client firing one reaches
nothing. Details and examples are in `security.md`.

## 6. Data

`StatsService.luau` is the only module that reads or writes the DataStore.

- **Record:** Wins, Kills, HubGold, Gems, Xp, Owned (classes, cosmetics), Equipped (15 slots),
  Upgrades, Pity, Index, WinBonus, Daily, a Receipts ledger, a session Lock.
- **Writes are operations** (Add, Own, Max, Min, Set, Season), never a whole-profile overwrite. A
  save is one `UpdateAsync` that replays the queued operations over the stored record.
- **Session lock** `{ JobId, At }` stops two servers spending from the same profile.
- **Migrations:** v1 to v2 adds the hub fields; v2 to v3 adds three look slots; v3 to v4 adds four
  cosmetic slots. Each was proven on a real stored save before its release.
- **Studio uses its own store**, so tests never touch live data.

## 7. Configuration and feature switches

- `Config.luau`: every game tunable. "New content is a row here, not a new system."
- `MetaConfig.luau`: rewards, prices, crate tables, store rows, remote gaps.
- `Theme.luau`: the look. Fonts, colours, motion, effect budgets, asset ids. Data only.
- **Switches.** New work is built behind a switch that is `IS_STUDIO` during development, so a
  publish at any moment ships it switched off. Look switches are in `Theme.luau`
  (`Polish`, `KitArt`, `Wardrobe`, and two more). Gameplay switches are in `Config.luau`
  (`Gameplay`, `Loop`, `Explosives`, `Scale`, `MapFit`). `MapFit` (Release 4 Wave B) is still off.

## 8. World

- The hub is a town about 320 by 290 studs with six walk-in buildings. It is stored in
  `ServerStorage.MapTown` and applied at server start as one all-or-nothing step, so a failed
  dress leaves the old hub whole.
- Arenas are built per match in slots along one axis, 1,401 studs apart. That number is measured:
  at 900 studs a client streamed 2,490 parts of the neighbouring arena; at 1,400 it streams none.
- A per-frame build budget (`BuildBudget`, 4 ms) spreads arena building across frames. It exists
  because a load test showed nine arenas starting together froze the server for 935 ms.
- GUI and world are not scripts, so they are kept as replay chunks in `../studio-build/ui/` and
  `../studio-build/world/`. Running the chunks in order rebuilds them.

## 9. UI and UX design

**How it was planned.** A dedicated agent, `experience-designer`, works in three modes. `board`
makes an HTML direction board (sized for a phone) and an experience spec. `build` makes the GUI
structure in Studio. `look` judges ordered screenshots against the board and returns a punch list.
Aiden approved boards before anything was built, often choosing between two directions.

**The contract.** The designer builds GUI objects with stable names; the scripter wires them. The
contracts are in `../studio-build/ui/CONTRACT-*.md`.

**Phone layout** is checked by measurement, not by eye: `99-mobile-check.luau` computes how much of
the screen the HUD covers and fails over the budget. The budget was written after Aiden's phone
showed the first layout was unusable (prompt P094).

| Decision | Reason on record |
|---|---|
| Price text is white with a black outline | Aiden: gold and emerald numbers were "impossible to read" (P014) |
| Glossy cartoon look, with a lint chunk that bans the old pixel fonts | Aiden's reference screenshots (P034); the lint chunk keeps a later pass from mixing the two looks |
| 3D item icons; a chest opens in a cutscene with the player's own character | P036 |
| First person in matches | Aiden asked for it in his first play notes (P039) |
| Hold-to-draw bow | P044: the first design behaved like a crossbow |
| A dressing room, not a small preview frame | P095: the Locker looked low quality and hid cosmetics |
| Flat wardrobe cards, only the selected one in 3D | The 3D version measured 160 MB against a 150 MB cap |
| Odds shown on the card before a chest is opened | Standing content rule: odds always shown |
| Motion and sound values kept as data | So Aiden can change a number after feeling it |

## 10. The main design decisions

| Decision | Alternatives considered | Why |
|---|---|---|
| One place for all modes | A place per mode with teleports | Teleports cost 5 to 15 s and cannot be tested in Studio |
| Bots are server-owned `Participant`s | Client-simulated or scripted dummies | A bot's hit goes through the same checks as a player's, so bots cannot cheat and test real rules |
| Studio is the source of truth, mirrored to git | A file-first project synced into Studio | The agents work in Studio through the MCP; the mirror gives every edit a diff and a history |
| Operation-based saves | Whole-profile `SetAsync` | The first build's `SetAsync` was a HIGH review finding: last writer wins across servers |
| Everything behind a switch | Branches | A Roblox place cannot be branched; the owner may publish at any time |
| Test harnesses live in the place | Tests outside Roblox | The rules depend on the engine (physics, replication); harnesses call the real services |
| Blocky islands with modelled decor on top | Fully modelled islands | Aiden rejected the modelled islands on sight (P067) |

## 11. The full blueprints

| File | Area |
|---|---|
| `architecture/architecture.md` | Bots and the match core |
| `architecture/architecture-hub.md` | Hub, account, economy, content label, retention |
| `architecture/architecture-fidelity.md` | Character rig, animation, materials |
| `architecture/architecture-town.md` | Hub v3, the town |
| `architecture/architecture-vault.md` | The chest room |
| `architecture/architecture-arenas.md` | Arena decor |
| `architecture/architecture-gear.md` | Class gear |
| `architecture/architecture-wardrobe.md` | Dressing room and wearables |
| `architecture/architecture-kit.md` | Class Kits |
