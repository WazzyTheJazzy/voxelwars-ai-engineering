# VoxelWars Release 3, Waves 2 and 3: technical design (the brief for every Workflow B agent)

The approved plan is `C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md`; Wave 2 covers requirements B1, B2 and C8, and Wave 3 covers B3. Line numbers below are approximate; re-read the code before relying on them.

## Base

- **Starting point:** Wave 1's reviewed prep. Each file's BASE is `r3w1\new\<path>` where Wave 1 changed it, and the mirror `T-Interactive\games\voxelwars\src-mirror\<path>` otherwise. Copy the BASE byte-exact into `r3w2\orig\<path>` before changing anything.
- **Write order:** Wave 1 is applied first. This prep's writes come after Wave 1's, including after its master switch `Config.Gameplay.Enabled = true`.
- **Switches:** two new groups, both off in this prep.
  - `Config.Loop` (Wave 2) has sub-switches `Upgrades`, `Tiers` and `PlayAgain`.
  - `Config.Explosives` (Wave 3).
- **Final writes:** the Game Master writes `Config.Loop.Enabled = true` and `Config.Explosives.Enabled = true` himself, each after its checks pass. Wave 2 may publish with Explosives still off.
- **Off means today:** every prefix, and every state with a switch off, must behave exactly like Wave 1's switched-on build.
- **Rules:** the same as Wave 1's design (`r3w1\design.md`): `--!strict`, StyLua and Selene, LF, no magic numbers, under 200,000 characters, server authority, mechanics only, player text in our own words, no borrowed upgrade names.

## Config rows (the Contract agent owns Config.luau)

```
Loop = {
  Enabled = false,
  Upgrades = { Enabled = true, Currency = "Diamond", Category = "Upgrades",
    Rows = {
      { Id = "keen", Name = "Keen Blades", Cost = 4, Effect = "SwordBonus", Value = 5,
        Blurb = "+5 damage on every sword for your team" },
      { Id = "plating1", Name = "Team Plating I", Cost = 2, Effect = "Plating", Value = 0.08, Level = 1,
        Blurb = "Your team takes 8% less melee damage" },
      { Id = "plating2", Name = "Team Plating II", Cost = 4, Effect = "Plating", Value = 0.16, Level = 2, Requires = "plating1",
        Blurb = "Your team takes 16% less melee damage" },
      { Id = "forge", Name = "Forge Boost", Cost = 4, Effect = "Forge", Value = 1.5,
        Blurb = "Your Iron and Gold come 50% faster" },
    } },
  Tiers = { Enabled = true,
    Steps = {
      { At = 240, Diamond = 22, Emerald = 45, Title = "Generators upgraded", Sub = "Diamond II and Emerald II" },
      { At = 480, Diamond = 15, Emerald = 30, Title = "Generators upgraded", Sub = "Diamond III and Emerald III" },
    } },
  PlayAgain = { Enabled = true, Label = "Play again", ShowSeconds = 8 },
}
Explosives = {
  Enabled = false,
  Fuse = 3, FlashEvery = 0.25, RadiusBlocks = 3, Power = 4, Damage = 60, SelfScale = 0.5,
  KnockOut = 45, KnockUp = 30,
  Resistance = { Wool = 0, Clay = 1, Wood = 1.5, EndStone = 3, Glass = math.huge, Obsidian = math.huge },
  Shop = { Id = "tnt", Category = "Utility", Item = "TNT", Amount = 1, Currency = "Gold", Cost = 4 },
}
```

Mode row: `Modes.BedWars.Explosives = true`. TNT stays off in Training and Sky Wars.

Sudden death at 12:00 is unchanged, so the scoreboard's "next event" line runs: Tier II, then Tier III, then Sudden death.

## Wave 2 builders

### Upgrades and tiers (BedWars owner: Modes/BedWars.luau, Services/ShopService.luau)

**Catalogue:**
- The ShopEntry type (ShopService about 16-26) gains `TeamUpgrade: string?` and `Level: number?`.
- ShopService `purchase` (about 158-171) also looks up `match.Mode.ExtraCatalog`.
- BedWars builds `ExtraCatalog` (the Upgrades rows as shop entries, Currency Diamond) only while `Loop.Enabled and Loop.Upgrades.Enabled`.
- Its own kiosk (about 171-174) shows both catalogs through CreateKiosk's catalog parameter.
- Training reuses `BedWars.ShopCatalog` (Training about 78, 169), so it must not gain the rows.

**Buying:**
- `CanBuy` and `GrantPurchase` (about 456-508) get a team branch:
  - one purchase per team per upgrade;
  - Plating II requires Plating I;
  - a refused second buy gives our own message;
  - a purchase announces itself to the team ("<name> bought Keen Blades").
- The team's state lives in the match's team table (`match.Data` or the team record; read the code).

