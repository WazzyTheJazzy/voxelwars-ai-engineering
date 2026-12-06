--!strict
-- Assets: the asset manifest scripts read (architecture revision 3 A6, reports/06; Sockets from
-- revision 3.1 RB13, reports/09). Every id is a full "rbxassetid://<n>" string literal so Foreman
-- content-lint C3 sees it, and every one is in content/assets.json verified (proven with
-- ContentProvider:PreloadAsync in this place). Never build an id string at runtime: that hides it
-- from C3. "" means "not yet": the stand-in or fallback runs (A3 warnings 10-12).
-- Animations: the 14 Meshy library clips (their limb-correct fixed content: 8 since 2026-10-23,
-- Showtime's 6 since 2026-10-26) and the 12 authored DJ R15 clips (the first 4; DJ_GrooveRm,
-- DJ_Groove's Reduced Motion clip from reports/10 line 110; Showtime's 7 moves), all published by
-- the experience owner, plus the story cast's 6 acting moves on the HOOPLA and KNOX rigs (cycle
-- 5); the Content.Anims rows carry their timing. A "" id is a clip not published yet: Main's boot
-- warning lists it and AnimSync falls back (StoryCast plays the ActorStates fallback).
-- Images: the 8 baked impostor cards (crowd tier 3) for the CrowdPit.Fan01..18 Impostor Decals.
-- Sockets: the descendant names every gear and venue template, and its GearPreview copy, must hold
-- (Main asserts them at boot; DevHooks AssetAudit reports the first one missing).
-- The rest names the template instances and the property rules the boot asserts check, and the
-- story's prop models (ReplicatedStorage.Assets.Story, world-builder; reports/c4/roblox-architect-
-- story.md): StoryCast clones them client-locally as Story_<castId>; Main only warns while one is
-- missing.

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

