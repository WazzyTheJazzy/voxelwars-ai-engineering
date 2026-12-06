# luau-scripter: Slice 11 step 3 prep

2026-11-16T00:28:01.722Z · session 4ea8ef1c · 5343 characters

---

Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, build step 3: the effects code (PREP ONLY: prepared and proved offline against the mirror, NOT applied to Studio)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (VoxelWars). Read-only use only, and only if you need a fact the mirror cannot give; no play session, no writes. Studio equals the mirror (147 scripts, readback digest 2384208247).
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-step3-prep.md (write it there and return the same text, ending READY FOR REVIEW)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md, the accepted Slice 11 spec. Read all of it: Decisions, Feature Design (the gating table), Script Modifications, Data Flow, the remotes table, Config, Player Data, Checks (C134), Build Order step 3 and the PLAY-TEST WALKTHROUGH.
Also read:
- reports/v1/experience-designer-s11-step2.md: the template contract AS BUILT, which wins over the spec where they differ; its HANDOFF and ISSUES #1-#7 are binding inputs.
  - #2: nested Attachments get no world position, so clone each KillFx template Attachment directly under Terrain at CFrame.new(spot) * template.CFrame. Prove it in C134.
  - #3: Win_Beam fades as one uniform Transparency driven from the Fade and FadeSeconds attributes.
  - #7: apply the Animated rule by row rarity and item Tier.
  - KitArt.fxFaults must allow Flash, Shape, ShapeSize, Aspect, Stream, Fade and FadeSeconds.
- world/43f_file_fx.luau and world/48_kit_verify.luau (E6): what will be in ServerStorage.KitArt.Fx.
- art/kit/fx/uploaded-fx.json and fx-checks.json capsMix.
- The FEEL work just finished in WardrobeStage, Wardrobe and WardrobeRules. The mirror is current. Keep its veiled try-on wait (Theme.Wardrobe.WearFeel.Load) and the review blocks intact; Slice 11's room previews must coexist with them.
Base: T-Interactive/games/voxelwars/src-mirror/ at commit 8f33b4ae (147 scripts, equal to Studio).

Task: prepare the whole of build step 3 in the spec's order:
Theme → MetaConfig → Net → CosFx (new) → Wear → WardrobeRules → KitArt → CosFxService (new) → Main → CosmeticFx (new) → ClientMain → WardrobeStage → Wardrobe → WardrobeProbe, FxProbe (new) → FxHarness (new) and MetaHarness.

It must:
- implement exactly the spec's decisions (slot-prefixed rows, the KillFx_Play and WinFx_Play S->C remotes with send-side validation and Meta.Remote.Gaps, the fixed per-scene quotas, Aura hub-only, item effects with the shared ranking, room previews, card art from CosFx.CardImage, low-end, the Studio overrides);
- gate every new path on the existing switches exactly as the spec's Gating table says, with no new switch line.

Read BotHarness's harness-match helper first, as the spec asks.

Scratch: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-step3\. Use the same layout and proofs as scratchpad\feel-fix2\:
- orig/, new/, edits/ (multi_edit lists, every old_string unique; whole-Source alternates for big rewrites and new files);
- summary.json: applyOrder with before/after bytes, djb2 (h = 5381; h = (h*33+byte) % 2^32) and lines, the readback digest after each step, and the hard edges (which step must precede which);
- a replay that rebuilds new/ byte for byte;
- StyLua --check and Selene clean with the repo configs;
- the scratch mirror-gate PASS on a gate copy (expect remote-audit R1 to accept S->C remotes with no handler, as the spec says);
- a LIVE PROOF showing that with the switches off (Theme.KitArt / Wardrobe off, as on a live server) every changed path behaves exactly as today:
  - no new remote in ReplicatedStorage.Remotes;
  - Meta.Slots unchanged;
  - normalize, mirror and Locker_Equip see today's slots;
  - schema v3 unchanged (StatsService untouched).
- Every prefix of the apply order must be publish-safe. Say so per step, or name the steps that must go together.

Also:
- Write C134 (FxProbe / FxHarness) as numbered marks, each with a control that must fail first, exactly as the spec's Checks section lists. Include the KillFx world-position proof (#2) and the switch-off proof.
- Write the re-check plan: the order of Studio steps (world/43f, then 48, then the apply, then C134 12/12 and the regressions C130, C133, C152, C153 and Test 7 scenes 1 and 2), and the F capture list for Aiden (spec step 5).
- Name every Aiden ask the code raises. The spec's WAITING ON AIDEN entries are already filed as asks 61-64 and ask 53. Do not decide them.

Constraints:
- --!strict.
- Remotes are named Domain_Action and go through the shared RateLimiter.
- No magic numbers outside Theme / Config / MetaConfig rows.
- No deprecated API.
- Server-authoritative.
- Kid safety as the spec states.
- No purchase, DataStore or schema change.
- Do not touch frozen art, uploaded-fx.json, world/43f or world/48 (if 48 needs a change, say exactly what and why).
- No commits.

Return the SCRIPTER REPORT with:
- SCRIPTS CREATED and MODIFIED (prepared, not applied), with read-backs;
- REMOTES;
- INTERFACE CONTRACT;
- the apply table;
- the proofs;
- ISSUES;
- WAITING ON AIDEN;
- end with READY FOR REVIEW.
If the job is too big for one run, prepare it in two halves at a clean, publish-safe boundary (for example server and shared first, then client). Report which half is done and what remains.
