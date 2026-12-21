# boss and signature bodies still in the old plain style, rebuilt to match the design pack
import sys; sys.path.insert(0, '/home/claude/blend')
from bk import *

def ancient():
    borrow('h_flagship', {'dark': 'm_0', 'plate': 'm_1', 'band': 'm_2', 'blue': 'm_3', 'plate2': 'm_4', 'vio': 'm_5', 'disc': 'm_6', 'edge': 'm_7'})

def manta():
    """the Unheard: an ancient manta, wide plated wings with violet seams, a long ridged body and a whip tail"""
    reset(); ancient()
    ball((0, 0, 0), 3.2, 'band', scale=(1.0, 3.2, .55), uv=.5)                 # body
    ball((0, -7.5, .15), 1.9, 'plate', scale=(1.2, 1.1, .6), uv=.5)            # head
    for sx in (-1, 1):
        ball((sx * 1.2, -8.6, .55), .32, 'vio', seg=14)                         # eyes
        # each wing in three plated layers, swept back, the tips curling down
        for k, (sc, z, m) in enumerate([(1.0, 0, 'plate2'), (.82, .18, 'plate'), (.6, .34, 'band')]):
            pts = [(0, -6.0 * sc), (sx * 15.5 * sc, 1.5 * sc), (sx * 16.5 * sc, 3.6 * sc), (sx * 10 * sc, 3.0 * sc), (0, 5.5 * sc)]
            wedge(pts, .3 * (1 - k * .2), m, loc=(0, 0, z - abs(k) * .05), rot=(0, sx * -.08, 0), uv=.45)
        for k in range(5):                                                       # violet seams along the wing
            a = (k + 1) / 6.0
            wedge([(sx * 2.2, -4.6 + a * 2.0), (sx * 15.0 * a + sx * 2, 1.2 * a - 4.0 + a * 4), (sx * 15.2 * a + sx * 2, 1.6 * a - 3.8 + a * 4), (sx * 2.2, -4.2 + a * 2.0)], .36, 'edge', bevel=0)
        cyl((sx * 3.6, 4.5, -.6), .7, 1.6, 'dark', axis='Y', verts=16, r2=.45)      # vents under the wing roots
        cyl((sx * 3.6, 5.35, -.6), .48, .1, 'disc', axis='Y', verts=16, bevel=0)
        glow((sx * 3.6, 5.5, -.6), 1.2, c='b9a8ff')
    for i in range(9):                                                           # the dorsal ridge
        y = -5.5 + i * 1.4
        cyl((0, y, 1.55 - abs(i - 4) * .1), .28, 1.1, 'dark', r2=.02, verts=8, bevel=0, rot=(-.4, 0, 0))
        box((0, y, 1.6 - abs(i - 4) * .1), (.9, .8, .2), 'plate', bevel=.05, uv=.5)
    tube([(0, 9.5, 0), (0, 14, .3), (.6, 19, .8), (0, 24, 1.6), (-.4, 27, 2.6)], .55, 'band', r_end=.08)
    for k in range(6): ball((0, 11 + k * 2.6, .25 + k * .35), .15, 'vio', seg=10)
    export('b_manta'); look('/tmp/look_b_manta.png')

def brood():
    """the Brood mother: a swollen carapace hung with egg pods, gold light in every seam"""
    reset()
    mat('hull_chitin', (.32, .22, .1), .45, .35)
    mat('hull2_shell', (.55, .38, .14), .4, .45)
    mat('trim_horn', (.18, .12, .07), .6, .2)
    mat('lamp_gold', (1, .78, .2), .4, 0, em=(1, .75, .2), ems=1.0)
    mat('light_egg', (1, .85, .45), .3, 0, em=(1, .7, .25), ems=1.2)
    mat('trim_wing', (.35, .26, .14), .25, .6)
    borrow('s_frigate', {'plate': 'hull2_5'})
    # abdomen in overlapping shell bands
    for i in range(7):
        y = 1.0 + i * 1.5; r = 3.4 * math.sin(math.pi * (i + .6) / 7.4) + .9
        ball((0, y, 0), r, 'hull2_shell' if i % 2 else 'hull_chitin', scale=(1.05, .55, .85), uv=.4)
        o = ring((0, y + .55, 0), r * .97, .12, 'lamp_gold', axis='Y', seg=36); o.scale = (1.06, 1, .86)
    # thorax and head
    ball((0, -3.0, .3), 2.3, 'hull_chitin', scale=(1.0, 1.25, .8), uv=.4)
    ball((0, -6.0, .4), 1.5, 'hull2_shell', scale=(1.0, 1.0, .8), uv=.4)
    for sx in (-1, 1):
        for k in range(3): ball((sx * (.6 + k * .3), -7.1, .7 + k * .1), .2 - k * .03, 'lamp_gold', seg=10)   # eye clusters
        tube([(sx * .6, -7.2, -.3), (sx * 1.4, -8.6, -.5), (sx * 1.1, -9.8, -.2), (sx * .3, -10.3, 0)], .28, 'trim_horn', r_end=.06)   # mandibles
        # legs folded under, wings like smoked glass panels on a horn frame
        for k in range(3):
            y = -4.0 + k * 1.3
            tube([(sx * 1.8, y, -.6), (sx * 3.6, y + .2, .4), (sx * 4.8, y + .5, -1.4), (sx * 4.4, y + .8, -3.0)], .22, 'trim_horn', r_end=.07)
        # wings: long smoky leaves with horn veins
        for (ln, ang, z, sw) in [(10.5, .55, 1.7, 1.0), (8.0, .95, 1.4, .8)]:
            d = Vector((sx * math.sin(ang), math.cos(ang), 0)); n = Vector((d.y, -d.x, 0)) * sx
            base = Vector((sx * 1.4, -3.0, 0))
            leaf = [base, base + d * ln * .3 + n * 1.6 * sw, base + d * ln * .75 + n * 1.5 * sw, base + d * ln, base + d * ln * .7 - n * .8 * sw, base + d * ln * .25 - n * .5 * sw]
            wedge([(v.x, v.y) for v in leaf], .07, 'trim_wing', loc=(0, 0, z), rot=(0, sx * -.22, 0), bevel=0, uv=.5)
            for f in (.35, .65):
                p0 = base + Vector((0, 0, 0)); p1 = base + d * ln * .95 + n * (f - .5) * 2.0 * sw
                tube([(p0.x, p0.y, z + .06 + abs(p0.x) * .22 * -1 * 0), (p1.x, p1.y, z + .06 - sx * p1.x * .22 * sx * (1 if sx > 0 else 1) * 0)], .07, 'trim_horn', r_end=.03)
        # egg pods slung along the abdomen, lit from inside
        for k in range(4):
            y = 2.0 + k * 2.2
            ball((sx * (3.6 - abs(k - 1.5) * .3), y, -1.6), .85, 'light_egg', scale=(1, 1.3, 1), seg=16)
            ring((sx * (3.6 - abs(k - 1.5) * .3), y, -1.6), .82, .09, 'trim_horn', axis='X', seg=24)
    cyl((0, 11.6, 0), 1.1, 1.2, 'hull_chitin', axis='Y', verts=18, r2=.5)
    cyl((0, 12.25, 0), .8, .08, 'lamp_gold', axis='Y', verts=18, bevel=0)
    glow((0, 12.4, 0), 1.6, c='ffd060')
    export('b_brood'); look('/tmp/look_b_brood.png')

def lamp():
    """a lamp the Keeper and the Throne hang round themselves: a brass lantern, not a bare light"""
    reset()
    borrow('s_frigate', {'brass': 'hull2_5', 'dark': 'dark_2'})
    mat('glass_pane', (.9, .75, .5), .1, 0, alpha=.35)
    mat('lamp_flame', (1, .7, .35), .4, 0, em=(1, .62, .28), ems=1.6)
    mat('trim_brass', (.78, .55, .25), .35, .85)
    cyl((0, 0, -2.0), 1.3, .5, 'dark', verts=6, uv=.5)
    cyl((0, 0, -2.45), .9, .4, 'trim_brass', verts=6, r2=.5)
    cyl((0, 0, 2.05), 1.35, .4, 'dark', verts=6, uv=.5)
    cyl((0, 0, 2.7), 1.25, 1.0, 'brass', verts=6, r2=.25, uv=.5)
    ball((0, 0, 3.35), .22, 'trim_brass', seg=12)
    ring((0, 0, 3.75), .45, .08, 'trim_brass', axis='X')
    for i in range(6):
        a = i * math.pi / 3 + math.pi / 6
        box((math.cos(a) * 1.18, math.sin(a) * 1.18, 0), (.16, .16, 3.7), 'trim_brass', rot=(0, 0, a), bevel=.02)
    cyl((0, 0, 0), 1.1, 3.6, 'glass_pane', verts=6, bevel=0, cap=False)
    cyl((0, 0, -.6), .32, 1.0, 'dark', verts=12)
    ball((0, 0, .2), .55, 'lamp_flame', scale=(1, 1, 1.4), seg=16)
    export('b_lamp'); look('/tmp/look_b_lamp.png')

def prism():
    """the Prism: a cluster of violet crystal in a brass cradle, a small bright heart"""
    reset()
    borrow('s_frigate', {'brass': 'hull2_5', 'dark': 'dark_2'})
    mat('hull_crystal', (.55, .42, .9), .15, .1)
    mat('hull2_crystal', (.74, .68, .95), .1, .1)
    mat('lamp_core', (.9, .8, 1), .3, 0, em=(.75, .6, 1), ems=1.6)
    mat('trim_brass', (.78, .55, .25), .35, .85)
    import random; r = random.Random(5)
    def shard(p, d, L, w, m):
        d = Vector(d).normalized(); q = d.to_track_quat('Z', 'Y').to_euler()
        cyl(tuple(Vector(p) + d * L / 2), w, L, m, verts=6, r2=w * .15, rot=q, bevel=.02)
    shard((0, 0, 0), (0, -1, .15), 5.5, .9, 'hull_crystal')
    for i in range(9):
        a = i * 2 * math.pi / 9; d = (math.cos(a) * .8, r.uniform(-.6, .6), math.sin(a) * .8)
        shard((0, 0, 0), d, r.uniform(2.0, 3.6), r.uniform(.35, .6), 'hull2_crystal' if i % 2 else 'hull_crystal')
    ball((0, 0, 0), .75, 'lamp_core', seg=16)
    ring((0, 0, 0), 2.4, .14, 'trim_brass', axis='Y')
    ring((0, 0, 0), 2.6, .1, 'trim_brass', axis='X')
    for i in range(4):
        a = i * math.pi / 2 + .4; box((math.cos(a) * 2.4, 0, math.sin(a) * 2.4), (.4, .5, .4), 'dark')
    cyl((0, 2.4, 0), .7, 1.2, 'dark', axis='Y', verts=12, r2=.45)
    cyl((0, 3.05, 0), .45, .06, 'lamp_core', axis='Y', verts=12, bevel=0)
    glow((0, 3.2, 0), .9, c='c8a8ff')
    export('b_prism'); look('/tmp/look_b_prism.png')

w = sys.argv[1:] or ['manta', 'brood', 'lamp', 'prism']
for f in w: globals()[f]()
