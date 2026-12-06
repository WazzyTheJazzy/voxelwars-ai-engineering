<!-- Filed by the Game Master from luau-scripter's hand-back (its harness forbids report files), 2026-11-13. Condensed. -->
# Slice 10 E2 part 2: W stills, room, cards and hub (55 stills in reports/v1/wardrobe-art/s10-w/)

Session: PC check 21:31:03 UTC (Studio in front, no game, RobloxPlayerBeta handle 0); lock "s10-w1 1794605573"; play about 21:33-22:14; Client RenderStepped 46/s, viewport 2554x1153. Display slept 21:48:31-22:06:07 (Windows 15-minute timeout; no input sent; W3 redone after real input returned). No script or world edits, no save, no publish, no TestCall.

- t152Begin { stills = true } ok (wear Cape_Starfall, Outfit_Knight_SquiresGambeson, Head_PrismHalo; nothing granted). DevKitSale and DevBundleSale set as kitBegin does (needed for the product-only Champion Hat/Cape and the 8 Kit outfits to show), set back to nil before t152End.
- Room driven by real clicks through user_mouse_input on its own buttons (LockerButton, Sections chips, Groups tabs, ItemCard_<id>, StageControls Front/Side/Back, MatchLookToggle, CloseButton); Controllers.Wardrobe._Act is not reachable from execute_luau.
- Mid-session wear changes by metaGrant wear only (undone by t152End).
- t152End {"ok":true,"chestHeadLocked":true,"recovered":false,"restored":true,"marks":0,"hub":true,"probes":0,"removed":0,"lockedHead":"Head_FlameHalo","restore":"ok","differences":[]}; camera Custom; 0 WardrobeClone; profile at the baseline (Gems 2145, Head_KnightHelm, Cape_Emerald, Outfit "", HubGold 38982, Builder).
- End state in Edit: lock nil, 146 scripts = mirror (aggregate 3059338621), no strays, no Dev* attribute, VoxelTest WardrobeUi99 only, Workspace 2012.

## Stills
- W1 Head shot (17): all 16 hats; Stargazer (plus a Side frame) and Champion Hat tops whole in frame (board issue #7 fine).
- W2 Back shot (16): all 14 capes, the Frost Cape on the Trail lap, and a Thunder idle-stretch frame kept as evidence for issue #1.
- W3 Outfit shot (16): all 8 outfits front and back with "In a match as <class>" on (outfit under its class gear, no hat or cape).
- W6 (3): hat, cape and outfit card grids: every icon whole, cape cards show the outside, product-only cards locked.
- W7 (3): hub plaza in Stargazer Hat, Phoenix Cape, Scout outfit: walking (rear three-quarter) and two idle-sway frames 3.2 s apart.

## Issues (art findings; nothing fixed)
- #1 MEDIUM: the default cyan shirt shows at the torso side next to the near arm on the class outfits from any rear three-quarter (clearest w3-Outfit_Tank_BulwarkBrigandine-back.jpg, w7-walk-rear34-plaza.jpg; whole side in w2-Cape_Thunder-stretch.jpg). Game Master confirmed by eye. Filed R2-S10-OUTFITGAP; cause being diagnosed.
- #2 LOW: a thin blue line of the base trousers between the legs (w3-Outfit_Knight_SquiresGambeson-front.jpg, w3-Outfit_Scout_TrailRanger-back.jpg).
- #3 LOW: Bolete Cap, a faint light outline on the cap top (texture seam?) (w1-Head_BoleteCap.jpg).
- #4 LOW: Plaid Cloak, the white collar roll's end sticks out past the shoulder (w2-Cape_PlaidCloak.jpg).
- #5 LOW: "Asset content representation is being generated" console lines for all 38 wear texture ids; every texture drew.
- #6 INFO: the display slept mid-session (15-minute timeout).
- #7 INFO: no probe passthrough to Wardrobe._Act (real clicks used).
- #8 INFO: "In a match as" on the card of an outfit already worn uses the equipped class (correct by A3; may surprise a player).
- #9 INFO: the Drop Trail ribbon crosses moving capes seen straight from behind.
- #10 INFO: the room's Back shot frames capes small (about 230 x 300 px of 2554 x 1153).
