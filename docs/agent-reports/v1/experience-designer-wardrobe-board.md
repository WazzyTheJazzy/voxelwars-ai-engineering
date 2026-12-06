=== EXPERIENCE REPORT ===
Run: voxelwars Release 2 "Wardrobe", step 2a dressing-room board (finalised on Aiden's pick of A)
Studio: none (board)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-wardrobe-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md and architecture-fidelity.md (Locker, cosmetics, phone parts), plus plan 2a (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md) and Part B of C:\Users\aiden\.claude\plans\typed-imagining-dragon.md
Mode: board

SUMMARY: Aiden picked A on 10 Nov: "I like A more. Don't use voxel hats, caps, accessories, etc. Make custom models in blender." Opening the Locker now takes you to Juniper's Dressing Room. You stand on a velvet turntable as a clone of yourself, with every cosmetic alive. Each tab frames its item by itself, and you build a look across tabs, then Wear it. Every hat and cape on the board, in the renders and on the cards is a custom Blender stand-in from the Release 2 kit recipe; the final models come from the W stills. Aiden approved the board, version 8, as shown on 11 Nov: "Approve as shown." It is locked, and the six working choices are decisions. One fix to the plan remains (a trail only draws while it moves, so the clone jogs a lap).

BOARD:
- File: T-Interactive/games/voxelwars/reports/v1/wardrobe-board/index.html   Frames: 39   Directions: A (picked); B kept as one small "Not chosen" row
- Status: approved and locked, 11 Nov (Aiden: "Approve as shown"). The page and its 34 pictures are pinned by sha1 in `wardrobe-board/locked.json`, and `render/stage.py` refuses to write over them.
- Top: an "Approved and locked" box with his quote, the "Aiden picked A" box with the stand-in rule, and the nine decisions.
- Today, honestly: the 4 Nov Locker capture and the Cape tab capture, with 5 pinned problems. The caption says their voxel hats and capes are today's and Release 2 replaces them.
- Juniper's Dressing Room: the front render and the turntable Back render (stand-in Crown and Phoenix Cape, and the mannequin in the stand-in Red Cape), the package rows (room, turning, Frame sample, try-on, life), a "watch for" line, a "How it works" list, and the B row marked Not chosen.
- Open and close (7 beats): tap; Locker-orange stud wipe; cut; settle; ready; close wipe; the town restored. Sound keys and motion tokens on each beat.
- Desktop, Cape chip: the turntable turned to Back, a tray holding Crown and Phoenix Cape, "Gem Chest: 0.93% per open", and cape cards showing renders of the stand-in models.
- Desktop, Frame chip: an easel board beside the podium (sketch) with a row in the Diamond frame, the feed line at the real feed spot, Wear all (2), Wear and Back to mine.
- Phone collapsed (844x390, Cape): 120 px sheet, cape cards with the stand-in renders, the source button in the old jump corner, Front/Side/Back on the left edge.
- Phone expanded (844x390, Title): 210 px sheet, the "Trying on 2 · Wear all" tray pill, a 122 px stage strip with the tag and head.
- Phone zones: turn and pinch area, both thumb arcs, the freed thumbstick and jump zones, the reserved top band and notch insets, the sheet outline.
- Every slot (13 frames): Hats, Skin, Hair and Eyes, Cape, Name Color and Title, Frame (easel board, with a phone push-in), Kill Message, Drop Trail (a jog lap in the room), Outfit, Kill Effect, Aura, Win Effect, and Weapon Skin (later). Hats and capes are marked "stand-in: final model from the W stills"; Outfit and the effects are marked stand-ins for W0/F0.
- Try on, then wear: card states using the stand-in renders, a strip of all 11 hat and cape card pictures, 8 action-bar cases (including the Kit and Champion Bundle sources), the reserved offer sheet, the rules, and "building a look".
- Bottom of the page: what stays the same, Aiden's answer on hats and capes outside the room (the chest cutscene is kept; every card, every worn hat and cape, and the cutscene's rising item use the custom models), the sound and motion kit (16 moments), and the budgets and device rules.

DIRECTIONS:
- A "Juniper's Dressing Room" (PICKED): a warm voxel room that carries on the town's Locker. You stand on a turntable and spin. The Frame sample is an easel board in the room, which the camera pushes in to on phones. Try-ons stack across tabs with a tray and a paced Wear all. Watch for: warm light shifts colours a little, and the busy room competes with pale trails and auras; the room's light preset and ColorCorrection keep items readable.
- B "The Showroom" (NOT CHOSEN): a neutral round studio, an orbit camera, a sample card and one try-on at a time. It stays on the board only as one greyed row.

