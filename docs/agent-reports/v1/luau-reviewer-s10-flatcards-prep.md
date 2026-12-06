=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, Slice 10 (R2-S10-ROOMTEX), offline review of a PREPARED change (nothing applied)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s10-flatcards-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decision 17 :175, Test 7 :588-600, R3 :820) plus reports/v1/game-master-s10-amendments.md
Task: Aiden's "flat cards, one in 3D" (2026-11-14). One Theme row (Theme.Wardrobe.Cards.Flat), the rule in Wardrobe.mountIcon/flatCard, and the Studio-only Wardrobe._SetFlatCards. Prepared as multi_edit lists; not applied.
Scope: FOCUSED. 3 scripts read in full (new Wardrobe 2050, Icon3D 813, IconRects 216 = 3079 lines). Theme, the one-row data change, read at the named ranges. 11 integration points checked: UIKit showIcon/SetIcon/watchIcon, MetaUI require/sync3D/openPanelNamed/room hooks/probe injection, WardrobeStage wearSlot/Apply/Sparkle, Wear Template/Attach/Remove, WardrobeProbe todaysLocker/c133KitOnly/c152Cards/RoomOff. Out of scope: every other script. They are unchanged, and Studio equals mirror 758162f7 (re-hashed now).
Completeness: GAP: ReplicatedStorage.Shared.Theme lines 41-799, 807-1039 and 1063-2059 are unread. They are unchanged config: the diff adds 5 lines at 1054-1058, and I read 1-40, 800-806, 1040-1062 and 2060-2075. Every other in-scope script was read to its last line, and the counts match the replay (Wardrobe 2050 lines, 58575 bytes, last line `return Wardrobe`).
Play session: none (get_studio_state: Edit only). I made Edit reads only: script_grep, and read-only execute_luau with no require and no writes.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Real mirror at 758162f7: passed, per the Game Master.
- The scripter's scratch preview `gate/gate-preview-new.json`: blocking 0, findings [] (read).
- My own runs on new/Wardrobe.luau and new/Theme.luau with the game's configs:
  - StyLua 2.5.2 `--check`: clean;
  - Selene 0.29.0: 0 errors, 0 warnings, 0 parse errors.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: A flat card relies on nothing else mounting it, and UIKit.SetIcon's Icon3D hook can mount it
Location: StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe:615-629 (prepared numbering; mirror after apply: StarterPlayer/StarterPlayerScripts/Controllers/Wardrobe.luau:615). Related: Icon3D.luau:665-677, MetaUI.luau:425-454.
Expected: an unselected flat card has no Icon3D entry.
Actual:
- mountIcon releases the card, then calls UIKit.SetIcon. SetIcon calls Icon3D's hook `onSetIcon`. The hook mounts the label (default options: not Static, hover on) whenever the label is under a root in Icon3D's `bound` set and not in a BindGrid scroller.
- While the room owns LockerPanel, MetaUI.sync3D never binds it (MetaUI:442-445), so normally the hook does nothing.
- LockerPanel stays bound in one case: today's Locker was shown (a TryOpen fallback, or WardrobeProbe RoomOff), and the room opens before that panel's leave has finished.
  - panelGone calls sync3D("LockerPanel"). Its release loop skips the named panel (MetaUI:429-434), and it returns at :442-444.
  - Every room card is then hook-mounted, and flatCard's "no Mount" leaves those mounts up.
