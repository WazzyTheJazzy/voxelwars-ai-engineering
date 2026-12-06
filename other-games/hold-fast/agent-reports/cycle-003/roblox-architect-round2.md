# Hold Fast — Architecture Document
Cycle: 3 | Studio: 82314721-60c8-4931-bbb0-8aab7da281e5 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-003/roblox-architect.md
Architecture: inline below | Task: Voxel re-spec of Hold Fast. Aiden decided on 2026-09-24 that every T-Interactive game is voxel (T-Interactive/docs/decisions.md; art direction and kit in T-Interactive/shared-assets/voxel/README.md; your agent file's design rules now include it). Revise the whole architecture so every visible object is a voxel model: map each World Layout object and the Sloop template to its model in T-Interactive/shared-assets/voxel/models/hold-fast/ (see the table below), give each placement's pivot CFrame, and list what remains to author with size and grid (for example treasure-isle pieces, M3 dolphin and turtle figureheads and the figurehead display, M2 cannons, gangplanks and berth signs, and a terrain policy: Roblox Terrain is smooth, so decide what stays Terrain (water) and what becomes grid-aligned voxel parts, such as beach, rocks and cove arms). Drop every generated mesh (wheel, anchor, gull figurehead, barrel, crate, dolphin, turtle) in favour of voxel models. Re-derive the Part Budget from the models' part counts: 210 per ship at runtime (x4 berths in M1, and the later peaks); the pier as PierSection tiles (20 each); union mode for static decor is available and verified in Studio (it fuses each named part into one UnionOperation and keeps colours; decide where to use it; walkable floors stay Parts). Update the scripts the voxel models change: ShipRegistry.spawnFor (HullBody is now a Model of 78 Parts: density on its BaseParts, Massless on every other BasePart, RootWeld on all 210 Parts, a Model target resolved through GetPivot), ShipVisuals (SailFull, SailHalf and SailFurled are single Parts; AnchorRaised and AnchorDropped are Models, so set Transparency on their descendants), LoadoutService (HullStripe* and MastFlag are single Parts; SailPatterns recolour the sail Parts; figurehead swaps become voxel models). Settle the kit critics' notes: the Bollard model's root and its core part are both named Bollard (BerthN.Bollard is ambiguous); the hut's Counter versus the M3 ShipwrightCounter; the Lighthouse gallery is only 1 stud wide at the corners (decide walkable or not); chest lids need a hinge pivot for an opening animation; the LampPost Lamp centre sits 6.0 studs above its base versus the 6.6 lamp-light height; the Buoy lamp is now a 2-stud cube; the Bollard is 3x3x3, not 2x2x2. Keep every gameplay rule, remote, config row, data schema, tag and walkthrough step unless voxel forces a change, and add a short 'Voxel re-spec (cycle 3)' changelog section saying what changed and why. Studio target: the HOLD FAST place (placeId 111785691949117, universe 10767863521, published by user 45671162). It holds only Baseplate, SpawnLocation and Workspace.VoxelShowcase (a temporary review lineup: 13 models, 663 parts, attribute Temporary). Update Build Order step 0 accordingly. Return the full UPDATED document (TYPE B shape: everything that exists plus these changes, one source of truth, never a delta); the Game Master saves it verbatim over gamemaster/architecture.md.
Task type: B | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
HOOK: Your ship is your base and nobody can ever take it, but the treasure in your hold is fair game until you sail it home and bank it.
ORIGINALITY CHECK: PASS
Originality source: online (roblox.com games API, 2026-09-24) plus rows carried from cycle 2 (rblxdb.com, roblox.com)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 0 Hold Fast parts, plus 665 temporary parts that Build Order step 0 removes)

## Core Concept
You build up one ship like a tycoon base in a safe harbor, sail it yourself, and fill its open cargo racks with treasure. Anything built onto the ship is permanent. Cargo is only safe once you bank it at an outpost. The genre gives us a steerable ship, crews and ship-vs-ship fights. The hook adds a steal layer that can only take what is in your hold. A player can always lower the risk by banking early, and the ship itself (the base) can never be stolen. The world is a chunky voxel toy harbor: every visible object is built from grid-aligned cubes.

Note for the Game Master: the HOLD FAST place (placeId 111785691949117) holds only `Workspace.Baseplate`, the stock `Workspace.SpawnLocation` and `Workspace.VoxelShowcase` (13 models, 663 parts, attribute `Temporary`). It has no scripts, so nothing collides with this design's paths. Build Order step 0 clears it.

## Voxel re-spec (cycle 3)
What changed from the cycle-2 document, and why. Gameplay rules, remotes, the data schema and walkthrough steps are unchanged unless listed here.

- **Art path.** Every visible object is a voxel model from `T-Interactive/shared-assets/voxel/models/hold-fast/` or a grid-aligned box Part.
  - Generated meshes go from 10 planned to 0. The wheel, anchor, gull, barrel, crate, cannon, dolphin, turtle, palm and chest are all voxel models.
  - Aiden decided this on 2026-09-24 (decisions.md).
- **Terrain policy.** Terrain is used for Water only, because swimming, buoyancy and the water surface need it.
  - The beach, cove arms and seabed become Parts on the 1-stud grid in a new zone, `Workspace.Map.Shore`.
  - Four invisible edge walls stop swimmers from leaving the water fill. In cycle 2 a player could walk off the beach at z 400 and fall to their death.
- **Pier.** The pier is now 12 `PierSection` tiles at z 100..244; cycle 2 had z 120..243. Tiles are 12 long, so the pier has to be 144 long.
  - `PierSection.mjs` is re-authored so `Pilings` becomes `PilingPort` + `PilingStarboard`. A union's box collision must match each column; as one union, the Pilings would become a wall 24 wide.
- **Berths moved.**
  - Berth1/2 go from z 205 to z 200, and Berth3/4 from z 135 to z 110.
  - The voxel Sloop is 79 long (bowsprit tip z -43 to rudder z +36). At the cycle-2 spacing of 70, a Berth1 bowsprit ran through Berth3's stern rail.
  - The new spacing leaves the rudder 8 studs clear of the beach front (z 244).
- **Bollard.** The Bollard is 3x3x3. It is built in union mode and then flattened, so `Berth<N>.Bollard` is always the one-box core Part.
  - That Part carries the tags `Berth` and `Interactable` and the `BoardPrompt`; `BollardTrim` is a separate union.
  - The Berth tag is now on this Part (it was on a cylinder).
- **Gangplank.** New model, `Gangplank.json`.
  - The walk surface is one box at world x ±(10..15), top Y 5.0. It ends at the hull line so it never overlaps the deck, and it sits above the ladder.
  - `GangplankTrim` does not collide. A Box-collision union of both edge rails would otherwise cover the walkway.
- **Ladders.** Ladders are TrussPart (2,10,2) at local (±11,-1,0), spanning y -6..4, so they sit below the gangplank and the deck top. In cycle 2 they were (2,12,2) at (±11,0,0) and poked through the gangplank.
- **BerthSign.** Now a Model with `Board` and `Post`. The SurfaceGui is on `Board`.
- **LampPost.** The light sits at Y 10.0 (lamp centre 6.0 above the pier top), not 10.6. Posts are at z 238 and 124.
- **Harbormaster hut.** The hut's `Counter` is the shipwright counter; the name `ShipwrightCounter` is retired.
  - `Walls` and `Roof` are non-colliding unions, and 3 invisible colliders carry the collision.
  - The `Floor` is a union.
- **Lighthouse.** Built in union mode, with no access.
  - The gallery is only 1 stud wide at the corners, so it is not walkable, and the door is painted on.
  - The SpotLight lives on `LighthouseLamp.BeamAttachment`, and ShipVisuals spins that attachment. Spinning the 4x4 lamp cube would clip its frame posts.
  - The lamp is 4x3x4 (it was 3x3x3), so it can stay centred on the grid.
- **Buoys.** Each buoy is a Model with a `Float` union and a `Lamp` Part, a 2-stud Neon cube at y 3.5..5.5 (it was a ball). Buoy models stream `Atomic`.
- **Finish flags.** New model, `FinishFlag.json`. The burst path is `FlagLeft.Flag.BurstAttachment.Burst`.
- **Sloop.** 42 parts become 158 BaseParts: 153 voxel plus 5 functional.
  - `HullBody` is a Model of 78 Parts.
  - Seven named parts become Box-collision unions: Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped.
  - `BoardPoint` moves to local (0,8.5,5), clear of the mast.
  - `Wake` moves to `HullRoot.WakeAttachment.Wake` at the stern waterline.
  - The template now stores the spawn state: SailFurled, AnchorDropped and AnchorRope visible.
  - MastFlag is (2,3,5) and flies aft. The Keel is 2 wide. BowLantern is kept (Neon, no light).
- **Walkable floors.** The task said walkable floors stay Parts. Three walkable floors are solid rectangles: PierSection `Deck` (24x1x12), the hut `Floor` (16x1x12) and Sloop `Quarterdeck` (20x3x14).
  - For these three, a Box-fidelity union collides exactly as its single box, so they are unions. That saves 156 + 11 + 19 per ship.
  - Every walkable floor that is not a solid rectangle stays Parts: HullBody, QuarterdeckRamp, and Rails, whose union box would cover the deck.
  - The Game Master can overrule this. The parts-mode counts are in Part Budget.
- **Scripts.**
  - New module `ReplicatedStorage.Shared.VoxelParts`.
  - `ShipRegistry.spawnFor` is rewritten: density on HullBody's BaseParts, `Massless` on every other BasePart, CanTouch false, unanchor all, assert, then `SetNetworkOwner`.
  - DeckFollow and HudController resolve ships with `VoxelParts.shipOf`.
  - ShipVisuals uses the new paths.
  - Later milestones: M2 ProjectileService filter and HoleSlots on HullRoot; M3 `adoptPart` and voxel figurehead swaps; M4 rack slots on `RackBase` and a chest `LidMotor` hinge.
- **Balance.**
  - `Ship.HoldForceY` is now about 5x the weight: every part except HullBody is Massless, so the weight is lower.
  - New rows: `Ui.BuoyBobPeriodSeconds`, `Ui.LighthouseSpinDegPerSec`, `Ui.FinishBurstCount` [M1]; `Bank.LidOpenDeg`/`LidBeatSeconds` [M4].
  - `Server.OpenSeaMaxShips` stays 8. The round-0 draft proposed 6, but the three floor unions let 8 player ships plus 2 AI ships fit the budget.
- **Budget.**
  - 2000 with a 785 reserve becomes 2800 with a 343 reserve.
  - Per ship: 60 becomes 176 at M5.
  - M1 Workspace in Edit: 75 becomes 153.
  - M2 template additions go from +16 to +13: 4 cannons x 2, 4 seats, 1 BailHatch; there is no cannon mesh.
  - M4 goes from +2 to +4: HoldHatch, HatchCoaming, RackBase, RackFrame.
  - M3 adds +1 per ship for the flag emblem.
  - Pier2 carries Berth5-6, not Berth5-8, because ships are 79 long.
  - The M6 stall goes from 12 to 5 parts.
- **Risk list.** "Smoke place collides on paths" is gone (the HOLD FAST place has no scripts). Added: union fallback, the voxel part budget, and the hut shell.
- **Gates.** No new gate. The round-0 draft proposed a 6-ship server-size entry; it is dropped, because entry #9 (16 players, 8 ships) still fits.
- **For the Game Master.** `state.json` `next_planned` still says "prefer a fresh Baseplate"; Build Order step 0 now clears the HOLD FAST place instead.

## Originality Check
Roblox games API data, given as playing now / lifetime visits. Dates are shown per row.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Steal An Egg (1,844,548 / 5.08B, 2026-09-24) | Steal eggs from guardians and from other players' base plots on foot, hatch them, earn idle income, upgrade the base | Nothing on the base can be stolen. Only cargo in transit can be taken, only at sea, and you control the risk by banking. The base moves and you steer it | No "Steal a", no eggs or pets. The icon is a voxel sloop at sea with glowing chests on open racks. Keywords: ship, sail, harbor, cargo, bank, crew | An ocean map (harbor cove, buoy course, isles, outposts), not a row of static base plots |
| Build A Boat For Treasure (14,773 / 5.20B, cycle 2) | Build a boat freely from blocks, float down a linear river of obstacles, collect gold at the end | One fixed hull template with slot swaps and no free-form building. You steer with sail and rudder notches on open water. There is a bank-or-risk cargo choice and PvP | No "Build a Boat" or "for Treasure". Our voxel look is closest to its blocks, so our icon shows one finished voxel sloop sailing, with no build grid, no block palette and no river | Cove plus open sea, no linear stages, no team build plots |
| Pirate Mayhem (85 / 25.5M, 2026-09-24) | Team pirate deathmatch: fire cannons, board the enemy ship, sink it | No avatar combat and no deathmatch teams. Ships are permanent bases, the loss surface is unbanked cargo, and you learn in a solo harbor first | No "Pirate", "Mayhem", "battle" or "deathmatch". The icon shows cargo and banking, not a fight | Harbor, course, isles and outposts, not a two-team arena |
| Ship. [AGE OF STEEL] (162 / 2.15M, 2026-09-24) | Steer a ship on an open ocean, upgrade it, fight pirates and sea creatures | No creatures, no age or steel tiers. Progress comes from banked cargo, with a steal layer on unbanked cargo only | Its description opens "Hold on tight to the wheel", which is close to our title. Our description never says "hold on tight" or "rough sea" and leads with "bank your treasure" | A solo harbor, then outposts with banks, not a boundless ocean |
| [UPD] Steal a Boat (485,188 visits, 0 playing, cycle 2) | Buy boats that earn income at your port, sneak into rival ports to steal their boats, rebirth | Boats can never be stolen. You sail your own boat, and only its voyage cargo is at risk | No "Steal a", no rebirth or income-boat wording | Moving ships at sea, not a lineup of static ports |

Also checked:
- Pirate Simulator! (45.9M), Pirate Legends (9.1M), Tradelands (53.4M) and Arcane Odyssey (155M, 462 playing). None has a self-steered, unstealable base ship with bank-or-risk cargo.
- "Hold Fast" collides only with a small devforum melee game, "HOLDFAST".
- "Sea of Thieves" names and art are never used.

Verdict: PASS. No listed game combines a steerable, permanent, unstealable base ship with a bank-or-risk cargo layer. The voxel restyle changes only our icon concept, and that concept still avoids Build A Boat's building look.

## Content Label
Minimal. What we will not put in:
- **No blood and no avatar violence.** `Humanoid.Health` is never changed by the game. Cannons hit ships only, and cannonball raycasts exclude characters. "Overboard" means swimming, never dying.
- **No fear.** No ghost or skeleton crews, no drowning, no night storms. Sinking is a cartoon settle with bubbles.
- **No gambling look.** No crates, spins or odds displays, and no paid random items. Voxel chests are found free in the world and come in fixed, visible tiers. The Barrel and Crate models are decor only and never open.
- No romance and no crude humour (no "booty" jokes).
- **No free-form text or drawing.** Players never name ships: the NamePlate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
- No media feed.

PolicyService descriptors Aiden declares: none. There are no paid random items and no paid trading. Stolen cargo is always earned in play and never bought. Crew melee against avatars stays out unless Aiden opens it (a questionnaire gate).

## Kit Composition
Base: none. Reused: nothing from the petsim kits.

We reuse only the *pattern* of the StealAPet/StealAGolem steal flow, not their code: hold-prompt grab, visible carry, drop on hit, victim alert, timed shield with cooldown, online only.

Rewritten: that whole pattern, in M4/M5, with escrow by construction:
- Cargo items live only in server memory.
- An item has exactly one holder at a time.
- Banking is the only write to a profile.

The art source is the in-house voxel kit (`T-Interactive/shared-assets/voxel/`: VoxelBuilder plus model JSONs). It is not a purchased kit.

Hazards to avoid (kit-hazards.md):
- no second `ProcessReceipt` (exactly one, in M6)
- no custom trade or chat channel
- no `Permissions.UsePermissions` or admin flags
- no PROFILE_KEY-style store renames
- no unauthorized kit audio (M1 ships no audio)
- no laser doors or kill bricks

## Retention Design
- **First 60 s (bounce).** You spawn on the pier facing north.
  - Your own voxel sloop is 32 studs ahead, with a bouncing arrow over its mast.
  - A gangplank with rope rails leads aboard, and the wheel has a glowing E prompt.
  - One sail button drops the furled canvas into a full sail and the ship surges.
  - The tutorial panel uses icons, so nothing needs reading.
- **Visible progress every 30 s.**
  - M1: the tutorial counter (1/8 to 8/8), buoy lamps turning green, and the speed readout.
  - M4: the cargo rack visibly filling, and doubloons ticking up at the bank as each chest lid pops open.
  - M3: a new hull colour, sail colour, figurehead or cannon as soon as it is affordable.
- **D1 return reason.** M4 adds a Daily Chart: a new treasure isle row each UTC day.
  - A login streak (up to 7 days) puts a Streak Chest in your hold on the first voyage. It starts unbanked, so it also teaches the bank decision.
  - Your loadout persists from M3.
- **Weekly live-ops slot.**
  - Saturday is "Golden Tide", a row from `Content.TideEvents`: a chest value multiplier plus an earnable flag.
  - Tuesday is "Convoy Day" from M5: AI merchant sloops.

