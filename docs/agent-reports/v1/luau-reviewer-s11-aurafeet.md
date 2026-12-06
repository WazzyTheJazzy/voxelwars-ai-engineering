<!-- Filed verbatim in substance by the Game Master from luau-reviewer's returned message (its harness writes no report files). 2026-11-18. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURAFEET (HIGH) review, 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). Offline review from files; no Studio call made, by instruction.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-aurafeet.md (filed by the Game Master)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md (Feet/Spot/Trail anchors at line 290, Spot at line 344, Config row at line 605, C134 at lines 677-692) and reports/v1/wardrobe-art/mythic-fx-spec.md
Task: Review the prepared R2-S11-AURAFEET fix (Theme, CosmeticFx, CosFxService, FxProbe in scratchpad s11-aura1\new): Feet frames from CharacterRig.RootCenterY() x GetScale(), the Theme row gone, and a C134 Aura Feet check whose control at 3.4 fails first.
Scope: FOCUSED. 4 scripts changed, 1 a Studio-only probe. Read in full: CosmeticFx new (1261/1261) and CharacterRig (220/220); FxProbe new 1-300, 540-800, 1140-1168, 1225-1275 of 1276 plus every helper the new code calls; CosFxService new 1-75, 120-152, 186-206 and the tail; Theme new 18-30, 470-492 and the tail. Everything outside the diff hunks is byte-identical to orig (diff -u; orig = mirror under cmp). 22 integration points checked. Out of scope: FxProbe's unchanged readings (C134Caps, Trail, Items, Kill, Off); the only shared API they touch is PlayPreview/ClearPreview, checked.
Completeness: every changed hunk, every function it calls or that calls it, and all four tails read. Recomputed: Theme 86179/1738746139/2268, CosmeticFx 38570/3421878540/1261, CosFxService 18753/2043103807/550, FxProbe 45937/1660042331/1276. No CR bytes; --!strict on line 1 of all four.
Play session: none (no Studio call). Nothing applied in Studio.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (on the copy with the four new files: 155 scripts; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (v3, ac396a5502ad4479), selene 0 (live control 1 error, 1 warning), stylua 0 (broken-copy control exits 1); blocking 0).

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 5)

#1 [LOW]: The finding's 3.05 misreads the floor, and buglist.md repeats it (agrees with scripter LOW #1)
Location: reports/v1/experience-designer-s11-f-review.md:81 and buglist.md:4
Expected: the rig stands 3.25 above the floor it stands on (town root 210.750; Terrace_Top, solid, top 207.5, world/70_town_spawnpad.luau:12). The old 3.4 put the ring 0.03 under the collision floor and 0.06 under the visible paving (Pave_Terrace top 207.53, Terrace_Medallion top 207.56, both non-colliding per art/world/manifest.json and town-placement.json:438/978); the motes sat 0.15 above the floor instead of 0.30.
Actual: both texts say floor 207.700, gap 3.05, ring "0.23 under". 207.7 is the top of the SpawnLocation (CanCollide false, Transparency 1, world/10_zones_core.luau:53-54); the SpawnTile under it is not solid (world/50_v2_lib.luau:964).
Impact: none after this fix; adopting 3.05 would have floated every ring 0.20 too high.
Fix: Game Master — when R2-S11-AURAFEET moves to FIXED, correct the text to "root stands 3.25 above Terrace_Top (207.5; the 207.7 read was the non-colliding SpawnLocation), so the ring sat 0.03 under the floor and 0.06 under the paving; fixed by Feet frames at CharacterRig.RootCenterY()".

#2 [LOW]: The docs still name RootAboveFeet 3.4 (agrees with scripter LOW #2)
Location: reports/v1/roblox-architect-slice11-vfx.md:290, 344, 605; tools/kit/make_fx_filing.py:29 (docstring)
Fix: line 290 -> "Feet is the root minus `CharacterRig.RootCenterY()` × the model's `GetScale()` (3.25 for this rig: its soles; R2-S11-AURAFEET)."; line 344 `No hit: from − (0, RootAboveFeet, 0).` -> `No hit: from − (0, CharacterRig.RootCenterY(), 0).`; delete the row at 605 `| ...RootAboveFeet | number | 3.4 | CosFxService, CosmeticFx | the tool's rig frame (feet 0, root 3.4, head top 6) |`; make_fx_filing.py:29 `the feet (the client puts them at the root minus Theme.Fx.Cos.RootAboveFeet)` -> `the feet (the client puts them CharacterRig.RootCenterY() under the root: the rig's soles)`. make_fx_tex.py:758 describes the tool's own rig and stays.

#3 [LOW]: The C134 mark 8 row in the spec does not name the new Feet check (agrees with scripter LOW #4)
Location: reports/v1/roblox-architect-slice11-vfx.md:688
Fix: replace the row with: `| 8 | Aura | client (FxProbe C134Aura) | hub, standing: each attachment of your aura and of a WinFx_Beam preview played on you sits at the floor under you (a CanCollide ray from your root) plus its template height, within 0.05 (R2-S11-AURAFEET); your root has `CosFx_Aura` with the row's 2 emitters, LockedToPart, template rates (LowRate on low-end); 8 fixture wearers give exactly the 6 nearest within 60 on; one at 61 is off; room open: every town aura disabled; t134Match: 0 `CosFx_Aura` on any character within 1 s; back in the hub: on again | `CosmeticFx._SetFeet(3.4)` (Slice 11's frame): both Feet gaps 0.15 > 0.05; `_Break("AuraInMatch")`: yours stays in the match; the mark's control fails only when both do |`

#4 [LOW]: C39's STAND_TOLERANCE 0.15 equals this fault's size (LOW, optional)
Location: ServerStorage.VoxelTest.MetaHarness:1442
Impact: none on this fault (C39 measures the rig's stand, which was right; the fault was the effect frame). The new C134 Aura Feet check is the right guard.
Fix: luau-scripter, optional, at the next MetaHarness touch — STAND_TOLERANCE 0.05, only after one play run of C39 shows live player and bot stands within 0.05.

#5 [LOW]: The fixed aura ring is coplanar with the gold carpets in three town rooms (new, visual, not confirmed)
Location: world/43f_file_fx.luau:124/133/142/151/160 (`N=AuraRing_1 P=0,0.12,0` on all 5 auras) against Carpet_Gold (top +0.12, at floor y 201.5 in forge-placement.json:1305, library-placement.json:1483, shop-placement.json:1392) and Carpet_Runner_28 (top +0.10, classes-placement.json:1745), both non-colliding.
Actual: after this fix the ring sits exactly on the Carpet_Gold top (201.62) and 0.02 over the runner; on the pale paving it clears by 0.09.
Impact: possible z-fighting while a wearer stands on those carpets.
Fix: experience-designer — add one still on Carpet_Gold in the Shop to the 12-16 retake; if it flickers, the lever is the template row (AuraRing_1 y), not code.

KID SAFETY: paid grants only in ProcessReceipt (one assignment, ReceiptService:82), untouched; PolicyGate untouched; no TextBox; no remote added, changed or handled; KillFx_Play/WinFx_Play payloads server-made and client-validated (isWholeIn, isSpot, the Model check).

VERIFIED CORRECT:
- Root cause: Config.Character.Rig legs 2.25 studs, RootSize.Y 2, HipHeight 0, so RootCenterY = 3.25 (CharacterRig.luau:41-43; Build:83); town 210.750 - 207.5 = 3.25; the old 3.4 reproduces every measured attachment in town and room; every rig is the one CharacterRig rig at scale 1 (players via StarterCharacter = Build with HipHeight rewritten to RIG.HipHeight; bots via Build; the room clone placed at Anchor_Clone + RootCenterY; the reveal rig at anchorRig + RootCenterY; FxProbe fixtures Build; the only ScaleTo calls are item models). Crouch never moves the root's height (StanceService WalkSpeed only, Stance CameraOffset only, Crouch clips are Motor6D.Transform; HipHeight writers pinned).
- The fix: feetOf at both call sites (entry.Host and playWinOn's character are Models); the KillSpot fallback; no RootAboveFeet code reader left anywhere (harnesses, probes, tools, pipeline); Theme is deepFrozen and the removed key reads nil without error; the CharacterRig require is safe on both sides (requires only Config, creates and connects nothing, no cycle, already required by 22 modules).
- _SetFeet: assertStudio first, input validated, early return on no change, drops and rebuilds only town aura entries, cannot reach live (FxProbe Studio-only), cleared by resetAll on every exit path.
- C134 Aura Feet check: control first, rebuild before each read, gap exactly the frame error (aura templates have no orbit; WinFx_Beam's 5 attachments on the frame), expected control 0.15/0.15 and real 0/0, fails closed when not standing or no template, floorUnder skips the non-colliding art floors, the preview token is this preview's, ClearPreview leaves C134Win's counters alone; FxHarness reads e.ok and e.control.failed, so the nested control works; MARKS still 12 rows.
- Publish safety: KIT_ART_ENABLED and WARDROBE_ENABLED = IS_STUDIO; CosmeticFx, Wardrobe and CosFxService load only under the switches; Theme's diff is the one row replaced by two comment lines; every Config.IsStudio guard and switch line byte-identical; live v620 behaviour identical.
- Cross-system: no remote, Config key or schema touched (v3 hash unchanged); digest 1850393607 reproduced from the orig rows and 2884464183 with the four new rows.
- Conventions: --!strict, task.*, descriptive names; the probe constants are test values under the probe's test header; the game code adds no number.

Not confirmed (runtime; the post-apply play check): (1) the live stand reads 3.25 ± 0.05 (C134Aura hub phase standing on Terrace_Top: real.feet aura 0 / win 0, control.feet 0.15 / 0.15; anything above 0.05 fails closed and must be read, not loosened); (2) the 5 auras visible once above the floor (the 12-16 retake; weak by day would be R5, a separate cause); (3) #5's carpets in the same retake; (4) the apply itself: four files in one Edit pass, each row's bytes and djb2, place digest 2884464183.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. All five are LOW and none blocks the apply. Apply all four files in one Edit pass before any play session (Theme alone beside the old CosmeticFx computes -nil on every aura attach), then the digest check, then C134 in play (FxMarks 12 of 12), then the 12-16 retake with #5's still.

VERDICT: PASS
