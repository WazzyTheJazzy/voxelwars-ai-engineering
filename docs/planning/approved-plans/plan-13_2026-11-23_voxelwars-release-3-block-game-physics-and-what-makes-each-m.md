# VoxelWars Release 3: block-game physics, and what makes each mode fun

## Context

Releases 1 (Controls) and 2 (Wardrobe) are live, and the phone Locker fix is live as v757 ("All good", 23 Nov).
Aiden (23 Nov): "We need to get the gameplay set in now. Treat it like minecraft physics. We want the game to be as
engaging and tied to minecraft as possible... How do we optimize each game? This needs to be completed by tomorrow
and can't spend 3 days fixing bugs." Asked about scope, he said: "research what each of these games need to succeed.
What makes them fun? ... Then let's compile a list of requirements."

**His choices (23 Nov):**
- Keep Roblox speeds (walk 16, sprint 1.3x).
- Switch to the classic floatier jump arc.
- Fall damage in Bed Wars, Sky Wars and Duels, plus Training so players can practise.

**The line we keep:**
- Classic block-game *mechanics* are fair game: knockback, crits, fall damage, TNT, bridging.
- No Minecraft name, logo, textures, mobs, sounds or music. Roblox removes IP-infringing games.
- No borrowed upgrade names. New player-facing text is in our own words, and art and sounds are our own.

**Today's game (from the code survey):**
- **Movement:** stock Roblox Humanoid. Gravity is 196.2 and JumpHeight 4.3, so a jump spends 0.42 s in the air. There is no fall damage.
- **Combat:**
  - Knockback *replaces* the victim's velocity with a fixed (38, 26). The Humanoid then brakes it to about 1 stud of travel (C59 reads 1.01), which is why bot hits feel weak (B1).
  - There is no sprint bonus and there are no crits. Hit immunity is 0.45 s.
- **Items:** nothing explodes. TNT exists only as a block row, so there is no TNT, fireball or snowball in play.
- **Bed Wars:** diamonds buy nothing, and the only timed event is sudden death.
- **Sky Wars:** chests never refill, and a chest can roll no sword or no blocks.
- **Every mode:** the end screen sends you to the hub, with no "play again". Blocks have no break debris.

## What the research says makes each mode fun

Full notes and sources are filed to `reports/v1/research-modes-fun.md` as step 0.

- **All PvP modes:** the fight is the game. The research consistently points to:
  - snappy, consistent hits with about 0.5 s hit immunity and no swing cooldown;
  - sprint hits that knock harder, with re-sprinting as a skill;
  - falling crits with a visible spark;
  - void deaths credited to the hitter;
  - requeue in seconds.

  Old-style combat is drawing crowds on Roblox now: Kit PVP FFA has 19.6k players and 1.8 KIT PVP has 8.5k.
- **Bed Wars:**
  - The tension of respawning until your bed breaks, then the loud bed break and the final kills.
  - Every resource buys something; diamonds buy team upgrades.
  - Timed escalation (generator tiers, then beds gone, then sudden death) so games never stall.
  - TNT to crack layered defences, and blast-proof glass as the counter.

  Roblox's BedWars is the only big game in the genre (16k players); every other is under 1k.
- **Sky Wars:**
  - A fair start: every island guarantees a sword, blocks and armour.
  - Better middle loot, and announced chest refills.
  - Throwables that knock bridgers off.
  - An instant "play again" after an early death.

  Every real Sky Wars game on Roblox is under 1k players, so it is an open niche.
- **Duels:** 1-3 minute loops, an instant rematch and win streaks. Sumo (a fists-only knock-off) has no real Roblox competitor.
- **TNT Run and Spleef:** one-sentence rules, the floor as the timer, 1-3 minute rounds, double jumps, and snowballs in Spleef. Both are open niches on Roblox.
- **Murder Mystery:** short social-deduction rounds, the knife throw, the dropped bow and the "hero". It is crowded on Roblox (MM2 has 139k players), so it stays a side mode.

**Noticed:** a 29k-player shooter called "Voxel Wars" now tops Roblox's "skywars" search. That's a naming question for later, not for tomorrow.

## Requirements

Ranked by impact on fun. **W1, W2 and W3** are tomorrow's waves, each one a publish. **Later** items are filed in next_planned.

### Shared combat and movement (every PvP mode)

| # | Requirement | Today | When |
|---|---|---|---|
| C1 | Classic knockback: half the victim's velocity plus a push held through the air; sprint hits push harder and end the attacker's sprint; the same for bots | fixed 38/26, braked to about 1 stud | W1 |
| C2 | 0.5 s hit immunity, spam-click allowed (server cap 12/s) | 0.45 s | W1 |
| C3 | Falling crits x1.5, with our own spark burst and sound | none | W1 |
| C4 | Classic jump arc: about 0.55 s in the air, still clearing a 1-block step | 0.42 s | W1 |
| C5 | Fall damage of (blocks - 3) x 5 HP in Bed Wars, Sky Wars, Duels and Training; a fall after a hit credits the hitter | none | W1 |
| C6 | Sprint by double-tap W as well as Ctrl | Ctrl only | W1 |
| C7 | Block-break debris: chips while mining, a burst on break | fade only | W1 |
| C8 | "Play again" on the elimination and end screens: back in the same mode's queue in one tap | hub only | W2 |
| C9 | Sprint FOV kick and a hurt camera tilt | none | Later (two camera writers already own FOV) |

### Bed Wars

| # | Requirement | Today | When |
|---|---|---|---|
| B1 | Team upgrades bought with Diamonds: Keen Blades (+5 sword damage), Team Plating I-II (-8% and -16% melee damage taken), Forge Boost (Iron and Gold 50% faster) | diamonds buy nothing | W2 |
| B2 | Generator tiers with announcements and a "next event" line: Diamond II at 4:00, Emerald II at 8:00, then sudden death at 12:00 as today | sudden death only | W2 |
| B3 | TNT for 4 Gold: a 3 s fuse; it breaks placed blocks only; Glass and Obsidian are immune and shield what is behind them; End Stone resists; beds and the map are safe; damage and knockback are credited to the placer | none | W3 |
| B4 | Fireball, a bow and arrows in the shop, traps, Quick Buy, more maps, revealing teams 60 s after their bed breaks, an early bed shield | none | Later |

### Sky Wars

| # | Requirement | Today | When |
|---|---|---|---|
| S1 | Each island chest guarantees a sword, at least 32 blocks and one armour piece | weighted rolls can miss | W1 |
| S2 | Chest refills at 3:00 and 5:30, with a "Refill in" line and an announcement | never refill | W1 |
| S3 | Snowballs (knock bridgers off), TNT in middle chests, survivors highlighted near the end, pearls, more maps | none | Later |

### Duels, TNT Run, Spleef, Murder Mystery

| # | Requirement | Today | When |
|---|---|---|---|
| D1 | The shared combat core (C1-C7) and the rematch (C8) | | W1/W2 |
| D2 | Sumo duel; win streaks on the name plate | none | Later |
| T1 | Three double-jump charges with a counter (TNT Run, Spleef); a fourth TNT Run floor; Spleef snowballs | none | Later |
| M1 | Murder Mystery knife throw; survivors shown to the murderer in the last 45 s | melee only | Later |

## Execution: ultracode workflows

Aiden asked for ultracode. Every offline phase (prepare, review, fix) runs as a multi-agent **Workflow**. Studio phases run one at a time, driven by the Game Master, because there is one Studio and every write and play session is checked through the MCP. Usage before starting: 8% of the weekly allowance, which resets Sun 29 Nov 18:00 UTC. I check it before each workflow and stop fanning out above 60%.

**Workflow A: Wave 1 prep and review**

Agents are `luau-scripter` and `luau-reviewer` agent types. Everything is written to the scratchpad folder `r3w1\` (orig, new, diffs, gate copies); Studio is not touched.

1. **Contract** (1 scripter):
   - Writes the new `Config.luau`, with the Wave 1 rows switched off.
   - Writes `contract.md`, which fixes every cross-file name: `KnockbackHold.Apply`, `StanceService.EndSprint`, `CombatService.SetAirProbe`, the `crit` argument on `Damage` and Combat_Hit, `Interact.OnMining`, `FallService.Falling`.
2. **Build:** 4 scripters in parallel, each owning its own files.
   - **Combat:** KnockbackHold, CombatService, StanceService, AudioEvents, AudioCombat.
   - **Movement:** FallService, Main.server (gravity and the guarded init), Stance.luau, plus the C124 reach check and any ArenaDecor rows it needs.
   - **Client feel:** Interact, FeelFx, ClientMain.
   - **Sky Wars:** SkyWars.luau.
3. **Tests** (1 scripter): GameplayHarness C170 with fail-first controls, the crit-aware pins, and the MetaHarness loader.
4. **Integrate** (1 scripter):
   - Diffs against the mirror.
   - mirror-gate, StyLua and Selene on every prefix of the write order.
   - The digest chain, the apply plan and the rollback.
5. **Review panel:** 3 reviewers in parallel, each with its own lens:
   - (a) correctness, physics and lifecycle;
   - (b) exploits, server authority and kid safety;
   - (c) publish safety of every prefix, plus checks and controls that fail first.
6. **Fix loop:** each round, the owning scripters fix, the integrate step reruns, and only the lenses that failed review again.
   - At most 3 rounds.
   - After that, the two-strikes rule switches the feature off.
7. **Completeness critic** (1 agent): checks every W1 requirement (C1-C7, S1-S2) against the prep and lists anything missing.

Expect about 12-16 agents. That is over the usual 10-agent guideline, which Aiden's ultracode request covers.

**Studio stage for Wave 1** (Game Master, one step at a time):
1. Apply under DevPlayLock with the digest chain.
2. VWDUMP mirror, then mirror-gate.
3. C170 plus the reruns, with knockback tuned through `tKnockSweep` (data rows only).
4. computer-player test play.
5. Board, clean-up, preflight.
6. Aiden's Alt+P, then the published-version check.

**Workflow B: Waves 2 and 3 in one prep**
- It starts as soon as Workflow A passes review, from Wave 1's reviewed Sources, and runs while Wave 1 is in Studio. It has the same seven phases.
- **Builders:**
  - Bed Wars loop: Config, ShopService, BedWars.
  - Play again: Theme and the client title UI.
  - TNT: ExplosionService and VoxelService, plus its Config and BedWars hunks, which go through the integrator.
  - Tests: C171.
- One set of writes carries both switch groups, `TeamUpgrades` and `Explosives`. Wave 2 publishes with Explosives still off. Turning on TNT is then a one-row write once the C171 Tnt marks pass, either in the same publish if it is ready or the next one.

**Timeline estimate:**
- Workflow A takes about 2-3 h. Wave 1 is live about 6 h from the start.
- Workflow B overlaps Wave 1's Studio stage. Waves 2 and 3 are live about 9-10 h from the start.
- That leaves room for one retune round after Aiden plays.

## Tomorrow's build

Each wave below is what its workflow prepares and its Studio stage applies.

### Wave 1: the fight and the fall

**Config rows**
- A new `Config.Gameplay` table goes after `Stance` (about line 628), with `Enabled = false`. Each feature also has its own `Enabled`, so a single feature can be switched off with a one-row write. Starting values follow; Knockback is retuned by measurement.

  | Row | Starting values |
  |---|---|
  | `Gravity` | `{ Enabled = true, Value = 115 }`. With JumpHeight 4.3 unchanged, a jump spends about 0.55 s in the air and still steps up 1 block |
  | `Knockback` | `{ Enabled, Horizontal ≈ 30, Vertical ≈ 26, SprintBonus ≈ 26, KeepOld = 0.5, AirKeepPerSecond = 0.15, MinHoldSeconds = 0.08, MaxHoldSeconds = 0.45 }`. Vertical is set for a peak of about 1 block at the new gravity |
  | `Crit` | `{ Enabled, Multiplier = 1.5, MinFallSpeed = 3, MinAirSeconds = 0.1, MinDrop = 0.5 }` |
  | `Fall` | `{ Enabled, SafeBlocks = 3, PerBlock = 5, SampleSeconds = 0.05, SpawnGraceSeconds = 2, TeleportStuds = 20, Epsilon = 0.05 }` |
  | `Sprint` | `{ DoubleTapW = true, DoubleTapSeconds = 0.3 }` |
  | `Debris` | `{ Enabled, BreakPieces = 10, ChipPieces = 2, ChipSeconds = 0.15, Size = 0.45, Speed = 14, Life = 0.7, MaxParts = 90 }` |
  | `HitImmunity` | `0.5` |

- Mode rows:
  - `FallDamage = true` for BedWars, SkyWars, Duels and Training. Duels has no drop today, so its row is harmless.
  - `SkyWars.RefillAt = { 180, 330 }` and `SkyWars.Guarantee = { Sword, Blocks = 32, Armour }`.
- Audio row `HitCrit`: HitSword's existing asset at Speed 1.4, so nothing needs uploading.
- The old top-level 38/26 and 0.45 rows stay as the switched-off values, so the C56 and C58 pins hold.

**Code**
- **New `Shared/KnockbackHold.luau`, used by the client and by the server for bots:**
  - New velocity = old × KeepOld + push. The vertical is capped at the push.
  - The horizontal is held by a plane-mode LinearVelocity that decays each Heartbeat and is removed on landing, on death, on destroy, or at MaxHold.
  - Interact.luau (about 1165-1171) calls it in place of setting the velocity.
  - CombatService `knockback` (148-158) applies it on the server for bots.
- **CombatService `attack` (160-215):**
  - Sprint bonus when the attacker's `Stance` attribute is "Sprint".
  - A new `StanceService.EndSprint` after a sprint hit lands. It is modelled on SetDrawing (149-160).
  - Stance.luau drops its local sprint on our own landed hit, so `sendLatest` does not re-request sprint.
- **New `Services/FallService.luau`:**
  - A 20 Hz tracker for every match participant: a downward ray that ignores characters, feet from `CharacterRig.FeetY`, and the peak height while in the air.
  - It resets on "Spawned", on a teleport of 20+ studs, and during spawn grace.
  - It provides `Falling(p)` for crits, through `CombatService.SetAirProbe` (no require cycle).
  - On landing it calls `Damage(p, dmg, nil, true, "fall")`. The existing last-hit record credits the hitter, with no extra code.
  - Main.server inits it behind a guard, the same way as ArenaDecor (136-151).
- **Gravity:** Main.server sets `workspace.Gravity` from the row when the switch is on. It replicates to every client, and bots use it too.
- **Crits:**
  - CombatService `Damage` (102-132) gets an optional `crit` argument and passes it on in the "Damage" event and as a fifth argument to Combat_Hit (AudioEvents 74-81).
  - AudioCombat `onHit` plays HitCrit.
- **New `Controllers/FeelFx.luau` (client only):**
  - Debris cubes from a pool, with CanCollide, CanQuery and CanTouch all false. They live in a workspace folder, never under the camera, because C69 counts the camera's children.
  - Fed by Block_Changed "Break", a new `Interact.OnMining`, and crit sparks.
  - Required from ClientMain behind a guard.
- **Double-tap W:** Stance `onInputBegan` (345-355).
- **SkyWars.luau:**
  - The chest roll fills the guarantee first. Refill: chests are marked unopened and their prompts come back. The title reads "CHESTS REFILLED", and a "Refill in" scoreboard line is added.
  - Bots loot again on their own.
- **Gravity side effects to settle in prep:**
  - **C124:** jump reach rises from about 10 to about 13 studs at MaxSpeed 24. Prep computes the arena decor against the new reach and moves any decor island that comes within reach, using ArenaDecor rows.
  - **Hub:** a computer-player walk checks the hub, including Locker, Crates and statues.
  - **Bots:** BotHarness reruns.

**C170 (new GameplayHarness, loaded like FeelHarness)**

Each mark runs its control first. The marks:

| Mark | Asserts |
|---|---|
| KnockBot | A player's hit throws an idle bot about 2.5-3 blocks (measured band) |
| KnockPlayer (B1) | A bot's hit moves an idle player's root the same amount |
| SprintHit | A sprint hit throws at least 4 studs further than KnockBot, and the attacker's stance is Walk afterwards |
| Crit | An airborne hit is a crit doing 1.5x; a grounded hit is not |
| Fall | A 7-block drop deals 20 with no attacker; hit and then dropped 25 blocks, the death credits the hitter |
| SpawnSafe | Zero fall damage from Bed Wars spawn and respawn, Sky Wars cage release + 3 s, and Training spawn |
| Gravity | `workspace.Gravity` equals the row; a jump spends 0.5-0.6 s in the air and clears 1 block |
| Refill | Two refills fire once each; an opened chest opens again; the guarantee holds on 20 rolls |

- The control is `_Break`: it puts back today's behaviour, and every mark must fail under it.
- A Studio-only `tKnockSweep` tunes H, V and the bonus as data, not code.
- **Pins to change:** C108 (AudioHarness), C02 and C04 (BotHarness) and TrainingHarness `damageSince` / dummyDrive. Each logs the crit flag and expects 1.5x on a crit.

**Write order** (every prefix behaves like today's live build):
1. Config, switches off.
2. KnockbackHold, FallService and FeelFx (nothing requires them yet).
3. GameplayHarness.
4. StanceService.
5. CombatService.
6. AudioEvents.
7. AudioCombat, Stance and Interact.
8. SkyWars.
9. Main.server.
10. ClientMain.
11. The harness pins.
12. **Last:** `Gameplay.Enabled = true`, after C170 passes and tuning is done.

**Build order inside the wave:** if the clock runs short, cut from the bottom of this list.
1. Knockback
2. Gravity
3. FallService (crits and fall damage)
4. Sky Wars refills and guarantees
5. Debris
6. Double-tap W

### Wave 2: the Bed Wars loop and "play again"

- **Team upgrades:**
  - `Config.TeamUpgrades` (switch off) holds the four rows in B1, with Currency Diamond and Category "Upgrades".
  - ShopService `purchase` (158-171) also reads `Mode.ExtraCatalog`. Bed Wars' own kiosk shows both catalogs, so Training's shop (which reuses BedWars.ShopCatalog) is untouched.
  - BedWars `CanBuy` and `GrantPurchase` (456-508) get a team branch.
  - `Mode.MeleeDamage` applies Keen Blades and Plating as multipliers. Four places write the Armor attribute, which is why Plating is a multiplier and not an armour value.
  - `addGenerator` (65-95) gets an optional team argument for Forge Boost.
- **Generator tiers (B2):** at 4:00 and 8:00, BedWars Tick lowers the Diamond and Emerald intervals, shows a title, and keeps a "Next: Diamond II in m:ss" line on the scoreboard (about line 560).
- **Play again (C8):**
  - The client remembers the last mode, and the elimination and end titles show a "Play again" button.
  - Back in the hub, the client fires the existing `Queue_Request(mode)`, which the server already validates.
  - This adds Theme rows and changes the client only.
- **C171:** Upgrades marks (prices, refusal of a second buy, exact damage with and without the upgrades, Forge interval 1 → 0.667, Plating -8%), Tiers marks (the intervals change once at each time) and a PlayAgain mark (Studio hook: the request fires once with the right mode). The switch-off control returns "noentry" and leaves no tiers and no button.

### Wave 3: TNT

- `Config.Explosives` (switch off):

  | Row | Value |
  |---|---|
  | Fuse | 3 s, flashing every 0.25 s |
  | Radius | 3 blocks |
  | Power | 4 |
  | Damage | 60 (the placer takes 0.5x) |
  | Knockback | 45 out, 30 up |
  | Resistance | Glass and Obsidian immune, EndStone 3, Wood 1.5, Clay 1, Wool 0 |
  | Shop row | TNT, Utility, 4 Gold |
  | Mode row | `BedWars.Explosives = true` |

  TNT's block row, icon and art already exist.
- **New `Services/ExplosionService.luau`:**
  - **Prime:** primes the TNT on place, then explodes after the fuse only if it is still the same record and the match is still Playing.
  - **Blocks:** breaks only player-placed blocks in this arena, never beds, chests or unbreakable blocks, and only when the blast power at that distance beats the block's resistance. It never breaks through an immune block.
  - **Each break:** `VoxelService.Remove` plus a BlockChanged event with the placer as actor, so sounds and debris come free.
  - **Players:** damage falls off with distance, is credited to the placer, and goes through the new CombatService `CanDamage` and `Knockback` exports. Knockback is skipped where `NoKnockback` is set.
- **VoxelService:**
  - `handlePlace` (461-466) calls a new place hook.
  - `handleBreak` refuses a primed TNT.
  - Placement keeps every existing check (reach, line of sight, rate, bounds, spawn cells).
- TNT stays off in Training and Sky Wars, and bots never buy it.
- **C171 Tnt marks:**
  - Breaking it during the fuse is refused.
  - After the fuse:
    - Wool is gone.
    - Glass, the End Stone two blocks away, the bed and map Grass stay.
    - A bot two blocks away takes damage credited to the player and moves at least 3 studs; a bot 12 blocks away is untouched.
    - A bot on 10 HP dies and its death credits the player.
  - The control `_Break("Prime")` leaves the TNT as an inert block.

## Containment: no three-day bug hunts

- Every feature has its own switch that defaults to today's behaviour, and the master switch is written last.
- Every new check has a control that fails on today's build.
- **Two strikes and it's off:** a feature that fails its check twice after a fix ships switched off and goes to next_planned. The wave still ships.
- **Tuning is data:** knockback, gravity, fall and TNT numbers are Config rows. After Aiden plays ("too floaty", "too much knockback"), a retune is one reviewed row write, not a code change.
- Each wave is its own publish. Wave 1 can be live while Waves 2 and 3 are still being built. If the day runs short, Wave 3 moves to the next day and nothing else waits on it.
- **Allowance:** weekly usage is read before each workflow. If it passes 60%, I stop fanning out and run the remaining steps with single agents. A limit stop would pause everything until Sunday.
- **Studio is one at a time:** workflows never touch Studio. Only the Game Master's Studio stage writes, plays or saves, after the game check and with the DevPlayLock.

## Critical files

All under `src-mirror/`.

- **Shared:** `ReplicatedStorage/Shared/Config.luau`, `Theme.luau`, new `KnockbackHold.luau`.
- **Services:** `ServerScriptService/Server/Services/CombatService.luau`, `StanceService.luau`, `AudioEvents.luau`, `ShopService.luau`, `VoxelService.luau`, new `FallService.luau`, new `ExplosionService.luau`.
- **Server:** `ServerScriptService/Server/Main.server.luau`, `Modes/SkyWars.luau`, `Modes/BedWars.luau`, `ArenaDecor` rows (only if C124 needs them).
- **Client:** `StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau`, `Stance.luau`, `AudioCombat.luau`, new `FeelFx.luau`, `ClientMain.client.luau`, and the end and elimination title UI (MatchHud/Hud).
- **Tests:** `ServerStorage/VoxelTest/` new `GameplayHarness.luau`; pins in `AudioHarness`, `BotHarness`, `TrainingHarness`; the loader in `MetaHarness`.

## Verification

Run for each wave:
1. luau-reviewer PASS on the prep, including every prefix of the write order.
2. Apply, with the digest chain checked at every write.
3. VWDUMP mirror, then `foreman.mjs mirror-gate T-Interactive/games/voxelwars` PASS.
4. Harness checks, where every new mark's control fails first:
   - **Wave 1:** C170 plus reruns of MetaHarness C54-C62, BotHarness C01-C19, TrainingHarness C63-C103, C108, C124.
   - **Wave 2:** C171 Upgrades, Tiers, PlayAgain, plus the BotHarness C08-C10 reruns.
   - **Wave 3:** C171 Tnt.
5. computer-player test by real input:
   - **Wave 1:** a Bed Wars match (sprint hits, a crit, a fall, a void kill credited) and a Sky Wars match (refill and guarantees), plus a hub walk at the new gravity.
   - **Wave 2:** buy an upgrade, see a tier announcement, use Play again.
   - **Wave 3:** TNT through wool beside glass.

   Before every play session: gamecheck and the DevPlayLock.
6. Release board, then the one-chunk clean-up, then the read-only preflight. Then Aiden's Alt+P, published-versions plus the `.rbxl` script sizes against Studio, and schema-snapshot. The schema should come back UNCHANGED, since no saved data changes.
7. Aiden plays each wave. His notes become Config retunes.