## Core Loop
The full game loop:
1. **Customize in the harbor** (M3). Ownership: the server checks that the option is owned.
2. **Sail out.** Mastery of the notches: the server computes all motion from them.
3. **Find chests** on isles, AI ships and floating loot (M4). Discovery: the server checks prompt distance and that you carry nothing.
4. **Stow in the hold.** Visible racks mean greed and exposure. The server checks that it is your own ship and that a rack slot is free.
5. **Choose:** bank now at an outpost (safe), or push on (raid or sinking risk).
6. **Bank.** One DataStore update: the only persistence write.
7. **Spend** on sidegrades and cosmetics, then repeat.

M5 adds a steal branch: ship vs ship, a splash makes carriers drop, and a grab takes from racks. Every softener applies.

M1 loop (the tutorial): board, take the helm, raise the anchor and set sail, steer through buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. TutorialService checks every step on the server.

## Service Architecture
```
ServerScriptService
  Main                      (Script) [M1]         boot, collision groups, Workspace.Ships, player lifecycle
  Services                  (Folder) [M1]
    RateLimiter             (ModuleScript) [M1]
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, adoptPart [M2]
    ShipController          (ModuleScript) [M1]  motion state, constraints, anchor, bounds
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship
    HelmService             (ModuleScript) [M1]  helm prompt, seat, Helm_Command
    CourseService           (ModuleScript) [M1]  buoy gates, CourseComplete
    TutorialService         (ModuleScript) [M1]  8-step tutorial state
    ProjectileService       (ModuleScript) [M2]  server-stepped cannonballs
    CannonService           (ModuleScript) [M2]  cannon seats, AimMotor, Cannon_Command
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking
    AiShipService           (ModuleScript) [M2]  AI sloop on config routes
    PlayerData              (ModuleScript) [M3]  profile load/save, SCHEMA_VERSION, session lock
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship
    ShipwrightService       (ModuleScript) [M3]  Shipwright_Equip, Shipwright_Buy [M4]
    CargoService            (ModuleScript) [M4]  chests, carry, stow, drop, floating loot (memory only)
    TreasureSpawner         (ModuleScript) [M4]  chest spawns from Content.TreasureTypes
    BankService             (ModuleScript) [M4]  the only doubloon writer, lid beat
    MatchmakingService      (ModuleScript) [M5]  server mode, reserved harbor, teleports
    CrewService             (ModuleScript) [M5]  crews, invites
    StealService            (ModuleScript) [M5]  steal rules, softeners, splash
    ShopService             (ModuleScript) [M6]  doubloon purchases
    ReceiptService          (ModuleScript) [M6]  the ONE ProcessReceipt
ServerStorage
  ShipTemplates             (Folder) [M1]
    Sloop                   (Model, PrimaryPart HullRoot, 158 BaseParts = 153 voxel + 5 functional) [M1]  (+13 M2, +1 M3, +4 M4)
  ProjectileParts           (Folder) [M2]  Cannonball (Part), HolePatch (Part)
  ShipParts                 (Folder) [M3]
    Figureheads             (Folder)  Gull, Dolphin, Turtle: Model each holding union "Figurehead", WorldPivot = Sloop frame
    FlagEmblems             (Folder)  Star, Wave: Model each holding union "Emblem", WorldPivot = Sloop frame
  LootModels                (Folder) [M4]  ChestSmall, ChestCaptain, ChestGilded: Model each (Base union, Lid union, LidMotor)
  VoxelKit                  (Folder, BUILD TIME ONLY: installed in step 0, removed by the world-builder before the first mirror)
ReplicatedStorage
  Shared                    (Folder) [M1]
    Config                  (Folder) [M1]
      Balance               (ModuleScript) [M1]  every tunable
      Content               (ModuleScript) [M1]  row tables
    ShipMath                (ModuleScript) [M1]  pure helpers shared by server and HUD
    VoxelParts              (ModuleScript) [M1]  named-part access for voxel models (BasePart, union or Model)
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
  ShipwrightGui [M3]   CrewGui [M5]   ShopGui [M6]   (ScreenGuis)
StarterPlayer.StarterPlayerScripts
  DeckFollow                (LocalScript) [M1]
  ShipVisuals               (LocalScript) [M1]
Workspace
  Map                       (Folder) [M1]
    Shore                   (Model, ModelStreamingMode Persistent) [M1]  seabed, beach, shore steps, cove arms, boulders, edge walls
    HarborCove              (Folder) [M1]
    BuoyCourse              (Folder) [M1]
    TreasureIsle [M4]   OpenSea.* [M5]
  Ships                     (Folder, created by Main) [M1]
  Terrain                   Water only [M1]
```

### Scripts Detail
**Balance (ModuleScript) — ReplicatedStorage.Shared.Config.Balance [M1]**
- Purpose: the frozen table of every tunable (see Config). Depends on nothing. Read by every script.

