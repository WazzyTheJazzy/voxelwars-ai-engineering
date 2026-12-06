=== SCRIPTER REPORT ===
Cycle: 2 (HYPE DROP: sound and polish; scripter fix round 3)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-fix3.md
Architecture: as before (architecture.md rev 2 + reports/06 rev 3 + reports/09 rev 3.1)
Mode: B targeted fixes (T-Interactive/games/drop/buglist.md #1, #3, #6, #7, #8, #9, #14)
Task: wire Ui.FontFallback and settle the unread Balance keys (#1); fitCanvas and the PopScale factor (#3); DesktopHint beside the ring (#6); a settings glyph TextColor3 can tint (#7); TapHint's outline fades with it (#8); CROWD steps aside while DropBanner shows (#9); locked Gear rows have no live ADD (#14).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.ClientState (ModuleScript, 2132 -> 2200 lines) — #1 [surgical: one 6-edit multi_edit, then a 1-edit correction (see #1 below)]:
  - ClientState.font answers Ui.FontFallback, at the same weight, for a family that failed to load.
  - checkFonts runs once from init (task.spawn, off the boot path). It preloads a Michroma and a Sarpanch probe and marks a family failed when the family's own fetch fails or times out.
  - applyFontFallback then switches every TextLabel and TextButton in TapGui, DropGui and YouTag set in that family to Ui.FontFallback, keeping weight and style.
  - Header comment updated; ContentProvider service added.
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 1196 -> 1215 lines) — #6, #8, #9 [surgical: one 6-edit multi_edit]:
  - #6: stepRing puts DesktopHint beside the ring: Ui.TagRingGapPx right of it (left when the right has no room), its top on the ring's centre line.
  - #8: setTapHint fades TextStrokeTransparency with TextTransparency and restores the label's own stroke (read at init) on show and after the fade.
  - #9: refresh hides CrowdMeter while your DROP banner shows (`_dropRunning and not _headlineRunning`); endDropBanner and endHeadlineBanner mark the HUD dirty so CROWD comes back.
- StarterPlayer.StarterPlayerScripts.Client.Panels (ModuleScript, 1062 -> 1134 lines) — #3 and #14 [surgical: a 4-edit multi_edit for the reviewer's block, then a 6-edit multi_edit after the play check]:
  - #3: the reviewer's scaleFactor and fitCanvas block, verbatim.
  - #3: kept scroll positions. The play check showed the engine still clamps CanvasPosition during the PopScale tweens, so hidePanel records the List's CanvasPosition before the shrink, and openPanel puts it back on every PopScale step of the pop-in and once at its end (`_scrolls`, `_restoring`, listOf, restoreScroll, one Scale-changed connection per panel with a List).
  - #14: refreshGear sets a row's ADD Active as well as Visible to "buyable" (not locked, not at the cap).
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 572 -> 576 lines) — #1 [surgical: one 4-edit multi_edit]:
  - Deleted the truly dead keys Stage.FirstBoothX, Stage.BoothSpacing and Motion.FloatScaleMax. No script reads them (Studio script_grep), and no rebuild chunk in ui/ or world/ does either; the booth layout stays in the Stage comment as prose.
  - Comments added: Ui.FontFallback is read by ClientState; the five build-time-only Ui keys are listed with the chunks that read them; Motion.Float's style and direction only complete the token shape (its seconds are read by CrowdFx and HoloShop).
  - Camera.UseOrthographic stays (spec; already commented).
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1138 lines, one line changed) — #7: Copy.ButtonSettings "⚙️" (U+2699 U+FE0F) -> "≡" (U+2261), with a comment [surgical: one multi_edit]

CONFIG ADDED:
- None added. Balance removed Stage.FirstBoothX, Stage.BoothSpacing and Motion.FloatScaleMax (dead). Content.Copy.ButtonSettings changed value.

