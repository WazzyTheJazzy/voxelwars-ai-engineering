=== REVIEW REPORT ===
Cycle: 17
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage v196)
Report path: gamemaster/reports/cycle-017/luau-reviewer-harbor.md
Architecture: gamemaster/architecture.md (21,543 lines, f880d43; Build Order "M5c Steal (cycle 17)" step 3 focus at 17365-17402, read in full)
Task: M5c1 Steal (dark on live servers) plus the bug #55 client fix. This review covers Harbor parity, the #55 client rule, kid safety, data and headroom.
Scope: MEDIUM. StealRules (217 lines) and StealService (847 lines) were read in full: 1,064 lines. The other 10 changed scripts were reviewed hunk by hunk with `git diff e5d5ed2 d3f8b1c`, and every top-level function body was sorted into same, changed or added against mirror 16a. I also did targeted reads (onBankPrompt in full, HullService.applyHit in full, Main leave and the DevHooks guard, HudController promptAllowed/refilterAll/promptPosition/onHeartbeat 1909-1929, PlayerData seed and economyChanged callers, ShipRegistry.serverMode). 16 integration points checked. Out of scope: dupe and value conservation and the exploit-check walk of the OpenSea paths (grab order, ray, hold timing, let-go placement). Those belong to the other lens; I read them only for data and kid safety.
Completeness: Studio equals mirror 17a by path, class, bytes and djb2 for 47/47 scripts (my own execute_luau hash pass). Every changed line in the 10 diffs was read. Every function body not in a hunk is proved byte-identical by the body comparison. StealRules and StealService were read to their last line (217 and 847).
Play session: none. get_studio_state shows Edit only. All reads were in Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (gamemaster/reports/cycle-017/gate-prereview.json; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0)

Scripter ISSUES judged:
- #1 (inExclusiveGroup or-chain on one 143-column line, HudController:635): ACCEPTED, no issue. StyLua 2.5.2 is the formatter of record and any other layout fails F1. The line is correct: four name comparisons against CARGO constants, wrapped in `ship ~= nil and (...) and VoxelParts.shipOf(prompt) == ship`.
- #2 (76 comment lines over 100 columns): ACCEPTED, no issue. They are comments only. StyLua never reflows comments, Selene is clean, and line width is not a gating convention.
- #3 (Studio holds the cycle-17 build): for the Game Master, not a code defect. The Harbor parity below holds for it.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place. `ProcessReceipt`, `PurchaseFinished` and `MarketplaceService` each return 0 in a scan of every Source.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no trading. A steal is a free in-world grab of a fixed-value chest. PolicyService returns 0.
- Free text between players: none. No TextBox exists anywhere (0 in a scan of every instance). Toasts 37-43 are fixed rows that name nobody: "A chest was taken from your ship 🧰", "Your chest is back on your ship! 🧰", "Your chest is floating. Go get it! 🧰", "+{arg} 🟡 salvage for your taken chest", "Got one! Take it to your ship ⛵", "The chest slipped away 🌊", "Your protection is over. Bank often! 🟡". The only arg is Salvage's number. The prompt's ObjectText is "" and the rival plate is the fixed text "Rival".
- Client-supplied amount/reward/position/outcome: none new. No remote was added (11 RemoteEvents). The StealPrompt is a ProximityPrompt whose Triggered handler starts with `RateLimiter.allow(thief, "StealPrompt")` (StealService:282). The HUD's NotOwnShip and exclusive filters only show or hide prompts.
- The M2 grep stays clean. `TakeDamage`, `BreakJoints`, `Explosion` and `Instance.new("Fire")` each return 0, and there is no `.Health` write. The six `Health > 0` reads all predate cycle 17 (BoardingService:133, CargoService:254/1370 = 16a 232/1047, DeckFollow:80). StealService and StealRules contain no `AssemblyLinearVelocity`, `ApplyImpulse` or `VectorForce`. The 7 `AssemblyLinearVelocity` hits are in pre-existing movement scripts, and StealService only reads `GetVelocityAtPosition`.
- No SetAttribute line names ShieldUntil, Protected, a stolen field, personal, robberies, timesRobbed or payoutPercent (0 hits). Shield and Protected live only in `_shieldUntil` and `_protected`.

