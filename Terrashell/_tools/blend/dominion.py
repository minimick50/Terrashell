# the Dominion's fort, outpost and shield pylon, in the black and red of the design pack's Dominion fleet
import sys
from bk import *
from bk import _fin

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

def many(L, m, bevel=0.0, uv=1.0):
    """a lot of boxes made as one part: each is (middle, size, turn about Z[, tilt about its own X])"""
    me = bpy.data.meshes.new('many'); bm = bmesh.new()
    for q in L:
        rot = Euler((q[3] if len(q) > 3 else 0, 0, q[2] if len(q) > 2 else 0)).to_matrix().to_4x4()
        bmesh.ops.create_cube(bm, size=1.0, matrix=Matrix.Translation(q[0]) @ rot @ Matrix.Diagonal((*q[1], 1)))
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('many', me); bpy.context.collection.objects.link(o)
    _fin(o, m, bevel, uv)
    for q in o.modifiers: q.segments = 1        # small things, and hundreds of them
    return o

def at(a, r, z, side=0.0):
    """a place at an angle and a distance from the middle, and so far along the wall there"""
    return (math.cos(a) * r - math.sin(a) * side, math.sin(a) * r + math.cos(a) * side, z)

def cannon(p, a, r, n, long, up=.28):
    """a turret that looks outward along a, with n barrels"""
    d = Vector((math.cos(a) * math.cos(up), math.sin(a) * math.cos(up), math.sin(up))); q = d.to_track_quat('Z', 'Y').to_euler(); s_ = Vector((-math.sin(a), math.cos(a), 0)); p = Vector(p)
    cyl(p, r * 1.15, r * .5, 'iron', verts=16); cyl(p + Vector((0, 0, r * .5)), r, r * .7, 'hull', verts=10, r2=r * .74, rot=(0, 0, a), uv=.6)
    many([((p + Vector((0, 0, r * .55)) + Vector((d.x, d.y, 0)).normalized() * r * .75), (r * .7, r * 1.35, r * .62), a)], 'dark', .03)
    for k in range(n):
        o_ = s_ * (k - (n - 1) / 2) * r * .62; b = p + o_ + Vector((0, 0, r * .6))
        cyl(b + d * (r * .8 + long / 2), r * .15, long, 'iron', verts=12, rot=q); cyl(b + d * (r * .8 + long * .22), r * .23, long * .34, 'dark', verts=12, rot=q); cyl(b + d * (r * .8 + long), r * .22, long * .1, 'dark', verts=12, rot=q)
    ball(p + Vector((0, 0, r * .95)) - Vector((d.x, d.y, 0)) * r * .4, r * .12, 'beacon', seg=8)

