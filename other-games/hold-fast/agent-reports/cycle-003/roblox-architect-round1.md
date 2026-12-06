# Hold Fast — Architecture Document
Cycle: 3 | Studio: 82314721-60c8-4931-bbb0-8aab7da281e5 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-003/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: Voxel re-spec of Hold Fast. Aiden decided on 2026-09-24 that every T-Interactive game is voxel (T-Interactive/docs/decisions.md; art direction and kit in T-Interactive/shared-assets/voxel/README.md; your agent file's design rules now include it). Revise the whole architecture so every visible object is a voxel model: map each World Layout object and the Sloop template to its model in T-Interactive/shared-assets/voxel/models/hold-fast/ (see the table below), give each placement's pivot CFrame, and list what remains to author with size and grid (for example treasure-isle pieces, M3 dolphin and turtle figureheads and the figurehead display, M2 cannons, gangplanks and berth signs, and a terrain policy: Roblox Terrain is smooth, so decide what stays Terrain (water) and what becomes grid-aligned voxel parts, such as beach, rocks and cove arms). Drop every generated mesh (wheel, anchor, gull figurehead, barrel, crate, dolphin, turtle) in favour of voxel models. Re-derive the Part Budget from the models' part counts: 210 per ship at runtime (x4 berths in M1, and the later peaks); the pier as PierSection tiles (20 each); union mode for static decor is available and verified in Studio (it fuses each named part into one UnionOperation and keeps colours; decide where to use it; walkable floors stay Parts). Update the scripts the voxel models change: ShipRegistry.spawnFor (HullBody is now a Model of 78 Parts: density on its BaseParts, Massless on every other BasePart, RootWeld on all 210 Parts, a Model target resolved through GetPivot), ShipVisuals (SailFull, SailHalf and SailFurled are single Parts; AnchorRaised and AnchorDropped are Models, so set Transparency on their descendants), LoadoutService (HullStripe* and MastFlag are single Parts; SailPatterns recolour the sail Parts; figurehead swaps become voxel models). Settle the kit critics' notes: the Bollard model's root and its core part are both named Bollard (BerthN.Bollard is ambiguous); the hut's Counter versus the M3 ShipwrightCounter; the Lighthouse gallery is only 1 stud wide at the corners (decide walkable or not); chest lids need a hinge pivot for an opening animation; the LampPost Lamp centre sits 6.0 studs above its base versus the 6.6 lamp-light height; the Buoy lamp is now a 2-stud cube; the Bollard is 3x3x3, not 2x2x2. Keep every gameplay rule, remote, config row, data schema, tag and walkthrough step unless voxel forces a change, and add a short 'Voxel re-spec (cycle 3)' changelog section saying what changed and why. Studio target: the HOLD FAST place (placeId 111785691949117, universe 10767863521, published by user 45671162). It holds only Baseplate, SpawnLocation and Workspace.VoxelShowcase (a temporary review lineup: 13 models, 663 parts, attribute Temporary). Update Build Order step 0 accordingly. Return the full UPDATED document (TYPE B shape: everything that exists plus these changes, one source of truth, never a delta); the Game Master saves it verbatim over gamemaster/architecture.md.
Task type: B | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
HOOK: Your ship is your base and nobody can ever take it, but the treasure in your hold is fair game until you sail it home and bank it.
ORIGINALITY CHECK: PASS
Originality source: online (roblox.com, games.roblox.com)
CONTENT LABEL TARGET: Minimal
KITS USED: none (no code kit); art from the studio voxel kit T-Interactive/shared-assets/voxel (VoxelBuilder.luau, models/hold-fast)
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 0 built for Hold Fast; the place holds 665 temporary parts that Build Order step 0 removes)

## Core Concept
You build up one ship like a tycoon base in a safe harbor. You sail it yourself and fill its open cargo racks with treasure.
- Anything built onto the ship is permanent.
- Cargo is only safe once you bank it at an outpost.
- The genre gives us a steerable ship, crews and ship-vs-ship fights.
- The hook adds a steal layer that can only take what is in your hold. A player can always lower the risk by banking early, and nobody can ever steal the ship itself (the base).

Everything in the world is a chunky voxel toy. This is the studio art direction since 2026-09-24. The sloop reads from 100 studs, and a chest shows its tier by the size of its lid.

**Note for the Game Master:** this cycle targets the HOLD FAST place (placeId 111785691949117, universe 10767863521). The place holds only three things: `Baseplate`, `SpawnLocation`, and the temporary `Workspace.VoxelShowcase` (13 models, 663 parts, attribute `Temporary`). Build Order step 0 clears them. Nothing from the cycle-1 smoke place is in this place, so the old path-collision cleanup is gone.

## Voxel re-spec (cycle 3)
What changed and why. Everything else is carried from cycle 2 unchanged.

**Art direction (Aiden, 2026-09-24):**
- Every visible object is now a voxel model from `T-Interactive/shared-assets/voxel/models/hold-fast/`, or a box spec given in this document.
- All 10 planned generated meshes are dropped: wheel, anchor, gull, barrel, crate, cannon, dolphin, turtle, palm and chest.
- Materials are SmoothPlastic in the palette colours. Neon is used only for lights.

**Terrain policy.** Roblox Terrain is smooth, so only the sea water stays Terrain. The seabed, beach, shore steps and cove arms become grid-aligned Parts in a new zone, `Workspace.Map.Shore`. The later isles are stepped voxel tiers.

**The Sloop** goes from 42 primitive parts to 177 BaseParts:
- The voxel model has 210 Parts.
- Six decor named parts are fused by union (Bowsprit, Figurehead, HelmWheel, Capstan, AnchorRaised, AnchorDropped). That brings the voxel count to 172.
- The world-builder adds 5 functional parts.
- HullBody, Rails, Quarterdeck and other named parts are now Models. The new shared module `ReplicatedStorage.Shared.VoxelParts` resolves BaseParts, visibility, colour, pivots and the owning ship. ShipRegistry, ShipVisuals, DeckFollow and LoadoutService use it.

**Pier and shore:**
- The pier was one 123-stud Part. It is now 12 `PierSection` tiles of 20 Parts each, 240 Parts in total.
- The shore starts at z 244, 3 studs clear of the Berth 1/2 rudder, which ends at z 241. The old Terrain beach overlapped the moored ship's rudder by 1 stud.
- The pier meets the beach over `BeachUnderPier`, which avoids z-fighting between coplanar tops.

**The critics' notes, settled:**
- **Bollard.** The Bollard and Gangplank models are flattened into `BerthN`, so `BerthN.Bollard` and `BerthN.Gangplank` are single tagged Parts.
- **Bollard size.** It is 3x3x3 with its pivot on the pier top at y 4. The core `Bollard` part is still centred at y 5, so the prompt does not move.
- **Counter.** The hut's `Counter` IS the M3 shipwright counter. No `ShipwrightCounter` part exists.
- **Lighthouse gallery.** It is not walkable, and nothing gives access to it. The lamp stays still; the SpotLight turns on an Attachment instead, because the 4x4 lamp box would clip the frame posts if it rotated.
- **Chest lids.** They hinge on a `LidMotor` Motor6D at the back top edge of the base.
- **LampPost.** Lights sit in `Lamp`, 6.0 studs above the base, so the harbor lights are at world y 10.0 instead of 10.6.
- **Buoy lamp.** It is a 2-stud Neon cube centred 4.5 studs up.

**Unions.** Static decor is built in union mode: barrels, crates, lighthouse, buoy floats, lamp frames, bollard trim, boulders and flags. Walkable floors stay Parts. The hut's walls become one non-colliding union plus 3 invisible colliders (120 parts down to 19).

**Budget.** The budget rises from 2000 to 2800. `Server.OpenSeaMaxShips` [M5] drops from 8 to 6. With 8 player ships and 2 AI ships, the M5 peak would be 3,037 parts, over the 3,000 hard limit. The server-size proposal changes to 12 players / 6 ships (studio_ui gate below).

**Fixes found on the way:**
- `Wake` moves to `HullRoot.WakeAttachment`, because the old emitter sat inside the hull.
- `BoardPoint` moves to (0,8.5,5), because the mast occupies z -3..-1.
- The ladders span y -7..5, flush with the deck.
- The gangplanks are 9 wide, so they overlap 3 studs at both ends.
- M4 `CargoRack` and `HoldHatch` move aft, because the old 16-wide rack stuck through the tapered bow. The M2 `BailHatch` moves forward, and M2 re-authors the Rails with gun ports.

**New Balance keys:**
- [M1]: `Ui.LighthouseDegPerSec`, `Ui.LighthouseTiltDeg`, `Ui.FinishBurstCount`.
- [M4]: `Ui.ChestLidOpenDeg`, `Ui.ChestLidOpenSeconds`, `Bank.OpenBeatSeconds`.

**Content row changes** (content only; the saved schema does not change):
- `Figureheads` rows gain `Model`.
- `Flags` rows gain `Color` and `Emblem`, because decals are not allowed on voxel faces.
- `TreasureTypes` rows gain `Model`.

**Kept:** every gameplay rule, remote, validation, other Balance default, the data schema, every tag and every walkthrough step.

## Originality Check
TYPE B brief re-run on 2026-09-24. Figures come from the Roblox games API as playing now / lifetime visits.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Steal An Egg (1,801,159 / 5.07B) | Steal eggs from guardians and from other players' base plots on foot, hatch them, idle income | Nothing on the base can be stolen. Only cargo in transit, only at sea, and banking controls the risk. You steer the base | No "Steal a", no eggs or pets. Icon is a voxel sloop with glowing chests on open racks | Ocean map: cove, buoy course, isles, outposts. No row of base plots |
| Pirate Mayhem (95 / 25.5M; created 2025-06) | Team ship-vs-ship combat with boarding, classes and weapon unlocks | No avatar weapons (Minimal). Progression comes from banked cargo. The ship is a permanent base, with a solo tutorial first | No "Pirate", no class or weapon keywords. Toy voxel art, not battle art | Solo harbor, then open sea with safe outposts. No team arenas |
| Ship. [AGE OF STEEL] (162 / 2.1M; created 2026-05) | Pilot and upgrade a ship, explore, fight pirates and sea creatures | No sea creatures and no fear. Bank-or-risk cargo. Slot sidegrades on one template | Two-word title about holding on. Wooden voxel sloop, not steel warships | Harbor cove with berths and a buoy course. Outposts are banks |
| Build A Boat For Treasure (cycle-2 figures: 14,773 / 5.20B) | Build a boat freely from blocks, float down a linear river, collect gold | Fixed template with slot swaps and no free building. Notch steering. Bank-or-risk and PvP | No "Build a Boat" or "for Treasure". Voxel is our art style, not a building mechanic | Cove plus open sea. No linear stages |
| [UPD] Steal a Boat (cycle-2 figures: 485,188 visits) | Buy boats that earn income at your port, steal rival boats, rebirth | Boats are never stolen. You sail yours, and only voyage cargo is at risk | No "Steal a", no rebirth | Moving ships at sea, not a lineup of static ports |

Carried from cycle 2 unchanged: Pirate Simulator!, Pirate Legends and Tradelands. Arcane Odyssey is checked again today at 447 playing / 155M visits: a naval RPG with magic, which we do not have. "Sea of Thieves" names and art are never used.

Verdict: PASS. The voxel style changes only our icon and thumbnail concept. None of the listed games pairs a self-steered, unstealable base with a bank-or-risk hold, and Roblox blockiness is a platform-wide look, not a clone signal.

## Content Label
Minimal. What we will not put in:
- **No blood and no avatar violence.** The game never changes `Humanoid.Health`. Cannons hit ships only, and cannonball raycasts exclude characters. "Overboard" means swimming, never dying.
- **No fear.** No ghost or skeleton crews, no drowning, no night storms. Sinking is a cartoon settle with bubbles.
- **No gambling look.** No crates, spins or odds displays, and no paid random items. Chests are found free in the world and come in fixed, visible tiers.
- **No romance and no crude humour** (no "booty" jokes).
- **No free-form text or drawing.** Players never name ships: the name plate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
- **No media feed.**
- **Voxel art stays toy-like.** Cannons are chunky voxels with no realistic detail. There are no skulls or crossbones anywhere; the flag emblems are a star and a wave.

PolicyService descriptors Aiden declares: none. There are no paid random items and no paid trading. Stolen cargo is always earned in play and never bought with Robux. Crew melee against avatars stays out unless Aiden opens it; that is a questionnaire gate.

## Kit Composition
Base: none for code; no purchased kit code is reused.

Art comes from the studio voxel kit, `T-Interactive/shared-assets/voxel`:
- `lib/VoxelBuilder.luau` is a build tool. It is installed at `ServerStorage.VoxelKit.VoxelBuilder` only while the world is built, and removed before review.
- `models/hold-fast/*.json` holds 12 models. `src/hold-fast/palette.mjs` holds the colours.

We reuse the *pattern* of the StealAPet/StealAGolem steal flow, not their code: hold-prompt grab, visible carry, drop on hit, victim alert, timed shield with cooldown, online only.

Rewritten: that whole pattern, in M4/M5, with escrow by construction:
- Cargo items live only in server memory.
- An item object has exactly one holder at a time: a ship rack, a carrier or floating loot.
- Banking is the only write to a profile.

This makes the kits' dupe impossible (delivery grants to the thief while skipping removal from the victim's save): the victim's save never contained the item.

Hazards to avoid, from kit-hazards.md:
- no second `ProcessReceipt` (there is exactly one, in M6)
- no custom trade or chat channel
- no `Permissions.UsePermissions` or admin flags
- no PROFILE_KEY-style store renames (the store name is versioned once)
- no unauthorized kit audio (M1 ships no audio)
- no laser doors or kill bricks (the kits set `Health = 0`)
- voxel kit: never hand-edit `models/hold-fast/*.json`; regenerate it from `src/hold-fast/<Name>.mjs`.

## Retention Design
- **First 60 s (bounce).** You spawn on the pier facing north, on a blue voxel mat. Your own voxel sloop is 27 studs ahead with a bouncing arrow over its mast. The gangplank leads aboard, the wheel has a glowing E prompt, and one sail button makes the ship surge forward. The tutorial panel uses an icon per step, so no reading is needed.
- **Visible progress every 30 s.**
  - M1: the tutorial step counter (1/8 to 8/8), buoy lamps turning green, and the speed readout.
  - M4 on: the cargo racks visibly filling and doubloons ticking up at the bank while the chest lids swing open.
  - M3 on: a new hull colour, sail colour or figurehead as soon as you can afford it.
- **D1 return reason.** M4 adds a Daily Chart: a new treasure-isle row each UTC day. A login streak (up to 7 days) puts a Streak Chest in your hold on the first voyage. It starts unbanked, so it also teaches the bank decision. Your loadout persists from M3.
- **Weekly live-ops slot.** Saturday is a "Golden Tide" row from `Content.TideEvents`: a chest value multiplier plus an earnable Star flag. The row rotates weekly as config content, not code. From M5, Tuesday is "Convoy Day": AI merchant ships carrying cargo.

## Core Loop
The full game loop, step by step:
1. **Customize in the harbor** (M3). You feel ownership. The server checks that the slot option is owned.
2. **Sail out.** You feel mastery of the notches. The server computes all motion from the notches.
3. **Find chests** on isles, AI ships and floating loot (M4). You feel discovery. The server checks the prompt distance and that you carry nothing.
4. **Stow in the hold.** Visible racks mean greed and exposure. The server checks that it is your own ship and that a rack slot is free.
5. **Choose:** bank now at an outpost (safe), or keep going for more (risk of a raid or a sinking). The tension is the point.
6. **Bank.** Doubloons are written in one DataStore update, the only persistence write. The lids then swing open as a visual beat.
7. **Spend** on sidegrades and cosmetics, then repeat.

M5 adds a steal branch: ship vs ship, splash to make carriers drop, grab from racks. Every softener applies.

M1 loop (the tutorial): board, take the helm, raise the anchor and set sail, steer through buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. TutorialService checks every step on the server.

## Service Architecture
```
ServerScriptService
  Main                      (Script) [M1]         boot, collision groups, Workspace.Ships, player lifecycle
  Services                  (Folder) [M1]
    RateLimiter             (ModuleScript) [M1]
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, root welds
    ShipController          (ModuleScript) [M1]  motion state, constraints, anchor, bounds
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship
    HelmService             (ModuleScript) [M1]  helm prompt, seat, Helm_Command
    CourseService           (ModuleScript) [M1]  buoy gates, CourseComplete
    TutorialService         (ModuleScript) [M1]  8-step tutorial state
    ProjectileService       (ModuleScript) [M2]  server-stepped cannonballs
    CannonService           (ModuleScript) [M2]  cannon seats, Cannon_Command, AimMotor
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking
    AiShipService           (ModuleScript) [M2]  AI sloop on config routes
    PlayerData              (ModuleScript) [M3]  profile load/save, SCHEMA_VERSION, session lock
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship (voxel part swaps)
    ShipwrightService       (ModuleScript) [M3]  Shipwright_Equip, Shipwright_Buy [M4]
    CargoService            (ModuleScript) [M4]  chests, carry, stow, drop, floating loot (memory only)
    TreasureSpawner         (ModuleScript) [M4]  chest spawns from Content.TreasureTypes
    BankService             (ModuleScript) [M4]  the only doubloon writer
    MatchmakingService      (ModuleScript) [M5]  server mode, reserved harbor, teleports
    CrewService             (ModuleScript) [M5]  crews, invites
    StealService            (ModuleScript) [M5]  steal rules, softeners, splash
    ShopService             (ModuleScript) [M6]  doubloon purchases
    ReceiptService          (ModuleScript) [M6]  the ONE ProcessReceipt
ServerStorage
  ShipTemplates             (Folder) [M1]
    Sloop                   (Model, PrimaryPart HullRoot, 177 BaseParts: 172 voxel + 5 functional) [M1]  (+13 M2, +4 M4)
  ShipParts                 (Folder) [M2]
    HolePatch               (Model, one union HolePatch) [M2]
    Cannonball              (Part 1.5 cube) [M2]
    Figureheads             (Folder) [M3]  Gull, Dolphin, Turtle: Models, WorldPivot = Sloop origin frame, one union "Figurehead" each
    FlagEmblems             (Folder) [M3]  Star, Wave: Models, WorldPivot = Sloop origin frame, one union "FlagEmblem" each
  LootModels                (Folder) [M4]  ChestSmall, ChestCaptain, ChestGilded: Models (Base union = PrimaryPart, Lid union, LidMotor Motor6D)
  VoxelKit                  (Folder, BUILD TIME ONLY; removed at the end of Build Order step 4)
    VoxelBuilder            (ModuleScript)  Source = T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau
ReplicatedStorage
  Shared                    (Folder) [M1]
    Config                  (Folder) [M1]
      Balance               (ModuleScript) [M1]  every tunable
      Content               (ModuleScript) [M1]  row tables (HelmCommands, TutorialSteps, CourseGates, Messages; later milestones add tables)
    ShipMath                (ModuleScript) [M1]  pure helpers shared by server and HUD
    VoxelParts              (ModuleScript) [M1]  NEW: voxel-instance helpers (BaseParts, show/hide, colour, pivot, owning ship)
  Remotes                   (Folder) [M1]
    Helm_Command            (RemoteEvent) [M1]
    Ship_ReturnRequest      (RemoteEvent) [M1]
    Ui_Notify               (RemoteEvent) [M1]  server -> client only
    Cannon_Command          (RemoteEvent) [M2]
    Shipwright_Equip        (RemoteEvent) [M3]
    Shipwright_Buy          (RemoteEvent) [M4]
    Cargo_Drop              (RemoteEvent) [M4]
    Voyage_Request          (RemoteEvent) [M5]
    Crew_Invite             (RemoteEvent) [M5]
    Crew_Respond            (RemoteEvent) [M5]
    Crew_Splash             (RemoteEvent) [M5]
    Shop_Buy                (RemoteEvent) [M6]
  (attribute ServerMode: string = "Harbor" [M1])
StarterGui
  ShipHud                   (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true) [M1]
    HudController           (LocalScript) [M1]
  ShipwrightGui             (ScreenGui) [M3]   ShopGui [M6]   CrewGui [M5]
StarterPlayer.StarterPlayerScripts
  DeckFollow                (LocalScript) [M1]
  ShipVisuals               (LocalScript) [M1]
Workspace
  Map                       (Folder) [M1]
    Shore                   (Model, ModelStreamingMode Persistent) [M1]  seabed, beach, shore steps, cove arms, boulders
    HarborCove              (Folder) [M1]
    BuoyCourse              (Folder) [M1]
    TreasureIsle            (Folder) [M4]
    OpenSea.*               (Folders) [M5]
  Ships                     (Folder, created by Main) [M1]
  Terrain                   water only [M1]
```

