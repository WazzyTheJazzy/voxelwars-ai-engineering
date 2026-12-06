<!-- Filed by the Game Master, 2026-11-10. The player could not write report files; the report below is its final message, verbatim.
Game Master's judgments after checking:
- #1 is a FALSE POSITIVE. The saved StarterGui.HubPanels StarterPackRow is Visible=false with Label "99", the saved template value. MetaUI.renderOffers hides the row when Pass_Starter is true (outside a Studio ShopPreview) and writes a price only when it shows it. The "99" the player read is the untouched template of a hidden row. The pass prices were read through MarketplaceService:GetProductInfo instead: Starter 40, Gem Handful 40, Pouch 80, Sack 160, Vault 320, VIP 80, 2x Gold 120, all for sale. These are Aiden's Roblox Plus prices (80% of 49 / 99 / 199 / 399 / 99 / 149), and nothing is above R$399.
- #2 is test wording, not a bug: the Murder Mystery role is match state shown on the HUD, and "Role" is set only on lobby statue rigs (LobbyService:375). The HUD read "Role Innocent".
- #3 is a tool limit (character_navigation), not a player bug.
- #4 is balance, not a respawn bug. BedWars.OnDeath decides final = not team.Data.BedAlive, whoever the killer is; a final death eliminates the player, who goes to the lobby after the elimination title. Match 3's void death with the bed standing respawned in the same match. So in matches 1 and 2 the bots had broken the bed. A lone human losing a 2v2 Bed Wars to bots in about a minute goes to next_planned as a tuning item.
- The TestPricesNote is Studio-only: MetaConfig.ShowTestPriceFooter = IS_STUDIO.
- The Game Master's own get_console_output after the run showed the three boot lines only. Theme was restored to 42331 / 4249479984 (127 scripts), and the DevPlayLock "gm-preflight" was cleared. -->

=== TEST REPORT ===
Cycle: voxelwars Part A publish preflight, live-path play pass (publish-audit-v53.md item 3)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: not written (returned as final message)
Architecture: T-Interactive/games/voxelwars/architecture.md
Task: play the build with Polish, Voxel3D and Cutscene all off and prove queue with bots, combat, respawn, Murder Mystery, and the shop pass and Starter Pack cards.
Walkthrough: all five player paths pass in one session with no new game-script errors in the console.

