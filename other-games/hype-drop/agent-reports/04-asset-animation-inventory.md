# HYPE DROP — production inventory for a Meshy and animation-heavy build

Research agent report, 2026-10-22, filed verbatim by the Game Master (read-only research; no repo writes).
Context: Aiden asked to plan every asset and animation before building, with assets made in Meshy.
On 2026-10-22 Aiden chose **"Smooth Meshy everywhere"** (gear, venues, arena, crowd and characters), an
exception to the studio's voxel rule (decisions.md). This inventory was written before that pick.

**Citation keys**
- **A** = T-Interactive/games/drop/architecture.md (rev 2; byte-identical to reports/03-roblox-architect-rev2.md).
- **S** = experience-spec.md. **R2** = reports/02-experience-designer-board.md. **ST** = state.json. **AJ** = content/assets.json. **RM** = README.md (the game's README).
- **B** = art/board/index.html. Its line numbers are HTML source lines: frames 1-10 are B:48-97, "What stays the same" B:99-108, "Sound and motion kit" B:111-133, motion tokens B:136-147, "Renders to make" B:150-157.
- **D** = T-Interactive/docs/decisions.md (this branch).
- **GPD**, **GPN** and **GP<nnn>** are files on `origin/worktree-gp-environment`: GPD = docs/decisions.md; GPN = .claude/agents/luau-notes.md; GP<nnn> = giant-pumpkin/reports/v2/<nnn>-*.md; GP-D5 = giant-pumpkin/architecture-v2-drop5.md.
- **WB** = .claude/agents/world-builder.md. **VX** = T-Interactive/shared-assets/voxel/.

**Already built.** A voxel reference kit for all 16 templates (11 gear, 5 venues) is committed in f1ac47c: VX/src/drop/*.mjs, models/drop/*.json, renders/drop/*.png.
- `check.mjs` passes against A. It reads 518 parts in the Showcase worst case (A says ≤526) and 692 of 700 parts in total.
- Box counts per gear: lightbars 13, haze 24, speakers 70, confetti 10, lasers 25, ledpanels 16, mirrorball 93, sparks 4, fireworks 13, jumbotrons 16, hologram 7. That is 291 boxes, so 3.5K triangles at most for all 11 pieces (12 per box).
- Box counts per venue: garage 120, club 116, festival 188, stadium 52, space 49. That is 525 boxes, so 6.3K triangles at most.
- Not authored yet: Truss, TopBeam, Barricade, HeadlineFrame, SkyRigBody, WingTower, DJDeck and CrowdFan FanA..FanD (A:945-950, A:975, A:993-994).

---

## 1. 3D assets

Where things live:
- Templates: `ServerStorage.Templates.Gear.<id>` and `.Venues.<id>`, with an identical copy at `ReplicatedStorage.Assets.GearPreview.<id>` (A:230, A:234, A:907).
- Runtime gear: `Workspace.Map.Booths.Booth<i>.Gear.<id>`, cloned at `AnchorRoot.Anchor_<id>.WorldCFrame` (A:400).
- Gear template flags: WorldPivot at the anchor; Anchored; CanCollide, CanQuery and CanTouch all false (A:907). Part count is fixed (A:909).
- Every gear model gets attributes `Level` and `SpawnBeat` (A:401, A:625).

**Worst case on screen.**
- The headline WideShot shows all 8 booths (A:966, A:1164).
- The locked booth camera (FOV 45, A:664; CameraPoint A:1004) shows about 3-4 booths. This is a geometry estimate, not a blueprint number.
- The Showcase test puts every gear at level 25 on all 8 booths (A:293).

### 1a. Gear (11)

| # / id (display) | venueMin, cap | Names scripts reference | Lights | Worst case | Moves / animates |
|---|---|---|---|---|---|
| 1 lightbars (Light Bar) | 1, **4** (A:732) | Mount; Bar1..3 (Neon, recoloured to the glow); 5 `Fx.LightCones` Beams, enabled by tier (A:913) | 0 | 8 world, plus previews | Bars chase in the glow colour; beams 1..5 by tier (A:520); lands at Anchor_lightbars (cx, 34, −43) (A:1009) |
| 2 haze (Fog Machine) | 1, **2** (A:733) | HazeL, HazeR; `Fx_Haze` emitter on each; 3D Sound `FogHiss` (A:914) | 0 | 8 | Emitter rate × tier (A:521) |
| 3 speakers (Bass Stacks) | 1, **4** (A:734) | StackL, StackR, ConeL, ConeR; Attachment `Fx_Ripple` with a ParticleEmitter; Sound `SpeakerHum` (A:915) | 0 | 8 | Cone **Size** pulses each beat; ripple on drops (A:522) |
| 4 confetti (Confetti Cannon) | 1, **2** (A:735) | CannonL, CannonR; `Fx_Confetti` (A:916) | 0 | 8 | Emits on drops. It has **no row in the StageFx table** (A:518-529) |
| 5 lasers (Laser Rig) | 2, **2** (A:736) | Body, Heads; Attachments `Beam1..6`; 6 Beams to `Booth<i>.AnchorRoot.LaserTarget1..6`; 1 SpotLight (A:917, A:1020) | 1 Spot | 8, so 48 beams | Idle sweep; fans out on drops at ≤2.5 Hz; beams = 1 + tier (A:523) |
| 6 ledpanels (LED Wall) | 2, **4** (A:737) | FrameL, FrameR, ScreenL, ScreenR; `PanelGui` SurfaceGui on Back (+Z) with 12 `Bar` Frames (A:918) | 0 | 8 | Equaliser seeded per beat; bursts from the centre on drops (A:524) |
| 7 mirrorball | 2, **2** (A:738) | Ball, Chain; PointLight; `Fx_Sparkle` (A:920) | 1 Point | 8 | Spins; sparkle rate × tier (A:526) |
| 8 sparks (Pyro Cannons) | 3, **1** (A:739) | Bases (one union); 4 `Fx_Spark` emitters (A:919) | 0 | 8 | PyroBurst on drops, PyroGlow under Reduced Motion (A:525) |
| 9 fireworks (Firework Rack) | 3, **1** (A:740) | Rack; 3 `Fx_Shell` emitters (A:921) | 0 | 8 | Shells on drops (A:527) |
| 10 jumbotrons | 4, **4** (A:741) | FrameL, FrameR, ScreenL, ScreenR; `JumboGui` on Back (DisplayName, combo, headshot ImageLabel) (A:922) | 0 | 8 | UI only: headshot from GetUserThumbnailAsync (A:528) |
| 11 hologram (Hologram DJ) | 5, **1** (A:742) | Figure: Neon union 6x10x1, Transparency 0.35 (A:923, A:895) | 0 | 8 | Scale pulse (A:529) |

- Sum: 27 parts per booth, 216 for 8 booths (A:1210).
- Every piece also lands from 12 studs up on a client-local Beam "cable" over 0.8 s, then Motion.Settle, GearLand, GearCable and its test effect (A:546-548, A:663). On Moving Day it plays its test effect one per beat (A:549).
- Level tiers at levels 1/5/10/15/20 change emitters, beams and brightness, never parts (A:30, A:672).

### 1b. Holograms (`GearPreview` clones, client-local in `Booth<i>.ClientFx`)

| Use | Treatment | Worst case | Moves | Cite |
|---|---|---|---|---|
| Next-gear hologram `Hologram_<id>` | All parts ForceField, Ultraviolet, Transparency 0.55; HologramShimmer Fx and Sfx | 1 (up to 4 parts) | Shimmer. The board's float bob (B:126) is not in A | A:562-565, A:673, A:1212 |
| The Taste | Every preview, at your anchors | 11 (27 parts), for 8 beats, once | — | A:569, A:670, A:1211 |
| Gear panel icon | `Row_<id>.Icon` is a ViewportFrame of the GearPreview | up to 11 in the UI | — | A:1114 |

### 1c. Venues (5): `ServerStorage.Templates.Venues.<id>`, swapped in as `Booth<i>.Backdrop`

- Pivot (cx, 4, −42). At most 6 BaseParts. Attribute `VenueId`. Footprint x ±11, z −44..−40, y 4..22, nothing above y 22 (A:929-930). Swapped at SwapBeat (A:403-406).
- Worst case: 8 on screen, all five kinds visible in the WideShot (B:72).

| id | Parts (A:934-938) | Lights | Moves |
|---|---|---|---|
| garage | DoorFrame, FoldingTable, SmallSpeakers, Toolboard, StringBulbs (Neon) with PointLight `BulbLight` | 1 (lightFloor checks it is on, A:289) | Bulbs "breathe on the beat" (A:144, A:1032). **No driver is specified** |
| club | Walls, NeonArch, FloorTiles, Speakers, BackGlow | 0 | — |
| festival | Flats, Flags, Scaffold, FestoonLights | 0 | — |
| stadium | SteelFrame, SpotLamps (+2 SpotLights), Banner | 2 (the "≤2 per booth" in A:1227) | — |
| space | ChromeArch, Planet, Stars | 0 | — |

### 1d. Booth shell (×8, `Workspace.Map.Booths.Booth<i>`, tag Booth; 31 static parts per booth, A:991, A:1209)

| Sub-part | Names, attachments and lights | Moves | Cite |
|---|---|---|---|
| DJDeck | `DeckBody` (union 8x4x3 with jog wheels); `DeckLights` (Neon, recoloured to the glow; colour cycle on drops ≤3 Hz) | DeckLights colour only | A:993, A:999-1000, A:537 |
| NamePlate | `PlateGui` on Back: NameLabel, VenueLabel, FansLabel, TrophyLabel; Sarpanch, fixed TextSize | Text only | A:1001 |
| GlowStrip | Neon Part, colour = glow | Colour | A:1002 |
| DeckSpot, CameraPoint | Invisible markers; tags AgentMarker and CameraPoint | — | A:1003-1004 |
| AnchorRoot | 11 `Anchor_<id>`, `LaserTarget1..6`, `FillAtt.FrontFill` SpotLight (always on), `HushAtt.HushSpot` SpotLight (only during the hush) | HushSpot on/off | A:1005-1022 |
| Backdrop, Gear, ClientFx | Model; Folder; client-created folder | — | A:1024-1026 |
| CrowdPit `Fan01..18` | CrowdFan unions FanA..FanD: 2x4.5x1, **arms up**, 4 shirt colours; tag CrowdFan; attributes BoothIndex and FanIndex. Visibility = min(18, pitBase + floor(levels / 2)) | Bob by BulkMoveTo | A:994, A:1027-1030, A:408, A:1044 |
| Booth attributes | OwnerUserId, Venue, SwapBeat, FansVisible, Glow, DropStartBeat, DropEndBeat, Combo | — | A:980, A:1043 |

- **Crowd worst case:** 144 fans (8 × 18), all visible at the Space Stage or in Showcase (A:662, A:754).

### 1e. Arena and Wings (static, 25 + 6 parts, A:1207-1208)

| Asset | Names and lights | Count | Moves | Cite |
|---|---|---|---|---|
| Floor, StageDeck | Parts | 1 + 1 | — | A:954-955 |
| Barricade, Truss, TopBeam | Unions (to author) | 4 + 9 + 4 | — | A:946-958 |
| HeadlineScreen (the shared LED wall) | Part 192x24x1; `HeadlineGui` on Back: CrowdBar.Fill, CrowdLabel, TrackLabel, SongBar.Fill, RivalPanel (144 pixel Frames), VisualiserBars (24) | 1 | Visualiser bounces each beat; HeadlineBurst; rival slide-in and bow | A:959-963, A:969, A:545 |
| HeadlineFrame, SkyRigBody | Unions | 1 + 1 | — | A:964-965 |
| SkyRigHeads | Neon; `Sky1..16` Attachments → 16 Beams to Floor `SkyTarget1..16` (Enabled false); 2 SkyRig SpotLights at (±48, 35, −44) | 1 | Beams fan out on headlines | A:943, A:965, A:542 |
| WideShot, SpawnLocation | Camera marker; spawn | 1 + 1 | — | A:966, A:1035 |
| Wings L/R | Tower, Grille, `WingLights` (Neon + PointLight) | 2 × 3 | Pulse on the beat; gold on headlines | A:972-977 |

### 1f. Characters

| Asset | What A specifies | Source | Moves | Cite |
|---|---|---|---|---|
| DJ (the player's own avatar) | R15 only (studio_ui gate). Root anchored at DeckSpot + 3, WalkSpeed 0, controls off | The player's avatar; it **cannot be replaced by a Meshy model** | Neck C0 nod; `PlayEmote("cheer")`; aura | A:397, A:476, A:1338, A:537-539 |
| Aura | `AuraWisp` plus a PointLight on HumanoidRootPart for every owned booth, strength by combo tier | Fx template | Particles; flares on the downbeat | A:531-534 |
| DJ VOLT | **2D only**: 12×12 letter pixels drawn as 144 Frames on RivalPanel; boot assert that the rows are 12×12 | Config pixels | Slide-in, "bow" (a Settle dip) | A:715-718, A:265, A:545 |
| Guest rivals (weekly) | More `Content.Rivals` rows | Config | Same as VOLT | A:172 |
| Spec and board extras that A does not carry | Headphones and hands on the decks (S:147, B:66); a rival per venue as a model and a portrait (S:233, B:155); a crowd rig in outfits (B:157); a gold YOU tag (B:72); boss gear (dropped, A:728) | — | — | — |

---

## 2. Animations and motion

Almost everything is client code driven by `ClientState.beatNow()`, which is server time plus the player's audio offset (A:480). **No Animation asset is used anywhere except the default emote.**

| Thing | Driver | BPM sync | Duration | Loop / one-shot | Reduced Motion | Cite |
|---|---|---|---|---|---|---|
| DJ nod | Code: R15 Neck **C0** rotates 6° with Motion.Beat (0.12 s Quad Out) | Every beat; every other beat above 150 | 0.12 s | Loop | Unspecified | A:539, A:674, A:676 |
| DJ cheer | `Humanoid:PlayEmote("cheer")` (the default Animate emote), own client, pcall | On the drop downbeat | Emote length | One-shot | Unspecified | A:537, A:1325 |
| Aura | Particles plus a PointLight; 3 strengths | Combo tier; flares on the downbeat | — | Loop | Unspecified | A:531-534 |
| Crowd bob, sway, hands-up tilt, jump | Code: per-frame `BulkMoveTo` of anchored unions; Motion.Float (2.5 s Sine) | Amplitude by combo tier; jumps on drops. A's float is a 2.5 s cycle while the text says "to every beat" (A:1032) | Continuous | Loop | Half amplitude, no jumps; Low quality animates your booth and neighbours only | A:557-558 |
| Gear landing | Tween: 12 studs down in 0.8 s, then Settle 0.35, GearLand Fx, a cable Beam | Lands on the next downbeat (SpawnBeat) | About 1.2 s | One-shot | Unspecified | A:546-548, A:663, A:1157-1159 |
| Gear test effect, Moving Day roll call | FX and Sfx per gear | One per beat, in Content.Gear order | 11 beats at most | One-shot | — | A:548-549 |
| Lightbars, haze, speakers, lasers, ledpanels, mirrorball, sparks, fireworks, jumbotrons, hologram | See 1a | Beat pulses use Motion.Beat at ≤4% scale; sweeps ≤2.5/s; colour ≤3 Hz | — | Loop, plus drop bursts | Lasers become a fixed fan; pyro becomes PyroGlow; confetti × 1/3 | A:518-529, A:1155 |
| Hush | Booth lights to 40% over 0.1 s; HushSpot on at 6 | 0.4 s before the downbeat | 0.4 s | One-shot | Same | A:536, A:649 |
| LED wall | SurfaceGui frames: visualiser, CrowdBar, HeadlineBurst | Every beat | — | Loop | The spec says cross-fade instead of burst (S:198, B:81); not in A | A:969, A:542 |
| WingLights, SkyRig | Light colour and Beams Enabled | Beat pulse; headline | 16 beats | Loop / event | — | A:977, A:542 |
| Venue swap | Backdrop swap, pit fill, grade tint | At SwapBeat | Instant | One-shot | — | A:403-406, A:1174 |
| Camera intro | Code: ease from 14 studs back (EaseCam) | — | 1.5 s | One-shot | Cut straight in | A:506, A:144 |
| Drop punch | Code: FOV −6 in 0.1 s, back in 0.25 s (cameraKick setting) | Downbeat | 0.35 s | One-shot | Off | A:507, A:664 |
| Pyro shake | 0.35 studs | On pyro | 0.25 s | One-shot | Off | A:508 |
| Headline lineup | Ease to WideShot at FOV 60 | 16 beats | 8 s at 120 BPM | One-shot | 0.3 s cross-fade to Night ink at 50% | A:509, A:511 |
| Moving Day camera | Pull back 14 studs, push in | At SwapBeat | 3 s | One-shot | Cross-fade | A:510-511 |
| DJ VOLT | Frame tweens: slide in (Settle, 2.5 s); bow (Settle dip) | Boss gap | 2.5 s | One-shot | — | A:545, A:657, A:1168 |
| UI | Motion tokens Pop 0.18 Back Out, Settle 0.35, Leave 0.2, Count 0.6-1.2 s; ApproachRing (2 pooled frames, 2.2× to 1× **exactly on the beat**); judge pop 0.35 s; ring snaps, flashes or wobbles; VenueButton pulse; HoloTag nudge; card pops | Ring is beat-locked | See tokens | Loop / event | Pop becomes a fade, float off, beat brightness only (B:138-147); **the HUD never moves** (A:512) | A:674-675, A:686, A:1081-1084, A:1072 |

**The drop, beat by beat** (A:1143-1155, A:496-500, A:366-374; 120 BPM, so 1 beat = 0.5 s):

| When | What happens |
|---|---|
| Armed, at least 4 beats ahead | Downbeat D = nextBar(k + 4). DropTag turns gold, hands rise, Riser plays, BuildFilter ramps to −30 dB low and −12 dB mid over 4 beats |
| D − 0.4 s | Music to 0.08×, HushKick, booth to 40% in 0.1 s, HushSpot on |
| D | DropHit and CrowdRoar; filter off; camera punch; lasers fan; PyroBurst, Confetti and fireworks Emit (each burst ≤40 × tier × quality); LED burst; mirror-ball sparkle; DeckLights cycle; cheer emote; aura flare; "DROP! x3" banner |
| D to D + 8..16 beats | Eruption: pulses on the beat, sweeps ≤2.5/s, ×3 pay |
| DropEndBeat | PayoutChord, Applause, PayoutCard count-up. The first drop also plays the Taste |

The headline repeats this for every client: a 4-beat riser, then the hush, then 16 beats of lineup (A:1162-1166).

---

## 3. FX templates and other effects

**`ReplicatedStorage.Assets.Fx.<Name>`** (A:231, A:925-926): world-builder authors them; **built-in rbxasset textures only**; each burst ≤40 particles. Main asserts all 12 exist at boot (A:262).

| Fx | Content |
|---|---|
| TapSpark | Gold sparks (perfect tap) |
| FizzleSpark | Grey sparks (off-beat) |
| AuraWisp | Attachment with an emitter (sparkles texture, #FF3DA8 to #8A5CFF, LightEmission 1) plus a PointLight #FF3DA8 |
| Confetti | Drop burst |
| PyroBurst | Spark column plus a warm glow |
| PyroGlow | Steady column (Reduced Motion) |
| FogPuff | — |
| LaserBeams | Beam style template |
| LightCones | Beam style template |
| HologramShimmer | — |
| GearLand | Dust ring #C9C2E6 |
| HeadlineBurst | Centre burst "on the LED wall", which is a SurfaceGui part; the medium is unclear |

**Inside the gear templates:** emitters `Fx_Haze` ×2 (smoke_main.dds), `Fx_Ripple` (cyan ring), `Fx_Confetti` (default square texture, 5 neon colours), 6 laser Beams (no texture, Width 0.3, FaceCamera), `Fx_Spark` ×4 (sparkles_main.dds), `Fx_Sparkle`, `Fx_Shell` ×3 (A:913-923). Gear 3D sounds: FogHiss (RollOffMaxDistance 40) and SpeakerHum.

**Lights:** FrontFill ×8 (Brightness 1.2, Range 30, Angle 70); HushSpot ×8 (Brightness 6) (A:1021-1022). SkyRig 2 Spots; WingLights 2 Points; BulbLight; stadium SpotLamps 2 Spots. Laser Spot and mirror-ball Point per booth; aura PointLights (client) (A:1220-1232).

**Post-processing:** NightSky (default textures, 3000 stars), Atmosphere, StageBloom (0.6, Size 24, Threshold 1.6: only Neon and SurfaceGuis bloom), VenueGrade tint per player (A:240-241, A:879-882, A:554).

**Texture uploads A needs: none.** Only rbxasset smoke and sparkles plus the default square texture (AJ note).

---

## 4. Audio

**Tracks.** 5 rows, all `soundId 0` (silent and playable). Instrumental only, from Roblox's licensed music library, no vocal samples (A:108). Every id must pass PreloadAsync in this place and be listed in AJ `verified` (A:139, A:1193-1197). BPM, offset and musicDrops are measured with an AudioAnalyzer probe (A:1196).

| Row | BPM | Beats | Length | Cite |
|---|---|---|---|---|
| warmup "Warm-Up" | 100 | 112 | 67 s | A:709 |
| groove "Groove Line" | 120 | 128 | 64 s | A:710 |
| neon "Neon Rush" | 128 | 128 | 60 s | A:711 |
| bounce "Big Bounce" | 124 | 124 | 60 s | A:712 |
| boss1 "Midnight Rush" (DJ VOLT) | 150, pattern "1101" | 96 | 38 s | A:713 |

Gaps: 3 s between set tracks, 5 s before a boss (A:656). Weekly "Weekend Headliner" rows add more tracks (A:172).

**Sound objects:** DropMusic (Volume 0.8) with an Equalizer `BuildFilter`; BeatClick (built-in electronicpingshort.wav, no upload); CrowdBed, looped (A:237-239, A:680-681). Volume steps and ComboStep pitch steps (A:679, A:682).

**`Balance.Audio.Sfx`: 39 keys, every one 0 until verified.** Declared at A:683 and listed in AJ (44 slots: 5 tracks plus 39 SFX; ST:18).

| Group | Keys and trigger (cite) |
|---|---|
| Tap | TapPerfect (clap), TapGood, TapOff (muffled thud), CrowdHey (every 4th perfect), ComboStep (pitched pluck), ComboLost (record slow-down). A only declares them; their triggers come from the board (B:116-120) |
| Drop | Riser (A:498), HushKick (A:499), DropHit (A:500), CrowdRoar (A:1147), PyroWhoosh (only B:123), PayoutChord and Applause (A:1153) |
| Gear | GearCable (A:548); GearTest_lightbars, _haze, _speakers, _confetti, _lasers, _ledpanels, _mirrorball, _sparks, _fireworks, _jumbotrons, _hologram (11 keys; A:548, A:1159); HologramShimmer (A:565); CantAfford (A:568) |
| Headline | HeadlineHit (A:500); StadiumRoar (declared only; B:128 "stadium roar layered") |
| Boss | BossRewind and BossToms (A:1168), CrowdChant (A:1170), CrowdAww (A:1171) |
| Venue and UI | VenueDoors (A:1174), PanelOpen and PanelClose (A:1112) |
| Ambience | CrowdBed (A:239), FogHiss and SpeakerHum (3D spot sounds, A:914-915) |

The family is music and stage sounds, no air horns, UI sounds under 0.6 s, and never coins, slots or ticking (S:159-167, B:112).

---

## 5. UI art

| Item | Source | Upload needed? | Cite |
|---|---|---|---|
| Fonts | Michroma for numbers, Sarpanch for labels, GothamSSm as fallback (Roblox built-in families) | No | A:689, A:1322 |
| Glass panels | Properties only: #0B0716 at 0.22 transparency, #8A5CFF stroke 1.5 px, 12 px corners | No | A:690, A:1053 |
| HypeMeter fill | UIGradient #FF3DA8 to #8A5CFF | No | A:1061 |
| Beat ring | UIStroke circle plus Frames (Target, Approach, PatternTicks) | No | A:1079-1084 |
| Gear, boost and message icons | Emoji glyphs in Content (Emoji 12 or older; each must be captured) | No | A:732-742, A:804, A:806 |
| Gear panel icons | ViewportFrame of GearPreview | No (it renders the 3D asset) | A:1114 |
| GoalChip `Icon`, VenuePanel `GearChecklist` icons | **Source unspecified** | ? | A:1064, A:1121 |
| DJ VOLT portrait | 144 Frames from pixel rows | No | A:545 |
| Player headshots | GetUserThumbnailAsync at runtime | No | A:528 |
| Game icon and thumbnail | "Voxel DJ…"; "dim garage vs Space Stage" | Yes (releases/) | A:94-95, RM:61 |
| Pass and product images | Not covered (pricing gate) | Probably | A:1339 |

**A needs zero image uploads in game today.** The spec's "square icon render per gear" (S:231, B:154) was replaced by ViewportFrames.

---

## 6. Budgets and performance constraints

| Budget | Value | Cite |
|---|---|---|
| Parts | 700 budget (hard limit 3,000); Showcase worst case ≤526 = 495 server + 31 client (check.mjs reads 518) | A:10, A:1204-1217 |
| Per-template part caps | Gear `row.parts` (4,2,4,2,2,4,2,1,1,4,1); venues ≤6. Main asserts both at boot | A:260-261, A:730-742 |
| Lights | High ≤60 (52 steady), Mid ≤24, Low ≤10 (your booth plus the SkyRig) | A:671, A:1220-1232 |
| Particles | ≤40 per burst; scale 0.3 / 0.6 / 1 (Low / Mid / High); on Low your drop ≤about 110, others confetti only, steady ≤about 250 | A:668-669, A:1234-1237 |
| Quality tiers | Low at ≤3, High at ≥8; Mid draws full fx on 1 neighbour each side; Bloom 0.6, or 0.3 on Low | A:550-553, A:667-673 |
| Lighting floor | Brightness ≥1; ambient luma ≥0.28; outdoor luma ≥0.33; exposure 0..0.6; contrast ≤0.2; bloom threshold ≥1.2; atmosphere density ≤0.3; FrontFill ≥1; grade tint luma ≥0.85. Set values: Ambient #5A4A80, Outdoor #6E5C9C, Brightness 1.2, exposure +0.3 | A:691, A:281-289, A:872-883 |
| Photosensitivity | ≤3 Hz brightness change; sweeps ≤2.5/s; beat pulses halve above 150 BPM; no full-screen white or red; one hush dim per drop | A:112-118, A:669, A:676 |
| Phone layout | 844x390 landscape; text ≥14 px; targets ≥44 px; top 58 px band and bottom-right 180x180 kept clear; DeviceSafeInsets | A:1051-1055, A:1333 |
| Camera framing | Booth ≥40% of the width; DJ torso at x 0.45-0.55, y 0.45-0.62; checked at 16:9 and 844x390 | A:898-904 |
| Streaming | `StreamingEnabled = false`: every client renders every booth | A:868 |
| Players, scripts | 8 players; 28 scripts | A:42, A:214 |
| FPS | "the FPS read" in Test 7 has **no numeric target** | A:1201, A:1320 |
| Not covered at all | Triangles, draw calls, MeshParts, texture resolution or memory, SurfaceAppearance, skinned meshes or bones, Animation tracks or Animators, join download size or time | — |
| Measurement limit | Studio exposes no triangle counts to scripts (RenderBreakdown timings only) | GP199:33 |
| Union limits | About 20K triangles per union (keep under 10K); one material per union | VX/README:83-89 |

---

## 7. What A assumes about asset style, and what a switch to Meshy meshes changes

**The assumptions:**
- Everything is voxel unions or single-colour Parts on a 1 or 0.5-stud grid, SmoothPlastic, palette hexes, Neon only for lights (A:890-896).
- Built by world-builder with VoxelBuilder from `VX/src/drop` (A:893, A:1180; WB:202-215).
- The studio rule is "every game is voxel" (D:83-88). On the Giant Pumpkin branch it was refined to "Meshy shapes are allowed **when voxelized** … **Smooth Meshy meshes are not used in the world**" (GPD:460-462).
- world-builder may use `generate_mesh` only for exceptions the architecture names (WB:71, WB:221, WB:314).

| Contract | Where | What a smooth or textured Meshy mesh does to it | Needed |
|---|---|---|---|
| Voxel art direction | D:83-88; GPD:460-462; A:890-896; WB:202-206 | A direct conflict | Aiden's decision recorded in D; architecture rev 3 with the exception list |
| Palette | A:697-700; `palette.mjs`; check.mjs (≤12 keys, palette only) | Meshy textures are free colour | Quantise textures to the palette, or ship untextured meshes coloured per part |
| Recolour by name | applyGlow on DeckLights and GlowStrip (A:407); Bar1..3 to the glow (A:913); DeckLights cycle (A:537); "script-touched parts are single-colour Parts" (A:892) | A textured MeshPart or SurfaceAppearance does not take `Color` the same way | Keep script-touched pieces as plain Neon Parts; mesh only the bodies |
| Neon-only bloom | Bloom threshold 1.6 (A:881); Figure is Neon at 0.35 (A:895, A:923) | PBR albedo will not bloom; emissive needs Neon | Neon "light" sub-parts on every mesh |
| Part-count asserts | Main (A:260-261); StageService (A:402, A:909); Test 7 (A:1201); check.mjs | MeshParts are BaseParts, so the asserts still pass, but parts stop measuring cost | New per-asset triangle and texture caps, enforced offline at import (GP199:33) |
| GearPreview as an identical copy | A:230, A:907 | Fine for memory (shared asset ids) | — |
| Hologram material | ForceField, Ultraviolet, 0.55 (A:564, A:896) | SurfaceAppearance or TextureID will probably override ForceField | HoloShop must strip SurfaceAppearance and TextureID on the clone; prove it in Studio |
| ViewportFrame panel icons | A:1114 | PBR or texture look in a ViewportFrame needs checking | Prove in Studio |
| Attachments, emitters, lights, sounds with exact names | A:913-923, A:934, A:937, A:1005-1022 | Meshy exports carry none, and the pivot sits at the mesh centre | A post-import socket step: names, WorldPivot at the anchor (A:907, A:929) |
| SurfaceGuis on the Back (+Z) face | PanelGui (A:918), JumboGui (A:922), PlateGui (A:1001), HeadlineGui (A:961) | A MeshPart face is its bounding-box face | Keep screens as flat Parts |
| Per-part motion | Cone Size pulse (A:522); Ball spin separate from Chain (A:526); Figure scale pulse (A:529) | A single fused mesh cannot move part of itself | Split moving pieces into named parts |
| Crowd | CrowdFan UnionOperation, BulkMoveTo, arms up, 4 variants (A:994, A:1044, A:557) | A skinned or animated Meshy crowd means up to 144 Animators | Rigid meshes on BulkMoveTo, or a few animated "hero" fans |
| Venue limits | ≤6 parts, footprint, y ≤22 (A:929-930); lightFloor checks the Garage lights (A:289) | Meshy proportions may break the footprint and the HeadlineScreen band | Size to the footprint before generating |
| Readability | LightFloor checks Lighting values only (A:281-289); human-eye capture (A:1268) | Dark PBR albedo can go muddy and is not caught | An albedo floor and captures at 844x390 |
| Camera acceptance | A:898-904 | Bigger silhouettes can hide the DJ | Recapture after the meshes |
| Fx textures | Built-in rbxasset only (A:925) | High-res FX need uploads | New ids into AJ and Foreman C3 (RM:45-46) |
| Asset verification | AJ is audio only; C3 flags any `rbxassetid` in scripts (RM:45) | Animation ids in scripts must be verified | New AJ kinds: animation, image (mesh ids live in the place, not the mirror) |
| Avatar | R15 gate (A:1338); nod and emote (A:537-539) | A Meshy rig is not R15 and cannot drive players' avatars | Meshy animations only on NPC rigs |
| DJ VOLT | Pixel rows plus a 12×12 assert (A:265, A:715) | A 3D or rendered VOLT needs an image (upload) or a place on stage (no slot in the layout) | Design decision |
| Metadata | "Icon: a voxel DJ" (A:94); originality row (A:81) | Wording | Update |
| Build order and gates | world-builder templates come first (A:1180); Meshy credits are Aiden's (GPD:462); a Studio import needs Aiden's 3D-import click unless the bridge does it (GP-D5:1757); standing credit OK given for Giant Pumpkin (GP-D5:1769) | The Meshy pipeline becomes the critical path | A HYPE DROP spend gate in ST |

---

## 8. Open questions A leaves for art and animation

1. Meshy or voxel for each asset: A has no rule beyond voxel (A:890). Which of the 16 existing voxel references get replaced?
2. Budgets for triangles, textures, bones and animation tracks, and an FPS target number (A:1201).
3. Crowd scale: labels say "60 / 2,000 / 40,000 / Everyone", but the pit holds at most 18 per booth (A:753-754, A:662). The spec wanted impostors (S:149, S:228).
4. Hands up: fans are modelled arms-up (A:994), yet "hands rise" (A:1144) and "hands-up tilt" (A:557). What is the rest pose?
5. Crowd timing: sway "to every beat" (A:1032) or the free 2.5 s float (A:557, A:674)?
6. Garage bulbs "breathe on the beat" (A:144) have no StageFx driver (A:516-554).
7. Laser sweep mechanism: the beams aim at fixed `LaserTarget1..6` (A:917, A:1020). Do the targets move, or do the heads rotate?
8. Lightbars LightCones: where do the 5 beam targets sit (A:913, A:926)?
9. Confetti gear behaviour is missing from the StageFx table (A:518-529).
10. Which drop FX fire before the matching gear is owned? The first drop's confetti popper (A:149) vs the downbeat emits (A:537).
11. Gear cable Beam attachment points are not specified (A:547), and floor gear sits far below the TopBeam.
12. Reduced Motion for the nod, aura, gear landing, roll call and LED burst. A covers the camera, crowd and drop (A:511, A:558, A:1155); the spec asks for more (S:194-199).
13. Pulses at exactly 150 BPM: the rule says "above 150" (A:116), but the boss "pulses every other beat" (A:1169).
14. Boss tempo: 150 BPM (A:713) vs 172 on the board and in the spec (B:77, S:95).
15. Is VOLT 2D only? The spec wants a model per venue plus a portrait (S:233, B:155). Is a Settle dip enough as a "bow" (A:545)?
16. The DJ look: headphones, hands on the decks, both arms up (S:147, B:66) vs only the nod and the cheer emote (A:537-539).
17. The gold YOU tag (B:72) is not in A.
18. Icon art: GoalChip and GearChecklist icon sources (A:1064, A:1121); square renders (S:231) vs ViewportFrames (A:1114); pass and product images.
19. ledpanels: one PanelGui or one per screen (A:918)? What medium is HeadlineBurst (A:926)?
20. Triggers for the declared-only SFX keys (Tap*, CrowdHey, ComboStep/Lost, PyroWhoosh, StadiumRoar; A:683). They exist only on the board.
21. Does each licensed track's own drop fall inside its 38-67 s window (A:709-713, A:652)?
22. The per-venue Space look relies on a ≤6-part backdrop under one shared NightSky (A:879, A:938).

---

## Lessons from Giant Pumpkin

- **The people.** R15 joints were kept, so the Roblox Idle 507766388, Walk 913402848 and Wave 507770239 still apply and no rig code was needed. Turning on the chibi body would have needed new animations (GP198). The bodies are unions; AutomaticScalingEnabled is false; faces are painted on (GP199:20-24). Plastic, not SmoothPlastic (GP199:24, GP199:80). A 0.25-stud longer toe sank the walk by 0.19 studs (GP199:58). About 16 unions per rig raised arrival fill-in by up to about 0.3 s per 16 unions on a cold join; the fallback is greedy-meshed MeshParts that the GM uploads (GP198 issue #2, GP199:34-43). Meshy drops held props and its faces are finer than the voxels: about 1 hour of hand work per person (GP198 #5). 221 credits went on 11 pictures, 10 textured models and 1 untextured cat (GP198).
- **Marmalade the cat.** 8 unions with pivot Attachments; no Animator. A pure server-clock module (CatRules) so every client draws the same thing. Forward kinematics sent in one `BulkMoveTo` per LOD tier: Near every frame, Mid at 1 Hz, Far never. The blink is a colour swap (UsePartColor). Hearts are a pooled BillboardGui of pixel Frames. The keeper's stroke writes Motor6D over the Animator in PreSimulation and skips EvaluationThrottled frames (GP209, GP210:13-28, GP211).
- **Notes:** a union's CollisionFidelity lands only after a yield; Box fidelity collides as the whole bounding box (GPN:644-647). Studio often draws 0 frames, so captures were impossible in GP209 and GP210:165-168 (GPN "Studio can stop rendering").

---

## The 10 biggest planning risks for an animation-heavy, high-res version

1. **The studio rule conflict.** "Smooth Meshy meshes are not used in the world" (GPD:460-462, D:83-88, WB:202-206, WB:314). The rev 2 blueprint, check.mjs and the existing 16-model voxel kit all assume voxel. Aiden needs to decide this, it needs recording in D, and architecture rev 3 must follow before any credits are spent. *(Decided 2026-10-22: Smooth Meshy everywhere.)*
2. **There is no budget for the costs that matter.** A budgets parts, lights and particles only (A:1204-1237). Triangles, texture memory, draw calls, bones and join size have no budget, and the FPS check has no target. Studio cannot read triangles (GP199:33). With `StreamingEnabled = false` (A:868), up to 8 copies of 11 gear pieces plus 8 backdrops are all drawn at once. The voxel gear kit totals about 3.5K triangles; one raw Meshy piece can be ten times that.
3. **The crowd at scale.** 144 fans run on cheap BulkMoveTo rigid bodies (A:557, A:1044). Skinned, animated Meshy fans would mean up to 144 Animators on phones, and the venue crowd promises (60 to "Everyone") are not designed at all.
4. **Recolour, glow and hologram contracts break on textured meshes.** These are the glow recolours (A:407, A:913), Neon-only bloom (A:881), the ForceField hologram (A:564) and the palette checks. Every mesh needs separate plain named Neon or recolour parts, or the look silently stops working.
5. **The DJ is the player's R15 avatar** (A:1338, A:537-539). Meshy rigs and animation presets cannot drive it. Animation assets must be uploaded by and owned by the experience's creator. Any id in a script must pass C3 verification (RM:45). Studio imports need Aiden's click (GP-D5:1757).
6. **Beat lock.** Today every motion is a code tween keyed to the server beat clock (A:480). Authored Animation clips have a fixed tempo, so they need AdjustSpeed to five BPMs (100-150), phase re-sync after hitches, and the halving above 150 BPM. Animator throttling on far rigs (GP210:28) breaks the lockstep, and the photosensitivity caps (A:113-118) apply to every new emissive or animated effect.
7. **Readability in a dark scene.** The LightFloor checks Lighting values, not albedo (A:281-289). The studio has shipped a black build before (A:1303). Dark PBR textures can fail on phones in sunlight unnoticed. Visual proof is fragile because Studio often draws 0 frames (GPN, GP209).
8. **Join time and memory on low-end phones.** Many unique high-res texture sets (up to 4 PBR maps each) with no streaming, on 844x390 mid and low-end devices. Giant Pumpkin already measured join fill-in costs (GP199:34-43).
9. **Socket and rig churn.** Each mesh needs exact child names, attachments, lights, emitters and sounds, WorldPivot at the anchor, flat Back-face SurfaceGui parts, footprint and height limits, and split moving pieces (A:907-938, A:1005-1022, A:898-904). Meshy outputs none of these and drops fine details (GP198 #5). Without a per-asset "socket spec" written before generation, every import becomes rework, and the template step (A:1180) is the critical path for the scripter.
10. **Credits, consistency and scope creep.** About 40 or more distinct assets: 11 gear, 5 venues, the arena, wings, deck, 4 or more crowd variants, VOLT and future guest rivals. They must look like one set, which is hard to get from AI generation; one credits pool is Aiden's (GPD:462), and Giant Pumpkin's standing OK (GP-D5:1769) does not obviously cover HYPE DROP. The spec's dropped extras (rival per venue, boss gear, impostor crowds, headphones; S:141, S:149, S:233, A:728) will push back in once real 3D is on the table.
