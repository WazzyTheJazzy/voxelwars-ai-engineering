=== CYCLE 17 PATCHES R4 ===

### Q1 — Balance Steal.CheckHz comment names the carry check (finding 1, part 1)
<<<<<<< FIND
		CheckHz = 4, -- the prompt, Protected and pair-lock refresh
=======
		CheckHz = 4, -- the prompt, Protected and pair-lock refresh, and the carry check (r3)
>>>>>>> REPLACE

### Q2 — StealService header names the Heartbeat let-go (finding 1, part 2)
<<<<<<< FIND
-- decider it hands to HullService, and the let-go on a landed hit on a carrier's own ship.
=======
-- decider it hands to HullService, and the let-go on a landed hit on a carrier's own ship (and, r3,
-- on the Heartbeat while that ship could not take the hit: carryUnanswerable).
>>>>>>> REPLACE

### Q3 — HullService.applyHit comment re-wrap (findings 2 and 5, same defect)
<<<<<<< FIND
	-- StealService's decider allows it (neither the target's nor the firing ship's HullRoot inside a
	-- SafeZone grown by 40 (r2), and neither shooter nor target Protected). No decider: no hit (fail
	-- closed). Harbor mode never enters
	-- this branch, so the M2 rules below run unchanged there.
=======
	-- StealService's decider allows it (neither the target's nor the firing ship's HullRoot inside a
	-- SafeZone grown by 40 (r2), and neither shooter nor target Protected). No decider: no hit (fail
	-- closed). Harbor mode never enters this branch, so the M2 rules below run unchanged there.
>>>>>>> REPLACE

### Q4 — CargoService.letGoUnanswerable: one pcall per chest, onCarrierDown's rule on failure (finding 3)
<<<<<<< FIND
-- [cycle 17 r3] StealService's Heartbeat (OpenSea only): a real carrier's stolen chest lets go while
-- the hit that answers the carry could not land (unanswerable(carrier) is true). Studio synthetic
-- carries are not in _carried. Returns how many let go.
function CargoService.letGoUnanswerable(unanswerable: (Player) -> boolean): number
	local released = 0
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and _carried[player] == item and unanswerable(player) then
			releaseStolen(item)
			released += 1
		end
	end
	return released
end
=======
-- [cycle 17 r3] StealService's Heartbeat (OpenSea only): a real carrier's stolen chest lets go while
-- the hit that answers the carry could not land (unanswerable(carrier) is true). Studio synthetic
-- carries are not in _carried. Returns how many let go. [r4] Each chest has its own pcall: a let-go
-- that throws while the chest is still carried forgets it (onCarrierDown's rule), so it is never
-- banked as the carrier's own and never throws again on the next tick.
function CargoService.letGoUnanswerable(unanswerable: (Player) -> boolean): number
	local released = 0
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and _carried[player] == item and unanswerable(player) then
			local ok, err = pcall(releaseStolen, item)
			if ok then
				released += 1
			elseif _carried[player] == item then
				-- onCarrierDown's rule: never kept as the carrier's own; a loss, never a leak
				warn("CargoService: an unanswerable let-go failed: " .. tostring(err))
				forget(item)
				endCarry(player, true)
			end
		end
	end
	return released
end
>>>>>>> REPLACE

### Q5 — Static check list names the new forget site (follows Q4)
<<<<<<< FIND
sits in a branch that checked `stolenFromUserId` (clear, onCarrierDown);
=======
sits in a branch that checked `stolenFromUserId` (clear, onCarrierDown, letGoUnanswerable);
>>>>>>> REPLACE

### Q6 — devRaidMe applies R3's Sinking rule to the rival thief ship (finding 4)
<<<<<<< FIND
		thiefShipInZone = false, -- [r2] the rival is the thief's ship; SpawnRival refused the grown zone
=======
		-- [r2, r3] the rival is the thief's ship (SpawnRival refused the grown zone); a Sinking rival
		-- refuses, as a real thief's Sinking ship does
		thiefShipInZone = rival.ship:GetAttribute("Sinking") == true,
>>>>>>> REPLACE

=== DECISION SUMMARY R4 ===
- Finding 1 (LOW, documentation drift): folded as Q1 and Q2 with the verifier's text. Both lines stay within 100 columns. No behaviour change.
- Finding 2 (LOW, cosmetic): folded as Q3. The four comment lines become three and the last one is 96 columns. The code is unchanged.
- Finding 5 (LOW): the same defect as finding 2. Q3 covers it, so there is no separate patch.
- Finding 3 (LOW, safety): folded as Q4. I checked it against releaseStolen (doc :7482-7554):
  - The stolen fields clear at :7507-7510, before stowInto and floatItem. A throw after that point would leave a chest with no stolen tag in `_carried[thief]`, and the thief could bank it at full value.
  - A throw before :7507 would repeat on every tick.
  - The `elseif _carried[player] == item` guard matters. Per the "On death" note (:7927), stowInto and floatItem end the carry when they succeed. So a throw after a successful stow or float (for example in notify) leaves the chest alone on the victim's rack or in the water, where it now belongs.
  - The forget-then-endCarry order matches releaseStolen's own "lost" path (:7537-7539).
  - StealService's outer pcall and `_warnedCarry` stay unchanged. They now only catch a throw from unanswerable().
  - I narrowed the inline comment to fit 100 columns and extended the E13b header comment.
- Q5 (follows from Q4): the playtester/reviewer static check (:17361) now lists the new forget site, which sits inside the `stolenFromUserId ~= nil` branch.
- Finding 4 (LOW, Studio only): folded as Q6, for parity with the real-thief facts (:8362-8365, R3's Sinking rule).
  - I checked that `rival.ship` exists: `_rival = { key, ship, tier }`, set at :8694 and nil/Parent-checked at :8711.
  - The comment moves to its own lines so the field line stays short.
  - No current drill raids during a rival sink-settle (P4 sinks it after the V-session raids), so no drill expectation changes.
- No changes to PlayerSchema, Balance keys or values, remotes, tags, the world, the part budget or the walkthrough. The slice stays dark: the OpenSea path is still gated behind `Balance.Server.OpenSeaEnabled = false`. HOOK, the originality verdict and the part budget carry forward from R3 unchanged.

=== WAITING ON AIDEN ===
- None (nothing new this round; the gates from earlier rounds carry forward unchanged)

PATCHES COMPLETE