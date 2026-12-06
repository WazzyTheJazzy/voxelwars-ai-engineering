=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), review round 0, lens: security, server authority and kid safety
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), not contacted: offline task by instruction
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-security-r0.md
Architecture: r3w2\design.md, the plan's "Wave 2" and "Wave 3" sections (published-i-am-testing-rippling-moon.md), r3w1\contract.md, r3w2\contract.md
Task: Review the Waves 2+3 prep (ROOT\new, the 12 diffs, the contract, the prep report) through the security lens only.
Scope: HIGH per the task, security lens only. 2 files read in full (ExplosionService 320 lines, ShopService 271 lines); all 47 hunks of W23.diff (12 files) read with the whole functions around them (BedWars 27-235, 395-460, 650-855; VoxelService 40-250, 380-637; CombatService 85-330, 520-581; Rewards' Play again block, ShowEnd, ShowEliminated, onModeChanged, Init; Config 1-15, 1530-1560; Main 20-30, 185-225; LoopHarness 1-221, 1725-2018); 17 integration points checked (QueueService Queue_Request handler and Join, MetaUI's mode-card Join, MatchService Start/Title/GetTeam/IsAlive, Training's catalogue, kiosks, CanBuy, GrantPurchase and MeleeDamage, Participant helpers, MatchEvents.Fire, the AudioEvents/AnimationCues/CosFx Damage listeners, Blocks' TNT and EndStone rows, the ShopCatalog ids, ReceiptService, Main's Studio harness gate). Out of scope: correctness of the marks, physics tuning and publish safety of the apply calls (the other two lenses).
Completeness: GAP: LoopHarness lines 222-1724 not read line by line because it is Studio-only test code. I scanned those lines for remote hooks, Config writes, DataStore/Marketplace/Teleport calls, attribute writes and Studio guards. It cannot load on a live server: Main.server 255-256 requires the harnesses only under Config.IsStudio, and LoopHarness.Init asserts Config.IsStudio at 1990-1993. The unchanged regions of the replaced files are BASE and were not reread.
Play session: none (Studio not touched, by instruction)

FOREMAN FINDINGS: 2 received (1 blocking), both in the integrator's deliberate control copies. The 15 applied states (S0-S12, FL, FA) each print MIRROR GATE PASSED with 0 findings (ROOT\gate\<state>-output.txt).
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (gate copy CTL-F1) — FALSE POSITIVE: a control the integrator mis-formatted on purpose to prove the StyLua gate fires. ROOT\new ExplosionService.luau is StyLua-clean (I re-ran `stylua --check` with games/voxelwars/stylua.toml: exit 0), and states S3-FA carry it with 0 findings. No GATE-CLEAN is needed: the finding is non-blocking and absent from every applied state.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (gate copy CTL-L1) — FALSE POSITIVE: a control injection (`undefinedControlGlobal`). It is absent from ROOT\new, where line 320 is `return ExplosionService`; I re-ran Selene with games/voxelwars/selene.toml on ROOT\new: 0 errors, 0 warnings. It blocks only that control copy and no applied state, so no GATE-CLEAN issue: S3-FA pass mirror-gate.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: tierAt reads Studio's Data.TierAt without its own Config.IsStudio guard
Location: ServerScriptService.Server.Modes.BedWars:139-145   (r3w2\new: ServerScriptService/Server/Modes/BedWars.luau:139)
Expected: the lens asks every Studio hook (_Break, _PlayAgainFired, Data.TierAt) to be confined by Config.IsStudio.   Actual: the guard exists at the only writer: MatchService.Start merges opts.Data only `if Config.IsStudio and o.Data` (mirror MatchService.luau:742), and nothing else in the base or ROOT\new writes TierAt. tierAt itself trusts whatever match.Data.TierAt holds.
Impact: none today; no live path can set it. It is hardening: a future server change that writes match.Data wholesale could move live tier times.
Fix: luau-scripter (BedWars owner): read the override only in Studio. Optional: apply it with the next BedWars touch. Any change re-runs the integrate step and needs re-review of that file.
Current code:
```lua
local function tierAt(match: any, index: number): number
	local override = match.Data.TierAt
	if type(override) == "table" and type(override[index]) == "number" then
		return override[index]
	end
	return Config.Loop.Tiers.Steps[index].At
end
```
Replacement code (complete function or block, paste as-is):
```lua
local function tierAt(match: any, index: number): number
	-- Studio only, as MatchService.Start's opts.Data: a live server always reads the rows.
	local override = if Config.IsStudio then match.Data.TierAt else nil
	if type(override) == "table" and type(override[index]) == "number" then
		return override[index]
	end
	return Config.Loop.Tiers.Steps[index].At
end
```
(StyLua --check on this block, from stdin with the voxelwars config: exit 0.)

#2 [LOW]: The pre-existing block name "End Stone" is a borrowed name (it predates this wave)
Location: ReplicatedStorage.Shared.Blocks:59-60   (mirror: ReplicatedStorage/Shared/Blocks.luau:60, `Name = "End Stone",`)
Expected: mechanics only, with no borrowed names in player text.   Actual: the block's display name is the other game's own. It reaches players as the Bed Wars shop row `endstone` (Config ShopCatalog, the name comes from Items through Blocks). It dates from the first VoxelWars build (commit 4517e9a7). This wave adds no text with it: it uses only the id `EndStone`, as a Resistance key (Config.Explosives.Resistance) and in the LoopHarness Tnt fixture.
Impact: none on safety or server authority. It is an originality or IP-hygiene item on text that is already live.
Fix: Game Master: file in next_planned for a wave that owns Shared/Blocks.luau (unowned in this one). That wave renames only the display Name and keeps the id `EndStone`, so no Config, shop or Resistance row moves.
Current code:
```lua
def("EndStone", {
	Name = "End Stone",
```
Replacement code (complete function or block, paste as-is):
```lua
def("EndStone", {
	Name = "Pale Stone",
```

KID SAFETY:
- Paid grants: no Robux flow changed. The only paid grant site is unchanged: MarketplaceService.ProcessReceipt in ServerScriptService.Server.Services.ReceiptService (base W1F line 82). Team upgrades cost in-match Diamond and TNT costs in-match Gold. The server debits both in ShopService.purchase (r3w2\new 194-208).
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:82 (base W1F); 0 in ROOT\new.
- PolicyService: not applicable. No paid random item or paid trading is added, and the existing PolicyGate is untouched.
- Free text between players: none. ROOT\new has no TextBox, and the base's scripts create none (the only mentions are Stance's focus checks). The new team title carries only Participant.DisplayName (Roblox-filtered) and Config rows (BedWars 699-705).
- Client-supplied amount/reward/position/outcome: none.
  - Shop_Purchase still takes one entryId string, looked up in server tables (ShopService 166-182).
  - Block_Action still takes an existing block key and a normal (VoxelService 616-631, unchanged). The TNT's cell is the server's `clicked.Cell + Grid.SnapNormal(normal)` (VoxelService 448).
  - Queue_Request takes a mode id that QueueService validates (QueueService 234-247 and 145-149, unchanged).
  - The blast's breaks, damage, knockback and kill credit are all computed on the server (ExplosionService 110-235).