CHOICES FOR AIDEN (all decided; board approved and locked 11 Nov, Aiden: "Approve as shown", answering "approve the dressing room with the six working choices?"):
- 1, the room and how you turn: DECIDED 10 Nov, A, Juniper's Dressing Room with the turntable
- 2, trying on: DECIDED 11 Nov, A, build a look across tabs, then a paced Wear all (not B, one item at a time)
- 3, the Frame sample: DECIDED 11 Nov, A, the easel board in the room, with the camera pushing in on phones (not B, a card over the stage)
- 4, Weapon Skin: DECIDED 11 Nov, A, later, not Release 2 (no Part B slice builds its art) (not B, in Release 2 with a hands shot)
- 5, tabs: DECIDED 11 Nov, A, three groups, Look, Name and Effects, with chips (not B, one tab per slot)
- 6, the hat on Hair and Eyes: DECIDED 11 Nov, A, it comes off automatically with a note (not B, a "Hat off" switch)
- 7, the "In a match as <class>" switch: DECIDED 11 Nov, A, keep it, Look group only, off by default (not B, cut it)
- 8, hats and capes outside the room (issue #7): DECIDED 10 Nov, "Keep the scene. Apply to locker/index and hats/capes." The chest cutscene stays as it is. Every card that shows a hat or cape, and every hat and cape worn in the town or a match, uses the custom models.
- 9, what a won hat or cape rises as in the kept cutscene (issue #8): DECIDED 10 Nov, "Yes, custom model." Only the rising item becomes the custom model. The chest, Vault, camera and beats stay as they are.

SPEC: T-Interactive/games/voxelwars/reports/v1/experience-designer-wardrobe-board.md (below the === EXPERIENCE SPEC === line)

PRINCIPLES CHECK:
- 1 World first: PASS — the Locker becomes a place, Juniper's room in the town's own style, and the list holds only the real list of items.
- 2 Show, don't tell: PASS — every slot shows on the clone or where the game really draws it: the tag on the clone, the feed line at the feed's own spot, the frame on a board in the room, the trail on a real lap. Hat and cape cards show renders of the custom models; stand-ins are marked.
- 3 Every action answers back: PASS — a try-on pops the item on with a sparkle and TryOn. Turning ticks. Wear turns the card gold with a bell and a ring of gold cubes round the podium; Wear all turns each card gold in turn.
- 4 One clear goal: PASS — the HUD goal chip hides inside, and the action bar always names the next step. The first-visit "Drag to turn" hint fades after the first drag.
- 5 The fair is alive: PASS — candles flicker, a room tone plays, the clone runs idle variety and the cape sways. An option is Juniper nodding when you Wear.
- 6 Players' words: PASS — "per open", "Wearing", "Trying on", "Back to mine", "Wear all". Two of today's hints are not true and get copy fixes (#2, #3).
- 7 Phone first: PASS — the sheet stays inside 772x332, Wear sits in the freed jump corner, the camera buttons on the freed left edge, nothing in the top band, 44 px targets, 14 px text. The easel board gets a phone push-in so its rows read at 14 px or more.
- 8 Calm, kind and honest: PASS — per-item chances are computed from the live rows, with no countdowns and the same try-on feel for locked and owned items. Close is always as visible as the source button. Wear all never wears a locked item.
- 9 Test hooks never shape the UI: PASS — the spec proposes stable Names and state attributes (section 16) and no text hooks.

HANDOFF:
- none (board)

ISSUES:
#1 [HIGH]: Walking in place draws no trail
Location: plan 2a "Stage and camera" (the clone "walks in place on the Trail tab, so the trail draws"); ServerScriptService/Server/Services/CosmeticService.luau attachTrail (the Trail sits on two HumanoidRootPart attachments)
Expected: the Drop Trail tab shows the trail.   Actual: a Trail only draws while its attachments move through the world. A clone walking on the spot keeps its root still, so nothing draws.
Impact: the Drop Trail tab would look empty, the same "I can't see it" Aiden reported for the cape.
Fix: architect — the clone jogs a lap of the room floor (radius about 6 studs) at Config's walk speed 16 by moving its pivot each frame, with the camera on a wide, high shot. Reduced motion keeps the lap and holds the camera still.

#2 [MEDIUM]: The Name Color hint promises more than the game does
Location: ReplicatedStorage/Shared/MetaConfig.luau LockerHints.NameColor ("Your name, everywhere it shows"); CosmeticService.AttachNameTag (teamColor or the row colour); MatchService.luau:392 (passes the team colour unless the mode hides teams)
Expected: honest copy.   Actual: in team matches the name shows the team colour, not the Name Color.
Impact: a player wears (or chases) a colour and never sees it in Bed Wars.
Fix: luau-scripter — set the hint to "Your name above your head", and add the stage note "Team matches show your team's colour" on the Name Color chip.

#3 [LOW]: The Drop Trail hint says it only follows you into a match
Location: MetaConfig.luau LockerHints.DropTrail ("Follows you as you drop into a match"); CosmeticService.Dress attaches the trail in the hub and at every spawn
Expected: "Follows you as you run".   Actual: it names only the drop into a match.
Impact: small confusion about where the trail shows.
Fix: luau-scripter — change the copy row.

#4 [MEDIUM]: Late light would change a stage you stay in for minutes
Location: ui/CONTRACT-voxel3d.md section 2 (world lights and the sun's shadow reach the screen 10-20 s after a cut)
Expected: the room looks the same at 0.5 s and at 20 s.   Actual (risk): a stage lit by world lights brightens or re-shadows 10-20 s after you open it.
Impact: the clone's colours shift while the player is judging an item.
Fix: architect — light the stage at the cut through a HubLighting "Wardrobe" preset, swapped under the wipe as the cutscene's is, plus a ColorCorrection under the camera. Lamps and the key light stay short-range accents and the shell's CastShadow is off. C133 compares stills taken at 0.5 s and at 20 s.

#5 [MEDIUM]: Your own name tag is off on phones, and a straight clone copies that
Location: StarterPlayerScripts/Controllers/PhoneLayout.luau (sets your own Head.NameTag Enabled=false on phones); RigPreview.Clone (copies the character)
Expected: the clone's tag shows on phones.   Actual (risk): a copy of the phone character carries the disabled tag.
Impact: on a phone, the Name Color and Title tabs would show nothing.
Fix: luau-scripter — the stage builds the clone's tag from the try-on state with the shared tag code (the same code AttachNameTag uses, moved beside Shared.Wear). It is never copied and is always Enabled.

#6 [LOW]: "Wear all" needs pacing past the Locker_Equip gap
Location: CosmeticService.luau equip (RateLimiter.Guard "Locker_Equip"; the harnesses wait LOCKER_GAP 0.3 s)
Expected: every owned try-on is worn.   Actual (risk): several equips fired at once are dropped by the rate gap.
Impact: "Wear all" would leave items unworn with no message.
Fix: luau-scripter — a client queue sends one Locker_Equip per slot, paced past Meta.Remote.Gaps.Locker_Equip, and confirms each on the Cos_<slot> attribute before the next. The remote stays unchanged.

#7 [MEDIUM, DECIDED 10 Nov]: Voxel hats and capes still appear outside the dressing room
Location: ui/CONTRACT-voxel3d.md section 4 (ChestCutscene ItemRise shows the Head_ model and the cape mesh); Theme.Voxel3D.ModelKeys (Icon3D mounts Head_*/CapeMesh_* on Locker and Index cards); CosmeticService attachFiledHat/attachFiledCape (the town character)
Expected: Aiden's rule ("Don't use voxel hats, caps, accessories, etc.") holds everywhere a hat or cape shows.   Actual: the cutscene, the Icon3D cards and the worn models in the town all use the voxel batch meshes today.
Impact: the room would show kit models while the chest reveal, the Index and the town still show voxel ones.
Decision: Aiden, "Keep the scene. Apply to locker/index and hats/capes." The chest cutscene stays as it is. The cards and the worn pieces follow the kit-only rule; spec section 1, "Outside the room", gives the routes.
Fix: architect and luau-scripter (inside 8a and Slice 10) — Icon3D.templateFor and CosmeticService.filedMesh resolve Hat and Cape keys only to `Assets.Wearables`, the Theme.Voxel3D.ModelKeys hat and cape rows name kit keys, and the icon atlas's hat and cape cells are re-rendered from the kit models. ChestCutscene.itemTemplate follows for the rising item only (choice 9, issue #8).

#8 [MEDIUM, DECIDED 10 Nov]: A kept cutscene raises voxel hats and flat cards
Location: StarterPlayerScripts/Controllers/ChestCutscene.luau itemTemplate (about line 406: Head rows look up `Assets.Models.<Id>`, Cape rows `CapeMesh_<name>`, other rows `Cos_<Id>`) and iconCard (about line 427, the flat picture on a BillboardGui when no model is found)
Expected: the hat you win is the hat you then wear.   Actual (after Release 2, with the scene kept as is): the 5 remade hats and 7 remade capes rise as their old voxel models and are then worn as the custom ones. The 10 new hats, 6 new capes and any outfit have no voxel model, so they would rise as a flat card.
Impact: the reveal shows a different hat from the one on your head a second later, and new items look flatter than old ones in the same scene.
Decision: Aiden, choice 9: "Yes, custom model."
Fix: luau-scripter (inside 8a). itemTemplate routes Head, Cape and Outfit rows through `KitAssets.Model` (one lookup), with no voxel fallback while Polish is on. The chests (Slice 9's own plan), the Vault, the camera and the beats stay as they are. C50/C51 re-run with a hat, a cape and an outfit won.

#9 [MEDIUM, RESOLVED in roblox-architect-class-kits.md]: Kit and bundle items must show while locked, but stay out of the Index
Location: StarterPlayerScripts/Controllers/MetaUI.luau:927 (product-only rows are hidden until owned); MetaConfig `Cape_Starter` and `Title_Starter` (`ProductOnly = true`, `InIndex = false`); MetaConfig.Index `All` (the Completionist title for finding every item)
Expected: a locked class outfit or Champion item names its Kit or bundle, and the Index can still be completed without buying anything.   Actual (risk): a `ProductOnly` row is hidden until owned, so the card never shows. Counting it in the Index would make Completionist need a purchase.
Impact: either the Kit entry point is invisible, or the free Index reward needs Robux.
Fix: architect (Class Kits spec) and luau-scripter. A row `Source` names the Kit or the bundle. MetaUI shows a locked row that has a Source. Kit and bundle rows carry `InIndex = false`. C135's Index totals exclude them.
Resolved: the Kits spec adopts all of this (section 7 rows, MetaUI change f, IndexService note).

#10 [LOW, RESOLVED by Game Master amendment A1]: The room names Kits that are not sold anywhere
Location: roblox-architect-class-kits.md section 5. The Shop shows a KitCard only if its Kit is on sale on some path or owned, and `ClassKitButton` hides when the Kit is not on sale. The room keeps the locked card and its line.
Expected: one rule across the panels.   Actual: every Kit row ships `Enabled = false` and `GemEnabled = false` until Aiden prices them. In that state, the room shows eight locked outfits, each "Comes with the <Class> Kit", while no Shop or Classes surface shows a Kit.
Impact: a player reads about a Kit they cannot find anywhere.
Fix (proposal): when the source sells on no path and the item is not owned, hide the card as the Shop does. The line-without-button case then covers only a source that is on sale but has no live Robux price yet. The other option is to keep today's contract and accept the line.
Resolved: A1 (`reports/v1/game-master-class-kits-amendments.md`). A product-only card shows only when owned, or when its offer is available to this player now, by the Shop's own rule; otherwise it is hidden. The Champion reading follows the Shop's eligibility rule (A2).

#11 [LOW, RESOLVED by Game Master amendment A3]: "Outfits show in full in the town" may not hold
Location: this spec section 4 and the board's Outfit slot (from Part B: "outfits show fully in the hub"); roblox-architect-class-kits.md, Slice 10 bullet ("a class outfit shows only on its class").
Expected: the board's outfit note matches the equip rule.   Actual (risk): if Slice 10 applies "only on its class" in the town too, a Knight outfit worn while the Scout is equipped does not show in the town.
Fix: Slice 10's spec decides. If the rule holds in the town, the Outfit card adds "Shows when you play <Class>", and the board's note changes.
Resolved: A3.
- In the hub, a worn class outfit shows in full whatever class is equipped.
- In matches, it shows only while you play its own class.
- In the room, it tries on whatever class is equipped.
- A worn outfit's line reads "Shows in matches when you play the Knight".

WAITING ON AIDEN:
- None

READY FOR REVIEW

=== EXPERIENCE SPEC ===

# VoxelWars dressing room: experience spec (Release 2 "Wardrobe", 2a, direction A)

**Decided:** Aiden, 10 Nov: "I like A more. Don't use voxel hats, caps, accessories, etc. Make custom models in blender." This spec is direction A only. B (the Showroom) is not chosen and appears nowhere below.

**Inputs:**
- plan 2a, Part B Slices 8a and 10-12 with the rules below Part B's slice table;
- ui/CONTRACT-voxel3d.md sections 2-4;
- the phone layout spec (reports/v1/experience-designer-phone-look.md);
- the script mirror (MetaUI, RigPreview, ChestCutscene, CosmeticService, MatchHud, LeaderboardService, Theme, MetaConfig);
- tools/kit/make_wear.py (read and run with --out only; not edited).

Numbers are design values for the architect to turn into Theme and MetaConfig rows; they are not wiring.

## 0. Decisions

Aiden approved the board, version 8, on 11 Nov: "Approve as shown" (answering "approve the dressing room with the six working choices?"). The board is locked, and choices 2-7 are decisions.

| # | Question | Decision |
|---|---|---|
| 1 | The room and how you turn | Decided 10 Nov: A, Juniper's Dressing Room, turntable |
| 2 | Trying on | Decided 11 Nov: build a look across tabs, then Wear all (paced queue) |
| 3 | The Frame sample | Decided 11 Nov: the easel board in the room; on phones the camera pushes in until its rows read at 14 px or more |
| 4 | Weapon Skin | Decided 11 Nov: later, not Release 2 (no Part B slice builds its art); no tab until then |
| 5 | Tabs | Decided 11 Nov: three groups, Look, Name and Effects, with chips |
| 6 | The hat on Hair and Eyes | Decided 11 Nov: it comes off automatically, with a note |
| 7 | "In a match as <class>" | Decided 11 Nov: keep, Look group only, off by default |
| 8 | Hats and capes outside the room (issue #7) | Decided 10 Nov: "Keep the scene. Apply to locker/index and hats/capes." The cutscene stays; cards and worn pieces go kit-only (section 1) |
| 9 | What a won hat or cape rises as in the kept cutscene (issue #8) | Decided 10 Nov: "Yes, custom model." Only the rising item becomes the custom model; the rest of the scene is unchanged |

A change to any of these needs Aiden's OK first. It would change only the section that uses it.

## 1. Worn models: kit only, no voxel

- **Route.** Every worn cosmetic on the stage, on the clone, on the mannequin and on the Locker cards comes only through `Shared.KitAssets.Model(key)` → `Assets.Wearables` (the 8a resolver). Never through `Assets.Models.Head_*` or `CapeMesh_*`, and never through the saved `ServerStorage.Cosmetics` shapes.
- **What counts as worn:** hats, caps, capes, outfit pieces and any accessory slot that Part B adds.
- **No voxel fallback.** Release 2 does not publish until every Hat and Cape row (and every Outfit row that ships) has its kit model.
  - In Studio, a missing key warns once. The clone then wears nothing in that slot, and the card shows its flat icon with the state line "Model coming".
  - That state exists only so a broken build is visible in Studio; the publish gate means players never see it.
- **C133 asserts:**
  - every Hat and Cape row resolves to an `Assets.Wearables` model;
  - with the room open, zero `Assets.Models` wearables are descendants of the stage;
  - the clone wears the same kit piece the server's `Shared.Wear` puts on your town character.
- **Cards.** Hat and cape cards show the kit model, either through Icon3D mounting `KitAssets.Model(key)` (still while the room is open, except the selected card) or through the 8a icon atlas once the kit models are rendered into it. Never the 16 px pixel icons, and never the voxel `Head_`/`CapeMesh_` models. Name Color, Title, Frame, Kill Message and trail cards keep their icons.
- **Seats** (the kit frame, `tools/kit/make_wear.py` manifests):
  - a hat's origin is the head top (offset (0, 0.75, 0) on Head);
  - a cape's origin is the cape joint (offset (0, 1.125, 0.47) on Torso, the existing `CapeJointC0`).
  - The stage and `Shared.Wear` place pieces by these seats, the same on server and client.
- **Outside the room** (issue #7, decided by Aiden on 10 Nov: "Keep the scene. Apply to locker/index and hats/capes."). The same kit-only rule covers:
  - **Cards in the Locker and the Index**, and through the same lookup every other Icon3D card that shows a hat or cape, such as the Shop's FeaturedCard offer.
    - In 8a, `Icon3D.templateFor` resolves through `KitAssets.Model`.
    - Theme.Voxel3D.ModelKeys' `Cos_Head_*` and `Cos_Cape_*` rows name the kit keys from the Slice 10 manifests, with new rows for the 16 new hats and capes, the Champion Hat and Cape, and the eight class outfits.
    - The card framing in `Theme.Voxel3D` is re-tuned on the kit models: the per-model offsets, and `BackOutPrefix` (today `"CapeMesh_"`), which turns capes round to show their outsides. Each card then frames its piece the way the room's card renders do.
  - **The flat icons.** The 64 px atlas cells for hats and capes (`Cos_Head_*`, `Cos_Cape_*`) are re-rendered from the kit models. They show on:
    - low-end devices (`Voxel3D.LowEndUseAtlas`);
    - the VIP badge (`Theme` `VIP = "Cos_Head_Crown"`);
    - every fallback that draws a flat picture.
  - **Hats and capes worn** in the town and in matches by players, and by the town bots (`CosmeticService.DressBotLook`):
    - In 8a, `CosmeticService.filedMesh` resolves through `KitAssets.Model` to `Assets.Wearables`.
    - Pieces sit on the kit seats through `Shared.Wear` (Slice 10), no longer `Theme.Voxel3D.Worn`.
    - With Polish on, nothing falls back to the voxel `Head_*`/`CapeMesh_*`, the saved `ServerStorage.Cosmetics` shapes or the plain-Part stand-in.
    - A missing kit key wears nothing and warns once in Studio. The publish gate above already requires every row.
  - **Rollback.** Polish off returns the whole game to the voxel set (8a's rollback). It is the emergency path, not a look that ships.
  - **Kept: the chest cutscene.** The chest, Vault, camera and beats stay as they are.
    - **The rising item is the custom model** (choice 9, Aiden: "Yes, custom model"). `ChestCutscene.itemTemplate` routes Head, Cape and Outfit rows through `KitAssets.Model`, so the hat you win is the hat you then wear.
    - A missing kit key falls back to the flat `iconCard`, whose picture is re-rendered from the kit, never to a voxel model.
    - The cutscene's item framing (`fitItem`, Effects.Item.Size) is checked on the kit models in the C50/C51 re-run.
    - This covers the rising item only. It does not change Slice 9's chests.
    - With nothing left reading them, `Assets.Models.Head_*` and `CapeMesh_*` stay only for the Polish-off rollback.
- **Board stand-ins.** The board uses make_wear.py's W0A hat rows and W0 cape rows, run unchanged with `--out` into the board folder. They are stand-ins: the final models come from the W stills. Using them is not a pick on the W0 board.

## 2. The stage

- **Where.** A client-only stage at its own far spot. The proposed row is `Theme.Wardrobe.StagePosition = (0, 5000, 600)`, 600 studs from the Vault at (0, 5000, 0).
- **Lifecycle.** The stage model is cloned once and cached, and is parented under `workspace.CurrentCamera` only while the Locker is open (the Vault pattern). It is fully enclosed, so no sky shows from any shot. The shell is anchored, with CanCollide, CanQuery and CanTouch off and CastShadow off.
- **The room.** About 36 studs wide, 30 deep and 22 high, about 200 parts, built from the town's block materials, so it adds no new images. It has:
  - a plank floor, a stone base course, timber-framed plaster walls and a beamed ceiling;
  - a red velvet curtain with a gold valance behind the podium;
  - two wardrobes and a bookshelf, a mirror on the side wall, a rug and four candle sconces;
  - a mannequin stage left, wearing a kit cape (the Red Cape).
  The camera only works the front of the set; the clone turns instead.
- **The turntable.** A two-step voxel disc, radius 4 then 3.25, with the top 1 stud high: red velvet with a gold rim.
- **Light** (issue #4):
  - A HubLighting "Wardrobe" preset (warm, GoldenHour family) is swapped in under the wipe, like the cutscene's preset.
  - A ColorCorrection with a slight warm tint sits under the camera.
  - A SpotLight key from the front-left, a warm rim from behind, and short-range PointLight glows at the candles.
  - No depth of field.
  - The preset keeps item colours readable: whites stay white, and Emerald should not read olive. Check this in the 0.5 s and 20 s stills.
- **Practice dummy.** A friendly straw dummy on a post, with a painted smile and a target, stage right. It shows only in the Fx shot.
- **Easel board.** A small wooden board on an easel beside the podium, stage right, built like the town's LeaderboardRow faces: a TOP KILLS header and three rows. Your row wears the frame you are trying.

## 3. The clone

- **Building it.** It is built at open from your character through RigPreview, with effects kept: BillboardGui, Trail, ParticleEmitter and Beam are no longer stripped on the stage. Scripts, sounds and ForceField are still stripped, and tags are removed.
- **Name tag** (issue #5). The tag is never copied. The stage builds it from the try-on state with the shared tag code: Title above, Name in the Name Color, VIP beside the title. It has the town's size and offset (220x44, StudsOffsetY 2.2).
- **Try-on changes.** Each try-on adds or swaps one kit piece through `Shared.Wear`. The clone is never fully rebuilt for a try-on.
- **Idle.** The base idle, with a variety clip every 8-12 s (Idle_LookAround, Idle_Stretch, Idle_TapFoot, Idle_Scratch). There is no variety under reduced motion or on low-end.
- **Cape.** The CapeJoint is a Motor6D:
  - At rest the cape sways ±3° every 2.4 s (`float`).
  - On a turn it swings out with the motion and settles in 0.6 s.
  - The kit capes carry drape rows (the manifest `drape`), so a later pass can bend per row; the board version turns the whole cape about the joint.
- **Hair and Eyes chips.** The hat is hidden, with the note "Hat off while you style", and returns when you leave the chip.
- **"In a match as <class>"** (Look group only). The clone is dressed as class modes dress you (armor over class gear over outfit). Off by default; it resets on close.

## 4. Shots

The camera goes to the slot's shot by itself whenever the group or chip changes. Drag, the camera buttons and zoom take over until the next chip change. On the turntable, Front, Side and Back turn the clone, not the camera.

| Slot (chip) | Shot | What the clone does | Notes |
|---|---|---|---|
| Skin | Full: whole body and turntable, front three-quarter (about 30°) | idles | free rows |
| Hair, Eyes | Face: front (about 8°), eye level, head about 45% of the free height | idles, hat hidden | free rows |
| Hats | Head: three-quarter (about 32°), head and hat about 55% of the free height | glances up as the hat pops on | kit models |
| Outfit (Part B) | Full, then one slow turntable turn (4 s), ending front three-quarter | turns once per select | look from W0; "Shows in matches when you play the <Class>" (A3) |
| Cape | Back: the turntable turns you to 160° | cape swings and settles | kit models |
| Name Color, Title | Tag: eye level, from the tag down to the waist | idles | note under Name Color: "Team matches show your team's colour" |
| Frame | Full, with the easel board in frame; on phones the camera pushes in until the board's rows read at 14 px or more (the clone partly in frame) | idles | feed line at the real feed spot too |
| Kill Message | Fx: full body plus the dummy | flexes at the dummy (Kill_Flex) every 4 s | your line pushes in at the feed's real spot (top centre on PC, top left on phones) in KillMine yellow |
| Drop Trail | Trail: wide and high, the whole lap in view | jogs a lap of the floor (radius about 6 studs) at 16 studs a second, about 2.4 s a lap | true trail length (0.5 s, about 8 studs) |
| Kill Effect (Part B) | Fx | flexes; the dummy gets the effect every 4 s; "Play again" | look from F0 |
| Aura (Part B) | Full, a little wider | idles inside the aura | note: "Shows in the town only" |
| Win Effect (Part B) | Full | Win_Dance1 once with the effect; "Play again" | no looping flashes |
| Weapon Skin | none in Release 2 (decision 4) | — | when it comes: a hands shot, the clone swings once every 3 s |

**Framing into the free area.** Each shot solves its subject box into the part of the screen the list or sheet does not cover, with a 10% margin. The field of view stays between 40° and 60°, and narrow screens pull the camera back.

**Controls.**
- Drag on the stage turns the clone (about 0.45° per pixel), with a 0.35 s glide on release and none under reduced motion.
- Wheel or pinch zooms from 0.6x to 1.6x of the shot's distance.
- Front, Side and Back turn there in 0.6 s.
- Keyboard: Left and Right turn, Escape closes, Enter wears.
- Gamepad: LB and RB switch groups, the D-pad moves between cards, A tries on (or Wear on the action bar), B closes, the right stick turns.

## 5. Layout

**Desktop**
- The stage fills the screen. The Locker list sits on the right: about 31% of the width at 1280, minimum 380 px, maximum 560 px, full height minus 16 px margins.
- In order from the top, the list holds:
  - the header: icon, LOCKER, gold and gem pills, Close;
  - Look, Name and Effects;
  - the chips;
  - the hint;
  - a two-column card grid, cards about 189x86, scrolling;
  - the Trying on tray (a chip per try-on with ×, and "Wear all (n)");
  - the action bar: name, rarity and its line, then the main button and a secondary one.
- Stage overlays: Front, Side and Back, bottom centre of the free area; the first-visit "Drag to turn you" hint; the "In a match as <class>" switch, bottom left, Look group only.
- The HubHud is hidden while you are inside.

**Phone** (`UIKit.IsPhone()`; content 772x332)
- **Collapsed sheet, 120 px:**
  - a grab handle;
  - row 1: three 44x44 group buttons and the chips (44 tall, the existing 52 px minimum width kept);
  - row 2: a sideways strip of cards about 134x56;
  - on the right, a 196 px action column whose main button (196x56) sits in the old jump corner.
- **Expanded sheet, 210 px:**
  - a 4x2 card grid that scrolls up and down;
  - the action column holds the tray pill "Trying on n · Wear all", Back to mine and Wear;
  - the stage becomes a 122 px strip, and the shot reframes to the slot's detail;
  - picking a card keeps the sheet expanded; tapping the stage or pulling the handle down collapses it.
- **Close:** 46x44 at the top right, below the top bar band.
- **Front, Side, Back:** 44 px round, stacked on the left edge inside the notch inset.
- **Touch controls** are off from the cut to the close (`GuiService.TouchControlsEnabled = false`, saved and restored). The modal state is on through ClientMain.applyModal.
- **New block for ui/99-mobile-check** (dressing room, at W 772 and 844, H 332):
  - collapsed UI covers at most 40% of the content;
  - the free stage is at least 55% of the content height;
  - the clone's framing box sits inside the free stage;
  - nothing is drawn in the top band;
  - the action button's centre sits inside the right thumb arc;
  - on the Frame chip, the board's row text measures 14 px or more.

## 6. Try on, then wear (build a look)

- **A tap tries the item on** (client only). The card gets a cyan edge and reads "Trying on". "Tap to wear" is retired; owned cards read "Owned", and worn cards read "Wearing" with a gold edge. Frame cards keep their frame-coloured edge, with a cyan glow on the one being tried.
- **Locked items try on** with the same sound and pop; the card keeps its lock and source line.
- **Try-ons stack across tabs** in the tray until you wear them, × them, or leave the server. Reopening the Locker restores them, and closing never nags.
- **Wear all (n)** counts owned try-ons only. It sends one `Locker_Equip` per slot, paced past `Meta.Remote.Gaps.Locker_Equip` (issue #6), and turns each card gold as its `Cos_<slot>` attribute confirms. Locked try-ons stay in the tray with their lock.
- **The action bar**, by case:

| Case | Line | Main button | Secondary |
|---|---|---|---|
| Owned, trying on | "<Rarity> · owned" | **Wear** → `Locker_Equip(slot, id)` | Back to mine |
| Already worn | "<Rarity> · on you" | Wearing (inactive look) | Take off → `Locker_Equip(slot, false)`; none on Skin, Hair, Eyes |
| Class outfit, worn (or owned and tried on) | "Epic · on you" (or "· owned"), then "Shows in matches when you play the <Class>" (A3) | Wearing, or Wear | Take off, or Back to mine |
| Locked, one chest | "<Chest>: <x>% per open" | "<Chest> ›" opens Chests at that chest | — |
| Locked, both chests | "Wood <x>% · Gem <y>% per open" | "Chests ›" | — |
| Locked, this week's Shop | "In the Shop this week: <price>" | "Shop ›" opens the Shop at that offer | — |
| Locked, class outfit | "Epic · Comes with the <Class> Kit" | "<Class> Kit ›" → `openOffer("Kit", "ClassKit_<Class>")` | — |
| Locked, Champion item | "Comes with the Champion Bundle" | "Champion Bundle ›" → `openOffer("Bundle", "Bundle_Champion")` | — |
| Kit or bundle not available to you (A1) | the card is hidden; an owned item always shows | | |
| Index reward | "Index reward: find every item" | "Index ›" | — |
| Level reward (later) | "Reach LV <n>" | none | — |
| Other product-only rows (Starter Cape, Pioneer title) | hidden until owned, as today | | |

- **Kit and bundle sources.**
  - Background: Aiden, 11 Nov: "make every class outfit a kit outfit", "Kits in Release 2".
  - The contract is `reports/v1/roblox-architect-class-kits.md`, sections 5, 7 and 8 (commit 854dea50), as amended by `reports/v1/game-master-class-kits-amendments.md` (A1-A4; the amendments win). This section follows both and changes neither.
  - **The eight class outfits** are Epic, Kit only and in no chest. Their rows are `Outfit_<Class>_<Name>`, for example `Outfit_Knight_SquiresGambeson` "Squire's Gambeson", with `Source = "ClassKit_<Class>"` and `ClassId`.
  - **The Champion Hat and Champion Cape** (`Head_ChampionHat`, `Cape_Champion`) have `Source = "Bundle_Champion"`. They come only with the Champion Bundle, once per account.
  - **The show rule (A1).** A product-only card shows only when one of these holds:
    - the player owns it;
    - its offer is available to this player right now.
    - **"Available"** uses the one client helper `ClassKits.OfferAvailable(key, view)`. The Shop cards and the Classes button use the same helper. It means:
      - on sale on some path (`IsOnSale` or `IsGemOnSale`). Per A4, a Kit sells only for Gems, so for a Kit this means `IsGemOnSale`. `NeedsClass` does not hide the card;
      - not owned;
      - for the bundle, the Champion eligibility rule (A2).
    - The grid filter becomes `not row.ProductOnly or owned or (row.Source ~= nil and ClassKits.OfferAvailable(row.Source, view))`.
    - Otherwise the card is hidden, so there is never a "Comes with…" line without a way to buy.
    - With the rows on sale (the expected Release 2 case after K3), the cards show locked with their line and button.
    - The server's `PackRefusal` and Gem refusal stay the source of truth for any purchase.
    - The source line is `Meta.ClassKits.Copy.ComesWith` ("Comes with the %s") with the pack's Name.
    - The eight Kit titles have no `Source`, so they still show only once owned, like Pioneer. The sheet's title chip shows them.
  - **Champion eligibility (A2).** The Champion Hat and Cape cards show to a non-owner only while the bundle is available to them. That means:
    - the bundle is on sale and not owned;
    - and the player is Level ≥ `Offers.ChampionMinLevel` (10), or owns the Starter Pack, or (`Offers.ChampionAfterPurchase` and the player has made any purchase).

    An owner always sees what they own.
  - **Try-on and Wear all.** Kit and bundle items try on like every other locked item, and Wear all skips them.
  - **Index.** All 18 product-only rows carry `InIndex = false`, so the Index and its Completionist reward never need a purchase (issue #9, resolved in the Kits spec).
  - **Not available.** A non-owner sees no product-only card while its offer is off: a Kit with its Gem path off, or the bundle off sale or not yet eligible (A1; this replaces the earlier line-without-button case). Inside the bundle sheet, a Robux button whose live price has not loaded still hides.
  - **The Tank Kit (A4).**
    - Its card shows to a player without the Tank, because it can be bought once the Tank is unlocked.
    - The sheet's `OfferLine` reads "Needs the Tank class first", and `GemButton` is disabled: greyed, inert, still 44 px.
    - A "Tank class ›" link takes the "Get Gems" slot. It leaves the room through the wipe to the Classes panel at `ClassCard_Tank` (a room-side addition).
    - Aiden settled ask 42 with "Yes, as proposed" (A4), so the Tank Kit needs the Tank class first. The room reads the rule from the row field `NeedsClass` rather than hard-coding it.
  - **Where an outfit shows (A3):**
    - **Hub:** a worn class outfit shows in full whatever class is equipped.
    - **Matches:** it shows only while you play its own class, because its fit was proved only under that class's gear. On any other class, your own look shows under that class's gear, as today.
    - **The room:** a class outfit tries on whatever class is equipped, or the offer could not show what is sold.
      - With "In a match as <class>" on, trying a class outfit dresses the clone as that outfit's class.
      - The switch then names that class ("In a match as Knight") while the try-on lasts.
    - **The line:** a worn class outfit, or an owned one being tried on, adds "Shows in matches when you play the <Class>" to the action bar. On phones, the line goes in the sheet's action row, at 14 px.
- **The offer sheet `WardrobeOffer`.** 2a builds the frame and the Kits spec's K2 fills it.
  - **Prices are set by Aiden** (A4, 11 Nov: "220 gems per kit. 199 for champion bundle is fine", then "Gems only").
    - Each Class Kit is 220 Gems, sold for Gems only.
    - The Champion Bundle is R$199, sold for Robux only.
  - **Ways in.** All three ways call `openOffer(source, key)`:
    1. the room's "<Class> Kit ›" or "Champion Bundle ›" button;
    2. the Shop's `KitCard_<ClassId>.TryButton` ("Try on");
    3. the Classes panel's `ClassKitButton` ("Kit").
  - **Opened from inside the room:** the list `leave`s and the sheet takes its place. The clone keeps the try-on, and the room does not wipe.
  - **Opened from the Shop or Classes:** the room runs its normal open sequence (section 7).
    - It lands on the Outfit chip (Kit) or the Hat chip (bundle) and tries the item on. For the bundle, that is both the Champion Hat and the Champion Cape.
    - The camera takes the full-body three-quarter shot.
    - The sheet stands in place of the list.
    - Back goes to the list at that item's card.
    - Close returns through the wipe to the panel you came from, at that card.
    - If the room cannot open, the Kits spec's fallback opens the Shop at the card.
  - **Hierarchy** (Kits spec section 8): `StarterGui.HubPanels.LockerPanel.WardrobeOffer`.
    - Attributes: `OfferSource` ("Kit" | "Bundle"), `OfferId` (the pack key, for example "ClassKit_Knight" or "Bundle_Champion") and `Prompted` (always true).
    - Children: `BackButton`, `OfferName` (17 px), `OfferLine`, `Chips.Chip1..Chip4` (each with Icon, Label and State; 44 px tall), `PriceRow.RobuxButton` and `PriceRow.GemButton`.
    - A4: a Kit sheet shows only `GemButton` ("220 Gems") as its main button, with `RobuxButton` hidden. The bundle sheet shows only `RobuxButton` (the live R$199), with `GemButton` hidden.
  - **Kit chips:**
    1. the outfit ("Squire's Gambeson", Epic);
    2. "Title: Squire";
    3. the class line.

    Chip4 is hidden in Release 2; it is kept for item skins and the class effect.
  - **Bundle chips:** "250 Gems", the hat and the cape. Chip4 is hidden.
  - **`OfferLine`:** "You own the Knight", "Includes the Knight class" or "Needs the Tank class first"; nothing for the Brawler.
    - A chip whose item you already own reads "Owned" before you pay.
    - Nothing in the sheet is random, so it has no odds line.
  - **Desktop:** the sheet takes the side list's place and footprint. `BackButton` (44 px) sits at its top.
  - **Phone:** the sheet uses the expanded 210 px height, so the CROWDING BUDGET holds.
    - The main button is 196x56 in the old jump corner: `GemButton` ("220 Gems") on a Kit sheet, `RobuxButton` (R$199) on the bundle sheet.
    - The sheet's bottom row holds the one secondary link, when there is one: "Get Gems", or "Tank class ›".
    - Back is at the top left.
    - Close stays as visible as on the list.
  - **Short of Gems** (Kit sheet):
    - `GemButton` takes the Short look, and the notice reads "120 more Gems needed".
    - "Get Gems" (at least 44 px tall) leaves the room through the wipe to the Shop at `GemsTitle`. This path is prompted, and nothing is bought by itself.
    - The sheet reopens afterwards, with the same Kit and the try-on restored: when a Gem pack grant lands (`Profile_Sync`), or when the player closes the Shop without buying.
  - **Honest labels:**
    - The bundle's Robux button hides until the live `GetProductInfo` price loads, and never shows 0.
    - There is no "% off", no "value", no "limited" and no timer.
    - "One per account" uses the Starter Pack's wording.
  - **Buying.**
    - **A Kit sells only through `ClassKit_Buy(key)`.** The server validates and applies GemOps, refusing with owned, classfirst, disabled or funds; A4 drops "busy". Rewards shows the notice.
      - The button fires even when short of Gems, so the server answers funds.
      - It does not fire while `NeedsClass` is unmet, because it is disabled.
    - **The bundle sells only through `Store_PromptProduct("Bundle_Champion")`.** The grant happens in `ProcessReceipt`.
    - A card unlocks only when `Profile_Sync` shows the new owned ids, never on `PromptPurchaseFinished`.
  - **After a grant:**
    - The Rewards toast shows above the stage strip, outside the phone's top band and off the sheet.
    - The lock pops off with the Wear sound, and the card and the sheet's buttons read "Owned".
    - After 1 s the sheet returns to the list at that card, with the action bar on Wear.
    - Nothing is worn, equipped or spent by itself, and the class is not equipped by itself.
  - **Exits:** Escape or gamepad B on the sheet goes back to the list. Every room exit (section 7) also closes the sheet.
- **Offer pacing.**
  - Release 2 shows no unprompted offer (Kits spec section 5.5): the room has no pop-up, no banner and no sale badge.
  - Every way to the sheet is a tap inside a panel the player opened, so "nothing before match 1 ends", "never in a match" and "one unprompted per session" hold by construction.
  - The room cannot be open in a match: a match starting runs Stop(), which closes the sheet too.
  - A purchase prompt already on screen is Roblox's. Its grant still lands in `ProcessReceipt`, and the card shows it the next time the room opens.

- **Per-item chance** = the rarity's chance in that chest ÷ the number of rows of that rarity whose `Crates` include that chest. That is how `CrateService.PickItem` rolls (uniform within a tier). It is computed at run time and shown with two decimals. Today's placeholder rows give, for example: Crown 0.93% (Gem); Starfall Cape 0.38% (Gem); Knight Helm 1.50% (Wood) and 6.33% (Gem); Autumn Cape 4.33% (Wood) and 17.50% (Gem).
- **Source buttons** for chests, the Shop and the Index close the room through the wipe, then open that panel at that card. Kit and bundle buttons open the offer sheet inside the room instead. There are no countdowns.

## 7. Moments and timings

| Moment | Seconds | What happens |
|---|---|---|
| Open | 0.00 | Tap (Juniper's counter E, the Locker tile, or phone Menu → Locker). UiOpen; HUD `leave` 0.2 s |
| | 0.00-0.12 | Stud-tile wipe in Locker orange #F0A020; WardrobeOpen |
| | 0.12 | Cut: Scriptable camera, the Wardrobe light preset, touch controls off, controls frozen, the stage and clone in place, HUD hidden |
| | 0.14 | Uncover |
| | 0.14-0.75 | The camera eases from 1.3x distance to the chip's shot (`ease-cam` 0.6 s); the turntable eases you to face the camera; the list `settle` 0.35 s (phone: the sheet rises) |
| | 0.75 | Cards stagger (0.25 s); the first-visit hint |
| Chip or group change | 0-0.6 | UiTab; tab slide and crossfade; the camera eases to the shot |
| Try on | 0-0.3 | TryOn; card `pop`; the kit piece pops on (0.18 s Back Out); 12 sparkles |
| Turn | live | Follows the finger; TurnTick every 30° (at most 4 a second); 0.35 s glide |
| Front, Side, Back | 0-0.6 | UiClick + Swish; the turntable eases there |
| Wear | 0-0.6 | Equip + Wear; card edge gold (`pop`); 24 small gold voxel cubes pop round the podium rim and settle |
| Wear all | about 0.3 per item | Equip + Wear per item; each card turns gold in turn; one ring at the end |
| Take off, Back to mine | 0-0.2 | TakeOff; the piece shrinks off (`leave`) |
| Source button | 0-0.35 | UiClick; the close sequence; then that panel opens |
| Kit or bundle button | 0-0.35 | UiOpen; the list `leave`, then the offer sheet `settle` in its place; the camera eases to the full-body shot |
| Back from the sheet | 0-0.35 | UiClick; the sheet `leave`, then the list `settle` at the same card |
| Grant lands | 0-0.6 | Equip + Wear; the lock pops off (`pop`); the card and the sheet's buttons read "Owned" |
| | 1.0-1.35 | the sheet `leave`, then the list `settle` at that card, with the action bar on Wear |
| Open onto an offer (from the Shop or Classes) | 0.00-0.75 | the Open sequence above; at 0.75 the sheet `settle`s in place of the card stagger, on the full-body shot |
| Close | 0.00-0.12 | UiClose + WardrobeClose; the list `leave`; wipe covers |
| | 0.12 | Stop(): restore CameraType, CameraSubject, FieldOfView, CFrame, Focus, touch controls, controls, HUD and lighting; unparent the stage; destroy the clone and the effects |
| | 0.14 | Uncover on the town, exactly as left |

Exits that run the same Stop(): Close, Escape, gamepad B, another panel, a match starting, death or respawn, a teleport, and any error (under pcall).

Reduced motion: a 0.15 s fade instead of the wipe; cuts instead of eases; no push-in, no glide, no idle variety.

## 8. Feedback for every action

| Action | Sound | Motion | Number or text | VFX |
|---|---|---|---|---|
| Open | UiOpen, WardrobeOpen | wipe, settle, push-in | — | — |
| Change chip | UiTab | tab slide, camera ease | hint line | — |
| Try on | TryOn | card pop, item pop | "Trying on" | 12 sparkles |
| Turn | TurnTick | follows the finger | — | the cape swings |
| Wear | Equip + Wear | gold edge pop | "Wearing" | podium ring |
| Wear all | Equip + Wear each | cards gold in turn | the tray count falls | one ring |
| Take off | TakeOff | piece shrinks | "Owned" | — |
| Locked try-on | TryOn | same as owned | the source and its chance | — |
| Close | UiClose, WardrobeClose | leave, wipe | — | — |

## 9. First session

- **10 s:** you opened the Locker at Juniper's counter and are looking at yourself, full size, in the room. One drag spins you round.
- **60 s:** you tapped a hat and saw the custom model up close. Cape turned you round, and the cape swung into view. You pressed Wear on something you own, and the card turned gold.
- **5 min:** you built a look across tabs (a hat, a cape, a frame) and wore the owned ones together with Wear all. A locked Legendary told you its honest chance. Your trail drew a lap round the podium.

## 10. Goal logic

- The town's goal chip hides inside the room. The room's one "next" is the action bar.
- NEW sits on cards owned since the last visit and clears on try-on. A dot on a group button means it holds a NEW card.
- The first-visit hint shows once per session and fades after the first drag or after 4 s.

## 11. World life

- The candles flicker (the existing glow wobble) and a RoomTone plays.
- The clone runs idle variety and the cape sways. The selected card's icon floats (`float`) while the others are still.
- Option: Juniper by the wardrobe, playing Keeper_Polish, nods (Keeper_Nod) when you press Wear. That is one rig.
- The hub music plays 6 dB lower and returns at close.

## 12. Sound kit

All new keys go in `Meta.Audio`. They use Roblox-authored library audio only, in one warm family. UI sounds stay under 0.6 s. The Game Master verifies the ids.

| Key | New or reused | Character |
|---|---|---|
| WardrobeOpen | new | a wardrobe door and a cloth swish, under 0.6 s |
| WardrobeClose | new | a soft door thump, about 0.3 s |
| TryOn | new | a soft cloth flutter or pluck, under 0.4 s |
| Wear | new | a small warm bell, about 0.5 s, layered on Equip |
| TakeOff | new | a cloth pull, about 0.25 s |
| TurnTick | new | a soft wood tick, under 0.1 s, rate-limited |
| Swish | new | a short air swish, about 0.3 s |
| RoomTone | new | candle crackle and a muffled town, the one ambient bed, very low |
| UiOpen, UiClose, UiTab, UiClick, Equip, Kill, footsteps | reused | as today |

## 13. VFX kit

| Key | What | Budget |
|---|---|---|
| Try-on sparkle | the existing RaritySparkle template, `:Emit(12)` at the piece's seat | 12, pooled |
| Wear ring | 24 small gold voxel cubes round the podium rim, 0.6 s (the room's own geometry, not a cosmetic) | 24 pooled parts in the stage model |
| Trail | the real Trail (Slice 11 textured trails) on the clone | — |
| Kill Effect, Aura, Win Effect | the real Slice 11 effects | Slice 11 caps; count toward the hub's 120, half on low-end |

## 14. Motion tokens

- `pop`: card select, piece pop-on, the Wear edge.
- `settle`: the list or sheet in.
- `leave`: the list or sheet out, Take off.
- `ease-cam`: shots and the turntable buttons.
- `float`: the selected card's icon and the cape sway.
- Nothing flashes faster than 3 times a second, and idle loops stay under 6% scale.

## 15. Performance and device rules

- **Texture memory:** `GraphicsTexture` 150 MB or less with the room open (Test 7). The room adds no images. The kit wear sheets are Slice 10's budget, shared with the town (1024 sheets, four hats or capes a sheet). While the room is open, only the selected card's Icon3D animates.
- **Parts:** about 200, under the Vault's 300.
- **Triangles:** the Slice 10 caps hold on the clone (hat 1,500, cape 1,000, outfit 3,800). The board stand-ins measured 642-1,442 per hat and 392-606 per cape, plus their glow parts.
- **Particles:** the room counts toward the hub's 120, half on low-end. The town's off-screen ambient emitters pause while the room is open.
- **Per frame:** the camera, the turntable, the jog lap on Drop Trail, and the idle clip.
- **Low-end:** no depth of field, half particles, still cards, no idle variety.

## 16. Proposed Names and state (for C133; not shown to players)

- **Stage:** `ReplicatedStorage.Assets.Wardrobe`. It has `Origin`, `Anchor_Clone`, `Anchor_Dummy`, `Anchor_Board`, `Anchor_Mannequin`, and `WearRing` (24 cubes). While open it is parented under the camera with attributes `Shot`, `TryOns` and `Turn`.
- **The clone** is named `WardrobeClone`.
- **GUI, under `StarterGui.HubPanels.LockerPanel`:**
  - `Groups.{LookTab, NameTab, EffectsTab}`
  - `Sections.<Slot>Chip`
  - `ActionBar.{ItemName, ItemLine, MainButton, SecondaryButton}`
  - `TryOnTray.{WearAllButton, TrayChip_<Slot>}`
  - `StageControls.{FrontButton, SideButton, BackButton, MatchLookToggle, TurnHint}`
  - attributes `Layout` ("Side" | "Sheet") and `Sheet` ("Collapsed" | "Expanded")
- **Offer sheet** (the Kits spec's names, section 8): `LockerPanel.WardrobeOffer`.
  - Attributes: `OfferSource` ("Kit" | "Bundle"), `OfferId` (the pack key) and `Prompted` (always true).
  - Children: `BackButton`, `OfferName`, `OfferLine`, `Chips.Chip1..Chip4` (Icon, Label, State) and `PriceRow.RobuxButton`/`GemButton`. Per A4, only one of the two buttons shows per sheet.
  - The secondary link is `PriceRow.AltLink` ("Get Gems" | "Tank class ›") (a proposed name).
  - It is entered only through `openOffer(source, key)`.
  - The room records where it was opened from in the attribute `OpenedFrom` ("Locker" | "Shop" | "Classes"), so Close can return there.
- **Debug:** `MetaUI.Debug().wardrobe = { open, shot, tryOns, layout, sheet, offer }`.
- **C133 additions:**
  - open; turn; Front and Back;
  - try on every slot with `Equipped` unchanged;
  - Wear; Wear all (each `Cos_<slot>` confirmed, locked ones skipped);
  - close with the saved camera values restored and 0 `WardrobeClone` left;
  - on Drop Trail, the root moves at least 8 studs in 1 s and a Trail is present;
  - stills at 0.5 s and 20 s within tolerance;
  - the phone sheet and the Frame push-in pass the new 99-mobile-check block;
  - every Hat and Cape row resolves to `Assets.Wearables`, with zero `Assets.Models` wearables on the stage.
  - Outside the room, with Polish on, there are zero `Assets.Models` `Head_*`/`CapeMesh_*` clones in:
    - any Locker, Index or Shop viewport;
    - any character in the hub or a match, players and bots;
    - the cutscene's `CutsceneItem`, checked by a C50/C51 re-run that wins a hat, a cape and an outfit.
  - Kit and bundle sources:
    - a locked class outfit reads "Epic · Comes with the <Class> Kit", and its button opens `WardrobeOffer` (OfferSource "Kit", OfferId "ClassKit_<Class>") with the room still open and the try-on still on the clone;
    - a Champion item does the same for the bundle (OfferId "Bundle_Champion");
    - `KitCard_Knight.TryButton` and `ClassCard_Knight.ClassKitButton` each open the room straight onto `WardrobeOffer`, with the outfit on the clone. Back lands on the outfit's card, and Close returns to the panel the room was opened from;
    - a class outfit shows on the clone while another class is equipped;
    - A1, matching C150's Hidden mark: with the rows as shipped and no `DevKitSale`, a non-owner sees 0 product-only cards in the room. Its control, the old line-without-button behaviour, shows 8. An owned item shows in every state;
    - A2: below Level 10, with no Starter Pack and no purchase, the Champion cards are hidden; once eligible, they show with "Champion Bundle ›";
    - A3: a worn class outfit's action bar reads "Shows in matches when you play the <Class>";
    - A4 Kit sheet:
      - `RobuxButton` is hidden, and `GemButton` reads "220 Gems" and is the 196x56 jump-corner button on the phone layouts;
      - short of Gems, "Get Gems" opens the Shop at `GemsTitle`, and closing the Shop reopens the same sheet;
    - A4 bundle sheet: `GemButton` is hidden, and `RobuxButton` shows the live price;
    - A4 Tank Kit: with the Tank not owned, the card shows, `OfferLine` reads "Needs the Tank class first", and `GemButton` is disabled with no `ClassKit_Buy` fired;
    - opening the room fires no offer by itself (the session's unprompted count stays 0);
    - no Kit or bundle row counts toward the Index total;
    - a test grant unlocks the card only after the server's owned data changes.
  - On a forced low-end device, the hat and cape cards show the atlas cells that were re-rendered from the kit (each cell checked against the kit render list).

## 17. What stays the same

- `Locker_Equip` and its server checks, CosmeticService dressing (now through `Shared.Wear`), equipped data and ownership. No new remote, no schema change.
- The ways in, rarity colours, item and source names, the Chests, Shop and Index panels (only their hat and cape pictures move to the custom models).
- The chest cutscene and its Vault stage (Aiden: "Keep the scene"). Only its rising item changes, to the custom model (choice 9).
- The theme tokens and the sound family.
- Your town character waits at the counter while you are inside.

## Files

- Board: T-Interactive/games/voxelwars/reports/v1/wardrobe-board/index.html, with images in wardrobe-board/img/, each under 300 KB.
- Renders: wardrobe-board/render/stage.py (Blender 5.1, Eevee, headless). It imports the kit stand-ins from wardrobe-board/render/kitwear/ and no art/models voxel mesh.
  - Shots: a-hero, a-back, a-face, a-trail, head, fx, b-hero (the Not chosen row), and thumbs (11 card pictures).
- Kit stand-ins: wardrobe-board/render/kitwear/{hats,capes}/, the output of tools/kit/make_wear.py run unchanged:
  - `--family hats --only W0A_Hat_PumpkinHat,W0A_Hat_Beanie,W0A_Hat_KnightHelm,W0A_Hat_Crown,W0A_Hat_FlameHalo --out <board>/render/kitwear`
  - `--family capes --only W0_Cape_Red,W0_Cape_Autumn,W0_Cape_Knight,W0_Cape_Emerald,W0_Cape_Phoenix,W0_Cape_Starfall --out <board>/render/kitwear`
  - Its frozen-file check reported 0 changed. Checks: hats all PASS; capes PASS except texels (a W0 detail, not used here).
