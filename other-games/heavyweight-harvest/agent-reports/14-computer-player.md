=== TEST REPORT ===
Cycle: 1 (one-shot game "Giant Pumpkin"; goes Public this session)
Studio: 0615d94b-491d-46e4-a6a9-93a06fecb22a (place "Pumpkin Game", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/14-computer-player.md
Architecture: T-Interactive/games/giant-pumpkin/architecture.md
Task: play one bounded session as a brand-new player and complete the tutorial goal through the real controls (ProximityPrompts by key, GUI buttons by click), verifying the win server-side
Walkthrough: plant, water, harvest and sell, buy a seed and replant so the tutorial completes; win signal Players.<name> attribute TutorialStep = 6 within 6 s of the last step (backup PumpkinsSold >= 1)

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.Partydude896 attribute TutorialStep = 6 (backup: attribute PumpkinsSold >= 1)
- Observed (Server snapshot, round 13, after the step-7 PlantButton click in round 12): unmodified GameStateBridge.snapshotJson, "timestamp":1791742692, fragments copied verbatim: `"SlotsUnlocked":2,"TutorialStep":6,"Pass_Growth2x":true,"ShopBought_jarrahdale":0,"DataState":"Ready"` and `"Seeds_atlantic":0,"PumpkinsSold":1,"Idx_atlantic_plain":0` and `"recentErrors":[]`. The final snapshot (round 23, "timestamp":1791743022) repeats `"TutorialStep":6`, `"PumpkinsSold":2`, `"DataState":"Ready"`, `"recentErrors":[]`. A read-only server-side attribute logger (signal connections, nothing written to the game) recorded the transition: `{"v":5,"t":1791742655,"c":58794.84,"n":"TutorialStep"}` then `{"v":6,"t":1791742659,"c":58798.85,"n":"TutorialStep"}`, 4.01 s apart (limit 6 s).
- Match: yes
- Game responded: the client toast "Pumpkins keep growing while you're away 🌙" appeared (client observer log: `{"t":1791742659,"k":"Toast+Toast visible=true","d":["Pumpkins keep growing while you're away 🌙"]}`, the same second TutorialStep became 6); the guide CueLabel cleared to ""; the second pumpkin P1_S1 was growing in Slot1 (Crop "patch", Seeds_patch 1 -> 0).
- Pre-session state: fresh (round 1 snapshot: TutorialStep 0, Coins 0, PumpkinsSold 0, Seeds_patch 1, DataState "Ready", PatchIndex 1, Patch1.OwnerUserId 45671162 = my userId)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (-40.0, 4.6, -40.0) -> (-43.1, 4.6, -40.0), 3.1 studs; later 13 studs through the Patch1 gate and a 40+ stud walk to the hub stall)
- user_keyboard_input: WORKS (round 2: (-43.1, 4.6, -40.0) -> (-48.5, 4.6, -55.0), 15.9 studs from W held 1 s; E and R key presses drove the prompts in rounds 4, 6, 7, 11, 14, 22)
- Committed line (round 2): # TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH
- Mode used: BOTH (navigation for every move, keyboard for E and R, mouse by instance path for every GUI button)
- Rounds spent on movement diagnosis: 0 (rounds 1-2 were the audit itself)
- AgentControl fallbacks: - None (AgentControl.log() returned 0 entries at the end; no teleport, moveTo, resetCharacter or Client InputHoldBegin was used)

