=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), build step, Movement owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), read only: two read-only execute_luau chunks (isle geometry, PlayerModule lookup), nothing written
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\build-movement.md
Architecture: scratchpad r3w1\design.md (parts 2-5), the plan's "Wave 1: the fight and the fall", and r3w1\contract.md (sections 0, 1, 2.10-2.13, 6, 7, 9)
Mode: E cross-cutting (one new server module, the server entry point and one client controller, held to the contract)
Task: FallService (20 Hz tracker, Falling() for crits, landing damage, spawn grace, teleport reset, per-mode FallDamage, cage rule, _Break), Main's guarded gravity and FallService init, Stance double-tap W and the sprint drop, and the C124 reach check at gravity 115.

Every Source is under ROOT\new (ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1). Byte-exact originals are under ROOT\orig. Nothing was written to Studio, the repo or the mirror.

SCRIPTS CREATED:
- ServerScriptService.Server.Services.FallService (ModuleScript, 309 lines, 10,863 bytes, sha1 f918219fcc5c) — new. It samples every match participant at 20 Hz, gives CombatService its air probe (Falling) and deals landing damage. Its module scope creates and connects nothing.

SCRIPTS MODIFIED:
- ServerScriptService.Server.Main (Script, 245 -> 263 lines, sha1 5f60d70bf729) — the contract 2.12 block after the StanceService init and before BotService.Init: gravity and the guarded FallService init. The header boot order gains "Gravity, Fall (Gameplay)". [rewrite of the whole file; only those two hunks differ]
- StarterPlayer.StarterPlayerScripts.Controllers.Stance (ModuleScript, 559 -> 646 lines, sha1 602535c85276) — adds double-tap W, and the local sprint now ends when the server turns Sprint into Walk. Every original line is unchanged; lines were only added. [rewrite of the whole file]
- ServerScriptService.Server.Services.ArenaDecor — NOT changed. The C124 fix is art data, not code (see ISSUES #1).

REMOTES:
- Move_Stance (RemoteEvent, client->server, payload: stance: string) fired by StarterPlayer.StarterPlayerScripts.Controllers.Stance (sendLatest, unchanged), handled by ServerScriptService.Server.Services.StanceService (RateLimiter, then the ACCEPTED set). Double-tap W only calls the existing startSprint, so the only thing it sends is this existing, validated "Sprint". No new remote, and no new argument from me.

INTERFACE CONTRACT:
- Attributes: character "Stance" (string; Config.Stance.Attribute) is set only by StanceService. It is read by Stance.luau (sendLatest as before, plus the new readServerStance) and by CombatService (the sprint bonus). FallService reads and writes no attribute.
- Cross-file names used exactly as the contract gives them:
  - CombatService.SetAirProbe(FallService.Falling)
  - CombatService.Damage(p, damage, nil, true, "fall")
  - MatchEvents.Connect("Spawned", fn) with payload { match, participant }
  - MatchService.ListMatches(), match.State == "Playing", match:IsAlive(p), match.Mode.Id, match.Data.Released
  - Participant.Character / Root / AllCharacters / OnRemoving
  - CharacterRig.FeetY
  - FallService.Init / Falling / Debug / _Break("Fall" | "Grace")
- Config keys read (all present in ROOT\new\ReplicatedStorage\Shared\Config.luau):
  - Gameplay.Enabled
  - Gameplay.Gravity.{Enabled, Value = 115}
  - Gameplay.Fall.{Enabled, SafeBlocks 3, PerBlock 5, SampleSeconds 0.05, SpawnGraceSeconds 2, TeleportStuds 20, Epsilon 0.05, RayUpStuds 1, RayDownStuds 8, GroundStuds 0.6}
  - Gameplay.Crit.{Enabled, MinFallSpeed 3, MinAirSeconds 0.1, MinDrop 0.5}
  - Gameplay.Knockback.Enabled
  - Gameplay.Sprint.{Enabled, DoubleTapW true, DoubleTapSeconds 0.3, DoubleTapKey W}
  - Modes.<Id>.FallDamage, Training.ModeId, Training.FallDamage, BLOCK 3, IsStudio
  - Stance.{Attribute, SprintKey, CrouchKey}
- Predicates, exactly as contract section 1, read at each use:
  - Main gravity: `Config.Gameplay.Enabled and Config.Gameplay.Gravity.Enabled`
  - Main and the sampler: `Config.Gameplay.Enabled and (Config.Gameplay.Fall.Enabled or Config.Gameplay.Crit.Enabled)`
  - Landing damage: `Config.Gameplay.Enabled and Config.Gameplay.Fall.Enabled`
  - Double-tap W: `GAMEPLAY.Enabled and GAMEPLAY.Sprint.Enabled`, with GAMEPLAY = Config.Gameplay
  - Sprint drop: `GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled`
- Authority:
  - The server owns every landing, its damage, the crit probe's answer and the gravity.
  - The client owns only its local wish to sprint. It still sends only the stance's name, and the server decides the speed.

INSTANCES CREATED:
- None. No Studio write was made. At runtime FallService creates no instance (RaycastParams is a datatype) and Stance creates none either.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes; StatsService and the profile are untouched)

