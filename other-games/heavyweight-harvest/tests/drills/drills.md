# Giant Pumpkin drills D1-D6 (Game Master, step 7)

Run in a local Studio Play session of Pumpkin Game (studio_id 0615d94b-491d-46e4-a6a9-93a06fecb22a).
Server chunks use `execute_luau` with `datamodel_type "Server"`; client chunks use `"Client"`.
DevHooks exist only in Studio play (Main creates ServerStorage.DevHooks under RunService:IsStudio()).
Dev* attributes are set in **Edit** before Play (Play copies the DataModel) and are **removed before
release** (preflight checks that none remain).

Common server prelude (paste at the top of every server chunk):

```lua
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local SS = game:GetService("ServerStorage")
local H = SS:WaitForChild("DevHooks", 10)
assert(H, "no DevHooks (not a Studio play session?)")
local P = Players:GetPlayers()[1]
assert(P, "no player")
local function waitReady(timeout)
	local t0 = os.clock()
	while P:GetAttribute("DataState") ~= "Ready" and os.clock() - t0 < (timeout or 30) do task.wait(0.2) end
	return P:GetAttribute("DataState")
end
local function attrs(...)
	local out = {}
	for _, k in { ... } do out[#out + 1] = k .. "=" .. tostring(P:GetAttribute(k)) end
	return table.concat(out, " ")
end
local function slotModel(i)
	local idx = P:GetAttribute("PatchIndex")
	return workspace.Map.Patches["Patch" .. tostring(idx)]["Slot" .. tostring(i)]
end
```

## D1: persistence across sessions (real Studio DataStore)

Edit first: `game.ServerStorage:SetAttribute("DevDataMode", "Store"); game.ServerStorage:SetAttribute("DevStoreTag", "d1")`
(store `GiantPumpkinPlayer_v1_Studio_d1`; never the live store).

Session A, server:
```lua
waitReady()
local seed = HttpService:JSONEncode({ coins = 1234, seeds = { patch = 3, lumina = 1 }, slotsBought = 1,
	tutorialStep = 6, records = { heaviestLbs = 777, heaviestCrop = "patch", heaviestMutation = "", harvests = 5, coinsEarned = 999 } })
local r1 = H:Invoke("Rejoin", P.Name, seed)
waitReady()
local r2 = H:Invoke("SaveNow", P.Name)
local peek = H:Invoke("PeekStore", P.UserId)
return r1 .. " | " .. r2 .. " | " .. attrs("Coins", "Seeds_patch", "Seeds_lumina", "SlotsUnlocked", "Heaviest", "TutorialStep") .. " | peek " .. string.sub(peek, 1, 300)
```
Stop Play, start Play (session B), server:
```lua
waitReady()
return attrs("DataState", "Coins", "Seeds_patch", "Seeds_lumina", "SlotsUnlocked", "Heaviest", "TutorialStep")
```
PASS: session B reads Coins 1234, Seeds_patch 3, Seeds_lumina 1, SlotsUnlocked 2 (3 on an account that owns ExtraSlot), Heaviest 777, TutorialStep 6
(a free Patch seed is not granted because coins >= 20).

## D2: offline growth, cap and clamp

Server (any data mode):
```lua
waitReady()
local now = os.time()
local seed = HttpService:JSONEncode({ slotsBought = 1, lastSeen = now - 36000, slots = {
	s1 = { crop = "patch", plantedAt = now - 36000, growthSec = 60, accruedAt = now - 36000, waterReadyAt = 0, instantGrows = 0 },
	s2 = { crop = "lumina", plantedAt = now + 3600, growthSec = 0, accruedAt = now + 3600, waterReadyAt = 0, instantGrows = 0 } } })
local r = H:Invoke("Rejoin", P.Name, seed)
waitReady()
task.wait(6) -- one growth tick
local s1, s2 = slotModel(1), slotModel(2)
return r .. string.format(" | s1 crop=%s lbs=%s ripe=%s | s2 crop=%s lbs=%s ripe=%s",
	tostring(s1:GetAttribute("Crop")), tostring(s1:GetAttribute("WeightLbs")), tostring(s1:GetAttribute("Ripe")),
	tostring(s2:GetAttribute("Crop")), tostring(s2:GetAttribute("WeightLbs")), tostring(s2:GetAttribute("Ripe")))
```
PASS: s1 weight about floor(40*sqrt((60 + 28800 + online seconds)/60)) = 877-878 lbs (credit capped at 8 h, not 10 h)
and ripe; s2 (future plantedAt) not ripe, weight 0-1 (future accruedAt clamped, no credit).

## D3: daily gift calendar (claim is a client remote)

Server: `SS:SetAttribute("DevDayOffset", 0)`; seed `{ coins = 0, daily = { lastDay = 0, tile = 0 } }` with Rejoin;
read `attrs("GiftReady", "GiftTile", "Coins")`.
Client: `game:GetService("ReplicatedStorage").Remotes.Gift_Claim:FireServer()`; server reads GiftTile/Coins.
Repeat (1.2 s apart, the Gift_Claim cooldown is 1 s) for: same day again; `DevDayOffset` 1; 1 again; 3 (a skipped day); then 4..8.
PASS: tile 1 (+150 coins), same day no change, day 1 tile 2 (+2 Lumina seeds), no double claim, day 3 tile 3 (+2,500;
the calendar pauses, never resets), days 4..7 tiles 4..7, day 8 tile 1 again (loop).

## D4: receipt idempotency and the loading wait

Server (Store mode from D1, or Memory):
```lua
waitReady()
local c0 = P:GetAttribute("Coins")
local a = H:Invoke("Receipt", P.Name, "CoinsS", "drill-d4-1")
local c1 = P:GetAttribute("Coins")
local b = H:Invoke("Receipt", P.Name, "CoinsS", "drill-d4-1")
local c2 = P:GetAttribute("Coins")
return string.format("%s / %s | coins %s -> %s -> %s", a, b, tostring(c0), tostring(c1), tostring(c2))
```
PASS: first PurchaseGranted with +3,000; second "already in ledger" and coins unchanged.
Loading wait (reviewer's drill): `H:Invoke("FailNext", 2)`, `task.spawn(function() H:Invoke("Rejoin", P.Name) end)`, `task.wait(0.2)`,
then `H:Invoke("Receipt", P.Name, "CoinsS", "drill-load-1")` returns PurchaseGranted once DataState is Ready, +3,000 once.
Session restart (Store mode): Receipt "drill-d4-1" again is still "already in ledger".

## D5: game passes

Server: `H:Invoke("PassGrant", P.Name, "ExtraSlot")` then read `attrs("Pass_ExtraSlot", "SlotsUnlocked")` and slot 5's Unlocked;
`H:Invoke("PassGrant", P.Name, "Growth2x")` then `Pass_Growth2x`.
Edit before a new session: `game.ServerStorage:SetAttribute("DevOwnedPasses", "BrassCan")`; in Play, `Pass_BrassCan` is true at join.
PASS: ExtraSlot opens slot 5 at once; Growth2x and BrassCan attributes true; a planted, unlocked slot harvests while other slots are locked (a slot that is itself locked cannot be harvested: onHarvest requires isUnlocked, v1 behaviour; wording corrected 2026-10-15 from reports/v2/118 #2).

## D6: restock determinism

Server, session A: `local w = workspace:GetServerTimeNow() // 300; return H:Invoke("Stock", w) .. " || " .. H:Invoke("Stock", w + 1) .. " || " .. H:Invoke("Stock", w + 2)`
(use os.time() // 300 if the hook expects server os.time windows). Session B (after Stop/Play): the same chunk with the same w.
PASS: identical strings; Patch listed with 6 in every window.

## Cleanup (before release)

Edit: remove `DevDataMode`, `DevStoreTag`, `DevDayOffset`, `DevOwnedPasses` from ServerStorage; `scripts/Uninstall.luau` removes AgentHelpers.
