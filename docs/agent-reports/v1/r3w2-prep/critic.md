=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), completeness critic
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); not called, by instruction (the Game Master is applying Wave 1)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\critic.md
Architecture: r3w2\design.md; plan published-i-am-testing-rippling-moon.md ("Requirements", "Wave 2", "Wave 3", "Verification"); r3w2\contract.md (on r3w1\contract.md)
Task: Completeness critic: ROOT\new, contract.md and prep-report.md against B1, B2, C8, B3, the C171 marks and the text rule; plus a computer-player test-play checklist
Scope: MEDIUM - read in full: design.md, the plan's Wave 2/3 and requirement tables, contract.md (1001 lines), prep-report.md (501), ExplosionService (320), the 12 diffs (W01-W12); read by function: BedWars (ExtraCatalog, CanBuy, GrantPurchase, MeleeDamage, Tick, Scoreboard, _Break), ShopService (catalogPayload, CreateKiosk, purchase), Rewards (the Play again block, ShowEnd, ShowEliminated, onModeChanged, Init), LoopHarness (header, constants, all four marks' run, judge and wrapper, PlayAgain start/check, Init), Config's Loop and Explosives tables and the Bed Wars shop rows; the four review reports and tests.md. 19 integration points checked in BASE (mirror): MatchHud Hud_Title routing and renderScoreboard, ClientMain's MatchHud bind, ItemShop tab and cell rendering, MetaConfig EndTitles / EliminateTitles / RespawnTitles, each mode's Eliminate headline, MatchService.Eliminate, QueueService.Join and Broadcast, Training's shop, generators, MeleeDamage, CanBuy and GrantPurchase, Items TNT / GoldenApple, Blocks rows, BotHarness start's Data. Out of scope: exploit depth, prefix publish safety and the apply chain (the three lenses already passed them).
Completeness: GAP by design: the unchanged bodies of Config, Theme, MetaHarness and Net were not reread (diffs prove them equal to BASE outside the hunks), and LoopHarness lines 222-749 (shared helpers) were read only where a mark calls them.
Play session: none; no Studio call made

FOREMAN FINDINGS: none received on the prompt (no "Foreman findings:" line); judged from ROOT\gate\<state>-output.txt instead, so none is dropped: S0-S12, FL and FA each print MIRROR GATE PASSED with 0 findings. 2 findings exist only in the integrator's control copies:
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) - FALSE POSITIVE: planted by apply\gate.mjs to prove StyLua is live; `stylua --check` on ROOT\new exits 0 (my run). No applied state carries it, so no GATE-CLEAN.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) - FALSE POSITIVE: the planted undefined global; ROOT\new ExplosionService.luau:320 is `return ExplosionService` and Selene reports 0 errors, 0 warnings on ROOT\new (my run). No GATE-CLEAN.

ISSUES: 11 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 10)

