<!-- Filed by the Game Master from luau-scripter's hand-back (offline preparation; nothing written to Studio), 2026-11-14. -->

# R2-S10-OUTFITGAP fix, prepared offline

- SkinLayout 4222/1395857246 -> 5266/3018029677 (2 edits); CharacterSkin 11797/2108243804 -> 13566/2026979326 (7 edits); WardrobeStage 41061/1856876967 -> 41215/2138928853 (1 edit). Edit lists and full new Sources in the session scratchpad s10-outfitgap/ (edits/*.edits.json, new/). StyLua 2.5.2 clean, Selene 0.29.0 0/0/0, dry mirror-gate on a scratch copy 0 findings (schema-guard v3 hash unchanged).
- Gating: OUTFIT_NAME and KIT_PART are nil unless Theme.KitArt.Enabled, so a live client returns at outfitParts' first line and onChild's widened condition never matches; WardrobeStage's new branch also checks Theme.KitArt.Enabled.
- Test plan after applying: the diagnosis's confirming test (hide the Torso's VW_Skin Left/Right/Back; garment colour = confirmed), the face reading with and without an outfit (Torso empty, arms keep Back/Bottom/Front/outer, legs empty; 18 fewer Skin Textures, no Band; count returns exactly when removed), LoadCharacter and room try-on controls, and stills (hub rear three-quarter Scout and Tank, room Back shot Tank, Knight front, one at 30 studs).
- Harness impact: only WardrobeProbe C152Hair counts skin Textures (Hair layer, scratch rig without an outfit): unaffected. Ad hoc CharacterSkin.Count readings of 37 assume no outfit.
- For review: the team Band no longer draws on an outfit wearer's torso (it only showed through the thin sides before); leg Bottom relies on every outfit leg ending in a boot sole.

```diff
--- base/SkinLayout.luau	2026-11-13 19:16:32.497047000 -0500
+++ new/SkinLayout.luau	2026-11-13 19:20:02.075788700 -0500
@@ -57,6 +57,17 @@
 	["Left Leg"] = { Top = true },
 } :: { [string]: { [string]: boolean } }
 
+-- Faces a worn kit outfit piece covers (R2-S10-OUTFITGAP). A Texture draws through a garment's thin sides (0.003-0.012
+-- studs proud), so CharacterSkin paints no Skin or Band there while Theme.KitArt is on and a piece sits on the part.
+-- A sleeve keeps its arm's front, back and outer side: the hand shows below the cuff.
+SkinLayout.HiddenUnderOutfit = {
+	Torso = { Front = true, Back = true, Left = true, Right = true },
+	["Right Arm"] = { Left = true, Top = true },
+	["Left Arm"] = { Right = true, Top = true },
+	["Right Leg"] = { Front = true, Back = true, Left = true, Right = true, Bottom = true },
+	["Left Leg"] = { Front = true, Back = true, Left = true, Right = true, Bottom = true },
+} :: { [string]: { [string]: boolean } }
+
 SkinLayout.Grids = {
 	Skin = Vector2.new(8, 8),
 	Band = Vector2.new(1, 1),
@@ -74,6 +85,12 @@
 	return hidden ~= nil and hidden[face.Name] == true
 end
 
+-- Whether a worn outfit piece on `partName` covers `face` (CharacterSkin asks only for parts under one).
+function SkinLayout.IsHiddenUnderOutfit(partName: string, face: Enum.NormalId): boolean
+	local hidden = SkinLayout.HiddenUnderOutfit[partName]
+	return hidden ~= nil and hidden[face.Name] == true
+end
+
 -- The cell a part face reads in an atlas of `kind`, or nil when that kind has none.
 function SkinLayout.Region(kind: string, partName: string, face: Enum.NormalId): Region?
 	local grid = SkinLayout.Grids[kind]
--- base/CharacterSkin.luau	2026-11-13 19:16:32.514616900 -0500
+++ new/CharacterSkin.luau	2026-11-13 19:20:37.126894500 -0500
@@ -14,6 +14,9 @@
 	or a rim; Theme.Polish only), gets no hair on HairHiddenUnderHat faces. With Theme.KitArt on, a kit hat
 	whose KitHidesHair attribute is false (a crown, a halo) leaves the hair on; a hat with no such attribute
 	(every voxel hat) hides it as before (Slice 10 decision 12).
+	With Theme.KitArt on, a worn kit outfit (Cosmetic_Outfit) takes the Skin and Band layers off the
+	SkinLayout.HiddenUnderOutfit faces of every part one of its pieces sits on (its KitPart): a Texture
+	draws through the garment's thin sides (R2-S10-OUTFITGAP). With the switch off every face is painted.
 	All crop math lives in Shared.SkinLayout.
 
 	Textures exist only within SkinDistance of the camera or the local character
@@ -46,6 +49,10 @@
 local KIT_HIDES_HAIR: string? = if Theme.KitArt.Enabled
 	then Theme.KitArt.Attributes.HidesHair
 	else nil
+-- A worn kit outfit and the attribute naming the rig part each piece sits on (Theme.KitArt only). Nil with the switch
+-- off, and then no outfit is looked for and every face keeps its skin and band.
+local OUTFIT_NAME: string? = if Theme.KitArt.Enabled then Theme.Wardrobe.Wear.OutfitName else nil
+local KIT_PART: string? = if Theme.KitArt.Enabled then Theme.KitArt.Attributes.Part else nil
 
 type Painted = { Texture: Texture, Color: Color3 }
 type Tracked = {
@@ -96,9 +103,31 @@
 	end
 end
 
+-- The rig parts a worn kit outfit's pieces sit on (each piece's KitPart), or nil: no outfit, or the switch off.
+local function outfitParts(model: Model): { [string]: boolean }?
+	if not OUTFIT_NAME or not KIT_PART then
+		return nil
+	end
+	local outfit = model:FindFirstChild(OUTFIT_NAME)
+	if not outfit then
+		return nil
+	end
+	local parts: { [string]: boolean } = {}
+	for _, inst in outfit:GetDescendants() do
+		if inst:IsA("BasePart") then
+			local partName = inst:GetAttribute(KIT_PART)
+			if type(partName) == "string" then
+				parts[partName] = true
+			end
+		end
+	end
+	return if next(parts) ~= nil then parts else nil
+end
+
 --[[
 	One layer over every face it has a cell for. The Texture is fully set up
 	before it is parented, and its crop always comes from SkinLayout.Crop.
+	`outfit` (outfitParts) leaves the faces a worn outfit piece covers bare.
 ]]
 local function paintLayer(
 	model: Model,
@@ -106,7 +135,8 @@
 	image: string?,
 	color: Color3,
 	out: { Painted },
-	skipFaces: { [string]: boolean }?
+	skipFaces: { [string]: boolean }?,
+	outfit: { [string]: boolean }?
 )
 	if not image then
 		return
@@ -114,9 +144,13 @@
 	for partName in SkinLayout.PartIndex do
 		local part = model:FindFirstChild(partName)
 		if part and part:IsA("BasePart") then
+			local covered = outfit ~= nil and outfit[partName] == true
 			for _, face in SkinLayout.FaceOrder do
 				local region = SkinLayout.Region(kind, partName, face)
 				local skipped = skipFaces ~= nil and skipFaces[face.Name] == true
+				if covered and SkinLayout.IsHiddenUnderOutfit(partName, face) then
+					skipped = true
+				end
 				if region and not skipped and not SkinLayout.IsHidden(partName, face) then
 					local crop = SkinLayout.Crop(region, SkinLayout.FaceSize(part.Size, face))
 					local texture = Instance.new("Texture")
@@ -153,13 +187,14 @@
 	local out: { Painted } = {}
 	local statue = model:GetAttribute("Statue") == true
 	local base = if statue then LOOKS.StatueTint else WHITE
-	paintLayer(model, "Skin", carrier("Skin", stringAttr(model, "LookSkin")), base, out)
+	local worn = outfitParts(model) -- nil with Theme.KitArt off
+	paintLayer(model, "Skin", carrier("Skin", stringAttr(model, "LookSkin")), base, out, nil, worn)
 	local hairSkip = if hidesHair(model) then LOOKS.HairHiddenUnderHat else nil
 	paintLayer(model, "Hair", carrier("Hair", stringAttr(model, "LookHair")), base, out, hairSkip)
 	paintLayer(model, "Eyes", carrier("Eyes", stringAttr(model, "LookEyes")), base, out)
 	local team = model:GetAttribute("TeamColor")
 	if typeof(team) == "Color3" then
-		paintLayer(model, "Band", carrier("Band", LOOKS.BandCarrier), team, out)
+		paintLayer(model, "Band", carrier("Band", LOOKS.BandCarrier), team, out, nil, worn)
 	end
 	if statue then
 		for partName in SkinLayout.PartIndex do
@@ -281,9 +316,10 @@
 	for _, name in WATCHED do
 		table.insert(entry.Connections, model:GetAttributeChangedSignal(name):Connect(queueRepaint))
 	end
-	-- A hat, or a gear head piece, arriving or going changes which faces get hair.
+	-- A hat, or a gear head piece, arriving or going changes which faces get hair; a kit outfit (Theme.KitArt only),
+	-- which faces get skin and band.
 	local function onChild(child: Instance)
-		if child.Name == LOOKS.HatName or child.Name == GEAR_HEAD then
+		if child.Name == LOOKS.HatName or child.Name == GEAR_HEAD or child.Name == OUTFIT_NAME then
 			queueRepaint()
 		end
 	end
--- base/WardrobeStage.luau	2026-11-13 19:16:32.534754800 -0500
+++ new/WardrobeStage.luau	2026-11-13 19:21:36.251827100 -0500
@@ -500,6 +500,8 @@
 			if s.MatchLook then
 				ClassGear.Dress(clone, s.MatchLook) -- a hat skips the gear's head pieces
 			end
+		elseif slot == "Outfit" and Theme.KitArt.Enabled then
+			CharacterSkin.Apply(clone) -- no skin or band under the outfit's thin sides (R2-S10-OUTFITGAP)
 		end
 	elseif slot == "NameColor" or slot == "Title" then
 		buildTag(s, tagSpecFor(s), s.Vip)
```

## Fix round 1 (review luau-reviewer-s10-outfitgap-prep.md folded in; offline, 2026-11-14)

- Theme 75422/4294732898 -> 75538/2277711711 (1 edit: KitArt.Attributes.Culled = "KitCulled"); SkinLayout -> 5353/133498875 (legs keep Bottom); AnimationPlayer 75088/1514181348 -> 75530/602696350 (4 edits: OUTFIT_CULLED; the cull sets the mark, uncull clears it; KIT_ON only); CharacterSkin -> 15312/1246779321 (outfitParts ignores a culled outfit; watchOutfit connects the newest outfit's DescendantAdded and KitCulled signal, replacing the previous outfit's two connections; switch off: exactly today's ChildAdded listener); WardrobeStage 41215/2138928853 (unchanged). Write order: Theme, SkinLayout, AnimationPlayer, CharacterSkin, WardrobeStage.
- StyLua and Selene clean on all five; edit lists replay byte for byte; dry mirror-gate 0 findings (schema-guard v3 unchanged).
- Updated test plan: confirm the cause first; face reading with the outfit (Torso empty, arms Back/Bottom/Front/outer, legs Bottom only; 16 fewer Skin Textures); phone-cull probe at 100 and 60 studs and a PC control; streamed-pieces probe; stills incl. one at about 100 studs.

```diff
diff --git a/base/AnimationPlayer.luau b/new/AnimationPlayer.luau
index 0c54e8d..06aaac2 100644
--- a/base/AnimationPlayer.luau
+++ b/new/AnimationPlayer.luau
@@ -55,8 +55,9 @@
 	camera or off screen, steps at LowEndRate of the frames on a low-end device, and in the hub and the dressing room
 	(no Mode on the local player) sways gently at a stand. A hat's HatSpin turns and the Anim.KitMythic.Loops parts
 	pulse; beyond KitMythic.RangeStuds, off screen and on a low-end device they rest at the template's look. On a phone
-	another rig's Cosmetic_Outfit is not drawn beyond Anim.KitOutfit.PhoneCullStuds; never the local rig's. A cape
-	with no rows (every voxel cape) takes the rigid path unchanged.
+	another rig's Cosmetic_Outfit is not drawn beyond Anim.KitOutfit.PhoneCullStuds; never the local rig's. A culled
+	outfit carries Theme.KitArt.Attributes.Culled (true) until it is drawn again, so CharacterSkin paints the skin under
+	it. A cape with no rows (every voxel cape) takes the rigid path unchanged.
 	API: DebugWear(model) -> { hem, rows, rowAngles, weights, spinDeg, loops, cull, capeLive, mythicLive }?. Studio
 	only: _SetCapeIdle(on?) (false: no idle sway, true: always, nil: the hub rule), _SetMythicRange(studs?) (nil: the
 	Config row).
@@ -111,6 +112,7 @@ local KIT_JOINTS = Theme.KitArt.Joints
 local KIT_ATTRIBUTES = Theme.KitArt.Attributes
 local CAPE_MODEL = Theme.Wardrobe.Wear.CapeName
 local OUTFIT_MODEL = Theme.Wardrobe.Wear.OutfitName
+local OUTFIT_CULLED = KIT_ATTRIBUTES.Culled
 local HAT_MODEL: string = Config.Meta.Character.HatName
 local HUB_MODE_ATTRIBUTE = "Mode" -- nil on the local player in the hub and the dressing room, as chooseIdle reads it
 local HEM_WALK_SPEED = Config.Character.WalkSpeed
@@ -1109,6 +1111,10 @@ local function uncullOutfit(wear: WearState)
 		part.LocalTransparencyModifier = 0
 	end
 	table.clear(wear.OutfitParts)
+	local outfit = wear.OutfitModel
+	if wear.Culled and outfit then
+		outfit:SetAttribute(OUTFIT_CULLED, nil) -- drawn again: CharacterSkin takes the skin off its faces
+	end
 	wear.Culled = false
 end
 
@@ -1131,6 +1137,7 @@ local function applyOutfitCull(rig: Rig, wear: WearState, distance: number)
 				table.insert(wear.OutfitParts, inst)
 			end
 		end
+		outfit:SetAttribute(OUTFIT_CULLED, true) -- not drawn: CharacterSkin paints the skin under it
 	end
 	wear.Culled = cull
 end
diff --git a/base/CharacterSkin.luau b/new/CharacterSkin.luau
index 5fd763f..dd27a32 100644
--- a/base/CharacterSkin.luau
+++ b/new/CharacterSkin.luau
@@ -14,6 +14,11 @@
 	or a rim; Theme.Polish only), gets no hair on HairHiddenUnderHat faces. With Theme.KitArt on, a kit hat
 	whose KitHidesHair attribute is false (a crown, a halo) leaves the hair on; a hat with no such attribute
 	(every voxel hat) hides it as before (Slice 10 decision 12).
+	With Theme.KitArt on, a worn kit outfit (Cosmetic_Outfit) takes the Skin and Band layers off the
+	SkinLayout.HiddenUnderOutfit faces of every part one of its pieces sits on (its KitPart): a Texture
+	draws through the garment's thin sides (R2-S10-OUTFITGAP). An outfit the phone cull hides (its KitCulled,
+	set by AnimationPlayer) counts as not worn; pieces that stream in later and the cull mark both repaint.
+	With the switch off every face is painted and nothing here watches an outfit.
 	All crop math lives in Shared.SkinLayout.
 
 	Textures exist only within SkinDistance of the camera or the local character
@@ -46,6 +51,11 @@ local GEAR_HIDES_HAIR: string? = if GEAR then GEAR.HidesHairAttribute else nil
 local KIT_HIDES_HAIR: string? = if Theme.KitArt.Enabled
 	then Theme.KitArt.Attributes.HidesHair
 	else nil
+-- A worn kit outfit, the attribute naming the rig part each piece sits on, and the phone cull's mark (Theme.KitArt
+-- only). Nil with the switch off, and then no outfit is looked for and every face keeps its skin and band.
+local OUTFIT_NAME: string? = if Theme.KitArt.Enabled then Theme.Wardrobe.Wear.OutfitName else nil
+local KIT_PART: string? = if Theme.KitArt.Enabled then Theme.KitArt.Attributes.Part else nil
+local OUTFIT_CULLED: string? = if Theme.KitArt.Enabled then Theme.KitArt.Attributes.Culled else nil
 
 type Painted = { Texture: Texture, Color: Color3 }
 type Tracked = {
@@ -96,9 +106,32 @@ local function clear(model: Model)
 	end
 end
 
+-- The rig parts a worn kit outfit's pieces sit on (each piece's KitPart), or nil: no outfit, one the phone cull
+-- hides (AnimationPlayer marks it KitCulled), or the switch off.
+local function outfitParts(model: Model): { [string]: boolean }?
+	if not OUTFIT_NAME or not KIT_PART or not OUTFIT_CULLED then
+		return nil
+	end
+	local outfit = model:FindFirstChild(OUTFIT_NAME)
+	if not outfit or outfit:GetAttribute(OUTFIT_CULLED) == true then
+		return nil
+	end
+	local parts: { [string]: boolean } = {}
+	for _, inst in outfit:GetDescendants() do
+		if inst:IsA("BasePart") then
+			local partName = inst:GetAttribute(KIT_PART)
+			if type(partName) == "string" then
+				parts[partName] = true
+			end
+		end
+	end
+	return if next(parts) ~= nil then parts else nil
+end
+
 --[[
 	One layer over every face it has a cell for. The Texture is fully set up
 	before it is parented, and its crop always comes from SkinLayout.Crop.
+	`outfit` (outfitParts) leaves the faces a worn outfit piece covers bare.
 ]]
 local function paintLayer(
 	model: Model,
@@ -106,7 +139,8 @@ local function paintLayer(
 	image: string?,
 	color: Color3,
 	out: { Painted },
-	skipFaces: { [string]: boolean }?
+	skipFaces: { [string]: boolean }?,
+	outfit: { [string]: boolean }?
 )
 	if not image then
 		return
@@ -114,9 +148,13 @@ local function paintLayer(
 	for partName in SkinLayout.PartIndex do
 		local part = model:FindFirstChild(partName)
 		if part and part:IsA("BasePart") then
+			local covered = outfit ~= nil and outfit[partName] == true
 			for _, face in SkinLayout.FaceOrder do
 				local region = SkinLayout.Region(kind, partName, face)
 				local skipped = skipFaces ~= nil and skipFaces[face.Name] == true
+				if covered and SkinLayout.IsHiddenUnderOutfit(partName, face) then
+					skipped = true
+				end
 				if region and not skipped and not SkinLayout.IsHidden(partName, face) then
 					local crop = SkinLayout.Crop(region, SkinLayout.FaceSize(part.Size, face))
 					local texture = Instance.new("Texture")
@@ -153,13 +191,14 @@ local function paint(model: Model): { Painted }
 	local out: { Painted } = {}
 	local statue = model:GetAttribute("Statue") == true
 	local base = if statue then LOOKS.StatueTint else WHITE
-	paintLayer(model, "Skin", carrier("Skin", stringAttr(model, "LookSkin")), base, out)
+	local worn = outfitParts(model) -- nil with Theme.KitArt off
+	paintLayer(model, "Skin", carrier("Skin", stringAttr(model, "LookSkin")), base, out, nil, worn)
 	local hairSkip = if hidesHair(model) then LOOKS.HairHiddenUnderHat else nil
 	paintLayer(model, "Hair", carrier("Hair", stringAttr(model, "LookHair")), base, out, hairSkip)
 	paintLayer(model, "Eyes", carrier("Eyes", stringAttr(model, "LookEyes")), base, out)
 	local team = model:GetAttribute("TeamColor")
 	if typeof(team) == "Color3" then
-		paintLayer(model, "Band", carrier("Band", LOOKS.BandCarrier), team, out)
+		paintLayer(model, "Band", carrier("Band", LOOKS.BandCarrier), team, out, nil, worn)
 	end
 	if statue then
 		for partName in SkinLayout.PartIndex do
@@ -281,14 +320,51 @@ local function track(model: Instance)
 	for _, name in WATCHED do
 		table.insert(entry.Connections, model:GetAttributeChangedSignal(name):Connect(queueRepaint))
 	end
-	-- A hat, or a gear head piece, arriving or going changes which faces get hair.
+	-- A hat, or a gear head piece, arriving or going changes which faces get hair; a kit outfit (Theme.KitArt only),
+	-- which faces get skin and band.
 	local function onChild(child: Instance)
-		if child.Name == LOOKS.HatName or child.Name == GEAR_HEAD then
+		if child.Name == LOOKS.HatName or child.Name == GEAR_HEAD or child.Name == OUTFIT_NAME then
 			queueRepaint()
 		end
 	end
-	table.insert(entry.Connections, model.ChildAdded:Connect(onChild))
+	-- A kit outfit's pieces that stream in after it, and the phone cull's mark on it, change which faces get skin
+	-- (Theme.KitArt only). Only the newest outfit is watched: the last one's two connections go when the next comes,
+	-- and every connection goes on untrack.
+	local outfitWatch: { RBXScriptConnection } = {}
+	local function watchOutfit(child: Instance)
+		if not OUTFIT_NAME or not OUTFIT_CULLED or child.Name ~= OUTFIT_NAME then
+			return
+		end
+		for _, connection in outfitWatch do
+			connection:Disconnect()
+			local index = table.find(entry.Connections, connection)
+			if index then
+				table.remove(entry.Connections, index)
+			end
+		end
+		local onPiece = child.DescendantAdded:Connect(function(inst: Instance)
+			if inst:IsA("BasePart") then
+				queueRepaint()
+			end
+		end)
+		local onCull = child:GetAttributeChangedSignal(OUTFIT_CULLED):Connect(queueRepaint)
+		outfitWatch = { onPiece, onCull }
+		table.insert(entry.Connections, onPiece)
+		table.insert(entry.Connections, onCull)
+	end
+	local function onAdded(child: Instance)
+		onChild(child)
+		watchOutfit(child)
+	end
+	local added = if OUTFIT_NAME then onAdded else onChild -- the switch off: exactly today's listener
+	table.insert(entry.Connections, model.ChildAdded:Connect(added))
 	table.insert(entry.Connections, model.ChildRemoved:Connect(onChild))
+	if OUTFIT_NAME then
+		local worn = model:FindFirstChild(OUTFIT_NAME)
+		if worn then
+			watchOutfit(worn)
+		end
+	end
 end
 
 local function untrack(model: Instance)
diff --git a/base/SkinLayout.luau b/new/SkinLayout.luau
index 8876bf0..4610e20 100644
--- a/base/SkinLayout.luau
+++ b/new/SkinLayout.luau
@@ -57,6 +57,18 @@ SkinLayout.Hidden = {
 	["Left Leg"] = { Top = true },
 } :: { [string]: { [string]: boolean } }
 
+-- Faces a worn kit outfit piece covers (R2-S10-OUTFITGAP). A Texture draws through a garment's thin sides (0.003-0.012
+-- studs proud), so CharacterSkin paints no Skin or Band there while Theme.KitArt is on and a piece sits on the part.
+-- A sleeve keeps its arm's front, back and outer side: the hand shows below the cuff. A leg keeps its Bottom (the sole
+-- covers it; an outfit without one shows the skin there, not the flat leg colour).
+SkinLayout.HiddenUnderOutfit = {
+	Torso = { Front = true, Back = true, Left = true, Right = true },
+	["Right Arm"] = { Left = true, Top = true },
+	["Left Arm"] = { Right = true, Top = true },
+	["Right Leg"] = { Front = true, Back = true, Left = true, Right = true },
+	["Left Leg"] = { Front = true, Back = true, Left = true, Right = true },
+} :: { [string]: { [string]: boolean } }
+
 SkinLayout.Grids = {
 	Skin = Vector2.new(8, 8),
 	Band = Vector2.new(1, 1),
@@ -74,6 +86,12 @@ function SkinLayout.IsHidden(partName: string, face: Enum.NormalId): boolean
 	return hidden ~= nil and hidden[face.Name] == true
 end
 
+-- Whether a worn outfit piece on `partName` covers `face` (CharacterSkin asks only for parts under one).
+function SkinLayout.IsHiddenUnderOutfit(partName: string, face: Enum.NormalId): boolean
+	local hidden = SkinLayout.HiddenUnderOutfit[partName]
+	return hidden ~= nil and hidden[face.Name] == true
+end
+
 -- The cell a part face reads in an atlas of `kind`, or nil when that kind has none.
 function SkinLayout.Region(kind: string, partName: string, face: Enum.NormalId): Region?
 	local grid = SkinLayout.Grids[kind]
diff --git a/base/Theme.luau b/new/Theme.luau
index 7731f7f..41c38df 100644
--- a/base/Theme.luau
+++ b/new/Theme.luau
@@ -774,6 +774,7 @@ local Theme = {
 			SpinAxis = "KitSpinAxis", -- a hat's Spin part: the unit axis it turns about, in the seat frame
 			SpinPivot = "KitSpinPivot", -- the point it turns about, in the seat frame
 			SpinSeconds = "KitSpinSeconds", -- seconds per turn
+			Culled = "KitCulled", -- client only: an outfit the phone cull hides (AnimationPlayer sets, CharacterSkin reads)
 		},
 		-- Slice 10 template part names (decision 6). A glow part is its piece's name plus GlowSuffix.
 		Parts = {
diff --git a/base/WardrobeStage.luau b/new/WardrobeStage.luau
index 65293d5..9f170e1 100644
--- a/base/WardrobeStage.luau
+++ b/new/WardrobeStage.luau
@@ -500,6 +500,8 @@ local function wearSlot(s: Session, slot: string)
 			if s.MatchLook then
 				ClassGear.Dress(clone, s.MatchLook) -- a hat skips the gear's head pieces
 			end
+		elseif slot == "Outfit" and Theme.KitArt.Enabled then
+			CharacterSkin.Apply(clone) -- no skin or band under the outfit's thin sides (R2-S10-OUTFITGAP)
 		end
 	elseif slot == "NameColor" or slot == "Title" then
 		buildTag(s, tagSpecFor(s), s.Vip)
```

## Fix round 2 (re-review LOW #1: the phone check through WardrobeProbe C152Cull; offline, 2026-11-14)

- WardrobeProbe 80191/1307669371 -> 81972/541958523 (4 edits): C152.CullSkin = 4; torsoSkin(rig, outfit) counts Meta.Character.TextureName Textures on the Torso and reads KitCulled; c152Cull records control/far/near/local skin and mark; ok also requires far skin 4+ with KitCulled true, near and local 0 with no mark. The server Cull judge (WearHarnessMarks Marks.Client) reads only ok and control.failed, so no harness change. Studio-only test code. The Game Master read the diff and accepts it against the reviewer's described replacement (the filed review condensed the code).
- Six-file change set, write order Theme, SkinLayout, AnimationPlayer, CharacterSkin, WardrobeStage, WardrobeProbe; verify-edits all six byte for byte; StyLua and Selene clean; dry mirror-gate on a fresh scratch copy 0 findings.

```diff
diff --git a/base/WardrobeProbe.luau b/new/WardrobeProbe.luau
index 828259d..03063c9 100644
--- a/base/WardrobeProbe.luau
+++ b/new/WardrobeProbe.luau
@@ -43,7 +43,9 @@
 	  "C152Cards"     fresh Icon3D mounts: Cos_Cape_Starfall's back toward the camera, Cos_Head_StargazerHat's 8 box
 	                  corners inside its viewport; control _SetBackOutSlots({})
 	  "C152Cull"      UIKit._SetPhone(true) and the camera 100, then 60 studs from the WearHarness probe rig in the
-	                  Knight outfit, then 100 from the local rig; control _SetPhone(false)
+	                  Knight outfit, then 100 from the local rig: hidden and marked KitCulled only far, with the
+	                  Torso's skin painted under it (4 or more VW_Skin Textures); near and on the local rig drawn,
+	                  unmarked, no Torso skin (R2-S10-OUTFITGAP); control _SetPhone(false)
 	Every answer carries its id. TryOn and Wear carry server-clock windows (workspace:GetServerTimeNow) for the
 	harness's Locker_Equip log; Parity carries the equipped Cos_* it read the clone under.
 ]]
@@ -1523,6 +1525,7 @@ local C152 = {
 	MythicRise = 3,
 	CullFar = 100, -- studs either side of Anim.KitOutfit.PhoneCullStuds (90)
 	CullNear = 60,
+	CullSkin = 4, -- the Torso's skin Textures with no outfit drawn over it: Front, Back, Left, Right (a Band adds 4)
 	CardPx = 200,
 	CameraRelease = 0.4, -- an MCP chunk puts back the camera type it found when it ends: this lands after
 	Corners = {
@@ -2232,6 +2235,18 @@ local function outfitAt(outfit: Model?, value: number): (boolean, { number })
 	return all, values
 end
 
+-- The VW_Skin Textures CharacterSkin put on `rig`'s Torso (skin and band), and `outfit`'s KitCulled (nil: unmarked).
+local function torsoSkin(rig: Instance?, outfit: Model?): (number, any)
+	local torso = if rig then rig:FindFirstChild("Torso") else nil
+	local count = 0
+	for _, child in if torso then torso:GetChildren() else {} do
+		if child:IsA("Texture") and child.Name == C152.Looks.TextureName then
+			count += 1
+		end
+	end
+	return count, if outfit then outfit:GetAttribute(C152.Attrs.Culled) else nil
+end
+
 local function c152Cull(): string
 	local rig = probeWearing("Outfit", C152.Outfit)
 	local outfit = wornModel(rig, "Outfit")
@@ -2262,28 +2277,57 @@ local function c152Cull(): string
 		UIKit._SetPhone(false)
 		cameraFrom(probeAt, C152.CullFar)
 		readings.controlShown, readings.controlValues = outfitAt(outfit, 0)
+		readings.controlSkin, readings.controlCulled = torsoSkin(rig, outfit)
 		UIKit._SetPhone(true)
 		cameraFrom(probeAt, C152.CullFar)
 		readings.far, readings.farValues = outfitAt(outfit, 1)
+		readings.farSkin, readings.farCulled = torsoSkin(rig, outfit)
 		cameraFrom(probeAt, C152.CullNear)
 		readings.near, readings.nearValues = outfitAt(outfit, 0)
+		readings.nearSkin, readings.nearCulled = torsoSkin(rig, outfit)
 		cameraFrom(localAt, C152.CullFar)
 		readings.localShown, readings.localValues = outfitAt(localOutfit, 0)
+		readings.localSkin, readings.localCulled = torsoSkin(player.Character, localOutfit)
 	end)
 	UIKit._SetPhone(nil)
 	holdCamera(nil)
 	if not ok then
 		return encode({ ok = false, why = tostring(err) })
 	end
+	-- Far, the hidden outfit is marked and the skin is painted under it; near and on the local rig, neither.
+	local skinOk = readings.farSkin >= C152.CullSkin
+		and readings.farCulled == true
+		and readings.nearSkin == 0
+		and readings.nearCulled == nil
+		and readings.localSkin == 0
+		and readings.localCulled == nil
 	return encode({
-		ok = readings.far == true and readings.near == true and readings.localShown == true,
-		control = { failed = readings.controlShown == true, values = readings.controlValues },
+		ok = readings.far == true
+			and readings.near == true
+			and readings.localShown == true
+			and skinOk,
+		control = {
+			failed = readings.controlShown == true,
+			values = readings.controlValues,
+			skin = readings.controlSkin,
+			culled = readings.controlCulled,
+		},
 		real = {
 			probe = if rig then rig.Name else nil,
 			cullStuds = Config.Anim.KitOutfit.PhoneCullStuds,
 			far = readings.farValues,
 			near = readings.nearValues,
 			localRig = readings.localValues,
+			skin = {
+				far = readings.farSkin,
+				near = readings.nearSkin,
+				localRig = readings.localSkin,
+			},
+			culled = {
+				far = readings.farCulled,
+				near = readings.nearCulled,
+				localRig = readings.localCulled,
+			},
 		},
 	})
 end
```
