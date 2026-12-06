# VoxelWars hub, meta systems, assets and UI

## Context
VoxelWars has a working core: six modes in one place, concurrent arenas, bots, reviewed and play-tested. The lobby is a bare code-built island (`LobbyService.buildLobby`, `Workspace.Lobby` at (0,200,0)), the UI is code-built text on Offset sizes with no images, and the only saved data is Wins/Kills (`StatsService` schema v1). Aiden wants the hub and UI to match his reference screenshots closely (a Roblox voxel PvP game: autumn island lobby with Classes hall, Shop stall, Upgrades stall, Locker, Crates, Index, leaderboard boards with #1 podium statues; pixel-font HUD with left/right icon buttons, gold/emerald/level bottom-left, class panel + big PLAY bottom-centre). Chosen for v1: **Shop + Upgrades + Classes, Locker + Crates, Leaderboards + Index** (no quests/playtime yet). Meshy: **few hero props + icons** (221 credits).

## Decision: one place, not a portal per minigame
Keep every mode in the single place, with matches in their own arenas (as now).
- **Why:** with launch-day player counts, one server's queues plus bot fill start matches at once; a multi-place universe splits players across servers and needs cross-server matchmaking (MemoryStoreService queues, reserved servers), and teleports cost 5-15 s each way and don't run in Studio, which would cut out the bot harness and MCP play tests that verify the game today. Hold Fast's reserved-harbor design (`T-Interactive/docs/decisions.md`:316-335) shows the cost of that path.
- **Seam kept for later:** the mode contract in `MatchService` already isolates each mode. When a mode needs its own servers (CCU or memory), it moves to a sibling place in the same universe behind a teleport, without a rewrite. The trigger and design go to `next_planned`, not this build.

## Approach (pipeline, in order)
1. **Direction board** — experience-designer `board` mode, one direction modelled closely on the screenshots (palette, pixel font = Arcade, panel/button style, HUD layout, hub map top-down with every station), rendered for phone and desktop. Published privately; Aiden approves before anything is built. Originality note on the board: close in feel and layout, but our own names, logo, item names and icons (no copied branding or text from the reference game).
2. **Architecture** — roblox-architect TYPE B (hub expansion) from the current mirror:
   - Hub world layout (zones, positions in studs): Shop stall, Upgrades stall, Classes hall with a mannequin per class, Locker booth, Crates altar, Index booth, three leaderboard boards with #1 podium statues, spawn + PLAY area, decor (autumn trees, lamps, pumpkins). Part budget.
   - **Profile schema v2** (StatsService migration v1→v2, schema-guard S0-S3): persistent Gold (earned per match: participation, kill, win; bots excluded), Emeralds (premium), account XP/level, owned classes + equipped class, upgrade levels, owned cosmetics + equipped per slot, index discoveries, crate pity, best streak / fastest win.
   - **Classes**: kits applied by `Kit`/`InventoryService` at spawn per mode (e.g. Warrior free, Archer, Trapper, Bomber, Ghost, a premium one); unlock by Gold/Emeralds.
   - **Upgrades**: permanent Gold-bought levels (starting gear tier, armour, etc.), every value a Config row.
   - **Locker**: 7 slots (Head, Name Color, Title, Frame, Kill Message, Drop Trail, Cape), applied server-side and visible to others.
   - **Crates**: Wood (Gold) and Emerald crates, rarity tiers, odds shown in the UI, pity, PolicyService `ArePaidRandomItemsRestricted` fail-closed for paid crates, idempotent ledger; Emerald packs as developer products granted only in `ProcessReceipt`, shipped disabled until Aiden prices them.
   - **Index**: collection view of classes/cosmetics with discovered state.
   - **Leaderboards**: OrderedDataStore boards (Top Kills, Best Streak, Fastest Win), refreshed on a budget, #1 statue via `Players:CreateHumanoidModelFromUserId`.
   - Remotes table with validation, Config rows, build order, PLAY-TEST WALKTHROUGH (extend the bot harness with meta checks: gold earned per match, upgrade purchase, crate roll with odds, class kit applied, cosmetic equipped).
3. **Assets**
   - **World and most props:** code-built voxels with the existing studio library (`T-Interactive/shared-assets/voxel/lib/voxlib.mjs`, rules in its README) placed by world-builder replay chunks (`games/voxelwars/world/*.luau`, like Giant Pumpkin).
   - **Meshy spike first (≤35 credits):** one hero prop (wood crate) image-to-3D/text-to-3D, then prove the route into Roblox (GLB → mesh asset via the vendored MeshyRobloxBridge or Open Cloud upload) and that it reads as voxel next to the island. Only if it passes: 2-3 more (Emerald crate, shopkeeper/mascot). Each Meshy call confirmed with Aiden first (model + cost), per the Meshy rules.
   - **Icons:** free voxel renders first (`games/giant-pumpkin/tools/portraits.py` pattern) for classes, currencies and buttons; Meshy text-to-image (nano-banana, 3 credits each) only for icons voxels can't draw well (capes, trails, kill-message badges). Budget kept so the total stays under 221.
   - Upload with Studio MCP `upload_image`; ids recorded in `games/voxelwars/art/uploaded.json`, allow-listed in `content/assets.json` (content-lint C3), each checked with `ContentProvider:PreloadAsync`.
4. **Build** — experience-designer `build` (GUI tree + FX templates, replay chunks in `games/voxelwars/ui/`, all Scale + UISizeConstraint ≥44 px, replacing the Offset HUD), world-builder (hub zones), luau-scripter (services above + wiring the new UI to existing Hud/Hotbar), in parallel where files don't overlap.
5. **Verify** — mirror + `mirror-gate`; luau-reviewer (hand-audit remotes until buglist #21 is fixed); ui-designer pass; roblox-playtester; bot harness C01-C19 regression + new meta checks in one session; experience-designer `look` against the board using play screenshots; commit + push each stage.

## Files touched (representative)
- New services under `ServerScriptService/Server/Services/` (Profile/Currency, Class, Upgrade, Cosmetic, Crate, Index, Leaderboard); `StatsService.luau` (schema v2 + migration); `Kit.luau`, `InventoryService.luau`, `MatchService.luau` (gold on match end, bots excluded); `LobbyService.luau` (hub replaces `buildLobby`); `Shared/Config.luau` (all tunables, odds tables); `Controllers/Hud.luau`, `UI.luau` (new HUD); `games/voxelwars/{architecture.md, world/, ui/, art/, content/assets.json, foreman.json}`.

## Aiden's gates (written to state.json)
- Board approval before build. Each Meshy spend (model + credits). Prices for Emerald packs and any Robux item (`pricing`). Questionnaire update for paid random items + PvP. Saving/publishing the place (`studio_ui`). Originality: a close match to an existing Roblox game is his call; the architect will still record the check.

## Verification
- `mirror-gate` PASS; reviewer PASS; playtester PASS.
- One play session: harness C01-C19 still 19/0, plus new checks (gold credited after a real match and not to bots; schema v1 profile migrates to v2 without loss; upgrade and class purchase deduct correctly and apply at spawn; crate roll matches shown odds over N rolls and respects PolicyService; cosmetic visible on the character; leaderboard writes and statue appears).
- Visual: screenshots of hub stations and every modal at phone and desktop sizes compared with the board (experience-designer `look`).
