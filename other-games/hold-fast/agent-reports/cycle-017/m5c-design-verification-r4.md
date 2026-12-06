# Cycle 17 M5c design, round 4: verifier findings on the R3 code (workflow wf_19753347-ae8)

Both PASS; the architect folded the LOWs into R4 (roblox-architect-r4.md).

## r3-code: PASS (2)

1. [LOW] architecture.patched3.md, the Balance block after Party (doc block at line 6945; r4/fmt Balance.luau:728). Also the StealService header (r4/fmt StealService.luau:2-10).: R3 updated the Config table row (doc :5081) to say that CheckHz now also drives the carry check. The code comment on the row was not updated: `CheckHz = 4, -- the prompt, Protected and pair-lock refresh`. StealService's header comment also still lists only the landed-hit let-go. Both are documentation drift only. Behaviour, formatting and headroom are unaffected.
   FIX: In the Balance Steal block, replace
```lua
		CheckHz = 4, -- the prompt, Protected and pair-lock refresh
```
with
```lua
		CheckHz = 4, -- the prompt, Protected and pair-lock refresh, and the carry check (r3)
```
In the StealService header, replace
```lua
-- decider it hands to HullService, and the let-go on a landed hit on a carrier's own ship.
```
with
```lua
-- decider it hands to HullService, and the let-go on a landed hit on a carrier's own ship (and, r3,
-- on the Heartbeat while that ship could not take the hit: carryUnanswerable).
```
Both lines stay within 100 columns. Neither adds a local.

2. [LOW] architecture.patched3.md, the HullService applyHit replacement block (doc :8077; r4/fmt HullService.luau:512-516): The R3 comment fix replaced two comment lines with three but kept the old fourth line. The comment now breaks after 'Harbor mode never enters' (a 4-word line) and continues on the next line with 'this branch, so the M2 rules below run unchanged there.' StyLua does not reflow comments. This is cosmetic only; the wording is correct.
   FIX: Replace the four comment lines after the first with:
```lua
	-- StealService's decider allows it (neither the target's nor the firing ship's HullRoot inside a
	-- SafeZone grown by 40 (r2), and neither shooter nor target Protected). No decider: no hit (fail
	-- closed). Harbor mode never enters this branch, so the M2 rules below run unchanged there.
```
The last line is 96 columns. The code is unchanged.

Verified:
- Rebuild: r4/splice.py is round 3's splice. Every blk() start was remapped from patched2 to patched3 with a difflib line map: 38 blocks, 0 bad, each start still a ```lua fence. One step was added: E13b (doc block 7748), inserted right after the E13 block text, so letGoUnanswerable follows letGoFromShip. All 68 anchors matched exactly once (68 'ok' plus the 2 new files, 0 ANCHOR FAIL). The tree is r4/src: mirror 16a (git-clean, 45 scripts) plus StealRules and StealService, 47 scripts in all.
- Scope: `diff -r r3/src r4/src` is exactly R3's code delta and nothing else: CargoService gains letGoUnanswerable (14 lines). HullService has the 3-line comment fix. StealRules has the thiefShipInZone comment. StealService gains `_warnedCarry`, the 4-way thiefShipInZone in grabFacts (thiefShip nil, thiefHull nil, Sinking, inGrownZone), carryUnanswerable, and the pcall'd carry check in onHeartbeat. letGoInClear's placement above clear's header comment was already right in r3, so it is unchanged.
- --!strict by reading: carryUnanswerable(carrier: Player): boolean uses ShipRegistry, findPart, HULL_ROOT_NAME, inGrownZone and isPlayerProtected, all declared above it (lines 95-134). It is declared before onHeartbeat. `_warnedCarry` (line 79) is declared before use. The `own == nil or root == nil or own:GetAttribute(...) or inGrownZone(root.Position)` chain refines own and root to non-nil, the same pattern as r2's grabFacts. `pcall(CargoService.letGoUnanswerable, carryUnanswerable)` matches the signature (unanswerable: (Player) -> boolean): number. letGoUnanswerable uses only the earlier locals releaseStolen and _carried. CargoService adds no top-level local.
- No yield and no allocation storm: onHeartbeat returns early until 1/CheckHz (0.25 s) has passed. The carry check runs at 4 Hz, not per frame: one table.clone(_carried), and carryUnanswerable runs only for carriers whose item.stolenFromUserId is set (short-circuit). releaseStolen is documented and verified yield-free: SetAttribute, PivotTo, FireClient and the stowInto/floatItem/endCarry paths, with no PlayerData write. isPlayerProtected reads PlayerData.canWrite/get only.
- Behaviour: releaseStolen clears the stolen fields before any placement, so a let-go chest (floating or back on the rack) is never stolen again, and the check cannot loop. The `_carried[player] == item` guard plus table.clone make it safe against a release in the same pass. Synthetic Studio carries (_synthCarried) are untouched. endProtection sets protectedVoyagesLeft to 0 at the grab (BankService :218-224), so a writable thief is never Protected mid-carry. canWrite goes false only on lock loss, release, handoff or not-Ready, never during a normal autosave, so the fail-closed let-go cannot fire spuriously. Value is conserved: no new payout path.
- Harbor parity: StealService.init returns at `ShipRegistry.serverMode() ~= OPEN_SEA_MODE` (and on a failed BankZone check) before `RunService.Heartbeat:Connect(onHeartbeat)` (line 841). CargoService.letGoUnanswerable has exactly one caller (StealService.onHeartbeat; grep across r4/fmt). HullService and StealRules changes are comments only.
- Drills under R3 code: TH4-TH13 keep the apron away during every real carry, with your ship at Berth 3 outside the grown zone, so there is no premature let-go. TH9 (death) and TH10 (Rejoin) end in the same float for the rival key whether the Heartbeat or clear lets go first. TH13b: apron back puts the Berth-3 HullRoot inside the grown zone. The chest floats for -1009 within 0.25 s, with ChestSlipped (42) after GrabbedChest (41) and no `cargo.carrying` key. TH8's new apron-east row gives `refused safezone` through thiefShipInZone, because the rival (x -65) and its stand point are outside the -45..555 band. Sessions V and P make no real carry.
- StyLua 2.5.2 (gamemaster/stylua.toml) on the 12 changed or new files: the pre-format check flagged only lines older than R3. After formatting, `--check` exits 0 on the 12 files and on the whole tree. Every R3 line is byte-identical before and after StyLua (the r3->r4 delta is identical in src and fmt). Selene 0.29.0 (gamemaster/selene.toml, std roblox) on the 12 formatted files: 0 errors, 0 warnings, 0 parse errors.
- Foreman mirror-gate on r4/gm, a scratch copy of the whole 47-script formatted tree with gamemaster's foreman.json, selene.toml, stylua.toml, releases/.schema-snapshot.json and the 47-count manifest (the same file set as r3/gm). remote-audit 0 (handlers 9, callers 9), exploit-lint 0 (47 files), content-lint 0, schema-guard 0 (v2, hash 36631f4f719c5d56, equal to the snapshot), selene 0, stylua 0. Result: 'MIRROR GATE PASSED — 47 mirrored script(s)', exit 0. Its report was written only to r4/gm/reports.
- Studio Edit (65a174e4…, read-only; loadstring compile only; nothing created or written; mode stayed Edit). All 10 live Sources are byte-equal in length to mirror 16a. The in-memory hunks produce exactly the formatted bytes, and every file's checksum matches (cks=ok). Headroom base -> patched: Balance +195 -> +195, Content +163 -> +163, ShipRegistry +141 -> +136, BoardingService +140 -> +140, PlayerData +80 -> +80, CargoService +107 -> +99 (doc about +99), BankService +155 -> +153, HullService +139 -> +137, Main +126 -> +125, HudController +33 -> +33 (must be >= +30). New files: StealRules 6339 bytes, cks ok, +196; StealService 29011 bytes, cks ok, +116 (doc about +116). All 12 compile.
- S1 on the r4 StealRules (loadstring of the formatted source; pure): every doc row passes, including `{thiefShipInZone=true} -> safezone` (the pure side of the r3 Sinking/no-ship refusal, which grabFacts folds into thiefShipInZone) and hitShooterZone. 5 extra rows also pass: pairlock before thiefShipInZone, shield before it, mode before it, thiefShipInZone before standing/hold/notsaving, and the module is frozen. Result: 'S1: 0 failed'.
- S2 on the patched Balance and Content (live Source plus hunks, loadstring, pure): indices 37..43, in order. Widths are 231/219/218/241/195/167/243, all <= 338. ' | steal=2/300/40/25/25/900/1.5 cooldown=1.6 protected=3 open=false'. Also CheckHz=4, #Messages=43, Balance.Steal frozen, and PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft=3, so the init assert holds.
- No repo edits and no git writes. The repo is still at db19793. The untracked cycle-017 *-r3.md reports are from other agents, not this run. Scratch is only under c17design/r4: splice_base.py, splice.py, splice.log, linemap.py, gen4.py, mk_c1s.py, mk_c4s.py, c1-c4(.luau, c1s, c4s), src, fmt, gm, files.txt and the delta txt files. T-Interactive/.secrets was not read, and no Open Cloud call was made.

