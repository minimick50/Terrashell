# what the neighbours put up in your sky once you know them: the Combine's trading floor and the Accord's hanging orchard
import sys
from bk import *
C, Sn, P2 = math.cos, math.sin, 2 * math.pi

def pm():
    borrow('s_frigate', {'hull': 'hull_0', 'hull2': 'hull2_5', 'dark': 'dark_2', 'hazard': 'hazard_4', 'lamp': 'lamp_6', 'glassw': 'glass_10'})
    mat('trim_brass', (.46, .3, .12), .4, .85); mat('trim_copper', (.38, .17, .08), .45, .8)
    mat('hull_cream', (.36, .3, .21), .75, .1); mat('hull_teal', (.07, .2, .2), .6, .3); mat('hull_red', (.3, .075, .045), .7, .2)
    mat('hull_wood', (.22, .125, .065), .85, 0); mat('hull_stone', (.33, .28, .21), .9, 0)
    mat('hull_leaf', (.065, .16, .035), .9, 0); mat('hull_leaf2', (.14, .24, .05), .9, 0); mat('hull_bloom', (.48, .23, .25), .8, 0); mat('hull_soil', (.1, .06, .035), .95, 0)
    mat('win_warm', (1, .65, .3), .4, 0, em=(1, .6, .25), ems=1.2)
    mat('lamp_sign', (1, .75, .4), .4, 0, em=(1, .7, .3), ems=1.3)
    mat('lamp_pale', (.8, 1, .75), .4, 0, em=(.7, 1, .6), ems=1.0)
    mat('glass_dome', (.75, .9, 1.0), .05, 0, alpha=.25); mat('glass_water', (.4, .7, .85), .08, 0, alpha=.7)

def rail(R, z, n=40):
    ring((0, 0, z + .42), R, .035, 'trim_brass', seg=48)
    for i in range(n):
        a = i * P2 / n; cyl((C(a) * R, Sn(a) * R, z + .21), .025, .42, 'trim_brass', verts=6, bevel=0)

def awning(R, a, z, m):
    x, y = C(a) * R, Sn(a) * R
    box((x, y, z + .35), (.7, 1.15, .7), 'hull_wood', bevel=.02, rot=(0, 0, a)); box((x + C(a) * .36, y + Sn(a) * .36, z + .5), (.04, .95, .3), 'win_warm', bevel=0, rot=(0, 0, a))
    for k in range(4):
        o = -.48 + k * .32; box((x + C(a) * .35 - Sn(a) * o, y + Sn(a) * .35 + C(a) * o, z + .95), (1.15, .32, .05), m if k % 2 else 'hull_cream', bevel=0, rot=(0, .3, a))
    for k in range(3):
        o = -.35 + k * .35; box((x + C(a) * .75 - Sn(a) * o, y + Sn(a) * .75 + C(a) * o, z + .12), (.26, .26, .24), ('hull_red', 'trim_copper', 'hull_teal')[k], bevel=.02, rot=(0, 0, a + k))

