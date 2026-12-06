=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, Slice 10 phase E3 (code half), offline review of a PREPARED change (nothing applied)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s10-e3-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decision 17 :175-191, IconRects :413-418, Checks :570-584, E3 :705-708) plus reports/v1/game-master-s10-amendments.md
Task: Wire atlas-v6 (rbxassetid://111383700155179) and the 34 KIT_CELLS rows into Shared.IconRects, add the gated V6Only read by UIKit's failure test (R2-S10-V6FAIL), and fold the flat-card mountIcon block with the Lock step into Controllers.Wardrobe (R2-S10-FLATCARDHOOK). Prepared as multi_edit lists; not applied.
Scope: FOCUSED. 1 script read in full (new IconRects, 256 lines) plus the changed regions of 2 more with context (UIKit 360-560; Wardrobe 536-548, 595-760, 1838-1866). 15 integration points checked: UIKit keepLocked/watchIcon/usableIconId/showIcon/SetIcon; Icon3D release/showEntry/Release/Mount/onSetIcon/BindTree/BindGrid/ReleaseTree; Wardrobe flatCard/renderCards/showLock/Sync3D/selectedRow; MetaUI require gate, sync3D and probe loads; Theme switches and ICONS/ICON_FALLBACK/ICON_MARKS; CutsceneProbe runC52; MetaHarness C52; GearHarness C125; KitArtHarness c114Kit; the WardrobeCard template; the 11 saved atlas-v5 labels; make_atlas.py main_wear. Out of scope: every other script. They are unchanged: src-mirror has no diff from 8c1bcbd7 to HEAD 8f34bcab, and Studio equals it.
Completeness: GAP: UIKit lines 1-359 and 561-2991 and Wardrobe lines 1-535, 549-594, 761-1837 and 1867-2068 were not reread. They are unchanged. My independent Node replay (scratchpad rev-e3/replay.mjs) applies each old_string exactly once and reproduces new/ byte for byte:
- IconRects 9323 bytes, djb2 3977026944, 256 lines;
- UIKit 89433 / 1699255379 / 2991;
- Wardrobe 59533 / 2358489954 / 2068.
- Each file has `--!strict` on line 1, LF only, and `return <Module>` last.
- orig/ equals src-mirror and Studio. My read-only hash chunk at 02:53:11Z matched all 12 related scripts to the scripter's 02:45 table.
- orig/Wardrobe (58575 / 767242592) is the file the flat-cards review read in full.
Play session: none (get_studio_state: Edit only). I made Edit reads only: script_read, script_grep, and read-only execute_luau with no require and no writes.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- **The real mirror** (mirrored 2026-11-15T01:18:58Z, placeVersion 610): no findings, per the Game Master.
- **The scratch preview** `gate/gate-preview-new.txt` (read): totals clean, blocking 0, 146 scripts. gate/new/src-mirror holds exactly the three new/ files over the base copy (cmp; same file set).
- **The C3 control** `gate-control-c3.txt` (read): exactly one MED C3, at ReplicatedStorage\Shared\IconRects.luau:26, for 111383700155179. So the gate sees the id.
- **The preview's assets.json is older than the real one, and this does not matter.** gate/new/content/assets.json predates commit 8f34bcab, which added 35 sound ids. It is a strict subset of the working content/assets.json, and both hold "111383700155179" in `verified`. The real mirror-gate after apply is the gate of record.
- **My own runs** with the game's configs on the three new files:
  - StyLua 2.5.2 `--check`: clean.
  - Selene 0.29.0: 0 errors, 0 warnings, 0 parse errors. A planted control gave 1 warning, so the linter is live.
  - Every prefix of the IconRects (5) and Wardrobe (2) lists: Selene clean.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

## FOCUS ANSWERS

**1. IconRects: correct.**
- **The 34 rows.** I cross-checked them independently (scratchpad rev-e3/cells.mjs against art/icons/icons-v6.json, sha1 da3a09f3…):
  - Rects 123 + V4_ONLY 31 + KIT_CELLS 34 = 188 distinct keys, equal to icons-v6.json's 188;
  - 0 position mismatches, and every cell is 64 x 64;
  - 0 off the 64 px grid or out of the 1024 px bounds, and 0 overlaps;
  - none of the 34 sits on one of v5's 154 used cells;
  - they take atlas indices 154..187, contiguous after v5's last used index 153 (make_atlas's "free cells after v5's last used one");
  - the file order is the atlas reading order, one row per line as V4_ONLY is written.
