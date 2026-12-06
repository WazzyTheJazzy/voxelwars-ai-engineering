# DROP: experience spec

*Experience designer, drop cycle 1 (paper stage), 2026-10-21. Input for the architect's blueprint, written in
player terms. The board is `art/board/index.html`. Two directions (A Afterglow, B Mainstage) wait on Aiden's pick.
Where they differ this spec says "A:" and "B:"; everything else holds for both. All numbers marked (sample) are
illustrations; the architect's Balance table wins. Names here are design names; the Game Master reconciles them
with the architecture.*

## 1. The player in one paragraph

You stand at your own DJ booth on a shared floor. The camera is locked on your booth from the crowd's side (2.5D:
a real 3D stage, UI on top). You tap anywhere on the beat of a licensed Roblox track. On-beat taps fill your HYPE
bar and the server's CROWD bar and earn Cash. A full HYPE bar triggers your DROP, timed to the music's own drop.
Cash buys stage gear, and every piece physically joins your stage. Fans (lifetime, never spent) open the next
venue. When the CROWD bar fills, every booth on the server drops together (the BIG DROP).

## 2. Layout rules (phone 844x390 first)

- Booth mode: while you are at your booth, movement is off and Roblox's thumbstick and jump button are hidden.
  The whole screen is the tap pad. A "Walk the floor" action (from the Venues panel) brings the controls back.
  Our HUD still never sits in the top 58 px band or the bottom-right 180x180 jump zone, so nothing moves when
  the controls return.
- Tap anywhere = one beat tap, except on a button or a gear hologram tag (those have their own hit areas).
- HUD positions at 844x390 (Scale with size caps):
  - HYPE bar, top centre, 300x28 at y 64. Labels HYPE (left) and DROP (right, lights when full).
  - CROWD bar, under it, 200x22. Text "CROWD · 6 DJs". The same meter is the main stage's LED wall in the world.
  - Goal chip, top left, 236x48: icon, "Next: Laser Rig", "1,240 / 2,000 Cash".
  - Counters, top right, 180x48, two rows: Cash, fans.
  - Settings, icon button 60x48 at the far top right (under the band).
  - GEAR, right column, 64x60 at y 120. SHOP and VENUES, left column, 64x60 at y 120 and y 186.
  - Beat cue. A: a ring centred on your DJ (target radius about 52 px, approach rings closing in). B: a lane
    380x44 at the bottom centre (x 232 to 612, y 318 to 362), notes travel right to left into a target on the left.
  - Combo. A: right of the ring, "x4" plus COMBO. B: above the lane, "x4 COMBO".
  - Judgement word (PERFECT / GOOD / off-beat fizzle) near the cue.
- Desktop: same layout with caps (HYPE bar max 420 px, buttons max 76 px, ring radius max about 74 px). Space or
  click taps; G opens Gear. A hint chip "SPACE or CLICK on the beat" shows on the first track only.
- Text 14 px or larger at 844x390; targets 44 px or larger.
- Progressive reveal: minute one shows only the HYPE bar, goal chip and beat cue. Cash appears with the first
  earning, GEAR with the first affordable gear, SHOP and VENUES after the first venue goal is visible, CROWD bar
  when a second player is on the server.

## 3. Moments and timings

### 3.1 The tap (every beat)

| Result | Window (sample) | Sound | Motion | Number |
|---|---|---|---|---|
| PERFECT | within about 70 ms of the beat | clap in time, layered on the track; crowd "hey" every 4th perfect | ring snaps gold (pop); A: aura brightens a step; word PERFECT pops | HYPE ticks up; Cash +n |
| GOOD | within about 140 ms | softer clap | ring flashes white | smaller HYPE and Cash |
| Off-beat | outside | muffled thud, highs cut | ring wobbles once, grey sparks drop | none; combo resets; never costs anything |

Track one uses wider windows (sample: 100 / 180 ms). Windows are a Balance row per difficulty, not per track.

### 3.2 Combo

Steps at x2, x4, x8, x16 (sample cap x16 until the LED Wall raises it; see gear). Each step: rising pluck, combo
number pops. From x8 the crowd cheers. A: your avatar's aura grows (three sizes). B: a beach ball launches over
the crowd. Combo lost: soft record slow-down, number sinks and fades (leave).

