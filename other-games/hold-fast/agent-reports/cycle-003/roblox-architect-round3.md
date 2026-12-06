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
You build up one ship like a tycoon base in a safe harbor, sail it yourself, and fill its open cargo racks with treasure. Anything built onto the ship is permanent. Cargo is safe only once you bank it at an outpost. The genre gives us a steerable ship, crews and ship-vs-ship fights. The hook adds a steal layer that can take only what is in your hold. A player can always lower the risk by banking early, and the ship itself (the base) can never be stolen. The world is a chunky voxel toy harbor: every visible object is built from grid-aligned cubes.

Notes for the Game Master:
- **Place state.** The HOLD FAST place (placeId 111785691949117) holds only `Workspace.Baseplate`, the stock `Workspace.SpawnLocation` and `Workspace.VoxelShowcase` (13 models, 663 parts, attribute `Temporary`). It has no scripts, so nothing collides with this design's paths. Build Order step 0 clears it.
- **Decision needed before Build Order step 2.** The task says "walkable floors stay Parts". This design breaks that rule for three solid-rectangle walkable floors, which it builds as unions: PierSection `Deck`, hut `Floor` and Sloop `Quarterdeck`. See "Departures" in the changelog. Record accept or overrule in the cycle report.
  - **Accept:** `Server.OpenSeaMaxShips = 8` stays.
  - **Overrule:** costs at least +639 parts (see Part Budget). It also forces `OpenSeaMaxShips = 6`, drops Pier3, and changes the #9 note to 16 players / 6 ships.

## Voxel re-spec (cycle 3)
What changed from the cycle-2 document, and why. Gameplay rules, remotes, the data schema and the walkthrough steps are unchanged unless listed here.

- **Art path.** Every visible object is either a voxel model from `T-Interactive/shared-assets/voxel/models/hold-fast/` or a grid-aligned box Part.
  - Generated meshes drop from 10 planned to 0. The wheel, anchor, gull, barrel, crate, cannon, dolphin, turtle, palm and chest are all voxel models now. Aiden decided this on 2026-09-24 (decisions.md).
  - "LOW: art path" leaves the Risk list: nothing is imported, so no upload key is needed.
- **Terrain policy.** Terrain is Water only, because swimming, buoyancy and the water surface need it.
  - The seabed, beach, shore steps and cove arms are Parts on the 1-stud grid, in the new zone `Workspace.Map.Shore`.
  - Four invisible edge walls keep swimmers inside the water fill. Cycle 2 let a player walk off the beach at z 400 and fall.
- **Pier.** Now 12 `PierSection` tiles covering z 100..244. Cycle 2 had one 24x1x123 `PierDeck` at z 120..243 plus 8 cylinder pilings.
  - The tiles are 12 long.
  - `PierSection.mjs` is re-authored so `Pilings` splits into `PilingPort` + `PilingStarboard`. A single Box union of both would be a wall 24 wide.
- **Berths.** Berth1/2 move from z 205 to 200, and Berth3/4 from z 135 to 110.
  - The voxel Sloop is 79 long (bowsprit tip at z -43, rudder at z +36). At the cycle-2 spacing, the Berth1 bowsprit ran through Berth3's stern rail.
  - Rudders now sit 8 studs off the beach front.
- **Bollard.** Now 3x3x3, built in union mode and then flattened, so `Berth<N>.Bollard` is always the one-box core Part. That Part carries the tags `Berth` + `Interactable` and the `BoardPrompt`. Cycle 2 used a 2x2x2 cylinder.
- **Gangplank.** New model, `Gangplank.json`. Cycle 2 had a 7x0.6x8 Part at x ±(10..17).
  - The walk surface is one 6x1x8 box at x ±(9..15), top Y 5.0.
  - It overlaps the pier by 3 studs, ends at the hull line so it never overlaps the moving deck, and sits over the ladder.
  - `GangplankTrim` does not collide, because a Box union of both rails would cover the walk.
- **Ladders.** TrussPart (2,10,2) at local (±11,-1,0), spanning y -6..4, so they sit under the gangplank and the deck top. Cycle 2 had (2,12,2) at (±11,0,0), which poked through the gangplank.
- **BerthSign.** Now a Model: `Board` (holds the SurfaceGui) and `Post`.
- **LampPost.** The light sits at Y 10.0, 6.0 above the pier (it was 10.6). Posts stand at z 238 and z 124.
- **Harbormaster hut.**
  - Its `Counter` is the shipwright counter; the name `ShipwrightCounter` is retired.
  - `Walls` and `Roof` are non-colliding unions, and 3 invisible colliders carry the collision.
  - `Floor` is a union.
- **Lighthouse.** Built in union mode, with no access.
  - The gallery is only 1 stud wide at the corners, so it is not walkable. The door is painted on.
  - The SpotLight sits on `LighthouseLamp.BeamAttachment`, and ShipVisuals spins that attachment. Spinning the 4x4 lamp cube itself would clip its frame posts.
  - The lamp is now 4x3x4 (it was 3x3x3).
- **Buoys.** Each buoy is a Model: a `Float` union plus a `Lamp` Part, which is a 2-stud Neon cube (it was a ball). Buoys stream as `Atomic`.
- **Finish flags.** New model, `FinishFlag.json`. The burst plays at `FlagLeft|FlagRight.Flag.BurstAttachment.Burst`.
- **Sloop.** 42 parts become 158 BaseParts: 153 voxel plus 5 functional.
  - `HullBody` is a Model of 78 Parts.
  - Seven named parts are Box unions: Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped.
  - Every named-part Model gets a `PrimaryPart`, so `GetPivot()` follows the ship while it sails.
  - `BoardPoint` moves to (0,8.5,5), clear of the mast. `Wake` moves to `HullRoot.WakeAttachment`.
  - The template stores the spawn state: SailFurled, AnchorDropped and AnchorRope visible.
  - MastFlag is (2,3,5) and flies aft. The Keel is 2 wide. BowLantern is Neon with no light.
- **Departures from the task and the voxel README (Game Master sign-off needed):**
  - **Walkable floors.** The task says walkable floors stay Parts, and its "210 per ship" figure assumed parts mode.
    - Three walkable floors are solid rectangles: PierSection `Deck` (24x1x12), hut `Floor` (16x1x12) and Sloop `Quarterdeck` (20x3x14). A Box union of a solid rectangle collides exactly as that box, so these three are unions.
    - The README allows this: it keeps parts only for floors "you want to collide per box".
    - Every other walkable floor stays Parts: HullBody, QuarterdeckRamp, and Rails (whose union box would cover the deck).
    - `OpenSeaMaxShips = 8` depends on these savings. Keeping them as Parts costs at least +639 parts and 2 ships (see Part Budget).
  - **Script-hidden and swapped unions.** The README rule is "keep parts for anything a script hides, recolours or attaches to". Against it, `AnchorRaised`/`AnchorDropped` (hidden and shown by ShipVisuals) and `Figurehead` (swapped by LoadoutService) are unions.
    - Every access goes through `VoxelParts`, whose `setTransparency` covers either a union or a fallback Model.
    - Swaps go through `adoptPart`.
    - This saves 22 parts per ship.
