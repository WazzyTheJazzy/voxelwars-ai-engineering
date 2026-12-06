=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 0, lens (a) correctness, physics and lifecycle
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), read only; no Studio call was made (the mirror equals Studio: 155 scripts, digest 2423447168, live v757)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-correctness-r0.md
Architecture: r3w1\design.md, plus the plan's "Wave 1: the fight and the fall" (published-i-am-testing-rippling-moon.md) and r3w1\contract.md
Task: Review the Wave 1 prep (ROOT\new, ROOT\diffs, the contract, the gate states) through one lens: correctness, physics and lifecycle.
Scope: MEDIUM (the task's HIGH: physics, a new service, a new shared module, tests). 6 files read in full (KnockbackHold 125, FallService 309, FeelFx 368, GameplayHarness 1714, CombatService 528, SkyWars 475 = 3,519 lines). The other 12 changed files were read through every hunk of ROOT\diffs, with each changed function read to its end in ROOT\new. 16 integration points checked in the mirror: MatchService Start, SpawnPlayer/"Spawned", HandleDeath/GetKiller, ListMatches, endIfNoRealPlayers and FormatTime; MatchEvents Fire and Connect; Participant helpers; CharacterRig.FeetY; Kit.Cage/StandOn; Training's AddChest and Released; Brains/SkyWars Looted/LootTries; the Idle command and BotNav.Stop; BowFlight's own gravity; Items kinds against IslandLoot; every client listener of Combat_Knockback and Combat_Hit. Out of scope: exploits and kid safety (lens b), prefix publish safety (lens c), visuals.
Completeness: GAP: the unchanged regions of the 12 modified files were not reread. Each diff shows those regions byte-identical to the mirror, and integrate\check-output.txt shows orig==mirror for every one. Every new file was read to its last line ("return <Module>"), and its line count matches integrate\check-output.txt.
Play session: not checked; no Studio call was made (offline task)

FOREMAN FINDINGS: 2 received (1 blocking), both on the integrator's seeded control copies. S0-S19 and R14-R17: 0 findings, MIRROR GATE PASSED in every state (gate\results.json). r3w1\prep-report.md did not exist at review time, so I judged from gate\*-output.txt directly.
- F1 gate\CTL-F1\src-mirror\ServerScriptService\Server\Services\FallService.luau (CTL-F1) — FALSE POSITIVE for the reviewed tree. This is the integrator's planted control: `local FallService={}` exists only in gate\CTL-F1. ROOT\new\...\FallService.luau:68 reads `local FallService = {}`, and StyLua 2.5.2 --check passes on all 18 new files (I ran it again). No GATE-CLEAN is needed: S19, the full apply, passes.
- L1 gate\CTL-L1\src-mirror\ServerScriptService\Server\Services\FallService.luau:309 (CTL-L1) — FALSE POSITIVE for the reviewed tree. The planted `print(undefinedControlGlobal)` exists only in gate\CTL-L1. ROOT\new FallService has 308 lines plus the final LF and ends `return FallService`. Selene 0.29.0 reports 0 errors and 0 warnings on all 18 files (I ran it again, and a live control reported 1 error and 1 warning). No GATE-CLEAN is needed: S19 passes.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: FallService finds the floor with one ray at the root's middle, so a body on a block's edge reads as airborne
Location: ServerScriptService.Server.Services.FallService, sample(), lines 133-141, plus a new local above line 119 (mirror: new file ServerScriptService/Server/Services/FallService.luau:119-141). Config row: ReplicatedStorage.Shared.Config, Gameplay.Fall and FallRows.
Expected: grounded when the body stands on a floor (contract 2.11: "Grounded when the ray hits and feet - hitY <= GroundStuds"); a landing resets the peak where it happens; damage comes from the drop the body really made.
Actual: one downward ray from (root.X, feet + RayUpStuds, root.Z). A body can stand with its middle past a block's edge. Stance.luau's own edge guard allows EdgeProbeRadius 0.4 past the edge while crouched, with the note "less than the root's half depth, 0.5", and an uncrouched body goes further. That middle ray then misses the block, or meets a floor more than GroundStuds lower. The track stays Airborne, and PeakY keeps the last real standing height.
Impact: three wrong outcomes, all with the switch on.
  (a) A landing on a block's edge deals nothing at impact. The damage lands later, when the body steps onto the block's middle.
  (b) Two drops joined by an edge stand add up into one fall. Example: 3 blocks onto an edge, then 2 more. Each drop alone deals 0, but the sum is 5 blocks: floor(5 - 3 + 0.05) x 5 = 10 false damage. Crouch-bridging at edges is this game's core move, so the case is common.
  (c) While "airborne" at an edge, PeakY - FeetY can stay >= MinDrop after a hop. Any downward jitter in the replicated Y past MinFallSpeed then makes a standing hit a crit.
  The C170 marks place bodies at cell middles, so none of them sees this.
Fix: Contract owner adds one row, `Fall.FootprintStuds`. Movement owner then replaces the single ray with a five-point footprint (the centre, and FootprintStuds out along X and Z) that takes the highest top it meets, the same shape as Stance.luau's hasFloor. Below, I applied the replacement to a scratch copy: StyLua --check exits 0 and Selene reports 0 errors and 0 warnings.
Current code (FallService.luau 133-141):
```lua
	local rows = GAMEPLAY.Fall
	local position = root.Position
	local result = workspace:Raycast(
		Vector3.new(position.X, feet + rows.RayUpStuds, position.Z),
		Vector3.new(0, -(rows.RayUpStuds + rows.RayDownStuds), 0),
		params
	)
	local floorY = if result then result.Position.Y else nil
	local grounded = floorY ~= nil and feet - floorY <= rows.GroundStuds
```
Replacement code (paste as-is):
```lua
	local rows = GAMEPLAY.Fall
	local position = root.Position
	local floorY = floorUnder(position, feet, rows, params)
	local grounded = floorY ~= nil and feet - floorY <= rows.GroundStuds
```
New block, inserted directly above the line `-- One participant's sample. Returns without a track when the body cannot be read.` (line 119):
```lua
-- The centre and four points Fall.FootprintStuds out along X and Z: a body on a block's edge still has its floor.
local FOOTPRINT = { Vector3.zero, Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }

-- The highest floor top under the body's footprint, from RayUpStuds over the feet to RayDownStuds under them, or nil.
local function floorUnder(
	position: Vector3,
	feet: number,
	rows: Config.FallRows,
	params: RaycastParams
): number?
	local down = Vector3.new(0, -(rows.RayUpStuds + rows.RayDownStuds), 0)
	local best: number? = nil
	for _, offset in FOOTPRINT do
		local origin = Vector3.new(position.X, feet + rows.RayUpStuds, position.Z)
			+ offset * rows.FootprintStuds
		local result = workspace:Raycast(origin, down, params)
		if result and (best == nil or result.Position.Y > best) then
			best = result.Position.Y
		end
	end
	return best
end
```
Header lines 10-12, current:
```lua
	  Floor    one ray down from Fall.RayUpStuds over the feet (CharacterRig.FeetY), Fall.RayDownStuds below them, past
	           every character and through anything that does not collide. Grounded: the ray hits within
	           Fall.GroundStuds of the feet.
```
Header replacement:
```lua
	  Floor    five rays down from Fall.RayUpStuds over the feet (CharacterRig.FeetY) to Fall.RayDownStuds below them, at
	           the root's middle and Fall.FootprintStuds out along X and Z, past every character and through anything that
	           does not collide; the highest top counts. Grounded: that top is within Fall.GroundStuds of the feet.
```
Config (Contract owner), in `export type FallRows`, after `GroundStuds: number,`:
```lua
	FootprintStuds: number,
```
In `Gameplay.Fall`, after the `GroundStuds = 0.6, ...` row:
```lua
			FootprintStuds = 0.8, -- the floor rays also start this far out along X and Z (inside the hitbox's 0.9)
```
Why 0.8: it stays inside Character.Rig.Hitbox's half width (1.8 / 2 = 0.9), so a probe never stands outside the body. A probe that starts inside an adjacent wall block passes through it, because rays ignore the part they start in, and meets the same floor. Cost: 5 rays per participant per sample. The contract's 2.1 rows and 2.11 "Floor" text gain the row.
Verify in Studio (Server chunk, switch on): stand an idle bot with its root 0.4 studs past a block's edge and wait 0.2 s. `FallService.Debug(bot).airborne` must read false; today's prep reads true. Optional for the Tests owner: add an edge sub-step to the Fall mark (3 blocks onto an edge, then 2 more, expect 0 "fall" damage).

#2 [LOW]: The Fall mark's kill-credit half accepts any death credited to the player
Location: ServerStorage.VoxelTest.GameplayHarness, fallJudge, lines 897-907 (mirror: new file ServerStorage/VoxelTest/GameplayHarness.luau:897)
Expected: "Hit by the player, then dropped 25 blocks: its death credits the player". The death must be the lethal drop's fall hit.
Actual: the judge checks `death.killer == p` but never `r.lethal.falls`, so it cannot tell a fall kill from any other death in the window. Today the only realistic death there is the fall, because dropFrom re-places the bot in the frame of the hit. The mark should still prove its claim rather than rely on that timing.
Impact: a future change (a yield between hitBeside and dropFrom, or a void throw from the held push) could pass the mark with a void kill.
Fix: luau-scripter (Tests owner): replace fallJudge with the block below (StyLua --check clean). The control still fails, because under `_Break("Fall")` the lethal drop has no fall hit.
Current code:
```lua
local function fallJudge(r: Reading, p: Player): boolean
	local falls: { Reading } = r.seven.falls
	local first = falls[1]
	local death = r.death
	return #falls == 1
		and first.attacker == nil
		and math.abs(first.dealt - FALL_DROP_DAMAGE) <= DEALT_TOLERANCE
		and r.hit.ok
		and death ~= nil
		and death.killer == p
end
```
Replacement code (paste as-is):
```lua
local function fallJudge(r: Reading, p: Player): boolean
	local falls: { Reading } = r.seven.falls
	local first = falls[1]
	local lethal: { Reading } = r.lethal.falls
	local fatal = lethal[1]
	local death = r.death
	return #falls == 1
		and first.attacker == nil
		and math.abs(first.dealt - FALL_DROP_DAMAGE) <= DEALT_TOLERANCE
		and r.hit.ok
		and #lethal == 1
		and fatal.attacker == nil
		and death ~= nil
		and death.at >= fatal.at
		and death.killer == p
end
```

#3 [LOW]: Four places where the contract's text is behind code that is correct
Location: r3w1\contract.md 2.8, 2.10, 2.11 and 2.14 (contract owner), against FeelFx.blockLook, Stance.onDoubleTapKey, FallService.sample and SkyWars.Mode.Scoreboard
Expected: the contract fixes cross-file behaviour exactly.   Actual: four builders made the right call against the text.
  - 2.10 places the double tap "after its processed ... guards". The engine's movement binding can mark W as processed (gameProcessedEvent is true for input bound through ContextActionService), and then the double tap would never fire. Stance.luau:399-419 counts a processed press unless typing() (a focused TextBox, or the TextChatService chat bar's IsFocused). That still ignores chat typing.
  - 2.8: "or the part's colour when the row is missing" cannot be built. Neither OnMining nor Block_Changed carries a part to FeelFx. FeelFx.blockLook returns nil, so it draws nothing, for an id with no Blocks row. Every placeable block has a row.
  - 2.11: "every sample during SpawnGraceSeconds after Spawned". The code drops the track on Spawned and counts the grace from the life's first sample, at most one period later. The grace can only run longer.
  - 2.14: the "Refill in" line also requires `match.State == "Playing"`, so the Ended scoreboard never counts down to a refill that cannot come.
