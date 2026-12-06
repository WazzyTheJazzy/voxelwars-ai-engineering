-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", ui-designer finisher (2026-10-16): every short execute_luau call (Edit) of this run that
-- is not a file of its own, in the order it ran, each block verbatim with what it returned. None writes to the place. (The files
-- v2-d41-50 .. 59 and 96 are the long chunks, each equal to what ran. The first version of chunk 52 called FairShowcase.programmeAt and
-- failed with "FairShowcase:237: attempt to compare number < nil", the Edit VM's stale-require gotcha (a pre-fix Balance); the file holds
-- the version that ran after it, which mirrors programmeAt locally.) Run each block on its own, never this file as a whole.

-- ==== call 1 (returned: PreferredTextSize is read only: "Unable to assign property PreferredTextSize. Property is read only"; Medium=1, Large=2, Larger=3, Largest=4) ====
local GuiService = game:GetService("GuiService")
local out = {}
local ok, v = pcall(function() return GuiService.PreferredTextSize end)
table.insert(out, "read: " .. tostring(ok) .. " " .. tostring(v))
local ok2, err = pcall(function() GuiService.PreferredTextSize = Enum.PreferredTextSize.Largest end)
table.insert(out, "set Largest: " .. tostring(ok2) .. " " .. tostring(err))
local ok3, v3 = pcall(function() return GuiService.PreferredTextSize end)
table.insert(out, "read after: " .. tostring(ok3) .. " " .. tostring(v3))
-- restore whatever it was
if ok and ok2 then
	pcall(function() GuiService.PreferredTextSize = v end)
	local ok4, v4 = pcall(function() return GuiService.PreferredTextSize end)
	table.insert(out, "restored: " .. tostring(ok4) .. " " .. tostring(v4))
end
table.insert(out, "enum items: " .. table.concat((function() local t = {} for _, i in Enum.PreferredTextSize:GetEnumItems() do table.insert(t, i.Name .. "=" .. i.Value) end return t end)(), ", "))
table.insert(out, "ReducedMotion: " .. tostring((pcall(function() return GuiService.ReducedMotionEnabled end))) .. " PreferredTransparency: " .. tostring((function() local ok5, p = pcall(function() return GuiService.PreferredTransparency end) return tostring(ok5) .. "/" .. tostring(p) end)()))
return table.concat(out, "\n")

-- ==== call 2 (returned: 8000 .. 200000 characters all stored; an unparented Folder, destroyed in the same loop) ====
local out = {}
for _, n in { 8000, 16000, 20000, 40000, 100000, 200000 } do
	local f = Instance.new("Folder")
	local ok, err = pcall(function() f:SetAttribute("x", string.rep("a", n)) end)
	local back = ok and #(f:GetAttribute("x") :: string) or -1
	table.insert(out, string.format("%d: ok=%s stored=%d %s", n, tostring(ok), back, tostring(ok and "" or err)))
	f:Destroy()
end
return table.concat(out, "\n")

-- ==== call 3 (returned: Balance and Balance.Loading frozen; Balance.Loading has no EveningWeekdayAfterSeconds, so the cached Balance is the pre-fix one; Content.Copy is current) ====
local RS = game:GetService("ReplicatedStorage")
local Balance = require(RS.Shared.Config.Balance) :: any
local Content = require(RS.Shared.Config.Content) :: any
local out = {}
table.insert(out, "Balance frozen=" .. tostring(table.isfrozen(Balance)) .. " Loading frozen=" .. tostring(table.isfrozen(Balance.Loading)))
local keys = {}
for k, v in Balance.Loading do
	table.insert(keys, k .. "=" .. tostring(v))
end
table.sort(keys)
table.insert(out, "Balance.Loading: " .. table.concat(keys, ", "))
table.insert(out, "Content.Copy frozen=" .. tostring(table.isfrozen(Content.Copy)))
table.insert(out, "Copy.LoadEveningNowLead=" .. tostring(Content.Copy.LoadEveningNowLead))
table.insert(out, "Copy.LoadSeasonLead=" .. tostring(Content.Copy.LoadSeasonLead))
table.insert(out, "Copy.RoleHost=" .. tostring(Content.Copy.RoleHost) .. " TrolleyAway=" .. tostring(Content.Copy.TrolleyAway))
local n = 0
for _ in Content.Lines or {} do n += 1 end
table.insert(out, "Content.Lines count=" .. n)
local f = 0
for _ in Balance.Folk or {} do f += 1 end
table.insert(out, "Balance.Folk keys=" .. f .. " ReactSayStuds? FolkTalk=" .. tostring(Balance.FolkTalk and Balance.FolkTalk.ReactSayStuds) .. " SayStuds=" .. tostring(Balance.FolkTalk and Balance.FolkTalk.SayStuds))
return table.concat(out, "\n")

