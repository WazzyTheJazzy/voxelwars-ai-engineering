=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Slice 10, spec step A5 (code review), scope ui (Icon3D, WardrobeStage, UIKit, IconRects), 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). This is the id from luau-scripter-s10-a4-3.md. I made no Studio call this run: the task names the committed mirror at 154cc85e as the reviewed text, equal to Studio by hash.
Report path: none. The run is read-only and the workflow forbids report files, so this text goes back in StructuredOutput for the Game Master to file (as was done for luau-reviewer-k3a-r8.md).
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 13, 14, 17, 21; Script Modifications :401-422; Config :518-522; Existing System Interactions :599-616; Risk Areas :798-851), plus luau-reviewer-k3a-r8.md:20-58 and roblox-architect-class-kits-k3.md (K3b :50-54, :151, :258, :522-530)
Task: Slice 10 A4 stage 3 code. Icon3D turns kit cape cards half round. WardrobeStage passes a Room/Match wear context, and SetMatchLook re-wears the Outfit. UIKit gets the keepLocked guard for R2-K3-ICONFAIL, gated (re-review). IconRects gets the gated ATLAS_V6 / AtlasV6 / KIT_CELLS. Severity of R2-S10-V6FAIL to be judged.
Scope: FOCUSED. I read the whole diff 69653079..154cc85e of the four files (+62/-3). IconRects in full (216 lines). Icon3D 1-130, 440-600, 660-813. UIKit 1-60, 340-566, 2085-2154, 2960-2989, and every showIcon/keepLocked/iconHook call site. WardrobeStage 1-156, 453-522, 960-1025, 1095-1135, 1255-1388. 17 integration points checked (listed under Cross-system). Out of scope: the other A5 scopes, which are Wear, CosmeticService, MatchService, AnimationPlayer, CharacterSkin, Theme, Config, MetaConfig, the harness and probe edits (WearHarness, WardrobeProbe, KitArtHarness, GearHarness, CutsceneProbe) and the tools. I read their lines only where this code touches them.
Completeness: I read every changed hunk with its context, the module header and the functions it calls or is called by. I saw all four tails (Icon3D:813, UIKit:2989, WardrobeStage:1388, IconRects:216 each end in `return <Module>`). Mirror bytes equal the scripter's read-backs: Icon3D 23757, WardrobeStage 41061, UIKit 89360, IconRects 7490.
Play session: none started by me; no Studio call made.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED. The task reports clean: remote-audit, exploit-lint, content-lint, schema-guard v3 (unchanged hash ac396a5502ad4479), selene and stylua. The four files add no remote, handler, store call, product id or rbxassetid (ATLAS_V6 = ""), so no gate rule has anything new to match.

STAGE DEVIATIONS (luau-scripter-s10-a4-3.md DEVIATIONS 1-4 and ISSUES #1), each judged:
- D1 UIKit keepLocked gated by KEEP_LOCKED = Theme.KitArt.Enabled: ACCEPTED, and the gated form is correct.
  - With the switch on, the helper's comment, condition and body equal luau-reviewer-k3a-r8.md:21-27 byte for byte (UIKit:378-387).
  - Both call sites are exactly where r8 put them: watchIcon after the iconHook block (UIKit:426), and bindSaved after showIcon (UIKit:2124-2125).
  - With the switch off the function returns on its first statement, so live labels with a Lock child keep today's hide-on-failure: ClassCard Icon.Lock at MetaUI:788 and the legacy ItemCard Icon.Lock at MetaUI:1031.
  - K3b is covered. The surface with the bug, the dressing-room card, exists only while Theme.Wardrobe.Enabled. That is WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED (Theme:801), a strict superset of Theme.KitArt.Enabled's terms (Theme:710). So whenever the room can be open, KEEP_LOCKED is true, by construction.
  - K3b flips the rows "in the same reviewed change as the Release 2 Theme switches" (K3 spec :50, :151 "Theme.KitArt/Wardrobe true", :258 preflight grep). The guard therefore goes live in the same change as the cards it protects.
  - No other showIcon re-run exists: the only callers are UIKit:422 (watchIcon), :527 (SetIcon, which Wardrobe's showLock handles, r8 point 1) and :2124 (bindSaved).
  - r8's Swatch note cannot bite. "Lock" children exist only in Wardrobe and MetaUI cards. Swatch siblings exist only in MatchHud, Hotbar and ItemShop (grep of src-mirror and ui/), and none of those hosts holds a Lock.
- D2 Icon3D: KitSlot read only while Theme.KitArt.Enabled, a string check before indexing the set, a copy-on-set override, assert Config.IsStudio: ACCEPTED.
  - With the switch on this equals the spec (:403). It is stricter on the nil/non-string path.
  - Config.IsStudio is RunService:IsStudio() (Config:12, :82), the same value as the neighbouring _ForceLowEnd guard.
  - "Applies from the next Mount" holds, because Mount returns early for an unchanged key (Icon3D:558-566). It is enough for the only caller: WardrobeProbe C152Cards mounts a fresh ImageLabel per view and releases and destroys it (WardrobeProbe:2135-2179). It resets the override to nil inside and after the pcall (:2186-2195).
- D3 IconRects merges KIT_CELLS into Rects only, not V4Only: ACCEPTED. V4Only has its own gate (Theme.Voxel3D) and its own meaning ("v3 has no pixels for this v4 cell"). MetaHarness pins it at 31 cells (V4_ONLY_CELLS, MetaHarness:2917), and CutsceneProbe:703 iterates it. Its consequence is ISSUES #1, which I agree is LOW. Its fix should be a separate gated V6Only, not a V4Only merge.
- D4 One atomic multi_edit of exact-string edits per file: ACCEPTED. The diff contains only the stated hunks. No original line in Icon3D, UIKit or IconRects changed apart from IconRects' Atlas expression, and in WardrobeStage only the Attach call changed. Mirror bytes match the stated read-backs.
- Not listed but judged: the spec says ATLAS_V6 is set "in D3" (:413, :415) and also "E3" (Build Order :707). The scripter's comment follows the Build Order (E3, after the W yes). ACCEPTED: the spec is internally inconsistent, and the Build Order governs.
- Stage ISSUES #1 = buglist R2-S10-V6FAIL: severity LOW confirmed (issue #1 below). It is latent, gated twice (Theme.KitArt.Enabled and ATLAS_V6 = ""), cosmetic, and only reached on an image-load failure. It must not slip past E3.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: R2-S10-V6FAIL. From E3 on, a failed atlas-v6 image draws the 34 KIT_CELLS keys from atlas-v3 at cells v3 does not have.
Location: StarterPlayer.StarterPlayerScripts.Controllers.UIKit:489-491, showIcon's failure test (mirror UIKit.luau:491), and ReplicatedStorage.Shared.IconRects:62-66, :79, :210-214 (mirror IconRects.luau).
Expected: a key whose cell only the current atlas has should drop to its IconMarks mark, or its caller's swatch or no-art handling, when that atlas fails. A V4Only key does this.
Actual: once KIT_CELLS is filled, `rect and not (atlasFailed and IconRects.V4Only[rectKey])` is true for those keys. showIcon then points the label at AtlasV3 at an empty cell, sets Visible = true and returns true.
Impact: none today (KIT_CELLS = {}, ATLAS_V6 = ""; live never). After E3, on a client whose v6 image fails, these show a blank tile: the 8 Kit titles, flat-host chips, low-end atlas-only cards, and the offer-sheet and ChampionBundleRow icons. SetIcon also reports `shows = true` for a blank cell, so callers' no-art paths do not run. Locked cards still show their Lock (the label stays Visible).
Fix: luau-scripter. Apply this at E3, in the same change that fills KIT_CELLS and sets ATLAS_V6; E3 must not land one without the other. It can land earlier, because V6Only is {} until then and every branch is unchanged. Afterwards IconRects and UIKit need a re-review. MetaHarness V4_ONLY_CELLS stays 31. Optional data-only addition: Theme ICON_MARKS rows for the 8 Cos_Title_ Kit keys, so a v6 failure draws a text mark instead of hiding. That is a Theme data edit, not the switch lines.
Current code (IconRects:62-66):
```lua
-- Cells only atlas v6 has: the 26 new wear cells and the 8 Kit title cells (34 keys). Like V4_ONLY they
-- exist only while v6 is the atlas; the 12 live hat and cape keys keep their Rects places. Empty until E3:
-- the places come from art/icons/icons-v6.json, which make_atlas.py's VW_ATLAS_WEAR mode writes at D3.
local KIT_CELLS: { [string]: { number } } = {}
local KIT_ATLAS_ON = Theme.KitArt.Enabled and ATLAS_V6 ~= ""
```
Replacement code (IconRects:62-66):
```lua
-- Cells only atlas v6 has: the 26 new wear cells and the 8 Kit title cells (34 keys). Like V4_ONLY they
-- exist only while v6 is the atlas; the 12 live hat and cape keys keep their Rects places. Empty until E3:
-- the places come from art/icons/icons-v6.json, which make_atlas.py's VW_ATLAS_WEAR mode writes at D3.
-- They are V6Only, so UIKit drops them to their mark or swatch if the v6 image fails to load.
local KIT_CELLS: { [string]: { number } } = {}
local KIT_ATLAS_ON = Theme.KitArt.Enabled and ATLAS_V6 ~= ""
```
Current code (IconRects:79):
```lua
	V4Only = if Theme.Voxel3D.Enabled then V4_ONLY else {},
```
Replacement code (IconRects:79):
```lua
	V4Only = if Theme.Voxel3D.Enabled then V4_ONLY else {},
	V6Only = if KIT_ATLAS_ON then KIT_CELLS else {},
```
Current code (IconRects:210-214):
```lua
if KIT_ATLAS_ON then
	for key, rect in KIT_CELLS do
		IconRects.Rects[key] = rect
	end
end
```
Replacement code (IconRects:210-214):
```lua
for key, rect in IconRects.V6Only do
	IconRects.Rects[key] = rect
end
```
Current code (UIKit:489-491):
```lua
	local atlasFailed = iconFailed[IconRects.Atlas] == true
	-- With v4 gone a cell only it has is no use: the key goes on to its text mark or its caller's swatch.
	if rect and not (atlasFailed and IconRects.V4Only[rectKey]) then
```
Replacement code (UIKit:489-491):
```lua
	local atlasFailed = iconFailed[IconRects.Atlas] == true
	-- With v4 (or v6) gone a cell only that atlas has is no use: the key goes on to its text mark or
	-- its caller's swatch. V6Only is empty unless atlas v6 is in use.
	local newCellOnly = IconRects.V4Only[rectKey] or IconRects.V6Only[rectKey]
	if rect and not (atlasFailed and newCellOnly) then
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (untouched). The only PurchaseFinished handler is the server-side game-pass re-check (PassService:225, :294), unchanged. None of the four modules touches a purchase.
- ProcessReceipt count: 1, at ReceiptService:82.
- PolicyService: not applicable to this scope. There are no paid random items or trading here, and PolicyGate is untouched.
- Free text between players: none. There is no TextBox in src-mirror or ui/ (ui/32, ui/33 and ui/98 only count or reject TextBoxes), and the four modules create no text input.
- Client-supplied amount/reward/position/outcome: none. The four modules fire no remote (no FireServer, InvokeServer or Net. in Icon3D, WardrobeStage or IconRects; 0 in UIKit). The room clone is a local preview, and a try-on sends 0 Locker_Equip (Wardrobe's fire at :357-359 is unchanged and not in the diff).

VERIFIED CORRECT:
- Security:
  - No network surface was added. Locker_Equip's handler is unchanged (no server file in this scope's diff).
  - WardrobeStage is display only: the context it passes only selects what the local clone draws through Wear.OutfitShows (Wear:273-293). The server decides real wear (CosmeticService/MatchService, other scope).
- Data:
  - No DataStore code.
  - StatsService is 40407 B with no diff 69653079..154cc85e.
  - Theme's diff has no +/- line containing _ENABLED or IS_STUDIO: KIT_ART_ENABLED = IS_STUDIO (Theme:25) and WARDROBE_ENABLED = IS_STUDIO (Theme:28) are untouched.
  - The schema is not touched by these files.
- Memory and lifecycle:
  - No new connection, task, thread or instance in any of the four files.
  - keepLocked does one FindFirstChild per image-failure event. placeModel does one GetAttribute per mount, not per frame.
  - entry.Rest is recomputed from scratch on every placeModel (Icon3D:470) before the turn (:472-475), so a re-mount never double-turns. The Model branch never checks part names, so a kit Model cannot take both the BackOutPrefix and the slot turn.
  - The turn is about the box centre at the origin (Rest puts the box at identity), so the outline fit (:509-520) is unchanged.
  - backOutOverride is one table, copied on set, with nil to reset.
  - wearSlot removes before it attaches (WardrobeStage:490-497), so repeated SetMatchLook calls (setChip :923, the Outfit try-on/off :975, toggle :1035) never stack outfits. AnimationPlayer re-reads the worn outfit model each step (AnimationPlayer:1107-1111), so a re-wear leaves no stale part list.
  - SetMatchLook is nil-safe: it returns when there is no session or clone (:1264). wearSlot is nil-safe on the clone (:482) and on a missing Dress.Outfit (no attach).
- Cross-system:
  1. Theme:710 / :801: room implies KitArt.
  2. K3 spec :50, :151, :258: K3b flips with the Theme switches.
  3. MetaUI:66-68 is the only Wardrobe require; Wardrobe:49 is the only WardrobeStage require. WardrobeStage never loads live.
  4. Wear:64-66 CONTEXT_HUB/MATCH/ROOM = "Hub"/"Match"/"Room" match WardrobeStage:69-70.
  5. Wear.Attach (Wear:296-302) returns nil for a hidden outfit before any clone.
  6. Session.MatchLook is string? (WardrobeStage:140), the Options.ClassId type.
  7. classForLook (Wardrobe:346-354) gives a tried-on outfit's class, else EquippedClass. So a try-on shows under its own class's gear, and a worn outfit of another class hides under the match look (decision 13).
  8. Theme.Voxel3D.BackOutSlots = { Cape = true } :: { [string]: boolean } (Theme:1466).
  9. Theme.KitArt.Attributes.Slot = "KitSlot" (Theme:766).
  10. Config.IsStudio (Config:82).
  11. WardrobeProbe C152Cards follows the next-Mount contract (:2135-2195).
  12. IconRects is read by UIKit, CutsceneProbe, GearHarness, KitArtHarness and MetaHarness. None iterates IconRects itself, so the new AtlasV6 field changes no reader. GearHarness:670 and KitArtHarness:1437 read AtlasV6 = "" as "unset". CutsceneProbe:1842 adds v6.
  13. c114Kit proves the switch-off reading with a real Polish-off boot (KitArtHarness:1378-1442), consistent with IconRects reading Theme.KitArt.Enabled.
  14. Atlas chain with KIT_ATLAS_ON false is today's expression exactly (IconRects:69-73).
  15. bindSaved's AtlasV3 move (UIKit:2112-2120) follows IconRects.Atlas, so it will move saved labels to v6 at E3 as it does to v5 today.
  16. The 34 new keys have no Theme.Icons rows (only Cos_Cape_Starter and Cos_Title_Starter do, Theme:211-212, and both are V4Only), so usableIconId's V4Only precedence rule needs no V6 twin.
  17. Swatch and Lock hosts are disjoint (see D1).
- Publish safety:
  - Live loads the same modules in the same order: no require was added to any of the four.
  - Every module-scope read exists in every build: Theme.KitArt.Enabled; Theme.KitArt.Attributes.Slot is read only when enabled, through an if-expression.
  - Live branches are unchanged:
    - Icon3D: SLOT_ATTRIBUTE nil, so slot is nil and there is no turn.
    - UIKit: KEEP_LOCKED false, so keepLocked returns at once.
    - IconRects: KIT_ATLAS_ON false, so Atlas, V4Only and Rects keep today's values; the only addition is the inert field AtlasV6 = "".
    - WardrobeStage: never required live.
  - Studio-only override: Icon3D._SetBackOutSlots asserts Config.IsStudio and resets with nil (decision 21).
- Conventions:
  - `--!strict` is line 1 in all four. No wait, spawn or delay in the added lines.
  - The new literals are named constants: WEAR_CONTEXT_ROOM and WEAR_CONTEXT_MATCH, SLOT_ATTRIBUTE from Theme, and KEEP_LOCKED.
  - math.pi is the half turn the CapeMesh_ branch already uses (Icon3D:482). "Lock" is r8's child name. "Outfit" follows Enter's own slot list (:991).
  - Strict-type intent holds:
    - SLOT_ATTRIBUTE is refined by `if SLOT_ATTRIBUTE then`; slot is refined by `type(slot) == "string"`.
    - keepLocked receives an ImageLabel at both sites; bindSaved's inst is refined by IsA("ImageLabel") at :2104.
    - The Options literal matches Wear.Options; KIT_CELLS and Rects share { [string]: { number } }.
  - StyLua and Selene were clean per the scripter and the gate.
- Not confirmed:
  - I ran no Luau strict analyzer. luau-analyze is unavailable and Studio Script Analysis is not reachable through the MCP; Studio Script Analysis on the four files would confirm.
  - C152 Cards: Cos_Cape_Starfall card backDot > 0, and the `_SetBackOutSlots({})` control < 0. Needs phase (b) play.
  - C152 Context and C133 in the room under "In a match as": a worn outfit of another class hides, and a tried-on outfit shows under its own class's gear. Needs phase (b) play.
  - keepLocked at runtime. It is reachable only on a real image-load failure: a Theme.Icons id, or a V4Only/V6Only cell whose atlas fails, on a locked card. No play check exercises it today. A Studio play step that marks a locked card's image failed and reads Icon.Lock on screen (KitProbe onScreen) would prove it. Until then this is a static proof at both call sites.

WAITING ON AIDEN:
- None. This scope adds no ask; the spec's asks are filed at A7.

FIX ORDER: #1 at E3, in the same change that fills KIT_CELLS and sets ATLAS_V6. At E3 the uploaded IconAtlasV6 id must also go into content/assets.json "verified" (C3) and uploaded-wear.json. IconRects and UIKit are re-reviewed after it. Nothing in this scope blocks A6 or phase (b). R2-K3-ICONFAIL's code part is in, accepted at both call sites; the buglist closes it at E5 per the spec (:729) after the C150 locked-card proof.

VERDICT: PASS

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_dd0414cf-b1f, 2 luau-reviewer skeptics per MEDIUM+ finding)
- No finding above LOW to verify.

DEVIATIONS JUDGED:
- D1 UIKit keepLocked gated by KEEP_LOCKED = Theme.KitArt.Enabled: ACCEPTED. With the switch on, the code equals luau-reviewer-k3a-r8.md:21-27 byte for byte, at both call sites (UIKit:426, :2125). Live labels with a Lock child (MetaUI:788, :1031) keep today's behaviour. Theme.Wardrobe.Enabled (Theme:801) implies Theme.KitArt.Enabled (Theme:710), so the guard is on wherever the room exists. K3b flips with the Release 2 Theme switches (K3 spec :50, :151, :258), so K3b is covered. Swatch hosts and Lock hosts are disjoint.
- D2 Icon3D reads KitSlot only while Theme.KitArt.Enabled, checks for a string slot, copies the override on set (applied from the next Mount) and asserts Config.IsStudio: ACCEPTED. It equals the spec with the switch on and is stricter otherwise. Config.IsStudio is RunService:IsStudio() (Config:12, :82). WardrobeProbe C152Cards mounts fresh hosts and resets to nil (:2135-2195).
- D3 IconRects merges KIT_CELLS into Rects only, not V4Only: ACCEPTED. V4Only has its own gate and meaning, MetaHarness pins it at 31 cells, and CutsceneProbe:703 iterates it. The consequence is issue #1 (LOW), whose fix is a gated V6Only.
- D4 One atomic exact-string multi_edit per file: ACCEPTED. The diff 69653079..154cc85e holds only the stated hunks, and mirror bytes equal the read-backs (23757, 41061, 89360, 7490).
- Unlisted: ATLAS_V6 is set at E3, not D3. ACCEPTED: the spec is inconsistent between :413/:415 and :707, and the Build Order governs.
- Stage ISSUES #1 = buglist R2-S10-V6FAIL: severity LOW confirmed. It is latent, gated twice, cosmetic and reached only on an image-load failure. It is an E3 precondition (fix order).
