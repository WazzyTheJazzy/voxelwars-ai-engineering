=== REVIEW REPORT ===
Cycle: voxelwars Part A, Q1-5 image audit (read-only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: none given. The report is returned inline and no file was written.
Architecture: none given. I audited against the code contracts in ReplicatedStorage.Shared.Theme, IconRects and MetaConfig.
Task: for each of the 56 StarterGui ImageLabels with Image = "", name what fills or hides it before a player sees it, with Polish on (Studio) and Polish off (live).
Scope: FOCUSED. I read these in full or by function: MetaUI (cloneTemplate, LockerPanel, IndexPanel, renderHud, Init), MatchHud (renderHotbar, onModeChanged, Init), ItemShop (renderTabs, renderCell, render, setOpen), Rewards (setChest, the storyboard, the cutscene paths, bindMoment, Init), RewardFx (NewPool, Burst, FlyToWallet), UIKit (SetIcon, showIcon, bindSaved, SetButtonState, SetPrice), IconRects (all), the Theme switches and icon tables, ClientMain (all), and StatsService (setAttributes, onPlayerAdded). I checked 9 integration points. Out of scope: everything unrelated to the Image property.
Completeness: I enumerated all 56 in Edit (count matched). I confirmed the key lines in Studio with script_read: MetaUI 1378-1398, Rewards 205-216, RewardFx 204-212, MatchHud 166-179. They match the mirror at 0d2103cb.
Play session: none (get_studio_state: Edit only).

FOREMAN FINDINGS: none received. This audit changes no script, so there was no gate output to judge.

THE 56 (my own scan: 2 + 1 + 1 + 1 + 2 + 40 + 8 + 1)

| Instance group | Filled by (script:line) | Polish on (Studio) | Polish off (live) | Verdict |
|---|---|---|---|---|
| HubHud.ClassStrip.KitSlot2.Icon, KitSlot3.Icon (2) | MetaUI.luau:1392 `setIcon(find(strip, "KitSlot"..i..".Icon"), "Item_"..item)` inside renderHud. renderHud first runs at the end of MetaUI.Init (:1866) and again on every EquippedClass change. The server sets EquippedClass to the default profile's class at PlayerAdded (StatsService.luau:953 → :754), before the load. | Every kit key (WoodSword, Steak, Wool, Wood, WoodPickaxe, StoneSword, IronAxe, GoldenApple) gets a v5 atlas cell, plus the Icon3D hook. | The same keys get v3 atlas cells. | Filled from the first renderHud. The saved pre-render before that has slots 2 and 3 empty: finding #1 (LOW). |
| HubPanels.Templates.ItemCard.Icon (1) | The template stays hidden (ItemCard Visible=false, in a Folder). Each clone is filled at MetaUI.luau:839 `setIcon(find(card, "Icon"), "Cos_"..row.Id)` before it is parented at :870, in the same thread. | All 59 Cos_ keys resolve to a Theme.Icons row or an atlas cell. | All 59 resolve (v3 cells; Cos_Cape_Starter and Cos_Title_Starter have Icons rows). | Filled |
| HubPanels.Templates.IndexCell.Icon (1) | Template hidden. Clones are filled at MetaUI.luau:1145 `setIcon(icon, "Class_"/"Cos_"..id)` before being parented at :1158. | 8 Class_ and 59 Cos_ keys resolve. | Same, using v3 cells. | Filled |
| Moments.CrateReveal.Crate (1) | Rewards.luau:211 `crate.Image = image` (setChest, from the Theme.Art rows Chest_Wood/Gem_Closed/Open, which do not depend on the switches). Crate rows are Wood and Gem only, and all four art ids are set. | The cutscene hides it at :789 before the moment shows (:795). If the cutscene fails, :727 shows it and :506 sets the Open art in the same thread. | The 2D storyboard sets the Closed art at :618 before `moment.Visible = true` at :626. | Filled |
| Moments.CrateReveal.WearButton.Icon, NiceButton.Icon (2) | No script sets them. Saved with Visible=false and IconKey "", meaning a kit price button built with no icon. The only calls on these buttons are SetButtonState at Rewards.luau:1636-1637, and SetButtonState (UIKit.luau:2120-2141) never touches Icon. The buttons show the text "WEAR" and "NICE". | Hidden | Hidden | Deliberately hidden |
| Moments.FlyLayer.Fly1-Fly40 (40; the playtester's list said 1-18) | RewardFx.luau:208 hides all 40 (MaxBurstSprites = 40). A sprite is shown only by Burst, which sets `Image = Theme.Art.Sparkle` at :264 before :273 makes it visible, or by FlyToWallet, whose `UIKit.SetIcon(sprite, iconKey)` at :310 sets Image and Visible together. Currencies HubGold and Gems map to the Theme.Icons Gold and Gems ids. | Filled | Filled (the same ids; nothing is gated) | Filled |
| MatchHud.Hotbar.Slot2.Icon to Slot9.Icon (8) | MatchHud.luau:169 `UIKit.SetIcon(icon, "Item_"..s.Id or "")`. The ScreenGui is saved with Enabled=false. Only onModeChanged enables it (:607), and it calls renderHotbar (:620) in the same thread. An empty slot gets key "", which hides the icon (UIKit.luau:473). | A v5 cell or Icons row, plus Icon3D.Mount (:171). | Icons row or v3 cell. The 16 block keys have no v3 cell, so the icon hides and the Swatch shows the item's Color (:178). This is the documented fallback (IconRects.luau:20-21). | Filled, or a deliberate colour swatch |
| ItemShop.Templates.TabTemplate.Icon (1) | Never set. renderTabs (ItemShop.luau:81-87) clones the tab and sets its Label, its state and the tab's Visible, but never the Icon. Saved with Visible=false and IconKey "". Tabs are text only. | Hidden | Hidden | Deliberately hidden |

The 16 block keys are Grass, Dirt, Stone, Sand, Gravel, Snow, Planks, Brick, Quartz, Leaves, Log, Bed, Chest, Bedrock, TNT and Barrier.

How the shared filler behaves (UIKit.luau:405-474, SetIcon): it shows a Theme.Icons row, else an atlas cell, else a text mark from Theme.IconMarks. If none of those exists, it sets the label to Visible=false. So it never leaves an empty image showing. I resolved every key these slots can receive in Edit: Studio uses v3 rects plus V4Only on atlas v5; live uses v3 rects with no V4Only. Only the 16 block items hide their icon, and only in live. The places that use them (the hotbar at MatchHud.luau:178 and the ItemShop cells at ItemShop.luau:126-131) show a coloured swatch instead.

FINDINGS: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: The class strip's saved pre-render shows two empty kit slots and the wrong first kit item
Location: StarterGui.HubHud.ClassStrip.KitSlot1.Icon, KitSlot2.Icon, KitSlot3.Icon, and KitSlot1.Count / KitSlot2.Count (instance properties, no script)
Expected: the saved HUD matches what renderHud draws for the default class (Profile.DefaultClass "Brawler", Kit {WoodSword, Steak, Wool}, 2 Steak).
Actual: KitSlot1.Icon holds the Item_Steak cell with Count "2". KitSlot2.Icon and KitSlot3.Icon are Image "" on opaque slot frames (KitSlot frames have BackgroundTransparency 0).
When the player sees it: between HubHud being cloned into PlayerGui at the first spawn and MetaUI's first renderHud (MetaUI.luau:1866), in both builds. That gap exists only if the client controllers are still loading when the character spawns. I could not confirm it ever reaches the screen. To check: start a play session and read `PlayerGui.HubHud.ClassStrip.KitSlot2.Icon.Image` on the Client in the first frame after spawn, or take a capture at spawn.
Impact: for a moment at join, the strip shows a Steak icon with "2" and two blank squares, then jumps to WoodSword, Steak 2 and Wool. Cosmetic only; it never persists.
Fix: ui-designer, or the Game Master as a property fix — save Brawler's kit with the v3 atlas id that KitSlot1.Icon and Hotbar.Slot1.Icon already use. UIKit.bindSaved moves it to the v5 atlas in Studio (UIKit.luau:2071-2077). Run this through execute_luau (Edit):
```lua
local strip = game.StarterGui.HubHud.ClassStrip
local ATLAS_V3 = "rbxassetid://77323326422392"
local cells = {
	{ key = "Item_WoodSword", rect = Vector2.new(832, 64), count = "" },
	{ key = "Item_Steak", rect = Vector2.new(768, 64), count = "2" },
	{ key = "Item_Wool", rect = Vector2.new(960, 64), count = "" },
}
for i, cell in cells do
	local slot = strip:FindFirstChild("KitSlot" .. i)
	local icon = slot and slot:FindFirstChild("Icon")
	if not (icon and icon:IsA("ImageLabel")) then
		return "MISSING HubHud.ClassStrip.KitSlot" .. i .. ".Icon"
	end
	icon.Image = ATLAS_V3
	icon.ImageRectOffset = cell.rect
	icon.ImageRectSize = Vector2.new(64, 64)
	icon.ResampleMode = Enum.ResamplerMode.Pixelated
	icon:SetAttribute("IconKey", cell.key)
	local count = slot:FindFirstChild("Count")
	if count and count:IsA("TextLabel") then
		count.Text = cell.count
	end
end
return "ok"
```

KID SAFETY:
- Paid grants: only in ProcessReceipt (ServerScriptService.Server.Services.ReceiptService:74). Its comment at line 12 says nothing runs on PromptProductPurchaseFinished. PassService:225/294 connects PromptGamePassPurchaseFinished on the server and re-checks ownership; it is not a client grant.
- ProcessReceipt count: 1, at ReceiptService:74.
- PolicyService: the crate path is gated at CrateService.luau:125 (`PolicyGate.CanBuyRandomItem`). PolicyGate:40 grants only on an explicit `== false`. I did not re-audit the rest of the gate this run.
- Free text between players: there is no TextBox anywhere in the place.
- Client-supplied amount, reward, position or outcome: not in scope. This audit adds no remote.

VERIFIED CORRECT:
- Security: not in scope. The only remotes on these paths are Locker_Equip, Shop_Purchase and Index_MarkSeen; they are unchanged and I did not re-judge them.
- Data: StatsService.onPlayerAdded publishes EquippedClass from defaultProfile before loadLoop (:953), so renderHud always has a class row and the kit slots fill on its first run.
- Memory and lifecycle: grid clears go through Icon3D.ReleaseTree (MetaUI clearGrid, ItemShop setOpen gone). Fly and sparkle pools hide on ClearPool.
- Cross-system: the Theme.Art chest rows exist for both crate rows (Wood, Gem). The currency icon keys (Gold, Gems) are Theme.Icons rows that do not depend on the switches. All 37 Items, 8 classes and 59 cosmetics resolve. The 16 block items fall back to a swatch in live by design.
- Conventions: do not delete the hidden Icon children of WearButton, NiceButton or TabTemplate. UIKit's layoutPriceLabel (UIKit.luau:2334) uses an Icon child's presence to recognise a kit price button.
- Not confirmed:
  - Whether the boot pre-render in #1 is ever on screen (see the step in #1).
  - The live (Polish off) paths are proven by static reading and the live key table only. Theme's switches key on RunService:IsStudio(), so no Studio play session can run them.
  - Asset fetch at runtime (UIKit.watchIcon falls back to v3, a text mark or a swatch on failure).

WAITING ON AIDEN:
- None

FIX ORDER: #1, on the next UI touch.

VERDICT: PASS
