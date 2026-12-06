assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 06: ReplicatedStorage.Assets.Ui.SignGui_pull and
-- SignGui_kite (architecture 239 section 6.5), copies of SignGui_guess's layout (SurfaceGui, Front, 100 px a stud on the 6 x 4
-- board, Enabled false): TitleLabel, Picture, ClearLabel, Marks.Mark1..3 with the pennant tiers Star1..3 (Flag tinted the
-- game's colour, 1, 2 and 3 drawn stars), TodayLabel, Featured (+ Label). FairCardService clones SignGui_<gameId> onto each
-- enabled game's GameSign as "SignGui" (no clone for a disabled row: a dark server shows the plain boards) and writes ClearLabel,
-- Mark1..3, TodayLabel and Featured.Visible. Both GameSigns face -X with their Front face toward the arriving player
-- (PullSign (78.8, 2, -134), KiteSign (272, 2, 141); report 241). Needs v2-d51-00-kit. Idempotent.
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local ui = game:GetService("ReplicatedStorage").Assets.Ui
local SIGNS = {
	{ id = "pull", title = "Tractor Pull", picture = "Game_pull", color = K.C.pull, clear = "A full pull for a punch",
		marks = { "1 pumpkin", "2 pumpkins", "3 pumpkins" }, today = "Today's best here: Sunny · 150 ft",
		target = "Workspace.Map.Countryside.Near.PullLanes.PullSign (GameSign, GameId pull)" },
	{ id = "kite", title = "Kite Hill", picture = "Game_kite", color = K.C.kite, clear = "100 ft for a punch",
		marks = { "200 ft", "300 ft", "400 ft" }, today = "Today's best here: Sunny · 535 ft",
		target = "Workspace.Map.Countryside.Middle.KiteHill.KiteSign (GameSign, GameId kite)" },
}
local built = {}
for _, s in SIGNS do
	local name = "SignGui_" .. s.id
	if ui:FindFirstChild(name) == nil then
		local g = ui.SignGui_guess:Clone()
		g.Name = name
		g.Enabled = false
		g:SetAttribute("CloneAs", "SignGui")
		g:SetAttribute("Target", s.target)
		g:SetAttribute("Writer", "FairCardService")
		g.Picture.Image = "rbxassetid://" .. K.IDS[s.picture]
		g.Picture:SetAttribute("PortraitKey", "Items." .. s.picture)
		g.TitleLabel.Text = s.title
		g.ClearLabel.Text = s.clear
		for i = 1, 3 do
			g.Marks:FindFirstChild("Mark" .. i).Text = s.marks[i]
			g.Marks:FindFirstChild("Star" .. i).Flag.ImageColor3 = s.color
		end
		g.TodayLabel.Text = s.today
		g.Featured.Visible = false
		g.Parent = ui
		table.insert(built, name)
	end
end
local out = {}
for _, s in SIGNS do
	local g = ui:FindFirstChild("SignGui_" .. s.id)
	table.insert(out, string.format("%s: Enabled %s, %d desc, Face %s, %d px/stud, title %q", g.Name, tostring(g.Enabled), #g:GetDescendants(), g.Face.Name, g.PixelsPerStud, g.TitleLabel.Text))
end
return "built now: " .. (if #built > 0 then table.concat(built, ", ") else "nothing") .. "\n" .. table.concat(out, "\n")
