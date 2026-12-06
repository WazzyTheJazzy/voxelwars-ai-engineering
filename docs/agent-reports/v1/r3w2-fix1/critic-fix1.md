=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 1 (offline, the Game Master's Workflow B2), completeness critic
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); not called, not even to read, by instruction (the Game Master is test-playing Wave 1 there)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\critic-fix1.md
Architecture: r3w2\design.md, r3w2\contract.md (1136 lines), r3w2\prep-report.md (integrate after fix round 1), the plan published-i-am-testing-rippling-moon.md ("Requirements", "Wave 2", "Wave 3", "Containment", "Verification")
Task: Completeness critic for Waves 2 and 3 after fix round 1: B1, B2 (tiers and the labelled next-event line), C8, B3 (TNT, End Stone point-blank only), C171 (four marks, controls asserting design.md's control column), the renames, WAITING ON AIDEN, and the Waves 2+3 test-play checklist by real input
Scope: MEDIUM - read in full: critic.md, the four fix1 reports, integrate-fix1-r0.md, review-fix1-correctness/security/publish-r0.md, design.md, the plan's requirement, Wave 2/3 and Verification sections, testplay-checklist-w23.md; prep-report.md STATUS, FILES, prefixes and APPLY PLAN (lines 1-230); read in ROOT\new: MatchHud 340-460 (nextEventOf, renderScoreboard, the ModeTimer write) and its requires, BedWars 80-170, 520-575 and 775-812 (switches, tierAt, nextEvent, tickTiers, Tick, Scoreboard), Config 1060-1100, 1180-1200 and 1290-1425 (Bed Wars shop rows, Loop and Explosives), ShopService 19-60 and 150-222 (requires, catalogPayload, purchase), ExplosionService 85-135, LoopHarness 20-70, 100-250, 1040-1090, 1366-1385, 1490-1760, 1858-1880 and 2195-2240, Blocks 40-62 and 176-184, Items 40-52 and 128-146; diff orig/new of Blocks, Items, MetaConfig. 16 integration points checked (listed under VERIFIED CORRECT). Out of scope: exploit depth, prefix publish safety and the apply chain (the three fix-1 lenses passed them), visual layout (ui-designer).
Completeness: GAP by design: LoopHarness (2334 lines), BedWars (855), Config (3033) and MetaConfig (3716) were read by the functions and rows in scope, not end to end; their unchanged parts are proven equal to the reviewed round by the fix-1 lenses' diffs. Every line this round changed in MatchHud, BedWars, Config, Blocks, Items and MetaConfig was read.
Play session: none; no Studio call of any kind

FOREMAN FINDINGS: none received on the prompt (no "Foreman findings:" line); judged from ROOT\gate\<state>-output.txt so none is dropped: S0-S16, FL and FA each print MIRROR GATE PASSED (159/160/161 scripts, my read of all 19 files); 2 findings exist only in the integrator's planted control copies:
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) - FALSE POSITIVE: planted by apply\gate.mjs to prove StyLua is live; CTL-F1 itself prints MIRROR GATE PASSED (F1 is LOW, non-blocking) and ROOT\new ExplosionService is StyLua-clean (review-fix1-publish-r0, my FA cmp of ShopService shows the FA copies are ROOT\new). No applied state carries it, so no GATE-CLEAN.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) - FALSE POSITIVE: the planted undefined global; CTL-L1 prints MIRROR GATE FAILED as designed, ROOT\new ExplosionService.luau:320 is `return ExplosionService`. It blocks only that control copy, never an applied state, so no GATE-CLEAN.

ISSUES: 10 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 9)