-- ==== call 4 (failed: "Edit datamodel is not available in Play mode", the luau-scripter's play session; nothing ran) ====
-- (a read of Content.Lines and the grower rows; its answers came from script_read of the Source instead)

-- ==== call 5 (returned: the server's SignGui: Face Front, PixelsPerStud 80, ZOffset 0; OwnerLabel Nunito Heavy 76 #c8473a, DaysLabel Nunito ExtraBold 44 #4a2e1a on the cream Panel #f3e3c3) ====
local bed = workspace.Map.FestivalField.PrizeBeds:FindFirstChild("Bed1")
local sign = bed and bed:FindFirstChild("BedSign")
local out = {}
if not sign then return "no BedSign" end
table.insert(out, "BedSign size " .. tostring(sign.Size) .. " class " .. sign.ClassName)
for _, c in sign:GetChildren() do
	table.insert(out, "child " .. c.ClassName .. " " .. c.Name)
end
local gui = sign:FindFirstChild("SignGui")
if gui then
	table.insert(out, string.format("SignGui: Face=%s Sizing=%s PPS=%g Canvas=%s ZOffset=%d LightInf=%g Bright=%g Enabled=%s", gui.Face.Name, gui.SizingMode.Name, gui.PixelsPerStud, tostring(gui.CanvasSize), gui.ZOffset, gui.LightInfluence, gui.Brightness, tostring(gui.Enabled)))
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") then
			local rel = d:GetFullName():sub(#gui:GetFullName() + 2)
			local extra = ""
			if d:IsA("TextLabel") then
				local fam = d.FontFace.Family:match("([^/]+)%.json$") or d.FontFace.Family
				extra = string.format(" TEXT %s/%s sz%d col #%s wrap=%s scaled=%s trunc=%s %q", fam, d.FontFace.Weight.Name, d.TextSize, d.TextColor3:ToHex(), tostring(d.TextWrapped), tostring(d.TextScaled), d.TextTruncate.Name, d.Text)
			end
			table.insert(out, string.format("%s | %s | S%s P%s bg #%s t%.2f%s", rel, d.ClassName, tostring(d.Size), tostring(d.Position), d.BackgroundColor3:ToHex(), d.BackgroundTransparency, extra))
		end
	end
end
return table.concat(out, "\n")

-- ==== call 6 (returned: load844: built 844x390 at 2x, Wide, Fit 1.00, text F 1.00; frame reports/v2/152-ui-captures/01a-load-844x390-medium-worst-words.jpg) ====
return _G.D41UiCapture("load844")

-- ==== call 7 (returned: load667L: built 667x375 at 2x, Wide, Fit 1.00, text F 1.30; frame 01b-load-667x375-larger-text-1.3x-BEFORE-headline-fix.jpg) ====
return _G.D41UiCapture("load667L")

-- ==== call 8 (returned: Headline "Grand Weigh-Off results" size 31 wrap=true ya=Bottom; abs size 617 x 52 (the label is 26 px, the rig is at 2x); TextBounds 522 x 62 = ONE line, TextFits false: the second word was not drawn) ====
local root = game:GetService("CoreGui"):FindFirstChild("ZZ_D41UiCapture")
local lead = root.Device.Safe.Programme.Lead
local h = lead.Headline :: TextLabel
local out = {}
table.insert(out, string.format("Headline text %q size %d wrap=%s ya=%s trunc=%s", h.Text, h.TextSize, tostring(h.TextWrapped), h.TextYAlignment.Name, h.TextTruncate.Name))
table.insert(out, string.format("Headline abs pos %s size %s TextBounds %s TextFits %s", tostring(h.AbsolutePosition), tostring(h.AbsoluteSize), tostring(h.TextBounds), tostring(h.TextFits)))
table.insert(out, string.format("Lead abs pos %s size %s ClipsDescendants %s", tostring(lead.AbsolutePosition), tostring(lead.AbsoluteSize), tostring(lead.ClipsDescendants)))
local line = lead.Line :: TextLabel
table.insert(out, string.format("Line visible %s abs pos %s size %s", tostring(line.Visible), tostring(line.AbsolutePosition), tostring(line.AbsoluteSize)))
table.insert(out, string.format("Headline ClipsDescendants %s, Size %s Position %s", tostring(h.ClipsDescendants), tostring(h.Size), tostring(h.Position)))
local stroke = h:FindFirstChildOfClass("UIStroke")
table.insert(out, "Headline stroke: " .. (if stroke then string.format("%g %s", stroke.Thickness, stroke.ApplyStrokeMode.Name) else "none"))
return table.concat(out, "\n")

-- ==== call 9 (returned: 667x375: headline label 309 px, text 306 x 24, fits (3 px spare); 640x360: label 294 px, text 208 x 24, TextFits false; 600x340: 273 px, 208 x 24, false; 568x320: 256 px, 208 x 24, false) ====
-- ui-designer short read: does the lead headline lose its last word on narrower landscape phones at MEDIUM text? Four device
-- widths, the real longest name, the headline label as shipped (a fixed 26 px high, wrapping). CoreGui rig, destroyed at the end.
local CoreGui = game:GetService("CoreGui")
local RF = game:GetService("ReplicatedFirst")
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41UiDesignerProbe"
root.IgnoreGuiInset = true
root.Parent = CoreGui
local out = {}
local rigs = {}
for i, d in { { 667, 375 }, { 640, 360 }, { 600, 340 }, { 568, 320 } } do
	local w, h = d[1], d[2]
	local dev = Instance.new("Frame")
	dev.BackgroundTransparency = 1
	dev.Size = UDim2.fromOffset(w, h)
	dev.Position = UDim2.fromOffset(0, (i - 1) * 400)
	dev.Parent = root
	local safe = Instance.new("Frame")
	safe.BackgroundTransparency = 1
	safe.Position = UDim2.fromOffset(0, 58)
	safe.Size = UDim2.fromOffset(w, h - 58)
	safe.Parent = dev
	for _, c in RF.LoadingGui:GetChildren() do
		c:Clone().Parent = safe
	end
	local programme = safe.Programme
	local area = Vector2.new(w, h - 58)
	local box = area - Vector2.new(32, 12)
	local ref = programme:GetAttribute("WideReference")
	local s = math.clamp(math.min(box.X / ref.X, box.Y / ref.Y), 1, programme:GetAttribute("MaxScale"))
	programme.Fit.Scale = s
	programme.Size = UDim2.new(1 / s, -32 / s, 1 / s, -12 / s)
	programme.Bounds.MaxSize = programme:GetAttribute("WideMaxSize")
	for _, name in { "Lead", "List", "Footer" } do
		local e = programme[name]
		e.Position = e:GetAttribute("WidePosition")
		e.Size = e:GetAttribute("WideSize")
	end
	programme.Visible = true
	safe.Splash.Visible = false
	programme.Lead.Headline.Text = "Grand Weigh-Off results"
	table.insert(rigs, { w = w, h = h, headline = programme.Lead.Headline, lead = programme.Lead, s = s })
end
task.wait()
task.wait()
task.wait()
for _, r in rigs do
	local hl = r.headline :: TextLabel
	table.insert(out, string.format("%dx%d: Lead %.0f px wide, headline label %.0f px, text bounds %d x %d (one line = 24), TextFits %s -> %s", r.w, r.h, r.lead.AbsoluteSize.X, hl.AbsoluteSize.X, hl.TextBounds.X, hl.TextBounds.Y, tostring(hl.TextFits),
		if hl.TextBounds.Y > 24.5 then "wraps, the shown text is only the first line(s)" elseif hl.TextFits then "one line, fits" else "?"))
end
root:Destroy()
return table.concat(out, "\n")

-- ==== call 10 (returned: sign: a player's sign on Bed1, a grower's (Mabel, the longest owner line, 'Fair grower') on Bed2; frame 02a-grower-sign-beside-player-sign-AFTER.jpg) ====
return _G.D41UiCapture("sign")

-- ==== call 11 (returned: camera at 138, 2.3, -148.5 looking at 138, 2, -142; frame 02b-grower-sign-closeup-AFTER.jpg) ====
-- ui-designer short call: a close view of the grower's sign on Bed2 (the rig's camera restore, "cleanup", still holds the original view)
local s = workspace.Map.FestivalField.PrizeBeds.Bed2.BedSign
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(s.Position + s.CFrame.LookVector * 6.5 + Vector3.new(0, 0.3, 0), s.Position)
cam.FieldOfView = 50
return string.format("camera at %s looking at %s (BedSign look %s)", tostring(cam.CFrame.Position), tostring(s.Position), tostring(s.CFrame.LookVector))

-- ==== call 12 (returned: "cleaned up: rig removed, camera restored | camera now 107.4, 149.9, -248.1 fov 70 | ZZ_ rigs left in CoreGui: none | _G.D41UiCapture nil") ====
local result = _G.D41UiCapture("cleanup")
local cam = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")
local left = {}
for _, c in CoreGui:GetChildren() do
	if string.find(c.Name, "^ZZ_") then
		table.insert(left, c.Name)
	end
end
return string.format("%s | camera now %s fov %g | ZZ_ rigs left in CoreGui: %s | _G.D41UiCapture %s", result, tostring(cam.CFrame.Position), cam.FieldOfView, if #left == 0 then "none" else table.concat(left, ","), tostring(_G.D41UiCapture))

-- (call 7 ran a second time after chunk 59, to make frame 01c-load-667x375-larger-text-1.3x-AFTER-headline-fix.jpg)
