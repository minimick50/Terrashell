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

def short(own):
    """call a colour by its second name: 'rust' for 'hull_rust'. own is what was there before, which keeps its names"""
    for n in list(M):
        if '_' in n: M.setdefault(n.split('_', 1)[1], M[n])
    M.update(own)

def pylon():
    """what holds a shield up: a mast of coils and insulators in a cage, with a crown of prongs round the light"""
    import random
    reset(); dmats(); own = dict(M); rn = random.Random(3)
    mat('hull_china', (.34, .30, .25), .35, .05); mat('trim_wound', (.36, .15, .07), .4, .85); mat('iron_plate', (.085, .078, .074), .62, .55); short(own)
    P = 2 * math.pi; ribs, win, plate, haz, bolts = [], [], [], [], []
    # the foot: a hexagon in three steps, bolted down, with somebody's window in it and a stair up
    cyl((0, 0, .22), 2.15, .44, 'dark', verts=6, uv=.5); cyl((0, 0, .56), 1.95, .28, 'hull', verts=6, uv=.5); cyl((0, 0, .98), 1.62, .62, 'iron', verts=6, r2=1.45, uv=.5); cyl((0, 0, 1.36), 1.50, .16, 'hull2', verts=6, uv=.5)
    for k in range(6):
        a = k * P / 6 + P / 12; b = k * P / 6
        for q in (-.62, 0, .62):
            ribs.append((at(a, 1.86, .24, q), (.10, .13, .40), a)); bolts.append((at(a, 1.72, .73, q), (.10, .10, .07), a))
        win.append((at(a, 1.345, .98, -.26), (.05, .20, .22), a)); win.append((at(a, 1.345, .98, .26), (.05, .20, .22), a)) if k % 2 else None
        box(at(b, 2.02, .30), (.44, .40, .62), 'hull', bevel=.04, rot=(0, 0, b), uv=.6); cyl(at(b, 2.02, .66), .12, .12, 'iron', verts=10); box(at(b, 2.25, .34), (.03, .16, .14), 'lamp', bevel=0, rot=(0, 0, b))
    for k in range(5): ribs.append(((1.75 + .0 * k + k * -.09, .0, .50 + k * .19), (.16, .62, .05), P / 12))
    # three legs, leaning in, each a girder with its own bracing, and a red fin down the back of it
    legs = []
    for n in range(3):
        a = n * P / 3 + P / 6; d = Vector((math.cos(a), math.sin(a), 0)); s_ = Vector((-d.y, d.x, 0)); legs.append((d, s_, a))
        f = lambda t: d * (1.62 - .98 * t ** .72) + Vector((0, 0, 1.2 + 5.55 * t))
        for q in (-1, 1): tube([f(t / 10) + s_ * q * (.20 - .008 * t) for t in range(11)], .065, 'hull', seg=8)
        tube([f(t / 10) + d * (.24 - .012 * t) for t in range(11)], .055, 'iron', seg=8)
        for t in range(10):
            u, v = f(t / 10), f((t + 1) / 10); w_ = .20 - .008 * t
            tube([u + s_ * w_, v - s_ * w_], .028, 'dark', seg=6); tube([u - s_ * w_, v + d * (.24 - .012 * t)], .024, 'dark', seg=6); tube([u - s_ * w_, u + s_ * w_], .034, 'iron', seg=6)
        for t in (.12, .36, .60, .84): c = f(t) + d * .30; box(c, (.10, .20, .34), 'hull2', bevel=.02, rot=(0, -.16, a)); box(c + d * .055, (.02, .09, .16), 'lamp', bevel=0, rot=(0, -.16, a))
    # up the middle: china insulators, wound coils between them, and a thread of light you can only just see
    cyl((0, 0, 4.1), .13, 5.6, 'glow', verts=14, bevel=0)
    z = 1.5
    for k in range(5):
        R = .74 - .075 * k
        for q in range(4): cyl((0, 0, z + q * .115), R - .05 * (q % 2), .062, 'china', verts=30, bevel=.012, r2=(R - .05 * (q % 2)) * .86)
        z += .50
        cyl((0, 0, z + .22), R * .74, .44, 'dark', verts=26, uv=.5)
        for q in range(7): ring((0, 0, z + .045 + q * .058), R * .78, .032, 'wound', seg=36)
        for q in range(3):
            d, s_, a = legs[q]; cyl(d * R * .80 + Vector((0, 0, z + .22)), .085, .50, 'hull2', verts=12)
            tube([d * R * .84 + Vector((0, 0, z + .34)), d * (R * 1.1 + .10) + Vector((0, 0, z + .46))], .024, 'wound', seg=8)
        z += .52
    # hoops round the cage, with a pod on each where the shield is thrown from
    for k, (h, R) in enumerate(((2.55, 1.56), (3.95, 1.34), (5.30, 1.14))):
        ring((0, 0, h), R, .055, 'hull', seg=60); ring((0, 0, h + .13), R * .985, .024, 'wound', seg=60); ring((0, 0, h - .11), R * .985, .020, 'iron', seg=60)
        for n in range(6):
            a = n * P / 6 + (P / 12 if k % 2 else 0) + P / 6; c = Vector(at(a, R + .10, h)); q = Vector((math.cos(a), math.sin(a), 0)).to_track_quat('Z', 'Y').to_euler()
            cyl(c, .15, .30, 'hull', verts=16, rot=q, uv=.6); cyl(Vector(at(a, R + .28, h)), .185, .07, 'hull2', verts=18, rot=q, r2=.12); cyl(Vector(at(a, R + .315, h)), .085, .03, 'glow', verts=14, rot=q, bevel=0); tube([Vector(at(a, R + .02, h + .10)), Vector(at(a + .2, R * .72, h + .34))], .02, 'dark', seg=6)
        for n in range(3): d, s_, a = legs[n]; box(d * (R - .10) + Vector((0, 0, h)), (.34, .15, .12), 'iron', bevel=.02, rot=(0, 0, a))
    # a gallery for whoever has to go up there, and the ladder they wish were shorter
    cyl((0, 0, 6.62), 1.02, .10, 'dark', verts=30, uv=.5); ring((0, 0, 6.95), 1.0, .018, 'iron', seg=48)
    for n in range(18): a = n * P / 18; ribs.append((at(a, 1.0, 6.80), (.022, .022, .30), a))
    d, s_, a = legs[0]
    for t in range(26): bolts.append((d * (1.98 - 1.02 * (t / 26) ** .72) + Vector((0, 0, 1.45 + t * .20)), (.03, .26, .03), a))
    # the crown
    cyl((0, 0, 6.95), .62, .58, 'hull', verts=12, r2=.52, uv=.5); cyl((0, 0, 7.30), .74, .16, 'hull2', verts=24, uv=.5); cyl((0, 0, 7.44), .50, .16, 'iron', verts=24)
    for q in range(5): ring((0, 0, 6.76 + q * .085), .60 - q * .016, .026, 'wound', seg=40)
    for n in range(8):
        a = n * P / 8; pr = [at(a, r_, z_) for r_, z_ in ((.62, 7.30), (.90, 7.62), (.98, 8.05), (.86, 8.48), (.56, 8.86), (.24, 9.06))]
        tube(pr, .062, 'hull', r_end=.022, seg=8); ribs.append((at(a, .80, 7.44), (.34, .07, .14), a)); ball(at(a, .985, 8.05), .05, 'beacon', seg=8) if n % 2 else None
    ball((0, 0, 8.12), .36, 'glow', seg=22); ring((0, 0, 8.12), .55, .026, 'wound', seg=40); ring((0, 0, 8.12), .55, .018, 'wound', axis='X', seg=40)
    many(ribs, 'dark', .012); many(win, 'lamp'); many(bolts, 'iron', .008)
    export('b_pylon'); look('look_b_pylon.png')

FONT = {'T': ['111', '010', '010', '010', '010'], 'O': ['111', '101', '101', '101', '111'], 'L': ['100', '100', '100', '100', '111'], '1': ['010', '110', '010', '010', '111'], '3': ['111', '001', '011', '001', '111'], 'I': ['111', '010', '010', '010', '111'], 'N': ['10001', '11001', '10101', '10011', '10001'], ' ': ['0'] * 5}
def toll():
    """the raiders' toll gate: two dead ships lashed together, planked over, with a hut on top, a boom across the road and other people's crates"""
    import random
    reset(); dmats(); own = dict(M); rn = random.Random(21); P = 2 * math.pi
    mat('hull_rust', (.20, .085, .045), .8, .35); mat('hull_rust2', (.13, .062, .04), .85, .3); mat('hull_teal', (.05, .125, .125), .7, .25); mat('hull_cream', (.33, .27, .18), .8, .05); mat('hull_red', (.27, .05, .032), .75, .15)
    mat('hull_wood', (.19, .105, .052), .9, 0); mat('hull_wood2', (.125, .068, .036), .9, 0); mat('trim_brass', (.46, .30, .12), .4, .85); mat('hull_yellow', (.50, .29, .05), .7, .1); mat('iron_plate', (.085, .078, .074), .62, .55); mat('hull_canvas', (.36, .30, .20), .95, 0)
    mat('win_warm', (1, .62, .28), .4, 0, em=(1, .55, .2), ems=1.7); mat('lamp_paper', (1, .6, .25), .5, 0, em=(1, .5, .16), ems=2.0); short(own)
    L = {k: [] for k in ('wood', 'wood2', 'rust', 'rust2', 'teal', 'cream', 'red', 'yellow', 'dark', 'iron', 'win', 'canvas', 'hull')}
    # two hulls that used to be somebody's: banded, patched, and not the same length
    for y, r, x0, x1, m, m2 in ((-3.7, 2.05, -13.0, 12.6, 'rust', 'teal'), (3.6, 1.85, -11.6, 13.4, 'teal', 'rust2')):
        c = (x0 + x1) / 2; cyl((c, y, -2.0), r, x1 - x0, m, axis='X', verts=20, uv=.6); cyl((x1 + 1.5, y, -2.0), r * .98, 3.0, m2, axis='X', verts=20, r2=r * .22, uv=.6); cyl((x0 - .45, y, -2.0), r * .9, .9, 'dark', axis='X', verts=20)
        for k in range(9): ring((x0 + .8 + k * (x1 - x0 - 1.6) / 8, y, -2.0), r * 1.01, .10, 'iron' if k % 3 else 'hull', axis='X', seg=28)
        for k in range(34):
            # patches, riveted on wherever it leaked
            a = rn.uniform(-2.7, -.45) if rn.random() < .8 else rn.uniform(-.4, .5); xx = rn.uniform(x0 + .6, x1 - .6); a = a if y < 0 else math.pi - a
            o = box((xx, y + math.cos(a) * r * 1.0, -2.0 + math.sin(a) * r * 1.0), (rn.uniform(.7, 1.9), rn.uniform(.6, 1.2), .09), rn.choice(['rust2', 'cream', 'teal', 'rust', 'red']), bevel=.015, rot=(a - math.pi / 2, 0, rn.uniform(-.15, .15)), uv=.7)
        for k in range(7):
            q = -1 if y < 0 else 1; xx = x0 + 2.2 + k * 3.3; cyl((xx, y + q * r * .97, -1.75), .34, .16, 'brass', axis='Y', verts=18); cyl((xx, y + q * (r * .97 + .05), -1.75), .24, .14, 'warm' if k % 3 != 1 else 'dark', axis='Y', verts=16, bevel=0)
    for k in range(6): xx = -10.5 + k * 4.4; box((xx, 0, -1.15), (.5, 9.2, .5), 'iron', bevel=.04, uv=.6); tube([(xx, -3.7, .1), (xx, -5.95, -1.2), (xx, -5.4, -3.2), (xx, -3.7, -4.2)], .06, 'dark', seg=6); tube([(xx, 3.6, .1), (xx, 5.6, -1.2), (xx, 5.2, -3.0), (xx, 3.6, -4.0)], .06, 'dark', seg=6)
    # the deck: planks nobody measured
    x = -13.0
    while x < 13.0:
        w = rn.uniform(.42, .74); a0, a1 = -5.6 - rn.uniform(0, .7), 5.5 + rn.uniform(0, .7)
        L[rn.choice(['wood', 'wood', 'wood2', 'wood2', 'rust2'])].append(((x + w / 2, (a0 + a1) / 2, .02 + rn.uniform(-.03, .03)), (w - .05, a1 - a0, .16), rn.uniform(-.012, .012))); x += w
    # the hut: walls out of doors, hatches and floorboards, two floors that disagree about where the middle is
    def walls(cx, cy, z, lx, ly, h, seed):
        r2 = random.Random(seed)
        box((cx, cy, z + h / 2), (lx - .12, ly - .12, h), 'wood2', bevel=.02, uv=.6)
        for q in (-1, 1):
            t = -lx / 2
            while t < lx / 2 - .1:
                w = min(r2.uniform(.28, .62), lx / 2 - t); hh = h + r2.uniform(-.10, .06); L[r2.choice(['wood', 'wood2', 'rust', 'teal', 'cream', 'wood', 'rust2'])].append(((cx + t + w / 2, cy + q * ly / 2, z + hh / 2), (w - .03, .09, hh), 0, r2.uniform(-.012, .012))); t += w
            t = -ly / 2
            while t < ly / 2 - .1:
                w = min(r2.uniform(.28, .62), ly / 2 - t); hh = h + r2.uniform(-.10, .06); L[r2.choice(['wood', 'wood2', 'rust', 'teal', 'red', 'wood', 'rust2'])].append(((cx + q * lx / 2, cy + t + w / 2, z + hh / 2), (.09, w - .03, hh), 0)); t += w
            for e in (-1, 1): box((cx + q * lx / 2, cy + e * ly / 2, z + h / 2), (.20, .20, h + .12), 'wood', bevel=.02)
    def window(x, y, z, w, h, ax):
        s_ = (w, .10, h) if ax == 'y' else (.10, w, h); f = (w + .16, .12, .08) if ax == 'y' else (.12, w + .16, .08); L['win'].append(((x, y, z), s_, 0))
        for e in (-1, 1): L['wood'].append(((x, y, z + e * h / 2), f, 0)); L['wood'].append(((x + (e * w / 2 if ax == 'y' else 0), y + (0 if ax == 'y' else e * w / 2), z), (.08, .13, h) if ax == 'y' else (.13, .08, h), 0))
        L['wood'].append(((x, y, z), (.05, .13, h) if ax == 'y' else (.13, .05, h), 0))
    def roof(cx, cy, z, lx, ly, tilt, m, ax):
        n = int((lx if ax == 'x' else ly) / .34)
        for k in range(n):
            t = -(lx if ax == 'x' else ly) / 2 + (k + .5) * .34; off = rn.uniform(-.08, .08)
            if ax == 'x': L[m if k % 5 else 'cream'].append(((cx + t, cy + off, z + .05 * (k % 2)), (.33, ly, .07), 0, tilt))
            else: o = box((cx + off, cy + t, z + .05 * (k % 2)), (lx, .33, .07), m if k % 5 else 'cream', bevel=.01, rot=(0, tilt, 0))
    walls(-3.2, 1.0, .10, 8.0, 5.6, 2.9, 5); roof(-3.2, .8, 3.28, 8.9, 6.7, .09, 'rust', 'x')
    walls(-4.3, 1.5, 3.35, 4.6, 3.8, 2.2, 8); roof(-4.3, 1.5, 5.85, 5.4, 4.8, -.13, 'rust2', 'x')
    for x_, z_ in ((-6.0, 1.75), (-4.3, 1.75), (-.6, 1.75)): window(x_, -1.86, z_, .85, .95, 'y')
    window(.86, 1.4, 1.8, 1.1, .9, 'x'); window(-7.25, .4, 1.8, .9, .9, 'x'); window(-5.3, -.46, 4.5, .8, .8, 'y'); window(-3.4, -.46, 4.5, .8, .8, 'y'); window(-1.95, 1.6, 4.5, 1.0, .8, 'x'); window(-3.6, 3.86, 1.8, 1.4, .8, 'y')
    box((-2.45, -1.88, 1.15), (1.05, .12, 2.1), 'red', bevel=.02); box((-2.45, -1.95, 2.28), (1.35, .16, .14), 'wood', bevel=.02); ball((-2.08, -1.98, 1.1), .07, 'brass', seg=10); box((-2.45, -1.96, 1.72), (.42, .05, .42), 'warm', bevel=0)
    # a porch, a striped awning, and the chair he sits in
    for k in range(12): (L['red'] if k % 2 else L['canvas']).append(((-6.6 + k * .56, -2.62, 2.72), (.56, 1.7, .05), 0, .24))
    for x_ in (-6.75, -3.6, -.2): cyl((x_, -3.40, 1.30), .07, 2.5, 'wood', verts=8, bevel=0)
    box((-5.0, -2.75, .40), (.72, .66, .10), 'red', bevel=.03); box((-5.0, -2.43, .95), (.80, .12, 1.25), 'wood', bevel=.03); [box((-5.0 + e * .38, -2.75, .55), (.10, .70, .62), 'wood', bevel=.02) for e in (-1, 1)]; [ball((-5.0 + e * .38, -2.43, 1.66), .10, 'brass', seg=12) for e in (-1, 1)]
    # a balcony upstairs, steps to it, and a chimney put up by somebody in a hurry
    for k in range(9): L['wood'].append(((-1.55 + k * .30, 1.55, 3.44), (.28, 3.4, .10), 0))
    for e in (0, 1): tube([(-1.6, -.1 + e * 3.3, 4.25), (1.0, -.1 + e * 3.3, 4.25)], .04, 'brass', seg=6)
    tube([(1.0, -.1, 4.25), (1.0, 3.2, 4.25)], .04, 'brass', seg=6)
    for k in range(9): cyl((1.0, -.1 + k * .41, 3.86), .025, .78, 'brass', verts=6, bevel=0)
    for k in range(11): L['wood'].append(((3.15 - k * .20, 3.5, .35 + k * .29), (.26, .95, .07), 0))
    tube([(-6.1, 2.6, 5.4), (-6.1, 2.6, 7.2), (-5.75, 2.75, 7.9), (-5.75, 2.75, 8.8)], .24, 'iron', seg=14); cyl((-5.75, 2.75, 9.05), .40, .30, 'rust', verts=16, r2=.05); [ring((-6.1, 2.6, 5.9 + k * .6), .26, .04, 'rust', seg=20) for k in range(3)]
    # the gate itself: a post with a weight on it, a striped boom out over the road, and a lamp at the end
    box((9.6, -4.4, .55), (2.1, 2.1, .9), 'iron', bevel=.06, uv=.6); box((9.6, -4.4, 2.0), (1.0, 1.0, 2.2), 'hull', bevel=.06, uv=.6); cyl((9.6, -4.4, 3.2), .42, 1.3, 'brass', axis='X', verts=20)
    d = Vector((0, -1, .16)).normalized(); o_ = Vector((9.6, -4.4, 3.2)); q = d.to_track_quat('Z', 'Y').to_euler()
    for k in range(15): cyl(o_ + d * (.9 + k * .92 + .46), .24 - .007 * k, .92, 'yellow' if k % 2 else 'dark', verts=10, rot=q, bevel=0)
    cyl(o_ - d * 1.6, .22, 3.0, 'iron', verts=10, rot=q); box(o_ - d * 3.0, (1.5, 1.2, 1.5), 'rust', bevel=.08, uv=.6); [box(o_ - d * 3.0 + Vector((0, 0, .95 + e * .22)), (1.2, 1.0, .18), 'rust2', bevel=.03) for e in (0, 1)]
    e_ = o_ + d * 14.9; tube([e_, e_ - Vector((0, 0, 1.0))], .03, 'dark', seg=6); box(e_ - Vector((0, 0, 1.45)), (.62, .62, .85), 'beacon', bevel=.05); [cyl(e_ - Vector((0, 0, 1.45 + k_ * .5)), .40, .10, 'iron', verts=12) for k_ in (-1, 1)]
    tube([Vector((9.6, -4.4, 6.4)), o_ + d * 5, ], .035, 'dark', seg=6); tube([Vector((9.6, -4.4, 6.4)), o_ + d * 10.5], .035, 'dark', seg=6); cyl((9.6, -4.4, 4.9), .12, 3.2, 'iron', verts=10); ball((9.6, -4.4, 6.55), .22, 'beacon', seg=12)
    # the sign, hung under the boom and up on the roof, so that nobody can say they weren't told
    def sign(text, c, u, h, m):
        x_ = 0
        for ch in text:
            for row, bits in enumerate(FONT[ch]):
                for col, bit in enumerate(bits):
                    if bit == '1': v = Vector(c) + Vector(u) * ((x_ + col) * h) + Vector((0, 0, (4 - row) * h)); L[m].append(((v.x, v.y, v.z), (h * .98 if abs(u[0]) > .5 else .12, .12 if abs(u[0]) > .5 else h * .98, h * .98), 0))
            x_ += len(FONT[ch][0]) + 1
    box((9.6, -9.4, 2.55), (.12, 4.3, 1.75), 'wood', bevel=.02); [tube([(9.6, -9.4 + e * 1.8, 3.35), (9.6, -9.4 + e * 1.8, 4.05 - e * .28)], .03, 'dark', seg=6) for e in (-1, 1)]
    sign('TOLL', (9.69, -11.15, 1.95), (0, 1, 0), .232, 'cream')
    box((-3.0, -1.35, 7.35), (6.6, .16, 1.9), 'wood', bevel=.03); [cyl((-3.0 + e * 2.6, -1.25, 6.5), .08, 2.6, 'iron', verts=8, bevel=0) for e in (-1, 1)]; sign('1 IN 3', (-5.70, -1.45, 6.82), (1, 0, 0), .27, 'win'); L['wood'].append(((-3.0, -1.35, 8.36), (6.9, .22, .12), 0))
    # a booth by the boom with its hatch up
    walls(6.6, -4.3, .10, 1.9, 1.7, 2.4, 14); roof(6.6, -4.3, 2.72, 2.5, 2.4, .16, 'teal', 'x'); L['win'].append(((6.6, -5.16, 1.55), (1.1, .10, .75), 0)); box((6.6, -5.45, 1.15), (1.4, .5, .07), 'wood', bevel=.01); box((6.6, -5.55, 2.05), (1.25, .62, .05), 'red', bevel=.01, rot=(-.5, 0, 0))
    # what he has taken so far: crates in stacks under a net, barrels, sacks
    for x_, y_, n_ in ((4.2, 1.2, 4), (5.4, 1.3, 3), (4.3, 2.5, 3), (5.5, 2.6, 4), (6.7, 1.9, 2), (6.8, 3.2, 3), (8.0, 2.6, 2), (4.4, 3.8, 2), (5.7, 4.0, 2), (8.1, 4.0, 1), (3.0, -2.7, 1), (4.1, -3.0, 2), (-9.0, 3.8, 3), (-9.0, 2.5, 2), (-10.2, 3.6, 1), (10.4, 2.2, 1), (10.6, 3.7, 2)):
        for k in range(n_):
            s_ = 1.05 - .03 * k; t = rn.uniform(-.16, .16); c_ = rn.choice(['wood', 'wood', 'wood2', 'teal', 'cream', 'rust']); p = Vector((x_ + rn.uniform(-.08, .08), y_ + rn.uniform(-.08, .08), .10 + s_ * (k + .5)))
            L[c_].append((p, (s_, s_, s_ * .98), t))
            for e in (-1, 1):
                for f in (-1, 1): v = Vector((math.cos(t) * e * s_ * .5 - math.sin(t) * f * s_ * .5, math.sin(t) * e * s_ * .5 + math.cos(t) * f * s_ * .5, 0)); L['dark'].append((p + v, (.11, .11, s_), t))
            L['dark'].append((p + Vector((0, 0, s_ * .47)), (s_ * 1.04, s_ * 1.04, .06), t))
    for x_, y_ in ((-9.6, -3.2), (-8.8, -3.9), (-9.9, -4.2), (1.9, -3.9), (2.5, 4.4), (9.7, .6), (10.6, .4)): cyl((x_, y_, .62), .42, 1.05, rn.choice(['rust', 'teal', 'wood']), verts=16); [ring((x_, y_, .3 + e * .62), .43, .03, 'iron', seg=20) for e in (0, 1)]
    # guns off three different ships, an engine off a fourth
    for x_, y_, a, r_, n_ in ((11.6, -2.2, -.5, .75, 2), (-11.4, -4.0, -2.4, .85, 1), (11.4, 5.0, .7, .7, 3)): cyl((x_, y_, .45), r_ * 1.3, .75, 'iron', verts=10, uv=.6); cannon((x_, y_, 1.0), a, r_, n_, r_ * 3.0, .3)
    cyl((-14.6, .2, .3), 1.55, 4.2, 'hull', axis='X', verts=24, uv=.6); cyl((-17.0, .2, .3), 1.75, 1.1, 'dark', axis='X', verts=24, r2=1.35); cyl((-17.45, .2, .3), 1.15, .12, 'glow', axis='X', verts=24, bevel=0); [ring((-16.4 + k * 1.1, .2, .3), 1.6, .10, 'rust', axis='X', seg=30) for k in range(4)]
    for e in (-1, 1): tube([(-13.0, e * 1.6 + .2, 1.0), (-12.0, e * 2.6, .4), (-11.0, e * 3.4, .1)], .16, 'brass', seg=10); tube([(-14.6, e * 1.7 + .2, .2), (-13.4, e * 4.6, -1.4)], .07, 'dark', seg=6)
    # poles that lean, and lanterns strung between them
    pole = [(-12.2, 5.2, 7.6), (-7.9, -4.9, 6.4), (2.4, -5.0, 5.8), (3.0, 5.2, 7.2), (12.2, 4.6, 6.2), (-3.0, -1.35, 8.5)]
    for x_, y_, h in pole[:5]: tube([(x_, y_, 0), (x_ + rn.uniform(-.3, .3), y_ + rn.uniform(-.2, .2), h)], .10, 'wood', r_end=.06, seg=8); ball((x_, y_, h + .05), .12, 'brass', seg=8)
    for a, b in ((0, 1), (1, 5), (5, 2), (2, 4), (0, 3), (3, 4), (5, 3)):
        A, B = Vector(pole[a]), Vector(pole[b]); n_ = max(5, int((B - A).length / .95)); pts = [A.lerp(B, t / n_) - Vector((0, 0, 1.15 * math.sin(math.pi * t / n_))) for t in range(n_ + 1)]
        tube(pts, .022, 'dark', seg=5)
        for t in range(1, n_): c_ = pts[t] - Vector((0, 0, .24)); m_ = ('paper', 'paper', 'beacon', 'warm')[(t + a) % 4]; ball(c_, .15, m_, scale=(1, 1, 1.2), seg=10) if t % 2 else box(c_, (.17, .17, .26), m_, bevel=.02); cyl(c_ + Vector((0, 0, .18)), .06, .05, 'iron', verts=6, bevel=0)
    # washing, because people live here
    tube([(-7.9, -4.9, 4.2), (-12.2, 5.2, 4.6)], .02, 'dark', seg=5)
    for k, m_ in enumerate(('cream', 'red', 'teal', 'canvas', 'red', 'cream')): p = Vector((-7.9, -4.9, 4.2)).lerp(Vector((-12.2, 5.2, 4.6)), .16 + k * .13); box(p - Vector((0, 0, .52)), (.05, rn.uniform(.5, .85), rn.uniform(.75, 1.1)), m_, bevel=.01, rot=(0, rn.uniform(-.1, .1), .40))
    # and what's hanging off the bottom: chains, an anchor, a net of something
    for x_, y_ in ((-9, -3.7), (8, 3.6)): tube([(x_, y_, -3.8), (x_ + .3, y_, -6.0), (x_ - .1, y_, -8.4)], .09, 'iron', seg=8)
    tube([(-10.2, -3.7, -8.2), (-9.1, -3.7, -9.2), (-8.0, -3.7, -8.2)], .22, 'iron', seg=10); cyl((-9.1, -3.7, -8.5), .15, 1.6, 'iron', verts=10); ball((7.9, 3.6, -9.2), 1.05, 'rust2', scale=(1, 1, 1.15), seg=16); [ring((7.9, 3.6, -9.2 + k * .5), 1.08 * math.cos(k * .48), .035, 'canvas', seg=26) for k in (-1, 0, 1)]
    names = {'win': 'warm'}
    for k_ in L:
        if L[k_]: many(L[k_], names.get(k_, k_), .012 if k_ not in ('win',) else 0, .8)
    export('b_toll'); look('look_b_toll.png')

w = sys.argv[1:] or ['fort', 'post', 'pylon']
for f in w: globals()[f]()
