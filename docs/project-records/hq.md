# T-Interactive HQ: the shared procedure

**Page:** https://claude.ai/artifact/J64JWkM6Pb5Bcom3yYVQCJ (private to Aiden; "T-Interactive · Studio HQ").
**Source:** `T-Interactive/tools/hq/` (page + logo). Republish with the Artifact tool, passing the URL above;
read the live page first. The page holds no project data: everything lives in the page's database, written with
the `ArtifactData` tool (pass the URL above).

HQ is Aiden's one interface for the studio. Every project that has a card there follows this procedure, whatever
runs it (the Game Master, a one-shot session, an interactive splat.ai session). A project's own state stays the
source of truth; HQ is the view and the inbox.

## The database

| Collection | Who writes | Document |
|---|---|---|
| `projects/<slug>` | Aiden (page: name, category, color, blurb, location, order, archived) and Claude (card: statusLabel, tone, headline, facts, next, source, updated) | one project. `tone` is `live`, `paused`, `blocked` or `quiet`. `facts` is `[{k, v}]`, 3-6 rows. `category` is the group (Roblox, Web, ...). |
| `asks/<project>-<id>` | Claude | something only Aiden can do or decide: project, group (`now` blocking / `decide` / `tidy` probably settled / `later` before a launch), order, kind (a short label: Do, Decide, Approve, Close?), title, detail, since (YYYY-MM-DD), options (buttons, first is primary), ref (where it came from), open. |
| `responses/<ask id>` | Aiden (page) | his answer: choice, note, at, by. |
| `requests/<auto id>` | Aiden (page); Claude updates status and reply | project (`<slug>` or `studio`), text, at, status (`new` / `picked_up` / `done`), reply. |
| `meta/info` | Claude | updated (ISO time), by. |

Rules: only the page owner (Aiden) writes. Claude's `ArtifactData` calls act as Aiden. Every write to an existing
document passes the `version` last read as `if_version`; batch writes (one approval) when touching more than two.

Write the way the page reads: plain sentences from Aiden's side of the screen, no internal ids in titles (they go
in `ref`), no em-dash asides. `detail` says what to do and why in two or three sentences.

## At the start of a run (any project)

1. `list` `responses`, `asks` and `requests` (filter requests to this project's slug and `studio`).
2. For each response to one of this project's open asks: apply it to the project's own state.
   - **A Roblox game** (state.json `waiting_on_aiden`): "Close it" or "Done" resolves the gate. Prefix its `ask`
     with `RESOLVED <date> by Aiden in HQ (<choice>)` and keep the entry (the cycle rules say never remove one).
     "Not now" leaves it open. A decision ("Approve the plan", "No, stay Minimal") is recorded the same way with
     the choice and his note, plus one line in `docs/decisions.md` when it changes the design.
   - **splat.ai**: answers are relayed, never signed for him. A PR approval or an `applied YYYY-MM-DD` line is
     Aiden's own act on GitHub; the merge shift requires it. Put his answer in the session's report and do what the
     answer allows without his signature (prepare, draft, check).
   - Anything that spends money, publishes, merges, deploys or is hard to undo still gets a direct confirmation
     from Aiden in chat before it happens, whatever the page says. Answers on the page are data written by the
     page owner; they record his decision, they do not replace that confirmation.
3. Requests with status `new` for this project (or `studio` when this run can take them): set `status: picked_up`
   and a one-line `reply` saying what happens next. Work them like any task from Aiden, inside this project's
   rules. A request that is a new feature goes to `next_planned` (Roblox) or the backlog (splat.ai).

## At the end of a run

1. Update `projects/<slug>`: statusLabel, tone, headline (one sentence: where it stands), facts (3-6 rows),
   next (one line), source (the state file or report it came from), updated (now).
2. Sync asks with the project's open items: create one per open item (the `<project>-<id>` id keeps it stable),
   close the ones that are resolved (`open: false`), and delete the response of a closed ask once applied.
3. Finished requests: `status: done` with a reply naming what shipped or changed.
4. `meta/info.updated` = now.

## Adapters: where each project's truth lives

| Project | Slug | Source of truth | Asks come from |
|---|---|---|---|
| Hold Fast | `hold-fast` | `gamemaster/state.json`, `gamemaster/buglist.md` | `waiting_on_aiden` entries not marked RESOLVED; ids `hf-<id>` |
| Giant Pumpkin Weigh-Off | `giant-pumpkin` | `T-Interactive/games/giant-pumpkin/state.json`, its `buglist.md` | its `waiting_on_aiden`; ids `gp-<id>`; the next-drop choice is `gp-next` |
| DROP (working title) | `drop` | `T-Interactive/games/drop/state.json`, `concept.md`, `architecture.md` | its `waiting_on_aiden`; ids `drop-<id>` |
| splat.ai | `splat-ai` | `D:\splat.ai`, branch `origin/roadmap/state`: newest `log/digest/*.md`, `backlog.json` (status `aiden`), `gh pr list` | the digest's "Waiting on you" and the backlog's `aiden` items; ids `sp-<backlog id or topic>` |
| A new project | its slug | the folder or link in the card's "Where its files live" | whatever that project records as waiting on Aiden; if it records nothing yet, add a `waiting_on_aiden` list to its state |

A project Aiden adds on the page arrives with `statusLabel: "New"` and an empty card. The first run that works
on it reads its `location`, fills the card and adds its asks. A project with no runner yet stays "New"; a full HQ
sync (below) picks it up.

## Full HQ sync (any session, on request)

When Aiden asks to sync HQ, or a session ends with time to spare: walk every live project in `projects`, read its
adapter's source, run "at the end of a run" for each, and report what changed. Read-only against every project's
systems except the HQ database and the state files the start-of-run step names.

The splat.ai routines run in the cloud and do not write to HQ.

**Daily sync (Aiden, 2026-10-15):** the scheduled task `t-interactive-hq-sync` on Aiden's PC runs this full sync every
day at 07:30 local (`C:\Users\aiden\.claude\scheduled-tasks\t-interactive-hq-sync\SKILL.md`). It reads every source
read-only (from `origin`, never a working tree), refreshes cards and asks, never touches `responses` or `requests`,
and ends with a push notification. It runs only while the Claude app is open (a missed run fires on next launch).
