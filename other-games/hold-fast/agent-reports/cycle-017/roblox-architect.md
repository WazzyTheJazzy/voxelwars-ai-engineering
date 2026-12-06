=== CYCLE 17 PATCHES ===

### P1 — Header echo (cycle 17)
<<<<<<< FIND
Cycle: 16 | Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-016/roblox-architect.md
=======
Cycle: 17 | Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-017/roblox-architect.md
>>>>>>> REPLACE

### P2 — Header task paragraph (cycle 17 summary)
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE C feature "M5b2 Party routing" (cycle 16), inside TYPE B "M5 Open Sea". This revision makes party routing build-ready
=======
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5c Steal" (cycle 17), plus bug #55's fix. This revision makes the steal layer build-ready as slice **M5c1**. It is written against mirror 16a (45 scripts, 11 remotes), which was staged as v196 on 2026-10-07 (roblox-publisher verify: IDENTICAL). The schema baseline is v2 36631f4f719c5d56.

M5c1 stays dark on live servers. Every steal surface binds only when `ShipRegistry.serverMode() == "OpenSea"`, and every live server is a Harbor while `Balance.Server.OpenSeaEnabled` is false. So on a Harbor server:
- no StealPrompt or StealPoint exists;
- no PvP hit can land;
- every M4 cargo and bank path writes exactly what it writes today.

Shield and Protected live in StealService's memory, never in attributes, so no new attribute exists in any mode.

M5c1 adds these:
- the pure `StealRules` and the new `StealService`;
- in CargoService: `grabFromRack` (with the reclaim rule), `canGrab`, the single let-go placement `releaseStolen` (it re-anchors a floated chest's stow point), the personal flag, CargoValue at the thief's payout, and a Studio-only synthetic carry;
- in ShipRegistry: `releasePart`, `inSafeZoneGrown`, and the Studio-only `devSpawnRival`/`devDespawnRival`;
- in BankService: `salvage`, `endProtection` and `isBusy`, and the split credit with the open-sea protected-voyage decrement;
- HullService rules 2-3, behind a PvP decider that runs only on open-sea servers (no sink credit);
- `BoardingService.standingOn`;
- `economyChanged` now covers `stats.protectedVoyagesLeft`;
- the HudController NotOwnShip filter, and the fix for bug #55: on open-sea servers only, the nearest of your hatch-ashore, bail, repair and cannon prompts wins (client only, no template change);
- Balance rows `Steal`, `NewPlayer` and Dev, and Messages 37-43;
- DevHooks SpawnRival, RaidMe, RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal and StealRay.

Moved to slice **M5c2**: the splash, the RivalCarrier dummy, every new client GUI (chase marker, splash button, shield badge), and the owner-only delivery of the shield and Protected state.

Counts: 0 parts, 2 new scripts (47 total), 0 new remotes (11), no schema change. The decisions are in the changelog section "Cycle 17 (M5c Steal, TYPE B)".

Cycle 16's revision: TYPE C feature "M5b2 Party routing" (cycle 16), inside TYPE B "M5 Open Sea". That revision made party routing build-ready
>>>>>>> REPLACE

### P3 — Changelog list
<<<<<<< FIND
M5b Harbors and friends (cycle 15) and M5b2 Party routing (cycle 16) are in the changelog.
=======
M5b Harbors and friends (cycle 15), M5b2 Party routing (cycle 16) and M5c1 Steal (cycle 17) are in the changelog.
>>>>>>> REPLACE

### P4 — Task type
<<<<<<< FIND
Task type: C-SYSTEMIC | Genre:
=======
Task type: B | Genre:
>>>>>>> REPLACE

### P5 — Slice line replaces the Feature line
<<<<<<< FIND
Feature: M5b2 Party routing (cycle 16; inside TYPE B "M5 Open Sea"; code, config and docs only, no world change)
=======
Slice: M5c1 Steal (cycle 17; TYPE B "M5 Open Sea"; code, config and docs only, no world or template change; dark on live servers)
>>>>>>> REPLACE

### P6 — Originality source (brief TYPE B re-check)
<<<<<<< FIND
Originality source: carried from cycle 15. Cycle 16 (M5b2) is party routing, and it is dark on live servers.
=======
Originality source: online. Cycle 17 ran the brief TYPE B re-check on 2026-10-07 (a web search plus the Cargo Pirates game page) and adds one row: Cargo Pirates [BETA], a team round game. M5c1 builds the steal layer that the hook has always named, it is dark on live servers, and it changes no title, icon, keyword or zone layout. Earlier sources: carried from cycle 15. Cycle 16 (M5b2) is party routing, and it is dark on live servers.
>>>>>>> REPLACE

### P7 — PART BUDGET marker
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 15; D0 parts=306). Cycle 16 (M5b2) adds 0 parts in Workspace and 0 in ServerStorage, and the reserve stays at 208.
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 16; D0 parts=306). Cycle 17 (M5c1) adds 0 parts in Workspace and 0 in ServerStorage. The StealPoint Attachment and the StealPrompt exist at run time on open-sea servers only and are 0 parts. Studio-only DevHooks rivals add 179 + 4 parts at run time, one rival at a time, in drills only. The reserve stays at 208. Cycle 16 (M5b2) added 0 parts in Workspace and 0 in ServerStorage.
>>>>>>> REPLACE

### P8 — Game Master notes: cycle 17
<<<<<<< FIND
  - **At step 8** the Game Master annotates #35 (the live script is aligned and L9 is written) and #34.
=======
  - **At step 8** the Game Master annotates #35 (the live script is aligned and L9 is written) and #34.
- **Cycle 17 (M5c1 Steal)** (Build Order, "M5c Steal (cycle 17)"):
  - **Stage.** v196 (cycle 16) is the current stage. Cycle 17 is staged by a new Path B publish, which roblox-publisher asks for at step 8.
  - **World.** 0 parts anywhere. The Sloop template does not change, so the world-builder is not called.
  - **Scripts.** 47 in total:
    - 2 new: StealRules and StealService;
    - 10 changed: Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main and HudController;
    - PlayerSchema is byte-identical.
  - **Remotes and data.** Still 11 remotes and no schema change. Every new saved write goes to an existing v2 field.
  - **The Game Master:**
    - runs D0, S1 and S2 in Edit;
    - runs sessions H (Harbor parity), S (thief), V (victim), P (PvP) and N (bug #55);
    - during Play only, moves `HarborCove.HarborSafeZone` in the Server datamodel, as cycle 14's O5 did, and writes one Client-local `WaterLevel` attribute in N5.
  - **computer-player** runs three calls:
    - call H: the unseeded M1 + Fight regression in Harbor mode;
    - call T: Part A of the Treasure walkthrough, in Harbor mode;
    - call S: "Steal walkthrough (M5c1, cycle 17)".
  - **At step 8** the Game Master moves #55 to FIXED, replaces the M5c next_planned row with M5c2, and annotates #7 and #6.
>>>>>>> REPLACE

### P9 — Changelog section for cycle 17
<<<<<<< FIND
## Cycle 16 (M5b2 Party routing, TYPE C)
=======
## Cycle 17 (M5c Steal, TYPE B)
This is the fourth slice of M5 "Open Sea". M5b2 passed the quality gate in cycle 16 and is staged as v196. Mirror 16a (45 scripts, 11 remotes) is identical to v196. The slice comes from next_planned[0], the M5c row, plus bug #55.

**Sources.** Four surveys were checked against this document, mirror 16a, luau-notes and the Roblox docs:
- the spec against the as-built code;
- platform and testability;
- data, exploits and kid safety;
- experience and UI.

Then a verifier pass checked the draft. The architect has no Studio access, so Studio facts are marked "(survey read)" and step 0 measures each one again.

**Scope: M5c is split into two slices.**
- **M5c1 (this cycle).** Every part can be proven with solo local Play, Studio-only DevHooks rivals, pure tables, the helpers and computer-player:
  - the grab, with its server checks and server-side hold timing;
  - the shield and the pair lock;
  - ship-level Protected, and the end of protection at a grab;
  - the let-go rule, from every path except the splash;
  - stow and bank of a stolen chest, the value split and salvage;
  - PvP hull rules 2-3, with no sink credit;
  - the NotOwnShip filter;
  - the Studio rivals;
  - bug #55.
- **M5c2 "Splash and chase" (the next slice, before M5d).** It does not fit in this cycle on top of M5c1: it needs a 12th remote, a new client script with a ui-designer pass, and an R15 carrier dummy. M5c2 holds:
  - `Crew_Splash` (rate limit first, then the OpenSea check);
  - the cargo-only splash search, which admits the Studio `RivalCarrier` dummy only through StealService's own table;
  - the `Splash.*` rows;
  - a client `StealView` LocalScript: the chase marker, the splash button, the 🛡 badge, and an "Ends your protection" hint. The chase uid and the shield and Protected state reach the owner only;
  - a PvP respawn grace.

  M5c1 proves the let-go rule fully without the splash.
- **What "crew" means until M5d:** the owner alone. `ownShip` is the crew test, and Protected reads the owner only.
- **What payoutPercent means until M5f:** `StealRules.tierOf` returns 0 for every real player, so between real players the percent is always 100. A Studio rival carries the tier given to `SpawnRival`, which proves the 25 row live in Studio. M5f will derive tiers from v2 stats, with no v3.

**The rules in brief.** These apply only on an open-sea server.
- **Who can grab:** a thief standing on another ship's deck, outside the safe zone grown by 40 studs. The thief holds "🧰 Grab" for 2 s at the aft edge of that ship's rack.
- **What the grab does:**
  - it takes the top non-personal chest;
  - it ends the thief's own protection;
  - it shields the victim ship for 300 s.
- **The pair lock** stops the same thief from robbing the same victim again for 900 s.
- **The chest is let go** back to the victim (onto the rack first, otherwise floating for the victim) on any of these:
  - the thief's death or reset;
  - a drop anywhere except the thief's own deck;
  - a landed cannon hit on the thief's own ship;
  - the thief leaving. Carried, racked and held stolen chests all go back.
- **Payouts:** a stolen chest that the thief stows and banks pays the thief `v × (100 − 25) × p // 10000`. The victim's salvage is `v × 25 // 100`.
- **Taking your own chest back** is a reclaim. It is the grabber's own chest again, at full value.
- **Player cannon hits** land on player ships only:
  - on open-sea servers;
  - outside the grown safe zone;
  - when neither ship is Protected.

  A landed hit gives no sink credit.

**Decisions:**
- **One let-go placement.** `CargoService.releaseStolen` is the only code that places a chest that has `stolenFromUserId`.
  - The death watch calls it before the death rule, so a thief who resets on his own deck never keeps the chest.
  - `clear` calls it for carried, racked and held stolen chests, so the leave order never matters.
- **The grab moves the model out of the victim ship.** `ShipRegistry.releasePart` reparents it to `Workspace.Loot` in the grab frame. A sink, despawn or bank of the victim ship can then never destroy, hold or re-create it.
- **`originUserId` is SET at every grab** to the rack owner's key, and the stolen fields are re-stamped, so robbing a robber pays that robber the salvage.
  - **Reclaim** (verifier): when the grabber is the chest's own victim, the stolen fields clear at once. It is the grabber's own chest again, with no salvage and no robbery.
  - A return also clears every stolen field.
- **A floated stolen chest's stow point** (`pickupPos`) is re-anchored to the server-chosen float point (verifier). A victim who sailed on can still stow it. Ships move only on the server, so the anti-teleport rule holds.
- **Ending protection at a grab.**
  - The write goes through a fourth new writer, `BankService.endProtection`, before the chest moves and in the same frame.
  - It runs only after `CargoService.canGrab` confirms the grab will move a chest.
  - A thief whose session cannot write cannot grab.
  - `economyChanged` gains `stats.protectedVoyagesLeft`.
- **Shield and Protected stay in server memory** (StealService's tables), never in attributes (verifier).
  - An attribute would tell every client which ship was just robbed, and which players are new.
  - M5c2 decides how the owner's badge learns them, owner-only.
- **A Protected target takes no player hit,** in the same way that a Protected shooter's hit does nothing. Cycle 3's "the shooter's protection ends" is superseded.
- **PvP water.** PvP holes fill only to `Hull.PracticeWaterCap`, so only hull health sinks a player ship: 5 hits.
- **The StealPrompt exists only while the ship can be robbed,** so a shown prompt almost always succeeds.
  - It is created at run time on `RackBase.StealPoint`: RackBase-local (0, 0.5, 4), ship-local (0, 6, -16).
  - It is destroyed on every edge.
  - The stand point is ship-local (±3, 8, -13), 4.69 studs from StealPoint.
- **The server checks the hold itself** with `PromptButtonHoldBegan` and `PromptButtonHoldEnded`. The hold must have begun at least 0.8 × 2 s before Triggered, must not be stale, and must not have ended early.
- **The ray** runs from the thief's root, lifted `Steal.RayLiftStuds` 1.5, to StealPoint, with Include {victim ship}. The first hit must be RackBase. The lift clears the Capstan (verifier).
- **Bug #55: client nearest-wins.** On open-sea servers only, of your own ship's HoldHatch AshorePrompt, BailPrompt, RepairPrompts and four CannonPrompts, only the nearest allowed member within reach shows.
  - The engine's OnePerButton rule picks by camera direction, so neither a reach change nor a template move fixes it.
  - BailPrompt and RepairPrompt join the group because PvP hits can now flood a ship at sea next to the aft cannons (verifier).
  - Harbor servers are unchanged, because the rule is gated on ServerMode.
- **Studio rivals:**
  - One at a time: SpawnRival despawns the previous rival, and that rival's synthetic carry lets go.
  - SpawnRival refuses a spot where a colliding part fills the hull box (a pier), returning `refused blocked`.
  - Keys are ≤ -1001 and ships are named `Rival_<n>`, with the plate "Rival" and no names.
  - Rivals are registered in `_rivalShips`, so `release()` stays complete.
  - A synthetic victim is never "in the server": its let-go floats and it gets no salvage.
  - `HitOwn` runs the landed-hit let-go on your own ship. That is the only solo way to prove the real-carrier branch.
- **Money is whole percents.** `Steal.SalvagePercent` 25 and `LowTargetPayoutPercent` 25 replace the float rows. With integer floor division, thief + salvage ≤ value.

**The live-safety contract.** The reviewer proves every point (Build Order "M5c Steal", step 3).
1. **StealService.init** returns after its config asserts unless `serverMode() == "OpenSea"`. On a Harbor server it creates no attachment, prompt, listener, Heartbeat connection or PvP decider.
2. **HullService.** The new first branch of applyHit requires `serverMode() == "OpenSea"`. On a Harbor server the next branch, `elseif shooter ~= nil`, is the M2 text unchanged. With no decider set, no PvP hit lands (fail closed).
3. **CargoService.** Every new branch is keyed on `item.stolenFromUserId ~= nil`.
   - Only `stampStolen` sets that field. Only `grabFromRack` (reached from StealService, OpenSea only) and the Studio-only `devSynthGrab` call `stampStolen`.
   - These functions are byte-identical: onPickup, stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank and hasAny.
   - Only `stealableItem` and `canGrab` read the personal flag.
   - Session H's H3 and H4 prove that the leave and the gift behave as before.
4. **BankService.** On a Harbor rack:
   - `bankSplit` gives ownCount = #items, ownPayout = the M4 sum, stolen 0 and robberies 0;
   - `openSea` is false;
   - the update writes exactly the four M4 fields.

   Session H's H2 and H4 PeekStore deltas prove it.
5. **ShipRegistry.** Only `devSpawnRival` fills `_rivalShips`; it errors outside Studio and refuses outside OpenSea. `release()` is otherwise byte-identical.
6. **Main.** The leave adds `StealService.clear`, which is two table writes. The DevHooks branch is Studio only.
7. **HudController.** The NotOwnShip attribute exists only on runtime StealPrompts (OpenSea). The exclusive rule computes no winner unless ServerMode is "OpenSea".
8. **PlayerData.** `protectedVoyagesLeft` changes only in endProtection (the grab) and in OpenSea credits, so Harbor save timing is unchanged. The seed fields and the Session view are Studio only.
9. **Template and world.** The Sloop template and the world are untouched. D0 in Edit still reads `prompts=29`. No ship attribute is added in any mode.

**Player data.** PlayerSchema and the stored record do not change: there is no SCHEMA_VERSION 3, no migration, and PlayerSchema.luau is byte-identical. v2 already holds `stats.robberies`, `timesRobbed` and `protectedVoyagesLeft`. Every new write goes through BankService and `PlayerData.update`:

| Writer | When | Writes |
|---|---|---|
| `endProtection` | the grab | `protectedVoyagesLeft = 0` |
| `credit` | an OpenSea bank with at least one own chest | `protectedVoyagesLeft − 1` |
| `credit` | a bank of stolen chests | `doubloons`, `stats.robberies` |
| `salvage` | after the thief's bank | the victim's `doubloons`, `stats.timesRobbed` |

**Value conservation and no dupe, case by case.** Every move happens in one frame with no yield, and every item has exactly one holder.
- **Grab:**
  - the item leaves the victim's rack list and the victim ship (releasePart), and becomes the thief's carry;
  - the only profile write is the thief's protection, and it is made only after canGrab;
  - a sink or despawn of the victim ship can no longer hold or destroy it;
  - a reclaim makes it the grabber's own chest.
- **Let go back:** carried → the victim's rack (stowInto), with the stolen fields cleared.
- **Let go float:** carried → floating for the victim (ForUserId = the victim) for 180 s, with its stow point at the float. Only the victim can pick it up.
- **Stow:** carried → the thief's rack, still stolen.
- **Bank:**
  - `credit` commits first; then `takeForBank` removes the items from `_items` in the same frame;
  - then salvage runs once per stolen chest, for each victim who is in the server and writable;
  - thief + salvage ≤ value (the S1 conserve rows);
  - a refused salvage is lost, never retried.
- **Salvage:** an additive write to the victim's own profile, on the server that holds the session. It is never retried, so it is never paid twice.
- **Leave:**
  - the thief: `clear` lets go every carried, racked or held stolen chest before destroying the thief's own;
  - the victim: `clear` destroys only the victim's own rack, held list and floats. A chest that someone else carries or racks is not in any of the victim's lists.
- **Sink:**
  - the victim: the grabbed chest has already left the list, so the restore cannot re-create it;
  - the thief: his rack, stolen chests included with their fields, is held as data and restored once.
- **Death:**
  - the thief: releaseStolen runs before the death rule;
  - the victim: no effect on the stolen chest.
- **Rejoin (DevHooks):** the same as a leave.
- **Studio RivalBank:** the item leaves `_items` before the victim's salvage.

**Counts:**
- Parts: 0.
- Scripts: 47 (+2), with 10 changed.
- Remotes: 11.
- Content: Messages 37-43.
- Balance: the `Steal` table, the `NewPlayer` table, `RemoteCooldowns.StealPrompt` and 7 Dev rows.

**Proof:**
- in Edit: D0, S1 (the pure StealRules table) and S2 (config and toast widths);
- sessions H, S, V, P and N;
- computer-player calls H, T and S;
- mirror-gate with no S0-S3 and no R1-R3;
- PlayerSchema byte-identical.

Only L14 of Aiden's M5g live script proves a real two-client steal. It is never quality-gate evidence.

## Cycle 16 (M5b2 Party routing, TYPE C)
>>>>>>> REPLACE

### P10 — Protected shooters (superseded)
<<<<<<< FIND
  - **Protected shooters.** Cycle 2's "not a Protected shooter against players" is clarified. The server cannot know the target at Fire time, so protection is resolved when the ball hits: no damage to a player ship, and the shooter's protection ends.
=======
  - **Protected shooters.** Cycle 2's "not a Protected shooter against players" is clarified. The server cannot know the target at Fire time, so protection is resolved when the ball hits: no damage to a player ship. [cycle 17: superseded in part. The shooter's protection stays; only a grab ends it early. A Protected target takes no player hit either (Steal rules).]
>>>>>>> REPLACE

### P11 — Originality table row
<<<<<<< FIND
| A solo harbor and a buoy course, then isles and outposts, not team harbor plots |
=======
| A solo harbor and a buoy course, then isles and outposts, not team harbor plots |
| Cargo Pirates [BETA] (web search and game page 2026-10-07; no visit count shown) | Teams sail ships to a central island for cargo, steal cargo and sword-fight, and race to 10,000 doubloons per round | No teams, rounds, swords or guns. A permanent personal base ship; one chest per shield; banked doubloons are never lost; a stolen chest returns to its owner when let go | No "Pirates" and no "BETA" combat wording. Our icon shows one voxel sloop with racked chests | A solo harbor, a buoy course, an isle and outposts with banks, not one central cargo island per round |
>>>>>>> REPLACE

### P12 — Originality verdict
<<<<<<< FIND
The cycle-15 re-check adds Navy Tycoon, a team fleet tycoon. The verdict stands: our base is one ship, and M5b's routing is invisible to a live player until M5g.
=======
The cycle-15 re-check adds Navy Tycoon, a team fleet tycoon. The verdict stands: our base is one ship, and M5b's routing is invisible to a live player until M5g. The cycle-17 re-check adds Cargo Pirates, a team round cargo game. The verdict stands: our loop is personal and persistent (bank to keep, a rage-capped steal), and its metadata and place structure share nothing with ours.
>>>>>>> REPLACE

### P13 — Content Label: M5c1 lines
<<<<<<< FIND
    - a player's ball still damages only an AI ship, so an open-sea shot hits only the map.
  - The splash is decided: cargo-only, with no avatar push (M5c; Data Flow, Crew_Splash).
=======
    - a player's ball still damages only an AI ship, so an open-sea shot hits only the map.
  - [cycle 17, M5c1; dark until M5g] On an open-sea server, a player's ball may damage another player's ship. It never touches an avatar.
    - It lands only outside every SafeZone grown by 40 studs, and only when neither ship is Protected.
    - It gives no sink credit, no score and no toast naming anyone.
    - Questionnaire gate #7 (ships only) must be answered before M5g.
    - The grab is a hold prompt on a rack. A stolen chest is let go back, never fought for.
    - Toasts name nobody. Robbery counts are never shown: no leaderstat, attribute or board.
  - The splash is decided: cargo-only, with no avatar push. It moves to M5c2 (Data Flow, Crew_Splash).
>>>>>>> REPLACE

### P14 — Service tree: ShipRegistry
<<<<<<< FIND
inSafeZone and devState; releasePart [M5c; specified in cycle 11]
=======
inSafeZone and devState; [cycle 17, M5c1] releasePart, inSafeZoneGrown and the Studio-only devSpawnRival/devDespawnRival (_rivalShips)
>>>>>>> REPLACE

### P15 — Service tree: CargoService
<<<<<<< FIND
the gift stow (stowGift), [cycle 12] the chart stow (stowChart, countRackItems); writes Carrying, CargoCount, CargoValue
=======
the gift stow (stowGift), [cycle 12] the chart stow (stowChart, countRackItems); [cycle 17, M5c1] stolen fields and the personal flag, stealableItem, canGrab, grabFromRack (with the reclaim), releaseStolen (the one let-go placement), letGoFromShip, the Studio synthetic carry; writes Carrying, CargoCount, CargoValue
>>>>>>> REPLACE

### P16 — Service tree: BankService
<<<<<<< FIND
[cycle 12] the chart grant (grantChart: dailyClaims.Chart); the lid pop
=======
[cycle 12] the chart grant (grantChart: dailyClaims.Chart); the lid pop; [cycle 17, M5c1] the split credit (StealRules.bankSplit, the OpenSea protected-voyage decrement), salvage, endProtection, isBusy
>>>>>>> REPLACE

### P17 — Service tree: HullService and BoardingService
<<<<<<< FIND
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking
=======
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking; [cycle 17] rules 2-3 through StealService's PvP decider (OpenSea only)
>>>>>>> REPLACE

<<<<<<< FIND
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship; [M4] MooredAt/LandingInRange, AshorePrompt, the IsleLanding BoardPrompt, the harbor-moored berth board
=======
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship; [M4] MooredAt/LandingInRange, AshorePrompt, the IsleLanding BoardPrompt, the harbor-moored berth board; [cycle 17] standingOn (no grace, no record)
>>>>>>> REPLACE

### P18 — Service tree: StealRules and StealService
<<<<<<< FIND
    StealRules              (ModuleScript) [M5c]  pure steal and combat rules
    CrewService             (ModuleScript) [M5d]  crews, invites, CrewShipId
    StealService            (ModuleScript) [M5c]  steal rules, softeners, splash
=======
    StealRules              (ModuleScript) [cycle 17, M5c1]  pure: grabRefusal, holdOk, hitAllowed, shipOpen, isProtected, payoutPercent, thiefPayout, salvageOf, bankSplit, tierOf (0 until M5f)
    CrewService             (ModuleScript) [M5d]  crews, invites, CrewShipId
    StealService            (ModuleScript) [cycle 17, M5c1]  OpenSea only: the runtime StealPrompt on RackBase.StealPoint, the grab checks and server hold timing, the shield and Protected (server memory), the pair lock, the PvP decider, the let-go on a landed hit; Studio-only DevHooks rivals; [M5c2] the splash
>>>>>>> REPLACE

### P19 — Service tree: Crew_Splash moves to M5c2
<<<<<<< FIND
    Crew_Splash             (RemoteEvent) [M5c]
=======
    Crew_Splash             (RemoteEvent) [M5c2]  not created in cycle 17 (R1: created in the same build as its handler)
>>>>>>> REPLACE

### P20 — releasePart spec (built, returns a boolean)
<<<<<<< FIND
    1. `assert(workspace:FindFirstChild("Loot"), ...)`;
    2. return unless `inst:IsDescendantOf(ship)`;
=======
    1. [cycle 17] return false when `Workspace.Loot` is missing (no assert: a grab must never throw);
    2. return false unless `inst:IsDescendantOf(ship)`;
>>>>>>> REPLACE

<<<<<<< FIND
    5. the caller unanchors and welds, or anchors, in the same frame. releasePart never anchors.
  - When it is built, the header comment at ShipRegistry.luau:7-8 changes to "[M5] releasePart".
=======
    5. the caller unanchors and welds, or anchors, in the same frame. releasePart never anchors;
    6. [cycle 17] return true.
  - Built in cycle 17 (Script Modifications, "Cycle 17", ShipRegistry). The header comment changes to "[cycle 17, M5c1] releasePart …".
>>>>>>> REPLACE

### P21 — HullService rules 2-3 (doc)
<<<<<<< FIND
  2. inside a SafeZone [M5c] → false. Cycle 14 keeps it a comment: no player ball can hit a player ship before M5c;
  3. a player's ball (shooter is a Player) → false unless `ship:GetAttribute("OwnerUserId") == 0`, an AI ship (until M5's rules);
