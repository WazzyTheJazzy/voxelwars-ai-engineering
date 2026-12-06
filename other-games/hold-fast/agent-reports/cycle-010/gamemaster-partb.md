=== GAME MASTER: Customize walkthrough Part B (cycle 10, Build Order M3 steps 7d-7f) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST, placeId 111785691949117), 2026-09-28

7d, in Edit:
- DevSeedJson (Part A) cleared.
- The read-only probe on the Studio probe store (never the launch store), `DataStoreService:GetDataStore("HoldFastPlayer_v1_Studio_probe"):GetAsync("probe")`, returned `ok=true result=nil`.
- Set:
  - DevDataMode = "Store";
  - DevStoreTag = "c10r1" (the first Store tag used this cycle);
  - DevSeedJson = {"tutorialComplete":true,"fightComplete":true,"loadout":{"hullPaint":"KelpGreen","sails":"Sky","figurehead":"Turtle","flag":"Wave"}}.

7e, computer-player call 2 (session 1; reports/cycle-010/computer-player-b.md): Level completed: yes.
- Boot line: `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c10r1)`.
- The seeded look loaded at +6 s: KelpGreen/Sky/Turtle/Wave, parts=176.
- The Shipwright equip of SunGold gave `stripe=SunGold port=e0a526`, with the other three unchanged.
- Then Stop, which runs BindToClose.

7f, Game Master session 2 (the Part B proof):
- Session 1 console, read in Edit before starting: only the store line and Studio's VirtualInput notes. No `release cut by close` and no `release refused`.
- Start play. The Loadout snippet at the first read (Ready already at the read, before any movement):
  `mode=DataStore data=Ready | stripe=SunGold sails=Sky figure=Turtle flag=Wave | port=e0a526 stbd=e0a526 sail=7fc4ec half=7fc4ec furled=7fc4ec flagColor=3e8e5e figId=Turtle flagId=Wave fig=UnionOperation@0.00,4.00,-34.50 size=4,4,5 weld=true figs=1 emblem=-0.00,42.50,0.00 emblems=1 | parts=176 welds=171 motors=4 owner=server | tutStep=9 tut=true fightStep=6 fight=true course=true gate=4 sunkAttr=0 open=nil health=100/100`
- Client: `data=Ready tutPanel.Visible=false guideCue=Off beacon=false`.
  - beacon=false is by design: the beacon shows only while every slot is at its default (ShipwrightController refreshBeacon, allDefaults()), and this player has customized. Part B's read list does not include the beacon.
- The expected values all match: SunGold/Sky/Turtle/Wave with port=e0a526, `tutStep=9 tut=true fight=true course=true`, TutorialPanel hidden and GuideCue Off. The seed was not re-applied, because the store already held the key.
- VERDICT: PASS. The loadout persists across a real Stop and Play on a Studio DataStore.
- Session 2 console: only `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c10r1)`, with no warning.

Step 6: play stopped; in Edit, all three attributes cleared. ServerStorage reads `ssAttrs=[] devhooks=false` (AgentHelpers still installed for call 3).
The launch store HoldFastPlayer_v1 was never opened from Studio.
