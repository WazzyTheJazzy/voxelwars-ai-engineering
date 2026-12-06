=== EXPERIENCE REPORT ===
Run: VoxelWars polish round, slice 4 (audio)
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/experience-designer-polish-audio.md
Architecture: C:/Users/aiden/.claude/plans/floofy-wobbling-hamming.md (slice 4), T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: build

SUMMARY: The kit has 70 rows from 65 distinct sounds, and every row has a verified id and alternates. No row is empty. Nobody has heard any of it: picks are by listing, and engine sounds by file name alone, so expect a swap round. The library has no human footsteps by surface, so four step families use stand-ins.

SPEC: none. This run was sound only, so the Board, Spec, Portraits, Place guard and Handoff out lines were not needed and were not supplied.

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none
- Mobile check: not applicable, no GUI built   Console clean: not read, no play session
- Kit: T-Interactive/games/voxelwars/ui/audio-kit-polish.json
- Assets: T-Interactive/games/voxelwars/content/assets.json, 117 new ids and an extended note. Same format; the diff is the note line, the ids and one comma. The kit holds 120 rbxassetids; 3 were already listed.
- Nothing committed. No script Source written. Nothing left in the place.

HOW IT WAS CHECKED
- Every pick and all 124 alternates, in Edit: a Sound made, `ContentProvider:PreloadAsync` Success, `IsLoaded` true, `TimeLength` read, Sound destroyed. Result per row is in the JSON (`loaded`, `seconds`). All passed; none is "unproven".
- Controls: `rbxassetid://1` and a made-up `rbxasset://sounds/` path both answered Failure, so Success means something.
- Uploaders come from `GetProductInfo` Creator.Name, not from the search text. Picks are ProSoundEffects, APMOfficial or engine. Two DistrokidOfficial tracks appear only as music alternates, and their `what` text marks them.
- Roblox's own uploads: none found. The search cannot filter by creator, and none surfaced.
- Afterwards: 0 probe Sounds anywhere in the place, SoundService has 0 children, Studio in Edit. I never started or stopped play.
- An Edit load does not prove a live server or a phone.
- Real `TimeLength` often runs shorter than the listing's Duration line (Foot Stomp lists 0.9 s, reads 0.45 s). The JSON uses the measured value.

