"""Stud-grid comparison renders for the board (experience-designer, fidelity build 1, 2026-10-29).

Lights one Stone and one Grass block with their v2 colour, normal and roughness maps, for studs per face edge 2, 3
and 4 (architecture-fidelity rev 1 section 1: 2x2 is the decision, 3 and 4 are shown so Aiden can veto).

    python -P render_studs.py <out.png> <dir for grid 2> <dir for grid 3> <dir for grid 4>

Each dir is a make_textures.py v2 output (512/, normal/, rough/). The render is an isometric block seen from the
upper front-right with a warm key light from the upper left (golden hour), Lambert diffuse plus a Blinn-Phong
highlight whose width follows roughness. It approximates what Future lighting shows; it is not the engine.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

OUT, DIRS = sys.argv[1], sys.argv[2:5]
S = 300  # block edge in screen px
LIGHT = np.array([-0.45, 0.8, 0.55])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
VIEW = np.array([1.0, 1.0, 1.0]) / np.sqrt(3)
SUN = np.array([1.0, 0.94, 0.86])
AMBIENT = np.array([0.42, 0.44, 0.50])

# faces: name, tangent (texture right), bitangent (texture up), normal, origin of texture top-left corner
FACES = {
    'top': (np.array([1.0, 0, 0]), np.array([0, 0, -1.0]), np.array([0, 1.0, 0]), np.array([0, 1.0, 0.0])),
    'front': (np.array([1.0, 0, 0]), np.array([0, 1.0, 0]), np.array([0, 0, 1.0]), np.array([0, 1.0, 1.0])),
    'right': (np.array([0, 0, -1.0]), np.array([0, 1.0, 0]), np.array([1.0, 0, 0]), np.array([1.0, 1.0, 1.0])),
}


def proj(p):
    x, y, z = p
    return np.array([(x - z) * 0.866 * S, ((x + z) * 0.5 - y) * S])


def load(d, name):
    c = np.asarray(Image.open(os.path.join(d, '512', name + '.png')).convert('RGB'), dtype=np.float32) / 255
    nfile = os.path.join(d, 'normal', name + '_n.png')
    if os.path.exists(nfile):
        n = np.asarray(Image.open(nfile).convert('RGB'), dtype=np.float32) / 255 * 2 - 1
        r = np.asarray(Image.open(os.path.join(d, 'rough', name + '_r.png')).resize((512, 512), Image.BILINEAR),
                       dtype=np.float32) / 255
    else:  # a Texture face (GrassTop): flat normal, Grass roughness
        n = np.zeros_like(c)
        n[..., 2] = 1
        r = np.full(c.shape[:2], 0.85, dtype=np.float32)
    return c, n, r


def render_block(d, side, top):
    W, H = int(1.75 * S) + 4, int(2.05 * S) + 4
    img = np.zeros((H, W, 4), dtype=np.float32)
    off = np.array([0.866 * S + 2, 1.0 * S + 2])
    ys, xs = np.mgrid[0:H, 0:W].astype(np.float32) + 0.5
    for face, (T, B, Nf, O) in FACES.items():
        c, n, r = load(d, top if face == 'top' else side)
        o2 = proj(O) + off
        a = proj(O + T) - proj(O)  # screen per unit u
        b = proj(O - B) - proj(O)  # screen per unit v (texture rows go down = -B)
        M = np.array([[a[0], b[0]], [a[1], b[1]]])
        Mi = np.linalg.inv(M)
        dx, dy = xs - o2[0], ys - o2[1]
        u = Mi[0, 0] * dx + Mi[0, 1] * dy
        v = Mi[1, 0] * dx + Mi[1, 1] * dy
        m = (u >= 0) & (u < 1) & (v >= 0) & (v < 1)
        iu = np.clip((u * 512).astype(int), 0, 511)
        iv = np.clip((v * 512).astype(int), 0, 511)
        col = c[iv, iu]
        nt = n[iv, iu]
        rough = r[iv, iu][..., None]
        nw = nt[..., 0:1] * T + nt[..., 1:2] * B + nt[..., 2:3] * Nf
        nw = nw / np.linalg.norm(nw, axis=-1, keepdims=True)
        diff = np.clip(nw @ LIGHT, 0, 1)[..., None]
        h = LIGHT + VIEW
        h = h / np.linalg.norm(h)
        ndh = np.clip(nw @ h, 0, 1)[..., None]
        expo = 2 + (1 - rough) ** 2 * 120
        spec = (1 - rough) ** 1.5 * 0.55 * ndh ** expo
        lit = col * (AMBIENT + SUN * diff * 0.95) + spec * SUN
        img[m, :3] = lit[m]
        img[m, 3] = 1
    return Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8), 'RGBA')


def main():
    blocks = [('Stone', 'VW_Stone', 'VW_Stone'), ('Grass', 'VW_Grass', 'GrassTop')]
    tiles = [[render_block(d, side, top) for d in DIRS] for (_label, side, top) in blocks]
    tw, th = tiles[0][0].size
    pad, head, lab = 24, 70, 40
    W = pad + 3 * (tw + pad)
    H = head + 2 * (th + lab + pad)
    sheet = Image.new('RGB', (W, H), (24, 27, 36))
    dr = ImageDraw.Draw(sheet)
    dr.text((pad, 18), 'Studs per block face: 2x2 (chosen)  |  3x3  |  4x4    -    v2 colour + normal + roughness, lit',
            fill=(235, 230, 220))
    for j, g in enumerate(('2 x 2 (decision)', '3 x 3', '4 x 4')):
        dr.text((pad + j * (tw + pad) + tw // 2 - 40, 46), g, fill=(255, 200, 90))
    for i, (label, _s, _t) in enumerate(blocks):
        y = head + i * (th + lab + pad)
        for j in range(3):
            sheet.paste(tiles[i][j], (pad + j * (tw + pad), y), tiles[i][j])
        dr.text((pad, y + th + 8), label, fill=(235, 230, 220))
    sheet.save(OUT, optimize=True)
    print('wrote', OUT, sheet.size)


if __name__ == '__main__':
    main()
