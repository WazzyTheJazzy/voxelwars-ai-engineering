--!strict
--[[
	UIKit
	=====
	Builders for the cartoon look, on top of UI.Make. Every builder takes a parent and a props
	table and returns the instance (RayBurst returns a spin handle). A prop the kit does not read
	itself goes straight onto the instance, so Size, Position, LayoutOrder and the rest work as
	they do with UI.Make.

	Safe from a client script and from an Edit-mode chunk that builds saved GUI: requiring it
	touches no player and connects nothing. Connections do not survive a save, so a client that
	shows kit GUI built in Edit calls UIKit.BindTree on it for press feedback and spinning rays.

	Decoration sits at negative ZIndex, so anything parented on a kit surface at the default
	ZIndex draws above it. That needs ZIndexBehavior Sibling, which every VoxelWars ScreenGui uses.
]]

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local IconRects = require(Shared:WaitForChild("IconRects"))
local Theme = require(Shared:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("UI"))

export type Props = { [string]: any }
export type Handle = { Stop: () -> () }
export type SpinHandle = { Instance: ImageLabel?, Stop: () -> () }

local ATTR_ICON = "IconKey"
local ATTR_PHONE_TILE = "KitPhoneTile"
local ATTR_PRESS = "KitPress"
local ATTR_SPIN = "KitSpin"
local ATTR_STATE = "ButtonState"
local ICON_MARK = "IconMark"
local GLOW_NAME = "HoverGlow"

local CENTER = Vector2.new(0.5, 0.5)
local LEFT_MIDDLE = Vector2.new(0, 0.5)
local RIGHT_MIDDLE = Vector2.new(1, 0.5)
local TOP_RIGHT = Vector2.new(1, 0)
local FULL = UDim2.fromScale(1, 1)
local MIDDLE = UDim2.fromScale(0.5, 0.5)

local OVERLAY_NAMES: { [string]: string } = {
	StudTile = "StudOverlay",
	Halftone = "HalftoneOverlay",
	GlossStripe = "GlossStripe",
}

-- Props the kit reads itself; every other key is an instance property.
local KIT_KEYS: { [string]: boolean } = {
	Amount = true,
	Clickable = true,
	FontKey = true,
	GhostIconKey = true,
	GhostProps = true,
	Gloss = true,
	GradientKey = true,
	Halftone = true,
	IconKey = true,
	IconSlot = true,
	LabelProps = true,
	RayProps = true,
	Rays = true,
	SizeTier = true,
	Spin = true,
	State = true,
	Studs = true,
	Surface = true,
	Title = true,
	TitleProps = true,
}

local UIKit = {}

-- Studio only, set through the _ functions at the end: what the checks and the stills lean on.
local forcedReduced = false
local forcedTouch = false
local forcedPhone: boolean? = nil
local phoneNow: boolean? = nil -- the phone layout's last answer, as UIKit.WatchPhone gave it to its listeners
local slowdown = 1
local broken: { [string]: boolean } = {}

-- The one answer all motion here reads: the player's setting, or in Studio a check's override.
function UIKit.Reduced(): boolean
	if broken.ReducedOff then
		return false
	end
	return GuiService.ReducedMotionEnabled or forcedReduced
end

local function noop() end

local function merge(defaults: Props, overrides: Props?): Props
	local out = table.clone(defaults)
	if overrides then
		for key, value in overrides do
			out[key] = value
		end
	end
	return out
end

local function instanceProps(defaults: Props, props: Props): Props
	local out = table.clone(defaults)
	for key, value in props do
		if not KIT_KEYS[key] then
			out[key] = value
		end
	end
	return out
end

local function border(thickness: number): UIStroke
	local stroke = UI.Stroke(Theme.Colors.Border, thickness)
	stroke.Name = "Border"
	return stroke
end

local function minTouch(): UISizeConstraint
	local side = Theme.Kit.TouchMin
	return UI.Make("UISizeConstraint", { MinSize = Vector2.new(side, side) })
end

-- The share of a surface above its lips.
local function faceShare(tokens: any): number
	return 1 - (tokens.LipLight or 0) - (tokens.LipDark or 0)
end

local function faceMiddle(tokens: any): number
	return faceShare(tokens) / 2
end

-- The lips are hard stops in the surface's own gradient, so they follow the corners and cost no
-- instance. A band the row has no colour for is left out.
local function lippedSequence(row: any, lipLight: number?, lipDark: number?): ColorSequence
	local light = if row.LipLight then lipLight or 0 else 0
	local dark = if row.LipDark then lipDark or 0 else 0
	local face = 1 - light - dark
	local edge = Theme.Kit.LipEdge
	local stops = { ColorSequenceKeypoint.new(0, row.Top) }
	if row.Mid then
		table.insert(stops, ColorSequenceKeypoint.new(face / 2, row.Mid))
	end
	if light <= 0 and dark <= 0 then
		table.insert(stops, ColorSequenceKeypoint.new(1, row.Bottom))
		return ColorSequence.new(stops)
	end
	table.insert(stops, ColorSequenceKeypoint.new(face - edge, row.Bottom))
	if light > 0 then
		table.insert(stops, ColorSequenceKeypoint.new(face, row.LipLight))
		table.insert(stops, ColorSequenceKeypoint.new(face + light - edge, row.LipLight))
	end
	if dark > 0 then
		table.insert(stops, ColorSequenceKeypoint.new(1 - dark, row.LipDark))
	end
	table.insert(
		stops,
		ColorSequenceKeypoint.new(1, if dark > 0 then row.LipDark else row.LipLight)
	)
	return ColorSequence.new(stops)
end

-- Paints a surface from a Theme gradient row. An unknown key leaves it as it is.
local function paint(surface: GuiObject, key: string, lipLight: number?, lipDark: number?)
	local row = Theme.GradientRows[key]
	if not row then
		return
	end
	local gradient: UIGradient = surface:FindFirstChildOfClass("UIGradient")
		or UI.Make("UIGradient", { Parent = surface })
	gradient.Color = lippedSequence(row, lipLight, lipDark)
	gradient.Rotation = Theme.GradientRotation.Default
	surface.BackgroundColor3 = Theme.Colors.GradientBase
end

local function isPhone(): boolean
	local camera = workspace.CurrentCamera
	return RunService:IsRunning()
		and camera ~= nil
		and camera.ViewportSize.Y <= Theme.Kit.PhoneMaxHeight
end

-- A viewport that says nothing about the screen: not laid out yet, or not being drawn.
local function viewportUnset(camera: Camera): boolean
	local size = camera.ViewportSize
	return math.min(size.X, size.Y) <= Theme.Kit.ViewportUnsetMax
end

-- The phone layout's one answer (Theme.Phone rows, the Menu tray, statue labels, name tags, touch buttons): a running
-- client whose viewport is a phone's height, or in Studio a check's override (_SetPhone). With no camera, or a viewport
-- that is not drawn (boot, a minimised window, Studio with its display asleep), it keeps the answer the layout has, and
-- before any answer it is not a phone: a 1x1 viewport never gives a desktop the phone rows, and a camera swap never
-- takes them from a phone. The overlays' PhoneTileSize keeps to the viewport alone (isPhone).
function UIKit.IsPhone(): boolean
	if forcedPhone ~= nil then
		return forcedPhone
	end
	local camera = workspace.CurrentCamera
	if camera == nil or viewportUnset(camera) then
		return phoneNow == true
	end
	return isPhone()
end

-- One overlay from a Theme.Overlays surface row. Nil when that surface has no such overlay or the
-- Art row has no id. faceOnly (a share of the height) keeps it off a surface's lips.
local function artLayer(
	parent: Instance,
	surfaceKey: string,
	artKey: string,
	radius: number?,
	faceOnly: number?
): ImageLabel?
	local image = Theme.Art[artKey]
	local surface = Theme.Overlays[surfaceKey]
	local tokens = surface and surface[artKey]
	if not tokens or not image or image == "" then
		return nil
	end
	local children: { Instance } = {}
	if radius and radius > 0 then
		table.insert(children, UI.Corner(radius))
	end
	if tokens.Fade then
		table.insert(
			children,
			UI.Make("UIGradient", { Rotation = tokens.FadeRotation, Transparency = tokens.Fade })
		)
	end
	local layer: ImageLabel = UI.Make("ImageLabel", {
		Name = OVERLAY_NAMES[artKey],
		BackgroundTransparency = 1,
		Image = image,
		ImageTransparency = tokens.Transparency,
		ScaleType = Theme.OverlayScaleTypes[artKey],
		Size = UDim2.fromScale(1, faceOnly or 1),
		TileSize = if tokens.PhoneTileSize and isPhone()
			then tokens.PhoneTileSize
			else tokens.TileSize,
		ZIndex = Theme.Layers[artKey],
		Parent = parent,
	}, children)
	if tokens.PhoneTileSize then
		layer:SetAttribute(ATTR_PHONE_TILE, tokens.PhoneTileSize)
	end
	return layer
end

-- Every overlay of a Theme.Overlays surface on any frame, for surfaces no builder makes (a panel
-- body with "PanelBody"). Returns the images it made.
function UIKit.Overlays(parent: Instance, surfaceKey: string, radius: number?): { ImageLabel }
	local made: { ImageLabel } = {}
	for _, artKey in Theme.OverlayOrder do
		local layer = artLayer(parent, surfaceKey, artKey, radius)
		if layer then
			table.insert(made, layer)
		end
	end
	return made
end

-- Edit-mode require caches the first table it saw, so a build chunk that follows a Theme edit
-- calls this first to read the rows as they are now. Never needed at run time.
function UIKit.ReloadTheme(): any
	local fresh = Shared:WaitForChild("Theme"):Clone()
	Theme = require(fresh)
	fresh:Destroy()
	return Theme
end

-- Writes a label's text under the kit's rule: Title-font text is upper-case, because LuckiestGuy
-- has no clean lower case. Any run-time writer of a kit label calls this rather than .Text.
-- RichText is left alone, since upper-casing would break its tags.
function UIKit.SetText(label: Instance?, text: string | number)
	if not label or not (label:IsA("TextLabel") or label:IsA("TextButton")) then
		return
	end
	local target = label :: TextLabel
	local value = tostring(text)
	local isTitle = target.FontFace.Family == Theme.Fonts.Title.Face.Family
	target.Text = if isTitle and not target.RichText then string.upper(value) else value
end

-- Runs a label's text through a gradient (a rarity id or a Theme.Gradients key); a nil or unknown
-- key takes it off and returns the text to TextWhite. A horizontal gradient spreads over the whole
-- label, so that label then hugs its text from its own AnchorPoint, and stays hugging.
function UIKit.SetTextGradient(label: Instance?, key: string?)
	if not label or not label:IsA("TextLabel") then
		return
	end
	local sequence = key and (Theme.RarityGradients[key] or Theme.Gradients[key])
	local gradient = label:FindFirstChildOfClass("UIGradient")
	if not sequence then
		if gradient then
			gradient:Destroy()
			label.TextColor3 = Theme.Colors.TextWhite
		end
		return
	end
	local rotation = Theme.GradientRotation[key :: string] or Theme.GradientRotation.Default
	local active: UIGradient = gradient or UI.Make("UIGradient", { Parent = label })
	active.Color = sequence
	active.Rotation = rotation
	label.TextColor3 = Theme.Colors.GradientBase
	if rotation == 0 then
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.new(0, 0, label.Size.Y.Scale, label.Size.Y.Offset)
	end
end

--[[
	Props: Text, FontKey ("Title" | "Body"), SizeTier (a Theme.Text tier, which sets the largest
	text size and the outline thickness), GradientKey (a rarity id or Theme.Gradients key).
]]
function UIKit.ThickText(parent: Instance?, props: Props?): TextLabel
	local p: Props = props or {}
	local tier = if Theme.Text.MaxSize[p.SizeTier] then p.SizeTier else Theme.Text.DefaultTier
	local font = Theme.Fonts[p.FontKey] or Theme.Fonts[Theme.Text.DefaultFont]
	local label: TextLabel = UI.Make(
		"TextLabel",
		instanceProps({
			Name = "ThickText",
			BackgroundTransparency = 1,
			FontFace = font.Face,
			Size = FULL,
			TextColor3 = Theme.Colors.TextWhite,
			TextScaled = true,
			TextWrapped = true,
		}, p),
		{
			UI.Make("UITextSizeConstraint", {
				MaxTextSize = Theme.Text.MaxSize[tier],
				MinTextSize = Theme.Text.MinSize,
			}),
			UI.Make("UIStroke", {
				Name = "TextOutline",
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Color = Theme.Colors.TextStroke,
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = Theme.Strokes.Text[tier],
			}),
		}
	)
	if font.DropScale then
		UI.Make("UIPadding", {
			Name = "FontDrop",
			PaddingBottom = UDim.new(-font.DropScale, 0),
			PaddingTop = UDim.new(font.DropScale, 0),
			Parent = label,
		})
	end
	UIKit.SetText(label, p.Text or "")
	UIKit.SetTextGradient(label, p.GradientKey)
	if parent then
		label.Parent = parent
	end
	return label
