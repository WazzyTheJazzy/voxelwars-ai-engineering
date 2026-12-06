=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 0, lens (c): publish safety and tests
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called: an offline review. The mirror equals Studio (155 scripts, digest 2423447168, live v757), and I re-proved that from the mirror's own manifest.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-publish-r0.md
Architecture: r3w1\design.md (the brief), the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), and r3w1\contract.md (the cross-file contract)
Task: Review the Wave 1 prep for publish safety and tests. Covers every write-order prefix with the switch off, the gate outputs, the digest chain, the apply plan, the rollback, Source sizes, StyLua and Selene, the C170 controls, the crit-aware pins, C55/C56/C58/C59/C65, and the harness loaders.
Scope: FULL for this lens.
- Read in full: the 4 new files (KnockbackHold 126, FallService 310, FeelFx 369, GameplayHarness 1715; 2,520 lines) and all 14 per-file diffs (+872 / -67 lines in modified files).
- Read around each hunk in the new Sources: Config's Polish and audio block; AudioEvents onDamage; CombatService Damage and attack; Interact hover, hold-to-break and Combat_Knockback; Main's harness boot; ClientMain; MetaHarness C55-C59 and its loaders; BotHarness log, C127 and Extend; TrainingHarness C68/C69 counts.
- 31 integration points checked.
- Re-run myself: StyLua --check and Selene on all 18 new Sources.
- Re-computed myself, read-only: the digest chain, the gate copies of S1-S18, and orig = mirror.
- Out of scope: physics feel, exploits and kid safety in depth (lenses a and b), and runtime behaviour (Studio stage).
Completeness: GAP. For the 14 modified files, I read only the hunks and their context, not every unchanged line. That covers Config 2800, BotHarness 3164, TrainingHarness 4877, MetaHarness 4904, Interact 1251 and Stance 647 lines. The unchanged lines are byte-identical to today's live Source: replaying orig plus the hunks gives new byte for byte (transport.json, every file true), and orig equals the mirror byte for byte (my own check). Every new file was read to its last line ("return <Module>").
Play session: not checked; no Studio call was made. Nothing was started or written.

FOREMAN FINDINGS: 0 received on the 24 real tree states (S0-S18, the S19 switch-on state, and the restore states R14-R17). Each one reads "MIRROR GATE PASSED", "totals: clean", "blocking 0", schema v4 b9bec3aff5c16421 unchanged. The remote-audit stats are identical in every state (handlers 28, callers 55, unresolved 1/1), so no remote was added. 2 findings exist only in the 2 injected control states.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau: FALSE POSITIVE.
  - Evidence: an injected control (integrate\gate.mjs:45-48 rewrites `local FallService = {}` as `local FallService={}` in a throwaway gate copy), and no written tree contains it.
  - It proves StyLua is live in the gate. No GATE-CLEAN is needed.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:309: FALSE POSITIVE.
  - Evidence: an injected control (integrate\gate.mjs:52 appends `print(undefinedControlGlobal)` in a throwaway gate copy). The copy exits 2 as intended, and no written tree contains it.
  - It proves Selene errors block. No GATE-CLEAN is needed.
- The integrate report ROOT\prep-report.md, which the task names as the gate summary, does not exist (checked 13:06 and 13:22). The judgement above is from ROOT\gate\*-output.txt and gate\results.json (see #2).

ISSUES: 8 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 6)

