=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), review round 0, lens: publish
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); not called (offline task: the Game Master is applying Wave 1)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-publish-r0.md
Architecture: r3w2\design.md, plan published-i-am-testing-rippling-moon.md ("Wave 2", "Wave 3"), r3w2\contract.md, r3w1\contract.md
Task: Waves 2+3 prep through the publish lens: every prefix off-path, the gate per state, digest chain, apply calls, rollback, the regenerate path, Config hunks vs Config.Gameplay, sizes, StyLua/Selene, C171 controls, Wave 1 checks
Scope: MEDIUM (the task rates the risk HIGH) — 2 new scripts read in full (ExplosionService 321, LoopHarness 2019: 2,340 lines), all 12 diffs read in full (W23.diff: 47 hunks, 3,215 lines added, 11 removed) with their enclosing functions, apply\lib.luau (889 lines) and 28 write/undo/switch calls; 16 integration points checked; out of scope: security and kid-safety depth (the security lens, reviews\review-security-r0.md), visuals, Studio runtime
Completeness: GAP: the 10 replaced files were read at their hunks and enclosing functions, not line by line elsewhere; every unchanged byte is proven equal to BASE (orig\ = BASE by cmp for all 10; my own digest-chain recompute from BASE + new\ matches all 15 states)
Play session: none; no Studio call made

FOREMAN FINDINGS: 2 received (1 blocking), both in the integrator's deliberate control copies; the 15 applied states (S0-S12, FL, FA) each print MIRROR GATE PASSED, 0 findings (ROOT\gate\<state>-output.txt)
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) — FALSE POSITIVE: planted by apply\gate.mjs plan("CTL-F1") (`local ExplosionService={}`); ROOT\new ExplosionService.luau:59 reads `local ExplosionService = {}` and `stylua --check` exits 0 on it (my run). The applied tree never carries it, so no GATE-CLEAN issue: mirror-gate on S12/FL/FA passes.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) — FALSE POSITIVE: planted `print(undefinedControlGlobal)` exists only in ROOT\gate\CTL-L1 (gate.mjs plan("CTL-L1")); ROOT\new ExplosionService.luau:320 is `return ExplosionService`, Selene reports 0 errors on ROOT\new (my run) and the FA gate passes. It is the proof that the gate is live; no GATE-CLEAN issue for the same reason.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 3)

