-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): the remaining read-only calls of the run that are not a
-- saved chunk file (each block verbatim, in order): the ScreenGuis' DisplayOrder and SeasonGui's properties, read for the
-- handoff (reports/v2/108 section 4). They read the place and write nothing.

-- ==== call 087 at 2026-10-15T17:21:05.967Z (execute_luau, Edit; verbatim below) ====
-- returned: SeasonGui DO 30 Reset false Inset false Insets CoreUISafeInsets ZIB Sibling Enabled true | SatchelGui DO 30 | HudGui DO 10 | MomentGui DO 40 | Stal...
local g = game:GetService("StarterGui").SeasonGui
local s = game:GetService("StarterGui").SatchelGui
return string.format("SeasonGui DO %d Reset %s Inset %s Insets %s ZIB %s Enabled %s | SatchelGui DO %d | HudGui DO %d | MomentGui DO %d | StallGui DO %d | ActionGui DO %d",
	g.DisplayOrder, tostring(g.ResetOnSpawn), tostring(g.IgnoreGuiInset), g.ScreenInsets.Name, g.ZIndexBehavior.Name, tostring(g.Enabled), s.DisplayOrder,
	game:GetService("StarterGui").HudGui.DisplayOrder, game:GetService("StarterGui").MomentGui.DisplayOrder, game:GetService("StarterGui").StallGui.DisplayOrder, game:GetService("StarterGui").ActionGui.DisplayOrder)