- **Leaving the berth.** Before Gate1, CourseService now aims `NextGate*` at a lane-exit point (the berth's x, at z `Course.LaneExitZ` = 60) until the hull clears the cove mouth.
  - Cycle 2 aimed at Gate1 from the start. From Berth1 that bearing is +7° and grows, which steers a ship that is 1 stud off the pier into the pier for about 130 studs.
  - The walkthrough holds the rudder at centre until z 60.
- **Scripts.**
  - New module `ReplicatedStorage.Shared.VoxelParts`. Its `pivotOf` uses `GetPivot` only on a Model that has a PrimaryPart.
  - `ShipRegistry.spawnFor` is rewritten:
    - density on HullBody's BaseParts, Massless on every other BasePart, CanTouch false;
    - streaming mode set before parenting;
    - unanchor all, assert, then `SetNetworkOwner`.
  - The Berth count check reads `World.BerthCount`.
  - `adoptPart` never RootWelds a Motor6D `Part1` (the chest Lid, the cannon Barrel).
  - DeckFollow and HudController resolve ships with `VoxelParts.shipOf`. ShipVisuals uses the new paths.
  - `LoadoutService.apply` runs at spawn and also on the live ship, so Shipwright_Equip applies at once, as in cycle 2.
- **M2.**
  - Cannons sit at (∓8,5,±9) on the deck top, in new Rails gun ports. Cycle 2 had them at (∓9,6.5,±6).
  - `HoleSlot`s sit at x ±10.25, y 1, just outside the voxel hull face. Cycle 2 had x ±10, y 1..3.
  - `CannonPrompt` ("Man cannon") moves to `CannonSeat`, which is a Part in every build. Balls leave from a `Barrel.Muzzle` Attachment.
  - Template additions drop from +16 to +13, because there is no cannon mesh.
- **M3.**
  - Figurehead swaps are voxel unions attached through `adoptPart`.
  - Flag emblems are voxel unions (+1 per ship).
  - `FigureheadDisplay` is a 14x3x6 plinth holding three figurehead unions: +5 parts (was about +6 with meshes).
- **M4.**
  - `TreasureIsle` goes from a Terrain FillCylinder to 12 axis-aligned `IsleTier` box Parts plus `IsleUnderJetty`.
  - `LandingJetty` goes from one (8,1,30) Part to 3 `JettySection`s. The deck spans z -703..-673, flush with IsleTier2.
  - The isle goes from about 40 parts to 46.
  - Chests are voxel unions with a `LidMotor` hinge. The lid beat plays after the bank write.
  - The hold is `HoldHatch` + `HatchCoaming` + `RackBase` + `RackFrame`: +4 per ship (was +2).
- **M5.**
  - Outposts drop from about 120 parts to 50 each, and isles from about 40 to 27 (OpenSea total 320 to 154), because voxel pieces union.
  - Ships are 79 long, so Pier2 now carries only Berth5-6. A mirrored `Pier3` (Berth7-8) keeps 8 berths for `OpenSeaMaxShips = 8`. Cycle 2 had Berth5-8 on one pier.
  - The shore steps shrink to x ±(118..140), and the BankZone widens to 260.
  - Outpost bollards are decor and carry no `Berth` tag.
- **M6.** The ShopStall drops from about 12 parts to 5.
- **Balance.**
  - The `Ship.HoldForceY` rationale becomes about 5x the weight, because only HullBody has mass.
  - New rows: `World.BerthCount`, `Course.LaneExitZ`, `Ui.BuoyBobPeriodSeconds`, `Ui.LighthouseSpinDegPerSec`, `Ui.FinishBurstCount` [M1]; `Bank.LidOpenDeg`/`LidBeatSeconds` [M4].
  - `Server.OpenSeaMaxShips` stays 8.
- **Budget.**
  - Total 2000 with a 785 reserve becomes 2800 with a 303 reserve.
  - Per ship: 60 becomes 176 at M5.
  - M1 Workspace in Edit: 75 becomes 153.
  - Runtime loose objects: 140 becomes 288. A voxel chest is 2 unions, and carried and isle chests are now counted.
- **Originality.** Rows were re-checked on 2026-09-24.
  - Pirate Mayhem and Ship. [AGE OF STEEL] are added as the closest loop and metadata matches.
  - Pirate Simulator! and Pirate Legends move to "also checked".
  - The verdict is unchanged.
- **Risk list.**
  - Removed: "smoke place collides on paths" (the HOLD FAST place has no scripts) and "art path".
  - Added: voxel part budget, union fallback, Box-collision unions, pier scrape, harbor lanes, hut shell, z-fighting, exceptions to pure voxel.
- **Gates.** No new gate. #9 (16 players, 8 ships) still holds: Pier1-3 give 8 berths, and 8 ships fit the budget with the floor unions.
- **For the Game Master.** `state.json` `next_planned` still says "prefer a fresh Baseplate". Build Order step 0 now clears the HOLD FAST place instead.

## Originality Check
Roblox games API data, given as playing now / lifetime visits. Each row shows its date.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Steal An Egg (1,844,548 / 5.08B, 2026-09-24) | Steal eggs from guardians and from other players' base plots on foot, hatch them, earn idle income, upgrade the base | Nothing on the base can be stolen. Only cargo in transit can be taken, only at sea, and you control the risk by banking. The base moves and you steer it | No "Steal a", no eggs or pets. The icon is a voxel sloop at sea with glowing chests on open racks. Keywords: ship, sail, harbor, cargo, bank, crew | An ocean map (harbor cove, buoy course, isles, outposts), not a row of static base plots |
| Build A Boat For Treasure (14,773 / 5.20B, cycle 2) | Build a boat freely from blocks, float down a linear river of obstacles, collect gold at the end | One fixed hull template with slot swaps and no free-form building. You steer with sail and rudder notches on open water. There is a bank-or-risk cargo choice and PvP | No "Build a Boat" or "for Treasure". Our voxel look is closest to its blocks, so our icon shows one finished voxel sloop sailing, with no build grid, block palette or river | Cove plus open sea, no linear stages, no team build plots |
| Pirate Mayhem (85 / 25.5M, 2026-09-24) | Team pirate deathmatch: fire cannons, board the enemy ship, sink it | No avatar combat and no deathmatch teams. Ships are permanent bases, the loss surface is unbanked cargo, and you learn in a solo harbor first | No "Pirate", "Mayhem", "battle" or "deathmatch". The icon shows cargo and banking, not a fight | Harbor, course, isles and outposts, not a two-team arena |
| Ship. [AGE OF STEEL] (162 / 2.15M, 2026-09-24) | Steer a ship on an open ocean, upgrade it, fight pirates and sea creatures | No creatures, no age or steel tiers. Progress comes from banked cargo, with a steal layer on unbanked cargo only | Its description opens "Hold on tight to the wheel", close to our title. Our description never says "hold on tight" or "rough sea" and leads with "bank your treasure" | A solo harbor, then outposts with banks, not a boundless ocean |
| [UPD] Steal a Boat (485,188 visits, 0 playing, cycle 2) | Buy boats that earn income at your port, sneak into rival ports to steal their boats, rebirth | Boats can never be stolen. You sail your own boat, and only its voyage cargo is at risk | No "Steal a", no rebirth or income-boat wording | Moving ships at sea, not a lineup of static ports |

Also checked:
- Pirate Simulator! (45.9M), Pirate Legends (9.1M), Tradelands (53.4M) and Arcane Odyssey (155M, 462 playing). None has a self-steered, unstealable base ship with bank-or-risk cargo.
- The title "Hold Fast" collides only with a small devforum melee game, "HOLDFAST".
- "Sea of Thieves" names and art are never used.

Verdict: PASS. No listed game combines a steerable, permanent, unstealable base ship with a bank-or-risk cargo layer. The voxel restyle changes only our icon concept, and that concept still avoids Build A Boat's building look.

## Content Label
Minimal. What we will not put in:
- **No blood and no avatar violence.** The game never changes `Humanoid.Health`. Cannons hit ships only, and cannonball raycasts exclude characters. "Overboard" means swimming, never dying.
- **No fear.** No ghost or skeleton crews, no drowning, no night storms. Sinking is a cartoon settle with bubbles.
- **No gambling look.** No crates, spins or odds displays, and no paid random items. Voxel chests are found free in the world and come in fixed, visible tiers. The Barrel and Crate models are decor only and never open.
- **No romance and no crude humour** (no "booty" jokes).
- **No free-form text or drawing.** Players never name ships: the NamePlate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
- **No media feed.**

PolicyService descriptors Aiden declares: none.
- There are no paid random items and no paid trading.
- Stolen cargo is always earned in play, never bought with Robux.
- Crew melee against avatars stays out unless Aiden opens it (a questionnaire gate).

## Kit Composition
Base: none. Reused: nothing from the petsim kits.

We reuse only the *pattern* of the StealAPet/StealAGolem steal flow, not their code: hold-prompt grab, visible carry, drop on hit, victim alert, timed shield with cooldown, online only.

Rewritten: that whole pattern, in M4/M5, with escrow by construction:
- Cargo items live only in server memory.
- An item has exactly one holder at a time: a ship rack, a carrier or floating loot.
- Banking is the only write to a profile.

This makes the kits' dupe impossible. In the kits, delivery grants the item to the thief but skips removing it from the victim's save. Here the victim's save never contained the item.

The art source is the in-house voxel kit (`T-Interactive/shared-assets/voxel/`: VoxelBuilder plus model JSONs). It is not a purchased kit.

Hazards to avoid (kit-hazards.md):
- no second `ProcessReceipt` (exactly one, in M6)
- no custom trade or chat channel
- no `Permissions.UsePermissions` or admin flags
- no PROFILE_KEY-style store renames (the store name is versioned once)
- no unauthorized kit audio (M1 ships no audio)
- no laser doors or kill bricks (the kits set `Health = 0`)

## Retention Design
- **First 60 s (bounce).** You spawn on the pier facing north.
  - Your own voxel sloop is about 32 studs ahead, with a bouncing arrow over its mast.
  - A gangplank with rope rails leads aboard, and the wheel has a glowing E prompt.
  - One sail button drops the furled canvas into a full sail, and the ship surges.
  - The tutorial panel uses an icon for each step, so nothing needs reading.
- **Visible progress every 30 s.**
  - M1: the tutorial counter (1/8 to 8/8), buoy lamps turning green, and the speed readout.
  - M3 on: a new hull colour, sail colour, figurehead or cannon, applied the moment you equip it.
  - M4 on: the cargo rack visibly filling, and doubloons ticking up at the bank as each chest lid pops.
- **D1 return reason.**
  - M4 adds a Daily Chart: a new treasure isle row each UTC day.
  - A login streak (up to 7 days) puts a Streak Chest in your hold on the first voyage. It starts unbanked, so it also teaches the bank decision.
  - Your loadout persists from M3.
- **Weekly live-ops slot.** Each event is a config row that rotates weekly, not code.
  - Saturday: "Golden Tide", a row from `Content.TideEvents` with a chest value multiplier and an earnable flag.
  - Tuesday, from M5: "Convoy Day", with AI merchant sloops.

## Core Loop
The full game loop:
1. **Customize in the harbor** (M3). The player feels ownership. The server checks that the option is owned.
2. **Sail out.** The player feels mastery of the notches. The server computes all motion from them.
3. **Find chests** on isles, AI ships and floating loot (M4). The player feels discovery. The server checks prompt distance and that the player carries nothing.
4. **Stow in the hold.** The racks are visible, so greed means exposure. The server checks that it is the player's own ship and that a rack slot is free.
5. **Choose:** bank now at an outpost (safe), or push on and risk a raid or a sinking.
6. **Bank.** One DataStore update, which is the only persistence write.
7. **Spend** on sidegrades and cosmetics, then repeat.

M5 adds a steal branch: ship-vs-ship fights, a splash that makes carriers drop cargo, and grabs from racks. Every softener applies.

The M1 loop is the tutorial: board, take the helm, raise the anchor and set sail, steer through the buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. TutorialService checks every step on the server.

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
    CourseService           (ModuleScript) [M1]  buoy gates, lane exit, CourseComplete
    TutorialService         (ModuleScript) [M1]  8-step tutorial state
    ProjectileService       (ModuleScript) [M2]  server-stepped cannonballs
    CannonService           (ModuleScript) [M2]  cannon seats, AimMotor, Cannon_Command
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking
    AiShipService           (ModuleScript) [M2]  AI sloop on config routes
    PlayerData              (ModuleScript) [M3]  profile load/save, SCHEMA_VERSION, session lock
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship (at spawn and live)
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
  LootModels                (Folder) [M4]  ChestSmall, ChestCaptain, ChestGilded: Model each (PrimaryPart Base; Base union, Lid union, LidMotor)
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
- Purpose: the frozen table of every tunable (see Config). Depends on nothing. Every script reads it.

**Content (ModuleScript) — ReplicatedStorage.Shared.Config.Content [M1]**
- Purpose: frozen row tables. New content is a row.
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`. Later milestones append tables.
- Rows are keyed by a string `Id`. Saved data stores Ids, never indexes.

**ShipMath (ModuleScript) — ReplicatedStorage.Shared.ShipMath [M1]**
- `forward(headingRad): Vector3` returns `(sin h, 0, -cos h)`. Heading 0 is north (-Z); heading 90 is east (+X).
- `bearingDeg(from: Vector3, to: Vector3)` returns `deg(atan2(dx, -dz)) % 360`.
- `relDeg(a, b)` wraps to -180..180.
- `inBox(part: BasePart, point: Vector3): boolean` checks `part.CFrame:PointToObjectSpace(point)` against the half-size. It is only called on functional box Parts (GateTrigger, AboardVolume, BankZone, SafeZone), which are never voxel.
- `turnRate(rudderNotch, speed)`: see ShipController.

**VoxelParts (ModuleScript) — ReplicatedStorage.Shared.VoxelParts [M1]**
- Purpose: one safe way to touch a named part of a voxel model. A named part is either a BasePart (one box, or a union) or a Model (several boxes, or a union that fell back).
- `baseParts(inst: Instance): {BasePart}` returns `{inst}` for a BasePart, otherwise every BasePart descendant.
- `pivotOf(inst: Instance): CFrame` returns:
  - `inst.CFrame` for a BasePart;
  - for a Model: `m.PrimaryPart and m:GetPivot() or (m:GetBoundingBox())`.
  - A Model without a PrimaryPart has a fixed `WorldPivot` that physics never moves. Every named-part Model in the Sloop gets a PrimaryPart (Build Order step 4.3).
- `setTransparency(inst: Instance, value: number)` sets the value on every BasePart from `baseParts`.
- `setColor(inst: Instance, color: Color3)` [M3] sets it on each BasePart. A UnionOperation first gets `UsePartColor = true`.
- `shipOf(inst: Instance): Model?` walks up the ancestors:
  ```lua
  local m = inst:FindFirstAncestorWhichIsA("Model")
  while m and not CollectionService:HasTag(m, "Ship") do
  	m = m:FindFirstAncestorWhichIsA("Model")
  end
  return m
  ```
- `anyAnchored(inst: Instance): boolean` returns true if any BasePart descendant is Anchored.
- Depends on: CollectionService.
- Read by: ShipRegistry, BoardingService, HelmService, CourseService, DeckFollow, ShipVisuals, HudController; later ProjectileService, HullService, LoadoutService, CargoService, StealService.
- **Rule for every script:** never read or write `.Position`, `.CFrame`, `.Transparency`, `.Color` or `.Massless` on a voxel named part directly; go through VoxelParts. Parts you may touch directly:
  - The single-box named parts, which are always BaseParts: HullStripePort, HullStripeStarboard, Keel, MainMast, MainYard, SailFull, SailHalf, SailFurled, MastFlag, HelmPedestal, RudderBlade, AnchorRope, SternLantern, BowLantern, NamePlate.
  - The functional parts: HullRoot, AboardVolume, HelmSeat, LadderPort, LadderStarboard.
  - In the world: `Berth<N>.Bollard`, `Berth<N>.Gangplank`, `BerthSign.Board`, `Buoy.Lamp`, `LampPost.Lamp`, `LighthouseLamp`, `FinishFlag.Flag`, `HarbormasterHut.Counter`, `FigureheadPlinth.Plinth` [M3].

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter [M1]**
- The luau-notes template, keyed by remote name: `allow(player, key): boolean`, `clear(player)`.

**Main (Script) — ServerScriptService.Main [M1]**
- Startup, in order:
  1. Assert that `Balance`, `Content` and `VoxelParts` load.
  2. Register the collision groups `Ships` and `Gangplanks` idempotently (`IsCollisionGroupRegistered`), then `CollisionGroupSetCollidable("Ships","Gangplanks",false)`.
  3. Create `Workspace.Ships` if it is missing.
  4. Set the `ReplicatedStorage` attribute `ServerMode = Balance.World.DefaultServerMode`.
  5. Assert that the three M1 remotes exist.
  6. Call `init()` in this order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
- `PlayerAdded`: `ShipRegistry.spawnFor`, `CourseService.reset`, `TutorialService.start`. Then iterate `Players:GetPlayers()` for anyone already in.
- `PlayerRemoving`: `RateLimiter.clear`, every service's `clear(player)`, then `ShipRegistry.despawn`.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
- Purpose: one ship per player, at a berth.
- `init()` warns if `#CollectionService:GetTagged("Berth") ~= Balance.World.BerthCount`. That count is 4 in M1 and 8 from M5, in every ServerMode, because the map is the same place.
- `spawnFor(player)`:
  1. Take the lowest free `BerthIndex` among the `Berth`-tagged Parts. Each is `Workspace.Map.HarborCove.Berth<N>.Bollard`, and its `Parent` is the Berth Model.
     - In OpenSea mode [M5], also refuse once the player ships in `Workspace.Ships` reach `Server.OpenSeaMaxShips`.
     - If no berth is free, send `Ui_Notify(HarborFull)` and return.
  2. Clone `ServerStorage.ShipTemplates.Sloop` as `Ship_<UserId>`.
  3. Tag it `Ship` and set the attributes from the Tags table.
  4. `ship.NamePlate.SurfaceGui.NameLabel.Text = player.DisplayName`.
  5. On every BasePart in `ship:GetDescendants()`: `CollisionGroup = "Ships"`, `CanTouch = false`.
  6. Hull density:
     - `local hp = PhysicalProperties.new(Balance.Ship.HullDensity, 0.5, 0, 1, 1)`.
     - For each `p` in `VoxelParts.baseParts(ship.HullBody)`: `p.CustomPhysicalProperties = hp; p.Massless = false`.
     - Every other BasePart descendant except `HullRoot`: `Massless = true`.
     - Never set `CustomPhysicalProperties` on `HullBody` itself: it is a Model.
  7. [M3] `LoadoutService.apply(ship, profile.loadout)`. Swapped parts go through `adoptPart`.
  8. `ship:PivotTo(berthModel.ShipPivot.CFrame)`.
  9. `ship.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer`. This comes before parenting, so the ship never streams non-atomically.
  10. Parent the ship to `Workspace.Ships`, then call `ship:AddPersistentPlayer(player)`.
  11. Unanchor every BasePart descendant.
      - If `VoxelParts.anyAnchored(ship)`: warn, destroy the ship, free the berth and return. One Anchored part left in a nested Model would anchor the whole welded assembly and make `SetNetworkOwner` throw.
      - Otherwise call `ship.HullRoot:SetNetworkOwner(nil)`.
  12. `ShipController.attach(ship, 0)`, `BoardingService.bindShip(ship)`, `HelmService.bindShip(ship)`.
- `spawnAi(routeId)` [M2]: the same steps with no owner and no loadout. Step 9 sets `ModelStreamingMode = Atomic` before parenting, and there is no `AddPersistentPlayer`.
- `adoptPart(ship, inst, opts?)` [M2, used by M3/M4]: attaches `inst` (a BasePart or a Model) to a ship.
  1. Collect `motorDriven[m.Part1] = true` for every Motor6D descendant of `inst` (including `inst` itself).
  2. For each BasePart `p` in `VoxelParts.baseParts(inst)`:
     - `CollisionGroup "Ships"`, `Massless true`, `CanTouch false`;
     - `CanCollide/CanQuery false`, unless `opts.collide`;
     - then a WeldConstraint `RootWeld` (Part0 = `ship.HullRoot`, Part1 = `p`), **except when `motorDriven[p]`**. A Motor6D Part1 (the chest `Lid`, the cannon `Barrel`) never gets a RootWeld: it rides its motor, and two rigid joints would fight.
  3. Parent `inst` into the ship.
  4. Set `Anchored` on every BasePart to match `ship.HullRoot.Anchored`.
  5. If the ship is live (HullRoot unanchored), finish with `ShipController.setNetworkOwnerCheck(ship)`.
- Also:
  - `despawn(player)`: destroy the ship and free the berth.
  - `getShip(player)`, `getShipById(id)`, `getOwner(ship)`.
  - `getShipFromPart(part)`: `VoxelParts.shipOf(part)`.
  - `berthPivot(index)`: `Berth<index>.ShipPivot.CFrame`.
- Depends on: Balance, VoxelParts, CollectionService.

**ShipController (ModuleScript) — ServerScriptService.Services.ShipController [M1]**
- Purpose: authoritative motion (risks a, b and d).
- Movement model: one unanchored, server-owned assembly. `HullRoot` has `RootPriority = 127`, and every other BasePart is welded to it by a template WeldConstraint `RootWeld`. `attach()` creates three constraints on `HullRoot.DriveAttachment`:
  - `Drive` (LinearVelocity), horizontal only: `VelocityConstraintMode = Plane`, `RelativeTo = World`, `PrimaryTangentAxis = (1,0,0)`, `SecondaryTangentAxis = (0,0,1)`, `MaxForce = Ship.DriveMaxForce`.
  - `SeaHold` (AlignPosition), vertical only: `Mode = OneAttachment`, `ForceLimitMode = PerAxis`, `MaxAxesForce = (0, Ship.HoldForceY, 0)`, `Position.Y = World.SeaLevelY + Ship.RideHeight`, `Responsiveness = Ship.HoldResponsiveness`.
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
- Per-ship state: `sailNotch 0..(#SailSpeeds-1)`, `rudderNotch -RudderNotchMax..+RudderNotchMax`, `anchorDown` (true at spawn), `anchorBusyUntil`, `speed`, `heading` (radians), `emptySince`.
- Each `Heartbeat(dt)`, per ship:
  1. `target = anchorDown and 0 or Ship.SailSpeeds[sailNotch+1]`. Force `target = 0` if `Ship.StopWhenEmpty` is set and `BoardingService.countAboard(ship) == 0` for longer than `Ship.EmptyGraceSeconds`.
  2. Move `speed` toward `target` at `Ship.Acceleration`. When slowing, use `Ship.Deceleration`, or `Anchor.Deceleration` while anchored.
  3. `turn = rad(Ship.MaxTurnDegPerSec) * rudderNotch/RudderNotchMax * clamp(speed / Ship.SailSpeeds[#SailSpeeds], Ship.MinTurnFactor, 1)`. Set `turn = 0` while anchored. Then `heading += turn*dt`.
  4. Out of bounds (HullRoot outside `World.HarborBounds`): steer toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
  5. `Drive.PlaneVelocity = Vector2.new(sin h * speed, -cos h * speed)`.
  6. `Attitude.CFrame = CFrame.Angles(0, -h, 0) * CFrame.Angles(pitch, 0, roll)`, where:
     - `roll = rad(RollAmplitudeDeg)*sin(2πt/RockPeriodSeconds) - rad(BankPerTurnDeg)*turn/maxTurn`
     - `pitch = rad(PitchAmplitudeDeg)*cos(2πt/RockPeriodSeconds)`
  7. Publish `Speed` and `HeadingDeg` at `Ship.AttributeHz`.
- Buoyancy decision: the ocean is Terrain water (players swim), and the design does not rely on Terrain buoyancy.
  - `SeaHold`'s Y limit (5e6) is about 5x the assembly weight. Only HullBody has mass: about 10,370 stud³ at density 0.5, so about 5,190 mass. Every other part is Massless.
  - The submerged half of HullBody nearly floats the ship on its own.
  - No part of the ship has an interior below the waterline, because Terrain water cannot be kept out of a moving hull. That is why the M4 hold is an open deck rack.
  - No gameplay waves. `WaterWaveSize 0.1` is visual only.
- `applyCommand(ship, index)`:
  - `SailUp`/`SailDown`: ±1 notch, clamped.
  - `RudderLeft`/`RudderRight`: ±1, clamped.
  - `RudderCenter`: 0.
  - `AnchorToggle`: dropping is instant. Raising sets `anchorBusyUntil = now + Anchor.RaiseSeconds`, then `anchorDown = false`.
  - It writes `SailNotch`, `RudderNotch` and `AnchorDown`.
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`, which also turns auto-ownership off. HelmService calls it after every `Sit`, because a seated occupant normally takes ownership.
- Depends on: Balance, ShipMath, BoardingService.
- Pre-designed fallback: `Ship.MotionMode = "Kinematic"`. The hull is anchored and the server `PivotTo`s it every Heartbeat from the same state, and DeckFollow switches to `"Delta"`. It is a contained TYPE C swap of ShipController and DeckFollow only, not built in M1. Its cost is visible stepping at the replication rate.

**BoardingService (ModuleScript) — ServerScriptService.Services.BoardingService [M1]**
- `isAboard(player, ship)` is true when either `VoxelParts.shipOf(humanoid.SeatPart) == ship`, or `ShipMath.inBox(ship.AboardVolume, root.Position)`.
- At `Boarding.AboardCheckHz` it writes these player attributes:
  - `AboardShipId`: the ShipId, or "".
  - `InWater`: root Y below `World.SeaLevelY + Tutorial.OverboardY` while not aboard.
  - `InWaterSeconds`.
- `countAboard(ship)`: the owner in M1, the crew from M5.
- `boardTo(player, ship)`: `character:PivotTo(ship.HullRoot.BoardPoint.WorldCFrame)`, with BoardPoint at local (0,8.5,5).
- Server triggers:
  - Each `Berth`-tagged Part's `BoardPrompt.Triggered` calls `boardTo` when the berth's ship belongs to this player and its HullRoot is within `Boarding.MooredMaxDistance` of that berth's `ShipPivot`.
  - `LadderPort`/`LadderStarboard` `ClimbPrompt.Triggered` calls `boardTo` when the owner is this player (M1; M5 opens this to anyone at sea) and the root Y is below `HullRoot.Position.Y + 5`.
- `Ship_ReturnRequest` handler: see Data Flow.
- Depends on: ShipRegistry, ShipMath, VoxelParts, RateLimiter.

**HelmService (ModuleScript) — ServerScriptService.Services.HelmService [M1]**
- `HelmPedestal.HelmPrompt.Triggered` checks:
  1. the player owns the ship (crew from M5);
  2. `HelmSeat.Occupant == nil`;
  3. the Humanoid is alive and has no `SeatPart`;
  4. the player carries no cargo [M4].
- If all pass:
  - `HelmSeat:Sit(humanoid)`. HelmSeat has `CanTouch = false`, so touching it never seats anyone.
  - Set the ship's `Helmsman = UserId` and the player's `AtHelm = true`.
  - Call `ShipController.setNetworkOwnerCheck`.
- `HelmSeat:GetPropertyChangedSignal("Occupant")` clears both attributes. Space, the mobile jump button and `LeaveHelm` all end up here.
- `Helm_Command` handler: see Data Flow. `LeaveHelm` destroys `HelmSeat.SeatWeld`.
- Sail and rudder notches persist after leaving the helm, so the ship keeps sailing while you walk the deck.

**CourseService (ModuleScript) — ServerScriptService.Services.CourseService [M1]**
- `init()` collects the `CourseGate`-tagged GateTrigger Parts sorted by `GateIndex`, and warns if the count differs from `#Content.CourseGates`.
- At `Course.CheckHz`, for each ship, with `next = owner.CourseGate + 1`:
  - If `ShipMath.inBox(gate[next], HullRoot.Position)` and `BoardingService.isAboard(owner, ship)`:
    - set `CourseGate = next` and send `Ui_Notify(GatePassed, next)`;
    - if that gate is `IsFinish`, set `CourseComplete = true` and `CourseTimeSeconds`.
  - Write the ship attributes `NextGateIndex`, `NextGateBearingDeg` and `NextGateRelDeg` (relative to `HeadingDeg`).
    - The bearing target is gate[next]'s position.
    - Lane exit: while `owner.CourseGate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, the target is instead `Vector3.new(ShipRegistry.berthPivot(ship.BerthIndex).X, 0, Course.LaneExitZ)`. That points straight up the berth lane to the cove mouth, so the HUD arrow and the steering rule never point a berthed ship into the pier, which is 1 stud off its hull.
- `courseStart` is set the first time `AnchorDown` turns false.
- `reset(player)`.
- The course credits a player only when the hull is in the trigger AND that player is aboard. This is the M1 proof.

**TutorialService (ModuleScript) — ServerScriptService.Services.TutorialService [M1]**
- Runs the 8 steps of `Content.TutorialSteps`, polled at `Tutorial.CheckHz`. Writes `TutorialStep` (1..9) and `TutorialComplete`.
- Checks, by step:
  1. `Board`: `isAboard`.
  2. `TakeHelm`: `AtHelm`.
  3. `SetSail`: `not AnchorDown and SailNotch >= 1`.
  4. `Gate1`: `CourseGate >= 1`.
  5. `WalkUnderWay`: the player is not at the helm, is aboard, `Speed >= Tutorial.WalkMinSpeed`, and the summed horizontal change of `HullRoot.CFrame:PointToObjectSpace(root.Position)` reaches `Tutorial.WalkDistanceStuds`. The sum resets whenever the player is not aboard.
  6. `DropAnchor`: `AnchorDown and Speed < Tutorial.AnchoredMaxSpeed`.
  7. `Overboard`: `wasOverboard` is set while `InWater`, and the step completes when the player is aboard again.
  8. `Finish`: `CourseComplete`.
- Sends `Ui_Notify(StepDone)` on each step.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
- Wires the UI Brief.
- HelmPanel is visible while `AtHelm`. At the helm it binds `ContextActionService` (High priority, sinks input): W=SailUp, S=SailDown, A=RudderLeft, D=RudderRight, C=RudderCenter, R=AnchorToggle. It unbinds when the player leaves.
- Each button fires `Helm_Command:FireServer(index)`.
- `ActionButton` follows `ProximityPromptService.PromptShown/PromptHidden` (the nearest shown prompt) and shows `prompt.ActionText`. `Activated` calls `prompt:InputHoldBegin()`, then `InputHoldEnd()` after `HoldDuration + Ui.ActionHoldPad`.
- `ReturnButton` is visible when `InWaterSeconds >= Boarding.ReturnInWaterSeconds`, or when the player is not aboard and is farther than `Boarding.ReturnMinDistance` from their ship. It fires `Ship_ReturnRequest`.
- Owned-prompt filter (client only, `prompt.Enabled = false`):
  - a ship prompt is disabled when `VoxelParts.shipOf(prompt.Parent)` is not your ship;
  - a berth prompt is disabled when its Part's `BerthIndex` differs from your ship's `BerthIndex`.
- Also: the tutorial panel, the compass, `Ui_Notify` toasts (index range-checked), and the `OwnShipMarker` BillboardGui adorned to your ship's `MastFlag` (a single Part).

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
- The engine's moving-platform support carries walking characters. `IdleLock` stops the slow slide while standing still, which is the failure players notice most.
- Runs on `RunService.PreSimulation` when `Deck.FollowMode == "IdleLock"`, the Humanoid is alive, `SeatPart == nil` and `FloorMaterial ~= Air`:
  1. Raycast down `Deck.GroundRayLength`. The `RaycastParams` exclude the character and set `RespectCanCollide = true`, so sails, anchors and non-colliding decor never count.
  2. `ship = VoxelParts.shipOf(result.Instance)`. The hit is usually a Part nested in `HullBody`, `Quarterdeck` or `QuarterdeckRamp`, which carry no tag. If there is a ship, `deck = ship.HullRoot`.
  3. Store and compare the lock by ship, never by hit part:
     - Idle (`MoveDirection.Magnitude < Deck.IdleMoveThreshold`) with a lock on this ship: `expected = deck.CFrame * stored`. If the drift is above `DriftToleranceStuds` and below `MaxSnapStuds`, set `root.CFrame = expected` and `root.AssemblyLinearVelocity = deck.AssemblyLinearVelocity`.
     - Idle with no lock on this ship: store `deck.CFrame:ToObjectSpace(root.CFrame)`.
     - Moving: clear the lock.
- `"Engine"` turns the assist off.

**ShipVisuals (LocalScript) — StarterPlayer.StarterPlayerScripts.ShipVisuals [M1]**
- Streaming-safe: it uses `CollectionService` added/removed signals for `Ship` and `Buoy`, and calls `WaitForChild` for every named child before first use.
- **Sails:** `SailNotch` 0/1/2 shows only `SailFurled`/`SailHalf`/`SailFull`, via `VoxelParts.setTransparency`. These are single Parts, Massless and non-colliding.
- **Anchor:** while `AnchorDown` is true, show `AnchorDropped` and `AnchorRope` and hide `AnchorRaised`; otherwise the reverse. Use `VoxelParts.setTransparency`, because the anchors are unions, or Models if a union fell back.
- **Wake:** `ship.HullRoot.WakeAttachment.Wake.Rate = Speed * Ui.WakePerStud`.
- **Buoys:**
  - `WaitForChild("Float")` and `WaitForChild("Lamp")`, then store `base = buoy:GetPivot()`. The buoys are anchored, so WorldPivot is valid.
  - Each RenderStepped: `buoy:PivotTo(base * CFrame.new(0, Ui.BuoyBobStuds * sin(2πt/Ui.BuoyBobPeriodSeconds + phase), 0))`.
  - `buoy.Lamp.Color` follows the local player's `CourseGate`: the next gate is amber #FFB43B, passed gates are green #38D16A, and all others are white #F5F5F5.
- **Lighthouse:** on the client, rotate `Workspace.Map.HarborCove.Lighthouse.LighthouseLamp.BeamAttachment` about Y at `Ui.LighthouseSpinDegPerSec`. The SpotLight is its child, and the lamp cube stays still.
- **Finish:** when the local player's `CourseComplete` turns true, call `Emit(Ui.FinishBurstCount)` on `BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment.Burst` and on the same path under `FlagRight`.

**Later scripts (specified for TYPE C; not built in M1)**

M2, fight:
- **ProjectileService**:
  - Balls are clones of `ServerStorage.ProjectileParts.Cannonball`, a single Block Part from `Cannonball.json`: Anchored, CanCollide/CanQuery/CanTouch false, moved by the server.
  - Each step raycasts `pos + vel*dt` with gravity. `RaycastParams`: `FilterType = Exclude`, `FilterDescendantsInstances = { firingShip, every character }`, `RespectCanCollide = true`, so balls pass through sails and non-colliding decor.
  - Caps: `Cannon.MaxBallsInFlight`, `Cannon.BallMaxLifeSeconds`.
  - A hit resolves `ShipRegistry.getShipFromPart(result.Instance)`:
    - if it returns a ship, call `HullService.hit(ship, result.Position)`;
    - if it returns nil, it is a world hit (rock, pier, EdgeWalls, hut colliders): the ball ends and deals no damage.
- **CannonService**:
  - Each cannon Model (`CannonPort1/2`, `CannonStarboard1/2`) holds:
    - `Carriage` (union, RootWeld);
    - `Barrel` (union, no RootWeld, holding a `Muzzle` Attachment at the barrel mouth);
    - `AimMotor` (Motor6D, Part0 Carriage, Part1 Barrel, at the trunnion);
    - `CannonSeat` (Seat, Transparency 1, CanTouch false, Massless, SmoothPlastic);
    - `CannonPrompt` (ActionText "Man cannon"), parented to **`CannonSeat`**, which is a Part in every build.
  - Carriage and Barrel must be real unions: a fallback is rebuilt, never shipped.
  - `Cannon_Command` (Aim ±, Load, Fire):
    - yaw and pitch are clamped from Balance and applied through `AimMotor.C0`;
    - reload comes from the `CannonTypes` row;
    - the server computes the muzzle velocity, and balls leave from `Barrel.Muzzle.WorldCFrame`.
- **HullService**:
  - `HullHealth` starts at `Hull.MaxHealth`.
  - Every `Hull.HoleThresholdDamage` of damage opens a hole at the free `HoleSlot` nearest to `HullRoot.CFrame:PointToObjectSpace(hitPosition)`. The 6 HoleSlots are Attachments on HullRoot.
  - The hole is a `HolePatch` Part clone (SmoothPlastic, with a `RepairPrompt`), attached with `ShipRegistry.adoptPart`.
  - `WaterLevel` rises by `Hull.WaterPerHolePerSecond` per hole and lowers `SeaHold` by `WaterLevel * Hull.SinkDepthAtFull`.
  - `BailPrompt` on the `BailHatch` Part lowers it by `Hull.BailAmount`.
  - At `WaterLevel >= 1` the ship enters the `Sinking` state:
    - the target Y slides down over `Sink.Seconds`, with a `Bubbles` ParticleEmitter on HullRoot;
    - occupants are unseated to swim;
    - M4 cargo becomes floating loot;
    - the ship respawns at its berth after `Sink.RespawnSeconds`.
  - No damage inside `SafeZone` boxes [M5].
- **AiShipService**:
  - Runs one `AiShip`-tagged Sloop from the same template, spawned with `ShipRegistry.spawnAi`. ShipController drives it through server intents along the `Content.AiRoutes` waypoints (`Ai.ThinkHz`).
  - It fires when the player's ship is within `Ai.FireRange` and inside the arc.
  - When it sinks, the player attribute `ShipsSunk` goes up by 1.

M3, customize:
- **PlayerData**: see Player Data. The store is resolved lazily inside a `pcall`, with an in-memory Studio fallback, an `UpdateAsync` session lock and `BindToClose`.
- **LoadoutService** `apply(ship, loadout)` has two callers: spawnFor step 7 (ship still anchored) and ShipwrightService after an equip (live ship, applied at once, no respawn).
  - `HullStripePort`/`HullStripeStarboard` `.Color` from `HullPaints` (single Parts).
  - `SailFull`/`SailHalf`/`SailFurled` `.Color` from `SailPatterns` (single Parts).
  - Figurehead swap:
    1. `ship.Figurehead:Destroy()`.
    2. `local m = ShipParts.Figureheads[id]:Clone(); m:PivotTo(ship.HullRoot.CFrame)`. The Model's WorldPivot is the Sloop frame, and PivotTo and the weld land in the same server frame.
    3. `ShipRegistry.adoptPart(ship, m.Figurehead)`, which re-asserts network ownership on a live ship.
    4. Destroy `m`.
  - `MastFlag.Color` comes from `Flags`. Any existing `ship.Emblem` is destroyed. A flag row with an `EmblemId` clones `ShipParts.FlagEmblems[emblemId]` the same way and adopts its `Emblem` union.
  - `CannonType` attribute on each cannon.
  - Every content row is a Color3 or a model Id only. No Decal or Texture is ever used.
- **ShipwrightService**: the `Shipwright_Equip`/`Buy` handlers.
  - It binds every ProximityPrompt named `ShipwrightPrompt` under `Workspace.Map`: `HarbormasterHut.Counter.ShipwrightPrompt` and `FigureheadDisplay.FigureheadPlinth.Plinth.ShipwrightPrompt`.
  - Triggering one sets the player attribute `ShipwrightOpen` and remembers that prompt's parent Part. The attribute clears when the player moves beyond `Shipwright.MaxDistance` of that Part.

M4, treasure:
- **CargoService**:
  - It holds `_carried[player]`, `_shipCargo[ship]` (a list of CargoItem) and `_floating`. A CargoItem is `{ uid, typeId, value, originUserId, stolen }`, with exactly one holder.
  - A chest visual is a clone of `ServerStorage.LootModels.<Type>`: a `Base` union, a `Lid` union and a `LidMotor`. See LootModels [M4] for the hinge.
  - `PickupPrompt` on `Base` (hold `Cargo.PickupHoldSeconds`) starts a carry:
    - `Base` is welded to `RightHand`, and `Lid` rides `LidMotor`;
    - both are Massless and CanCollide/CanQuery/CanTouch false, with a PointLight glow on `Base`;
    - walk speed is multiplied by `Cargo.CarrySpeedFactor`;
    - helm and ladder prompts are refused while carrying.
  - `HoldHatch.StowPrompt` pivots the chest onto the next free `RackBase.Slot<n>` Attachment and attaches it with `ShipRegistry.adoptPart(ship, chest)`. Only `Base` gets a RootWeld; `Lid`, as the Motor6D Part1, stays on `LidMotor`. The rack is capped at `Cargo.MaxSlots`.
  - `Cargo_Drop`, a splash hit or a sinking turns the item into floating loot:
    - an anchored `Base` at sea level, gently bobbing (server `PivotTo`);
    - a PointLight and a BillboardGui beacon on `Lid`;
    - its own PickupPrompt;
    - removed after `Cargo.FloatingLootLifetimeSeconds`.
  - When the owner leaves, the ship's cargo becomes floating loot.
- **TreasureSpawner**: fills the `ChestSpawn` points from the weighted `TreasureTypes` rows (free finds, `Treasure.MaxActive`).
- **BankService**:
  - `HoldHatch.BankPrompt` works only if HullRoot is inside a `BankZone`, the ship is anchored, and the player is the owner or crew.
  - One `PlayerData.update` adds the doubloons and stats. Only after it returns ok does each chest play the lid beat:
    - `local closed = LidMotor.C0`;
    - a TweenService tween of `LidMotor.C0` to `closed * CFrame.Angles(0, 0, math.rad(Bank.LidOpenDeg))` over `Bank.LidBeatSeconds`, which rotates about the joint Z axis (the hinge edge);
    - then the chest is destroyed.
  - The payout per item is `value * tide multiplier * (stolen and lowTarget and Steal.LowTargetPayoutFactor or 1)`.
  - This is the only doubloon writer. M6 shop spends also go through `PlayerData.update`.

M5, open sea:
- **MatchmakingService**:
  - A reserved server (`PrivateServerId ~= ""` and `PrivateServerOwnerId == 0`) is `Harbor`. A public server is `OpenSea`. Studio uses `Dev.StudioServerMode`.
  - Public server + player not graduated → custom loading screen, then `ReserveServer` + `TeleportAsync` into a solo harbor.
  - `Voyage_Request(1)` → public servers with the crew. `Voyage_Request(2)` → a reserved harbor.
  - Save and release the lock before every teleport.
- **CrewService**: crews up to `Crew.MaxSize`. The captain owns the ship, crew members do not spawn ships, and bank payouts are split evenly.
- **StealService**: the Steal rules below. `StealPrompt` sits on the victim ship's `RackBase` (a single Part). CrewSplash is part of StealService: a carrier hit by a splash drops their cargo.

M6:
- **ShopService**: doubloon purchases of `ShopItems` rows.
- **ReceiptService**: the single `MarketplaceService.ProcessReceipt`, with the ledger in `profile.receipts`. Grants cosmetics only.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Helm_Command [M1] | RemoteEvent | client -> server | `commandIndex: number` (into `Content.HelmCommands`, 1-7) | 1) `RateLimiter.allow(player,"Helm_Command")` 2) `typeof == "number"`, integer, not NaN 3) `1..#Content.HelmCommands` 4) Humanoid alive; `ship = ShipRegistry.getShipFromPart(humanoid.SeatPart)` (VoxelParts.shipOf) exists 5) state: `HelmSeat.Occupant == humanoid` and ship `Helmsman == player.UserId`; SailUp only below the max notch, SailDown only above 0, rudder within ±RudderNotchMax, AnchorToggle ignored while `anchorBusyUntil > now`; not `Sinking` [M2]. Silent on failure | `ShipController.applyCommand` or `LeaveHelm` (destroy SeatWeld) |
| Ship_ReturnRequest [M1] | RemoteEvent | client -> server | none (extra arguments ignored) | 1) rate limit 2) per-player `Boarding.ReturnCooldownSeconds` 3) own ship exists; character and root alive 4) not aboard own ship AND (`InWaterSeconds >= ReturnInWaterSeconds` OR distance to HullRoot `> ReturnMinDistance`); not `Sinking` [M2]; not carrying [M4] | `BoardingService.boardTo(player, ship)` |
| Ui_Notify [M1] | RemoteEvent | server -> client | server sends `messageIndex: number, arg: number?` | no OnServerEvent handler exists; the client range-checks the index | toast |
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex` (into `Content.CannonCommands`) | rate limit; integer in range; seated in a `CannonSeat` of a ship they own or crew; Load only when unloaded; Fire only when loaded and reload elapsed; aim clamped to `Cannon.YawLimitDeg`, `PitchMinDeg..PitchMaxDeg`; not in a SafeZone [M5]; not a Protected shooter against players [M5] (see Steal rules) | ProjectileService.spawn(`Barrel.Muzzle.WorldCFrame`, row speed) |
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex, optionIndex` | rate limit; both integers; slot `1..#LoadoutSlots`; option in range; option Id owned; `ShipwrightOpen == true`; ServerMode Harbor or inside a SafeZone | profile.loadout update (PlayerData.update); then, if the player's ship exists, `LoadoutService.apply(ship, loadout)` on the live ship at once |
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

