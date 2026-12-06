=== SCRIPTER REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, spec step A4 part 5 of 5 (Edit mode only)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-a4-5.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 10, 11, 12, 13, 20, 21, 22; Harness; Checks C152; PLAY-TEST WALKTHROUGH; Config table; Existing System Interactions; Risk Areas), amending architecture-kit.md 8a, architecture-wardrobe.md 2a and reports/v1/game-master-class-kits-amendments.md A3
Mode: E cross-cutting (A4 step 13: the new C152 check, server and client, each file with Mode D discipline)
Task: add C152 (WearHarness with its 10 marks, wired into MetaHarness like WardrobeHarness) and WardrobeProbe's five C152 client readings

Run start: list_roblox_studios returned the same id (bdf0a278-..., "VoxelWars (placeId: 102398406188704)"), and get_studio_state showed Edit only. I hashed every file I read or touched in Studio before writing. Each one equalled its source copy: the mirror for the untouched files, and the A4-1 to A4-4 prepared files for theirs. MetaHarness was 134744/1393927827 and WardrobeProbe 49186/1101680677. Neither WearHarness nor WearHarnessMarks existed. I prepared every file offline. Each one is StyLua-clean (stylua 2.5.2, the voxelwars stylua.toml) and Selene-clean (std roblox: 0 errors, 0 warnings, 0 parse errors). I listed the studio id again just before the first write, and it had not changed. Each Studio read-back's bytes and djb2 equal the prepared file. Nothing was required from execute_luau, and nothing ran in play.

SCRIPTS CREATED:
- ServerStorage.VoxelTest.WearHarness (ModuleScript, 1058 lines, 35312 B, djb2 663605994): C152's commands and lifecycle.
  - Commands: t152Begin { stills?, wear? }, t152Load { scene }, t152Server, t152Tally, t152End, and check C152.
  - The profile snapshot and restore of decision 22, and the probe rigs.
  - Two marks that drive the player: Equip (CosmeticService._TestEquip) and Context (three harness matches).
  - The tally, which writes the WearMarks attribute on ServerStorage.VoxelTest.
  - Init asserts Config.IsStudio. It registers C152 only while Theme.KitArt.Enabled, through BotHarness.Extend, the WardrobeHarness pattern. With the switch off it adds nothing.
