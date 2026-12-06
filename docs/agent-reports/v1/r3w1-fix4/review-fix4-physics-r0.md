=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 (offline, from the Game Master's first C170 run in Studio)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (not contacted: the task says DO NOT USE STUDIO; place name and placeId not read)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\review-fix4-physics-r0.md
Architecture: ROOT\design.md, ROOT\contract.md (2.2 KnockbackHold), plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md
Task: Review fix 4 (KnockbackHold landing rule) through one lens: correctness and physics.
Scope: FOCUSED. 1 script read in full: FIX\new ReplicatedStorage.Shared.KnockbackHold (146 lines), diffed against FIX\orig (125 lines). FIX\orig is byte-identical to ROOT\new-r2 (cmp). FallService (332 lines) was also read in full, for the Crit diagnosis. 9 integration points checked:
  - CombatService knockback and heldKnockback (new-r2 174-198) and attack (new-r2 272-307);
  - Interact heldPush (new-r2 1158-1181) and the Combat_Knockback handler (new-r2 1231-1245);
  - GameplayHarness place (505-518), throwOnce (576-625), critHit (748-788), hitBeside and dropFrom (841-895), and Init (1690-1700);
  - MatchService.SpawnPlayer and Start in the repo mirror (366-411, 776-779);
  - Config.Gameplay.Knockback (new-r2 724-735).
  Out of scope: the other C170 marks, and the Crit harness patch, which belongs to the sibling review fix4-crit.md and to fix round 3's GameplayHarness and FallService.
Completeness: every in-scope script was read to its last line, and the counts matched: KnockbackHold new 146/146, orig by full diff, FallService 332/332. The integration points were targeted reads.
Play session: none; no Studio call was made (offline task)

FOREMAN FINDINGS: none received: gate not run yet this cycle
- The task text has no "Foreman findings:" line. These are offline scratch Sources that mirror-gate has not seen, so I read the missing line as "gate not run". The Game Master runs mirror-gate on the applied Source before it goes to Studio.
- As a stand-in for L1/L2/F1, I ran the vendor binaries on FIX\new KnockbackHold:
  - StyLua 2.5.2 `--check` with games/voxelwars/stylua.toml: exit 0.
  - Selene 0.29.0 with games/voxelwars/selene.toml (std roblox): 0 errors, 0 warnings, 0 parse errors. The rules are live: a probe file with an undefined global and an unused local gave 1 error and 1 warning.
  - The lint copy was in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\reviewer-physics-tmp, outside ROOT.
  - The file has LF only (0 CR) and no BOM (first bytes 2d 2d 21). Its last byte is 0a, line 1 is `--!strict` and the last line is `return KnockbackHold`. sha256 cba03560da2cd57bc71f7dbf479d9dd1111f9eff2b34e24391ba379417a1985f.

DIAGNOSES (both checked against the code)
- Diagnosis 1, the hold ends at MinHoldSeconds: CONFIRMED.
  - The r2 hold has five exits: MaxHoldSeconds (0.45), Died, Destroying, Clear, and the predicate `humanoid ~= nil and elapsed >= r.MinHoldSeconds and humanoid.FloorMaterial ~= Enum.Material.Air` (orig KnockbackHold:109-111).
  - In throwOnce, Clear runs only inside place(), which comes before the hit (GameplayHarness:505-511, 582-583). Died and Destroying do not fire.
  - A hold that ran to MaxHold would carry 9.2-9.4 studs. So the readings fit only the predicate firing on the first heartbeat past 0.08 s.
  - Arithmetic at 60 Hz, with the decay applied after each frame:
    - 5 heartbeats hold 30 studs/s for 2.35 studs, and 6 for 2.78 (readings 2.47, 2.79 and 2.29);
    - 56 studs/s held for 5 heartbeats gives 4.39 plus the braked rest from 47.8 studs/s, or 7 heartbeats give 5.95 (reading 5.92).
    - The Game Master's 30 x 0.08 = 2.4 and 56 x 0.08 + rest = 5.9 ignore the decay (about 7 percent over 0.08 s), so they agree.
  - What that says about the sensor: at 26 studs/s up and gravity 115, the root is 1.71 studs up at 0.08 s, 1.77 at 0.083 s and 2.25 at 0.117 s. So FloorMaterial still reads a floor 1.7-2.3 studs into the rise. Whether that comes from the sensor's reach or from lag is engine behaviour that a static read cannot see. The fix holds under either, as shown below.
- Diagnosis 2, the Crit swing falls inside FallService's spawn grace: NOT SUPPORTED by the code.
  - The grace: GraceUntil = the first sample after "Spawned" + 2 s (FallService:166-181, 320-325). Spawned fires once per life (MatchService:411), and the grace restarts only on a new track. A new track comes only from Spawned, from a tick where the player is not sampled (FallService:231-235), or from a new character. critHit does none of these: heal() sets Health, place() moves the player about 0 studs, and the lift is 8 studs, under TeleportStuds 20 (and a teleport resets only the fall, not the grace).
  - The swing: critHit swings only after waitDamageOpen (Duels damage opens 3 s after StartedAt) and after the control pair. So the real lifted swing is about T_P + 5.8-6.1 s.
  - The comparison: the grace ends at T_P + s + 2.05, where s is the LoadCharacter time. To cover the swing, s would have to be about 3.7 s or more.
  - Inside the grace, Falling() is false, since AirSince = now and PeakY = feet at every sample (FallService:192-196). The Game Master is right about that mechanism, but the timeline does not reach it.
  - I agree with fix4-kh and fix4-crit (#1 HIGH there, with a harness patch). The likely cause is the server-side PivotTo of a client-owned root: the server sees the fall late, through replication, while FallService needs 2-3 samples at 20 Hz before Falling() can be true. CRIT_HIT_DEADLINE 0.30 s leaves too little room for that.
  - That issue belongs to GameplayHarness and FallService (fix round 3), not to this file, so it is not counted below.

PHYSICS CHECKS of FIX\new KnockbackHold (lines 114-143, the only changed code besides the header and the constant)
- The rule cannot end the hold before the body is airborne.
  - A floor reading ends the hold only when all three of these hold (lines 124-131):
    - `leftFloor`: some heartbeat since the push has read Air;
    - `elapsed >= MinHoldSeconds`;
    - `root.Position.Y <= pushedFromY + 0.5`.
  - On the heartbeat that first reads Air, `landed` stays false.
  - In a free arc (vy 26), the root is above +0.5 from t = 0.020 s to 0.432 s, and MinHold (0.08) falls inside that span. So the earliest end is heartbeat 26 (0.433 s, root at +0.47, falling at 23.8 studs/s, 0.02 s from touchdown).
  - The new predicate is the old one with two more conditions joined by `and`, so no hold can end earlier than it did in r2. A hold only gets longer, up to MaxHold.
- The rule cannot hold forever.
  - `elapsed >= r.MaxHoldSeconds` is checked on every heartbeat, before the decay (line 133), and nothing in the new block can raise an error: it reads a Position and a FloorMaterial and compares numbers. So every hold ends by MaxHold plus one frame.
  - At a steady 1/60, 27 frames sum to 0.44999999999999996, so MaxHold ends on heartbeat 28 (0.467 s).
  - Ends at MaxHold, as the header says:
    - a body that never reads Air (a push along the floor, or under a ceiling with under about 2 studs of headroom);
    - a body that comes down higher than it was pushed from (onto a block);
    - a body pushed into the void;
    - a hold on a client-simulated bot, whose server FloorMaterial may be stale.
- Every end path still clears.
  - Died and Destroying connect `finish`, which calls Clear only when `holds[root] == hold` (lines 108-112, 140-143).
  - Clear (lines 53-64) removes the table entry, disconnects all three connections and destroys both instances. It is a no-op when no hold exists.
  - A new Apply calls Clear first (line 76), so a replaced hold's connections are gone before its `finish` can run.
  - The NaN/inf return (line 72) and the dead-body return (line 86) are unchanged. Neither creates anything.
  - The new upvalues (`pushedFromY`, `leftFloor`) belong to each Apply's closure and are freed when its Heartbeat connection is.
- No per-root leak.
  - `holds` is the only module state. It still has strong keys, and every entry is removed by MaxHold at the latest.
  - The change adds one module-level number (LANDING_RISE_STUDS) and no table, connection or instance at require time.
- The predicted travel arithmetic is right. I recomputed each figure in fix4-kh's PREDICTION:
  - The flight: rise 26^2/230 = 2.94 (KnockBot band 2-4). The plane-mode hold puts no force on Y, so the rise is unchanged; r2 read 2.88 and 2.85. Airtime is 0.452 s, and the root is back to +0.5 at (26 + sqrt(561))/115 = 0.432 s.
  - Continuous hold: H x (1 - 0.15^t)/1.897 gives 8.85 / 9.08 / 9.29 for H 30 and 16.51 / 16.95 / 17.35 for H 56, at t = 0.432 / 0.45 / 0.467.
  - At 60 Hz, 26-28 heartbeats give 9.00-9.44 and 16.81-17.62 (geometric sum with q = 0.15^(1/60)).
  - Speed left at release: 12.4-13.2 studs/s, or 23.1-24.6 for a sprint hit.
  - The braked rest: the linear-brake bound from the control (about 0.033 s at full speed) gives up to 0.45 / 0.83 studs. The r2 walk readings (2.29-2.47 against 2.35 held) point to the small end, nearer a v^2 brake (0.07 / 0.25).
  - Predicted C170:
    - KnockBot and KnockPlayer: 9.0-9.9 in 6-11;
    - SprintHit: 16.8-18.5 in 12-19;
    - sprint minus walk: 7.7-8.1, against the required 4.
  - One caution: the cap is quantized to frames. On a server at about 40 Hz, a sprint throw can reach about 18.8 (19 heartbeats of 0.025 s, plus the rest). Studio runs at 60 Hz, so this concerns the band, not a bug (fix4-kh LOW #2 already names the SprintBonus lever).
- The client and server callers behave. Both are unchanged and match the unchanged API.
  - CombatService.heldKnockback calls `KnockbackHold.Apply(root, velocity)` only for a bot root, and only when kbOn = `GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback` (new-r2 188-198, 273, 294-297). Bots are claimed to the server (MatchService:366, BotService:291/327/506), so the server's humanoid computes the FloorMaterial and `root.Position.Y` that the rule reads.
  - Interact calls `pcall(api.Apply, root, velocity)` on its own root, only when `hold == true and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled` (new-r2 1231-1245). The client simulates that root, so pushedFromY and FloorMaterial are local and current.
  - The HoldApi type `(root, kb) -> ()` still fits `Apply(root, kb, rows?)`.
  - GameplayHarness uses only Clear and Held. place() and the drop helpers Clear before they move a body (505-511, 841-848, 988), so a longer hold cannot leak into the next step. hitBeside's throw is ended by dropFrom's place() within the same frame.
  - The Duels lane leaves 22 blocks to the far wall (harness 139-143), so a 19-stud throw stays on the floor.
- Walls and MaxForce 1e5: safe for the voxel world. MaxForce and the cap are unchanged.
  - What changes is how long the force is applied: about 0.08 s (r2 as built, the bug) becomes the contract's 0.43-0.47 s. The force, the direction and the cap are the same as in contract 2.2.
  - Tunnelling: the most a held body moves in one step is 56/240 = 0.23 studs at 240 Hz, or 0.93 studs at 60 Hz adaptive stepping. That is far under a 3-stud block and under the torso's own depth, so it cannot step through a wall.
  - Direction: the mover is plane-mode on X/Z (lines 97-100). It puts no force on Y, so it cannot lift a body over a wall, push it up through a ceiling or sink it into the floor.
  - Against an anchored block, the contact is not force-capped and the mover is capped at 1e5, so the wall wins. The body slides on the face until it falls back and lands (landing rule) or MaxHold.
  - A one-block step can be cleared, because the rise is 2.94. That is the design ("Vertical 26 ... about one block"), not a pass-through.
  - Scale: for a default rig (mass on the order of 10-20), 1e5 is roughly 45-90 times its weight at gravity 115. It can change the velocity by 30 studs/s within about one 240 Hz step, so in X/Z it is a hard velocity lock. That is why it beats the Humanoid's brake.
  - What it does not stop: a held body shoves any unanchored body in its path (another bot, a player's replicated character) with up to that force, for the whole hold. That was the contract's behaviour all along, and this fix makes it live. Listed under Not confirmed.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: Contract 2.2's removal rule still names the r2 landing predicate
Location: ROOT\contract.md section 2.2, "Removal", line 185 (a document, not a Studio script)   (mirror: n/a)
Expected: the contract states the rule that the code implements.   Actual: FIX\new KnockbackHold:114-131 adds two conditions, "Air read since the push" and "root back within LANDING_RISE_STUDS of its push height", which the contract does not have. fix4-kh's INTERFACE CONTRACT line says the same.
Impact: the next reviewer or scripter who reads 2.2 literally would "fix" the code back to the r2 predicate, which ends every hold at 0.08 s.
Fix: Game Master (contract owner). Replace the one line below. design.md:65 ("on landing (FloorMaterial not Air, after MinHold)") may take the same words.
Current code:
```lua
  - landing: the root's Humanoid has `FloorMaterial ~= Enum.Material.Air` after `MinHoldSeconds`;
```
Replacement code (complete block, paste as-is):
```lua
  - landing: after `MinHoldSeconds`, the root's Humanoid has `FloorMaterial ~= Enum.Material.Air` once it has read `Air` since the push, with `root.Position.Y` no more than `LANDING_RISE_STUDS` (0.5, a module constant) over its height at the push. A body that never reads Air, or comes down higher than it was pushed from, ends at `MaxHoldSeconds`;
```

KID SAFETY:
- Paid grants: not in this change. KnockbackHold has no MarketplaceService code. I did not run the place-wide PurchaseFinished grep (offline; Studio forbidden).
- ProcessReceipt count: not re-counted (offline). This file has 0.
- PolicyService: not applicable. There are no paid random items or trading in this change.
- Free text between players: none. No TextBox or text path is touched.
- Client-supplied amount/reward/position/outcome: none. Combat_Knockback is server to client, and the server builds the vector from Config rows. The client's hold moves only its own character, which the client already simulates. No client-to-server remote was added or changed.

VERIFIED CORRECT:
- Security: no remote, handler or payload changed. Interact's handler still checks `typeof(velocity) == "Vector3"` and that the root is a BasePart (new-r2 1233-1235), and Apply still rejects a NaN or infinite kb (line 72).
- Data: none. No DataStore or schema is touched.
- Memory and lifecycle:
  - one hold per root, removed on Clear, Died, Destroying, a new Apply or MaxHold;
  - three connections per hold, all disconnected in Clear;
  - no module-scope connection or instance;
  - `holds` is emptied as each hold ends.
- Cross-system:
  - the API is unchanged (Apply/Clear/Held);
  - the instance names KnockbackHold and KnockbackHoldAttachment are unchanged;
  - the Config rows used are KeepOld, MaxForce, MinHoldSeconds, MaxHoldSeconds and AirKeepPerSecond, all existing (new-r2 Config 725-735), and Config is unchanged;
  - the switch rule holds: with Config.Gameplay.Enabled false, CombatService uses knockback() (a direct set, one-argument FireClient), Interact never calls heldPush, and GameplayHarness.Init returns at once (1695-1697). So Apply never runs and nothing changes.
- Conventions:
  - `--!strict` is line 1 and `return KnockbackHold` is the last line;
  - the one new tunable is a named local constant with a comment (LANDING_RISE_STUDS = 0.5, about one frame of a 26 studs/s fall plus settle room), as the task allows;
  - the header documents the rule and its C170 evidence;
  - StyLua and Selene are clean;
  - the file is LF only, with no BOM and a final LF.
- Not confirmed (runtime; for the Game Master's C170 rerun or roblox-playtester):
  1. The C170 rerun should read KnockBot travel 9.0-9.9 and rise about 2.9, KnockPlayer 9.0-9.9, SprintHit 16.8-18.5, and the walk throw 9.0-9.9. A KnockBot reading near 9.4 with sprint near 17.6 + rest means FloorMaterial never read Air, so the hold ran to MaxHold. Near 9.0 / 16.8 means the landing rule ended it.
  2. Wall press: throw a bot from 2 studs in front of a two-block wall, and into a two-block corner. Its root should stay on the near side of the face, KnockbackHold.Held should be false by 0.5 s, and it should end standing.
  3. Upright: after each throw, the victim's Humanoid:GetState() should not be FallingDown, Ragdoll or Physics, and root.CFrame.UpVector.Y should be above 0.9. The hold pushes at the root's Attachment for about 0.45 s now, against about 0.08 s before.
  4. Shove: throw a bot into a second idle bot 3 studs behind it, and record how far the second one moves. A held body carries unanchored bodies with up to 1e5 for the whole hold. That is the contract's design, and design.md lists it as a risk ("the hold fights the Humanoid").
  5. fix4-kh LOW #3 still applies: harness checks that swing twice at an unplaced bot (BotHarness C02/C04, the Immunity mark) now see throws of about 9 studs.

WAITING ON AIDEN:
- None

FIX ORDER: #1 at the Game Master's next contract edit; it does not block applying FIX\new KnockbackHold.

VERDICT: PASS
