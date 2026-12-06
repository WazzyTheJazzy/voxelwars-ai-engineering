assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 13 (the decisive probe of buglist #29; run on the CLIENT datamodel of a short Studio play session, then play stopped; nothing persisted).
-- Run order that produced the finding (Studio "music game", play solo, DevHooks Invoke("Track", "boss1") on the Server to put the boss set on the wall):
--   a) read the live RivalPanel.RivalView: camera (0, 4.21, 7.67) FOV 30, WorldModel > Volt, Head bone (-0.20, 3.81, -0.22) (inside the frame), panel and view Visible, ImageTransparency 0.
--   b) copy that RivalView into a ScreenGui in PlayerGui                                  -> VOLT draws, waist-up, as intended.
--   c) copy it into a SurfaceGui that is a CHILD OF A WORKSPACE PART (like HeadlineGui)    -> nothing draws, not even the ViewportFrame's own solid background;
--      a plain red Frame and a TextLabel in the same SurfaceGui draw. Four settings of the SurfaceGui (PixelsPerStud / FixedSize, LightInfluence 0/1, Brightness 1/1.2,
--      AlwaysOnTop) and a BillboardGui behave the same: no ViewportFrame draws in any GUI whose parent is in Workspace.
--   d) the same copy in a SurfaceGui parented to PlayerGui with Adornee = the part (code below) -> VOLT draws on the part, beside the red control Frame.
-- Variant d, the one that works (Client):
local pg = game:GetService("Players").LocalPlayer.PlayerGui
local part = Instance.new("Part")
part.Name = "W5_ProbeAdornee"
part.Anchored = true
part.CanCollide = false
part.CanQuery = false
part.Size = Vector3.new(14, 14, 0.2)
part.Position = Vector3.new(-30, 22, -30)
part.Parent = workspace
local g = Instance.new("SurfaceGui")
g.Name = "W5_ProbeAdorneeGui"
g.Adornee = part
g.Face = Enum.NormalId.Back
g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
g.PixelsPerStud = 20
g.LightInfluence = 0
g.ResetOnSpawn = false
g.Parent = pg
local c = workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel.RivalView:Clone()
c.CurrentCamera = c:FindFirstChildOfClass("Camera")
c.Size = UDim2.fromScale(0.6, 0.6)
c.Position = UDim2.fromScale(0.02, 0.02)
c.BackgroundTransparency = 0
c.Parent = g
-- cleanup (also done at the end of the session): g:Destroy(); part:Destroy()
