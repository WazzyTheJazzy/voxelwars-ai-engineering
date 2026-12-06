Design critiques (workflow wf_5d2ff125-09e, two refuting critics), filed by the Game Master

1. [MEDIUM] Every Roots_Hanging row at y -6 breaks the design's own Underside rule, so the BedWars and Training sets fail validation
2. [MEDIUM] Flowers_Asters at yaw 120/240 is wider than CellSkin.MaxHalf 1.25, so all four TeamNExtra groups fail
3. [MEDIUM] C124 Clear's Inlay rule cannot pass in Murder Mystery: the table rugs lie under the Log blocks
4. [MEDIUM] Underside decor sits inside the Bed Wars and Training build volumes and forms an opaque, non-solid space to hide in
5. [LOW] The real Shrine_Drip and the emerald drips clip into the island cones; the 'island bottom y -6' premise is wrong for Bed Wars
6. [LOW] The Shrine_Ring band sits on neighbour cells, and at each Gold pad it overhangs air; the inset-0.9 check looks only at the empty centre cell
7. [LOW] Zero tolerance between WallSkin.LowDepth and the Murder Mystery floor-cell box, and touching inlays
8. [LOW] The Murder Mystery BlockSkin zones' group membership is unspecified
9. [HIGH] The part guard runs once, at Start. Arenas keep growing afterwards and new arenas start unguarded, so the claims that decor never adds to a breach and that one arena peaks at 4,853 are false
10. [HIGH] The walkthrough leaves TNT Run and Spleef harness matches running, so the budget guard refuses to dress Spleef and Murder Mystery and C124 fails its own Dressed, Clear, Inert and PathSame marks
11. [MEDIUM] The build order puts review, mirror-gate, playtest, commit and save behind Gate M, which contradicts decision 12; BlockSkin and the stands cannot be tested before the art
12. [MEDIUM] The triangle, texture and per-frame figures count one arena in view, but dressed arenas sit in adjacent slots well within sight of each other
13. [MEDIUM] Untimed Training arenas can hold every dressed slot, and in practice only the first competitive match on a server is ever dressed
14. [MEDIUM] The Budget mark's absolute ceiling `liveParts + core + 1` cannot be set correctly from the harness
15. [LOW] Decor can outlive or escape its arena: a close during Build, and the PathSame un-parent window
16. [LOW] The concurrency bound and the budget table leave out real contributors
