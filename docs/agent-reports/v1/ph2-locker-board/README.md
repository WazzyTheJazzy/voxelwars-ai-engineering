# PH-2 phone Locker board (2026-11-22)

Aiden's iPhone held sideways showed the Release 2 Locker "smashed to the bottom of the screen". This board offers two phone layouts for the dressing room, A "Side column" (recommended) and B "Rail and shelf", next to today's sheet. Nothing is built.

- `index.html`: the page (built by `render/board.py`; do not hand-edit, rebuild).
- `img/`: renders made for this board (`today_c-back`, `today_e-back`, `a-*`, `b-*`), plus copies of the approved board's card renders and icons, and the trail and class icons from `art/icons/64/`. Every file is under 300 KB.
- `render/cams.json`: the cameras `Shared.WardrobeRules.SolveShot` gave in Studio (Edit, read-only) for each layout's free stage, at 844 x 390 with content 772 x 332 at (36, 58).
- `render/phone.py`: Blender 5.1 headless. It runs the approved renderer `../wardrobe-board/render/stage.py` read-only (its helpers, not its shot loop) and frames each shot with those cameras. It writes only into this folder.
  `blender --background --factory-startup --python render/phone.py -- a:Back a:Trail@135 a:Frame a:Head a:Full b:Back b:Trail@135 b:Frame b:Head b:Full today_c:Back today_e:Back`
- `render/overlays.json`: where each render's name tag, feet and easel face project, for the page's overlays.
- `render/board.py` + `render/board.css`: `python render/board.py` writes `index.html`.

The approved dressing-room board (`../wardrobe-board/`) is locked and was not touched. Report and spec: `../experience-designer-ph2-locker-board.md`.
