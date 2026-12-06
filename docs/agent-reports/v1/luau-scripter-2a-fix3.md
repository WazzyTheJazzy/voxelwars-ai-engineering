<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed to changes and evidence. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, slice 2a, fix round 3 (from reports/v1/luau-scripter-2a-frames.md)
Studio: bdf0a278-d263-42d3-86b0-806352972559, re-listed; ended in Edit
Mode: B targeted fixes

SCRIPTS MODIFIED (surgical, hash-checked all-or-nothing writes, read back):
| Script | Before | After |
|---|---|---|
| Theme | 70830 / 2879674340 / 1971 | 71056 / 1025973360 / 1973 |
| Wardrobe | 54744 / 3579998245 / 1963 | 55787 / 2332456655 / 1994 |
| WardrobeStage | 39955 / 1675295098 / 1365 | 40563 / 1746817149 / 1381 |
| WardrobeProbe | 47685 / 2559637496 / 1470 | 49096 / 2891624987 / 1510 |
The play proof ran on an intermediate WardrobeProbe (48495 / 378510982 / 1493); the final adds the WorldLightOn/Off readings only.
Untouched: WardrobeHarness 46375/34391982, WardrobeRules 24139/1877051182, Wear 12272/2254300709, MetaUI 69386/3183157612, RigPreview 9773/2695443977, AnimationPlayer 52256/4167222909, CosmeticService 16943/2494150656, StatsService 40407/1721791440, MetaHarness 134744/1393927827.

FIXES APPLIED:
- #1 Light: Theme.Wardrobe.Lights Key/Rim/Candle 0.6/0.5/0.5 → 0 (the contract's fallback), two-line comment; CandleRange/KeyName/RimName unchanged. setLights writes Brightness = row and Enabled = on, the candle wobble multiplies the row; no check or Validate rule needs > 0 (grepped WardrobeRules, Wear, WardrobeHarness, WardrobeProbe, world/47v, ui/99); Rows passes. Re-measure in the next frames session.
- #2 `_Break("WorldLight")`: STAGE_BREAKS gains WorldLight; WardrobeStage setShellShadows(c, on) on the Shell folder (30 BaseParts) after resetStage at Enter; cut() skips SetStageAway(true) under the break. Both _Break and _SetBreak assert Config.IsStudio. A Client chunk's require returns a different Wardrobe instance, so the probe gains Studio-only "WorldLightOn"/"WorldLightOff" readings that call Wardrobe._Break; compiled and hash-verified, not yet run in play.
- #3 PlayerList: hidePlayerList/restorePlayerList in Wardrobe; at the cut it reads GetCoreGuiEnabled(PlayerList) in pcall and hides only if on; finish() restores exactly that state (safely). Every exit reaches finish(); an Opening close never hid it. MetaUI untouched. Probe: OffPath playerList/playerListUntouched, Open playerListHidden, every exit reading carries playerList.

PROOF:
- PureMarks in Edit: Rows (rows 0, wear 0), Shots (105 cases, 32 follow angles, 0 fail), Sources: pass, controls flagged.
- Play, frame-free (display asleep: RenderStepped 0/s, viewport 1x1; foreground Claude; no visible game window; DevPlayLock `2a-fix3 1794459618` claimed and cleared), about 5 min:
  - C133: "WardrobeMarks 13 of 13; controls=13/13 failed as expected", check C133 pass. PlayerList on before, hidden while open, restored on button/close/match/died exits and after the run; OffPath playerListUntouched true, room-on control playerList false.
  - Equipped restored exactly (Head_Crown, Cape "", Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, Name_Emerald, Skin_Default, Hair_CurlyBlack, Eyes_Green).
  - Regressions under RoomOff: C127 PASS (frames 720, owned 7/7); C150 K1 6/6 server marks PASS (Live granted 1 replayed 1 changedOnReplay 0; GemPath one real ClassKit_Knight buy for 220 Gems; kitEnd restored HubGold 38982, Gems 2765), C150 overall 6 of 8 (Hidden, RoomSource are K2); C50 PASS (460 samples); C51 PASS (exits 8, 2D fallback); C52 FAIL as known (R2-C52, 18 product-only noCell); C60 PASS (combos 315); c114Gear/c114Kit/c114Wardrobe on-state as expected; C30 NOT RUN (needs two real Locker_Equip ops through today's Locker UI).
- StyLua/Selene 0 on the four files; work2a mirror-gate PASSED (143, every gate 0). Console clean in Edit; in play only C51's planned CutsceneProbe line and the allowed KitAssets line. 0 strays. No save, publish or commit.

ISSUES:
#1 [LOW] WorldLightOn/Off probe route added after the play proof; not yet run in play. Next frames session: WorldLightOn before the control open (expect shell CastShadow 30/30, CutsceneHidden not set, PlayerList hidden), WorldLightOff after (0/30, attribute set).
#2 [LOW] The break covers the Shell only (30 parts); the earlier emulation also turned on the Curtain (20). Game Master's call.
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-12, Edit): 143 scripts; all 13 hashes above equal Studio's; DevPlayLock nil; no VW_* strays or TestCall. Mirror R2h1794460155 equals the scratch tree; numstat Theme +5/-3, Wardrobe +33/-2, WardrobeProbe +41/-1, WardrobeStage +17/-1; mirror-gate PASSED.
DECISIONS: #2 Shell only, as the contract states ("shell CastShadow on"); the control must still differ by more than 4/255, which the next frames session shows. To luau-reviewer, focused.
