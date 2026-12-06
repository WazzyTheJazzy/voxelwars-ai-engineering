<!-- Filed verbatim in substance by the Game Master from luau-reviewer's returned message (its harness writes no report files). 2026-11-19. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW causes 1 and 2 (R2-S11-RINGSPEED + R2-S11-MOTEPOINT), review of a prepared change, 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). Offline review from files; no Studio call made
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-auradraw.md
Architecture: reports/v1/roblox-architect-s11-auradraw.md (D1-D6, Script Modifications, Checks, Build Order step 2; amendment G8: (b) excluded)
Task: review the offline 1+2 change (Theme, CosFx, CosmeticFx, FxProbe, WardrobeProbe, FxHarness) in scratchpad\s11-auradraw2 before it is applied
Scope: MEDIUM. New CosmeticFx read in full (1990 lines). The other 5 read by full diff against orig\ (Theme 1 hunk, CosFx 9, FxProbe 33, WardrobeProbe 12, FxHarness 8), plus every enclosing function and each tail. 16 integration points checked: ClientMain's KitArt gate; WardrobeStage Enter/Strip/syncFx/playFx/Leave; Wardrobe finish -> Leave; ChestCutscene startFxReveal/playFxPreview/Stop/fxCount; LootProbe fxInstances/killHolders/previewRows; FxProbe makeRig/resetAll/settle/watch/crowdReading/feetNow/floorUnder; WardrobeProbe C134Room control and close readings; FxHarness rowsMark; CosFx IsLead/leadFaults/Validate; Theme deepFreeze and switch rows; world/43f and 43g Shape rows (plans recomputed independently); client Workspace watchers (AudioWorld, HubFx, HubLighting, InteriorFade, ModeStatues, Wardrobe countClones, WardrobeProbe probeWearing); server ProcessReceipt and PurchaseFinished sites. Out of scope: (b) (D7-D10) per G8.
Completeness: new CosmeticFx read to line 1990; every changed line of the other five read; the rest byte-identical to the committed mirror; orig\ cmp-equal to the mirror for all six; base\ cmp-equal to the reviewed cause-1 inputs.
Play session: none

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (scripter's gate copy: 155 scripts, 0 findings, blocking 0). Re-run on the reviewer's own independently built copy (scratchpad\rv-auradraw2\gate): MIRROR GATE PASSED, 155 scripts, exit 0; remote-audit 0 (28 handlers, 55 callers), exploit-lint 0, content-lint 0, schema-guard 0 (v3, ac396a5502ad4479), selene 0, stylua 0 (dirty 0).

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: A WinFx volume still bursts at a later EmitAt after its host is gone
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx:1124-1164, startShot
Expected: a delayed burst fires only while the effect still has its host (a holder emitter went with the holder, so `e.Parent` failed).
Actual: a volume emitter's parent is its part in Workspace.CosFx_Volumes, which lives until endShot, so the delayed Emit fires at the host's last spot. Rows: Gold Spark_2 at 0.25 and 0.9 s, Beam Star_3 at 0.3 s, Starfall Spark_3 at 0.5 s.
Impact: cosmetic and rare (the winner's character removed within 0.9 s of WinFx_Play); no ledger, flash or leak effect.
Fix: luau-scripter, on the next CosmeticFx touch (the (b) delta): replace startShot's emit loop with:
```lua
	-- A volume's emitter bursts at a later EmitAt only while its anchor (the holder on the host) is
	-- parented: a host gone mid-shot takes its holders, so its volume must not burst at the last spot.
	local anchorOf: { [Instance]: Attachment } = {}
	for _, volume in shot.Volumes do
		for _, child in volume.Part:GetChildren() do
			anchorOf[child] = volume.Anchor
		end
	end
	for _, row in emitters do
		local source = row.Source
		local count = numberAttr(source, "EmitCount")
		if not count then
			continue
		end
		local n = if shot.LowEnd then numberAttr(source, "LowCount") or count else count
		local at = source:GetAttribute("EmitAt")
		for _, text in string.split(if type(at) == "string" then at else "0", EMIT_SEPARATOR) do
			local delay = tonumber(text) or 0
			local e = row.Emitter
			local anchor = anchorOf[e]
			if delay <= 0 then
				e:Emit(n)
				shot.Emitted += n
			else
				task.delay(delay, function()
					local hosted = anchor == nil or anchor.Parent ~= nil
					if shot.Token == token and e.Parent and hosted then
						e:Emit(n)
						shot.Emitted += n
					end
				end)
			end
		end
	end
```

KID SAFETY: paid grants not touched (display-only client change; CosmeticFx sends nothing; PurchaseFinished only in server PassService and ReceiptService, unchanged). ProcessReceipt count 1 (ReceiptService:82), untouched. PolicyService not applicable. No free text, TextBox, UI or remote change (WardrobeProbe's Studio-only Locker_Equip:FireServer unchanged). No client-supplied amount, reward, position or outcome; onKill/onWin drops unchanged. D6 unchanged: volumes move spawn points only, and no joiner carries Flash.

VERIFIED CORRECT:
- Security and publish safety: no remote touched. Theme.KitArt.Enabled = KIT_ART_ENABLED = IS_STUDIO (Theme:25, 828); ClientMain:83 requires CosmeticFx only behind it; Init returns before `running = true` and volumeFolder(); makeVolume needs `running`; SyncPreview/PlayPreview return when CosFx.Enabled() is false. The server loads only CosFx (new module scope: three GetEnumItems maps and `VOLUME = COS_FX.Volume`; no instance).
- Data: no DataStore or schema code; schema-guard v3, ac396a5502ad4479.
- File identity and digests (reviewer's own chain.mjs): manifest-vs-disk 0 mismatches over 155 rows; new files match the six bytes/djb2 pairs; chain 2032816716 -> 3191539415 -> 4244284485 -> 476570032 -> 3851650452 -> 1590750347 -> 1876576668 exact; LF, no BOM, --!strict; new\ = lint\.
- Single funnel: cloneEmitter has one call site (cloneAttachment:466), makeVolume one (cloneAttachment:471); the only Instance.new calls are the Folder (407), the Part (430) and the holder Attachment (458); the only other Clone is Win_Beam's Beam (1268). The cloneEmitter block is byte-identical to base (1217 bytes) with the ringspeed #1 candidate verbatim.
- Never under a character: emitter.Parent = part, then part.Parent = volumeFolder() (a Folder directly under Workspace, recreated if gone); no weld; Archivable false, Anchored, CanCollide/CanTouch/CanQuery/CastShadow false, Massless, Transparency 1; only the holder Attachment goes under the root.
- First CFrame before the first Emit: computed and set before anything is parented, before applyRates and before startShot's EmitAt 0 burst; equals the follow target.
- Follow: skips unparented Part or Anchor; arrays trimmed each frame; one BulkMoveTo(FireCFrameChanged) per Heartbeat, none at count 0; step order scan -> orbitAll -> followVolumes -> fadeBeams inside step's pcall.
- Teardown on every path: destroyHolders (attach remake, setTier Off past DetachSeconds, dropEntry on id/template/worn/part change, host gone, dropAll, PointMotes change, _SetFeet, _ClearFixtures, clearRoomEntries via SyncPreview and ClearPreview); endShot (timer, PlayPreview replace, ClearPreview, _ResetPlays); attached() requires every volume part. Real room exits call ClearPreview before the clone is destroyed (WardrobeStage.Leave 1716/1721; ChestCutscene.Stop 1917). No leak across the room or the chest reveal.
- Lead, pairs and orbits: no AuraRing_ row carries Shape (V2 holds the rule); {Emitter, Source} pairs and names kept; Orbit.Attachment still the holder; Holders typed { Attachment }, Volume { Part: BasePart, Anchor: Attachment, Lift: CFrame }.
- Validate V1-V3 and the row check match D2; the reviewer's independent recompute over 43f+43g gives 34 templates and 13 joiners equal to D2's table and volume-plans.json, 0 V1/V2/V3 faults; every joiner is EmissionDirection Top or Bottom.
- C134 marks (FxHarness edits only rowsMark; FxMarks stays 12): mark 1 control needs >= 4 problems AND "Shape Torus"; mark 2 volumes.town equals the joiners over attached aura rows and > 0, control unchanged; mark 8 real.volumes 5/5 and real.follow, control the AND of OLD_FEET, AuraInMatch and PointMotes; mark 10 through _HoldersOf; mark 11 per-card volumes and close 0, control needs keptVolumes > 0; mark 12 volumes 0 with _ResetPlays first, control needs volume parts > 0. resetAll's PointMotes false is a no-op when already off.
- Performance: no new Connect; O(entries) per frame; parts bounded (MaxCrowd 49, room 4, shots 3); no client Workspace watcher meets the Folder; CanQuery false keeps parts out of raycasts and floorUnder.
- Conventions: every tunable a frozen Theme.Fx.Cos.Volume row; named constants; StyLua and Selene clean.
- Scripter's SPEC GAPS 1-9: all accepted (7-field VolumePlan; name maps instead of pcall; stronger Torus control; stronger mark 12 control with _ResetPlays; mark 11 gated on keptVolumes; volumes need `running`; Debug().volumes.moved and KillFx filing; no runtime lead guard, V2 is the single definition; make_fx_ladder refresh by the Game Master).
- Scripter's ISSUES: #1 (KeepFx leaves room volumes until ClearPreview) accepted as is (Studio-only; every real close calls ClearPreview first); #3 accepted as runtime items.
- Readers switched to _HoldersOf now see only tracked holders; mark 12's global prefixed count still catches an untracked leftover.

Not confirmed (for the C134 session and retake part 2):
1. Bottom-facing Disc emission (R-V1) for Frost Snow_2, Confetti 1-3 and Starfall Star_2 (D12 items 1, 2, 7; lever Volume.DirectedShape = "Box").
2. Cylinder axis and fill with Dir Top (Fireflies, Beam Star_3, Gold, Starfall Spark_3), and Leaf Swirl's ShapePartial 0.8 ring at 1.52-1.9 studs.
3. LockedToPart motes riding a BulkMoveTo-moved anchored part while walking (one valid still mid-walk; C134Aura real.follow).
4. Walkthrough steps 2 and 5, plus a Client chunk finding no CosFx_Volume_* with a Model ancestor (the abort condition).
5. C135 rerun; after the reveal's Stop, Client CosmeticFx.Debug().volumes room 0, shots 0.
6. No "[CosmeticFx] a frame failed" in the console over the session.
7. Mark 1's evidence reads control problems >= 4 "(volumes true)".
8. C134Off's informational leftAfterOff now reads 1 (the empty Folder); not judged; newInstances stays 0.
9. No Luau type checker ran; strict-mode warnings only in Studio's Script Analysis.
10. Issue #1's behaviour was not observed.

WAITING ON AIDEN:
- None. The spec's four studio_ui asks stand as filed; the save ask covers these six files.

FIX ORDER: n/a; nothing blocks. Apply as prepared, in order Theme, CosFx, CosmeticFx, FxProbe, WardrobeProbe, FxHarness; read each back by bytes/djb2 (90107/385087891, 44041/64495891, 66770/2073703289, 89927/3028550420, 120000/3603604762, 43950/3009686574); expected digests 3191539415, 4244284485, 476570032, 3851650452, 1590750347, 1876576668; then mirror, mirror-gate, and the session. Theme first. LOW #1 goes into the (b) delta or the next CosmeticFx touch.

VERDICT: PASS