#1 [MEDIUM]: A Config retune at any state from S1 to FA strands every call of this chain, and no reviewed path brings it back
Location: apply\lib.luau L.state 334-380, L.build 190-258, L.revert 628-726 (every call pins Config's whole text and the place digest); apply\chainlib.mjs resolveTargets 32-87 (gen refuses any base past W01); apply\prep-tail.md ROLLBACK (copied into prep-report.md ROLLBACK and APPLY PLAN 4-5)
Expected: the plan's "Containment": "Tuning is data ... After Aiden plays ..., a retune is one reviewed row write"; Wave 1's prep gave tuned rows a reviewed path (r3w1\prep-report.md:343, "gen.mjs --on ... regenerates S13 and C01 and the S19 state").   Actual: one hand-written row in Studio's Config (a TNT Damage or KnockOut, an upgrade Cost, a Tier At, or Wave 1's Knockback row) anywhere from S1 to FA makes K12, K13, K14, KAT, SL, SE, CL, CE and U01-U12 refuse (each checks L.state's full digest and Config's bytes/djb2), and gen.mjs cannot regenerate from that place (BASE MOVED for every target, Config anchor 1 gone). The prep gives a fallback for the preview attributes only.
Impact: nothing reaches players (every call fails closed), but a retune in a 10a/10c play window leaves the Loop or Explosives switch unwritable, and a retune after a publish leaves a live Wave 2 or Wave 3 with no reviewed way to switch it off: the Game Master would have to improvise a Source edit on a live game's Config.
Fix: integrator — add the two ROLLBACK bullets below to apply\prep-tail.md (so report.mjs carries them into prep-report.md), and emit the switch-off chunk below from gen.mjs as apply\calls\EL-loop-off-any.luau (WHICH = "Loop") and EE-explosives-off-any.luau (WHICH = "Explosives"), with a replay.mjs scenario (from FA plus one retuned Explosives row: EE then EL land, CL/CE refuse). Optional, not required for PASS: a gen.mjs `--retune <Config.luau>` mode as Wave 1's `--on`.
Current text (apply\prep-tail.md, ROLLBACK):
```lua
- **After the Explosives switch (10d):** one write, `CE-explosives-rollback.luau` (FA -> FL): Explosives' line back to false. Wave 2 stays on.
- **After the Loop switch (10b):** one write, `CL-loop-rollback.luau` (FL -> S12): Loop's line back to false. Every behaviour is Wave 1's again.
```
Replacement text (the two lines above stay; these two bullets follow them):
```lua
- **Retunes and this chain:** every call pins Config's whole text and the place digest, so a Config row written by hand at any state from S1 to FA (a Loop or Explosives value, or Wave 1's Gameplay rows) makes every K, SL, SE, CL, CE, U and KAT call refuse, and gen.mjs cannot regenerate from a place past W01. No retune goes into Studio while this chain is in use. A retune found in a 10a or 10c window ends that window: P0L / P0E, then U01-U12 and X1 (S12 -> S0); the new values go into ROOT\new\ReplicatedStorage\Shared\Config.luau; then StyLua, Selene, chain, gate, gen, replay and the reviewer, and the apply starts again at K00.
- **A switch-off after a later retune** (Wave 2 or Wave 3 live, Config moved past FL or FA, so CL and CE refuse): `EE-explosives-off-any.luau`, then, if Loop must go off too, `EL-loop-off-any.luau`. Each flips only its master switch line from true to false, refuses unless that line is on exactly once (and, for Loop, Explosives is off), refuses in a play session or under another session's DevPlayLock, reads back, and names no chain state. Then VWDUMP, mirror-gate, and the publish is Aiden's.
```
Replacement code (EL-loop-off-any.luau; EE-explosives-off-any.luau is the same with WHICH = "Explosives"; StyLua and Selene clean in my run):
```lua
-- R3 Waves 2+3: the reviewed switch-off for a Config that a later row retune moved off this chain (CL / CE refuse).
-- One execute_luau (Edit) chunk. It flips WHICH's master switch line from true to false and nothing else: the line
-- must be on exactly once, Explosives goes off before Loop, and no other session may hold DevPlayLock.
local WHICH = "Loop" -- or "Explosives"
local ON = {
	Loop = "\t\tEnabled = true, -- Wave 2's master switch: the Game Master writes it last, after C171's loop marks pass\n",
	Explosives = "\t\tEnabled = true, -- Wave 3's master switch: a one-row write of its own, after C171's Tnt marks pass\n",
}
local OFF = {
	Loop = "\t\tEnabled = false, -- Wave 2's master switch: the Game Master writes it last, after C171's loop marks pass\n",
	Explosives = "\t\tEnabled = false, -- Wave 3's master switch: a one-row write of its own, after C171's Tnt marks pass\n",
}
local LOCK_PREFIX = "r3w2-apply "

local function count(s: string, needle: string): number
	local n, from = 0, 1
	while true do
		local a, b = string.find(s, needle, from, true)
		if not a then
			return n
		end
		n += 1
		from = b + 1
	end
end

if game:GetService("RunService"):IsRunning() then
	return "STOPPED a play session is running, nothing written"
end
local vt = game:GetService("ServerStorage"):FindFirstChild("VoxelTest")
if not vt then
	return "STOPPED no ServerStorage.VoxelTest, nothing written"
end
local held = vt:GetAttribute("DevPlayLock")
local ours = type(held) == "string" and string.sub(held, 1, #LOCK_PREFIX) == LOCK_PREFIX
if held ~= nil and not ours then
	return "STOPPED DevPlayLock is " .. tostring(held) .. ", nothing written"
end
local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
local config = folder and folder:FindFirstChild("Config")
if not (config and config:IsA("ModuleScript")) then
	return "STOPPED no ReplicatedStorage.Shared.Config ModuleScript, nothing written"
end
local src = config.Source
if count(src, ON[WHICH]) ~= 1 or count(src, OFF[WHICH]) ~= 0 then
	return "STOPPED " .. WHICH .. "'s master switch is not on exactly once, nothing written"
end
if WHICH == "Loop" and count(src, ON.Explosives) ~= 0 then
	return 'STOPPED Explosives is on: run this with WHICH = "Explosives" first, nothing written'
end
local first, last = string.find(src, ON[WHICH], 1, true)
local out = string.sub(src, 1, first - 1) .. OFF[WHICH] .. string.sub(src, last + 1)
if not ours then
	vt:SetAttribute("DevPlayLock", "r3w2-switchoff " .. os.time())
end
config.Source = out
local back = config.Source
if not ours then
	vt:SetAttribute("DevPlayLock", nil)
end
local ok = back == out
	and string.sub(back, 1, 10) == "--!strict\n"
	and count(back, OFF[WHICH]) == 1
	and count(back, ON[WHICH]) == 0
return (if ok then "OK " else "STOPPED READBACK MISMATCH ")
	.. WHICH
	.. " switched off: Config "
	.. #src
	.. " -> "
	.. #back
	.. " bytes; then VWDUMP, mirror-gate, and Aiden publishes"
```