#1 [MEDIUM]: The rename leaves the old names in the purchase notice: "You purchased GoldenApple." and "You purchased EndStone."
Location: ServerScriptService.Server.Services.ShopService:214-218 (ROOT\new; BASE mirror :203-207), with ReplicatedStorage.Shared.Config:1088-1095 (`Id = "endstone"`, `Item = "EndStone"`) and :1189-1195 (`Id = "gapple"`, `Item = "GoldenApple"`), neither with a Name
Expected: the round's rename rule (contract 0.1 / 2.7, decision 20; the task's "no borrowed name left in player text"): a player who buys the renamed items sees only "Bastion Stone" and "Glow Apple".   Actual: purchase() builds the notice from `entry.Name or itemId or entry.Id`. Bed Wars' shop rows carry no Name, so the notice is the item id: "You purchased GoldenApple." and "You purchased EndStone.". The shop card says "Glow Apple" and "Bastion Stone" (catalogPayload:56 uses `entry.Name or (item and item.Name) or entry.Id`). MatchHud routes every in-match Hud_Notice to the feed (mirror MatchHud:701-718, routeAll true with HubHud), so the line shows on every such purchase in Bed Wars and Training (Training's catalogue is a clone of Bed Wars'). The fix-1 reports and lenses listed the readers of Name (Items:50, ShopService:53, Hotbar:141, Rewards:1462) but not this notice, which reads the id.
Impact: the most frequent player string naming these items still carries both retired names, and from S1 it contradicts the card the player just clicked ("Glow Apple" -> "You purchased GoldenApple."). Nothing unsafe; IP hygiene and consistency on live text, which is what the rename was for.
Fix: Game Master decides one of two. (a) Extend rule 0.1's one exception to this notice line (display text in our own words, switch-independent, publish-safe), then luau-scripter (bedwars owner) pastes the block below into ShopService; the contract owner adds the line to 0.1 / 2.7 and the integrator's check.mjs 2.7 rule and crosscheck learn it; W11 moves, so S11 to FA re-gate in one integrate run, and the security and publish lenses re-read ShopService:214-221. (b) Accept it for this wave: record it in next_planned and on the Wave 2 board, which downgrades this to LOW; checklist W3-4 then expects the id text.
With (a) the notice changes for every item row without its own Name, all of them to the card's own words: StoneSword -> "Stone Sword", WoodPickaxe -> "Wooden Pickaxe", DiamondPickaxe -> "Diamond Pickaxe", IronAxe -> "Iron Axe", Clay -> "Hardened Clay", Wood -> "Oak Planks", EndStone -> "Bastion Stone", GoldenApple -> "Glow Apple"; Wool, Glass, Obsidian, Shears and TNT read as today (their Name is the id), and every row with a Name (armour, the upgrades) is unchanged. No harness pins any "You purchased" text (grep of the mirror, r3w1\new and ROOT\new: 0 hits outside ShopService). `Items` is already required (ShopService:24) and the expression is catalogPayload's. On the patched file text (stdin, no file written) StyLua `--check` exits 0 and Selene reports 0 errors / 0 warnings / 0 parse errors with the voxelwars configs; both controls fired (StyLua exit 1, Selene 1 warning).
Current code (ShopService.luau:214-219):
```lua
	Participant.FireClient(
		noticeRemote,
		p,
		"You purchased " .. (entry.Name or itemId or entry.Id) .. "."
	)
	return true, "ok"
```
Replacement code (paste as-is):
```lua
	-- The name the shop's card shows (catalogPayload): the row's own Name, else its item's display Name.
	local item = if itemId then Items[itemId] else nil
	Participant.FireClient(
		noticeRemote,
		p,
		"You purchased " .. (entry.Name or (item and item.Name) or itemId or entry.Id) .. "."
	)
	return true, "ok"
```

