=== REVIEW REPORT ===
Cycle: 4 planning (the story build), lyric kid-safety review (not a code review)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351); no Studio calls made or needed
Report path: T-Interactive/games/drop/reports/c4/luau-reviewer-lyrics.md
Architecture: C:\Users\aiden\.claude\plans\indexed-wandering-wigderson.md ("The Forever Loop"; label Minimal; Aiden approved occasional mild cartoon peril with no violence, weapons, injury, horror or scary faces)
Task: judge the 5 sung anthem lyrics and every style string in T-Interactive/games/drop/music/prompts/*.json for the Minimal label and a young audience
Scope: FOCUSED. All 5 packs read in full: 5 anthems (165 sung lines, 778 words), 12 style strings (7 instrumental, 5 anthem) and 15 outline styleIdeas (not final; checked only for names and notes). prologue.sheet.md and club.sheet.md checked against the JSON: all 9 styles and lyrics are identical. check-pack.mjs re-run. 0 integration points (no code). Out of scope: Luau, Studio, and the in-game scene lines (the Copy rows are not written yet).
Completeness: every lyric line, style string, title and story blurb in the 5 packs read to the end
Play session: none (no Studio calls)

FOREMAN FINDINGS: none received: gate not run yet this cycle. Not applicable here: no script is in scope, and mirror-gate does not scan the music packs. Its lyric counterpart, music/tools/check-pack.mjs (lyric-words.json, 347 entries, 9 categories), re-run by me: exit 0, all 5 anthems clean, RULES all pass.

ISSUES: 7 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 6)

#1 [MEDIUM]: Club chorus "Drop the velvet rope!" can be heard as "velvet robe", and the crowd answers "Yes, yes!"
Location: T-Interactive/games/drop/music/prompts/club.json, anthem_onthelist, lyrics, line 5 of both [chorus] blocks (same text in club.sheet.md)
Expected: no chanted line that a sung mishearing turns into a double meaning.   Actual: the chanted line ends on "rope". Sung, the final p is often swallowed, so "drop the velvet robe" (an undressing image) is a likely hearing. The crowd then shouts "Yes, yes!" straight after it, in a nightclub with a bouncer.
Impact: a parent or a moderator hears "drop the ... robe / yes, yes!" in a kids' game. The speech-to-text intake is not built yet (README step 4), so only Aiden's ear would catch it, and only after six takes are generated.
Fix: Game Master (owns the prompt packs). Replace line 5 in both choruses, re-run check-pack.mjs, rebuild club.sheet.md. The velvet rope image stays in verse 1, where it is sung once and not chanted.
Current (both choruses):
```
Drop the velvet rope!
```
Replacement (5 syllables, the same as now; it echoes "Let everybody in!" from the pre-chorus):
```
Open every door!
```
The chorus after the fix:
```
Everybody's on the list!
Yes, yes!
No one here gets missed!
Yes, yes!
Open every door!
Yes, yes!
Everybody's on the list!
Yes, yes, yes!
```

#2 [LOW]: Space verse 2 "The robot fizzled, flickered out" sounds like VOLT being snuffed out
Location: T-Interactive/games/drop/music/prompts/space.json, anthem_breakloop, second [verse], line 3
Expected: the plan has VOLT "glitch away into the static": beaten, not destroyed, nobody hurt, and back for Season 2.   Actual: "fizzled, flickered out" is how people talk about a light, or a life, going out. It is mild, but it is the only line in the pack that sounds like a character ending, and it contradicts the Season 2 hook.
Impact: a small tonal slip in the finale, and the song's ending disagrees with the ending scene.
Fix: Game Master. Replace the line. "The tower cracked, the ring went dark" stays: it is about the machine.
Current:
```
The robot fizzled, flickered out,
```
Replacement (8 syllables, the same as now; matches "VOLT glitches away" in scene C4-2):
```
The robot glitched and blinked away,
```

#3 [LOW]: "gang vocals" in two anthem style strings, and Stadium's lead voice has no "clear"
Location: club.json anthem_onthelist "style"; stadium.json anthem_louder "style"
Expected: voice descriptions that steer the generator toward bright, clear, child-friendly singing.   Actual: "crowd gang vocals" and "huge gang vocals". It is a real production term, but it pulls the model toward shouted punk and hip-hop group vocals. "strong male lead vocal" next to "pop rock, driving electric guitar" can also come out gravelly or screamed. The word also reads badly to anyone who opens the sheet.
Impact: takes with harsh shouting instead of a sing-along. More takes are rejected, and harsh takes are harder to hear clearly (see #4).
Fix: Game Master. Replace both style strings. The tempo phrase and key stay the same, so check-pack still passes. Rebuild club.sheet.md.
Current (club):
```
Pop house dance anthem, joyful, welcoming, confident, energetic male lead vocal, crowd gang vocals, call-and-response, chant chorus, house piano chords, groovy bassline, handclaps, bright brass stabs, 122 BPM, steady tempo, 4/4, kick on the very first beat, C major, clear English lyrics
```
Replacement (club):
```
Pop house dance anthem, joyful, welcoming, confident, energetic clear male lead vocal, cheerful crowd chant vocals, call-and-response, chant chorus, house piano chords, groovy bassline, handclaps, bright brass stabs, 122 BPM, steady tempo, 4/4, kick on the very first beat, C major, clear English lyrics
```
Current (stadium):
```
Stadium pop rock dance anthem, bold, brave, triumphant, strong male lead vocal, huge gang vocals, call-and-response, marching snare drums, brass section, driving electric guitar, big kick, handclaps, 130 BPM, steady tempo, 4/4, kick on the very first beat, E major, clear English lyrics
```
Replacement (stadium):
```
Stadium pop rock dance anthem, bold, brave, triumphant, clear strong male lead vocal, huge crowd chant vocals, call-and-response, marching snare drums, brass section, driving electric guitar, big kick, handclaps, 130 BPM, steady tempo, 4/4, kick on the very first beat, E major, clear English lyrics
```

#4 [LOW]: The anthem take checklists are missing three listening checks
Location: T-Interactive/games/drop/music/tools/build-sheets.mjs (the anthem "Pick a take that" list); output in prologue.sheet.md and club.sheet.md
Expected: until the speech-to-text intake exists, the sheet's checklist is the only check on what YuE2 actually sings.   Actual: one line covers the words ("sings every word on this sheet and nothing else ... clearly enough to follow"). Nothing checks for a familiar tune, how the chant is sung, or the near-miss words below.
Impact: the risks in #1 and #5, plus a breathy "Yes, yes, yes!", can reach an upload.
Fix: Game Master. Add these three lines to every anthem checklist in build-sheets.mjs, then rebuild the sheets. The per-anthem words can live in an optional `earCheck` array on each anthem entry that build-sheets prints.
```
- [ ] the tune does not remind you of a song you already know (if it does, regenerate)
- [ ] every crowd answer is a shouted group chant, never one soft or breathy voice
- [ ] these words come through clearly: <earCheck>
```
earCheck per anthem:
- Bring Back the Drop: "drop" (never heard as "dope"), "hop"
- On the List: "door", "missed" (not "kissed"), each "Yes, yes" shouted by the crowd
- Wake Up the Field: "field", "still"
- Louder Than the Loop: "loop" with its p (not "loo"), "friend"
- Break the Loop: "loop" with its p (not "loo"), "free"

#5 [LOW]: The Festival anthem sits closest to famous hooks
Location: festival.json, anthem_wakeup: [pre-chorus] line 4, and the "style"
Expected: nothing that pulls the generator toward a known melody.   Actual: "Here we go, go, go..." runs straight into "Wake up the field!" (go-go, then wake up), the same shape as a famous 1984 pop title, Wham!'s "Wake Me Up Before You Go-Go". And "Wake up" sung over acoustic guitar strums at 126 BPM festival house is the sound of Avicii's 2013 hit "Wake Me Up". No line is copied, and short phrases are not protected. The real risk is the generator drifting toward a known melody, which an audio-fingerprint check at upload could flag. (These names are only so Aiden knows what to listen for. They never go into a pack.)
Impact: a rejected or flagged upload, or a take that sounds borrowed.
Fix: Game Master. Replace pre-chorus line 4 and keep the style; #4's familiar-tune check covers the rest. If a take still drifts, swap "acoustic guitar strums" for "bright piano chords" in the style, and fix the two form notes that mention guitar.
Current:
```
Here we go, go, go...
```
Replacement (5 syllables; the last word still lands on bar 12 beat 3):
```
Everybody, now...
```

#6 [LOW]: Cast names are sung before the name search has cleared them
Location: every anthem sings at least one cast name. Prologue: Pip. Club: Knox (twice). Festival: Frost, Hoopla (twice). Stadium: Plume (twice), Volt. Space: Pip, Knox, Frost, Plume, Hoopla.
Expected: the plan's cast table says "working names, name search before rows".   Actual: a sung name cannot be patched in a Content row later. Renaming a character means regenerating every take of that anthem. A name that matches a real artist (a real DJ called Frost or Volt, for example) would also put an artist-name echo into the audio itself.
Impact: wasted generation time, or an artist-name echo baked into an uploaded song.
Fix: Game Master. Generate anthem takes only after the cast name search clears. If a name changes, edit the lyric (same syllable count) and re-run check-pack.mjs.

#7 [LOW]: Instrumental title "Crack in the Loop"
Location: club.json, club_crack "title" (also the name of scene C1-2)
Expected: titles that read cleanly on their own.   Actual: the idiom is clear in context, and "crack" is left off the word list on purpose. But the title becomes a public asset name ("HYPE DROP – Crack in the Loop") and a record name in the Tour Log, where the word stands alone without the music.
Impact: a small chance that a moderator or parent reads it the wrong way. Optional.
Fix: Game Master, if Aiden agrees. Change "title": "Crack in the Loop" to "title": "Glitch in the Loop" (18 characters, within the 20 limit; it matches the style's "glitchy ... stutters and breaks open"). Keeping it is acceptable.

ANTHEM VERDICTS:
1. Bring Back the Drop (prologue.json, anthem_bringback): PASS. Tone: bright, defiant fun. The loop is the bad thing; the robot is quoted, never insulted ("We say, 'Not this time!'"); Pip is stuck and freed in the same verse.
2. On the List (club.json, anthem_onthelist): FIX #1 (line 5 of both choruses, MEDIUM), style #3. Tone: welcoming and inclusive, the best message in the pack: everyone gets in, and KNOX finally gets to say yes.
3. Wake Up the Field (festival.json, anthem_wakeup): PASS, with optional #5. Tone: sunny and communal. "Frozen" applies to flags and to standing still, and "the cold" is danced off.
4. Louder Than the Loop (stadium.json, anthem_louder): lyrics PASS; style FIX #3. Tone: bold and brave. The darkest beat ("You want your friend? Then win," "At midnight, not a sound") is mild cartoon villainy that the crowd answers right away. The words hostage, kidnap and capture never appear.
5. Break the Loop (space.json, anthem_breakloop): FIX #2 (one line, LOW). Tone: a triumphant ending. The one sad image (a friend frozen at the deck while the ring fills) is resolved in the same song, and the bridge ends with everybody "free".

STYLE STRINGS:
- Instrumentals: garage_tarp PASS; garage_pip PASS; garage_firstdrop PASS; club_velvet PASS ("smooth, mysterious" is safe in an instrumental); club_warden PASS; club_crack PASS (title only, #7); club_lights PASS. All 7 start "Instrumental, no vocals", carry "no vocal chops", and use genre and instrument words only: no artist, label or brand names.
- Anthems: Prologue PASS ("Family-friendly", "bright clear female lead vocal"); Club FIX #3; Festival PASS ("bright powerful female lead vocal"); Stadium FIX #3; Space PASS ("soaring female lead vocal, group choir chant").
- Outlines (not final, nothing to fix yet): boss_frost, boss_plume and boss_volt name characters ("DJ FROST's boss set" and so on), and boss_volt carries an internal note ("replaces boss1 Midnight Rush (145.13 BPM, inside the 141-149 gap)"). Remove both before an outline becomes a style string: a name or song title in a style string biases the generator and breaks the pack's no-names rule.

KID SAFETY:
- Tone (menace vs fear, despair, cruelty, mockery, insults): mild throughout. VOLT is quoted ("Obey the beat!", "This is MY club!", "You want your friend? Then win", "At midnight, not a sound") and answered with defiance, never insulted or mocked. No line expresses despair. Everyone frozen is freed within the same song. Within "occasional mild fear".
- Romance or crush readings: none. "My friend" and "our friend" mean the crew and HOOPLA; no line is addressed to a "you" in a romantic way.
- Double meanings and slang: "Drop the velvet rope! / Yes, yes!" is issue #1. "drop", "dropping", "crew", "hop", "Hands up", "Obey" (here a verb, not the clothing brand) all read cleanly in context. No "drop it" anywhere in the pack.
- Misheard when sung: rope/robe is issue #1; drop/dope, loop/loo and missed/kissed are listening checks in issue #4.
- Copyright, brand and artist echoes: no artist, label, brand or song names in any lyric, title or style string. Festival is the closest (issue #5). The other choruses are generic chants ("Bring it back!", "Yes, yes!", "Louder!", "Together!", "Hey, hey!") and copy no famous hook. Cast names wait on the name search (issue #6).
- Mild-fear words in context: "frozen" (club rows, flags, a friend at the deck), "stuck in place", "not a sound", "cold", "the tower cracked" and "the ring went dark" all describe calm stillness or the machine; no harm and no faces. "fizzled, flickered out" is issue #2.
- Style strings: no artist or label names; the voices are bright, clear, powerful, soaring or energetic; "gang vocals" is issue #3.
- Code checks (paid grants, ProcessReceipt count, PolicyService, free text between players, client-supplied amount/reward/position/outcome): not applicable; no code is in scope.

VERIFIED CORRECT:
- Security: not applicable (no code).
- Lyrics: check-pack.mjs exit 0 (violence, weapons, romance, substances, crude humour, fear/horror, gambling, brands and insults all clean). All 5 anthems follow their forms (33 sung lines each; the countdown or "Ready, set..." leads into the first drop). Every anthem's [chorus] call-and-response is a lead line answered by a crowd chant, as the sheet instructs.
- Sheets: prologue.sheet.md and club.sheet.md match the JSON exactly, including all 9 style strings and both anthem lyrics. Each anthem's checklist already rejects extra words, ad-libs and invented lines.
- Titles and blurbs: the 5 anthem titles and 7 instrumental titles are original or everyday phrases; none is a famous song's hook. "Velvet Rope" is also the title of a 1997 album, but titles are not protected and audio matching ignores them, so it is fine. The blurbs contain no fear, romance or brand words ("closing time" in club_lights is mild).
- Data, memory and lifecycle, cross-system, conventions: not applicable (no code).
- Not confirmed: what YuE2 actually sings. The words, vowels, ad-libs and how the chants come out can only be checked by ear on the takes (issue #4's checklist) and later by the speech-to-text intake (intake.luau, planned but not built).

NOTES (not kid safety, not counted in ISSUES; for the architect or the Game Master):
- The Prologue anthem is sung in the first person ("My neighbor Pip", "I pressed the drop", "all my friends") by a female lead. That makes the singer the player, whom the plan keeps unvoiced and ungendered. If that matters, these lines keep the syllable counts: "Our neighbor Pip was stuck in place," / "The drop came in, Pip jumped up high," / "And all our friends came running round."
- Each story blurb calls its anthem a record "the loop erased" (five years ago, by the plan's timeline), but the lyrics tell this chapter's events (Pip freed, Knox freed, Hoopla frozen at the deck). Rewording the blurbs (for example "the anthem the freed crowd sang that night") would keep the Tour Log consistent.

WAITING ON AIDEN:
- questionnaire (new; the plan's "lyric approval" gate, closest gate value): approve the five anthem lyrics with fix #1 applied (and #2, #3, #5 and #7 if accepted) before any take is uploaded.
- questionnaire #30 (open, unchanged): this review supports the "occasional mild fear" answer. The lyrics contain mild peril (crowds and a friend frozen, "You want your friend? Then win", "At midnight, not a sound") and nothing beyond it: no violence, weapons, injury, horror, romance, crude humour or substances.
- live_publish #31 (open, unchanged): the YuE2 rights check before any public release.

FIX ORDER: #1, #2, #3 and #5 in the JSON, then #4 in build-sheets.mjs; then re-run check-pack.mjs and rebuild the prologue and club sheets; #6 (name search) must clear before any anthem take is generated; #7 when Aiden decides.

VERDICT: NEEDS FIXES