def fort():
    import random
    reset(); dmats(); rn = random.Random(4)
    mat('iron_plate', (.085, .078, .074), .62, .55)
    R = 16.0; C = math.pi / 4; W_ = R * math.cos(C / 2)
    win, plate, ribs, haz, slabs, grey = [], [], [], [], [], []
    # underneath: three great steps, ribbed all the way round, with people living in them, and the drive that holds it where it is
    cyl((0, 0, -.35), R, 1.7, 'dark', verts=8, uv=.5, rot=(0, 0, C / 2)); cyl((0, 0, -.1), R * 1.025, .5, 'hull', verts=8, uv=.5, rot=(0, 0, C / 2))
    cyl((0, 0, -2.6), R * .93, 2.8, 'iron', verts=8, r2=R * .8, uv=.5, rot=(math.pi, 0, C / 2)); cyl((0, 0, -4.1), R * .82, .4, 'hull2', verts=8, uv=.5, rot=(0, 0, C / 2))
    cyl((0, 0, -5.7), R * .74, 2.8, 'dark', verts=8, r2=R * .52, uv=.5, rot=(math.pi, 0, C / 2)); cyl((0, 0, -7.2), R * .54, .4, 'hull', verts=8, uv=.5, rot=(0, 0, C / 2))
    cyl((0, 0, -8.6), R * .46, 2.4, 'iron', verts=8, r2=R * .24, uv=.5, rot=(math.pi, 0, C / 2)); cyl((0, 0, -10.0), R * .20, .5, 'glow', verts=16, bevel=0); ring((0, 0, -9.9), R * .22, .22, 'dark', seg=32)
    for i in range(8):
        a = i * C
        for k in range(-3, 4):
            ribs.append((at(a, W_ * .885, -2.6, k * 1.55), (.5, .34, 2.9), a, 0)); ribs.append((at(a, W_ * .64, -5.7, k * 1.05), (.55, .26, 2.9), a, 0))
            if k < 3:
                for z in (-1.75, -2.5, -3.2): win.append((at(a, W_ * (.93 + (z + 2.6) * .045), z, k * 1.55 + .77), (.12, .62, .22), a)) if rn.random() < .8 else None
                for z in (-5.0, -5.8): win.append((at(a, W_ * (.672 + (z + 5.4) * .075), z, k * 1.05 + .52), (.12, .4, .18), a)) if rn.random() < .7 else None
        # the anchor chains' housings, hanging at the corners
        b = a + C / 2
        box(at(b, R * .88, -2.7), (1.5, 1.7, 3.6), 'hull', bevel=.12, rot=(0, 0, b), uv=.5); box(at(b, R * .9, -4.9), (.9, 1.0, 1.6), 'dark', bevel=.08, rot=(0, 0, b)); box(at(b, R * .965, -2.3), (.1, .9, .3), 'lamp', bevel=0, rot=(0, 0, b))
        tube([at(b, R * .72, -4.2), at(b, R * .70, -5.4), at(b, R * .58, -7.0), at(b, R * .42, -8.2)], .22, 'iron')
    # the deck, laid in plates that don't quite match
    for x in range(-14, 15, 2):
        for y in range(-14, 15, 2):
            d = math.hypot(x, y)
            if d < 7.0 or max(abs(x), abs(y), (abs(x) + abs(y)) * .7071) > 13.2: continue
            h = rn.choice([.06, .1, .1, .16]); (slabs if rn.random() < .7 else grey).append(((x, y, .5 + h / 2), (1.9, 1.9, h), 0))
    # the walls. each leans in, armoured outside, with a walk along the top and guns in the middle
    L_ = 2 * R * math.sin(C / 2)
    for i in range(8):
        a = i * C; r0 = W_ * .955
        wedge([(-1.0, 0), (1.05, 0), (.5, 3.4), (-.75, 3.4)], L_ * .92, 'iron', loc=at(a, r0, .4), rot=(math.pi / 2, 0, a), bevel=.05, uv=.5)
        box(at(a, r0 - .12, 3.95), (1.7, L_ * .92, .3), 'hull2', bevel=.05, rot=(0, 0, a), uv=.5)
        for k in range(-4, 5):
            s_ = k * L_ * .098
            ribs.append((at(a, r0 + .95, 1.7, s_), (.55, .26, 2.9), a, 0)); plate.append((at(a, r0 + .62, 4.3, s_), (.34, .78, .62), a))
            if k < 4:
                m_ = s_ + L_ * .049
                if rn.random() < .86: plate.append((at(a, r0 + .98, 1.1, m_), (.2, .92, 1.15), a))
                win.append((at(a, r0 + .82, 2.25, m_), (.12, .66, .2), a)); win.append((at(a, r0 + .7, 2.85, m_), (.12, .66, .14), a)) if rn.random() < .75 else None
        for k in range(12): haz.append((at(a, r0 - 1.55, .74, (k - 5.5) * L_ * .068), (.36, L_ * .034, .04), a))
        cannon(at(a, r0 - .1, 4.35), a, .92, 2, 2.6)
        # barracks against the inside, with a stove going in each
        if i % 2 == 0:
            for q in (-1, 1):
                c = at(a, W_ * .80, 0, q * 2.7); h = 1.5 + rn.random() * .9
                box((c[0], c[1], .55 + h / 2), (1.7, 2.5, h), 'dark', bevel=.05, rot=(0, 0, a), uv=.5); box((c[0], c[1], .62 + h), (1.95, 2.75, .2), 'hull', bevel=.04, rot=(0, 0, a), uv=.5)
                for z in range(2):
                    for k in range(4): win.append((at(a, W_ * .80 - .87, .95 + z * .62, q * 2.7 + (k - 1.5) * .56), (.06, .3, .3), a)) if rn.random() < .8 else None
                p = at(a, W_ * .82, .6 + h + .7, q * 3.4); cyl(p, .2, 1.5, 'iron', verts=12); cyl((p[0], p[1], p[2] + .75), .26, .16, 'dark', verts=12); cyl((p[0], p[1], p[2] + .82), .15, .06, 'lamp', verts=10, bevel=0)
    # corner towers: a drum with fins, three floors of windows, a gun on the roof
    for i in range(8):
        b = i * C + C / 2; x, y, _ = at(b, R * .955, 0)
        cyl((x, y, 1.6), 1.85, 4.4, 'iron', verts=8, r2=1.45, uv=.5, rot=(0, 0, b)); cyl((x, y, 4.1), 1.72, .5, 'hull', verts=8, uv=.5, rot=(0, 0, b)); cyl((x, y, 5.1), 1.35, 1.7, 'dark', verts=8, uv=.5, rot=(0, 0, b)); cyl((x, y, 6.1), 1.75, .4, 'hull2', verts=8, uv=.5, rot=(0, 0, b))
        for k in range(8):
            c = b + k * C + C / 2; e = b + k * C
            ribs.append(((x + math.cos(c) * 1.62, y + math.sin(c) * 1.62, 1.9), (.3, .3, 3.9), c, 0)); plate.append(((x + math.cos(e) * 1.55, y + math.sin(e) * 1.55, 6.5), (.24, .8, .42), e))
            for z in (1.3, 2.3, 3.2): win.append(((x + math.cos(e) * (1.70 - z * .055), y + math.sin(e) * (1.70 - z * .055), z), (.1, .42, .3), e)) if rn.random() < .7 else None
            win.append(((x + math.cos(e) * 1.27, y + math.sin(e) * 1.27, 5.1), (.1, .66, .36), e))
        cannon((x, y, 6.6), b, 1.15, 2, 3.4, .22)
        if i % 2: tube([(x - math.cos(b) * .9, y - math.sin(b) * .9, 6.3), (x - math.cos(b) * .9, y - math.sin(b) * .9, 10.4)], .07, 'iron', r_end=.03); ball((x - math.cos(b) * .9, y - math.sin(b) * .9, 10.5), .15, 'beacon', seg=8)
    # the keep: four steps with buttresses, every floor of it lit, and a crown of horns round the eye
    for z, h, r1, r2, m_ in ((2.0, 3.2, 6.9, 6.2, 'iron'), (4.7, 2.4, 5.6, 5.0, 'dark'), (7.0, 2.4, 4.4, 3.8, 'iron'), (9.0, 1.8, 3.2, 2.7, 'dark')):
        cyl((0, 0, z), r1, h, m_, verts=16, r2=r2, uv=.5); cyl((0, 0, z + h / 2 + .1), r2 * 1.07, .28, 'hull' if m_ == 'iron' else 'hull2', verts=16, uv=.5)
        n = 16
        for k in range(n):
            e = (k + .5) * 2 * math.pi / n; r_ = (r1 + r2) / 2 * .985
            for f in range(int(h / .72)):
                for q in (-.24, .24):
                    if rn.random() < .82: win.append((at(e, r_ + (r1 - r2) * (.5 - (f + .8) * .72 / h) + .0, z - h / 2 + .55 + f * .72, q * r_ * .36), (.1, r_ * .115, .3), e))
            g_ = k * 2 * math.pi / n; ribs.append((at(g_, r_ + .22, z, 0), (.6 if k % 2 else .95, .34, h * 1.04), g_, 0))
    for k in range(8):
        e = k * C + C / 2
        wedge([(0, 0), (2.7, 0), (1.5, 2.2), (.5, 5.4), (0, 5.6)], .5, 'hull', loc=at(e, 5.3, .5), rot=(math.pi / 2, 0, e), bevel=.05, uv=.5)      # flying buttresses
        tube([at(e, 5.0, 6.2), at(e, 4.5, 8.4), at(e, 3.9, 10.4), at(e, 2.7, 12.6), at(e, 1.9, 13.7)], .42, 'dark', r_end=.07, seg=10); tube([at(e, 4.62, 7.4), at(e, 4.48, 8.6), at(e, 3.98, 10.2)], .09, 'lamp', r_end=.05)
    cyl((0, 0, 10.2), 2.5, .8, 'hull', verts=16, r2=2.1); ball((0, 0, 11.6), 1.95, 'dark', seg=28); ball((0, -.85, 11.7), 1.42, 'glow', scale=(1, .82, 1), seg=24); ring((0, -1.25, 11.7), 1.5, .2, 'iron', axis='Y', seg=36); ring((0, -1.05, 11.7), 1.78, .12, 'hull', axis='Y', seg=36)
    ball((0, -1.98, 11.7), .5, 'dark', scale=(.42, .3, 1.5), seg=16)
    # what stands about on the deck: pads with ships' lights, two long guns, tanks, pipes from one to another
    for i in range(4):
        a = i * math.pi / 2 + C; p = at(a, 10.4, .62)
        cyl(p, 2.0, .3, 'iron', verts=24); ring((p[0], p[1], .8), 1.65, .07, 'hazard'); ring((p[0], p[1], .8), .8, .05, 'lamp')
        for k in range(8): win.append(((p[0] + math.cos(k * C) * 1.9, p[1] + math.sin(k * C) * 1.9, .85), (.12, .12, .14), k * C))
        for q in (-1, 1):
            t = at(a, 8.2, 1.2, q * 2.6); cyl(t, .55, 1.5, 'hull2', verts=16); ball((t[0], t[1], 1.95), .55, 'iron', scale=(1, 1, .5), seg=16); ring((t[0], t[1], 1.3), .57, .05, 'dark', seg=20)
            tube([(t[0], t[1], .75), at(a, 7.4, .75, q * 2.4), at(a, 6.7, .75, q * 1.8), at(a, 6.5, 2.2, q * 1.7)], .12, 'iron')
        for k in range(5):
            t = at(a, 12.4, 0, (k - 2) * .95); s_ = .5 + rn.random() * .3; plate.append(((t[0], t[1], .55 + s_ / 2), (s_, s_ * 1.2, s_), a + rn.random() * .5))
    many(slabs, 'dark', .02); many(grey, 'iron', .02); many(ribs, 'dark', .03); many(plate, 'hull', .03, .6); many(win, 'lamp'); many(haz, 'hazard')
    export('b_fort'); look('look_b_fort.png', views=((-70, 24), (-40, 55), (-90, -18)), size=(700, 600))

