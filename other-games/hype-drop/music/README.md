# HYPE DROP music

Generated music for the story "The Forever Loop": one sung anthem per chapter plus instrumentals, made by
Aiden with YuE2 from prompts written here. Plan: `~/.claude/plans/indexed-wandering-wigderson.md` ("Music
pipeline").

## What is here

| Path | What |
|---|---|
| `prompts/<chapter>.json` | The prompt pack, the source of truth. **prologue**, **club**: complete. **festival**, **stadium**, **space**: the anthem is complete; instrumentals and boss are `outlines` to finish later. |
| `prompts/<chapter>.sheet.md` | Aiden's copy-paste sheet for the generator, built from the JSON (prologue, club). |
| `tools/build-sheets.mjs` | `node T-Interactive/games/drop/music/tools/build-sheets.mjs prologue club` rebuilds the sheets after a JSON edit. |
| `tools/check-pack.mjs` | `node T-Interactive/games/drop/music/tools/check-pack.mjs` checks every pack against the rules below and the lyric word list (exit 0 clean, 2 = fix or review). |
| `../../../docs/policies/lyric-words.json` | The word list for the automated lyric check (Minimal label). |
| `intake/<batch>.json` | (Aiden, later) what came back from the generator and the upload: id, title, assetId, seed. |

A track entry carries: `id`, `title` (≤ 20 chars), `role` (set, anthem or boss), `story` (the record the loop
erased), `flow` (instrumental or song), `style` (the YuE2 tag string), `lyrics` (an array of lines; instrumentals
carry only the section tags), `bpm {target, accept}`, `meter`, `key`, `form` ([section, bars, note] in 4-bar
blocks), `excerpt {startBar, lengthBeats, dropBars, finalHitBar}`, `game {pattern, difficulty, arena}`, `takes`
and `credit`. Anthems may also carry `earCheck`, an array of words to listen for; `build-sheets.mjs` prints it in
the take checklist.

## Workflow

1. **Prompts (Claude).** Write or revise `prompts/<chapter>.json`, run `check-pack.mjs`, rebuild the sheet.
   New lyrics go through review before generation: the word list, then luau-reviewer, then Aiden's approval.
2. **Generate (Aiden).** In YuE2: the flow, the style and the lyrics from the sheet, the listed number of takes;
   pick one take with the sheet's checklist.
3. **Upload (Aiden).** Trim (≤ 0.5 s before beat 1, 2-3 s after the final hit), -14 LUFS with true peak
   ≤ -1 dBTP, FLAC 48 kHz 16-bit, upload from his account as `HYPE DROP – <title>`, then send back id, title,
   asset id and seed (`intake/<batch>.json` or chat).
4. **Intake (Claude).** Probe each asset in Studio and measure BPM, the beat-1 offset, the drop beats, tempo
   stability and the length; for anthems, speech-to-text against the sheet. Verdict per take: ACCEPT, LISTEN or
   REGENERATE. (Planned tooling: `T-Interactive/tools/music/intake.luau`, `analyze.mjs`; not built yet.)
5. **Measured rows (Claude).** Content.Tracks rows come from the measurement, never from the plan: `bpm`,
   `audioOffset` (the measured beat 1), `lengthBeats` and `musicDrops` (measured drop beats; planned ones are
   `(dropBar - 1) x 4`), plus `displayName` = title, `pattern`, `difficulty` and `arena` from `game`, and the
   credit. The asset id goes into `content/assets.json` verified; content-lint C4 (verified sound ids) and C5
   (a reviewed lyrics hash for vocal rows) guard the build.

## Rules every pack follows (checked by `check-pack.mjs`)

- Bar 1 beat 1 is the first kick and the game's beat 0; no pickup.
- Each drop lands on a 16-beat line (bars 5, 9, 13, 17, 21, 25, 29, 33, 37) after one silent beat.
- The song ends inside `lengthBeats` (≤ 160, `Balance.Set.MaxLengthBeats`): the final hit is on beat 1 of the
  second-to-last bar, followed by a 2 s ring-out.
- BPM bands: sets 96-140, anthems 104-136, bosses 128-140 or 150-158; never 141-149 (where
  `Motion.BeatHalveFromBpm` starts) and never 160 or more.
- Pattern "1" for Prologue, Club and every anthem; arena true for instrumentals, false for anthems.
- No artist, song or label names anywhere (copyright matching at upload); every lyric fits the Minimal label.

## Open gates (Aiden)

- The YuE2 rights check before any public release (gate #31).
- The amended maturity questionnaire that covers sung anthems (gate #30).
- His approval of the five anthem lyrics before their takes are uploaded.