Impact: none at run time. A later fixer who "restores" the contract's text would break double-tap W.
Fix: contract owner. Amend 2.10 to read: "In onInputBegan, before its processed guard: a press counts unless hidden(), not alive(), or processed while a TextBox or the TextChatService chat bar has focus." Amend 2.8's colour line to read: "a block id with no Shared.Blocks row draws no chips or crumbs." Amend 2.11's third reset to read: "every sample during SpawnGraceSeconds from the life's first sample (Spawned drops the track)." Add `match.State == "Playing"` to 2.14's scoreboard conditions. No code change.

CARRIED (not this lens's finding, not counted above): build-movement.md #1 [HIGH] stands. At gravity 115, ArenaHarness's reach formula gives 13.13 studs flat (10.05 today; the sqrt(196.2 / 115) = 1.306 scaling checks out), and 19 Backdrop isles come into reach. That is world data (art/world/arena-*-placement.json, then a set rebuild in Studio Edit), not code in this prep. It gates step 13 (`Gameplay.Enabled = true`), not steps 1-12. The owner is world-builder, in the Studio stage.

KID SAFETY:
- Paid grants: no purchase code in the change set. grep of ROOT\new: no PurchaseFinished and no ProcessReceipt.
- ProcessReceipt count: unchanged; no file in the change set assigns it.
- PolicyService: not applicable. Wave 1 adds no paid random item and no trading; the Sky Wars guarantee and refills are free match loot.
- Free text between players: none added. The only TextBox reference is Stance.typing(), which reads GetFocusedTextBox to ignore chat typing.
- Client-supplied amount/reward/position/outcome: none. No new client-to-server remote or argument; double-tap W sends the existing validated Move_Stance("Sprint"). Lens b owns the deeper read.

VERIFIED CORRECT:
- Security (my lens only): no new OnServerEvent handler (the counts are unchanged in every modified file). Both new remote arguments go server to client, and each client reader narrows them: Interact `hold == true`; AudioCombat and FeelFx `crit == true` plus the Crit predicate.
- Knockback hold math: KnockbackHold.Apply follows contract 2.2 exactly. X/Z = old x KeepOld + kb, and Y = min(old.Y x KeepOld + kb.Y, kb.Y). NaN or infinite magnitudes are refused. One Plane LinearVelocity (World, X/Z axes, MaxForce) sits on its own Attachment, and `PlaneVelocity *= AirKeepPerSecond ^ dt` runs on each Heartbeat. At 30/26 and gravity 115, the hold carries 30 x (1 - 0.15^0.45) / ln(1/0.15) = 9.1 studs over the 0.45 s it lives, inside KnockBot's 6-11. The sprint value of 56 gives 16.9, inside 12-19 and 7.8 past walking. The rise is 26² / 230 = 2.94, inside 2-4.
- Hold removal on every path: landing after MinHold, MaxHold, Died, Destroying and Clear. A new Apply clears the old hold first. An already dead body keeps the push but gets no hold. holds[] is emptied as each hold ends, and every hold ends by MaxHoldSeconds even when the root is unparented without Destroy. All three connections are disconnected in Clear, the one exit.
- Wiring: CombatService.attack follows contract 2.4 in order. kbOn is read per hit; immunity is HitImmunity or HitInvulnerability; isCrit is pcall'd and false on error; the multiplier is applied before Damage, so armour applies after; sprinting is read before the hit. Bots get Apply, and players get FireClient(vector, true). EndSprint runs only after a sprint hit, and only where knockback applies. The off path is today's knockback() call, unchanged.
- Kill credit through GetKiller: FallService calls `CombatService.Damage(p, damage, nil, true, "fall")`, five arguments matching the seven-parameter signature. Damage writes lastHits only when `attacker and attacker ~= victim`, so a fall leaves the last hitter in place. MatchService.HandleDeath (mirror :878-907) calls GetKiller within KillCreditWindow 10, so a fall kill credits the hitter.
- Crit condition: Falling(p) requires a tracked, airborne body on the same character, `os.clock() - AirSince >= MinAirSeconds`, `Vy < -MinFallSpeed` (Vy from sample deltas) and `PeakY - FeetY >= MinDrop`. The Crit predicate stays in CombatService, as contracted. A teleport or grace reset sets AirSince = now, so no crit comes in the 0.1 s after one.
- Fall formula and rounding: `max(0, floor((PeakY - floorY) / BLOCK - SafeBlocks + Epsilon)) x PerBlock` gives 7 blocks -> 20, 25 -> 110, an exact 3-block cage drop -> 0, and 3.96 -> 5. Sampling misses the apex by at most 0.5 x 115 x 0.025² = 0.036 studs (0.012 block), inside Epsilon. floorY is the ray's hit Y, not the sampled feet. Damage gates: the Fall predicate, not broken.Fall, fallDamageOn (contract 6's exact lookup, with Training through Config.Training.FallDamage), `Released ~= false`, and damage > 0.
- FallService lifecycle: Init is idempotent and calls SetAirProbe first. The "Spawned" listener drops the track, and Participant.OnRemoving clears it. Any participant not seen in a tick (dead, lobby, match not Playing) loses its track, and with both features off the sampler clears every track. Landings are queued, then dealt only to a live body in a Playing match. Every listener runs in a pcall (MatchEvents.Fire, mirror :45-56). A long frame costs one sample, never a burst.
- Spawn heights: the Sky Wars cage floor is Kit.Cage dy 0 at cell y 3, 3 blocks over the island top -> 0 damage. Bed Wars and Duels drop 1 block from SpawnLift 3 -> 0. Grace runs 2 s from the first Playing sample, inside CageTime 5.
- Sky Wars guarantee and refill: off, rollLoot makes the original draw order (the roll count, then pick plus amount per roll), so today's RNG stream is unchanged. IslandLoot holds Sword rows (StoneSword, IronSword), Block rows (Wood, Cobble) and Armor rows (Chain, Iron), so every guarantee entry can be met. Training's chest passes 6 arguments, so it gets Island = false and no guarantee. Refills fire at most one per tick, each once and in order, only after Released, counted from StartedAt (the same clock as CageTime). Each refill resets Opened, the prompt, the tint (through Mode.TintChest, so C84's patch applies), bot Looted and LootTries, the title and the event. Kit.Gold exists.
- FeelFx pooling: `made` counts active plus free pieces. take() uses a parked part, then a new one under MaxParts, then the oldest piece in flight. park() destroys only above the cap. A part found destroyed with its folder is dropped from the count. With the switch off at run time, clearAll destroys every part and stops the step. The Heartbeat step exists only while pieces fly. Pieces are Anchored with CanCollide, CanQuery and CanTouch false, in workspace.FeelFxDebris (not under the camera). Init is idempotent; Block_Changed and Combat_Hit are connected only under Polish.
- Double-tap W: a second DoubleTapKey press within DoubleTapSeconds calls startSprint (which refuses while crouched) and clears the first. It is ignored while hidden, dead or typing. The Ctrl and crouch branches are unchanged.
- Sprint drop: readServerStance drops the local sprint only on the server's Sprint -> Walk while lastSent == Sprint. It runs on the attribute signal and again before each sendLatest, which closes the frame-order race. A Walk the client asked for itself never drops a re-tap.
- Connections: Stance's stanceWatch is disconnected and lastSent and serverStance are reset in onCharacter. KnockbackHold disconnects in Clear. FallService and FeelFx connect module-lifetime singletons once (Init latches). CombatService adds no per-player table. GameplayHarness releases every capture listener in withCapture and closes every session in restoreAll.
- Cross-system: every cross-file name matches contract 2.2-2.16: Apply, Clear, Held, EndSprint, SetAirProbe, Damage's 7th parameter, _Break (Knockback, Crit, Fall, Grace), OnMining (position, normal, blockId), FeelFx.Init, Falling, Debug, AddChest's 7th parameter, _RollLoot and "ChestsRefilled". Combat_Knockback has one client listener (Interact). Combat_Hit's 5th argument is ignored by AudioProbe's 4-field watch. BowFlight has its own Gravity constant, so arrows are unchanged at 115. Config rows exist for every key read, and HitCrit is built only when Config loads with crits on.
- Harness pins: damageSince's second result is truncated wherever one value is used (TrainingHarness :1051, :1053, :3702, :3727, :3917). useHit's (fault, crit) reaches both itemDrive callers. invulnerableWait() is 0.50 with the switch off, today's INVULNERABLE_WAIT.
- C170 controls fail first: KnockBot, KnockPlayer and SprintHit under _Break("Knockback") give today's braked throw and no EndSprint (Stance stays Sprint). Crit under _Break("Crit") gives no crit. Fall under _Break("Fall") gives no fall hit. SpawnSafe under _Break("Grace") lifts 5 blocks, deals 10 and counts as a fail. Gravity at 196.2 gives 0.42 s, outside 0.5-0.6. Refill with NoRefill gives 0 of 1 due refill and a failed second open. Harness bot-only matches use Source "harness", which endIfNoRealPlayers skips.
- Conventions: all 18 files have --!strict on line 1, LF only, no BOM and a final LF, and are under 200,000 characters (largest: TrainingHarness at 159,187). StyLua 2.5.2 --check exits 0 and Selene 0.29.0 reports 0/0, both run by me from T-Interactive/pipeline/vendor (the binaries lib/lint.mjs resolves) with games/voxelwars/stylua.toml and selene.toml.
- Not confirmed (a static read cannot see these; roblox-playtester or computer-player steps):
  1. KnockbackHold MinHoldSeconds 0.08 against FloorMaterial at take-off (build-combat #3). In C170 KnockBot, the evidence must show held=true and travel >= 6; if travel reads short, raise MinHoldSeconds as data.
  2. The client half of the sprint end (Stance.readServerStance) is not measured by SprintHit: the harness sets Sprint on the server, so the client is not sprinting locally. Computer-player step: sprint (Ctrl, or W W), land a hit on a bot, then keep holding W for 1 s. The character's Stance attribute must stay "Walk" and WalkSpeed 16.
  3. Double-tap W against the engine's processed flag. Client chunk: log InputBegan's processed flag for W; W W must sprint, and typing "ww" in chat must not.
  4. Crit flakiness from the replicated root on the server. In Crit evidence, falling=true must come within 0.3 s (tests #5).
  5. The C59 crouch/stand spread at held throws (contract 2.16).
  6. C67 "a knocked dummy did not walk home" and dummies thrown off the Training island at 9 studs instead of 1.
  7. AudioHarness's aFloor strip, 24 cells up in Training, now that Training has FallDamage (tests #2).
  8. The Gravity mark assumes the bot rig uses JumpHeight 4.3 with UseJumpPower false.
  9. A fall faster than TeleportStuds per sample (about 400 studs/s, or less on a slow server frame) reads as a teleport and deals less. That is rare and lenient.

WAITING ON AIDEN:
- None

FIX ORDER: #1's Config row (contract owner) first, then #1's FallService edit (Movement owner), which reads that row; then #2 (Tests owner) and #3 (contract owner), in any order. After #1, rerun integrate (StyLua, Selene, mirror-gate on every prefix); Config stays step 1 and FallService step 2b, so every prefix still behaves like v757.

VERDICT: NEEDS FIXES
