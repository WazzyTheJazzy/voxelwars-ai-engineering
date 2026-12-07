# G6: the VoxelWars kick-off prompt

Supplied by me on 2026-12-06 with the Gemini links. See [`README.md`](README.md) for what is and is not checkable about it.

```text
Act as a Senior Roblox Systems Architect and Lead Luau Engineer specializing in high-performance voxel engines, PvP physics, and scalable minigame frameworks.

You are tasked with generating the production-ready code foundation and system architecture for a Roblox-based Minecraft clone built specifically to host fast-paced, Hypixel-style minigames (e.g., BedWars, SkyWars). 

Generate a complete, fully functional blueprint and well-documented, clean Luau implementation covering all required client, server, and shared modules.

---

### SYSTEM ARCHITECTURE & FILE TREE
Organize the codebase adhering strictly to Roblox best practices:
- ReplicatedStorage/
  - Modules/ (GameConfig, ShopData, ScoreboardData)
  - Remotes/ (BlockEvent, ShopPurchaseEvent, StateChangeEvent)
- ServerScriptService/
  - Systems/ (GameManager, VoxelServer, ShopServer)
- StarterPlayer/StarterPlayerScripts/
  - Controllers/ (VoxelClient, UIController, ScoreboardClient)
- StarterGui/
  - MinigameHUD/ (ScoreboardFrame, HotbarFrame, TitleOverlayFrame, ShopFrame)

---

### 1. GAME STATE MACHINE & MATCH MANAGER (`ServerScriptService/GameManager`)
Implement a robust, event-driven state machine managing match lifecycles:
- **States:** `Lobby` -> `Countdown` -> `InGame` -> `SuddenDeath` -> `GameEnded` -> `Cleanup/Reset`.
- **Logic:**
  - Minimum player threshold before starting `Countdown`.
  - Balanced team assignment algorithm (e.g., Red, Blue, Green, Yellow).
  - Player kill/death tracking, respawn rules (bed active vs. bed destroyed state), and win condition evaluation.
  - Broadcast state shifts to clients via `RemoteEvents`.

---

### 2. VOXEL BLOCK INTERACTION SYSTEM (`Client/Server`)
Implement a lag-compensated block placement and breaking network loop:
- **Client Side (`VoxelClient`):** Raycasts from mouse pointer/camera (max 6 studs reach), draws a block wireframe highlight on the targeted grid position, and detects mouse inputs (LMB to break, RMB to place).
- **Server Side (`VoxelServer`):** Listens to `BlockEvent`. Validates player distance, raycast validity, rate limits, and inventory availability before spawning or destroying the block in a workspace VoxelFolder. Replicates changes to all clients seamlessly.

---

### 3. HYPIXEL-STYLE SIDEBAR SCOREBOARD & HUD (`StarterGui` + `UIController`)
- **Scoreboard System:** A dynamic right-hand UI sidebar (`ScoreboardFrame`) driven by local state updates.
  - Formats headers, map name, match timer (MM:SS), team status indicators (e.g., `Red: ✔`, `Blue: ✘`), player kill counts, and coin/currency balances.
  - Must update efficiently without causing UI layout flickering or re-rendering entire frames unnecessarily.
- **Center Screen Title Overlay:** Handles banner notifications ("BED DESTROYED!", "VICTORY!", "Game starting in 5...") with smooth fade-in/fade-out animations using `TweenService`.

---

### 4. BEDWARS/SKYWARS SHOP SYSTEM (`ReplicatedStorage/ShopData` + `ShopServer`)
- **Shop Data Module (`ShopData`):** A nested dictionary defining item categories (Blocks, Weapons, Armor, Utility), prices, item IDs, and currency types (Iron, Gold, Diamond).
- **Server Purchase Validator (`ShopServer`):** Receives purchase requests via `ShopPurchaseEvent`. Verifies player currency in inventory, deducts exact currency costs, and awards the tool/item to the player's `Backpack`. Rejects invalid or exploited transaction requests safely.

---

### OUTPUT REQUIREMENTS:
1. Provide the complete **Directory & Service Structure**.
2. Provide complete, fully written, production-ready **Luau scripts** for:
   - `GameManager` (Server match state loop)
   - `ShopData` & `ShopServer` (Data schema + purchase validation)
   - `VoxelClient` & `VoxelServer` (Block raycasting, placement, and server verification)
   - `ScoreboardClient` (Flicker-free sidebar UI updater)
3. Ensure strict Luau type annotations (`--!strict`) and clear code comments throughout.
```
