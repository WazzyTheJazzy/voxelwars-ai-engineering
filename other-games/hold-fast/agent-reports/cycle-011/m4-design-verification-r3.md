=== M4 DESIGN VERIFICATION, ROUND 3 (consistency + v2 data safety + executability of R1-R187; folded by roblox-architect-r3.md, S1-S76) ===

## consistency: NEEDS FIXES (15 issues)

1. [MEDIUM] architecture.md:799 and Build Order M4 step 2 Verify (6835-6837, plus the play-session boot check above it) vs .claude/agents/luau-scripter.md:53 and :336: Round 2 rewrote the scripter's drill line. It now says the scripter runs T0, T1, T3, T6 and T11 and that these 'need no AgentControl ... (its contract)'. The contract says more than that: 'you do not start play sessions' (:53) and 'You do not start play sessions, press buttons or read runtime state ... Your verification is static' (:336). T1, T3, T6 and T11 are play sessions on the Memory store, and DevHooks exists only in play. The 'a play session boots with no error ... within 10 s' check has the same conflict. Only T0 (Edit, pure) fits the contract. Cycle 10's scripter did run play sessions, so the practice already differs from the contract, but the document now cites that contract as its authority.
   FIX: Pick one. (a) Line 799 and 6837: 'The luau-scripter runs T0 (Edit) in its verification; T1, T3, T6 and T11 and the boot check are the Game Master's (step 3, before the review)'. Or (b) keep the list and add at 6837: 'The Game Master's prompt authorizes these Memory-store play sessions for this cycle (as in cycle 10), overriding luau-scripter.md:53/336; the scripter stops play after each drill.' Then amend the contract and run check-agents.
2. [MEDIUM] architecture.md:3312 (GuideView bullet) vs 3307 and the round-2 block 3324: Line 3312 says `TREASURE.LandingTarget names the isle bollard's path, found with FindFirstChild at the moment of use`. Round 2's updateWorldTarget tests `if target == TREASURE.LandingTarget then local b = _treasure.bollard() ...`. That `target` is the cue target from `World:IsleLanding`, so LandingTarget must be the string "IsleLanding", and the path lookup belongs to `_treasure.bollard()`. A scripter following 3312 would store a path string, the comparison would never match, and Part A step 6's 'GuideCue World:IsleLanding + GuideWorldPoint within 1 stud of the Bollard' read would fail.
   FIX: Replace 3312 with: '`TREASURE.LandingTarget = "IsleLanding"` (the target of the cue World:IsleLanding). `_treasure.bollard()` finds `Workspace.Map.TreasureIsle.IsleLanding.Bollard` with FindFirstChild at the moment of use.' In 3307, change 'through `TREASURE.LandingTarget`' to 'through `TREASURE.LandingTarget` and `_treasure.bollard()`'.
3. [MEDIUM] architecture.md:3306 (resolveTreasure rule 6, Chest) vs round-2 HudController 'Ship finder' 3236-3238: Rule 6 says that off the ship during the Chest flow, 'The chest beacons and prompts lead, and the ship finder shows'. Round 2 makes refreshMarker hide OwnShipMarker while `TreasureStep == 3`, the player is not carrying, and `MooredAt == "Isle"`, and states 'On the isle the chest beacons are then the only cue'. Both texts cover the same situation (step 3 = FindChest = the Chest flow, on the isle) and contradict each other.
   FIX: Rule 6 Chest: 'World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead. The ship finder shows, except on the isle: HudController hides it while TreasureStep == 3, not carrying, and MooredAt == "Isle" (round 2).'