#2 [LOW]: gate.mjs is bound to W1F, so the regenerate path re-proves the calls but never re-gates the prefixes on the real base
Location: apply\gate.mjs:15-18, :52, :102   (prep-report.md ISSUES #1's fix sequence)
Expected: the 17 gated states are proven on the base the calls are generated for.   Actual: gen.mjs and replay.mjs take `--base`/`--out`, gate.mjs takes neither (W1F, ROOT\gate and ROOT\digest-chain.json are fixed), and #1's fix runs gen and replay only. The "17 of 17 as expected" table describes W1F, not the place Wave 1 will leave.
Impact: none expected on players: on the real base only Wave 1's own files and tuned Gameplay values differ, each gated by Wave 1, and the post-apply VWDUMP + mirror-gate at S12 still runs. A mid-apply publish (Aiden can press Alt+P at any prefix) would ship a prefix no gate saw on that base.
Fix: integrator — give gate.mjs the options below, assemble the dumped src-mirror with the repo's voxelwars gate items (content, releases, foreman.json, selene.toml, stylua.toml) as base.mjs does for W1F, and add `node apply\gate.mjs --base <that folder> --chain <new folder>\digest-chain.json --gate <new folder>\gate` (must print GATES AS EXPECTED: 17 of 17) to #1's fix sequence, between gen and replay.
Current code:
```lua
const GATE = path.join(ROOT, "gate");
const R = resolveTargets({ base: W1F });
const chain = JSON.parse(fs.readFileSync(path.join(ROOT, "digest-chain.json"), "utf8"));
const base = readManifest(path.join(W1F, "src-mirror"));
```
Replacement code (and, at :52, `path.join(W1F, item)` becomes `path.join(BASE, item)`; at :102 the state list is `states` below):
```lua
// --base <the gate items beside a dumped src-mirror>, --chain <that base's digest-chain.json, as gen.mjs --out writes
// it> and --gate <a folder for the copies> gate a regenerated chain; with none, the default W1F chain as before.
const opt = (name, dflt) => {
	const i = process.argv.indexOf("--" + name);
	return i > 0 ? path.resolve(process.argv[i + 1]) : dflt;
};
const BASE = opt("base", W1F);
const GATE = opt("gate", path.join(ROOT, "gate"));
const R = resolveTargets({ base: BASE });
const chain = JSON.parse(fs.readFileSync(opt("chain", path.join(ROOT, "digest-chain.json")), "utf8"));
const base = readManifest(path.join(BASE, "src-mirror"));
const states = process.argv.slice(2).filter((a, i, all) => !a.startsWith("--") && !(i > 0 && all[i - 1].startsWith("--")));
```
(and `const want = states.length ? states : ALL;` in place of `const want = process.argv.slice(2).length ? process.argv.slice(2) : ALL;`)

#3 [LOW]: The apply plan's 10a and 10c run lists leave out reruns tests.md requires, and tests.md sets the preview with a bare line
Location: apply\gen.mjs:432 and :434 (prep-report.md APPLY PLAN 4, 10a and 10c); reports\tests.md:96-97 ("in Edit, `...SetAttribute("LoopPreview", true)`")
Expected: one run sheet the Game Master follows: tests.md "Reruns for this wave" names GameplayHarness C170 under LoopPreview (Fall, SpawnSafe, KnockBot again under ExplosivesPreview) and TrainingHarness C64/C65, because BedWars.MeleeDamage is now always defined and Training reuses BedWars' shop and generators; the preview goes on only through P1L / P1E (state S12 or FL proved, under the lock).   Actual: 10a lists "C171 Upgrades, Tiers and PlayAgain, the BotHarness C08-C10 reruns and the test play", 10c lists "C171 Tnt"; tests.md's prerequisite is a bare SetAttribute, which skips P1L's S12 check.
Impact: none on players (statically every Wave 1 number is unchanged with both switches off, and with Loop on and nothing bought Keen adds 0 and Plating multiplies by exactly 1); the runtime reruns tests.md asks for may be skipped before the Wave 2 publish.
Fix: integrator — in gen.mjs:432 replace "the BotHarness C08-C10 reruns and the test play." with "the reruns in reports\\tests.md \"Reruns for this wave\" (BotHarness C08-C10, GameplayHarness C170, TrainingHarness C64 and C65) and the test play. The attribute goes on only through `${P1L}`: tests.md's \"in Edit, SetAttribute\" prerequisite means this call." and in :434 replace "a new play session, C171 Tnt." with "a new play session, C171 Tnt and tests.md's Wave 3 reruns (BotHarness C08-C10; C170 Fall, SpawnSafe and KnockBot; TrainingHarness C65), the attribute only through `${P1E}`."; tests owner: change tests.md:96-97 to name P1L-loop-preview-on.luau and P1E-explosives-preview-on.luau.

#4 [LOW]: Each C171 control proves only that the full assertion fails, not design.md's control column
Location: ServerStorage.VoxelTest.LoopHarness:929-932, :1184-1187, :1598-1602, :1905   (mirror: ServerStorage/VoxelTest/LoopHarness.luau, same lines)
Expected: design.md "Tests": Upgrades control "the purchase returns noentry"; Tiers "no change"; PlayAgain "no button, no fire"; Tnt "_Break("Prime") leaves the TNT as an inert block"; each control runs first and fails.   Actual: `controlFailed = not <judge>(control)` (the GameplayHarness C170 convention), so a control that fails for an incidental reason (a crit, a reach miss, a missed title) counts as "failed" even when the break did not restore the build before it. PlayAgain checks `broken == true` but not the absence of a press or a Join.
Impact: test-only. A mark can pass without proving its off path; each real run still asserts Wave 1's numbers for a team with no upgrades.
Fix: tests owner — add the constant after `local RULE = "rule"` (:154) and apply the four blocks below (StyLua and Selene clean on a copy with all of them, my run).
Current code:
```lua
local RULE = "rule"
```
```lua
	local sword = swordDamage()
	return {
		pass = upgradesJudge(real),
		controlFailed = not upgradesJudge(control),
```
```lua
	local real: Reading = tiersRun()
	return {
		pass = tiersJudge(real),
		controlFailed = not tiersJudge(control),
```
```lua
	local real: Reading = tntRun(cast)
	closeSessions()
	return {
		pass = tntJudge(real),
		controlFailed = not tntJudge(control),
```
```lua
		local failed = e ~= nil and e.broken == true and not core
```
Replacement code (paste as-is, block for block):
```lua
local RULE = "rule"
local NO_ENTRY = "noentry" -- ShopService's reason for an id no catalog offers
```
```lua
	local sword = swordDamage()
	-- The design's control column too: Keen Blades is "noentry", nothing is owned and the hit is Wave 1's.
	local controlIsBase = control.keen == NO_ENTRY
		and next(control.owned or {}) == nil
		and hitIs(control.keenHit, sword * (1 - BOT_ARMOR))
	return {
		pass = upgradesJudge(real),
		controlFailed = not upgradesJudge(control) and controlIsBase,
```
```lua
	local real: Reading = tiersRun()
	-- The design's control column too: no interval change, no "GeneratorTier" and no step counted.
	local controlIsBase = #control.changes == 0 and #control.events == 0 and control.done == nil
	return {
		pass = tiersJudge(real),
		controlFailed = not tiersJudge(control) and controlIsBase,
```
```lua
	local real: Reading = tntRun(cast)
	closeSessions()
	-- The design's control column too: the placed TNT is an inert block and nothing explodes.
	local controlIsBase = control.primed == false and control.blasts == 0
	return {
		pass = tntJudge(real),
		controlFailed = not tntJudge(control) and controlIsBase,
```
```lua
		-- The design's control column too: no button was there to press, and no Join left either side.
		local sentByClient = if e and type(e.fired) == "table" then #e.fired else 0
		local failed = e ~= nil
			and e.broken == true
			and e.pressed == false
			and sentByClient == 0
			and #joinsOf(run.Rows) == 0
			and not core
```

KID SAFETY:
- Paid grants: no purchases in these files; no MarketplaceService, product id or ProcessReceipt in any of the 12 (counts equal orig\ to new\); upgrades cost in-match Diamonds (Config.Loop.Upgrades.Currency) and TNT in-match Gold (Config.Explosives.Shop.Currency), debited by ShopService.purchase on the server
- ProcessReceipt count: 0 added, none in the 12 files; the place's existing receipt handler is untouched
- PolicyService: not applicable, no paid random item or paid trading
- Free text between players: none; no TextBox added; the only new client UI is Rewards' PlayAgainButton (a TextButton, label from Config.Loop.PlayAgain.Label)
- Client-supplied amount/reward/position/outcome: none; the one new client fire is the existing Queue_Request("Join", modeId) (Rewards firePlayAgain), validated and gap-limited by QueueService (Net NAMES unchanged, gate remote-audit 0 findings); every upgrade, tier, fuse, block break, blast damage and throw is decided on the server

VERIFIED CORRECT:
- Security: no new remote (Net.luau diff is inside the `--[[ ]]` header, lines 2-63); bots refused team upgrades and TNT first in BedWars.CanBuy (`Participant.IsBot(player) and (entry.TeamUpgrade ~= nil or entry.Id == Config.Explosives.Shop.Id)`); every `_Break` and `Rewards._PlayAgainFired` asserts Config.IsStudio, and the BindableFunction is made only under Config.IsStudio; the Config previews are read only `if IS_STUDIO`; LoopHarness's Queue_Request logger is Studio-only, filters to the first player, caps at LogLimit and is disconnected at its check
- Data: no saved data; schema-guard v4 b9bec3aff5c16421 with 0 findings in all 15 states; no DataStore call in any file
- Memory and lifecycle: ExplosionService's module scope creates and connects nothing, Init is idempotent and asserts CanDamage/Knockback/SetPlaceHook before setting the hook; each fuse is one task.delay closure, the flash chain stops on `Data.Primed ~= true`, a changed record or the fuse time; LoopHarness disconnects every MatchEvents listener in withCapture and every control in withControl's finally step; restoreAll turns all three `_Break` flags off and closes its matches
- Off path, prefix by prefix (both switches off): S1 Config new tables unread, previews read only in Studio and only `== true`; S2 comments only; S3 ExplosionService required by nothing (Main's guard is S12); S4/S5 LoopHarness module scope requires only modules Main already loaded and Init returns before Extend; S6 CanDamage/Knockback uncalled; S7 handlePlace keeps SetBlock's record and placeHook is nil, `record.Data.Primed` is never set (SetBlock always gives `Data = o.Data or {}`); S8 ShopService falls through to ExtraCatalog only for an id ShopCatalog lacks; S9 BedWars ExtraCatalog `{}`, kiosk's two-argument call, MeleeDamage returns `if item and item.Damage then item.Damage else Config.FistDamage`, the same expression as CombatService's default (CombatService.luau:318-319), label rule reads GENERATORS[...].Interval which equals gen.Interval because no file but BedWars writes `.Interval`, Tick and Scoreboard skip tiers; S10 a Theme row; S11 an extra Lobby_Snapshot listener (Hud.Init connects its own first, ClientMain.client.luau:154, before MetaUI.Init hands Rewards.Init its moments at :164, so the queued first snapshot still reaches the listeners it reaches today), showPlayAgain returns at the predicate, firePlayAgain returns on a nil flag; S12 Config.Explosives.Enabled false at boot
- Digest chain: recomputed independently from the repo mirror + r3w1\new + Wave 1's switch line and ROOT\new: S0 159/2288338912 (= r3w1 S19), S1 159/1165424245 ... S12 161/4075137422, FL 161/1989233927, FA 161/675080171, all equal to ROOT\digest-chain.json; W1F equals that rebuild file for file; each gate copy's files hash to its state's digest
- Apply calls: each W, U, SL, CL, SE, CE call's spec pre/post maps to the chain state it names (W01 S0->S1 ... W12 S11->S12, U01 S12->S11 ... U12 S1->S0, SL S12->FL, CL FL->S12, SE FL->FA, CE FA->FL); L.build checks the live text, each hunk's old block and the built text against the reviewed digests; L.replace/L.revert/L.create/L.destroy check the lock, the full pre state and the live Source before one write and the full post state after; previews refuse outside S12/FL and block X1; replay.mjs REPLAY OK (17 calls, 25 refusals, 15 stops), PROOF OK (tuned base, BASE MOVED, Wave 1 switch off, duplicate anchor, stale chain)
- Config vs Config.Gameplay: the five insertions land at orig lines 26, 126, 976, 1214 and 1341, outside the Gameplay table (orig 715-958 on a wide reading); Gameplay byte-identical orig to new, and buildConfig asserts it on any base; the three master switch lines are unique
- Sizes and lint: StyLua 2.5.2 `--check` exit 0 and Selene 0.29.0 0 errors / 0 warnings on all 12 new files (my run with games/voxelwars/stylua.toml and selene.toml); `--!strict` on line 1, LF only, no BOM, final LF and a final `return` in all 11 ModuleScripts; largest Source MetaHarness 158,458 characters; no bare wait/spawn/delay, no two-argument Instance.new
- Gates: S0-S12, FL, FA MIRROR GATE PASSED with 0 findings; remote-audit handlers 28 -> 29 at S4 (LoopHarness's Studio logger, a test root) and callers 55 -> 56 at S11 (Rewards' Join); CTL-F1 reports F1 and CTL-L1 fails on L1 as designed
- C171 controls: Upgrades, Tiers and Tnt each run their `_Break` control first in withControl and count only with `pass and controlFailed`; PlayAgain's real result reads the stored control and fails without one; a mark whose predicate is off answers "switch off" and never counts; check C171 needs Tnt only while Config.Explosives.Enabled
- Wave 1 checks with both switches off: C170 (GameplayHarness, frozen, untouched), C56 pins (Config FistDamage, WoodSword Damage and the rest are outside every insertion), C58/C59 (CombatService.Attack in any mode: same damage expression), C02/C04 (Duels, untouched), C108 (Training's own MeleeDamage): no Wave 1 check reads BedWars.MeleeDamage, ExtraCatalog, the scoreboard's "Sudden Death in" text or Theme/Config top-level keys
- Cross-system: Match.GetTeam, Match.Title (accepts a list), Participant.IsBot/DisplayName/IsPresent, UIKit.PriceButton/IsPhone/SetPrice, KnockbackHold.Clear (also in r3w1\fix4) all exist; ItemShop draws an Item-less row by Theme.ItemShopIcons or its Color (ItemShop.luau:118-130); MatchEvents.Fire pcalls each listener; FROZEN files (FallService, GameplayHarness) are not in new\; the 12 files are exactly the owner table
- Prep issues: integrate #1 (regenerate against the real base; fail-safe, K00 refuses), #2 (no MetaHarness/Net rebuild script), #3 (carried builder issues) and #4 (no Explosives-on/Loop-off state) agreed at LOW
- Not confirmed: Studio Script Analysis after W12 and every runtime mark (C171, the BotHarness, GameplayHarness and TrainingHarness reruns) need the Game Master's 10a/10c play sessions; the apply lib's Luau runs only in Studio (replay.mjs proves its port)

WAITING ON AIDEN:
- None (the publishes after 10b and 10d, and their preflights, stay his as in Wave 1)

FIX ORDER: #1 (prep-tail.md text and gen.mjs's two new calls, then replay), #4 (LoopHarness: new digest, so chain, gate, gen and replay again), #3 (gen.mjs text), #2 (gate.mjs options); then one integrate run (chain, gate, gen, replay, report) and this lens again

VERDICT: NEEDS FIXES
