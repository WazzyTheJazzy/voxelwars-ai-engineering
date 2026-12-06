=== SCRIPTER REPORT ===
Cycle: voxelwars v1, cartoon UI round, step 1
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-ui-foundation.md
Architecture: C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md
Mode: A full build (foundation slice: two new modules only)
Task: write ReplicatedStorage.Shared.Theme and Controllers.UIKit; purely additive, nothing requires them yet.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 270 lines) — fonts, colours, gradients, strokes, corners, motion, FX budgets, art and icon rows; data only, deep frozen
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, 787 lines) — the cartoon builders on top of UI.Make

SCRIPTS MODIFIED:
- None

REMOTES:
- None

INTERFACE CONTRACT:
- N/A

THEME ROWS (edit a row in Source; everything derives from it):
- Fonts.Title / Fonts.Body: { Enum: Enum.Font, Face: Font }. Title also has DropScale.
- Gradient rows, one line each, Top and Bottom plus Lip where a surface has one: HeaderBlue, HeaderRed, HeaderGreen, ButtonLime, ButtonDisabled, ButtonOwned*, ButtonGold*, ButtonGems*, CloseRed, CardLime, CardYellow, CardMagenta, CardBlue, CardCyan, BodyDark.
- Flat rows, one line each: Border, TextWhite, TextStroke, GradientBase*.
- Read them as Theme.Colors.<Name> (Color3; a gradient row's flat colour is its Top/Bottom midpoint), Theme.Gradients.<Name> (ColorSequence), Theme.GradientRows.<Name> ({ Top, Bottom, Lip? }).
- Theme.RarityGradients: Common, Uncommon, Rare, Epic, Legendary (each Bottom equals its Meta.Rarities colour, checked), Mythic (six-stop rainbow). Theme.GradientRotation: Default 90, Mythic 0.
- Theme.Text: MinSize 14, DefaultTier "Body", DefaultFont "Body", TierOrder { Small, Body, Title, Hero }, MaxSize { Small 18, Body 28, Title 44, Hero 72 }.
- Theme.Strokes.Text: Small 2, Body 3, Title 4, Hero 6. Theme.Strokes.Border: Header 4, Banner 5, Card 3, Button 3, Close 3.
- Theme.Corners: Panel 12, Header 10, Banner 8, Card 10, Button 8, Close 8.
- Theme.Motion rows { Duration, Style, Direction, Info (TweenInfo) }: Pop, Settle, Leave, Count, Float, EaseCam, from experience-designer-build.md line 125, plus Press*. Scalars: CountMaxDuration 1.2, FloatMaxDuration 3, FloatMaxScale 0.06, PressScale 0.94.
- Theme.Fx: MaxBurstSprites 40, MaxFlashesPerSecond 3, ReducedSprites 16.
- Theme.Art, all "" now: StudTile, Halftone, GlossStripe, RayBurst, RainbowArc, LightBeam, Sparkle, Chest_Wood_Closed, Chest_Wood_Open, Chest_Gem_Closed, Chest_Gem_Open.
- Theme.Icons: empty. Fill it by replacing the line `local ICONS: { [string]: string } = {}`.
- Builder tokens*: Theme.Layers, Theme.Overlays (StudTile, Halftone, GlossStripe), Theme.RayBurst, Theme.IconResample, Theme.ButtonStates (Normal, Disabled, Short, Owned, AffordableGold, AffordableGems; each { Gradient, Text, Active }), Theme.AffordableStates (HubGold, Gems, Robux to a state name), Theme.Kit (TouchMin 44, LipEdge, Header, Banner, Card, Price, Close).
- * = not in the brief; needed so UIKit holds no magic numbers. Short looks like Disabled but stays tappable, because today's "short" buttons still click through to the server's "Not enough to buy that yet" (MetaUI:75). Disabled sets Active false, so mapping "short" to Disabled would lose that answer.
- Colours are starting values from point samples of 33, 34 and 36 where a sample landed on clean colour, by eye otherwise. They wait for the designer's exact values.

UIKIT API (every prop not listed goes straight onto the instance, so Name, Size, Position, LayoutOrder and so on work):
- UIKit.ThickText(parent: Instance?, props: Props?): TextLabel — props Text, FontKey ("Title" | "Body"), SizeTier, GradientKey (rarity id or Theme.Gradients key). Children: UITextSizeConstraint, TextOutline, FontDrop (Title font only), UIGradient (if keyed).
- UIKit.StudHeader(parent, props): Frame — default Name TitleBar. Props Title, GradientKey (default HeaderBlue), TitleProps, IconKey or IconSlot = true, Studs = false, Gloss = false. Children: UICorner, Border, UIGradient, StudOverlay, GlossStripe, Icon, Title.
- UIKit.Banner(parent, props): GuiObject — default Name Banner. Props Title, GradientKey (default HeaderGreen), TitleProps, IconKey or IconSlot, Clickable = true (TextButton, 44 px minimum), Halftone = false, Gloss = false. Children: UICorner, Border, UIGradient, HalftoneOverlay, GlossStripe, Icon, Title.
- UIKit.Card(parent, props): Frame — default Name Card. Props GradientKey (default CardLime), Rays = true, Spin = false, RayProps, GhostIconKey, GhostProps, Studs = false. Children: UICorner, Border, UIGradient, Layers (StudOverlay, RayBurst, GhostIcon). Content goes directly on the card at the default ZIndex; decoration stays in the clipped Layers child, so a badge can overhang the card.
- UIKit.PriceButton(parent, props): TextButton — default Name PriceButton, so pass Name = "BuyButton" for MetaUI's contract. Props Amount, IconKey (default "Robux", "" for none), State (default Normal), Studs = false, LabelProps (text look only). Children: UICorner, Border, UISizeConstraint, UIGradient, StudOverlay, Icon, Label. Text "" with Amount in Label.
- UIKit.CloseX(parent, props): TextButton — default Name CloseButton, default position inside the parent's right edge. Props LabelProps. Children: UICorner, Border, UISizeConstraint, UIGradient, Label.
- UIKit.RayBurst(parent, props): SpinHandle — handle { Instance: ImageLabel?, Stop: () -> () }, called handle.Stop(). Instance is nil until Art.RayBurst has an id. Props Spin = false. It spins only in a running game.
- UIKit.SetButtonState(button: Instance?, state: string) — any Theme.ButtonStates row, on any GuiButton including a saved one with no gradient yet. Sets gradient with lip, Active, AutoButtonColor, Label colour and attribute ButtonState. Nil, a non-button or an unknown state does nothing.
- UIKit.SetIcon(image: Instance?, key: string?): boolean — Theme.Icons hit: full image, zero ImageRectSize and offset, ResampleMode Default. Miss: atlas with Pixelated. In neither: hidden, Image "". Never errors. Sets attribute IconKey. Returns whether an icon shows, as MatchHud's does.
- Added beyond the brief, each because something above needs it:
  - UIKit.SpinRays(image: ImageLabel): SpinHandle — spin an existing image; one shared Heartbeat connection, only while a burst exists. A destroyed or unparented image drops itself.
  - UIKit.BindPress(button: GuiButton): { Stop: () -> () } — the scale half of pressed feedback. The tint half is AutoButtonColor, which needs no connection.
  - UIKit.BindTree(root: Instance): RBXScriptConnection — connections do not survive a save, so the client calls this on any kit GUI built in Edit, to start press feedback and rays (including later clones). Without it saved GUI gets the tint only and still rays.
  - UIKit.SetPrice(button, amount: string | number, iconKey: string?) — text and icon together, re-centring the label when the icon goes away (EQUIP).
  - UIKit.SetTextGradient(label, key: string?) — what ThickText uses; a reveal label can recolour at run time.
  - UIKit.ReloadTheme(): Theme — see issue #1.
  - UIKit.BindingCounts(): { Spins: number, Presses: number } — the leak check.
- Decisions the next run should know:
  - The lip is a hard stop in the surface's own gradient, not a child frame, so it follows the corners. There is no Lip instance.
  - Overlays and layers sit at negative ZIndex, so default-ZIndex content is always on top. This needs ZIndexBehavior Sibling, which all four saved ScreenGuis use. The designer's _VW_DesignerTest is Global, so kit surfaces built there would draw their decoration wrongly.
  - LuckiestGuy rode about 6 px high in a 46 px box in the first capture. Fonts.Title.DropScale = 0.12 moves its text down without shrinking it (UIPadding FontDrop, top +, bottom -). The second capture shows it centred.

INSTANCES CREATED:
- None. _VW_KitTest and the throwaway clone modules were made and destroyed; StarterGui is back to HubHud, HubPanels, Moments, MatchHud and the designer's _VW_DesignerTest.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. djb2 of Studio Source equals the clean copy: Theme 3944574757 (9184 bytes), UIKit 3601448261 (23244 bytes).
- [x] StyLua --check exit 0 and Selene exit 0, zero findings, on the clean copies with the game folder's configs. Selene was proved live first on a deliberately bad file, which it flagged.
- [x] Remote cross-reference: no remotes added or touched (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handlers added
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A: no data code
- [x] No magic numbers outside Theme (the only literals in UIKit are 0, 0.5, 1 and 2 used structurally for edges and middles); no loadstring (E3); no permission flag false (E2). No digit rbxassetid in either file (C3, C1).
- [x] Instances proved with search_game_tree: Theme and UIKit exist as ModuleScripts at the stated paths; script_grep shows nothing else requires them, so no existing behaviour changed.
- [x] Real modules required through an Edit chunk; one sample of every builder on _VW_KitTest with empty art; tree read back with names, classes, strokes, constraints and states as specified; destroyed. Empty Art rows skipped every overlay with no error, and RayBurst returned Instance = nil. BindingCounts 0/0 after the build.
- [x] Filled-art branch on throwaway clones with the atlas id as a stand-in image: 75 checks. 72 passed on the first run; 3 failed on the test's own == between float32 properties and doubles, and all 3 passed with a tolerance. Covered overlays, tile mode, icon hit, miss and hidden, all six states, a plain saved button, rarity keys against Meta.Rarities, frozen Theme. Spin moved while shown, held while an ancestor was hidden or the ScreenGui off, resumed, and stopped on Stop and on Destroy. Stop twice was safe. BindTree picked up a later clone. Destroying the root left 0/0 bindings. This run predates the FontDrop edit, which only adds one UIPadding and lowers Banner TitleHeight; the final source was exercised by the real-module sample and one capture.
- [x] Two look captures in Edit (clones, empty art), palette and layout read correctly against 33, 34 and 36: header with X, cards with price buttons in four states, SHOP and CLOSE banners with hard lips, rarity gradients with a rainbow Mythic.
- [x] get_console_output clean: tail shows nothing of mine; LogService history has 0 error lines and 0 lines naming the kit.
- [x] No play session, no Save, no Publish; Studio still in Edit. MetaUI, MatchHud, Hud, Hotbar, UI, existing GUI and src-mirror untouched.
- [ ] --strict type check
  No luau-analyze on this machine and the MCP cannot read Script Analysis, so the annotations are checked by reading only. Open both in Studio's Script Analysis, or let the reviewer read them.
- [ ] Run-time behaviour on a client
  Forbidden this run. The MouseButton1 press tween and BindTree on a real PlayerGui have never fired from real input; BindPress wiring, Stop and Destroy were exercised in Edit only. Requiring Theme on the server was checked by reading only (it uses data types and no client API). Needs the slice-end play session.

ISSUES:
#1 [MEDIUM]: Edit-mode require serves a stale Theme after a row edit
Location: ReplicatedStorage.Shared.Theme, any Edit-mode build chunk
Expected: filling an Art or Icons row reaches the next chunk's build.   Actual: Edit's require caches the first table it saw (reproduced: after a Source edit, require returned the old value and an unparented clone returned the new one), and my real-module test has now cached Theme with empty art.
Impact: a designer chunk would silently build with no overlays after the ids are filled in.
Fix: ui-designer / experience-designer — start every Edit build chunk with `local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)` then `local Theme = UIKit.ReloadTheme()`. That re-reads the rows from a fresh clone and points UIKit at them. Client play sessions are not affected.

#2 [LOW]: No Robux icon yet
Location: Theme.Icons, Shared.IconRects
Expected: PriceButton's default icon shows.   Actual: "Robux" is in neither Theme.Icons nor the atlas, so the Icon is hidden and the amount sits centred with no icon.
Impact: Robux prices show as a bare number until the row exists.
Fix: experience-designer — add a Robux row to Theme.Icons. New ids also go in content/assets.json verified, or C3 will flag them.

#3 [LOW]: UICorner on a Tile-mode overlay unproven with real art
Location: UIKit artLayer
Expected: StudOverlay and HalftoneOverlay stay inside rounded corners.   Actual: every overlay gets its own UICorner, read back as present, but no capture has shown real tile art.
Impact: at worst a few pixels of pattern past a rounded corner.
Fix: experience-designer — check on the first look capture with StudTile filled in; say if it pokes out and I will inset it.

#4 [LOW]: Follow-ups for the rollout, not done here by instruction
Location: Controllers.MetaUI:37, Controllers.UI (UI.PreloadFaces)
Expected: the real UIKit is required without confusion and the new faces preload.   Actual: MetaUI aliases the old UI module as `local UIKit`, and UI.PreloadFaces does not list LuckiestGuy or FredokaOne.
Impact: a name clash when MetaUI starts using the kit; a first frame in the fallback font.
Fix: luau-scripter — rename the alias and add Theme's two faces in the slice that first edits those modules.

Notes for the Game Master:
- For about two captures of a few seconds each, _VW_KitTest sat above _VW_DesignerTest on screen. A designer capture in those seconds would show my panel. Nothing of theirs was changed.
- The console also shows "Asset 17368064384 is not allowed to be forked" and "[VoxelWars] Server ready with 6 modes". Neither came from this run; I started no session and inserted no asset.
- Clean copies: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\scratchpad\uikit\src\Theme.luau and C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\scratchpad\uikit\src\UIKit.luau. Mirror not run, as you said you run it.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 1057 lines
READY FOR REVIEW