4. [LOW] architecture.md:7491 (PLAY-TEST WALKTHROUGH header, Cycle 11): This line still reads 'the Game Master's drills T1-T11'. Round 2 made them T0 (Edit) then T1-T14 (lines 798 and 6946), with T10's capture and T12 also run earlier (6947).
   FIX: 'the Game Master's drill T0 (Edit), then drills T1-T14 (T10's carry capture and T12 also run before the ui-designer, Build Order M4 7a)'.
5. [LOW] architecture.md:1063 (Scripts Detail, Content, M4 adds): The line 'DailyCharts, RenownTiers and TideEvents wait for M5' was missed by round 2. Brief 2c, line 785, line 3754 and Test 3 all move DailyCharts to cycle 12 and HoldUpgrades to after M5.
   FIX: 'DailyCharts waits for cycle 12 Charts, RenownTiers and TideEvents for M5, and HoldUpgrades for after M5. None of these tables exists in M4 (Test 3).'
6. [LOW] architecture.md:9285 and 9288 (Risk Areas, HIGH [M4] doubloons lost or minted): Two stale lines. 9288 still says 'a bank and its gift claim, share one snapshot'. After round 2 the bank claims nothing: the claim is written at grant time, and Player Data 3823 was already changed to 'a gift and its claim'. 9285 still says 'update refuses non-finite, negative and fractional numbers', which was replaced by the reconcile-clean rule and the own-amount checks in spend and credit.
   FIX: 9288: 'a spend and its grant, or a gift and its claim, share one snapshot ...'. 9285: 'update commits only a reconcile-clean draft; spend and credit refuse a non-positive or fractional amount themselves'.
7. [LOW] architecture.md:9237 (Risk Areas, Resolved in M4: M4 prices) and 3851 (Player Data, M3 'Unsure' block): Both lines assume v1 is the current schema. 9237 says 'Pricing an M3 row later would need SCHEMA_VERSION 2 with a one-time MIGRATIONS[1] grant'. 3851 says 'any shape change needs SCHEMA_VERSION 2 and MIGRATIONS[1]'. Cycle 11 takes v2 and MIGRATIONS[1] for the maps, so these now point at the wrong version.
   FIX: 9237: '... would need the next bump (SCHEMA_VERSION 3 with a one-time MIGRATIONS[2] grant), never a rule in reconcile.' 3851: append '(Cycle 11 used v2/MIGRATIONS[1] for the maps; the next shape change is v3/MIGRATIONS[2].)'
8. [LOW] architecture.md:4767-4771 (UI Brief, M4 treasure UI block) and Build Order M4 step 2.4 (line 6829): R-patch insertion split PriceLabel's spec. The line `"🪙 50"; MinTextSize 14` now sits after the `Options.OptionTemplate Size: ...` line, not on PriceLabel. Separately, the round-2 Check resize (Pos (0.6,0) Size (0.4,0.3)) is in the UI Brief, but the scripter's step 4 lists only PriceLabel and SelectedRing, so nobody is told to resize Check.
   FIX: Put `"🪙 50"; MinTextSize 14` back on the PriceLabel line, and move the OptionTemplate Size line after SelectedRing. In step 2.4, write '...and the OptionTemplate's PriceLabel, SelectedRing and the resized Check (UI Brief, M4, round 2)'.
9. [LOW] architecture.md:1218-1231 (Main DevHooks round-2 ops) vs as-built Main.server.luau:344 and 1187-1191: As built, `onDevInvoke(op, first, second)` accepts only two arguments after op. Round 2's `"GiveChest", playerName, typeId, slot` and `"Rejoin", playerName, seedJson, mode` each need a third, and the spec never says to widen the signature. Also, Rejoin returns 'started (seed <result>)' whenever Seed does not return "seeded", but SeedRaw returns "seeded raw". Every T13 and T14 Rejoin would then report as an abnormal seed.
   FIX: Add: 'onDevInvoke gains a third parameter (`third`), forwarded to GiveChest (slot) and Rejoin (mode).' In Rejoin: 'a raw seed that returns "seeded raw" counts as seeded (returns "started")'.
10. [LOW] architecture.md:8825 (T2 round-2 bullet) and 8497 (Fight step 6 M4 read): T2 lists the aboard cues as 'World:HelmPedestal while standing, Button:AnchorButton or Button:SailUpButton at the helm', and the list reads as exhaustive. resolveTreasure rule 3 comes first: near the helm, HelmPrompt serves the Isle flow, so the cue is Button:ActionButton. At the helm with the anchor up and the sail set, rule 4 gives Wait. A strict reader would fail a correct build.
   FIX: T2: 'Once aboard, GuideCue is not Off; standing it reads World:HelmPedestal or Button:ActionButton (HelmPrompt in reach); at the berth helm, Button:AnchorButton then Button:SailUpButton.' Make 8497's parenthetical match.
11. [LOW] architecture.md:6947 (Build Order M4 7a, early T10/T12): T10 and T12 need AgentControl (the scripts/ helpers). CLAUDE.md installs the helpers only at step 6, but round 2 runs these captures 'after the review passes and before step 5'. The document does not say to install the helpers for that early run.
   FIX: Add: 'For this early run the Game Master installs the helpers (node scripts/build-install.mjs, then execute_luau in Edit) and verifies ServerStorage.AgentHelpers. The mirror excludes AgentHelpers (dump-scripts INCLUDE_AGENT_HELPERS=false), and step 8 still uninstalls them.'
12. [LOW] architecture.md:8811 and 8816 (drill T0 (b)): MIGRATIONS[1] mutates its argument and returns the same table. Running (b) on 'the output of (a)' therefore compares a table with itself, so '(b) equals (a) field by field' passes whether or not the migration is idempotent.
   FIX: (b): 'a deep copy of (a)'s output, run again; compare it field by field with a second deep copy of (a)'s output taken before the run.'
13. [LOW] architecture.md:8736 (Treasure walkthrough Proof): The Proof still says 'PlayerData sets the attribute, from BankService.credit'. Round 2 made credit module-local (3021), so `BankService.credit` does not exist as an export.
   FIX: '... from BankService's module-local credit (the BankPrompt handler).'
14. [LOW] architecture.md:7412 (Build Order, Hold) vs Part Budget 7442: The Hold line says the extra slot rows come 'from the 254 reserve'. The Part Budget's reserve is 252 after cycle 11's IsleLanding, and 7442 says 254 was the figure before it.
   FIX: 'from the 252 reserve'.
15. [LOW] architecture.md:5855, 7969, 8073 and 8164 vs 8120 (M1 step 6 Capstan): Round 2 moved the Capstan endLocal to (0, 6, -8) because the stand point is now on the HatchCoaming top at Y 6. Four lines still call '(0, 5, -8)' the 'Capstan stand point', including the camera-yaw instruction in 8120 itself.
   FIX: Change those four mentions, and the yaw target in 8120, to '(0, 6, -8)', or add 'yaw target unchanged; stand point Y 6 from cycle 11'.

VERIFIED:
- Wrote the diff to scratch: .../scratchpad/m4design/r3/consistency-arch.udiff (unified, 1547 lines). Another process wrote the r3/arch.diff file, so I used a separate name.
- Round-2 HIGH exec-1 / client-1 (7 tiles overflow): the fix is consistent everywhere it appears: ShipwrightController tile size 1/max(#rows,4) (3266-3269); the UI Brief script-owned list and ui-designer 7-tile check (4769, 4788, 4798, 4802); playtester Test 5 script_grep (6925-6927); the Part A step 12 layout read and 12b (8943-8948). Part B step 3 buying Midnight (tile 7) can now run.
- Round-2 HIGH exec-2 / econ-3 (the 'PlayerSchema unchanged' statements): none survive ('byte-identical' on PlayerSchema, 'Migration: none', 'exit-code', 'Every field through M6'). The header, changelog, PlayerSchema spec, Player Data v2 block and proof, Script Modifications, scripter/GM/reviewer/playtester verify lines, decisions, Risk Areas and WAITING ON AIDEN all state v1 -> v2 with MIGRATIONS[1] and the git-diff additions-only check. The only leftovers are the LOW 9237/3851 version references.
- Round-2 HIGH exec-3 / econ-4 (grant-time Streak claim): one story everywhere. BankService.grantGift (with the applied flag, value and streak taken from the draft, RackFull on a full rack), CargoService.stowGift, freeSlot and hasStreakItem; credit has no Streak branch. Consistent in: Main joinData, the Service Architecture lines, the writer allowlist 3830, save-soon (2708 and 3821), the Config Streak readers, Messages 20/21, the Content Streak row, the reviewer focus, decisions, Retention 912-913, Risk 9182, and drills T3/T7/T8/T9/T11/T13 plus Part B session 2. The T-drill arithmetic checks out (125 on day 2, 100 after a gap, doubloons 70+50=120, banked=2, parts and welds).
- Round-2 HIGH econ-1 (a migration returning a non-table): Failed in load step 4 (2649-2651), in Script Modifications PlayerData (:614), and on the reviewer list.
- Round-2 HIGH econ-2 (whole-number maps): WHOLE_MAP_FIELDS and reconcileWholeMap (2677-2683) match the Player Data v2 fields (3795-3798), the Profile type, the Script Modifications list and the reviewer line. Checked against as-built PlayerData.reconcileTable (226-265): the branch placement is right, and reconcile never warns on unknown keys or on the version stamp, so the reconcile-clean update rule does not refuse legitimate writers.
- Round-2 HIGH client-2 (GuideView post-fight guard): the snapshot-mode steps 1-7 (3315-3322) match as-built GuideView buildSnapshot, applyCue and rebuild. GuideRules.resolve routes s.complete -> resolveFight -> resolveTreasure. The M2 check row {fightComplete=true} -> Off still holds. T2, Fight step 6, the M2 Guide reads rows 5-9 and call 3 all read Treasure 1.
- Brief section 2 a-e: the DailyCharts 4-column shape, 'no table in M4', the rack at 6, and HoldUpgrades with no productKey agree across 785, 814-816, 3754-3763, 6919, 7389-7417 and the Progression Arc, which follows the brief's section-1 order with M6 floating on gate #8. Only line 1063 was missed.
- The DevHooks ops used by the drills (Cargo, UpdateProbe, Bank, GiveChest, PopLid, Rejoin raw -> SeedRaw) all have specs in Main, CargoService, BankService and PlayerData. Their return strings match the drills, apart from the LOW argument-count and 'seeded raw' items.
- Counts: 36 scripts; GuideView 191 locals +9; HudController +10; Content 24 Messages / 6 TreasureSteps / 4 TreasureTypes / option rows 7/5/4/4; Interactable 16 counted outside M4TemplateBackup; m4c asserts 1 HelmPrompt + 4 CannonPrompts (motors=4); Workspace 215. The CargoLabel move agrees between the UI Brief and Test 5. The snippet's shipChests field and base-bottom Y agree with the T1, T10 and Abort reads. Slot2 is on the aft row, as the lid-clip risk needs.

## data-safety-v2: NEEDS FIXES (5 issues)

1. [MEDIUM] architecture.md PlayerSchema spec lines 2566-2578 (the verbatim MIGRATIONS[1] block) vs line 2588 ('It is StyLua-formatted (F1 clean)') and gamemaster/stylua.toml (column_width = 100): The spec gives MIGRATIONS[1] as the exact code, but its `if p.dailyClaims.Streak == nil and type(p.loginDay) == "number" and p.loginDay == p.loginDay and p.loginDay > 0 then` line is 120 columns wide with the tab, and the limit is 100. I built the spec'd v2 file in scratch (r3/g) and ran the vendored stylua.exe --check with the repo config: it reports `Diff in ...PlayerSchema.luau` and rewraps that `if` over 6 lines. F1 is LOW and does not block, so a scripter who pastes the spec verbatim can ship v2 unformatted. Step 8 then records the v2 baseline from that text. After that, F1's own remedy (`node foreman.mjs fmt`), or any later StyLua pass, changes the file hash with the version still 2. That is S2 CRITICAL on a pure reformat, and the only way out is a v3 bump with a no-op migration.
   FIX: Replace the spec's MIGRATIONS[1] block with its StyLua form:
```lua
MIGRATIONS[1] = function(p: any): any
	for _, name in { "dailyClaims", "upgrades", "records" } do
		if type(p[name]) ~= "table" then
			p[name] = {}
		end
	end
	if
		p.dailyClaims.Streak == nil
		and type(p.loginDay) == "number"
		and p.loginDay == p.loginDay
		and p.loginDay > 0
	then
		p.dailyClaims.Streak = p.loginDay
	end
	return p
end
```
Add to the reviewer's PlayerSchema v2 checklist (Build Order ~6860) and to step 8's pre-flight: 'mirror-gate reports no F1 for src-mirror/ServerScriptService/Services/PlayerSchema.luau before the v2 baseline is recorded'.
2. [LOW] architecture.md drill T0 (lines 8808-8817): '(b) the output of (a), run again ... (b) equals (a) field by field (idempotent)': MIGRATIONS[1] changes its argument in place and returns that same table. So (a)'s output is the input table itself, and (b) runs on that same table again. Comparing (b) with (a) compares a table with itself, which is always equal. A non-idempotent migration (one that bumps loginStreak or always overwrites Streak) would still pass. T0 is the only pure proof of the idempotency the migration contract requires for this one-way step.
   FIX: Reword T0: 'Run (a) on a fresh table and keep `local outA = MIGRATIONS[1](sampleA)`. Take `snap = deepCopy(outA)`. Run `outB = MIGRATIONS[1](deepCopy(outA))`. Expect a recursive deep-equal of outB and snap (every key and value, including dailyClaims.Streak and the three maps). Also expect `rawequal(outA, sampleA)` (it changes in place and returns p).' Include a small deepCopy/deepEqual helper in the snippet. Optionally require `PlayerSchema:Clone()` so the check never reads a module cached from before an edit.
3. [LOW] architecture.md BankService.grantGift code (lines 3063-3082) and CargoService.stowGift (lines 2987-2990): The claim commits first: the update sets dailyClaims.Streak, loginDay and loginStreak. The chest is placed after that, through stowGift → cloneChest → stowInto → adoptPart, and grantGift ignores stowGift's boolean. If stowGift returns false, or throws (for example a missing LootModels.ChestCaptain or a missing RackBase SlotN on the ship; safeCall only warns), the day's claim is already in memory and is saved about 6 s later, with no chest. The kid silently loses that day's gift, and it happens every day while the asset is broken. Nothing is duplicated, but it breaks the design's rule that the claim and the chest land together.
   FIX: In grantGift, record the old values inside the mutator (`prevStreak = claims.Streak; prevDay = draft.loginDay; prevStreakDays = draft.loginStreak`) before writing. After `if ok and applied then`, call `local placed, stowed = pcall(CargoService.stowGift, player, value)`. If `not placed or stowed ~= true`, warn and run one compensating `PlayerData.update(player, function(d) d.dailyClaims.Streak = prevStreak; d.loginDay = prevDay; d.loginStreak = prevStreakDays end)` in the same frame, and send no GiftChest toast. Nothing yields in between, so no snapshot ever holds the claim without its chest. Add a line to the reviewer's grantGift checklist.
4. [LOW] architecture.md CargoService.devGive (line 2993), BankService exports devState/devPopLid (line 3021), CargoService.devState: These are exported ModuleScript functions described as Studio-only, but the spec gives them no RunService:IsStudio() guard. Only the Studio-created DevHooks keeps them off a live server. devGive mints a bankable chest (a direct doubloon source) with no pickupPos and no profile check. PlayerData.dev, which is the model for this, errors outside Studio. Any later refactor that calls devGive from a live path would mint currency with nothing to stop it.
   FIX: Specify that the first line of `CargoService.devGive`, `CargoService.devState`, `BankService.devState` and `BankService.devPopLid` is `if not RunService:IsStudio() then error("<Module>.<fn> is Studio only") end`, mirroring PlayerData.dev. Add them to the reviewer's list of Studio-only paths.
5. [LOW] architecture.md 'What a kid gets' line 730 vs Decision 7 (line 779), Retention D1 (line 912) and the grantGift code: Line 730 says the gift comes 'From the next day'. The rule as specified is `(claims.Streak or 0) < today` after TreasureComplete. A kid who makes their first bank and then rejoins the same UTC day has no claim (0 < today), so they get a 100-doubloon gift that same day. The code is consistent with Decision 7 and D1. Only the summary line contradicts it, and a reviewer or player-tester reading line 730 would log the same-day gift as a bug.
   FIX: Reword line 730 to: 'After your first bank, a gift chest waits on your ship at your first join of each UTC day after the last one you were given (a rejoin on the day of your first bank counts).' Or, if 'next day' is the intent, have grantGift also require `profile.stats.chestsBanked >= 1` as of a previous day. That would need a stored first-bank day, a schema change that v2 does not carry, so the reword is the fix.

VERIFIED:
- Schema-guard: I built the spec'd v2 PlayerSchema in scratch from the mirror (version line to 2, three map fields in the Profile type and DEFAULTS, MIGRATIONS[1] after the declaration) and ran schema-guard.run() against the committed snapshot (v1 da333170be26db25). Result: version 2, hash 3c15f1eb2d7ee60e, and no findings. S1 matched `local SCHEMA_VERSION = 2` first. There is no S2, because the version moved. There is no S3, because hasMigrationFrom(text, 1) is true through `\bMIGRATIONS\s*\[\s*1\s*\]\s*=(?!=)`. Selene (vendored, std roblox) reports 0 errors and 0 warnings on it.
- MIGRATIONS[1] is total, additive and idempotent. Every read is type-guarded, and it never touches the version, loginDay or loginStreak. It carries loginDay into dailyClaims.Streak only when Streak is nil and loginDay is a positive number, and it runs on a fresh deepCopy(old) in each transform run. No as-built script writes loginDay, loginStreak or doubloons (grep of src-mirror), so for a real v105 profile the Streak seed is a no-op and the maps start empty. The loop's non-table guard (R25) keeps a missing return from reconciling a v1 profile into defaults.
- v2 profile on a still-running v1 (v105) server: the as-built acquire checks `version > SCHEMA_VERSION` before the lock and returns nil (Newer). It takes no lock, saveTransform skips non-New/Loaded outcomes, release writes nothing for a non-writable session, and unlockTransform only clears its own lockId. A v1 session that loses its lock to a v2 take-over is refused on its next save and on its release, because a foreign or nil lock counts as taken. A v1 server can therefore never write over a v2 value.
- Reconcile: the WHOLE_MAP_FIELDS branch comes before the generic table branch. It keeps unknown non-empty string Ids and clamps values to whole numbers of at least 0. Reconcile is idempotent (sets, maps, clamps and loadout resets all reach a fixed point in one pass), so the update refusal rule never blocks a legitimate writer (HullService +1, Tutorial booleans, an owned Equip, the Buy grant, credit, grantGift), while NaN, negative, fractional, nil, wrong-typed and unowned drafts are refused.
- Double grant and double bank: credit, takeForBank and _bankBusy run in one frame. The gift's claim and chest land in one frame and one update. runSave snapshots synchronously, so any persisted snapshot that holds a bank or buy also holds every earlier claim. A crash, a failed release or a take-over loses a consistent suffix of changes, never a dupe, and cargo is memory-only and destroyed on leave.
- Spends racing saves: spend re-checks price and ownership inside the mutator. update returns false while releasing, and releasing is set before the release snapshot. runSave keeps dirty when `changes` moved. The save-soon math.min stamp coalesces, and the retry rule keeps the sooner stamp.
- Writers: only BankService (credit, spend with the ShipwrightService grant inside its mutator, grantGift) writes the economy fields. CargoService never calls update. The Studio-only exceptions (mergeSeed, Seed, SeedRaw, UpdateProbe, DevSeedJson) sit behind PlayerData.dev's IsStudio error or loadBody's IsStudio branch.
- Live servers never run the Dev paths in PlayerData: the mode is DataStore whenever not IsStudio, DevDayOffset is read only under IsStudio, DevHooks is created only in Studio, and Studio never opens HoldFastPlayer_v1 (the name guard in resolveStore).
- Drills T3, T7, T8, T9, T11, T13 and T14 and Part B agree with grant-time claims and the migration: T13 proves the Streak carry through cargo=0, and T14 proves Newer is read-only and unwritten across a Rejoin.
- Content: the 13 M3 rows are pinned at price 0 by M3_FREE_IDS, Ids are unique across the four lists, and every priced row's OwnedSet is a SET_FIELDS key, so no equipped look needs grandfathering.

## executability-changed: NEEDS FIXES (13 issues)

1. [HIGH] architecture.md:8808-8818 (drill T0), with .claude/agents/luau-notes.md:632-635 (KNOWN GOTCHAS, cycle 4): T0 says `execute_luau` (Edit) 'requires ServerScriptService.Services.PlayerSchema'. luau-notes documents that the MCP's Edit VM caches modules: after a multi_edit, `require` can return the old table. The luau-scripter runs T0 right after its own PlayerSchema edit, so a plain require can return v1: SCHEMA_VERSION 1, `#MIGRATIONS == 0`, and `MIGRATIONS[1]` nil, which errors. T0 is HIGH-if-missed, so this produces a false HIGH. Separately, check (b) 'the output of (a), run again' proves nothing: MIGRATIONS[1] mutates its argument and returns the same table, so (b) is the same object as (a) and always 'equals' it.
   FIX: Replace T0's first bullet with this chunk and expected line:
```lua
local S = require(game:GetService("ServerScriptService").Services.PlayerSchema:Clone()) -- fresh clone: an Edit require can return the cached v1 table (luau-notes, cycle 4); PlayerSchema requires nothing
local function copy(t) if type(t) ~= "table" then return t end local c = {} for k, v in t do c[k] = copy(v) end return c end
local function same(a, b) if type(a) ~= type(b) then return false end if type(a) ~= "table" then return a == b end for k, v in a do if not same(v, b[k]) then return false end end for k in b do if a[k] == nil then return false end end return true end
local function sample() return { SCHEMA_VERSION = 1, doubloons = 120, loginDay = 20000, loginStreak = 2, ownedCosmetics = { HarborBlue = true, Mint = true }, stats = { chestsBanked = 3 } } end
local m = S.MIGRATIONS[1]
local a = m(sample())
local b = m(copy(a))
local cIn = sample(); cIn.dailyClaims = "junk"; local c = m(cIn)
return string.format("v=%d n=%d a=%s streakA=%s idem=%s c=%s streakC=%s doub=%s ver=%s mint=%s", S.SCHEMA_VERSION, #S.MIGRATIONS, type(a), tostring(a.dailyClaims.Streak), tostring(same(a, b)), type(c.dailyClaims), tostring(c.dailyClaims.Streak), tostring(a.doubloons), tostring(a.SCHEMA_VERSION), tostring(a.ownedCosmetics.Mint))
```
Expect exactly `v=2 n=1 a=table streakA=20000 idem=true c=table streakC=20000 doub=120 ver=1 mint=true`.
2. [HIGH] architecture.md:8971-8974 (call 3 reads), 8497 (M2 step 6 [M4] line), Fight recorder 8324-8331: Call 3 now requires 'TutorialPanel.StepCounter.Text reads "5/5" at the sink, then "1/6" within Ui.ToastSeconds + 1 s'. It also keeps 'TreasureStep = 1 within 1 s' of the live FightComplete. Ui.ToastSeconds is 3 (Balance.luau:165), so the 5/5 window lasts 3 s. computer-player sees the sink only through a Log read, then needs another MCP round trip for the Client read. The document itself says a read cannot see a 3 s toast (8483, 8285). The Fight recorder logs neither StepCounter nor TreasureStep, so neither the ordering nor the 1 s rule can be judged. The block says 'A miss is a HIGH finding', and a HIGH blocks the quality gate. A correct build therefore produces a false HIGH.
   FIX: Extend the Fight recorder (8324-8331):
- add "TreasureStep" to the attribute list `{ "PracticeHits", "ShipsSunk", "FightStep", "FightComplete", "AtCannon", "TreasureStep" }`;
- after the toast hook, add `local tp = hud and hud:FindFirstChild("TutorialPanel"); local sc = tp and tp:FindFirstChild("StepCounter"); if sc and sc:IsA("TextLabel") then sc:GetPropertyChangedSignal("Text"):Connect(function() log("counter:" .. sc.Text) end) end`;
- add ` counter=" .. tostring(sc ~= nil)` to its return.

Rewrite the call-3 reads, judged by log timestamps:
- `TreasureStep:1` is logged within 1 s of `FightComplete:true`;
- the first `counter:1/6` entry comes Ui.ToastSeconds (3) −0.5/+1 s after `FightComplete:true`;
- no other `counter:` entry comes between the two.

The panel already reads 5/5 at fight step 5, so the text does not change at FightComplete. The late 1/6 timestamp is the proof that 5/5 showed first. Apply the same wording to the M2 step 6 [M4] line at 8497.
3. [MEDIUM] architecture.md:6831-6837 (Build Order M4 step 2 Verify), 799, 8807; .claude/agents/luau-scripter.md:53-54 and 336-338: The scripter's verify list requires a play-session boot check and drills T1, T3, T6 and T11. These need start_stop_play, Server DevHooks calls and Client reads, and T3 reads a toast. The luau-scripter contract says `execute_luau` is 'always "Edit": you do not start play sessions' and 'You do not start play sessions, press buttons or read runtime state'. Round 2 removed AgentControl from the scripter's set but left this contradiction. Cycle 10's scripter did run drills (reports/cycle-010/luau-scripter-a.md:100-133), but only because its prompt overrode the contract. The agent file gives no exception, so the scripter has to guess.
   FIX: Add to step 2 Verify, and to the header at 8807: "Contract exception, granted in the Game Master's prompt as in cycle 10 (luau-scripter-a.md): for the boot check and drills T0, T1, T3, T6 and T11 only, the scripter may use start_stop_play and execute_luau with datamodel_type Server or Client. It makes DevHooks calls only: no AgentControl, no helper install, and no remote fires except T4's, which it skips. It stops play and confirms get_studio_state reads Edit before reporting." Alternatively, add the same exception to luau-scripter.md LIMITATIONS and run `node T-Interactive/tools/check-agents.mjs`.
4. [MEDIUM] architecture.md:6947 ('T10's carry capture and T12 also run earlier'), T10 8861-8864, T12 8879-8884, 6904, 4803: The early capture run between the review PASS and step 5 has no procedure. It needs AgentControl, but helpers are installed only at CLAUDE.md step 6, and nothing says to install them here or to uninstall them afterwards. If they stay installed, the playtester's Test 1 reads 38 scripts instead of '36 in all' and fails a correct build. The mirror is safe, because dump-scripts.luau:23 excludes AgentHelpers. The block also leaves out:
- which T10 bullets to run (only 1-3 matter);
- a camera for the carry capture. Cargo.CarryOffset is (0,-1,-2.25), in front of the HRP, so the default follow camera behind the carrier hides the chest;
- how a screen_capture image reaches the ui-designer subagent, which sees only files named in its prompt.
   FIX: Replace 6947 with an explicit step '4c. Game Master captures for the ui-designer (after the reviewer PASS, before step 5)':
1. Run `node scripts/build-install.mjs --out <scratch>/install.luau` in Edit, and verify AgentHelpers.
2. Start play on the Memory store with no Dev attribute.
3. Run T10 bullets 1-2 on any `Holder=spawn` chest. Then aim at the carrier's 3/4 front with a Client chunk, which keeps the written CFrame as the Camera yaw snippet does: `local r = game.Players.LocalPlayer.Character.HumanoidRootPart; workspace.CurrentCamera.CFrame = CFrame.lookAt(r.Position + r.CFrame.LookVector * 7 + r.CFrame.RightVector * 4 + Vector3.new(0, 2, 0), r.Position)`. Take a screen_capture.
4. Run T12 bullets 1-4.
5. Stop play and confirm Edit.
6. Run `scripts/Uninstall.luau` and verify that ServerStorage.AgentHelpers is gone.
7. Save the two frames as `gamemaster/reports/cycle-011/c11-carry-r15.png` and `c11-gilded-lid-slot2.png`, using T-Interactive/tools/capture-studio.ps1 when screen_capture yields no file. Name both paths in the ui-designer's Task line.

Change 6904 and 4803 from 'the captures the Game Master attaches' to 'the two PNGs named in its Task'.
5. [MEDIUM] architecture.md:4802 (UI Brief ui-designer bullet), 6903 (Build Order step 5): The ui-designer cannot do the 7-tile check it is assigned ('checks the HullStripe tab with 7 tiles at 844x390 ... every NameLabel at MinTextSize 14 ... If "Midnight" does not fit ... DisplayName becomes "Night"'):
- the 7 tiles are runtime clones made by showTab; in Edit, Options holds only the invisible OptionTemplate;
- the ui-designer contract says the MCP has no device emulation and that the mobile check is arithmetic (ui-designer.md:246-247, 360);
- the contract forbids changing Text content, and a DisplayName lives in Content.luau, outside StarterGui.
The same applies to the CargoLabel check 'with the AnchorButton GuidePointer showing', since that pointer exists only at runtime.
   FIX: Rewrite the bullet: "checks by arithmetic in Edit.
- A 7-tile row is 0.48 × (1/7) × 844 = 57.9 px wide per tile. For every HullStripes and SailPatterns DisplayName, run `game:GetService("TextService"):GetTextSize(name, 14, NameLabel.Font, Vector2.new(10000, 10000)).X` and require it to be at most 57.9 minus any UIPadding.
- Check PriceLabel's longest text, '🪙 150', against 57.9 px.
- Check CargoLabel's '🧰 6/6 · 🪙 2400' against 0.14 × 844 = 118 px.
- Check the GuidePointer overlap against the pointer rect documented for AnchorButton.
- Report any failure under MOBILE SAFETY. The Game Master routes a DisplayName change (Midnight → 'Night', Id unchanged) to the luau-scripter as a Content edit, because the ui-designer never changes Text.
- The rendered proof is Part A step 12's layout read."
6. [MEDIUM] architecture.md:8807 (Drills header); T3 8828, T8 8855, T11 8876, T14 8894 (toast expectations); T2 8824: Several drill lines expect toasts:
- T14 'Expect the Toast "Can't bank right now..."' (new in round 2);
- T8's rewritten bank-refusal toast;
- T3's GiftChest toast;
- T11's CargoSaved toast.
A toast shows for 3 s (Ui.ToastSeconds), and the Game Master reads through separate Server and Client MCP calls that each take seconds. T8 and T14 are HIGH-if-missed. The drills never arm the Fight recorder, the document's only transport for short-lived events. T2b's 'within 3 s of the Rejoin' cannot be timed either: the Rejoin call returns only after join() completes, and the Client read comes one round trip later.
   FIX: Add to the Drills header: "After each start_stop_play, and again after T10's resetCharacter, the Game Master arms the Fight recorder (Client, verbatim from the Fight walkthrough). Toasts are judged by its Ui_Notify entries:
- T3: `GiftChest:1`;
- T8 and T14: `NotSavingBank:nil` with no `Banked:` entry after it;
- T11: `CargoSaved:nil`.
A 'within N s' read of a persistent state is judged at the first read after the triggering call returns. Only a transient is judged from log timestamps." Change T2b to 'at the first Client read after Rejoin returns'.
7. [MEDIUM] architecture.md:8538 (M2 Guide reads row 7-9, used by call 3): The patched row 7-9 lists only 'standing: World:HelmPedestal; at the helm: the sail prep'. Fight steps 7-9, which call 3 replays, also include:
- sitting at a cannon again (9.1);
- standing in the water while your own ship sinks (9.5);
- the ship coming back (9.6).
resolveTreasure rule 2 answers Wait while the ship is Sinking or missing. The document never says what a seated cannon occupant resolves to (rule 5 says 'Standing aboard'). computer-player judges each read against this table, and a call-3 miss is HIGH, so a correct Wait at 9.5 becomes a false finding.
   FIX: Row 7-9 'GuideCue, in order' becomes: "standing aboard: World:HelmPedestal (rule 5); seated at a cannon (9.1): World:HelmPedestal (rule 5; state in resolveTreasure rule 5 'aboard and not at the helm, standing or seated'); at the helm: Button:AnchorButton, then Button:SailUpButton; while your ship is Sinking or missing (9.5 until ShipBack): Wait (rule 2); aboard again after ShipBack: World:HelmPedestal. Never Off."
8. [LOW] architecture.md:1218-1231 (DevHooks ops); as-built Main.server.luau:309-327 (devRejoin) and 345 (onDevInvoke(op, first, second)): As built, onDevInvoke takes three parameters: op, first and second. `GiveChest name typeId slot`, `PopLid name slot` and `Rejoin name seed mode` need a fourth, and the spec never says to widen the signature. devRejoin counts the seed as successful only on `seedResult == "seeded"`. SeedRaw returns "seeded raw", so a correct T13 or T14 Rejoin returns 'started (seed seeded raw)'. That is the as-built wording for a failed seed, and neither T13 nor T14 says what return to expect.
   FIX: Add to DevHooks [M4]:
- `onDevInvoke(op, first, second, third)`;
- `devRejoin(player, seedJson, mode)` calls `PlayerData.dev("SeedRaw", player.UserId, seedJson)` when `mode == "raw"`, and treats "seeded" or "seeded raw" as success, returning "started";
- GiveChest, PopLid, Bank and Cargo resolve the player with findPlayer(first), and GiveChest passes (second, third).

Add to T13 and T14: 'the Rejoin returns "started"'.
9. [LOW] architecture.md:6949 (Part A round budget 75), 6956 (call 3 round budget 120): Round 2 added work to Part A but left its budget at 75, with no derivation:
- step 12b has two new clicks, which computer-player spends one round each on;
- a step-6 GuideLayer read;
- a step-12 layout read.
Call 3 stays at 120 (116 + 4 from cycle 10). Its new reads (5/5 then 1/6, the M1 steps 1-3 ActionButton reads, the patched M2 step 6) are not accounted for, and the recorder-based fix above adds one Log read after the sink.
   FIX: Part A: 'Round budget 78 (the round-1 plan of 75, plus 2 for step 12b's clicks and 1 of slack; the step-6 and step-12 reads ride existing rounds), wall clock 50 min.' Call 3: 'Round budget 121 (120 plus one Log read after the sink for counter:1/6; the M1 steps 1-3 ActionButton reads ride those steps' rounds), wall clock 80 min.'
10. [LOW] architecture.md:7491 (PLAY-TEST WALKTHROUGH, Cycle 11 preamble), 8807 (Drills header): Two lines disagree with the round-2 drill set:
- 7491 still reads 'the Game Master's drills T1-T11';
- 8807 still reads 'the luau-scripter runs them first'.
Decisions (798-799) and Build Order step 2 (6837) say the drills are T0-T14, and that the scripter runs only T0, T1, T3, T6 and T11.
   FIX: 7491: 'the Game Master's drills T0-T14 (T10's carry capture and T12 also run before step 5)'. 8807: 'Drills (Game Master; the luau-scripter runs T0, T1, T3, T6 and T11 first, in its verification)'.
11. [LOW] architecture.md:4766-4771 (UI Brief, M4 ShipwrightGui block): The round-2 insert split the PriceLabel row. The line `"🪙 50"; MinTextSize 14` now sits alone under the 'Options.OptionTemplate Size' line, and SelectedRing appears after it. A ui-designer could skip PriceLabel's MinTextSize 14 or read it as belonging to the Size note.
   FIX: Rewrite the block's tail:
```
    Options.OptionTemplate (additions)
      PriceLabel   TextLabel Pos (0,0) Size (1,0.26), ZIndex 3, BackgroundColor3 #23262A, BackgroundTransparency 0.2, Visible false   "🪙 50"; UITextSizeConstraint MinTextSize 14 (round 2)
      Check (resized, round 2)  Pos (0.6,0) Size (0.4,0.3)   (PriceLabel and Check never show together)
      SelectedRing Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border)
    Options.OptionTemplate Size: script-owned, UDim2.fromScale(1 / math.max(#rows, 4), 1) per tab (round 2); Options.UIListLayout stays Horizontal with Padding 0
```
12. [LOW] architecture.md:7000-7005 and 7122-7130 (chunk m4c), 7195-7208 (chunk m4d), 6826 step 1a expected string: m4c's new prompt count `assert(emptyHanded == 5, ...)` runs after steps 0-5 have already moved the Sloop into Workspace.TemplateBuild and patched it. A failure leaves a half-patched template. A re-run then stops at `RackBase present`, and the assert message says nothing about recovering from M4TemplateBackup. m4d, the world-builder's own verify, never checks WhenEmptyHanded, so only Test 6 does, and Test 6 has no chunk for it.
   FIX: Move the count into m4c's header asserts, before step 0: `local promptCount = 0; for _, d in sloop:GetDescendants() do if d:IsA("ProximityPrompt") and (d.Name == "HelmPrompt" or d.Name == "CannonPrompt") then promptCount += 1 end end; assert(promptCount == 5, "expected 1 HelmPrompt and 4 CannonPrompts before patching, found " .. promptCount)`. Keep step 6's loop without the assert. In m4d, count prompts named HelmPrompt or CannonPrompt with `GetAttribute("WhenEmptyHanded") == true` and print ` emptyHanded=%d`. Step 1a's expected line gains `emptyHanded=5`, and Test 6 uses the same chunk.
13. [LOW] architecture.md:8943-8945 (Part A step 12 layout read): 'Options holds 7 tiles' is ambiguous. Options also holds the invisible OptionTemplate (a TextButton) and the UIListLayout, so counting TextButtons gives 8, and the x-bound loop would also test the template, which sits outside the layout.
   FIX: Rewrite as: 'Options holds exactly 7 Visible TextButtons other than OptionTemplate, named HarborBlue, CoralRed, KelpGreen, SunGold, Mint, Plum and Midnight in LayoutOrder. For each of them: ...'

VERIFIED:
- Diffed the pre-round-2 document (scratchpad m4design/arch_c11.md, 9076 lines) against gamemaster/architecture.md (9468 lines): the diff is 1059 lines, and every round-2 change was read against the role it instructs.
- The line anchors cited by round 2 match the mirror: GuideView.luau:237 (SHIP_TARGETS), 1044-1047 (the buildSnapshot early return), 1601 (rebuild), 1543-1547 (applyCue Chain/Flow); HudController.client.luau:480-488 (the delayed hide); ShipwrightController.client.luau:484-490 (`rows`), 592-612 (onPlayerAttribute, wired through AttributeChanged at 639, so the new Doubloons, OwnedCosmetics and TreasureComplete branches need no new connection); BoardingService.luau:248-255 (updatePlayer's guard) and 273 (onHeartbeat); CannonService.luau:~156 (the SeatPart test); PlayerData.luau:614 (`value = migrate(value)`).
- PlayerSchema (mirror) returns deepFreeze({SCHEMA_VERSION, DEFAULTS, MIGRATIONS}) and requires nothing, so T0's `#MIGRATIONS` and a clone require both work.
- schema-guard.mjs: S1 takes the first `SCHEMA_VERSION\s*=\s*(\d+)`; S2 needs prev.version == version; S3's hasMigrationFrom matches `MIGRATIONS[1] = function(p: any): any`. With v2 against snapshot v1, the document's 'no S0-S3 finding' holds, and 'S2 cannot fire until the v2 baseline is recorded' is correct.
- Drill state chain under grant-time claiming, checked against as-built Main.devRejoin (leave awaits a release that writes _lock=nil, then Seed, then join) and PlayerData load (Newer returns a reconciled display copy before the lock check; DevSeedJson applies only when the store lacks the key):
- T3: claim D, value 100; the second Rejoin gives cargo=0;
- T7: 70 + GiveChest Small 50 = 120, banked=2, lastBankPops=1;
- T8: DevDayOffset 1 gives value 125 and streak 2; no re-offer after the Unsaved step;
- T9: offset 3 is a gap (100, streak 1); offset 0 gives no gift;
- T11: `dailyClaims:{}` clears the claim, so the gift is 100 again;
- T12: works;
- T13: MIGRATIONS[1] carries loginDay, so no gift;
- T14: Newer and Unsaved; publishWallet runs at load, so doubloons=999 shows, and canWrite is false, so the bank is refused.
All of these are self-consistent.
- TreasureTypes Ids Small/Captain/Gilded/Streak (Small = 50) match the GiveChest arguments. Rack Slot2 = ship-local (0,6,-18) is the middle of the aft row, as T12 says.
- Shipwright 7-tile arithmetic:
- width 1/7 × 0.48 × 844 = 57.9 px; height 0.26 × 0.69 × 390 = 70 px, 0.179 of the screen (≥ 0.12);
- the cycle-10 OptionTemplate UISizeConstraint of 44x44 is satisfied;
- tiles are named by row Id (ShipwrightController:489), so the Options.Mint, CoralRed and Midnight paths resolve;
- the M3 DisplayNames are short (Blue, Coral, Kelp, Gold, Sky, ...).
- dump-scripts.luau:23 excludes ServerStorage.AgentHelpers from the mirror, so leftover helpers only threaten the playtester's live script count, not the committed mirror or the gate.
- DevHooks Respawn refuses an aboard or seated player (Main isOccupied). This is why T11 needs the character on the pier: the scripter's run meets it at HarborSpawn z 232 without AgentControl.
- The chunks run as written:
- chunk m4c step 6 uses only in-scope variables;
- m4d's in-place fallback reads the same HullRoot-local values as the TemplateBuild path;
- m4s now asserts that step 1b has run;
- m4w flags unanchored isle parts;
- the LootModels build CFrame is now unambiguous (20 × i).
- Precedent: cycle 10's luau-scripter did run play-session drills D1-D8b (reports/cycle-010/luau-scripter-a.md:100-133), even though its agent contract says Edit only.