=======
  2. [cycle 17, M5c1] On open-sea servers only, a player's ball on a player ship lands only when StealService's decider allows it (`StealRules.hitAllowed`). All of these must hold:
     - the target HullRoot is outside every SafeZone grown by `Steal.SafeZoneMarginStuds`;
     - the shooter is not Protected (a shooter who left counts as Protected);
     - the target is not Protected.

     With no decider set, the hit refuses. Harbor servers never enter this branch.
  3. otherwise, a player's ball (shooter is a Player) → false unless `ship:GetAttribute("OwnerUserId") == 0`, an AI ship (the M2 rule, unchanged on Harbor servers);
>>>>>>> REPLACE

### P22 — Scripts Detail: StealService
<<<<<<< FIND
- **StealService** [M5c] applies the Steal rules below. It is keyed by a thief key: a Player, or, in Studio only, a synthetic negative id that only DevHooks can reach. The pure `StealRules` module holds the decisions. `ShipRegistry.releasePart` and `CargoService.grabFromRack` are built with it.
=======
- **StealService** [cycle 17, M5c1] applies the Steal rules below, on open-sea servers only.
  - A real thief is a Player.
  - In Studio only, a synthetic thief is a rival's negative owner key that only DevHooks reach. Its carry lives in CargoService's `_synthCarried`, never in `_carried`.
  - The pure `StealRules` module holds every decision.
  - The shield and Protected state live in StealService's memory.
  - `ShipRegistry.releasePart` and `CargoService.grabFromRack` are built with it.
  - The full code is in Script Modifications, "Cycle 17". The splash is M5c2.
>>>>>>> REPLACE

### P23 — Data Flow: Cargo_Drop let-go
<<<<<<< FIND
own deck: auto-stow (Stow's checks); the map: the chest sits on the ground; water: at sea level. Floating loot keeps its first `pickupPos`, is pickable only by its carrier in M4, and lives `Cargo.FloatingLootLifetimeSeconds` |
=======
own deck: auto-stow (Stow's checks); the map: the chest sits on the ground; water: at sea level. Floating loot keeps its first `pickupPos`, is pickable only by its carrier in M4, and lives `Cargo.FloatingLootLifetimeSeconds`. [cycle 17, M5c1] A stolen chest dropped anywhere but the thief's own deck lets go (`CargoService.releaseStolen`): back to the victim's rack, else it floats for the victim. Harbor never holds a stolen chest |
>>>>>>> REPLACE

### P24 — Data Flow: Crew_Splash row moves to M5c2
<<<<<<< FIND
| Crew_Splash [M5c] | RemoteEvent | client -> server | none |
=======
| Crew_Splash [M5c2; moved from M5c in cycle 17] | RemoteEvent | client -> server | none |
>>>>>>> REPLACE

### P25 — Data Flow: StealPrompt checks
<<<<<<< FIND
- M5c: `StealPrompt`
=======
- [cycle 17, M5c1] `StealPrompt`, on the runtime Attachment `RackBase.StealPoint` of every player ship on an open-sea server.
  - **Existence.** StealService creates the prompt only while `StealRules.shipOpen` holds and destroys it on every edge (`Steal.CheckHz` 4). `shipOpen` requires all of these:
    - not Sinking and not mid-bank;
    - not Protected and past the shield (server memory);
    - outside the grown zone;
    - a grabbable non-personal chest on the rack (`CargoService.canGrab`).
  - **Properties.**
    - ActionText "🧰 Grab", ObjectText "", key E;
    - HoldDuration `Steal.GrabHoldSeconds` 2;
    - MaxActivationDistance `Steal.PromptMaxDistance` 6;
    - RequiresLineOfSight false;
    - attributes `NotOwnShip = true` and `WhenEmptyHanded = true`;
    - never OwnerOnly.
  - **Hold record.** StealService records two events:
    - `PromptButtonHoldBegan`: the time, the prompt, and `BoardingService.standingOn` at that moment;
    - `PromptButtonHoldEnded`: the time.
  - **Triggered checks, in order, all silent:**
    1. `RateLimiter.allow(thief, "StealPrompt")` (1.6);
    2. the prompt is the ship's live StealPrompt;
    3. ServerMode is OpenSea;
    4. the character guard: alive, and SeatPart is nil;
    5. the thief is not carrying;
    6. not the thief's own ship: OwnerUserId ≠ thief.UserId and getOwner ≠ thief. This is the server side of NotOwnShip; crews come in M5d;
    7. the ship is not Sinking, and not mid-bank (`BankService.isBusy`);
    8. the ship is not Protected;
    9. `GetServerTimeNow()` is at or past the shield deadline;
    10. no pair lock for (thief, victim key);
    11. the target HullRoot and the thief's root are both outside every SafeZone grown by 40 on X and Z;
    12. the thief is standing on the target deck right now (`standingOn`: no grace, no record);
    13. the root, or its lead point, is within 6 + `Steal.ServerSlackStuds` 2 of StealPoint;
    14. the rack ray: from the root lifted `Steal.RayLiftStuds` 1.5 to StealPoint, extended 1 stud, with RaycastParams Include {target ship}. The first hit must be RackBase (rack chests are CanQuery false);
    15. the server hold: a HoldBegan record exists for this prompt, the thief was standing at began, the record is at least `Steal.HoldFraction` × 2 s old and at most 2 + `Steal.HoldGraceSeconds` old, and the hold did not end earlier than the fraction;
    16. `PlayerData.canWrite(thief)`;
    17. a grabbable non-personal rack chest (`CargoService.canGrab`).
  - **Commit, in one frame:**
    - `BankService.endProtection(thief)` when the thief is Protected; a false result refuses the grab;
    - `CargoService.grabFromRack(thief, ship, payoutPercent)`;
    - the shield deadline is set to `GetServerTimeNow() + 300` (server memory);
    - the pair lock is set for 900 s;
    - the prompt is destroyed;
    - `Ui_Notify` sends GrabbedChest to the thief and Raided to the victim. When the thief was Protected, ProtectionOver follows 4 s later.
>>>>>>> REPLACE

### P26 — Data Flow pushes: cycle 17
<<<<<<< FIND
  - later: `CrewShipId` [M5d]; `ChaseChestUid` / `ChaseUntil` and `ShieldUntil` [M5c]. From cycle 14 the revenge marker becomes a chest marker, and every timer attribute uses `workspace:GetServerTimeNow()`.
=======
  - Cycle 17 (M5c1) pushes:
    - `Ui_Notify` gains Raided, ChestBack, ChestFloating, Salvage, GrabbedChest, ChestSlipped and ProtectionOver (rows 37-43). No toast names a player.
    - No attribute is added. These stay in server memory, never in an attribute, a remote payload or a log:
      - the shield deadline and Protected, per ship (StealService);
      - the stolen fields: `stolenFromUserId`, `stolenFromShipId`, `payoutPercent` and `personal`.
  - Later pushes:
    - `CrewShipId` [M5d];
    - [M5c2] the chase uid, and the owner's own shield and Protected state, each delivered to that one player only. A replicated attribute would tell every client who was robbed and who is new.

    Every timer value uses `workspace:GetServerTimeNow()`.
>>>>>>> REPLACE

### P27 — Steal rules (rewritten to the as-built M5c1)
<<<<<<< FIND
**Steal rules [M5c]** (StealService with the pure StealRules, all server-side). Cycle 14 folds in the steal survey's decisions. The M5c cycle writes the remote and prompt rows.
- **Where:** OpenSea mode only.
  - Neither the target's HullRoot nor the thief stands inside a SafeZone grown by `Steal.SafeZoneMarginStuds`.
  - The target is not Protected, is past `ShieldUntil`, is not Sinking and is not mid-bank.
  - The thief is not in the victim's crew, and did not leave it within `Crew.LeaveGrabLockSeconds`.
- **Protection:** a ship is Protected while its captain and every crew member have `stats.protectedVoyagesLeft > 0`.
  - A protected voyage ends at each open-sea bank, inside BankService's credit mutator.
  - Only a grab ends protection early.
  - A Protected shooter's hit on a player ship does nothing, and protection stays. AI ships take hits normally.
- **Grab:** a `StealPrompt` hold (`Steal.GrabHoldSeconds`) on the victim's `RackBase`.
  - The thief must be aboard the victim's deck (the server's aboard test on that ship), with a clear server raycast to RackBase.
  - `CargoService.grabFromRack(thiefKey, victimShip)` moves the top non-personal item. It never reuses the pickup order.
    - The item records `stolenFromUserId`, `stolenFromShipId` and `payoutFactor` (stamped at the grab), and it still has one holder: the thief.
    - It keeps `originUserId` as the victim's, because the victim-only float and `CargoService.clear`'s floating sweep both key on it (CargoService.luau:329, :1012).
  - Its stow anchor `pickupPos` resets to the victim HullRoot's flat position. Ships move only on the server, so the anti-teleport rule holds.
  - The shield starts at the first successful grab: `ShieldUntil = workspace:GetServerTimeNow() + Steal.ShieldSeconds`. So a ship loses at most one chest per shield.
  - The victim's crew gets `Ui_Notify(Raided)`, with no player name. A gold chest marker shows over the carried chest for them while it is carried (`ChaseChestUid`, `ChaseUntil`). There is no marker on the thief's ship.
- **Let go:** a splash, a cannon hit on the carrier's ship, the thief's death or reset, or the thief leaving.
  - The chest goes back to the victim's rack if the victim is in the server with a ship and a free slot (`Ui_Notify(ChestBack)`).
  - Otherwise it floats, for the victim only.
  - Main's leave runs `StealService.letGo(player)` before `CargoService.clear`, so a leaving thief's stolen chest returns or floats and is never destroyed with the thief's own cargo.
  - A leaving victim's clear never touches a chest another player carries.
- **Sink:** a sink keeps the rack in every mode (the M4 hold and restore). Floating a sunk rack is a later, separately reviewed decision (`Steal.SinkFloatsCargo`, false).
- **Stow and bank by a different crew:** the item is `stolen`. Value is conserved:
  - the thief's bank pays `floor(value × (1 − Steal.SalvageShare) × payoutFactor)`. It credits doubloons and `stats.robberies` only, and adds nothing to voyagesBanked, valueBanked, chestsBanked, daily claims, charts or the protected-voyage count;
  - the victim, if in the server and writable, gets salvage of `floor(value × Steal.SalvageShare)` through `BankService.salvage`, which writes only doubloons and `stats.timesRobbed`;
  - salvage and robberies never feed a reward, a tier or a board.
- **Low-renown victim:** `payoutFactor` is `Steal.LowTargetPayoutFactor` when, at the grab, the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's. M5f re-tunes the gap.
- **Solo proof (M5c), both sides.** Studio-only DevHooks:
  - `SpawnRival(tier)`: a synthetic rival ship with an owner key below 0, a rack of 2 non-personal chests, and a renown tier for payoutFactor;
  - `RaidMe`: a synthetic thief grabs your top chest;
  - `RivalLetGo`;
  - `RivalBank`: the synthetic thief stows and banks what it carries;
  - `RivalCarrier`: a Studio-only R15 dummy character that carries the stolen chest, so a real splash can target it. The M5c cycle states how the splash search admits the dummy, in Studio only.

  A synthetic victim counts as "not in the server": no salvage and no rack return, so the chest floats.
  - **Thief side** (you rob SpawnRival):
    - you carry (`Carrying` true);
    - the rival ship's `ShieldUntil` is later than now;
    - you stow and bank, and PeekStore shows doubloons + `floor(value × (1 − SalvageShare) × payoutFactor)` and `stats.robberies` + 1.
  - **Victim side** (RaidMe):
    - `Ui_Notify` Raided, `ChaseChestUid`/`ChaseUntil` on you, and your ship's `ShieldUntil` set;
    - then either RivalLetGo gives ChestBack, restores your `CargoCount` and puts the chest back on the rack;
    - or RivalBank makes PeekStore show your doubloons + `floor(value × SalvageShare)` and `stats.timesRobbed` + 1;
    - a splash on RivalCarrier pops the chest out.
  - A real two-client run is Aiden's live gate and never quality-gate evidence.
- **Never stealable:**
  - ships, slots, cosmetics, Robux items, doubloons and progression, none of which are cargo;
  - personal chests. The Gift and Chart chests are marked `personal` at placeOnRack, because a claimed daily reward must never be lost.
=======
**Steal rules [M5c]** (StealService with the pure StealRules, all server-side). Cycle 14 folded in the steal survey's decisions. Cycle 17 builds them as M5c1, and the splash and chase follow as M5c2. The code is in Script Modifications, "Cycle 17".
- **Where:** open-sea servers only (`ShipRegistry.serverMode()`). Every live server is a Harbor until M5g. A grab needs all of these:
  - Neither the target's HullRoot nor the thief's root is inside a SafeZone grown by `Steal.SafeZoneMarginStuds` (40) on X and Z (`ShipRegistry.inSafeZoneGrown`; Y keeps the box).
  - The target is not Protected, is past its shield, is not Sinking, and is not mid-bank.
    - Mid-bank is `BankService.isBusy`. It is also impossible by geometry: every BankZone lies inside a SafeZone shrunk by 40. StealService checks this at boot; if it fails, it warns and steal stays off.
  - It is not the thief's own ship. From M5d: not the victim's crew, and not a player who left that crew within `Crew.LeaveGrabLockSeconds`. Until M5d, "crew" means the owner alone.
  - **Pair lock:** one thief never robs the same victim key again within `Steal.RepeatVictimLockSeconds` (900). The lock is server memory keyed by UserId, so a rejoin in the same server does not reset it.
- **Protection:** a ship is Protected while its owner has `stats.protectedVoyagesLeft > 0`. From M5d, its captain and every crew member must have it.
  - A ship is also Protected while the owner's session cannot write (Loading, Unsaved, handing off), so the rule fails closed.
  - StealService refreshes Protected per ship in server memory at `Steal.CheckHz`, OpenSea only. There is no attribute; M5c2 delivers it to the owner.
  - A Studio rival is never Protected. Any other ownerless ship always is.
  - A protected voyage ends at each open-sea bank that banks at least one own chest, inside BankService's credit mutator. The last one sends ProtectionOver, 4 s after the Banked toast.
  - Only a grab ends protection early. `BankService.endProtection` sets the count to 0 in the grab's frame, after `CargoService.canGrab` and before the chest moves. A thief whose session cannot write cannot grab.
  - A Protected shooter's hit on a player ship does nothing, and the shooter's protection stays.
  - A Protected target takes no player hit either (cycle 17).
  - AI ships take hits normally (Harbor only).
- **Grab:** a `StealPrompt` hold (`Steal.GrabHoldSeconds` 2) at the victim's `RackBase.StealPoint`.
  - StealPoint sits at RackBase-local (0, 0.5, 4): the rack's aft edge, top centre, which is ship-local (0, 6, -16).
  - The stand point is ship-local (±3, 8, -13): 4.69 studs away and clear of the Capstan.
  - The checks are listed in order under Data Flow, "StealPrompt".
  - `CargoService.grabFromRack(thief, victimShip, payoutPercent)` moves the top non-personal item: the highest occupied slot whose item is not personal.
    - It runs in one frame with no yield, and never reuses the pickup order.
    - The model leaves the victim ship (`ShipRegistry.releasePart` → `Workspace.Loot`), and the item leaves the victim's rack list, in the grab frame.
    - It stamps `stolenFromUserId` (the rack owner's key), `stolenFromShipId` and `payoutPercent`. It SETS `originUserId` to the rack owner's key and never keeps an earlier owner, so robbing a robber pays that robber the salvage.
    - **Reclaim:** when the chest was stolen from the grabber himself, the stolen fields clear at once. It is his own chest again: full value, no salvage, no robbery.
    - The stow anchor `pickupPos` resets to the victim HullRoot's flat position. Ships move only on the server, so the anti-teleport rule holds.
    - The item keeps one holder: the thief's hands.
  - The shield starts at the first successful grab: deadline = `workspace:GetServerTimeNow() + Steal.ShieldSeconds` (300), kept in server memory. A ship loses at most one chest per shield.
  - The thief gets GrabbedChest. The victim gets Raided, with no player name.
  - The chest marker and the splash are M5c2.
- **Let go:** `CargoService.releaseStolen` is the only code that places a chest that has `stolenFromUserId`. These paths call it:
  - the thief's death or reset: the death watch calls it before the death rule, so the chest is never stowed on the thief's own deck;
  - `Cargo_Drop` anywhere except the thief's own deck;
  - a landed hit on the carrier's own ship: StealService's `HullService.onHit` listener calls `CargoService.letGoFromShip`. The Studio-only `HitOwn` runs that same call;
  - the thief leaving: `CargoService.clear` covers carried, racked and held stolen chests;
  - a Studio rival's despawn, and `RivalLetGo`;
  - from M5c2, the splash.

  Where the chest goes:
  - back on the victim's rack, if the victim is in the server with a ship that is not Sinking and has a free slot (ChestBack);
  - otherwise it floats for the victim only (ChestFloating), at sea level, outboard of the hull it was let go over. A held chest floats outboard of the victim's hull. Its stow anchor moves to the float point;
  - a held chest whose victim has no ship is lost (LOW).

  Either way:
  - the stolen fields clear, and `originUserId` becomes the victim's;
  - a real carrier hears ChestSlipped.

  A leaving victim's clear never touches a chest that another player carries.
- **Stowed by the thief:** the chest stays stolen on the thief's rack until it is banked. A sink holds the chest with its fields and restores it, and the thief's leave sends it back to the victim.
- **Sink:**
  - A sink keeps the rack in every mode (the M4 hold and restore).
  - Floating a sunk rack is a later decision, reviewed separately. No Balance row exists until something reads it.
  - PvP holes fill only to `Hull.PracticeWaterCap`, so only hull health sinks a player ship: 5 hits at `Cannon.Damage` 20.
  - A PvP sink gives no sink credit, no PracticeHits and no ShipsSunk.
- **Bank:** an item is stolen when `stolenFromUserId ~= nil` and `~= banker.UserId` (crew from M5d). Value is conserved, using whole percents and floor division (`StealRules`):
  - the thief's bank pays `v × (100 − Steal.SalvagePercent) × payoutPercent // 10000` per stolen chest. It credits doubloons and `stats.robberies` (+1 per chest) only. Stolen chests add nothing to voyagesBanked, valueBanked, chestsBanked, daily claims, charts or the protected-voyage count;
  - after the items leave `_items` in the same frame, each victim who is in the server and writable gets `v × Steal.SalvagePercent // 100` through `BankService.salvage` (doubloons, and `stats.timesRobbed` +1). A synthetic victim gets none;
  - salvage and robberies never feed a reward, a tier or a board;
  - `CargoValue` counts a stolen chest at the thief's payout, so the HUD and the bank agree.
- **Payout percent:** `Steal.LowTargetPayoutPercent` (25) when, at the grab, the victim's tier is `Steal.LevelGapThreshold` (2) or more below the thief's; otherwise 100.
  - The percent is stamped on the item.
  - Until M5f, `StealRules.tierOf` returns 0 for every real player, so between real players the percent is always 100.
  - A Studio rival carries the tier given to SpawnRival.
  - M5f derives tiers from v2 stats (no v3) and re-tunes the gap.
- **Solo proof (M5c1), both sides.** Studio-only DevHooks (`StealService.dev`, open-sea servers only). Every op takes the player name first:
  - `SpawnRival(name, tier?, side?)`: one rival at a time; the previous one despawns.
    - It is a Sloop with owner key `Dev.RivalKeyBase − n` (−1001, −1002, …), named `Rival_<n>`, with the plate "Rival".
    - It spawns 40 studs abeam of your ship: on the port side for `side` "port", otherwise starboard.
    - Its rack holds Captain (slot 1) and Gilded (slot 2).
    - The tier is a whole number in −5..5.
    - It refuses a spot in the grown zone, or one where a colliding part fills the hull box;
  - `RaidMe(name)`: the rival's synthetic thief grabs your top non-personal chest, under every target-side rule. The chest is welded to the rival's deck;
  - `RivalLetGo(name)` and `RivalBank(name)`: the synthetic thief banks, and you get salvage;
  - `ShieldEnd(name, "own"|"rival")`;
  - `HitOwn(name)`: the landed-hit let-go, on your own ship;
  - the reads `Steal(name)` and `StealRay(name)`.

  A synthetic victim counts as "not in the server": no salvage and no rack return, so its chest floats. The let-go rule is proven without the splash. The RivalCarrier dummy comes with the splash in M5c2.
  - **Thief side:** sessions S and P, and computer-player call S.
  - **Victim side:** session V.
  - A real two-client run is Aiden's live gate (M5g live script, L14). It is never quality-gate evidence.
- **Never stealable:**
  - ships, slots, cosmetics, Robux items, doubloons and progression, none of which are cargo;
  - personal chests. The Gift and Chart chests are marked `personal` at placeOnRack (stowGift, stowChart), because a claimed daily reward must never be lost.
>>>>>>> REPLACE

### P28 — Config rows (M5c1 as built)
<<<<<<< FIND
| RemoteCooldowns.Crew_Splash [M5c] | number | 0.3 | RateLimiter (StealService) | |
| RemoteCooldowns.StealPrompt [M5c] | number | 1.6 | RateLimiter (StealService) | 0.8 × Steal.GrabHoldSeconds, as for the M2 and M4 holds |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5d] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds [M5c] | number | 2 / 0.25 / 300 | StealService, BankService | rage-budget softeners. Value is conserved: the thief banks value × (1 − SalvageShare) and the victim's salvage is value × SalvageShare. The shield starts at the first grab (cycle 14 decisions). RevengeMarkerSeconds is dropped: the chest marker lasts while the stolen chest is carried |
| Steal.SafeZoneMarginStuds / MaxChestsPerRaid / SinkFloatsCargo [M5c] | number / number / boolean | 40 / 1 / false | StealService, CargoService | a SafeZone grows by half a ship length for grab, splash and damage; one chest per shield; a sink keeps the rack (cycle 14) |
| Crew.LeaveGrabLockSeconds [M5d] | number | 180 | StealService, CrewService | no grab between a crew and a player who left it this recently (crew hopping) |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5c] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little. The factor is stamped at the grab; M5f re-tunes the gap |
| Splash.Range / ConeDeg / CooldownSeconds / TargetImmunitySeconds [M5c] | number | 10 / 60 / 4 / 4 | StealService | cargo-only: a carrier of a chest stolen from your crew ship lets it go. There is no avatar push (cycle 14 decision; KnockbackSpeed is dropped) |
| NewPlayer.ProtectedVoyages [M5c] | number | 3 | StealService, BankService | the first 3 open-sea banks are Protected voyages (the count drops inside BankService's credit mutator; M5c). Only a grab ends protection early. A Protected shooter's hit on a player ship does nothing. It must equal PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft (an M5c boot assert) |
=======
| RemoteCooldowns.Crew_Splash [M5c2] | number | 0.3 | RateLimiter (StealService) | not added in cycle 17 |
| RemoteCooldowns.StealPrompt [cycle 17, M5c1] | number | 1.6 | RateLimiter (StealService) | 0.8 × Steal.GrabHoldSeconds, as for the M2 and M4 holds. This is a rate limit only; the server hold check is Steal.HoldFraction |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5d] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / HoldFraction / HoldGraceSeconds [cycle 17] | number | 2 / 0.8 / 1.5 | StealService (StealRules.holdOk); the prompt's HoldDuration | A victim nearby has 2 s to react. Triggered counts only after a server-seen HoldBegan between 1.6 s and 3.5 s earlier that did not end early. An exploit can fire Triggered without holding |
| Steal.PromptMaxDistance / ServerSlackStuds / StealPointOffset / RayOvershootStuds / RayLiftStuds [cycle 17] | number / number / Vector3 / number / number | 6 / 2 / (0, 0.5, 4) / 1 / 1.5 | StealService | StealPoint sits at the rack's aft edge (RackBase-local). The stand point (±3, 8, -13) is 4.69 studs from it, so reach 6 works from the deck. The server allows 6 + 2, not Prompts.ServerSlackStuds 6. The rack ray starts 1.5 studs above the root, which clears the Capstan, and ends 1 stud inside RackBase |
| Steal.ShieldSeconds / RepeatVictimLockSeconds [cycle 17] | number | 300 / 900 | StealService | A ship loses at most one chest per shield, counted from the first grab. One thief never robs the same victim twice within 15 min. Both are server memory |
| Steal.SafeZoneMarginStuds [cycle 17] | number | 40 | StealService, ShipRegistry.inSafeZoneGrown | Half a ship length on X and Z: no grab and no PvP hit this close to a SafeZone. Every berth is more than 40 studs inside the apron (survey read) |
| Steal.SalvagePercent / LevelGapThreshold / LowTargetPayoutPercent [cycle 17] | number | 25 / 2 / 25 | StealRules (through CargoService, BankService, StealService) | Whole percents, so the floors are exact: the thief banks v × 75% × p%, and the victim's salvage is v × 25%. Robbing a newer player (tier gap 2 or more) pays p = 25. StealService asserts that the smallest chest pays at least 1 both ways (50 → 9 and 12). These replace SalvageShare and LowTargetPayoutFactor |
| Steal.ProtectionToastDelaySeconds / CheckHz [cycle 17] | number | 4 / 4 | StealService, BankService | ProtectionOver waits Ui.ToastSeconds + 1 behind GrabbedChest or Banked. The prompt, Protected and pair-lock refresh runs 4 times a second |
| Crew.LeaveGrabLockSeconds [M5d] | number | 180 | StealService, CrewService | no grab between a crew and a player who left it this recently (crew hopping) |
| Splash.Range / ConeDeg / CooldownSeconds / TargetImmunitySeconds [M5c2] | number | 10 / 60 / 4 / 4 | StealService | Cargo-only: a carrier of a chest stolen from your crew ship lets it go. There is no avatar push (cycle 14 decision; KnockbackSpeed is dropped). Not added in cycle 17 |
| NewPlayer.ProtectedVoyages [cycle 17] | number | 3 | StealService (boot assert) | The first 3 open-sea banks are Protected voyages; the count drops inside BankService's credit mutator. Only a grab ends protection early. It must equal PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft (StealService.init asserts this) |
| Dev.RivalKeyBase / RivalAbeamStuds / RivalHoldOffset / RivalMaxTier / RivalRackTypes / RivalClearanceSize / RivalClearanceOffset [cycle 17] | number / number / CFrame / number / {string} / Vector3 / CFrame | -1000 / 40 / CFrame.new(4, 5, -13) / 5 / {"Captain", "Gilded"} / (20, 12, 64) / CFrame.new(0, 4, 0) | ShipRegistry.devSpawnRival, StealService.dev, CargoService.devRivalRack/devSynthGrab | Studio only. Rival keys are -1001 and below (Studio test players are -1, -2, …). Spawning 40 studs abeam leaves 20 studs of water. A synthetic carry rests on the rival deck beside the Capstan. Rival racks hold 550. SpawnRival refuses when a colliding part fills the hull box at the spawn spot |
>>>>>>> REPLACE

### P29 — Messages rows 37-43
<<<<<<< FIND
      - ⛵ already renders (the VoyagePrompt uses it).