FIXES APPLIED:
- N/A

## What changed, function by function

Each entry gives the reason for the change, why the off path is unchanged, and how a play test sees it.

**FallService (new; nothing requires it with the switch off)**
- **Init()** — idempotent.
  - What it does:
    - calls CombatService.SetAirProbe first, so a CombatService that lacks it throws before anything else is connected;
    - creates one Exclude RaycastParams with RespectCanCollide;
    - connects MatchEvents "Spawned", which drops the participant's track so the next sample starts a new life;
    - connects Participant.OnRemoving, which drops the track;
    - starts one Heartbeat sampler.
  - Off path: Main does not call it.
  - Play test: `require(ServerScriptService.Server.Services.FallService).Debug(player)` returns tracked = true while the player is in a playing match.
- **onHeartbeat / tick / sample** — the 20 Hz tracker.
  - Each period:
    - the ray filter is set to Participant.AllCharacters();
    - every participant of every "Playing" match with match:IsAlive(p) is sampled;
    - tracks that were not sampled are dropped, so Falling is false for the dead, the lobby and ended matches, and nothing grows.
  - Floor: one ray from feet + RayUpStuds down RayUpStuds + RayDownStuds. Grounded when `feet - hitY <= GroundStuds`.
  - Vertical speed is the feet delta between two samples. AssemblyLinearVelocity is not used.
  - Take-off: AirSince is the last standing sample, and PeakY starts at the standing feet.
  - Resets, each making PeakY = feet and AirSince = now:
    - every sample of the SpawnGraceSeconds that start at a track's first sample;
    - a root move of more than TeleportStuds between samples.
  - Landing damage is queued during the walk and dealt after it, and only if the match is still Playing and the body is alive. A death's listeners therefore never run inside the loop over match.Players.
  - With both Fall and Crit off, the sampler idles and clears its tracks.
  - A sample error is caught by pcall and warned once.
  - Off path: never connected.
  - Play test: Debug(p).airborne, peakY and vy follow a jump. airSeconds is about 0.55 s for a flat jump at gravity 115.
- **land / landingDamage** — damage = `max(0, floor((peakY - floorTop) / BLOCK - SafeBlocks + Epsilon)) * PerBlock`.
  - It is dealt only when all of these hold:
    - damage > 0;
    - the Fall predicate;
    - not broken.Fall;
    - fallDamageOn(match.Mode.Id), the exact lookup from contract section 6;
    - match.Data.Released ~= false.
  - The call is `CombatService.Damage(p, damage, nil, true, "fall")`. A nil attacker leaves lastHits alone, so GetKiller credits the last hitter within KillCreditWindow (10 s). I checked this in the mirror: CombatService.Damage only writes lastHits when `attacker and attacker ~= victim`.
  - Off path: none.
  - Play test in Bed Wars:
    - a 4-block drop costs 5 health; a 7-block drop costs 20;
    - the victim flinches, because AnimationCues cues HitFlinch on any Damage;
    - no hit sound plays (AudioEvents forwards melee only).