#2 [LOW]: B3's "End Stone breaks only point-blank" is half measured: C171 Tnt proves the 2-block stay, not the point-blank break
Location: ServerStorage.VoxelTest.LoopHarness:230-235 (RESISTING_BREAKS), :34 and :36 (header), :1878 (Tnt evidence format)
Expected: decision 19 / contract 2.3: Resistance 2.5 means a placed Bastion Stone (id EndStone) breaks in the six face cells (Power 2.67) and stays everywhere else.   Actual: the fixture has one End Stone, at 2 blocks (1.33, stays); no End Stone sits at 1 block, so the half that the retune added is proven by the arithmetic only.
Impact: test coverage only (ExplosionService.breaks:131 is the strict `>` and the row reads 2.5, Config:1405).
Fix: Game Master: checklist W3-5/W3-7 below measure it by real input. Optional, luau-scripter (tests owner), batched with any other LoopHarness touch (W07 moves, S7 on): add the End Stone on top of the TNT, the TNT's only free face cell (the others are Wool, Glass, the bed half, the placer's cell and the Grass under it). Its line has no sample between the end cells, it is beside but not in the placer's head cell, and his throw goes the other way. The judge needs no change: `resistingGone` and `blast.broken == 1 + #WOOL_OFFSETS + #RESISTING_BREAKS` (now 6) pick it up. On the patched text (stdin) StyLua `--check` exits 0 and Selene 0/0/0.
Current code (LoopHarness.luau:230-235):
```lua
-- Placed blocks that resist and still go, from the TNT: Wood at 1.41 blocks (Power there 2.11) and Clay at 2.24
-- (1.02), each above its Resistance. Neither cell touches a stand, a bed half, the shopkeeper or a line to the Glass.
local RESISTING_BREAKS: { { Block: string, Offset: Vector3 } } = {
	{ Block = WOOD, Offset = Vector3.new(-1, 0, -1) },
	{ Block = CLAY, Offset = Vector3.new(-1, 0, -2) },
}
```
Replacement code:
```lua
-- Placed blocks that resist and still go, from the TNT: Wood at 1.41 blocks (Power there 2.11), Clay at 2.24 (1.02)
-- and End Stone point-blank on top of it (1 block: 2.67), each above its Resistance (the End Stone NEAR_BLOCKS away,
-- 1.33, stays). No cell is a stand, a bed half or the shopkeeper's, or lies on a line to the Glass.
local RESISTING_BREAKS: { { Block: string, Offset: Vector3 } } = {
	{ Block = WOOD, Offset = Vector3.new(-1, 0, -1) },
	{ Block = CLAY, Offset = Vector3.new(-1, 0, -2) },
	{ Block = END_STONE, Offset = Vector3.new(0, 1, 0) },
}
```
And in the Tnt evidence format (:1878) replace `the TNT, %d Wool, the Wood and the Clay gone;` with `the TNT, %d Wool, the Wood, the Clay and the End Stone on top gone;`, and in the header (:34) `placed Glass with placed Wool behind it, and End Stone NEAR_BLOCKS away.` with `placed Glass with placed Wool behind it, End Stone on top of it and End Stone NEAR_BLOCKS away.` and (:36) `the TNT, the Wool, the Wood and the Clay are gone` with `the TNT, the Wool, the Wood, the Clay and the End Stone on top are gone`.

#3 [LOW]: "Bed Wars · Sudden Death m:ss" wraps on short phone screens from 8:00 to 12:00 (review-fix1-correctness-r0 #1, fix1-client #1: open, the Game Master's pick)
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchHud:450-454 (ROOT\new)
Expected / Actual / Fix: as review-fix1-correctness-r0.md #1 (its IsPhone replacement block, which moves W15 and needs one integrate run), or ui-designer confirms it at the test play: checklist W2-10.

#4 [LOW]: Duels' description still says "golden apples" (review-fix1-security-r0 #1, accepted and deferred)
Location: ServerScriptService.Server.Modes.Duels:27 (mirror); drawn only by the legacy hub list (Hud.luau:269)
Fix: Game Master: next_planned; the security lens's one-line replacement at Duels' next owned touch.

#5 [LOW]: The hub panels' StarterGui template text still says "Golden apple" until the first snapshot (review-fix1-publish-r0 #4)
Location: T-Interactive\games\voxelwars\ui\03-classes-upgrades.luau:19 and :51; StarterGui.HubPanels ClassCard_Medic.Perk and UpgradeCard_ApplePouch.Effect (MetaUI:844 and :889-890 overwrite them at render)
Fix: Game Master: next_planned for ui-designer at the next StarterGui touch, as that report says.

