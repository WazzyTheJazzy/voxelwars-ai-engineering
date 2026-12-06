=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 2b
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (Edit; place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-notes2b.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Task: re-review notes 2b: the first-person bow's new flow and T21.
Scope: FOCUSED — the game-code diff against e93c099 read in full: ViewModel, Rewards, Config, and ViewModelClips by its keys. Read around it: ViewModel lines 95-424 and its step, Rewards' pumpHub, queueMedium and flushMissedRolls, WalletDisplay.Release and Freeze. Test files searched for live reach only.
Completeness: nothing unread in scope. You checked the Studio bytes and hashes.
Play session: not checked. I made no Studio call and no code ran. Everything below is from reading the mirror at 2026-11-04T18:11:18Z, uncommitted.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No server script or handler is in the game-code diff, and no remote changed, so blind spot #21 does not apply.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched. T21 is display only, and CrateService is not in the diff.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: not applicable, no paid random or trading touched.
- Free text between players: none added.
- Client-supplied amount/reward/position/outcome: none; nothing new is sent to the server.

VERIFIED CORRECT:
- 1. The bow's flow: it cannot loop or stall, and `top` is right at every step.
  - The chain has one direction: BowRelease, then Bow, then BowEase, then nothing. Each ends once, so there is no cycle.
  - stepTop(0) recurses one level only: the new motion starts at T = 0, below its Length. It then returns, so the old `current` is dropped cleanly.
  - The joins do not jump. BowRelease into Bow blends from the last pose. BowEase's first key equals Bow's last, and its last key is zero, so ending moves one ordinary step, with baseHeld letting the bob back.
  - The timing: 0.3 + 2.25 + 0.3 = 2.85 s against a 3 s cooldown. A slow frame rate can overrun a little; a shot arriving then just restarts from the current pose over BlendIn, and it never blocks.
  - Too little Cooldown: spare at or below 0 gives rate 1, and a tiny spare gives a huge rate that finishes next frame. Either way the chain ends.
  - Switch away and back: Equip replaces `top` and drops the chain, and the bow comes back at rest while it cannot fire. That is display only, as the builder says.
  - Zoom out and back, or death: hide() clears `top`, and there are no timers to leave behind. The bow comes back at rest with no motion.
  - Holding the button on a block: Mine waits for the chain, because a playing motion that is not Stopping blocks it.
  - The `current.Rate > 0` guard keeps DebugPose's frozen poses from chaining.
  - setItem: `first` now starts nothing on a bow, and a change starts Equip, as for every other item.
  - Combat: confirmed. Interact and CombatService are not in the diff, and neither are Items or AnimationData. No combat or BowCooldown row changed in Config, so timing, charge and arrow are untouched, and so is third person.
  - One thing to keep in step: bowDrawRate reads BowEase's length from the clip but the release from Config's BowReleaseSeconds. Both are 0.3 today, so a future change to BowRelease needs both.
- 2. BowHoldsDrawn = true: by reading, it would work.
  - Its only readers are motionAfter, bowDrawRate and setItem.
  - Select draws at BowSelectSeconds, and zoom-in shows it drawn. HoldLast keeps it drawn, because motionAfter returns nothing for Bow.
  - A shot blends from drawn to BowRelease over 0.06 s, about as fast as the old restart did, then draws again with spare 2.55, drawn at 2.85 s.
  - It has not been run, and I did not read what C81 expects on true.
- 3. T21: a held roll reaches the player once.
  - It goes to module-level missedRolls, and `Mode` going nil runs flushMissedRolls.
  - Not lost: the row queues through queueHub, and pumpHub retries when the hub is busy. If he goes straight into another match, it waits in hubQueue. The only drop is `if row`, for an id Config does not know, the same as any missed roll.
  - Not doubled: the branch is either held or started, and flush swaps the table before reading it. A reveal cut off by the same match start and a late roll are two rolls, so two banners is right.
  - Wallet: Release clears awaitingOpen and counts to the truth, and flush's comment expects that.
  - Live: this is the new path on live too, and the only change is a late roll becoming a banner on return. Nothing about the grant changes.
  - oldRollPath: only OldRollPath in the table from _TestApi can set it, and _TestApi asserts Config.IsStudio before building that table. Its callers are CutsceneProbe and TrainingProbe, both Studio only. It stays false live.
- 4. Head and Limb: no degenerate case with these rows.
  - Head and Limb are already within 0.0004 of perpendicular (dot product), so the orthogonalising barely moves Limb.
  - fromMatrix gets X = head, Y = limb, Z = head x limb, which is orthonormal and right-handed.
  - NaN needs Limb parallel to Head, which only a bad Config edit could do, the same as `basis` already.
  - Other rows: a row with neither Head nor Tip falls back to ItemTip for ItemBlade, and the old Gun Tip and Facing rows are gone with no reader left.
- Publish safety: unchanged apart from T21. ViewModel, ViewModelClips and the new Config rows load or matter only behind Polish. Theme is not in the diff.
- Test files: the harness's Meta_Result fire runs only in TrainingHarness, under Main's Config.IsStudio. TrainingProbe is required under IS_STUDIO and asserts it.
- Not confirmed:
  - No code ran in this review.
  - BowHoldsDrawn = true is by reading only.
  - T21's real same-packet race has not been seen; C86 stands in for it.
  - Whether "drawn while reloading, lowered when ready" feels right is Aiden's call. It is the opposite of the third-person clip.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