ROUTE TAKEN:
- Planned: spawn at Hub.SpawnLocation -> server arrival at Patch1.Gate.ArrivalPoint (-40, 4, -40) -> (-44, 4, -40) -> E Plant + PlantButton -> R water -> wait Ripe -> E harvest -> ShopButton + Row_patch.BuyButton + CloseButton -> E + PlantButton -> TutorialStep 6
- Actual:
  - Patches/Patch1 (rounds 1-19): arrival by the server pivot at (-40.0, 4.6, -40.0) within 3 s of the start call (round 1); round 3 back at the aisle point (-44.2, 4.6, -40.8), 4.7 studs from Slot1.PromptAnchor; step 2 round 4 (E -> SeedPicker visible); step 3 round 5 (PlantButton -> Crop "patch", TutorialStep 1, model Workspace.Runtime.Pumpkins.P1_S1); step 4 round 6 (R -> TutorialStep 2); step 5 round 7 (E -> TutorialStep 3, PumpkinsSold 1, Coins 80); step 6 rounds 8-10 (ShopButton, BuyButton -> Seeds_patch 1, TutorialStep 4, Coins 60, CloseButton); step 7 rounds 11-12 (E, PlantButton -> TutorialStep 5 then 6); win read at round 13. GOAL REACHED AT ROUND 12.
  - Extra coverage after the win (rounds 14-22, beyond the Walkthrough): harvest #2 with live observers (14); mid-session console and screenshot (15); Gift panel and claim (16-17); Index panel (18); Store panel read only, no Buy clicked (19); walk Patch1 gate -> FairPaths WestPath -> Hub plaza -> SeedStall (20-21); stall ShopPrompt E opens ShopPanel (22). Round 23: final snapshot, console, stop.
  - No zone INCOMPLETE; nothing time-boxed.

