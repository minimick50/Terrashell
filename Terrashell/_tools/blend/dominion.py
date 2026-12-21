# the Dominion's fort, outpost and shield pylon, in the black and red of the design pack's Dominion fleet
import sys; sys.path.insert(0, '/home/claude/blend')
from bk import *

def dmats():
    borrow('n_frigate', {'hull': 'hull_0', 'hull2': 'hull2_5', 'dark': 'dark_2', 'hazard': 'hazard_4', 'lamp': 'lamp_6', 'glow': 'glow_15', 'beacon': 'beacon_12'})

def tower(x, y, z, h, r=1.1, gun=True):
    cyl((x, y, z + h / 2), r, h, 'hull', verts=8, uv=.5)
    cyl((x, y, z + h * .72), r * 1.06, .25, 'lamp', verts=8, bevel=0)
    cyl((x, y, z + h + .3), r * 1.25, .6, 'dark', verts=8)
    cyl((x, y, z + h + .8), r * .8, .5, 'hull2', verts=8, r2=r * .5)
    if gun:
        d = Vector((x, y, 0)).normalized() if abs(x) + abs(y) > .1 else Vector((0, -1, 0))
        q = d.to_track_quat('Z', 'Y').to_euler()
        cyl((x + d.x * r * 1.2, y + d.y * r * 1.2, z + h + .4), .16, 1.8, 'dark', verts=10, rot=q)
    ball((x, y, z + h + 1.15), .16, 'beacon', seg=8)

def fort():
    reset(); dmats()
    R = 16.0
    cyl((0, 0, 0), R, 2.4, 'hull', verts=8, uv=.6)                        # the deck
    cyl((0, 0, -3.2), R * .95, 4.0, 'dark', verts=8, r2=R * .45, uv=.6)   # sloped skirt underneath
    cyl((0, 0, -5.6), R * .4, 1.2, 'hull2', verts=8, uv=.6)
    cyl((0, 0, -6.4), R * .25, .3, 'glow', verts=8, bevel=0)
    for i in range(8):
        a = i * math.pi / 4 + math.pi / 8; b = a + math.pi / 4
        p = Vector((math.cos(a), math.sin(a), 0)) * R * .96; q = Vector((math.cos(b), math.sin(b), 0)) * R * .96
        m = (p + q) / 2; L = (q - p).length
        box((m.x, m.y, 2.4), (L * .9, 1.0, 2.4), 'hull2', rot=(0, 0, math.atan2(q.y - p.y, q.x - p.x)), uv=.5)    # walls
        box((m.x * .985, m.y * .985, 1.5), (L * .7, 1.06, .3), 'lamp', rot=(0, 0, math.atan2(q.y - p.y, q.x - p.x)), bevel=0)
        box((m.x * .9, m.y * .9, 1.25), (L * .8, .5, .12), 'hazard', rot=(0, 0, math.atan2(q.y - p.y, q.x - p.x)), bevel=0)
        tower(p.x, p.y, 1.2, 4.0)
    # the keep: stepped, with the burning eye
    cyl((0, 0, 2.6), 7.0, 2.8, 'hull2', verts=8, uv=.5)
    cyl((0, 0, 5.0), 5.0, 2.2, 'hull', verts=8, uv=.5)
    cyl((0, 0, 7.0), 3.2, 2.0, 'dark', verts=8, r2=2.4, uv=.5)
    ball((0, 0, 8.6), 1.9, 'dark', seg=20)
    ball((0, -1.35, 8.75), 1.0, 'glow', scale=(1, .5, 1), seg=20)
    ring((0, -1.0, 8.75), 1.25, .14, 'hull2', axis='Y')
    for i in range(8):
        a = i * math.pi / 4
        box((math.cos(a) * 5.05, math.sin(a) * 5.05, 5.0), (.5, 1.8, .5), 'lamp', rot=(0, 0, a), bevel=0)
    for i in range(4):                                                    # landing pads between keep and walls
        a = i * math.pi / 2 + math.pi / 4
        cyl((math.cos(a) * 10.5, math.sin(a) * 10.5, 1.3), 2.0, .2, 'dark', verts=16)
        ring((math.cos(a) * 10.5, math.sin(a) * 10.5, 1.42), 1.7, .07, 'hazard')
    export('b_fort'); look('/tmp/look_b_fort.png')

