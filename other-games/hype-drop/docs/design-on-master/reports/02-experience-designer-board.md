=== EXPERIENCE REPORT ===
Run: drop cycle 1 (paper stage, new game)
Studio: none (board)
Report path: T-Interactive/games/drop/reports/02-experience-designer-board.md
Architecture: none yet (architect writing in parallel; designed from T-Interactive/games/drop/concept.md and the inline concept; the Game Master reconciles names)
Mode: board

SUMMARY: A direction board for DROP with two complete packages, A "Afterglow" (neon club after dark, phonk-aura glow, beat ring around the DJ, the hush before the drop, dark glass HUD) and B "Mainstage" (festival at golden hour, note lane, crowd countdown, cream sticker HUD). Every requested moment is drawn as A|B frames at 844x390 to scale with Roblox controls ghosted, plus the experience spec for the architect. No diary or captures exist (new game), so those steps were skipped; no portraits exist, so all art is inline SVG shapes (no emoji, no stock art).

BOARD:
- File: T-Interactive/games/drop/art/board/index.html (about 1.2 MB, no scripts, Google Fonts only, single dark look, checked for no horizontal scroll at 380 px)   Frames: 43   Directions: A and B
- Choices block: four questions with A/B options (look, beat cue, the second before the drop, HUD loudness)
- Directions: two cards with pitch, beat cue, pre-drop, in-game fonts (Roblox fonts Michroma/Sarpanch vs Luckiest Guy), trade-off, 7-swatch palette each
- Frame 1 HUD (A, B): HYPE bar, CROWD bar, goal chip, Cash/fans, GEAR/SHOP/VENUES/Settings, ring or lane, combo, PERFECT; hatched top bar and jump zone, ghosted thumbstick and jump
- Frame 2 stage minute one (A, B): garage, folding table, bulbs, 4 friends, minimal HUD
- Frame 2 stage an hour in (A club, B festival): truss light bars, lasers, LED wall, bass stacks, pyro, fog, 60 crowd
- Frame 3 DROP x5 timed steps (A, B each): 0.0 s meter full, 1.6 s hush/countdown, 2.0 s DROP (camera punch, pulses gently), 2.5-8 s eruption, 8-9 s payout with Laser Rig hologram
- Frame 4 first 60 s x4 (A, B each): 0 s TAP, 10 s PERFECT x4, 30 s garage drop, 60 s Light Bar hologram and GEAR reveal
- Frame 5 server crowd (A, B): building together (CROWD on the main LED wall) and BIG DROP wide shot with six booths in different venue dressings and a gold YOU tag
- Frame 6 boss track (A, B): friendly rival on the LED wall, YOU vs DJ VOLT tug bar, song bar "Midnight Rush · 172 BPM", ring ticks / clustered lane
- Frame 7 Reduced Motion drop (A, B): no punch, fixed laser fan, steady pyro glow, less confetti
- Frame 8 panels that stay (A, B): Gear list (ON STAGE / price / "At the Club") and Settings (Reduced Motion, camera kick, volumes, beat helper); store deferred to Aiden's pricing with the purchase-card rule stated
- Frame 9 venue ladder: Garage, Club, Festival, Stadium, Space Stage line sketches with crowd size and sample unlocks
- Frame 10 desktop (A, B): 1280x720 with size caps and the SPACE or CLICK hint
- Bottom: what stays the same; sound and motion kit table (18 moments); motion token table (6 house + 4 new: beat, punch, shake, sweep); renders to make later

DIRECTIONS:
- A "Afterglow": a neon club at 2 a.m., magenta and cyan light, your avatar grows an aura as the combo climbs, a ring closes around your DJ, the drop is preceded by a hush and one spotlight. Trade-off: best for lasers and glow and rides the phonk/aura trend, but the garage start is dim, dark scenes go muddy on cheap phones in sunlight, and the studio has shipped a black build before.
- B "Mainstage": a festival main stage at golden hour, coral sky, navy rig, flags, beach balls, colourful crowd, a note lane along the bottom, the crowd counts 3 2 1 into the drop. Trade-off: warm and readable anywhere and the lane previews boss patterns, but lasers are weaker in daylight, it fits the phonk trend less, and the lane covers the front row.

CHOICES FOR AIDEN:
- The look of the world: A neon club after dark (phonk-aura) | B bright festival at golden hour
- How the beat is shown: A ring around your DJ | B lane of notes along the bottom (mixes freely with the look)
- The second before the drop: A the hush (lights and music cut, one spotlight) | B the countdown (crowd chants 3 2 1) (mixes freely)
- HUD loudness: A dark glass panels with glow lines | B cream sticker panels with thick outlines (follows the look by default)

SPEC: T-Interactive/games/drop/experience-spec.md

PRINCIPLES CHECK:
- 1 World first: PASS — gear is bought by tapping its hologram where it mounts; the server meter is the main stage LED wall; panels only for the full gear list and settings.
- 2 Show, don't tell: PASS — every gear row and hologram carries its picture; the stage itself shows progress (garage vs an hour in). RISK noted: icons on the board are SVG stand-ins until the renders exist.
- 3 Every action answers back: PASS — tap, off-beat, combo step, combo lost, drop, payout, gear arrival, can't-afford, panels, boss, venue each have sound, motion and (where useful) a number in the kit table.
- 4 One clear goal: PASS — one goal chip with a five-rule priority list in the spec; the TAP hint lives inside the beat cue for eight taps, no text strip.
- 5 The fair is alive: PASS — crowd sways on the beat, reacts to combos and drops; shared floor with other booths; one crowd bed and two spot sounds. RISK: the garage with 4 friends is deliberately sparse; the bulbs and friends must move on the beat so it never looks empty.
- 6 Players' words: PASS — Cash, fans, x2, "+5 Cash per tap", "Drops pay 2x", "At the Club"; no percentages or seconds on screen (the boss uses a song bar, not a timer).
- 7 Phone first: PASS — all HUD at 844x390 clears the top 58 px band and the bottom-right 180x180 jump zone; targets 44 px or larger; text 14 px or larger; thumbstick and jump hidden in booth mode; desktop uses size caps.
- 8 Calm, kind and honest: PASS — no wheels, reels or random rewards; payout is a chord and applause, not a coin cascade; flashes capped under 3 per second, beat pulse every other beat above 150 BPM, no full-screen white or red flash; Reduced Motion frame; friendly rival; store deferred to Aiden with the purchase-card rule.
- 9 Test hooks never shape the UI: PASS — the board names no hooks in visible copy; Names and attributes come in build mode after the pick.

HANDOFF:
- none (board)

ISSUES:
- #1 [MEDIUM]: Beat sync and drop alignment are unspecified
  Location: experience-spec.md sections 3.3 and 14
  Expected: each licensed track row carries BPM, first-beat time and drop bars; a server-judged timing model with latency compensation   Actual: no architecture yet
  Impact: if the drop does not land on the music's drop, the payoff moment falls flat
  Fix: architect — define the track table fields and the server timing model in the blueprint
- #2 [MEDIUM]: Venue prestige reset is undecided
  Location: board Frame 9 note; spec section 14
  Expected: a decision on whether moving up a venue keeps gear   Actual: open
  Impact: changes whether the screen goes quiet again after a move-up, against "louder the further you go"
  Fix: architect — propose keep vs reset with the visual consequence; Aiden picks
- #3 [LOW]: Board art is SVG stand-ins
  Location: every frame
  Expected: real renders of booths, gear, rivals, crowd   Actual: shapes
  Impact: the board shows layout and mood, not final asset quality
  Fix: world-builder — make the renders listed under "Renders to make" after the pick (Meshy spend goes through the spending gate)

WAITING ON AIDEN:
- None (gate list). The direction pick itself is the design gate on the board: look A or B, beat cue ring or lane, hush or countdown, HUD style.

READY FOR REVIEW