local Assets = {
	Animations = {
		Crowd_Groove = "rbxassetid://118495303063109",
		Crowd_Dance = "rbxassetid://113694513312937",
		Crowd_Cheer = "rbxassetid://139693873646257",
		Crowd_FistPump = "rbxassetid://117994724084245",
		Crowd_Jump = "rbxassetid://78709597426690",
		Rival_Groove = "rbxassetid://128169389493795",
		Rival_Wave = "rbxassetid://74923014671643",
		Rival_Bow = "rbxassetid://95379079645577",
		DJ_Groove = "rbxassetid://70952347430168",
		DJ_ArmsUp = "rbxassetid://71846183578902",
		DJ_Point = "rbxassetid://140708412138666",
		DJ_Hush = "rbxassetid://122484338904505",
		DJ_GrooveRm = "rbxassetid://139859155172750",
		-- Showtime (reports/c2 FD4 and FD5): the DJ's 7 moves (written in code by run S1) and the six
		-- Meshy clips (Rival_Challenge is the FixedLegs version), all published and fetched back
		-- equal to their local clips.
		DJ_HeadBang = "rbxassetid://112380474055226",
		DJ_Scratch = "rbxassetid://96751543834344",
		DJ_CrowdPump = "rbxassetid://134387518966883",
		DJ_Wave = "rbxassetid://75634436329380",
		DJ_Spin = "rbxassetid://110585907397861",
		DJ_VictoryPose = "rbxassetid://103092164355296",
		DJ_Bow = "rbxassetid://76261429708027",
		Crowd_Run = "rbxassetid://103975977988011",
		Crowd_HandWave = "rbxassetid://93891951623458",
		Crowd_Sway = "rbxassetid://90837841818246",
		Rival_Challenge = "rbxassetid://124452580362960",
		Rival_Spin = "rbxassetid://81315086784648",
		Rival_Dance = "rbxassetid://70429632235655",
		-- The story cast's acting moves (reports/c5/roblox-architect-cast-actors.md), published by
		-- the experience owner and fetched back (cycle 5).
		Hoopla_Talk = "rbxassetid://121400055266415",
		Hoopla_Gasp = "rbxassetid://126774037730998",
		Hoopla_Hype = "rbxassetid://134121348724829",
		Knox_Block = "rbxassetid://105144906381429",
		Knox_Talk = "rbxassetid://87832088869712",
		Knox_Yes = "rbxassetid://97484469602842",
	} :: { [string]: string },

	Images = {
		ImpostorA_Sway = "rbxassetid://78689112652971",
		ImpostorB_Sway = "rbxassetid://92155984319482",
		ImpostorC_Sway = "rbxassetid://98616445444543",
		ImpostorD_Sway = "rbxassetid://135679424270108",
		ImpostorA_Up = "rbxassetid://123308918488630",
		ImpostorB_Up = "rbxassetid://70584767813084",
		ImpostorC_Up = "rbxassetid://136454173021619",
		ImpostorD_Up = "rbxassetid://107481772166763",
	} :: { [string]: string },

	-- gear or venue id -> the descendant names its template (and preview) must hold.
	Sockets = {
		lightbars = {
			"Mount",
			"Bar1",
			"Bar2",
			"Bar3",
			"Cone1",
			"Cone2",
			"Cone3",
			"Cone4",
			"Cone5",
			"LightCone1",
			"LightCone2",
			"LightCone3",
			"LightCone4",
			"LightCone5",
			"CableTop",
		},
		haze = { "HazeL", "HazeR", "Nozzle", "Fx_Haze", "FogHiss", "CableTop" },
		speakers = {
			"StackL",
			"StackR",
			"ConeL",
			"ConeR",
			"Fx_Ripple",
			"Ripple",
			"SpeakerHum",
			"CableTop",
		},
		confetti = { "CannonL", "CannonR", "Fx_Confetti", "CableTop" },
		lasers = {
			"Body",
			"Heads",
			"Beam1",
			"Beam2",
			"Beam3",
			"Beam4",
			"Beam5",
			"Beam6",
			"LaserBeam1",
			"LaserBeam2",
			"LaserBeam3",
			"LaserBeam4",
			"LaserBeam5",
			"LaserBeam6",
			"LaserSpot",
			"CableTop",
		},
		ledpanels = {
			"FrameL",
			"FrameR",
			"ScreenL",
			"ScreenR",
			"PanelGui",
			"Backlight",
			"Eq",
			"Bar01",
			"Bar02",
			"Bar03",
			"Bar04",
			"Bar05",
			"Bar06",
			"Bar07",
			"Bar08",
			"Bar09",
			"Bar10",
			"Bar11",
			"Bar12",
			"CableTop",
			"Show",
			"ShowView",
			"ShowCaption",
		},
		mirrorball = { "Ball", "Chain", "BallLight", "Fx_Sparkle", "CableTop" },
		sparks = { "Base1", "Base2", "Base3", "Base4", "Fx_Spark", "CableTop" },
		fireworks = { "Rack", "Fx_Shell", "CableTop" },
		jumbotrons = {
			"FrameL",
			"FrameR",
			"ScreenL",
			"ScreenR",
			"JumboGui",
			"Backlight",
			"Safe",
			"Headshot",
			"GlowRing",
			"DisplayName",
			"Combo",
			"CableTop",
			"Show",
			"ShowView",
			"ShowCaption",
		},
		hologram = { "Figure", "Projector", "CableTop" },
		garage = { "StringBulbs", "BulbLight" },
		club = { "NeonArch", "BackGlow" },
		festival = { "FestoonLights" },
		stadium = { "SpotLampL", "SpotLampR" },
		space = { "Stars", "Fx_Stars" },
	} :: { [string]: { string } },

	-- The Neon contract (rev 3 A2): each of these is a plain Part with Material Neon.
	NeonParts = {
		"Bar1",
		"Bar2",
		"Bar3",
		"Heads",
		"DeckLights",
		"GlowStrip",
		"BackGlow",
		"SpotLampL",
		"SpotLampR",
		"WingLights",
	},

	-- Pulse parts (rev 3 A3 #5): every Content.Venues pulseParts name plus these are Material Neon
	-- with no SurfaceAppearance and TextureID "".
	PulseParts = { "Figure" },

	-- Screens (rev 3 A3 #4; rev 3.1 RB14): owner -> screen Part name -> its SurfaceGui child.
	-- Every screen is a plain Part; PanelGui and JumboGui use PixelsPerStud
	-- Balance.Audit.ScreenPixelsPerStud.
	ScreenGuis = {
		ledpanels = { ScreenL = "PanelGui", ScreenR = "PanelGui" },
		jumbotrons = { ScreenL = "JumboGui", ScreenR = "JumboGui" },
		booth = { NamePlate = "PlateGui" },
		arena = { HeadlineScreen = "HeadlineGui" },
	} :: { [string]: { [string]: string } },

	-- Revision 3 A2 property rules for every BasePart in Templates and Assets.GearPreview (the
	-- DJHeadphones Handle is excepted: Anchored false, Massless true), plus the MeshPart rules.
	PartFlags = {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
	} :: { [string]: boolean },
	MeshPartFlags = { DoubleSided = false } :: { [string]: boolean },
	MeshPartEnums = {
		CollisionFidelity = "Box",
		RenderFidelity = "Automatic",
	} :: { [string]: string },

	-- ReplicatedStorage.Assets.Fx.<name>: the effect templates (world-builder's 12, then Showtime's 6
	-- from experience-designer's build, ScanPlane for the venue print; Main asserts).
	Fx = {
		"TapSpark",
		"FizzleSpark",
		"AuraWisp",
		"Confetti",
		"PyroBurst",
		"PyroGlow",
		"FogPuff",
		"LaserBeams",
		"LightCones",
		"HologramShimmer",
		"GearLand",
		"HeadlineBurst",
		"TierRing",
		"TierGlint",
		"TrophyRise",
		"VenueShutter",
		"PhoneLight",
		"ScanPlane",
	},

	-- Showtime's Fx templates and screen sockets (reports/c2 FD6). Main checks them with the rest,
	-- but a missing one only warns at boot, never stops it: the moment that uses it degrades (ShowFx
	-- and StageFx skip a missing template). Main also warns while HeadlineGui has no ShowLayer.
	ShowtimeOptional = {
		"TierRing",
		"TierGlint",
		"TrophyRise",
		"VenueShutter",
		"PhoneLight",
		"ScanPlane",
		"Show",
		"ShowView",
		"ShowCaption",
	},
	-- The HeadlineGui child ShowFx owns (the LED wall's Showtime layer). Its built children:
	-- NextPlate, Glitch.Slice1..Slice6 (never Bar1..Bar6: NeonParts names Bar1..Bar3), Eyes, Sparks,
	-- Title, Sub and Count (reports/c2/experience-designer-build.md).
	ShowLayer = "ShowLayer",

	-- ReplicatedStorage.Assets.Crowd: FanRig_<v> (near tier, skinned) and FanPose_<v> (mid tier);
	-- impostor images are Impostor<v>_Sway and Impostor<v>_Up. Fan cards cycle the variants.
	CrowdVariants = { "A", "B", "C", "D" },
	CrowdRigPrefix = "FanRig_",
	CrowdPosePrefix = "FanPose_",
	ImpostorSwaySuffix = "_Sway",
	ImpostorUpSuffix = "_Up",
	ImpostorPrefix = "Impostor",
	ImpostorDecal = "Impostor", -- the Decal child of each CrowdPit card
	Headphones = "DJHeadphones", -- ReplicatedStorage.Assets.Accessories.DJHeadphones
	DeckTemplate = "DJDeck", -- ServerStorage.Templates.Booth.DJDeck
	StoryFolder = "Story", -- ReplicatedStorage.Assets.Story
	StoryProps = { "DeckTarp", "StreetSpeaker", "GarageTV", "LoopTower" },
	StoryActorName = "Story_%s", -- a story actor's name in Booth<own>.ClientFx (string.format, cast id)
}

export type Assets = typeof(Assets)

return deepFreeze(Assets)
