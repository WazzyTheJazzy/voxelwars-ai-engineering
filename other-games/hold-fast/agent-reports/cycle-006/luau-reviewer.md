=== REVIEW REPORT ===
Cycle: 6
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-006/luau-reviewer.md
Architecture: gamemaster/architecture.md
Task: review round 1 of cycle 6 (M1 polish): Balance, GuideRules (close-gate coach, edge keep-out), GuideView (_gateDistance, _layer), HudController (#7), UIAnimations (#8), HelmService (#15)
Scope: MEDIUM — 6 scripts read in full (3599 lines: Balance 251, GuideRules 523, HelmService 418, GuideView 1446, HudController 898, UIAnimations 63), 11 integration points checked; out of scope: the 12 unchanged scripts (hash-identical to the reviewed cycle-5 mirror; `git diff --stat` shows only these 6 plus the manifest)
Completeness: every in-scope script read to its last line, counts matched. At review start I computed djb2 over each Studio Source in Edit: 18/18 equal the cycle-6 manifest. So the mirror files I read are byte-identical to Studio, and I confirmed the cited lines with script_read.
Play session: running per get_studio_state (Play; Client+Server; the player is Partydude896 per script_grep paths). I did not start it. It began mid-review, after my Edit reads (hashes, compile, geometry, check chunks). After that I read only through script_read/script_grep and the hash-verified mirror, and ran no Client/Server execute_luau.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: GuideView's main chunk has 2 local registers of headroom
Location: StarterGui.ShipHud.GuideView:161-168 (top-level constants; use sites 355, 856, 857, 868, 905, 1158, 1165, 1257, 1258, 1260, 1265)   (mirror: gamemaster/src-mirror/StarterGui/ShipHud/GuideView.luau:161)
Expected: room for the next top-level local.   Actual: I checked this with loadstring in Edit. The Source compiles with +2 extra top-level locals. With +3 it fails: "Out of local registers when trying to allocate readLayerGeometry: exceeded limit 200".
Impact: none today. The next top-level local anyone adds makes GuideView fail to compile. HudController's pcall then warns "GuideView failed to load" and the whole tutorial guide disappears.
- LOW, not MEDIUM: the scripter's 18/18 loadstring check and playtester Test 8 both catch it before a player does.
- The scripter's `_layer` consolidation is sound. `_layer` is a typed table allocated once. The render path reads its fields without allocating, and its semantics equal the spec's `_edgeMinPx` and `_edgeHalfHeight`.
Fix: luau-scripter — at the next GuideView touch, before adding any top-level local, fold the 8 ATTR_* constants into one frozen table (frees 7 registers, headroom 9). The ATTR_* names are used off the per-frame path. Then rename the 11 use sites: ATTR_MODE→ATTR.Mode, ATTR_WORLD_POINT→ATTR.WorldPoint, ATTR_SHIP_LOCAL→ATTR.ShipLocal, ATTR_KEY→ATTR.Key, ATTR_STEP→ATTR.Step, ATTR_FLOW→ATTR.Flow, ATTR_GATE_DISTANCE→ATTR.GateDistance, ATTR_CUE→ATTR.Cue. Keep the loadstring compile check in VERIFICATION. The TARGET_* block (122-130) is the next candidate if more room is needed. architect: record the ceiling in GuideView's spec, and require that new GuideView constants go into a table.
Current code:
```lua
local ATTR_CUE = "GuideCue"
local ATTR_STEP = "GuideStep"
local ATTR_FLOW = "GuideFlow"
local ATTR_KEY = "GuideKey"
local ATTR_GATE_DISTANCE = "GuideGateDistance"
local ATTR_MODE = "GuideMode"
local ATTR_WORLD_POINT = "GuideWorldPoint"
local ATTR_SHIP_LOCAL = "GuideShipLocal"
```
Replacement code (complete function or block, paste as-is):
```lua
-- Debug attribute names on GuideLayer. One frozen table on purpose: this main chunk sits near
-- Luau's 200-local limit, so new constants join a table instead of adding top-level locals.
local ATTR = table.freeze({
	Cue = "GuideCue",
	Step = "GuideStep",
	Flow = "GuideFlow",
	Key = "GuideKey",
	GateDistance = "GuideGateDistance",
	Mode = "GuideMode",
	WorldPoint = "GuideWorldPoint",
	ShipLocal = "GuideShipLocal",
})
```

#2 [LOW]: Architecture wording does not match the as-built coach boundary and edge track
Location: gamemaster/architecture.md:939 (rudderCoach) and :946-949, :1032 (edgePlacement, `_edgeHalfHeight`). Code: ReplicatedStorage.Shared.GuideRules:321-339, :398-404; StarterGui.ShipHud.GuideView:1364-1367   (mirror: gamemaster/src-mirror/ReplicatedStorage/Shared/GuideRules.luau:321)
Expected: the spec states the as-built behaviour.   Actual: three places differ.
- (a) Line 939 says the coach and the chunk "differ only at exactly 5°, which is harmless", where the coach "shows nothing". Rule 3 now changes that. At exactly |rel| = 5.0, rudder ±1 toward the gate, with the gate inside the ±1 circle but outside the ±2 circle, the coach shows the same turn again, while the chunk's `wanted` centres (a ≤ 5).
  - I swept 136,895 cases of coach against chunk. Only 2 contradictions appeared: (5, 1, 25) and (−5, −1, 25).
  - NextGateRelDeg is an unrounded float (CourseService:185 → ShipMath.relDeg:27), so this cannot occur in play. The code matches the spec's rules 1-5 exactly (independent oracle, 0 mismatches), so only the sentence is wrong.
- (b) The scripter's documented departure (scripter ISSUES #2a) is sound. GuideRules:398-404 shifts the ray track right of the chat notch when the tightened track lies wholly beside it, and drops the notch cut when the track lies wholly below it. This happens only at half heights above 0.143 (layers under about 140 px). At every real size the notch is used as before: 69,120 design-size cases are identical to cycle 5.
- (c) The half height adds EdgeArrow.Size.Y.Offset (0 today) to Scale × height (GuideView:1366). This is also sound.
Impact: none for players. A future reader of the spec would expect silence at exactly 5°, and would not know the notch rule or the Offset term.
Fix: architect — replace the three passages with the text below. No code change.
Current code:
```text
  - Rules 1 and 4 stay exclusive (turn past 20, centre inside 5). The chunk centres at a ≤ 5, so the two differ only at exactly 5°, which is harmless.
      - edgePlacement's 6th argument is `_edgeHalfHeight` (cycle 6, bug #18) = max(EdgeArrow.Size.Y.Scale × layer height, `_edgeMinPx`) / (2 × layer height).
```
Replacement code (complete function or block, paste as-is):
```text
  - Rules 1 and 4 stay exclusive (turn past 20, centre inside 5). The chunk centres at a ≤ 5, so the two differ only at exactly 5°: there the chunk centres, and the coach shows nothing, or (rule 3, at ±1 toward a gate inside the ±1 circle) the same turn again. NextGateRelDeg is an unrounded float, so this never matters in play.
      - edgePlacement's 6th argument is `_edgeHalfHeight` (cycle 6, bug #18) = max(EdgeArrow.Size.Y.Scale × layer height + EdgeArrow.Size.Y.Offset, `_edgeMinPx`) / (2 × layer height).
    - (add under edgePlacement's halfHeight bullets, after line 947) If the tightened track lies wholly beside the chat notch (EdgeNotchMaxY ≥ maxY), the ray track starts at x = EdgeNotchMaxX. If it lies wholly below the notch (EdgeNotchMaxY ≤ minY), nothing is cut. Both happen only at half heights above about 0.143 (layers under 140 px). The behind dock keeps EdgeMinX.
```

KID SAFETY:
- Paid grants: no purchases in place (0 PurchaseFinished, 0 MarketplaceService in all 18 scripts)
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random or trading
- Free text between players: none. No script references TextBox (0 hits in the 18 hash-verified scripts), so no TextBox text can reach a remote, and the UI Brief (architecture:1992) has none. I could not re-run the instance inventory because Edit became unavailable when the play session started.
- Client-supplied amount/reward/position/outcome: none; Helm_Command takes an index into Content.HelmCommands and Ship_ReturnRequest takes nothing (both unchanged); the new GuideGateDistance is a client-local debug attribute on PlayerGui GuideLayer, never sent

VERIFIED CORRECT:
- Security:
  - No handler changed. Helm_Command (HelmService:309-353) keeps its checks: RateLimiter.allow, typeof, NaN/integer, range 1..#HelmCommands, character guard, SeatPart == HelmSeat, the helmsman's UserId and the Sinking gate.
  - Direction: 2 client FireServer (HudController:419, 873) against 2 OnServerEvent (HelmService:412, BoardingService:477). No server FireServer, no client OnServerEvent.
  - GuideRules, GuideView and UIAnimations fire nothing.
  - (f) HelmService's diff against the committed mirror is logging only. It is the `: boolean` return, `local handedBack = pcall(root.SetNetworkOwner, root, player); return handedBack`, `return false`, and the warn branch at 159-162.
    - This is the round-5 block (architecture:777-788) token for token.
    - The other callers discard the result: handBack's task.defer :112, ship gone :148, timeout :175.
    - There is no retry. The guard and every side effect are unchanged.
- Data: no DataStore, SetAsync, UpdateAsync or MarketplaceService anywhere; schema-guard skipped (no data module in M1).
- Memory and lifecycle:
  - HudController adds two tween refs. playStepPulse and slideToast cancel and replace them per event (restPulse :277, restToast :252), so there is one writer each and a re-trigger restarts from rest.
  - No new connection: the single ReducedMotionEnabled connection (:817) now calls applyReducedMotion. That runs applyFinderBob, then rests the pulse and the slide when reduced motion is on.
  - Both animations check reducedMotionOn() before playing. No per-frame work: at most one Tween per StepDone or toast.
  - ShipHud has ResetOnSpawn=false, so this state lives once per session.
  - GuideView adds no connection, and `_layer` is allocated once. The render path does arithmetic only: edgePlacement → edgeTrackY and `_layer` field reads.
  - `_gateDistance` is cleared at the top of every buildSnapshot (:773) and set only for a streamed-in CourseGates trigger (:711-715). It is nil for the lane exit, the bearing fallback, no ship or Off. updateGateTarget now runs before updateMotionFields (:839-840).
- Cross-system:
  - Callers: rudderCoach's sole caller is GuideView:667 (3 args); edgePlacement's is GuideView:1128 (6 args).
  - Content.MessageIndex.StepDone exists (Content:128).
  - Studio instances as specified:
    - TutorialPanel: AnchorPoint (0.5,0), Position (0.5,0,0.02,0), Size (0.40,0.09). StepPulse is its only UIScale (Scale 1). The pulse's peak bottom is 0.1172, below CompassBar's top at 0.12.
    - Toast is at (0.30,0.19). The slide starts at 0.17, CompassBar's bottom edge (CompassBar y 0.12..0.17).
    - EdgeArrow: Size (0.09,0.09) RelativeYY, AnchorPoint (0.5,0.5), UISizeConstraint MinSize (40,40). This matches readLayerGeometry's formula.
  - One writer per property: grep shows HudController alone writes toast.Position (:258-270) and StepPulse.Scale. UIAnimations touches GuiButtons only; TutorialPanel is a Frame.
  - Balance: each of the 10 new rows has exactly one reader. Guide has 46 keys, which equals REQUIRED_GUIDE_KEYS (46), and validate() returns empty.
  - (c) UIAnimations requires Balance through the same WaitForChild chain HudController:32-33 already uses, and Balance requires nothing, so there is no nested yield. The require runs before the wiring loop, and there is no yield between that loop and DescendantAdded, so no button misses feedback. A missing Balance stops only this script (the architecture's accepted edge case).
- Coach and edge math (a):
  - How I ran it: against Balance, Content and GuideRules loaded from their Source (loadstring + setfenv with a require shim). This creates no instance and bypasses the Edit-VM module cache.
  - The architecture's extended check returns 0 failed.
  - With a nil, NaN or ±inf distance, the coach equals the committed cycle-5 coach in 28,820 of 28,820 cases.
  - An independent oracle of Scripts Detail rules 1-5 agrees in 136,895 of 136,895 cases (rel −180..180 step 0.25, notch −2..2, 19 distances).
  - R = 22 / rad(10) = 126.051. This is the same expression as the chunk (architecture:2893). The chord test D < 2R·sin a is exactly |gate − circle centre| < R, since D² − 2DR·sin a + R² < R².
  - Edge: I swept 172,800 cases: 20 layer heights 200-2160 px with the real arrow half height, 6 aspects, 360 directions, front and behind, both sides.
    - 0 place centre ± half height ± EdgeNudgeScale outside 0.255..0.615, and 0 put x outside the track.
    - The 69,120 cases at half height ≤ 0.045 (layers ≥ 444 px) are identical to the cycle-5 track.
    - The track is 0.33..0.5405 at 320 px and 0.33..0.5474 at 360 px.
- Conventions:
  - 18/18 compile (loadstring, Edit) and have `--!strict` on line 1.
  - task.* only; no wait(/spawn(/delay(, no two-argument Instance.new, no loadstring, no TODO.
  - UIAnimations holds no literal 0.08/0.97/0.15. The new HudController constants (REST_SCALE, PULSE_REPEAT_COUNT, PULSE_REVERSES) are structural and named.
  - HudController has ≥ 60 locals of headroom.
- Not confirmed (runtime; static reads cannot see these):
  - ui-designer: the pulse and slide look, and the reduced-motion rest mid-tween (1651x1153, 844x390, 800x360).
  - roblox-playtester Test 8: a clean boot with no GuideView, HudController or UIAnimations warning.
  - computer-player:
    - row 5 coach reads, and step 10 `close=`/`dist=` within 240 s (the coach converging at Gate3 and FinishGate under replication lag);
    - `gd` and `eh` on an Edge read;
    - the console after the helm exits at steps 6 and 8. "placed, not handed back" should not appear; it only fires if CanSetNetworkOwnership is false or SetNetworkOwner throws after placement.
  - Game Master:
    - Source hashes were verified at review start. The play session (player Partydude896, the account in scripter ISSUES #3) began mid-review, so the step-5 re-mirror and hash check are what prove nothing changed after my read. Confirm who is in the session.
    - The session must be stopped before step 5.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (LOW only: #1 at the next GuideView touch, before any new top-level local; #2 any time)

VERDICT: PASS