- **FallService.Falling(p)** — the air probe. True when all hold:
  - the participant is tracked, airborne and still on the same character;
  - `now - AirSince >= Crit.MinAirSeconds`;
  - `Vy < -Crit.MinFallSpeed`;
  - `PeakY - FeetY >= Crit.MinDrop`.
  - It does not read the Crit predicate, as the contract says.
  - Off path: never registered.
  - Play test: a hit in the falling half of a jump is a crit; a grounded hit is not.
- **FallService.Debug(p)** — read only. Returns { tracked, airborne, airSeconds, peakY, feetY, vy, graceLeft, lastDamage }.
  - lastDamage is what the last landing came to before the gates (issue #6).
- **FallService._Break(name, on)**
  - It asserts Config.IsStudio and asserts the name is "Fall" or "Grace", then sets `broken[name] = if on then true else nil`.
  - "Fall" stops all landing damage; Falling keeps working.
  - "Grace" stops the grace window and the teleport reset. The reset at Spawned stays.

**Main.server**
- **The two new guarded blocks** (the contract 2.12 text, verbatim):
  - `workspace.Gravity = Config.Gameplay.Gravity.Value` under the Gravity predicate;
  - FindFirstChild("FallService"), then `pcall(require(module).Init)` and a warn, under the sampler predicate.
  - They sit after the StanceService block and before BotService.Init. CombatService.Init and MatchService.Init ran earlier.
  - Off path: both conditions are false, so there is no gravity write and no require. The only other byte change is the header comment.
  - Play test: `workspace.Gravity` reads 115 on the Server and the Client, and a jump is floatier (about 0.55 s in the air against 0.42 s).
  - Main ends with `print` and has no final `return`. It is a Script, like the live one; the final-return rule is the ModuleScripts' rule.

**Stance.luau**
- **onDoubleTapKey (new; called first in onInputBegan)**
  - Under the Sprint predicate and `DoubleTapW == true`, for `KeyCode == DoubleTapKey`, alive and not hidden, a second press within DoubleTapSeconds calls startSprint() and clears the first press. Otherwise the press time is stored.
  - A processed press is refused only while typing(): a focused TextBox, or the TextChatService chat bar's IsFocused, read under pcall. This is a deliberate deviation from the contract (issue #2).
  - startSprint already refuses while crouched.
  - Off path: it returns on its first test, and the SprintKey and CrouchKey branches are byte-identical.
  - Play test:
    - W, W within 0.3 s takes the speed from 16 to 20.8, and the character's Stance attribute reads "Sprint";
    - one W press does nothing new;
    - typing "ww" in chat does nothing.
- **readServerStance (new)** — called from the character's GetAttributeChangedSignal(Stance) and again in onHeartbeat, just before sendLatest, under the Knockback predicate.
  - It sets `sprinting = false` only when all of these hold:
    - the Knockback predicate;
    - local sprinting;
    - the last stance this client sent was Sprint;
    - the last reading was Sprint;
    - the new reading is Walk.
  - A Walk the client asked for itself (lastSent Walk, for example a quick stop then a re-tap) is not treated as the server's.
  - The read before the send closes a frame-order race. If a deferred signal ran after sendLatest, the client could re-send Sprint right after EndSprint, and the next hit would get the sprint bonus again without a new tap.
  - Off path: the drop condition needs GAMEPLAY.Enabled, so only the private serverStance local moves.
  - Play test: after a sprinting hit on a bot, the attacker's Stance attribute turns Walk and stays Walk, and Stance.Debug().sprinting is false until a new tap.
- **sendLatest** — one added line, `lastSent = want`, before FireServer. Off path: a write to a local; the same remote calls.
- **onCharacter** — added lines only:
  - it disconnects the previous watcher and clears lastSent and serverStance at the start;
  - it connects this character's Stance attribute watcher after the existing humanoid and root guards, beside Died:Once.
  - Off path: a watcher that changes nothing.
- **onHeartbeat** — the guarded readServerStance call. Off path: the guard is false.
- **Header** — a Wave 1 paragraph. Module scope gains `GAMEPLAY = Config.Gameplay` (the same table, per contract 0.2), TextChatService, and four locals.

## C124 at gravity 115 (ArenaHarness reach formula against the real sets)

**Method**
- The formula is ArenaHarness reachOf: `Reach(drop) = MaxSpeed * (v/g + sqrt(2 (JumpHeight + drop) / g))`, with `v = sqrt(2 g JumpHeight)`, MaxSpeed = Config.Stance.MaxSpeed 24 and JumpHeight 4.3. Reach scales with 1/sqrt(g), so it grows by sqrt(196.2 / 115) = 1.306.
- The flat reach goes from 10.05 to 13.13 studs.
- The gap is isleReach's: the XZ distance from the isle's GetBoundingBox AABB to the mode's KeepOut box (MetaConfig ArenaDecor.Modes.<Mode>.KeepOutCells). The top is the box top, or REACH_TOP (TNT Run and Spleef 0).
- Isle geometry was read in Studio Edit with a read-only chunk over ServerStorage.ArenaDecor.<Mode>. Every set pivot is the identity, and workspace.Gravity reads 196.2 today.
- At 196.2 every isle passes. The tightest margin is Training Yard, 0.96 studs.

**Into reach at gravity 115: 19 Backdrop isles in 3 modes.** C124's Sets mark fails at gravity 115 until they move.

| Mode | Isle (ids) | Surface | Drop | Gap now | Reach 196.2 | Reach 115 | Margin at 115 |
|---|---|---|---|---|---|---|---|
| Bed Wars | Team1.Home .. Team4.Home | -6 | 78 | 30.00 | 27.01 | 35.28 | -5.28 |
| Bed Wars | Diag@0/90/180/270 | -18 | 90 | 33.94 (corner) | 28.56 | 37.30 | -3.36 |
| Sky Wars | Pillars@0/90/180/270 | 15 | 75 | 29.70 (corner) | 26.60 | 34.75 | -5.05 |
| Sky Wars | Ruin@0/90/180/270 | -12 | 102 | 39.00 | 30.01 | 39.20 | -0.20 |
| Training | Yard | -3 | 51 | 24.00 | 23.04 | 30.10 | -6.10 |
| Training | SideE, SideW | -9 | 57 | 27.00 | 24.00 | 31.34 | -4.34 |

**Still clear at 115**
- TNT Run Quarry@×4: gap 34.21 against Reach 22.48, margin 11.72.
- Spleef Peak@×4: gap 30.00 against 20.47, margin 9.53.
- Every Far isle clears by more than 124 studs.
- TNT Mesa, Spleef Knoll and the Far isles above top 0 are exempt (surface ≥ top).
- Duels and Murder Mystery have no reach rule.

**The moves.** Each is the smallest whole-cell move outward that leaves at least 1.5 studs of margin at 115. "In reach again below g" is the gravity at which the moved isle would fail again.

| Isle | Placement row now | Placement row after | Gap after | Margin at 115 | In reach again below g |
|---|---|---|---|---|---|
| BW Home (team frame) | team.isles Home "pos": [0, -6, -189] | [0, -6, -198] | 39.00 | +3.72 | 94.1 |
| BW Diag | isles Diag "pos": [177, -18, 177] | [183, -18, 183] | 42.43 | +5.13 | 88.9 |
| SW Ruin | isles Ruin "pos": [174, -12, 0] | [177, -12, 0] | 42.00 | +2.80 | 100.2 |
| SW Pillars | isles Pillars "pos": [153, 15, 153] | [159, 15, 159] | 38.18 | +3.44 | 95.2 |
| TR Yard | isles Yard "pos": [0, -3, -111] | [0, -3, -120] | 33.00 | +2.90 | 95.7 |
| TR SideE | isles SideE "pos": [111, -9, 69] | [117, -9, 69] | 33.00 | +1.66 | 103.7 |
| TR SideW | isles SideW "pos": [-111, -9, 69] | [-117, -9, 69] | 33.00 | +1.66 | 103.7 |

Smallest moves that only just pass: Home 6 studs (margin 0.72), Diag 3 (0.89), Yard 9, Side 6, Ruin 3, Pillars 6.

**Rows seated on these isles ("on") move by the same vector:**
- **Bed Wars team rows, z - 9:**
  - Pillar_Stone [-6,-6,-183] and [6,-6,-183] -> z -192
  - {B} [-6,-6,-181.5] and [6,-6,-181.5] -> z -190.5
  - Tree_Large_Green [12,-6,-194] -> -203
  - Lantern_Post_A [0,-6,-180] -> -189
  - Rock_Medium [-13,-6,-193] -> -202
- **Bed Wars Diag:** Tree_Far_Green [177,-18,177] -> [183,-18,183].
- **Sky Wars Ruin, x + 3:**
  - Ruin_Arch [165,-12,0] -> 168
  - Tree_Large_Green [181,-12,11] -> 184
  - Rock_Boulder [178,-12,-14] -> 181
  - Rock_Medium [182,-12,-4] -> 185
  - Flagpole_Pennant [168,-12,10] -> 171
  - Bush_Green [171,-12,-9] -> 174
- **Sky Wars Pillars:** Pillar_Stone [149,15,149] -> [155,15,155]; Pillar_Stone [157,15,155] -> [163,15,161].
- **Training Yard:** all 18 "on Yard" rows move z - 9.
  - Tree_Large_Green, 4 × Target_Archery, 3 × Hay_Bale, Weapon_Rack, 2 × Training_Post, 2 × Fence_Timber_4, Lantern_Post_A, 2 × Pillar_Stone, 2 × Banner_Red.
  - Examples: Lantern_Post_A [0,-3,-100] -> [0,-3,-109]; Pillar_Stone [±10,-3,-121] -> [±10,-3,-130].
- **Training SideE / SideW:** Tree_Far_Green [±111,-9,69] -> [±117,-9,69].
- **Shapes file:** art/world/arena-isle-shapes.json "reach": { "maxSpeed": 24, "jumpHeight": 4.3, "gravity": 196.2 } -> "gravity": 115, so the generator refuses any isle still in reach.

**Why this is not a configRequest:**
- No Config, Theme or MetaConfig row holds an isle position. The positions live in art/world/arena-<mode>-placement.json.
- They reach Studio only through `python -I tools/world/make_town_art.py --arenas` and world/90_arena_art_lib.luau, which rebuilds ServerStorage.ArenaDecor.<Mode> in Edit (architecture-arenas.md section 6). That is world-builder work and a Studio write.
- ArenaDecor.luau clones whatever the sets hold, so it needs no code change, and I did not write it.
- The rebuild is safe at every prefix: gaps only grow, so C124 passes at 196.2 as well. It must land before step 13 (Gameplay.Enabled = true).
- ISLES_EXPECTED counts and part budgets are unchanged. DecorVersion changes with the file hash, and nothing pins it.

VERIFICATION:
- [x] Every file read back after its final write. Line counts: FallService 309, Main 245 -> 263, Stance 559 -> 646. --!strict is on line 1. ModuleScripts end with `return`; Main ends as the live Script does. Each file is LF only, no BOM, with a final LF, and under 200,000 characters (largest 21,015).
- [x] Off path: `diff orig new` shows no line removed or changed in Stance and only the header comment line changed in Main. All the new code sits behind the contract predicates.
- [x] Remote cross-reference: no new remote and no new argument from these files. Move_Stance is unchanged in shape, and its handler (StanceService.Request: RateLimiter, string, ACCEPTED, state) is unchanged (R1, R3).
- [x] Purchase-finished handlers: none touched (R2). ProcessReceipt assignments in place: unchanged by this work (0 added).
- [x] Every handler: Move_Stance keeps the RateLimiter, typeof, set and state checks (E5, R3). FallService has no remote.
- [x] DataStore: none touched (E4). SCHEMA_VERSION = N/A.
- [x] No magic numbers outside Config: every tunable is a Gameplay row; the only literals are the 0 / -math.huge initial values. No loadstring (E3), no permission flag (E2).
- [ ] Instances proved with search_game_tree / inspect_instance
      Not applicable: offline prep, nothing written to Studio.
- [ ] get_console_output clean
      Not run: no Studio write and no play session, by the task's rules.
- [x] StyLua 2.5.2 (pipeline\vendor\stylua.exe, games/voxelwars/stylua.toml): `--check` exits 0 on all three files after formatting.
- [x] Selene 0.29.0 (pipeline\vendor\selene.exe, games/voxelwars/selene.toml, std roblox): exits 0 with no findings. A probe file proved it reports planted faults.
- [ ] Luau strict type check
      No luau-analyze exists in the toolchain. Studio's Script Analysis will check it on apply. I checked the typed call shapes by hand against the Combat owner's draft: SetAirProbe((Participant) -> boolean)?, and Damage's 5th parameter is source.

ISSUES:
#1 [HIGH]: C124 fails at gravity 115: 19 Backdrop isles come into Reach
Location: ServerStorage.ArenaDecor.BedWars (Team1-4.Home, Diag@0/90/180/270), .SkyWars (Pillars@×4, Ruin@×4), .Training (Yard, SideE, SideW); source rows in T-Interactive/games/voxelwars/art/world/arena-{bedwars,skywars,training}-placement.json
Expected: every Backdrop isle's gap ≥ Reach(drop) at workspace.Gravity.   Actual: margins -0.20 to -6.10 studs at 115 (table above)
Impact: with the master switch on, a sprint-jump from the build edge can reach decor that looks like footing but is not solid, so the player falls through it. ArenaHarness C124 Sets fails.
Fix: world-builder — apply the placement and "on" row moves above and set arena-isle-shapes.json reach.gravity to 115. Then rerun make_town_art.py --arenas and rebuild the three sets with world/90_arena_art_lib.luau in Studio Edit under DevPlayLock, before step 13. Also update architecture-arenas.md section 1a's Reach table. design.md said this would be done "using ArenaDecor rows", but no such rows exist; neither Config, Theme nor MetaConfig holds an isle position.

#2 [MEDIUM]: A processed W press can still count toward the double tap (a deliberate contract deviation)
Location: StarterPlayer.StarterPlayerScripts.Controllers.Stance, onDoubleTapKey / typing
Expected (contract 2.10): the double tap is read after onInputBegan's processed guard.   Actual: a processed DoubleTapKey press is refused only while a TextBox or the chat bar has focus.
Impact: Roblox documents gameProcessedEvent as true for input bound through ContextActionService. The engine's control module binds W that way, so with the contract's placement double-tap W may never fire. I could not test this, because a play session is out of scope and Edit mode holds no PlayerModule. Typing is still ignored, as the brief requires, and the worst case if the chat bar's focus cannot be read is one local sprint that StopSeconds ends.
Fix: luau-reviewer / Game Master — confirm, or hand it back to restore the contract's placement. In the Studio stage, one play check settles it: in a Client chunk, log InputBegan's processed flag for W.

#3 [LOW]: The task text and the contract disagree on how the sprint drop triggers; the contract was followed
Location: Stance.readServerStance
Expected (task text): drop the sprint on a Combat_Hit whose attacker is ours.   Actual (contract decision 3): drop it on the server's Sprint -> Walk attribute change.
Impact: none. It follows StanceService.EndSprint exactly and stays today's build under _Break("Knockback"). I also made two refinements: lastSent, so a Walk the client asked for itself never drops a re-tap, and a read just before each send, which closes the frame-order race.
Fix: none needed; recorded for the reviewer.

#4 [MEDIUM]: The Fall mark's "dropped exactly 7 blocks" can read 15, not 20, if the harness teleports and then lets the bot fall at once
Location: ServerStorage.VoxelTest.GameplayHarness (Tests owner); FallService teleport reset
Expected: 20.   Actual: possibly 15.
Impact: a teleport reset puts the peak at the first sample after the teleport. A body falling from rest has dropped up to 0.5 × 115 × 0.067² ≈ 0.26 studs (0.086 block) by then, which is more than Epsilon 0.05 block, so floor(6.91 - 3 + 0.05) = 3 gives 15. The second part (25 blocks, then the death credit) and SpawnSafe's control (more than 0) are unaffected.
Fix: luau-scripter (Tests owner) — anchor the bot's root at the drop point, wait at least 2 × SampleSeconds, until Debug(p).tracked is true, graceLeft is 0 and peakY equals feetY, then unanchor. Also wait out the 2 s grace counted from the bot's first sample. The alternative is a Contract-owner row change, `Fall.Epsilon = 0.1`, which would also round a 6.9-block fall up to 7. I did not request it.

#5 [LOW]: The Crit mark needs two airborne samples
Location: GameplayHarness Crit mark (Tests owner)
Expected: the lifted attacker's hit 0.15 s later is a crit.   Actual: at 20 Hz, a hit 0.15 s after the lift has at least two samples behind it, but the first airborne sample reads the lift as a rise (vy about +160).
Impact: a player's replicated root can lag, which makes the mark flaky.
Fix: Tests owner — if it is flaky, hit 0.2 s after the lift, or wait until FallService.Debug(p).vy is below -MinFallSpeed. The probe asks about the attacker (contract 2.4), so the lifted one must be the one who swings.

#6 [LOW]: What FallService.Debug(p).lastDamage means
Location: FallService.Debug
Expected: the contract does not define it.   Actual: it is what the last landing came to, before the predicate, mode, cage and _Break gates.
Impact: a harness reading it as "dealt" would misread the controls. The "Damage" MatchEvents payload (source "fall", attacker nil) is the proof of what was dealt.
Fix: Tests owner — use the Damage event for dealt and lastDamage for "would have been".

#7 [LOW]: Grace counts from a life's first sample, not from the Spawned event
Location: FallService.sample
Expected (contract): every sample during SpawnGraceSeconds after Spawned.   Actual: Spawned drops the track, and the next sample (at most one period later, or when the match turns Playing after its first SpawnAll) starts the track and its 2 s grace. A new character seen without a Spawned also gets a fresh track and grace.
Impact: grace can only run slightly longer, never shorter, so SpawnSafe gains.
Fix: none; recorded.

#8 [LOW]: Gravity 115 also widens jump reach in the hub, outside C124
Location: the hub (workspace-wide gravity)
Expected: hub edges, roofs, statues and the Locker, Crates and Shop props are reachable only as designed.   Actual: a flat sprint jump at 16 × 1.3 goes from about 8.7 to 11.4 studs; at MaxSpeed 24, from 10.1 to 13.1.
Impact: players may reach ledges or out-of-bounds spots they could not reach before.
Fix: Game Master — the planned computer-player hub walk should try sprint-jumps at the Locker, Crates, statues and the island edge.

#9 [LOW]: Harness pins that sum Damage events will now see "fall" events in Bed Wars, Sky Wars, Duels and Training
Location: BotHarness damage log and C01-C19 reruns; TrainingHarness damageSince and dummyDrive (Tests owner)
Expected: melee-only tallies.   Actual: bots knocked off islands, and dummies or owners dropped by harness teleports of 20 studs or less, can land a "fall" hit.
Impact: a check that sums Damage without filtering by source could miscount.
Fix: Tests owner — filter by `source == "melee"` where a check means melee.

#10 [LOW]: Feel notes, not bugs
- A fall plays HitFlinch but no hurt sound: AudioEvents forwards melee only.
- Jumping just as the Sky Wars cage opens lands about 4.4 blocks lower and costs 5 health, as a full drop does. Idle players take 0, which is what SpawnSafe measures.
Fix: none in Wave 1. A fall sound would be a feature for next_planned.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts (1 new, 2 modified; ArenaDecor unchanged), 1,218 lines (309 + 263 + 646)
READY FOR REVIEW
