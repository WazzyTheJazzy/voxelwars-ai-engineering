# HYPE DROP — Experience spec: "Showtime" (cycle 2)

Run: HYPE DROP cycle 2 "Showtime" (storyboards for Aiden's picked moments) | Author: experience-designer (board mode)
Brief: `briefs/c2-showtime.md` (picks 1, 2, 3, 6, 7, 8, 10, 11, 12, 13, 14) | Board: `art/board-showtime/index.html`
Systems spec: `reports/c2/roblox-architect-showtime.md` (FD1-FD8, written in parallel; "FD<n>" below) | Base: `architecture.md`
rev 2 + rev 3 (`reports/06`) + rev 3.1 (`reports/09`) | Clips made: `art/meshy/credits.md` (2026-10-26, 18 credits)
Status: **waiting on Aiden's four calls** (section 8). Everything else here is decided.

---

## 0. How this spec fits the systems spec

- The systems spec owns structure, timing, signals, modules and names (FD1-FD8). This spec uses those names exactly and
  owns what FD6 leaves to it: **the look of every hook** marked `[look: ...]` (section 4), the character of every sound
  (4.7), the copy wording (4.8), and the player-facing intent of each moment (section 3).
- The board's frames follow FD3's timings. Where the board shows an option the systems spec does not have yet (Aiden's
  calls B), section 7 says exactly what that option changes.
- Section 7 also lists a few look-level additions and one framing concern; none needs a new remote, attribute or
  data field.

## 1. What the player gets

| Moment | The feeling | Where |
|---|---|---|
| 1 Welcome to the Club | "My stage just turned into the next venue, and everything I own came with me." | gap after the song you booked in |
| 2 DJ VOLT's entrance | "He's calling me out." | gap before every Boss Set |
| 3 Boss victory / loss | "My whole rig celebrated with me" / "He got me this time, rematch soon." | gap after every Boss Set |
| 6 New gear close-up | "Look what I just bought." | the moment a new piece lands |
| 7 Tier-ups | "That piece just levelled up, I can see it." | the beat a level hits 5, 10, 15, 20, 25 |
| 8 In the zone | "The crowd is chanting for me." | combo x4 |
| 10 Fan milestones | "My crowd is growing." | 100, 1,000, 10,000 fans |
| 11 Between songs | "I know exactly when to start." | every gap |
| 12-14 Moves | the DJ, the crowd and VOLT react in body, not just in light | inside the moments above |

## 2. Rules, in player terms (FD1 holds every detail)

- **The camera only moves between songs.** Shows play in the gap, which stretches to fit them (6 s before a Boss Set,
  8 s after it, 10 s after a song in which someone booked a venue). Mid-song moments never take the camera; the zone's
  2° creep and the victory push are framings, not takeovers.
- **Long the first time, short after, a card when there is no room.** Any tap skips to the end state.
- **Thin black bars mean "relax, this is a show."** The HUD fades out with them and back in before the count-in, which
  always owns the last three beats.
- **Reduced Motion:** camera flights become NightInk cross-fades; no shake, spin, glitch bars or pops; effects fade.
- **Light that never strobes:** every brightness change goes through the flash governor (≤ 3 extremes a second), no
  white or red full-screen flash, glitch bars step at most twice a second, pulses go every other beat from 150 BPM.
- **Your show is yours:** others see your booth change (no camera); VOLT, the count-in and the boss timing are shared,
  each client drawing VOLT over its own booth.
- **Kid safe (Minimal):** VOLT's loss is comic (hands on head, a wobble and spin, pixel sparks, then a bow; never a
  fall, smoke or damage); his win dance never points at or mocks the player; the gear close-up is a showcase of a piece
  bought by name (no box, shake or reveal delay); no free text; the VS card says YOU, never a name.

## 3. The moments (intent and look per beat; FD3 owns the exact timeline)

### 3.1 Welcome to the Club (FD3.1; long 7.0 s, short 3.0 s)
- **Booking (mid-song):** the VenuePanel closes; the Ticker slides up gold: "THE CLUB OPENS AFTER THIS SONG 🎟". Your
  Cheers pay the new rate at once, which is the instant reward; the room waits for the show.
