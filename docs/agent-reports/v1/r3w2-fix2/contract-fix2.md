# VoxelWars Release 3 Waves 2 and 3: the cross-file contract

This contract is the only source of truth for every name that crosses a file in Waves 2 and 3. It sits on top of `design.md`, which is the brief. Where this contract decides something the brief left open, or changes it, section 10 says so and gives the reason. Section 11 records the decision on each builder's request and cross-owner issue.

- **ROOT:** `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2`.
- **BASE(path):** `r3w1\new\<path>` where Wave 1 changed the file, else the mirror `T-Interactive\games\voxelwars\src-mirror\<path>`. In Studio, BASE is Wave 1 applied with `Config.Gameplay.Enabled = true`. FallService and GameplayHarness are frozen (Wave 1's fix round still owns them), and so is every file not in the owner table (section 5).
- **Written:** `ROOT\new\ReplicatedStorage\Shared\Config.luau` and `ROOT\new\ReplicatedStorage\Shared\Net.luau`. Since fix round 1 also `ROOT\new\ReplicatedStorage\Shared\Blocks.luau`, `Items.luau` and `MetaConfig.luau`, display text only (section 2.7). All five are StyLua-clean and Selene-clean. Every Config row named below exists there with the type shown.
- **Fix round 1** (the Game Master's Workflow B2, after the completeness critic) changed this contract in sections 0, 2.3, 2.6, 2.7 (new), 3.2.1, 3.2.7, 3.2.8, 3.8, 3.9, 4, 5, 6, 6.1, 8, 9, 10 (decisions 17, 19-21) and 11 (11.3, new). Each change says so where it is made.
- **Fix round 2** (the Game Master's Workflow B3, after `reports\critic-fix1.md`) changed this contract in sections 0 (rules 0.1 and 0.9), 2.7, 3.1, 3.2.8, 3.9, 5, 6, 6.1 (with the new 6.1.1, the delta route), 8, 9, 10 (decision 22) and 11 (11.4, new). Each change says "fix round 2" where it is made. Round 1's contract is kept at `scratchpad\fix2-contract-work\contract.fix1.md`.
- **Use the names exactly.** Never invent a cross-file name. A builder who needs a new Config row asks for it through `configRequests`. A builder who finds this contract wrong reports it under `issues` and does not work around it.

---

## 0. Rules for every file

1. **The switch.** While `Config.Loop.Enabled == false` and `Config.Explosives.Enabled == false`, every file behaves exactly like BASE (Wave 1 switched on). That means the same remote arguments, the same MatchEvents payloads, the same instances, the same numbers and the same requires that have side effects. Each sub-feature also checks its own predicate from section 1, in exactly that form. Wave 2 may publish with Explosives still off.
   - **One stated exception (fix rounds 1 and 2):** the display text of section 2.7 applies unconditionally: the renames, and (fix round 2, critic-fix1 #1 option (a)) ShopService's "You purchased ..." notice, which now names the shop card's words instead of an item id. It is player text in our own words, changes no id, number, require, remote, remote argument or instance, and is publish-safe on its own. In Blocks, Items and MetaConfig only the five quoted Name/Desc strings of section 2.7 move and every other byte is BASE; in ShopService the notice's name (section 3.1) is the only change that does not wait for a switch.
2. **Read at use time.** A feature reads its predicate and rows each time it acts: per purchase, per hit, per tick, per placement, per title. It never copies them into a module-scope local. A module may cache a table itself (`local LOOP = Config.Loop`), since that is the same table. **Exceptions, read once at boot:** Config's own Studio previews (section 1.2), and Main.server's ExplosionService init (section 3.7).
3. **Module scope stays clean.** The new modules (ExplosionService, LoopHarness) create nothing and connect nothing at require time. All their work is in `Init` or in the call. An existing file may gain a module-scope `require` only of a module with no side effects (`Shared.Items`, `Shared.Blocks`).
4. **No new remotes.** Nothing new goes from client to server. Play again reuses `Queue_Request("Join", modeId)` exactly as the hub's mode cards send it today. No remote gains an argument in these waves.
5. **Server authority.** The server decides every purchase, team upgrade, damage number, generator interval, tier time, fuse, block break, blast damage and knockback. The client's only new act is firing the existing `Queue_Request("Join", modeId)`, which QueueService already validates (type, `ModeIdMaxLength`, a known mode, not in a match) and rate-limits (`Config.Remote.QueueActionGap`).
6. **Studio controls.** Every `_Break(name: string, on: boolean)` starts with `assert(Config.IsStudio, "<Module>._Break is Studio only")`, stores `broken[name] = if on then true else nil`, and makes its feature behave exactly like BASE while it is on. A control is a runtime override of the code path, never a Config write.
7. **Format.** `--!strict` on line 1 and a final `return` in every ModuleScript. LF line endings, no BOM, a final LF. StyLua with `games/voxelwars/stylua.toml` (tabs, 100 columns) and Selene with `games/voxelwars/selene.toml`, run from `T-Interactive/pipeline/vendor/`. Every Source stays under 200,000 characters.
8. **No magic numbers.** Every tunable is a Config row (section 2) or a Theme row (the client owner's). Harness bands are UPPER_SNAKE constants at the top of the harness file, the house convention.
9. **Text.** Mechanics only: no Minecraft names, mobs, textures, sounds or music. The upgrade names are ours (design.md). Every player-facing string comes from a Config row (section 2) or, for the client's own layout words, a Theme row. Fix round 1 renames the two borrowed item names that predate these waves, "End Stone" and "Golden Apple" (section 2.7). Fix round 2 renames the last such shop label, Clay's "Hardened Clay", to "Fired Clay", and makes the purchase notice say the card's name, so neither old name nor a bare id ("EndStone", "GoldenApple") reaches a buyer (section 2.7).
10. **No yields** inside a purchase (`CanBuy`, `GrantPurchase`), the place hook (`Prime`) or a blast's decision step. Each runs to its end in one resumption, so two buyers or two blasts never interleave.

## 1. The predicates

### 1.1 Exact forms

Use exactly these expressions. A module alias of the same table (`LOOP.Enabled and LOOP.Upgrades.Enabled`) is the same expression. Do not use a string-keyed helper that loses the types.

| Feature | Exact predicate | Also requires | What it governs | Read at |
|---|---|---|---|---|
| Loop on | `Config.Loop.Enabled` | none | nothing by itself; every Loop feature also needs its own switch | each use |
| Upgrades | `Config.Loop.Enabled and Config.Loop.Upgrades.Enabled` | BedWars: `not broken.Upgrades` | the Upgrades rows in `Mode.ExtraCatalog`, the team branch in `CanBuy`/`GrantPurchase`, Keen and Plating in `Mode.MeleeDamage`, Forge | each purchase, each hit, each ExtraCatalog call |
| Tiers | `Config.Loop.Enabled and Config.Loop.Tiers.Enabled` | BedWars: `not broken.Tiers` | the tier steps in `Mode.Tick`, the "Next:" scoreboard line, and (fix round 1) MatchHud's event label, which needs no break of its own (section 3.2.8) | each tick, each scoreboard, each render |
| PlayAgain | `Config.Loop.Enabled and Config.Loop.PlayAgain.Enabled` | Rewards: `not broken.PlayAgain` | the Play again button, the flag, the one Join | each title shown, each click, each return to the hub |
| Explosives | `explosivesOn(match.Mode.Id)`, the helper below | ExplosionService: `not broken.Prime`; Main: `Config.Explosives.Enabled` at boot | priming, the fuse, the blast, the TNT row in Bed Wars' ExtraCatalog | each placement, each fuse end, each ExtraCatalog call |

The Explosives predicate, mode row included, is exactly this helper. Each file that needs it carries its own copy (BedWars, ExplosionService):

```lua
local function explosivesOn(modeId: string): boolean
	if not Config.Explosives.Enabled then
		return false
	end
	local row = (Config.Modes :: { [string]: any })[modeId]
	return type(row) == "table" and row.Explosives == true
end
```

It is true only for `"BedWars"` (`Config.Modes.BedWars.Explosives = true`). Sky Wars, Duels, TNT Run, Spleef and Murder Mystery have no such row. Training is not a `Modes` row at all (`Config.Training.ModeId`), so it is false there too.

### 1.2 Studio previews of the two master switches

These follow Wave 1's `GameplayPreview` (Wave 1 contract section 4, step 13). They are written in Config, right after Wave 1's preview block and before the clip rows:

```lua
if IS_STUDIO then
	local replicated = game:GetService("ReplicatedStorage")
	if replicated:GetAttribute(Config.Loop.PreviewAttribute) == true then
		Config.Loop.Enabled = true
	end
	if replicated:GetAttribute(Config.Explosives.PreviewAttribute) == true then
		Config.Explosives.Enabled = true
	end
end
```

- The attributes are `ReplicatedStorage.LoopPreview` and `ReplicatedStorage.ExplosivesPreview` (`Config.Loop.PreviewAttribute`, `Config.Explosives.PreviewAttribute`).
- `IS_STUDIO` is Config's own `RunService:IsStudio()`. Live servers and clients never read the attributes.
- They are read once, when Config loads, on the server and on each client. A change counts from the next play session.
- No other file reads the rows or the attributes. Every file keeps reading `Config.Loop.Enabled` and `Config.Explosives.Enabled`.
- They are why C171 can run before the final writes. ExplosionService's init is at boot, and the client's PlayAgain reads the client's own Config, so a server-side runtime write could not run those marks.

## 2. Config rows (`ReplicatedStorage/Shared/Config.luau`, Contract owner, written)

### 2.1 Exported types, used as `Config.<Type>`

```lua
export type ShopEntry = {
	Id: string, Category: string, Item: string?, Armor: string?, Name: string?, Amount: number?,
	Currency: string, Cost: number, Color: Color3?,
	TeamUpgrade: string?, -- NEW: a team upgrade's row Id (only BedWars' ExtraCatalog makes such entries)
	Level: number?,       -- NEW: that row's Level, when it has one
}
export type TeamUpgradeRow = { Id: string, Name: string, Cost: number, Effect: string, Value: number,
	Level: number?, Requires: string?, Resources: { string }?, Blurb: string }
export type TeamUpgradeCopy = { Bought: string, Owned: string, NeedsFirst: string, Seconds: number }
export type TeamUpgradesRows = { Enabled: boolean, Currency: string, Category: string,
	Rows: { TeamUpgradeRow }, Copy: TeamUpgradeCopy }
export type TierStep = { At: number, Diamond: number, Emerald: number, Title: string, Sub: string, Name: string }
export type TiersRows = { Enabled: boolean, Steps: { TierStep }, TitleSeconds: number, Line: string,
	SuddenDeathName: string }
export type PlayAgainRows = { Enabled: boolean, Label: string, ShowSeconds: number }
export type LoopRows = { Enabled: boolean, PreviewAttribute: string, Upgrades: TeamUpgradesRows,
	Tiers: TiersRows, PlayAgain: PlayAgainRows }
export type ExplosivesRows = { Enabled: boolean, PreviewAttribute: string, Block: string, DamageSource: string,
	Fuse: number, FlashEvery: number, FlashColor: Color3, FlashMaterial: Enum.Material, RadiusBlocks: number,
	Power: number, Damage: number, SelfScale: number, KnockOut: number, KnockUp: number, RayStepBlocks: number,
	Resistance: { [string]: number }, Shop: ShopEntry }
```

The ShopEntry type lives in Config, not in ShopService. ShopService only aliases it (`type ShopEntry = Config.ShopEntry`, ShopService line 38), so the two new fields are Config's (section 10, decision 1).

### 2.2 `Config.Loop: LoopRows`

It sits after `Config.Modes`, before `Config.Bots`. Design.md's values are unchanged. Rows marked + were added (section 10, decision 5).

| Row | Value |
|---|---|
| `Enabled` | `false` (the line `Enabled = false, -- Wave 2's master switch: the Game Master writes it last, after C171's loop marks pass`, unique in the file) |
| + `PreviewAttribute` | `"LoopPreview"` |
| `Upgrades.Enabled` | `true` |
| `Upgrades.Currency` | `"Diamond"` |
| `Upgrades.Category` | `"Upgrades"` |
| `Upgrades.Rows[1]` | `{ Id = "keen", Name = "Keen Blades", Cost = 4, Effect = "SwordBonus", Value = 5, Blurb = "+5 damage on every sword for your team" }` |
| `Upgrades.Rows[2]` | `{ Id = "plating1", Name = "Team Plating I", Cost = 2, Effect = "Plating", Value = 0.08, Level = 1, Blurb = "Your team takes 8% less melee damage" }` |
| `Upgrades.Rows[3]` | `{ Id = "plating2", Name = "Team Plating II", Cost = 4, Effect = "Plating", Value = 0.16, Level = 2, Requires = "plating1", Blurb = "Your team takes 16% less melee damage" }` |
| `Upgrades.Rows[4]` | `{ Id = "forge", Name = "Forge Boost", Cost = 4, Effect = "Forge", Value = 1.5, Resources = { "Iron", "Gold" } (+), Blurb = "Your Iron and Gold come 50% faster" }` |
| + `Upgrades.Copy` | `{ Bought = "%s bought %s for the team", Owned = "Your team already has %s.", NeedsFirst = "Your team needs %s first.", Seconds = 2.5 }` |
| `Tiers.Enabled` | `true` |
| `Tiers.Steps[1]` | `{ At = 240, Diamond = 22, Emerald = 45, Title = "Generators upgraded", Sub = "Diamond II and Emerald II", Name = "Tier II" (+) }` |
| `Tiers.Steps[2]` | `{ At = 480, Diamond = 15, Emerald = 30, Title = "Generators upgraded", Sub = "Diamond III and Emerald III", Name = "Tier III" (+) }` |
| + `Tiers.TitleSeconds` | `3` |
| + `Tiers.Line` | `"Next: %s in "` (the event's Name, then the coloured time is appended) |
| + `Tiers.SuddenDeathName` | `"Sudden Death"` |
| `PlayAgain` | `{ Enabled = true, Label = "Play again", ShowSeconds = 8 }` |

### 2.3 `Config.Explosives: ExplosivesRows`

It sits right after `Config.Loop`.

| Row | Value |
|---|---|
| `Enabled` | `false` (the line `Enabled = false, -- Wave 3's master switch: a one-row write of its own, after C171's Tnt marks pass`, unique) |
| + `PreviewAttribute` | `"ExplosivesPreview"` |
| + `Block` | `"TNT"` (the block id a placement primes; `Shared.Blocks.TNT` exists, Hardness 0) |
| + `DamageSource` | `"explosion"` (the "Damage" event's `source` for a blast) |
| `Fuse` | `3` |
| `FlashEvery` | `0.25` |
| + `FlashColor` | `Color3.fromRGB(255, 255, 255)` |
| + `FlashMaterial` | `Enum.Material.Neon` |
| `RadiusBlocks` | `3` |
| `Power` | `4` |
| `Damage` | `60` |
| `SelfScale` | `0.5` |
| `KnockOut` | `45` |
| `KnockUp` | `30` |
| + `RayStepBlocks` | `0.25` |
| `Resistance` | `{ Wool = 0, Clay = 1, Wood = 1.5, EndStone = 2.5, Glass = math.huge, Obsidian = math.huge }` (`EndStone` was design.md's 3 until fix round 1, decision 19) |
| `Shop` | `{ Id = "tnt", Category = "Utility", Item = "TNT", Amount = 1, Currency = "Gold", Cost = 4 }` |

**What the resistances mean with `Power = 4` and `RadiusBlocks = 3`.** A block at `d` blocks from the TNT takes `4 x (1 - d/3)`; the cells inside the radius sit at these distances (fix round 1 numbers):

| `d` (blocks) | which cells | power there | Wool 0 | Clay 1 | Wood 1.5 | EndStone 2.5 | Glass, Obsidian |
|---|---|---|---|---|---|---|---|
| 1 | the 6 face neighbours | 2.67 | breaks | breaks | breaks | breaks | stays |
| 1.41 | the 12 edge neighbours | 2.11 | breaks | breaks | breaks | stays | stays |
| 1.73 | the 8 corners | 1.69 | breaks | breaks | breaks | stays | stays |
| 2 | 2 out along an axis | 1.33 | breaks | breaks | stays | stays | stays |
| 2.24 | (2, 1, 0) and its kin | 1.02 | breaks | breaks | stays | stays | stays |
| 2.45 | (2, 1, 1) and its kin | 0.73 | breaks | stays | stays | stays | stays |
| 2.83 | (2, 2, 0) and its kin | 0.23 | breaks | stays | stays | stays | stays |
| 3 | 3 out along an axis, and (2, 2, 1) and its kin | 0 | stays (0 does not beat 0) | stays | stays | stays | stays |

So End Stone (shown as "Bastion Stone", section 2.7) resists: only a TNT touching one of its faces breaks it, and the C171 Tnt fixture's End Stone at 2 blocks (1.33) stays. The test is `>`, as section 3.5 step 3 says.

### 2.4 Mode row

`Config.Modes.BedWars.Explosives = true`, right after `FallDamage = true, -- Config.Gameplay.Fall`. No other mode gets the row.

### 2.5 Unchanged

`Config.Gameplay` is byte-identical to BASE. The build script asserts it. Unchanged too: `Modes.BedWars.ShopCatalog`, `Generators`, `GeneratorLabel`, `SuddenDeathAt`, `RespawnTime`; `Config.Training`; `Config.Remote.QueueActionGap`; `Config.EndScreenTime`; `Config.Match.EliminateDelay`.

### 2.6 How the Config hunks apply onto Studio's Config

Studio's Config is Wave 1's with `Gameplay.Enabled = true` and possibly retuned Knockback rows. So the integrator applies these five insertions by anchor, never as a whole-file replace. Each anchor occurs exactly once in BASE, and none is inside `Config.Gameplay`:

1. **ShopEntry fields.** After `\tColor: Color3?,` inside `export type ShopEntry` (anchor `\tColor: Color3?,\n}\n\nexport type LootEntry = {\n`): three comment lines, `TeamUpgrade: string?` and `Level: number?`.
2. **Types.** After the line `export type RefillCopy = { Title: string, Subtitle: string, Line: string, Seconds: number }`: the Wave 2/3 types (section 2.1).
3. **Mode row.** Between `\t\t\tFallDamage = true, -- Config.Gameplay.Fall\n` and `\t\t\tGeneratorPickupRadius = 4.5,\n` in `Modes.BedWars`: the `Explosives = true` line.
4. **Tables.** Before `\t-- Server bots: clearly tagged [BOT] participants that play by the same server\n`: `Loop = {...} :: LoopRows,` and `Explosives = {...} :: ExplosivesRows,`.
5. **Previews.** After `then\n\tConfig.Gameplay.Enabled = true\nend\n` (Wave 1's preview block): the section 1.2 block.

`ROOT\orig\...\Config.luau` is the BASE file as written, with the line `Enabled = false, -- the master switch: the wave's last write`. `ROOT\new\...\Config.luau` is that plus the five insertions. The integrate chain should rebuild "Studio Config + insertions" from the five anchors rather than copy `new`.

- **Fix round 1** changed one row inside insertion 4: `EndStone = 3,` became `EndStone = 2.5, -- breaks only point-blank: 4 x (1 - 1/3) = 2.67`. The five anchors, the other insertions and `Config.Gameplay` are unchanged. `scratchpad\r3w2-contract-tools\build_config.py` carries the new row, so a rebuild from the anchors gives the new text (it reproduced the round-0 `new` byte for byte before the change, and the round-1 `new` after it).
- Insertion 4 is therefore 51 characters longer, and the W01 call, its digests and every chain state after it move. The integrator regenerates them (prep-report ROLLBACK, "Retunes and this chain").

### 2.7 Display text (fix rounds 1 and 2; `Shared/Blocks.luau`, `Shared/Items.luau`, `Shared/MetaConfig.luau`, Contract owner, written; ShopService's purchase notice, BedWars owner)

Three item names that predate these waves are another game's own shop labels: "End Stone" and "Golden Apple" (fix round 1: critic #11, review-security-r0 #2) and Clay's "Hardened Clay" (fix round 2: critic-fix1 #6, the last such label among the shop's six blocks). They are renamed in display text only, in our own words, with the Game Master's names. These five quoted strings are the whole change to the three files; every other byte of them is BASE (the mirror; Wave 1 changed none of them):

| File | BASE line | Before | After |
|---|---|---|---|
| `ReplicatedStorage/Shared/Blocks.luau` | 46, in `def("Clay", {` (fix round 2) | `Name = "Hardened Clay",` | `Name = "Fired Clay",` |
| `ReplicatedStorage/Shared/Blocks.luau` | 60, in `def("EndStone", {` | `Name = "End Stone",` | `Name = "Bastion Stone",` |
| `ReplicatedStorage/Shared/Items.luau` | 134, in `def("GoldenApple", {` | `Name = "Golden Apple",` | `Name = "Glow Apple",` |
| `ReplicatedStorage/Shared/MetaConfig.luau` | 561, `Meta.Upgrades.Rows.ApplePouch.Desc` | `Desc = "+1 Golden Apple at the start",` | `Desc = "+1 Glow Apple at the start",` |
| `ReplicatedStorage/Shared/MetaConfig.luau` | 692, `Meta.Classes.Rows.Medic.Desc` | `Desc = "+10 max health and a Golden Apple",` | `Desc = "+10 max health and a Glow Apple",` |

**What stays exactly as it is:** the ids `Clay`, `EndStone` and `GoldenApple` (block, item and icon keys `Item_Clay`, `Item_EndStone`, `Item_GoldenApple`, `VW_EndStone`), the shop ids `clay`, `endstone` and `gapple`, every Config row (`ShopCatalog`, the loot tables, `Combat.EatByItem`, `Explosives.Resistance.Clay` and `.EndStone`, Duels' `GoldenApples`), `Meta.Upgrades.ApplePouchItem`, the Medic's `StartItems` and `Kit`, the Apple Pouch's and the Medic's `Name`, and every harness pin (MetaHarness `BreakClayPickaxe`, TrainingHarness `TOOL_BLOCK.Pickaxe = "Clay"`, LoopHarness `CLAY`), all of which name the id. No list sorts by a display name (TrainingPanel sorts its give buttons by id), and no harness compares any of the three names as a literal (fix round 2 grep: "Hardened" occurs in no harness, Theme, Config, `ui\*.luau` replay or art manifest).

**How the new names reach players** (every reader takes the row at run time, so nothing else changes):
- Blocks' `Name` becomes the block item's `Name` (Items line 50 copies `block.Name` for every block), so the shop card, hotbar and Training give panel show "Bastion Stone" and (fix round 2) "Fired Clay". Training's MineRow (Config, by id) places Clay as a practice block and its give panel lists it, so Training shows "Fired Clay" in the same places.
- Items' `Name` reaches the shop payload (ShopService `catalogPayload`), the hotbar and the Training give panel: "Glow Apple".
- The Apple Pouch's Desc is the upgrade card's Effect line ("Next: +1 Glow Apple at the start", MetaUI 890). The Medic's Desc is the class card's Perk (MetaUI 844), the class-unlocked toast's subtitle (Rewards 1448) and Training's class hint (TrainingPanel 202).
- Fit: "Bastion Stone" is 13 characters, the same as the old "Hardened Clay", and "Fired Clay" is 10; both are shorter than "Diamond Pickaxe" (15) in the same shop. "Glow Apple" (10) and both Descs are shorter than before.
- "Fired Clay" is a plain material phrase (clay hardened in a kiln), like "Oak Planks" and "Cobblestone", which the critic did not flag.

**The purchase notice (fix round 2, critic-fix1 #1 option (a); ShopService, BedWars owner, write W11 / step 6).** BASE's notice named an item row by its id, so every buyer of a renamed row read the old words or an id ("You purchased EndStone.", "You purchased GoldenApple."), right after a card that said "Bastion Stone" or "Glow Apple". It now names the card's own words, by `catalogPayload`'s expression:

| File | Where | Before (BASE, mirror 203-207) | After |
|---|---|---|---|
| `ServerScriptService/Server/Services/ShopService.luau` | `purchase`, the last notice, after the grant | `"You purchased " .. (entry.Name or itemId or entry.Id) .. "."` | `"You purchased " .. (entry.Name or (item and item.Name) or itemId or entry.Id) .. "."`, with `local item = if itemId then Items[itemId] else nil` above it (`Items` is already required, ShopService 24) |

- Each Bed Wars row without its own Name now reads its item's display Name: `clay` "Fired Clay", `endstone` "Bastion Stone", `wood` "Oak Planks", `stonesword` "Stone Sword", `ironsword` "Iron Sword", `diamondsword` "Diamond Sword", `woodpick` "Wooden Pickaxe", `ironpick` "Iron Pickaxe", `diamondpick` "Diamond Pickaxe", `axe` "Iron Axe", `gapple` "Glow Apple". `wool`, `glass`, `obsidian`, `shears` and `tnt` read as before (their Name is their id). Rows with a Name (the armour and the four team upgrades) are unchanged. Training's catalogue is a clone of Bed Wars', so the same holds there.
- Only the words move: no id, price, order, return value, remote or argument. The notice is sent after the debit and the grant, as before, and no harness pins any "You purchased" text (critic-fix1 #1's grep).
- It changes the notice for every mode with a shop whether or not a switch is on (rule 0.1's exception). Before W11 lands, the notice reads BASE's words; from S11 on it reads the card's.

**Other "End Stone" / "Golden Apple" / "Hardened Clay" text** (grep of the mirror, `r3w1\new`, `ROOT\new` and the game folder, fix rounds 1 and 2):

| Where | Text | Player-visible? | This round |
|---|---|---|---|
| `ServerScriptService/Server/Modes/Duels.luau:27` (mirror) | `Mode.Description = "Classic 1v1. Iron sword, iron armor, golden apples."` | Yes, but only on the legacy hub list (Hud.luau 269 draws the Lobby_Snapshot's `Description`; the live hub's mode cards do not draw it) | Unchanged: Duels is not in this round's owner table. next_planned (review-fix1-security-r0 #1, critic-fix1 #4): "Classic 1v1. Iron sword, iron armor, glow apples." at Duels' next owned touch |
| `T-Interactive\games\voxelwars\ui\03-classes-upgrades.luau:19` (`"Golden apple"`, the Medic card's Perk) and `:51` (`"Golden apple at start"`, the Apple Pouch card's Effect); the templates they build under `StarterGui.HubPanels` (`ClassCard_Medic.Perk`, `UpgradeCard_ApplePouch.Effect`), which are not in the mirror | template text | Only while a panel is drawn before the first snapshot: MetaUI overwrites both from the Desc rows at every render (MetaUI 844 and 889-890) | Unchanged: StarterGui and `ui\` are not in any owner table. next_planned for ui-designer at the next StarterGui touch (review-fix1-publish-r0 #4, critic-fix1 #5): "Glow Apple" and "Glow Apple at start" in both places. Not confirmed in Studio (not read, by instruction) |
| `T-Interactive\games\voxelwars\tools\textures\make_textures.py:183` | `put('Clay', g, 'Hardened Clay')` | No: a note in the texture tool's NOTES table; no art manifest carries it (grep of `art\`) | Unchanged (a repo tool, outside every owner table); the note can follow the name at the tool's next touch |
| `ServerStorage/VoxelTest/LoopHarness.luau` (`ROOT\new`): the header's Tnt lines, the `NEAR_BLOCKS` comment, the `RESISTING_BREAKS` comment and the Tnt evidence and "want" format strings (fix round 2's file, sha256 `b1697c6c...`: lines 34, 35, 37, 138, 232, 1795 and 1883) | "End Stone" | No: Studio-only test text (Main requires the harnesses only under `Config.IsStudio`, and LoopHarness.Init asserts it) | Left as it is, by instruction: it names the fixture's block id in words. Its numbers hold at 2.5 (point-blank 2.67 breaks it, 1.33 at `NEAR_BLOCKS` keeps it) |
| `ROOT\reports\tests.md` and `ROOT\testplay-checklist-w23.md` ("End Stone", and round 1's "the row after Golden Apple" at checklist W3-4) | run sheets | No (documents) | Fix round 2's tests owner owns both (section 5). Wherever a player reads a card or a notice, the checklist should use the shop's words ("Bastion Stone", "Glow Apple", "Fired Clay", and from S11 the notice's card names) |
| Theme, `r3w1\new` (every file) | none | - | - |

"Hardened Clay" elsewhere: only documents (`ROOT\contract.md`, `reports\critic-fix1.md`, `reports\fix1-contract.md`; in the repo, `reports\v1\computer-player-cartoon*.md`, the `reports\v1\r3w2-fix1\` copies and `state.json`'s history), none of them player text.

The ids in Config, MetaConfig, the harnesses and the art manifests (`Clay`, `EndStone`, `GoldenApple`, `clay`, `endstone`, `gapple`) are not text and stay.

**Builder:** `python -I scratchpad\r3w2-contract-tools\build_renames.py ROOT` writes the three `new` files from `orig`. Each anchor must occur once, the line count must not move, and exactly the five Name/Desc lines may differ (two in Blocks, one in Items, two in MetaConfig). Fix round 2 added the Clay anchor; round 1's builder is kept at `scratchpad\fix2-contract-work\build_renames.fix1.py`. The notice is the BedWars owner's (its fix2 report says how ShopService is rebuilt), not this builder's.

## 3. Cross-file names and signatures

`Participant` below is `Participant.Participant`, which is `Player | Bot` (Wave 1 contract section 7). `match` is a MatchService `Match`. `team` is a MatchService `Team`: `{ Name: string, Color: Color3, Members: { Participant }, Index: number, Data: { [string]: any } }`.

### 3.1 ShopService (`ServerScriptService/Server/Services/ShopService.luau`, BedWars owner)

**Lookup in `purchase`.** BASE lines 158-171. The ShopCatalog loop stays first. After it, and before `if not entry then return false, "noentry" end`:

```lua
if not entry and match.Mode.ExtraCatalog then
	for _, e: ShopEntry in match.Mode.ExtraCatalog(match) do
		if e.Id == entryId then
			entry = e
			break
		end
	end
end
```

- Nothing else in `purchase` changes, except (fix round 2) the words of the last notice: it names the card's words, `entry.Name or (item and item.Name) or itemId or entry.Id` with `item = if itemId then Items[itemId] else nil`, instead of BASE's `entry.Name or itemId or entry.Id` (section 2.7, rule 0.1's exception; it needs no switch). The order stays: rate gap, state, ShopCatalog nil check (`"noentry"`), lookup, range, `CanBuy` (`"rule"` with the reason as a Hud_Notice), funds (`"funds"`), hotbar, debit, `GrantPurchase`, "You purchased ..." notice.
- An entry with `TeamUpgrade` has no `Item`. The hotbar check runs only without a `GrantPurchase`, so it never applies.
- **Off:** `ExtraCatalog` returns `{}` (or the mode has none), so every id outside ShopCatalog is `"noentry"`, as today.
- The header comment's catalog entry gains `TeamUpgrade, Level`, and its mode hooks gain `mode.ExtraCatalog(match) -> { entry }` (read at each purchase; its entries are bought like the catalog's).
- `CreateKiosk(match, cframe, label?, catalog?)` is unchanged; BedWars passes the combined list through `catalog`. `catalogPayload` is unchanged: a payload row carries `Id, Item, Name, Category, Amount, Currency, Cost, Color` and never `TeamUpgrade`.

### 3.2 BedWars (`ServerScriptService/Server/Modes/BedWars.luau`, BedWars owner)

New module-scope requires (no side effects): `Shared.Items`. `Participant`, `Kit`, `MatchService`, `MatchEvents`, `ShopService` and `InventoryService` are already required.

#### 3.2.1 `Mode.ExtraCatalog`

```lua
function Mode.ExtraCatalog(match: any): { Config.ShopEntry }
```

- Returns a new list every call, never nil. With every predicate off, it is `{}`.
- **While the Upgrades predicate holds and `not broken.Upgrades`:** one entry per `Config.Loop.Upgrades.Rows` row, in row order:
  `{ Id = row.Id, Category = Upgrades.Category, Name = row.Name, Currency = Upgrades.Currency, Cost = row.Cost, Color = CURRENCIES[Upgrades.Currency], TeamUpgrade = row.Id, Level = row.Level }`.
  `CURRENCIES` is BedWars' own colour table (Diamond's). There is no `Item` and no `Amount`.
- **Then, while `explosivesOn(match.Mode.Id)`:** `Config.Explosives.Shop` itself (it is a `ShopEntry`). It lands in the shop's Utility tab, after the `gapple` row (Item `GoldenApple`, shown as "Glow Apple" from fix round 1, section 2.7).
- The ids `keen`, `plating1`, `plating2`, `forge` and `tnt` collide with no `ShopCatalog` id. ShopService looks in ShopCatalog first anyway.

**The kiosk.** BASE lines 171-174. In `Build`, per team:

```lua
local extra = Mode.ExtraCatalog(match)
if #extra > 0 then
	local combined = table.clone(Mode.ShopCatalog)
	for _, e in extra do
		table.insert(combined, e)
	end
	ShopService.CreateKiosk(match, CFrame.lookAt(shopPos, facing), nil, combined)
else
	ShopService.CreateKiosk(match, CFrame.lookAt(shopPos, facing))
end
```

- Off, the call is today's, with two arguments.
- The kiosk's list is fixed at Build. A `_Break` set after Build still shows the rows, but buying them answers `"noentry"`; the server is the judge.
- `Mode.ShopCatalog` stays `TUNING.ShopCatalog`, untouched.

#### 3.2.2 Team-upgrade state

- **Where it lives:** `team.Data.Upgrades: { [string]: true }?`. It is keyed by row Id, on the team record from `match:GetTeam(p)` / `match.Teams[name]` / `match.TeamOrder`. It is nil until the team's first purchase, and nil counts as none. Build does not write it.
- **Derived values** (local helpers, read at each use):
  - `swordBonus(team) = sum of row.Value` over owned rows with `Effect == "SwordBonus"`;
  - `plating(team) = max of row.Value` over owned rows with `Effect == "Plating"`, `0` with none.
  - A row is found by Id in `Config.Loop.Upgrades.Rows`.

#### 3.2.3 `Mode.CanBuy` and `Mode.GrantPurchase`

The team branch goes before today's body, which is unchanged after it. BASE lines 456-508.

```lua
function Mode.CanBuy(match: any, player: Participant, entry: any): (boolean, string?)
	-- 1. bots never buy a team upgrade or TNT in this wave
	if Participant.IsBot(player) and (entry.TeamUpgrade ~= nil or entry.Id == Config.Explosives.Shop.Id) then
		return false, nil
	end
	-- 2. the team branch
	if entry.TeamUpgrade ~= nil and match.Mode.Id == Mode.Id then
		local team = match:GetTeam(player)
		local row = <the Upgrades row whose Id == entry.TeamUpgrade>
		if not team or not row then
			return false, nil
		end
		local owned = team.Data.Upgrades
		if owned and owned[row.Id] then
			return false, string.format(Config.Loop.Upgrades.Copy.Owned, row.Name)
		end
		if row.Requires and not (owned and owned[row.Requires]) then
			return false, string.format(Config.Loop.Upgrades.Copy.NeedsFirst, <the Requires row's Name>)
		end
		return true
	end
	-- 3. today's body, unchanged
end
```

`GrantPurchase` gets the team branch first: `if entry.TeamUpgrade ~= nil and match.Mode.Id == Mode.Id then grantTeamUpgrade(match, player, entry) return end`, then today's body unchanged. `grantTeamUpgrade`, in this order and with no yield:

1. `team.Data.Upgrades = team.Data.Upgrades or {}`, then `team.Data.Upgrades[row.Id] = true`.
2. **Forge** (`row.Effect == "Forge"`): for each `gen` in `match.Data.Generators` with `gen.Team == team.Name` and `table.find(row.Resources or {}, gen.Resource)`, set `gen.Interval = GENERATORS[gen.Resource].Interval / row.Value`. That takes Iron from 1 to 0.6667 and Gold from 6 to 4.
3. **The announcement to the team:** `match:Title(team.Members, string.format(Copy.Bought, Participant.DisplayName(player), row.Name), row.Blurb, team.Color, Copy.Seconds)`. Title skips bots and players not in the match.
4. `MatchEvents.Fire("TeamUpgrade", { match = match, team = team.Name, upgrade = row.Id, buyer = player })`.

**Notes:**
- One purchase per team per upgrade.
- ShopService has already taken the Diamonds before `GrantPurchase`.
- The buyer also gets ShopService's own "You purchased Keen Blades." line.
- Plating II needs Plating I. Plating I after Plating II is impossible, since II requires I.
- A refused buy costs nothing: CanBuy runs before the debit.

#### 3.2.4 `Mode.MeleeDamage` (the hook already exists; CombatService needs no change for it)

BASE CombatService (`r3w1\new`, lines 260-270) does this:

```lua
local itemId = h.GetSelected(attacker)
if match.Mode.MeleeDamage then
	damage = match.Mode.MeleeDamage(match, attacker, victim, itemId)
else
	local item = if itemId then Items[itemId] else nil
	damage = if item and item.Damage then item.Damage else Config.FistDamage
end
if not damage or damage <= 0 then return false, "nodamage" end
```

After that, a crit multiplies by `Gameplay.Crit.Multiplier`, and armour applies inside `Damage` (`dealt *= 1 - clamp(Armor, 0, 0.8)`). The real hook signature is `(match, attacker, victim, itemId?) -> number?`. The task text's `MeleeDamage(attacker, victim, item, base)` does not exist. The hook replaces the default, so BedWars computes the base itself, with the default's exact expression:

```lua
function Mode.MeleeDamage(match: any, attacker: Participant, victim: Participant, itemId: string?): number?
	local item = if itemId then (Items :: any)[itemId] else nil
	local damage: number = if item and item.Damage then item.Damage else Config.FistDamage
	if not (Config.Loop.Enabled and Config.Loop.Upgrades.Enabled) or broken.Upgrades then
		return damage -- exactly CombatService's default: Wave 1's numbers
	end
	local attackerTeam = match:GetTeam(attacker)
	if attackerTeam and item and item.Kind == "Sword" then
		damage += swordBonus(attackerTeam)
	end
	local victimTeam = match:GetTeam(victim)
	if victimTeam then
		damage *= 1 - plating(victimTeam)
	end
	return damage
end
```

- It is defined always, not only while switched on (section 10, decision 4). Off or broken, it returns the default, so a Bed Wars hit is Wave 1's number.
- "Sword" is `Items[id].Kind`: WoodSword 20, StoneSword 25, IronSword 30, DiamondSword 35. The Knife's kind is `"Knife"`.
- Worked example: a Wooden Sword with Keen against a team with no plating and armour `a` deals `(20 + 5) * (1 - a)`.
- Plating is a multiplier, never an Armor write. Four places write `Armor`: BedWars `loadout` (215), BedWars `GrantPurchase` (490), and LoadoutService (about 104-109).
- Training's own `Mode.MeleeDamage` is untouched and never calls this one.

#### 3.2.5 `addGenerator` and Forge

```lua
local function addGenerator(match: any, x: number, z: number, resource: string, team: string?)
```

- The new fifth parameter is the team's **name**. It is stored on the generator record as `Team = team`, so the record is `{ Resource, Pos, Interval, Cap, Count, Timer, Label, Shown, Team: string? }`.
- `Build` passes `team.Name` for each team's Iron and Gold, and nothing for Diamond and Emerald.
- `Mode.AddGenerator = addGenerator` stays. Training's four-argument call (`BedWars.AddGenerator(match, row.X, row.Z, row.Resource)`, Training line 152) gives `Team = nil`, so Forge never touches it.

#### 3.2.6 Generator labels

- In `tickGenerators`, the countdown shows when `GENERATORS[gen.Resource].Interval >= LABEL.CountdownFrom`. That is the resource's base interval, so a Diamond at Tier III (15 s) keeps its countdown.
- The seconds shown stay `math.ceil(gen.Interval - gen.Timer)`, from the live interval.
- Off, base equals live, so the text is today's. Training calls `BedWars.TickGenerators`, and its generators never change interval.

#### 3.2.7 Tiers, in `Mode.Tick`

This runs after `tickGenerators(match, dt)` and before the sudden-death check.

```lua
local function tierAt(match: any, index: number): number
	-- Studio only, as MatchService.Start's opts.Data: a live server always reads the rows.
	local override = if Config.IsStudio then match.Data.TierAt else nil
	if type(override) == "table" and type(override[index]) == "number" then
		return override[index]
	end
	return Config.Loop.Tiers.Steps[index].At
end
```

- **`match.Data.TierAt: { number }?`** is the Studio override, in seconds after `match.StartedAt`, by step index. It reaches `match.Data` only in Studio, through `MatchService.Start`'s `opts.Data` (MatchService lines 742-746), and since fix round 1 `tierAt` also reads it only under `Config.IsStudio` (review-security-r0 #1, critic #10; the BedWars owner's fix1-bedwars.md). The harness uses `{ 8, 16 }`.
- **`match.Data.TiersDone: number?`** counts the steps done. Missing counts as 0. Only a firing step writes it.
- **Each tick,** while the Tiers predicate holds and `not broken.Tiers`: let `i = (TiersDone or 0) + 1`. If `Steps[i]` exists and `os.clock() - match.StartedAt >= tierAt(match, i)`, then once:
  1. `match.Data.TiersDone = i`;
  2. every `gen` in `match.Data.Generators` with `gen.Resource == "Diamond"` gets `gen.Interval = step.Diamond`, and every one with `"Emerald"` gets `step.Emerald` (all of them, the middle's and the diagonals');
  3. `match:Title(nil, step.Title, step.Sub, Kit.Aqua, Config.Loop.Tiers.TitleSeconds)`, to every participant;
  4. `MatchEvents.Fire("GeneratorTier", { match = match, step = i, diamond = step.Diamond, emerald = step.Emerald })`.
- One step per tick at most, in order, each once.
- Sudden death is unchanged at `SuddenDeathAt` (12:00).

#### 3.2.8 Scoreboard, the "Next:" line

The second line of `Mode.Scoreboard`'s lines (today "Sudden Death in m:ss", BASE line 518) is replaced in place while the Tiers predicate holds, `not broken.Tiers` and `not match.Data.SuddenDeath`:

```lua
string.format(Config.Loop.Tiers.Line, name) .. Kit.Colored(MatchService.FormatTime(t - elapsed), Kit.Green)
```

- `(name, t)` is `(Steps[i].Name, tierAt(match, i))` for `i = (TiersDone or 0) + 1` while that step exists. Otherwise it is `(Config.Loop.Tiers.SuddenDeathName, SUDDEN_DEATH_AT)`. So the line runs Tier II, then Tier III, then Sudden Death.
- `FormatTime` already clamps at 0.
- After sudden death, "Game Ends in" is today's. With the predicate off or broken, every line is today's.
- **How the HUD shows it (amended in fix round 1, critic #1 option (a)).** The live HUD's InfoPanel (MatchHud `renderScoreboard`, mirror lines 376-423) takes the first line holding an `m:ss` as its `ModeTimer` and, in BASE, drops that line's words ("Bed Wars · 3:42"). The legacy sidebar shows the whole line.
  - **MatchHud (client owner, section 5; write 8b)** now keeps the event's name in front of the time while it is a Next line: "Bed Wars · Tier II 3:59", then "Bed Wars · Tier III 3:59", then "Bed Wars · Sudden Death 3:59".
  - **On a phone (fix round 2, critic-fix1 #3 / review-fix1-correctness-r0 #1):** while the line names an event and `UIKit.IsPhone()` (the call `feedLines` already makes), the event stands in for the mode name: "Tier II 3:59", "Tier III 3:59", "Sudden Death 3:59". The phone InfoPanel sits at its 196 px floor, where "Bed Wars · Sudden Death m:ss" would take two lines at the label's 14 px floor. With no event the text is BASE's on every device, so the switch rule holds. It is read at each render, so a phone/desktop flip shows on the next scoreboard.
  - **The names it reads, at each render (rule 0.2; MatchHud already requires `Shared.Config`):** `Config.Loop.Enabled`, `Config.Loop.Tiers.Enabled` and `Config.Loop.Tiers.Line`. A local alias of `Config.Loop` is the same table. No new Config row: the words come from the line itself, which BedWars builds from `Tiers.Line` and each step's `Name` or `SuddenDeathName`.
  - **The rule:** take the first `m:ss` line, after MatchHud's own `strip`, as today. Its event is the text between `Tiers.Line`'s part before `%s` ("Next: ") and the time, less `Tiers.Line`'s part after `%s` trimmed ("in"). The event is nil, and the ModeTimer is exactly BASE's `name .. " · " .. timer` (or `name`), when Loop or Tiers is off, when the line does not start with that part, or when the words are empty. With an event it is `name .. " · " .. event .. " " .. timer`, or on a phone (fix round 2) `event .. " " .. timer`.
  - **Off and other lines:** Sky Wars' "Refill in", today's "Sudden Death in" and "Game Ends in" never start with "Next: ", so their text is BASE's whatever the switches say. Under `BedWars._Break("Tiers")` the server sends today's "Sudden Death in" line, so the client needs no break of its own.
  - **No** new require, remote, attribute, instance, Theme row or connection. Display only: the server still decides every tier.
  - Not confirmed: the labels on screen, above all the phone form across 8:00 (ui-designer or the Wave 2 test play; fix round 1's note named "Tier III 7:59", but Tier III's countdown starts at 3:59, review-fix1-correctness-r0). Wave 1's Sky Wars "Refill in" keeps BASE's unlabeled timer (a later wave may widen the rule).

#### 3.2.9 `Mode._Break`

```lua
function Mode._Break(name: string, on: boolean)   -- name: "Upgrades" | "Tiers"
```

- `"Upgrades"`: ExtraCatalog has no Upgrades rows (so a purchase of `"keen"` is `"noentry"`), the team branch is never reached, `MeleeDamage` returns the default, and no Forge is applied.
- `"Tiers"`: no step fires and the scoreboard is today's.
- It follows the house pattern (rule 0.6).

### 3.3 CombatService (`ServerScriptService/Server/Services/CombatService.luau`, Combat owner; BASE `r3w1\new`)

Two new exports. Nothing else in the file changes, and the header's API list gains them.

```lua
export type KnockbackOptions = { held: boolean?, attacker: Participant? }

function CombatService.CanDamage(attacker: Participant, victim: Participant): boolean
function CombatService.Knockback(victim: Participant, velocity: Vector3, opts: KnockbackOptions?): ()
```

The second parameter is `velocity`, the name the file's own `knockback` and `heldKnockback` helpers use (section 11, issue 8). It is positional, so no caller changes.

**`CanDamage`:**
- `false` before `Init` (no hooks).
- `local match = h.GetMatch(victim)`. False unless `match`, `match.State == "Playing"`, `match:IsAlive(victim)` and `h.GetMatch(attacker) == match`. The attacker need not be alive: a placer who died during the fuse still counts, while he is in the match.
- Then the existing local `canDamage(match, attacker, victim)`: false for `attacker == victim`, then the mode's `CanDamage` hook, else not the same team.
- No rate limit, no reach, no line of sight and no hit immunity. Those are melee's.

**`Knockback`:**
- Does nothing for a non-finite `velocity` (`velocity.Magnitude ~= velocity.Magnitude or velocity.Magnitude == math.huge`).
- `local held = if opts and opts.held ~= nil then opts.held else (GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback)`.
- `held`: the existing `heldKnockback(victim, velocity)`. A bot gets `KnockbackHold.Apply(root, velocity)`; a player gets `FireClient(Combat_Knockback, victim, velocity, true)`.
- Otherwise: the existing `knockback(victim, velocity)`, which is today's velocity set and one-argument FireClient.
- Then `MatchEvents.Fire("Knockback", { victim = victim, attacker = if opts then opts.attacker else nil })`. A nil attacker is safe in AnimationCues, since `Participant.Root(nil)` is nil.
- It does not check `Mode.NoKnockback`: its caller does. ExplosionService keeps the guard `if not match.Mode.NoKnockback then` around its call (section 3.5 step 6; section 11, issue 6).

### 3.4 VoxelService (`ServerScriptService/Server/Services/VoxelService.luau`, Explosives owner)

```lua
export type PlaceHook = (match: any, placer: Participant, record: Record) -> ()
function VoxelService.SetPlaceHook(fn: PlaceHook?): ()   -- one hook; nil clears it
```

**`handlePlace`** (BASE 417-475):
- Every existing check stays in its order: building allowed, a Block item held, the clicked block in this arena, the target empty, reach, line of sight, bounds, `CanPlace` (spawn cells), occupied, `Take`. The 14/s rate stays in `Request`.
- Then `local record = VoxelService.SetBlock(...)` keeps the record (today it is discarded), and the "BlockChanged" Place event fires as today.
- After that event:

```lua
local hook = placeHook
if hook and record then
	local ok, err = pcall(hook, match, player, record)
	if not ok then
		warn("[Voxel] place hook failed:", err)
	end
end
return true, "ok"
```

- With no hook (Explosives off at boot), it is today's.

**`handleBreak`** (BASE 477-535). Right after the `"noblock"` check:

```lua
if record.Data.Primed == true then
	return false, "primed"
end
```

- `"primed"` is a fixed server reason, never sent to a client (as every reason).
- `record.Data.Primed` is written only by ExplosionService. Off, nothing sets it, so the break is today's.

### 3.5 ExplosionService (`ServerScriptService/Server/Services/ExplosionService.luau`, NEW ModuleScript, Explosives owner)

```lua
function ExplosionService.Init(): ()   -- idempotent: VoxelService.SetPlaceHook(ExplosionService.Prime)
function ExplosionService.Prime(match: any, placer: Participant, record: VoxelService.Record): ()   -- never yields
function ExplosionService._Break(name: string, on: boolean): ()   -- name: "Prime"
```

**Requires** (module scope, none of which requires ExplosionService): `Shared.Config`, `Shared.Blocks`, `script.Parent.VoxelService`, `script.Parent.CombatService`, `script.Parent.MatchEvents`, `script.Parent.Parent.Participant`.

**`Prime`:**
- Returns at once unless all hold:
  - `explosivesOn(match.Mode.Id)`;
  - `not broken.Prime`;
  - `record.Type == Config.Explosives.Block`;
  - `match.State == "Playing"`.
- Otherwise:
  1. `record.Data.Primed = true`;
  2. remember the part's `Material` and `Color`;
  3. toggle `record.Part.Material` and `Color` between those and `FlashMaterial` / `FlashColor` every `FlashEvery` seconds (task.delay or task.spawn; never a yield in Prime itself);
  4. after `Fuse` seconds, explode.
- The flash stops when the fuse ends, or when `VoxelService.Get(record.Key) ~= record`.

**At the fuse's end:**
- **Abandon** unless `VoxelService.Get(record.Key) == record` (the same record), `match.State == "Playing"`, `explosivesOn(match.Mode.Id)` and `not broken.Prime`. If the record is still there, it becomes an inert TNT again: `record.Data.Primed = nil` and its Material and Color restored.
- **Otherwise the blast,** in order:
  1. `local centre = record.Part.Position`, `R = RadiusBlocks`, `Rs = R * Config.BLOCK` (studs).
  2. **The TNT itself:** `VoxelService.Remove(record.Key)`, then a Break event (step 5).
  3. **Blocks, decided on the world before the blast.** For every cell offset `o` with integer components in `[-math.floor(R), math.floor(R)]` and `0 < d = o.Magnitude <= R` (blocks), let `other = VoxelService.Get(record.Cell + o)`. `record.Cell` is the global cell, so `VoxelService.Get` takes it directly. It breaks only when all hold:
     - `other` exists;
     - `other.Placed`;
     - `other.ArenaId == record.ArenaId`;
     - `other.Type ~= "Bed"` and `other.Type ~= "Chest"`;
     - `not (Blocks[other.Type] and Blocks[other.Type].Unbreakable)`;
     - `other.Data.Primed ~= true` (another primed TNT keeps its own fuse);
     - `Power * (1 - d / R) > (Resistance[other.Type] or 0)`;
     - not shielded.
  4. **Shielded:** for `k = 1, 2, ...` while `k * RayStepBlocks < d`, sample `p = record.Cell + o * (k * RayStepBlocks / d)` and round each component (`math.round`) to a cell. Skip the TNT's cell and the target's cell. If any sampled cell holds a record whose `Resistance[Type] == math.huge` (Glass, Obsidian), the target is shielded.
  5. **Each break,** the TNT's own included:
     - `local position = other.Part.Position`, read before the removal;
     - `VoxelService.Remove(other.Key)`;
     - `MatchEvents.Fire("BlockChanged", { match = match, actor = if Participant.IsPresent(placer) then placer else nil, kind = "Break", blockId = other.Type, position = position })`.

     That brings AudioEvents' Block_Changed (sounds, Wave 1's debris) and nothing else. `Mode.OnBlockBroken` is never called, so there are no Sky Wars drops and no bed handling.
  6. **Characters:** for each `p` in `match.Players` with `match:IsAlive(p)` and `local root = Participant.Root(p)`:
     - `d = (root.Position - centre).Magnitude`. Skip when `d > Rs`.
     - `f = 1 - d / Rs` and `amount = Damage * f`. Skip when `amount <= 0`.
     - **The placer himself:** `amount *= SelfScale` and `attacker = nil`, so his own blast is never kill credit for him and leaves `lastHits` alone.
     - **Anyone else:** only when `CombatService.CanDamage(placer, p)`, with `attacker = placer`. Teammates take nothing and are not thrown.
     - `CombatService.Damage(p, amount, attacker, false, Config.Explosives.DamageSource, Config.Explosives.Block)`. Armour applies; Plating does not (melee only). Kill credit comes through the existing last-hit record and `GetKiller`.
     - Then, when `not match.Mode.NoKnockback`: `local flat = Vector3.new(root.Position.X - centre.X, 0, root.Position.Z - centre.Z)`, `dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.zero`, and `CombatService.Knockback(p, dir * KnockOut + Vector3.new(0, KnockUp, 0), { attacker = attacker })`. No falloff on the throw.
  7. `MatchEvents.Fire("Explosion", { match = match, placer = placer, position = centre, broken = <blocks removed, TNT included>, hit = <characters damaged> })`.

**`_Break("Prime", on)`:** Prime returns at once, so a placed TNT is the inert block it is today. A fuse already running is abandoned at its end, as above.

**State:** one closure per primed block, gone when its fuse ends. Nothing per player.

### 3.6 Bots

- No brain changes. `Brains/BedWars` buys only `Config.Bots.BedWars.WoolEntryId` (`"wool"`).
- `Bots/Commands` `Buy` is the harness's.
- BedWars `CanBuy` refuses a team upgrade or TNT for any bot (section 3.2.3). Bots therefore never buy TNT or team upgrades in this wave, whatever asks them to.

### 3.7 Main.server (`ServerScriptService/Server/Main.server.luau`, Explosives owner; BASE `r3w1\new`)

Wave 1 left **no** guarded block for ExplosionService (checked: `r3w1\new` Main has Gravity and FallService only). Add this right after the FallService block (BASE lines 196-206) and before `BotService.Init()`:

```lua
if Config.Explosives.Enabled then
	local module = Services:FindFirstChild("ExplosionService")
	if module and module:IsA("ModuleScript") then
		local ok, err = pcall(function()
			(require(module) :: any).Init()
		end)
		if not ok then
			warn("[Main] ExplosionService failed; TNT stays an inert block:", err)
		end
	end
end
```

- It is read once at boot. ExplosivesPreview makes it true in a Studio session.
- The header's boot order gains "Explosion (Explosives)" after "Gravity, Fall (Gameplay)".
- Nothing in Main reads `Config.Loop`.

### 3.8 Play again (client: `StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau` and `ReplicatedStorage/Shared/Theme.luau`, Client owner)

**How the client knows its mode.** The Player attribute `Mode` (string):
- MatchService.Start writes it for every participant (`Participant.SetAttribute(player, "Mode", mode.Id)`, MatchService line 735).
- `MatchService.LeaveMatch` clears it (line 826). That happens after `Config.Match.EliminateDelay` for an elimination, and at `MatchService.Close`, `Config.EndScreenTime` after `End`.
- Rewards already reads it (`ShowEliminated`, `onModeChanged`).
- **Remembered mode:** `lastMatchMode: string?` is the last string value of `player:GetAttribute("Mode")`, taken when a Victory/Defeated moment shows and in `onModeChanged`'s in-match branch.

**Which modes can be queued.** Rewards connects its own `Net.Get("Lobby_Snapshot").OnClientEvent` listener and keeps:
- `queueModes: { [string]: true }`, the `Id`s of the last snapshot's `Modes`;
- `lobbyQueue: string?`, its `MyQueue`.

QueueService broadcasts the snapshot to every player each `Config.Match.QueueRefreshInterval`. Training is not a queue mode, so it never gets the button.

**The button:**
- **When it shows:** a `TextButton` named `"PlayAgainButton"`, built at run time in UIKit style and parented into the moment frame Rewards is showing (`Moments.Victory` or `Moments.Defeated`). It shows when all hold:
  - `Rewards.ShowEnd(title)` or `Rewards.ShowEliminated(headline, subtitle)` returns true;
  - the PlayAgain predicate holds and `not broken.PlayAgain`;
  - `lastMatchMode` is in `queueModes`.
- **Look:** text `Config.Loop.PlayAgain.Label`. Its look and places are `Theme.PlayAgain` rows, the phone rows included. It is at least 44 px in both dimensions on every device.
- **When it hides:** at the earliest of `Config.Loop.PlayAgain.ShowSeconds` after it showed, its moment hiding (`hideEndMoments`, the moment's own timer, or `Mode` clearing), and a click. A respawn title (`MH.RespawnTitles`, Bed Wars' "YOU DIED!" with the bed alive) never shows it, because `ShowEliminated` returns false there.
  - Today both moments hide after 3 s (`Config.Meta.MatchHud.EndMomentSeconds = 3` for the end titles, `Config.Match.EliminateDelay = 3` for elimination), so the button is visible for 3 s. `ShowSeconds = 8` is the cap; it binds only if a moment is retuned to run longer. This is design.md's "visible for ShowSeconds and while the title shows" (section 11, issue 10).
- **On click:** set the flag `playAgainMode = lastMatchMode`, then hide the button. If the player is already in the hub (`Mode` nil), run the fire step at once.

**The fire step.** It runs from `onModeChanged`'s hub branch (`Mode` became nil), or right after the click when already in the hub.
- Let `mode = playAgainMode`, then clear `playAgainMode = nil` before anything else.
- Fire `Net.Get("Queue_Request"):FireServer("Join", mode)` exactly once, only when all hold:
  - `mode` is a string;
  - `player:GetAttribute("Mode") == nil`;
  - `lobbyQueue == nil`;
  - the PlayAgain predicate holds and `not broken.PlayAgain`.
- Otherwise fire nothing: already queued or in a match means do nothing. There is no retry. If QueueActionGap ate the request, nothing is queued and nothing breaks.
- The server trusts nothing new. QueueService.Join validates the mode and that the player is not in a match.

**The PlayAgain client flag** is the module-local `playAgainMode: string?` above. It is never an attribute and never sent anywhere.

**Studio hook `_PlayAgainFired`:**

```lua
function Rewards._PlayAgainFired(command: string?, arg: any?): string   -- Studio only: assert(Config.IsStudio, ...)
```

- It is also a `BindableFunction` named `"_PlayAgainFired"`, parented to the Rewards ModuleScript. It is created in `Rewards.Init` only when `Config.IsStudio`, and its `OnInvoke` calls `Rewards._PlayAgainFired`. A Client chunk reaches it as `Players.LocalPlayer.PlayerScripts.Controllers.Rewards._PlayAgainFired:Invoke(...)`, so a chunk's fresh module copy is never the one read.
- **Commands:**
  - `nil` or `"state"`: answer only.
  - `"press"`: runs the button's own click handler when the button is shown. `pressed` in the answer says whether it was.
  - `"clear"`: empties the log.
  - `"break"`, with `arg` a boolean: `broken.PlayAgain = if arg then true else nil`. This is the PlayAgain control: no button, no fire, and the flag is cleared.
- **The answer** is `HttpService:JSONEncode` of `{ id = "C171PlayAgain", shown: boolean, pressed: boolean?, pending: string?, mode: string?, broken: boolean, fired: { { mode: string, inMatch: boolean, queued: boolean, at: number } } }`:
  - `fired` gets one entry per real `FireServer("Join", ...)` this module made, with `inMatch` (`Mode ~= nil`) and `queued` (`lobbyQueue ~= nil`) at that moment;
  - `pending` is `playAgainMode`;
  - `mode` is `lastMatchMode`.
- `id` matches MetaHarness's `clientEvidence { id, json }` check, so the JSON goes straight across.

**Unchanged:** MatchHud's title routing (it routes Hud_Title to `Rewards.ShowEnd` / `ShowEliminated`; fix round 1 changes only its InfoPanel label, section 3.2.8) and Hud (the legacy title, a fallback only). On the legacy fallback, with no Moments, there is no button. That is today's build, and acceptable (section 4).

### 3.9 Tests (`ServerStorage/VoxelTest/LoopHarness.luau` NEW, and `MetaHarness.luau`'s loader; Tests owner)

C171 goes in a new LoopHarness, because GameplayHarness is frozen.

```lua
function LoopHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () }): ()
```

**Init:**
- Asserts `Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest")`.
- With `Config.Loop.Enabled` and `Config.Explosives.Enabled` both false, it returns and adds nothing (as GameplayHarness does).
- Otherwise:
  - `script.Parent:SetAttribute("LoopMarks", 0)`;
  - `require(script.Parent:WaitForChild("BotHarness")).Extend({ checkIds = { "C171" }, checks = { C171 = fn }, handlers = handlers })`.

**Marks:** `Upgrades`, `Tiers`, `PlayAgain`, `Tnt`, in that order.
- A mark passes only when its control ran first and FAILED, and its real path then passed.
- A mark whose predicate is off answers `{ ok = false, error = "switch off" }` and never counts.
- **Attribute:** `ServerStorage.VoxelTest:SetAttribute("LoopMarks", n)`, the number of marks passed, 0 to 4.
- **`check C171`** passes when Upgrades, Tiers and PlayAgain passed, and also Tnt while `Config.Explosives.Enabled`. Wave 2 can therefore pass with Explosives off.

| Mark | Control (switched back in a pcall-protected finally step) | Real path asserts (design.md) |
|---|---|---|
| Upgrades | `BedWars._Break("Upgrades", true)`: `ShopService.Purchase(player, "keen")` is `"noentry"` | 20 Diamonds, Keen bought, 16 left; a second buy is `"rule"` with the `Owned` line; Wooden Sword `(20 + 5) * (1 - armour)`; a team without upgrades deals Wave 1's numbers; Forge: the team's Iron `gen.Interval` goes 1 to 0.667; Plating I: a bot's hit on the team is 8% less |
| Tiers | `BedWars._Break("Tiers", true)` with `Data.TierAt = { 8, 16 }`: no interval change, no "GeneratorTier" | with `Data.TierAt = { 8, 16 }`, Diamond/Emerald intervals change once at each step, one title and one "GeneratorTier" each |
| PlayAgain | the GM's Client chunk `Rewards._PlayAgainFired:Invoke("break", true)` before the start step: no button, no Join | the Join arrives once, with mode `"BedWars"`, after returning to the hub, never in a match |
| Tnt | `ExplosionService._Break("Prime", true)`: the placed TNT is an inert block (no `Data.Primed`, it breaks at once, nothing explodes) | as design.md's Tnt row: a break during the fuse is `"primed"`; after the fuse Wool is gone, Glass, End Stone (id `EndStone`, shown as "Bastion Stone") at 2 blocks (1.33 against its 2.5, section 2.3), the bed (BedAlive true) and map Grass stay; a bot 2 blocks away is damaged, credited to the player, and moves at least 3 studs; a bot 12 blocks away is untouched; a bot on 10 HP dies credited to the player. Fix round 2 (critic-fix1 #2, tests owner): a second placed End Stone, point-blank on top of the TNT (1 block: 2.67 > 2.5), is gone, so both halves of section 2.3's End Stone row are measured; an added assertion meets this floor |

**Commands** (`ServerStorage.VoxelTest.HarnessCall:Invoke(name, args)`, JSON back):
- `t171Mark { mark = "Upgrades" | "Tiers" | "Tnt", background = true? }` runs one server-only mark, control then real, in harness matches of its own (`MatchService.Start(mode, players, { Source = "harness", Data = ... })`), and closes them. It answers `{ ok, mark, pass, controlFailed, evidence }`.
- `t171PlayAgain { step = "start", control = boolean }`:
  - starts a harness Bed Wars match for the first Studio player and one bot, on teams of their own;
  - connects a Studio-only `Net.Get("Queue_Request").OnServerEvent` logger for that player, which records `{ action, modeId, inMatch = MatchService.GetMatch(player) ~= nil, at }`;
  - waits until the match is Playing;
  - then arms `task.delay(PLAY_AGAIN_END_AFTER, ...)`, which ends that match with the bot's team as winner (`match:End(...)`) only if it is still Playing, so the player sees "GAME OVER" and its Defeated moment. `PLAY_AGAIN_END_AFTER = 5` is an UPPER_SNAKE constant at the top of LoopHarness (rule 0.8). The delay gives the GM's Client chunk time to start polling before the title (section 11, issue 10);
  - answers at once, without waiting for the End: `{ ok, matchId, endsIn = PLAY_AGAIN_END_AFTER, closesIn = PLAY_AGAIN_END_AFTER + Config.EndScreenTime }`. Both times count from this answer.
- `t171PlayAgain { step = "check", control = boolean }` reads:
  - the logger;
  - `deps.Evidence.C171PlayAgain`, which the GM hands over with MetaHarness's `clientEvidence { id = "C171PlayAgain", json }`.

  The real path passes with exactly one `"Join"` with modeId `"BedWars"` and `inMatch == false`, plus evidence with `pressed == true`, one `fired` entry with `mode == "BedWars"`, `inMatch == false`, `queued == false`, and `pending == nil`. The control must fail that assertion. (Fix round 1, critic #3 / review-correctness-r0 #1: the client entry's `inMatch` and `queued` cannot be true, because Rewards records a fire only when both are false. They are a log, not a measurement. "Never in a match" is measured by the server logger's `inMatch`; "never while queued" rests on the code read. The tests owner may keep the two client terms or drop them from the assertion, and either form meets this contract.) Before answering, the check step:
  - disconnects the logger;
  - calls `QueueService.Leave(player)`, so no real match starts from the queue;
  - records the mark.

**The GM's PlayAgain walk:**
1. Client: `Rewards._PlayAgainFired:Invoke("clear")`, and for the control also `("break", true)`.
2. Server: `t171PlayAgain { step = "start", control = c }`.
3. Client, one chunk sent right after step 2's answer: poll `Rewards._PlayAgainFired:Invoke("state")` every 0.1 s until its `shown` is true, then call `Invoke("press")` once and return that answer. Stop polling after `endsIn + Config.Meta.MatchHud.EndMomentSeconds + 2` seconds; if `shown` never came true (the control, or a failure), call `Invoke("press")` once anyway, so the evidence records `pressed = false`. Never call `"press"` before `shown` is true on the real run, since a press on a hidden button records `pressed = false`. The button is visible for 3 s only (section 3.8), which is why the walk polls instead of timing one press.
4. Wait until `closesIn` seconds after step 2's answer, plus the return to the hub. The walk never presses the Lobby key: the return is the match's own close (section 11, issue 11).
5. Client: `Rewards._PlayAgainFired:Invoke("state")`.
6. Server: `clientEvidence { id = "C171PlayAgain", json }`.
7. Server: `t171PlayAgain { step = "check", control = c }`.
8. For the control, Client `("break", false)`, then repeat from 1 for the real run.

**MetaHarness loader** (BASE `r3w1\new`). This block goes after the GameplayHarness block (BASE lines 4883-4894). The header gains a LoopHarness line like GameplayHarness's (C171, `t171Mark` and `t171PlayAgain`, with `Config.Loop.Enabled` or `Config.Explosives.Enabled` on; a failure only warns):

```lua
local loop = script.Parent:FindFirstChild("LoopHarness")
if loop and loop:IsA("ModuleScript") then
	local loopStarted, loopError = pcall(function()
		(require(loop) :: any).Init({
			Evidence = clientEvidence,
			Mark = mark,
		})
	end)
	if not loopStarted then
		warn("[MetaHarness] LoopHarness failed to start", loopError)
	end
end
```

**Reruns for Wave 2:** BotHarness C08-C10 (plan "Verification").

### 3.10 Net (`ReplicatedStorage/Shared/Net.luau`, Contract owner, written: comments only)

The header now documents Wave 1's real server-to-client arguments:
- **`Combat_Knockback (velocity: Vector3, hold: true?)`**: the server asks for a held push. CombatService decides it, for a melee hit (Wave 1) and through `CombatService.Knockback` for a blast (Wave 3).
- **`Combat_Hit (victim, kind, armoured, attacker?, crit: true)`**: on a critical hit, the fifth argument is added only when the "Damage" event's `crit` is true. Any other hit sends today's four.

No name, no code and no other line changed. The NAMES list is identical.

## 4. Client file map

**What draws the elimination title and the end screen.** Read from the mirror (unchanged by Wave 1):
1. **The server** sends both as `Hud_Title`:
   - **Elimination:** `Match.Eliminate` sends `self:Title(player, headline or Config.Meta.MatchHud.Copy.Eliminated, subtitle or "Returning to the lobby...", ..., Config.Match.EliminateDelay)` (MatchService 422-446). Bed Wars passes `"ELIMINATED"`.
   - **End:** `Match.End` sends `"VICTORY!"`, `"DRAW"` or `"GAME OVER"` with the headline, for `Config.EndScreenTime - 1` (MatchService 557-587).
2. **`StarterPlayer/StarterPlayerScripts/Controllers/MatchHud.luau`** listens to `Hud_Title` (lines 720-743). It sends `MH.EndTitles[text]` to `Rewards.ShowEnd(text)`, and anything else to `Rewards.ShowEliminated(text, sub)` first. It falls back to a kill-feed line only when the moment is missing. It routes and draws no title.
3. **`StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau` draws both:**
   - `Rewards.ShowEnd` (lines 1222-1258) shows `Moments.Victory` or `Moments.Defeated` with `MH.EndTitles[title].Title`.
   - `Rewards.ShowEliminated` (lines 1262-1283) shows `Moments.Defeated` for `MH.EliminateTitles` headlines, except a mode's `MH.RespawnTitles`, for `Config.Match.EliminateDelay`.
   - `onModeChanged` (lines 1505-1521) hides both when `Mode` clears, which is the return to the hub.
   - The frames are `PlayerGui.Moments.Victory` and `PlayerGui.Moments.Defeated`, which MetaUI hands to `Rewards.Init` (MetaUI line 2854).
4. **`StarterPlayer/StarterPlayerScripts/Controllers/Hud.luau`** draws a generic legacy title only when MatchHud failed to bind (`Hud.EnableLegacy`), and skips end titles when the moments exist. It is a fallback, not the live path.
5. **`MetaUI.luau`** owns the Moments gui's `QueueFound` and `Notice`, not the end or elimination moments.

**The mode id:** the Player attribute `Mode` (section 3.8). Rewards already reads it.

**The client builder owns exactly:**
- `StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau`
- `ReplicatedStorage/Shared/Theme.luau`
- since fix round 1, `StarterPlayer/StarterPlayerScripts/Controllers/MatchHud.luau` (BASE the mirror), for the InfoPanel's Next label only (section 3.2.8)

Hud, MetaUI, ItemShop and ClientMain stay unchanged, and so does every MatchHud line outside `renderScoreboard` and the helper it calls. Optional Theme rows the client owner may add: `Theme.ItemShopIcons` rows for `keen`, `plating1`, `plating2` and `forge`, existing icon keys only. Without them, ItemShop draws the row's `Color` swatch. `tnt` has `Item = "TNT"`, so it uses `Item_TNT`, which exists in IconRects.

## 5. Owner table

| Owner | Files (mirror-relative) | New? |
|---|---|---|
| contract | `ReplicatedStorage/Shared/Config.luau` (BASE `r3w1\new`) | no |
| contract | `ReplicatedStorage/Shared/Net.luau` (comments only) | no |
| contract | `ROOT\contract.md` | NEW |
| contract | `ReplicatedStorage/Shared/Blocks.luau` (BASE the mirror; display text only: two Names, section 2.7; fix round 2 added Clay's) | no; fix rounds 1 and 2 |
| contract | `ReplicatedStorage/Shared/Items.luau` (BASE the mirror; display text only: one Name) | no; fix round 1 |
| contract | `ReplicatedStorage/Shared/MetaConfig.luau` (BASE the mirror; display text only: two Descs) | no; fix round 1 |
| bedwars | `ServerScriptService/Server/Modes/BedWars.luau` | no |
| bedwars | `ServerScriptService/Server/Services/ShopService.luau` (fix round 2 also: the purchase notice's words, sections 2.7 and 3.1) | no |
| combat | `ServerScriptService/Server/Services/CombatService.luau` (BASE `r3w1\new`) | no |
| client | `ReplicatedStorage/Shared/Theme.luau` | no |
| client | `StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau` | no |
| client | `StarterPlayer/StarterPlayerScripts/Controllers/MatchHud.luau` (BASE the mirror; `renderScoreboard` and its helper only, section 3.2.8; fix round 2: the phone form) | no; fix rounds 1 and 2 |
| explosives | `ServerScriptService/Server/Services/ExplosionService.luau` | NEW ModuleScript |
| explosives | `ServerScriptService/Server/Services/VoxelService.luau` | no |
| explosives | `ServerScriptService/Server/Main.server.luau` (BASE `r3w1\new`) | no |
| tests | `ServerStorage/VoxelTest/LoopHarness.luau` | NEW ModuleScript |
| tests | `ServerStorage/VoxelTest/MetaHarness.luau` (BASE `r3w1\new`; the loader block and its header line only) | no |
| tests | `ROOT\reports\tests.md` (the run sheet) | NEW |
| tests | `ROOT\testplay-checklist-w23.md` (the Waves 2+3 test-play checklist) | no; fix round 2 |

- **Fix round 2 (the Game Master's Workflow B3) owns only these:**

  | Owner | Files this round |
  |---|---|
  | contract | `Shared/Blocks.luau` (Clay's Name), `Shared/Config.luau` (no row moved this round: byte-identical to fix round 1's `new`), `ROOT\contract.md` |
  | bedwars | `Services/ShopService.luau` (the notice), and `Modes/BedWars.luau` only if a fix needs it |
  | client | `Controllers/MatchHud.luau` (the phone form) |
  | tests | `VoxelTest/LoopHarness.luau` (the point-blank End Stone), `ROOT\reports\tests.md`, `ROOT\testplay-checklist-w23.md` |

  Every other file of the table above is frozen this round at fix round 1's `new` byte for byte: Items, MetaConfig, Net, Theme, Rewards, CombatService, VoxelService, ExplosionService, Main and MetaHarness, and BedWars too (fix2-bedwars.md: not touched, `931f1917...`).
- **Frozen:** `ServerScriptService/Server/Services/FallService.luau`, `ServerStorage/VoxelTest/GameplayHarness.luau` and `ReplicatedStorage/Shared/KnockbackHold.luau` (Wave 1's fix rounds own them).
- **Unowned, so unchanged:** `Modes/Training.luau`, `Modes/SkyWars.luau`, `Modes/Duels.luau`, `MatchService.luau`, `MatchEvents.luau`, `QueueService.luau`, `AudioEvents.luau`, `AnimationCues.luau`, `InventoryService.luau`, `LoadoutService.luau`, `Bots/**`, `Hud.luau`, `MetaUI.luau`, `ItemShop.luau`, `Interact.luau`, `ClientMain.client.luau`, and every file this table does not name.
- **Fix round 1** moved `Shared/Blocks.luau`, `Shared/Items.luau` and `Shared/MetaConfig.luau` (display text only) to the contract owner and `Controllers/MatchHud.luau` (the Next label only) to the client owner. The combat and explosives files change this round only where a review issue names them.

## 6. Write order

This is design.md's order, with fix round 1's four writes added (0a to 0c first, 8b after the client UI write). Fix round 2 adds no write and moves none: its changes ride in 0a (Blocks), 3a (LoopHarness), 6 (ShopService) and 8b (MatchHud). Every prefix behaves like BASE, which is Wave 1 switched on, except that from 0a on the renamed items show their new names and from 6 on the purchase notice names the card's words (rule 0.1's one exception).

| Step | Write | Parent | ClassName |
|---|---|---|---|
| 0a | Blocks (two display Names, section 2.7; fix rounds 1 and 2) | `ReplicatedStorage.Shared` | ModuleScript (exists) |
| 0b | Items (one display Name; fix round 1) | `ReplicatedStorage.Shared` | ModuleScript (exists) |
| 0c | MetaConfig (two Descs; fix round 1) | `ReplicatedStorage.Shared` | ModuleScript (exists) |
| 1a | Config (Loop and Explosives off; the five insertions of 2.6) | `ReplicatedStorage.Shared` | ModuleScript (exists) |
| 1b | Net (comments only) | `ReplicatedStorage.Shared` | ModuleScript (exists) |
| 2 | **ExplosionService (NEW)** | `ServerScriptService.Server.Services` | ModuleScript |
| 3a | **LoopHarness (NEW, Studio only)** | `ServerStorage.VoxelTest` | ModuleScript |
| 3b | MetaHarness (the loader) | `ServerStorage.VoxelTest` | ModuleScript (exists) |
| 4 | CombatService (CanDamage, Knockback) | `ServerScriptService.Server.Services` | ModuleScript (exists) |
| 5 | VoxelService (SetPlaceHook, the primed refusal) | `ServerScriptService.Server.Services` | ModuleScript (exists) |
| 6 | ShopService (the ExtraCatalog lookup; fix round 2: the notice's words) | `ServerScriptService.Server.Services` | ModuleScript (exists) |
| 7 | BedWars | `ServerScriptService.Server.Modes` | ModuleScript (exists) |
| 8 (8a) | Theme, then Rewards | `ReplicatedStorage.Shared`; `StarterPlayer.StarterPlayerScripts.Controllers` | ModuleScript ×2 (exist) |
| 8b | MatchHud (the Next label, section 3.2.8; fix round 1) | `StarterPlayer.StarterPlayerScripts.Controllers` | ModuleScript (exists) |
| 9 | Main | `ServerScriptService.Server` | Script (`Main.server.luau`, exists) |
| 10 | LAST, the Game Master (below) | `ReplicatedStorage` (attributes); `ReplicatedStorage.Shared.Config` | attributes; ModuleScript |

There are two new scripts, both ModuleScripts: ExplosionService and LoopHarness. Fix round 1 adds no script; its four writes replace existing ModuleScripts. "Step 8" elsewhere in this contract means 8a, Theme then Rewards.

**Why each prefix is safe:**
- **0a to 0c (renames):** only player text changes. No id, number, require, instance or switch moves, and nothing in steps 1 to 10 reads the names except to show them (6's notice since fix round 2, at run time). They are switch-independent and publish-safe on their own, so a publish may carry them with or without the rest.
  - Blocks first: Items copies `block.Name` into the block item when it loads, so after 0a alone the shop and hotbar already show "Bastion Stone" and (fix round 2) "Fired Clay".
  - 0b and 0c are one text pair. Between them, the Apple Pouch and Medic cards still say "Golden Apple" while the item says "Glow Apple". Nothing breaks, but publish only with both landed.
- **1:** the new rows are unread, and the preview attributes are absent.
- **2:** nothing requires ExplosionService, and its module scope has no side effects.
- **3:** LoopHarness.Init adds nothing with both switches (and previews) off.
- **4:** the new exports are uncalled.
- **5:** no hook is set and nothing is primed.
- **6:** BedWars has no `ExtraCatalog` until 7, and after 7 it returns `{}`. (Fix round 2) The notice now says the card's words for every shop, switch or no switch; it reads only `Items`, already required, and is sent after the grant as before, so nothing a purchase decides moves. Between 0a and 6 the notice still says the old ids ("You purchased EndStone."), which is BASE's text.
- **7:**
  - the kiosk call is today's two-argument call;
  - `MeleeDamage` returns the default;
  - generators carry `Team`, which nothing reads while off;
  - the label test uses base intervals, equal to live ones;
  - no tiers run;
  - CanBuy's bot and team checks cannot match any entry a catalog offers.
- **8:** the predicate is off, so there is no button and no listener effect beyond keeping the last snapshot.
- **8b:** with Loop off the event is always nil, so the ModeTimer text is BASE's; with Loop on but before 7, BedWars sends no Next line, so it is BASE's too.
- **9:** `Config.Explosives.Enabled` is false at boot.

**Order dependencies once switched on:**
- 7 (ExtraCatalog purchases) needs 6.
- ExplosionService's Init (9) needs 5 (`SetPlaceHook`) and 4 (`CanDamage`, `Knockback`).
- The PlayAgain mark needs 8.
- 8b needs 1a (it reads `Config.Loop`, which a Config without the Loop table lacks: MatchHud would error at its first scoreboard). It shows a label only with 7's Next line.
- 0a to 0c need nothing and nothing needs them.

**Step 10 (Game Master, in Studio):**
- **10a. Wave 2 preview.** In Edit, under DevPlayLock, with no Source write: `ReplicatedStorage:SetAttribute("LoopPreview", true)`, then a new play session. Run C171 Upgrades, Tiers and PlayAgain, the BotHarness C08-C10 reruns and the test play. Clear the attribute when the window pauses or ends.
- **10b. Wave 2 switch.** One Edit chunk:
  - writes `Enabled = false, -- Wave 2's master switch: the Game Master writes it last, after C171's loop marks pass` as `Enabled = true, -- ...`;
  - runs `SetAttribute("LoopPreview", nil)`;
  - reads both back.
- **10c and 10d. Wave 3, the same pair:** `ExplosivesPreview`, then C171 Tnt, then the line `Enabled = false, -- Wave 3's master switch: a one-row write of its own, after C171's Tnt marks pass` as true, and clear the attribute. This may wait for a later publish.
  - **Precondition for 10c:** steps 1a to 9 have all landed and been read back. ExplosionService.Init asserts `CombatService.CanDamage`, `CombatService.Knockback` (step 4) and `VoxelService.SetPlaceHook` (step 5). If one is missing, Main's pcall warns `[Main] ExplosionService failed; TNT stays an inert block` and TNT stays inert, so the Tnt marks fail with that line in the output, never with a half blast (section 11, issue 15).
- **Clean-up and preflight** confirm both attributes are nil.
- **Rollback:**
  - during a preview, clear the attribute (no Source moved);
  - after a switch, write that one line back to `false`;
  - before any switch, revert the step-1 to step-9 writes in reverse order. Each prefix is safe.
  - Config (1a) is always reverted last of steps 1 to 9. Main (9), MatchHud (8b), Rewards (8), BedWars (7) and ExplosionService (2) index `Config.Loop` or `Config.Explosives`, so on a Config without those tables they would error (Main at boot, MatchHud at its first scoreboard). Reverse order keeps that from happening (section 11, issue 14).
  - The renames (0a to 0c) are independent of every other step. They may stay when the rest is reverted; to revert them too, write 0c, 0b, 0a back from `orig` in that order, before or after the rest. (Fix round 2) Reverting 6 puts BASE's notice back (ids) with the rest of ShopService; it needs nothing else.

### 6.1 Apply-time BASE check (every file)

Wave 1's fix rounds are still running while this prep waits. So `new` is only valid on top of the exact BASE it was built from. Before each write, the integrator compares the sha256 of Studio's current Source (or, before Wave 1 lands, the file BASE names) with the `orig` digest below:

- **Equal:** write `new` as it is, then read it back against the `new` digest.
- **Different:** do not write `new`, because it would silently revert the newer BASE. Refresh `ROOT\orig\<path>` from the new BASE and rebuild that one file from its anchors with its builder's script. Each script stops if an anchor is not found exactly once. Then re-run StyLua and Selene, and go back to the reviewer for that file.
  - Config: `python -I scratchpad\r3w2-contract-tools\build_config.py ROOT` (the five insertions of section 2.6; since fix round 1 with `EndStone = 2.5`).
  - Blocks, Items and MetaConfig: `python -I scratchpad\r3w2-contract-tools\build_renames.py ROOT` (the five strings of section 2.7; fix round 2 added Clay's anchor, and round 1's builder is `scratchpad\fix2-contract-work\build_renames.fix1.py`).
  - MatchHud: `python -I scratchpad\r3w2-client-build\build_matchhud.py ROOT` (the client owner's anchored hunks, section 3.2.8: critic #1's three in fix round 1, plus the phone form's one in fix round 2; fix1-client.md, fix2-client.md).
  - CombatService: `python -I scratchpad\r3w2-combat-tools\build_combat.py ROOT` (the three inserted blocks).
  - Theme and Rewards: `python -I scratchpad\r3w2-client-build\build.py ROOT`.
  - BedWars and ShopService: `python -I scratchpad\bedwars-build\build.py` (ROOT is written into the script), then, since fix rounds 1 and 2, `python -I scratchpad\r3w2-fix2-bedwars\tools\apply_fixes.py ROOT` (the guarded `tierAt` and the notice; build.py alone gives round 0's texts, fix2-bedwars.md ISSUES #1).
  - VoxelService and Main: the explosives owner's exact hunks (build-explosives.md). ExplosionService is new and has no BASE.
- Config is always applied by its anchors onto Studio's Config (section 2.6), even when the digests match, because Studio's Config carries `Gameplay.Enabled = true`.

Digests (sha256) as built, with `wc -l` line counts. Every `orig` equalled its BASE at 16:49 on 2026-11-23, again at 20:10 (fix round 1, the contract owner's check of all 14 `orig` files then present), and at 21:58 for Blocks, Items and MetaConfig (fix round 2, byte compares with the repo mirror). Fix round 2 moved the `new` of Blocks (this owner), ShopService (BedWars owner), MatchHud (client owner) and LoopHarness (tests owner; its row is copied here from `reports\fix2-tests.md`); every other row is fix round 1's, unchanged:

| File (mirror-relative) | BASE | orig sha256 | new sha256 | lines orig -> new |
|---|---|---|---|---|
| `ReplicatedStorage/Shared/Blocks.luau` (fix rounds 1 and 2) | mirror | `8f90e0e6c0aff738651275f95b0b1624026f88dd4fea209d2a5581c425441e90` | `45994343be147b67ce103f9da8cf47c2c136c06a11eb4aab91035c4fcee7fce0` (fix round 2: + "Fired Clay"; round 1's `new` was `6f7356b3...`) | 213 -> 213 |
| `ReplicatedStorage/Shared/Items.luau` (fix round 1) | mirror | `d93adec6ef9137ac6d571a55c5d393dedaf475d6fd162ff9251c85df952b9aad` | `d2ec46810ec562d423e896538bb811bd07f7ef31226124620bb6153f2ecfe31a` | 170 -> 170 |
| `ReplicatedStorage/Shared/MetaConfig.luau` (fix round 1) | mirror | `624447fb005dcf5b8facc82fbf96e2c508c9c07ed28919e7b3222aa3d602493d` | `ef770151f405ecaf408c4e203dae0fbd5bda4a81ec0ee39e2b8d452c9e6ac46b` | 3716 -> 3716 |
| `ReplicatedStorage/Shared/Config.luau` (rebuilt in fix round 1: `EndStone = 2.5`; round 0 `new` was `ab5f76be...`) | `r3w1\new` | `d9202b6dc77178edd771ece50bcc3200df54e9e6a199d2dfe2884658fad014dc` | `4bfda3443029384f8c765d4f2c1cf5c25027442acf3aaae8fde47f7795fb2f06` | 2816 -> 3033 |
| `ReplicatedStorage/Shared/Net.luau` | mirror | `c4aecd8879e57d4529b0a448e02f44780404d39d9c32b41e03a59ae117bb8c41` | `71e710268775cf35772ff2c12f55f4f9e21a01bd0a0ec04733135794dae6b749` | 153 -> 161 |
| `ReplicatedStorage/Shared/Theme.luau` | mirror | `0abd0fb73298dff3fd00c67d7f2cff69f72901f65d8081d176d545391a0ef270` | `4c75546192a35976f8a2b13adb2c34c6f48b61f611abc9354326f9c11d152105` | 2556 -> 2579 |
| `ServerScriptService/Server/Main.server.luau` | `r3w1\new` | `6834d162f46ca581960bbcf43945f761b11e88332c046836e805f771efdae17f` | `16f93902116a4902e19d36d37cca882b22572f04fa174987ac5e4b8512d73565` | 263 -> 278 |
| `ServerScriptService/Server/Modes/BedWars.luau` (rebuilt in fix round 1 by its owner: `tierAt`'s IsStudio guard; round 0 `new` was `574d4829...`, 854 lines) | mirror | `0c3f98c643df2b4c69c1090b8f32cba183a0f6f986b7fcf649128938a0e07247` | `931f1917751e977f27e7ce3fd2935cc3c9aab9f1218cc721dbf745c8e6bea790` (fix1-bedwars.md) | 568 -> 855 |
| `ServerScriptService/Server/Services/CombatService.luau` | `r3w1\new` | `29854e052184f595c20dd460b0070498fd86e643e725d1cffd6baa7947a18773` | `ec986291fe278c6c60e361b9ef3589027a906b4cdee70832430243731f1645c6` | 528 -> 581 |
| `ServerScriptService/Server/Services/ShopService.luau` (fix round 2: the notice, BedWars owner) | mirror | `4b0f06dd6ef1c64b3820e9127e3b99faa10fdbca0a4ecb81ca0c78f3275e2039` | `a6a80b6bc846fe73127e0a92408138539a9145e711be5dcdb659f0765d52f529` (fix2-bedwars.md; round 1's `new` was `62b4b32f...`, 271 lines) | 260 -> 274 |
| `ServerScriptService/Server/Services/VoxelService.luau` | mirror | `48b23d0be02a3b4baa617bcd8077e9a8c99c064e68c04007b7991057c29d6b10` | `e111f6d3e4e72dbf14a417238c36896db3f756422684677a09f448b050cdceb4` | 610 -> 637 |
| `ServerScriptService/Server/Services/ExplosionService.luau` | NEW | none | `8d6f4f2adece3b12bddb0331fc819b24f32fa42bbd4fd579097df6b0317951fb` | 0 -> 320 |
| `StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau` | mirror | `dfb08ac130cb167a250d00588c19b12267719158ae931ec593a8a7a7e49ee643` | `e323558ded8a7d0eb8fa379292043858939875dd846c405952a944a27efcbb39` | 1764 -> 1975 |
| `ServerStorage/VoxelTest/LoopHarness.luau` (fix round 2, tests owner; copied from fix2-tests.md) | NEW | none | `b1697c6cf9b0c601cca4b522a0d80f27bbe63596080ff55c97244d1f6898d6c7` (the point-blank End Stone; round 1's was `f28e44d8...`, 2334 lines) | 0 -> 2339 |
| `StarterPlayer/StarterPlayerScripts/Controllers/MatchHud.luau` (fix rounds 1 and 2, client owner) | mirror | `7c111b8f35bd1bb6e8f435ec78dd98dbdc5cc069355b65ce1c910a353a606a93` | `127b124293dcb518f881848bc970f931e03678040df1cb06542c0beded2877c3` (fix2-client.md: the phone form; round 1's `new` was `0e4b4bad...`, 799 lines) | 768 -> 805 |

- The tests owner's LoopHarness (NEW) and MetaHarness (BASE `r3w1\new`, sha256 prefix `f71c217c4711a07d`) add their rows when they are built.
- Fix round 1 runs its owners side by side, so the client's, the tests' and any other owner's rebuilt `new` digests are in their own fix1 reports, not here. The integrator's regenerated chain is the one set of digests the apply uses.
- **Fix round 2** runs its owners side by side too. The Blocks row is this owner's. The ShopService, MatchHud and LoopHarness rows were copied from fix2-bedwars.md, fix2-client.md and fix2-tests.md, and each equalled its file on disk at 22:10. MetaHarness's row stays fix1-tests.md's (unchanged, and repeated in fix2-tests.md). `apply\check.mjs` reads this table first and then `reports\fix1-tests.md`, and the first row per path wins, so the LoopHarness row above already overrides fix1-tests.md's stale `f28e44d8...`. Pointing check.mjs at `reports\fix2-tests.md` as well (fix2-tests.md ISSUES #2) is still the cleaner fix (section 11.4).

### 6.1.1 The delta route (fix round 2): round 1's S16 to this round's S16

A Studio agent is applying round 1's W01-W16 now. It leaves Studio at round 1's S16 (161 / 2484654496), switched off, unlocked, previews nil. So this round ships two routes: the full chain from S0 (section 6, every file's `orig` above), and a delta from round 1's S16. On the delta, a write's "before" is round 1's `new` (Studio holds it after round 1's W-calls), never BASE, and its "after" is this round's `new`:

| W | Step | Script | Owner | Studio before (round 1's `new`, sha256) | after (this round's `new`, sha256) | The change |
|---|---|---|---|---|---|---|
| 1 | 0a | `ReplicatedStorage.Shared.Blocks` | contract | `6f7356b3b59172f75149882958048b0eaa4eb68f26ed8b6a023481b9f388876a` (5168 bytes) | `45994343be147b67ce103f9da8cf47c2c136c06a11eb4aab91035c4fcee7fce0` (5165 bytes, 213 lines by `wc -l`) | one line, 46: `Name = "Hardened Clay",` -> `Name = "Fired Clay",`; line count unchanged |
| 7 | 3a | `ServerStorage.VoxelTest.LoopHarness` | tests | `f28e44d827eb510b98749195c58200e15b767d5ca8a5a7f4a5f73bfae8173206` (83492 bytes, fix1-tests.md) | `b1697c6cf9b0c601cca4b522a0d80f27bbe63596080ff55c97244d1f6898d6c7` (84024 bytes, 2339 lines; fix2-tests.md) | the point-blank End Stone (critic-fix1 #2) |
| 11 | 6 | `ServerScriptService.Server.Services.ShopService` | bedwars | `62b4b32ffb1287835111ca0f41e30971241473a331f468a0402425cd568067d5` (8778 bytes) | `a6a80b6bc846fe73127e0a92408138539a9145e711be5dcdb659f0765d52f529` (9045 bytes, 274 lines; fix2-bedwars.md) | the notice (section 2.7): two hunks, three lines added after round 1's line 213 and the expression on its line 217 changed |
| 15 | 8b | `StarterPlayer.StarterPlayerScripts.Controllers.MatchHud` | client | `0e4b4bad9c986cdaee37ddf087efcb72a8ac216c2f9fab16d2670bba3c3adfeb` | `127b124293dcb518f881848bc970f931e03678040df1cb06542c0beded2877c3` | one hunk, round 1's lines 451-454 -> 451-460 (fix2-client.md) |

- **Every other write** (W02 Items, W03 MetaConfig, W04 Config, W05 Net, W06 ExplosionService, W08 MetaHarness, W09 CombatService, W10 VoxelService, W12 BedWars, W13 Theme, W14 Rewards, W16 Main) does not move: its `new` is fix round 1's byte for byte, so the delta writes nothing there and only reads its digest back.
- **Config does not move** (no row changed this round; `new` is still `4bfda344...`), so the delta never writes Studio's Config. Wave 1's switch line, the Loop and Explosives switch lines (both `false`) and any retuned row stay exactly as Studio has them, and the switch calls' anchors are unchanged.
- **The delta is hunk-based**, as Wave 1's fix-4 delta was: each moved script gets its exact old-to-new hunks with a unique anchor in round 1's text (Blocks: `def("Clay", {\n\tName = "Hardened Clay",\n`, once in round 1's `new`, absent from this round's), its own lib version, a claim at round 1's S16, the writes, an undo back to round 1's S16, a replay and tamper controls. The integrator builds it; this contract fixes only the before and after texts.
- **Order on the delta:** the moved writes in write order (W01, W07, W11, W15). No moved write depends on another: Blocks' Name is read at run time, the notice reads `Items` (already there), MatchHud's phone form reads `UIKit` (already required), and LoopHarness is Studio-only. Every delta prefix therefore behaves like round 1's S16 except for the display text already landed, and its undo is the strict reverse.
- Rebuilding any file changes its `new` digest. The reviewer's pass covers the rebuilt digest, never this table's.
- Wave 1's fix round 4 rewrites `ReplicatedStorage/Shared/KnockbackHold.luau` (`r3w1\fix4\new`), which no Wave 2 or 3 file owns. Its API (`Apply(root, kb, rows?)`, `Clear`, `Held`) is unchanged, and CombatService's `heldKnockback` is the only Wave 3 path into it. The Tnt mark's "moves at least 3 studs" runs on whichever KnockbackHold Studio holds, so it should run after that fix lands.

### 6.2 What each write's check is (no offline strict check exists)

No Luau type checker ran offline: `pipeline/vendor` has StyLua, Selene and Rojo only, and the unverified `luau-analyze.exe` in the scratchpad was rightly not executed. So:
- **After each write:** read back the digest, `--!strict` on line 1 and the last 10 lines, then `get_console_output`. Clear any error the write caused before the next write.
- **Transient analysis flags are expected.** Studio's Script Analysis may flag a cross-file name that a later step adds: ExplosionService (2) and LoopHarness (3a) name CombatService's and BedWars' new exports before steps 4 and 7. Every prefix is still safe at run time (section 6). So strict analysis is judged once, after step 9, never between steps.
- **Behaviour** is proved by C171 and the reruns under the previews (step 10), not by analysis (section 11, issues 9, 12 and 16).

## 7. How Training and Sky Wars are kept out of the Upgrades rows and TNT

1. **Training's catalogues** are `table.clone(BedWars.ShopCatalog)` plus its own `upgradeRows` (Training lines 78-81), and its kiosks pass `BedWars.ShopCatalog` and `upgradeRows` explicitly (lines 165-176).
   - The Upgrades rows and TNT exist only in what `BedWars.ExtraCatalog(match)` returns, never in `Config.Modes.BedWars.ShopCatalog` or `BedWars.ShopCatalog`.
   - Training's Mode has no `ExtraCatalog`, so ShopService's lookup never reaches them there.
2. **Training's `CanBuy`/`GrantPurchase`** delegate to BedWars for entries without `Upgrade` (Training's own key).
   - BedWars' team branch keys on `entry.TeamUpgrade` (a different field, which Training's rows never have) and on `match.Mode.Id == "BedWars"`.
   - The bot check matches only `TeamUpgrade` or the id `"tnt"`, which no Training entry has.
3. **Training's `MeleeDamage`** is its own (Training lines 372-383) and never calls BedWars'.
4. **Training's generators** come from `BedWars.AddGenerator` with four arguments (`Team = nil`), so Forge never matches them. Training's Tick calls `BedWars.TickGenerators`, not `BedWars.Tick`, so tiers never run there. The label rule gives Training today's text.
5. **TNT anywhere but Bed Wars is inert.** `explosivesOn` is false for Training (not a `Modes` row) and for Sky Wars, Duels, TNT Run, Spleef and Murder Mystery (no `Explosives` row). A TNT that reaches a hotbar there anyway (Training's give panel, any chest) is placed as the inert block it is today, and breaks like one.
6. **Sky Wars chests** (IslandLoot and CenterLoot, shared by Training's chest) contain no TNT, and no row changes.

## 8. Names, attributes and events in one place

| Name | Kind | Writer | Readers |
|---|---|---|---|
| `Config.Loop` / `Config.Explosives` rows | Config | Contract | BedWars, ShopService (through BedWars), ExplosionService, Main, Rewards, MatchHud (fix round 1), LoopHarness |
| `Config.Loop.Enabled`, `.Tiers.Enabled`, `.Tiers.Line` (and through the line, each step's `Name` and `SuddenDeathName`) | Config rows | Contract | BedWars (builds the Next line), MatchHud (the ModeTimer's event, section 3.2.8; fix round 1) |
| `Shared.Blocks.EndStone.Name = "Bastion Stone"`, `Shared.Blocks.Clay.Name = "Fired Clay"` (fix round 2), `Shared.Items.GoldenApple.Name = "Glow Apple"`, `Meta.Upgrades.Rows.ApplePouch.Desc`, `Meta.Classes.Rows.Medic.Desc` | display text (fix rounds 1 and 2, section 2.7) | Contract | Items (block items), ShopService `catalogPayload` and (fix round 2) its purchase notice, ItemShop, Hotbar, TrainingPanel, MetaUI, Rewards: all at run time, none by literal |
| `Hud_Notice` "You purchased <the card's words>." (existing remote and payload shape; fix round 2 changes only the words) | server to client notice | ShopService.purchase | MatchHud (the in-match feed), MetaUI, Hud (legacy), and the Studio probes CutsceneProbe and TrainingProbe, none of which pins the purchase text |
| `ReplicatedStorage` attributes `LoopPreview`, `ExplosivesPreview` | `true` or nil; Studio only | the Game Master in Edit (step 10) | Config, once at load, only in Studio |
| `Config.ShopEntry.TeamUpgrade: string?`, `.Level: number?` | type fields | BedWars (ExtraCatalog) | BedWars CanBuy/GrantPurchase |
| `Mode.ExtraCatalog(match) -> { ShopEntry }` | mode hook | BedWars | ShopService.purchase, BedWars Build |
| `team.Data.Upgrades: { [string]: true }?` | team record | BedWars GrantPurchase | BedWars, LoopHarness |
| `gen.Team: string?` on `match.Data.Generators[i]` | generator record | BedWars addGenerator | BedWars (Forge), LoopHarness |
| `match.Data.TierAt: { number }?` | match data (Studio, `StartOptions.Data`) | LoopHarness | BedWars |
| `match.Data.TiersDone: number?` | match data | BedWars | BedWars, LoopHarness |
| `Mode.MeleeDamage(match, attacker, victim, itemId?) -> number?` (BedWars) | mode hook (existing CombatService hook) | BedWars | CombatService.attack |
| `BedWars._Break("Upgrades" \| "Tiers", on)` | Studio control | LoopHarness | BedWars |
| `CombatService.CanDamage(attacker, victim) -> boolean` | export | Combat | ExplosionService |
| `CombatService.Knockback(victim, velocity, opts?)`, `CombatService.KnockbackOptions` | export, type | Combat | ExplosionService |
| `VoxelService.SetPlaceHook(fn?)`, `VoxelService.PlaceHook` | export, type | Explosives | ExplosionService.Init |
| `record.Data.Primed: boolean?` | voxel record data | ExplosionService | VoxelService.handleBreak, ExplosionService |
| VoxelService reason `"primed"` | server-only reason | VoxelService | LoopHarness |
| `ExplosionService.Init()`, `.Prime(match, placer, record)`, `._Break("Prime", on)` | exports | Explosives | Main, VoxelService (as the hook), LoopHarness |
| MatchEvents `"GeneratorTier" { match, step: number, diamond: number, emerald: number }` | server bus (NEW) | BedWars | LoopHarness |
| MatchEvents `"TeamUpgrade" { match, team: string, upgrade: string, buyer: Participant }` | server bus (NEW) | BedWars | LoopHarness |
| MatchEvents `"Explosion" { match, placer, position: Vector3, broken: number, hit: number }` | server bus (NEW) | ExplosionService | LoopHarness |
| MatchEvents `"BlockChanged"` Break from a blast (existing shape: `{ match, actor, kind = "Break", blockId, position }`) | server bus | ExplosionService | AudioEvents (Block_Changed, Wave 1's debris) |
| MatchEvents `"Damage"` with `source = "explosion"`, `itemId = "TNT"` (existing shape) | server bus | CombatService.Damage, called by ExplosionService | AnimationCues, harnesses; AudioEvents ignores non-melee |
| MatchEvents `"Knockback" { victim, attacker? }` (existing; attacker may now be nil) | server bus | CombatService | AnimationCues |
| Player attribute `Mode` (existing) | string | MatchService | Rewards (remembered mode) |
| `Queue_Request ("Join", modeId)` (existing, unchanged) | RemoteEvent, client to server | Rewards (new caller), MetaUI, ModeStatues | QueueService (gap, type, length, known mode, not in a match) |
| `Lobby_Snapshot` (existing, unchanged) | RemoteEvent, server to client | QueueService | Rewards (new listener: `Modes[].Id`, `MyQueue`) |
| `Moments.<Victory\|Defeated>.PlayAgainButton` | client TextButton, run time | Rewards | the player; `_PlayAgainFired("press")` |
| `Rewards._PlayAgainFired(command?, arg?) -> string` and the BindableFunction `Controllers.Rewards._PlayAgainFired` | Studio hook | Rewards | the GM's Client chunk, then `clientEvidence { id = "C171PlayAgain" }` |
| `ServerStorage.VoxelTest` attribute `LoopMarks` | number 0..4 | LoopHarness | the Game Master, `check C171` |
| Harness commands `t171Mark`, `t171PlayAgain`, `check C171` | HarnessCall | LoopHarness | the Game Master |

## 9. Schema, assets, gates, kid safety

- **Schema:** no saved data changes. Team upgrades, tiers, the flag and TNT live in the match or the client. The schema-guard baseline should come back UNCHANGED.
- **Assets:** none new. TNT's block, art and icon (`Item_TNT`) exist. No sound row is added.
- **Remotes:** none new, and no argument change. One new client caller of `Queue_Request("Join")`, already rate-limited and validated (R1 to R3 hold). E5 holds through the existing limiters.
- **Money:** no Robux anywhere. Upgrades cost Diamonds and TNT costs Gold, both in-match resources. No product id, no `ProcessReceipt` and no PolicyService call.
- **Kid safety:**
  - no free text, and no name-your-thing;
  - the button only rejoins a queue the player already chose;
  - the upgrade prices show in the shop as today;
  - TNT is a mechanic with our own numbers; it was already a block row.
  - fix round 1 replaces the two borrowed item names with our own ("Bastion Stone", "Glow Apple"); no id, price or odds move.
  - fix round 2 replaces the last one ("Fired Clay" for "Hardened Clay") and makes the purchase notice say the card's words; fixed server strings, no free text, no id, price or odds move.

## 10. Decisions this contract makes beyond design.md

1. **The ShopEntry type is Config's.** design.md puts it at "ShopService about 16-26", but ShopService only aliases `Config.ShopEntry`. `TeamUpgrade` and `Level` are added in Config, lines 16-26 there.
2. **`Config.Loop` replaces the plan's `Config.TeamUpgrades`.** design.md, the newer brief, groups Upgrades, Tiers and PlayAgain under `Loop`, and this follows it.
3. **`Mode.ExtraCatalog` is a function of the match, not a table.**
   - It is read at each purchase, so `_Break("Upgrades")` and the predicates act at once.
   - It needs no module-load decision, which would freeze the switch at require time.
4. **BedWars' `Mode.MeleeDamage` is always defined,** and off it returns CombatService's default with the identical expression. design.md said "defined only while switched on". A require-time definition would freeze the switch and break the read-at-use rule. The control would also lose its effect.
   - The hook already exists with the signature `(match, attacker, victim, itemId?)`, so CombatService needs no change for it. The task text's `MeleeDamage(attacker, victim, item, base)` matches no BASE code.
5. **Rows added beyond design.md,** so that no builder writes a magic number or a hard-coded string:
   - `Loop.PreviewAttribute` and `Explosives.PreviewAttribute` (decision 6);
   - `Upgrades.Copy` (Bought, Owned, NeedsFirst, Seconds);
   - the forge row's `Resources`;
   - each tier step's `Name`;
   - `Tiers.TitleSeconds`, `Tiers.Line` and `Tiers.SuddenDeathName`;
   - `Explosives.Block`, `DamageSource`, `FlashColor`, `FlashMaterial` and `RayStepBlocks`.
6. **Studio previews of both master switches,** Wave 1's decision 10 applied again.
   - Without them, C171 could only run after the final writes. ExplosionService's init and the client's PlayAgain read their switch at boot, on their own side.
   - So any publish inside the test window would have shipped untested features.
7. **The "Next:" line replaces the "Sudden Death in" line** in the same slot while tiers are on. It ends on Sudden Death, so the scoreboard keeps its length and its parse (MatchHud's InfoPanel reads the lines).
   - design.md's "runs Tier II, then Tier III, then Sudden death" describes one line. A second line beside "Sudden Death in" would repeat it.
   - On the live HUD this makes the InfoPanel timer count to the next event (section 3.2.8).
8. **Generator labels test the base interval for the countdown.** Tier III's Diamond at 15 s would otherwise drop under `CountdownFrom = 20` and lose its countdown, which would read as the generator breaking.
9. **Controls are `_Break` overrides, never Config writes** (Wave 1 rule 0.7). design.md's "Loop off" controls are `BedWars._Break("Upgrades")`, `BedWars._Break("Tiers")` and the client hook's `"break"`.
10. **Bots are refused team upgrades and TNT in `CanBuy`.** That holds as well as the brains never asking.
11. **Team effects:**
    - Plating is the highest owned level, not a sum.
    - Keen is a sum, though only one row exists.
    - Forge is applied to the generator records at purchase, so the mark reads `gen.Interval` directly.
12. **Blast details design.md left open:**
    - blocks are decided on the world before the blast;
    - another primed TNT in range keeps its fuse (no chain);
    - the throw does not fall off with distance;
    - the placer's own damage has no attacker;
    - armour applies, plating does not;
    - `CanDamage` needs the placer in the match but not alive;
    - teammates are neither hurt nor thrown;
    - a placer who left hurts nobody, though his blast still breaks blocks.
13. **The flash uses Material and Color.** TNT's texture tint is white, so a colour change alone would not show.
14. **`CombatService.Knockback`** defaults `held` to Wave 1's Knockback predicate and fires the existing "Knockback" event, with attacker possibly nil.
15. **New MatchEvents** "GeneratorTier", "TeamUpgrade" and "Explosion" give C171 evidence without reading private state.
16. **C171 lives in a new LoopHarness,** because GameplayHarness is frozen. The PlayAgain mark is a two-step server command with a GM-driven client walk, and its client evidence goes through MetaHarness's existing `clientEvidence`. A server harness cannot press a client button, and a Client chunk gets a fresh module copy, hence the BindableFunction.
17. **The client builder owns Rewards.luau, not MatchHud or Hud.** Rewards alone draws both titles on the live path, and already knows the mode and the return to the hub. MatchHud only routes; Hud is a fallback with no button. (Fix round 1 adds MatchHud to the client owner for the InfoPanel's Next label only, decision 21. The titles stay Rewards'.)
18. **Main.server had no Wave 1 placeholder** for ExplosionService. The guarded block in section 3.7 is new.
19. **End Stone's resistance is 2.5, not design.md's 3 (fix round 1, critic #9).** With `Power = 4` and `RadiusBlocks = 3`, the strongest blast a block can take is 2.67, at one block. At 3, End Stone could never break and would only fail to shield what lies behind it, so it read as a third immune block beside Glass and Obsidian. At 2.5 it breaks only when the TNT touches one of its faces, and never at the edge, the corner or 2 blocks out (section 2.3's table), which is what the plan's "End Stone resists" means next to "Glass and Obsidian are immune". It is one Config row and a retune: no code reads the number.
20. **The two borrowed item names are renamed unconditionally (fix round 1, critic #11 / review-security-r0 #2).** "End Stone" becomes "Bastion Stone" and "Golden Apple" becomes "Glow Apple", the Game Master's names (review-security-r0 #2's "Pale Stone" was an example, not taken). It is rule 0.1's one stated exception: the text is ours, publish-safe and switch-independent, and a switch would only keep a borrowed name live for longer. Only the display text moves (section 2.7), so every id, icon, Config row and pin stays. The renames go first in the write order (0a to 0c).
21. **MatchHud shows the next event on the live HUD (fix round 1, critic #1, the Game Master's option (a)).** Contract 11.1 #1 had accepted and deferred this because MatchHud was outside the owner table. The live HUD binds whenever `StarterGui.HubHud` exists, so without it B2's Next line never reached players: the InfoPanel timer would count to 0:00 at 4:00 and 8:00 with no word of what came. The rule reads `Tiers.Line` itself, so the words stay Config's and the build before is exact while Loop or Tiers is off (section 3.2.8).
22. **The last borrowed shop label goes, and the notice says the card's words (fix round 2, critic-fix1 #6 and #1 option (a)).** Clay's "Hardened Clay" becomes "Fired Clay", the Game Master's name: with End Stone and Golden Apple gone it was the last label among the shop's six blocks that another game's shop uses, so the decision 20 reason holds for it too, and a later rename would only be another wave's write to the same line. And ShopService's purchase notice names the card's words instead of an item id, since BASE's notice was the most frequent string still carrying the retired names ("You purchased EndStone.", "You purchased GoldenApple.") right after a card that said otherwise. Both are rule 0.1's one exception (display text in our own words, switch-independent, publish-safe); no id, number, remote or argument moves (section 2.7).

## 11. Builders' requests and cross-owner issues (the contract-requests pass)

**Config requests:** none were made. `Config.luau` and `Net.luau` were unchanged by this pass. (Fix round 1 later rebuilt Config with one row moved, so section 6.1's Config digest is now fix round 1's; section 11.3. Fix round 2 moved no Config row; section 11.4.) Every row a builder reads exists already.

Each issue below has a decision. **CONFIRMED** means the contract already said so and a check was made. **AMENDED** means this pass changed the contract text. **ACCEPTED** means a known limit ships as it is. **DEFERRED** means it goes to the Game Master's `next_planned` for a later wave. No decision here changes a cross-file name, a remote, a payload or a Config row.

| # | From | Sev | Issue | Decision | Acts |
|---|---|---|---|---|---|
| 1 | bedwars | MEDIUM | The live HUD drops the "Next:" line's words | ACCEPTED + DEFERRED; superseded in fix round 1 (11.3 #1: MatchHud owned, AMENDED 3.2.8) | client owner, fix round 1 |
| 2 | bedwars | LOW | AudioHarness aDamageCheck ignores Keen and Plating | ACCEPTED | none |
| 3 | bedwars | LOW | Shop rows carry no Blurb | DEFERRED | GM: next_planned (shop + client) |
| 4 | bedwars | LOW | BedWars repeats CombatService's default melee expression | ACCEPTED + DEFERRED | reviewer check; architect later |
| 5 | bedwars | LOW | The TNT row lives in BedWars' ExtraCatalog | CONFIRMED | reviewer |
| 6 | combat | MEDIUM | NoKnockback is the caller's check | CONFIRMED | reviewer |
| 7 | combat | MEDIUM | CombatService's BASE may move under Wave 1's fix round | AMENDED (section 6.1, every file) | integrator |
| 8 | combat | LOW | Knockback's parameter is `velocity` | AMENDED (sections 3.3, 8) | none |
| 9 | combat | LOW | No offline strict check | AMENDED (section 6.2) | GM |
| 10 | client | MEDIUM | The button is visible for 3 s, not 8 | ACCEPTED + AMENDED (sections 3.8, 3.9) | tests owner; GM walk |
| 11 | client | LOW | A Join right after the Lobby key can fall in QueueActionGap | ACCEPTED + DEFERRED | GM: next_planned (optional) |
| 12 | client | LOW | No offline strict check | AMENDED (section 6.2) | GM |
| 13 | explosives | MEDIUM | BedWars must keep explosivesOn, the TNT row and the bot refusal | CONFIRMED | reviewer |
| 14 | explosives | LOW | Main's guard needs Config first; rollback order | CONFIRMED + AMENDED (section 6) | integrator |
| 15 | explosives | LOW | ExplosionService.Init needs steps 4 and 5 | CONFIRMED + AMENDED (section 6, 10c) | integrator |
| 16 | explosives | LOW | Transient Script Analysis flags between steps 2 and 4 | AMENDED (section 6.2) | GM |

### 11.1 Decisions with their reasons

1. **The live HUD's "Next:" line (ACCEPTED, DEFERRED; superseded in fix round 1 by 11.3 #1, which takes this item's own follow-up now).** Decision 7 stands, and no workaround goes into BedWars this wave.
   - **Why not in BedWars:** MatchHud's `renderScoreboard` (mirror 376-423) reads a `key: value` line that holds no `m:ss` as a team row. A separate "Next: Tier II" line would therefore draw as a false team. It also keeps only the first `m:ss` line, so putting "Sudden Death in" first would hide the tiers from the live HUD altogether.
   - **What players see with Tiers on:** the live timer counts down to the next event. When it reaches 0:00, the tier's title ("Generators upgraded", "Diamond II and Emerald II") names that event. The legacy sidebar shows the whole line.
   - **Follow-up (client owner, later wave):** `renderScoreboard` keeps the timer line's leading words as a label, for example "Bed Wars · Tier II 3:42". That also fixes Wave 1's Sky Wars "Refill in". No Config row is needed: `Tiers.Line` and each step's `Name` already carry the words.
2. **AudioHarness aDamageCheck (ACCEPTED).** No change.
   - AudioHarness is unowned this wave.
   - Its matches never buy upgrades, and bots are refused them (section 3.6). So with Loop on, its hits are still Wave 1's numbers.
   - A future mark that mixes team upgrades with AudioHarness must extend `aDamageCheck` first (tests owner).
3. **No Blurb in the shop row (DEFERRED).** `catalogPayload` stays unchanged (section 3.1).
   - **Why it can wait:** the cost is in-match Diamonds (no Robux), the price shows, the names say what they touch (Blades, Plating, Forge), and the Blurb reaches the whole team in the purchase title.
   - **Why not now:** the payload is shared by every mode's shop, and ItemShop is unowned this wave.
   - **Follow-up:** a payload field taken from the row's `Blurb`, plus an ItemShop line (ShopService and client owners, with a contract row).
4. **BedWars repeats the default melee expression (ACCEPTED, DEFERRED).** Decision 4 stands.
   - **Checked:** BedWars line 449, `if item and item.Damage then item.Damage else Config.FistDamage`, is the same expression as CombatService line 319. The reviewer keeps them equal; any later change to one changes both.
   - **Follow-up (architect):** CombatService passes its default to the hook as a fifth argument, and hooks that ignore it keep working. It is not done now because the attack path and other modes' hooks are outside this wave's owner table.
5. **The TNT row in ExtraCatalog (CONFIRMED).** Sections 3.2.1, 3.2.3 and 3.6 govern, and "only under the Upgrades predicate" in the task text was the outlier.
   - The two parts are independent: the Upgrades rows need the Upgrades predicate and `not broken.Upgrades`, and the TNT row needs `explosivesOn(match.Mode.Id)`.
   - So a Wave 2 publish (Loop on, Explosives off) sells no TNT, and Wave 3 can be switched on by itself.
   - The kiosk's list is fixed at Build, so the TNT row shows only in a session where `ExplosivesPreview` (or the switch) was on at Config load, which is how step 10c runs it.
6. **NoKnockback is the caller's check (CONFIRMED).** It is in `r3w2\new` ExplosionService line 215: `if not match.Mode.NoKnockback then` wraps the `CombatService.Knockback` call at 219. The reviewer confirms it in the final file.
7. **BASE drift (AMENDED).** The combat owner's rule now covers every file (section 6.1): compare digests at apply time, write `new` only on an equal BASE, and otherwise rebuild from the anchors.
   - At 16:49 every `orig` equalled its BASE. CombatService in `r3w1\new` still hashes `29854e05...`.
   - Wave 1's fix round 4 changes KnockbackHold and the GameplayHarness crit timeline, and its report says CombatService is unchanged. The check stays mandatory all the same.
8. **`velocity`, not `vector` (AMENDED).** Sections 3.3 and 8 now say `velocity`. The parameter is positional, so no caller changes and no name crosses a file.
9. **No offline strict check (AMENDED).** Section 6.2: a read-back and `get_console_output` after each write, strict analysis judged once after step 9, and behaviour proved by C171.
10. **The 3-second button (ACCEPTED, AMENDED).** The button lives with its title, and `ShowSeconds` is the cap (section 3.8). That is design.md's wording, so no Config row changes.
    - **The walk is made robust:** in section 3.9, `t171PlayAgain` "start" now ends the match `PLAY_AGAIN_END_AFTER = 5` seconds after Playing and answers at once. The GM's step 3 polls `"state"` until `shown`, then presses. A press can no longer miss the window because of MCP latency.
    - **For real input** (the computer-player's "use Play again"): click within 3 s of the GAME OVER or ELIMINATED title.
    - **If Aiden finds 3 s too short:** that is a retune, not a code change. `Meta.MatchHud.EndMomentSeconds` (MetaConfig, one row) lengthens the end moment and its button, up to `ShowSeconds = 8`. `Config.Match.EliminateDelay` does the same for elimination but also delays the return to the lobby. A button that outlives its moment would be a design change, and it is not made here.
11. **Join after the Lobby key (ACCEPTED, DEFERRED).** Section 3.8's "no retry" stands.
    - **How it happens:** QueueService's handler stamps `lastQueueAction` before it reads the action. So the Lobby key's `"LeaveMatch"` starts the 0.25 s gap, and a Join one round trip later is dropped when the ping is under 250 ms.
    - **Only one sequence hits it:** a click on Play again, then the Lobby key while the moment shows. The player arrives in the hub unqueued, sees no "Joined the ... queue." notice, and taps a mode card. Nothing queues twice and nothing breaks.
    - **The normal returns are not affected:** the match's close and the elimination delay call `LeaveMatch` on the server, with no client request and so no gap. The C171 walk never presses the Lobby key (section 3.9 step 4).
    - **Considered and not taken now:** firing the step after a `QueueActionGap` delay. It adds a timer and a race with a mode card tapped in that window.
12. **No offline strict check (AMENDED).** As 9.
13. **The three BedWars pieces Wave 3 needs (CONFIRMED).** They are in `r3w2\new` BedWars.luau (sha256 `574d4829...`):
    - `explosivesOn` at 91-97;
    - the TNT row at 189-191, inside `Mode.ExtraCatalog` (172-193);
    - the bot refusal at 714-720, the first test in `Mode.CanBuy` (712).

    The reviewer checks the final file keeps all three, and any BedWars rebuild must keep them.
14. **Main's guard and Config's order (CONFIRMED, AMENDED).** Step 1a stays before step 9. The rollback note in section 6 now says Config is reverted last, after Main, Rewards, BedWars and ExplosionService.
15. **Init's asserts (CONFIRMED, AMENDED).** Section 6 step 10c now has the precondition: steps 1a to 9 all landed before `ExplosivesPreview`. A missing export fails safe: TNT stays inert, and Main warns.
16. **Transient Script Analysis flags (AMENDED).** Section 6.2: they are expected between steps, harmless at run time, and judged only after step 9. Moving ExplosionService later would not make every prefix clean, because LoopHarness (step 3) also names exports that steps 4 and 7 add.

### 11.2 Noted while settling (for the reviewer)

- The client report's line counts (Theme 2578, Rewards 1974) are one short of the files (2579 and 1975 by `wc -l`, LF-terminated). The character counts (100,857 and 59,012) match the report, so the files are the ones it describes. Section 6.1 has the real numbers.
- Every name in sections 3 and 8 was found in the file that should define or use it (`r3w2\new`, 16:49). LoopHarness and MetaHarness are not built yet, and they follow the amended section 3.9.

### 11.3 Fix round 1 (the Game Master's Workflow B2, after the completeness critic)

The critic (`reports\critic.md`, NEEDS FIXES: 1 MEDIUM, 10 LOW) and the open review items set this round. Its owner table adds `Shared/Blocks.luau`, `Shared/Items.luau` and `Shared/MetaConfig.luau` (display text only) to the contract owner and `Controllers/MatchHud.luau` to the client owner (section 5). The decisions use 11's words, plus **ROUTED**: another owner fixes it this round and no contract name moves.

| # | From | Sev | Issue | Decision | Acts |
|---|---|---|---|---|---|
| 1 | critic #1 | MEDIUM | B2's Next line never reaches the live HUD | AMENDED (sections 3.2.8, 3.8, 4, 5, 6 (write 8b) and 8; decision 21; supersedes 11.1 #1) | client owner: MatchHud (fix1-client.md) |
| 2 | critic #9 | LOW | End Stone at resistance 3 can never break | AMENDED: `EndStone = 2.5` (sections 2.3, 2.6 and 3.9; decision 19) | contract owner, done; integrator regenerates from W01 |
| 3 | critic #11, review-security-r0 #2 | LOW | Two borrowed display names | AMENDED: "Bastion Stone", "Glow Apple" (sections 0.1, 0.9, 2.7, 3.2.1, 5, 6 (writes 0a to 0c), 8 and 9; decision 20) | contract owner, done |
| 4 | critic #10, review-security-r0 #1 | LOW | `tierAt` reads `Data.TierAt` without its own IsStudio guard | AMENDED (3.2.7's code, 6.1) | bedwars owner, done (fix1-bedwars.md) |
| 5 | critic #2, review-publish-r1 #3 | LOW | C171 controls prove only that the judge fails | ROUTED | tests owner (LoopHarness) |
| 6 | critic #3, review-correctness-r0 #1 and #2 | LOW | PlayAgain's client terms cannot fail; an abandoned run keeps its logger | ROUTED + AMENDED (3.9 note on the client terms) | tests owner |
| 7 | critic #4, review-publish-r1 #4 | LOW | tests.md's bare SetAttribute lines and its C170 pointer | ROUTED | tests owner (tests.md) |
| 8 | critic #6, #7, #8 | LOW | Upgrades' title and Plating II, Tiers' Next line, Tnt's SelfScale and resistances unmeasured | ROUTED | tests owner (LoopHarness) |
| 9 | critic #5 | LOW | C8 measured on GAME OVER only | CONFIRMED (no contract change) | Game Master: checklist W2-9 to W2-13 |
| 10 | review-publish-r1 #1, #2 | LOW | Retune between the publishes; the play-session check | CONFIRMED (no contract change) | integrator (prep-tail.md, gen.mjs) |
| 11 | this pass | LOW | Other "End Stone" / "Golden Apple" text | ACCEPTED: Duels' description waits for a wave that owns Duels; harness text stays | GM: next_planned (Duels); section 2.7's table |

**Reasons:**

1. **MatchHud (AMENDED).** The Game Master took the critic's option (a). The label rule is section 3.2.8, and it is the critic's three blocks as the client owner built them (sha256 `0e4b4bad...`, 799 lines). It needs no Config row, Theme row or remote. It goes after the existing client UI write as 8b and before Main (9). Because it indexes `Config.Loop`, it must be reverted before Config in a rollback (section 6). Sky Wars' "Refill in" keeps BASE's unlabeled timer: 11.1 #1's follow-up thought one rule could fix both, but the rule here keys on `Tiers.Line` only, so that half stays a later item.
2. **End Stone 2.5 (AMENDED).** Decision 19 has the reason, and section 2.3 has the table.
   - **Where the row lives:** Config's insertion 4, so the W01 call and every chain state after it move, and the integrator regenerates them. `build_config.py` carries the row.
   - **Tests:** the C171 Tnt fixture's End Stone at 2 blocks still stays (1.33 < 2.5), so no assertion changes.
   - **The tests owner's fixture:** at 20:16 the tests owner's touch places Wood and Clay as the critic's #8 offers. Its numbers are unchanged by this row (Wood at 1.41 takes 2.11 > 1.5, Clay at 2.24 takes 1.02 > 1).
   - **Optional point-blank mark:** an End Stone one face from the TNT would now break (2.67 > 2.5). Nothing needs it.
   - **Players:** a player-placed End Stone wall still survives a TNT one block away diagonally or two blocks away, and only a TNT set against it breaks it. That is a retune Aiden can feel in the Wave 3 preview. A different number is one row.
3. **The renames (AMENDED).** Decision 20 has the reason, and section 2.7 has the exact strings.
   - **Write order:** first, as 0a Blocks, 0b Items, 0c MetaConfig. They are switch-independent, so they may also publish with Wave 1 or Wave 2 alone. 0b and 0c are one text pair (section 6).
   - **Reviewer's check:** in the three files only the four Name/Desc lines differ from BASE. `build_renames.py` asserts it, and so does `diff orig new`.
   - **What stays:** ids, icons, Config rows and pins stay, and nothing in the game reads either name as a literal.
   - **Fit:** "Bastion Stone" (13 characters) is no longer than names the shop already shows.
4. **tierAt (AMENDED).** The contract's code block is the BedWars owner's fixed function, so the two agree again. No name crosses a file.
5. **to 8. The test items (ROUTED).**
   - **No new contract name:** all of them use names section 8 already lists: `BedWars.Scoreboard` (the existing mode hook), `match:Title`, `Copy.Bought`, the rows' `Blurb`, the `plating2` row, `_Break`, the logger.
   - **Section 3.9's table is the floor:** an added assertion meets it.
   - **3.9's note on the client terms:** the one amendment. Either form of the assertion meets it.
   - **The digests move from S4 on:** the LoopHarness touch does that, and the integrator's run follows (critic FIX ORDER).
9. **and 10. (CONFIRMED).** No contract text governs them. They stay with the Game Master's checklist and the integrator's run sheet.
11. **Other text (ACCEPTED).**
   - **Duels:** its description says "golden apples" (lower case). It shows only on the legacy hub list, the fallback when the live hub does not bind. Duels is outside this round's owner table, which freezes every file it does not name. So it waits for Duels' next touch (next_planned: "Iron sword, iron armor, glow apples.").
   - **Harness text and documents:** LoopHarness's "End Stone" text is Studio-only evidence and stays by instruction, and so does the documents' text. The test-play checklist's W3-4 should read "the row after Glow Apple" once 0b lands.

**What this round leaves the integrator** (one integrate run after every owner's round-1 write):
- **New writes:** 0a, 0b, 0c and 8b.
- **Changed `new` files:** Config (`4bfda344...`), BedWars (`931f1917...`), MatchHud (`0e4b4bad...`), and the tests owner's LoopHarness.
- **The chain:** regenerated from S0 159 / 3731457446. The renames are the first states, so every later state's digest moves.
- **No switch line changed:** `Loop.Enabled` and `Explosives.Enabled` are still `false` with their unique comments, so SL, SE, EL and EE keep their anchors. `Config.Gameplay` is byte-identical (the build asserts it).

### 11.4 Fix round 2 (the Game Master's Workflow B3, after critic-fix1)

Fix round 1 passed all three lenses with LOWs only (`reports\review-fix1-correctness-r0.md`, `-security-r0.md`, `-publish-r0.md`) and gated 21 of 21. The completeness critic (`reports\critic-fix1.md`, NEEDS FIXES: 1 MEDIUM, 9 LOW) and the lenses' open LOWs set this round. Its owner table is section 5's "Fix round 2" list. While it runs, a Studio agent applies round 1's W01-W16 (switched off) and leaves Studio at round 1's S16 161 / 2484654496, so this round ships a full chain from S0 and a delta from round 1's S16 (section 6.1.1). The decisions use 11's and 11.3's words.

| # | From | Sev | Issue | Decision | Acts |
|---|---|---|---|---|---|
| 1 | critic-fix1 #1 | MEDIUM | The purchase notice names ids and retired names ("You purchased GoldenApple.") | AMENDED, the critic's option (a): rule 0.1's exception covers the notice (sections 0.1, 2.7, 3.1, 6 and 8; decision 22) | bedwars owner: ShopService (W11); integrator: check and crosscheck learn the notice |
| 2 | critic-fix1 #2 | LOW | End Stone's point-blank break is unmeasured | ROUTED (3.9's Tnt row notes the added End Stone; the floor holds) | tests owner: LoopHarness (W07) |
| 3 | critic-fix1 #3, review-fix1-correctness-r0 #1 | LOW | "Bed Wars · Sudden Death m:ss" wraps on a phone | AMENDED (3.2.8: the phone form) | client owner: MatchHud (W15, fix2-client.md) |
| 4 | critic-fix1 #4, review-fix1-security-r0 #1 | LOW | Duels' description says "golden apples" | DEFERRED (2.7's other-text table) | GM: next_planned; luau-scripter at Duels' next owned touch |
| 5 | critic-fix1 #5, review-fix1-publish-r0 #4 | LOW | The hub panels' StarterGui template text says "Golden apple" | DEFERRED (2.7's other-text table) | GM: next_planned; ui-designer at the next StarterGui touch |
| 6 | critic-fix1 #6 | LOW | Clay shows as "Hardened Clay" | AMENDED: "Fired Clay" (sections 0.9, 2.7, 5, 6, 6.1, 6.1.1, 8 and 9; decision 22) | contract owner, done |
| 7 | critic-fix1 #7, review-fix1-correctness-r0 #2, review-fix1-publish-r0 #3 | LOW | The run sheets name round 1's chain and the old item | ROUTED (no contract text governs them) | tests owner: tests.md and, this round, testplay-checklist-w23.md |
| 8 | critic-fix1 #8, review-fix1-publish-r0 #2 | LOW | ROLLBACK's retune bullets name only Config rows | CONFIRMED (no contract change: 11.1 #10 already names the MetaConfig knob) | integrator: prep-tail.md, then report.mjs |
| 9 | critic-fix1 #9, review-fix1-publish-r0 #1 | LOW | The Wave 2 board and the wave's records must carry the renames | CONFIRMED (no contract change). The publish ordering half is moot: Wave 1 is live as v771 from the S19 build, which is this chain's S0 (repo `b19dcda1`) | GM: the Wave 2 board's "What changes" names all three renames and the notice |
| 10 | critic-fix1 #10 | LOW | C8's VICTORY moment has no mark or test-play step | CONFIRMED (no contract change) | GM: checklist W2-17 |
| 11 | this round | - | Studio holds round 1's S16 when this round lands | AMENDED (6.1.1, new: the delta's before and after texts) | integrator: the delta and the regenerated switch calls |

**Reasons:**

1. **The notice (AMENDED).** The Game Master took option (a): ShopService is in this round's owner table. It is display text in our own words and switch-independent, so it is rule 0.1's exception, now named there, and decision 22 gives the reason. Section 2.7 lists each row's new words. Only the words move: the order, return values, remote and payload are BASE's, the grant and the debit come first as before, and no harness pins the text. The BedWars owner's file (fix2-bedwars.md, sha256 `a6a80b6b...`) carries the critic's two code lines; only its comment differs. BedWars itself is not touched (`931f1917...`). W11 moves, so the full chain moves from S11 on, and the security and publish lenses re-read ShopService's notice.
2. **The point-blank End Stone (ROUTED).** Section 2.3's table already says 2.67 > 2.5 at one block. The tests owner's fixture adds a placed End Stone on top of the TNT, the TNT's one free face cell, and section 3.9's Tnt row records it as an added assertion over the floor. No contract name moves. W07 moves, so the full chain moves from S7 on.
3. **The phone form (AMENDED).** Section 3.2.8 now names it. The client owner's code lines are review-fix1-correctness-r0 #1's block byte for byte (fix2-client.md). `UIKit` is already required (MatchHud 40), so there is no new require, remote, row or instance. With no event, every device draws BASE's text, so rule 0.1 holds. W15 moves.
4. **Duels (DEFERRED).** Duels is outside every owner table this wave. next_planned: `Mode.Description = "Classic 1v1. Iron sword, iron armor, glow apples."` at Duels' next owned touch (review-fix1-security-r0 #1's line). It shows only on the legacy hub list.
5. **The StarterGui templates (DEFERRED).** StarterGui and `ui\` are outside every owner table, and MetaUI overwrites both labels at render. next_planned for ui-designer at the next StarterGui touch: `ui\03-classes-upgrades.luau:19` "Golden apple" -> "Glow Apple" and `:51` "Golden apple at start" -> "Glow Apple at start", plus the same Text on `StarterGui.HubPanels` `ClassCard_Medic.Perk` and `UpgradeCard_ApplePouch.Effect`. An Edit read of those two labels confirms it (not done: Studio is not used this round).
6. **"Fired Clay" (AMENDED).** It is the Game Master's name and a plain material phrase. The whole change is Blocks line 46, one Name string; the id `Clay`, the shop id `clay`, the icon `Item_Clay`, `Explosives.Resistance.Clay`, Training's MineRow and every pin stay. Every reader takes it at run time (Items 50, the shop card, the hotbar, the Training give panel and, from S11, the notice). At 10 characters it is shorter than the 13 it replaces. `build_renames.py` gained the Clay anchor and still asserts one occurrence per anchor, no moved line and Name/Desc lines only. It wrote the three files, and Items and MetaConfig came out byte-identical to round 1's. StyLua and Selene are clean, with both controls live. The integrator's `check.mjs` must expect five 2.7 rows, not four. Not confirmed: the name on screen (shop Blocks tab, hotbar, Training give panel).
7. **The run sheets (ROUTED).** The tests owner owns both documents this round. No contract text governs them.
8. **The ROLLBACK bullets (CONFIRMED).** These are the integrator's plan text (`apply\prep-tail.md:34-35`, review-fix1-publish-r0 #2's two replacement sentences). The contract already names `Meta.MatchHud.EndMomentSeconds` as the Play again knob (11.1 #10).
9. **The board (CONFIRMED).** The Wave 2 board's "What changes" should say: "End Stone" is now "Bastion Stone", "Golden Apple" is now "Glow Apple" and "Hardened Clay" is now "Fired Clay"; the purchase notice names the item as its card does; ids, prices and items are unchanged. R3-W3's next_planned text should read "Bastion Stone (id EndStone) breaks only point-blank". Never publish between W02 and W03 (prep-report's S2 row).
10. **VICTORY (CONFIRMED).** critic-fix1's checklist step W2-17 covers it by real input. No code changes.
11. **The delta route (AMENDED).** Section 6.1.1 fixes the delta's texts: round 1's `new` before and this round's `new` after, for W01, W07, W11 and W15 only. Config does not move, so the delta never writes Studio's Config. The switch calls (Loop on, Explosives on, and their rollbacks) keep their one-line anchors, because no switch line moved. Their state digests are this round's, so they are regenerated for this round's S16, FL and FA.

**What this round leaves the integrator** (one integrate run after every owner's round-2 write; round 1's outputs are kept as `-fix1` copies first):
- **Changed `new` files:** Blocks (`45994343...`, this owner), ShopService (`a6a80b6b...`, fix2-bedwars.md), MatchHud (`127b1242...`, fix2-client.md) and LoopHarness (`b1697c6c...`, fix2-tests.md). Unchanged: Config (`4bfda344...`), Items, MetaConfig, Net, ExplosionService, MetaHarness, CombatService, VoxelService, Theme, Rewards and Main, and BedWars (`931f1917...`; fix2-bedwars.md: not touched).
- **The full chain:** regenerated from S0 159 / 3731457446. S1 moves (Blocks), so every later state's digest moves.
- **The delta:** from round 1's S16 161 / 2484654496 to this round's S16, as section 6.1.1 says, with its own lib version, claim, writes, undo, replay and tamper controls.
- **The integrator's own tools must learn this round** (they are not this owner's files):
  - `apply\check.mjs:131` expects four 2.7 rows; it must expect five, and its :7 comment says "four".
  - `apply\check.mjs:25` reads its sha rows from this contract, then `reports\fix1-tests.md`, and the first row per path wins. Section 6.1 now carries the LoopHarness row (`b1697c6c...`), so the stale fix1-tests.md row is never reached. Reading `reports\fix2-tests.md` ahead of fix1-tests.md (fix2-tests.md ISSUES #2) is still the cleaner fix.
  - `apply\crosscheck.mjs:95`'s Blocks needles add `def("Clay", {` and `Name = "Fired Clay",`, and :165's old-name pattern adds `Hardened Clay`. Its ShopService needles should add the notice's `local item = if itemId then Items[itemId] else nil` and its `(entry.Name or (item and item.Name) or itemId or entry.Id)`.
  - `apply\chainlib.mjs:18-20` should say "five strings", and its REBUILD for ShopService and BedWars (:29-30) should name `bedwars-build\build.py` then `r3w2-fix2-bedwars\tools\apply_fixes.py ROOT` (fix2-bedwars.md ISSUES #1; section 6.1).
  - `apply\prep-tail.md`'s S1 row should name "Fired Clay", its S3 row "only the five Name / Desc lines", and its S11 row the notice. The intro's exception should cover the notice from S11 on.
- **No switch line changed and no Config row moved:** SL, SE, EL and EE keep their anchors. `Config.Gameplay` is byte-identical, since Config was not rebuilt.