### 3.3 The DROP (about 9 s, lands on the music's drop)

| t | Frame | Sound | Motion / VFX |
|---|---|---|---|
| 0.0 s | Meter full | riser and snare roll, crowd "ohhh" | HYPE bar glows, DROP label lights, LED wall fills, hands rise |
| about 1.6 s (the bar before the drop) | A: the hush. B: the countdown | A: music filters to near silence, one kick. B: crowd chants 3, 2, 1 | A: stage to 40% light, one white spotlight on the DJ. B: digits 3 · 2 · 1 on the LED wall |
| 2.0 s | DROP | sub-bass hit, crowd roar, pyro whoosh | world camera `punch`, lasers fan, pyro columns, LED burst from the centre, confetti, all hands up, banner DROP! |
| 2.5 to 8 s | Eruption | the track's drop section | lights pulse on the beat (`beat`), lasers `sweep`, confetti drifts; "DROP x2": taps in the next 8 beats pay double |
| 8 to 9 s | Payout | one synth chord, applause tail (never a coin cascade) | Cash `count`s up, +n and +n fans `pop` beside the counters; goal chip turns gold if a goal is now affordable |

- PERFECT DROP: a perfect tap on the downbeat at 2.0 s adds a bonus (sample x2 on the payout). Missing it still
  drops.
- Payout is decided by the server from the build-up taps it already validated; the client never sends an amount.
- The drop must align with the track's drop: each track row needs BPM, first-beat time and the drop bar(s).
  If a track has no clean drop, the game schedules the drop on the next 8-bar boundary.

### 3.4 Gear arrives

The next affordable gear shows as a dashed hologram where it will mount, with a tag "Laser Rig · TAP TO ADD ·
2,000". Tapping the tag buys it (server-validated). Then: the hologram turns solid, the piece drops in on a cable
(settle, small bounce), clunk, and it plays its own test effect once (laser sweep, fog puff, bass thump, light
sweep). About 1.2 s. If not affordable: low gentle pluck, the tag nudges once. The Gear panel is the second way
to buy (a real list).

### 3.5 BIG DROP (server)

When the CROWD bar fills: every player's camera eases (`ease-cam`) to the wide floor shot for 8 s; the main
stage LED wall bursts; every booth fires lasers toward the main stage; banner BIG DROP with "6 DJs on beat ·
everyone x3". Everyone on the server earns x3 (sample) during the 8 s. Then the camera eases back. A player in a
menu or a boss track still gets the bonus but keeps their camera.

### 3.6 Boss track

Unlocked once per venue, replayable. Intro (2.5 s): record rewind, two deep tom hits, the rival DJ's friendly face
fills the LED wall, a tug bar (YOU vs DJ Volt) replaces the HYPE bar, a song bar shows how much track is left
("Midnight Rush · 172 BPM"). Faster tempo or patterns: off-beats, triplets, holds. A: gold ticks on the approach
ring mark extra hits. B: clustered notes and hold bars in the lane. Win: crowd chant, rival bows, confetti, a
boss-only gear piece. Lose: friendly "aww" then applause, try again. Lights pulse every other beat above 150 BPM.

### 3.7 New venue

Crowd chant swell, doors open, the camera pulls back through the old venue's doors into the new one (3 s). Your
booth on the shared floor changes dressing.

## 4. First session timeline

- 0 s: spawn at your booth in the garage, camera eases in from the door, a slow track (about 90 BPM) starts.
  Only the HYPE bar, goal chip ("Next: First drop") and the beat cue with TAP inside it. The string lights pulse
  on the beat.
- 10 s: PERFECT pops, x4 combo, two friends raise their hands, Cash appears. The TAP hint fades after 8 good taps
  and never returns.
- 30 s: first drop, garage-sized (string lights flare, confetti popper, four friends jump), +40 Cash, first fans.
- 60 s: the Light Bar hologram appears with its tag, the goal chip glows, GEAR appears with a dot. Tap, it drops
  in, test sweep. Goal moves to the Fog Machine.
- 5 min: 3 or 4 gear pieces on stage (Light Bar, Fog Machine, Bass Stacks), several drops, the goal chip on the
  Laser Rig. VENUES shows the Club and how many fans it needs. If another player is on the server, the CROWD bar
  has appeared and the first BIG DROP has likely happened.
