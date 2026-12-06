=== WORLD BUILT ===
Cycle: 2 (HYPE DROP: sound and polish; world-builder run 3, Showtime audio search)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/world-builder-3-audio-showtime.md
Task: find and prove 2 ranked picks (plus a reserve) for each of the 16 new Showtime Balance.Audio.Sfx keys (CountTick to FansArrive); search only, nothing changed in the game
Architecture: T-Interactive/games/drop/reports/c2/roblox-architect-showtime.md (FD3 moment tables; the Audio.Sfx row at line 319)

BUILD TYPE: none (audio search only; no zone, part, light, tag, script or Config touched)
LIGHTING: skipped (not part of this run)

ZONES BUILT: none (audio search only)

TAGGED OBJECTS: none added

ASSETS INSERTED: None. Nothing was inserted, bought or placed. 48 candidate ids are listed for the Game Master (16 keys x 2 ranked + 1 reserve); all free; 46 from Pro Sound Effects (account ProSoundEffects) and 2 from APM Music (account APMOfficial).

DELIVERABLE: C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\content\audio-candidates.json now has a new top-level key `showtimeSfx` (the last key): 16 keys, 48 entries, the same entry shape as `sfx` (rank, reserve, id, title, rightsHolder, seconds, fit, why, preload, isLoaded). The ten earlier top-level keys are unchanged (checked with node: the old file text is a byte-for-byte prefix of the new one, and every old key compares equal).

## 1. What I found (short)

- All 16 keys have 2 ranked picks plus a reserve. By fit of the first pick: 12 good, 4 ok (ShutterRoll, VoltChallenge, VoltShortCircuit, FansArrive). Over all 48 entries: 20 good, 28 ok, 0 weak.
- Proof: all 48 ids returned callback Success, IsLoaded true and a real TimeLength in this place (final pass this session). No id failed.
- Three keys only have an approximate match (section 4): VoltChallenge (no two-note falling synth "nuh-uh"), VoltShortCircuit (no single clip with fizz plus power-down or boing) and FansArrive (no short cheer; a crowd surge and applause stand in).
- None of the 48 comes from the Epic Score "Horror Tools" albums. That album text turned up while screening, and it also covers 13 ids from run 1 (section 6): please read that section.
- Several picks start late, are quiet, or are long files. The config row holds only an id, so section 3 lists what the scripter should know.

## 2. The picks

Seconds are the measured TimeLength. Titles are the Creator Store names; where the store cuts a name at 50 characters I give the full name from the description. The JSON `why` field has the onset, the shape and the speech-to-text result for every row.

| Key | Rank | Id | Title | Seconds | Fit |
|---|---|---|---|---|---|
| CountTick | 1 | 9118148469 | Relay Clicks 41 (SFX) | 0.56 | good |
| CountTick | 2 | 9120421909 | Video Game Effects 5 (SFX) | 0.20 | good |
| CountTick | 3 (reserve) | 9113957586 | Crab Claw Repetitive Clicks 8 (SFX) | 0.31 | ok |
| ShutterRoll | 1 | 9113763590 | Chain Rattle Glassy Metal Rattle 3 (SFX) | 0.87 | ok |
| ShutterRoll | 2 | 9120404750 | Venetian Blinds 12 (SFX) | 0.76 | ok |
| ShutterRoll | 3 (reserve) | 9113763528 | Chain Rattle Glassy Metal Rattle 1 (SFX) | 1.38 | ok |
| BuildPop | 1 | 9117835189 | Pop Airy 24 (SFX) | 0.33 | good |
| BuildPop | 2 | 9120704978 | Whooshes Fast Wipes Quick Airy Slices 3 (SFX) | 0.41 | ok |
| BuildPop | 3 (reserve) | 9117833615 | Pop Airy 7 (SFX) | 0.45 | good |
| LightSnap | 1 | 9117886252 | Power Up Sweeteners 12 (SFX) | 1.10 | good |
| LightSnap | 2 | 9119381686 | Solenoid Clunks 9 (SFX) | 1.13 | ok |
| LightSnap | 3 (reserve) | 9125700693 | Movie Light Switch Heavy In Line Switch On Cord 8 (SFX) | 1.33 | ok |
| ShowTitle | 1 | 9126073318 | Synth Sparkle Tone High Pitch Bell Tone Ding 1 (SFX) | 1.60 | good |
| ShowTitle | 2 | 9126071469 | Synth Sparkle Tone High Pitch Bell Tone Burst 5 (SFX) | 1.12 | ok |
| ShowTitle | 3 (reserve) | 9043512149 | Playful Times (sting a) | 5.09 | ok |
| WallGlitch | 1 | 9120427584 | Video Static Distortion Short Bursts Rizzy 7 (SFX) | 1.44 | good |
| WallGlitch | 2 | 9120426323 | Video Static Distortion Short Bursts Rizzy 3 (SFX) | 0.60 | good |
| WallGlitch | 3 (reserve) | 9119584202 | Static Many Various Length Bursts 25 (SFX) | 1.02 | ok |
| VoltEyes | 1 | 9125524339 | Electro Bubbles Synthy Spins Ascending Tones 19 (SFX) | 0.78 | good |
| VoltEyes | 2 | 9126089491 | Synth Zip Short High Pitch Ascending Bursts 6 (SFX) | 0.80 | ok |
| VoltEyes | 3 (reserve) | 9118383590 | Robot Servo 10 (SFX) | 0.84 | ok |
| VoltChallenge | 1 | 9118272119 | Robot Kalimba Technical Beep And Borps 11 (SFX) | 1.38 | ok |
| VoltChallenge | 2 | 1841186618 | Funny Ending (a) | 2.44 | ok |
| VoltChallenge | 3 (reserve) | 9113864832 | Comic Tube Doink 11 (SFX) | 1.31 | ok |
| VsSting | 1 | 9116384485 | Magic Burst 1 (SFX) | 3.18 | good |
| VsSting | 2 | 9114036371 | Deep Impacts 4 (SFX) | 0.95 | good |
| VsSting | 3 (reserve) | 9125362418 | Anvil Hits Ringing Metal Clinks Some Muted 31 (SFX) | 1.06 | ok |
| VoltShortCircuit | 1 | 9125411341 | Bubbly Synth String Percussive Chirping Beeps 4 (SFX) | 1.62 | ok |
| VoltShortCircuit | 2 | 9114277402 | Electric Zaps 6 (SFX) | 2.08 | ok |
| VoltShortCircuit | 3 (reserve) | 9113854528 | Comic Boinks 6 (SFX) | 0.90 | ok |
| TrophyRise | 1 | 9125524869 | Electro Bubbles Synthy Spins Ascending Tones 29 (SFX) | 1.72 | good |
| TrophyRise | 2 | 9120296580 | Twee Light Shimmering 6 (SFX) | 2.63 | ok |
| TrophyRise | 3 (reserve) | 9125524598 | Electro Bubbles Synthy Spins Ascending Tones 24 (SFX) | 2.17 | ok |
| NewGear | 1 | 9116394876 | Magic Glows Soft Clusters Of Chiming Hits 2 (SFX) | 2.01 | good |
| NewGear | 2 | 9125446692 | Computer Melody Melodic Blitz Electronic Game 1 (SFX) | 0.87 | good |
| NewGear | 3 (reserve) | 9125592892 | Graphic Tings Sharp Metallic Hits Tonal Ring 6 (SFX) | 1.04 | ok |
| SpotSweep | 1 | 9119421849 | Space Ship Pass By Soft Airy Hum Hovering 14 (SFX) | 1.27 | good |
| SpotSweep | 2 | 9120703104 | Whoosh Bys Medium Fast Passing Swooshes 1 (SFX) | 1.26 | ok |
| SpotSweep | 3 (reserve) | 9119421330 | Space Ship Pass By Soft Airy Hum Hovering 8 (SFX) | 1.50 | good |
| TierUp | 1 | 9125446879 | Computer Melody Melodic Blitz Electronic Game 5 (SFX) | 1.26 | good |
| TierUp | 2 | 9125446705 | Computer Melody Melodic Blitz Electronic Game 2 (SFX) | 0.71 | good |
| TierUp | 3 (reserve) | 9125529350 | Electro Bubbles Synthy Spins Ascending Tones 21 (SFX) | 1.39 | ok |
| ZoneOn | 1 | 9125805580 | Rising Whoosh Hissing Build Up Ascending Swoosh 3 (SFX) | 1.58 | good |
| ZoneOn | 2 | 9126061896 | Synth Fx Reversed Buzzy Tones Building Bursts 18 (SFX) | 2.14 | ok |
| ZoneOn | 3 (reserve) | 9125806397 | Rising Whoosh Hissing Build Up Ascending Swoosh 5 (SFX) | 1.94 | good |
| FansArrive | 1 | 9120974708 | Wrestling Crowd 8 (SFX) | 3.83 | ok |
| FansArrive | 2 | 9113137529 | Applause Nightclub 1 (SFX) | 6.47 | ok |
| FansArrive | 3 (reserve) | 9120974507 | Wrestling Crowd 5 (SFX) | 4.02 | ok |

Four ids are also in run 1: 9117886252 (LightSnap 1; GearTest_jumbotrons reserve), 9125524598 (TrophyRise 3; GearTest_hologram 1), 9116394876 (NewGear 1; HologramShimmer 2) and 9113137529 (FansArrive 2; Applause 1). The other 44 are new.

## 3. What the scripter should know (the config row holds only an id)

- Lead-ins: SpotSweep 1 starts 0.47 s in (seek to about 0.4 s), SpotSweep 3 at 0.49 s, ZoneOn 2 at 0.60 s (seek to about 0.5 s), WallGlitch 1 at 0.19 s, LightSnap 3 at 0.19 s, ShowTitle 2 at 0.21 s, VoltChallenge 3 at 0.28 s, TierUp 3 at 0.36 s. Everything in CountTick, BuildPop, TierUp 1-2, NewGear 2-3, VoltEyes 1 and VsSting 3 starts within 0.05 s.
- CountTick: ranks 1 and 2 have no measurable lead-in (the first audible sample is inside my 0.02 s measurement floor), so they sit on the beat; the reserve is the same.
- Quiet files (peak around -28 to -33 dB): CountTick 2, TrophyRise 1, NewGear 1, SpotSweep 1 and 3, WallGlitch 1-3. Raise Volume rather than choosing a harsher sound.
- Repeating cues: BuildPop and LightSnap play every 0.4 s. BuildPop 1 and 3 are two takes of one pop; alternate them. LightSnap 1 has a 0.5 s hum tail; stop each Sound at 0.4 s or let the tails stack into one hum.
- Long files: VsSting 1 (3.2 s, audible about 1.6 s), ShowTitle 3 (5.1 s) and FansArrive (3.8 to 6.5 s) need a fade-out or Stop at the moment length in Content.Moments.
- TrophyRise 3 peaks at its very end (1.8 s); start it about 0.8 s before the trophy lands, or seek to 0.8 s.

## 4. Where the match is approximate

