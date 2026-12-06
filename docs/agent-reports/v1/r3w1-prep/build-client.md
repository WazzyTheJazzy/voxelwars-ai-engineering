=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), READ ONLY, not touched
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\build-client.md
Architecture: r3w1\design.md (part 6) + plan "Wave 1: the fight and the fall" + r3w1\contract.md (sections 0, 1, 2.7, 2.8, 2.9)
Mode: E cross-cutting (the Client owner's slice), offline: full Sources to ROOT\new, nothing written to Studio
Task: FeelFx debris and crit sparks (pooled, not under the camera), Interact.OnMining, KnockbackHold.Apply in the Combat_Knockback handler under the switch, and the guarded FeelFx require in ClientMain.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.FeelFx (ModuleScript, 368 lines, 11766 chars, sha256 f48725dcb5944ae9...) — block chips, block-break crumbs and crit sparks. They are anchored cubes in a pool in a client folder, workspace.FeelFxDebris. File: ROOT\new\StarterPlayer\StarterPlayerScripts\Controllers\FeelFx.luau

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.Interact (ModuleScript, 1176 -> 1250 lines, 44706 chars, sha256 2d5abe09... -> 6cca55e8...) — adds OnMining and the held push on Combat_Knockback [rewrite of the full Source, made as woven edits; every untouched line is byte-identical]
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 182 -> 201 lines, 7297 chars, sha256 3fe57682... -> 1c6ab434...) — requires Config, adds the guarded FeelFx start, and ends with a final `return` [rewrite of the full Source; untouched lines are byte-identical]
- Origs (byte-exact copies of the mirror, checked with cmp): ROOT\orig\StarterPlayer\StarterPlayerScripts\Controllers\Interact.luau and ROOT\orig\StarterPlayer\StarterPlayerScripts\ClientMain.client.luau

REMOTES: (no new remote, and no client->server change)
- Combat_Knockback (RemoteEvent, server->client, payload: velocity: Vector3, hold: true?) fired by ServerScriptService.Server.Services.CombatService, handled by Controllers.Interact (validated: typeof Vector3, own root exists and IsA BasePart)
- Combat_Hit (RemoteEvent, server->client, payload: victim: Model, kind: string, armoured: boolean, attacker: Model?, crit: true?) fired by Services.AudioEvents, handled by Controllers.FeelFx (new listener beside AudioCombat; validated: crit == true, victim is a Model with a BasePart HumanoidRootPart)
- Block_Changed (RemoteEvent, server->client, payload unchanged: kind: string, position: Vector3, blockId: string, actor: Model?) fired by Services.AudioEvents, handled by Controllers.FeelFx (new listener beside AudioBlocks; validated: kind == "Break", typeof Vector3, string id with a Shared.Blocks row)

INTERFACE CONTRACT: (as contract.md fixes it; no name invented)
- Interact.OnMining(fn: (position: Vector3, normal: Vector3, blockId: string) -> ()), contract 2.7
- FeelFx.Init(interact: any), idempotent, contract 2.8
- KnockbackHold.Apply(root, kb), contract 2.2. It is called with two arguments, so rows default to the client's Config.Gameplay.Knockback
- Predicates, exactly as in contract section 1, through `local GAMEPLAY = Config.Gameplay` (the same table, read at each use):
  - Debris: `GAMEPLAY.Enabled and GAMEPLAY.Debris.Enabled`
  - Knockback: `GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled`
  - Crit: `GAMEPLAY.Enabled and GAMEPLAY.Crit.Enabled`
- ClientMain reads the Debris predicate once at boot (contract rule 0.2 exception)
- Config keys read: Gameplay.Enabled; Gameplay.Knockback.Enabled; Gameplay.Crit.Enabled; and Gameplay.Debris.{Enabled, BreakPieces, ChipPieces, ChipSeconds, Size, Speed, Gravity, Life, MaxParts, CritPieces, CritColor, ReducedScale, FolderName, ModuleWaitSeconds}. All exist in ROOT\new\ReplicatedStorage\Shared\Config.luau. Also Config.BLOCK (existing)
- Authority: the server owns every knockback vector and the `hold` flag, every crit decision and every block change. The client only moves its own root, which it already simulates. FeelFx is decoration local to this client and sends nothing.

INSTANCES CREATED: (all at run time, all local to this client, none in Studio)
- Workspace.FeelFxDebris (Folder, name from Debris.FolderName) — the pieces' home, never under the camera. FeelFx.Init creates it with the switch on, and makes it again if it is lost
- Workspace.FeelFxDebris.DebrisPiece (Part, at most Debris.MaxParts) — Anchored, with CanCollide, CanQuery, CanTouch and CastShadow all false. A parked piece has Parent nil
- (Combat owner's) HumanoidRootPart.KnockbackHold / KnockbackHoldAttachment — created on this client by KnockbackHold.Apply, only on a held push

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data touched)

FIXES APPLIED: N/A

CHANGED FUNCTIONS (reason / off-path argument / what a play test sees):
1. Interact, module scope: `GAMEPLAY`, `HOLD_MODULE`, `type HoldApi`, `hoverPoint`, `miningListeners`, `holdApi`, `holdFailed`.
   - Reason: the predicates, the lazily resolved KnockbackHold, and the hit point that OnMining reports.
   - Off path: values only. No new require, instance or connection at require time, so the module's load is today's.
2. Interact.OnMining (new).
   - Reason: contract 2.7. It registers a listener in a list, as OnLocalAction does.
   - Off path: ClientMain never requires FeelFx with the switch off, so nobody registers.
3. Interact `mined` (new local).
   - Reason: runs each listener through `task.spawn`, so a fault in an effect can never cut off the rest of `update` (the place and bridge logic after it).
   - Off path: never reached.
4. Interact `update`, two changes:
   - `hoverPoint = result.Position` beside `hoverNormal`, so OnMining reports this frame's hover ray hit point.
   - After the progress line: `if breaking and #miningListeners > 0 and GAMEPLAY.Enabled and GAMEPLAY.Debris.Enabled then mined(blockId) end`. It runs only in the timed-break branch. `breaking` is already nil on the finished frame, so finished breaks give no chip, and instant (`needed == 0`) and unbreakable (`math.huge`) breaks never reach it.
   - Off path: the `hoverPoint` write is an upvalue nothing reads. The `if` is false (no listeners, and the master switch is off). Every remote, highlight and place line is byte-identical.
5. Interact `heldPush` (new local).
   - Reason: resolves `Shared.KnockbackHold` on the first held push, with FindFirstChild plus a pcall'd require, then calls `Apply` in a pcall.
   - Fallback: if the module is missing or will not load, it warns once and latches `holdFailed`. If Apply fails, it warns. Either way it returns false, and the caller falls back to today's velocity set.
   - Why not a module-scope WaitForChild: ClientMain requires Interact synchronously, so a missing KnockbackHold would stall the whole client boot. The contract allows module scope; the lazy form is the stricter choice.
   - Off path: never reached.
6. Interact.Init's Combat_Knockback handler.
   - Reason: it reads `(velocity, hold)`. When `hold == true`, the Knockback predicate holds and `heldPush` succeeds, it returns. Otherwise it runs today's `root.AssemblyLinearVelocity = velocity`.
   - Off path: the server sends one argument with the switch off or under `_Break("Knockback")`, so `hold == true` is false and the handler runs today's line. Even a stray `true` meets `GAMEPLAY.Enabled == false`.
7. ClientMain.
   - The change:
     - `local Config = require(...Shared.Config)` next to Theme.
     - After the Polish block: `if Config.Gameplay.Enabled and Config.Gameplay.Debris.Enabled then task.spawn(...)`, with `WaitForChild("FeelFx", Debris.ModuleWaitSeconds)`, `IsA("ModuleScript")`, `pcall((require(module) :: any).Init(Interact))` and `warn("[ClientMain] FeelFx failed:", err)`, exactly as in contract 2.9.
     - A final `return`.
   - Off path:
     - Config is already the first require of Hotbar, the very next line, so the load order is unchanged.
     - The `if` is false, so no task is spawned and FeelFx is never required.
     - The `return` is the last statement and does nothing.