end

-- Per-id load checks. A pack image can vanish with no error, so the first run-time use of an id
-- loads it once on a throwaway Instance (a raw string gave false failures). SetIcon never waits
-- for it: on a failure every label still showing that id repaints from its fallbacks.
local iconFailed: { [string]: boolean } = {}
local iconChecked: { [string]: boolean } = {}
local iconWaiting: { [string]: { ImageLabel } } = {}
local showIcon: (target: ImageLabel, key: string) -> boolean
local iconHook: ((target: ImageLabel, key: string) -> ())? = nil
-- R2-K3-ICONFAIL's guard runs only while Theme.KitArt is on (Release 2); with it off a label
-- whose image fails hides exactly as before.
local KEEP_LOCKED = Theme.KitArt.Enabled

-- A label holding a visible Lock (a locked dressing-room card) stays up when its image fails, so the Lock shows.
local function keepLocked(label: GuiObject)
	if not KEEP_LOCKED then
		return
	end
	local lock = label:FindFirstChild("Lock")
	if not label.Visible and lock and lock:IsA("GuiObject") and lock.Visible then
		label.Visible = true
	end
end

-- Slice 12 (roblox-architect-slice12-loot.md decision 10): with Shared.KitAssets on, a Cos_ key that shows nothing (no
-- atlas cell while IconRects' ATLAS_V7 is "", or a v7-only cell once that image failed) shows its effect's own art, as
-- Wardrobe.mountIcon does: Shared.CosFx.CardImage, frame 0 of its Card emitter tinted with its first colour (a trail:
-- its ribbon's left square). KitAssets, then Config and CosFx, are required on first use only, so a live client and an
-- Edit chunk load what they did before, and a module that is not there yet is no art: this never yields. A label it
-- tinted gets its colour back from the next SetIcon that shows something else.
local COS_KEY_PREFIX = "Cos_"
type CardModules = { CosFx: any, Rows: { [string]: any } }
local kitAssetsModule: any = nil
local cardModules: CardModules? = nil
local tintedLabels: { [ImageLabel]: Color3 } = setmetatable({}, { __mode = "k" }) :: any

local function sharedModule(name: string): any
	local module = Shared:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		return require(module) :: any
	end
	return nil
end

local function showCardArt(target: ImageLabel, key: string): boolean
	if string.sub(key, 1, #COS_KEY_PREFIX) ~= COS_KEY_PREFIX then
		return false
	end
	kitAssetsModule = kitAssetsModule or sharedModule("KitAssets")
	if not kitAssetsModule or not kitAssetsModule.Enabled() then
		return false
	end
	if not cardModules then
		local config, cosFx = sharedModule("Config"), sharedModule("CosFx")
		if not config or not cosFx then
			return false
		end
		cardModules = { CosFx = cosFx, Rows = config.Meta.Cosmetics.Rows }
	end
	local modules = cardModules :: CardModules
	local row = modules.Rows[string.sub(key, #COS_KEY_PREFIX + 1)]
	local image, offset, size, color = modules.CosFx.CardImage(row)
	if not image or not offset or not size or not color then
		return false
	end
	tintedLabels[target] = tintedLabels[target] or target.ImageColor3
	target.Image = image
	target.ImageRectOffset = offset
	target.ImageRectSize = size
	target.ImageColor3 = color
	target.ResampleMode = Theme.IconResample.Full
	target.Visible = true
	return true
end

local function iconChecksOn(): boolean
	return RunService:IsRunning()
end

local function watchIcon(id: string, target: ImageLabel)
	if iconChecked[id] or not iconChecksOn() then
		return
	end
	local waiting = iconWaiting[id]
	if waiting then
		table.insert(waiting, target)
		return
	end
	iconWaiting[id] = { target }
	task.spawn(function()
		local probe = Instance.new("ImageLabel")
		probe.Image = id
		local status: Enum.AssetFetchStatus? = nil
		pcall(ContentProvider.PreloadAsync, ContentProvider, { probe }, function(_, fetched)
			status = fetched
		end)
		probe:Destroy()
		local labels = iconWaiting[id]
		iconWaiting[id] = nil
		if status == Enum.AssetFetchStatus.Success then
			iconChecked[id] = true
		elseif status == Enum.AssetFetchStatus.Failure then
			iconChecked[id] = true
			iconFailed[id] = true
			for _, label in labels do
				local key = label:GetAttribute(ATTR_ICON)
				if label.Parent and label.Image == id then
					if type(key) == "string" then
						local shows = showIcon(label, key) or showCardArt(label, key)
						if iconHook then
							iconHook(label, key) -- a 3D model on this label stays up
						end
						keepLocked(label)
						-- The caller chose its swatch when the label still showed something.
						local swatch = label.Parent:FindFirstChild("Swatch")
						if
							not shows
							and not label.Visible
							and swatch
							and swatch:IsA("GuiObject")
						then
							swatch.Visible = true
						end
					elseif id == IconRects.Atlas and id ~= IconRects.AtlasV3 then
						-- A saved label holds a v3 cell, and v3 has it at the same place.
						label.Image = IconRects.AtlasV3
						label.ResampleMode = Theme.IconResample.PixelImage
					end
				end
			end
		end
	end)
end

local function usableIconId(key: string?): string?
	-- While the v4 atlas stands, its cell beats the key's old pixel row.
	if key and IconRects.V4Only[key] and not iconFailed[IconRects.Atlas] then
		return nil
	end
	local id = key and Theme.Icons[key]
	if id and id ~= "" and not iconFailed[id] then
		return id
	end
	return nil
end

local function isPixelKey(key: string): boolean
	for _, prefix in Theme.PixelIconPrefixes do
		if string.sub(key, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

showIcon = function(target: ImageLabel, key: string): boolean
	local oldMark = target:FindFirstChild(ICON_MARK)
	if oldMark then
		oldMark:Destroy()
	end
	local fallbackKey = Theme.IconFallback[key]
	local id = usableIconId(key) or usableIconId(fallbackKey)
	if id then
		target.Image = id
		target.ImageRectOffset = Vector2.zero
		target.ImageRectSize = Vector2.zero
		target.ResampleMode = if isPixelKey(key)
			then Theme.IconResample.PixelImage
			else Theme.IconResample.Full
		target.Visible = true
		watchIcon(id, target)
		return true
	end
	local rectKey = if IconRects.Rects[fallbackKey] then fallbackKey else key
	local rect = IconRects.Rects[rectKey]
	local atlasFailed = iconFailed[IconRects.Atlas] == true
	-- With the atlas gone a cell only v4, v6 or v7 has is no use (v3 has no pixels there): the key goes
	-- on to its text mark or its caller's swatch (a v7 effect key: its card art, in SetIcon).
	local atlasOnly = IconRects.V4Only[rectKey]
		or IconRects.V6Only[rectKey]
		or IconRects.V7Only[rectKey]
	if rect and not (atlasFailed and atlasOnly) then
		local atlas = if atlasFailed then IconRects.AtlasV3 else IconRects.Atlas
		target.Image = atlas
		target.ImageRectOffset = Vector2.new(rect[1], rect[2])
		target.ImageRectSize = Vector2.new(IconRects.Cell, IconRects.Cell)
		target.ResampleMode = if atlas == IconRects.Atlas
			then Theme.IconResample.Atlas
			else Theme.IconResample.PixelImage
		target.Visible = true
		if atlas ~= IconRects.AtlasV3 then
			watchIcon(atlas, target)
		end
		return true
	end
	target.Image = ""
	local mark = Theme.IconMarks[key]
	if mark then
		UIKit.ThickText(target, { Name = ICON_MARK, Text = mark })
		target.Visible = true
		return true
	end
	target.Visible = false
	return false
end

-- A Theme.Icons row shows the whole image; a key with no row uses the pixel atlas. In a running
-- game a row whose image fails to load falls back to its Theme.IconFallback row, its atlas cell or
-- its Theme.IconMarks text. A key with none of them hides the label. Never yields, never errors.
-- Slice 12: with KitAssets on, a Cos_ effect key that shows none of those shows its card art (showCardArt).
-- Returns whether something shows.
function UIKit.SetIcon(image: Instance?, key: string?): boolean
	if not image or not (image:IsA("ImageLabel") or image:IsA("ImageButton")) then
		return false
	end
	local target = image :: ImageLabel
	local iconKey = key or ""
	target:SetAttribute(ATTR_ICON, iconKey)
	local shows = showIcon(target, iconKey)
	local untinted = tintedLabels[target]
	if untinted then
		tintedLabels[target] = nil
		target.ImageColor3 = untinted
	end
	if not shows then
		shows = showCardArt(target, iconKey)
	end
	if iconHook then
		iconHook(target, iconKey)
	end
	return shows
end

-- The Frame cosmetic around a feed line or a card. No colour takes it away.
function UIKit.SetFrameStroke(target: Instance?, color: Color3?)
	if not target then
		return
	end
	local token = Theme.Voxel3D.FrameStroke
	local stroke = target:FindFirstChild(token.Name)
	if not color then
		if stroke then
			stroke:Destroy()
		end
		return
	end
	if not stroke then
		local made = Instance.new("UIStroke")
		made.Name = token.Name
		made.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		made.Thickness = token.Thickness
		made.Parent = target
		stroke = made
	end
	(stroke :: UIStroke).Color = color
end

-- Controllers.Icon3D hears every SetIcon through this, because the kit must not require it.
function UIKit.SetIconHook(hook: ((target: ImageLabel, key: string) -> ())?)
	iconHook = hook
end

local function iconSlot(
	parent: Instance,
	key: string?,
	anchor: Vector2,
	position: UDim2,
	height: number
): boolean
	local icon = UI.Make("ImageLabel", {
		Name = "Icon",
		AnchorPoint = anchor,
		BackgroundTransparency = 1,
		Position = position,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(height, height),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Parent = parent,
	})
	return UIKit.SetIcon(icon, key)
end

local spins: { [ImageLabel]: SpinHandle } = {}
local spinRates: { [ImageLabel]: number } = {}
local spinCount = 0
local spinStepper: RBXScriptConnection? = nil

local function isShown(gui: GuiObject): boolean
	local node: Instance? = gui
	while node do
		if node:IsA("GuiObject") then
			if not node.Visible then
				return false
			end
		elseif node:IsA("LayerCollector") then
			return node.Enabled
		end
		node = node.Parent
	end
	return false
end

local function dropSpin(image: ImageLabel)
	if spins[image] then
		spins[image] = nil
		spinRates[image] = nil
		spinCount -= 1
	end
	if spinCount == 0 and spinStepper then
		spinStepper:Disconnect()
		spinStepper = nil
	end
end

-- One Heartbeat connection serves every burst, and it exists only while a burst does.
local function stepSpins(deltaTime: number)
	local tokens = Theme.RayBurst
	local still = UIKit.Reduced()
	for image in spins do
		if not image.Parent then
			dropSpin(image)
		elseif not still and isShown(image) then
			local degrees = (spinRates[image] or tokens.DegreesPerSecond) * deltaTime
			image.Rotation = (image.Rotation + degrees) % tokens.FullTurn
		end
	end
end

-- Spins an existing image while it is on screen (held still under reduced motion). It stops by
-- itself when the image is destroyed or unparented. A second call returns the same handle, and
-- sets the speed: degreesPerSecond, or Theme.RayBurst's when it is nil.
function UIKit.SpinRays(image: ImageLabel, degreesPerSecond: number?): SpinHandle
	spinRates[image] = degreesPerSecond
	local existing = spins[image]
	if existing then
		return existing
	end
	local handle: SpinHandle = {
		Instance = image,
		Stop = function()
			dropSpin(image)
		end,
	}
	spins[image] = handle
	spinCount += 1
	if not spinStepper then
		spinStepper = RunService.Heartbeat:Connect(stepSpins)
	end
	return handle
end

--[[
	Props: Spin (false for a still burst). Returns { Instance, Stop }; Instance is nil until the
	RayBurst art row has an id. It only spins in a running game: from an Edit chunk it marks the
	image, and UIKit.BindTree starts it on the client.
]]
function UIKit.RayBurst(parent: Instance?, props: Props?): SpinHandle
	local image = Theme.Art.RayBurst
	if not image or image == "" then
		return { Instance = nil, Stop = noop }
	end
	local p: Props = props or {}
	local tokens = Theme.RayBurst
	local burst: ImageLabel = UI.Make(
		"ImageLabel",
		instanceProps({
			Name = "RayBurst",
			AnchorPoint = CENTER,
			BackgroundTransparency = 1,
			Image = image,
			ImageTransparency = tokens.Transparency,
			Position = MIDDLE,
			Size = UDim2.fromScale(tokens.WidthScale, tokens.WidthScale),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			ZIndex = Theme.Layers.RayBurst,
		}, p)
	)
	if p.Spin ~= false then
		burst:SetAttribute(ATTR_SPIN, true)
	end
	if parent then
		burst.Parent = parent
	end
	if p.Spin ~= false and RunService:IsRunning() then
		return UIKit.SpinRays(burst)
	end
	return { Instance = burst, Stop = noop }
end

-- ─── One scale per gui ─────────────────────────────────────────────────────
-- A gui has one UIScale, and a press, a hover, a list's pop and PLAY's pulse all want it. So what it should read is worked
-- out from this one record: at rest it is always Rest, and no tween can leave it anywhere else for long.

local tweensRunning = 0
local tweensStarted = 0

local function motionInfo(row: any, delay: number?): TweenInfo
	if slowdown == 1 and not delay then
		return row.Info
	end
	return TweenInfo.new(
		row.Duration * slowdown,
		row.Style,
		row.Direction,
		0,
		false,
		(delay or 0) * slowdown
	)
end

-- A Theme.Motion row's TweenInfo, for motion that lives outside this kit.
function UIKit.MotionInfo(row: any): TweenInfo
	return motionInfo(row)
end

local function secondsOf(row: any): number
	return row.Duration * slowdown
end

local function play(target: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(target, info, goal)
	tweensRunning += 1
	tweensStarted += 1
	tween.Completed:Once(function()
		tweensRunning -= 1
	end)
	tween:Play()
	return tween
end

type Lift = {
	Scale: UIScale,
	Rest: number,
	HoverBy: number?,
	RestZ: number?, -- while hovered it draws over its neighbours
	Pressed: boolean,
	Pulsing: boolean,
	Beat: Tween?,
}

local lifts: { [GuiObject]: Lift } = {}

local function liftOf(gui: GuiObject): Lift
	local existing = lifts[gui]
	if existing then
		return existing
	end
	local scale: UIScale = gui:FindFirstChildOfClass("UIScale")
		or UI.Make("UIScale", { Name = "PressScale", Parent = gui })
	local lift: Lift = {
		Scale = scale,
		Rest = scale.Scale,
		HoverBy = nil,
		RestZ = nil,
		Pressed = false,
		Pulsing = false,
		Beat = nil,
	}
	lifts[gui] = lift
	gui.Destroying:Once(function()
		lifts[gui] = nil
	end)
	return lift
end

local function liftGoal(lift: Lift): number
	local goal = lift.Rest * (lift.HoverBy or 1)
	return if lift.Pressed then goal * Theme.Motion.PressScale else goal
end

local function stopBeat(lift: Lift)
	local beat = lift.Beat
	if beat then
		lift.Beat = nil
		beat:Cancel()
	end
end

local function startBeat(lift: Lift)
	local row = Theme.Motion.PulseBeat
	local info = TweenInfo.new(secondsOf(row), row.Style, row.Direction, -1, true)
	lift.Beat = play(lift.Scale, info, { Scale = lift.Rest * Theme.Motion.Pulse.Scale })
end

local function beatWanted(lift: Lift): boolean
	return lift.Pulsing and not lift.HoverBy and not lift.Pressed and not UIKit.Reduced()
end

-- Moves a gui's scale to what its record says now, on a Theme.Motion row.
local function settleLift(lift: Lift, row: any)
	stopBeat(lift)
	local goal = liftGoal(lift)
	if UIKit.Reduced() then
		lift.Scale.Scale = goal
		return
	end
	if beatWanted(lift) and lift.Scale.Scale == goal then
		startBeat(lift)
		return
	end
	local tween = play(lift.Scale, motionInfo(row), { Scale = goal })
	if lift.Pulsing then
		tween.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and not lift.Beat and beatWanted(lift) then
				startBeat(lift)
			end
		end)
	end
end

local reducedWatch: RBXScriptConnection? = nil

local function resyncBeats()
	for _, lift in lifts do
		if lift.Pulsing then
			settleLift(lift, Theme.Motion.HoverOut)
		end
	end
end

-- PLAY's breathing. It costs nothing while off, and the caller turns it off whenever the button is out of sight.
function UIKit.Pulse(gui: GuiObject, on: boolean)
	if not Theme.Polish.Enabled then
		return
	end
	if not reducedWatch then
		reducedWatch = GuiService:GetPropertyChangedSignal("ReducedMotionEnabled")
			:Connect(resyncBeats)
	end
	local lift = liftOf(gui)
	if lift.Pulsing ~= on then
		lift.Pulsing = on
		settleLift(lift, Theme.Motion.HoverOut)
	end
end

-- Inside a UIListLayout a scale moves the siblings, so there a gui's motion leaves its scale alone.
local function isListChild(gui: GuiObject): boolean
	local parent = gui.Parent
	return parent ~= nil and parent:FindFirstChildOfClass("UIListLayout") ~= nil
end

-- A list's child that needs a scale of its own: an empty slot takes its place in the layout, and it fills the slot.
function UIKit.WrapListCards(root: Instance, prefixes: { string })
	if not Theme.Polish.Enabled then
		return
	end
	for _, card in root:GetDescendants() do
		local wanted = false
		for _, prefix in prefixes do
			wanted = wanted or string.sub(card.Name, 1, #prefix) == prefix
		end
		if wanted and card:IsA("GuiObject") and isListChild(card) then
			local slot: Frame = UI.Make("Frame", {
				Name = "Slot_" .. card.Name,
				AutomaticSize = card.AutomaticSize,
				BackgroundTransparency = 1,
				LayoutOrder = card.LayoutOrder,
				Size = card.Size,
				SizeConstraint = card.SizeConstraint,
				Visible = card.Visible,
			})
			for _, child in card:GetChildren() do
				if child:IsA("UIConstraint") then
					child.Parent = slot
				end
			end
			slot.Parent = card.Parent
			card.AnchorPoint = CENTER
			card.AutomaticSize = Enum.AutomaticSize.None
			card.Position = MIDDLE
			card.Size = FULL
			card.SizeConstraint = Enum.SizeConstraint.RelativeXY
			card.Parent = slot
			card:GetPropertyChangedSignal("Visible"):Connect(function()
				slot.Visible = card.Visible
			end)
		end
	end
end

-- ─── Hover ─────────────────────────────────────────────────────────────────

local hoverBinds: { [GuiObject]: Handle } = {}
local hovered: { [GuiObject]: boolean } = {}
local hoverWatch: RBXScriptConnection? = nil
local hoverClock = 0
local lastTick = -math.huge
local hoverTicks = 0
local hoverSound: (() -> ())? = nil
local clickSound: ((GuiButton) -> ())? = nil
local panelStates: { [GuiObject]: any } = {}

local function isTouch(): boolean
	return forcedTouch
		or UserInputService:GetLastInputType() == Enum.UserInputType.Touch
		or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)
end

local function mouseFor(gui: GuiObject): Vector2
	local mouse = UserInputService:GetMouseLocation()
	local screen = gui:FindFirstAncestorOfClass("ScreenGui")
	if screen and screen.IgnoreGuiInset then
		return mouse
	end
	local inset = GuiService:GetGuiInset()
	return mouse - inset
end

local function underMouse(gui: GuiObject): boolean
	local at = mouseFor(gui)
	local from, size = gui.AbsolutePosition, gui.AbsoluteSize
	return at.X >= from.X and at.X <= from.X + size.X and at.Y >= from.Y and at.Y <= from.Y + size.Y
end

-- Something clickable above it, such as the panels' Scrim over the HUD: the engine still says the mouse entered.
local function isCovered(gui: GuiObject): boolean
	local playerGui = gui:FindFirstAncestorOfClass("PlayerGui")
	if not playerGui then
		return false
	end
	local at = mouseFor(gui)
	for _, over in playerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		if over == gui or over:IsDescendantOf(gui) then
			return false
		end
		if over:IsA("GuiButton") and over.Active and not gui:IsDescendantOf(over) then
			return true
		end
	end
	return false
end

local function underLeaving(gui: GuiObject): boolean
	for panel, state in panelStates do
		if state.Phase == "Leaving" and (gui == panel or gui:IsDescendantOf(panel)) then
			return true
		end
	end
	return false
end

local function glowOf(gui: GuiObject): Frame?
	local existing = gui:FindFirstChild(GLOW_NAME)
	if existing and existing:IsA("Frame") then
		return existing
	end
	if gui:FindFirstChildWhichIsA("UIGridStyleLayout") then
		return nil -- it would take a place in the layout
	end
	local tokens = Theme.Motion.Hover
	local inset = tokens.EdgeThickness
	local glow: Frame = UI.Make("Frame", {
		Name = GLOW_NAME,
		AnchorPoint = CENTER,
		BackgroundColor3 = Theme.Colors.TextWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = MIDDLE,
		Size = UDim2.new(1, -2 * inset, 1, -2 * inset),
		ZIndex = tokens.GlowZIndex,
	}, {
		UI.Make("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Theme.Colors.TextWhite,
			Thickness = tokens.EdgeThickness,
			Transparency = 1,
		}),
	})
	local corner = gui:FindFirstChildOfClass("UICorner")
	if corner then
		local radius = corner.CornerRadius
		UI.Make("UICorner", {
			CornerRadius = UDim.new(radius.Scale, math.max(0, radius.Offset - inset)),
			Parent = glow,
		})
	end
	glow.Parent = gui
	return glow
end

local syncHoverWatch: () -> ()

local function setHover(gui: GuiObject, on: boolean)
	if (hovered[gui] == true) == on then
		return
	end
	hovered[gui] = if on then true else nil
	local tokens = Theme.Motion.Hover
	local row = if on then Theme.Motion.HoverIn else Theme.Motion.HoverOut
	local reduced = UIKit.Reduced()
	if not isListChild(gui) then
		local lift = liftOf(gui)
		if on and not reduced then
			local width = math.max(gui.AbsoluteSize.X / UI.ScaleAbove(gui), 1)
			local pixels = if gui:FindFirstAncestorWhichIsA("ScrollingFrame")
				then tokens.ScrollLiftPixels
				else tokens.LiftPixels
			lift.HoverBy = math.clamp(1 + pixels / width, tokens.MinScale, tokens.MaxScale)
			lift.RestZ = gui.ZIndex
			gui.ZIndex += 1
		else
			lift.HoverBy = nil
			if lift.RestZ then
				gui.ZIndex = lift.RestZ
				lift.RestZ = nil
			end
		end
		settleLift(lift, row)
	end
	local glow = glowOf(gui)
	local stroke = glow and glow:FindFirstChildOfClass("UIStroke")
	if glow and stroke then
		local wash = if on then tokens.Glow else 1
		local edge = if on then tokens.Edge else 1
		if reduced then
			glow.BackgroundTransparency = wash
			stroke.Transparency = edge
		else
			play(glow, motionInfo(row), { BackgroundTransparency = wash })
			play(stroke, motionInfo(row), { Transparency = edge })
		end
	end
	syncHoverWatch()
end

-- MouseLeave never comes for a panel that closes or a list that rebuilds under a still mouse, so a held hover is watched.
local function stepHover(deltaTime: number)
	if broken.HoverNoWatch then
		return
	end
	hoverClock += deltaTime
	local askCover = hoverClock >= Theme.Motion.Hover.CoverSeconds
	if askCover then
		hoverClock = 0
	end
	for gui in hovered do
		if
			isTouch()
			or not isShown(gui)
			or underLeaving(gui)
			or not underMouse(gui)
			or (askCover and isCovered(gui))
		then
			setHover(gui, false)
		end
	end
end

syncHoverWatch = function()
	if next(hovered) then
		if not hoverWatch then
			hoverClock = 0
			hoverWatch = RunService.Heartbeat:Connect(stepHover)
		end
	elseif hoverWatch then
		hoverWatch:Disconnect()
		hoverWatch = nil
	end
end

local function enterHover(gui: GuiObject)
	if
		isTouch()
		or (gui:IsA("GuiButton") and not gui.Active)
		or underLeaving(gui)
		or gui:FindFirstAncestorOfClass("CanvasGroup") ~= nil -- an old card, fading out
		or isCovered(gui)
	then
		return
	end
	setHover(gui, true)
	local now = os.clock()
	if now - lastTick >= Theme.Motion.Hover.TickGapSeconds then
		lastTick = now
		hoverTicks += 1
		if hoverSound then
			hoverSound()
		end
	end
end

-- A lift, a glow and a tick while the mouse is on it, never on a touch device. Ends by itself when the gui is destroyed.
-- A second call returns the same handle. Polish off: nothing.
function UIKit.BindHover(gui: GuiObject): Handle
	if not Theme.Polish.Enabled then
		return { Stop = noop }
	end
	local existing = hoverBinds[gui]
	if existing then
		return existing
	end
	local connections: { RBXScriptConnection } = {
		gui.MouseEnter:Connect(function()
			enterHover(gui)
		end),
		gui.MouseLeave:Connect(function()
			setHover(gui, false)
		end),
	}
	local function stop()
		hoverBinds[gui] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		hovered[gui] = nil
		syncHoverWatch()
	end
	table.insert(connections, gui.Destroying:Once(stop))
	local handle: Handle = { Stop = stop }
	hoverBinds[gui] = handle
	return handle
end

-- Every kit button under a root and every card named by Theme.Motion.Hover.CardPrefixes, now and as more are cloned in.
function UIKit.BindHoverTree(root: Instance)
	if not Theme.Polish.Enabled then
		return
	end
	local function wants(inst: Instance): boolean
		if inst:IsA("GuiButton") then
			return inst:GetAttribute(ATTR_PRESS) == true
		elseif inst:IsA("GuiObject") then
			for _, prefix in Theme.Motion.Hover.CardPrefixes do
				if string.sub(inst.Name, 1, #prefix) == prefix then
					return true
				end
			end
		end
		return false
	end
	for _, inst in root:GetDescendants() do
		if wants(inst) then
			UIKit.BindHover(inst :: GuiObject)
		end
	end
	root.DescendantAdded:Connect(function(inst)
		task.defer(function()
			if inst:IsDescendantOf(root) and wants(inst) then
				UIKit.BindHover(inst :: GuiObject)
			end
		end)
	end)
end

-- Heard on a kit button's press, when it has no sound of its own. MetaUI gives it Sfx.Click. Polish only.
function UIKit.SetClickSound(sound: ((GuiButton) -> ())?)
	clickSound = sound
end

-- Heard on every hover's tick, gap-limited here. MetaUI gives it the Sfx row, because the kit must not require Sfx.
function UIKit.SetHoverSound(sound: (() -> ())?)
	hoverSound = sound
end

local function clearHover(root: GuiObject)
	if broken.HoverNoWatch then
		return
	end
	for gui in hovered do
		if gui == root or gui:IsDescendantOf(root) then
			setHover(gui, false)
		end
	end
end

-- ─── A list's pop ──────────────────────────────────────────────────────────

type StaggerRun = { Cards: { GuiObject }, Tweens: { Tween } }

local staggers: { [Instance]: StaggerRun } = {}
local staggersStarted = 0
local lastStagger: { [string]: number } = {}

local function finishStagger(owner: Instance)
	local run = staggers[owner]
	if not run then
		return
	end
	staggers[owner] = nil
	for _, tween in run.Tweens do
		tween:Cancel()
	end
	if broken.StaggerKeep then
		return
	end
	for _, card in run.Cards do
		local lift = lifts[card]
		if lift then
			lift.Scale.Scale = liftGoal(lift)
		end
	end
end

-- The cards a list pops, in the order a reader meets them: by LayoutOrder in a grid, else row by row.
function UIKit.Cards(root: Instance, prefixes: { string }): { GuiObject }
	local cards: { GuiObject } = {}
	local keys: { [GuiObject]: number } = {}
	for _, inst in root:GetDescendants() do
		if inst:IsA("GuiObject") and inst.Visible then
			for _, prefix in prefixes do
				if string.sub(inst.Name, 1, #prefix) == prefix then
					if isShown(inst) and not inst:FindFirstAncestorOfClass("CanvasGroup") then
						table.insert(cards, inst)
						local parent = inst.Parent
						keys[inst] = if parent and parent:FindFirstChildOfClass("UIGridLayout")
							then inst.LayoutOrder
							else inst.AbsolutePosition.Y * Theme.Motion.StaggerRowKey
								+ inst.AbsolutePosition.X
					end
					break
				end
			end
		end
	end
	table.sort(cards, function(a: GuiObject, b: GuiObject): boolean
		return keys[a] < keys[b]
	end)
	return cards
end

-- Cards pop in one after another on an open or a tab change, never on a refresh: the caller says which. The first
-- Stagger.MaxCards move and the rest are there at once. owner: the panel, whose close ends it with every card at rest.
function UIKit.Stagger(owner: Instance, cards: { GuiObject })
	finishStagger(owner)
	if not Theme.Polish.Enabled or UIKit.Reduced() or #cards == 0 then
		return
	end
	local tokens = Theme.Motion.Stagger
	local row = Theme.Motion.CardPop
	local count = math.min(#cards, tokens.MaxCards)
	local room = math.max(0, tokens.TotalSeconds - row.Duration)
	local gap = if count > 1 then math.min(tokens.GapSeconds, room / (count - 1)) else 0
	local run: StaggerRun = { Cards = {}, Tweens = {} }
	staggers[owner] = run
	staggersStarted += 1
	lastStagger = { cards = #cards, moved = count, seconds = gap * (count - 1) + row.Duration }
	for index = 1, count do
		local card = cards[index]
		if not isListChild(card) then
			local lift = liftOf(card)
			lift.Scale.Scale = lift.Rest * tokens.FromScale
			table.insert(run.Cards, card)
			table.insert(
				run.Tweens,
				play(lift.Scale, motionInfo(row, gap * (index - 1)), { Scale = liftGoal(lift) })
			)
		end
	end
	task.delay(lastStagger.seconds * slowdown, function()
		if staggers[owner] == run then
			staggers[owner] = nil
		end
	end)
end

-- ─── Panels ────────────────────────────────────────────────────────────────

type PanelState = {
	Panel: GuiObject,
	Scale: UIScale,
	RestScale: number,
	Rest: UDim2,
	Z: number,
	Phase: string, -- Closed, Open or Leaving
	Token: number,
	Tweens: { Tween },
	Dead: { GuiObject },
	Modal: { GuiButton },
	OnHidden: (() -> ())?,
}

type ScrimState = {
	Rest: number,
	Shown: boolean,
	Token: number,
}

local deadGuis: { [GuiObject]: boolean } = {} -- something dead, and the Active it goes back to
local scrimStates: { [GuiObject]: ScrimState } = {}

local function panelState(panel: GuiObject): PanelState
	local existing = panelStates[panel]
	if existing then
		return existing
	end
	local scale: UIScale = panel:FindFirstChildOfClass("UIScale")
		or UI.Make("UIScale", { Name = "PanelScale", Parent = panel })
	local state: PanelState = {
		Panel = panel,
		Scale = scale,
		RestScale = scale.Scale,
		Rest = panel.Position,
		Z = panel.ZIndex,
		Phase = "Closed",
		Token = 0,
		Tweens = {},
		Dead = {},
		Modal = {},
		OnHidden = nil,
	}
	panelStates[panel] = state
	return state
end

local function cancelTweens(list: { Tween })
	for _, tween in list do
		tween:Cancel()
	end
	table.clear(list)
end

-- Nothing in a closing panel takes a click, sinks one or frees the mouse: not a press begun before it closed either.
local function killTree(root: Instance, dead: { GuiObject }, modal: { GuiButton })
	local function one(inst: Instance)
		if inst:IsA("GuiObject") and not broken.DeadOff and deadGuis[inst] == nil then
			deadGuis[inst] = inst.Active
			inst.Active = false
			table.insert(dead, inst)
		end
		if inst:IsA("GuiButton") and inst.Modal and not broken.ModalKept then
			inst.Modal = false
			table.insert(modal, inst)
		end
	end
	one(root)
	for _, inst in root:GetDescendants() do
		one(inst)
	end
end

local function reviveTree(dead: { GuiObject }, modal: { GuiButton })
	for _, gui in dead do
		local active = deadGuis[gui]
		deadGuis[gui] = nil
		if active ~= nil then
			gui.Active = active
		end
	end
	table.clear(dead)
	for _, button in modal do
		button.Modal = true
	end
	table.clear(modal)
end

local function poseRest(state: PanelState)
	cancelTweens(state.Tweens)
	state.Scale.Scale = state.RestScale
	state.Panel.Position = state.Rest
	state.Panel.ZIndex = state.Z
end

local function finishLeave(state: PanelState)
	state.Token += 1
	state.Phase = "Closed"
	state.Panel.Visible = false
	poseRest(state)
	reviveTree(state.Dead, state.Modal)
	local hidden = state.OnHidden
	state.OnHidden = nil
	if hidden then
		hidden()
	end
end

local function scrimState(scrim: GuiObject): ScrimState
	local existing = scrimStates[scrim]
	if existing then
		return existing
	end
	local state: ScrimState =
		{ Rest = scrim.BackgroundTransparency, Shown = scrim.Visible, Token = 0 }
	scrimStates[scrim] = state
	return state
end

-- The dimmed background fades in; called again while it is on the way out, it turns around.
function UIKit.ShowScrim(scrim: Instance?)
	if not scrim or not scrim:IsA("GuiObject") then
		return
	end
	local state = scrimState(scrim)
	if state.Shown then
		return
	end
	state.Shown = true
	state.Token += 1
	local token = state.Token
	if scrim:IsA("GuiButton") then
		scrim.Active = true
	end
	if UIKit.Reduced() then
		scrim.BackgroundTransparency = state.Rest
		scrim.Visible = true
		return
	end
	if not scrim.Visible then
		scrim.BackgroundTransparency = 1
		scrim.Visible = true
	end
	local row = Theme.Motion.ScrimIn
	play(scrim, motionInfo(row), { BackgroundTransparency = state.Rest })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			scrim.BackgroundTransparency = state.Rest
		end
	end)
end

function UIKit.HideScrim(scrim: Instance?)
	if not scrim or not scrim:IsA("GuiObject") then
		return
	end
	local state = scrimState(scrim)
	if not state.Shown then
		return
	end
	state.Shown = false
	state.Token += 1
	local token = state.Token
	local function gone()
		scrim.Visible = false
		scrim.BackgroundTransparency = state.Rest
		if scrim:IsA("GuiButton") then
			scrim.Active = true
		end
	end
	if scrim:IsA("GuiButton") then
		scrim.Active = false
	end
	if UIKit.Reduced() then
		gone()
		return
	end
	local row = Theme.Motion.ScrimLeave
	local tween = play(scrim, motionInfo(row), { BackgroundTransparency = 1 })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			tween:Cancel() -- its last step can land after this and undo the Rest that gone() sets
			gone()
		end
	end)
end

-- Scales and rises a panel in. On its way out, it turns around from where it is. Returns whether this is a new open,
-- so false for a panel already open, which stays as it is. over: draws above a panel leaving at the same time.
-- The caller has said what the open means before it calls: this is only the look.
function UIKit.OpenPanel(panel: GuiObject, over: boolean?): boolean
	if not Theme.Polish.Enabled then
		panel.Visible = true
		return true
	end
	local state = panelState(panel)
	if state.Phase == "Open" then
		return false
	end
	local wasLeaving = state.Phase == "Leaving"
	reviveTree(state.Dead, state.Modal)
	cancelTweens(state.Tweens)
	state.Token += 1
	state.Phase = "Open"
	state.OnHidden = nil
	local token = state.Token
	panel.Visible = true
	if UIKit.Reduced() then
		poseRest(state)
		return true
	end
	if over then
		panel.ZIndex = state.Z + 1
	end
	local tokens = Theme.Motion.Panel
	if not wasLeaving then
		state.Scale.Scale = state.RestScale * tokens.FromScale
		panel.Position = state.Rest + UDim2.fromOffset(0, tokens.Rise)
	end
	local row = Theme.Motion.PanelOpen
	local info = motionInfo(row)
	table.insert(state.Tweens, play(state.Scale, info, { Scale = state.RestScale }))
	table.insert(state.Tweens, play(panel, info, { Position = state.Rest }))
	task.delay(secondsOf(row), function()
		if token == state.Token then
			poseRest(state)
		end
	end)
	return true
end

-- Leaves faster than it came, and is dead from this moment. onHidden runs when it has gone. A panel not open only hides.
function UIKit.ClosePanel(panel: GuiObject, onHidden: (() -> ())?)
	if not Theme.Polish.Enabled then
		panel.Visible = false
		if onHidden then
			onHidden()
		end
		return
	end
	local state = panelState(panel)
	if state.Phase == "Closed" then
		panel.Visible = false
		return
	elseif state.Phase == "Leaving" then
		return
	end
	state.Phase = "Leaving"
	state.Token += 1
	state.OnHidden = onHidden
	local token = state.Token
	cancelTweens(state.Tweens)
	panel.ZIndex = state.Z
	finishStagger(panel)
	clearHover(panel)
	for gui, lift in lifts do
		if lift.Pressed and gui:IsDescendantOf(panel) then
			lift.Pressed = false
			settleLift(lift, Theme.Motion.Pop)
		end
	end
	killTree(panel, state.Dead, state.Modal)
	if UIKit.Reduced() then
		finishLeave(state)
		return
	end
	local tokens = Theme.Motion.Panel
	local row = Theme.Motion.PanelLeave
	local info = motionInfo(row)
	table.insert(
		state.Tweens,
		play(state.Scale, info, { Scale = state.RestScale * tokens.LeaveScale })
	)
	table.insert(
		state.Tweens,
		play(panel, info, { Position = state.Rest + UDim2.fromOffset(0, tokens.LeaveDrop) })
	)
	task.delay(secondsOf(row), function()
		if token == state.Token or broken.NoToken then
			finishLeave(state)
		end
	end)
end

-- On its way out: still on screen, but closed for every purpose.
function UIKit.IsLeaving(panel: Instance): boolean
	local state = panelStates[panel :: GuiObject]
	return state ~= nil and state.Phase == "Leaving"
end

-- ─── Tabs ──────────────────────────────────────────────────────────────────

type TabBar = {
	Rail: Frame,
	Line: Frame,
	Tab: GuiObject?,
	TabName: string?,
	Placed: boolean,
	Queued: boolean,
	Seen: Vector2,
	Slide: Tween?,
}

local tabBars: { [GuiObject]: TabBar } = {}

-- Where a tab is at rest, whatever a press is doing to its scale right now.
local function tabRect(tab: GuiObject): (Vector2, Vector2)
	local lift = lifts[tab]
	local share = if lift and lift.Rest > 0 then lift.Scale.Scale / lift.Rest else 1
	local size = tab.AbsoluteSize / math.max(share, 0.01)
	local from = tab.AbsolutePosition
	local parent = tab.Parent
	if parent and parent:FindFirstChildOfClass("UIGridLayout") then
		from -= (size - tab.AbsoluteSize) / 2
	end
	return from, size
end

local function placeLine(bar: TabBar, slide: boolean)
	local tab = bar.Tab
	if not tab or not tab.Parent then
		bar.Line.Visible = false
		return
	end
	local from, size = tabRect(tab)
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local tokens = Theme.Motion.Tab
	local above = math.max(UI.ScaleAbove(bar.Rail), 0.01)
	local at = (from - bar.Rail.AbsolutePosition) / above
	local wide, high = size.X / above, size.Y / above
	local width = wide * tokens.LineShare
	local goal = {
		Position = UDim2.fromOffset(
			at.X + (wide - width) / 2,
			at.Y + high - tokens.LineHeight - tokens.LineInset
		),
		Size = UDim2.fromOffset(width, tokens.LineHeight),
	}
	local running = bar.Slide
	if running and not broken.SlideLeftAlone then
		bar.Slide = nil
		running:Cancel()
	end
	if slide and bar.Placed and not UIKit.Reduced() then
		bar.Slide = play(bar.Line, motionInfo(Theme.Motion.TabSlide), goal)
	else
		bar.Line.Position = goal.Position
		bar.Line.Size = goal.Size
	end
	bar.Line.Visible = true
	bar.Placed = true
end

local function queueLine(bar: TabBar, slide: boolean)
	if bar.Queued then
		return
	end
	bar.Queued = true
	-- A layout places new tabs between frames.
	RunService.Heartbeat:Once(function()
		bar.Queued = false
		placeLine(bar, slide)
	end)
end

local function tabBarOf(strip: GuiObject): TabBar
	local existing = tabBars[strip]
	if existing then
		return existing
	end
	-- A clear frame exactly over the strip: the strip's own layout would place the line, and it clips a scrolled tab's.
	local rail: Frame = UI.Make("Frame", {
		Name = "TabRail_" .. strip.Name,
		AnchorPoint = strip.AnchorPoint,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = strip.Position,
		Size = strip.Size,
		SizeConstraint = strip.SizeConstraint,
		Visible = strip.Visible,
		ZIndex = strip.ZIndex + 1,
		Parent = strip.Parent,
	})
	local line: Frame = UI.Make("Frame", {
		Name = "Underline",
		BackgroundColor3 = Theme.Colors.TextWhite,
		BorderSizePixel = 0,
		Visible = false,
		Parent = rail,
	}, { UI.Corner(Theme.Motion.Tab.LineHeight) })
	local bar: TabBar = {
		Rail = rail,
		Line = line,
		Tab = nil,
		TabName = nil,
		Placed = false,
		Queued = false,
		Seen = Vector2.zero,
		Slide = nil,
	}
	tabBars[strip] = bar
	strip:GetPropertyChangedSignal("Visible"):Connect(function()
		rail.Visible = strip.Visible
	end)
	if strip:IsA("ScrollingFrame") then
		strip:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			queueLine(bar, false)
		end)
	end
	-- A real resize, not a panel's scale passing through.
	rail:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local size = rail.AbsoluteSize / math.max(UI.ScaleAbove(rail), 0.01)
		if (size - bar.Seen).Magnitude > 2 then
			bar.Seen = size
			queueLine(bar, false)
		end
	end)
	return bar
end

-- Says which tab of a strip is the chosen one: its underline slides there, or lands there the first time. Safe to call on
-- every render, because it moves only for a different tab. The strip's parent must have no layout of its own.
function UIKit.SelectTab(strip: Instance?, tab: Instance?)
	if not Theme.Polish.Enabled or not strip or not strip:IsA("GuiObject") then
		return
	end
	if not tab or not tab:IsA("GuiObject") then
		return
	end
	local bar = tabBarOf(strip)
	local slide = bar.Placed and bar.TabName ~= tab.Name
	if bar.Tab == tab and bar.Placed then
		return
	end
	bar.Tab = tab
	bar.TabName = tab.Name
	queueLine(bar, slide)
end

-- ─── A tab change's cross-fade ─────────────────────────────────────────────
-- A CanvasGroup dulls text outlines, so nothing stays in one: this is for what is on its way out, for a tenth of a second.

type Ghost = { Group: CanvasGroup, OnEnd: ((group: Instance) -> ())? }

local ghosts: { [Instance]: Ghost } = {}
local ghostsLive = 0

local function endGhost(ghost: Ghost)
	if ghost.Group.Parent and not broken.LeakGhost then
		if ghost.OnEnd then
			ghost.OnEnd(ghost.Group)
		end
		ghost.Group:Destroy()
	end
end

local function newGhost(source: GuiObject, onEnd: ((group: Instance) -> ())?): CanvasGroup
	local old = ghosts[source]
	if old then
		endGhost(old) -- a fast second tab change: only one fades at a time
	end
	local group: CanvasGroup = UI.Make("CanvasGroup", {
		Name = "TabGhost",
		AnchorPoint = source.AnchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = source.Position,
		Size = source.Size,
		SizeConstraint = source.SizeConstraint,
		ZIndex = source.ZIndex + 1,
		Parent = source.Parent,
	})
	ghosts[source] = { Group = group, OnEnd = onEnd }
	return group
end

-- The old cards of a list that is about to rebuild fade out over the new ones, dead from now on. Only those in view move;
-- the caller clears the rest as usual. onEnd(group) runs just before they go, for what the caller has mounted on them.
function UIKit.GhostCards(grid: GuiObject, cards: { GuiObject }, onEnd: ((group: Instance) -> ())?)
	if not Theme.Polish.Enabled or UIKit.Reduced() or #cards == 0 then
		return
	end
	local group = newGhost(grid, onEnd)
	local ghost = ghosts[grid]
	local above = math.max(UI.ScaleAbove(grid), 0.01)
	local origin, area = grid.AbsolutePosition, grid.AbsoluteSize
	-- First every card's place, because the layout closes up as soon as one leaves.
	local going: { { Card: GuiObject, At: Vector2, Size: Vector2 } } = {}
	for _, card in cards do
		local from, size = card.AbsolutePosition, card.AbsoluteSize
		if
			#going < Theme.Motion.Ghost.MaxCards
			and from.X + size.X > origin.X
			and from.X < origin.X + area.X
			and from.Y + size.Y > origin.Y
			and from.Y < origin.Y + area.Y
		then
			table.insert(going, { Card = card, At = (from - origin) / above, Size = size / above })
		end
	end
	for _, row in going do
		local card = row.Card
		clearHover(card)
		local lift = lifts[card]
		if lift then
			lift.Scale.Scale = lift.Rest
		end
		card.AnchorPoint = Vector2.zero
		card.Position = UDim2.fromOffset(row.At.X, row.At.Y)
		card.Size = UDim2.fromOffset(row.Size.X, row.Size.Y)
		card.Parent = group
	end
	local dead: { GuiObject } = {}
	local modal: { GuiButton } = {}
	killTree(group, dead, modal)
	ghostsLive += 1
	local row = Theme.Motion.TabFade
	play(group, motionInfo(row), { GroupTransparency = 1 })
	task.delay(secondsOf(row), function()
		ghostsLive -= 1
		reviveTree(dead, modal)
		if ghosts[grid] == ghost then
			ghosts[grid] = nil
		end
		endGhost(ghost)
	end)
end

type PageGhost = {
	Group: CanvasGroup,
	Parent: Instance,
	Dead: { GuiObject },
	Modal: { GuiButton },
	Token: number,
}
local pageGhosts: { [GuiObject]: PageGhost } = {}

-- Ends a page's fade now, and puts it back where it lives.
function UIKit.PageBack(page: GuiObject)
	local ghost = pageGhosts[page]
	if not ghost then
		return
	end
	pageGhosts[page] = nil
	ghost.Token += 1
	reviveTree(ghost.Dead, ghost.Modal)
	page.Parent = ghost.Parent
	ghost.Group:Destroy()
	ghostsLive -= 1
end

-- A page that stays built fades out over the next one, then hides.
function UIKit.FadeOutPage(page: GuiObject)
	UIKit.PageBack(page)
	if not Theme.Polish.Enabled or UIKit.Reduced() then
		page.Visible = false
		return
	end
	local parent = page.Parent
	if not parent then
		return
	end
	local group: CanvasGroup = UI.Make("CanvasGroup", {
		Name = "PageGhost",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = FULL,
		ZIndex = page.ZIndex + 1,
		Parent = parent,
	})
	page.Parent = group
	local ghost: PageGhost = { Group = group, Parent = parent, Dead = {}, Modal = {}, Token = 0 }
	pageGhosts[page] = ghost
	killTree(page, ghost.Dead, ghost.Modal)
	ghostsLive += 1
	local row = Theme.Motion.TabFade
	play(group, motionInfo(row), { GroupTransparency = 1 })
	task.delay(secondsOf(row), function()
		if ghost.Token == 0 and pageGhosts[page] == ghost then
			UIKit.PageBack(page)
			page.Visible = false
		end
	end)
end

-- ─── Fills ─────────────────────────────────────────────────────────────────

type FillState = { Target: number, Token: number, Rolling: boolean }

local fills: { [GuiObject]: FillState } = {}

local function fillNow(fill: GuiObject, ratio: number)
	fill.Size = UDim2.fromScale(ratio, 1)
end

local function easeFill(fill: GuiObject, state: FillState)
	state.Token += 1
	local token = state.Token
	local row = Theme.Motion.FillEase
	play(fill, motionInfo(row), { Size = UDim2.fromScale(state.Target, 1) })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			fillNow(fill, state.Target)
		end
	end)
end

-- A bar's Fill eases to a ratio and retargets from where it is. rolled: a level went by, so it runs up to full and starts
-- again from nothing. It always ends on the last ratio it was given. The first call only sets it.
function UIKit.EaseFill(fill: GuiObject, ratio: number, rolled: boolean?)
	local target = math.clamp(ratio, 0, 1)
	local state = fills[fill]
	if not state then
		fills[fill] = { Target = target, Token = 0, Rolling = false }
		fill.Destroying:Once(function()
			fills[fill] = nil
		end)
		fillNow(fill, target)
		return
	end
	if not Theme.Polish.Enabled or UIKit.Reduced() then
		state.Token += 1
		state.Rolling = false
		state.Target = target
		fillNow(fill, target)
		return
	end
	if state.Target == target and not rolled then
		return
	end
	if not (broken.FillStale and (state.Rolling or fill.Size.X.Scale ~= state.Target)) then
		state.Target = target
	end
	if rolled then
		state.Token += 1
		state.Rolling = true
		local token = state.Token
		local row = Theme.Motion.FillRoll
		play(fill, motionInfo(row), { Size = UDim2.fromScale(1, 1) })
		task.delay(secondsOf(row), function()
			if token == state.Token then
				state.Rolling = false
				fillNow(fill, 0)
				easeFill(fill, state)
			end
		end)
	elseif not state.Rolling then
		easeFill(fill, state)
	end
end

-- ─── Slides ────────────────────────────────────────────────────────────────

type SlideState = { Rest: UDim2, Token: number, Leaving: boolean, Tween: Tween? }

local slides: { [GuiObject]: SlideState } = {}

local function slideOf(gui: GuiObject): SlideState
	local existing = slides[gui]
	if existing then
		return existing
	end
	local state: SlideState = { Rest = gui.Position, Token = 0, Leaving = false, Tween = nil }
	slides[gui] = state
	return state
end

local function stopSlide(state: SlideState)
	state.Token += 1
	local tween = state.Tween
	if tween then
		state.Tween = nil
		tween:Cancel()
	end
end

-- Up past the top of the screen, from where it rests.
local function offTop(gui: GuiObject, state: SlideState): UDim2
	local inset = GuiService:GetGuiInset()
	local travel = gui.AbsoluteSize.Y
		+ gui.AbsolutePosition.Y
		+ inset.Y
		+ Theme.Motion.Banner.Margin
	return state.Rest - UDim2.fromOffset(0, travel)
end

-- A banner comes down from the top edge to its one resting place. Mid-leave, it turns around. The caller shows it first.
function UIKit.SlideIn(gui: GuiObject)
	if not Theme.Polish.Enabled then
		return
	end
	local state = slideOf(gui)
	local wasLeaving = state.Leaving
	stopSlide(state)
	state.Leaving = false
	local token = state.Token
	if UIKit.Reduced() then
		gui.Position = state.Rest
		return
	end
	if not wasLeaving then
		gui.Position = offTop(gui, state)
	end
	local row = Theme.Motion.BannerIn
	state.Tween = play(gui, motionInfo(row), { Position = state.Rest })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			gui.Position = state.Rest
		end
	end)
end

-- It goes back up and hides. With Polish off or reduced motion it only hides.
function UIKit.SlideOut(gui: GuiObject)
	if not Theme.Polish.Enabled then
		gui.Visible = false
		return
	end
	local state = slideOf(gui)
	stopSlide(state)
	local function gone()
		state.Leaving = false
		gui.Visible = false
		gui.Position = state.Rest
	end
	if UIKit.Reduced() then
		gone()
		return
	end
	state.Leaving = true
	local token = state.Token
	local row = Theme.Motion.BannerLeave
	state.Tween = play(gui, motionInfo(row), { Position = offTop(gui, state) })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			if not broken.SlideRace then
				stopSlide(state) -- its last step can land after this and undo the Rest that gone() sets
			end
			gone()
		end
	end)
end

-- Back at its resting place now, with no motion left. One on its way out also hides.
function UIKit.SlideStop(gui: GuiObject)
	local state = slides[gui]
	if not state then
		return
	end
	stopSlide(state)
	if broken.SlideKeep then
		return
	end
	gui.Position = state.Rest
	if state.Leaving then
		state.Leaving = false
		gui.Visible = false
	end
end

-- Everything in it just moved down a row: it starts a row up, where the old lines were, and slides down to its place.
function UIKit.PushDown(gui: GuiObject)
	if not Theme.Polish.Enabled or UIKit.Reduced() then
		return
	end
	local tokens = Theme.Motion.Feed
	local state = slideOf(gui)
	local up = state.Rest.Y.Offset - gui.Position.Y.Offset
	stopSlide(state)
	local token = state.Token
	gui.Position = state.Rest
		- UDim2.fromOffset(0, math.min(up + tokens.RowPixels, tokens.RowPixels * tokens.MaxRows))
	local row = Theme.Motion.FeedPush
	state.Tween = play(gui, motionInfo(row), { Position = state.Rest })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			gui.Position = state.Rest
		end
	end)
end

-- ─── Press ─────────────────────────────────────────────────────────────────

local pressHandles: { [GuiButton]: Handle } = {}

-- The scale half of a button's pressed feedback (AutoButtonColor is the tint half). Ends by
-- itself when the button is destroyed. A second call returns the same handle.
function UIKit.BindPress(button: GuiButton): Handle
	local existing = pressHandles[button]
	if existing then
		return existing
	end
	local lift = liftOf(button)
	local function release()
		if lift.Pressed then
			lift.Pressed = false
			settleLift(lift, Theme.Motion.Pop)
		end
	end

	local connections: { RBXScriptConnection } = {
		button.MouseButton1Down:Connect(function()
			if button.Active then
				lift.Pressed = true
				settleLift(lift, Theme.Motion.Press)
			end
		end),
		button.MouseButton1Up:Connect(release),
		button.MouseLeave:Connect(release),
	}
	if Theme.Polish.Enabled then
		table.insert(
			connections,
			button.Activated:Connect(function()
				if clickSound then
					clickSound(button)
				end
			end)
		)
	end
	local function stop()
		pressHandles[button] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		lift.Scale.Scale = lift.Rest
	end
	table.insert(connections, button.Destroying:Once(stop))

	local handle: Handle = { Stop = stop }
	pressHandles[button] = handle
	return handle
end

-- What saved kit GUI could not keep or decide in Edit: press feedback, spinning rays, the phone
-- tile size and the load check on any pack icon a saved label shows.
local function bindSaved(inst: Instance)
	if inst:IsA("GuiButton") then
		if inst:GetAttribute(ATTR_PRESS) then
			UIKit.BindPress(inst)
		end
	elseif inst:IsA("ImageLabel") then
		if inst:GetAttribute(ATTR_SPIN) then
			UIKit.SpinRays(inst)
		end
		local phoneTile = inst:GetAttribute(ATTR_PHONE_TILE)
		if typeof(phoneTile) == "UDim2" and isPhone() then
			inst.TileSize = phoneTile
		end
		if
			inst.Image == IconRects.AtlasV3
			and IconRects.Atlas ~= IconRects.AtlasV3
			and not iconFailed[IconRects.Atlas]
		then
			inst.Image = IconRects.Atlas
			inst.ResampleMode = Theme.IconResample.Atlas
			watchIcon(IconRects.Atlas, inst)
		end
		local key = inst:GetAttribute(ATTR_ICON)
		if type(key) == "string" and inst.Image ~= "" and inst.Image == Theme.Icons[key] then
			if iconFailed[inst.Image] then
				showIcon(inst, key)
				keepLocked(inst)
			else
				watchIcon(inst.Image, inst)
			end
		end
	end
end

-- Starts bindSaved on a saved GUI root, now and as cards are cloned in later. Client only. The
-- returned connection ends with the root.
function UIKit.BindTree(root: Instance): RBXScriptConnection
	for _, inst in root:GetDescendants() do
		bindSaved(inst)
	end
	return root.DescendantAdded:Connect(function(inst)
		task.defer(function()
			if inst:IsDescendantOf(root) then
				bindSaved(inst)
			end
		end)
	end)
end

-- Live connections held by the kit, so a test can prove nothing leaked.
function UIKit.BindingCounts(): { Spins: number, Presses: number }
	local presses = 0
	for _ in pressHandles do
		presses += 1
	end
	return { Spins = spinCount, Presses = presses }
end

-- ─── Tray ──────────────────────────────────────────────────────────────────
-- A group of HUD buttons a tap opens and closes in place: the phone hub's Menu tray. The caller decides open or shut
-- and when; this is the look. In: Pop from Theme.Motion.Tray.FromScale. Out: Leave back to it, then hidden. Only the
-- gui's own TrayScale moves, so the place a phone row gave it stays put. Reduced motion or Polish off: at once.

type TrayState = { Scale: UIScale, Token: number, Tween: Tween? }

local TRAY_SCALE = "TrayScale"
local trays: { [GuiObject]: TrayState } = {}

local function trayOf(gui: GuiObject): TrayState
	local existing = trays[gui]
	if existing then
		return existing
	end
	local found = gui:FindFirstChild(TRAY_SCALE)
	local scale: UIScale = if found and found:IsA("UIScale")
		then found
		else UI.Make("UIScale", { Name = TRAY_SCALE, Parent = gui })
	local state: TrayState = { Scale = scale, Token = 0, Tween = nil }
	trays[gui] = state
	gui.Destroying:Once(function()
		trays[gui] = nil
	end)
	return state
end

-- Ends the motion under way and returns the new token.
local function haltTray(state: TrayState): number
	state.Token += 1
	local tween = state.Tween
	if tween then
		state.Tween = nil
		tween:Cancel()
	end
	return state.Token
end

-- Full size now, with no motion left. Visible stays as it is.
local function trayStop(gui: GuiObject)
	local state = trays[gui]
	if state then
		haltTray(state)
		state.Scale.Scale = 1
	end
end

function UIKit.TrayStop(gui: GuiObject)
	trayStop(gui)
end

-- Shows it and pops it in. Mid-leave, it turns around from where it is.
function UIKit.TrayIn(gui: GuiObject)
	gui.Visible = true
	if not Theme.Polish.Enabled or UIKit.Reduced() then
		trayStop(gui)
		return
	end
	local state = trayOf(gui)
	local moving = state.Tween ~= nil
	local token = haltTray(state)
	if not moving then
		state.Scale.Scale = Theme.Motion.Tray.FromScale
	end
	local row = Theme.Motion.Pop
	state.Tween = play(state.Scale, motionInfo(row), { Scale = 1 })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			state.Tween = nil
			state.Scale.Scale = 1
		end
	end)