- VoltChallenge ("playful synth nuh-uh, no voice"): no two-note falling synth sting turned up. Rank 1 is four falling robot kalimba plucks (a robot "uh-uh-uhh"); rank 2 is a KPM comedy end link (musical, not synth); the reserve is a falling cartoon doink. The tone-cluster synth glides I tried rise (they read as "uh-huh") and the speech recognizer keeps hearing "What?" in them, so they are out.
- VoltShortCircuit ("comic fizz and crackle with a cartoon power-down or boing"): no single clip has both. Rank 1 is the power-down (eight falling chirps over 1.3 s, matches the dizzy spin), rank 2 is the fizz (two electric zaps, bright), the reserve is a single cartoon boing. If two cues can run, play rank 2 then rank 1. The best comic-fizz clip (Squiggle Beam Pass Bys) is out because its library text ends with "Comic Gun".
- FansArrive ("short crowd cheer swell, no intelligible words"): no short cheer turned up that I could screen. Rank 1 is a distant arena crowd surge (this take has no boos; speech-to-text found no words in 5 of 5 runs), rank 2 is small-audience applause (no voices at all), rank 3 is a second crowd surge. The two crowd takes carry "Wrestling" in the title (issue #4).
- ShutterRoll: no roller-shutter recording turned up; the nearest are a chain rattle that fills the 0.8 s and builds to a clank (rank 1) and blind slats with a bottom hit (rank 2).

## 5. Screening and what I left out

- Speech-to-text: every final id was run through AudioSpeechToText 3 to 5 times. 44 of 48 never returned a word. Four returned one stray word in some runs: ShutterRoll 1 "you" (1 of 4), ShowTitle 1 "You" (1 of 4), WallGlitch 3 "You" (1 of 4), VoltChallenge 3 "Foo" (2 of 4). That is the recognizer inventing a word on a noise-like or tonal sound (it did the same on the beeps in run 1); no pick is a human voice by its library text.
- Library text: the full GetProductInfo description of every final id was checked against a word list (horror, scary, gun, blast, shock, scream, voice, vocal, laugh, wrestling, boo, fight, dark, aggressive and about 100 more). All 48 are clean except the single word "wrestling" in the two FansArrive crowd titles.
- Left out on purpose, with the reason: Squiggle Beam Pass Bys (9119554054, 9119554641; text ends "Comic Gun"); the Oowhup beeps (9117159648, 9117159657, 9117161426; one run heard "What?", "I" and "What?" on the three takes, and the library calls them "Oowhup", a vocal-like sound); the Tone Clusters rising glides (9120136992, 9120131858, 9120136923, 9120133003; "What?", "You" or "Bye." in at least 2 runs each) and the Synth Zip take 9126089635 ("What" in 3 of 3); Fast Pass By Airy Whooshes Windy 4 (9114373678; "You" in 5 of 6, breathy); the Epic Score stick hits, Big Impact Hit 11 and Dry Boom 01 (Horror Tools albums); the Slot Machine blips (gambling iconography); Excited Foreign Crowd, Crowd Yell and Bar Crowd Yelling (cannot be screened); the Wrestling Crowd takes with "Boos"; Robot Vocal, Magic Poofs "wheezy exhale", mouth pops and Seahorse Whine (a person imitating); Static Rough ("Rough, Harsh, Grinding") for WallGlitch; Switch Blurt (could read as a raspberry).
- Nobody has listened to any of it.

## 6. Correction to run 1: 13 ids sit in Epic Score "Horror Tools" albums

While reading the full library text for this run I found that the Epic Score sound elements are filed in albums named "Horror Tools: Risers, Drones, Noises and Clocks" ("More scary sounds!") and "Horror Tools: Impacts, Noises, Reverses and Vocal Elements" ("Lots of scaaaary elements"). In run 1 I screened each item's own line ("Kick Drum", "Dry Boom", "Hard Hit"), not the album line, so I did not report it. The clips themselves are kick drums, booms, reverse noises, a hit and a bass bend, and nothing in them looked scary to my screen, but the library text carries the words. I did not change any run-1 entry (you told me not to). The affected ids and swaps I have proven in this place (callback Success, IsLoaded true, real TimeLength, library text clean, speech-to-text no words):

| Run-1 key | Horror Tools ids | Proven Pro Sound Effects swap (seconds) |
|---|---|---|
| Riser | 9043343133, 9043343896, 9043343944 | 9125806038 Rising Whoosh Hissing Build Up Ascending Swoosh (2.01); 9125806782 Rising Whoosh Hissing Suck Burst Swooshing In (2.27) |
| BossRewind | 9043343295, 9043344871 | 9120735697 Whoosh Suction 8 (2.28); 9120438387 Vision Transition 2 (2.82) |
| HushKick | 9043367283, 9043367586 | 9126009638 Subwoofer Impact Deep Rumbling Pops Booming 5 (0.56) |
| DropHit | 9043340902, 9043341682 | 9125401735 Boom Impact Deep Distant Thumping Hits Booming 16 (2.93); 9114036371 Deep Impacts 4 (0.95) |
| HeadlineHit | 9043338041, 9043341822, 9043342272 | 9116384485 Magic Burst 1 (3.18); 9116384762 Magic Burst 4 (2.69) |
| ComboLost (reserve only) | 9043357118 | none needed; ranks 1 and 2 are Pro Sound Effects, drop the reserve |

Two more run-1 notes from the same text scan: GearTest_jumbotrons rank 2 (9119974486, "Television Turn On And Off 7") says "Some Voices" in its library text and I did not speech-screen it in run 1 (use rank 1 or the reserve, or listen first); and the weak crowd rows (CrowdRoar, StadiumRoar, CrowdChant, CrowdHey) could use the Wrestling Crowd "Mezzanine Level, Crowd Surges" takes, which screen clean: 9120974708 (3.83 s), 9120974402 (4.10 s), 9120974378 (4.30 s), 9120974507 (4.02 s), 9120974700 (4.62 s), 9120974515 (5.31 s), 9120974365 (6.90 s), 9120974559 (7.10 s). All but 9120974708 and 9120974507 (5 runs each) had one speech-to-text run, with no words.

## 7. How the ids were proven, and what I added to the method

- Proof: the CoreGui probe you accepted. A Sound parented under CoreGui (Archivable false, destroyed in the same call), `ContentProvider:PreloadAsync` inside `task.spawn`, then IsLoaded and TimeLength. All 48 final ids: Success, true, TimeLength > 0.
- New in this run (all read-only, in CoreGui, silent because the AudioPlayer had no output device): for every candidate an `AudioPlayer` wired to an `AudioAnalyzer` gave the onset (first moment above 10 percent of the peak), the peak time, note and burst times, brightness over time and a level envelope. That is where the lead-ins, tails and "shape" statements in the JSON come from. The measurement floor is about 0.02 s.
- Repeated speech-to-text (3 to 5 runs) instead of one, because the recognizer changes its mind between runs on tonal sounds.
- Creator, asset type and price came from `MarketplaceService:GetProductInfo`: creator APMOfficial (2) or ProSoundEffects (46), AssetTypeId 3, PriceInRobux nil, for all 48.

## 8. Deviations from the brief, each with the reason

1. Extra search call: besides `search_asset` I used `AssetService:SearchAudioAsync` (read-only; inserts and buys nothing), because it can filter by artist, tag and duration. Every id still comes from APM Music or Pro Sound Effects.
2. I used `loadstring` and 36 StringValue caches under CoreGui to avoid resending code. They are not game scripts and were never saved or replicated; all 36 are removed (0 left in CoreGui or in the game tree).
3. A third reserve for every key (you asked "where you can"), and `why` text with measured numbers, in the JSON.
4. Section 6 goes beyond the request: it corrects run 1 and proposes swaps. Nothing was changed.

## 9. Scale of the search

About 300 candidate ids were profiled (onset, envelope, brightness) and about 100 of them speech-screened, out of roughly 4,000 library entries read: the Pro Sound Effects categories cached in run 1, the Stings category (420 entries, new this run) and about 100 keyword queries. The Epic Score library was searched again and mostly set aside (section 5).

VERIFICATION:
- Unanchored parts: n/a, default-named instances: 0 (no instance of mine in the game tree; checked at the end)
- Decorative or thin parts with CanCollide=true: n/a
- Untagged slabs with CanCollide=false: n/a
- Interactive objects inside solid geometry: n/a
- Sealed openings: n/a
- Tag counts match the tags table: n/a (no tags touched)
- Strict proof: 48 of 48 sound-effect ids, callback Success, IsLoaded true, TimeLength > 0, 0 failures; creator APMOfficial or ProSoundEffects, AssetTypeId 3, price nil
- JSON checked with node: 16 of 16 Showtime keys, 3 entries each (2 ranked + 1 reserve), ids unique and strings, fit values 20 good / 28 ok / 0 weak; the ten earlier top-level keys unchanged (byte-prefix and per-key equality); the file went from 61,646 to 85,189 characters. The table in section 2 was compared with the JSON by script: 48 of 48 rows equal in id, title, seconds, fit and reserve flag; every entry has the same field set as `sfx`; the 13 Horror Tools ids in section 6 are exactly the 13 Epic Score ids of run 1, and no Showtime pick uses one
- Cleanup: 36 CoreGui StringValues removed; 0 left in CoreGui, 0 anywhere in the game tree, 0 AudioPlayer/AudioAnalyzer/AudioSpeechToText in the game tree, 0 Sounds in Workspace
- Console: no errors in the final chunks; no play session was started; Studio was left in Edit mode (get_studio_state: Edit only)
- Screenshot: not applicable (no visual change)

TOTAL PART COUNT: unchanged, Workspace.Map 340 parts / 900 budget (this run added no parts). The whole Workspace shows 358 BaseParts now against 341 at run 1; I added none, so that growth is the other agents' work.
SPAWN: unchanged (not touched)

REMOVED: None

ROLLBACK:
- Nothing in Studio to undo (no instance was created in the game; the local CoreGui caches are already removed)
- Delete the `showtimeSfx` key (the last top-level key) from T-Interactive/games/drop/content/audio-candidates.json and delete this report; no other file was written

ISSUES:
#1 [MEDIUM]: 13 run-1 ids are filed in Epic Score "Horror Tools" albums
Location: content/audio-candidates.json sfx: ComboLost rank 3 (9043357118); Riser 1-3 (9043343133, 9043343896, 9043343944); HushKick 1-2 (9043367283, 9043367586); DropHit 1-2 (9043340902, 9043341682); HeadlineHit 1-3 (9043338041, 9043341822, 9043342272); BossRewind 1-2 (9043343295, 9043344871)
Expected: library text that is also free of the kid-safety words   Actual: the album text says "Horror Tools", "More scary sounds!" and "Lots of scaaaary elements" (one album adds "Vocal Elements"); the clips are kick drums, booms, reverse noises, a hit and a bass bend and looked plain in my screen
Impact: anyone reading the asset text (a reviewer, or a moderation pass) sees horror and scary; I have not listened to them
Fix: game-master: swap to the proven Pro Sound Effects ids in section 6, or ask me to write the swaps into the JSON

#2 [MEDIUM]: Three Showtime keys only have an approximate match
Location: Balance.Audio.Sfx VoltChallenge, VoltShortCircuit, FansArrive
Expected: a falling two-note synth "nuh-uh"; one clip with fizz plus power-down or boing; a short cheer swell   Actual: four falling robot plucks; separate zap and power-down clips; a distant crowd surge or applause
Impact: those three rows will sound close but not exact
Fix: game-master / architect: accept after a listen, play two cues for VoltShortCircuit (rank 2 then rank 1), or leave a row at 0 (silent, which the architecture allows)

#3 [LOW]: Several picks start late, are quiet, or run long
Location: see section 3 (SpotSweep 1 and 3, ZoneOn 2, WallGlitch 1, LightSnap 3, ShowTitle 2, VoltChallenge 3, TierUp 3; the quiet and long files listed there)
Expected: a sound that starts on the cue   Actual: lead-ins of 0.2 to 0.6 s on those files; the config row has no start offset
Impact: a whoosh or swell can land a quarter second late, or be too quiet at Volume 1
Fix: luau-scripter: set Sound.TimePosition and Volume where the Showtime code plays these keys, or choose another rank

#4 [LOW]: "Wrestling" in the title of two FansArrive picks
Location: FansArrive ranks 1 and 3 (9120974708 "Wrestling Crowd 8", 9120974507 "Wrestling Crowd 5")
Expected: titles free of the word list   Actual: the title says wrestling; the audio is distant crowd noise, no boos, no words (speech-to-text clean in 5 of 5 runs)
Impact: only the asset title and library text, nothing a player sees or hears
Fix: game-master: use rank 2 (Applause Nightclub 1) if the title matters

#5 [LOW]: A run-1 pick says "Some Voices"
Location: GearTest_jumbotrons rank 2, 9119974486 "Television Turn On And Off 7"
Expected: no voices   Actual: the library text says "Some Voices" (a TV switching on); not speech-screened in run 1
Impact: a possible faint voice in a gear test sound
Fix: game-master: use rank 1 or the reserve, or listen first

#6 [LOW]: Speech-to-text invents single words on noise-like sounds
Location: ShutterRoll 1 ("you"), ShowTitle 1 and WallGlitch 3 ("You"), VoltChallenge 3 ("Foo")
Expected: no words   Actual: one stray word in 1 to 2 of 4 runs; none in the other runs; no human voice in any of them by library text
Impact: none expected; informational
Fix: none; the first listen is Aiden's at the release review

WAITING ON AIDEN:
- None. (The first listen is Aiden's at the release review, as in earlier runs; it is not a gate.)

NEXT FOR THE GAME MASTER:
- Record the chosen ids in content/assets.json verified and detail (source, title, seconds), after your own strict proof if you want one.
- Fill the 16 Showtime Audio.Sfx rows from rank 1 (rank 2 if you dislike the first listen); hand section 3 to the luau-scripter.
- Decide issue #1 (swap the 13 Horror Tools ids, or have me write the swaps into the JSON) and issue #2 (accept, layer or leave at 0).

READY FOR REVIEW