VERIFIED CORRECT:
- Security:
  - Live servers are dark. `Balance.Server.OpenSeaEnabled = false` (Balance:516). Main writes ServerMode at line 154, before every init at 230-248.
  - StealService.init (StealService:796-845) runs only config asserts before `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then return end`. setPvpDecider, onHit, onShipSpawned, onShipDespawning and Heartbeat:Connect all come after that return.
  - The asserts pass on the live config, worked out statically: ProtectedVoyages 3 equals PlayerSchema DEFAULTS 3 (PlayerSchema:74). SalvagePercent 25 and LowTargetPayoutPercent 25 are in range. The smallest chest is Small = 50, so thiefPayout(50, 25, 25) = 9 ≥ 1 and salvageOf(50, 25) = 12 ≥ 1. A Harbor boot therefore never stops at StealService.init.
  - Every new Studio surface is guarded:
    - DevHooks is a BindableFunction in ServerStorage, created only under `RunService:IsStudio()` (Main:638-647).
    - StealService.dev raises an error outside Studio and returns "dark" unless init went live.
    - CargoService devRivalRack, devSynthGrab, devSynthLetGo, devSynthTake and devStealState, and ShipRegistry devSpawnRival and devDespawnRival, each start with an IsStudio error.
- Harbor parity (the function-body comparison against e5d5ed2):
  - CargoService: 41 functions are byte-identical, among them onPickup (no hunk touches its range), stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank, hasAny, bindShip, onShipPreparing and init. 10 functions changed and 14 were added. Each changed function behaves the same on a Harbor server:
    - publishCargo: the `stolenFromUserId ~= nil` branch is never taken, so it falls to `item.value`.
    - newItem: only adds four nil fields.
    - onCarrierDown, onDrop and clear: every new branch is gated on `stolenFromUserId ~= nil`. That field is set only by stampStolen, whose only callers are grabFromRack (called only from StealService.onGrab, which exists only on OpenSea) and devSynthGrab (Studio only). Items live in server memory only; the profile has no cargo field.
    - onShipDespawning: loops over `table.clone(_synthShip)`, which is always empty outside Studio.
    - placeOnRack: its body no longer references `player`. `personal` is read only by stealableItem, and cloneChest writes only TypeId, Value, Holder and Uid as attributes.
    - Call sites: stowGift:1067 and stowChart:1097 pass `player.UserId, …, true`; devGive:1397 passes `false`; devRivalRack:1445 passes `key, …, false` (Studio).
  - BankService: 18 functions byte-identical (spend, grantGift, grantChart, popLid, lidBeat, bindShip, devState, devPopLid, init, onShipDespawning and the helpers). Credit is equivalent on a Harbor rack:
    - onBankPrompt returns at `#items == 0` before credit, so ownCount = #items > 0.
    - With no stolen item, bankSplit gives ownPayout = Σvalue, stolenPayout 0, robberies 0 and an empty salvage list.
    - credit writes exactly doubloons += payout, valueBanked += ownPayout, chestsBanked += ownCount and voyagesBanked += 1: the same four M4 writes.
    - There is no decrement, because `openSea = serverMode() == "OpenSea"` is false. There is no robberies write.
    - The salvage loop runs over an empty list. protectionEnded is false, so there is no ProtectionOver delay.
    - The Banked toast, the MaxPayout check and the takeForBank order are unchanged.
  - HullService: 34 functions byte-identical; only applyHit changed. Its new first branch requires `ShipRegistry.serverMode() == OPEN_SEA_MODE`. On a Harbor server a player's ball falls to `elseif shooter ~= nil`, which is the 16a body unchanged, and the AI branch is untouched. isAiShip and serverMode are pure reads.
  - ShipRegistry: 37 functions byte-identical; only release changed. `_rivalShips` is written only in devSpawnRival (Studio and OpenSea), so the added `and _rivalShips[ship] == nil` term is always true live, the guard reduces to the 16a guard, and `_rivalShips[ship] = nil` does nothing.
  - BoardingService: 37 functions byte-identical, and standingOn was added. Only StealService calls it.
  - PlayerData: 62 functions byte-identical (load, update, canWrite, get, mergeSeed, release among them).
    - economyChanged adds only an OR term on protectedVoyagesLeft. Only the open-sea credit decrement and endProtection (StealService, OpenSea) change that field, so save-soon timing for the existing fields is unchanged.
    - SEED_STATS_FIELDS feeds only mergeSeed, whose callers are the IsStudio-guarded DevSeedJson path (PlayerData:820) and devSeed.
  - Main: only leave and onDevInvoke changed. In leave, `safeCall("StealService.clear", …)` sits directly after CargoService.clear and before ChartService.clear, and on a Harbor server it only clears two Player-keyed tables. The onDevInvoke branch is reachable only through the Studio-only DevHooks.
  - The new modules require no service that requires them back: StealRules requires nothing, and only Main requires StealService. Every local the new ShipRegistry, BankService and BoardingService code references is declared earlier in its file.
