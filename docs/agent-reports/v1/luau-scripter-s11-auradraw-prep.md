=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW causes 1 and 2 (R2-S11-RINGSPEED + R2-S11-MOTEPOINT), offline prep, 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). No Studio call made; built on the committed mirror (155 / 2032816716, reproduced from src-mirror/.mirror-manifest.json, last changed at 4d97b1c2)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-auradraw-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D1-D6, D11, Script Modifications, Data Flow and Config, Checks; Game Master amendment G8)
Mode: E cross-cutting (offline prep: shared Theme and CosFx, client CosmeticFx, client probes, server harness; nothing applied)
Task: prepare cause 1 (as reviewed) plus cause 2 (emission volumes) in one write per file, gate-clean on a copy, with the digest chain; (b) excluded

Scratch folder: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-auradraw2
- orig\ (the six committed mirror files), base\ (the reviewed cause-1 inputs), new\ (the six files to apply)
- diffs\ (<file>.orig-new.diff for all six; Theme and CosmeticFx also .cause1-new.diff, the cause-2 delta on the reviewed revision)
- lint\, lint-control\, lint.txt; gate-copy\ (with its reports\last-gate.json) and gate-copy-output.txt
- summary.json (bytes, djb2 and lines per file, the digest chain); volume-plans.json (the offline plan check)
- tools\ (digest.mjs from the diag, make_gate.mjs, volume_sim.py)

INPUTS CHECKED (before building on them):
- Theme from s11-auradraw\new\Theme.luau: 88929 B / djb2 1582702924 / 2311 lines. Equal to the spec.
- CosmeticFx from rv-ringspeed\cand\CosmeticFx.luau: 56312 B / djb2 3410593175 / 1728 lines. Equal to the spec; it has the exact-zero Speed test.
- After the build, base\ still compares byte-equal (cmp) to both inputs.
- The cause-1 cloneEmitter block in new\CosmeticFx.luau is byte-identical to the candidate's (1217 bytes, compared by script).
- orig\ matches the manifest rows on bytes, djb2 and lines for all six.

FILES (bytes / djb2 / lines; lines = split on "\n", the manifest's count):
| Script | orig (Studio = mirror) | cause-1 base | new |
|---|---|---|---|
| ReplicatedStorage.Shared.Theme (ModuleScript) | 88584 / 1406261756 / 2307 | 88929 / 1582702924 / 2311 | 90107 / 385087891 / 2327 |
| ReplicatedStorage.Shared.CosFx (ModuleScript) | 36964 / 245151654 / 1078 | - | 44041 / 64495891 / 1261 |
| StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript) | 55490 / 1910220828 / 1712 | 56312 / 3410593175 / 1728 | 66770 / 2073703289 / 1990 |
| StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript) | 78789 / 783524440 / 2168 | - | 89927 / 3028550420 / 2463 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript) | 116695 / 156574414 / 3440 | - | 120000 / 3603604762 / 3525 |
| ServerStorage.VoxelTest.FxHarness (ModuleScript) | 43280 / 1080840626 / 1315 | - | 43950 / 3009686574 / 1328 |

Format checks on all six: LF only, no BOM, --!strict on line 1, each under the 200,000-character Source limit. new\ is byte-equal to lint\ and to the gate copy.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (prepared offline in new\; not written to Studio):
- ReplicatedStorage.Shared.Theme (ModuleScript, 2307 -> 2327 lines) [rewrite, one write]
  - Cause 1 as reviewed: OrientedMinSpeed = 0.01.
  - Cause 2: the Theme.Fx.Cos.Volume block after OrientedMinSpeed, verbatim from the spec, inside the frozen literal: Folder "Volumes", Slots { Aura, WinFx }, MinExtent 2.5, UndirectedSpread 90, DirectedShape "Disc", Solids, RingInner 0.8, Thin 0.05, Style "Volume", InOut "Outward".
  - No Lead rows. Every other row is unchanged and the switch lines are untouched.
- ReplicatedStorage.Shared.CosFx (ModuleScript, 1078 -> 1261 lines) [rewrite]
  - `export type VolumePlan = { Shape, Partial, Size, Lift, Flat, Style, InOut }`.
  - `CosFx.Volume(emitter, slot): VolumePlan?`, exactly D2: Slots, the Solids key, a Vector3 ShapeSize and MinExtent decide whether an emitter joins.
    - Directed means max(SpreadAngle) under UndirectedSpread: it takes DirectedShape, else Solids[board].
    - Flat (directed, or a Disc solid) is Thin high, else max(S.Y, Thin).
    - ShapePartial: RingInner on a Ring's Disc, 0 on any other Disc, else 1.
    - Lift is S.Y / 2 for a board Cylinder.
    - It returns nil for anything else (pure: no yield, no throw).
    - Enum names resolve through name-to-item maps built once from GetEnumItems().
  - Validate gains volumeFaults inside templateFaults:
    - V1: every Shape attribute is a Solids key and its ShapeSize is round, with X and Z above 0, |X - Z| <= 0.001 and Y >= 0.
    - V2: no lead has a plan.
    - V3: attachment Y + Lift - Size.Y / 2 >= -Thin.
  - volumeRowFaults runs once in the full Validate only: DirectedShape, every Solids value, Style and InOut name an Enum item.
  - Header lines for both.
- StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1712 -> 1990 lines) [rewrite on the reviewed candidate, one write]
  - Types:
    - `Volume = { Part, Anchor, Lift }`.
    - Entry.Volumes and Shot.Volumes added.
    - Holders stay `{ Attachment }`; orbit rows stay on Attachments.
  - Locals: VOLUME, NAME_VOLUME = Prefix .. "Volume_", FOLDER_NAME = Prefix .. Volume.Folder, SLOT_OF, POINT_MOTES. BREAKS gains PointMotes.
  - State: volumeFolderRef, plus followParts / followFrames (reused) and followMoved.
  - volumeFolder() returns Workspace.CosFx_Volumes (Archivable false) and makes it if it is gone. Init calls it once, right after `running = true`.
  - makeVolume (called only from cloneAttachment):
    - The cloneEmitter copy takes the plan's Shape, ShapePartial, ShapeStyle and ShapeInOut.
    - It goes into a Part with Anchored true; CanCollide, CanTouch, CanQuery and CastShadow false; Massless true; Transparency 1; Archivable false; Size = plan.Size.
    - The part's CFrame = parent.CFrame * frame * CFrame.new(0, Lift, 0), worked out before the holder is parented.
    - The emitter is parented to the part, then the part to the Folder. All of this happens before any Emit.
  - cloneAttachment(source, parent, frame, name, slot) returns (holder, pairs, volumes).
    - The holder is made for every template Attachment and is the volume's anchor.
    - `plan = if breaks.PointMotes or not running then nil else CosFx.Volume(child, slot)`.
    - Pairs keep Source = the template emitter and the emitter's Name.
  - Callers:
    - attach passes SLOT_OF[entry.Kind] and fills entry.Volumes.
    - playWinOn passes "WinFx"; playKillAt passes "KillFx", which never gets a plan.
    - Both file any volume into shot.Instances and shot.Volumes (addShotVolumes).
  - Teardown:
    - destroyHolders destroys the volume parts and clears the list. That covers Off past DetachSeconds, a host gone, a remade entry, dropAll, _SetFeet, _ClearFixtures and clearRoomEntries.
    - endShot destroys them through Instances and clears Volumes. That covers WinFx ends, previews, ClearPreview and _ResetPlays.
    - attached() now also needs every volume part parented, so a lost part reattaches its entry.
  - followVolumes() runs in step() after orbitAll:
    - It collects every town, room and shot volume whose Part and Anchor are both parented, at Anchor.WorldCFrame * Lift.
    - It trims the reused arrays and makes one BulkMoveTo with FireCFrameChanged. An empty list makes no call.
  - Debug():
    - Each town, room and shot row gains `volumes` (its parented parts).
    - Top level gains `volumes = { town, room, shots, folder, moved }`.
    - ClearPreview's count includes room volume parts.
  - Studio:
    - `_Break("PointMotes", on)`. A real change calls dropAll(), and nextScan is 0, as with _SetFeet. The other breaks are as before.
    - `_HoldersOf(host, kind)`: for Aura, Stream or Item, that entry's holders and volume parts (the town's on the host, else the room's). For WinFx, the newest playing shot whose Host is host.Name: its holder Attachments and volume parts. It returns {} when there is none.
  - The header is updated.
- StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 2168 -> 2463 lines) [rewrite]
  - Test constants: VOLUME_RIGS { 6, 9, 12, 15, 18 }, FOLLOW_STEP 6, FOLLOW_SLACK 0.01, SIZE_SLACK 0.001, FOLLOW_BEATS 2, VOLUME_PREFIX, VOLUME_FOLDER.
  - holdersOf(host, kind) is the one reader of CosmeticFx._HoldersOf. ownAura, enabledEmitters (now takes a kind), minOk and itemRates use it. streamOf, flashEmitters and feetNow keep prefixed(): holders are unchanged.
  - joinersOf(template, slot) returns the CosFx.Volume plans by "<attachment>|<emitter>".
  - C134Aura hub part gains volumeReadings():
    - one fixture wearer per aura row at VOLUME_RIGS;
    - control PointMotes;
    - real.volumes: each row's parts against its plans, through auraVolumes;
    - real.follow: rig 1 moved FOLLOW_STEP with PivotTo, read 2 Heartbeats later.
  - C134Caps at CONTROL_CROWD: row.volumes = Debug().volumes.town, and it must equal row.volumesWant, the joiners summed over attached aura rows (and be above 0).
  - C134Off: the volume reading (below), plus `_ResetPlays()` before the switch.
  - resetAll also resets PointMotes. Header updated.
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 3440 -> 3525 lines) [rewrite]
  - C134Room gets cardVolumeFaults(clone, slot, id) for each Aura and WinFx card. fx._HoldersOf(clone, slot) must hold exactly the template's joiners, each matching its plan on Shape, ShapePartial and Size within VOLUME_EPSILON 0.001. Expected: one per aura; Confetti 3, Gold 1, Beam 2, Starfall 2, Fireworks 0.
  - real.volumes records got and want per card.
  - On close, Debug().volumes.room == 0 and .shots == 0 (closed.volumes).
  - The control also reads keptVolumes. Header updated.
- ServerStorage.VoxelTest.FxHarness (ModuleScript, 1315 -> 1328 lines) [surgical in content, one write]
  - rowsMark's fixture emitter also gets Shape = CONTROL_SHAPE ("Torus").
  - The control passes at CONTROL_PROBLEMS (4) or more problems and only when one of them names "Shape Torus".
  - The evidence reads "budgets, Min and volumes" and "(volumes true|false)".
  - BUDGETS, MIN, CROWD, MAXCROWD and CONTROL_NOLEDGER are unchanged.

NOT WRITTEN (spec (b), G8: P-EMIT has not run):
- No Lead rows, driveLeads, DrivenRate, rateOf, RateLeads break or real.lead.
- Shaped so (b) is a small delta:
  - The Emitter row and applyRates are untouched (Driven / DrivenRate / Carry go there).
  - step() has a slot between orbitAll and followVolumes for driveLeads(dt).
  - _Break already drops the town on a real change, so adding RateLeads is one name in that test.
  - FxProbe's rate reads all sit in minOk, itemRates and ownAura, where rateOf replaces e.Rate.
- D11 (valid stills) is Game Master / experience-designer process. It has no code part, so nothing was prepared for it.

REMOTES:
- None (no remote, payload, handler or caller touched; CosmeticFx sends nothing)

INTERFACE CONTRACT:
- Attributes read (never written in code):
  - ParticleEmitter Shape (string) and ShapeSize (Vector3). Written by make_fx_filing.py into world/43f and 43g.
  - Read by CosFx.Volume, which serves CosmeticFx, FxProbe, WardrobeProbe and Validate.
- Config keys:
  - Theme.Fx.Cos.Volume.Folder = "Volumes"
  - .Slots = { Aura = true, WinFx = true }
  - .MinExtent = 2.5
  - .UndirectedSpread = 90
  - .DirectedShape = "Disc"
  - .Solids = { Ring = "Disc", Disc = "Disc", Cylinder = "Cylinder", Sphere = "Sphere" }
  - .RingInner = 0.8
  - .Thin = 0.05
  - .Style = "Volume"
  - .InOut = "Outward"
  - (cause 1) Theme.Fx.Cos.OrientedMinSpeed = 0.01
- Instances (run time, client, Studio only until K3b):
  - Workspace.CosFx_Volumes (Folder), made by CosmeticFx.Init.
  - Workspace.CosFx_Volumes.CosFx_Volume_<template Attachment> (Part), made by CosmeticFx.makeVolume and destroyed by destroyHolders / endShot.
- Studio API:
  - CosmeticFx._Break("PointMotes", on);
  - CosmeticFx._HoldersOf(host, kind);
  - CosmeticFx.Debug().volumes { town, room, shots, folder, moved };
  - row.volumes.
- Authority: display only. The server owns nothing new.

INSTANCES CREATED:
- None this run (offline). Once applied, the only run-time instances are the client Folder and parts above, and only behind Theme.KitArt (KIT_ART_ENABLED = IS_STUDIO) with KitAssets.Enabled():
  - Init returns before volumeFolder();
  - makeVolume needs `running`.
  - So a live client never makes the Folder or a part.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no data change; the gate copy's schema-guard reads version 3, hash ac396a5502ad4479, equal to the staged snapshot)

FIXES APPLIED:
- N/A (Mode E prep). The reviewer's #1 [MEDIUM] (exact-zero Speed) is carried in unchanged: VERIFIED by a byte compare of the cloneEmitter block.

C134 CONTROLS (each must fail first; FxMarks stays 12):
| # | Mark | New reading | Control |
|---|---|---|---|
| 1 | Rows | Validate with V1-V3 and the Volume row check; 0 on the 34 templates | the Fx_KillFx_Leaves copy also carries Shape "Torus": control.failed needs at least 4 problems AND one naming "Shape Torus" |
| 2 | Caps | crowds["24"].volumes == volumesWant (above 0; the walkthrough expects 24) | unchanged (_SetLedger(false) 200.38 > 120, the 24 crowd over the cap, the mixed ring, NoFlashGuard) |
| 8 | Aura | real.volumes passed = of = 5 (each row's part: Folder, physics, visible, name, one emitter, Shape / ShapePartial / Style / InOut, Size within 0.001, spot within 0.01 of root * (0, -RootCenterY x scale, 0) * source.CFrame * (0, Lift, 0)); real.follow ok (rig 1 moved 6 studs, at the new spot 2 Heartbeats later) | fails only when all three do: _SetFeet(3.4), AuraInMatch, and PointMotes (rig 1 has 0 parts and its joiner emitters sit on Attachment holders, after settle) |
| 10 | Items | itemRates through _HoldersOf | unchanged (ItemFullEveryone) |
| 11 | Room | each Aura and WinFx card's volumes as planned; after close volumes.room and .shots 0 | KeepFx: now keptRoom + keptKill > 0 AND keptVolumes (volumes.room after the close) > 0 |
| 12 | SwitchOff | within 1 s: town entries 0, volumes town / room / shots / folder all 0; newInstances 0 as today | override nil: entries > 0, the template resolves, AND volume parts > 0 (the FxOff rig now wears HUB_WORST's aura through settle, then stops being a fixture) |
| 3-7, 9 | Trail, KillRange, KillRate, KillWho, KillClient, WinFx | unchanged | unchanged |

Expected plans (offline check: tools\volume_sim.py over world/43f + 43g, volume-plans.json):
- 13 joiners, every one equal to D2's table:
  - Aura: Ember Spark_2, Disc 3.2 x 0.05 x 3.2, partial 0. Fireflies Mote_2, Cylinder 4.4 x 4 x 4.4, partial 1, lift 2. Frost Snow_2, Disc 4.8 (Bottom). Leaves Leaf_2, Disc 3.8, partial 0.8. Void Star_2, Disc 3.6.
  - WinFx: Beam Spark_2 (Disc 2.8, lift 0.5) and Star_3 (Cylinder 3.2 x 1, lift 0.5); Confetti 1-3 (Disc 7, Bottom); Gold Spark_2 (Cylinder 4 x 5, lift 2.5); Starfall Star_2 (Disc 8, Bottom) and Spark_3 (Cylinder 3.6 x 5, lift 2.5).
  - Gold's Coin_1 (Disc 1.2) stays a point.
- V1-V3: 0 faults over all 39 Shape rows in both chunks.
- tools/kit/make_fx_ladder.py's own Theme reader parses new\Theme.luau: 24 keys, Volume added, every other row equal.

GATE OUTPUT (node T-Interactive/pipeline/foreman.mjs mirror-gate on gate-copy\, the six files and their manifest rows):
```
remote-audit 0 | exploit-lint 0 (155 files) | content-lint 0 | schema-guard 0 (v3, ac396a5502ad4479)
selene 0 | stylua 0 (dirty 0) | totals: clean | blocking (critical/high): 0
MIRROR GATE PASSED - 155 mirrored script(s), place "VoxelWars" mirrored 2026-11-19T15:48:51.213Z. exit 0
```
- StyLua 2.5.2 --check, six files: exit 0. Its control, a mis-formatted copy, exits 1.
- Selene 0.29.0: 0 errors, 0 warnings, 0 parse errors. Its control, an unused local, gives 1 warning.
- git status in the repo is clean afterwards. Nothing was written to src-mirror or world/.

DIGEST CHAIN (djb2 over the sorted "GetFullName|ClassName|#Source|djb2(Source)" rows joined by "\n"; tools\digest.mjs and make_gate.mjs agree):
1. Start: 155 / 2032816716 (committed mirror = Studio).
2. After ReplicatedStorage.Shared.Theme: 3191539415.
3. After ReplicatedStorage.Shared.CosFx: 4244284485.
4. After StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx: 476570032.
5. After StarterPlayer.StarterPlayerScripts.Controllers.FxProbe: 3851650452.
6. After StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe: 1590750347.
7. After ServerStorage.VoxelTest.FxHarness: 1876576668 (155 scripts, 6 rows changed). This replaces the cause-1-only 1473645776.

APPLY ORDER (one write per file, each read back by bytes and djb2 against new\):
1. Theme. It must land first: CosmeticFx and FxProbe index Theme.Fx.Cos.Volume when they load. CosFx reads it only inside functions, so live clients and the server are safe in any order.
2. CosFx.
3. CosmeticFx.
4. FxProbe (it reads Debug().volumes and _HoldersOf, so after CosmeticFx).
5. WardrobeProbe.
6. FxHarness.

Then mirror, mirror-gate (0 findings), and C134 in one session.

SPEC GAPS (how each was resolved; questions for the Game Master):
1. VolumePlan gained Style and InOut.
   - The spec's type has 5 fields, but C134Aura's volumes reading compares "ShapeStyle and ShapeInOut equal CosFx.Volume's".
   - CosmeticFx must also set those enums without its own name lookup.
   - So the plan carries them (7 fields). A Style or InOut name that is no Enum item makes Volume return nil (a point), and the row check reports it.
2. "Each lookup under pcall".
   - The Enum names resolve through maps built once from GetEnumItems(). A missing name reads nil and never throws, which is the same guarantee without a pcall per call.
3. The FxHarness control at ">= 4" alone would not prove V1.
   - By the rules, the existing fixture already gives about 5 problems before the Torus row: the 41 burst over 40, FxLive and FxQuiet against the sums, Live 99 over 40, and glow 0.8 on a Rare.
   - So the control also requires a problem naming "Shape Torus". The >= 4 threshold is kept as CONTROL_PROBLEMS.
4. Mark 12's control is stronger than "unchanged".
   - The Task asks for a control that fails first for each volume change. So the C134Off control also needs volume parts while on, from the FxOff rig wearing HUB_WORST's aura (whatever you wear).
   - `_ResetPlays()` now runs before the switch-off, so a match WinFx still playing cannot read as the switch's own leftover.
   - The spec's D3 says dropAll removes "every" volume. That is true for the town. Shots end on their timer and room entries on ClearPreview, as holders always did.
5. Mark 11's control is gated on keptVolumes > 0 too: the spec's Checks row says "previews and their volumes outlive the close". Every aura row has one joiner, so the first aura's room entry always has one.
6. A volume needs `running`.
   - cloneAttachment makes no volume unless Init passed the switch, so a part never exists without the Heartbeat follow.
   - Studio's KitAssets override flipped on after a switched-off Init gives points.
7. Debug().volumes adds `moved` (the last follow's count) beyond { town, room, shots, folder }.
   - playKillAt files any volume into the shot although KillFx is no Volume slot, so a later Slots lever cannot leak a part.
8. I did not add a runtime "no lead in a volume" guard in CosmeticFx. V2 in Validate is the check, so CosmeticFx, the probes and V2 share one definition (CosFx.Volume ~= nil). The aura rings carry no Shape, so none is planned today.
9. Question for the Game Master: make_fx_ladder --check will differ after the apply. ladder-checks.json records Theme.luau's sha1 under inputs. Refresh it after the mirror, as after the budgets apply (fe7449e4). No ladder number changes: the parse shows every other row equal.

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No Studio write this run. The offline files are checked instead: bytes, djb2 and lines in summary.json; new\ = lint\ = gate copy (cmp); --!strict on line 1 of all six; LF, no BOM.
- [x] Remote cross-reference: no remote added or changed (gate copy remote-audit: 28 handlers, 55 callers, 0 findings; R1 0)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1, untouched (ReceiptService; no money code touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched; E5/R3 0 on the gate copy
- [x] Every DataStore write has a literal pcall( (E4): no DataStore code touched; SCHEMA_VERSION = 3 (unchanged, hash ac396a5502ad4479)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Every tunable is a Theme.Fx.Cos.Volume row. Probe and harness numbers are named test constants. CosFx's 0, 1 and 0.001 are named (CLOSED_DISC, WHOLE_SHAPE, SHAPE_TOLERANCE).
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created (offline). The run-time Folder and parts are proved by C134 marks 8, 11 and 12 and walkthrough steps 2 and 5 after the apply.
- [ ] get_console_output clean
  No Studio call this run.

ISSUES:
#1 [LOW]: KeepFx leaves room volumes emitting at a destroyed clone's last spot until ClearPreview
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx followVolumes / WardrobeStage KeepFx break
Expected: nothing outlives the room.   Actual: with the Studio-only KeepFx break, the clone (and so each anchor) is destroyed, but its room entries' volume parts stay in the Folder, Full, at their last frame until ClearPreview. Holders went with the clone before.
Impact: none for players (Studio break only). Mark 11's control reads this state and then calls ClearPreview. Every real close path (WardrobeStage Leave, ChestCutscene's teardown) calls ClearPreview.
Fix: luau-reviewer — judge it; no change proposed (the spec's control depends on volumes outliving the close).
#2 [LOW]: make_fx_ladder --check reports a difference after the apply
Location: T-Interactive/games/voxelwars/tools/kit/ladder-checks.json (inputs: Theme.luau sha1)
Expected: --check ok.   Actual: the Theme's sha1 changes (it already did with cause 1 alone).
Impact: none in game; a tooling check reads red until refreshed.
Fix: Game Master — regenerate ladder-checks.json after the mirror, as in fe7449e4.
#3 [LOW]: Not proven offline: Bottom-facing Disc direction (R-V1), the follow in play, and the look
Location: Fx_Aura_Frost Snow_2, Fx_WinFx_Confetti 1-3, Fx_WinFx_Starfall Star_2
Expected: snow and confetti fall across the disc.   Actual: not observable without a session.
Impact: if a Bottom Disc misbehaves, those showers look wrong; the lever is Volume.DirectedShape = "Box" (one Theme row).
Fix: Game Master — the C134 session and retake part 2 (D12) with valid stills (D11).

WAITING ON AIDEN:
- None (new). The spec's four studio_ui asks stand as the Game Master filed them; the save ask covers these six files.

TOTAL: 6 scripts prepared offline (0 written in Studio), 12894 lines (Theme 2327, CosFx 1261, CosmeticFx 1990, FxProbe 2463, WardrobeProbe 3525, FxHarness 1328)
READY FOR REVIEW
