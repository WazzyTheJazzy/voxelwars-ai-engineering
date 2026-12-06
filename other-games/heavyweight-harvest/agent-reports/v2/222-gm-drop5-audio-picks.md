# 222 - Drop 5's nine audio keys: the Game Master's picks (2026-10-23)

Step 0 of the Friday work (architecture-v2-drop5.md decision 7 and A13): each new key is a take from
Roblox's licensed partner libraries, preloaded with Success and listed verified in `content/assets.json`.
A key without a good take is left out and plays silent, never id 0.

## Result

| Key | Pick | Verdict |
|---|---|---|
| PunchClack | 9118826892 Scissors Snap 1 (SFX), 1.1 s | slice to the first snap, about 0.3 s |
| PennantFlap | 9113818130 Cloth Flap 3 (SFX), 1.0 s, then 9116223604 Large Metal Triangle Single Ringing Hits 1 (SFX), 1.7 s | a pair: no single take holds one flick and one small bell |
| GameStart | 9119976843 Temple Blocks Impact Single Soft Strikes 11 (SFX), 0.9 s | one hit |
| DucklingPeep | none | left out: no chick, duckling or baby-bird take in either library |
| CountryMoo | none | left out: only "Bull Bellows" (anxious), as Drop 3 found (report 78) |
| PaddleSplash | 9117137917 Oars Fast Rowing In Water Away At Tail 2 (SFX), 1.0 s | slice one dip, about 0.4 s |
| PedalCreak | 9125655166 Mechanical Squeak Ear Protectors Being Folded 1 (SFX), 20.4 s | loop region by ear |
| WheelSpin | 9113312788 Baseball Lots Of Variations 1 (SFX), 2.0 s | body slide on dirt; slice about 0.5 s |
| KiteFlutter | 9114461415 Flag Flapping 1 (SFX), 7.2 s | loop region by ear; check the seam |

- **Source:** Creator Store search (`search_asset`, Audio) by a research agent, metadata only. Every row is ProSoundEffects ("Courtesy of Pro Sound Effects."); APMOfficial returned only music cues for these words.
- **Verified:** all 22 candidates below returned `AssetFetchStatus.Success` from `ContentProvider:PreloadAsync` on unparented Sounds in Edit, 2026-10-23 about 16:50 UTC (Studio = live v723). Nothing was inserted or parented.
- **Listed:** the 22 ids are in `content/assets.json` (20 new; 9120917438 and one other were already there from Drop 1's candidates).
- **Nobody has listened.** The tool returns text, not audio. Aiden's release review is the first ear; the slices and loop regions are chosen in Drop 5's build, by the numbers here, and confirmed then.

## All candidates (research table, best first)

| Key | Rank | Asset id | Name | Duration (s) | Creator | Why (key words of the description) |
|---|---|---|---|---|---|---|
| PunchClack | 1 | 9118826892 | Scissors Snap 1 (SFX) | 1.1 | ProSoundEffects | "Scissors Snap, Short and Crisp, Dry, Metallic, Clicks": the only dry, crisp small metal snap; slice to the first snap (about 0.3 s) |
| PunchClack | 2 | 9119580527 | Stapler Reverberant 9 (SFX) | 1.2 | ProSoundEffects | "Stapler, Soft, Reverberant, Office Environment": soft hand-press clack; cut before the room tail |
| PunchClack | 3 | 9117217965 | Paper Cutter Small Hinged Blade Open Close 6 (SFX) | 0.9 | ProSoundEffects | "Paper Cutter, Small, Hinged Blade ... With Then Without Paper, Snips": blade through paper, but "Spring Ring Off" means a metal ring to trim |
| PennantFlap | 1a (cloth) | 9113818130 | Cloth Flap 3 (SFX) | 1.0 | ProSoundEffects | "Cloth Flap, Flag Waving, Breeze, Wind": a single flag flick; play with 1b |
| PennantFlap | 1b (bell) | 9116223604 | Large Metal Triangle Single Ringing Hits 1 (SFX) | 1.7 | ProSoundEffects | "Single Ringing Hit, Light Bouncing, Quickly Muting with Hand, Sharp Clink": one ding that stops on its own (country-fair triangle) |
| PennantFlap | 2 | 9113422418 | Bells Clothing Rustle Jingle Ring Clown 3 (SFX) | 2.6 | ProSoundEffects | "Bells, Clothing Rustle, Jingle and Ring, Clown": cloth and bell in one take, but likely several jingle bells, not one small bell |
| PennantFlap | 3 (bell alt) | 9125485591 | Desk Bell Counter Service Single Ringing Dings 1 (SFX) | 4.5 | ProSoundEffects | "Desk Bell, Counter Service, Single Ringing Ding, Sharp Clinking with long Decay": classic small ding; pair with 1a, needs a volume fade |
| GameStart | 1 | 9119976843 | Temple Blocks Impact Single Soft Strikes 11 (SFX) | 0.9 | ProSoundEffects | "Temple Blocks Impact, Single Soft Strikes, Dull Pops, Clunky, Yarn Mallets": one soft wooden knock |
| GameStart | 2 | 9120917438 | Wood Impacts Soft Impacts On Temple Blocks 1 (SFX) | 0.6 | ProSoundEffects | "Soft Impacts on Temple Blocks, Soft Resonant Clunks, Higher Pitch at Tail": already near length; trim the tail to about 0.3 s |
| GameStart | 3 | 9120918534 | Wood Knock Knocking On Wooden Door Hits 6 (SFX) | 1.7 | ProSoundEffects | "Wood Knock, Knocking on Wooden Door, Hits, Various Versions": a real knuckle knock; slice one hit |
| DucklingPeep | — | NONE | — | — | — | No chick, duckling or baby-bird take in either licensed library. The only small-bird calls are adult pet birds ("Parakeet Chirps, Movements", "Cockatiel ... Whistling Chirps"); every "duck peep" / "chick" result is a user upload |
| CountryMoo | — | NONE | — | — | — | Confirmed: the only isolated cattle takes are "Bull Bellows" ("Emitting Anxious Cries, Slowed", "Isolated Roars, Anxious, Uneasy, Panicked", "Complaining, Uneasy"); cows otherwise only in a goat-yard loop ("Baby Goats, Cows, Footsteps of Goats, Fence Impact, Loop"); all "cow moo" / "calf" results are user uploads |
| PaddleSplash | 1 | 9117137917 | Oars Fast Rowing In Water Away At Tail 2 (SFX) | 1.0 | ProSoundEffects | "Oars, Fast Rowing in Water, Away at Tail": real oar strokes; slice one dip (about 0.4 s) |
| PaddleSplash | 2 | 9117946641 | Puddle Stomps Small Water Splashes 3 (SFX) | 0.5 | ProSoundEffects | "Puddle Stomps, Small Water Splashes": already about 0.5 s; may carry a foot thud |
| PaddleSplash | 3 | 9119293555 | Small Splash Shallow Water Fountain Pool 1 (SFX) | 2.8 | ProSoundEffects | "Small Splash, Shallow Water Fountain Pool, Hand Movement in Water": gentle hand splash; slice |
| PedalCreak | 1 | 9125655166 | Mechanical Squeak Ear Protectors Being Folded 1 (SFX) | 20.4 | ProSoundEffects | "Mechanical Squeak ... Small Metal, Plastic, Back and Forth, Possible Use: Doll Joint Movement": light, small back-and-forth squeaks; pick a loop region |
| PedalCreak | 2 | 9120871715 | Wooden Cart Rolling Away In Stop 2 (SFX) | 16.0 | ProSoundEffects | "Wooden Cart, Rolling Away, In and Stop, Wheels Squeaking, Bumpy and Gritty, Light Bouncing": wagon-wheel squeak; avoid the bumps and the stop |
| PedalCreak | 3 | 9113438209 | Bike Chain 1 (SFX) | 11.9 | ProSoundEffects | "Bike Chain, Slow Pedaling at Head, Rattle of Spokes or Old Gears, Stop": real pedalling, but rattle more than squeak; loop the head |
| WheelSpin | 1 | 9113312788 | Baseball Lots Of Variations 1 (SFX) | 2.0 | ProSoundEffects | "Baseball, Body Slide On Dirt, Lots of Variations": soft dirt scrub, no rubber; slice one slide (about 0.5 s) |
| WheelSpin | 2 | 9118771226 | Sand Slide 7 (SFX) | 1.3 | ProSoundEffects | "Sand Slide, Long Skids, Down a Ravine": sandy skid, no screech |
| WheelSpin | 3 | 9120958242 | Wood Scrape Gritty Sliding On Ground Dirt 1 (SFX) | 2.4 | ProSoundEffects | "Wood Scrape, Gritty Sliding on Ground, Dirt, Rustling": gritty slide with a rustle |
| KiteFlutter | 1 | 9114461415 | Flag Flapping 1 (SFX) | 7.2 | ProSoundEffects | "Flag, Cloth Flutter, Flapping, Rustle": exactly the character; not marked Loop |
| KiteFlutter | 2 | 9114462805 | Flag Rustle 3 (SFX) | 12.5 | ProSoundEffects | "Flag Rustle, Soft Cloth Movements, Light Shaking, Rubbing": quieter and longer (easier seam), may sound hand-shaken rather than wind-driven |
| KiteFlutter | 3 | 9113716663 | Cape Flap Parachute Movement 1 (SFX) | 9.5 | ProSoundEffects | "Cape Flap, Large Canvas Rustle, Parachute Movement": bigger canvas; backup only |

## Notes from the research

- **Slicing needed (PlaybackRegion with PlaybackRegionsEnabled):** all three PunchClack takes (target 0.3 s, hard limit 0.6 s; the stapler's reverberant tail and the cutter's ring-off must be left out); GameStart 1 and 3 (one hit each) and 2 (tail trim); PennantFlap 1a (one flick, about 0.3 s, then the bell) and the bell. The triangle mutes itself; the desk bell (rank 3) has a long decay, so a hard region end will click: tween its Volume down instead. Also PaddleSplash 1 and 3 (one dip, about 0.4 s) and all three WheelSpin takes (about 0.5 s).
- **Loops:** PSE labels none of the PedalCreak or KiteFlutter takes "Loop". Set Looped with a LoopRegion picked by ear on a steady stretch. Leave out PedalCreak 2's "In and Stop" ends and 3's "Stop" tail, and the onset and tail of each Kite take. The two 7 s flag takes are the shortest loops, so check them for an audible seam.
- **PennantFlap:** no single take holds exactly one cloth flick and one small bell. Rank 1 is a pair played back to back. Rank 2 is the only one-take option. A bicycle bell also exists: 9125390319 "Bicycle Bell, Ringing, Single, Double, One Deeper" (2.6 s; slice the single ring).
- **Variation pools (same series, same character), for random picks per play:**
  - Scissors: 9118829487 (1.4), 9118827069 (1.8)
  - Stapler: 9119580696 (1.3), 9119580543 (1.4)
  - Temple blocks: 9119976693 (0.8, "Single Soft Strikes"), 9120917813 / 9120917609 / 9120917861 (0.6)
  - Oars: 9117137909 (1.1), 9117138166 (1.2), 9117138173 (1.5), 9117137915 (1.7)
  - Puddle splashes: 9117947974 (0.4), 9117946851 (0.5)
  - Triangle: 9116223567 (1.7), 9116223898 (1.8)
  - Cloth flap "Flag Waving, Breeze": 9113818119 (1.3)
  - Flag flapping: 9114461215 (7.3)
  - Flag rustle: 9114462677 (4.2)
- **Dry-click fallback for PunchClack:** if all three ring too much, 9125700984 "Movie Light Switch, Heavy in Line Switch, on Cord, Clicks" (0.4 s) is a dry click that needs no slicing, though it is a switch, not paper.
- **DucklingPeep fallback (ear check only, not recommended):** 9117237144 "Parakeet Chirps, Movements, Various Versions" (1.1 s). It is an adult pet bird and likely reads as a budgie, not a duckling; maybe usable pitched up, and only if it really passes as a peep. Otherwise leave the key silent.
- **CountryMoo:** earlier finding confirmed with searches for cow, moo, cattle, calf, dairy cows and cow lowing. The goat-yard loop 9112743756 (36 s) has cows only in the background. It is not a clean one-shot and not recommended.
- **Excluded for character:** tyre takes ("Cadillac, Peel Out, Tire Screech", "Vehicle Skid ... Tire Squeal", "Tire Chirp") for WheelSpin (racing screech); "Bicycle Brake Squeal, Short Shrieks"; "Bed Squeaks, Various Rhythmic Constants" (its name is wrong for a kids' game, though it is rhythmic); "Wagon ... Heavy Metallic Jingling" loops (jingle, horse hooves); "Las Vegas Casino" ambiences (casino); "Wind Whipped Fire" (storm or fire); "Bull Bellows" (anxious, not cosy); "Wood Paddle, Canoe ... Icy Snow" (snow, not water).
- **Search tool quirk:** `audioMaxDuration` with a decimal (for example 1.2) returned zero results. Whole seconds work.
