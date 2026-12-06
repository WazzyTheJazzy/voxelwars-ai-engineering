=== GAME MASTER: BEACON CHECK AND STEP-7c CAPTURES (cycle 15) ===
2026-09-30, Studio c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST), local Play, render gate held (display hold running; Studio in front).

1. computer-player call V's LOW #1 ("VoyageBeacon glyph not visible in captures") checked.
- Edit read: VoyageBeacon and ChartBeacon have identical settings (Size 56x56 offset, AlwaysOnTop true, LightInfluence 0, ZIndexBehavior Global; Glyph Size (1,0,1,0), TextScaled false, TextSize 48, GothamBold, TextTransparency 0, Visible true).
- Lit session (DevSeedJson G only): render 36/s; the Client read `beacon enabled=true adornee=Workspace.Terrain.VoyageBeaconPoint at=21, 15, 252 maxd=400 size={0, 56}, {0, 56} glyphVis=true text=⛵ bounds=44, 48 abs=56, 56 ... ownShipMarker enabled=true`.
- The same frame captured two ways: the MCP screen_capture shows NO beacon; T-Interactive/tools/capture-studio.ps1 (PrintWindow) shows the ⛵ beacon above the VoyageBoard (c15-beacon-check.png). So the MCP screen_capture does not draw BillboardGuis; the beacon renders. Call V's #1 is a capture-tool limitation, not a bug (closed; a luau-notes candidate).

2. Step-7c captures for the ui-designer (the MCP captures call V took are not files, and they omit BillboardGuis), taken with capture-studio.ps1 in one lit session (Edit: DevSeedJson G with <today> 20726, DevFriendsJson F, DevTeleportScript "FailInit:GameFull,Succeed"; transports: AgentControl.teleport to the stand point (21, 7.5, 248), a 1 s Left-arrow camera turn, VoyagePrompt InputHoldBegin/End, user_mouse_input clicks on GoButton and Friend1 by instance path):
- c15-v-panel.png: the open panel; Client read `open=true crew=true tiles=Friend1=169x269,Friend2=169x269,Friend3=169x269 window=683 canvas=683` (fix round 2 works in play: canvas = window, no scroll bar, each tile (window-8)/4).
- c15-v-armed.png: GoButton armed after one click.
- c15-v-toast.png: two clicks 400 ms apart -> the fake FailInit:GameFull -> "Couldn't set sail. You're still here ⚓"; Server Voyage read `... handoff= busy=false voyages=1 ... fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull ... refused=Failed`.
- c15-v-curtain.png: after 11 s, the panel reopened; Friend1 (Tester A) clicked twice -> the curtain; Server `Handoff=Sailing | ... handoff=Sailing busy=true voyages=2 ... fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed ...` (call V's proof state, reproduced).
- c15-beacon-check.png: the beacon (above).
Play stopped; Edit; attributes cleared (attrs=0); helpers still installed.