#6 [LOW]: One more Minecraft-era block name is still on the Blocks tab: Clay shows as "Hardened Clay" (judgement)
Location: ReplicatedStorage.Shared.Blocks:46 (`Name = "Hardened Clay",`; mirror and ROOT\new)
Expected: player text in our own words.   Actual: "Hardened Clay" is Minecraft's pre-1.13 name for the block and the shop label in the Bed Wars this mode follows; with End Stone and Golden Apple gone it is the last such label among the shop's six blocks. It is also ordinary English, unlike "End Stone", so this is a call, not a defect. "Oak Planks", "Oak Log", "Spruce Planks" and "Cobblestone" are plain material words and not flagged.
Fix: Game Master: keep it, or add it to a later rename (one Name line, e.g. "Fired Clay"; the id Clay stays) at Blocks' next owned touch. Not this round: it is outside contract 2.7's table.

#7 [LOW]: The run sheet and the old checklist still name round 1's chain and the old item (review-fix1-correctness-r0 #2, review-fix1-publish-r0 #3, prep-report ISSUES #3: open)
Location: ROOT\reports\tests.md:96 ("write steps 1a-9"), :98 ("only at S12"), :99 ("only at S12 or FL"); ROOT\testplay-checklist-w23.md:3 (W01-W12, S12 161/2784292820, K12), :17 ("at S12"), :20 ("the row after Golden Apple")
Fix: luau-scripter (tests owner) - tests.md: review-fix1-correctness-r0.md #2's replacement text. Game Master - replace the checklist file's items with this report's TEST-PLAY CHECKLIST (documents only, no digest moves; I did not write the file).

#8 [LOW]: ROLLBACK's retune bullets still name Config rows only, though MetaConfig is pinned since W03 (review-fix1-publish-r0 #2: open)
Location: ROOT\apply\prep-tail.md:34 and :35 (prep-report.md ROLLBACK)
Fix: integrator - review-fix1-publish-r0.md #2's two replacement sentences, then `node report.mjs` (document only).

#9 [LOW]: The Wave 2 board and the wave's records must carry the renames and the End Stone retune (review-fix1-publish-r0 #1, now half moot)
Location: the Wave 2 release board's "What changes"; state.json next_planned R3-W3 ("End Stone resists")
Expected / Actual: repo b19dcda1 records Wave 1 live as v771 from the S19 build, which is this chain's S0 159 / 3731457446, so K00 after Aiden's Wave 1 publish holds now. What remains: from S1 every publish shows "Bastion Stone" and "Glow Apple", and R3-W3's text still says "End Stone resists".
Fix: Game Master: the Wave 2 board's "What changes" names the renames ("End Stone" is now "Bastion Stone", "Golden Apple" is now "Glow Apple"; ids, prices and items unchanged; and #1's outcome); R3-W3's item reads "Bastion Stone (id EndStone) breaks only point-blank". Never publish between W02 and W03 (prep-report S2 row).

#10 [LOW]: C8's VICTORY moment has no mark or test-play step (critic #5, carried)
Location: Rewards.ShowEnd (ROOT\new); C171 PlayAgain walks GAME OVER only; checklist W2-13 to W2-15 walk ELIMINATED
Fix: Game Master: optional checklist step W2-17 below; no code change.

KID SAFETY:
- Paid grants: no purchases in this round's files; team upgrades (in-match Diamond) and TNT (in-match Gold) are debited only in ShopService.purchase on the server (ROOT\new :150-220); no MarketplaceService, prompt or PurchaseFinished in ROOT\new; #1's fix touches only the notice text after the grant
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService (mirror), untouched; 0 in ROOT\new
- PolicyService: not applicable, no paid random item and no paid trading
- Free text between players: none; no TextBox in ROOT\new; MatchHud's label adds only server-built Config words; the renamed strings are fixed text
- Client-supplied amount/reward/position/outcome: none; the one client fire this prep adds is today's `Queue_Request("Join", mode)` (Rewards), validated and gap-limited by QueueService; MatchHud is display only

