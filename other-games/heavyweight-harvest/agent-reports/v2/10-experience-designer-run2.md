=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 1, build step 3a, run 2 of 2 (the world GUIs)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/10-experience-designer-run2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md (C1 "Plot invitations and signs" and "Stall cards", C2 repaints, B5, B12 Text)
Mode: build

SUMMARY: All the world signs are now painted in A's look with architecture-v2's exact Names: 24 plot signs (18 painted wood with coin and price, 6 brass pass signs with no Robux price), 6 gate signs (+SubLabel), the scale display (+KindLabel), the Records Board, the stall sign and 7 crate labels. GardenService's own lookups find every Name it writes (0 problems in 1,358 checks). The display and the owner's ScaleCount overlay now share one 50 pps layout, so the weight is 2 studs tall. Studio's 3D viewport did not render during this run, so no eye has seen these in-engine; offline mocks of the read-back geometry stand in.

BUILT:
- ScreenGuis: none (world GUIs only)   Elements: 402 GuiObjects in 42 SurfaceGuis (40 in Workspace + 2 templates); 150 script-facing labels and images   FX templates: 0   Templates edited: ReplicatedStorage.Assets.Ui.ScaleCount (PixelsPerStud 64 → 50, the display's layout), ReplicatedStorage.Assets.Ui.CrateGui (rebuilt: Tag and Picture each held by a UIAspectRatioConstraint "Aspect")
- Mobile check: 844x390 issues 2, 1920x1080 issues 0, passes 2   Console clean: yes
  - Method: no ScreenGui was added, so the top-band and jump-zone check does not apply. Instead I measured on-screen text height for each world GUI from the camera that sees it (vertical FOV 70°, cap heights from Roblox's measured font metrics).
  - Phone, 844x390:
    - stall sign from the CustomerMark camera (16 studs): caps 16.5 px
    - counter-crate pictures (17 studs): 17.5 px
    - display from WeighCameraMark (34 studs): weight caps 11.8 px; name and kind 3-5 px, carried by the owner's CardBanner
    - display from the B4 pose (62 studs, D 8): weight 6.5 px (issue #3)
    - next-plot sign from the arrival camera (24 studs): title 8.2 px, price digits 5.5 px (issue #4); 13 px at 10 studs
    - gate sign from the path (32 studs): 4.5 px; readable from about 15 studs
    - board rows from the plaza (25 studs): 3.8 px, a read-up-close board
  - Desktop, 1920x1080: weight 32.6 px, price digits 15.3 px, owner name 12.4 px, board rows 10.6 px.
  - Passes: two design passes on the mock before building. The gate sign went from 800x200 with end pictures to 640x160 without them. The display went from 896x384 to 700x300 once Studio showed that TextSize caps at 100.
- What was built, by Name:
  - PriceSign.SignGui (24): Title, PriceLabel, CoinIcon, Picture (Portraits.Items.Pass_ExtraSlot) and Glow (hidden gold border), all direct children, plus decorative Board, Nail1..4, PanelShadow and Panel. Canvas 512 x 192 at 64 pps; Face Front kept from world-builder. Slot 5 is the brass sign: CoinIcon hidden, PriceLabel "+1 Patch Slot".
  - OwnerSign.SignGui (6): OwnerLabel (kept) and SubLabel inside a Words holder with a UIListLayout. The name re-centres when the server hides SubLabel, and OwnerLabel grows to two lines for long names (AutomaticSize Y). Canvas 640 x 160 at 80 pps.
  - ScaleDisplay.DisplayGui: NameLabel, KindLabel (new; wraps to two lines for the idle "name · kind" line) and WeightLabel; decorative Board and Trim. Canvas 700 x 300 at 50 pps; LightInfluence 0.
  - BoardGui: Title, Row1..Row3 (rows wrap to two lines), a red title band with two gold rosettes, and paper row strips. v1's TitleRule is gone.
  - StallSign.SignGui: StallLabel, on a red band with seed bags at both ends.
  - CrateGui copies: on Crate1..4 with Face Back (the plaza side) and on CartCrate1..3 with Face Right (the plaza side at CartStop).
- Lighting: painted signs use LightInfluence 0.2 and Brightness 1.05; the display and ScaleCount 0 and 1 (a lit scoreboard); crates 0.3 and 1.1.
- Samples: Edit text equals what GardenService writes ("New plot" over "300 coins", "3,000 coins", "50,000 coins" or "+1 Patch Slot"; "Free patch" over "for the next grower"; "Seed Stall"; "Fair Records"). The display holds a weigh-in sample ("PumpkinPal", "Golden Lumina", "1,980 lbs") that the server's idle record replaces at init.
- Verification:
  - `ui/v2-r2-99-verify.luau` (read-only, run twice, the second time at the end): 42 GUIs, 402 elements, 1,358 checks, 0 problems. It checks that:
    - every Name GardenService writes resolves through its own lookup (recursive FindFirstChild plus TextLabel), and exists once;
    - the five PriceSign Names are direct children of the right classes, Glow is hidden, and CoinIcon is hidden only on slot 5;
    - every element has one modifier per type, no TextScaled, TextSize 38-100 and a fitting sample;
    - there is no TextBox.
  - A compact read-back of six GUIs matched the design rects to the pixel.
  - Worst-case text, measured in Studio:
    - KindLabel "SuperLongDisplayName · Jack-o'-Lantern Atlantic Giant" fits in 2 lines (627 x 80).
    - WeightLabel "123,456 lbs" at 100 is 510 px of 660.
    - A long owner name grows OwnerLabel to 116 px and re-centres it, with SubLabel hidden and the viewport not rendering.
    - The longest board row fits in 2 lines (573 x 80).
  - All 11 image ids are Portraits ids under content/assets.json "verified".
- Captures:
  - The Studio viewport stopped rendering: Edit RenderStepped 0/s, Heartbeat 60. screen_capture timed out 7 times, including the retries this task asked for: the display from WeighCameraMark (twice), the stall from the customer side, and Patch1's signs from the gate.
  - No eye has seen the world GUIs in-engine.
  - Stand-in: 5 offline mocks in `reports/v2/10-build-captures/`, rendered by headless Edge from the same geometry. They use Luckiest Guy, and Nunito Black at Roblox's measured 1.364 line-height ratio, with the uploaded portrait PNGs. They show layout, colour, type and pictures; engine lighting is not shown.
- Changes from what run 1 promised (handoff section 11; no Name changed):
  1. Gate signs now use the broad face as an interim (Back on patches 1, 2, 4, 5; Front on 3 and 6) at 80 pps. v1 drew them on the plank's 1 x 2 end face, so the live game shows a clipped "Welcome".
  2. DisplayGui and ScaleCount moved to 50 pps with sizes 38/40/100, superseding run 1's 44/50/100 at 64 pps. The overlay and the server display now match, so the 3.0 s hand-over does not jump.
  3. The Glow pulse property is defined: BackgroundTransparency 0 ↔ 0.45. PlotSparkle sits at local (0, 0, -0.6) on the sign.
  4. The unlock lift has a fade recipe, because a SurfaceGui has no group transparency.
  5. The crate hop moves Picture.Position, not Size, because the aspect constraint holds the size.
- Files (absolute):
  - this report: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\10-experience-designer-run2.md
  - handoff (section 11 appended): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\09-experience-handoff.md
  - rebuild chunks (idempotent): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\ui\v2-r2-01-price-signs.luau, v2-r2-02-owner-signs.luau, v2-r2-03-scale-display.luau, v2-r2-04-board-and-stall.luau, v2-r2-05-crates.luau, v2-r2-99-verify.luau (read-only)
  - mocks: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\10-build-captures\mock-01-price-signs.png, mock-02-price-signs-glow-on.png, mock-03-owner-signs.png, mock-04-scale-display.png, mock-05-board-stall-crates.png
- Not touched: scripts, StarterGui, StarterPlayer, every part's geometry, colour and size, and Lighting. No play session was started, and nothing was saved or published. The CoreGui preview frame I used was destroyed; no temporary instance remains.
- Rollback:
  - Nothing is saved, so closing Studio without saving, or restoring published v39, undoes this run.
  - Instance by instance: each SurfaceGui's children were replaced. v1's contents are in world/04-patches.luau (PriceLabel "Unlock 🟡" plus Glow with GlowStroke; OwnerLabel "Welcome 🌱" with Face Right/Left at 100 pps) and in the hub chunks (DisplayGui at 64 pps with NameLabel and WeightLabel; BoardGui Title, TitleRule and Row1-3; StallLabel "SEEDS 🌱").

SPEC: T-Interactive/games/giant-pumpkin/reports/v2/03-experience-spec.md (input, unchanged)

PRINCIPLES CHECK:
- 1 World first: PASS — what a player needs about plots, owners, records, the stall and the restock is painted on the world itself: the next plot's sign, the gate sign, the scale display, the board, the stall sign and the crate labels. Nothing new opens a panel.
- 2 Show, don't tell: PASS — the plot picture and coin on every next-plot sign; the brass pass sign with the plot picture; crop portraits on all 7 crates; seed bags on the stall sign; gold rosettes on the board. Free patches carry "Free patch / for the next grower".
- 3 Every action answers back: RISK — these are static world GUIs. The answers (glow breathing, PlotSparkle, the unlock lift, the crate hop) are specified in handoff section 11 for luau-scripter, and none has been seen running.
- 4 One clear goal: PASS — only the next plot's sign shows a price (server rule) and it glows only when affordable. No sign carries instruction text.
- 5 The fair is alive: RISK — painted signs and labelled crates replace v1's plain text. The free-patch sign is readable for the first time, but only as an interim; the patch 2 and 5 signs are edge-on from the plaza until world-builder turns the planks (issue #1). Nothing seen in-engine (issue #2).
- 6 Players' words: PASS — "New plot", "300 coins", "+1 Patch Slot", "Free patch", "for the next grower", "Seed Stall", "Fair Records", "1,980 lbs". No seconds, slot numbers, percentages or config names.
- 7 Phone first: RISK — the stall sign (16.5 px caps) and crate pictures (17.5 px) read at 844x390, and so does the weight from WeighCameraMark (11.8 px). The weight falls to 6.5 px from the B4 pull-back pose (issue #3), and plot-sign prices are 5.5 px from the gate (issue #4); the bubble and goal chip carry prices on screen.
- 8 Calm, kind and honest: PASS — no Robux price on any world sign; the brass sign says what it grants ("+1 Patch Slot", the pass displayName) with its picture. No timers, wheels or reels. The glow breathes on a 2.2 s cycle, far under 3 flashes a second.
- 9 Test hooks never shape the UI: PASS — every server-written Name is unchanged and verified through GardenService's own lookup; no visible text is a hook. Client state for these GUIs is limited to Visible, transparency, Image and Enabled, as listed in handoff section 11.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/09-experience-handoff.md section 11 (build): 150 elements, 3 moments, 3 open questions
- PriceSign.SignGui.Glow <- own next bought slot k (2-4) and Coins >= SlotPrices[k] (PatchView) : Visible, then BackgroundTransparency 0 ↔ 0.45 breathing; hidden when unaffordable; slot 5 never | motion float | sound none | fx PlotSparkle (on, Attachment at local (0, 0, -0.6))
- PriceSign (local copy) <- SlotUnlocked (a = slot) : the copy lifts 3 studs over 0.4 s while it and every descendant fade to 1, then it is destroyed | motion leave | sound Unlock (+ Sparkle at 0.2 s) | fx PlotSparkle (burst 20)
- PriceSign slot 5 (brass) <- tap on the sign : opens the satchel on Treats; CoinIcon stays hidden | motion settle | sound UiOpen | fx none
- OwnerSign.SignGui.Words.{OwnerLabel, SubLabel} <- GardenService take/release : SubLabel hidden when owned, list re-centres, long names wrap | motion none | sound none | fx none
- ScaleDisplay.DisplayGui.{NameLabel, KindLabel, WeightLabel} <- GardenService show and idle; the owner's Assets.Ui.ScaleCount covers it with the same layout from 0.9 to 3.0 s | motion count (ScaleCount.WeightLabel) | sound WeighTick | fx none
- RecordsBoard.BoardFace.BoardGui.{Title, Row1..Row3}, SeedStall.StallSign.SignGui.StallLabel <- GardenService : static server text | motion none | sound none | fx none
- CrateGui.Picture ×7 <- Stock_* rarest first (Stall) and the cart load (SeedCart) : crop portrait, CrateGui.Enabled false with no crop, hop Picture.Position Y 0.5 → 0.44 → 0.5 on restock | motion pop | sound Restock | fx CartDust (cart wheels)

ISSUES:
- #1 [MEDIUM]: The gate-sign plank faces along the path, so v1 drew it on its 1 x 2 end
  Location: Workspace.Map.Patches.Patch1-6.Gate.OwnerSign (8 x 2 x 1, Orientation 0, 0, 0) and its SignGui
  Expected: the 8 x 2 face looks out of the gate at the path and the plaza (the board's "signed patch")   Actual: the plank runs along X through the gate arch (which runs along Z). v1's SignGui sat on the 1 x 2 end face (canvas 100 x 200), so the live game shows a clipped "Welcome". This run's interim face is the broad side toward the plaza (Back on 1, 2, 4, 5; Front on 3, 6), readable along the paths; patches 2 and 5 are edge-on from the plaza.
  Impact: from the plaza, the two nearest patches' "Free patch" / "<name>'s Patch" signs read edge-on, so a quiet server looks less looked-after than designed
  Fix: world-builder — set Orientation (0, 90, 0) on the six OwnerSign parts (positions kept; the plank then fits under the arch between the posts), then SignGui.Face = Back on patches 1-3 and Front on 4-6; the content needs no change (canvas stays 640 x 160)
- #2 [MEDIUM]: No engine capture of the world GUIs exists
  Location: Studio viewport (screen_capture), place 94361761899405
  Expected: a look at the signs, the display from WeighCameraMark and the stall   Actual: Edit RenderStepped 0/s (Heartbeat 60). screen_capture timed out 7 times; earlier the 3D viewport drew white (world-builder #11).
  Impact: unseen in-engine: the light on the signs (LightInfluence 0.2), the glow border, the 🎃 glyph, and any z-fighting on the crate faces
  Fix: Game Master — once Studio renders (Aiden brings the window forward; no computer-use), capture:
    - the display from (0, 14, -8) toward (0, 18, 25.5)
    - Patch1's signs from (-38, 8, -42) toward (-50, 3.5, -26)
    - the stall from (0, 7, -4) toward (0, 7.5, -15)
    - a gate from WestPath
    Then experience-designer looks at them in look mode.
- #3 [MEDIUM]: The weigh-in camera pull-back roughly halves the display's legibility on phones
  Location: Balance WeighIn.CameraBaseStuds (16) and WeighIn.CameraPerDiameterStuds (1.5); Workspace.Map.Hub.WeighStage.WeighCameraMark
  Expected: the count-up weight readable at 844x390 in the title moment   Actual: WeightLabel caps 11.8 px from the mark, 6.5 px from the B4 pose (D 8, 62 studs)
  Impact: on a phone the number the moment celebrates is small; the CardBanner carries the name and kind, but not the count
  Fix: architect / luau-scripter — adopt world-builder issue #1's values (CameraBaseStuds 0, CameraPerDiameterStuds ≤ 0.5). The display text is already at its largest (TextSize cap 100 at 50 pps).
- #4 [LOW]: Price digits on the next-plot sign are small on a phone from the gate
  Location: Workspace.Map.Patches.PatchN.SlotK.PriceSign (8 x 3 studs), SignGui.PriceLabel (Nunito Heavy 58)
  Expected: readable at 844x390   Actual: about 5.5 px from the arrival camera (24 studs), 13 px from 10 studs; 15 px on 1920x1080
  Impact: from the gate a phone player reads "New plot", the plot picture and the glow, and reads the price up close. The bubble's NewPlotButton and the Plot goal chip show it on screen.
  Fix: architect — accept, or world-builder — enlarge the price signs to about 10 x 4 studs (experience-designer then raises the text sizes)
- #5 [LOW]: The 🎃 in two server texts has not been seen rendered
  Location: Content.Text.DisplayIdleEmpty (DisplayGui.KindLabel, Luckiest Guy) and Content.Text.BoardEmptyRow (BoardGui.Row1-3, Nunito)
  Expected: a glyph that draws   Actual: U+1F383 is an old emoji (allowed by B12) and TextBounds count it, but no capture shows it
  Impact: a box in place of the pumpkin if the emoji fallback fails in these faces
  Fix: Game Master — check it in the first capture; if it draws a box, luau-scripter drops the glyph from the two Text rows
- #6 [LOW]: Cart crate pictures show on one side only
  Location: Workspace.Map.FairPaths.SeedCart.CartCrate1-3.CrateGui (Face Right)
  Expected: crop pictures visible as the cart passes   Actual: one CrateGui per crate (the C1 Name). It faces the plaza at CartStop and the hub side on WestPath, so players in the west patches see bare crate backs.
  Impact: patch players see plain crates roll past their gates
  Fix: architect — accept, or add a second named SurfaceGui (e.g. CrateGuiBack, Face Left) that SeedCart fills the same way

WAITING ON AIDEN:
- studio_ui: Studio's 3D viewport stopped rendering during this run (Edit RenderStepped 0/s; every screen_capture timed out), so nobody has looked at the repainted signs in-engine. When convenient, bring the Studio window to the front and keep the display awake, so the Game Master can take the captures in issue #2. No computer-use is requested.

READY FOR REVIEW
