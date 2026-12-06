=== GAME MASTER GLYPH CHECK (cycle 11, after Build Order M4 step 4b) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST), 2026-09-28. Edit only; the test labels lived in a CoreGui ScreenGui (GM_GlyphTest), which is never saved, and were destroyed after each capture (read back: testGui=false).

Trigger: the step-4b captures (c11-gilded-lid-slot2.png, c11-carry-r15.png) show the coin emoji as an empty box in DoubloonLabel ("▯ 0"), CargoLabel ("1/6 · ▯ 400") and the Bank ActionButton ("▯ Bank").

Method: every non-ASCII glyph used by the 36 scripts (src-mirror scan: 27 code points) and by the Edit UI and prompt texts (21 code points) was drawn in GothamBold at 40 px in one test ScreenGui and captured with T-Interactive/tools/capture-studio.ps1 (c11-glyph-check-all.png).

Result: 35 of 38 glyphs render. Three render as an empty box:
- U+1FA99 🪙 (coin; Emoji 13.0). Used by M4 everywhere a doubloon amount shows: Content (Banked and NeedDoubloons messages, the BankIt step icon), CargoService VALUE_SUFFIX (PickupPrompt ObjectText), HudController DoubloonFormat and CargoFormat, ShipwrightController PRICE/WALLET/BUY/SHORT formats, the Edit Text of DoubloonLabel, CargoLabel, PriceLabel, WalletLabel and BuyButton, and the template BankPrompt ActionText "🪙 Bank".
- U+1FA9C 🪜 (ladder; Emoji 13.0). Content TutorialSteps row 7 (Overboard) Icon, live since M1.
- U+2715 ✕ (in GothamBold). ShipwrightGui.Panel.StatusIcon "💾✕" (M3, DataState Unsaved).
U+1FA91 🪑 and U+1F7E1 🟡 (both Emoji 12.0) render, so the gap is Emoji 13.0 and ✕.

Replacements, each drawn and captured in the same way (c11-glyph-check-replacements.png):
- 🪙 → 🟡 (U+1F7E1, a plain gold disc; reads as a doubloon; no "$", so no cash or gambling look). "🟡 2400", "Buy 🟡 50" and "🧰 6/6 · 🟡 2400" render.
- 🪜 → 🏊 (U+1F3CA, swimmer: "Jump in, climb the ladder"). Renders.
- ✕ → ❌ (U+274C): "💾❌" renders as a red cross. (✖ U+2716 renders dark and low-contrast; ✗ U+2717 is a box.)

Severity: MEDIUM (every doubloon amount in M4 shows a box; nothing is blocked). Routed to the architect (spec, W patches) and the luau-scripter (scripts and Edit texts); widths are the ui-designer's arithmetic check.
