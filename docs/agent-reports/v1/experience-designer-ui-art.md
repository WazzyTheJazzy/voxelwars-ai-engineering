=== EXPERIENCE REPORT ===
Run: voxelwars v1, cartoon UI round, step 1
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-ui-art.md
Architecture: plan C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md
Mode: build

SUMMARY: All cartoon UI art is drawn, uploaded and checked in Studio at real size. It passed against references 33, 34 and 36 on the first upload, so nothing was re-uploaded; the only later upload was two new cropped chest icons. Blender's toon shading and Freestyle both work headless, and the four chest sprites line up exactly. One gap blocks the look: Theme.Overlays still holds tokens written before the art existed, and they would hide the studs and flatten the gloss (issue #1).

SPEC: inline, the SPEC section below.

BUILT:
- ScreenGuis: none kept. Elements: 0. FX templates: 0. Templates edited: none. Scripts edited: none.
- Temporary _VW_DesignerTest was destroyed. StarterGui now holds HubHud, HubPanels, Moments and MatchHud only.
- Art: 19 images in art/ui/, 10.4 MB decoded with mips if all are loaded at once.
- Tools: tools/ui-art/make_ui_art.py and tools/ui-art/make_chest.py. Re-running either gives identical pixels (compared with the uploaded files).
- Records: art/uploaded-ui.json has 19 rows. content/assets.json verified went from 151 to 211 (19 ours, 41 pack), and its note says where the pack ids come from.
- Loading: every new id and every pack id gave ContentProvider:PreloadAsync Success in Edit.
- Gate: `foreman.mjs mirror-gate T-Interactive/games/voxelwars` passed; content-lint 0 findings, all gates clean.
- Mobile check: mock at 844x390 read back with real sizes (section 4); the real GUI is not built yet. Console clean: yes, apart from one warning from my own probe (see NOT VERIFIED).
- Captures: T-Interactive/games/voxelwars/art/look-ui-art/
  - art-check-gradients.jpg: headers, cards, chest stage, hotbar and hearts at real size
  - art-check-phone-844x390.jpg: shop and reveal mocks with the top bar and jump zone ghosted
  - art-check-desktop.jpg: shop and Mythic reveal at desktop size
  - icon-board.jpg: every Theme.Icons row at 84, 32 and 22 px
  - pack-sheet-1.jpg, pack-sheet-2.jpg, pack-sheet-3.jpg: all 125 pack images with their names

────────────────────────────────────────────────────────────────
SPEC
────────────────────────────────────────────────────────────────

## 1. New art ids

| Asset | Id | Size | Use |
|---|---|---|---|
| StudTile | 71741001214360 | 64 | Tile, white rim and face, black soft shadow |
| Halftone | 140508314061491 | 128 | Tile, staggered white diamonds |
| GlossStripe | 100571545750095 | 256x128 | Overlay, ScaleType.Crop only |
| RayBurst | 136910547486758 | 512 | Spin it; empty past the inscribed circle |
| RainbowArc | 82071481482526 | 512x256 | In colour, feet fade out |
| LightBeam | 108667843471045 | 64x256 | Anchor (0.5, 1), rotate around the narrow end |
| Sparkle | 117317451363228 | 128 | Tint at run time |
| Chest_Wood_Closed | 137844362025807 | 512 | CrateReveal.Crate |
| Chest_Wood_Open | 89961768081908 | 512 | CrateReveal.Crate |
| Chest_Gem_Closed | 70883721678115 | 512 | CrateReveal.Crate |
| Chest_Gem_Open | 119598255950868 | 512 | CrateReveal.Crate |
| Icon_ChestWood | 88861953496085 | 256 | Crates, Crate_Wood |
| Icon_ChestGem | 131282506964372 | 256 | Crate_Gem |
| Icon_Minus | 85181966836773 | 256 | Minus |
| Icon_PurpleGem | 105228528934490 | 256 | GemOwned |
| Icon_Redo | 112809647646818 | 256 | Redo |
| Icon_Revise | 135554430358602 | 256 | Revise |
| Icon_Armor | 122445882277802 | 256 | Armor |
| Icon_RobuxWhite | 100080995145795 | 256 | Robux |

Extras beyond the brief: Icon_RobuxWhite, because the pack's green Bobux sinks into the lime button (top right of art-check-phone-844x390.jpg). Icon_ChestWood and Icon_ChestGem, so a small icon fills its square and does not load a 512 px sprite.

Chest sprites: pixels below y=372 are identical between Closed and Open in both colourways, so only the lid changes on the swap. The inside glows neutral warm white in both colourways and shows no items.

```lua
local ART: { [string]: string } = {
	StudTile = "rbxassetid://71741001214360",
	Halftone = "rbxassetid://140508314061491",
	GlossStripe = "rbxassetid://100571545750095",
	RayBurst = "rbxassetid://136910547486758",
	RainbowArc = "rbxassetid://82071481482526",
	LightBeam = "rbxassetid://108667843471045",
	Sparkle = "rbxassetid://117317451363228",
	Chest_Wood_Closed = "rbxassetid://137844362025807",
	Chest_Wood_Open = "rbxassetid://89961768081908",
	Chest_Gem_Closed = "rbxassetid://70883721678115",
	Chest_Gem_Open = "rbxassetid://119598255950868",
}
```

