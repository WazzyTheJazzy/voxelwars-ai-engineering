=== REVIEW REPORT ===
Cycle: 19
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-019/luau-reviewer-value.md
Architecture: gamemaster/architecture.md (commit 0a57d75 + records)
Task: M5d1 Crew core (dark on live servers). This is the VALUE lens: dupes and value conservation in the captain-banks split.
Scope: MEDIUM (Value lens). 3 scripts read in full: BankService 837, CrewService 758 and CrewRules 116 (1711 lines). I also read CargoService's bank paths in full (rackItems, takeForBank, publishCargo, setHolder, stampStolen, releaseStolen, letGo*, stowSlot, placeOnDeath, onPickup, onDrop) and the CargoService diff. 11 integration points checked:
- PlayerData.update, canWrite, release and publishWallet;
- StealRules.bankSplit, thiefPayout and salvageOf;
- the StealService diff;
- Main's leave order and how DevHooks is gated;
- the MatchmakingService ChestsBanked listener;
- the 18b→19a diff for BankService, PlayerSchema and PlayerData.

Out of scope: the other 13 changed scripts, outside the value paths (other lenses cover them). Headroom (other lens).
Completeness: every script in this lens was read to its last line. Studio and the mirror match for every file read: Studio bytes/lines are BankService 31121/838, CrewService 26754/759, CrewRules 4367/117, CargoService 65169/1812, StealRules 9645/285, PlayerData 57582/1753, PlayerSchema 2245/108 and Main 31093/699. These equal the 19a manifest bytes; Studio's line count is the manifest's plus 1 because of the trailing-newline split. Studio has 50 scripts. I confirmed the cited lines with script_read: BankService:336-406 and CrewService:129-137.
Play session: none (get_studio_state: Edit). Edit was read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: Server code reads its own CrewShipId attribute (scripter ISSUES #2)
Location: ServerScriptService.Services.CrewService:129-137 (mirror: ServerScriptService/Services/CrewService.luau:133); also the Studio-only reads at :556 (devProbe) and :594 (devRead)
Expected: the changelog's privacy rule says CrewShipId is "never read by any server code". The live-safety grep `GetAttribute("CrewShipId")` in ServerScriptService should return 0.
Actual: setCrewShipId does a compare-before-write, `player:GetAttribute(CREW_SHIP_ATTRIBUTE) ~= shipId`. The read goes through the constant, so the literal grep returns 0 even though a read exists.
Impact: none on value or safety. A client cannot replicate an attribute write on its Player to the server, so the value read is always the server's own write, and the read only skips a redundant write. The architecture's grep check is weaker than it claims. The two DevHooks reads are Studio-only and acceptable.
Fix: luau-scripter: drop the compare and write unconditionally (SetAttribute with an unchanged value fires no change). The Game Master/architect note in the records that the two Studio-only DevHooks reads are the only reads.
Current code:
```lua
local function setCrewShipId(player: Player?, shipId: string?)
	if
		player ~= nil
		and player.Parent == Players
		and player:GetAttribute(CREW_SHIP_ATTRIBUTE) ~= shipId
	then
		player:SetAttribute(CREW_SHIP_ATTRIBUTE, shipId)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function setCrewShipId(player: Player?, shipId: string?)
	if player ~= nil and player.Parent == Players then
		player:SetAttribute(CREW_SHIP_ATTRIBUTE, shipId) -- write-only: no server code reads it (DevHooks reads aside)
	end
end
```

Scripter ISSUES judged:
- #1 (149 long comment/assert lines kept verbatim): no action. StyLua F1 0 and Selene 0. Comment width is not a gated convention.
- #2: issue #1 above (LOW).
- #3 (Studio holds the cycle-19 build): informational only. Studio equals mirror 19a byte for byte for every file in this lens.

KID SAFETY:
- Paid grants: no purchases in place. Doubloons are earned only, and the doubloon fields are written only in BankService (credit :155, creditPart :193, spend :234, salvage :253) plus PlayerData's Studio dev probe :1637.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items or trading; the crew split moves earned doubloons only.
- Free text between players: none. No TextBox, no remote, no names in the crew toasts (CrewShare carries only the number).
- Client-supplied amount/reward/position/outcome: none. There is no crew remote. Every split amount comes from the server's rack items (CargoService.rackItems), Balance and CrewRules.bankShares.

VERIFIED CORRECT:
- Security (value):
  - **Member refusal writes nothing.** BankService:456-463: a member on the crew ship fails canCommand(Bank), passes canCommand(Stow), hears CaptainBanks and returns before any write. On Harbor, Bank == Stow == isOwner (CrewRules:59-60), so the toast branch never fires there. The refusal is identical to the old `getOwner ~= player or isSinking` (the 18b diff has exactly one removed code line).
  - **No double credit.** joinRefusal's self, increw and captain rows (CrewRules:73-78) mean no payee can appear twice and the captain is never a member. Keys are unique: UserIds, rival keys ≤ -1001, and synthetic keys = CrewSynthKeyBase - n, collision-checked at CrewService:620.
  - **No re-bank.** A second trigger in the same frame or later finds the items gone or `_bankBusy` set (:516, :781).
- Data (value conservation, proven line by line):
  - **Split arithmetic.** bankShares (CrewRules:106-109): share = total // (k+1), captain = total - share*k, so captain + k*share = total exactly. C1, re-run on clones in Studio Edit, returned `204 cases 0 failed`, including the exhaustive table to Bank.MaxPayout for k = 0..3, the 550/200 rows and carryShare 52/52 with carryOwn 50/53.
  - **n and skipped members.** n = #eligible + 1 (:336, :426). Eligible means plan.writable. For a real member that is PlayerData.canWrite (CrewService:466); for a synthetic member it is IsStudio and the synth flag (:469). A skipped member is outside the divisor, gets CrewShareMissed and gets no write (:326-333, :413-415), so his part stays with the crew via the captain's remainder. With every member skipped, bankShares(total, 0) = (total, total) and creditPart equals the solo credit.
  - **Write order.**
    1. The captain writes first (:340-356). A refusal returns nil before takeForBank, so nothing moves and onBankPrompt toasts NotSavingBank (:512-515).
    2. takeForBank (:357).
    3. The member writes (:360-392).
    4. The move-back (:393-406).
    5. The toasts, then salvage (:407-422).
  - **No yield between the first and last write.** creditPart → PlayerData.update (deepCopy, pcall'd mutator, reconcile, SetAttribute publishes; no yield, PlayerData:1194-1254). Also non-yielding: takeForBank and publishCargo (SetAttribute only, CargoService:1230-1248, :234-249), devPay (table write), notify (FireClient) and task.delay (schedules).
    - The only server attribute listener a bank write can trigger is MatchmakingService:948 (ChestsBanked → publishGraduated). It runs in its own thread and writes no data.
  - **A member who leaves mid-bank** cannot do so inside the frame. Once his release starts, `session.releasing = true` (PlayerData:1134) makes both canWrite and update false. He is then skipped (plan), or his write fails and his part moves back. A write before releasing lands in the profile that the release then saves. Main's leave runs CrewService.clear first, before any yield (Main:359).
  - **A failed member write** adds share and ownShare to moveBack (:387-391). A second creditPart then credits the captain (:395) with voyage=false, chests 0 and robberies 0, so no second voyage, protection decrement, chest count or robbery. It is never retried. It can fail only if reconcile refuses a profile the same frame just accepted; that path warns "lost", and the ledger's sum then shows the gap (:432).
  - **Own-value parts.** captainOwn + k*ownShare = ownPayout (bankShares on split.ownPayout, :337), and moveBackOwn returns failed members' parts. creditPart validates ownValue only as ≥ 0 and whole (:186) and never compares it with amount, so the floor carry is safe.
  - **Captain-only stats.** chestsBanked and robberies go to the captain only (:345-347; members pass 0 at :365).
  - **Protection decrement.** voyagesBanked +1 and the open-sea protection decrement happen per paid part when the rack held an own chest. A zero share (total < n) writes nothing and the captain keeps the whole total (paid=true with share 0, :362-386); value is conserved.
  - **Salvage runs once per stolen chest.** The single loop over split.salvage is at :417-422, after takeForBank. The crew branch returns (:519) before the solo salvage loop. A victim who later joins the thief's crew gets salvage plus a share. thiefPayout + salvageOf ≤ value (StealRules:99-110, both floored), so nothing is minted, and this collusion was possible before crews.
  - **Synthetic members never get real doubloons.**
    - devPay returns false outside Studio (CrewService:480).
    - A synthetic member is never eligible outside Studio (:469).
    - `_synth` is filled only through CrewService.dev, which errors outside Studio (:691).
    - DevHooks binds only under IsStudio (Main:683-690).
    - captainShip returns nil for a synthetic captain off Studio (:104).
    - devCrewBank and devCrewBankLast error outside Studio (BankService:743, :789).
  - **Solo path unchanged.** credit (:133-170) hashes the same as 18b (md5 db878f4b…). The 24-line solo block (:521-544, "One synchronous block…" through `end`) hashes the same as 18b :319-342 (md5 94af5d83…). BankService's diff against 18b is 266 insertions and 7 deletions: 6 comment lines plus the one owner-test line.
  - **New update site.** PlayerData.update sites: the only new one is creditPart (BankService:191). All 13 sites are listed by the grep.
  - **No schema or data change.** `git diff 3778287 3de83d6` over PlayerSchema and PlayerData is 0 lines (v2 36631f4f719c5d56 unchanged). The split writes only existing v2 fields.
- Memory and lifecycle (value-relevant):
  - Captain leave: disband, then CargoService.clear forgets the crew rack. This is the documented loss, not a leak or dupe.
  - Member leave: leaveCrew, while his chests already on the crew rack stay with the captain.
  - releaseStolen clears stolenFromUserId (CargoService:618-622). A let-go chest a member picks up and stows is therefore own, never a false robbery.
  - A member cannot carry a stolen chest this slice: the interim `crew` grab refusal, plus the join rows "not carrying" and "own rack empty".
- Cross-system: bankPlan's members come from the crew the ship carries (ownerKeyOf → `_crews`). It agrees with canCommand(Bank): the captain of crewOfPlayer and captainShip(crew) == ship. So the payer passed to bankCrew is always plan's captain.
- Conventions: the new code in BankService, CrewService and CrewRules uses `--!strict`, `task.*` only, Balance for every tunable (Crew.MaxSize, LeaveGrabLockSeconds, Dev.CrewSynthKeyBase) and typed exports.
- Not confirmed:
  - The live ledger line `sum == total` in sessions CC and CM (DevHooks CrewBank and CrewBankLast) is runtime. The Game Master's drills show it; expect `sum=<total>` and no "lost" warn.
  - A real second player's saved share is M5g L15 (Aiden's live test), never gate evidence.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. #1 is LOW and goes in at the scripter's next touch of CrewService.

VERDICT: PASS