**Content (ModuleScript) — ReplicatedStorage.Shared.Config.Content [M1]**
- Purpose: frozen row tables. New content is a row.
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`. Later milestones append tables.
- Rows are keyed by string `Id`. Saved data stores Ids, never indexes.

**ShipMath (ModuleScript) — ReplicatedStorage.Shared.ShipMath [M1]**
- `forward(headingRad): Vector3` returns `(sin h, 0, -cos h)`. Heading 0 = north (-Z), 90 = east (+X).
- `bearingDeg(from: Vector3, to: Vector3)` returns `deg(atan2(dx, -dz)) % 360`.
- `relDeg(a, b)` wraps to -180..180.
- `inBox(part: BasePart, point: Vector3): boolean` checks `part.CFrame:PointToObjectSpace(point)` against the half-size. It is only ever called on functional box Parts (GateTrigger, AboardVolume, BankZone, SafeZone), which are never voxel.
- `turnRate(rudderNotch, speed)`: see ShipController.

**VoxelParts (ModuleScript) — ReplicatedStorage.Shared.VoxelParts [M1]**
- Purpose: one safe way to touch a named part of a voxel model. A named part is a BasePart (one box or a union) or a Model (several boxes, or a union that fell back).
- `baseParts(inst: Instance): {BasePart}` returns `{inst}` for a BasePart, otherwise every BasePart descendant.
- `pivotOf(inst: Instance): CFrame` returns `BasePart.CFrame` or `Model:GetPivot()`.
- `setTransparency(inst: Instance, value: number)` sets it on every BasePart from `baseParts`.
- `setColor(inst: Instance, color: Color3)` [M3]: on each BasePart; a UnionOperation first gets `UsePartColor = true`.
- `shipOf(inst: Instance): Model?` walks ancestors:
  ```lua
  local m = inst:FindFirstAncestorWhichIsA("Model")
  while m and not CollectionService:HasTag(m, "Ship") do
  	m = m:FindFirstAncestorWhichIsA("Model")
  end
  return m
  ```
- `anyAnchored(inst: Instance): boolean` returns true if any BasePart descendant is Anchored.
- Depends on: CollectionService.
- Read by: ShipRegistry, BoardingService, HelmService, DeckFollow, ShipVisuals, HudController; later ProjectileService, HullService, LoadoutService, CargoService, StealService.
- **Rule for every script:** never read or write `.Position`, `.CFrame`, `.Transparency`, `.Color` or `.Massless` on a voxel named part directly. Go through VoxelParts.
  - Exception: the single-box named parts, which are always BaseParts: HullStripePort, HullStripeStarboard, Keel, MainMast, MainYard, SailFull, SailHalf, SailFurled, MastFlag, HelmPedestal, RudderBlade, AnchorRope, SternLantern, BowLantern, NamePlate.
  - Also the functional parts: HullRoot, AboardVolume, HelmSeat, LadderPort, LadderStarboard.
  - Also `Berth<N>.Bollard`, `Berth<N>.Gangplank`, `BerthSign.Board`, `Buoy.Lamp`, `LampPost.Lamp`, `LighthouseLamp`, `FinishFlag.Flag`, `HarbormasterHut.Counter`.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter [M1]**
- The luau-notes template, keyed by remote name: `allow(player, key): boolean`, `clear(player)`.

**Main (Script) — ServerScriptService.Main [M1]**
- Startup, in order:
  1. Assert `Balance`, `Content` and `VoxelParts` load.
  2. Register collision groups idempotently (`IsCollisionGroupRegistered`): `Ships` and `Gangplanks`, then `CollisionGroupSetCollidable("Ships","Gangplanks",false)`.
  3. Create `Workspace.Ships` if missing.
  4. Set the `ReplicatedStorage` attribute `ServerMode = Balance.World.DefaultServerMode`.
  5. Assert the three M1 remotes exist.
  6. `init()` in order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
- `PlayerAdded`: `ShipRegistry.spawnFor`, `CourseService.reset`, `TutorialService.start`. Then iterate `Players:GetPlayers()` for anyone already in.
- `PlayerRemoving`: `RateLimiter.clear`, every service's `clear(player)`, then `ShipRegistry.despawn`.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
- Purpose: one ship per player, at a berth.
- `spawnFor(player)`:
  1. Take the lowest free `BerthIndex` among `Berth`-tagged Parts. Each is `Workspace.Map.HarborCove.Berth<N>.Bollard`; its `Parent` is the Berth Model. If none is free, send `Ui_Notify(HarborFull)` and return.
  2. Clone `ServerStorage.ShipTemplates.Sloop` as `Ship_<UserId>`.
  3. Tag it `Ship` and set attributes (Tags table).
  4. `ship.NamePlate.SurfaceGui.NameLabel.Text = player.DisplayName`.
  5. For every BasePart in `ship:GetDescendants()`: `CollisionGroup = "Ships"`, `CanTouch = false`.
  6. Set the hull density:
     - `local hp = PhysicalProperties.new(Balance.Ship.HullDensity, 0.5, 0, 1, 1)`.
     - For each `p` in `VoxelParts.baseParts(ship.HullBody)`: `p.CustomPhysicalProperties = hp; p.Massless = false`.
     - Every other BasePart descendant except `HullRoot`: `Massless = true`.
     - Never set `CustomPhysicalProperties` on `HullBody` itself: it is a Model.
  7. [M3] `LoadoutService.apply(ship, profile.loadout)`. Swapped parts go through `adoptPart`.
  8. `ship:PivotTo(berthModel.ShipPivot.CFrame)`.
  9. Parent it to `Workspace.Ships`.
  10. `ModelStreamingMode = PersistentPerPlayer`, then `ship:AddPersistentPlayer(player)`.
  11. Unanchor every BasePart descendant. If `VoxelParts.anyAnchored(ship)`, warn, destroy the ship, free the berth and return. Otherwise `ship.HullRoot:SetNetworkOwner(nil)`. One Anchored part left anywhere in a nested Model would anchor the whole welded assembly and make `SetNetworkOwner` throw.
  12. `ShipController.attach(ship, 0)`, `BoardingService.bindShip(ship)`, `HelmService.bindShip(ship)`.
- `adoptPart(ship, inst)` [M2, used by M3/M4]:
  - For each BasePart of `VoxelParts.baseParts(inst)`: `CollisionGroup "Ships"`, `Massless true`, `CanCollide/CanQuery/CanTouch false` unless the caller passes `collide = true`, then a WeldConstraint `RootWeld` to `ship.HullRoot`.
  - Parent `inst` into the ship.
  - Set `Anchored` to match `ship.HullRoot.Anchored`.
  - If the ship is live (HullRoot unanchored), finish with `ShipController.setNetworkOwnerCheck(ship)`.
- Also:
  - `despawn(player)`: destroy the ship and free the berth.
  - `getShip(player)`, `getShipById(id)`, `getOwner(ship)`.
  - `getShipFromPart(part)`: `VoxelParts.shipOf(part)`.
  - `berthPivot(index)`: `Berth<index>.ShipPivot.CFrame`.
- Depends on: Balance, VoxelParts, CollectionService.

**ShipController (ModuleScript) — ServerScriptService.Services.ShipController [M1]**
- Purpose: authoritative motion (risks a, b and d).
- Movement model: one unanchored, server-owned assembly. `HullRoot` has `RootPriority = 127`, and every other BasePart is welded to it by a template WeldConstraint `RootWeld`. `attach()` creates three constraints on `HullRoot.DriveAttachment`:
  - `Drive` (LinearVelocity): `VelocityConstraintMode = Plane`, `RelativeTo = World`, `PrimaryTangentAxis = (1,0,0)`, `SecondaryTangentAxis = (0,0,1)`, `MaxForce = Ship.DriveMaxForce`. Horizontal only.
  - `SeaHold` (AlignPosition): `Mode = OneAttachment`, `ForceLimitMode = PerAxis`, `MaxAxesForce = (0, Ship.HoldForceY, 0)`, `Position.Y = World.SeaLevelY + Ship.RideHeight`, `Responsiveness = Ship.HoldResponsiveness`. Vertical only.
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
- Per-ship state: `sailNotch 0..(#SailSpeeds-1)`, `rudderNotch -RudderNotchMax..+RudderNotchMax`, `anchorDown` (true at spawn), `anchorBusyUntil`, `speed`, `heading` (radians), `emptySince`.
- Each `Heartbeat(dt)`, per ship:
  1. `target = anchorDown and 0 or Ship.SailSpeeds[sailNotch+1]`. Force `target = 0` if `Ship.StopWhenEmpty` and `BoardingService.countAboard(ship) == 0` for longer than `Ship.EmptyGraceSeconds`.
  2. Move `speed` toward `target` at `Ship.Acceleration`. When slowing, use `Ship.Deceleration`, or `Anchor.Deceleration` while anchored.
  3. `turn = rad(Ship.MaxTurnDegPerSec) * rudderNotch/RudderNotchMax * clamp(speed / Ship.SailSpeeds[#SailSpeeds], Ship.MinTurnFactor, 1)`. Set `turn = 0` while anchored. Add `heading += turn*dt`.
  4. Out of bounds (HullRoot outside `World.HarborBounds`): steer toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
  5. `Drive.PlaneVelocity = Vector2.new(sin h * speed, -cos h * speed)`.
  6. `Attitude.CFrame = CFrame.Angles(0, -h, 0) * CFrame.Angles(pitch, 0, roll)`, where:
     - `roll = rad(RollAmplitudeDeg)*sin(2πt/RockPeriodSeconds) - rad(BankPerTurnDeg)*turn/maxTurn`
     - `pitch = rad(PitchAmplitudeDeg)*cos(2πt/RockPeriodSeconds)`
  7. Publish `Speed` and `HeadingDeg` at `Ship.AttributeHz`.
- Buoyancy decision: the ocean is Terrain water (players swim), and Terrain buoyancy is not relied on.
  - `SeaHold`'s Y limit (5e6) is about 5x the assembly weight. The weight comes only from HullBody: about 10,370 stud³ at density 0.5, so about 5,190 mass. Every other part is Massless.
  - The submerged half of HullBody nearly floats the ship by itself.
  - No part of the ship has an interior below the waterline, because Terrain water cannot be kept out of a moving hull. That is why the M4 hold is an open deck rack.
  - No gameplay waves.
- `applyCommand(ship, index)`:
  - `SailUp`/`SailDown`: ±1 notch, clamped.
  - `RudderLeft`/`RudderRight`: ±1, clamped.
  - `RudderCenter`: 0.
  - `AnchorToggle`: dropping is instant. Raising sets `anchorBusyUntil = now + Anchor.RaiseSeconds`, then `anchorDown = false`.
  - It writes `SailNotch`, `RudderNotch` and `AnchorDown`.
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`, which also turns auto-ownership off. HelmService calls it after every `Sit`.
- Depends on: Balance, ShipMath, BoardingService.
- Pre-designed fallback: `Ship.MotionMode = "Kinematic"`. The hull is anchored and PivotTo'd every Heartbeat, and DeckFollow switches to "Delta". It is not built in M1.

**BoardingService (ModuleScript) — ServerScriptService.Services.BoardingService [M1]**
- `isAboard(player, ship)`: true if `VoxelParts.shipOf(humanoid.SeatPart) == ship`, or if `ShipMath.inBox(ship.AboardVolume, root.Position)`.
- At `Boarding.AboardCheckHz` it writes the player attributes:
  - `AboardShipId`: the ShipId, or "".
  - `InWater`: root Y below `World.SeaLevelY + Tutorial.OverboardY` and not aboard.
  - `InWaterSeconds`.
- `countAboard(ship)`: the owner in M1, the crew from M5.
- `boardTo(player, ship)`: `character:PivotTo(ship.HullRoot.BoardPoint.WorldCFrame)`. BoardPoint is at local (0,8.5,5).
- Server triggers:
  - Every `Berth`-tagged Part's `BoardPrompt.Triggered` → `boardTo`, if the berth's ship owner is this player and HullRoot is within `Boarding.MooredMaxDistance` of that berth's `ShipPivot`.
  - `LadderPort`/`LadderStarboard` `ClimbPrompt.Triggered` → `boardTo`, if the owner is this player (M1; M5 opens this to anyone at sea) and root Y is below `HullRoot.Position.Y + 5`.
- `Ship_ReturnRequest` handler: see Data Flow.
- Depends on: ShipRegistry, ShipMath, VoxelParts, RateLimiter.

**HelmService (ModuleScript) — ServerScriptService.Services.HelmService [M1]**
- `HelmPedestal.HelmPrompt.Triggered` checks:
  1. the player owns the ship (crew from M5);
  2. `HelmSeat.Occupant == nil`;
  3. the Humanoid is alive with no `SeatPart`;
  4. the player carries no cargo [M4].
- Then:
  - `HelmSeat:Sit(humanoid)`. HelmSeat has `CanTouch = false`, so touching it never sits anyone.
  - Set ship `Helmsman = UserId` and player `AtHelm = true`.
  - `ShipController.setNetworkOwnerCheck`.
- `HelmSeat:GetPropertyChangedSignal("Occupant")` clears both attributes. Space, the mobile jump button and `LeaveHelm` all end here.
- `Helm_Command` handler: see Data Flow. `LeaveHelm` destroys `HelmSeat.SeatWeld`.
- Notches persist after leaving the helm.

**CourseService (ModuleScript) — ServerScriptService.Services.CourseService [M1]**
- `init()` collects `CourseGate`-tagged GateTrigger Parts sorted by `GateIndex`, and warns if the count differs from `#Content.CourseGates`.
- At `Course.CheckHz`, per ship: `next = owner.CourseGate + 1`.
  - If `ShipMath.inBox(gate[next], HullRoot.Position)` and `BoardingService.isAboard(owner, ship)`: set `CourseGate = next` and send `Ui_Notify(GatePassed, next)`.
  - If that gate `IsFinish`: set `CourseComplete = true` and `CourseTimeSeconds`.
- Writes the ship attributes `NextGateIndex`, `NextGateBearingDeg` and `NextGateRelDeg`.
- `courseStart` is set the first time `AnchorDown` turns false. `reset(player)`.

**TutorialService (ModuleScript) — ServerScriptService.Services.TutorialService [M1]**
- The 8 steps of `Content.TutorialSteps`, polled at `Tutorial.CheckHz`. Writes `TutorialStep` (1..9) and `TutorialComplete`.
- Checks:
  1. `Board`: `isAboard`.
  2. `TakeHelm`: `AtHelm`.
  3. `SetSail`: `not AnchorDown and SailNotch >= 1`.
  4. `Gate1`: `CourseGate >= 1`.
  5. `WalkUnderWay`: not at the helm, aboard, `Speed >= Tutorial.WalkMinSpeed`, and the summed horizontal change of `HullRoot.CFrame:PointToObjectSpace(root.Position)` reaches `Tutorial.WalkDistanceStuds`. The sum resets when the player is not aboard.
  6. `DropAnchor`: `AnchorDown and Speed < Tutorial.AnchoredMaxSpeed`.
  7. `Overboard`: `wasOverboard` is set while `InWater`; the step completes when the player is aboard again.
  8. `Finish`: `CourseComplete`.
- Sends `Ui_Notify(StepDone)` on each step.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
- Wires the UI Brief.
- HelmPanel is visible while `AtHelm`. At the helm it binds `ContextActionService` (High priority, sinks input): W=SailUp, S=SailDown, A=RudderLeft, D=RudderRight, C=RudderCenter, R=AnchorToggle. Unbound on leaving.
- Each button fires `Helm_Command:FireServer(index)`.
- `ActionButton` follows `ProximityPromptService.PromptShown/PromptHidden` (nearest shown prompt), with `prompt.ActionText` as its text. `Activated` calls `prompt:InputHoldBegin()`, then `InputHoldEnd()` after `HoldDuration + Ui.ActionHoldPad`.
- `ReturnButton`: visible when `InWaterSeconds >= Boarding.ReturnInWaterSeconds`, or when not aboard and farther than `Boarding.ReturnMinDistance` from your ship. It fires `Ship_ReturnRequest`.
- Owned-prompt filter (client only, `prompt.Enabled = false`):
  - a ship prompt is disabled when `VoxelParts.shipOf(prompt.Parent)` is not your ship;
  - a berth prompt is disabled when its Part's `BerthIndex` differs from your ship's `BerthIndex`.
- Also: the tutorial panel, the compass, `Ui_Notify` toasts (index range-checked), and the `OwnShipMarker` BillboardGui adorned to your ship's `MastFlag` (a single Part).

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
- The engine's moving-platform support carries walkers. `IdleLock` stops slow slide while standing.
- On `RunService.PreSimulation`, when `Deck.FollowMode == "IdleLock"`, the Humanoid is alive, `SeatPart == nil` and `FloorMaterial ~= Air`:
  - Raycast down `Deck.GroundRayLength`. The `RaycastParams` exclude the character and set `RespectCanCollide = true`, so sails, anchors and non-colliding decor never count.
  - `ship = VoxelParts.shipOf(result.Instance)`. The hit is usually a Part nested in `HullBody`, `Quarterdeck` or `QuarterdeckRamp`, which carry no tag. If there is a ship, `deck = ship.HullRoot`.
  - Store and compare the lock by ship, never by the hit part:
    - idle (`MoveDirection.Magnitude < Deck.IdleMoveThreshold`) with a lock on this ship: `expected = deck.CFrame * stored`. If the drift is above `DriftToleranceStuds` and below `MaxSnapStuds`, set `root.CFrame = expected` and `root.AssemblyLinearVelocity = deck.AssemblyLinearVelocity`;
    - idle with no lock on this ship: store `deck.CFrame:ToObjectSpace(root.CFrame)`;
    - moving: clear the lock.
- `"Engine"` turns the assist off.

**ShipVisuals (LocalScript) — StarterPlayer.StarterPlayerScripts.ShipVisuals [M1]**
- Streaming-safe: uses `CollectionService` added/removed signals on `Ship` and `Buoy`, and `WaitForChild` for every named child before first use.
- Sails: `SailNotch` 0/1/2 shows only `SailFurled`/`SailHalf`/`SailFull`, using `VoxelParts.setTransparency`. These are single Parts that are Massless and non-colliding.
- Anchor: while `AnchorDown` is true, show `AnchorDropped` and `AnchorRope` and hide `AnchorRaised`; otherwise the reverse. Use `VoxelParts.setTransparency`: the anchors are unions, or Models if a union fell back.
- Wake: `ship.HullRoot.WakeAttachment.Wake.Rate = Speed * Ui.WakePerStud`.
- Buoys:
  - `WaitForChild("Float")` and `WaitForChild("Lamp")`, then store `base = buoy:GetPivot()`.
  - Each RenderStepped: `buoy:PivotTo(base * CFrame.new(0, Ui.BuoyBobStuds * sin(2πt/Ui.BuoyBobPeriodSeconds + phase), 0))`.
  - `buoy.Lamp.Color` follows the local player's `CourseGate`: next gate amber #FFB43B, passed green #38D16A, others white #F5F5F5.
- Lighthouse: rotates `Workspace.Map.HarborCove.Lighthouse.LighthouseLamp.BeamAttachment` about Y at `Ui.LighthouseSpinDegPerSec`, on the client. The SpotLight is its child; the lamp cube stays still.
- Finish: when the local player's `CourseComplete` turns true, call `Emit(Ui.FinishBurstCount)` on `BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment.Burst` and on the same path under `FlagRight`.

**Later scripts (specified for TYPE C; not built in M1)**

M2, fight:
- **ProjectileService**:
  - Balls are clones of `ServerStorage.ProjectileParts.Cannonball`, a single Block Part from `Cannonball.json`: Anchored, CanCollide/CanQuery/CanTouch false, moved by the server.
  - Per step it raycasts `pos + vel*dt` with gravity. `RaycastParams`: `FilterType = Exclude`, `FilterDescendantsInstances = { firingShip, every character }`, `RespectCanCollide = true`, so sails and non-colliding decor let balls through.
  - Caps: `Cannon.MaxBallsInFlight`, `Cannon.BallMaxLifeSeconds`.
  - A hit resolves with `ShipRegistry.getShipFromPart(result.Instance)`, then calls `HullService.hit(ship, result.Position)`.
- **CannonService**:
  - Each cannon Model (`CannonPort1/2`, `CannonStarboard1/2`) has `Carriage` (union, RootWeld) and `Barrel` (union, no RootWeld). `AimMotor` is a Motor6D with Part0 = Carriage and Part1 = Barrel at the trunnion.
  - Each cannon also has a `CannonSeat` (Seat, invisible, CanTouch false) and a `CannonPrompt` on Carriage.
  - `Cannon_Command` (Aim ±, Load, Fire): yaw and pitch are clamped from Balance and applied through `AimMotor.C0`. Reload comes from the `CannonTypes` row, and the muzzle velocity is computed on the server.
- **HullService**:
  - `HullHealth` starts at `Hull.MaxHealth`.
  - Each `Hull.HoleThresholdDamage` of damage opens a hole at the free `HoleSlot` nearest to `HullRoot.CFrame:PointToObjectSpace(hitPosition)`. The 6 HoleSlots are Attachments on HullRoot.
  - The hole is a `HolePatch` Part clone (with a `RepairPrompt`), attached with `ShipRegistry.adoptPart`.
  - `WaterLevel` rises by `Hull.WaterPerHolePerSecond` per hole and lowers `SeaHold` by `WaterLevel * Hull.SinkDepthAtFull`.
  - `BailPrompt` on the `BailHatch` Part lowers it by `Hull.BailAmount`.
  - At `WaterLevel >= 1` the ship enters the `Sinking` state: the target Y slides down over `Sink.Seconds`, occupants are unseated to swim, and M4 cargo becomes floating loot. The ship respawns after `Sink.RespawnSeconds`.
  - No damage inside `SafeZone` boxes [M5].
- **AiShipService**:
  - One `AiShip`-tagged Sloop from the same template, spawned through `ShipRegistry.spawnAi` (the same steps as spawnFor, without an owner). ShipController drives it along the `Content.AiRoutes` waypoints (`Ai.ThinkHz`).
  - It fires when the player's ship is within `Ai.FireRange` and inside the arc. When it sinks, the player attribute `ShipsSunk` goes up by 1.

M3, customize:
- **PlayerData**: see Player Data. Lazy store in a `pcall` with an in-memory Studio fallback, `UpdateAsync` session lock, and `BindToClose`.
- **LoadoutService** `apply(ship, loadout)` runs inside spawnFor step 7, before the ship is unanchored:
  - `HullStripePort`/`HullStripeStarboard` `.Color` from `HullPaints` (single Parts).
  - `SailFull`/`SailHalf`/`SailFurled` `.Color` from `SailPatterns` (single Parts).
  - Figurehead swap: `ship.Figurehead:Destroy()`. Then `local m = ShipParts.Figureheads[id]:Clone(); m:PivotTo(ship.HullRoot.CFrame)` (the Model's WorldPivot is the Sloop frame). Then `ShipRegistry.adoptPart(ship, m.Figurehead)`, and destroy `m`.
  - `MastFlag.Color` from `Flags`. A flag with an `Emblem` clones `ShipParts.FlagEmblems[emblemId]` the same way and adopts its `Emblem` union.
  - `CannonType` attribute on each cannon.
  - Every content row is Color3 or a model Id only. No Decal or Texture is ever used.
- **ShipwrightService**: the `Shipwright_Equip`/`Buy` handlers.
  - It binds every ProximityPrompt named `ShipwrightPrompt` under `Workspace.Map`: `HarbormasterHut.Counter.ShipwrightPrompt` and `FigureheadDisplay.FigureheadPlinth.Plinth.ShipwrightPrompt`.
  - Triggering one sets the player attribute `ShipwrightOpen` and remembers that prompt's parent Part. The attribute clears beyond `Shipwright.MaxDistance` of that Part.

M4, treasure:
- **CargoService**:
  - It holds `_carried[player]`, `_shipCargo[ship]` (a list of CargoItem) and `_floating`. A CargoItem is `{ uid, typeId, value, originUserId, stolen }` with exactly one holder.
  - A chest visual is a clone of `ServerStorage.LootModels.<Type>`: `Base` union + `Lid` union + `LidMotor`.
  - `PickupPrompt` sits on `Base` (hold `Cargo.PickupHoldSeconds`) → carry:
    - the chest is welded to `RightHand`, Massless, CanCollide/CanQuery/CanTouch false;
    - walk speed × `Cargo.CarrySpeedFactor`;
    - helm and ladder prompts are refused while carrying.
  - `HoldHatch.StowPrompt` → the chest is pivoted onto the next free `RackBase.Slot<n>` Attachment and attached with `adoptPart`; the rack is capped at `Cargo.MaxSlots`.
  - `Cargo_Drop`, a splash hit or a sinking → floating loot: an anchored chest at sea level with a PointLight and a BillboardGui beacon on `Lid` and its own PickupPrompt, removed after `Cargo.FloatingLootLifetimeSeconds`.
  - When the owner leaves, the ship's cargo becomes floating loot.
- **TreasureSpawner**: fills the `ChestSpawn` points from weighted `TreasureTypes` rows (`Treasure.MaxActive`).
- **BankService**:
  - `HoldHatch.BankPrompt` works only if HullRoot is inside a `BankZone`, the ship is anchored, and the player is the owner or crew.
  - One `PlayerData.update` adds the doubloons and stats. Only after it returns ok does each chest play the lid beat: `LidMotor.DesiredAngle = rad(Bank.LidOpenDeg)` for `Bank.LidBeatSeconds`, then the chest is destroyed.
  - The payout per item is `value * tide multiplier * (stolen and lowTarget and Steal.LowTargetPayoutFactor or 1)`.
  - This is the only doubloon writer.

M5, open sea:
- **MatchmakingService**:
  - A reserved server (`PrivateServerId ~= ""` and `PrivateServerOwnerId == 0`) is `Harbor`, a public server is `OpenSea`, and Studio uses `Dev.StudioServerMode`.
  - Public server + not graduated → custom loading screen, then `ReserveServer` + `TeleportAsync` into a solo harbor.
  - `Voyage_Request(1)` → public servers with the crew; `Voyage_Request(2)` → a reserved harbor.
  - Save and release the lock before every teleport.
- **CrewService**: crews up to `Crew.MaxSize`. The captain owns the ship, crew members do not spawn ships, and bank payouts are split evenly.
- **StealService**: the Steal rules below. `StealPrompt` sits on the victim ship's `RackBase` (a single Part). CrewSplash lives here.

M6:
- **ShopService**: doubloon purchases of `ShopItems` rows.
- **ReceiptService**: the single `MarketplaceService.ProcessReceipt`, with the ledger in `profile.receipts`. Grants cosmetics only.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Helm_Command [M1] | RemoteEvent | client -> server | `commandIndex: number` (into `Content.HelmCommands`, 1-7) | 1) `RateLimiter.allow(player,"Helm_Command")` 2) `typeof == "number"`, integer, not NaN 3) `1..#Content.HelmCommands` 4) Humanoid alive; `ship = ShipRegistry.getShipFromPart(humanoid.SeatPart)` (VoxelParts.shipOf) exists 5) state: `HelmSeat.Occupant == humanoid` and ship `Helmsman == player.UserId`; SailUp only below the max notch, SailDown only above 0, rudder within ±RudderNotchMax, AnchorToggle ignored while `anchorBusyUntil > now`; not `Sinking` [M2]. Silent on failure | `ShipController.applyCommand` or `LeaveHelm` (destroy SeatWeld) |
| Ship_ReturnRequest [M1] | RemoteEvent | client -> server | none (extra arguments ignored) | 1) rate limit 2) per-player `Boarding.ReturnCooldownSeconds` 3) own ship exists; character and root alive 4) not aboard own ship AND (`InWaterSeconds >= ReturnInWaterSeconds` OR distance to HullRoot `> ReturnMinDistance`); not `Sinking` [M2]; not carrying [M4] | `BoardingService.boardTo(player, ship)` |
| Ui_Notify [M1] | RemoteEvent | server -> client | server sends `messageIndex: number, arg: number?` | no OnServerEvent handler exists; the client range-checks the index | toast |
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex` (into `Content.CannonCommands`) | rate limit; integer in range; seated in a `CannonSeat` of a ship they own or crew; Load only when unloaded; Fire only when loaded and reload elapsed; aim clamped to `Cannon.YawLimitDeg`, `PitchMinDeg..PitchMaxDeg`; not in a SafeZone [M5]; not a Protected shooter against players [M5] | ProjectileService.spawn(server muzzle CFrame from `Barrel`, row speed) |
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex, optionIndex` | rate limit; both integers; slot `1..#LoadoutSlots`; option in range; option Id owned; `ShipwrightOpen == true`; ServerMode Harbor or inside a SafeZone | profile.loadout update; LoadoutService.apply on a respawned ship |
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | as Equip, plus: not owned; row `priceDoubloons > 0`; `doubloons >= price` inside the same UpdateAsync | deduct and add to owned in one update |
| Cargo_Drop [M4] | RemoteEvent | client -> server | none | rate limit; player carries an item | floating loot at the server-computed character position |
| Voyage_Request [M5] | RemoteEvent | client -> server | `destinationIndex` (1 OpenSea, 2 Harbor) | rate limit; integer in range; OpenSea requires `graduated`; caller is the captain or solo; not carrying; not Sinking; cooldown | save + unlock, then TeleportAsync of the crew |
| Crew_Invite [M5] | RemoteEvent | client -> server | `targetUserId` (picked from a player list) | rate limit; integer; target in this server, not self, not in a crew; caller is captain; crew below `Crew.MaxSize`; `Crew.InviteCooldownSeconds` | pending invite with TTL; Ui_Notify to target |
| Crew_Respond [M5] | RemoteEvent | client -> server | `accept: boolean` | rate limit; boolean; a pending, unexpired invite exists | join the crew or clear the invite |
| Crew_Splash [M5] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea and not in a SafeZone; the server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing | knockback at `Splash.KnockbackSpeed` (no damage); if carrying, the item drops |
| Shop_Buy [M6] | RemoteEvent | client -> server | `itemIndex` (into `ShopItems`) | rate limit; integer in range; row is doubloon-priced; not owned; enough doubloons inside UpdateAsync | grant cosmetic Id |