## 2. Tokens

**Colours, sampled from the references (median of small patches).** Everything here was tested in the captures.

| Token | Top | Mid | Bottom | Lip light | Lip dark | Source |
|---|---|---|---|---|---|---|
| HeaderBlue | #00E0F5 | #00A6F7 | #006FED | #94BCF9 | #00337F | ref 33; ref 36 agrees |
| HeaderRed | #FA484B | #F52329 | #ED1014 | #F7989A | #7A0F12 | ref 34; dark lip is my pick |
| HeaderLime | #F1F104 | #91CF04 | #25B301 | #C6F06E | #0E6100 | ref 33 lime on a header |
| ButtonLime | #F1F104 | #91CF04 | #25B301 | #C6F06E | none | ref 33 |
| CloseRed | #F5510B | #EE2A06 | #DE0000 | #FF6D6B | none | ref 36 (ref 33's X is a pink hover state) |
| CardGems | #EDEE00 | #92D619 | #089800 | | | ref 33 |
| CardVIP | #F6E36D | | #E3C13C | | | ref 34 |
| CardGold2x | #92FB98 | | #3BDC2A | | | ref 34, bottom darkened so white text reads |
| CardStarter | #FCCE01 | #F2A201 | #DC8301 | | | ref 32 Bundle |
| CardFeatured | #FF1DE2 | | #EE067F | | | ref 32 |
| CardBlue (spare) | #00C9FE | | #0258FE | | | ref 32 |
| CardPurple (spare) | #F433C4 | | #89098A | | | ref 34 |
| Body | #2F6A80 | | #1B4656 | | | between ref 33 #1F5160 and ref 34 #35617A |
| Well (behind pixel icons) | #5F7FA8 | | #2B4163 | | | own |

Flat colours: Border #000308 (ref 33; ref 36 reads #000104). Text #FFFFFF. Text stroke #000000. Pill #0F2A3A. Selected slot #FFE24A. Empty heart ImageColor3 #3A3A46.

Theme.luau already has close values. To change: HeaderBlue Bottom, ButtonLime Top, CloseRed, Border, and add the card rows above. An optional Mid stop helps only CardGems and CardStarter.

**Text stroke by size (UIStroke Contextual, LineJoinMode Round).** Stroke 2 on 14 to 16 px FredokaOne closed the letter counters in test.

| TextSize | 14-16 | 18-20 | 22-26 | 28-36 | 40-48 | 56+ |
|---|---|---|---|---|---|---|
| Stroke | 1.5 | 2 | 2.5 | 3 | 3.5 | 5 |

So Theme.Strokes.Text becomes Small 1.5, Body 2.5, Title 3.5, Hero 5.

**Border stroke:** panel 3, card 3, button 3, close 3, well 3, pill 2.5, selected slot 4, large banner 5.
**Corners:** panel 12, card 10, button 8, close 8, well 8, pill is half its height, header 0 (the panel clips it).

**Text rules**
- LuckiestGuy is uppercase only. Mixed case renders as "THunDeR CaPe" in art-check-gradients.jpg, so upper-case every title in code.
- FredokaOne for everything else. Minimum 14 px.
- Descriptions are white. Ref 34's teal was hard to read at 14 px on yellow and lime.
- A horizontal gradient needs a label that hugs its text: AutomaticSize X with Size scale X 0. On a wide label Mythic showed green only.