- The 34 equal, as a set, B3b's C52 noCell list (luau-scripter-s10-b3b.md:87).
- Rects and V4_ONLY are byte-unchanged against orig.
- icons-v6.json keeps all 154 icons-v5.json places (0 differences).
- **The 12 live keys:**
  - 5 hats and 6 capes sit in Rects at their v5 places, and Cos_Cape_Starter sits in V4Only at {512, 512}. No KIT_CELLS row duplicates them (no key collision in the union).
  - icons-v3.json holds the 11 non-Starter keys at the same places, so the "live cell goes to v3's older art" failure path is real. Cos_Cape_Starter falls to its Theme.Icons row (Theme.luau:211).
- **The gate on live, proved:**
  - Theme.luau:24 `IS_STUDIO = RunService:IsStudio()`, then :25 `KIT_ART_ENABLED = IS_STUDIO`, then :710 `KitArt.Enabled = KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED`. That is false live.
  - So new IconRects:104 `KIT_ATLAS_ON = Theme.KitArt.Enabled and ATLAS_V6 ~= ""` is false.
  - :107-111: Atlas takes the `Theme.Polish.Enabled and ATLAS_V5 ~= ""` branch (Theme:704, with :17 and :20 both true), so it is ATLAS_V5.
  - :120 `V6Only = if KIT_ATLAS_ON then KIT_CELLS else {}` gives `{}`. :251-253 iterates `{}`, so Rects gains nothing.
  - The old :210-214 `if KIT_ATLAS_ON then for … KIT_CELLS` also added nothing. Live Rects is the same 154 keys before and after.
  - The only live-visible change is the AtlasV6 field, which now holds the id. Its readers (Studio script_grep "AtlasV6"):
    - Wardrobe.flatCard. MetaUI:67-69 requires the module only under Theme.Wardrobe.Enabled, which needs IS_STUDIO (Theme:28, :802).
    - CutsceneProbe:1842. It loads only `if Config.IsStudio` (MetaUI:2736).
    - GearHarness:670 and KitArtHarness:1462, the ServerStorage.VoxelTest harnesses. Even if one ran live, both compare `Atlas == AtlasV6`, which is false there.
  - No chunk, tool or check reads the IconRects source text (grep of world/, tools/, ui/).
- **In Studio,** KIT_ATLAS_ON is true on both the client and the server, so Atlas = v6, V6Only = KIT_CELLS, and the 34 are merged.
- **The merge loop** (:248-253): V4Only first, then V6Only. These are the same rows under the same condition as the old `if KIT_ATLAS_ON` loop.
  - The key sets are disjoint, so the order cannot matter.
  - V6Only aliases KIT_CELLS, and Rects shares the row tables, as V4Only already does. No code writes them.
- **Prefix safety:** after edit 2 alone, Studio draws v6 with no new cells (the old loop over an empty KIT_CELLS). Every prefix parses and lints clean (my run).

**2. UIKit showIcon's failure test: correct live and in Studio. Ordering hazard confirmed. The guard is not worth adding.**
- **New :489-492.** `atlasFailed and (V4Only[k] or V6Only[k])` short-circuits, so V6Only is indexed only after the atlas has failed.
- **Live:** V6Only is `{}`, so the expression equals today's `atlasFailed and V4Only[k]` exactly.
- **Studio, after an atlas-v6 failure:**
  - **The 34 keys:** none has a Theme.Icons row (ICONS :136-213 holds only Cos_Cape_Starter and Cos_Title_Starter among Cos_ keys), an ICON_FALLBACK row (:217-226; VIP → Cos_Head_Crown is a live key) or an ICON_MARKS row (:228-252).
    - So the label goes Image "" and hidden (:505-513), instead of AtlasV3 at an offset v3 never drew (v3 is empty from 704,448 on).
    - Then watchIcon's iconHook (:423-425), keepLocked (:426) and the caller's Swatch (:428-436) apply.
  - **The 11 live keys:** they keep v3 at their places.
  - **V4Only keys:** unchanged.
- **The hazard is real.** With the new UIKit and the old IconRects, `IconRects.V6Only` is nil. After any atlas failure on a key that is not V4Only, that index throws:
  - inside SetIcon, whose header promises "Never yields, never errors" (UIKit:516-519): the caller's render is cut short;
  - or inside watchIcon's spawned task: the repaint loop stops for the remaining labels.
