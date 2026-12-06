# Hooked After Dark v4: asset spec (the contract between the Blender assets and the game code)

The game code loads assets **by exact name** from `ReplicatedStorage.Assets` after the developer imports them with Studio's 3D Importer. If an asset is missing, the game falls back to primitive parts. **Names, orientation and pivots therefore matter more than anything else.**

## Art direction
- **Style:** stylized low-poly toy, like popular Roblox simulators (Pet Simulator, Steal a Brainrot). Chunky readable silhouettes, bevelled/rounded where cheap, big cartoon eyes on creatures, flat-shaded colors from the shared palette. No realism and no thin, fiddly geometry.
- **The fish are "brainrot" characters:** a cartoon fish fused with an everyday object (food, shoe, appliance). They're absurd, instantly readable and funny. Big expressive eyes (white sclera, black pupil, small white highlight). The object should be the half you notice first.
- **Higher rarity means more spectacle:** more parts, accessories and a more dramatic silhouette (crowns, wings, lights).

## Technical rules (Roblox import)
- **One mesh object per asset**, all modifiers applied and transforms applied. Object name = asset name. Exception: assets listed as separate glow/glass parts are their own assets.
- **≤ 8,000 triangles per asset** (Roblox hard limit is 20k; most props should be 300–3,000).
- **Units:** 1 Blender unit = 1 stud. The code rescales anyway, but keep proportions right.
- **Origin** at the center of the bounding box, unless the asset says otherwise.
- **Orientation:** Blender is Z-up and Roblox is Y-up. The glTF exporter converts (+Y up in glTF). Model so the asset's **front faces Blender −Y**, which becomes Roblox −Z, Roblox's "forward" for LookVector.
  - Fish: head toward the front (−Y in Blender), back/dorsal toward +Z (up).
  - Rods: lie along the front axis. The **tip points front (−Y in Blender)** and the handle/reel end is at the back.
- **Color:** a single material using the shared palette texture `assets/shared/palette.png` (8×8 cells, 16 px each; colors and UV cell centers are in `assets/shared/palette.json`). Each face's UVs go **inside one palette cell**. Collapsing all of a face's UVs to the cell center is fine. No vertex colors and no other textures.
- **Export** each asset as **GLB** (embedded palette texture, +Y up, apply modifiers) to `assets/<group>/glb/<AssetName>.glb`. Also keep the generating Python script(s) in `assets/<group>/src/`, so everything is reproducible with `blender -b -P script.py`.
- **Preview:** render a 512×512 PNG per asset to `assets/<group>/preview/<AssetName>.png` (3/4 view, neutral background), plus one contact sheet `assets/<group>/preview/_sheet.png` with all assets of the group, labeled.
- **Manifest:** `assets/<group>/manifest.json`, a list of `{ "name", "category", "tris", "size": [x,y,z] in Roblox axes (studs), "notes" }`.

## Group A: fish (17), `assets/fish/`
Normalize every fish to about **4 studs long** (nose to tail). Tiers are in brackets; the descriptions are the fusion idea.

| Asset name | Tier | Design |
|---|---|---|
| Fish_ToastiniTroutini | Common | Trout whose body is a slice of toast (crust edges), butter pat on top |
| Fish_SockeyeSockaroni | Common | Salmon wearing a striped tube sock over its back half |
| Fish_BubblegumGuppino | Common | Small pink guppy blowing a big bubblegum bubble |
| Fish_PicklePerchio | Common | Perch that is a bumpy green pickle with fins |
| Fish_CroissantoCarpo | Rare | Carp body made of a curled croissant (segmented crescent) |
| Fish_SneakerinoSalmone | Rare | Salmon with its body inside a chunky sneaker (laces, white sole) |
| Fish_DonuttoDorado | Rare | Golden dorado shaped as a ring donut with pink icing and sprinkles |
| Fish_PizzarelliPikeroni | Epic | Pike whose body is a long pizza slice (pepperoni circles, cheese drips) |
| Fish_CappuccinoCatfisho | Epic | Catfish sitting in a coffee cup, foam head, long whiskers |
| Fish_BurgerfinBassolini | Epic | Bass between burger buns (lettuce, cheese, tomato layers) |
| Fish_TostapaneTunarino | Legendary | Chunky tuna that is a chrome toaster, two toast slices popping out like fins |
| Fish_RockettoSwordfino | Legendary | Swordfish fused with a rocket: fins = rocket fins, exhaust nozzle tail, glow_orange flame |
| Fish_DiscoballAngleroni | Mythic | Deep-sea anglerfish, mirror disco ball as the lure, sharp teeth |
| Fish_FridgeonFlounderini | Mythic | Flat flounder that is a retro fridge (door handle, magnets), both eyes on one side |
| Fish_TrumpettoSharkatino | Brainrot God | Shark playing / fused with a brass trumpet, sunglasses |
| Fish_LurkerinoLarvissimo | Brainrot God | A cute baby version of the lake monster: dark round body, huge glowing yellow eye, tiny teeth, stubby tentacles |
| Fish_PescatriceSuprema | Secret | Regal golden fish, crown, royal red cape, jewel on forehead, most detailed |

