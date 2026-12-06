=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), NOT USED: offline prep, no Studio call of any kind
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\build-explosives.md
Architecture: r3w2\design.md (Wave 3 builder), the plan's "Wave 2" and "Wave 3" sections, r3w1\contract.md, r3w2\contract.md (sections 0, 1.1, 2.3, 3.3-3.5, 3.7, 6, 8, 10)
Mode: E cross-cutting (Wave 3 B3, TNT: one feature across ExplosionService, VoxelService and Main.server; server only)
Task: Build Wave 3 B3: ExplosionService (prime, flash, fuse, blast), VoxelService.SetPlaceHook and the primed-break refusal, Main's guarded init, _Break("Prime").

SCRIPTS CREATED:
- ServerScriptService.Server.Services.ExplosionService (ModuleScript, 320 lines, 11,229 bytes) — TNT: Prime on place, flash, fuse, then the blast (blocks by Power, Resistance and ray shielding; characters through CombatService.CanDamage / Damage / Knockback); Init sets VoxelService's place hook; _Break("Prime") is Studio's control. File: ROOT\new\ServerScriptService\Server\Services\ExplosionService.luau

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.VoxelService (ModuleScript, 610 -> 637 lines) — PlaceHook type, SetPlaceHook export, handlePlace keeps SetBlock's record and calls the hook in a pcall after the Place event, handleBreak refuses a primed record with "primed"; header documents it [rewrite of the whole Source from orig, six exact hunks; every other byte identical]
- ServerScriptService.Server.Main (Script, Main.server.luau, BASE r3w1\new, 263 -> 278 lines) — the guarded ExplosionService init (contract 3.7) after the FallService block, before BotService.Init(); header boot order gains "Explosion (Explosives)" [rewrite of the whole Source from orig, two exact hunks; every other byte identical]

Hashes (sha256, first 16 hex): orig VoxelService 48b23d0be02a3b4b, orig Main 6834d162f46ca581 (both byte-identical to BASE by cmp); new ExplosionService 8d6f4f2adece3b12, new VoxelService e111f6d3e4e72dbf, new Main 16f93902116a4902.