- **Live,** that needs an atlas-v5 load failure, so it is rare but real.
- **Do not add the guard,** neither `(IconRects.V6Only or {})` nor `V6Only and V6Only[k]`:
  1. When IconRects is right, the guard is dead code: V6Only is never nil.
  2. The apply order closes the window:
     - IconRects goes first, in its own multi_edit, and must read back 9323 / 3977026944 before UIKit is touched;
     - every IconRects prefix is live-safe;
     - a Team Create drop loses the last edits (UIKit and Wardrobe), never only the first.
  3. The only other way into the bad state is a rollback that restores orig/IconRects.luau while the new UIKit stands. The procedure rule below closes it, without a code change to the reviewed expression and without re-hashing UIKit.
- **Rollback rule** (Game Master and luau-scripter):
  - The IconRects rollback is `ATLAS_V6 = ""`. That keeps `V6Only = {}`, and it is safe with the new UIKit.
  - If whole Sources are ever restored from orig/, restore in reverse order: Wardrobe, then UIKit, then IconRects.

**3. Wardrobe mountIcon: the block is right, and so is the scripter's Lock step, in both signal orders.**
- **What I checked against the flat-cards review's #2 block** (new :615-646): the text is the reviewer's, except the Lock step (:637-638, :641-643) and the comment (:631-634).
- **Upvalues:** all are declared before :615: IconRects :42, roomState :103, flatOverride :137, selectedRow :540. The recursion uses `local function` scope.
- **The two halves of a card:**
  - renderCards calls mountIcon at :699 on an unparented clone. So onSetIcon's isBound is false there, and the card is parented at :739.
  - showLock runs at :700 with no yield in between, so the handler always reads a Lock that renderCards has already set.
- **The Studio facts:**
  - WardrobeCard.Icon is an ImageLabel;
  - Icon.Lock is an ImageLabel direct child (Visible false in the template);
  - the card has no Swatch.
- **Icon3D never writes Image.**
  - Release restores ImageTransparency only (:396);
  - showEntry sets ImageTransparency 1 (:405);
  - Mount sets Visible true (:565, :581).
  - So the `Once` fires only on UIKit moving the label: the watcher's repaint, or a re-render, which destroys the card first.
- **Trace, atlas-v6 pending at render, then failed. Deferred order:**
  - The watcher's showIcon hides a v6-only label. Its iconHook does nothing (no entry, not bound), and keepLocked raises it if the card is locked.
  - Then the handler runs:
    - it reads `locked`, then mountIcon's SetIcon hides the label again;
    - flatCard is false (Image ""), so Mount runs: Visible true if it mounts, unchanged if it returns false;
    - then `if locked then label.Visible = true`.
  - Without the scripter's step, a locked card on a client where Mount returns false (atlasOnly low-end, or no model) would lose its Lock. The step is needed in this order.
- **Trace, Immediate order:**
  - The handler runs inside showIcon at `target.Image = ""` (:505) and re-mounts.
  - showIcon then sets Visible false (:512). The watcher's iconHook → onSetIcon sees the fresh same-key entry and sets Visible true (Icon3D:667-669), and keepLocked raises a locked card.
  - In this order the step is redundant and harmless.
- **The end state is the same in both orders:**
  - mounted: visible;
  - locked: visible with its Lock;
  - owned with no mount: hidden.
- **The 11 live keys** go to AtlasV3, not flat, and Mount. In Immediate order the outer showIcon then finishes its rect writes with the same values.
- **The nested showIcon** (Immediate order) never touches iconWaiting: the v6-only path and the AtlasV3 path skip watchIcon. A kit key has no IconMark, so the duplicate-mark path is unreachable.
- **No re-arm:** after failure the label is never back on the Atlas, so flatCard is false and no new `Once` is connected.
- **Blank cards:** one unavoidable residual.
  - An owned v6-only card, after atlas-v6 fails, on a client where Mount returns false, shows its name and rarity with no picture.
  - That is Studio only, needs a low-end client and an atlas failure, and no art for it exists on v3.
  - Before this set the same card showed an empty v3 cell. So it is no worse, and it is not an issue.
  - The pending-atlas empty card is the same as every atlas icon (flat-cards review, Q1).
