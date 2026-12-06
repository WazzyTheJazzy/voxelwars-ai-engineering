# CLICK SMOKE — Architecture Document
Cycle: 1 | Studio: not provided | Report path: gamemaster/reports/cycle-001/roblox-architect.md
Architecture: none | Task: TYPE A — new game. Write a SHORT architecture document for a deliberately trivial smoke-test concept (Phase 1 pipeline verification, smallest possible complete loop, structurally complete, no scope expansion).
Task type: A | Genre: one button that counts clicks
HOOK: One button, two ways to press it, and a number that only the server is allowed to move.
ORIGINALITY CHECK: PASS
Originality source: not run (throwaway internal smoke-test concept, never published; market comparison deliberately skipped)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 12 (hard limit 20; actual before this cycle 0)

## Core Concept
A one-room place with a single clickable button whose press count is owned entirely by the server. The genre lens is literal — "one button that counts clicks" — and the angle is pipeline proof: the smallest loop that still exercises a remote, a rate limiter, a Balance config, a leaderstat, a replicated attribute, a world interactable and a ScreenGui.

## Originality Check
| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| n/a — check not run | n/a | n/a | n/a | n/a |

Verdict: PASS — this is a throwaway internal test concept for verifying the build pipeline, not a market entry; it is never published to a live experience, so a chart comparison would be meaningless.

## Content Label
Minimal. What we will not put in (questionnaire-tied): no blood or violence of any kind, no fear or horror imagery, no gambling look (no spinners, crates, odds displays), no romance, no crude humour, no free-form text or drawing input (the only TextButton carries a fixed caption; there is no TextBox anywhere), no media feed and no rewards for viewing anything.
PolicyService descriptors Aiden declares: none (no paid items, no random rewards, no trading in this build).

## Kit Composition
Base: none. Reused: none. Rewritten: none.
Hazards to avoid: not applicable (no kit code enters this place). The generic rules still hold — no second `ProcessReceipt` (there is no first one), no custom player-to-player chat, no unauthorized audio ids (this build ships no audio).

## Retention Design
- First 60 s (bounce): spawn faces a glowing orange button 8 studs away; a large on-screen button sits at the bottom of the screen with the count beside it. No text is required to understand either.
- Visible progress every 30 s: the `Clicks` leaderstat and the `TotalLabel` counter increment on every accepted click, and the world button flashes.
- D1 return reason: none by design — this is a smoke test with no persistence; the loop ends at the win threshold.
- Weekly live-ops slot: none. Rotating content is out of scope for a smoke cycle.

## Core Loop
See the button (instant clarity) -> click it, in the world or on screen (client sends a bare intent) -> server rate-limits, checks the window quota and increments (server owns the number) -> leaderstat and `ReplicatedStorage.TotalClicks` update and the button flashes (feedback) -> at the win threshold the server sets `ReplicatedStorage.GoalReached = true` (proof).

## Service Architecture
```
ServerScriptService
  ClickServer                (Script)       -- bootstrap: remotes, attributes, connections
  Services
    RateLimiter              (ModuleScript) -- shared limiter, name required by gate E5
    ClickService             (ModuleScript) -- the one counting path
ReplicatedStorage
  Shared
    Config
      Balance                (ModuleScript) -- every tunable
  Remotes
    Click_Request            (RemoteEvent)  -- client -> server, no payload
  (attributes: TotalClicks: number, GoalReached: boolean)
StarterGui
  ClickGui                   (ScreenGui)
    CountButton              (TextButton)
    TotalLabel               (TextLabel)
    ClickController          (LocalScript)  -- fires the remote, mirrors the attribute
Workspace
  Map
    ClickRoom                (Folder)       -- floor, walls, pedestal, ClickButton, SpawnLocation
```

### Scripts Detail

**Balance (ModuleScript) — ReplicatedStorage.Shared.Config.Balance**
- Purpose: the only home for tunables. Key functions: none (frozen table). Depends on: nothing. Interacts with: RateLimiter, ClickService, ClickController.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter**
- Purpose: shared per-player minimum-gap limiter (template in luau-notes, SERVER AUTHORITY PATTERNS). Key functions: `allow(player, key): boolean`, `clear(player)`. Depends on: Balance.RemoteCooldowns. Interacts with: ClickService.

