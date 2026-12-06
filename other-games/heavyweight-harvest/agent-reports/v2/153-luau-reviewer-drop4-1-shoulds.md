=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", build step 3: the SHOULDs S1-S5 (review 153)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/153-luau-reviewer-drop4-1-shoulds.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (decisions 21-23 set the SHOULDs' defaults)
Task: First review of build step 3, the SHOULDs S1-S5 (builder's report 151), at commit e778605. Seven client and config scripts changed; the server is unchanged.
Scope: MEDIUM — 2 scripts read in full (ActionBubble 1060, FolkTalk 548: 1,608 lines). The other 5 were read through the whole 93a04ac→e778605 diff (793+/86−), with every touched function, each header, init and tail in full (FairFolk 1860, FairLife 1057, GrowerBeds 629, Balance 664, Content 2254: 6,464 lines). All seven were read in full at 47ca2d0 in review 147. 15 integration points checked: FairClient.start (pcall) and init order; ClientState root/busy/canAct/openPanelName; the Stall.open fallback; Season focus (#63); FairFolk.turnToward/play; FairLife.release/makeBadge/fitBadge; GrowerBeds.bedOf; Hub rigs' roles and CanQuery; the People templates; StreamingEnabled; the TalkButton in StarterGui; Assets.LanternFaces against PumpkinPreview; FolkMark geometry; Content.FolkPerson plus the FolkRules face check; the TextBox, ProcessReceipt and PurchaseFinished sweep. Out of scope: the server (0 server scripts changed, byte-identical) and the 46 unchanged scripts.
Completeness: Every in-scope script was read to its last line: ActionBubble 1060, FolkTalk 548, FairFolk 1860, FairLife 1057, GrowerBeds 629, and Balance and Content through their diffs. The counts match. I re-checked Studio in Edit just now: 53 scripts, djb2 sum 113,343,710,292, and each changed file's bytes and hash equal the manifest (ActionBubble 38873/3652959671, FairFolk 65863/3814924210, FairLife 37684/1940760833, FolkTalk 21069/1451551520, GrowerBeds 22846/2420559816, Balance 28865/2606335776, Content 78743/622163854).
Play session: none. get_studio_state shows Edit only, and I started none.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (reports/v2/gate-d41-shoulds.json: 53 files, 0 findings, 0 blocking)

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 0)

#1 [MEDIUM]: A person at any distance takes world taps meant for the stall, a plot, a sign or a pumpkin behind it
Location: StarterPlayer.StarterPlayerScripts.Client.FolkTalk:104, 435-440, 521-536 (consumed by ActionBubble.onTap:687-720)   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FolkTalk.luau:435)
Expected: A player who never meets a person taps the stall, an own plot, sign or pumpkin exactly as at 93a04ac. This is the S2 rule in the task, and the architecture's ActionBubble edge case: "Slots, the Prize bed and the stall keep their ranks". Only a tap that can talk (a speaker within Ui.PromptDistanceStuds, decision 21) belongs to the provider.   Actual: tapTargets() returns every speaker's rig at any distance, from the list filled once at init (line 535). ActionBubble.onTap therefore puts them all on its Include ray, which reaches up to TAP_STUDS 400 (687-700). A speaker's part between the camera and the target is the ray's first hit. tapped() (441-455) returns true for it, and beyond 12 studs it does nothing, so the slot, sign and stall logic never runs. Before S2 the ray passed through these rigs; only the Keeper was on the list.
Evidence from Edit: every round the family (the parent and the child, both speakers: FamilyHello1…, KidHello) pauses 8 s at FolkMark P2, "the stall front" (Content 1805).
- P2 is at (-28, -4): 3.5 studs off the line from the SpawnLocation (0, 1.5, 0) to the stall's CustomerMark (-35, 1.1, 0), and 28 studs from the spawn.
- A clone takes the ray on its HumanoidRootPart (FairFolk 1745).
- The four adopted Hub fairgoers are CanQuery on 17 of 17 parts.
Impact: A click or tap on the stall from the spawn side does nothing while the family pauses there. The same happens to a tap on an own plot, sign or pumpkin whenever a walker or a rota grower crosses the line of sight, at any distance. It is silent and intermittent, and it hits players who never talk to anyone; they just tap again. The architecture's line 880 ("the person's rig joins onTap's ray include list, as the Keeper's does") still holds for every tap that can talk. A rig out of reach only blocks: the Keeper fronts the stall it opens, but a walker 28 studs away fronts nothing.
Fix: luau-scripter — make FolkTalk.tapTargets() return only the speakers a tap would talk to (not parked, not faded out, within Ui.PromptDistanceStuds of the character). Rebuild that list for each tap in one reused table and drop the init-time list. tapped() and ActionBubble stay unchanged: any speaker hit stays FolkTalk's, never the stall's, and a far rig is no longer hit at all.
Current code, edit A (line 104):
```lua
local _tapTargets: { Instance } = {} -- the speakers' rigs, for ActionBubble's tap ray
```
Replacement code, edit A (paste as-is):
```lua
local _tapNear: { Instance } = {} -- the near speakers' rigs, rebuilt for each tap (tapTargets)
```
Current code, edit B (lines 435-440; `local function tapped` below stays as it is):
```lua
local function tapTargets(): { Instance }
	return _tapTargets
end

-- A tap on a person's rig: within Ui.PromptDistanceStuds it is the player's request; farther, it
-- is still this provider's tap (never the stall's), and nothing happens.
```
Replacement code, edit B (complete function and comment, paste as-is):
```lua
-- The rigs a world tap may hit for FolkTalk, rebuilt for each tap: only the speakers a tap would
-- talk to (not parked, not faded out, within Ui.PromptDistanceStuds of the character). A person
-- farther away is not on the ray's list, so a tap through it still reaches the pumpkin, the
-- plot, the sign or the stall behind it, as before S2.
local function tapTargets(): { Instance }
	table.clear(_tapNear)
	local root = ClientState.root()
	if root == nil then
		return _tapNear
	end
	local here = root.Position
	for person in _speakers do
		if
			not person.parked
			and person.alpha < 1
			and (person.root.Position - here).Magnitude <= Balance.Ui.PromptDistanceStuds
		then
			table.insert(_tapNear, person.model)
		end
	end
	return _tapNear
end

-- A tap on a speaker's rig (only a near one is on the ray's list) is the player's request. Any
-- hit on a speaker stays this provider's tap (never the stall's), even one that left reach since.
```
Current code, edit C (lines 521-536):
```lua
	-- S2: each speaker's TalkPrompt (Style Custom: the bubble is its face; ActionBubble turns it on
	-- only while its offer has the focus), its rig for the tap, and the Talk provider
	for person, speaker in _speakers do
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = TALK_PROMPT
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.ActionText = ClientState.copy(COPY_TALK)
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = Balance.Ui.PromptDistanceStuds
		prompt.RequiresLineOfSight = false
		prompt.Enabled = false
		prompt.Parent = person.root
		speaker.prompt = prompt
		table.insert(_tapTargets, person.model)
	end
```
Replacement code, edit C (complete block, paste as-is):
```lua
	-- S2: each speaker's TalkPrompt (Style Custom: the bubble is its face; ActionBubble turns it on
	-- only while its offer has the focus), and the Talk provider (its tap targets: the near rigs)
	for person, speaker in _speakers do
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = TALK_PROMPT
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.ActionText = ClientState.copy(COPY_TALK)
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = Balance.Ui.PromptDistanceStuds
		prompt.RequiresLineOfSight = false
		prompt.Enabled = false
		prompt.Parent = person.root
		speaker.prompt = prompt
	end
```
Notes on the fix:
- The filter's "shown" test is FairFolk's own Shown count (FairFolk 1318: not parked and alpha < 1).
- The distance test is the one tapped() and offer() already use.
- ActionBubble copies each target into its own include list (693-695), so reusing _tapNear is safe.
- The cost is one pass over the speakers per tap, with no allocation.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385. The server is byte-identical this step. There is no client PurchaseFinished handler: all three PurchaseFinished hits are in MonetizationService (9, 188, 386).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading ("No Robux path touches randomness", MonetizationService:13), and this step does not change that.
- Free text between players: none. The place has 0 TextBoxes. The new words are fixed: Copy ButtonTalk "Say hello" and TrolleyAway "Back for the bell" (Content 1215-1216), the fixed Content.Lines, and the face ids kitty, smile, wow, stars, wink and sleepy. S3 styles only bubbles without a TextSource and never reads or writes a player's message.
- Client-supplied amount/reward/position/outcome: none. This step adds no remote and no handler (remote-audit 9 handlers / 10 callers, unchanged). The Talk button, the TalkPrompt and a tap send nothing to the server.