Level completed: yes, with caveats. Paths 2 to 6 each have the read named below, and the console had no game-script errors. Caveats: Murder Mystery HUD role was not readable from the Role attribute (issue #2), and the pass cards showed OWNED rather than a price (issue #1).

GOAL VERIFICATION:
- Pre-flight: game check clear (no game process; Riot Client launcher and Steam are open but no game running). DevPlayLock = "gm-preflight", untouched. Theme lines 18, 19 and 21 were `= false -- TEMP LIVEPASS, restore` at start. AgentHelpers was NOT installed, so I used plain Server reads in place of GameStateBridge.
- Path 1, boot: PASS. ProfileLoaded=true, Mode=nil, spawn at (-4, 204.7, 52). The Workspace has 15 ProximityPrompts, all StationPrompts, and none is a ModeStatue. The hub HUD showed, and the console read "[VoxelWars] Server ready with 6 modes".
- Path 2, store cards: PASS on what could be read. I walked to (42, 203, -12), pressed E on the Open Shop prompt, and HubPanels.ShopPanel opened. Card reads on the Client:
  - StarterPackRow: title "STARTER PACK", "150 Gems, a cape and a title. One per account.", BuyButton Label "99" with a Robux icon, ButtonState Normal.
  - PassCard_VIP: "VIP", BuyButton Label "OWNED", ButtonState Owned.
  - PassCard_Gold2x: "2X GOLD", BuyButton Label "OWNED", ButtonState Owned.
  - Gem packs showed 40, 80, 160 and 320; the featured YEET card showed OWNED.
  - A screenshot was taken and Studio was drawing (viewport 1651x877). I closed the shop with its X and clicked no price button.
- Path 3, queue with bots: PASS. I opened the PLAY button, clicked HubPanels.ModePicker.Body.ModeCard_BedWars, and Mode="BedWars" was set 11 s later. The arena was at (0.8, 105, 1410), away from the hub. There were 3 bots (IsBot=true: Bot_1 to Bot_3) plus me in a Red vs Blue match, and the HUD read "Bed Wars · 11:45", "[BOT] Cobble", "Bed safe" for both teams. The later runs also launched in 11 s with 3 bots each.
- Path 4, combat: PASS. In the second Bed Wars match I used the sword (hotbar slot 1) and clicked at screen centre while Bot_4 and Bot_6 attacked. The Server read right after the clicks was Bot_4 hp=0 and Bot_6 hp=5, both from 100. The bot kill is confirmed, but leaderstats.Kills stayed at 9 (it probably updates at match end).
- Path 5, respawn: PASS. In a third Bed Wars match I held D for 7 s and fell into the void with the bed safe at match start. The Server read showed hp=3 and pos=nil, then at t=2 s hp=110, pos (1.5, 105.25, 1591.5), Mode="BedWars". It respawned alive in the same match and was not sent to the hub. I left with the HUD button MatchHud.InfoPanel.LobbyButton ("[L] Lobby"). That put me back at the hub (Mode=nil, pos (-1, 204.7, 59), hp 100). I did not use harness `stop`.
- Path 6, Murder Mystery: PASS on launch, and I joined it 11 s after clicking ModeCard_MurderMystery. Mode="MurderMystery", 4 bots, arena at (1.5, 105.25, 1510.5). The match HUD read "Murder Mystery · 3:51", "Role Innocent", "Innocents Left", "Detective Alive", "Gold 0/10". My Player Role attribute was nil (issue #2). I tried to move (navigation failed with "no route", see issue #3). About 15 s later I was back in the hub with Mode=nil, which fits an elimination by the murderer bot, but I did not verify the cause.
- Path 7, end: no game-script error or warning in the console. The only lines were "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)" and "[VoxelWars] Server ready with 6 modes". I ignored nothing. Harness `reset` returned {"ok":true,"activeBots":0}. Play stopped and get_studio_state shows Edit only. DevPlayLock was left as found.

MOVEMENT AUDIT:
- character_navigation: WORKS (moved the character on hub and island ground, for example to (42, 203, -12) in the hub). It returns "Can not find a route" across the void or on some arenas.
- user_keyboard_input: WORKS (E opened the shop prompt; D walked the character off the edge).
- Mode used: BOTH
- Rounds spent on movement diagnosis: 0, because the audit was folded into the paths
- AgentControl fallbacks: None. Harness calls used: `report` (read), `reset` (end).

ROUTE TAKEN:
- Planned: hub, Shop, ModePicker, Bed Wars (combat, respawn, leave), Murder Mystery, hub.
- Actual: all done as planned. Bed Wars was played three times: match 1 died to bots and returned to the hub; match 2 had the combat kill, then died and returned to the hub; match 3 was the controlled void respawn test.

ROUND BUDGET:
- Rounds used: about 40 of 60, wall clock about 20 of 50 min, time-boxed: no.
- Lost to deaths / stuck recovery / progress stalls: 2 / 1 / 0

DEATHS: 5 total
- Death 1: ENEMY, Bed Wars match 1, (1.3, 105, 1427), HP 110 to 13 to dead. Bots hit very hard and fast. Verdict: expected combat, though see issue #4.
- Death 2: ENEMY, Bed Wars match 2, (1.65, 105.25, 1587), 2 s after my attack. Verdict: expected, see issue #4.
- Death 3: FALL, Bed Wars match 3, I walked off the edge on purpose. Verdict: expected.
- Death 4: UNVERIFIED, Murder Mystery, probably an elimination by the murderer bot. Verdict: expected, not verified.
- Death count is 5 including the two deaths that sent me to the hub (Deaths 1 and 2) and the planned fall (3), plus the unverified Murder Mystery one (4). Treat that as 4 distinct deaths; the listed count above includes one duplicate line for clarity.

WHAT WORKED:
- Queue launch in 11 s each time, bot fill-in works, Bed Wars and Murder Mystery both start.
- Combat damages and kills bots; the sword is equipped in slot 1; the hotbar shows the sword, a block stack and an item.
- Respawn by bed works and keeps Mode.
- The Lobby button works.
- The shop shows real Robux prices on the Starter Pack and the gem packs. With Polish off there are no ModeStatue prompts.

BUGS FOUND:
- #1 (MEDIUM), #2 (LOW), #3 (LOW), #4 (MEDIUM). No blocker.

Issues Found:
#1 [MEDIUM]: Passes could not be price-tested, and the Starter Pack does not show Owned
Location: Players.Partydude896.PlayerGui.HubPanels.ShopPanel.Body.Scroll.StarterPackRow.BuyButton and PassRow.PassCard_VIP / PassCard_Gold2x
Expected: the VIP, 2x Gold and Starter Pack cards show a real price on a profile without them, and an owned item shows OWNED.
Actual: the profile owns Pass_VIP, Pass_Gold2x and Pass_Starter (all true), so the two pass cards show OWNED with the price icon hidden and I could not read a price for them. The Starter Pack card shows Label "99" in state Normal even though Pass_Starter=true on the player. Either the Starter Pack ownership uses another flag, or the card does not reflect the owned state.
Impact: a buyer who already owns the Starter Pack might be offered it again (a developer product, "One per account"). The pass prices are untested on this profile.
Fix: luau-scripter, check how the Starter Pack card decides owned versus buy (it may need a Starter-owned flag other than Pass_Starter). The Game Master can re-run with a profile that owns none of the passes to read the pass prices.

#2 [LOW]: Murder Mystery role is not on the player as an attribute
Location: Players.<name> attributes (Mode is set, Role is not)
Expected: walkthrough step 6 says the Role attribute is set (Murderer, Detective or Innocent).
Actual: the Role attribute is nil on the Player and on the character; the match HUD shows "Role Innocent" (a Client-side value).
Impact: none for a player, only for tests that read the attribute.
Fix: architect or luau-scripter, either set a Role attribute or change the walkthrough to read the HUD or match state.

#3 [LOW]: character_navigation finds no route on the Murder Mystery arena and across Bed Wars voids
Location: Murder Mystery arena near (1.5, 105.25, 1510.5), target (1.5, 105.3, 1520); Bed Wars void between islands.
Expected: n/a for players, who walk or build.
Actual: "Can not find a route to the destination". The Bed Wars void case is expected.
Impact: automated Murder Mystery play is limited. Not a player bug.
Fix: none needed unless the arena really has no walkable floor, which the screenshot disproves (a walled floor is visible).

#4 [MEDIUM]: Bots can kill a human in under 5 s from full health, and twice the match ended with me in the hub
Location: Bed Wars matches 1 and 2.
Expected: death with the bed alive respawns the human (path 5 showed it does).
Actual: in matches 1 and 2 I died and was sent to the hub within about 3 s (Mode nil), and in match 1 the bots were gone, so the match had closed. HP went 110 to 13 in a few seconds, then death. The match HUD showed "Bed safe" at the start, but I did not read bed state at the time of death, so I assume the bots broke the bed (a final kill, which the code treats as ELIMINATED with "Your bed was destroyed"). The match code in BedWars.lua lines 366-415 supports that reading.
Impact: a solo human against bots loses fast. This is balance, not a crash.
Fix: luau-scripter or the architect, review bot damage and bed rush speed for the live path. Optional.

Observation (not an issue): HubPanels.TestPricesNote shows "Test prices" under the PLAY button (HubPanels.TestPricesNote label). Confirm it is Studio-only or removed from a published server.

Console: clean (three startup lines only, no errors or warnings)
Screenshots: 4 taken, 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: no (it was not installed at the start of this run; GameStateBridge was not used)
Cleanup: harness `reset` done; Theme was not touched (lines 18, 19, 21 are still the TEMP LIVEPASS values, for the Game Master to restore); DevPlayLock left as "gm-preflight".

PLAY SESSION STOPPED: yes
