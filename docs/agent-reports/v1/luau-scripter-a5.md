<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; hashes and measurements verbatim. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits A5 item A, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit; DevPlayLock nil; no play session
Architecture: reports/v1/roblox-architect-class-kits-a5.md, ITEM A
Mode: E (fix)

RESULT: built in Edit. While a Kit would add a class the player lacks, its offer sheet's OfferLine reads "Same stats as earning the <Class>". The six Kit Descs no longer carry the old sentence. ui/99 passes with the new fit check and its control flagged; the scratch mirror-gate passes.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig: 113701/1244387289 → 113297/3940595823, 3359 → 3359 lines [7 anchored lines]
  - `Meta.ClassKits.Copy.HonestUnlock` = "Same stats as earning the %s" (key unchanged).
  - Builder, Miner, Scout, Knight, Forager and Medic Descs lose their second sentence (Knight: "Squire's Gambeson and the Squire title."). Brawler and Tank unchanged.
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI: 92452/2271069515 → 93104/1170984840, 2787 → 2804 lines [3 regions]
  - New `kitOfferLine(pack, v)` after `kitClassLine`: `string.format(KIT_COPY.HonestUnlock, className(classId))` when the pack is a Kit and its OwnsClasses[1] is a class the player does not own; otherwise `kitClassLine(pack, v)`.
  - `refreshOffer` fills the OfferLine with `if isKit then kitOfferLine(pack, v) else pack.Desc or ""`.
  - kitClassLine's comment corrected. `kv.ClassLine` and all its readers unchanged.
- Repo file ui/99-mobile-check.luau (not a Studio script): 68364/782878661 → 74623/1553477329, 1461 → 1569 lines.
  - The header describes the check. room() gets an OfferLine block before `local pass`.
  - controlFailed also needs `offerLineControl.flagged`; the verdict adds `control.offerLineFailed` and an `offerLine` table (WardrobeHarness reads only pass and controlFailed); two new summary lines.
- Unchanged: KitProbe 25736/4254766813, Theme 74025/1713140608, Rewards 50417/3295405079, KitHarness 55856/1972860636, StatsService 40407/1721791440, ui/32, ui/33 and every server script (142 of 144 scripts unchanged by the manifest diff).

REMOTES: none. INTERFACE: `Copy.HonestUnlock`, whose only reader is MetaUI:1185 (`kitOfferLine`); display copy only.
INSTANCES: none remain (ui/99's VW_MobileCheckKit and VW_MobileCheck destroyed by each run; the one-off VW_MobileCheck_A5Probe destroyed; the logic proof's nil-parented copy destroyed).

