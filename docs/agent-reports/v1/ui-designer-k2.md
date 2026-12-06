<!-- Filed by the Game Master from ui-designer's returned message (its harness writes no report files). 2026-11-12. Verbatim in substance. -->

=== UI REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2 (Class Kits, client half), step 4b, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), Edit only, no play session
Architecture: reports/v1/roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A4) + architecture-wardrobe.md
Reviewer verdict seen: PASS (luau-reviewer-k2-r2.md)

UI DESIGNED: 0 elements modified. K2's instances already carry the Shop's look, so nothing was changed in Studio.
- ChampionBundleRow vs StarterPackRow: diffed every property of every descendant. The only differences are the intended ones: a blue gradient (0,0.79,1 → 0,0.35,1) instead of gold, and Icon2/Icon3 empty or hidden because MetaUI fills them.
- The 8 KitCards match KitCard_Knight on every property (Layers/StudOverlay, UICorner 10, Border 3 px, UITextSizeConstraint min 14). The 8 ClassKitButtons match each other.
- Text styling is the Shop's: LuckiestGuy titles, FredokaOne body, black TextOutline strokes. UICorner 10 on panels and 8 on buttons; every button has a 44x44 UISizeConstraint.
- WardrobeOffer: names, text sizes (17 and 14; chips 15 and 14; scaled floor 14), colours and strokes are consistent with the 2a room.
- Button and card colours are painted at run time by UIKit.SetButtonState / setPlainButton, so a Studio restyle would be overwritten.

THEME: established (repeat pass; Shop and 2a room). Palette unchanged. LuckiestGuy headers, FredokaOne body. Corners 8 px buttons, 10-12 px panels. Stroke 3 px dark navy. No animation; no UIAnimations script (144 scripts).

MODIFICATIONS: none. The change table is empty, so there is nothing to fold into ui/32-class-kits.luau and nothing to roll back.

