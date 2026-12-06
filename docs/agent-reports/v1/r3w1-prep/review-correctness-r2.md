=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 2, lens (a) correctness, physics and lifecycle
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Read only. I made no Studio call: the mirror equals Studio (155 scripts, digest 2423447168, live v757), and integrate-r2's read-only probe found the place at S0.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-correctness-r2.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall" (published-i-am-testing-rippling-moon.md) and r3w1\contract.md (685 lines, as amended in fix round 2)
Task: Review the Wave 1 prep (ROOT\new, ROOT\diffs, the contract, the gate states, prep-report.md) through one lens: correctness, physics and lifecycle. Round 2: check rounds 0 and 1, then look for new issues.
Scope: MEDIUM (the task's HIGH: physics, a new service, a new shared module, tests).
  - Read in full: FallService 332, KnockbackHold 125, FeelFx 368, SkyWars 475 and GameplayHarness 1714. That is 3,014 lines.
  - The other 13 files: every hunk in ROOT\diffs, with each changed function read to its end in ROOT\new. These are Config (the Gameplay rows, the types, the preview and the HitCrit block), CombatService (Damage, GetKiller, SetAirProbe, heldKnockback, isSprinting, endSprint, isCrit, attack, _Break), StanceService, AudioEvents, AudioCombat, Stance, Interact, Main, ClientMain and the four harness pins.
  - 17 integration points checked in the mirror:
    - CharacterRig: FeetY, Build (only the Torso collides) and the rig rows (Torso at 2.25-4.5 studs over the feet);
    - Kit.Cage and Kit.Island (the cage headroom);
    - MatchService: HandleDeath, GetKiller's use, FormatTime (clamps at 0), ListMatches, Start, the Match methods the harness calls, and the Tick and scoreboard loops;
    - CharacterService.TakeDeathCause;
    - MatchEvents.Fire (a pcall for each listener);
    - Bot.Brain (always a table);
    - BedWars.Build (what stands near a team spawn);
    - StanceService: Request, the Died handler and SetDrawing;
    - every reader of workspace.Gravity (BowFlight has its own row);
    - BotService, TrainingService.StartArena, Grid.ToCell, the Meta remote gaps and Config.Bots.Harness.
  - Out of scope: exploits and kid safety in depth (lens b), the publish safety of each prefix (lens c), visuals.
Completeness: GAP. I did not reread the unchanged regions of the 13 modified files. Each diff shows those regions byte-identical to the mirror, and `cmp` finds gate\S18 equal to ROOT\new for all 18 files. Every file read in full ends with its `return <Module>`, and its line count matches integrate-r2 (the manifest counts one more line in each, the final LF).
Play session: none checked. I made no Studio call (the task is offline).

FOREMAN FINDINGS: 2 received (1 blocking), both on the integrator's planted control copies. S0-S19 and R14-R17 have 0 findings: MIRROR GATE PASSED in every state (gate\S*-output.txt, gate\R*-output.txt; schema v4 b9bec3aff5c16421 unchanged).
- F1 gate\CTL-F1\src-mirror\ServerScriptService\Server\Services\FallService.luau (CTL-F1): FALSE POSITIVE for the reviewed tree.
  - This is the planted formatting control. Its FallService equals ROOT\new's apart from whitespace (diff with whitespace removed: none).
  - StyLua 2.5.2 `--check` passes all 18 ROOT\new files: I ran it, exit 0, and a live control exited 1.
  - No GATE-CLEAN is needed: gate\S18 and gate\S19 FallService are byte-identical to ROOT\new's, and both states pass.
- L1 gate\CTL-L1\src-mirror\ServerScriptService\Server\Services\FallService.luau:332 (CTL-L1): FALSE POSITIVE for the reviewed tree.
  - `print(undefinedControlGlobal)` exists only in the control copy; it is the one line diff finds against ROOT\new. ROOT\new FallService.luau:332 is `return FallService`.
  - Selene 0.29.0 on a scratch copy of ROOT\new: 0 errors, 0 warnings, 0 parse errors. A live control in the same run reported 1 error.
  - No GATE-CLEAN is needed: the tree that would be applied (S19) passes.

EARLIER ISSUES (review-correctness-r0.md and -r1.md):
- r1 #1 [HIGH], FallService reads a missing `Fall.FootprintStuds`: FIXED.
  - Config.luau:82 has `FootprintStuds: number,` in `export type FallRows`, and Config.luau:756 has `FootprintStuds = 0.8`. Both match contract 2.1.
  - Every Gameplay row FallService reads (12, from rows.* and GAMEPLAY.*) now exists in Config with its type.
- r1 #2 [MEDIUM], side floor rays started inside a wall block: FIXED.
  - floorUnder (FallService.luau:120-145) and the header (lines 10-13) are my round-1 replacement, verbatim. contract 2.11 "Floor" describes the same rule.
  - This also closes r0 #1, the one-ray floor.
- r1 #3 [LOW], fallJudge: NOT FIXED. GameplayHarness is byte-identical to rounds 0 and 1. It is carried as #1 below (r0 #2).
- r1 #4 [LOW], contract text behind correct code: NOT FIXED. Contract lines 303, 322, 368 and 466 still read as in round 1. It is carried as #2 below (r0 #3).

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: The Fall mark's kill-credit half still accepts any death credited to the player (r0 #2, r1 #3, not fixed)
Location: ServerStorage.VoxelTest.GameplayHarness, fallJudge, lines 897-907 (mirror: new file ServerStorage/VoxelTest/GameplayHarness.luau:897)
Expected: "Hit by the player, then dropped 25 blocks: its death credits the player". The death must come from the lethal drop's fall hit.
Actual: the judge checks `death.killer == p`, but never `r.lethal.falls`. Today dropFrom re-places the bot in the hit's own frame, so the only realistic death in that window is the fall. Still, the mark does not prove what it claims.
Impact: a future yield between hitBeside and dropFrom, or a void throw from the held push, would pass the mark with a void kill. The false pass is in Studio only; nothing changes for players.
Fix: luau-scripter (Tests owner): replace fallJudge with the block below. I applied it to a scratch copy: StyLua `--check` exits 0, and Selene reports 0 errors and 0 warnings.
  - The control still fails: under `_Break("Fall")` the lethal drop makes no fall hit.
  - This moves W05 and every digest from S5 on, so integrate reruns after it. Batch it with the next Tests-owner write.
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

#2 [LOW]: The contract text is still behind code that is correct (r0 #3, r1 #4, not fixed), plus one singular comment
Location: r3w1\contract.md lines 303 (2.8), 322 (2.10), 368 (2.11) and 466 (2.14), owned by the contract owner. Also ReplicatedStorage.Shared.Config:753 (fix-contract-r2 #5).
Expected: the contract fixes cross-file behaviour exactly.
Actual: the builders made the right call against the text in four places:
  - 2.10 puts double-tap W after the processed guard. The engine's movement binding can mark W as processed, so Stance.luau:398-419 counts a processed press unless typing().
  - 2.8 falls back to "the part's colour". No part reaches FeelFx, so it cannot. FeelFx.blockLook draws nothing for an id with no row.
  - 2.11 resets on "every sample during SpawnGraceSeconds after Spawned". The code counts the grace from the life's first sample.
  - 2.14's "Refill in" line also requires `match.State == "Playing"` (SkyWars.luau:464).
Impact: none at run time. A later fixer who "restores" the contract's text would break double-tap W.
Fix: contract owner. No code change. Replace these four lines exactly:
  - Line 303: "**Colour:** block chips use `Blocks[blockId].Color` (Shared.Blocks), or the part's colour when the row is missing." becomes "**Colour:** block chips use the Color, Material and Transparency of `Blocks[blockId]` (Shared.Blocks). A block id with no Shared.Blocks row draws no chips or crumbs."
  - Line 322: "- In `onInputBegan`, after its `processed`, `hidden()` and `alive()` guards, so chat typing is ignored." becomes "- In `onInputBegan`, before its `processed` guard. A press counts unless `hidden()`, not `alive()`, or processed while a TextBox or the TextChatService chat bar has focus. The engine's movement binding can mark W as processed, and chat typing is still ignored."
  - Line 368: "- every sample during `SpawnGraceSeconds` after Spawned." becomes "- every sample during `SpawnGraceSeconds` from the life's first sample (Spawned drops the track, so the next sample starts it)."
  - Line 466: "While the Refill predicate holds, `NoRefill ~= true`, `Released` and a time remains, add one line" becomes "While the Refill predicate holds, `NoRefill ~= true`, `Released`, `match.State == "Playing"` and a time remains, add one line". The rest of the line is unchanged.
  - Optional: Config.luau:753's comment "-- the floor ray starts this far above the feet" becomes "-- the floor rays start this far above the feet". This moves W01 and every digest, so leave it for the next real Config write, never 13b.
  - Config.luau:756's comment (fix-contract-r2 #2): no change. It is correct as written.

#3 [LOW]: FallService's plus-shaped footprint misreads two edge cases, both as under-counts (fix-movement-r2 #1, judged)
Location: ServerScriptService.Server.Services.FallService, floorUnder lines 120-145 and sample lines 163-164 (mirror: new file ServerScriptService/Server/Services/FallService.luau:137)
Expected: a body is grounded only on a floor it stands on (contract 2.11), and a landing deals `(blocks - SafeBlocks) x PerBlock` from the real peak to the real floor.
Actual: the side rays look 0.8 studs out along world X and Z. The rig collides only through its Torso, which is 0.375 studs deep from the middle (Config.Character.Rig), so a side ray can see a top the body is not standing on:
  - (a) Slow walk-off (fix-movement-r2 #1). The middle is past an edge and the feet are up to RayUpStuds (1) under the ledge top. The level ray at feet + 1 still passes over the ledge, so the side ray reads its top. `feet - top` is negative, so the body reads as grounded, and PeakY starts up to 1 stud low.
  - (b) Falling past a ledge from above (new this round). Take a body falling 0.5-0.8 studs off a ledge along its narrow axis, which it does not touch.
    - While its feet pass from 1 under to 0.6 over the ledge top, the side ray reads that top and the sample turns grounded.
    - land() deals the peak-to-ledge part, and PeakY starts over. The rest of the fall is dealt on its own, with SafeBlocks taken off again.
    - So it under-counts by up to SafeBlocks x PerBlock (15), and AirSince restarts, so a crit in that window is lost.
  - Neither case can over-count: the false top is always above the real floor. A death is never added, and nothing is exploitable (the server takes no client value).
  - C170 is not affected.
    - The Fall mark drops in a Bed Wars spawn's open column. BedWars.Build puts the bed 2 blocks behind the spawn and the generators further off, so no top stands within 0.8 studs.
    - KnockBot, KnockPlayer and SprintHit throw along an open Duels lane.
Impact: in rare geometry (a slow step off an edge, or a fall down the face of a stepped tower within 0.8 studs of a lip), a player takes up to one PerBlock (a) or up to 15 (b) less fall damage than the design says.
Fix: luau-scripter (Movement owner): no code change in Wave 1. A code change would need a new Fall row through the contract owner, and would move W01, W03 and every digest after them, for a rare under-count. Instead, add these two probes to step 13a's list (Server chunk, preview on, Bed Wars harness match, an idle bot, read the "Damage" events):
  1. Build a 7-block tower beside the bot's spawn column. Pin the bot facing the tower, with its middle 0.6 studs past the tower's top edge and its feet level with the top, and release it at rest. Its 0.5-stud-deep root then misses the top, so it falls, while the 0.8 side ray is still over the tower. Expect one "fall" hit of 20. Today's code can read 15.
  2. Build a 6-block column beside the spawn column. Pin the bot facing the column, with its middle 0.6 studs off the column's face (the Torso stays 0.225 studs clear) and its feet 12 blocks over the floor, and release it. Expect one "fall" hit of (12 - 3) x 5 = 45. Today's code gives two hits of about 15 each (a false landing on the column's top, then the rest).
  If either probe shows the under-count, file it against FallService for a later wave. The fix would count a side hit only while the body is not falling, for example while `(track.FeetY - feet) / dt <= Fall.GroundStuds / Fall.SampleSeconds`.

CARRIED (other lenses or owners, not counted above):
- build-movement #1 [HIGH] stands. At gravity 115, C124's reach is 13.13 studs flat (10.05 today), and 19 Backdrop isles come into reach. That is world data and the C124 isle rebuild in the Studio stage (review-publish-r0 #4, r1 #6). It gates step 13, not steps 1-12.
- review-publish-r1 #2 (integrate-r2 #1): Main.server.luau has no final `return`, and nor has the live orig. That is lens c's issue; no run-time effect.
- review-publish-r1 #3: SpawnSafe's Sky Wars and Training legs do not check that their FallDamage rows are true. Today the rows are true (Config.luau:1134 and 790), so the mark measures what it claims. That is lens c's issue.
- review-security-r0 #1-#3: lens b, which passed. On #2 (one fault aborts the whole tick), integrate-r2 #4 asks me to judge.
  - I found no throwing call on FallService's sample path. Participant.Character, Root, CharacterRig.FeetY and the raycasts are nil-safe, and MatchEvents.Fire pcalls every listener.
  - Its effect would be a lost tick, which is no correctness defect in my lens. Lens b's per-sample pcall is fine to apply with any later FallService write.

KID SAFETY:
- Paid grants: none in the change set. A grep of ROOT\new finds no PurchaseFinished and no ProcessReceipt.
- ProcessReceipt count: unchanged. No file in the change set assigns it.
- PolicyService: not applicable. Wave 1 adds no paid random item and no trading; the Sky Wars guarantee and refills are free match loot.
- Free text between players: none added. The only TextBox reference is Stance.typing(), which reads GetFocusedTextBox and the chat bar's IsFocused to ignore chat typing.
- Client-supplied amount/reward/position/outcome: none.
  - There is no new client-to-server remote or argument. Double-tap W sends the existing validated Move_Stance("Sprint").
  - Combat_Knockback's `hold` and Combat_Hit's `crit` go server to client only, and each client reader narrows them with `== true`.

VERIFIED CORRECT:
- Security (my lens only): no new OnServerEvent handler. Both new remote arguments go server to client.
- Knockback hold (KnockbackHold.Apply):
  - X/Z = old x KeepOld + kb, and Y = min(old.Y x KeepOld + kb.Y, kb.Y). A NaN or infinite kb is refused. One Plane LinearVelocity (World, X/Z axes, MaxForce) sits on its own Attachment, and `PlaneVelocity *= AirKeepPerSecond ^ dt` runs on each Heartbeat.
  - At 30/26 and gravity 115 the hold lives 0.45 s and carries 30 x (1 - 0.15^0.45) / ln(1/0.15) = 9.1 studs, inside 6-11. Sprinting at 56 carries 16.9, inside 12-19. The rise is 26^2 / 230 = 2.94, inside 2-4.
  - It ends on landing after MinHoldSeconds, at MaxHoldSeconds, on Died, on Destroying and on Clear, and a new Apply clears the old hold first. Clear disconnects all three connections and empties holds[]. A dead body gets the push but no hold.
  - HitImmunity 0.5 is longer than MaxHold 0.45, so two melee holds never overlap on one victim.
- CombatService.attack follows contract 2.4 in order:
  - kbOn is read per hit, and immunity is HitImmunity or HitInvulnerability.
  - The crit is pcall'd, and false with no probe or an error. The multiplier is applied before Damage, so armour applies after it.
  - `sprinting` is read before the hit. Bots get Apply; players get FireClient(vector, true). EndSprint runs only after a sprint hit where knockback applies, and the off path is today's code.
  - A hit that kills: a bot gets no hold (Health <= 0 in Apply), and CharacterService anchors the dead root.
- Kill credit through GetKiller:
  - FallService calls `Damage(p, damage, nil, true, "fall")`, and Damage writes lastHits only when `attacker and attacker ~= victim`.
  - The death runs HandleDeath, then TakeDeathCause ("damage"), then GetKiller inside KillCreditWindow 10, then AddKill for the hitter (mirror MatchService.luau:878-906).
- FallService sampling, peak, landing, grace and teleport:
  - Vy comes from sample deltas. PeakY is the highest feet while airborne, starting from the last standing feet. AirSince is the last standing sample.
  - The grace runs SpawnGraceSeconds from a life's first sample. A move of more than TeleportStuds resets the track (400 studs/s at 20 Hz; a 25-block fall lands at 131).
  - The landing uses the rays' floor top. A long frame costs one sample, never a burst. Landings are dealt after the walk, and only to a live body in a Playing match.
  - Tracks are cleared by Spawned, by OnRemoving, for anyone a tick did not sample, and all at once when both features are off. Init is idempotent and calls SetAirProbe first.
  - The level-ray guard keeps edge stands, wall stands and bridging. Crouched bridging stays within the 0.4 EdgeProbeRadius, and the side ray toward the bridge passes the level test.
- Crit condition: Falling(p) needs a tracked, airborne body on the same character, `os.clock() - AirSince >= MinAirSeconds`, `Vy < -MinFallSpeed` and `PeakY - FeetY >= MinDrop`. On a jump's way down that is 0.093 s past the apex, until the landing at 0.273 s past it.
- Fall formula and rounding: `max(0, floor((PeakY - floorY) / BLOCK - SafeBlocks + Epsilon)) x PerBlock` gives:
  - 7 blocks -> 20 and 25 -> 110;
  - an exact 3-block cage drop -> 0.
  The gates are the predicate, `not broken.Fall`, fallDamageOn (contract 6), `Released ~= false` and `damage > 0`.
- Spawn heights, including a new check this round, a jump inside the Sky Wars cage:
  - The cage interior is 2 cells (6 studs) tall, and the Torso's top sits 4.5 studs over the feet. So a jump in the cage rises at most 1.5 studs.
  - A jump at the moment of release falls at most 10.5 studs, 3.5 blocks, which deals 0.
  - Bed Wars and Duels respawns drop 1 block, inside the grace.
- Sky Wars guarantee and refill:
  - Off, rollLoot keeps today's draw order and the RNG stream.
  - The guarantee (Sword, then Blocks x 32, then Armor) applies only to Island chests of a SkyWars match with Refill on. Training's 6-argument AddChest stays Island = false.
  - Refills fire at most once per tick, each once and in order, only after Released, counted from StartedAt. Each resets Opened, the prompt, the tint, the bots' Looted and LootTries (Bot.Brain is always a table), the title and the event.
  - The "Refill in" line sits right after the phase line, and FormatTime clamps a late frame at 0:00.
- FeelFx pooling and cleanup:
  - `made` counts active plus parked pieces. take() reuses a parked part, then makes one under MaxParts, then steals the oldest in flight. park() destroys only above the cap, and a piece destroyed with its folder is dropped from the count.
  - clearAll destroys everything and stops the step when the switch goes off. The Heartbeat step exists only while pieces fly.
  - Pieces are Anchored with CanCollide, CanQuery and CanTouch false, in workspace.FeelFxDebris. Init is idempotent.
- Double-tap W and the client's sprint end:
  - A second DoubleTapKey press within DoubleTapSeconds calls startSprint (which refuses while crouched) and clears the first press. Presses are ignored while hidden, dead, or processed while typing.
  - New this round, I traced the race "the echo of our own Walk ends a sprint we asked for again". It cannot happen. sendLatest sends Sprint only while the attribute is not Sprint, so lastSent stays Walk until our Walk's echo has arrived, and readServerStance requires lastSent == Sprint. The only Sprint -> Walk it acts on is the server's own: EndSprint, the Died handler or SetDrawing.
- Connections and per-player tables:
  - KnockbackHold: Clear, on every end.
  - FallService and FeelFx: one module-lifetime Heartbeat and one listener set, latched by Init.
  - CombatService adds no per-player table (airProbe and broken are singletons).
  - Stance: stanceWatch per character, disconnected in onCharacter.
  - Interact: one miningListeners list, and holdApi is a singleton.
  - GameplayHarness: withCapture releases every listener on success and on error. restoreAll and closeSessions close every control and match, and `busy` is reset on both paths.
- Cross-system: every cross-file name matches contract 2.2-2.16.
  - Apply, Clear and Held; EndSprint; SetAirProbe; Damage's 7th parameter; _Break("Knockback" | "Crit" | "Fall" | "Grace").
  - OnMining(position, normal, blockId) and FeelFx.Init(Interact); Falling and Debug.
  - AddChest's 7th parameter, _RollLoot and "ChestsRefilled" { match, refill, reopened }.
  - Every Gameplay row read in ROOT\new exists in Config with its type. No live code reads workspace.Gravity; BowFlight has its own row.
  - The harness's calls (CombatService.Attack, StanceService.Request, TrainingService.StartArena, BotService.Acquire, Release, SetCommand and TemplateReady, Match:StandOn, WorldAt and Title, Grid.ToCell) all exist in the mirror.
- C170 marks measure what they claim, apart from #1 and the carried publish-r1 #3:
  - KnockBot, KnockPlayer and SprintHit fail under `_Break("Knockback")`: the throw is braked, and with no EndSprint the stance read in the hit's frame stays Sprint.
  - Crit: the ratio holds because armour is the same on both hits.
  - Fall: the 21-studs pin is a teleport reset, so PeakY is the pinned height.
  - SpawnSafe: the 15-studs lift is under TeleportStuds, so `_Break("Grace")` deals 10.
  - Gravity: 196.2 gives 0.42 s. Refill: NoRefill sees 0 of 1 due refill.
- Conventions:
  - All 18 files have `--!strict` on line 1, 0 CR, no BOM and one final LF, and every one is under 200,000 characters. The largest is TrainingHarness at 159,187.
  - StyLua 2.5.2 `--check`: exit 0, with a live control at exit 1. Selene 0.29.0: 0 errors and 0 warnings, with a live control reporting 1 error.
  - Both binaries are from T-Interactive/pipeline/vendor, which lib/lint.mjs resolveBin picks when STYLUA_BIN and SELENE_BIN are unset and ~/.local/bin has none. They ran with games/voxelwars/stylua.toml and selene.toml on a scratch copy.
- Not confirmed (a static read cannot see these; each is a roblox-playtester or computer-player step):
  1. KnockbackHold's MinHoldSeconds 0.08 against FloorMaterial at take-off. In C170 KnockBot the evidence must show held=true and travel >= 6.
  2. The client half of the sprint end. Computer-player step: sprint, land a hit on a bot, and keep W held for 1 s. The Stance attribute must stay "Walk" and WalkSpeed 16.
  3. Double-tap W against the engine's processed flag. W W must sprint, and "ww" typed in chat must not.
  4. Crit timing from the replicated root after a server PivotTo of a client-owned character. In the Crit evidence, falling=true must come within 0.3 s.
  5. C59's crouch/stand spread at held throws (contract 2.16), and C67's knocked dummies at 9 studs.
  6. The Gravity mark assumes the bot rig takes CharacterService's JumpHeight 4.3 with UseJumpPower false.
  7. r1 #2's wall slide, now fixed. Studio step: pin an idle bot with its middle 0.45 studs off a 10-block pillar's face, feet 7 blocks up, and release it. Expect one "fall" hit of 20.
  8. The Humanoid stands on its rotated 2 x 1 root, while the five rays form a plus 0.8 studs out along world X and Z.
     - A stand on a block corner, or with the middle 0.8-1.0 studs past an edge along the root's wide axis, reads airborne until a sample sees the floor. That landing's damage then comes on the next sample that sees a floor.
     - Studio step: release an idle bot 5 blocks over a block corner with its middle 0.9 studs past both faces, then walk it inward. Expect one "fall" hit of 10, at the landing or within a second of it.

WAITING ON AIDEN:
- None

FIX ORDER:
1. #2's contract text (contract owner), any time. No digest moves.
2. #1 (Tests owner) with the next GameplayHarness write. Then rerun integrate: W05 and every digest from S5 on move, and the write order does not change.
3. #3: no code. Add its two probes to the step 13a list.
- None of the three blocks the apply.

VERDICT: PASS
