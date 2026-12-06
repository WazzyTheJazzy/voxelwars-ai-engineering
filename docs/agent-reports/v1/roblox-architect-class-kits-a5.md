# VOXELWARS CLASS KITS — Amendment A5
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits pre-K3 amendment, 2026-11-12 | Studio: not provided (no Studio calls; code truth is T-Interactive/games/voxelwars/src-mirror, which the K2 reports show equal to Studio) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits-a5.md
Architecture: reports/v1/roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A1-A4, not changed here) + architecture-wardrobe.md | Task: TYPE C amendment to the Class Kits spec, two items before K3 puts any Kit on sale (buglist R2-K2-HONEST, R2-K2-STEP9)
Task type: C-SYSTEMIC | Genre: VoxelWars (the existing six-minigame voxel hub; not a new game)
Feature: Class Kits amendment A5 (the honest-unlock line; the C150 walkthrough rewrite)
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06) through the Class Kits spec. A5 changes no loop, no store metadata and no place structure. The game-level RISK against Easy.gg BedWars is still Aiden's call.
CONTENT LABEL TARGET: 16+ declared (the live label is Mild; the prompt asked for Minimal, but the game is declared 16+, and A5 adds no content and no descriptor)
KITS USED: none (carried from the Class Kits spec: petsim does not fit; "Class Kits" is a product name in this game)
PART BUDGET: 0 new parts (hard limit 5000; actual before this cycle: 2012 Workspace parts, roblox-playtester-k2.md)

What was read:
- luau-notes.
- The Class Kits spec, in full.
- A1-A4.
- These K2 reports: luau-scripter-k2, -fix2, -play, -probeid, -promptinput and -toast (the ToastWatch finding is folded into step 9); computer-player-k2 runs 2 and 3; roblox-playtester-k2.
- In the mirror: MetaUI :1068-1620; MetaConfig Packs and ClassKits.Copy (:860-1082) and Classes.Rows Unlock; Rewards :912-1442; KitProbe and KitHarness in full where C150 touches them; the Theme Text, Wardrobe and Phone rows.
- ui/32-class-kits.luau, ui/33-wardrobe.luau and tools/checks/k2-toastwatch-arm.luau.

## ITEM A (R2-K2-HONEST): DECISION (1), show it, on one surface: the Kit offer sheet's OfferLine

**Is the Kit Desc shown anywhere? No.** No player sees any of the eight Kit Desc strings.
- MetaUI reads `pack.Desc` in only two places:
  - `renderOffer` (:1086), called for the Starter Pack, the passes and ChampionBundleRow;
  - the bundle's sheet (:1475, `if isKit then kv.ClassLine else pack.Desc`).
- `renderClassKits` (:1257-1283) sets only Title, Contents and ClassLine.
- The Rewards Kit toast (:1371-1380) builds its Subtitle from `owns` and `classes`.
- luau-scripter-k2.md item (h) says the same. Kits have no developer product (A4), so no Creator Hub description carries the Desc either.

**What the player sees today.** For the six Kits that add a class (Builder, Miner, Scout, Knight, Forager, Medic), the card's ClassLine, the sheet's OfferLine and the sheet's Chip3 Label all read the same "Includes the Knight class". Nothing says this is the same class the player can earn with Gold or Level.

**Why show it:**
- The spec's Risk Areas say "it is stated on every card", but today nothing says it at all.
- At the moment of choice, the fact a buyer needs is "this class is the one you can earn, with the same stats". Without it, "Includes the Knight class" next to a 220 Gems price can read as the only way to get the Knight. That is pressure by leaving a fact out.
- The line is pure information: no urgency, value, scarcity or "% off". It shows only inside a sheet the player opened, and only while it is true for that player (the class is not owned). So it fits section 6's honest labels and Aiden's progress-only rule.
- The old sentence's "if you don't have it" is no longer needed: the code decides when the line shows, so the copy can say it plainly.