end

-- Shrinks it away, then hides it at full size. One already hidden only stops.
function UIKit.TrayOut(gui: GuiObject)
	if not gui.Visible or not Theme.Polish.Enabled or UIKit.Reduced() then
		trayStop(gui)
		gui.Visible = false
		return
	end
	local state = trayOf(gui)
	local token = haltTray(state)
	local row = Theme.Motion.Leave
	state.Tween = play(state.Scale, motionInfo(row), { Scale = Theme.Motion.Tray.FromScale })
	task.delay(secondsOf(row), function()
		if token == state.Token then
			state.Tween = nil
			state.Scale.Scale = 1
			gui.Visible = false
		end
	end)
end

-- ─── Phone layout ──────────────────────────────────────────────────────────
-- Theme.Phone's rows (that table says what a row is). ApplyPhoneRows keeps every value a row replaces, per gui, and
-- RestorePhoneRows writes those back, so leaving the phone layout returns the saved layout exactly. Apply again on the
-- same gui touches only what was not there before (a part built later, such as AudioToggles), so it never undoes what
-- the gui's owner changed since: the tray's Visible, for one. A Position row also moves a slide's resting place
-- (PushDown), and Restore first ends a tray's motion. The gui's attribute PhoneLayout says which layout it shows.
-- Safe from an Edit chunk: the mobile check (ui/99-mobile-check.luau) applies the same rows to its clones.

