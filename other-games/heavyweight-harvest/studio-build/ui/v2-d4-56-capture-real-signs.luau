-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), chunk 56 (Edit): capture helpers for the signs and boards AS THEY NOW SHIP (v2-d4-50i's rig is still installed:
-- _G.UiCamera, _G.UiCapCleanup). A CLONE of the real SurfaceGui is parented in CoreGui (not saved, not replicated) with Adornee = the real part and ZOffset 1, and the
-- sample words go on the clone only; the shipped labels stay empty. Installs:
--   _G.UiShowSign(bedIndex, owner, days)         the bed's real SignGui, clone, sample words
--   _G.UiShowBoards(weekRows, prizeRows)         both race boards' real RaceGui, clones, Title, Sub and rows filled (the notes from Content)
--   _G.UiShowArch()                              the arch sign's real SignGui, clone, "Prize Pumpkin Field"
--   _G.UiClearShow()                             removes every clone made here
local CoreGui = game:GetService("CoreGui")
local ff = workspace.Map.FestivalField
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
local function put(g: SurfaceGui, part: BasePart, name: string): SurfaceGui
	local old = root():FindFirstChild(name)
	if old then old:Destroy() end
	local c = g:Clone()
	c.Name = name
	c.Adornee = part
	c.ZOffset = 1
	c.Parent = root()
	return c
end
local function find(g: Instance, name: string): TextLabel
	return g:FindFirstChild(name, true) :: TextLabel
end
_G.UiShowSign = function(bed: number, owner: string, days: string): string
	local sign = ff.PrizeBeds["Bed" .. bed].BedSign
	local c = put(sign.SignGui, sign, "Real_Sign_" .. bed)
	find(c, "OwnerLabel").Text = owner
	find(c, "DaysLabel").Text = days
	return string.format("Bed%d sign: %q / %q", bed, owner, days)
end
_G.UiShowBoards = function(weekRows: { string }, prizeRows: { string }): string
	local week = put(ff.WeekRaceBoard.RaceFace.RaceGui, ff.WeekRaceBoard.RaceFace, "Real_WeekBoard")
	find(week, "Title").Text = "This week's heaviest Porcelain Doll"
	find(week, "Sub").Text = "Boosts and passes count in the weekly race"
	for k, text in weekRows do find(week, "Row" .. k).Text = text end
	local prize = put(ff.PrizeRaceBoard.RaceFace.RaceGui, ff.PrizeRaceBoard.RaceFace, "Real_PrizeBoard")
	find(prize, "Title").Text = "Top Prize Pumpkins"
	find(prize, "Sub").Text = "Boosts and passes never count here"
	for k, text in prizeRows do find(prize, "Row" .. k).Text = text end
	return "both boards filled"
end
_G.UiShowArch = function(): string
	local c = put(ff.Entrance.ArchSign.SignGui, ff.Entrance.ArchSign, "Real_Arch")
	find(c, "TitleLabel").Text = "Prize Pumpkin Field"
	return "arch sign filled"
end
_G.UiClearShow = function(): string
	local r = CoreGui:FindFirstChild("ZZ_UiDesigner117")
	local n = 0
	if r then
		for _, c in r:GetChildren() do
			if string.sub(c.Name, 1, 5) == "Real_" then c:Destroy() n += 1 end
		end
	end
	return n .. " clones removed"
end
return "capture helpers installed"