**The surface, the rule and the copy:**
- **Surface:** `StarterGui.HubPanels.LockerPanel.WardrobeOffer.OfferLine`. It is the only text on the sheet that just repeats another line (Chip3), and the widest line on the sheet.
- **When it shows:** while the Kit's `OwnsClasses[1]` is not in `Owned.Classes`. Otherwise the OfferLine keeps today's ClassLine:
  - "You own the Knight";
  - "Needs the Tank class first" / "You own the Tank" for the Tank Kit;
  - empty for the Brawler Kit (Brawler is a free class).
- **Copy:** `Meta.ClassKits.Copy.HonestUnlock = "Same stats as earning the %s"`, filled with the class Name ("Same stats as earning the Knight").
- **Unchanged:** the KitCard's ClassLine, Contents and Title; Chip3's Label ("Includes the Knight class"); the Blocked notice; the Rewards toast; the bundle sheet.

**Fit.** No wrap. OfferLine is TextSize 14 (the floor), TextWrapped false, TextTruncate AtEnd (ui/33-wardrobe.luau:143, :351), Size (1,-124,0,20).

| Layout | Sheet width | OfferLine width | Source |
|---|---|---|---|
| Phone 772 (Collapsed, full width) | 772 | 648 px | Theme.luau:1245; chips 8-764, fix2 |
| Phone 844 | 844 | 720 px | same |
| Desk at 1651 | 512 | 388 px | k2-play run 3b |
| Desk at the Side minimum | 380 | 256 px | Theme.luau:1240, :1250 |

- The longest line, "Same stats as earning the Forager", is about 212 px at 14 px FredokaOne (an estimate from glyph widths; ui/99 measures it, below).
- The margin is at least 44 px at the narrowest desk sheet, and about 3x on phones.

**Surfaces rejected:**
- **Chip3 Label** (15 px, ui/33:359; measured 239 px at 772 and 277 at 844): the same line is about 228 px, an 11 px margin inside the estimate's error. A phone chip is 36 px tall (Theme.luau:1299) and does not wrap, so it would truncate. The chip's job is the per-player state anyway.
- **KitCard ClassLine** (one line; 273 px on desk, 294/323 on phones; Small tier 14-18 px in a 19 px box on desk): adding the fact to the existing text gives about 300 px. Too long.
- **The Rewards toast:** it shows after the buy (2.2 s), so it informs no choice.

**Change list (luau-scripter).** No new remote, attribute, data or schema change; StatsService is byte-identical. Locate by string; the line numbers are mirror Source lines.
1. **ReplicatedStorage.Shared.MetaConfig, `Meta.ClassKits.Copy.HonestUnlock` (:1061).** The value becomes `"Same stats as earning the %s"`; the key name stays.
2. **MetaConfig, the Desc of the six Kit rows that add a class** (Builder :874, Miner :890, Scout :906, Knight :922, Forager :939, Medic :955): remove the second sentence. Knight becomes `"Squire's Gambeson and the Squire title."`, and the others follow the same form. The Brawler and Tank Desc stay as they are. Why: Desc reaches no Kit surface, and Copy.HonestUnlock becomes the one source of the line; a later reader of Desc would otherwise show the retired "if you don't have it" wording.
3. **StarterPlayer.StarterPlayerScripts.Controllers.MetaUI**, the only reader:
   - Add a local `kitOfferLine(pack: any, v: { [string]: any }): string` after `kitClassLine` (:1158-1174). It returns `string.format(KIT_COPY.HonestUnlock, className(classId))` when `pack.Kind == KITS.Kind`, `classId = if type(pack.OwnsClasses) == "table" then pack.OwnsClasses[1] else nil` is a string, and `v.Owned.Classes[classId] ~= true`. Otherwise it returns `kitClassLine(pack, v)`.
   - In `refreshOffer` (:1475): `setText(sheet:FindFirstChild("OfferLine"), if isKit then kitOfferLine(pack, v) else pack.Desc or "")`.
   - Nothing else changes: `kv.ClassLine` still feeds the KitCard ClassLine (:1273), Chip3 (:1434) and the Blocked notice (:1379).
   - Edge cases: the grant landing re-runs refreshOffer, so after a buy the line turns into "You own the Knight" during the 1 s landing, which is correct. The Studio ShopPreview follows `v.Owned.Classes`, like ClassLine.