### Scripts Detail
**Balance (ModuleScript) — ReplicatedStorage.Shared.Config.Balance [M1]**
- Purpose: the frozen table of every tunable (see Config).
- Depends on: nothing.
- Read by: every script.

**Content (ModuleScript) — ReplicatedStorage.Shared.Config.Content [M1]**
- Purpose: frozen row tables. New content is a row.
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`.
- Later milestones append tables. Rows are keyed by string `Id`. Saved data stores Ids, never indexes.

**ShipMath (ModuleScript) — ReplicatedStorage.Shared.ShipMath [M1]**
- `forward(headingRad): Vector3` returns `(sin h, 0, -cos h)`. Heading 0 = north (-Z), 90 = east (+X).
- `bearingDeg(from: Vector3, to: Vector3)` returns `deg(atan2(dx, -dz)) % 360`.
- `relDeg(a, b)` wraps to -180..180.
- `inBox(part: BasePart, point: Vector3): boolean` checks `part.CFrame:PointToObjectSpace(point)` against the half-size on all axes.
- `turnRate(rudderNotch, speed)`: see ShipController.

**VoxelParts (ModuleScript) — ReplicatedStorage.Shared.VoxelParts [M1] (new)**
- Purpose: the one place that knows a named voxel part can take three forms: a single BasePart, a UnionOperation, or a Model of `<Name>_VoxelNNN` Parts. Every script that touches a named voxel part goes through it. Ship parts can also be one or two Models deep, as in `Ship_1.HullBody.HullBody_Voxel012`.
- Functions:
  - `baseParts(inst: Instance): {BasePart}`: `inst` itself if it is a BasePart, otherwise its BasePart descendants (UnionOperations included).
  - `setShown(inst: Instance, shown: boolean)`: sets `Transparency` to 0 or 1 on every BasePart from `baseParts(inst)`.
  - `setColor(inst: Instance, color: Color3)`: sets `Color` on every BasePart from `baseParts(inst)`. A UnionOperation also gets `UsePartColor = true`. Only single-key parts are ever recoloured.
  - `pivotOf(inst: Instance): CFrame?`: a BasePart gives its `CFrame`, a Model gives `GetPivot()`, an Attachment gives `WorldCFrame`, anything else gives nil. Every script that needs the position of a named voxel part uses this, never `.Position`.
  - `shipOf(inst: Instance): Model?`: walks `Parent` up to the first Model tagged `Ship`, or returns nil.
- Depends on: CollectionService.
- Read by: ShipRegistry, ShipVisuals, DeckFollow, LoadoutService [M3], HullService [M2], CargoService [M4], StealService [M5].

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter [M1]**
- The luau-notes template, keyed by remote name.
- `allow(player, key): boolean`, `clear(player)`.

**Main (Script) — ServerScriptService.Main [M1]**
- Purpose: boot and lifecycle.
- Startup, in order:
  1. Assert `Balance`, `Content` and `VoxelParts` load.
  2. Register collision groups idempotently (`IsCollisionGroupRegistered`): `Ships` and `Gangplanks`, with `CollisionGroupSetCollidable("Ships","Gangplanks",false)`.
  3. Create `Workspace.Ships` if it is missing.
  4. Set the `ReplicatedStorage` attribute `ServerMode = Balance.World.DefaultServerMode`.
  5. Assert that the three M1 remotes exist.
  6. `init()` the services in order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
- `PlayerAdded`: `ShipRegistry.spawnFor`, `CourseService.reset`, `TutorialService.start`. After connecting, iterate `Players:GetPlayers()` for anyone already in.
- `PlayerRemoving`: `RateLimiter.clear`, then every service's `clear(player)`, then `ShipRegistry.despawn`.

**ShipRegistry (ModuleScript) [M1]**
- Purpose: one ship per player, at a berth.
- `spawnFor(player)`:
  1. Take the lowest free `BerthIndex` among `Berth`-tagged Parts (each is `Workspace.Map.HarborCove.BerthN.Bollard`). If none is free, send `Ui_Notify(HarborFull)` and return.
  2. Clone `ServerStorage.ShipTemplates.Sloop` as `Ship_<UserId>`. If the clone lacks `HullRoot`, `HullBody`, `HelmPedestal`, `HelmSeat` or `NamePlate`, `warn` once, destroy it and return. A broken template must never spawn.
  3. Tag it `Ship` and set its attributes (Tags table).
  4. Put the owner's `DisplayName` on `NamePlate.SurfaceGui.NameLabel`. NamePlate is a single Part.
  5. [M3] `LoadoutService.apply(ship, profile.loadout)` while the clone is still anchored and unparented.
  6. For every BasePart in `VoxelParts.baseParts(ship)` (177 in M1), set `CollisionGroup = "Ships"`.
  7. Mass:
     - Every BasePart in `VoxelParts.baseParts(ship.HullBody)` (78) gets `CustomPhysicalProperties = PhysicalProperties.new(Balance.Ship.HullDensity, 0.5, 0, 1, 1)` and `Massless = false`.
     - Every other BasePart except `HullRoot` gets `Massless = true`.
     - `HullBody` is a Model: never set properties on it directly.
  8. `ensureRootWelds(ship)`. Every BasePart except HullRoot must own a child WeldConstraint `RootWeld` with `Part0 = HullRoot` and `Part1 =` itself. Create any that are missing and `warn` with the number created. A correct template creates 0, and the weld total is 176.
  9. `ship:PivotTo(BerthN.ShipPivot.CFrame)`. PrimaryPart is HullRoot, at the model origin.
  10. Parent to `Workspace.Ships`.
  11. `ModelStreamingMode = PersistentPerPlayer`, then `AddPersistentPlayer(owner)`.
  12. Set `Anchored = false` on every BasePart in `VoxelParts.baseParts(ship)`, then call `HullRoot:SetNetworkOwner(nil)` inside a `pcall`.
  13. `ShipController.attach(ship, 0)`, `BoardingService.bindShip(ship)`, `HelmService.bindShip(ship)`.
- Also: `despawn(player)` (destroy, free the berth), `getShip(player)`, `getShipById(id)`, `getShipFromPart(part)` (which is `VoxelParts.shipOf(part)`), `getOwner(ship)`, `berthPivot(index)`, `ensureRootWelds(ship)`.
- [M2] `adoptPart(ship, inst)`: for every BasePart of `inst`, set `CollisionGroup = "Ships"`, `Massless = true` and `Anchored = false`, and add a `RootWeld` to HullRoot. Used by HullService (patches), LoadoutService (figurehead and emblem swaps) and CargoService (rack chests).
- Depends on: Balance, CollectionService, VoxelParts.

**ShipController (ModuleScript) [M1]**
- Purpose: authoritative motion, answering risks a, b and d.
- Movement model decision: the ship is one unanchored, server-owned assembly. `HullRoot` has `RootPriority = 127`, and every other BasePart is welded to it with a `RootWeld`. `attach()` creates three constraints on `HullRoot.DriveAttachment`:
  - `Drive` (LinearVelocity): `VelocityConstraintMode = Plane`, `RelativeTo = World`, `PrimaryTangentAxis = (1,0,0)`, `SecondaryTangentAxis = (0,0,1)`, `MaxForce = Ship.DriveMaxForce`. Horizontal only.
  - `SeaHold` (AlignPosition): `Mode = OneAttachment`, `ForceLimitMode = PerAxis`, `MaxAxesForce = (0, Ship.HoldForceY, 0)`, `Position.Y = World.SeaLevelY + Ship.RideHeight`, `Responsiveness = Ship.HoldResponsiveness`. Vertical only.
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
- Per-ship state: `sailNotch 0..(#SailSpeeds-1)`, `rudderNotch -RudderNotchMax..+RudderNotchMax`, `anchorDown` (true at spawn), `anchorBusyUntil`, `speed`, `heading` (radians), `emptySince`.
- Each `Heartbeat(dt)`, per ship:
  1. `target = anchorDown and 0 or Ship.SailSpeeds[sailNotch+1]`. Force `target = 0` if `Ship.StopWhenEmpty` and `BoardingService.countAboard(ship) == 0` for longer than `Ship.EmptyGraceSeconds`.
  2. Move `speed` toward `target` at `Ship.Acceleration`. When slowing, use `Ship.Deceleration`, or `Anchor.Deceleration` while anchored.
  3. `turn = rad(Ship.MaxTurnDegPerSec) * rudderNotch/RudderNotchMax * clamp(speed / Ship.SailSpeeds[#SailSpeeds], Ship.MinTurnFactor, 1)`. Set `turn = 0` while anchored. Add `heading += turn*dt`.
  4. Out of bounds (the HullRoot position is outside `World.HarborBounds`): override `turn` toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
  5. `Drive.PlaneVelocity = Vector2.new(sin h * speed, -cos h * speed)`.
  6. `Attitude.CFrame = CFrame.Angles(0, -h, 0) * CFrame.Angles(pitch, 0, roll)`, where:
     - `roll = rad(RollAmplitudeDeg) * sin(2πt/RockPeriodSeconds) - rad(BankPerTurnDeg) * turn/maxTurn`
     - `pitch = rad(PitchAmplitudeDeg) * cos(2πt/RockPeriodSeconds)`
  7. Publish the attributes `Speed` and `HeadingDeg` at `Ship.AttributeHz`, not every frame.
- Buoyancy decision: the ocean is Terrain water, because players must swim. Terrain buoyancy on the hull is not relied on:
  - It is overpowered by `SeaHold`.
  - Only the HullBody BaseParts carry mass: about 10,200 studs³ at density 0.5, roughly 5,100 mass units. Everything else is Massless.
  - The Y force limit (5e6) is therefore about 5x the assembly weight.
  - `HullDensity 0.5` also floats near the waterline on its own.
  - No part of the ship has an interior below the waterline, because Terrain water cannot be kept out of a moving hull. That is why the M4 hold is an open deck rack.
  - No gameplay waves: `WaterWaveSize 0.1` is visual only.
- `applyCommand(ship, index)`:
  - `SailUp`/`SailDown`: ±1 notch, clamped.
  - `RudderLeft`/`RudderRight`: ±1, clamped.
  - `RudderCenter`: 0.
  - `AnchorToggle`: dropping is instant (`anchorDown = true`). Raising sets `anchorBusyUntil = now + Anchor.RaiseSeconds`, then `anchorDown = false`.
- It writes the attributes `SailNotch`, `RudderNotch` and `AnchorDown`.
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`. HelmService calls it after every `Sit`, because a seated occupant normally takes ownership. `SetNetworkOwner(nil)` also turns auto-ownership off.
- Depends on: Balance, ShipMath, BoardingService (`countAboard`).
- Pre-designed fallback if the M1 deck test fails: set `Ship.MotionMode = "Kinematic"`. The hull is anchored and the server `PivotTo`s it every Heartbeat from the same state, and DeckFollow switches to `"Delta"`. This is a contained TYPE C swap of ShipController and DeckFollow only. It is not built in M1 (see Risk Areas).

**BoardingService (ModuleScript) [M1]**
- Purpose: who is aboard, getting aboard, and getting back.
- `isAboard(player, ship)`: true if `VoxelParts.shipOf(Humanoid.SeatPart) == ship`, or if the root is inside `ShipMath.inBox(ship.AboardVolume, root.Position)`.
- At `Boarding.AboardCheckHz` it writes player attributes:
  - `AboardShipId`: the ship's `ShipId`, or "".
  - `InWater`: root Y is below `World.SeaLevelY + Tutorial.OverboardY` and the player is not aboard.
  - `InWaterSeconds`.
- `countAboard(ship)`: M1 counts the owner only. From M5 it counts the crew.
- `boardTo(player, ship)`: `character:PivotTo(ship.HullRoot.BoardPoint.WorldCFrame)`. BoardPoint sits at local (0,8.5,5), aft of the mast.
- Server triggers:
  - `BerthN.Bollard.BoardPrompt.Triggered` → `boardTo`. Allowed if the berth's ship owner is this player and the ship's HullRoot is within `Boarding.MooredMaxDistance` of that berth's `ShipPivot`.
  - `LadderPort` and `LadderStarboard` `ClimbPrompt.Triggered` → `boardTo`. Allowed if the owner is this player (M1; M5 opens this to anyone at sea) and the root Y is below the deck's world Y (`HullRoot.Position.Y + 5`).
- `Ship_ReturnRequest` handler: see Data Flow.
- Depends on: ShipRegistry, ShipMath, VoxelParts, RateLimiter.

**HelmService (ModuleScript) [M1]**
- Purpose: the helm, answering risk c.
- `HelmPedestal.HelmPrompt.Triggered` checks, in order:
  1. The player owns the ship (M1; crew from M5).
  2. `HelmSeat.Occupant == nil`.
  3. The Humanoid is alive and has no `SeatPart`.
  4. The player carries no cargo (M4).
- Then:
  - `HelmSeat:Sit(humanoid)`. `HelmSeat.CanTouch = false`, so touching the seat never sits anyone.
  - Set ship `Helmsman = UserId` and player `AtHelm = true`.
  - Call `ShipController.setNetworkOwnerCheck`.
- `HelmSeat:GetPropertyChangedSignal("Occupant")` clears both attributes. Space, the mobile jump button or `LeaveHelm` all end up here.
- `Helm_Command` handler: see Data Flow. `LeaveHelm` destroys `HelmSeat.SeatWeld`.
- Sail and rudder notches persist after leaving, so the ship keeps sailing while you walk the deck.

**CourseService (ModuleScript) [M1]**
- Purpose: the buoy course.
- `init()` collects `CourseGate`-tagged triggers sorted by `GateIndex` and warns if the count differs from `#Content.CourseGates`.
- At `Course.CheckHz`, per ship:
  - `owner`, `next = owner.CourseGate + 1`.
  - If `ShipMath.inBox(gate[next], HullRoot.Position)` and `BoardingService.isAboard(owner, ship)`:
    - set `CourseGate = next` and send `Ui_Notify(GatePassed, next)`;
    - if `IsFinish`: set `CourseComplete = true` and `CourseTimeSeconds = now - courseStart`.
  - Write ship attributes `NextGateIndex`, `NextGateBearingDeg` and `NextGateRelDeg` (relative to `HeadingDeg`) for the HUD and the computer-player.
- `courseStart` is set the first time `AnchorDown` turns false.
- `reset(player)`.
- The course credits a player only when the hull is in the trigger AND that player is aboard. This is the M1 proof.

**TutorialService (ModuleScript) [M1]**
- Purpose: the 8 steps in `Content.TutorialSteps`, polled at `Tutorial.CheckHz`.
- It writes `TutorialStep` (1..9) and `TutorialComplete`.
- Checks, by step:
  1. `Board`: `isAboard(own ship)`.
  2. `TakeHelm`: `AtHelm`.
  3. `SetSail`: `not AnchorDown and SailNotch >= 1`.
  4. `Gate1`: `CourseGate >= 1`.
  5. `WalkUnderWay`: all of these at once:
     - the player is not at the helm and is aboard;
     - ship `Speed >= Tutorial.WalkMinSpeed`;
     - the summed horizontal change of `HullRoot.CFrame:PointToObjectSpace(root.Position)` between polls reaches `Tutorial.WalkDistanceStuds`. The sum resets when the player is not aboard.
  6. `DropAnchor`: `AnchorDown and Speed < Tutorial.AnchoredMaxSpeed`.
  7. `Overboard`: a `wasOverboard` flag is set while `InWater`. The step completes when the player is aboard again.
  8. `Finish`: `CourseComplete`.
- Sends `Ui_Notify(StepDone)` on each step.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
- Wires the UI Brief.
- HelmPanel is visible while `AtHelm`. At the helm it binds `ContextActionService` with High priority and sinks the input: W=SailUp, S=SailDown, A=RudderLeft, D=RudderRight, C=RudderCenter, R=AnchorToggle. It unbinds when you leave the helm.
- Each button fires `Helm_Command:FireServer(index)`.
- `ActionButton` follows `ProximityPromptService.PromptShown/PromptHidden` (the nearest shown prompt). Its text is `prompt.ActionText`. `Activated` calls `prompt:InputHoldBegin()`, then `InputHoldEnd()` after `HoldDuration + Ui.ActionHoldPad`.
- `ReturnButton` is visible when `InWaterSeconds >= Boarding.ReturnInWaterSeconds`, or when not aboard and farther than `Boarding.ReturnMinDistance` from your ship. It fires `Ship_ReturnRequest:FireServer()`.
- Locally disables prompts on berths and ships you do not own (`prompt.Enabled = false` on the client only).
- Also drives the tutorial panel, the compass (own ship attributes), `Ui_Notify` toasts (after checking the index range), and the `OwnShipMarker` BillboardGui adorned to your ship's `MastFlag` (a single Part).

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
- Deck decision (risk a): the engine's moving-platform support carries walking characters, including floor velocity and rotation. DeckFollow adds `IdleLock` to stop slow slide while standing still, the failure players notice most.
- Each `RunService.PreSimulation`, it acts only if all of these hold: `Deck.FollowMode == "IdleLock"`, the Humanoid is alive, `SeatPart == nil` and `FloorMaterial ~= Air`.
- It raycasts down `Deck.GroundRayLength`, excluding the character. It resolves the hit with `VoxelParts.shipOf(hit.Instance)`, because deck hits land on `HullBody_VoxelNNN` or `Quarterdeck_VoxelNNN` Parts nested in Models. If that returns a ship, let `deck = ship.HullRoot`. Then:
  - If `MoveDirection.Magnitude < Deck.IdleMoveThreshold`:
    - if the stored lock is on this ship: `expected = deck.CFrame * stored`. If the drift is above `DriftToleranceStuds` and below `MaxSnapStuds`, set `root.CFrame = expected` and `root.AssemblyLinearVelocity = deck.AssemblyLinearVelocity`.
    - otherwise store `deck.CFrame:ToObjectSpace(root.CFrame)`.
  - If the player is moving, clear the stored lock.
- `"Engine"` turns the assist off for A/B testing.

**ShipVisuals (LocalScript) — StarterPlayer.StarterPlayerScripts.ShipVisuals [M1]**
- Streaming-safe: uses `CollectionService` added/removed signals on the `Ship` and `Buoy` tags. Named parts are fetched with `FindFirstChild`; a missing part is skipped silently and retried on the next attribute change.
- On ship added, it applies the full visual state at once. The raw voxel model has `SailFull` and `SailFurled` both opaque, overlapping at the top of the sail.
- `SailNotch` 0/1/2 shows only `SailFurled`/`SailHalf`/`SailFull`, through `VoxelParts.setShown`. All three are single Parts, CanCollide/CanQuery false and Massless.
- `AnchorDown` true shows `AnchorDropped` and `AnchorRope` and hides `AnchorRaised`; false does the reverse. It uses `VoxelParts.setShown`, so it works whether the anchors are unions or Models (union fallback).
- `HullRoot.WakeAttachment.Wake` ParticleEmitter `Rate = Speed * Ui.WakePerStud`.
- Buoys bob locally: it caches each Buoy Model's pivot on add and calls `PivotTo(base * CFrame.new(0, Ui.BuoyBobStuds * sin(t), 0))`.
- Gate lamps: `BuoyLeft/BuoyRight.Lamp` (a 2-stud Neon cube) takes its colour from the local player's `CourseGate`: next gate amber #FFB43B, passed green #38D16A, others white #F5F5F5.
- Lighthouse: `LighthouseLamp.BeamAttachment.CFrame = CFrame.Angles(0, rad(Ui.LighthouseDegPerSec) * t, 0) * CFrame.Angles(-rad(Ui.LighthouseTiltDeg), 0, 0)`. The lamp Part never moves.
- Finish: when the local player's `CourseComplete` turns true, `FinishGate.FlagLeft.FlagCloth.BurstAttachment.Burst:Emit(Ui.FinishBurstCount)`, and the same on FlagRight.
- [M4] Chest lids: while a rack chest has attribute `Opening = true`, it tweens `LidMotor.Transform` to `CFrame.Angles(rad(Ui.ChestLidOpenDeg), 0, 0)` over `Ui.ChestLidOpenSeconds`. The change is local and visual only.

**Later scripts (specified for TYPE C; not built in M1)**

M2, fight:
- **ProjectileService**: server-stepped balls. Each ball is a clone of `ServerStorage.ShipParts.Cannonball`: a (1.5,1.5,1.5) Part, #3A3F45 SmoothPlastic, Anchored, CanCollide/CanQuery/CanTouch false.
  - Each step it raycasts `pos + vel*dt` with gravity, excludes every character, and moves the ball. Balls are capped at `Cannon.MaxBallsInFlight`.
  - A hit resolved by `VoxelParts.shipOf` goes to `HullService.hit`.
- **CannonService**: each cannon has a `CannonSeat` (Seat, Transparency 1, CanTouch false) and a `CannonPrompt` "Man cannon" on its `CannonCarriage`.
  - It handles `Cannon_Command` (Aim ±, Load, Fire).
  - Aim sets `AimMotor.C0` (Motor6D: carriage to barrel at the trunnion) from yaw and pitch clamped by Balance.
  - Reload comes from the `CannonTypes` row. Muzzle position and velocity come from `VoxelParts.pivotOf(CannonBarrel)` on the server.
- **HullService**:
  - `HullHealth` starts at `Hull.MaxHealth`. Each `Hull.HoleThresholdDamage` of damage opens a hole at the nearest free `HoleSlot` Attachment (6 per ship).
  - A hole is a clone of `ShipParts.HolePatch`, pivoted to the slot's `WorldCFrame` and `ShipRegistry.adoptPart`-ed, with a `RepairPrompt`.
  - `WaterLevel` rises by `Hull.WaterPerHolePerSecond` per hole and lowers `SeaHold` by `WaterLevel * Hull.SinkDepthAtFull`.
  - `BailPrompt` on the `BailHatch` part lowers `WaterLevel` by `Hull.BailAmount`.
  - At `WaterLevel >= 1`: `Sinking` state. The target Y slides down over `Sink.Seconds`, occupants are unseated to swim, and M4 cargo becomes floating loot. The ship respawns at its berth after `Sink.RespawnSeconds`.
  - No damage inside `SafeZone` boxes (M5).
- **AiShipService**: one `AiShip`-tagged Sloop, spawned from the same template with the same ShipRegistry mass and weld rules. ShipController drives it through server intents along the `Content.AiRoutes` waypoints (`Ai.ThinkHz`).
  - It fires when the player's ship is within `Ai.FireRange` and inside the cannon arc.
  - When it sinks, the player attribute `ShipsSunk` goes up by 1.

M3, customize:
- **PlayerData**: the Player Data section below. Lazy store in a `pcall`, in-memory fallback in Studio, `UpdateAsync` session lock, `BindToClose`.
- **LoadoutService** `apply(ship, loadout)`:
  - Hull paint: `VoxelParts.setColor(HullStripePort | HullStripeStarboard, HullPaints row Color)`. Both are single Parts.
  - Sails: `VoxelParts.setColor` on `SailFull`, `SailHalf` and `SailFurled` with the `SailPatterns` row Color. All three are single Parts.
  - Figurehead swap:
    1. Destroy the ship's current `Figurehead` (BasePart or Model).
    2. Clone `ServerStorage.ShipParts.Figureheads.<row.Model>`. It is a Model whose WorldPivot is the Sloop origin frame.
    3. `PivotTo(ship.HullRoot.CFrame)`.
    4. Move its child `Figurehead` into the ship, set `CanCollide = false`, `CanQuery = false` and attribute `FigureheadId = row.Id`, then call `ShipRegistry.adoptPart(ship, figurehead)` and destroy the empty clone root.
  - Flag: `VoxelParts.setColor(MastFlag, Flags row Color)`. MastFlag is a single Part. If the row has an `Emblem`, swap `FlagEmblem` from `ShipParts.FlagEmblems.<Emblem>` the same way as the figurehead; otherwise remove any `FlagEmblem`.
  - Cannons: set the `CannonType` attribute on each cannon from `CannonTypes`. The model does not change with the type.
- **ShipwrightService**: the `Shipwright_Equip`/`Buy` handlers. `ShipwrightPrompt` on `Workspace.Map.HarborCove.HarbormasterHut.Counter` sets the player attribute `ShipwrightOpen`, which clears beyond `Shipwright.MaxDistance`.

M4, treasure:
- **CargoService**:
  - It holds `_carried[player]`, `_shipCargo[ship]` (a list of CargoItem) and `_floating` (a list of FloatingLoot). A CargoItem is `{ uid, typeId, value, originUserId, stolen }`, and each one has exactly one holder.
  - Each holder shows one visual clone of `LootModels.<TreasureTypes row Model>`. PrimaryPart is `Base`; `Lid` hangs on `LidMotor`.
  - `PickupPrompt` on `Base` (hold `Cargo.PickupHoldSeconds`) → carry. The chest's Base is welded to `RightHand` (WeldConstraint), both unions are Massless and CanCollide false, and walk speed is × `Cargo.CarrySpeedFactor`. Helm and ladder prompts are refused while carrying.
  - `HoldHatch.StowPrompt` → the next free rack slot (`CargoRack.RackPort.Slot1..3`, then `RackStarboard.Slot4..6`), capped at `Cargo.MaxSlots`. The visual is pivoted to the slot and adopted into the ship with `ShipRegistry.adoptPart`.
  - `Cargo_Drop`, a splash hit or a sinking turns the item into floating loot: an anchored chest pivoted with its base on the sea surface, with a bobbing Beam beacon (no extra part) and its own PickupPrompt. It is removed after `Cargo.FloatingLootLifetimeSeconds`.
  - When the owner leaves, the ship's cargo becomes floating loot.
- **TreasureSpawner**: fills the `ChestSpawn` points from weighted `TreasureTypes` rows (free finds, `Treasure.MaxActive`). It clones `LootModels.<row.Model>` and pivots it to `ChestSpawn.CFrame * CFrame.new(0, -0.5, 0)`, so the base sits on the grass.
- **BankService**:
  - `HoldHatch.BankPrompt` works only if the HullRoot is inside a `BankZone` box, the ship is anchored, and the player is the owner or crew.
  - One `PlayerData.update` adds the doubloons and stats. The items leave `_shipCargo` in the same server step, so there is no window to steal a banked item.
  - The rack visuals stay for `Bank.OpenBeatSeconds` with attribute `Opening = true` and no prompts, so the lids swing open. Then they are destroyed.
  - The value paid for an item is `value * tide multiplier * (stolen and lowTarget and Steal.LowTargetPayoutFactor or 1)`.
  - This is the only doubloon writer. M6 shop spends go through `PlayerData.update` too.

M5, open sea:
- **MatchmakingService**:
  - In a reserved server (`game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0`) the mode is `Harbor`. In a public server it is `OpenSea`. In Studio it is `Dev.StudioServerMode`.
  - Public server + not graduated → a custom loading screen, then `ReserveServer` + `TeleportAsync` with `ReservedServerAccessCode` into a solo harbor.
  - `Voyage_Request(1)` from the harbor → `TeleportAsync` to public servers with the crew. `Voyage_Request(2)` → back to a reserved harbor.
  - Save and release the lock before every teleport.
  - ShipRegistry refuses to spawn beyond `Server.OpenSeaMaxShips` (6) and sends `HarborFull`.
- **CrewService**: crews up to `Crew.MaxSize`. The captain is the ship owner. Crew members do not spawn their own ship, and bank payouts are split evenly.
- **StealService**: every rule in the Monetization-independent Steal Rules below. `StealPrompt` sits on `CargoRack.RackPort` and `CargoRack.RackStarboard`.
- **CrewSplash**: part of StealService. A carrier hit by a splash drops their cargo.

M6:
- **ShopService**: doubloon purchases of `ShopItems` rows.
- **ReceiptService**: the single `MarketplaceService.ProcessReceipt`, with the ledger in `profile.receipts`. Grants cosmetics only.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Helm_Command [M1] | RemoteEvent | client -> server | `commandIndex: number` (into `Content.HelmCommands`, 1-7) | 1) `RateLimiter.allow(player,"Helm_Command")` 2) `typeof == "number"`, integer, not NaN 3) `1..#Content.HelmCommands` 4) Humanoid alive; `ship = ShipRegistry.getShipFromPart(humanoid.SeatPart)` exists 5) state: `HelmSeat.Occupant == humanoid` and ship `Helmsman == player.UserId`; SailUp only below the max notch, SailDown only above 0, rudder within ±RudderNotchMax, AnchorToggle ignored while `anchorBusyUntil > now`; not `Sinking` [M2]. Silent on failure | `ShipController.applyCommand` or `LeaveHelm` (destroy SeatWeld) |
| Ship_ReturnRequest [M1] | RemoteEvent | client -> server | none (extra arguments ignored) | 1) rate limit 2) per-player `Boarding.ReturnCooldownSeconds` 3) own ship exists; character and root alive 4) not aboard own ship AND (`InWaterSeconds >= ReturnInWaterSeconds` OR distance to HullRoot `> ReturnMinDistance`); ship not `Sinking` [M2]; not carrying cargo [M4] | `BoardingService.boardTo(player, ship)` |
| Ui_Notify [M1] | RemoteEvent | server -> client | server sends `messageIndex: number, arg: number?` | no OnServerEvent handler exists; the client range-checks the index | toast |
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex` (into `Content.CannonCommands`: AimLeft, AimRight, AimUp, AimDown, Load, Fire) | rate limit; integer in range; player seated in a `CannonSeat` of a ship they own or crew; Load only when unloaded; Fire only when loaded and reload elapsed (`CannonTypes` row); aim clamped to `Cannon.YawLimitDeg`, `PitchMinDeg..PitchMaxDeg`; not in a SafeZone [M5]; not a Protected shooter against players [M5] | ProjectileService.spawn(server muzzle CFrame, row speed) |
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex, optionIndex` | rate limit; both integers; slot `1..#LoadoutSlots`; option `1..#rows of that slot`; option Id owned; `ShipwrightOpen == true`; ServerMode Harbor or inside a SafeZone | profile.loadout update (PlayerData.update); LoadoutService.apply |
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | as Equip, plus: not owned; row `priceDoubloons > 0`; `doubloons >= price` inside the same UpdateAsync | deduct and add to owned, in one update |
| Cargo_Drop [M4] | RemoteEvent | client -> server | none | rate limit; player carries an item | item becomes floating loot at the server-computed character position |
| Voyage_Request [M5] | RemoteEvent | client -> server | `destinationIndex` (1 OpenSea, 2 Harbor) | rate limit; integer in range; OpenSea requires `graduated`; caller is the captain or solo; not carrying; ship not Sinking; cooldown | save + unlock, then TeleportAsync of the crew |
| Crew_Invite [M5] | RemoteEvent | client -> server | `targetUserId` (picked from a player list) | rate limit; integer; target is in this server, not self, not in a crew; caller is captain; crew below `Crew.MaxSize`; `Crew.InviteCooldownSeconds` | pending invite with TTL; Ui_Notify to target |
| Crew_Respond [M5] | RemoteEvent | client -> server | `accept: boolean` | rate limit; boolean; a pending, unexpired invite exists | join the crew or clear the invite |
| Crew_Splash [M5] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea and not in a SafeZone; the server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing | target knocked back at `Splash.KnockbackSpeed` (no damage); if carrying, the item drops |
| Shop_Buy [M6] | RemoteEvent | client -> server | `itemIndex` (into `ShopItems`) | rate limit; integer in range; row is doubloon-priced; not owned; enough doubloons inside UpdateAsync | grant cosmetic Id |