Every Triggered handler has the same shape: rate limit, then ownership or crew, then state. Every prompt has `RequiresLineOfSight = false`, because voxel trim surrounds most prompt holders.

Robux purchases (M6): the client calls only `PromptProductPurchase`. Grants happen in ReceiptService's `ProcessReceipt`, and nothing runs on `PromptPurchaseFinished`.

Server -> client pushes:
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising.
- Everything else replicates as attributes:
  - the ship attributes;
  - the player attributes `AboardShipId`, `InWater`, `InWaterSeconds`, `AtHelm`, `TutorialStep`, `TutorialComplete`, `CourseGate`, `CourseComplete`, `CourseTimeSeconds`;
  - later: `Doubloons` [M4], `ShipsSunk` [M2], `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].

**Steal rules [M5]** (StealService, all server-side):
- **Where:** OpenSea mode only.
  - The target's HullRoot and the thief are both outside every `SafeZone`.
  - The target is not Protected and is past `ShieldUntil`.
  - The thief is not in the victim's crew.
- **Protection:** a player's first `NewPlayer.ProtectedVoyages` open-sea voyages are Protected (`stats.protectedVoyagesLeft`). No one can grab from or damage a Protected ship.
  - Grabbing cargo ends protection at once.
  - So does a Protected player's cannonball hitting a player ship. That hit does no damage (Cannon_Command's "not a Protected shooter against players").
- **Grab:** a `StealPrompt` hold on the victim's `RackBase` (`Steal.GrabHoldSeconds`) moves the top CargoItem from the victim's `_shipCargo` to `_carried[thief]` (the same object, still one holder).
  - The victim's crew gets `Ui_Notify(Raided)`.
  - For them, the thief's ship becomes `RevengeTargetShipId` for `Steal.RevengeMarkerSeconds`.
- **Drop:** a splash or a cannon hit on the carrier's ship makes the item float.
- **Stow by a different crew:** the item is marked `stolen`.
  - If the origin owner is still in the server, they get a salvage bank write of `floor(value * Steal.SalvageShare)`. It is additive and goes to their own profile.
  - Their shield starts: `ShieldUntil = now + Steal.ShieldSeconds`.
- **Low-renown victim:** if the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's, the payout is multiplied by `Steal.LowTargetPayoutFactor`.
- **Never stealable:** ships, slots, cosmetics, Robux items, doubloons and progression. None of them are cargo.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default [M1] | number | 0.2 | RateLimiter | fallback gap |
| RemoteCooldowns.Helm_Command [M1] | number | 0.15 | RateLimiter | about 6 presses a second |
| RemoteCooldowns.Ship_ReturnRequest [M1] | number | 1.0 | RateLimiter | spam guard (real cooldown below) |
| World.SeaLevelY [M1] | number | 0 | ShipController, BoardingService, TutorialService | Terrain water surface |
| World.DefaultServerMode [M1] | string | "Harbor" | Main | M1 is always the harbor |
| World.BerthCount [M1] | number | 4 | ShipRegistry | Berth-tagged Parts expected in the map; M5 sets 8 (Pier2 Berth5-6, Pier3 Berth7-8) |
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360} | ShipController | solo sailing area, inside the water fill and edge walls |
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
| Course.LaneExitZ [M1] | number | 60 | CourseService | before Gate1, NextGate* aims straight up the berth lane to the cove mouth; the pier is 1 stud off a berthed hull |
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
| Hull.WaterPerHolePerSecond / BailAmount / SinkDepthAtFull / RepairHealth [M2] | number | 0.01 / 0.08 / 6 / 15 | HullService | about 17 s to sink with 6 holes; bailing buys time |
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
| Bank.LidOpenDeg / LidBeatSeconds [M4] | number | 100 / 0.6 | BankService | lid pop after the write lands; negate LidOpenDeg if the Studio check shows the lid swinging into the base |
| Streak.MaxDays [M4] | number | 7 | BankService/PlayerData | D1 return |
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds / RevengeMarkerSeconds [M5] | number | 2 / 0.25 / 300 / 180 | StealService | rage budget softeners |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little |
| Splash.Range / ConeDeg / CooldownSeconds / KnockbackSpeed [M5] | number | 10 / 60 / 4 / 20 | StealService | non-damaging "hit" |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService | first 3 open-sea voyages are safe; attacking or stealing ends protection |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingService | tutorial plus one solo bank |
| Server.OpenSeaMaxShips [M5] | number | 8 | ShipRegistry | 8 berths (Berth1-8 on Pier1-3); 8 x 176 plus 2 AI ships fit the 2800 budget with the floor unions (6 if the Game Master overrules them) |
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
- `CourseGates` [M1], rows `{Index, Name, IsFinish}`: 1 Gate1, 2 Gate2, 3 Gate3, 4 FinishGate (IsFinish true). Positions live in the world, never in config.
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
- `CannonCommands` [M2]: AimLeft, AimRight, AimUp, AimDown, Load, Fire.
- `AiRoutes` [M2]: `{Id="Sparring", Waypoints={(-300,0,-200),(-300,0,-500),(-150,0,-650),(-150,0,-300)}}`.
- `CannonTypes` [M3]: sidegrades whose DPS is within ±15% at each one's preferred range.
  - Standard: damage 20, reload 4, speed 160
  - Long: damage 16, reload 5, speed 230 (range)
  - Swivel: damage 8, reload 1.6, speed 140 (short)
- `LoadoutSlots` [M3]: HullPaint, SailPattern, Figurehead, Flag, CannonType.
- `HullPaints` [M3], rows `{Id, Color, PriceDoubloons}`: HarborBlue #2E6FB5 (free), CoralRed #D9534F, KelpGreen #3E8E5E, SunGold #E0A526. Color3 only. Prices are 0 in M3 and set in M4.
- `SailPatterns` [M3], rows `{Id, Color, PriceDoubloons}`: Canvas #F2EBDD (free), Sky #BFE3F5, Sunset #F6B38A. A solid Color3 on the sail Parts, with no Decal or Texture.
- `Figureheads` [M3], rows `{Id, PriceDoubloons}`: Gull (free), Dolphin, Turtle. The model is `ServerStorage.ShipParts.Figureheads.<Id>`.
- `Flags` [M3], rows `{Id, Color, EmblemId?, PriceDoubloons}`: Crew #2E6FB5 (free, no emblem), Star (#2E6FB5, emblem Star), Wave (#3E8E5E, emblem Wave). Emblems are voxel unions, never decals.
- `TreasureTypes` [M4]: Small (value 50, weight 70), Captain (150, 25), Gilded (400, 5). The visuals are `LootModels.ChestSmall/ChestCaptain/ChestGilded`.
- `RenownTiers` [M4]: thresholds on `stats.valueBanked` of 0, 500, 2000, 6000, 15000.
- `DailyCharts` [M4]: rows `{DayMod, IsleId, BonusTypeId}`.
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
  - `receipts: {[string]: number} = {}` (the M6 ledger)
  - `_lock: {jobId: string, at: number}?`

  Every field through M6 exists in v1, so later milestones need no migration.
- **Hard rule:**
  - Unbanked cargo, carried items and floating loot never appear in any profile.
  - Only BankService, ShipwrightService, ShopService and ReceiptService write to profiles.
  - Every write adds to, or spends from, the profile of the writer's own session. A salvage credit is an additive write to the victim's own profile, made by the server that holds their session.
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

All prices are R$ TBD (pricing gate).
- There are no paid random items, no paid currency and no gameplay advantage for sale.
- Robux items are cosmetic and can never be stolen.
- Product ids must be real before M6 is built, because content-lint C1 blocks id 0.

## World Layout
**Ground planes.**
- Sea surface: Y 0 (`World.SeaLevelY`).
- Pier and beach tops: Y 4.
- Ship: main deck Y 5, quarterdeck Y 8.
- Cove arms: rock top Y 16, grass top Y 20.
- Seabed top: Y -48.

**Streaming:** on (`StreamingEnabled = true`, `StreamingMinRadius 256`, `StreamingTargetRadius 1024`).
- Player ships are `PersistentPerPlayer` for their owner. Other ships are `Atomic`.
- `Workspace.Map.Shore` (a Model) and `HarborCove.Lighthouse` are `Persistent`: 34 parts.
- Every Buoy Model and FinishFlag Model is `Atomic`.
- Clients use only CollectionService signals and `WaitForChild`.

**Lighting (global, M1):**
- `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, `EnvironmentDiffuseScale 1`, `EnvironmentSpecularScale 0.6`, `GlobalShadows true`.
- Atmosphere: `Density 0.28`, `Offset 0.15`, `Color #C9E3F2`, `Decay #7FA6C0`, `Glare 0.2`, `Haze 1.2`.
- Terrain water: `WaterColor #1C7C8C`, `WaterTransparency 0.4`, `WaterReflectance 0.35`, `WaterWaveSize 0.1`, `WaterWaveSpeed 6`.
- Palette: `T-Interactive/shared-assets/voxel/src/hold-fast/palette.mjs`. Base colours:
  - deck planks #A8743F (light #BB8651, dark #95622D); hull #6B3F22; rails #5A3A22;
  - sails #F2EBDD; stripe #2E6FB5;
  - buoy red #E8483B; buoy white #F5F5F5; lamps #FFD27A (Neon);
  - hut walls #C99A62; roof #4F6D8A; iron #3A3F45;
  - sand #E8D39A; rock #7D7F7A; grass #6FA84F; gold #E0A526.