def post():
    reset(); dmats()
    mat('rock_stone', (.24, .2, .18), .9, .05)
    M['rock'] = M['rock_stone']
    ball((0, 0, -6.0), 9.0, 'rock', scale=(1.25, 1.1, .8), seg=20, uv=1.5)        # the rock it's bolted to
    ball((3.0, 2.0, -11.0), 4.5, 'rock', seg=14, uv=1.5)
    cyl((0, 0, 0), 13.5, 1.2, 'hull', verts=6, uv=.6)                                # deck
    for i in range(6):
        a = i * math.pi / 3; box((math.cos(a) * 12.6, math.sin(a) * 12.6, -1.2), (2.2, .8, 3.2), 'dark', rot=(0, 0, a))   # clamps into the rock
    # barracks: long blocks with rows of red windows
    for j, (x, y, w, h) in enumerate([(-5, -4, 7, 3.0), (5, -5, 6, 2.4), (-6, 4.5, 5, 2.6)]):
        box((x, y, .6 + h / 2), (w, 3.2, h), 'hull2', uv=.5)
        box((x, y, .6 + h + .25), (w * 1.04, 3.4, .5), 'dark')
        for k in range(int(w)):
            box((x - w / 2 + .6 + k, y - 1.62, .6 + h * .6), (.45, .06, .5), 'lamp', bevel=0)
        box((x, y + 1.62, .9), (1.6, .06, 1.4), 'hazard', bevel=0)
    # hangar with a lit door
    box((5.5, 4.0, 2.6), (6, 5, 4.0), 'hull', uv=.5)
    box((5.5, 1.47, 2.0), (4.2, .08, 2.8), 'dark', bevel=0)
    box((5.5, 1.43, 3.5), (4.2, .06, .2), 'lamp', bevel=0)
    # comm mast: a lattice tower with a red beacon and a dish
    for k in range(10):
        z = 1 + k * 1.3; s = 1.2 - k * .08
        for c in [(s, s), (-s, s), (s, -s), (-s, -s)]:
            pass
        box((0, 0, z), (s * 2, s * 2, .15), 'dark', bevel=0)
    for c in [(1, 1), (-1, 1), (1, -1), (-1, -1)]:
        tube([(c[0] * 1.2, c[1] * 1.2, .6), (c[0] * .4, c[1] * .4, 13.5)], .12, 'hull2')
    ball((0, 0, 14.0), .45, 'beacon', seg=12)
    cyl((0, 0, 13.0), .2, 2.4, 'dark', verts=8)
    o = cyl((1.4, 0, 10.0), 1.4, .3, 'hull2', verts=20, r2=.2); o.rotation_euler = (0, 1.1, 0)
    tower(-10.0, 0, .6, 5.0, 1.3); tower(9.0, -8.5, .6, 4.0, 1.1); tower(-2, 10.5, .6, 4.5, 1.1)
    export('b_post'); look('/tmp/look_b_post.png')

def pylon():
    reset(); dmats()
    cyl((0, 0, .4), 2.0, .8, 'dark', verts=6)
    for i in range(3):
        a = i * 2 * math.pi / 3
        wedge([(0, 0), (2.4, 0), (1.0, 3.2), (0, 3.6)], .25, 'hull2', loc=(0, 0, 0), rot=(math.pi / 2, 0, a), uv=.5)
    for k in range(5):
        z = 1.2 + k * 1.3; r = 1.25 - k * .12
        cyl((0, 0, z), r, 1.1, 'hull', verts=6, uv=.5)
        cyl((0, 0, z + .62), r * 1.08, .16, 'lamp', verts=6, bevel=0)
    cyl((0, 0, 7.4), .55, 1.1, 'dark', verts=8)
    o = cyl((0, 0, 8.1), 1.5, .5, 'hull2', verts=20, r2=.4)
    ball((0, 0, 8.35), .45, 'glow', seg=14)
    ring((0, 0, 7.95), 1.2, .08, 'lamp')
    export('b_pylon'); look('/tmp/look_b_pylon.png')

w = sys.argv[1:] or ['fort', 'post', 'pylon']
for f in w: globals()[f]()