Server-side prompts (no remote; the engine enforces `MaxActivationDistance`):
- M1: `HelmPrompt`, `BoardPrompt`, `ClimbPrompt`
- M2: `CannonPrompt`, `RepairPrompt`, `BailPrompt`
- M3: `ShipwrightPrompt`
- M4: `PickupPrompt`, `StowPrompt`, `BankPrompt`
- M5: `StealPrompt`

Each Triggered handler runs the same shape: rate limit, ownership or crew, state. Every prompt has `RequiresLineOfSight = false`, because voxel trim surrounds most prompt holders.

Robux purchases (M6): the client calls only `PromptProductPurchase`. Grants happen in ReceiptService's `ProcessReceipt`, and nothing runs on `PromptPurchaseFinished`.

Server -> client pushes:
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising.
- Everything else replicates as attributes: the ship attributes, and the player attributes `AboardShipId`, `InWater`, `InWaterSeconds`, `AtHelm`, `TutorialStep`, `TutorialComplete`, `CourseGate`, `CourseComplete`, `CourseTimeSeconds`.
- Later: `Doubloons` [M4], `ShipsSunk` [M2], `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].

**Steal rules [M5]** (StealService, all server-side):
- **Where:** OpenSea mode only. The target's HullRoot and the thief are both outside every `SafeZone`. The target is not Protected and is past `ShieldUntil`. The thief is not in the victim's crew.
- **Grab:** `StealPrompt` on the victim's `RackBase` (hold `Steal.GrabHoldSeconds`) moves the top CargoItem from the victim's `_shipCargo` to `_carried[thief]` (the same object, one holder).
  - The victim's crew gets `Ui_Notify(Raided)`.
  - For them, the thief's ship becomes `RevengeTargetShipId` for `Steal.RevengeMarkerSeconds`.
- **Drop:** a splash or a cannon hit on the carrier's ship makes the item float.
- **Stow by a different crew:** the item is marked `stolen`.
  - The origin owner, if still in the server, gets a salvage bank write of `floor(value * Steal.SalvageShare)` (additive, to their own profile).
  - Their shield starts: `ShieldUntil = now + Steal.ShieldSeconds`.
- **Low-renown victim:** if the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's, the payout is multiplied by `Steal.LowTargetPayoutFactor`.
- **Never stealable:** ships, slots, cosmetics, Robux items, doubloons, progression.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default [M1] | number | 0.2 | RateLimiter | fallback gap |
| RemoteCooldowns.Helm_Command [M1] | number | 0.15 | RateLimiter | about 6 presses a second |
| RemoteCooldowns.Ship_ReturnRequest [M1] | number | 1.0 | RateLimiter | spam guard |
| World.SeaLevelY [M1] | number | 0 | ShipController, BoardingService, TutorialService | Terrain water surface |
| World.DefaultServerMode [M1] | string | "Harbor" | Main | M1 is always the harbor |
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360} | ShipController | inside the water fill and edge walls |
| World.OutOfBoundsMaxSpeed [M1] | number | 12 | ShipController | the sea gently turns you back |
| Ship.SailSpeeds [M1] | {number} | {0, 12, 22} | ShipController, HUD | notches 0/half/full, studs/s |
| Ship.Acceleration [M1] | number | 3 | ShipController | about 7 s to full |
| Ship.Deceleration [M1] | number | 4 | ShipController | coasting stop |
| Ship.MaxTurnDegPerSec [M1] | number | 10 | ShipController | radius about 69 studs at half sail |
| Ship.RudderNotchMax [M1] | number | 2 | ShipController, HelmService, HUD | rudder -2..+2 |
| Ship.MinTurnFactor [M1] | number | 0.3 | ShipController | a stopped ship still turns slowly |
| Ship.RideHeight [M1] | number | 0 | ShipController | HullRoot at the waterline |
| Ship.HoldForceY [M1] | number | 5000000 | ShipController | about 5x the weight (HullBody about 10,370 stud³ at density 0.5, about 5,190 mass; every other part Massless) |
| Ship.HoldResponsiveness [M1] | number | 20 | ShipController | firm sea-level hold |
| Ship.DriveMaxForce [M1] | number | 1000000 | ShipController | reaches the target speed without overshoot |
| Ship.AttitudeMaxTorque [M1] | number | 100000000 | ShipController | keeps the deck level |
| Ship.AttitudeResponsiveness [M1] | number | 12 | ShipController | smooth heading |
| Ship.RollAmplitudeDeg [M1] | number | 1.0 | ShipController | life without tipping walkers |
| Ship.PitchAmplitudeDeg [M1] | number | 0.5 | ShipController | as above |
| Ship.RockPeriodSeconds [M1] | number | 8 | ShipController | slow swell |
| Ship.BankPerTurnDeg [M1] | number | 3 | ShipController | lean into turns |
| Ship.HullDensity [M1] | number | 0.5 | ShipRegistry | set on HullBody's BaseParts only; floats near the waterline |
| Ship.StopWhenEmpty [M1] | boolean | true | ShipController | no runaway ships |
| Ship.EmptyGraceSeconds [M1] | number | 5 | ShipController | jumping off doesn't stop the ship at once |
| Ship.AttributeHz [M1] | number | 5 | ShipController, CourseService | limits replication |
| Ship.MotionMode [M1] | string | "Dynamic" | ShipController | "Kinematic" is the unbuilt fallback |
| Anchor.RaiseSeconds [M1] | number | 2 | ShipController | a small beat of effort |
| Anchor.Deceleration [M1] | number | 8 | ShipController | an anchor stops fast |
| Deck.FollowMode [M1] | string | "IdleLock" | DeckFollow | "Engine" turns the assist off |
| Deck.DriftToleranceStuds [M1] | number | 0.05 | DeckFollow | ignore noise |
| Deck.MaxSnapStuds [M1] | number | 3 | DeckFollow | never teleport far |
| Deck.GroundRayLength [M1] | number | 8 | DeckFollow | root to deck |
| Deck.IdleMoveThreshold [M1] | number | 0.1 | DeckFollow | idle vs walking |
| Helm.PromptMaxDistance [M1] | number | 10 | HelmService | reach |
| Boarding.BoardPromptMaxDistance [M1] | number | 10 | BoardingService | reach |
| Boarding.MooredMaxDistance [M1] | number | 30 | BoardingService | BoardPrompt only at the berth |
| Boarding.ClimbPromptHoldSeconds [M1] | number | 0.3 | BoardingService | deliberate |
| Boarding.ClimbPromptMaxDistance [M1] | number | 8 | BoardingService | reach from the water |
| Boarding.ReturnCooldownSeconds [M1] | number | 20 | BoardingService | a rescue, not travel |
| Boarding.ReturnMinDistance [M1] | number | 60 | BoardingService, HUD | only when truly stranded |
| Boarding.ReturnInWaterSeconds [M1] | number | 15 | BoardingService, HUD | or when swimming long |
| Boarding.AboardCheckHz [M1] | number | 10 | BoardingService | freshness |
| Course.CheckHz [M1] | number | 10 | CourseService | a gate is 16 deep; at 22 studs/s the hull spends 0.7 s inside |
| Tutorial.CheckHz [M1] | number | 4 | TutorialService | cheap |
| Tutorial.WalkMinSpeed [M1] | number | 8 | TutorialService | "under way" |
| Tutorial.WalkDistanceStuds [M1] | number | 20 | TutorialService | proves real deck walking |
| Tutorial.OverboardY [M1] | number | -1 | BoardingService, TutorialService | root below the surface |
| Tutorial.AnchoredMaxSpeed [M1] | number | 1 | TutorialService | "stopped" |
| Ui.ToastSeconds [M1] | number | 3 | HudController | |
| Ui.ActionHoldPad [M1] | number | 0.05 | HudController | hold completes cleanly |
| Ui.WakePerStud [M1] | number | 2 | ShipVisuals | wake intensity |
| Ui.BuoyBobStuds [M1] | number | 0.4 | ShipVisuals | ambient life |
| Ui.BuoyBobPeriodSeconds [M1] | number | 4 | ShipVisuals | slow bob (was implicit) |
| Ui.LighthouseSpinDegPerSec [M1] | number | 30 | ShipVisuals | one sweep in 12 s |
| Ui.FinishBurstCount [M1] | number | 40 | ShipVisuals | finish-flag particle burst |
| RemoteCooldowns.Cannon_Command [M2] | number | 0.15 | RateLimiter | |
| Cannon.YawLimitDeg / PitchMinDeg / PitchMaxDeg / AimStepDeg [M2] | number | 30 / -5 / 20 / 3 | CannonService | broadside arc |
| Cannon.LoadSeconds / MaxBallsInFlight / BallMaxLifeSeconds [M2] | number | 1.5 / 24 / 6 | CannonService, ProjectileService | pacing, caps |
| Hull.MaxHealth / HoleThresholdDamage / HolesMax [M2] | number | 100 / 15 / 6 | HullService | about 5 hits to sink an unrepaired ship |
| Hull.WaterPerHolePerSecond / BailAmount / SinkDepthAtFull / RepairHealth [M2] | number | 0.01 / 0.08 / 6 / 15 | HullService | about 17 s to sink with 6 holes |
| Hull.RepairHoldSeconds / BailHoldSeconds [M2] | number | 1.5 / 1.0 | HullService | prompt holds |
| Sink.Seconds / Sink.RespawnSeconds [M2] | number | 8 / 20 | HullService | short loss, fast return |
| Ai.FireRange / FireArcDeg / Health / RespawnSeconds / ThinkHz [M2] | number | 180 / 25 / 60 / 45 / 2 | AiShipService | a beatable sparring partner |
| RemoteCooldowns.Shipwright_Equip [M3] | number | 0.3 | RateLimiter | |
| Shipwright.MaxDistance [M3] | number | 14 | ShipwrightService | UI valid only at a counter |
| Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds [M3] | number | 3 / 1 / 120 / 300 / 10 | PlayerData | luau-notes pattern plus session lock |
| RemoteCooldowns.Shipwright_Buy / Cargo_Drop [M4] | number | 0.5 / 0.5 | RateLimiter | |
| Cargo.MaxSlots / CarrySpeedFactor / PickupHoldSeconds / StowHoldSeconds [M4] | number | 6 / 0.8 / 0.5 / 0.3 | CargoService | a visible, finite hold |
| Cargo.FloatingLootLifetimeSeconds / FloatingLootMax [M4] | number | 180 / 20 | CargoService | part caps |
| Treasure.MaxActive / RespawnSeconds [M4] | number | 6 / 90 | TreasureSpawner | |
| Bank.HoldSeconds [M4] | number | 1 | BankService | |
| Bank.LidOpenDeg / LidBeatSeconds [M4] | number | 100 / 0.6 | BankService | lid pop after the write lands |
| Streak.MaxDays [M4] | number | 7 | BankService/PlayerData | D1 return |
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds / RevengeMarkerSeconds [M5] | number | 2 / 0.25 / 300 / 180 | StealService | rage softeners |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little |
| Splash.Range / ConeDeg / CooldownSeconds / KnockbackSpeed [M5] | number | 10 / 60 / 4 / 20 | StealService | non-damaging hit |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService | first 3 open-sea voyages are safe |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingService | tutorial plus one solo bank |
| Server.OpenSeaMaxShips [M5] | number | 8 | ShipRegistry | 8 player ships x 176 plus 2 AI ships fit the 2800 budget |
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
- `TutorialSteps` [M1], `{Id, Check, Icon, Hint}`:
  1. Board "⚓→" "Board your ship"
  2. TakeHelm "☸" "Take the helm"
  3. SetSail "⛵" "Raise anchor, set sail"
  4. Gate1 "◎" "Sail through the buoys"
  5. WalkUnderWay "👣" "Walk the deck while sailing"
  6. DropAnchor "⚓" "Drop anchor"
  7. Overboard "🪜" "Jump in, climb the ladder"
  8. Finish "🏁" "Finish the course"
- `CourseGates` [M1], `{Index, Name, IsFinish}`: 1 Gate1, 2 Gate2, 3 Gate3, 4 FinishGate (true). Positions live in the world.
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
- `CannonCommands` [M2]: AimLeft, AimRight, AimUp, AimDown, Load, Fire.
- `AiRoutes` [M2]: `{Id="Sparring", Waypoints={(-300,0,-200),(-300,0,-500),(-150,0,-650),(-150,0,-300)}}`.
- `CannonTypes` [M3], sidegrades with DPS within ±15% at their preferred range:
  - Standard: damage 20, reload 4, speed 160
  - Long: 16, 5, 230
  - Swivel: 8, 1.6, 140
- `LoadoutSlots` [M3]: HullPaint, SailPattern, Figurehead, Flag, CannonType.
- `HullPaints` [M3] `{Id, Color, PriceDoubloons}`: HarborBlue #2E6FB5 (free), CoralRed #D9534F, KelpGreen #3E8E5E, SunGold #E0A526. Color3 only.
- `SailPatterns` [M3] `{Id, Color, PriceDoubloons}`: Canvas #F2EBDD (free), Sky #BFE3F5, Sunset #F6B38A. A solid Color3 on the sail Parts; no Decal or Texture.
- `Figureheads` [M3] `{Id, PriceDoubloons}`: Gull (free), Dolphin, Turtle. The model is `ServerStorage.ShipParts.Figureheads.<Id>`.
- `Flags` [M3] `{Id, Color, EmblemId?, PriceDoubloons}`: Crew #2E6FB5 (free, no emblem), Star (#2E6FB5, emblem Star), Wave (#3E8E5E, emblem Wave). Emblems are voxel unions, never decals.
- `TreasureTypes` [M4]: Small value 50 weight 70, Captain 150 weight 25, Gilded 400 weight 5. The visuals are `LootModels.ChestSmall/ChestCaptain/ChestGilded`.
- `RenownTiers` [M4]: thresholds on `stats.valueBanked`: 0, 500, 2000, 6000, 15000.
- `DailyCharts` [M4]: `{DayMod, IsleId, BonusTypeId}`.
- `TideEvents` [M4/M5]: `{Id="GoldenTide", Weekday=7, ChestMultiplier=1.5, FlagId="Star"}`, `{Id="ConvoyDay", Weekday=3, AiConvoy=true}`.
- `Voyages` [M5]: OpenSea, Harbor.
- `ShopItems` / `Products` [M6]: see Monetization.

## Player Data
- **Store:** `HoldFastPlayer_v1` (created in M3), key `u_<UserId>`, `UpdateAsync` only. M1 and M2 are session-only.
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

  Every field through M6 exists in v1.
- **Hard rule:**
  - Unbanked cargo, carried items and floating loot never appear in any profile.
  - Only BankService, ShipwrightService, ShopService and ReceiptService write.
  - Every write adds to or spends from the writer's own session's profile. A salvage credit is an additive write to the victim's own profile.
- **Migration:** none (new store). When M3 lands, the Game Master sets `gamemaster/foreman.json` `dataSchemaFile` to `src-mirror/ServerScriptService/Services/PlayerData.luau`.
- **Unsure:** no. The voxel re-spec changes no field.

## Monetization (design only, M6)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| Hull paint (per ShopItems row with `productKey`) | Developer product | if not in `receipts[purchaseId]`: add the Id to `ownedCosmetics` and write the ledger in the same UpdateAsync | R$ TBD | none |
| Sail pattern (per row) | Developer product | same | R$ TBD | none |
| Figurehead (per row) | Developer product | same | R$ TBD | none |
| Flag bundle | Developer product | same | R$ TBD | none |
| Private server (friends' open sea) | Roblox private servers | engine; MatchmakingService treats `PrivateServerOwnerId ~= 0` as OpenSea | R$ TBD | none |

All prices are R$ TBD (pricing gate). There are no paid random items, no paid currency and no gameplay advantage for sale. Robux items are cosmetic and can never be stolen. Product ids must be real before M6 builds: content-lint C1 blocks id 0.

## World Layout
**Ground planes.** Sea surface Y 0 (`World.SeaLevelY`). Pier and beach tops Y 4. Ship main deck Y 5, quarterdeck Y 8. Cove-arm rock top Y 16, grass top Y 20. Seabed top Y -48.

**Streaming:** on (`StreamingEnabled = true`, `StreamingMinRadius 256`, `StreamingTargetRadius 1024`).
- Player ships are `PersistentPerPlayer` for their owner; other ships are `Atomic`.
- `Workspace.Map.Shore` (a Model) and `HarborCove.Lighthouse` are `Persistent`: 34 parts.
- Every Buoy Model and FinishFlag Model is `Atomic`.
- Clients use CollectionService signals and `WaitForChild` only.

**Lighting (global, M1):**
- `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, `EnvironmentDiffuseScale 1`, `EnvironmentSpecularScale 0.6`, `GlobalShadows true`.
- Atmosphere: `Density 0.28`, `Offset 0.15`, `Color #C9E3F2`, `Decay #7FA6C0`, `Glare 0.2`, `Haze 1.2`.
- Terrain water: `WaterColor #1C7C8C`, `WaterTransparency 0.4`, `WaterReflectance 0.35`, `WaterWaveSize 0.1`, `WaterWaveSpeed 6`.
- Palette: `T-Interactive/shared-assets/voxel/src/hold-fast/palette.mjs`. Bases: deck planks #A8743F (light #BB8651, dark #95622D), hull #6B3F22, rails #5A3A22, sails #F2EBDD, stripe #2E6FB5, buoy red #E8483B, buoy white #F5F5F5, lamps #FFD27A (Neon), hut walls #C99A62, roof #4F6D8A, iron #3A3F45, sand #E8D39A, rock #7D7F7A, grass #6FA84F, gold #E0A526.

**Terrain policy [M1].** Roblox Terrain is smooth, so the only Terrain is Water:
- `Workspace.Terrain:FillBlock(CFrame.new(0,-24,-250), Vector3.new(1200,48,1300), Enum.Material.Water)` covers x -600..600, z -900..400, y -48..0. All bounds are multiples of 4, so they match Terrain's grid.
- Everything solid (seabed, beach, shore steps, cove arms) is a grid-aligned Part on the 1-stud grid with integer extents, SmoothPlastic, in palette colours. The coarse boxes step like voxels.
- Water inside a Part's volume is hidden by the opaque Part.

**Voxel build rules (world-builder):**
- Models are installed as `ServerStorage.VoxelKit` (step 0) and built with `VoxelBuilder.build(model, { parent, pivot, mode, variant })`, `execute_luau`, Edit.
  - Union mode needs `parent` inside Workspace. It fuses each multi-box named part into one UnionOperation with `CollisionFidelity.Box`.
  - A one-box named part always stays a single Part.
- After each build, the world-builder sets `CanTouch = false` on every Part and union under `Workspace.Map`, except the SpawnLocation. No M1-M6 system uses Touched: every zone check polls `inBox`, and seats are CanTouch false.
- A union inherits CanCollide/CanQuery/Massless from its first box. Set each prop the tables below name explicitly, after the union exists.
- Every union that falls back to parts is reported with its part count.
- **Selective-union snippet** (for a model built in parts mode; used on the Sloop and as the fallback for any union):
  ```lua
  local function unionNamed(parent: Instance, name: string, props: { [string]: any }): string
  	local group = parent:FindFirstChild(name)
  	if not (group and group:IsA("Model")) then return name .. ": skipped (not a Model)" end
  	local boxes = {}
  	for _, c in group:GetChildren() do if c:IsA("BasePart") then table.insert(boxes, c) end end
  	local first = table.remove(boxes, 1) :: BasePart
  	local ok, union = pcall(function()
  		return first:UnionAsync(boxes, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
  	end)
  	if not ok or not union then
  		for _, c in group:GetDescendants() do
  			if c:IsA("BasePart") then for k, v in props do (c :: any)[k] = v end end
  		end
  		return name .. ": FALLBACK, kept " .. (#boxes + 1) .. " parts"
  	end
  	union.Name = name
  	union.UsePartColor = false
  	union.Anchored = true
  	for k, v in props do (union :: any)[k] = v end
  	union.Parent = parent
  	group:Destroy()
  	return name .. ": union"
  end
  ```
- **Flatten** (Bollard and Gangplank, whose root Model and core Part share a name):
  1. Rename the built root to `_Flatten`.
  2. Reparent its children to `Berth<N>`.
  3. Destroy `_Flatten`.
  4. Verify: exactly one child of `Berth<N>` is named `Bollard` and it `IsA("BasePart")`; the same for `Gangplank`.
- **Exceptions to pure voxel, all named:**
  - TrussPart ladders (engine climbing).
  - Invisible Seats and functional boxes: HullRoot, AboardVolume, ShipPivot, GateTrigger, hut colliders, EdgeWalls, ChestSpawn, BankZone/SafeZone.
  - The SpawnLocation box, and Terrain water.
  - SurfaceGui text: NamePlate, BerthSign, the hut Sign.
  - ParticleEmitters (Wake, Burst), PointLight and SpotLight.
  - Runtime rotation of whole voxel sub-parts: the lighthouse `BeamAttachment` (client), the cannon `Barrel` via `AimMotor` [M2], and the chest `Lid` via `LidMotor` [M4].
  - Nothing else: no Beam, Decal, Texture, MeshPart, WedgePart, CornerWedgePart, or cylinder/ball Part.
- **Palette cap.** At most 12 keys per model. The Sloop uses all 12 (P p q H h R S B W M Y L). Re-authors reuse existing keys; for example, the M2 Rails gun ports use R and q.

**Voxel asset map [M1]** (pivots in world studs; model origins per the asset table: props at the centre of the base, world pieces as noted):

| Object (path) | Model | Mode | Parts | Pivot CFrame |
|---|---|---|---|---|
| HarborCove.Pier.PierSection01..12 | PierSection.json (re-authored: Deck, PilingPort, PilingStarboard) | union | 3 each = 36 | `CFrame.new(0, 0, 106 + 12*(k-1))`, k = 1..12 → z 100..244, deck top Y 4 |
| Berth<N>.Bollard + BollardTrim | Bollard.json | union, flattened | 2 | Berth table |
| Berth<N>.Gangplank + GangplankTrim | Gangplank.json (to author) | union, flattened | 2 | Berth table |
| Berth<N>.BerthSign (Board, Post) | BerthSign.json (to author) | parts | 2 | Berth table |
| LampPost1..4 | LampPost.json | union: Post union + Lamp Part + LanternFrame union | 3 each = 12 | (-11,4,238), (11,4,238), (-11,4,124), (11,4,124) |
| HarbormasterHut | HarbormasterHut.json | union: Floor, Walls, Roof unions + Counter, Sign Parts; + 3 colliders | 8 | `CFrame.new(-60, 4, 290)` (floor top Y 5, open front +X) |
| Lighthouse | Lighthouse.json | union | 5 | `CFrame.new(180, 20, 80)` (LighthouseLamp centre (180,38.5,80)) |
| Decor.Barrel1..4, Crate1..4 | Barrel.json, Crate.json | union, 1 each | 8 | HarborCove Key objects |
| BuoyCourse.<Gate>.BuoyLeft / BuoyRight | Buoy.json (BuoyRight: variant `White`) | union: Float union + Lamp Part | 2 each = 16 | `CFrame.new(x, 0, gateZ)` |
| FinishGate.FlagLeft / FlagRight | FinishFlag.json (to author) | union (every named part is one box, so 3 Parts) | 3 each = 6 | `CFrame.new(-56,0,-600) * CFrame.Angles(0, math.pi, 0)`; `CFrame.new(56,0,-600)` |
| Shore.Boulder1..6 | Boulder.json (to author) | union, 1 each (a box-spec fallback is unioned too) | 6 | Shore Key objects |
| ServerStorage.ShipTemplates.Sloop | Sloop.json | parts + 7 selective unions | 153 voxel + 5 functional = 158 | built at `CFrame.new(300, 0, 0)` |

**Voxel assets to author** (generator in `src/hold-fast/<Name>.mjs` with voxlib, JSON in `models/hold-fast/`, render reviewed). Until an M1 asset exists, the world-builder builds the box spec given here, which is the contract, in the same mode.
- **M1 (Build Order step 0):**
  - **PierSection re-author** (1-stud): split `Pilings` into `PilingPort` (x -12..-10) and `PilingStarboard` (x 10..12), each z -1..1, y -6..3, keeping the same 3 bands. Each unions to an exact 2x9x2 box.
  - **Gangplank.json** (1-stud; bounds x -2.5..2.5, y 0..3, z -5..5; origin = centre of the plank bottom):
    - `Gangplank`: one box, key P, x -2.5..2.5, y 0..1, z -4..4. Its top is Y 5.0 when pivoted at Y 4.
    - `GangplankTrim`: keys R/q, 2 corner posts (1x2x1) and 1 rope rail (5x1x1 at y 2..3) per side, at z -5..-4 and 4..5.
    - Box spec: the same boxes.
  - **BerthSign.json** (0.5-stud prop; origin = centre of base): `Board` one box, key B, x -0.5..0.5, y 2..5, z -2..2; `Post` one box, key R, x -0.5..0.5, y 0..2, z -0.5..0.5.
  - **Boulder.json** (1-stud; bounds x -3..3, y 0..4, z -3..3; keys K/k, one named part `Boulder`). Box spec: 6x3x6 at y 0..3 plus 4x1x4 at y 3..4, unioned.
  - **FinishFlag.json** (1-stud; origin = pole centre at the waterline):
    - `Pole`: key R, x -0.5..0.5, y -2..14, z -0.5..0.5.
    - `Flag`: key B, x 0.5..4.5, y 10..13, z -0.5..0.5.
    - `Cap`: key Y, x -0.5..0.5, y 14..15, z -0.5..0.5.
    - Box spec: the same 3 boxes.
- **M2:**
  - **Cannon.json** (0.5-stud prop, about 2x1.5x3): `Carriage` and `Barrel` as separate named parts, each a union.
  - **Cannonball.json** (0.5-stud, one 1x1x1 box).
  - **HolePatch.json** (0.5-stud, one 0.5x2x2 box, key h).
  - **Sloop.mjs re-author:** 4 gun ports in `Rails` (post gaps at z -10..-8 and 8..10 on both sides, cap rail kept, keys R/q only); `BailHatch` as a one-box named part at x -2..2, y 5..6, z 8..12, key q.
- **M3:**
  - **FigureheadDolphin.json, FigureheadTurtle.json:** 1-stud grid in the Sloop frame (origin = HullRoot), inside x -2..2, y 2..7, z -37..-32 like the Gull, named part `Figurehead`.
  - **FigureheadPlinth.json** (1-stud): `Plinth` one box 4x3x4 (prompt holder) plus a `PlinthTrim` union.
  - **FlagStar.json, FlagWave.json:** 1-stud grid in the Sloop frame, named part `Emblem`, boxes 1 stud proud of the MastFlag faces (x -2..-1 and 1..2, y 41..44, z -2..2).
- **M4:**
  - **CargoRack.json** (1-stud, Sloop frame): `RackBase` one box x -6..6, y 5..6, z -24..-16, holding the Attachments `Slot1..6` in 2 rows of 3 at x -4/0/4, z -22/-18, top Y 6; plus a `RackFrame` union (non-colliding).
  - **Sloop.mjs re-author:** `HoldHatch` one box x -2..2, y 5..6, z -9..-5, key q; plus a `HatchCoaming` union.
  - **JettySection.json** (1-stud, 8 wide x 10 long, deck top Y 4 at pivot Y 0): Deck + PilingPort + PilingStarboard.
  - **PalmTree.json** (1-stud, about 6x12x6): `Trunk` + `Fronds`.
  - Chest hinge: see the M4 zone.
- **M6:** **ShopStall.json** (1-stud, about 10x9x8): `StallFloor`, `StallFrame` and `Awning` unions, plus `StallCounter` (one box, prompt holder) and `StallSign` (one box, SurfaceGui).

### Shore [M1]  (Workspace.Map.Shore, a Model, ModelStreamingMode Persistent)
- **Position:** Vector3(0, -14, 220) center (beach and arms). **Dimensions:** 520x68x360 studs (x -260..260, y -48..20, z 40..400). The Seabed and EdgeWalls span the whole water fill.
- **Floor / Walls / Accent:** sand #E8D39A, rock #7D7F7A, grass #6FA84F. All SmoothPlastic, Anchored, CanTouch false.
- **Lighting:** none added.
- **Part count:** 29. **Voxel assets:** Boulder (to author). **Assets:** none.
- **Connections:**
  - The pier's south end (deck top 4, ends z 244) meets BeachMain (top 4, front at z 244) flush. `BeachUnderPier` (top 3) sits under the deck joint.
  - Swimmers leave the water by ShoreStepWest1..3 and ShoreStepEast1..3 (1-stud risers).
  - The cove mouth opens to BuoyCourse at z 60, x -140..140 (water).
- **Key objects** (Size; y ranges from the bottom):

  | Part | Size (x,y,z) | Centre | Top Y | Extents |
  |---|---|---|---|---|
  | Seabed | (1200,4,1300) | (0,-50,-250) | -48 | x -600..600, z -900..400; colour #E8D39A |
  | BeachMain | (280,52,156) | (0,-22,322) | 4 | x -140..140, z 244..400 |
  | BeachUnderPier | (24,51,6) | (0,-22.5,244) | 3 | x -12..12, z 241..247 (under the deck and inside BeachMain) |
  | BeachWest / BeachEast | (120,52,140) | (∓200,-22,330) | 4 | x ±(140..260), z 260..400 |
  | ShoreStepWest1 / East1 | (100,51,4) | (∓90,-22.5,242) | 3 | x ±(40..140), z 240..244 |
  | ShoreStepWest2 / East2 | (100,50,4) | (∓90,-23,238) | 2 | z 236..240 |
  | ShoreStepWest3 / East3 | (100,49,4) | (∓90,-23.5,234) | 1 | z 232..236 |
  | WestArmRock / EastArmRock | (120,64,200) | (∓200,-16,160) | 16 | x ±(140..260), z 60..260; rock |
  | WestArmGrass / EastArmGrass | (100,4,180) | (∓200,18,160) | 20 | x ±(150..250), z 70..250; grass |
  | WestArmTip / EastArmTip | (100,56,20) | (∓200,-20,50) | 8 | x ±(150..250), z 40..60; rock |
  | WestArmLedge / EastArmLedge | (8,50,160) | (∓136,-23,160) | 2 | x ±(132..140), z 80..240; rock (a voxel step at the waterline) |
  | EdgeWallNorth / EdgeWallSouth | (1200,200,2) | (0,52,-901) / (0,52,401) | 152 | Transparency 1, CanCollide true, CanQuery false |
  | EdgeWallWest / EdgeWallEast | (2,200,1300) | (∓601,52,-250) | 152 | as above |
  | Boulder1..6 (Boulder.json, union) | 6x4x6 | pivots (-110,4,262), (-95,4,300), (100,4,264), (120,4,320), (-200,20,120), (200,20,200) | base on the beach or grass | rock |

- **Clearances:** nothing solid at z < 242 within |x| 13..37 (the berth ship lanes; rudders reach z 236). The Seabed top (-48) is far below the dropped anchor (y -13).
- **Character:** a warm sand beach closed in by stepped voxel cliffs.
- **Life:** ambient, the lighthouse beam sweeps over the east arm. Reactive, a swimmer can climb the shore steps anywhere along the 100-stud fronts.

### HarborCove [M1]  (Workspace.Map.HarborCove, a Folder)
- **Position:** Vector3(0, 4, 180) center. **Dimensions:** 280x40x240 studs (cove x -140..140, z 60..300).
- **Floor / Walls / Accent:** pier planks #A8743F / #BB8651 / #95622D, pilings #5A3A22, hut walls #C99A62, roof #4F6D8A, iron #3A3F45, lamps #FFD27A (Neon). All from the voxel models.
- **Lighting:**
  - 4 PointLights (Range 20, Brightness 1.5, #FFD27A), each in a `LampPost<N>.Lamp` Part, at (-11,10,238), (11,10,238), (-11,10,124) and (11,10,124).
  - SpotLight (Range 60, Angle 30, Brightness 3, #FFD27A) under `Lighthouse.LighthouseLamp.BeamAttachment`, at (180,38.5,80).
- **Part count:** 98 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, SpawnLocation 1).
- **Voxel assets:** PierSection, Bollard, LampPost, HarbormasterHut, Lighthouse, Barrel, Crate; to author: Gangplank, BerthSign (see above). **Assets:** none.
- **Connections:**
  - The pier (x -12..12, z 100..244, top 4) meets the Shore at z 244 (see the Connection Point).
  - The cove mouth leads to BuoyCourse at z 60.
  - Gangplanks lead onto ships through the 10-wide gangway gaps (ship-local z -5..5).
- **Key objects:**
  - `Pier` (Folder): `PierSection01..12` as in the asset map.
    - Unions: `Deck` (Box, exact 24x1x12, walkable), `PilingPort` and `PilingStarboard`.
    - If the re-author is missing: build in parts mode and union only `Deck` with the snippet (7 parts per section, 84 in all).
  - `Berth1..4` (Model each). Each holds 7 BaseParts:
    - `ShipPivot`: Part 1x1x1, Transparency 1, CanCollide/CanQuery false, Orientation (0,0,0) so the bow points north.
    - `Bollard` (Part, 2x2x1 core, y 4..6): tags `Berth` + `Interactable`; attributes `BerthIndex = N`, `InteractKind = "Board"`. Child `BoardPrompt`: ActionText "Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
    - `BollardTrim` (union, 3x3x3).
    - `Gangplank` (Part, 5x1x8, top Y 5.0): tag `Gangplank` with `BerthIndex = N`; CollisionGroup `Gangplanks`.
    - `GangplankTrim` (union): CanCollide false, CanQuery false, CanTouch false; CollisionGroup `Gangplanks`.
    - `BerthSign` (Model): `Board` (Part) holds a SurfaceGui with a big numeral, facing the pier centreline (Face Right on Berth1/3, Left on Berth2/4); plus `Post` (Part).

    | Berth | ShipPivot | Bollard pivot | Gangplank pivot (walk x range) | BerthSign pivot |
    |---|---|---|---|---|
    | 1 | (-25,0,200) | (-10,4,192) | (-12.5,4,200) (x -15..-10) | (-11,4,208) |
    | 2 | (25,0,200) | (10,4,192) | (12.5,4,200) (x 10..15) | (11,4,208) |
    | 3 | (-25,0,110) | (-10,4,102) | (-12.5,4,110) (x -15..-10) | (-11,4,118) |
    | 4 | (25,0,110) | (10,4,102) | (12.5,4,110) (x 10..15) | (11,4,118) |

    - The plank's walk surface ends at the hull line (ship hull x ±15..±35), is flush with the deck top (Y 5), and sits over the pier-side ladder (top Y 4).
    - The walk from the pier onto the plank is a 1-stud step up.
    - Each ship occupies |x| 13..37 (hull, anchor and ladders). Bowsprit to rudder runs z −43..+36 around its pivot.
  - `LampPost1..4`: see the asset map. Lamp centre Y 10.0 (6.0 above the pier top).
  - `HarbormasterHut` (Model at (-60,4,290)):
    - Floor union (walkable, top Y 5).
    - `Walls` union: CanCollide false, CanQuery false.
    - `Roof` union: CanCollide false, CanQuery false.
    - `Counter`: Part, world x -56..-55, y 5..8, z 286..294, centre (-55.5,6.5,290). The M3 `ShipwrightPrompt` is parented here.
    - `Sign`: Part, world x -52..-51, y 14..17, z 286..294; an optional SurfaceGui "SHIPWRIGHT".
    - 3 invisible colliders (Transparency 1, CanQuery false): `HutColliderBack` (1,10,12) at (-67.5,10,290); `HutColliderSouth` (16,10,1) at (-60,10,284.5); `HutColliderNorth` (16,10,1) at (-60,10,295.5).
    - The Counter closes the open +X front, leaving 1-stud side gaps, so players stand outside at x -55..-51.
  - `Lighthouse` (Model at (180,20,80), Persistent) on EastArmGrass:
    - `Tower` union collides.
    - `Gallery`, `LampFrame` and `Roof` unions: CanCollide false, CanQuery false.
    - `LighthouseLamp`: Part, 4x3x4 Neon. It holds `BeamAttachment` (at its centre), which holds the `SpotLight` (Face Front).
    - No access: there are no stairs, the door is painted on, and the gallery (1 stud wide at the corners) is not walkable.
  - `Decor` (Folder), each a union:
    - `Barrel1` (-9,4,242), `Crate1` (9,4,242)
    - `Barrel4` (-9,4,160), `Crate4` (9,4,160)
    - `Barrel2` (-47,4,283), `Crate2` (-47,4,297)
    - `Barrel3` (-73,4,286), `Crate3` (-73,4,294)
    - All keep a 6-stud clear circle around the SpawnLocation.
  - `SpawnLocation`: see below.
- **Character:** a sunny voxel toy harbor where the obvious path is the pier toward your own ship.
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, your berth's BoardPrompt and the arrow over your ship appear only for you.

### BuoyCourse [M1]  (Workspace.Map.BuoyCourse, a Folder)
- **Position:** Vector3(0, 0, -300) center. **Dimensions:** 240x30x640 studs (x -120..120, z 20..-620).
- **Materials:** buoy floats #E8483B/#F5F5F5 (BuoyRight uses variant `White`), lamps Neon (client-coloured), flags #2E6FB5.
- **Lighting:** none added.
- **Part count:** 26. **Voxel assets:** Buoy; to author: FinishFlag. **Assets:** none.
- **Connections:** the cove mouth at z 60 (open water, 280 wide) to Gate1 at z 0.
- **Key objects.** Each of `Gate1`, `Gate2`, `Gate3` and `FinishGate` is a Model containing:
  - `BuoyLeft` and `BuoyRight` (Models, `ModelStreamingMode Atomic`, tag `Buoy`, attribute `GateIndex`):
    - `Float`: union, 5x6.5x5 box, y -3..3.5, collides.
    - `Lamp`: Part, a 2-stud Neon cube at y 3.5..5.5.
  - `GateTrigger`: Part (100,30,16) at the gate centre. Transparency 1, CanCollide/CanTouch/CanQuery false, Anchored. Tags `CourseGate` (attributes `GateIndex`, `IsFinish`) plus `Checkpoint` (Gates 1-3) or `Goal` (FinishGate).
  - FinishGate only: `FlagLeft` and `FlagRight` (Models, Atomic). Each has `Pole`, `Flag` and `Cap` Parts. `Flag` holds `BurstAttachment` → `Burst` (ParticleEmitter, Enabled false).

  | Gate | Trigger center | Buoy pivots (y 0) |
  |---|---|---|
  | Gate1 | (0,10,0) | (-50,0,0) / (50,0,0) |
  | Gate2 | (-60,10,-200) | (-110,0,-200) / (-10,0,-200) |
  | Gate3 | (40,10,-400) | (-10,0,-400) / (90,0,-400) |
  | FinishGate | (0,10,-600) | (-50,0,-600) / (50,0,-600); flags at (∓56,0,-600) |

  The relative turns between gates are at most 27°, and the gates are 100 wide and 200 apart.
- **Character:** a friendly voxel slalom out to sea.
- **Life:** ambient, the buoys bob. Reactive, the next gate's lamps glow amber, passed gates go green (per player, client-side), and the flags burst at the finish.

### Ship template: Sloop [M1]  (ServerStorage.ShipTemplates.Sloop; runtime Workspace.Ships.Ship_<UserId>)
- **Position:** built at pivot `CFrame.new(300,0,0)` in `Workspace.TemplateBuild` in open water, with everything Anchored, then moved to `ServerStorage.ShipTemplates`.
- **Dimensions:** 22 (x, yard -11..11) x 57 (y -13..44) x 79 (z -43..36). Hull 20 x 9 x 64. Bow at local -Z.
- **Frame:** local origin = HullRoot = waterline midship. Main deck top Y 5, quarterdeck top Y 8.
- **Part count:** 158 BaseParts = 210 voxel boxes − 57 saved by 7 unions + 5 functional parts. 157 RootWelds.
- **Floor / Walls / Accent:** decks #A8743F/#BB8651/#95622D, hull #6B3F22, rails #5A3A22, sails #F2EBDD, stripe and flag #2E6FB5, lanterns #FFD27A Neon (the voxel model's palette).
- **Lighting:** `SternLantern` PointLight (Range 16, Brightness 1.5, #FFD27A). BowLantern is Neon only.
- **Voxel asset:** Sloop.json. **Assets:** none. 0 generated meshes.
- **Named parts** (local bounds from the asset table; CollisionGroup `Ships` and CanTouch false on every BasePart):
  - **Models kept in parts mode:**
    - `HullBody`: 78 parts, x -10..10, y -4..5, z -32..32. Walkable deck layer. Density goes here only.
    - `Rails`: 40 parts, y 5..8, z -31..18, gangway gaps z -5..5.
    - `QuarterdeckRails`: 10 parts, y 8..11.
    - `QuarterdeckRamp`: 3 steps, tops 6/7/8, x -4..4, z 12..18.
  - **Unions** (selective-union snippet; Box collision):
    - `Quarterdeck`: exact 20x3x14 at y 5..8, z 18..32; walkable; props `{CanTouch=false}`.
    - `Capstan`: x -2..2, y 5..7, z -14..-10; `{CanTouch=false}`.
    - `Bowsprit`, `Figurehead` (voxel gull) and `HelmWheel`: `{CanCollide=false, CanQuery=false, CanTouch=false}`.
    - `AnchorRaised`: x -11..-10, y 0..7, z -19..-14; `{CanCollide=false, CanQuery=false, CanTouch=false, Massless=true, Transparency=1}`.
    - `AnchorDropped`: y -13..-6; the same props with `Transparency=0`.
  - **Single Parts:**
    - `HullStripePort` / `HullStripeStarboard`: x ∓(9..10), y 2..4, z -16..32.
    - `Keel`: 2 wide, y -6..-4.
    - `MainMast`: x -1..1, y 5..41, z -3..-1.
    - `MainYard`.
    - Sails (CanCollide/CanQuery false, Massless): `SailFull` y 12..37, `SailHalf` y 25..37, `SailFurled` y 35..37.
    - `MastFlag`: (2,3,5), y 41..44, z -3..2, flies aft.
    - `HelmPedestal`: x -1..1, y 8..11, z 26..28. Tag `Interactable` (InteractKind "Helm"). Child `HelmPrompt`: ActionText "Take helm", E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
    - `RudderBlade`: y -5..2, z 32..36.
    - `AnchorRope`: CanCollide/CanQuery false, Massless.
    - `SternLantern`, `BowLantern`.
    - `NamePlate`: x -4..4, y 2..4, z 32..33. SurfaceGui Face Back with `NameLabel`.
- **Functional parts** (world-builder, not voxel):
  - `HullRoot`: (2,2,2) at (0,0,0). Transparency 1, CanCollide/CanQuery/CanTouch false, RootPriority 127. Attachments:
    - `DriveAttachment` (0,0,0)
    - `BoardPoint` (0,8.5,5)
    - `WakeAttachment` (0,0,32), holding ParticleEmitter `Wake` (white foam, Rate 0)
  - `AboardVolume`: (20,16,64) at (0,13,0). Transparency 1, CanCollide/CanTouch/CanQuery false, Massless.
  - `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), facing -Z. Transparency 1, CanTouch false, Massless.
  - `LadderPort` / `LadderStarboard`: TrussPart (2,10,2) at (∓11,-1,0), spanning y -6..4. Colour #5A3A22, CanQuery true, CanTouch false, Massless. Tag `Interactable` (InteractKind "Climb"). Child `ClimbPrompt`: ActionText "Climb aboard", E, HoldDuration 0.3, MaxActivationDistance 8, RequiresLineOfSight false.
- **Spawn-state visuals stored in the template:** SailFurled 0, SailFull 1, SailHalf 1; AnchorDropped 0, AnchorRope 0, AnchorRaised 1. These match `SailNotch 0` and `AnchorDown true`.
- **Welds:** every BasePart except HullRoot has a WeldConstraint `RootWeld` (Part0 HullRoot) — 157 in all. The template is stored Anchored, and ShipRegistry unanchors it after `PivotTo`.
- **Connections:** the gangway gaps (local z -5..5, 10 wide) meet the berth gangplanks at local z 0. The ladders sit in the gaps under the deck edge.
- **Character:** a chunky voxel toy sloop, readable from 100 studs.
- **Life:** ambient, the rocking roll and the stern wake. Reactive, sails and anchor swap with your commands and the lanterns glow.

Later zones (layout fixed now; interiors belong to their TYPE C):
- **SparringWaters [M2]:** no parts. The AI route is in `Content.AiRoutes` (x -300..-150, z -200..-650). The template gains:
  - `CannonPort1` (-8,5,-9), `CannonPort2` (-8,5,9), `CannonStarboard1` (8,5,-9), `CannonStarboard2` (8,5,9), each rotated to face outboard. Each is a Model with Carriage, Barrel, AimMotor, CannonSeat and CannonPrompt.
  - 6 `HoleSlot` Attachments on HullRoot at (±10.25,1,-12), (±10.25,1,4) and (±10.25,1,20).
  - A `BailHatch` Part with `BailPrompt`.
  - That is +13 BaseParts per ship. RootWelds = BaseParts − 1 − 4 (the Barrels ride on AimMotor).
- **HarborCove additions [M3]:** `FigureheadDisplay` (Model) with a `FigureheadPlinth` pivot at (-47,4,305). The ShipwrightPrompt is on `Plinth`, and three display figureheads (unions) stand on it: +5 parts.
- **HarborCove additions [M4]:** the Harbor `BankZone` Part (100,40,160) at (0,10,170), Transparency 1, non-colliding, tags `BankZone` and `SafeZone`. +1.
- **Template additions [M4]:** `HoldHatch` (Part; Stow/Bank/Steal prompts) and `HatchCoaming` (union), `RackBase` (Part with `Slot1..6`) and `RackFrame` (union, non-colliding): +4 per ship. The M3 flag emblem adds +1 per ship when equipped (budgeted for every ship).
- **LootModels [M4]:** ChestSmall/Captain/Gilded built in union mode.
  - Each has `Base` and `Lid` unions plus a `LidMotor` (Motor6D, Part0 Base, Part1 Lid), with the hinge at the back top edge of the base: ChestSmall (0,1,0.75), ChestCaptain (0,1,1), ChestGilded (0,1,1.25) in model-local studs.
  - `Lid.PivotOffset` sits at the same hinge, for anchored display chests.
  - Both unions must be real unions: a fallback is rebuilt, never shipped.
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, center (-380,4,-760)):
  - `IsleTier1..3`: grid-aligned box Parts, 4 per tier (two crossed rectangles plus two diagonal-fill squares, integer extents, all from Y -48), tops Y 2 sand (about r70), 4 sand (about r60), 6 grass (about r50). 12 parts.
  - `LandingJetty`: 3 JettySections at (-380,0,-698/-688/-678), deck z -703..-673, overlapping IsleTier2 by 3 studs. 9 parts.
  - 6 PalmTrees (12), 4 Boulders (4).
  - 8 `ChestSpawn` Parts (2,1,2, Transparency 1) in a 30-stud ring at y 6.
  - Total 45.
- **OpenSea [M5]:**
  - The water fill enlarges to x -2000..2000, z -3000..400. The Seabed becomes 4 tiles (+3), and the EdgeWalls become 8 (+4).
  - `OutpostEast` (1200,4,-1600) and `OutpostWest` (-1200,4,-2200), 50 parts each:
    - 4 PierSections (12), 2 Bollards (4), a HarbormasterHut (8; its Counter is the shipwright stall), 8 land tier boxes, 4 LampPosts (12), a BankZone and a SafeZone Part (2), 4 decor unions.
  - `IsleNorth` (0,4,-2600) and `IsleEast` (900,4,-900), 27 parts each: tiers 12, 3 palms 6, 3 boulders, 6 ChestSpawn.
  - HarborCove gains `Pier2`:
    - 6 PierSections at pivots (80,0,178+12k), k 0..5, z 172..244 (18 parts).
    - `Berth5` ShipPivot (55,0,200) and `Berth6` (105,0,200), 7 parts each (14), with bollards at (70/90,4,192), gangplanks at (67.5/92.5,4,200) and signs at (69/91,4,208).
    - LampPost5/6 at (69/91,4,238) (6).
    - BeachUnderPier2, x 68..92 (1).
    - ShoreStepEast1..3 shrink to x 118..140 (0 parts), clear of the new ship lanes (x 43..67, 93..117).
    - The BankZone widens to (180,40,160) at (40,10,170).
- **ShopStall [M6]:** ShopStall.json at pivot (40,4,290) on BeachMain, 5 parts.

### SpawnLocation
`Workspace.Map.HarborCove.SpawnLocation` at Vector3(0, 4.5, 232), on PierSection12.
- Size (6,1,6), `Neutral = true`, `Duration = 0`, Colour #95622D, SmoothPlastic, no decal.
- **Orientation (0,0,0)**, so the default LookVector points -Z and the player faces north up the pier. Berths 1 and 2 are about 32 studs ahead, left and right, and the owned ship carries the arrow marker.
- Verify `dot(spawn.CFrame.LookVector, (Berth1.ShipPivot.Position - spawn.Position).Unit) > 0.7` (expected 0.78).
- It is the only SpawnLocation in Workspace.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Berth [M1] | Part (Berth<N>.Bollard, the flattened core) | HarborCove | 4 | BerthIndex: number = 1..4 | berth assignment, BoardPrompt | world-builder |
| Gangplank [M1] | Part (Berth<N>.Gangplank) | HarborCove | 4 | BerthIndex: number = 1..4 | collision-group check | world-builder |
| CourseGate [M1] | Part (GateTrigger) | BuoyCourse | 4 | GateIndex: number = 1..4; IsFinish: boolean = false (true on FinishGate) | gate boxes | world-builder |
| Checkpoint [M1] | Part (GateTrigger) | BuoyCourse | 3 (Gate1-3) | — | GameStateBridge markers() | world-builder |
| Goal [M1] | Part (FinishGate.GateTrigger) | BuoyCourse | 1 | — | markers() | world-builder |
| Buoy [M1] | Model (BuoyLeft/BuoyRight: Float union + Lamp Part) | BuoyCourse | 8 | GateIndex: number | client bob and lamp colour | world-builder |
| Interactable [M1] | Part (Bollard) / Part (HelmPedestal) / TrussPart (ladders) | HarborCove Bollards (4) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
| Ship [M1] | Model | Workspace.Ships (runtime) | 0 in Edit; 1 per player | OwnerUserId: number; ShipId: string = "Ship_<UserId>"; BerthIndex: number; SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number; NextGateRelDeg: number | all ship lookups, VoxelParts.shipOf | ShipRegistry |
| AiShip [M2] | Model | Workspace.Ships | 1 | Route: string = "Sparring" | AI | AiShipService |
| ChestSpawn [M4] | Part | TreasureIsle (+isles M5) | 8 (+12) | — | chest points | world-builder |
| BankZone [M4] | Part | HarborCove (+Outposts M5) | 1 (+2) | — | banking area | world-builder |
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |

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
      RudderGauge (1,0.25) at (0,0) with PipL2, PipL1, PipC, PipR1, PipR2
      RudderLeftButton (0.30,0.70) at (0,0.30)  RudderCenterButton (0.30,0.70) at (0.35,0.30)  RudderRightButton (0.30,0.70) at (0.70,0.30)
    AnchorButton     Pos (0.86,0.28) Size (0.12,0.13)
    LeaveHelmButton  Pos (0.86,0.44) Size (0.12,0.12)
  HudController   LocalScript
```
- **luau-scripter wires:** creates every instance above at these Scale sizes, sets the glyphs (▲▼ ◀ ● ▶ ⚓ ⤵), and handles visibility, attributes and remotes as in HudController.
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, palette colours, and one `UIAnimations` LocalScript (step-done pulse, gate-passed toast slide). Panels follow the design system; the voxel rules apply to the world, not the UI.
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **Text input:** there is no TextBox anywhere. ShipwrightGui [M3], CrewGui [M5] (a player list) and ShopGui [M6] are pick-from-list. The world SurfaceGuis (NamePlate, BerthSign, hut Sign) show only server-set text.

## Signature Moments
1. **First sail.**
   - Trigger: the first `SailNotch` change from 0 to 1.
   - What happens: the furled voxel bundle at the yard gives way to the full voxel sail, the stern wake starts, and the speed readout climbs over about 4 s.
   - After it, the player knows the ship obeys.
   - Built by: ShipVisuals (scripter), the SailFurled/SailFull Parts (world-builder), and a HUD pulse (ui-designer).
2. **Buoy line.**
   - Trigger: the hull enters the next GateTrigger while you are aboard.
   - What happens: the buoy Lamp cubes flip from amber to green and a toast shows "Gate 2/4". At the finish, `FlagLeft.Flag` and `FlagRight.Flag` burst (`Ui.FinishBurstCount` particles, client, 2 s), and the tutorial reaches 8/8.
   - Built by: CourseService and ShipVisuals (scripter), the buoys and flags (world-builder), and the toast (ui-designer).
3. **The raid [M5].**
   - Trigger: a 2 s StealPrompt hold at the victim's RackBase.
   - What happens: a voxel chest leaves the rack and rides on the thief's shoulder with a glow. The victim sees a red revenge marker for 3 min. A splash knocks the chest into the sea, where it bobs with a beacon.
   - Built by: StealService and CargoService (scripter), and the chest models (voxel, world-builder).

## Connection Point
- **From:** Workspace.Map.HarborCove.Pier.PierSection12, whose Deck union is x -12..12, z 232..244, top Y 4.
- **To:** Workspace.Map.Shore.BeachMain, front face at z 244, top Y 4. The joint is flush, with no step.
- **Mechanism:** walking. `Shore.BeachUnderPier` (x -12..12, z 241..247, top Y 3) sits under the deck's last 3 studs and inside BeachMain, so nothing can fall through the seam and the tops never share a plane.
- **Trigger:** none.
- **Secondary exits:**
  - From the water onto `ShoreStepWest1..3` / `ShoreStepEast1..3`, whose tops are 1/2/3 above the surface at z 232..244 along x ±(40..140).
  - Ships leave the cove mouth at z 60 (x -140..140) for BuoyCourse Gate1 at z 0.

## Script Modifications
Nothing is built yet. "CURRENTLY" is the cycle-2 design.

- **VoxelParts (new) [M1].** CHANGE: see Scripts Detail. READS: CollectionService. EDGE CASES: a union that fell back is a Model; a named part missing from a streamed-in ship returns `{}` (callers `WaitForChild` first). INTERACTION: every script that touches ship or world voxel parts.
- **ShipRegistry.**
  - CURRENTLY: step 6 set `HullBody.CustomPhysicalProperties`; step 10 unanchored "all parts"; `getShipFromPart` walked ancestors.
  - CHANGE: the 12-step spawnFor in Scripts Detail (density on HullBody's BaseParts; Massless and CanTouch on the rest; unanchor all; assert; then SetNetworkOwner). `getShipFromPart = VoxelParts.shipOf`. New `adoptPart`, `spawnAi` [M2].
  - READS: Balance.Ship.HullDensity, VoxelParts, the Berth tag on Parts.
  - EDGE CASES: a nested Anchored Part (assert → destroy and free the berth); a flattened Bollard missing (warn at init if `#Berth` tagged ≠ 4).
  - INTERACTION: ShipController, BoardingService, HelmService, LoadoutService [M3].
- **ShipController.** CURRENTLY / CHANGE: code unchanged; the HoldForceY rationale is now 5x. READS: Balance.Ship.*. EDGE CASES: AssemblyMass should read about 5,190; a value near 7,300 means the density or Massless loop missed parts. INTERACTION: none new.
- **BoardingService.**
  - CURRENTLY: `Berth.Bollard.BoardPrompt` on a cylinder; BoardPoint at (0,8.5,0).
  - CHANGE: binds prompts through the `Berth`-tagged Part; BoardPoint is (0,8.5,5); `isAboard` uses `VoxelParts.shipOf(SeatPart)`.
  - READS: VoxelParts, ShipMath.
  - EDGE CASES: the ladder top (Y 4) sits under the gangplank at a berth; the ClimbPrompt `boardTo` is the designed path, not truss climbing.
  - INTERACTION: TutorialService (Board, Overboard).
- **HelmService.** CURRENTLY / CHANGE: unchanged. HelmPedestal is a single Part and HelmSeat a functional Seat.
- **CourseService, TutorialService, Main, RateLimiter, Balance, Content, ShipMath.** Unchanged, except Main asserts VoxelParts, Balance gains 3 Ui rows [M1] and 1 Bank row [M4], and the Content rows for Figureheads and Flags reference voxel model Ids.
- **HudController.**
  - CURRENTLY: an ancestor walk for prompt ownership.
  - CHANGE: `VoxelParts.shipOf(prompt.Parent)` for ship prompts; `BerthIndex` on the prompt's Part for berth prompts. The OwnShipMarker is adorned to `MastFlag` (single Part).
  - EDGE CASES: prompts streaming in later go through PromptShown, so the filter runs on show.
- **DeckFollow.**
  - CURRENTLY: "if the hit's ancestor model is tagged Ship".
  - CHANGE: `VoxelParts.shipOf(result.Instance)`, `RespectCanCollide = true`, lock keyed by ship.
  - EDGE CASES: hits on the quarterdeck union and on nested HullBody Parts both resolve to the ship; the ramp steps are separate Parts of the same assembly.
  - INTERACTION: the walkthrough step-6 deck test.
- **ShipVisuals.**
  - CURRENTLY: toggled sail and anchor parts, `HullRoot.Wake`, rotated `LighthouseLamp`, a finish burst at `FinishGate`.
  - CHANGE: VoxelParts setters, `HullRoot.WakeAttachment.Wake`, spins `LighthouseLamp.BeamAttachment`, `WaitForChild("Float"/"Lamp")` before the first bob, the burst on `FlagLeft/FlagRight.Flag.BurstAttachment.Burst`.
  - READS: the new Ui rows.
  - EDGE CASES: Atomic buoys arrive whole; if a buoy streams out, its pivot is re-captured on re-add.
- **Later (M2-M5).** ProjectileService (exclude the firing ship, RespectCanCollide), CannonService (AimMotor), HullService (HoleSlots on HullRoot, `adoptPart`), LoadoutService (Color3 on single Parts, voxel figurehead and emblem swaps through `adoptPart`), ShipwrightService (two ShipwrightPrompts), CargoService (LootModels, RackBase slots), BankService (lid beat after the write), StealService (StealPrompt on RackBase). Details are in Scripts Detail.

## Progression Arc
- **M1 HarborCove + BuoyCourse:** a solo voxel harbor, where you learn to sail, walk a moving deck and climb back aboard.
- **M2 SparringWaters:** cannons on your sloop; sink an AI sparring sloop.
- **M3 Shipwright:** make the ship yours with paint, sails, figurehead, flag and cannon type. It persists.
- **M4 TreasureIsle:** find chests, stow them in the open rack, and choose to bank or push on.
- **M5 OpenSea:** outposts, isles, other crews, and the steal layer on unbanked cargo.
- **M6 Cosmetics shop:** cosmetic spending only.

The voxel re-spec changes the look, not the escalation. Each step still adds one new verb.

## Build Order
**M1 "Sail" (next build cycle)**

0. **Game Master, HOLD FAST place** (studio 82314721-60c8-4931-bbb0-8aab7da281e5, placeId 111785691949117):
   - a. **Voxel assets (repo, node).**
     - Re-author `PierSection.mjs` (PilingPort/PilingStarboard).
     - Author `Gangplank`, `BerthSign`, `Boulder` and `FinishFlag` to the specs under "Voxel assets to author", then render each for review.
     - If any is missing, the world-builder builds its box spec instead.
   - b. **Clear the place.**
     - Confirm `Workspace.VoxelShowcase:GetAttribute("Temporary") == true`, then destroy `Workspace.VoxelShowcase`, `Workspace.Baseplate` and the stock `Workspace.SpawnLocation`.
     - Confirm that no `LuaSourceContainer` exists in the place.
   - c. **Install `ServerStorage.VoxelKit`:** the `VoxelBuilder` ModuleScript from `lib/VoxelBuilder.luau`, plus one StringValue per needed model JSON named after the model, the same way VoxelShowcase was built.
   - d. **Confirm the universe id.** Use `list_roblox_studios` to confirm universe 10767863521 for the place and record it in `state.json.game`.
1. **luau-scripter:** `Balance`, `Content`, `ShipMath` and `VoxelParts` first; everything reads them. In parallel, **world-builder:** Lighting, Atmosphere, the Terrain water fill (the only Terrain), and the collision groups `Ships` and `Gangplanks`, registered in Edit and set non-colliding.
2. **world-builder, `Workspace.Map.Shore`** (a Model, `ModelStreamingMode = Persistent`), 29 parts:
   - 24 box Parts from the Shore table: Seabed 1, ShoreStepWest1..3 + ShoreStepEast1..3 (6), 4 beach parts including BeachUnderPier, 8 cove-arm parts, and the 4 EdgeWalls.
   - Boulder1..6 in union mode, 1 part each (a box-spec fallback is unioned too): 5 more.
   - Check every top against the table: steps 1/2/3, beach 4, BeachUnderPier 3, arm rock 16, grass 20, tip 8, ledge 2, seabed -48.
3. **world-builder, `Workspace.Map.HarborCove`:**
   - `Pier`: 12 PierSections in union mode (3 parts each). Fallback without the re-author: parts mode plus a `Deck` union, 7 each.
   - `Berth1..4`:
     - ShipPivot.
     - Bollard (union mode, then flattened): tags `Berth` + `Interactable`, `BerthIndex`, `InteractKind`, and `BoardPrompt` on the `Bollard` Part.
     - Gangplank (union mode, then flattened): tag `Gangplank` on the Part; CollisionGroup `Gangplanks` on Gangplank and GangplankTrim; GangplankTrim CanCollide/CanQuery/CanTouch false.
     - BerthSign in parts mode, with the SurfaceGui on `Board`.
   - `LampPost1..4` in union mode: Post union + Lamp Part + LanternFrame union = 3 each. The PointLight goes in `Lamp`.
   - `HarbormasterHut` in union mode. Set `Walls` and `Roof` to CanCollide/CanQuery false, then add the 3 colliders.
   - `Lighthouse` in union mode, Persistent. Gallery, LampFrame and Roof get CanCollide/CanQuery false. `BeamAttachment` plus `SpotLight` go on `LighthouseLamp`.
   - `Decor`: 4 Barrels and 4 Crates in union mode, 1 UnionOperation each.
   - `SpawnLocation`.
   - Then **`Workspace.Map.BuoyCourse`**:
     - 8 Buoys in union mode (BuoyRight with variant `White`), renamed, Atomic, tagged `Buoy` with `GateIndex`.
     - FlagLeft/FlagRight: 3 Parts each, Atomic, with `Flag.BurstAttachment.Burst`.
     - 4 GateTriggers with `CourseGate` plus `Checkpoint` or `Goal`.
   - Finally, set `CanTouch = false` on every BasePart under `Workspace.Map` except the SpawnLocation. Report every union that fell back, with its part count.
4. **world-builder, the Sloop template** in `Workspace.TemplateBuild` at `CFrame.new(300,0,0)`:
   1. `VoxelBuilder.build(Sloop, { parent = workspace.TemplateBuild, pivot = CFrame.new(300,0,0), mode = "parts" })`.
   2. `unionNamed` with the props in the Sloop block: Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped.
   3. Add the 5 functional parts, the HullRoot Attachments (DriveAttachment, BoardPoint (0,8.5,5), WakeAttachment (0,0,32) with Wake), HelmPrompt, both ClimbPrompts, the NamePlate SurfaceGui with NameLabel, and the SternLantern PointLight.
   4. Set the spawn-state visuals: SailFull 1, SailHalf 1, SailFurled 0; AnchorRaised 1, AnchorDropped 0, AnchorRope 0.
   5. Set CollisionGroup `Ships` and `CanTouch = false` on every BasePart, add `RootWeld` to every BasePart except HullRoot, add the `Interactable` tags on 3 parts, set `PrimaryPart = HullRoot`, and anchor everything.
   6. Verify through `execute_luau`:
      - BaseParts = 158 plus the reported fallback extras, and RootWelds = BaseParts − 1;
      - 0 MeshPart, WedgePart or CornerWedgePart;
      - 0 `Part`s with `Shape ~= Block`;
      - every Attachment, Light, ParticleEmitter, ProximityPrompt and SurfaceGui passes the parent check in step 7.
   7. Move the Sloop to `ServerStorage.ShipTemplates.Sloop` and destroy `Workspace.TemplateBuild`. Remove `ServerStorage.VoxelKit` before the Game Master's first mirror: it is a build tool, never mirrored or shipped, and later cycles reinstall it.
5. **luau-scripter:** `ReplicatedStorage.Remotes` with the 3 M1 remotes. Then RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, and Main.
6. **luau-scripter:** the ShipHud structure and HudController, then DeckFollow and ShipVisuals.
7. **Cross-check (world-builder report and roblox-playtester):**
   - Every remote the client fires matches its handler's payload. `Ui_Notify` has no server handler.
   - Tag counts match the Tags table.
   - Workspace holds 153 BaseParts excluding `Workspace.Terrain` (a raw `IsA("BasePart")` count reads 154), plus the reported union-fallback extras.
   - Exactly one SpawnLocation exists in Workspace, and it is `Workspace.Map.HarborCove.SpawnLocation`.
   - `Workspace.VoxelShowcase`, `Workspace.Baseplate` and `ServerStorage.VoxelKit` are gone.
   - `Lighting.Brightness > 0`.
   - For each Berth<N>: exactly one child is named `Bollard` and it is a BasePart; the same holds for `Gangplank`.
   - A downward raycast (RespectCanCollide true) at each `Gangplank` centre hits `Gangplank` at Y 5.0, and a character can walk each gangplank onto its ship.
   - Parent check, which must return 0:
     ```lua
     local bad = {}
     for _, root in { workspace.Map, game:GetService("ServerStorage").ShipTemplates } do
     	for _, d in root:GetDescendants() do
     		if d:IsA("Attachment") or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("ProximityPrompt") or d:IsA("SurfaceGui") then
     			local p = d.Parent
     			local ok = p ~= nil and (p:IsA("BasePart") or (p:IsA("Attachment") and not d:IsA("Attachment")))
     			if d:IsA("SurfaceGui") and d.Adornee then ok = true end
     			if not ok then table.insert(bad, d:GetFullName()) end
     		end
     	end
     end
     return #bad .. " misparented " .. table.concat(bad, ", ")
     ```

**Later milestones (each a TYPE C unless noted)**
- **M2 "Fight"** (C-HYBRID):
  - Author Cannon, Cannonball and HolePatch. Re-author the Sloop (Rails gun ports, BailHatch), then rebuild the template (+13).
  - Build ProjectileService, CannonService, HullService, AiShipService, `ShipRegistry.adoptPart`/`spawnAi`, and the CannonPanel UI.
  - Proof: `ShipsSunk >= 1`.
- **M3 "Customize"** (C-HYBRID):
  - Author FigureheadDolphin/Turtle, FigureheadPlinth and FlagStar/FlagWave.
  - Build `ShipParts.Figureheads` (Gull cloned from the template's union, WorldPivot = the template HullRoot CFrame) and `ShipParts.FlagEmblems`.
  - Build PlayerData (schema v1), LoadoutService, ShipwrightService + ShipwrightGui, and the prompts on `HarbormasterHut.Counter` and `FigureheadDisplay.FigureheadPlinth.Plinth`.
  - Proof: the loadout persists across a rejoin.
- **M4 "Treasure"** (C-HYBRID):
  - Author CargoRack, JettySection and PalmTree, plus the HoldHatch re-author.
  - Build LootModels (union chests with LidMotor), the TreasureIsle, CargoService, TreasureSpawner and BankService (lid beat), plus the BankZone.
  - Add prices on the shipwright rows, the Daily Chart and the streak.
  - Proof: `Doubloons > 0` after banking.
- **M5 "Open Sea"** (B-sized):
  - Build MatchmakingService, CrewService and StealService.
  - Add the OpenSea zones, the enlarged water with 4 seabed tiles and 8 edge walls, Pier2 with Berth5-6, the ShoreStepEast resize and the wider BankZone.
  - Needs the published universe (the task states 10767863521, which the Game Master confirms in step 0d), multi-client tests, and Aiden's server-size setting (#9).
- **M6 "Cosmetics & economy"** (C-SYSTEMIC): ShopService, ReceiptService and the ShopStall. Blocked on the pricing gate and real product ids.

## Part Budget
Existing actuals per area before this cycle: Shore 0, HarborCove 0, BuoyCourse 0, ServerStorage template 0. Nothing is built for Hold Fast. The place holds 665 temporary parts (Baseplate 1, SpawnLocation 1, VoxelShowcase 663), all removed in step 0. Counts are BaseParts after the listed unions.

| Zone or agent | Parts | Notes |
|---|---|---|
| Shore [M1] | 29 | Seabed 1, shore steps 6, beach 4, cove arms 2 x 4, boulders 6, edge walls 4 |
| HarborCove [M1] | 98 | pier 12 x 3 = 36, berths 4 x 7 = 28 (ShipPivot, Bollard, BollardTrim, Gangplank, GangplankTrim, BerthSign.Board, BerthSign.Post), lamp posts 4 x 3 = 12, hut 8, lighthouse 5, decor 8, SpawnLocation 1 |
| BuoyCourse [M1] | 26 | buoys 8 x 2, finish flags 2 x 3, GateTriggers 4 |
| Player ships at peak [M5] | 1408 | 8 x 176 (158 M1 + 13 M2 + 1 M3 emblem + 4 M4); the M1 harbor peaks at 4 x 158 = 632 |
| AI ships at peak [M2/M5] | 352 | 2 x 176 |
| Runtime loose objects at peak | 288 | rack chests 10 ships x 6 x 2 = 120, carried 16 x 2 = 32, floating loot 20 x 2 = 40, isle chests 6 x 2 = 12, cannonballs 24, hole patches 10 x 6 = 60 |
| HarborCove additions [M3 5, M4 1, M5 39, M6 5] | 50 | FigureheadDisplay; BankZone; Pier2 (6 sections 18 + Berth5-6 14 + 2 lamps 6 + BeachUnderPier2 1); ShopStall |
| TreasureIsle [M4] | 45 | tiers 12, jetty 3 x 3 = 9, palms 6 x 2 = 12, boulders 4, ChestSpawn 8 |
| OpenSea outposts x2 + isles x2 [M5] | 154 | 2 x 50 + 2 x 27 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 343 | M2 rail re-author drift, live-ops rows, box-spec fallbacks on world pieces |

Total 2800 of the 2800 budget, including the 343 reserve. Hard limit 3000. Generated meshes: 0.

- **Without unions.** A ship would cost 233 parts at M5 (176 + 57). The world would also cost +48 (pier fallback) and more for decor.
- **Sloop union fallback.** A fallback adds up to 57 parts per ship (570 at the M5 peak), which exceeds the reserve. The template is built once, so a fallback is fixed at build time by re-running the union, never accepted.
- **If the Game Master holds "walkable floors stay Parts" literally,** the Quarterdeck and pier unions go away: +19 per ship (+190 at peak) and +156 for the pier. That drops `OpenSeaMaxShips` to 6.
- **Lever held back.** Re-author `HullBody` as `HullDeck` (walkable Parts) plus `HullSides` (a union whose box is exactly the hull below the deck). It saves about 39 parts per ship. Decide it from the M4 actuals.

**M1 slice:**
- 153 BaseParts in Workspace in Edit (excluding Terrain), plus the 158-part Sloop in ServerStorage.
- Runtime: 311 with one player, 785 with four berths filled.
- The M1 world-builder budget is 250 in Workspace (`TOTAL PART COUNT: n / 250`), with the template reported separately (158).

## PLAY-TEST WALKTHROUGH
**Goal:** as a solo player, board your ship, sail it through all four buoy gates while aboard, walk the deck while under way, and climb back from the water.

**Proof:** player attribute `Players.<name>` `CourseComplete`, expected `true` within 5 seconds of the hull crossing `Workspace.Map.BuoyCourse.FinishGate.GateTrigger`. Read it with `execute_luau`, `datamodel_type: "Server"`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
return string.format("CourseComplete=%s TutorialComplete=%s TutorialStep=%s CourseGate=%s",
	tostring(p:GetAttribute("CourseComplete")), tostring(p:GetAttribute("TutorialComplete")),
	tostring(p:GetAttribute("TutorialStep")), tostring(p:GetAttribute("CourseGate")))
```
Secondary evidence: `TutorialComplete == true`, `TutorialStep == 9`, `CourseGate == 4`. CourseService only sets `CourseComplete` while the player is aboard.

Deck-local position (steps 6 and 8):
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
return tostring(ship.HullRoot.CFrame:PointToObjectSpace(root.Position)) .. " speed=" .. tostring(ship:GetAttribute("Speed"))
	.. " owner=" .. tostring(ship.HullRoot:GetNetworkOwner()) .. " mass=" .. tostring(ship.HullRoot.AssemblyMass)
```

**Controls:**
- **E** triggers the nearest prompt: Board (berth bollard), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
- **At the helm:** W sail up, S sail down, A rudder left, D rudder right, C rudder center, R anchor toggle, Space leave helm.
- **Buttons** under `Players.<name>.PlayerGui.ShipHud.HelmPanel`:
  - `SailColumn.SailUpButton`, `SailColumn.SailDownButton`
  - `RudderRow.RudderLeftButton`, `RudderRow.RudderCenterButton`, `RudderRow.RudderRightButton`
  - `AnchorButton`, `LeaveHelmButton`
- **Rescue:** `ShipHud.ReturnButton`.
- **Steering rule:** read the ship attribute `NextGateRelDeg`. Above 5, set rudder +1 (one RudderRight from center). Below -5, set rudder -1. Within ±5, press RudderCenter. Stay at half sail (notch 1, 12 studs/s).
- Do not click world parts with the mouse (a cycle-1 tooling limit). Every world action is a prompt.
- **Voxel note:**
  - These are Models (navigate by `GetPivot()`): `HullBody`, `Rails`, `QuarterdeckRails` and `QuarterdeckRamp`.
  - These are unions, and a Model if their union fell back (see the world-builder report): `Quarterdeck` and `Capstan`.
  - These are always BaseParts: `MainMast`, `HelmPedestal`, `LadderPort`, `LadderStarboard`, `Berth<N>.Bollard` (the flattened one-box core, which holds `BoardPrompt` whether or not `BollardTrim` fell back) and `Berth<N>.Gangplank` (the one-box walk surface).

**Hazards per zone:**
- `Workspace.Map.HarborCove`: water beside the pier. Falling in is harmless: swim to `Workspace.Map.Shore.ShoreStepWest3` or `ShoreStepEast3` (top 1 above the water, at x ±(40..140), z 232..236), or use the ReturnButton.
- `Workspace.Map.Shore`: the cove-arm cliffs rise 16 (rock) to 20 (grass) studs above the water and cannot be climbed; ships hitting them stop. The lighthouse has no access. EdgeWalls stop swimmers at the water's edge.
- `Workspace.Map.BuoyCourse`: open water. Hitting the cove arms or a buoy stops the ship; steer away.
- Nowhere in M1 can the player die. A death is a bug.

**Steps:**
1. Start play and spawn at `Workspace.Map.HarborCove.SpawnLocation` (0,4.5,232). Within 5 s expect:
   - `Workspace.Ships.Ship_<UserId>` exists with `BerthIndex=1`, `AnchorDown=true`, `SailNotch=0`, and HullRoot Y within ±0.5 of 0;
   - `GetNetworkOwner()` is nil, and `HullRoot.AssemblyMass` is between 4,900 and 5,500;
   - player `TutorialStep=1`, `CourseComplete=false`;
   - `ShipHud.TutorialPanel` visible.
2. Navigate to `Workspace.Map.HarborCove.Berth1.Gangplank` (a 1-stud step up from the pier), then to `Workspace.Ships.Ship_<UserId>.MainMast`. If navigation onto the deck fails twice, stand at `Workspace.Map.HarborCove.Berth1.Bollard` and press E (BoardPrompt, a designed path). Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
3. Navigate to within 10 studs of `Workspace.Ships.Ship_<UserId>.HelmPedestal` and press E (or click `ShipHud.ActionButton`). Expect:
   - Humanoid `SeatPart` = `...HelmSeat`, ship `Helmsman = UserId`, `AtHelm=true`;
   - `ShipHud.HelmPanel.Visible=true`, `TutorialStep=3`;
   - `HullRoot:GetNetworkOwner()` still nil.
4. Click `HelmPanel.AnchorButton` and wait 3 s; expect `AnchorDown=false`. Click `HelmPanel.SailColumn.SailUpButton` once; expect `SailNotch=1`, `Speed >= 8` within 6 s, and `TutorialStep=4`.
5. Steer by the rule toward Gate1 (about 200 studs north). Expect `CourseGate=1` within 60 s and `TutorialStep=5`.
6. Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and ship `Speed >= 8`, because the sails stay set.
   - Walk forward about 30 studs: hold W for 3 s, or navigate to `...MainMast` then to `...Capstan` (by `GetPivot()` if it is a Model). Expect `TutorialStep=6` and `AboardShipId` unchanged.
   - Stand still for 10 s and read the deck-local position twice, 10 s apart. Expect the change to be under 1.0 stud (the deck test).
7. Navigate back to `...HelmPedestal` and press E. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, and `TutorialStep=7`.
8. Click `LeaveHelmButton`. Navigate to the world point `ship.HullRoot.CFrame * Vector3.new(-6, 5, 3)` (deck-local (-6,5,3), inside the port gangway gap and clear of LadderPort at local z -1..1). Face -X in ship space and hold W. Expect root Y < 0 and `InWater=true` within 3 s. If the character cannot leave the deck in 2 tries, use `AgentControl.teleport(name, (ship.LadderPort.CFrame * CFrame.new(-4, -3, 0)).Position)` and report it as a fallback.
9. Swim to `...LadderPort` and press E at its ClimbPrompt (or click `ShipHud.ActionButton`). Expect `AboardShipId` set and `TutorialStep=8`.
10. Take the helm (E), click `AnchorButton` (raise) and `SailUpButton` (notch 1), and steer by the rule through Gate2, Gate3 and FinishGate (about 630 studs, about 60 s at half sail). Expect `CourseGate` to go 2, 3, 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
11. Read the Proof snippet. Click `AnchorButton` and stop play.

**Abort if** any of these happens (a build failure, not a player failure):
- no `Ship_<UserId>` within 10 s;
- HelmPrompt triggers but `SeatPart` stays nil;
- `SailNotch >= 1` and `AnchorDown=false` but `Speed` stays 0 for 10 s;
- `HullRoot:GetNetworkOwner()` returns a Player;
- HullRoot Y leaves [-3, 3], or `HullRoot.CFrame.UpVector.Y < 0.9`;
- `HullRoot.AssemblyMass` is above 6,500 (the density or Massless loop missed nested parts);
- the character falls through the deck;
- `Remotes.Helm_Command` is missing;
- the console shows a script error at server start.

## Risk Areas
- **HIGH: walking on a moving deck.**
  - Decision: a server-owned constraint ship with engine platform support, plus the client IdleLock (DeckFollow, keyed by `VoxelParts.shipOf`). Speeds are at most 22 and turn rates 10°/s.
  - The voxel deck is 78 + 20 (union) + 3 Parts in one welded assembly. The plank tops are coplanar at Y 5 and Y 8, so the seams are flat.
  - Proof: walkthrough step 6.
  - Fallback: `Ship.MotionMode = "Kinematic"` and `Deck.FollowMode = "Delta"`, a TYPE C confined to 2 scripts.
- **HIGH: buoyancy fighting the controller.**
  - Decision: SeaHold at about 5x the voxel weight; density only on HullBody's Parts, everything else Massless; no interiors below the waterline; no gameplay waves.
  - Proof: the HullRoot Y and AssemblyMass abort checks.
- **HIGH: a seated player takes network ownership.**
  - Decision: `SetNetworkOwner(nil)` at spawn, after all 158 parts are unanchored and asserted, turns auto-ownership off. HelmService re-asserts it after every `Sit`, and `adoptPart` re-asserts it after runtime additions.
  - Proof: walkthrough steps 1 and 3.
- **HIGH: controls for phone and agent.**
  - Decision: persistent notch state from HUD buttons and keys. All world interaction goes through ProximityPrompts (E, tap, or ActionButton via `InputHoldBegin`/`InputHoldEnd`) with `RequiresLineOfSight = false`, and there are no world-part clicks.
  - Fallback: if `InputHoldBegin` fails on Default-style prompts, the scripter sets `Style = Custom` and renders them through the same ActionButton.
- **MEDIUM: voxel part budget.**
  - Ships are 158 parts in M1 and 176 at M5 (42 in cycle 2).
  - Decisions: 7 unions per ship; union mode for static decor and for solid-rectangle floors; Persistent streaming for only 34 parts; `OpenSeaMaxShips = 8`.
  - Lever held back: the HullDeck/HullSides re-author.
  - Every cycle budgets from the world-builder's `TOTAL PART COUNT`.
- **MEDIUM: union fallback.**
  - VoxelBuilder and `unionNamed` keep the parts and warn when `UnionAsync` fails, and the fallback carries the same props.
  - All code goes through `VoxelParts`, so a fallback Model still works.
  - Prompt holders are always one-box Parts.
  - The world-builder reports every fallback. A Sloop or LootModels fallback is rebuilt, never shipped.
- **MEDIUM: Box-collision unions over walkways.**
  - A union collides as its bounding box. Only solid rectangles (Deck, Floor, Quarterdeck, Capstan, pilings, Tower, Float, Boulder) collide as unions.
  - Unions whose box would cover a path do not collide: GangplankTrim, hut Walls/Roof, Lighthouse upper parts, RackFrame [M4].
  - Rails, QuarterdeckRails, QuarterdeckRamp and HullBody stay Parts.
  - The playtester raycasts every gangplank and walks it.
- **MEDIUM: pathfinding onto an unanchored ship.** Decision: `BoardPrompt` on the berth bollard is a designed second path, and `ReturnButton` rescues stranded swimmers.
- **MEDIUM: agent steering latency.** Decision: gates 100 wide and 200 apart, half sail, and `NextGateRelDeg` published on the ship. Gates count in order, so a missed gate is recoverable.
- **MEDIUM: server authority.**
  - The client sends only command indexes.
  - The only teleport (`boardTo`) goes to a server attachment.
  - Every remote is rate-limited (E5), every M1 remote has an M1 client firer (R1), and no handler parameter carries a reward word (R3).
- **MEDIUM: streaming.**
  - Own ships are PersistentPerPlayer; the Shore and the Lighthouse are Persistent; buoys and flags are Atomic.
  - Every client script uses tag signals and `WaitForChild` before its first use of a part.
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.**
  - The task says universe 10767863521 exists; the Game Master confirms it in step 0d.
  - A ReplicatedFirst loading screen covers the teleport, and graduated players skip the harbor bounce.
- **MEDIUM [M5]: rage from stealing.** The rage budget holds:
  - only unbanked cargo, at sea, from online victims, outside safe zones, never from protected players;
  - salvage share 25%, 5-min shield, 3-min revenge marker;
  - low payout for robbing low-renown ships;
  - banking at every outpost, with the lid beat played only after the write lands.
- **HIGH if violated [M4/M5]: cargo duplication.** Cargo lives only in server memory, with one holder per item, and banking is the only write. Chest Models are visuals of that holder, never data.
- **LOW: harbor lanes.** In the harbor, Berth3's ship sits 22 studs ahead of Berth1's bow, so with 3 or more players a Berth1 ship must back off before turning out. The harbor is solo in live play (reserved servers). This only affects Studio multi-client tests. ShipRegistry fills berths 1, 2, 3, 4 in order.
- **LOW: hut shell.** The Walls and Roof unions are visual only, and the 3 invisible colliders carry the collision. The playtester checks both.
- **LOW: z-fighting.** The pier/beach joint uses BeachUnderPier (top 3), and the gangplank ends at the hull line. Every other overlap hides its top face inside rock or sand.
- **LOW: exceptions to pure voxel.** All are named in the voxel build rules, including the AimMotor [M2] and LidMotor [M4] rotations.
- **LOW [M3]: DataStore in Studio.** Resolve the store lazily inside a `pcall`, with an in-memory fallback.
- **LOW [M6]: C1 blocks product id 0.** Build no purchase paths until real products exist.

## Mobile Checklist
- [x] every action has a touch path: HUD buttons, tap prompts, ActionButton, the jump button leaves the helm, ReturnButton, and shore steps with 1-stud risers out of the sea
- [x] UI is Scale-based; every button is at least 0.12 of screen height (about 47 pt), clear of the thumbstick and jump zones
- [x] parts under budget: M1 is 153 in Workspace in Edit (slice 250) and 785 at the 4-berth harbor peak; the full game is 2800 including a 343 reserve, under the 3000 hard limit, with 0 generated meshes

## WAITING ON AIDEN
- None

Still open in state.json from cycle 2 and unchanged; do not add them again: #6 and #7 (questionnaire), #8 (pricing), #9 (studio_ui; its 16 players / 8 ships still holds, because voxel ships fit the budget at 8). Aiden may mark #5 resolved: the task says universe 10767863521 exists, and the Game Master confirms it in Build Order step 0d and records it in `state.json.game`. Aiden may also mark #10 resolved: voxel models are built from Parts in code, so no upload key is needed.

Sources: [Roblox games API (Pirate Mayhem, Ship., Steal An Egg, Arcane Odyssey)](https://games.roblox.com/v1/games?universeIds=7820099744,10134991876,10563114921,1180269832), [Pirate Mayhem](https://www.roblox.com/games/110823256031006/Pirate-Mayhem), [Ship. [AGE OF STEEL]](https://www.roblox.com/games/72782079601798/Ship). Carried from cycle 2: [rblxdb chart](https://rblxdb.com/best-roblox-games), [Steal a Boat](https://www.roblox.com/games/128119503983854/UPD-Steal-a-Boat), [Pirate Simulator](https://www.roblox.com/games/1405116413/Pirate-Simulator), [Pirate Legends](https://www.roblox.com/games/8811261919/Pirate-Legends), [Build A Boat For Treasure (Rolimon's)](https://www.rolimons.com/game/537413528), [Tradelands](https://www.roblox.com/games/198116126/Tradelands), [Characters on Moving Platforms](https://devforum.roblox.com/t/characters-on-moving-platforms-now-live/183385).

Files read:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\decisions.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\README.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\lib\VoxelBuilder.luau
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\src\hold-fast\ (Sloop.mjs, palette.mjs, PierSection.mjs, HarbormasterHut.mjs, Lighthouse.mjs, Bollard.mjs, LampPost.mjs, Buoy.mjs, chest.mjs)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\models\hold-fast\Crate.json

ARCHITECTURE COMPLETE