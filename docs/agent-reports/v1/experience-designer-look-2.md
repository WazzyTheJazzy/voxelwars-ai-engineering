=== EXPERIENCE REPORT ===
Run: voxelwars v1, fidelity build 1, look pass 2 (one-shot game in T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars")
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-look-2.md
Architecture: T-Interactive/games/voxelwars/architecture-fidelity.md (rev 2 over rev 1)
Mode: look

SUMMARY: The character is right: it reads as a Minecraft character at first glance, and the hub layout holds.
Four things still hurt. No studs are visible anywhere, the Bed Wars keeper is two plastic boxes, the low sun
overexposes every face turned toward it, and gold and gem numbers are still coloured instead of white.
One play session, 1651x877, stopped afterwards; Studio is back in Edit. Nothing was saved or published.

ANSWERS:

A. Studs: no. A player cannot tell the blocks are studded.
- I saw none at 3, 5 or 15+ studs, on tops or sides, on wool, grass or stone, in the arena or the hub (shots 05, 06, 06b, 11).
  I could not reproduce the side rings from the earlier close-up.
- Colour layer: it is weaker than the art's own noise. Its strongest term is +3.5% on a 1-px rim. Measured on the
  512 art, wool's ring and cap luminance are 215.3 and 215.6, while pixel noise is a standard deviation of 15-19 out of 255.
- Normal map: more strength is not the lever.
  - The stud bevel is 6 px at 512, about 0.035 studs wide, so it is under 2 screen pixels at 15 studs.
  - I swapped wool's normal for Cobble's strong one, client-side in this session. The picture moved about 1 level
    in 255 (mean 0.66-1.13). Clearing it moved the side faces 0.0.
  - I cannot prove from that whether wool's own normal renders at all (the clear may not have taken). Either way, it is not visible.
- Change: put the studs in the colour map (issue #1 has the numbers). Leave RELIEF alone and do not re-upload normals.
- Simulated result (numpy box downsample of the real art, not in-engine):
  - 125 px per block (15 studs, desktop): rings read clearly.
  - 56 px per block (15 studs, phone): a regular bumpy pattern.
  - 28 px per block (30 studs, phone): gone, which is acceptable.
  Sheet: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\scratchpad\stud_strength_sim.png

B. Bed Wars keeper: yes, that is what players see (shot 07). ShopService.CreateKiosk builds a 2.6x5.2x1.6 green box and
a 2x2x2 peach box, both SmoothPlastic, with no face or limbs. It stands next to every player's spawn, beside
properly textured characters. It has to become a CharacterRig with a look (issue #2).

C. Character: yes, it reads as the Minecraft character Aiden asked for.
- The Classic mannequin is unmistakable (shot 11). Faces sit on the front, and I saw no seams or wrong faces. Bots vary well by tone, hair and eyes (shot 08).
- The dark look in captures is not the default. Aiden's Studio profile is saved as Skin_Deep, Hair_ShortBlack, Eyes_Green from earlier test clicks (issue #5).
- The black rectangle is the hair art. Hair_ShortBlack's side cells drop to row 10 of 16 at the back edge. That is right
  for the style, but a hat's brim hides the rest, so only a floating wedge is left (shots 03, 03b, issue #9).
- Hat placement is good.

D. Lighting: yes, there is a problem, mostly on the sun side rather than the shade side.
- The sun is 11.8 degrees up at Brightness 2.4, so vertical faces turned toward it are hammered:

  | True colour | Sun side | Shade side |
  |---|---|---|
  | Skin_Deep #5E3B26 | #DA9A5C (peach) | #551E05 |
  | Shirt #00A8A8 | #97D8B1 (mint) | #008E7F |

  Red wool goes salmon (shot 06b). The same character looks like two different characters as you walk around it (shots 08 vs 08b).
- The very dark shaded side is mostly Skin_Deep, not the light. Classic and Skin_Brown read fine in shade.
- The hub stall is orange on orange (shot 02). Lamps and the portal blow out to flat colour (shot 01).
- I trialled new values client-side for one session (issue #3). Sun-side skin came to #86451E and the sleeve to #43CAB2,
  so the character holds its colours (shots 09, 10). I only saw that trial in the arena.

E. UI: nothing is blurry. Icons, hearts, hotbar and scoreboard are crisp.
Gold and gem numbers are not what Aiden asked for: gold is #F5C033 and gems #2FCF72, not white. A 2-px stroke on small pixel glyphs
closes them up, and "3,285" reads like "3,2B5" in a 2x crop (issue #4).

PUNCH LIST:

Must fix before publish (ranked by what a player notices first):

#1 [HIGH]: No studs visible on any block, and blocks merge into slabs
Location: tools/textures/make_textures.py (constants and colour_v2); all VW_* ColorMaps plus GrassTop and TNTTop; shots 05, 06, 06b
Expected: studs on the pixel art that read from the normal camera, tops first (Aiden's request).   Actual: none visible; nine wool blocks read as one flat slab with no seams.
Impact: Aiden's stud request looks undelivered, and walls and floors still look flat.
Fix: experience-designer, then Game Master uploads — change the colour art only:
  - STUD_COLOR_STRENGTH 0.35 to 1.0; GRASSTOP_STUD_STRENGTH 0.5 to 1.0.
  - colour_v2 factor: f = 1 + strength * (0.42 rim - 0.34 occ + 0.07 cap) (now 0.10 / 0.08 / 0.04).
  - Rim band 1 px to 14 px inside the stud edge; occlusion band about 8 px to 18 px outside it.
  - New block seam: -0.22 fading across the outer 8 px of every face.
  - Art noise x0.7 around its mean for Wool, Bed, Grass, GrassTop and Leaves.
  - Light art (Wool, Bed, Snow, Quartz) has no headroom for a light rim, so add a full dark ring of -0.22 at the stud edge.
  - Keep the 2x2 grid and 512 size, so memory does not change. Do not re-export normals.
  - Upload Wool and GrassTop first and check them in Studio, then the other 21.

#2 [HIGH]: The Bed Wars keeper is two boxes
Location: ServerScriptService.Server.Services.ShopService, CreateKiosk; shot 07
Expected: a character like the hub keepers.   Actual: green box, peach box, floating "PRESS E".
Impact: the first thing beside a player's spawn looks like an unfinished placeholder.
Fix: luau-scripter — replace Body and Head using the path in LobbyService.spawnNpcs:
  - BotService.CloneRig(), then CharacterRig.ApplyLook(rig, Config.Meta.Character.NpcLooks.Shop, nil).
  - AnimIdle = the same HUB.KeeperIdleClip row, then BotService.StandRig(rig, ground, facing), facing the island centre.
  - Keep Model name Shopkeeper, ShopPrompt on the root and ShopTag on Head.
  - Change ShopLabel to "ITEM SHOP" only: "PRESS E" is wrong on phones, and the ProximityPrompt already shows the right input.

#3 [HIGH]: The low sun overexposes sun-facing faces
Location: ReplicatedStorage.Shared.MetaConfig, Meta.Hub.LightPresets.GoldenHour (hub and arenas share it); shots 06b, 08b vs 09, 10
Expected: a colour stays in its family as you walk around it.   Actual: peach and mint on the sun side, as in answer D.
Impact: Aiden named cheap lighting, and this is the part players see move.
Fix: luau-scripter — set these rows:
  - ClockTime 17.2 to 16.2 (elevation 26.4 degrees)
  - Brightness 2.4 to 1.6
  - ExposureCompensation 0.15 to 0
  - Ambient #4A3A2C to #6E645C
  - OutdoorAmbient #9C7E62 to #AA9E91
  - EnvironmentDiffuseScale 0.55 to 0.8
  Then re-capture hub shots 01 and 02: the trial was only seen in the arena. Grass came out a little brighter, so judge it there.

#4 [HIGH]: Gold and gem numbers are not white with a black outline
Location: StarterGui.HubHud.Wallet.Gold.Amount, Wallet.Gems.Amount, LockerPanel TitleBar.WalletPills; MatchHud Iron/Gold/Emerald/Diamond Count (colours from Hotbar.luau's currency rows; bounds 9x16)
Expected: white text, black outline (Aiden's earlier fix).   Actual: coloured text with a stroke that clogs the glyphs. At 844x390 (arithmetic) the wallet clamps to 300x44, leaving Gold.Amount about 52 px for "51,493g", which needs about 54 px at its 14 pt minimum.
Impact: Aiden already rejected this, and a six-digit balance will not fit on a phone.
Fix: experience-designer — TextColor3 #FFFFFF on both Amount labels and the wallet pills, and give Gold more width from the "+" block. The icons keep the colour.
luau-scripter — MatchHud Count labels white and one size up; drop the "g" suffix in MetaUI's Wallet.Gold.Amount text, since the coin already says it.

#5 [MEDIUM]: Aiden's profile holds test picks (fix before his next look, not a player bug)
Location: Partydude896 Cos_Skin=Skin_Deep, Cos_Hair=Hair_ShortBlack, Cos_Eyes=Eyes_Green
Expected: Classic defaults until he picks.   Actual: test clicks persisted, so he will judge the darkest skin as the default.
Impact: wrong first impression of the character he asked for.
Fix: luau-scripter — reset the three to Skin_Default, Hair_Default, Eyes_Default in the test profile, and check whether the same save reaches the published game.

Nice to have:

#6 [MEDIUM]: The hub shop keeper is hidden
Location: Workspace.Map.ShopStall CounterGoods_1-6 (top at y 207), AwningA/B (x 35-42, y about 209), Npc_Maple; shots 02, 02b
Expected: a person behind the counter.   Actual: at eye height only the top of her head shows behind a cube; from a raised camera the awning hides the stall.
Impact: the stall looks unstaffed.
Fix: world-builder — remove the two goods nearest z -14, make the rest 0.8 studs tall, and pull the awning's front edge from x 35 to about x 39. Check UpgradesStall for the same problem.

#7 [MEDIUM]: Flat plastic props among textured blocks
Location: ShopStall CounterGoods_* and hub Pumpkin_*, PatchPumpkin_*, PumpkinRidge* (read: SmoothPlastic, no variant); the SpawnPad slab (by eye); shots 02, 03
Expected: props at the blocks' level of detail.   Actual: plain coloured cubes.
Impact: this is the "props low-detail" Aiden named, close to spawn.
Fix: world-builder — replace goods with the ItemSkins item meshes on the counter; give pumpkins and the pad a block variant.

#8 [MEDIUM]: Locker chips shout
Location: LockerPanel.Body.HeadSections chip labels; UI.SnapPixelText; shot 04
Expected: 16 px (my spec).   Actual: 40 px at runtime, because the snap picks the largest size that fits; "Skin" is 88 px in a 92 px chip, louder than the panel title.
Impact: the panel's hierarchy is upside down.
Fix: luau-scripter — skip SnapPixelText on these four labels, or honour a PixelTextMax attribute set to 16.

#9 [MEDIUM]: Hair wedge under a hat
Location: client hair overlay on Head Left and Right faces (cells 0 and 1 of the hair strip); shots 03, 03b
Expected: no hair fragment below a brim.   Actual: a floating black patch at the back of the side face.
Impact: reads as a stain on the head.
Fix: luau-scripter — when the rig has Cosmetic_Head, do not apply the hair overlay on Left and Right; keep Back and Front.

#10 [LOW]: Lamps and portal blow out to flat colour
Location: hub lamp posts, ShopLantern, ArenaPortal; shots 01, 02
Expected: some surface detail.   Actual: flat yellow and pink.
Impact: small; it adds to the cheap-light feel.
Fix: world-builder — recheck after #3; if still flat, darken the Neon colours about 25%.

#11 [LOW]: Name tag title is grey on sky
Location: Head.NameTag.TitleLabel #B8B8B8; shots 03, 08
Expected: readable.   Actual: faint.
Impact: small.
Fix: luau-scripter — white text, same outline.

#12 [LOW]: The sword reads black from the front
Location: HeldItem; shot 08 vs 08b
Expected: wood-coloured.   Actual: from the front you see dark edge pixels; from the side it looks great.
Impact: small; the side view is good.
Fix: experience-designer — only if Aiden mentions it: lighten the edge pixels in the item texture.

Looks good, leave alone:
- Classic character and bot variety.
- Hub layout with the portal as the focus (shot 01).
- Hotbar, hearts and scoreboard (shot 08).
- Locker skin cards and preview (shot 04).
- Distant islands against the sky (shot 05).
- The held sword from the side (shot 08b).

Not judged: motion and animation (stills only), sound, and a real phone viewport (arithmetic only). Studio ran at Automatic quality; Lighting.Technology cannot be read.

Shots, in order:
- 01 Hub from spawn: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793644828643-dvatns.jpg
- 02 Shop stall, eye height: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793644839626-wp29k8.jpg
- 02b Shop stall, raised camera: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645407352-h8cagz.jpg
- 03 Character, front three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793644858298-qra5oy.jpg
- 03b Head side, hair wedge: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793644877907-ss5vov.jpg
- 04 Locker, Head tab, Skin chip: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793644945886-wikso9.jpg
- 05 Arena from team island: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645020927-im43nu.jpg
- 06 Wool at about 5 studs, tops and sides: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645053333-yuhnc0.jpg
- 06b Wool at 3 studs, full sun: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645235604-b2pqxd.jpg
- 07 Arena keeper: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645115552-y0v5ek.jpg
- 08 Bot and player, shade side: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645138357-ipk200.jpg
- 08b Player, sun side, sword: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645200557-54eqt3.jpg
- 09 Lighting trial, sun side: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645327785-ss9w8a.jpg
- 10 Lighting trial, shade side: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645347127-6xcw0z.jpg
- 11 Classic mannequins: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645399969-3wyr2c.jpg
- Normal-map test, wool normal cleared: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645268297-x32fb3.jpg
- Normal-map test, Cobble normal on wool: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793645281676-vg2v9x.jpg
- Wallet crop, 2x: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\scratchpad\crop_wallet_x2.png

SPEC: none

PRINCIPLES CHECK:
- 1 World first: RISK — the arena keeper is a slab and the hub keeper is hidden, so stalls do not read as staffed.
- 2 Show, don't tell: RISK — studs and counter goods do not show what they should; look cards and icons do.
- 3 Every action answers back: RISK — not exercised; this pass was stills only.
- 4 One clear goal: PASS — the goal chip "LV 2 reward · 162 / 200 XP" is clear in the hub.
- 5 The fair is alive: RISK — bots look alive in the arena, but the arena keeper does not, and the hub keeper cannot be seen.
- 6 Players' words: PASS — no engine words seen; "Test prices" is a known placeholder under PLAY.
- 7 Phone first: RISK — not run at phone size; the wallet is about 2 px short at 844x390 by arithmetic, and "PRESS E" is wrong on touch.
- 8 Calm, kind and honest: PASS — looks are free and no pressure timers were seen beside a purchase.
- 9 Test hooks never shape the UI: PASS — the Names I used are stable and no test text is on screen.

HANDOFF:
- none (look): 0 elements, 0 moments, 0 open questions; fixes are in PUNCH LIST.
- Shopkeeper <- ShopService.CreateKiosk : CharacterRig with NpcLooks.Shop, keeps ShopPrompt and ShopTag | motion idle clip HUB.KeeperIdleClip | sound none new | fx none
- GoldenHour preset <- MetaConfig rows : values in #3, applies in hub and arenas | motion none | sound none | fx none
- Wallet.Gold.Amount, Wallet.Gems.Amount <- HubGold, Gems : white text, black outline | motion none new | sound none new | fx none

ISSUES:
- Already filed, not repeated: stray Workspace.Simulator Icon Pack (roblox-playtester-fidelity.md issue #1).
- #13 [LOW]: Two asset ids log "Asset content representation is being generated" 9 times each at play start
Location: rbxassetid://125041659714164 and rbxassetid://83171080739238 (console)
Expected: no asset errors.   Actual: not found on any mesh, decal, image or sound I scanned in Edit, nor in the game's json or luau files.
Impact: unknown; probably still processing.
Fix: luau-scripter — check again in a fresh session; find the source if they persist.

WAITING ON AIDEN:
- None

READY FOR REVIEW
