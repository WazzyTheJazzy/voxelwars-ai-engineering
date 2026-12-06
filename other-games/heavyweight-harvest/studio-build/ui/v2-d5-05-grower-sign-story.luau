assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 05: report 217 F1 on the GrowerSign template.
-- Adds Panel.StoryLabel (Nunito ExtraBold 30, ink, one line, Text "", Visible false; GrowerBeds.build fills it and shows it)
-- and re-lays the 208 px panel: owner 10-66 (52), mark 72-106 (32), story 112-144 (30), days 150-196 (44). All six stories,
-- the longest owner and days lines fit (TextFits, measured on a real bed sign, report 228); widest story 287 of 440 px.
-- A publish before GrowerBeds shows the story leaves the rows 6-12 px apart from today's with an empty band: nothing new shows.
local panel = game:GetService("ReplicatedStorage").Assets.Ui.GrowerSign.Panel
assert(panel:FindFirstChild("StoryLabel") == nil, "StoryLabel already exists")
panel.OwnerLabel.Position = UDim2.fromScale(0.5, 0.048)
panel.OwnerLabel.Size = UDim2.fromScale(0.982, 0.269)
panel.SunHat.Position = UDim2.fromScale(0.299, 0.361)
panel.GrowerMark.Position = UDim2.fromScale(0.406, 0.346)
panel.GrowerMark.Size = UDim2.fromScale(0.33, 0.163)
panel.DaysLabel.Position = UDim2.fromScale(0.5, 0.721)
local story = Instance.new("TextLabel")
story.Name = "StoryLabel"
story.AnchorPoint = Vector2.new(0.5, 0)
story.Position = UDim2.fromScale(0.5, 0.538)
story.Size = UDim2.fromScale(0.982, 0.154)
story.BackgroundTransparency = 1
story.BorderSizePixel = 0
story.Text = ""
story.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
story.TextSize = 30
story.TextScaled = false
story.TextWrapped = false
story.TextColor3 = Color3.fromHex("#4a2e1a")
story.TextXAlignment = Enum.TextXAlignment.Center
story.TextYAlignment = Enum.TextYAlignment.Center
story.ZIndex = 5
story.Visible = false
story.Parent = panel
return "GrowerSign.Panel.StoryLabel added (hidden); rows re-laid"