type PhoneKept = { [Instance]: { [string]: any } }

local PHONE_ATTRIBUTE = "PhoneLayout"
local CHILD_STEP = "ChildStep"
local PHONE_KEYS: { [string]: boolean } = {
	Position = true,
	Size = true,
	AnchorPoint = true,
	SizeConstraint = true,
	Visible = true,
	MinSize = true,
	FillDirection = true,
}

local phoneKept: { [Instance]: PhoneKept } = {}
local phoneWarned: { [string]: boolean } = {}

local function phoneWarn(key: string, text: string)
	if not phoneWarned[key] then
		phoneWarned[key] = true
		warn("[UIKit] " .. text)
	end
end

-- Every instance a row's path names under root.
local function phoneTargets(root: Instance, path: string): { Instance }
	local found: { Instance } = { root }
	for step in string.gmatch(path, "[^%.]+") do
		local prefix = if string.sub(step, -1) == "*" then string.sub(step, 1, -2) else nil
		local nextFound: { Instance } = {}
		for _, node in found do
			if prefix then
				for _, child in node:GetChildren() do
					if string.sub(child.Name, 1, #prefix) == prefix then
						table.insert(nextFound, child)
					end
				end
			else
				local child = node:FindFirstChild(step)
				if child then
					table.insert(nextFound, child)
				end
			end
		end
		found = nextFound
	end
	return found
end

-- A key as it rests: a slide's resting place, not a frame of its motion.
local function phoneRead(inst: Instance, key: string): (boolean, any)
	if key == "Position" and inst:IsA("GuiObject") then
		local slide = slides[inst]
		if slide then
			return true, slide.Rest
		end
	end
	return pcall(function()
		return (inst :: any)[key]
	end)
end

local function phoneWrite(inst: Instance, key: string, value: any): boolean
	if key == "Position" and inst:IsA("GuiObject") then
		local slide = slides[inst]
		if slide then
			stopSlide(slide)
			slide.Rest = value
		end
	end
	return pcall(function()
		(inst :: any)[key] = value
	end)
end

local function keepAndSet(kept: PhoneKept, inst: Instance, key: string, value: any, path: string)
	local readable, was = phoneRead(inst, key)
	if not readable or not phoneWrite(inst, key, value) then
		phoneWarn(path .. "|" .. key, path .. " takes no " .. key .. ": that phone row is skipped")
		return
	end
	local values = kept[inst]
	if not values then
		values = {}
		kept[inst] = values
	end
	values[key] = was
end

-- ChildStep { Prefix, Step }: child <Prefix>N to fromScale((N - 1) * Step, 0).
local function stepChildren(kept: PhoneKept, parent: Instance, step: any, path: string)
	if type(step) ~= "table" or type(step.Prefix) ~= "string" or type(step.Step) ~= "number" then
		phoneWarn(path .. "|" .. CHILD_STEP, path .. ": ChildStep needs a Prefix and a Step")
		return
	end
	local prefix: string = step.Prefix
	for _, child in parent:GetChildren() do
		local digits = if string.sub(child.Name, 1, #prefix) == prefix
			then string.match(string.sub(child.Name, #prefix + 1), "^%d+$")
			else nil
		local index = if digits then tonumber(digits) else nil
		if index and not kept[child] then
			local position = UDim2.fromScale((index - 1) * step.Step, 0)
			keepAndSet(kept, child, "Position", position, path .. "." .. child.Name)
		end
	end
end

-- Sets a gui's phone rows and keeps what they replace.
function UIKit.ApplyPhoneRows(root: Instance, rows: { [string]: { [string]: any } })
	local kept = phoneKept[root]
	if not kept then
		local fresh: PhoneKept = {}
		kept = fresh
		phoneKept[root] = fresh
		root.Destroying:Once(function()
			phoneKept[root] = nil
		end)
	end
	local record = kept :: PhoneKept
	for path, row in rows do
		for _, inst in phoneTargets(root, path) do
			if record[inst] then
				continue -- applied already: its owner may have changed it since
			end
			for key, value in row do
				if key == CHILD_STEP then
					stepChildren(record, inst, value, path)
				elseif PHONE_KEYS[key] then
					keepAndSet(record, inst, key, value, path)
				else
					phoneWarn(path .. "|" .. key, path .. ": " .. key .. " is not a phone row key")
				end
			end
		end
	end
	root:SetAttribute(PHONE_ATTRIBUTE, true)
end

-- Writes back everything ApplyPhoneRows replaced in this gui.
function UIKit.RestorePhoneRows(root: Instance)
	local record = phoneKept[root]
	if record then
		for inst, values in record do
			if inst:IsA("GuiObject") then
				trayStop(inst)
			end
			for key, value in values do
				phoneWrite(inst, key, value)
			end
		end
		table.clear(record)
	end
	root:SetAttribute(PHONE_ATTRIBUTE, false)
end

-- Whether a gui shows its phone rows now.
function UIKit.PhoneApplied(root: Instance): boolean
	return root:GetAttribute(PHONE_ATTRIBUTE) == true
end

-- UIKit.IsPhone() as it changes. The watch starts with its first caller, so requiring the kit still connects nothing.
local phoneListeners: { (boolean) -> () } = {}
local phoneWatching = false
local viewportWatch: RBXScriptConnection? = nil

local function phoneCheck()
	local now = UIKit.IsPhone()
	if now == phoneNow then
		return
	end
	phoneNow = now
	for _, listener in table.clone(phoneListeners) do
		task.spawn(listener, now)
	end
end

local function watchViewport()
	if viewportWatch then
		viewportWatch:Disconnect()
		viewportWatch = nil
	end
	local camera = workspace.CurrentCamera
	if camera then
		viewportWatch = camera:GetPropertyChangedSignal("ViewportSize"):Connect(phoneCheck)
	end
	phoneCheck()
end

-- Calls listener(UIKit.IsPhone()) now, then each time the answer changes: the viewport crosses
-- Theme.Kit.PhoneMaxHeight, or a Studio check calls _SetPhone. Client only. Returns what stops it.
function UIKit.WatchPhone(listener: (boolean) -> ()): () -> ()
	if not phoneWatching then
		phoneWatching = true
		workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchViewport)
		watchViewport()
	end
	table.insert(phoneListeners, listener)
	listener(UIKit.IsPhone())
	return function()
		local index = table.find(phoneListeners, listener)
		if index then
			table.remove(phoneListeners, index)
		end
	end
end

-- Paints a button for a Theme.ButtonStates row: Normal, Disabled, Short, Owned, AffordableGold,
-- AffordableGems (Theme.AffordableStates maps a currency id to its row). Works on any GuiButton;
-- an unknown state changes nothing.
function UIKit.SetButtonState(button: Instance?, state: string)
	if not button or not button:IsA("GuiButton") then
		return
	end
	local row = Theme.ButtonStates[state]
	if not row then
		return
	end
	local tokens = Theme.Kit.Price
	paint(button, row.Gradient, tokens.LipLight, tokens.LipDark)
	if deadGuis[button] ~= nil then
		deadGuis[button] = row.Active -- it stays dead until its panel has gone, and then reads this
	else
		button.Active = row.Active
	end
	button.AutoButtonColor = row.Active
	local label = button:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.TextColor3 = Theme.Colors[row.Text]
	end
	button:SetAttribute(ATTR_STATE, state)
end

local function finishButton(button: GuiButton, parent: Instance?)
	button:SetAttribute(ATTR_PRESS, true)
	if parent then
		button.Parent = parent
	end
	if RunService:IsRunning() then
		UIKit.BindPress(button)
	end
end

--[[
	Props: Title, GradientKey, TitleProps (ThickText props over the defaults), IconKey or
	IconSlot = true (a slot to fill later), Studs = false, Gloss = false.
	Children: UICorner, Border, UIGradient, StudOverlay, GlossStripe, Icon, Title.
]]
function UIKit.StudHeader(parent: Instance?, props: Props?): Frame
	local p: Props = props or {}
	local tokens = Theme.Kit.Header
	local radius = Theme.Corners.Header
	local face = faceShare(tokens)
	local middle = faceMiddle(tokens)
	local header: Frame = UI.Make(
		"Frame",
		instanceProps({ Name = "TitleBar", BorderSizePixel = 0, Size = tokens.Size }, p),
		{ UI.Corner(radius), border(Theme.Strokes.Border.Header) }
	)
	paint(header, p.GradientKey or tokens.GradientKey, tokens.LipLight, tokens.LipDark)
	if p.Studs ~= false then
		artLayer(header, tokens.Surface, "StudTile", radius, face)
	end
	if p.Gloss ~= false then
		artLayer(header, tokens.Surface, "GlossStripe", radius, face)
	end
	local hasSlot = p.IconKey ~= nil or p.IconSlot == true
	if hasSlot then
		iconSlot(
			header,
			p.IconKey,
			LEFT_MIDDLE,
			UDim2.fromScale(tokens.IconInset, middle),
			tokens.IconHeight
		)
	end
	local inset = if hasSlot then tokens.TitleInsetWithIcon else tokens.TitleInset
	UIKit.ThickText(
		header,
		merge({
			Name = "Title",
			AnchorPoint = LEFT_MIDDLE,
			FontKey = "Title",
			Position = UDim2.fromScale(inset, middle),
			Size = UDim2.fromScale(tokens.TitleWidth, tokens.TitleHeight),
			SizeTier = "Title",
			Text = p.Title or "",
			TextXAlignment = Enum.TextXAlignment.Left,
		}, p.TitleProps)
	)
	if parent then
		header.Parent = parent
	end
	return header
end

--[[
	The big SHOP / CLOSE block. Props: Title, GradientKey (HeaderRed for CLOSE, for its dark lip),
	TitleProps, IconKey or IconSlot = true, Clickable = true (a TextButton with the 44 px minimum
	and press feedback), Halftone = false, Gloss = false. Children: UICorner, Border, UIGradient,
	HalftoneOverlay, GlossStripe, Icon, Title.
]]
function UIKit.Banner(parent: Instance?, props: Props?): GuiObject
	local p: Props = props or {}
	local tokens = Theme.Kit.Banner
	local radius = Theme.Corners.Banner
	local face = faceShare(tokens)
	local middle = faceMiddle(tokens)
	local defaults: Props = { Name = "Banner", BorderSizePixel = 0, Size = tokens.Size }
	if p.Clickable then
		defaults.AutoButtonColor = true
		defaults.Text = ""
	end
	local banner: GuiObject = UI.Make(
		if p.Clickable then "TextButton" else "Frame",
		instanceProps(defaults, p),
		{ UI.Corner(radius), border(Theme.Strokes.Border.Banner) }
	)
	paint(banner, p.GradientKey or tokens.GradientKey, tokens.LipLight, tokens.LipDark)
	if p.Halftone ~= false then
		artLayer(banner, tokens.Surface, "Halftone", radius, face)
	end
	if p.Gloss ~= false then
		artLayer(banner, tokens.Surface, "GlossStripe", radius, face)
	end
	local hasSlot = p.IconKey ~= nil or p.IconSlot == true
	if hasSlot then
		iconSlot(
			banner,
			p.IconKey,
			RIGHT_MIDDLE,
			UDim2.fromScale(1 - tokens.IconInset, middle),
			tokens.IconHeight
		)
	end
	UIKit.ThickText(
		banner,
		merge({
			Name = "Title",
			AnchorPoint = LEFT_MIDDLE,
			FontKey = "Title",
			Position = UDim2.fromScale(tokens.TitleInset, middle),
			Size = UDim2.fromScale(
				if hasSlot then tokens.TitleWidthWithIcon else 1 - 2 * tokens.TitleInset,
				tokens.TitleHeight
			),
			SizeTier = "Hero",
			Text = p.Title or "",
		}, p.TitleProps)
	)
	if p.Clickable then
		minTouch().Parent = banner
		finishButton(banner :: any, parent)
	elseif parent then
		banner.Parent = parent
	end
	return banner
end

--[[
	Props: GradientKey, Surface ("CardStudded" by default, "CardHalftone", or false for none),
	Rays = true, Spin = false (still rays), RayProps, GhostIconKey, GhostProps. Parent content
	directly on the returned card, at the default ZIndex: overlays, the ghost icon and rays live in
	a clipped child frame named Layers that sits underneath it.
	Children: UICorner, Border, UIGradient, Layers (overlays, GhostIcon, RayBurst).
]]
function UIKit.Card(parent: Instance?, props: Props?): Frame
	local p: Props = props or {}
	local tokens = Theme.Kit.Card
	local radius = Theme.Corners.Card
	local card: Frame = UI.Make(
		"Frame",
		instanceProps({ Name = "Card", BorderSizePixel = 0, Size = tokens.Size }, p),
		{ UI.Corner(radius), border(Theme.Strokes.Border.Card) }
	)
	paint(card, p.GradientKey or tokens.GradientKey)

	local layers: Frame = UI.Make("Frame", {
		Name = "Layers",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = FULL,
		ZIndex = Theme.Layers.Decor,
	})
	local surface = if p.Surface == nil then tokens.Surface else p.Surface
	if surface then
		UIKit.Overlays(layers, surface, radius)
	end
	if p.GhostIconKey then
		local ghost = tokens.Ghost
		local icon = UI.Make(
			"ImageLabel",
			merge({
				Name = "GhostIcon",
				BackgroundTransparency = 1,
				ImageTransparency = ghost.Transparency,
				Position = ghost.Position,
				Rotation = ghost.Rotation,
				ScaleType = Enum.ScaleType.Fit,
				Size = ghost.Size,
				ZIndex = Theme.Layers.GhostIcon,
				Parent = layers,
			}, p.GhostProps)
		)
		UIKit.SetIcon(icon, p.GhostIconKey)
	end
	if p.Rays then
		UIKit.RayBurst(layers, merge({ Spin = p.Spin }, p.RayProps))
	end
	if #layers:GetChildren() > 0 then
		layers.Parent = card
	else
		layers:Destroy()
	end

	if parent then
		card.Parent = parent
	end
	return card
end

-- A button with no Icon child is not a kit price button, so its saved layout stays.
local function layoutPriceLabel(button: Instance, hasIcon: boolean)
	local label = button:FindFirstChild("Label")
	if button:FindFirstChild("Icon") and label and label:IsA("GuiObject") then
		local tokens = Theme.Kit.Price
		local inset = if hasIcon then tokens.LabelInsetWithIcon else tokens.LabelInset
		label.Position = UDim2.fromScale(inset, faceMiddle(tokens))
		label.Size = UDim2.fromScale(1 - inset - tokens.LabelInset, tokens.LabelHeight)
	end
end

-- Sets a kit PriceButton's Amount and icon together, re-centring the text when the icon goes
-- away. "" as the key means no icon, as on an EQUIP button.
function UIKit.SetPrice(button: Instance?, amount: string | number, iconKey: string?)
	if not button then
		return
	end
	UIKit.SetText(button:FindFirstChild("Label"), amount)
	local hasIcon = UIKit.SetIcon(button:FindFirstChild("Icon"), iconKey)
	layoutPriceLabel(button, hasIcon)
end

--[[
	Props: Amount, IconKey (default Theme.Kit.Price.DefaultIconKey, "" for none), State (a
	Theme.ButtonStates row), Studs = false, LabelProps (text look only: SetPrice owns the label's
	Position and Size). Set the text later with SetPrice or SetText on Label.
	Children: UICorner, Border, UISizeConstraint, UIGradient, StudOverlay, Icon, Label.
]]
function UIKit.PriceButton(parent: Instance?, props: Props?): TextButton
	local p: Props = props or {}
	local tokens = Theme.Kit.Price
	local radius = Theme.Corners.Button
	local button: TextButton = UI.Make(
		"TextButton",
		instanceProps({
			Name = "PriceButton",
			AnchorPoint = CENTER,
			AutoButtonColor = true,
			BorderSizePixel = 0,
			Position = MIDDLE,
			Size = tokens.Size,
			Text = "",
		}, p),
		{ UI.Corner(radius), border(Theme.Strokes.Border.Button), minTouch() }
	)
	if p.Studs ~= false then
		artLayer(button, tokens.Surface, "StudTile", radius, faceShare(tokens))
	end
	-- The icon sits just left of the text's centre, so the pair reads as one centred price.
	local labelCentre = (tokens.LabelInsetWithIcon + 1 - tokens.LabelInset) / 2
	iconSlot(
		button,
		"",
		RIGHT_MIDDLE,
		UDim2.new(labelCentre, -tokens.IconGapPx, faceMiddle(tokens), 0),
		tokens.IconHeight
	)
	local label = UIKit.ThickText(
		button,
		merge({
			Name = "Label",
			AnchorPoint = LEFT_MIDDLE,
			SizeTier = "Body",
		}, p.LabelProps)
	)
	local textSize = label:FindFirstChildOfClass("UITextSizeConstraint")
	if textSize then
		textSize.MaxTextSize = tokens.TextMax
	end
	UIKit.SetPrice(
		button,
		if p.Amount == nil then "" else p.Amount,
		p.IconKey or tokens.DefaultIconKey
	)
	UIKit.SetButtonState(button, p.State or tokens.DefaultState)
	finishButton(button, parent)
	return button
end

--[[
	Red rounded X, named CloseButton by default, at the parent's top right unless Position says
	otherwise. Props: LabelProps. Children: UICorner, Border, UISizeConstraint, UIGradient, Label.
]]
function UIKit.CloseX(parent: Instance?, props: Props?): TextButton
	local p: Props = props or {}
	local tokens = Theme.Kit.Close
	local button: TextButton = UI.Make(
		"TextButton",
		instanceProps({
			Name = "CloseButton",
			AnchorPoint = TOP_RIGHT,
			AutoButtonColor = true,
			BorderSizePixel = 0,
			Position = tokens.Position,
			Size = tokens.Size,
			Text = "",
		}, p),
		{ UI.Corner(Theme.Corners.Close), border(Theme.Strokes.Border.Close), minTouch() }
	)
	paint(button, tokens.GradientKey, tokens.LipLight, tokens.LipDark)
	UIKit.ThickText(
		button,
		merge({
			Name = "Label",
			AnchorPoint = CENTER,
			Position = UDim2.fromScale(0.5, faceMiddle(tokens)),
			Size = UDim2.fromScale(1, tokens.LabelHeight),
			SizeTier = "Body",
			Text = tokens.Glyph,
		}, p.LabelProps)
	)
	finishButton(button, parent)
	return button
end

-- ─── Studio's checks and stills ────────────────────────────────────────────

-- What is live right now.
function UIKit.MotionDebug(): { [string]: any }
	local hovering, phases, lifted, dead, binds, liftCount = 0, {}, {}, 0, 0, 0
	for _ in hovered do
		hovering += 1
	end
	for _ in deadGuis do
		dead += 1
	end
	for _ in hoverBinds do
		binds += 1
	end
	for gui, lift in lifts do
		liftCount += 1
		if lift.Scale.Scale ~= lift.Rest and gui.Parent then
			lifted[gui.Name] = lift.Scale.Scale
		end
	end
	for panel, state in panelStates do
		phases[panel.Name] = state.Phase
	end
	local running = 0
	for _ in staggers do
		running += 1
	end
	return {
		tweens = tweensRunning,
		started = tweensStarted,
		hovering = hovering,
		watching = hoverWatch ~= nil,
		binds = binds,
		lifts = liftCount,
		lifted = lifted,
		ticks = hoverTicks,
		phases = phases,
		dead = dead,
		staggers = running,
		staggersStarted = staggersStarted,
		lastStagger = lastStagger,
		ghosts = ghostsLive,
		spins = spinCount,
		slow = slowdown,
		reduced = UIKit.Reduced(),
	}
end

-- The scale record of one gui: rest, hover and what it reads now.
function UIKit.LiftDebug(gui: GuiObject): { [string]: any }?
	local lift = lifts[gui]
	if not lift then
		return nil
	end
	return {
		rest = lift.Rest,
		scale = lift.Scale.Scale,
		hover = lift.HoverBy,
		pressed = lift.Pressed,
		pulsing = lift.Pulsing,
		beat = lift.Beat ~= nil,
	}
end

-- Every motion here takes this many times as long, so a still can catch it.
function UIKit._SetSlowdown(times: number)
	assert(RunService:IsStudio(), "UIKit._SetSlowdown is Studio only")
	slowdown = times
end

function UIKit._SetReduced(on: boolean)
	assert(RunService:IsStudio(), "UIKit._SetReduced is Studio only")
	forcedReduced = on
	resyncBeats()
end

-- Who hears _SetTouch: TouchActions shows its buttons on a PC while a check forces touch.
local touchListeners: { (boolean) -> () } = {}

function UIKit._SetTouch(on: boolean)
	assert(RunService:IsStudio(), "UIKit._SetTouch is Studio only")
	forcedTouch = on
	for _, listener in table.clone(touchListeners) do
		task.spawn(listener, on)
	end
end

-- Calls listener(forced) now, then each time a Studio check calls _SetTouch. Outside Studio it is never called again.
-- Returns what stops it.
function UIKit.WatchTouchForced(listener: (boolean) -> ()): () -> ()
	table.insert(touchListeners, listener)
	listener(forcedTouch)
	return function()
		local index = table.find(touchListeners, listener)
		if index then
			table.remove(touchListeners, index)
		end
	end
end

-- The phone layout on any viewport (true), kept off (false), or the viewport's to decide again (nil).
function UIKit._SetPhone(on: boolean?)
	assert(RunService:IsStudio(), "UIKit._SetPhone is Studio only")
	forcedPhone = on
	if phoneWatching then
		phoneCheck()
	end
end

-- A check's control: one rule off.
-- A scroller of automatic-height rows. AutomaticCanvasSize counts such a row short, so the list could not scroll to its end;
-- the canvas follows its list's own measure instead. Both paths use this: the rows measure short with Polish off too.
local canvasFits: { () -> () } = {}

function UIKit.FitCanvas(scroll: ScrollingFrame)
	local list = scroll:FindFirstChildWhichIsA("UIGridStyleLayout")
	if not list then
		return
	end
	local function fit()
		if broken.AutoCanvas then
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.CanvasSize = UDim2.new()
			return
		end
		-- The measure is in screen pixels, and an opening panel's scale is in it. The canvas is not scaled.
		local scale = 1
		local at: Instance? = scroll
		while at and not at:IsA("LayerCollector") do
			local uiScale = at:FindFirstChildOfClass("UIScale")
			if uiScale and uiScale.Scale > 0 then
				scale *= uiScale.Scale
			end
			at = at.Parent
		end
		local padding = scroll:FindFirstChildOfClass("UIPadding")
		local extra = if padding
			then padding.PaddingTop.Offset + padding.PaddingBottom.Offset
			else 0
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
		scroll.CanvasSize = UDim2.fromOffset(0, list.AbsoluteContentSize.Y / scale + extra)
	end
	table.insert(canvasFits, fit)
	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	fit()
end

function UIKit._Break(name: string, on: boolean)
	assert(RunService:IsStudio(), "UIKit._Break is Studio only")
	broken[name] = if on then true else nil
	for _, fit in canvasFits do
		fit()
	end
end

-- Whether a check's control has a rule off, for the rule that lives in another script. Always false on a live client.
function UIKit.Broken(name: string): boolean
	return broken[name] == true
end

-- A hover's way in, for the tick's gap.
function UIKit._EnterHover(gui: GuiObject)
	assert(RunService:IsStudio(), "UIKit._EnterHover is Studio only")
	enterHover(gui)
end

-- Ends everything now, as if it had run its course: for the older checks that read a state one frame after asking for it.
function UIKit._Settle()
	assert(RunService:IsStudio(), "UIKit._Settle is Studio only")
	for owner in staggers do
		finishStagger(owner)
	end
	for _, state in panelStates do
		if state.Phase == "Leaving" then
			finishLeave(state)
		elseif state.Phase == "Open" then
			state.Token += 1
			poseRest(state)
		end
	end
	for scrim, state in scrimStates do
		state.Token += 1
		scrim.Visible = state.Shown
		scrim.BackgroundTransparency = state.Rest
		if scrim:IsA("GuiButton") then
			scrim.Active = true
		end
	end
	for page in pageGhosts do
		UIKit.PageBack(page)
		page.Visible = false
	end
end

return UIKit