VERIFIED CORRECT:
- B1 (team upgrades): unchanged since critic.md's verification (BedWars changed only in tierAt this round, ShopService not at all); the four rows, prices, Currency Diamond and Category "Upgrades" are in Config:1299-1347; C171 Upgrades now also judges Plating II (sword x 0.84 x (1 - Chain) = 12.6, highest owned), six Diamonds left, four TeamUpgrade events, and one team-only title per purchase with Copy.Bought, DisplayName, row.Name and row.Blurb (LoopHarness:1042-1090, the fix-1 lenses' reads of :781-985)
- B2 (tiers and the labelled line): Steps At 240 and 480 with Diamond 22/15 and Emerald 45/30, Name "Tier II" / "Tier III", Line "Next: %s in ", SuddenDeathName "Sudden Death" (Config:1349-1372); tickTiers runs at most one step a tick under tiersOn() and titles everyone (BedWars:535-568); tierAt reads Data.TierAt only under Config.IsStudio (:139-146); Scoreboard's second line is `string.format(Line, name) .. Kit.Colored(FormatTime(at - elapsed))` under tiersOn() and not SuddenDeath, else today's "Sudden Death in" / "Game Ends in" (:783-806); FormatTime clamps at 0 (mirror MatchService:1010-1013). MatchHud strips tags first (strip, mirror :127-129), keeps the first m:ss line as before, and nextEventOf (ROOT\new :379-397) returns nil unless Loop and Tiers are on and the line starts with "Next: ", then strips " in ": the live HUD reads "Bed Wars · Tier II 3:59", "Bed Wars · Tier III 3:59" after 4:00, "Bed Wars · Sudden Death 3:59" after 8:00, and today's text otherwise (:450-454). C171 Tiers reads the Next names in order and its control requires none (LoopHarness:1366-1381)
- C8 (Play again): unchanged since critic.md; PlayAgain's real mark now measures "in no match, in no queue" on the server and its control requires broken, pressed false, no client fire and no logged Join (LoopHarness:2195-2240); an abandoned run ends itself (review-fix1-security-r0)
- B3 (TNT): Resistance EndStone = 2.5 (Config:1405); breaks() is Placed, same arena, not Bed / Chest / Unbreakable / primed, `Power x (1 - d/R) > Resistance`, then not shielded by a math.huge cell on the sampled line (ExplosionService:87-135): 2.67 at 1 block breaks a Bastion Stone, 2.11 / 1.69 / 1.33 at 1.41 / 1.73 / 2 keep it. C171 Tnt adds placed Wood (2.11 > 1.5) and Clay (1.02 > 1), both judged gone, and the placer at 1 block takes SelfScale with no attacker and no credit (LoopHarness:230-243, 1530-1660, 1715-1760)
- C171 controls vs design.md's control column: Upgrades `controlIsBase` = Keen "noentry", nothing owned, Wave 1's hit, all six CONTROL_BUYS "noentry", no TeamUpgrade, no Bought title (:1058-1072); Tiers = no change, no event, TiersDone nil, no tier title, no Next name (:1374-1381); Tnt = placed "ok", never primed, Break "ok" at once, no blast, the inert block (:1870-1876); PlayAgain = broken, no press, no Join either side (:2215-2221); each counts only as `not judge(control) and controlIsBase`, and each control runs first (withControl, or the recorded PlayAgain control before the real run)
- Renames: `diff orig new` moves exactly Blocks:60 "Bastion Stone", Items:134 "Glow Apple", MetaConfig:561 and :692 "Glow Apple" Descs; orig equals the mirror for all three (cmp); ids EndStone / GoldenApple unchanged; Items copies a block's Name into its item (Items:42, :50), the shop card reads `entry.Name or item.Name` (ShopService:56), the Training give buttons `Items[id].Name` (mirror TrainingPanel:168), the hub cards the Descs (mirror MetaUI:844, :890). Residues: #1 (notice, MEDIUM), #4, #5, #6; harness and documents' "End Stone" wording is Studio-only or documents
- WAITING ON AIDEN: the TNT questionnaire ask is filed as voxelwars state.json waiting_on_aiden id 102 (2026-11-24), wording matches the prep's; no other gate is touched (no Robux price, no paid random item, no new universe; the renames are text in our own words)
- Gates: S0-S16, FL and FA MIRROR GATE PASSED; the FA copy of ShopService equals ROOT\new (cmp), so the notice in #1 is what the chain ships
- Not confirmed (static read only): every C171 mark in Studio (fix1-tests #2), the label on screen across 4:00 and 8:00, the phone wrap (#3), the renamed strings on screen, #1's notice line on screen (the path is code-read: Hud_Notice -> MatchHud feed), and the optional #2 row in a real blast. The checklist below covers each by real input.

TEST-PLAY CHECKLIST (Waves 2+3 by real input; replaces ROOT\testplay-checklist-w23.md's items for this round: the labelled HUD line, Bastion Stone, Glow Apple, this chain's states; I did not write that file):
- W2-1 Setup (Game Master): W01-W16 applied (contract steps 0a-9: the renames, Config, ..., MatchHud 8b, Main) and X1-release.luau reads S16 161/2484654496. Then K16-claim-s16.luau, then P1L-loop-preview-on.luau (ReplicatedStorage.LoopPreview true) before AgentHelpers is installed, then the helpers, then a NEW play session. The lock stays 'r3w2-apply'; never set or clear DevPlayLock. PASS: get_console_output has no error from Rewards, BedWars, ShopService or MatchHud.
- W2-2 Hub, before any match (the renames show at every state from S1, switch or no switch): open the Classes panel and the Upgrades panel. PASS: PlayerGui.HubPanels ClassCard_Medic.Perk reads '+10 max health and a Glow Apple'; UpgradeCard_ApplePouch.Effect reads 'Next: +1 Glow Apple at the start' (or 'Max level' when the pouch is maxed). Neither says 'Golden' once the panel has drawn (a template 'Golden apple' seen only before the first draw is known LOW #5).
- W2-3 Start H("start", {mode="BedWars", bots=1, brains="idle"}). PASS: player attribute Mode == "BedWars". The InfoPanel ModeTimer reads 'Bed Wars · Tier II 3:5x' and counts down from about 4:00 (with Loop off it would read 'Bed Wars · 11:5x'). The word 'Next:' never shows on the live HUD (the label consumes it).
- W2-4 Diamonds, a setup assist (report it as one): in a Server chunk, set the player's Diamond attribute to 10. PASS: the HUD shows 10 Diamond.
- W2-5 Walk to your own shopkeeper and press E. PASS: PlayerGui.ItemShop opens with a tab Tab_Upgrades of exactly 4 cells, each priced in Diamond: ItemCell_keen 'Keen Blades' 4, ItemCell_plating1 'Team Plating I' 2, ItemCell_plating2 'Team Plating II' 4, ItemCell_forge 'Forge Boost' 4. The Blocks tab's ItemCell_endstone reads 'Bastion Stone' (24 Iron) and the Utility tab's ItemCell_gapple reads 'Glow Apple' (3 Gold); no cell reads 'End Stone' or 'Golden Apple'.
- W2-6 Click PlayerGui.ItemShop...ItemCell_keen.CostButton. PASS: Diamond goes 10 -> 6. The notice reads 'You purchased Keen Blades.' Exactly one feed line reads '<your DisplayName> bought Keen Blades for the team · +5 damage on every sword for your team'.
- W2-7 Click Keen Blades again. PASS: notice 'Your team already has Keen Blades.', Diamond stays 6. Click Team Plating II. PASS: notice 'Your team needs Team Plating I first.', Diamond stays 6. Click Team Plating I. PASS: Diamond 6 -> 4, notice 'You purchased Team Plating I.'
- W2-8 Hit the idle bot once with the Wooden Sword while you stand on the ground (no crit). PASS: the bot's Health drops by (20 + 5) x (1 - its Armor attribute), which is 25 on an unarmoured bot; Wave 1 gave 20.
- W2-9 Stay in the match until 4:00 after its start. PASS: at 4:00 +-0.5 s exactly one feed line reads 'Generators upgraded · Diamond II and Emerald II'. The ModeTimer goes from 'Bed Wars · Tier II 0:0x' to 'Bed Wars · Tier III 3:5x' and counts down again. A side-island Diamond generator label then counts down from 22 s or less, and the middle Emerald from 45 s or less. No 'SUDDEN DEATH' line appears and the beds stay alive.
- W2-10 Optional, 8:00 to 12:00: at 8:00 exactly one feed line 'Generators upgraded · Diamond III and Emerald III' (Diamond label 15 s or less, Emerald 30 s or less), and the ModeTimer reads 'Bed Wars · Sudden Death 3:5x'. If the session can show a phone-sized viewport (GUI under about 368 px tall), screen_capture the InfoPanel: PASS the time stays readable; two lines spilling over the panel's top edge is known LOW #3 (record it, not a new bug). At 12:00 the 'SUDDEN DEATH' title shows and the ModeTimer reads 'Bed Wars · m:ss' (the Game Ends time) with no event word.
- W2-11 With your bed alive, walk off the island into the void. PASS: you get the 'YOU DIED!' respawn and no PlayAgainButton is visible under PlayerGui.Moments. You respawn on your island.
- W2-12 Run H("script", {bot="@1", cmd="BreakBed", team="@player", direct=true}). PASS: the feed shows your bed destroyed.
- W2-13 Walk into the void again. PASS: the 'ELIMINATED' Defeated moment shows. PlayerGui.Moments.Defeated.PlayAgainButton has Visible true, label 'Play again', and AbsoluteSize at least 44 x 44 (200 x 56 on desktop, 176 x 46 on a phone).
- W2-14 Within 3 s of the title, click PlayerGui.Moments.Defeated.PlayAgainButton with user_mouse_input. Do not press the Lobby key. PASS: the button hides at once.
- W2-15 About 3 s after the title you are back in the hub. PASS: the Mode attribute is nil. The notice 'Joined the Bed Wars queue.' shows exactly once, and the hub shows the Bed Wars queue joined. A Client chunk Players.LocalPlayer.PlayerScripts.Controllers.Rewards._PlayAgainFired:Invoke("state") returns pressed true, pending null, and fired with exactly 1 row with mode "BedWars". 5 s later fired still has 1 row.
- W2-16 Clean-up: leave the queue in the hub, then stop play (PLAY SESSION STOPPED: yes). The Game Master runs P0L if the window ends here.
- W2-17 Optional, VICTORY (critic-fix1 #10), before W2-16 or in its own preview session: H("start", {mode="BedWars", bots=1, brains="idle"}), cross to the bot's island, break its bed by real input and knock the bot into the void. PASS: the Victory moment shows PlayerGui.Moments.Victory.PlayAgainButton with Visible true and label 'Play again'. Do not click it: back in the hub no queue is joined and fired keeps its row count.
- W3-1 Setup (Game Master): P1E-explosives-preview-on.luau (ExplosivesPreview true) at S16 together with LoopPreview (after K16-claim-s16.luau), or at FL (after K17-claim-fl.luau), then a NEW play session. PASS: get_console_output has no '[Main] ExplosionService failed' line.
- W3-2 Start H("start", {mode="BedWars", bots=1, brains="idle"}). PASS: Mode == "BedWars".
- W3-3 Stand at your own Iron and Gold generators until Iron is at least 40 and Gold at least 11 (Iron about 1 a second, Gold 1 every 6 s). A setup assist (the Iron and Gold attributes in a Server chunk) is allowed if you report it.
- W3-4 Shop: on the Blocks tab buy 'wool' (4 Iron, +16 Wool), 'glass' (12 Iron, +4 Glass) and 'Bastion Stone' (24 Iron, +12 Bastion Stone); on the Utility tab buy 'Glow Apple' (3 Gold, +1), then TNT twice (the row after Glow Apple, 4 Gold each). PASS: Iron drops by 40 and Gold by 11; the hotbar gains 2 TNT, 1 Glow Apple and 12 Bastion Stone; TNT's notice reads 'You purchased TNT.' Bastion Stone's and Glow Apple's notices read 'You purchased Bastion Stone.' and 'You purchased Glow Apple.' only once critic-fix1 #1 (a) is applied; until then they read 'You purchased EndStone.' and 'You purchased GoldenApple.' (record it as #1, not as a new bug).
- W3-5 Build on map Grass, at least 4 blocks from your bed, one straight row of five cells standing on the Grass: Bastion Stone S2, Bastion Stone S1, an empty cell T, Glass G, Wool C (S1 and G touch T, S2 is 2 blocks from T, C is behind G). Then place Wool A on the Grass beside G (touching G's side, diagonal to T). Stand 4-5 blocks (12-15 studs) from T on the side away from A and place one TNT on T. PASS: the TNT block appears at T.
- W3-6 During the fuse. PASS: the TNT flashes white about 4 times a second. Holding the break input on it does not break it; the block stays.
- W3-7 After 2.8-4.0 s. PASS: the TNT, Wool A and Bastion Stone S1 (point-blank) vanish with break debris and sound. Glass G stays, and Wool C behind it stays. Bastion Stone S2, 2 blocks out, stays. The Grass under T stays, and your bed stays (team row bed alive). Your Health is unchanged, since you stood more than 9 studs away. Output has no '[Explosion]' or '[Voxel] place hook failed' warning.
- W3-8 Optional, SelfScale: place the second TNT and stand about 1 block from it. PASS: your Health drops by at most 30 (half of 60 x falloff, before armour), you are thrown up and out, and no kill is credited to you.
- W3-9 Optional, credit (a third TNT for 4 Gold, or the second one here instead of W3-8): place a TNT about 2 blocks from the idle bot. PASS: the bot loses Health and moves 3 studs or more. If it dies, the feed credits you. A bot 12 or more blocks away is untouched.
- W3-10 Glow Apple: with your Health below max (after W3-8, or after a short fall), select the Glow Apple and use it. PASS: Health rises by up to 40 (capped at max) and the stack empties, as the apple did before the rename (same id GoldenApple). Then stop play (PLAY SESSION STOPPED: yes); the Game Master runs P0E.
- W3-11 Optional, Training (renames, any state from S1): in Training's Give panel the buttons Give_EndStone and Give_GoldenApple read 'Bastion Stone' and 'Glow Apple'.

WAITING ON AIDEN:
- questionnaire: TNT adds player-damaging explosives to Bed Wars; confirm the current violence answer still holds before Config.Explosives.Enabled goes live (filed, state.json id 102; carried from review-security-r0, nothing new)
- Not new: the Wave 2 and Wave 3 publishes (Alt+P) stay his, each filed as a studio_ui ask when its board is green, as ids 100-101 were

FIX ORDER: #1 first (the Game Master's (a) or (b); (a) moves W11, so S11 to FA re-gate), batched in one integrate run with #2 and #3 if those are taken (W07 and W15 move); then the lenses re-read ShopService (and LoopHarness / MatchHud if touched); #7 and #8 are document edits with no digest move; #4, #5, #6 go to next_planned; #9 and #10 at the board and the test play.

VERDICT: NEEDS FIXES
