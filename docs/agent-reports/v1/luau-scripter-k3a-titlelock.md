<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-13. Condensed; hashes, diff and answers verbatim in substance. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3a, fix round for R2-K3-TITLELOCK, 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit only; DevPlayLock nil before and after; play never started
Architecture: roblox-architect-class-kits-k3.md (section 3, C150 Shelf) + game-master-class-kits-amendments.md "K3 corrections" 1; finding luau-scripter-k3a-play.md ISSUES #1
Mode: B targeted fixes

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe: 56002 / 1704242837 / 1999 lines → 56595 / 3203633868 / 2013 lines. A showLock helper; renderCards and Sync3D both call it, so an unowned card keeps its Icon visible and its Lock shows. 3 anchored plain-find edits in one hash-guarded chunk.

DIFF:
```
@@ -600,6 +600,15 @@
+-- A card's Lock sits inside its Icon, and SetIcon hides the Icon of a key with no art yet (the Kit
+-- titles until R2-C52): a locked card keeps its Icon up, so the Lock shows.
+local function showLock(icon: Instance?, locked: boolean)
+	if locked and icon and icon:IsA("GuiObject") then
+		icon.Visible = true
+	end
+	setVisible(find(icon, "Lock"), locked)
+end
@@ -642,7 +651,7 @@ (renderCards)
-		setVisible(find(icon, "Lock"), not owned)
+		showLock(icon, not owned)
@@ -1795,7 +1804,12 @@ (Wardrobe.Sync3D)
-				mountIcon(card:FindFirstChild("Icon"), row, current ~= nil and current.Id == row.Id)
+				-- A re-mount runs SetIcon again: the Lock renderCards chose stays on its card.
+				local icon = card:FindFirstChild("Icon")
+				local lock = find(icon, "Lock")
+				local locked = if lock and lock:IsA("GuiObject") then lock.Visible else false
+				mountIcon(icon, row, current ~= nil and current.Id == row.Id)
+				showLock(icon, locked)
```
Why Sync3D too: it re-runs mountIcon → UIKit.SetIcon on every card of the current chip, which would hide a no-art Icon again. MetaUI calls it while the room is open (panelGone → sync3D("LockerPanel") → Wardrobe.Sync3D()). Sync3D keeps the Lock renderCards chose (reads the Lock's own Visible); render() stays the only place that decides ownership.

ANSWERS:
1. The tile: WardrobeCard's Icon is an ImageLabel 0.28 x 0.72 of the card, BackgroundTransparency 0, BackgroundColor3 RGB(15, 42, 58), UICorner 8 px, inner UIStroke "Border" 3 px (0, 3, 8). With Image "" the player sees a dark rounded square with its outline and the template's existing Lock (rbxassetid://17368080973, 50% at 0.55/0.55, ZIndex 3) in its lower right — the same empty tile outfit cards show before their model draws. ItemName is a sibling of Icon and still reads the title's name (Scrapper, Site Boss, Lamplighter, Trailblazer, Squire, Hedgewalker, Lifeline, Bulwark); Rarity "Epic"; State "". Nothing restyled.
2. Owned rows with no art: unchanged (showLock(icon, false) never writes Icon.Visible; Lock false).
3. Other paths: renderCards and Sync3D fixed; TryOnTray chips, WardrobeOffer Chip1-4, the action bar, ItemNote, Groups and section chips have no Lock. Wardrobe had exactly one Lock write; now 0 old-form lines and 2 showLock calls. Side effect in scope: a KIT_SLOT outfit, hat or cape on Icon3D's low-end or atlas-only path (Icon3D.Mount false, no 2D art) also keeps its Lock now; before, that path had the same bug.
4. MetaUI's old Locker (live): no live player can see an unowned card without its Lock. MetaUI:1020 leaves out every ProductOnly row unless owned. Edit check with fresh unparented clones of Theme, IconRects and MetaConfig using showIcon's fallback order: 77 Cosmetics rows, 18 with no 2D source, all 18 ProductOnly (8 Kit titles, 8 Kit outfits, Head_ChampionHat, Cape_Champion); non-product-only rows with no art: 0. MetaUI:788 is the Classes panel (portrait has an image, Icon3D.MountRig), so its Lock shows. MetaUI unchanged.
5. Publish safety: MetaUI:67-68 requires Controllers.Wardrobe only when Theme.Wardrobe.Enabled (WARDROBE_ENABLED and KIT_ART_ENABLED = IS_STUDIO, plus POLISH and VOXEL3D); that is the only require. On a live server or client the module never loads, so v561's live behaviour is unchanged if this build is published.
6. Probes: KitProbe chipRows and readOutfit count locked by onScreen(find(card, "Icon.Lock")) (walks ancestors' Visible: why it read "Title locked []"); with the fix an unowned title's Icon and Lock are both on screen. The oracle (KitHarness :502-509) counts shown and not owned, so it now matches 9 shown, 8 locked. Outfit, Head and Cape keep the same Locks; owned cards unchanged (KitHarness :1895 holds). WardrobeProbe (C133) reads only card State text (:894, :1016). Not proven at runtime yet.

REMOTES: none. INSTANCES CREATED: none (clones in an unparented Folder destroyed in the same chunk). ASSETS USED: none.

VERIFICATION:
- [x] Pre-hash 56002/1704242837 matched the mirror; each anchor found once; compile-only loadstring inside the write chunk; the chunk refused to write unless the result equalled the scratch file already checked by StyLua and Selene; read back 56595/3203633868, 2013 lines; script_read :591-656 and :1797-1817 show the new text; `--!strict` first, `return Wardrobe` last.
- [x] StyLua 2.5.2 --check and Selene 0.29.0 (the game's configs) on the edited file: clean.
- [x] Other hashes held: MetaConfig 113696/1910526095, MetaUI 94617/317919905, UIKit 88782/3233901202, KitProbe 33203/2939199446, KitHarness 102420/2339749719, Theme 74025/1713140608, StatsService 40407/1721791440, WardrobeProbe 49186/1101680677, Icon3D 22496/2329555543; 144 scripts; no AgentHelpers, TestCall or WardrobeClone.
- [x] Console: no line from the edited script. "IconRects:15 …" is the k3a-play session's own clone error; "AssistantCommand:42: attempt to index nil with 'Enabled'" is this round's first read-only chunk requiring the cached Theme in the Edit VM (nothing written; redone with fresh clones).
- [ ] Runtime proof (C150ShelfSale "Title 9 shown 8 locked", KitMarks 8 of 8): needs a play rerun with the display awake.

ISSUES:
#1 [LOW] UIKit's image-failure path (watchIcon failure branch, mirror :401-421 → showIcon) could later hide an unowned card's Icon and Lock if a Theme.Icons image fails to load and the key has no IconFallback, IconRects cell or IconMarks mark; Wardrobe does not re-render then. Impact none today (the Kit titles have no image id; no non-product-only row relies on a single image). Fix at R2-C52: give every new Cos_ icon row an IconRects cell or IconMarks mark as fallback, or let the failure branch keep a label visible when it holds a visible Lock. Not changed: UIKit's hash had to hold.

WAITING ON AIDEN: none
TOTAL: 1 script, 2013 lines
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-13, Edit):
- Fresh dump GMtl1794528741 (144 scripts, 18 pages, 0 bad) → write-mirror exit 0; git shows exactly Wardrobe.luau and the manifest changed; Wardrobe 56595/3203633868 in the manifest; the mirror diff is the three hunks above.
- mirror-gate PASSED, 0 findings (remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 with v3 ac396a5502ad4479, selene 0, stylua 0): reports/v1/gate-k3a-titlelock.json.
- Sent to luau-reviewer round 8.
