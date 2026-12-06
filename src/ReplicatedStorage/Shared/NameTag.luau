--!strict
--[[
	NameTag
	=======
	The name tag above a rig's head, beside Shared.Wear (architecture-wardrobe.md section 3, 2a). The server's
	CosmeticService builds every player's and bot's tag through it while Theme.KitArt is on, and the dressing room
	builds its clone's tag through it from the try-on state, so the clone never copies the town tag (a phone hides your
	own). Pure apart from the instances it is handed.
	  Build(head, spec)    destroys head.NameTag, then builds the BillboardGui "NameTag" with NameLabel and, when
	                       spec.Title, TitleLabel, exactly as CosmeticService.AttachNameTag always has; Enabled true
	  SetVip(tag, on)      the VipBadge label beside the title row, or centred in that row with no title
	  Describe(tag?)       every property both builders set, as strings, for C133 Parity
]]

local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))

local TAG = Config.Meta.NameTag
local ROWS = Theme.Wardrobe.Tag

export type Spec = { Name: string, Color: Color3, Title: string? }

local NameTag = {}

local function textLabel(name: string, textSize: number, color: Color3, text: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = Theme.Fonts.Body.Face
	label.TextSize = textSize
	label.TextStrokeTransparency = ROWS.StrokeTransparency
	label.TextColor3 = color
	label.Text = text
	return label
end

function NameTag.Build(head: Instance, spec: Spec): BillboardGui
	local old = head:FindFirstChild(ROWS.Name)
	if old then
		old:Destroy()
	end
	local tag = Instance.new("BillboardGui")
	tag.Name = ROWS.Name
	tag.Size = UDim2.fromOffset(TAG.Size.X, TAG.Size.Y)
	tag.StudsOffset = Vector3.new(0, TAG.StudsOffsetY, 0)
	tag.AlwaysOnTop = false
	tag.MaxDistance = TAG.MaxDistance
	local nameLabel = textLabel(
		ROWS.NameLabel,
		TAG.NameTextSize,
		spec.Color or ROWS.DefaultColor,
		tostring(spec.Name)
	)
	nameLabel.AnchorPoint = ROWS.NameAnchor
	nameLabel.Position = ROWS.NamePosition
	nameLabel.Size = ROWS.NameSize
	nameLabel.Parent = tag
	if type(spec.Title) == "string" then
		local titleLabel = textLabel(ROWS.TitleLabel, TAG.TitleTextSize, TAG.TitleColor, spec.Title)
		titleLabel.Size = ROWS.TitleSize
		titleLabel.Parent = tag
	end
	tag.Parent = head
	return tag
end

function NameTag.SetVip(tag: Instance, on: boolean)
	local badge = tag:FindFirstChild(TAG.VipBadgeName)
	if not on then
		if badge then
			badge:Destroy()
		end
		return
	end
	local position = if tag:FindFirstChild(ROWS.TitleLabel)
		then TAG.VipPositionWithTitle
		else TAG.VipPositionAlone
	if badge and badge:IsA("TextLabel") then
		badge.Position = position
		return
	end
	local label = Instance.new("TextLabel")
	label.Name = TAG.VipBadgeName
	label.BackgroundTransparency = 1
	label.Position = position
	label.Size = TAG.VipSize
	label.FontFace = Theme.Fonts.Title.Face
	label.TextSize = TAG.VipTextSize
	label.TextStrokeTransparency = ROWS.StrokeTransparency
	label.TextColor3 = TAG.VipColor
	label.Text = TAG.VipText
	label.Parent = tag
end

local LABEL_PROPERTIES = {
	"BackgroundTransparency",
	"AnchorPoint",
	"Position",
	"Size",
	"FontFace",
	"TextSize",
	"TextStrokeTransparency",
	"TextColor3",
	"Text",
}

function NameTag.Describe(tag: Instance?): { [string]: any }
	local out: { [string]: any } = {}
	if not tag or not tag:IsA("BillboardGui") then
		out.Missing = "true"
		return out
	end
	out.Name = tag.Name
	out.Size = tostring(tag.Size)
	out.StudsOffset = tostring(tag.StudsOffset)
	out.AlwaysOnTop = tostring(tag.AlwaysOnTop)
	out.MaxDistance = tostring(tag.MaxDistance)
	out.Enabled = tostring(tag.Enabled)
	for _, labelName in { ROWS.NameLabel, ROWS.TitleLabel, TAG.VipBadgeName } do
		local label = tag:FindFirstChild(labelName)
		if label and label:IsA("TextLabel") then
			for _, property in LABEL_PROPERTIES do
				out[labelName .. "." .. property] = tostring((label :: any)[property])
			end
		else
			out[labelName] = "none"
		end
	end
	return out
end

return NameTag
