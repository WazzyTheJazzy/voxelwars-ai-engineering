<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; evidence verbatim in substance. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2, KitProbe Unprompted input fix, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit; DevPlayLock nil; no play session (OpenFront in front)
Architecture: roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A1-A4); the computer-player's C150 walkthrough result (KitMarks 6 of 8)
Mode: E (fix), Edit only.

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.KitProbe: 25040/3353461326 → 25736/4254766813, 742 → 750 lines [surgical; pre-hash checked; one hash-guarded apply with 4 anchors and the post-hash checked against a local build]
  - Init: one local `markInput()` (`lastInputAt = os.clock()`), connected to UserInputService.InputBegan, ProximityPromptService.PromptTriggered and ProximityPromptService.PromptButtonHoldBegan. The old inline InputBegan closure did the same.
  - New `local ProximityPromptService = game:GetService("ProximityPromptService")`.
  - Comments updated: the header's Unprompted entry and the comment above `watch` say a prompt trigger is the player's input.
  - Unchanged: the control (`unpromptedReading`), `watch`/`check`, PROMPT_WINDOW (3); no suppression added.

EDIT-MODE PROOF (non-yielding chunks):
- Property-changed handlers did not run inline (`changed-handler ran inline: false`), so watcher checks are deferred in this DataModel.
- All 15 Workspace.Map StationPrompts have `hold=0`, so PromptTriggered is the signal that matters; PromptButtonHoldBegan covers a future hold prompt.
- Four sandboxed clones (fresh Theme, MetaConfig, Config and ClassKits; stubs for ProximityPromptService, UserInputService and the player with a fake HubPanels > ShopPanel > KitsTitle); the code under test byte-identical to live (`Init true, watch true, watchSurfaces true`).
- Each case fired its synthetic stamp, then showed KitsTitle:
  - `PromptTriggered: unprompted count 0 … -> not counted (input)`
  - `PromptButtonHoldBegan: unprompted count 0 … -> not counted (input)`
  - `InputBegan: unprompted count 0 … -> not counted (input)`
  - `NoStamp: unprompted count 1 (watched 1, lastInput -inf) [KitsTitle inputAge inf] -> counted, as the control must`
- Sandboxes destroyed; strays 0; `_G` cleared.
- Not provable in Edit: that a real trigger's PromptTriggered handler runs before the checks the panel open queues. Under deferred signals it should: the service handler is queued with the prompt's own Triggered handler (MetaUI:2279-2285), and the open's Visible changes queue the watcher's checks after both.

WOULD A REAL PLAYER'S E ALREADY FIRE InputBegan? Most likely yes. A physical key, gamepad button or tap reaches UserInputService.InputBegan, and `markInput` ignores gameProcessedEvent. The walkthrough's inputAges (9.88 and 16.55, the time since the Q press) show the Studio MCP's E reached the prompt with no InputBegan the probe saw. The prompt stamp makes the probe right for both.

PLAY PROOF LINES:
1. Open the Shop by E at Workspace.Map.ShopStall and the Classes panel by E at Workspace.Map.ClassesHall.
2. Client: `…KitProbe.Run:Invoke("Unprompted")` must read `"id":"C150Unprompted"`, `"ok":true`, `"real":{"count":0,…}`, `"controlFailed":true`, `"control":{"counted":1}`.
3. Server clientEvidence must answer `{"ok":true,"id":"C150Unprompted"}`.

MIRROR AND GATES (scratch, workk2d): dump K2d1794505440 (144 scripts, 0 bad); against workk2c, 143 unchanged and 1 changed (KitProbe); mirror-gate PASSED, 0 findings; StyLua and Selene clean.
VERIFICATION: read back (bytes and hash equal the local build; `--!strict`; `return KitProbe`; compiles). No remote, handler or DataStore change; StatsService 40407/1721791440. Other K2 hashes unchanged. Console: only the scripter's own check of `workspace.SignalBehavior` ("not a valid member").
ISSUES: none new.
WAITING ON AIDEN: none new.
TOTAL: 1 script, +8 lines
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-12, Edit):
- script_read KitProbe 730-750 shows `markInput` connected to all three signals.
- Fresh no-yield dump GMk2i1794505557 → write-mirror exit 0; only KitProbe changed (25736/4254766813).
- mirror-gate PASSED (reports/v1/gate-k2-promptinput.json).
- Sent to luau-reviewer round 5.
