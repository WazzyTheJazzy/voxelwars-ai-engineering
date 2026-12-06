=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), review round 0, lens: correctness and lifecycle
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704) - not called: the task forbids every Studio call
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-correctness-r0.md
Architecture: r3w2\design.md (brief), plan published-i-am-testing-rippling-moon.md "Wave 2" and "Wave 3", law r3w2\contract.md (on r3w1\contract.md)
Task: Review the Waves 2+3 prep (team upgrades, generator tiers, Play again, TNT, C171) through the correctness and lifecycle lens
Scope: MEDIUM (task risk: HIGH) - 12 changed or new scripts. Read in full: ExplosionService (320 lines), BedWars (854), LoopHarness (2018), CombatService (581), VoxelService (637), ShopService (271). Read by every diff hunk plus the functions each hunk touches: Rewards (1975), Config (3034), Theme (2579), Main (278), Net (161), MetaHarness (4919). 31 integration points checked offline in BASE (r3w2\base\W1F): MatchService Start/Title/Eliminate/LeaveMatch/tick loop/FormatTime, QueueService Join/handler/Broadcast/snapshotFor, MatchEvents.Fire, AnimationCues onKnockback/onDamage, AudioEvents onDamage/onBlockChanged/publish, CosFxService and TrainingService onDamage, Training's shop/generators/MeleeDamage/CanBuy, Items rows and BreakTime, Blocks rows, Grid.Key, Participant helpers, KnockbackHold API, FallService.Falling, InventoryService, BotService.Acquire, UIKit.PriceButton/finishButton/instanceProps, ItemShop render, Interact hold-to-break, MetaHarness clientEvidence. Out of scope: exploits and kid-safety depth (lens b), prefix publish safety and the apply chain (lens c), UI look (ui-designer).
Completeness: every new file and every fully read file to its last line (ExplosionService 320 `return ExplosionService`, LoopHarness 2018 `return LoopHarness`, BedWars 854 `return Mode`, CombatService 581, VoxelService 637, ShopService 271 `return ShopService`). GAP (by design, not by omission): the unchanged bodies of Rewards, Config, Theme, Main, Net and MetaHarness were not reread line by line; each diff (ROOT\diffs W01-W12) shows they equal BASE outside the hunks, and every hunk plus its callers and callees was read.
Play session: none - offline task, no Studio call of any kind was made

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED in all 15 chain states (S0-S12, FL, FA: exit 0, 0 findings, schema-guard v4 b9bec3aff5c16421, ROOT\gate\*-output.txt). The two control copies fired as designed and are not findings against shipped source:
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\ExplosionService.luau - FALSE POSITIVE: an injected unformatted copy that proves StyLua is live; ROOT\new ExplosionService.luau is StyLua-clean (my own `stylua --check` on ROOT\new: exit 0). No GATE-CLEAN: no applied state carries it.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 - FALSE POSITIVE: the injected `undefinedControlGlobal`; ROOT\new ExplosionService.luau:320 is `return ExplosionService`, and my Selene run on ROOT\new reports 0 errors, 0 warnings, 0 parse errors. No GATE-CLEAN: control state only, never applied.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: C171 PlayAgain's client evidence `inMatch` and `queued` can never be true, so it proves nothing about "never while queued"
Location: StarterPlayer.StarterPlayerScripts.Controllers.Rewards:1224-1242 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:1224); ServerStorage.VoxelTest.LoopHarness:1745-1761 (mirror: ServerStorage/VoxelTest/LoopHarness.luau:1745)
Expected: a mark asserts only what it can observe failing (contract 3.9: "the control must fail that assertion"; the harness header claims "one Join was sent from the hub, unqueued").   Actual: `firePlayAgain` returns at line 1230 whenever `Mode ~= nil` or `lobbyQueue ~= nil`, and only then records `inMatch = player:GetAttribute("Mode") ~= nil` and `queued = lobbyQueue ~= nil` (1237-1238), which are therefore always false. `playAgainCore` asserts `sent.inMatch == false and sent.queued == false` (1756-1757): two terms that cannot fail.
Impact: none on players and none on the pass/fail of the design's assertions: "never in a match" is really measured by the server logger's `join.inMatch` (LoopHarness 1837, judged at 1760). Only the "unqueued" claim is unmeasured, and the walk has no queued-at-return scenario.
Fix: luau-scripter (Tests) - in LoopHarness's header line 26 and the check's evidence wording, drop "unqueued" as a measured claim (keep the two terms as a log, or remove them from `playAgainCore`); the server logger stays the measurement. No Rewards change needed.

