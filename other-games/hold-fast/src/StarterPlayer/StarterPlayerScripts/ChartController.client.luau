--!strict
-- ChartController [cycle 12]: the chart beacon, client-only and 0 parts. PlayerGui.ChartBeacon rides an
-- Attachment under Terrain (the ShipwrightController pattern: beaconPoint() and its beacon.Adornee wiring), so streaming never
-- hides it. It shows the map glyph over the board while ChartState is "Open" (and DataState Ready), an X
-- over the held map's mound while ChartState is "Held", and nothing otherwise. It reads the player
-- attributes ChartState, ChartPoint and DataState (ChartService and PlayerData write them); it fires no
-- remote and never touches a prompt's Enabled (HudController and ShipwrightController write it).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))

local BEACON_NAME = "ChartBeacon"
local GLYPH_NAME = "Glyph"
local POINT_NAME = "ChartBeaconPoint"
local MAP_GLYPH = "🗺" -- the Build Order step-0a capture's choice (🗺, 🗺️ or 📜, or "" when none renders)
local X_GLYPH = "X" -- ASCII: safe in GothamBold (never U+2715)
local STATE_OPEN, STATE_HELD, DATA_READY, DATA_LOADING = "Open", "Held", "Ready", "Loading"
local CHART_STATE_ATTRIBUTE = "ChartState" -- ChartService: "", "Open", "Held" or "Done"
local CHART_POINT_ATTRIBUTE = "ChartPoint" -- ChartService: the held map's mound position, or nil
local DATA_STATE_ATTRIBUTE = "DataState" -- PlayerData

local localPlayer = Players.LocalPlayer
local beacon = localPlayer:WaitForChild("PlayerGui"):WaitForChild(BEACON_NAME)
assert(beacon:IsA("BillboardGui"), "ChartController: PlayerGui.ChartBeacon is not a BillboardGui")
local glyph = beacon:WaitForChild(GLYPH_NAME)
assert(glyph:IsA("TextLabel"), "ChartController: ChartBeacon.Glyph is not a TextLabel")
local mapColor = glyph.TextColor3 -- the Edit colour (#FFFFFF, UI Brief; the ui-designer never changes it)
local stroke = glyph:FindFirstChildOfClass("UIStroke") -- on for the X only; the map glyph shows plain
local xColor = Color3.fromHex(Balance.Charts.XColorHex)

-- The beacon's anchor: a local Attachment under Terrain (whose frame is the world), found or made once.
local function beaconPoint(): Attachment
	local terrain = workspace.Terrain
	local existing = terrain:FindFirstChild(POINT_NAME)
	if existing and existing:IsA("Attachment") then
		return existing
	end
	local created = Instance.new("Attachment")
	created.Name = POINT_NAME
	created.Parent = terrain
	return created
end

local point = beaconPoint()
beacon.Size = UDim2.fromOffset(Balance.Charts.BeaconSizePx, Balance.Charts.BeaconSizePx)
beacon.MaxDistance = Balance.Charts.BeaconMaxStuds
beacon.Adornee = point

local function refresh()
	local state = localPlayer:GetAttribute(CHART_STATE_ATTRIBUTE)
	local dataState = localPlayer:GetAttribute(DATA_STATE_ATTRIBUTE)
	local chartPoint = localPlayer:GetAttribute(CHART_POINT_ATTRIBUTE)
	local wanted = false
	if state == STATE_OPEN and dataState == DATA_READY then
		point.Position = Balance.Charts.BoardBeaconPosition
		glyph.Text = MAP_GLYPH
		glyph.TextColor3 = mapColor
		if stroke then
			stroke.Enabled = false
		end
		wanted = MAP_GLYPH ~= ""
	elseif
		state == STATE_HELD
		and dataState ~= DATA_LOADING
		and typeof(chartPoint) == "Vector3"
	then
		point.Position = chartPoint + Vector3.new(0, Balance.Charts.XLiftStuds, 0)
		glyph.Text = X_GLYPH
		glyph.TextColor3 = xColor
		if stroke then
			stroke.Enabled = true
		end
		wanted = true
	end
	if beacon.Enabled ~= wanted then
		beacon.Enabled = wanted
	end
end

localPlayer.AttributeChanged:Connect(function(name: string)
	if
		name == CHART_STATE_ATTRIBUTE
		or name == CHART_POINT_ATTRIBUTE
		or name == DATA_STATE_ATTRIBUTE
	then
		refresh()
	end
end)
refresh()
