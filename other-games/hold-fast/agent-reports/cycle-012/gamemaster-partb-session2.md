=== GAME MASTER: Part B session 2 (cycle 12 Charts, Build Order step 7f) ===
2026-09-29, Studio c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST). Studio DataStore, tag c12r1 (first use this cycle), seed S (today 20725).

Before: the read-only probe (a pcall GetAsync of key `probe` on HoldFastPlayer_v1_Studio_probe) returned ok=true value=nil, so persistence runs on the Studio store. computer-player call 2 (session 1) ended with PROOF 1 (claim 20725, chart=150/rack/ship, data=Ready) and stopped without banking (computer-player-b.md).

1. Edit console after session 1's Stop: `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c12r1)` plus one Studio Assistant VirtualInput line. There is NO `release cut by close`.
2. Start play, recorder armed first: `recorder armed, run 1 toast=true fire=true counter=true`.
3. Server read after `data=Ready` (waited 1.1 s), verbatim:
   `today=20725 state=Done spot= point=nil mound=- | data=Ready tDone=true doubloons=0 banked=1 carrying=nil | moored=Harbor cargo=0 value=0 compass= | chart= | board=🏝 Treasure Isle / 🧰 Chart chest · 150 🟡 | dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true}`
   - state=Done, cargo=0, doubloons=0, no `chart=` entry: the unbanked chest went with the leave.
   - dev `"claim":20725`, and session 2's today=20725 equals session 1's PROOF 1 today=20725.
   PeekStore, verbatim:
   `{"ownedCosmetics":{"HarborBlue":true,"Gull":true,"Canvas":true,"Crew":true},"SCHEMA_VERSION":2,"loginDay":0,"upgrades":[],"fightComplete":true,"receipts":[],"loadout":{"hullPaint":"HarborBlue","flag":"Crew","cannonType":"Standard","figurehead":"Gull","sails":"Canvas"},"stats":{"robberies":0,"voyagesBanked":1,"protectedVoyagesLeft":3,"valueBanked":50,"shipsSunk":0,"chestsBanked":1,"timesRobbed":0},"_lock":{...},"ownedWeapons":{"Standard":true},"records":[],"graduated":false,"tutorialComplete":true,"loginStreak":0,"doubloons":0,"dailyClaims":{"Streak":20725,"Chart":20725}}`
   - SCHEMA_VERSION 2; dailyClaims holds both "Streak":20725 and "Chart":20725.
4. AgentControl.teleport to (6, 7.5, 222) (Game Master transport). Client: ChartPrompt.Enabled=true, ActionButton "🗺 Take map". ChartPrompt triggered (InputHoldBegin/End). After it: `state=Done spot=`, and the recorder shows `ChartDone:nil@1790690293.62;toast:Today's treasure is found! ⭐`. Dev Chart then reads `{"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true}`: the map is still absent, so no second Chart chest can be dug.
5. Stopped play; get_studio_state reads Edit. DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset are cleared, and ServerStorage has no attributes. AgentHelpers stays installed for computer-player call 3.

RESULT: PASS. The Chart claim survives a real Stop and Play on the Studio DataStore, and the same-day take is refused after the rejoin.
