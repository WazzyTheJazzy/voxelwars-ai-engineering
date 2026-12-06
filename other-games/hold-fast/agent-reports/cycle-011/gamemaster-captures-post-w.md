=== GAME MASTER CAPTURES, POST-W (cycle 11, Build Order M4 step 5, W11: step 4b items 1-3, 5, 6) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST), 2026-09-28, about 16:30-16:34, after the Team Create reconnect at about 16:25.
Run by a general-purpose agent acting for the Game Master:
- one local Play session (start_stop_play), on the Memory store with no Dev attribute;
- no Team Test, no save or publish, no Studio setting changed, no script edited;
- no DataStoreService call.
The gold disc (🟡 U+1F7E1) renders in all five places checked. No box shows anywhere.

STEP 1: PRE-CHECK AND HELPERS
- get_studio_state: Edit, with only Edit available.
- Edit read: `agentHelpers=false devHooks=false ssAttrs=[] scripts=36 strict=36 nonStrict=[]`.
- install11.luau is unchanged since 15:56 (md5 cdfee356ed3a935d416bb817af18e582). It ran verbatim and returned `AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)`.
- Verified: `AgentHelpers=[AgentControl:ModuleScript,GameStateBridge:ModuleScript] ssAttrs=[]`.
- A read-only check in Edit found `ServerStorage.ShipTemplates.Sloop.HoldHatch.BankPrompt ActionText=🟡 Bank`.

STEP 2: PLAY AND BOOT CONSOLE: PASS
- Treasure snippet at the first read:
  `data=Ready tStep=0 tDone=false doubloons=0 banked=0 owned=Canvas,Crew,Gull,HarborBlue carrying=nil walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard= local=25.1,8.3,32.0 world=0.0,8.6,232.0 | parts=179 welds=174 shipChests=0 owner=server stripe=HarborBlue port=2e6fb5 | chests=Small/50/spawn/loot@1050(-401,6,-739) Captain/150/spawn/loot@1052(-350,6,-760) Captain/150/spawn/loot@1035(-359,6,-739) Small/50/spawn/loot@1075(-359,6,-781) Captain/150/spawn/loot@1073(-410,6,-760) Gilded/400/spawn/loot@1089(-401,6,-781) | health=100/100`
- The boot console held exactly one line: `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`. There was no error and no "TreasureSpawner:" line.

STEP 3: T12 bullets 1-4 AND THE HUD GLYPH FRAME
- Dev `GiveChest Partydude896 Gilded 2` returned "given" (`cargo=1 value=400`).
- AgentControl.teleport went to the BoardPoint attachment's WorldPosition (-25.05, 8.46, 205.07); the helper adds +3. After 1.5 s: local (0.0, 8.6, 5.0), `aboard=Ship_45671162`.
- The walk chunk (Client), legs `{ (3, 8, 3), (3, 8, -2) }`, returned `leg1 ok leg2 ok`.
- Dev `PopLid Partydude896 2` returned "popped", at local (2.9, 8.6, -1.2).
- The Camera yaw snippet toward (0, 6, -20) returned `yawToTarget=0.0 pitch=50.0`.
- Client text reads just before the capture:
  - `ShipHud.DoubloonLabel text="🟡 0"` visible
  - `ShipHud.CargoLabel text="🧰 1/6 · 🟡 400"` visible
  - `ShipHud.ActionButton text="🟡 Bank"` visible
  - `Ship_45671162.HoldHatch.BankPrompt ActionText="🟡 Bank" ObjectText="" Style=Default Enabled=true`
- FRAME: `gamemaster/reports/cycle-011/c11-glyph-post-w.png` (1652x1153, capture-studio.ps1 / PrintWindow). I also inspected an enlarged crop.
  - DoubloonLabel (top right): the gold disc renders, then "0". No box.
  - CargoLabel (right): the red toolbox icon, "1/6 ·", the gold disc, then "400". No box.
  - ActionButton (bottom centre): the gold disc renders before "Bank". No box.
  - Default prompt billboard ("E" key tile over the character's head): a small gold disc renders before "Bank". No box.
  - The Gilded chest on Slot2 is visible past the mast, as in the 4b frame, with the upright lid partly behind the compass/Speed bar.

STEP 4: THE PICKUP BILLBOARD FRAME (CargoService's ObjectText suffix)
- This session had no spawn chest at (-380, -730). I used `Workspace.Loot.ChestCaptain.Base` (Captain, 150, Holder=spawn) at (-359.16, 6.5, -738.81).
- Stand point: 5 studs toward FacePoint (-380, 6, -713), flat, Y 9, which gives (-362.30, 9, -734.92).
  - AgentControl.teleport to it. The root landed at (-362.30, 9.64, -734.92), 5.9 studs from the Base.
  - The chest was not picked up (`carrying=nil`).
- PickupPrompt: `ActionText="🧰 Pick up" ObjectText="Captain's chest · 150 🟡" MaxActivationDistance=8 Enabled=true`.
- Camera: the Camera yaw snippet's method with a world target (the chest's Base) instead of a ship-local one, keeping the pitch. It returned `yawToTarget=0.0 pitch=50.0 dist=12.5`. ShipHud.ActionButton read "🧰 Pick up", visible.
- FRAME: `gamemaster/reports/cycle-011/c11-glyph-post-w-pickup.png` (1652x1153, PrintWindow). I also inspected an enlarged crop.
  - The prompt billboard reads "Captain's chest · 150" followed by a small gold disc. That line is the ObjectText; the gold disc renders, with no box.
  - The second line reads "Pick up" after the red toolbox icon.
  - A red toolbox marker floats above the chest. The chest sits mostly behind the character from this angle, and the billboard overlaps the character's head.
  - The HUD shows the "🧰 Pick up" ActionButton and a "Ship" ReturnButton (orange outline). The DoubloonLabel and CargoLabel gold discs render here too.

STEP 5: STOP
- start_stop_play(false) returned "Game Stopped". get_studio_state read `Current Studio Mode: Edit`, with only Edit available.
- Session console, all of it:
  - `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`
  - `[AgentControl] teleport Partydude896 -> -25.05121612548828, 11.460119247436523, 205.0670623779297 (fallback; the path to here was NOT tested)`
  - `[AgentControl] teleport Partydude896 -> -362.29876708984375, 12, -734.9158325195312 (fallback; the path to here was NOT tested)`
  - There was no error and no warning.

STEP 6: UNINSTALL AND END STATE
- scripts/Uninstall.luau (Edit) returned `AgentHelpers removed (2): GameStateBridge, AgentControl`.
- Final Edit read: `agentHelpers=false devHooks=false ssAttrs=[] scripts=36 strict=36 nonStrict=[]`.
- END STATE: Edit; AgentHelpers gone; ServerStorage has no attributes; 36 scripts, all `--!strict`.

TEST TRANSPORTS USED (designed, reported)
- AgentControl.teleport twice: to the BoardPoint WorldPosition and to the Captain chest's stand point.
- The M4 walk chunk once, with two legs.
- The Camera yaw snippet twice: toward (0, 6, -20), and the world-target variant toward the chest.

OBSERVATION FOR THE UI-DESIGNER (not a glyph failure)
- CargoLabel (TextScaled) reads `abs=231x69 textBounds=231x39`: the text fills the label's full width. The "400" sits flush with the panel's right edge, and a four-digit value would sit the same way.
- DoubloonLabel `abs=140x58 textBounds=70x40` and ActionButton `abs=297x150 textBounds=139x40` have room to spare.