- **Option A, door and crane (FD3.1 as written):** on the last closing beat the VenueShutter rolls down over the garage
  (ribbed EdgePurple door with a magenta glow strip on its bottom edge); the camera rises (VenueCrane); the door rolls up
  on an empty stage; the Shell, props and Neon parts pop in one every 0.4 s (MeshPart 0.85 → 1 with a fade).
- **Option B, hologram print (section 7.1):** a LaserCyan scan plane sweeps down the old backdrop, turning it into the
  shop's hologram look (ForceField, Ultraviolet), which fades; the new backdrop appears as a hologram and the scan plane
  rises from the deck, turning each part solid as it passes. Camera backs away instead of rising.
- **Both:** the camera settles on the hero shot; lights snap on one every 0.4 s (venue pulse parts first, then your gear
  in Content.Gear order, LightSnap rising a semitone each); the Club crowd runs in from the back and the field rows rise;
  the ShowCard (venue style) "THE CLUB" / "60 FANS" / "×2 👏 · gear up to LV 10 · 3 new gear"; DJ_VictoryPose; the crowd
  celebrates; release, HUD back, count-in.
- **Look intent:** the title is the only big text of the show; everything else is light and motion.

### 3.2 DJ VOLT makes an entrance (FD3.2; long 3.6 s, short 2.4 s)
- The camera looks up at the wall above your booth (VoltWall). ShowLayer.Glitch: six bars step sideways (twice a second
  at most, steady brightness) while the section fades to black over 0.9 s. In the black, ShowLayer.Eyes: VOLT's cyan
  pixel shades fade in with a small white glint (friendly sunglasses, never eyes in the dark). The black fades out and
  VOLT is there: Rival_Challenge (a finger wag, then a point straight at you). The VsCard pops: your headshot in your
  glow colour vs VOLT's pixel face in cyan. Camera home; the tug bar and song bar return; the count lands on the wall
  and in your ring with the toms on 2 and 1.
- **Short:** camera stays home; VOLT slides in as today, points at 1.0 s, VsCard 1.0-2.4 s.

### 3.3 Boss victory / loss (FD3.3; win long 5.0 s, short 3.0 s; loss 3.0 s)
- **Win:** VOLT plays Rival_Spin (hands on his head, a head shake, an arms-out wobble, the turn added in code) while
  ShowLayer.Sparks fizz around him in gold and cyan; your whole rig fires once (fireAll); your DJ spins; the camera
  pushes in (VictoryPush); a gold TrophyRise climbs from the deck onto your name plate; DJ_VictoryPose; the ShowCard
  (result style) "YOU BEAT DJ VOLT!" / "+4,200 👏 +200 👥 🏆" (+ "New glow: Lime ✨" on the first win, section 7.2);
  VOLT takes his bow (Rival_Bow).
- **Loss:** Rival_Dance (Gangnam Groove) on the wall; your DJ bows (DJ_Bow); the ShowCard (loss style) "So close!" /
  "Rematch in 3 songs 🎧". Nothing is lost, nothing mocks.

### 3.4 New gear close-up (FD3.4; 2.4 s, every new piece)
- The Ticker slides up "NEW GEAR · Light Bar" with the piece turning slowly in its Icon (section 7.2 suggests the
  pop-out window and the effect words); HushSpot sweeps across the real piece once (1.0 s, governed, the hush wins);
  your DJ points at it (existing DJ_Point). With jumbotrons (else LED Wall) on Mid/High, both screens show the same
  close-up with "NEW" for 2.4 s.
- **Option B (world only, section 7.1):** no Ticker for gear; an UnboxTag in the world under the piece.

### 3.5 Tier-ups (FD3.5; on every booth)
- The TierRing blooms gold around the piece (grows to 1.6× and fades in 0.6 s) with the piece's test burst; the
  TierGlint stays and grows with each tier, so a high-level piece twinkles across the stage. Your first tier-up ever
  adds the Ticker "TIER UP · Light Bar LV 5" (MAX: "Light Bar · MAX").

### 3.6 In the zone (FD3.6)
- Combo x4: ZoneTrail's three gold rings trail your approach ring; the crowd chants HEY every other beat with fist pumps;
  your DJ head-bangs (DJ_HeadBang); the camera creeps in 2°. First time ever: Ticker "IN THE ZONE". One miss and it
  winds down over two beats.

