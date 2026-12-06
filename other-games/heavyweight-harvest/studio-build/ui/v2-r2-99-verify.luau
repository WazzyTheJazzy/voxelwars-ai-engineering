-- v2-r2-99-verify.luau  (experience-designer, giant-pumpkin v2 drop 1, build run 2) -- READ-ONLY; execute_luau (Edit).
-- Checks the run-2 world GUIs the way GardenService finds them (recursive FindFirstChild + class), Name uniqueness, one UI modifier
-- per type per element, no TextScaled, TextSize 14..100, text that fits, no TextBox. Expected: problems=0 (run 2: 42 guis,
-- 402 elements, 1358 checks).
local function findLabel(parent, name)
	local c = if parent then parent:FindFirstChild(name, true) else nil
	return if c and c:IsA("TextLabel") then c else nil
end
local function count(root, name)
	local n = 0
	for _, d in root:GetDescendants() do if d.Name == name then n += 1 end end
	return n
end
local problems, checks = {}, 0
local function need(ok, msg) checks += 1; if not ok then table.insert(problems, msg) end end
local map = workspace.Map
for p = 1, 6 do
	local patch = map.Patches["Patch" .. p]
	for s = 2, 5 do
		local sign = patch["Slot" .. s]:FindFirstChild("PriceSign")
		local found = sign and sign:FindFirstChild("SignGui", true)
		need(found and found:IsA("SurfaceGui"), ("P%dS%d SignGui"):format(p, s))
		need(count(sign, "SignGui") == 1, ("P%dS%d one SignGui"):format(p, s))
		for _, n in { "Title", "PriceLabel" } do
			need(findLabel(found, n) ~= nil and count(found, n) == 1, ("P%dS%d %s"):format(p, s, n))
		end
		for n, cls in { CoinIcon = "ImageLabel", Picture = "ImageLabel", Glow = "Frame" } do
			local c = found:FindFirstChild(n)
			need(c and c.ClassName == cls and count(found, n) == 1, ("P%dS%d direct %s"):format(p, s, n))
		end
		need(found.Glow.Visible == false, ("P%dS%d Glow hidden"):format(p, s))
		need(found.CoinIcon.Visible == (s ~= 5), ("P%dS%d CoinIcon visibility"):format(p, s))
		need(found.Picture.Image == "rbxassetid://77512209733151", ("P%dS%d plot picture"):format(p, s))
	end
	local owner = patch.Gate:FindFirstChild("OwnerSign")
	need(findLabel(owner, "OwnerLabel") ~= nil and count(owner, "OwnerLabel") == 1, ("P%d OwnerLabel"):format(p))
	need(findLabel(owner, "SubLabel") ~= nil and count(owner, "SubLabel") == 1, ("P%d SubLabel"):format(p))
end
local display = map:FindFirstChild("ScaleDisplay", true)
local dgui = display:FindFirstChild("DisplayGui")
for _, n in { "NameLabel", "KindLabel", "WeightLabel" } do need(findLabel(dgui, n) ~= nil and count(dgui, n) == 1, "Display " .. n) end
local boardFace = map:FindFirstChild("BoardFace", true)
local bgui = boardFace:FindFirstChild("BoardGui")
for _, n in { "Title", "Row1", "Row2", "Row3" } do need(findLabel(bgui, n) ~= nil and count(bgui, n) == 1, "Board " .. n) end
local stall = map:FindFirstChild("SeedStall", true)
local stallSign = stall:FindFirstChild("StallSign")
need(findLabel(stallSign, "StallLabel") ~= nil and count(stallSign, "StallLabel") == 1, "StallLabel")
for i = 1, 4 do
	local g = stall.Crates["Crate" .. i]:FindFirstChild("CrateGui")
	need(g and g:IsA("SurfaceGui") and g:FindFirstChild("Picture") and g.Picture:IsA("ImageLabel"), "Crate" .. i)
end
for i = 1, 3 do
	local g = map.FairPaths.SeedCart["CartCrate" .. i]:FindFirstChild("CrateGui")
	need(g and g:IsA("SurfaceGui") and g:FindFirstChild("Picture") and g.Picture:IsA("ImageLabel"), "CartCrate" .. i)
end
local sc = game.ReplicatedStorage.Assets.Ui.ScaleCount
for _, n in { "NameLabel", "KindLabel", "WeightLabel" } do need(sc:FindFirstChild(n) and sc[n]:IsA("TextLabel"), "ScaleCount " .. n) end
local guis = {}
for _, d in map:GetDescendants() do
	if d:IsA("SurfaceGui") and (d.Name == "SignGui" or d.Name == "DisplayGui" or d.Name == "BoardGui" or d.Name == "CrateGui") then table.insert(guis, d) end
end
table.insert(guis, sc)
table.insert(guis, game.ReplicatedStorage.Assets.Ui.CrateGui)
local elements = 0
for _, g in guis do
	for _, d in g:GetDescendants() do
		if d:IsA("GuiObject") then
			elements += 1
			local seen = {}
			for _, m in d:GetChildren() do
				if m:IsA("UIComponent") then
					need(not seen[m.ClassName], d:GetFullName() .. " two " .. m.ClassName)
					seen[m.ClassName] = true
				end
			end
			if d:IsA("TextLabel") then
				need(not d.TextScaled, d:GetFullName() .. " TextScaled")
				need(d.TextSize >= 14 and d.TextSize <= 100, d:GetFullName() .. " TextSize")
				need(d.Text == "" or d.TextFits, d:GetFullName() .. " text does not fit")
			end
			need(not d:IsA("TextBox"), d:GetFullName() .. " TextBox")
		end
	end
end
return string.format("guis=%d elements=%d checks=%d problems=%d\n%s", #guis, elements, checks, #problems, table.concat(problems, "\n"))
