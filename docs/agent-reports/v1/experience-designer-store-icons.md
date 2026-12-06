=== EXPERIENCE REPORT ===
Run: voxelwars store icons (small art job)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-store-icons.md
Architecture: none (art job named in the Game Master's prompt)
Mode: build

SUMMARY: Three original Creator Hub store icons are on disk, not uploaded. The Starter Cape and the Pioneer title each have their own pixel icon, uploaded and recorded, not yet wired. No script, GUI or world change; no play session, Save or Publish.

SPEC: none

BUILT:
- Store icons (512x512 PNG, transparent corners, not uploaded; the Game Master uploads them to Creator Hub):
  - art/ui/store/VIP.png: gold crown on purple.
  - art/ui/store/Gold2x.png: gold coin with "2X" on green, the hue of Theme CardGold2x.
  - art/ui/store/Starter.png: gem and open cloak on warm orange; cloak body is #F2A201, gem uses Icon_PurpleGem's facets.
  - Tool: tools/ui-art/make_store_icons.py (imports make_ui_art.py's helpers). Re-run gives identical bytes (sha256 checked).
  - Only text anywhere is "2X", drawn as strokes. No price, no Robux mark.
  - Judged by eye at 512, 150 and 64 px, as rounded squares and circle-cropped.
  - Subjects stay inside the inscribed circle (the tool fails the run otherwise): reach 482, 474 and 489 of 492 on the 1024 grid.
- In-game icons (16x16 pixel art, 128 px nearest x8, tools/ui-art/make_item_icons.py, using the atlas's own cape() and ribbon()):
  - art/icons/items/Cos_Cape_Starter.png: key Cos_Cape_Starter, rbxassetid://134675149972316.
  - art/icons/items/Cos_Title_Starter.png: key Cos_Title_Starter, rbxassetid://136072740582002.
  - Compared by eye beside every atlas cape and title on the Well, Pill and CardStarter colours. The existing Item_ PNGs did not change (git status).
- Upload: Studio MCP upload_image from art/ on 127.0.0.1:8765. Server stopped after; port confirmed closed.
- Load check: ContentProvider:PreloadAsync in Edit returned Success for both new ids and for a known-good control id.
- Recorded: art/uploaded-ui.json (2 rows, note) and content/assets.json (2 verified ids, note). Both parse as JSON.
- Mobile check: not applicable, no GUI built. Console clean: yes (three ready lines, no errors).

FINDINGS FOR THE TASK:
- Cape colour: MetaConfig row Cape_Starter uses Color = hex("#F2A201"), read from Studio's live source (line 1345) and the mirror. The icon's body is exactly that. It is not Autumn (#E07A2E) or Phoenix (#FF7A2E); a pale hem and a magenta gem clasp also separate it from them. The hem and clasp are icon details only: the in-world cape is one flat colour.
- Cape cell source: cape cells come from tools/icons/make_icons.py, not make_skins.py --icons (that script draws only the Skin, Hair and Eyes icons).
- Titles: IconRects has one cell per title (Cos_Title_Rookie to Cos_Title_Completionist), so Pioneer got its own. Its row id is Title_Starter, so MetaUI asks for key Cos_Title_Starter. The atlas colours titles by rarity, and Epic is already Untouchable's colour, so Pioneer keeps the Epic ribbon and adds an amber star.
- Scope note: the brief named only the cape for upload. I uploaded the title icon too, because an icon with no id cannot be wired. It is one unused image on Aiden's account if you decide against it.

PRINCIPLES CHECK:
- 1 World first: PASS — not affected.
- 2 Show, don't tell: PASS — each store icon carries its meaning in a picture; the cape and title get their own art instead of a borrowed cell.
- 3 Every action answers back: PASS — not affected.
- 4 One clear goal: PASS — not affected.
- 5 The fair is alive: PASS — not affected.
- 6 Players' words: PASS — "2X" only.
- 7 Phone first: PASS — store icons read at 150 and 64 px; in-game icons not yet seen at real well size in a client.
- 8 Calm, kind and honest: PASS — no price, offer or scarcity text on any icon.
- 9 Test hooks never shape the UI: PASS — keys follow the existing "Cos_" .. row.Id lookup.

HANDOFF:
- none: 0 elements, 0 moments. Wiring for luau-scripter, in ReplicatedStorage.Shared.Theme:
- Theme.Icons.Cos_Cape_Starter <- "rbxassetid://134675149972316"
- Theme.Icons.Cos_Title_Starter <- "rbxassetid://136072740582002"
- Keep both ICON_FALLBACK rows (they still serve if an image fails to load) and update their comment "No art of their own yet".
- See issue #1 for the resample change.

ISSUES:
#1 [MEDIUM]: Cos_ rows in Theme.Icons render soft
Location: StarterPlayer.StarterPlayerScripts.Controllers.UIKit showIcon; ReplicatedStorage.Shared.Theme PixelIconPrefix
Expected: the new icons look as crisp as the atlas capes beside them (Pixelated).   Actual: PixelIconPrefix = "Item_", so a Cos_ key with a Theme.Icons row gets IconResample.Full (Default), while the atlas capes around it use Pixelated.
Impact: in the Locker the Starter Cape would look blurrier than its neighbours.
Fix: luau-scripter — have showIcon also treat these keys as pixel art, for example a second prefix "Cos_". Every other Cos_ key has no Theme.Icons row and already takes the atlas path, so nothing else changes.

#2 [LOW]: Starfall icon does not match its row (found in passing, already there)
Location: tools/icons/make_icons.py line 426; MetaConfig Cape_Starfall
Expected: icon and in-world colour agree.   Actual: icon #7A4FD0, row #2A2A5A.
Impact: the Locker shows a purple cape that is navy in the world.
Fix: experience-designer or Game Master — decide which is right; changing the icon needs a new atlas cell or a standalone row.

NOT VERIFIED:
- Neither icon has been seen in a running client, in the Locker or in StarterPackRow's wells. They are not wired, and this run allowed no play session.
- The circular crop is from my memory of Roblox's pass thumbnails, not checked this run. The art is safe either way.
- Creator Hub moderation of the three store icons is untested.

WAITING ON AIDEN:
- None

READY FOR REVIEW