=======
      - ⛵ already renders (the VoyagePrompt uses it).
  37. Raided "A chest was taken from your ship 🧰" [cycle 17, M5c1] (StealService; the victim; names nobody).
  38. ChestBack "Your chest is back on your ship! 🧰" [cycle 17] (CargoService.releaseStolen; the victim).
  39. ChestFloating "Your chest is floating. Go get it! 🧰" [cycle 17] (releaseStolen; the victim).
  40. Salvage "+{arg} 🟡 salvage for your taken chest" [cycle 17] (BankService.salvage; arg = the salvage).
  41. GrabbedChest "Got one! Take it to your ship ⛵" [cycle 17] (StealService; the thief).
  42. ChestSlipped "The chest slipped away 🌊" [cycle 17] (releaseStolen; a real carrier, on any let-go).
  43. ProtectionOver "Your protection is over. Bank often! 🟡" [cycle 17] (StealService after a protected thief's grab, BankService after the last protected bank; each `Steal.ProtectionToastDelaySeconds` later, so it never overwrites GrabbedChest or Banked).
  - Rows 37-43 are appended, so every earlier index is unchanged.
    - Every glyph already renders: 🧰 🟡 ⛵ 🌊 (cycles 11 and 15). There is no ⚓, 👤 or 👥 (bug #57).
    - Step 0f measures each row at 14 px GothamBold against the Toast's 338 px (survey read: at most 243 px).
    - There is no timer, taunt or "robbed by".
>>>>>>> REPLACE

### P30 — Player Data: cycle 17
<<<<<<< FIND
## Player Data
- **[cycle 16, M5b2] No change.**
=======
## Player Data
- **[cycle 17, M5c1] No schema change, and I am sure.**
  - PlayerSchema.luau is byte-identical: no SCHEMA_VERSION 3 and no migration. v2 already holds `stats.robberies`, `stats.timesRobbed` and `stats.protectedVoyagesLeft`, and reconcile clamps them to whole numbers ≥ 0.
  - New writes (all through `PlayerData.update`, none yielding):

    | Writer | Writes |
    |---|---|
    | `BankService.endProtection` (the grab, after canGrab) | `protectedVoyagesLeft = 0` |
    | `BankService.credit`, an open-sea bank with an own chest | `protectedVoyagesLeft − 1` |
    | `BankService.credit`, stolen chests | `doubloons`, `stats.robberies` |
    | `BankService.salvage` | `doubloons`, `stats.timesRobbed` |

  - `economyChanged` gains `stats.protectedVoyagesLeft` (PlayerData.luau only). robberies and timesRobbed never change without doubloons changing, because the minimum payout is 9 and the minimum salvage is 12 (StealService's boot assert).
  - A reclaim writes nothing at the grab beyond the grabber's protection. It banks later as an own chest.
  - Studio only:
    - `SEED_STATS_FIELDS` gains protectedVoyagesLeft, robberies and timesRobbed. A DevHooks Rejoin seed merges onto the stored profile, so a seed sets a field only when it names it (seed GP);
    - the Session view shows the three fields.
  - The case list for value conservation and no dupe is in the changelog, "Cycle 17".
  - **Proof:**
    - `git diff --stat e5d5ed2 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing;
    - mirror-gate reports no S0-S3;
    - the PeekStore reads in sessions H, S and V.
- **[cycle 16, M5b2] No change.**
>>>>>>> REPLACE

### P31 — Hard rule: BankService writers
<<<<<<< FIND
      - It writes `dailyClaims.Chart` (grantChart, and its same-frame undo).
=======
      - It writes `dailyClaims.Chart` (grantChart, and its same-frame undo).
      - [cycle 17, M5c1] It writes these:
        - `stats.robberies` and the open-sea `stats.protectedVoyagesLeft − 1` (credit's split);
        - the victim's `doubloons` and `stats.timesRobbed` (`salvage`);
        - `stats.protectedVoyagesLeft = 0` (`endProtection`, the grab).
        - StealService never calls update.
>>>>>>> REPLACE

### P32 — Writer allowlist (M5c built)
<<<<<<< FIND
  - Later writers join the allowlist in their own slice, and that slice's reviewer greps them. In M5c:
    - `BankService.salvage` (doubloons and `stats.timesRobbed`);
    - the thief's bank (doubloons and `stats.robberies` only);
    - the protected-voyage decrement inside BankService's credit mutator.
    - Then `economyChanged` gains `stats.protectedVoyagesLeft`, in PlayerData.luau and never in PlayerSchema.luau.
=======
  - Later writers join the allowlist in their own slice, and that slice's reviewer greps them. In M5c (built in cycle 17, M5c1):
    - `BankService.salvage` (doubloons and `stats.timesRobbed`);
    - the thief's bank, inside credit (doubloons and `stats.robberies` only);
    - the protected-voyage decrement inside BankService's credit mutator (open-sea servers only);
    - `BankService.endProtection` (`stats.protectedVoyagesLeft = 0`, at the grab). This fourth writer was found by the cycle-17 survey.
    - `economyChanged` gains `stats.protectedVoyagesLeft`, in PlayerData.luau and never in PlayerSchema.luau.
>>>>>>> REPLACE

### P33 — World: the apron re-proof for PvP damage
<<<<<<< FIND
M5c adds that damage, so M5c re-proves this or widens the sides of the apron.
=======
M5c adds that damage. [cycle 17] It is re-proved without widening the apron. Rule 2 tests the target's HullRoot against every SafeZone grown by 40, and every berth lies more than 40 studs inside the apron (survey read: all eight bollards). So a berth ship takes no player hit, wherever the shooter sits. A ball can still visibly splash in the harbor; that is accepted (Risk Areas).
>>>>>>> REPLACE

### P34 — Tags: SafeZone row
<<<<<<< FIND
From M5c: no steal, no splash and no player-ship damage inside | world-builder |
=======
From M5c (cycle 17), inside the zone grown by Steal.SafeZoneMarginStuds 40 on X and Z (ShipRegistry.inSafeZoneGrown): no grab and no player-ship damage; no splash from M5c2. StealService checks at boot that every BankZone lies inside a SafeZone shrunk by 40 | world-builder |
>>>>>>> REPLACE

### P35 — Prompt attributes: NotOwnShip
<<<<<<< FIND
It is never set on StealPrompt, PickupPrompt, ShipwrightPrompt or the IsleLanding BoardPrompt (a world prompt, filtered by `WhenMooredAt`).
=======
It is never set on StealPrompt, PickupPrompt, ShipwrightPrompt or the IsleLanding BoardPrompt (a world prompt, filtered by `WhenMooredAt`).
- [cycle 17] The runtime StealPrompt carries `NotOwnShip: boolean = true` and `WhenEmptyHanded: boolean = true`. StealService creates it on open-sea servers only; it is never in the template.
- No ship attribute and no tag is added. The shield deadline and Protected stay in StealService's memory.
- Studio rivals are `Rival_<n>` Models with the Ship tag and a negative OwnerUserId.
>>>>>>> REPLACE

### P36 — Signature Moment 3 (the raid, as built)
<<<<<<< FIND
3. **The raid [M5].**
   - Trigger: a 2 s StealPrompt hold at the victim's RackBase.
   - What happens: a voxel chest leaves the rack and is held in front of the thief, glowing (the M4 carry pose, `Cargo.CarryOffset`). The victim sees a red revenge marker for 3 min. A splash knocks the chest into the sea, where it floats with a beacon.
   - Built by: StealService and CargoService (scripter), and the chest models (voxel, world-builder).
=======
3. **The raid [M5c].**
   - Trigger: a 2 s "🧰 Grab" hold at the aft edge of the rack, on a ship outside safe water.
   - What happens:
     - the top non-personal chest leaves the rack and is held glowing in front of the thief (the M4 carry pose, `Cargo.CarryOffset`);
     - the thief sees "Got one! Take it to your ship ⛵", and the victim sees "A chest was taken from your ship 🧰";
     - the victim ship is shielded for 5 min;
     - a cannon hit on the thief's ship, a drop or a reset lets the chest go. It pops back onto the victim's rack ("Your chest is back on your ship! 🧰"), or it floats for the victim only;
     - there is no avatar push and no red marker. M5c2 adds a gold 🧰 marker over the carried chest and a cargo-only splash.
   - Aftermath: the thief banks 75% and the victim gets 25% as salvage, or the victim gets the chest back.
   - Built by: StealService, CargoService and BankService (scripter), and the chest models (voxel, world-builder). M5c2 adds StealView (scripter; the ui-designer owns its look).
>>>>>>> REPLACE

### P37 — UI Brief: M5c1
<<<<<<< FIND
- **M5b2 party routing UI (cycle 16).** M5b2 adds no UI and no GuiObject, and it changes no client script:
=======
- **M5c1 steal UI (cycle 17).** No GuiObject is added and no ScreenGui changes, so there is no ui-designer step.
  - The steal surface is the runtime StealPrompt ("🧰 Grab"). The engine's radial ring shows the hold, and phones use ActionButton's existing hold mirror.
  - DropButton now means "let it go" for a stolen chest away from your own deck.
  - Toast rows 37-43 use the existing Toast.
  - HudController changes only inside its existing `CARGO` and `_cargo` tables. It adds 0 new top-level locals, and its headroom of +33 must stay ≥ +30.
    - **NotOwnShip:** a prompt with `NotOwnShip == true` hides on your own ship and on your `CrewShipId` ship.
    - **Bug #55, nearest-wins** (open-sea servers only). The group is your own ship's HoldHatch AshorePrompt, BailPrompt, RepairPrompts and four CannonPrompts.
      - Only the nearest member shows. It must also pass every other filter, and its holder must be within its MaxActivationDistance of your root.
      - Measured from the template:
        - at the CannonPort1 stand point (-5.5, 8, -5), the seat is 4.72 studs away and the hatch 6.36;
        - at the hatch stand point (3, 8, -2), the hatch is 6.34 and CannonStarboard1 is 7.84;
        - at the aft stand point (5.5, 8, 5), the aft seat is 4.72 and BailHatch is 7.84;
        - at the bail stand point (0, 8, 3.5), BailHatch is 6.96 and the aft seats are out of reach (8.17).
      - Harbor servers never compute a winner.
  - **Deferred to M5c2:**
    - a new `StarterPlayerScripts.StealView`, which fails closed unless ServerMode is "OpenSea";
    - `ShipHud.SplashButton` in the LeaveHelmButton slot (0.86, 0.44, 0.12 × 0.13);
    - `ShipHud.ShieldBadge` 🛡 (needs a glyph capture; the fallback is ⭐), fed by an owner-only delivery of the shield and Protected state (both are server memory in cycle 17);
    - `StarterGui.ChaseMarker`, a gold 🧰 BillboardGui shown to the victim only;
    - the StealPrompt hint "Ends your protection";
    - the ProtectedVoyages and ProtectedShot toasts.
- **M5b2 party routing UI (cycle 16).** M5b2 adds no UI and no GuiObject, and it changes no client script:
>>>>>>> REPLACE

### P38 — Historic HudController note
<<<<<<< FIND
StealPrompt and the M5 ClimbPrompt are never hidden.
=======
The M5 ClimbPrompt is never hidden. [cycle 17] The StealPrompt hides on your own ship (NotOwnShip) and while you carry (WhenEmptyHanded).
>>>>>>> REPLACE

### P39 — Historic StealService note
<<<<<<< FIND
  - StealService: StealPrompt on RackBase; protection rules; the grab uses the pickup order.
=======
  - StealService: StealPrompt on RackBase; protection rules. (Superseded in cycles 14 and 17: the grab never uses the pickup order. The prompt sits on the runtime RackBase.StealPoint; Script Modifications, "Cycle 17".)
>>>>>>> REPLACE

### P40 — Charts note on the chart chest
<<<<<<< FIND
The chart chest becomes stealable cargo with no pickupPos, which the M5 steal and float design must rule on.
=======
[cycle 17] Ruled: the chart and gift chests are personal (placeOnRack's flag) and never stealable.
>>>>>>> REPLACE

### P41 — Script Modifications: Cycle 17 block
<<<<<<< FIND
## Script Modifications
**Cycle 16** (M5b2 Party routing, C-SYSTEMIC). CURRENTLY = mirror 15c
=======
## Script Modifications
**Cycle 17** (M5c1 Steal, TYPE B). CURRENTLY = mirror 16a (45 scripts, 11 remotes; staged as v196). Mirror line numbers are cited as file:line. The cycle-16 section follows, from the next bold "Cycle 16" line.
- **New (2):** `ServerScriptService.Services.StealRules` and `ServerScriptService.Services.StealService` (ModuleScripts).
- **Changed (10):** Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main and HudController.
- **Byte-identical.** The reviewer diffs these against the step-0 mirror, and any change is a finding:
  - PlayerSchema, above all;
  - every other script, including MatchmakingService, the ports, CannonService, ProjectileService, AiShipService, TutorialService, GuideView and GuideRules.
- **Order:** Balance → Content → StealRules → ShipRegistry → BoardingService → PlayerData → CargoService → BankService → HullService → StealService → Main → HudController.
  - CargoService and BankService take more than three edits each, so the scripter rewrites their whole Source (chunked, per luau-notes) from mirror 16a plus the edits below.
  - The others take multi_edit.
- **Formatting.** StyLua is the formatter of record (gamemaster/stylua.toml). The code below gives the content; reformatting is expected.
- **Local headroom** (the 200-register limit; survey read). Step 0c measures it again, and the reviewer re-measures after the build.

| Script | Before | New top-level locals | After (about) |
|---|---|---|---|
| CargoService | +107 | StealRules, FULL_PERCENT, _synthCarried, _synthShip, stampStolen, letGoTarget, releaseStolen | +100 |
| BankService | +155 | StealRules, OPEN_SEA_MODE | +153 |
| HullService | +139 | OPEN_SEA_MODE, _pvpDecider | +137 |
| ShipRegistry | +141 | RIVAL_NAME_PREFIX, RIVAL_PLATE_TEXT, LOOT_FOLDER_NAME, DEFAULT_COLLISION_GROUP, _rivalShips | +136 |
| BoardingService | +140 | none (a module field) | +140 |
| PlayerData | +80 | none | +80 |
| Main | +126 | StealService | +125 |
| HudController | +33 | none (fields inside CARGO and _cargo only) | +33 (must stay ≥ +30) |
| Balance / Content | +195 / +163 | none | unchanged |
| StealRules / StealService | new | about 6 / about 65 | about +190 / about +130 |

- **Balance** (luau-scripter). MODIFY:
  - Header, after line 8: `-- [cycle 17, M5c1] Steal, NewPlayer, RemoteCooldowns.StealPrompt and the Dev rival rows.`
  - In RemoteCooldowns, after `VoyagePrompt = 0.5,`: `StealPrompt = 1.6, -- [cycle 17] 0.8 x Steal.GrabHoldSeconds (a rate limit; the hold check is Steal.HoldFraction)`
  - After the `Party` table, add:
```lua
	-- [cycle 17, M5c1] The steal layer (StealService, StealRules, CargoService, BankService, HullService's
	-- PvP rule). Read only on an open-sea server; every live server stays a Harbor until M5g.
	Steal = {
		GrabHoldSeconds = 2, -- the StealPrompt hold: a victim nearby has time to react
		HoldFraction = 0.8, -- Triggered counts only after a server-seen HoldBegan this x the hold earlier
		HoldGraceSeconds = 1.5, -- a HoldBegan older than GrabHoldSeconds + this is stale
		PromptMaxDistance = 6, -- StealPrompt reach from RackBase.StealPoint
		ServerSlackStuds = 2, -- the grab's server reach slack (not Prompts.ServerSlackStuds)
		StealPointOffset = Vector3.new(0, 0.5, 4), -- RackBase-local: the rack's aft edge, top centre
		RayOvershootStuds = 1, -- the rack ray ends this far past StealPoint, inside RackBase
		RayLiftStuds = 1.5, -- the rack ray starts this far above the root (clears the Capstan)
		ShieldSeconds = 300, -- a robbed ship's shield: at most one chest per shield
		RepeatVictimLockSeconds = 900, -- one thief never robs the same victim again this soon
		SafeZoneMarginStuds = 40, -- half a ship length on X and Z: no grab, no PvP hit
		SalvagePercent = 25, -- the victim's salvage; the thief banks the rest x the payout percent
		LevelGapThreshold = 2, -- tiers below the thief that count as a newer player (0 until M5f)
		LowTargetPayoutPercent = 25, -- the thief's payout percent against a newer player
		ProtectionToastDelaySeconds = 4, -- ProtectionOver waits Ui.ToastSeconds + 1
		CheckHz = 4, -- the prompt, Protected and pair-lock refresh
	},
	NewPlayer = {
		ProtectedVoyages = 3, -- equals PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft (StealService asserts)
	},
```
  - In `Dev`, after `StudioServerMode = "Harbor", …`, add:
```lua
		-- [cycle 17, M5c1] Studio DevHooks rivals (StealService.dev, ShipRegistry.devSpawnRival).
		RivalKeyBase = -1000, -- rival owner keys are RivalKeyBase - n (-1001, -1002, ...)
		RivalAbeamStuds = 40, -- a rival spawns this far abeam of your ship (20 studs of water)
		RivalHoldOffset = CFrame.new(4, 5, -13), -- a synthetic carry rests on the rival deck (HullRoot-local)
		RivalMaxTier = 5, -- SpawnRival's tier is a whole number in -5..5
		RivalRackTypes = { "Captain", "Gilded" }, -- a rival's rack, slot 1 then slot 2 (550)
		RivalClearanceSize = Vector3.new(20, 12, 64), -- SpawnRival refuses a colliding part in this hull box
		RivalClearanceOffset = CFrame.new(0, 4, 0), -- the box centre, pivot-local
```
  - EDGE CASES: deepFreeze freezes the new tables. Vector3 and CFrame values are not tables.

- **Content** (luau-scripter). MODIFY:
  - Header, after line 18: `-- Cycle 17 (M5c1, steal): 7 Messages rows (Raided .. ProtectionOver).`
  - In Messages, after the `PartyHarborFull` row (line 294), add:
```lua
	-- [cycle 17, M5c1] The steal layer (StealService, CargoService, BankService); no names, no taunts.
	{ Id = "Raided", Text = "A chest was taken from your ship 🧰" },
	{ Id = "ChestBack", Text = "Your chest is back on your ship! 🧰" },
	{ Id = "ChestFloating", Text = "Your chest is floating. Go get it! 🧰" },
	{ Id = "Salvage", Text = "+{arg} 🟡 salvage for your taken chest" },
	{ Id = "GrabbedChest", Text = "Got one! Take it to your ship ⛵" },
	{ Id = "ChestSlipped", Text = "The chest slipped away 🌊" },
	{ Id = "ProtectionOver", Text = "Your protection is over. Bank often! 🟡" },
```
  - EDGE CASES: the indices are 37-43. HudController's `#Content.Messages` range check grows with the table, so there is no client change.

- **StealRules** (luau-scripter). NEW ModuleScript `ServerScriptService.Services.StealRules`. It is pure and requires nothing.
```lua
--!strict
-- StealRules [cycle 17, M5c1]: the pure steal and combat rules (architecture "Steal rules"). No
-- service, instance or clock: callers pass every fact and every Balance number, so the drills test
-- each row on a clone in Edit. StealService, CargoService and BankService use it.

local OPEN_SEA_MODE = "OpenSea"
local FULL_PERCENT = 100
local PERCENT_SQUARED = 10000

export type GrabFacts = {
	mode: string,
	character: boolean, -- alive and not seated
	carrying: boolean,
	ownShip: boolean, -- the target is the thief's own ship (crew from M5d)
	sinking: boolean,
	bankBusy: boolean,
	protected: boolean, -- the target ship is Protected
	now: number, -- workspace:GetServerTimeNow()
	shieldUntil: number,
	pairLocked: boolean,
	targetInZone: boolean, -- target HullRoot inside a SafeZone grown by Steal.SafeZoneMarginStuds
	thiefInZone: boolean,
	standing: boolean, -- standing on the target deck right now (no grace)
	inReach: boolean,
	rayClear: boolean,
	holdOk: boolean,
	writable: boolean, -- the thief's session can record the end of protection
	hasStealable: boolean, -- a grabbable non-personal chest on the target rack
}

export type HitFacts = {
	mode: string,
	targetInZone: boolean,
	shooterProtected: boolean,
	targetProtected: boolean,
}

export type ShipFacts = {
	sinking: boolean,
	bankBusy: boolean,
	protected: boolean,
	now: number,
	shieldUntil: number,
	inZone: boolean,
	hasStealable: boolean,
}

export type BankItem = { value: number, stolenFromUserId: number?, payoutPercent: number? }
export type Salvage = { userId: number, amount: number }
export type BankSplit = {
	ownCount: number,
	ownPayout: number,
	stolenCount: number,
	stolenPayout: number,
	robberies: number,
	salvage: { Salvage },
}

local StealRules = {}

-- Until M5f every real player is tier 0: no saved field and no derivation (M5 needs no v3).
function StealRules.tierOf(_player: unknown): number
	return 0
end

-- The payout percent stamped at the grab: low when the victim's tier is gap or more below the thief's.
function StealRules.payoutPercent(
	thiefTier: number,
	victimTier: number,
	gap: number,
	lowPercent: number
): number
	if victimTier <= thiefTier - gap then
		return lowPercent
	end
	return FULL_PERCENT
end

-- The victim's salvage: value x salvagePercent%, floored.
function StealRules.salvageOf(value: number, salvagePercent: number): number
	return (value * salvagePercent) // FULL_PERCENT
end

-- The thief's bank of one stolen chest: value x (100 - salvagePercent)% x payoutPercent%, floored.
function StealRules.thiefPayout(value: number, payoutPercent: number, salvagePercent: number): number
	return (value * (FULL_PERCENT - salvagePercent) * payoutPercent) // PERCENT_SQUARED
end

-- Stolen for this banker: it has a victim, and the victim is someone else (crew from M5d).
function StealRules.isStolen(item: BankItem, bankerUserId: number): boolean
	return item.stolenFromUserId ~= nil and item.stolenFromUserId ~= bankerUserId
end

-- One bank's split: own chests pay their value; stolen chests pay the thief's share, count as
-- robberies, and owe each victim a salvage. A rack with no stolen chest gives the M4 numbers.
function StealRules.bankSplit(items: { BankItem }, bankerUserId: number, salvagePercent: number): BankSplit
	local split: BankSplit = {
		ownCount = 0,
		ownPayout = 0,
		stolenCount = 0,
		stolenPayout = 0,
		robberies = 0,
		salvage = {},
	}
	for _, item in items do
		local victim = item.stolenFromUserId
		if victim ~= nil and victim ~= bankerUserId then
			split.stolenCount += 1
			split.robberies += 1
			split.stolenPayout +=
				StealRules.thiefPayout(item.value, item.payoutPercent or FULL_PERCENT, salvagePercent)
			table.insert(
				split.salvage,
				{ userId = victim, amount = StealRules.salvageOf(item.value, salvagePercent) }
			)
		else
			split.ownCount += 1
			split.ownPayout += item.value
		end
	end
	return split
end

-- Protected, failing closed: a session that cannot write, or protected voyages left.
function StealRules.isProtected(ready: boolean, protectedVoyagesLeft: number): boolean
	return not ready or protectedVoyagesLeft > 0
end

-- The StealPrompt exists only while this holds.
function StealRules.shipOpen(f: ShipFacts): boolean
	return not f.sinking
		and not f.bankBusy
		and not f.protected
		and f.now >= f.shieldUntil
		and not f.inZone
		and f.hasStealable
end

-- The grab's refusal reason (the first match), or nil when the grab may go.
function StealRules.grabRefusal(f: GrabFacts): string?
	if f.mode ~= OPEN_SEA_MODE then
		return "mode"
	elseif not f.character then
		return "character"
	elseif f.carrying then
		return "carrying"
	elseif f.ownShip then
		return "own"
	elseif f.sinking then
		return "sinking"
	elseif f.bankBusy then
		return "banking"
	elseif f.protected then
		return "protected"
	elseif f.now < f.shieldUntil then
		return "shield"
	elseif f.pairLocked then
		return "pairlock"
	elseif f.targetInZone or f.thiefInZone then
		return "safezone"
	elseif not f.standing then
		return "standing"
	elseif not f.inReach then
		return "reach"
	elseif not f.rayClear then
		return "ray"
	elseif not f.holdOk then
		return "hold"
	elseif not f.writable then
		return "notsaving"
	elseif not f.hasStealable then
		return "nothing"
	end
	return nil
end

-- The server's hold check: began at least fraction x holdSeconds ago, is not stale, and did not
-- end early (a HoldEnded may arrive before or after Triggered).
function StealRules.holdOk(
	beganAt: number,
	endedAt: number?,
	now: number,
	holdSeconds: number,
	fraction: number,
	graceSeconds: number
): boolean
	local needed = holdSeconds * fraction
	local elapsed = now - beganAt
	if elapsed < needed or elapsed > holdSeconds + graceSeconds then
		return false
	end
	return endedAt == nil or endedAt - beganAt >= needed
end

-- Rules 2-3 for a player's ball on a player ship.
function StealRules.hitAllowed(f: HitFacts): boolean
	return f.mode == OPEN_SEA_MODE
		and not f.targetInZone
		and not f.shooterProtected
		and not f.targetProtected
end

return table.freeze(StealRules)
```

- **ShipRegistry** (luau-scripter). MODIFY (multi_edit):
  - CURRENTLY:
    - the header says "releasePart is specified but not built yet (M5c)" (:7-9);
    - `release()` returns early for a ship with no owner, berth or AI index (:161-167);
    - `inSafeZone` is the only zone test (:760-767).
  - CHANGE:
    - Header: replace `-- (Studio). releasePart is specified but not built yet (M5c).` with `-- (Studio). [cycle 17, M5c1] releasePart, inSafeZoneGrown, and the Studio-only devSpawnRival/devDespawnRival (synthetic rivals in _rivalShips; never filled on a live server).`
    - After `local AI_NAME_PREFIX = "Ai_"`, add:
```lua
local RIVAL_NAME_PREFIX = "Rival_" -- [cycle 17] Studio rivals: Rival_<n>, key Dev.RivalKeyBase - n
local RIVAL_PLATE_TEXT = "Rival" -- [cycle 17] a fixed plate; never a name
local LOOT_FOLDER_NAME = "Loot" -- [cycle 17] releasePart's destination, created by Main
local DEFAULT_COLLISION_GROUP = "Default" -- [cycle 17] a released part leaves the ship's group
```
    - After `local _aiShips: …` (:72), add `local _rivalShips: { [Model]: number } = {} -- [cycle 17] Studio rival -> its owner key (never filled live)`.
    - In `release`, replace the guard with:
```lua
	if
		_releasing[ship]
		or (
			owner == nil
			and _berthByShip[ship] == nil
			and _aiShips[ship] == nil
			and _rivalShips[ship] == nil -- [cycle 17] a Studio rival (never on a live server)
		)
	then
		return
	end
```
      After `_aiShips[ship] = nil -- last: …`, add `_rivalShips[ship] = nil -- [cycle 17]`.
    - After `ShipRegistry.inSafeZone` (:767), add:
```lua
-- [cycle 17, M5c1] The inverse of adoptPart, built with its first callers (CargoService's grab and
-- let-go): every BasePart of inst loses its RootWeld and goes back to the Default group; Motor6Ds (a
-- chest's LidMotor) stay; inst moves to Workspace.Loot. It never anchors: the caller welds or
-- anchors in the same frame. False, with nothing changed, without Workspace.Loot or when inst is
-- not part of ship.
function ShipRegistry.releasePart(ship: Model, inst: Instance): boolean
	local loot = workspace:FindFirstChild(LOOT_FOLDER_NAME)
	if loot == nil or not inst:IsDescendantOf(ship) then
		return false
	end
	for _, part in VoxelParts.baseParts(inst) do
		local weld = part:FindFirstChild(ROOT_WELD_NAME)
		if weld then
			weld:Destroy()
		end
		part.CollisionGroup = DEFAULT_COLLISION_GROUP
	end
	inst.Parent = loot
	return true
end

-- [cycle 17, M5c1] inSafeZone with every SafeZone grown by margin on X and Z (a negative margin
-- shrinks it); Y keeps the box. StealService only: the grab, the PvP hit rule, the BankZone check.
function ShipRegistry.inSafeZoneGrown(point: Vector3, margin: number): boolean
	for _, zone in CollectionService:GetTagged(SAFE_ZONE_TAG) do
		if zone:IsA("BasePart") then
			local localPoint = zone.CFrame:PointToObjectSpace(point)
			local half = zone.Size * 0.5
			if
				math.abs(localPoint.X) <= half.X + margin
				and math.abs(localPoint.Y) <= half.Y
				and math.abs(localPoint.Z) <= half.Z + margin
			then
				return true
			end
		end
	end
	return false
end

-- [cycle 17, M5c1] Studio only (StealService's DevHooks SpawnRival), OpenSea only: a synthetic rival,
-- a Sloop whose OwnerUserId is a negative key no Player has. Every service binds it as an ownerless
-- player ship (no helm, cannon, stow or bank for anyone; ladders open, as on every open-sea ship).
-- No berth, no loadout, no persistent player; _rivalShips keeps release() complete for it.
function ShipRegistry.devSpawnRival(ownerKey: number, pivot: CFrame): Model?
	if not RunService:IsStudio() then
		error("ShipRegistry.devSpawnRival is Studio only")
	end
	if
		serverMode() ~= OPEN_SEA_MODE
		or ownerKey % 1 ~= 0
		or ownerKey >= Balance.Dev.RivalKeyBase
		or Players:GetPlayerByUserId(ownerKey) ~= nil
	then
		return nil
	end
	for _, key in _rivalShips do
		if key == ownerKey then
			return nil
		end
	end
	local shipsFolder = workspace:FindFirstChild("Ships")
	local template = getTemplate()
	if shipsFolder == nil or template == nil then
		return nil
	end
	local ship = template:Clone()
	ship.Name = RIVAL_NAME_PREFIX .. tostring(Balance.Dev.RivalKeyBase - ownerKey)
	local hullRoot = findPart(ship, "HullRoot")
	local hullBody = ship:FindFirstChild("HullBody")
	if hullRoot == nil or hullBody == nil then
		ship:Destroy()
		return nil
	end
	setSpawnAttributes(ship, ownerKey, 0)
	for _, ladderName in LADDER_NAMES do
		local ladder = ship:FindFirstChild(ladderName)
		local prompt = ladder and ladder:FindFirstChild("ClimbPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt:SetAttribute("OwnerOnly", false)
		end
	end
	setNameLabel(ship, RIVAL_PLATE_TEXT)
	applyHullPhysics(ship, hullRoot, hullBody, SHIPS_COLLISION_GROUP)
	ship:PivotTo(pivot)
	ship.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	ship.Parent = shipsFolder
	_rivalShips[ship] = ownerKey
	_destroyingConnections[ship] = ship.Destroying:Connect(function()
		release(ship)
	end)
	if not goLive(ship, hullRoot, headingOf(pivot)) then
		return nil
	end
	return ship
end

-- [cycle 17] Studio only: release (the despawn listeners run) and destroy a rival.
function ShipRegistry.devDespawnRival(ship: Model)
	if not RunService:IsStudio() then
		error("ShipRegistry.devDespawnRival is Studio only")
	end
	if _rivalShips[ship] == nil then
		return
	end
	release(ship)
	ship:Destroy()
end
```
  - READS: Balance.Dev.RivalKeyBase.
  - EDGE CASES:
    - countPlayerShips, getShipById and getOwner are unchanged. A rival does not count against OpenSeaMaxShips, and getOwner(rival) is nil.
    - A rival sinks through HullService's settle → `sinkDespawn` (owner nil) → release, and the despawn listeners run.
    - goLive's abort releases it.
  - INTERACTION: CargoService (releasePart), StealService (the zone test, the rivals).

- **BoardingService** (luau-scripter). MODIFY: after `BoardingService.isAboard` (:203), add:
```lua
-- [cycle 17, M5c1] StealService only: standing inside this ship's AboardVolume right now (root or
-- lead point). Seated counts as no. No grace and no record, so a swimmer alongside never passes and
-- the player's own-ship grace record is untouched. Nobody stands on a Sinking ship.
function BoardingService.standingOn(player: Player, ship: Model): boolean
	if isSinking(ship) then
		return false
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return false
	end
	return standingAboard(ship, parts.root)
end
```
  - EDGE CASES: isAboard and its `_aboardGrace` are byte-identical. AboardShipId (updatePlayer, :306-333) still names only your own ship. On a rival's deck it reads "", and the drills read `onRival` from the Steal read instead.

- **PlayerData** (luau-scripter). MODIFY (multi_edit, 3 edits):
  - Replace `local SEED_STATS_FIELDS: { string } =\n\t{ "shipsSunk", "chestsBanked", "valueBanked", "voyagesBanked" }` with:
```lua
-- [cycle 17, M5c1] The steal drills seed the three v2 steal stats too (Studio only, as every seed).
local SEED_STATS_FIELDS: { string } = {
	"shipsSunk",
	"chestsBanked",
	"valueBanked",
	"voyagesBanked",
	"protectedVoyagesLeft",
	"robberies",
	"timesRobbed",
}
```
  - In `economyChanged`, replace `or before.stats.chestsBanked ~= after.stats.chestsBanked` with:
```lua
		or before.stats.chestsBanked ~= after.stats.chestsBanked
		or before.stats.protectedVoyagesLeft ~= after.stats.protectedVoyagesLeft -- [cycle 17] the grab, an open-sea bank
```
    and add ` [cycle 17] stats.protectedVoyagesLeft,` to its header comment.
  - In `devSession`, after `voyagesBanked = session.profile.stats.voyagesBanked,`, add:
```lua
		protectedVoyagesLeft = session.profile.stats.protectedVoyagesLeft, -- [cycle 17]
		robberies = session.profile.stats.robberies,
		timesRobbed = session.profile.stats.timesRobbed,
```
  - EDGE CASES:
    - On Harbor servers nothing writes protectedVoyagesLeft, so the save-soon timing is unchanged there.
    - load, update, canWrite and every lock path are byte-identical.
    - A Rejoin seed merges onto the stored profile (devSeed, :1437). A field the seed leaves out keeps its stored value.

- **CargoService** (luau-scripter). REWRITE the whole Source from mirror 16a with these edits only. Every other line is byte-identical, including onPickup, stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank, hasAny, bindShip, onShipPreparing and init.
  - **E1. Header:** after line 16, add:
```lua
-- [cycle 17, M5c1] The steal layer's cargo half: stolen fields on an item (server memory only, never
-- an attribute), the personal flag (gift and chart chests), canGrab and grabFromRack (a chest grabbed
-- back by its own victim is his again), the one let-go placement releaseStolen (death, drop off your
-- own deck, a hit on the carrier's own ship, clear), CargoValue at the thief's payout, and the
-- Studio-only synthetic carry (_synthCarried) for DevHooks rivals. Harbor never sets a stolen field,
-- so every M4 path behaves exactly as before. Requires StealRules (pure).
```
  - **E2.** After `local ShipRegistry = require(script.Parent.ShipRegistry)`, add `local StealRules = require(script.Parent.StealRules) -- [cycle 17]`. After `local HORIZONTAL = Vector3.new(1, 0, 1)`, add `local FULL_PERCENT = 100 -- [cycle 17] the payout percent of a chest stolen from a peer`.
  - **E3.** In `CargoItem`, replace `pickupPos: Vector3?, -- set once, at the first pickup from a spawn point; never moved` with `pickupPos: Vector3?, -- set at the first pickup from a spawn point; [cycle 17] reset at a grab (the victim hull) and at a stolen chest's float (the float point)`. After `floatUntil: number?,`, add:
```lua
	-- [cycle 17, M5c1] Server memory only. Set by stampStolen at a grab, cleared by releaseStolen.
	stolenFromUserId: number?, -- the rack owner's key at the grab (a UserId, or a Studio rival key)
	stolenFromShipId: string?,
	payoutPercent: number?, -- StealRules.payoutPercent, stamped at the grab
	personal: boolean?, -- gift and chart chests: never stealable
```
  - **E4.** After `local _spawnTakenListeners …`, add:
```lua
local _synthCarried: { [number]: CargoItem } = {} -- [cycle 17] Studio only: a rival key's carried chest
local _synthShip: { [number]: Model } = {} -- [cycle 17] Studio only: that key's rival ship
```
  - **E5. publishCargo:** replace `value += item.value` with:
```lua
		-- [cycle 17] a stolen chest counts at the thief's bank payout (the HUD agrees with the bank)
		value += if item.stolenFromUserId ~= nil
			then StealRules.thiefPayout(
				item.value,
				item.payoutPercent or FULL_PERCENT,
				Balance.Steal.SalvagePercent
			)
			else item.value
```
  - **E6. newItem:** after `floatUntil = nil,`, add `stolenFromUserId = nil, stolenFromShipId = nil, payoutPercent = nil, personal = nil,` (one per line).
  - **E7.** After `dropRay` (ends :477), add:
```lua
-- [cycle 17, M5c1] The grab's stamp: the victim is the rack owner (originUserId SET, never kept from an
-- earlier owner), and the stow anchor resets to the victim HullRoot's flat position.
local function stampStolen(item: CargoItem, victimShip: Model, payoutPercent: number)
	local key = victimShip:GetAttribute("OwnerUserId")
	local shipId = victimShip:GetAttribute("ShipId")
	local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
	local victimKey = if typeof(key) == "number" then key else 0
	item.stolenFromUserId = victimKey
	item.stolenFromShipId = if typeof(shipId) == "string" then shipId else nil
	item.payoutPercent = payoutPercent
	item.originUserId = victimKey
	item.pickupPos = if hullRoot then hullRoot.Position * HORIZONTAL else nil
end

-- [cycle 17] Where a let-go chest floats: outboard of the ship under it (the root's side, at sea level),
-- on the ground, or at sea level where it was.
local function letGoTarget(position: Vector3): CFrame
	local result = dropRay(position, nil)
	local ship = if result then VoxelParts.shipOf(result.Instance) else nil
	local hullRoot = if ship then findPart(ship, HULL_ROOT_NAME) else nil
	if hullRoot then
		local localPosition = hullRoot.CFrame:PointToObjectSpace(position)
		local side = if localPosition.X >= 0 then 1 else -1
		local outboard = hullRoot.CFrame
			* CFrame.new(side * Balance.Cargo.OutboardStuds, 0, localPosition.Z)
		return CFrame.new(outboard.X, Balance.World.SeaLevelY, outboard.Z) * yawOf(hullRoot.CFrame)
	elseif result then
		return CFrame.new(result.Position)
	end
	return CFrame.new(position.X, Balance.World.SeaLevelY, position.Z)
end

-- [cycle 17, M5c1] The let-go rule (Steal rules), the only placement of a stolen chest, from every path
-- that ends a stolen carry or empties a thief's hold. One frame, no yield: the chest leaves its holder
-- (a carrier's hands, a synthetic carry, a rack, or held data); the stolen fields clear and originUserId
-- becomes the victim's; it goes back on the victim's rack when the victim is in this server with a ship
-- that is not Sinking and has a free slot (ChestBack), else it floats for the victim (ChestFloating)
-- with its stow anchor at the float point. A real carrier hears ChestSlipped. Never the carrier's own
-- deck, never a profile write. "back", "floated", "lost" (no model or no place) or "none" (not stolen).
local function releaseStolen(item: CargoItem): string
	local victimKey = item.stolenFromUserId
	if victimKey == nil then
		return "none"
	end
	local carrier = carrierOf(item)
	for key, synth in _synthCarried do
		if synth == item then
			_synthCarried[key] = nil
			_synthShip[key] = nil
		end
	end
	local model = item.model
	if item.holder == HOLDER_RACK and model ~= nil then
		local rackShip = VoxelParts.shipOf(model)
		if rackShip ~= nil then
			removeFromList(_shipCargo[rackShip] or {}, item)
			ShipRegistry.releasePart(rackShip, model)
			publishCargo(rackShip)
		end
	end
	local base = baseOf(item)
	local letGoAt: CFrame? = if base ~= nil and base:IsDescendantOf(workspace)
		then letGoTarget(base.Position)
		else nil
	item.stolenFromUserId = nil
	item.stolenFromShipId = nil
	item.payoutPercent = nil
	item.originUserId = victimKey
	if item.model == nil then
		item.model = cloneChest(item) -- a held chest had data only
	end
	local victim = Players:GetPlayerByUserId(victimKey) -- nil for a Studio rival key
	local victimShip = if victim then ShipRegistry.getShip(victim) else nil
	if item.model ~= nil and victimShip ~= nil and not isSinking(victimShip) then
		local slot = CargoService.freeSlot(victimShip)
		if slot ~= nil and stowInto(victimShip, item, slot) then
			if victim then
				notify(victim, "ChestBack")
			end
			if carrier then
				notify(carrier, "ChestSlipped")
			end
			return "back"
		end
	end
	if letGoAt == nil and victimShip ~= nil then
		local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
		if hullRoot then
			local outboard = hullRoot.CFrame * CFrame.new(Balance.Cargo.OutboardStuds, 0, 0)
			letGoAt = CFrame.new(outboard.X, Balance.World.SeaLevelY, outboard.Z)
				* yawOf(hullRoot.CFrame)
		end
	end
	if item.model == nil or letGoAt == nil then
		forget(item)
		if carrier and _carried[carrier] == item then
			endCarry(carrier, true)
		end
		return "lost"
	end
	-- The victim's stow anchor is where the server floats it: ships move only on the server, so the
	-- anti-teleport rule holds, and a victim who sailed on can still stow it.
	item.pickupPos = letGoAt.Position * HORIZONTAL
	floatItem(item, letGoAt)
	if victim then
		notify(victim, "ChestFloating")
	end
	if carrier then
		notify(carrier, "ChestSlipped")
	end
	return "floated"
end
```
  - **E8. onCarrierDown:** replace `local ok, err = pcall(placeOnDeath, player, item, humanoid)` with:
```lua
	-- [cycle 17, M5c1] A stolen chest never follows the death rule (which could stow it on the thief's
	-- own deck): it lets go. Harbor never sets stolenFromUserId.
	local ok: boolean, err: unknown
	if item.stolenFromUserId ~= nil then
		ok, err = pcall(releaseStolen, item)
	else
		ok, err = pcall(placeOnDeath, player, item, humanoid)
	end
```
  - **E9. onDrop:** after `local ship = if result then VoxelParts.shipOf(result.Instance) else nil`, add:
```lua
	-- [cycle 17, M5c1] A stolen chest dropped anywhere but your own deck lets go (Steal rules).
	if item.stolenFromUserId ~= nil and (ship == nil or ShipRegistry.getOwner(ship) ~= player) then
		releaseStolen(item)
		return
	end
```
  - **E10. onShipDespawning:** as its first statements, add:
```lua
	-- [cycle 17] Studio: a rival going away first lets go of what its synthetic thief holds.
	for key, rivalShip in table.clone(_synthShip) do
		local synth = _synthCarried[key]
		if rivalShip == ship and synth ~= nil then
			releaseStolen(synth)
		end
	end
```
  - **E11. placeOnRack:**
    - Change the signature to `placeOnRack(ownerUserId: number, ship: Model, typeId: string, value: number, slot: number, personal: boolean): boolean`.
    - Replace `local item = newItem(typeId, value, player.UserId, HOLDER_RACK)` with `local item = newItem(typeId, value, ownerUserId, HOLDER_RACK)`, followed by `item.personal = personal -- [cycle 17] gift and chart chests are never stealable`.
    - Update the header comment to name the flag.
    - Update the three call sites:
      - stowGift: `placeOnRack(player.UserId, ship, STREAK_TYPE_ID, value, slot, true)`;
      - stowChart: `placeOnRack(player.UserId, ship, row.Id, row.Value, slot, true)`;
      - devGive: `placeOnRack(player.UserId, ship, row.Id, row.Value, slot, false)`.
  - **E12. clear:**
    - Header comment, after "nothing of theirs is left for anyone.", add ` [cycle 17] A stolen chest is never destroyed with its thief: it lets go to its victim (releaseStolen).`
    - The three destroy sites become:
```lua
	if carried then
		-- [cycle 17] a stolen chest is never destroyed with its thief: it lets go
		if carried.stolenFromUserId ~= nil then
			releaseStolen(carried)
		else
			forget(carried)
		end
	end
	-- (rack loop)
		for _, item in items or {} do
			if item.stolenFromUserId ~= nil then
				releaseStolen(item) -- [cycle 17]
			else
				forget(item)
			end
		end
	-- (held loop)
	for _, item in held or {} do
		if item.stolenFromUserId ~= nil then
			releaseStolen(item) -- [cycle 17]
		else
			forget(item)
		end
	end
```
      The floating sweep, the Carrying write and the WalkSpeed restore are unchanged.
  - **E13. New module functions:** after `CargoService.hasAny`, add:
```lua
-- [cycle 17, M5c1] The top stealable rack chest: the highest occupied slot whose item is not personal.
function CargoService.stealableItem(ship: Model): CargoItem?
	local best: CargoItem? = nil
	local bestSlot = 0
	for _, item in _shipCargo[ship] or {} do
		local slot = item.slot
		if
			item.holder == HOLDER_RACK
			and item.personal ~= true
			and item.model ~= nil
			and slot ~= nil
			and slot > bestSlot
		then
			best = item
			bestSlot = slot
		end
	end
	return best
end

-- [cycle 17, M5c1] grabFromRack would move a chest right now (StealService checks this before it ends
-- the thief's protection, so a profile write never happens for a grab that moves nothing).
function CargoService.canGrab(ship: Model): boolean
	local item = CargoService.stealableItem(ship)
	return item ~= nil
		and item.model ~= nil
		and baseOf(item) ~= nil
		and _items[item.uid] == item
		and lootFolder() ~= nil
end

-- [cycle 17, M5c1] The grab (StealService only, after every steal check, in the same frame): the top
-- non-personal chest of victimShip moves to the thief's hands. One frame, no yield: it leaves the
-- victim's rack list and the victim ship (releasePart -> Workspace.Loot), so a victim sink, despawn or
-- bank can never hold, destroy or bank it again; stampStolen (a chest stolen from the thief himself is
-- reclaimed: his own again); then onPickup's steps 3-7 (never its order, which would overwrite
-- originUserId). nil, with nothing changed, when anything is missing.
function CargoService.grabFromRack(thief: Player, victimShip: Model, payoutPercent: number): CargoItem?
	local parts = BoardingService.getCharacter(thief)
	if parts == nil or parts.humanoid.SeatPart ~= nil or _carried[thief] ~= nil then
		return nil
	end
	local item = CargoService.stealableItem(victimShip)
	local model = if item then item.model else nil
	local base = if item then baseOf(item) else nil
	if item == nil or model == nil or base == nil or _items[item.uid] ~= item then
		return nil
	end
	if not ShipRegistry.releasePart(victimShip, model) then
		return nil
	end
	removeFromList(_shipCargo[victimShip] or {}, item)
	local reclaim = item.stolenFromUserId == thief.UserId
	stampStolen(item, victimShip, payoutPercent)
	if reclaim then
		-- [cycle 17] your own chest back: no longer stolen (full value, no salvage, no robbery)
		item.stolenFromUserId = nil
		item.stolenFromShipId = nil
		item.payoutPercent = nil
		item.originUserId = thief.UserId
	end
	setHolder(item, HOLDER_CARRIED)
	item.slot = nil
	base.Anchored = false
	for _, part in VoxelParts.baseParts(model) do
		part.Massless = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
	setBeacon(item, false)
	model:PivotTo(parts.root.CFrame * Balance.Cargo.CarryOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = parts.root
	weld.Part1 = base
	weld.Parent = base
	_carried[thief] = item
	thief:SetAttribute(CARRYING_ATTRIBUTE, true)
	parts.humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed * Balance.Cargo.CarrySpeedFactor
	watchCarrier(thief, item, parts.humanoid)
	publishCargo(victimShip)
	return item
end

-- [cycle 17, M5c1] StealService's onHit listener (and the Studio HitOwn): a landed hit on a carrier's
-- own ship (a real thief's ShipRegistry ship, or a Studio rival) makes every stolen chest that carrier
-- holds let go.
function CargoService.letGoFromShip(ship: Model): number
	local released = 0
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and ShipRegistry.getShip(player) == ship then
			releaseStolen(item)
			released += 1
		end
	end
	for key, rivalShip in table.clone(_synthShip) do
		local item = _synthCarried[key]
		if rivalShip == ship and item ~= nil then
			releaseStolen(item)
			released += 1
		end
	end
	return released
end
```
  - **E14. Studio-only functions:** after `CargoService.devState`, add:
```lua
-- [cycle 17] Studio only (SpawnRival): the rival's rack from Dev.RivalRackTypes, never personal.
function CargoService.devRivalRack(ship: Model): (number, number)
	if not RunService:IsStudio() then
		error("CargoService.devRivalRack is Studio only")
	end
	local key = ship:GetAttribute("OwnerUserId")
	if typeof(key) ~= "number" or key >= 0 then
		return 0, 0
	end
	for slot, typeId in Balance.Dev.RivalRackTypes do
		local row = Content.TreasureTypes[typeId]
		if row and not slotTaken(ship, slot) then
			placeOnRack(key, ship, row.Id, row.Value, slot, false)
		end
	end
	local count, value = 0, 0
	for _, item in _shipCargo[ship] or {} do
		count += 1
		value += item.value
	end
	return count, value
end

-- [cycle 17] Studio only (RaidMe): a rival key's synthetic thief grabs the victim's top chest. The
-- chest rests welded to the rival HullRoot (never to a character). Target-side rules are checked by
-- StealService first.
function CargoService.devSynthGrab(
	thiefKey: number,
	rivalShip: Model,
	victimShip: Model,
	payoutPercent: number
): CargoItem?
	if not RunService:IsStudio() then
		error("CargoService.devSynthGrab is Studio only")
	end
	if thiefKey >= 0 or _synthCarried[thiefKey] ~= nil then
		return nil
	end
	local item = CargoService.stealableItem(victimShip)
	local rivalRoot = findPart(rivalShip, HULL_ROOT_NAME)
	local model = if item then item.model else nil
	local base = if item then baseOf(item) else nil
	if item == nil or rivalRoot == nil or model == nil or base == nil then
		return nil
	end
	if not ShipRegistry.releasePart(victimShip, model) then
		return nil
	end
	removeFromList(_shipCargo[victimShip] or {}, item)
	stampStolen(item, victimShip, payoutPercent)
	setHolder(item, HOLDER_CARRIED)
	item.slot = nil
	base.Anchored = false
	for _, part in VoxelParts.baseParts(model) do
		part.Massless = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
	model:PivotTo(rivalRoot.CFrame * Balance.Dev.RivalHoldOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = rivalRoot
	weld.Part1 = base
	weld.Parent = base
	_synthCarried[thiefKey] = item
	_synthShip[thiefKey] = rivalShip
	publishCargo(victimShip)
	return item
end

-- [cycle 17] Studio only (RivalLetGo): "back slot=<n>", "floated", "lost" or "none".
function CargoService.devSynthLetGo(thiefKey: number): string
	if not RunService:IsStudio() then
		error("CargoService.devSynthLetGo is Studio only")
	end
	local item = _synthCarried[thiefKey]
	if item == nil then
		return "none"
	end
	local result = releaseStolen(item)
	if result == "back" then
		return "back slot=" .. tostring(item.slot)
	end
	return result
end

-- [cycle 17] Studio only (RivalBank): the synthetic thief banks; the item leaves _items and its model
-- goes, then StealService pays the victim's salvage once. Returns the item's last data.
function CargoService.devSynthTake(thiefKey: number): CargoItem?
	if not RunService:IsStudio() then
		error("CargoService.devSynthTake is Studio only")
	end
	local item = _synthCarried[thiefKey]
	if item == nil then
		return nil
	end
	_synthCarried[thiefKey] = nil
	_synthShip[thiefKey] = nil
	if _items[item.uid] == item then
		_items[item.uid] = nil
	end
	setHolder(item, HOLDER_BANKED)
	local model = item.model
	item.model = nil
	if model then
		model:Destroy()
	end
	return item
end

-- [cycle 17] Studio only (DevHooks Steal): a read-only view of the steal fields.
function CargoService.devStealState(player: Player): { [string]: any }
	if not RunService:IsStudio() then
		error("CargoService.devStealState is Studio only")
	end
	local carried = _carried[player]
	local ship = ShipRegistry.getShip(player)
	local rack = {}
	for _, item in (if ship then _shipCargo[ship] else nil) or {} do
		table.insert(rack, {
			slot = item.slot,
			typeId = item.typeId,
			stolenFrom = item.stolenFromUserId,
			personal = item.personal == true,
		})
	end
	local synth = {}
	for key, item in _synthCarried do
		local model = item.model
		table.insert(synth, {
			key = key,
			uid = item.uid,
			typeId = item.typeId,
			holder = item.holder,
			model = model ~= nil and model:IsDescendantOf(workspace),
		})
	end
	local floatingFor: { [string]: number } = {}
	for _, item in _floating do
		local id = tostring(item.originUserId)
		floatingFor[id] = (floatingFor[id] or 0) + 1
	end
	return {
		carrying = if carried
			then {
				uid = carried.uid,
				typeId = carried.typeId,
				stolenFrom = carried.stolenFromUserId,
				percent = carried.payoutPercent,
			}
			else nil,
		rack = rack,
		synth = synth,
		floatingFor = floatingFor,
	}
end
```
  - READS: Balance.Steal.SalvagePercent, Balance.Dev.RivalHoldOffset and Balance.Dev.RivalRackTypes.
  - EDGE CASES:
    - **A hit while the carrier stands on the victim's deck.** Only the carrier's own ship counts.
    - **releaseStolen on a carried chest, from clear.** `_carried` was cleared first, so carrierOf is nil: there is no toast and no endCarry, and clear restores the speed.
    - **On death.** The carry ends inside stowInto or floatItem (endCarry with restore), and onCarrierDown then only unwatches.
    - **A victim's float.** Only the victim can pick it up (ForUserId = originUserId). Its pickupPos is the float point, so the victim's stow works within 250 studs of where it floats. While it floats, hasAny(victim) is true (BankFirst, for up to 180 s).
    - **A reclaim.** The fields clear inside grabFromRack. The chest then follows the M4 death and drop rules as the grabber's own, and banks as own.
    - **A held stolen chest with no victim ship** is lost (Risk Areas, LOW).
    - **The floating cap** (`Cargo.FloatingLootMax` 20) can expire the oldest float, as in M4. That is a loss, never a dupe.
  - INTERACTION: StealService (grabFromRack, canGrab, stealableItem, letGoFromShip, dev*), BankService (rackItems, takeForBank, the item fields), HudController (CargoValue).

- **BankService** (luau-scripter). REWRITE the whole Source from mirror 16a with these edits. spend, grantGift, grantChart, popLid, lidBeat, bindShip, devState and devPopLid are byte-identical.
  - Header, after line 14, add: `-- [cycle 17, M5c1] credit splits own and stolen chests (StealRules.bankSplit); an open-sea bank with an own chest ends one protected voyage; salvage pays a victim after the items left the rack; endProtection (the grab) and isBusy. Also requires StealRules.`
  - After `local ShipRegistry = require(script.Parent.ShipRegistry)`, add `local StealRules = require(script.Parent.StealRules) -- [cycle 17]`.
  - After `local CHART_REFUSED = "refused"`, add `local OPEN_SEA_MODE = "OpenSea" -- [cycle 17] the protected-voyage decrement runs in this mode only`.
  - Replace `credit` (:114-139) with:
```lua
-- The one credit write (the BankPrompt handler only). It refuses a bad payout itself, then one
-- in-memory update. Own chests (M4): doubloons and stats.valueBanked += ownPayout, stats.chestsBanked
-- += ownCount, stats.voyagesBanked += 1, and [cycle 17] in OpenSea mode one protected voyage ends.
-- Stolen chests: doubloons += stolenPayout and stats.robberies += robberies, nothing else. A Harbor
-- rack holds no stolen chest, so it writes exactly the M4 four fields. Returns (committed, the last
-- protected voyage ended).
local function credit(player: Player, split: StealRules.BankSplit, openSea: boolean): (boolean, boolean)
	local payout = split.ownPayout + split.stolenPayout
	if
		not (
			type(payout) == "number"
			and payout == payout
			and math.abs(payout) ~= math.huge
			and payout % 1 == 0
			and payout > 0
			and payout <= Balance.Bank.MaxPayout
		)
	then
		warn("BankService: credit refused: bad payout")
		return false, false
	end
	local protectionEnded = false
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		protectionEnded = false
		draft.doubloons += payout
		if split.ownCount > 0 then
			draft.stats.valueBanked += split.ownPayout
			draft.stats.chestsBanked += split.ownCount
			draft.stats.voyagesBanked += 1
			if openSea and draft.stats.protectedVoyagesLeft > 0 then
				draft.stats.protectedVoyagesLeft -= 1
				protectionEnded = draft.stats.protectedVoyagesLeft == 0
			end
		end
		if split.robberies > 0 then
			draft.stats.robberies += split.robberies
		end
	end)
	return ok, ok and protectionEnded
end
```
  - After `BankService.spend`, add:
```lua
-- [cycle 17, M5c1] A lid pop is running on this ship (StealService: no grab mid-bank).
function BankService.isBusy(ship: Model): boolean
	return _bankBusy[ship] == true
end

-- [cycle 17, M5c1] A victim's salvage, after the thief's bank removed the chest (onBankPrompt), or the
-- Studio RivalBank. One update: doubloons += amount, stats.timesRobbed += 1, then the toast. Never
-- retried, so never paid twice.
function BankService.salvage(player: Player, amount: number): boolean
	if not isWholeAmount(amount, Balance.Bank.MaxPayout) or player.Parent ~= Players then
		return false
	end
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		draft.doubloons += amount
		draft.stats.timesRobbed += 1
	end)
	if ok then
		notify(player, "Salvage", amount)
	end
	return ok
end

-- [cycle 17, M5c1] The grab ends the thief's protection early (StealService, after CargoService.canGrab
-- and before the chest moves).
function BankService.endProtection(player: Player): boolean
	return PlayerData.update(player, function(draft: PlayerData.Profile)
		if draft.stats.protectedVoyagesLeft > 0 then
			draft.stats.protectedVoyagesLeft = 0
		end
	end)
end
```
  - In `onBankPrompt`, replace everything from `local payout = 0` through `task.spawn(lidBeat, player, ship, models)` with:
```lua
	-- [cycle 17, M5c1] The split (StealRules.bankSplit). On a Harbor rack it is the M4 sum.
	local entries: { StealRules.BankItem } = {}
	for _, item in items do
		if not isWholeAmount(item.value, Balance.Bank.MaxPayout) then
			warn("BankService: a " .. item.typeId .. " chest has a bad value; bank refused")
			return
		end
		table.insert(entries, {
			value = item.value,
			stolenFromUserId = item.stolenFromUserId,
			payoutPercent = item.payoutPercent,
		})
	end
	local split = StealRules.bankSplit(entries, player.UserId, Balance.Steal.SalvagePercent)
	local payout = split.ownPayout + split.stolenPayout
	if payout > Balance.Bank.MaxPayout then
		warn("BankService: payout " .. payout .. " is above Bank.MaxPayout; bank refused")
		return
	end
	-- One synchronous block: the profile changes, then the items leave the rack in the same frame,
	-- so a leave, a despawn or a second prompt during the pop finds nothing to float, hold or bank.
	local committed, protectionEnded =
		credit(player, split, ShipRegistry.serverMode() == OPEN_SEA_MODE)
	if not committed then
		notify(player, "NotSavingBank")
		return
	end
	local models = CargoService.takeForBank(ship, items)
	_bankBusy[ship] = true
	_lastPops[player.UserId] = 0
	notify(player, "Banked", payout)
	-- [cycle 17] Salvage, once per stolen chest, after the items left _items in this frame.
	for _, owed in split.salvage do
		local victim = Players:GetPlayerByUserId(owed.userId)
		if victim then
			BankService.salvage(victim, owed.amount)
		end
	end
	if protectionEnded then
		task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, player, "ProtectionOver")
	end
	task.spawn(lidBeat, player, ship, models)
```
  - EDGE CASES:
    - A rack of stolen chests only banks with voyagesBanked unchanged and no decrement.
    - A synthetic victim (key < 0) is never a Player, so it gets no salvage.
    - A victim who has left gets none.
    - A victim whose session cannot write: salvage returns false and the salvage is lost.

- **HullService** (luau-scripter). MODIFY (multi_edit):
  - After header line 11, add `-- [cycle 17, M5c1] On an open-sea server a player's ball may land on a player ship when StealService's PvP decider allows it (setPvpDecider; rules 2-3). No sink credit, no PracticeHits, no ShipsSunk.`
  - After `local FULL_WATER = 1 -- water at this level sinks the ship`, add `local OPEN_SEA_MODE = "OpenSea" -- [cycle 17] rules 2-3 run in this mode only`.
  - After `local _initialized = false`, add `local _pvpDecider: ((ship: Model, shooter: Player, firingShip: Model) -> boolean)? = nil -- [cycle 17] StealService (OpenSea)`.
  - In applyHit's comment, replace `-- 2. [M5] inside a SafeZone: no hit;\n-- 3. a player's ball hits only an AI ship (until M5's rules);` with `-- 2. [cycle 17] OpenSea: a player's ball on a player ship lands only when the PvP decider allows it\n--    (StealRules.hitAllowed);\n-- 3. otherwise (Harbor) a player's ball hits only an AI ship;`.
  - Replace:
```lua
	-- [M5] a hull inside a SafeZone takes no hit here.
	if shooter ~= nil then
```
    with:
```lua
	-- [cycle 17, M5c1] Rules 2-3, OpenSea mode only: a player's ball on a player ship lands only when
	-- StealService's decider allows it (the target HullRoot outside every SafeZone grown by 40, and
	-- neither shooter nor target Protected). No decider: no hit (fail closed). Harbor mode never enters
	-- this branch, so the M2 rules below run unchanged there.
	if shooter ~= nil and not isAiShip(ship) and ShipRegistry.serverMode() == OPEN_SEA_MODE then
		local decide = _pvpDecider
		if decide == nil or not decide(ship, shooter, firingShip) then
			return false
		end
	elseif shooter ~= nil then
```
    Everything after it is unchanged. A landed PvP hit takes the `state.isPlayerShip` branch (the owner's Leak) and never `_hitters`, so there is no sink credit.
  - After `HullService.onSunk`, add:
```lua
-- [cycle 17, M5c1] StealService only, once, on an open-sea server: the PvP hit rule (rules 2-3).
function HullService.setPvpDecider(decider: (ship: Model, shooter: Player, firingShip: Model) -> boolean)
	_pvpDecider = decider
end
```
  - EDGE CASES:
    - The decider treats a shooter who has left as Protected (canWrite is false), so there is no hit.
    - waterCap is unchanged: PvP holes stop at 0.8.

- **StealService** (luau-scripter). NEW ModuleScript `ServerScriptService.Services.StealService`:
```lua
--!strict
-- StealService [cycle 17, M5c1]: the steal layer on an open-sea server (architecture "Steal rules").
-- It owns the runtime StealPrompt on each player ship's RackBase.StealPoint (present only while the
-- ship can be robbed), the grab's server checks and server-side hold timing, each ship's shield
-- deadline and Protected state (server memory only, never an attribute), the pair lock, the PvP
-- decider it hands to HullService, and the let-go on a landed hit on a carrier's own ship.
-- CargoService holds and places every item; BankService makes every saved write. On a Harbor server
-- (every live server while Balance.Server.OpenSeaEnabled is false) init returns after its config
-- asserts: no prompt, listener or decider exists. Studio only: dev() for the DevHooks drills. Only
-- Main requires it.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BankService = require(script.Parent.BankService)
local BoardingService = require(script.Parent.BoardingService)
local CargoService = require(script.Parent.CargoService)
local HullService = require(script.Parent.HullService)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)
local StealRules = require(script.Parent.StealRules)

local OPEN_SEA_MODE = "OpenSea"
local PROMPT_KEY = "StealPrompt"
local PROMPT_NAME = "StealPrompt"
local POINT_NAME = "StealPoint"
local RACK_BASE_NAME = "RackBase"
local HULL_ROOT_NAME = "HullRoot"
local BANK_ZONE_TAG = "BankZone"
local SAFE_ZONE_TAG = "SafeZone"
local NOT_OWN_SHIP_ATTRIBUTE = "NotOwnShip"
local WHEN_EMPTY_HANDED_ATTRIBUTE = "WhenEmptyHanded"
local PROMPT_ACTION_TEXT = "🧰 Grab"
local PORT_SIDE = "port"
local RIVAL_TARGET = "rival"

type ShipSteal = {
	ship: Model,
	rack: BasePart,
	point: Attachment,
	prompt: ProximityPrompt?,
	connections: { RBXScriptConnection },
}
type Hold = { prompt: ProximityPrompt, at: number, endedAt: number?, standing: boolean }
type Rival = { key: number, ship: Model, tier: number }

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("StealService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local StealService = {}

local _initialized = false
local _live = false -- an open-sea server with steal on
local _ships: { [Model]: ShipSteal } = {}
local _shieldUntil: { [Model]: number } = {} -- the shield deadline (GetServerTimeNow seconds); never an attribute
local _protected: { [Model]: boolean } = {} -- the last refreshed Protected state; never an attribute
local _holds: { [Player]: Hold } = {}
local _pairLocks: { [string]: number } = {} -- "thiefKey:victimKey" -> os.clock() until
local _lastResult: { [Player]: string } = {} -- the last grab outcome (DevHooks Steal reads it)
local _lastPvp = "" -- the PvP decider's last verdict (DevHooks Steal reads it)
local _warned: { [Model]: boolean } = {}
local _rival: Rival? = nil -- Studio only: the one live synthetic rival
local _rivalCount = 0 -- Studio only
local _accumulator = 0

local function notify(player: Player?, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if player ~= nil and messageIndex ~= nil and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

-- A player's UserId, a Studio rival's negative key, or 0 (an AI ship).
local function ownerKeyOf(ship: Model): number
	local key = ship:GetAttribute("OwnerUserId")
	return if typeof(key) == "number" then key else 0
end

local function shieldUntilOf(ship: Model): number
	return _shieldUntil[ship] or 0
end

local function pairKey(thiefKey: number, victimKey: number): string
	return tostring(thiefKey) .. ":" .. tostring(victimKey)
end

local function inGrownZone(point: Vector3): boolean
	return ShipRegistry.inSafeZoneGrown(point, Balance.Steal.SafeZoneMarginStuds)
end

local function isRivalShip(ship: Model): boolean
	local rival = _rival
	return rival ~= nil and rival.ship == ship
end

-- Protected, failing closed: a session that cannot write, or protected voyages left (owner only
-- until M5d).
local function isPlayerProtected(player: Player): boolean
	local profile = if PlayerData.canWrite(player) then PlayerData.get(player) else nil
	return StealRules.isProtected(
		profile ~= nil,
		if profile then profile.stats.protectedVoyagesLeft else 0
	)
end

-- A Studio rival is never Protected; any other ownerless ship (AI, released) always is.
local function isShipProtected(ship: Model): boolean
	local owner = ShipRegistry.getOwner(ship)
	if owner then
		return isPlayerProtected(owner)
	end
	return not isRivalShip(ship)
end

local function tierOfShip(ship: Model): number
	local rival = _rival
	if rival ~= nil and rival.ship == ship then
		return rival.tier
	end
	return StealRules.tierOf(ShipRegistry.getOwner(ship))
end

-- The root or its lead point within reach of StealPoint (the engine measures the prompt the same way).
local function inStealReach(root: BasePart, entry: ShipSteal, hullRoot: BasePart?): boolean
	local target = entry.point.WorldPosition
	local reach = Balance.Steal.PromptMaxDistance + Balance.Steal.ServerSlackStuds
	if (root.Position - target).Magnitude <= reach then
		return true
	end
	if hullRoot == nil then
		return false
	end
	local lead = root.Position
		+ hullRoot:GetVelocityAtPosition(root.Position) * Balance.Boarding.LagLeadSeconds
	return (lead - target).Magnitude <= reach
end

-- The ray's origin: the root lifted Steal.RayLiftStuds (clears the Capstan; still inside the hull).
local function rayOrigin(root: BasePart): Vector3
	return root.Position + Vector3.new(0, Balance.Steal.RayLiftStuds, 0)
end

-- The rack ray: from origin to StealPoint (plus RayOvershootStuds), the target ship only. Clear when
-- the first hit is RackBase (rack chests are CanQuery false).
local function rackRay(entry: ShipSteal, origin: Vector3): (boolean, string)
	local offset = entry.point.WorldPosition - origin
	local distance = offset.Magnitude
	if distance == 0 then
		return false, "none"
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { entry.ship }
	params.IgnoreWater = true
	local result = workspace:Raycast(
		origin,
		offset.Unit * (distance + Balance.Steal.RayOvershootStuds),
		params
	)
	local hit = if result then result.Instance else nil
	return hit == entry.rack, if hit then hit.Name else "none"
end

local function shipOpen(entry: ShipSteal, protected: boolean): boolean
	local ship = entry.ship
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	return hullRoot ~= nil
		and StealRules.shipOpen({
			sinking = ship:GetAttribute("Sinking") == true,
			bankBusy = BankService.isBusy(ship),
			protected = protected,
			now = serverNow(),
			shieldUntil = shieldUntilOf(ship),
			inZone = inGrownZone(hullRoot.Position),
			hasStealable = CargoService.canGrab(ship),
		})
end

local function dropPrompt(entry: ShipSteal)
	for _, connection in entry.connections do
		connection:Disconnect()
	end
	table.clear(entry.connections)
	local prompt = entry.prompt
	entry.prompt = nil
	if prompt then
		prompt:Destroy()
	end
end

local function onHoldBegan(player: Player, entry: ShipSteal, prompt: ProximityPrompt)
	_holds[player] = {
		prompt = prompt,
		at = os.clock(),
		endedAt = nil,
		standing = BoardingService.standingOn(player, entry.ship),
	}
end

local function onHoldEnded(player: Player, prompt: ProximityPrompt)
	local hold = _holds[player]
	if hold ~= nil and hold.prompt == prompt and hold.endedAt == nil then
		hold.endedAt = os.clock()
	end
end

local function grabFacts(thief: Player, entry: ShipSteal, prompt: ProximityPrompt): StealRules.GrabFacts
	local ship = entry.ship
	local parts = BoardingService.getCharacter(thief)
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local hold = _holds[thief]
	local clock = os.clock()
	local steal = Balance.Steal
	return {
		mode = ShipRegistry.serverMode(),
		character = parts ~= nil and parts.humanoid.SeatPart == nil,
		carrying = CargoService.isCarrying(thief),
		ownShip = ownerKeyOf(ship) == thief.UserId or ShipRegistry.getOwner(ship) == thief,
		sinking = ship:GetAttribute("Sinking") == true,
		bankBusy = BankService.isBusy(ship),
		protected = isShipProtected(ship),
		now = serverNow(),
		shieldUntil = shieldUntilOf(ship),
		pairLocked = (_pairLocks[pairKey(thief.UserId, ownerKeyOf(ship))] or 0) > clock,
		targetInZone = hullRoot == nil or inGrownZone(hullRoot.Position),
		thiefInZone = parts == nil or inGrownZone(parts.root.Position),
		standing = parts ~= nil and BoardingService.standingOn(thief, ship),
		inReach = parts ~= nil and inStealReach(parts.root, entry, hullRoot),
		rayClear = parts ~= nil and (rackRay(entry, rayOrigin(parts.root))),
		holdOk = hold ~= nil
			and hold.prompt == prompt
			and hold.standing
			and StealRules.holdOk(
				hold.at,
				hold.endedAt,
				clock,
				steal.GrabHoldSeconds,
				steal.HoldFraction,
				steal.HoldGraceSeconds
			),
		writable = PlayerData.canWrite(thief),
		hasStealable = CargoService.canGrab(ship),
	}
end

-- StealPrompt.Triggered: the rate limit first, then every check (StealRules.grabRefusal, silent), then
-- one frame: the end of the thief's protection, the grab, the shield, the pair lock, the toasts.
local function onGrab(thief: Player, entry: ShipSteal, prompt: ProximityPrompt)
	if not RateLimiter.allow(thief, PROMPT_KEY) then
		return
	end
	if entry.prompt ~= prompt or _ships[entry.ship] ~= entry then
		return
	end
	local refusal = StealRules.grabRefusal(grabFacts(thief, entry, prompt))
	if refusal ~= nil then
		_lastResult[thief] = "refused " .. refusal
		return
	end
	local ship = entry.ship
	local victimKey = ownerKeyOf(ship)
	local wasProtected = isPlayerProtected(thief)
	if wasProtected and not BankService.endProtection(thief) then
		_lastResult[thief] = "refused notsaving"
		return
	end
	local steal = Balance.Steal
	local percent = StealRules.payoutPercent(
		StealRules.tierOf(thief),
		tierOfShip(ship),
		steal.LevelGapThreshold,
		steal.LowTargetPayoutPercent
	)
	local item = CargoService.grabFromRack(thief, ship, percent)
	if item == nil then
		warn("StealService: a checked grab found nothing to move on " .. ship.Name)
		_lastResult[thief] = "refused nothing"
		return
	end
	_shieldUntil[ship] = serverNow() + steal.ShieldSeconds
	_pairLocks[pairKey(thief.UserId, victimKey)] = os.clock() + steal.RepeatVictimLockSeconds
	_holds[thief] = nil
	dropPrompt(entry)
	_lastResult[thief] = "grabbed uid=" .. tostring(item.uid)
	notify(thief, "GrabbedChest")
	notify(ShipRegistry.getOwner(ship), "Raided")
	if wasProtected then
		task.delay(steal.ProtectionToastDelaySeconds, notify, thief, "ProtectionOver")
	end
end

local function makePrompt(entry: ShipSteal)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = PROMPT_ACTION_TEXT
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = Balance.Steal.GrabHoldSeconds
	prompt.MaxActivationDistance = Balance.Steal.PromptMaxDistance
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute(NOT_OWN_SHIP_ATTRIBUTE, true)
	prompt:SetAttribute(WHEN_EMPTY_HANDED_ATTRIBUTE, true)
	table.insert(
		entry.connections,
		prompt.PromptButtonHoldBegan:Connect(function(player: Player)
			onHoldBegan(player, entry, prompt)
		end)
	)
	table.insert(
		entry.connections,
		prompt.PromptButtonHoldEnded:Connect(function(player: Player)
			onHoldEnded(player, prompt)
		end)
	)
	table.insert(
		entry.connections,
		prompt.Triggered:Connect(function(player: Player)
			onGrab(player, entry, prompt)
		end)
	)
	entry.prompt = prompt
	prompt.Parent = entry.point
end

-- Protected follows the owner (server memory); the prompt exists exactly while the ship can be robbed.
local function refreshShip(entry: ShipSteal)
	local ship = entry.ship
	local protected = isShipProtected(ship)
	_protected[ship] = protected
	local open = shipOpen(entry, protected)
	if open and entry.prompt == nil then
		makePrompt(entry)
	elseif not open and entry.prompt ~= nil then
		dropPrompt(entry)
	end
end

-- The spawn listener (OpenSea only): every player ship and Studio rival gets RackBase.StealPoint.
local function bindShip(ship: Model)
	if ownerKeyOf(ship) == 0 or _ships[ship] ~= nil then
		return
	end
	local rack = findPart(ship, RACK_BASE_NAME)
	if rack == nil then
		warn("StealService: " .. ship.Name .. " has no RackBase")
		return
	end
	local point = Instance.new("Attachment")
	point.Name = POINT_NAME
	point.Position = Balance.Steal.StealPointOffset
	point.Parent = rack
	local entry: ShipSteal = { ship = ship, rack = rack, point = point, prompt = nil, connections = {} }
	_ships[ship] = entry
	refreshShip(entry)
end

local function unbindShip(ship: Model)
	local entry = _ships[ship]
	if entry then
		dropPrompt(entry)
		_ships[ship] = nil
	end
	_shieldUntil[ship] = nil
	_protected[ship] = nil
	_warned[ship] = nil
	if isRivalShip(ship) then
		_rival = nil
	end
end

-- HullService.onHit: a landed hit on a carrier's own ship lets go what that carrier holds.
local function onHit(ship: Model, _shooter: Player?, _firingShip: Model)
	CargoService.letGoFromShip(ship)
end

-- HullService's PvP decider (rules 2-3). StealRules.hitAllowed decides; the verdict is kept for the
-- Studio Steal read only.
local function pvpAllowed(ship: Model, shooter: Player, _firingShip: Model): boolean
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	if hullRoot == nil then
		_lastPvp = "refused nohull"
		return false
	end
	local facts: StealRules.HitFacts = {
		mode = ShipRegistry.serverMode(),
		targetInZone = inGrownZone(hullRoot.Position),
		shooterProtected = isPlayerProtected(shooter),
		targetProtected = isShipProtected(ship),
	}
	local allowed = StealRules.hitAllowed(facts)
	_lastPvp = if allowed
		then "allowed"
		elseif facts.mode ~= OPEN_SEA_MODE then "refused mode"
		elseif facts.targetInZone then "refused zone"
		elseif facts.shooterProtected then "refused shooter"
		else "refused target"
	return allowed
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Steal.CheckHz then
		return
	end
	_accumulator = 0
	for ship, entry in _ships do
		local ok, err = pcall(refreshShip, entry)
		if not ok and not _warned[ship] then
			_warned[ship] = true -- one line per ship
			warn("StealService: refresh failed for " .. ship.Name .. ": " .. tostring(err))
		end
	end
	local clock = os.clock()
	for key, untilClock in _pairLocks do
		if clock >= untilClock then
			_pairLocks[key] = nil
		end
	end
	local stale = Balance.Steal.GrabHoldSeconds + Balance.Steal.HoldGraceSeconds
	for player, hold in _holds do
		if clock - hold.at > stale then
			_holds[player] = nil
		end
	end
end

-- Every BankZone's flat corners lie inside a SafeZone shrunk by the margin (no grab mid-bank by
-- geometry). Outposts arrive in M5e; a failure keeps steal off.
local function bankZonesInsideShrunkSafeZones(): boolean
	local margin = Balance.Steal.SafeZoneMarginStuds
	for _, zone in CollectionService:GetTagged(BANK_ZONE_TAG) do
		if zone:IsA("BasePart") then
			local half = zone.Size * 0.5
			for _, corner in
				{
					Vector3.new(half.X, 0, half.Z),
					Vector3.new(-half.X, 0, half.Z),
					Vector3.new(half.X, 0, -half.Z),
					Vector3.new(-half.X, 0, -half.Z),
				}
			do
				if not ShipRegistry.inSafeZoneGrown(zone.CFrame:PointToWorldSpace(corner), -margin) then
					return false
				end
			end
		end
	end
	return true
end

-- Main's leave: the hold record only (CargoService.clear already let go any stolen chest). Pair locks
-- stay: they are keyed by UserId and outlive a rejoin in this server.
function StealService.clear(player: Player)
	_holds[player] = nil
	_lastResult[player] = nil
end

-- Studio DevHooks -------------------------------------------------------------------------------

-- A rival spot must be open water: no colliding part (a pier, a bollard) in a hull-sized box. Ships,
-- loose chests, characters, terrain water and the zone volumes are not obstacles.
local function rivalSpotBlocked(pivot: CFrame): boolean
	local exclude: { Instance } = { workspace.Terrain }
	for _, folderName in { "Ships", "Loot" } do
		local folder = workspace:FindFirstChild(folderName)
		if folder then
			table.insert(exclude, folder)
		end
	end
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(exclude, other.Character)
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	local box = pivot * Balance.Dev.RivalClearanceOffset
	for _, part in workspace:GetPartBoundsInBox(box, Balance.Dev.RivalClearanceSize, params) do
		if
			part.CanCollide
			and not CollectionService:HasTag(part, SAFE_ZONE_TAG)
			and not CollectionService:HasTag(part, BANK_ZONE_TAG)
		then
			return true
		end
	end
	return false
end

local function devSpawnRival(player: Player, tier: unknown, side: unknown): string
	local tierNumber = if tier == nil then 0 else tier
	if
		type(tierNumber) ~= "number"
		or tierNumber % 1 ~= 0
		or math.abs(tierNumber) > Balance.Dev.RivalMaxTier
	then
		return "bad tier"
	end
	local own = ShipRegistry.getShip(player)
	local ownRoot = if own then findPart(own, HULL_ROOT_NAME) else nil
	if ownRoot == nil then
		return "no ship"
	end
	local sign = if side == PORT_SIDE then -1 else 1
	local _, yaw, _ = ownRoot.CFrame:ToOrientation()
	local spot = ownRoot.CFrame:PointToWorldSpace(Vector3.new(sign * Balance.Dev.RivalAbeamStuds, 0, 0))
	local pivot = CFrame.new(spot.X, ownRoot.Position.Y, spot.Z) * CFrame.fromOrientation(0, yaw, 0)
	if inGrownZone(pivot.Position) then
		return "refused safezone"
	end
	if rivalSpotBlocked(pivot) then
		return "refused blocked"
	end
	local previous = _rival
	if previous then
		_rival = nil
		ShipRegistry.devDespawnRival(previous.ship)
	end
	_rivalCount += 1
	local key = Balance.Dev.RivalKeyBase - _rivalCount
	local ship = ShipRegistry.devSpawnRival(key, pivot)
	if ship == nil then
		return "none"
	end
	local count, value = CargoService.devRivalRack(ship)
	_rival = { key = key, ship = ship, tier = tierNumber :: number }
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	return string.format(
		"rival=%s key=%d tier=%d cargo=%d value=%d inSafe=false",
		ship.Name,
		key,
		tierNumber :: number,
		count,
		value
	)
end

local function devRaidMe(player: Player): string
	local rival = _rival
	if rival == nil or rival.ship.Parent == nil then
		return "refused norival"
	end
	local ship = ShipRegistry.getShip(player)
	local hullRoot = if ship then findPart(ship, HULL_ROOT_NAME) else nil
	if ship == nil or hullRoot == nil then
		return "refused noship"
	end
	local top = CargoService.stealableItem(ship)
	local refusal = StealRules.grabRefusal({
		mode = ShipRegistry.serverMode(),
		character = true,
		carrying = false,
		ownShip = false,
		sinking = ship:GetAttribute("Sinking") == true,
		bankBusy = BankService.isBusy(ship),
		protected = isShipProtected(ship),
		now = serverNow(),
		shieldUntil = shieldUntilOf(ship),
		pairLocked = (_pairLocks[pairKey(rival.key, player.UserId)] or 0) > os.clock(),
		targetInZone = inGrownZone(hullRoot.Position),
		thiefInZone = false,
		standing = true,
		inReach = true,
		rayClear = true,
		holdOk = true,
		writable = true,
		hasStealable = top ~= nil and CargoService.canGrab(ship),
	})
	if refusal ~= nil then
		return "refused " .. refusal
	end
	local slot = if top then top.slot else nil
	local steal = Balance.Steal
	local percent = StealRules.payoutPercent(
		rival.tier,
		StealRules.tierOf(player),
		steal.LevelGapThreshold,
		steal.LowTargetPayoutPercent
	)
	local item = CargoService.devSynthGrab(rival.key, rival.ship, ship, percent)
	if item == nil then
		return "refused nothing"
	end
	_shieldUntil[ship] = serverNow() + steal.ShieldSeconds
	_pairLocks[pairKey(rival.key, player.UserId)] = os.clock() + steal.RepeatVictimLockSeconds
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	notify(player, "Raided")
	return string.format(
		"grabbed uid=%d type=%s slot=%d shieldLeft=%d",
		item.uid,
		item.typeId,
		slot or 0,
		steal.ShieldSeconds
	)
end

local function devRivalBank(): string
	local rival = _rival
	local item = if rival then CargoService.devSynthTake(rival.key) else nil
	if item == nil then
		return "none"
	end
	local salvage = StealRules.salvageOf(item.value, Balance.Steal.SalvagePercent)
	local victim = Players:GetPlayerByUserId(item.stolenFromUserId or 0)
	local paid = victim ~= nil and BankService.salvage(victim, salvage)
	return string.format("banked salvage=%d paid=%s", if paid then salvage else 0, tostring(paid))
end

local function devShieldEnd(player: Player, target: unknown): string
	local rival = _rival
	local ship = if target == RIVAL_TARGET
		then (if rival then rival.ship else nil)
		else ShipRegistry.getShip(player)
	if ship == nil then
		return "none"
	end
	_shieldUntil[ship] = serverNow()
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	return "shield=0"
end

-- The landed-hit let-go on your own ship, exactly as onHit runs it (a rival cannot fire, and a player
-- cannot shell his own ship).
local function devHitOwn(player: Player): string
	local own = ShipRegistry.getShip(player)
	if own == nil then
		return "none"
	end
	return "released=" .. tostring(CargoService.letGoFromShip(own))
end

local function shipView(ship: Model?): { [string]: any }?
	if ship == nil then
		return nil
	end
	local entry = _ships[ship]
	return {
		name = ship.Name,
		key = ownerKeyOf(ship),
		cargo = ship:GetAttribute("CargoCount"),
		value = ship:GetAttribute("CargoValue"),
		protected = _protected[ship],
		shieldLeft = math.max(0, math.floor(shieldUntilOf(ship) - serverNow())),
		prompt = entry ~= nil and entry.prompt ~= nil,
		hull = ship:GetAttribute("HullHealth"),
		sinking = ship:GetAttribute("Sinking") == true,
	}
end

local function devRead(player: Player): string
	local rival = _rival
	local lockCount = 0
	for _ in _pairLocks do
		lockCount += 1
	end
	return HttpService:JSONEncode({
		mode = ShipRegistry.serverMode(),
		own = shipView(ShipRegistry.getShip(player)),
		rival = shipView(if rival then rival.ship else nil),
		rivalTier = if rival then rival.tier else nil,
		onRival = rival ~= nil and BoardingService.standingOn(player, rival.ship),
		last = _lastResult[player] or "",
		pvp = _lastPvp,
		holding = _holds[player] ~= nil,
		pairLocks = lockCount,
		cargo = CargoService.devStealState(player),
	})
end

local function devRay(player: Player): string
	local rival = _rival
	local entry = if rival then _ships[rival.ship] else nil
	local parts = BoardingService.getCharacter(player)
	if entry == nil or parts == nil then
		return "none"
	end
	local clear, hitName = rackRay(entry, rayOrigin(parts.root))
	return string.format("hit=%s clear=%s", hitName, tostring(clear))
end

-- Studio DevHooks only (Main): SpawnRival, RaidMe, RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal,
-- StealRay.
function StealService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("StealService.dev is Studio only")
	end
	if not _live then
		return "dark"
	end
	if op == "SpawnRival" then
		return devSpawnRival(player, first, second)
	elseif op == "RaidMe" then
		return devRaidMe(player)
	elseif op == "RivalLetGo" then
		local rival = _rival
		return if rival then CargoService.devSynthLetGo(rival.key) else "none"
	elseif op == "RivalBank" then
		return devRivalBank()
	elseif op == "ShieldEnd" then
		return devShieldEnd(player, first)
	elseif op == "HitOwn" then
		return devHitOwn(player)
	elseif op == "Steal" then
		return devRead(player)
	elseif op == "StealRay" then
		return devRay(player)
	end
	return "unknown op"
end

-- Config asserts on every server (a bad row stops the boot), then the binds on an open-sea server only.
function StealService.init()
	if _initialized then
		return
	end
	_initialized = true
	local steal = Balance.Steal
	assert(
		Balance.NewPlayer.ProtectedVoyages == PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft,
		"StealService: NewPlayer.ProtectedVoyages differs from PlayerSchema's default"
	)
	assert(
		steal.SalvagePercent % 1 == 0 and steal.SalvagePercent > 0 and steal.SalvagePercent < 100,
		"StealService: Steal.SalvagePercent must be a whole number in 1..99"
	)
	assert(
		steal.LowTargetPayoutPercent % 1 == 0
			and steal.LowTargetPayoutPercent > 0
			and steal.LowTargetPayoutPercent <= 100,
		"StealService: Steal.LowTargetPayoutPercent must be a whole number in 1..100"
	)
	local minValue = math.huge
	for _, row in Content.TreasureTypes do
		minValue = math.min(minValue, row.Value)
	end
	assert(
		StealRules.thiefPayout(minValue, steal.LowTargetPayoutPercent, steal.SalvagePercent) >= 1
			and StealRules.salvageOf(minValue, steal.SalvagePercent) >= 1,
		"StealService: the smallest chest must pay at least 1 to the thief and to the victim"
	)
	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		return -- Harbor: nothing binds (every live server before M5g)
	end
	if not bankZonesInsideShrunkSafeZones() then
		warn("StealService: a BankZone reaches within Steal.SafeZoneMarginStuds of a SafeZone edge; steal and PvP hits stay off")
		return
	end
	_live = true
	HullService.setPvpDecider(pvpAllowed)
	HullService.onHit(onHit)
	-- A spawn listener that throws would abort the spawn: the bind runs in pcall.
	ShipRegistry.onShipSpawned(function(ship: Model)
		local ok, err = pcall(bindShip, ship)
		if not ok then
			warn("StealService: binding " .. ship.Name .. " failed: " .. tostring(err))
		end
	end)
	ShipRegistry.onShipDespawning(unbindShip)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(StealService)
```
  - EDGE CASES:
    - **HoldEnded may fire before or after Triggered.** The record keeps `endedAt`, and `holdOk` judges the duration.
    - **The prompt is destroyed inside its own Triggered.** Its connections are disconnected first.
    - **Two thieves in one frame.** The first sets the shield, so the second refuses on the shield.
    - **A thief who leaves mid-hold.** clear drops the record, and the stale sweep also drops it after 3.5 s.
    - **An exploit-style Triggered with no hold** has no record and refuses on the hold. A normal Studio client cannot produce one, so the pure holdOk rows prove it.
    - **A respawned ship** is a new Model, so it starts unshielded. The pair lock still binds the same thief.
    - **The prompt's presence shows every client that a ship can be robbed now.** That is the gameplay cue. Who was robbed, and who is new, stays server-side.
  - INTERACTION: HullService (the decider, onHit), CargoService, BankService, PlayerData (canWrite, get), ShipRegistry, BoardingService.standingOn, RateLimiter.

- **Main** (luau-scripter). MODIFY (multi_edit):
  - Header, after line 16: `-- [cycle 17, M5c1] StealService: init after ChartService (it binds only on an open-sea server), StealService.clear after CargoService.clear in a leave, and DevHooks SpawnRival, RaidMe, RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal and StealRay.`
  - After `local ChartService = require(script.Parent.Services.ChartService)`, add `local StealService = require(script.Parent.Services.StealService) -- [cycle 17, M5c1]`.
  - After `ChartService.init() -- [cycle 12] …`, add `StealService.init() -- [cycle 17, M5c1] config asserts; binds only on an open-sea server`.
  - In `leave`, at the end of the comment `-- so nothing of theirs is left for anyone, and the despawn below finds no rack to hold.`, add ` [cycle 17] A stolen chest lets go to its victim instead (CargoService.releaseStolen).`
  - In `leave`, after the `CargoService.clear` line, add `safeCall("StealService.clear", StealService.clear, player) -- [cycle 17] the hold record (CargoService.clear already let go any stolen chest)`.
  - In `onDevInvoke`, before `elseif op == "Mode" then`, add:
```lua
	elseif
		op == "SpawnRival"
		or op == "RaidMe"
		or op == "RivalLetGo"
		or op == "RivalBank"
		or op == "ShieldEnd"
		or op == "HitOwn"
		or op == "Steal"
		or op == "StealRay"
	then
		-- [cycle 17, M5c1] Studio synthetic rivals and steal reads (StealService.dev; OpenSea only). Each
		-- resolves the player by name first.
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		return callDev(op, function(): string
			return StealService.dev(op, target, second, third)
		end)
```
  - EDGE CASES:
    - REQUIRED_REMOTES is unchanged (11).
    - The init order: StealService requires BankService, CargoService and HullService, which all initialise earlier. Its spawn listener runs after CargoService's, so CargoCount is published before the first refresh.

- **HudController** (luau-scripter). MODIFY (multi_edit, 0 new top-level locals):
  - Header, after line 39: `-- - [cycle 17] the NotOwnShip prompt filter (the StealPrompt) and, OpenSea only, bug #55's nearest-wins rule for your hatch AshorePrompt, BailPrompt, RepairPrompts and CannonPrompts (in CARGO and _cargo).`
  - In `CARGO`, after `ForUserIdAttribute = "ForUserId",`, add:
```lua
	NotOwnShipAttribute = "NotOwnShip", -- [cycle 17] the StealPrompt: never on your own or your crew's ship
	AshorePromptName = "AshorePrompt", -- [cycle 17, bug #55] the E group on your own ship
	CannonPromptName = "CannonPrompt",
	BailPromptName = "BailPrompt",
	RepairPromptName = "RepairPrompt",
```
  - In `type CargoHud`, after `promptAllows: (prompt: ProximityPrompt) -> boolean,`, add:
```lua
	exclusive: ProximityPrompt?, -- [cycle 17, bug #55] the group member that shows; nil outside OpenSea
	exclusiveBusy: boolean, -- true while refreshExclusive asks the other filters
	inExclusiveGroup: (prompt: ProximityPrompt) -> boolean,
	refreshExclusive: (
		allowed: (ProximityPrompt) -> boolean,
		position: (ProximityPrompt) -> Vector3?
	) -> boolean,
```
  - In the `_cargo` literal, after `treasureRowDone = false,`, add `exclusive = nil,` and `exclusiveBusy = false,`.
  - In `filtered`, after `or prompt:GetAttribute(CARGO.ForChartSpotAttribute) ~= nil`, add `or prompt:GetAttribute(CARGO.NotOwnShipAttribute) ~= nil`.
  - In `promptAllows`, replace the unique tail
```lua
		if chartSpot ~= nil and chartSpot ~= localPlayer:GetAttribute(CARGO.ChartSpotAttribute) then
			return false
		end
		return true
```
    with:
```lua
		if chartSpot ~= nil and chartSpot ~= localPlayer:GetAttribute(CARGO.ChartSpotAttribute) then
			return false
		end
		-- [cycle 17, M5c1] NotOwnShip (the StealPrompt): hidden on your own ship and your crew's ship
		-- (cosmetic; StealService refuses on its own). No Harbor prompt carries it.
		if prompt:GetAttribute(CARGO.NotOwnShipAttribute) == true then
			local holderShip = VoxelParts.shipOf(prompt)
			local holderId = if holderShip then holderShip:GetAttribute("ShipId") else nil
			if
				holderShip == nil
				or holderId == ownShipId
				or holderId == localPlayer:GetAttribute("CrewShipId")
			then
				return false
			end
		end
		-- [cycle 17, bug #55] the E group on your own ship shows only its winner (refreshExclusive).
		if
			not _cargo.exclusiveBusy
			and _cargo.exclusive ~= nil
			and prompt ~= _cargo.exclusive
			and _cargo.inExclusiveGroup(prompt)
		then
			return false
		end
		return true
```
  - After the `promptAllows` function field, add:
```lua
	-- [cycle 17, bug #55] Your own ship's HoldHatch AshorePrompt, BailPrompt, RepairPrompts and
	-- CannonPrompts share E, and the engine's OnePerButton shows one of them by camera direction, not
	-- distance.
	inExclusiveGroup = function(prompt: ProximityPrompt): boolean
		local ship = _ownShip
		local name = prompt.Name
		return ship ~= nil
			and (
				name == CARGO.AshorePromptName
				or name == CARGO.CannonPromptName
				or name == CARGO.BailPromptName
				or name == CARGO.RepairPromptName
			)
			and VoxelParts.shipOf(prompt) == ship
	end,

	-- [cycle 17, bug #55] OpenSea only: the nearest group member that every other filter allows and
	-- whose holder is within its MaxActivationDistance of your root wins; true when the winner
	-- changed (the caller refilters). Harbor never sets a winner, so nothing changes there.
	refreshExclusive = function(
		allowed: (ProximityPrompt) -> boolean,
		position: (ProximityPrompt) -> Vector3?
	): boolean
		local winner: ProximityPrompt? = nil
		local root = characterRoot()
		if
			root ~= nil
			and ReplicatedStorage:GetAttribute(CANNON.ServerModeAttribute) == CANNON.OpenSeaMode
		then
			local best = math.huge
			_cargo.exclusiveBusy = true
			for prompt in _trackedPrompts do
				if _cargo.inExclusiveGroup(prompt) and allowed(prompt) then
					local at = position(prompt)
					local distance = if at then (at - root.Position).Magnitude else math.huge
					if distance <= prompt.MaxActivationDistance and distance < best then
						best = distance
						winner = prompt
					end
				end
			end
			_cargo.exclusiveBusy = false
		end
		if winner == _cargo.exclusive then
			return false
		end
		_cargo.exclusive = winner
		return true
	end,
```
  - In `onHeartbeat`, after `refreshInSparring() -- [M2]`, add:
```lua
	-- [cycle 17, bug #55] OpenSea: the nearest allowed prompt of your own ship's E group wins.
	if _cargo.refreshExclusive(promptAllowed, promptPosition) then
		refilterAll()
	end
```
  - READS: ReplicatedStorage.ServerMode; `_trackedPrompts`, `_ownShip`, `ownShipId` and `characterRoot`, which are all declared above `_cargo`. promptAllowed, promptPosition and refilterAll are declared later, so they are passed in as arguments.
  - EDGE CASES:
    - **Expected positions:**
      - at (-5.5, 8, -5), the CannonPort1 prompt wins (4.72 against the hatch's 6.36);
      - at (3, 8, -2), Go ashore wins (6.34 against CannonStarboard1's 7.84);
      - at (5.5, 8, 5) while leaking, the aft cannon wins (4.72 against BailHatch's 7.84);
      - at (0, 8, 3.5), Bail is alone in reach (6.96; the aft seats are at 8.17).
    - **While carrying,** the cannons fail WhenEmptyHanded and Ashore fails WhenAshore, so there is no winner and Stow is untouched.
    - **In safe water** (InSafeZone), the cannons fail the cannon zone, so Ashore and Bail compete only with each other.
    - **An untracked prompt** (one with no filter attribute) is never in `_trackedPrompts`, so it can neither win nor be hidden.
    - **Flicker:** a StealPrompt on your own ship is filtered at DescendantAdded, so it never flickers.

**Cycle 16** (M5b2 Party routing, C-SYSTEMIC). CURRENTLY = mirror 15c
>>>>>>> REPLACE

### P42 — Progression Arc
<<<<<<< FIND
  - **M5c steal:** grab one chest, get shielded, let go, salvage. This is the first time another ship can take something, and the rage budget is one chest per shield.
=======
  - **M5c1 steal** (cycle 17, dark on live servers): grab one chest, get shielded, let go, salvage. Cannon hits land between player ships at sea, never in safe water and never on Protected ships. This is the first time another ship can take something. The rage budget is one chest per shield, and one robbery per thief-victim pair per 15 min.
  - **M5c2 splash and chase:** the victim's counterplay: a cargo-only splash, a private chase marker and a shield badge. It escalates the game with the first answer to a raid that is not a cannon.
>>>>>>> REPLACE

### P43 — Build Order: M5c Steal (cycle 17)
<<<<<<< FIND
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
=======
- **M5c Steal (cycle 17)** (TYPE B slice M5c1; 0 parts, 2 new scripts, 0 new remotes, no schema change)
  - The Studio MCP is used on the HOLD FAST session, studio 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (Team Create; also the Private stage).
  - **Terms.**
    - **DH:** `DH(...)` is `game:GetService("ServerStorage").DevHooks:Invoke(...)` in a Server chunk.
      - Every steal op (SpawnRival, RaidMe, RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal, StealRay) takes the player name first. Without it, Main returns `no player`.
      - Every SpawnRival in this cycle passes `"port"`: the starboard default overlaps the piers at Berth 3 and returns `refused blocked`.
    - **The Steal read** is `DH("Steal", "<name>")` (JSON). Its fields:
      - `mode`;
      - `own` and `rival`, each with name, key, cargo, value, protected, shieldLeft, prompt, hull and sinking;
      - `rivalTier`;
      - `onRival` (BoardingService.standingOn(you, the rival));
      - `last`, `pvp`, `holding` and `pairLocks`;
      - `cargo`: carrying, rack, synth and floatingFor.

      JSONEncode drops nil fields, so "no `rival` key" means there is no rival, and an empty list reads `[]`. An expected read names only the fields it checks.
    - **Seeds** (`<today>` = `math.floor(os.time() / 86400)`, computed in the same call):
      - `G` (cycle 15): graduated, 100 doubloons, the gift and chart suppressed. On a fresh store (DevSeedJson) it has protectedVoyagesLeft 3 by default.
      - `GV` = `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":<today>,"loginStreak":1,"dailyClaims":{"Streak":<today>,"Chart":<today>},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}`.
      - `GD` = GV with `"loginDay":<today-1>` and `"dailyClaims":{"Streak":<today-1>,"Chart":<today>}`. A day-2 gift (125, personal) is due at join.
      - `GP` = GV with `"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":3}`.
      - Seeds reach PlayerData through DevSeedJson (Edit) or `DH("Rejoin", "<name>", <seed>)`.
      - A Rejoin seed MERGES onto the stored profile (PlayerData devSeed): a field the seed leaves out keeps its stored value. So any Rejoin that needs a protection count names it.
      - This cycle's `SEED_STATS_FIELDS` carries protectedVoyagesLeft.
    - **Apron moves** (Server datamodel, during Play only; the cycle-14 O5 precedent; stopping play restores them):
      - away: `workspace.Map.HarborCove.HarborSafeZone.CFrame = CFrame.new(0, 52, 5000)`;
      - west: `CFrame.new(-345, 52, 110)`. That puts the raw zone at x -605..-85 and the grown zone at -645..-45;
      - back: `CFrame.new(0, 52, 120)`.
    - **Berth 3** is ShipPivot (-25, 0, 110), which is in the OpenSea berth order. A port-side rival sits at (-65, 0, 110): open water, clear of Pier3, which ends at z 172. Only Berth 3 port and Berth 4 starboard are clear (survey read).
    - **Pier respawn:**
      - teleport to Pier1 (-10, 7.5, 110) with `AgentControl.teleport`, a reported transport;
      - wait 2 s;
      - `DH("Respawn", "<name>", 3)` → `Ship_<UserId> berth=3`.

      Respawn answers `busy` while you are aboard, seated or at a cannon. A Rejoin respawns your ship at the first free OpenSea berth, not Berth 3, so every Rejoin that is followed by a SpawnRival is followed by a Pier respawn first.
    - **Stand point** is rival-local (3, 8, -13). Reach it with `AgentControl.teleport("<name>", rival.HullRoot.CFrame:PointToWorldSpace(Vector3.new(3, 8, -13)))`, a reported transport. Wait 2 s after every teleport.
    - **Steal hold** (Client; `SHIP` is the rival's name, `HOLD` is 2.3):
      ```lua
      local SHIP, HOLD = "Rival_1", 2.3
      local lp = game:GetService("Players").LocalPlayer
      local ship = workspace.Ships:FindFirstChild(SHIP)
      local rack = ship and ship:FindFirstChild("RackBase")
      local point = rack and rack:FindFirstChild("StealPoint")
      local prompt = point and point:FindFirstChild("StealPrompt")
      if not prompt then return "no prompt" end
      local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
      local cam = workspace.CurrentCamera
      local was = cam.CameraType
      if root then
      	cam.CameraType = Enum.CameraType.Scriptable
      	cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 5, 0) - (point.WorldPosition - root.Position).Unit * 6, point.WorldPosition)
      end
      task.wait(0.3)
      local shown = prompt.Enabled
      prompt:InputHoldBegin()
      task.wait(HOLD)
      prompt:InputHoldEnd()
      cam.CameraType = was
      return "enabled=" .. tostring(shown)
      ```
    - **Prompt read** (Client). Its prompt fields are your OWN ship's; `action` is whatever the ActionButton shows.
      ```lua
      local lp = game:GetService("Players").LocalPlayer
      local hud = lp.PlayerGui.ShipHud
      local own = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
      local function en(path) local p = own for _, n in path do p = p and p:FindFirstChild(n) end return p and tostring(p.Enabled) or "nil" end
      return string.format("action=%s/%s ashore=%s cannonP1=%s cannonS1=%s bail=%s steal=%s carrying=%s", tostring(hud.ActionButton.Visible), hud.ActionButton.Text,
      	en({ "HoldHatch", "AshorePrompt" }), en({ "CannonPort1", "CannonSeat", "CannonPrompt" }), en({ "CannonStarboard1", "CannonSeat", "CannonPrompt" }),
      	en({ "BailHatch", "BailPrompt" }), en({ "RackBase", "StealPoint", "StealPrompt" }), tostring(lp:GetAttribute("Carrying")))
      ```
    - **Face** (Client; `TARGET` is an instance path on your own ship):
      ```lua
      local lp = game.Players.LocalPlayer
      local own = workspace.Ships["Ship_" .. lp.UserId]
      local target = own.HoldHatch -- or own.CannonStarboard1.CannonSeat, or own.BailHatch
      local cam = workspace.CurrentCamera
      cam.CameraType = Enum.CameraType.Scriptable
      cam.CFrame = CFrame.lookAt(lp.Character.HumanoidRootPart.Position + Vector3.new(0, 4, 0), target.Position)
      task.wait(0.3)
      cam.CameraType = Enum.CameraType.Custom
      return "faced"
      ```
    - **Steal census** (Server):
      ```lua
      local s, p, a = 0, 0, 0
      for _, d in workspace:GetDescendants() do if d.Name == "StealPrompt" then s += 1 elseif d.Name == "StealPoint" then p += 1 end end
      for _, m in workspace.Ships:GetChildren() do if m:GetAttribute("Protected") ~= nil or m:GetAttribute("ShieldUntil") ~= nil then a += 1 end end
      return string.format("steal=%d point=%d attrs=%d", s, p, a)
      ```
    - **Toast log arm and Toast read:** cycle 16's, verbatim (Build Order "M5b2", Terms).
      - Indices: 9 PracticeSunk, 18 Banked, 21 GiftChest, 22 CargoSaved, 37 Raided, 38 ChestBack, 39 ChestFloating, 40 Salvage, 41 GrabbedChest, 42 ChestSlipped, 43 ProtectionOver.
      - An expected read is an ordered subsequence. A Rejoin keeps the client, so the log persists.
    - **Cannon controls:** the Open Sea foundations walkthrough's force-hold with `FORCE = false` (seating), and its Fire snippet (Fire, AimDown and LeaveCannon), verbatim.
      - `Cannon.ReloadSeconds` is 3, and CannonService silently drops a Fire while the cannon reloads. So every Fire comes at least 3.5 s after the previous one.
  - **Render gate.** Every play session passes cycle 13's render gate first.
  - **Dev attributes.** Set them in Edit before start_stop_play, and clear them after play stops. The apron moves and N5's Client-local WaterLevel are play-datamodel writes only.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **D0:** expect `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`. The step-3 listing shows 45 scripts and 11 remotes.
     - b. **Repo:**
       - a fresh dump equals the committed mirror (mirror 16a): `git diff --stat HEAD -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
       - `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56.
     - c. **Compile headroom** (with padding, never calling the result). Survey read: CargoService +107, BankService +155, HullService +139, ShipRegistry +141, BoardingService +140, PlayerData +80, Main +126, HudController +33. A lower figure is a note for the scripter, not a stop. The one exception is HudController below +30, which stops the build.
     - d. **script_grep** in mirror 16a:
       - `StealPrompt`, `StealService` and `NotOwnShip` have 0 hits;
       - there is no `StealService` instance;
       - Balance has `OpenSeaEnabled = false`.
     - e. **Template reads** (Edit, read-only; survey read):
       - `ServerStorage.ShipTemplates.Sloop.RackBase` is at ship-local (0, 5.5, -20), size (12, 1, 8), CanQuery true;
       - the Capstan is at (0, 6, -12), size 4×2×4;
       - HoldHatch is at (0, 5.5, -7);
       - the CannonSeats are at (±5.5, 5.5, -9) (CannonPort1 and CannonStarboard1, forward) and at (±5.5, 5.5, 9) (aft);
       - BailHatch.BailPrompt is at (0, 5.5, 10): E, reach 10 (Hull.BailPromptMaxDistance);
       - every template ProximityPrompt is E and OnePerButton.
     - f. **Glyphs:** none new (🧰 🟡 ⛵ 🌊 render).
  1. **world-builder:** not called. There is no template or world change.
  2. **luau-scripter**, in the Script Modifications order ("Cycle 17"). Verify in Edit:
     - **S1, the pure rows** (on a clone):
       ```lua
       local R = require(game:GetService("ServerScriptService").Services.StealRules:Clone())
       local failed = {}
       local function check(name, got, want) if got ~= want then table.insert(failed, name .. "=" .. tostring(got)) end end
       check("pay400", R.thiefPayout(400, 100, 25), 300) check("pay400low", R.thiefPayout(400, 25, 25), 75)
       check("pay150", R.thiefPayout(150, 100, 25), 112) check("pay50", R.thiefPayout(50, 100, 25), 37)
       check("pay50low", R.thiefPayout(50, 25, 25), 9) check("salv400", R.salvageOf(400, 25), 100)
       check("salv150", R.salvageOf(150, 25), 37) check("salv50", R.salvageOf(50, 25), 12)
       for _, v in { 50, 100, 125, 150, 250, 400 } do for _, p in { 25, 100 } do
       	if R.thiefPayout(v, p, 25) + R.salvageOf(v, 25) > v then table.insert(failed, "conserve" .. v .. "/" .. p) end
       end end
       check("pct00", R.payoutPercent(0, 0, 2, 25), 100) check("pct0m1", R.payoutPercent(0, -1, 2, 25), 100)
       check("pct0m2", R.payoutPercent(0, -2, 2, 25), 25) check("pctm20", R.payoutPercent(-2, 0, 2, 25), 100)
       check("tier", R.tierOf(nil), 0)
       check("prot3", R.isProtected(true, 3), true) check("prot0", R.isProtected(true, 0), false) check("protNotReady", R.isProtected(false, 0), true)
       check("hold15", R.holdOk(0, nil, 1.5, 2, 0.8, 1.5), false) check("hold17", R.holdOk(0, nil, 1.7, 2, 0.8, 1.5), true)
       check("holdStale", R.holdOk(0, nil, 3.6, 2, 0.8, 1.5), false) check("holdEarlyEnd", R.holdOk(0, 0.5, 2.0, 2, 0.8, 1.5), false)
       check("holdEnded", R.holdOk(0, 2.0, 2.05, 2, 0.8, 1.5), true)
       local G = { mode = "OpenSea", character = true, carrying = false, ownShip = false, sinking = false, bankBusy = false, protected = false, now = 100, shieldUntil = 0,
       	pairLocked = false, targetInZone = false, thiefInZone = false, standing = true, inReach = true, rayClear = true, holdOk = true, writable = true, hasStealable = true }
       local function with(t) local c = table.clone(G) for k, v in t do c[k] = v end return c end
       check("grabOk", R.grabRefusal(G), nil)
       local rows = {
       	{ { mode = "Harbor" }, "mode" }, { { character = false }, "character" }, { { carrying = true }, "carrying" }, { { ownShip = true }, "own" },
       	{ { sinking = true }, "sinking" }, { { bankBusy = true }, "banking" }, { { protected = true }, "protected" }, { { shieldUntil = 100.01 }, "shield" },
       	{ { pairLocked = true }, "pairlock" }, { { targetInZone = true }, "safezone" }, { { thiefInZone = true }, "safezone" }, { { standing = false }, "standing" },
       	{ { inReach = false }, "reach" }, { { rayClear = false }, "ray" }, { { holdOk = false }, "hold" }, { { writable = false }, "notsaving" },
       	{ { hasStealable = false }, "nothing" }, { { shieldUntil = 100 }, nil }, { { protected = true, shieldUntil = 200 }, "protected" },
       }
       for i, row in rows do check("grab" .. i, R.grabRefusal(with(row[1])), row[2]) end
       local H = { mode = "OpenSea", targetInZone = false, shooterProtected = false, targetProtected = false }
       local function hit(t) local c = table.clone(H) for k, v in t do c[k] = v end return R.hitAllowed(c) end
       check("hitOk", hit({}), true) check("hitHarbor", hit({ mode = "Harbor" }), false) check("hitZone", hit({ targetInZone = true }), false)
       check("hitShooterProt", hit({ shooterProtected = true }), false) check("hitTargetProt", hit({ targetProtected = true }), false)
       check("hitBothProt", hit({ shooterProtected = true, targetProtected = true }), false)
       local O = { sinking = false, bankBusy = false, protected = false, now = 10, shieldUntil = 0, inZone = false, hasStealable = true }
       local function open(t) local c = table.clone(O) for k, v in t do c[k] = v end return R.shipOpen(c) end
       check("openOk", open({}), true)
       for _, k in { "sinking", "bankBusy", "protected", "inZone" } do check("open" .. k, open({ [k] = true }), false) end
       check("openShield", open({ shieldUntil = 11 }), false) check("openEmpty", open({ hasStealable = false }), false)
       local split = R.bankSplit({ { value = 400 }, { value = 150, stolenFromUserId = 7, payoutPercent = 100 },
       	{ value = 400, stolenFromUserId = -1001, payoutPercent = 25 }, { value = 50, stolenFromUserId = 5, payoutPercent = 100 } }, 5, 25)
       check("ownCount", split.ownCount, 2) check("ownPayout", split.ownPayout, 450) check("stolenCount", split.stolenCount, 2)
       check("stolenPayout", split.stolenPayout, 187) check("robberies", split.robberies, 2) check("salvageN", #split.salvage, 2)
       check("salvage1", split.salvage[1].userId .. ":" .. split.salvage[1].amount, "7:37")
       check("salvage2", split.salvage[2].userId .. ":" .. split.salvage[2].amount, "-1001:100")
       local harbor = R.bankSplit({ { value = 50 }, { value = 150 } }, 5, 25)
       check("harbor", harbor.ownCount .. "/" .. harbor.ownPayout .. "/" .. harbor.stolenPayout .. "/" .. harbor.robberies .. "/" .. #harbor.salvage, "2/200/0/0/0")
       return #failed .. " failed " .. table.concat(failed, "; ")
       ```
       Expect `0 failed `.
     - **S2, config and toast widths** (on clones):
       ```lua
       local RS = game:GetService("ReplicatedStorage")
       local B = require(RS.Shared.Config.Balance:Clone())
       local C = require(RS.Shared.Config.Content:Clone())
       local TS = game:GetService("TextService")
       local out = {}
       for _, id in { "Raided", "ChestBack", "ChestFloating", "Salvage", "GrabbedChest", "ChestSlipped", "ProtectionOver" } do
       	local index = C.MessageIndex[id]
       	local text = (C.Messages[index] and C.Messages[index].Text or "?"):gsub("{arg}", "2400")
       	local width = TS:GetTextSize(text, 14, Enum.Font.GothamBold, Vector2.new(2000, 100)).X
       	table.insert(out, string.format("%s=%s/%d", id, tostring(index), math.ceil(width)))
       end
       local s = B.Steal
       return string.format("%s | steal=%d/%d/%d/%d/%d/%d/%s cooldown=%s protected=%d open=%s", table.concat(out, " "), s.GrabHoldSeconds, s.ShieldSeconds,
       	s.SafeZoneMarginStuds, s.SalvagePercent, s.LowTargetPayoutPercent, s.RepeatVictimLockSeconds, tostring(s.RayLiftStuds), tostring(B.RemoteCooldowns.StealPrompt),
       	B.NewPlayer.ProtectedVoyages, tostring(B.Server.OpenSeaEnabled))
       ```
       Expect indices 37 through 43 in order, every width ≤ 338, and ` | steal=2/300/40/25/25/900/1.5 cooldown=1.6 protected=3 open=false`.
     - **Compile:** the 12 Sources compile. The scripter reports each touched script's headroom.
  3. **luau-reviewer**, with the Foreman findings. Focus:
     - **Dupe and value conservation:** walk the changelog's case list against the code.
       - grabFromRack and devSynthGrab have no yield and no PlayerData call before the holder move;
       - in onGrab, `CargoService.canGrab` (inside grabFacts) runs before `BankService.endProtection`;
       - `takeForBank` comes before the salvage loop;
       - `stampStolen(` has exactly 2 call sites (grabFromRack, devSynthGrab);
       - `stolenFromUserId =` is assigned only in stampStolen, grabFromRack's reclaim branch and releaseStolen;
       - every `forget(` of an item that may be stolen sits in a branch that checked `stolenFromUserId` (clear, onCarrierDown);
       - releaseStolen never stows onto the carrier's ship, and it sets `pickupPos` only on the float path.
     - **Exploit checks:**
       - the Triggered order matches Data Flow, with the rate limit first;
       - holdOk uses the server's own clock;
       - standingOn has no grace;
       - the ray is Include {target ship};
       - no client value reaches a decision;
       - every negative-key path is behind `RunService:IsStudio()`: devSpawnRival, devSynthGrab, devSynthLetGo, devSynthTake, devRivalRack, devStealState and StealService.dev (HitOwn included).
     - **Live-safety greps:**
       - `OpenSeaEnabled = false`;
       - in StealService.init, the `serverMode() ~= OPEN_SEA_MODE` return comes before every `onShipSpawned`, `onHit`, `setPvpDecider` and `Heartbeat`;
       - HullService's new branch tests `OPEN_SEA_MODE`;
       - HudController's exclusive rule reads ServerMode;
       - no `SetAttribute` names `ShieldUntil`, `Protected`, a stolen field, `personal`, `robberies` or `timesRobbed`.
     - **Harbor parity:**
       - the byte-identical CargoService functions named in Script Modifications;
       - the BankService credit equivalence on a Harbor rack;
       - ShipRegistry.release's added `_rivalShips` term;
       - the placeOnRack call sites (stowGift and stowChart pass `true`). There is no solo chart dig this cycle, so stowChart is the reviewer's diff.
     - **Kid safety:**
       - the M2 grep (`Health`, `TakeDamage`, `BreakJoints`, `Explosion`, `Fire`) stays clean;
       - StealService has no `AssemblyLinearVelocity`, `ApplyImpulse` or `VectorForce`;
       - toasts name nobody;
       - there is no TextBox.
     - **Data:**
       - the `PlayerData.update` call sites are exactly these: BankService credit, spend, grantGift (+undo), grantChart (+undo), salvage and endProtection; HullService (shipsSunk); ShipwrightService through spend; TutorialService; plus the Studio dev exceptions;
       - `doubloons` is written only in BankService;
       - PlayerSchema shows an empty diff.
     - **Headroom** after the build: HudController ≥ +30.
  4. **ui-designer:** not called. No GuiObject is added and no ScreenGui changes. S2 measures the toast widths.
     - 4b. Mirror and `mirror-gate`: PASS, with no S0-S3 and no R1-R3. There is no new remote, so no R1.
  5. **roblox-playtester expectations:**
     - Test 1: 47 scripts. StealRules and StealService are at `ServerScriptService.Services`, both `--!strict` and not skeletons.
     - Test 3: 11 remotes, unchanged. Cargo_Drop is still fired only by HudController.
     - Test 6: the Balance Steal and NewPlayer keys match S2, and Content has Messages 37-43.
     - Test 7: the reviewer's greps.
     - Test 8, a Harbor boot (no DevServerMode):
       - no error and no `StealService:` line;
       - after 10 s, the Steal census reads `steal=0 point=0 attrs=0`.
     - Optional: one OpenSea boot (`DevServerMode = "OpenSea"`) with no error, exactly one `StealPoint` on your ship, and `attrs=0`.
  6. **Game Master drill sessions** (Memory store unless noted; arm the toast log at the start of each):
     - **Session H, Harbor parity** (Edit: DevSeedJson = G, no DevServerMode):
       - H1, 8 s after join:
         - `DH("Steal", "<name>")` → `dark`;
         - the Steal census → `steal=0 point=0 attrs=0`.
       - H2, from the pier:
         - `DH("GiveChest", "<name>", "Small", 1)` and `("Captain", 2)` → `given` twice;
         - `DH("SaveNow", "<name>")`, then PeekStore A;
         - teleport to the hatch stand point (3, 8, -2) on your ship and hold the BankPrompt (the T7 method);
         - within 2 s the toasts contain 18, and Doubloons reads 300;
         - SaveNow, then PeekStore B. B − A is exactly: doubloons +200, valueBanked +200, chestsBanked +2, voyagesBanked +1, with protectedVoyagesLeft 3, robberies 0 and timesRobbed 0 unchanged. This is the M4 formula.
       - H3, clear parity:
         - `DH("GiveChest", "<name>", "Small", 1)` → `given`;
         - `DH("Rejoin", "<name>")` → `started`;
         - after 8 s, `DH("Cargo", "<name>")` reads `"rack":[]` and `"floatingOwn":0` (M4: a leave destroys your cargo).
       - H4, gift parity:
         - `DH("Rejoin", "<name>", GD)` → `started`;
         - within 10 s the toasts contain 21, and `DH("Cargo", "<name>")` shows exactly one rack row, `typeId` "Streak" at slot 1;
         - teleport to the hatch stand point; SaveNow; PeekStore A;
         - hold the BankPrompt → the toasts contain 18;
         - SaveNow; PeekStore B. B − A is doubloons +125, valueBanked +125, chestsBanked +1, voyagesBanked +1, with protectedVoyagesLeft unchanged.
       - H5: the console shows no StealService line and no error.
       - A miss in H is HIGH, for the luau-scripter (live safety).
     - **Session S, the thief** (Edit: DevServerMode = "OpenSea", DevSeedJson = G). Its steps are TH0-TH14, so they never collide with the S1 and S2 drills.
       - TH0: `DH("Mode")` reads `mode=OpenSea`. The Steal read has `own.protected=true` and no `rival` key.
       - TH1:
         - Pier respawn;
         - apron away;
         - `DH("Mode", -25, 110)` → `inSafe=false`.
       - TH2:
         - `DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`;
         - within 0.5 s the Steal read has `rival.prompt=true` and `rival.protected=false`, and `own.prompt=false` (you are Protected, and your rack is empty).
       - TH3, the ray:
         - teleport to Rival_1's stand point: the Steal read has `onRival=true`, and `DH("StealRay", "<name>")` → `hit=RackBase clear=true`;
         - teleport to rival-local (2.5, 8, -11), beside the Capstan: `StealRay` → `clear=true`;
         - teleport to rival-local (14, 1, -16), in the water beside the hull: `StealRay` → `clear=false`, and `onRival=false`.
       - TH4, the grab:
         - teleport back to the stand point and run the Steal hold (`Rival_1`) → `enabled=true`;
         - within 1 s:
           - `Carrying=true`;
           - the Steal read has `last` starting with `grabbed uid=`, `rival.cargo=1`, `rival.shieldLeft` 295..300, `rival.prompt=false`, and `cargo.carrying.typeId=Gilded stolenFrom=-1001 percent=100`;
           - `own.protected=false`;
         - the toasts contain 41, then 43 within 6 s;
         - SaveNow, then PeekStore shows `protectedVoyagesLeft` 0.
       - TH5, drop let-go on the rival deck:
         - Client `game.ReplicatedStorage.Remotes.Cargo_Drop:FireServer()` (DropButton's remote; a reported transport);
         - within 1 s: `Carrying=false`; the Steal read has `cargo.floatingFor["-1001"]=1` and `rival.cargo=1`; the toasts contain 42.
       - TH6, NotOwnShip (empty-handed now, so only NotOwnShip can hide the prompt):
         - `DH("GiveChest", "<name>", "Small", 1)` → `given`;
         - within 0.5 s the Steal read has `own.prompt=true`;
         - the Prompt read on the Client has `steal=false carrying=false`.
       - TH7, pair lock:
         - `DH("ShieldEnd", "<name>", "rival")` → `shield=0`;
         - within 0.5 s, `rival.prompt=true`;
         - the Steal hold → after 1 s, `last=refused pairlock` and `Carrying=false`.
       - TH8, hit let-go for a real carrier:
         - `DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_2 key=-1002 …`;
         - teleport to the stand point and hold → grabbed;
         - `DH("HitOwn", "<name>")` → `released=1`;
         - within 1 s: `Carrying=false`, `floatingFor["-1002"]=1`, and the toasts contain 42.
       - TH9, death let-go:
         - SpawnRival (port) → `Rival_3 key=-1003 …`;
         - teleport and hold → grabbed;
         - `AgentControl.resetCharacter("<name>")`;
         - after 3 s: `Carrying=false`; `floatingFor["-1003"]=1`; `cargo.rack` is exactly one row, `slot=1 typeId=Small`; the toasts contain 42.
       - TH10, leave let-go:
         - SpawnRival (port) → `Rival_4 key=-1004 …`;
         - teleport and hold → grabbed;
         - `DH("Rejoin", "<name>")` → `started`;
         - after 8 s, `floatingFor["-1004"]=1`, and a Workspace.Loot chest has Holder "floating". Nothing was destroyed with your cargo;
         - Pier respawn.
       - TH11, low tier, stow, sink-hold and bank:
         - `DH("SpawnRival", "<name>", -2, "port")` → `rival=Rival_5 key=-1005 tier=-2 cargo=2 value=550 inSafe=false`;
         - teleport and hold → the Steal read has `cargo.carrying.percent=25`;
         - teleport onto your own deck at own-local (0, 8, 6), then Cargo_Drop → auto-stow;
         - the Steal read has `own.value=75` (CargoValue at the payout) and `own.cargo=1`;
         - Pier respawn. After 2 s: `own.cargo=1`, `own.value=75`, `cargo.rack[1].stolenFrom=-1005`, and the toasts contain 22 (held and restored with its fields);
         - apron back;
         - teleport to the hatch stand point and bank: the toasts contain 18, and Doubloons reads 175;
         - SaveNow, then PeekStore: doubloons 175, robberies 1, voyagesBanked 1, chestsBanked 1, valueBanked 100, protectedVoyagesLeft 0.
       - TH12, racked let-go on the thief's leave:
         - apron away;
         - SpawnRival (port) → `Rival_6 key=-1006 …`;
         - teleport and hold → grabbed;
         - teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`;
         - `DH("Rejoin", "<name>")` → `started`;
         - after 8 s, `floatingFor["-1006"]=1`, and `DH("Cargo", "<name>")` reads `"rack":[]`;
         - Pier respawn.
       - TH13, robbing a robber:
         - SpawnRival (port) → `Rival_7 …`;
         - teleport and hold → grabbed (Gilded);
         - teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`;
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0`;
         - SpawnRival (port) → `Rival_8 …`;
         - `DH("RaidMe", "<name>")` → `grabbed uid=<n> type=Gilded slot=1 shieldLeft=300`;
         - `DH("RivalBank", "<name>")` → `banked salvage=100 paid=true`. The robber is paid salvage, because originUserId was SET to you when Rival_8 re-grabbed the chest;
         - the toasts contain 37, then 40;
         - SaveNow, then PeekStore: doubloons 275, timesRobbed 1, robberies 1.
       - TH14: the console shows no error and no `StealService:` warn.
     - **Session V, the victim** (Edit: DevServerMode = "OpenSea", DevSeedJson = GV):
       - V0:
         - Pier respawn; apron away;
         - `DH("GiveChest", "<name>", "Captain", 1)` and `("Gilded", 2)` → `given`;
         - `DH("SpawnRival", "<name>", 0, "port")` → `Rival_1`.
       - V1:
         - `DH("RaidMe", "<name>")` → `grabbed uid=<n> type=Gilded slot=2 shieldLeft=300`;
         - the Steal read has `own.cargo=1`, `own.shieldLeft` 295..300, `own.prompt=false`, and `cargo.synth[1].typeId=Gilded holder=carried model=true`;
         - the toasts contain 37.
       - V2: `DH("RaidMe", "<name>")` → `refused shield`.
       - V3:
         - `DH("RivalLetGo", "<name>")` → `back slot=2`;
         - `own.cargo=2`, and `cargo.synth` is `[]`;
         - the toasts contain 38.
       - V4:
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0`;
         - RaidMe → `refused pairlock`;
         - SpawnRival (port) → `Rival_2`;
         - RaidMe → `grabbed … type=Gilded slot=2 …`;
         - `DH("RivalBank", "<name>")` → `banked salvage=100 paid=true`; the toasts contain 40;
         - SaveNow, then PeekStore: doubloons 200, timesRobbed 1, robberies 0, voyagesBanked 1, chestsBanked 1, valueBanked 100, protectedVoyagesLeft 0.
       - V5, hit let-go for a synthetic carrier:
         - ShieldEnd own; SpawnRival (port) → `Rival_3`;
         - `DH("GiveChest", "<name>", "Gilded", 2)` → `given`; RaidMe → grabbed;
         - teleport to own-local (-5.5, 8, -5) and seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true;
         - Fire at yaw 0 / pitch 0. If `rival.hull` still reads 100 after 2 s, send AimDown, wait until 3.5 s after the last Fire, and Fire again, up to 3 shots;
         - on the first landed hit: `rival.hull=80`, `pvp=allowed`, `own.cargo=2`, and `cargo.synth` is `[]`; the toasts contain 38;
         - LeaveCannon → AtCannon=false.
       - V6, a full rack floats:
         - ShieldEnd own; SpawnRival (port) → `Rival_4`; RaidMe → grabbed (slot 2);
         - GiveChest Small to slots 2-6 → `given` five times;
         - `DH("RivalLetGo", "<name>")` → `floated`; the toasts contain 39;
         - `floatingFor["<UserId>"]=1`, and that chest Base's PickupPrompt has `ForUserId = <UserId>`.
       - V7, personal:
         - `DH("Rejoin", "<name>", GD)` → `started`; wait 8 s; Pier respawn;
         - after 2 s, `cargo.rack` has exactly one row: `slot=1 typeId=Streak personal=true`;
         - SpawnRival (port); RaidMe → `refused nothing`.
       - V8, Protected:
         - `DH("Rejoin", "<name>", GP)` → `started`; wait 8 s; Pier respawn;
         - `DH("GiveChest", "<name>", "Gilded", 1)` → `given`;
         - `own.protected=true`;
         - SpawnRival (port); RaidMe → `refused protected`.
       - V9, a victim rejoin during a synthetic carry:
         - `DH("Rejoin", "<name>", GV)` → `started`; wait 8 s; Pier respawn;
         - GiveChest Gilded 1; SpawnRival (port); RaidMe → grabbed;
         - `DH("Rejoin", "<name>")` → `started`;
         - after 8 s, the Steal read still lists the synthetic carry with `model=true`;
         - `DH("RivalLetGo", "<name>")` → `back slot=1`, onto your new ship wherever it is berthed; the toasts contain 38.
         - No Pier respawn is needed here: RivalLetGo has no geometry rule.
     - **Session P, PvP** (Edit: DevServerMode = "OpenSea", DevSeedJson = G):
       - P1:
         - Pier respawn; apron away; SpawnRival (port);
         - seat at CannonPort1 and Fire 3 shots, each at least 3.5 s after the previous one, with AimDown as in V5;
         - `rival.hull=100` throughout, and `pvp=refused shooter` after a shot reaches the hull (you are Protected); `own.protected=true`;
         - LeaveCannon → AtCannon=false.
       - P2:
         - `DH("Rejoin", "<name>", GV)` → `started`; wait 8 s; Pier respawn; SpawnRival (port), a new rival;
         - seat and Fire → `rival.hull=80`, `pvp=allowed`;
         - the `Players.<name>` attribute ShipsSunk is unchanged.
       - P3:
         - apron west;
         - `DH("Mode", -65, 110)` → `inSafe=false`. That is the raw zone; the rival is inside the grown zone;
         - Fire twice, 3.5 s apart → `rival.hull` stays 80, `pvp=refused zone`, and `rival.prompt=false`.
       - P4:
         - apron away;
         - Fire every 3.5 s until `rival.sinking=true` (4 more landed hits);
         - the toasts contain no 9 (PracticeSunk), and ShipsSunk is unchanged;
         - after 12 s, the Steal read has no `rival` key, and the console shows no error.
     - **Session N, bug #55** (Edit: DevServerMode = "OpenSea", DevSeedJson = G):
       - Sail to the isle with the Treasure walkthrough's steering chunk and anchor. `MooredAt == "Isle"`.
       - N1: teleport to own-local (-5.5, 8, -5). Run Face with `own.HoldHatch`, then wait 1 s. The Prompt read shows `action=true/Man cannon ashore=false cannonP1=true`.
       - N2: E (`user_keyboard_input`, hold 0.6 s) → AtCannon=true. Then LeaveCannon.
       - N3: the same at (5.5, 8, -5) → `action=true/Man cannon ashore=false`.
       - N4: teleport to (3, 8, -2); Face with `own.CannonStarboard1.CannonSeat`.
         - The Prompt read shows `action=true/👣 Go ashore ashore=true cannonS1=false`.
         - Press E → within 2 s your root is within 4 studs of IsleLanding.Bollard.AshorePoint (-380, 7.5, -697).
       - N5, the leaking group. Teleport back aboard to own-local (5.5, 8, 5), then on the Client run `workspace.Ships["Ship_" .. game.Players.LocalPlayer.UserId]:SetAttribute("WaterLevel", 0.3)`.
         - This is a client-local cue only. HullService republishes WaterLevel only when its own value changes, so the server never overwrites it, and BailPrompt shows.
         - Run Face with `own.BailHatch`, then wait 1 s. The Prompt read shows `action=true/Man cannon bail=false`.
         - Teleport to (0, 8, 3.5). The Prompt read shows `bail=true`, with `action` reading the BailPrompt's ActionText.
         - Reset WaterLevel to 0 on the Client.
       - A miss in N1-N5 is MEDIUM (#55 reopens), for the luau-scripter.
  7. **computer-player calls:**
     - call H: the unseeded M1 + Fight regression in Harbor mode (no Dev attribute), as in cycle 15. It also checks that the console shows no StealService line;
     - call T: "Treasure walkthrough (M4, cycle 11)", Part A, in Harbor mode with its seed. This is the M4 stow, bank and Go-ashore regression for the CargoService, BankService and HudController edits;
     - call S: "Steal walkthrough (M5c1, cycle 17)", at the end of PLAY-TEST WALKTHROUGH.
  8. **Step-8 lists:**
     - **buglist:** move #55 to FIXED, with the note "fixed cycle 17: OpenSea-only client nearest-wins for your own ship's hatch AshorePrompt, BailPrompt, RepairPrompts and CannonPrompts (HudController); session N1-N5; no template change". Add any new finding.
     - **next_planned:**
       - replace row 0 (M5c) with: "M5c2 Splash and chase (before M5d): Crew_Splash (rate limit first, OpenSea check, cooldown charged per press) and the cargo-only splash search, admitting a Studio RivalCarrier dummy only through StealService's own table; Splash.* rows; a new StarterPlayerScripts.StealView (fails closed outside OpenSea) with SplashButton, ShieldBadge (🛡 glyph capture; fallback ⭐) and a victim-only ChaseMarker; an owner-only delivery of the chase uid and of the owner's own shield and Protected state (cycle 17 keeps both server-side, never as attributes); the 'Ends your protection' hint; ProtectedVoyages and ProtectedShot toasts; a PvP respawn grace (Steal.RespawnGraceSeconds); a ui-designer pass. Then the M5g live script L14 gains the splash step.";
       - amend M5d: "StealRules.grabRefusal's ownShip and StealService.isShipProtected become crew tests (canCommand); the crew-hop lock (Crew.LeaveGrabLockSeconds)";
       - amend M5f: "StealRules.tierOf derived from v2 stats (no v3), with the LevelGapThreshold re-tune";
       - amend M5g: "answer #7 (and #6 if the splash changes) before live_publish; L14 steal step".
     - **decisions.md:**
       - the M5c1/M5c2 split;
       - one let-go placement;
       - the reclaim;
       - the float re-anchor;
       - a Protected target takes no player hit;
       - PvP water stays capped;
       - whole-percent money;
       - the prompt exists only while the ship can be robbed;
       - the server hold check;
       - shield and Protected stay in server memory;
       - #55 nearest-wins, including Bail and Repair;
       - one Studio rival at a time, refusing blocked spots;
       - the stowed stolen chest returns on the thief's leave;
       - endProtection is the fourth writer, after canGrab.
     - **waiting_on_aiden** (never remove an entry):
       - annotate #7: "(cycle 17: from M5g, cannon hits also damage other players' ships at sea, ships only, no avatar effect, no sink credit, never inside safe water or on Protected ships. Answer before the M5g live_publish.)";
       - annotate #6: "(cycle 17: still not needed; the steal is a hold prompt and the M5c2 splash is cargo-only, with no avatar push.)";
       - merge roblox-publisher's WAITING ON AIDEN entry (the cycle-17 Path B publish).
     - **ROLLBACK line:** "git revert --no-edit <first cycle-17 commit>..<last cycle-17 commit>. In Studio (Edit), delete ServerScriptService.Services.StealRules and StealService, then re-sync the 10 changed scripts (Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main, HudController) from the reverted mirror. No instance was created in Edit. No data step: every new write ran only on a Studio open-sea server (Memory store), and the switch stayed off. Restoring v196 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
>>>>>>> REPLACE

### P44 — Build Order slice list
<<<<<<< FIND
  - **M5c** Steal, proven from both sides against Studio synthetic rivals.
=======
  - **M5c1** Steal (cycle 17, dark on live servers): the grab, the shield, the pair lock, Protected, the let-go rule, the bank split and salvage, PvP rules 2-3, the NotOwnShip filter and bug #55. It is proven from both sides against Studio synthetic rivals (see above).
  - **M5c2** Splash and chase: Crew_Splash, the RivalCarrier dummy, StealView (marker, splash button, shield badge), the owner-only shield and Protected delivery, and a PvP respawn grace.
>>>>>>> REPLACE

### P45 — Part Budget: M5c1 slice
<<<<<<< FIND
**M5b2 slice (cycle 16):**
=======
**M5c1 slice (cycle 17):**
- **Workspace in Edit:** 306 BaseParts, unchanged. There is no template or world change, so the world-builder is not called.
- **ServerStorage:** unchanged.
- **Runtime:**
  - The StealPoint Attachment and the StealPrompt are 0 parts, and exist on open-sea servers only.
  - A grabbed chest is 2 parts in Workspace.Loot, counted in the loose-object row (carried, floating).
  - Studio-only DevHooks rivals add 179 + 4 parts each, one at a time, in drills only.
- The 2,800 total holds, and the reserve stays at 208.

**M5b2 slice (cycle 16):**
>>>>>>> REPLACE

### P46 — PLAY-TEST WALKTHROUGH: cycle 17 order
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 16 (M5b2 Party routing).**
=======
## PLAY-TEST WALKTHROUGH
**Cycle 17 (M5c1 Steal).** The quality gate runs in the order given by Build Order "M5c Steal (cycle 17)":
- the Game Master's D0, S1 and S2 (Edit);
- sessions H (Harbor parity), S, V, P and N;
- computer-player call H (the unseeded M1 + Fight regression, Harbor), call T (Treasure Part A, Harbor) and call S ("Steal walkthrough (M5c1, cycle 17)", at the end of this section);
- mirror-gate PASS, with PlayerSchema byte-identical.

The cycle's goal and proof are call S's: within 5 s of its bank, `Players.<name>.Doubloons == 400`, and after SaveNow, PeekStore shows `"robberies":1` and `"voyagesBanked":1`. Only L14 of "The M5g live script" proves a real two-client steal.

**Cycle 16 (M5b2 Party routing).**
>>>>>>> REPLACE

### P47 — Steal walkthrough (computer-player call S)
<<<<<<< FIND
### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
=======
### Steal walkthrough (M5c1, cycle 17)
**Goal:** board a rival ship at sea, take its best chest, carry it to your own ship, stow it and bank it.

**Proof** (Server). Within 5 s of step 11's bank:
- `Players.<name>` has `Doubloons == 400`, written by PlayerData from BankService's split credit: 100 + 400 × 75 × 100 // 10000;
- after `DH("SaveNow", "<name>")`, `DH("PeekStore", <UserId>)` shows `"doubloons":400`, `"robberies":1`, `"voyagesBanked":1`, `"chestsBanked":1` and `"protectedVoyagesLeft":0`.

**Setup** (the Game Master, before the call):
- the helpers are installed;
- in Edit: `DevServerMode = "OpenSea"` and `DevSeedJson = G` (Build Order M5b Terms, with `<today>` computed in the same call);
- no other Dev attribute is set;
- the render gate has passed;
- the round budget is 30, and the wall clock is 25 min.
- The computer-player starts and stops this session.
- It is given these, all verbatim from Build Order "M5c Steal (cycle 17)", Terms: the Steal read, the apron moves, the stand point, the Prompt read, and the Toast log arm and read.
- Its DevHooks calls are Respawn, SpawnRival, Steal, SaveNow and PeekStore, each with the player name first. The apron moves are Server-datamodel writes. Every other action is navigation, keys or buttons.

**Controls:**
- character_navigation on decks and in the water;
- E for prompts (ClimbPrompt, StealPrompt held 2.3 s, StowPrompt, BankPrompt), or `PlayerGui.ShipHud.ActionButton`;
- Space to jump overboard.

**Hazards per zone:**
- `Workspace.Map.HarborCove`: water around Berth3. Swimming is expected, and there is no damage.
- `Workspace.Ships.Rival_1`: none. Its helm, cannons, hatch and bank refuse everyone.
- The camera may swing while you hold E. That is expected.

**Steps:**
1. Spawn at `Workspace.Map.HarborCove.HarborSpawn`. Eight seconds after join, the Steal read shows `mode=OpenSea`, `own.protected=true` and no `rival` key, and `DataState == "Ready"`. Run the Toast log arm.
2. From the pier, not aboard: `DH("Respawn", "<name>", 3)` → `Ship_<UserId> berth=3`. Then move the apron away (Server).
3. `DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`. Within 1 s the Steal read shows `rival.prompt=true`.
4. character_navigation onto Pier1 at (-10, 7.5, 110), then across `Workspace.Map.HarborCove.Berth3.Gangplank` onto your deck at own-local (6, 8, 0). `AboardShipId == "Ship_<UserId>"`.
5. Walk to your port rail at own-local (-9, 8, 0) and jump (Space) into the water. character_navigation to `Workspace.Ships.Rival_1.LadderStarboard` and press E (ClimbPrompt).
   - Within 3 s, the Steal read shows `onRival=true`, and `InWater == false`.
   - AboardShipId names only your own ship, so it reads "" here.
6. character_navigation to Rival_1's stand point, rival-local (3, 8, -13), converted with `Rival_1.HullRoot.CFrame:PointToWorldSpace`. Face StealPoint at rival-local (0, 6, -16).
   - The Prompt read's `action` field reads `true/🧰 Grab`. Its `steal` field is your own ship's prompt, so ignore it here.
   - Optional, on the Client: `return tostring(workspace.Ships.Rival_1.RackBase.StealPoint.StealPrompt.Enabled)` → `true`.
7. Hold E for 2.3 s, or hold `ShipHud.ActionButton`. Within 1 s:
   - `Carrying == true`;
   - the Steal read shows `rival.cargo=1`, `rival.shieldLeft` 295..300, and `cargo.carrying.typeId=Gilded stolenFrom=-1001 percent=100`;
   - the toasts contain 41, then 43 within 6 s.
8. Jump into the water from Rival_1's starboard rail. character_navigation to `Workspace.Ships.Ship_<UserId>.LadderPort` and press E. `AboardShipId == "Ship_<UserId>"` and `Carrying == true`.
9. character_navigation to your hatch stand point, own-local (3, 8, -2), and hold E on StowPrompt ("Stow"). Within 1 s: `Carrying == false`, and your ship reads `CargoCount == 1` and `CargoValue == 300`.
10. Move the apron back (Server). Within 1 s your ship reads `InSafeZone == true`.
11. At the same stand point, hold E on BankPrompt ("🟡 Bank", 1 s). The toasts contain 18, and the proof read holds within 5 s.
12. Stop play (`start_stop_play`, `is_start: false`) and confirm Edit.

**Abort if** the build is broken, not the player:
- step 1 shows `mode=Harbor`, or a Steal read of `dark`: a setup error; report it to the Game Master;
- step 3 returns anything but the expected line;
- step 5 never shows `onRival=true` after two climbs;
- no `🧰 Grab` at the stand point after two camera turns;
- `Carrying` stays false after two full holds, with the Steal read's `last` naming a refusal (report the reason);
- any console error naming StealService, CargoService or BankService.

### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
>>>>>>> REPLACE

### P48 — M5g live script: L14 steal
<<<<<<< FIND
- **Result:** pass or fail per step, with the screenshots. Any FAIL reverts the switch in the next build (the M5g rule).
=======
- **L14 Steal (cycle 17, M5c1; M5c2 adds the splash).** A real two-client steal. It is never quality-gate evidence.
  - **Precondition:** A has banked 3 open-sea voyages in the M5g build, so A is no longer Protected. B may still be Protected; the grab ends that.
  - **Setup:** both ships are anchored at sea, more than 40 studs outside the harbor apron. A has a non-personal chest on the rack.
  - **The grab:** B climbs A's ladder and holds "🧰 Grab" for 2 s at the aft edge of the rack.
    - PASS: B carries the chest. A sees "A chest was taken from your ship 🧰". A's ship can show no "Grab" for 5 min.
  - **The hit:** A fires at B's ship and lands a hit.
    - PASS: the chest returns to A's rack ("Your chest is back on your ship! 🧰").
  - **The bank:** after the shield ends, B grabs another chest and banks it at home.
    - PASS: A sees "+N 🟡 salvage for your taken chest".
  - **Record:** any moment when a prompt showed but the grab did nothing, and the time from release to the carry.
- **Result:** pass or fail per step, with the screenshots. Any FAIL reverts the switch in the next build (the M5g rule).
>>>>>>> REPLACE

### P49 — Risk Areas: cycle 17 entries
<<<<<<< FIND
## Risk Areas
- **HIGH [cycle 16]: party routing doing anything on a dark live server.**
=======
## Risk Areas
- **HIGH [cycle 17]: any steal surface on a live Harbor server.**
  - Mitigations:
    - StealService.init returns before any bind unless the server is OpenSea;
    - HullService's PvP branch tests the mode;
    - the CargoService branches key on `stolenFromUserId`, which only OpenSea or Studio paths set;
    - the BankService split equals the M4 sum on a Harbor rack;
    - the HudController rules key on an OpenSea-only attribute or on ServerMode;
    - no attribute is added in any mode;
    - no template change.
  - Proof:
    - session H: H1's census `steal=0 point=0 attrs=0`, the H2 and H4 PeekStore deltas, H3's clear;
    - playtester Test 8;
    - computer-player calls H and T;
    - the reviewer's greps.
- **HIGH [cycle 17]: a duplicated or lost chest across a steal.**
  - Mitigations:
    - every item has one holder;
    - every move happens in one frame;
    - releasePart reparents the chest at the grab;
    - releaseStolen is the only placement of a stolen chest, and every path calls it before its own rule;
    - salvage comes after takeForBank and is never retried;
    - canGrab runs before the protection write.
  - Proof:
    - thief side: TH4, TH5 and TH8-TH13;
    - victim side: V1-V9;
    - the reviewer's case walk.
- **HIGH [cycle 17]: PvP harassment of new players.**
  - Mitigations:
    - Protected shooters and targets neither deal nor take a player hit for 3 open-sea banks, or until their own grab;
    - safe water is grown by 40, and every berth is more than 40 studs inside it;
    - water stays capped, so a ship takes 5 hits to sink;
    - there is no sink credit and no score;
    - the 5-min shield and the 15-min pair lock limit grabs.
  - Residual: there is no respawn grace yet. A camper can sink an unprotected ship again as it leaves the zone. A grace (`Steal.RespawnGraceSeconds`) is required in M5c2, before M5g.
  - Proof: session P's `pvp` verdicts, and the S1 `hit*` rows.
- **MEDIUM [cycle 17]: the grab under latency and exploits.**
  - Mitigations:
    - the server hold check (HoldBegan and HoldEnded);
    - standingOn with no grace, checked when the hold begins and again at Triggered;
    - the Include ray from head height;
    - a reach slack of 2;
    - the prompt exists only while the ship can be robbed.
  - A Studio client cannot produce an exploit-style Triggered, so S1's holdOk rows and the reviewer prove that case. A moving deck under real latency is tested in M5g L14.
- **LOW [cycle 17]: a held stolen chest whose victim has no ship is lost.** This happens when the thief's ship sank and then the thief left. It is rare, and the loss is a downward conservation: nobody gains.
- **LOW [cycle 17]: balls splash visibly in the harbor** when fired from ships beyond the arms. They do no damage (rule 2 tests the target hull). Accepted.
- **LOW [cycle 17]: a stolen chest floating for its victim keeps the victim's hasAny true** (BankFirst) for up to 180 s. Accepted.
- **LOW [cycle 17]: the StealPrompt's presence tells every client that a ship can be robbed right now.** That is the gameplay cue. Who was robbed and who is new stay server-side.
- **HIGH [cycle 16]: party routing doing anything on a dark live server.**
>>>>>>> REPLACE

### P50 — Risk Areas: rage from stealing (as built)
<<<<<<< FIND
- **MEDIUM [M5]: rage from stealing.** The rage budget holds:
  - only unbanked cargo can be taken, and only at sea, from online victims, outside safe zones, and never from Protected players;
  - protection ends on a grab or on a hit against another player's ship, resolved at hit time;
  - a 25% salvage share, a 5-min shield and a 3-min revenge marker;
  - a low payout for robbing low-renown ships;
  - banking at every outpost, with the lid beat played only after the in-memory update returns true (BankService).
=======
- **MEDIUM [M5]: rage from stealing.** The rage budget holds (Steal rules, cycle 17):
  - only unbanked, non-personal cargo can be taken, one chest at a time, only at sea, outside safe water grown by 40, and never from a Protected ship;
  - protection ends only on your own grab or after 3 open-sea banks. A Protected shooter's hit does nothing and protection stays, and a Protected target takes no player hit;
  - a 25% salvage share, a 5-min shield from the first grab, and a 15-min lock on the same thief and victim;
  - a stolen chest returns to its owner on a hit, a drop, a reset or a leave, and grabbing back your own chest restores it at full value;
  - the chest marker (there is no revenge marker) and the splash come in M5c2;
  - a low payout for robbing newer players (tiers arrive in M5f);
  - banking at every outpost (M5e), with the lid beat played only after the in-memory update returns true (BankService).
>>>>>>> REPLACE

### P51 — Risk Areas: nil pickupPos (resolved)
<<<<<<< FIND
- **LOW [M4]: a nil pickupPos.**
  - Gift and dev chests have no pickupPos. Stow check 9 and the death stow refuse them and the chest floats, so nothing ever subtracts a nil.
  - This is unreachable in M4, where no rack chest can be lifted. It becomes live with M5 steal only. Charts (cycle 12) places its chest on the rack and never carries one, so the M5 steal and float design must decide the stow rule for gift and chart chests.
=======
- **LOW [M4]: a nil pickupPos.**
  - Gift and dev chests have no pickupPos. Stow check 9 and the death stow refuse them and the chest floats, so nothing ever subtracts a nil.
  - [cycle 17] Decided:
    - gift and chart chests are personal and are never lifted;
    - a grabbed dev or rival chest gets the victim HullRoot's flat position as its pickupPos (stampStolen);
    - a chest returned to a rack keeps that position, and a chest floated for its victim gets the float point. Either way, the victim's stow works within 250 studs.
>>>>>>> REPLACE

### P52 — Risk Areas: charts on more isles
<<<<<<< FIND
- **LOW [M5, from cycle 12]: charts on more isles.** `Isles` rows gain moor points, and the dig's landing check becomes per isle. IsleNorth and IsleEast need their own mounds, and the chart chest becomes stealable cargo with no pickupPos.
=======
- **LOW [M5, from cycle 12]: charts on more isles.** `Isles` rows gain moor points, and the dig's landing check becomes per isle. IsleNorth and IsleEast need their own mounds. [cycle 17] The chart chest stays personal, so it is never stealable.
>>>>>>> REPLACE

### P53 — Mobile Checklist and WAITING ON AIDEN
<<<<<<< FIND
## WAITING ON AIDEN
Cycle 16 (M5b2) raises no entry:
=======
- [x] M5c1 (cycle 17):
  - "🧰 Grab" has a touch path: a hold, or ActionButton's hold mirror.
  - DropButton (the existing 0.12-height slot) lets a stolen chest go.
  - No button is added. Seven fixed toasts fit the Scale Toast (S2).
  - On open-sea servers, the nearest-wins rule makes the ActionButton and E agree on one of your ship's hatch, bail, repair and cannon prompts.
  - Workspace holds 306 parts in Edit, unchanged.

## WAITING ON AIDEN
Cycle 17 (M5c1) raises no new entry:
- Nothing is sold, priced, random-for-money or tradeable, and nothing is spent.
- No universe or Studio menu action is needed beyond the usual Path B publish, which roblox-publisher raises at step 8.
- The steal layer is dark on every live server.

At step 8 the Game Master annotates two existing entries, and never removes one:
- #7: from M5g, cannon hits also damage other players' ships at sea (ships only). It must be answered before the M5g live_publish.
- #6: still not needed. The grab is a hold prompt, and the M5c2 splash is cargo-only.

Cycle 16 (M5b2) raised no entry:
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**Scope**
- M5c is split, and M5c1 is built this cycle.
- **M5c2 "Splash and chase"** is a new slice before M5d. It holds:
  - Crew_Splash;
  - the RivalCarrier dummy;
  - the StealView client (marker, SplashButton, ShieldBadge, the protection hint);
  - an owner-only delivery of the shield and Protected state;
  - the ProtectedVoyages and ProtectedShot toasts;
  - a PvP respawn grace.
- Why split: in one cycle, the splash needs a 12th remote, a new client script with a ui-designer pass, and an R15 dummy, on top of M5c1's ten changed server and client scripts.
- Every M5c1 behaviour can be proven with solo Play:
  - a DevHooks rival, its synthetic thief, and HitOwn;
  - the pure rows;
  - apron moves in the Server datamodel (the cycle-14 O5 precedent);
  - one Client-local WaterLevel cue (N5);
  - computer-player call S.
- A real two-client steal is L14 of the M5g live script, and is never quality-gate evidence.
- Bug #55 is fixed in M5c1, on the client, with no template change.
- **"crew"** means the owner alone until M5d.
- **payoutPercent** is 100 between real players until M5f, because tierOf is 0. A Studio rival's tier proves the 25 row.

**Verifier findings adopted**
- #1 and #2 (execution): this run delivers the complete list, P1-P53 plus this summary. The re-review of the full patched file is the Game Master's step.
- #3 and #16: the Steal read gains `onRival` (standingOn). Walkthrough step 5 and TH3 use it, because AboardShipId names only your own ship (BoardingService.luau:306-333, checked).
- #4 and #17:
  - every SpawnRival passes "port";
  - every Rejoin that is followed by a SpawnRival is followed by a Pier respawn, because a Rejoin respawns your ship at the first free berth (Main devRejoin → join → spawnFor with no preference, checked);
  - devSpawnRival refuses a blocked spot (`refused blocked`; Dev.RivalClearanceSize and RivalClearanceOffset rows), excluding Ships, Loot, Terrain, characters and the zone volumes.
- #5 and #15: the seed GP is added, and V8 uses it. devSeed merges onto the stored profile (PlayerData.luau:1437, checked).
- #6 and #14: every RivalLetGo and RivalBank call passes the name, and Terms states the rule (Main's findPlayer, checked).
- #7: the exclusive group gains BailPrompt and RepairPrompt (names checked in HullService). N5 proves Bail against the aft cannon through a Client-local WaterLevel cue.
- #8: releaseStolen re-anchors `pickupPos` at a float. P41's edge case and P51 are updated.
- #9: the ray origin is lifted by `Steal.RayLiftStuds` 1.5, and TH3 adds the Capstan-side row. Checked: from (2.5, 9.5, -11), the ray is at y 8.8 at z -10 and y 7.4 at z -14, so it clears the Capstan top at 7.
- #10: `CargoService.canGrab` gates the protection write (grabFacts, shipOpen, RaidMe).
- #11: the reclaim branch in grabFromRack, the changelog decision, and the reviewer grep.
- #12: the shield and Protected state move to StealService's memory (`_shieldUntil`, `_protected`). P26 and P35 drop the attribute rows, and M5c2 owns the owner-only delivery.
- #13: step 0d now expects 0 hits (confirmed: 0 in mirror 16a). The HudController edit anchors on the unique chartSpot tail. P21 is renumbered.
- #18: the NotOwnShip step (TH6) runs after the drop let-go (TH5) and asserts `carrying=false`.
- #19: `_lastPvp` and the Steal read's `pvp` field. P1, P2 and P3 expect `refused shooter`, `allowed` and `refused zone`.
- #20: the Studio op `HitOwn` (StealService.dev and Main's op list) and drill TH8.
- #21: H3 (clear parity) and H4 (gift parity). stowChart remains the reviewer's diff.
- #22: TH11 adds the sink-hold restore with its fields, and TH12 covers the racked let-go on leave. The robbed-robber check runs as TH13 in session S rather than as V10: session S is already unprotected with your ship as the thief, so no extra thief walk is needed in V.
- #23: every Fire waits 3.5 s (Cannon.ReloadSeconds 3, checked), and P1 ends with LeaveCannon.
- #24: walkthrough step 6 names the `action` field, and gives a rival-prompt variant.
- #25: "no `rival` key" replaces `rival=null`, and V7 names `slot=1`.
- #26: the census, Face chunks and 0e geometry are fixed. The thief steps are renamed TH0-TH14, not "T", to avoid a clash with computer-player call T.

**Verifier proposals changed or rejected, with reasons**
- **#7, N5 by a Server WaterLevel write: changed.** HullService's stepWater republishes WaterLevel every tick for a player ship (HullService.luau:456-468), so a Server write cannot hold. A Client-local write persists, because setIfChanged on the server never re-sends an unchanged 0.
- **#7, a RepairPrompt drill: not added.** No solo path opens a hole on your own ship at sea. Repair shares the group test by name, and the reviewer reads it.
- **#17, a Pier respawn after V9's second Rejoin: not added.** RivalLetGo has no geometry rule, and the drill proves the chest returns to the new ship wherever it berths.

**Survey proposals adopted (unchanged from the draft)**
- The synthetic carry lives in CargoService's `_synthCarried`.
- devSpawnRival is Studio-only, with `_rivalShips` in release's guard.
- releaseStolen is the one let-go placement, from every path.
- PvP is decided in one branch gated on OpenSea, with no sink credit, and the water cap is kept.
- `BankService.endProtection` is the fourth writer, and `economyChanged` gains protectedVoyagesLeft.
- The split credit gives the M4 writes on a Harbor rack. Salvage comes after takeForBank.
- The StealPrompt is created at run time on `RackBase.StealPoint`, only while the ship can be robbed, with a server hold check and an Include ray.
- NotOwnShip is filtered with 0 new locals.
- originUserId is SET at every grab.
- The personal flag.
- A Protected target takes no player hit.
- tierOf is 0 until M5f.
- A 900 s pair lock.
- The BankZone boot check, and isBusy.
- CargoValue counts a stolen chest at its payout.
- A drop away from your own deck lets the chest go.
- Messages 37-43.
- A stowed stolen chest returns on the thief's leave. This overrides survey 1's "destroy".
- The seed fields and the Session view.
- Risk Areas text fixes.
- Survey 4's "ship attribute Protected" is now server memory (verifier #12).

**Survey proposals rejected or changed (unchanged from the draft)**
- **#55, an OpenSea AshorePrompt reach of 4.5: rejected.** It reverses the bug under OnePerButton.
- **"Hide Ashore near a seat" or "while any cannon is in reach": rejected.** These either leave a conflict or hide Go ashore at its own stand point.
- **Moving HoldHatch: rejected.** It changes the live template.
- **Clearing the hold record on HoldEnded: changed to keeping endedAt.** The event order at completion is not specified.
- **An interim tier from valueBanked: rejected.** That is M5f's job.
- **An ApproachStuds row: not added.** standingOn at began and at Triggered already blocks an approach mid-hold.
- **Several rivals at once: changed to one at a time.**
- **Protect and ClearShield ops: replaced** by the seeds (G, GV, GD, GP) and ShieldEnd.
- **The MaxChestsPerRaid and SinkFloatsCargo rows: not added.** Nothing reads them yet.
- **Float SalvageShare and LowTargetPayoutFactor: replaced by whole percents.**
- **A replicated chase attribute: not built.**
- **StealView, the dummy, Crew_Splash and the respawn grace: deferred to M5c2.**

=== WAITING ON AIDEN ===
- None (no new entry). At step 8 the Game Master annotates #7 (PvP ship damage from M5g, ships only; answer before the M5g live_publish) and #6 (still not needed), and merges roblox-publisher's cycle-17 Path B publish entry.

PATCHES COMPLETE