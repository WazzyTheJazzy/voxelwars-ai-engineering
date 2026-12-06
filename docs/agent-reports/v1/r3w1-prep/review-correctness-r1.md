=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 1, lens (a) correctness, physics and lifecycle
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Read only. I made no Studio call, because the mirror equals Studio (155 scripts, digest 2423447168, live v757).
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-correctness-r1.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall" (published-i-am-testing-rippling-moon.md) and r3w1\contract.md (round 1)
Task: Review the Wave 1 prep (ROOT\new, ROOT\diffs, the contract, the gate states, prep-report.md) through one lens: correctness, physics and lifecycle. This is round 1: check round 0's issues, then look for new ones.
Scope: MEDIUM (the task's HIGH: physics, a new service, a new shared module, tests).
  - Read in full: KnockbackHold 126, FallService 328, FeelFx 369, GameplayHarness 1715, CombatService 529 and SkyWars 476. That is 3,543 lines.
  - The other 12 files: every hunk in ROOT\diffs, with each changed function read to its end in ROOT\new. These are Config, StanceService, AudioEvents, AudioCombat, Stance, Interact, Main, ClientMain and the four harness pins.
  - 18 integration points checked in the mirror:
    - CharacterRig: FeetY, newPart and Build (which parts collide);
    - Config.Character.Rig: RootSize, Torso and Hitbox;
    - Participant helpers;
    - MatchService: SpawnPlayer and "Spawned", Start (opts.Data, StartedAt), ListMatches, HandleDeath and GetKiller, StandOn, the Tick loop;
    - MatchEvents;
    - Kit.Cage and Kit.Gold;
    - Brains/SkyWars (Looted, LootTries);
    - Training's AddChest call and Released;
    - the Idle command and BotNav.Stop;
    - Shared.Blocks rows;
    - CharacterService's jump rows and death collision;
    - TrainingHarness's damage log;
    - MetaHarness's loader scope and C56;
    - BotHarness.Extend;
    - every client listener of Combat_Knockback and Combat_Hit.
  - Out of scope: exploits and kid safety in depth (lens b), the publish safety of each prefix (lens c), visuals.
Completeness: GAP: I did not reread the unchanged regions of the 12 modified files. Each diff shows those regions byte-identical to the mirror. Every new file was read to its last line, `return <Module>`, and its line count matches prep-report.md FILES.
Play session: not checked. I made no Studio call (the task is offline).

FOREMAN FINDINGS: 2 received (1 blocking), both on the integrator's planted control copies. S0-S19 and R14-R17 have 0 findings: MIRROR GATE PASSED in every state (gate\S*-output.txt, gate\R*-output.txt).
- F1 gate\CTL-F1\src-mirror\ServerScriptService\Server\Services\FallService.luau (CTL-F1): FALSE POSITIVE for the reviewed tree.
  - This is the planted formatting control. Its FallService equals ROOT\new's apart from whitespace.
  - ROOT\new passes StyLua 2.5.2 `--check` on all 18 files (I ran it: exit 0).
  - No GATE-CLEAN is needed: S19, the full apply, passes, and gate\S19's FallService is byte-identical to ROOT\new's.
- L1 gate\CTL-L1\src-mirror\ServerScriptService\Server\Services\FallService.luau:327 (CTL-L1): FALSE POSITIVE for the reviewed tree.
  - `print(undefinedControlGlobal)` exists only in the control copy. ROOT\new FallService.luau:327 is `return FallService`.
  - On a scratch copy of ROOT\new, Selene 0.29.0 reports 0 errors and 0 warnings. A live control in the same run reported 1 error and 1 warning.
  - No GATE-CLEAN is needed.

ROUND 0 ISSUES (review-correctness-r0.md):
- r0 #1 [MEDIUM], the five-ray floor: HALF FIXED. FallService has the five rays (fix-movement-r1), but the Config row they read was never added. That is now issue #1 (HIGH). The 0.8 value's stated reason is also wrong, which is issue #2 (MEDIUM).
- r0 #2 [LOW], fallJudge: NOT FIXED. GameplayHarness is byte-identical to round 0. It is carried as #3.
- r0 #3 [LOW], contract text behind the code: NOT FIXED. contract.md 2.8, 2.10, 2.11 and 2.14 still read as in round 0. It is carried as #4, which now also covers the Floor text.

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 1, LOW 2)