**Overlays by surface.** These replace Theme.Overlays (issue #1). StudTile TileSize is about 0.42 of the surface height.

| Surface | Stud TileSize | Stud transparency | Gloss transparency | Halftone |
|---|---|---|---|---|
| Header, 56 px | 24 | 0.15 | 0 | none |
| Card, studded | 20-22 | 0.25 | none | none |
| Card, halftone | none | none | 0.2 | TileSize 72 phone, 96 desktop; transparency 0.62; UIGradient transparency 0.15, 1, 0 at Rotation 60 |
| Price button | 18 | 0.55 | none | none |
| Panel body | 28 | 0.72 | none | none |

Never put studs and halftone on one card. GlossStripe must use ScaleType.Crop: Stretch distorts the 18 degree angle on a wide header. RayBurst on a card: transparency 0.15, square, as wide as the card, centred on the icon, spinning at 18 degrees a second.

## 3. Theme.Icons

Keys match IconRects where a cell exists, so a miss falls back to the atlas. Picked from what the images show. Item, class, cosmetic, resource, upgrade, mode and slot icons stay pixel art in a Well, as the plan says.

```lua
local ICONS: { [string]: string } = {
	-- Currencies
	Gold = "rbxassetid://127099213486402", -- pack Coins/LowPolyCoin: gold coin with $
	Gems = "rbxassetid://17368064384", -- pack Gems/GemIcon: big magenta gem
	Gem = "rbxassetid://17368064384", -- same image for new code
	GemOwned = "rbxassetid://105228528934490", -- ours, same look, safe if the pack id vanishes
	Robux = "rbxassetid://100080995145795", -- ours, white
	Xp = "rbxassetid://15402964203", -- pack Currency/BetaGem: blue four-point star
	-- Navigation
	Shop = "rbxassetid://15403066964", -- pack Menus/Store: red basket, as in refs 31, 34, 35
	Crates = "rbxassetid://88861953496085", -- ours, wood chest
	Classes = "rbxassetid://17368087730", -- pack Stats/Power2: crossed swords
	Locker = "rbxassetid://15402958715", -- pack Menus/Inventory: backpack
	Upgrades = "rbxassetid://110770057885112", -- pack Arrows/Upgrade2: green arrow
	Index = "rbxassetid://127110909372919", -- pack Menus/Index: blue book
	Portal = "rbxassetid://17368164592", -- pack Menus/Portal: swirl
	Play = "rbxassetid://17368164592", -- same swirl, the ModePicker title icon
	VIP = "rbxassetid://16912465495", -- pack Menus/VIP: gold crown
	Settings = "rbxassetid://17368089841", -- pack Menus/Settings: gear
	Gift = "rbxassetid://17368068524", -- pack Menus/Rewards: red gift
	Goal = "rbxassetid://15402908284", -- pack Misc/Locate: red map pin
	Friends = "rbxassetid://17368071983", -- pack Menus/Friends: two block heads
	Bell = "rbxassetid://14895343020", -- pack Menus/Notifications
	Stats = "rbxassetid://15403009775", -- pack Menus/Stats: bar chart
	Trash = "rbxassetid://17368204793", -- pack Menus/Trash
	-- States and marks
	Close = "rbxassetid://17368208554", -- pack Misc/Deny: red X; the CloseX button itself uses a white "X" label
	Plus = "rbxassetid://75590499344429", -- pack Misc/More: green plus
	Minus = "rbxassetid://85181966836773", -- ours
	Check = "rbxassetid://17368190066", -- pack Misc/Accept
	Lock = "rbxassetid://17368080973", -- pack Misc/LockClosed
	Unlock = "rbxassetid://17368081924", -- pack Misc/LockOpen
	Warning = "rbxassetid://83899021818887", -- pack Misc/Warning
	Exclaim = "rbxassetid://15402956142", -- pack Misc/Exclaim
	Question = "rbxassetid://15403140844", -- pack Misc/Question
	SoundOn = "rbxassetid://126420099797067", -- pack Misc/SoundOn
	SoundOff = "rbxassetid://78540890913606", -- pack Misc/SoundOff
	Back = "rbxassetid://17368177673", -- pack Arrows/Back/Undo
	ArrowLeft = "rbxassetid://15403018096", -- pack Arrows/Left
	ArrowRight = "rbxassetid://15403015683", -- pack Arrows/Right
	Redo = "rbxassetid://112809647646818", -- ours
	Revise = "rbxassetid://135554430358602", -- ours
	-- Match and rewards
	Trophy = "rbxassetid://12129301834", -- pack Stats/Trophies/Wins
	Star = "rbxassetid://15403116835", -- pack Stars/Star2
	Sword = "rbxassetid://17368210998", -- pack Stats/Power: really a single sword
	Skull = "rbxassetid://17368093079", -- pack Stats/Kills: really a skull
	LevelUp = "rbxassetid://17368045028", -- pack Arrows/Upgrade: green double chevron
	Heart = "rbxassetid://17368075795", -- pack Stats/Health
	Armor = "rbxassetid://122445882277802", -- ours
	Speed = "rbxassetid://17368052918", -- pack Stats/Speed: red shoe
	Fire = "rbxassetid://15403144723", -- pack Currency/Fire
	-- Gem packs, smallest to largest. Keys differ from display names, so the art follows the amount.
	Pack_GemPouch = "rbxassetid://17368064384", -- "Gem Handful" 55: one gem
	Pack_GemSack = "rbxassetid://15402885986", -- "Gem Pouch" 115: pack Gems/GemPile
	Pack_GemChest = "rbxassetid://15402892798", -- "Gem Sack" 240: pack Gems/GemBag
	Pack_GemVault = "rbxassetid://15402896733", -- "Gem Vault" 500: pack Gems/GemChest
	-- Crates
	Crate_Wood = "rbxassetid://88861953496085", -- ours
	Crate_Gem = "rbxassetid://131282506964372", -- ours
}
```

Not used on purpose: RNG/Wheel and RNG/RNG (they read as a slot, which Aiden rejected); RNG/? Box (an old low-res upload). Menus/Shop is two images: 17368188494 is a calendar and 17368217589 a shopfront, neither used.

## 4. ShopPanel

Keep the panel's current Size (0.9005, 0.958), AnchorPoint (0.5, 0.5) and UISizeConstraint 600x300 to 900x560. HubPanels.Scrim stays under it and takes taps meant for the jump button.

```
ShopPanel                 Body gradient, corner 12, Border 3, ClipsDescendants, stud tile 28
  TitleBar                Size (1,0, 0,56), HeaderBlue, tile 24, gloss Crop
    LipLight, LipDark     3 px and 5 px, ending at the bar's bottom edge; 3 px black line below the bar
    Icon                  Theme.Icons.Shop, (8,3), 44x44
    Title                 "SHOP", LuckiestGuy 34, stroke 3
    WalletPills           anchor (1,0.5), pos (1,-60, 0,24), 230x34; children stay Gold.Amount, Gems.Amount
    CloseButton           anchor (1,0), pos (1,-5, 0,3), 46x44, CloseRed, Label "X" FredokaOne 26, stroke 2.5
  Body                    pos (0,0, 0,59), Size (1,0, 1,-59), transparent
    Scroll                ScrollingFrame, bar 6 px, AutomaticCanvasSize Y, Y only
                          padding L10 R14 T8 B10, UIListLayout gap 8
      StarterPackRow      LO1 CardStarter halftone. Wells, Title, Description, BuyButton
      PassesTitle         LO2 "GAMEPASSES", LuckiestGuy, height 24
      PassRow             LO3 AutomaticSize Y, horizontal list, gap 8
        PassCard_VIP      CardVIP
        PassCard_Gold2x   CardGold2x
      GemsTitle           LO4 "GEMS"
      GemRow              LO5 AutomaticSize Y, horizontal list, gap 8
        PackCard_GemPouch, PackCard_GemSack, PackCard_GemChest, PackCard_GemVault   CardGems, studded
      FeaturedTitle       LO6 "ITEM OF THE WEEK"
      FeaturedCard        LO7 CardFeatured, halftone
      Footer              LO8 existing "Gems never expire"
```

**Sizing that works inside a scroller.** Tested and read back. ScaleWithParentSize fails under an AutomaticSize row (cards collapsed to 113x41), so use FitWithinMaxSize:
- Card Size has scale X and offset Y 500, for example (0.25,-6, 0,500).
- UIAspectRatioConstraint: AspectType FitWithinMaxSize, DominantAxis Width.

| Element | X size | Aspect | 844x390 (panel 760x318) | Desktop (panel width 864 in the mock) |
|---|---|---|---|---|
| StarterPackRow | 1, 0 | 8 | 736x92 | 840x105 |
| PassCard_* | 0.5, -4 | 2.75 | 364x132 | 416x151 |
| PackCard_* | 0.25, -6 | 0.98 | 178x181 | 204x208 |
| FeaturedCard | 1, 0 | 6.6 | 736x111 | 840x127 |
| BuyButton height | | | 44 | 44 |

A real 900 px panel scales those desktop numbers up about 4%.

**Card contents (scale of the card)**
- **BuyButton (all cards):** a TextButton with Text "", children Icon and Label, Lime state, tile 18, lip 3 px. Icon and number only: Robux icon for products and passes, Gold or Gems icon for FeaturedCard. A horizontal UIListLayout centres them. `setText` already writes to a Label child.
- **Name contract:** Amount, BuyButton, Icon, ItemName, Rarity, Slot and EndsIn stay direct children of their card. MetaUI reads them with `card:FindFirstChild(name)`. So FeaturedCard.IconWell is a sibling behind FeaturedCard.Icon, never its parent.
- **StarterPackRow:** three wells height 0.72, Title at x 0.31 y 0.08 size 0.42x0.44 (26 phone, 32 desktop), Description at x 0.31 y 0.52 (14, 16), BuyButton anchor (1,0.5), pos (0.985,0.5), size 0.235x0.6.
- **PassCard_*:** ghost icon at x 0.70 y -0.15 size 0.55x1.3, transparency 0.72, rotation -8, below the rays. Rays centred at x 0.18. Icon height 0.72 at x 0.03. Title x 0.33 width 0.64 (26, 32). Description x 0.33 y 0.33 (14, 16). BuyButton anchor (0.5,1), pos (0.65,0.95), width 0.42.
- **PackCard_*:** Amount at top, height 0.27, two lines (16, 18, stroke 1.8). Rays centred at y 0.51, 1.0 of the width. Icon 0.40 of the width. BuyButton anchor (0.5,1), pos (0.5,0.97), width 0.92.
- **FeaturedCard:** IconWell height 0.8 at x 0.015, pixel Icon inside its bounds. ItemName x 0.17 y 0.08 (24, 28). Rarity x 0.17 y 0.52, hugging its text. Slot follows it. EndsIn top right (14, 16). BuyButton anchor (1,1), pos (0.985,0.93), width 0.34. Header "THIS WEEK" moves up into FeaturedTitle and is hidden.

**Gating and copy**
- StarterPackRow, PassesTitle and PassRow stay Visible=false until a real id and live price exist. The list closes the gap. A Studio-only ShopPreview shows them inert.
- Proposed copy, pending Aiden's OK with the prices: "150 Gems, a cape and a title. One per account." / "VIP tag and +10% match XP" / "Doubles the gold you earn in matches". No "limited time" wording and no struck-through prices.

## 5. CrateReveal storyboard

Keep Crate, Glow, Item, ItemName, Rarity, Refund, WearButton, NiceButton. Add Rainbow, Rays, Crate.Beams.Beam1-5, ItemGlow, Sparkles (pool of 40 ImageLabels), Flash.

**Layers, back to front:** Dim, Rainbow, Glow, Rays, Crate (Beams are children of Crate, so they drop and shake with it), ItemGlow, Item, Sparkles, ItemName, Rarity, Refund, WearButton, NiceButton, Flash.

**Before t=0:** preload all four chest sprites on hub load. A Closed-to-Open swap on an unloaded image shows an empty frame. Drop is a new Theme.Motion row: 0.35 s, Back, Out.

**Identical for every rarity until the lid opens (t=1.25):**

| t (s) | What happens | Motion | Sound |
|---|---|---|---|
| 0.00 | Overlay shows; Dim #0A0C1A transparency 1 to 0.18; wallet display frozen | 0.2 s Quad Out | |
| 0.00 | Glow neutral: ImageColor3 #FFF2A6, transparency 0.55 | | |
| 0.10 | Closed chest drops from above the screen to its rest | Drop: 0.35 s Back Out | CrateShake starts at 0.45 |
| 0.45-1.25 | Four shakes, Rotation ±3, ±5, ±7, ±9, 0.2 s each; scale 1 to 1.06 | fixed pattern | |
| 1.25 | Image swaps to Open; Flash white transparency 0.55 to 1; chest squash 1.08 to 1 | Flash 0.15 s; Pop | CrateOpen |

**After the lid opens, by rarity:**

| t (s) | What happens | Motion | Sound |
|---|---|---|---|
| 1.25-1.55 | Glow takes the rarity tint; beams grow from height 0; Rays and Rainbow fade in | 0.3 s Quad Out | |
| 1.35-1.95 | Item rises from the chest mouth in an arc, scale 0.2 to 1, rotation -10 to 0, sparkles along the path | 0.6 s Quad Out; scale Back Out | |
| 1.95 | Item lands with scale 1.12 to 1; sparkle burst; bloom pulse; ItemName pops | Pop | Reveal<Rarity> |
| 2.10 | Rarity pops. On a duplicate, Refund pops and the refund flies to the wallet | Pop | CoinTick |
| 2.30 | WearButton and NiceButton settle in; wallet display released; BigRoll announcement allowed | Settle | |

| Rarity | Glow, ItemGlow | Beams | Rays (tint, transparency, deg/s) | Rainbow transparency | Sparkles | Bloom peak |
|---|---|---|---|---|---|---|
| Common | #B8B8B8 | 2, #FFFFFF | none | hidden | 6 | none |
| Uncommon | #7FDC6A | 3, #BFF5B0 | #7FDC6A, 0.7, 12 | hidden | 10 | none |
| Rare | #5AA9FF | 4, #A8D4FF | #5AA9FF, 0.5, 18 | hidden | 16 | 0.2 |
| Epic | #C07BFF | 4, #E0C2FF | #C07BFF, 0.35, 18 | hidden | 24 | 0.35 |
| Legendary | #FFB02E | 5, #FFD24A | #FFE17A, 0.25, 24 | 0.45 | 32 | 0.5 |
| Mythic | #FF5A8A | 5, one per rainbow hue | #FFFFFF, 0.15, 30 | 0 | 40 | 0.7 |

Beam rotations: 2 beams ±14; 3 beams -24, 0, 24; 4 beams -38, -14, 12, 36; 5 beams -44, -22, 0, 22, 44.

**Rules**
- A tap after t=0.2 jumps to the t=2.30 frame and plays the reveal sound once. A new Roll does the same to the current reveal.
- Only the real item and the real refund appear. There are no fake items and no rarity ladder.
- Until t=1.25, nothing differs by rarity: shake, length, Glow and sound are all identical.
- New Audio rows needed: RevealCommon and RevealUncommon. Proposal: reuse verified id 9126073001 at Speed 0.9 and 1.05. Aiden's ears are the check.
- ReducedMotionEnabled: no shake (scale only), no Flash, no bloom, Rays still. Low-end devices: 16 sparkles at most (Theme.Fx.ReducedSprites), Rays still.

**Geometry (scale of the CrateReveal frame, sizes RelativeYY unless noted)**

| Element | Anchor | Position | Size | Max px |
|---|---|---|---|---|
| Crate | 0.5, 1 | 0.5, 1.03 | 0.74 | 460 |
| Crate.Beams | | 0.457, 0.623 of Crate (the chest mouth) | 0 | |
| BeamN | 0.5, 1 | 0, 0 | 0.38 x 0.97 of Crate, not RelativeYY | |
| Rainbow | 0.5, 0.75 | 0.5, 0.60 | 1.9 x 0.95 | 1100x550 |
| Rays | 0.5, 0.5 | 0.5, 0.40 | 1.2 | 900 |
| Item | 0.5, 0.5 | 0.5, 0.42 | 0.30 | 220 |
| ItemGlow | 0.5, 0.5 | 0.5, 0.42 | 0.62 | 440 |
| ItemName | 0.5, 0 | 0.5, 0 | 0.7 x 0.13, not RelativeYY | text 34 phone, 44 desktop |
| Rarity | 0.5, 0 | 0.5, 0.125 | AutomaticSize X, height 0.09 | text 22, 26 |
| Refund | 0.5, 0 | 0.5, 0.215 | 0.5 x 0.07, not RelativeYY | text 16, 18 |
| WearButton | 0.5, 1 | 0.30, 0.97 | 0.15 wide, 44 high | |
| NiceButton | 0.5, 1 | 0.70, 0.97 | 0.15 wide, 44 high | |

- Item keeps the atlas with ResampleMode Pixelated.
- ItemGlow uses the existing soft glow 100581360299627.
- Item arc: from the chest mouth (about 0.487, 0.75 at 844x390), control point (0.5 ± 0.10, 0.10), to its rest.
- On a duplicate WearButton hides and NiceButton centres at 0.5.
- WEAR is Lime, NICE is ButtonOwned blue.
- NICE's right edge is 654 px at 844x390, clear of the jump zone that starts at 664.

## 6. Hotbar and hearts

**MatchHud.Hotbar.Slot1-9** (tested in art-check-gradients.jpg). Names stay: Border, Icon, Swatch, Count, Key. Border stays a UIStroke.
- Slot background white with a UIGradient of Well colours, corner 8.
- Add Sheen: Frame, white, transparency 0.88, inset 3 px, height 0.42, corner 6, under Icon.
- Add SelectScale: UIScale, 1.08 when selected, motion Pop. Layout does not move.
- Meta.MatchHud rows: IdleStroke Color #000308, Thickness 3. SelectedStroke Color #FFE24A, Thickness 4.
- Key: FredokaOne, top left, 14 px, stroke 1.5. Count: FredokaOne, bottom right, 18 px, stroke 2.
- Icons stay pixel art from the atlas. The Well colours are lighter than the current #141822 so dark swords read.

**MatchHud.Hearts.Heart1-10 and ArmorRow.Armor1-10.** Names stay.
- Each one: BackgroundTransparency 1, Image from Theme.Icons.Heart or Theme.Icons.Armor via SetIcon.
- Its Border child stays but Enabled=false: a stroke on an ImageLabel draws a square around the heart.
- `fillRow` must change. It writes BackgroundColor3, which is invisible now. Filled: ImageColor3 white, ImageTransparency 0. Empty: ImageColor3 #3A3A46, ImageTransparency 0.25.
- A heart that empties pops: UIScale 1.25 to 1, motion Pop. The existing shake stays.
- Layout, so hearts read at phone size and stop touching:
  - Hearts: Size (1.241,0, 0.068,0), UISizeConstraint max 538x30, Position stays (0.5,0, 1,-94). Heart step 0.056 of the row width.
  - ArmorRow: Size (1.241,0, 0.06,0), max 538x26, Position (0.5,0, 1,-126). Same step.

────────────────────────────────────────────────────────────────

PRINCIPLES CHECK:
- 1 World first: RISK — this run builds panels and a reveal, not world interface; the reveal is a moment and the shop is a real list, so neither goes against it.
- 2 Show, don't tell: PASS — every pack, pass and currency has its picture; the crate rarity shows in beams, rainbow and colour before the words.
- 3 Every action answers back: PASS — the storyboard gives every beat a motion and a sound. Not played yet, static frames only.
- 4 One clear goal: PASS — not touched here; the GoalChip stays and gets a pin icon.
- 5 The fair is alive: PASS — not touched here; no art hides the world beyond the modal scrim.
- 6 Players' words: PASS — all spec copy is player copy: Gems, Gold, "One per account", "New item in 3d".
- 7 Phone first: RISK — fit and 44 px targets are read back from a simulated 844x390 mock with the top bar and jump zone ghosted; no real phone has seen it.
- 8 Calm, kind and honest: PASS — same length and shake for every rarity, only the real item, no reel, no fake scarcity, close as visible as buy.
- 9 Test hooks never shape the UI: PASS — every name contract is kept; new elements get descriptive Names; visible text is not a hook.

HANDOFF:
- this report, SPEC section: 4 surfaces, 1 storyboard, 1 open question (issue #5)
- Theme.Art, Theme.Icons <- paste rows from sections 1 and 3 : luau-scripter | no motion | no sound | no fx
- Theme.Overlays <- table in section 2 : tokens by surface | luau-scripter, before any look capture
- ShopPanel.TitleBar.CloseButton <- MetaUI closePanels : close | motion leave | sound UiClose | fx none
- PackCard_*.BuyButton <- Store_PromptProduct, Robux price from GetProductInfo : prompt only, Gems granted in ProcessReceipt | motion Press | sound UiTab | fx none
- FeaturedCard.BuyButton <- Store_Buy, view().Store : buy or OWNED | motion Press | sound BuyGold or BuyGems | fx Medium burst
- PassCard_*, StarterPackRow <- real id and live price only : hidden until Aiden's OK | motion none | sound none | fx none
- CrateReveal.* <- Meta.Result "Roll" : section 5 | motion Drop, Pop, Settle | sound CrateShake, CrateOpen, Reveal<Rarity> | fx Rays, Beams, Rainbow, Sparkles, Flash, bloom
- Hotbar.Slot*.Border, SelectScale <- Hotbar.GetState selected : section 6 | motion Pop | sound none | fx none
- Hearts.Heart*, ArmorRow.Armor* <- Humanoid health, Armor attribute : fillRow writes ImageColor3 | motion Pop | sound Hit | fx none

ISSUES:
#1 [HIGH]: Theme.Overlays predates the art
Location: game.ReplicatedStorage.Shared.Theme, Overlays and RayBurst rows
Expected: Stud TileSize 18-28 and transparency 0.15-0.72 by surface, GlossStripe Crop at transparency 0-0.2, RayBurst transparency 0.15.   Actual: StudTile TileSize 40 at 0.82, GlossStripe Stretch at 0.55, RayBurst 0.3, one token per art key.
Impact: studs nearly vanish and the gloss angle flattens on headers, so the look slice misses the references even with correct art.
Fix: luau-scripter — replace with the section 2 table and let artLayer take a surface key.

#2 [MEDIUM]: SetIcon cannot detect a vanished pack id
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit, UIKit.SetIcon
Expected: a vanished id falls back to the atlas (the plan's promise).   Actual: a Theme.Icons hit sets the image and returns true, so a deleted asset shows blank with no error.
Impact: if an uploader deletes an image, that icon goes blank for every player.
Fix: luau-scripter — check IsLoaded or a PreloadAsync status callback for pack rows and treat a failure as a miss. Keys with no atlas cell (Robux, Plus, Check, Trophy, Sword, Skull and others) need an atlas or GemOwned-style fallback too. Preload only icons in use: PreloadAsync loads the texture.

#3 [MEDIUM]: Mythic text gradient needs a label that hugs its text
Location: UIKit.SetTextGradient with GradientRotation.Mythic 0
Expected: the whole rainbow across the word.   Actual: on a wide label only the middle stop shows (art-check-gradients.jpg, "MYTHIC" in green).
Impact: a Mythic pull shows the wrong colour at its biggest moment.
Fix: experience-designer or GUI worker — build every rarity label with AutomaticSize X as in section 5; luau-scripter — set it in SetTextGradient when the rotation is horizontal.

#4 [MEDIUM]: LuckiestGuy breaks on lowercase
Location: UIKit.ThickText with FontKey "Title"
Expected: clean capitals.   Actual: "Thunder Cape" renders as "THunDeR CaPe".
Impact: item names and panel titles look broken.
Fix: luau-scripter — upper-case the text whenever the font is Title, including text written at run time such as ItemName.

#5 [LOW]: The words say crate, the art is a chest
Location: MetaConfig Crates rows "Wood Crate", "Gem Crate"
Expected: words and picture agree.   Actual: Aiden chose a chest burst; the labels still say Crate.
Impact: a small mismatch, nothing breaks.
Fix: architect — ask Aiden with the look slice; I left the words alone.

NOT VERIFIED:
- Motion, sound and pacing: only static frames were seen, because this run had no play session. The storyboard timings are design values until the look slice plays them.
- Sound: nobody has heard the reveal rows. RevealCommon and RevealUncommon are proposals and are not in Meta.Audio yet.
- Phone: simulated sizes in Edit, no real device.
- Touch: the Scrim taking taps over the jump button is read from its Active property, not tried on touch.
- Pack image sizes and texture memory: not measured. CreateEditableImageAsync refused with no permission. Our art adds 10.4 MB to the 79.9 MB in use; 41 pack ids add an unknown amount. Re-measure against the 160 MB budget in play.
- Console: my size probe logged "Asset 17368064384 is not allowed to be forked". It came from that one probe and does not affect normal image use.
- Spec values that differ from what was rendered: TitleBar 56 and CloseButton 46x44 (mock used 52 and 44x41, too short for a 44 px target); Beams as children of Crate (mock had them as siblings at the same place and size); heart step 0.056 and the new Hearts and ArmorRow sizes (computed, not rendered); WEAR and NICE at 0.30 and 0.70 were rendered at desktop only, the 654 px edge at 844x390 is arithmetic.
- One capture was overlapped by a _VW_KitTest ScreenGui I did not create, probably the scripter's, until I raised my own DisplayOrder. I did not touch it, and it has since gone; I did not remove it.
- Nothing was committed, saved or published.

WAITING ON AIDEN:
- None new. The pricing and questionnaire asks in the plan stay with the Game Master at the step 2 gate.

READY FOR REVIEW

────────────────────────────────────────────────────────────────

=== EXPERIENCE REPORT ===
Run: voxelwars v1, cartoon UI round, look slice GUI
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-ui-art.md
Mode: build

SUMMARY: The look slice is built in Edit from Theme and UIKit: ShopPanel, CrateReveal, hotbar, hearts and armor. The pixel UI is backed up, and the mobile check finds 0 issues on every ScreenGui. It has not run in play yet. The scripter needs the three changes under SCRIPTER MUST KNOW, chiefly the beam sizing.

BUILT:
- Chunks in T-Interactive/games/voxelwars/ui/: 21-backup.luau, 22-shop.luau, 23-crate-reveal.luau, 24-hotbar-hearts.luau, each starting with the place assert. 99-mobile-check.luau is extended.
- Backup: ServerStorage.UIBackup_Pixel holds the four ScreenGuis, 1678 descendants, no scripts. A second run skips.
- Replay: 23 was replayed from its final text. 24 ran twice with MatchHud staying at 274 descendants. 22 destroys and rebuilds; it ran once, from its final text.
- New art: LightBeamPivot 91950997458872 (64x512), PreloadAsync checked. Recorded in art/uploaded-ui.json and content/assets.json. tools/ui-art/make_ui_art.py draws it.
- Name contract: read back with no problems, covering sections 4, 5 and 6, including the hidden rows and Border as a UIStroke.
- Mobile check: 0 issues at 844x332 and 1920x1022 on HubHud, all 7 panels, all 8 moments and MatchHud. ShopPanel also checked with every hidden row shown (119 elements). Longest real text fits: wallet "1,234,567", item name "Falling Leaves".
- Gate: mirror-gate passed, all gates clean. No script Source written.
- Temporary GUI destroyed. StarterGui holds HubHud, HubPanels, Moments and MatchHud only. Studio stayed in Edit; nothing saved or published.
- Captures in T-Interactive/games/voxelwars/art/look-ui-art/:
  - slice-shop-phone.jpg: 844x390; left column has every row shown, right column is the real saved state (host 795 wide, so its right edge is cut)
  - slice-shop-desktop.jpg: 900x560 panel, every row shown
  - slice-reveal-final.jpg: Mythic and duplicate Rare at 844x390, Legendary at desktop height, final positions
  - slice-reveal-hud-phone.jpg, slice-reveal-hud-desktop.jpg: hotbar, hearts and armor. Their reveal frames predate the last position fixes.

SCRIPTER MUST KNOW:
1. **Beams.** Crate.Beams is a zero-size frame at the chest mouth, as specified, so its AbsolutePosition is the item's start point. Beam1-5 use the new LightBeamPivot image:
   - Keep AnchorPoint (0.5, 0.5) and Position 0,0. Do not set AnchorPoint (0.5, 1): a GuiObject rotates around its centre, so the foot would swing off the chest. My spec had this wrong.
   - Size at run time in offset: width 0.38 x Crate width, height 2 x 0.97 x Crate width, because the image's lower half is empty. Theme.Reveal.Beam.HeightShare 0.97 needs doubling where it sets Size. Grow by tweening Size.Y from 0.
2. **Crate.Image is saved empty.** Set it from Theme.Art before showing, as you planned. Rays is saved with no spin attribute, so spin it with UIKit.SpinRays. ShopPanel's card rays and BuyButtons carry the kit attributes, so they need UIKit.BindTree on HubPanels.
3. **NICE stays at 0.70 on a duplicate.** Do not centre it as section 5 said: centred, it covers the chest's lock (capture checked). The thumb position also stays put.

CHANGED FROM THE SPEC, AND WHY:
- TitleBar: radius 12, with TitleBarFill behind its lower corners repeating the bottom bands, and a separate HeaderLine. Its Border is removed because a stroke would curve at the lower corners. As you asked; zoomed capture shows round tops and a square lower edge.
- BuyButton: no UIListLayout. It would catch the kit's overlay, and Icon and Label must stay direct children for setText and SetPrice. Instead Icon is anchored just left of the Label's centre, so the pair reads as centred. SetPrice leaves Icon's Position alone, so this survives. Kit buttons built elsewhere still have the icon at the far left; moving this into UIKit would keep them consistent.
- FeaturedCard: BuyButton width 0.26, not 0.34, so the pair stays near centre. Header "THIS WEEK" is gone; FeaturedTitle replaces it and MetaUI never read it.
- StarterPackRow: Icon, Icon2 and Icon3 are direct children above Well1-3. Icon2 and Icon3 show the atlas Slot_Cape and Slot_Title until the real items exist.
- Scroll: inset 2 px right and 6 px bottom, so a card or the bar cannot poke past the panel's lower corners.
- Crate: Position (0.5,0, 1,8), not scale 1.03. With the 460 px cap, the scale cut the chest's foot on tall screens.
- Rarity y 0.145, height 0.075; Refund y 0.225; ItemName bottom-aligned, Rarity top-aligned. At 0.125 Rarity touched the name on tall screens.
- WearButton and NiceButton: Size (0.15, 0.12) with a 44 minimum and 200x56 maximum, not a fixed 44 high, so they grow on desktop.
- 99-mobile-check: reveal light layers and the chest may bleed past the safe area on purpose, and a kit button's icon is judged against its glyphs, not its Label box.

NOT VERIFIED:
- No play session, by instruction, so MetaUI's renderers and the scripter's new code have not run against this GUI. The contract check was static.
- Beam and hearts states in captures are set by hand on clones, as the script should set them.
- Phone sizes are simulated; no real device, and touch was not tried.
- Texture memory: not re-measured with this GUI loaded.
- Until the scripter's wiring lands, MatchHud's fillRow still writes BackgroundColor3, which is now invisible, so hearts will always look full.

WAITING ON AIDEN:
- None new. His look approval is the step 2 gate after the slice plays.

READY FOR REVIEW