#1 [MEDIUM]: B2's "next event" line never reaches the live HUD: the InfoPanel keeps only the time
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchHud:376-423   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MatchHud.luau:386-392 and :423); writer: ServerScriptService.Server.Modes.BedWars:782-791 (r3w2\new)
Expected: plan B2 "Generator tiers with announcements and a 'next event' line"; plan Wave 2 'keeps a "Next: Diamond II in m:ss" line on the scoreboard'; design.md 'Keep a scoreboard line "Next: <event> in m:ss"'.   Actual: BedWars writes "Next: Tier II in 3:59" as the scoreboard's second line, but the live HUD (MatchHud binds whenever StarterGui.HubHud exists, ClientMain.client.luau:34 and :154) takes the first `m:ss` line, drops its words and draws "Bed Wars · 3:59". The legacy sidebar that would show the words draws only when MatchHud fails to bind. Contract 11.1 #1 accepted and deferred this because MatchHud is outside the owner table.
Impact: with Loop on, players see the same unlabeled timer that today counts to Sudden Death, but it now reaches 0:00 at 4:00, jumps back to 4:00, does it again at 8:00, then counts to Sudden Death. Nothing names the next event until its feed line arrives, and a player who knows today's timer reads it as Sudden Death. B2 ships with its announcement but without its next-event line.
Fix: Game Master decides one of two: (a) add `StarterPlayer/StarterPlayerScripts/Controllers/MatchHud.luau` to the client owner (contract section 5, a new write after W11 with its own orig, new, digest, gate state and review), then luau-scripter applies the three blocks below; or (b) record B2 as shipping without the label (next_planned, contract 11.1 #1) and tell Aiden in the wave's notes, which downgrades this to LOW. Off, the blocks are byte-for-byte today's text: `nextEventOf` returns nil unless Loop and Tiers are on and the line starts with Tiers.Line's own prefix, so Sky Wars' "Refill in" and today's "Sudden Death in" are untouched. On the patched mirror text (stdin, no file written) StyLua `--check` exits 0 and Selene reports 0/0/0 (my runs); a Python emulation of the patterns gives "Tier II", "Tier III", "Sudden Death", and nil for "Sudden Death in 11:59", "Game Ends in 2:00" and "Refill in 1:30".
Current code (1 of 3, MatchHud.luau:376):
```lua
local function renderScoreboard(lines: { string })
```
Replacement code (paste as-is; the helper goes directly above renderScoreboard):
```lua
-- Release 3 Wave 2 (Config.Loop.Tiers): the event Bed Wars' "Next: <event> in m:ss" line names ("Tier II"), so the
-- InfoPanel's timer says what it counts to. nil for every other line, and always nil with Tiers off: the build before.
local function nextEventOf(text: string): string?
	local loop = Config.Loop
	if not (loop.Enabled and loop.Tiers.Enabled) then
		return nil
	end
	local before, after = string.match(loop.Tiers.Line, "^(.-)%%s(.-)$")
	if not before or before == "" or string.sub(text, 1, #before) ~= before then
		return nil
	end
	local words = string.match(string.sub(text, #before + 1), "^(.-)%s*%d+:%d%d")
	if not words then
		return nil
	end
	local tail = string.match(after or "", "^%s*(.-)%s*$") or ""
	if tail ~= "" and string.sub(words, -#tail) == tail then
		words = string.match(string.sub(words, 1, #words - #tail), "^(.-)%s*$") or words
	end
	return if words ~= "" then words else nil
end

local function renderScoreboard(lines: { string })
```
Current code (2 of 3, MatchHud.luau:383 and :388-392):
```lua
	local timer: string? = nil
	local stats: { [string]: string } = {}
```
```lua
		if foundTimer then
			timer = timer or foundTimer
			continue
		end
```
Replacement code:
```lua
	local timer: string? = nil
	local timerEvent: string? = nil
	local stats: { [string]: string } = {}
```
```lua
		if foundTimer then
			if not timer then
				timer = foundTimer
				timerEvent = nextEventOf(text)
			end
			continue
		end
```
Current code (3 of 3, MatchHud.luau:423):
```lua
	setText(panel:FindFirstChild("ModeTimer"), if timer then name .. " · " .. timer else name)
```
Replacement code:
```lua
	local timerText = if timer and timerEvent then timerEvent .. " " .. timer else timer
	setText(
		panel:FindFirstChild("ModeTimer"),
		if timerText then name .. " · " .. timerText else name
	)
```
Not confirmed: that "Bed Wars · Tier III 7:59" fits the ModeTimer label on a phone (ui-designer; TrainingProbe.luau:1095 reads ModeTimer only in Training, which has no tiers).

#2 [LOW]: C171 controls count as "failed" whenever the full judge fails, not when design.md's control column holds (review-publish-r1 #3, still open)
Location: ServerStorage.VoxelTest.LoopHarness:154, :929-932, :1184-1187, :1598-1602, :1905   (mirror: ServerStorage/VoxelTest/LoopHarness.luau, same lines; sha256 6aa7040388b70a01..., unchanged since tests.md)
Expected: design.md "Tests": Upgrades' control returns "noentry"; Tiers' control shows no change; PlayAgain's shows no button and no fire; Tnt's leaves an inert block; each control runs first and must fail.   Actual: `controlFailed = not <judge>(control)`; a control that fails for an incidental reason (a crit, a reach miss, a late title) counts, and PlayAgain's control checks only `broken == true`.
Impact: test-only. A mark can pass without proving its off path.
Fix: luau-scripter (tests owner) - apply review-publish-r1.md #3's NO_ENTRY constant and its four replacement blocks exactly as written there (every field they read exists in today's file). This moves every digest from S4 on, so one integrate run follows.

#3 [LOW]: C171 PlayAgain's client terms `inMatch` / `queued` cannot fail, and an abandoned run leaves its Queue_Request logger connected (review-correctness-r0 #1 and #2, still open)
Location: ServerStorage.VoxelTest.LoopHarness:1745-1761 and :1828-1849; StarterPlayer.StarterPlayerScripts.Controllers.Rewards:1224-1242
Expected: an assertion that can fail; every Connect disconnected on every exit.   Actual: firePlayAgain returns before recording whenever Mode or lobbyQueue is set, so both terms are always false; the logger is disconnected only by a check or the next start.
Impact: Studio test sessions only ("unqueued" is unmeasured; a later manual queue test in the same session is un-queued at once).
Fix: luau-scripter (tests owner) - review-correctness-r0.md #1 (drop "unqueued" as a measured claim in the header line 26 and the evidence wording) and #2 (its PLAY_AGAIN_ABANDON_SECONDS constant and replacement block), in the same LoopHarness touch as #2.

#4 [LOW]: tests.md still sets the previews with a bare SetAttribute and points the C170 rerun at Wave 1's superseded run sheet (review-publish-r1 #4, still open)
Location: ROOT\reports\tests.md:96, :97, :148
Expected: the previews go on only through P1L / P1E (APPLY PLAN 10a/10c); C170 reruns from r3w1\fix3\reports\fix3-tests.md (9 marks).   Actual: as review-publish-r1 #4 quotes.
Impact: none on players; followed literally, C170 ends 8 of 9 and reads as a Wave 2 regression.
Fix: luau-scripter (tests owner) - replace the three lines with review-publish-r1.md #4's replacement text (document only, no digest moves).

#5 [LOW]: C8 is measured on the GAME OVER title only; ELIMINATED, VICTORY and the respawn-title exclusion have no mark
Location: ServerStorage.VoxelTest.LoopHarness:1804-1880 (t171PlayAgain start ends the match with the bot's team winning); Rewards.ShowEliminated (r3w2\new, the `showPlayAgain(m, Config.Match.EliminateDelay)` call)
Expected: plan C8 "Play again on the elimination and end screens".   Actual: the only walk is a GAME OVER moment; ShowEliminated's button, the VICTORY moment and "YOU DIED!" with the bed alive (no button) are proven by the code read only.
Impact: test coverage only.
Fix: Game Master - run this report's test-play checklist steps W2-9 to W2-13 (respawn with the bed alive, then ELIMINATED, then the Join); no code change needed.

#6 [LOW]: C171 Upgrades does not assert B1's team announcement or Plating II
Location: ServerStorage.VoxelTest.LoopHarness:750-874 (upgradesRun, upgradesJudge)
Expected: B1 "the announcement" (design.md: a purchase announces itself to the team) and Team Plating II (-16%).   Actual: only the "TeamUpgrade" event is judged; no reading of the Title (text `Copy.Bought` with the buyer's DisplayName, subtitle the Blurb, target `team.Members` only); Plating II is bought nowhere, so 16% and "the highest level owned" are unmeasured.
Impact: test coverage only (the code read shows both are right: BedWars grantTeamUpgrade, plating()).
Fix: luau-scripter (tests owner), at the LoopHarness touch for #2 - in upgradesRun, wrap `match.Title` exactly as tiersRun does (LoopHarness:959-976, restored with `match.Title = nil` after the capture as at :1039) and record `{ target, text, subtitle }`; judge exactly one title per purchase whose target is the buyer's `team.Members`, text `string.format(Copy.Bought, Participant.DisplayName(p), row.Name)` and subtitle `row.Blurb`. Then buy `plating2` after `plating1` and judge the bot's next hit as `sword * (1 - plating2.Value) * (1 - PLAYER_ARMOR)`, and `r.final` as START_DIAMONDS less all four Costs (20 covers them: 6 left), with `owned[plating2.Id] == true` in place of today's `== nil`.

#7 [LOW]: C171 Tiers does not read the scoreboard's "Next:" line
Location: ServerStorage.VoxelTest.LoopHarness:985-988 (tiersRun's watch loop), :1030-1038 (its result), :1120-1128 (tiersJudge's tail)
Expected: plan B2 / design.md: the line runs Tier II, then Tier III, then Sudden death.   Actual: no mark calls BedWars.Scoreboard; the line is proven by the code read only.
Impact: test coverage only.
Fix: luau-scripter (tests owner), same touch as #2. StyLua `--check` exits 0 and Selene 0/0/0 on the patched file text (stdin, my run). Under `_Break("Tiers")` the line is today's "Sudden Death in", so the control still fails.
Current code (LoopHarness:985-988):
```lua
		local changes: { Reading } = {}
		local deadline = match.StartedAt + TIER_TIMES[steps] + TIER_LATE_SECONDS + TIER_WATCH_SLACK
		while os.clock() < deadline and match.State == PLAYING do
			local at = os.clock() - match.StartedAt
```
Replacement code:
```lua
		local changes: { Reading } = {}
		-- The scoreboard's second line (contract 3.2.8): each step's Name in turn, then sudden death's.
		local tierRows = Config.Loop.Tiers
		local wantNames: { string } = {}
		for _, step in tierRows.Steps do
			table.insert(wantNames, step.Name)
		end
		table.insert(wantNames, tierRows.SuddenDeathName)
		local nextNames: { string } = {}
		local deadline = match.StartedAt + TIER_TIMES[steps] + TIER_LATE_SECONDS + TIER_WATCH_SLACK
		while os.clock() < deadline and match.State == PLAYING do
			local at = os.clock() - match.StartedAt
			local _, board = bedWars().Scoreboard(match, session.Bots[1])
			local line = if type(board) == "table" and type(board[2]) == "string"
				then board[2]
				else ""
			for _, name in wantNames do
				local prefix = string.format(tierRows.Line, name)
				if string.sub(line, 1, #prefix) == prefix and nextNames[#nextNames] ~= name then
					table.insert(nextNames, name)
				end
			end
```
Current code (LoopHarness:1036-1038):
```lua
			done = match.Data.TiersDone,
			resources = resources,
		}
```
Replacement code:
```lua
			done = match.Data.TiersDone,
			resources = resources,
			nextNames = nextNames,
		}
```
Current code (LoopHarness:1120-1128, tiersJudge's tail):
```lua
	-- The labels count down from the new intervals.
	for _, label in r.labels do
		local want = (steps[n] :: any)[label.resource]
		if type(label.shown) ~= "number" or label.shown < 0 or label.shown > want then
			return false
		end
	end
	return true
end
```
Replacement code:
```lua
	-- The labels count down from the new intervals.
	for _, label in r.labels do
		local want = (steps[n] :: any)[label.resource]
		if type(label.shown) ~= "number" or label.shown < 0 or label.shown > want then
			return false
		end
	end
	-- The Next line ran through every step's Name, then sudden death's, in order.
	local wantNames: { string } = {}
	for _, step in steps do
		table.insert(wantNames, step.Name)
	end
	table.insert(wantNames, Config.Loop.Tiers.SuddenDeathName)
	if table.concat(r.nextNames or {}, "|") ~= table.concat(wantNames, "|") then
		return false
	end
	return true
end
```

#8 [LOW]: C171 Tnt leaves SelfScale and three resistances unmeasured
Location: ServerStorage.VoxelTest.LoopHarness:203-215 (layout), :1481-1530 (tntJudge)
Expected: plan B3 / design.md: the placer takes x SelfScale; Glass and Obsidian immune; End Stone, Wood and Clay resist.   Actual: PLACER_STAND is 5 blocks out, so the placer's half damage and "no self credit" are never hit; Obsidian is only the far wall (outside the radius); no Clay or Wood is placed.
Impact: test coverage only (the code read shows the paths: decideHits' `p == placer` branch, the Resistance lookup).
Fix: Game Master - checklist step W3-8 covers SelfScale by real input. Optional, luau-scripter (tests owner) at the #2 touch: in tntRun's fixture add one placed Wood at `TNT_AT + Vector3.new(-1, 0, -1)` (d = 1.41, power 2.11 > 1.5: it goes) and one placed Clay at `TNT_AT + Vector3.new(-1, 0, -2)` (d = 2.24, power 1.02 > 1: it goes); neither cell touches a stand, a bed half, the shopkeeper at (1, 0, -4) or the line to the Glass. Judge both gone and `blast.broken == 1 + #WOOL_OFFSETS + 2`, as UPPER_SNAKE offsets at the top of the file.

#9 [LOW]: With Power 4 and EndStone 3, End Stone can never break, even touching the TNT
Location: ReplicatedStorage.Shared.Config, the Explosives insertion (r3w2\new Config.luau:1384-1420, `EndStone = 3,`)
Expected: plan B3 "End Stone resists" (next to "Glass and Obsidian are immune").   Actual: the strongest blast on a block is at 1 block, 4 x (1 - 1/3) = 2.67, below 3, so End Stone acts immune at every distance (it only fails to shield what is behind it).
Impact: a design question, not a defect: "resists" may mean "never" (then it is right) or "breaks point-blank only".
Fix: Game Master, with Aiden's play notes: keep it, or retune one row in ROOT\new Config's Explosives insertion, `EndStone = 2.5,` (point-blank 2.67 breaks it; the Tnt mark's End Stone at 2 blocks, 1.33, still stays). It is a Config insertion row, so the chain is regenerated (prep-report ROLLBACK "Retunes and this chain").

#10 [LOW]: tierAt reads Data.TierAt without its own Config.IsStudio guard (review-security-r0 #1, optional, still open)
Location: ServerScriptService.Server.Modes.BedWars:139-145 (r3w2\new)
Expected / Actual / Fix: as review-security-r0.md #1 (its replacement block), at the next BedWars touch.

#11 [LOW]: Pre-existing borrowed item names sit beside this wave's rows (not added by this wave)
Location: ReplicatedStorage.Shared.Blocks:60 (`Name = "End Stone",`), ReplicatedStorage.Shared.Items:134 (`Name = "Golden Apple",`) (mirror)
Expected: player text in our own words.   Actual: both are another game's item names; this wave's TNT row lands in the Utility tab right after Golden Apple, and its Resistance key uses only the id `EndStone`. No string this wave adds names Minecraft or a borrowed upgrade.
Impact: none on this wave; IP hygiene on live text.
Fix: Game Master - next_planned for a wave that owns Blocks and Items: rename the display Names only (review-security-r0 #2 has the End Stone block); ids stay.

KID SAFETY:
- Paid grants: no purchases in these files; upgrades cost in-match Diamonds and TNT in-match Gold, debited by ShopService.purchase on the server (ShopService.luau:150-220 r3w2\new); no MarketplaceService, prompt or PurchaseFinished in ROOT\new
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService (mirror), untouched; 0 in ROOT\new
- PolicyService: not applicable, no paid random item and no paid trading
- Free text between players: none; no TextBox in ROOT\new; the only new UI is Rewards' PlayAgainButton (a TextButton, label Config.Loop.PlayAgain.Label); the team title carries only Participant.DisplayName and Config rows
- Client-supplied amount/reward/position/outcome: none; the one new client fire is today's `Queue_Request("Join", mode)` (Rewards firePlayAgain), validated by QueueService.Join (known mode, not in a match) and its gap; every upgrade, tier, fuse, break, blast damage and throw is server-decided

VERIFIED CORRECT:
- B1 (team upgrades): all four rows with design.md's prices in Config (Keen Blades 4, Team Plating I 2, Team Plating II 4 requiring plating1, Forge Boost 4; Currency Diamond, Category "Upgrades"); ExtraCatalog builds them only under `Config.Loop.Enabled and Config.Loop.Upgrades.Enabled and not broken.Upgrades`; each team's kiosk shows ShopCatalog plus them (Build), and ItemShop makes the "Upgrades" tab from the entries themselves (ItemShop.luau:167-176) with a Diamond swatch for an Item-less row (:117-130); purchase looks in ShopCatalog first, then ExtraCatalog (ShopService:167-179); CanBuy refuses bots first, then the team branch: once per team ("Your team already has %s."), Requires ("Your team needs %s first."), both as Hud_Notice before the debit; grantTeamUpgrade writes team.Data.Upgrades, applies Forge only to `gen.Team == team.Name` Iron and Gold (1 -> 0.667, 6 -> 4), titles the team and fires "TeamUpgrade"; on the live HUD the title reaches every team member as a feed line, "<name> bought Keen Blades for the team · +5 damage on every sword for your team" (MatchHud:732-740, routeAll true when HubHud exists); MeleeDamage off returns CombatService's exact default (BedWars 449 = CombatService 318-319), on adds Keen to `Kind == "Sword"` and multiplies by (1 - highest Plating); Training is untouched: its catalogue is `table.clone(BedWars.ShopCatalog)` plus its own rows (Training:78, 169), its Mode has no ExtraCatalog, its MeleeDamage is its own (:372), its generators come from the 4-argument AddGenerator (:152) and TickGenerators (:477), and BedWars' team branch also needs `match.Mode.Id == "BedWars"` (CanBuy, GrantPurchase)
- B2 (tiers): Steps At 240 and 480 (4:00, 8:00), Diamond 30 -> 22 -> 15 and Emerald 60 -> 45 -> 30, at most one step per tick, each once and in order (TiersDone written first), every Diamond and Emerald generator; the title goes to everyone (a feed line "Generators upgraded · Diamond II and Emerald II" on the live HUD) and "GeneratorTier" fires; labels test the base interval so Tier III keeps its countdown; the scoreboard's second line is "Next: Tier II in", then "Tier III", then "Sudden Death" (but see #1); the sudden-death check in Tick is unchanged and after the tiers; Training never runs Tick
- C8 (Play again): shown from ShowEnd and ShowEliminated only, so on VICTORY / GAME OVER / DRAW and on every mode's elimination headline (Bed Wars "ELIMINATED", Murder Mystery "YOU DIED!", Spleef "SPLEEFED!", TNT Run "YOU FELL!", Sky Wars and Duels the default "ELIMINATED", MatchService:904 and MetaConfig:1479), never on a RespawnTitles headline; only while the predicate holds, in a match, for a mode in the last Lobby_Snapshot's Modes (Training never is); the flag clears first, and one `FireServer("Join", mode)` goes when Mode clears (onModeChanged's hub branch) or at once if clicked in the hub, never while Mode or lobbyQueue is set; 200x56 desk and 176x46 phone, both over 44 px; Modal frees a locked mouse; no new remote
- B3 (TNT): shop row Utility, Item TNT, 4 Gold, only while explosivesOn("BedWars") (ExtraCatalog); Items.TNT exists as a Block item (Items:47-50, Blocks:178); Main inits ExplosionService at boot only while Explosives.Enabled, in a pcall, after VoxelService and CombatService; Prime only for a TNT record in an explosivesOn mode while Playing, never yields, flashes every 0.25 s, explodes at Fuse 3 only for the same record and a Playing match, else is inert again; handleBreak answers "primed" during the fuse; blocks break only when Placed, same ArenaId, not Bed / Chest / Unbreakable / another primed TNT, Power x (1 - d/R) above Resistance (missing = 0), and not shielded by a math.huge block on the sampled line; each break is VoxelService.Remove plus a BlockChanged Break with the placer as actor, and OnBlockBroken is never called (beds and Sky Wars drops untouched); every shop block type (Wool, Clay, Glass, EndStone, Wood, Obsidian) has a Resistance row; characters: 3D falloff 60 x (1 - d/9), the placer x 0.5 with no attacker, others only through CombatService.CanDamage, credited through lastHits / GetKiller, thrown 45 out and 30 up through CombatService.Knockback unless NoKnockback; bots are refused the "tnt" id in CanBuy and their brains buy only wool; explosivesOn is false for Training and every mode but Bed Wars
- C171: Upgrades, Tiers, PlayAgain and Tnt all exist; each runs its control first (withControl for the three server marks, playAgainControl required before the real PlayAgain run) and counts only with `pass and controlFailed`; a switched-off mark answers "switch off"; LoopMarks 0..4; `check C171` needs Tnt only while Explosives is on. The Tnt layout is design.md's (placed Wool, placed Glass with placed Wool behind it, placed End Stone at 2, beside the bed, on map Grass; bots at 2 and 12 blocks; a 10 HP bot dies credited to the player)
- Text: every player string this wave adds is in our own words (Keen Blades, Team Plating I/II, Forge Boost, their Blurbs, the three Copy lines, "Generators upgraded", "Diamond II and Emerald II", "Diamond III and Emerald III", "Tier II", "Tier III", "Next: %s in ", "Sudden Death", "Play again", the "Upgrades" tab); the upgrade names are design.md's; "End Stone" appears only in Studio harness evidence strings
- Conventions: StyLua `--check` clean and Selene 0 errors / 0 warnings on all 12 files in ROOT\new (my runs, voxelwars configs); `--!strict` on line 1, 0 CR bytes, no BOM, a final LF, and a final `return` in all 11 ModuleScripts (Python byte check); largest Source MetaHarness 158,458 characters; Config.Gameplay untouched by the five insertions (prep-report CROSS-CHECKS 4)
- Gates: S0-S12, FL, FA pass with 0 findings; CTL-F1 and CTL-L1 fire as designed
- Not confirmed (static read only): every runtime mark (C171, BotHarness C08-C10, C170, TrainingHarness C64/C65) and the test play below; the "Next:" label's fit (#1); the near bot's 3-stud throw on whichever KnockbackHold Wave 1 ships; the 3-second button window under real latency (contract 11.1 #10). Still open from the integrator lens and not requirement gaps: review-publish-r1 #1 (a retune between the Wave 2 publish and Wave 3's switch strands the chain) and #2 (the calls' play-session check cannot see a play test)

WAITING ON AIDEN:
- questionnaire: TNT adds player-damaging explosives to Bed Wars; confirm the current violence answer still holds before Config.Explosives.Enabled goes live (carried from review-security-r0)

FIX ORDER: #1 first (the Game Master's (a) or (b); (a) adds a write step and moves the chain from S11 on), then #2, #3, #6, #7 and optionally #8 in one LoopHarness touch (every digest from S4 on moves, so one integrate run: chain, gate, gen, replay, lint, proof, report, then the lenses that read LoopHarness), then #4 (document), #9 (a data decision), and #10 and #11 at their files' next touch.

VERDICT: NEEDS FIXES
