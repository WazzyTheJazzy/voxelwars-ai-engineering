=== CYCLE 15 PATCHES R2 ===

### M1 — Cycle-14 changelog: party rows moved to M5b2 (finding 41)
<<<<<<< FIND
a friend's harbor full or gone; and the Studio case;
=======
a friend's harbor full or gone; and the Studio case; [cycle 15: party rows moved to M5b2; see the Cycle 15 changelog]
>>>>>>> REPLACE

### M2 — Cycle-14 changelog: live party step (finding 41)
<<<<<<< FIND
a party joins together;
=======
a party joins together; [cycle 15: M5b2 writes this step, L9]
>>>>>>> REPLACE

### M3 — Data Flow Harbor_Join: stored entry field name (finding 5)
<<<<<<< FIND
`entry.freeBerths > 0`, else FriendHarborGone
=======
`entry.free > 0` (the stored entry is `{userId, psid, free}`; freeBerths is only the wire name in Harbor_FriendList's payload), else FriendHarborGone
>>>>>>> REPLACE

### M4 — Content Voyages glyph capture reference (finding 37)
<<<<<<< FIND
(step-0a capture; fallback "⛵")
=======
(step-0e glyph capture; fallback "⛵")
>>>>>>> REPLACE

### M5 — Player Data: graduated grep wording (finding 35)
<<<<<<< FIND
because graduation is derived. A reviewer grep for a `.graduated` field access, excluding `MatchmakingRules.graduated(`, finds nothing.
=======
because graduation is derived. A reviewer grep finds no profile, draft or `get(...)` access to `.graduated`; the only `.graduated` field hit is the pure `facts.graduated` in MatchmakingRules.route.
>>>>>>> REPLACE

### M6 — World Layout walking route direction (finding 25)
<<<<<<< FIND
north along the pier deck to the pier foot (0, 7.5, 246), then east
=======
back south (+Z, behind the spawn's facing) along the pier deck to the pier foot (0, 7.5, 246), then east
>>>>>>> REPLACE

### M7 — World Layout Crate1 bounds (finding 25)
<<<<<<< FIND
and Crate1 stands at x 8-10, z 243.
=======
and Crate1 stands at x 7.5-10.5, z 240.5-243.5 (a 3x3x3 box at (9, 5.5, 242)).
>>>>>>> REPLACE

### M8 — VoyageGui SizingMode (finding 34)
<<<<<<< FIND
SurfaceGui `VoyageGui`: Face Front, PixelsPerStud 50, LightInfluence 0.
=======
SurfaceGui `VoyageGui`: Face Front, SizingMode PixelsPerStud, PixelsPerStud 50, LightInfluence 0 (a new SurfaceGui defaults to FixedSize, which ignores PixelsPerStud).
>>>>>>> REPLACE

### M9 — VoyagePrompt AfterTreasure is Harbor-only (finding 31)
<<<<<<< FIND
RequiresLineOfSight false, attribute `AfterTreasure = true`.
=======
RequiresLineOfSight false, attribute `AfterTreasure = true` in the template, which hides it before TreasureComplete (Harbor servers only; MatchmakingService clears the attribute on an OpenSea server's clone, so a friend-following kid who has not banked can still take the Harbor voyage).
>>>>>>> REPLACE

### M10 — HarborSpawn note (finding 31)
<<<<<<< FIND
and `AfterTreasure` hides it before TreasureComplete.
=======
and `AfterTreasure` hides it before TreasureComplete (Harbor servers only; the OpenSea clone has no filter).
>>>>>>> REPLACE

### M11 — Tags prompt line (finding 31)
<<<<<<< FIND
- **Prompt:** `VoyagePrompt` carries the existing client filter `AfterTreasure = true`.
=======
- **Prompt:** `VoyagePrompt` carries the existing client filter `AfterTreasure = true` in the template and on a Harbor server's clone. MatchmakingService clears it on an OpenSea server's clone, because the Harbor row needs no graduation.
>>>>>>> REPLACE

### M12 — FriendsIcon glyph reference (finding 37)
<<<<<<< FIND
(step-0a capture; fallback: hidden)
=======
(step-0e glyph capture; fallback: hidden)
>>>>>>> REPLACE

### M13 — FriendsList canvas (finding 33)
<<<<<<< FIND
AutomaticCanvasSize X, ScrollBarThickness 6; UIListLayout Horizontal, Padding 0
=======
AutomaticCanvasSize None, CanvasSize (1,0,1,0) in Edit (a new ScrollingFrame's default is (0,0,2,0)), ScrollBarThickness 6; UIListLayout Horizontal, Padding 0
>>>>>>> REPLACE

### M14 — FriendTemplate script-owned sizing (finding 33)
<<<<<<< FIND
(about 89 x 97 px at 844x390)
=======
(about 89 x 97 px at 844x390). For n clones CrewController sets FriendsList.CanvasSize = UDim2.fromScale(math.max(1, n / 4), 1) and each clone's Size = UDim2.fromScale(1 / math.max(4, n), 1): a tile is always a quarter of the window wide and the full row high, all in Scale
>>>>>>> REPLACE

### M15 — Fallback glyph reference (finding 37)
<<<<<<< FIND
Studio and a failed thumbnail; step-0a capture;
=======
Studio and a failed thumbnail; step-0e glyph capture;
>>>>>>> REPLACE

### M16 — Script-owned list gains CanvasSize (finding 33)
<<<<<<< FIND
the tile clones and their Size;
=======
the tile clones, their Size and FriendsList.CanvasSize;
>>>>>>> REPLACE

### M17 — UI Brief glyph rule reference (finding 37)
<<<<<<< FIND
Each must pass the Build Order step-0a capture before it ships
=======
Each must pass the Build Order M5b step-0e glyph capture before it ships
>>>>>>> REPLACE

### M18 — Navigation From direction (finding 25)
<<<<<<< FIND
HarborSpawn (0, 4.5, 232), north along the pier deck
=======
HarborSpawn (0, 4.5, 232), back south (+Z, behind the spawn's facing) along the pier deck
>>>>>>> REPLACE

### M19 — PlayerData local headroom with unfreeze (finding 10)
<<<<<<< FIND
PlayerData: +83 → +81 (`HANDOFF`, `devHandoff`);
=======
PlayerData: +83 → +80 (`HANDOFF`, `unfreeze`, `devHandoff`);
>>>>>>> REPLACE

### M20 — Compile figure and method (findings 10, 26)
<<<<<<< FIND
PlayerData with +81 and Main with +126
=======
PlayerData with +80 and Main with +126 (the pad lines go after line 1, as in Build Order M5b step 0c)
>>>>>>> REPLACE

### M21 — MatchmakingRules ROUTE StyLua width (finding 4)
<<<<<<< FIND
local ROUTE = table.freeze({ Stay = "Stay", ReserveSolo = "ReserveSolo", JoinHarbor = "JoinHarbor" })
=======
local ROUTE =
	table.freeze({ Stay = "Stay", ReserveSolo = "ReserveSolo", JoinHarbor = "JoinHarbor" })
>>>>>>> REPLACE

### M22 — PlayerData unfreeze helper (finding 10)
<<<<<<< FIND
-- [cycle 15, M5b] Freeze the session for a teleport. From here update and canWrite refuse and no
=======
-- [cycle 15, M5b] Unfreeze one session. The attribute is cleared only while the Player's current
-- session (if any) is not itself handing off (a Studio DevHooks Rejoin reuses the Player).
local function unfreeze(player: Player, session: Session?)
	if session ~= nil then
		session.handoff = nil
	end
	local current = _sessions[player]
	if
		(current == nil or current.handoff == nil)
		and player.Parent == Players
		and player:GetAttribute(HANDOFF.Attribute) ~= nil
	then
		player:SetAttribute(HANDOFF.Attribute, nil)
	end
end

-- [cycle 15, M5b] Freeze the session for a teleport. From here update and canWrite refuse and no
>>>>>>> REPLACE

### M23 — beginHandoff: own unfreeze, save-soon stamp restored, retry scheduled (findings 9, 10)
<<<<<<< FIND
	if session.releasing or _sessions[player] ~= session then
		session.handoff = nil
		PlayerData.endHandoff(player)
		return false, "left"
	end
	if not idle then
		PlayerData.endHandoff(player)
		return false, "busy"
	end
	if not session.writable then
		PlayerData.endHandoff(player)
		return false, SAVE_LOST
	end
	session.saving = true
	session.lastSaveAt = os.clock()
	local ok, result = pcall(runSave, session, HANDOFF.Kind)
	session.saving = false
	if ok and result == SAVE_SAVED then
		return true, SAVE_SAVED
	end
	PlayerData.endHandoff(player)
	return false, if ok then tostring(result) else SAVE_FAILED
=======
	if session.releasing or _sessions[player] ~= session then
		unfreeze(player, session)
		return false, "left"
	end
	if not idle then
		unfreeze(player, session)
		return false, "busy"
	end
	if not session.writable then
		unfreeze(player, session)
		return false, SAVE_LOST
	end
	session.saving = true
	local saveAtBefore = session.lastSaveAt
	session.lastSaveAt = os.clock()
	local ok, result = pcall(runSave, session, HANDOFF.Kind)
	session.saving = false
	if ok and result == SAVE_SAVED then
		return true, SAVE_SAVED
	end
	-- As autosaveThread: a write that did not land keeps any sooner save-soon stamp, and a dirty
	-- session whose write failed retries after Data.EconomyRetrySeconds, not AutosaveSeconds.
	session.lastSaveAt = saveAtBefore
	if (not ok or result == SAVE_FAILED) and session.dirty then
		local data = Balance.Data
		session.lastSaveAt = math.min(
			session.lastSaveAt,
			os.clock() - data.AutosaveSeconds + data.EconomyRetrySeconds
		)
	end
	unfreeze(player, session)
	return false, if ok then tostring(result) else SAVE_FAILED
>>>>>>> REPLACE

### M24 — endHandoff delegates to unfreeze (finding 10)
<<<<<<< FIND
function PlayerData.endHandoff(player: Player)
	local session = _sessions[player]
	if session ~= nil then
		session.handoff = nil
	end
	if player.Parent == Players and player:GetAttribute(HANDOFF.Attribute) ~= nil then
		player:SetAttribute(HANDOFF.Attribute, nil)
	end
end
=======
function PlayerData.endHandoff(player: Player)
	unfreeze(player, _sessions[player])
end
>>>>>>> REPLACE

### M25 — PlayerData.dev dispatcher placement (finding 7)
<<<<<<< FIND
`PlayerData.dev` gains `elseif op == "Handoff" then return devHandoff(first, second)` before `return "unknown op"`.
=======
In `PlayerData.dev`, after `return devSeedRaw(first, second)` and before the chain's closing `end` (mirror lines 1547-1549), insert:
```lua
	elseif op == "Handoff" then
		return devHandoff(first, second)
```
>>>>>>> REPLACE

### M26 — FAILED branch description (finding 9)
<<<<<<< FIND
It shares the LOST branch's `return false`.
=======
It shares the LOST branch's `return false`. Like autosaveThread, it restores the save-soon stamp and schedules a dirty session's retry after `Data.EconomyRetrySeconds`.
>>>>>>> REPLACE

### M27 — Main onJoin warn StyLua width (finding 4)
<<<<<<< FIND
warn("Main: MatchmakingService.onJoin failed for " .. player.Name .. ": " .. tostring(voyaging))
=======
warn(
			"Main: MatchmakingService.onJoin failed for "
				.. player.Name
				.. ": "
				.. tostring(voyaging)
		)
>>>>>>> REPLACE

### M28 — Content Voyages row 1 StyLua width (finding 4)
<<<<<<< FIND
{ Id = "OpenSea", DisplayName = "Open sea", Glyph = "🌊", FromMode = "Harbor", NeedsGraduation = true },
=======
{
		Id = "OpenSea",
		DisplayName = "Open sea",
		Glyph = "🌊",
		FromMode = "Harbor",
		NeedsGraduation = true,
	},
>>>>>>> REPLACE

### M29 — Content Voyages row 2 StyLua width (finding 4)
<<<<<<< FIND
{ Id = "Harbor", DisplayName = "Harbor", Glyph = "🏠", FromMode = "OpenSea", NeedsGraduation = false },
=======
{
		Id = "Harbor",
		DisplayName = "Harbor",
		Glyph = "🏠",
		FromMode = "OpenSea",
		NeedsGraduation = false,
	},
>>>>>>> REPLACE

### M30 — Content glyph capture reference (finding 37)
<<<<<<< FIND
The step-0a capture decides 🌊.
=======
The step-0e glyph capture decides 🌊.
>>>>>>> REPLACE

### M31 — TeleportPort fake reserve counter (finding 22)
<<<<<<< FIND
fake → `n += 1`, and returns `"FAKE-R" .. n`, `"fake-rsv-" .. n`.
=======
fake → `_reserves += 1` (a counter of its own; devRecord's `n` counts teleport attempts only), and returns `"FAKE-R" .. _reserves`, `"fake-rsv-" .. _reserves`.
>>>>>>> REPLACE

### M32 — HarborRegistry Memory adapter call form for E4 (finding 3)
<<<<<<< FIND
Refreshes, `devSeed` and the seeded refresher are never throttled.
=======
Refreshes, `devSeed` and the seeded refresher are never throttled.
    - adapter methods are table fields (`SetAsync = function(self, key, …)`), never `function X:SetAsync(`. The seeded refresher and dev `race:` call the adapter only as `pcall(adapter.SetAsync, adapter, key, value, expiry)` / `pcall(adapter.UpdateAsync, adapter, key, transform, expiry)`, because E4 reads any `word:SetAsync(` / `:UpdateAsync(` / `:RemoveAsync(` with no pcall in the 260 characters before it as an unprotected write. `devSeed` writes `_mem` directly and calls no adapter method.
>>>>>>> REPLACE

### M33 — devCodeFor covers announced harbors (finding 22)
<<<<<<< FIND
`devCodeFor(psid): string?` (TeleportPort's fake only; never printed).
=======
`devCodeFor(psid): string?` returns the code in `_mem`'s `s_<psid>`, seeded or announced (TeleportPort's fake only; never printed).
>>>>>>> REPLACE

### M34 — MatchmakingService remotes in R1-matchable form (finding 1)
<<<<<<< FIND
- **Remotes:** Voyage_Request, Harbor_FriendHint and Harbor_Join (OnServerEvent); Harbor_FriendList and Ui_Notify (FireClient).
=======
- **Remotes:** Voyage_Request, Harbor_FriendHint and Harbor_Join (OnServerEvent); Harbor_FriendList and Ui_Notify (FireClient).
    - The CargoService form, one field per line: `local Remotes = { Voyage_Request = remoteEvent("Voyage_Request"), Harbor_FriendHint = remoteEvent("Harbor_FriendHint"), Harbor_Join = remoteEvent("Harbor_Join"), Harbor_FriendList = remoteEvent("Harbor_FriendList"), Ui_Notify = remoteEvent("Ui_Notify") }`, with CargoService's `remoteEvent` helper.
    - Each handler is connected written exactly so, because remote-audit R1 pairs a handler with its client caller only by the literal leaf name (`Remotes[x]` gives the leaf `x]`, and an aliased local gives its own name). StyLua may wrap the parameter list; the `Remotes.<Name>.OnServerEvent:Connect` prefix stays on one line:
      - `Remotes.Voyage_Request.OnServerEvent:Connect(function(player: Player, destinationIndex: unknown)`
      - `Remotes.Harbor_FriendHint.OnServerEvent:Connect(function(player: Player, ids: unknown)`
      - `Remotes.Harbor_Join.OnServerEvent:Connect(function(player: Player, friendIndex: unknown, listVersion: unknown)`
>>>>>>> REPLACE

### M35 — VOYAGE holds rate-limit keys, not remote lookups (finding 1)
<<<<<<< FIND
the remote keys;
=======
the RateLimiter keys (`"Voyage_Request"`, `"Harbor_FriendHint"`, `"Harbor_Join"` and `"VoyagePrompt"`), never a remote lookup;
>>>>>>> REPLACE

### M36 — DevFriendsJson absent is silent (finding 21)
<<<<<<< FIND
DevFriendsJson, parsed into friend ids, error ids, their names and psids, and harbors. Malformed JSON warns once and counts as empty;
=======
DevFriendsJson, parsed into friend ids, error ids, their names and psids, and harbors. An absent attribute (nil) is empty with no warn; a present value that is not a JSON object of that shape warns once and counts as empty;
>>>>>>> REPLACE

### M37 — Other absent Dev attributes are silent (finding 21)
<<<<<<< FIND
- DevTeleportScript.
=======
- DevTeleportScript. An absent DevTeleportScript is an empty queue (every attempt Succeeds) with no warn, as is an absent DevHarborId (no harbor) or DevRouteOnJoin (false).
>>>>>>> REPLACE

### M38 — OpenSea clone drops AfterTreasure (finding 31)
<<<<<<< FIND
Bind the clone's VoyagePrompt to onPromptTriggered, re-applying MaxActivationDistance, HoldDuration 0 and RequiresLineOfSight false.
=======
Bind the clone's VoyagePrompt to onPromptTriggered, re-applying MaxActivationDistance, HoldDuration 0 and RequiresLineOfSight false. On an OpenSea server (`ShipRegistry.serverMode() == "OpenSea"`), set the clone's VoyagePrompt attribute `AfterTreasure` to nil before parenting the clone, so a friend-following kid who has not banked can still take the Harbor voyage (Content.Voyages row 2, NeedsGraduation false). A Harbor server keeps the filter.
>>>>>>> REPLACE

### M39 — onJoin: stop if the player left during the gather (finding 2)
<<<<<<< FIND
Then it routes again. The claim stays atomic at runVoyage, so a gathered free berth is only a hint.
=======
After the gather and before routing again: `if player.Parent ~= Players then return false end` (the player left during the gather, and clear has already run). Then it routes again. The claim stays atomic at runVoyage, so a gathered free berth is only a hint.
>>>>>>> REPLACE

### M40 — canVoyage: no-ship case (finding 6)
<<<<<<< FIND
own ship not Sinking, and in OpenSea mode `ShipRegistry.inSafeZone(ship.HullRoot.Position)` (Moor; MoorFirst toast);
=======
the ship (Moor; MoorFirst toast): `local ship = ShipRegistry.getShip(player)`, `local hull = if ship then ship:FindFirstChild("HullRoot") else nil`; refuse when `ship ~= nil and ship:GetAttribute("Sinking") == true`, or when `ShipRegistry.serverMode() == "OpenSea" and not (hull ~= nil and hull:IsA("BasePart") and ShipRegistry.inSafeZone(hull.Position))`. With no ship in Harbor mode (HarborFull, or between a sink despawn and the respawn), pass. The names "HullRoot" and "Sinking" live in VOYAGE;
>>>>>>> REPLACE

### M41 — acceptHint: protected buildList wrapper (finding 8)
<<<<<<< FIND
otherwise `_hints += 1`, set `_hintBusy`, `task.spawn(buildList, player, ids)`, and return "accepted".
=======
otherwise `_hints += 1`, set `_hintBusy`, spawn this wrapper, and return "accepted":
```lua
task.spawn(function()
	local ok, err = pcall(buildList, player, ids)
	if not ok then
		warn("MatchmakingService: buildList failed: " .. tostring(err))
	end
	if player.Parent == Players then
		_hintBusy[player] = nil
	end
end)
```
>>>>>>> REPLACE

### M42 — buildList no longer clears _hintBusy (finding 8)
<<<<<<< FIND
6. Clear `_hintBusy`.
=======
6. Nothing more: the wrapper in acceptHint clears `_hintBusy`, so a throw here never leaves hints "busy".
>>>>>>> REPLACE

### M43 — runVoyage first-statement guard (finding 2)
<<<<<<< FIND
1. Set `hand = {…}` in `_hand[player]` synchronously
=======
1. First statement: `if player.Parent ~= Players or _hand[player] ~= nil then return end` (a player who left during onJoin's gather, or a second hand). Then set `hand = {…}` in `_hand[player]` synchronously
>>>>>>> REPLACE

### M44 — attempt: last cargo re-check before the teleport (finding 14)
<<<<<<< FIND
1. A stale hand (`_hand[player] ~= hand`) or a player who left → return.
=======
1. A stale hand (`_hand[player] ~= hand`) or a player who left → return. Then, with no yield before the teleport: `if CargoService.hasAny(player) then finish(player, "BankFirst", "Cargo", hand) return end` (a spawn chest picked up during resolveCode, claim, reserve or announce would otherwise be destroyed by the departure).
>>>>>>> REPLACE

### M45 — finish: no state for a departed Player (finding 2)
<<<<<<< FIND
    4. `PlayerData.endHandoff(player)`, and `_failUntil[player] = os.clock() + Voyage.FailCooldownSeconds`.
    5. Print `[HF-M5] Unfreeze …`.
    6. Send the toast, if any.
=======
    4. Unfreeze, then touch per-player state only while the player is still here. A departed Player (clear has already run) gets no cooldown entry, print or toast, so nothing keeps a reference to it:
```lua
PlayerData.endHandoff(player)
if player.Parent == Players then
	_failUntil[player] = os.clock() + Balance.Voyage.FailCooldownSeconds
	print(string.format("[HF-M5] Unfreeze u=%d why=%s", player.UserId, why))
	if messageId ~= nil then
		notify(player, messageId)
	end
end
```
    5. (Folded into 4: the Unfreeze print.)
    6. (Folded into 4: the toast, through the Ui_Notify send.)
>>>>>>> REPLACE

### M46 — CrewController typed remotes table (finding 1)
<<<<<<< FIND
It requires Balance and Content, and reads the Remotes.
=======
It requires Balance and Content. Right after step 1 it builds its remotes table in the ShipwrightController form, typed so `--!strict` accepts `Remotes.<Name>`: `local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")`, then `local Remotes = { Voyage_Request = waitFor(remotesFolder, "Voyage_Request", "RemoteEvent") :: RemoteEvent, … }` for Voyage_Request, Harbor_FriendHint, Harbor_Join, Harbor_FriendList and Ui_Notify, with its own local `waitFor` as ShipwrightController has.
>>>>>>> REPLACE

### M47 — CrewController applies the current Handoff at start (finding 32)
<<<<<<< FIND
before any DataState wait. It creates
=======
before any DataState wait, then applies the current value once, so a handoff that started before this script ran raises the curtain at once. It creates
>>>>>>> REPLACE

### M48 — CrewController initial-Ready hint (finding 32)
<<<<<<< FIND
It is sent on every DataState edge to Ready, whatever the time of the last hint (a DevHooks Rejoin makes a second edge).
=======
It is sent on every DataState edge to Ready, and once at start when DataState already reads "Ready" (the initial state counts as an edge), whatever the time of the last hint (a DevHooks Rejoin makes a second edge).
>>>>>>> REPLACE

### M49 — CrewController Go send literal form (finding 1)
<<<<<<< FIND
Go → `Voyage_Request:FireServer(Content.VoyageIndex[row.Id])`
=======
Go → `Remotes.Voyage_Request:FireServer(Content.VoyageIndex[row.Id])`
>>>>>>> REPLACE

### M50 — CrewController tile and hint sends literal form (finding 1)
<<<<<<< FIND
a tile → `Harbor_Join:FireServer(index, listVersion)`.
=======
a tile → `Remotes.Harbor_Join:FireServer(index, listVersion)`;
     - the hint (step 3) → `Remotes.Harbor_FriendHint:FireServer(ids)`.
     - Each send is written exactly so. R1 pairs a caller with its handler only by the literal leaf name, so there is never a bracket index, an aliased local or a helper that takes the remote.
>>>>>>> REPLACE

### M51 — Terms: seed P1 (finding 16)
<<<<<<< FIND
- **`P`** is cycle 14's `{"tutorialComplete":true,"fightComplete":true}` (ungraduated).
=======
- **`P`** is cycle 14's `{"tutorialComplete":true,"fightComplete":true}` (ungraduated).
    - **`P1`** is `{"tutorialComplete":true,"fightComplete":true,"stats":{"chestsBanked":1,"valueBanked":50}}`. It is ungraduated (voyagesBanked 0), has TreasureComplete true, and is gift-eligible (BankService.grantGift needs fightComplete, stats.chestsBanked >= 1 and no Streak claim today). Session R uses it.
>>>>>>> REPLACE

### M52 — Step 0c headroom method (finding 26)
<<<<<<< FIND
PlayerData compiles with loadstring plus 83 extra top-level locals (+84 fails), Main with +131, and HudController with +33;
=======
PlayerData compiles with loadstring plus 83 extra top-level locals (+84 fails), Main with +131, and HudController with +33. Each figure inserts `local _padN = nil` lines after line 1 (`--!strict`) and compiles with loadstring, never calling the result. Appending after a ModuleScript's final `return` never compiles;
>>>>>>> REPLACE

### M53 — W2 format string (findings 23, 34)
<<<<<<< FIND
gui=%s,%d label=%s leftover=%d ws=%s"
=======
gui=%s,%s,%d label=%s leftover=%d ws=%s anchored=%s,%s ftouch=%s"
>>>>>>> REPLACE

### M54 — W2 SizingMode argument (finding 34)
<<<<<<< FIND
gui and gui.Face.Name or "-", gui and gui.PixelsPerStud or 0,
=======
gui and gui.Face.Name or "-", gui and gui.SizingMode.Name or "-", gui and gui.PixelsPerStud or 0,
>>>>>>> REPLACE

### M55 — W2 anchored and CanTouch arguments (finding 23)
<<<<<<< FIND
leftover, tostring(workspace.Map.HarborCove:FindFirstChild("VoyageBoard")))
=======
leftover, tostring(workspace.Map.HarborCove:FindFirstChild("VoyageBoard")), tostring(b.Anchored), tostring(f.Anchored), tostring(f.CanTouch))
>>>>>>> REPLACE

### M56 — W2 expected gui (finding 34)
<<<<<<< FIND
gui=Front,50 label=
=======
gui=Front,PixelsPerStud,50 label=
>>>>>>> REPLACE

### M57 — W2 expected tail (finding 23)
<<<<<<< FIND
leftover=0 ws=nil`.
=======
leftover=0 ws=nil anchored=true,true ftouch=false`.
>>>>>>> REPLACE

### M58 — Step 2 compile figure (findings 10, 26)
<<<<<<< FIND
Also PlayerData with +81, Main with +126 and HudController with +33 extra top-level locals.
=======
Also PlayerData with +80, Main with +126 and HudController with +33 extra top-level locals, inserted after line 1 as in step 0c.
>>>>>>> REPLACE

### M59 — Step 2 graduation grep (finding 35)
<<<<<<< FIND
- Graduation: `[%w_%]]%.graduated%f[^%w_(]` (a field access, not `MatchmakingRules.graduated(`) has no hit, and `graduated%s*=` appears only in PlayerSchema's DEFAULTS row.
=======
- Graduation (the saved field is never written or read): `graduated%s*=` appears only in PlayerSchema's DEFAULTS row and in MatchmakingService's route-facts table (`graduated = graduatedOf(player)`); `[%w_%]]%.graduated%f[^%w_(]` hits only `facts.graduated` in MatchmakingRules.route; `profile%.graduated`, `draft%.graduated` and `%)%.graduated` have no hit.
>>>>>>> REPLACE

### M60 — Reviewer finishJoin check (finding 40)
<<<<<<< FIND
Confirm that Main's `finishJoin` holds the old joinData tail byte for byte, in the same order, except `and not skipGift` on the gift guard, and that a Stay route reaches it with no yield.
=======
Confirm that Main's `finishJoin` holds the old joinData tail (mirror lines 246-272) byte for byte, in the same order, except the leading `if player.Parent ~= Players then return end` and `and not skipGift` on the gift guard, and that a Stay route reaches it with no yield.
>>>>>>> REPLACE

### M61 — V6 proves a fresh write (finding 12)
<<<<<<< FIND
**V6, the lock refresh:** `"begin"` → `ok saved`. PeekStore's `_lock.at` is within 5 s of `os.time()`: the handoff's one write refreshed the lock.
=======
**V6, the lock refresh:** `PeekStore(<UserId>)` notes `_lock.at` = a (after V5's end). Wait 2 s. `"begin"` → `ok saved`. PeekStore's `_lock.at` is greater than a and within 5 s of `os.time()`, and `_lock.id` equals the Session lockId: the handoff's one write refreshed the lock.
>>>>>>> REPLACE

### M62 — V10 exact recorder chunk (finding 24)
<<<<<<< FIND
In one Client chunk, connect the D2 recorders (also keep Ui_Notify's first argument), Fire `Voyage_Request(1)`, wait 3 s and return `n,ds,first`. Expect `1,0,34`.
=======
Run this one Client chunk (Ui_Notify's first argument is the message index; MessageIndex.VoyageFailed is 34):
         ```lua
         local lp = game:GetService("Players").LocalPlayer
         local R = game:GetService("ReplicatedStorage").Remotes
         local n, ds, first = 0, 0, nil
         local c1 = R.Ui_Notify.OnClientEvent:Connect(function(index)
         	n += 1
         	if first == nil then first = index end
         end)
         local c2 = lp:GetAttributeChangedSignal("DataState"):Connect(function() ds += 1 end)
         R.Voyage_Request:FireServer(1)
         task.wait(3)
         c1:Disconnect()
         c2:Disconnect()
         return n .. "," .. ds .. "," .. tostring(first)
         ```
         Expect `1,0,34`.
>>>>>>> REPLACE

### M63 — V10: the session is unfrozen and still holds its lock (finding 13)
<<<<<<< FIND
The character root is within 2 studs of the Stand point, and the ship's BerthIndex is unchanged.
=======
The character root is within 2 studs of the Stand point, and the ship's BerthIndex is unchanged.
         - `Invoke("Handoff", "<name>", "probe")` → `applied`, `Invoke("Session", "<name>")` shows `"handoff":false` and `"writable":true`, and `PeekStore(<UserId>)` shows `_lock.id` equal to the Session lockId: the player stays, and the lock is still this session's.
>>>>>>> REPLACE

### M64 — V15 Gone step without a re-Stand (findings 17, 36)
<<<<<<< FIND
`VoyageFake "expire:9000000003"` → `expired`. Wait 2.5 s, Stand, then Fire `Harbor_Join(3, <v>)` → FriendHarborGone, `refused=Gone`, `handoff=`, fake n unchanged.
=======
Wait 2.5 s (Harbor_Join's cooldown since the Version fire), and do not Stand again. A Harbor_Join refused in the handler leaves the panel and `_openAt` open, and a new panel open could send a client re-hint that rebuilds the list without Tester C. `VoyageFake "expire:9000000003"` → `expired`, then at once Fire `Harbor_Join(3, <v>)` → FriendHarborGone, `refused=Gone`, `handoff=`, fake n unchanged, and the Voyage read still shows `list=<v>/3`. If it shows another version, a re-hint landed: run V15 again from its FriendHint.
>>>>>>> REPLACE

### M65 — V18/V18b in one Server chunk (finding 18)
<<<<<<< FIND
Within 3 s: `handoff=Sailing busy=true fake=n=11 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed`, and `peek:fake-psid-1` shows `members=2 claims=1 free=1 code=set`.
       - **V18b, expiry and the bucket** (from V18's frozen state):
         - `Registry "clock:61"` → `clock=61`. `peek:fake-psid-1` shows `claims=0 free=2`: an expired claim is not counted.
         - `Registry "clock:100"` → `member:9000000001` → `absent` (stale).
         - `Registry "clock:0"` → `member:9000000001` → `psid=fake-psid-1 fresh=true`.
         - `VoyageFake "end"` → `ended`.
=======
Right after that fire, run this one Server chunk. Each MCP call takes seconds, and these reads must beat the 45 s watchdog and fit inside one seeded-refresh gap:
         ```lua
         local DH = game:GetService("ServerStorage").DevHooks
         local name = "<name>"
         local t0 = os.clock()
         while os.clock() - t0 < 3 and not string.find(DH:Invoke("Voyage", name), "fake=n=11", 1, true) do
         	task.wait(0.2)
         end
         local out = {}
         for _, call in {
         	{ "Voyage", name }, { "Registry", name, "peek:fake-psid-1" },
         	{ "Registry", name, "clock:61" }, { "Registry", name, "peek:fake-psid-1" },
         	{ "Registry", name, "clock:100" }, { "Registry", name, "member:9000000001" },
         	{ "Registry", name, "clock:0" }, { "Registry", name, "member:9000000001" },
         	{ "VoyageFake", name, "end" },
         } do
         	table.insert(out, tostring(DH:Invoke(table.unpack(call))))
         end
         return table.concat(out, "\n")
         ```
         Expect these 9 lines in order:
         - the Voyage line, containing `handoff=Sailing busy=true` and `fake=n=11 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed`;
         - `members=2 claims=1 free=1 code=set`;
         - `clock=61`;
         - `members=2 claims=0 free=2 code=set` (an expired claim is not counted);
         - `clock=100`;
         - `absent` (stale);
         - `clock=0`;
         - `psid=fake-psid-1 fresh=true`;
         - `ended`.
       - **V18b, the bucket** (after the chunk's `ended`):
>>>>>>> REPLACE

### M66 — Session R seed (finding 16)
<<<<<<< FIND
`DevFriendsJson = F`, `DevSeedJson = P`. Render gate; Memory store; about 25 rounds.
=======
`DevFriendsJson = F`, `DevSeedJson = P1`. Render gate; Memory store; about 30 rounds. P1 is ungraduated (voyagesBanked 0) but gift-eligible, so R2 and R3 prove skipGift both ways. R4b rejoins with P.
>>>>>>> REPLACE

### M67 — R2 proves the skipped gift and the unfrozen session (findings 16, 13)
<<<<<<< FIND
`Invoke("Cargo", "<name>")` shows an empty rack: the resume after a sent teleport skipped the gift.
=======
`Invoke("Cargo", "<name>")` shows an empty rack, and `Invoke("Session", "<name>")` has no `"Streak"` key in dailyClaims: the resume after a sent teleport skipped a gift that was due (P1 is gift-eligible);
         - `Invoke("Handoff", "<name>", "probe")` → `applied`, the Session shows `"handoff":false` and `"writable":true`, and `PeekStore(<UserId>)` shows `_lock.id` equal to the Session lockId: the watchdog unfroze the session, and the lock is still this session's.
>>>>>>> REPLACE

### M68 — R3 gift now granted (finding 16)
<<<<<<< FIND
toast shows (a GiftChest toast follows it). `peek:fake-psid-1` shows `claims=0`.
=======
toast shows, followed by the GiftChest toast (the gift skipped at R2 is granted now: skipGift is false after a failed teleport). `Invoke("Cargo", "<name>")` shows one rack chest, and `peek:fake-psid-1` shows `claims=0`. R4's Rejoin leave clears that chest, so R5's ReserveSolo passes the hasAny re-check.
>>>>>>> REPLACE

### M69 — R4b: the Harbor voyage for a kid who has not banked (finding 31)
<<<<<<< FIND
fake n is unchanged, and DataState is Ready within 5 s.
=======
fake n is unchanged, and DataState is Ready within 5 s.
       - **R4b, the way home for a kid who has not banked** (OpenSea): NextJoinFacts `{"followUserId":9000000004,"followPresent":true}`, then `Invoke("Rejoin", "<name>", P)`. P has stats.chestsBanked 0, so TreasureComplete is false. The console shows `route=Stay/FollowFriend`. Once DataState is Ready:
         - the UI read shows `prompt=true` (the OpenSea clone carries no AfterTreasure);
         - Stand: `VoyageOpen == true` within 1 s, and the UI read shows `crew=true`;
         - the Layout read shows `go=🏠 goOn=true`;
         - then `require(game.ServerStorage.AgentHelpers.AgentControl).teleport("<name>", Vector3.new(0, 7.5, 246))`: within 1 s the close poll sets VoyageOpen false. R5 follows as written, and its route is still ReserveSolo/Ungraduated.
>>>>>>> REPLACE

### M70 — Session B setup and the risk-7 reading (finding 20)
<<<<<<< FIND
`DevStoreTag = "c15h<n>"`, `DevSeedJson = G`. First run the M3 read-only probe; on error 7, skip B and say so. Session B makes no execute_luau store read.
=======
`DevStoreTag = "c15h<n>"` (the next unused tag, never reused; record it in the report), `DevSeedJson = G`. First run the M3 read-only probe (a `pcall` GetAsync of key `probe` on `HoldFastPlayer_v1_Studio_probe`); on error 7, skip B and say so. B fits STUDIO.md risk 7 as cycles 10-12 Part B did. The only store is `HoldFastPlayer_v1_Studio_c15h<n>`, and only PlayerData reaches it, inside local Play. No execute_luau chunk except that probe calls DataStoreService. B1's DevHooks `begin` makes PlayerData write that Studio key once (a lock-keeping save, like an autosave), and B3's PeekStore reads it once, as cycle 12 did. decisions.md records this reading of risk 7.
>>>>>>> REPLACE

### M71 — B1 outcome and timing marks (findings 20, 11)
<<<<<<< FIND
(or `"New"` on the first run of a tag).
=======
(a seeded key not yet in the store loads as Loaded, and tags are never reused). Record t1 = `os.time()` at this `ok saved`, and the Session lockId as L1.
>>>>>>> REPLACE

### M72 — B2 close check (finding 20)
<<<<<<< FIND
- B2: stop play while frozen. BindToClose releases the lock.
=======
- B2: stop play while frozen. BindToClose releases the lock. In Edit, the console shows no `release cut by close`.
>>>>>>> REPLACE

### M73 — B3 time window (finding 11)
<<<<<<< FIND
- B3: start a new Play with the same attributes. Then:
=======
- B3: start a new Play with the same attributes, within 240 s of t1. A lock older than Data.LockStaleSeconds (300 s) is taken with no warn, so a later B3 proves nothing: B is void and runs again with the next tag. Then:
>>>>>>> REPLACE

### M74 — B3 lock proof (finding 11)
<<<<<<< FIND
, and has no "took over a held lock" line.
=======
, and has no "took over a held lock" line;
         - `Invoke("PeekStore", <UserId>)` shows `_lock.id` equal to the new Session lockId (not L1), and `_lock.at` within 10 s of B3's join.
>>>>>>> REPLACE

### M75 — ui-designer judges only the Edit layout at step 5 (finding 30)
<<<<<<< FIND
it judges the Game Master's session-V captures: the open panel with three tiles, the armed GoButton ring, the curtain, the beacon over the board, and the VoyageFailed toast;
=======
it judges layout in Edit only (Scale sizing, 44 px targets, the text arithmetic); captures of the styled UI are judged after call V, at step 7c;
>>>>>>> REPLACE

### M76 — Step 5b: mirror, gate and review of UIAnimations (finding 19)
<<<<<<< FIND
Expect `UI DESIGNED: 3`.
=======
Expect `UI DESIGNED: 3`.
  5b. **Game Master** (after the ui-designer, before the playtester): mirror again and run mirror-gate.
     - Expect 45 scripts (step 3's 44 plus `StarterGui/CrewGui/UIAnimations`) and PASS, with no S0-S3, R1, E4 or F1. No other file changes since step 3 unless the ui-designer's report names it.
     - Save gamemaster/reports/cycle-015/gate.json.
     - Call luau-reviewer on UIAnimations and any restyled instance only: hover and press only, a weak-keyed `wired` table, no Text write, no remote, no web call. Loop to PASS.
     - If a Size or Position under `CrewGui.VoyagePanel` changed, call V proves the Layout read's `minButtonPx` again.
>>>>>>> REPLACE

### M77 — Test 5: VoyageBeacon is Offset by design (finding 39)
<<<<<<< FIND
CrewGui, VoyageCurtain and VoyageBeacon exist, Enabled false, Scale-sized and landscape-safe;
=======
CrewGui, VoyageCurtain and VoyageBeacon exist and are Enabled false; CrewGui and VoyageCurtain are Scale-sized and landscape-safe; VoyageBeacon is the 56-px BillboardGui (Offset by design, as ChartBeacon);
>>>>>>> REPLACE

### M78 — Test 5 glyph scan (finding 39)
<<<<<<< FIND
the U+1FA99, U+1FA9C and U+2715 scan is clean.
=======
the U+1FA99, U+1FA9C, U+1FA9D, U+1F6DF, U+2715 and U+2717 scan is clean.
>>>>>>> REPLACE

### M79 — Call V setup and teardown; styled-UI judgement (findings 27, 30)
<<<<<<< FIND
b. **Call V,** "Voyages and friends walkthrough (M5b, cycle 15)", verbatim. The quality gate needs `Level completed: yes`, with its proof read.
=======
b. **Call V,** "Voyages and friends walkthrough (M5b, cycle 15)", verbatim. The Game Master first sets `DevSeedJson = G`, `DevFriendsJson = F` and `DevTeleportScript = "FailInit:GameFull,Succeed"` in Edit. It clears all three after `PLAY SESSION STOPPED: yes` and a `get_studio_state` of Edit. The quality gate needs `Level completed: yes`, with its proof read.
     - c. **ui-designer, read-only judgement** of call V's screen captures of the styled UI: the open panel with three tiles, the armed GoButton ring, the curtain, the beacon over the board and the VoyageFailed toast. A MEDIUM there is a UI fix before step 8, followed by step 5b's mirror, gate and review again.
>>>>>>> REPLACE

### M80 — decisions.md: Session B's reading of risk 7 (finding 20)
<<<<<<< FIND
Party routing moves to M5b2.
=======
Party routing moves to M5b2.
       - Session B's reading of STUDIO.md risk 7: a DevHooks call inside local Play may make PlayerData write or read its own `HoldFastPlayer_v1_Studio_<tag>` key (B1's lock-keeping save, B3's PeekStore), as cycles 10-12 Part B did. No execute_luau chunk except the read-only probe calls DataStoreService.
>>>>>>> REPLACE

### M81 — ROLLBACK keeps Aiden's state.json entries (finding 29)
<<<<<<< FIND
No live MemoryStore key was ever written, because the switch stayed off.
=======
No live MemoryStore key was ever written, because the switch stayed off. The range includes 41e1c73 (#33's step-1 annotation). If Aiden has answered or annotated any waiting_on_aiden entry since 8abbfd2, restore his state.json entries after the revert; a rollback never removes one.
>>>>>>> REPLACE

### M82 — M5g heading L7 (finding 28)
<<<<<<< FIND
**L7 A gone harbor.**
=======
**L7 Gone harbor.**
>>>>>>> REPLACE

### M83 — M5g heading L8 (finding 28)
<<<<<<< FIND
**L8 A full harbor.**
=======
**L8 Full harbor.**
>>>>>>> REPLACE

### M84 — M5g heading L10 (finding 28)
<<<<<<< FIND
**L10 A failed teleport.**
=======
**L10 Failed teleport.**
>>>>>>> REPLACE

### M85 — M5g L11 proves the server-side friend re-check (finding 28)
<<<<<<< FIND
- A opens the board: B's tile shows. A unfriends B in the Roblox app, then reopens the board after 60 s: there is no B tile.
=======
- A opens the board: B's tile shows. A keeps the panel open, unfriends B in the Roblox app, waits 61 s, then taps B's tile twice. Read: the toast "That harbor is full now ⚓" and no curtain. A's F9 shows `[HF-M5] Unfreeze u=<A> why=Friend`, with no Handoff, Claim or Teleport line for this tap. Reopening the board then shows no B tile.
>>>>>>> REPLACE

### M86 — Risk Areas: progress events dropped during a freeze (finding 15)
<<<<<<< FIND
Accepted: the claim was saved, and the BankFirst guard covers chests only.
=======
Accepted: the claim was saved, and the BankFirst guard covers chests only.
- **LOW [cycle 15]: a progress event during a freeze is dropped.** update refuses HullService's sink credit and TutorialService's flags while a handoff is in flight, and nothing retries them. It is reachable only by a board voyage within `Ai.SinkCreditSeconds` of a hit, or by a tutorial step that lands during the second of the freeze. Accepted: no doubloons are involved, and the next sink or tutorial step saves again.
>>>>>>> REPLACE

### M87 — Voxel part budget risk: stale reserve (finding 38)
<<<<<<< FIND
(budgeted at 2); and a 210 reserve (246 before cycle 14
=======
(budgeted at 2); and a 208 reserve (210 before cycle 15, 246 before cycle 14
>>>>>>> REPLACE

### M88 — Mobile Checklist: stale reserve (finding 38)
<<<<<<< FIND
The full game is 2800 including a 210 reserve (246 before cycle 14,
=======
The full game is 2800 including a 208 reserve (210 before cycle 15, 246 before cycle 14,
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
I have no Studio access. Studio facts behind findings 23, 25, 33, 34 and 39 rest on the verifiers' quoted reads. Every code claim below was checked against gamemaster/src-mirror and T-Interactive/pipeline/lib/gates. PlayerSchema stays byte-identical, and every change stays dark on live servers.
1. FOLD (M34, M35, M46, M49, M50). RE_SERVER_EVENT/leaf() in remote-audit.mjs confirm R1 matches only literal leaf names. Correction: the client uses ShipwrightController's typed `Remotes` table (waitFor … :: RemoteEvent), not a raw `WaitForChild("Remotes")` Instance, because `--!strict` rejects `Instance.Voyage_Request`.
2. FOLD (M39, M43, M45). A leave during onJoin's gather really does re-enter runVoyage after clear. The guards and the present-only finish close the leak and the spurious FireClient.
3. FOLD (M32). The E4 regex (exploit-lint.mjs:76) confirmed. I also pinned the adapter methods as table fields, because `function X:SetAsync(` would trip E4 too.
4. FOLD (M21, M27, M28, M29). I trust the verifier's stylua run. The ROUTE continuation is 91 columns.
5. FOLD (M3). The stored entry is `{userId, psid, free}`.
6. FOLD (M40). ShipRegistry.getShip returns Model?, and "Sinking" is a ship attribute across the mirror.
7. FOLD (M25). The mirror PlayerData.dev chain closes at 1549, so the insert goes before that `end`.
8. FOLD (M41, M42).
9. FOLD (M23, M26). The retry math is copied from mirror autosaveThread:1041-1047 in its StyLua form. The verifier's one-line math.min would be 104 columns (F1).
10. FOLD (M22, M23, M24, M19, M20, M58). The new `unfreeze` local moves PlayerData's headroom from +81 to +80.
11. FOLD (M71, M73, M74). mirror PlayerData:737 takes a stale lock with no tookOver and no warn.
12. FOLD (M61).
13. FOLD (M63, M67). devSession's JSON carries `writable` (mirror :1488).
14. FOLD (M44). The check runs with no yield before TeleportAsync.
15. FOLD (M86) as an accepted LOW risk. REJECT the alternative (refuse while AtCannon or a sink credit is pending): it adds refusal paths for a sub-second window, and nothing is lost that the next event does not save.
16. FOLD (M51, M66, M67, M68). BankService.luau:281 confirmed. P1 is a new term, and P keeps its cycle-14 meaning, because R4b and line 15393 still need a TreasureComplete-false seed.
17. FOLD (M64). No re-Stand: a handler refusal leaves `_openAt` and the panel open.
18. FOLD (M65).
19. FOLD (M76).
20. FOLD (M70, M71, M72, M80). "release cut by close" is confirmed at mirror PlayerData:1156, and the probe key at STUDIO.md:154. This is a reading of risk 7, not a new gate.
21. FOLD (M36, M37).
22. FOLD (M31, M33). Counts check out: R1 gives fake n=1 with fake-rsv-1; R5 gives fake-rsv-2; V18 still gives n=11.
23. FOLD (M53, M55, M57).
24. FOLD (M62). V3's `idx=31,32,33,34,35` puts VoyageFailed at 34.
25. FOLD (M6, M7, M18).
26. FOLD (M52, M20, M58).
27. FOLD (M79).
28. FOLD (M82-M85). The Unfreeze why=Friend line is right, because finish runs from runVoyage step 2 with the player present.
29. FOLD (M81).
30. FOLD (M75, M79).
31. FOLD (M9, M10, M11, M38, M69). HudController.client.luau:572-577 confirmed. R4b rejoins with seed P, because P1 has TreasureComplete true and could not catch the bug. The UI read's `prompt=true` is taken before Stand, because an open panel disables the prompt on the client. Keeping the filter on Harbor servers is intended: the board there is for kids who have banked.
32. FOLD (M47, M48).
33. FOLD (M13, M14, M16).
34. FOLD (M8, M53, M54, M56).
35. FOLD (M5, M59).
36. REJECT as a separate fix. It covers the same V15 step as finding 17, and M64 fixes that step without the re-Stand. A re-Stand opens the panel, which is what sends a re-hint, so it adds the timing it tries to wait out.
37. FOLD (M4, M12, M15, M17, M30). Only the cycle-15 references move to step 0e. The cycle-12 "step-0a" references (4581, 5297, 5595, 6045, 8272, 11188, 15771) point at cycle 12's own step 0a and stay.
38. FOLD (M87, M88). The stale "210 reserve" at 15448 (Risk Areas, voxel budget) is fixed the same way.
39. FOLD (M77, M78).
40. FOLD (M60).
41. FOLD (M1, M2).

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE