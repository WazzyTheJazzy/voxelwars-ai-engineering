"""UV unwrap, AO bake (Cycles), numpy texel painting, normal map, material, GLB export/verify, preview."""
import bpy, bmesh, math, os, json, struct, time
import numpy as np
from mathutils import Vector, Matrix
import texlib as T


# ------------------------------------------------------------------ UVs
def unwrap(ob, parts, margin=0.0045):
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.scene.objects:
        o.select_set(o == ob)
    me = ob.data
    if not me.uv_layers:
        me.uv_layers.new(name='UVMap')
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=margin, area_weight=0.0,
                             correct_aspect=True, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    # texel-density weights: scale each weighted part's islands, then repack everything
    pid = np.zeros(len(me.polygons), np.int64)
    me.attributes['part'].data.foreach_get('value', pid)
    tw = np.array([p['tw'] for p in parts])[pid]
    nl = len(me.loops)
    uv = np.zeros(nl * 2)
    me.uv_layers.active.data.foreach_get('uv', uv)
    uv = uv.reshape(-1, 2)
    lstart = np.zeros(len(me.polygons), np.int64)
    ltot = np.zeros(len(me.polygons), np.int64)
    me.polygons.foreach_get('loop_start', lstart)
    me.polygons.foreach_get('loop_total', ltot)
    loop_poly = np.repeat(np.arange(len(me.polygons)), ltot)
    s = np.sqrt(tw[loop_poly])
    uv = uv * s[:, None]
    me.uv_layers.active.data.foreach_set('uv', uv.ravel())
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.pack_islands(udim_source='CLOSEST_UDIM', rotate=True, scale=True, merge_overlap=False,
                            margin_method='SCALED', margin=margin, shape_method='CONCAVE')
    bpy.ops.object.mode_set(mode='OBJECT')


# ------------------------------------------------------------------ AO bake
def bake_ao(ob, size=1024, samples=48, distance=0.5):
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    if scene.world is None:
        scene.world = bpy.data.worlds.new('W')
    scene.world.light_settings.distance = distance
    img = bpy.data.images.new('AO_tmp', size, size, alpha=False, float_buffer=True)
    img.colorspace_settings.name = 'Non-Color'
    mat = bpy.data.materials.new('BakeTmp')
    mat.use_nodes = True
    nt = mat.node_tree
    node = nt.nodes.new('ShaderNodeTexImage')
    node.image = img
    nt.nodes.active = node
    ob.data.materials.clear()
    ob.data.materials.append(mat)
    for o in bpy.context.scene.objects:
        o.select_set(o == ob)
    bpy.context.view_layer.objects.active = ob
    t0 = time.time()
    bpy.ops.object.bake(type='AO', margin=6, margin_type='EXTEND', use_clear=True)
    ao = np.array(img.pixels[:], np.float32).reshape(size, size, 4)[..., 0]
    bpy.data.images.remove(img)
    ob.data.materials.clear()
    bpy.data.materials.remove(mat)
    print('  AO bake %.1fs' % (time.time() - t0))
    return ao


# ------------------------------------------------------------------ rasteriser
def mesh_arrays(ob):
    me = ob.data
    me.calc_loop_triangles()
    if hasattr(me, 'calc_normals_split'):
        me.calc_normals_split()
    nt = len(me.loop_triangles)
    tl = np.zeros(nt * 3, np.int64)
    me.loop_triangles.foreach_get('loops', tl)
    tl = tl.reshape(-1, 3)
    tp = np.zeros(nt, np.int64)
    me.loop_triangles.foreach_get('polygon_index', tp)
    nl = len(me.loops)
    uv = np.zeros(nl * 2)
    me.uv_layers.active.data.foreach_get('uv', uv)
    uv = uv.reshape(-1, 2)
    lv = np.zeros(nl, np.int64)
    me.loops.foreach_get('vertex_index', lv)
    ln = np.zeros(nl * 3)
    me.loops.foreach_get('normal', ln)
    ln = ln.reshape(-1, 3)
    rest = np.zeros(len(me.vertices) * 3)
    me.attributes['rest'].data.foreach_get('vector', rest)
    rest = rest.reshape(-1, 3)
    pid = np.zeros(len(me.polygons), np.int64)
    me.attributes['part'].data.foreach_get('value', pid)
    return dict(uv=uv[tl], P=rest[lv[tl]], N=ln[tl], part=pid[tp])


def rasterize(uv, size):
    """Assign every texel to the nearest UV triangle (inside wins; up to ~0.75 px outside for seams)."""
    px = uv * size - 0.5
    best = np.full((size, size), np.inf)
    tri = np.full((size, size), -1, np.int64)
    bary = np.zeros((size, size, 3))
    for t in range(len(px)):
        a, b, c = px[t]
        xmin = max(int(math.floor(min(a[0], b[0], c[0]) - 1)), 0)
        xmax = min(int(math.ceil(max(a[0], b[0], c[0]) + 1)), size - 1)
        ymin = max(int(math.floor(min(a[1], b[1], c[1]) - 1)), 0)
        ymax = min(int(math.ceil(max(a[1], b[1], c[1]) + 1)), size - 1)
        if xmax < xmin or ymax < ymin:
            continue
        v0 = b - a
        v1 = c - a
        d = v0[0] * v1[1] - v1[0] * v0[1]
        if abs(d) < 1e-10:
            continue
        xs = np.arange(xmin, xmax + 1)
        ys = np.arange(ymin, ymax + 1)
        X, Y = np.meshgrid(xs, ys)
        qx, qy = X - a[0], Y - a[1]
        l1 = (qx * v1[1] - qy * v1[0]) / d
        l2 = (v0[0] * qy - v0[1] * qx) / d
        l0 = 1 - l1 - l2
        # signed distances (px) to the three edges
        e0 = np.linalg.norm(c - b)
        e1 = np.linalg.norm(c - a)
        e2 = np.linalg.norm(b - a)
        A2 = abs(d)
        dist = np.minimum(np.minimum(l0 * A2 / max(e0, 1e-9), l1 * A2 / max(e1, 1e-9)), l2 * A2 / max(e2, 1e-9))
        out = np.maximum(0.0, -dist)
        sub = best[ymin:ymax + 1, xmin:xmax + 1]
        m = (out < 0.75) & (out < sub)
        if not m.any():
            continue
        sub[m] = out[m]
        tri[ymin:ymax + 1, xmin:xmax + 1][m] = t
        B = np.stack([l0, l1, l2], -1)
        B = np.clip(B, 0, None)
        B /= B.sum(-1, keepdims=True)
        bary[ymin:ymax + 1, xmin:xmax + 1][m] = B[m]
    return tri, bary


# ------------------------------------------------------------------ paint + compose
def paint_texture(ob, parts, size=1024, ao=None, ao_strength=0.45, nm_strength=1.0):
    t0 = time.time()
    A = mesh_arrays(ob)
    tri, bary = rasterize(A['uv'], size)
    t1 = time.time()
    cov = tri >= 0
    ti = tri[cov]
    bw = bary[cov]
    P = (A['P'][ti] * bw[..., None]).sum(1)
    N = (A['N'][ti] * bw[..., None]).sum(1)
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    part = A['part'][ti]
    # texel world size (design units per px) per triangle
    P3 = A['P']
    area3 = 0.5 * np.linalg.norm(np.cross(P3[:, 1] - P3[:, 0], P3[:, 2] - P3[:, 0]), axis=1)
    U = A['uv'] * size
    areauv = 0.5 * np.abs((U[:, 1, 0] - U[:, 0, 0]) * (U[:, 2, 1] - U[:, 0, 1]) -
                          (U[:, 2, 0] - U[:, 0, 0]) * (U[:, 1, 1] - U[:, 0, 1]))
    tsz = np.sqrt(area3 / np.maximum(areauv, 1e-9))
    rgb = np.zeros((len(P), 3))
    h = np.zeros(len(P))
    groups = {}
    for k, p in enumerate(parts):
        key = ('k', p['paint']) if isinstance(p['paint'], str) else ('f', k)
        groups.setdefault(key, []).append(k)
    for key, ks in groups.items():
        sel = np.isin(part, ks)
        if not sel.any():
            continue
        Ps, Ns = P[sel], N[sel]
        if key[0] == 'k':
            X = T.Ctx(Ps, Ns, Ps)
            c, hh = T.material(key[1], X)
        else:
            k = ks[0]
            Li = np.array(parts[k]['local_inv'])
            L = Ps @ Li[:3, :3].T + Li[:3, 3]
            X = T.Ctx(Ps, Ns, L)
            c, hh = parts[k]['paint'](X)
        rgb[sel] = c
        h[sel] = hh
    t2 = time.time()
    img = np.zeros((size, size, 3))
    img[cov] = np.clip(rgb, 0, 1)
    himg = np.zeros((size, size))
    himg[cov] = h
    timg = np.zeros((size, size))
    timg[cov] = tsz[ti]
    pimg = np.full((size, size), -1, np.int64)
    pimg[cov] = part
    # normal map from height (tangent space, +Y = +V, OpenGL convention like glTF)
    def nb(dy, dx):
        hs = np.roll(np.roll(himg, -dy, 0), -dx, 1)
        ps = np.roll(np.roll(pimg, -dy, 0), -dx, 1)
        return hs, (ps == pimg) & cov
    hxp, mxp = nb(0, 1)
    hxm, mxm = nb(0, -1)
    hyp, myp = nb(1, 0)
    hym, mym = nb(-1, 0)
    gx = np.where(mxp & mxm, (hxp - hxm) / 2, np.where(mxp, hxp - himg, np.where(mxm, himg - hxm, 0)))
    gy = np.where(myp & mym, (hyp - hym) / 2, np.where(myp, hyp - himg, np.where(mym, himg - hym, 0)))
    ts = np.maximum(timg, 1e-6)
    nx_ = -gx / ts * nm_strength
    ny_ = -gy / ts * nm_strength
    nz_ = np.ones_like(nx_)
    ln = np.sqrt(nx_ ** 2 + ny_ ** 2 + 1)
    nmap = np.stack([nx_ / ln, ny_ / ln, nz_ / ln], -1) * 0.5 + 0.5
    if ao is not None:
        f = 1 - ao_strength * (1 - np.clip(ao, 0, 1))
        img = img * f[..., None]
    img = T.dilate(img, cov, 16)
    nmap = T.dilate(nmap, cov, 16)
    t3 = time.time()
    print('  raster %.1fs paint %.1fs compose %.1fs coverage %.1f%%' % (t1 - t0, t2 - t1, t3 - t2, 100 * cov.mean()))
    return img, nmap, cov


def save_png(arr, path, colorspace='sRGB'):
    size = arr.shape[0]
    name = os.path.basename(path)
    if name in bpy.data.images:
        bpy.data.images.remove(bpy.data.images[name])
    im = bpy.data.images.new(name, size, size, alpha=False)
    im.colorspace_settings.name = colorspace
    px = np.ones((size, size, 4), np.float32)
    px[..., :3] = np.clip(arr, 0, 1)
    im.pixels.foreach_set(px.ravel())
    im.filepath_raw = path
    im.file_format = 'PNG'
    im.save()
    return im


def make_material(ob, name, albedo_img, normal_img=None, roughness=0.42):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes['Principled BSDF']
    tex = nt.nodes.new('ShaderNodeTexImage')
    tex.image = albedo_img
    tex.interpolation = 'Linear'
    nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
    if normal_img is not None:
        nti = nt.nodes.new('ShaderNodeTexImage')
        nti.image = normal_img
        nmn = nt.nodes.new('ShaderNodeNormalMap')
        nt.links.new(nti.outputs['Color'], nmn.inputs['Color'])
        nt.links.new(nmn.outputs['Normal'], bsdf.inputs['Normal'])
    bsdf.inputs['Roughness'].default_value = roughness
    ob.data.materials.clear()
    ob.data.materials.append(mat)
    return mat


def strip_bake_attrs(ob):
    me = ob.data
    for n in ('part', 'rest'):
        if n in me.attributes:
            me.attributes.remove(me.attributes[n])


# ------------------------------------------------------------------ IO
def export_glb(ob, path):
    for o in bpy.context.scene.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True,
                              export_apply=True, export_yup=True, export_texcoords=True,
                              export_normals=True, export_materials='EXPORT',
                              export_colors=False, export_attributes=False,
                              export_animations=False, export_image_format='AUTO')


def read_glb(path):
    """Parse a GLB directly (no Blender import): names, counts, tris, bbox (glTF axes), images."""
    data = open(path, 'rb').read()
    magic, ver, total = struct.unpack_from('<III', data, 0)
    assert magic == 0x46546C67
    off = 12
    js, binc = None, b''
    while off < len(data):
        ln, typ = struct.unpack_from('<II', data, off)
        chunk = data[off + 8: off + 8 + ln]
        if typ == 0x4E4F534A:
            js = json.loads(chunk)
        elif typ == 0x004E4942:
            binc = chunk
        off += 8 + ln
    info = dict(nodes=[n.get('name') for n in js.get('nodes', [])],
                meshes=len(js.get('meshes', [])), materials=len(js.get('materials', [])))
    tris = 0
    mn, mx = [1e9] * 3, [-1e9] * 3
    attrs = set()
    for m in js['meshes']:
        for pr in m['primitives']:
            attrs |= set(pr['attributes'].keys())
            acc = js['accessors'][pr['indices']]
            tris += acc['count'] // 3
            pa = js['accessors'][pr['attributes']['POSITION']]
            mn = [min(a, b) for a, b in zip(mn, pa['min'])]
            mx = [max(a, b) for a, b in zip(mx, pa['max'])]
    info['tris'] = tris
    info['attributes'] = sorted(attrs)
    info['min'], info['max'] = mn, mx
    info['size'] = [b - a for a, b in zip(mn, mx)]
    info['center'] = [(a + b) / 2 for a, b in zip(mn, mx)]
    imgs = []
    for im in js.get('images', []):
        bv = js['bufferViews'][im['bufferView']]
        raw = binc[bv.get('byteOffset', 0): bv.get('byteOffset', 0) + bv['byteLength']]
        w, h = struct.unpack('>II', raw[16:24]) if raw[:8] == b'\x89PNG\r\n\x1a\n' else (0, 0)
        imgs.append((im.get('mimeType'), w, h, len(raw)))
    info['images'] = imgs
    mat = js['materials'][0] if js.get('materials') else {}
    info['has_basecolor_tex'] = 'baseColorTexture' in mat.get('pbrMetallicRoughness', {})
    info['has_normal_tex'] = 'normalTexture' in mat
    return info


# ------------------------------------------------------------------ preview
def render_preview(ob, path, samples=40, res=512, cam_dir=(1.0, -0.75, 0.42), zoom=1.0, target=None, bg=(0.36, 0.40, 0.46)):
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    scene.cycles.sample_clamp_indirect = 2.0
    scene.cycles.blur_glossy = 1.0
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = 0.02
    scene.cycles.max_bounces = 4
    scene.render.resolution_x = res
    scene.render.resolution_y = res
    scene.render.film_transparent = False
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    world = bpy.data.worlds.new('W')
    world.use_nodes = True
    bgn = world.node_tree.nodes['Background']
    bgn.inputs['Color'].default_value = (bg[0], bg[1], bg[2], 1)
    bgn.inputs['Strength'].default_value = 1.0
    scene.world = world
    for o in list(scene.objects):
        if o.type in ('CAMERA', 'LIGHT'):
            bpy.data.objects.remove(o)
    ws = [ob.matrix_world @ v.co for v in ob.data.vertices]
    if target is not None:
        ctr = Vector(target)
        rad = 4.0 / 2 / zoom
    else:
        mn = Vector([min(v[k] for v in ws) for k in range(3)])
        mx = Vector([max(v[k] for v in ws) for k in range(3)])
        ctr = (mn + mx) / 2
        rad = max((v - ctr).length for v in ws)
    cam_d = Vector(cam_dir).normalized()
    cd = bpy.data.cameras.new('Cam')
    cd.lens = 50
    cam = bpy.data.objects.new('Cam', cd)
    scene.collection.objects.link(cam)
    fov = 2 * math.atan(18 / cd.lens)
    dist = rad / math.sin(fov / 2) * 0.98
    rot = (-cam_d).to_track_quat('-Z', 'Y')
    cam.rotation_euler = rot.to_euler()
    rmat = rot.to_matrix()
    right, upv, fwd = rmat.col[0], rmat.col[1], -rmat.col[2]
    if target is None:
        tanh = math.tan(fov / 2) * 0.86
        for _ in range(6):
            eye_pt = ctr + cam_d * dist
            xs, ys = [], []
            for v in ws:
                d = v - eye_pt
                z = d.dot(fwd)
                xs.append(d.dot(right) / z)
                ys.append(d.dot(upv) / z)
            cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
            ext = max(max(xs) - min(xs), max(ys) - min(ys)) / 2
            ctr = ctr + (right * cx + upv * cy) * dist
            dist *= ext / tanh
    cam.location = ctr + cam_d * dist
    scene.camera = cam

    def light(kind, d, energy, size=1.0, color=(1, 1, 1)):
        ld = bpy.data.lights.new(kind, kind)
        ld.energy = energy
        ld.color = color
        if kind == 'SUN':
            ld.angle = math.radians(size)
        else:
            ld.size = size
        lo = bpy.data.objects.new(kind, ld)
        scene.collection.objects.link(lo)
        dv = Vector(d).normalized()
        lo.location = ctr + dv * dist
        lo.rotation_euler = (-dv).to_track_quat('-Z', 'Y').to_euler()

    light('SUN', (0.6, -1.0, 1.4), 3.2, 8, (1.0, 0.97, 0.92))
    light('AREA', (-1.2, -0.6, 0.3), 220 * (dist / 8) ** 2, 6, (0.85, 0.9, 1.0))
    light('AREA', (-0.4, 1.2, 0.8), 260 * (dist / 8) ** 2, 4, (1, 1, 1))
    scene.render.filepath = path
    scene.render.image_settings.file_format = 'PNG'
    bpy.ops.render.render(write_still=True)
