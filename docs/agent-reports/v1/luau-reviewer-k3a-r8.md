<!-- Filed by the Game Master from luau-reviewer's returned message (its harness forbids report files). 2026-11-13. Verbatim in substance. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3a, fix round R2-K3-TITLELOCK, review round 8, 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit, read-only (one execute_luau inventory chunk)
Architecture: roblox-architect-class-kits-k3.md (section 3, C150 Shelf) + game-master-class-kits-amendments.md "K3 corrections" 1; finding luau-scripter-k3a-play.md #1; fix report luau-scripter-k3a-titlelock.md
Task: judge the K3a title-lock fix in Controllers.Wardrobe (showLock, used in renderCards and Wardrobe.Sync3D)
Scope: FOCUSED. Read: the whole fix diff (b9ded251 against 3385e8de: Wardrobe +18/−6, manifest) with 14 lines of context; Wardrobe's mountIcon, showLock, renderCards (627-695), Sync3D (1797-1817), find and setVisible (162-190), every mountIcon, SetIcon and Icon3D call in the file. Integration points: UIKit showIcon (454-499), watchIcon (379-431), bindSaved's re-run (2097-2112); Icon3D Mount (540-580), onSetIcon (655-667), release (375-395); MetaUI's Wardrobe require (66-68) and the Theme switches (17-28, 780-781); KitProbe's Lock reads (398, 684); WardrobeProbe, CutsceneProbe and WardrobeHarness card reads; the live HubPanels.Templates.WardrobeCard tree. Wardrobe 56595 / 3203633868 in the mirror and live; `--!strict` first, `return Wardrobe` last. No play session.

FOREMAN FINDINGS: 0 received (MIRROR GATE PASSED, reports/v1/gate-k3a-titlelock.json). The fix adds no remote, handler or store call.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: A room card whose image later fails to load can still lose its Icon and Lock (UIKit's failure re-runs of showIcon). The scripter's LOW #1, widened by one path.
Location: Controllers.UIKit:379-431 (watchIcon failure branch) and :2106-2112 (bindSaved, when an image is already marked failed) (mirror UIKit.luau:408, :2109)
Expected: an unowned dressing-room card always shows its Lock. Actual: both paths call `showIcon(label, key)` again after Wardrobe's render. For a key with an image id (Theme.Icons) that fails, or a V4Only atlas cell once the v4 atlas fails, with no IconFallback, IconRects cell or IconMarks mark, showIcon ends `target.Visible = false` (:497); the Lock hides with it and Wardrobe does not re-render. bindSaved runs when renderCards parents a fresh card (`card.Parent = grid`, :693) while the image is already in `iconFailed`.
Impact: none today (the 18 product-only ids have no image id; the room is Studio-only). It becomes live with K3b (Theme.Wardrobe on, R2-C52 images that can fail). Not limited to Kit items: a V4Only chest item would also lose its Lock if the v4 atlas failed.
Fix: luau-scripter, with R2-C52 and in any case before K3b: an IconMarks mark as the last fallback for every new Cos_ icon row (data only), or this code guard (covers every row and both paths), then a UIKit re-review.
Helper, just after `local iconHook: ((target: ImageLabel, key: string) -> ())? = nil` at :373:
```lua
-- A label holding a visible Lock (a locked dressing-room card) stays up when its image fails, so the Lock shows.
local function keepLocked(label: GuiObject)
	local lock = label:FindFirstChild("Lock")
	if not label.Visible and lock and lock:IsA("GuiObject") and lock.Visible then
		label.Visible = true
	end
end
```
watchIcon's failure branch, current:
```lua
						if type(key) == "string" then
							local shows = showIcon(label, key)
							if iconHook then
								iconHook(label, key) -- a 3D model on this label stays up
							end
```
replacement:
```lua
						if type(key) == "string" then
							local shows = showIcon(label, key)
							if iconHook then
								iconHook(label, key) -- a 3D model on this label stays up
							end
							keepLocked(label)
```
bindSaved, current:
```lua
			if iconFailed[inst.Image] then
				showIcon(inst, key)
			else
```
replacement:
```lua
			if iconFailed[inst.Image] then
				showIcon(inst, key)
				keepLocked(inst)
			else
```
Notes: `shows` stays used by the Swatch block below; after keepLocked a locked label is visible, so its Swatch (if any) would not open. WardrobeCard has no Swatch (live tree: Border, Icon, ItemName, Rarity, State, TouchMin, UIGradient, UICorner, NewBadge; Icon holds Lock, UICorner, Border, UIAspectRatioConstraint). Agreed: can ride with R2-C52, a K3b precondition.

The Game Master's five points:
1. showLock is correct at both call sites. renderCards unowned: showLock(icon, true) after mountIcon brings a no-art Icon back up and shows the Lock; keys with art or a 3D mount were already visible. renderCards owned: showLock(icon, false) never touches Icon.Visible and sets the Lock false, exactly the old line. Sync3D reads the Lock's own Visible set by renderCards on this very card and re-applies it after mountIcon; it never reads ownership, so it cannot flip owned ↔ locked. No stale state: renderCards destroys every ItemCard_ child and clones fresh cards on each render (:633-642); an ownership change on Profile_Sync re-runs render (MetaUI renderers.LockerPanel → Wardrobe.Render). A missing Lock reads locked = false; setVisible(nil, …) does nothing.
2. No other path re-hides a no-art Icon after render: mountIcon is called at :653 and :1811 only; no other "Lock" write; selection, chip and tab changes go through render(). Icon3D never hides a host (Mount :555, :571 and onSetIcon :658 only set host.Visible = true; release touches only the viewport slot), also on the atlasOnly and low-end paths. UIKit's only later writers are #1's failure re-runs, which do not fire for keys with no image id. The fix also repairs the same latent bug on a locked outfit, hat or cape whose 3D mount is skipped.
3. The scripter's LOW #1: agreed, plus bindSaved (UIKit:2107-2109). Can ride with R2-C52; must not slip past K3b.
4. Publish safety: the only require of Controllers.Wardrobe is MetaUI:67-69 (`if Theme.Wardrobe.Enabled then require(...) else nil`); Theme.Wardrobe.Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED (Theme:781), with WARDROBE_ENABLED and KIT_ART_ENABLED = IS_STUDIO (:25, :28). Theme unchanged, so live v561 is unchanged; the legacy Locker (MetaUI:1020) still leaves out every unowned ProductOnly row.
5. Probes and oracle agree: KitProbe counts locked with onScreen(find(card, "Icon.Lock")) (:398, :684), walking every ancestor's Visible; with the fix an unowned title's Icon, Lock, card and grid are visible. The oracle (KitHarness:502-509) expects Title 9 shown, 8 locked. Outfits, Head and Cape mount 3D stand-ins (Locks unchanged). WardrobeProbe (C133) reads only State text and panel visibility; CutsceneProbe:926 reads the legacy ItemGrid's borders; WardrobeHarness reads no card Lock. C133 unaffected.

KID SAFETY: paid grants only in ProcessReceipt (ReceiptService:82, unchanged; 1 assignment); PolicyService not applicable (fixed contents, no paid random items or trading); no free text (no TextBox); no client-supplied amount or outcome; honest selling improves (a locked Kit title now shows its Lock).

VERIFIED CORRECT: display-only client change in a Studio-gated module, no network surface; no data touched (StatsService and schema unchanged); no new connection, task or table; Sync3D runs only while roomState == "Open"; find and setVisible nil-safe (Wardrobe:162-190); the Lock path Icon.Lock matches the template; Lock ZIndex 3 over Icon 1; `--!strict`, no magic numbers, StyLua and Selene clean.
Not confirmed (needs a play rerun with the display awake): C150ShelfSale Title 9 shown, 8 locked and KitMarks 8 of 8; the locked title tile's look; C133 13/13.

WAITING ON AIDEN: none new (ask 45, the K3a save, the product icon OK and the Release 2 publish stay as filed).
FIX ORDER: #1 with R2-C52, before K3b (luau-scripter, then a UIKit re-review). Nothing blocks K3a.

VERDICT: PASS

---
GAME MASTER DECISION (2026-11-13): accepted. #1 recorded as R2-K3-ICONFAIL (LOW, a K3b blocker riding with R2-C52). Next: the C150 rerun in play.
