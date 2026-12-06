=== TEST REPORT ===
Cycle: 19
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-019/computer-player-cr.md
Architecture: gamemaster/architecture.md
Task: call CR, Build Order "M5d1 Crew core (cycle 19)" step 7: join a Studio synthetic captain's crew on a lit open-sea server, sail on its ship, and earn a crew share of its bank
Walkthrough: "Crew core walkthrough (M5d1, cycle 19)": goal = a crew share of the captain's bank; win signal = Players.<name> attribute Doubloons == D0 + 275 and DH("CrewBankLast") = `bank total=550 n=2 share=275 captain=-1001:275 members=<UserId>:275 skipped=none sum=550`

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): `Players.<name>:GetAttribute("Doubloons")` == D0 + 275 (D0 = 100, so 375), and `DH("CrewBankLast", "<name>")` = `bank total=550 n=2 share=275 captain=-1001:275 members=<UserId>:275 skipped=none sum=550`
- Observed (Server, round 12 of the session, 0.3 s after `DH("CrewBank", "Partydude896")`; the same read ran inside the 2 s window of step 6):
  - `CrewBank=bank total=550 n=2 share=275 captain=-1001:275 members=45671162:275 skipped=none sum=550 (clock 313845.76, 0.00s)`
  - `AFTER(+0.3s) Doubloons=375 CargoCount=0 CargoValue=0`
  - `CrewBankLast=bank total=550 n=2 share=275 captain=-1001:275 members=45671162:275 skipped=none sum=550`
  - Before the bank (same chunk): `Doubloons=100 MooredAt=Harbor CargoCount=2 CrewBankLast=none` (D0 = 100, read at step 1 and again here).
  - Session read after: `"doubloons":375 ... "valueBanked":375 ... "voyagesBanked":2 ... "chestsBanked":1` (before: doubloons 100, valueBanked 100, voyagesBanked 1, chestsBanked 1).
  - The Client read 13 s later: `Doubloons(client)=375`, `Rival_1.CargoCount(client)=0`.
  - Final GameStateBridge snapshot, `players[1].attributes`: `"Doubloons":375`, `"CrewShipId":"Rival_1"`, `"AtHelm":false`; `"recentErrors":[]`.
- Match: yes (375 == 100 + 275, and the CrewBankLast line is character-for-character the expected one with UserId 45671162)
- Game responded: toast 46 (CrewShare) reached the client 0.08 s after the CrewBank call (`46@313845.84` vs the call at 313845.76); Rival_1 `CargoCount` 2 -> 0; the HUD Doubloons counter read 375 in the screenshot.
- Pre-session state: fresh (before any action: `Doubloons=100`, `role=none`, `CrewBankLast` not yet read; the first read of CrewBankLast, `none`, was in step 6 before the bank)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0, 8.64, 232) -> (0, 7.64, 222.67), 9.4 studs)
- user_keyboard_input: WORKS (round 2: W held 1 s, (0, 7.64, 222.67) -> (0, 7.64, 206.27), 16.4 studs)
- Mode used: BOTH (`# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH`)
- Rounds spent on movement diagnosis: 0 (the two audit rounds were the normal route-start, and I walked back to HarborSpawn (0, 5, 232) by character_navigation before step 2)
- AgentControl fallbacks: - None. No teleport, moveTo, resetCharacter or setWalkSpeed.
  - The rival hatch and helm stand points were reached by character_navigation to the world-space conversion of the rival-local point (Rival_1 was moored with the anchor down). The Terms' AgentControl.teleport path was not needed.
  - The Crew hold fallback was not needed either: E triggered on the first press at both prompts.

ROUTE TAKEN:
- Planned: HarborSpawn (step 1) -> Respawn berth 3, SpawnRival (apron away and back) (2) -> CrewJoinRival (3) -> ReturnButton click boards Rival_1 (4) -> hatch stand point rival-local (3, 8, -2), E on BankPrompt (5) -> CrewBank (6) -> helm stand point (3, 11, 24), E on HelmPrompt (7) -> R, W, speed read (8) -> S, R, Space (9) -> stop play (10)
- Actual, step by step (clock = os.clock, shared by the Server and Client in local Play):
  - Step 1 (HarborCove, HarborSpawn): the Render snippet read 37/s and the Toast log arm ran in the first Client round after Game Started. At gameTime 15.23: `mode=OpenSea live=true role=none`, `DataState=Ready`, D0 = 100.
  - Step 2: from HarborSpawn (0, 8.64, 231.19, aboard ""), `Respawn=Ship_45671162 berth=3`; apron away (0, 52, 5000); `SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`; apron back (0, 52, 120). Rival_1 hull (-65.0, 0, 110.0), own hull (-25.0, 0, 110), 137.8 studs from the player.
  - Step 3: `CrewJoinRival=joined captain=-1001 ship=Rival_1 size=2`; CrewShipId = Rival_1 at +0.00 s; toasts `"49"` (`49@313794.67`, 0.08 s after the call). Crew HUD read (render 37): `crewShipId=Rival_1 aboard= marker=Workspace.Ships.Rival_1.MastFlag cargo=true/🧰 2/6 · 🟡 550 ownHelmPrompt=false`. This matches the walkthrough exactly. Rival_1 `MooredAt` read nil at this instant and `Harbor` by step 5.
  - Step 4: one Client round with the Render snippet (37) and `ReturnButton.Visible=true text="⤴ Ship"`. One left click on `LocalPlayer.PlayerGui.ShipHud.ReturnButton` (instance path) -> `AboardShipId="Rival_1"`, Activated at 313809.39, aboard at 313809.50 (0.11 s). The player landed on Rival_1's deck at rival-local (-0.02, 8.64, 4.99).
  - Step 5: character_navigation to the hatch stand point -> local (2.61, 8.64, -1.21), 7.1 studs from the prompt (MaxDist 8, Hold 1, Key E, Enabled true). The Render snippet (37) ran in the same round; then E held 1.5 s -> toasts `"49,48"` (`48@313835.70`) and Rival_1 `CargoCount(client)=2`.
  - Step 6: `DH("CrewBank")` -> the proof line (see GOAL VERIFICATION); toasts `"49,48,46"`; Rival_1 `CargoCount` 0; Doubloons 375.
  - Step 7: character_navigation to the helm stand point -> local (2.30, 11.64, 23.48), 4.7 studs from the prompt (MaxDist 10, Hold 0, Enabled true). The Render snippet (37) ran in the same round; E held 1.5 s -> `AtHelm=true Helmsman=45671162 seat=HelmSeat SailNotch=0 AnchorDown=true`.
  - Step 8: the Render snippet (36), then R, wait 3 s, W once. R was stamped at 313885.41 (toast 4 "Raising anchor" at 313885.47, AnchorDown=false at 313887.48). W at 313888.53 -> `SailNotch=1@313888.59` (+0.06 s). At W+8.00 s: `Speed=12.00 SailNotch=1 AnchorDown=false`, Rival_1 z = 37.5 (it started at 110, so 72.5 studs north).
  - Step 9: the Render snippet (37), then S, wait 300 ms, R. S at 313906.02 -> `SailNotch=0@313906.07`; R at 313906.43 -> `AnchorDown=true@313906.46` (0.03 s after the R). The poll read `AnchorDown=true @+0.00`, Speed 9.89 and falling, Rival_1 z = -82.0, AtHelm still true. Space at 313914.88 -> `AtHelm=false Helmsman=0 seat=nil`, hp 100.
  - Step 10: start_stop_play false; get_studio_state: Edit only.
- All ten steps ran. No zone was time-boxed.

ROUND BUDGET:
- Rounds used: about 21/30 (a round is one action plus its read) | wall clock: about 10/25 min (the stamped play ran 313730.82 to 313916.58 = 186 s; the rest was reading and tool round-trips) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0

DEATHS: 0 total
- None. Health read 100 at every Server read. The player swam nowhere.

