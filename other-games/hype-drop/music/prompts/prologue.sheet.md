# HYPE DROP YuE2 sheet · Prologue: The Garage

Built from `prologue.json` by `tools/build-sheets.mjs`; the JSON wins if they ever differ. 4 tracks: Under the Tarp (instrumental), Pip Can Move (instrumental), First Drop (instrumental), Bring Back the Drop (sung anthem).

## Export steps (every track)

1. Generate the number of takes listed for the track; note each take's seed.
2. Pick one take with the track's checklist. None passes? Generate 2 more; if still none, tell Claude which check fails.
3. Trim: start no more than 0.5 s before beat 1 (the first kick); end 2-3 s after the final hit.
4. Normalise to -14 LUFS integrated, true peak at or below -1 dBTP.
5. Export FLAC, 48 kHz, 16-bit.
6. Upload from your own Roblox account, titled `HYPE DROP – <title>` (for example `HYPE DROP – Under the Tarp`).
7. Send back, per track: id, title, asset id, seed. Paste it in chat or save it as `T-Interactive/games/drop/music/intake/<batch>.json`:

```json
[
  { "id": "garage_tarp", "title": "Under the Tarp", "assetId": 0, "seed": 0 },
  { "id": "garage_pip", "title": "Pip Can Move", "assetId": 0, "seed": 0 },
  { "id": "garage_firstdrop", "title": "First Drop", "assetId": 0, "seed": 0 },
  { "id": "anthem_bringback", "title": "Bring Back the Drop", "assetId": 0, "seed": 0 }
]
```

At the generator: instrumentals use the **instrumental flow** with only the section tags as lyrics; anthems use the **song flow**. Paste the style and the lyrics exactly as written. If the generator asks how many segments or sections to make, give it the number of `[tags]` in the lyrics box.

Times: bar 1 beat 1 is the first kick, and every time below counts from it. A bar is 4 beats, so bar *b* starts (b - 1) x 240 / BPM seconds in.

---

## 1. Under the Tarp

`garage_tarp` · set

*The record still sitting on the old deck under the tarp in your garage. The Forever Loop erased it from every speaker five years ago, but the deck remembers how it goes.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, lo-fi hip hop, warm dusty boom bap groove, gentle, curious, hopeful, vinyl crackle, soft electric piano, warm round bass, crisp brushed drums, bright synth lead at the drop, no vocal chops, 100 BPM, steady tempo, 4/4, kick on the very first beat, F major
```

**Lyrics** (section tags only, 5 tags)

```
[intro]

[verse]

[pre-chorus]

[chorus]

[outro]
```

- **BPM:** 100 (a take that measures 96-104 is fine) · 4/4 · F major
- **Drops:** bar 17 at 0:38.4, after one silent beat
- **Ending:** final hit on bar 27 at 1:02.4, then a 2 s ring-out; the plan is 28 bars = 1:07.2
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:36.0-0:40.8)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:02.4, no later than 1:05.2, and rings out (not a fade, not cut off)

---

## 2. Pip Can Move

`garage_pip` · set

*PIP's favourite dance tune, erased the night the loop reached your street. Play it and PIP's feet remember every step.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, chiptune funk, bouncy nu-disco, playful, cheerful, excited, 8-bit square-wave lead, funky slap bass, clean rhythm guitar, handclaps, disco hi-hats, no vocal chops, 106 BPM, steady tempo, 4/4, kick on the very first beat, G major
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

- **BPM:** 106 (a take that measures 102-110 is fine) · 4/4 · G major
- **Drops:** bar 13 at 0:27.2 and bar 25 at 0:54.3, each after one silent beat
- **Ending:** final hit on bar 31 at 1:07.9, then a 2 s ring-out; the plan is 32 bars = 1:12.5
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:24.9-0:29.4 and 0:52.1-0:56.6)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:07.9, no later than 1:10.5, and rings out (not a fade, not cut off)

---

## 3. First Drop

`garage_firstdrop` · set

*The last record anyone dropped before the loop took over. VOLT erased it first, because its drop is the one sound his loop cannot hold.*

**Flow:** Instrumental

**Style**

```
Instrumental, no vocals, melodic house, future bass chords, hopeful, uplifting, triumphant, soft supersaw chords, sparkling plucks, warm piano, punchy kick, snappy snare, big riser into the drop, no vocal chops, 116 BPM, steady tempo, 4/4, kick on the very first beat, Eb major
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

- **BPM:** 116 (a take that measures 112-120 is fine) · 4/4 · Eb major
- **Drops:** bar 17 at 0:33.1 and bar 29 at 0:57.9, each after one silent beat
- **Ending:** final hit on bar 35 at 1:10.3, then a 2 s ring-out; the plan is 36 bars = 1:14.5
- **Takes:** 4

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:31.0-0:35.2 and 0:55.9-1:00.0)
- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops
- [ ] ends with one clear final hit near 1:10.3, no later than 1:12.5, and rings out (not a fade, not cut off)

---

## 4. Bring Back the Drop

`anthem_bringback` · anthem

*The garage anthem that put four freed friends back on their feet. The loop erased it because nobody can hear it and stand still.*

**Flow:** Song (with vocals)

**Style**

```
Family-friendly pop dance anthem, upbeat, hopeful, bouncy, bright clear female lead vocal, group chant backing vocals, call-and-response, handclaps, funky bass, bright synths, warm electric piano, punchy kick, 112 BPM, steady tempo, 4/4, kick on the very first beat, D major, clear English lyrics
```

**Lyrics**

```
[intro]

[verse]
The robot made a perfect loop,
The same four beats, the same old groove,
It played and played and never stopped,
Till no one in the world would move.

[pre-chorus]
Dust on the deck, one light still on,
One button glowing, it says DROP,
Everybody count along,
Three, two, one...

[chorus]
Bring back the drop!
Bring it back!
Make the whole street hop!
Bring it back!
Hands up to the top!
Bring it back!
Bring back, bring back the drop!
Bring it back!

[verse]
Our neighbor Pip was stuck in place,
Just nodding to the robot's sound,
The drop came in, Pip jumped up high,
And all our friends came running round.

[bridge]
The robot says, "Obey the beat!"
We say, "Move your feet!"
He says, "Stand in line!"
We say, "Not this time!"

[chorus]
Bring back the drop!
Bring it back!
Make the whole street hop!
Bring it back!
Hands up to the top!
Bring it back!
Bring back, bring back the drop!
Bring it back!

[outro]
Bring back the drop!
```

Call-and-response: in each `[chorus]` the lead sings lines 1, 3, 5 and 7 and the crowd answers on lines 2, 4, 6 and 8.

- **BPM:** 112 (a take that measures 108-116 is fine) · 4/4 · D major
- **Drops:** bar 13 at 0:25.7 and bar 29 at 1:00.0, each after one silent beat
- **Ending:** final hit on bar 39 at 1:21.4, then a 2 s ring-out; the plan is 40 bars = 1:25.7
- **Takes:** 6

Pick a take that:

- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)
- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)
- [ ] drops within a bar of the plan (0:23.6-0:27.9 and 0:57.9-1:02.1)
- [ ] sings every word on this sheet and nothing else (no extra words, ad-libs or invented lines), clearly enough to follow
- [ ] ends with one clear final hit near 1:21.4, no later than 1:23.7, and rings out (not a fade, not cut off)
- [ ] the tune does not remind you of a song you already know (if it does, regenerate)
- [ ] every crowd answer is a shouted group chant, never one soft or breathy voice
- [ ] these words come through clearly: "drop" (never heard as "dope"), "hop"

If every take runs long (final hit after 1:23.7), regenerate once. If it keeps happening, delete the second `[verse]` block (its tag and 4 lines), generate again, and tell Claude you used the short version: the second drop then lands on bar 25.