- ServerStorage.VoxelTest.WearHarnessMarks (ModuleScript, 909 lines, 32042 B, djb2 3736562229): the marks that read.
  - Final, Leftovers and Schema.
  - The server halves of Hinge and Mythic.
  - The client judge (Client and Join), and the helpers both modules use.
  - The 166 manifest mesh names, from art/kit/wear/*/wear-*-manifest.json pieces[].meshes, in manifest order.
  - Required only by WearHarness, found with FindFirstChild (never WaitForChild), so a missing module fails MetaHarness's pcall at once.

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4221 -> 4235 lines; 134744 B / djb2 1393927827 -> 135267 B / djb2 3180326428). [surgical, one multi_edit of 2 edits]
  - Init loads WearHarness right after WardrobeHarness, the same way: FindFirstChild, an IsA("ModuleScript") check, pcall(require(...).Init({ Evidence = clientEvidence, Mark = mark })), and a warn on failure.
  - The header says so in two lines. Nothing else changed.
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 1512 -> 2371 lines; 49186 B / djb2 1101680677 -> 80062 B / djb2 170063296). [surgical, one multi_edit of 10 exact-string edits]
  - A new C152 section before Run, with the readings C152Hinge, C152Mythic, C152Hair, C152Cards and C152Cull. READINGS and the header list them.
  - Every C152 reading returns JSON with ok (its real path), control.failed and real. run() stamps the id on it, as for the C13x readings.
  - AnimationPlayer, Icon3D, CharacterSkin and RewardFx are required on first use inside the readings, so no module's load order changes, even in Studio.
  - Each Studio override is reset to nil after use, on the error path too: _SetCapeIdle, _SetMythicRange, _SetBackOutSlots and _SetPhone.
  - C133 Parity (A4-4 ISSUES #1): wornJson also carries Hinges and Spin, real gains Outfit, and the TrayRemove loop and the tray restore include "Outfit".
  - C133 KitOnly (A4-4 ISSUES #2): the loop covers Head, Cape and Outfit. When no Outfit row shows, the Outfit pass sets Meta.ClassKits.DevSaleAttribute on this client only, and puts back the earlier value after.
  - Top-level locals 158 (limit 200): the C152 constants are one table.

C152 MARKS (the 10, as built; each runs its control first and counts only when the control failed and the real path passed):
- Final (server): KitArt.Validate(ServerStorage.KitArt, true) returns 0 problems and 0 stand-ins.
  - PENDING (pending = true, counted in neither total) while any stand-in remains.
  - Control: a detached KitArt/Wearables copy of the first real hat template, its Shell TextureID cleared, gives at least 1 problem. With no real template yet, it reads "no real template yet".
- Hinge (server half and C152Hinge).
  - Server data: Cape_Starfall's template has Row1..Row5. The worst KitHinge gap from a row's top face or Z extent is at most Theme.KitArt.HingeTolerance. The gap is measured as KitArt.Validate measures it, in the cape frame (Handle * CapeJointC1).
  - Server, worn on the town character in the hub: 5 CapeRow motors, chained Collar -> Row1 -> ... -> Row4, and exactly 1 CapeJoint. Each hinge point (Part0 * C0) is within 0.01 of torso * CapeJointC0 * KitHinge.
  - Server control: Wear.Attach with Sway = false on a scratch rig has 0 Hinges.
  - Client: a scratch preview rig in Cape_Starfall, with AnimationPlayer._SetCapeIdle(false), runs at PreviewSpeed 16 for 1.5 s, then at 20.8 (WalkSpeed * SprintMult) for 1.5 s.
    - The hem must read 20 +- 4, then 60 +- 6.
    - Each row's angle from the torso is the sum of its CapeRow Transform turns. It must be within 10% of w_n * hem, with w_n worked out in the probe from the KitHinge depths (decision 10). The bottom row must be within w5 * (want +- band).
    - After a stop, the 1 s minimum must lie in (-8, 0).
    - Then _SetCapeIdle(nil), in the hub, for 6 s: peak-to-peak at least IdleDeg, and |hem| at most IdleDeg + 1.
  - Client control: the same cape with Sway = false has 0 CapeRow motors and 0 rows.
- Mythic (server half and C152Mythic).
  - Server: the Prism Halo probe's HatSpin runs from its Head (Part0) to its Spin (Part1). Every Anim.KitMythic.Loops part is on the probes' worn models.
  - Client: the camera is held 12 studs from the probes.
    - Control first: _SetMythicRange(0) for 1 s gives spin 0, every Transparency span 0 and size ratio 1.
    - Then 3 s: the spin advances 360 * 3 / KitSpinSeconds +- 6 degrees (60 at 18 s).
    - Shell_Glow's Transparency span is at least 0.25, and its size ratio reaches ScaleMin and ScaleMax within 0.01.
    - Row5_Glow's brightest moment lags Row1_Glow's by (#Parts - 1) * PhaseStep * Seconds (0.96 s) +- 0.1, taken mod Seconds.
    - Each Void Row2..5_Glow spans at least 0.4.
- Hair (C152Hair): CharacterSkin.Apply on a scratch rig with a Hair row that has a carrier.
  - The hair Textures on the HairHiddenUnderHat faces must read bare > 0, Head_Crown = bare and Head_Beanie = 0.
  - Control: the Crown with KitHidesHair forced true reads 0.
- Context (server): the owned Knight outfit is equipped, with Head_Beanie and Equipped.Class Brawler.
  - The hub Dress wears the outfit (6 parts) and the hat.
  - Control first: _SetOutfitInMatch("Any") wears the outfit in a harness Bed Wars as the Brawler. It is reset to nil at once, and again after the mark.
  - After a death there, the Brawler's next life wears none.
  - A harness Bed Wars as the Knight wears it with exactly its in-match ClassGear rows (no head piece under the hat), and again after a death.
  - A harness Duels wears none. Then the player is back in the hub and dressed again.
- Equip (server, _TestEquip with the Locker_Equip gap between sends).
  - false clears, and the owned outfit then sets Equipped.Outfit and Cos_Outfit.
  - Outfit_Brawler_ScrappersGi is refused. That needs both a notowned MetaResult, captured through MatchEvents and disconnected after, and Equipped unchanged.
  - Head_Beanie sent in slot Outfit is refused, and false sets "".
  - Control: after an Own op, ScrappersGi is accepted. The Knight outfit is worn again afterwards.
- Schema (server, pure): StatsService._Test.Migrate of v3 records.
  - No Outfit key gives "". An owned outfit is kept. An unowned one gives "".
  - Class, Head and Cape are unchanged, and SchemaVersion is 3 in every case.
  - Control: Head_Beanie in Outfit loads "".
- Cards (C152Cards): fresh Icon3D.Mount cards, Static and NoHover, in a scratch ScreenGui.
  - Cos_Cape_Starfall's model back, -pivot.LookVector, faces the card camera: dot > 0.
  - All 8 bounding-box corners of Cos_Head_StargazerHat project inside the viewport. The projection uses the camera FieldOfView and the viewport aspect.
  - Control: after _SetBackOutSlots({}), a fresh mount has dot < 0.
- Cull (C152Cull): UIKit._SetPhone(true), with the camera held on the Knight-outfit probe rig's facing line.
  - At 100 studs every outfit part's LocalTransparencyModifier is 1. At 60 studs every one is 0.
  - The local rig, with the camera 100 studs away, reads 0.
  - Each reading is taken after two scan periods. Control: _SetPhone(false) at 100 studs reads 0.
- Leftovers (server): Wearables holds 38 templates and 204 BaseParts (38 + 166).
  - Assets.Wearables equals the source: names, attributes, descendant counts, and per part the name, class, size, pivot-relative CFrame and TextureID.
  - No MeshPart named after a manifest mesh exists outside the two folders, in world/46's search roots.
  - Control: a scratch Workspace folder with a MeshPart named W1_Hat_AcornCap is flagged, then removed.

REMOTES:
- None (no remote added, removed or changed. The new commands use the existing Studio-only HarnessCall BindableFunction, and the client readings use WardrobeProbe.Run, the existing clientEvidence path.)

INTERFACE CONTRACT:
- Attributes:
  - WearMarks (number): set by WearHarness's tally on ServerStorage.VoxelTest, read by the Game Master and playtester.
  - WearProbe (boolean true): set by WearHarness on every probe rig and on every piece it dresses. Read by WearHarness's t152End sweep and by WardrobeProbe, which finds probes by it and by the WearProbe_ name prefix.
  - Meta.ClassKits.DevSaleAttribute on the LocalPlayer: set and restored by WardrobeProbe's KitOnly Outfit pass on that client only. Read by Wardrobe and WardrobeProbe.
  - PreviewSpeed (Theme.Wardrobe.Rig.SpeedAttribute): set by WardrobeProbe on its own scratch preview rigs only, read by AnimationPlayer.
- Config keys: none new. The new code reads these existing rows:
  - Config.Anim.KitCape (HemWalkDeg, HemRunDeg, Exponent, IdleDeg), Config.Anim.KitMythic.Loops, Config.Anim.KitOutfit.PhoneCullStuds and Config.Anim.ScanSeconds.
  - Config.Character.WalkSpeed, Config.Stance.SprintMult, Config.Bots.MaxBotsPerMatch, Config.Meta.Remote.Gaps.
  - Theme.KitArt.Parts, Joints, Attributes and HingeTolerance; Theme.Wardrobe.Rig.SpeedAttribute; Meta.Character (HatName, the skin carriers, TextureName, ZIndex, HairHiddenUnderHat); Meta.ClassGear.
  - The test bands live in named harness constants, as the C152 table gives them.
- Authority: unchanged. Every grant, equip and match is server-side, inside the Studio harness. The client readings only read, and drive their own scratch rigs and Studio overrides.
- Harness contract for the walkthrough:
  1. t152Begin.
  2. The client readings: WardrobeProbe.Run:Invoke("C152Hinge" | "C152Mythic" | "C152Hair" | "C152Cards" | "C152Cull"), then clientEvidence { id, json } for each.
  3. t152Server.
  4. check C152.
  5. t152End.
  - t152Load Cutscene returns the client call { "Hold", "Gem", "Mythic", false, "Cape_Starfall" } for CutsceneProbe.Run, and { "Release" } after it.

INSTANCES CREATED:
- ServerStorage.VoxelTest.WearHarness (ModuleScript): C152's commands (proved by search_game_tree and a Source read-back).
- ServerStorage.VoxelTest.WearHarnessMarks (ModuleScript): C152's reading marks (proved the same way).
- Nothing else. The probe rigs, the scratch rigs, the control folder and the card ScreenGui exist only in a play session, made and removed by the code.

ASSETS USED:
- None

SCHEMA MODULE: N/A. No saved-data module was touched: StatsService is still 40407 B / djb2 1721791440. The Schema mark only reads StatsService._Test.Migrate.

FIXES APPLIED:
- N/A

LIVE (SWITCH OFF) BEHAVIOUR AND PUBLISH SAFETY:
- WearHarness and WearHarnessMarks live in ServerStorage.VoxelTest. Only MetaHarness loads them, and Main requires MetaHarness only in Studio. WearHarness.Init also asserts Config.IsStudio, and returns before registering anything while Theme.KitArt is off.
- WardrobeProbe is required only under Config.IsStudio (MetaUI). Its new readings run only when Run is invoked, and its module load is unchanged: the new requires are lazy.
- MetaHarness is Studio-only. The new load block is FindFirstChild-guarded and pcall-wrapped.
- Write order (each file in one call): WearHarnessMarks, WearHarness, MetaHarness, WardrobeProbe. Every saved state between them was consistent:
  - Nothing required the new modules until MetaHarness had them.
  - WardrobeProbe's readings call only APIs that A4-2 and A4-3 already wrote: DebugWear, _SetCapeIdle, _SetMythicRange, _SetBackOutSlots and _SetPhone.
- Untouched, each equal to its run-start value after the last write:
  - StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, StoreService 6501/1796087618, ReplicatedStorage.Shared.ClassKits 4540/1569207499.
  - Theme 75422/4294732898, with its switch lines untouched.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Studio Source bytes/djb2 equal the prepared files: WearHarness 35312/663605994, WearHarnessMarks 32042/3736562229, MetaHarness 135267/3180326428, WardrobeProbe 80062/170063296.
  - I read the last lines of each with script_read (WearHarness 1039-1058, WearHarnessMarks 890-909, MetaHarness 4204-4235, WardrobeProbe 2352-2371). Each ends in its `return <Module>`.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote added. The new commands are harness handlers, called through HarnessCall by the walkthrough.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No remote handler was added.
  - The harness commands check their own arguments: scene must be one of Room, Match or Cutscene, and wear must be slot -> an id of that slot.
  - They check state too: the player is in the hub, a session is open, and the session is not stills for t152Server.
  - Equip goes through the real Locker_Equip path (_TestEquip), RateLimiter.Guard included.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3 (unchanged; no DataStore code written. The snapshot and restore are MetaHarness's existing metaGrant.)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - The new literals are fixture ids, the 166 manifest mesh names, and named test bands and waits with comments, as the C13x harness constants are.
  - A grep of the new code finds no wait(, spawn(, delay(, loadstring, TODO or FIXME.
- [x] Instances proved with search_game_tree / inspect_instance: both new ModuleScripts are under ServerStorage.VoxelTest with ClassName ModuleScript.
- [x] get_console_output clean. No line came from these writes. The log holds the same 5 older lines the earlier stages saw: 3 ready lines and two "[KitAssets] no Wearables template Head_Beanie" warnings from an earlier play session.
- [x] StyLua --check and Selene (std roblox) clean on all four prepared files.
- [ ] Luau strict type check of the new code
  No luau-analyze is installed here, and Studio Script Analysis is not reachable through the MCP. The code narrows every FindFirstChild with IsA before use, and casts only where refined: `motor :: Motor6D` and `marksModule :: ModuleScript`. Locals refined before a closure are copied into typed locals (probeAt, localAt). luau-reviewer or Script Analysis should confirm.
- [ ] Runtime behaviour of C152 (all 10 marks, their controls, t152Begin/t152Load/t152End, the C133 Parity and KitOnly client changes)
  This run was Edit mode only by its rules. Phase (b) B3 runs them.

DEVIATIONS:
1. WearHarness is split into WearHarness and WearHarnessMarks because of transport size, not the 200,000-character limit. One file would be about 67 KB, and the MCP transport refused a 48 KB chunk twice (luau-scripter-k2.md). The split keeps each file under 36 KB, written in one multi_edit with no temporary instances. WearHarness holds the commands, the probe rigs, the snapshot and the two marks that drive the player (Equip, Context). WearHarnessMarks holds the reading marks, the client judge and the shared helpers.
2. Equip's control runs after its real refusal. The control is "the same id after an Own op is accepted". An Own op is a permanent union that only t152End's restore removes, so the refusal can only be read before it. Every other mark runs its control first.
3. The Match scene has the player, 6 bots and 1 probe rig, not the player and 7 bots. Config.Bots.MaxBotsPerMatch is 6, and BotHarness.start caps at 6. The eighth class is dressed on a WearProbe rig (a clone of the player's character) in the arena beside the player. Every class still has its gear, its outfit, a hat and a cape, and the Tank wears Head_Crown and Cape_Frost.
4. The client Hinge speed readings use a client scratch preview rig in Cape_Starfall, driven by PreviewSpeed. AnimationPlayer reads velocity for any other rig, and an anchored probe or a standing town character cannot be driven to 16 or 20.8.
   - The town character's replicated cape is reported (its KitKey and AnimationPlayer's row count) but not judged on the client.
   - The server half judges the town wiring (motors, chain, CapeJoint, hinge points).
   - The idle reading runs on the same preview rig at speed 0, with the player in the hub (Mode nil): the hub rule.
5. Cutscene and Room scenes: the server cannot play a client cutscene or open the client's room.
   - t152Load Cutscene returns the hub state and the exact CutsceneProbe.Run arguments: Hold, Gem, Mythic, false, Cape_Starfall, then Release. Those are the C50/C51 probe path.
   - t152Load Room returns the hub, dressed, and the Wardrobe._Act steps.
6. The Leftovers mesh list (166 names) is embedded from the three manifests. That keeps the mark independent of the templates' own KitMesh attributes, which the v1 stand-ins lack. It must stay equal to world/48's EXPECTED_MESHES (ISSUES #2).
7. "Passes the hinge-face rule" also requires Row1..Row5 to be present. KitArt.Validate's "all or none" rule passes a cape with no rows, which would let the v1 stand-ins pass vacuously.
8. Context reads "as Brawler: none" after a death in the same harness Bed Wars, right after the "Any" control's first life, rather than in a fresh match. That avoids a fourth match start. The Knight's death and re-dress is the spec's "Respawn: re-dressed" reading.
9. Scope taken from A4-4's ISSUES #1 and #2 (addressed there to "the stage that owns WardrobeProbe (A4 part 5)"): the C133 Parity outfit/Hinges/Spin fields and the KitOnly Outfit pass. These edits are in WardrobeProbe, the file this stage owns. Without them, the A4-4 server half of C133 fails Parity and KitOnly. The C133 controls are unchanged.
10. t152Begin applies decision 22's refusal in stills mode too. It only reads, and it keeps C133's and Equip's ids available whatever the mode. t152Server refuses a stills session, because the marks need the grants.
11. Decision 22's grants are owned through StatsService._Test.Grant and taken back by metaGrant { restore = true }. t152End also compares Owned.Cosmetics, Owned.Classes and every Equipped slot with t152Begin's own copy, and reports any difference.

BLOCKERS:
- None

ISSUES:
#1 [LOW]: Hinge, Mythic, Cull and Final cannot pass on the v1 stand-ins
Location: ServerStorage.KitArt.Wearables (capes have only Handle and Collar; hats have no Spin attributes; 108 parts)
Expected: stand-ins v2 from make_filing (rows with KitHinge, Spin with its attributes, KitMesh, 204 parts)   Actual: v1
Impact: none for players (Studio harness). Until v2 lands, C152 reads Hinge, Mythic and Leftovers failed, and Final PENDING.
Fix: luau-scripter / Game Master: run world/46a v2 (A4 step 14 and the 46a run). Then B3 expects 9 of 10 with Final PENDING.
#2 [LOW]: the C152 Leftovers mesh list duplicates world/48's EXPECTED_MESHES
Location: ServerStorage.VoxelTest.WearHarnessMarks, MANIFEST_MESHES
Expected: one source of truth   Actual: a 166-name copy made from the manifests on 2026-11-13 (mesh names are stable across a D4 redo)
Impact: none for players. If a manifest ever renames a mesh, Leftovers' count or its control drifts.
Fix: luau-scripter: when make_filing regenerates 48's key block, have it emit this list too, or check it with --check.
#3 [LOW]: WardrobeRules header still says "Outfit is try-on only in 2a" (carried from A4-4 ISSUES #3)
Location: ReplicatedStorage.Shared.WardrobeRules:11 (header comment)
Expected: Wearable(Outfit) is true while Theme.KitArt is on   Actual: describes 2a
Impact: none (comment only)
Fix: luau-scripter: update the comment at the next WardrobeRules edit (this stage may not touch the file).

WAITING ON AIDEN:
- None (this step adds no ask; the spec's asks are filed by the Game Master at A7)

Prepared copies, byte-identical to Studio, are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\a4-5\prepared\: WearHarness.luau, WearHarnessMarks.luau, MetaHarness.luau, WardrobeProbe.luau, and the edit lists *.edits*.json. The bases are in ...\a4-5\src\. The mirror at T-Interactive/games/voxelwars/src-mirror/ is stale for these four files (two of them new) until the Game Master dumps it again.

TOTAL: 4 scripts, 8573 lines
READY FOR REVIEW
