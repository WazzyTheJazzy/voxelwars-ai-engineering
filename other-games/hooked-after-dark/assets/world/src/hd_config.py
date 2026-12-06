"""Per-asset HD settings.

geo   : geometry knobs applied before the builder runs (lib.Q): seg = segment multiplier for
        round primitives, bev = max auto-bevel width (studs), bseg = bevel segments.
kinds : palette colour -> shader kind (or (kind, params)) overrides, see shaders.KINDS.
params: kind -> params defaults for this asset.
tex   : texture size override (default 1024 for TEX1024 names, else 512).
ao    : AO strength multiplied into the base colour (default 0.45); ao_dist: AO ray distance.
ground: add a ground plane under the asset while baking AO (contact shadow).
smooth: auto-smooth angle.  normal: bake a tangent-space normal map (default True).
budget: (min, max) triangle budget checked by tools.py.
"""

TEX1024 = {'Rod_Twig', 'Rod_Oak', 'Rod_Fiberglass', 'Rod_Carbon', 'Rod_Lantern', 'Rod_Abyss',
           'Lurker_Head', 'Lurker_Eye', 'Stall_Market', 'Stall_RodShop'}

BIG = (12000, 18000)
MED = (4000, 10000)
NAT = (0, 3000)

ROD_GEO = dict(seg=0.8, bev=0.008, bseg=2)
ROD_KINDS = {
    'twig': ('bark', dict(bscale=3.5)),
    'leafy': ('plain', dict(var=0.12, nscale=30.0)),
    'skin': ('skin', dict(cell=90.0, crevice=0.7, bump_light=0.4)),
    'skin2': ('skin', dict(cell=120.0, crevice=0.6, bump_light=0.5, belly=(0.9, 0.55, 0.9), belly_amt=0.4)),
    'cork': ('cork', dict(cscale=1.0, rings=9.0)),
    'thread': ('thread', dict(freq=900.0)),
    'rope': ('rope', dict(freq=120.0)),
    'wood': ('wood', dict(gscale=3.0, rings=7.0, pvar=0.05)),
}

LURKER_KINDS = {
    'skin': ('skin', dict(cell=1.1, crevice=0.75, bump_light=0.5, nscale=0.25, warp=0.3, warp_s=0.5,
                          back=(0.002, 0.014, 0.02), back_amt=0.75, belly=(0.03, 0.2, 0.2), belly_amt=0.6,
                          spot=(0.001, 0.008, 0.012), spot_s=0.55, spot_amt=0.6, bump=0.7, bump_dist=0.12)),
    'belly': ('skin', dict(cell=1.6, crevice=0.45, bump_light=0.3, nscale=0.3, bump=0.5, bump_dist=0.1)),
    'flesh': ('skin', dict(cell=1.4, crevice=0.55, bump_light=0.15, nscale=0.4, hi=(0.45, 0.08, 0.1), bump=0.5,
                           bump_dist=0.08)),
    'gum': ('skin', dict(cell=2.0, crevice=0.45, bump_light=0.15, nscale=0.6, hi=(0.4, 0.06, 0.08), bump=0.5,
                         bump_dist=0.06)),
    'socket': ('plain', dict(var=0.2, nscale=1.0)),
    'throat': ('plain', dict(var=0.2, nscale=0.5)),
    'fin': ('skin', dict(cell=2.5, crevice=0.35, bump_light=0.3, nscale=0.6, hi=(0.1, 0.55, 0.55), bump=0.3,
                         bump_dist=0.05)),
    'horn': ('bone', dict()),
}

NAT_KINDS = {
    'needles': ('leaf', dict(lscale=2.4)),
    'canopy': ('leaf', dict(lscale=1.0)),
    'rock': ('stone', dict(moss=0.95, sscale=0.8, moss_thr=0.4, crack=0.35)),
    'blade': ('grass', dict()),
    'mud': ('stone', dict(sscale=2.5, crack=0.15)),
    'fuzz': ('leather', dict(lscale=0.6)),
    'pad': ('pad', dict(veins=9.0)),
    'petal': ('gloss', dict()),
    'mossy': ('leaf', dict(lscale=3.0)),
    'shroom': ('skin', dict(cell=6.0, crevice=0.1, bump_light=0.2, spot=(1.0, 0.95, 0.85), spot_s=4.0,
                            spot_amt=0.95)),
    'endgrain': ('endgrain', dict(rings=8.0, rmax=0.93)),
    'paint': ('gloss', dict()),
}

