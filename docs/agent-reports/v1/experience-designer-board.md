=== EXPERIENCE REPORT ===
Run: voxelwars v1, hub board 1
Studio: none (board) (place "VoxelWars", placeId 102398406188704, read-only; not opened this run)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md (bots) plus src-mirror Hud.luau, UI.luau, Hotbar.luau, LobbyService.luau
Mode: board

SUMMARY: One direction, a close match to the reference lobby: an autumn voxel island with walk-up stalls (Classes hall, Shop,
Upgrades, Locker, Crates, Index, Training, three leaderboards with #1 statues, a plaza Arena Portal) and the reference HUD
layout (left 2x2, right Shop/Crates, wallet, class strip, big PLAY), rebuilt Scale-first for 844x390. What hurts today: a
flat slab lobby, Offset text HUD with no pictures, and no progression a player keeps between matches.

BOARD:
- File: T-Interactive/games/voxelwars/art/board-hub/index.html   Frames: 22   Directions: single (plus a golden hour / bright noon light toggle)
- Supporting files to publish with it: renders/HubIsland.png, ShopStall.png, ClassesHall.png, CrateStage.png, Leaderboard.png, AutumnCorner.png (all under 100 KB)
- Tokens: 21 swatches (UI slate, gold, emerald, play, badge, six panel title colours, five rarities, three world colours), type (Enum.Font.Arcade stand-in), parts demo (HUD button with badge, buttons, rarity labels, locked item)
- Hub map: top-down SVG with every station, spawn and the spawn-to-portal flow, plus the isometric island render
- Station renders: Shop stall, Classes hall, crate stage, leaderboard with podium, autumn corner (code-built voxels)
- Lobby HUD phone 844x390: wallet row under the top band, left 2x2, right column with badges, goal chip, class strip, PLAY; Roblox top bar, thumbstick and jump ghosted
- Lobby HUD desktop 1280x720: reference layout, wallet stacked bottom-left
- First 60 s storyboard: 0 s spawn and pulsing PLAY, 10 s mode picker, 30 s countdown in the arena, 60 s back with gold, LV 2 and a new goal
- Mode picker: six mode cards with players, round length, queued count or "bots fill in"
- Classes: 8 sample classes with kits and unlock path
- Locker: all 7 tabs clickable in the mock (Head, Name Color, Title, Frame, Kill Message, Drop Trail, Cape), "Seen by others" preview per tab
- Upgrades: 6 permanent boosts with pips and next effect in words
- Shop: featured cape for emeralds, 4 emerald packs with Robux price, no timers
- Crates: Wood (gold) and Emerald cards with full odds tables before the button, duplicate refund line, PolicyService note
- Crate opening: 4 timed frames (0.0, 0.6, 1.4, 2.0 s)
- Index: page tabs with found/total, page reward, found vs missing grid
- In-match HUD phone and desktop: armour row, hearts, XP bar, hotbar, top-right info panel with a real Lobby button, kill feed
- Sound and motion kit table (15 moments), six open questions, what stays the same

DIRECTIONS:
- Single "Autumn Island": the reference game's lobby and HUD layout, our own names and voxel art, phone-safe. Trade-off: close imitation of layout is a deliberate choice by Aiden; originality lives in names, art, modes and the portal.
- Toggle "Light": golden hour (warm sky, default) or bright noon. Trade-off: golden hour reads cosier and matches the autumn trees; noon is brighter on small phones.

CHOICES FOR AIDEN:
- Approve the single direction: yes | changes
- Hub light: golden hour | bright noon
- Head slot: hats on your own avatar (board) | forced blocky avatar with hair and eyes like the reference
- Fastest Win board: fastest Duels win, 30 days (board) | another measure
- Training yard: world-only dummies (board) | cut
- Class list: 8 samples on the board | architect proposes the real list

SPEC: T-Interactive/games/voxelwars/art/board-hub/experience-spec.md

PRINCIPLES CHECK:
- 1 World first: PASS — every station is a walk-up stall with a ProximityPrompt; the plaza portal is the world version of PLAY; leaderboards and Training are world only. Panels exist only for real lists.
- 2 Show, don't tell: PASS — every item, class, crate and mode carries its icon; rarity is colour plus word; the Locker previews each slot "Seen by others". Icons on the board are pixel stand-ins; real icons come from voxel renders.
- 3 Every action answers back: PASS — the kit table gives a sound key and motion token to open, close, tab, equip, buy, deny, earn, level, queue, countdown, hit, kill, bed broken, crate open and win.
- 4 One clear goal: PASS — one GoalChip in the reference's "Jump down to fight" slot with a five-step goal ladder; first-session onboarding is a pulsing PLAY and the camera facing the portal, no text strip.
- 5 The fair is alive: RISK — leaves, lamps, turning statues, a waving shopkeeper and ambience are specified, but the hub has no wandering NPCs; with few players online it could feel empty. Bots in the hub would fix it and need an architect call.
- 6 Players' words: PASS — gold, emeralds, LV, "2 players", "~3 min", "+10% gold per win", "Healing starts 1 s sooner" (seconds used only as a felt duration). One clash flagged: "gold" means hub currency and the Bed Wars ingot; separated by place and attribute name (open question 4).
- 7 Phone first: PASS — top 58 px empty, PLAY ends at x 532 (clear of the jump zone), wallet moved off the thumbstick corner on touch, 52 px HUD buttons, 44 px Lobby button in a match, touch controls switched off while a panel is open; mocks drawn at 844x390 to scale.
- 8 Calm, kind and honest: PASS — odds on every crate card before the button, Emerald Crate behind PolicyService failing closed, no countdowns or "last chance", close button as visible as buy, badges only for actionable things, no skulls (kill messages use a speech bubble).
- 9 Test hooks never shape the UI: PASS — stable Names and server attributes listed in spec sections 3-6 and 9; no visible text is a hook.

HANDOFF:
- none (board)

ISSUES:
- #1 [HIGH]: Hub gold would collide with the Bed Wars "Gold" attribute
  Location: ServerScriptService.Server.Services.LobbyService RESET_ATTRIBUTES; ShopService Participant attributes
  Expected: hub currency stored under its own attribute (spec proposes HubGold)   Actual: "Gold" is reset on every return to lobby
  Impact: a hub wallet on "Gold" would be wiped each time a player leaves a match
  Fix: architect — name the hub currency attributes HubGold and Emeralds-in-profile (not the match Emerald resource either) in the hub blueprint
- #2 [MEDIUM]: Match resource "Emerald" also shares a name with the premium currency
  Location: Config Modes.BedWars shop Currency = "Emerald"; Hotbar CURRENCIES
  Expected: one meaning per word on screen   Actual: Bed Wars emeralds and premium emeralds
  Impact: players may think match emeralds can be spent in the hub
  Fix: architect — decide (open question 4); the board keeps match resources on the in-match InfoPanel only
- #3 [MEDIUM]: Today's HUD is Offset-sized and will overflow at 844x390
  Location: StarterPlayer.StarterPlayerScripts.Controllers.Hud (Scoreboard 220 px, feed 420 px), Hotbar SLOT_SIZE 52
  Expected: Scale sizing with UISizeConstraint, 44 px targets   Actual: fixed pixel sizes
  Impact: overlaps the jump button and top bar on phones
  Fix: experience-designer (build) builds HubHud, HubPanels, Moments, MatchHud; luau-scripter rewires Hud.luau and Hotbar.luau to them
- #4 [LOW]: The hub has no ambient people
  Location: hub world plan
  Expected: the hub feels alive with few players   Actual: only the shopkeeper moves
  Impact: an empty-feeling lobby at low player counts
  Fix: architect — consider 2-3 idle bots in the hub using the existing bot runtime (cosmetic only)

WAITING ON AIDEN:
- pricing: every price on the board (class prices, crate prices, emerald packs R$ 49 / 99 / 229 / 499, upgrade costs, duplicate refunds) and every odds row are examples; real values become Balance rows only after Aiden sets them.
- questionnaire: Emerald Crate is a paid random item (odds shown, PolicyService gate); it must be declared in the maturity questionnaire alongside the PvP entry already open (state id 1).

REVISION 2 (2026-10-29, Aiden's block-texture change and the architect's revision 3 amendment):
- Textures: 63 original 16x16 textures drawn in code (tools/textures/make_textures.py), 512 px nearest-neighbour copies in art/textures/512/. The 21 v1 assets (20 VW_* variants plus GrassTop) are listed in art/textures/manifest.json. Wool, Bed and Leaves are drawn pale for Part.Color tinting. The other 42 are on the board marked "later".
- Board: new "Block textures" section with a texture wall, the v1 grid, tint demos, the later options and two textured close-ups (hub corner, Bed Wars home island) from tools/textures/render_textured.py. The flat island and station renders are unchanged: they are 1-stud concepts, not 3-stud blocks.
- Spec: section 8b covers MaterialVariant per block (StudsPerTile 3, Regular, BaseMaterial = the block's current Material), a Blocks.luau MaterialVariant field, the tint check, the upload path, and the per-face decision (side variant plus one Top Texture).
- apply-materials.luau has not been written; that is build step T3.

READY FOR REVIEW
