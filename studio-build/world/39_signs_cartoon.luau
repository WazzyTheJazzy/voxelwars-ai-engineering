-- 39_signs_cartoon.luau (VoxelWars v1, cartoon UI round, world signs only). execute_luau, Edit. Run after 38.
-- Re-skins the 10 map SignGuis (Workspace.Map.*.SignGui.SignText) to the cartoon kit:
--   LuckiestGuy, white text, a black UIStroke "SignStroke" of 2.5 to 3.5 px by text size,
--   the old Gotham-era TextStroke switched off so the UIStroke is the only outline,
--   Text upper case (LuckiestGuy has no lower case), CRATES -> CHESTS.
-- A label whose LuckiestGuy width passes FIT of the sign face (it is wider than GothamBlack) steps down in size.
-- Also renames the one world prompt label "Open Crates" to "Open Chests" (ActionText only).
-- Does NOT touch: BoardGui leaderboard boards (Board_*.Screen), name tags, instance Names (CrateStage, CrateSign,
-- PromptAnchor), attributes (Station = "Crates", ZoneName), tags, geometry or scripts.
-- Idempotent: absolute values, existing UIStroke updated in place, shrink only when the text does not fit.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)

local TextService = game:GetService("TextService")

local TITLE_FONT = Enum.Font.LuckiestGuy
local FIT = 0.88 -- text may fill this share of the sign face width and height
local STROKE_MIN, STROKE_MAX = 2.5, 3.5
local STROKE_PER_TEXT_PX = 1 / 26 -- 90 px text -> 3.5, 80 -> 3.0, 50 -> 2.5 (clamped)
local STROKE_NAME = "SignStroke"

local function faceStuds(part: BasePart, face: Enum.NormalId): (number, number)
	local s = part.Size
	if face == Enum.NormalId.Front or face == Enum.NormalId.Back then
		return s.X, s.Y
	elseif face == Enum.NormalId.Left or face == Enum.NormalId.Right then
		return s.Z, s.Y
	end
	return s.X, s.Z
end

local lines = {}
local count = 0
for _, gui in workspace.Map:GetDescendants() do
	if gui:IsA("SurfaceGui") and gui.Name == "SignGui" then
		local label = gui:FindFirstChild("SignText")
		local part = gui.Adornee or gui.Parent
		if label and label:IsA("TextLabel") and part and part:IsA("BasePart") then
			local text = string.gsub(string.upper(label.Text), "CRATE", "CHEST")
			local size = label.TextSize
			local studsW, studsH = faceStuds(part, gui.Face)
			local limitW, limitH = studsW * gui.PixelsPerStud * FIT, studsH * gui.PixelsPerStud * FIT
			local bounds = TextService:GetTextSize(text, size, TITLE_FONT, Vector2.new(10000, 10000))
			local scale = math.min(1, limitW / bounds.X, limitH / bounds.Y)
			if scale < 1 then
				size = math.floor(size * scale)
			end

			label.FontFace = Font.fromEnum(TITLE_FONT)
			label.Text = text
			label.TextSize = size
			label.TextScaled = false
			label.TextColor3 = Color3.new(1, 1, 1)
			label.TextStrokeTransparency = 1 -- the UIStroke below is the outline

			local stroke = label:FindFirstChild(STROKE_NAME)
			if not stroke then
				stroke = Instance.new("UIStroke")
				stroke.Name = STROKE_NAME
				stroke.Parent = label
			end
			stroke.Color = Color3.new(0, 0, 0)
			stroke.Transparency = 0
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
			stroke.LineJoinMode = Enum.LineJoinMode.Round
			stroke.Thickness = math.clamp(math.floor(size * STROKE_PER_TEXT_PX * 2 + 0.5) / 2, STROKE_MIN, STROKE_MAX)

			count += 1
			table.insert(lines, string.format("%s: '%s' size %d stroke %.1f", part.Name, text, size, stroke.Thickness))
		end
	end
end

local crateStage = workspace.Map:FindFirstChild("CrateStage")
local anchor = crateStage and crateStage:FindFirstChild("PromptAnchor")
local prompt = anchor and anchor:FindFirstChild("StationPrompt")
if prompt and prompt:IsA("ProximityPrompt") and prompt.ActionText == "Open Crates" then
	prompt.ActionText = "Open Chests"
end

return "signs restyled=" .. count .. " | prompt='" .. (prompt and prompt.ActionText or "none") .. "'\n" .. table.concat(lines, "\n")