#1 [MEDIUM]: Write-order step 13 cannot run as written, and the workaround leaves a publishable, untested switch-on build in Studio
Location: contract.md section 4 step 13 and design.md "Write order" 13; ROOT\new\ReplicatedStorage\Shared\Config.luau:108-110 (GameplayRows), :714-715 (the switch row), :1318-1326 (the end of the Config table)   (mirror: ReplicatedStorage/Shared/Config.luau, new file lines)
Expected: the order says `Gameplay.Enabled = true` is the LAST write, "after C170 passes and tuning is done", and every state Aiden could publish behaves like v757.
Actual:
- C170 exists only with the switch on. GameplayHarness.Init returns at :1695-1696, Main inits FallService and gravity only with it on at boot, and tests.md #1 says the same.
- So the Game Master must write `Enabled = true` into Studio's Config before C170, tuning, the reruns and the computer-player test play.
- For that whole window, the place Aiden can Alt+P is an unproven Wave 1.
Impact:
- A publish in that window ships untuned knockback, live fall damage, gravity 115, and C124's 19 decor isles in reach.
- Aiden publishes on a "PASS" line, and C170 prints them mark by mark (memory: "Aiden publishes on 'gates passed'").
- The prefix design protects every state except the one in which most of the testing happens.
Fix: contract owner. Add a Studio-only preview of the master switch: a Studio session runs Wave 1 when a ReplicatedStorage attribute is true, and a live server never reads it.
- Then rewrite contract section 4 step 13:
  - For C170, tuning, the reruns and the test play, the Game Master sets `ReplicatedStorage:SetAttribute("GameplayPreview", true)` in Edit (no Source write).
  - After everything passes, the step-13 chunk writes the switch line and sets the attribute back to nil.
  - The clean-up and preflight confirm it is nil.
  - Its one-write rollback is clearing the attribute.
