=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). READ ONLY: no Studio call was made; the mirror equals Studio
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\build-skywars.md
Architecture: scratchpad r3w1\design.md part 7, the plan's "Wave 1: the fight and the fall", and r3w1\contract.md section 2.14
Mode: D extension (one existing script, offline; the full new Source is in ROOT\new)
Task: Sky Wars island chest guarantee, two refills at RefillAt, the "CHESTS REFILLED" title, the ChestsRefilled event, the "Refill in m:ss" line, and the Data.RefillAt / Data.NoRefill hooks.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Modes.SkyWars (ModuleScript, 290 -> 475 lines) [rewrite]
  - Where it was written: ROOT\new\ServerScriptService\Server\Modes\SkyWars.luau (14,870 characters).
  - The orig copy is ROOT\orig\ServerScriptService\Server\Modes\SkyWars.luau, byte-identical to the mirror (`cmp`).
  - Changed functions, each with its reason and its off-path argument:
    - `addChest` gains `island: boolean?` as its seventh parameter. Each record now holds `Color` (record.Part.Color, captured at creation) and `Island` (island == true). Reason: refill re-tints to the captured colour, and only island chests get the guarantee. Off path: two data fields that nothing reads while the switch is off. Training passes six arguments, so its chest has Island false.
    - `giveLoot(player, tbl)` becomes `giveLoot(player, rollLoot(match, chest))`, per contract 2.14. `rollLoot` makes the same random draws in the same order as today: the roll count, then for each roll `pick` and, for an item, `math.random(Min or 1, Max or 1)`. `giveLoot` then applies the rolls in the same order with today's armour rule unchanged. Off path: `rollGuarantee` returns before any draw, so the draws, the Give calls and the Armor writes match today's.
    - New `rollGuarantee`, `rowsOfKind`, `armourRows` and `rollEntry`. With the predicate on, an island chest of a SkyWars match gets these first, in this order: one Sword-kind row x1, one Block-kind row x Guarantee.Blocks, and one Armor row. Each is a weighted `pick` from the chest's own Loot. Then the normal rolls run. Off path: never reached (the first line returns).
    - `Mode.OpenChest`: one line changed (the giveLoot call above). Every check, the "opened" latch, the tint and the ChestOpened payload are untouched.
    - New `Mode._RollLoot(match, index)`. Studio only (`assert(Config.IsStudio, "SkyWars._RollLoot is Studio only")`). It returns the same `rollLoot` OpenChest uses, guarantee first, and gives, opens and tints nothing. Off path: live code never calls it.
    - `Mode.Build` passes `true` for island chests and sets `match.Data.RefillsDone = 0` only while `refillOn(match)`. Off path: no RefillsDone, and the Island flag is unread.
    - New `refillOn`, `refillTimes`, `nextRefill` and `refillChests`. At each due time, `refillChests`:
      - increments RefillsDone first, so a time can never fire twice;
      - sets every chest to Opened false, re-enables its prompt and runs `Mode.TintChest(record, chest.Color)` through the module table, so TrainingHarness's C84 tint patch still applies;
      - clears `Brain.Looted` and `Brain.LootTries` on every bot in match.Players;
      - shows `match:Title(nil, RefillCopy.Title, RefillCopy.Subtitle, Kit.Gold, RefillCopy.Seconds)`;
      - fires `MatchEvents.Fire("ChestsRefilled", { match, refill, reopened })`.
    - `Mode.Tick`: the cage block is byte-identical. After it, `nextRefill` gives the next time (`times[RefillsDone + 1]`) only while the predicate holds and the cages are released. At most one refill fires per tick, in order. Off path: `nextRefill` returns nil, so nothing happens.
    - `Mode.Scoreboard`: the line list is now a local. With a next refill and `match.State == "Playing"`, it inserts `RefillCopy.Line .. Kit.Colored(FormatTime(t - elapsed), Kit.Green)` right after the phase line (index PHASE_LINE + 1). Off path: the same eight strings in the same order as today.
  - Header comment, the `Items` require (not Polish-only, no side effects), `type Bot`, the `LootRoll` type and three named constants (SWORD_KIND, BLOCK_KIND, PHASE_LINE) were added.
  - The predicate is exactly `Config.Gameplay.Enabled and Config.Gameplay.Refill.Enabled`, read at every use, plus `match.Data.NoRefill ~= true` (contract section 1). No row is copied into a module-scope local.
  - How a play test sees it, with the master and Refill switches on:
    - Your island chest always gives a Stone or Iron sword, 32 Wood or 32 Cobble, and Chain or Iron armour (the Armor attribute rises unless you already have better), then the usual 3-5 rolls. The middle chests are as today.
    - The scoreboard shows "Refill in 2:55" under "Game Ends in" once the cages open. The line disappears after the second refill.
    - At 3:00 and 5:30 after the match start (2:55 and 5:25 after the cages open), a gold "CHESTS REFILLED / Every chest has new loot." title shows for 2 s. Opened chests get their colour and their Open prompt back, opening one gives loot again, and bots walk back to chests in reach.
    - In Studio, `opts.Data.RefillAt = { 12, 24 }` fires refills at 12 s and 24 s. `Data.NoRefill = true` makes the match today's build (no guarantee, no refill, no line).