### 3.7 Fan milestones (FD3.7)
- Fans pass 100 / 1,000 / 10,000: Ticker gold "1,000 FANS!"; two new fans run in from the nearest side and stay (pit
  bonus); the pit does a wave across two beats (Crowd_HandWave); the back row sways phone lights for eight beats
  (Crowd_Sway with PhoneLight parts held above raised hands); your DJ pumps the crowd (DJ_CrowdPump).

### 3.8 Between songs (FD3.8; every gap)
- Option A (FD3.8 as written): the wall and the Ticker show "NEXT · Groove Line" / "120 BPM"; your DJ waves (DJ_Wave);
  the crowd claps (Crowd_Run in place); 3, 2, 1 land on the wall and in your ring with hollow ghost rings closing on each
  count beat and a CountTick; beat 0 clears everything. New players also see CountHint "Tap with the count" (7.2).
- Option B (section 7.1): the camera tilts up to the wall for 3 and 2 and drops back on 1.

## 4. Looks for every hook

Palette (Content.Palette): NightInk #0B0716, StagePurple #1E1236, DeckPurple #2A1C4A, EdgePurple #3A2860, TrussViolet
#4A4066, AuraMagenta #FF3DA8, LaserCyan #2EF2FF, Ultraviolet #8A5CFF, PerfectGold #FFD34D, ChromeWhite #F2EEFF,
ChromeShade #C9C2E6. Fonts: numbers and titles `Ui.FontNumbers` (Michroma), labels `Ui.FontLabels` (Sarpanch Bold).
Glass = `Ui.GlassColor` at `Ui.GlassTransparency`, UIStroke `Ui.GlassStroke` `Ui.GlassStrokeThickness`, UICorner
`Ui.CornerPx`. Text sizes are fixed TextSize at the 844×390 reference (TextScaled false), never below 14.

