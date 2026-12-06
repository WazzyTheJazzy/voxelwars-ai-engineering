# experience-designer: Slice 11 step 1 freeze

2026-11-15T19:22:43.142Z · session 07ec0b0e · 3573 characters

---

Mode: build (OFFLINE ONLY for this run: Slice 11 build step 1; no Studio calls at all)
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, build step 1 (F0 tier freeze)
Studio: not used in this run (Studio is busy with another agent's work; do not call any mcp__Roblox_Studio__ tool)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s11-step1.md (write it there and return the same text)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md (the accepted Slice 11 spec). Read it all, especially "Decisions" 1-2 and 10, "Budgets" and "Build Order" step 1 (1a, 1b, 1c), which is your task word for word.

Task: build step 1 of the spec:
- **1a. Mix check.**
  - Add `--mix` to `T-Interactive/games/voxelwars/tools/kit/make_fx_tex.py`. It evaluates Aiden's picked mix: look B soft textures; KillFx rows with directions "B"; Aura rows with directions "A"; trails ribbon only, except Trail_Void's "A" star stream; WinFx "AB".
  - The caps are the spec's fixed per-scene quotas (decision 10), with the Mythic and Legendary tiers counted as the spec says.
  - Rerun into an `--out` scratch folder (never into a frozen tier's folder) and compare every number to the spec's Budgets and step 1a list:
    - F0 check_caps: hub 108 / 43.06; match 66 / 25 (fight 60 / 20);
    - mythic and tiers: hub 108.22 / 39.18, room 65.87 / 34.45, fight 68.24 / 24.12, win 66 / 25;
    - rules PASS; seam PASS.
  - Any number that differs: stop, report the difference and why, and do not freeze. Wrong arithmetic in the spec is a finding for the Game Master, not something to paper over.
  - If everything matches, write fx-checks.json "capsMix".
- **1b. frozen.json.**
  - Add tier "f0" to `art/kit/fx/frozen.json`:
    - approved 2026-11-15;
    - words: the state.json decision line that begins "2026-11-15 Aiden, F0 picks";
    - board https://claude.ai/artifact/XtnhBNVwyDAETsFdW19q6M;
    - decided: Look B, KillFx B, Aura A, Trails A, width rising with rarity, KillFx on bot kills;
    - open: F0 questions 4 and 5.
  - Pin by sha1 exactly the files the spec lists: the 23 soft files used (sha1 = fx-manifest.json fileSha1), fx-manifest.json, fx-checks.json, fx-contact.png, reports/v1/wardrobe-art/f0-board/index.html and its img/.
  - make_fx_tex.py must refuse to write the pinned root files (exit 3), as it already does for the frozen mythic and legendary tiers, and `-- --frozen all` must cover f0. Run `--frozen all` and show it passes.
- **1c. Legendary hosts-r2.**
  - Write `art/kit/fx/legendary/hosts-r2/hosts-manifest.json` with the `attachments` (and meshBoxes, if the Mythic one has them) block for the 4 Legendary hosts.
  - Derive it from the committed Slice 10 wear manifests by the same attachmentFrames rule that produced `art/kit/fx/mythic/hosts-r2/hosts-manifest.json`, with `sameAsFrozenHost` all true.
  - Do not touch the frozen legendary/hosts/ files.

Rules:
- Do not modify any frozen tier's files (mythic, legendary): `--frozen all` must still pass for them.
- Python on Windows writes CRLF unless told otherwise: open every text file with newline="\n". The repo is LF.
- `.ps1` files, if you write any, are UTF-8 with BOM.
- Do not commit. The Game Master verifies and commits.
- Do not upload anything (uploads wait for Aiden's OK, ask 61).
- No Studio, no publish, no Chrome.

Return the EXPERIENCE REPORT in your standard format. Include:
- every number checked, spec vs rerun;
- the sha1 list pinned;
- the files written;
- the exact commands run;
- PRINCIPLES CHECK, HANDOFF, and READY FOR REVIEW.