#2 [LOW]: A PlayAgain run whose check never comes leaves its Queue_Request logger connected for the rest of the Studio session
Location: ServerStorage.VoxelTest.LoopHarness:1828-1849 (mirror: ServerStorage/VoxelTest/LoopHarness.luau:1828)
Expected: every Connect has a Disconnect on every exit (normal end, abort).   Actual: the logger is disconnected only by `t171PlayAgain` check or by the next start. If the Game Master's walk aborts after "start" (MCP timeout, Studio drop, a forgotten step), the logger stays live: every later Join by the first player is un-queued again at once (`task.defer(QueueService.Leave, from)`, line 1841), and `busy` stays "PlayAgain", so every `t171Mark` answers "busy" until a new start.
Impact: Studio only, test session only. A later manual queue test in the same play session silently fails to queue the player, which reads as a game bug.
Fix: luau-scripter (Tests) - end a stale run on its own, well after its close; add one UPPER_SNAKE constant beside PLAY_AGAIN_END_AFTER and one delay after the existing End delay.
Current code:
```lua
		task.delay(PLAY_AGAIN_END_AFTER, function()
			if match.State == PLAYING then
				local winners = match:GetTeam(bot)
				match:End(if winners then winners.Members else { bot })
			end
		end)
```
Replacement code (complete block, paste as-is; and add `local PLAY_AGAIN_ABANDON_SECONDS = 120 -- a run whose check never came ends this long after its close` after line 129):
```lua
		task.delay(PLAY_AGAIN_END_AFTER, function()
			if match.State == PLAYING then
				local winners = match:GetTeam(bot)
				match:End(if winners then winners.Members else { bot })
			end
		end)
		-- A walk that never reaches its check must not leave the logger un-queueing the player for the session.
		task.delay(PLAY_AGAIN_END_AFTER + Config.EndScreenTime + PLAY_AGAIN_ABANDON_SECONDS, function()
			local current = playAgainRun
			if current and current.Connection == connection then
				playAgainRun = nil
				pcall(endPlayAgainRun, current)
				if busy == PLAY_AGAIN then
					busy = nil
				end
			end
		end)
```

KID SAFETY:
- Paid grants: no purchases in this change. Team upgrades cost in-match Diamonds and TNT in-match Gold, debited and granted on the server in ShopService.purchase (ShopService.luau:150-220) and BedWars GrantPurchase/grantTeamUpgrade (BedWars.luau:683-710, 752-778); no Prompt*Purchase or PurchaseFinished in ROOT\new.
- ProcessReceipt count: 1 place-wide, unchanged (Services/ReceiptService.luau); none in ROOT\new.
- PolicyService: not applicable, no paid random item and no paid trading added (PolicyGate untouched).
- Free text between players: none; no TextBox in ROOT\new. The only new UI is Rewards' PlayAgainButton, a TextButton with Config.Loop.PlayAgain.Label.
- Client-supplied amount/reward/position/outcome: none. No new remote and no new argument; the client's one new act is today's Queue_Request("Join", modeId), which QueueService validates (QueueService.luau:234-252, 145-155). TNT damage, falloff, blocks broken, knockback, upgrade effects, tier times and intervals are all server-decided.