### 4.1 `StarterGui.ShowGui` (FD6)
| Hook | Look |
|---|---|
| `Letterbox.TopBar`, `.BottomBar` | Solid NightInk (BackgroundTransparency 0), no stroke, no corner. In: slide from off-screen with Motion.Settle (0.35 s); out: Motion.Leave (0.2 s). ZIndex above the world, below every card. Under Reduced Motion: fade instead of slide. |
| `Letterbox.BottomBar.SkipHint` | "TAP TO SKIP", Sarpanch Bold 14, ChromeShade at TextTransparency 0.3, centred in the bar; appears 0.8 s after the bars (so the song's last taps never read as a skip); long versions only. |
| `ShowCard` (shared frame) | Pop in from `Ui.PopFromScale` with Motion.Pop, leave with Motion.Leave; under Reduced Motion fade only. Three styles set by Showtime per moment (attribute `Style`): |
| `ShowCard` style **Venue** | No glass. `Title` Michroma 44, ChromeWhite, UIStroke in the venue's `accentHex` (2 px, transparency 0.35) as a glow. A 4 px accent bar under the title (child Frame `AccentBar`, accentHex, 0.36 of the card width). `Subtitle` Sarpanch Bold 22 in accentHex ("60 FANS"). `Detail` Sarpanch Bold 16 ChromeWhite on a glass pill ("×2 👏 · gear up to LV 10 · 3 new gear"). Split `showTitle` at " · ": the part before is the Title, the rest the Subtitle. |
| `ShowCard` style **Result** | Glass, PerfectGold UIStroke 2 px. `Title` Michroma 30 ChromeWhite ("YOU BEAT DJ VOLT!"), `Subtitle` Michroma 20 ("+4,200 👏 +200 👥 🏆"), `Detail` Sarpanch Bold 18 PerfectGold ("New glow: Lime ✨", first win only). |
| `ShowCard` style **Loss** | Glass, Ultraviolet UIStroke 2 px. `Title` Michroma 28 ("So close!"), `Subtitle` Sarpanch Bold 18 ChromeShade ("Rematch in 3 songs 🎧"). Smaller frame: Size (0.46, 0.2). |
| `VsCard` | Glass, Ultraviolet UIStroke 2 px. `YouFace`: disc (UICorner 0.5), Size 0.25 of the screen height, UIStroke 5 px in your glow colour (Content.Glows of `GlowSelected`) with a soft outer glow. `RivalFace`: the 12×12 pixel portrait in a disc of the same size, UIStroke 5 px LaserCyan. `VsLabel` Michroma 36 PerfectGold. `YouLabel`, `RivalLabel` Sarpanch Bold 18 ChromeWhite ("YOU", "DJ VOLT"). Pop in, leave at 3.4 s. |
| `Ticker` | Glass strip, Ultraviolet UIStroke 1.5 px (PerfectGold for milestones, booking and first-time lines). `Icon`: square ViewportFrame 34 pt, UICorner 8, NightInk background, the piece turning at 0.15 rev/s (Ambient #8A7CB0, LightColor ChromeWhite). `Glyph`: TextLabel 20 pt for text-only lines (🎟 booking, ⚡ zone and tier-up, 🎉 milestones, ♪ next song). `TickerLabel` Sarpanch Bold 16 ChromeWhite, one line, truncates at the end. Slides up from 0.06 below its spot with Motion.Settle; leaves with Motion.Leave. |

### 4.2 `DropGui.Hud` (Hud-owned)
| Hook | Look |
|---|---|
| Cinematic fade | Every Hud child fades (GroupTransparency or Text/Background transparency) to 1 over Motion.Leave when a cutscene starts and back over Motion.Settle at `HudReturnSeconds` before the count. Nothing slides. |
| `BeatRing.CountLabel` | Michroma 34, ChromeWhite, UIStroke 2 px NightInk; "GO" PerfectGold 28. Each number pops from `Ui.PopFromScale` (Motion.Pop) on its heard beat; under Reduced Motion it fades in. Centred in the ring. |
| Ghost approach rings | The count beats' approach rings in a hollow style: ChromeShade UIStroke 2 px at transparency 0.5, no fill, closing exactly like the real approach ring; they fade in over `Ui.ApproachFadeInFraction` like the real ones. |
| `BeatRing.ZoneTrail.Trail1..3` | PerfectGold UIStrokes, thickness 3 / 2 / 1.5 px, transparency 0.15 / 0.45 / 0.7, each trailing the approach ring's scale by 0.08 / 0.16 / 0.24 beat, so they read as an afterglow. Reduced Motion: Trail1 only, still, at Scale 1.06. Brightness never pulses. |
| `CountHint` (addition, 7.2) | "Tap with the count", glass pill under the ring, Sarpanch Bold 14; while TutorialStep < 3. |

### 4.3 `HeadlineGui.ShowLayer` (ShowFx-owned; the LED wall section above your booth; canvas 10 px per stud)
| Hook | Look |
|---|---|
| `Glitch` + `Bar1..Bar6` | Glitch is NightInk over the section. Bars are horizontal slices 0.08-0.14 of the section's height at fixed rows, StagePurple and EdgePurple, each with a 1 px LaserCyan top edge; they step sideways ±0.06 of the width at most twice a second while the whole layer fades to black over `VoltGlitchSeconds`. No bar ever changes brightness on its own. |
| `Eyes.EyeL`, `Eyes.EyeR` | VOLT's shades as chunky pixel lenses: LaserCyan Frames shaped from the portrait's "C" pixels (two lenses, a dark bridge), plus one 4-point ChromeWhite glint (two thin crossed Frames) at the right lens's top-right corner. Fade in over 0.3 s. Sunglasses, never eyes. |
| `Sparks.Spark1..8` | 0.4-stud squares, alternating PerfectGold and LaserCyan, drifting 1-2 studs outward from VOLT's head over 0.6 s while fading out. Constant colour; they never flash. |
| `Count` | Michroma, TextSize 160 on the canvas (16 studs tall), LaserCyan, UIStroke 3 px NightInk. |
| `Title`, `Sub` | Title Sarpanch Bold 36 ChromeWhite ("NEXT · Groove Line"); Sub Michroma 28 ChromeShade ("120 BPM"). |

### 4.4 Screen close-ups (`PanelGui.Show`, `JumboGui.Show` in the ledpanels and jumbotrons templates and previews)
| Hook | Look |
|---|---|
| `ShowBack` | NightInk full frame (covers the equaliser or headshot). |
| `ShowView` | ViewportFrame Size (0.88, 0.62) at the top centre (y 0.08); Ambient #8A7CB0, LightColor ChromeWhite; the piece framed by the Hud icon rule, turning at 0.15 rev/s. |
| `ShowCaption` | "NEW", Sarpanch Bold, PerfectGold, TextSize 60 (PanelGui 340 px wide) / 56 (JumboGui), at y 0.78. |

### 4.5 Fx templates (`ReplicatedStorage.Assets.Fx`; built-in textures only)
| Template | Look |
|---|---|
| `TierRing` | BillboardGui sized to the piece's bounding box (about 1.2× its width), LightInfluence 0, AlwaysOnTop false. `Ring`: UICorner 0.5, UIStroke PerfectGold 6 px, no fill. Grows to `TierRingGrow` and fades over `TierRingSeconds`; under Reduced Motion fades without growing. |
| `TierGlint` | ParticleEmitter, sparkles texture (`rbxasset://textures/particles/sparkles_main.dds`), Color PerfectGold → ChromeWhite, Size 0.25 → 0, Lifetime 0.8-1.2, Speed 0.5, SpreadAngle 180, LightEmission 1, Rate per FD3.5. |
| `TrophyRise` | Three parts, ≤ 1.5 studs: `Cup` (PerfectGold, SmoothPlastic, Reflectance 0.15, a cylinder 0.9 wide and 0.8 tall), `Handles` (PerfectGold, a thin bar 1.3 × 0.15 × 0.15 behind the cup), `Base` (TrussViolet with a 0.08 ChromeWhite top trim, 0.7 × 0.3 × 0.7). `Burst`: 16 gold sparkles once on landing. |
| `VenueShutter` | One part 22 × 18 × 0.2, EdgePurple SmoothPlastic, with a SurfaceGui `Ribs` (Face Back, 20 px per stud): `Rib01..Rib18` Frames (TrussViolet, 0.25 stud tall, 1 stud apart) and `BottomGlow` (AuraMagenta Frame 0.3 stud tall on the bottom edge, LightInfluence 0). No image upload needed. |
| `PhoneLight` | Neon part 0.25 × 0.45 × 0.05: ChromeWhite on most, LaserCyan on every third (phone screens vary). No Light instance. |
| `ScanPlane` (option B only) | Part 24 × 0.15 × 8, Neon LaserCyan, Transparency 0.35, Anchored, no collide, query or touch. |
| Hologram look (option B only) | Each venue part's clone: Material ForceField, Color Ultraviolet, Transparency `Fx.HologramTransparency` (0.55), the same as HoloShop's holograms. |

### 4.6 Camera shots (Content.Shots; framing intent)
| Shot | Intent |
|---|---|
| `VenueCrane` (option A) | Your whole booth from above-front, the stage band filling the middle. See 7.3 on its height. |
| `VenueHero` | A step back from the booth camera so the new backdrop, the lights and the crowd running in are all in frame. |
| `VoltWall` | The wall section above your booth fills the frame; VOLT's head and shoulders sit between the two trusses (cx ± 12), not crossed by them. |
| `VictoryPush` | Your DJ and name plate fill the middle third, the trophy's path in frame. |
| `VenueFront` (option B, 7.1) | CameraPoint backed 14 studs along its view and raised 3, FOV 50: the backdrop face-on. |
| `WallCount` (count option B, 7.1) | Like VoltWall at FOV 40, held for two beats. |

### 4.7 Sounds (Balance.Audio.Sfx keys of FD7; character)
| Key | Character | About |
|---|---|---|
| CountTick | dry woodblock tick on each count beat | 0.15 s |
| ShutterRoll | a soft roller-door rattle, warm, not metallic-harsh | 0.8 s |
| BuildPop | a light wooden pop, pitch rising a little each part | 0.25 s |
| LightSnap | a soft click-thump, a semitone higher each light | 0.3 s |
| ShowTitle | warm synth-brass sting for title cards | 1.2 s |
| WallGlitch | a gentle digital stutter (no harsh noise, no static burst) | 0.6 s |
| VoltEyes | a small rising synth "bloop" as the shades light | 0.5 s |
| VoltChallenge | a cheeky two-note synth "uh-uh" under the finger wag (no voice) | 0.6 s |
| VsSting | a drum hit with a short whoosh | 0.5 s |
| VoltShortCircuit | comic crackle and a descending synth slide | 1.2 s |
| TrophyRise | a rising chime, landing on a bell | 1.0 s |
| NewGear | a short "ta-da" pluck | 0.6 s |
| SpotSweep | a soft air sweep | 0.8 s |
| TierUp | a rising pluck arpeggio, pitched up per tier | 0.5 s |
| ZoneOn | a whoosh up into a soft chord | 0.8 s |
| FansArrive | a crowd swell as fans run in | 1.2 s |
| HoloPrint (option B only) | a rising shimmer hum | 2.0 s |
One family of warm sounds (wood, bells, plucks, soft synth swells); no slot, reel or coin sounds; UI-like ticks under
0.6 s; all keys 0 until a Roblox-library id is verified in this place.

### 4.8 Copy (FD7 keys; final wording)
`ShowVenueSoon` "{VENUE} OPENS AFTER THIS SONG 🎟" ("THE CLUB OPENS AFTER THIS SONG 🎟") · `ShowBossWinTitle`
"YOU BEAT {rival}!" · `ShowBossLossTitle` "So close!" · `ShowBossLossSub` "Rematch in {count} songs 🎧" · `ShowYou` "YOU" ·
`ShowVs` "VS" · `ShowNewGear` "NEW GEAR · {gear}" (see 7.2 for the words) · `ShowTierUp` "TIER UP · {gear} LV {level}" ·
`ShowTierMax` "{gear} · MAX" · `ShowZone` "IN THE ZONE" · `ShowNext` "NEXT · {track}" · `ShowBpm` "{bpm} BPM" ·
`ShowSkip` "TAP TO SKIP" · Content.Venues `showTitle` as FD7 · FanMilestones titles "100 FANS!", "1,000 FANS!",
"10,000 FANS!". Every glyph is already in Content (🎟 🎧 🏆 👏 👥 🎉 ⚡ ✨); no ✦ or ✕ in game text.

## 5. Moves

### 5.1 Your DJ (FD4; R15, authored in code, published by the Game Master)
| key | What it looks like | Plays when |
|---|---|---|
| DJ_GrooveRm | the groove at half the dip, sway and nod | under Reduced Motion |
| DJ_HeadBang | hands on the decks, head and chest bang down on the beat | in the zone |
| DJ_Scratch | right hand scratches the jog in quarter-beat strokes, lean in | combo steps to x2 and x3 |
| DJ_CrowdPump | right fist pumps toward the crowd on each of 4 beats | fan milestones |
| DJ_Wave | right hand up, two big waves, back on the jog before beat −1 | between songs |
| DJ_Spin | a full turn on the spot, arms up and in, ends facing the crowd | boss victory |
| DJ_VictoryPose | both fists up in a V, chest out, holds | venue show end, boss victory end |
| DJ_Bow | right hand to the chest, a 30° bow | boss loss |
Readability: your DJ is about 60 pt tall on a phone; arms above the shoulders and whole-body turns read, wrist detail
does not. The scratch is the smallest move, which is why it lives on the combo steps (a quick flourish), not in a show.

### 5.2 Crowd and VOLT (made 2026-10-26; credits.md)
| key | Meshy action | Plays when | Note |
|---|---|---|---|
| Crowd_Run | 35 Clapping Run, trimmed to the overhead claps | count-in clap (in place), run-ins (moved in code) | |
| Crowd_HandWave | 303 Cheer with Both Hands | the pit wave, celebrations | reads from behind; 405 did not |
| Crowd_Sway | 290 Wave One Hand, trimmed to a loop | phone-light sway | a raised hand to hold the light; 415 had none |
| Rival_Challenge | 409 Finger Wag No (a wag, then a point forward) | VOLT's entrance | 72 had no point |
| Rival_Spin | 316 Headache Relief (hands on head, head shake, arms-out wobble) + a code-driven turn | boss victory, then Rival_Bow | reads as dizzy, not hurt |
| Rival_Dance | 74 Gangnam Groove | boss loss | see 7.4 |

## 6. A new player's first session (estimates: pacing table A:756-764, the Phase 0 play-through)
- **10 s:** unchanged.
- **60 s:** ~0:15 first drop; ~0:30 the Light Bar lands with its close-up; ~1:00 the first song ends and the first
  count-in hands over the new beat.
- **5 min:** ~1:30 IN THE ZONE; ~2:30 100 fans; ~3:30 VOLT's long entrance and, about 40 s later, the result.
- **Later:** ~6:00 first tier-up; ~10:00 1,000 fans; ~20:00 Welcome to the Club; 10,000 fans in the Club.
Something new about every minute for the first five minutes, each teaching a system by showing it.

## 7. Differences from and additions to the systems spec (for the Game Master to reconcile)

### 7.1 What each of Aiden's "B" answers changes
- **Call 1 B, hologram print:** ShowFx replaces `shutter` and `buildStep` with a `print` step on the same anchors:
  0.0-1.6 the old backdrop's clone in the hologram look under a descending ScanPlane, faded out; 1.6-3.6 the new backdrop
  as a hologram clone with the ScanPlane rising, each part switching to the real one as the plane passes its centre
  (BuildPop per part stays). `Assets.Fx.VenueShutter` and `ShutterRoll` are not needed; add `Assets.Fx.ScanPlane` and
  `HoloPrint`. Content.Shots adds `VenueFront` (4.6) in place of `VenueCrane`. RM: parts fade in, no plane.
- **Call 2 B, world only:** GearUnbox shows no Ticker line; ShowFx clones `Assets.Fx.UnboxTag` (BillboardGui:
  `NewLabel` "NEW GEAR", `NameLabel`, `EffectLabel`; glass, PerfectGold stroke) under the piece, placed with HoloShop's
  tag-band clamp (`Ui.TagBand*`), fading after 2 s. Screens and the sweep are unchanged.
- **Call 3 B, on the wall:** at heard beat −3 CameraRig plays `WallCount` (0.6 s), holds through −2, and releases at −1
  (0.6 s) so the booth camera is home for GO; Reduced Motion keeps A.
- **Call 4 yes:** two Content.FanMilestones rows: {100000, 2, "100,000 FANS!"}, {1000000, 2, "1,000,000 FANS!"}.

### 7.2 Look-level additions (no new data; accept or drop each)
- **Ticker pop-out for new gear:** for GearUnbox the `Icon` grows to 0.18 of the screen height and overhangs the strip
  upward with a 2 px LaserCyan stroke and one sweep band, so the close-up reads as a close-up; and the line carries the
  effect words: `ShowNewGearWords` "NEW GEAR · {gear} · {words}" ("NEW GEAR · Light Bar · +1 👏 per tap").
- **Glow line on the first win:** the result card's Detail shows "New glow: Lime ✨" (the GlowUnlocked toast is then not
  needed in that gap).
- **CountHint** "Tap with the count" under the ring while TutorialStep < 3.
- **Optional:** at VOLT's point, the sky-rig beam nearest your booth swings onto your DJ for 1 s (client-local re-aim of
  an existing SkyRig beam, governed; no new light).

### 7.3 One framing concern
`VenueCrane` at eye y 40 (FOV 55) looks steeply down: the cycle 2 Edit capture from y 38 (`art/captures/c2/03-edit-crane.jpg`)
shows the neighbours' crowd cards reading flat from that angle. Recommend eye (cx, 30, 18) looking at (cx, 8, −34), FOV
50, which keeps the rise and the whole booth in frame.

### 7.4 One clip note
Rival_Dance (74 Gangnam Groove) is recognisable as one famous meme dance. If it reads that way on VOLT in the first
play-test, the fallback 22 Funny Dancing 1 is 3 credits (127 left).

## 8. Open questions

**For Aiden (on the board, my pick first):**
1. How does the new venue build itself? **B Hologram print** | A Door and crane (as specified).
2. How does a new piece get its close-up before your booth has screens? **A Ticker close-up** (as specified) | B World only.
3. Where does the count-in happen? **A In your ring** (as specified) | B On the wall.
4. Keep fan parties going at 100,000 and 1,000,000? **Yes** | No.

**For the architect / Game Master:** the additions in 7.2, the VenueCrane height (7.3), and the Rival_Dance check (7.4).
Build mode (FD build order step 2) builds the hooks of section 4 once the calls are in.