**Effects:**
- `Mode.MeleeDamage` is defined only while switched on: (item damage + Keen bonus when the item is a sword) × (1 − victim team's Plating).
  - Plating is a multiplier, because four places write the Armor attribute (BedWars about 215 and 490, LoadoutService about 104-109).
  - Check how CombatService calls `Mode.MeleeDamage`, or whether that hook exists. If not, add the smallest hook through the Combat owner in Wave 1's CombatService (via its owner) and say so.
- Forge: `addGenerator` (about 65-95) gains an optional team argument, so a team's Iron and Gold intervals divide by `Forge.Value` once bought. Training's 4-argument call (about 152) must keep working.

**Tiers:**
- In BedWars Tick, at each Step's At (seconds from the match start), set the Diamond and Emerald generator intervals once.
- Show the Title and Sub to every participant.
- Fire MatchEvents "GeneratorTier".
- Keep a scoreboard line "Next: <event> in m:ss" (the scoreboard is about line 560).
- Generator labels (`GeneratorLabel CountdownFrom`) must read the new intervals.

### Play again (Client owner: the end and elimination title UI, Theme)

- **Find the UI:** read how the server's `match:Title(...)` and the end screen (MatchService about 422-446 and 519-604) reach the client (MetaUI, MatchHud or Hud), and where the "eliminated" and "VICTORY / GAME OVER" titles draw.
- **Remember the mode:** the client keeps the mode id of its current match (from whatever state it already gets).
- **Show the button:** while `Loop.Enabled and Loop.PlayAgain.Enabled`, the elimination title and the end title show a "Play again" button:
  - Theme rows; at least 44 px touch target; phone rows; UIKit style;
  - visible for ShowSeconds and while the title shows.
- **On click:** set a flag. When the client is back in the hub, fire the existing `Queue_Request("Join", modeId)` once and clear the flag.
  - QueueService already validates it and rate-limits it (QueueActionGap).
  - If the player is already queued or in a match, do nothing.
- **Never:** no new remote, and no server trust in anything the client sends beyond today's Queue_Request.
- **Studio hook:** `_PlayAgainFired` lets C171 read what was fired.

## Wave 3 builder

### TNT (Explosives owner: new Services/ExplosionService.luau, Services/VoxelService.luau)

**ExplosionService:**
- **Prime:** when a TNT block is placed (a new `VoxelService.SetPlaceHook`), mark it primed, flash it every FlashEvery seconds, and explode after Fuse.
  - It explodes only if the block is still the same record and the match is still Playing.
  - A primed TNT refuses `handleBreak`.
- **Explode (blocks):** for every block within RadiusBlocks, break it only if all hold:
  - it was player-placed (`record.Placed`)
  - it is in this arena
  - it is not a bed, a chest or `Unbreakable`
  - `Power × (1 − distance / R) > Resistance[type]`, with missing types treated as 0
  - a ray from the centre to the block is not first stopped by an immune block (Glass or Obsidian shield what lies behind them)
- **Each break:** `VoxelService.Remove` plus a "BlockChanged" Break event with the placer as actor. That brings sounds and Wave 1's debris for free, and skips OnBlockBroken, so there are no Sky Wars drops and no bed handling.
- **Characters within R:**
  - Damage falls off with distance and is credited to the placer, through new CombatService exports `CanDamage(attacker, victim)` and `Knockback(victim, vector)`. Owner: Combat, by request through the integrator.
  - The placer takes × SelfScale.
  - Knockback is skipped where `Mode.NoKnockback` is set.
  - Kill credit comes through the last-hit record.

**VoxelService:**
- `handlePlace` (about 461-466) keeps SetBlock's record and calls the place hook.
- Placement keeps every existing check: reach, line of sight, the 14/s rate, bounds, spawn cells.

**Shop and init:**
- The BedWars shop gains the `Explosives.Shop` row only while `Explosives.Enabled`, through the ExtraCatalog or a switched append. Never in Training.
- Bots never buy it.
- Main.server inits ExplosionService behind a guard. Wave 1 left a guarded block for it; check.

**Studio control:** `_Break("Prime")` (Studio only) leaves TNT as an inert block, which is today's behaviour.

## Tests (C171, in GameplayHarness or a new LoopHarness, plugged in like C170)

| Mark | Asserts | Control |
|---|---|---|
| Upgrades | A player with 20 Diamonds buys Keen Blades and is left with 16; a second buy is refused. Wooden Sword damage is (20 + 5) × (1 − armour); a team without upgrades deals exactly Wave 1's numbers. Forge: the team's Iron interval goes 1 → 0.667. Plating: a bot's hit on the team is cut by 8% | With Loop off, the purchase returns "noentry" |
| Tiers | With `Data.TierAt = {8, 16}`, the intervals change exactly once at each step and the title fires once | Loop off: no change |
| PlayAgain | Through the Studio hook, the request fires once with the right mode after returning to the hub, and never in a match | Loop off: no button, no fire |
| Tnt | Place TNT among placed Wool, placed Glass, End Stone two blocks away, beside the bed, and on map Grass. During the fuse a break is refused. After the fuse: Wool is gone; Glass, End Stone, the bed (BedAlive true) and Grass remain; a bot 2 blocks away takes damage credited to the player and moves at least 3 studs; a bot 12 blocks away is untouched; a bot on 10 HP dies, credited to the player | `_Break("Prime")` leaves the TNT as an inert block |

Every mark runs its control first, and the control must fail.

## Write order (after Wave 1)

1. Config (Loop and Explosives both off).
2. ExplosionService (new; nothing requires it yet).
3. The harness.
4. CombatService exports (if any).
5. VoxelService.
6. ShopService.
7. BedWars.
8. The client UI and Theme.
9. Main.server (if it changes).
10. LAST, by the Game Master: `Loop.Enabled = true` after the Upgrades, Tiers and PlayAgain marks pass; `Explosives.Enabled = true` after the Tnt marks pass.