4. **ui/99-mobile-check.luau, room() block:** a judged OfferLine fit check.
   - Fill WardrobeOffer.OfferLine with the widest `string.format(Copy.HonestUnlock, <class Name>)` over the Kits with `OwnsClasses`, computed from MetaConfig (not hard-coded).
   - Run it at Phone772, Phone844, Desk, and with the sheet forced to the Side minimum (380 px wide, OfferLine 256 px).
   - It passes when TextFits is true, TextBounds.X ≤ AbsoluteSize.X and the text is at least 14 px.
   - Control: the retired sentence ("Unlocks the Forager if you don't have it, same stats as earning it.", about 425 px) in the same box must not fit at the Side minimum. Room `controlFailed` also requires this control to be flagged.
   - Measure only through the label: TextService with a Font struct throws in the Edit sandbox, so pass `Enum.Font.FredokaOne` if measuring directly.
5. **Not changed:** KitProbe, KitHarness (C150 stays at 8 marks), Rewards, Theme, ui/32, ui/33, every server script.
6. **Verify:** `script_grep "HonestUnlock"` finds the definition and exactly one reader in MetaUI; `script_grep "have it"` finds 0; read back (`--!strict` first, `return …` last); Selene and StyLua clean; ui/99 PASS with the control flagged; mirror-gate PASS.

**Spec text this amends:**
- Section 6, Honest labels: + "A Kit sheet's OfferLine reads 'Same stats as earning the <Class>' while the Kit would add a class the player lacks."
- Section 7: the Desc rule becomes "<Outfit> and the <Title> title."; Desc is read by no Kit surface.
- Section 8: the OfferLine copy follows the rule above.
- The Config row for `Meta.ClassKits.Copy`: the HonestUnlock value is replaced.
- Risk Areas: "it is stated on every card" becomes "the class is stated on every card and the same-stats line on the Kit's sheet".

## ITEM B (R2-K2-STEP9): replacement PLAY-TEST WALKTHROUGH (replaces the spec's section at :605-636)

What changed from the spec's walkthrough, and why:
- **The real buy is the Builder Kit:** kitGemPath makes the one real Knight buy (KitHarness `BUY_KIT`).
- **The room comes before any buy:** RoomOutfit proves all 8 Kit room paths only while none is owned. Run 2 failed on the owned Builder row.
- **The Room probes run after the real room close:**
  - Each Room reading opens the room itself and ends by closing everything (KitProbe.luau `openRoom` :238, `closeAll` at :573 and :644).
  - A chunk started while the room is open (camera Scriptable) spans a close, and execute_luau then restores Scriptable on a closed room. That is run 3 step 8 and its issue #2.
- **kitGemPath runs late,** just before kitReceipts. kitReceipts expects 1/1/0 with 0 prompts (A4).
- **The Tank step follows A4:** a disabled button that fires nothing.
- **Probe answers carry their evidence ids;** Unprompted is read near the end.
- **The toast is caught by the ToastWatch** ("BUILDER KIT").
- **The real-input sheet is the Knight's:** kitBegin always takes the Knight, which makes the A5 line testable.
- **Click paths use the "LocalPlayer.PlayerGui…" form.**
- **kitBegin runs with every panel closed.**

## PLAY-TEST WALKTHROUGH
Goal:
1. With the rows as shipped, prove that no Kit surface shows.
2. Then, with the Studio-only Gem sale on and before any purchase: open a Kit sheet from the Classes hall and close the dressing room by real input, and prove all 8 Kit room paths by probe.
3. Then:
   - buy the Builder Kit with Gems by a real click and catch its toast;
   - see the Tank Kit disabled and the Medic Kit short of Gems;
   - let the harness prove the server's refusals, the Knight Kit Gem buy and the Champion Bundle's single receipt.

Proof:
- The `ServerStorage.VoxelTest` attributes `KitMarks` 8 and `Check_C150` true within 10 seconds of step 16 (KitHarness's tally and BotHarness's check write them).
- Read with execute_luau, datamodel "Server": `local t = game:GetService("ServerStorage").VoxelTest; return tostring(t:GetAttribute("KitMarks")) .. " " .. tostring(t:GetAttribute("Check_C150"))`. Expected: "8 true".

