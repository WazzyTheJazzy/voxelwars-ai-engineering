=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2, R2-S10-FEEL, build step A2 (audio picks)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-feel-audio.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (decisions 2, 3, 5, 6; Part 1; Config rows; AudioAlternates; build step A2), with w0-spec.md section 8 and the 2a board section 12
Mode: build

SUMMARY: All 12 keys have a pick and 2 alternates: the 4 FEEL keys and the 8 dressing-room keys the room was built without. That is 36 distinct ids, all free ProSoundEffects uploads, and each one loads in Edit with a TimeLength. Every heard length is inside C153's 0.5 to 1.6 window. Nobody has heard any of them yet: the picks come from their listings. Four keys have no listing that matches what the spec describes, so they use the closest sound I found (GAPS below). The weakest is WearRare's two-note chime.

SPEC: none. This run picked sounds only.

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none
- Mobile check: not applicable, no GUI built   Console clean: not read; no play session, no write to the place
- Kit: T-Interactive/games/voxelwars/ui/audio-kit-wear.json (710 lines, LF). It has the same row shape as ui/audio-kit-polish.json (key, id, seconds, volume, speed, group, space, rollMin, rollMax, loop, gap, what, uploader, loaded, alts, plus self2D, jitter and stopAfter where they apply). Each row also carries `short`, `targetSeconds`, `heardSeconds`, `heardRatio`, `storePage` and `storeName`, and a top-level `audioAlternates` block holds the exact `{ Short, Seconds, Alts = { { Id, Seconds } } }` notes. Its section is `{ Name = "Wardrobe", Rows = {12 keys} }`, ready for A4 to copy into Shared.AudioAlternates.
- Assets: T-Interactive/games/voxelwars/content/assets.json gains 35 new ids in "verified" (now 450) and one sentence appended to "note". The format is unchanged: 1-space indent, strings, LF, ASCII, and the old content re-serialises byte for byte. 9112780193 (a RoomTone alternate) was already listed as an AmbFire alternate.
- No Config, AudioAlternates or other script was written; those are luau-scripter's A4. Nothing was uploaded and nothing was committed.