WHAT I FOUND THAT CHANGES THE WORK
- **ProSoundEffects has no human footsteps by surface.** Its footstep listings are robots, dragons, dinosaurs and puddles.
- **The engine has undocumented step files, all 0.60 s:** `grass`, `grass2`, `grass3`, `stone`, `stone2`, `stone3`, `metal`, `metal2`, `metal3`, `ice`, `ice2`, `ice3` (.mp3). I found them by probing names. There is no wood, dirt or sand file. The kit uses them for grass, stone and glass.
- **Engine sounds are not loose files on this PC.** `content/sounds` in both the Studio and Player builds holds 11 files, and today's `clickfast.wav` is not among them, nor are `grass.mp3`, `stone.mp3` or `metal.mp3`. They load anyway in Edit, by a route I could not see. Today's engine rows rely on the same route, but a phone is unproven (issue #2).
- **Placed blocks are real Parts with Material from `Blocks.luau`**, so `Humanoid.FloorMaterial` gives the step family directly (`familiesByMaterial`). Place, break and mine read the Part's `Block` attribute (`families`).
- **No block or hub floor is metal**, so metal has no family, which saves rows. Seven families: grass, dirt, stone, wood, wool, sand, glass.

MIX (in the JSON)
- Groups: Music 0.35, Ambience 0.6, Sfx 1.0, Ui 1.0. Ui stays at 1 so existing rows moved there keep today's loudness.
- Heard levels: music about 0.13 to 0.16, steps 0.22 to 0.3, swings 0.35 to 0.45, hits 0.6 to 0.75.
- 2D: music, both hub beds, GeneratorPickup, all Ui.
- 3D with `self2D`: character, swing, hit, bow, block, Eat and Equip rows. Your own use plays 2D; other characters play 3D with the row's roll-off.
- 3D placed: AmbFire, AmbPortal, AmbGenerator, KeeperClink, and both arrow hits at the point of impact.
- Gaps: steps 0.15, mining 0.22, hover 0.06, hits 0.05, swings 0.15, Hurt 0.35. Every row carries its own.
- Fields I added beyond the shape you gave: `self2D`, `jitter` and `stopAfter` on rows, plus top-level `fieldNotes`, `groups`, `music`, `limits`, `familiesByMaterial`, `familyFallback`, `familyNotes` and `existingRows`. All are additive.

EXISTING ROWS (`existingRows` in the JSON has each one)
- Replaced on the Polish path only: UiOpen, UiClose, UiTab. Today's rows stay for the switch-off path.
- Replaced: the UiHover placeholder at `Config.luau:1091`.
- Left alone: Victory, Defeat, every Reveal, the cutscene rows, Crate, Buy, LevelUp, Play, MatchFound, Count, BedBroken, Kill, Deny, CoinTick, Equip. They are timed to their moments and nothing argues for touching them unheard.
- Hit stays for the switch-off path and the dummy pop, but must not fire with HitSword or HitFist on the Polish path.
- Death is named in `ui/audio-kit.json` but was never a `Meta.Audio` row. It is a new row with the same id.
- HubBed and ShopBell from `ui/audio-kit.json` never became rows. HubBed's listing is a morning park, so leave it out.

SWAP ROUND TIP (search behaviour I worked out)
- `"Pro Sound Effects" word` narrows to that library. Two words often return nothing, and a duration filter can empty a phrase search, so retry without it.
- APM has no such phrase. `"KPM Main Series" word` works, as does a plain query with "Library Album Genre Courtesy" added, which leans APM.
- Most APM store descriptions are empty, so those picks are title only.

PRINCIPLES CHECK:
- 1 World first: PASS — fire, portal, generators and the keeper's hammer sound from where they stand; nothing here needs a panel.
- 2 Show, don't tell: PASS — the step family says what you stand on, and the armour clink says the target is armoured.
- 3 Every action answers back: RISK — every action has a row, but no ear has checked one, and four step families are stand-ins.
- 4 One clear goal: PASS — no row speaks or instructs, so goals are untouched.
- 5 The fair is alive: RISK — wind, crickets, fire and portal are planned for the hub, unheard. Two beds where the kit rule says one, because you asked for both by name.
- 6 Players' words: PASS — no player-facing text; row keys appear only on the Studio-only sound board.
- 7 Phone first: RISK — voices are capped in `limits`, but the generator hum's listing is bassy and may vanish on a phone speaker, and engine files are unproven there.
- 8 Calm, kind and honest: PASS — no ticking under a purchase. I passed over vending, slot and pay-phone coin sounds and the "slicing flesh" knife listings, and chose the apple over the "saliva" eating listing.
- 9 Test hooks never shape the UI: PASS — no UI built.

HANDOFF:
- T-Interactive/games/voxelwars/ui/audio-kit-polish.json (build): 0 elements, 70 moments, 3 open questions. The intent per row follows; you decide how.
- MusicHub <- player is in the hub : plays with both beds, crossfades 2 s to MusicMatch | motion none | sound MusicHub | fx none
- MusicMatch <- a match starts, Training included : crossfades back on return; fades out over 0.5 s when Victory or Defeat plays | sound MusicMatch
- AmbWind, AmbCrickets <- player is in the hub : 2D beds that fade with MusicHub, silent in matches | sound AmbWind, AmbCrickets
- AmbFire <- a fire exists in the world : one loop per brazier or forge fire, not per lantern; Slice 5 adds more, so a tag suits | sound AmbFire
- AmbPortal <- the arena portal : one loop on it | sound AmbPortal
- AmbGenerator <- a match's resource generator runs : one loop per generator, stops with it | sound AmbGenerator
- KeeperClink <- each hammer strike in the upgrade keeper's `Keeper_Hammer` clip : one play from the hammer, on the strike frame | sound KeeperClink
- StepGrass1-3, StepStone1-3, StepWood1-2, StepDirt1-2, StepWool1-2, StepSand1-2, StepGlass1-2 <- a character's foot plants on the ground : family from FloorMaterial, a different variant from last time, cadence follows real speed. My suggestion: 0.5x volume crouched, 1.15x sprinting. Bots too. Nothing in the air | sound Step<Family><n>
- Jump <- a jump leaves the ground | sound Jump
- LandSoft, LandHard <- landing : Hard past a fall of about 4 voxels, else Soft | sound LandSoft, LandHard
- Hurt <- a character takes damage : 0.35 s gap stops chatter | sound Hurt
- Death <- a character dies | sound Death
- SwingSword <- a swing with a sword or knife in hand : at the swing, not at the hit, whether or not it lands | sound SwingSword
- SwingFist <- a swing with bare hands or a tool, when not mining | sound SwingFist
- HitSword, HitFist <- a landed hit (the `Damage` event) : by the attacker's weapon kind | sound HitSword, HitFist
- HitArmour <- a landed hit on an armoured target : on top of the hit row, by the `Armor` attribute | sound HitArmour
- BowDraw <- the pull starts : stops if the pull is cancelled | sound BowDraw
- BowRelease <- the arrow leaves, the bow's `release` cue | sound BowRelease
- ArrowHitBlock, ArrowHitPlayer <- where an arrow lands, block or character | sound ArrowHitBlock, ArrowHitPlayer
- BlockPlace<Family> <- a block appears : at once for your own click, at the block for others | sound BlockPlace<Family>
- BlockBreak<Family> <- a block is destroyed, at the block | sound BlockBreak<Family>
- BlockMine<Family> <- the repeating tick while mining : follows the swing, capped by its 0.22 s gap, stops when mining stops | sound BlockMine<Family>
- Eat <- the `Eat` action | sound Eat
- EquipSword, EquipBlock, EquipTool, EquipBow <- the held item changes : Sword or Knife, Block or Food, Tool, or any bow (the Detective Bow is Kind "Gun"). Not on reselecting the same slot | sound Equip<Kind>
- GeneratorPickup <- you collect resources from a generator : yours only, 2D, with the 0.08 s gap collapsing a burst | sound GeneratorPickup
- UiHover <- `UIKit.BindHover` on a real pointer : never on touch | sound UiHover
- UiClick <- a button with no sound of its own : Buy and Deny keep theirs | sound UiClick
- UiOpen, UiClose <- `UIKit.OpenPanel`, `ClosePanel` | sound UiOpen, UiClose
- UiTab <- a tab change | sound UiTab
- Mix wiring: four SoundGroups (`groups`). Every existing row goes in a group too (`existingRows`), or the toggles miss it. The cutscene halves Music (`music.duck`).
- Sound board: each row and each of its alternates, so Aiden can name the bad ones and hear the swap.
- Open question 1: does `PlayLocalSound` honour a Sound's SoundGroup? `Sfx.luau` uses it, so check, or the toggles miss your own sounds.
- Open question 2: a row with `stopAfter` needs a handle, and `PlayLocalSound` gives none (`Sfx.luau:21`). Those rows need `Play`, like STOPPABLE. Music and placed loops need it too.
- Open question 3: music rests. `music.restBetweenRepeatsSeconds` lets a cue end, rests 15 to 30 s under the ambience, then restarts. If that is more work than it earns, `Looped = true` is the fallback.

ISSUES:
#1 [HIGH]: The engine's character sounds will double the new rows
Location: engine default RbxCharacterSounds. It is absent from src-mirror and from StarterPlayer in Edit, so the default should run in play (luau-notes lists it as engine-inserted). I did not run it to confirm.
Expected: one sound per step, jump and landing.   Actual: the default Running loop, Jumping and Landing would play alongside StepX, Jump and LandX.
Impact: every step and jump plays twice, and the loud plastic loop hides the surface work.
Fix: luau-scripter — silence those engine sounds behind `Theme.Polish.Enabled` only, leaving the switch-off path as it is, and confirm in play.

#2 [MEDIUM]: Engine files unproven outside Studio
Location: the 16 engine rows, such as StepGrass1-3 and StepStone1-3; `content/sounds` on this PC holds 11 files and these are not among them.
Expected: they load on a live server and on a phone.   Actual: proven in Edit only.
Impact: silent steps on grass and stone if they do not resolve.
Fix: roblox-playtester — read `IsLoaded` on these rows from the Client in a play session; Aiden checks on a real phone. The alternates are licensed uploads.

#3 [MEDIUM]: Library music has endings
Location: MusicHub, MusicMatch.
Expected: a loop.   Actual: APM cues are written with endings, and no listing suggests a loop.
Impact: an audible jump if simply looped.
Fix: luau-scripter — see open question 3.

#4 [LOW]: Most loops are not tagged Loop
Location: AmbWind, AmbPortal, AmbGenerator.
Expected: a clean seam.   Actual: their listings do not say Loop, and we cannot check the seam. AmbFire and AmbCrickets are tagged Loop.
Impact: a possible click or jump every 20 to 75 s.
Fix: Aiden — by ear on the sound board. AmbGenerator's alternate 9112889082 is tagged Loop.

WAITING ON AIDEN:
- listen: all 70 rows by ear on the sound board. Name the bad ones; each row has alternates ready and listed in `content/assets.json`.
- music choice: MusicHub's pick is "A Pastoral Setting", title only, so no vocals is unproven. "Gymnopedie No. 1" is the alternate whose listing proves solo piano. MusicMatch's pick is "Team Work (a)". DistrokidOfficial options, marked in the JSON: "Moonlit Forest Breeze" (hub), "Keep It Up" (match).
- spending: ForgeGUI generation could fill the gaps below, but costs credits. None was used. Your call after listening.
- gap StepWood1-2: no human step on wood. Stand-in: Wood Grab Muted Thuds, hand and body on a table.
- gap StepDirt1-2: no step on dirt or gravel. Stand-in: Rock Hit Dirt, a rock rather than a foot.
- gap StepSand1-2: no step on sand. Stand-in: Sand Impacts.
- gap StepWool1-2: no walking on carpet. Stand-in: Foot Stomp on hard carpet, real foot but a stomp.
- gap BowRelease: no short bow twang. Stand-in: Arrow Out Whooshing Pass By, cut at 0.7 s.
- gap ArrowHitBlock, ArrowHitPlayer: every arrow hit includes its flight first, so it would land late. Stand-ins: Knife Dropping To Dirt, Body Pats Cloth Hits.
- gap BlockMineStone: no single pick on stone. Stand-in: Dirt Digging With Pick, cut at 0.3 s.
- gap BlockBreakWool: no fabric tear that suits. Stand-in: Body Pats Cloth Hits.
- gap AmbPortal, AmbGenerator: no portal or game-generator listing. Stand-ins: Magic Glow hums, not tagged Loop.

Rows I could not fill: none.

READY FOR REVIEW