- About 60 min: the Club with full gear (A) or the Festival (B): six light bars, lasers, LED wall, bass stacks,
  pyro, fog, 60 people. The screen is louder because of what was bought, not because the HUD grew.

## 5. Goal logic (one goal on screen)

Priority, first match wins:
1. No drop yet: "Next: First drop" / "Tap on the beat", then "Fill the HYPE bar".
2. A gear piece is affordable now: "Next: <gear>" with the chip gold and its hologram on stage.
3. The cheapest unowned gear in this venue: "Next: <gear>" / "<cash> / <price> Cash".
4. All gear for this venue owned: "Next: <venue>" / "<fans> / <needed> fans".
5. The venue's boss track not beaten (after step 3 is done): "Boss track: <rival>" / "Win the crowd".
Wording only: Cash, fans, "Drops pay 2x", "+5 Cash per tap". No percentages, no seconds, no internal names.

## 6. Gear (the visual escalation ladder; one config row and one asset each)

| Gear (sample order) | What it does (player words) | What joins the stage | Its test effect |
|---|---|---|---|
| Light Bar | +1 Cash per tap | bar on the ceiling (garage) or truss heads | light sweep |
| Fog Machine | Hype fills faster | low fog along the stage edge | fog puff, hiss |
| Bass Stacks | +5 Cash per tap | speaker stacks both sides, cones pump on the kick | bass thump |
| Laser Rig | Drops pay 2x | two laser heads, idle slow sweep, fan on drops | laser sweep |
| LED Wall | Combo goes up to x16 | LED wall behind the DJ (idle equaliser, drop burst) | equaliser wipe |
| Pyro Cannons | +25 Cash per tap | cannons at the stage edges, fire on drops | one flame burst |
| Confetti Cannon | Drops last longer | cannons on the truss | one burst |
| Boss pieces (one per venue) | unique look, small bonus | e.g. hologram ring, CO2 jets | its own |

Calm early: idle gear moves little (slow sweeps, gentle equaliser); the big effects fire on drops.

## 7. World life plan

- Your booth: your avatar with headphones, nodding on the beat (`beat`), hands on the decks, both arms up on
  drops. A: aura around the avatar grows with combo.
- Crowd: garage 4 friends, club 60, festival 2,000 (shown as a dense crowd plus impostors), stadium, space.
  Crowd sways on the beat (`float`), raises hands on combo milestones, jumps on drops. A: dark rim-lit
  silhouettes. B: colourful festival clothes, beach balls.
- Shared floor: up to 8 booths around one main stage; each booth wears its owner's venue dressing; name tags are
  Roblox display names; your booth has a gold YOU tag. The main stage LED wall shows the CROWD bar.
- Sound in the world: the track (the bed), one crowd murmur bed, spot sounds near the fog machine (hiss) and the
  bass stacks (hum). The garage is quiet apart from the music and four friends.

## 8. Sound kit (Roblox-authored library audio only; music and stage family, no air horns)

Keys for `Balance.Audio` (names to reconcile): `TapPerfect` (clap), `TapGood` (soft clap), `TapOff` (muffled
thud), `CrowdHey`, `ComboStep` (rising pluck, pitched per step), `ComboLost` (record slow-down), `Riser`
(noise sweep + snare roll), `HushKick` (A), `CrowdCount` (B, chant 3 2 1), `DropHit` (sub-bass), `CrowdRoar`,
`PyroWhoosh`, `PayoutChord`, `Applause`, `GearCable` (whir + clunk), `GearTest_<Gear>`, `HologramShimmer`,
`CantAfford` (low pluck), `BigDropHit`, `StadiumRoar`, `BossRewind`, `BossToms`, `CrowdChant`, `CrowdAww`,
`VenueDoors`, `PanelOpen` (vinyl slide), `PanelClose` (soft click), `CrowdBed` (ambient), `FogHiss` (spot),
`SpeakerHum` (spot). UI sounds under 0.6 s. Music: licensed Roblox tracks, instrumental or clean, each with BPM,
first-beat time and drop bars measured and checked by ear. Never a coin cascade, slot jingle or ticking under a
purchase.

## 9. VFX kit (pooled, `:Emit` bursts, 40 particles max per burst)