def exchange():
    """The Open Book: three trading decks round a clock tower, six piers with cargo tied up at them"""
    reset(); pm()
    for z, R, m in ((-1.6, 5.2, 'hull2'), (0, 7.4, 'hull'), (2.6, 4.8, 'hull')):
        cyl((0, 0, z - .3), R, .5, m, verts=48, bevel=.06, uv=.5); cyl((0, 0, z - .02), R - .25, .06, 'hull_stone', verts=48, bevel=0, uv=.5)
        ring((0, 0, z - .3), R + .02, .1, 'trim_brass', seg=64)
        n = int(R * 5)
        for i in range(n):
            a = i * P2 / n; box((C(a) * (R + .01), Sn(a) * (R + .01), z - .42), (.05, .34, .16), 'win_warm', bevel=0, rot=(0, 0, a))
    rail(7.2, 0, 60); rail(4.6, 2.6, 40)
    for R, z in ((6.9, .02), (5.6, .02), (4.4, 2.62), (3.1, 2.62)): ring((0, 0, z), R, .045, 'hull_wood', seg=64)
    for i in range(24): a = i * P2 / 24; box((C(a) * 5.1, Sn(a) * 5.1, .02), (3.9, .06, .05), 'hull_wood', bevel=0, rot=(0, 0, a))
    for i in range(12):
        a = i * P2 / 12 + .26; awning(6.0, a, 0, ('hull_red', 'hull_teal')[i % 2])
        cyl((C(a + .26) * 4.5, Sn(a + .26) * 4.5, 1.15), .12, 2.3, 'trim_copper', verts=10, bevel=0)
    for i in range(6): awning(3.7, i * P2 / 6, 2.6, ('hull_teal', 'hull_red')[i % 2])
    # the tower, with a clock on every side
    cyl((0, 0, 1.4), 2.6, 2.8, 'hull_cream', verts=8, bevel=.05, uv=.5)
    box((0, 0, 5.4), (2.5, 2.5, 5.6), 'hull_cream', bevel=.06, uv=.5)
    for sx in (-1, 1):
        for sy in (-1, 1): box((sx * 1.25, sy * 1.25, 5.4), (.3, .3, 5.7), 'trim_brass', bevel=.03)
    for k in range(4):
        a = k * math.pi / 2; dx, dy = C(a), Sn(a)
        for j in range(3):
            for o in (-.5, .5): box((dx * 1.26 - dy * o, dy * 1.26 + dx * o, 3.6 + j * 1.0), (.06, .42, .62), 'win_warm', bevel=0, rot=(0, 0, a))
        cyl((dx * 1.3, dy * 1.3, 7.15), .95, .12, 'trim_brass', verts=32, rot=(0, math.pi / 2, a)); cyl((dx * 1.38, dy * 1.38, 7.15), .8, .06, 'lamp_sign', verts=32, bevel=0, rot=(0, math.pi / 2, a))
        for r_, l in ((.5, .62), (2.2, .42)):
            box((dx * 1.44 - dy * Sn(r_) * l * .45, dy * 1.44 + dx * Sn(r_) * l * .45, 7.15 + C(r_) * l * .45), (.03, .07, l), 'dark', bevel=0, rot=(-r_ if False else r_ * -dx, r_ * -dy, a))
    cyl((0, 0, 8.4), 1.95, .3, 'trim_brass', verts=4, rot=(0, 0, math.pi / 4)); cyl((0, 0, 9.5), 1.85, 2.0, 'hull_teal', verts=4, r2=.12, rot=(0, 0, math.pi / 4))
    cyl((0, 0, 11.0), .06, 1.6, 'trim_brass', verts=8); ball((0, 0, 11.9), .22, 'lamp_sign', seg=12)
    for z in (3.0, 4.1, 5.1, 6.1): box((0, 0, z), (2.58, 2.58, .06), 'hull_wood', bevel=0)
    # six piers, and what's tied up at them
    for i in range(6):
        a = i * P2 / 6 + .1; dx, dy = C(a), Sn(a)
        box((dx * 9.6, dy * 9.6, -.2), (4.6, .9, .22), 'hull2', bevel=.03, rot=(0, 0, a), uv=.5)
        for o in (-.42, .42): box((dx * 9.6 - dy * o, dy * 9.6 + dx * o, -.06), (4.6, .05, .06), 'hazard', bevel=0, rot=(0, 0, a))
        cyl((dx * 11.8, dy * 11.8, .3), .08, 1.0, 'trim_brass', verts=8); ball((dx * 11.8, dy * 11.8, .9), .17, 'lamp', seg=10)
        tube([(dx * 11.0, dy * 11.0, -.35), (dx * 6.6, dy * 6.6, -1.9)], .1, 'dark')
        for k in range(3):
            for s in (-1, 1): box((dx * (8.5 + k * 1.2) - dy * s * 1.05, dy * (8.5 + k * 1.2) + dx * s * 1.05, -.25 + .1 * ((i + k) % 2)), (1.05, .95, .8), ('hull_red', 'hull_teal', 'hull_wood', 'trim_copper')[(i * 2 + k + (s > 0)) % 4], bevel=.05, rot=(0, 0, a), uv=.5)
    # underneath: a keel with the lifting tanks
    cyl((0, 0, -2.6), 3.6, 1.6, 'hull2', verts=32, r2=5.0, rot=(math.pi, 0, 0), uv=.5); cyl((0, 0, -4.4), 1.4, 2.4, 'dark', verts=20, r2=.5, rot=(math.pi, 0, 0))
    for i in range(6): a = i * P2 / 6; ball((C(a) * 3.2, Sn(a) * 3.2, -3.4), .85, 'trim_copper', seg=16)
    ball((0, 0, -5.7), .3, 'lamp', seg=12)
    export('y_exchange'); look('look_y_exchange.png')

def tree(x, y, z, s, rnd, bloom):
    cyl((x, y, z + .45 * s), .1 * s, .9 * s, 'hull_wood', verts=7, r2=.07 * s, bevel=0)
    for i in range(7):
        a = rnd.uniform(0, P2); d = rnd.uniform(.05, .42) * s; ball((x + C(a) * d, y + Sn(a) * d, z + (.95 + rnd.uniform(0, .55)) * s), rnd.uniform(.26, .42) * s, 'hull_bloom' if bloom and i % 3 else ('hull_leaf', 'hull_leaf2')[i % 2], seg=8)

