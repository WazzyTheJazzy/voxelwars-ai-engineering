=== REVIEW REPORT ===
Cycle: 8
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-008/luau-reviewer.md
Architecture: gamemaster/architecture.md (cycle 8 patches Q1-Q59, gamemaster/reports/cycle-008/roblox-architect.md, read in full)
Task: review round 1 of cycle 8: the M1 LOW batch #21-#25 and #27 in Balance, GuideRules, GuideTrailRules, GuideTrail and GuideView (#26 is walkthrough-only).
Scope: FOCUSED — 5 changed scripts, every changed hunk read against the cycle-7 staged mirror (commit 5bd8dcb, `git diff 5bd8dcb`). 7 integration points checked:
- GuideView.updatePlaceFields against GuideRules.ladderSide and the jumpSide hold;
- GuideTrail.ensureShape against GuideTrailRules.swimRoute's `swimObstacles`;
- GuideTrail.sampleHeight against GuideTrailRules.cellSpan;
- refreshWorldFilter's only caller (the World-frame buildRoute);
- sampleHeight's two callers (buildProfile and writePointAttributes, both at the tick);
- the Sloop template's RudderBlade (a direct child Part of Sloop);
- the Balance keys against KEY_TYPES.
Out of scope: the 15 untouched scripts (djb2 equal to cycle 7), and GuideTrail's tilt, placement and visibility sections, which have no diff hunk and were reviewed in cycle 7 rounds 3 and 4.
Completeness: every hunk of the 5 changed scripts read to its end, and the counts match.
- My djb2 of each mirror file equals its manifest entry (2026-09-26T21:14:43Z, 20/20).
- A read-only Studio inventory this run matches the mirror exactly:
  - Balance 3444285963/13865/327;
  - GuideRules 2602603599/19577/553;
  - GuideTrailRules 3144010475/30054/887;
  - GuideTrail 952763621/56326/1658;
  - GuideView 376303810/50357/1548;
  - the other 15 unchanged.
- `--!strict` on 20/20. No ServerStorage.AgentHelpers. Camera children 0.
Play session: none. The coordinator confirmed none was running, and my Edit calls succeeded. Studio use was read only: one hash inventory, and one pure-Luau route sweep that required no module and created no instance.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate ids to judge. remote-audit 0 (handlers 2, callers 2), exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0; blocking 0. 20 scripts mirrored (2026-09-26T21:14:43Z).

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in place. No server script or remote changed; cycle 7's 0-match greps for "PurchaseFinished" and "ProcessReceipt" stand.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable, no paid random items or trading.
- Free text between players: no game TextBox. The changes are route math, height sampling, a ray filter and one cue rule.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed (2 client fires, 2 handlers). Everything here is client presentation.

VERIFIED CORRECT:
- #21, edgePlacement unchanged wherever the centre lies in the track (GuideRules:406-481):
  - With minY ≤ 0.5 ≤ maxY, `originY = max(minY, min(0.5, maxY))` is exactly 0.5.
  - Every ray formula then reduces term for term to cycle 6's (`originY + dy·t`, `(minY − originY)/dy`, …).
  - The only other change is the no-crossing fallback: (0.5, minY) becomes O. It is unreachable from an interior point. The six checked segments cover the whole boundary of the track (the rectangle minus the notch, including the notch-rewrite cases), so a ray from the centre always crosses it.
  - The behind dock, the no-direction park (0.5, minY, 0) and the rotation are untouched.
  - On short layers O sits on the track, so the arrow is always on its ray or at O. This agrees with the scripter's 20000-case bit-identical sweep and 37509-case short-layer sweep.
- #25, ladderSide pure and matching the jumpSide hold (GuideRules:364-372):
  - It reads only Balance.Guide.SideHysteresisStuds: LadderStarboard when localX > hold, LadderPort when localX < −hold, else current. NaN keeps current.
  - It is the same rule and threshold as GuideView's jumpSide (`> SideHysteresisStuds` starboard, `< −SideHysteresisStuds` port).
  - GuideView's only diff is the one hunk in updatePlaceFields that replaces the distance compare. The one-ladder fallbacks are untouched.
  - The ladders sit at local x ±11, z 0, so the held side is also the nearer ladder outside ±2.