WHAT WORKED:
- Studio join: `CrewJoinRival` returned `joined captain=-1001 ship=Rival_1 size=2` on the first try after the apron moves; CrewShipId replicated at +0.00 s; toast 49 reached the client in 0.08 s; the HUD (marker on Rival_1.MastFlag, cargo label `🧰 2/6 · 🟡 550`, own HelmPrompt hidden) switched to the crew ship.
- Return: ReturnButton was visible from 138 studs away and one click boarded Rival_1 in 0.11 s.
- Member banking: a crew member's E on `Rival_1.HoldHatch.BankPrompt` fired the captain-banks toast (48) and left the rack at 2 chests (a member does not bank). `CrewBank` then split 550 into 275 (captain -1001) and 275 (the member), with `skipped=none`; the share arrived in PlayerData within 0.3 s and the Client's Doubloons attribute and the HUD counter read 375.
- Crew helm: a member could take Rival_1's helm (`Helmsman` = the player's UserId, HelmSeat), raise the anchor (R), set sail notch 1 (W), reach `Speed=12.00`, brake to notch 0 (S), drop the anchor (R) and leave the helm (Space).
- The prompts: BankPrompt reach 8 and hold 1, HelmPrompt reach 10 and hold 0, both with Key E and Enabled=true for a member (so the HUD shows a member those prompts); both fired on a plain key press with no camera facing and no Crew hold.
- Final Crew read: `role=member ... own=Helm:false,...,Bank:false ... served=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:false ... synthPaid={"-1001":275} hops=0 ... shipFor=Rival_1`.
- Render gate: 37, 37, 37, 37, 37, 36, 37 per second in the gated rounds (no throttling, no VOID row); studio-front2.ps1 was not needed.
- Console: no CrewService, BankService, BoardingService or HelmService line, no error and no warning from the game.

BUGS FOUND:
- None

Issues Found:
- None

Console: clean for the game. Three `[Roblox][sabuiltin_Assistant...TestAutomationUtils] VirtualInput::SendMousePosition: position (...) hits CoreGUI.` lines at (129.1, 147.8), (198.9, 196.4) and (265.9, 242.9), which are the known Studio tool line from the one `user_mouse_input` click (the ReturnButton click still fired Activated). Full console at the end: `PlayerData: mode Memory`, `[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff`, `[HF-M5] Hint u=45671162 ids=0 listed=0`, then the three tool lines. No `[AgentControl]` line (no fallback used).
Screenshots: 2 taken, 0 timed out
- Screenshot 1 (round 1): the pier at HarborSpawn, HUD `100`, own ship at berth 3 on the left.
- Screenshot 2 (after step 9): the Rival_1 deck, anchor down, HUD `375`, helm prompt "Take helm" showing, compass `000° Speed 0`.

Observations (outside the expected lines; no verdict, for the Game Master):
- Test aids used (read-side, in the play datamodel; gone at stop): a Client `Ui_Notify` stamp listener (`<index>@<os.clock>` into the client attribute M5ToastTimes); ReturnButton.Activated and AboardShipId stamps; a UserInputService key stamp listener for R, W, S and Space (`CRKeys`); a Server watcher thread (`_G.CRLog`) that only reads Rival_1's SailNotch, AnchorDown and Speed; os.clock stamps and 1-3 s poll loops in the Server chunks. No Dev attribute was set or cleared by me.
- Step 8 timing was inside the walkthrough's 80 studs at W+8 s (z 110 -> 37.5). By my S press (about 17.5 s after W) Rival_1 was at z = -82.0 and still at Speed 9.89, so it coasted past the 80-stud mark as the Game Master's drill note predicted. It left through the cove mouth with no collision, and AnchorDown was still true 0.03 s after R.
- At the end the player is still a crew member on Rival_1 (`CrewShipId=Rival_1`, `AboardShipId=Rival_1`, standing at z about -57.7 on its deck). The walkthrough ends at Space, so the crew was not left; Stopping play discards it.
- Rival_1's `MooredAt` read nil in the first second after SpawnRival and `Harbor` by the ReturnButton boarding, so CrewBank (step 6) saw `MooredAt=Harbor` and never answered `refused moor`.
- The Edit state after stop: `ssAttrs=[DevSeedJson,DevServerMode]` (left for the Game Master to clear), AgentHelpers present, apron at (0, 52, 120).

WAITING ON AIDEN:
- None

AgentHelpers still installed: yes   (expected yes; the Game Master removes them before staging)

TWO-CLIENT TOOLING: none
PLAY SESSION STOPPED: yes
