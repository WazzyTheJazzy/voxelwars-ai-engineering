## Revision 2

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, build step 3, revision 2: both reviewers' proven copies assembled (PREP ONLY, offline, NOT applied)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704). Not called. No writes, no commits.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-step3-prep.md (this section on top; the revision 1 report follows unchanged below)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md; reviews luau-reviewer-s11-step3-a.md (PASS, LOW #1 and #2 taken) and luau-reviewer-s11-step3-b.md (NEEDS FIXES #1-#7)
Mode: B targeted fixes (assembly: no code written here; every changed byte comes from a reviewer's proven copy)
Task: rebuild new/, edits/, summary.json and the proofs from the two proven sets, for acceptance by byte comparison

Scratch: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-step3\
- Revision 1 is kept whole in rev1\: new/, edits/, summary.json, the calc outputs and the revision 1 report (rev1\luau-scripter-s11-step3-prep.rev1.md). Its final digest was 2460806863.
- Revision 2 is in new\, edits\, summary.json and calc\.

FILES REPLACED (cmp exits 0 for all 7; bytes / djb2 / lines):
| Script | Source | Revision 2 | cmp |
|---|---|---|---|
| CosFx | review-s11a\new\CosFx.luau (half A LOW #2: GLOW_TOLERANCE) | 22632 / 2649558527 / 675 | equal |
| CosFxService | review-s11a\new\CosFxService.luau (half A LOW #1: the kill window adds ClearPad) | 18560 / 249251842 / 548 | equal |
| Theme | review-s11b\proposed\Theme.luau (half B #2: Boxes.WidePhone and Shots.Wide.PhoneBox) | 85134 / 3205997491 / 2256 | equal |
| WardrobeStage | review-s11b\proposed\WardrobeStage.luau (half B #1 and #7: playFx once a frame per id, syncFx and playFx under safely) | 78387 / 898509489 / 2308 | equal |
| WardrobeProbe | review-s11b\proposed\WardrobeProbe.luau (half B #3: the C134Room close reading; #4: the room needs attached > 0) | 116695 / 156574414 / 3440 | equal |
| FxProbe | review-s11b\proposed\FxProbe.luau (half B #4: itemRates counts emitters; #5: C134Off counts after the clear) | 40996 / 2728483394 / 1150 | equal |
| FxHarness | review-s11b\proposed\FxHarness.luau (half B #6: every mark resets its overrides) | 40090 / 2625555237 / 1229 | equal |

The other 10 files are byte-identical to revision 1 (cmp against rev1\new\): MetaConfig, Net, Wear, WardrobeRules, KitArt, Main, CosmeticFx, ClientMain, Wardrobe and MetaHarness. The two sets touch disjoint files, as stated.

APPLY TABLE, revision 2 (summary.json applyOrder; Edit datamodel; edits\<Name>.json; the before values are unchanged from revision 1):
| Step | Script | Write | After bytes / djb2 / lines | Scripts | Digest after |
|---|---|---|---|---|---|
| 0 | (base) | | | 147 | 2384208247 |
| 1 | Theme | edit 3 | 85134 / 3205997491 / 2256 | 147 | 1786346820 |
| 2 | MetaConfig | edit 3 | 121602 / 3513523754 / 3516 | 147 | 2724739992 |
| 3 | Net | edit 2 | 5581 / 2444474199 / 154 | 147 | 1633526321 |
| 4 | CosFx | create (ModuleScript) | 22632 / 2649558527 / 675 | 148 | 1544563558 |
| 5 | Wear | edit 6 | 27860 / 3240711369 / 788 | 148 | 3812104703 |
| 6 | WardrobeRules | edit 2 | 34632 / 3275315554 / 970 | 148 | 1684699474 |
| 7 | KitArt | edit 5 | 26928 / 3869616775 / 765 | 148 | 2454878632 |
| 8 | CosFxService | create (ModuleScript) | 18560 / 249251842 / 548 | 149 | 3324783312 |
| 9 | Main | edit 2 | 8977 / 1827441281 / 246 | 149 | 606230125 |
| 10 | CosmeticFx | create (ModuleScript) | 37072 / 4009737645 / 1227 | 150 | 2839825752 |
| 11 | ClientMain | edit 1 | 6480 / 1178519403 / 183 | 150 | 122066896 |
| 12 | WardrobeStage | edit 13 (or the whole alternate) | 78387 / 898509489 / 2308 | 150 | 983699058 |
| 13 | Wardrobe | edit 6 | 63377 / 3269679286 / 2140 | 150 | 3270591957 |
| 14 | WardrobeProbe | edit 8 (or the whole alternate) | 116695 / 156574414 / 3440 | 150 | 2095884322 |
| 15 | FxProbe | create (ModuleScript) | 40996 / 2728483394 / 1150 | 151 | 2679632828 |
| 16 | FxHarness | create (ModuleScript) | 40090 / 2625555237 / 1229 | 152 | 1329692516 |
| 17 | MetaHarness | edit 2 | 136255 / 4112799438 / 4264 | 152 | 1169162929 |

Final digest: 1169162929, 152 scripts.

Edits:
- Theme's list grew from 1 to 3 edits (the two Wardrobe rows are separate hunks).
- The other modified files keep their edit counts.
- The five creates are whole-Source content in one edit with an empty old_string and className.
- Every old_string is unique at its turn.

Hard edges are unchanged.
- Live: Theme, then CosFx, then Wear. Wear requires CosFx on every server and client, and CosFx reads Theme.Fx.Cos at load. The two new Theme rows live inside Theme.Wardrobe, which only room modules read, so they add no live edge.
- Studio: 1 before 2 and 7; 3 before 8; 10 before 11 and 12; 4, 6 and 12 before 13; 10 and 12 before 14.
- Every prefix is still publish-safe. Rollback is still the reverse order, and the per-step reasons are in summary.json.

DIGEST CROSS-CHECK: no disagreement. All three tools agree at every step and on the base, run over revision 2's new/:
- my calc\digest.mjs (calc\digest.json);
- the half B reviewer's review-s11b\tools\digest_review.mjs (calc\digest-review-b.json): it reads new/ for the non-proposed files, so half A's two copies are swapped in;
- the half A reviewer's review-s11a\digest_fixed.mjs (calc\digest-review-a.txt).

One expected difference: review-s11b\digest-review.json as saved by that reviewer was made with revision 1's CosFx and CosFxService. It equals this chain at steps 1-3 and differs from step 4 on, which is the half A swap. It is not a disagreement.

PROOFS (revision 2):
- REPLAY (calc\replay.txt): "REPLAY OK: every list rebuilds new/ byte for byte".
  - All 17 lists replay, and so do the WardrobeStage and WardrobeProbe whole alternates.
  - Every file has --!strict on line 1, LF only, and the expected last line.
- StyLua --check: exit 0, 17 files (calc\stylua-check.txt).
- Selene: 0 errors, 0 warnings, 0 parse errors (calc\selene.txt), with the game's configs. The read-back chunk is also Selene-clean.
- Scratch mirror-gate on a fresh gate copy (gate\new, rebuilt from the mirror at 8f33b4ae plus revision 2): MIRROR GATE PASSED, 152 scripts, totals clean (calc\gate-new.txt).
  - remote-audit 0 (handlers 28, callers 53, unchanged); exploit-lint, content-lint, schema-guard (v3, quiet), Selene and StyLua all 0.
- Planted R1 control (gate\ctl, an OnServerEvent on KillFx_Play in CosFxService): MIRROR GATE FAILED with R1 HIGH at CosFxService.luau:462 (calc\gate-control.txt).
- The repo is unmodified: git status is clean apart from this report.
- LIVE PROOF (calc\live-proof.txt): "LIVE PROOF OK (103 checks)".
  - The checks from revision 1 all pass.
  - The Theme check now allows exactly the two new room rows. The proof uses an LCS line diff and shows 0 lines removed. Every changed line lies in Fx.Cos, except Boxes.WidePhone (with its comment) and Shots.Wide.PhoneBox inside Theme.Wardrobe.
  - Theme.Wardrobe's Boxes and Shots are read in code only by WardrobeHarness, WardrobeRules and WardrobeStage: room and harness modules.
  - With the switches off, Theme adds 69 code lines outside gates, all allowed (the Cos rows plus the two room rows), and removes 0.
  - D2: the FEEL bodies in WardrobeStage are byte-identical to the mirror: stepPending, putOn, TryOnPiece, warmPiece and dropWarm. The review's proposed-B blocks (2, 1a, 1b, 1c) and proposed-D blocks (1, 2) each occur once. The LOAD reads are unchanged (6 rows), and there is one RenderStepped connection.
  - D3 (new): WardrobeStage revision 2 differs from revision 1 only in syncFx, playFx and the fxPlayedId state; the code outside them is 1953 lines, equal line for line.
    - syncFx and playFx run their effect calls under safely.
    - playFx skips only a second play of the same id in one frame.
    - Half B #1 and #7 therefore touch none of the FEEL bodies or the review blocks.
- calc\readback-hash.luau: the header carries the revision 2 digest after each step and the final 1169162929. It is read-only and Selene-clean.

RE-CHECK PLAN, revision 2: the revision 1 plan below stands, with these changes:
- Step 3 expects 152 scripts and digest 1169162929 after the apply, and each step's digest from the table above.
- Fold in the reviewers' "Not confirmed" items, in the session and in the F captures:
  1. WinFx framing (half B): on the WinFx chip the Full shot's Boxes.Full tops at y 8.1, but Fireworks bursts at y 10.6 and Confetti and Starfall start at y 12-13. Part of each WinFx plays above the frame. Capture one WinFx preview per row on desktop and on a phone. Judge it in the F review with experience-designer; the lever is a taller WinFx shot box (a Theme row).
  2. WidePhone crop (half B): on a phone, the Aura chip's collapsed-sheet shot frames Boxes.WidePhone. Capture it with a tall hat worn (for example Ember Lantern Crown or Prism Halo) and with an Aura playing; confirm the hat is not cut at the top. Read C133 Frames for the Aura chip on every phone fixture.
  3. FlipbookIncompatible: during play, Client datamodel, read ParticleEmitter.FlipbookIncompatible on Assets.Fx.Cos for one Grid4x4 emitter (Fx_KillFx_Poof's Fx_Puff) and one Grid2x2 emitter (Fx_Mythic_PrismHalo's Fx_Shard). Both must be false. If one is true, the texture does not fit its layout; that is experience-designer's fix, and the frames would draw wrong.
  4. C134Win's control is a constant `failed = true`, which no mark reads. WinFx mark 9 is gated by the server's WinFxToAll control and C134Kill's NoWinPause control, not by it. Confirm this in the evidence. If the Game Master wants C134Win to carry a real control, that is a follow-up and needs no code change in this revision.
  5. Script Analysis on all 17 scripts after the apply (prep #9 and both reviews). Strict warnings never stop a script at run time. Any finding goes back to luau-scripter as a fix.
  6. Also carried from the reviews:
     - KitArt and CosFx running on the real templates (C134 Rows, C130 Templates);
     - the runtime sends and receives (C134 marks 4-9 and 12);
     - C133TryOn reading KillFx_Poof's preview inside its 1.1 s life;
     - the live caps readings, which have only the pure SceneSum control;
     - Test 7 memory (prep #8);
     - a Team Create drop between steps (compare readback-hash after each).

ISSUES:
- None new.
- Revision 1's #1 (the Aura Wide shot's PhoneBox) is fixed by half B #2's two Theme rows; confirm it with re-check item 2.
- Revision 1's #2-#9 stand as written below. #9, Script Analysis, is re-check item 5.

WAITING ON AIDEN:
- None new. Still open and unchanged: the Slice 11 session (studio_ui), the save after review (studio_ui), the F review page (studio_ui), ask 53 widened (live_publish), and Slice 12's pool table (pricing).

TOTAL: 17 scripts (5 new, 12 modified), 25859 lines after the apply (+4829 new-file lines, +1004 lines in modified files); 147 → 152 scripts
READY FOR REVIEW

---

(Revision 1, unchanged)

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, build step 3: the effects code (PREP ONLY: prepared and proved offline against the mirror, NOT applied to Studio)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704). Not called: every fact came from the mirror. No play session, no writes.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-step3-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md, with experience-designer-s11-step2.md (the template contract as built, HANDOFF and ISSUES #1-#7)
Mode: E cross-cutting (shared, server, client, room UI, probes and harness), prepared offline
Task: all of build step 3 in the spec's order (Theme → MetaConfig → Net → CosFx → Wear → WardrobeRules → KitArt → CosFxService → Main → CosmeticFx → ClientMain → WardrobeStage → Wardrobe → WardrobeProbe, FxProbe → FxHarness, MetaHarness), as multi_edit lists with replay, digests, lint, gate and the live proof

Both halves are done. Steps 1-9 (shared and server) and steps 10-17 (client, room, probes, harness) are each complete. If the Game Master wants two sessions, the clean stop is after step 9 (Main): the server then sends to clients that do not listen yet, which is harmless.

Base: src-mirror at 8f33b4ae. HEAD is 24b1edc7, which changes only state.json. The mirror holds 147 scripts with read-back digest 2384208247, recomputed from .mirror-manifest.json and equal to the prompt's.
Scratch: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-step3\
- orig/: the 12 changed scripts as in the mirror.
- new/: all 17 prepared sources.
- edits/: the multi_edit lists, `<Name>.json`, plus `WardrobeStage.whole.json` and `WardrobeProbe.whole.json` and `edits/summary.json`.
- summary.json: the apply order, digests, hard edges and rollback.
- calc/: the tools and their outputs (listed under PROOFS).
- lint/: the files as linted.
- gate/new (the gate copy), gate/ctl (the control).

SCRIPTS CREATED: (prepared, not applied; the read-back is the offline replay: the list rebuilds new/ byte for byte)
- game.ReplicatedStorage.Shared.CosFx (ModuleScript, 674 lines, 22525 bytes, djb2 2884313707, ends `return CosFx`)
  - The pure effect rules: Enabled, TemplateKey, Template, ItemFx, Pick, Order/IndexOf/IdAt (the S→C index), Budget, TemplateLive, Quota, SceneSum, Rank, TrailLook, CardImage, Validate(root?) and Expected.
  - Studio-only `_SetQuota`.
  - Requires Config, KitAssets and Theme only. No instance, connection or yield at load.
- game.ServerScriptService.Server.Services.CosFxService (ModuleScript, 547 lines, 18380 bytes, djb2 2904968662, ends `return CosFxService`)
  - The server decides every KillFx (Death) and WinFx (MatchEnded) as decisions 5 and 6 say: KillSpot, Recipients, DecideKill (with reasons) and Debug.
  - Studio-only: `_Break`, `_TestDeath`, `_TestEnd` and `_ClearFixture`.
- game.StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1227 lines, 37072 bytes, djb2 4009737645, ends `return CosmeticFx`)
  - The one client controller:
    - the scan every RankSeconds, with scene quotas, lazy attach and detach, and rate-only tier changes;
    - orbits and Win_Beam's fade, all on Heartbeat;
    - KillFx on Terrain (issue #2) and WinFx on the root, with payload checks;
    - room previews, the ledger (Debug) and the Studio overrides.
- game.StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 1134 lines, 40512 bytes, djb2 2205942296, ends `return FxProbe`)
  - A Studio-only `Run` BindableFunction with readings C134Caps, C134Trail, C134Aura, C134Items, C134Kill, C134Win, C134Off and C134Reset.
- game.ServerStorage.VoxelTest.FxHarness (ModuleScript, 1214 lines, 39487 bytes, djb2 868600095, ends `return FxHarness`)
  - Commands: t134Begin, t134Match, t134Kill, t134Win, t134End and `check C134` (12 marks).
  - Attribute FxMarks.

SCRIPTS MODIFIED: (prepared, not applied; before -> after lines; every list replays byte for byte)
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2175 -> 2253) [surgical, 1 edit]
  - Adds `Fx.Cos`, every row in the spec's Config table, inside the deep-frozen literal.
  - Also adds BudgetTolerance, KillFx.RayLift, ClearPad, Card, MaxSpotMagnitude and DebugLog (ISSUE #5).
  - The switch lines are byte-identical.
- game.ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3424 -> 3516) [surgical, 3 edits]
  - The `if Theme.KitArt.Enabled` SLOTS block gains KillFx, Aura and WinFx after Outfit.
  - CosmeticRow gains `Set: string?` and `Fx: string?`.
  - A gated block after SLICE10_WEAR adds:
    - the 21 rows (Crates NONE, InIndex false, rarity colour; the new trails' manifest colours; Set; Fx = Fx_<Id>);
    - Meta.Cosmetics.ItemFx (8 rows);
    - Gaps KillFx_Play 0.5 and WinFx_Play 5;
    - Copy.ItemFx "%s effect: %s".
  - The Rows/List loop stays last. No existing row changes.
- game.ReplicatedStorage.Shared.Net (ModuleScript, 146 -> 154) [surgical, 2 edits]
  - `if Theme.KitArt.Enabled` inserts KillFx_Play and WinFx_Play after the Polish block.
  - The header documents both as Server -> Client.
- game.ReplicatedStorage.Shared.Wear (ModuleScript, 747 -> 788) [surgical, 6 edits]
  - Requires CosFx.
  - AttachTrail's template branch clones TrailA and TrailB as CosmeticTrailA and CosmeticTrailB (their Positions kept) and the Trail between them as Cosmetic_Trail. The Stream is never cloned.
  - Worn().Trail adds Width and Texture; WornInfo gains both fields.
- game.ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 956 -> 970) [surgical, 2 edits]
  - Adds `ItemFxNote(row)`. It is pure and returns nil with the switch off.
- game.ServerScriptService.Server.Services.KitArt (ModuleScript, 541 -> 765) [surgical, 5 edits]
  - commonFaults: the Fx family allows Attachments of any name, ParticleEmitter, Trail and Beam, and refuses any part.
  - A new `fxFaults` holds the Template contract:
    - folder attributes, slot, anchor and budgets;
    - a per-class attribute allow-list (Flash, Shape, ShapeSize, Aspect, Stream, Fade, FadeSeconds and FxFlashes are allowed, per step-2 HANDOFF);
    - disabled emitters with their slot's rates;
    - rbxassetid textures, or the stand-in only with KitStandIn;
    - the DropTrail ribbon and at most one stream;
    - item hosts and orbit planes;
    - beams and trails between the template's own attachments;
    - with final: no stand-in.
  - Init is unchanged.
- game.ServerScriptService.Server.Main (Script, 231 -> 246) [surgical, 2 edits]
  - After CosmeticService.Init: `if Theme.KitArt.Enabled`, FindFirstChild("CosFxService"), then pcall Init, with warn "[Main] CosFxService failed:".
- game.StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 176 -> 183) [surgical, 1 edit]
  - After the HubWorldFx spawn: `if Theme.KitArt.Enabled then task.spawn(require(CosmeticFx).Init)`.
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript, 2206 -> 2292) [13 edits; whole-Source alternate]
  - Enter runs Strip(clone), then one SyncPreview after dressing.
  - wearSlot plays KillFx or WinFx on its own chip and re-syncs after Head, Cape, DropTrail and Aura.
  - playFx: the KillFx at the floor point under Anchor_Dummy, at Origin's Y; the WinFx on the clone with Clips.Win; once a frame.
  - SetChip: flex on KillFx (not under reduced motion); a chip opened with an id plays.
  - New `Replay(slot)`.
  - Leave calls ClearPreview under its own safely, unless KeepFx.
  - Debug().fx.
  - The veiled try-on wait and both FEEL review block sets are byte-intact (LIVE PROOF D2).
- game.StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript, 2116 -> 2140) [surgical, 6 edits]
  - mountIcon shows CosFx.CardImage when the key has no IconRects cell.
  - The ItemNote reads `case.Note or ItemFxNote(row) or Notes[chip]`.
  - Every KillFx or WinFx tap ends with `WardrobeStage.Replay(slot)`.
  - Locker_Equip is still the one thing sent.
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 3058 -> 3404) [8 edits; whole-Source alternate]
  - The C133 DropTrail shows-branch compares against CosFx.TrailLook: Texture, width ±0.001 and white.
  - shows() covers KillFx, Aura and WinFx through their previews (ISSUE #2).
  - New reading C134Room, with its KeepFx control.
- game.ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4250 -> 4264) [surgical, 2 edits]
  - One FindFirstChild + pcall load block for FxHarness, and one header line.

APPLY TABLE (summary.json applyOrder; Edit datamodel; lists in edits/<Name>.json; digest = calc/readback-hash.luau after the step)
| Step | Script | Write | Before bytes / djb2 / lines | After bytes / djb2 / lines | Scripts | Digest after |
|---|---|---|---|---|---|---|
| 0 | (base) | | | | 147 | 2384208247 |
| 1 | Theme | edit 1 | 80986 / 1710031355 / 2175 | 84917 / 2955758200 / 2253 | 147 | 728584294 |
| 2 | MetaConfig | edit 3 | 116600 / 2384904828 / 3424 | 121602 / 3513523754 / 3516 | 147 | 1666977466 |
| 3 | Net | edit 2 | 4937 / 4239559536 / 146 | 5581 / 2444474199 / 154 | 147 | 575763795 |
| 4 | CosFx | create (ModuleScript) | - | 22525 / 2884313707 / 674 | 148 | 1025633055 |
| 5 | Wear | edit 6 | 25870 / 1486922534 / 747 | 27860 / 3240711369 / 788 | 148 | 3293174200 |
| 6 | WardrobeRules | edit 2 | 33824 / 3729675930 / 956 | 34632 / 3275315554 / 970 | 148 | 1165768971 |
| 7 | KitArt | edit 5 | 18385 / 799815528 / 541 | 26928 / 3869616775 / 765 | 148 | 2510041217 |
| 8 | CosFxService | create (ModuleScript) | - | 18380 / 2904968662 / 547 | 149 | 484221320 |
| 9 | Main | edit 2 | 8414 / 3011824103 / 231 | 8977 / 1827441281 / 246 | 149 | 966279365 |
| 10 | CosmeticFx | create (ModuleScript) | - | 37072 / 4009737645 / 1227 | 150 | 140214192 |
| 11 | ClientMain | edit 1 | 6167 / 430563413 / 176 | 6480 / 1178519403 / 183 | 150 | 1229198632 |
| 12 | WardrobeStage | edit 13 (or whole) | 73945 / 2372827079 / 2206 | 77773 / 549502156 / 2292 | 150 | 4103652497 |
| 13 | Wardrobe | edit 6 | 62155 / 1429411323 / 2116 | 63377 / 3269679286 / 2140 | 150 | 2095578100 |
| 14 | WardrobeProbe | edit 8 (or whole) | 103999 / 2223426169 / 3058 | 115339 / 3845511697 / 3404 | 150 | 2287779799 |
| 15 | FxProbe | create (ModuleScript) | - | 40512 / 2205942296 / 1134 | 151 | 3592807224 |
| 16 | FxHarness | create (ModuleScript) | - | 39487 / 868600095 / 1214 | 152 | 910130850 |
| 17 | MetaHarness | edit 2 | 135788 / 448044665 / 4250 | 136255 / 4112799438 / 4264 | 152 | 2460806863 |

Step 14 in the spec is two writes (WardrobeProbe and FxProbe), and step 15 is two (FxHarness and MetaHarness), so the table has 17 rows. Every file stays under the 200,000-character Source limit; the largest is MetaHarness at 136,255.

Publish safety per prefix. A live server and client have Theme.KitArt and Theme.Wardrobe off, and the KitAssets override is Studio-only.
- Steps 1, 2 and 3 are publish-safe alone:
  - Theme adds data only;
  - MetaConfig and Net add only gated additions.
- Step 4 (CosFx) is publish-safe: it is a pure module that nothing live requires yet.
- Step 5 (Wear) is publish-safe only with steps 1 and 4 in place, and the order puts them first.
  - Wear requires CosFx on every server and client (CosmeticService requires Wear), and CosFx reads Theme.Fx.Cos at load.
  - So Theme, CosFx and Wear must never be published out of this order. This is the one live hard edge.
  - With all three in place, live Wear behaves as today. CosmeticService calls AttachTrail only when Wear.Enabled(), and CosFx.Template is nil when off.
- Steps 6-17 are each publish-safe:
  - WardrobeRules has no live requirer;
  - KitArt, CosFxService and CosmeticFx are required only through gated paths;
  - Main and ClientMain change only gated blocks;
  - WardrobeStage and Wardrobe are room-only;
  - WardrobeProbe, FxProbe, FxHarness and MetaHarness are Studio-only.

Studio-only edges (not a publish risk):
- 1 before 2: the gated rows read Theme.Fx.Cos.TemplatePrefix.
- 1 before 7: KitArt reads StandInTexture.
- 3 before 8: Init's Net.Get.
- 10 before 11 and 12: WaitForChild("CosmeticFx").
- 4, 6 and 12 before 13.
- 10 and 12 before 14.

Rollback: re-apply orig/<Name>.luau whole, last step first (MetaHarness → … → Theme), and delete the five new scripts. Wear must go back before CosFx is deleted, and CosFx before Theme.

REMOTES:
- KillFx_Play (RemoteEvent, server->client, payload: index: number (the row's place in CosFx.Order("KillFx")), spot: Vector3 (server raycast)) fired by ServerScriptService.Server.Services.CosFxService (FireClient), received by Controllers.CosmeticFx (OnClientEvent; it checks an integer index in range, a finite spot under MaxSpotMagnitude, the match scene, no WinFx playing and fewer than 2 playing). No OnServerEvent anywhere: a client FireServer reaches nothing. Exists only with Theme.KitArt.
- WinFx_Play (RemoteEvent, server->client, payload: index: number (CosFx.Order("WinFx")), character: Model (the winner's)) fired by CosFxService (FireClient), received by Controllers.CosmeticFx. It checks an integer index; a Model in Workspace with a HumanoidRootPart that belongs to a Player; at most 1 playing. Exists only with Theme.KitArt.
- Locker_Equip (existing, code unchanged): with the switch on, the same handler now also takes slots KillFx, Aura and WinFx, through SLOT_SET from Meta.Slots. That means RateLimiter.Guard, IsId, row slot, owned, and fail silently, all unchanged.
- The rate limit for both new remotes is the shared `RateLimiter.Allow(killer or winner, "KillFx_Play" | "WinFx_Play")`, using Meta.Remote.Gaps 0.5 and 5. It rates the server's own sends.
- The gate copy shows handlers 28 and callers 53, both unchanged. The R1 control (a planted OnServerEvent on KillFx_Play) is flagged HIGH.

INTERFACE CONTRACT:
- Attributes:
  - Player `Cos_KillFx`, `Cos_Aura`, `Cos_WinFx` (string, "" for none):
    - set by CosmeticService.mirror (unchanged code, through Meta.Slots);
    - read by CosmeticFx (others' Cos_Aura for the hub aura; your own Cos_KillFx and Cos_WinFx for the match preload), FxProbe and FxHarness.
  - Player `Cos_DropTrail` (existing): read by CosmeticFx for the Void stream.
  - Player `Mode` (server) and `CutsceneHidden` (Config.Anim.Polish.CutsceneAttribute; MetaUI is its one writer): read by CosmeticFx for the scene.
  - Template attributes (KitKey, KitFamily, KitSlot, KitStandIn, KitDigest, FxSource, FxAnchor, FxLive, FxQuiet, FxLow, FxLowQuiet, FxSeconds, FxFlashes; emitter and attachment attributes as world/43f writes them):
    - written only by world/43f;
    - read by CosFx, CosmeticFx, Wear, KitArt, FxProbe and FxHarness.
  - ServerStorage.VoxelTest `FxMarks` (number): set only by FxHarness.
- Config keys (Theme.Fx.Cos):
  - Prefix "CosFx_", TemplatePrefix "Fx_", StandInTexture, SizeScale 1, BudgetTolerance 0.011;
  - Caps { Hub 120, Match 80, LowEndShare 0.5 }, Range 60, RankSeconds 0.25, RootAboveFeet 3.4;
  - Quotas:
    - Hub { Aura 6, Stream 6, ItemFull 2, ItemQuiet 4, KillFx 0, WinFx 0 };
    - Match { Aura 0, Stream 8, ItemFull 0, ItemQuiet 2, KillFx 2, WinFx 1 };
    - Room { Aura 1, Stream 1, ItemFull 1, ItemQuiet 0, KillFx 1, WinFx 1, Sparkle 24 };
  - KillFx { Range 120, GroundRay 8, RayLift 0.5, MaxPlaying 2 }, WinFx { Range 120, MaxPlaying 1, PauseExtra 0.5 };
  - Item { TierOrder, SlotOrder, LowEndRate 0.5, DetachSeconds 5 };
  - Trail { WidthByRarity, LifetimeByRarity, LengthPerWidth 4, WidthScale {1, 0.55}, Transparency };
  - GlowStep, Room { DummyAnchor "Anchor_Dummy", Floor "Origin" }, Preload { Own true, Others false };
  - ClearPad 0.2, Card { BookPixels 512, TrailPixels 128 }, MaxSpotMagnitude 100000, DebugLog 20.
- Config keys (MetaConfig, gated): Meta.Slots + KillFx, Aura, WinFx; the 21 rows; Meta.Cosmetics.ItemFx (8); Meta.Remote.Gaps.KillFx_Play = 0.5; Meta.Remote.Gaps.WinFx_Play = 5; Meta.Wardrobe.Copy.ItemFx = "%s effect: %s".
- Client instance names (all start with Prefix; Strip and the teardown checks rely on that):
  - on a root: `CosFx_Aura`, `CosFx_Stream`, `CosFx_Win_<n>` (attachments and the beam);
  - on a hat's or cape's host part: `CosFx_Item`;
  - straight under workspace.Terrain: `CosFx_Kill_<n>_<attachment>`.
  - One attachment per template attachment, so a root can hold two `CosFx_Aura`.
- Authority:
  - The server owns every KillFx decision: the switch, HideKiller, a present killer player ≠ victim, an owned Equipped.KillFx with a template, the rate, the spot by raycast (void deaths use the last hit within KillCreditWindow) and the recipients (match players within 120 with fewer than 2 playing).
  - It owns every WinFx decision: eligible winners alive with an owned WinFx, the rate, and per recipient at most one, its own first, else the nearest.
  - Clients send nothing new. They play server-made indexes, spots and characters, and their own local previews.

INSTANCES CREATED: (non-script)
- None. This is prep only. At run time the client makes only the Prefix-named attachments, emitters and the beam listed above, and FxProbe's Workspace.FxProbeRigs (Studio, destroyed by every reading). Templates come from world/43f (experience-designer, already written).

ASSETS USED:
- None. No rbxassetid is in the new code. The 37 texture ids live in world/43f and content/assets.json is the Game Master's step. Content-lint C1 and C3 are clean on the gate copy.

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (untouched; SCHEMA_VERSION 3; schema-guard S2 quiet)

FIXES APPLIED:
- N/A

PROOFS (all offline; outputs in scratch calc/)
- Replay (calc/replay.mjs, Node, independent of the Python builder):
  - Every list rebuilds new/ byte for byte: "REPLAY OK".
  - Each old_string is unique at its turn.
  - The two whole alternates (WardrobeStage, WardrobeProbe) replay too.
  - All 17 files have --!strict on line 1, LF only, and the expected last line (calc/replay.txt).
- StyLua --check and Selene with the game's stylua.toml and selene.toml, all 17 files: StyLua exit 0; Selene 0 errors, 0 warnings, 0 parse errors (calc/stylua-check.txt, calc/selene.txt). The read-back chunk is also Selene-clean.
- Scratch mirror-gate (calc/gate_copy.mjs into gate/new, then `foreman.mjs mirror-gate gate/new`): MIRROR GATE PASSED, 152 scripts, totals clean (calc/gate-new.txt).
  - remote-audit 0: handlers 28 and callers 53 (unchanged), so R1 accepts the two S→C remotes with no handler.
  - exploit-lint, content-lint, schema-guard, Selene and StyLua all 0.
  - Control (gate/ctl, a planted `Net.Get("KillFx_Play").OnServerEvent:Connect`): MIRROR GATE FAILED with R1 HIGH at CosFxService.luau:461 (calc/gate-control.txt).
  - A gate run against the real game folder wrote reports/last-gate.json. I restored it with `git checkout` (my own change), and the repo has no modification.
- Digests (calc/digest.mjs → calc/digest.json; calc/readback-hash.luau): the base 147 / 2384208247 matches the prompt, and the table above gives the digest after each step. The Studio read-back chunk is read-only and lists the expected digests in its header.
- LIVE PROOF (calc/live_proof.mjs → calc/live-proof.txt): "LIVE PROOF OK (99 checks)". With the switches off:
  - A. In each file a live VM loads, every `if Theme.KitArt.Enabled` and `if Theme.Wardrobe.Enabled` block and every comment was stripped, then compared with today's file stripped the same way:
    - Net, Main and ClientMain: 0 extra code lines.
    - MetaConfig: only CosmeticRow's two optional type lines.
    - Theme: only the Fx.Cos rows.
    - Wear: only the CosFx require, two constants, two type fields, two Worn().Trail fields and the AttachTrail branch.
    - The branch is unreachable off: CosFx.Template returns nil first unless CosFx.Enabled() = KitAssets.Enabled() = Theme.KitArt.Enabled. CosmeticService calls AttachTrail only when Wear.Enabled().
  - B. Evaluated with the switches off:
    - Meta.Slots = today's 10.
    - Net NAMES = today's 41, with no KillFx_Play and no WinFx_Play.
    - Every new Meta write (the COSMETICS insert, ItemFx, both Gaps and Copy.ItemFx) sits inside the Slice 11 gate.
    - With the switch on (Studio), Slots gains Outfit, KillFx, Aura and WinFx.
  - C. Requirers:
    - CosFx: Wear plus Studio, room and gated modules.
    - CosFxService: only Main (gated, FindFirstChild + pcall) and FxHarness.
    - CosmeticFx: ClientMain (gated), WardrobeStage (room-only), WardrobeProbe and FxProbe (Studio).
    - FxProbe: CosmeticFx (Studio, FindFirstChild). FxHarness: MetaHarness (Studio).
    - CosFx at load: 104 top-level lines, all declarations. No Instance.new, Connect, task, remotes, workspace or GetService. It requires only Config, KitAssets and Theme.
  - D. Code added in the 17 files: 0 OnServerEvent, OnServerInvoke, FireServer, InvokeServer, DataStore, SetAsync, UpdateAsync, MarketplaceService, ProcessReceipt, Prompt*Purchase, _G, loadstring or InvokeClient.
    - StatsService, CosmeticService, RateLimiter and KitAssets are not touched.
    - So schema v3 is unchanged, and normalize and Locker_Equip see today's slots.
  - D2. The FEEL work in WardrobeStage is intact:
    - the review's proposed-B blocks (2, 1a, 1b, 1c) and proposed-D blocks (1, 2) each occur once;
    - the LOAD reads are unchanged and there is still one RenderStepped connection;
    - stepPending, putOn, TryOnPiece, warmPiece and dropWarm are byte-identical.
  - E. Every Theme.Fx.Cos row the code reads exists. Hygiene holds on all 17 files.
- Remaining switch-off readings for the release preflight boot (they cannot run in Studio):
  - no KillFx, Aura or WinFx in Meta.Slots, and none of the 21 ids in Rows;
  - Cosmetics.ItemFx nil and no Gaps rows;
  - no KillFx_Play or WinFx_Play in ReplicatedStorage.Remotes;
  - no Assets.Fx.Cos;
  - CosFxService.Debug().ran false;
  - a hub trail flat (Texture "", width 1.6, Lifetime 0.5, the row's colours).
- world/48: no change needed.
  - E6 judges ServerStorage.KitArt.Fx in Edit.
  - The run-time Assets.Fx.Cos copies are made by KitArt.Init in a running server and are never saved, so E1 and E6's copy reading still hold.

C134 (FxHarness `check C134`; FxMarks counts marks whose control failed and whose real path passed; every control runs first)
1. **Rows** (server, pure).
   - Real: the 21 rows field for field (Id, Slot, Name, Rarity, Set, Crates {}, InIndex false) and the 8 ItemFx rows. Meta.Slots has KillFx, Aura and WinFx. Order(KillFx) and Order(WinFx) are in table order. 34 templates resolve with the right KitSlot, and every Fx* budget equals the Budgets table within 0.011. CosFx.Validate() is 0 and KitArt.Validate(ServerStorage.KitArt) has 0 `Fx.` problems. The client's Order lists (C134Caps) equal the server's.
   - Control: a detached copy of Fx_KillFx_Leaves (Rare) with EmitCount 41, LightEmission 0.8 and FxLive 99 gives at least 3 problems from CosFx.Validate(fixture).
2. **Caps** (server, pure, plus client).
   - Real: SceneSum Hub 108.22/39.18, Room 89.87/46.45, MatchFight 68.24/24.12, MatchWin 60/35, each within its cap. Client live samples stay within the cap:
     - C134Caps: the hub with 8 fixture wearers of the worst rows, again on low-end, and the room previews' composite;
     - C134Kill: the match fight with 8 fixture Void trails and 2 Mythic wearers, and the win.
   - Control: `CosFx._SetQuota("Hub", "Aura", 12)` gives 156.22 > 120 (reset). The client's C134Caps control is the same.
3. **Trail** (client C134Trail plus server).
   - Real: each of the 10 rows on a scratch rig through Wear.AttachTrail. Checked: gap = WidthByRarity ±0.001, Lifetime, TextureLength = 4 × Width, Wrap, the template's Texture, the WidthScale and Transparency keys, white, LightEmission and FaceCamera. Sparks is wider than 1.6 (V8). Only Trail_Void gets the client stream (1 emitter, Rate 6, off on low-end). Server half: your server-built trail's Worn Width, Texture and Color equal the client-built one.
   - Control: `KitAssets._SetEnabled(false)` makes Trail_Sparks the flat 1.6 ribbon with no texture (reset).
4. **KillRange** (server).
   - Real: Recipients(spot, fixtures at 0, 60, 119.9, 120.1 and 300) returns the first three. t134Kill sent exactly 1 KillFx_Play, to you, with index = IndexOf("KillFx", Cos_KillFx), and the spot within 0.5 studs of the bot's floor.
   - Control: `_Break("RangeAll")` includes 120.1 and 300.
5. **KillRate** (server).
   - Real: one fixture killer's _TestDeath at real times 0, +0.2 and +0.6 s gives ok, gap, ok (skipped.gap +1). A second fixture killer at +0.1 is ok, so killers are independent.
   - Control: `_Break("NoKillGap")` makes 3 sends.
6. **KillWho** (server, dry fixtures).
   - Real: bot victim ok; bot killer notplayer; self-kill self; HideKiller hidekiller; void with a hit 1 s old ok at KillSpot(hit) (within 0.5); void with no hit nospot.
   - Control: `_Break("SkipBotVictims")` gives the bot victim none.
7. **KillClient** (client C134Kill).
   - Real: in the match scene, 4 `_Receive("KillFx")` within 0.1 s play 2 and drop 2 (two sets). Every copy sits straight under Terrain at spot + its template offset; this is the world-position proof for step-2 issue #2. Everything is gone by FxSeconds + ClearPad. Low-end bursts emit FxLow (= Σ LowCount). Malformed payloads (index 0, 7, 1.5, a NaN spot, a string) are dropped with 0 plays. A KillFx in the hub is dropped (C134Caps).
   - Control: `_Break("NoKillCap")` lets 4 play.
8. **Aura** (client C134Aura, run three times, plus C134Room).
   - Real: the hub part: your CosFx_Aura has the row's 2 emitters, LockedToPart, the template's rates and LowRate on low-end. With 8 fixture wearers, you plus the 5 nearest are on (6), and 40, 55 and 61 are off. In the match, no aura emitter is enabled on any character within 1 s. Back in the hub, yours is on again within 2 s. While the room is open no town entry is on (C134Room townOn 0).
   - Control: `_Break("AuraInMatch")` keeps yours on in the match.
9. **WinFx** (server plus client).
   - Real: t134Win sent exactly 1 WinFx_Play to you, on your own character, with your row's index. A dry _TestEnd with two fixture winners and a fixture loser sends A<A and C<B: at most one each, its own first, every host a winner. Client C134Win: the real send arrived and played on your character. C134Kill: a WinFx pauses items and streams (cleared), drops a later KillFx and a second WinFx, and items return at FxSeconds + 0.5.
   - Controls: `CosFxService._Break("WinFxToAll")` shows the loser's character, and the client's `_Break("NoWinPause")` leaves items playing.
10. **Items** (client C134Items, hub and match, plus C134Kill and C134Room).
    - Real: in the hub, with the fixture rigs as the Checks table places them and you in Prism Halo: you and @5 Full; @20, @30 (hat), @35 (Mythic cape) and @40 Quiet; @45 (hat), @50 and @70 Off. Rates are RateFull or RateQuiet (× 0.5 on low-end), with Enabled = Rate > 0. Debug().clears stays 0 (a tier change never clears). Orbit moves stay within the full plus quiet quotas a frame. In the match, you and the nearest are Quiet and the rest Off. During the WinFx all are Off (C134Kill), and with the room open all are Off (C134Room).
    - Control: `_Break("ItemFullEveryone")` makes the 40-stud rig Full.
11. **Room** (client WardrobeProbe C134Room).
    - Real: every KillFx card gives one CosFx_Kill_ set at the floor point under Anchor_Dummy, from Fx_<id>, and a re-tap replays with a new token. Every Aura card puts CosFx_Aura on the clone and every WinFx card puts CosFx_Win_ on it. Trail_Void on the lap shows the textured ribbon and its stream. Head_PrismHalo's effect is Full. While open: the town is paused at every sample; live particles plus the try-on sparkles stay ≤ cap; town entries are all Off; 0 Locker_Equip are sent. On close: 0 CosFx_ under the camera and 0 on Terrain, no clone, Debug().room = 0, and the town resumes within 0.5 s.
    - Control: `WardrobeStage._SetBreak("KeepFx", true)` leaves the previews after close (reset, then ClearPreview).
12. **SwitchOff** (server plus client C134Off).
    - Real: with `KitAssets._SetEnabled(false)`, a fixture Death and a fixture MatchEnded decide "off" with 0 sends, CosFx.Template is nil, and a server Wear.AttachTrail is flat. On the client, within 1 s there are 0 town entries and no new CosFx_ instance, even after a KillFx receive, a SyncPreview and a fixture wearer. Wear.AttachTrail is flat and Template is nil.
    - Control: the same readings with the override nil show sends > 0, templates and entries, so the "off" expectation fails as expected.

RE-CHECK PLAN (Studio steps in this order; the Game Master drives; Edit unless noted; no game in front, display awake)
0. Run `get_studio_state` and expect Edit with DevPlayLock nil. Run the foreground check (feel-fix2/fg.ps1) and confirm RenderStepped > 0. Run calc/readback-hash.luau and expect scripts=147, digest 2384208247, and each target at its `before` (or absent).
1. Run world/43f (one call). Expect `filed 34 (DropTrail 10, KillFx 6, Aura 5, WinFx 5, ItemFx 8), stand-ins 0, ... replaced 0 ...`.
2. Run world/48. Expect E6 pass (34 templates, 0 stand-ins, the E6 controls true) and E1-E5 as on the last run. From here until step 3's KitArt edit lands, C130 Templates would fail; do not run it in between.
3. Apply steps 1-17 with multi_edit, using edits/<Name>.json (or the .whole.json for WardrobeStage and WardrobeProbe). After each step run readback-hash and compare with digestAfterStep. Run get_console_output after the batch (a ModuleScript syntax error shows in Edit). Then run the mirror and the mirror-gate, and expect PASS with 152 scripts and digest 2460806863.
4. Start play. Expect Assets.Fx.Cos with 34 children, Remotes.KillFx_Play and .WinFx_Play, ProfileLoaded true, and no [CosmeticFx], [CosFxService] or [KitArt] warning.
5. Server `t134Begin`. Expect ok and granted 34.
6. Room steps 4-8 of the spec's walkthrough: the KillFx_Star, Aura_Void and WinFx_Starfall cards and MainButton equips, and Trail_Starlight on the lap. Then Client WardrobeProbe `C134Room`, sent as clientEvidence.
7. In the hub, Client FxProbe `C134Caps`, `C134Trail`, `C134Aura` (its hub part) and `C134Items` (its hub part), each sent as clientEvidence.
8. Server `t134Match`. Then Client `C134Aura` (its match part) and `C134Items` (its match part), each sent as evidence.
9. Server `t134Kill` (expect sent 1). Then Client `C134Kill`, sent as evidence. It also carries the client's WinFx rules and the match's live samples.
10. Server `t134Win`. Within 3 s, Client `C134Win`, sent as evidence.
11. Back in the hub (after EndScreenTime 6 s), Client `C134Aura` (its back part), then `C134Off`, each sent as evidence.
12. Server `check { id = "C134" }`. Expect pass, FxMarks = 12 and `controls=12/12 failed as expected`.
13. Server `t134End`. Expect ok and restored true.
14. Reruns by their own walkthroughs:
    - C130 (8/8, both switch states);
    - C133 (13/13; TryOn now tries the KillFx, Aura and WinFx chips, and Frames now solves their shots: see ISSUE #1);
    - C152 (10/10), C153 (7/7), C50 and C51.
    - Then roblox-playtester Test 7 scene 1 (the room with every Effects card and every Mythic and Legendary item tried, ≤ 150 MB) and scene 2 (an 8-player Bed Wars match, ≤ 150 MB; re-measure the baseline first, R1), with `CosmeticFx.Debug().live` ≤ cap in both.
15. Stop play. In Edit: DevPlayLock nil; no CosFx_* in Workspace, the camera or Terrain; no Workspace.FxProbeRigs; no harness match. Remove AgentHelpers before any stage.

F CAPTURES FOR AIDEN (spec step 5; after the session)
1. Size scale: a KillFx burst beside a 2-stud part. Set Theme.Fx.Cos.SizeScale if it is off.
2. Thunderclap's bolt is a tall card that flashes once (the Aspect 0.3 lever: step-2 issue #4).
3. FlipbookStartRandom loops are out of step, and OneShot books end with the particle.
4. LightEmission 0.5-1 over the grass and the warm floor: the solid body reads (the Glow Forge contrast).
5. Trails: FaceCamera, widths 1.6-2.2, WidthScale and Transparency, square Wrap texels; Sparks readable at 30 studs on a phone (V8).
6. ZOffset: the Starfall Crown sits behind the head (-1.2); the Mythic bodies (-0.8, -1.0, -0.6, -0.5) sit behind head and body.
7. C134 live: the hub ≤ 120 with 6 auras and 6 effect wearers; an 8-player match ≤ 80; low-end half; KillFx only within 120; no aura in a match; the item LOD.
8. Test 7 ≤ 150 MB with the room open and in an 8-player match.

Plus mythic-fx-spec.md section 9 items 1-11 and section 11.6 items 1-5. Plus step-2 issue #1, the emission volumes against the board: Fireflies, Frost, Win Confetti and Starfall.

VERIFICATION:
- [x] Every prepared script replays byte for byte from orig/ (calc/replay.txt); line counts and djb2 match summary.json; --!strict on line 1; LF only
- [ ] Every script read back in Studio after writing
  Not applied this run (prep only); calc/readback-hash.luau gives the expected digest after each step
- [x] Remote cross-reference: both new remotes are S→C. No new server handler and no new client fire (remote-audit handlers 28 and callers 53, unchanged); R1 PASS, and its planted control fails
- [x] Purchase-finished handlers are UI-only (R2): none touched; ProcessReceipt assignments in place: 1 (unchanged, ReceiptService)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No new handler. Both sends go through RateLimiter.Allow. Locker_Equip is unchanged. The client checks every payload's type and range and fails silently
- [x] Every DataStore write has a literal pcall( (E4): no DataStore code added; SCHEMA_VERSION = 3 (StatsService untouched)
- [x] No magic numbers outside Theme/Config/MetaConfig rows (probe and harness test constants are named, with "test code" comments); no loadstring (E3); no permission flag false (E2)
- [ ] Instances proved with search_game_tree / inspect_instance
  Prep only; the re-check plan's steps 1-4 prove them
- [ ] get_console_output clean
  Studio was not used; the re-check plan's step 3 reads it after the apply
- [x] StyLua --check and Selene clean with the game's configs (17 files); scratch mirror-gate PASS (152 scripts, totals clean)
- [x] LIVE PROOF OK (99 checks): with the switches off, every changed path behaves exactly as today (no new remote; Meta.Slots unchanged; normalize, mirror and Locker_Equip see today's slots; schema v3 unchanged)
- [ ] Luau strict-mode type analysis
  No luau-analyze is available offline. Selene and StyLua parse every file, but Script Analysis must be read in Studio after the apply (ISSUE #9)

ISSUES:
#1 [MEDIUM]: C133 Frames and TryOn now cover the three new chips
Location: ServerStorage.VoxelTest.WardrobeHarness (the Frames sweep over ChipShown slots); WardrobeProbe c133TryOn
Expected: C133 13/13 as before.   Actual: once the 21 rows exist, KillFx (shot Fx), Aura (shot Wide) and WinFx (shot Full) are shown chips. The Frames sweep solves them on every phone and desktop fixture. The Wide shot has never been exercised, because no chip used it before, and it has no PhoneBox.
Impact: C133 Frames could report corners out, or the camera outside the cage, for Aura on a phone fixture. That would be a check failure, not a player-facing one.
Fix: Game Master — read C133 Frames in the re-check. If Aura fails, architect / experience-designer add a `Theme.Wardrobe.Shots.Wide.PhoneBox` row (a Theme row, no code). C133TryOn's new chips are handled by the shows() extension in #2.

#2 [LOW]: Spec gap — WardrobeProbe.shows() had no branch for the effect slots
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe, shows()
Expected: C133TryOn passes with the new chips.   Actual: before this change, shows() returned false for KillFx, Aura and WinFx rows, so C133TryOn would fail.
Impact: C133 would regress.
Fix: done (luau-scripter). KillFx, Aura and WinFx count as shown when CosmeticFx's room preview of that row plays. Architect: note it in the spec's WardrobeProbe line.

#3 [LOW]: KillFx holder and instance names differ from the spec's wording
Location: Controllers.CosmeticFx (playKillAt, playWinOn, attach)
Expected: spec "an Attachment CosFx_Kill_<n> under workspace.Terrain, with the template's emitter Attachments cloned under it".   Actual: per step-2 issue #2, each template Attachment is cloned straight under Terrain as `CosFx_Kill_<n>_<name>` at CFrame.new(spot) * its CFrame. Auras, streams and items use one `CosFx_Aura` / `CosFx_Stream` / `CosFx_Item` attachment per template attachment, so a root can hold two `CosFx_Aura`.
Impact: none for players. The walkthrough's `CosFx_Kill_*` and `CosFx_Aura` readings hold. C134 KillClient proves the world positions.
Fix: architect — amend the One-shots line.

#4 [LOW]: The walkthrough's client readings are re-sequenced
Location: spec PLAY-TEST WALKTHROUGH steps 9-13
Expected: C134Trail, C134Aura, C134Items and C134Caps in the town (step 9); C134Kill after t134Kill; C134Win after t134Win; C134Off back in the hub.   Actual:
- C134Aura and C134Items are scene-aware and keep their parts across calls: hub, then match, then (Aura only) back in the hub.
- C134Kill also carries the client's WinFx rules (with the NoWinPause control) and the match's live samples, because t134Win's 6 s EndScreenTime is too short for them.
- C134Win checks only the real send's arrival.
Impact: none. The re-check plan above gives the order.
Fix: architect — adopt the re-check plan's steps 6-11 in the walkthrough.

#5 [LOW]: Theme rows beyond the spec's Config table
Location: Theme.Fx.Cos
Expected: no magic numbers.   Actual: added rows for values the spec states in prose or in the generator:
- BudgetTolerance 0.011, the generator's rounding tolerance; "within 0.01" would fail on one rounding step, for example FlameHalo's FxLow 6.44 against 6.435;
- KillFx.RayLift 0.5, the raycast's "+ (0, 0.5, 0)";
- ClearPad 0.2, "FxSeconds + 0.2";
- MaxSpotMagnitude 100000, "< 1e5";
- DebugLog 20, "the last 20 sends";
- Card { BookPixels 512, TrailPixels 128 }, frame 0 and the trail's left square.
Impact: none.
Fix: architect — add them to the Config table.

#6 [LOW]: Small choices inside the spec's latitude
Location: WardrobeStage.playFx, CosFx.Pick, extra Studio API
Expected / Actual:
- The win dance plays `Theme.Wardrobe.Clips.Win` ("Win_Dance1", the same clip as PACK.Dances[1], and a row nothing read before).
- CosFx.Pick returns the wear id whose effect plays; the template and the host piece both follow from it.
- The KillFx flex skips under reduced motion. KillMessage's existing flex is unchanged.
- Extra Studio-only API: CosFx.Expected, CosFxService._ClearFixture, CosmeticFx._ScanNow and _ResetPlays, FxProbe C134Reset.
- Extra Debug fields: emitted, clears, lastWin, host, attached.
Impact: none.
Fix: none needed. Reviewer to confirm.

#7 [LOW]: "A fixture second winner" cannot be a real Player
Location: FxHarness winMark
Expected: t134Win with the player, a bot loser and a fixture second winner.   Actual: the real t134Win ends the match with you as the winner and checks the real send. The two-winner rule (at most one each, its own first, every host a winner) runs as a dry `_TestEnd` with fixture winners and a fixture loser.
Impact: none. Passing a fixture into match:End would reach RewardService and titles.
Fix: architect — note it in Checks row 9.

#8 [MEDIUM until measured]: Carried risks
Location: spec R1 (8-player match texture bound 160.7 MB against 150) and R6 (first-play pop-in of another player's KillFx)
Expected / Actual: unchanged by code. Preload.Others stays false and your own KillFx and WinFx are preloaded at match start.
Impact: memory in an 8-player match.
Fix: Game Master — Test 7 scene 2, then the levers in R1.

#9 [LOW]: No offline Luau type check
Location: all 17 files
Expected: strict-clean Script Analysis.   Actual: no luau-analyze is available here. Selene (std roblox) and StyLua parse every file clean, the code is written to strict rules, and casts are explicit where the engine types are optional.
Impact: a strict warning could show in Studio's Script Analysis. Runtime is unaffected; strict warnings never stop a script.
Fix: Game Master or luau-reviewer — read Script Analysis on the 17 scripts after the apply. luau-scripter fixes anything found.

WAITING ON AIDEN:
- None new: the code raises no ask beyond the ones already filed.
- Still open and unchanged (filed as asks 61-64 and 53):
  - studio_ui: the Slice 11 session (about 90 minutes, no game open, display awake), Claude driving;
  - studio_ui: the save after review (the MCP cannot save);
  - studio_ui: the F review page, with its three Mythic calls and the crowd limits;
  - live_publish: ask 53, widened to the three new Equipped fields;
  - pricing: Slice 12's pool table (F0 questions 4 and 5).

TOTAL: 17 scripts (5 new, 12 modified), 25771 lines after the apply (+4796 new-file lines, +949 lines in modified files); 147 → 152 scripts
READY FOR REVIEW