Controls:
- E on a station's StationPrompt (the HubStation-tagged part whose attribute Station is "Shop" or "Classes"), sent by user_keyboard_input.
- Q or Backspace closes the open panel.
- Left click by user_mouse_input, `instance_path` in the form "LocalPlayer.PlayerGui.HubPanels…" (the "game.Players.LocalPlayer…" form answers "Instance not found").
- Mouse wheel over `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Body.Scroll` to bring a Kit card into view. The fallback, setting that Scroll's CanvasPosition in a Client chunk, is a transport: report it as one.
- No Studio shortcuts through user_keyboard_input.

Hazards per zone:
- **Workspace.Map (the hub town):** none. There is no combat; falling off the island respawns you at the terrace. Dying here is not expected.
- **The dressing room** (a client-only stage, opened through LockerPanel):
  - CameraType Scriptable while it is open is expected.
  - A chunk in flight across a room open or close leaves the camera stuck on the stage, with no station prompt reachable. That is a harness artifact, prevented by the rules below.
- **Step 14 (kitGemPath)** starts a harness Duels match with one idle bot, stops it, and waits up to 15 s for the hub.
  - The character leaving for an arena and coming back is expected. Dying there is not expected but harmless.
  - Send no input during that call.

Preconditions:
- **No game in front:** no game running in front on Aiden's PC (foreground window check). A game in front stops the run before play, unless Aiden says "Run it anyway" for this run.
- **Studio drawing:** after play starts, Client RenderStepped > 0 over 1 s. 0 frames (viewport 1x1) means the display slept: stop play, report it and ask for the display to be woken; never ask for a restart.
- **DevPlayLock:** in Edit, the `ServerStorage` attribute `DevPlayLock` is nil. Claim it as "c150-player <os.time()>" before play and clear it in Edit after stop; never save the place with it set. A foreign value means another session: stop and report it to the Game Master.
- **Build state:** K1, K2 and A5 item A are built. Rows as shipped: no Kit row has GemEnabled or Enabled true, and Bundle_Champion is Enabled false (its ProductId 3730470072 stays).
- **Test profile:** it owns the Builder class (baseline EquippedClass Builder). If it does not, step 8 gives the other expected line and nothing else changes.
- **Clean start:** Studio in Edit, with no TestCall, AgentHelpers or WardrobeClone left from an earlier run.

Rules for every step:
- **Harness call** (Server chunk): `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<command>", <args or {}>))`.
- **Probe reading** (Client chunk): `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.KitProbe.Run:Invoke("<reading>")`.
  - Each answer carries its evidence id: Hidden answers as C150Hidden; `Run:Invoke("Hidden", "C150HiddenClasses")` as C150HiddenClasses.
  - RoomOutfit, RoomHead, RoomCape and Unprompted answer as C150RoomOutfit, C150RoomHead, C150RoomCape and C150Unprompted.
- **Evidence** (Server chunk): `call:Invoke("clientEvidence", { id = "<the answer's id>", json = [==[<the answer>]==] })`. Expect `{"ok":true,"id":"<id>"}`. Paste the returned string whole; never retype, reorder or trim it.
- **Probes drive the UI:** every probe reading drives the Shop, the Classes hall and the room by itself, and returns with every panel and the room closed. Start a Room reading only while the room is closed.
- **No overlapping chunks:** wait for every chunk to return before the next real click or key. No chunk may span a real room open or close; read the camera only in a chunk started after the change.
- **Lag:** reads after a click or E lag; re-read for up to 5 s before calling a value wrong.
- **Button text:** a button's visible text is in its child Label (GemButton, ClassKitButton, BuyButton). Compare case-insensitively: Title-font labels are upper-cased.
- **kitBegin once:** never re-run kitBegin after step 5 (it clears the marks). To repeat anything after step 5, run kitEnd, stop play and start again at step 1.

Steps:
1. **Start play** (`start_stop_play`, is_start true).
   - `get_studio_state` lists Server and Client.
   - Client: RenderStepped > 0 over 1 s.
   - Server: the player attribute `ProfileLoaded` true within 30 s, and `ReplicatedStorage.Remotes.ClassKit_Buy` a RemoteEvent. The console shows no error.
2. **metaPing.** Server: `metaPing`. Expect ok true, profileLoaded true, schema 3.
3. **The Shop with the rows as shipped.**
   - character_navigation to the Station "Shop" part (Workspace.Map.ShopStall). Station positions move at run time, so read it on the Client first (run 3 stood at (72, 203, -52)). Press E.
   - Expect `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Visible` true, and `ShopPanel.Body.Scroll.KitsTitle`, `.KitGrid` and `.ChampionBundleRow` Visible false.
   - Client: `Run:Invoke("Hidden")`. Expect id C150Hidden, ok true, controlFailed true, devSale false, rowsAsShipped true, real.cards 0, real.classButtons 0, real.unprompted 0. Send it as C150Hidden.
4. **Classes with the rows as shipped.**
   - Navigate to the Station "Classes" part (Workspace.Map.ClassesHall; run 3 stood at (-72, 203, 16)). Press E.
   - Expect `HubPanels.ClassesPanel.Visible` true and all 8 `ClassesPanel.Body.ClassCard_<Id>.ClassKitButton` Visible false.
   - Client: `Run:Invoke("Hidden", "C150HiddenClasses")`. Expect id C150HiddenClasses, ok true. Send it as C150HiddenClasses.
5. **kitBegin, with every panel closed.**
   - Client check first: no HubPanels child is Visible (the reading closed them; if one is open, press Q).
   - Server: `kitBegin`. Expect `{ ok = true, gems = 1000 }`.
   - Player attributes: `DevKitSale` true, `Gems` 1000; `Pass_ClassKit_Knight`, `Pass_ClassKit_Builder` and `Pass_ClassKit_Scout` not true.
   - Why panels must be closed: a panel open while DevKitSale turns on re-renders its Kit surfaces with no input, and Unprompted would count them.
6. **The room by real input, before any purchase:**
   a. At the Classes station, press E. Expect all 8 ClassKitButtons Visible; `ClassCard_Knight.ClassKitButton` Label "Kit"; `ClassCard_Knight.BuyButton` Label "4,500g" (kitBegin took the Knight, so the earn path sits beside the Kit button).
   b. Click `LocalPlayer.PlayerGui.HubPanels.ClassesPanel.Body.ClassCard_Knight.ClassKitButton`. Within 3 s: `HubPanels.LockerPanel.Visible` true, and `LockerPanel.WardrobeOffer.Visible` true with attributes OfferSource "Kit", OfferId "ClassKit_Knight", OpenedFrom "Classes". Then, in a fresh Client chunk, `workspace.CurrentCamera.CameraType` reads Scriptable.
   c. Read the sheet (Client):
      - `WardrobeOffer.OfferName` "Knight Kit";
      - `WardrobeOffer.OfferLine` "Same stats as earning the Knight" (A5 item A). If it reads "Includes the Knight class", A5 is not built: report it as an issue and continue;
      - `Chips.Chip1.Label` "Squire's Gambeson", `Chip2.Label` "Title: Squire", `Chip3.Label` "Includes the Knight class";
      - `PriceRow.GemButton` Label "220 Gems".
      Do not click that GemButton: kitGemPath makes the only Knight buy.
   d. Click `LocalPlayer.PlayerGui.HubPanels.LockerPanel.WardrobeOffer.BackButton`. Expect `WardrobeOffer.Visible` false and `LockerPanel.WardrobeList.Visible` true; the room stays open.
   e. Click `LocalPlayer.PlayerGui.HubPanels.LockerPanel.WardrobeList.Sections.OutfitChip`. Expect `WardrobeList.CardGrid` to hold `ItemCard_Outfit_<Class>_<Skin>` for all 8 class outfits, each with `Icon.Lock` visible. Click `…WardrobeList.Sections.HeadChip`: expect no `ItemCard_Head_ChampionHat` (the bundle is off, A1/A2). Click `…WardrobeList.Sections.CapeChip`: expect no `ItemCard_Cape_Champion`.
   f. Click `LocalPlayer.PlayerGui.HubPanels.LockerPanel.StageControls.CloseButton`. Within 2 s: `LockerPanel.Visible` false, `ClassesPanel.Visible` true (Close goes back to where the sheet opened), and no `WardrobeClone` under Workspace.
   g. In a fresh Client chunk started after the close: `CurrentCamera.CameraType` Custom, and CameraSubject is the character's Humanoid.