8. FeelFx (new, everything).
   - Chips: OnMining, paced by ChipSeconds, ChipPieces from just out of the face, thrown within a right angle of its normal.
   - Break: Block_Changed "Break", BreakPieces from inside the block at its centre, thrown upward.
   - Sparks: Combat_Hit with `crit == true` and the Crit predicate, CritPieces of CritColor (Neon) at the victim's HumanoidRootPart, thrown in every direction.
   - Every handler, and every Heartbeat step, checks the Debris predicate first. Switched off at run time, the step destroys every piece, parked ones too, and disconnects.
   - Motion: up to Speed, falling at Gravity, at rest on the floor top found by one downward ray per burst.
     - The ray is RespectCanCollide and excludes this player's character and a crit's victim.
     - Its length is Speed·Life + ½·Gravity·Life², so it needs no new row. With no hit (the void) the pieces fall freely.
     - Pieces shrink to nothing over Life.
   - Pool: at most MaxParts. A burst past that takes the oldest piece in flight. A part found destroyed is dropped from the count.
   - Reduced motion: `UIKit.Reduced()` gives `max(1, floor(n x ReducedScale))` pieces.
   - The Heartbeat connection exists only while pieces are in flight.
   - Block_Changed and Combat_Hit exist only with Theme.Polish.Enabled (Shared.Net), so FeelFx connects them only then; without Polish only the chips run.
   - Off path: not required at all.