## Group B: world, rods, monster and props, `assets/world/`
Sizes are in studs (Roblox X × Y × Z, where Y is up).

| Asset name | Category | Size (approx) | Design / notes |
|---|---|---|---|
| Rod_Twig | rod | 0.5 × 0.5 × 7 | Knobbly stick, string guides, tiny reel. Tip front. |
| Rod_Oak | rod | 0.5 × 0.6 × 7 | Polished wood, brass reel |
| Rod_Fiberglass | rod | 0.5 × 0.6 × 7 | White/blue segmented rod, cork grip |
| Rod_Carbon | rod | 0.5 × 0.6 × 7 | Black carbon, red accents, big reel |
| Rod_Lantern | rod | 0.6 × 0.8 × 7 | Wood rod with a small lantern hanging near the tip (glow_yellow) |
| Rod_Abyss | rod | 0.6 × 0.9 × 7.5 | Dark purple, tentacle wrapped, glowing cyan eye on the reel |
| Lurker_Head | monster | 26 × 22 × 28 | Huge dark (dark_teal/charcoal) monster head: wide jaw with jagged bone teeth, bumpy skin, fins/frills. Face front. Leave eye sockets EMPTY (eyes are separate). |
| Lurker_Eye | monster | 6 × 6 × 3 | One eyeball: glow_yellow with a vertical black slit pupil. The code places two and makes them Neon. |
| Dock_Deck | dock | 10 × 1 × 10 | Tileable plank deck square (visible plank gaps, nail dots). Origin center. |
| Dock_Post | dock | 1.4 × 20 × 1.4 | Round wooden pile with rope wrap near the top. Origin center. |
| Dock_Railing | dock | 10 × 3 × 0.6 | Rustic railing segment |
| Stall_Market | building | 14 × 11 × 10 | Fish market stall: awning (green/white stripes), counter with ice and fish crates, hanging scale, sign board (blank). Front = open counter side. |
| Stall_RodShop | building | 14 × 11 × 10 | Rod shop stall: blue awning, rods on a rack, tackle boxes, blank sign. |
| Beacon | prop | 3 × 7 × 3 | Stone brazier on a pillar. Origin center. Leave the fire out (the code adds the flame). |
| Leaderboard_Board | prop | 12 × 14 × 1 | Wooden notice board on two posts, ornate top, flat front panel (front −Z) for text. |
| Aquarium_Pedestal | aquarium | 6 × 3 × 6 | Fancy round pedestal (wood + brass trim) that a fish tank sits on |
| Aquarium_Glass | aquarium | 5 × 5 × 5 | Glass cube tank with rounded edges, brass top rim, open top. The code makes it transparent. |
| CollectPad | aquarium | 8 × 1 × 8 | Round glowing collection pad (gold rim, coin symbol on top) |
| Plot_Floor | aquarium | 40 × 1 × 30 | Wooden deck platform for a player's aquarium plot, with border trim |
| Tree_Pine | nature | 8 × 22 × 8 | Stylized low-poly pine |
| Tree_Round | nature | 12 × 18 × 12 | Stylized round broadleaf tree |
| Bush | nature | 6 × 4 × 6 | |
| Rock_A / Rock_B / Rock_C | nature | 3–10 | Three different chunky rocks |
| Reeds | nature | 4 × 6 × 4 | Clump of reeds |
| Cattails | nature | 3 × 6 × 3 | Clump with brown cattail heads |
| LilyPad | pond | 4 × 0.2 × 4 | Pad with a notch |
| LilyFlower | pond | 1.5 × 1.2 × 1.5 | Pink water lily |
| Log | pond | 10 × 2 × 2 | Floating mossy log |
| Buoy | pond | 2.5 × 5 × 2.5 | Red/white marker buoy with a flat sign plate (for zone names) |
| Boat | prop | 6 × 3 × 14 | Small wooden rowboat (decor) |
| Lantern | prop | 1 × 2 × 1 | Hanging lantern frame (the code adds light) |
| Bobber | prop | 0.7 × 1.2 × 0.7 | Red/white bobber with antenna |
| Crate | prop | 3 × 3 × 3 | Fish crate |
| Barrel | prop | 2.5 × 3.5 × 2.5 | |

## Combined pack
After both groups are done, all GLBs are merged into `assets/HookedAssets.glb` (one file, every asset a top-level object). The developer imports that once with Studio's 3D Importer, renames the imported Model to `Assets` and moves it into ReplicatedStorage.