## r3-safety: PASS (3)

1. [LOW] CargoService.letGoUnanswerable (E13b, architecture.patched3.md ~line 7752; R3 build at r4/lens-safety/CargoService.luau:1281): Unlike onCarrierDown, nothing contains a releaseStolen throw for each chest. One pcall in StealService.onHeartbeat wraps the whole loop. (1) If releaseStolen throws after it has cleared the stolen fields (line 569 onward: freeSlot, stowInto, floatItem, notify), the chest stays in _carried[thief] with stolenFromUserId nil and originUserId set to the victim. The thief can then stow it and bank it as his own at full value: the victim gets no chest and no salvage. That is a value leak, not a dupe. (2) If it throws before the fields clear (letGoTarget/dropRay), the same chest throws again on every tick. If it comes first in the cloned table, the other carriers' let-go can stall behind it. Both need an engine-level error: stowInto checks HullRoot before adoptPart, the only error() on that path, so no client input reaches it. onDrop and letGoFromShip already have the same shape.
   FIX: Give each chest its own pcall, and apply onCarrierDown's rule (a chest the let-go could not place goes, never kept as the carrier's own):
```lua
function CargoService.letGoUnanswerable(unanswerable: (Player) -> boolean): number
	local released = 0
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and _carried[player] == item and unanswerable(player) then
			local ok, err = pcall(releaseStolen, item)
			if ok then
				released += 1
			elseif _carried[player] == item then
				-- never a stolen chest kept as the carrier's own (onCarrierDown's rule): a loss, never a leak
				warn("CargoService: an unanswerable let-go failed: " .. tostring(err))
				forget(item)
				endCarry(player, true)
			end
		end
	end
	return released
end
```
StealService's outer pcall and _warnedCarry can stay as they are. They now only catch a throw from unanswerable() itself.

2. [LOW] StealService.devRaidMe (Studio only), thiefShipInZone = false: The synthetic thief is the rival ship, and devRaidMe's facts do not apply R3's Sinking rule to it. After session P4 sinks the rival, a RaidMe during its settle would still grab, and a real thief with a Sinking ship would be refused. This is Studio only and no drill hits it today (P4 sinks the rival after the V-session raids).
   FIX: Optional, for parity: `thiefShipInZone = rival.ship:GetAttribute("Sinking") == true, -- [r2, r3] the rival is the thief's ship; SpawnRival refused the grown zone`

3. [LOW] HullService.applyHit comment (r3 comment fix): Cosmetic only. The re-wrapped comment leaves a short line, "-- closed). Harbor mode never enters", followed by "-- this branch, so the M2 rules ...". StyLua does not reflow comments, so the uneven wrap ships as written.
   FIX: Join the two lines: `-- closed). Harbor mode never enters this branch, so the M2 rules below run unchanged there.`

Verified:
- Scope: the R3 code was built by another R4 agent's splice from architecture.patched3.md into r4/src. I snapshotted it to C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/8f989eb9-4744-44a1-b0f1-c4c2a555b19c/scratchpad/c17design/r4/lens-safety/. Against the r3 build (R2), only R3's edits differ: StealService +_warnedCarry, the grabFacts Sinking clause, carryUnanswerable and the Heartbeat pcall; CargoService +letGoUnanswerable after letGoFromShip; comment changes in HullService and StealRules. letGoInClear already sat above clear's header comment, so patch (d) changes nothing in code. BankService and ShipRegistry are unchanged by R3.
- Studio (Edit, read-only): CargoService, HullService, ShipRegistry and BankService are 37365, 23928, 27390 and 18395 bytes, the same as gamemaster/src-mirror (mirror 16a). StealService and StealRules are absent, as expected before the build. The R3 snippets (carryUnanswerable, the Heartbeat pcall, letGoUnanswerable, the multi-line thiefShipInZone expression) compile with loadstring. Nothing was called and play was never started.
- (a) The grab refusal order holds. grabFacts makes only reads: getShip, findPart, GetAttribute, inGrownZone, standingOn, the rack ray, canGrab and isBusy. thiefShipInZone is true when there is no ship, no HullRoot, Sinking == true, or the HullRoot is in the grown zone, and StealRules.grabRefusal maps it to 'safezone'. onGrab returns on any refusal before endProtection, grabFromRack, _shieldUntil and _pairLocks. A refused grab writes only _lastResult (the Studio read) and changes no game state. The Luau refinement after `thiefShip == nil or` is sound.
- (b) The let-go uses releaseStolen, the single let-go placement. A real victim in the server with a ship that is not Sinking and has a free slot gets it back on his rack (ChestBack). Otherwise it floats for the victim only (ForUserId, with the stow anchor at the float point). The only loss is 'lost' (no model or no place). The thief hears ChestSlipped.
- It never fires twice for one chest. It loops over a clone of _carried and re-checks `_carried[player] == item` and stolenFromUserId ~= nil. Every releaseStolen path ends the carry in the same frame: stowInto → endCarry, floatItem → endCarry, lost → endCarry. It clears the stolen fields with no yield, so neither condition can hold again.
- No race with a stow is possible. Heartbeat and StowPrompt.Triggered/Cargo_Drop are separate serial callbacks, and each re-checks `_carried[player] == item` (onStowPrompt's nil carry return, stowSlot's check 4), so either order leaves one holder. A stow that completes inside the at most 0.25 s window after the ship crosses into the band gains nothing: a thief aboard his own ship can always stow just outside the band, and a hit never frees a stowed chest. No fix needed.
- No race with a bank is possible. onBankPrompt refuses while Carrying, banks only CargoService.rackItems, and runs credit plus takeForBank in one block with no yield. The carry check touches only _carried, so the two sets never overlap. isBusy concerns victim racks, not carries.
- A chest already stowed on the thief's rack is never touched, because only _carried is read. This is what the design intends: 'Stowed by the thief: the chest stays stolen on the thief's rack until it is banked' (patched3 ~4812, and the value table's 'Stow: carried → the thief's rack, still stolen'). A thief can stow outside the band, sail into safe water and bank, which is the normal way to cash a steal, and the victim is paid salvage. After a stow the victim can answer only with a reclaim grab, the thief's leave (clear) or the bank's salvage. A hit, a sink (hold and restore) or safe water does not release it.
- OpenSea only. onHeartbeat is connected only after `serverMode() == OpenSea` and the BankZone geometry check (`_live`). Harbor returns earlier in init, and Harbor never sets stolenFromUserId, so the carry check never runs there.
- Death, leave and the carry check never place one chest twice. onCarrierDown returns unless `_carried[player] == item`, and endCarry's unwatch disconnects Died and CharacterRemoving. CargoService.clear nils _carried[player] before letGoInClear. letGoFromShip (a landed hit) uses the same guards. Each path is synchronous, so whichever runs first owns the let-go and the other skips.
- carryUnanswerable matches pvpAllowed's target side: a missing ship or HullRoot, Sinking (HullService rule 1), the same inGrownZone margin, and isPlayerProtected, which is false only for a writable profile with 0 voyages left. A legal grab never let-goes at once: thiefShipInZone uses the same zone test and Sinking test, the writable fact ensures canWrite, and endProtection zeroes the voyages in the grab frame (PlayerData.update is synchronous). canWrite false (Unsaved, releasing, handoff) fails closed in the victim's favour.
- The mirror confirms the premise. Balance.Ship has StopWhenEmpty = true and EmptyGraceSeconds = 5, and ShipController keeps a player ship moving until the grace runs out, so an unhelmed ship can drift into the 40-stud band during a carry. The let-go comes within 1/CheckHz s plus one frame, since the accumulator resets to 0.
- Value conservation still holds: every move has one holder in one frame and creates no dupe. The only leak is the LOW failure path above, which needs an engine error. Even then, forgetting the chest (the fix) turns it into a loss, never a gain for the thief.
- No repo or git writes, no Open Cloud, nothing under .secrets read. Scratch files are only in r4/lens-safety/ (compile.luau and copies). A concurrent R4 agent owns r4/src and r4/splice*. My early `cp -r r3/src r4/src` ran before their splice, which rmtree'd and rebuilt r4/src, so their output is intact. Their splice.log shows every anchor ok.