ROUND BUDGET:
- Rounds used: 23/30 | wall clock: about 12.5/40 min (server os.time 1791742270 est. start -> 1791743022 final snapshot; the Game Master's 40-minute box; the 30-minute box in the agent file also held) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0

DEATHS: 0 total
- None (no damage exists in the game; health 100/100 in every snapshot)

WHAT WORKED:
- Join and arrival: within 3 s the server had set DataState "Ready", PatchIndex 1, TutorialStep 0, Seeds_patch 1, Patch1.OwnerUserId = my UserId, and pivoted the character to (-40, 4.6, -40) facing Slot1's soil (lookVector (-0.3, 0, -0.9)). The client rendered (RenderStepped 52 frames in 2 s, viewport 1651x1153).
- Prompts and keys: Slot1 ActionPrompt enabled with text "Plant" only at the empty slot, WaterPrompt only while planted, ActionPrompt text "Harvest" only once ripe; Slot 2's Unlock prompt read en=false at round 3 and every E press acted on slot 1 (Slot2's PromptAnchor is 6.2 studs away against 4.7 for Slot1); the PromptAnchor was on-screen each time (round 3: (905, 697), z 17.2). E and R by user_keyboard_input worked; no InputHoldBegin was needed.
- Plant: PlantButton click -> Crop "patch", TutorialStep 0 -> 1, Seeds_patch 1 -> 0, P1_S1 (Model) created, SeedPicker closed, cue "Water".
- Water: R -> TutorialStep 2, WaterReadyAt = now + 50 s (60 s cooldown), WeightLbs 19 -> 71, Ripe true about 35 s after planting (walkthrough said at most 40 s).
- Harvest #1: E -> TutorialStep 3, PumpkinsSold 1, Coins 80, Heaviest 80, ScaleDisplay "Partydude896 / 80 lbs", Records Board row 1 "1. Partydude896: 80 lbs Patch Pumpkin", Index Idx_patch_plain 80, slot cleared (WaterReadyAt kept).
- Shop by button: ShopPanel opened ("Next delivery 3:48", Row_patch "20 / x6 left", unaffordable rows dimmed, sold-out rows hidden); BuyButton -> Seeds_patch 1, TutorialStep 4, Coins 80 -> 60 (-20), ShopBought_patch 1, row "x5 left".
- Replant: E, PlantButton -> TutorialStep 5 then 6 after 4.01 s, toast "Pumpkins keep growing while you're away" captured live (full text with moon glyph in GOAL VERIFICATION).
- Guide cue sequence read from CueLabel: Plant -> Water -> Harvest -> "Buy a seed at the stall" -> Plant -> cleared; the 10-minute come-back cue "Plant a (moon) seed before you go" appeared at about 10 min.
- Harvest #2 (observed live because harvest #1's transients were shorter than my tool round-trip): ScaleShow model Show_45671162 (Runtime.Pumpkins -> ScaleShow, removed 8 s later), HarvestCard visible for 4 s ("54 lbs!", "Patch Pumpkin", "+54"), Coins 60 -> 114, PumpkinsSold 2, Heaviest unchanged 80, ScaleDisplay "Partydude896 / 54 lbs". 54 lbs matches floor(40 * sqrt(112 / 60)) for 112 s of growth credit.
- Gift: panel shows Day 1 highlighted, CheckLabels hidden until claimed; Collect Day 1 -> Coins 114 -> 264 (+150), GiftReady false, GiftTile 1, toast "Day 1 gift collected", button "Next gift tomorrow", tile 1 check visible.
- Global restock fired on schedule at NextRestockAt 1791742800: toasts "Fresh seeds at the stall" and "Jarrahdale seeds at the stall"; the per-window purchase limit reset (stall showed Patch Pumpkin x6 left again).
- Index panel: "Index 3%", 28 cells each with a populated ViewportFrame (real recoloured art, no silhouettes), "Patch Pumpkin 80 lbs" in the Plain cell, the Harvest Festival 2026 column present.
- Store panel (read only, nothing clicked): the 3 passes show "Owned" (R$ 240 / 200 / 120), the 4 developer products show Buy (R$ 40 / 120 / 320 / 32); no random or gambling-style item; no purchase prompt was triggered.
- World connectivity: Patch1 gate -> WestPath -> Hub plaza -> SeedStall walked with character_navigation (two hops), ended at (-0.9, 4.6, -9.3), 6.1 studs from SeedStall.Counter; ShopPrompt "Shop / Seed Stall" enabled and on-screen; E opened the ShopPanel.
- Kid safety: no TextBox anywhere in PlayerGui (ClientUiQuery round 4: textBoxes []); every visible button reported touchTargetOk true; no damage, no horror, no gambling reveal seen.
- Numbers differ from the walkthrough baseline only because the Studio account owns all 3 passes (Pass_Growth2x, Pass_ExtraSlot, Pass_BrassCan true at round 1): harvest #1 gave 80 lbs / 80 coins instead of about 49. The TutorialStep 6 proof is unaffected.
- Method note: the HarvestCard (4 s), toast (4 s) and ScaleShow model (8 s) are shorter than the 10-25 s between MCP calls. For harvest #1 my client poll started after they were gone (card and ScaleShow not seen live); I then armed read-only observers (signal connections that append to a table in `shared`, one on the Client, one on the Server; no instance, attribute or script was written) and observed every later transient. Step 5's "HarvestCard visible, one model under ScaleShow" is therefore verified on harvest #2, which uses the same Garden_Harvest path; harvest #1 itself is verified by its server effects (TutorialStep 3, PumpkinsSold 1, Coins 80, ScaleDisplay, Records Board).

BUGS FOUND:
- None

Issues Found:
- None

Console: clean (only the info line "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" at start, round 15 and round 23; no error or warning; GameStateBridge recentErrors [] in every snapshot)
Screenshots: 5 taken, 0 timed out (arrival, post-win HUD, Gift panel, Index panel, Store panel). Visual note, not filed as an issue: in the arrival frame (screenshot 1) the camera sits at the gate arch, so the orange gate post, a lantern post and the cream OwnerSign fill the right third and lower middle of the frame and partly cover the avatar; one capture at one camera angle, cosmetic. BillboardGuis are not drawn by screen_capture, so the guide arrow was verified only through the CueLabel text and prompt state.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes   (ServerStorage.AgentHelpers.GameStateBridge and AgentControl present after the stop; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes
