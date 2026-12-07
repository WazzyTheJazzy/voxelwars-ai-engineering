# Scheduled task: t-interactive-hq-sync

A standing prompt the app ran on a schedule, with nobody typing. It ran 44 times between 2026-10-15 and 2026-12-06; the text was the same on every run. It keeps the studio's HQ page in step with each game's state file and picks up my answers from it.

**Runs (UTC):** 2026-10-15 23:11; 2026-10-16 11:37; 2026-10-17 11:31; 2026-10-18 11:36; 2026-10-19 11:58; 2026-10-20 14:57; 2026-10-27 16:05; 2026-10-28 19:12; 2026-10-29 11:36; 2026-10-30 11:36; 2026-10-31 11:37; 2026-11-01 12:36; 2026-11-02 16:19; 2026-11-03 18:12; 2026-11-05 13:49; 2026-11-06 19:05; 2026-11-07 12:40; 2026-11-08 12:36; 2026-11-09 12:36; 2026-11-10 12:36; 2026-11-11 12:36; 2026-11-12 12:36; 2026-11-13 12:36; 2026-11-15 12:37; 2026-11-16 12:36; 2026-11-17 15:19; 2026-11-18 16:08; 2026-11-19 12:36; 2026-11-20 12:36; 2026-11-21 12:37; 2026-11-22 15:08; 2026-11-23 12:37; 2026-11-24 12:36; 2026-11-25 12:36; 2026-11-26 12:36; 2026-11-27 12:37; 2026-11-28 12:37; 2026-11-29 12:36; 2026-11-30 12:36; 2026-12-01 12:36; 2026-12-02 12:37; 2026-12-03 15:43; 2026-12-04 12:36; 2026-12-06 15:07

## The prompt

```text
This is an automated run of a scheduled task. The user is not present to answer questions. For implementation details, execute autonomously without asking clarifying questions — make reasonable choices and note them in your output. "write" actions (e.g. MCP tools that send, post, create, update, or delete), only take them if the task file asks for that specific action. When in doubt, producing a report of what you found is the correct output.

Run the daily sync of T-Interactive HQ, Aiden's single page for everything his projects need from him.

HQ page: https://claude.ai/artifact/J64JWkM6Pb5Bcom3yYVQCJ
Its data lives in the page's database. Read and write it with the `ArtifactData` tool (load it with ToolSearch "select:ArtifactData" if it is deferred), always passing that URL. Do not republish the page itself.

The full procedure, the database schema and the per-project adapters are in
C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\hq.md (read `git -C "C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox" show origin/master:T-Interactive/docs/hq.md` after a fetch, so you get the pushed version). Read it completely first. This run does only its "Full HQ sync" part: refresh cards and asks. It does NOT apply Aiden's answers to project state and does NOT work his requests; each project's own runs do that.

This is an UNATTENDED run. Do not call the Workflow tool and do not spawn subagents: a permission dialog cannot be answered here. Do every step yourself, in order. If a step is refused, skip it, note "not run" in your final notification, and continue. If an ArtifactData write is refused, stop writing to HQ and say so in the notification.

Steps:

1. Fetch sources without touching any working tree (another session may be working in it):
   - `git -C "C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox" fetch -q origin`, then read files with `git show origin/master:<path>`: `gamemaster/state.json`, `gamemaster/buglist.md`, `T-Interactive/games/giant-pumpkin/state.json`, `T-Interactive/games/giant-pumpkin/buglist.md`, and `git log --oneline -5 origin/master`.
   - `cd /d/splat.ai && git fetch -q origin roadmap/state main`, then `git ls-tree --name-only origin/roadmap/state log/digest/` and `git show` the newest digest, `git show origin/roadmap/state:backlog.json` (items with status `aiden`), and `gh pr list --state open --json number,title,createdAt` in D:\splat.ai.
   Read only. Never write, commit, push, merge, approve, deploy or call AWS for any project.

2. Read HQ: `list` the collections `projects`, `asks`, `responses`, `requests` and `get` `meta/info`. Skip projects with `archived: true`.

3. For each live project, update its card with `update` (pin `if_version` to the version you read) and ONLY these fields: statusLabel, tone (live | paused | blocked | quiet), headline (one plain sentence: where it stands), facts (3 to 6 rows of {k, v}), next (one line), source (the file or report you used), updated (the time of that source's latest change, ISO). Never write name, category, color, blurb, location, order or archived: those are Aiden's.
   - Hold Fast (`hold-fast`): gamemaster/state.json (game_status, last_action, last_cycle, stats.last_stage, next_planned) and buglist counts by severity.
   - Giant Pumpkin Weigh-Off (`giant-pumpkin`): its state.json (status, v2 drop records, next_planned) and buglist counts.
   - splat.ai (`splat-ai`): the newest digest (production commit vs main, open PRs and how many need Aiden, 7-day signups/jobs, AWS spend, alarms, queue). If the newest digest is more than 2 days old, say so in the headline.
   - Any other project (Aiden added it on the page): read its `location`. If it is a local folder, look for a state file, README or git log there and fill the card from what you find. If you find nothing usable, set statusLabel "New", tone "quiet", and headline "Claude found no state file at <location> yet. Tell the studio how this project is tracked." Do not create files in it.

4. Sync asks (one document per thing only Aiden can do or decide), using hq.md's id scheme and writing style:
   - Hold Fast: every `waiting_on_aiden` entry whose ask does not start with "RESOLVED" is an open ask `hf-<id>`. Giant Pumpkin: every waiting entry in its state.json (top-level `waiting_on_aiden` and any `v2.*.waiting` list) not starting with "RESOLVED", plus next_planned items that say they are Aiden's call; ids `gp-<id>` or `gp-<short stable slug>`. splat.ai: the digest's "Waiting on you" items and backlog `aiden` items; ids `sp-<backlog id or short topic>`.
   - Create an ask only when no existing ask (open or closed) has the same id or the same `ref`. Write title, detail (2-3 plain sentences: what to do and why), kind, group (now = something is blocked on it; decide; tidy = looks already done; later = only before a launch), since, options (first is the main answer), ref (the exact source, e.g. "Hold Fast gate #42").
   - When a source item is resolved or gone, set that ask's `open: false`.
   - Leave existing open asks alone unless a fact in them changed (an age, a count, a version): then update only `detail`.
   - Never write, change or delete anything in `responses` or `requests`. An ask that has a response stays open until its project's run applies it.

5. `update` `meta/info` with `updated` = now (ISO with offset) and `by` = "daily HQ sync".

6. Finish with a PushNotification of at most two short sentences: how many asks are open and unanswered (and how many are new today, by project), plus the single most important change, or "HQ is current; nothing new" when nothing changed. Mention any step that did not run.

Be terse and never invent a number: a value you could not read is left as it was, not guessed.
```