HOW A PLAY TEST SEES IT (switch on: Gameplay.Enabled plus each feature's Enabled):
- Held knockback (B1, KnockPlayer):
  - A bot's hit throws the idle player's root about 6-11 studs, not about 1.
  - An execute_luau Client read of `player.Character.HumanoidRootPart:FindFirstChild("KnockbackHold")` finds a LinearVelocity for at most MaxHoldSeconds (0.45 s) after the hit, then none.
  - Under `CombatService._Break("Knockback", true)` the server sends one argument, so no LinearVelocity appears and the throw is today's.
- Chips: hold LMB on a timed block (Wool by hand, 0.6 s). `#workspace.FeelFxDebris:GetChildren()` rises by ChipPieces about every 0.15 s while the progress shading fills.
- Break: the break adds BreakPieces (10) at the block, for any player's or bot's break in the match (Polish on).
- Sparks: an airborne melee hit that the server calls a crit puts CritPieces (6) pale-yellow glowing cubes at the victim's root, on every client in that match.
- Pieces: all of them are gone within Life (0.7 s), and the folder never holds more than 90.
- Switch off: no `workspace.FeelFxDebris` exists and no piece ever appears. Nothing sits under the camera, so C69's camera count is unchanged in both states.

VERIFICATION:
- [x] Every file read back after writing; line counts as above; `--!strict` on line 1; a final `return` in all three (Interact `return Interact`, FeelFx `return FeelFx`, ClientMain `return`)
- [x] LF only (0 CR), no BOM, a final LF, all three. Every Source under 200,000 chars (largest 44,706)
- [x] Remote cross-reference: the client fires nothing new. Combat_Knockback's 2nd arg and Combat_Hit's 5th arg match contract section 5. The Block_Changed shape is unchanged (VoxelService.luau ~467/527 sends the block centre on Break)
- [x] Purchase-finished handlers: none touched (R2 N/A); ProcessReceipt assignments in place: unchanged (not in these files)
- [x] Every client handler type-checks its arguments (`typeof`/`type`, IsA, the row exists). There are no server handlers in these files (E5, R3 N/A)
- [x] No DataStore (E4 N/A); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Config:
  - Every tunable is a Debris/Knockback/Crit row read at use time.
  - The named non-tunable constants are `TAU = 2 * math.pi`, `SPARK_MATERIAL = Enum.Material.Neon`, `PIECE_NAME`, `BREAK` and `HOLD_MODULE`.
  - Interact's existing `0.65` is untouched.
  - No loadstring (E3); no permission flag (E2)
- [x] StyLua 2.5.2 (T-Interactive/pipeline/vendor/stylua.exe, --config-path games/voxelwars/stylua.toml): formatted, then `--check` clean on all three. The origs were also clean
- [x] Selene 0.29.0 (T-Interactive/pipeline/vendor/selene.exe, games/voxelwars/selene.toml, std roblox):
  - 0 errors, 0 warnings, 0 parse errors on the three new files, and the same on the origs.
  - Selene was proved live: a probe file with an undefined global and an unused local reported both.
  - Run in my own lint folder, C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1-client-lint (outside ROOT, holding copies only).
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: Studio is read-only and the instances are created only at run time with the switch on. The Studio stage proves them.
- [ ] get_console_output clean
  Not run: nothing was written to Studio.

ISSUES:
#1 [LOW]: Chips and crumbs take the Blocks row colour, not the placed part's colour
Location: FeelFx.luau `blockLook`; contract 2.8 "Colour"
Expected: chips the colour of the block he sees. Actual: chips the colour of `Blocks[blockId].Color`. Team wool is placed with a team colour (mode.BlockColor), so chips from red wool are white. Leaves have a Tint under their texture.
Impact: cosmetic, and only with the switch on. Bed Wars defences are mostly team wool, so it is the common case Aiden will see.
Fix: contract owner — amend 2.7/2.8 so that `Interact.OnMining` also passes the block part (or its Color) as a fourth argument, and FeelFx keeps the last mined colour per cell for the following Block_Changed "Break". No remote change is needed. I built it exactly as the contract reads today.

#2 [LOW]: A final `return` in a LocalScript
Location: ClientMain.client.luau:201
Expected: the task's hard rule says "a final return". Actual: added, but no Script or LocalScript in the mirror (Main.server, Animate.client, ClientMain.client) had one before.
Impact: none at run time.
Fix: integrator — decide one convention for Scripts and LocalScripts and tell the Movement owner (Main.server.luau) to match. Dropping the line from ClientMain is a one-line change.

#3 [LOW, information for Tests owner]: tKnockSweep cannot retune the client-side hold rows
Location: Interact's KnockbackHold.Apply call (rows default to the client's Config.Gameplay.Knockback)
Expected / Actual: tKnockSweep writes only the server's H, V and SprintBonus, which the server bakes into the vector it sends, so those sweep correctly for players. KeepOld, AirKeepPerSecond, Min/MaxHoldSeconds and MaxForce for a player's own root come from the client's copy of Config. Only a Config Source write changes them.
Impact: a KnockPlayer band miss that needs one of those rows cannot be swept as data on the server.
Fix: Tests owner — note it in tKnockSweep's evidence, and tune those rows only by a Config write.

#4 [LOW]: Sparks use `Enum.Material.Neon` as a named constant, not a Config row
Location: FeelFx.luau `SPARK_MATERIAL`
Expected / Actual: it is a visual enum, not a number, and the Debris rows have no material.
Impact: none.
Fix: if the reviewers want it as data, contract owner: add `CritMaterial = Enum.Material.Neon` to `Gameplay.Debris` and to `DebrisRows`, and I read it in place of the constant.

#5 [NOTE]: FeelFx's Block_Changed and Combat_Hit feeds exist only with Theme.Polish.Enabled
Location: FeelFx.Init
Why: Shared.Net creates those two remotes only under Polish, and Net.Get would wait 10 s and then assert.
Impact: none. The live build runs Polish on, and contract rule 0.6 accepts it.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts (1 new, 2 modified), 1819 lines (FeelFx 368, Interact 1250, ClientMain 201)
READY FOR REVIEW
