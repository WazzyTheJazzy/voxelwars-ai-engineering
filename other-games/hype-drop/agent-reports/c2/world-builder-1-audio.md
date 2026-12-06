=== WORLD BUILT ===
Cycle: 2 (HYPE DROP: sound and polish; world-builder run 1, audio search)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/world-builder-1-audio.md
Task: find and prove music for the 5 Content.Tracks rows and sounds for the 40 Balance.Audio.Sfx keys; search only, nothing changed in the game
Architecture: T-Interactive/games/drop/architecture.md (revision 2), Build Order step 4, Risk Areas A:1312-1314

BUILD TYPE: none (audio search only; no zone, part, light, tag, script or Config touched)
LIGHTING: skipped (not part of this run)

ZONES BUILT: none (audio search only)

TAGGED OBJECTS: none added

ASSETS INSERTED: None. Nothing was inserted, bought or placed. 122 candidate ids are listed for the Game Master (25 music, 97 sound effects), plus 3 explicit-instrumental music options; all free, all from APM Music (account APMOfficial) or Pro Sound Effects (account ProSoundEffects).

DELIVERABLE: C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\content\audio-candidates.json (61.6 KB, validated with node: all 40 Balance.Audio.Sfx keys, 5 music rows x 3 ranked + 2 reserves, ids as strings).

## 1. What I found (short)

- Music: 3 ranked picks per row plus 2 reserves, all proven in this place; every track is 115 s or longer (the row needs 38 to 67 s). 2 of the 15 ranked picks are explicitly labelled instrumental ("Instrumental" or "non vocal" in the title); the other 13 are unlabelled production-library electronic cues, screened by speech-to-text. Three explicitly labelled mixes for the weaker rows are in the JSON as `explicitInstrumentalOptions` (pop/indie, weaker beats).
- Sound effects: 2 ranked picks (plus a reserve for 19 keys) for all 40 keys. By fit of the first pick: 16 good, 21 ok, 3 weak (StadiumRoar, CrowdChant, GearTest_lasers). The licensed libraries have no real stadium roar, chant or non-weapon laser (details in section 4).
- Proof: all 122 ids returned callback Success, IsLoaded true and a real TimeLength in this place. No id failed. Nothing needs the "not authorized" path.

## 2. Music

Row needs: warmup 67.2 s (112 beats at 100), groove 64.0 s, bounce 60.0 s, neon 60.0 s, boss1 38.4 s. No asset lists a BPM (every description is empty), so listedBpm is "not listed" everywhere; est BPM is my measurement (two readings, 26 s apart), for ranking only. The scripter measures the real BPM, audioOffset and drops.

| Row | Rank | Id | Title (composer, APM tag) | Seconds | Est BPM | Instrumental evidence |
|---|---|---|---|---|---|---|
| warmup | 1 | 1843527768 | I Told You - Instrumental (Javin Flex, electro-pop) | 180.00 | 100.0 | explicit, in the title |
| warmup | 2 | 1843429155 | Black Vanilla (Tom Hillock, electro-pop) | 220.35 | 100.0 | unlabelled; speech-to-text clean |
| warmup | 3 | 1842592134 | Downtime (Jacob King, downtempo) | 156.00 | 99.6 / 100.0 | unlabelled; clean |
| warmup | res | 128534279746927, 1847776607 | All I Want - Non Vocal (pop, explicit); Electro Alternate A | 131.98; 134.46 | 98.0; 100.0 | |
| groove | 1 | 1837679311 | Realize U (non vocal) OL (Gary Scargill, electro) | 186.67 | 120.0 | explicit, in the title; 12 s intro |
| groove | 2 | 1835854229 | Rush Hour (Gerard Gueudin, electro) | 143.83 | 120.0 | unlabelled; clean |
| groove | 3 | 1848218738 | Make You Move A (Surefire, club) | 152.04 | 120.0 | unlabelled; clean; 4.8 s intro |
| groove | res | 1841619592, 1835789234 | Slap Beats b (7.7 s intro); Flying High | 151.00; 200.88 | 120.0; 120.0 | |
| bounce | 1 | 1840389526 | Move It Up (B) (Richard John Cottle, house) | 136.88 | 124.6 | unlabelled; clean |
| bounce | 2 | 1841469202 | Heaven (Jeremy Peter Godfrey, trance) | 191.63 | 123.9 | unlabelled; clean |
| bounce | 3 | 1837681353 | Catwalk Calling (Richard Brown, house) | 192.11 | 125.0 | unlabelled; one 2-word stray |
| bounce | res | 1846063227, 1836127720 | Cyclomatic (4.2 s intro); Optimistic DJ Bed | 207.05; 141.50 | 124.8; 125.0 | |
| neon | 1 | 1847478967 | Knock Down Tech A (Mark Nolan, tech-house) | 199.63 | 129.0 | unlabelled; one stray "uh" |
| neon | 2 | 1847069630 | Never Stop A (Loopmasters, club) | 243.70 | 128.0 | unlabelled; clean |
| neon | 3 | 1847478988 | Knock Down Tech C (Mark Nolan, tech-house) | 184.74 | 129.0 | unlabelled; one stray "E ai" |
| neon | res | 1840948935, 1836833080 | Supercollider (A); Elevation | 185.13; 177.06 | 128.0; 128.1 | |
| boss1 | 1 | 1842788821 | Banger Twice (Voodoo Don, techno) | 161.48 | 145.0 (window 2 read 72.2) | unlabelled; one stray "E ai" |
| boss1 | 2 | 1846012915 | New Profile 3 (John Epping, synth-pop) | 115.04 | 151.3 | unlabelled; clean |
| boss1 | 3 | 1841008224 | Extremities (a) (KPM Main Series, rave) | 139.40 | 148.9 | unlabelled; clean |
| boss1 | res | 1836653447, 1839015865 | Central Station (7.2 s intro, 141 BPM); Deep Sonic (74.9, maybe 150 double-time) | 190.01; 152.24 | 140.9; 74.9 | |

Explicit non-vocal options (weaker beat or genre), in the JSON: bounce 1842672085 "Come Back To Me - Non-vocal Mix" (164.75 s, 124.7); neon 1842661985 "Hey Yeh - Non Vocal Mix" (162.41 s, 133.0); boss1 94724297376723 "Living The Good Life - Non Vocal" (130.10 s, 155.0). All three proven the same way.

Timing hints for the scripter (first low-frequency onsets, in the JSON as firstLowOnsets): most picks have a steady kick within 0.5 s (for example Move It Up (B): 0.45, 0.94, 1.43 s; Banger Twice: a kick every 0.41 s from 0.04 s). Intros before the groove: Realize U about 12 s, Slap Beats b 7.7 s, Central Station 7.2 s, Make You Move A 4.8 s, Cyclomatic 4.2 s. Those become audioOffset; each track has far more than the needed length after the offset.

Not chosen, with reason (JSON `rejected`): Hypnotech (speech-to-text returned a full sentence, "I'm going to go to the next video", at 31 s; probably a hallucination on music, but a vocal sample cannot be ruled out), Supercat (A) (a 5-word phrase), This Year ("Me like it."), Neptune and You Shine (a) (breakdowns, tempo not steady).

## 3. Sound effects (id and length of the first two picks; the JSON also has a reserve for 19 keys)

| Key | #1 | #2 | Fit | Note |
|---|---|---|---|---|
| TapPerfect | 9114758332 (0.48 s) | 9114758658 (0.77 s) | good | crisp single clap, onset 0.02 s |
| TapGood | 9114762437 (0.75 s) | 9114426827 (0.63 s) | good | same clap family, about 7 dB softer |
| TapOff | 9120917813 (0.50 s) | 9119976006 (0.75 s) | ok | dull temple-block knock; no true muffled thud exists |
| CrowdHey | 9114360657 (1.12 s) | 9114360486 (2.52 s) | ok | group shout, speech-to-text heard "Hey!"; quiet; audition |
| ComboStep | 9126072453 (1.37 s) | 9119834248 (0.69 s) | good | bell-like synth pluck; pitch by PlaybackSpeed |
| ComboLost | 9117869522 (3.01 s) | 9116985195 (2.59 s) | good | power-down / motor wind-down, like a record slowing |
| Riser | 9043343133 (2.93 s) | 9043343896 (2.12 s) | ok | reverse-noise sweep with a hard end; no snare roll found |
| HushKick | 9043367283 (0.42 s) | 9043367586 (0.55 s) | good | clean kick, peak -2 dB |
| DropHit | 9043340902 (3.55 s) | 9043341682 (1.25 s) | good | sub boom, all low frequency |
| CrowdRoar | 9113273642 (6.25 s) | 9114360476 (8.75 s) | ok | sustained cheering bursts; audition |
| PyroWhoosh | 9114445306 (1.14 s) | 9114444937 (1.67 s) | good | torch-style fire whoosh |
| PayoutChord | 9114302180 (2.80 s) | 9114302479 (2.90 s) | ok | bright synth chime tones |
| Applause | 9113137529 (6.47 s) | 9113137785 (12.57 s) | good | small nightclub audience |
| GearCable | 9117951468 (1.49 s) | 9117951404 (2.16 s) | good | pulley lift and clank |
| GearTest_lightbars | 9117885276 (1.28 s) | 9114481489 (1.25 s) | ok | thunking turn-on with hum |
| GearTest_haze | 9113055933 (1.39 s) | 9125579343 (2.33 s) | good | pure air-release hiss |
| GearTest_speakers | 9125404582 (2.88 s) | 9113551439 (3.54 s) | ok | subtle low boom |
| GearTest_confetti | 9113263647 (0.50 s) | 9113263921 (0.70 s) | ok | balloon pop; no party popper exists |
| GearTest_lasers | 9119417450 (2.26 s) | 9125978236 (1.94 s) | weak | whirring pass-by; the laser category is all weapons |
| GearTest_ledpanels | 9116730789 (1.09 s) | 9113461178 (1.42 s) | ok | quick computer tones |
| GearTest_mirrorball | 9120751432 (3.57 s) | 9125670478 (2.12 s) | ok | chime clinks; quiet |
| GearTest_sparks | 9114446409 (2.01 s) | 9114440738 (2.56 s) | ok | ignition into a burst; no sparkler exists |
| GearTest_fireworks | 9114447104 (5.32 s) | 9114447096 (5.94 s) | good | whistling rocket; trim with a region end |
| GearTest_jumbotrons | 9116993003 (4.97 s) | 9119974486 (5.00 s) | ok | rising power-on hum / TV turn-on |
| GearTest_hologram | 9125524598 (2.17 s) | 9116393424 (2.13 s) | ok | ascending synth bubbles |
| HologramShimmer | 9120296573 (2.63 s) | 9116394876 (2.01 s) | good | twinkly shimmer |
| CantAfford | 9119669225 (0.50 s) | 9117827561 (0.42 s) | ok | hollow low "bloop", not a buzzer |
| HeadlineHit | 9043338041 (3.55 s) | 9043341822 (6.24 s) | ok | hard hit with sub; long sine boom |
| StadiumRoar | 9114360476 (8.75 s) | 9113273642 (6.25 s) | weak | no real stadium cheer exists |
| BossRewind | 9043343295 (4.13 s) | 9043344871 (4.36 s) | ok | reverse sweep; no record rewind exists |
| BossToms | 9125514525 (3.31 s) | 9125513939 (3.16 s) | good | tom hits, onset 0.02 s, peak -5 dB |
| CrowdChant | 9114360647 (4.34 s) | 9114015739 (7.00 s) | weak | not a real chant; audition or leave at 0 |
| CrowdAww | 9114010279 (5.69 s) | 9114010229 (6.58 s) | good | friendly baseball-crowd groan |
| VenueDoors | 9113283827 (1.70 s) | 9113283950 (1.25 s) | ok | barn door / gate; no double doors exist |
| PanelOpen | 9119696500 (0.63 s) | 9125715131 (0.68 s) | ok | quick swish; no vinyl slide exists |
| PanelClose | 9126018162 (0.35 s) | 9119716158 (0.47 s) | good | soft switch click |
| UiTap | 9119539451 (0.32 s) | 9119540621 (0.26 s) | good | "Button, UI" futuristic synth beep |
| CrowdBed | 9112766532 (36.01 s) | 9112766533 (36.01 s) | ok | outdoor crowd murmur, no voice detected for 36 s; very quiet |
| FogHiss | 9116496050 (5.13 s) | 9113074345 (5.25 s) | ok | air-release hiss; a single release, loop quietly |
| SpeakerHum | 9125785014 (5.11 s) | 9125784811 (4.30 s) | ok | low tonal hum with a slow pulse |

Sources: Pro Sound Effects for foley, crowds and ambience; APM Music's "Epic Score" sound-element library (account APMOfficial) for the kick, booms, hits, reverse sweeps and bass bend. Each JSON entry carries title, rightsHolder, seconds, why, fit, preload.

## 4. Where the licensed libraries have no real match

StadiumRoar and CrowdChant (no stadium cheer or chant exists; the nearest are group shouts of men in an unknown language, so audition them or leave both rows at 0), GearTest_lasers (the laser category is all guns, cannons and blasts, excluded), Riser (no snare roll), BossRewind (no record or tape rewind), VenueDoors (no double doors), GearTest_sparks (no sparkler), GearTest_confetti (no party popper), TapOff (no muffled thud), PanelOpen (no vinyl slide). The closest sound for each is in the JSON, marked ok or weak.

## 5. How the ids were proven (the Game Master needs this)

A nil-parented Sound, as the brief specified, cannot prove anything. I tested it first: PreloadAsync's callback returns Success for a made-up id (9999999999) and for a non-audio id, and `IsLoaded` stays false and `TimeLength` 0 even for the built-in rbxasset://sounds/electronicpingshort.wav. Only a log line differed. The same test with the Sound parented under `CoreGui` (Studio-local: never saved, never replicated, not part of the game) behaves correctly:

- valid ids: Success, IsLoaded true, real TimeLength (9043796484: 60.47 s);
- made-up id: Failure, "Asset type does not match requested type";
- the three known-unauthorized ids from STUDIO-2026-09-11 (17669542793, 17856404891, 128929677906038): Failure, "User is not authorized to access Asset." and "The experience doesn't have access permission to use asset id N."

The probe (Edit mode; the folder is destroyed in the same call):

```lua
local holder = Instance.new("Folder"); holder.Archivable = false; holder.Parent = game:GetService("CoreGui")
local s = Instance.new("Sound"); s.Volume = 0; s.SoundId = "rbxassetid://" .. id; s.Parent = holder
local cb = {}
task.spawn(function() game:GetService("ContentProvider"):PreloadAsync({ s }, function(_, st) table.insert(cb, st) end) end)
local t = os.clock(); while not s.IsLoaded and os.clock() - t < 10 do task.wait(0.2) end
print(cb[1], s.IsLoaded, s.TimeLength) -- Success true >0 = usable; Failure plus "not authorized" in the log = not
holder:Destroy()
```

## 6. Deviations from the brief, each with the reason

1. The probe Sound sat under CoreGui, not in a nil-parented folder (section 5). Nothing was ever parented into the game; the probe folder was Archivable false and destroyed inside the same call; I checked for leftovers after the calls and at the end (0 in CoreGui, 0 in the game tree).
2. I also used `AssetService:SearchAudioAsync` (read-only, AssetRead; inserts and buys nothing) besides `search_asset`, because `search_asset` cannot filter by genre tag, artist or duration and its audio results are mostly undescribed uploads. Every id still came from APM Music or Pro Sound Effects; I checked creator and asset type with `MarketplaceService:GetProductInfo` (all APMOfficial or ProSoundEffects, type 3, free).
3. Extra read-only measurements in CoreGui: an `AudioPlayer` wired only to `AudioAnalyzer`s (no output device, so nothing was audible) for BPM hints and kick timing, and `AudioSpeechToText` as a vocal screen. The speech screen found real lyrics in known vocal tracks (full sentences) and only 1 to 4 stray words in instrumentals; it is NOT reliable on shouting crowds (the same clip transcribed differently each run), so crowd-voice clips are marked "audition by ear".
4. I used `loadstring` and a few StringValue caches under CoreGui to avoid resending code; they are not game scripts, never saved, and all 47 were removed before I finished.
5. Extra fields in the JSON (reserves, fit, estimates, rejected, explicit options) beyond what the brief listed.

## 7. Scale of the search

About 1,650 production-library tracks (almost all APM Music: house, tech-house, disco-house, electro, techno, club, breakbeat, trance, edm, synth-pop, funk, downtempo, electro-pop, trip-hop, new-wave, big-beat and more) were measured, all readable except 5 that showed transient network errors while 100+ loaded at once (HTTP 502, NetFail; none chosen). About 3,500 category entries from Pro Sound Effects (34 categories, with overlap) and all 228 "Epic Score" effects were cached and filtered by purpose, duration and a kid-safety word list (screams, guns, blood, horror, explosions, alcohol, gambling, scary or ominous). Nobody has listened to any of it.