Server-side prompts (no remote; the engine enforces `MaxActivationDistance`):
- M1: `HelmPrompt` (on HelmPedestal), `BoardPrompt` (on BerthN.Bollard), `ClimbPrompt` (on the ladders)
- M2: `CannonPrompt` (on CannonCarriage), `RepairPrompt` (on HolePatch), `BailPrompt` (on BailHatch)
- M3: `ShipwrightPrompt` (on HarbormasterHut.Counter)
- M4: `PickupPrompt` (on chest Base), `StowPrompt` and `BankPrompt` (on HoldHatch)
- M5: `StealPrompt` (on CargoRack.RackPort and RackStarboard)

Each Triggered handler runs the same shape: rate limit, ownership or crew, state. Every prompt has `RequiresLineOfSight = false`, because voxel trim (BollardTrim, chest lids) surrounds most holders.

Robux purchases (M6): the client calls only `PromptProductPurchase`. Grants happen in ReceiptService's `ProcessReceipt`. Nothing runs on `PromptPurchaseFinished`.

Server -> client pushes:
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising.
- Everything else replicates as attributes:
  - ship attributes;
  - the player attributes `AboardShipId`, `InWater`, `InWaterSeconds`, `AtHelm`, `TutorialStep`, `TutorialComplete`, `CourseGate`, `CourseComplete`, `CourseTimeSeconds`;
  - later: `Doubloons` [M4], `ShipsSunk` [M2], `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5];
  - chest `Opening` [M4].

**Steal rules [M5]** (StealService, all server-side):
- **Where stealing is possible:** OpenSea mode only. The target ship's HullRoot and the thief must be outside every `SafeZone`. The target is not Protected and has not passed `ShieldUntil`, and the thief is not in the victim's crew.
- **Grab:** `StealPrompt` on the victim's rack (hold `Steal.GrabHoldSeconds`) moves the top CargoItem from the victim's `_shipCargo` to `_carried[thief]` (same object, one holder). The victim's crew gets `Ui_Notify(Raided)`, and the thief's ship becomes `RevengeTargetShipId` for them for `Steal.RevengeMarkerSeconds`.
- **Drop:** a splash or a cannon hit on the carrier's ship makes it float.
- **Stow by a different crew:** the item is marked `stolen`. The origin owner, if still in the server, gets a salvage bank write of `floor(value * Steal.SalvageShare)` to their own profile, made by this server (additive only). Their shield starts (`ShieldUntil = now + Steal.ShieldSeconds`).
- **Low-renown victim:** if the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's, the bank payout is multiplied by `Steal.LowTargetPayoutFactor`.
- **Never stealable:** ships, slots, cosmetics, Robux items, doubloons, progression. None of them are cargo.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default [M1] | number | 0.2 | RateLimiter | fallback gap |
| RemoteCooldowns.Helm_Command [M1] | number | 0.15 | RateLimiter | about 6 button presses a second |
| RemoteCooldowns.Ship_ReturnRequest [M1] | number | 1.0 | RateLimiter | spam guard (real cooldown below) |
| World.SeaLevelY [M1] | number | 0 | ShipController, BoardingService, TutorialService | Terrain water surface |
| World.DefaultServerMode [M1] | string | "Harbor" | Main | M1 is always the harbor |
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360} | ShipController | solo sailing area, inside the water fill (the shore blocks z > 244 physically) |
| World.OutOfBoundsMaxSpeed [M1] | number | 12 | ShipController | the sea gently turns you back |
| Ship.SailSpeeds [M1] | {number} | {0, 12, 22} | ShipController, HUD | notches 0/half/full, studs/s |
| Ship.Acceleration [M1] | number | 3 | ShipController | studs/s², about 7 s to full |
| Ship.Deceleration [M1] | number | 4 | ShipController | coasting stop |
| Ship.MaxTurnDegPerSec [M1] | number | 10 | ShipController | radius about 69 studs at half sail |
| Ship.RudderNotchMax [M1] | number | 2 | ShipController, HelmService, HUD | rudder -2..+2 |
| Ship.MinTurnFactor [M1] | number | 0.3 | ShipController | a stopped ship can still turn slowly |
| Ship.RideHeight [M1] | number | 0 | ShipController | HullRoot sits at the waterline |
| Ship.HoldForceY [M1] | number | 5000000 | ShipController | about 5x the voxel assembly weight (HullBody ~5,100 mass units; all else Massless); beats buoyancy |
| Ship.HoldResponsiveness [M1] | number | 20 | ShipController | firm sea-level hold |
| Ship.DriveMaxForce [M1] | number | 1000000 | ShipController | reaches the target speed without overshoot |
| Ship.AttitudeMaxTorque [M1] | number | 100000000 | ShipController | keeps the deck level under characters |
| Ship.AttitudeResponsiveness [M1] | number | 12 | ShipController | smooth heading |
| Ship.RollAmplitudeDeg [M1] | number | 1.0 | ShipController | life without tipping walkers |
| Ship.PitchAmplitudeDeg [M1] | number | 0.5 | ShipController | as above |
| Ship.RockPeriodSeconds [M1] | number | 8 | ShipController | slow swell |
| Ship.BankPerTurnDeg [M1] | number | 3 | ShipController | lean into turns |
| Ship.HullDensity [M1] | number | 0.5 | ShipRegistry | set on the 78 HullBody BaseParts; floats near the waterline naturally |
| Ship.StopWhenEmpty [M1] | boolean | true | ShipController | no runaway ships; kid-friendly |
| Ship.EmptyGraceSeconds [M1] | number | 5 | ShipController | jumping off doesn't stop the ship at once |
| Ship.AttributeHz [M1] | number | 5 | ShipController, CourseService | limits replication traffic |
| Ship.MotionMode [M1] | string | "Dynamic" | ShipController | "Kinematic" is the pre-designed fallback (not built) |
| Anchor.RaiseSeconds [M1] | number | 2 | ShipController | a small beat of effort |
| Anchor.Deceleration [M1] | number | 8 | ShipController | an anchor stops fast |
| Deck.FollowMode [M1] | string | "IdleLock" | DeckFollow | "Engine" turns the assist off |
| Deck.DriftToleranceStuds [M1] | number | 0.05 | DeckFollow | ignore noise |
| Deck.MaxSnapStuds [M1] | number | 3 | DeckFollow | never teleport far |
| Deck.GroundRayLength [M1] | number | 8 | DeckFollow | root to deck |
| Deck.IdleMoveThreshold [M1] | number | 0.1 | DeckFollow | idle vs walking |
| Helm.PromptMaxDistance [M1] | number | 10 | HelmService (sets the prompt) | reach |
| Boarding.BoardPromptMaxDistance [M1] | number | 10 | BoardingService | reach |
| Boarding.MooredMaxDistance [M1] | number | 30 | BoardingService | BoardPrompt only while the ship is at its berth |
| Boarding.ClimbPromptHoldSeconds [M1] | number | 0.3 | BoardingService | deliberate, not accidental |
| Boarding.ClimbPromptMaxDistance [M1] | number | 8 | BoardingService | reach from the water |
| Boarding.ReturnCooldownSeconds [M1] | number | 20 | BoardingService | a rescue, not free travel |
| Boarding.ReturnMinDistance [M1] | number | 60 | BoardingService, HUD | button only when truly stranded |
| Boarding.ReturnInWaterSeconds [M1] | number | 15 | BoardingService, HUD | or when swimming long |
| Boarding.AboardCheckHz [M1] | number | 10 | BoardingService | aboard attribute freshness |
| Course.CheckHz [M1] | number | 10 | CourseService | a gate is 16 deep; at 22 studs/s the hull spends 0.7 s inside |
| Tutorial.CheckHz [M1] | number | 4 | TutorialService | cheap |
| Tutorial.WalkMinSpeed [M1] | number | 8 | TutorialService | "while under way" |
| Tutorial.WalkDistanceStuds [M1] | number | 20 | TutorialService | proves real deck walking |
| Tutorial.OverboardY [M1] | number | -1 | BoardingService, TutorialService | root below the water surface |
| Tutorial.AnchoredMaxSpeed [M1] | number | 1 | TutorialService | "stopped" |
| Ui.ToastSeconds [M1] | number | 3 | HudController | |
| Ui.ActionHoldPad [M1] | number | 0.05 | HudController | the hold completes cleanly |
| Ui.WakePerStud [M1] | number | 2 | ShipVisuals | wake intensity |
| Ui.BuoyBobStuds [M1] | number | 0.4 | ShipVisuals | ambient life |
| Ui.LighthouseDegPerSec [M1] | number | 30 | ShipVisuals | beam sweep (NEW: the rotation had no key) |
| Ui.LighthouseTiltDeg [M1] | number | 10 | ShipVisuals | beam dips toward the sea (NEW) |
| Ui.FinishBurstCount [M1] | number | 40 | ShipVisuals | finish-flag particle burst (NEW) |
| RemoteCooldowns.Cannon_Command [M2] | number | 0.15 | RateLimiter | |
| Cannon.YawLimitDeg / PitchMinDeg / PitchMaxDeg / AimStepDeg [M2] | number | 30 / -5 / 20 / 3 | CannonService | broadside arc |
| Cannon.LoadSeconds / MaxBallsInFlight / BallMaxLifeSeconds [M2] | number | 1.5 / 24 / 6 | CannonService, ProjectileService | pacing, caps |
| Hull.MaxHealth / HoleThresholdDamage / HolesMax [M2] | number | 100 / 15 / 6 | HullService | about 5 hits to sink an unrepaired ship |
| Hull.WaterPerHolePerSecond / BailAmount / SinkDepthAtFull / RepairHealth [M2] | number | 0.01 / 0.08 / 6 / 15 | HullService | about 17 s to sink with 6 holes; bailing buys time |
| Hull.RepairHoldSeconds / BailHoldSeconds [M2] | number | 1.5 / 1.0 | HullService | prompt holds |
| Sink.Seconds / Sink.RespawnSeconds [M2] | number | 8 / 20 | HullService | short loss, fast return |
| Ai.FireRange / FireArcDeg / Health / RespawnSeconds / ThinkHz [M2] | number | 180 / 25 / 60 / 45 / 2 | AiShipService | a beatable sparring partner |
| RemoteCooldowns.Shipwright_Equip [M3] | number | 0.3 | RateLimiter | |
| Shipwright.MaxDistance [M3] | number | 14 | ShipwrightService | UI is valid only at the counter |
| Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds [M3] | number | 3 / 1 / 120 / 300 / 10 | PlayerData | luau-notes pattern plus session lock |
| RemoteCooldowns.Shipwright_Buy / Cargo_Drop [M4] | number | 0.5 / 0.5 | RateLimiter | |
| Cargo.MaxSlots / CarrySpeedFactor / PickupHoldSeconds / StowHoldSeconds [M4] | number | 6 / 0.8 / 0.5 / 0.3 | CargoService | a visible, finite hold (3 slots per rack) |
| Cargo.FloatingLootLifetimeSeconds / FloatingLootMax [M4] | number | 180 / 20 | CargoService | part caps |
| Treasure.MaxActive / RespawnSeconds [M4] | number | 6 / 90 | TreasureSpawner | |
| Bank.HoldSeconds [M4] | number | 1 | BankService | |
| Bank.OpenBeatSeconds [M4] | number | 1.0 | BankService | visual lid beat after the write (NEW) |
| Ui.ChestLidOpenDeg / ChestLidOpenSeconds [M4] | number | 105 / 0.6 | ShipVisuals | lid swing on the LidMotor hinge (NEW) |
| Streak.MaxDays [M4] | number | 7 | BankService/PlayerData | D1 return |
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds / RevengeMarkerSeconds [M5] | number | 2 / 0.25 / 300 / 180 | StealService | rage budget softeners |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little |
| Splash.Range / ConeDeg / CooldownSeconds / KnockbackSpeed [M5] | number | 10 / 60 / 4 / 20 | StealService | non-damaging "hit" |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService | first 3 open-sea voyages are safe; attacking or stealing ends protection |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingService | the open sea needs the tutorial plus one solo bank |
| Server.OpenSeaMaxShips [M5] | number | 6 | ShipRegistry | CHANGED from 8: voxel ships are 194 parts at M5; 8 + 2 AI would pass the 3,000 hard limit |
| Dev.StudioServerMode [M5] | string | "Harbor" | MatchmakingService | Studio has no reserved servers |
| World.OpenSeaBounds [M5] | table | {MinX=-2000, MaxX=2000, MinZ=-3000, MaxZ=360} | ShipController | public map |
| RemoteCooldowns.Shop_Buy [M6] | number | 0.5 | RateLimiter | |

Content tables (rows, not systems; `ReplicatedStorage.Shared.Config.Content`):
- `HelmCommands` [M1], rows `{Id, Key, Button}`:
  1. SailUp, W, SailUpButton
  2. SailDown, S, SailDownButton
  3. RudderLeft, A, RudderLeftButton
  4. RudderRight, D, RudderRightButton
  5. RudderCenter, C, RudderCenterButton
  6. AnchorToggle, R, AnchorButton
  7. LeaveHelm, Space (engine), LeaveHelmButton
- `TutorialSteps` [M1], rows `{Id, Check, Icon, Hint}`:
  1. Board "⚓→" "Board your ship"
  2. TakeHelm "☸" "Take the helm"
  3. SetSail "⛵" "Raise anchor, set sail"
  4. Gate1 "◎" "Sail through the buoys"
  5. WalkUnderWay "👣" "Walk the deck while sailing"
  6. DropAnchor "⚓" "Drop anchor"
  7. Overboard "🪜" "Jump in, climb the ladder"
  8. Finish "🏁" "Finish the course"
- `CourseGates` [M1], `{Index, Name, IsFinish}`: 1 Gate1, 2 Gate2, 3 Gate3, 4 FinishGate (true). Positions live in the world, never in config.
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
- `CannonCommands` [M2]: AimLeft, AimRight, AimUp, AimDown, Load, Fire.
- `AiRoutes` [M2]: `{Id="Sparring", Waypoints={(-300,0,-200),(-300,0,-500),(-150,0,-650),(-150,0,-300)}}`.
- `CannonTypes` [M3], sidegrades with DPS within ±15% at their preferred range:
  - Standard: damage 20, reload 4, speed 160
  - Long: 16, 5, 230 (range)
  - Swivel: 8, 1.6, 140 (short)
- `LoadoutSlots` [M3]: HullPaint, SailPattern, Figurehead, Flag, CannonType.
- `HullPaints` [M3], rows `{Id, Color, PriceDoubloons}`: HarborBlue #2E6FB5 (free), CoralRed #D9534F, KelpGreen #3E8E5E, SunGold #E0A526. Prices are 0 in M3 and set in M4.
- `SailPatterns` [M3], `{Id, Color, PriceDoubloons}`: Canvas #F2EBDD (free), Sky #BFE3F5, Sunset #F6B38A. These are colours on the single sail Parts; no decals.
- `Figureheads` [M3], `{Id, Model, PriceDoubloons}`: Gull (Model "Gull", free), Dolphin ("Dolphin"), Turtle ("Turtle"). `Model` names a child of `ServerStorage.ShipParts.Figureheads`.
- `Flags` [M3], `{Id, Color, Emblem, PriceDoubloons}`:
  - Crew #2E6FB5, no emblem, free.
  - Star #2E6FB5 with Emblem "Star" (a white #F5F5F5 voxel star on both faces). Earnable in Golden Tide.
  - Wave #F5F5F5 with Emblem "Wave" (a blue #2E6FB5 voxel wave).
- `TreasureTypes` [M4], `{Id, Model, Value, Weight}`: Small / ChestSmall / 50 / 70, Captain / ChestCaptain / 150 / 25, Gilded / ChestGilded / 400 / 5.
- `RenownTiers` [M4]: thresholds on `stats.valueBanked`: 0, 500, 2000, 6000, 15000.
- `DailyCharts` [M4]: rows of `{DayMod, IsleId, BonusTypeId}`.
- `TideEvents` [M4/M5]: `{Id="GoldenTide", Weekday=7, ChestMultiplier=1.5, FlagId="Star"}`, `{Id="ConvoyDay", Weekday=3, AiConvoy=true}`.
- `Voyages` [M5]: OpenSea, Harbor.
- `ShopItems` / `Products` [M6]: see Monetization.

## Player Data
- **Store:** `HoldFastPlayer_v1` (created in M3), key `u_<UserId>`, `UpdateAsync` only. M1 and M2 are session-only with no DataStore.
- **Schema v1:**
  - `SCHEMA_VERSION: number = 1`
  - `doubloons: number = 0`
  - `tutorialComplete: boolean = false`
  - `graduated: boolean = false`
  - `loadout = { hullPaint = "HarborBlue", sails = "Canvas", figurehead = "Gull", flag = "Crew", cannonType = "Standard" }`
  - `ownedCosmetics: {[string]: true} = {HarborBlue, Canvas, Gull, Crew}`
  - `ownedWeapons = {Standard = true}`
  - `stats = { voyagesBanked = 0, chestsBanked = 0, valueBanked = 0, timesRobbed = 0, robberies = 0, shipsSunk = 0, protectedVoyagesLeft = 3 }`
  - `loginDay: number = 0`, `loginStreak: number = 0`
  - `receipts: {[string]: number} = {}` (M6 ledger)
  - `_lock: {jobId: string, at: number}?`

  Every field through M6 exists in v1, so later milestones need no migration. The voxel re-spec changes only content rows (Model, Color and Emblem fields). Profiles still store Ids only.
- **Hard rule:** unbanked cargo, carried items and floating loot never appear in any profile. BankService, ShipwrightService, ShopService and ReceiptService are the only writers. Every write adds to or spends from the writer's own session's profile. A salvage credit is an additive write to the victim's own profile, made by the server holding their session.
- **Migration:** none (new store). When M3 lands, the Game Master sets `gamemaster/foreman.json` `dataSchemaFile` to `src-mirror/ServerScriptService/Services/PlayerData.luau`.
- **Unsure:** no.

## Monetization (design only, M6)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| Hull paint (per row in ShopItems with `productKey`) | Developer product | if not in `receipts[purchaseId]`: add paint Id to `ownedCosmetics` and write the ledger in the same UpdateAsync | R$ TBD | none |
| Sail pattern (per row) | Developer product | same | R$ TBD | none |
| Figurehead (per row; a voxel model) | Developer product | same | R$ TBD | none |
| Flag bundle | Developer product | same | R$ TBD | none |
| Private server (friends' open sea) | Roblox private servers | engine. MatchmakingService treats `PrivateServerOwnerId ~= 0` as OpenSea | R$ TBD | none |

All prices are R$ TBD (pricing gate). There are no paid random items, no paid currency and no gameplay advantage for sale. Robux items are cosmetic and can never be stolen. Product ids must be real before M6 builds: content-lint C1 blocks id 0.

## World Layout
**Ground planes.** The sea surface is Y=0 (`World.SeaLevelY`). The pier deck, the beach and the hut floor base are at Y=4 (the hut floor top is Y=5). The cove-arm grass is at Y=20.

**Streaming:** on (`StreamingEnabled = true`, `StreamingMinRadius 256`, `StreamingTargetRadius 1024`), chosen now because M5's open sea needs it:
- Player ships use `PersistentPerPlayer`: persistent for their owner and Atomic for everyone else.
- `Workspace.Map.Shore` and `Workspace.Map.HarborCove.Lighthouse` are Models with `ModelStreamingMode = Persistent`: the landmarks and the shore never stream out from under a ship (30 parts).
- Clients only use CollectionService signals and `WaitForChild`.

**Lighting (global, M1):**
- `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, `EnvironmentDiffuseScale 1`, `EnvironmentSpecularScale 0.6`, `GlobalShadows true`
- Atmosphere: `Density 0.28`, `Offset 0.15`, `Color #C9E3F2`, `Decay #7FA6C0`, `Glare 0.2`, `Haze 1.2`
- Terrain water: `WaterColor #1C7C8C`, `WaterTransparency 0.4`, `WaterReflectance 0.35`, `WaterWaveSize 0.1`, `WaterWaveSpeed 6`
- Voxel palette (`src/hold-fast/palette.mjs`; SmoothPlastic, with Neon only for L):

  | Key | Hex | Use |
  |---|---|---|
  | P, p, q | #A8743F, #BB8651, #95622D | planks |
  | H, h | #6B3F22, #592F11 | hull |
  | R, r | #5A3A22, #492A12 | rails, pilings |
  | S | #F2EBDD | sails |
  | B | #2E6FB5 | stripe, flags, signs |
  | E, e | #E8483B, #D23128 | buoy red |
  | W, w | #F5F5F5, #E1E1E1 | white |
  | L | #FFD27A | lamps (Neon) |
  | U, u | #C99A62, #B68850 | hut walls |
  | O, o | #4F6D8A, #3E5C78 | roof |
  | M, m | #3A3F45, #4A4F55 | iron |
  | Y, y, z | #E0A526, #F4B841, #CC9200 | gold |
  | I | #BFE3F5 | glass |
  | A, a | #E8D39A, ≈#D4C087 | sand |
  | K, k | #7D7F7A, ≈#6C6D69 | rock |
  | G | #6FA84F | grass |

  "≈" means hand-computed with the shade.mjs formula. If `node` prints a value that differs by a digit, palette.mjs wins.