def post():
    import random
    reset(); dmats(); rn = random.Random(9)
    mat('rock_stone', (.24, .2, .18), .9, .05); M['rock'] = M['rock_stone']
    mat('iron_plate', (.085, .078, .074), .62, .55)
    win, plate, ribs, slabs, grey = [], [], [], [], []
    # the rock it's bolted to: cut back in shelves, with galleries dug into it
    for x, y, z, r, q in ((0, 0, -6.4, 8.6, (1.25, 1.1, .8)), (3.4, 2.4, -11.6, 4.6, (1, 1, 1.1)), (-6.5, 3.0, -5.6, 4.6, (1, 1, .9)), (6.8, -3.6, -5.2, 4.4, (1.1, 1, .8)), (-3.0, -5.0, -9.0, 4.2, (1, 1, 1)), (1.4, 0.6, -15.4, 2.4, (1, 1, 1.5))):
        o = ball((x, y, z), r, 'rock', scale=q, seg=14, uv=1.5)
        for v in o.data.vertices: v.co *= 1.0 + rn.uniform(-.09, .09)
        for f in o.data.polygons: f.use_smooth = False
    for k in range(26):
        a = k * 2 * math.pi / 26 + rn.random() * .1; z = -3.0 - (k % 3) * 1.5; r_ = 11.6 - (k % 3) * .7 - 1.6 * abs(math.sin(a)); slabs.append((at(a, r_ - 1.8, z), (3.6, 1.0, .8), a)); win.append((at(a, r_ + .01, z), (.08, .62, .4), a))
    for a in (.4, 2.2, 3.9, 5.3): tube([at(a, 11.5, -.6), at(a, 11.9, -3.0), at(a + .1, 10.6, -5.4), at(a + .1, 8.0, -7.4)], .28, 'iron')
    cyl((0, 0, -.1), 13.5, 1.0, 'dark', verts=6, uv=.5, rot=(0, 0, math.pi / 6)); cyl((0, 0, .1), 13.85, .4, 'hull', verts=6, uv=.5, rot=(0, 0, math.pi / 6))
    W_ = 13.5 * math.cos(math.pi / 6)
    for i in range(6):
        a = i * math.pi / 3 + math.pi / 6; b = i * math.pi / 3
        box(at(b, 12.7, -1.5), (2.2, 1.1, 3.6), 'dark', bevel=.08, rot=(0, 0, b)); box(at(b, 12.0, -3.6), (1.2, .8, 2.2), 'iron', bevel=.06, rot=(0, .35, b)); box(at(b, 13.85, -.9), (.08, .7, .3), 'lamp', bevel=0, rot=(0, 0, b))
        # a parapet, waist high, with gaps to shoot from
        for k in range(-6, 7):
            plate.append((at(a, W_ - .2, .85, k * .98), (.4, .72, .9), a)); ribs.append((at(a, W_ + .15, -.3, k * .98), (.3, .22, 1.2), a))
    for x in range(-12, 13, 2):
        for y in range(-12, 13, 2):
            if math.hypot(x, y) > 11.2: continue
            h = rn.choice([.06, .1, .14]); (slabs if rn.random() < .7 else grey).append(((x, y, .42 + h / 2), (1.9, 1.9, h), 0))
    # barracks: long blocks under heavy lids, buttressed, two rows of windows and a stove each
    for x, y, w, h, t in ((-5.2, -4.4, 7, 3.0, .12), (5.2, -5.6, 6, 2.5, -.2), (-6.2, 4.8, 5, 2.7, .3)):
        c = Vector((x, y, 0)); u = Vector((math.cos(t), math.sin(t), 0)); v = Vector((-math.sin(t), math.cos(t), 0))
        box((x, y, .5 + h / 2), (w, 3.2, h), 'iron', bevel=.06, rot=(0, 0, t), uv=.5); box((x, y, .5 + h + .15), (w * 1.05, 3.6, .3), 'hull', bevel=.05, rot=(0, 0, t), uv=.5); box((x, y, .5 + h + .6), (w * .86, 2.2, .7), 'dark', bevel=.08, rot=(0, 0, t), uv=.5)
        for q in (-1, 1):
            for k in range(int(w) + 1):
                p = c + u * (k - w / 2) + v * q * 1.68; ribs.append(((p.x, p.y, .5 + h * .48), (.24, .34, h * .96), t))
                if k < int(w):
                    for z in (.32, .68):
                        p = c + u * (k + .5 - w / 2) + v * q * 1.63; win.append(((p.x, p.y, .5 + h * z), (.5, .07, .36), t)) if rn.random() < .85 else None
        for q in (-.3, .3):
            p = c + u * w * q; cyl((p.x, p.y, .5 + h + 1.5), .26, 1.5, 'iron', verts=12); cyl((p.x, p.y, .5 + h + 2.25), .34, .2, 'dark', verts=12); cyl((p.x, p.y, .5 + h + 2.36), .2, .05, 'lamp', verts=10, bevel=0)
    # a hangar with its door half up and the lights on inside
    box((5.6, 4.4, 2.5), (6.2, 5, 4.0), 'iron', bevel=.08, uv=.5); cyl((5.6, 4.4, 4.5), 2.55, 6.3, 'dark', axis='X', verts=16, uv=.5)
    for k in range(5): ring((3.0 + k * 1.3, 4.4, 4.5), 2.6, .13, 'hull', axis='X', seg=24)
    box((5.6, 1.86, 1.9), (4.4, .1, 2.7), 'lamp', bevel=0); box((5.6, 1.78, 2.9), (4.5, .16, .9), 'dark', bevel=.02)
    for q in (-1, 1): box((5.6 + q * 2.5, 1.75, 2.2), (.45, .5, 3.4), 'hull', bevel=.04)
    for k in range(5): slabs.append(((3.8 + k * .9, -.2, .52), (.12, 3.2, .06), 0)); win.append(((3.8 + k * .9, -1.9, .56), (.16, .16, .1), 0))
    # the mast: a lattice, braced, with a dish that never stops listening
    for x, y in ((1, 1), (-1, 1), (1, -1), (-1, -1)): tube([(x * 1.5, y * 1.5, .5), (x * .35, y * .35, 14.5)], .13, 'iron')
    for k in range(9):
        z = 1.2 + k * 1.5; s_ = 1.5 - (z - .5) * .082; e = 1.5 - (z + 1.0) * .082
        for x, y, x2, y2 in ((1, 1, -1, 1), (-1, 1, -1, -1), (-1, -1, 1, -1), (1, -1, 1, 1)):
            tube([(x * s_, y * s_, z), (x2 * s_, y2 * s_, z)], .06, 'iron', seg=6); tube([(x * s_, y * s_, z), (x2 * e, y2 * e, z + 1.5)], .045, 'dark', seg=6)
    cyl((0, 0, 9.2), 1.5, .2, 'hull', verts=12); cyl((0, 0, 14.9), .16, 2.2, 'dark', verts=8); ball((0, 0, 16.2), .4, 'beacon', seg=12); box((0, 0, 1.4), (3.4, 3.4, 1.8), 'dark', bevel=.08); 
    d = Vector((.8, -.5, .5)).normalized(); q = d.to_track_quat('Z', 'Y').to_euler(); p = Vector((0, 0, 10.4)) + d * 1.5
    cyl(p, .4, .7, 'hull', verts=28, r2=2.1, rot=q, bevel=0, cap=False); cyl(p - d * .1, .3, .5, 'hull2', verts=28, r2=1.7, rot=q); ring(p + d * .36, 2.1, .08, 'iron', rot=q); tube([p, p + d * 1.7], .06, 'iron'); ball(p + d * 1.75, .17, 'lamp', seg=10)
    # and the guns
    for x, y, h, r in ((-10.0, .3, 4.0, 1.5), (9.4, -8.0, 3.0, 1.25), (-1.6, 10.2, 3.4, 1.25)):
        b = math.atan2(y, x); cyl((x, y, .5 + h / 2), r * 1.15, h, 'iron', verts=8, r2=r * .9, uv=.5, rot=(0, 0, b)); cyl((x, y, h + .6), r * 1.2, .35, 'hull', verts=8, uv=.5, rot=(0, 0, b))
        for k in range(8):
            e = b + k * math.pi / 4; ribs.append(((x + math.cos(e + .39) * r, y + math.sin(e + .39) * r, .5 + h * .45), (.26, .26, h * .9), e + .39))
            for z in (.35, .7): win.append(((x + math.cos(e) * r * (1.02 - z * .1), y + math.sin(e) * r * (1.02 - z * .1), .5 + h * z), (.1, .4, .28), e)) if rn.random() < .75 else None
        cannon((x, y, h + .95), b, r * .85, 2, r * 2.4, .25)
    many(slabs, 'dark', .02); many(grey, 'iron', .02); many(ribs, 'dark', .03); many(plate, 'hull', .03, .6); many(win, 'lamp')
    export('b_post'); look('look_b_post.png', views=((-70, 24), (-40, 55), (150, 12)), size=(700, 600))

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
    export('b_pylon'); look('look_b_pylon.png')

w = sys.argv[1:] or ['fort', 'post', 'pylon']
for f in w: globals()[f]()