REMOTES:
- None (no remote added or changed). New server-bus event: MatchEvents "ChestsRefilled" { match, refill: number, reopened: number }, fired by SkyWars and read by GameplayHarness (contract section 5).

INTERFACE CONTRACT:
- Attributes: none new. The existing Participant attribute "Armor" is still written only by the loot-giving code here (armour rule unchanged).
- Config keys read (all present in ROOT\new Config, contract 2.1):
  - Config.Gameplay.Enabled
  - Config.Gameplay.Refill.Enabled
  - Config.Modes.SkyWars.RefillAt = { 180, 330 }
  - Config.Modes.SkyWars.RefillCopy = { Title = "CHESTS REFILLED", Subtitle = "Every chest has new loot.", Line = "Refill in ", Seconds = 2 }
  - Config.Modes.SkyWars.Guarantee = { Sword = true, Blocks = 32, Armour = true }
  - Config.IsStudio
- Cross-file names used exactly as in the contract: `Mode.AddChest(match, x, y, z, loot, facing?, island?)`, `Mode._RollLoot(match, index)`, `Chest.Color`, `Chest.Island`, `match.Data.RefillAt`, `match.Data.NoRefill`, `match.Data.RefillsDone`, "ChestsRefilled", `bot.Brain.Looted` and `bot.Brain.LootTries`.
- Authority: the server owns every refill time (Config, or Studio-only match.Data merged by MatchService.Start), every roll and every grant. No client input was added. Chest opens still go through the prompt's server Triggered handler and OpenChest's state, release, latch and range checks.
- For the Tests owner: island chests are `match.Data.Chests[1 .. #match.TeamOrder]`, and the four middle chests follow. `chest.Island` tells them apart.