**Terrain policy [M1].** Roblox Terrain is smooth, so the only Terrain is Water.
- `Workspace.Terrain:FillBlock(CFrame.new(0,-24,-250), Vector3.new(1200,48,1300), Enum.Material.Water)` covers x -600..600, z -900..400, y -48..0. All bounds are multiples of 4, which matches Terrain's grid.
- Everything solid (seabed, beach, shore steps, cove arms) is a grid-aligned Part on the 1-stud grid with integer extents, SmoothPlastic, in palette colours. The coarse boxes step like voxels.
- An opaque Part hides the water inside its volume.

**Voxel build rules (world-builder):**
- **Kit and builder.** Models are installed as `ServerStorage.VoxelKit` (step 0) and built with `VoxelBuilder.build(model, { parent, pivot, mode, variant })` through `execute_luau` in Edit.
  - Union mode needs `parent` inside Workspace. It fuses each multi-box named part into one UnionOperation with `CollisionFidelity.Box`.
  - A named part with a single box always stays a single Part.
- **CanTouch off.** After each build, set `CanTouch = false` on every Part and union under `Workspace.Map`, except the SpawnLocation. No M1-M6 system uses Touched: every zone check polls `inBox`, and seats are CanTouch false.
- **Union props.** A union inherits CanCollide, CanQuery and Massless from its first box. After the union exists, set explicitly each prop the tables below name.
- **Material.** Every functional Part, Seat and TrussPart the world-builder adds gets `Material = Enum.Material.SmoothPlastic`: HullRoot, AboardVolume, HelmSeat, the ladders, ShipPivot, GateTrigger, the hut colliders, EdgeWalls, the SpawnLocation, ChestSpawn [M4], CannonSeat [M2] and HolePatch [M2]. Seats and TrussParts do not inherit VoxelBuilder's default.
- **Fallbacks.** Report every union that falls back to parts, with its part count.
- **Selective-union snippet.** Used on the Sloop and as the fallback path for any union, on a model built in parts mode:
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
  		group.PrimaryPart = group:FindFirstChildWhichIsA("BasePart")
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
- **Flatten.** Used for Bollard and Gangplank, whose root Model and core Part share a name:
  1. Rename the built root to `_Flatten`.
  2. Reparent its children to `Berth<N>`.
  3. Destroy `_Flatten`.
  4. Verify that exactly one child of `Berth<N>` is named `Bollard` and that it `IsA("BasePart")`. Do the same for `Gangplank`.
- **Exceptions to pure voxel, all named:**
  - TrussPart ladders (engine climbing).
  - Invisible Seats and functional boxes: HullRoot, AboardVolume, ShipPivot, GateTrigger, hut colliders, EdgeWalls, ChestSpawn, BankZone/SafeZone.
  - The SpawnLocation box, and Terrain water.
  - SurfaceGui text: NamePlate, BerthSign, hut Sign.
  - BillboardGui markers: OwnShipMarker (the arrow over your mast), the floating-loot beacon [M4], the revenge marker [M5].
  - ParticleEmitters: Wake, Burst, Bubbles [M2].
  - Lights: PointLight (lamps, SternLantern, the glow on carried and floating chests [M4]) and SpotLight (lighthouse).
  - Runtime rotation of whole voxel sub-parts: the lighthouse `BeamAttachment` (client), the cannon `Barrel` via `AimMotor` [M2], and the chest `Lid` via a `LidMotor` C0 tween [M4].
  - Nothing else: no Beam, Decal, Texture, MeshPart, WedgePart, CornerWedgePart, or cylinder or ball Part.
- **Palette cap.** At most 12 keys per model. The Sloop uses all 12 (P p q H h R S B W M Y L). Re-authors reuse existing keys; for example, the M2 Rails gun ports use R and q.

**Voxel asset map [M1]** (pivots in world studs; model origins follow the asset table: props at the centre of the base, world pieces as noted):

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

**Voxel assets to author.** Each asset needs a generator in `src/hold-fast/<Name>.mjs` (voxlib), a JSON in `models/hold-fast/`, and a reviewed render. Until an M1 asset exists, the world-builder builds the box spec given here, in the same mode; the box spec is the contract.

- **M1 (Build Order step 0):**
  - **PierSection re-author** (1-stud grid):
    - Split `Pilings` into `PilingPort` (x -12..-10) and `PilingStarboard` (x 10..12), each z -1..1, y -6..3, keeping the same 3 bands.
    - Each unions to an exact 2x9x2 box.
  - **Gangplank.json** (1-stud grid; bounds x -3..3, y 0..3, z -5..5; origin = centre of the plank bottom):
    - `Gangplank`: one box, key P, x -3..3, y 0..1, z -4..4. Pivoted at Y 4, its top is Y 5.0.
    - `GangplankTrim`, keys R (posts) and q (rails):
      - 4 posts, each x ±(2..3), y 0..2, z ±(4..5);
      - 2 rope rails, each x -3..3, y 2..3, z ±(4..5).
    - Box spec: the same 7 boxes.
  - **BerthSign.json** (0.5-stud prop; origin = centre of base):
    - `Board`: one box, key B, x -0.5..0.5, y 2..5, z -2..2.
    - `Post`: one box, key R, x -0.5..0.5, y 0..2, z -0.5..0.5.
  - **Boulder.json** (1-stud grid; bounds x -3..3, y 0..4, z -3..3; keys K/k; one named part `Boulder`).
    - Box spec: 6x3x6 at y 0..3 plus 4x1x4 at y 3..4, unioned.
    - The Box collision adds an invisible 1-stud rim at y 3..4. This is accepted: the boulders are decor beside the walk paths.
  - **FinishFlag.json** (1-stud grid; origin = pole centre at the waterline):
    - `Pole`: key R, x -0.5..0.5, y -2..14, z -0.5..0.5.
    - `Flag`: key B, x 0.5..4.5, y 10..13, z -0.5..0.5.
    - `Cap`: key Y, x -0.5..0.5, y 14..15, z -0.5..0.5.
    - Box spec: the same 3 boxes.
- **M2:**
  - **Cannon.json** (0.5-stud prop, about 2x1.5x3): `Carriage` and `Barrel` as separate named parts, each a union. A fallback is rebuilt, never shipped.
  - **Cannonball.json** (0.5-stud grid): one 1x1x1 box.
  - **HolePatch.json** (0.5-stud grid): one 0.5x2x2 box, key h.
  - **Sloop.mjs re-author:**
    - 4 gun ports in `Rails`: post gaps at z -10..-8 and 8..10 on both sides, cap rail kept, keys R/q only.
    - `BailHatch`: a one-box named part at x -2..2, y 5..6, z 8..12, key q.
- **M3:**
  - **FigureheadDolphin.json, FigureheadTurtle.json** (1-stud grid, in the Sloop frame with origin = HullRoot): inside x -2..2, y 2..7, z -37..-32 like the Gull, named part `Figurehead`.
  - **FigureheadPlinth.json** (1-stud grid; origin = centre of base):
    - `Plinth`: one box 14x3x6 (x -7..7, y 0..3, z -3..3), key H. This is the prompt holder.
    - `PlinthTrim`: one box 16x1x8 (x -8..8, y 0..1, z -4..4), key q, a skirt.
  - **FlagStar.json, FlagWave.json** (1-stud grid, Sloop frame): named part `Emblem`, boxes 1 stud proud of the MastFlag faces (x -2..-1 and 1..2, y 41..44, z -2..2).
- **M4:**
  - **CargoRack.json** (1-stud grid, Sloop frame):
    - `RackBase`: one box x -6..6, y 5..6, z -24..-16. It holds the Attachments `Slot1..6` in 2 rows of 3 at x -4/0/4, z -22/-18, top Y 6.
    - `RackFrame`: a non-colliding union.
  - **Sloop.mjs re-author:** `HoldHatch`, one box at x -2..2, y 5..6, z -9..-5, key q; plus a `HatchCoaming` union.
  - **JettySection.json** (1-stud grid, 8 wide x 10 long, deck top Y 4 at pivot Y 0): Deck + PilingPort + PilingStarboard.
  - **PalmTree.json** (1-stud grid, about 6x12x6): `Trunk` + `Fronds`.
  - Chest hinge: see LootModels under Later zones.
