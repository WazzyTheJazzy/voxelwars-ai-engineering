# The satchel flicker (Aiden's recording, 2026-10-15 13:17 local)

Aiden recorded the satchel's Seeds page in a Studio play session: `Recording 2026-10-15 131729.mp4`, 1.6 s, 48 frames at 778 x 432. He has four seed kinds: Patch Pumpkin x12, Sugar Pie x9, Lumina x1 and Cinderella x1.

The four cards switch between two sizes. The Game Master measured the PLANT buttons on one row in every frame:
- Full size (frame04): buttons at x 87-214, 244-373, 401-530, 560-687, so 127 px wide.
- Shrunk (frame05): buttons at x 91-207, 246-361, 400-515, 553-669, so 116 px wide, about 8.7% smaller.
- The size switches at frames 5, 10, 18, 20, 23, 24, 42, 44 and 45. Each switch redraws the whole card area (x 74-696).

The cause is a scrollbar-inset feedback loop (buglist #59):
1. SeedsPage.List scrolls sideways with HorizontalScrollBarInset ScrollBar.
2. Each card is Scale height 1 with a Height-dominant aspect ratio.
3. When the row overflows, the 6 px bar takes height from the canvas, so the cards shrink until the row fits.
4. The bar then hides, the cards grow back, and the row overflows again.

The same settings are on StallGui.Stall.Cards, TreatsPage.List, IndexPage.Rows and the new SeasonPage.