- **Double mounts:** none. Icon3D keeps one entry per host (`live[host]`), and Mount releases a different-key entry or returns early on the same key (:558-570).
- **Several pending `Once`s on one card** (one per Sync3D on a flat card, MetaUI:442-444) each re-mount in turn. The cost is k-1 redundant model builds, once, and the end state is the same.
- **Connections:**
  - Each `Once` disconnects when it fires, or when its card is destroyed. renderCards destroys every card at each render (:680-684), and close runs clearRoomGui.
  - Accumulation between renders is bounded by human-speed panel moves.
  - No connection leak.

**4. Checks: agreed. No check needs an edit, and the expected readings are right.**
- **C52** (CutsceneProbe runC52 :651-752 → MetaHarness CHECKS.C52 :3185-3217):
  - noCell 0 (:724-729, all 34 now in Rects).
  - missing 0: the 8 Kit titles have no Icon3D kind (B3b's missing list) and now take kind "atlas" (:690-692), so atlas goes 7 → 15.
  - mesh 106, cube 16, head 20 and rig 8 are unchanged if the census is still 165.
  - v4Cells 31 and onAtlas 31; `atlas` = rbxassetid://111383700155179, which equals the server's IconRects.Atlas (KitArt is on server-side in Studio too).
  - The pass rule demands exactly this.
- **C125** (GearHarness :669-690): wantAtlas = AtlasV6 on the server, and the client evidence follows the client's Atlas. The 8 Class_ cells are byte-identical in v5 and v6 (my byte proof), so 9/9 is expected.
- **c114Kit** (KitArtHarness :1462-1468):
  - It is a Polish-off boot, so KitArt is off: Atlas is v4, AtlasV6 is not "", and it reads "not v6": a pass.
  - The switch-on control gains "atlas v6 in use", which its doc comment (:1404-1408, "when set") already foresees.
- **c114Gear and V4_ONLY_CELLS 31:** unchanged.
- **C152 Cards:** it never goes through SetIcon.
- **C150 and C151:** the Lock is still set by showLock after every mountIcon, and by the handler on failure.
- **No check asserts `AtlasV6 == ""`.**
- **The play-check order is right**, as proposed (0 Edit; 1 session gate; 2 C52 first; 3 Test 7 scene 1 inside t152Begin … t152End; 4 C125; 5 C133 with Beanie and Cape worn; 6 C150, then C151; 7 the optional flat reading; 8 the optional RoomOff regression; 9 stop, then the save ask).
  - Decision 22 (arch :210) puts C125, C133 and C130 after t152End, and the order respects it.
  - C52 changes no profile and loads nothing new, so running it first is fine. The "v3Live > 0 or onAtlas < 31 after a few seconds" stop is the right sign of a failed atlas-v6.
- **Two refinements:**
  - (a) Take the flat reading 1-2 s after the room settles. A selected card whose model is still loading has no visible viewport and ImageTransparency 0, so `flat-reading.client.luau` would count it as flat, not as the one viewport. The chunk is otherwise read-only, with no require.
  - (b) Script Analysis has no MCP tool. It stays on the Not confirmed list until someone reads it.

**5. The art tool change (b6e6c76b, make_atlas.py +10/−4): outfit framing only.**
- **What the diff touches:**
  - the docstring (:46-49);
  - `OUTFIT_BUST` (:688);
  - main_wear's outfit branch (:961-969): `shown = OUTFIT_BUST`, the leg pieces dropped, and the source text "bust".
- **What it does not touch:**
  - cell placement (:866-888, from icons-v5 and `new_wear + titles`, with its empty-cell and overlap stops);
  - mask46 (:891-893);
  - the byte proof (:1019-1024);
  - the changed-cell check (:1036-1038);
  - the title path (:981-1017);
  - the freeze and the staging.
- **The leg pieces** are removed from bpy.data before the render (`drop(legs)`, :964), so they cannot leak into a later cell.
- **The new filter's** `OUTFIT_PARTS[...]` lookup is the one the unchanged loop at :966-968 already made for every piece. So it adds no failure mode.
- **My independent byte proof** (Pillow, scratchpad rev-e3/bytes.py, not the tool's check):
  - 0 of 860,160 pixels outside the 46 cells differ;
  - 74,966 of 188,416 differ inside, and all 46 cells changed;
  - the v6 pixel sha1 is da589aa28648f8294cb7ea7a4b6b610d5b19963d, equal to uploaded-wear.json IconAtlasV6.sha1;
  - the v5 pixel sha1 is 78eaefce…, equal to IconAtlasV5;
  - the file sha1 9d4b208b… equals IconAtlasV6.fileSha1.
- This closes art-session-s10-e3.md ISSUES #1.

**6. Style: clean.**
- `--!strict` on line 1, LF, and `return <Module>` last, in all three files.
- StyLua and Selene are clean (above).
- The widest added lines are 97 (IconRects), 100 (UIKit) and 100 (Wardrobe) columns at tab width 4, against column_width 100. The longer lines in these files are pre-existing comments.
- No magic numbers:
  - the id is a constant beside ATLAS_V3-V5;
  - the 34 places are data rows, as V4_ONLY's are;
  - UIKit and Wardrobe add no literals.
- Types, by reading:
  - V6Only infers `{ [string]: { number } }`, as V4Only does;
  - `local label: ImageLabel = icon` rests on the same IsA refinement the old `flatCard(icon, key)` call already needed.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82. script_grep "PurchaseFinished" finds only ReceiptService's comment and PassService's server-side `PromptGamePassPurchaseFinished`, which re-checks ownership. No client handler. This change touches no purchase code.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82 (script_grep).
- PolicyService: not applicable. This change adds no paid random item and no trading.
- Free text between players: no TextBox in the place (Studio census: 0).
- Client-supplied amount/reward/position/outcome: none. No remote, handler or fire is added or changed.

VERIFIED CORRECT:
- **Security:**
  - Display-only client and shared-config change, with no remote.
  - Every new path is Studio-gated: IconRects's cells and V6Only by KIT_ATLAS_ON (IS_STUDIO); Wardrobe by Theme.Wardrobe.Enabled (MetaUI:67-69).
  - UIKit's live behaviour is unchanged (V6Only `{}`).
- **Data:** no DataStore, profile or schema change. The schema-guard preview reads version 3, hash ac396a5502ad4479, the same as the baseline.
- **Memory and lifecycle:**
  - No new table.
  - One `Once` per flat card per mountIcon, released by firing or by card Destroy at each render or close.
  - Icon3D entries are unique per host, and release returns slots.
- **Cross-system:**
  - The 34 rows equal icons-v6.json and B3b's noCell set.
  - AtlasV6 and V6Only readers are enumerated by Studio script_grep: V6Only has no reader today, so UIKit is its first.
  - Lock and Icon are confirmed on the Studio template.
  - Theme rows for the 34 are absent.
  - atlas-v6 is recorded in uploaded-wear.json (497cc34a) and in content/assets.json `verified` (a string).
  - The 11 Studio labels that hold atlas-v5 directly are Slot_ and Class_ cells, which are byte-equal in v6.
- **Conventions:** strict headers, data-row form, names, comments that name the decisions, StyLua, Selene and column width.
- **Not confirmed** (needs the apply and Studio play: roblox-playtester or computer-player):
  - C52 PASS with noCell 0, missing 0 and atlas 15;
  - C125 9/9 on v6;
  - the flat reading (one viewport follows the selection);
  - the Test 7 scene 1 re-measure, with `_SetFlatCards(nil)` and with `_SetFlatCards(false)`;
  - C133 13/13 and C150 8/8 as regressions;
  - Script Analysis on the three applied files;
  - the place's signal order (Workspace.SignalBehavior is not readable from the plugin context; both orders are proved by reading).
  - The V6Only failure branch and the `Once` re-mount cannot be forced in play without new scope (the scripter's LOW #1, which I agree to leave). The scripter's LOW #2 (usableIconId reads V4Only only) also needs no fix now: none of the 34 has a Theme.Icons row.

WAITING ON AIDEN:
- None

FIX ORDER: Apply the prepared lists as they are: IconRects (edits/IconRects.json), then UIKit (edits/UIKit.json), then Wardrobe (edits/Wardrobe.json). Each takes its own multi_edit, and each must read back at the summary.json hashes (9323/3977026944, 89433/1699255379, 59533/2358489954) before the next one starts. Then re-mirror and run mirror-gate. The IconRects rollback is `ATLAS_V6 = ""`. Any whole-Source restore from orig/ goes in reverse order (Wardrobe, UIKit, IconRects).

VERDICT: PASS