def orchard():
    """The Long Orchard: a ramp that climbs round a water tower, planted all the way up, with a glass lantern on top"""
    import random
    reset(); pm(); rnd = random.Random(7)
    cyl((0, 0, -.6), 7.6, .9, 'hull_stone', verts=48, bevel=.08, uv=.5); cyl((0, 0, -.12), 7.3, .1, 'hull_leaf2', verts=48, bevel=0, uv=.5); ring((0, 0, -.45), 7.65, .12, 'trim_brass', seg=64)
    cyl((0, 0, -2.0), 6.8, 2.0, 'hull2', verts=36, r2=3.2, rot=(math.pi, 0, 0), uv=.5)
    for i in range(9): a = i * P2 / 9; tube([(C(a) * r_, Sn(a) * r_, z) for r_, z in ((6.4, -1.0), (4.0, -3.0), (1.6, -4.4), (0, -5.0))], .14, 'hull_wood', r_end=.05)
    ball((0, 0, -5.1), .35, 'lamp_pale', seg=12)
    for i in range(40): a = i * P2 / 40; box((C(a) * 7.66, Sn(a) * 7.66, -.72), (.05, .4, .16), 'win_warm', bevel=0, rot=(0, 0, a))
    # the water tower up the middle
    cyl((0, 0, 4.2), 1.5, 8.6, 'hull_cream', verts=20, r2=1.1, bevel=.04, uv=.5)
    for z in (1.0, 3.2, 5.4, 7.4): ring((0, 0, z), 1.48 - z * .045, .09, 'trim_brass', seg=32)
    for k in range(11): ring((0, 0, .5 + k * .72), 1.5 - (.5 + k * .72) * .046, .02, 'hull_wood', seg=24)
    # the ramp: two and a half times round, narrower as it climbs
    N = 60; T = 2.5
    for i in range(N):
        u = i / (N - 1); a = u * T * P2; R = 5.6 - 2.5 * u; z = .4 + 6.6 * u; w = 2.0 - .7 * u; l = R * T * P2 / N * 1.22
        box((C(a) * R, Sn(a) * R, z), (w, l, .24), 'hull_wood', bevel=.02, rot=(0, 0, a), uv=.5); box((C(a) * (R - .1), Sn(a) * (R - .1), z + .16), (w * .72, l, .1), 'hull_soil', bevel=0, rot=(0, 0, a))
        cyl((C(a) * (R + w * .48), Sn(a) * (R + w * .48), z + .32), .025, .5, 'trim_brass', verts=6, bevel=0)
        if i % 3 == 0: ball((C(a) * (R + w * .48), Sn(a) * (R + w * .48), z + .62), .09, 'lamp_sign', seg=8)
        if i % 5 == 0: tube([(C(a) * (R - w * .4), Sn(a) * (R - w * .4), z - .1), (C(a) * 1.2, Sn(a) * 1.2, z - .7)], .06, 'dark')
        if i % 2 == 0: tree(C(a) * R, Sn(a) * R, z + .2, (1.25 - .35 * u) * rnd.uniform(.85, 1.15), rnd, i % 4 == 0)
        elif i % 4 == 1:
            for k in range(3): ball((C(a) * (R + w * .5) + rnd.uniform(-.1, .1), Sn(a) * (R + w * .5) + rnd.uniform(-.1, .1), z - .1 - k * .28), .16 - k * .03, ('hull_leaf', 'hull_leaf2')[k % 2], seg=7)
    tube([(C(u * T * P2 / 80) * (5.6 - 2.5 * u / 80 + (2.0 - .7 * u / 80) * .48), Sn(u * T * P2 / 80) * (5.6 - 2.5 * u / 80 + (2.0 - .7 * u / 80) * .48), .4 + 6.6 * u / 80 + .56) for u in range(81)], .035, 'trim_brass')
    for i in range(26):
        a = rnd.uniform(0, P2); r_ = rnd.uniform(3.0, 6.9); ball((C(a) * r_, Sn(a) * r_, -.05), rnd.uniform(.16, .34), ('hull_leaf', 'hull_leaf2', 'hull_bloom')[i % 3], scale=(1, 1, .7), seg=7)
    for i in range(22): a = i * P2 / 22; box((C(a) * 6.2, Sn(a) * 6.2, -.05), (.62, 1.5, .07), 'hull_stone', bevel=.02, rot=(0, 0, a))
    # ground level: a pond and older trees
    cyl((-5.9, -3.0, -.02), 1.1, .12, 'hull_stone', verts=24); cyl((-5.9, -3.0, .03), .92, .08, 'glass_water', verts=24, bevel=0)
    for i in range(9): a = i * .7 + 2.0; tree(C(a) * 6.85, Sn(a) * 6.85, -.1, rnd.uniform(.7, 1.0), rnd, i % 3 == 0)
    # the lantern room
    cyl((0, 0, 8.7), 2.3, .25, 'trim_brass', verts=24); cyl((0, 0, 9.7), 1.9, 1.8, 'glass_dome', verts=12, bevel=0, cap=False); tree(0, 0, 8.8, 1.1, rnd, True)
    for i in range(12): a = i * P2 / 12; box((C(a) * 1.9, Sn(a) * 1.9, 9.7), (.08, .08, 1.85), 'trim_brass', bevel=0, rot=(0, 0, a))
    cyl((0, 0, 11.1), 2.15, 1.0, 'trim_copper', verts=12, r2=.15); ball((0, 0, 11.8), .22, 'lamp_pale', seg=12)
    export('y_orchard'); look('look_y_orchard.png')

if __name__ == '__main__': globals()[sys.argv[-1]]()
