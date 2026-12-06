# HYPE DROP: screen GUIs handoff (F2), PanelGui and JumboGui

- **From:** experience-designer (build mode), 2026-10-22.
- **To:** luau-scripter (StageFx F5, HoloShop F4, Main F11), roblox-playtester (walkthrough step 15), world-builder (6a re-run).
- **Run:** HYPE DROP revision 3.1 template fixes (F2, screen GUIs).
- **Studio:** e7d8fe4e-4e6b-4213-ab9d-e5a49056a49b (place "music game", placeId 106505494394351).
- **Brief:** report 09 FD4 (built here). Also RB10 (drivers, restated below), RB13 (Sockets), RB14 (boot asserts), RB16 (HoloShop turns GUIs off), E7 (flash governor).
- **Look:** Afterglow (Aiden's pick, 2026-10-21): neon on night ink, a cyan equaliser, a glow ring in the booth's colour, chrome-white type.
- **Status:**
  - Built in the open Studio session and **not saved**; Aiden saves the place (gate `studio_ui`).
  - No script drives these screens yet: `script_grep` finds no script naming `PanelGui`, `JumboGui` or `FontLabels`. StageFx arrives in Phase 0.

## 1. What is in the templates now

**Where.** The 8 SurfaceGuis are:
- `ServerStorage.Templates.Gear.ledpanels.ScreenL/ScreenR.PanelGui`;
- `ServerStorage.Templates.Gear.jumbotrons.ScreenL/ScreenR.JumboGui`;
- the same four under `ReplicatedStorage.Assets.GearPreview`.

A property signature over every descendant compared equal across the four copies of each kind (template = preview, ScreenL = ScreenR). The contract checks found 0 fails.

**SurfaceGui settings** (all 8):
- Face Back (+Z, toward the crowd).
- SizingMode PixelsPerStud, PixelsPerStud 100. The canvas measures 340×644 (PanelGui) and 338×578 (JumboGui).
- LightInfluence 0, Brightness 1.2, AlwaysOnTop false, ZIndexBehavior Sibling, ClipsDescendants true.
- Enabled true, Active false, MaxDistance 0, ZOffset 0.
- CanvasSize holds the same 340×644 / 338×578 (PixelsPerStud ignores it).

**PanelGui** (14 descendants):
```
PanelGui
+- Backlight   Frame  Position (0,0,0,0)  Size (1,0,1,0)  #0B0716  ZIndex 0
+- Eq          Frame  Position (0.06,0,0.03,0)  Size (0.88,0,0.94,0)  BackgroundTransparency 1  ZIndex 1
   +- Bar01..Bar12  Frame  AnchorPoint (0,1)  Position (0.085714*(k-1),0,1,0)  Size (0.057143,0,h_k,0)  #2EF2FF flat  ZIndex 2
      authored idle h_k = 0.30 0.42 0.55 0.66 0.78 0.88 0.88 0.78 0.66 0.55 0.42 0.30
```

**JumboGui** (9 descendants):
```
JumboGui
+- Backlight   Frame  Size (1,0,1,0)  #0B0716  ZIndex 0
+- Safe        Frame  Position (0.06,0,0.08,0)  Size (0.88,0,0.885,0)  BackgroundTransparency 1  ZIndex 1   (297 x 512 px)
   +- Headshot     ImageLabel  AnchorPoint (0.5,0)  Position (0.5,0,0,0)  Size (0.78,0,0.4535,0)  #1E1236  Image ""  ScaleType Crop  ZIndex 2  (232 px disc)
   |  +- DiscCorner    UICorner  CornerRadius (0.5,0)
   |  +- SquareAspect  UIAspectRatioConstraint  AspectRatio 1 (FitWithinMaxSize, Width)
   |  +- GlowRing      UIStroke  ApplyStrokeMode Border  Thickness 16  #FF3DA8  (BorderStrokePosition Outer, StrokeSizingMode FixedSize)
   +- DisplayName  TextLabel  Position (0,0,0.485,0)  Size (1,0,0.12,0)  Sarpanch Bold  TextSize 52  #F2EEFF  TextTruncate AtEnd  centred  Text ""  ZIndex 2
   +- Combo        TextLabel  AnchorPoint (0.5,0.5)  Position (0.5,0,0.81,0)  Size (0.666667,0,0.253333,0)  Michroma Regular  TextSize 100  #F2EEFF  centred  Text ""  ZIndex 2
      +- ComboScale    UIScale  Scale 1.5
         => rendered box (0,0.62)-(1,1.0) of Safe = 297 x 194 px, text 150 px (FD4)
```

**Shared properties:**
- Every Frame and the Headshot: BorderSizePixel 0.
- Both labels: BackgroundTransparency 1, TextScaled false, TextWrapped false, RichText false, AutoLocalize false.
- No Script, TextBox or button anywhere. Every GuiObject is Active false.
- Fonts: `Ui.FontLabels` (`rbxasset://fonts/families/Sarpanch.json`) at weight Bold, and `Ui.FontNumbers` (`rbxasset://fonts/families/Michroma.json`) at Regular.

**Additions beyond FD4's text**, listed so the Game Master or architect can veto them. Each is a finishing default:
- BorderSizePixel 0 everywhere.
- Label backgrounds transparent.
- ZIndex 2 on DisplayName and Combo, Safe's content layer like Headshot.
- RichText false and AutoLocalize false on both labels. A Roblox display name must never be parsed as markup or machine-translated.
- Modifier names `DiscCorner`, `SquareAspect` and `ComboScale`.

**The one deviation from FD4 (report ISSUE #1).** Roblox clamps `TextLabel.TextSize` at 100: setting FD4's 150 reads back 100. So Combo is TextSize 100 plus `ComboScale` 1.5, scaled about the box centre.
- On a Workspace clone, the rendered Combo box measured exactly FD4's box: 297.44 × 194.38 at canvas x 20.3, y 363.4.
- The text renders 150 px tall.
- Revert, if the architect prefers plain 100: delete ComboScale, then set AnchorPoint (0,0), Position (0,0,0.62,0), Size (1,0,0.38,0). The combo then reads 33% smaller on phones.

## 2. Per element: who writes what (RB10 restated), motion, sound and the test Name

StageFx writes only what this table names. Everything else in the trees is fixed.

### PanelGui (LED Wall)

**`PanelGui.Eq.Bar01..Bar12`: on every beat.** Read by RB14, walkthrough step 15 and 6a.
- **Driver:** beat k of the music clock, plus `TrackIndex`.
- **Writes:** `Size` Y Scale only; X Scale stays 0.057143.
  - 12 draws from `Random.new(TrackIndex × 100000 + k)`, in `Fx.EqMinHeight..Fx.EqMaxHeight` (0.12..1).
  - Inside that booth's drop (`DropStartBeat`..`DropEndBeat`), the floor is `Fx.EqDropMinHeight` (0.45).
  - The same draws go to every booth and both screens.
- **When:** every beat. Every other beat when bpm ≥ `Motion.BeatHalveFromBpm` (150), and under Reduced Motion.
- **Motion:** snap, no tween.
- **Sound / fx:** none.

**`PanelGui.Eq.Bar01..Bar12`: drop burst.**
- **Driver:** that booth's drop downbeat.
- **Writes:**
  - Heights go centre-out to `Fx.EqMaxHeight` in 6 pair steps (06/07, 05/08, 04/09, 03/10, 02/11, 01/12) over `Fx.EqBurstBeats` (1 beat).
  - `BackgroundColor3` changes once to `Content.Palette[Fx.EqBurstColor]` (PerfectGold #FFD34D), and back to `[Fx.EqColor]` (LaserCyan #2EF2FF) at the next beat.
- **When:** the downbeat, through the flash governor.
- **Motion:** step snaps. Under Reduced Motion: no wave, one `Motion.Settle` colour cross-fade.
- **Sound / fx:** none. DropHit belongs to the drop.

**`PanelGui.Eq.Bar01..Bar12`: idle.** Read by walkthrough step 15 (the idle heights).
- **Driver:** a Gap, a booth outside the quality radius (A:551-553), or Low.
- **Writes:** nothing. The authored idle silhouette holds: read h_k from the template at clone.

### Both kinds

**`PanelGui.Brightness` and `JumboGui.Brightness`: the hush.** 6a reads 1.2 at rest.
- **Writes:** `Fx.ScreenBrightness × Hush.LightFraction` (1.2 × 0.4 = 0.48), restored to `Fx.ScreenBrightness` at the downbeat.
- **When:** the hush, through the flash governor.
- **Motion:** dims with the booth lights (`Hush.DimSeconds`).
- **Sound / fx:** none. HushKick belongs to the hush.

**`PanelGui.Enabled` and `JumboGui.Enabled`.**
- **Driver:** HoloShop.
- **Writes:** `false` in every hologram and Taste clone, before parenting (RB16, F4).

### JumboGui (Jumbotrons)

All writes here happen on change only, with no motion, sound or fx.

| Element | Driver | Writes | Read by |
|---|---|---|---|
| `Safe.DisplayName` | booth `OwnerUserId` | `Text` = the owner's Roblox DisplayName, or "" with no owner | RB14, step 15 |
| `Safe.Headshot` | booth `OwnerUserId` | `Image`, as below | RB14, step 15 |
| `Safe.Headshot.GlowRing` | booth `Glow` | `Color` = `Content.Glows[Glow].hex` | Sockets, step 15 |
| `Safe.Combo` | booth `Combo` | `Text` and `TextColor3`, only when the tier changes; see below | RB14, step 15 |
| `Safe.Combo.ComboScale` | none | never written: it is the size | step 15 (reported value) |

- **Headshot `Image`:** on an owner change, set "" first. Then write `Players:GetUserThumbnailAsync(OwnerUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize[Ui.JumboHeadshotSize])`, in a pcall and cached per user. On failure, keep "": the #1E1236 disc stays, never the last owner's face.
- **Combo `Text` and `TextColor3`:** the `label` and `hex` of `Content.ComboTiers[RhythmMath.comboTier(Combo)]`:

| Tier | Text | TextColor3 |
|---|---|---|
| 1 | "x1" | #F2EEFF |
| 2 | "x2" | #2EF2FF |
| 3 | "x3" | #8A5CFF |
| 4 | "x4" | #FF3DA8 |

  RB10 gives no motion for a tier change (open question 3).

### Never written

`Backlight`, `Eq`, `Safe`, `DiscCorner` and `SquareAspect` are never written. They are read by the Sockets list and RB14.

## 3. Moments (what the player sees)

1. **Every beat (LED Wall).** The 12 bars jump to a new skyline. Every booth's LED Wall shows the same skyline on the same beat (shared seed), so the whole floor pulses together.
2. **Your drop downbeat (your LED Wall).**
   - The bars sweep from the centre out to full height in one beat and turn gold once.
   - They go back to cyan on the next beat.
   - Under Reduced Motion: a single colour cross-fade instead of the sweep.
3. **The hush (both screens).** They dim to 40% with the stage and come back on the downbeat.
4. **A new combo tier (Jumbotrons).** "x2", then "x3", then "x4", each in its tier colour: white, cyan, violet, magenta.
5. **Owner change.** The face disc, the name and the ring colour switch to the new DJ. A failed thumbnail shows the empty purple disc.
6. **A Gap, a far booth or Low quality.** The idle skyline holds: a centre-high arch, so a screen never looks dead or switched off.
7. **Hologram and the Taste.** Screens are off (RB16).

## 4. Rules for the scripter

- **Find by name.** Find every element by Name under the clone (`gui.Eq.Bar07`, `gui.Safe.Combo`). Never by index, child order or Text.
- **Write on change only.** No per-frame GUI writes (spec S:176). The beat path writes 12 `Size` values per beat per visible LED screen. Screens outside the full-fx radius hold idle and take no writes.
- **Leave Combo's layout alone.** Never write `Combo.Position`, `Combo.Size` or `ComboScale.Scale`, and never add a second UIScale to Combo (one modifier per type per element).
  - If a tier-change pop is approved, it multiplies `ComboScale` (1.5, then 1.5 × 1.06, then 1.5).
  - The pop is skipped under Reduced Motion.
- **Idle heights come from the template.** Read them at clone time (`Bar.Size.Y.Scale`) and restore them in a Gap; never hard-code them.
- **Load fonts before the first write.** The two families stream in.
  - In Edit, labels first measured with a fallback font ("x4" 76 px wide at 100 instead of 127.2).
  - `TextService:GetTextBoundsAsync` waited for the real family; after that the labels matched it.
  - Preload both families once at start with `GetTextBoundsAsync`, before the first screen write.
  - If loading fails (pcall), set the clone's `FontFace` to `Font.new(Ui.FontFallback, <same weight>)`. Never change the template.
- **Text and Image go on clones only.** The templates keep Text "" and Image "".
- **No player-typed text.** DisplayName and the headshot are Roblox's own data. Keep RichText false and AutoLocalize false.
- **Both screens match.** Both screens of a booth get identical writes.
- **Flash governor.** Brightness and the bar colour change go through it (E7): one dim and one restore, and one gold in and one out, per drop.

## 5. Measured on a preview clone in Workspace (fonts loaded)

The clone was `Workspace.XD_ScreenCheck` at y 700. It was deleted afterwards and nothing is left.

**Combo, rendered** (TextSize 100 × ComboScale 1.5):
- "x1", "x2" and "x3": TextBounds 184.8 × 149.6.
- "x4": TextBounds 189.6 × 149.6.
- Box 297.44 × 194.38. Every tier fits; FD4's "x4 ≤ 297 × 194" passes with no step-down.
- TextService reference, Michroma at 100: x1..x3 = 123.2 × 100, x4 = 127.2 × 100.
- **Headroom:** ComboScale can rise to about 1.9 before "x4" reaches the box height (99.7 × scale ≤ 194.4).

**DisplayName, 20 × "W":**
- Full width 832 × 52 (TextService).
- In the label: TextBounds 282.4 × 52, TextFits false, box 297.44 × 61.38.
- So it truncates to one line inside the box: six W's plus the ellipsis (6 × 41.6 + 32.8).
- "LunaBeats": 209.6 × 52, fits.

**Canvas rects** (px from the canvas top-left):
- **PanelGui:**
  - Eq: x 20.4..319.6, y 19.3..624.7.
  - Bar01: x 20.4..37.5.
  - Bar12: x 302.5..319.6, ending at the Eq edge.
  - Bar06 at idle: y 92.0..624.7.
- **JumboGui:**
  - Safe: x 20.3..317.7, y 46.2..557.8.
  - Headshot disc: x 53..285, y 46.2..278.2.
  - GlowRing, which adds 16 px outside: y 30.2..294.2.
  - DisplayName: y 294.3..355.7.
  - Combo: y 363.4..557.8.
- Only Backlight touches the canvas edge.
- The ring's top 16 px sit in the 46 px top band, centred at x ≈ 106..232. The chrome brackets sit at the corners, so they should not meet it; check this in the Phase 0 capture.

**Readability arithmetic** (FD4's pt-per-stud figures; 1 canvas px = 0.01 stud):
- **Jumbotron at the spec camera** (9.8 pt/stud):
  - disc 22.7 pt (25.9 pt with the ring);
  - Combo line 14.7 pt, "x4" 18.6 pt wide;
  - DisplayName 5.1 pt: does not read on phones, but does on 1080p desktop, as FD4 says.
- **Tune start** (8.7 pt/stud): Combo line 13.1 pt, disc 20.2 pt.
- **LED Wall at the spec camera** (10.3 pt/stud): bars 1.8 pt wide with 0.9 pt gaps, up to 62 pt tall. They read as moving columns and colour.
- **Caveat:** the Combo glyphs are smaller than the line height, which Roblox's TextSize measures. Judge the real size in the Phase 0 play-session capture. ComboScale is the one number to raise.

## 6. What testers can check (walkthrough step 15, RB14, 6a)

**Walkthrough step 15, for all 8:**
- Every SurfaceGui: PixelsPerStud 100, Face Back, LightInfluence 0, Brightness 1.2.
- **PanelGui:**
  - `Eq` at (0.06, 0.03), size (0.88, 0.94).
  - Bar k: X Scale 0.085714 × (k−1), width 0.057143, heights = the idle list.
- **JumboGui:**
  - `Safe` at (0.06, 0.08), size (0.88, 0.885).
  - `Headshot` size (0.78, 0.4535), with `GlowRing` Thickness 16.
  - `DisplayName`: TextSize 52, TextTruncate AtEnd.
  - `Combo`: **TextSize 100 with `ComboScale` 1.5** (the reported value), AnchorPoint (0.5,0.5), Position (0.5,0,0.81,0), Size (0.666667,0,0.253333,0).
  - TextScaled false on both labels.

**RB14 (boot asserts):**
- Every PanelGui and JumboGui: SizingMode PixelsPerStud, PixelsPerStud 100.
- `PanelGui.Eq` holds the Frames `Bar01..Bar12`.
- `JumboGui.Safe` holds `Headshot` (ImageLabel) and the TextLabels `DisplayName` and `Combo`, TextScaled false.

**RB13 Sockets.** Every name in the `ledpanels` and `jumbotrons` lists exists under each template and its preview (checked: 0 missing).

**6a.** Its name counts are unchanged: PanelGui 2, Bar01..Bar12 2 each, JumboGui 2, DisplayName 2, Combo 2, Headshot 2. The new names are not in its EXPECT table, and its GUI rows compare equal between template and preview.

## 7. Open questions

1. **Architect: the Combo build.** Fold it into FD4, RB14 and walkthrough step 15: TextSize 100 plus `ComboScale` 1.5, AnchorPoint (0.5,0.5), Position (0.5,0,0.81,0), Size (0.666667,0,0.253333,0).
   - The other option is plain TextSize 100 (the revert in section 1), with a 33% smaller combo.
   - If nobody answers, the build stays as it is.
2. **Architect: the LED Wall's gear test.** The spec (§6) gives the LED Wall a gear test effect, "equaliser wipe", but RB10 does not define it.
   - Suggestion: when the gear lands, play the drop-burst wave once without the gold colour, with `Audio.Sfx.GearTest_ledpanels`.
   - The Jumbotrons' test effect is undefined too.
3. **Architect: motion on a tier change.** RB10 writes only the tier label and colour.
   - A `pop` would make each new tier land on a phone: `Motion.Pop`, 0.18 s Back Out, ComboScale × 1.06, skipped under Reduced Motion.

## 8. Rebuild recipe (if the session is lost before Aiden's save)

These are the build chunks as run, minus their read-back lines. Run each through `execute_luau` (Edit), four times, editing `ROOT`/`PATH`:
- PanelGui:
  - `ServerStorage` + `Templates.Gear.ledpanels.ScreenL|ScreenR.PanelGui`;
  - `ReplicatedStorage` + `Assets.GearPreview.ledpanels.ScreenL|ScreenR.PanelGui`.
- JumboGui: the same, with `jumbotrons` and `JumboGui`.

Each chunk clears the SurfaceGui's children and rebuilds them. It keeps the SurfaceGui instance itself.

```lua
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP rev 3.1 FD4 (follow-up #F2): rebuild one PanelGui. Touches only this SurfaceGui.
local ROOT, PATH = "ServerStorage", { "Templates", "Gear", "ledpanels", "ScreenL", "PanelGui" }

local NIGHT_INK = Color3.fromHex("0B0716")
local LASER_CYAN = Color3.fromHex("2EF2FF")
local IDLE = { 0.30, 0.42, 0.55, 0.66, 0.78, 0.88, 0.88, 0.78, 0.66, 0.55, 0.42, 0.30 }

local gui = game:GetService(ROOT)
for _, n in ipairs(PATH) do
	gui = gui:FindFirstChild(n)
	assert(gui, "missing " .. n)
end
assert(gui:IsA("SurfaceGui") and gui.Name == "PanelGui", "not the PanelGui")

for _, c in ipairs(gui:GetChildren()) do c:Destroy() end

gui.Face = Enum.NormalId.Back
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 100
gui.CanvasSize = Vector2.new(340, 644) -- ignored under PixelsPerStud; kept equal to the derived canvas
gui.LightInfluence = 0
gui.Brightness = 1.2
gui.AlwaysOnTop = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ClipsDescendants = true
gui.Active = false
gui.Enabled = true

local backlight = Instance.new("Frame")
backlight.Name = "Backlight"
backlight.Position = UDim2.new(0, 0, 0, 0)
backlight.Size = UDim2.new(1, 0, 1, 0)
backlight.BackgroundColor3 = NIGHT_INK
backlight.BackgroundTransparency = 0
backlight.BorderSizePixel = 0
backlight.ZIndex = 0

local eq = Instance.new("Frame")
eq.Name = "Eq"
eq.Position = UDim2.new(0.06, 0, 0.03, 0)
eq.Size = UDim2.new(0.88, 0, 0.94, 0)
eq.BackgroundTransparency = 1
eq.BorderSizePixel = 0
eq.ZIndex = 1

for k = 1, 12 do
	local bar = Instance.new("Frame")
	bar.Name = string.format("Bar%02d", k)
	bar.AnchorPoint = Vector2.new(0, 1)
	bar.Position = UDim2.new(0.085714 * (k - 1), 0, 1, 0)
	bar.Size = UDim2.new(0.057143, 0, IDLE[k], 0)
	bar.BackgroundColor3 = LASER_CYAN
	bar.BackgroundTransparency = 0
	bar.BorderSizePixel = 0
	bar.ZIndex = 2
	bar.Parent = eq
end

backlight.Parent = gui
eq.Parent = gui
return gui:GetFullName() .. " descendants=" .. #gui:GetDescendants() -- expect 14
```

```lua
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP rev 3.1 FD4 (follow-up #F2): rebuild one JumboGui. Touches only this SurfaceGui.
-- Combo: TextSize is engine-capped at 100, so TextSize 100 + UIScale ComboScale 1.5 about the box centre (rendered = FD4 box, 150 px text).
local ROOT, PATH = "ServerStorage", { "Templates", "Gear", "jumbotrons", "ScreenL", "JumboGui" }

local NIGHT_INK = Color3.fromHex("0B0716")
local STAGE_PURPLE = Color3.fromHex("1E1236")
local AURA_MAGENTA = Color3.fromHex("FF3DA8")
local CHROME_WHITE = Color3.fromHex("F2EEFF")
local FONT_LABELS = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal) -- Ui.FontLabels, Bold
local FONT_NUMBERS = Font.new("rbxasset://fonts/families/Michroma.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal) -- Ui.FontNumbers
local COMBO_SCALE = 1.5

local gui = game:GetService(ROOT)
for _, n in ipairs(PATH) do
	gui = gui:FindFirstChild(n)
	assert(gui, "missing " .. n)
end
assert(gui:IsA("SurfaceGui") and gui.Name == "JumboGui", "not the JumboGui")

for _, c in ipairs(gui:GetChildren()) do c:Destroy() end

gui.Face = Enum.NormalId.Back
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 100
gui.CanvasSize = Vector2.new(338, 578) -- ignored under PixelsPerStud; kept equal to the derived canvas
gui.LightInfluence = 0
gui.Brightness = 1.2
gui.AlwaysOnTop = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ClipsDescendants = true
gui.Active = false
gui.Enabled = true

local backlight = Instance.new("Frame")
backlight.Name = "Backlight"
backlight.Position = UDim2.new(0, 0, 0, 0)
backlight.Size = UDim2.new(1, 0, 1, 0)
backlight.BackgroundColor3 = NIGHT_INK
backlight.BackgroundTransparency = 0
backlight.BorderSizePixel = 0
backlight.ZIndex = 0

local safe = Instance.new("Frame")
safe.Name = "Safe"
safe.Position = UDim2.new(0.06, 0, 0.08, 0)
safe.Size = UDim2.new(0.88, 0, 0.885, 0)
safe.BackgroundTransparency = 1
safe.BorderSizePixel = 0
safe.ZIndex = 1

local headshot = Instance.new("ImageLabel")
headshot.Name = "Headshot"
headshot.AnchorPoint = Vector2.new(0.5, 0)
headshot.Position = UDim2.new(0.5, 0, 0, 0)
headshot.Size = UDim2.new(0.78, 0, 0.4535, 0)
headshot.BackgroundColor3 = STAGE_PURPLE
headshot.BackgroundTransparency = 0
headshot.BorderSizePixel = 0
headshot.Image = ""
headshot.ScaleType = Enum.ScaleType.Crop
headshot.ZIndex = 2

local disc = Instance.new("UICorner")
disc.Name = "DiscCorner"
disc.CornerRadius = UDim.new(0.5, 0)
disc.Parent = headshot

local square = Instance.new("UIAspectRatioConstraint")
square.Name = "SquareAspect"
square.AspectRatio = 1
square.Parent = headshot

local ring = Instance.new("UIStroke")
ring.Name = "GlowRing"
ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ring.Thickness = 16
ring.Color = AURA_MAGENTA
ring.Transparency = 0
ring.Parent = headshot

local displayName = Instance.new("TextLabel")
displayName.Name = "DisplayName"
displayName.Position = UDim2.new(0, 0, 0.485, 0)
displayName.Size = UDim2.new(1, 0, 0.12, 0)
displayName.BackgroundTransparency = 1
displayName.BorderSizePixel = 0
displayName.ZIndex = 2
displayName.FontFace = FONT_LABELS
displayName.TextScaled = false
displayName.TextWrapped = false
displayName.TextSize = 52
displayName.TextColor3 = CHROME_WHITE
displayName.TextTruncate = Enum.TextTruncate.AtEnd
displayName.TextXAlignment = Enum.TextXAlignment.Center
displayName.TextYAlignment = Enum.TextYAlignment.Center
displayName.RichText = false
displayName.AutoLocalize = false
displayName.Text = ""

local combo = Instance.new("TextLabel")
combo.Name = "Combo"
combo.AnchorPoint = Vector2.new(0.5, 0.5)
combo.Position = UDim2.new(0.5, 0, 0.81, 0)
combo.Size = UDim2.new(1 / COMBO_SCALE, 0, 0.38 / COMBO_SCALE, 0)
combo.BackgroundTransparency = 1
combo.BorderSizePixel = 0
combo.ZIndex = 2
combo.FontFace = FONT_NUMBERS
combo.TextScaled = false
combo.TextWrapped = false
combo.TextSize = 100
combo.TextColor3 = CHROME_WHITE
combo.TextXAlignment = Enum.TextXAlignment.Center
combo.TextYAlignment = Enum.TextYAlignment.Center
combo.RichText = false
combo.AutoLocalize = false
combo.Text = ""

local comboScale = Instance.new("UIScale")
comboScale.Name = "ComboScale"
comboScale.Scale = COMBO_SCALE
comboScale.Parent = combo

headshot.Parent = safe
displayName.Parent = safe
combo.Parent = safe
backlight.Parent = gui
safe.Parent = gui
return gui:GetFullName() .. " descendants=" .. #gui:GetDescendants() -- expect 9
```