INSTANCES CREATED:
- None (offline; at run time the only instances are today's ChestPrompts)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Full Source written to ROOT\new; --!strict on line 1, a final `return Mode`, LF only (0 CR bytes), no BOM (first bytes 2d 2d 21), a final LF, 475 lines, 14,870 characters (under 200,000)
- [x] orig copy byte-identical to the mirror (`cmp`)
- [x] StyLua 2.5.2 `--check` with games/voxelwars/stylua.toml: exit 0. The binary is T-Interactive/pipeline/vendor/stylua.exe, the one lib/lint.mjs resolves. The orig also passes.
- [x] Selene 0.29.0 with games/voxelwars/selene.toml (std roblox), from pipeline/vendor: 0 errors, 0 warnings, exit 0. A throwaway negative file was run first and showed unused_variable and shadowing warnings, which proves the config is live.
- [x] Remote cross-reference: no remote touched (R1 and R2 do not apply); no ProcessReceipt here (0)
- [x] No magic numbers added: every tunable is a Config row; Kit.Gold is an existing colour. The armour tint `Color3.fromRGB(80, 56, 30)` is today's line, left byte-identical.
- [x] No DataStore, no loadstring (E3), no permission flag (E2)
- [x] Switch rule argued per function above: with Config.Gameplay.Enabled false, the draws, gives, events, titles, prompts and scoreboard lines are today's
- [ ] Luau type check not run
  No luau-analyze or luau-lsp binary is on this machine (only rojo, selene and stylua are in pipeline/vendor). The types were checked by hand:
  - LootRoll literals omit only optional fields.
  - The `local bot: Bot = p` and `for _, chest: Chest in` annotations take `any` values (match is any).
  - `type(t) == "number"` refines the index result.
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: Studio is read-only and nothing was written to it.
- [ ] get_console_output
  Offline task: nothing ran in Studio.

ISSUES:
#1 [MEDIUM]: SkyWars depends on the new Config (write-order step 1)
Location: ROOT\new\ServerScriptService\Server\Modes\SkyWars.luau, `refillOn`
Expected: Config is applied before SkyWars (contract section 4: step 1 before step 8)   Actual: against today's live Config, `Config.Gameplay` is nil
Impact: if SkyWars were written before Config, `refillOn` would error inside `Mode.Build`, and every Sky Wars match would fail to build and return to the lobby. In the contract's order this cannot happen.
Fix: integrator — keep SkyWars after Config in the apply plan, and run the prefix check with the new Config in place

#2 [LOW]: Contract refinement on the scoreboard line
Location: SkyWars.luau `Mode.Scoreboard`
Expected (contract 2.14): the line shows while the predicate holds, NoRefill ~= true, Released and a time remains   Actual: those conditions and also `match.State == "Playing"`
Impact: none in play. Without the extra condition, the Ended scoreboard (MatchService still sends it) would show "Refill in" counting down to a refill that never comes, because Tick stops at the end.
Fix: architect / contract owner — accept the extra condition, or say so and I drop it

#3 [LOW]: RefillsDone exists when NoRefill is set after Build
Location: SkyWars.luau `Mode.Build`
Expected (contract 2.14 "Off"): no RefillsDone   Actual: RefillsDone = 0 is written at Build when NoRefill is unset at that moment
Impact: none. Nothing reads RefillsDone while NoRefill is true. "No RefillsDone" holds when NoRefill comes in through `opts.Data` (merged before Build). A harness that sets `match.Data.NoRefill = true` after the start sees `RefillsDone == 0`, not nil.
Fix: luau-scripter (Tests owner) — in the Refill mark's control, assert "no ChestsRefilled event and no reopened chest", not "RefillsDone == nil"

#4 [LOW]: A bot at refill time stops answering threats until it re-loots
Location: ServerScriptService/Server/Bots/Brains/SkyWars.luau, the "Fight back when approached" branch, which needs `brain.Looted` (unowned and unchanged)
Expected: contract decision 5 clears Looted and LootTries   Actual: while Looted is nil, the brain's first fight branch is skipped
Impact: a bot under attack at 3:00 or 5:30 walks to an unopened chest within IslandChestRadius before it fights back. With no chest in reach and the bot on the ground, Looted latches again on the same tick.
Fix: luau-scripter (Tests owner) — watch for it in the BotHarness C01-C19 reruns; a brain change would be its own row-backed task

#5 [LOW]: Wave 3 note: a destroyed chest would come back
Location: SkyWars.luau `refillChests`
Expected: n/a in Wave 1 (CanBreak refuses chests)   Actual: the refill touches every chest record, with no check that its Part is still parented
Impact: none today. If Wave 3's TNT can remove a chest block, a refill would re-enable a prompt on a destroyed part, and bots could walk to it.
Fix: luau-scripter (Wave 3 TNT owner) — skip records whose `Record.Part.Parent == nil` in `refillChests` if explosions can reach chests

#6 [LOW]: MatchEvents' header list of events does not name ChestsRefilled
Location: ServerScriptService/Server/Services/MatchEvents.luau, header comment (unowned)
Expected: the list of live events includes ChestsRefilled   Actual: it is missing
Impact: documentation only
Fix: whoever next owns MatchEvents — add "ChestsRefilled" to the comment

WAITING ON AIDEN:
- None

TOTAL: 1 script, 475 lines
READY FOR REVIEW