**Terrain policy [M1]: water only.** `Workspace.Terrain:FillBlock(CFrame.new(0,-24,-322), Vector3.new(1200,48,1156), Enum.Material.Water)`: x -600..600, z -900..256, y -48..0. Players swim in it. Everything solid is a grid-aligned voxel Part in `Workspace.Map.Shore`, never Terrain: seabed, beach, shore steps, cove arms and rocks. Isles (M4/M5) are stepped voxel tiers.

**Voxel build rules (Hold Fast)**
1. **Tool.** `ServerStorage.VoxelKit.VoxelBuilder` (Source = `T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau`), run in Edit through `execute_luau`. Pass the JSON from `models/hold-fast/<Name>.json` as a leveled string: `VB.build(VB.decode(json), { parent = <inside Workspace>, pivot = <CFrame>, mode = "parts"|"union", variant = <optional> })`. The root Model gets `WorldPivot = pivot`, so a later `PivotTo` moves it the same way.
2. **Modes.** Use `union` mode when every named part tolerates a box-shaped collider (union collision is `CollisionFidelity.Box`). Use `parts` mode for walkable floors, rails that keep players aboard, and anything scripts hide, recolour or attach to. In union mode a single-box named part stays a Part, so scripted Lamps stay Parts.
3. **Selective union.** For the Sloop and the hut, the model is built in `parts` mode, then only the named parts listed below are fused, with the same call VoxelBuilder uses:
   ```lua
   -- execute_luau, Edit; root = the built Model, name = a named child Model, props = its props to re-apply
   local group = root:FindFirstChild(name)
   local parts = {}
   for _, c in group:GetChildren() do if c:IsA("BasePart") then table.insert(parts, c) end end
   local first = table.remove(parts, 1)
   local ok, u = pcall(function() return first:UnionAsync(parts, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise) end)
   if ok and u then
   	u.Name = name; u.UsePartColor = false; u.Anchored = true
   	for k, v in props do (u :: any)[k] = v end
   	u.Parent = root; group:Destroy()
   else warn("union failed: " .. name) end -- keep the Model; report the fallback and its part count
   ```
