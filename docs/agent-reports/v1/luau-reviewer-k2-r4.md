<!-- Filed by the Game Master from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-12. Verbatim in substance. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2, review round 4, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). Not called this round: a roblox-playtester play session ran in parallel, so the repo mirror was reviewed instead (byte-identical to a fresh Studio dump).
Architecture: reports/v1/roblox-architect-class-kits.md (C150, PLAY-TEST WALKTHROUGH steps 3-4) + game-master-class-kits-amendments.md (A1-A4)
Task: review the KitProbe evidence-id change (the reading name becomes "C150"..name, or the given tag); verdict for K2.
Scope: FOCUSED. 0 scripts read in full.
- Read: the whole KitProbe diff against HEAD 20f1409c (+17/−12, the header comment and `run` only).
- 4 integration points: the KitHarness evidence constants (106-112); hiddenClient (1198-1280) and roomSourceClient (1329-1395), every field they read; MetaHarness clientEvidence (2922-2933); KitHarness.Init's Evidence wiring (MetaHarness:4175-4181).
- `git diff HEAD --stat` shows only KitProbe and the manifest changed.
Completeness: every changed line read. The mirror KitProbe is 25040 bytes, djb2 3353461326, `--!strict` first, ending `return KitProbe`.

FOREMAN FINDINGS: 0 received (MIRROR GATE PASSED, reports/v1/gate-k2-probeid.json)
- No remote, FireServer or handler added. KitProbe stays Studio-only: Init asserts Config.IsStudio, it is required only under `if Config.IsStudio`, and the Run bindable is created only in Init.
- The preview R1 on TrainingHarness:4564 remains FALSE POSITIVE, with the GATE-CLEAN pending (#1).

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)
#1 [LOW]: remote-audit still blind to Net.Get on master, and the preview R1 at TrainingHarness:4564 still needs its GATE-CLEAN (carried from rounds 1-3). Fix: Game Master (pipeline): merge af6cdc2a with a test-roots exemption for ServerStorage/VoxelTest, then re-run gates.test.mjs. Waiting on Aiden's OK.

THE THREE QUESTIONS:
1. The change is limited to the evidence id.
   - `run` now takes `(id, tag)` with `local evidence = if type(tag) == "string" then tag else "C150" .. name`.
   - All five answers (unknown reading, room off, reading error, encode failure, success) use `id = evidence`.
   - Dispatch still uses `READINGS[id]`. No reading body, control, drive/acting path, watcher or Init line changed; the other edits are header comments (13-14, 34-35).
2. The ids match what KitHarness reads (KitHarness:107-112):

   | Invoke | Answer id |
   |---|---|
   | Run:Invoke("Hidden") | C150Hidden |
   | Run:Invoke("Hidden", "C150HiddenClasses") | C150HiddenClasses |
   | Run:Invoke("Unprompted") | C150Unprompted |
   | Run:Invoke("RoomOutfit") | C150RoomOutfit |
   | Run:Invoke("RoomHead") | C150RoomHead |
   | Run:Invoke("RoomCape") | C150RoomCape |

   MetaHarness clientEvidence stores a reading only when `decoded.id == args.id`, keyed by that id, and passes the table to KitHarness as `Evidence` (4177), where `evidenceOf(id)` reads it. A probe answer sent under its own id is now accepted as it stands.
3. No harness check depends on the old reading-name id.
   - hiddenClient reads `devSale`, `rowsAsShipped`, `real.*` and `control.*` from C150Hidden; `ok` from C150HiddenClasses; `real.count` from C150Unprompted.
   - roomSourceClient reads `devSale`, `real.*` and `control.*` from C150RoomOutfit; `real.*`, `control.cards` and `slot` (fail text only) from C150RoomHead and C150RoomCape.
   - Nothing compares `e.id` or any field to the reading names. The only "Hidden" literal is the help text in hiddenClient's no-evidence message (KitHarness:1206), which is still correct.

KID SAFETY:
- Paid grants only in ProcessReceipt (ReceiptService:82, count 1); KitProbe fires no remote and grants nothing.
- PolicyService not applicable.
- Free text none.
- Client-supplied amount/reward/position/outcome none.

VERIFIED CORRECT:
- Studio-only read-only test code with no network surface; `tag` arrives only through a client-local BindableFunction in Studio.
- No data touched; no new connection or state.
- The probe ids, the MetaHarness filter and the KitHarness constants agree for all six ids.
- `--!strict`; comments describe the contract.
- Note for the run sheet:
  - Walkthrough step 4 (roblox-architect-class-kits.md:615, "Probe Hidden again") must call `Run:Invoke("Hidden", "C150HiddenClasses")`. Otherwise the answer is C150Hidden, and the `clientEvidence { id = "C150HiddenClasses" }` call is refused.
  - That cannot give a false PASS or FAIL, because C150HiddenClasses is optional.
  - The C150 8/8 play pass was earned with a transport re-tag; the next play run should send the answers untouched.

WAITING ON AIDEN:
- None (ask 45, ask 48, the pipeline OK for af6cdc2a and saving the Team Create edits stay as filed).

FIX ORDER: n/a for K2; #1 is the Game Master's pipeline item.

VERDICT: PASS

---
GAME MASTER DECISION (2026-11-12): accepted. The computer-player brief uses the tagged call for step 4 and sends every probe answer untouched, so the walkthrough run is the play proof of the code as it now stands.
