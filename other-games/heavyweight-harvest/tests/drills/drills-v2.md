# Giant Pumpkin drills for v2 Drop 1 (Game Master)

D1-D6 are `drills.md` unchanged (common server prelude included). Drop 1 re-runs all six; D4 and D5 matter
most because MonetizationService gained one analytics line. D7-D9 are new (architecture-v2, Drills). Every
session is a local Studio Play of Giant Pumpkin Weigh-Off (studio_id 03036d08-6b45-4588-920b-ff86d4e10f7a).
The test account is the creator, so it owns all three passes (2x growth, +1 slot, Brass Can).

## Sessions

| Session | Edit before Play | Drills |
|---|---|---|
| S1 | `DevDataMode "Store"`, `DevStoreTag "v2a"` (store `GiantPumpkinPlayer_v1_Studio_v2a`, never the live store) | D2, D3, D4, D5, D6 (windows A), then D1 seed + SaveNow last |
| S2 | same | D1 read-back, D4 ledger still holds `drill-v2-d4-1`, D6 (same windows) |
| S3 | DevDataMode and DevStoreTag removed (Memory: a new profile) | D8 (scripted walkthrough, gift, receipt), D9 signs, D7, D9 welcome back |

Cleanup after S3: no `Dev*` attribute left on ServerStorage (preflight checks it).

Client prelude (Client datamodel), used by D7-D9 to see what the server tells the client:

```lua
local R = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local g = _G :: any
if g.ZZ_NoteConn then g.ZZ_NoteConn:Disconnect() end
g.ZZ_Notes = {}
g.ZZ_NoteConn = R.Ui_Notify.OnClientEvent:Connect(function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(g.ZZ_Notes, table.concat(parts, ","))
end)
return "listening"
```

Server helper (after the drills.md prelude): stand next to a slot, since harvest, plant and water need the
character within `Garden.ReachStuds` (16) of the slot's PromptAnchor.

```lua
local function standAt(i)
	local anchor = slotModel(i):FindFirstChild("PromptAnchor", true)
	P.Character:PivotTo(CFrame.new(anchor.Position + Vector3.new(0, 3, 5)))
end
```

## D7: ribbons

Each case: Rejoin with the seed, `standAt(1)`, then the client fires `R.Garden_Harvest:FireServer(1)` and
the server reads `Coins`, `Heaviest` and `H:Invoke("Analytics", 6)` (the Sale and Ribbon lines carry the
amounts and ending balances); the client reads `g.ZZ_Notes` for the RibbonEarned rows.
`growthSec` gives the weight: lbs = floor(growthK * sqrt(growthSec / 60)), Patch growthK 40, Atlantic 120.

```lua
waitReady()
local now = os.time()
local seed = HttpService:JSONEncode({ coins = 0, tutorialStep = 6, goldenDone = true, seeds = { patch = 3 },
	records = { heaviestLbs = 90, heaviestCrop = "patch", heaviestMutation = "", harvests = 3, coinsEarned = 0 },
	slots = { s1 = { crop = "patch", plantedAt = now - 600, growthSec = 600, accruedAt = now,
		waterReadyAt = 0, instantGrows = 0 } } })
local r = H:Invoke("Rejoin", P.Name, seed)
waitReady()
standAt(1)
return r .. " | " .. attrs("Coins", "Heaviest") .. " lbs=" .. tostring(slotModel(1):GetAttribute("WeightLbs"))
	.. " ripe=" .. tostring(slotModel(1):GetAttribute("Ripe"))
```

| Case | Seed (records / slot 1) | Expected |
|---|---|---|
| a | heaviestLbs 90 / patch, growthSec 600 (about 126 lbs) | coins = sale + 100; one RibbonEarned (ordinal 1); Heaviest = the weight |
| b | heaviestLbs 300 / patch, growthSec 2540 (about 260 lbs) | sale only, no RibbonEarned, Heaviest 300 |
| c | heaviestLbs 2500 / atlantic, growthSec 40042, plantedAt now - 40042 (about 3,100 lbs) | sale + 3,000 only (ordinal 6) |
| d | after case a: plant patch in slot 1 from the client, harvest when Ripe | sale only, no RibbonEarned, Heaviest unchanged |

## D8: analytics

S3 starts with a new profile (Spawn is step 1). Walk the onboarding through the real remotes from the client
(standAt between steps): `Garden_Plant(1, 1)`, `Garden_Water(1)`, wait for Ripe, `Garden_Harvest(1)`,
`Shop_BuySeed(<the Patch card's stock index>)`, `Garden_Plant(1, 1)`; then `Gift_Claim()`; then on the server
`H:Invoke("Receipt", P.Name, "CoinsS", "drill-v2-d8-1")`. Then `H:Invoke("Analytics", 50)`.
Expected: onboarding 1-6 each once and in order; Sale_patch (Source, Gameplay); Seed_patch (Sink, Shop);
Gift_Day1 (TimedReward); CoinsS (IAP) with endingBalance equal to the Coins attribute; nothing sent to
AnalyticsService in Studio (the log says so).

## D9: welcome back and signs

Signs (S3, before any harvest, then after the D8 harvest):
- a patch nobody owns: its FreeDecor stands in it and none of its PriceSigns is shown;
- the owner's next bought slot (slot 2 with slotsBought 0) shows its sign, slots 3 and 4 do not; after
  `Shop_BuySlot()` (enough coins), slot 3 shows and slot 2 is a plot (Slots.SlotPrices {0, 300, 3000,
  50000, 0}: slot k needs slotsBought >= k - 1; corrected 2026-10-15 from reports/v2/118 #1);
- slot 5 (the pass plot): this account owns ExtraSlot, so slot 5 is open and its sign is hidden. The
  not-owned branch (hidden at 0 weigh-ins, shown from 1) cannot run with this account in Studio:
  `GardenService.signShownFor` is checked by reading, and the live game shows it to players without the pass.

Welcome back (S3, last):

```lua
waitReady()
local now = os.time()
local seed = HttpService:JSONEncode({ coins = 500, tutorialStep = 6, goldenDone = true, lastSeen = now - 3600,
	slots = { s1 = { crop = "patch", plantedAt = now - 3600, growthSec = 600, accruedAt = now - 3600,
		waterReadyAt = 0, instantGrows = 0 } } })
return H:Invoke("Rejoin", P.Name, seed)
```

Expected (client, within a few seconds): a WelcomeBack row in `g.ZZ_Notes` for slot 1 with the gain; the
slot-1 proxy under `Workspace.ClientFx.Proxies` has `AwayGainLbs` > 0; `Workspace.Map.Hub.People.Host` has
`LastLineKey` "HostWelcomeBack".
