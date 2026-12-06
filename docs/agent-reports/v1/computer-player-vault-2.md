=== TEST REPORT ===
Cycle: voxelwars polish round, premium Vault, step 7 (second run)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704); id unchanged after play start
Report path: T-Interactive/games/voxelwars/reports/v1/computer-player-vault-2.md
Architecture: T-Interactive/games/voxelwars/architecture-vault.md
Task: play the premium Vault per the walkthrough and prove VaultMarks 7 and C123 PASS

Level completed: yes

GOAL VERIFICATION:
- Win signal: ServerStorage.VoxelTest attribute VaultMarks = 7, and C123 PASS
- Observed (Server, after step 8 bridge + t123Tally): VaultMarks=7; tally {"ok":true,"marks":7}; t123End {"ok":true,"client":true,"marks":7}
- C123: {"ok":true,"pass":true,"id":"C123","evidence":"C123Server clean | C123Client clean | VaultMarks 7 of 7 | hidden 14 parts, HubDress 14, wanted 14 (live); controls failed: Hidden 1, Placed 1 | client marks passed: Answer,FX,Idle,Near,Rest"}
- Match: yes
- Game responded: panel opened on real E press, closed by real CloseButton click; chests animated per probes
- Pre-session state: fresh (VaultMarks 2 after t123Begin)

STEPS SEEN
1. Spawn ok, then t123Begin: TownLayout true, no [HubDress]/[HubShowpieces] console lines, hidden.reported 14 (want 14, fails []), placed fails [], VaultMarks 2. Player at (4.0, 210.7, 74.0).
2. Walked via (60,208.5,79) to (65.4, 204.7, 79.0) (HRP height), stood ~6.5 s. Idle: fails []. Wood period 3.20 s, high 3.0; Gem period 3.80 s, high 3.5, crest turned 144 degrees.
3. At (71.6, 204.7, 79.0). t123Policy false then true (1 s each) before Near. Near: fails []; shown 0.311 s, policy off hides Gem 0.58 s / Wood 0.47 s legs, policyOn 0.313 s, shown again 0.310 s.
4. Real E press: CratesPanel visible true. Odds on cards: 62%, 26%, 9%, 3%, 35%, 38%, 19%, 6.5%. Answer probe while open: fails []; Wood peak 14.999 deg at 0.169 s, Gem peak 14.98 deg at 0.248 s, Gem knock 0.0800 s after Wood, puffs 22, answered 1 each, presses 1 (the probe counted one press). Close by CloseButton click: panel Visible false within 2 s, no transport needed.
5. t123Rest ok, waited 15 s.
6. t123Fx ok, waited 9 s. Screenshot (viewport renders): Wood and Gem chests on plinths with gold glints, vault door behind. Shaft not visible in daylight (as known).
7. C48 skipped as instructed.
8. Client C123Client: seen 5, done true, passed [Answer, FX, Idle, Near, Rest], fails []. Bridged via clientEvidence (JSON typed in by me, identical to the Client result), tally 7, end, check C123 pass.

MOVEMENT AUDIT: character_navigation WORKS (every leg arrived within 0.4 studs of target X/Z); keyboard E WORKS (panel opened). Mode: NAV + E. AgentControl fallbacks: none; no transports used (E and CloseButton click both worked).

ROUND BUDGET: about 20 calls of 30, about 6 min, time-boxed no. Deaths: 0.

Issues Found:
- None
(Notes, not issues: the per-step "marks" in t123Rest/t123Fx replies read 2 until the bridge, as the "As built" note says. ChecksPassed read 1 after only C123 was run; C115-C118 in ChecksPassed were not run this run, as instructed.)

Console: clean for this feature; only "ContentId ... Asset content representation is being generated" lines (14, asset processing, pre-existing, not feature related) and harness ready lines.
Screenshots: 1 taken, 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: no (never installed; VoxelTest harness used)
DevPlayLock: set before play, cleared after (nil confirmed)
PLAY SESSION STOPPED: yes (get_studio_state = Edit only)
