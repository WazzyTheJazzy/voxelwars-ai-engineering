=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox since 21 Oct), Drop 4.1.3 "The fair's people", code review 1, re-check 202b
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/202b-luau-reviewer-recheck.md
Architecture: as in 202 (reports/v2/200's H1-H11 and the KIT, 201, GM decisions 43-45), plus review 202's #1 and #2, report 201b and GM decision 47
Task: re-check review 202's two fixes as applied (201b, mirror at d8dcbd3), and the GM's removal of Bubble.Buttons.TalkButton.
Scope: FOCUSED. Two scripts changed: FairClient and FolkTalk.
- I compared each byte for byte with my 202 scratch build, and read every changed region with its callers.
- I checked 9 integration points:
  - every reader of ActionBubble's per-frame state;
  - every render step that moves the camera or the people;
  - FolkTalk's other users of `_offerSpeaker`;
  - ActionBubble.init's `need` list against the Buttons now in Studio.
- Out of scope: ActionBubble, FairLife, FairFolk, Balance and Content, all byte-identical to ea122fa.
Completeness: `git diff ea122fa d8dcbd3` touches only FairClient, FolkTalk and the manifest. Every hunk was read, and the identities match in Studio and in the mirror.
Play session: none. I made Edit reads only; DevPlayLock was unset.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (53 scripts, 0 findings, blocking 0; reports/v2/gate-d413-fix1.json)

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchase path was touched. The only grant site is still ProcessReceipt at MonetizationService:385.
- ProcessReceipt count: 1, unchanged.
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none. No TextBox and no new words; the change is ordering and one hold rule.
- Client-supplied amount/reward/position/outcome: none. No remote was touched, and the change is client presentation only.

VERIFIED CORRECT:
- **The applied code is my fix:**
  - **Identities.** Studio (Edit read) and the mirror at d8dcbd3 agree:

    | Script | Bytes | Lines | djb2 |
    |---|---|---|---|
    | FairClient | 15,268 | 390 | 3647608799 |
    | FolkTalk | 44,228 | 1,162 | 246938840 |

  - **The scratch build.** `cmp` finds both mirror files byte-identical to my 202 scratch build (the five blocks applied to ea122fa).
  - **The diff** is exactly the five blocks:
    - FairClient: the two header comments and renderSteps, with ActionBubble after FairFolk and before FolkTalk.
    - FolkTalk: the header and offer(), which holds while `best == _current` and calls noteAnswered when Say hello showed for that person last frame.
  - **The other five scripts** are byte-identical to ea122fa:

    | Script | Bytes | djb2 |
    |---|---|---|
    | ActionBubble | 57,082 | 174307115 |
    | FairLife | 55,649 | 1465711261 |
    | FairFolk | 69,288 | 53466083 |
    | Balance | 31,884 | 493771945 |
    | Content | 81,978 | 1564408059 |

- **#1's interactions (the render order):**
  - Only FolkTalk reads ActionBubble's per-frame state (focusedOffer and helloRect), in FolkTalk.onRender and in Hud.onRender's yield. Both still run after the bubble.
  - Every step that moves the camera (Trail, PatchView, WeighIn) or the people (FairLife, FairFolk) now runs before the bubble. The Talk offer, TagHello's dock and its `others`, and FolkTalk.onRender's step-aside therefore all read the same post-move frame.
  - The Heartbeat fallback runs the same list.
  - Every comment still holds: FolkTalk's "after FairFolk, before Hud" (:53, :1017) and FairClient's notes (:8-10, :25, :26-28, :333-334, :372).
- **#2's interactions (the hold while the nearest person speaks):**
  - **The test is exact.** `_current` and `best` are both Speakers taken from `_speakers`.
  - **The order of checks is kept.** The cooldown and requested-line early-out still come first.
  - **The hold always ends.** close() clears `_current`, whether on its own timer or through onSecond's reach check.
  - **noteAnswered runs once, on the line's first frame:**
    - Inside ActionBubble.onRender's chooseFocus, focusedOffer() still reports last frame's focus; the reorder does not change the order inside onRender.
    - So it fires only when Say hello was showing for that person.
    - From the next frame on, `_offerSpeaker` is nil, so it does not fire again.
  - **During the hold:**
    - `_offerSpeaker` is nil, so badgeFootprint and protectTarget step back. The line's own protection (H8 b) and the card footprint cover the speaker.
    - The TalkPrompt is off because nothing has the focus, so E does nothing.
    - A world tap still reaches talkTo and gives a wave, as any tap during a line did before.
  - **After the line:** the fresh show is quiet for the noted prompt (KIT 9's silent return). A show for anyone else plays UiTap first and clears the note.
- **The TalkButton removal:**
  - Studio's Bubble.Buttons now holds Boost, Face, FindSeeds, NewPlot, Plant, Stall, Tend, Treat, Water and Weigh, plus its UIListLayout. That is every button ActionBubble.init `need`s (LABEL_COPY's nine and TendButton) and every one bindButtons wires.
  - MODE_BUTTONS.Talk is empty, and no script names TalkButton (grep: 0).
  - TagHello and HelloFloat are present.
  - 201b's two boots counted 27 modules, with no game-script warning.
- **Conventions:**
  - --!strict is line 1 of both files.
  - No new line is over 100 columns.
  - StyLua 2.5.2 --check and Selene 0.29.0 with the game's configs were clean on my scratch build, which these files equal.
- **Not confirmed (play):** for roblox-playtester or computer-player once Studio's viewport draws; 201b's probes are ready.
  - **#1:** while a stroller crosses the view, TagHello's centre stays within 1 px of the Right, Left or Top candidate computed from that frame's head. Before the fix it was about 3-6 px.
  - **#2:** past TutorialStep 3, approach board:
    - Say hello leaves when his own line starts;
    - the line reads clear;
    - Say hello comes back with no UiTap when the line closes.

    To reach this: DevSeedJson {"tutorialStep":5}, then wait out the 60 s quiet start.
  - **Review 202's other play items:**
    - the line's protection (b);
    - the Top dock;
    - the 844x390 touch zones;
    - the world tap's silent return;
    - the float for a badged person beyond 50 studs;
    - Marmalade once she is seated (she is still absent).
  - **Script Analysis** (strict) of the seven scripts in Studio.

WAITING ON AIDEN:
- None new. 201b's studio_ui ask (restore the Studio window so its play viewport draws) stands with the GM.

FIX ORDER: n/a. D17's E1 rows following the new identities is the GM's (201b #2).

VERDICT: PASS