HOW IT WAS CHECKED (Edit, read-only, 4 chunks)
- Each chunk asserted PlaceId 102398406188704 and GameId 10773531246. Before the first chunk: RunService:IsRunning() false, SoundService 0 children, 0 Sounds in the place.
- For each id I made a Sound named `FeelAudioVerify_<n>` at Volume 0, parented it to SoundService and ran ContentProvider:PreloadAsync with a status callback. I waited up to 10-12 s for IsLoaded, read TimeLength, then destroyed every Sound in the same chunk.
- Creator: MarketplaceService:GetProductInfo gives Creator.Name "ProSoundEffects" for all 36. AssetTypeId is 3 (Audio), IsForSale is false and PriceInRobux is nil, so none needs a licence purchase. The Creator Store search listed every one as free.
- Controls: `rbxassetid://1` and `rbxasset://sounds/voxelwars_no_such_file_feel.ogg`, both parented, answered **Failure**, with IsLoaded false and TimeLength 0. All 36 real ids answered **Success**, with IsLoaded true and TimeLength > 0.
- **Finding:** my first chunk left the Sounds unparented. PreloadAsync then answered Success for every id, both controls included, and nothing loaded. Only the parented reading counts (issue #1).
- Afterwards: 0 `FeelAudioVerify_` instances anywhere, SoundService 0 children, IsRunning false. No play session was started.
- The length check is C153 Rows' rule: heard = min(TimeLength / Speed, StopAfter), within 0.5 to 1.6 times the W0 or 2a length, with the loop exempt. Every pick and every alternate passes; the script asserts it per id.
- What an Edit load cannot prove: onset (C153 wants 0.08 s or less), peak loudness, a live server, a phone. AudioProbe's MeasureStart reads those in the F1 session.

THE KIT (pick / alt 1 / alt 2; seconds are measured TimeLength)
| Key | Group, space | Vol | StopAfter | Pick | Alt 1 | Alt 2 |
|---|---|---|---|---|---|---|
| WearCloth | Ui 2D | 0.4 | 0.35 | 9113822732 (0.705) | 9113823112 (0.87) | 9113824230 (0.939) |
| WearMetal | Ui 2D | 0.35 | 0.3 | 9125616884 (0.495) | 9116163913 (0.942) | 9113156159 (0.965) |
| WearRare | Ui 2D | 0.3 | 0.6 | 9114301515 (2.444) | 9116394545 (1.431) | 9126071452 (0.872) |
| CapeFlap | Sfx 3D, self2D, roll 4-30, Gap 1 | 0.25 | 0.35 | 9113819689 (0.594) | 9113819586 (0.537) | 9113820124 (0.613) |
| WardrobeOpen | Ui 2D | 0.35 | 0.6 | 9113656909 (0.814) | 9113656789 (0.854) | 9113821992 (0.781) |
| WardrobeClose | Ui 2D | 0.35 | 0.35 | 9120890881 (0.84) | 9120890516 (0.958) | 9120890896 (0.845) |
| TryOn | Ui 2D | 0.35 | 0.4 | 9113821869 (0.849) | 9113821935 (0.882) | 9113823418 (1.093) |
| Wear | Ui 2D | 0.35 | 0.6 | 9126073064 (1.12) | 9126073026 (1.163) | 9114557074 (1.371) |
| TakeOff | Ui 2D | 0.35 | 0.3 | 9113823745 (0.918) | 9113822269 (0.915) | 9113823265 (1.529) |
| TurnTick | Ui 2D, Gap 0.25 | 0.35 | 0.1 | 9120917609 (0.5) | 9120917604 (0.499) | 9120917794 (0.478) |
| Swish | Ui 2D | 0.35 | 0.35 | 9119703221 (0.488) | 9119702970 (0.767) | 9126014226 (0.672) |
| RoomTone | Ambience 2D, Loop | 0.15 | none | 9112780212 (36.011) | 9112780193 (36.011) | 9112858540 (46.01) |

Volumes, groups, spaces, StopAfter and the CapeFlap, WearCloth, WearMetal, WearRare and TurnTick gaps come from the architecture's Config table. I added two things: the other carried rows use Gap 0.05, like the polish UI rows, and TurnTick has jitter 0.04 so repeated ticks don't sound identical. Both are marked in `fieldNotes`, and either can be dropped.

FEEL REVIEW TABLE (for Ask F3: listen on each page, mark good or Redo)
Each row gives the Creator Store page, the file length and what we will hear (the StopAfter cut).

WearCloth (try on or wear a cloth hat, cape or outfit: soft rustle, 0.3 s; heard 0.35 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9113822732 | 0.705 s | Cloth Movement 1: sliding, rubbing, light smacks, rustling; the shortest take |
| Alt 1 | https://create.roblox.com/store/asset/9113823112 | 0.87 s | Cloth Movement 6, same set |
| Alt 2 | https://create.roblox.com/store/asset/9113824230 | 0.939 s | Cloth Movement 24, same set |

WearMetal (helm, crown, halo, brigandine: light clink, 0.25 s; heard 0.3 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9125616884 | 0.495 s | Keys on a small ring, grabbed: light metal clinks; may read as keys |
| Alt 1 | https://create.roblox.com/store/asset/9116163913 | 0.942 s | Key dings, metal jingle ("possible use: wind chimes"); a brighter single ding |
| Alt 2 | https://create.roblox.com/store/asset/9113156159 | 0.965 s | Armor handling, metal; the most armour-like, heavier |

WearRare (try on Epic or higher: warm two-note chime, quiet, 0.5 s; heard 0.6 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9114301515 | 2.444 s | Elevator bell, synth chimes, tones up and down; the only two-tone chime listing; may read as an elevator |
| Alt 1 | https://create.roblox.com/store/asset/9116394545 | 1.431 s | Magic glow, soft cluster of chiming hits, shimmering; more than two notes |
| Alt 2 | https://create.roblox.com/store/asset/9126071452 | 0.872 s | Synth sparkle bell burst, one ding with an echo; RevealRare's family |

CapeFlap (a kit-cape character breaks into a sprint: one soft flap, 0.3 s; heard 0.35 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9113819689 | 0.594 s | Cloth flap: whump, heavy rustle, muffled |
| Alt 1 | https://create.roblox.com/store/asset/9113819586 | 0.537 s | Cloth Flap 11, same set |
| Alt 2 | https://create.roblox.com/store/asset/9113820124 | 0.613 s | Cloth Flap 20, same set |

WardrobeOpen (the room opens: a wardrobe door and a cloth swish, under 0.6 s; heard 0.6 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9113656909 | 0.814 s | Wooden cabinet doors, open and close in one file; no swish |
| Alt 1 | https://create.roblox.com/store/asset/9113656789 | 0.854 s | Cabinet Doors 3, same set |
| Alt 2 | https://create.roblox.com/store/asset/9113821992 | 0.781 s | Clothing on a rack: hangers and cloth, no door |

WardrobeClose (the room closes: a soft door thump, about 0.3 s; heard 0.35 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9120890881 | 0.84 s | Soft wood hits inside a cabinet, short hand slide, pat |
| Alt 1 | https://create.roblox.com/store/asset/9120890516 | 0.958 s | Same set, take 3 |
| Alt 2 | https://create.roblox.com/store/asset/9120890896 | 0.845 s | Same set, take 6 |

TryOn (tap a skin, hair, name, title, trail or effect card: soft cloth flutter or pluck, under 0.4 s; heard 0.4 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9113821869 | 0.849 s | Clothing on a rack: moving, hanging, handling; hangers may tick |
| Alt 1 | https://create.roblox.com/store/asset/9113821935 | 0.882 s | Clothing On Rack 3, same set |
| Alt 2 | https://create.roblox.com/store/asset/9113823418 | 1.093 s | Cloth movement only, no hangers |

Wear (press Wear, on top of Equip's snap: a small warm bell, about 0.5 s; heard 0.6 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9126073064 | 1.12 s | Synth sparkle bell, high ding with a ring; BuyGold and RevealRare's family, a take not used elsewhere |
| Alt 1 | https://create.roblox.com/store/asset/9126073026 | 1.163 s | Same family, another take |
| Alt 2 | https://create.roblox.com/store/asset/9114557074 | 1.371 s | A real small bell (gas pump bell), muted metallic ding; drier |

TakeOff (Take off, Back to mine: a cloth pull, about 0.25 s; heard 0.3 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9113823745 | 0.918 s | Cloth movement, sliding and rubbing; no listing says "pull" |
| Alt 1 | https://create.roblox.com/store/asset/9113822269 | 0.915 s | A shirt stuffed into a duffel bag; a buckle may clink |
| Alt 2 | https://create.roblox.com/store/asset/9113823265 | 1.529 s | Cloth Movement 10, WearCloth's set |

TurnTick (drag to turn, every 30 degrees, at most 4 a second: a soft wood tick, under 0.1 s; heard 0.1 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9120917609 | 0.5 s | Soft hit on a temple block, resonant wood clunk; cut to a tick |
| Alt 1 | https://create.roblox.com/store/asset/9120917604 | 0.499 s | Same set, take 3 |
| Alt 2 | https://create.roblox.com/store/asset/9120917794 | 0.478 s | Same set, take 5 |

Swish (Front, Side, Back and the cape shot: a short air swish, about 0.3 s; heard 0.35 s)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9119703221 | 0.488 s | Soft paddle swish, the shortest of the set |
| Alt 1 | https://create.roblox.com/store/asset/9119702970 | 0.767 s | Same set, take 8 |
| Alt 2 | https://create.roblox.com/store/asset/9126014226 | 0.672 s | Very soft paddle swish |

RoomTone (the room's one ambient bed, very low, looped: candle crackle and a muffled town)
| Role | Page | Length | What it is |
|---|---|---|---|
| Pick | https://create.roblox.com/store/asset/9112780212 | 36.011 s | Fireplace, crackly, constant, tagged Loop; crackle only, no town |
| Alt 1 | https://create.roblox.com/store/asset/9112780193 | 36.011 s | Same fireplace set, take 1, tagged Loop; also an AmbFire alternate |
| Alt 2 | https://create.roblox.com/store/asset/9112858540 | 46.01 s | Rain heard indoors through a nearly closed window, distant, tagged Loop; the hub never rains |

GAPS (no listing fits; these are my closest choices)
- WearRare: I found no warm two-note chime under a second. The pick is a 2.4 s synth elevator chime, cut at 0.6.
- WardrobeOpen: I found no wardrobe listing. Wooden cabinet doors hold the open and the close in one file, with no cloth swish.
- TakeOff: I found no cloth-pull listing. A short cloth movement stands in.
- RoomTone: the only town or village beds found carry voices (chatter, a baby crying), which the brief rules out. So the bed is crackle only.
- The ProSoundEffects library had no Roblox-owned upload in the results, and I used no APMOfficial cue: none was short enough for a UI moment.

PRINCIPLES CHECK:
- 1 World first: PASS — sounds only. CapeFlap plays from the character that sprints, and the room's sounds belong to the wardrobe on screen. Nothing opens a panel.
- 2 Show, don't tell: PASS — the clink and the rustle say metal or cloth before any text does. The chime repeats the card's rarity colour; it never replaces it.
- 3 Every action answers back: RISK — every try-on, wear, take-off, turn, open, close and sprint start now has a row. None has been heard, and four rows are near-misses (GAPS).
- 4 One clear goal: PASS — no row speaks or instructs.
- 5 The fair is alive: RISK — the room gets its bed (crackle) and the town gets cape flaps. The bed has no muffled town, and nobody has heard the loop seam (the listing says Loop).
- 6 Players' words: PASS — no player text. Row keys appear only on the Studio-only sound board.
- 7 Phone first: RISK — CapeFlap at 0.25, 3D, is "faint" by design and may vanish on a phone speaker (architecture R8). The room bed at 0.15 may too. Both get set at F3.
- 8 Calm, kind and honest: PASS — no voices, nothing loud (volumes 0.15 to 0.4), no ticking under a purchase. I passed over creaky closet doors and the walla beds. Locked and owned try-ons share the same sounds (architecture). One caution: Wear's bell shares BuyGold's family (issue #4).
- 9 Test hooks never shape the UI: PASS — no UI built. C153 Rows reads the rows by key.

HANDOFF:
- T-Interactive/games/voxelwars/ui/audio-kit-wear.json (build): 0 elements, 12 moments, 3 open questions. The ids go into Config rows and AudioAlternates in A4; nothing in this run wires them.
- WearCloth <- a Head, Cape or Outfit card tap, Wear or Wear all, for a cloth row (WardrobeRules.TryOnSounds / WearSounds; Meta.Wardrobe.WearMaterialDefault "Cloth") : 2D, StopAfter 0.35 | motion `pop` (hat) or `settle` (cape, outfit) on the clone | sound Config.Audio.Rows.WearCloth | fx WearSparkle at Epic and up, else the room burst
- WearMetal <- the same moments for the 7 metal rows in Meta.Wardrobe.WearMaterial : 2D, StopAfter 0.3 | motion as above | sound WearMetal | fx as above
- WearRare <- try-on only, rarity Epic or higher, layered on the material sound : 2D, StopAfter 0.6, Gap 0.1 | motion none of its own | sound WearRare | fx WearSparkle (10/12/14)
- CapeFlap <- AudioCharacters, rising edge: grounded, Stance "Sprint", at least 8 studs/s, kit cape : own 2D, others 3D roll 4-30, Gap 1, never looped | motion none | sound CapeFlap | fx none
- WardrobeOpen <- MetaUI BeginRoom (Theme.Wardrobe.Sounds.Open) : after UiOpen, StopAfter 0.6 | motion stud wipe, list `settle`, `ease-cam` | sound WardrobeOpen | fx none
- WardrobeClose <- the room's close (Sounds.Close, after UiClose) : StopAfter 0.35 | motion `leave`, wipe | sound WardrobeClose | fx none
- TryOn <- a tap on any non-kit card (Sounds.TryOn) and the GenericTryOnSound break : StopAfter 0.4 | motion card `pop` | sound TryOn | fx 2a's burst
- Wear <- Wear and each confirmed item of Wear all (Sounds.Wear = { Equip, Wear }) : StopAfter 0.6 | motion card edge gold `pop`, podium ring | sound Wear | fx 2a's gold ring
- TakeOff <- Take off, Back to mine (Sounds.TakeOff) : StopAfter 0.3 | motion `leave` | sound TakeOff | fx none
- TurnTick <- the turntable every 30 degrees (Sounds.Tick), at most 4 a second : StopAfter 0.1, Gap 0.25, jitter 0.04 | motion follows the finger | sound TurnTick | fx none
- Swish <- Front, Side, Back and the cape shot (Sounds.Button = { UiClick, Swish }) : StopAfter 0.35 | motion turntable glide | sound Swish | fx none
- RoomTone <- the room is open (Sounds.Room, RoomFadeSeconds 0.4) : Ambience 2D, Loop, Volume 0.15 | motion candle flicker | sound RoomTone | fx none
- Open question 1 (luau-scripter, A4): if the F1 measure shows WearRare's second tone landing after 0.6 s, StopAfter 0.8 still keeps the heard length inside C153's window (0.25 to 0.8 s). The other choice is alternate 1.
- Open question 2 (luau-scripter, C153 Rows): the temp Sound must be parented, and the check must judge IsLoaded and TimeLength, not the PreloadAsync callback alone (issue #1).
- Open question 3 (Game Master, F1): WardrobeOpen's file holds an open and a close. If MeasureStart shows the close thump inside 0.6 s, swap to alternate 2 (hangers, no door).

ISSUES:
#1 [MEDIUM]: Unparented PreloadAsync says Success for anything
Location: Edit data model, ContentProvider:PreloadAsync on a Sound with no Parent (this run's first chunk); C153 Rows ("a temp Sound gets PreloadAsync Success, IsLoaded and TimeLength > 0")
Expected: the bad id and the fake path answer Failure.   Actual: unparented, both answered Success, IsLoaded stayed false for every id and TimeLength read 0. Parented to SoundService, the controls answered Failure and the 36 real ids loaded.
Impact: a check that trusts the callback status alone would pass a broken id, and the player would hear silence.
Fix: luau-scripter — in AudioProbe's C153Rows, parent the temp Sound (as MeasureStart already does) and pass on IsLoaded and TimeLength > 0. Keep the BAD_ID control and require it to fail.

#2 [MEDIUM]: Onset and loudness unmeasured on all 36
Location: ui/audio-kit-wear.json, every row
Expected: onset of 0.08 s or less and peak × Volume of 10 or more (C153 Rows).   Actual: Edit proves only that each file loads and how long it runs. Files such as Cabinet Doors (open and close) and Wood Hits Interior Cabinet (hand slide, then a pat) may start late.
Impact: a late start under a 0.3-0.4 s StopAfter would play almost nothing.
Fix: luau-scripter — in the F1 session, run AudioProbe MeasureStart on each pick and alternate. Swap a failing pick for its alternate in the Config row Id; no new entry is needed in assets.json.

#3 [LOW]: WearRare may not sound like W0's chime
Location: Config.Audio.Rows.WearRare pick rbxassetid://9114301515
Expected: a warm two-note chime, about 0.5 s.   Actual: a 2.4 s synth elevator bell, cut at 0.6 s. Whether both tones land, and whether it sounds warm, is unheard.
Impact: the Epic-and-up moment may read as an elevator or as one flat ding.
Fix: Aiden at Ask F3 — pick between the pick and its alternates by ear. luau-scripter sets StopAfter 0.8 if the second tone needs it.

#4 [LOW]: Wear's bell shares the purchase ding family
Location: Config.Audio.Rows.Wear pick rbxassetid://9126073064 (Synth Sparkle Ding 3); BuyGold and RevealRare use 9126073001 from the same set
Expected: Wear sounds like putting something on.   Actual: a free Wear and a gold purchase may sound alike.
Impact: a player may briefly think Wear spent something. It is softer (0.35) and a different take, but nobody has heard it.
Fix: Aiden at Ask F3 — if it reads as a purchase, use alternate 2 (9114557074, a real small bell), one Config row Id.

#5 [LOW]: The room bed has no muffled town
Location: Config.Audio.Rows.RoomTone pick rbxassetid://9112780212
Expected: candle crackle and a muffled town (2a section 12).   Actual: fireplace crackle only. The village beds found carry voices.
Impact: the room is cosier but quieter than the board described.
Fix: Aiden at Ask F3 — accept crackle only, or take alternate 2 (rain through a window) for a muffled outside. A real town bed without voices would need a custom upload, which is a new ask.

WAITING ON AIDEN:
- studio_ui: Ask F3 is already filed by the architecture (the feel review). The FEEL REVIEW TABLE above is its sound half: 12 keys, each with three Creator Store pages to listen to, marked good or Redo. If he wants the room's 8 sounds later, those 8 rows come out of A4.
- No new gate: nothing was uploaded, generated or bought, and no maturity answer or price changes.

READY FOR REVIEW
