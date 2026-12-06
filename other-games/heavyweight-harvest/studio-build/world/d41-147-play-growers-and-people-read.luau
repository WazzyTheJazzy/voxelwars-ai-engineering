-- d41-147-play-growers-and-people-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; READ ONLY): the growers' giants and the people as they stand now, with each sign's labels,
-- the evening's sky hook and its colour grade, and the base lighting. Run in the fourth session on the Lantern Night (clock A) before the clock went to the second one.
local WB = _G.WB155
local ev = workspace:FindFirstChild("ClientFx")
local lighting = game:GetService("Lighting")
local grade = lighting:FindFirstChild("EventGrade")
return WB.growers() .. "\n" .. WB.people() .. "\nSkyKind " .. tostring(ev and ev:GetAttribute("SkyKind")) .. "; EventGrade " .. (if grade then string.format("TintColor %s Brightness %.2f Contrast %.2f Saturation %.2f", tostring(grade.TintColor), grade.Brightness, grade.Contrast, grade.Saturation) else "none") .. "; Lighting ClockTime " .. lighting.ClockTime .. " Brightness " .. lighting.Brightness
