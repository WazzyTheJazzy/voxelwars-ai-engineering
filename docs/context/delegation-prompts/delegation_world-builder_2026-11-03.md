# world-builder: Build the vault room

2026-11-03T04:12:04.775Z · session a062a4e4 · 3211 characters

---

Cycle: VoxelWars one-shot, round voxel3d, slice 1 (game root T-Interactive/games/voxelwars/, never gamemaster/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (VoxelWars, placeId 102398406188704). Other agents are writing scripts in Edit at the same time. No play sessions.
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-vault.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md (section 2 is your spec and its names are final; section 3's storyboard says what each camera is for)

Task: Build `ReplicatedStorage.Assets.Vault`, the room for the chest-opening cutscene, in the chunk `T-Interactive/games/voxelwars/world/40_vault.luau`, idempotent (it replaces its own previous Model). It lives in ReplicatedStorage, not in Workspace.Map: the client clones it at run time. Do not touch the Map, Lighting or any script. This is a deliberate exception to your Workspace.Map rule.

What it should feel like: the player has walked into a torch-lit treasure vault in a Minecraft-proportioned voxel world. Blocky and rich. Stone-brick walls, gold-banded pillars, a stud floor, stacks of gold bars and small closed crates on shelves for depth, torches on the walls, a low stepped pedestal in the middle with a clear space for a 6 x 4 x 4.6 stud chest. Warm and fairly dark, so the rarity lights added at run time will read strongly, but the room and character must stay visible in neutral light before the lid opens. No rarity colours are saved anywhere: the look before the lid opens must be the same for every player and every roll.

Materials: reuse the game's studded block look, the MaterialVariants in MaterialService that the Map's stone and gold blocks use (see `world/` chunks and `art/uploaded-fidelity.json`), so it matches the world. Parts only, at most 300, no meshes, no generate_* tools, no inserted assets. Everything Anchored with CanCollide, CanQuery and CanTouch false. Every name descriptive, and every contract name exact.

Cameras: place `Cam_Wide`, `Cam_Medium`, `Cam_Close`, `Cam_Crane`, `Cam_End` so each is a good shot for a 16:9 screen with the chest and the character in frame and nothing clipping. `Cam_Wide` sees the whole room with space above the pedestal for the chest's drop. `Cam_Close` is low and tight on the chest lid. `Cam_Crane` looks up and past the chest at the rising item. `Cam_End` frames the character (on the left), the chest (open) and the item hovering at `Anchor_ItemRest`, with room at the top for text and at the bottom for two buttons.

Verify by looking: temporarily parent a clone into Workspace at (0, 5000, 0) (the height the cutscene uses), add a rough 6 x 4 x 4.6 Part as the chest and a 6-stud Part as the character at their anchors, capture each camera with `screen_capture` (one at a time, passing camera_position and look_at_position), read the images, and fix what is wrong. Delete the temporary clone and rough parts when done, and confirm Workspace is back as it was. If captures stay white, Studio's window may be hidden: say so and carry on; don't request computer use.

Return your `=== WORLD BUILT ===` report, with the part count, the names built, each camera's CFrame and what it shows, and how you verified it.
