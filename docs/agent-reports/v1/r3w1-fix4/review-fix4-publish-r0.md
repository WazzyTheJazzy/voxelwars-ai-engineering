=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 (offline, from the Game Master's first C170 run in Studio)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704 per the repo mirror manifest). Not called: the task says DO NOT USE STUDIO.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\review-fix4-publish-r0.md
Architecture: ROOT\design.md, ROOT\contract.md (2.2 KnockbackHold), plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md
Task: Review fix 4 (the KnockbackHold landing rule) through the publish lens. Checks: the switch, FIX\orig = new-r2, a minimal diff, StyLua and Selene, line 1 and the final return, and nothing else changed.
Scope: FOCUSED — 1 script read in full (KnockbackHold: orig 125 and new 146 lines, 271 lines), 12 integration points checked.
- Out of scope:
  - physics feel and the C170 band predictions (correctness lens);
  - exploits in depth (security lens);
  - the Crit fix (fix round 3 owns FallService and GameplayHarness; fix4-crit.md covers it);
  - runtime behaviour (the Studio rerun).
Completeness: every in-scope script read to its last line. That is `return KnockbackHold` at orig line 125 and new line 146 (wc -l 125/146, linesOf 126/147 with the final LF). The integration points were read as targeted ranges in ROOT\new-r2.
Play session: none. No Studio call was made, and nothing was started or written.

FOREMAN FINDINGS: none received: gate not run yet this cycle
- The task has no "Foreman findings:" line, and no gate state exists for the fix-4 tree. ROOT\gate holds round 2's S0-S19 and R14-R17, all "MIRROR GATE PASSED", "blocking (critical/high): 0".
- I ran what the gate runs on the changed file:
  - StyLua 2.5.2 --check (F1): exit 0.
  - Selene 0.29.0 (L1/L2): 0 errors, 0 warnings. The roblox std was proved live on a sample.
- The new file has 0 hits for the tokens that remote-audit, exploit-lint and content-lint match: OnServerEvent, OnServerInvoke, FireServer, InvokeServer, Set/Update/Increment/RemoveAsync, DataStore, loadstring, Permission, productId/gamePassId/assetId, rbxassetid, ProcessReceipt and PurchaseFinished.
- The schema file (StatsService) is untouched.
- The Game Master still runs mirror-gate on the tree with fix 4 applied.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: Contract 2.2 still states the old landing test
Location: ROOT\contract.md section 2.2, "Removal", bullet 1 (line 185). design.md's "on landing (FloorMaterial not Air, after MinHold)" and the plan say the same.   (mirror: n/a, text)
Expected: the contract states the removal rule the code implements.   Actual: the contract says `FloorMaterial ~= Enum.Material.Air` after `MinHoldSeconds`. The fix-4 code needs three things before a floor reading counts: an Air reading since the push, MinHoldSeconds, and the root back within LANDING_RISE_STUDS of its Y at the push (new 114-132).
Impact: the next reviewer of KnockbackHold reads the code against a rule it no longer follows, and could file fix 4 as a contract break.
Fix: Game Master (contract owner) — replace the bullet when fix 4 is merged.
Current code:
```
  - landing: the root's Humanoid has `FloorMaterial ~= Enum.Material.Air` after `MinHoldSeconds`;
```
Replacement code (complete block, paste as-is):
```
  - landing (fix 4): a Heartbeat on which the root's Humanoid has `FloorMaterial ~= Enum.Material.Air`, once a Heartbeat since the push has read `Air`, after `MinHoldSeconds`, with `root.Position.Y` at most its Y at the push plus `LANDING_RISE_STUDS` (0.5, a commented local constant in KnockbackHold);
```

#2 [LOW]: The apply chain and the probe pins still name the r2 KnockbackHold
Location: ROOT\digest-chain-r2.json and ROOT\digest-chain.json (fix round 3's, 16:28), write 2: create, after 4149 / 3156247324 / 126. Also ROOT\apply\proof-r2\probe-r2.luau line 14.   (mirror: ReplicatedStorage/Shared/KnockbackHold.luau)
Expected: the next Studio apply writes and proves the fix-4 Source.   Actual: every pin names the r2 Source, as a create. Studio already holds that Source (reports\apply-studio-r2.md line 21), so fix 4 goes in as a replace, and every later post digest in the chain moves.
Impact: an apply on the old pins refuses the new file on its hash. Pins edited by hand can drop the proof.
Fix: Game Master — when merging fix 4 with fix round 3, apply ReplicatedStorage.Shared.KnockbackHold as a replace. Before is 4149 / 3156247324 / 126, and after is 5396 / 1403995804 / 147 (bytes / djb2 / linesOf, computed here with ROOT\integrate\lib.mjs). Recompute the chain from that, and re-prove the write with the probe.

#3 [LOW]: LANDING_RISE_STUDS is a file constant, not a Knockback row
Location: ReplicatedStorage.Shared.KnockbackHold:44-46   (mirror: ReplicatedStorage/Shared/KnockbackHold.luau:46)
Expected: every tunable is a Config row (contract rule 0.9). This fix may not touch Config, so a named, commented constant is allowed, and this one has its comment.   Actual: `local LANDING_RISE_STUDS = 0.5`, which tKnockSweep cannot reach.
Impact: none now. A later change to the landing tolerance will be a code change, not a row write.
Fix: luau-scripter — at the next Config change (not in this fix), add `LandingRiseStuds = 0.5` to Config.Gameplay.Knockback and to `KnockbackRows`, and read `r.LandingRiseStuds` instead of the constant.

KID SAFETY:
- Paid grants: none in this change; the new file has no MarketplaceService code (0 hits). The place-wide grep needs Studio and was not re-run. The last gate states (S18, S19) read remote-audit purchaseRegions 0.
- ProcessReceipt count: this change adds none (0 hits in the new file). It was not re-counted offline; the round-2 gate states are unchanged by this file.
- PolicyService: not applicable. This change has no paid random items and no trading.
- Free text between players: none. This change has no TextBox, TextService or chat code.
- Client-supplied amount/reward/position/outcome: none, and the change adds no remote.
  - Combat_Knockback stays server-to-client, and the server picks the vector (CombatService:294-297).
  - The client's KnockbackHold moves only its own root, after `typeof(velocity) == "Vector3"` (Interact:1231-1245).

VERIFIED CORRECT:
- Security: there is no handler in this file. The only path into it from the network is Interact's Combat_Knockback listener, which is server-to-client and type-checked (Interact:1234). Its Apply call is wrapped in pcall, with today's velocity set as the fallback (1177-1181).
- The switch (with Config.Gameplay.Enabled false, no caller reaches Apply):
  - CombatService:
    - Apply's only server call is heldKnockback (CombatService:188-197).
    - heldKnockback is reached only under `kbOn = GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback` (273, 294-297).
    - Off, the path is knockback() (174-184): a velocity set for a bot and the one-argument FireClient for a player, as live.
  - CombatService's module scope:
    - It requires the module at module scope (33), as contract rule 0.3 allows.
    - After fix 4, KnockbackHold's module scope is still inert: one GetService, the Config require, the type declarations, three constants (the new one is a number), the `holds` table and the functions. Nothing calls Instance.new, Connect or task at require time.
  - Interact:
    - The module is resolved lazily (HOLD_MODULE 92, holdApi 149-150).
    - heldPush runs only after `hold == true and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled` (1235-1239), which short-circuits when the switch is off.
    - With the switch off, the server never sends `true`.
  - GameplayHarness:
    - It uses only Clear and Held (511, 578/606, 988), all on c170's paths.
    - Init asserts Studio (1691-1694) and registers c170 only after `if not GAMEPLAY.Enabled then return end` (1695-1697).
    - tKnockSweep asserts Studio and the predicate (1625-1632).
  - No other caller exists:
    - A grep over all 18 new-r2 files and the repo mirror (155 scripts, 2026-11-23T01:45Z) finds KnockbackHold only in Config (a comment), CombatService, Interact and GameplayHarness.
    - Main.server and ClientMain do not name it.
  - Config: new-r2's `Config.Gameplay.Enabled = false` is at line 716. The preview (1335-1341) is gated on IS_STUDIO, so a live server or client never turns the switch on.
- Byte identity:
  - FIX\orig equals ROOT\new-r2 byte for byte: cmp is clean, and both have sha256 95c68b7a7935f9626bd044387f3e41e0b85f60248ad2b31d9179b4b047f4cc6e.
  - Both read 4149 bytes / djb2 3156247324 / 126 lines, the values Studio's r2 apply wrote and proved (reports\apply-studio-r2.md line 21; apply\proof-r2\probe-r2.luau line 14).
  - ROOT\new's KnockbackHold also equals new-r2, so fix 4 does not collide with fix round 3. ROOT\new differs from new-r2 only in FallService and GameplayHarness.
- Minimal diff: diff -u orig new shows three hunks and nothing else.
  - The header paragraph: orig 15-17 becomes new 15-24.
  - The constant and its comment: new 44-46.
  - The Heartbeat landing block: orig 104-111 becomes new 114-132.
  - Apply's push, the LinearVelocity setup, Clear, Held, Died, Destroying, MaxHoldSeconds and the decay line are byte-identical.
  - No exit was removed, so every hold still ends by MaxHoldSeconds and `holds` still empties.
- No new error path inside the Heartbeat callback, where an error would leave a hold on for good. The new reads are root.Position.Y, humanoid.FloorMaterial (only under `if humanoid`), and the same r.MinHoldSeconds / r.MaxHoldSeconds rows as before.
- Conventions:
  - Line 1 is `--!strict` and the last line is `return KnockbackHold`.
  - LF only (0 CR), no BOM, one final LF; 5396 bytes, under 200,000.
  - StyLua 2.5.2 --check with games\voxelwars\stylua.toml: exit 0 on orig and new.
  - Selene 0.29.0 with games\voxelwars\selene.toml: 0 errors, 0 warnings, 0 parse errors on orig and new. The roblox std was proved live on a sample: game, Enum and Vector3 were accepted, and an undefined global and an unused local were flagged.
  - FIX\lint's two .toml files equal the repo's configs byte for byte.
  - The new tolerance is a named local constant with a comment, as this fix allows. Every other tunable is a Config.Gameplay.Knockback row read at the call.
- Nothing else changed:
  - FIX\new holds one file, and FIX\orig holds its pair.
  - Config is not in FIX\new.
  - The repo working tree is clean (git status empty at c1e42d54).
- Diagnosis 1 (the hold ends at MinHoldSeconds): CONFIRMED by the r2 code.
  - Of the r2 hold's exits, only `landed` (orig 109-111) can end it in the first frames. place() clears before the hit (GameplayHarness:505-511), and Died and Destroying do not fire during a throw.
  - 5-6 heartbeats at 30 studs/s with the 0.15^dt decay carry about 2.3-2.8 studs, which matches the measured 2.29-2.79.
  - The fix does not depend on why FloorMaterial reads a floor. It needs one Air reading first, and the height check stops a floor reading high on the way down from counting.
- Diagnosis 2 (Crit inside the spawn grace): NOT SUPPORTED by the code.
  - The grace runs 2 s from the track's first sample in a Playing match (FallService:166-181). It restarts only at Spawned, at a new character, or at a move over TeleportStuds 20 (192, 320-325).
  - The Crit mark first waits for Duels' damage to open both ways (GameplayHarness:663-664; Duels Grace 3 s), then runs the whole control pair, so the real lift comes seconds after the grace ends.
  - The 8-stud lift (106) is under 20, and heal() and place() keep the same character.
  - Fix 4 does not touch the Crit path. C170 Crit stays failing until fix round 3 lands its harness change (fix4-crit.md #1).
- Not confirmed:
  - A strict type check: no luau-analyze binary was available offline. The new code compares two booleans and numbers, and Studio's Script Analysis on the apply confirms it.
  - The new bands (KnockBot and KnockPlayer about 8.9-9.9 studs, SprintHit about 16.5-18.5): the C170 rerun with the preview on shows them. SprintHit's top sits about 0.5 studs under 19 (fix4-kh.md #2).
  - Holds now run most of MaxHoldSeconds on every throw. A push into a wall, or up onto a higher block, keeps the plane push on for up to 0.45 s at MaxForce 1e5. The bound is unchanged, so this is no publish risk with the switch off. The playtest step: in Duels, hit a bot against a wall and up a one-block step, and watch that it neither sticks nor climbs.

WAITING ON AIDEN:
- None

FIX ORDER: #2 before the next Studio apply; #1 when fix 4 is merged; #3 at the next Config change. None blocks.

VERDICT: PASS
