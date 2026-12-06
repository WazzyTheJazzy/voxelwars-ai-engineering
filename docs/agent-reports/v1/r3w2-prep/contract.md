=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used: offline task, no Studio call of any kind.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\contract.md
Architecture: r3w2\design.md, plus the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md ("Wave 2", "Wave 3")
Mode: E cross-cutting (the contract step: Config rows plus the cross-file contract, offline)
Task: Write the Config rows and the cross-file contract for Waves 2 and 3.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (ModuleScript, 2816 -> 3033 lines, 98,857 chars): five anchored insertions, and nothing inside Config.Gameplay (the build script asserts that table is byte-identical) [rewrite of the prep file; insertions by anchor]
  - The ShopEntry type gains TeamUpgrade: string? and Level: number?.
  - The Wave 2/3 types: TeamUpgradeRow, TeamUpgradeCopy, TeamUpgradesRows, TierStep, TiersRows, PlayAgainRows, LoopRows, ExplosivesRows.
  - Modes.BedWars.Explosives = true.
  - Config.Loop and Config.Explosives, both master switches false and every sub-switch true, design.md's values unchanged.
  - Studio-only previews LoopPreview and ExplosivesPreview, right after Wave 1's preview block.
- ReplicatedStorage.Shared.Net (ModuleScript, 153 -> 161 lines): comments only. The header documents Combat_Knockback (velocity, hold: true?) and Combat_Hit's fifth argument crit: true, read from r3w1\new CombatService and AudioEvents. The code after the header is byte-identical (checked) [surgical]

REMOTES:
- None new, and no argument changes.
- Queue_Request (RemoteEvent, client->server, payload: ("Join", modeId: string)), existing and unchanged. The new caller is fired by StarterPlayer.StarterPlayerScripts.Controllers.Rewards (Play again, Wave 2) and handled by ServerScriptService.Server.Services.QueueService (QueueActionGap, type, ModeIdMaxLength, known mode, not in a match).

INTERFACE CONTRACT:
- Full text: r3w2\contract.md (single source of truth).
- **Predicates** (contract section 1):
  - Upgrades: Config.Loop.Enabled and Config.Loop.Upgrades.Enabled
  - Tiers: Config.Loop.Enabled and Config.Loop.Tiers.Enabled
  - PlayAgain: Config.Loop.Enabled and Config.Loop.PlayAgain.Enabled
  - Explosives: explosivesOn(match.Mode.Id), which is Config.Explosives.Enabled and the Modes row's Explosives == true (Bed Wars only)
- **Attributes:**
  - ReplicatedStorage.LoopPreview and ReplicatedStorage.ExplosivesPreview (boolean, Studio only): set by the Game Master, read by Config at load.
  - ServerStorage.VoxelTest.LoopMarks (number 0..4): set by LoopHarness, read by the Game Master and check C171.
  - Player.Mode (existing): set by MatchService, read by Rewards.
- **Config keys:** Balance-equivalent rows in ReplicatedStorage.Shared.Config: Loop.*, Explosives.*, Modes.BedWars.Explosives (contract sections 2.2 to 2.4).
- **Authority:** the server owns every purchase, team upgrade, damage, interval, tier time, fuse, block break, blast and throw. The client only fires the existing Queue_Request("Join", modeId) once after a click.

INSTANCES CREATED:
- None (offline)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes; schema-guard baseline should come back UNCHANGED)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every file written in full to ROOT\new. Line counts: Config 3033, Net 161. --!strict on line 1, a final return, LF only, no BOM, a final LF, ASCII only, under 200,000 characters (checked with Python).
- [x] ROOT\orig copies are byte-exact to BASE: Config from r3w1\new, Net from the mirror (cmp).
- [x] StyLua --check with games/voxelwars/stylua.toml: exit 0 on both files.
- [x] Selene with games/voxelwars/selene.toml (std roblox): 0 errors, 0 warnings, 0 parse errors.
- [x] Config.Gameplay byte-identical to BASE (asserted in the build script). Each insertion anchor occurs exactly once.
- [x] The switch lines are unique:
  - "Enabled = false, -- Wave 2's master switch: ..." (1)
  - "Enabled = false, -- Wave 3's master switch: ..." (1)
  - Wave 1's "Enabled = false, -- the master switch: the wave's last write" still occurs exactly once.
- [x] No existing value changed. No magic numbers. No loadstring, no permission flag, no product id.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not applicable: offline task, Studio forbidden.
- [ ] get_console_output clean
  Not applicable: offline task, Studio forbidden.
- [x] The repo was not edited (git status clean) and r3w1 was not touched.

ISSUES:
#1 [MEDIUM]: The live HUD shows the "Next:" line's timer without the event's name
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchHud renderScoreboard (mirror lines 376-423)
Expected: players see "Next: Tier II in m:ss".   Actual: InfoPanel takes the first m:ss line as ModeTimer ("Bed Wars · 3:42") and drops its words. Wave 1's Sky Wars "Refill in" line has the same limit.
Impact: on the live HUD the timer counts to the next event (Tier II, Tier III, then Sudden Death), unnamed until the tier's title fires. The legacy sidebar shows the full line.
Fix: Game Master / client (MatchHud is unowned this wave). Decide whether a MatchHud follow-up shows the Next label; the contract replaces the "Sudden Death in" line in place, per design.md.

#2 [LOW]: The task text's MeleeDamage signature does not exist in BASE
Location: r3w1\new CombatService.luau lines 260-270
Expected: Mode.MeleeDamage(attacker, victim, item, base).   Actual: the existing hook is mode.MeleeDamage(match, attacker, victim, itemId?) -> number?, and it replaces the default.
Impact: none. The contract uses the real hook, so CombatService needs no change for it. BedWars computes the default itself with the identical expression, so off is Wave 1's numbers.
Fix: none needed; recorded in contract section 3.2.4 and decision 4.

#3 [LOW]: Wave 1 left no guarded ExplosionService block in Main.server
Location: r3w1\new ServerScriptService\Server\Main.server.luau (Gravity and FallService blocks only)
Expected: a placeholder (design.md "Wave 1 left a guarded block for it; check").   Actual: none.
Impact: none. The contract gives the exact block (section 3.7), owned by the explosives builder.
Fix: luau-scripter (explosives) adds the block as written.

#4 [LOW]: The Config hunks must be applied by anchor in Studio
Location: ROOT\new\ReplicatedStorage\Shared\Config.luau
Expected: BASE in Studio has Gameplay.Enabled = true and maybe retuned Knockback rows.   Actual: the file BASE (r3w1\new) has Enabled = false, and so does new, since Gameplay is untouched.
Impact: a whole-file write of new would undo Wave 1's switch and tuning.
Fix: the integrator applies the five insertions of contract section 2.6 onto Studio's Config by their anchors, never a copy of new.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 3194 lines (Config 3033, Net 161), plus contract.md (879 lines)
READY FOR REVIEW