7. **The room probes.** Press Q (Classes closes). Run one Client chunk per reading, each started with the room closed:
   - `Run:Invoke("RoomOutfit")`. Expect C150RoomOutfit: ok true, controlFailed true, devSale true; 8 outfit entries, each with card, lineOk, main, mainOk and offerOk true; fromClasses landed true, offerId "ClassKit_Scout", openedFrom "Classes", returnedTo "ClassesPanel". Send it.
   - `Run:Invoke("RoomHead")`. Expect C150RoomHead ok true. Send it.
   - `Run:Invoke("RoomCape")`. Expect C150RoomCape ok true. Send it.
   - Then, in a fresh Client chunk: CameraType Custom and no HubPanels child Visible.
8. **The Shop with the sale on.**
   - Press E at the Station "Shop" part. Expect KitsTitle and KitGrid Visible, with 8 KitCards.
   - Bring `KitCard_Builder` into view; a Client check confirms its GemButton lies inside the Scroll's visible rect.
   - Expect `KitCard_Builder.GemButton` Label "220 Gems"; `KitCard_Builder.ClassLine` "You own the Builder" (or "Includes the Builder class" if the profile lacks the Builder; the buy then adds it); `KitCard_Knight.ClassLine` "Includes the Knight class".
9. **The real buy, with the ToastWatch:**
   a. With the Shop open and KitCard_Builder in view, run `T-Interactive/games/voxelwars/tools/checks/k2-toastwatch-arm.luau` in a Client chunk with its line `local KIT = "Builder"`. It returns at once: armed true, button true, shopOpen true, passBefore false.
   b. Click `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Body.Scroll.KitGrid.KitCard_Builder.GemButton`.
   c. Wait 1.1 s (`Remote.Gaps.ClassKit_Buy` is 1 s), then click the same GemButton again. It reads OWNED and fires nothing.
   d. 5 s or more after the first click, Client: `return game:GetService("Players").LocalPlayer:GetAttribute("ToastWatch")`. Expect:
      - clickAt ≥ 0 and passAt ≥ 0;
      - exactly one entry in `shows`: matches true, title "BUILDER KIT", subtitle "Site Overalls, Site Boss" (plus ", the Builder class" when the class was added), shopOpen true, shownAt within about 0.3 s of passAt, lifetime 2.1-2.4.
      A single entry also proves the second click showed nothing; the 5 s covers the 0.2 s queue gap before any second banner could show.
   e. Server: `Pass_ClassKit_Builder` true, `Gems` 780. Client: `KitCard_Builder.GemButton` Label "OWNED".
   A failed watcher reading is an issue under R2-K2-TOAST, not an abort: the Proof does not read the toast. Never arm the watcher across a real room close.
10. **The Tank.** Bring `KitCard_Tank` into view.
    - Expect `KitCard_Tank.GemButton.Active` false, its Label "220 Gems", and `KitCard_Tank.ClassLine` "Needs the Tank class first".
    - Click it once. 3 s later: Gems 780, `Pass_ClassKit_Tank` not true.
    - A local "Needs the Tank class first" notice may or may not show; neither is a failure. Step 14 proves the server's classfirst refusal.
11. **The Medic, short of Gems.**
    - Server: `kitGems { gems = 100 }`. Expect `{ ok = true, gems = 100 }`.
    - Bring `KitCard_Medic` into view. Re-arm the ToastWatch with `local KIT = "Medic"` (armed true, button true, shopOpen true, passBefore false).
    - Click `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Body.Scroll.KitGrid.KitCard_Medic.GemButton`. It is in the Short state and still fires.
    - 3 s or more later, read ToastWatch: clickAt ≥ 0, passAt -1, `shows` empty, and `notices` holding "120 more Gems needed".
    - Server: Gems 100, `Pass_ClassKit_Medic` not true.
