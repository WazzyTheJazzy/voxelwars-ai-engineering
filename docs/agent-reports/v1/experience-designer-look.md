=== EXPERIENCE REPORT ===
Run: voxelwars v1, look pass 1 (hub + match)
Studio: 1ba306bb-5704-4dfb-87aa-61820d347c2e (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-look.md
Architecture: T-Interactive/games/voxelwars/architecture-hub.md (rev 2 + rev 3 texture amendment)
Mode: look

SUMMARY: The new hub HUD, all seven panels and the textured world read well. Icons render from the atlas, price text
is white with a black outline and readable everywhere, and team wool and beds are clearly tinted. What hurts most is
the old UI still drawn on top of the new one: the legacy VoxelWarsHUD sidebar, its hotbar under PLAY and its
Gotham match titles and notices. After that come icon/text overlaps inside the cards, a crate reveal that never shows
the item, and a hub lit like noon instead of golden hour.

CAPTURES: one play session, 22 frames, saved as PNG in T-Interactive/games/voxelwars/art/look-1/:
01-spawn, 02-classes-hall, 03-shop-stall, 04-upgrades-stall, 05-locker-booth, 06-crate-stage, 07-index-library,
08-training-yard, 08b-leaderboard-row, 09-hubhud, 10-panel-modepicker, 11-panel-classes, 12-panel-locker-head,
12b-panel-locker-cape, 13-panel-upgrades, 14-panel-shop, 15-panel-crates-odds, 16-panel-index, 17-crate-reveal,
18a-match-start-legacy-title, 18-matchhud-arena, 19-island-wool-bed-tint, 20-bed-destroyed-notice.
Rendering was live (RenderStepped 26/s, viewport 1651x1153); no white frames. screen_capture timed out 3 times and
each retry worked.
Not captured:
- The Victory / Defeated moment and a KillFeed line. Both harness matches ended with the bot winning while my camera
  was still on its capture position. A Client poll at 0.2 s for 40 s after the bed broke never saw Moments.Defeated
  or Moments.Victory visible, so they did not show in that window or flashed before it. No eye has seen them.
- Phone size: the MCP has no device-emulation control, so I could not reach it. Every phone judgement below comes from
  the 1651x1153 frames plus the build pass's arithmetic check.
Tool note: screen_capture with camera_position leaves the client camera Scriptable (the Assistant logs "execute_luau
changed camera type... Resetting"). The frozen camera seen in frames 20/hub-after-match is my artefact, not a game bug.

ANSWERS TO THE SPECIFIC QUESTIONS:
- (a) Tint: YES. Frame 19 shows the bot's live-placed wool bridge clearly red, the red bed red and the blue bed blue
  (frame 18). Grass tops are crisp, with a green top and a dirt side. No Leaves exist in that arena, so leaf tint is
  only seen in the hub canopies, which read autumn orange/red/yellow. The Wool<Team> fallback (spec 8b) is NOT
  needed. Build issue #2 is closed.
- (b) Seams: 3-stud tiles are clean on floors and big tops. These parts are off the 3-stud grid and visibly cut a tile:
  - Walls 14 studs tall (4.67 tiles) show a half row of tiles under the roof: LockerBooth.{South,West,North}Wall
    (Quartz 32x14), IndexLibrary.{North,South,West}Wall and EastHeader (Quartz 40x14 / 2x5x24), ShopStall
    walls and FrontHeader (Planks 40x14, 2x5x20), UpgradesStall walls (Cobble 40x14). Worst on the quartz,
    because its grid lines make the cut obvious (frame 05).
  - ClassesHall.WestWall (Stone 2x18x44) and the three LeaderboardRow Backing parts (Planks 20x18x1).
  - Fence and beam rails 1x1 (Decor.EdgeFence*_Rail*, TrainingYard.Fence*_Rail* 38.8 long, ClassesHall.CeilingBeam_*)
    show a third of a plank tile. They read acceptably, so LOW.
  - The scan counts 335 of 406 textured parts with a dimension off the 3-grid. Most are small or hidden (HubIsland
    underside rocks, 100 Decor bits). The walls above are the ones a player sees.
- (c) Legacy UI: YES, a duplicate, remove it. Controllers.UI builds PlayerGui.VoxelWarsHUD at runtime (line 96),
  and its Scoreboard frame ("VOXELWARS Wins/Kills/Level/Gold/Online/Queue/Press PLAY to pick a game") sits right of
  centre on every hub frame. Controllers.Hotbar builds HotbarHud (line 199), whose 9 slots and red bar peek out
  under and beside PLAY. At match start the same gui draws a purple "BED WARS" title and Gotham "You are on the Blue
  team. Protect your bed!", plus a bottom-left Gotham notice strip ("1 [BOT] players joined this match...", "BED
  DESTRUCTION > Red bed was destroyed by [BOT] Cobble!").
- (d) Prices: readable. White Press Start text with a 2 px black stroke reads on gold ("1,000g", "Open 250g", "900g")
  and on gem green ("500 Gems", "Open 100 Gems"). Nits: "Open 100 Gems" wraps to two lines, and gold buttons look
  identical when you cannot afford them (0g wallet, all gold).
- (e) Icons: YES, the atlas renders on every HUD button, class portrait, kit slot, mode, upgrade, locker item, pack,
  crate and index cell. Two problems: the CrateReveal Glow is the atlas Glow icon blown up to a blocky pixel square,
  and missing Index items show in full colour instead of the dark silhouette.

PUNCH LIST:
#1 [HIGH]: Legacy VoxelWarsHUD sidebar and hotbar draw on top of the new HubHud
Location: PlayerGui.VoxelWarsHUD.Scoreboard and .HotbarHud (built by StarterPlayerScripts.Controllers.UI:96 and Controllers.Hotbar:199); frames 01, 09-17
Expected: the hub shows HubHud only; the in-match hotbar is MatchHud.Hotbar   Actual: a grey "VOXELWARS Wins/Kills/Level/Gold/Online/Queue" box at the right edge; old hotbar slots 1-9 and a red bar behind PLAY
Impact: two wallets that disagree in style, a second "Gold" readout, clutter over the world, and a "Press PLAY" instruction strip (principle 4)
Fix: luau-scripter — stop creating Scoreboard and HotbarHud (or set VoxelWarsHUD.Enabled=false) now that HubHud and MatchHud own these jobs; keep only legacy pieces with no new owner (GameMenu/Shop are hidden already)

#2 [HIGH]: Legacy match-start title and notice strip in Gotham
Location: PlayerGui.VoxelWarsHUD TextLabels (unnamed "TextLabel" x2 at 0.3 Y) and the bottom-left notice Frame (12, -120 offset); frames 18a, 20
Expected: Moments.Countdown (3-2-1-GO) and MatchHud.KillFeed carry match start and bed/kill news in the board's font   Actual: a purple "BED WARS" title plus "You are on the Blue team. Protect your bed!" and "BED DESTRUCTION > Red bed was destroyed by [BOT] Cobble!" in Gotham, bottom-left
Impact: off-style, engine-like copy ("1 [BOT] players joined this match..."); the bed-break moment has no sound or motion of its own
Fix: luau-scripter — route these Hud_Notice lines into MatchHud.KillFeed (bed lines too) and show Moments.Countdown; retire the legacy labels. Copy: "1 bot joined" / "Bots fill in: wins vs bots don't count"

#3 [HIGH]: Crate reveal never shows the item
Location: Moments.CrateReveal (Crate, Item, Glow); frame 17
Expected: wobble, then Crate hides, Item rises and name/rarity pop at 2.0 s   Actual: well after the click the big Wood Crate is still shown and Item is not visible while "Sparks / RARE" are already up; then the overlay closes on its own (I never pressed NICE); after it, all children read Visible=true with Image set
Impact: the payoff moment of the crate shows a box, not what you won; you can miss the result entirely
Fix: luau-scripter — check the reveal sequence: hide Crate and show Item at 1.4 s (Item must draw above Crate: ZIndex), and do not auto-close before NICE/WEAR (or wait 6 s or more); re-capture with computer-player

#4 [MEDIUM]: Reveal Glow is a blocky pixel square; the dim leaves a bright top band
Location: Moments.CrateReveal.Glow (IconKey Glow at about 520 px) and .Dim; HubPanels.Scrim; frames 10-17
Expected: a soft radial glow; the dim and scrim cover the whole screen   Actual: a stepped blue square; the top 54 px (behind the Roblox bar) stays undimmed
Impact: the reveal looks cheap; a light strip sits over every open panel
Fix: experience-designer build — give Glow a soft radial image (or UIGradient on a round frame) instead of the 16-px atlas cell; set ScreenInsets None (or IgnoreGuiInset) for the Scrim and the Moments dim layer only

#5 [MEDIUM]: Card text overlaps icons in Classes, Upgrades and Shop
Location: HubPanels.ClassesPanel.Body.ClassCard_*.{Icon.Lock, Perk}; UpgradesPanel.Body.UpgradeCard_*.{Icon, UpgradeName, Pips}; ShopPanel.Body.PackCard_*.{Icon, Amount}, FeaturedCard.{Icon, ItemName, Rarity, Slot}; frames 11, 13, 14
Expected: icon left, text column to its right, no overlap   Actual: perk text runs under the padlock and truncates ("Always wears chain armour, a"); upgrade icons sit under the name and the first pips; "80 Gems" is drawn over the pouch; the featured item name and rarity touch the icon edge
Impact: reads messy and some perks are cut off
Fix: experience-designer build — fix the icon column width (UIAspectRatio 1 plus a fixed Scale X) and start the text at icon right + padding; let Perk wrap 2-3 lines (TextWrapped, taller box); put the Pips row under the name

#6 [MEDIUM]: Crate picture runs under the odds table
Location: HubPanels.CratesPanel.Body.CrateCard_{Wood,Gem}.Picture vs OddsTable; frame 15
Expected: picture column and odds column side by side   Actual: the odds rows cover the right third of the crate art; "Open 100 Gems" wraps to two lines
Impact: the odds stay readable (principle 8 holds) but the card looks broken
Fix: experience-designer build — narrow Picture to its column; widen OpenButton or shorten the label to "100 Gems"

#7 [MEDIUM]: Hub lit at noon, not golden hour
Location: Lighting (ClockTime 14.5 in Edit, 15.8 in play), sky; frames 01-09
Expected: the board's warm, low golden-hour light and long shadows   Actual: high blue sky and flat light; a grey void under the horizon
Impact: the autumn mood from the board is lost; the island edge looks unfinished
Fix: world-builder — set the board's lighting preset (ClockTime about 17.2, warm Ambient/OutdoorAmbient, Atmosphere with warm haze so the void reads as distant sky, not grey) and check what cycles the clock in play

#8 [MEDIUM]: Gold buttons look the same when you cannot afford them
Location: ClassCard_*.BuyButton, UpgradeCard_*.BuyButton, FeaturedCard.BuyButton, CrateCard_*.OpenButton; frames 11, 13, 14 (wallet 0g)
Expected: affordable = bright gold; short = muted with "Need 600g" or the price in a dim style   Actual: every price button bright gold at 0g
Impact: the player taps, hears Deny and learns nothing; the goal chip loses its pull
Fix: luau-scripter — when the balance is below the price, set the button background to slate3 and keep the price label (spec state "short"); restore gold on change

#9 [MEDIUM]: Leaderboard boards and statues hidden by trees; tiny board text
Location: Workspace.Map.LeaderboardRow (outer Backing and podiums) vs Decor trees in front; frame 08b
Expected: three readable boards with statues on podiums   Actual: tree canopies cover the left and right boards' footers and statues; the subtitle ("Duels, last 30 days · Season 10 · ends in 3d") runs to the frame edge; statues are grey blanks
Impact: the "fight for a statue" hook is barely visible from the plaza
Fix: world-builder — move or remove the two trees in front of the outer boards; luau-scripter — larger SurfaceGui text, shorter subtitle ("30 days · ends in 3d")

#10 [MEDIUM]: Stalls have no keepers; the crate stage is small and its sign faces sideways
Location: Workspace.Map.ShopStall, UpgradesStall (empty counters), CrateStage arch sign; frames 03, 04, 06
Expected: per the board, a keeper behind each stall and a crate stage you see from the spine   Actual: empty dark counters; the CRATES sign is edge-on from the walkway; crates are plain small boxes
Impact: principle 5 (alive): the stalls look closed
Fix: world-builder — add the keeper NPC models, turn the CrateStage sign to face the walkway, raise the crate displays; luau-scripter — LeafFall/PortalShimmer/StatueDust placement (none was visible; the portal face is flat pink)

#11 [MEDIUM]: Arena generator labels overlap; the shopkeeper is a placeholder slab
Location: Bed Wars arena generator BillboardGuis ("Iron x3" over "Gold x"); item-shop NPC; frames 18, 19
Expected: one readable label per generator; a friendly keeper   Actual: Iron and Gold billboards drawn over each other; the keeper is a beige/green box; its "ITEM SHOP / PRESS E" overlaps the player's name tag
Impact: resources hard to read at a glance
Fix: luau-scripter — billboard StudsOffset per generator type or MaxDistance plus AlwaysOnTop=false; world-builder — keeper model

#12 [MEDIUM]: "Diamond" generator vs the Emerald HUD icon
Location: arena generator billboard "Diamond x0 next in 1s" vs MatchHud.InfoPanel.Resources.Emerald; frame 18
Expected: one name per resource   Actual: the world says Diamond, the HUD shows an emerald
Impact: confusing resource names
Fix: luau-scripter — align the billboard names with the HUD keys (or add a Diamond resource slot); change "next in 1s" to a small bar or "1s" only

#13 [LOW]: Index shows missing items in full colour
Location: IndexPanel.Body.IndexGrid.IndexCell_* (missing); frame 16
Expected: missing = dark cell, ImageColor3 #14161e silhouette   Actual: all classes coloured, only "Found" vs "Classes hall" tells them apart
Fix: luau-scripter — set ImageColor3 and the cell background on missing cells as in the handoff

#14 [LOW]: Mode cards are mostly empty space; key lines are tiny
Location: ModePicker.Body.ModeCard_*; frame 10
Expected: big mode art, name, status   Actual: small icon top-left, "1-8 players · 0 playing" wraps, "Bots fill in" at about 11 px rendered, half of each card blank
Fix: experience-designer build — icon at 40% card height, status line 16 pt, players on one line ("1-8 · 0 playing")

#15 [LOW]: Wall tiles cut under the roof (off the 3-stud grid)
Location: LockerBooth/IndexLibrary/ShopStall/UpgradesStall walls (14 tall), ClassesHall.WestWall (18 tall is fine; 44 deep is not), LeaderboardRow.Backing (20 wide); see answer (b)
Fix: world-builder — snap heights to 15 (or 12), widths to multiples of 3, and align part positions to the 3-grid

#16 [LOW]: Low-contrast rarity colours on slate
Location: LockerPanel ItemCard_*.Rarity and CratesPanel OddsTable Row_Rare/Row_Epic.Rarity ("Rare" blue, "Epic" purple, "Common" grey)
Fix: experience-designer build — add the 2 px black stroke to the Rarity labels or brighten Rare to #5AA9FF and Epic to #C07BFF

#17 [LOW]: The world class stands show "4500 Gold" in tiny text, unlike the panel's "4,500g"
Location: Workspace.Map.ClassesHall stand signs; frame 02
Fix: luau-scripter — same price formatter (commas, "g") and a larger sign

#18 [LOW]: HUD labels sometimes render in a thin fallback font
Location: HubHud.LeftGrid.*.Label, RightColumn.ShopButton.Label (frames 07, 08 vs 01)
Expected: Press Start with outline every frame   Actual: in two frames the labels show thin and without a stroke, probably while the font face loads
Fix: luau-scripter — ContentProvider:PreloadAsync the font face at client start

PRINCIPLES CHECK:
- 1 World first: PASS — HUD holds wallet, six station shortcuts, one goal and PLAY; every station exists in the world with a sign. RISK from #10 (closed-looking stalls).
- 2 Show, don't tell: RISK — icons render everywhere, but the crate reveal hides the item (#3) and missing Index items are not silhouetted (#13).
- 3 Every action answers back: RISK — panels open and close; the bed break and the crate payoff come through the legacy strip or are not visible (#2, #3); unaffordable buys give no visual state (#8).
- 4 One clear goal: RISK — GoalChip "Play your first match" is clear and badges appear when affordable (Upgrades 2, Index 1, Crates 1 after 1,000g), but the legacy "Press PLAY to pick a game" strip doubles it (#1).
- 5 The fair is alive: RISK — no keepers, no visible leaf/portal FX, noon light, grey void (#7, #10).
- 6 Players' words: RISK — panels are clean ("Bots fill in", "Chance per open", "Gems never expire"); the legacy notices ("1 [BOT] players joined...", "BED DESTRUCTION >") and "Diamond ... next in 1s" are not (#2, #12).
- 7 Phone first: RISK — not seen at 844x390 (no emulation through the MCP); at desktop the legacy sidebar sits mid-right and the old hotbar under PLAY. The build's arithmetic check passed for the new guis only.
- 8 Calm, kind and honest: PASS — odds for all six rarities before Open, pity and refund lines, packs "Coming soon", close buttons as visible as buy buttons, "Test prices" note only in Studio.
- 9 Test hooks never shape the UI: PASS — every element I drove was found by stable Name (PlayButton, CratesPanel.Body.CrateCard_Wood.OpenButton, LockerPanel.Body.Tabs.CapeTab); no visible test text.

HANDOFF:
- none (look)

ISSUES:
- See PUNCH LIST #1-#18. Closed from the build report: #2 (the tint is verified by eye) and #1 (atlas uploaded; icons render).

WAITING ON AIDEN:
- None

READY FOR REVIEW