`Fx.TapSpark` (small gold sparks at the cue, perfect), `Fx.FizzleSpark` (grey, off-beat), `Fx.AuraWisp` (A,
around the DJ, three strengths), `Fx.Confetti` (drop, scaled by venue), `Fx.PyroBurst` (flame column + sparks),
`Fx.PyroGlow` (Reduced Motion version: steady glow), `Fx.FogPuff`, `Fx.LaserBeams` (Beam objects, not particles),
`Fx.LightCones` (Beams/SpotLights on the truss), `Fx.HologramShimmer`, `Fx.GearLand` (dust ring when gear lands),
`Fx.BeachBall` (B, physics-free tween arc), `Fx.BigDropBurst` (main stage). LED wall: a SurfaceGui grid or
texture swaps, updated on beat events only, not per frame.
Performance: 6 to 8 players each with full gear must stay smooth on a phone, so far booths drop to low detail
(lasers and pyro off, LED wall static) and only your own booth runs full effects outside the BIG DROP.

## 10. Motion tokens

House tokens: `pop` 0.18 s Back Out, `settle` 0.35 s Quad Out, `leave` 0.2 s Quad In, `count` 0.6 to 1.2 s Quad
Out, `float` 2 to 3 s Sine InOut (under 6% scale), `ease-cam` 0.6 s Sine InOut.
New for DROP:
- `beat`: on each beat, 0.12 s Quad Out, under 4% scale (lights, speakers, ring, DJ nod). Above 150 BPM, every
  other beat.
- `punch`: world camera field of view in 0.1 s, back 0.25 s, on the drop downbeat only. Never the HUD.
- `shake`: world camera, 0.25 s, tiny, on pyro. Never the HUD.
- `sweep`: lasers, one pass per beat, never more than 2.5 per second.

Photosensitivity: nothing changes brightness more than 3 times a second; no full-screen white or saturated red
flash; strobes do not exist in this game.

## 11. Reduced Motion

On by default when the device reports reduced motion; a toggle in Settings. It turns off `punch`, `shake`,
`float` and scale on `beat` (brightness only), holds lasers in a fixed fan at lower brightness, swaps pyro for
steady glow columns, cuts confetti to a third, cross-fades the LED wall instead of bursting, and turns the BIG DROP
camera move into a short fade. Audio, beat cue, windows and payouts are unchanged.

## 12. Settings card

Reduced Motion (toggle), Camera kick on drops (toggle), Music (slider), Sound effects (slider), Beat helper
(toggle: ring or lane hints and the TAP hint). No text input anywhere.

## 13. Kid safety and honesty notes for the architect

- No wheels, reels, crates, random rewards or slot sounds; payouts are deterministic and shown as numbers.
- Store cards (when Aiden prices them) show the Robux price and exactly what they give; close as visible as buy;
  no timers next to Robux; nothing random for Robux.
- Names on booths are Roblox display names; no text box; no player-written signs.
- The client sends a tap intent (and its local beat time for latency compensation at most); the server judges
  timing against its own clock and the track's beat grid, caps taps per second, and decides every payout.

## 14. Open questions for Aiden (on the board)

1. Look: A Afterglow (neon club after dark) or B Mainstage (festival at golden hour)?
2. Beat cue: ring around the DJ or lane at the bottom? (mixes freely with 1)
3. Before the drop: the hush or the crowd countdown? (mixes freely)
4. HUD style follows the look (glass or stickers) unless Aiden wants to mix.

Open questions for the architect:
- Does moving up a venue reset gear (classic prestige) or keep it? This changes how the stage looks after a
  move-up; the board assumes gear carries a venue's look forward.
- Beat sync: Sound.TimePosition on the client vs a server beat clock; latency compensation; how the server
  validates without trusting a client timestamp.
- How many tracks per venue, and is there a licensed Roblox library track with a clean drop for each tempo band?
- Crowd at festival and stadium scale: impostor cards or a crowd mesh, within the part budget.

## 15. Renders to make after the pick (world-builder or Meshy)

The DJ booth in five venue dressings; each gear piece as a model plus a square icon render; one friendly rival DJ
per venue (model plus LED-wall portrait); the main stage with its LED wall; a crowd member rig in a few outfits
(A: rim-lit silhouettes; B: festival clothes) that bobs and raises hands cheaply.
