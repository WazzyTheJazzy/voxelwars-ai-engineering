=== GAME MASTER STEP 0 (cycle 12 Charts, Build Order "Charts (cycle 12)" step 0) ===
2026-09-29, Studio c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST).

0a Glyph capture: DONE 2026-09-29 after Aiden turned his monitor back on ("I turned my screen back on"; waiting #28 resolved without a Studio restart). The first attempt had failed: PrintWindow returned a stale frame and the MCP screen_capture timed out, because the monitor was off and Studio does not paint while it is off. c12-glyph-check.png in this folder is now the real capture of the CoreGui test labels (GM_GlyphTest). Every candidate renders as a glyph, not a box: 🗺 (U+1F5FA, plain), 🗺️, 📜, ⛏ (U+26CF, plain), ⛏️, 🏝, 🧰, 🟡 and ❌. ✖ renders dark. The built choices, 🗺 and ⛏ (both plain, no VS16), are confirmed; no swap is needed. GM_GlyphTest was removed from CoreGui afterwards.

1f World captures (deferred by the world-builder's report): DONE 2026-09-29.
- c12-world-harbor-chartboard.png: Edit camera at (-8,16,238) looking at (10,8,222). The ChartBoard's Board faces -X (LookVector -1,0,0) at (9.75,7.75,222), on the pier's east edge next to the lamp. The front shows the parchment canvas with both red pins and the slate roof. ChartGui (Face Front) has IsleLabel and ChestLabel, both empty in Edit (the server writes them at runtime), plus the ChartPrompt.
- c12-world-isle-digspots.png: Edit camera at (-380,26,-690) looking at (-380,6.75,-720). All four sand mounds sit on the isle grass (Dig1 -389/-717, Dig2 -371/-717, Dig3 -399/-723, Dig4 -361/-723). They are identical, with no mark, and none floats or sinks.
- The Studio layout now docks an Asset Manager panel under the viewport, so the lower part of each capture shows that panel. The viewport frame is complete.

0b Voxel kit: done.
- src/hold-fast/DigSpot.mjs written verbatim from the architecture (asset #31). `node src/hold-fast/DigSpot.mjs`: "DigSpot: 108 voxels → 7 parts, 4 × 1.5 × 4 studs".
- check-specs.mjs: the DigSpot check inserted directly after the ChartBoard check (line 149, after GHOST at :84, before the summary). `node src/hold-fast/check-specs.mjs`: 144/144 ok, including "DigSpot parts", "DigSpot.DigSpot bounds x -2..2, y 0..1.5, z -2..2", "keys ⊆ Aa" and "props {CanCollide:false, CanQuery:false, CanTouch:false}".
- hold-fast-assets.md: header "the 31 voxel assets (30 added 2026-09-25; #31 DigSpot, 2026-09-28)", "(144 checks)", row #31 in table A, row #15's placement and last cell.
- ChartBoard.mjs header comment: "cycle 12 Charts; ChartGui written by the server only" (comment only; ChartBoard.json not regenerated).

0c VoxelKit installed in ServerStorage: VoxelBuilder (7312 B, djb2 3620617359 = the repo file's 7536 B with CRLF normalised to LF), ChartBoard (2246 B, djb2 945328581) and DigSpot (1212 B, djb2 2950951627), both equal to the repo JSON.

Roblox status: the "Studio publish issues" incident is RESOLVED (19:18 PDT, "You may need to restart your Studio client"). No Team Create version since v133 (7:53 PM); the VoxelKit install is the first change since, so the next autosave doubles as the save test.
