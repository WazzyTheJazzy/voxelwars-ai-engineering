=== EXPERIENCE REPORT ===
Run: voxelwars v1, cartoon UI round, rollout (plan steps 3 and 4)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-rollout.md
Mode: build

SUMMARY: The cartoon look is now on every saved GUI, consistent with the Shop. ItemShop and the reward moment GUI exist with the names in the contract. Every mobile check and the theme lint are clean. None of it has run in play.

BUILT (T-Interactive/games/voxelwars/ui/):
- CONTRACT-rollout.md: names for ItemShop and Moments, written first, plus what run-time code must change.
- 20-restyle.luau: HubHud, ModePicker, Classes, Upgrades, Locker, Crates, Index, Templates, PanelTemplate, InfoPanel, KillFeed, XpBar. Second run left descendants at 2508, proving it idempotent. Every panel's TitleBar is cloned from ShopPanel's.
- 25-item-shop.luau: StarterGui.ItemShop, DisplayOrder 12, Sibling, Enabled false, saved empty.
- 26-moments.luau: every moment but CrateReveal, plus MediumBanner, PopLayer (12) and FlyLayer (40).
- 98-theme-lint.luau: new. 418 text objects, 0 banned fonts, 0 other fonts with text.
- 99-mobile-check.luau: extended to ItemShop (fills it with 12 long rows, checks, empties it), MediumBanner, and decor layers. 0 issues at 844x332 and 1920x1022 on every ScreenGui, panel and moment.
- Chests: "Chests" on the HubHud button, "CHESTS" panel title, no baked text says crate anywhere (checked). Instance Names unchanged.
- Name contract read back with no problems. mirror-gate passes. No script Source written, no play session, nothing saved or published. Temporary GUI destroyed.

COLOUR BY PANEL (all Theme rows):
- ModePicker: CardGems, studded. Classes: CardBlue, studded. Upgrades: CardStarter, studded.
- Chests: Wood CardStarter, Gem CardPurple, halftone. Locker and Index cells: Well. Index reward: CardStarter.
- HubHud buttons keep their old colour identity: Classes blue, Locker orange, Upgrades red, Index pink, Shop purple, Chests lime.

DEVIATIONS:
- HubHud.LeftGrid moved from y 56 to 66: at desktop the 58 px wallet overlapped it.
- ItemShop has no scrim, so the player can still move and fight, and nothing covers the jump button. Its panel position is linear in width: dead centre at 1920, shifted left at 844 so the right edge (653) clears the jump zone (664). Grid cell height is 92 px offset, because scale height is unstable inside a scroller.
- Victory and Defeated are now full-size frames with a Dim, not boxes. Text moved up to clear the jump zone. Defeated has muted blue-grey Rays and no Rainbow child.
- LevelUp, RewardToast, QueueFound, Notice and MediumBanner gained a decor `Plate` child, so Rays sit behind the card. Their roots are now transparent.
- FeaturedCard and Shop untouched. CrateReveal, Hotbar, Hearts and ArmorRow untouched.

CAPTURES (T-Interactive/games/voxelwars/art/look-ui-art/):
- rollout-phone-hud-modes-classes-upgrades.jpg
- rollout-phone-locker-chests-index-itemshop.jpg
- rollout-phone-matchhud-victory-defeated-levelup.jpg
- rollout-phone-toast-medium-pop-fly-countdown.jpg
- rollout-desktop-modes-classes-upgrades-locker.jpg
- rollout-desktop-chests-index-itemshop.jpg
- rollout-desktop-hubhud-levelup-toast.jpg
- rollout-desktop-matchhud-medium-pop.jpg
- rollout-desktop-moments.jpg

Preview scale: phone shots are at 0.94 and panels at 0.67 of real size to fit several in one capture. UIScale does not scale a label's 14 px minimum, so text in the 0.67 shots clips where it would not at real size ("Uncomm", "Reach LV"). The 99 check at true size finds no such issue.

NOT VERIFIED:
- No play session: MetaUI, Hud, MatchHud and the client scripter's new code have not run against this GUI.
- Run-time colour writes: until the client scripter's changes land, buttons and IndexCell will show tinted colours (see the contract).
- ModePicker.TitleBar.LeaveQueueButton was restyled but is hidden in the saved state, so no capture shows it.
- Motion, Rays spinning, sounds and press feedback: static frames only.
- Real phones and touch: simulated sizes only.
- Texture memory: not re-measured with all glossy icons loaded against the 160 MB budget.

WAITING ON AIDEN:
- None new.

READY FOR REVIEW

────────────────────────────────────────────────────────────────

=== EXPERIENCE REPORT ===
Run: voxelwars v1, cartoon UI round, fixes from the play-through and final look pass
Mode: look, with build fixes

FIXED (GUI properties only; chunks hold the same values):
- KillFeed wraps and stacks (ui/27-killfeed.luau). Longest real line, 20 character name: phone 261 px wide, x 291 to 552, clear of LobbyButton at 562, two lines; desktop 480 px, one line. Both TextFits true.
- Notice and QueueFound capped at 64 px high, so they stay above an open panel's title at desktop (ui/26).
- ItemShop panel capped at 350 px high: every tab fits two rows, and it stops covering the fight (ui/25).
- Hotbar, XpBar, Hearts and ArmorRow raised 4 px, so the selected slot's stroke stays on screen (ui/24).
- Index PageReward icon and text sized to the band (ui/20).

NEW ICONS: tools/ui-art/make_item_icons.py, art/icons/items/, 13 rows in art/uploaded-ui.json and content/assets.json.

PUNCH LIST (ranked):
1. Client scripter: gold price buttons are pale yellow with white text, the weakest element against the lime buttons in references 33, 34 and 36. Set Theme.AffordableStates.HubGold to "Normal", or darken ButtonGold.
2. Client scripter: armour rows have Item nil, so their key is empty. Map chainarmor to Item_ChainArmor, ironarmor to Item_IronArmor, diamondarmor to Item_DiamondArmor.
3. Client scripter: the bed break prints twice in the feed. It now fits, but says the same thing twice: drop the title line.
4. Client scripter: the selected hotbar slot's Count hides behind the next slot. Give the selected slot ZIndex 2.
5. LOW, client scripter: InfoPanel leaves a gap when a mode has fewer than 4 team rows.
6. LOW, no action: ModeCard's lower third is empty at desktop.

REVIEWED: play-through captures 16, 18, 19, 22, 26, 27, 38, 39, 56, 58, 59, 62.

NOT VERIFIED:
- screen_capture timed out four times and a PrintWindow frame showed a stale viewport, so no eye has seen the fix round in Studio. Fits are read-back numbers; icons were judged on art/look-ui-art/fix-item-icons-sheet.png.
- Item_ rows in the running game: they need the client scripter's Theme rows.
- The 13 new ids have no load check: PreloadAsync did not answer in Edit, even for a control id already proven. The first play session should confirm them.

READY FOR REVIEW
