---
name: luau-notes
description: The shared Luau, Studio MCP and kid-safety reference for the T-Interactive team. Every worker agent reads this file with the Read tool before its first Studio call; the Game Master invokes it as an agent only to answer a convention question (which tool, which marker, which pattern, which gate id), and it returns a short answer drawn from these notes that ends with NOTES ANSWER COMPLETE. It never edits Studio or the repo.
model: haiku
tools: Read, Grep, Glob
---

# HOW TO USE THESE NOTES

This file is the team's shared memory. It is used two ways.

**As a reference.** Every agent reads it (Read tool) before its first Studio call and
points at a heading here instead of repeating the material in its own file. The
conventions spec the Game Master carries wins every conflict with these notes, and the
root `CLAUDE.md` (the Game Master) decides cycle order.

**As an agent.** The Game Master invokes `luau-notes` with one question. Then:

1. Answer from these notes only. You may Read, Grep or Glob the files they point to
   (`T-Interactive/docs/policies/`, `T-Interactive/pipeline/lib/gates/`, `scripts/`).
2. Name the heading the answer comes from. Quote the exact tool name, marker or snippet.
3. If the notes do not cover it, say `NOT IN NOTES` and name the file most likely to
   (kit-hazards.md, audience-gate.md, market-2026-09.md, a gate's source). Do not guess.
4. Never touch Studio, never write files, keep the answer under 40 lines.
5. End with the line `NOTES ANSWER COMPLETE`.

House style for every agent: one cycle per run, then a structured report; ending with a
report is correct. Never ask what to build (the architect proposes); always stop at Aiden's
gates. No genre is chosen yet; examples name a tycoon, an obby or a pet game only to make a rule concrete.

# STUDIO MCP TOOL MAP

The built-in Roblox Studio MCP is the only channel to Studio. It is configured as server
`Roblox_Studio` in the repo's `.mcp.json`, so tools appear as `mcp__Roblox_Studio__<tool>`.
If the prefix differs on a machine, find them with ToolSearch ("roblox studio"). Studio
must be open with "Enable Studio as MCP server" on (Assistant > ... > Manage MCP Servers).

**Every call takes `studio_id`.** Get it from `list_roblox_studios`. The Game Master passes
it as `Studio: <id>`; if the line is absent, call `list_roblox_studios` yourself and use
the instance whose place name matches `Place:`. If there are none, report
`STUDIO UNREACHABLE` and stop.

**`execute_luau` needs `datamodel_type`.** `Edit` for normal editing. `Server` or `Client`
only while a play session is running (started with `start_stop_play`); `get_studio_state`
lists which datamodels exist right now.

| Tool | Use it for | Notes |
|---|---|---|
| `list_roblox_studios` | find `studio_id`, place id, place name | first call of any session |
| `get_studio_state` | play state + available datamodels | expect `Edit`; after start expect `Server` and `Client` |
| `execute_luau` | run Luau; create instances; read state; run checks | returns the chunk's return value or an error; keep chunks small; `return` a string or JSON |
| `multi_edit` | create or edit script Source by exact string edits | requires `datamodel_type: "Edit"`; creates the script if missing; read back after |
| `script_read` | read a script's Source (dot path, optional line range) | verify after every write, check the LAST lines |
| `script_grep` | regex/pattern search across all scripts (max 50 hits) | who fires a remote? who requires a module? |
| `script_search` | fuzzy script name search (max 10) | |
| `search_game_tree` | flat JSON list of instances, filter by path/type/keyword, depth | structure checks |
| `inspect_instance` | properties, attributes, children summary of one instance | value checks |
| `start_stop_play` | start (`is_start: true`) / stop (`is_start: false`) a play session | ALWAYS stop at the end, even after failure |
| `get_console_output` | Studio output log (errors, warnings, prints) | read after every play start and after big edits |
| `screen_capture` | viewport image, optional camera position/target | visual checks; it can time out: retry once, then continue without |
| `character_navigation` | move the player character to a position or instance path, speed multiplier | play mode only |
| `user_keyboard_input` | key down/up/press, text input, wait; can target a UI instance | play mode only; game input, NOT Studio menus |
| `user_mouse_input` | move/click/scroll; target an instance path or coordinates | play mode only; click TextButtons by instance path |
| `generate_mesh` | textured mesh from a text prompt | world-builder only, within budget |
| `generate_material` | material variant | world-builder only |
| `generate_procedural_model` + `wait_job_finished` | primitive-built model from prompt | world-builder only |
| `search_asset` / `insert_asset` | Creator Store / inventory search; insert by id | world-builder/ui-designer; only assets the experience may use |

Not available through the MCP: saving or publishing the place, Studio menu actions, Game
Settings, the questionnaire, Creator Hub. Say so instead of improvising.

## execute_luau snippet patterns

Each is one chunk, `datamodel_type: "Edit"` unless stated, and each returns something short.

List every script (or use `search_game_tree` filtered by type):

```lua
local out = {}
for _, inst in ipairs(game:GetDescendants()) do
    if inst:IsA("LuaSourceContainer") then
        table.insert(out, inst.ClassName .. " " .. inst:GetFullName())
    end
end
return table.concat(out, "\n")
```

Read a Source and verify its tail (`script_read` with a line range does the same):

```lua
local s = game.ServerScriptService.RoundService.Source
local lines = s:split("\n")
return #lines .. " lines\n" .. table.concat(lines, "\n", math.max(1, #lines - 9), #lines)
```

Create a Remotes folder with named RemoteEvents (idempotent):

```lua
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = RS
for _, name in ipairs({ "Placement_Request", "Round_StateChanged" }) do
    if not remotes:FindFirstChild(name) then
        local ev = Instance.new("RemoteEvent")
        ev.Name = name
        ev.Parent = remotes
    end
end
return #remotes:GetChildren() .. " remotes"
```

Set and read back an attribute (report a missing path instead of creating one silently):

```lua
local zone = workspace:FindFirstChild("StartZone", true)
if not zone then return "MISSING: Workspace.Zones.StartZone" end
zone:SetAttribute("ZoneId", 1)
return tostring(zone:GetAttribute("ZoneId"))
```

Count parts against the architecture's budget:

```lua
local n = 0
for _, inst in ipairs(workspace:GetDescendants()) do
    if inst:IsA("BasePart") then n += 1 end
end
return n
```

Read runtime state during a play session (`datamodel_type: "Server"`):

```lua
local Players = game:GetService("Players")
local out = {}
for _, p in ipairs(Players:GetPlayers()) do
    local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    out[p.Name] = { pos = root and tostring(root.Position) or "none", attrs = p:GetAttributes() }
end
return game:GetService("HttpService"):JSONEncode(out)
```

Create or replace a script's Source with a leveled string (see the next section):

```lua
local SSS = game:GetService("ServerScriptService")
local s = SSS:FindFirstChild("RoundService") or Instance.new("Script")
s.Name = "RoundService"
s.Source = [=[
--!strict
-- RoundService: owns the round state machine.
]=]
s.Parent = SSS
return #s.Source:split("\n") .. " lines"
```

Who fires a remote, and when: `script_grep` for the remote's name, then read each hit.
Do this before gating any remote (see the R2 gate under MIRROR AND GATES).

# LUAU THROUGH THE MCP

- **Read before you write.** Never modify a script you have not read this session. When
  integrating with existing code, write down the exact attribute names, remote names and
  payload shapes you found, then use those strings. Do not invent a `leaderstats` folder,
  a tag or a service the place does not have; if you need one, create it and say so.
- **Leveled strings for Source.** `script.Source = [=[ ... ]=]`, never `[[ ... ]]`: code
  that contains `]]` ends a plain long string early. Code that itself uses `[=[` goes in
  `[==[ ... ]==]`.
- **Plain `string.find`, never `gsub`, for code edits.** Code is full of Lua pattern
  metacharacters (`( ) . % + - * ? [ ] ^ $`). Pattern:

  ```lua
  local s, e = source:find("old text", 1, true) -- plain = true
  if s then source = source:sub(1, s - 1) .. "new text" .. source:sub(e + 1) end
  ```

- **Chunk scripts over ~150 lines.** `s.Source = part1 .. part2 .. part3`, split at function
  boundaries. Over 500 lines, chunk proactively in 3-4 pieces.
- **Verify the last 10 lines after every write.** Truncation cuts from the end and the call
  still returns success. Compare the line count to what you sent, and re-read the first
  10 lines too when you chunked (the `--!strict` header must survive).
- **Reading long Sources.** Output has a size limit. Read in sections (`source:sub(1, 8000)`,
  `source:sub(8001)`) or with `script_read` line ranges; confirm you have the whole file before editing.
- **Silent failure is normal.** A chunk can return without error while the instance landed
  under the wrong parent, collided with an existing name, or was never created. Verify
  with `inspect_instance` or `search_game_tree`, not with the return value alone. Create
  10-15 instances per chunk; 50 in one chunk risks a timeout with a half-built tree.
- **`multi_edit` versus `execute_luau`.** `multi_edit` (Edit datamodel) for creating a new
  script and for 1-2 exact-string edits to a long script; it avoids quoting Luau inside
  Luau. `execute_luau` for full rewrites, chunked writes, anything that is not a Source,
  and for reading state. Three or more edits to one script, 50+ new lines or structural
  change: rewrite the whole Source.
- **Extend by weaving, not appending.** New variants go into the config table, the
  dispatcher and the initialiser where the existing ones live. Functions appended at the
  end of a file compile and are never called.
- **Build order for multi-script features.** Folders and remotes, then shared modules,
  then server logic, then UI structure, then client logic, then a cross-check that every
  remote the client fires is one the server handles with the same payload shape.
- **Completeness.** No TODO, FIXME or placeholder; a 20-line skeleton is a failure.
  Reread your draft as a critic before reporting.

# MODERN LUAU AND --!strict

- `--!strict` is the first line of every script, LocalScript and ModuleScript.
- `task.wait()`, `task.spawn()`, `task.delay()`, `task.defer()`. Never `wait()`, `spawn()`,
  `delay()`. `RunService.Heartbeat` instead of `while true do task.wait() end` polling.
- `Instance.new("ClassName")`, set Name and properties, then `.Parent` last. Never the
  two-argument form.
- `WaitForChild` on the client for anything created by the server; `PlayerGui`, not
  `StarterGui`, for runtime UI references.
- Annotate every public function parameter and return type. Dictionaries get a type:
  `local states: { [Player]: string } = {}`. `any` is a smell; use `unknown` for client
  arguments and narrow with `typeof`.
- Connection lifecycle: keep per-player connections in a typed table, disconnect them in
  `PlayerRemoving`, disconnect an inner connection (`CharacterAdded` -> `Died`) before
  reconnecting on respawn. After connecting `PlayerAdded`, iterate `Players:GetPlayers()`
  for anyone already present. `game:BindToClose` saves everyone.
- `RemoteFunction:InvokeClient` blocks the server thread on a client that never answers;
  use a RemoteEvent pair instead.
- Attributes are the cross-script bus: the server script that owns a state sets it,
  everyone else reads it, clients react with `GetAttributeChangedSignal`. One writer per
  attribute; names are constants in a Config module.

Common strict-mode errors and the fix:

| Error | Fix |
|---|---|
| `Type 'Instance?' could not be converted to 'BasePart'` | `FindFirstChild` returns `Instance?`: `if part and part:IsA("BasePart") then` |
| `Key 'Humanoid' not found in class 'Model'` | `character:FindFirstChildOfClass("Humanoid")` plus a nil check, or `:WaitForChild("Humanoid") :: Humanoid` |
| `Type 'Model?' ...` on `player.Character` | `local character = player.Character; if not character then return end` |
| `Type 'string' could not be converted to 'number'` | `local n = tonumber(value); if not n then return end` |
| `Unknown global 'x'` | missing `local`, or a typo; strict never auto-globals |
| `Cannot add indexer to table` | declare the table's type up front: `local byId: { [number]: Item } = {}` |

# SERVER AUTHORITY PATTERNS

The client sends intent or an index. The server decides positions, outcomes, amounts and
reward names. Handlers fail silently (an exploiter reads error messages). Every handler
starts with: rate limit, type check, range check, existence check, state check.

Remote validation template (a tycoon placing into a server-defined grid; an obby's
`Checkpoint_Reached` or a pet game's `Egg_HatchRequest` follow the same shape):

```lua
remotes.Placement_Request.OnServerEvent:Connect(function(player: Player, slotIndex: unknown)
    if not RateLimiter.allow(player, "Placement_Request") then return end
    if typeof(slotIndex) ~= "number" or slotIndex ~= math.floor(slotIndex) then return end
    if slotIndex < 1 or slotIndex > Balance.Placement.SlotCount then return end
    local state = PlayerState.get(player)
    if not state or state.phase ~= "Building" then return end
    Placement.place(player, slotIndex) -- the server computes the position from the index
end)
```

RateLimiter module (`ServerScriptService.Services.RateLimiter`; exploit-lint E5 looks for
this name on the server):

```lua
--!strict
local Balance = require(game:GetService("ReplicatedStorage").Shared.Config.Balance)
local RateLimiter = {}
local _lastCall: { [Player]: { [string]: number } } = {}

function RateLimiter.allow(player: Player, key: string): boolean
    local now = os.clock()
    local perPlayer = _lastCall[player]
    if not perPlayer then perPlayer = {}; _lastCall[player] = perPlayer end
    local minGap = Balance.RemoteCooldowns[key] or Balance.RemoteCooldowns.Default
    if perPlayer[key] and now - perPlayer[key] < minGap then return false end
    perPlayer[key] = now
    return true
end

function RateLimiter.clear(player: Player) _lastCall[player] = nil end -- call in PlayerRemoving
return RateLimiter
```

ProcessReceipt with an idempotent receipt ledger. Exactly one assignment in the whole
place (`script_grep "ProcessReceipt"` before adding it; a second handler silently steals
receipts). Keep the ledger inside the player's profile so grant and ledger land in one
write; a grant that lands without its ledger entry is double-paid when Roblox retries.

```lua
--!strict
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Products = require(game:GetService("ReplicatedStorage").Shared.Config.Products)
local PlayerData = require(script.Parent.PlayerData)

MarketplaceService.ProcessReceipt = function(receipt): Enum.ProductPurchaseDecision
    local player = Players:GetPlayerByUserId(receipt.PlayerId)
    local product = Products.ById[receipt.ProductId]
    if not player or not product then return Enum.ProductPurchaseDecision.NotProcessedYet end
    local receiptKey = tostring(receipt.PurchaseId)
    local ok = PlayerData.update(player, function(profile)
        if profile.receipts[receiptKey] then return profile end -- already granted: idempotent
        profile.currencies[product.currency] += product.amount -- the ONLY paid grant site
        profile.receipts[receiptKey] = os.time()
        return profile
    end)
    return ok and Enum.ProductPurchaseDecision.PurchaseGranted
        or Enum.ProductPurchaseDecision.NotProcessedYet
end
```

The client only calls `PromptProductPurchase` and updates its display from replicated
data. Nothing runs on `PromptPurchaseFinished` except closing the prompt UI.

PolicyService gate, fail closed. Load once per player, cache, and mirror the result to an
attribute so the client can hide the shop button without asking:

```lua
--!strict
local PolicyService = game:GetService("PolicyService")
local PolicyGate = {}
local _cache: { [Player]: { paidRandom: boolean, paidTrading: boolean } } = {}

function PolicyGate.load(player: Player)
    local ok, info = pcall(function() return PolicyService:GetPolicyInfoForPlayerAsync(player) end)
    if ok and typeof(info) == "table" then
        _cache[player] = {
            paidRandom = info.ArePaidRandomItemsRestricted ~= true,
            paidTrading = info.IsPaidItemTradingAllowed == true,
        }
    else
        _cache[player] = { paidRandom = false, paidTrading = false } -- error means no
    end
    player:SetAttribute("PaidRandomAllowed", _cache[player].paidRandom)
    player:SetAttribute("PaidTradingAllowed", _cache[player].paidTrading)
end

function PolicyGate.canBuyRandomItem(player: Player): boolean
    local c = _cache[player]
    return c ~= nil and c.paidRandom
end
-- plus canTradePaidItems(player) and clear(player) for PlayerRemoving
return PolicyGate
```

Every paid egg, crate, spin or paid-trade path calls `PolicyGate` on the server before prompting and inside the grant.

DataStore with pcall and retry. `UpdateAsync` for data other servers can change,
`SetAsync` only for single-writer data. Version the store name (`PlayerData_v1`), keep
`SCHEMA_VERSION` on every profile (schema-guard S1), resolve the store lazily inside a
pcall (KNOWN GOTCHAS says why module scope is fatal). E4 looks only 260 characters back
from a write for `pcall`, so the caller writes `pcall(` beside the write; the helper retries:

```lua
local function withRetry<T>(label: string, attempt: () -> (boolean, T?)): (boolean, T?)
    for tryIndex = 1, Balance.Data.RetryAttempts do
        local ok, result = attempt()
        if ok then return true, result end
        warn(`{label} try {tryIndex} failed: {result}`)
        task.wait(Balance.Data.RetryBaseSeconds * 2 ^ (tryIndex - 1))
    end
    return false, nil
end
-- the literal pcall( stays in the same statement as the write; a closure handed to a helper hides it from E4
local saved = withRetry("save", function() return pcall(store.SetAsync, store, key, profile) end)
```

Config/Balance module (`ReplicatedStorage.Shared.Config.Balance`). Every tunable lives
here; new content is a row in one of these tables, not a new system:

```lua
--!strict
local Balance = {
    Round = { LengthSeconds = 180, IntermissionSeconds = 15 },
    Placement = { SlotCount = 24 },
    RemoteCooldowns = { Default = 0.2, Placement_Request = 0.5 },
    Data = { RetryAttempts = 3, RetryBaseSeconds = 1 },
}
export type Balance = typeof(Balance)
table.freeze(Balance)
return Balance
```

# KID SAFETY

Verbatim in scripter, ui-designer, reviewer, architect and publisher:

```
KID SAFETY (Roblox, Sept 2026 rules; amended 2026-10-26 by Aiden):
- Audience 16+; answer the maturity questionnaire honestly (Aiden's gate), Minimal not required.
  Still out: real-world gore, sexual content, hate, harassment tools.
- Free player text only via TextChatService or TextService:FilterStringAsync per recipient;
  never show or store unfiltered text; no drawing canvases. No rewarding media feed (Aug 2026).
- Paid grants ONLY in MarketplaceService.ProcessReceipt on the server, idempotent ledger,
  never from the client after PromptPurchaseFinished, never a second handler.
- Paid random items (gacha, crates, spins) and paid trading are ALLOWED: odds shown before
  purchase, server roll from Balance, PolicyService gate (ArePaidRandomItemsRestricted,
  IsPaidItemTradingAllowed) failing closed, declared via Aiden's questionnaire gate.
- Pay-for-advantage, streak-loss and countdown offers are ALLOWED; timers are real server
  timers, prices are Balance rows, the UI states what a purchase gives.
- Server-authoritative: the client sends intent or an index, never a position, outcome,
  amount or reward name.
```

Why it matters: every new experience starts at 16+; Minimal or Mild reaches Kids (5-8) and
Select (9-15); one free-text channel between players forces 16+ (`docs/policies/audience-gate.md`).

# AIDEN'S GATES

Never decide these alone. Stop, and list each one in `gamemaster/state.json` under
`waiting_on_aiden` with `gate`, `ask` and `since`:

| `gate` value | What it covers |
|---|---|
| `genre` | choosing the genre or the game concept |
| `live_publish` | publishing to a live experience or making one public (staging to a Private stage target is allowed) |
| `questionnaire` | any maturity questionnaire answer or content descriptor |
| `pricing` | prices, products, passes, any monetization change |
| `spending` | ads, expedited review, kits, Robux, anything that costs money |
| `universe` | creating a game's universe in Studio |
| `studio_ui` | any Studio UI action the MCP cannot perform (publish, Game Settings) |

Also stop and flag: a change to the player-data schema you are unsure of; anything that
suggests a live game is exploitable right now.

# STUDIO RULES

Every agent, every cycle:

- A failing Foreman gate is never bypassed with an override flag. Fix the cause or revert.
- Never print, log, echo or commit the Open Cloud key (`T-Interactive/.secrets/openapi-key`,
  path always relative to the game or pipeline folder). It is used only against the stage
  targets Aiden granted: a game's own place in `state.json` `game.stage` while it is Private
  (Hold Fast: universe 10767863521), else the test experience (universe 94771938 / place
  210134422). Never against a public experience. It is loaded only through
  `T-Interactive/pipeline/foreman.mjs` (`loadStageKey`, after the stage guard), never by
  ad-hoc scripts; a guard refusal exits 5 with a stderr line starting `FOREMAN STAGE GUARD:`.
- Every `.ps1` you write is saved UTF-8 WITH BOM (`EF BB BF`).
- Never delete repo files; move them to `_archive/<date>/` with a manifest. Studio
  instances you created this cycle may be destroyed.
- Read-only: `T-Interactive/games/_archive/` and the kit vault `C:\Users\aiden\roblox-games`.
- Descriptive instance names always (never `Part`, `Script`, `Model`). PascalCase
  modules/services, camelCase locals, UPPER_SNAKE constants, `_leading` for private.
  Remotes named by domain: `Placement_Request`. One ModuleScript per system.
- No magic numbers: every tunable lives in a Config ModuleScript
  (`ReplicatedStorage.Shared.Config.Balance`).
- New content is a row in a config table, not a new system.
- Kits: `T-Interactive/kits/` (currently petsim: pristine/working/security-hardened; a
  merged `hardened` tree is still to build). Compose from kits where the genre fits, but
  only from a hardened tree, and read `T-Interactive/docs/policies/kit-hazards.md` first.
  Kit binaries in the vault are read-only.

# REPORTS AND MARKERS

The Game Master parses reports by exact markers. A drifted marker breaks the cycle
silently, so the markers are law.

Prompt lines the Game Master puts at the top of every agent prompt (echo them in the
report header; a missing required line means stop and report `MISSING INPUT: <name>`):

| Line | Meaning |
|---|---|
| `Cycle: <N>` | cycle number |
| `Studio: <studio_id> (place "<name>", placeId <id or 0>)` | the Studio instance to use |
| `Report path: gamemaster/reports/cycle-<NNN>/<agent-name>.md` | where the report is written |
| `Architecture: gamemaster/architecture.md` | or `inline below` with `=== ARCHITECTURE === ... === END ===` |
| `Task: <one paragraph>` | the work |
| per-agent extras | `Genre:`, `Hook:`, `Content label target: Minimal`, `Kits:`, `Foreman findings:` (reviewer), `Foreman gate:` (roblox-playtester), `Walkthrough:` (computer-player), `Stage target:` (publisher) |

Report path rule: write the full report to `Report path` with the Write tool (create the
folder; `<NNN>` is zero-padded to 3 digits, so cycle 7 is `cycle-007`) AND return the
same text as the final message. Exception: roblox-architect has no Write tool; the Game
Master files its final message to `Report path` and, on PASS, to `gamemaster/architecture.md`.

| Agent | Header | Decisive marker(s) | Trailer |
|---|---|---|---|
| roblox-architect | `# <GAME NAME> — Architecture Document` | `HOOK:`, `ORIGINALITY CHECK: PASS` or `ORIGINALITY CHECK: RISK`, `CONTENT LABEL TARGET: Minimal`, `KITS USED:`, `PART BUDGET:` | `ARCHITECTURE COMPLETE` |
| luau-scripter | `=== SCRIPTER REPORT ===` | `SCRIPTS CREATED:` and/or `SCRIPTS MODIFIED:`, `REMOTES:`, `VERIFICATION:` | `READY FOR REVIEW` |
| world-builder | `=== WORLD BUILT ===` | `ZONES BUILT:`, `TAGGED OBJECTS:`, `TOTAL PART COUNT: <n> / <budget>`, `SPAWN:` | `READY FOR REVIEW` |
| luau-reviewer | `=== REVIEW REPORT ===` | `FOREMAN FINDINGS:` (how each gate finding was judged), `VERIFIED CORRECT:` | `VERDICT: PASS` or `VERDICT: NEEDS FIXES` |
| ui-designer | `=== UI REPORT ===` | `UI DESIGNED: <n>`, `MOBILE SAFETY:`, `KID SAFETY:` | `READY FOR REVIEW` |
| roblox-playtester | `=== PLAYTEST REPORT ===` | `Test 1.` ... `Test 8.` each `PASS` or `FAIL`, `ISSUES FOUND: <n>` | `VERDICT: PASS` or `VERDICT: NEEDS FIXES` |
| computer-player | `=== TEST REPORT ===` | `Level completed: yes` or `Level completed: no`, `GOAL VERIFICATION:`, `Issues Found:` (numbered list or `- None`) | `PLAY SESSION STOPPED: yes` |
| roblox-publisher | `=== PUBLISHER REPORT ===` | `STAGED`, `STAGE BLOCKED` or `STAGE FAILED`; `Version:`, `Universe:`, `Place:`, `Verification:` | `WAITING ON AIDEN:` (list or `- None`) |
| luau-notes | (reference; as an agent it answers one question) | | `NOTES ANSWER COMPLETE` |

Severity vocabulary for everyone: `CRITICAL` / `HIGH` / `MEDIUM` / `LOW`. Issue format:

```
#<n> [<SEVERITY>]: <short title>
Location: <full instance path or file:line>
Expected: <...>   Actual: <...>
Impact: <what breaks for the player>
Fix: <who: luau-scripter | world-builder | ui-designer | architect> — <exact action>
```

# MIRROR AND GATES

Step 5 of every cycle: the Game Master dumps every script through `execute_luau`
(`T-Interactive/tools/mirror/dump-scripts.luau`), writes them with
`node T-Interactive/tools/mirror/write-mirror.mjs` into `gamemaster/src-mirror/` (one file
per script, DataModel paths preserved, manifest at `.mirror-manifest.json`), then runs
`node T-Interactive/pipeline/foreman.mjs mirror-gate`. Blocking = `critical` or `high`.
The reviewer receives the output as `Foreman findings:` and must judge every finding
(fix, or false positive with a reason). The scripter leaves the tree gate-clean.

Side comes from the mirror suffix first: `.server.luau` is server, `.client.luau` is client, whatever
the folder. A ModuleScript (bare `.luau`) takes its side from its path root: `ServerScriptService`,
`ServerStorage` = server; `StarterPlayer*`, `StarterGui`, `ReplicatedFirst`, `PlayerScripts` = client;
`ReplicatedStorage`, `Workspace`, `Lighting`, `SoundService` = shared. Only a misplaced ModuleScript
is misread: parked under `ReplicatedStorage` it counts as shared, so E4 never scans its DataStore writes.

| Id | Gate | Meaning (severity) |
|---|---|---|
| R1 | remote-audit | a server handler no client file ever fires: dead code or an exploiter-only surface (high); a handler whose remote name the gate cannot follow to a string literal, e.g. `Net.Get(name)` with `name` a parameter (medium). Names resolve through calls (`Net.Get("X")`, `:WaitForChild("X")`, `:FindFirstChild("X")`), file constants and local aliases |
| R2 | remote-audit | a client fires a remote from inside a purchase-finished handler, so the server takes the client's word for a paid reward (critical) |
| R3 | remote-audit | a handler uses a client-named reward, amount, price or count with no visible validation (critical) |
| E1 | exploit-lint | purchases are prompted but no `ProcessReceipt` exists on the server (critical) |
| E2 | exploit-lint | a permission flag is set to `false`, so the admin suite fails open (critical) |
| E3 | exploit-lint | `loadstring` is used (critical) |
| E4 | exploit-lint | a DataStore write in a server file with no `pcall` token in the 260 characters before it (high) |
| E5 | exploit-lint | remote handlers exist but nothing on the server rate-limits them (medium) |
| C1 | content-lint | a product, pass or asset id equals 0: a placeholder that cannot sell (high) |
| C2 | content-lint | a paid item in `content/monetization.json` has no product mapping (high) |
| C3 | content-lint | an `rbxassetid` not in `content/assets.json` `verified`: may be unauthorized (medium) |
| S0 | schema-guard | the configured data schema file is missing (high) |
| S1 | schema-guard | no `SCHEMA_VERSION` constant in the schema module (high) |
| S2 | schema-guard | the saved-data shape changed but `SCHEMA_VERSION` did not (critical) |
| S3 | schema-guard | `SCHEMA_VERSION` moved with no migration for the old version (critical) |
| L0 / L1 / L2 | selene | Selene failed to run (high) / a Selene error (high) / a Selene warning (low) |
| F1 | stylua | file is not StyLua-formatted (low) |

The R2 remedy is NOT "add a server check on that remote": that rejects real purchases and
eats real Robux. Move the grant into `ProcessReceipt` and remove the client call in the
same build. The gate exists because a shipped kit did exactly this
(`T-Interactive/docs/policies/kit-hazards.md`, "The client-driven payment trap").

# AGENT HELPERS

`scripts/` at the repo root holds Studio-only Luau helpers for play-tests. The Game Master
installs them with the chunk `node scripts/build-install.mjs` prints (`execute_luau`,
`datamodel_type: "Edit"`; it creates `ServerStorage.AgentHelpers` with two ModuleScripts)
and removes them before staging with `scripts/Uninstall.luau`. Every function checks
`RunService:IsStudio()` and errors outside Studio. The files in `scripts/` are the contract.

`GameStateBridge` (`scripts/GameStateBridge.luau`), queried with `execute_luau`,
`datamodel_type: "Server"` during a play session, for example
`return require(game.ServerStorage.AgentHelpers.GameStateBridge).snapshotJson()`:

| Function | Returns |
|---|---|
| `snapshot(opts?)` / `snapshotJson(opts?)` | players (position, health, attributes), interactables near the player, markers, game attributes, recent errors; `opts = { player = name, radius = studs }` |
| `interactables(origin?, radius?)` | prompts, buttons and tagged objects within the radius (default 60 studs, max 25) |
| `markers()` | objects tagged `AgentMarker`, `Goal`, `Checkpoint` or `Interactable`, with positions |
| `attributes()` | `{ replicatedStorage = {...}, workspace = {...} }` attribute tables |
| `find(needle, limit?)` | instances whose name contains `needle`: path, class, position |
| `recentErrors()` | the last 20 error lines from `LogService` |

`scripts/ClientUiQuery.luau` is a chunk, not a module: run the whole file with
`datamodel_type: "Client"` to list every visible button and text box in `PlayerGui` with
the instance path `user_mouse_input` targets. A TextBox carrying player-to-player text is a kid-safety finding.

`AgentControl` (`scripts/AgentControl.luau`), fallback only. Movement goes through
`character_navigation` first; report every use of these as a fallback, because a test
that teleports past a broken door has not tested the door:

| Function | Effect |
|---|---|
| `moveTo(playerName, target, timeout?)` | walks the character to a `Vector3` or instance dot path; returns the final distance |
| `teleport(playerName, target)` | places the character at the target; returns the new position |
| `resetCharacter(playerName)` | `LoadCharacter()`; returns `true` on success |
| `distance(...)`, `setWalkSpeed(...)`, `log()` | measure, speed up, and read what the module did |

If `require` fails with "AgentHelpers not found", the helpers were not installed: report it
and continue with `search_game_tree`, `inspect_instance` and the runtime-state snippet above.
Any agent that finds `ServerStorage.AgentHelpers` in a place about to be staged reports a HIGH issue.

# KNOWN GOTCHAS

- The MCP attaches only when Studio is open with "Enable Studio as MCP server" on. Without
  it `list_roblox_studios` returns nothing: report `STUDIO UNREACHABLE` and stop.
- A play session must be stopped (`start_stop_play`, `is_start: false`) before the report,
  even after a failure. `Server` and `Client` datamodels vanish when it stops.
- Scripts do not run in the `Edit` datamodel. `execute_luau` there can build and inspect,
  but runtime behaviour needs a play session and `get_console_output`.
- `execute_luau` on `Server` or `Client` gets its own copy of any module it `require`s, and a fresh copy can break
  the session (a fresh Net rebuilds Remotes: "Unknown remote"). Reach running code through a test bridge instead.
- An Open Cloud Luau session loads the place but does NOT run its Scripts (`IsRunMode()` false; saved parts
  load, run-time builds do not): it checks module contracts and config, never runtime side effects.
- Open Cloud cannot create a universe or download a place; the MCP cannot save or publish
  one. Creating a universe and pressing Publish are Aiden's (`universe`, `studio_ui` gates).
- Publish As from a Team Create session never reached the chosen place (cycle 4, three attempts, no version).
- Team Create saves create place versions, so a version bump is not a publish and an unversioned probe can
  load a save: probe with `--version <n>`, the version Version History marks Published (only that proves one).
- A loaded place (Open Cloud Luau session) contains engine-inserted default scripts (PlayerModule
  tree, PlayerScriptsLoader, RbxCharacterSounds); compare staged places by `probe --fingerprint
  --version <n>` + `stage-diff --version <n>` (exact engine copies, RunContext/Enabled and layout per
  target: `pipeline/lib/engine-defaults.json`), never raw counts. No context reads the layout flags.
- A DataStore call at module scope (`GetDataStore` then `GetAsync` while a module loads)
  throws in an unpublished or API-disabled place and kills every script that required the
  module, with one output line and no other symptom. Resolve stores lazily inside `pcall`,
  call them from `PlayerAdded`, and fall back to an in-memory table in Studio.
- Kit audio is often not authorized for the experience ("not authorized to access asset"): players hear silence and
  no error reaches the developer. Use ids the experience owns, or verified ids in `content/assets.json` (C3).
- Every `.ps1` must be UTF-8 with a BOM. Windows PowerShell 5.1 reads a BOM-less file as
  Windows-1252, so a UTF-8 em-dash decodes to `â€` plus U+201D, a string delimiter; the file
  fails with a misleading "Missing closing '}'". `[System.IO.File]::ReadAllBytes($p)[0..2]` must be `EF BB BF`.
- A second `ProcessReceipt` assignment anywhere in the place silently steals receipts
  from the first. `script_grep` for it before adding one.
- A player can join before the server connects `PlayerAdded`, and server-created
  instances can arrive after a LocalScript starts: iterate existing players after
  connecting, and `WaitForChild` on the client.
- **Clicking a world part with `user_mouse_input` (cycle 1).** `instance_path` accepts GuiObjects
  only ("Instance is not a GuiObject: Part"), so world parts need screen `x`/`y` — and the tool's
  coordinates include the GUI inset while `WorldToViewportPoint` excludes it (58 px on a 1651x1153
  viewport), so the raw viewport point clicks low and misses. Client datamodel:
  `local inset = UserInputService:GetMouseLocation().Y - plr:GetMouse().Y`, then click
  `(pt.X, pt.Y - inset)` where `pt = cam:WorldToViewportPoint(target.Position)`; require
  `onScreen` and `pt.Z > 0`. Then move the mouse and read `plr:GetMouse().Target` to confirm the
  part before clicking. `ViewportPointToRay` agrees with `WorldToViewportPoint`, NOT with mouse
  picking, so a raycast "hit" proves nothing about where a click lands — `mouse.Target` is ground truth.
- **`script_grep` line numbers are not Source line numbers (cycle 1):** it skips blank lines and the
  drift grows down the file (grep 61 vs Source 69). Mirror line numbers in gate findings ARE Source
  lines. Locate by string, never by a grep line number.
- **A part's default LookVector is -Z (cycle 1).** A SpawnLocation facing a target at -Z needs
  `Orientation (0, 0, 0)`; `(0, 180, 0)` turns the player's back to it. Cycle 1 shipped a spawn
  facing away from the only interactive object in the game. Verify with
  `dot(spawn.CFrame.LookVector, (target.Position - spawn.Position).Unit) > 0`, never by eye.
- **`Lighting.Technology` cannot be read at plugin security** ("lacking capability RobloxScript").
  Leave it out of verification snippets; every other Lighting property reads fine.
- **An Edit-mode `require()` of a just-edited ModuleScript can return the old table (cycle 4).**
  The MCP's Edit VM caches modules: after a `multi_edit`, `require(Balance)` still lacked three new
  rows while `.Source` had them. Check a just-edited module by its `.Source` text (or a clone's
  require), or in a fresh play session; never file "key undefined" from an Edit-mode require alone.
- **`script_grep` has no `|` and ignores case (cycles 4, 9).** Luau patterns: `wait(|spawn(` finds nothing, so grep
  each on its own and escape `(` as `%(`; `%.Health` also matches `state.health`, so name private fields apart.
- **Studio can stop rendering (cycle 5).** Minimised or covered, the Client's `RenderStepped` reads 0 (Heartbeat
  60, ViewportSize 1x1): render-driven UI freezes and `screen_capture` is white. Fix (cycle 7): computer-use
  screenshot, then click Studio's title bar, then restart play (`open_application` opens a 2nd empty Studio).
  A Studio update voids that grant; display sleep (cycle 9: GM holds it on) or a monitor off (cycle 12: on again revives
  it) stops it too. Check `RenderStepped` > 0 first. Frames: `T-Interactive/tools/capture-studio.ps1` (PrintWindow).
- **`screen_capture` can time out** (retry once, then go on and say so) **or show a white 3D viewport under the GUI
  (cycle 4)**, even at `ClockTime 0`: the display state, not the world. Then say no eye saw it.
- **A ProximityPrompt can be triggered from the Client** with `prompt:InputHoldBegin()` then
  `InputHoldEnd()` (execute_luau, Client). It is the same path as pressing E and the server's
  Triggered handler validates it as usual; report it as a transport when used.
- **Glyphs (cycle 11):** Emoji 13.0+ (U+1FA99, U+1FA9C) and U+2715 in GothamBold draw an empty box; the
  doubloon is 🟡 U+1F7E1. Capture a new glyph before it ships (cycle-011 gamemaster-glyph-check.md). In the Edit
  sandbox `TextService:GetTextSize` with a `Font` struct throws; pass `Enum.Font.GothamBold` instead.
- **Team Create can drop (cycle 11, RCC-288):** name null, "Place is not open". Write nothing, report `STUDIO
  UNREACHABLE`; the GM reconnects and re-proves every script hash against the mirror before anyone writes.
- **TextScaled traps (cycle 12):** a TextScaled BillboardGui label whose Text a script changes off-screen stays blank
  (TextBounds 0,0) while Enabled/Text read right (#40): give it a fixed TextSize; judge beacons by TextBounds. TextScaled
  true forces TextWrapped true, and TextWrapped false turns TextScaled off (text drops to TextSize, often 8).
