# VoxelWars rollout: GUI contract for the client scripter

Written by experience-designer before building, 2026-11-02. These names are final. If one has to change, it changes here first. Saved by `ui/25-item-shop.luau` and `ui/26-moments.luau`. All ScreenGuis are ZIndexBehavior Sibling, CoreUISafeInsets, ResetOnSpawn false.

## StarterGui.ItemShop (new ScreenGui)

DisplayOrder 12, saved Enabled = false. **Open and close by setting `ItemShop.Enabled`.** There is no scrim, so the player can still move and jump while shopping (this replaces Hud's `Shop` frame). The panel stays clear of the jump zone at 844x390.

```
ItemShop
  Panel (Frame)
    TitleBar (Frame)
      Icon (ImageLabel, IconKey Shop)
      Title (TextLabel, "ITEM SHOP")
      Balance (Frame)
        Iron    { Icon (Res_Iron),    Count (TextLabel) }
        Gold    { Icon (Res_Gold),    Count (TextLabel) }
        Diamond { Icon (Res_Diamond), Count (TextLabel) }
        Emerald { Icon (Res_Emerald), Count (TextLabel) }
      CloseButton (TextButton) { Label "X" }
    Tabs (Frame with UIListLayout, horizontal, SortOrder LayoutOrder): clone TabTemplate here
    Grid (ScrollingFrame with UIGridLayout, 3 columns, SortOrder LayoutOrder): clone ItemCell here
  Templates (Folder, never rendered)
    TabTemplate (kit button: TextButton) { Border, Label }
    ItemCell (Frame)
      Well (Frame, decor behind the icon)
      Swatch (Frame, saved Visible = false)
      Icon (ImageLabel)
      Amount (TextLabel, saved Visible = false)
      ItemName (TextLabel)
      CostButton (kit PriceButton: TextButton) { Border, Icon, Label }
```

How to fill it:
- Destroy old clones in Tabs and Grid: only destroy GuiObjects, because the layouts live there too.
- Tab: `UIKit.SetText(tab.Label, category)`. `UIKit.SetButtonState(tab, "Normal")` when selected (lime), `"Owned"` otherwise (blue). Set `LayoutOrder`.
- Cell icon: `local has = UIKit.SetIcon(cell.Icon, "Item_" .. entry.Item)`, then `cell.Swatch.Visible = not has` and, without an icon, `cell.Swatch.BackgroundColor3 = entry.Color`.
- `cell.ItemName.Text = entry.Name`. `cell.Amount.Text = "x" .. entry.Amount`, `Visible` only when Amount > 1.
- Cost: `UIKit.SetPrice(cell.CostButton, entry.Cost, "Res_" .. entry.Currency)`. `UIKit.SetButtonState(cell.CostButton, if canAfford then "Normal" else "Short")`. Short looks grey but stays tappable.
- Balance: `Balance.<Currency>.Count.Text`. The icons are already set.
- Call `UIKit.BindTree(itemShop)` once for press feedback on clones.

## StarterGui.Moments (rebuilt pieces)

Call `UIKit.BindTree(moments)` once: every Rays below carries the kit's spin attribute (CrateReveal.Rays does not; you spin that one). Full-size frames are transparent where noted.

```
Victory (Frame, full safe area, saved Visible = false)
  Dim (Frame), Rainbow (ImageLabel), Rays (ImageLabel)
  Title (TextLabel), GoldLine (TextLabel), XpLine (TextLabel)
Defeated (Frame, full safe area, saved Visible = false)
  Dim (Frame), Rays (ImageLabel)      -- calm: deliberately no Rainbow child, Rays muted blue-grey
  Title (TextLabel), GoldLine (TextLabel), XpLine (TextLabel)
LevelUp (Frame, saved Visible = false)
  Rays (ImageLabel), Title (TextLabel), RewardLine (TextLabel)
RewardToast (Frame, saved Visible = false)
  Title (TextLabel)
  GoldLine  { Icon, Text }
  XpLine    { Icon, Text }
  BonusLine { Icon, Text }  (saved Visible = false)
QueueFound { Text }
Notice { Text }
Countdown { Number }
MediumBanner (Frame, saved Visible = false)
  Rays (ImageLabel), Icon (ImageLabel), Title (TextLabel), Subtitle (TextLabel)
PopLayer (Frame, full safe area, transparent, always Visible, no input)
  Pop1 .. Pop12 (TextLabel, saved Visible = false, AnchorPoint 0.5,0.5, children TextOutline and UITextSizeConstraint)
FlyLayer (Frame, full safe area, transparent, always Visible, no input)
  Fly1 .. Fly40 (ImageLabel, saved Visible = false, AnchorPoint 0.5,0.5, Size offset 32x32)
```

Notes:
- GoldLine, XpLine, RewardLine, Title and Number stay direct children, and the Victory and Defeated lines stay TextLabels, so `setText` and `m:FindFirstChild` keep working.
- Rainbow and Rays are saved Visible = true, so they show whenever the moment shows. Tween or hide them only if you want staging.
- `SetIcon` a Fly sprite with "Gold" or "Gems". Its position is in the same coordinates as HubHud because both ScreenGuis use the same insets; convert with AbsolutePosition.
- Pop text: use `UIKit.SetText` and `UIKit.SetTextGradient`. Pop labels use the Title font, so text comes out upper case.
- ZIndex inside Moments: CrateReveal 1, other moments 1 to 5, MediumBanner 6, PopLayer 40, FlyLayer 50.

## Display names

Baked labels now say Chests: `HubHud.RightColumn.CratesButton.Label`, `CratesPanel.TitleBar.Title`. Instance Names stay `CratesButton`, `CratesPanel`, `CrateCard_<id>`, `Crate_Wood`, `Crate_Gem`.

## Restyle (ui/20-restyle.luau): what changes for run-time code

Every Name stays. Added children are decor only: `Layers`, `StudOverlay`, `TitleBarFill`, `HeaderLine`, `FontDrop`, plus UICorner and UIGradient. `Plate` is decor in LevelUp, RewardToast, QueueFound, Notice and MediumBanner.

Change in code:
- Restyled buttons are white surfaces with a UIGradient, so **`BackgroundColor3` writes now only tint them. Use `UIKit.SetButtonState`** on every button MetaUI colours today (`setButtonColor`, `priceColor`). Text colour writes on labels still work.
- Locker `Tabs`, Index `Pages` and Locker `HeadSections` chips: selected `"Normal"` (lime), others `"Owned"` (blue). Their `tab.BackgroundColor3` and `chip.BackgroundColor3` writes must go.
- `IndexCell` is a white surface with the Well gradient. A write of `SLATE2` or `EDGE` multiplies down to near black. Found: `Color3.new(1,1,1)`. Not found: `Theme.Colors.HeartEmpty`.
- Upgrade `Pip` frames stay flat, so `pip.BackgroundColor3` still works.
- Card `Border` is still a UIStroke, so equipped highlights can keep writing Color and Thickness. Idle is `Theme.Colors.Border`, thickness 3; `MetaUI`'s old idle colour would look wrong.
- Title-font labels, upper-cased by `UIKit.SetText`: every `Title`, `ModeName`, `ClassName`, `UpgradeName`, `CrateName`, `PlayButton.Label`. MetaUI's `setText` already routes through it. Anything writing `.Text` directly on these must not.
- ItemShop templates are saved Visible = false, because a GuiObject under a Folder still renders. **Set `Visible = true` on each clone.**
- Restyled buttons and clickable cards carry the kit's press attribute: call `UIKit.BindTree` on HubHud and MatchHud too if you want press feedback there.
