# scripts/ — Lua helpers the Game Master drops into the game for play-tests

Rewritten for the built-in Roblox Studio MCP. Nothing here talks to the network, drives
the real keyboard, or installs packages; upstream ClaudeBlox's Python bridge, action
watcher and pyautogui player are not carried over (`T-Interactive/docs/revamp-plan.md`).

| File | Kind | Where it goes | Who uses it |
|---|---|---|---|
| `GameStateBridge.luau` | ModuleScript (`--!strict`) | `ServerStorage.AgentHelpers.GameStateBridge` | computer-player reads the running game |
| `AgentControl.luau` | ModuleScript (`--!strict`) | `ServerStorage.AgentHelpers.AgentControl` | computer-player, fallback movement only |
| `ClientUiQuery.luau` | execute_luau chunk (Client) | not installed; run as-is | computer-player finds buttons to click |
| `Uninstall.luau` | execute_luau chunk (Edit) | not installed; run as-is | roblox-publisher / Game Master before staging |
| `build-install.mjs` | Node tool | — | Game Master: emits the install chunk |

## Install (Game Master, step 6, before `start_stop_play`)

```
node scripts/build-install.mjs --out <scratch>/install.luau
```

then `execute_luau` with `datamodel_type: "Edit"`, `studio_id` from `list_roblox_studios`,
and the file's contents as `code`. It returns `AgentHelpers installed: GameStateBridge
(N bytes), AgentControl (N bytes)`. Verify with `search_game_tree` under
`ServerStorage.AgentHelpers`. Re-running replaces the modules and touches nothing else.

## Query (computer-player, during play)

Server datamodel (`datamodel_type: "Server"`):

```lua
return require(game.ServerStorage.AgentHelpers.GameStateBridge).snapshotJson()
-- or narrow the interactable scan:
return require(game.ServerStorage.AgentHelpers.GameStateBridge).snapshotJson({ player = "Player1", radius = 40 })
return game:GetService("HttpService"):JSONEncode(require(game.ServerStorage.AgentHelpers.GameStateBridge).find("Button"))
```

Snapshot shape (`t-interactive-bridge/1`):

```
timestamp, clock, placeId
players[]        name, userId, position{x,y,z}, lookVector, health, maxHealth, isAlive,
                 humanoidState, walkSpeed, tools[], equipped, attributes{}, leaderstats{}
interactables[]  path, className (ProximityPrompt | ClickDetector | tagged instance),
                 position, distance, promptText, tags[]      (nearest 25 within 60 studs)
markers[]        path, tags[], position   (tags AgentMarker, Goal, Checkpoint, Interactable)
gameAttributes   replicatedStorage{}, workspace{}   (attributes = the game's published state)
recentErrors[]   server errors/warnings since the bridge was first required
```

Client datamodel (`datamodel_type: "Client"`): run `ClientUiQuery.luau` verbatim. It returns
`screenGuis[]`, `buttons[]` (`path`, `text`, `visible`, `center{x,y}`, `size`,
`touchTargetOk`) and `textBoxes[]`. Click a button with `user_mouse_input` targeting its
`path`; if that fails, target `center`.

Fallbacks (report every use; a teleport past a broken door has not tested the door):

```lua
local C = require(game.ServerStorage.AgentHelpers.AgentControl)
return C.distance("Player1", "Workspace.Map.Lobby.GoalPad")
return C.moveTo("Player1", Vector3.new(12, 5, -30), 15)      -- Humanoid:MoveTo until arrival/timeout
return C.teleport("Player1", "Workspace.Map.Lobby.GoalPad")   -- last resort
return C.resetCharacter("Player1")
return C.setWalkSpeed("Player1", 24)
return table.concat(C.log(), "\n")                            -- everything it did this session
```

Both modules `error()` outside Studio (`RunService:IsStudio()`), so even a forgotten copy
cannot act in a published place. They are still removed before staging:

## Uninstall (before staging — the publisher refuses while the folder exists)

`execute_luau` with `datamodel_type: "Edit"` and the contents of `Uninstall.luau`.
Returns `AgentHelpers removed (2): GameStateBridge, AgentControl`.

## Editing these files

Keep them `--!strict`, Selene-clean and StyLua-formatted (`gamemaster/stylua.toml`), and
rebuild the install chunk afterwards. The Game Master never edits them mid-cycle.
