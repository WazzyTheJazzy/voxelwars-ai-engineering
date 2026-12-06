=== CYCLE 19 PATCHES R2 ===
### M1: Header: who calls the crew DevHooks (finding 28)
<<<<<<< FIND
is the only caller of the crew DevHooks.
=======
calls the crew DevHooks in sessions H, CC and CM. Call CR's computer-player calls only the DevHooks its Setup names (Respawn, SpawnRival, CrewJoinRival, CrewBank, CrewBankLast and Crew).
>>>>>>> REPLACE

### M2: Header: step-8 list wording (finding 17)
<<<<<<< FIND
and amends M5e, M5f, M5g and Tooling;
=======
amends M5e, M5f and M5g, and adds one new Tooling row;
>>>>>>> REPLACE

### M3: Cycle-14 deferral annotated with Aiden's decision
<<<<<<< FIND
- The StudioTestService / Party Simulator multi-client probe → M5d, and only with Aiden's OK, because it changes a hard testing constraint.
=======
- The StudioTestService / Party Simulator multi-client probe → M5d, and only with Aiden's OK, because it changes a hard testing constraint. [Cycle 19: Aiden declined it on 2026-10-09 (option 1). See "Cycle 19".]
>>>>>>> REPLACE

### M4: Changelog records Aiden's decision (findings 32, Aiden's instruction)
<<<<<<< FIND
A real two-account crew is Aiden's M5g step (L15, written in M5d2). It is never quality-gate evidence. No two-client probe is planned.
=======
**Aiden's decision (2026-10-09, option 1).** Studio synthetic crewmates and rivals (bots) carry the M5d quality gates under the one-client testing rule. No two-client StudioTestService / Party Simulator probe runs, in M5d1 or in M5d2. Only a new recorded decision of Aiden's reopens it. The real two-player proof of crews is his M5g live test on the Private stage (L15, written in M5d2). It is never quality-gate evidence. It must cover the three things bots cannot:
- (a) a second real player's saved split share, read on that player's own DoubloonLabel after a rejoin, because PeekStore cannot be read live;
- (b) the invite as the second person sees it on their own screen (M5d2's UI);
- (c) a second avatar's physics aboard the crew ship (#7).

The decision is already in decisions.md (2026-10-09, commit 7f3e737).
>>>>>>> REPLACE

### M5: Why the laid-up rack is safe (finding 7)
<<<<<<< FIND
an empty laid-up rack in safe water has nothing to rob.
=======
his laid-up rack cannot be robbed, because it sits in safe water and the StealPrompt is closed inside the grown zone. While he serves, a chest let go home to him (releaseStolen) or a chart chest can still land on that rack. It stays there untouched, and he banks it after he leaves.
>>>>>>> REPLACE

### M6: Live-safety proof list: H4 and H6b (findings 12, 19)
<<<<<<< FIND
H4/H5 the cycle-18 bank and despawn parity verbatim; H6 Return parity from 124 studs);
=======
H4/H5 the cycle-18 bank and despawn parity, where H4's hold is the one-chunk Crew hold; H6 Return parity from 124 studs; H6b leave parity, where a Rejoin runs CrewService.clear first and no `Main: CrewService.clear failed` line appears);
>>>>>>> REPLACE

### M7: Live-safety proof list: call H covers sites 16-17 (finding 10)
<<<<<<< FIND
ladder, cannon prompt and command);
=======
ladder, cannon prompt and command, plus the loss drill's single `Leak:nil` (site 17) and `ShipSinking:16` (site 16));
>>>>>>> REPLACE

### M8: Live-safety proof list: diff-only sites (finding 13)
<<<<<<< FIND
Repair/Bail, placeOnDeath, the stolen-drop branch (open sea only), the SeatStation re-claim and the Leak/ShipSinking toasts rest on the diff, plus C1 and H1's verb parity.
=======
These rest on the diff, plus C1 and H1's verb parity: placeOnDeath (site 19), the stolen-drop branch (site 20, open sea only), the HelmService and SeatStation re-claims (sites 9 and 14), the onMemberLeft listeners (10 and 13) and countAboard's empty-deck branch (site 1). Call H's loss drill reaches Repair/Bail.
>>>>>>> REPLACE

### M9: Proof list: CM8b becomes CM5b (finding 14)
<<<<<<< FIND
CM (with CM8b: a member's shot ends the firing ship's grace;
=======
CM (with CM5b: a member's shot ends the firing ship's grace;
>>>>>>> REPLACE

### M10: Service tree: BankService row (finding 37)
<<<<<<< FIND
salvage, endProtection, isBusy
=======
salvage, endProtection, isBusy; [cycle 19, M5d1] the crew split (bankCrew and creditPart: CrewRules.bankShares, the captain first, the move-back), CaptainBanks, Studio devCrewBank/devCrewBankLast
>>>>>>> REPLACE

### M11: Service tree: StealService row (finding 37)
<<<<<<< FIND
ProtectedVoyages/ProtectedShot, the Studio RivalCarrier
=======
ProtectedVoyages/ProtectedShot, the Studio RivalCarrier; [cycle 19, M5d1] crew Protected (everyMemberProtected), the own/crewhop/interim crew grab refusals, Raided to playersOf, the firing ship's grace, ProtectedShot on ownProtection
>>>>>>> REPLACE

### M12: Bare M5d → M5d2 (finding 31)
<<<<<<< FIND
crew = the owner alone until M5d)
=======
crew = the owner alone until M5d2)
>>>>>>> REPLACE

### M13: Steal rules header (finding 37)
<<<<<<< FIND
The code is in Script Modifications, "Cycle 17" (M5c1) and "Cycle 18" (M5c2).
=======
The code is in Script Modifications, "Cycle 17" (M5c1) and "Cycle 18" (M5c2). Cycle 19's crew changes are in "Cycle 19" (SR, ST).
>>>>>>> REPLACE

### M14: Bare M5d → M5d2 (finding 31)
<<<<<<< FIND
M5d extends this to crews.
=======
M5d2 extends this to crews (one answering ship, CrewService.shipFor).
>>>>>>> REPLACE

### M15: Bare M5d → M5d2 (finding 31)
<<<<<<< FIND
M5d extends the test to the first victim's crew.
=======
M5d2 extends the test to the first victim's crew.
>>>>>>> REPLACE

### M16: Bare M5d → M5d2 (finding 31)
<<<<<<< FIND
banker.UserId` (crew from M5d)
=======
banker.UserId` (crew from M5d2)
>>>>>>> REPLACE

### M17: Grace end rule, Steal rules (finding 30)
<<<<<<< FIND
it ends at the owner's own grab or own cannon contact with a player ship.
=======
it ends at the owner's own grab, or when a ball from that ship touches a player ship. [cycle 19] It does not matter who fired: a member's shot ends the firing ship's grace (`endGrace(ownerKeyOf(firingShip))`).
>>>>>>> REPLACE

### M18: Grace end rule, Balance row (finding 30)
<<<<<<< FIND
The owner's own grab or cannon contact ends it early |
=======
It ends early at the owner's own grab, or when a ball from his ship touches a player ship ([cycle 19] whoever fired) |
>>>>>>> REPLACE

### M19: Headroom: SeatStation (findings 1, 11)
<<<<<<< FIND
| SeatStation | +174 | CrewService | +173 |
=======
| SeatStation | +174 | CrewService (ShipRegistry removed) | +174 |
>>>>>>> REPLACE

### M20: AboardShipId readers: AI provoke is unreachable (finding 6)
<<<<<<< FIND
  - AiShipService:600 provoke uses getShip(shooter): a member's shot on an AI ship targets his laid-up ship in safe water. Accepted for M5d1 and noted for M5e.
=======
  - AiShipService:600's provoke uses getShip(shooter), but a member can never reach it. isValidTarget requires Harbor mode (AiShipService:165), and crews exist only on the open sea, where HullService never lands a player ball on an AI ship. The only carry-over is the conditional note in the M5e row.
>>>>>>> REPLACE

### M21: StyLua: CrewService join signature (findings 2, 9)
<<<<<<< FIND
local function join(captainKey: number, captain: Player?, joinerKey: number, joiner: Player?): string
=======
local function join(
	captainKey: number,
	captain: Player?,
	joinerKey: number,
	joiner: Player?
): string
>>>>>>> REPLACE

### M22: StyLua: devRead writable (findings 2, 9)
<<<<<<< FIND
writable = if synth then synth.writable elseif mp then PlayerData.canWrite(mp) else false,
=======
writable = if synth
					then synth.writable
					elseif mp then PlayerData.canWrite(mp)
					else false,
>>>>>>> REPLACE

### M23: StyLua: init assert 1 (finding 2)
<<<<<<< FIND
assert(rows.LeaveGrabLockSeconds >= 0, "CrewService: Crew.LeaveGrabLockSeconds must be at least 0")
=======
assert(
		rows.LeaveGrabLockSeconds >= 0,
		"CrewService: Crew.LeaveGrabLockSeconds must be at least 0"
	)
>>>>>>> REPLACE

### M24: StyLua: init assert 2 (finding 2)
<<<<<<< FIND
Balance.Dev.CrewSynthKeyBase % 1 == 0 and Balance.Dev.CrewSynthKeyBase < Balance.Dev.RivalKeyBase,
=======
Balance.Dev.CrewSynthKeyBase % 1 == 0
			and Balance.Dev.CrewSynthKeyBase < Balance.Dev.RivalKeyBase,
>>>>>>> REPLACE

### M25: SeatStation: drop the dead ShipRegistry require (findings 1, 11)
<<<<<<< FIND
- In onOccupantChanged (:257-294), replace from
=======
- Delete `local ShipRegistry = require(script.Parent.ShipRegistry)` (:18). The re-claim at :275 was its only use (grep: 1 hit), and CrewService.canCommand reads the owner now. If it stays, Selene raises L2 `unused_variable`. ShipRegistry is still loaded by Main and BoardingService, so removing it has no side effect.
- In onOccupantChanged (:257-294), replace from
>>>>>>> REPLACE

### M26: StyLua: CargoService placeOnDeath (finding 2)
<<<<<<< FIND
if ship and CrewService.canCommand(player, ship, CrewService.Verb.Stow) and not isSinking(ship) then -- [cycle 19]
=======
if
  			ship
  			and CrewService.canCommand(player, ship, CrewService.Verb.Stow)
  			and not isSinking(ship)
  		then -- [cycle 19]
>>>>>>> REPLACE

### M27: StyLua: BankService member ProtectionOver (finding 2)
<<<<<<< FIND
task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, member, "ProtectionOver")
=======
task.delay(
  							Balance.Steal.ProtectionToastDelaySeconds,
  							notify,
  							member,
  							"ProtectionOver"
  						)
>>>>>>> REPLACE

### M28: StyLua: BankService move-back warn (finding 2)
<<<<<<< FIND
warn("BankService: a crew share could not move to the captain; " .. tostring(moveBack) .. " lost")
=======
warn(
  				"BankService: a crew share could not move to the captain; "
  					.. tostring(moveBack)
  					.. " lost"
  			)
>>>>>>> REPLACE

### M29: No-two-client check counts executed code, not prose (finding 15)
<<<<<<< FIND
At step 4 and at step 7, the Game Master greps every chunk it ran this cycle (its scratch chunk files) and every agent report in `gamemaster/reports/cycle-019/` for these names. The expected count is 0.
=======
Aiden declined the two-client probe on 2026-10-09. At step 4 and at step 7, the Game Master greps the code that it and the agents ran: its own scratch chunk files, and only the `lua` code fences inside this cycle's luau-scripter, roblox-playtester and computer-player reports. The expected count is 0. The design and prose files are excluded, because they discuss the declined probe by name: roblox-architect*.md, m5d-design-surveys.md, m5d-design-verification.md, gamemaster-log.md and the luau-reviewer reports.
>>>>>>> REPLACE

### M30: Playtester Test 2 lists the new modules' API (finding 36)
<<<<<<< FIND
BankService exports devCrewBank and devCrewBankLast; ShipRegistry exports devRivalShip.
=======
BankService exports devCrewBank and devCrewBankLast; ShipRegistry exports devRivalShip. CrewService exports Verb, shipFor, canCommand, membersOf, playersOf, inCrew, isMember, sameCrew, hopLocked, everyMemberProtected, bankPlan, devPay, onMemberLeft, clear, dev and init. CrewRules exports Verb, isVerb, canCommand, joinRefusal, bankShares and pairKey.
>>>>>>> REPLACE

### M31: H4 uses the one-chunk Crew hold (finding 19)
<<<<<<< FIND
**H4:** cycle 18's H4 bank parity verbatim. The PeekStore deltas are exact, and the toasts contain 18 and none of 46-53.
=======
**H4:** cycle 18's H4 bank parity, with one change to the hold:
         - Transport: `AgentControl.teleport` to own-local (3, 8, -2), that is `Ship_<uid>.HullRoot.CFrame:PointToWorldSpace(Vector3.new(3, 8, -2))` (a reported transport); wait 2 s.
         - Hold: the Crew hold (`Ship_<uid>`, `{"HoldHatch","BankPrompt"}`), expecting `was=true … frames>0 moored=Harbor`. It replaces Face plus a separate T7 hold, because one chunk must aim, render-gate and hold.
         - Reads: the PeekStore deltas are exact, and the toasts contain 18 and none of 44-53.
>>>>>>> REPLACE

### M32: H5 wording (finding 23)
<<<<<<< FIND
It ends with a Pier respawn, so your ship is at Berth 3.
=======
Its Pier respawn leaves your ship at Berth 3, with the Small chest held and restored.
>>>>>>> REPLACE

### M33: H6b leave parity on Harbor (finding 12)
<<<<<<< FIND
**H7:** the console shows no CrewService line and no error.
=======
**H6b**, leave parity (on every server, Main's leave runs CrewService.clear first):
         - `DH("GiveChest", "<name>", "Small", 1)` → `given`;
         - `DH("Rejoin", "<name>")` → `started`;
         - after 8 s, `DH("Cargo", "<name>")` reads `"rack":[]` and `"floatingOwn":0` (M4: a leave destroys your cargo), the Crew read shows `role=none hops=0`, and get_console_output has no `Main: CrewService.clear failed` line.
       - **H7:** the console shows no CrewService line and no error.
>>>>>>> REPLACE

### M34: CC2 transport (findings 20, 34)
<<<<<<< FIND
from the hatch stand point, the Crew hold
=======
AgentControl.teleport (reported) to own-local (3, 8, -2), `Ship_<uid>.HullRoot.CFrame:PointToWorldSpace(Vector3.new(3, 8, -2))`; wait 2 s; then the Crew hold
>>>>>>> REPLACE

### M35: CC3 transport (findings 20, 34)
<<<<<<< FIND
bank as in CC2
=======
bank as in CC2 (own-local (3, 8, -2), then the Crew hold)
>>>>>>> REPLACE

### M36: CM8b moves before the helm drill as CM5b (finding 14)
<<<<<<< FIND
**CM6**, the helm and StopWhenEmpty:
=======
**CM5b**, the grace belongs to the firing ship. Run it before CM6: CM6 sails Rival_1 about 80 studs north, and after that no broadside within Cannon.YawLimitDeg 24 can reach your Berth-3 hull.
         - Setup: you are still in Rival_1's crew (since CM1), and Rival_1 is still at the port spot. Move the apron east (`CFrame.new(255, 52, 110)`). Your Berth-3 HullRoot (x -25) is then inside the grown zone only, and Rival_1 (x -65) is outside both zones.
         - From the rival CannonStarboard1 stand point, the Crew hold (`Rival_1`, CannonStarboard1.CannonSeat.CannonPrompt) → `was=true`, AtCannon=true and `Rival_1.CannonStarboard1.Gunner == <uid>`; wait 1.5 s.
         - `DH("GraceStart", "<name>", "rival")` → `graceLeft=60`.
         - AimDown, then Fire up to 3 shots 3.5 s apart, until the Steal read's `pvp` reads `refused zone`. That means a ball landed on Ship_<uid>, and pvpAllowed ends the grace before the zone test. Then the Steal read shows `rival.graceLeft=0` and `own.hull=100`. Under the old rule (endGrace(shooter.UserId)), `rival.graceLeft` would stay at 45 or more.
         - LeaveCannon; apron back.
       - **CM6**, the helm and StopWhenEmpty:
>>>>>>> REPLACE

### M37: Delete the old CM8b block (finding 14)
<<<<<<< FIND
LeaveCannon → AtCannon=false; apron back.
       - **CM8b**, the grace belongs to the firing ship:
         - still in Rival_1's crew; apron east (`CFrame.new(255, 52, 110)`): your Berth-3 HullRoot (x -25) is then inside the grown zone only, and Rival_1 (x -65) is outside both;
         - from the rival CannonStarboard1 stand point, the Crew hold (`Rival_1`, CannonStarboard1.CannonSeat.CannonPrompt) → `was=true`, AtCannon=true; wait 1.5 s;
         - `DH("GraceStart", "<name>", "rival")` → `graceLeft=60`;
         - AimDown, then Fire up to 3 shots 3.5 s apart until the Steal read's `pvp` reads `refused zone` (a ball landed on Ship_<uid>; pvpAllowed ends the grace before the zone test). Then the Steal read shows `rival.graceLeft=0` and `own.hull=100`. The old rule leaves `rival.graceLeft` above 50;
         - LeaveCannon; apron back.
=======
LeaveCannon → AtCannon=false; apron back.
>>>>>>> REPLACE

### M38: CM9 starts from the pier (finding 29, reason corrected)
<<<<<<< FIND
apron away; SpawnRival (port) → `rival=Rival_2 key=-1002 …`.
=======
AgentControl.teleport (reported) to the pier deck (-2, 7.5, 106) and wait 2 s. After CM8 you stand on Rival_1's deck, and SpawnRival despawns Rival_1. Then apron away; SpawnRival (port) → `rival=Rival_2 key=-1002 …`.
>>>>>>> REPLACE

### M39: CM9 CrewLockEnd count (finding 33)
<<<<<<< FIND
CrewLockEnd; apron back
=======
CrewLockEnd → `cleared=2` (the disband's lock with -1001 and the leave's lock with -1002); apron back
>>>>>>> REPLACE

### M40: Call H asserts the Leak toast on Harbor (finding 10)
<<<<<<< FIND
It also checks that the console shows no CrewService line;
=======
It also checks that the console shows no CrewService line. In the loss drill (Fight step 9), the recorder log must hold exactly one `Leak:nil` entry after the provoke's `PracticeHit` and before the first `HolePatched`. That is site 17: Leak reaches the owner alone, and only after his first fight. The log must also hold the existing `ShipSinking:16` (site 16). If the drill takes its MEDIUM path and no hole lands, record `site 17 not reached` (not a failure);
>>>>>>> REPLACE

### M41: Diff-only sites named (finding 13)
<<<<<<< FIND
Site 19 (placeOnDeath) and site 20 (the stolen-drop branch, open sea only) rest on the diff;
=======
These rest on the diff: site 19 (placeOnDeath), site 20 (the stolen-drop branch, open sea only), the seat re-claim branches (sites 9 and 14), the onMemberLeft listeners (10 and 13) and countAboard's empty-deck branch (site 1). H1's CrewProbe parity covers the canCommand decision they share. The luau-reviewer lists them under VERIFIED CORRECT as "diff-proven Harbor reduction, no Harbor drill reaches it";
>>>>>>> REPLACE

### M42: M5d2 row: L15 scope and the probe decision (findings 3, 4, 8, 16, 17, 25)
<<<<<<< FIND
The M5g live script gains L15 (a real two-account crew, including a member 1,500 studs from the crew ship who still sees ReturnButton and boards with it, the ShipSinking, Leak and Raided toasts on the member's client, and a member's board at the captain's berth). The two-client StudioTestService / Party Simulator probe stays Aiden's call.";
=======
Decide whether a crew bank's stolen share ends a Protected member's protection, or goes to the captain instead (cycle 19 Risk Areas). The M5g live script gains L15, the only real two-player proof of crews (Aiden, 2026-10-09, option 1: bots carry the M5d quality gates). L15 must cover his three items. (a) The second account's saved split share: its DoubloonLabel gains the CrewShare part, and after it leaves and plays the place again the same total loads (PeekStore cannot be read live). (b) The invite as the second account sees it on its own screen: an InviteCard with the DisplayName only, a two-tap Accept, decline and mute, and block. (c) The second avatar's physics aboard the crew ship: standing and walking on the deck while the captain helms at notch 1-2, manning the helm and a cannon while she moves, and a leave and a disband while seated, each time never flung, pushed, knocked back or placed, with Health unchanged (#7). L15 must also cover a member 1,500 studs from the crew ship who still sees ReturnButton and boards with it, the ShipSinking, Leak and Raided toasts on the member's client, and a member's board at the captain's berth. L0 gains 'M5d2 staged' for L15. There is no two-client Studio probe: Aiden declined it on 2026-10-09, and only a new recorded decision of his reopens it.";
>>>>>>> REPLACE

### M43: M5e amend corrected (finding 6)
<<<<<<< FIND
AiShipService's provoke (getShip(shooter)) targets a member's laid-up ship when he fires from a crew ship; decide whether the AI answers the crew ship";
=======
AiShipService's provoke (getShip(shooter)) cannot reach a crew member today, because isValidTarget is Harbor-only and crews exist only on the open sea. If M5e lets AI ships fight on the open sea, the AI must answer CrewService.shipFor(shooter), never a member's laid-up ship";
>>>>>>> REPLACE

### M44: M5f amend: crew voyagesBanked (finding 8)
<<<<<<< FIND
so a tier never counts one chest twice.
=======
so a tier never counts one chest twice. But every paid member gains voyagesBanked +1 on any crew bank that holds an own chest, however late he joined. So no tier may be derived from voyagesBanked without discounting crew banks. Graduation is safe, because joiners are already graduated.
>>>>>>> REPLACE

### M45: M5g amend carries Aiden's three items (finding 16)
<<<<<<< FIND
L15 (crews) is written in M5d2 and runs only once M5d2 is staged
=======
L15 (crews) is written in M5d2 and runs only once M5d2 is staged. Aiden decided on 2026-10-09 that L15 is the only real two-player crew proof. It must cover a second player's saved split share (read after a rejoin), the invite on the second person's screen, and the second avatar's physics aboard the crew ship
>>>>>>> REPLACE

### M46: Tooling: a new row, not an ambiguous amend (findings 17, 27)
<<<<<<< FIND
amend Tooling: "luau-notes STUDIO RULES: no agent chunk names StudioTestService, ExecuteMultiplayerTestAsync, AddPlayers or PartyEmulatorService without Aiden's recorded OK (cycle 19)".
=======
add one new next_planned row, leaving the three existing Tooling rows unchanged: "Tooling: luau-notes STUDIO RULES: one local Play client only; no agent chunk names StudioTestService, ExecuteMultiplayerTestAsync, AddPlayers or PartyEmulatorService. Aiden declined a two-client Studio probe on 2026-10-09 (bots carry the crew gates; the real two-player proof is M5g L15); only a new recorded decision of his reopens it (cycle 19)".
>>>>>>> REPLACE

### M47: decisions.md list (findings 8, 38)
<<<<<<< FIND
Studio synthetic crewmates (keys -2001…, a ledger instead of a profile).
=======
Studio synthetic crewmates (keys -2001…, a ledger instead of a profile);
       - the crew bank stats for members: voyagesBanked +1 per crew bank with an own chest, and a Protected member's stolen share leaves his protection untouched (M5d2 and M5f decide).
       - Already recorded in 7f3e737 (decisions.md 2026-10-09), so do not file it twice: Aiden's option 1. Bots carry the M5d gate, no two-client Studio probe runs, and the real two-player proof is M5g L15 with his three items.
>>>>>>> REPLACE

### M48: #35 annotation (findings 22, 27)
<<<<<<< FIND
annotate #35: "(cycle 19: M5d1 adds no live step; L15 (crews) arrives with M5d2)";
=======
annotate #35: "(cycle 19: M5d1 adds no live step. Aiden decided on 2026-10-09 (option 1): no two-client Studio probe; bots carry the M5d gate. L15 (crews, written in M5d2; L0 gains 'M5d2 staged' for L15) is the only real two-player crew proof. It must cover a second account's saved split share, read after a rejoin; the invite as that account sees it; and that account's avatar physics aboard the crew ship)";
>>>>>>> REPLACE

### M49: ROLLBACK names the commits that stay (finding 18)
<<<<<<< FIND
Never revert an Aiden-resolution or engine-defaults commit that landed in that range.
=======
Never revert an Aiden-resolution or engine-defaults commit that landed in that range. In cycle 19, 7f3e737 ('Aiden chooses bots for the M5d gate', decisions.md 2026-10-09) stays. Any commit whose `git show --stat` lists only files under gamemaster/reports/cycle-019/ also stays, because reverting it would delete the cycle's record (aae3ad5 'cycle 19 step 2 round 1' is the candidate to check first).
>>>>>>> REPLACE

### M50: Crew core walkthrough: the render gate (finding 21)
<<<<<<< FIND
- Its DevHooks calls are Respawn, SpawnRival, CrewJoinRival, CrewBank, CrewBankLast and Crew, each with the player name first.
=======
- Its DevHooks calls are Respawn, SpawnRival, CrewJoinRival, CrewBank, CrewBankLast and Crew, each with the player name first.
- The render gate: run the Render snippet (RenderStepped > 0) in the same Client round as the step-3 Crew HUD read, as every E press (steps 5 and 7), and as the step-8 and step-9 keys. With 0, that row is VOID: bring Studio to the front and repeat it. It is never a FAIL.
>>>>>>> REPLACE

### M51: Crew core walkthrough: abort on a CrewBank refusal (finding 35)
<<<<<<< FIND
- step 7's HelmPrompt never seats after two holds;
=======
- step 6 answers `refused …` (report the reply; `refused moor` means Rival_1 is not moored at the harbor, so check the apron and AnchorDown);
- step 7's HelmPrompt never seats after two holds;
>>>>>>> REPLACE

### M52: M5g intro lists crews (finding 16)
<<<<<<< FIND
platform follow, and the cross-server lock handoff on `HoldFastPlayer_v1`.
=======
platform follow, the cross-server lock handoff on `HoldFastPlayer_v1`, and (Aiden, 2026-10-09) every real two-player crew fact (L15).
>>>>>>> REPLACE

### M53: L0 precondition for L15 only (finding 16)
<<<<<<< FIND
never opens this gate.
=======
never opens this gate.
  - [cycle 19] For L15 only: M5d2 (crew invites) has passed the quality gate and is staged. Without it, L15 is "not run", never a pass. L1-L14 do not wait for it.
>>>>>>> REPLACE

### M54: L15 rewritten to Aiden's three items (findings 5, 16, 26)
<<<<<<< FIND
- **L15 Crews (M5d2).** M5d2 writes this step: a real two-account crew (invite, decline and mute, block, accept, sail together, the split onto two DataStore profiles, a leave mid-voyage, and a crew across a voyage). It also proves what no solo drill can: a member 1,500 studs from the crew ship still sees ReturnButton and boards with it (streaming persistence); the ShipSinking, Leak and Raided toasts reach the member's client; and a member boards at the captain's berth. M5d1 adds no live step, because crews form only through Studio DevHooks. Record "not run (M5d2 not staged)" until then.
=======
- **L15 Crews (M5d2).** This is the only real two-player proof of crews (Aiden, 2026-10-09, option 1: Studio bots carry the M5d gate, and no two-client Studio probe runs). M5d2 writes the full steps. L15 is never quality-gate evidence. If a written L15 lacks (a), (b) or (c), the document is defective; it is not a pass.
  - **Precondition:** M5d2 is staged (L0). B has graduated on the stage (the tutorial, the fight and `Graduation.MinBankedVoyages` banked voyages), because crews and invites are graduated-only. If B has not, B plays to graduation first. A and B are in safe water.
  - **(a) B's saved split share.** PeekStore cannot be read live, so every read is on screen.
    - Before A banks, note A's and B's DoubloonLabel and the CargoLabel value V.
    - After A's bank, A sees "+C 🟡 banked!" and B sees "+S 🟡 crew share!". S = floor(V / n), where n = paid members + 1, and C + S × (paid members) = V.
    - B leaves the game and plays the place again (a new load from the store). B's DoubloonLabel still includes S.
    - Optional: Creator Hub's read-only viewer of HoldFastPlayer_v1 key `u_<B>` shows doubloons and valueBanked raised by S. Never edit.
  - **(b) The invite as B sees it.** Take screenshots from B's screen, and from a phone if one is available.
    - The InviteCard shows A's DisplayName only, with no username or UserId.
    - The TtlBar has no digits.
    - Accept needs two taps after the arm delay.
    - A decline and an expiry both give A the same nameless "No answer this time".
    - After a decline, A's repeat invite does not reach B within `Crew.DeclineMuteSeconds`.
    - With A on B's Roblox block list, nothing appears on B's screen.
  - **(c) B's avatar physics aboard A's ship (#7).** B's Health never changes. Record any jitter or rubber-banding.
    - B stands and walks on A's deck while A sails at notch 1 and 2, and does not slide off or get pushed.
    - A leaves the helm under way and B takes it, then B mans a cannon. The ship answers B's input.
    - B leaves the crew while seated and stays where the seat was, never placed or flung. A disbands while B is seated, with the same result.
    - A and B walk into each other on deck with no knock-back.
    - A sink with B aboard costs B no health.
    - When A leaves the game, B (aboard) drops into the water with no damage and sees "Your captain left, so the crew ended ⛵".
  - **Also:**
    - sailing together; a leave mid-voyage; a crew across a voyage;
    - a member 1,500 studs from the crew ship still sees ReturnButton and boards with it (streaming persistence);
    - the ShipSinking, Leak and Raided toasts reach the member's client;
    - a member boards at the captain's berth.
  - M5d1 adds no live step, because crews form only through Studio DevHooks. Record "not run (M5d2 not staged)" until then.
>>>>>>> REPLACE

### M55: Risk proof renamed (finding 14)
<<<<<<< FIND
Proof: CC1, CC4b, CM8b and the reviewer.
=======
Proof: CC1, CC4b, CM5b and the reviewer.
>>>>>>> REPLACE

### M56: Risk Areas: AI line corrected and crew bank stats added (findings 6, 8)
<<<<<<< FIND
  - a member's shot on an AI ship provokes it toward his laid-up ship (AiShipService, unchanged); noted for M5e.
=======
  - a member never provokes an AI ship. AiShipService's isValidTarget is Harbor-only (AiShipService:165), and crews exist only on the open sea. The M5e row carries a conditional note;
  - crew bank stats: every paid member gains voyagesBanked +1 per crew bank that holds an own chest, however late he joined. Graduation cannot be farmed this way, because joiners are already graduated, but M5f must not derive tiers from voyagesBanked without accounting for crew banks;
  - a Protected member's share of a stolen payout leaves his own protection untouched. Only a grab ends it, and members cannot grab in M5d1. This is no shield: the captain's grab already ended his protection, so the crew ship is unprotected. It is still a protected player profiting from a robbery, so M5d2 decides whether a stolen share ends a member's protection or goes to the captain.
>>>>>>> REPLACE

### M57: Grace end rule, cycle-18 risk (finding 30)
<<<<<<< FIND
It ends early only at the owner's own grab or cannon contact.
=======
It ends early only at the owner's own grab, or when a ball from his ship touches a player ship ([cycle 19] whoever fired).
>>>>>>> REPLACE

### M58: Bare M5d → M5d2 (finding 31)
<<<<<<< FIND
Revisit at M5d.
=======
Revisit at M5d2 (the crew pair lock).
>>>>>>> REPLACE

### M59: WAITING ON AIDEN cycle-19 block records the decision (finding 24)
<<<<<<< FIND
- No two-client probe is needed. Every M5d1 rule is proven solo with Studio synthetic crewmates and rivals. The real two-account crew is M5g's L15 (written in M5d2).
=======
- No two-client probe. Aiden decided on 2026-10-09 (option 1; decisions.md, commit 7f3e737) that Studio synthetic crewmates and rivals (bots) carry the M5d gate under the one-client rule, and that the real two-player proof is his M5g live test (L15, written in M5d2). Every M5d1 rule is proven solo.
>>>>>>> REPLACE

### M60: The cycle-14 probe line becomes a resolved record (findings 3, 4, 17, 24; Aiden's instruction)
<<<<<<< FIND
- M5d (crews) proposes a two-client StudioTestService / Party Simulator probe. It changes the one-client testing rule, so it runs only if you say yes.
=======
- Resolved: Aiden declined on 2026-10-09 (option 1: bots + M5g). No two-client StudioTestService / Party Simulator probe runs. Studio synthetic crewmates (bots) carry the M5d quality gates under the one-client rule. The real two-player proof is your M5g live test on the Private stage (L15, written in M5d2). It covers three things:
  - a second player's saved split share, read on that player's DoubloonLabel after a rejoin, because PeekStore cannot be read live;
  - the invite as the second person sees it;
  - a second avatar's physics aboard the crew ship.
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
I have no Studio access. The Studio facts below come from the verifiers' quoted reads: the finding-14 geometry, the StyLua and Selene runs, and the mirror-gate "totals: clean". Everything else I checked against architecture.patched.md, gamemaster/src-mirror/, state.json and decisions.md.
- Aiden 2026-10-09 (option 1): FOLD everywhere.
  - Changelog: M3 annotates the cycle-14 deferral; M4 records the decision and his three items.
  - Header and steps: M1/M2 the header; M29 the grep; M42/M45/M46/M48 the step-8 rows.
  - Live script: M52-M54.
  - WAITING ON AIDEN: M59/M60 (the probe line becomes a resolved record).
  - Line 20960, a quote of the cycle-14 row that M42 replaces, stays as history.
- 1: FOLD (M25, M19). Mirror SeatStation.luau:18/275 confirms ShipRegistry has exactly one use.
- 2: FOLD (M21-M24, M26-M28), using StyLua's own output with the doc's two-space-plus-tab indent.
- 3: FOLD, merged into M42/M60.
- 4: FOLD, merged into M42/M60.
- 5: FOLD (M54) with one change. Aiden runs no scripts live (L-script Evidence), so I REJECT reading the Doubloons attribute on the member's client. The proof is the DoubloonLabel after a rejoin instead.
- 6: FOLD (M20, M43, M56). AiShipService.luau:165 confirms isValidTarget is Harbor-only. A conditional M5e note stays, in case M5e lets AI fight on the open sea.
- 7: FOLD (M5). The CrewService header (:7841) never made the claim, so only line 1527 changes.
- 8: FOLD (M56 risk, M44 M5f, M42 M5d2 decision, M47).
- 9: FOLD (duplicate of 2).
- 10: FOLD (M40, M7). HullService.luau:559-570 sends Leak only on the 0→>0 hole transition, so "exactly one before the first HolePatched" holds.
- 11: FOLD (duplicate of 1).
- 12: FOLD (M33, M6). DH Rejoin without a seed exists (22324). Main.safeCall warns "Main: <label> failed", so the read matches.
- 13: FOLD (M41, M8).
- 14: FOLD (M36, M37, M9, M55). CM6 sails Rival_1 north before the old CM8b, and the cannon yaw is 24°.
- 15: FOLD (M29). The four existing cycle-019 reports confirm the prose hits.
- 16: FOLD (M52-M54, M42), with one change. I REJECT an unconditional L0 precondition: it would block L1-L14 on M5d2. It is "for L15 only".
- 17: FOLD (M42, M46, M59/M60). state.json has three Tooling rows, so this adds a new row.
- 18: FOLD (M49), extended. Commits that only add cycle-019 reports also stay, because reverting them would delete repo files (CLAUDE.md).
- 19: FOLD (M31). Cycle 18's H4 (22947) is Face plus a separate hold.
- 20: FOLD (M34, M35).
- 21: FOLD (M50).
- 22: FOLD (M48).
- 23: FOLD (M32).
- 24: FOLD (M59, M60).
- 25: FOLD, merged into M42.
- 26: FOLD, merged into M54.
- 27: FOLD, merged (M46 as a new row, M48).
- 28: FOLD (M1).
- 29: FOLD (M38), with the reason corrected. Rival_1 is no longer at the port spot (it sailed in CM6), but the avatar stands on its deck when SpawnRival despawns it.
- 30: FOLD (M17, M18, M57). The cycle-18 changelog line 1687 stays as history.
- 31: FOLD (M12, M14-M16, M58). The code comments "(crew from M5d)" in the cycle-17 listings (11886, 11963, 13115) stay byte-matched to the mirror. SR (9449) already replaces the live one.
- 32: FOLD (M4).
- 33: FOLD (M39). disband → removeMember → lockHop (8017) makes a second lock, so cleared=2.
- 34: FOLD (M34, M35; duplicate of 20).
- 35: FOLD (M51). devCrewBank's "refused moor" is the MooredAt test (9401).
- 36: FOLD (M30). The exports match the doc's CrewService and CrewRules functions one for one.
- 37: FOLD (M10, M11, M13). The BankService row is line 2510, not 2511.
- 38: FOLD (M47).
- Constraints: PlayerSchema stays byte-identical, and there is no schema change. The slice stays dark on live servers, because none of the patches touches `_live` or the Harbor returns. Aiden's #7 is preserved: no avatar movement is added, and CM9 now moves the avatar off a despawning hull first.

=== WAITING ON AIDEN ===
- None new. The cycle-14 line about the two-client probe becomes a resolved record (M60: "Aiden declined 2026-10-09: bots + M5g"). Step 8 annotates #9 and #35 (M48) and merges roblox-publisher's Path B entry, as before.

PATCHES COMPLETE