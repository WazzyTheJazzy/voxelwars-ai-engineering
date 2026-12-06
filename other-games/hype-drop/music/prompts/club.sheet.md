# HYPE DROP YuE2 sheet · Chapter 1: The Club

Built from `club.json` by `tools/build-sheets.mjs`; the JSON wins if they ever differ. 5 tracks: Velvet Rope (instrumental), Warden Walk (instrumental), Glitch in the Loop (instrumental), Lights Back On (instrumental), On the List (sung anthem).

## Export steps (every track)

1. Generate the number of takes listed for the track; note each take's seed.
2. Pick one take with the track's checklist. None passes? Generate 2 more; if still none, tell Claude which check fails.
3. Trim: start no more than 0.5 s before beat 1 (the first kick); end 2-3 s after the final hit.
4. Normalise to -14 LUFS integrated, true peak at or below -1 dBTP.
5. Export FLAC, 48 kHz, 16-bit.
6. Upload from your own Roblox account, titled `HYPE DROP – <title>` (for example `HYPE DROP – Velvet Rope`).
7. Send back, per track: id, title, asset id, seed. Paste it in chat or save it as `T-Interactive/games/drop/music/intake/<batch>.json`:

```json
[
  { "id": "club_velvet", "title": "Velvet Rope", "assetId": 0, "seed": 0 },
  { "id": "club_warden", "title": "Warden Walk", "assetId": 0, "seed": 0 },
  { "id": "club_crack", "title": "Glitch in the Loop", "assetId": 0, "seed": 0 },
  { "id": "club_lights", "title": "Lights Back On", "assetId": 0, "seed": 0 },
  { "id": "anthem_onthelist", "title": "On the List", "assetId": 0, "seed": 0 }
]
```

At the generator: instrumentals use the **instrumental flow** with only the section tags as lyrics; anthems use the **song flow**. Paste the style and the lyrics exactly as written. If the generator asks how many segments or sections to make, give it the number of `[tags]` in the lyrics box.

Times: bar 1 beat 1 is the first kick, and every time below counts from it. A bar is 4 beats, so bar *b* starts (b - 1) x 240 / BPM seconds in.

---

## 1. Velvet Rope

`club_velvet` · set

*The club's doors-open groove, erased the night VOLT's first tower went up. KNOX used to hum it at the rope.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, deep house, cool, smooth, mysterious, playful, plucky bassline, filtered house chords, warm pads, shaker, crisp open hi-hats, rimshot, no vocal chops, 116 BPM, steady tempo, 4/4, kick on the very first beat, A minor
```

**Lyrics** (section tags only, 6 tags)

```
[intro]

[verse]

[pre-chorus]

[chorus]

[bridge]

[outro]
```

- **BPM:** 116 (a take that measures 112-120 is fine) · 4/4 · A minor
- **Drops:** bar 17 at 0:33.1, after one silent beat
- **Ending:** final hit on bar 31 at 1:02.1, then a 2 s ring-out; the plan is 32 bars = 1:06.2
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:31.0-0:35.2)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:02.1, no later than 1:04.2, and rings out (not a fade, not cut off)

---

## 2. Warden Walk

`club_warden` · set

*The strut KNOX walked the line to, before the loop made him VOLT's Loop Warden. Every bar loosens the loop's hold on him.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, tech house, deadpan, swaggering, groovy, rubbery bassline, woodblock and cowbell percussion, tight claps, rolling hi-hats, short synth stabs, no vocal chops, 120 BPM, steady tempo, 4/4, kick on the very first beat, F minor
```

**Lyrics** (section tags only, 7 tags)

```
[intro]

[verse]

[pre-chorus]

[chorus]

[bridge]

[chorus]

[outro]
```

- **BPM:** 120 (a take that measures 116-124 is fine) · 4/4 · F minor
- **Drops:** bar 13 at 0:24.0 and bar 25 at 0:48.0, each after one silent beat
- **Ending:** final hit on bar 31 at 1:00.0, then a 2 s ring-out; the plan is 32 bars = 1:04.0
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:22.0-0:26.0 and 0:46.0-0:50.0)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:00.0, no later than 1:02.0, and rings out (not a fade, not cut off)

---

## 3. Glitch in the Loop

`club_crack` · set

*A record the loop chopped down to four stiff beats. Play it whole and the tower's glow starts to flicker.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, bass house, electro, glitchy, energetic, defiant, a stiff robotic four-beat synth loop that stutters and breaks open, punchy wobble bass, metallic percussion, big snare build, no vocal chops, 124 BPM, steady tempo, 4/4, kick on the very first beat, G minor
```

**Lyrics** (section tags only, 7 tags)

```
[intro]

