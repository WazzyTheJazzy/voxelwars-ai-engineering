=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used: offline task, no Studio call of any kind.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\tests.md
Architecture: r3w2\design.md ("Tests") and the plan's "Wave 2" and "Wave 3" sections; the law is r3w2\contract.md (sections 0, 1.1, 3.1-3.9, 6, 8), on top of r3w1\contract.md
Mode: E cross-cutting (the tests owner's part: one new harness ModuleScript plus MetaHarness's loader, offline)
Task: Write LoopHarness (C171) with fail-first controls, and plug it into MetaHarness.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2

SCRIPTS CREATED:
- ServerStorage.VoxelTest.LoopHarness (ModuleScript, 2018 lines, 69,551 bytes / 67,885 chars, sha256 6aa7040388b70a0181c1f1d61a566f5dffdbb54b2befb49de0a805fc2871f0fd) — C171's four marks (Upgrades, Tiers, PlayAgain, Tnt), each running its control first; the commands t171Mark and t171PlayAgain; check C171; the LoopMarks attribute. File: ROOT\new\ServerStorage\VoxelTest\LoopHarness.luau. Its module scope creates and connects nothing. Init returns at once while Config.Loop.Enabled and Config.Explosives.Enabled are both false.

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4903 -> 4918 lines, 159,197 bytes / 158,458 chars) — the LoopHarness loader block, right after the GameplayHarness block (contract 3.9's text, verbatim), and a three-line header entry after GameplayHarness's. [surgical: 2 anchored insertions, 0 BASE lines changed or removed]
  - orig: ROOT\orig\ServerStorage\VoxelTest\MetaHarness.luau, a byte-exact copy of r3w1\new (cmp IDENTICAL), sha256 f71c217c4711a07dd82c07c66b6d0165e9361e9ed3c1a0b1b40f04fb1ac63a2a (the contract's prefix f71c217c4711a07d).
  - new: sha256 23c451d4a6a64c6275af27a356435d39f1ddb4b6847f2b71d0445a3f54eb9882.
  - Rebuild on a newer BASE: `python -I <scratchpad>\r3w2-tests-tools\build_metaharness.py <ROOT>` (each anchor must occur exactly once, or it stops). StyLua leaves the result unchanged.

Rows for contract section 6.1's digest table:

| File (mirror-relative) | BASE | orig sha256 | new sha256 | lines orig -> new |
|---|---|---|---|---|
| `ServerStorage/VoxelTest/LoopHarness.luau` | NEW | none | `6aa7040388b70a0181c1f1d61a566f5dffdbb54b2befb49de0a805fc2871f0fd` | 0 -> 2018 |
| `ServerStorage/VoxelTest/MetaHarness.luau` | `r3w1\new` | `f71c217c4711a07dd82c07c66b6d0165e9361e9ed3c1a0b1b40f04fb1ac63a2a` | `23c451d4a6a64c6275af27a356435d39f1ddb4b6847f2b71d0445a3f54eb9882` | 4903 -> 4918 |

REMOTES:
- No remote added, removed or changed. The harness is reached only through the existing Studio-only BindableFunction ServerStorage.VoxelTest.HarnessCall, which clients cannot reach.
- Queue_Request (RemoteEvent, client->server, payload: (action: string, modeId: string?)), existing: fired by StarterPlayer.StarterPlayerScripts.Controllers.Rewards (Play again) and MetaUI; handled by ServerScriptService.Server.Services.QueueService (QueueActionGap, type, ModeIdMaxLength, known mode, not in a match). Between a t171PlayAgain start and its check, LoopHarness also connects a Studio-only logger for the first player only. It records `{ action, modeId, inMatch, at }` (typed, at most Config.Bots.Harness.LogLimit rows), and on a logged Join it defers QueueService.Leave for him. It is disconnected at the check, or by the next start. It grants nothing and trusts no argument.

INTERFACE CONTRACT: (mode E)
- Attributes: ServerStorage.VoxelTest LoopMarks (number 0..4). LoopHarness is its one writer: 0 at Init, then the tally after every mark, check step and check C171. Readers: the Game Master and check C171.
- Names used exactly as the contract gives them (none invented); each was found in the builder's file (grep, ROOT\new):
  - BedWars: `_Break("Upgrades" | "Tiers", on)`, `ExtraCatalog(match)`, `CanBuy(match, who, entry)`; `team.Data.Upgrades`, `team.Data.SpawnCell`, `team.Data.BedAlive`; `match.Data.Generators[i].{Resource, Interval, Team, Shown}`; `match.Data.TierAt` (written through MatchService.Start's opts.Data) and `match.Data.TiersDone` (read).
  - ExplosionService `_Break("Prime", on)`. VoxelService `Get`, `SetBlock`, `Remove`, `Request` and the reason `"primed"`. ShopService.Purchase. CombatService.Attack.
  - MatchEvents "GeneratorTier" `{ match, step, diamond, emerald }`, "TeamUpgrade" `{ match, team, upgrade, buyer }`, "Explosion" `{ match, placer, position, broken, hit }`, "Damage", "Death", "Knockback".
  - The Client hook's answer `{ id = "C171PlayAgain", shown, pressed, pending, mode, broken, fired = { { mode, inMatch, queued, at } } }`, via MetaHarness's clientEvidence.
  - Contract 3.9: the commands `t171Mark`, `t171PlayAgain { step, control }` and `check C171`; `PLAY_AGAIN_END_AFTER = 5`; the answer `{ ok, matchId, endsIn, closesIn }`; `LoopHarness.Init(deps)`.
- Config keys read (all exist in ROOT\new Config.luau; none requested):
  - Loop: Enabled; Upgrades.{Enabled, Currency, Rows[].{Id, Name, Cost, Effect, Value, Level, Resources}, Copy.{Owned, NeedsFirst}}; Tiers.{Enabled, Steps[].{Diamond, Emerald, Title, Sub}}; PlayAgain.Enabled.
  - Explosives: Enabled, Block, DamageSource, Fuse, RadiusBlocks, Damage, Shop.{Id, Item, Amount, Currency, Cost}.
  - Others: Modes.BedWars.{Explosives, Generators}; ArmorLevels.{Iron, Chain}; Gameplay.HitImmunity (read only; the Gameplay table is never written); HitInvulnerability; BLOCK; Remote.PurchaseGap; EndScreenTime; Bots.Harness.{LogLimit, StartWaitSeconds, LobbyWaitSeconds}; IsStudio.
- Predicates: exactly contract 1.1's forms, including a verbatim copy of `explosivesOn`.
- Authority: unchanged. The harness calls server functions from a Studio BindableFunction. Every outcome it judges is the server's own decision, read back from MatchEvents, the voxel map, the generator records and the attributes. Client evidence is read only, never trusted for state.
- Bands (UPPER_SNAKE constants at the top of LoopHarness):
  - START_DIAMONDS 20; BOT_ARMOR = ArmorLevels.Iron (0.4); PLAYER_ARMOR = ArmorLevels.Chain (0.25)
  - TIER_TIMES {8, 16}; TIER_LATE_SECONDS 0.5
  - NEAR_BLOCKS 2; FAR_BLOCKS 12; LOW_HEALTH 10; MIN_TRAVEL 3
  - FUSE_EARLY 0.2; FUSE_LATE 1; BLAST_HITS 2
  - PLAY_AGAIN_END_AFTER 5

INSTANCES CREATED:
- None in Studio (offline). At apply time, the one new instance is the LoopHarness ModuleScript under ServerStorage.VoxelTest (write order step 3a).
- At run time, only while a command runs:
  - harness Bed Wars matches (MatchService.Start, Source "harness"), with their arenas and idle bots;
  - MatchEvents listeners;
  - the Tnt fixture blocks: Wool, Glass, End Stone, an Obsidian wall and a Stone platform, set inside that match's arena with VoxelService.SetBlock;
  - one temporary wrap of the Tiers match's own `Title` field;
  - the PlayAgain logger connection.
- Every server mark closes its matches before it answers. It also disconnects its listeners, removes every block it set, removes the Title wrap and turns every control off. The player's Armor, Iron, Gold, Diamond and Emerald attributes go back to what they were before the mark.
- PlayAgain's match closes on its own (End + EndScreenTime). Its check disconnects the logger, leaves the queue and closes anything still open.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data touched; harness matches pay nothing: Source "harness" without Data.Meta)

FIXES APPLIED:
- N/A

## How each C171 mark runs (control first, then real; one judge for both)

A mark counts toward LoopMarks only when `pass` (its real path) and `controlFailed` are both true, the GameplayHarness convention. A mark whose predicate is off answers `{ ok = false, error = "switch off" }` and never runs.

| Mark | Where | Control (must FAIL) | Real (must PASS) |
|---|---|---|---|
| Upgrades | Bed Wars, the player and 1 idle bot (2 participants, so 2 teams), on the player's island: player on his spawn, bot one block out | `BedWars._Break("Upgrades", true)`: every team-upgrade purchase is `"noentry"`, and every hit is Wave 1's | 1. With 20 Diamonds (`START_DIAMONDS`), Keen Blades is `"ok"` and leaves 20 - Cost = 16. 2. A second buy is `"rule"`, and BedWars.CanBuy's line is exactly `Copy.Owned` with "Keen Blades". 3. The bot's buy is `"rule"`, its 20 Diamonds untouched, and its team owns nothing. 4. Hits are grounded Wooden Sword hits, never a crit (the attacker stands per FallService.Falling, and a crit fails the mark), each landing on the Armor set just before it: Iron 0.4 on the bot, Chain 0.25 on the player. Before Keen, the player's hit and the bot's are Wave 1's numbers, 20 x 0.6 = 12 and 20 x 0.75 = 15. After Keen the player's is (20 + 5) x 0.6 = 15, and the bot's team (no upgrades) still deals Wave 1's 15. 5. Forge Boost: the player team's Iron goes 1 -> 1/1.5 = 0.667 and Gold 6 -> 4; the other team's stay 1 and 6. 6. Plating II before Plating I is `"rule"` with `Copy.NeedsFirst` and "Team Plating I". 7. After Plating I, the bot's hit on the player is 20 x 0.92 x 0.75 = 13.8, which is 0.92 of the 15 before. 8. Final Diamonds 10. Owned: keen, forge and plating1, not plating2. Exactly three "TeamUpgrade" events, in that order, from the player's team, with buyer the player. Every expected number is computed from Config rows and Items, never typed in |
| Tiers | Bed Wars, 2 idle bots, `Data.TierAt = {8, 16}`, sampled every frame to 18.5 s | `BedWars._Break("Tiers", true)` on the same TierAt: no interval change, no "GeneratorTier", no tier title | 1. Exactly one "GeneratorTier" per step, in order, carrying that step's Diamond and Emerald, within 0.5 s of its time. 2. Every Diamond (4) and Emerald (2) generator changes exactly once per step, to its row (30 -> 22 -> 15 and 60 -> 45 -> 30), within 0.5 s of 8 and 16. 3. Iron and Gold never change. 4. Exactly one title to everyone (`target nil`) per step, with its Title and Sub, on time, counted by wrapping this harness match's own `Title`. 5. `TiersDone` = 2. 6. Every Diamond and Emerald label still shows its countdown, at most the new interval. Each run closes its match before its control is switched off |
| PlayAgain | the Game Master's walk around `t171PlayAgain` start/check (contract 3.9). A harness Bed Wars for the player and 1 idle bot ends 5 s after Playing with the bot's team winning (the player's GAME OVER), then closes after EndScreenTime | the Client hook's `("break", true)`, then start/check with `control = true`. The control counts only when the evidence says `broken = true` and the assertion then fails | Exactly one logged Join, mode "BedWars", `inMatch = false`, and no Join in a match. The evidence has `broken = false`, `pressed = true`, `pending` nil, and exactly one `fired` row with mode "BedWars", `inMatch = false` and `queued = false`. A control check clears any earlier real result, so the real result always follows a control |
| Tnt | Bed Wars, the player and 5 idle bots (6 participants, so 3 teams of 2: 1 teammate, 4 enemies), on the player's island. Layout from his spawn, as (out, up, across): TNT on the Grass at (2,0,0), beside bed half (3,1,0); placed Wool at (2,1,-1) and (3,1,-1); placed Glass at (2,1,1), with placed Wool behind it at (2,1,2); placed End Stone at (2,1,-2), 2 blocks; the placer at (2,0,-5), outside the radius; enemy "near" on the spawn, 2 blocks, with an Obsidian wall 3 blocks behind it; enemy "dying" at (4,0,0), 2 blocks, held at 10 HP; enemy "far" at (-10,0,0) on a Stone platform, 12 blocks; the teammate at (1,0,2), inside the radius | `ExplosionService._Break("Prime", true)`: the placed TNT is inert (no Data.Primed), its Break is `"ok"` at once, and nothing explodes | 1. The player buys TNT for 4 Gold (`"ok"`, 0 left, +1 TNT); the near bot's buy is `"rule"`. 2. The placement goes through VoxelService.Request on map Grass and is `"ok"`; the TNT has Data.Primed. 3. A Break during the fuse is `"primed"`. 4. Exactly one "Explosion", placer the player, 2.8-4.0 s after the placement, with broken = 3 and hit = 2. 5. The TNT and both Wool are gone. The Glass, the shielded Wool, the End Stone, both bed halves (BedAlive true), the Grass under the TNT and every map block within the radius are the same records. 6. The near bot takes exactly one "explosion" hit with itemId TNT, credited to the player, equal (+-0.01) to 60 x (1 - d/9) x (1 - armour) at the root position the blast decided on. It is thrown (a "Knockback" with the player as attacker) and moves at least 3 studs. 7. The far bot and the teammate take no hit and no throw. 8. The dying bot's Death is credited to the player, cause "damage" |

Notes:
- Each server control is switched through `withControl`: on, then the body under pcall, then off under pcall in a finally step. After every mark, `restoreAll` turns all three `_Break` flags off and closes every match the harness opened.
- Upgrades and Tnt run their control and real paths in one match. Tiers needs a fresh `StartedAt`, so it uses two matches.
- Beyond the design table, and all from the contract's own behaviour:
  - Tnt: the shielded Wool, the spared teammate, the exact falloff, the blast's broken and hit counts, and the bot refused TNT.
  - Upgrades: Plating II needing I, Gold under Forge, and the bot refused an upgrade.
  - Tiers: the labels.
  - If one of these fails, that is a finding against the contract, not a band to loosen.

## Exact Studio sequence for the Game Master

Prerequisites:
- Waves 2/3 write steps 1a-9 are applied and their digests proved (contract 6.1). FallService and KnockbackHold are at the version Wave 1 finally ships. The "moves 3 studs" check runs on whichever KnockbackHold Studio holds, and the wall bounds the throw at about 6.5 studs.
- The DevPlayLock and the game check are done.
- **Wave 2 window (contract 10a):** in Edit, `game:GetService("ReplicatedStorage"):SetAttribute("LoopPreview", true)`, then start play (`start_stop_play is_start: true`). The previews are read once, when Config loads, so the attribute must be set before the session starts.
- **Wave 3 window (contract 10c):** also `ExplosivesPreview = true` before starting play. Both previews may be on in one session. ExplosionService.Init runs only at Main's boot, so the Tnt mark cannot run in a session started without ExplosivesPreview.
- Server chunks (`execute_luau`, datamodel "Server"): `H(c, a)` means `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<c>", <a>)`.
- Client chunks (datamodel "Client"): `C(cmd, arg)` means `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.Rewards._PlayAgainFired:Invoke("<cmd>", <arg>)`.
- Never require a game module in a Server or Client chunk.

C171:
1. `H("ping", {})`: expect `templateReady = true` and `players = 1`. Then `return game:GetService("ServerStorage").VoxelTest:GetAttribute("LoopMarks")` should read 0, which proves LoopHarness.Init ran.
2. `H("t171Mark", {mark = "Upgrades"})`, about 25 s. Expect `pass = true` and `controlFailed = true`.
3. `H("t171Mark", {mark = "Tiers", background = true})`, about 45 s. Poll `H("check", {id = "C171"})` every 10 s until Tiers no longer reads "running".
4. PlayAgain, the control:
   a. `C("clear")`, then `C("break", true)`.
   b. `H("t171PlayAgain", {step = "start", control = true})`, about 5 s. It answers `{ ok, matchId, endsIn = 5, closesIn = 11 }`.
   c. Right after b's answer, one Client chunk polls for the button (its window is 3 s; never press before `shown` on the real run):
      ```lua
      local hook = game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.Rewards._PlayAgainFired
      local HttpService = game:GetService("HttpService")
      local deadline = os.clock() + 10 -- endsIn 5 + Meta.MatchHud.EndMomentSeconds 3 + 2
      while os.clock() < deadline do
      	if HttpService:JSONDecode(hook:Invoke("state")).shown then
      		return hook:Invoke("press")
      	end
      	task.wait(0.1)
      end
      return hook:Invoke("press")
      ```
   d. Wait until about `closesIn` + 3 s after b's answer, so the match closes and the player is back in the hub. Never press the Lobby key (contract 11.1 #11).
   e. `C("state")`, which returns a JSON string S.
   f. `H("clientEvidence", {id = "C171PlayAgain", json = S})`.
   g. `H("t171PlayAgain", {step = "check", control = true})`, at most about 3 s. Expect `controlFailed = true`.
   h. `C("break", false)`.
5. PlayAgain, the real run: 4a with `C("clear")` only, then 4b-4g with `control = false`. Expect `pass = true` and `controlFailed = true`. The server log should hold one Join "BedWars" with `inMatch = false`, and the client should show "Joined the Bed Wars queue." (the logger leaves that queue again at once).
6. Wave 3 window only: `H("t171Mark", {mark = "Tnt"})`, about 25 s (or `background = true`, then poll check C171).
7. `H("check", {id = "C171"})`: expect `pass = true`. The evidence reads "LoopMarks 3 of 4; needs Upgrades, Tiers, PlayAgain" with Explosives off, or "LoopMarks 4 of 4; needs Upgrades, Tiers, PlayAgain, Tnt" with it on.

Notes:
- t171Mark answers `{ ok, mark, pass, controlFailed, evidence, marks, seconds }`.
- A second command while one runs answers "busy". LoopHarness's busy flag is its own, so never interleave t170Mark, t171Mark and t171PlayAgain.
- A t171PlayAgain start while an unchecked run is pending ends that run first.
- If a call times out at the MCP, re-run that mark with `background = true` and poll check C171. Its result is stored either way.

## Reruns for this wave (BotHarness keeps a pass from earlier in the same session, so run each in a fresh play session started with the preview on)

1. **BotHarness C08, C09, C10** (architecture.md walkthrough steps 7-9, unchanged). Run them under LoopPreview, and again in the Wave 3 session under ExplosivesPreview:
   - `H("start", {mode = "BedWars", bots = 1, brains = "idle"})`; `H("shell", {team = "@player", block = "Wool"})`; `H("place", {ref = "@1", hint = "besideShell"})`; `H("script", {bot = "@1", cmd = "BreakBed", team = "@player", direct = true})`. Within 5 s, `H("check", {id = "C08"})`.
   - `H("script", {bot = "@1", cmd = "BreakBed", team = "@player", direct = false})`. Within 10 s, `H("check", {id = "C09"})`.
   - `H("start", {mode = "BedWars", bots = 1, brains = "auto", seed = 7})`. Within 240 s, `H("check", {id = "C10"})`. Then `H("stop", {})`. The seed = 11 retry applies to C09/C10 as the walkthrough says.
   - Why:
     - They are the only end-to-end proof that a Bed Wars bot still plays through every changed Bed Wars path. That covers ShopService.purchase's new ExtraCatalog fall-through and BedWars.CanBuy's new first branch (the bot refusal), which runs on every bot "wool" buy C10 counts. It also covers Build's combined kiosk and the Team-tagged generators the bot collects Iron from, plus the label rule.
     - C08 and C09 cover VoxelService.handleBreak, which now checks Data.Primed first. C09 also covers OnBlockBroken's bed destruction.
     - Under ExplosivesPreview, C10's 20+ placements go through handlePlace's new kept record and the place hook (Prime returns at once for Wool).
     - C10's 240 s budget reaches Tier II at 4:00, so the tier step also runs once beside a live bot loop.
2. **GameplayHarness C170**, its current run sheet unchanged: r3w1\reports\tests.md "Exact Studio sequence", one t170Mark per mark, then check C170, expecting GameplayMarks equal to its mark count. Run it under LoopPreview; in the Wave 3 session, run at least Fall, SpawnSafe and KnockBot again. Why:
   - BedWars.MeleeDamage is now defined always (contract decision 4). Every Bed Wars melee hit therefore goes through the hook and must stay Wave 1's exact number: Fall's Bed Wars leg (`hitBeside`, then a death credited to the player) and SpawnSafe's Bed Wars spawns run on the changed Build.
   - Wave 3 adds CombatService.CanDamage and Knockback beside the melee path, which KnockBot, KnockPlayer, SprintHit, Immunity and Crit measure. It also changes VoxelService.
3. **TrainingHarness C64 and C65** (run sheet reports/v1/luau-scripter-polish-slice2.md, Polish on):
   - C64: `H("t64Begin",{phase=1})`; wait 1.1 s; `Run("Enter")`; `H("tRun",{drive="economy",phase=1})`; poll about 16 s; real L key; `H("t64Finish",{phase=1})`. Then `H("t64Begin",{phase=2})`; wait 1.1 s; `Run("Enter")`; `H("tRun",{drive="economy",phase=2,short=true})`; poll; `H("t64End",{})`; `H("t64Finish",{phase=2})`; check C64.
   - C65: in Training, `H("tRun",{drive="items"})`; poll 60-70 s; check C65.
   - Why:
     - Training reuses BedWars.ShopCatalog, the 4-argument BedWars.AddGenerator and BedWars.TickGenerators, and delegates CanBuy/GrantPurchase to BedWars (contract section 7). C64 buys from that shop in Training.
     - C65 gives, places and breaks every block item in Training, TNT included. Under ExplosivesPreview it is the one existing proof that a TNT in Training stays inert: explosivesOn("Training") is false, so Prime returns. A primed TNT would answer "primed" to C65's break and fail it.
- Checked and not needed:
  - BotHarness C02/C04 (Duels melee: Duels is untouched).
  - AudioHarness C108 (Training's own MeleeDamage is untouched; build-bedwars #2: its matches never buy upgrades).
  - TrainingHarness C83 (it prints the Moments' buttons but does not judge them, so a kept PlayAgainButton cannot fail it).
  - MetaHarness C49 (Bed Wars' Eliminate headlines are unchanged).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - LoopHarness 2018 lines, MetaHarness 4918 (wc -l).
  - Both: LF only (0 CR), no BOM, a final LF, `--!strict` on line 1, and a final `return LoopHarness` / `return MetaHarness`. Checked with `python -I r3w2-tests-tools\bytecheck.py`.
  - Non-ASCII: only U+2500 in the section rules (house style), plus MetaHarness's existing U+00B7.
  - Both under 200,000 characters (67,885 and 158,458).
- [x] Remote cross-reference: no remote added or changed (R1-R3)
  - The PlayAgain logger is a Studio-only, temporary second listener on Queue_Request, a remote the clients fire (Rewards, MetaUI).
  - Its client arguments are named action and modeId and are typed before use.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (none in these files, none added; no Robux anywhere, only in-match Diamonds and Gold)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No game handler is added.
  - t171Mark checks the mark name, the predicate (contract 1.1's exact forms) and busy.
  - t171PlayAgain checks the step, `control` is a boolean, the predicate, busy, and that the check's control matches the start's.
  - The logger keeps only the first player's rows, at most LogLimit.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore call)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Gameplay numbers and player strings come from Config, and the expected damage numbers are computed from Config and Items.
  - Harness bands, layout cells and timings are UPPER_SNAKE constants at the top of LoopHarness (contract rule 0.8).
  - No Config.Gameplay row is written.
- [x] Every cross-file name checked against the builders' files in ROOT\new:
  - BedWars `_Break`, `ExtraCatalog` and `CanBuy`; ExplosionService `_Break`; VoxelService `"primed"`;
  - the "GeneratorTier", "TeamUpgrade" and "Explosion" fires;
  - the Rewards hook's answer fields.
  - The MetaHarness loader is contract 3.9's block, byte for byte.
- [x] StyLua and Selene
  - StyLua 2.5.2 (T-Interactive/pipeline/vendor/stylua.exe) with games/voxelwars/stylua.toml: formatted to a fixed point, then `--check` exits 0 on both files. MetaHarness was unchanged by it.
  - Selene 0.29.0 (vendor/selene.exe) with games/voxelwars/selene.toml (std roblox): 0 errors, 0 warnings and 0 parse errors on both.
  - A probe file in the same tree reported 1 error and 3 warnings (undefined global, shadowing, unused), so the rules were live.
  - Lint tree (copies only, outside ROOT): <scratchpad>\r3w2-tests-lint. Its copies are byte-equal (`cmp`) to ROOT\new.
- [x] Switch rule (every prefix): MetaHarness's loader does nothing visible while both switches are off.
  - It finds LoopHarness (absent before step 3a: FindFirstChild returns nil, no warning).
  - Init then returns before Extend, so no check, command or attribute is added, and LoopHarness's module scope connects nothing.
  - With LoopHarness present and both previews off, ChecksPassed/ChecksFailed count exactly what they count today.
- [x] The repo and r3w1 were not edited (`git status --short` empty; r3w1 files were only read, and MetaHarness was copied from it). Only my two owned files, my build/lint helpers in the scratchpad, and this report were written.
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: Studio is forbidden. The Game Master proves the LoopHarness ModuleScript after write step 3a and MetaHarness after 3b.
- [ ] get_console_output clean
  Not run: offline. Studio's Script Analysis will flag BedWars' and ExplosionService's new exports as unknown between steps 3a and 7 (contract 6.2), because LoopHarness names them through `any` lazy loads. This is harmless at run time, and analysis is judged after step 9.
- [ ] Luau strict type check
  No luau-analyze in pipeline/vendor. I checked the types by hand:
  - cross-module values are `any` through lazy requires;
  - optional refinements come after `assert` and `if`;
  - multi-returns are taken by one-value locals;
  - the Title wrap's signature matches Match.Title.

ISSUES:
#1 [MEDIUM]: Never interleave the three harnesses' long commands
Location: LoopHarness `busy` against GameplayHarness's own `busy`
Expected: one command at a time.   Actual: each module refuses only its own second command. A t170Mark started while a t171PlayAgain run is pending would move the player out of the PlayAgain match.
Impact: a false failure of whichever mark was interrupted. Test only.
Fix: Game Master. Run the sequences above one after another. A pending PlayAgain run always ends at its check, or at the next start.

#2 [LOW]: The PlayAgain logger leaves the queue at once on each Join it logs
Location: LoopHarness playAgainStart's logger (`task.defer(QueueService.Leave, from)`)
Expected (contract 3.9): the check step calls QueueService.Leave.   Actual: the check still does, and the logger also does so right after the Join.
Impact: none on any assertion (the client's `queued` is taken before the server answers). Without it, Studio's queue fill (FillAfterSeconds 8 + QueueCountdown 10) could start a real queue match before the walk's step 4g arrives.
Fix: none needed; the reviewer accepts or names a change.

#3 [LOW]: Fixtures and instrumentation beyond design.md's wording, for the reviewer
Location: LoopHarness tntRun, tiersRun, meleeHit
Expected / Actual:
- Tnt builds a 3x3-block Obsidian wall 3 blocks behind the near bot, and a 3x3 Stone platform for the far bot. Both are outside the radius, and Obsidian is immune. The island is 12.8 blocks across, so a bot 12 blocks from a TNT beside the bed needs a floor off the island. The near bot's throw (KnockOut 45) could otherwise reach the island's edge.
- The fixture's Wool, Glass and End Stone are set with VoxelService.SetBlock (Placed = true, the player's team), the same record a placement makes. They are set after the player places the TNT, because the Wool would otherwise hide the Grass's top face from his line of sight.
- Tiers wraps its own harness match's `Title` field for the watch and clears it before closing. That is the only way to count "the title fires once" without a new event.
- Upgrades sets the victims' Armor to Iron (bot) and Chain (player) just before each hit, so (1 - armour) is not 1 and the order "Keen before armour" is tested. The player's attributes are restored after the mark.
Impact: none on live code. All of it is test-only and cleaned up.
Fix: luau-reviewer: accept, or name what to change.

#4 [LOW]: The Tnt mark relies on Bed Wars' island layout
Location: LoopHarness castOf, and the layout constants at the top
Expected: beds at out 3, the shopkeeper at (1,0,-4), Grass to radius 6.4 (Modes.BedWars Build, Kit.Island).   Actual: castOf asserts both bed halves are where Build puts them. A layout change fails the mark with "the Bed Wars layout moved", never with a wrong pass.
Impact: a future Build change needs these constants updated.
Fix: luau-scripter (Tests), only if Build moves.

#5 [INFO]: Durations and the player's trips through the hub
Location: t171Mark, t171PlayAgain
Expected / Actual:
- Upgrades about 25 s, Tiers about 45 s (use background), Tnt about 25 s.
- PlayAgain: start about 5 s, the walk about 15 s, check at most about 3 s.
- Each mark starts and closes its own Bed Wars, so the player respawns in the hub between marks.
- The Tnt real run kills one bot (expected). No mark kills the player: the Upgrades hits are healed before each one, and the placer stands outside the radius.
Impact: about 3 minutes for C171.
Fix: none.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts (1 new, 1 modified), 6,936 lines (LoopHarness 2018, MetaHarness 4918)
READY FOR REVIEW
