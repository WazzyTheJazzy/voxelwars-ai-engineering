# Drop 3: the Drop 2 world inventory and the Country sounds

Game Master, 2026-10-13, before the world-builder's stage A (architecture-v2-drop3 E.1).

## The Drop 2 world inventory (the swap's undo ground truth)

- **Tool:** `world/d3-01-inventory.luau` (Edit, read-only).
  - It records every instance under `Workspace.Map`: path, class, pivot (PVInstances), size (BaseParts), tags and attributes.
  - It also records Lighting, the Atmosphere, the Terrain cell count and ServerStorage's top level.
  - The MCP cuts a result at 100,000 characters, so the tool returns pages of at most 90,000 and pads each one to 95,000 with trailing spaces. The padding keeps every page over the inline limit, so each lands in a saved file.
- **Joining and comparing:** `tools/d3-inventory.mjs` does both.
  - `assemble` checks every page is present once, the count against `meta.mapCount`, and unique paths.
  - `compare` lists missing, extra and changed instances (class, pivot within 0.001 studs and 1e-4 rotation, size, tags, attributes) plus the Lighting, Atmosphere and Terrain differences. It exits 0 only when they are equal.
  - It was tested both ways: a self-compare gives EQUAL, and a mutated copy reports the moved pivot, the dropped tag, the missing entry and the extra one.
- **Baseline:** `world/d3-drop2-inventory.json`, taken 2026-10-14T03:36Z (Studio at live v173, Layout attribute absent).
  - 3,327 instances across 4 pages; Terrain 0 cells.
  - Atmosphere Density 0.28, Offset 0.1, Haze 1.2, Glare 0.15; FogStart 300, FogEnd 900; ClockTime 16.5.
  - ServerStorage holds only Templates, and no instance under it carries a tag.
  - The only repeated sibling names are the six BodyPartDescriptions inside each NPC's HumanoidDescription (they get `#k`), so every path that moves is unique.
- **Round trip (the session rule, decision 5):** after `d3-90 undo`, run the inventory again and `compare` it with this baseline. EQUAL is the pass.

## The Country sounds (E.1)

Picked only from Roblox's licensed partner libraries (Pro Sound Effects, APM Music). Each one returned
`AssetFetchStatus.Success` from `ContentProvider:PreloadAsync` (Edit, 2026-10-13). Nobody has listened; Aiden's
release review is the first ear. The volumes and slice lengths are the blueprint's (C3).

| Key | Pick | Asset id | Length | Row (blueprint C3) |
|---|---|---|---|---|
| CountryQuack | Quack Duck (APM Music) | 1845012569 | short | volume 0.2, regionEnd 0.8 |
| CountryRustle | Leaves Rustle Wind Blowing Through Trees 1 (SFX), Pro Sound Effects | 9116258071 | 75.8 s | volume 0.2, regionEnd 2.5 (a slice) |
| CountryGust | Desert Wind Whistley Light Gusts 1 (SFX), Pro Sound Effects | 9114057104 | 37.4 s | volume 0.12, regionEnd 3 (a slice) |
| CountryCreak | Wood Door Creak Squeak 2 (SFX), Pro Sound Effects | 9120839010 | 2.0 s | volume 0.18, regionEnd 1.5 |

Left out (blueprint C3: "A key with no verified licensed take is left out, and CountrysideLife skips it silently"):
- **CountryMoo:** the licensed libraries have no gentle moo. The only bovine takes are "Bull Bellows, Emitting Anxious Cries, Slowed", which is not cosy. The cows still graze; they are just quiet.
- **CountryPutter:** there is no tractor or small-engine idle in the licensed libraries (only race cars, highway traffic and trucks). The tractor still laps its field, silently.

`content/assets.json` gains 1845012569 and 9120839010 for Foreman C3. 9116258071 and 9114057104 were already
allow-listed from Drop 1's ambience candidates (AmbientWind, never wired).
