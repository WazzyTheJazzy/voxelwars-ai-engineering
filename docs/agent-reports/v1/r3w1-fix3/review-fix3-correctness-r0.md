=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (offline, the Game Master's Workflow A2)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called, reads included, as the task requires: the Game Master is writing W01-W18 there now.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\reports\review-fix3-correctness-r0.md
Architecture: r3w1\design.md, r3w1\contract.md (739 lines, fix3), r3w1\prep-report.md (FIX3 section) and the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md ("Wave 1")
Task: Review fix round 3 through one lens: correctness (FallService F6, GameplayHarness F2-F5, the C124 isle moves, the contract text).
Scope: MEDIUM — 2 scripts read in full (FallService 374 lines, GameplayHarness 1971 lines: 2,345 lines), plus the world call I1-training read in full (659 lines), A0-claim and R0-release in full, I2/I3/U1-U3 as diffs against I1/I3, the 4 staged JSONs and architecture-arenas.md as structural diffs against the repo; 17 integration points checked; out of scope: the security and publish lenses, Config/KnockbackHold/the other 14 ROOT\new files (byte-identical to new-r2, reviewed in round 2), and fix 4 (a separate round).
Completeness: every in-scope script read to its last line, counts matched (FallService 375 and GameplayHarness 1972 by the manifest's count; both end `return <Module>` and a final LF). GameplayHarness 770-870 (the Immunity block) was read in FIX\diffs\D02-GameplayHarness.diff, which carries those lines whole.
Play session: none. No Studio call was made.

Integration points (mirror = the repo's v757 src-mirror; ROOT\new where Wave 1 changed the file):
- CombatService.attack (ROOT\new :231-310): the rate gate writes attackLog before the immunity test; invulnerableUntil = now + (kbOn and HitImmunity or HitInvulnerability).
- Config rows: HitInvulnerability 0.45 (:144), MaxAttacksPerSecond 12 (:140), Gameplay.HitImmunity 0.5 (:720), Fall rows (:747-756), the four FallDamage rows (:790, :975, :1134, :1179), SkyWars MinPlayers 2 and CageTime 5.
- MatchEvents.Fire (mirror :44-55): synchronous, one pcall per listener.
- CharacterService (mirror :106-121, :206-211, :248): Died:Once -> onDied; TakeDeathCause "void" or "damage".
- MatchService.HandleDeath (mirror :878-906): the Death payload { victim, killer, cause }.
- MatchService.StandOn / WorldAt (mirror :261-276) and Grid.ToCell (floor(pos / 3)).
- Modes/Training (mirror :128, :181-196, :208-220, :460-473): Released = true; Dummies[i] = { Bot, Home }; not anchored; walkHome only past 2.5 studs; AttackerOn false.
- Modes/SkyWars Build and Tick (ROOT\new :291-339, :403-406), and Kit.Island, Kit.Cage, Kit.RemoveCells and Kit.Ring (mirror Kit :40-124).
- Participant.Name, OnRemoving and FireRemoving (mirror :96-101, :276-289).
- ArenaHarness reachOf and isleReach (mirror :528-551), and MetaConfig KeepOutCells (:3567, :3586, :3621).
- world/90_arena_art_lib.luau: the R.specs table and the IsleId, SeatOn, DecorVersion, DecorTargetParts and DecorMissing attributes.
- tools/world/make_town_art.py --arenas checks (:700-815): isle overlap, keep-out, seat, reach.

FOREMAN FINDINGS: 2 received (1 blocking), both in the integrator's planted control copies. The 27 real tree states all pass: S0-S19, R14-R17 and the delta states D0-D2. Each is exit 0, "MIRROR GATE PASSED", "totals: clean", 0 blocking, schema v4 b9bec3aff5c16421, remote-audit 28 handlers / 55 callers. gate\D2 and gate\S18 hold ROOT\new's FallService and GameplayHarness byte for byte, and gate\D0 holds new-r2's.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau — FALSE POSITIVE.
  - The planted StyLua control. `diff -r gate\S18 gate\CTL-F1` shows only FallService.luau:77, `local FallService = {}` rewritten as `local FallService={}`, plus its manifest row. No written tree holds it.
  - My own StyLua 2.5.2 `--check` (pipeline\vendor, games\voxelwars\stylua.toml) passes ROOT\new's FallService and GameplayHarness and the 8 world calls. A planted control exits 1 in the same run.
  - Non-blocking, so no GATE-CLEAN is needed.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:374 — FALSE POSITIVE.
  - The planted Selene control. `diff -r gate\S18 gate\CTL-L1` shows only `print(undefinedControlGlobal)` added after line 373, plus its manifest row. ROOT\new FallService.luau:374 is `return FallService`.
  - My own Selene 0.29.0 run (games\voxelwars\selene.toml, std roblox) reports 0 errors, 0 warnings and 0 parse errors on the same 10 files. A planted control reports 1 error.
  - No GATE-CLEAN is needed: no tree that will be written contains the line, and S18, D2 and S19 pass.

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 5)

#1 [LOW]: A body whose sample keeps failing keeps its last track, so Falling() can keep answering "falling" from stale data
Location: ServerScriptService.Server.Services.FallService:257-262 (tick)   (mirror: new file ServerScriptService/Server/Services/FallService.luau:259)
Expected: a fault costs only that body's step (contract 2.11 "Fault isolation"), and a crit needs real airtime.
Actual:
- `seen[p] = true` is set before the pcall, so a failing body keeps its track, as the movement report intends.
- If the fault starts mid-fall, the track stays Airborne with a negative Vy, a drop of at least MinDrop and an old AirSince.
- FallService.Falling(p) then answers true on every swing until a sample succeeds, so each of p's hits crits.
- No caller path is known to throw (review-security-r0 #2 found none), and round 2 was worse: one fault froze every track.
Impact: none known today. On a future fault path, the failing player would crit every hit at 1.5x for as long as the fault lasted.
Fix: movement — at the next real FallService write (it moves W03, every digest from S3 on and the delta, so not this round), zero the stale track's speed on a failed sample. Its landing still counts, and Falling is false until a good sample. Add one sentence to contract 2.11 "Fault isolation" in the same touch: "A failed sample keeps the body's track for its landing, with its speed zeroed, so Falling is false until a sample succeeds."
Current code:
```lua
					local ok, err = pcall(sample, match, p, now, params, landings)
					if not ok then
						warnFailed(p, "a sample", now, err)
					end
```
Replacement code (paste as-is):
```lua
					local ok, err = pcall(sample, match, p, now, params, landings)
					if not ok then
						-- The track stays for its landing, but with no stale speed: Falling is false until a sample works.
						local stale = tracks[p]
						if stale then
							stale.Vy = 0
						end
						warnFailed(p, "a sample", now, err)
					end
```

#2 [LOW]: Contract 2.15 says only HitImmunity 0.5 s keeps every Immunity gap at 0.47 s or more, but the mark cannot tell 0.48 s from 0.5 s
Location: r3w1\contract.md:505 (2.15, the Immunity bullet); ServerStorage.VoxelTest.GameplayHarness:776-818 (immunityRun)
Expected: the contract says exactly what the mark proves.
Actual: the swing 0.45 s past a hit is refused "invulnerable", and that refusal writes CombatService's attackLog (CombatService:236 runs before the immunity test at :256).
- So the next hit can land only after the rate gate. The real gap reads about max(HitImmunity, HitInvulnerability + 1/MaxAttacksPerSecond), which is about 0.53 to 0.55 s.
- Any HitImmunity from about 0.47 s to 0.53 s reads the same. The mark proves "the HitImmunity row is in force and above about 0.47 s", not 0.5 s.
- It does what the critic asked (#3): it fails at 0.45 and passes at 0.5. The code's own comment (GameplayHarness:113-114) is accurate.
Impact: documentation only. A reader could take the Immunity pass as proof of exactly 0.5 s.
Fix: contract — replace line 505 with the text below. No code change.
Current text (contract.md:505):
```text
  - It passes when all of them land and the smallest gap between two landed hits is at least `IMMUNITY_MIN_GAP` (0.47 s). Only `Config.Gameplay.HitImmunity` (0.5 s) keeps every gap there: the swing made 0.45 s past a hit is refused ("invulnerable"), and a later one lands.
```
Replacement text:
```text
  - It passes when all of them land and the smallest gap between two landed hits is at least `IMMUNITY_MIN_GAP` (0.47 s). With `Config.Gameplay.HitImmunity` in force, the swing made 0.45 s past a hit is refused ("invulnerable"). That refusal also sets CombatService's rate gate, so the next hit lands about 0.53-0.55 s after the last. The mark therefore proves that HitImmunity is in force and above about 0.47 s; it does not measure 0.5 s exactly.
```

#3 [LOW]: Contract 2.15 does not describe the Fall mark's new legs, its every-leg control, or SpawnSafe's row test
Location: r3w1\contract.md:501-516 (2.15 Marks and the Controls row `| Fall | FallService._Break("Fall", true) |`); GameplayHarness:1047-1232 and :1396-1398
Expected: the contract says what each mark asserts, as it now does for Immunity.
Actual: the code (F2, F3, F5) asserts the following, and 2.15 says none of it:
- Fall runs three legs per run, each in its own matches: Bed Wars, a Training dummy and a bot-only Sky Wars match after its cages open.
- Each leg requires its mode's FallDamage row, and Duels' row is required too.
- The Bed Wars lethal drop must give one "fall" hit with no attacker, before a "damage" death credited to the player.
- Fall's control counts as failed only when every leg it measured failed. The mark takes about 80-100 s and runs with `background = true`.
- SpawnSafe now also requires the Sky Wars and Training FallDamage rows.
The Controls row is true but incomplete.
Impact: documentation only. A reader briefed from the contract would expect Fall to need one Bed Wars match and finish in about 20 s.
Fix: contract — insert these bullets after line 507 (before `- **Attribute:**`), and change the Controls row. No code change.
```text
- **Fall** (fix3, critic #4, review-correctness-r2 #1). Each run plays three legs, each in its own matches. Every leg first needs its mode's FallDamage row true, and Duels' row must be true too (a flat floor, so no drop):
  - Bed Wars: a FALL_DROP_BLOCKS (7) drop is one "fall" hit of 20 with no attacker. Then the player's hit, and a 25-block drop whose one "fall" hit, with no attacker, comes before the bot's death. That death has cause "damage" (never "void") and is credited to the player.
  - Training (skipped without Polish, but its row is still required): the first dummy's 7-block drop at its post is the same one hit of 20.
  - Sky Wars (idle bots, after `Data.Released`): a bot's 7-block drop onto its own island top, under its removed cage, is the same one hit.
  - The run takes about 80-100 s, so it runs with `background = true`.
- **SpawnSafe** (fix3, review-publish-r2 #2) also needs `Modes.SkyWars.FallDamage` and `Training.FallDamage` true. A false row fails it instead of passing it vacuously. A false Bed Wars row already fails its control.
```
Controls row, current:
```text
| Fall | `FallService._Break("Fall", true)` |
```
Controls row, replacement:
```text
| Fall | `FallService._Break("Fall", true)`; the control counts as failed only when every leg it measured failed (fix3) |
```

#4 [LOW]: FIX\world\plan.md expects the wrong script digest after the delta, and says every failure rolls back when only checked failures do
Location: ROOT\fix3\world\plan.md:68 ("At S18 expect 159 / 1506002480") and "What each I call checks", "After the write"; ROOT\fix3\world\I1-training.luau:571-640 (phase 2, with the same shape in I2, I3 and U1-U3)
Expected:
- The plan names the state the calls really run at.
- "Any failure ... puts the clone back" holds.
Actual:
- After the delta, each I call ends `scripts 159 / 321746542 unchanged` (S18'). FIX\apply-delta.md steps 9-11 and integrate-fix3 #4 already say so. The calls themselves compare before against after, so they are correct as written.
- Every checked failure in phase 2 calls `restore()`. R.build and R.verify run under pcall.
- But the reads between them (fingerprint, compare, tightestMargin, scriptDigest) have no catch-all. An unexpected Luau error there would end the chunk with an error, not a STOPPED line, and would leave the new set in place with no rollback. I found no statement there that can throw on a set R.build made.
Impact: an operator who reads plan.md alone could stop a correct run on a digest mismatch, or not know what to do after a thrown error.
Fix: world — text only, so no call bytes or sha256 move.
- Change plan.md:68 to: "The scripts are unchanged: each call's final line says `scripts <n> / <digest> unchanged`. After the fix-round-3 delta (FIX\apply-delta.md steps 1-6) expect 159 / 321746542; at round 2's S18 it would read 159 / 1506002480."
- Add under "Rollback inside a call": "If an I or U call returns a Luau error instead of an OK or STOPPED line, stop. Run the same call again: it writes nothing unless the set reads its FROM, and its STOPPED line reports what the set reads. If that is the call's TO, run the matching U call (or, after a U call, the I call), then continue from that state."

#5 [LOW]: Fix 4's Crit harness patch is drafted against new-r2's GameplayHarness, which this round replaces
Location: ROOT\fix4\reports\fix4-crit.md (it read "GameplayHarness 1-1159 and 1405-1714 of 1714", which is ROOT\new-r2); ServerStorage.VoxelTest.GameplayHarness (ROOT\new, 1971 lines)
Expected: the next GameplayHarness write carries fix 3's F2-F5 and the Immunity mark, plus fix 4's Crit change.
Actual: fix 4's Crit patch targets new-r2. If it lands as a whole-file copy of a patched new-r2, it drops the ninth mark, the three Fall legs, the stricter kill-credit judge and SpawnSafe's row test. Two things make the hunk route safe:
- critHit through MARKS.Crit (ROOT\new :872-965) is byte-identical to new-r2's: D02-GameplayHarness.diff has no hunk in that range.
- The delta's D02 refuses any source that is not the reviewed new-r2 (replay D1/D12).
Impact: a lost round of test fixes, and an integrate chain that silently stops matching ROOT\new.
Fix: integrate — apply fix 4's Crit change as a hunk to ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau, never by copying a file. Then rerun integrate on that tree: chain, gen-delta from the state Studio holds (`gen-delta.mjs --from <that state's Sources> --from-chain <its chain>`), gates and replay, as integrate-fix3 #2 says. Never force a claim.

KID SAFETY:
- Paid grants: no purchases in the change set. FallService, GameplayHarness and the world calls contain no MarketplaceService, Prompt*Purchase, PurchaseFinished or grant.
- ProcessReceipt count: 0 added. The place keeps its one handler (ReceiptService), and exploit-lint finds nothing in all 27 states.
- PolicyService: not applicable. No paid random item or paid trade is added. Sky Wars chests are free match loot.
- Free text between players: no TextBox. Neither changed script nor any world call creates or reads one.
- Client-supplied amount/reward/position/outcome: none.
  - No remote was added or changed (remote-audit: 28 handlers / 55 callers in every state).
  - FallService takes no client input. Its speed comes from sample deltas, and landings go through the server's own Damage call.
  - The harness is reached only through the Studio-only ServerStorage BindableFunction.

VERIFIED CORRECT:
- Security: FallService has no handler, and GameplayHarness has no remote. t170Mark still checks the mark name against MARKS and refuses while busy. Init asserts Studio and returns with the switch off.
- Data: no DataStore, profile or schema code. schema-guard reads v4 b9bec3aff5c16421 in all 27 states.
- FallService F6 (the D01 diff, 9 hunks, read in full):
  - Each participant's sample runs as `pcall(sample, match, p, now, params, landings)` (:259). Each landing runs as `pcall(dealFall, p, landing.Damage)` (:278), and dealFall makes exactly the round-2 call `CombatService.Damage(p, damage, nil, true, FALL_SOURCE)` (:147).
  - Nothing is dropped. A failing sample no longer ends the walk, and the unseen-track sweep (:267-271) and every later landing still run. The `match.State == PLAYING and match:IsAlive(p)` guard is unchanged.
  - Cadence unchanged. `accumulated` and SampleSeconds behave as before, a long frame still costs one sample, and `now = os.clock()` is taken where the old pcall argument took it.
  - Math unchanged. sample, floorUnder, land, landingDamage, fallDamageOn, Falling and Debug are byte-identical apart from two comments.
  - Warnings are rate-limited per key: claimWarning (:97-104), warnFailed (:107-111), with WARN_REPEAT_SECONDS = 30 as a named log constant (Config is frozen this round).
  - warnedAt is bounded. OnRemoving clears it beside tracks (:367-370), and that covers players (PlayerRemoving) and bots (BotService.Release -> FireRemoving). Participant.Name is nil-safe and returns "?".
  - The switch rule holds: module scope adds only a number, two strings and an empty table.
- GameplayHarness F4, Immunity (:770-870), traced against CombatService.attack:
  - Under the control (_Break("Knockback"): immunity 0.45), invulnerableUntil = now_c + 0.45. The next swing waits for `at + 0.45`, where `at` is read after Attack returns, so it is at least now_c + 0.45, and it lands on the first frame past it. Gaps read 0.450-0.467 at 60 Hz, so the smallest is under 0.47 and the control fails.
  - On the real path (0.5), that swing is refused "invulnerable" and writes attackLog. The rate gate (1/12 s) then holds until about +0.533, so gaps read about 0.53-0.55, at least 0.47, and the mark passes.
  - A Knockback switch off reads like the control. MARK_NAMES has 9 names with Immunity fourth, and tally and check C170 want #MARK_NAMES (9).
  - Cleanup: closeSessions at the end, and restoreAll (Knockback off, closeSessions) on any error.
- GameplayHarness F2 (bedFallJudge :1058-1071) rejects each case it claims:
  - a void kill: no "fall" hit on the lethal drop, and cause "void";
  - a second fall hit;
  - an attacker on the hit;
  - a death before the hit (death.at < fatal.at);
  - a death credited to anyone but the player.
  Short-circuit order guards the nil `fatal`. Under _Break("Fall") there is no fall hit, so the control fails.
- GameplayHarness F3: `rowsOn` (:1397) fails SpawnSafe on a false Sky Wars or Training row. A false Bed Wars row leaves the control's lift dealing 0, so `controlFailed` is false and the mark fails.
- GameplayHarness F5 (:967-1232):
  - Each leg's judge requires its row, and fallJudge also requires Duels' row.
  - fallControlFailed needs every measured leg to fail, so each leg proves on its own that it can see fall damage.
  - The Training dummy is a server-owned, unanchored bot (Training :188-196, :208-220). It stays put because walkHome starts only past 2.5 studs off Home. The island at cell (-6, 0, -4) lies inside IslandRadius 8.
  - Sky Wars: Kit.Cage's floor (y 3) and roof (y 6) cells are removed at release. The island top is local y 0 at the ring point. The tree and the chest are at least one cell off the centre (Kit.Ring rounds the ring point). islandStand's `Grid.ToCell(spawn) - OriginCell` gives the ring point's X/Z, because StandOn returns cell centres.
  - dropFrom's 21-studs pin exceeds TeleportStuds 20, so PeakY is the pinned feet, and the 0.25 s pin keeps it there: 7 blocks deal 20 and 25 blocks deal 110.
  - Every leg closes its own sessions on success. On error, startMatch and startTraining have already put the match in `sessions`, and restoreAll closes it.
- Format strings: every new string.format has as many arguments as specifiers (Immunity 6, immunityText 5, Fall 8, fallText 10, dropText 5, SpawnSafe 10).
- C124 isle moves:
  - Structural diff of the staged placements against the repo (my scratch script):
    - Bed Wars: Diag moves (+6, 0, +6) with 1 seated row, and the team-frame Home moves (0, 0, -9) with 7 team rows.
    - Sky Wars: Ruin moves (+3, 0, 0) with 6 rows, and Pillars (+6, 0, +6) with 2 rows.
    - Training: Yard moves (0, 0, -9) with 18 rows, SideE (+6, 0, 0) and SideW (-6, 0, 0) with 1 row each.
    - 0 mismatches: every "on" row moved by its isle's vector, nothing else moved, and no other key changed.
  - Every move is a whole number of cells (3, 6 and 9 studs).
  - The generator on a scratch copy accepts the layout and reproduces FIX\gamecopy\world\91-97 byte for byte. Its checks are isle-on-isle overlap, keep-out plus margin, map blocks, seat (pivot on the surface, footprint on top cells) and reach at reach.gravity 115.
  - The same generator with the repo's old placements at 115 refuses 8 Bed Wars isles: a live control.
  - Reach: reach_table.py on my regenerated sets gives tightest +1.66 at 115 (Training Side) and +9.00 at 196.2, with 19 failing before and 0 after. Its formula, KeepOut halves (145.5 / 121.5 / 73.5) and tops (72 / 90 / 48) equal ArenaHarness reachOf/isleReach and MetaConfig KeepOutCells.
  - fp.py on world-orig and the regenerated chunks gives exactly the FROM and TO fingerprints in I1-I3 and U1-U3.
  - Each U call is its I call with FROM and TO swapped, the old SPEC and the reverse vectors.
  - architecture-arenas.md's new Reach table matches reach-table.md.
- Contract text against code: 2.11 Fault isolation, Init, Resets and Landing; 2.15's order, the Immunity mechanics, its control and 0..9; section 1's shared rows (Knockback carries HitImmunity, FeelFx crits need Debris, the guarantee uses refillOn, 26^2 / (2 x 196.2) = 1.7 under KnockBot's 2-4); and 4's 12b window (after the delta's X1, before K18; FIX\apply-delta.md steps 6-15) all match, apart from #2 and #3.
- Conventions: both Sources have `--!strict` on line 1, 0 CR, no BOM, a final LF and end in `return <Module>`. They are 14,387 and 67,087 characters (under 200,000). New tunables are named UPPER_SNAKE constants. No wait(, spawn(, delay( or loadstring.
- Not confirmed (static read; each is a 13a step):
  - (a) Immunity's control assumes server frames of about 16.7 ms. A steady frame over 20 ms makes the control read 0.47 or more: a false FAIL, never a false pass. Run t170Mark Immunity with Studio's display awake.
  - (b) bedFallJudge's `death.at >= fatal.at` assumes Humanoid.Died runs after CombatService.Damage has fired "Damage". MatchEvents.Fire is synchronous, and Died fires on the humanoid's next step. If Fall's real run reads "death killer=<player> cause=damage" with one lethal fall hit and still fails, compare the two rows' times.
  - (c) A control run that fails a leg for another reason (for example a match that would not start) still counts as failed. The evidence prints both runs, so read Fall's control text.
  - (d) The world calls run only in Studio. FROM matches only if the live sets were built from the repo's current world/91, 92 and 97 (otherwise nothing is written). Live position noise is normalised (`-0.000` -> `0.000`) on both sides.
  - (e) C124 Sets at gravity 115 needs the 13a play session; in Edit it reads 196.2.

WAITING ON AIDEN:
- None

FIX ORDER:
1. #2, #3 (contract) and #4 (world plan.md): text only, any time. No call, Source or digest moves.
2. #5 (integrate): when fix 4 lands, before any rerun of the chain or the delta.
3. #1 (movement): with the next real FallService write, plus its contract sentence.
- None of the five blocks the delta, 12b or 13a.
- Carried, not counted (other owners, already filed):
  - Config.luau:753's singular comment;
  - Main.server.luau's final `return`;
  - contract 2.10's sprint-end text (fix3-contract #2);
  - the plan's C170 table (no Immunity row, Bed-Wars-only Fall row) and its Wave 1 rerun line (C107/C109), which are the Game Master's.

VERDICT: PASS