#1 [HIGH]: FallService reads Config.Gameplay.Fall.FootprintStuds, a row that neither Config nor the contract has
Location: ServerScriptService.Server.Services.FallService, floorUnder, lines 123-140; the read is line 133 (mirror: new file ServerScriptService/Server/Services/FallService.luau:133). Also ReplicatedStorage.Shared.Config `export type FallRows` lines 71-82 and `Gameplay.Fall` lines 744-755, and contract.md 2.1 (line 90-92 type, line 113 row), 2.11 "Floor" (lines 352-356) and 9.8 (line 673).
Expected: every Gameplay row a file reads exists in Config with its type (contract rule 0.7 "never invent a cross-file name"; r0 #1's fix order put the Config row first).
Actual: `rows.FootprintStuds` is nil.
  - `offset * rows.FootprintStuds` throws "attempt to perform arithmetic on Vector3 and nil" on the first ray of every sample.
  - tick() runs in onHeartbeat's pcall, so the service warns once ("[FallService] a sample failed") and then never makes a track.
  - integrate\crosscheck-r1.mjs check 5 flags this row and no other. My own grep of every Gameplay read in ROOT\new agrees.
Impact:
  - None at S0-S18: FallService is required only with the switch on.
  - From step 13a (the preview) on, there are no crits and no fall damage at all, so C3 and C5 are dead.
  - C170's Crit, Fall and SpawnSafe marks fail. Fall's `d.tracked` never turns true.
  - Studio's Script Analysis also flags the missing key on `Config.FallRows`. Selene does not type-check, so the gates pass.
Fix: luau-scripter (Contract owner). Add the type field and the row in ROOT\new\ReplicatedStorage\Shared\Config.luau, and amend contract.md as below. I applied both Config edits to a scratch copy: StyLua `--check` exits 0, and Selene reports 0 errors and 0 warnings.
Current code (Config.luau 79-82):
```lua
	RayUpStuds: number,
	RayDownStuds: number,
	GroundStuds: number,
}
```
Replacement code (paste as-is):
```lua
	RayUpStuds: number,
	RayDownStuds: number,
	GroundStuds: number,
	FootprintStuds: number,
}
```
Current code (Config.luau 754-755):
```lua
			GroundStuds = 0.6, -- feet this near the floor's top stand on it
		},
```
Replacement code (paste as-is):
```lua
			GroundStuds = 0.6, -- feet this near the floor's top stand on it
			FootprintStuds = 0.8, -- the side floor rays start this far out along X and Z (FallService)
		},
```
Contract (contract owner):
- In 2.1, the FallRows type gains `FootprintStuds: number`, and the `Fall` row gains `FootprintStuds = 0.8`.
- 9.8 lists `Fall.FootprintStuds` with the other added Fall rows.
- In 2.11, the "Floor" bullets become: "Five downward rays from `feet + RayUpStuds` over `RayUpStuds + RayDownStuds`: at the root's X/Z, and `FootprintStuds` out along +X, -X, +Z and -Z. A side ray runs only when a level ray from the middle to its start meets nothing (#2). The highest hit counts. Grounded when that top is within `GroundStuds` of the feet."
- I wrote the row's comment without r0's "inside the hitbox's 0.9", because that reason is wrong (#2).

#2 [MEDIUM]: The side floor rays can start inside a wall block, so a body falling against a wall reads "grounded" on about half its samples
Location: ServerScriptService.Server.Services.FallService, floorUnder lines 119-140 and the header lines 10-12 (mirror: new file ServerScriptService/Server/Services/FallService.luau:119). The evidence is in the mirror:
  - ReplicatedStorage/Shared/CharacterRig.luau:73: newPart sets `CanCollide = false` on every part.
  - CharacterRig.luau:90-91: only the Torso is set back to true, and the Head takes HeadCanCollide false.
  - The Hitbox keeps CanCollide false.
  - ReplicatedStorage/Shared/Config.luau:231: RootSize is (2, 2, 1).
  - Config.luau:243: Torso is 8 x 12 x 4 px, which is 1.5 x 2.25 x 0.75 studs at PxStuds 0.1875.
Expected: a side ray finds the floor under a body that overhangs an edge, and never a floor that is not there (contract 2.11: grounded when the floor top is within GroundStuds of the feet).
Actual: round 0 assumed walls stay at least the Hitbox's 0.9 studs away. The Hitbox does not collide, though; only the torso does, and it is 0.375 studs deep and 0.75 wide from the middle.
  - So a wall face can sit 0.375-0.8 studs from the middle, and the ray 0.8 out toward it then starts inside a wall block.
  - A ray that starts inside a part ignores that part. This ray passes through its block and stops on the top of the block under it, a block boundary k x 3 studs up.
  - grounded is true whenever `feet - 3k <= GroundStuds`. That is, whenever the ray's start (`feet + RayUpStuds`) is within RayUpStuds + GroundStuds = 1.6 studs above a boundary: 1.6 / 3, or 53% of the samples, while the body falls against the wall.
  - Standing next to a wall is unaffected: that ray meets the floor block under the wall, the same top as the body's own floor.
Impact: whenever the torso is against a block face while falling, for example:
  - a held push that drives a victim into a wall as it falls, since the LinearVelocity presses it there for up to MaxHoldSeconds;
  - sliding down a tower or island side while holding toward it;
  - a dug shaft.
  The fall breaks into many small "landings":
  - land() deals from the peak to a wall's block boundary, then PeakY starts over. A 10-block slide down a tower deals 0 to 5 instead of 35.
  - AirSince also restarts at each new take-off, so Falling rarely holds for MinAirSeconds: jump crits against a wall are lost.
  - The error only ever under-counts. The false top is always above the real floor, so the drop to it is part of the real drop.
  - None of the C170 marks put a body against a wall, so none of them sees this.
Fix: luau-scripter (Movement owner). Replace floorUnder, and the header's Floor lines, with the blocks below. A side ray then runs only when a level ray from the middle to its start meets nothing. Edge stands keep their floor, because nothing stands between the middle and a point over the block the body stands on.
  - Cost: 4 more rays per participant per sample, 9 in all.
  - I applied this, together with #1's Config rows, to a scratch copy: StyLua `--check` exits 0, and Selene reports 0 errors and 0 warnings.
Current code (FallService.luau 119-140):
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
Replacement code (paste as-is):
```lua
-- The centre and four points Fall.FootprintStuds out along X and Z: a body on a block's edge still has its floor.
local FOOTPRINT = { Vector3.zero, Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }

-- The highest floor top under the body's footprint, from RayUpStuds over the feet to RayDownStuds under them, or nil.
-- Only the torso collides, so a wall can stand nearer the middle than FootprintStuds. A side point past a wall face
-- is skipped: its ray would start inside that block, see through it, and read the block under it as a floor.
local function floorUnder(
	position: Vector3,
	feet: number,
	rows: Config.FallRows,
	params: RaycastParams
): number?
	local centre = Vector3.new(position.X, feet + rows.RayUpStuds, position.Z)
	local down = Vector3.new(0, -(rows.RayUpStuds + rows.RayDownStuds), 0)
	local best: number? = nil
	for _, offset in FOOTPRINT do
		local side = offset * rows.FootprintStuds
		if offset == Vector3.zero or workspace:Raycast(centre, side, params) == nil then
			local result = workspace:Raycast(centre + side, down, params)
			if result and (best == nil or result.Position.Y > best) then
				best = result.Position.Y
			end
		end
	end
	return best
end
```
Header lines 10-12, current:
```lua
	  Floor    five rays down from Fall.RayUpStuds over the feet (CharacterRig.FeetY) to Fall.RayDownStuds below them, at
	           the root's middle and Fall.FootprintStuds out along X and Z, past every character and through anything that
	           does not collide; the highest top counts. Grounded: that top is within Fall.GroundStuds of the feet.
```
Header replacement:
```lua
	  Floor    five rays down from Fall.RayUpStuds over the feet (CharacterRig.FeetY) to Fall.RayDownStuds below them, at
	           the root's middle and Fall.FootprintStuds out along X and Z (a side point only where a level ray from the
	           middle reaches it, never inside a wall), past every character and through anything that does not
	           collide; the highest top counts. Grounded: that top is within Fall.GroundStuds of the feet.
```
Verify in Studio (preview on, a Server chunk, in a Bed Wars harness match):
  1. Build a 10-block pillar beside an idle bot's spawn.
  2. Pin the bot with GameplayHarness's holdAt shape: its middle 0.45 studs from the pillar's face, its feet 7 blocks over the floor.
  3. Release it and read the "Damage" events.
  - With the fix: one "fall" hit of 20.
  - With the prep's code: FallService.Debug(bot).airborne reads false on some samples of the slide, and the total is under 20.
  - Optional for the Tests owner: add this as a sub-step of the Fall mark.

#3 [LOW]: The Fall mark's kill-credit half still accepts any death credited to the player (r0 #2, not fixed)
Location: ServerStorage.VoxelTest.GameplayHarness, fallJudge, lines 897-907 (mirror: new file ServerStorage/VoxelTest/GameplayHarness.luau:897)
Expected: "Hit by the player, then dropped 25 blocks: its death credits the player". The death must be the lethal drop's fall hit.
Actual: the judge checks `death.killer == p`, but never `r.lethal.falls`. Today dropFrom re-places the bot in the hit's own frame, so the only realistic death in that window is the fall. The mark still does not prove its own claim.
Impact: a future yield between hitBeside and dropFrom, or a void throw from the held push, would pass the mark with a void kill. The false pass is in Studio only.
Fix: luau-scripter (Tests owner): replace fallJudge with the block below. The control still fails: under `_Break("Fall")` the lethal drop makes no fall hit.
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

#4 [LOW]: The contract's text is still behind code that is correct (r0 #3, not fixed)
Location: r3w1\contract.md 2.8, 2.10, 2.11 and 2.14 (contract owner), compared with FeelFx.blockLook, Stance.onDoubleTapKey, FallService.sample and SkyWars.Mode.Scoreboard
Expected: the contract fixes cross-file behaviour exactly.   Actual: in four places the builders made the right call against the text:
  - 2.10 puts double-tap W "after its processed ... guards". The engine's movement binding can mark W as processed. Stance.luau:398-419 counts a processed press unless typing().
  - 2.8 falls back to "the part's colour when the row is missing". That cannot be built: no part reaches FeelFx.
  - 2.11 resets on "every sample during SpawnGraceSeconds after Spawned". The code counts the grace from the life's first sample.
  - 2.14's "Refill in" line also requires `match.State == "Playing"`.
Impact: none at run time. A later fixer who "restores" the contract's text would break double-tap W.
Fix: luau-scripter (contract owner). No code changes. Amend:
  - 2.10: "In onInputBegan, before its processed guard: a press counts unless hidden(), not alive(), or processed while a TextBox or the TextChatService chat bar has focus."
  - 2.8's colour line: "a block id with no Shared.Blocks row draws no chips or crumbs."
  - 2.11's third reset: "every sample during SpawnGraceSeconds from the life's first sample (Spawned drops the track)."
  - 2.14's scoreboard conditions: add `match.State == "Playing"`.
  - Make these in the same edit as #1's 2.1, 2.11 and 9.8 changes.

CARRIED (other lenses or other owners, not counted above):
- build-movement #1 [HIGH] stands. At gravity 115, C124's reach is 13.13 studs flat (10.05 today), and 19 Backdrop isles come into reach. That is world data and the C124 isle rebuild in the Studio stage (review-publish-r0 #4). It gates step 13, not steps 1-12.
- review-publish-r0 #7: SpawnSafe's Sky Wars and Training legs do not check that their FallDamage rows are true. Today the rows are true (Config.luau:1132 and 788), so the mark measures what it claims, but a row turned off would pass it trivially. That issue belongs to lens c; it is not applied.

KID SAFETY:
- Paid grants: none in the change set. A grep of ROOT\new finds no PurchaseFinished and no ProcessReceipt.
- ProcessReceipt count: unchanged. No file in the change set assigns it.
- PolicyService: not applicable. Wave 1 adds no paid random item and no trading; the Sky Wars guarantee and refills are free match loot.
- Free text between players: none added. The only TextBox reference is Stance.typing(), which reads GetFocusedTextBox and the chat bar's IsFocused to ignore chat typing.
- Client-supplied amount/reward/position/outcome: none.
  - There is no new client-to-server remote or argument. Double-tap W sends the existing validated Move_Stance("Sprint").
  - Combat_Knockback's `hold` and Combat_Hit's `crit` go server to client only, and each client reader narrows them (`== true`).

VERIFIED CORRECT:
- Security (my lens only): no new OnServerEvent handler. Both new remote arguments go server to client.
- Knockback hold math (KnockbackHold.Apply):
  - X/Z = old x KeepOld + kb, and Y = min(old.Y x KeepOld + kb.Y, kb.Y). A NaN or infinite kb is refused.
  - One Plane LinearVelocity (World, X/Z axes, MaxForce) sits on its own Attachment, and `PlaneVelocity *= AirKeepPerSecond ^ dt` runs on each Heartbeat.
  - At 30/26 and gravity 115 the hold lives about 0.45 s (the airtime is 2 x 26 / 115 = 0.452). It carries 30 x (1 - 0.15^0.45) / ln(1 / 0.15) = 9.1 studs, inside KnockBot's 6-11. The sprint value of 56 gives 16.9, inside 12-19 and 7.8 studs past walking. The rise is 26^2 / 230 = 2.94, inside 2-4.
- Hold removal on every path:
  - It ends on landing after MinHoldSeconds, at MaxHoldSeconds, on Died, on Destroying and on Clear. A new Apply clears the old hold first.
  - A body that is already dead keeps the push but gets no hold, so a bot killed by the hit never gets one.
  - holds[] is emptied as each hold ends, and every hold ends by MaxHoldSeconds, even when the root is unparented without Destroy. Clear, the one exit, disconnects all three connections.
  - The harness's place() and liftInGrace require the same ModuleScript, so they share the server's holds table.
- CombatService.attack follows contract 2.4 in order:
  - kbOn is read per hit, and immunity is HitImmunity or HitInvulnerability.
  - The crit is pcall'd, and false on an error or with no probe. The multiplier is applied before Damage, so armour applies after it.
  - `sprinting` is read before the hit.
  - Bots get Apply; players get FireClient(vector, true). EndSprint runs only after a sprint hit, and only where knockback applies.
  - The off path is today's knockback() call, unchanged.
  - StanceService.EndSprint calls setStance(state, "Walk"), which writes the attribute and the speed. Bots and non-sprint stances are a no-op.
- Kill credit through GetKiller:
  - FallService calls `CombatService.Damage(p, damage, nil, true, "fall")`: 5 arguments into the 7-parameter signature.
  - Damage writes lastHits only when `attacker and attacker ~= victim`, so a fall leaves the last hitter in place.
  - MatchService.HandleDeath (mirror MatchService.luau:878-906) calls GetKiller inside KillCreditWindow 10. A fall kill therefore credits the hitter.
  - TakeDamage respects a spawn ForceField.
- FallService sampling, peak, landing, grace and teleport:
  - Vy comes from sample deltas, the same for client-owned players and server-owned bots.
  - PeakY is the highest feet while airborne, and starts from the standing feet when the body steps off.
  - AirSince is the last sample that still stood.
  - The grace counts SpawnGraceSeconds from a life's first sample (Spawned drops the track; MatchService.luau:411 fires it after CharacterService.Spawn).
  - A move of more than TeleportStuds between samples resets the track. Grace and teleport resets keep Airborne honest.
  - A landing uses the ray's floor top, not the sampled feet.
  - A long frame costs one sample, never a burst. Landings are queued and dealt only to a live body in a Playing match.
  - The sampler clears every track when both features are off. Participant.OnRemoving, and any participant not seen in a tick, also clear tracks.
  - Init is idempotent and calls SetAirProbe first.
- Crit condition: Falling(p) needs a tracked, airborne body on the same character, `os.clock() - AirSince >= MinAirSeconds`, `Vy < -MinFallSpeed` and `PeakY - FeetY >= MinDrop`.
  - On a jump's way down, that is at least sqrt(2 x 0.5 / 115) = 0.093 s past the apex.
  - The Crit predicate stays in CombatService and in the client players of the effect (AudioCombat, FeelFx), as contracted.
- Fall formula and rounding: `max(0, floor((PeakY - floorY) / BLOCK - SafeBlocks + Epsilon)) x PerBlock` gives:
  - 7 blocks -> 20, and 25 -> 110;
  - an exact 3-block cage drop -> 0, and 3.96 -> 5.
  - The gates are the Fall predicate, `not broken.Fall`, fallDamageOn (contract 6's lookup, with Training through Config.Training.FallDamage), `Released ~= false` and `damage > 0`.
- Spawn heights:
  - Kit.Cage puts the floor at dy 0 of cell y 3, and StandOn(p.X, 3, p.Z) stands on it. That is 3 blocks over the island top at cell y 0, so 0 damage.
  - Bed Wars and Duels drop 1 block from SpawnLift 3, so 0 damage.
  - The grace runs 2 s from the first Playing sample, inside CageTime 5.
- Sky Wars guarantee and refill:
  - Off, rollLoot keeps today's draw order: the roll count, then a pick plus an amount per roll. Today's RNG stream is unchanged; I compared it with orig giveLoot.
  - IslandLoot has Sword, Block and Armor rows, so every guarantee entry can be met. Training's AddChest passes 6 arguments (Modes/Training.luau:155-162), so its chest gets Island = false and no guarantee.
  - Refills fire at most once per tick, each once and in order, only after Released, counted from the reset StartedAt (MatchService.luau:779).
  - Each refill resets Opened, the prompt, the tint (Mode.TintChest), the bots' Looted and LootTries (Brains/SkyWars.luau:54-74), the title (Kit.Gold exists) and the event.
- FeelFx pooling and cleanup:
  - `made` counts active plus parked pieces. take() uses a parked part, then a new one under MaxParts, then the oldest piece in flight.
  - park() destroys only above the cap, and a piece destroyed with its folder is dropped from the count.
  - With the switch off at run time, clearAll destroys every part and stops the step. The Heartbeat step exists only while pieces fly.
  - Pieces are Anchored, with CanCollide, CanQuery and CanTouch false, in workspace.FeelFxDebris (never under the camera). Init is idempotent.
- Double-tap W: a second DoubleTapKey press within DoubleTapSeconds calls startSprint (which refuses while crouched) and clears the first press. Presses are ignored while hidden, dead, or processed while typing. The Ctrl and crouch branches are unchanged.
  - readServerStance drops the local sprint only on the server's Sprint -> Walk while lastSent == Sprint. It runs on the attribute signal and again before each sendLatest.
  - onCharacter disconnects stanceWatch and resets lastSent and serverStance, and a stale overlapping onCharacter returns on `player.Character ~= character`.
- Connections and per-player tables:
  - KnockbackHold: Clear, on every end.
  - FallService and FeelFx: one module-lifetime Heartbeat and one listener set, latched by Init.
  - CombatService adds no per-player table (airProbe, broken and stanceService are singletons).
  - Stance: stanceWatch per character.
  - Interact: one miningListeners list; holdApi is a singleton.
  - GameplayHarness: withCapture releases every MatchEvents listener on success and on error, and restoreAll and closeSessions close every control and match.
- Cross-system: every cross-file name matches contract 2.2-2.16:
  - Apply, Clear and Held;
  - EndSprint, SetAirProbe, Damage's 7th parameter, and _Break("Knockback" | "Crit" | "Fall" | "Grace");
  - OnMining(position, normal, blockId) and FeelFx.Init(Interact);
  - Falling and Debug;
  - AddChest's 7th parameter, _RollLoot and "ChestsRefilled" { match, refill, reopened }.
  - Combat_Knockback has one client listener (Interact).
  - Every Gameplay row read in ROOT\new exists in Config except FootprintStuds (#1).
  - The harness pins carry the crit: TrainingHarness logs the whole Damage payload (TrainingHarness.luau:4835-4838), BotHarness copies `crit`, and AudioHarness stores it. The second result of damageSince is dropped wherever one value is used (lines 1051, 1053, 3702, 3727 and 3917).
  - MetaHarness passes `clientEvidence` and `mark`, both in scope, like the loaders beside it.
- C170 marks measure what they claim, apart from #3 and the carried publish-r0 #7:
  - KnockBot, KnockPlayer and SprintHit: under `_Break("Knockback")` they get today's braked throw and no EndSprint, so the stance read in the hit's own frame stays Sprint.
  - Crit: the reach of 12 + 3 covers the 8-stud lift. Duels armour is the same on both hits, so the ratio holds at 1.5.
  - Fall: the pin is a move of more than 20 studs, a teleport reset, so PeakY is the pinned height. 7 blocks -> 20, and 25 blocks -> 110 kills the bot within KillCreditWindow.
  - SpawnSafe: the 15-stud lift is under TeleportStuds, so `_Break("Grace")` deals 10 and the control fails.
  - Gravity: 196.2 gives 0.42 s, outside 0.5-0.6.
  - Refill: NoRefill gives 0 of 1 due refill and a failed second open.
- Conventions: all 18 files have `--!strict` on line 1, LF only, no BOM and a final LF, and every one is under 200,000 characters.
  - I ran StyLua 2.5.2 `--check` (exit 0) and Selene 0.29.0 (0 errors, 0 warnings; a live control reported 1 error and 1 warning) from T-Interactive/pipeline/vendor, the binaries lib/lint.mjs resolves. I used games/voxelwars/stylua.toml and selene.toml, on a scratch copy.
- Not confirmed (a static read cannot see these; each is a roblox-playtester or computer-player step):
  1. KnockbackHold MinHoldSeconds 0.08 against FloorMaterial at take-off. In C170 KnockBot the evidence must show held=true and travel >= 6.
  2. The client half of the sprint end. SprintHit sets Sprint on the server only. Computer-player step: sprint, land a hit on a bot, keep W held for 1 s. The Stance attribute must stay "Walk" and WalkSpeed 16.
  3. Double-tap W against the engine's processed flag. W W must sprint, and "ww" typed in chat must not.
  4. Crit timing from the replicated root. In the Crit evidence, falling=true must come within 0.3 s.
  5. C59's crouch/stand spread at held throws (contract 2.16), and C67's knocked dummies at 9 studs.
  6. The Gravity mark assumes the bot rig takes CharacterService's JumpHeight 4.3 with UseJumpPower false (CharacterService.luau:84-85).
  7. #2's wall slide, with the Studio step under #2.
  8. A side ray can also see a ledge 0.5-0.8 studs off the body's depth axis that the Humanoid would not stand on. This is the edge trade-off r0 accepted; like #2's case, it can only under-count.

WAITING ON AIDEN:
- None

FIX ORDER:
1. #1's Config rows (contract owner) first, together with #4's contract text.
2. Then #2's FallService floorUnder and header (Movement owner), which read that row.
3. Then #3 (Tests owner).
4. Then rerun integrate: check, diffs, lint, gate, chain, transport, gen, replay and report.
- W01's hash moves (Config), and so do W03's (FallService) and, with #3, W05's (GameplayHarness), with every digest from S1 on. The write order does not change, so every prefix still behaves like v757.

VERDICT: NEEDS FIXES