- Data:
  - The `PlayerData.update` call sites match the focus list exactly. BankService: credit:145, spend:182, salvage:208, endProtection:221, grantGift:378 with undo:405, grantChart:447 with undo:473. HullService:424 (pcall form, shipsSunk). TutorialService:87 (pcall form). ShipwrightService:157 (loadout write, unchanged file). PlayerData:1194 is the definition, and 1636/1655 are the Studio dev probes under PlayerData.dev.
  - doubloons is written only in BankService (147, 184/190, 209), apart from PlayerData:1637, the pre-existing Studio update probe.
  - Every new write goes through PlayerData.update in memory: no DataStore call was added, and every new value is non-negative and whole.
  - PlayerSchema shows an empty diff, and its Studio bytes and djb2 (2245 / 389928830) equal the manifest.
- Memory and lifecycle:
  - On a Harbor server, cycle 17 adds no connection: StealService binds nothing and HudController adds no Connect.
  - StealService's Player-keyed tables (`_holds`, `_lastResult`) are cleared in StealService.clear. `_pairLocks`, `_shieldUntil` and stale `_holds` are swept on the Heartbeat. `_protected` and `_warned` are cleared in unbindShip.
  - In CargoService, `_synthCarried` and `_synthShip` are filled only by devSynthGrab (Studio).
- Client #55 rule (HudController):
  - No prompt carries NotOwnShip in Edit (0 found among every ProximityPrompt in the place). The only writer is StealService.makePrompt (StealService:339), which runs only on OpenSea. So `filtered` and `promptAllows` behave exactly as before on a Harbor server.
  - refreshExclusive reaches its winner loop only when `ReplicatedStorage:GetAttribute("ServerMode") == "OpenSea"` (HudController:650). On a Harbor server it does one characterRoot() and one GetAttribute per frame, keeps winner nil (equal to `_cargo.exclusive`, also nil), returns false and never calls refilterAll. The exclusive clause in promptAllows needs `_cargo.exclusive ~= nil`, so it never hides anything there.
  - All 7 group prompts (4 CannonPrompts, BailPrompt, AshorePrompt, RepairPrompt) carry OwnerOnly=true, so they are in `_trackedPrompts` for the OpenSea loop.
  - The file has 163 top-level locals before and after; no `+local` line appears in the diff.
  - Headroom, measured in Studio with a loadstring padding compile (compile only, never called): HudController +33 (+34 fails at 2090 "Out of local registers … tagged"), which meets the ≥ +30 target. The others: CargoService +99, BankService +153, HullService +137, ShipRegistry +136, BoardingService +140, PlayerData +80, Main +125, StealService +116, StealRules +196. These match the scripter's report and the spec table.
- Cross-system:
  - Ui_Notify rows 37-43 sit after PartyHarborFull and are fired by StealService, CargoService and BankService through Content.MessageIndex. The HUD range check grows with the table.
  - `RemoteCooldowns.StealPrompt = 1.6` exists for `RateLimiter.allow(thief, "StealPrompt")`.
  - The Balance.Steal, NewPlayer and Dev rival keys exist, as do `CANNON.ServerModeAttribute` / `OpenSeaMode` (HudController:289-290).
- Conventions:
  - Every new script starts with `--!strict`.
  - The new code uses `task.delay` and `task.spawn` only; `wait(`, `spawn(` and `loadstring` return 0.
  - New tunables live in Balance.Steal, NewPlayer and Dev, and new strings are UPPER_SNAKE constants or CARGO fields.
  - The 🧰 glyph is Emoji 11.0 and already renders: it was captured in cycle 11 and has shipped in the CargoLabel since then.
- Not confirmed:
  - That a Harbor server boots clean at runtime with StealService required and init's asserts running. I checked this statically and by compile only. roblox-playtester Test 8 confirms it: start a Harbor play session and check that the console has no "StealService:" line and no Main error.
  - The OpenSea behaviour of the #55 nearest-wins rule (which E prompt shows when the hatch, bail and cannon prompts overlap). A Studio OpenSea play session (DevServerMode "OpenSea") at the hatch and cannon shows it.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS