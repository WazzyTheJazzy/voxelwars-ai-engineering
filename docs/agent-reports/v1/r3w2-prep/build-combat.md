=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used: OFFLINE ONLY, no Studio call of any kind was made.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\build-combat.md
Architecture: r3w2\design.md, plus the plan's "Wave 2" and "Wave 3" sections; the law is r3w2\contract.md section 3.3
Mode: D extension (two exports added to one existing script, offline)
Task: CombatService gets the CanDamage and Knockback exports for ExplosionService. The Mode.MeleeDamage hook already exists, so it is not changed.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.CombatService (ModuleScript, 528 -> 581 lines). This adds CanDamage, Knockback and the KnockbackOptions type, plus their header lines. [insertions only: 53 lines added, 0 BASE lines changed or removed]
  - orig: r3w2\orig\ServerScriptService\Server\Services\CombatService.luau (byte-exact copy of r3w1\new, sha256 29854e05...8773)
  - new:  r3w2\new\ServerScriptService\Server\Services\CombatService.luau (sha256 ec986291...45c6, 21,399 characters)

CHANGED FUNCTIONS (each with its reason, the off-path argument and how a test sees it):
1. Header block (comment only). The contract says the header's API list gains the exports. It now names CanDamage and Knockback, and says a blast's damage gets its credit through Damage, lastHits and GetKiller.
   - Off path: it is a comment.
2. `export type KnockbackOptions = { held: boolean?, attacker: Participant? }` (NEW, after the Hooks type). This is the contract's type, name for name.
   - Off path: a type has no run-time effect.
3. `CombatService.CanDamage(attacker, victim): boolean` (NEW, line 217). ExplosionService uses it to ask whether a blast by the placer may hurt this character.
   - It returns false before Init (no hooks).
   - It returns false unless the victim's match exists, is "Playing", has the victim alive, and is also the attacker's match. The attacker need not be alive. A placer who left has no match, so he hurts nobody.
   - Then it calls the existing local `canDamage`: never himself, then the mode's CanDamage hook, else not the same team.
   - "Spawn protection": BASE has no separate spawn-protection check. It lives in the mode hooks (Duels' Grace, Sky Wars' cage release, Training's owner rule), and canDamage already calls them. Bed Wars has no hook, so its rule is the team rule.
   - The result is coerced `== true`, because SkyWars' hook can return nil.
   - It has no rate limit, reach, line of sight or hit immunity. Those belong to a swing (contract 3.3).
   - Off path: nothing calls it. With Explosives off, Main never runs ExplosionService.Init, and ExplosionService is its only caller (contract 8). No BASE line calls it either.
   - Test: in C171 Tnt, a bot 2 blocks away takes damage credited to the player (CanDamage true across teams). A teammate takes nothing (false for the same team).
4. `CombatService.Knockback(victim, velocity, opts?)` (NEW, line 235). It gives a push the server decided elsewhere (a blast), exactly as a melee hit gives it.
   - A non-finite velocity is no push.
   - `held = if opts and opts.held ~= nil then opts.held else (GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback)`. This is Wave 1's predicate read at the call, so `_Break("Knockback")` and a row write act at once.
   - held: the existing `heldKnockback`. A bot gets KnockbackHold.Apply(root, velocity). A player gets Combat_Knockback(velocity, true).
   - not held: the existing `knockback`, which is today's velocity set for a bot and today's one-argument FireClient for a player.
   - Then MatchEvents "Knockback" `{ victim, attacker }`, the existing shape. The attacker may be nil, which is safe in AnimationCues.onKnockback: Participant.Root(nil) is nil, so it skips the cue.
   - It does not check Mode.NoKnockback. The contract says the caller does (see ISSUES #1).
   - Off path: as for CanDamage, nothing calls it. It also adds no remote, no Net.Get and no connection.
   - Test: in C171 Tnt, the bot 2 blocks away moves at least 3 studs (KnockbackHold on the server). In play, a TNT throws an enemy player through his own client's held push, Wave 1's feel.
5. `attack` (the Mode.MeleeDamage hook): NOT changed. BASE (new lines 314-320) already calls `match.Mode.MeleeDamage(match, attacker, victim, itemId)` when the mode defines it, and runs the default expression otherwise. The task's "add the smallest hook if none exists" therefore needs no code (contract 3.2.4 and 10.4).
   - Test: the Upgrades mark reads (20 + 5) x (1 - armour) for a Wooden Sword with Keen, through BedWars' hook. A team without upgrades deals Wave 1's exact numbers.
6. Explosion kill credit: no change needed. `CombatService.Damage` already writes `lastHits[victim] = { By = attacker, At = os.clock() }` whenever `attacker ~= victim`, and GetKiller reads it. ExplosionService passes the placer as the attacker, and nil for the placer's own blast.
   - Test: the Tnt mark's bot on 10 HP dies, and the kill is credited to the player.

SWITCH RULE / OFF-PATH ARGUMENT:
- Byte identity: `diff orig new` shows zero removed or changed lines. Every BASE line, including attack, Damage, knockback, heldKnockback, Init and _Break, is byte-identical. The only additions are two module functions, one type and comments.
- No new module-scope side effects: no require, no connection, no Net.Get, no instance. The two new functions exist at require time and run only when called.
- With Config.Loop.Enabled false and Config.Explosives.Enabled false, the only caller (ExplosionService, behind Main's boot guard) is never initialised, and its Prime returns at once anyway. Every hit therefore takes BASE's path, so the file behaves exactly like Wave 1 switched on.
- This file reads no Loop or Explosives row, because the feature predicates live in its callers (BedWars, ExplosionService). The Gameplay.Knockback predicate inside Knockback is Wave 1's own expression, word for word. No Config.Gameplay row was added or read beyond the ones that already exist.

REMOTES:
- None new. Combat_Knockback (existing RemoteEvent, server->client, payload: velocity: Vector3, hold: true?) is fired by CombatService, through `heldKnockback` and `knockback`, which are unchanged. The new Knockback export reuses them, and the client handler is Wave 1's Interact and AudioCombat.

INTERFACE CONTRACT:
- Exports: `CombatService.CanDamage(attacker: Participant, victim: Participant): boolean`; `CombatService.Knockback(victim: Participant, velocity: Vector3, opts: KnockbackOptions?)`; `export type KnockbackOptions = { held: boolean?, attacker: Participant? }`. Both functions are called by ExplosionService only.
- Attributes: none new. Armor (existing) is still read in Damage.
- Config keys read: Config.Gameplay.Enabled, Config.Gameplay.Knockback.Enabled. Both exist in BASE, and both are read at the call.
- Events: MatchEvents "Knockback" `{ victim, attacker? }` (existing shape). "Damage" is unchanged, called by ExplosionService with source = Config.Explosives.DamageSource.
- Authority: the server decides every blast's victims (CanDamage), its push (Knockback) and its kill credit (lastHits). No client input reaches either export.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data touched)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] orig is a byte-exact copy of BASE (cmp IDENTICAL; both sha256 29854e05...8773). new has LF only (0 CR), no BOM, a final LF, --!strict on line 1, a final `return CombatService`, and 21,399 characters (< 200,000).
- [x] StyLua --check (games/voxelwars/stylua.toml): exit 0. Selene (games/voxelwars/selene.toml, std roblox): 0 errors, 0 warnings, 0 parse errors.
- [x] Diff orig -> new: insertions only (0 lines removed or changed).
- [x] Remote cross-reference: no remote added or changed (R1-R3 unaffected); E5 is unaffected (no handler added).
- [x] ProcessReceipt: not touched; 0 in this file.
- [ ] Strict type check
  No luau-analyze or luau-lsp is installed, and Studio was off limits. I reviewed the types by hand: `held` is boolean?, `attacker` is Participant?, canDamage(...) == true is boolean, and the exported type refers to the file's own Participant alias. The first Studio load (Edit console) is the real check.
- [ ] Instances proved in Studio
  OFFLINE ONLY; the Game Master applies this at write-order step 4.
- [ ] get_console_output
  OFFLINE ONLY.

ISSUES:
#1 [MEDIUM]: Mode.NoKnockback is the caller's check
Location: ServerScriptService/Server/Services/ExplosionService.luau (the explosives owner), the blast's characters step
Expected: the caller checks `not match.Mode.NoKnockback` before `CombatService.Knockback`, as contract 3.5 step 6 says. Actual: CombatService.Knockback does not check it, per contract 3.3. The task text listed NoKnockback among the reused checks; the contract, which is law here, gives that check to the caller.
Impact: a mode with NoKnockback would throw players if ExplosionService skipped the check. Today only Bed Wars has Explosives, so the risk exists only if a later mode row turns it on.
Fix: explosives owner. Keep the `if not match.Mode.NoKnockback then` guard around the Knockback call; the reviewer should confirm it is there.
#2 [LOW]: Parameter named velocity, not vector
Location: CombatService.Knockback, line 235
Expected: the contract spells the parameter `vector`. Actual: `velocity`, the name the file's own knockback and heldKnockback helpers use, which also avoids Luau's `vector` library name. The parameter is positional, so no caller or cross-file name changes.
Impact: none.
Fix: none needed.
#3 [MEDIUM]: Rebase if Wave 1's fix round touches CombatService
Location: BASE r3w1\new\ServerScriptService\Server\Services\CombatService.luau (mtime 11:53; the commit c1e42d54 notes say knockback hold and crit timing are being fixed)
Expected: the BASE used here is the one Studio will hold. Actual: it is unknown whether the fix round will change this file. Only FallService and GameplayHarness are declared frozen to it.
Impact: applying this new Source over a later Wave 1 fix would silently revert that fix.
Fix: Game Master or integrator. Before applying, compare sha256 of the live BASE with 29854e05...8773. If it differs, re-run `python -I <scratchpad>\r3w2-combat-tools\build_combat.py <ROOT>` after refreshing orig from the new BASE. That script inserts the three unchanged blocks at unique anchors (the `_Break("Knockback" | "Crit", on)` header line, the end of the Hooks type, and the comment above isSprinting), and stops if an anchor is not found exactly once.

WAITING ON AIDEN:
- None

TOTAL: 1 script, 581 lines
READY FOR REVIEW