REMOTES:
- None (no new remote, no argument change; the blast reaches players only through existing server-to-client sends: Block_Changed via AudioEvents, Combat_Hit via AudioEvents' Damage path (melee only, so a blast sends none), Combat_Knockback via CombatService.Knockback)

INTERFACE CONTRACT:
- Attributes: none new. record.Data.Primed (boolean?, voxel record data) set and cleared by ExplosionService only; read by VoxelService.handleBreak and ExplosionService
- Config keys (all already in r3w2\new Config.luau, contract 2.3; nothing requested): Config.Explosives.Enabled, .Block = "TNT", .DamageSource = "explosion", .Fuse = 3, .FlashEvery = 0.25, .FlashColor, .FlashMaterial = Neon, .RadiusBlocks = 3, .Power = 4, .Damage = 60, .SelfScale = 0.5, .KnockOut = 45, .KnockUp = 30, .RayStepBlocks = 0.25, .Resistance; Config.Modes.BedWars.Explosives = true; Config.BLOCK; Config.IsStudio
- Exports used: VoxelService.Get / Remove / SetPlaceHook / Record / PlaceHook; CombatService.CanDamage / Damage / Knockback (Knockback opts { attacker }); MatchEvents.Fire; Participant.Root / IsPresent
- Events fired: "BlockChanged" { match, actor, kind = "Break", blockId, position } per broken block, the TNT's own included, actor = the placer while present; "Damage" through CombatService.Damage with source "explosion", itemId "TNT"; "Knockback" through CombatService.Knockback; NEW "Explosion" { match, placer, position, broken, hit }
- Authority: the server owns everything here: whether a placement primes, the fuse, every block break, every damage number, the credit and the throw. No client input reaches ExplosionService; the only path in is VoxelService's validated placement (reach, line of sight, the 14/s rate, bounds, CanPlace spawn cells, occupancy, Take, all unchanged)

INSTANCES CREATED:
- None (offline; at apply time the only new instance is the ExplosionService ModuleScript itself under ServerScriptService.Server.Services, write order step 2)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes: primed state lives on the match's voxel records)

FIXES APPLIED:
- N/A

CHANGED FUNCTIONS (reason, off-path, how a test or a play sees it)

ExplosionService (new; contract 3.5)
- explosivesOn(modeId): the contract's exact predicate copy (Config.Explosives.Enabled, then Config.Modes[modeId].Explosives == true). True only for "BedWars"; Training is not a Modes row.
- ExplosionService.Prime(match, placer, record): returns at once unless explosivesOn(match.Mode.Id), not broken.Prime, record.Type == Explosives.Block and match.State == "Playing" (plus: an already primed record returns, so a double call never starts two fuses). Then Data.Primed = true, remembers Material and Color, toggles them with FlashMaterial / FlashColor at once and every FlashEvery through a task.delay chain, and arms task.delay(Fuse, fuseEnd) in a pcall that warns. It never yields.
- flash (closure): stops when Data.Primed is no longer true, the record is no longer VoxelService.Get(record.Key), or the fuse time has passed.
- fuseEnd: abandons unless the record is the same, the match is Playing, explosivesOn and not broken.Prime; an abandoned record still in the world becomes the inert TNT again (Primed nil, Material and Color restored).
- blast: (1) the TNT's own Remove and Break event; (2) every integer offset within RadiusBlocks decided on the world as it is (breaks + shielded); (3) each target re-checked as still the same record, then Remove and Break event, actor = placer while Participant.IsPresent; (4) decideHits, then for each hit while the match is still Playing and the victim still alive: CombatService.Damage(victim, amount, attacker, false, "explosion", "TNT") and, unless Mode.NoKnockback, CombatService.Knockback(victim, flatDir * KnockOut + (0, KnockUp, 0), { attacker }); (5) the "Explosion" event.
- breaks: Placed, same ArenaId, not "Bed" or "Chest", not Blocks[Type].Unbreakable, not another primed TNT, Power * (1 - d / R) > (Resistance[Type] or 0), not shielded.
- shielded: samples the cell line every RayStepBlocks (math.round per component), skipping both end cells; any record of Resistance math.huge (Glass, Obsidian) shields. A non-positive RayStepBlocks counts as shielded (no endless loop, nothing breaks through).
- decideHits: alive participants of match.Players (cloned) with a root within RadiusBlocks * BLOCK studs, amount = Damage * (1 - d / Rs) > 0; the placer gets amount * SelfScale with no attacker (never his own kill credit, lastHits untouched); anyone else only when CombatService.CanDamage(placer, p), credited to the placer (teammates are neither hurt nor thrown; a placer who left hurts nobody, but his blast still breaks blocks).
- ExplosionService.Init(): idempotent; asserts CombatService.CanDamage / Knockback and VoxelService.SetPlaceHook exist (a partly applied wave fails inside Main's pcall and TNT stays inert, never a blast that errors halfway), then VoxelService.SetPlaceHook(ExplosionService.Prime).
- ExplosionService._Break(name, on): the house pattern (assert Config.IsStudio, broken[name] = if on then true else nil). "Prime": Prime does nothing, and a running fuse ends inert.
- Off-path: nothing requires the module unless Main sees Config.Explosives.Enabled at boot. Its module scope creates and connects nothing (locals only). Even if required and Init'ed, Prime and fuseEnd recheck explosivesOn at each placement and fuse end.

VoxelService (contract 3.4)
- type PlaceHook, local placeHook, VoxelService.SetPlaceHook(fn?): one hook; nil clears it.
- handlePlace: every check unchanged and in its order; SetBlock's return is now kept as `record`; the "BlockChanged" Place event fires as before; then, only when a hook is set and the record exists, pcall(hook, match, player, record), warning on failure; returns true, "ok" as before. Off-path: placeHook is nil unless ExplosionService.Init ran (Main, Explosives on at boot), so the only difference is a local binding: identical behaviour.
- handleBreak: right after "noblock", `if record.Data.Primed == true then return false, "primed" end`. Off-path: only ExplosionService.Prime writes Data.Primed, and record.Data is always a table (SetBlock: `o.Data or {}`), so the check never fires and never errors: identical behaviour. "primed" is a fixed server reason, like every reason never sent to a client.
- Header: the Wave 3 lines.

Main.server (contract 3.7)
- After the FallService block, before BotService.Init(): `if Config.Explosives.Enabled then` FindFirstChild("ExplosionService"), IsA ModuleScript, pcall((require(module) :: any).Init), warn "[Main] ExplosionService failed; TNT stays an inert block:". Read once at boot (ExplosivesPreview makes it true in a Studio session). Off-path: false at boot, nothing else runs. Main reads nothing of Config.Loop.
- Header boot order: "... Gravity, Fall (Gameplay) -> Explosion (Explosives) -> Bot -> ...".

How a test or a play sees it (C171 Tnt, contract 3.9, with ExplosivesPreview on)
- Control: ExplosionService._Break("Prime", true), place TNT: no Data.Primed, VoxelService.Request(player, "Break", key) is "ok" at once (TNT Hardness 0), no "Explosion" event.
- Real: place TNT: it flashes Neon white; Request "Break" during the fuse answers "primed"; after Fuse seconds: placed Wool within the radius gone; placed Glass (Resistance math.huge), End Stone 2 blocks away (4 * (1 - 2/3) = 1.33, not above 3), the bed (Type "Bed", BedAlive stays true) and map Grass (Placed false) stay; a block behind Glass stays; a bot 2 blocks away takes about Damage * (1 - 6/9) = 20 before armour, credited to the placer (lastHits), and is thrown 45 out and 30 up; a bot 12 blocks away (36 studs > 9) is untouched; a bot on 10 HP dies and HandleDeath's GetKiller credits the placer. The "Explosion" event carries broken (TNT included) and hit counts for the harness.
- In play (Bed Wars): buy TNT for 4 Gold (BedWars owner's row), place it beside an enemy's wool wall: it flashes for 3 s, the wool breaks with sound and debris, nearby enemies are hurt and thrown; in Training and Sky Wars a TNT is the inert block it is today.

VERIFICATION:
- [x] orig copies byte-exact (cmp against BASE: mirror VoxelService, r3w1\new Main.server); new files written in full; --!strict on line 1 of all three; a final return in ExplosionService
- [x] LF only, no BOM, a final LF (Python byte count: 0 CR in all three)
- [x] StyLua 2.5.2 --check with games/voxelwars/stylua.toml: clean on all three; Selene 0.29.0 with games/voxelwars/selene.toml (std roblox): 0 errors, 0 warnings, 0 parse errors
- [x] Under 200,000 characters (largest 19,149 bytes)
- [x] Remote cross-reference: no remote added or changed (R1-R3 untouched)
- [x] Purchase-finished handlers: none touched; ProcessReceipt assignments in place: 0 in these files (no money anywhere)
- [x] No new handler; the placement path keeps VoxelService's rate limit (Config.MaxBlockActionsPerSecond) and every check (E5, R3)
- [x] No DataStore call (E4 N/A); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Config: every tunable is a Config.Explosives row; local constants are identifiers or the contract's literal epsilon (PLAYING, BED_BLOCK, CHEST_BLOCK, MIN_THROW_FLAT = 0.01); no loadstring (E3); no permission flag (E2)
- [x] Cross-file names checked against r3w2\contract.md and against the Combat owner's r3w2\new CombatService.luau as written at 16:30 (CanDamage(attacker, victim): boolean, Knockback(victim, velocity, opts: KnockbackOptions?), KnockbackOptions { held?, attacker? })
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline prep: no Studio call allowed. The Game Master proves the ExplosionService ModuleScript at apply time.
- [ ] get_console_output clean
  Offline prep: no Studio call allowed.
- [ ] Luau strict type analysis
  No luau-analyze in pipeline/vendor; types were checked by reading. Studio's Script Analysis will flag CombatService.CanDamage / Knockback in ExplosionService between write steps 2 and 4 (until the Combat write lands); runtime is unaffected, since nothing requires ExplosionService before Main at step 9.

ISSUES:
#1 [MEDIUM]: The TNT shop row and the bot refusal are the BedWars owner's, not in my files
Location: ServerScriptService/Server/Modes/BedWars.luau (Mode.ExtraCatalog, Mode.CanBuy)
Expected: Config.Explosives.Shop in ExtraCatalog only while explosivesOn(match.Mode.Id); CanBuy refuses a bot any entry with Id == Config.Explosives.Shop.Id (contract 3.2.1, 3.2.3, section 7)   Actual: the task text lists both under B3, but the owner table gives BedWars.luau to the BedWars owner. In r3w2\new\...\BedWars.luau as of this writing: explosivesOn at line 91, the row at 186-187, the bot refusal at 713
Impact: without them Bed Wars sells no TNT (nothing to prime), or a bot could buy it
Fix: integrator — confirm the BedWars owner's final file keeps those three; nothing for luau-scripter (Explosives) to write

#2 [LOW]: Main's guard depends on Config's write landing first
Location: ServerScriptService/Server/Main.server.luau, `if Config.Explosives.Enabled then`
Expected: Config (write step 1a) before Main (step 9); rollback in reverse (Main first)   Actual: the contract's exact form indexes Config.Explosives, which only the step-1a Config has; on a Config without it, Main would error at boot
Impact: none while the write order and the reverse rollback hold
Fix: integrator — keep step 1a before step 9, and on rollback revert Main before Config

#3 [LOW]: ExplosionService.Init needs the Combat owner's Wave 3 exports
Location: ServerScriptService/Server/Services/ExplosionService.luau, Init
Expected: CombatService.CanDamage and CombatService.Knockback present (write step 4) before Explosives is on at boot   Actual: Init asserts both and VoxelService.SetPlaceHook (step 5); a missing one fails inside Main's pcall with "[Main] ExplosionService failed; TNT stays an inert block"
Impact: by design, a partly applied wave leaves TNT inert instead of half-exploding; the Tnt marks would then fail with that warning in the output
Fix: integrator — apply steps 4 and 5 before turning on ExplosivesPreview; nothing to change in code

Beyond the contract's wording (no outcome changes in a normal blast; for the reviewer):
- Prime ignores a record that is already primed (one fuse per block, even when called twice).
- shielded counts a non-positive RayStepBlocks as shielded, so a bad row can never loop forever on the server.
- The blast's apply loop stops if the match leaves Playing mid-loop and re-checks IsAlive before each Damage (matters only with immediate signal behaviour, where a death could end the match in the loop).
- Each decided target is re-checked as VoxelService.Get(key) == record right before its removal (there is no yield in between, so this is a guard only).

WAITING ON AIDEN:
- None

TOTAL: 3 scripts (1 new, 2 modified), 1,235 lines
READY FOR REVIEW
