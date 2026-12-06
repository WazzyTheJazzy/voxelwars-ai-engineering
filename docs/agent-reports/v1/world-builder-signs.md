=== WORLD BUILT ===
Cycle: voxelwars v1, cartoon UI round, world signs only
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-signs.md
Task: 10 map SignGuis to LuckiestGuy, white, black UIStroke; CRATES to CHESTS

BUILD TYPE: detail
LIGHTING: skipped (not this task)

CHANGED (all verified by read-back, 0 bad):
- 10 SignGui.SignText labels (they were GothamBlack, not GothamSSm): FontFace LuckiestGuy, white, upper case, TextStrokeTransparency 1, UIStroke "SignStroke" black, Round joins.
  Thickness: 3.5 at 90 px text (8 signs), 3.0 for FASTEST DUELS WIN (80 px), 2.5 for TRAINING YARD (50 px).
- LuckiestGuy is wider than GothamBlack: FASTEST DUELS WIN 90 -> 80 px and TRAINING YARD 70 -> 50 px so they fit the face (88% rule). Others unchanged.
- CrateSign: CRATES -> CHESTS.
- CrateStage.PromptAnchor.StationPrompt.ActionText: "Open Crates" -> "Open Chests" (world prompt label, not script-owned).

NOT TOUCHED: instance Names (CrateStage, CrateSign, PromptAnchor), Station = "Crates" attribute, tags, geometry, scripts, BoardGui boards (created at runtime by LeaderboardService, none in Edit), name tags.

ISSUES:
#1 [LOW]: UI text still says crate outside the map (not mine)
Location: StarterGui.HubHud.RightColumn.CratesButton.Label ("Crates"), HubPanels.CratesPanel (title CRATES, "Wood Crate", "Gem Crate", "not in this crate"), IndexPanel/LockerPanel "Where"/"State" strings, mirrored in ServerStorage.UIBackup_Pixel
Fix: ui-designer / luau-scripter - rename strings to chests if wanted

Replay chunk: T-Interactive/games/voxelwars/world/39_signs_cartoon.luau (README updated)
Capture: T-Interactive/games/voxelwars/art/look-ui-art/rollout-signs.jpg (Edit viewport, UPGRADES and CHESTS signs; the first capture was a stale texture still reading CRATES, the second shows CHESTS)
No play session, no Save or Publish, no new assets.

ROLLBACK: set the 10 labels back to FontFace GothamBlack (Font.fromEnum(Enum.Font.GothamBlack)), TextStrokeTransparency 0.4, TextSize 90 (YardSign 70), destroy each SignStroke, CrateSign text "CRATES", prompt ActionText "Open Crates".

WAITING ON AIDEN:
- None

READY FOR REVIEW