- **M6:**
  - **ShopStall.json** (1-stud grid, about 10x9x8):
    - `StallFloor`, `StallFrame` and `Awning` unions;
    - `StallCounter`: one box, the prompt holder;
    - `StallSign`: one box, with a SurfaceGui.

### Shore [M1]  (Workspace.Map.Shore, a Model, ModelStreamingMode Persistent)
- **Position:** Vector3(0, -14, 220) center (beach and arms). **Dimensions:** 520x68x360 studs (x -260..260, y -48..20, z 40..400). The Seabed and EdgeWalls span the whole water fill.
- **Floor / Walls / Accent:** sand #E8D39A, rock #7D7F7A, grass #6FA84F. All SmoothPlastic, Anchored, CanTouch false.
- **Lighting:** none added.
- **Part count:** 29. **Voxel assets:** Boulder (to author). **Assets:** none.
- **Connections:**
  - The pier's south end (deck top 4, ends at z 244) meets BeachMain (top 4, front at z 244) flush. `BeachUnderPier` (top 3) sits under the deck joint.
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
  | WestArmLedge / EastArmLedge | (8,50,152) | (∓136,-23,156) | 2 | x ±(132..140), z 80..232; rock (a voxel step at the waterline; it ends where ShoreStep3 begins, so no two tops share a plane) |
  | EdgeWallNorth / EdgeWallSouth | (1200,200,2) | (0,52,-901) / (0,52,401) | 152 | Transparency 1, CanCollide true; queryable, so raycasts and cannonballs stop on them (a world hit) |
  | EdgeWallWest / EdgeWallEast | (2,200,1300) | (∓601,52,-250) | 152 | as above |
  | Boulder1..6 (Boulder.json, union) | 6x4x6 | pivots (-110,4,262), (-95,4,300), (100,4,264), (120,4,320), (-200,20,120), (200,20,200) | base on the beach or grass | rock; accepted 1-stud collision rim at y 3..4 |

- **Clearances:**
  - Nothing solid stands at z < 242 within |x| 13..37, the M1 berth ship lanes (rudders reach z 236).
  - M5 shrinks the shore steps to x ±(118..140), which clears the M5 lanes at |x| 43..67 and 93..117.
  - The Seabed top (-48) is far below the dropped anchor (y -13).
- **Character:** a warm sand beach closed in by stepped voxel cliffs.
- **Life:** ambient, the lighthouse beam sweeps over the east arm. Reactive, a swimmer can climb the shore steps anywhere along their 100-stud fronts.