VERIFIED CORRECT:
- Security: ShopService.purchase keeps its order (gap, state, catalog nil, ShopCatalog lookup, then ExtraCatalog, range, CanBuy before the debit, funds, debit, grant) - a refused team upgrade costs nothing (ShopService.luau:150-220). BedWars.CanBuy refuses bots any TeamUpgrade entry and the "tnt" id first (BedWars.luau:714-719); no ShopCatalog id is "tnt" (Config.luau:1063-1200), so with both switches off bots buy exactly as before.
- Upgrades (B1): one purchase per team per row through team.Data.Upgrades (Owned refusal, BedWars.luau:671-673); Plating II needs Plating I (674-677, message names "Team Plating I"); Plating I after II is impossible. MeleeDamage (442-462): base is CombatService's exact default (`if item and item.Damage then item.Damage else Config.FistDamage`, BedWars 449 = CombatService 319); Keen added only when `item.Kind == "Sword"` and the attacker's team owns it; Plating is `damage *= 1 - max(owned Plating)`, never an Armor write; crit and armour apply after, in CombatService (331, 149-153). Worked: Wooden Sword + Keen on Iron armour = 25 x 0.6 = 15; bot on a Plating I team in Chain = 20 x 0.92 x 0.75 = 13.8. Off or broken it returns the default, so Bed Wars hits are Wave 1's numbers.
- Forge: grantTeamUpgrade sets `gen.Interval = GENERATORS[res].Interval / 1.5` only on gens with `Team == team.Name` and Resource in {Iron, Gold} (BedWars.luau:691-697): Iron 1 -> 0.667, Gold 6 -> 4. Build passes team.Name for Iron and Gold only (304-305); Training's 4-argument `BedWars.AddGenerator(match, row.X, row.Z, row.Resource)` (Training.luau:152) gives Team nil, so Forge never touches it.
- Tiers (B2): `tickTiers` (534-553) fires at most one step per tick, in order, each once (TiersDone written first), sets every Diamond and Emerald interval (diagonals and middle), one Title to everyone, one "GeneratorTier". Tick runs only while Playing (MatchService.luau:962-972), before the sudden-death check, and MatchEvents listeners are pcall'd (MatchEvents.luau:49-53), so a listener error can never stop sudden death. Generator timers: an interval cut below the running Timer pays out on the next tick and never shows a negative countdown (tickGenerators checks Timer before the label). Labels test the base interval (264), so Diamond at 15 s and Emerald at 30 s keep their countdowns; off, base = live, the text is today's, and Training's labels are unchanged.
- "Next:" line: Scoreboard (782-804) shows "Next: Tier II in", then "Tier III", then "Sudden Death" at SUDDEN_DEATH_AT, in the second line's slot; "Game Ends in" after sudden death; FormatTime clamps at 0; off or broken it is today's line.
- Play again (C8): the button shows only on a real Victory/Defeated moment (ShowEnd 1385-1422, ShowEliminated 1426-1448; respawn titles return false first), only while the predicate holds, Mode is set and the mode is in the last Lobby_Snapshot's Modes (Training never is). The flag clears before anything else; the Join fires once, only with Mode nil, lobbyQueue nil and the predicate on (1224-1242), from onModeChanged's hub branch (1686) or at once when clicked in the hub. LeaveMatch clears playerMatch before the Mode attribute (MatchService.luau:824-826), so the Join can never meet "in a match" on the server; QueueService broadcasts every QueueRefreshInterval to every player including those in matches (QueueService.luau:84-87, 267-271), so lobbyQueue is nil on return. Two clicks (elimination, then GAME OVER) set one flag and send one Join. The mode id is the Mode attribute at the moment's show, which is the queue mode's Id.
- TNT (B3): Prime (258-294) primes only a `TNT` record in an explosivesOn mode while Playing, never yields, and the flash stops at the fuse, on an unprimed or replaced record. fuseEnd (239-256) blasts only for the same record (`VoxelService.Get(record.Key) == record`), Playing, predicate on and not broken; otherwise the record, if still there, is inert again with its Material and Color back. handleBreak refuses "primed" right after "noblock" (VoxelService.luau:506-508). Blocks: integer offsets within R, Placed, same ArenaId, not Bed/Chest/Unbreakable, not another primed TNT, `Power*(1-d/R) > Resistance or 0`, and not shielded by a math.huge block sampled every 0.25 block with both end cells skipped (87-135). Worked on the C171 layout: Wool at 1 and 1.41 blocks break (2.67, 2.11 > 0); End Stone at 2 stays (1.33 < 3); Glass stays (huge); Wool behind Glass is shielded (sample 0.75 rounds to the Glass cell); beds, map Grass and chests never break. Each break reads the position, removes, fires BlockChanged Break with actor = placer if present (AudioEvents handles a nil actor, AudioEvents.luau:130); OnBlockBroken is never called. Characters: decided before any damage, 3D falloff `60*(1-d/9)`, placer `x SelfScale` with attacker nil (no self credit, lastHits untouched, CombatService.luau:155), others only through CombatService.CanDamage (teammates neither hurt nor thrown), armour applies via `ignoreArmor = false`, credit through lastHits/GetKiller; knockback `dir*45 + (0,30,0)` through CombatService.Knockback only when `not match.Mode.NoKnockback` (215-224).
- Memory and lifecycle: no per-player table is added anywhere. Per-match state lives on the match (team.Data.Upgrades, match.Data.TiersDone, gen.Team) and goes with it. ExplosionService holds one closure set per primed block for at most Fuse + one FlashEvery, and connects nothing. Rewards connects Lobby_Snapshot once and one Activated per moment button (kept per moment, never stacked). VoxelService's hook is one module-level slot. LoopHarness releases every capture in withCapture, restores its Title wrap with `match.Title = nil` even on error, closes every session, switches every control off in restoreAll, and restores the player's Armor and currencies (except the abandoned-walk case, issue #2).
- Cross-system: every contract name matches its definer and users: VoxelService.SetPlaceHook/PlaceHook (605, 67), ExplosionService.Init/Prime/_Break, CombatService.CanDamage/Knockback/KnockbackOptions (217, 235, 72), Mode.ExtraCatalog, addGenerator's 5th parameter, MatchEvents GeneratorTier/TeamUpgrade/Explosion payloads, Rewards._PlayAgainFired and its BindableFunction, LoopHarness.Init({Evidence, Mark}), MetaHarness clientEvidence (decoded JSON table, MetaHarness.luau:2957-2967). explosivesOn is byte-identical in BedWars (91-97), ExplosionService (65-71) and LoopHarness (267-273). Main inits ExplosionService after VoxelService.Init and CombatService.Init (Main 114-115, 208-219). Remotes Queue_Request, Lobby_Snapshot, Combat_Knockback exist in Net NAMES; Net's code is unchanged. Damage's real signature (victim, amount, attacker, ignoreArmor, source, itemId, crit) is what ExplosionService calls. Every Config row the code reads exists in ROOT\new Config.luau (crosscheck 75 reads, 0 missing). Training gets no Upgrades row and no TNT (its catalogues and kiosks never call ExtraCatalog; explosivesOn("Training") is false).
- C171 marks: each runs its control first and counts only when the control failed. Upgrades measures the 20 -> 16 Diamonds, the Owned refusal, the bot refusal, Wave 1's numbers with no upgrades, (20+5)(1-a) with Keen, Forge 1 -> 0.667 and 6 -> 4 on the buyer's team only, NeedsFirst, Plating I's 0.92, and three TeamUpgrade events; expected numbers come from Config and Items. Tiers measures one event, one title to everyone and one interval change per Diamond/Emerald gen per step within 0.5 s, unchanged Iron/Gold, TiersDone, and countdowns at most the new interval. Tnt measures purchase and bot refusal, prime on map Grass through VoxelService.Request, "primed" during the fuse, one blast at 2.8-4.0 s with broken 3 and hit 2, every block outcome, the near bot's exact falloff after armour at the decided root position, credit, throw and 3+ studs, the far bot and teammate untouched, and the 10 HP bot's death credited with cause "damage". PlayAgain measures one server-logged Join "BedWars" with inMatch false plus the client's press and empty flag (issue #1 aside).
- Conventions: `--!strict` line 1, LF only, final LF and no BOM on all 12 files (my check); StyLua --check exit 0 and Selene 0/0/0 on ROOT\new (my run); task.* only; Instance.new then Parent last (BindableFunction, Rewards 1966-1971); tunables are Config or Theme rows; harness bands are UPPER_SNAKE constants.
- Not confirmed (static read only; for roblox-playtester / computer-player):
  - SelfScale and the no-self-credit path: no C171 mark puts the placer in his own radius (PLACER_STAND is 5 blocks out). Walk: stand one block from your own TNT; expect about half the falloff, a throw, and, if it kills you within 10 s of an enemy hit, that enemy credited.
  - Plating II's 16% and the highest-owned rule: Upgrades buys only Plating I. Walk: buy Plating I then II; a bot's Wooden Sword hit on unarmoured you is 16.8.
  - The "Next:" line and sudden death with Tiers on: no mark reads the scoreboard. Walk: a Bed Wars match under LoopPreview; the legacy sidebar reads "Next: Tier II in 3:59", then Tier III, then Sudden Death, and beds still break at 12:00 (the live HUD's timer counts to the next event without its name, contract 11.1 #1).
  - "Never while queued": unexercised (issue #1); no walk can be queued at the moment of return, so it rests on the code read (Rewards 1230, lobbyQueue from every 1 s snapshot).
  - The near bot's "moves 3 studs" depends on whichever KnockbackHold Wave 1's fix round 4 ships (contract 6.1); rerun Tnt after it lands.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (two independent LOW fixes for the tests owner's next touch of LoopHarness)

VERDICT: PASS
