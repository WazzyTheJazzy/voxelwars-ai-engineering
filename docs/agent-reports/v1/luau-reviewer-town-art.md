=== REVIEW REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 6 review
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-town-art.md (filed by the Game Master from the agent's final message, verbatim)
Architecture: T-Interactive/games/voxelwars/architecture-town.md (sections 2, 6, 7 C43 row, 8)
Task: review the two new World.Glow.Lights rows (Chandelier_Iron_Pane, Sconce_Candle_Pane) in ReplicatedStorage.Shared.MetaConfig against HubLighting, WorldProbe, C43, C117, InteriorFade and MatchCamera
Scope: FOCUSED. The change set is 1 file, 2 added lines. A git diff of the mirror from 60b3e2b2 (my last PASS) to HEAD touches only MetaConfig 1659-1660.
- Read in Studio (Edit):
  - MetaConfig 1630-1724 (the whole Glow block and its neighbours) and 1950-1990 (Layout, Source and ShadowLights);
  - HubLighting in full (508 lines, matches the manifest);
  - WorldProbe 1-470 and 720-800 (lightMark, fxMark, wobbleMark);
  - MetaHarness 160-200 and 2040-2200 (the C43 constants and the whole CHECKS.C43);
  - RewardFx 1-50 (IsLowEnd);
  - InteriorFade 1-125.
- Read in the fresh mirror (22:18:37Z): WorldProbe sourcesMark (472-570), run (1342-1380), frameCost (812-830); MatchCamera's pop raycast (85-100).
- 12 integration points checked:
  - HubLighting's row lookup, low-end gate, wobble step and Base reset;
  - RewardFx.IsLowEnd;
  - WorldProbe lightMark, its Glow census, wobbleMark, fxMark and sourcesMark;
  - C43 (d);
  - InteriorFade's folders;
  - MatchCamera's raycast;
  - HubDress (no light writes);
  - the harnesses' LowEnd expectations (none).
- Out of scope: code unchanged since luau-reviewer-town-recheck.md.
Completeness: the cited MetaConfig lines and HubLighting were read in Studio Edit and match the committed mirror. Near the end of my review a play session started, not by me (another agent's checks). My last Edit chunk, a djb2 comparison of the eight scripts I read against the manifest, was refused ("Edit datamodel is not available in Play mode"). It changed nothing. Every line I cite is identical in Studio (read before the session started) and in the mirror.
Play session: running per get_studio_state at the end (Client and Server, Client focused), not started by me. All my execute_luau calls were Edit and read-only, made before it started.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (2026-11-06T22:18:37Z, 121 scripts; remote-audit, exploit-lint, content-lint, schema-guard, selene, stylua all 0)

QUESTIONS FROM THE TASK:
1. The rows are correct for HubLighting.
   - Types: two booleans per row, the shape of the cast at MetaConfig:1661 and of HubLighting's GlowRow (:51).
   - Keys: the key is the light's parent mesh name, which is what onMapDescendant looks up (HubLighting:315-322: a PointLight named Glow whose Parent.Name is a row).
   - MapTown census (Edit):
     - 13 Glow lights under Chandelier_Iron_Pane: Range 24, Brightness 1.4, #FFD9A0, Shadows true on exactly the 6 Chandelier_1 (one per building);
     - 22 under Sconce_Candle_Pane: Range 10, Brightness 1.0, Shadows 0;
     - every one filed Enabled false;
     - all 35 models sit under Building.Interior; their 70 parts are CastShadow, CanQuery and CanCollide false.
   - Low-end path: glowOn (HubLighting:259-261) keeps only LowEnd rows lit. The town's low-end set grows from 5 lights to 18: 13 chandeliers, 4 braziers and the hearth. Wobble is off there: stepWobble returns at :283, and settleGlow resets Brightness to Base at :269-272.
   - Wobble cost: 43 lights in MapTown now have a Wobble row (8 before). Counted within Wobble.Range (120) from MapTown positions:
     - 40 from the plaza (33 of them new);
     - 28 from the spawn terrace, 27 from the portal, 22 at the Shop door, 23 inside the Forge;
     - at most 41 anywhere on a 10-stud grid, at (-10, 212, 20).
   - What that costs: each step (15 a second) loops the 71 glows and does at most 41 × (one Magnitude, two sin) plus at most 41 Brightness writes. That is about 615 writes a second, tens of microseconds per step. It is bounded by the map, so no change is needed.
   - Flicker: ±8% at 1.5 and 0.9 Hz, under wobbleMark's 3-peaks-a-second rule.
   - Design: Wobble on both rows follows the designers' handoff ("fx CandleGlow wobble" for Chandelier_Iron and Sconce_Candle: experience-designer-town-style.md:204-205, town-kit-2.md:246-247). World-builder's suggested Wobble = false for chandeliers was the outlier.
2. A shadowed PointLight on the low-end path is acceptable. HubLighting should NOT drop Shadows there. No replacement code.
   - The low-end path is not "a phone". RewardFx.IsLowEnd (RewardFx:36-44) is true only when the player saved a graphics level at or under Theme.Fx.LowQualityLevel (3). Automatic, which most phones run, counts as not low-end. A Shadows override would therefore never reach the Automatic phones that actually pay for shadows. It would only reach players who chose levels 1-3, where Roblox already scales lighting down (engine behaviour, not measured in this place).
   - Ownership: HubLighting owns Enabled, plus Brightness on Wobble rows. Shadows is world-builder's filing, and C43 audits it on the server (MetaHarness:2131-2169). A client write would be a second, unseen owner. C43 would keep reporting 6 shadowed while a low-end client draws 0, and WorldProbe's lightMark has no Shadows rule to hold the client's value.
   - The low-end cost is already bounded: 18 lights, 1 shadowed per building, Range 24 in 38 × 44 rooms, and no Brightness writes.
   - If a device measurement ever says otherwise, change the filing (Shadows false on Chandelier_1 in MapTown; C43's cap is "at most 2", so it still passes), not HubLighting.
3. The rows break nothing in C43, C117 or the Glow checks.
   - C43 (d) reads light.Shadows by parent-name prefix. It never reads Glow.Lights or Enabled.
     - "Chandelier_Iron_Pane" starts with Layout.ShadowLights.Prefix "Chandelier", so the 6 shadowed chandeliers count as 1 per building against PerBuilding 2.
     - Sconce lights miss the prefix, and their Shadows false equals isLamp false, so they pass.
   - C117:
     - Sources (sourcesMark) counts Fire attachments, fog, fireflies and banners. The new meshes carry no Attachment, ParticleEmitter or Sound (census).
     - fxMark reads no lights.
     - wobbleMark now often watches a chandelier or sconce as the nearest Wobble light. Its rules hold for any Wobble row: under 3 peaks a second, within Share, at least one write.
   - Glow checks:
     - lightMark's Enabled and Brightness rules (WorldProbe:189-211) are per row.
     - Its census (:219-257) now finds a row for every kit pane in MapTown, which closes the "no Glow.Lights row" gap the Game Master named.
     - C116Server reads only the server's Lighting.
     - No harness asserts low-end counts (no LowEnd in ServerStorage).
   - InteriorFade fades only Walls, Ceiling and Upper; "Interior and Collision never fade" (:16, :91-93). MatchCamera's pop raycast has RespectCanCollide true (:87), and the new meshes are non-colliding and CanQuery false. So neither module sees them.
4. Found in passing: LOW #1 and #2 below. Carried items (not re-filed):
   - From luau-reviewer-town-recheck.md, LOW #1-#4 are still open. #2 is still present in Studio: MetaHarness:182-184 still reads `then TOWN_WORLD.Layout.ShadowLights`.
   - The Forge has 12 Glow lights against section 8's cap of 8 (Library, Locker, Shop and Vault are 8/8, Classes 9/10, town 71/120). It was already filed as world-builder-town-art.md #4 with the architect as owner, and these rows now turn those lights on.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Three code comments describe the old Glow set and call the low-end path "a phone"
Location:
- StarterPlayer.StarterPlayerScripts.Controllers.HubLighting:20-21
- StarterPlayer.StarterPlayerScripts.Controllers.WorldProbe:9-10
- ReplicatedStorage.Shared.MetaConfig:1659
(mirror: same paths, same lines)
Expected: the comments name the chandeliers and sconces as wobbling rows and MapTown as the town's census source, and describe the low-end path as a saved graphics level of 3 or lower.
Actual:
- HubLighting lists only the coals, the library's candles and the forge's embers as wobbling.
- WorldProbe says the census is read from MapV2.
- The new row says "so a phone's room is lit", but an Automatic phone is not on that path.
Impact: none at run time. A future check writer could census MapV2 in the town, and a designer could believe phones take the low-end path.
Fix: luau-scripter — apply the three exact-string edits at the next touch of each file.
Current code (HubLighting:20-21):
```lua
	match and Training, and on the low-end path only the rows with LowEnd. Rows with Wobble flicker (Glow.Wobble): the
	brazier's coals, the library's candles, the forge's embers.
```
Replacement code:
```lua
	match and Training, and on the low-end path only the rows with LowEnd. Rows with Wobble flicker (Glow.Wobble): the
	brazier's coals, the candles, the forge's embers, and the town rooms' chandeliers and wall sconces.
```
Current code (WorldProbe:9-10):
```lua
	                            Glow light is on or off as it should be; with glows ({ [parent name] = count }, read in
	                            Edit from MapV2) every kit Glow light is a Glow.Lights row's and HubLighting's: a "light" mark
```
Replacement code:
```lua
	                            Glow light is on or off as it should be; with glows ({ [parent name] = count }, read in
	                            Edit from the dressing's source: MapV2, or MapTown in the town) every kit Glow light is a
	                            Glow.Lights row's and HubLighting's: a "light" mark
```
Current code (MetaConfig:1659):
```lua
			Chandelier_Iron_Pane = { LowEnd = true, Wobble = true }, -- the town rooms' main light, so a phone's room is lit
```
Replacement code:
```lua
			Chandelier_Iron_Pane = { LowEnd = true, Wobble = true }, -- the town rooms' main light, still on at a low saved graphics level
```

#2 [LOW]: The UI contract's Glow paragraph predates the town rows
Location: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md:109
Expected: it lists the 8 rows, names the chandelier as a low-end light, and gives the town's count.
Actual: 6 pane names; "only Brazier_A_Coals and Forge_Hearth_Embers stay on"; "The 56 kit Glow lights".
Impact: none at run time. Designers and world-builder work from this contract.
Fix: Game Master (owns the contract text) — replace line 109 with:
```markdown
- **Glow lights:** a PointLight named `Glow` under `Building_Timber_A_Pane`, `Lantern_Post_A_Pane`, `Lantern_Hanging_A_Pane`, `Brazier_A_Coals`, `Candle_Cluster_Pane` (the library's candles), `Forge_Hearth_Embers` (the forge's light, at its coals), `Chandelier_Iron_Pane` (the town rooms' main light) or `Sconce_Candle_Pane` (the rooms' wall candles); the kit files them Enabled false, with their Range, Brightness and colour. `Controllers/HubLighting` is their one writer: on in the hub, the cutscene included, off in a match and Training; on the low-end path (a saved graphics level at or under `Theme.Fx.LowQualityLevel`) only `Brazier_A_Coals`, `Forge_Hearth_Embers` and `Chandelier_Iron_Pane` stay on, without their wobble. The coals, the candles, the forge's embers, the chandeliers and the sconces wobble (`World.Glow.Wobble`). The 56 kit Glow lights in the slice 5 hub (MapV2) and the 71 in the town (MapTown) are all rows of `World.Glow.Lights`. In the town only each building's `Chandelier_1` light casts shadows (C43, `Layout.ShadowLights`). The old map's own `Glow` lights are not touched.
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (fresh-mirror grep). This change touches no purchase code.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: gated at ServerScriptService.Server.Services.PolicyGate (GetPolicyInfoForPlayerAsync at :33), unchanged; the rows add no paid random item or trading.
- Free text between players: none; no TextBox in the place (mirror grep), and the rows add no text path.
- Client-supplied amount/reward/position/outcome: none; the change is two client-read config rows, with no remote, handler or FireServer.

VERIFIED CORRECT:
- Security: the change is client-only presentation data in a shared config module. No remote or handler changed, and no server state reads Glow.Lights. HubLighting's writes are this client's own copies.
- Data: no DataStore, profile or schema change.
- Memory and lifecycle:
  - The new rows add entries to HubLighting's existing glows table.
  - DescendantRemoving clears them (HubLighting:340-344).
  - No new connections.
  - settleGlow returns every non-wobbling light to its filed Brightness on a match, a pause or the low-end path.
- One writer: MapTown files all 35 lights Enabled false, and HubDress has no PointLight or Glow code. In play 75 Glow lights are on: HubLighting's 71 plus 4 kept old-map lights (PortalFace, the two CrateDisplay Glow parts, Forge.Coals), which have no row and stay as filed.
- Cross-system:
  - Row keys equal the kit pane names in MapTown and in ServerStorage.WorldKit (world/49_file_worldkit.luau:461, :481).
  - C43 town still holds: 6 shadowed lights, 1 per building, 0 others shadowed.
  - Layout.Source is "MapTown" (MetaConfig:1956), and ShadowLights is { Prefix = "Chandelier", PerBuilding = 2 } (:1983).
- Conventions: no new magic numbers; the values are booleans in the existing typed row table, and the comments are on the rows.
- Not confirmed:
  - The scripter's town evidence predates the art pass. luau-scripter-town-checks.md read "MapTown has 1 fire" for C117Sources; MapTown now holds 5 Fire attachments (4 Brazier_A, 1 Forge_Hearth). On the art-pass map, re-run:
    - C43 town;
    - C116Client "Light", with a glows census read from MapTown: Lantern_Post_A_Pane 16, Lantern_Hanging_A_Pane 12, Brazier_A_Coals 4, Candle_Cluster_Pane 3, Forge_Hearth_Embers 1, Chandelier_Iron_Pane 13, Sconce_Candle_Pane 22;
    - C117Sources and FogPick.
  - Render cost of 6 shadowed, wobbling chandeliers on an Automatic phone. Shadow maps hold depth, not brightness, so 15 Brightness writes a second should not redraw them, but Studio on a PC cannot prove it. Step: C118Client "Cost" inside the Shop on a phone; then the same with the 6 Chandelier_1 Glow lights' Shadows set false on the Client (test only); compare frameMs. File it only if the difference is material.
  - The engine's own local-shadow behaviour at saved levels 1-3 (point 2) is documented behaviour, not measured here.
  - Look: the Vault's chandeliers are now on during the chest cutscene (GoldenHour), and the Range 10 sconces on the front walls light about 7 studs of the street-side facade through 3-stud walls. Both are experience-designer's Gate H items.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. #1 and #2 are independent comment and doc edits for the next touch; neither blocks.

VERDICT: PASS

GAME MASTER NOTE (on filing): #2 applied 2026-11-06 (ui/CONTRACT-polish.md line 109, the reviewer's text); #1 logged as bug T67 for luau-scripter's next touch of the three files.