### HarborCove [M1]  (Workspace.Map.HarborCove, a Folder)
- **Position:** Vector3(0, 4, 180) center.
- **Dimensions:** 280x40x240 studs (cove x -140..140, z 60..300). The Lighthouse child stands outside those extents, on EastArmGrass at x 175..185, y 20..45.
- **Floor / Walls / Accent:** pier planks #A8743F / #BB8651 / #95622D, pilings #5A3A22, hut walls #C99A62, roof #4F6D8A, iron #3A3F45, lamps #FFD27A (Neon). All come from the voxel models.
- **Lighting:**
  - 4 PointLights (Range 20, Brightness 1.5, #FFD27A), one in each `LampPost<N>.Lamp` Part, at (-11,10,238), (11,10,238), (-11,10,124) and (11,10,124).
  - 1 SpotLight (Range 60, Angle 30, Brightness 3, #FFD27A) under `Lighthouse.LighthouseLamp.BeamAttachment`, at (180,38.5,80).
- **Part count:** 98 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, SpawnLocation 1).
- **Voxel assets:** PierSection, Bollard, LampPost, HarbormasterHut, Lighthouse, Barrel, Crate. To author: Gangplank, BerthSign (see above). **Assets:** none.
- **Connections:**
  - The pier (x -12..12, z 100..244, top 4) meets the Shore at z 244 (see Connection Point).
  - The cove mouth leads to BuoyCourse at z 60.
  - Gangplanks lead onto ships through the 10-wide gangway gaps (ship-local z -5..5).
- **Key objects:**
  - **`Pier`** (Folder): `PierSection01..12`, as in the asset map.
    - Unions: `Deck` (Box collision, exactly 24x1x12, walkable), `PilingPort`, `PilingStarboard`.
    - If the re-author is missing: build in parts mode and union only `Deck` with the snippet. That is 7 parts per section, 84 in all.
  - **`Berth1..4`** (a Model each), each holding 7 BaseParts:
    - `ShipPivot`: Part 1x1x1, Transparency 1, CanCollide/CanQuery false. Orientation (0,0,0), so the bow points north.
    - `Bollard`: Part, the 2x2x1 core at y 4..6.
      - Tags `Berth` + `Interactable`; attributes `BerthIndex = N`, `InteractKind = "Board"`.
      - Child `BoardPrompt`: ActionText "Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
    - `BollardTrim`: union, 3x3x3.
    - `Gangplank`: Part, 6x1x8, top Y 5.0. Tag `Gangplank` with `BerthIndex = N`; CollisionGroup `Gangplanks`.
    - `GangplankTrim`: union. CanCollide, CanQuery and CanTouch false; CollisionGroup `Gangplanks`.
    - `BerthSign`: Model.
      - `Board` (Part) holds a SurfaceGui with a big numeral facing the pier centreline: Face Right on Berth1/3, Face Left on Berth2/4.
      - `Post` (Part).

    | Berth | ShipPivot | Bollard pivot | Gangplank pivot (walk x range) | BerthSign pivot |
    |---|---|---|---|---|
    | 1 | (-25,0,200) | (-10,4,192) | (-12,4,200) (x -15..-9) | (-11,4,208) |
    | 2 | (25,0,200) | (10,4,192) | (12,4,200) (x 9..15) | (11,4,208) |
    | 3 | (-25,0,110) | (-10,4,102) | (-12,4,110) (x -15..-9) | (-11,4,118) |
    | 4 | (25,0,110) | (10,4,102) | (12,4,110) (x 9..15) | (11,4,118) |

    - **Gangplank fit.** The plank overlaps the pier deck by 3 studs. Its outer end stops at the hull line (the ship hull spans x ±15..±35), flush with the deck top (Y 5). It passes over the pier-side ladder (top Y 4).
    - **Step.** Walking from the pier onto the plank is a 1-stud step up.
    - **Clearance.** The trim stays clear of the Bollard (z ≤ 193.5) and the BerthSign (z ≥ 206).
    - **Ship footprint.** Each ship occupies |x| 13..37 (hull, anchor and ladders). Bowsprit tip to rudder runs z −43..+36 around its pivot. The pier-side ladder sits 1 stud off the pilings.
  - **`LampPost1..4`**: see the asset map. The lamp centre is at Y 10.0, 6.0 above the pier top.
  - **`HarbormasterHut`** (Model at (-60,4,290)):
    - `Floor`: union, walkable, top Y 5.
    - `Walls` and `Roof`: unions, each CanCollide false and CanQuery false.
    - `Counter`: Part at world x -56..-55, y 5..8, z 286..294 (centre (-55.5,6.5,290)). The M3 `ShipwrightPrompt` is parented here.
    - `Sign`: Part at world x -52..-51, y 14..17, z 286..294, with an optional SurfaceGui "SHIPWRIGHT".
    - 3 invisible colliders (Transparency 1, CanCollide true; queryable):
      - `HutColliderBack` (1,10,12) at (-67.5,10,290);
      - `HutColliderSouth` (16,10,1) at (-60,10,284.5);
      - `HutColliderNorth` (16,10,1) at (-60,10,295.5).
    - The Counter closes the open +X front, leaving 1-stud gaps at each side, so players stand outside at x -55..-51.
  - **`Lighthouse`** (Model at (180,20,80), Persistent), on EastArmGrass:
    - `Tower`: union, collides.
    - `Gallery`, `LampFrame` and `Roof`: unions, each CanCollide false and CanQuery false.
    - `LighthouseLamp`: Part, 4x3x4, Neon. It holds `BeamAttachment` at its centre, which holds the `SpotLight` (Face Front).
    - No access: there are no stairs, the door is painted on, and the gallery (1 stud wide at the corners) is not walkable.
  - **`Decor`** (Folder), each item a union:
    - `Barrel1` (-9,4,242), `Crate1` (9,4,242)
    - `Barrel4` (-9,4,160), `Crate4` (9,4,160)
    - `Barrel2` (-47,4,283), `Crate2` (-47,4,297)
    - `Barrel3` (-73,4,286), `Crate3` (-73,4,294)
    - All keep a 6-stud clear circle around the SpawnLocation.
  - **`SpawnLocation`**: see below.
- **Character:** a sunny voxel toy harbor where the obvious path is the pier toward your own ship.
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, your berth's BoardPrompt and the arrow over your ship appear only for you.

### BuoyCourse [M1]  (Workspace.Map.BuoyCourse, a Folder)
- **Position:** Vector3(0, 0, -300) center. **Dimensions:** 240x30x640 studs (x -120..120, z 20..-620).
- **Materials:** buoy floats #E8483B / #F5F5F5 (BuoyRight uses variant `White`), lamps Neon (coloured on the client), flags #2E6FB5.
- **Lighting:** none added.
- **Part count:** 26. **Voxel assets:** Buoy; to author: FinishFlag. **Assets:** none.
- **Connections:** the cove mouth at z 60 (open water, 280 wide) leads to Gate1 at z 0.
- **Key objects.** `Gate1`, `Gate2`, `Gate3` and `FinishGate` are each a Model containing:
  - `BuoyLeft` and `BuoyRight`: Models with `ModelStreamingMode Atomic`, tag `Buoy`, attribute `GateIndex`. Each holds:
    - `Float`: union, a 5x6.5x5 box at y -3..3.5, collides.
    - `Lamp`: Part, a 2-stud Neon cube at y 3.5..5.5.
  - `GateTrigger`: Part (100,30,16) at the gate centre.
    - Transparency 1, CanCollide/CanTouch/CanQuery false, Anchored.
    - Tag `CourseGate` (attributes `GateIndex`, `IsFinish`), plus `Checkpoint` (Gates 1-3) or `Goal` (FinishGate).
  - FinishGate only: `FlagLeft` and `FlagRight` (Models, Atomic).
    - Each holds `Pole`, `Flag` and `Cap` Parts.
    - `Flag` holds `BurstAttachment`, which holds `Burst` (ParticleEmitter, Enabled false).

  | Gate | Trigger center | Buoy pivots (y 0) |
  |---|---|---|
  | Gate1 | (0,10,0) | (-50,0,0) / (50,0,0) |
  | Gate2 | (-60,10,-200) | (-110,0,-200) / (-10,0,-200) |
  | Gate3 | (40,10,-400) | (-10,0,-400) / (90,0,-400) |
  | FinishGate | (0,10,-600) | (-50,0,-600) / (50,0,-600); flags at (∓56,0,-600) |

  The turn between consecutive gates is at most 27°. The gates are 100 wide and 200 apart.
- **Character:** a friendly voxel slalom out to sea.
- **Life:** ambient, the buoys bob. Reactive, the next gate's lamps glow amber and passed gates go green (per player, client-side), and the flags burst at the finish.

### Ship template: Sloop [M1]  (ServerStorage.ShipTemplates.Sloop; runtime Workspace.Ships.Ship_<UserId>)
- **Position:** built at pivot `CFrame.new(300,0,0)` in `Workspace.TemplateBuild`, in open water, with everything Anchored. Then moved to `ServerStorage.ShipTemplates`.
- **Dimensions:** 22 (x, yard -11..11) x 57 (y -13..44) x 79 (z -43..36). The hull is 20 x 9 x 64. The bow is at local -Z.
- **Frame:** local origin = HullRoot = waterline midship. Main deck top Y 5, quarterdeck top Y 8.
- **Part count:** 158 BaseParts = 210 voxel boxes − 57 saved by the 7 unions + 5 functional parts. 157 RootWelds.
- **Floor / Walls / Accent:** decks #A8743F/#BB8651/#95622D, hull #6B3F22, rails #5A3A22, sails #F2EBDD, stripe and flag #2E6FB5, lanterns #FFD27A Neon (the voxel model's palette).
- **Lighting:** `SternLantern` PointLight (Range 16, Brightness 1.5, #FFD27A). BowLantern is Neon only.
- **Voxel asset:** Sloop.json. **Assets:** none. 0 generated meshes.
- **Named parts** (local bounds from the asset table; CollisionGroup `Ships` and CanTouch false on every BasePart):
  - **Models kept in parts mode.** Each gets `PrimaryPart` = its first BasePart, so `GetPivot()` follows the sailing ship.
    - `HullBody`: 78 parts, x -10..10, y -4..5, z -32..32. The walkable deck layer. Density goes here only.
    - `Rails`: 40 parts, y 5..8, z -31..18, gangway gaps at z -5..5.
    - `QuarterdeckRails`: 10 parts, y 8..11.
    - `QuarterdeckRamp`: 3 steps with tops 6/7/8, x -4..4, z 12..18.
  - **Unions** (selective-union snippet; Box collision):
    - `Quarterdeck`: exactly 20x3x14 at y 5..8, z 18..32. Walkable. Props `{CanTouch=false}`.
    - `Capstan`: x -2..2, y 5..7, z -14..-10. Props `{CanTouch=false}`.
    - `Bowsprit`, `Figurehead` (voxel gull) and `HelmWheel`: props `{CanCollide=false, CanQuery=false, CanTouch=false}`.
    - `AnchorRaised`: x -11..-10, y 0..7, z -19..-14. Props `{CanCollide=false, CanQuery=false, CanTouch=false, Massless=true, Transparency=1}`.
    - `AnchorDropped`: y -13..-6. The same props, but with `Transparency=0`.
  - **Single Parts:**
    - `HullStripePort` / `HullStripeStarboard`: x ∓(9..10), y 2..4, z -16..32.
    - `Keel`: 2 wide, y -6..-4.
    - `MainMast`: x -1..1, y 5..41, z -3..-1.
    - `MainYard`.
    - Sails, all CanCollide/CanQuery false and Massless: `SailFull` y 12..37, `SailHalf` y 25..37, `SailFurled` y 35..37.
    - `MastFlag`: (2,3,5), y 41..44, z -3..2, flies aft.
    - `HelmPedestal`: x -1..1, y 8..11, z 26..28. Tag `Interactable` (InteractKind "Helm"). Child `HelmPrompt`: ActionText "Take helm", E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
    - `RudderBlade`: y -5..2, z 32..36.
    - `AnchorRope`: CanCollide/CanQuery false, Massless.
    - `SternLantern`, `BowLantern`.
    - `NamePlate`: x -4..4, y 2..4, z 32..33. SurfaceGui Face Back with `NameLabel`.
- **Functional parts** (world-builder, not voxel; all `Material = SmoothPlastic`):
  - `HullRoot`: (2,2,2) at (0,0,0). Transparency 1, CanCollide/CanQuery/CanTouch false, RootPriority 127. Attachments:
    - `DriveAttachment` (0,0,0)
    - `BoardPoint` (0,8.5,5)
    - `WakeAttachment` (0,0,32), holding the ParticleEmitter `Wake` (white foam, Rate 0)
  - `AboardVolume`: (20,16,64) at (0,13,0). Transparency 1, CanCollide/CanTouch/CanQuery false, Massless.
  - `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), facing -Z. Transparency 1, CanTouch false, Massless.
  - `LadderPort` / `LadderStarboard`: TrussPart (2,10,2) at (∓11,-1,0), spanning y -6..4.
    - Colour #5A3A22, CanQuery true, CanTouch false, Massless.
    - Tag `Interactable` (InteractKind "Climb").
    - Child `ClimbPrompt`: ActionText "Climb aboard", E, HoldDuration 0.3, MaxActivationDistance 8, RequiresLineOfSight false.
- **Spawn-state visuals stored in the template:** SailFurled Transparency 0, SailFull 1, SailHalf 1; AnchorDropped 0, AnchorRope 0, AnchorRaised 1. This matches `SailNotch 0` and `AnchorDown true`.
- **Welds:** every BasePart except HullRoot has a WeldConstraint `RootWeld` (Part0 HullRoot), 157 in all. A Motor6D Part1 never gets one; there are none in M1, and M2 adds the 4 Barrels. The template is stored Anchored, and ShipRegistry unanchors it after `PivotTo`.
- **Connections:** the gangway gaps (local z -5..5, 10 wide) meet the berth gangplanks at local z 0. The ladders sit in the gaps under the deck edge.
- **Character:** a chunky voxel toy sloop, readable from 100 studs.
- **Life:** ambient, the rocking roll and the stern wake. Reactive, the sails and anchor swap with your commands, and the lanterns glow.

Later zones (layout fixed now; interiors belong to their TYPE C):
- **SparringWaters [M2]:** no parts. The AI route is in `Content.AiRoutes` (x -300..-150, z -200..-650). The template gains:
  - 4 cannons: `CannonPort1` (-8,5,-9), `CannonPort2` (-8,5,9), `CannonStarboard1` (8,5,-9), `CannonStarboard2` (8,5,9), each rotated to face outboard.
    - Each is a Model with Carriage, Barrel (+ Muzzle Attachment), AimMotor, CannonSeat, and CannonPrompt on CannonSeat.
  - 6 `HoleSlot` Attachments on HullRoot, at (±10.25,1,-12), (±10.25,1,4) and (±10.25,1,20).
  - A `BailHatch` Part with `BailPrompt`.
  - Parts: +13 BaseParts per ship. RootWelds = BaseParts − 1 − 4 (the Barrels ride on AimMotor).
- **HarborCove additions [M3]:** `FigureheadDisplay` (a Model) holding a `FigureheadPlinth` pivoted at `CFrame.new(-47,4,305)` (plinth top Y 7, x -54..-40, z 302..308).
  - `Plinth` holds the `ShipwrightPrompt`.
  - Three display figurehead unions (Gull, Dolphin, Turtle) are pivoted at `CFrame.new(-47 + dx, 5, 339.5)` for dx = -5, 0, 5. The Sloop-frame base at local y 2 lands on Y 7, and z 339.5 cancels the Sloop-frame offset of -34.5. They face -Z, toward the pier.
  - Total: +5 parts.
- **HarborCove additions [M4]:** the Harbor `BankZone` Part (100,40,160) at (0,10,170), Transparency 1, non-colliding, tags `BankZone` and `SafeZone`. +1 part.
- **Template additions [M4]:** `HoldHatch` (Part; Stow/Bank/Steal prompts), `HatchCoaming` (union), `RackBase` (Part holding `Slot1..6`) and `RackFrame` (non-colliding union): +4 per ship.
- **Template additions [M3]:** the flag emblem adds +1 per ship when equipped. It is budgeted for every ship.
- **LootModels [M4]:** ChestSmall, ChestCaptain and ChestGilded are built in union mode in a temporary Workspace folder, then moved to `ServerStorage.LootModels`.
  - Each has a `Base` union and a `Lid` union. Both must be real unions: a fallback is rebuilt, never shipped.
  - Hinge (the back top edge of the base, at +Z; the lock is at -Z). Set this before setting `PrimaryPart`:
    - `local origin = chest:GetPivot()`. The VoxelBuilder root pivot is the model origin, the centre of the base bottom.
    - `local hinge = origin * CFrame.new(0, 1, hz) * CFrame.Angles(0, math.rad(90), 0)`, with hz = 0.75 (Small), 1 (Captain) or 1.25 (Gilded). The rotation lays the joint's Z axis along the model X axis, which is the hinge edge.
    - `LidMotor` (Motor6D, parented to Base, Part0 Base, Part1 Lid): `C0 = Base.CFrame:ToObjectSpace(hinge)`, `C1 = Lid.CFrame:ToObjectSpace(hinge)`. These are relative, so they survive cloning. Never use model-local numbers directly: a union's CFrame is its bounds centre.
    - `Lid.PivotOffset = Lid.CFrame:ToObjectSpace(hinge)`, for anchored display chests.
    - `Base.PivotOffset = Base.CFrame:ToObjectSpace(origin)`, then `chest.PrimaryPart = Base`. GetPivot then stays at the model origin and follows the chest.
  - Stored state: `Base` Anchored; `Lid` unanchored and Massless (it rides LidMotor).
  - Studio check at build time: tween C0 by `Bank.LidOpenDeg`. If the lid swings into the base, negate the Balance default.
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, all tiers centred on x -380, z -760):
  - `IsleTier1..3`: 12 Parts, 4 per tier. Every one is an axis-aligned box (Orientation (0,0,0)) with integer extents, from Y -48. The rounded outline is a 4-box staircase: a plus shape (A, B) plus two stepped rectangles (C, D). Every box is centred on the tier centre.

    | Tier | Top Y, colour | A (x × z half-extents) | B | C | D | Size Y, centre Y |
    |---|---|---|---|---|---|---|
    | IsleTier1 | 2, sand #E8D39A | ±70 × ±20 | ±20 × ±70 | ±60 × ±40 | ±40 × ±60 | 50, -23 |
    | IsleTier2 | 4, sand #E8D39A | ±57 × ±16 | ±16 × ±57 | ±48 × ±33 | ±33 × ±48 | 52, -22 |
    | IsleTier3 | 6, grass #6FA84F | ±47 × ±13 | ±13 × ±47 | ±40 × ±27 | ±27 × ±40 | 54, -21 |

    - Boxes of one tier share a top colour, so their coplanar overlap does not show.
    - IsleTier2's +Z edge (box B) is exactly z -703.
  - `LandingJetty`: 3 JettySections at (-380,0,-698), (-380,0,-688) and (-380,0,-678). The deck spans x -384..-376, z -703..-673, top Y 4, flush with IsleTier2. 9 parts.
  - `IsleUnderJetty`: (8,51,6) at (-380,-22.5,-703): x -384..-376, z -706..-700, top Y 3. It sits under the jetty's first 3 studs and inside IsleTier2, like BeachUnderPier. 1 part.
  - 6 PalmTrees (12 parts) and 4 Boulders (4 parts), on IsleTier2/3. Positions are set by the M4 TYPE C: at least 6 studs from any ChestSpawn, and off the jetty line x -384..-376.
  - 8 `ChestSpawn` Parts: (2,1,2), Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored, SmoothPlastic. Centre Y 6.5 at (-380+dx, 6.5, -760+dz) for (dx,dz) in {(±30,0), (0,±30), (±21,±21)}.
  - Total: 46 parts.
- **OpenSea [M5]:**
  - The water fill enlarges to x -2000..2000, z -3000..400. The Seabed becomes 4 tiles (+3) and the EdgeWalls become 8 (+4).
  - `OutpostEast` (1200,4,-1600) and `OutpostWest` (-1200,4,-2200), 50 parts each:
    - 4 PierSections (12);
    - 2 Bollards (4): mooring decor only, with no `Berth` tag and no ShipPivot. Ships never spawn at outposts; they bank while anchored inside the BankZone.
    - a HarbormasterHut (8), whose Counter is the shipwright stall;
    - 8 land tier boxes, using the IsleTier recipe;
    - 4 LampPosts (12);
    - a BankZone Part and a SafeZone Part (2);
    - 4 decor unions.
  - `IsleNorth` (0,4,-2600) and `IsleEast` (900,4,-900), 27 parts each: the 12-box tier recipe, 3 palms (6), 3 boulders, 6 ChestSpawn.
  - HarborCove gains two mirrored piers, each built like Pier1:
    - `Pier2` (deck x 68..92, z 172..244): 6 PierSections at pivots (80,0,178+12k), k 0..5 (18 parts).
      - `Berth5`: ShipPivot (55,0,200), lane x 43..67. Bollard (70,4,192), gangplank (68,4,200) with walk x 65..71, sign (69,4,208) Face Right.
      - `Berth6`: ShipPivot (105,0,200), lane x 93..117. Bollard (90,4,192), gangplank (92,4,200) with walk x 89..95, sign (91,4,208) Face Left.
      - 7 parts per berth (14). LampPost5/6 at (69,4,238) and (91,4,238) (6). `BeachUnderPier2` at x 68..92, z 241..247, top 3 (1).
    - `Pier3` (deck x -92..-68): 6 PierSections at pivots (-80,0,178+12k) (18 parts).
      - `Berth7`: ShipPivot (-55,0,200), lane x -67..-43. Bollard (-70,4,192), gangplank (-68,4,200) with walk x -71..-65, sign (-69,4,208) Face Left.
      - `Berth8`: ShipPivot (-105,0,200), lane x -117..-93. Bollard (-90,4,192), gangplank (-92,4,200) with walk x -95..-89, sign (-91,4,208) Face Right.
      - 14 berth parts. LampPost7/8 at (-69,4,238) and (-91,4,238) (6). `BeachUnderPier3` at x -92..-68 (1).
    - Berth5..8 are Models directly under `Workspace.Map.HarborCove`, like Berth1..4.
  - ShoreStepWest1..3 and ShoreStepEast1..3 shrink to x ±(118..140), which clears the new lanes (0 parts).
  - The BankZone widens to (260,40,160) at (0,10,170), covering x -130..130 and Berth1-8.
  - `Balance.World.BerthCount` becomes 8.
- **ShopStall [M6]:** ShopStall.json at pivot (40,4,290) on BeachMain, 5 parts.

### SpawnLocation
`Workspace.Map.HarborCove.SpawnLocation` at Vector3(0, 4.5, 232), on the PierSection11/12 joint (both tops Y 4).
- Size (6,1,6), `Neutral = true`, `Duration = 0`, colour #95622D, SmoothPlastic, no decal.
- **Orientation (0,0,0).** The default LookVector points -Z, so the player faces north up the pier. Berths 1 and 2 are about 32 studs ahead, to the left and right, and the owned ship carries the arrow marker.
- Verify `dot(spawn.CFrame.LookVector, (Berth1.ShipPivot.Position - spawn.Position).Unit) > 0.7` (expected 0.78).
- It is the only SpawnLocation in Workspace.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Berth [M1] | Part (Berth<N>.Bollard, the flattened core) | HarborCove | 4 (+4 at M5: Berth5-6 on Pier2, Berth7-8 on Pier3; outpost bollards are never tagged) | BerthIndex: number = 1..4 (5..8 at M5) | berth assignment, BoardPrompt | world-builder |
| Gangplank [M1] | Part (Berth<N>.Gangplank) | HarborCove | 4 (+4 at M5) | BerthIndex: number = 1..4 (5..8 at M5) | collision-group check | world-builder |
| CourseGate [M1] | Part (GateTrigger) | BuoyCourse | 4 | GateIndex: number = 1..4; IsFinish: boolean = false (true on FinishGate) | gate boxes | world-builder |
| Checkpoint [M1] | Part (GateTrigger) | BuoyCourse | 3 (Gate1-3) | — | GameStateBridge markers() | world-builder |
| Goal [M1] | Part (FinishGate.GateTrigger) | BuoyCourse | 1 | — | markers() | world-builder |
| Buoy [M1] | Model (BuoyLeft/BuoyRight: Float union + Lamp Part) | BuoyCourse | 8 | GateIndex: number | client bob and lamp colour | world-builder |
| Interactable [M1] | Part (Bollard) / Part (HelmPedestal) / TrussPart (ladders) | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
| Ship [M1] | Model | Workspace.Ships (runtime) | 0 in Edit; 1 per player | OwnerUserId: number; ShipId: string = "Ship_<UserId>"; BerthIndex: number; SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number (to the next gate, or to the lane exit before Gate1 while HullRoot z > Course.LaneExitZ); NextGateRelDeg: number | all ship lookups, VoxelParts.shipOf | ShipRegistry |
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
- **luau-scripter wires:** creates every instance above at these Scale sizes, sets the glyphs (▲▼ ◀ ● ▶ ⚓ ⤵), and handles visibility, attributes and remotes as described under HudController.
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, palette colours, and one `UIAnimations` LocalScript (step-done pulse, gate-passed toast slide). The voxel rules apply to the world, not the UI.
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **Text input:** there is no TextBox anywhere.
  - ShipwrightGui [M3], CrewGui [M5] (a player list) and ShopGui [M6] are pick-from-list.
  - The world SurfaceGuis (NamePlate, BerthSign, hut Sign) show only text the server sets.

## Signature Moments
1. **First sail.**
   - Trigger: the first `SailNotch` change from 0 to 1.
   - What happens: the furled voxel bundle at the yard gives way to the full voxel sail, the stern wake starts, and the speed readout climbs over about 4 s.
   - Aftermath: the player knows the ship obeys.
   - Built by: ShipVisuals (scripter), the SailFurled/SailFull Parts (world-builder), and a HUD pulse (ui-designer).
2. **Buoy line.**
   - Trigger: the hull enters the next GateTrigger while you are aboard.
   - What happens: the buoy Lamp cubes flip from amber to green, and a toast shows "Gate 2/4". At the finish, `FlagLeft.Flag` and `FlagRight.Flag` burst (`Ui.FinishBurstCount` particles, client, 2 s), and the tutorial reaches 8/8.
   - Built by: CourseService and ShipVisuals (scripter), the buoys and flags (world-builder), and the toast (ui-designer).
3. **The raid [M5].**
   - Trigger: a 2 s StealPrompt hold at the victim's RackBase.
   - What happens: a voxel chest leaves the rack and rides on the thief's shoulder with a glow. The victim sees a red revenge marker for 3 min. A splash knocks the chest into the sea, where it bobs with a beacon.
   - Built by: StealService and CargoService (scripter), and the chest models (voxel, world-builder).

## Connection Point
- **From:** Workspace.Map.HarborCove.Pier.PierSection12. Its Deck union spans x -12..12, z 232..244, top Y 4.
- **To:** Workspace.Map.Shore.BeachMain, front face at z 244, top Y 4. The joint is flush, with no step.
- **Mechanism:** walking. `Shore.BeachUnderPier` (x -12..12, z 241..247, top Y 3) sits under the deck's last 3 studs and inside BeachMain. Nothing can fall through the seam, and no two tops share a plane.
- **Trigger:** none.
- **Secondary exits:**
  - From the water onto `ShoreStepWest1..3` / `ShoreStepEast1..3`: tops 1, 2 and 3 above the surface, at z 232..244 along x ±(40..140).
  - Ships leave the cove mouth at z 60 (x -140..140) and head for BuoyCourse Gate1 at z 0.

## Script Modifications
Nothing is built yet. "CURRENTLY" means the cycle-2 design.

- **VoxelParts (new) [M1].**
  - CHANGE: see Scripts Detail.
  - READS: CollectionService.
  - EDGE CASES:
    - A union that fell back is a Model.
    - A named part missing from a streamed-in ship returns `{}`; callers `WaitForChild` first.
    - `pivotOf` on a Model without a PrimaryPart uses its bounding box, never a stale WorldPivot.
  - INTERACTION: every script that touches ship or world voxel parts.
- **ShipRegistry.**
  - CURRENTLY: step 6 set `HullBody.CustomPhysicalProperties`, step 10 unanchored "all parts", `getShipFromPart` walked ancestors, and the streaming mode was set after parenting.
  - CHANGE:
    - The 12-step spawnFor in Scripts Detail: density on HullBody's BaseParts; Massless and CanTouch on the rest; streaming mode before parenting; unanchor all; assert; then SetNetworkOwner.
    - The init check reads `World.BerthCount`. The OpenSea cap reads `Server.OpenSeaMaxShips`.
    - `getShipFromPart = VoxelParts.shipOf`.
    - New `adoptPart` (never RootWelds a Motor6D Part1) and `spawnAi` (Atomic set before parenting) [M2].
  - READS: Balance.Ship.HullDensity, Balance.World.BerthCount, Balance.Server.OpenSeaMaxShips [M5], VoxelParts, the Berth tag on Parts.
  - EDGE CASES:
    - A nested Anchored Part: the assert destroys the ship and frees the berth.
    - A missing flattened Bollard: the init warning.
    - A live-ship adopt re-asserts network ownership.
  - INTERACTION: ShipController, BoardingService, HelmService, LoadoutService [M3], HullService [M2], CargoService [M4].
- **ShipController.**
  - CURRENTLY / CHANGE: the code is unchanged; the HoldForceY rationale is now 5x.
  - READS: Balance.Ship.*.
  - EDGE CASES: AssemblyMass should read about 5,190. A value near 7,300 means the density or Massless loop missed parts.
  - INTERACTION: none new.
- **BoardingService.**
  - CURRENTLY: `Berth.Bollard.BoardPrompt` on a cylinder; BoardPoint at (0,8.5,0).
  - CHANGE: binds prompts through the `Berth`-tagged Part; BoardPoint is (0,8.5,5); `isAboard` uses `VoxelParts.shipOf(SeatPart)`.
  - READS: VoxelParts, ShipMath.
  - EDGE CASES: at a berth, the ladder top (Y 4) sits under the gangplank. The ClimbPrompt `boardTo` is the designed path, not truss climbing.
  - INTERACTION: TutorialService (Board, Overboard).
- **CourseService.**
  - CURRENTLY: `NextGate*` aimed at gate[next] from the start.
  - CHANGE: the lane-exit target while `CourseGate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`.
  - READS: Course.LaneExitZ, `ShipRegistry.berthPivot`.
  - EDGE CASES:
    - A ship that drifts inside its lane is steered back to the lane's centre x.
    - After Gate1, or once z < 60, the normal gate bearing applies, even if the ship sails back into the cove.
  - INTERACTION: HudController's GateArrow, walkthrough step 5.
- **HelmService.** CURRENTLY / CHANGE: unchanged. HelmPedestal is a single Part and HelmSeat a functional Seat.
- **TutorialService, Main, RateLimiter, Balance, Content, ShipMath.** Unchanged, except:
  - Main asserts VoxelParts.
  - Balance gains `World.BerthCount`, `Course.LaneExitZ` and 3 Ui rows [M1], plus the Bank lid rows [M4].
  - The Content rows for Figureheads and Flags reference voxel model Ids.
- **HudController.**
  - CURRENTLY: an ancestor walk for prompt ownership.
  - CHANGE: ship prompts use `VoxelParts.shipOf(prompt.Parent)`; berth prompts use `BerthIndex` on the prompt's Part. The OwnShipMarker is adorned to `MastFlag` (a single Part).
  - EDGE CASES: prompts that stream in later go through PromptShown, so the filter runs when they show.
- **DeckFollow.**
  - CURRENTLY: "if the hit's ancestor model is tagged Ship".
  - CHANGE: `VoxelParts.shipOf(result.Instance)`, `RespectCanCollide = true`, and the lock keyed by ship.
  - EDGE CASES: hits on the quarterdeck union and on nested HullBody Parts both resolve to the ship. The ramp steps are separate Parts of the same assembly.
  - INTERACTION: the walkthrough step-6 deck test.
- **ShipVisuals.**
  - CURRENTLY: toggled sail and anchor parts, `HullRoot.Wake`, a rotated `LighthouseLamp`, and a finish burst at `FinishGate`.
  - CHANGE:
    - VoxelParts setters for sails and anchors;
    - `HullRoot.WakeAttachment.Wake`;
    - spins `LighthouseLamp.BeamAttachment` instead of the lamp;
    - `WaitForChild("Float"/"Lamp")` before the first bob;
    - the burst on `FlagLeft/FlagRight.Flag.BurstAttachment.Burst`.
  - READS: the new Ui rows.
  - EDGE CASES: Atomic buoys arrive whole. If a buoy streams out, its pivot is re-captured when it is re-added.
- **Later (M2-M5).** Details are in Scripts Detail.
  - ProjectileService: excludes the firing ship; RespectCanCollide; a non-ship hit is a world hit.
  - CannonService: CannonPrompt on CannonSeat, `Barrel.Muzzle`, AimMotor.
  - HullService: HoleSlots on HullRoot; `adoptPart`.
  - LoadoutService: Color3 on single Parts; voxel figurehead and emblem swaps through `adoptPart`; runs at spawn and on the live ship.
  - ShipwrightService: two ShipwrightPrompts; Equip applies live.
  - CargoService: LootModels; RackBase slots; only Base is RootWelded.
  - BankService: tweens `LidMotor.C0` after the write.
  - StealService: StealPrompt on RackBase; protection rules.

## Progression Arc
- **M1 HarborCove + BuoyCourse:** a solo voxel harbor where you learn to sail, walk a moving deck and climb back aboard.
- **M2 SparringWaters:** cannons on your sloop; sink an AI sparring sloop.
- **M3 Shipwright:** make the ship yours with paint, sails, figurehead, flag and cannon type. It persists.
- **M4 TreasureIsle:** find chests, stow them in the open rack, and choose whether to bank or push on.
- **M5 OpenSea:** outposts, isles, other crews, and the steal layer on unbanked cargo.
- **M6 Cosmetics shop:** cosmetic spending only.

The voxel re-spec changes the look, not the escalation: each step still adds one new verb.

## Build Order
**M1 "Sail" (next build cycle)**

0. **Game Master, HOLD FAST place** (studio 82314721-60c8-4931-bbb0-8aab7da281e5, placeId 111785691949117):
   - a. **Voxel assets (repo, node).**
     - Re-author `PierSection.mjs` (PilingPort/PilingStarboard).
     - Author `Gangplank`, `BerthSign`, `Boulder` and `FinishFlag` to the specs under "Voxel assets to author", and render each for review.
     - If any is missing, the world-builder builds its box spec instead.
   - b. **Clear the place.**
     - Confirm `Workspace.VoxelShowcase:GetAttribute("Temporary") == true`, then destroy `Workspace.VoxelShowcase`, `Workspace.Baseplate` and the stock `Workspace.SpawnLocation`.
     - Confirm that no `LuaSourceContainer` exists in the place.
   - c. **Install `ServerStorage.VoxelKit`:** the `VoxelBuilder` ModuleScript from `lib/VoxelBuilder.luau`, plus one StringValue per needed model JSON, named after the model. This is the same way VoxelShowcase was built.
   - d. **Confirm the universe id.** Run `execute_luau` (Edit) with `return game.GameId, game.PlaceId`. Expect 10767863521 and 111785691949117, and record them in `state.json.game`. (`list_roblox_studios` returns the place, not the universe.)
   - e. **Record the floor-union decision** (Core Concept note) before step 2.
1. **luau-scripter:** `Balance`, `Content`, `ShipMath` and `VoxelParts` first, because everything reads them. In parallel, **world-builder:** Lighting, Atmosphere, the Terrain water fill (the only Terrain), and the collision groups `Ships` and `Gangplanks`, registered in Edit and set non-colliding.
2. **world-builder, `Workspace.Map.Shore`** (a Model, `ModelStreamingMode = Persistent`), 29 parts:
   - 23 box Parts from the Shore table: Seabed 1, ShoreStepWest1..3 + ShoreStepEast1..3 (6), 4 beach parts including BeachUnderPier, 8 cove-arm parts, and the 4 EdgeWalls.
   - Boulder1..6 in union mode, 1 part each (a box-spec fallback is unioned too): 6 more.
   - Check every top against the table: steps 1/2/3, beach 4, BeachUnderPier 3, arm rock 16, grass 20, tip 8, ledge 2, seabed -48. The ledges end at z 232.
3. **world-builder, `Workspace.Map.HarborCove`:**
   - `Pier`: 12 PierSections in union mode, 3 parts each. Fallback without the re-author: parts mode plus a `Deck` union, 7 parts each.
   - `Berth1..4`, per the Berth table:
     - ShipPivot.
     - Bollard (union mode, then flattened): tags `Berth` + `Interactable`, `BerthIndex`, `InteractKind`, and `BoardPrompt` on the `Bollard` Part.
     - Gangplank (union mode, then flattened), pivot (∓12,4,z):
       - tag `Gangplank` on the Part;
       - CollisionGroup `Gangplanks` on both Gangplank and GangplankTrim;
       - GangplankTrim CanCollide/CanQuery/CanTouch false.
     - BerthSign in parts mode, with the SurfaceGui on `Board`.
   - `LampPost1..4` in union mode: Post union + Lamp Part + LanternFrame union, 3 parts each. The PointLight goes in `Lamp`.
   - `HarbormasterHut` in union mode. Set `Walls` and `Roof` to CanCollide/CanQuery false, then add the 3 colliders (queryable).
   - `Lighthouse` in union mode, Persistent. Gallery, LampFrame and Roof get CanCollide/CanQuery false. `BeamAttachment` plus `SpotLight` go on `LighthouseLamp`.
   - `Decor`: 4 Barrels and 4 Crates in union mode, 1 UnionOperation each.
   - `SpawnLocation`.
   - Then **`Workspace.Map.BuoyCourse`**:
     - 8 Buoys in union mode (BuoyRight with variant `White`), renamed, Atomic, tagged `Buoy` with `GateIndex`.
     - FlagLeft/FlagRight: 3 Parts each, Atomic, with `Flag.BurstAttachment.Burst`.
     - 4 GateTriggers tagged `CourseGate` plus `Checkpoint` or `Goal`.
   - Finally, set `CanTouch = false` on every BasePart under `Workspace.Map` except the SpawnLocation, and set `Material = SmoothPlastic` on every functional Part. Report every union that fell back, with its part count.
4. **world-builder, the Sloop template**, in `Workspace.TemplateBuild` at `CFrame.new(300,0,0)`:
   1. `VoxelBuilder.build(Sloop, { parent = workspace.TemplateBuild, pivot = CFrame.new(300,0,0), mode = "parts" })`.
   2. Run `unionNamed` with the props from the Sloop block on: Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped.
   3. On every named-part Model left inside the Sloop (HullBody, Rails, QuarterdeckRails, QuarterdeckRamp, and any fallback), set `m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")`.
   4. Add the 5 functional parts (`Material = SmoothPlastic`; the ladders are TrussParts coloured #5A3A22). Add:
      - the HullRoot Attachments: DriveAttachment, BoardPoint (0,8.5,5), and WakeAttachment (0,0,32) holding Wake;
      - HelmPrompt and both ClimbPrompts;
      - the NamePlate SurfaceGui with NameLabel;
      - the SternLantern PointLight.
   5. Set the spawn-state visuals: SailFull 1, SailHalf 1, SailFurled 0; AnchorRaised 1, AnchorDropped 0, AnchorRope 0.
   6. On every BasePart: CollisionGroup `Ships` and `CanTouch = false`. Add a `RootWeld` to every BasePart except HullRoot and any Motor6D Part1 (none in M1). Tag the 3 Interactable parts, set `PrimaryPart = HullRoot`, and anchor everything.
   7. Verify with `execute_luau`:
      - BaseParts = 158 plus the reported fallback extras, and RootWelds = BaseParts − 1;
      - every Model inside the Sloop except the root has a PrimaryPart;
      - 0 MeshPart, WedgePart or CornerWedgePart;
      - 0 `Part`s with `Shape ~= Block`;
      - every Attachment, Light, ParticleEmitter, ProximityPrompt and SurfaceGui passes the parent check in step 7 below.
   8. Move the Sloop to `ServerStorage.ShipTemplates.Sloop` and destroy `Workspace.TemplateBuild`. Remove `ServerStorage.VoxelKit` before the Game Master's first mirror: it is a build tool, never mirrored or shipped, and later cycles reinstall it.
5. **luau-scripter:** `ReplicatedStorage.Remotes` with the 3 M1 remotes. Then RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, and Main.
6. **luau-scripter:** the ShipHud structure and HudController, then DeckFollow and ShipVisuals.
7. **Cross-check** (world-builder report and roblox-playtester):
   - Every remote the client fires matches its handler's payload. `Ui_Notify` has no server handler.
   - Tag counts match the Tags table. `#Berth == Balance.World.BerthCount` (4).
   - Workspace holds 153 BaseParts excluding `Workspace.Terrain` (a raw `IsA("BasePart")` count reads 154), plus the reported union-fallback extras.
   - Exactly one SpawnLocation exists in Workspace, and it is `Workspace.Map.HarborCove.SpawnLocation`.
   - `Workspace.VoxelShowcase`, `Workspace.Baseplate` and `ServerStorage.VoxelKit` are gone.
   - `Lighting.Brightness > 0`.
   - For each Berth<N>: exactly one child is named `Bollard` and it is a BasePart. The same holds for `Gangplank`.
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
  - Author Cannon, Cannonball and HolePatch. Re-author the Sloop (Rails gun ports, BailHatch), then rebuild the template (+13). No RootWeld goes on the Barrels.
  - Build ProjectileService, CannonService, HullService, AiShipService, `ShipRegistry.adoptPart`/`spawnAi`, and the CannonPanel UI.
  - Proof: `ShipsSunk >= 1`.
- **M3 "Customize"** (C-HYBRID):
  - Author FigureheadDolphin/Turtle, FigureheadPlinth and FlagStar/FlagWave.
  - Build `ShipParts.Figureheads` (the Gull cloned from the template's union, WorldPivot = the template's HullRoot CFrame) and `ShipParts.FlagEmblems`.
  - Build PlayerData (schema v1), LoadoutService (spawn and live), ShipwrightService + ShipwrightGui, and the prompts on `HarbormasterHut.Counter` and `FigureheadDisplay.FigureheadPlinth.Plinth`.
  - Proof: the loadout persists across a rejoin, and an equip changes the live ship at once.
- **M4 "Treasure"** (C-HYBRID):
  - Author CargoRack, JettySection and PalmTree, plus the HoldHatch re-author.
  - Build:
    - LootModels: union chests with the LidMotor hinge recipe and the Studio sign check;
    - the TreasureIsle: tier boxes, IsleUnderJetty, jetty;
    - CargoService, TreasureSpawner, and BankService with the lid beat;
    - the BankZone.
  - Set prices on the shipwright rows. Add the Daily Chart and the streak.
  - Proof: `Doubloons > 0` after banking.
- **M5 "Open Sea"** (B-sized):
  - Build MatchmakingService, CrewService and StealService.
  - Add the OpenSea zones, the enlarged water with 4 seabed tiles and 8 edge walls, Pier2 (Berth5-6) and Pier3 (Berth7-8), the ShoreStep resizes to x ±(118..140), and the wider BankZone. Set `World.BerthCount = 8`.
  - Needs the published universe (10767863521, confirmed in step 0d), multi-client tests, and Aiden's server-size setting (#9).
- **M6 "Cosmetics & economy"** (C-SYSTEMIC): ShopService, ReceiptService and the ShopStall. Blocked on the pricing gate and real product ids.

## Part Budget
Existing actuals before this cycle: Shore 0, HarborCove 0, BuoyCourse 0. Nothing is built for Hold Fast. The place holds 665 temporary parts (Baseplate 1, SpawnLocation 1, VoxelShowcase 663), all removed in step 0. Counts are BaseParts after the listed unions.

The budget counts Workspace BaseParts only. ServerStorage is reported separately and is not in the total: the Sloop template (158 at M1, 176 at M5), LootModels 6, ShipParts 5 (3 figureheads + 2 emblems) and ProjectileParts 2.

| Zone or agent | Parts | Notes |
|---|---|---|
| Shore [M1] | 29 | Seabed 1, shore steps 6, beach 4, cove arms 2 x 4, edge walls 4, boulders 6 |
| HarborCove [M1] | 98 | pier 12 x 3 = 36, berths 4 x 7 = 28 (ShipPivot, Bollard, BollardTrim, Gangplank, GangplankTrim, BerthSign.Board, BerthSign.Post), lamp posts 4 x 3 = 12, hut 8, lighthouse 5, decor 8, SpawnLocation 1 |
| BuoyCourse [M1] | 26 | buoys 8 x 2, finish flags 2 x 3, GateTriggers 4 |
| Player ships at peak [M5] | 1408 | 8 x 176 (158 M1 + 13 M2 + 1 M3 emblem + 4 M4); the M1 harbor peaks at 4 x 158 = 632 |
| AI ships at peak [M2/M5] | 352 | 2 x 176 |
| Runtime loose objects at peak | 288 | rack chests 10 ships x 6 x 2 = 120, carried 16 x 2 = 32, floating loot 20 x 2 = 40, isle chests 6 x 2 = 12, cannonballs 24, hole patches 10 x 6 = 60 |
| HarborCove additions [M3 5, M4 1, M5 78, M6 5] | 89 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; Pier2 39 (6 sections 18, Berth5-6 14, 2 lamps 6, BeachUnderPier2 1) + Pier3 39 (the same, Berth7-8); ShopStall |
| TreasureIsle [M4] | 46 | tiers 12, IsleUnderJetty 1, jetty 3 x 3 = 9, palms 6 x 2 = 12, boulders 4, ChestSpawn 8 |
| OpenSea outposts x2 + isles x2 [M5] | 154 | 2 x 50 + 2 x 27 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 303 | M2 rail re-author drift, live-ops rows, box-spec fallbacks on world pieces |

Total 2800 of the 2800 budget, including the 303 reserve. Hard limit 3000. Generated meshes: 0.

- **If the Game Master holds "walkable floors stay Parts" literally,** the three floors go back to parts mode:
  - Extra parts:
    - +19 per ship (+190 at the 10-ship peak);
    - +156 for the harbor pier and +11 for the hut floor [M1];
    - +78 each for Pier2 and Pier3, +104 for the outpost piers and +22 for the outpost hut floors [M5];
    - plus the JettySection decks [M4] and StallFloor [M6], whose counts are known once authored.
  - That is at least +639. With 8 player ships the total is 3,136 before any reserve, over the 3,000 hard limit.
  - So overruling also sets `OpenSeaMaxShips = 6` and drops Pier3 (-39, and its +78). The total is then about 2,593 (6 x 195 + 2 x 195 AI + 252 loose + 781 world), leaving a reserve of about 207 before the jetty and stall decks.
  - The M1 Edit Workspace becomes 320 and the 4-berth peak 1,028, so the M1 world-builder slice rises to 350.
- **Without any unions,** a ship would cost 233 parts at M5 (176 + 57). The world would also cost +48 (pier fallback), plus more for decor.
- **Sloop union fallback.** A fallback adds up to 57 parts per ship (570 at the 10-ship peak), which exceeds the reserve. The template is built once, so a fallback is fixed at build time by re-running the union, never accepted.
- **Lever held back.** Re-author `HullBody` as `HullDeck` (walkable Parts) plus `HullSides` (40 boxes to 1, saving 39 per ship).
  - A Box-fidelity HullSides collides as a 20x8x64 box that overfills the bow taper (full beam only from z -19). That affects ship-vs-ship contact and cannonball hits.
  - Use it only with a separate bow part, or accept the invisible bow corners. Decide from the M4 actuals.

**M1 slice:**
- 153 BaseParts in Workspace in Edit (excluding Terrain), plus the 158-part Sloop in ServerStorage.
- Runtime: 311 with one player, 785 with four berths filled.
- The M1 world-builder budget is 250 in Workspace (`TOTAL PART COUNT: n / 250`), with the template reported separately (158).

## PLAY-TEST WALKTHROUGH
**Goal:** as a solo player, board your ship, sail it through all four buoy gates while aboard, walk the deck while under way, and climb back from the water.

**Proof:** the player attribute `Players.<name>` `CourseComplete`, expected `true` within 5 seconds of the hull crossing `Workspace.Map.BuoyCourse.FinishGate.GateTrigger`. Read it with `execute_luau`, `datamodel_type: "Server"`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
return string.format("CourseComplete=%s TutorialComplete=%s TutorialStep=%s CourseGate=%s",
	tostring(p:GetAttribute("CourseComplete")), tostring(p:GetAttribute("TutorialComplete")),
	tostring(p:GetAttribute("TutorialStep")), tostring(p:GetAttribute("CourseGate")))
```
Secondary evidence: `TutorialComplete == true`, `TutorialStep == 9`, `CourseGate == 4`. CourseService sets `CourseComplete` only while the player is aboard, so it cannot be earned from the pier.

Deck-local position (steps 6 and 8):
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
return tostring(ship.HullRoot.CFrame:PointToObjectSpace(root.Position)) .. " speed=" .. tostring(ship:GetAttribute("Speed"))
	.. " owner=" .. tostring(ship.HullRoot:GetNetworkOwner()) .. " mass=" .. tostring(ship.HullRoot.AssemblyMass)
```

Ship-relative world point (steps 2, 6 and 8). Replace `<x>`, `<y>`, `<z>`, then pass the result to `AgentControl.moveTo` as a Vector3:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
return tostring(ship.HullRoot.CFrame * Vector3.new(<x>, <y>, <z>))
```

**Controls:**
- **E** triggers the nearest prompt: Board (berth bollard), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
- **At the helm:** W sail up, S sail down, A rudder left, D rudder right, C rudder center, R anchor toggle, Space leave helm.
- **Buttons** under `Players.<name>.PlayerGui.ShipHud.HelmPanel`:
  - `SailColumn.SailUpButton`, `SailColumn.SailDownButton`
  - `RudderRow.RudderLeftButton`, `RudderRow.RudderCenterButton`, `RudderRow.RudderRightButton`
  - `AnchorButton`, `LeaveHelmButton`
- **Rescue:** `ShipHud.ReturnButton`.
- **Steering rule.** Read the ship attribute `NextGateRelDeg`. Stay at half sail (notch 1, 12 studs/s).
  - Above 5: set rudder +1 (one RudderRight from center).
  - Below -5: set rudder -1.
  - Within ±5: press RudderCenter.
  - Before Gate1 while HullRoot z > 60, the attribute points up the berth lane (the lane exit) and reads about 0.
- **No mouse clicks on world parts** (a cycle-1 tooling limit). Every world action is a prompt.
- **Navigation targets.**
  - Navigate only to these BaseParts: `HelmPedestal`, `LadderPort`, `LadderStarboard`, `Berth<N>.Bollard`, `Berth<N>.Gangplank`. Or navigate to world points computed with the snippet above.
  - Never target `MainMast`: its centre is 15 studs above the deck, so arrival never registers.
  - Never target a Model: `HullBody`, `Rails`, `QuarterdeckRails`, `QuarterdeckRamp`, or any union that fell back (see the world-builder report).
  - While the ship is under way, a world point goes stale in under a second. Recompute it and re-issue `moveTo` with a 2 s timeout, in a loop.

**Hazards per zone:**
- `Workspace.Map.HarborCove`:
  - Water beside the pier. Falling in is harmless: swim to `Workspace.Map.Shore.ShoreStepWest3` or `ShoreStepEast3` (top 1 above the water, at x ±(40..140), z 232..236), or use the ReturnButton.
  - A berthed ship's pier side is 1 stud off the pilings. Steering toward the pier before HullRoot z < 60 scrapes along it. This is not deadly, but it slows the ship, so hold RudderCenter out of the lane.
- `Workspace.Map.Shore`:
  - The cove-arm cliffs rise 16 (rock) to 20 (grass) studs above the water and cannot be climbed. Ships that hit them stop.
  - The lighthouse has no access.
  - EdgeWalls stop swimmers at the water's edge.
- `Workspace.Map.BuoyCourse`: open water. Hitting the cove arms or a buoy stops the ship; steer away.
- Nowhere in M1 can the player die. A death is a bug.

**Steps:**
1. Start play and spawn at `Workspace.Map.HarborCove.SpawnLocation` (0,4.5,232). Within 5 s expect:
   - `Workspace.Ships.Ship_<UserId>` exists with `BerthIndex=1`, `AnchorDown=true`, `SailNotch=0`, and HullRoot Y within ±0.5 of 0;
   - `GetNetworkOwner()` is nil, and `HullRoot.AssemblyMass` is between 4,900 and 5,500;
   - the player has `TutorialStep=1` and `CourseComplete=false`;
   - `ShipHud.TutorialPanel` is visible.
2. Get aboard (the ship is moored).
   - Navigate to the world point (-12, 8, 200), which is standing on `Workspace.Map.HarborCove.Berth1.Gangplank` (a 1-stud step up from the pier).
   - Then navigate to the ship-relative point (0, 8, 5): the main deck beside the gangway.
   - If navigation onto the deck fails twice: navigate to (-6, 8, 192) on the pier, within 10 studs of `Workspace.Map.HarborCove.Berth1.Bollard`, and press E (BoardPrompt, a designed path).
   - Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
3. Navigate to `Workspace.Ships.Ship_<UserId>.HelmPedestal` (you arrive on the quarterdeck in front of it) and press E, or click `ShipHud.ActionButton`. Expect:
   - Humanoid `SeatPart` = `...HelmSeat`, ship `Helmsman = UserId`, and `AtHelm=true`;
   - `ShipHud.HelmPanel.Visible=true` and `TutorialStep=3`;
   - `HullRoot:GetNetworkOwner()` still nil.
4. Click `HelmPanel.AnchorButton` and wait 3 s; expect `AnchorDown=false`. Click `HelmPanel.SailColumn.SailUpButton` once. Expect `SailNotch=1`, `Speed >= 8` within 6 s, and `TutorialStep=4`.
5. Leave the lane, then steer to Gate1.
   - Hold RudderCenter (heading 0) until HullRoot z < 60. The ship leaves its berth lane straight north: the pier is 1 stud off its starboard side, and `NextGateRelDeg` reads about 0 there.
   - Then steer by the rule toward Gate1, about 60 studs further.
   - Expect `CourseGate=1` within 60 s of step 4, and `TutorialStep=5`.
6. Walk the deck under way.
   - Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and ship `Speed >= 8`, because the sails stay set.
   - Hold W for 3 s. The character faces the bow, so this walks down the ramp toward the mast.
   - If `TutorialStep` is not 6 after that, loop `moveTo` with 2 s timeouts: first to the ship-relative point (0, 8, 10) (main deck below the ramp), then to (4, 8, -8) (starboard of the mast, aft of the Capstan), recomputing each point before every call.
   - Expect `TutorialStep=6` and `AboardShipId` unchanged.
   - The deck test: stand still for 10 s and read the deck-local position twice, 10 s apart. Expect the change to be under 1.0 stud.
7. Navigate back to `...HelmPedestal` and press E. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, and `TutorialStep=7`.
8. Go overboard.
   - Click `LeaveHelmButton`.
   - Navigate to the ship-relative point (-6, 8, 3): inside the port gangway gap, clear of LadderPort at local z -1..1.
   - Face -X in ship space and hold W. Expect root Y < 0 and `InWater=true` within 3 s.
   - If the character cannot leave the deck in 2 tries, use `AgentControl.teleport(name, (ship.LadderPort.CFrame * CFrame.new(-4, -3, 0)).Position)` and report it as a fallback.
9. Swim to `...LadderPort` and press E at its ClimbPrompt, or click `ShipHud.ActionButton`. Expect `AboardShipId` set and `TutorialStep=8`.
10. Finish the course.
    - Take the helm (E). Click `AnchorButton` (raise) and `SailUpButton` (notch 1).
    - Steer by the rule through Gate2, Gate3 and FinishGate: about 630 studs, about 60 s at half sail.
    - Expect `CourseGate` to go 2, 3, 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
11. Read the Proof snippet. Click `AnchorButton` and stop play.

**Abort if** any of these happens (a build failure, not a player failure):
- no `Ship_<UserId>` within 10 s;
- HelmPrompt triggers but `SeatPart` stays nil;
- `SailNotch >= 1` and `AnchorDown=false`, but `Speed` stays 0 for 10 s;
- `HullRoot:GetNetworkOwner()` returns a Player;
- HullRoot Y leaves [-3, 3], or `HullRoot.CFrame.UpVector.Y < 0.9` (sinking, launching or flipping);
- `HullRoot.AssemblyMass` is above 6,500 (the density or Massless loop missed nested parts);
- the character falls through the deck;
- `Remotes.Helm_Command` is missing;
- the console shows a script error at server start.

## Risk Areas
- **HIGH: walking on a moving deck.**
  - Decision: a server-owned constraint ship with engine platform support, plus the client IdleLock (DeckFollow, keyed by `VoxelParts.shipOf`). Speeds are at most 22 studs/s and turn rates at most 10°/s.
  - The voxel deck is 78 Parts + 1 union + 3 Parts in one welded assembly. The plank tops are coplanar at Y 5 and Y 8, so the seams are flat.
  - Proof: walkthrough step 6.
  - Fallback: `Ship.MotionMode = "Kinematic"` and `Deck.FollowMode = "Delta"`, a TYPE C confined to 2 scripts. Its cost is visible stepping at the replication rate.
- **HIGH: buoyancy fighting the controller.**
  - Decision: SeaHold at about 5x the voxel weight; density only on HullBody's Parts, with everything else Massless; no interiors below the waterline; no gameplay waves.
  - Proof: the HullRoot Y and AssemblyMass abort checks.
- **HIGH: a seated player takes network ownership.**
  - A Seat normally hands the assembly to its occupant, which would let the client move the ship.
  - Decision: `SetNetworkOwner(nil)` at spawn, after all 158 parts are unanchored and asserted, turns auto-ownership off. HelmService re-asserts it after every `Sit`, and `adoptPart` re-asserts it after runtime additions.
  - Proof: walkthrough steps 1 and 3.
- **HIGH: controls for phone and agent.**
  - Decision: persistent notch state from HUD buttons and keys. All world interaction goes through ProximityPrompts (E, tap, or ActionButton via `InputHoldBegin`/`InputHoldEnd`) with `RequiresLineOfSight = false`. There are no clicks on world parts.
  - The walkthrough targets only BaseParts and recomputed world points.
  - Fallback: if `InputHoldBegin` fails on Default-style prompts, the scripter sets `Style = Custom` and renders them through the same ActionButton.
- **MEDIUM: voxel part budget.**
  - Ships are 158 parts in M1 and 176 at M5 (42 in cycle 2).
  - Decisions:
    - 7 unions per ship;
    - union mode for static decor and for solid-rectangle floors (pending the Game Master's sign-off);
    - Persistent streaming for only 34 parts;
    - `OpenSeaMaxShips = 8` with Pier1-3, and a 303 reserve.
  - Lever held back: the HullDeck/HullSides re-author.
  - Every cycle budgets from the world-builder's `TOTAL PART COUNT`.
- **MEDIUM: union fallback.**
  - VoxelBuilder and `unionNamed` keep the parts and warn when `UnionAsync` fails. The fallback carries the same props and gets a PrimaryPart.
  - All code goes through `VoxelParts`, so a fallback Model still works.
  - The M1-M3 prompt holders are one-box Parts: Bollard, HelmPedestal, the ladders, Counter, Plinth, and CannonSeat [M2].
  - The M4 chest Base/Lid and the M2 Carriage/Barrel are unions that are rebuilt, never shipped as a fallback. The same holds for a Sloop fallback.
  - The world-builder reports every fallback.
- **MEDIUM: Box-collision unions.** A union collides as its bounding box.
  - Exact solid rectangles collide exactly as drawn: Deck, Floor, Quarterdeck, and the re-authored PilingPort/PilingStarboard.
  - For some near-box props the oversized box is accepted:
    - Capstan: invisible 1x2x1 corners on the deck beside it.
    - Boulder: a 1-stud rim at y 3..4 that a character can stand on.
    - Tower: unreachable.
    - Float: collides 5 wide around a 4-wide body, for ships only.
  - Unions whose box would cover a path do not collide: GangplankTrim, the hut Walls/Roof, the Lighthouse upper parts, RackFrame [M4].
  - Rails, QuarterdeckRails, QuarterdeckRamp and HullBody stay Parts.
  - The playtester raycasts every gangplank and walks it.
- **MEDIUM: pier scrape leaving a berth.**
  - A berthed hull runs about 130 studs beside the pier with 1 stud of clearance, and ships cannot reverse.
  - Decision: CourseService aims `NextGate*` up the lane (`Course.LaneExitZ`) until the cove mouth, and the walkthrough holds rudder centre to z 60.
  - A scrape slides the hull along the pier: the Drive force beats friction, and nothing is harmed.
- **MEDIUM: pathfinding onto an unanchored ship.** Decision: `BoardPrompt` on the berth bollard is a designed second path, and `ReturnButton` rescues stranded swimmers.
- **MEDIUM: agent steering latency.** Decision: gates 100 wide and 200 apart, half sail, and `NextGateRelDeg` published on the ship. Gates count in order, so a missed gate is recoverable.
- **MEDIUM: server authority.**
  - The client sends only command indexes.
  - The only teleport (`boardTo`) goes to a server attachment.
  - Every remote is rate-limited (E5), every M1 remote has an M1 client firer (R1), and no handler parameter carries a reward word (R3).
- **MEDIUM: streaming.**
  - Own ships are PersistentPerPlayer, with the mode set before parenting. The Shore and the Lighthouse are Persistent. Buoys and flags are Atomic.
  - Every client script uses tag signals and `WaitForChild` before its first use of a part.
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.**
  - Universe 10767863521 is confirmed in step 0d.
  - A ReplicatedFirst loading screen covers the teleport, and graduated players skip the harbor bounce.
- **MEDIUM [M5]: rage from stealing.** The rage budget holds:
  - only unbanked cargo can be taken: at sea, from online victims, outside safe zones, and never from Protected players;
  - a 25% salvage share, a 5-min shield and a 3-min revenge marker;
  - a low payout for robbing low-renown ships;
  - banking at every outpost, with the lid beat played only after the write lands.
- **HIGH if violated [M4/M5]: cargo duplication.**
  - Cargo lives only in server memory, with one holder per item, and banking is the only write. Chest Models are visuals of that holder, never data.
  - The kits' "victim left mid-carry" dupe cannot happen here, because there is nothing in the victim's save to fail to remove.
- **LOW: harbor lanes.**
  - Berth3's rudder sits 11 studs ahead of Berth1's bowsprit tip (the hulls are 26 apart). Ships cannot reverse, and turning in place swings the stern into the pier.
  - So with 3 or more players in one harbor server, the Berth3/4 ships must sail out first.
  - The harbor is solo in live play (reserved servers), so this only affects Studio multi-client tests. ShipRegistry fills berths 1, 2, 3, 4 in order.
- **LOW: hut shell.** The Walls and Roof unions are visual only, and the 3 invisible colliders carry the collision. The playtester checks both.
- **LOW: z-fighting.**
  - The pier/beach joint uses BeachUnderPier (top 3), and the jetty/isle joint uses IsleUnderJetty.
  - The ledges end where ShoreStep3 begins, and the gangplank ends at the hull line.
  - Every other overlap hides its top face inside rock or sand, or matches the colour of the face it overlaps.
- **LOW: exceptions to pure voxel.** All are named in the voxel build rules, including the AimMotor [M2] and LidMotor [M4] rotations and the BillboardGui markers.
- **LOW [M3]: DataStore in Studio.** Resolve the store lazily inside a `pcall`, with an in-memory fallback.
- **LOW [M6]: C1 blocks product id 0.** Build no purchase paths until real products exist.

## Mobile Checklist
- [x] every action has a touch path: HUD buttons, tap prompts, ActionButton, the jump button to leave the helm, ReturnButton, and shore steps with 1-stud risers out of the sea
- [x] UI is Scale-based; every button is at least 0.12 of screen height (about 47 pt), clear of the thumbstick and jump zones
- [x] parts under budget: M1 is 153 in Workspace in Edit (slice 250) and 785 at the 4-berth harbor peak; the full game is 2800 including a 303 reserve, under the 3000 hard limit, with 0 generated meshes

## WAITING ON AIDEN
- None

Still open in state.json from cycle 2 and unchanged; do not add them again:
- #6 and #7 (questionnaire) and #8 (pricing).
- #9 (studio_ui). Its 16 players / 8 ships still holds: Pier1-3 give 8 berths, and 8 ships fit the budget. It drops to 6 ships only if the Game Master overrules the floor unions.

Aiden may mark these resolved:
- #5: the task says universe 10767863521 exists. The Game Master confirms it in Build Order step 0d and records it in `state.json.game`.
- #10: voxel models are built from Parts in code, so no upload key is needed.

Sources: [Roblox games API (Pirate Mayhem, Ship., Steal An Egg, Arcane Odyssey)](https://games.roblox.com/v1/games?universeIds=7820099744,10134991876,10563114921,1180269832), [Pirate Mayhem](https://www.roblox.com/games/110823256031006/Pirate-Mayhem), [Ship. [AGE OF STEEL]](https://www.roblox.com/games/72782079601798/Ship). Carried from cycle 2: [rblxdb chart](https://rblxdb.com/best-roblox-games), [Steal a Boat](https://www.roblox.com/games/128119503983854/UPD-Steal-a-Boat), [Pirate Simulator](https://www.roblox.com/games/1405116413/Pirate-Simulator), [Pirate Legends](https://www.roblox.com/games/8811261919/Pirate-Legends), [Build A Boat For Treasure (Rolimon's)](https://www.rolimons.com/game/537413528), [Tradelands](https://www.roblox.com/games/198116126/Tradelands), [Characters on Moving Platforms](https://devforum.roblox.com/t/characters-on-moving-platforms-now-live/183385).

Files read:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md (the cycle-2 document)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\scripts\AgentControl.luau
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\decisions.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\README.md
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\lib\VoxelBuilder.luau
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\src\hold-fast\ (Sloop.mjs, palette.mjs, PierSection.mjs, HarbormasterHut.mjs, Lighthouse.mjs, Bollard.mjs, LampPost.mjs, Buoy.mjs, chest.mjs)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\models\hold-fast\Crate.json

ARCHITECTURE COMPLETE