-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), chunk 50i (Edit): the capture rig for the bed-sign candidates. It changes
-- nothing in the place. Each frame is a CLONE of Bed1's SignGui, parented in CoreGui (not saved, not replicated) with Adornee = the real
-- BedSign part and ZOffset 1, laid out as a named variant and filled with sample words; only the Studio camera moves (its pose is kept on
-- the first call in _G.UiDesignerView and put back by _G.UiCapCleanup, which also removes the rig).
--   _G.UiCap(variant, owner, days, bedIndex?)  builds the frame on that bed's sign (default Bed1)
--   _G.UiCamera(name, bedIndex?)               "walk" (a player standing on the BedWalk's centre, Classic camera 12.5 studs behind the head,
--                                              15 degrees down, looking at the head), "near" (the player two studs in front of the sign),
--                                              "close" (8 studs out, aimed at the sign, for the layout detail)
-- Variants (canvas px of 480 x 240):
--   shipped  Panel 12-200, Owner 72 in a 144 px box at 18, Days 46 at 150 (file 17's compact layout)
--   A        file 11's geometry: Panel 16-220, Owner 76 in a 153.6 px box at 16.8, Days 44 at 171.6, both labels 440 wide
--   B        A re-balanced for the raised sign: Panel 14-222, Owner at 19, Days at 173
--   C        B with Owner 64 (the middle size for names of up to about 14 letters)
--   D        B with Owner 56 (the size whose two lines hold a 22-letter name)
local CoreGui = game:GetService("CoreGui")
local ff = workspace.Map.FestivalField
local camera = workspace.CurrentCamera
if _G.UiDesignerView == nil then
	_G.UiDesignerView = { cframe = camera.CFrame, fov = camera.FieldOfView }
end
local VARIANTS: { [string]: any } = {
	shipped = { panel = { 0.0333, 0.05, 0.9333, 0.7833 }, shadow = { 0.0333, 0.0667, 0.9333, 0.7833 }, owner = { 72, 0.075, 0.9, 0.6 }, days = { 46, 0.625, 0.9, 0.1917 } },
	A = { panel = { 0.0333, 0.0667, 0.9333, 0.85 }, shadow = { 0.0333, 0.0833, 0.9333, 0.85 }, owner = { 76, 0.07, 0.9167, 0.64 }, days = { 44, 0.715, 0.9167, 0.195 } },
	B = { panel = { 0.0333, 0.0583, 0.9333, 0.8667 }, shadow = { 0.0333, 0.075, 0.9333, 0.8667 }, owner = { 76, 0.0792, 0.9167, 0.64 }, days = { 44, 0.7208, 0.9167, 0.1917 } },
	C = { panel = { 0.0333, 0.0583, 0.9333, 0.8667 }, shadow = { 0.0333, 0.075, 0.9333, 0.8667 }, owner = { 64, 0.0792, 0.9167, 0.64 }, days = { 44, 0.7208, 0.9167, 0.1917 } },
	D = { panel = { 0.0333, 0.0583, 0.9333, 0.8667 }, shadow = { 0.0333, 0.075, 0.9333, 0.8667 }, owner = { 56, 0.0792, 0.9167, 0.64 }, days = { 44, 0.7208, 0.9167, 0.1917 } },
}
local function root(): ScreenGui
	local r = CoreGui:FindFirstChild("ZZ_UiDesigner117")
	if r == nil then
		r = Instance.new("ScreenGui")
		r.Name = "ZZ_UiDesigner117"
		r.ResetOnSpawn = false
		r.Parent = CoreGui
	end
	return r :: ScreenGui
end
_G.UiCap = function(variant: string, owner: string, days: string, bedIndex: number?): string
	local v = VARIANTS[variant]
	assert(v, "unknown variant " .. variant)
	local k = bedIndex or 1
	local sign = ff.PrizeBeds["Bed" .. k].BedSign
	local name = "Sign_" .. k
	local old = root():FindFirstChild(name)
	if old then old:Destroy() end
	local g = ff.PrizeBeds.Bed1.BedSign.SignGui:Clone()
	g.Name = name
	g.Adornee = sign
	g.ZOffset = 1
	local function put(child: GuiObject, p: { number }, isText: boolean)
		if isText then
			(child :: TextLabel).TextSize = p[1]
			child.Position = UDim2.new(0.5, 0, p[2], 0)
			child.Size = UDim2.new(p[3], 0, p[4], 0)
		else
			child.Position = UDim2.new(p[1], 0, p[2], 0)
			child.Size = UDim2.new(p[3], 0, p[4], 0)
		end
	end
	put(g.Panel, v.panel, false)
	put(g.PanelShadow, v.shadow, false)
	put(g.OwnerLabel, v.owner, true)
	put(g.DaysLabel, v.days, true)
	g.OwnerLabel.Text = owner
	g.DaysLabel.Text = days
	g.Parent = root()
	return string.format("variant %s on Bed%d: %q / %q", variant, k, owner, days)
end
_G.UiCamera = function(name: string, bedIndex: number?): string
	local k = bedIndex or 1
	local x = ff.PrizeBeds["Bed" .. k].BedSign.Position.X
	if name == "walk" then
		camera.CFrame = CFrame.lookAt(Vector3.new(x, 8.74, -159.07), Vector3.new(x, 5.5, -147))
	elseif name == "near" then
		camera.CFrame = CFrame.lookAt(Vector3.new(x, 8.74, -156.27), Vector3.new(x, 5.5, -144.2))
	elseif name == "close" then
		camera.CFrame = CFrame.lookAt(Vector3.new(x, 5.2, -150.5), Vector3.new(x, 2.2, -142.2))
	else
		error("unknown camera " .. name)
	end
	camera.FieldOfView = 70
	return string.format("camera %s at %s", name, tostring(camera.CFrame.Position))
end
_G.UiCapCleanup = function(): string
	local r = CoreGui:FindFirstChild("ZZ_UiDesigner117")
	if r then r:Destroy() end
	local view = _G.UiDesignerView
	if view then
		camera.CFrame = view.cframe
		camera.FieldOfView = view.fov
	end
	_G.UiDesignerView = nil
	_G.UiCap = nil
	_G.UiCamera = nil
	_G.UiCapCleanup = nil
	return "cleaned up: rig removed, camera restored"
end
return "rig installed; camera kept at " .. tostring(_G.UiDesignerView.cframe.Position) .. ", FOV " .. _G.UiDesignerView.fov