VERIFIED CORRECT:
- Security:
  - No remote, handler or server write. The added lines contain no FireServer, InvokeServer, OnServerEvent or SetAttribute, and the server is byte-identical.
  - A provider cannot take the HUD down:
    - every provider call is pcall'd: offer 187, activate 206, tapTargets 691, tapped 713;
    - a failure drops the provider with one warn (dropProvider 173-179);
    - the loops run backward, so the removal is safe;
    - a dropped provider's focused prompt is switched off by the next render (setPrompts 381-387).
  - Every new client-made instance is local and inert:
    - a TalkPrompt per speaker (FolkTalk 524-534): Style Custom, E, HoldDuration 0, MaxActivationDistance 12, RequiresLineOfSight false, and Enabled false until its offer has the focus;
    - TrolleyCard_<id> (FairFolk 1671-1680) under ClientFx.People, Enabled only while its grower is away (1328-1337);
    - one costume hat copy per clone (costumeOf 992);
    - the lantern face copies (GrowerBeds 224-228);
    - BubbleChatMessageProperties (FairLife 396).
  - The cloned templates are clean (Edit check of Assets.LanternFaces, Assets.Ui.TrolleyCard and the four CostumeHats): no tag, no script. The lantern copies are Anchored, with CanCollide, CanTouch and CanQuery false.
  - No loadstring in the place (E3). Report 151 #7's loader ran in the MCP command context, not in any script.
- Data: no DataStore, schema or remote change (schema-guard v3, 63511b45536c0867, the same as the snapshot). S1-S5 are client presentation over replicated state: ContestStartsAt, bed OwnerUserId and the season clock.
- Memory and lifecycle:
  - S5, the connection:
    - FairFolk 1844-1849 is one RunService.PreSimulation connection for the session;
    - FairFolk.init runs once, from FairClient.start 206-208, which pcalls it (132-133);
    - each step runs in a pcall that warns once ("head").
  - S5, stepHead (666-686):
    - it returns at once at rest (668) and skips an EvaluationThrottled frame (671);
    - it writes base * CFrame.Angles(0, yaw, 0) (683), so the turn never compounds. base is the Animator's fresh pose, or the stored neckBase while the joint still holds the read-back neckWritten (676, 684-685);
    - it clamps at ±HeadTurnDegrees (659) and eases at 60° per SettleSeconds (681);
    - headTarget (646-660) ends the glance when the walker stops, leaves the Near tier, or the player leaves GlanceStuds or goes behind it;
    - at 0 it writes the bare pose and clears both CFrames, so nothing stays on a parked or far person;
    - at rest the cost is one pcall plus one early return per person per frame, and nothing is allocated.
  - S5 in play (151): the clamp held at 59.6-60.0° and eased back to the walk's own -1.1°, with no stare on a second sighting.
  - S4: one costume copy per clone, made at init:
    - dress (952-973) only re-parents (Parent nil) and refits the badge, once per change (the worn == halloween guard);
    - the costume parts join person.visuals, so they fade with the person;
    - the everyday hats keep their measured offsets (997-1005).
  - GrowerBeds: a face change rebuilds through build (192-256):
    - build destroys the old model (195) together with its sign, which is parented to the model (251);
    - build sets faceIndex (238), so update (431-434) cannot loop.
  - TalkPrompts: one per speaker, never destroyed. Clones park, the adopted rigs persist, and StreamingEnabled is false. Only the focused offer's prompt is on, and onRender (881) re-renders on a new offer prompt.
  - FairLife.styleBubbles runs once in init (1019). A missing FolkSay warns and keeps Roblox's look (384-387).
- Cross-system:
  - ActionBubble (S2), the order: chooseFocus (278-339) keeps tapped slot → nearest slot → Prize bed (no panel) → stall → a provider's nearest offer (no panel). Providers therefore rank after the own slots, the Prize bed and the stall.
  - ActionBubble (S2), the panel rule: #63 hides both the Prize and the Talk focus while a panel is open (320-337; proved in 151 session E and P4).
  - ActionBubble (S2), the button:
    - MODE_BUTTONS maps Talk to the TalkButton (83), worded by view.label or Copy (476-489);
    - the TalkButton exists (StarterGui.ActionGui.Bubble.Buttons.TalkButton: an ImageButton with a Label, Visible false), and init needs it (931-940).
  - ActionBubble (S2), activation:
    - the button (656-665) and the prompt (994-996) reach activateOffer;
    - a tap reaches the providers' tapped first (709-720), before the slot and stall logic.
  - ActionBubble (S2), no change for a lone player: with no speaker within 12 studs, the focus, buttons, prompts and PromptTriggered behave exactly as at 93a04ac (bestOffer is nil, _offerPrompt is nil). Only the world tap differs (#1).
  - FolkTalk (S2, decision 21):
    - talkTo (377-397) keeps TapCooldownSeconds 5 (379-382), one line at a time and the quiet start (384), and no repeats (391-393);
    - it skips LineGapSeconds and SpeakerGapSeconds;
    - a person with no line to give waves (396);
    - the offer (401-426) is the nearest shown speaker within 12 studs;
    - the Keeper is never a speaker, because FairFolk adopts only Role Fairgoer (1641-1655, 1791), so a Keeper tap still opens the stall;
    - report 152 #4 is in: badgeShown (147-154) is checked per line at 173.
  - S1, the rota pick: rotaNow (351-354) reads the round's start, so the rota changes only at the round boundary.
  - S1, the route switch:
    - wantedRoute (1020-1035) gives the rota route only while the field is open, the bed is free and the person is _rotaId;
    - switchRoutes (1039-1069) switches only where both poses are at the anchor, or the person is parked;
    - a grower whose bed is taken mid-trip fades home.
  - S1, the row at the bell: the compiled trips are home by τ 520, so 3 of 3 growers stand on the row at the bell (at least 2 required).
  - S1, the TrolleyCard: it is cloned once per rota grower, onto the Cart of its trolley by GrowerIndex (1659-1686).
  - S3: FairLife is the only OnBubbleAdded owner. It returns nil for any message with a TextSource (393-395). FairLife.speak (368) is the only DisplayBubble.
  - S4:
    - the six face ids are LanternFaces ids (Content 808-813), checked by FolkRules.configProblems (909-914) and GrowerBeds init (586-595);
    - Content.FolkPerson declares face: string? (282);
    - the unions are the plain face's size (4 x 2.5 x 1.5).
  - Config: Balance.Folk.HeadTurnDegrees = 60 (619) is the one new key. Ui.PromptDistanceStuds 12 (562) and FolkTalk.TapCooldownSeconds 5 (657) exist.
  - Report 151's issues:
    - #1 and #2 are process slips with no code effect (decision 23);
    - #3 and #4 are carried to Not confirmed;
    - #5, #6, #7 and #9 have no code effect;
    - #8 is the spec (decision 23).
- Conventions:
  - --!strict is on line 1 of all seven scripts;
  - only task.* is used (no wait(, spawn( or delay( in the diff);
  - the one new tunable is in Balance;
  - names are descriptive;
  - F1, L1 and L2 are clean in the gate.
- Not confirmed:
  - #1 is read from the code plus Edit geometry. The play test, run before and after the fix:
    1. Stand at the SpawnLocation facing the SeedStall while the family pauses at P2. Either wait until the parent's FolkState hook reads Pause there, or set the client-only DevRoundOffset on Workspace.ClientFx.People to that τ, as 151's P2 did.
    2. Click the parent's torso where it covers the stall. Before the fix nothing happens (StallGui stays closed); after it, the stall opens.
    3. Within 12 studs of the parent, click it: expect a Family line or a wave.
    4. Click the Keeper: the stall opens.
  - No human eye has seen S1-S5 (151 #3). For the fresh-eyes run:
    - the Halloween faces and hats at DevSeasonClock 1793277000;
    - the rota card at τ 15-30;
    - a head turn;
    - the Talk bubble.
  - Pip's kitty needs a two-player Team Test (151 #4).
  - The EvaluationThrottled skip path is proven only by reading: 151 sampled 444 frames and none was throttled.
  - E on an adopted grower's TalkPrompt and a touch tap on a person are unproven. 151 proved E on Rosie (a clone), the TalkButton on Theo and a mouse click on Rosie, and the code paths are the same.

WAITING ON AIDEN:
- None

FIX ORDER: #1 alone: FolkTalk only, three exact edits A, B and C, with no dependency. Then mirror, mirror-gate, a focused re-review and the play test under Not confirmed.

VERDICT: NEEDS FIXES