12. **The Classes hall after the buy.** Press Q, go to the Classes station and press E. Expect `ClassCard_Builder.ClassKitButton` Label "KIT OWNED", `ClassCard_Builder.BuyButton` Label "EQUIP" or "EQUIPPED", and `ClassCard_Knight.ClassKitButton` Label "Kit". Press Q.
13. **Unprompted.** Client: `Run:Invoke("Unprompted")`. Expect id C150Unprompted, ok true, real.count 0, controlFailed true, control.counted 1. Send it as C150Unprompted.
14. **kitGemPath.** Server: `kitGemPath`, in the hub with every panel closed. Expect ok true, pass true, and evidence "records: 5 refusals read; control failed as expected | live: junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected". The call returns after its Duels match ends; then the player attribute `Mode` is nil.
15. **kitReceipts.** Server: `kitReceipts`. Expect ok true, granted 1, replayed 1, changedOnReplay 0, pass true, and evidence "granted=1 replayed=1 changedOnReplay=0 prompts=0; control failed as expected". No Roblox purchase prompt appears: only the Champion Bundle has a receipt (A4), its row is off, and the receipt goes straight through ReceiptService.Process.
16. **The check.** Server: `check { id = "C150" }`. Expect pass true and the evidence "KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Hidden=pass | RoomSource=pass". Read the Proof.
17. **kitEnd and stop.**
    - Server: `kitEnd`. Expect ok true, restore.ok true, marks 8. DevKitSale nil; `Pass_ClassKit_Builder`, `Pass_ClassKit_Knight` and `Pass_Bundle_Champion` not true; Gems back at the snapshot.
    - Stop play (is_start false); `get_studio_state` shows Edit. Clear `ServerStorage` DevPlayLock in Edit.
    - No WardrobeClone, TestCall or AgentHelpers remain; the ToastWatch attributes vanish with the session.

Abort if:
- **Preconditions:** a foreign DevPlayLock, a game in front without Aiden's "Run it anyway", or RenderStepped at 0. Report it; do not start play, or stop it.
- **Missing structure:** `ReplicatedStorage.Remotes.ClassKit_Buy` is missing or not a RemoteEvent in play; `ShopPanel.Body.Scroll.KitGrid`, any of the 8 `KitCard_<Id>`, or any `ClassCard_<Id>.ClassKitButton` is missing.
- **Harness start:** metaPing is not ok, or kitBegin returns ok false. Run kitEnd, stop play and report "Studio store not cleaned".
- **Rows not as shipped:** step 3's C150Hidden reads rowsAsShipped false or devSale true. A row is on sale or the sale switch leaked, and this walkthrough is for rows as shipped.
- **A purchase prompt:** any Roblox purchase prompt appears.
- **Errors:** the output shows a `[ClassKit]` error, a second ProcessReceipt, "[Rewards] hub moment failed", or an error from MetaUI, KitProbe or KitHarness.
- **Evidence refused:** clientEvidence refuses a verbatim answer whose id matches. The probe and the harness disagree, so the build is broken.
- **Camera stuck:** in step 6g, the camera reads Scriptable in a fresh chunk 2 s after a real close that no chunk spanned. The room's camera restore is broken.
- **Match not ended:** after step 14, `Mode` is still set 20 s later.
- **Schema:** schema-guard reports S2 in the Game Master's gate.
Not an abort: a lagging read (re-read for up to 5 s), a ToastWatch miss (file it under R2-K2-TOAST), or A5's OfferLine not built yet (an issue).

Risk notes for the Game Master:
- **[MEDIUM, K3 scope] C150 cannot pass once the rows go on sale.** C150 Hidden requires the rows as shipped (KitHarness `hiddenPure`: "rows not as shipped"). After K3 sets GemEnabled true, Hidden fails by design, so a full C150 cannot pass on live rows. K3's spec must say how C150 runs then (for example, a Studio-only rows-off override inside kitBegin, or Hidden scoped to K2). Not changed here.
- **[LOW] Steps 8 and 12 depend on the test profile** owning and wearing the Builder; both give the other expected value, and the Proof does not depend on either.
- **Re-review before the C150 run:** A5 item A touches MetaConfig and MetaUI, so it needs a reviewer pass, a mirror and a gate first.

## WAITING ON AIDEN
- None

ARCHITECTURE COMPLETE