**ClickService (ModuleScript) — ServerScriptService.Services.ClickService**
- Purpose: the single counting path used by both input sources; owns the total. Key functions: `setupPlayer(player)` (creates `leaderstats` + `Clicks` IntValue), `registerClick(player)` (rate limit -> window quota -> increment leaderstat -> increment `ReplicatedStorage.TotalClicks` -> set `GoalReached` at the threshold), `clearPlayer(player)`. Depends on: Balance, RateLimiter. Interacts with: ClickServer only.

**ClickServer (Script) — ServerScriptService.ClickServer**
- Purpose: bootstrap and wiring. Key functions: ensures `ReplicatedStorage.Remotes.Click_Request` exists, initialises `TotalClicks = 0` and `GoalReached = false`, connects `Players.PlayerAdded` (plus a pass over `Players:GetPlayers()` for anyone already in), `PlayerRemoving` (RateLimiter.clear + ClickService.clearPlayer), `Click_Request.OnServerEvent`, and `Workspace.Map.ClickRoom.ClickButton.ClickDetector.MouseClick`. Both connections call `ClickService.registerClick(player)` and nothing else. Depends on: ClickService, RateLimiter. Interacts with: the world button, the remote.

**ClickController (LocalScript) — StarterGui.ClickGui.ClickController**
- Purpose: send intent, show the number, flash the button. Key functions: `CountButton.Activated` -> `Click_Request:FireServer()` with no arguments; `ReplicatedStorage:GetAttributeChangedSignal("TotalClicks")` -> update `TotalLabel.Text` and tween the world button's Color back from white; a slow ambient PointLight pulse on the world button. Depends on: `WaitForChild` on Remotes and on `Workspace.Map.ClickRoom.ClickButton`. Interacts with: Click_Request, ReplicatedStorage attributes.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| `Click_Request` | RemoteEvent | client -> server | none — `FireServer()` with zero arguments | 1) `RateLimiter.allow(player, "Click_Request")` (min gap `Balance.RemoteCooldowns.Click_Request`); 2) argument check: if `select("#", ...) > 0` return (server trusts no payload, ever); 3) existence: `player.Parent == Players` and `leaderstats.Clicks` exists, else return; 4) state: window quota — drop if accepted clicks in the last `Balance.Click.WindowSeconds` already reached `Balance.Click.MaxPerWindow`. All failures return silently. | `ClickService.registerClick(player)` adds `Balance.Click.AmountPerClick` |

World input (not a remote): `Workspace.Map.ClickRoom.ClickButton.ClickDetector.MouseClick` fires on the server with the player it belongs to; it enters the same `ClickService.registerClick` and therefore the same four checks. `MaxActivationDistance = Balance.Click.MaxActivationDistance`.

Server -> client pushes: none explicit. `ReplicatedStorage` attributes `TotalClicks` and `GoalReached`, and the `leaderstats.Clicks` IntValue, replicate automatically; the client only listens.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| `RemoteCooldowns.Default` | number | 0.2 | RateLimiter | fallback minimum gap, seconds |
| `RemoteCooldowns.Click_Request` | number | 0.15 | RateLimiter | a human can click ~6/s; spam above that is dropped |
| `Click.AmountPerClick` | number | 1 | ClickService | the server decides the amount, never the client |
| `Click.WindowSeconds` | number | 1.0 | ClickService | length of the quota window |
| `Click.MaxPerWindow` | number | 8 | ClickService | hard ceiling per window on top of the min gap |
| `Click.WinThreshold` | number | 3 | ClickService | `TotalClicks` at which `GoalReached` flips true |
| `Click.MaxActivationDistance` | number | 32 | ClickServer | ClickDetector reach, studs |
| `Ui.FlashSeconds` | number | 0.25 | ClickController | button flash length |

Content tables (rows, not systems): none — a smoke test has no content table.

## Player Data
Store: none (session-only; no DataStore in this cycle) | Schema: n/a — `leaderstats.Clicks` (IntValue) lives only for the session | Migration: n/a (nothing persists) | Unsure: no.

## Monetization (design only)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| none | — | — | — | — |

No products, no passes, no `ProcessReceipt` handler in this place. No pricing gate is raised by this design.

## World Layout
Ground plane Y=0 (floor top surface). Streaming: off — the place is one 80x80 stud room, far under any streaming threshold. Lighting global: `ClockTime = 14`, `Brightness = 2`, `Ambient = #808080`, `OutdoorAmbient = #8C8C8C`, `Technology = ShadowMap`, `FogEnd = 500`.

### ClickRoom  (Workspace.Map.ClickRoom)
- Position: Vector3(0, 0, 0) center | Dimensions: 80x8x80 studs (floor plus low border walls)
- Floor: SmoothPlastic #B8BCC0 / Walls: SmoothPlastic #6E7276 / Accent (pedestal): Metal #4A4F55, button: Neon #FF6A3D
- Lighting: one PointLight parented to `ClickButton` at its center, Range 16, Brightness 2, Color #FF9A5C
- Part count: ~8 | Meshes: 0 generated | Assets: none
- Connections: none — single zone, no doorways
- Key objects:
  - `Floor` — Part 80 x 1 x 80, Position (0, -0.5, 0), Anchored, top at Y=0
  - `WallNorth` — Part 80 x 4 x 1, Position (0, 2, -40), Anchored
  - `WallSouth` — Part 80 x 4 x 1, Position (0, 2, 40), Anchored
  - `WallWest` — Part 1 x 4 x 80, Position (-40, 2, 0), Anchored
  - `WallEast` — Part 1 x 4 x 80, Position (40, 2, 0), Anchored
  - `ButtonPedestal` — Part 6 x 3 x 6, Position (0, 1.5, -8), Anchored, CanCollide true
  - `ClickButton` — Part 4 x 1 x 4, Position (0, 3.5, -8), Anchored, CanCollide true, Material Neon, tag `Interactable`, child `ClickDetector` (`MaxActivationDistance` set from Balance at runtime) and child `PointLight`
- Character: a bright bare test room, one object in it and nowhere to get lost | Life: ambient — the button's PointLight pulses slowly (client tween); reactive — the button flashes white for `Ui.FlashSeconds` whenever `TotalClicks` changes.

### SpawnLocation
Workspace.Map.ClickRoom.SpawnLocation at Vector3(0, 0.5, 8), 6 x 1 x 6, Anchored, `Neutral = true`, `Duration = 0`, Orientation (0, 180, 0) so the player faces -Z and sees `ClickButton` 16 studs ahead, dead center.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| `Interactable` | Part | Workspace.Map.ClickRoom | 1 | `InteractKind: string = "Click"` | marks the one world button so the playtester, the helpers' `markers()` and the computer-player can find it | world-builder |

## UI Brief
```
StarterGui.ClickGui              ScreenGui, ResetOnSpawn = false, IgnoreGuiInset = true
  TotalLabel                     TextLabel  Size UDim2.fromScale(0.30, 0.09)
                                            Position UDim2.fromScale(0.35, 0.05)
                                            Text "Clicks: 0", TextScaled, AnchorPoint (0,0)
  CountButton                    TextButton Size UDim2.fromScale(0.30, 0.13)
                                            Position UDim2.fromScale(0.35, 0.78)
                                            Text "CLICK", TextScaled, AutoButtonColor true
  ClickController                LocalScript
```
Scripter wires: the ScreenGui, both elements at the sizes above, `Activated` -> `FireServer()`, attribute listener -> `TotalLabel.Text = "Clicks: " .. total`. ui-designer polishes: UICorner, UIStroke, colours, a UITextSizeConstraint, and one `UIAnimations` LocalScript. Touch targets: `CountButton` at 0.13 scale height is ~93 px on a 720 px-tall phone, well over 44 px; all sizing is Scale, no Offset. No TextBox and no free-text input exists anywhere in this UI.

## Signature Moments
1. First click — trigger: either input path accepted; what happens: the world button flashes white and snaps back to neon orange while the counter ticks; duration 0.25 s; aftermath: the player knows the two buttons are the same button. Built by: luau-scripter (flash + counter), world-builder (the Neon part and its light).
2. Threshold reached — trigger: `TotalClicks` hits `Click.WinThreshold`; what happens: `GoalReached` flips true and the button's PointLight goes to full brightness and stays there; duration: permanent for the session; aftermath: the proof value the computer-player reads. Built by: luau-scripter (server flag), ui-designer (optional label colour change).

## Build Order
1. `Balance` ModuleScript first — everything else reads it, and nothing may hardcode a number.
2. `RateLimiter`, then `ClickService` — the counting path exists before anything can call it.
3. `ReplicatedStorage.Remotes.Click_Request` and the two ReplicatedStorage attributes.
4. World: floor, walls, pedestal, `ClickButton` with ClickDetector and PointLight, `SpawnLocation`, the `Interactable` tag (world-builder, parallel with steps 1-3).
5. `ClickServer` last on the server — it needs both the remote and the world button to connect to.
6. `ClickGui` structure and `ClickController`.
7. Cross-check: the client fires exactly `Click_Request` with zero arguments and the server handler takes zero arguments.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace.Map.ClickRoom | 8 | Floor, 4 walls, ButtonPedestal, ClickButton, SpawnLocation |
| ui-designer | 0 | GUI objects are not parts |
| reserve | 4 | unused headroom |

Total 8 of 12; reserve 4. Hard limit 20.

## PLAY-TEST WALKTHROUGH
Goal: make the server count three clicks, using both the on-screen button and the world button.
Proof: `ReplicatedStorage` attribute `TotalClicks`, expected `>= 3` within 10 seconds of the last step. Read it with `execute_luau`, `datamodel_type: "Server"`:
`return tostring(game:GetService("ReplicatedStorage"):GetAttribute("TotalClicks"))`
Secondary evidence (same call): `ReplicatedStorage` attribute `GoalReached` is `true`, and `Players.<name>.leaderstats.Clicks.Value >= 3`.
Controls: mouse only. No keyboard keys are used. On-screen button: `user_mouse_input`, left click, target instance path `Players.<name>.PlayerGui.ClickGui.CountButton`. World button: `user_mouse_input`, left click, target instance path `Workspace.Map.ClickRoom.ClickButton` (ClickDetector reach is 32 studs; stand within it).
Hazards per zone: `Workspace.Map.ClickRoom`: none — no damage, no falling, no enemies; a death here is a bug, not expected.
Steps:
1. Spawn at `Workspace.Map.ClickRoom.SpawnLocation` (0, 0.5, 8); expect the character facing -Z with the orange `ClickButton` visible ahead, and `ClickGui` showing `TotalLabel` text `Clicks: 0`.
2. Read `ReplicatedStorage` attribute `TotalClicks`; expect `0`.
3. Click `Players.<name>.PlayerGui.ClickGui.CountButton`; expect `TotalLabel` to read `Clicks: 1` and the world button to flash.
4. Wait 0.4 s (the remote cooldown is 0.15 s), then click `Players.<name>.PlayerGui.ClickGui.CountButton` again; expect `TotalLabel` to read `Clicks: 2`.
5. Navigate to `Workspace.Map.ClickRoom.ClickButton` (`character_navigation`, stop within ~10 studs, around (0, 0.5, -2)); expect no damage and no obstruction.
6. Click `Workspace.Map.ClickRoom.ClickButton`; expect `TotalLabel` to read `Clicks: 3`.
7. Read `ReplicatedStorage` attribute `TotalClicks`; expect `>= 3`, and `GoalReached == true`.
Abort if: `ReplicatedStorage.Remotes.Click_Request` is missing, `Workspace.Map.ClickRoom.ClickButton` has no `ClickDetector`, `ClickGui` is absent from `PlayerGui`, or the console shows a script error on server start — those are build failures, not player failures.

## Risk Areas
- MEDIUM — the rate limiter drops a legitimate fast double-click: the walkthrough waits 0.4 s between UI clicks; `Click.MaxPerWindow = 8` is well above human rates.
- MEDIUM — `ClickServer` connects to the world button before world-builder has created it: the script must `WaitForChild` down `Workspace.Map.ClickRoom.ClickButton` with a timeout and log a clear warning rather than erroring the whole script.
- LOW — schema-guard gates S0-S3 may fire if `gamemaster/foreman.json` names a data module: this place has none by design; the reviewer should judge such a finding a FALSE POSITIVE with that reason.
- LOW — gate R1 (a server handler no client fires) must not trigger: `ClickController` is the only firer of `Click_Request` and it must ship in the same build as the handler.
- LOW — a player joining before `PlayerAdded` connects would have no `leaderstats`: `ClickServer` iterates `Players:GetPlayers()` after connecting.

## Mobile Checklist
- [ ] every action has a touch path (the ScreenGui button is the touch path; ClickDetectors also accept taps)  - [ ] UI Scale-based, 44 px targets  - [ ] parts under budget (8 of 12)

## WAITING ON AIDEN
- { "gate": "universe", "ask": "Smoke-cycle only: no universe is needed unless you want this throwaway click-counter place kept — staging is skipped this cycle, so this can be closed as not-applicable.", "since": "2026-09-22" }

ARCHITECTURE COMPLETE