- GuideView's 187 locals: my top-level local count reads 187, unchanged from cycle 7, because the change is inside a function. This matches the scripter's +12/+13 compile and +14 fail.
- #22, the awayFrom side and the fallback off with it (GuideTrailRules detour and swimRoute):
  - With awayFrom, the side is sign(this box's centre − awayFrom's centre) on the other axis. When that is 0, the ordinary rule applies.
  - The other-side fallback runs only when `awayFrom == nil`.
  - swimRoute detours each `shape.swimObstacles` box (in SwimObstacleNames order, padded by HullSwimPadStuds, awayFrom = the hull) after the hull detour. A nil or empty table gives cycle 7's route.
  - My independent sweep of the as-built logic (inline, byte-equivalent) gave:
    - the check rows exactly: swim off stern (5, 33) `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort` 57.9, and (5, 34) 57.4;
    - over 47252 swims to the ladderSide target (0.5-stud grid, both held ladders near the centreline): 0 legs through the hull, 0 vias inside the hull, and 0 later legs within a chevron half-width (2) of the rudder. The 4-wide chevron clears the blade.
    - The only rudder crossings (6) and long routes (22) start exactly on the hull's stern face or side face, where a character root cannot be.
- #22, swim obstacles outside insideHull (GuideTrail ensureShape):
  - Each SwimObstacleNames part is boxed with readBox into a preallocated `_derived.swimObstacleBoxes` box, with no insideHull test, and a missing part is skipped. The table is cleared and refilled on the completing pass of each new ship or HullRoot.
  - RudderBlade is a direct child Part of the Sloop template (Studio read).
  - The spec accepts the "missing means absent" assumption. If a part ever streamed late, the fallback is cycle 7's swim route, which is cosmetic.
- #24, cellSpan deterministic and taking the highest cell:
  - cellSpan = floor((c − s)/size), floor((c + s)/size). It gives the same pair on either side of an edge within the 0.001 slack, and one cell elsewhere.
  - sampleHeight reads every cell in cellSpan(x) × cellSpan(z), at most 4, and takes the highest. In the Ship frame the sample is water only when every cell is MISS. In the World frame it takes the highest max(hit, sea).
  - Rays are cast only for new cells. CELL_EDGE_SLACK_STUDS is a named float tolerance, like TOUCH_STUDS, as specified.
- #23, the world filter rebuilt only on a change (GuideTrail refreshWorldFilter):
  - It is called only from the World-frame branch of buildRoute, at the tick.
  - It compares the kept list, in order, with Workspace.Ships plus every `Players:GetPlayers()` Character, and builds a new list and sets FilterDescendantsInstances only on a difference. There are no connections.
  - The per-tick GetPlayers() array is a tick-rate allocation, not per frame.
- No per-frame allocation or raycast:
  - GuideTrail's diff has no hunk in render, placeChevrons, updateVisibility or the tilt section (hunks end at buildRoute:1237 and buildDerived:1597).
  - sampleHeight's only callers are buildProfile (1080) and writePointAttributes (1191), both at the tick.
- The validate additions: KEY_TYPES gains SwimObstacleNames ("table"), and validate gives one line per non-string entry (the list may be empty). VIA_A/VIA_B are built for ObstacleNames and SwimObstacleNames. The scripter's negative cases each give one line.
- #27, 4 / 2.5 / 1 on the 0.5 grid:
  - WidthStuds 4 and RowNarrowStuds 1.5 are both on the grid (GRID_KEYS includes RowNarrowStuds). The rows are 4, 2.5 and 1, and the tip rule gives 4 − 3 = 1 ≥ 0.5.
  - Half the width equals ObstaclePadStuds (2), so a wing reaches a padded face and does not pass it.
  - Guide.Trail has 49 keys, deep-frozen, including SwimObstacleNames.
  - The ObstaclePadStuds, SideHysteresisStuds and chevron-block comments carry the architect's text.
- Memory and lifecycle: no new connection, instance or per-frame state. The swim obstacle boxes are preallocated, and the world filter list is replaced only on a change.
- Scripter's issues judged:
  - #1 (the in-play step-1 tilt line not run; Studio drew no frames): not a code defect. The tilt section is byte-identical to cycle 7's fix3, which passed. It stays under Not confirmed.
  - #2 (on 133-194 px layers a below-screen target docks at bottom-centre O): accepted as designed (Q12, "with no crossing, the arrow sits at O").
    - It is never worse than cycle 6, which parked such targets at the top centre off their ray.
    - It applies only below 194 px, which is no current device.
    - A side dock for down-left and down-right targets on tiny layers would be an architect/ui-designer refinement, not a defect.
- Not confirmed (static; for roblox-playtester and computer-player, with Studio in front and RenderStepped above 0):
  - the step-1 tilt pass line;
  - the edge-cell deck chevron reading buried 0 in play;
  - the steps 8-9 swim reads with the rudder route;
  - the ride probe with empty ≤ 3 (#26);
  - a multi-player world filter, which the MCP cannot run;
  - the ui-designer's judgement of the 4/2.5/1 arrowheads.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
