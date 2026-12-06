<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; evidence verbatim in substance. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2, KitProbe evidence-id fix, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit; DevPlayLock nil
Architecture: roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A1-A4); play-run ISSUES #1
Mode: E (fix), Edit only. No play session, no save, no publish, no commit.

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.KitProbe: 24376/752794633 → 25040/3353461326, 737 → 742 lines [surgical; pre-hash checked; one hash-guarded apply with three unique anchors and the post-hash checked against a locally built file]
  - `run(id: unknown)` → `run(id: unknown, tag: unknown)`, with `local evidence = if type(tag) == "string" then tag else "C150" .. name`.
  - `evidence` is the `id` of every answer (the four error encodes and `out.id`).
  - The header (old lines 8-9 and 29) and the comment above `run` document the ids. `OnInvoke = run` is unchanged; a BindableFunction passes every Invoke argument through.
  - Every other line is byte-identical.

INTERFACE CONTRACT (matches KitHarness lines 107-112): Hidden → C150Hidden; Hidden with tag "C150HiddenClasses" → C150HiddenClasses; Unprompted → C150Unprompted; RoomOutfit → C150RoomOutfit; RoomHead → C150RoomHead; RoomCape → C150RoomCape. A non-string tag is ignored. MetaHarness.clientEvidence and KitHarness are unchanged.

EDIT-MODE PROOF (no play, no yields):
- Setup: a nil-parented clone of the live KitProbe, required with stub deps (UserInputService stub, Shared pointing at fresh clones of Theme, MetaConfig, Config and ClassKits, a stub player); `run() body identical to live: true (848 bytes)`. Edit's require cache serves an older MetaConfig with no Wardrobe key, so a sandbox needs fresh clones.
- Room off: `A Hidden -> id=C150Hidden ok=false | {"id":"C150Hidden","why":"the dressing room is off (Theme.Wardrobe.Enabled)","ok":false}`. Unprompted, RoomOutfit, RoomHead and RoomCape → C150Unprompted, C150RoomOutfit, C150RoomHead, C150RoomCape. `A Hidden+tag -> id=C150HiddenClasses`. `A Hidden+7 -> id=C150Hidden` (non-string tag ignored). `A unknown -> id=C150Nope ok=false | {… "why":"unknown reading Nope" …}`.
- Erroring reading: `B RoomOutfit -> id=C150RoomOutfit ok=false | {"id":"C150RoomOutfit","why":"sandbox: no room","ok":false}`; `B RoomOutfit+tag -> id=C150Tagged`.
- Completed reading (the `out.id = evidence` path): `C RoomHead -> id=C150RoomHead ok=false | {"ok":false,"controlFailed":true,"slot":"Head","id":"C150RoomHead","control":{"rule":"Release1","cards":0},"real":{…}}`. The reading's own id was replaced by the evidence id; ok=false only because the stub room has no cards. `C RoomCape+tag -> id=C150CapeTag`.
- Sandbox destroyed; live KitProbe 25040/3353461326.
- Not provable in Edit: live readings ok=true under the new ids, and clientEvidence accepting them with no re-tag. That is the play proof.

PLAY PROOF LINES (computer-player):
- Client, rows as shipped (DevKitSale off, before kitBegin): `return game.Players.LocalPlayer.PlayerScripts.Controllers.KitProbe.Run:Invoke("Hidden")`; optional `…Run:Invoke("Hidden", "C150HiddenClasses")`; `…Run:Invoke("Unprompted")`.
- Client, after kitBegin (DevKitSale on): `…Run:Invoke("RoomOutfit")`, `…Run:Invoke("RoomHead")`, `…Run:Invoke("RoomCape")`.
- Each answer's "id" reads the matching C150 id with no editing.
- Server, for each: `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall` / `return game:GetService("HttpService"):JSONEncode(call:Invoke("clientEvidence", { id = "C150Hidden", json = [==[<the client answer, verbatim>]==] }))`, with id C150HiddenClasses, C150Unprompted, C150RoomOutfit, C150RoomHead or C150RoomCape as needed. Expect `{"ok":true,"id":"C150Hidden"}` and so on.
- Then `check C150` (after kitGemPath and kitReceipts) must read KitMarks 8 of 8 with Hidden=pass and RoomSource=pass.

MIRROR AND GATES (scratch, workk2c): dump K2c1794502972 (144 scripts, 18 pages, 0 bad); write-mirror exit 0. Against workk2b: 143 unchanged, 1 changed (KitProbe). mirror-gate on the copy PASSED, 0 findings. Selene 0; StyLua clean.

VERIFICATION: read back (bytes and hash equal the local build; `--!strict` first; `return KitProbe` last). No remote, handler or DataStore change; StatsService 40407/1721791440. Unchanged: Theme 74025/1713140608, MetaUI 92452/2271069515, MetaConfig 113701/1244387289, Rewards 50417/3295405079, KitHarness 55856/1972860636, MetaHarness 134744/1393927827. 144 scripts, no strays. Console: only the first sandbox's load error (destroyed).

ISSUES: none. (Play-run #2, the walkthrough's kitReceipts expectation under A4, is the Game Master's.)
WAITING ON AIDEN: none new (ask 45 stays open; the edit is unsaved in Team Create).
TOTAL: 1 script, +5 lines
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-12, Edit):
- script_read KitProbe 699-742 shows the new `run`, with `evidence` used in all five answers.
- Fresh no-yield dump GMk2h1794503135 (144 scripts, 0 bad) → write-mirror exit 0. Only KitProbe changed (25040/3353461326) and the manifest.
- mirror-gate PASSED (reports/v1/gate-k2-probeid.json).
- Sent to luau-reviewer round 4.