PROP_KINDS = {
    'pile': ('wood', dict(gscale=0.7, rings=6.0, pvar=0.05, wear=0.2)),
    'iron': ('metal', dict(tarnish=0.7, tarnish_col=(0.09, 0.035, 0.015))),
    'algae': ('skin', dict(cell=5.0, crevice=0.4, bump_light=0.3, nscale=2.0)),
    'barnacle': ('stone', dict(sscale=6.0, crack=0.2)),
    'rope': ('rope', dict(freq=40.0)),
    'endgrain': ('endgrain', dict(rings=10.0, rmax=0.6)),
    'gloss': ('gloss', dict()),
    'canvas': ('fabric', dict(weave=60.0)),
}
STALL_KINDS = dict(PROP_KINDS, green='fabric', white='fabric', blue='fabric', dark_green='paint', navy='paint',
                   red='gloss', orange='gloss', yellow='gloss', sky='skin', salmon='skin', teal='skin',
                   cream=('plain', dict(var=0.02)))

CFG = {
    # ------------------------------------------------------------------ rods
    'Rod_Twig': dict(budget=BIG, geo=dict(ROD_GEO, seg=1.0), ao_dist=0.15, grad=1.0, smooth=50, kinds=ROD_KINDS),
    'Rod_Oak': dict(budget=BIG, geo=ROD_GEO, ao_dist=0.15, grad=1.0, smooth=50, kinds=ROD_KINDS),
    'Rod_Fiberglass': dict(budget=BIG, geo=ROD_GEO, ao_dist=0.15, grad=1.0, smooth=50, kinds=ROD_KINDS),
    'Rod_Carbon': dict(budget=BIG, geo=ROD_GEO, ao_dist=0.15, grad=1.0, smooth=50, kinds=ROD_KINDS),
    'Rod_Lantern': dict(budget=BIG, geo=dict(ROD_GEO, seg=0.68), ao_dist=0.15, grad=1.0, smooth=50, kinds=ROD_KINDS),
    'Rod_Abyss': dict(budget=BIG, geo=dict(ROD_GEO, seg=0.66), ao_dist=0.15, grad=1.0, smooth=50, kinds=ROD_KINDS),
    # ------------------------------------------------------------------ monster
    'Lurker_Head': dict(budget=BIG, ao_dist=3.0, smooth=70, grad=1.0, kinds=LURKER_KINDS, ao=0.5, rough=0.35),
    'Lurker_Eye': dict(budget=BIG, ao_dist=0.8, smooth=70, grad=1.0, ao=0.3, rough=0.2),
    # ------------------------------------------------------------------ aquarium
    'Plot_Floor': dict(budget=MED, geo=dict(bev=0.06), params=dict(wood=dict(gscale=0.4, rings=5.0, line=0.9, pvar=0.12)), ao_dist=0.8, cull_down=2.0, uv_margin=0.002),
    'Aquarium_Pedestal': dict(budget=MED, geo=dict(seg=1.7, bev=0.04), ao_dist=0.6, ground=True),
    'Aquarium_Glass': dict(budget=(1500, 10000), kinds=dict(ice=('gloss', dict())), geo=dict(seg=2.0, bev=0.03), ao_dist=0.5, ao=0.3),
    'CollectPad': dict(budget=MED, kinds=dict(yellow='metal', dark_orange='metal', glow_yellow=('glow', dict(rings=1.6))), geo=dict(seg=2.0, bev=0.04), ao_dist=0.5),
    # ------------------------------------------------------------------ dock / buildings / props
    'Dock_Deck': dict(budget=MED, kinds=PROP_KINDS, geo=dict(bev=0.04), ao_dist=0.6,
                      ao_neighbors=[(10, 0, 0), (-10, 0, 0), (0, 10, 0), (0, -10, 0)]),
    'Dock_Post': dict(budget=MED, kinds=PROP_KINDS, geo=dict(seg=2.0, bev=0.05), ao_dist=0.6),
    'Dock_Railing': dict(budget=MED, kinds=PROP_KINDS, geo=dict(seg=2.0, bev=0.05), ao_dist=0.6),
    'Stall_Market': dict(budget=BIG, kinds=STALL_KINDS, geo=dict(seg=1.3, bev=0.05), ao_dist=1.5, ground=True),
    'Stall_RodShop': dict(budget=BIG, kinds=dict(STALL_KINDS, green='gloss'), geo=dict(seg=1.3, bev=0.05), ao_dist=1.5, ground=True),
    'Beacon': dict(budget=MED, fit=(3.14, 6.95, 3.0), kinds=dict(PROP_KINDS, coal='embers', dark_gray=('stone', dict(sscale=1.5))), params=dict(stone=dict(moss=0.5, moss_thr=0.6)), geo=dict(seg=2.0, bev=0.06), ao_dist=0.8, ground=True),
    'Leaderboard_Board': dict(budget=MED, kinds=dict(PROP_KINDS, cream=('plain', dict(var=0.02)), yellow='metal'), geo=dict(seg=2.0, bev=0.06), ao_dist=1.0, ground=True),
    'Boat': dict(budget=MED, fit=(5.82, 2.85, 13.83), kinds=PROP_KINDS, geo=dict(seg=1.5, bev=0.04), ao_dist=1.0),
    'Lantern': dict(budget=MED, kinds=dict(PROP_KINDS, dark_gray='iron'), geo=dict(seg=3.0, bev=0.02), ao_dist=0.25),
    'Bobber': dict(budget=MED, kinds=dict(PROP_KINDS, red='gloss', white='gloss'), geo=dict(seg=4.0, bev=0.01), ao_dist=0.15),
    'Crate': dict(budget=MED, kinds=dict(PROP_KINDS, sky='skin', salmon='skin', cream=('plain', dict(var=0.03))), geo=dict(seg=2.0, bev=0.04), ao_dist=0.6, ground=True),
    'Barrel': dict(budget=MED, kinds=PROP_KINDS, geo=dict(seg=1.0, bev=0.04), ao_dist=0.6, ground=True),
    'Buoy': dict(budget=MED, kinds=NAT_KINDS, geo=dict(seg=2.0, bev=0.03), ao_dist=0.5),
    # ------------------------------------------------------------------ nature (instanced, cheap)
    'Tree_Pine': dict(budget=NAT, smooth=75, fit=(7.71, 22.16, 7.83), kinds=NAT_KINDS, ao_dist=2.0, ground=True),
    'Tree_Round': dict(budget=NAT, smooth=180, fit=(12.24, 17.67, 11.89), kinds=NAT_KINDS, ao_dist=2.0, ground=True),
    'Bush': dict(budget=NAT, smooth=180, fit=(6.07, 3.64, 5.94), kinds=NAT_KINDS, ao_dist=1.0, ground=True),
    'Rock_A': dict(budget=NAT, fit=(6.65, 3.43, 5.4), kinds=NAT_KINDS, ao_dist=1.0, ground=True),
    'Rock_B': dict(budget=NAT, fit=(9.14, 4.61, 6.64), kinds=NAT_KINDS, ao_dist=1.0, ground=True),
    'Rock_C': dict(budget=NAT, fit=(3.36, 2.92, 2.92), kinds=NAT_KINDS, ao_dist=0.6, ground=True),
    'Reeds': dict(budget=NAT, fit=(3.67, 5.76, 3.36), kinds=NAT_KINDS, ao_dist=0.8),
    'Cattails': dict(budget=NAT, smooth=80, fit=(2.89, 5.65, 2.91), kinds=NAT_KINDS, ao_dist=0.8),
    'LilyPad': dict(budget=NAT, smooth=75, fit=(3.95, 0.21, 3.98), kinds=NAT_KINDS, ao_dist=0.3),
    'LilyFlower': dict(budget=NAT, smooth=80, fit=(1.52, 1.19, 1.52), kinds=NAT_KINDS, ao_dist=0.3),
    'Log': dict(budget=NAT, smooth=70, fit=(10.14, 2.22, 2.0), kinds=NAT_KINDS, ao_dist=0.8),
}
