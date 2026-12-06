=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 4.1.1 "the top row yields" (buglist #89), experience-designer, Mode build
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/179-experience-designer-drop4-1-1-build.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md
Mode: build

SUMMARY: Four pieces each fade to faint (20% opacity) on their own, only where they overlap a line: the purse, the goal chip, the round marker (with its caption) and the event chip.
- **What triggers it:** the host's or keeper's engine bubble, a FolkSay card (with its tail and the speaker's name tag), or the name tag of the person "Say hello" is offered for. Plain name tags of other people trigger nothing.
- **How it moves:** fade out with the leave token (0.2 s), back with the settle token (0.35 s) once the line has been clear for 0.6 s.
- **What stays the same:** nothing moves; taps work as before; the purse's coin gain and the chip's finished goal still play at full; an open panel keeps the row solid.
- **The old rule stays:** lines still wait while the speaker's head is behind the row, because their card is then above the screen where no fade can help. One fix comes with it: R7, a coordinate fix so phone-size test frames behave like a real phone.
- **No GUI structure is needed:** a script-side fade on the pieces that already exist does the job.

SPEC: none (buglist #89, fresh eyes 173 C and Aiden's pick are the spec; the handoff is the contract)

BUILT:
- ScreenGuis: none new. Elements: 0. FX templates: 0. Templates edited: none.
  - Why no structure: GoalChip, RoundMarker and EventChip are buttons, so they cannot become CanvasGroups.
  - A CanvasGroup wrapper would break the direct-child lookups in Hud.luau, and the HUD_ROW and CAPTION_PATH lookups in FairLife and ActionBubble.
  - A CanvasGroup would also clip the marker's caption, the done glow and the "+N" float.
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 1. Console clean: yes.
  - No element was added. The row arithmetic for 844x390, 667x375 and 1920x1080 is in handoff section 7.
  - No piece sits in the 58 px top band or the jump zone, and nothing moves during a fade.
  - ui-designer's step-8 check on HudGui, run read-only: 0 issues.
  - Console: no game-script warning or error. It shows PlayerData's Memory line, the engine's UIBlox FoundationProvider warnings, and one assert from the device-view script itself.

PRINCIPLES CHECK:
- 1 World first: PASS — no panel or element added; the fair's people get the top of the screen back while they speak.
- 2 Show, don't tell: PASS — no words added; the card's tail and the speaker's name tag, hidden in frames 06 and 11, now show who is talking.
- 3 Every action answers back: PASS — the purse's gain beat (holders, the count, the "+N") and the chip's done beat (2 s) stay full and win over the fade; taps unchanged.
- 4 One clear goal: RISK — the goal chip can sit faint (still on screen, never moved) for up to 15.5 s while the host's welcome bubble covers it at arrival; the host is the guide then and Aiden picked this behaviour; handoff open question 1.
- 5 The fair is alive: PASS — the host's, keeper's and folk lines read whole on a phone (frames 03, 07, 11), and the name of the person you are about to talk to shows (05, 13).
- 6 Players' words: PASS — no copy at all.
- 7 Phone first: PASS — designed from the 844x390 frames, with arithmetic at three sizes; nothing moves or enters the top band or the jump zone. The phone frames that prove it wait on Aiden (below).
- 8 Calm, kind and honest: PASS — leave/settle, a 0.6-s hold, at most one cycle a second, silent; panels (the stall) keep the purse solid; no purchase surface touched.
- 9 Test hooks never shape the UI: PASS — RowYield, RowYieldSpeaker, RowYieldUnits and RowYieldRects are attributes on existing Names; no Name or text changes.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/179-experience-handoff-drop4-1-1.md (build): 4 elements, 5 moments, 5 open questions
- HudGui.Purse <- Hud's fade step (sources: FairLife.footprints, FolkTalk.footprints) : goes to 0.2 opacity while a bubble, card or the talk target's name tag overlaps it (plus a 6 px margin); returns once clear for 0.6 s; stays full through its gain beat; GainLabel is never faded | motion leave / settle | sound none | fx none
- HudGui.GoalChip <- same : the same fade; full for Goals.DoneShowSeconds after "done"; the pips' transparency is written through setRest | motion leave / settle | sound none | fx none
- HudGui.RoundMarker (+ its Caption, faded as one unit) <- same : the same fade; the countdown keeps counting while faint | motion leave / settle | sound none | fx none
- HudGui.EventChip <- same : the same fade on its own rect | motion leave / settle | sound none | fx none
- PlayerGui.HudGui <- Hud : test hooks RowYieldUnits (written on change) and RowYieldRects (once a second); each unit carries RowYield ("Bubble" / "Card" / "Badge" / "") and RowYieldSpeaker ("Host", "Keeper" or a FolkId) | motion none | sound none | fx none
- FairLife.hudBottom <- R7 : converts each piece's rect by its own ScreenGui's inset; no change on a device, and tools/device-view-v2.luau then holds lines back exactly as a phone does | motion none | sound none | fx none

ISSUES:
- #1 [MEDIUM]: Studio did not render during this run's play session
  Location: Studio c434c83a play session (Client RenderStepped 0 a second, Heartbeat 60, Camera.ViewportSize 1x1)
  Expected: a rendering client. Actual: no rendering, so the bubble chat froze mid-animation and no capture was possible.
  Impact: the engine bubble's drawn size had to come from fresh-eyes frames 03 and 07 instead of a new frame. The playtester's phone frames of the four cases cannot be taken until Studio renders.
  Fix: Game Master (Aiden's studio_ui gate) — Aiden brings the Studio window to the front and leaves it uncovered before roblox-playtester's frames.
- #2 [MEDIUM]: The Studio viewport is too tall for tools/device-view-v2.luau
  Location: Studio c434c83a, Edit viewport 1651 x 1153
  Expected: at most 965 px tall (the script's FieldOfView cap is 120). Actual: 1153 px.
  Impact: no 844x390 phone frames; the window scripts that could fix it are banned while Aiden is at the machine (decision 51).
  Fix: Game Master (studio_ui) — Aiden makes the window shorter, for example maximized on the 1936 x 1048 screen as in report 172 (viewport 1914 x 793).
- #3 [LOW]: The engine bubble's footprint is an estimate
  Location: handoff 3.2 (BubbleMaxWidthPx 330, BubbleWrapPx 258)
  Expected: calibrated on a frame from a rendering phone view. Actual: built from the CoreGui layout (exact) plus frames 03 and 07; the estimate is 10-26 px taller than the drawn bubbles.
  Impact: the row may fade slightly before a bubble actually reaches it, never after.
  Fix: experience-designer (look mode) — compare RowYieldRects against the drawn bubbles in the playtester's frames and tune the two numbers.
- #4 [LOW]: What this fix leaves alone, by design
  Location: frames 05 and 11 (Say hello bubble covers the person), 09 (Roblox menu pill over Rosie's card), 12 and 13 (name tags of people you are not talking to), buglist #15
  Expected: n/a (outside Aiden's pick). Actual: unchanged.
  Impact: small. Names stay under the row unless you are about to talk to that person.
  Fix: luau-scripter + experience-designer in a later drop — place the Say hello bubble beside the person rather than over them.

WAITING ON AIDEN:
- studio_ui: Studio did not render during today's play session. Before the playtester's 4.1.1 phone frames, Aiden brings the Studio window to the front and leaves it uncovered.
- studio_ui: tools/device-view-v2.luau needs the Studio viewport at most 965 px tall; today it is 1651 x 1153. Window scripts are off limits, so Aiden sets the window size (maximized on the 1936 x 1048 screen gave 1914 x 793 in report 172).

Studio after this run:
- Left in Edit, with no Dev* or SeasonClockOffset attribute anywhere.
- DevPlayLock was set for one play session of about 3 minutes, stopped in the same batch as its last probe, and the lock was cleared.
- Nothing was built, saved or published, so there is nothing to mirror from this run.
- The only new repo file is the handoff, `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\179-experience-handoff-drop4-1-1.md` (untracked).

READY FOR REVIEW