VERIFIED:
- Apply: `MetaConfig 113297 bytes djb2 3940595823 lines 3360 | first --!strict | last return Meta | compiles true nil`; `MetaUI 93104 bytes djb2 1170984840 lines 2805 | first --!strict | last return MetaUI | compiles true nil` (split counts include the trailing newline).
- script_grep: "HonestUnlock" → MetaConfig:1061 and MetaUI:1185; "kitOfferLine" → the definition :1178 and the one call :1491.
- LOGIC PROOF (MetaUI's own className/kitClassLine/kitOfferLine source against a fresh MetaConfig copy):
  - Builder, Miner, Scout, Knight, Forager, Medic: not owned → offer "Same stats as earning the <Class>" (card "Includes the <Class> class"); owned → both "You own the <Class>". Desc is the outfit-and-title sentence only.
  - Tank: "Needs the Tank class first"; owned "You own the Tank"; Desc unchanged.
  - Brawler: "" both ways; Desc unchanged.

UI/99 (three non-yielding chunks):
- A: everything but room() and kits(). B: setup plus kits(). C: setup plus room(). The old two-way chunk A would be 49 KB, near the size that broke transport in K2. Splitter: scratchpad\workk2e\split99c.mjs. A and B are byte-identical before and after; B equals K2's chunk B.
- Before (room, C.pre): `room: PASS; control (200 px sheet) cover 63.1% free 39.8% flagged; chip control (Chips rows undone) flagged`, matching K2 fix2.
- After A: the same lines as K2 (ShopPanel 15 / 24 and ItemShop 44 are the known R2-UI99-SHOP).
- After B: `kits: PASS; control (GemButton on Title) flagged; Perk control (PerkWithKit 0.26x0.42) flagged; smallest text floor 14 px`.
- After C: `room: PASS; control (200 px sheet) cover 63.1% free 39.8% flagged; chip control (Chips rows undone) flagged; OfferLine control (retired sentence at the Side minimum) flagged`. The existing lines are byte-identical.

  | Run | Sheet | OfferLine box | Honest lines fit | Widest line TextBounds |
  |---|---|---|---|---|
  | Phone772 | 772 px | 648x20 | 6/6 | 205 px |
  | Phone844 | 844 px | 720x20 | 6/6 | 205 px |
  | Desk (1920x1022; the Side sheet at its 560 MaxSize) | 560 px | 436x20 | 6/6 | 205 px |
  | SideMin | 380 px | 256x20 | 6/6 | 205 px |

  - All at TextSize 14; the widest line is "Same stats as earning the Forager" (TextService 205).
  - Control at the Side minimum: `'Unlocks the Forager if you don't have it, same stats as earning it.' TextFits false, TextBounds 249 of 256 px (TextService 386) -> does not fit, flagged`.
  - Every MetaConfig line is checked at all four widths. Pass needs TextFits, TextBounds.X ≤ box, and TextSize ≥ Theme.Text.MinSize (14) in a box ≥ 14 px.
  - The Side minimum is forced with Side mode on a 1000x700 content; the check confirms the 380 MinSize and the 256 px line.
  - Measured through the label (TextService only as a cross-check). On this TextTruncate AtEnd label an overlong text reports TextFits false with TextBounds clipped to 249, so TextFits is the signal.
- Saved verdict (VoxelTest WardrobeUi99): `pass true controlFailed true control.offerLineFailed true offerLine.lines 6 sideMin 380 textMin 14`.

SCRATCH MIRROR AND GATE (workk2e): dump K2e1794508706 (144 scripts, 0 bad); write-mirror exit 0; MetaConfig and MetaUI byte-equal to the post files; against workk2d, 142 unchanged and 2 changed. mirror-gate PASSED, 0 findings (remote-audit handlers 28, callers 53, testRootSkipped 1). StyLua and Selene clean. Console: no script error. The StudioHangMonitor reported "Hang In Progress" from 18:38:20 to 18:38:50Z while the 6,744-line dump ran (no yields, as required); Studio returned to Edit.

ISSUES:
#1 [LOW]: the brief's `script_grep "have it"` = 0 is unreachable: LobbyService:196 ("as the slice 5 and live hubs have it") and TrainingHarness:4393 ("should have its string") are unrelated. The retired sentence is gone from every Studio script. Use `script_grep "don't have it"` (0).
#2 [LOW]: ui/99 now needs three transport chunks (A 25 KB, B 18 KB, C 31 KB); use workk2e\split99c.mjs or copy it into the repo's tools.
#3 [LOW]: the full mirror dump holds Studio's main thread about 30 s (the hang monitor fires; no crash). A later pass could dump only changed scripts.
WAITING ON AIDEN: none new (the edits sit unsaved in Team Create; ask 45 stays open).
TOTAL: 2 scripts (+17 lines in MetaUI), 1 repo check file (+108 lines)
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-12, Edit):
- script_read MetaUI 1155-1192 shows kitOfferLine exactly as the A5 change list.
- script_grep "don't have it": 0. A Source count finds HonestUnlock once in MetaUI and once in MetaConfig; the Knight Desc reads "Squire's Gambeson and the Squire title."; the copy reads "Same stats as earning the %s".
- Live MetaConfig 113297/3940595823 and MetaUI 93104/1170984840; StatsService 1721791440.
- Fresh no-yield dump GMa51794508850 → write-mirror exit 0; only MetaConfig, MetaUI and the manifest changed; the repo ui/99 is 74623/1553477329.
- mirror-gate PASSED (reports/v1/gate-a5.json).
- Sent to luau-reviewer round 6.
