# luau-reviewer: Review FEEL fix round 2

2026-11-15T19:57:37.239Z · session 8ff8459d · 4906 characters

---

Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2 review (PREPARED, NOT APPLIED)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (VoxelWars). Read-only use only. Studio currently equals the mirror (147 scripts, readback digest 470214779; verified by the Game Master at about 19:55 UTC). The prepared change is NOT in Studio.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-feel-fix2.md. Return the complete report as your final message; the Game Master files it verbatim, so do not worry if you cannot write the file.
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (the FEEL spec and C153), with:
- the fix round 1 history: luau-scripter-feel-fix1-prep.md, luau-reviewer-feel-fix1.md, luau-reviewer-feel-fix1-r2.md;
- the re-check that found the problem: roblox-playtester-feel-fix1-recheck.md, and the stills in wardrobe-art/feel-fix1/;
- the prep under review: luau-scripter-feel-fix2-prep.md.
All of these are in T-Interactive/games/voxelwars/reports/v1/.
Scope: the prepared change in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\feel-fix2\:
- `orig/` (equals src-mirror: the Game Master checked all 3 with cmp);
- `new/`: Theme 80636 / 2645669465 / 2171, WardrobeRules 33499 / 235335135 / 950, WardrobeStage 65360 / 2655188090 / 2019 (bytes / djb2 / lines; the Game Master checked them);
- `edits/` (the multi_edit lists, plus the WardrobeStage whole-Source alternate);
- `summary.json`, `calc/`, `lint/`, `gate/`, and `exp/` (the experiment chunks and results).
Review new/ against orig/, in the context of the rest of the mirror (T-Interactive/games/voxelwars/src-mirror/).
Foreman findings: per the prep, the scratch mirror-gate on gate/new is clean (totals clean, 147 files), StyLua clean, Selene 0/0/0, LIVE PROOF OK with 44 checks. Spot-check any of these you doubt.

What changed this round (the prep's own summary):
1. **R2-FEEL-SWAP [HIGH].**
   - From the tap, WardrobeStage draws a veiled copy of the tapped piece in place, at VeilTransparency 0.99. Under a held class look, it also draws that class's gear.
   - It swaps only when every content id reads Success, the copy has been drawn MinFrames 3, and SettleFrames 2 drawn frames have passed since the last Loading or None. The cap is MaxSeconds 1.2.
   - It keeps a per-visit cache. The last tap still wins.
2. **R2-FEEL-WAIT [MEDIUM].** PreloadAsync was removed from the gate, because it never answers without drawn frames.
3. **R2-FEEL-BACKTOMINE.** No code change: the existing KitHarness kitBegin / kitGemPath / metaGrant / kitEnd path is used in the re-check.
4. **WardrobeRules** validates the new Theme rows; its header comment is fixed.

What to judge hardest:
- **Correctness of the state machine in WardrobeStage:**
  - supersede, Apply, Leave and re-tap;
  - the gear warm under SetMatchLook;
  - the RenderStepped counter's lifecycle (connected in Enter, disconnected in Leave; no leak across visits, and none if Leave runs mid-wait);
  - the per-visit cache;
  - stepSpent;
  - the interaction with round 1's HeldLook, applyMatchLook, Back to mine and Take off (blocks J and K);
  - every path that could leave a TryOnWarm folder or a veiled part behind, or swap twice.
- **Display asleep:** a RenderStepped-based drawn-frame count means every first tap waits the full 1.2 s cap when the display sleeps (Heartbeat runs, RenderStepped does not). Is that acceptable (Studio-only, test sessions), and do C153, C133 (motionDone bound 1.8 s) and the harnesses still pass in that case?
- **Veil and probes:** can the veiled copy be seen by any probe, gear scan, skin code, Wear.Worn, the camera fit, raycasts or the sparkle bounds? The prep says no.
- **Live safety:** everything gated off live (Theme.Wardrobe / KitArt = IS_STUDIO). Confirm the prep's live proof by reading.
- **Render assumptions:** the prep's two unproven render assumptions (a 0.99 part is drawn and fetched like an opaque one; GetAssetFetchStatus reflects the renderer's requests) are untested. Judge whether the design degrades safely if they are false: no blank worse than today, no stuck wait beyond the cap. Also say whether the proposed 5-minute pre-apply veil check (prep section 6, chunks in exp/) is sound as a gate for applying.
- **Code rules:** --!strict typing, no magic numbers outside Theme, no deprecated API, Heartbeat-only logic.

Return the === REVIEW REPORT === in your standard format:
- FOREMAN FINDINGS (judge each, or "clean");
- every issue with severity, and complete replacement code written against new/ (exact old/new blocks, so the scripter can apply them byte-exact);
- VERIFIED CORRECT;
- VERDICT: PASS or VERDICT: NEEDS FIXES.
If you propose replacement code, also give the resulting file's bytes and djb2 (`h = 5381; h = (h*33 + byte) % 2^32`), so the fix can be accepted by byte comparison.
