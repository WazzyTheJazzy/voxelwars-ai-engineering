# roblox-architect: K2 amendment: unlock text and walkthrough

2026-11-12T18:05:16.253Z · session 8ff8459d · 5285 characters

---

Cycle: VoxelWars Release 2 "Wardrobe", Class Kits pre-K3 amendment, 2026-11-12
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits-a5.md (you have no Write tool; return the document as your final message and the Game Master files it verbatim)
Task: TYPE C amendment to the Class Kits spec, two items, before K3 puts any Kit on sale.
Genre: VoxelWars, the existing six-minigame voxel hub game (already designed and live; this is not a new game)
Kits: T-Interactive/kits/README.md
Content label target: Minimal
Architecture (read these; they are the current design):
- T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits.md: your Class Kits spec, especially section 5 Entry points and flow, section 6 Kid safety, section 7 rows (the Kit Desc at :268), section 8 UI, the Config table (:514), Check C150 and the PLAY-TEST WALKTHROUGH (:605-636).
- T-Interactive/games/voxelwars/reports/v1/game-master-class-kits-amendments.md: A1-A4, which win over the spec. A4 (Aiden): Kits are Gems only, 220 each; the Champion Bundle R$199 is the only new developer product.
- T-Interactive/games/voxelwars/architecture-wardrobe.md: the dressing room the offer sheet lives in (sections 4, 7, 8).

WHAT WAS BUILT AND PROVEN (K2, 2026-11-12; read for facts, do not re-review):
- reports/v1/luau-scripter-k2.md: the build, with every instance path and copy key.
- reports/v1/luau-scripter-k2-fix2.md: the phone layout fixes. The offer sheet chips are a 2x2 grid on phones; the chip Label is 239 px wide at 772 and 277 px at 844; the text floor is 14 px.
- reports/v1/computer-player-k2.md: runs 2 and 3. Run 3 passed C150 8 of 8 by real input.
- reports/v1/roblox-playtester-k2.md: #1 is item A below.

ITEM A (buglist R2-K2-HONEST): where, if anywhere, the honest-unlock line shows.
- Meta.ClassKits.Copy.HonestUnlock = "Unlocks the %s if you don't have it, same stats as earning it." is defined, and no script reads it. Each Kit row's Desc also carries the sentence. Today a player sees only:
  - the card ClassLine "Includes the %s class", "You own the %s" or "Needs the %s class first";
  - the sheet's OfferLine (the same lines);
  - the Contents line "%s · %s title".
- Decide one of:
  - (1) show it, saying exactly where: a surface (the KitCard, the offer sheet's OfferLine, the class chip's Label, or the Rewards toast), when (only while the class is not owned?), and the exact copy. It must fit the measured widths at 772 and 844 at 14 px, or say how it wraps;
  - (2) drop the key and the Desc sentence, with the reason.
- Weigh honest selling and kid safety (section 6), not pressure. Say whether the Desc field is shown anywhere at all, from luau-scripter-k2.md or by reading src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau.
- Give the luau-scripter an exact change list: the copy key, the reader and the surface. No new remote, no new data.

ITEM B (buglist R2-K2-STEP9): rewrite the C150 PLAY-TEST WALKTHROUGH so a computer-player can follow it as written and pass. Run 3 (computer-player-k2.md) is the order that passed. The findings to fold in:
- kitBegin takes the Knight and Tank classes away for the run.
- kitGemPath makes its one real buy on ClassKit_Knight. So the walkthrough's real-click buy must be another Kit (run 3 used ClassKit_Builder, whose class the profile owns), and kitGemPath runs late, before kitReceipts.
- RoomOutfit proves all 8 Kit room paths while none is owned. So the room steps (Classes → a class card's Kit button → the sheet → Back → the Outfit, Head and Cape chips with RoomOutfit, RoomHead and RoomCape → the room's close) come before any real buy.
- KitProbe answers carry their evidence id:
  - Run:Invoke("Hidden") answers as C150Hidden;
  - the Classes-panel reading is Run:Invoke("Hidden", "C150HiddenClasses");
  - Unprompted, RoomOutfit, RoomHead and RoomCape answer as C150Unprompted, C150RoomOutfit, C150RoomHead, C150RoomCape.
- Send each answer to `clientEvidence { id, json }` verbatim. Read Unprompted near the end, after the E-opened panels, expecting count 0.
- A4 step 9: the Tank Kit's GemButton is disabled (Active false) while the Tank class is not owned, and it fires nothing. Its ClassLine reads "Needs the Tank class first". The server's classfirst refusal is proven by kitGemPath.
- Step 14: kitReceipts expects granted 1, replayed 1, changedOnReplay 0, prompts 0, because only the Champion Bundle has a receipt.
- A GemButton's price text is in its child Label.
- Read the Moments toast right after a buy click. A read chunk in flight across a real room close makes execute_luau restore the Scriptable camera it saw, so close the room by real input and read the camera in a fresh chunk.
- Use the click paths in "LocalPlayer.PlayerGui…" form.
Keep the Proof line (KitMarks 8, Check_C150 true), the Controls, Hazards, Preconditions (no game in front, Studio drawing, DevPlayLock) and the Abort list, updated where these findings change them.

Return a short amendment document:
- the header `# VOXELWARS CLASS KITS — Amendment A5`;
- ITEM A with its decision and change list;
- ITEM B as the complete replacement PLAY-TEST WALKTHROUGH section;
- WAITING ON AIDEN (a list or - None);
- ending with ARCHITECTURE COMPLETE.
Do not price anything; do not change A1-A4.
