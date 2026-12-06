# What makes each VoxelWars mode fun: research notes (23 Nov 2026)

Aiden asked (23 Nov): "research what each of these games need to succeed. What makes them fun? Spend some time
understanding what makes each game mode fun. Then let's compile a list of requirements."

**Method.** Three web-research passes, one each for:
- Bed Wars
- Sky Wars and Duels
- TNT Run, Spleef and Murder Mystery

They read the classic block-game network's material, the biggest Roblox versions, player forums and design write-ups. Live Roblox player counts come from Roblox's own search API, read on 23 Nov 2026.

**Source gaps:**
- The classic network's official wiki closed in July 2026, and its Fandom mirror, Reddit and some forums block automated reading.
- Figures from those sites come from search-result excerpts; the Bed Wars pass read the Fandom wiki through its public API.
- Unconfirmed general knowledge is marked [unverified].

The requirements built from these notes, with what exists today and which wave builds each one, are in the Release 3 plan. That plan is recorded in state.json under R3-* in next_planned.

**Our line:** classic block-game mechanics are fair game; no Minecraft name, logo, textures, mobs, sounds or music anywhere, and no borrowed upgrade names.

---

## 1. Shared combat (every PvP mode)

**What makes fights fun:**
- **Hit immunity:** about 0.5 s (10 ticks) after each hit.
- **No swing cooldown:** in the old style, damage output follows click speed. The cooldown arrived in 2016 ([GamesBeat](https://gamesbeat.com/minecrafts-newest-update-improves-combat/)).
- **Sprint hits knock harder,** and re-sprinting (W-tap, S-tap) is a real skill ([PvP tutorial](https://minecraft.fandom.com/wiki/Tutorials/Player_versus_Player)).
- **Falling crits:** 150% damage with cross-shaped particles ([Damage](https://minecraft.wiki/w/Damage), [Combat](https://minecraft.wiki/w/Combat)).
- **Void kill credit:** void deaths go to the last hitter, within roughly 10-15 s ([BedWars1058](https://gitlab.com/andrei1058/BedWars1058/-/issues/740)). Hypixel widened this to "deaths shortly after being hit" ([Duels v1.4](https://hypixel.net/threads/duels-update-v1-4-new-modes-game-improvements-divisions-and-more.4456969/)).
- **Hit feedback:** sound, red flash, about 0.05 s hitstop. The animation and sound play on the client right away while damage stays on the server ([guide](https://roblox-melee-combat-system.pages.dev)).
- **Knockback fair across ping:** on Roblox, knockback replication delay "looks like lag" ([DevForum](https://devforum.roblox.com/t/how-to-remove-delay-in-knockback-script/3139836)).

**Fall damage:** blocks fallen minus 3, as damage [unverified]. Maps add water pools and an upgrade cushions falls, which shows how much it matters.

**Old-style combat sells on Roblox now** ([games API](https://games.roblox.com/v1/games?universeIds=10774244015,10769344844)):
- Kit PVP FFA: 19.6k players
- 1.8 KIT PVP: 8.5k, with a level-matched 1v1/2v2 queue

## 2. Bed Wars

**Loop:**
- You spawn with a wooden sword and buy blocks and gear with base iron and gold.
- You bridge out for diamonds (team upgrades) and to the middle for emeralds (top gear).
- You respawn in 5 s while your bed stands. Once it's gone, your next death is a final kill ([wiki](https://hypixel.fandom.com/wiki/Bed_Wars)).

**Early game:** rush or defend. The cheapest rush is 32 blocks for 8 iron ([Lighthouse](https://hypixel.fandom.com/wiki/Lighthouse_(Bed_Wars))).

**Moments players remember** (the network builds achievements around them):
- knocking 5 players into the void
- revenge final kills
- winning in under 10 min
- surviving 10 min without a bed
- fireball and TNT jumps, which have their own practice drills

**Economy (classic):**
- **Blocks:**
  - Wool: 16 for 4 iron
  - Clay: 16 for 12 iron
  - Blast-proof glass: 4 for 12 iron
  - End stone: 12 for 24 iron
  - Wood: 16 for 4 gold
  - Obsidian: 4 for 4 emeralds
- **Swords:** stone 10 iron, iron 7 gold, diamond 4 emeralds.
- **Armour (permanent):** chain 24 iron, iron 12 gold, diamond 6 emeralds.
- **Utility:**
  - Fireball: 40 iron
  - TNT: 4 gold (solo/doubles)
  - Golden apple: 3 gold
  - Ender pearl: 4 emeralds
  - Bow: 12 gold
  - Arrows: 6 for 2 gold
  - Pop-up tower: 24 iron
- **Team upgrades (diamonds):**
  - Sharpness: 4
  - Protection I-IV: 2 / 4 / 8 / 16
  - Haste: 2 / 4
  - Forge: 2 / 4 / 6 / 8
  - Heal pool: 1
  - Traps: a queue of 3

  Source: [upgrades guide](https://hypixel.net/threads/guide-an-extensive-overview-of-diamond-upgrades-in-bedwars.3756227/).
- **Timeline:**

  | Time | Event |
  |---|---|
  | 6 min | Diamond II |
  | 12 min | Emerald II |
  | 18 min | Diamond III |
  | 24 min | Emerald III |
  | 30 min | Beds destroyed |
  | 40 min | Sudden death |
  | 50 min | Game ends |

  Source: [timings](https://hypixel.net/threads/hypixel-bedwars-event-timings.4241322/). Real games last 10-30 min.

**Maps:**
- 219 maps, tagged "Quick and Rushy" or "Long and Tactical". Iron speed is set per map ([maps](https://hypixel.fandom.com/wiki/Bed_Wars/Maps)).
- Base-to-diamond and base-to-middle are about 48 blocks on one map.

**Modes:**
- 4s and Doubles are the most played. Solo is called the least enjoyable.
- Bed Wars peaked at 47.7k concurrent players in 2021.

**Complaints:**
- Sweaty premade teams.
- New players crushed before they reach the shop.
- A stale fireball and knockback-stick meta.
- Long or repetitive games.
- On Roblox: kits seen as pay-to-win.

**Fixes that worked:**
- Timed escalation and auto bed-break.
- Traps.
- On Roblox: a 4-minute bed plating and a 1-minute bed shield ([Bed](https://robloxbedwars.fandom.com/wiki/Bed)).
- Revealing surviving teams 60 s after their bed breaks.
- Weekly free kits and a no-kit mode.

**Roblox BedWars (Easy.gg):**
- 11.86B visits, a 334.7k peak in 2022 and about 16.4k now ([Rolimons](https://www.rolimons.com/game/6872265039)).
- Kits with abilities, a battle pass, ranked play and a Training Room.
- Iron-only base economy: wool is 8 iron for 16.
- It is the only big game in the genre on Roblox. Next is Block Wars at 707; every other is under 1k.

## 3. Sky Wars

**Arc:** cage, loot, then rush or bridge to the middle, then fights, with refills along the way.

**Numbers (classic, 2015 guide)** ([guide](https://hypixel.net/threads/guide-a-complete-skywars-guide-updated.355817/)):
- Solo has 12 players.
- First refill at 3:30, a second 2:00 later.
- "Doom" (dragons) from about 7:30, with a draw at a hard cap of about 9-10 min.

**2017 change** ([update](https://hypixel.net/threads/skywars-update-introducing-the-laboratory.1244891/)):
- Refills came earlier and chests got refill indicators.
- A spawn-island-only refill at 0:30 was added, "so everyone has a chance at picking up gear".

**Refill announcements:**
- Bloxd refills every 2.5 min and announces it in chat; its compass turns on at 7 min ([Bloxd](https://bloxd.io/game/skywars)).
- CubeCraft shows a scoreboard countdown.

**Loot:**
- Island chests guarantee a sword, blocks and armour.
- The middle is clearly better and guarantees armour or a weapon ([minecraft.wiki](https://minecraft.wiki/w/Tutorials/SkyWars)).
- Throwables matter: snowballs and eggs stop rushers and score void kills. A 2025 update cut arrows sharply, because ranged play was too strong ([2025](https://hypixel.net/threads/skywars-angels-rebirth-update.5745688/)).

**Complaints:**
- Campers.
- Long bridges: nobody enjoys "spending 10 minutes building a safe bridge to mid" ([CubeCraft](https://www.cubecraft.net/threads/skywars-update-proposal.394410/)).
- Unfair early deaths.
- Queue times.

**Fixes:**
- Doom, a draw cap, a compass, and a shrinking map.
- Guarantees and the early refill.
- A 4-player Mini mode.
- A "play again" item.

**Roblox:** real Sky Wars games are all under 1k players (SkyRivals 861, SkyWars [SEASON 3!] 768), so it's an open niche.

## 4. Duels

**Most played types:** Bridge, OP, UHC, Classic, Sumo ([Sportskeeda](https://www.sportskeeda.com/minecraft/5-popular-minecraft-games-hypixel-server)).

**Rules:**
- Sumo: 2 min.
- Bridge: first to 5 goals, re-caged 3 s after each goal.

**Why short 1v1 loops hook players:**
- Instant rematch.
- Win streaks, valued so highly that players disconnected to save them until it was fixed.
- Division titles with no dead zones between ranks.
- Leaderboards.

**Sumo:** fists only, knock the other player off a small platform. It needs consistent knockback and an instant reset. On Roblox, "sumo" finds only simulators; the best real PvP result has 23 players.

**Roblox:** RIVALS (146k) dominates gun duels. Block-style duels sit inside Kit PVP games.

## 5. TNT Run

**Loop:**
- Blocks drop about 0.1-0.6 s after contact, so the floor itself stops camping.
- 4-8 floors, with the void below the last ([guide](https://hypixel.net/threads/unofficial-full-tnt-run-guide-guide-tnt.93412/), [plugin](https://dev.bukkit.org/projects/tntrun)).

**Double jumps** are limited charges: you start with 6 ([tips](https://hypixel.net/threads/all-you-need-to-know-about-tnt-run-tips-and-strategies.1708551/)). Rounds last roughly 1-3 min.

**Remembered moments:**
- last-second double-jump saves
- cutting off a rival's path
- long 1v1s on a huge layer

**Complaints:**
- Lag and desync. Fix: fade the block on the client immediately while the server stays the authority.
- Unreadable blocks.
- Beginners cut off and dropped off the last floor.

**Roblox:** open niche. Color Block has 1,071 players; everything else is in the hundreds.

## 6. Spleef

**Rules:**
- The shovel breaks instantly.
- Modern Spleef gives a snowball for each broken block, capped at 16 and limited in throw rate.
- Snowballs break blocks but pass through players.
- 10-minute cap ([Spleef Duels](https://hypixel.fandom.com/wiki/Spleef_Duels)).

**Tumble (console edition):**
- 8 players, 3 rounds.
- A late "Showdown" phase swaps shovels for snowballs.
- Eliminated players spectate and can chip blocks ([Tumble](https://minecraft.wiki/w/Tumble)).

**Complaints:**
- Islanding and snowball spam. The fixes were caps and shrinking arenas.

**Roblox:** open niche.

## 7. Murder Mystery

**Classic:**
- Up to 16 players, with a 4:15 timer.
- The knife arrives at 15 s. The knife throw has a 0.6 s wind-up and a 5 s cooldown.
- The detective's bow has a 5 s cooldown, and shooting an innocent kills both.
- 10 gold buys a bow.
- In the last 30 s the murderer sees everyone ([guide](https://hypixel.net/threads/kingsans-ultimate-murder-mystery-guide.1355967/), [wiki](https://hypixel.fandom.com/wiki/Murder_Mystery)).

**Murder Mystery 2 (Roblox):**
- 12 players, a 3-minute round, the knife at 10 s.
- If the sheriff dies, the dropped gun can make a "hero".
- Murderer powers: Sprint, Ghost, Decoy, Fake Gun ([roles](https://rblxguide.com/games/murder-mystery-2/updates/mm2-roles-guide)).
- About 139k players now, with a 2.24M all-time peak ([Rolimons](https://www.rolimons.com/game/142823291)), driven by a cosmetic trading economy.

**What's fun:**
- Murderer: acting normal, then the throw.
- Innocents: the race to 10 gold, becoming the hero.
- A healthy murderer win rate is about 17-22%.

**Complaints:**
- Detective camping, teaming, an obvious murderer.

**Roblox:** crowded, so ours stays a side mode.

---

## Requirements (summary; the full table is in the Release 3 plan)

**Wave 1** (combat and fall):
- Classic knockback held through the air, with a sprint-hit bonus and sprint reset, for bots too.
- 0.5 s hit immunity.
- Falling crits at 1.5x.
- The classic jump arc, about 0.55 s.
- Fall damage of (blocks - 3) x 5 HP.
- Double-tap-W sprint.
- Block-break debris.
- Sky Wars island guarantees, plus two announced refills.

**Wave 2:**
- Bed Wars team upgrades for Diamonds.
- Generator tiers with announcements.
- "Play again".

**Wave 3:**
- TNT, with blast-proof Glass and Obsidian and End Stone that resists.

**Later:**
- Fireball, bow and arrows in the shop, traps, Quick Buy, more maps, and showing surviving teams after their bed breaks.
- Snowballs, ender pearls, and highlighting survivors near the end.
- Sumo, win streaks.
- Double jumps and a fourth floor in TNT Run.
- Murder Mystery's knife throw and showing survivors to the murderer.
- The FOV kick and hurt tilt.
