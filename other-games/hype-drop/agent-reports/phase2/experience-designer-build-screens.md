=== EXPERIENCE REPORT ===
Run: HYPE DROP revision 3.1 template fixes (F2, screen GUIs)
Studio: e7d8fe4e-4e6b-4213-ab9d-e5a49056a49b (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase2/experience-designer-build-screens.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2) + T-Interactive/games/drop/reports/06-roblox-architect-rev3-production-plan.md (revision 3) + T-Interactive/games/drop/reports/09-roblox-architect-rev3.1-fit.md (revision 3.1; FD4 is this run's brief)
Mode: build

SUMMARY: All 8 screen SurfaceGuis (4 LED Wall PanelGuis, 4 Jumbotron JumboGuis) now match FD4, and every template matches its preview exactly. The LED Wall shows 12 cyan bars in a centre-high idle arch. The Jumbotron shows a 232 px face disc in a 16 px glow ring, the DJ's name and a big combo. All text is "" until StageFx fills it. One forced deviation: the engine caps TextSize at 100, so Combo uses TextSize 100 with a UIScale of 1.5. That renders FD4's exact 297x194 box with 150 px text. The TextBounds checks pass. No eye saw the screens: both Edit captures came back white.

SPEC: none (the brief is report 09 FD4; T-Interactive/games/drop/experience-spec.md is unchanged)

BUILT:
- ScreenGuis: none (this run builds 8 SurfaceGuis inside templates, listed below)   Elements: 92 created (4 x 14 under PanelGui, 4 x 9 under JumboGui); the 8 SurfaceGuis kept and re-set in place   FX templates: 0   Templates edited: ServerStorage.Templates.Gear.ledpanels, ServerStorage.Templates.Gear.jumbotrons, ReplicatedStorage.Assets.GearPreview.ledpanels, ReplicatedStorage.Assets.GearPreview.jumbotrons (only their ScreenL/ScreenR SurfaceGui subtrees; no part, frame or other template touched)
- Mobile check: n/a, because no ScreenGui was built. These are world screens, so I re-derived readability from FD4's camera table using the built sizes: 844x390 issues 0 new (DisplayName is about 5 pt on phones, which FD4 accepts), 1920x1080 issues 0, passes 1.   Console clean: yes. No error or warning came from this run's chunks. The log's "Asset content representation is being generated/pending moderation" and "Asset 123480233606534 is not allowed to be forked" lines match world-builder's EditableMesh reads (report world-builder-sockets.md).
- Read-back settings, identical on all 8:
  - Face Back, SizingMode PixelsPerStud, PixelsPerStud 100.
  - LightInfluence 0, Brightness 1.2, AlwaysOnTop false, ZIndexBehavior Sibling, ClipsDescendants true.
  - Enabled true, Active false, MaxDistance 0, ZOffset 0.
  - Canvas measured on the clone: 340x644 (PanelGui), 338x578 (JumboGui). CanvasSize holds the same values (PixelsPerStud ignores it).
- The 8, with their child trees:
  - ServerStorage.Templates.Gear.ledpanels.ScreenL.PanelGui: 14 descendants = Backlight, Eq > Bar01..Bar12
  - ServerStorage.Templates.Gear.ledpanels.ScreenR.PanelGui: same 14
  - ReplicatedStorage.Assets.GearPreview.ledpanels.ScreenL.PanelGui: same 14
  - ReplicatedStorage.Assets.GearPreview.ledpanels.ScreenR.PanelGui: same 14
  - ServerStorage.Templates.Gear.jumbotrons.ScreenL.JumboGui: 9 descendants = Backlight, Safe > Headshot (> DiscCorner, SquareAspect, GlowRing), DisplayName, Combo (> ComboScale)
  - ServerStorage.Templates.Gear.jumbotrons.ScreenR.JumboGui: same 9
  - ReplicatedStorage.Assets.GearPreview.jumbotrons.ScreenL.JumboGui: same 9
  - ReplicatedStorage.Assets.GearPreview.jumbotrons.ScreenR.JumboGui: same 9
- PanelGui tree:
  - Backlight: Frame (1,0,1,0), #0B0716, ZIndex 0.
  - Eq: Frame at (0.06,0,0.03,0), size (0.88,0,0.94,0), transparent, ZIndex 1.
  - Bar k: Frame, AnchorPoint (0,1), Position (0.085714 x (k-1),0,1,0), Size (0.057143,0,h_k,0), #2EF2FF flat, ZIndex 2.
  - Idle h_k = 0.30 0.42 0.55 0.66 0.78 0.88 0.88 0.78 0.66 0.55 0.42 0.30.
- JumboGui tree:
  - Backlight: Frame (1,1), #0B0716, ZIndex 0.
  - Safe: Frame at (0.06,0,0.08,0), size (0.88,0,0.885,0), transparent, ZIndex 1.
  - Headshot: ImageLabel, AnchorPoint (0.5,0), Position (0.5,0,0,0), Size (0.78,0,0.4535,0), #1E1236, Image "", ScaleType Crop, ZIndex 2.
    - DiscCorner: UICorner (0.5,0).
    - SquareAspect: UIAspectRatioConstraint 1.
    - GlowRing: UIStroke, Border, Thickness 16, #FF3DA8, BorderStrokePosition Outer.
  - DisplayName: TextLabel at (0,0,0.485,0), size (1,0,0.12,0). Sarpanch Bold (Ui.FontLabels), TextSize 52, #F2EEFF, TextTruncate AtEnd, centred, Text "", ZIndex 2.
  - Combo: TextLabel, AnchorPoint (0.5,0.5), Position (0.5,0,0.81,0), Size (0.666667,0,0.253333,0). Michroma (Ui.FontNumbers), TextSize 100, #F2EEFF, centred, Text "", ZIndex 2.
    - ComboScale: UIScale 1.5.
  - Both labels: transparent, TextScaled false, TextWrapped false, RichText false, AutoLocalize false.
  - Every Frame and the Headshot: BorderSizePixel 0.
- Identity and contract: a property signature over every descendant is equal across the 4 copies of each kind (template = preview, ScreenL = ScreenR). The checks found 0 fails:
  - RB13 Sockets names present in both models;
  - RB14 checks pass;
  - no Script, TextBox or button;
  - every GuiObject Active false and every text "";
  - no duplicate modifier or name.
- Additions beyond FD4's text, listed for veto (handoff section 1):
  - BorderSizePixel 0 everywhere and transparent label backgrounds;
  - ZIndex 2 on DisplayName and Combo;
  - RichText false and AutoLocalize false on both labels;
  - modifier names DiscCorner, SquareAspect and ComboScale.
- TextBounds check, on a preview clone in Workspace with both fonts confirmed loaded:
  - Combo "x4": TextBounds 189.6 x 149.6, within 297 x 194 (box measured 297.44 x 194.38). It fits; no step-down needed.
  - Combo "x1", "x2", "x3": 184.8 x 149.6.
  - DisplayName, 20 x "W": full width 832 px. In the label: TextBounds 282.4 x 52, TextFits false, one line inside the 297.44 x 61.38 box (six W's plus the ellipsis). It truncates cleanly.
  - DisplayName "LunaBeats": 209.6 x 52, fits.
  - The clone was deleted; Workspace holds no XD_ instance.
- Final TextSize values: DisplayName 52. Combo 100 (the engine maximum) x ComboScale 1.5 = 150 rendered. Headroom: ComboScale can rise to about 1.9 before "x4" reaches the box height.
- Safe insets (canvas px, measured):
  - PanelGui Eq: x 20.4..319.6, y 19.3..624.7.
  - JumboGui Safe: x 20.3..317.7, y 46.2..557.8. Headshot disc y 46.2..278.2, DisplayName y 294.3..355.7, Combo y 363.4..557.8.
  - Only Backlight touches the canvas edge.
  - The GlowRing's top 16 px sit in the jumbo top band, centred at x 106..232, away from the corner brackets. This follows from FD4; check it in Phase 0.
- Capture: two attempts came back white, showing only the view cube.
  - ScreenCapture_F2_screens: C:\Users\aiden\.claude\projects\C--Users-aiden-LifeIsRoblox\9dbf6ae9-463f-44e0-82b4-8f1b09a80f0d\tool-results\mcp-Roblox_Studio-blob-1792723051390-otuyne.jpg
  - ScreenCapture_F2_screens_retry: C:\Users\aiden\.claude\projects\C--Users-aiden-LifeIsRoblox\9dbf6ae9-463f-44e0-82b4-8f1b09a80f0d\tool-results\mcp-Roblox_Studio-blob-1792723082189-2829k4.jpg
  - The retry held the camera on the shot for 22 rendered frames first. Studio was rendering at 15 frames/s (viewport 1210x824), and Lighting was normal (ClockTime 14.5, Brightness 3, ExposureCompensation 0). The white frame is the display state. No eye saw the screens.
  - Intended frame, camera (0,704,7) looking at (0,704,0), clones at y 700, both on a #1E1236 backdrop:
    - the LED ScreenR showing its idle cyan arch on night ink;
    - next to it, the Jumbotron ScreenL with a sample headshot (Roblox's own account, user 1, via rbxthumb, clone only) in a cyan ring, "LunaBeats", and "x4" in #FF3DA8.
- Studio state:
  - Edit, no play session started, nothing saved or published.
  - Edit camera returned to Custom at its prior position (my captures had left it Scriptable).
  - Touched only the 8 SurfaceGuis and the temporary clone. No check read any other template.

PRINCIPLES CHECK:
- 1 World first: PASS — the DJ's face, name, combo and the beat live on stage screens in the world; nothing here opens a panel.
- 2 Show, don't tell: PASS — the beat shows as moving bars and ownership as a face disc in the booth's glow colour. The tier shows as two characters in its tier colour. There is no explanatory text.
- 3 Every action answers back: RISK — these screens are where combo and drop actions answer back (bar burst, gold flash, tier colour). But StageFx (F5) does not exist yet, so nothing moves or changes until Phase 0.
- 4 One clear goal: PASS — the screens carry no goal or instruction text; the goal stays in the HUD's GoalChip.
- 5 The fair is alive: PASS — an idle screen is a lit centre-high arch on night ink, and the Jumbotron an empty purple disc in its ring, never a dead black panel. Far booths and Gaps hold that silhouette (RB10).
- 6 Players' words: PASS — only "x1".."x4" and the owner's Roblox display name appear. The templates hold "", so the "DJ NAME" and "COMBO x0" placeholders are gone.
- 7 Phone first: RISK — the Combo line is 14.7 pt at the spec camera (13.1 pt at the tune start), and its glyphs are smaller than that line. DisplayName is about 5 pt on phones, which FD4 accepts. No eye has seen the screens yet.
- 8 Calm, kind and honest: PASS — no prices, countdowns, odds or reels. Brightness and bar-colour changes go through the flash governor (3 Hz cap). The face disc is friendly.
- 9 Test hooks never shape the UI: PASS — every hook is a stable Name (the RB13 Sockets, plus ComboScale, DiscCorner and SquareAspect). Visible text is never a hook and stays "" in the templates.

HANDOFF:
- T-Interactive/games/drop/reports/phase2/experience-designer-screens-handoff.md (build): 25 named elements (15 per PanelGui, 10 per JumboGui), 7 moments, 3 open questions; it also holds the rebuild recipe (section 8)
- PanelGui.Eq.Bar01..Bar12 <- beat k (music clock, TrackIndex) : Size.Y.Scale = 12 draws from Random.new(TrackIndex x 100000 + k) in Fx.EqMinHeight..Fx.EqMaxHeight (floor Fx.EqDropMinHeight inside that booth's drop). The same draws go to every booth and both screens. Every other beat when bpm >= Motion.BeatHalveFromBpm, and under Reduced Motion | motion snap | sound none | fx none
- PanelGui.Eq.Bar01..Bar12 <- that booth's drop downbeat : centre-out to Fx.EqMaxHeight in 6 pair steps (06/07 .. 01/12) over Fx.EqBurstBeats. Colour goes to Content.Palette[Fx.EqBurstColor] once and back to [Fx.EqColor] at the next beat (flash governor) | motion step snaps; under Reduced Motion, Motion.Settle colour cross-fade | sound none | fx none
- PanelGui.Eq.Bar01..Bar12 <- Gap, outside the quality radius, or Low : hold the authored idle heights, read from the template at clone | motion none | sound none | fx none
- PanelGui.Brightness, JumboGui.Brightness <- hush : Fx.ScreenBrightness x Hush.LightFraction, restored at the downbeat (flash governor) | motion with the booth lights (Hush.DimSeconds) | sound none | fx none
- JumboGui.Safe.DisplayName <- booth OwnerUserId : Text = the owner's DisplayName, or "" (on change only) | motion none | sound none | fx none
- JumboGui.Safe.Headshot <- booth OwnerUserId : Image "" first, then GetUserThumbnailAsync(HeadShot, Enum.ThumbnailSize[Ui.JumboHeadshotSize]), in a pcall and cached. On failure the empty disc stays | motion none | sound none | fx none
- JumboGui.Safe.Headshot.GlowRing <- booth Glow : Color = Content.Glows hex (on change only) | motion none | sound none | fx none
- JumboGui.Safe.Combo <- booth Combo : Text and TextColor3 = Content.ComboTiers[RhythmMath.comboTier(Combo)] label and hex, only when the tier changes. Never write Position, Size or ComboScale | motion none (open question: a pop through ComboScale) | sound none | fx none
- PanelGui.Enabled, JumboGui.Enabled <- HoloShop hologram and Taste clones : false before parenting (RB16, F4) | motion none | sound none | fx none

ISSUES:
#1 [MEDIUM]: FD4's Combo TextSize 150 is above the engine maximum
Location: ServerStorage.Templates.Gear.jumbotrons.ScreenL/ScreenR.JumboGui.Safe.Combo and its two ReplicatedStorage.Assets.GearPreview copies
Expected: TextSize 150 at Position (0,0,0.62,0), Size (1,0,0.38,0)   Actual: Roblox clamps TextLabel.TextSize to 100 (I set 150; it read back 100). Built instead: TextSize 100 plus UIScale ComboScale 1.5, AnchorPoint (0.5,0.5), Position (0.5,0,0.81,0), Size (0.666667,0,0.253333,0). It renders FD4's exact box (297.44 x 194.38 at canvas x 20.3, y 363.4) with a 150 px text line.
Impact: At plain TextSize 100 the combo would read a third smaller on phones: about a 9.8 pt line at the booth camera instead of 14.7. With ComboScale the player gets FD4's size, but the spec text no longer describes the build. Anyone who restores FD4's literal Position and Size while ComboScale stays pushes "x4" right and down out of its box.
Fix: architect — fold the build into FD4, RB14 and walkthrough step 15 (the values above; walkthrough: "Combo TextSize 100 with ComboScale 1.5"). Or choose plain 100: delete ComboScale, then set AnchorPoint (0,0), Position (0,0,0.62,0), Size (1,0,0.38,0). luau-scripter: never write Combo.Position or Combo.Size, and never add a second UIScale.

#2 [LOW]: No eye has seen the rebuilt screens
Location: Edit-mode screen_capture ScreenCapture_F2_screens and ScreenCapture_F2_screens_retry
Expected: one capture of a LED screen and a Jumbotron screen with sample text   Actual: both captures white (view cube only), although Studio rendered at 15 frames/s (viewport 1210x824) with normal Lighting
Impact: the colours, the ring and the real glyph size are verified by numbers only
Fix: experience-designer — run look mode on the Phase 0 play-session captures (booth CameraPoint at 844x390 and 16:9). Check the combo glyph size (ComboScale can go to about 1.9), the ring's top against the chrome brackets, and the bars against the bezel corners.

#3 [LOW]: The screen fonts stream in, so the first draw and early TextBounds use a fallback font
Location: JumboGui.Safe.DisplayName (Sarpanch Bold) and JumboGui.Safe.Combo (Michroma), all 8 copies
Expected: the real families at first draw   Actual: on the Edit clone the labels first measured a fallback font: "x4" was 76 px wide at TextSize 100, the same as GothamSSm and Sarpanch Regular. TextService:GetTextBoundsAsync waited for Michroma (127.2 px), and after that call the labels matched it.
Impact: for a moment the Jumbotrons show the wrong typeface, and a test that reads TextBounds before the fonts load gets fallback numbers
Fix: luau-scripter — in StageFx, preload both families once at start with TextService:GetTextBoundsAsync (in a pcall) before the first screen write. On failure, set the clone's FontFace to Font.new(Ui.FontFallback, same weight). Tests measure only after that preload.

WAITING ON AIDEN:
- studio_ui: Save the "music game" place after review. The 8 rebuilt screen SurfaceGuis exist only in the open Studio session, and the MCP cannot save. If the session is lost, the rebuild recipe is in the handoff (section 8).

READY FOR REVIEW
