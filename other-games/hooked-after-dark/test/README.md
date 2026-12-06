# Hooked After Dark: test rig

This is a headless mock of the Roblox engine. It runs the real server and client scripts together, and bot players actually play the game. You don't need Studio.

```bash
test/run.sh            # everything, in both Immediate and Deferred signal modes
test/run.sh lurker     # only tests whose name contains "lurker"
```

**Requirements:** `python3` and the [`luau` CLI](https://github.com/luau-lang/luau/releases), either on your PATH or passed as `LUAU=/path/to/luau test/run.sh`.

**Speed:** the full suite simulates about 2 days of game time (it includes day skips) and takes about 10–15 seconds of real time.

## What it simulates
| Area | Fidelity |
|---|---|
| **Instances** | Every property and method is checked against the real Roblox API (916 classes and 654 enums, generated from luau-lsp's Roblox definitions). Unknown members error the way Roblox does (`X is not a valid member of Y`), and assignments are type-checked (`Unable to assign property…`). |
| **Server and clients** | Separate contexts with their own `require` caches. `RunService:IsServer()`, `Players.LocalPlayer`, and ServerStorage/ServerScriptService hidden from clients. |
| **Remotes** | 60 ms latency each way. Real serialization rules (functions dropped, mixed tables flagged, server-only Instances arrive as nil). Events sent before a client is listening are queued. |
| **Scheduler** | `task.*`, `os.clock`/`os.time`/`GetServerTimeNow` on a virtual clock, Heartbeat/RenderStepped, and an optional **Deferred** signal mode (the default behavior for new places). |
| **DataStores** | Regular and Ordered stores. They persist across simulated server restarts. Studio failure modes are included: an **unpublished place** makes `GetDataStore` throw, and **API access off** makes `UpdateAsync` throw. Only storable values are accepted. |
| **Players** | Join/leave, character spawn, Backpack and tool equip/unequip events, ProximityPrompts, GuiButton clicks, held mouse/touch input, Kick. |
| **Services** | TweenService, MarketplaceService (receipts with retries, pass ownership), AnalyticsService (argument checks), CollectionService, ScriptContext.Error, and stubs for Social, AvatarEditor and Sound. |

**Not simulated:** physics, rendering, real networking, terrain collision, animation. Things like the rod grip angle, how the water looks, and physical movement still need a look in Studio. The DEV panel helps with that (see below).

## What's covered (39 tests; see Tests.luau)
- **Booting in three environments:** published, unpublished `.rbxlx`, and Studio with API access off.
- **Join and HUD:** the HUD, the first hint and the auto-equipped rod.
- **Onboarding:** a guaranteed easy first catch, and a sloppy first-timer still landing it.
- **First minutes:** join → sell → buy the Oak Rod through the UI, timed.
- **Casting rules:** no casting from land, side casts forgiven when facing along the pier, a full bag blocks casting.
- **Reel minigame:** win rates measured at 0.15 s, 0.30 s and 0.45 s reaction times.
- **Selling:** exact payout, refused when away from the market.
- **Night and the Lurker:** the warning ring, the strike, a bystander left untouched, free rescue, cleanup.
- **Saving:** leave/rejoin, server shutdown, and a crashed server's session lock that blocks and then expires.
- **Purchases:** receipts never double-grant, including during a DataStore outage. Game pass detection.
- **Daily rewards** across a day boundary.
- **Rebirth:** what resets, what stays, auto-fishing.
- **Anti-exploit:** junk remote arguments, cast spam, instant-reel cheats.
- **All 5 UI panels.**
- **Multiplayer:** the Legendary announcement and the invite prompt.
- **Respawn.**
- **Daily quests:** progress from real play, claiming through the UI, no double or unfinished claims, next-day rollover.
- **Mutations:** measured odds, the tutorial fish never mutates, the Shiny shows in the popup, the Index and the ×3 sell price.
- **Beacons and Frenzy:** costs, progress shown to everyone, the Frenzy luck reaching the fish roll, no Lurker during a Frenzy, bait for helpers, reset.
- **Leaderboards:** global boards shared across servers, and the this-server fallback in unpublished places.
- **Studio dev tools:** they work in Studio, are fully disabled on live servers, and the error console shows errors.
- **HUD layout** on a phone, a small phone, a tablet and a desktop: everything on screen, nothing overlapping.
- **40-minute bot playthrough** as an economy and stability check.

## Layout
```
test/run.sh            entry point
test/run.luau          runner + report
test/Tests.luau        the test cases
test/lib/Kit.luau      game-specific helpers (spots, reel bot, sell, menus)
test/engine/           the mock engine (Engine.luau core, World.luau services, ClassDB.luau generated)
test/tools/            bundle.py (Rojo project → Luau bundle), gen_classdb.py, minigame_sim.py
```
