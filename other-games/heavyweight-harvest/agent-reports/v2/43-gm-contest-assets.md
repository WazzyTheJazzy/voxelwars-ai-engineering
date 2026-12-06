# Drop 2 contest assets: portraits uploaded, two sounds picked

Game Master, 2026-10-12, while the architect writes the Drop 2 blueprint. Inputs: the experience spec
(`reports/v2/41`, sections "Sound" and "Art"), Aiden's pick (A, but 3B).

## Portraits (uploaded, load in the game)

Rendered by `tools/contest_art.py` (commit 99478de): the Rosette model in the contest colours with the place number,
a flat entry ribbon and a brass bell. Review sheet: `art/portraits/contact-contest.png`. Uploaded through the Studio
MCP `upload_image` to Aiden's account. Each one returned AssetFetchStatus.Success from
`ContentProvider:PreloadAsync` on an ImageLabel in a play session (2026-10-12):

| Portrait | Asset id | Use |
|---|---|---|
| items/Contest_1st.png | 82205969881683 | 1st place rosette (pumpkin orange #ef7d22) |
| items/Contest_2nd.png | 95854351314127 | 2nd place rosette (teal #2aa89c) |
| items/Contest_3rd.png | 137694057435688 | 3rd place rosette (rose #e3699b) |
| items/Entry_Ribbon.png | 111271483259202 | the "you entered" ribbon (hay, fair-red band, pumpkin stamp) |
| items/Bell.png | 109597020717522 | the HUD round marker's icon (Choice 3B) |

The ids are recorded in `art/portraits/uploaded.json` and allow-listed in `content/assets.json` (Foreman C3).

## Sounds (picked from the licensed libraries, measured, nobody listened)

How they were picked: Creator Store search limited to Roblox's licensed partner libraries (Pro Sound Effects, APM
Music). Every candidate returned Success from PreloadAsync on a Sound in a play session. Nobody can listen from
here, so each candidate's level was measured instead: an `AudioPlayer` wired to an `AudioAnalyzer`, RmsLevel sampled
every frame at Volume 0.15 and binned (dB). The strokes and the length come from that measurement. The timbre was
never heard.

| Key | Pick | Asset id | Length | What the measurement shows | Suggested row |
|---|---|---|---|---|---|
| WeighOffBell | Bell Rings 6 (SFX), Pro Sound Effects, category Bells | 9113421863 | 3.27 s | strikes at about 0.15, 0.45, 0.6 and 0.9 s (a rung hand bell), peak -40 dB, rings down to -77 dB by 1.5 s | volume 1.0, speed 1, regionEnd 1.5 |
| WeighOffBell (alternate) | Bell Rings 12 (SFX) | 9113421252 | 3.09 s | two strokes, at 0.0 and 0.75 s, peak -51 dB (quiet) | volume about 3 to match |
| WeighOffFanfare | Magical (f), APM Music, KPM Main Series "Children - Sparkling rising figure" | 1841173505 | 4.88 s | an even 1.5 s figure at -31 dB, then a reverb tail: -55 dB at 2.5 s | volume 0.3, speed 1, regionEnd 0 (keep the natural tail) |
| WeighOffFanfare (alternate) | Magical (g), same album | 1841173511 | 4.55 s | a 1.2 s figure at -32 dB, the same kind of tail | volume 0.3 |

Reference measured the same way: Restock (the desk bell, 9125485591) peaks at -29 dB and is played at volume 0.5.

Why these:
- **WeighOffBell.** The spec asks for "two warm strokes" of sound (41, sound table) and also has the bell swing three
  times over 1.2 s (41, sections 4 and 9). Bell Rings 6 strikes three to four times inside a second, so it fits the
  swing the player sees. Its level also sits near the Restock bell's at volume 1.0. Bell Rings 12 is the literal
  "two strokes" take, but it was recorded about 11 dB quieter. The experience designer owns the call (Mode build);
  both ids are verified.
- **WeighOffFanfare.** "A short warm flourish on bells or glockenspiel, no brass, no drum roll": a 1.5 s sparkling
  rising figure from the children's section of the KPM library. It is hotter than the Pro Sound Effects takes, hence
  volume 0.3. Glockenspiel Sounds (a) (1842312835) and Chrome Bells Link 1 (1844219691) were measured and set aside.
  The first is two separate hits, not a flourish. The second holds level for 2 s, longer than the spec allows.

Limits: a person has not heard any of these. The first human listen is Aiden's, in the release review.