[verse]

[pre-chorus]

[chorus]

[bridge]

[chorus]

[outro]
```

- **BPM:** 124 (a take that measures 120-128 is fine) · 4/4 · G minor
- **Drops:** bar 17 at 0:31.0 and bar 29 at 0:54.2, each after one silent beat
- **Ending:** final hit on bar 35 at 1:05.8, then a 2 s ring-out; the plan is 36 bars = 1:09.7
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:29.0-0:32.9 and 0:52.3-0:56.1)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:05.8, no later than 1:07.7, and rings out (not a fade, not cut off)

---

## 4. Lights Back On

`club_lights` · set

*The song the club played when the lights came up at closing time; the loop erased every ending. Bring it back and the tower goes dark.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, piano house, euphoric, bright, joyful, classic house piano chords, big claps, bouncy bassline, shimmering synth lead, open hi-hats, no vocal chops, 126 BPM, steady tempo, 4/4, kick on the very first beat, Bb major
```

**Lyrics** (section tags only, 7 tags)

```
[intro]

[verse]

[pre-chorus]

[chorus]

[bridge]

[chorus]

[outro]
```

- **BPM:** 126 (a take that measures 122-130 is fine) · 4/4 · Bb major
- **Drops:** bar 13 at 0:22.9 and bar 29 at 0:53.3, each after one silent beat
- **Ending:** final hit on bar 35 at 1:04.8, then a 2 s ring-out; the plan is 36 bars = 1:08.6
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:21.0-0:24.8 and 0:51.4-0:55.2)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:04.8, no later than 1:06.6, and rings out (not a fade, not cut off)

---

## 5. On the List

`anthem_onthelist` · anthem

*The club's everybody-welcome anthem, "Everybody's On the List", and the loop's least favourite record. Its chorus is the first YES KNOX has said in five years.*

**Flow:** Song (with vocals)

**Style**

```
Pop house dance anthem, joyful, welcoming, confident, energetic clear male lead vocal, cheerful crowd chant vocals, call-and-response, chant chorus, house piano chords, groovy bassline, handclaps, bright brass stabs, 122 BPM, steady tempo, 4/4, kick on the very first beat, C major, clear English lyrics
```

**Lyrics**

```
[intro]

[verse]
The bouncer at the velvet rope
Said, "Nobody dances here."
The club stood frozen, row by row,
Beneath the tower, cold and clear.

[pre-chorus]
Hands on the deck, the tower hums,
The loop is wearing thin,
Get ready, here it comes,
Let everybody in!

[chorus]
Everybody's on the list!
Yes, yes!
No one here gets missed!
Yes, yes!
Open every door!
Yes, yes!
Everybody's on the list!
Yes, yes, yes!

[verse]
The front row jumped, the tower blinked,
And Knox's foot went tap, tap, tap,
The robot said, "This is MY club!"
The whole room answered with a clap.

[bridge]
Knox said, "Five years I've said no,
Can I say yes now?"
Everybody, let him know:
Who's on the list?

[chorus]
Everybody's on the list!
Yes, yes!
No one here gets missed!
Yes, yes!
Open every door!
Yes, yes!
Everybody's on the list!
Yes, yes, yes!

[outro]
Everybody's on the list!
```

Call-and-response: in each `[chorus]` the lead sings lines 1, 3, 5 and 7 and the crowd answers on lines 2, 4, 6 and 8.

- **BPM:** 122 (a take that measures 118-126 is fine) · 4/4 · C major
- **Drops:** bar 13 at 0:23.6 and bar 29 at 0:55.1, each after one silent beat
- **Ending:** final hit on bar 39 at 1:14.8, then a 2 s ring-out; the plan is 40 bars = 1:18.7
- **Takes:** 6

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:21.6-0:25.6 and 0:53.1-0:57.0)
- [ ] sings every word on this sheet and nothing else (no extra words, ad-libs or invented lines), clearly enough to follow
- [ ] ends with one clear final hit near 1:14.8, no later than 1:16.7, and rings out (not a fade, not cut off)
- [ ] the tune does not remind you of a song you already know (if it does, regenerate)
- [ ] every crowd answer is a shouted group chant, never one soft or breathy voice
- [ ] these words come through clearly: "door", "missed" (not "kissed"), each "Yes, yes" shouted by the crowd

If every take runs long (final hit after 1:16.7), regenerate once. If it keeps happening, delete the second `[verse]` block (its tag and 4 lines), generate again, and tell Claude you used the short version: the second drop then lands on bar 25.