MOBILE SAFETY:
- Scale-sized: yes within scope (WardrobeOffer's sizes are Theme rows).
- Minimum effective text: 14 px.
- Minimum interactive height at 772x332: 50 px.

| Target | 772 | 844 |
|---|---|---|
| ClassKitButton | 56x50 | 61x50 |
| KitCard Try and Gem buttons | 107x56 | 117x61 |
| Bundle BuyButton | 157x50 | 172x55 |

- All targets ≥ 44 px. Device emulation is not available through the MCP; checked with a clone and arithmetic.
- The Perk label does NOT fit at PerkWithKit (#2).

KID SAFETY:
- 0 TextBox; no paid random UI.
- No purchase nudges (no timer, "limited" or red urgency).
- Honest buttons: Kits show "<n> Gems" only (A4); the Champion Bundle shows 199 with its Robux icon and a Description of what it grants; the buy and close buttons are the same weight.
- Readable and photosensitivity-safe.

ui/99 Class Kits block (ui99-kits-only.luau, a trimmed paste: unused constants dropped, the call in pcall, one raw newline in a string escaped; check logic unchanged):
- Result: PASS, control flagged, text floor 14 px.

| Run | KitCards | ClassKitButtons | Issues |
|---|---|---|---|
| Phone772 | 8 at 669x112 | 56x50 | 0 |
| Phone844 | 8 at 734x122 | 61x50 | 0 |
| Desk (reported) | 433x160 | 73x52 | 0 |

- Not re-run after, since nothing changed.

ISSUES:
#1 [MEDIUM]: R2-K2-CHIPS: WardrobeOffer.Chips runs under the PriceRow and off the Collapsed sheet
Location: ReplicatedStorage.Shared.Theme, Wardrobe.Layout.Elements (about lines 1236-1290)
Measured at 772 and 844 (sheet-relative):
- Chip1-4 sit at y 64-108, 114-158, 164-208 and 214-258, so Chip4 is entirely off the 210 px sheet.
- Chip3 sits under the PriceRow (x 568-764, y 146-202) and the AltLink (x 400-560, y 152-196).
Fix (luau-scripter; verified on a clone):
```
{ Path = "WardrobeOffer.Chips",
  Collapsed = { Position = UDim2.fromOffset(8, 58), Size = UDim2.new(1, -16, 0, 78) } },
{ Path = "WardrobeOffer.Chips.@UIListLayout",
  Collapsed = { FillDirection = Enum.FillDirection.Horizontal, Wraps = true } },
{ Path = "WardrobeOffer.Chips.Chip1", Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) } },
{ Path = "WardrobeOffer.Chips.Chip2", Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) } },
{ Path = "WardrobeOffer.Chips.Chip3", Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) } },
{ Path = "WardrobeOffer.Chips.Chip4", Collapsed = { Size = UDim2.new(0.5, -3, 0, 36) } },
```
- No AnchorPoint is needed (saved (0,0)); the Side layout is restored from the saved values.
- WardrobeLayout sets properties by pcall and resolves "@UIListLayout" as the class's first child.
- The saved Chips Position (0,8),(0,64) and Size (1,-16),(0,194) are untouched.
- Result: a 2x2 grid above the buttons. The list's 6 px Padding spaces both axes with Wraps; chip height 36 fits the 34 px Icon.

Rects (sheet-relative):

| Element | 772 | 844 |
|---|---|---|
| Chips | x 8-764, y 58-136 | x 8-836, y 58-136 |
| Chip1 | 8-383 / 58-94 | 8-419 / 58-94 |
| Chip2 | 389-764 / 58-94 | 425-836 / 58-94 |
| Chip3 | 8-383 / 100-136 | 8-419 / 100-136 |
| Chip4 | 389-764 / 100-136 | 425-836 / 100-136 |
| Label width | 239 | 277 |
| PriceRow | 568-764 / 146-202 | 640-836 / 146-202 |
| AltLink | 400-560 / 152-196 | 472-632 / 152-196 |

- Gaps: chip bottom (136) to PriceRow top (146) 10 px; to AltLink top (152) 16 px.
- BackButton, OfferName and OfferLine (y 8-54) clear the chips by 4 px. The layout also holds at 667x317 (info).
- Checked by applying the rows by hand to a clone, not by running WardrobeLayout; re-run the Collapsed room check after the scripter applies them.

#2 [HIGH for the ClassCard in the phone hall]: the Perk at Theme.ClassKits.PerkWithKit (0.26, 0.42) is only 43 px wide at 772 and 47 px at 844
Location: ReplicatedStorage.Shared.Theme ClassKits.PerkWithKit, applied by MetaUI around lines 1299-1303
Measured: the Perk box is 102x50 un-narrowed. Narrowed to 43x50 at 772, TextFits is false for 6 of 8 classes (Miner, Scout, Knight, Forager, Medic, Tank); only Brawler and Builder fit. At 844 (47x50) it fails for Scout, Knight, Forager, Medic and Tank.
Impact: a 14 px Perk in a 43 px box is clipped or unreadable while the Kit button shows. ui/99's kits check does not test Perk fit, so it still says PASS.
Fix: luau-scripter or the architect decides (the Perk size and the Kit button's size and position are Theme and MetaUI values). Options:
- (a) Perk full width with ClassKitButton elsewhere; the card has no free 44 px spot (the Kit icons row and BuyButton fill y 0.635-0.995).
- (b) a short Perk string for the Kit state.
- (c) the Kit as a small tab outside the card.
Recommended (b) or an architect layout choice. Not fixable within visual-only properties.

#3 [LOW]: scope 1-3 needed no style fixes.

VERIFICATION:
- Nothing changed.
- Final state: 0 TextBox, 144 scripts, Visible flags unchanged (1223 visible, 259 hidden). ChampionBundleRow, KitGrid, KitsTitle, WardrobeOffer and every ClassKitButton are still Visible false.
- Chips saved values unchanged.
- Temporary instances destroyed: VW_MobileCheck host, VW_PerkTmp, VW_ChipHost, VW_MobileCheckKit.

WAITING ON AIDEN:
- None (#2 is a layout choice, not a gate).

READY FOR REVIEW

---
GAME MASTER DECISIONS (2026-11-12):
- Accepted: 0 changes is correct when the build already matches the Shop. K2's button colours are painted at run time, so a Studio restyle would not stick.
- #1 → luau-scripter K2 fix round 2 with the exact rows above (buglist R2-K2-CHIPS). The scripter confirms in WardrobeLayout that the Side layout restores the saved Chip sizes and the UIListLayout's FillDirection/Wraps, and makes ui/99's room() block judge Chips against PriceRow and AltLink.
- #2 → buglist R2-K2-PERK, filed MEDIUM rather than HIGH. It cannot be reached live as shipped: the Kit button shows only while a Kit is on offer, which is K3. The play loop is not blocked. It must close before K3, like #1.
  - The fix goes to the same scripter round with acceptance criteria: with the Kit button showing, all 8 Perks fit at ≥ 14 px at 772, 844 and desk; Kit button ≥ 44 px; no overlap.
  - Prefer a layout that keeps the Perk full width. Shortened Perk copy only if layout alone cannot do it, with the options reported back first.
  - Add a Perk-fit check with a control to ui/99's kits() block, so the checker catches it.
