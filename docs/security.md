# VoxelWars: security

A Roblox client runs on the player's machine and can be modified. Anything the client sends may be
false, and any RemoteEvent may be fired at any rate with any arguments. The rules below were given
to every AI agent as standing instructions (`../CLAUDE.md` "CONSTRAINTS", and the shared notes in
`../.claude/agents/luau-notes.md`). The second half of this page shows what review actually found.

Paths under `src/` are in this repository. `agent-reports/` holds the review reports cited.

## 1. Threats

| Threat | Example |
|---|---|
| Forged or flooded remotes | Firing `Crate_Open` a thousand times a second; sending a 1 MB string as a block key |
| Client-claimed outcomes | "I hit that player", "I bought this", "I am standing there" |
| Free currency or items | Being granted Gems without paying; a paid grant applied twice |
| Save corruption or loss | Two servers writing one profile; a format change with no migration |
| Regional policy | Selling paid random items where they are not allowed |
| Unfiltered text between players | Chat or names that bypass Roblox's filter |
| Test code reachable live | A harness function that grants currency |
| Leaked credentials | The Open Cloud key committed or printed |

## 2. Mechanisms

**Server authority.** All state that is saved or scored changes in server services. Bots use the
same server entry points the remotes reach, so the rules are exercised constantly, by bots as well
as by players.

**Rate limiting.** `src/ServerScriptService/Server/RateLimiter.luau`. Each remote has a minimum gap
per player, set in `MetaConfig.luau` (default 0.25 s; `Crate_Open` 0.8 s; `Store_PromptProduct`
2 s). `RateLimiter.Guard` also checks the player is still in the game, the profile has loaded, and
the player is not in a match.

**Input validation.** At the remote edge: type, length and NaN checks (for example
`VoxelService.luau` rejects a non-string key, a key over `Config.Remote.BlockKeyMaxLength`, and a
normal that is not a `Vector3` or is NaN). `RateLimiter.IsId` bounds every string id from a client.
Then the rule runs on server state: reach, line of sight, cooldown, funds.

**Purchases.** `Services/ReceiptService.luau` holds the only `MarketplaceService.ProcessReceipt`
handler in the place. The grant and the ledger entry are written in one `UpdateAsync`, so a retried
receipt never pays twice. An unknown product id returns `NotProcessedYet`. The client only opens
the purchase prompt; nothing is granted when the prompt closes.

**Regional policy.** `Services/PolicyGate.luau` asks PolicyService and fails closed: an error or a
missing answer means "not allowed". `CrateService` checks it before every paid roll. Where paid
random items are restricted, both chests close and a Workshop sells the same items directly.
Odds are shown before a chest is opened.

**Player text.** The game has no free-text channel: no TextBox, no text remote, no trading or
gifting. Kill messages and titles are fixed strings from config. There is therefore no filtering
code, and the standing rule for any future text is TextChatService or `FilterStringAsync` only.

**Saves.** Operation-based writes, one save in flight per session, a session lock. The schema gate
blocks a profile-shape change with no version bump (S2) and a version bump with no migration (S3).
Studio writes to a separate DataStore.

**Test hooks.** Every `_Test` function asserts `Config.IsStudio`. Harnesses live in ServerStorage,
which clients cannot reach, and are loaded only in Studio. The release preflight greps for helper
modules, test attributes and locks before each publish.

**Honest bots.** Every bot name starts `[BOT]`. Bots never use a real user's name and never write
to the DataStore or lifetime stats.

**Secrets.** The Open Cloud key lives in a git-ignored `.secrets/` folder in the private studio
repository and is not in this one. The agents are told never to print, echo, log or commit it. It
is loaded only by `tools/pipeline/foreman.mjs`, whose stage guard
(`tools/pipeline/lib/stage-guard.mjs`) refuses any universe that is not on an allow-list or is not
Private, and exits with code 5. VoxelWars is not on that list: the key never touches this game.
The guard has its own test file (`tools/pipeline/tests/stage-guard.test.mjs`).

**Publishing.** Only Aiden publishes. No agent can; the Studio MCP has no publish tool, and agents
are told not to send Studio shortcuts.

## 3. Automated checks

`node tools/pipeline/foreman.mjs mirror-gate` runs on every round. It blocks on CRITICAL and HIGH,
and it has no force flag.