4. **Names.** Rename every root Model to its placement name (PierSection01..12, LampPost1..4, BuoyLeft/BuoyRight, Barrel1, FlagLeft and so on).
   - **Flatten** Bollard and Gangplank into `BerthN`: move their children into BerthN and destroy the empty root. `BerthN.Bollard` and `BerthN.Gangplank` are then the single tagged Parts.
   - Never leave two siblings with the same name.
5. **Allowed classes.** No MeshPart, WedgePart or CornerWedgePart, and no Part with `Shape ~= Block`. The named exceptions:
   - `TrussPart` ladders: the engine's climbing needs them. SmoothPlastic #5A3A22, `Style = AlternatingSupports`.
   - `Seat`s: invisible.
   - `SpawnLocation`: a Block box.
   - Terrain water.
   - Lights, ParticleEmitters, Beams and SurfaceGuis. SurfaceGuis carry icons, numerals and the owner's display name, never player-typed text.
6. **Anchoring.** Every world piece is Anchored. The Sloop template is Anchored until ShipRegistry unanchors it.
7. **Functional parts are not voxel.** Invisible functional parts (ShipPivot, GateTrigger, HullRoot, AboardVolume, seats, colliders, ChestSpawn) are `Transparency 1` boxes the world-builder adds.

**Voxel asset map** (pivot = model origin; props' origin is the centre of their base; all rotations identity unless stated):

| World object (path) | Model | Grid | Mode | Pivot CFrame | BaseParts |
|---|---|---|---|---|---|
| HarborCove.Pier.PierSection01..12 | PierSection.json | 1 | parts (walkable deck) | `CFrame.new(0,0,114+12k)`, k=1..12 (z 126..258) | 20 each = 240 |
| HarborCove.BerthN.Bollard + BollardTrim | Bollard.json | 0.5 | union, flattened | Berth table | 2 each = 8 |
| HarborCove.BerthN.Gangplank + GangplankTrim | Gangplank.json (to author; box spec below) | 0.5 | union, flattened | Berth table | 2 each = 8 |
| HarborCove.BerthN.BerthSign | BerthSign.json (to author; box spec below) | 0.5 | union | Berth table | 2 each = 8 |
| HarborCove.LampPost1..4 | LampPost.json | 0.5 | union | (±11,4,240), (±11,4,124) | 3 each = 12 |
| HarborCove.HarbormasterHut | HarbormasterHut.json | 1 | parts + union Walls, Roof + 3 colliders | `CFrame.new(-60,4,290)` | 19 |
| HarborCove.Lighthouse | Lighthouse.json | 1 | union | `CFrame.new(180,20,80)` | 5 |
| HarborCove.Decor.Barrel1..4 | Barrel.json | 0.5 | union | Decor list | 1 each = 4 |
| HarborCove.Decor.Crate1..4 | Crate.json | 0.5 | union | Decor list | 1 each = 4 |
| Shore.Boulder1..6 | Boulder.json (to author; box spec below) | 1 | union | Shore list | 1 each = 6 |
| BuoyCourse.<Gate>.BuoyLeft / BuoyRight | Buoy.json (BuoyRight: `variant = "White"`) | 0.5 | union | `CFrame.new(x,0,z)`, Gate table | 2 each = 16 |
| BuoyCourse.FinishGate.FlagLeft / FlagRight | FinishFlag.json (to author; box spec below) | 1 | union | `CFrame.new(-56,0,-600) * CFrame.Angles(0,math.pi,0)`; `CFrame.new(56,0,-600)` | 3 each = 6 |
| ServerStorage.ShipTemplates.Sloop | Sloop.json | 1 | parts + union of 6 decor parts | built at `CFrame.new(300,0,0)` | 172 voxel + 5 functional = 177 |
| ServerStorage.LootModels.Chest* [M4] | ChestSmall / ChestCaptain / ChestGilded.json | 0.5 | union (built in Workspace, then moved) | built at `CFrame.new(300,0,40)` | 2 each (Base, Lid) |

**To author** (the Game Master authors with voxlib.mjs and a render review. For the M1 items the box specs in this document are the contract, and the world-builder may build them box by box if the JSON is not there yet):

| Asset | Milestone | Grid | Size (studs) | Named parts | BaseParts |
|---|---|---|---|---|---|
| Gangplank.json | M1 | 0.5 | 9 x 1.5 x 8 | `Gangplank` (1 box, p), `GangplankTrim` (2 battens, q) | 2 |
| BerthSign.json | M1 | 0.5 | 1 x 6 x 4 | `SignPost` (R), `SignBoard` (B; SurfaceGui) | 2 |
| Boulder.json | M1 | 1 | 6 x 4 x 5 | `Boulder` (k base course, K above; 4 boxes) | 1 |
| FinishFlag.json | M1 | 1 | 7 x 16 x 5 | `FlagFloat` (W body, B band), `FlagPole` (R), `FlagCloth` (B) | 3 |
| Cannon.json | M2 | 0.5 | 2 x 2.5 x 5.5 | `CannonCarriage` (R/r/M), `CannonBarrel` (M/m, along -X) | 2 |
| HolePatch.json | M2 | 0.5 | 3 x 2 x 0.5 | `HolePatch` (three planks p/q, iron nail row M) | 1 |
| Sloop.json Rails re-author | M2 | 1 | four 2-stud gun ports per side (below) | `Rails` | about 44 (measure) |
| FigureheadDolphin.json, FigureheadTurtle.json | M3 | 1 | inside the gull envelope x -2..2, y 2..7, z -37..-32 in the **Sloop frame** (origin = HullRoot); never intersects the Bowsprit | `Figurehead` (at most 8 keys) | 1 each |
| FigureheadPlinth.json | M3 | 1 | 3 x 3 x 3 | `Plinth` (R/r) | 1 |
| FlagStar.json, FlagWave.json | M3 | 0.5 | on both MastFlag faces, x -1.5..-1 and 1..1.5, y 41.5..43.5, z -2..1 (Sloop frame) | `FlagEmblem` (one key) | 1 each |
| CargoRack.json | M4 | 1 | two racks, each 4 x 1 x 12, at x -9..-5 and 5..9, y 5..6, z 6..18 (Sloop frame), plus 1-stud rims | `RackPort`, `RackStarboard` (single q), `RackTrim` (R) | 3 |
| JettySection.json | M4 | 1 | 8 x 10 x 12 (deck y 3..4 in 2-stud boards; pilings at x ±3, y -6..3) | `Deck` (walkable, about 8 boxes), `Pilings` | 9 (Pilings union) |
| PalmTree.json | M4 | 1 | 6 x 12 x 6 | `Trunk` (voxel staircase curve, H/h), `Fronds` (G) | 2 |
| ShopStall.json | M6 | 1 | 8 x 8 x 6 | `ShopCounter` (single), `Awning`, `Posts`, `Goods` | about 4 |

### Shore [M1]  (Workspace.Map.Shore, a Model with ModelStreamingMode Persistent)
- **Position:** Vector3(0, -16, -322) center. **Dimensions:** 1200x72x1156 studs (seabed to arm grass, z -900..400).
- **Materials** (SmoothPlastic): dry sand A #E8D39A, wet sand a ≈#D4C087, rock K #7D7F7A, rock waterline band k ≈#6C6D69, grass G #6FA84F.
- **Lighting:** none (daylight).
- **Part count:** 25. **Voxel assets:** Boulder (to author). **Assets:** none.
- **Connections:**
  - The shore steps rise from the water (top -2) to the beach (top 4) in 1-stud risers on 2-stud treads, z 244..256. They are the swim-out path.
  - The pier meets the beach at z 256..264 (HarborCove).
  - The cove mouth is x -139..139 at z 59.
- **Key objects** (Parts; center and size; bottoms rest on the seabed top y -48):

  | Part | Size | Center | Spans | Colour |
  |---|---|---|---|---|
  | Seabed | (1200,4,1156) | (0,-50,-322) | y -52..-48, z -900..256 | a |
  | ShoreStep1 | (520,46,2) | (0,-25,245) | z 244..246, top -2 | a |
  | ShoreStep2 | (520,47,2) | (0,-24.5,247) | z 246..248, top -1 | a |
  | ShoreStep3 | (520,48,2) | (0,-24,249) | z 248..250, top 0 | a |
  | ShoreStep4 | (520,49,2) | (0,-23.5,251) | z 250..252, top 1 | A |
  | ShoreStep5 | (520,50,2) | (0,-23,253) | z 252..254, top 2 | A |
  | ShoreStep6 | (520,51,2) | (0,-22.5,255) | z 254..256, top 3 | A |
  | BeachWest | (248,52,144) | (-136,-22,328) | x -260..-12, z 256..400, top 4 | A |
  | BeachEast | (248,52,144) | (136,-22,328) | x 12..260, z 256..400, top 4 | A |
  | BeachUnderPier | (24,51,8) | (0,-22.5,260) | x -12..12, z 256..264, top 3 (the pier deck rests on it) | a |
  | BeachMid | (24,52,136) | (0,-22,332) | x -12..12, z 264..400, top 4 | A |
  | WestArm.ArmRock | (120,64,200) | (-200,-16,160) | x -260..-140, y -48..16, z 60..260 | K |
  | WestArm.ArmWaterline | (122,2,202) | (-200,0,160) | y -1..1, 1 stud proud | k |
  | WestArm.ArmTier | (110,3,190) | (-200,17.5,160) | y 16..19 | K |
  | WestArm.ArmGrass | (100,1,180) | (-200,19.5,160) | x -250..-150, y 19..20, z 70..250 | G |
  | EastArm.ArmRock / ArmWaterline / ArmTier / ArmGrass | as West | x mirrored to +200 | the lighthouse stands on EastArm grass | K / k / K / G |

- **Boulders** (Boulder.json, union, pivot = base centre):
  - Boulder1 (-120,4,300), Orientation (0,0,0)
  - Boulder2 (110,4,330), (0,90,0)
  - Boulder3 (-90,4,372), (0,180,0)
  - Boulder4 (-210,20,110), (0,0,0)
  - Boulder5 (225,20,200), (0,270,0)
  - Boulder6 (-175,20,232), (0,90,0)

  Box spec, local, 1-stud grid: k x -3..3, y 0..1, z -2..3; K x -3..3, y 1..2, z -2..3; K x -2..2, y 2..3, z -2..2; K x -1..2, y 3..4, z -1..1.
- Overlaps are deliberate and hidden: the shore steps and beach blocks run into the arm rock, and every overlapping top face sits inside another part. The only coplanar pair, pier deck over beach, is solved by BeachUnderPier (top 3).
- **Character:** a toy-block cove, with sand stepping down into teal water between two grassy rock arms.
- **Life:** ambient, the lighthouse beam sweeps across the arms. Reactive, a swimmer can walk out of the sea up the shore steps anywhere along the beach.

### HarborCove [M1]  (Workspace.Map.HarborCove)
- **Position:** Vector3(56, 20, 187) center. **Dimensions:** 258x52x226 studs, the bounding box from Crate4 (x -72) to the lighthouse (x 185), pilings (y -6) to the lighthouse roof (y 45), z 75..299.
- **Floor / walls / accent** (voxel palette, SmoothPlastic):
  - Pier planks P/p/q #A8743F/#BB8651/#95622D, pilings R/r/H.
  - Hut walls U/u #C99A62/#B68850, roof O/o #4F6D8A/#3E5C78.
  - Bollards M/m #3A3F45/#4A4F55. Lamps L #FFD27A Neon. Signs B #2E6FB5.
- **Lighting:**
  - 4 PointLights (Range 20, Brightness 1.5, #FFD27A), one inside each `LampPostN.Lamp`, at (-11,10.0,240), (11,10.0,240), (-11,10.0,124), (11,10.0,124). The lamp centre is 6.0 studs above the pier top at y 4.
  - Lighthouse: `LighthouseLamp.BeamAttachment` at (180,38.5,80) with a SpotLight (Range 60, Angle 30, Brightness 4, #FFD27A, Face Front).
- **Part count:** 313. **Voxel assets:** PierSection, Bollard, LampPost, HarbormasterHut, Lighthouse, Barrel, Crate; to author: Gangplank, BerthSign. **Assets:** none.
- **Connections:**
  - Pier ↔ beach: the pier deck (y 3..4, z 120..264) rests on `Shore.BeachUnderPier` (top 3) for z 256..264 and meets `Shore.BeachMid` (top 4) flush at z 264. The walking surface is continuous at Y=4 with 8 studs of plan overlap.
  - Pier ↔ ship: each gangplank (x ±9..±18, top y 5) overlaps the pier by 3 studs and the moored ship's deck by 3 studs, inside the ship's 10-wide gangway gap.
  - Beach ↔ hut: the open front faces +X at world x -52, 10 wide (z 285..295) and 9 tall (y 5..14), with a 1-stud step up from the beach (4) to the floor (5).
  - The cove mouth at z 59 opens to BuoyCourse (open water).
- **Key objects:**
  - `Pier` (Folder): `PierSection01..12`, PierSection.json in parts mode, pivots `CFrame.new(0,0,114+12k)`:
    - The deck spans x -12..12, y 3..4 (top 4), z 120..264.
    - Pilings sit at x ±11 (x ±10..±12) and z = section centre ±1, y -6..3.
  - `Berth1..4` (Model each), containing after flattening:
    - `ShipPivot`: Part 1x1x1, Transparency 1, CanCollide/CanQuery/CanTouch false, Orientation (0,0,0), so the bow points north.
    - `Bollard`: Part (the voxel core, 2x2x1, centre 1 stud above the base). Tags `Berth` and `Interactable`. Child `BoardPrompt`: ActionText "Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
    - `BollardTrim`: the union around the core; the 3x3x3 bollard's rounding, foot, cap lip and dome.
    - `Gangplank`: Part (9,1,8), top y 5. Tag `Gangplank`, CollisionGroup `Gangplanks`.
    - `GangplankTrim`: union of two side battens, CollisionGroup `Gangplanks`.
    - `BerthSign` (Model): `SignPost` + `SignBoard`, with a SurfaceGui big white numeral facing the pier centreline.

    | Berth | ShipPivot | Bollard pivot (base) | Gangplank pivot (base) | BerthSign pivot (base), SurfaceGui Face |
    |---|---|---|---|---|
    | 1 | (-25,0,205) | (-10,4,197) | (-13.5,4,205) | (-11.5,4,213), Right |
    | 2 | (25,0,205) | (10,4,197) | (13.5,4,205) | (11.5,4,213), Left |
    | 3 | (-25,0,135) | (-10,4,127) | (-13.5,4,135) | (-11.5,4,143), Right |
    | 4 | (25,0,135) | (10,4,127) | (13.5,4,135) | (11.5,4,143), Left |

    The resulting Bollard core centre is (±10,5,197/127), the same prompt position as cycle 2.

    Box specs (local; origin = base centre):
    - Gangplank: `Gangplank` x -4.5..4.5, y 0..1, z -4..4, p #BB8651. `GangplankTrim` x -4.5..4.5, y 1..1.5, z -4..-3.5 and 3.5..4, q #95622D. At Berth 1 the plank spans x -18..-9, y 4..5, z 201..209.
    - BerthSign: `SignPost` x -0.5..0.5, y 0..3, z -0.5..0.5, R #5A3A22. `SignBoard` x -0.25..0.25, y 3..6, z -2..2, B #2E6FB5. World board: y 7..10.
  - `LampPost1..4`: LampPost.json in union mode at (-11,4,240), (11,4,240), (-11,4,124), (11,4,124). Children: `Post` (union), `Lamp` (a Part, the 1-stud Neon cube holding the PointLight) and `LanternFrame` (union).
  - `HarbormasterHut`: HarbormasterHut.json at `CFrame.new(-60,4,290)`, built in parts mode, then `Walls` and `Roof` are unioned (rule 3).

    | Child | Kind | World span | Notes |
    |---|---|---|---|
    | `Floor` | Model, 12 Parts | x -68..-52, y 4..5, z 284..296 | walkable, top 5 |
    | `Walls` | union | x -69..-52, y 5..20 | CanCollide/CanQuery/CanTouch false: visual only |
    | `Roof` | union | x -69..-51, y 14..22, z 283..297 | box collision starts above the 9-stud doorway |
    | `Counter` | Part, R #5A3A22 | x -56..-55, y 5..8, z 286..294, centre (-55.5,6.5,290) | THE shipwright counter: M3 parents `ShipwrightPrompt` here. There is no separate ShipwrightCounter |
    | `Sign` | Part, B | x -52..-51, y 14..17, z 286..294 | SurfaceGui Face Right, icon "⚓" |
    | `WallColliderBack` | invisible Part (1,10,12) at (-67.5,10,290) | x -68..-67 | Transparency 1, CanCollide true, CanQuery true, CanTouch false, Anchored |
    | `WallColliderNorth` | invisible Part (16,10,1) at (-60,10,284.5) | x -68..-52, z 284..285 | same properties |
    | `WallColliderSouth` | invisible Part (16,10,1) at (-60,10,295.5) | z 295..296 | same properties |

  - `Lighthouse`: Lighthouse.json in union mode at `CFrame.new(180,20,80)`, `ModelStreamingMode = Persistent`.
    - Tower (union, x 176..184, y 20..36).
    - Gallery (union, y 36..39).
    - `LighthouseLamp`: a Part, Neon 4x3x4, centre (180,38.5,80). Child Attachment `BeamAttachment` at its centre holds the SpotLight.
    - LampFrame (union) and Roof (union, y 40..45).
    - **The gallery is decor and not walkable.** At the corners, only 1 stud is clear between the frame posts and the rail, and nothing gives access (the door is dark voxels, with no stair or ladder). A later lookout would re-author the gallery with at least 3 studs clear.
  - `Decor` (Folder), union mode, pivot = base centre:
    - Pier end: Barrel1 (-9.5,4,250), Crate1 (-9.5,4,254), Barrel2 (9.5,4,254), Crate2 (9.5,4,250).
    - Hut: Barrel3 (-49.5,4,282.5), Crate3 (-46.5,4,282.5), Barrel4 (-49.5,4,297.5), Crate4 (-70.5,4,290).
    - The pier's centre lane x -8..8 stays clear, and every decor piece is at least 18 studs from the SpawnLocation.
  - `SpawnLocation`: see below.
- **Character:** a sunny toy-block harbor, where the only obvious path is the pier toward your own ship.
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, your berth's BoardPrompt and the arrow over your ship appear only for you.

### BuoyCourse [M1]  (Workspace.Map.BuoyCourse)
- **Position:** Vector3(0, 0, -300) center. **Dimensions:** 200x30x640 studs (z 20..-620).
- **Materials:** buoy floats E/e #E8483B/#D23128 (left) and the White variant #F5F5F5/#E1E1E1 (right), iron collar M, `Lamp` Neon (client-coloured); finish flags W float, B band, R pole, B cloth.
- **Lighting:** none added (daylight). The lamps are Neon.
- **Part count:** 26. **Voxel assets:** Buoy; to author: FinishFlag. **Assets:** none.
- **Connections:** the cove mouth at z 59 (open water, 278 wide) leads to Gate1 at z 0.
- **Key objects:** each of `Gate1`, `Gate2`, `Gate3` and `FinishGate` is a Model containing:
  - `BuoyLeft` and `BuoyRight`: Buoy.json in union mode (BuoyRight with `variant = "White"`), pivot on the waterline at (x, 0, z). Tag `Buoy`, attribute `GateIndex`. Children: `Float` (union; body y -3..3.5, 5-stud collar at the waterline) and `Lamp` (a Part, the 2-stud Neon cube, y 3.5..5.5, centre 4.5).
  - `GateTrigger`: Part (100,30,16), Transparency 1, CanCollide/CanTouch false, CanQuery false, Anchored. Tags `CourseGate` (attributes `GateIndex`, `IsFinish`) plus `Checkpoint` (Gates 1-3) or `Goal` (FinishGate).

  | Gate | GateTrigger center | BuoyLeft pivot | BuoyRight pivot |
  |---|---|---|---|
  | Gate1 | (0,10,0) | (-50,0,0) | (50,0,0) |
  | Gate2 | (-60,10,-200) | (-110,0,-200) | (-10,0,-200) |
  | Gate3 | (40,10,-400) | (-10,0,-400) | (90,0,-400) |
  | FinishGate | (0,10,-600) | (-50,0,-600) | (50,0,-600) |

  FinishGate also holds `FlagLeft` at `CFrame.new(-56,0,-600) * CFrame.Angles(0,math.pi,0)` and `FlagRight` at `CFrame.new(56,0,-600)`. FinishFlag.json in union mode; box spec (local, origin = waterline centre):
  - `FlagFloat`: W x -2.5..2.5, y -2..0, z -2.5..2.5, plus a B band y 0..1.
  - `FlagPole`: a Part, R, x -0.5..0.5, y 1..14, z -0.5..0.5.
  - `FlagCloth`: a Part, B, x 0.5..6.5, y 9..14, z -0.5..0.5. It flies outboard with its broad face toward approaching ships.
  - Child `BurstAttachment` at the cloth centre, holding ParticleEmitter `Burst` (Enabled false, Lifetime 2, palette gold #E0A526 and blue #2E6FB5).

  The relative turns between gates are at most 27°, and the gates are 100 wide and 200 apart.
- **Character:** a friendly slalom out to sea.
- **Life:** ambient, the buoys bob. Reactive, the next gate's lamps glow amber and passed gates go green (per player, client-side), and the finish flags burst.

### Ship template: Sloop [M1]  (ServerStorage.ShipTemplates.Sloop; runtime Workspace.Ships.Ship_<UserId>)
- **Build:** VoxelBuilder in parts mode into `Workspace.TemplateBuild` (Folder) at pivot `CFrame.new(300,0,0)`, in open water. Everything is Anchored and welded, then parented to `ServerStorage.ShipTemplates` and `TemplateBuild` is destroyed.
- **Dimensions:** 24 (x -12..12 with the ladders) x 57 (y -13..44 with the dropped anchor) x 79 (z -43..36) studs; bow at local -Z.
- **Frame:** local origin = HullRoot = waterline midship. Main deck top is local Y=5, quarterdeck top Y=8.
- **Part count:** 177 BaseParts = 210 voxel Parts, minus 44 fused into 6 unions (172), plus 5 functional parts. **Meshes:** 0.
- **Voxel named parts** (Sloop.json; local bounds in studs; every BasePart ends in CollisionGroup `Ships`):

  | Name | Built as | Local bounds | Role / props |
  |---|---|---|---|
  | HullBody | Model, 78 Parts | x -10..10, y -4..5, z -32..32 | hull + main deck (walkable). Density set on its BaseParts |
  | HullStripePort / HullStripeStarboard | Part each | x -10..-9 / 9..10, y 2..4, z -16..32 | HullPaint slot (M3) |
  | Keel | Part | x -1..1, y -6..-4, z -28..32 | |
  | Quarterdeck | Model, 20 | y 5..8, z 18..32 | walkable, top 8 |
  | QuarterdeckRamp | Model, 3 | x -4..4, y 5..8, z 12..18 | three 1-stud steps rising to +Z (8-wide walkway) |
  | Rails | Model, 40 | y 5..8, main-deck rim z -31..18 | gangway gaps z -5..5 both sides |
  | QuarterdeckRails | Model, 10 | y 8..11 | |
  | MainMast | Part | x -1..1, y 5..41, z -3..-1 | |
  | MainYard | Part | x -11..11, y 37..39, z -4..-3 | |
  | SailFull | Part | x -9..9, y 12..37, z -4..-3 | CanCollide/CanQuery false, Massless; **Transparency 1 in the template** |
  | SailHalf | Part | y 25..37 | same; Transparency 1 |
  | SailFurled | Part | y 35..37, z -5..-3 | same; visible (spawn state) |
  | MastFlag | Part | x -1..1, y 41..44, z -3..2 | Flag slot; OwnShipMarker adornee |
  | Bowsprit | **union** of 4 | y 5..9, z -43..-26 | CanCollide false, CanQuery false |
  | Figurehead | **union** of 7 (voxel gull) | x -2..2, y 2..7, z -37..-32 | CanCollide false, CanQuery false; swap slot (M3) |
  | HelmPedestal | Part | x -1..1, y 8..11, z 26..28 (centre (0,9.5,27)) | tag `Interactable` (InteractKind "Helm"); child `HelmPrompt`: ActionText "Take helm", E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false |
  | HelmWheel | **union** of 9 | x -3..3, y 8..14, z 25..26 | CanCollide false, CanQuery false |
  | Capstan | **union** of 6 | x -2..2, y 5..7, z -14..-10 (centre (0,6,-12)) | collides; walkthrough nav target |
  | RudderBlade | Part | x -1..1, y -5..2, z 32..36 | |
  | AnchorRaised | **union** of 9 | x -11..-10, y 0..7, z -19..-14 | CanCollide/CanQuery false, Massless; **Transparency 1 in the template** |
  | AnchorDropped | **union** of 9 | same x/z, y -13..-6 | same props; **visible in the template** |
  | AnchorRope | Part | x -11..-10, y -6..4, z -17..-16 | same props; **visible in the template** |
  | SternLantern | Part, Neon | x -1..1, y 11..13, z 31..33 | PointLight Range 16, #FFD27A |
  | BowLantern | Part, Neon | y 6..8, z -31..-29 | |
  | NamePlate | Part | x -4..4, y 2..4, z 32..33 | SurfaceGui Face Back with `NameLabel` |

- **Functional parts** (world-builder adds; not voxel):
  - `HullRoot`: Part (2,2,2) at (0,0,0), Transparency 1, CanCollide/CanQuery/CanTouch false. It holds these Attachments:
    - `DriveAttachment` at (0,0,0).
    - `BoardPoint` at (0,8.5,5).
    - `WakeAttachment` at (0,0.5,37) with ParticleEmitter `Wake`: foam #F5F5F5, Rate 0, Lifetime 1.5, Speed 2, EmissionDirection Back.
    - [M2] `HoleSlot1..6` at (±10.25, 2, -12 / 4 / 20).
  - `AboardVolume`: (20,16,64) at (0,13,0), Transparency 1, CanCollide/CanTouch/CanQuery false, Massless.
  - `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), Orientation (0,0,0) (faces -Z), Transparency 1, CanTouch false.
  - `LadderPort` / `LadderStarboard`: TrussPart (2,12,2) at (∓11,-1,0), so y -7..5 is flush with the deck in the gangway gap. SmoothPlastic #5A3A22, Style AlternatingSupports. Tag `Interactable` (InteractKind "Climb"). Child `ClimbPrompt`: ActionText "Climb aboard", E, HoldDuration 0.3, MaxActivationDistance 8, RequiresLineOfSight false.
- **Welds:** every BasePart except HullRoot gets a WeldConstraint `RootWeld` (Part0 HullRoot, Part1 itself), parented to that part: 176 welds. `PrimaryPart = HullRoot`. Template parts are stored Anchored; ShipRegistry unanchors them after `PivotTo`.
- **Connections:**
  - The gangway gaps (10 wide) meet the berth gangplanks at local z 0 (x ±10 deck edge).
  - The ladders sit in the gangway gaps.
  - The deck, ramp and quarterdeck form one walkable path.
- **Character:** a chunky toy voxel sloop, readable from 100 studs.
- **Life:** ambient, the rocking roll and the wake. Reactive, sails and anchor swap with your commands and the lanterns glow.

**Later zones** (layout fixed now; interiors belong to their TYPE C)
- **SparringWaters [M2]:** no world parts; the AI route in `Content.AiRoutes` runs west of the course, x -300..-150, z -200..-650. The template gains these (+13 parts per ship):
  - **Gun ports:** re-author `Sloop.json` `Rails` with four 2-stud gun ports per side at z -9..-7 and -14..-12. Cut the posts to a sill at y 5..6 and remove the cap.
  - **Four cannons** from Cannon.json (union): `CannonPort1/2` at (-7,5,-8) and (-7,5,-13), barrel toward -X; `CannonStarboard1/2` at (7,5,-8) and (7,5,-13), rotated 180°. Each cannon has these parts:
    - `CannonCarriage`: holds the `CannonPrompt`.
    - `CannonBarrel`: CanCollide false.
    - `AimMotor`: a Motor6D at the trunnion.
    - `CannonSeat`: a Seat (2,1,2) at (∓4.5, 5.5, same z), Transparency 1, CanTouch false.
  - **`BailHatch`:** a Part (4,0.5,4) at (0,5.25,-7), q #95622D, with `BailPrompt`.
- **HarborCove additions [M3]:**
  - `ShipwrightPrompt` on `HarbormasterHut.Counter` (ActionText "Shipwright", E, MaxActivationDistance 10, RequiresLineOfSight false), plus tag `Interactable` (InteractKind "Shipwright").
  - `FigureheadDisplay` (Folder): `Plinth1..3` (FigureheadPlinth.json, union) at (-65,4,279), (-60,4,279), (-55,4,279), tops at y 7. On each, a clone of `ShipParts.Figureheads.<Id>` pivoted to `CFrame.new(x,5,313.5)`: the Sloop-frame envelope then lands at y 7..12 and z 276.5..281.5 over the plinth, facing north. Anchored, CanCollide false.
  - About +6 parts.
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, center (-380,*,-760)):
  - **Stepped voxel tiers.** Each tier is two crossing boxes of one colour, a chunky octagon:

    | Tier | Boxes | y | Top | Colour |
    |---|---|---|---|---|
    | T0 | (140,49,100) + (100,49,140) | -48..1 | 1 | a |
    | T1 | (120,1,84) + (84,1,120) | 1..2 | 2 | A |
    | T2 | (104,1,72) + (72,1,104) | 2..3 | 3 | A |
    | T3 | (88,1,60) + (60,1,88) | 3..4 | 4 | A |
    | T4 | (72,1,50) + (50,1,72) | 4..5 | 5 | G |
    | T5 | (56,1,40) + (40,1,56) | 5..6 | 6 | G |

    All are centred at x -380, z -760. That makes 12 parts.
  - **`LandingJetty`:** 4 JettySections at (-380,0,-710), (-380,0,-698), (-380,0,-686), (-380,0,-674). The deck spans z -716..-668, top 4, flush onto T3's edge (36 parts).
  - **8 `ChestSpawn` Parts** (2,1,2), Transparency 1, non-colliding, CanQuery false, centred at y 6.5 on a radius-15 ring around (-380,-760).
  - **6 PalmTrees** (union) at (-356,5,-760), (-404,5,-760), (-380,5,-736), (-380,5,-784), (-363,5,-743), (-397,5,-777).
  - **4 Boulders** at (-345,1,-730), (-420,1,-790), (-330,1,-770), (-425,1,-735).
  - About 72 parts.
  - **Harbor `BankZone`:** a Part (Transparency 1, non-colliding, tags `BankZone` and `SafeZone`), (100,40,160) at (0,10,170), covering berths 1-4.
  - **The template gains (+4 parts per ship):**
    - `HoldHatch`: a Part (4,0.5,4) at (0,5.25,8), q, with Stow and Bank prompts.
    - `CargoRack` (CargoRack.json): `RackPort` x -9..-5 and `RackStarboard` x 5..9, both y 5..6, z 6..18. Each holds 3 slot Attachments at z 8, 12, 16 (`Slot1..3` port, `Slot4..6` starboard), with chests facing the centre lane, plus the M5 `StealPrompt`. `RackTrim` is a union.
    - The centre lane x -5..5 stays clear from the gangway to the ramp.
  - **Chests** (LootModels, union):
    - `Base` (union) is the PrimaryPart. `Lid` (union) hangs on `LidMotor` (Motor6D, Part0 Base, Part1 Lid). C0 and C1 are the hinge line at the back top edge of the base, in the chest frame (origin = base centre): (0,1,0.75) for Small, (0,1,1) for Captain and (0,1,1.25) for Gilded.
    - A positive X rotation of `LidMotor.Transform` raises the front edge.
- **OpenSea [M5]:**
  - **Water** is enlarged to x -2000..2000, z -3000..256. The Seabed becomes 4 tiles (2000,4,1628), because Parts max out at 2048 per axis.
  - **Outposts:** `OutpostEast` (1200,4,-1600) and `OutpostWest` (-1200,4,-2200). Each has:
    - an 8-part tier isle and a dock of 6 JettySections;
    - a HarbormasterHut as the bank office (19);
    - 2 LampPosts;
    - a BankZone+SafeZone Part;
    - a ShopStall as the shipwright stall.
    - About 92 parts each.
  - **Isles:** `IsleNorth` (0,4,-2600) and `IsleEast` (900,4,-900): tiers 12, 4 palms, 3 boulders, 8 ChestSpawn. About 31 each.
  - **HarborCove Pier2** at x 80 (x 68..92, z 192..264, 6 PierSections):
    - It carries `Berth5` (ShipPivot (55,0,205)) and `Berth6` (ShipPivot (105,0,205)), with the Berth-table offsets mirrored about x 80, plus 2 LampPosts.
    - `Shore.BeachEast` splits around it the same way Pier 1 is handled: BeachUnderPier2 top 3 at z 256..264, BeachMid2 top 4 from z 264.
    - The harbor BankZone grows to (220,40,160) at (40,10,170).
    - About 143 parts.
- **ShopStall [M6]:** HarborCove at (40,4,290) (ShopStall.json), about 5 parts.

### SpawnLocation
`Workspace.Map.HarborCove.SpawnLocation` at Vector3(0, 4.5, 232):
- Size (6,1,6), SmoothPlastic #2E6FB5, no Decal child, `Neutral = true`, `Duration = 0`.
- **Orientation (0,0,0)**, so the default LookVector points -Z. The player faces north up the pier. Berths 1 and 2 are 27 studs ahead, left and right, and the owned ship carries the arrow marker.
- Verify `dot(spawn.CFrame.LookVector, (Berth1.ShipPivot.Position - spawn.Position).Unit) > 0.7` (expected 0.728).

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Berth [M1] | Part (`BerthN.Bollard`, the flattened voxel core) | HarborCove | 4 | BerthIndex: number = 1..4 | berth assignment, BoardPrompt | world-builder |
| Gangplank [M1] | Part (`BerthN.Gangplank`) | HarborCove | 4 | BerthIndex: number = 1..4 | collision-group check | world-builder |
| CourseGate [M1] | Part (GateTrigger) | BuoyCourse | 4 | GateIndex: number = 1..4; IsFinish: boolean = false (true on FinishGate) | gate boxes | world-builder |
| Checkpoint [M1] | Part (GateTrigger) | BuoyCourse | 3 (Gate1-3) | — | GameStateBridge markers() | world-builder |
| Goal [M1] | Part (FinishGate.GateTrigger) | BuoyCourse | 1 | — | markers() | world-builder |
| Buoy [M1] | Model (BuoyLeft/BuoyRight) | BuoyCourse | 8 | GateIndex: number | client bob and lamp colour | world-builder |
| Interactable [M1] | Part | HarborCove Bollards (4) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
| Ship [M1] | Model | Workspace.Ships (runtime) | 0 in Edit; 1 per player | OwnerUserId: number; ShipId: string = "Ship_<UserId>"; BerthIndex: number; SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number; NextGateRelDeg: number | all ship lookups (`VoxelParts.shipOf`) | ShipRegistry |
| AiShip [M2] | Model | Workspace.Ships | 1 | Route: string = "Sparring" | AI | AiShipService |
| ChestSpawn [M4] | Part | TreasureIsle | 8 | — | chest points | world-builder |
| BankZone [M4] | Part | HarborCove (+Outposts M5) | 1 (+2) | — | banking area | world-builder |
| SafeZone [M5] | Part | HarborCove, Outposts | 3 | — | no steal, no damage | world-builder |

## UI Brief
```
ShipHud (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true)          [M1]
  TutorialPanel   Frame  Pos (0.30,0.02) Size (0.40,0.09)  StepIcon, StepText, StepCounter (TextLabels)
  CompassBar      Frame  Pos (0.35,0.12) Size (0.30,0.05)  HeadingLabel, GateArrow (TextLabel "▲", Rotation = NextGateRelDeg), SpeedLabel
  Toast           TextLabel Pos (0.30,0.19) Size (0.40,0.06)
  ReturnButton    TextButton Pos (0.02,0.12) Size (0.16,0.12)  "⤴ Ship"
  ActionButton    TextButton Pos (0.41,0.62) Size (0.18,0.13)  text = prompt.ActionText
  HelmPanel       Frame Pos (0,0) Size (1,1) BackgroundTransparency 1, Visible false
    SailColumn    Frame Pos (0.02,0.20) Size (0.11,0.42)
      SailUpButton   (1,0.36) at (0,0)      SailGauge (1,0.20) at (0,0.40) with Pip0..Pip2     SailDownButton (1,0.36) at (0,0.64)
    RudderRow     Frame Pos (0.27,0.78) Size (0.46,0.18)
      RudderGauge (1,0.25) at (0,0) with Pip-2..Pip2 (named PipL2, PipL1, PipC, PipR1, PipR2)
      RudderLeftButton (0.30,0.70) at (0,0.30)  RudderCenterButton (0.30,0.70) at (0.35,0.30)  RudderRightButton (0.30,0.70) at (0.70,0.30)
    AnchorButton     Pos (0.86,0.28) Size (0.12,0.13)
    LeaveHelmButton  Pos (0.86,0.44) Size (0.12,0.12)
  HudController   LocalScript
```
- **luau-scripter wires:** creates every instance above at these Scale sizes, sets the glyph text (▲▼ ◀ ● ▶ ⚓ ⤵), and handles visibility, attributes and remotes as in HudController.
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, colours from the palette, and one `UIAnimations` LocalScript (step-done pulse, gate-passed toast slide). The UI keeps the design system's panels; voxel is world-only.
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the mobile thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **Text input:** no TextBox anywhere. M3 ShipwrightGui, M5 CrewGui (a player list) and M6 ShopGui are all pick-from-list.

## Signature Moments
1. **First sail.** Trigger: the first `SailNotch` change from 0 to 1.
   - The furled voxel bundle hides and the half sail shows. The full sail shows at notch 2.
   - The wake foam starts astern, and the speed readout climbs over about 4 s.
   - Afterwards the player knows the ship obeys the buttons.
   - Built by: ShipVisuals (scripter); the single-Part sails (world-builder, from Sloop.json); a HUD pulse (ui-designer).
2. **Buoy line.** Trigger: the hull enters the next GateTrigger while you are aboard.
   - The cube lamps flip from amber to green, and a toast shows "Gate 2/4".
   - At the finish, both finish flags fire their `Burst` emitters for 2 s on the client. The tutorial reaches 8/8.
   - Built by: CourseService and ShipVisuals (scripter); buoys and FinishFlags (world-builder); the toast animation (ui-designer).
3. **The raid [M5].** Trigger: a 2 s StealPrompt hold on a rack.
   - The voxel chest leaves the victim's rack and rides on the thief's shoulder with a glow.
   - The victim sees a red revenge marker for 3 min.
   - A splash knocks the chest into the sea, where it bobs with a Beam beacon.
   - Built by: StealService and CargoService (scripter); LootModels (world-builder).

## Connection Point
No new area this cycle. The re-spec changes how existing areas join, so here are the joints as the world-builder must build them:
- **From HarborCove.Pier to Shore:**
  - The pier deck (y 3..4, x -12..12) runs to z 264.
  - `Shore.BeachUnderPier` (top 3) supports it at z 256..264, and `Shore.BeachMid` (top 4) continues from z 264.
  - Mechanism: walk. The surface is continuous at Y=4.
- **From HarborCove.BerthN to the moored ship:**
  - The Gangplank Part spans x ±9..±18 at y 4..5, over the ship's gangway gap (local z -5..5).
  - Mechanism: walk. `Gangplanks` never collide with `Ships`. The ladder top is flush at y 5.
  - Second path: BoardPrompt on `BerthN.Bollard`.
- **From the sea to Shore:**
  - `ShoreStep1..6` (tops -2..3, 1-stud risers, z 244..256).
  - Mechanism: swim, then walk up.
  - The first step is 3 studs clear of the Berth 1/2 rudder (world z 241).
- **From Shore/HarborCove to BuoyCourse:**
  - The cove mouth, x -139..139 at z 59, is open water to Gate1 at z 0.
  - Mechanism: sail.
- **From Shore to HarbormasterHut:**
  - The open front at x -52, z 285..295, y 5..14.
  - Mechanism: walk up one 1-stud step. Trigger (M3): `ShipwrightPrompt` on `Counter`.

## Script Modifications
The Scripts Detail above is the full spec. This section lists what the voxel re-spec changed against the cycle-2 design. Nothing is built yet, so "CURRENTLY" means the cycle-2 document.

**VoxelParts (NEW) — ReplicatedStorage.Shared.VoxelParts [M1]**
- CHANGE: a new ModuleScript with `baseParts`, `setShown`, `setColor`, `pivotOf` and `shipOf`, as specified.
- READS: CollectionService tag `Ship`.
- EDGE CASES:
  - An instance with no BaseParts returns an empty list.
  - `pivotOf` on a destroyed instance returns nil.
  - `shipOf` stops at `workspace` and returns nil.
- INTERACTION: required by ShipRegistry, BoardingService, ShipVisuals and DeckFollow in M1, and later services.

**ShipRegistry [M1]**
- CURRENTLY: `HullBody` was one Part given density. Massless, CollisionGroup and unanchoring ran over the ship's parts, and welds were assumed from the template.
- CHANGE:
  - Iterate `VoxelParts.baseParts(ship)` (descendants, 177) everywhere.
  - Put density on the 78 `baseParts(ship.HullBody)` and never on the HullBody Model.
  - Set Massless on every other BasePart except HullRoot.
  - Add `ensureRootWelds` (creates and warns; expect 0 created, 176 present) and a template sanity check.
  - `getShipFromPart = VoxelParts.shipOf`.
  - Add `adoptPart` [M2].
  - Call `LoadoutService.apply` before the pivot [M3].
- READS: `Balance.Ship.HullDensity`, `Server.OpenSeaMaxShips` [M5]; the template names HullRoot, HullBody, HelmPedestal, HelmSeat and NamePlate.
- EDGE CASES:
  - A union that fell back to a Model is covered, because `baseParts` handles Models.
  - `SetNetworkOwner(nil)` runs only after every BasePart is unanchored, inside a `pcall`.
  - A missing template child destroys the clone and spawns nothing, rather than spawning a sinking half-ship.
- INTERACTION: ShipController.attach (HullRoot.DriveAttachment), BoardingService.bindShip (ladder prompts), HelmService.bindShip, LoadoutService [M3], HullService/CargoService through `adoptPart`.

**ShipVisuals [M1]**
- CURRENTLY: toggled sails and anchors by Transparency, ran the wake on `HullRoot.Wake`, bobbed buoys, and rotated the lighthouse lamp.
- CHANGE:
  - Apply the full visual state on ship add.
  - Sails through `setShown` on single Parts. Anchors through `setShown`, so it works on a union or its fallback Model.
  - Wake at `HullRoot.WakeAttachment.Wake`.
  - Buoy `Lamp` is a 2-stud cube at y 4.5. Buoy Models bob by `PivotTo` from a cached pivot.
  - Lighthouse: rotate `LighthouseLamp.BeamAttachment` (`Ui.LighthouseDegPerSec`, `Ui.LighthouseTiltDeg`); the lamp Part stays still.
  - Finish `Burst:Emit(Ui.FinishBurstCount)`.
  - [M4] chest `LidMotor.Transform` while `Opening`.
- READS: ship `SailNotch`, `AnchorDown`, `Speed`; player `CourseGate`, `CourseComplete`; chest `Opening` [M4]; `Balance.Ui.*`.
- EDGE CASES:
  - A ship or buoy streamed out and back is re-applied on the added signal, and its pivot is re-cached.
  - A missing named part is skipped, and nothing errors in the render loop.
  - A buoy's pivot is cached once per add, so the bob never drifts.
- INTERACTION: none server-side (client visuals only).

**LoadoutService [M3]**
- CURRENTLY: stripes and flag coloured as Parts; figurehead cloned as a MeshPart onto a weld.
- CHANGE:
  - `setColor` on the single-Part stripes, sails and MastFlag.
  - Figurehead and flag emblem swaps clone voxel union Models pivoted at the Sloop origin, then `PivotTo(HullRoot.CFrame)` and `ShipRegistry.adoptPart`.
  - The old `Figurehead` (BasePart or Model) is destroyed first.
- READS: `Content.HullPaints/SailPatterns/Figureheads/Flags` (Color, Model, Emblem), `ServerStorage.ShipParts.*`.
- EDGE CASES:
  - An unknown Model name keeps the current part and warns.
  - A swap while under way welds at the current HullRoot CFrame in the same step.
  - An equip spam is rate-limited by Shipwright_Equip.
- INTERACTION: ShipwrightService, ShipRegistry.

**DeckFollow [M1]**
- CURRENTLY: "the hit's ancestor model is tagged Ship".
- CHANGE: resolve through `VoxelParts.shipOf`, because deck hits are 2 Models deep.
- READS: `Deck.*`.
- EDGE CASES: a hit on a non-colliding decor union cannot happen, because those unions are CanQuery false.
- INTERACTION: none.

**BoardingService [M1]**
- CHANGE: `isAboard` seat check through `VoxelParts.shipOf`. `BoardPoint` is now (0,8.5,5), template data only.
- EDGE CASES: none new.

**Unchanged in code:** Main (adds a `VoxelParts` load assert only), RateLimiter, ShipController (comment on weight only), HelmService, CourseService, TutorialService, HudController, ShipMath.

**Balance and Content:** new keys and the `OpenSeaMaxShips` change as in the Config table; new content row fields (Model, Color, Emblem).

**Later (TYPE C scope, no redesign needed):**
- CannonService: AimMotor.
- HullService: HolePatch through `adoptPart`.
- ProjectileService: Cannonball Part.
- CargoService: union chests, LidMotor, slot attachments on RackPort/RackStarboard.
- TreasureSpawner: `row.Model`.
- BankService: write first, then the `Opening` beat.
- StealService: rack prompts.

## Progression Arc
- **HarborCove + Shore [M1]:** learn the body. Walk the pier, board by gangplank, swim and climb, all in a safe toy harbor.
- **BuoyCourse [M1]:** learn the ship. Notches, rudder and anchor on a slalom whose lamps react to you.
- **SparringWaters [M2]:** first threat. An AI sloop, holes, bailing and sinking, all ship-only.
- **Shipwright [M3]:** ownership. Your hull stripe, sails, flag and figurehead change the silhouette you see from 100 studs.
- **TreasureIsle [M4]:** greed. Chests escalate by lid size (Small, Captain, Gilded), open racks show your hold, and banking makes the lids swing open.
- **OpenSea [M5]:** risk. Other crews, raids on unbanked racks, softeners, and outposts as safe banks.
- **Shop [M6]:** expression. Cosmetic-only purchases.
- Voxel changes the look at every step, not the escalation.

## Build Order
**M1 "Sail" (next build cycle)**

0. **Game Master, HOLD FAST place prep** (studio_id 82314721-60c8-4931-bbb0-8aab7da281e5):
   - `list_roblox_studios` must show place "HOLD FAST", placeId 111785691949117.
   - `execute_luau` (Edit):
     - Confirm `workspace.VoxelShowcase:GetAttribute("Temporary") == true`, then `Destroy()` it (13 models, 663 parts).
     - Destroy `workspace.Baseplate` and the default `workspace.SpawnLocation`.
     - `workspace.Terrain:Clear()`.
     - Confirm that ServerScriptService, ReplicatedStorage, StarterGui and StarterPlayerScripts hold no scripts.
     - Return the Workspace BasePart count, which must be 0.
   - Install `ServerStorage.VoxelKit.VoxelBuilder` (ModuleScript, Source = `T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau`) if absent, or if its Source differs from the repo file.
   - Optionally author Gangplank, BerthSign, Boulder and FinishFlag JSONs (voxlib.mjs plus a render review). Without them, the world-builder builds the box specs in World Layout, which are the contract.
1. **luau-scripter:** `Balance`, `Content`, `ShipMath` and `VoxelParts` first; everything reads them. In parallel, **world-builder:** Lighting, Atmosphere, the Terrain water fill (the only Terrain), and the collision groups `Ships`/`Gangplanks` registered in Edit and set non-colliding.
2. **world-builder, `Workspace.Map.Shore`** (a Model, `ModelStreamingMode = Persistent`): the 19 shore Parts from the table, 6 Boulders and Seabed, 25 parts in total. Check every top against the table: steps -2..3, beach 4, BeachUnderPier 3, arm grass 20.
3. **world-builder, `Workspace.Map.HarborCove`:**
   - `Pier`: 12 PierSections in parts mode.
   - `Berth1..4`: ShipPivot; Bollard and Gangplank built in union mode, then flattened; BerthSign; BoardPrompt; tags `Berth`, `Interactable`, `Gangplank`; CollisionGroup `Gangplanks` on Gangplank and GangplankTrim.
   - `LampPost1..4` with PointLights in `Lamp`.
   - `HarbormasterHut` in parts mode, then union `Walls` (CanCollide/CanQuery/CanTouch false) and `Roof`, then add the 3 colliders.
   - `Lighthouse` in union mode, Persistent, with BeamAttachment and SpotLight.
   - `Decor` (8) and `SpawnLocation`.

   Then **`Workspace.Map.BuoyCourse`**:
   - 8 Buoys in union mode (BuoyRight uses the White variant), renamed, tagged `Buoy` with `GateIndex`.
   - FlagLeft/FlagRight with `BurstAttachment.Burst`.
   - 4 GateTriggers with `CourseGate`, `Checkpoint` and `Goal`.

   Report every union that fell back to parts, with its part count.
4. **world-builder, the Sloop template** in `Workspace.TemplateBuild` at `CFrame.new(300,0,0)`:
   1. `VoxelBuilder.build(Sloop, { mode = "parts" })`.
   2. Union Bowsprit, Figurehead and HelmWheel (props CanCollide false, CanQuery false), Capstan (default props), and AnchorRaised and AnchorDropped (CanCollide false, CanQuery false, Massless true).
   3. Add the 5 functional parts, all Attachments (DriveAttachment, BoardPoint (0,8.5,5), WakeAttachment with Wake), HelmPrompt, the ClimbPrompts, the NamePlate SurfaceGui with NameLabel, and the SternLantern PointLight.
   4. Set the spawn-state visuals: SailFull and SailHalf at Transparency 1, SailFurled at 0; AnchorRaised at 1, AnchorDropped and AnchorRope at 0.
   5. CollisionGroup `Ships` on all 177 BaseParts; `RootWeld` on 176; `Interactable` tags on 3 parts; `PrimaryPart = HullRoot`; everything Anchored.
   6. Verify, all through `execute_luau`: 177 BaseParts, 176 RootWelds, 0 MeshPart/WedgePart/CornerWedgePart, and 0 Parts with `Shape ~= Block`.
   7. Move the Sloop to `ServerStorage.ShipTemplates.Sloop`, destroy `TemplateBuild`, and remove `ServerStorage.VoxelKit`. It is a build tool: it must not be mirrored or shipped, and later cycles reinstall it.
5. **luau-scripter:** `ReplicatedStorage.Remotes` with the 3 M1 remotes. Then RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, and Main.
6. **luau-scripter:** the ShipHud structure and HudController, then DeckFollow and ShipVisuals.
7. **Cross-check:**
   - Each remote the client fires matches its handler's payload. `Ui_Notify` has no server handler.
   - Tag counts match the Tags table.
   - Edit-mode Workspace BaseParts: 364, plus the extra parts from any reported union fallback.
   - `Workspace.VoxelShowcase` and `Workspace.Baseplate` are gone.
   - `Lighting.Brightness > 0`.

**Later milestones (each a TYPE C unless noted)**
- **M2 "Fight"** (C-HYBRID):
  - Author Cannon.json and HolePatch.json. Re-author the Sloop Rails with gun ports, then rebuild the template (+13 parts).
  - Build ProjectileService, CannonService (AimMotor), HullService (`adoptPart`), AiShipService, `ShipRegistry.adoptPart`, and the CannonPanel UI.
  - Proof: `ShipsSunk >= 1`.
- **M3 "Customize"** (C-HYBRID):
  - Author FigureheadDolphin/Turtle, FigureheadPlinth and FlagStar/FlagWave. Build `ShipParts.Figureheads` (Gull cloned from the template's union, WorldPivot = the template HullRoot CFrame) and `ShipParts.FlagEmblems`.
  - Build PlayerData (schema v1), LoadoutService, ShipwrightService + ShipwrightGui, and the prompt on `HarbormasterHut.Counter` and FigureheadDisplay.
  - Proof: the loadout persists across a rejoin.
- **M4 "Treasure"** (C-HYBRID):
  - Author CargoRack, JettySection and PalmTree. Build LootModels (union chests + LidMotor), the TreasureIsle tiers, CargoService, TreasureSpawner and BankService (with the lid beat).
  - Add HoldHatch/CargoRack to the template (+4), prices on the shipwright rows, the Daily Chart and the streak.
  - Proof: `Doubloons > 0` after banking.
- **M5 "Open Sea"** (B-sized):
  - Build MatchmakingService, CrewService and StealService (rack prompts).
  - Add the OpenSea zones, the enlarged water and 4 seabed tiles, Pier2 with Berth5-6, the BeachEast split and the wider BankZone.
  - `Server.OpenSeaMaxShips = 6`.
  - Needs the published universe (it exists: 10767863521), multi-client tests, and Aiden's server-size setting.
- **M6 "Cosmetics & economy"** (C-SYSTEMIC):
  - Build ShopService, ReceiptService and the ShopStall.
  - Blocked on the pricing gate and real product ids.

## Part Budget
Existing actuals per area before this cycle: Shore 0, HarborCove 0, BuoyCourse 0, ServerStorage template 0. Nothing is built for Hold Fast. The place holds 665 temporary parts (Baseplate 1, SpawnLocation 1, VoxelShowcase 663), all removed in step 0. Counts are voxel boxes after the unions listed.

| Zone or agent | Parts | Notes |
|---|---|---|
| Shore [M1] | 25 | Seabed 1, shore steps 6, beach 4, cove arms 2 x 4, boulders 6 |
| HarborCove [M1] | 313 | pier 12 x 20 = 240, berths 4 x 7 = 28, lamp posts 4 x 3 = 12, hut 19, lighthouse 5, decor 8, spawn 1 |
| BuoyCourse [M1] | 26 | buoys 8 x 2, finish flags 2 x 3, GateTriggers 4 |
| Player ships at peak [M5] | 1164 | 6 x 194 (177 M1 + 13 M2 + 4 M4); the M1 harbor peaks at 4 x 177 = 708 |
| AI ships at peak [M2/M5] | 388 | 2 x 194 |
| Runtime loose objects at peak | 220 | rack chests 8 ships x 6 x 2 = 96, floating loot 20 x 2 = 40, isle chests 6 x 2 = 12, balls 24, hole patches 8 x 6 = 48 |
| HarborCove additions [M3 6, M4 1, M5 Pier2 143, M6 5] | 155 | figurehead display, BankZone, Pier2 + Berth5-6 + beach split, shop stall |
| TreasureIsle [M4] | 72 | tiers 12, jetty 36, palms 12, boulders 4, ChestSpawn 8 |
| OpenSea outposts x2 + isles x2 [M5] | 246 | 2 x 92 + 2 x 31 |
| Seabed tiles [M5] | 3 | 4 tiles replace the M1 slab |
| Reserve | 188 | union fallbacks, M2 rail re-author drift, live-ops rows |

Total 2800 of the 2800 budget; the reserve is 188. Hard limit 3000.

Without the six Sloop decor unions, ships would cost 232 parts each at M5. With 8 ships the peak would be 3,037, which is why `OpenSeaMaxShips` is 6. If M5 needs more ships, the lever is to re-author the Sloop's `HullBody` into `HullDeck` (walkable Parts) and `HullSides` (a union whose box collision is exactly the hull below the deck). That saves about 45 parts per ship. Decide it from the M4 actuals.

**M1 slice:** 364 parts in Workspace in Edit, plus the 177-part Sloop in ServerStorage. Runtime is 541 with one player and 1072 with four berths filled. The M1 world-builder budget is 400 in Workspace. The M1 build uses 0 generated meshes.

## PLAY-TEST WALKTHROUGH
**Goal:** as a solo player, board your ship, sail it through all four buoy gates while aboard, walk the deck while under way, and climb back from the water.

**Proof:** player attribute `Players.<name>` `CourseComplete`, expected `true` within 5 seconds of the hull crossing `Workspace.Map.BuoyCourse.FinishGate.GateTrigger`. Read it with `execute_luau`, `datamodel_type: "Server"`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
return string.format("CourseComplete=%s TutorialComplete=%s TutorialStep=%s CourseGate=%s",
	tostring(p:GetAttribute("CourseComplete")), tostring(p:GetAttribute("TutorialComplete")),
	tostring(p:GetAttribute("TutorialStep")), tostring(p:GetAttribute("CourseGate")))
```
Secondary evidence: `TutorialComplete == true`, `TutorialStep == 9`, `CourseGate == 4`. CourseService only sets `CourseComplete` while the player is aboard, so it cannot be earned from the pier.

Deck-local position (steps 6 and 8):
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
return tostring(ship.HullRoot.CFrame:PointToObjectSpace(root.Position)) .. " speed=" .. tostring(ship:GetAttribute("Speed")) .. " owner=" .. tostring(ship.HullRoot:GetNetworkOwner())
```

**Controls:**
- **E** triggers the nearest prompt: Board (berth bollard), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
- **At the helm:** W sail up, S sail down, A rudder left, D rudder right, C rudder center, R anchor toggle, Space leave helm.
- **Buttons** under `Players.<name>.PlayerGui.ShipHud.HelmPanel`:
  - `SailColumn.SailUpButton`, `SailColumn.SailDownButton`
  - `RudderRow.RudderLeftButton`, `RudderRow.RudderCenterButton`, `RudderRow.RudderRightButton`
  - `AnchorButton`, `LeaveHelmButton`
- **Rescue:** `ShipHud.ReturnButton`.
- **Steering rule:** read the ship attribute `NextGateRelDeg`. If it is above 5, set rudder +1 (one RudderRight from center). If it is below -5, set rudder -1. Within ±5, press RudderCenter. Stay at half sail (notch 1, 12 studs/s) so each poll covers little distance.
- Do not click world parts with the mouse (a cycle-1 tooling limit). Every world action here is a prompt.
- Voxel note: named ship parts can be Models (`HullBody`, `Rails`, `Quarterdeck`, and any union that fell back). To navigate to one, use its pivot (`GetPivot()`). `MainMast`, `HelmPedestal`, `LadderPort` and `Capstan` (a union) are BaseParts.

**Hazards per zone:**
- `Workspace.Map.HarborCove`: water beside the pier. Falling in is harmless: swim to `Workspace.Map.Shore.ShoreStep1..6`, or use the ReturnButton.
- `Workspace.Map.Shore`: the cove-arm cliffs rise 16 studs above the water and cannot be climbed; ships hitting them stop. The lighthouse gallery has no access.
- `Workspace.Map.BuoyCourse`: open water. Hitting the cove arms stops the ship; steer away.
- Nowhere in M1 can the player die. A death is a bug.

**Steps:**
1. Start play and spawn at `Workspace.Map.HarborCove.SpawnLocation` (0,4.5,232). Within 5 s expect:
   - `Workspace.Ships.Ship_<UserId>` exists with `BerthIndex=1`, `AnchorDown=true`, `SailNotch=0`, and HullRoot Y within ±0.5 of 0;
   - `GetNetworkOwner()` is nil;
   - player `TutorialStep=1`, `CourseComplete=false`;
   - `ShipHud.TutorialPanel` visible.
2. Navigate to `Workspace.Map.HarborCove.Berth1.Gangplank`, then to `Workspace.Ships.Ship_<UserId>.MainMast`. If navigation onto the deck fails twice, stand at `Workspace.Map.HarborCove.Berth1.Bollard` and press E (BoardPrompt, a designed path). Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
3. Navigate to within 10 studs of `Workspace.Ships.Ship_<UserId>.HelmPedestal` and press E (or click `ShipHud.ActionButton`). Expect:
   - Humanoid `SeatPart` = `...HelmSeat`, ship `Helmsman = UserId`, `AtHelm=true`;
   - `ShipHud.HelmPanel.Visible=true`, `TutorialStep=3`;
   - `HullRoot:GetNetworkOwner()` still nil.
4. Click `HelmPanel.AnchorButton` and wait 3 s; expect `AnchorDown=false`. Click `HelmPanel.SailColumn.SailUpButton` once; expect `SailNotch=1`, `Speed >= 8` within 6 s, `TutorialStep=4`.
5. Steer by the rule above toward Gate1 (about 210 studs away). Expect `CourseGate=1` within 60 s and `TutorialStep=5`.
6. Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and ship `Speed >= 8`, because the sails stay set.
   - Walk forward about 30 studs: hold W for 3 s, or navigate to `...MainMast` then `...Capstan`. Expect `TutorialStep=6` and `AboardShipId` unchanged.
   - Stand still for 10 s and read the deck-local position twice, 10 s apart. Expect the change to be under 1.0 stud (the deck test).
7. Navigate back to `...HelmPedestal` and press E. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, `TutorialStep=7`.
8. Click `LeaveHelmButton` and walk out through the port gangway gap next to `...LadderPort`: face -X in ship space and hold W. Expect root Y < 0 and `InWater=true` within 3 s. If the character cannot leave the deck in 2 tries, use `AgentControl.teleport` to LadderPort's position + (-4,-3,0) and report it as a fallback.
9. Swim to `...LadderPort` and press E at its ClimbPrompt (or click `ShipHud.ActionButton`). Expect `AboardShipId` set and `TutorialStep=8`.
10. Take the helm (E), click `AnchorButton` (raise) and `SailUpButton` (notch 1), and steer by the rule through Gate2, Gate3 and FinishGate (about 630 studs, about 60 s at half sail). Expect `CourseGate` to go 2, 3, 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
11. Read the Proof snippet. Click `AnchorButton` and stop play.

**Abort if** any of these happens (a build failure, not a player failure):
- no `Ship_<UserId>` within 10 s;
- HelmPrompt triggers but `SeatPart` stays nil;
- `SailNotch >= 1` and `AnchorDown=false` but `Speed` stays 0 for 10 s;
- `HullRoot:GetNetworkOwner()` returns a Player;
- HullRoot Y leaves [-3, 3], or `HullRoot.CFrame.UpVector.Y < 0.9` (sinking, launching or flipping);
- the character falls through the deck;
- `Remotes.Helm_Command` is missing;
- the console shows a script error at server start.

## Risk Areas
- **HIGH: walking on a moving deck.**
  - Decision: a server-owned constraint ship (ShipController) with engine platform support, plus the client IdleLock (DeckFollow). Speeds are low (22 max) and turn rates are 10°/s.
  - The voxel deck is 78 + 20 + 3 welded Parts in one assembly; their plank tops are coplanar at y 5 and y 8, so the seams are flat.
  - Proof: walkthrough step 6 (drift under 1 stud in 10 s at speed).
  - Fallback if it fails: set `Ship.MotionMode = "Kinematic"` and `Deck.FollowMode = "Delta"` (anchored hull moved by the server, full CFrame-delta follow on the client). This is a TYPE C confined to 2 scripts, at the cost of visible stepping at the replication rate.
- **HIGH: buoyancy fighting the controller.**
  - Decision: `SeaHold` Y force at about 5x the voxel weight; density only on the 78 HullBody Parts, everything else Massless; no interiors below the waterline; no gameplay waves.
  - Proof: the abort check on HullRoot Y within ±3.
- **HIGH: a seated player takes network ownership.**
  - A Seat normally hands the assembly to its occupant, which lets the client move the ship.
  - Decision: `SetNetworkOwner(nil)` at spawn (after every one of the 177 parts is unanchored) turns auto-ownership off, and HelmService re-asserts it after every `Sit`.
  - Proof: walkthrough steps 1 and 3.
- **HIGH: controls for phone and agent.**
  - Decision: persistent notch state from HUD buttons and keys. All world interaction goes through ProximityPrompts (E key, tap, or ActionButton via `InputHoldBegin`/`InputHoldEnd`); no world-part mouse clicks (cycle-1 limit). Every prompt has `RequiresLineOfSight = false`, because voxel trim surrounds most prompt holders.
  - Fallback: if `InputHoldBegin` does not trigger a Default-style prompt in testing, the scripter sets the prompts' `Style = Custom` and renders them through the same ActionButton. The key input path is unchanged.
- **MEDIUM: voxel part budget.**
  - Ships are 177 parts in M1 and 194 at M5, against 42 in cycle 2.
  - Decisions: 6 decor unions per ship; union mode for static decor; `OpenSeaMaxShips = 6`; Persistent streaming only for 30 landmark parts.
  - Lever held back: the HullDeck/HullSides re-author.
  - Every cycle budgets from the world-builder's `TOTAL PART COUNT`, not from this estimate.
- **MEDIUM: union fallback.**
  - If a `UnionAsync` fails, VoxelBuilder (and the selective-union snippet) keeps the parts and warns.
  - All code goes through `VoxelParts`, so a fallback Model still works.
  - The world-builder reports every fallback and its part count.
- **MEDIUM: pathfinding onto an unanchored ship.** Decision: `BoardPrompt` on the berth bollard is a designed second path, and `ReturnButton` rescues stranded swimmers.
- **MEDIUM: agent steering latency.** Decision: gates 100 wide and 200 apart with small relative turns, half sail, and `NextGateRelDeg` published on the ship. A missed gate is recoverable, because gates count in order.
- **MEDIUM: server authority.**
  - The client sends only command indexes; speed, heading and position are computed from Balance.
  - The only teleport (`boardTo`) goes to a server attachment.
  - Every remote is rate-limited (E5), every M1 remote has an M1 client firer (R1), and no handler parameter carries a reward word (R3).
- **MEDIUM: streaming.**
  - Own ships are PersistentPerPlayer; the Shore and the Lighthouse are Persistent.
  - Every client script uses tag signals and `WaitForChild`.
  - CourseService runs on the server, which sees everything.
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.**
  - The universe exists (10767863521). In Studio the mode comes from `Dev.StudioServerMode`.
  - In live play, a custom ReplicatedFirst loading screen covers the teleport, and graduated players skip the harbor bounce.
- **MEDIUM [M5]: rage from stealing.** The rage budget holds:
  - only unbanked cargo, at sea, from online victims, outside safe zones, and never from protected new players;
  - salvage share 25%, 5-min shield, 3-min revenge marker;
  - low payout for robbing low-renown ships;
  - banking is available at every outpost, and the bank write lands before the lid beat.
- **HIGH if violated [M4/M5]: cargo duplication.** Cargo lives only in server memory, each item has one holder, and banking is the only write. The chest Models are visuals of that single holder, never data. The kits' "victim left mid-carry" dupe cannot happen, because there is nothing in the victim's save to fail to remove.
- **LOW: shell union plus colliders (hut).** The Walls union is visual only (CanCollide/CanQuery false), and the 3 invisible colliders carry the collision. The playtester checks both.
- **LOW: z-fighting between large voxel boxes.** The pier/beach joint uses BeachUnderPier (top 3). Every other overlap hides its top face inside rock or sand, or shares colour and material.
- **LOW: exceptions to pure voxel.** TrussPart ladders (engine climbing), invisible Seats and functional boxes, the SpawnLocation box, and Terrain water. All are named in the voxel build rules.
- **LOW [M3]: DataStore in Studio.** Resolve the store lazily inside a `pcall`, with an in-memory fallback (luau-notes gotcha).
- **LOW [M6]: C1 blocks product id 0.** Do not build purchase paths until Aiden creates real products.
- **Resolved: art path.** Voxel models are generated in code and built from Parts: no generated meshes, no imports, no upload key needed.

## Mobile Checklist
- [x] every action has a touch path: HUD buttons, tap prompts, ActionButton, the jump button leaves the helm, ReturnButton, shore steps to walk out of the sea
- [x] UI is Scale-based, and every button is at least 0.12 of screen height (about 47 pt), clear of the thumbstick and jump zones
- [x] parts under budget: M1 is 364 in Edit and 1072 at the harbor peak (slice 400 Edit); the full game is 2800 including a 188 reserve, under the 3000 hard limit

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Set the M5 open-sea server size to 12 players and 6 ships instead of the 16/8 proposed in cycle 2 (entry #9): voxel ships cost 194 parts each at M5, and 8 player ships plus 2 AI ships would pass the 3,000-part hard limit.", "since": "2026-09-24" }

Carried from cycle 2 and already in state.json (listed for completeness; do not add again):
- { "gate": "questionnaire", "ask": "Decide whether crews may ever fight avatars (melee or pistols); the design has none by default and targets Minimal, and adding it likely moves the label to Mild.", "since": "2026-09-23" }
- { "gate": "questionnaire", "ask": "From M2, declare cannon combat that damages ships only (no avatar harm, no blood, cartoon sinking); we believe it fits Minimal, but the declaration is yours.", "since": "2026-09-23" }
- { "gate": "pricing", "ask": "Approve the M6 plan (cosmetic-only developer products for hull paints, sail patterns, figureheads and flags, plus a private-server price; no paid random items, no paid currency), all R$ TBD, and create the products so ids exist.", "since": "2026-09-23" }
- { "gate": "studio_ui", "ask": "After the universe exists: enable Studio Access to API Services (Game Settings > Security) for M3 DataStore tests, and set the open-sea server size (proposed 16 players, 8 ships).", "since": "2026-09-23" }

Not re-raised:
- The `universe` gate (#5): the task states universe 10767863521 exists for the HOLD FAST place.
- The art-path question (#10): the voxel decision builds everything from Parts in code, so no upload key is needed.

Whether to close those two is the Game Master's call.

Sources: [Roblox games API (Pirate Mayhem, Ship., Steal An Egg, Arcane Odyssey)](https://games.roblox.com/v1/games?universeIds=7820099744,10134991876,10563114921,1180269832), [Pirate Mayhem](https://www.roblox.com/games/110823256031006/Pirate-Mayhem), [Ship. [AGE OF STEEL]](https://www.roblox.com/games/72782079601798/Ship), [Pirate Mayhem universe lookup](https://apis.roblox.com/universes/v1/places/110823256031006/universe), [Ship. universe lookup](https://apis.roblox.com/universes/v1/places/72782079601798/universe), [Realistic Sail and Sink Ships](https://www.roblox.com/games/13225157345/Realistic-Sail-and-Sink-Ships), [Sail and Sink Simulator](https://www.roblox.com/games/16141898262/Sail-and-Sink-Simulator), [Naval Warfare](https://www.roblox.com/games/2210085102/Naval-Warfare), [Tradelands](https://www.roblox.com/games/198116126/Tradelands), [Pirate Simulator](https://www.roblox.com/games/1405116413/Pirate-Simulator). Cycle-2 sources are carried: rblxdb chart, Steal a Boat, Pirate Legends, Build A Boat (Rolimon's), and the moving-platform DevForum threads.

Files read:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\buglist.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\decisions.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\README.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\lib\VoxelBuilder.luau
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\lib\shade.mjs
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\src\hold-fast\ (Sloop.mjs, palette.mjs, HarbormasterHut.mjs, Lighthouse.mjs, PierSection.mjs, Bollard.mjs, Buoy.mjs, LampPost.mjs, chest.mjs)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\models\hold-fast\*.json (palettes)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\kits\README.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\policies\kit-hazards.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\policies\audience-gate.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\research\market-2026-09.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\scripts\GameStateBridge.luau

ARCHITECTURE COMPLETE