REMOTES:
- None changed. The six client fires are unchanged (ClientState x5, BeatInput's Rhythm_TapBatch). Full-mirror gate preview: remote-audit 0 findings {"handlers":6,"callers":6,"purchaseRegions":0}.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. One property changed: StarterGui.DropGui.Hud.SettingsButton.Text "⚙️" -> "≡", by T-Interactive/games/drop/ui/p0-s3-14-settings-glyph.luau. The chunk takes the text from a fresh Content.Copy.ButtonSettings; the place assert comes first and it is idempotent.
- The glyph test's sandbox ScreenGui "GlyphSandbox" (7 labels) was created under CoreGui, then under StarterGui (CoreGui is not in the capture), and destroyed right after the capture. StarterGui is back to its 3 children.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; full-mirror gate preview schema-guard 0, version 1)

FIXES APPLIED:
- #1 [MEDIUM] Client.ClientState + Config.Balance — the font fallback is wired, and every unread key is either deleted (dead) or commented (build time).
  - Correction made during this round: the first version keyed on any failure status, and in the play session it switched the whole HUD to GothamSSm (console "a HUD font failed to load"; live labels GothamSSm). Diagnosis: PreloadAsync on a TextLabel probe always reports `''=Failure` (an empty content id) next to `'<family>'=Success`, even for families that load. A family that does not exist reports `'<family>'=Failure`. The check now counts only the family's own content id.
  - VERIFIED, next play session: no fallback warning, and DropGui's text is Michroma x45 and Sarpanch x164 (GothamSSm 0); capture 2 shows Sarpanch. Studio hash a835d88b; Balance 2d26c059. A fresh Balance clone reads Stage.FirstBoothX nil, BoothSpacing nil, Motion.FloatScaleMax nil and Motion.Float.seconds 2.5.
- #3 [LOW] Client.Panels — the canvas no longer shrinks during PopScale, and a list keeps its scroll position across close and reopen.
  - With the reviewer's block alone (play check): Gear scrolled to its end at 1372.3, then G, G. CanvasSize stayed 1841 throughout (fixed), but CanvasPosition came back at 1165.6. While a UIScale is below 1 the engine clamps CanvasPosition to the scaled range ((1841 - 468.7) x 0.85).
  - With the scroll keeping (play check, same steps): back at 1372.3. The per-frame samples show the position following the range down during the close (1371 -> 1166 at scale 0.85) and back up during the pop-in (1166 -> 1371 at 1.00), then exact at the end. Canvas 1841 = ceil(content) throughout.
  - Studio hash 3f27e5d8.
- #6 [LOW] Client.Hud — DesktopHint beside the ring. VERIFIED (play, 1578x824): ring x 714.3..862.3, y 337.6..485.6; hint x 870.3..1343.8, y 411.6..461.1, 8.0 px right of the ring with its top on the ring's centre; no overlap with the ring. It now ends 24 px above the ring's bottom, above the NamePlate band it used to cover. Studio hash af3feb4d.
- #7 [LOW] Content.Copy.ButtonSettings + SettingsButton.Text — "≡".
  - Glyph capture, Sarpanch Bold, gold, over NightInk:
    - U+2699 with or without U+FE0F: a grey emoji gear, not tinted.
    - U+26ED and U+2630: nothing drawn.
    - U+2261 "≡": drawn and tinted gold.
    - "SET": tinted gold.
  - I picked U+2261 (the familiar menu mark, square enough for the 44-76 px button). VERIFIED in play: SettingsButton shows "≡" in ChromeWhite (both play captures). Content hash 1a77c876.
- #8 [LOW] Client.Hud — the TAP outline fades with its text. VERIFIED (play; AutoGroove to 10 hits): per-frame text/stroke transparency went 0.01/0.31 0.03/0.32 ... 0.68/0.78 0.83/0.88 1.00/1.00, then hidden with text 0.00 and stroke 0.30 restored.
- #9 [LOW] Client.Hud — CROWD hides while your DROP banner shows and comes back after it (and while the headline banner replaces it). VERIFIED statically only: CROWD shows from 2 DJs, and a Studio session has one.
- #14 [LOW] Client.Panels — a locked or capped Gear row has no live ADD.
  - Before the change (play, the Club, opened with G): the four locked rows already showed "At the Festival / Stadium / Space Stage" and no ADD (BuyButton not effectively visible), as run 5's note (g) says. The hidden button kept Active true, which is likely the "Interactable" the report saw.
  - After: locked rows ADD Visible false and Active false; unlocked rows Visible true and Active true (unaffordable ones stay dimmed and answer CantAfford, as designed).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Final Studio read of all five against the local StyLua-formatted, Selene-clean files:
  - ClientState 71657 B / 2200 / a835d88b
  - Hud 40535 / 1215 / af3feb4d
  - Panels 38560 / 1134 / 3f27e5d8
  - Balance 22406 / 576 / 2d26c059
  - Content 32599 / 1138 / 1a77c876

  All five start with "--!strict". Before editing, all five equalled the drop mirror (fe661642, 1295b103, 64690e27, 4d64c26a, 7d72df40).
- [x] Remote cross-reference (R1): no remote touched; full-mirror gate preview remote-audit 0
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService; untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no server handler touched
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1 (no DataStore code touched)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). New code reads Ui.FontFallback, Ui.TagRingGapPx and the measured UI sizes; FONT_PROBE_TEXT and FONT_FAILED are named constants.
- [x] StyLua 2.5.2 --check and Selene 0.29.0 (the drop's configs) on all five files: clean. Gate preview on a scratch copy of the full 30-script drop mirror with these five files swapped in: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0, "MIRROR GATE PASSED". The repo mirror is untouched.
- [x] Load probe (Edit, fresh config clones parented to nil): all 13 Client modules run their top level without error with the three Balance keys gone.
- [x] Play sessions: 3, each stopped, get_studio_state "Edit" after each. Studio rendered (RenderStepped 61/s, viewport 1578x824) and keys reached the client. DevHooks Venue 2, Cheers 100000 and AutoGroove were used as test input.
- [x] get_console_output after the last session: only the three known warnings (Main DJ_GrooveRm, PlayerData mode Memory, DropClient PlayerModule after 10 s). No font warning, no errors.
- [ ] Runtime check of #9, of #6's left-side branch and of the font swap after a real failure
  - #9 and #6's left side: not exercised (one DJ; the ring sits at the centre).
  - Font swap: Studio's built-in families always load. The detection was proven against a family that does not exist; the switch itself is a plain descendant walk.

ISSUES:
#1 [LOW]: DesktopHint beside the ring can meet the HoloShop tag on desktop during the first track
Location: StarterGui.DropGui.Hud.DesktopHint (Hud.stepRing) and Hud.HoloTagButton (HoloShop, RB16 band y 0.37-0.52 for the tag's centre)
Expected: no HUD element over another   Actual: at 1578x824 the hint spans y 0.50-0.56 beside the ring. A tag sitting at the bottom of its band reaches y 0.57 and can share that strip. HoloShop keeps the tag off the ring only, not off the hint.
Impact: a possible visual overlap during the first track on keyboard and mouse devices only. The hint is not Active, so the tag stays clickable.
Fix: architect / luau-scripter — hide DesktopHint while HoloTagButton is visible (one line in Hud.desktopHintWanted), or add the hint's rect to HoloShop's avoid list

#2 [LOW]: Fix #3 goes beyond the reviewer's block (for the reviewer)
Location: StarterPlayer.StarterPlayerScripts.Client.Panels (hidePanel, openPanel, init, listOf, restoreScroll)
Expected: the reviewer's block keeps a scrolled list at its end   Actual: it keeps the canvas, but the engine still clamps CanvasPosition to the scaled range while PopScale tweens (play check above), so the scroll position is now kept and restored
Impact: none bad; the list returns exactly, and the user cannot scroll it during the 0.35 s pop-in (each Scale step puts it back)
Fix: luau-reviewer — review the added block

WAITING ON AIDEN:
- studio_ui: this round's five script writes and SettingsButton.Text exist only in the open Team Create session until the place is saved (Ctrl+S in "music game"). The Game Master records the save ask; do not duplicate it if one is already open.

TOTAL: 5 scripts, 6263 lines
READY FOR REVIEW