- The integrate step then reruns diffs, gates, chain and transport.
Current code (Config.luau:108-110):
```lua
export type GameplayRows = {
	Enabled: boolean,
	HitImmunity: number,
```
Replacement code:
```lua
export type GameplayRows = {
	Enabled: boolean,
	PreviewAttribute: string,
	HitImmunity: number,
```
Current code (Config.luau:714-715):
```lua
		Enabled = false, -- the master switch: the wave's last write
		HitImmunity = 0.5, -- seconds a victim ignores further melee hits, in place of HitInvulnerability (with Knockback)
```
Replacement code (the switch line stays unique, so chain.mjs's SWITCH_OLD still matches):
```lua
		Enabled = false, -- the master switch: the wave's last write
		-- Studio only: with this ReplicatedStorage attribute true, a Studio session runs as though
		-- Enabled were true (C170 and tuning before the last write). Live servers never read it.
		PreviewAttribute = "GameplayPreview",
		HitImmunity = 0.5, -- seconds a victim ignores further melee hits, in place of HitInvulnerability (with Knockback)
```
Current code (Config.luau:1318-1326):
```lua
	MinPlayersFor = function(modeMin: number): number
		if IS_STUDIO and ALLOW_SOLO_IN_STUDIO then
			return 1
		end
		return modeMin
	end,
}

-- Clip rows: layer, priority, fades, loop and mask (joint names) per clip.
```
Replacement code (StyLua-formatted with games/voxelwars/stylua.toml; it runs before the Polish block, so HitCrit and CritRow see the preview too):
```lua
	MinPlayersFor = function(modeMin: number): number
		if IS_STUDIO and ALLOW_SOLO_IN_STUDIO then
			return 1
		end
		return modeMin
	end,
}

-- Release 3 Wave 1 (contract.md section 4): Studio's preview of the master switch. Only a Studio
-- session reads the attribute, so a publish while it is set still ships the row as written.
if
	IS_STUDIO
	and game:GetService("ReplicatedStorage"):GetAttribute(Config.Gameplay.PreviewAttribute)
		== true
then
	Config.Gameplay.Enabled = true
end

-- Clip rows: layer, priority, fades, loop and mask (joint names) per clip.
```

#2 [MEDIUM]: The apply plan for new instances, Script/LocalScript writes and the destroy-based restore is not prepared, and the integrate report is missing
Location: ROOT\prep-report.md (absent); ROOT\integrate\transport.mjs:1-6 (its target is "the ph2b-apply transport (gen.mjs / lib.luau / replay.mjs)"); scratchpad\ph2b-apply\lib.luau:12, :146, :251, :323 (no create or destroy anywhere)
Expected: the plan's Workflow A step 4 makes Integrate deliver "the digest chain, the apply plan and the rollback". The contract's write order needs:
- 4 creates (W02-W05 at steps 2a-2c and 3);
- a Script write (W13 Main) and a LocalScript write (W14 ClientMain);
- a script count that moves 155 -> 159;
- 4 destroys for the full restore (U15-U18).
Actual:
- digest-chain.json carries the right data (op, parent, class, before/after, pre/post per write, the one-write rollback and the full restore; re-proved, see VERIFIED CORRECT).
- But the only writer the prep names cannot carry 6 of the 18 writes. ph2b-apply's L.build, L.state and L.replace refuse any class but ModuleScript (`if inst.ClassName ~= "ModuleScript"` at :146, :251, :323).
- `L.COUNT = 155` is fixed (:12), so the state check fails from write 2 on.
- It has no create and no destroy.
- No ROOT\apply writer, no generated calls, no offline replay of the calls, and no written APPLY PLAN section exist.
Impact:
- The Studio stage would hand-write creation, class handling and destroys at apply time, unreviewed, inside the DevPlayLock window.
- The chain would catch a wrong name, class or parent after the fact (every row is FullName|ClassName|#Source|djb2), but not prevent it.
Fix: luau-scripter (Integrate).
- Write ROOT\apply\lib.luau as a copy of ph2b-apply\lib.luau with the changes below.
- Generate its calls from digest-chain.json with a gen.mjs (counts and digests generated, never typed).
- Replay the calls offline so that they rebuild every new\ file byte for byte.
- Write prep-report.md with an APPLY PLAN section: claim, writes W01-W18 with their checks, release, the one-write rollback and the full restore U01-U18.
Replacement code (additions and changes to the copied lib; every TARGETS row gains `class`, and the four new ones gain `create = true`):
```lua
-- COUNTS[k] = digest-chain.json writes[k].post.count (COUNTS[0] = start.count), generated by gen.mjs.
L.COUNTS = __COUNTS__

-- In L.state, in place of the COUNT note and the per-target loop:
note(
	c == L.COUNTS[stage] and d == L.CHAIN[stage],
	"scripts=" .. c .. " digest=" .. d .. " want " .. L.COUNTS[stage] .. "/" .. L.CHAIN[stage]
)
for i, t in L.TARGETS do
	local inst, why = L.resolve(t.path)
	if t.create and i > stage then
		note(inst == nil, i .. " " .. t.name .. " absent before its create")
	elseif not inst then
		note(false, t.name .. " NOT UNIQUE " .. tostring(why))
	elseif inst.ClassName ~= t.class then
		note(false, t.name .. " CLASS " .. inst.ClassName .. " want " .. t.class)
	else
		local s = inst.Source
		local at = if i <= stage then "after" else "before"
		local w = t[at]
		note(
			#s == w[1] and L.djb2(s) == w[2] and L.lines(s) == w[3] and L.shape(s, t.last),
			i .. " " .. t.name .. "(" .. at .. ") " .. L.readback(inst)
		)
	end
end

-- In L.build and L.replace: `inst.ClassName ~= "ModuleScript"` becomes `inst.ClassName ~= t.class`, and
-- L.replace also refuses a target with t.create (a create goes through L.create).

-- A new ModuleScript: the whole reviewed Source, named, then parented last, checked against the chain.
function L.create(spec)
	local k = spec.k
	local t = L.TARGETS[k]
	local tag = "write " .. k .. " " .. spec.name .. ": "
	if not t or t.name ~= spec.name or not t.create then
		return false, tag .. "SPEC NAME MISMATCH, nothing written"
	end
	if L.CHAIN[k - 1] ~= spec.pre or L.CHAIN[k] ~= spec.post then
		return false, tag .. "SPEC VALUES MISMATCH, nothing written"
	end
	local st = L.staged[spec.name]
	if not st then
		return false, tag .. "nothing staged, nothing written"
	end
	for i = 1, spec.parts do
		if st[i] == nil then
			return false, tag .. "part " .. i .. " not staged, nothing written"
		end
	end
	local src = table.concat(st, "", 1, spec.parts)
	if #src ~= t.after[1] or L.djb2(src) ~= t.after[2] or L.lines(src) ~= t.after[3] or not L.shape(src, t.last) then
		return false, tag .. "ASSEMBLY MISMATCH " .. #src .. "/" .. L.djb2(src) .. ", nothing written"
	end
	if L.LOCK == nil then
		return false, tag .. "NO LOCK HELD, nothing written"
	end
	local okPre, preText = L.state(k - 1, L.LOCK)
	if not okPre then
		return false, tag .. "PRE STATE OFF, nothing written: " .. preText
	end
	local parent, why = L.resolve(table.move(t.path, 1, #t.path - 1, 1, {}))
	if not parent then
		return false, tag .. "PARENT NOT UNIQUE " .. tostring(why) .. ", nothing written"
	end
	if parent:FindFirstChild(t.name) then
		return false, tag .. "ALREADY EXISTS, nothing written"
	end
	local inst = Instance.new(t.class)
	inst.Name = t.name
	inst.Source = src
	inst.Parent = parent
	L.staged[spec.name] = nil
	local back = inst.Source
	local okBack = #back == t.after[1] and L.djb2(back) == t.after[2] and L.lines(back) == t.after[3]
	local okPost, postText, c, d = L.state(k, L.LOCK)
	local msg = tag .. "CREATED " .. inst:GetFullName() .. " (" .. inst.ClassName .. ") " .. L.readback(inst)
		.. " | place " .. c .. "/" .. d .. " | post " .. (if okPost then "ALL OK" else "OFF: " .. postText)
	L.last = msg
	return okBack and okPost and d == L.CHAIN[k], msg
end

-- The full restore's U15-U18: destroy one reviewed new ModuleScript, only from the chain's own pre state.
function L.destroy(spec)
	local tag = "undo " .. spec.undo .. " " .. spec.name .. ": "
	if L.LOCK == nil then
		return false, tag .. "NO LOCK HELD, nothing destroyed"
	end
	local c0, d0 = L.digest()
	if c0 ~= spec.pre[1] or d0 ~= spec.pre[2] then
		return false, tag .. "PRE " .. c0 .. "/" .. d0 .. " is not the chain's, nothing destroyed"
	end
	local inst, why = L.resolve(spec.path)
	if not inst then
		return false, tag .. "NOT UNIQUE " .. tostring(why) .. ", nothing destroyed"
	end
	local s = inst.Source
	if inst.ClassName ~= spec.class or #s ~= spec.bytes or L.djb2(s) ~= spec.hash then
		return false, tag .. "NOT THE REVIEWED MODULE, nothing destroyed"
	end
	inst:Destroy()
	local c, d = L.digest()
	return c == spec.post[1] and d == spec.post[2], tag .. "DESTROYED | place " .. c .. "/" .. d
end
```

#3 [LOW]: Main.server.luau has no final `return`
Location: ServerScriptService.Server.Main:263   (mirror: ServerScriptService/Server/Main.server.luau, new file line 263; integrate\check-output.txt "NOTE no final return")
Expected: the task's hard rule and contract rule 0.8 require a final `return`. ClientMain gained one (build-client #2).   Actual: the last line is the print.
Impact: none at run time; a convention gap the hard rule names.
Fix: luau-scripter (Movement). Append `return` after the last line: `print(string.format("[VoxelWars] Server ready with %d modes", #modes))` followed by a blank line and `return`, ending with LF. Do this before the integrate rerun, since it moves Main's bytes and the chain.

#4 [LOW]: The C124 isle rebuild, a precondition of step 13, is not in the write order
Location: contract.md section 4 (steps 9-13); ROOT\reports\build-movement.md #1 (HIGH, owner world-builder)
Expected: every write the wave needs appears in the order that the publish-safety argument covers.
Actual:
- build-movement #1 needs 19 Backdrop isles moved (art\world\arena-{bedwars,skywars,training}-placement.json, plus arena-isle-shapes.json reach.gravity set to 115).
- ServerStorage.ArenaDecor.<Mode> must then be rebuilt in Studio Edit before the switch goes on.
- Section 4 never lists this. Only integrate\tables.mjs's step-13 row text mentions it.
- It is outside the script digest chain: the mirror holds no LuaSourceContainer under ServerStorage.ArenaDecor.
Impact: without the rebuild, C124's Sets mark fails at gravity 115. The rerun catches it, so the risk is contained.
Fix: contract owner. Add this row to section 4: `| 12b | C124 isle rebuild (world-builder, Studio Edit, under DevPlayLock): the placement and "on" row moves, reach.gravity 115, make_town_art.py --arenas, world/90_arena_art_lib.luau | ServerStorage.ArenaDecor.<BedWars, SkyWars, Training> | Models (no script; the script digest is unchanged) |`.
- Note below the table that it is safe at every prefix (gaps only grow, and C124 passes at 196.2 too).
- Note that the one-write rollback does not undo it and needs not.

#5 [LOW]: "C65 unchanged" is no longer literally true
Location: contract.md 2.16 "Unchanged: C55, C56, C58, C59, C65", design.md "Unchanged"; ServerStorage.VoxelTest.TrainingHarness useHit / itemDrive / CHECKS.C65 (new file lines 912-939, 1057-1108, 1133-1152)
Expected: C65 keeps its meaning.
Actual:
- C65's item list and pass rule are unchanged.
- C65 now judges its hits through the crit-aware useHit.
- Its evidence gains "crits=n", but only on a crit. With the switch off, the evidence is byte-identical (row.crits stays nil).
- The meaning is kept; the contract's word "unchanged" is not.
Impact: a reader expects C65's code untouched and finds it changed.
Fix: contract owner. Replace the line with: "Unchanged: C55, C56, C58, C59, and C65's item list. C65 and C67 judge their hits through the crit-aware useHit and dummyDrive, and add crits= to the evidence only on a crit."

#6 [LOW]: The C59 risk names the wrong cause
Location: contract.md 2.16 "Risk to watch: C59", ROOT\reports\contract.md #3, ROOT\reports\tests.md #7; evidence StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:1062 and :1111
Expected: the risk note says what can move C59.
Actual:
- C59's blow never goes through CombatService or Combat_Knockback. CutsceneProbe sets `root.AssemblyLinearVelocity = C59_KNOCK` itself (`Vector3.new(38, 26, 0)`, :1062, :1111), so KnockbackHold never acts on it.
- Gravity 115 is the only Wave 1 change C59 sees, and its windows hold:
  - the jump's 0.55 s airtime is under C59_JUMP_READ_SECONDS 0.6;
  - a 3-stud drop takes 0.23 s, under SETTLE_SECONDS 0.45;
  - the knock's rise is 26^2 / 230 = 2.9 studs, over C59_MIN_RISE 1.
Impact: tuning attention goes to the wrong place.
Fix: contract owner. Replace the C59 risk bullet with: "C59 measures its own client-side blow (CutsceneProbe C59_KNOCK), not the held push; only gravity 115 reaches it, and its read windows (0.6 s, 0.45 s settle) cover a 0.55 s jump and a 0.23 s step-off. A failing rerun points at gravity timing, not the hold."

#7 [LOW]: SpawnSafe's Sky Wars and Training legs can pass vacuously
Location: ServerStorage.VoxelTest.GameplayHarness:1144-1153 (MARKS.SpawnSafe's pass)
Expected: each leg's "no fall damage" means "safe", not "fall damage is off there".
Actual:
- The control (Grace off) proves that damage can be seen on the Bed Wars lift only.
- The Fall mark is Bed Wars only.
- If Modes.SkyWars.FallDamage or Training.FallDamage were false, those legs would still pass and nothing in C170 would notice.
Impact: a wrong row passes C170.
Fix: luau-scripter (Tests). Require the two rows in the pass.
Current code:
```lua
	local pass = liftSafe(bed.lift)
		and bed.startFalls == 0
```
Replacement code:
```lua
	-- The Sky Wars and Training legs mean "safe" only while those modes really take fall damage.
	local rowsOn = Config.Modes.SkyWars.FallDamage == true and Config.Training.FallDamage == true
	local pass = rowsOn
		and liftSafe(bed.lift)
		and bed.startFalls == 0
```

#8 [LOW]: AudioHarness C107/C109 are missing from the Wave 1 reruns
Location: the plan's Verification 4, Wave 1; ROOT\reports\tests.md #2 (AudioHarness aFloor STRIP_Y = 24 cells over Training, with Config.Training.FallDamage = true)
Expected: every check whose ground changes is rerun with the switch on.
Actual: the list has C108 but not C107/C109. A step off the strip is now a 24-block fall: (24 - 3) x 5 = 105 damage.
Impact: a C107/C109 failure would first show up after publish, in a later cycle.
Fix: Game Master. Add "AudioHarness C107 and C109" to the Wave 1 reruns in the Studio stage's step 3.

KID SAFETY:
- Paid grants: no purchase code is added or changed. Every added line was scanned: no PromptPurchase, ProcessReceipt or grant.
- ProcessReceipt count: unchanged by this wave. No new assignment exists in any of the 18 files; exploit-lint is clean on every state.
- PolicyService: not applicable. Refills and guarantees are free chest loot rolled on the server; no paid random item or trading is added.
- Free text between players: none. Stance only reads `UserInputService:GetFocusedTextBox()` and the chat bar's IsFocused, to ignore typing. No text leaves the client, and no TextBox is created.
- Client-supplied amount/reward/position/outcome: none.
  - No client-to-server remote was added (remote-audit: 28 handlers and 55 callers in every state).
  - The two changed remotes are server-to-client: Combat_Knockback gains `hold`, and Combat_Hit gains `crit`.
  - Double-tap W sends the existing, validated `Move_Stance("Sprint")`.

VERIFIED CORRECT:
- Security:
  - CombatService decides kbOn, crit, H/V and SprintBonus from server state: the attacker's server-written Stance attribute and the FallService probe.
  - Interact applies KnockbackHold only to its own root, on `hold == true` and its own Knockback predicate.
  - `_Break`, `_RollLoot` and `FallService._Break` assert Config.IsStudio.
  - tKnockSweep asserts IsStudio, and BotHarness.invoke asserts Studio.
- Off path, every write-order prefix (switch off, read hunk by hunk):
  - W01 Config: the HitCrit/CritRow block is behind `gameplay.Enabled`. The new mode rows are read by no loop: I grepped for every walk over Config, Config.Modes rows and Config.Training, and found only the key loops over Config.Modes.
  - W02-W05 new modules: never required while the switch is off. Their module scope makes no instance and no connection (FeelFx makes one RaycastParams datatype).
  - W06 StanceService: EndSprint has no caller while the switch is off.
  - W07 CombatService:
    - kbOn is false, so immunity is HitInvulnerability, amount is damage, and the push is today's code.
    - Damage's 7th argument is nil, so the payload has no crit key.
    - The KnockbackHold require at module scope is side-effect free, and 2a precedes it.
  - W08 AudioEvents: the 4-argument FireClient is unchanged; the crit branch is unreachable.
  - W09 AudioCombat: CritRow is nil and the predicate is false.
  - W10 Stance:
    - onDoubleTapKey returns at its first test.
    - readServerStance from Heartbeat is gated.
    - The always-connected attribute watch only stores serverStance, and is disconnected on each new character.
    - `lastSent` is state only.
  - W11 Interact: `hoverPoint` is state only; `mined` is gated; Combat_Knockback with no `hold` is today's velocity set.
  - W12 SkyWars:
    - refillOn is false, so no guarantee, no RefillsDone, no refill and today's scoreboard lines.
    - rollEntry draws the same pick, then the amount, as giveLoot did; only the Give calls move after the draws.
    - Training's 6-argument AddChest gives Island = false.
  - W13 Main: gravity and the FallService init are gated, and the place keeps 196.2.
  - W14 ClientMain: the Config require has no new yield (Theme is already loaded); FeelFx is gated.
  - W15-W18 harness pins:
    - crit-free expectations are the same floats (x 1);
    - C65/C67/C108/C02/C04 evidence strings are byte-identical with no crit;
    - TrainingHarness invulnerableWait() is 0.50 with the switch off, the old constant;
    - all 4 callers of damageSince that take one value still get the total.
- Gates: I re-proved results.json against the copies.
  - Every gate copy S1-S18 holds exactly new\ for writes 1..k and orig\ (or nothing) for the rest: 0 files off-plan.
  - Every state passes, as listed under FOREMAN FINDINGS.
  - The 2 injected controls behave (F1 reported, L1 blocks with exit 2).
- Digest chain (re-computed read-only with integrate\lib.mjs; the djb2 row method is the one PH-2b proved live):
  - The manifest gives 155 / 2423447168 with 0 rows differing from files, and orig\ = mirror for all 14 modified files.
  - None of the 4 new names exists in the mirror.
  - Every writes[k].post digest re-computes.
  - The end state is 159 / 441666444. The switch-on state is 159 / 1003426324 (Config 90768 / 1034636550 / 2800).
  - The one-write rollback lands on the W18 state.
  - The full restore (14 orig\ back in reverse order, then 4 destroys, newest first) ends at 155 / 2423447168. Its states equal the prefixes S17..S5, and R14-R17 are gated PASS.
- Write order: every dependency comes before its user:
  - KnockbackHold (2a) before CombatService (5) and Interact (7);
  - EndSprint (4) before its caller (5);
  - SetAirProbe (5) before FallService.Init (10);
  - OnMining (7) before FeelFx (11);
  - GameplayHarness (3) before its loader (12).
  - The restore keeps that order in reverse.
- Sizes: the largest Source is TrainingHarness at 161,407 bytes / 159,187 chars, then MetaHarness at 158,612 / 157,873. All 18 are under 200,000.
- Format: all 18 have `--!strict` on line 1, no CR, no BOM and a final LF. All except Main end in a return (#3).
- StyLua and Selene: StyLua 2.5.2 `--check` with games/voxelwars/stylua.toml is clean on all 18 (re-run by me from pipeline\vendor). Selene 0.29.0 with games/voxelwars/selene.toml gives 0 errors, 0 warnings and 0 parse errors (re-run by me).
- Transport text: the hunks and parts survive the ASCII transcoding with no `]==]` (transport.json, all true); see #2 for the writer itself.
- C170 controls (static): each is a runtime override and is switched back in a pcall'd finally step. runMark ends in restoreAll, and the Gravity control restores the gravity it read. A mark counts only with `pass and controlFailed`, and a mark error counts as not passed.
  - KnockBot / KnockPlayer / SprintHit: `_Break("Knockback")` gives today's push (about 1 stud, B1) and no EndSprint, so travel falls outside the band and the stance stays Sprint.
  - Crit: `_Break("Crit")` makes no hit a crit.
  - Fall: `_Break("Fall")` deals no damage.
  - SpawnSafe: `_Break("Grace")` with a lift of SafeBlocks + 2 = 5 blocks deals 10.
  - Gravity: 196.2 gives a 0.42 s airtime, outside 0.5-0.6.
  - Refill: `Data.NoRefill` means no refill by 13.5 s, so the second open fails.
  - The real paths use APIs that exist: StanceService.Request, TrainingService.StartArena, Match:StandOn / WorldAt / GetTeam, BotService.Acquire / SetCommand / TemplateReady, MatchService.Start merging opts.Data in Studio, Participant.Name / AllCharacters, and Config.Match.TickInterval.
- Pins keep their meaning:
  - Each pin multiplies the expected damage only on a hit the server flagged crit.
  - Damage applies armour to the multiplied amount with no rounding, so the expectation is exact.
  - A wrongly flagged or wrongly multiplied hit still fails.
  - MELEE_DEALT 18 is post-armour, and 27 is 45 x 0.6.
- C55, C56, C58 and C59 are untouched: the MetaHarness diff is the header plus the loader. C56's pins read the top-level rows, which are unchanged. With the switch on, the smallest-gap test sees 0.50 >= 0.42, and MetaHarness's INVULNERABLE_WAIT 0.6 stays above HitImmunity.
- Loaders: MetaHarness's FeelHarness block is untouched. The GameplayHarness block has FeelHarness's shape and comes after LootHarness. GameplayHarness.Init calls BotHarness.Extend as FeelHarness does. The names t170Mark, tKnockSweep, C170 and GameplayMarks collide with nothing in the mirror.
- Not confirmed (Studio stage):
  - Whether the Knockback controls really fail at gravity 115. The B1 "about 1 stud" was seen at 196.2, and airtime doubles at 115. Shown by t170Mark KnockBot and KnockPlayer: control travel under 6.
  - C59, C56 and C58 at gravity 115 with the hold, shown by the MetaHarness C54-C62 rerun.
  - TrainingHarness dummies sliding after standAt during a hold (build-combat #2), shown by the C63-C103 rerun.
  - C124, until the isle rebuild (#4).
  - C107/C109 on the strip (#8).

WAITING ON AIDEN:
- None. The publish itself stays Aiden's Alt+P, as planned. #1 exists so that a press during testing ships the switch off.

FIX ORDER:
1. #1 and #3 (both change Source bytes).
2. #7 (GameplayHarness).
3. The integrate rerun: diffs, StyLua and Selene, every prefix's gate, the chain, the transport.
4. #2, on the rerun's chain: the writer, its calls and replay, and prep-report.md.
5. The contract and plan text: #4, #5, #6, #8.

VERDICT: NEEDS FIXES