| Gate | Catches |
|---|---|
| R1 | A server handler no client fires, or a handler that names its remote at run time |
| R2 | A paid reward granted from the client |
| R3 | A handler that accepts client-named values with no visible validation |
| E1 | Purchases prompted with no `ProcessReceipt` handler |
| E2 | A permission flag set to false |
| E3 | `loadstring` |
| E4 | A DataStore call with no `pcall` |
| E5 | No rate limiting on the server's handlers |
| C1 to C3 | Placeholder product ids; a paid item with no product; an asset not on the verified list |
| S0 to S3 | Schema file missing; no version; shape changed with no bump; bump with no migration |
| L1, L2, F1 | Selene errors and warnings; StyLua formatting |

The gates have their own tests (`tools/pipeline/tests/gates.test.mjs`): each must fire on a bad
fixture and stay quiet on a good one.

## 4. What review found

The first build of this game came from a chat session and looked finished. The studio's reviewer
agent read all 27 scripts and found 19 issues, 9 of them HIGH
(`agent-reports/v1/luau-reviewer.md`). The security ones:

| Severity | Finding | Fix |
|---|---|---|
| HIGH | The queue remote had no rate limit, and every Join or Leave broadcast to every player | Rate limit added in fix round 1 |
| HIGH | `SelectSlot` had no rate limit and rebuilt a replicated part on every call | Same round |
| HIGH | Blocks could be broken or placed with no line-of-sight check | Server check added |
| HIGH | `StatsService` saved with one `SetAsync`, no retry, last writer wins across servers | Replaced by operation-based `UpdateAsync` with a session lock |
| MEDIUM | Melee hit through walls | Line-of-sight ray on the server |
| MEDIUM | Murder Mystery pickups trusted `Touched` with no range check | Range check added |

All 19 were fixed the same day and the re-review passed 19 of 19.

Later rounds (`agent-reports/v1/luau-reviewer-hub.md`):

| Severity | Finding | Fix |
|---|---|---|
| HIGH | Overlapping saves could apply an operation twice | One save in flight per session |
| HIGH | `normalize()` could delete items the player owned | Fixed, then pinned by a harness check |
| LOW | The remote-audit gate could not see handlers wired through `Net.Get` | The gate was extended on 2026-11-11 and 11-12. Until then the reviewer audited handlers by hand |

From Release 3, each change got a separate security review alongside correctness and publish
safety. All four security reports ended PASS with LOW findings only
(`agent-reports/v1/r3w1-prep/review-security-r0.md` and the three that follow it):

| Finding | Outcome |
|---|---|
| A crit's airtime is measured from client-owned motion, so a modified client could float and crit without jumping (about 1.2 to 1.3 times damage) | **Not fixed.** An optional hardening was offered and not applied. This is an accepted residual risk of Roblox's network ownership |
| One participant's error aborted the fall-damage tick for every match | Fixed: each sample runs in its own `pcall` |
| `Net.luau` still documented the old payloads of two changed remotes | Fixed |
| A Studio test override was read without its own Studio guard | Fixed |
| A block name was borrowed from the reference game | Renamed |
| A mode description still uses a retired item name | Deferred; still present |

A Murder Mystery leak was found by review, not by a security scan: the lifetime Kills counter rose
live at every kill, which named the murderer. It is now held until the match ends, and check C126
proves it with a control.

## 5. Open risks

- The crit airtime exploit above.
- Two real clients have never fought each other, so client-to-client effects (knockback seen by
  the other player, kill credit) are unproven.
- No live server has run the game with real players. Every reading is from Studio.
- One real pass purchase on the live game has not been made.
- The look of the game leans on a well-known reference. Release 3 set the rule "mechanics only, no
  names, textures, sounds or music"; some earlier look choices were kept by the owner's decision
  after he was told the takedown risk (`project-records/state.json` `decisions[4]`).

## 6. Security of the AI workflow itself

- Agents get the least access their role needs. The architect has no Studio tools. The reviewer is
  read-only.
- Spending, pricing, publishing and questionnaire answers are human gates.
- Desktop control was granted per session and only for named steps; Aiden declined to renew it
  after two slips (`context/memory/aiden-declines-studio-computer-use.md`).
- When a platform safety check stopped an agent that was moving a large module as encoded text,
  the agent's retry in another encoding was also refused. The work stopped and the choice went to
  Aiden. The lesson on file: do not re-encode around a stop
  (`context/memory/studio-large-module-install.md`).
- Browser work in the Roblox Creator Hub was done in Aiden's own Chrome, step by step, with his OK
  for each change.