VERIFICATION:
- Unanchored parts: n/a, default-named instances: 0 (no instance of mine in the game tree; checked at the end)
- Decorative or thin parts with CanCollide=true: n/a
- Untagged slabs with CanCollide=false: n/a
- Interactive objects inside solid geometry: n/a
- Sealed openings: n/a
- Tag counts match the tags table: n/a (no tags touched)
- Strict proof: 25 music ids and 97 sound-effect ids (plus the 3 explicit options): callback Success, IsLoaded true, TimeLength > 0, 0 failures; creator APMOfficial or ProSoundEffects, AssetTypeId 3, free
- JSON checked with node: 40 of 40 Balance.Audio.Sfx keys, 3 ranked + 2 reserve per music row, shortest candidate 115 s against 38 to 67 s needed
- Console: failures in my chunks were only the calibration ids and the 5 transient network errors; Studio was left in Edit mode
- Screenshot: not applicable (no visual change)

TOTAL PART COUNT: unchanged, Workspace.Map 340 parts / 900 budget (this run added no parts)
SPAWN: unchanged (not touched)

REMOVED: None

ROLLBACK:
- Nothing in Studio to undo (no instance was created in the game; local CoreGui caches already removed)
- Delete T-Interactive/games/drop/content/audio-candidates.json and this report; no other file was written

ISSUES:
#1 [HIGH]: The nil-parented Sound proof in the brief cannot prove a Sound
Location: the audio verification method (brief step 3; architecture A:139, A:1314)
Expected: Success only for an id the experience can play   Actual: a nil-parented Sound returns Success for made-up and non-audio ids and never loads
Impact: any audio id "verified" that way (here or in the Giant Pumpkin run, if it used a nil-parented Sound in Edit) may still be silent for players with no error
Fix: game-master: use the CoreGui probe in section 5 for every audio id before it goes in content/assets.json verified, and re-prove any earlier audio id that was checked with a nil-parented Sound

#2 [MEDIUM]: No real licensed match for three sound keys
Location: Balance.Audio.Sfx StadiumRoar, CrowdChant, GearTest_lasers
Expected: a stadium roar, a crowd chant, a non-weapon laser sweep   Actual: the libraries have none; the picks are the nearest sounds (group shouts, a whirring pass-by)
Impact: those rows would sound off, or wrong (a foreign-language group chant)
Fix: game-master / architect: leave the three rows at 0 (silent, which the architecture allows), or accept the weak picks after a listen; CrowdRoar can layer Applause Nightclub 1 with Bar Crowd Yelling 2

#3 [MEDIUM]: Crowd-voice clips cannot be machine-screened for words
Location: CrowdHey 9114360657 and 9114360486, CrowdRoar 9114360476, CrowdChant 9114360647 and 9114015739 (Excited Foreign Crowd, Crowd Yell)
Expected: no intelligible words (kid safety, Minimal label)   Actual: speech-to-text gives different words each run on these shouting crowds ("Hey!", "We did that! Yeah!", "Congratulations!", "NGEDA! NGEDA!"); real content unknown
Impact: a clip in an unknown language could carry a word nobody checked
Fix: game-master: Aiden or someone who can hear listens to these five before they enter assets.json; the other crowd clips (Applause Nightclub 1, Bar Crowd Yelling 2, the three Crowd Outdoor loops, Crowd Disappointment 3) returned no words

#4 [LOW]: Tempo and offset figures are estimates
Location: every music pick (estBpm, firstLowOnsets in the JSON)
Expected: measured BPM, audioOffset and drops   Actual: two-window estimates; Banger Twice read 145 and then 72.2, Deep Sonic reads 74.9 (about 150 if double-time)
Impact: a wrong octave would make taps land every other beat
Fix: luau-scripter: measure as the architecture's Build Order step 4 says (an AudioPlayer into an AudioAnalyzer, inter-onset median for the period, first onset for the offset), starting from the first pick of each row

#5 [LOW]: The Edit datamodel was unavailable twice
Location: Studio instance 418ef6e9, during a play session started by another agent
Expected: Edit mode throughout   Actual: "Edit datamodel is not available in Play mode" twice; I did not stop the session and waited for Edit to return
Impact: none; informational (parallel work with the luau-scripter)
Fix: none

WAITING ON AIDEN:
- None. (The first listen is Aiden's, at the release review, as in earlier runs; it is not a gate.)

NEXT FOR THE GAME MASTER:
- Record the chosen ids in content/assets.json verified and detail (source: APM Music or Pro Sound Effects, title, seconds), after your own strict proof if you want one.
- Hand the first pick of each music row to the luau-scripter for BPM, audioOffset and musicDrops, then fill Content.Tracks and the 40 Balance.Audio.Sfx rows (0 stays silent for rows you decide to leave).
- Decide the three weak rows (issue #2) and who listens to the five crowd-voice clips (issue #3).

READY FOR REVIEW