VERIFIED CORRECT:
- Security:
  - **No new remote.** W02-Net is comments only: Net's code without comments is identical (1922 = 1922) and its NAMES list is unchanged. No production file gains an OnServerEvent or OnServerInvoke.
    - The one new connection is LoopHarness's Studio-only Queue_Request logger (1828-1846). It records only `from == p`, is bounded by LOG_LIMIT, and is disconnected in endPlayAgainRun (1737-1741) on the check, the next start and the error path.
  - **Queue_Request is unchanged and still validated.**
    - QueueService stamps QueueActionGap before it reads the action (234-240), then checks type and ModeIdMaxLength (241). Join (145-149) needs a known mode and no current match.
    - Play again sends the hub card's exact shape, `FireServer("Join", mode)` (Rewards firePlayAgain 1224-1243; MetaUI 2263).
    - It sends at most once per click: the flag is cleared before the fire, a click on a hidden button returns early (1246-1257), and in a match, already queued or switched off, nothing is sent. Spam is impossible past the server's gap in any case.
  - **Shop purchases.**
    - Order: rate gap, Playing and alive, server lookup (ShopCatalog first, then ExtraCatalog), nearKiosk, CanBuy, funds in `entry.Currency`, debit, grant. The currency comes from the server row: Diamond for upgrades (Config.Loop.Upgrades.Currency), Gold for TNT (Config.Explosives.Shop.Currency).
    - The ids keen, plating1, plating2, forge and tnt collide with none of the 18 ShopCatalog ids.
    - No duplicates: nothing yields between CanBuy and GrantPurchase. Two teammates' buys therefore run one after the other, and the second gets the Owned line (BedWars 670-673).
    - No buying for another team: the team is always `match:GetTeam(buyer)` (BedWars 664, 684).
    - Plating II requires Plating I (674-677). CanBuy runs before the debit, so a refusal costs nothing.
  - **Bots.** BedWars CanBuy refuses first any bot entry with a TeamUpgrade or Id "tnt" (714-719). Bot brains buy only `wool`.
  - **Training and the other modes cannot reach ExtraCatalog.**
    - Training's Mode is a plain table with no ExtraCatalog and no metatable (Training 53-81). Its kiosks pass BedWars.ShopCatalog and upgradeRows explicitly (165-176). It hands BedWars only entries without TeamUpgrade.
    - BedWars' team branch also requires `match.Mode.Id == "BedWars"` (720, 753).
    - No module other than Training requires Modes/BedWars.
    - explosivesOn is false outside Bed Wars: Config 1051 is the only Explosives row, and Training's ModeId "Training" is not a Modes key.
  - **TNT.**
    - Placement keeps every existing check (VoxelService 438-470: building, item, arena, empty, reach, line of sight, bounds, CanPlace's spawn columns, occupancy, Take). The hook runs after them, in a pcall (484-492). The 14/s rate stays in Request.
    - Prime acts only when explosivesOn, not broken, the block is TNT and the match is Playing (ExplosionService 258-268). A primed TNT refuses Break (VoxelService 506-508).
    - The fuse's end re-checks the same record, Playing, explosivesOn and broken (246-254). An abandoned fuse restores an inert, breakable block.
    - A block breaks only when it is Placed, in the same ArenaId, not a Bed, Chest, Unbreakable or primed block, the power at that distance beats its resistance, and no immune block shields it (110-135).
    - In Bed Wars only player placements set `Placed = true` (VoxelService 463 and Training 108 are the only writers). So the map, the islands and the bed stay safe, and OnBlockBroken is never called.
    - Characters: only living ones within the radius. The placer takes SelfScale with a nil attacker. Anyone else is hit only through CombatService.CanDamage (same Playing match, then canDamage: never himself, the mode's hook, else not the same team; CombatService 104-114 and 217-230). Teammates are neither hurt nor thrown.
    - The NoKnockback guard is at ExplosionService 215, and the non-finite velocity guard at CombatService 236-239. A placer who left hurts nobody, because CanDamage needs his match.
  - **Studio hooks.**
    - BedWars._Break asserts Config.IsStudio (850), and so do ExplosionService._Break (316) and Rewards._PlayAgainFired (1832). The `_PlayAgainFired` BindableFunction is created only when Config.IsStudio, at run time (1965), so it is never saved into the place.
    - LoopHarness.Init asserts too (1990-1993), and its controls are `_Break` overrides, never Config writes (my scan found no `Config.x =` in LoopHarness).
    - Data.TierAt is merged only under Config.IsStudio (MatchService 742); issue #1 is the hardening.
    - The two previews are read only when IS_STUDIO (Config 1550-1558), so a publish made with an attribute set still ships the rows as written.
  - **Names and text.** Keen Blades, Team Plating I and II, Forge Boost, their Blurbs, the Copy lines, the tier titles, "Next: %s in " and "Play again" are our own words in Config rows. Nothing names a Minecraft mob, texture, sound or music. TNT's block row, art and icon predate this wave.
- Data:
  - No saved data is touched. Team upgrades live in `team.Data.Upgrades`, tiers in `match.Data`, the Play again flag in a client local, the priming in `record.Data.Primed`.
  - schema-guard reads v4 b9bec3aff5c16421 with 0 findings in all 17 gate states, and no file in ROOT\new makes a DataStore call.
- Memory and lifecycle:
  - Each primed TNT has one flash chain and one fuse closure. The chain ends at the fuse, or as soon as the record changes or is unprimed.
  - Rewards' button cache is keyed by the two moment frames, and its press log is Studio-only.
  - VoxelService's hook is a single slot. ExplosionService.Init is idempotent.
- Cross-system:
  - The contract names exist where the contract puts them (CanDamage, Knockback, SetPlaceHook, ExtraCatalog, both `_Break`s, `_PlayAgainFired`). `explosivesOn` is byte-identical in BedWars 91-97 and ExplosionService 65-71.
  - Damage's fourth parameter is `ignoreArmor`, so the blast's `false` applies armour as contract 3.5 says.
  - MatchEvents.Fire runs every listener in a pcall. AudioEvents ignores non-melee Damage.
- Conventions:
  - All 12 files have `--!strict` on line 1, LF only (0 CR bytes), no BOM and a final LF.
  - I re-ran StyLua --check (exit 0) and Selene (0 errors, 0 warnings) on ROOT\new with the voxelwars configs.
  - Every file is under 200,000 characters (the largest, MetaHarness, is 159,197 bytes).
- Not confirmed:
  - Runtime behaviour is for C171 (Upgrades, Tiers, PlayAgain, Tnt) and the playtester. That covers the blast's characters (damage and throw are not shielded by walls; design.md asks for no shielding), the 3 s button window and the accepted QueueActionGap race after the Lobby key.
  - Studio's live BASE was not read (offline by instruction). Contract 6.1's apply-time digest compare remains the check that Studio still equals orig\.

WAITING ON AIDEN:
- questionnaire: TNT (blocky, player-damaging explosives in Bed Wars) is new content. Before `Config.Explosives.Enabled` goes live, confirm that the current violence answer still holds. I expect no change: there is no gore, and swords and bows already ship.

FIX ORDER: n/a (#1 and #2 are independent LOW items for the next touch of their files)

VERDICT: PASS