Impact:
- Studio only, and a human-speed edge: WardrobeProbe waits SETTLE 0.5 s after a close (WardrobeProbe:85, :426-437).
- For that open the flat rule silently does not hold, and memory goes back to today's.
- Today's Static rule breaks the same way (pre-existing).
- The D3 flat reading (answer Q5) would show it as more than 1 viewport.
Fix: luau-scripter. In mountIcon's flat branch, release whatever the hook mounted. The non-flat path keeps the same calls in the same order. Apply at the next touch, or now with a rebuilt edit list and replay. It does not block this apply.
Current code:
```lua
local function mountIcon(icon: Instance?, row: any, isSelected: boolean)
	if not icon or not icon:IsA("ImageLabel") then
		return
	end
	local key = COS_PREFIX .. row.Id
	Icon3D.Release(icon)
	UIKit.SetIcon(icon, key)
	if
		KIT_SLOTS[row.Slot]
		and Wear.Template(row.Id)
		and (isSelected or not flatCard(icon, key))
	then
		Icon3D.Mount(icon, key, { Static = not isSelected, Priority = isSelected, NoHover = true })
	end
end
```
Replacement code (complete function, paste as-is; StyLua and Selene clean when spliced into new/Wardrobe.luau):
```lua
local function mountIcon(icon: Instance?, row: any, isSelected: boolean)
	if not icon or not icon:IsA("ImageLabel") then
		return
	end
	local key = COS_PREFIX .. row.Id
	Icon3D.Release(icon)
	UIKit.SetIcon(icon, key)
	if not KIT_SLOTS[row.Slot] or not Wear.Template(row.Id) then
		return
	end
	if isSelected or not flatCard(icon, key) then
		Icon3D.Mount(icon, key, { Static = not isSelected, Priority = isSelected, NoHover = true })
	else
		Icon3D.Release(icon) -- a bound tree's SetIcon hook may have mounted it (Icon3D onSetIcon)
	end
end
```

#2 [LOW]: After E3, an atlas-v6 failure found while the room is open leaves the new-wear flat cards blank until the next render
Location: StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe:604-629. Related: UIKit.luau:393-446 (watchIcon's failure redraw), :487-504; IconRects.luau:62-73.
Expected: "an atlas that failed to load mounts its model as before" (the flatCard comment).
Actual:
- That holds only if UIKit already knows the atlas failed when the card renders. In that case it draws AtlasV3, and flatCard is false.
- The other case: atlas-v6's first fetch is still pending at the render and fails later.
  - UIKit's watcher redraws the label through showIcon: AtlasV3 at the same offset (UIKit:418-436).
  - It calls the Icon3D hook, which mounts nothing outside a bound tree.
  - Wardrobe does not re-render.
- What the cards then show:
  - the 34 KIT_CELLS keys show AtlasV3 at their v6 offsets, cells v3 never drew: an empty or wrong cell, and no model;
  - the 11 live keys show v3's old pixel art;
  - Cos_Cape_Starter shows its Theme.Icons row (Theme.luau:211).
- The scripter's own #3 (a V6Only skip) would hide those 34 instead, so they would still be blank.
Impact:
- Studio only, and only after E3.
- It needs atlas-v6's first fetch to fail while the room is open. Once the atlas is checked, watchIcon never waits again (UIKit:394).
- It heals at the next render (a tap or a chip change), because Image is then AtlasV3 and flatCard is false.
Fix: luau-scripter, with its own #3 at E3. A flat card re-mounts when UIKit moves its label off the atlas. The block below contains #1. It is inert before E3: no card is flat while AtlasV6 is "".
Current code: as in #1.
Replacement code (complete function, paste as-is; StyLua and Selene clean when spliced into new/Wardrobe.luau):
```lua
local function mountIcon(icon: Instance?, row: any, isSelected: boolean)
	if not icon or not icon:IsA("ImageLabel") then
		return
	end
	local label: ImageLabel = icon
	local key = COS_PREFIX .. row.Id
	Icon3D.Release(label)
	UIKit.SetIcon(label, key)
	if not KIT_SLOTS[row.Slot] or not Wear.Template(row.Id) then
		return
	end
	if isSelected or not flatCard(label, key) then
		Icon3D.Mount(label, key, { Static = not isSelected, Priority = isSelected, NoHover = true })
		return
	end
	Icon3D.Release(label) -- a bound tree's SetIcon hook may have mounted it (Icon3D onSetIcon)
	-- If atlas-v6 fails after this render, UIKit's watcher moves the label off the atlas: the
	-- card then mounts as before instead of showing an empty v3 cell until the next render.
	label:GetPropertyChangedSignal("Image"):Once(function()
		if roomState == "Open" and label.Parent and label.Image ~= IconRects.Atlas then
			local current = selectedRow()
			mountIcon(label, row, current ~= nil and current.Id == row.Id)
		end
	end)
end
```
Notes on #2's block:
- The `Once` dies with the card. renderCards destroys every card on each render.
- A Sync3D on the same flat card can add a second pending `Once`. That is bounded (Sync3D runs only on panel moves) and harmless: each fire ends in the same state, because Mount with the same key returns early (Icon3D:559-566).
- `roomState` (:103), `selectedRow` (:540) and `IconRects` (:42) are all in scope before mountIcon.

## ANSWERS (the Game Master's questions)

**Q1. The flat rule (Wardrobe.flatCard :604-613, mountIcon :615-629): correct.**
- **The four conditions:**
  - (a) `on`: flatOverride, else CARDS.Flat. That is `true` after the Theme edit and nil before, so either apply order is runtime-safe.
  - (b) `AtlasV6 ~= "" and Atlas == AtlasV6`: the same as IconRects' KIT_ATLAS_ON (IconRects:66-73). Atlas is ATLAS_V6 only in that branch, and ATLAS_V6 cannot equal the v3, v4 or v5 ids.
  - (c) `rect ~= nil`: IconRects.Rects holds v5, plus V4Only merged in, plus KIT_CELLS under KIT_ATLAS_ON (IconRects:207-214).
  - (d) Image and offset: showIcon's rect path sets exactly `Image = IconRects.Atlas` and `ImageRectOffset = Vector2.new(rect[1], rect[2])` from integers (UIKit:491-499), so exact Vector2 equality holds.
  - (d) is false, and the card mounts, in each of these cases:
    - a Theme.Icons row (Image = the row id, UIKit:476-485);
    - an IconFallback cell (the fallback key's offset, UIKit:487);
    - a known-failed atlas (AtlasV3, UIKit:492);
    - a text mark or a hidden label (Image "", UIKit:505).
- **The fallback is identical to today's Mount call.**
  - With flatCard false, the condition reduces to today's `KIT_SLOTS[row.Slot] and Wear.Template(row.Id)`.
  - Short-circuiting keeps Wear.Template called exactly as before. flatCard runs only for a templated, unselected card.
  - flatCard reads two tables and two properties, has no side effects and cannot error: every Rects row has two numbers, and icon is an ImageLabel by the guard at :616.
- **Selection changes all go through render (:918-935) → renderCards (:655-723).** The paths:
  - onCard (:980-1009), a tray chip (:759-768), backToMine (:491-500), takeOff (:437-450), wearOne (:423-435);
  - setChip and setGroup (:939-967), landOnto (:1381-1405), HideOffer (:1899-1908);
  - the Cos_<slot> watcher (:1357-1364), and _SetSourceRule / _SetFlatCards.
  - renderCards does three things:
    - `Icon3D.ReleaseTree(grid)` (:661) releases every entry under the grid. release → returnSlot runs `World:ClearAllChildren()`, which destroys the model (Icon3D:203-213, :380-400).
    - It destroys every ItemCard_ (:662-666).
    - It rebuilds the cards with `current = selectedRow()` (:540-544, :668).
  - Sync3D (:1825-1844) re-runs mountIcon on the live cards. Release comes first and restores ImageTransparency (Icon3D:396).
- **Chip, tab and close paths:**
  - A chip or group change goes through setChip → render.
  - Close: finish → clearRoomGui runs ReleaseTree and destroys the cards (:1544-1562, :1589), then EndRoom → sync3D(nil) (MetaUI:2592-2598). Unchanged.
- **The room character's try-on is untouched.**
  - The diff touches only the header, one require, one local, flatCard, mountIcon and _SetFlatCards.
  - Every WardrobeStage.Apply call is unchanged, and WardrobeStage has no Icon3D use.
- **Hidden blank states.** Only one is real: an atlas that fails after the render (#2). The others:
  - #1 is the opposite (an unwanted mount), not a blank.
  - Atlas still loading: the flat card is empty until v6 arrives. That is the same as every atlas icon on the HUD, and as today's card, which shows only its image until its model loads (Icon3D:8-9, :584-588).
  - Low-end atlasOnly or FlatHostParents: the selected card's Mount returns false and it shows its cell, as today.
  - A selected card whose model fails: release restores the image (Icon3D:534-537).
  - When flatCard is true, the label by construction shows the key's own cell with Visible true (UIKit:499). ImageTransparency goes back to the template's: Studio reads HubPanels.Templates.WardrobeCard.Icon ImageTransparency 0, Visible true.
  - The pixels inside that cell are art, covered by the D3 proof sheet.

**Q2. The v6-only guard: right, and it leaves nothing flat on the old art.**
- Confirmed in Studio without a require. ServerStorage.KitArt.Wearables holds 38 templates. 12 of them have a cell in IconRects' Source, and 26 have none:
  - Cos_Head_PumpkinHat, Beanie, KnightHelm, Crown, FlameHalo (:147-151);
  - Cos_Cape_Red, Autumn, Knight, Emerald, Phoenix, Starfall (:178-183);
  - Cos_Cape_Starter (V4Only :42).
- A bare "has a cell" rule would flatten those 12 at once, on v5's pre-kit art.
- Under the guard, those same 12 cells are re-rendered from the kit models at their v5 places inside the same image (decision 17; IconRects:13-15), and the rest come from KIT_CELLS. A key with no v6 cell mounts.
- Cos_Cape_Starter has a Theme.Icons row, but V4Only beats it while the atlas stands (UIKit:450-451). So it goes flat on its v6 cell {512, 512}, which is one of decision 17's 7 re-rendered capes.
- Residual risk: an atlas-v6 uploaded without those 12 re-renders. That is art, caught by make_atlas's 46-cell byte proof and the D3 proof sheet.

**Q3. Studio-only: confirmed.**
- MetaUI.luau:67-69: `local Wardrobe = if Theme.Wardrobe.Enabled then require(...) else nil`.
- Theme.luau:
  - :24 IS_STUDIO;
  - :25 `KIT_ART_ENABLED = IS_STUDIO`;
  - :28 `WARDROBE_ENABLED = IS_STUDIO`;
  - :802 Wardrobe.Enabled = WARDROBE and KIT_ART and POLISH and VOXEL3D.
- The only other holders, WardrobeProbe and KitProbe, get the module from MetaUI's injection inside `if Config.IsStudio` (MetaUI:2762-2764). The mirror has no other require of Controllers.Wardrobe.
- Second gate: flatCard also needs Atlas == AtlasV6 ~= "", which holds only under Theme.KitArt.Enabled (IS_STUDIO, Theme:710) with ATLAS_V6 set (IconRects:66-69). Studio reads ATLAS_V6 = "" today.
- A publish now ships `Flat = true` inside Theme.Wardrobe.Cards, and only Controllers.Wardrobe reads it:
  - KitProbe and WardrobeProbe read Cards.Prefix only;
  - WardrobeRules, world/47v and world/48 read no Cards key;
  - world/48 E2 matches exact switch-line strings, which the new comment does not contain.
- Inert live. When Release 2 flips the two switches, the rule goes live with Flat = true. That is the decision.

**Q4. _SetFlatCards (:1977-1984): safe.**
- `assert(Config.IsStudio, ...)` is its first statement.
- `flatOverride = on`, so nil goes back to the Theme row (:605).
- `render()` returns at once unless the room is "Open" (:918-921):
  - Closed, Opening or Closing: only the value is stored, and the next open renders through cut → applyLayout → render (:1486-1488).
  - Open: a full re-render (ReleaseTree and rebuild). The offer sheet stays as it is.
- It is the same shape as _SetSourceRule (:1971-1975).
- Not defects:
  - the override is session state, so a check must reset it to nil inside a pcall/finally;
  - render is not wrapped in `safely`, so an error reaches the caller, as with _SetSourceRule;
  - before v6 it changes nothing.

**Q5. Checks.**
- **Agree that nothing changes before v6:** flatCard is false for every card (AtlasV6 = ""), so mountIcon makes today's calls, and no reading moves.
- **What I checked:**
  - Only C152 Cards reads an Icon3D viewport, and it uses its own ScreenGui host (WardrobeProbe:2143-2213). I grepped WardrobeProbe, KitProbe, WardrobeHarness, WearHarness and WearHarnessMarks.
  - The regression set that reads LockerPanel mounts runs under RoomOff: C53, C130 WearOnly, C101, TrainingProbe reopen (WardrobeProbe:2355-2360; computer-player-k3a.md:41-43).
- **Agree after v6:** only Test 7 moves, plus the scripter's #4 when R2-LOCKER-CHECKS moves checks onto the room. C52 noCell 34 → 0 and C125's wantAtlas come from decision 17, not from this change.
- **Proposed D3 C152 flat reading:** right idea. Refinements for the architect's amendment:
  - Count Icon3D viewports under LockerPanel.WardrobeList.CardGrid: each ItemCard_* Icon's `FindFirstChild("Icon3D")` that is a ViewportFrame.
    - Do not use `Icon3D.Debug().live`. It counts every client entry (Rewards banners, TrainingPanel, MatchHud), so one toast breaks it.
    - A returned slot is parented to nil (Icon3D:203-213), so the per-grid count is exact.
  - Head chip with a worn hat and nothing tried:
    - 1 viewport, on the worn card;
    - every other templated card: Image == IconRects.Atlas == IconRects.AtlasV6, ImageRectOffset == its Rects cell, ImageRectSize == (Cell, Cell), Visible, ImageTransparency 0, and no Icon3D child.
  - A move: `_Act("Card", <another hat>)` leaves a viewport on the new card only.
  - An empty case: a chip with nothing worn, tried or selected (for example Outfit with Cos_Outfit "") reads 0.
  - Control: `_SetFlatCards(false)` gives viewports equal to the cards with Wear.Template on the chip. Then `_SetFlatCards(nil)` in a guarded finally.
  - It adds a mark (WearMarks 10 → 11), so it is a D3 amendment, as the scripter says.

**Q6. Memory: the fit is right, and there is no code-side lever inside this decision.**
- **The fit.** It matches roblox-playtester-s10-e1.md:19:
  - E1 numbers: hub 118.54; first-pass peak 160.29; rest 142.88; second pass 142.88 → 151.07 → 142.83; closed 125.50.
  - s = 17.41 / 39.14 (hats and capes in spec MB) = 0.445, and B = 4.44, both reproduce.
  - The second-pass check gives 152.2 predicted against 151.07 measured.
- **A second fit.** The fit leaves out the clone's worn Head_KnightHelm and Cape_Emerald at rest (the E1 baseline, :6). With those resident (+2.8 spec MB), it gives s = 0.479 and B = 1.57. The conclusions are the same:
  - browsing: 121.5-124.1 MB;
  - E1's try-all pass: 146.2 / 148.9 / 151.6 MB at 5.6 / 7 / 8.6 s residency (the scripter's figures: 146.0 / 148.5 / 151.0).
- **The residency window fits the E1 timings.**
  - Lower bound: today's Head cards are released at about 6.8 s, the Outfit cards mount at about 12.4 s, and all 36 textures were resident at the peak. So a texture stays at least 5.6 s.
  - Upper bound: the capes are released at about 12.4 s and are gone at the rest reading (about 20.6 s). So at most 8.2-8.6 s.
  - The E1 driver therefore reads about 146-152 MB: at the cap.
- **Code lever: none. Plainly.**
  - The clone keeps no old try-on: wearSlot → Wear.Remove destroys every worn piece by name (Wear.luau:381-394) before Wear.Attach clones the new template (:296-379). TrayRemove re-applies the worn item the same way.
  - The selected card's model is destroyed at the next render (ReleaseTree → ClearAllChildren), and its ViewportFrame goes back to the pool empty. Its texture is the clone's, so it adds none.
  - Nothing preloads wear in the room:
    - the only wear PreloadAsync is Icon3D.loadModel, once per mount (Icon3D:524-541), and flat cards cut that to one;
    - the sparkle copy is destroyed after SparkleSeconds (WardrobeStage:1328-1330);
    - the templates in ReplicatedStorage are not drawn.
  - Roblox has no API to evict a texture. The tail after a Destroy is the engine's cache.
  - The only levers left would change the decision or the feel: no 3D on the selected card gains nothing, and a delayed try-on changes how it plays.
- **The procedure.** Arch :597 reads "the room open with every Head, Cape and Outfit chip visited". Flat cards put that at about 121-126 MB.
  - E1 also tried on all 36 items at 0.4 s (C133KitOnly), a stricter pass.
  - The Game Master or architect should state which procedure the PEAK cap reads before the re-measure, and record both.
  - If the try-all pass stays over 150, the remaining lever is outfit texture size (1024 → 512 px). That is art, for the architect and Aiden.
- **atlas-v6 +0.** Studio census: 11 saved labels hold atlas-v5 directly:
  - the room's Look, Name and Effects tab icons, which renderGroups re-sets on every render;
  - the 8 ShopPanel KitCard icons, which are hidden while the room is open.
  - So no drawn label should keep v5 during the room, and +0 is a fair estimate. The re-measure confirms it.

**Q7. Style and gates: clean.**
- Line 1 is `--!strict` in both files; LF only.
- StyLua and Selene are clean (my runs).
- The widest added line is 100 columns at tab width 4, which equals column_width 100.
- No magic numbers: the switch is a Theme row, and the atlas, rect and cell come from IconRects.
- Names follow the house rules.
- Types, by reading:
  - `on` is boolean (Theme.Wardrobe has no type cast, Theme:801);
  - `rect` is `{ number }` (IconRects:204);
  - the return is boolean.
  - Script Analysis is to be read after apply.
- **Five edits instead of a rewrite: accepted.**
  - My independent Node replay applies each old_string exactly once, in turn, and reproduces new/ byte for byte:
    - Wardrobe 58575 bytes, djb2 767242592, 2050 lines;
    - Theme 75876 bytes, djb2 2136451213, 2075 lines.
  - orig/ equals src-mirror and Studio now: Wardrobe 56595 / 3203633868, Theme 75538 / 2277711711.
  - If a multi_edit stops part-way, every prefix of the Wardrobe list is runtime-safe, and the read-back hash shows it.
- **One stale file.** calc/Wardrobe.diff and calc/Theme.diff predate the final comment wording (16:06, against new/ at 16:07). Apply from edits/*.json, which agrees with new/.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82. No client PurchaseFinished handler exists. This change touches no purchase code.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:82.
- PolicyService: not applicable. This change adds no paid random item and no trading.
- Free text between players: no TextBox in the place (Studio census: 0).
- Client-supplied amount/reward/position/outcome: none. No remote, handler or fire was added or changed. Wardrobe still sends only Locker_Equip(slot, id|false) (:365-369).

VERIFIED CORRECT:
- Security:
  - Display-only client change.
  - No remote, handler or RemoteEvent was added.
  - Both entry points are Studio-gated twice:
    - the module is loaded only under Theme.Wardrobe.Enabled (MetaUI:67-69);
    - the flat path needs KIT_ATLAS_ON (IconRects:66).
  - _SetFlatCards asserts Config.IsStudio.
- Data: no DataStore, profile or schema change. The schema-guard preview baseline is version 3.
- Memory and lifecycle:
  - No new connection or table in the prepared change. flatOverride is a scalar.
  - Card mounts are released on every render (:661), on Sync3D (:620 via mountIcon) and on close (:1547).
  - Clone try-ons are destroyed on replace (Wear:381-394).
- Cross-system:
  - `require(Shared:WaitForChild("IconRects"))` targets an existing ModuleScript, with no cycle (IconRects requires only Theme).
  - The `CARDS.Flat` key exists after the Theme edit.
  - The Icon3D.Mount and Release signatures match.
  - The SetIcon label states were checked against UIKit:469-532.
  - The 38 / 12 / 26 template census was read in Studio.
  - Hashes: Studio equals the mirror for Wardrobe, Theme, IconRects, Icon3D, UIKit, MetaUI, WardrobeStage and Wear.
- Conventions: strict headers; no task or wait changes; Theme row naming; comments name the decision; StyLua, Selene and the 100-column limit are clean.
- Not confirmed (needs atlas-v6 and Studio play: roblox-playtester or computer-player):
  - every unselected Head, Cape and Outfit card shows its own v6 cell, and a tap moves the one 3D mount (the D3 flat reading in Q5);
  - Test 7 scene 1 peak and rest, both by the arch :597 procedure and by E1's try-all driver, each with `_SetFlatCards(nil)` and `_SetFlatCards(false)`;
  - that the texture tail is time-based (the model assumes it);
  - #1's reachability in practice;
  - Script Analysis (strict) on the applied Wardrobe.

WAITING ON AIDEN:
- None. The outfit texture size (Q6) becomes his choice only if the re-measure of the agreed procedure stays over 150 MB.

FIX ORDER: Apply the prepared lists as they are: Theme (edits/Theme.json), then Wardrobe (edits/Wardrobe.json), with the read-back hashes above. #1 and #2 are LOW and do not block. #2's block contains #1, so fold #2's block into mountIcon at the scripter's next touch, at the latest with its #3 at E3.

VERDICT: PASS
