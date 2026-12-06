# Hooked After Dark test plan

**Status:** the mock suite is reproduced on this PC (2026-11-02): 52/52 in both signal modes, matching the zip's report line for line apart from wall-clock times (`reports/baseline-v5.3-rerun.txt`). It is still a mock engine: nothing has run in real Studio, and the mirror-gate has not run.

## Layer 0: the rig (blockers)

Done: luau 0.743 installed at `C:\Users\aiden\.local\luau\0.743\`, not on PATH.

Done: `test/run.sh` reproduces 52/52 in both signal modes. Prepend the luau folder and a `python3` shim for `C:\Python313\python.exe` to PATH for the run, and set `PYTHONUTF8=1`, because `bundle.py` reads with the cp1252 default. A full run takes about 13 minutes here.

The rig uses fixed seeds and does not reset them between tests (`Kit.luau:16`, `Engine.luau:602-623`), so one seed per mode cannot separate a signal bug from a different draw order. Adding tests before the playthrough, or filtering by name, will probably change its figures with no game change. Put new tests after the playthrough, or make the playthrough reseed.

Run the first mirror-gate. It needs the scripts dumped from an open Studio place through `dump-scripts.luau` and `write-mirror.mjs --out`, and the game dir must be passed explicitly. Expect failures on the first run: S1 for no `SCHEMA_VERSION`, plus strict and naming findings.

## Layer 1: mock suite gaps

These are new tests to write in `test/Tests.luau`. Each one must fail first against the current code, then pass after the Milestone 0 fix.

- Free reroll by cast, inspect, cancel.
- Delayed forged success after 85% of climb.
- `usedAuto=false` bypass.
- Ledge teleport bonus.
- `RequestState` spam and the three other unlimited remotes.
- A 9th player.
- Slots 17-20.
- Raid during Frenzy.
- Second strike over an unrescued `lostBag`.
- Purchases not yet covered: LuckBoost, BagRescue, GoldenBait5, CoinsMedium, CoinsLarge, DoubleMoney, AutoReel, PromptGamePassPurchaseFinished.
- Raid fish at shallow depth, which is the new CRITICAL.
- Pool Reel forged success under `REEL_MIN_SECONDS`.

## Layer 2: economy truth

The 60-minute bot ran on Studio's 75s/75s clock and never pulled in raids, and it only asserts rod >= 3 and zone >= 3.

The fix is to run on the live 360s/180s cycle with `STUDIO_FAST_CYCLE` false, pull in raids, log aquarium contents each round, run at least 5 seeds in each signal mode, and assert ranges for the time to each milestone in the content plan's pacing table.

This settles the signal-mode gap ($8.8K/s and 14.1M against $16.9K/s and 25.5M with the same 249 catches). Source reading says the income path is a pure function of displayed fish, so it is probably one better fish rather than a signal bug. That is unproven until this runs.

To pass, no milestone median may differ by more than 15% between signal modes, and the hand-computed pacing numbers (stated as plus or minus 25%) must be replaced by measured ones.

## Layer 3: real Studio

Run these in order. First boot is the gate for the rest.

- [ ] 1. Server boot time and part count from the runtime build (lake, 1300-stud shaft), and a clean start. Check `Workspace.Map` through the Server datamodel, because an Edit-mode check sees an empty map by design.
- [ ] 2. Terrain and water appearance, Pond check result, spawn safety, spawn facing.
- [ ] 3. Character physics: ledge jumps at listed Power, Lurker fling, ring and ledge detection, pad Touched.
- [ ] 4. Drop camera, Beams, hazard readability and lane input on touch; streaming setting so the shaft actually replicates near the lure; FishPose with real meshes; held-fish weld and network ownership.
- [ ] 5. Mesh import of a rebuilt pack: facing, textures, tri limits, load time. Stand-ins do not count, and a full server with stand-ins is estimated over the part limit.
- [ ] 6. Live day and night timing and a real raid with several players.
- [ ] 7. Published place: DataStore save, session lock across real server hops, shutdown, API budget, global leaderboards.
- [ ] 8. Real test purchases: receipts including a rejoin retry, pass grants, ids replaced from 0.
- [ ] 9. Phone and tablet: UI scale 0.59-0.61 on phones, 44 px targets, FPS and memory on low-end devices, Future lighting cost.
- [ ] 10. SignalBehavior as the place resolves it, default chat behaviour, and the fear questionnaire with Aiden.

## Layer 4: per-milestone play tests

Follow the PLAY-TEST WALKTHROUGH in `reports/content-plan.md`, run by computer-player, with the walkthrough's named attributes as the proof.

## Layer 5: people

Run a small human session before any public step, watching the first 10 minutes for bounce. Nothing can stand in for this. Going public stays Aiden's `live_publish` gate.

## Exit rule per milestone

A milestone exits on all of these: reviewer PASS, mirror-gate PASS, mock suite green in both modes, computer-player `Level completed: yes` with the proof attribute, and no CRITICAL or HIGH open.

## What needs the user

- Installing luau.
- Opening `HookedAfterDark.rbxlx` in Studio (Studio is running, no place open).
- Creating a universe before layers 3.7 and 3.8.
