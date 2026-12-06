=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, Slice 7 (class gear), Build Order step 1 (luau-scripter, on stand-ins)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I listed the studios again at the start, and the id has not changed.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-gear.md
Architecture: T-Interactive/games/voxelwars/architecture-gear.md
Mode: C complex feature
Task: MetaConfig rows and types -> Shared.ClassGear -> world/42a stand-ins -> ClassService -> RigPreview, Icon3D, MetaUI -> CharacterSkin -> IconRects (ATLAS_V5 = "") -> CutsceneProbe and C125 with c114Gear; prove C125 with every control failing, then the named regression set.

OFFSET CHANGES: I found no experience-designer gear report. art/gear/gear-manifest.json (written 12:52) gives section 2's offsets for all 23 rows, so MetaConfig and the stand-ins use section 2's offsets and boxes (see #4).

SCRIPTS CREATED:
- ReplicatedStorage.Shared.ClassGear (ModuleScript, 420 lines, 12,439 bytes, djb2 1075675600). Section 5 in full: Init (boot copy, server and running only), Pieces, Clear, Dress (never throws or yields; per-piece pcall; hat skips; capped at MaxPerRig; Weld C0 = seat and C1 = PivotOffset; weld parented to the piece before the piece is parented), Worn, Validate(cfg, kit, final) returning the problems and the stand-in count, _TestAttachOnly (Studio only)
- ServerStorage.VoxelTest.GearHarness (ModuleScript, 1414 lines, 46,142 bytes, djb2 2826487148). C125's nine marks, each with a control, the GearMarks count, and the commands t125Begin {final?}, t125Hat {on}, t125Hats, t125Trial, t125Redress, t125Match, t125Tally and t125End. c114Gear {start?} is always present. It is initialised from MetaHarness (see #3)
- Repo: T-Interactive/games/voxelwars/world/42a_gear_standins.luau (Edit chunk, idempotent, place guard). I ran it in Edit: "made 23 refreshed 0 meshes kept 0 total 23"
(Bytes, lines and djb2 were read back from Studio after the last write. djb2: h = (h*33 + byte) mod 2^32, seed 5381, over .Source. Line count = #Source:split("\n").)

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2662 -> 2764 lines, 90,669 -> 95,082 bytes, djb2 2800501387 -> 4042341820). Added the GearPiece and ClassGearConfig types after ClassRow. The Meta literal gains `ClassGear = nil :: ClassGearConfig?` after Classes. The Polish block has a new `do` block that sets Meta.ClassGear (section 2's 23 rows through a local `gear(key, slot, offset, hair)`, one row per line). That block sits after Slice 6's ArenaDecor block, so Slice 6's 216 lines are untouched and the block order is Slice 5, Slice 6, Slice 7 [surgical, 3 anchored edits; bytes +4,413 as computed]
- ServerScriptService.Server.Services.ClassService (ModuleScript, 269 -> 303 lines, 8,575 -> 10,082 bytes, djb2 3412309451 -> 1174399354). Header doc. Under Polish only: ClassGear (required only with Polish on), LoadoutService, MatchEvents, Participant; `ClassGear.Dress(rig, classId)` in spawnMannequins after StandRig and addProp and before the Parent; Init runs `pcall(ClassGear.Init)` (warns "[ClassService] gear kit not published") and connects MatchEvents "Spawned" -> dressSpawned (LoadoutService.Applies gate, ClassOf class, InMatchMaxPerRig). unlock and equip are byte-identical [surgical, 6 anchored edits]
- StarterPlayer.StarterPlayerScripts.Controllers.RigPreview (ModuleScript, 246 -> 258, 7,656 -> 8,281, djb2 3692807180 -> 2552661650). Clone(look?, gearClass?): in the class-Look branch only, with Polish on and a string gearClass, it calls Dress and then stamps GearAdded and GearMs. Header doc updated [surgical, 4]
- StarterPlayer.StarterPlayerScripts.Controllers.Icon3D (ModuleScript, 796 -> 798, 22,345 -> 22,514, djb2 2482242789 -> 362347850). MountRig gains `gearClass: string?` and passes it to RigPreview.Clone. Header doc updated [surgical, 3]
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 1924 -> 1924, 62,119 -> 62,127, djb2 2690644190 -> 1677370141). renderClass3D passes row.Id [surgical, 1]
- StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin (ModuleScript, 352 -> 365, 10,375 -> 11,123, djb2 2700619415 -> 3219702421). GEAR_HEAD and GEAR_HIDES_HAIR are nil with Polish off. hidesHair(model) is true for the hat, or for a ClassGear_Head with GearHidesHair true. onChild also repaints for GEAR_HEAD. With Polish off it behaves exactly as before [surgical, 5]
- ReplicatedStorage.Shared.IconRects (ModuleScript, 190 -> 199, 5,972 -> 6,443, djb2 2084271396 -> 1933842649). Added `ATLAS_V5 = ""` and `Atlas = if Polish and ATLAS_V5 ~= "" then V5 elseif Voxel3D then V4 else V3`, and exported AtlasV4 and AtlasV5. Header doc updated. Rects and V4Only are unchanged [surgical, 3]
- StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (ModuleScript, 1802 -> 2024, 57,477 -> 64,824, djb2 253729790 -> 340998280). Requires RigPreview. Adds the C125 section (gearReading, portrait and Locker rig finders, runC125Cards, runC125FirstPerson, runC114Gear) and 3 dispatcher ids. Header doc updated [surgical, 5]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4168 -> 4173, 132,623 -> 132,840, djb2 3446390170 -> 3799249890). Header line, and GearHarness.Init({Evidence, Mark}) after the Polish branch's end [surgical, 2]
Slice 6's scripts are byte-identical to their report: ArenaDecor 33,804 / 2711550455, ArenaHarness 60,365 / 752284156, MatchService 28,064 / 3269100130. I did not edit MatchService.

REMOTES:
- None added or changed. Gear follows state the server already owns: Class_Equip and Training_SetClass are validated as before, and the server dresses at spawn. Cards are local display only.

INTERFACE CONTRACT:
- Attributes: ClassGear (string, the key) and GearHidesHair (boolean, HidesHair rows only) on each worn ClassGear_<Slot>. Set by Shared.ClassGear.Dress. GearHidesHair is read by CharacterSkin; both are read by GearHarness and CutsceneProbe
- Attributes: GearStandIn (boolean) and GearOffset (Vector3) on each template ServerStorage.ClassGearKit.<ClassId>.<Key>. Set by world/42a (and by 42 later). Read by ClassGear.Validate and GearHarness
- Attributes: GearAdded (number) and GearMs (number) on a card rig. Set by RigPreview.Clone, read by CutsceneProbe C125Cards
- Attributes: GearMarks (number 0-9) on ServerStorage.VoxelTest. Set by GearHarness, during play only
- Joint: a Weld named GearWeld, the child of its piece. Part0 = the Slots part, C0 = CFrame.new(Offset), C1 = the template's PivotOffset. No Accessory, no CapeJoint, no Cosmetic_* name
- Config keys: Meta.ClassGear.KitFolder "ClassGearKit", AssetsFolder "Gear", Prefix "ClassGear_", PieceAttribute "ClassGear", StandInAttribute "GearStandIn", OffsetAttribute "GearOffset", HidesHairAttribute "GearHidesHair", AddedAttribute "GearAdded", MsAttribute "GearMs", WeldName "GearWeld", MaxPerRig 3, InMatchMaxPerRig 3, DressBudgetMs 1, SheetId "", Slots {Head, ShoulderL, ShoulderR, UpperArmR, ForearmL, Chest, Belt}, HatSkips {Head}, Pieces.<ClassId> = section 2's 23 rows in priority order (HidesHair true: Builder_Cap, Miner_HardHat, Forager_Bandana)
- Authority: the server picks the class (LoadoutService.ClassOf) and dresses at Spawned (Applies: real players in Bed Wars, Sky Wars and Training; a harness match only with Meta) and on the mannequins at boot. The client dresses only its own viewport rigs. With Polish off, ClassGear is never required, and neither Meta.ClassGear nor Assets.Gear exists

INSTANCES CREATED:
- ServerStorage.ClassGearKit (Folder), 8 class Folders, and 23 stand-in Parts. These are saved instances and stay unsaved until the Game Master saves in Studio. Section 2's boxes in the class's Look.Torso colour, SmoothPlastic, Anchored, CanCollide/CanQuery/CanTouch off, Massless, CastShadow off, pivot at the seat, GearStandIn and GearOffset set
- Created at run time only: ReplicatedStorage.Assets.Gear (the boot copy; in Edit it is absent, as checked) and the ClassGear_* parts on rigs. After both sessions the Edit DM has no probe clone, no test part, no VoxelTest attribute and no DevPlayLock

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change)

FIXES APPLIED:
- N/A

CHECKS: (two play sessions, one player, Polish on, the stand-in kit. Session 2 is the final run, after fix #1)
| Check | Result | Evidence |
|---|---|---|
| Boot log | PROVEN | Both sessions: 0 errors, 0 warnings, no [ClassGear] or [ClassService] line. Assets.Gear holds 23. The mannequins wear 3/3/3/3/2/3/3/3 |
| Stand-ins (Edit) | PROVEN | 42a: made 23, total 23. Validate in Edit (clones of MetaConfig and ClassGear): 0 problems, 23 stand-ins |
| C125 Rows | PROVEN | "pieces=23 standIns=23 final=false copied=23 indexAll=44 failed=[]". The control (a kit copy without the shield) gave exactly "no template Gear_Knight_Shield" |
| C125 Mannequins | PROVEN | "mannequins=8 pieces=23 controlFailed=true failed=[]": exact sets, one GearWeld each (Part0, C0, C1, pivot), the prop in the Right Arm, feet on the pedestal within 0.05. Control: a planted ClassGear_Test failed Mannequin_Brawler |
| C125 Hub | PROVEN | "hubSpawns=2 equip=true returned=true outside=0 controlFailed=true": bare at spawn, after the real Locker equip (Beanie) and after returning from Training. No gear outside the mannequins and class players. Control: Dress(hub character, "Brawler") was flagged, then cleared |
| C125 Cards | PROVEN | "cards=8 worstMs=0.223 controlFailed=true locker=0 closedRigs=0". Every card wears its exact set (head piece included), GearAdded = its row count, GearMs 0.117-0.223 ms (budget 1). Low-end path: no viewport, each portrait on IconRects.Atlas = AtlasV4 at its Class_ cell. Control: RigPreview.Clone(Brawler Look) with no class has no gear and fails |
| C125 Trial | PROVEN | "lives=8 hat=true controlFailed=true back=Builder": SetClass through all 8 classes with the Beanie on. Each life wears its rows minus the head piece and nothing of the last class, and TrainingClass is right. Control: gear cleared after one respawn fails |
| C125 Hat | PROVEN (session 2) | t125Hats: "combos=40 controlFailed=true" (5 Head rows x 8 classes, planted as attachFiledHat does: no head piece, every other row, shoulders under the KnightHelm). Real path: the Beanie pivot is 0.0000 from head.CFrame * Worn.Head.Head_Beanie. With the hat off and a Training respawn: "Builder head=Gear_Builder_Cap diff=[]". Control: a planted ClassGear_Head under a hat fails. Session 1 failed here: harness bug #1, fixed |
| C125 FirstPerson | NOT RUN | Studio does not render: RenderStepped 0, Heartbeat 60, viewport 1x1, PC idle 72 min. The camera never sets LocalTransparencyModifier, so the probe read 0 in both views (session 1, as the Knight). See #2 |
| C125 Redress | PROVEN | "live=0 mannequin=0 controlFailed=true/true": twice the same, Knight after Tank, nil and "Nobody" give 0, the cap holds, and every GearWeld is under a piece, on the live character and on a Mannequin_Brawler copy. Control: _TestAttachOnly twice gives duplicates, which fail |
| C125 Match | PROVEN | "class=Builder bots=1 respawned=true duelsGear=0 workspaceParts=3631 gearParts=26 classPlayers=1 transport=harness Bed Wars controlFailed=true". The player wears the first InMatchMaxPerRig rows, the bots none, the player is dressed again after a death, and a box query returns no gear. Control: bot @1 dressed fails |
| C125 (whole) | 8 of 9 | GearMarks 8 in session 2. `check C125` = false, from FirstPerson only |
| c114Gear | control only | With Polish on, the reading fails as it must: 26 lines ("gear worn 23", "Assets.Gear exists", "Meta.ClassGear set", every mannequin piece). The Polish-off run needs the Theme flip (Aiden). CutsceneProbe "C114Gear" exists |
| C21 | PROVEN | "migrate cases failed=[] of 5" |
| C34 | PROVEN | "map parts=1836 spawn dot=1.00 town failed=[]" |
| C40 | PROVEN | "schema=3 hatHeight=0.95 indexAll=44 failed=[]" |
| C52 | PROVEN | "keys=131 mesh=80 cube=16 head=20 rig=8 atlas=7 v3Live=0 v4Only=31 onAtlas=31 noCell=[] missing=[]" |
| TrainingHarness C66 | PROVEN | "applied=8 saved=Builder unowned=Forager refused=true failed=[]" (tRun class, then t66Outside in the hub with a real Class_Equip("Forager")) |
| TrainingHarness C70 | PROVEN | "items=37 classes=8 clips=76/76 sounds=98/98 hud="Training" failed=[]" |
| C53 | NOT JUDGED | C53 read with no frames: ClassesPanel peakLive 8, peakAnimating 6 = the limit, rigsOpen 8, rigsAfter 0, and no panel left icons. But peakAnimating was 0 on the other panels, and C53Hotbar and C53Shop need a match and a shop prompt. Rerun with rendering (#2) |
| C59, C62 | NOT RUN | They depend on rendering (stance and first-person hand). See #2 |
| C25, C30 | NOT RUN | They need the hub walkthrough chain from a reset profile, and C30's equips change the saved profile. See #6 |

Transports, each reported:
- Training entry fired the Training_Enter remote from the client. The gate prompt cannot trigger with no rendering, and that remote is the one its PromptTriggered handler fires; the server still validates the gate distance.
- t63Stage stood the player at the gate.
- The Knight was set with the Training_SetClass remote, which the panel's Set_ button fires.
- I left with Queue_Request "LeaveMatch", which the L key and the MatchHud send.
- t125Match started a harness Bed Wars match with 1 bot rather than using the queue.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
      Each new or changed Studio Source has the same bytes and djb2 as a local copy (scratchpad work tree). For the nine changed scripts, that copy is the mirror with the same anchored edits. MetaHarness's base was rebuilt to Studio's djb2 3446390170 before the edit. For MetaConfig, the edits were byte-counted: +4,413 to 95,082 as computed. MetaConfig compiled in Edit through a clone's require (ClassGear set, 23 pieces, ArenaDecor still set). Every module compiled and ran in both play sessions.
- [x] Remote cross-reference: no remote added or handled (R1 N/A)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
      No new handlers. Class_Equip and Training_SetClass are unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
      No DataStore use.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
      Every tunable is a Meta.ClassGear row. The harness and probe numbers are named constants. The 42a table is section 2's data.
- [x] Instances proved with search_game_tree / inspect_instance
      Proved by execute_luau readings instead: kit 23 parts in 8 folders, all stand-ins; no strays; no locks.
- [x] get_console_output clean
      It shows only the BotHarness, MetaHarness and VoxelWars ready lines.
- [x] StyLua and Selene: the game's stylua.toml (--config-path) and selene.toml run on the local copies of ClassGear, GearHarness, ClassService, RigPreview, Icon3D, CharacterSkin, IconRects, CutsceneProbe and MetaHarness, and on the MetaConfig insert as a fragment. All are clean (0 errors, 0 warnings, check exit 0).
- [ ] FirstPerson, C53, C59, C62
      Studio does not render (#2).

ISSUES:
#1 [MEDIUM]: The architecture says a Locker equip saves in a match; it is refused there
Location: architecture-gear.md, Existing System Interactions (CosmeticService row), and walkthrough step 7; ServerScriptService.Server.RateLimiter.Guard (needsHub) on Locker_Equip
Expected: "A Locker equip saves at any time but re-dresses only in the hub".   Actual: Guard(player, "Locker_Equip", true, true) refuses with "inmatch" in any match, Training included. In session 1, t125Hat {on=false} in Training therefore left the Beanie on, and the Hat mark failed.
Impact: none for players. The harness's real-path "hat off in Training" could not happen through the Locker.
Fix: done in GearHarness. Off in a match now empties Equipped.Head through StatsService._Test.Grant, the same harness write metaGrant's wear uses; off in the hub uses the real _TestEquip. t125End puts the saved hat back (Head_Crown here, verified). Proven in session 2. Architect: amend that row; the computer-player's real hat-off happens in the hub only.

#2 [MEDIUM]: FirstPerson, C53, C59 and C62 are not proven because Studio does not render
Location: the Studio session (display asleep; foreground Claude, input idle 4,320 s)
Expected: frames.   Actual: RenderStepped 0, viewport 1x1 in both sessions. Prompts cannot trigger, and the camera never hides the body in first person.
Impact: C125 stands at 8 of 9.
Fix: Game Master — once the display is on: in Training as the Knight, run `CutsceneProbe.Run:Invoke("C125FirstPerson")`, then clientEvidence { id = "C125FirstPerson" } and `check C125` (all other marks were proven in the same session). Then C53 (with C53Hotbar and C53Shop), C59 and C62.

#3 [LOW]: C125's server half is a new module, not code inside MetaHarness
Location: ServerStorage.VoxelTest.GearHarness; MetaHarness.Init
Expected: architecture: C125 lives in MetaHarness, and "C125" joins its Polish CHECK_IDS.   Actual: GearHarness registers C125 under Polish through BotHarness.Extend, as ArenaHarness and WorldHarness do. It is initialised from MetaHarness by one line outside the Polish branch, so c114Gear exists with Polish off. MetaHarness is otherwise byte-identical.
Impact: the place holds 126 scripts (Slice 6 +2, this slice +2), not 123.
Fix: none, unless the reviewer wants it folded in.

#4 [LOW]: Three manifest boxes disagree with section 2
Location: art/gear/gear-manifest.json (12:52)
Expected: section 2's boxes.   Actual: Gear_Builder_Cap is 1.67 x 6.86 x 1.98 (centre y -3.32), and Gear_Tank_PauldronR and Gear_Tank_PauldronL are 3.50 x 7.35 x 1.06. The other 20 rows and all 23 offsets match.
Impact: none on the stand-in build. 42, generated from the manifest, would file those sizes.
Fix: experience-designer — check those three exports (check 4 compares sizes) before 42 is generated.

#5 [LOW]: Surgical multi-edits where luau-notes asks for a rewrite at 3 or more edits
Location: ClassService (6), CutsceneProbe (5), CharacterSkin (5), RigPreview (4), MetaConfig (3), Icon3D (3), IconRects (3)
Expected: a rewrite.   Actual: anchored edits that keep every other byte identical, each verified by bytes and djb2 against a formatted, Selene-clean local copy.
Impact: none.
Fix: none, unless the reviewer wants rewrites.

#6 [LOW]: C25 and C30 were not run
Location: MetaHarness C25 and C30 (hub walkthrough steps 22, 23 and 28)
Expected: run.   Actual: C25 needs a reset profile, the upgrade buys and the unlock flow. C30 needs the cosmetics grant and four Locker equips that change the saved profile and that it does not undo. Gear touches neither path: the unlock and equip bodies are byte-identical and the Locker is untouched. C40 (the Locker path) and C66 (class start items with gear on) passed.
Impact: two regression literals are unread.
Fix: Game Master — run them in a hub walkthrough if they are wanted before the save.

#7 [LOW]: t125Match leaves the player in the hub
Location: GearHarness t125Match (its Duels part)
Expected: walkthrough step 11, leaving Bed Wars through the MatchHud.   Actual: the harness Duels start takes the player out of Bed Wars. Its stop sends the player to the hub, and a harness Bed Wars match it started is closed.
Impact: step 11's leave press finds the player already in the hub.
Fix: architect / computer-player — expect the hub after t125Match.

#8 [INFO]: The C114 Polish-off boot was not run
Location: ReplicatedStorage.Shared.Theme (not touched)
Expected: the c114Gear readings with Polish off.   Actual: the code is in place. The Polish-on run fails it, as a control should.
Impact: the Polish-off proof is the code review.
Fix: Aiden — allow the Theme flip, or accept the review proof.

WAITING ON AIDEN:
- studio_ui: Gate G (the architecture's stills ask) is still open. Nothing has been uploaded or imported; the stand-ins hold every slot.
- studio_ui: C114 needs the one-line temporary flip of POLISH_ENABLED in ReplicatedStorage.Shared.Theme. Allow it, flip it yourself, or leave C114 (c114Gear) unrun.
- studio_ui: nothing is saved. Every edit above is live and unsaved in the open place; the Game Master saves by computer use.

TOTAL: 11 scripts (2 new: 1,834 lines; 9 modified: +399 lines) and 1 repo world chunk
READY FOR REVIEW
