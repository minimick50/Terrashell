# a city's buildings seen from outside, rebuilt with the design pack's materials and more detail.
# Same places as forge/annex.py: coordinates below are the game's (x out from the bubble, y up, z sideways),
# before the game lifts each deck 5.1 up and 1.6 out; F() turns them into Blender's axes.
import sys
from bk import *
F = lambda x, y, z: (x, -z, y)
S = lambda a, b, c: (a, c, b)
Y = -5.46

def mats():
    borrow('s_frigate', {'hull': 'hull_0', 'hull2': 'hull2_5', 'dark': 'dark_2', 'hazard': 'hazard_4', 'lamp': 'lamp_6', 'glassw': 'glass_10'})
    mat('trim_brass', (.78, .55, .25), .35, .85); mat('trim_copper', (.7, .38, .2), .4, .8)
    mat('hull_rust', (.55, .27, .15), .7, .3); mat('hull_cream', (.86, .8, .66), .6, .1); mat('hull_teal', (.25, .45, .45), .5, .3)
    mat('hull_stone', (.55, .52, .47), .85, .0); mat('trim_slate', (.22, .23, .27), .7, .2); mat('hull_wall', (.5, .36, .26), .8, .0)
    mat('win_warm', (1, .65, .3), .4, 0, em=(1, .6, .25), ems=1.3)
    mat('lamp_hot', (1, .45, .15), .4, 0, em=(1, .42, .14), ems=1.6)
    mat('lamp_cyan', (.4, .9, .9), .4, 0, em=(.35, .9, .88), ems=1.1)
    mat('lamp_violet', (.7, .5, 1), .3, 0, em=(.6, .42, 1), ems=1.0)
    mat('lamp_green', (.6, 1, .6), .3, 0, em=(.4, 1, .55), ems=1.0)
    mat('hull_leaf', (.25, .45, .18), .8, 0); mat('hull_soil', (.3, .2, .12), .95, 0)
    mat('glass_dome', (.75, .9, 1.0), .05, 0, alpha=.3)
    mat('hull_dom', (.12, .1, .1), .5, .6); mat('lamp_red', (1, .15, .08), .4, 0, em=(1, .12, .05), ems=1.6)

def bx(x, y, z, sx, sy, sz, m, bev=.03, ry=0):
    return box(F(x, y, z), S(sx, sy, sz), m, bevel=bev, rot=(0, 0, math.radians(ry)), uv=.5)
def cy(x, y, z, r, h, m, verts=16, r2=None, bev=.02):     # upright cylinder, y is the base
    return cyl(F(x, y + h / 2, z), r, h, m, verts=verts, r2=r2, bevel=bev, uv=.5)
def ba(x, y, z, r, m, s=(1, 1, 1), seg=16):
    return ball(F(x, y, z), r, m, scale=(s[0], s[2], s[1]), seg=seg, uv=.5)
def tb(pts, r, m, r_end=None):
    return tube([F(*p) for p in pts], r, m, r_end=r_end)
def win_row(x, y, zs, w=.22, h=.32, m='win_warm'):
    for z in zs:
        bx(x, y, z, .05, h, w, m, 0)
        bx(x + .01, y + h / 2 + .03, z, .06, .04, w + .08, 'trim_brass', 0)

def deck():
    bx(9.95, -5.62, 0, 2.7, .32, 2.7, 'hull2', .05)
    bx(9.95, -5.44, 0, 2.5, .04, 2.5, 'dark', 0)
    for z in (-1.33, 1.33): bx(9.95, -5.47, z, 2.6, .06, .05, 'hazard', 0)
    bx(11.3, -5.47, 0, .05, .06, 2.6, 'hazard', 0)
    # a railing on the three open sides
    for i in range(6):
        for z in (-1.3, 1.3): cy(8.8 + i * .5, Y, z, .025, .35, 'trim_brass', 8, bev=0)
        cy(11.28, Y, -1.25 + i * .5, .025, .35, 'trim_brass', 8, bev=0)
    for z in (-1.3, 1.3): tb([(8.75, Y + .35, z), (11.28, Y + .35, z)], .03, 'trim_brass')
    tb([(11.28, Y + .35, -1.3), (11.28, Y + .35, 1.3)], .03, 'trim_brass')
    # struts down to the glass and a hatch through it
    for z in (-1.0, 1.0):
        tb([(10.9, -5.8, z), (8.45, -7.2, z * .7)], .1, 'dark')
        bx(10.9, -5.83, z, .3, .12, .3, 'trim_brass', .02)
    bx(8.55, -5.0, 0, .7, 1.05, .95, 'hull', .05); bx(8.9, -5.05, 0, .05, .75, .52, 'dark', 0); bx(8.93, -5.05, 0, .04, .62, .4, 'win_warm', 0)
    bx(8.55, -4.42, 0, .8, .12, 1.05, 'trim_brass', .02)
    for z in (-1.25, 1.25): ba(11.25, -5.32, z, .08, 'lamp', seg=10)

def x_workshop():
    bx(10.25, Y + .5, 0, 1.5, 1.0, 1.9, 'hull_rust', .04)
    for k in range(3): bx(10.25, Y + 1.08 + k * .1, 0, 1.6 - k * .35, .1, 2.0, 'trim_slate', .02)    # stepped roof
    win_row(11.01, Y + .55, (-.55, 0, .55))
    bx(11.0, Y + .2, -.75, .06, .4, .35, 'dark', 0)                                                   # door
    cy(10.7, Y + 1.0, .6, .14, 1.0, 'dark', 10); cy(10.7, Y + 1.95, .6, .19, .08, 'trim_brass', 10)
    for z in (-.95, -.5): bx(10.6, Y + .16, z - .3, .4, .32, .28, 'hull_wall', .02)               # crates
    bx(10.95, Y + .12, 1.15, .3, .24, .3, 'hull2', .02)
    # the frame, and something on every wall: this one is looked at from all round
    for x in (9.52, 10.25, 10.98):
        for z in (-.97, .97): bx(x, Y + .52, z, .1, 1.04, .1, 'hull2', .015)
    for z in (-1, 1):
        bx(10.25, Y + .08, z * .97, 1.56, .14, .07, 'dark', .01); bx(10.25, Y + .97, z * .97, 1.56, .09, .09, 'trim_brass', .01)
        for x in (9.89, 10.61):
            bx(x, Y + .6, z * .965, .42, .4, .05, 'dark', 0)
            for i in range(3): bx(x - .13 + i * .13, Y + .6, z * .985, .1, .33, .04, 'win_warm', 0)
            bx(x, Y + .6, z * 1.0, .4, .025, .03, 'dark', 0); bx(x, Y + .83, z * 1.0, .5, .05, .12, 'trim_copper', .01)
        for k in range(5): bx(9.62 + k * .315, Y + .27, z * .962, .29, .2, .03, 'hull_wall', .008)      # boarding under the windows
    bx(10.25, Y + .98, 0, 1.6, .06, 2.06, 'hull2', .01)
    for i in range(7): bx(10.25, Y + 1.31, -.84 + i * .28, .92, .03, .05, 'hull2', .005)                  # ribs on the roof
    bx(10.0, Y + 1.42, -.45, .4, .2, .5, 'glass_dome', .01); bx(10.0, Y + 1.36, -.45, .46, .08, .56, 'trim_brass', .01)   # skylight
    tb([(9.6, Y + .1, 1.06), (9.6, Y + 1.15, 1.06), (9.9, Y + 1.35, .8)], .045, 'trim_copper')             # flue
    tb([(10.4, Y + .1, -1.06), (10.4, Y + .42, -1.06), (10.95, Y + .42, -1.06), (10.95, Y + .1, -1.06)], .03, 'trim_copper')
    bx(11.06, Y + .86, 0, .04, .16, 1.0, 'trim_brass', .01)
    for i in range(8): a = i * math.pi / 4; bx(11.09, Y + .86 + math.sin(a) * .1, math.cos(a) * .1, .03, .05, .05, 'dark', 0)   # a cog over the door

def x_market():
    bx(10.25, Y + .42, 0, 1.5, .84, 2.0, 'hull_cream', .04)
    for i, z in enumerate((-.75, -.25, .25, .75)):
        bx(11.15, Y + .95, z, .5, .07, .5, 'lamp_red' if False else ('hull_rust' if i % 2 else 'hull_cream'), 0, ry=0)
    win_row(11.02, Y + .45, (-.6, 0, .6), w=.3)
    cy(10.25, Y + .84, 0, .5, .3, 'hull_teal', 20); ba(10.25, Y + 1.14, 0, .5, 'hull_teal', s=(1, .8, 1))
    cy(10.25, Y + 1.5, 0, .03, .35, 'trim_brass', 8, bev=0); ba(10.25, Y + 1.9, 0, .07, 'lamp')
    for z in (-.9, .9): cy(10.9, Y, z, .04, .9, 'trim_brass', 8, bev=0)

def x_lab():
    cy(10.3, Y, 0, .85, .7, 'hull', 24); cy(10.3, Y + .7, 0, .88, .06, 'trim_brass', 24)
    ba(10.3, Y + .72, 0, .8, 'glass_dome', seg=24); ba(10.3, Y + .95, 0, .3, 'lamp_cyan', seg=14)
    for i in range(8):
        a = i * math.pi / 4; tb([(10.3 + math.cos(a) * .8, Y + .74, math.sin(a) * .8), (10.3 + math.cos(a) * .2, Y + 1.5, math.sin(a) * .2)], .02, 'trim_brass')
    tb([(10.7, Y + .7, .75), (10.95, Y + 1.9, .9)], .04, 'dark'); ba(10.95, Y + 1.95, .9, .08, 'lamp_red')
    cy(10.8, Y, -.95, .2, .55, 'hull2', 10); win_row(11.12, Y + .3, (-.35, .35))

def x_greenhouse():
    bx(10.3, Y + .12, 0, 1.7, .24, 2.1, 'hull_soil', .02)
    ba(10.3, Y + .24, 0, .95, 'glass_dome', s=(1, .9, 1), seg=24)
    for i in range(6):
        a = i * math.pi / 6; tb([(10.3 + math.cos(a) * .95, Y + .24, math.sin(a) * .95 * 1.1), (10.3, Y + 1.1, 0), (10.3 - math.cos(a) * .95, Y + .24, -math.sin(a) * .95 * 1.1)], .025, 'trim_brass')
    import random; r = random.Random(3)
    for i in range(7): ba(10.3 + r.uniform(-.5, .5), Y + .45 + r.uniform(0, .2), r.uniform(-.6, .6), r.uniform(.18, .32), 'hull_leaf', seg=10)
    ba(10.3, Y + .5, 0, .06, 'lamp_green')

def x_refinery():
    for z in (-.55, .55):
        cy(10.15, Y, z, .45, 1.3, 'trim_copper', 18); ba(10.15, Y + 1.3, z, .45, 'trim_copper', s=(1, .5, 1))
        for k in range(3): cy(10.15, Y + .25 + k * .4, z, .47, .05, 'dark', 18, bev=0)
    cy(10.85, Y, 0, .2, 1.8, 'dark', 12); cy(10.85, Y + 1.8, 0, .25, .1, 'trim_brass', 12); ba(10.85, Y + 1.95, 0, .1, 'lamp_hot')
    tb([(10.15, Y + 1.0, .55), (10.6, Y + 1.0, .3), (10.85, Y + 1.0, 0)], .07, 'trim_brass'); tb([(10.15, Y + .4, -.55), (10.85, Y + .4, 0)], .07, 'trim_brass')
    bx(10.95, Y + .25, .95, .4, .5, .4, 'hull_rust', .03); bx(11.16, Y + .3, .95, .04, .18, .22, 'lamp_hot', 0)

def x_reactor():
    cy(10.3, Y, 0, .8, 1.1, 'hull2', 24)
    cy(10.3, Y + .55, 0, .84, .14, 'lamp_hot', 24, bev=0); cy(10.3, Y + .85, 0, .84, .08, 'trim_brass', 24)
    for i in range(8):
        a = i * math.pi / 4; bx(10.3 + math.cos(a) * .82, Y + .3, math.sin(a) * .82, .1, .5, .18, 'dark', .01, ry=-math.degrees(a))
    cy(10.3, Y + 1.1, 0, .45, .4, 'hull', 16); ba(10.3, Y + 1.55, 0, .25, 'lamp_hot')
    for i in range(4):
        a = math.radians(45 + 90 * i); tb([(10.3 + math.cos(a) * .84, Y + .1, math.sin(a) * .84), (10.3 + math.cos(a) * .5, Y + 1.3, math.sin(a) * .5)], .05, 'trim_brass')
    bx(10.3, Y + .03, 0, 1.9, .06, 1.9, 'hazard', 0)

def x_chapel():
    bx(10.2, Y + .45, 0, 1.3, .9, 1.0, 'hull_stone', .04)
    o = wedge([(-.7, 0), (.7, 0), (0, .55)], 1.2, 'trim_slate', loc=F(10.2, Y + .9, 0), rot=(math.pi / 2, 0, math.pi / 2), bevel=.02)
    bx(10.8, Y + .85, 0, .55, 1.7, .55, 'hull_stone', .04)
    cy(10.8, Y + 1.7, 0, .42, .7, 'trim_slate', 4, r2=.02)
    ba(10.8, Y + 1.45, 0, .14, 'trim_brass'); cy(10.8, Y + 2.38, 0, .015, .35, 'trim_brass', 6, bev=0)
    bx(11.08, Y + .55, 0, .04, .45, .22, 'win_warm', 0); bx(10.86, Y + .5, .52, .5, .36, .04, 'win_warm', 0)
    for z in (-.3, .3): bx(10.87, Y + .5, z, .04, .38, .14, 'win_warm', 0)

def x_archive():
    bx(10.25, Y + .4, 0, 1.5, .8, 1.9, 'hull_wall', .04); bx(10.3, Y + 1.05, 0, 1.2, .5, 1.5, 'hull_stone', .04); bx(10.35, Y + 1.45, 0, .8, .3, 1.0, 'trim_slate', .03)
    win_row(11.01, Y + .42, (-.6, -.2, .2, .6), w=.16)
    win_row(10.91, Y + 1.05, (-.3, .3), w=.25, h=.2)
    for z in (-.95, .95): cy(11.0, Y, z, .06, .8, 'hull_stone', 8)
    tb([(10.35, Y + 1.6, 0), (10.35, Y + 2.1, 0)], .03, 'trim_brass'); ba(10.35, Y + 2.15, 0, .1, 'lamp')

def x_observatory():
    cy(10.2, Y, 0, .95, .75, 'hull_wall', 24); cy(10.2, Y + .75, 0, 1.02, .1, 'trim_brass', 24)
    ba(10.2, Y + .82, 0, .92, 'trim_copper', (1, .95, 1), 24)
    bx(10.62, Y + 1.32, 0, .9, .62, .3, 'dark', .02)
    tb([(10.1, Y + 1.15, 0), (11.25, Y + 1.95, 0)], .15, 'trim_brass'); tb([(11.15, Y + 1.88, 0), (11.4, Y + 2.05, 0)], .2, 'trim_brass')
    for k in range(10):
        a = k * math.pi / 5 + .3; bx(10.2 + math.cos(a) * .95, Y + .4, math.sin(a) * .95, .05, .3, .2, 'win_warm', 0, ry=-math.degrees(a))
        for t in (.35, .75, 1.1): ba(10.2 + math.cos(a) * .92 * math.cos(t), Y + .82 + .88 * math.sin(t), math.sin(a) * .92 * math.cos(t), .03, 'trim_brass', seg=6)
    cy(9.5, Y, -.95, .22, 1.3, 'hull_stone', 12); ba(9.5, Y + 1.32, -.95, .2, 'trim_copper'); cy(9.5, Y + 1.5, -.95, .012, .4, 'trim_brass', 6, bev=0)

def x_bathhouse():
    bx(10.15, Y + .42, -.1, 1.7, .84, 1.7, 'hull_stone', .05); bx(10.15, Y + .87, -.1, 1.85, .08, 1.85, 'trim_copper', .02)
    ba(10.15, Y + .88, -.1, .66, 'hull_teal', (1, .8, 1), 20); ba(10.15, Y + 1.42, -.1, .09, 'lamp')
    for z in (-.75, -.33, .12, .55): cy(11.08, Y, z, .065, .84, 'hull_cream', 10)
    for z in (-.55, -.1, .34): bx(11.0, Y + .42, z, .04, .5, .26, 'win_warm', 0)
    for x in (9.6, 10.1, 10.6): bx(x, Y + .45, .76, .22, .4, .04, 'win_warm', 0)
    cy(10.75, Y, 1.08, .34, .3, 'hull_wall', 18); cy(10.75, Y + .3, 1.08, .29, .02, 'glass_dome', 18, bev=0)
    for q in (9.55, 9.85): tb([(q, Y + .9, -.75), (q, Y + 1.35, -.75)], .05, 'trim_copper'); cy(q, Y + 1.35, -.75, .08, .06, 'trim_brass', 10)

def x_theatre():
    bx(10.1, Y + .62, 0, 1.6, 1.24, 1.9, 'hull_rust', .04); bx(10.1, Y + 1.28, 0, 1.72, .1, 2.02, 'trim_brass', .02); bx(9.95, Y + 1.5, 0, 1.1, .4, 1.4, 'hull_wall', .03)
    bx(10.98, Y + 1.45, 0, .12, .5, 1.3, 'hull_cream', .02); cy(11.0, Y + 1.7, 0, .28, .1, 'trim_brass', 16)
    bx(11.1, Y + .82, 0, .5, .1, 1.5, 'trim_brass', .02)
    for k in range(9): ba(11.36, Y + .82, -.68 + k * .17, .035, 'lamp', seg=8)
    for z in (-.55, -.18, .18, .55): bx(10.92, Y + .38, z, .05, .62, .24, 'win_warm', 0)
    for z in (-.8, -.36, 0, .36, .8): cy(11.0, Y, z, .045, .8, 'hull_cream', 8)
    for z in (-.82, .82): bx(10.96, Y + 1.0, z, .06, .5, .3, 'lamp_hot', 0)
    for x in (9.6, 10.1, 10.6):
        for z in (-.97, .97): bx(x, Y + .7, z, .2, .5, .04, 'win_warm', 0)

def turret(top):
    cy(10.3, Y, 0, .85, .6, 'hull2', 24); cy(10.3, Y + .6, 0, .95, .1, 'trim_brass', 24); cy(10.3, Y + .7, 0, .62, .25, 'dark', 20)
    for i in range(6):
        a = math.radians(30 + 60 * i); bx(10.3 + math.cos(a) * .86, Y + .3, math.sin(a) * .86, .05, .18, .25, 'win_warm', 0, ry=-math.degrees(a))
    for i in range(12):
        a = i * math.pi / 6; ba(10.3 + math.cos(a) * .93, Y + .66, math.sin(a) * .93, .035, 'dark', seg=6)
    bx(10.3, Y + .02, 0, 1.9, .04, 1.9, 'hazard', 0)
    top(10.3, Y + .95)
def g_battery(x, y):
    bx(x, y + .25, 0, .9, .5, .9, 'hull', .06); bx(x - .1, y + .55, 0, .5, .12, .6, 'dark', .02)
    for z in (-.18, .18): cyl(F(x + .35 + .65, y + .3, z), .09, 1.3, 'dark', axis='X', verts=10); cyl(F(x + 1.6, y + .3, z), .12, .1, 'trim_brass', axis='X', verts=10)
def g_lantern(x, y):
    bx(x, y + .2, 0, .7, .4, .7, 'hull', .05); cyl(F(x + .8, y + .3, 0), .1, 1.0, 'trim_brass', axis='X', verts=10)
    for z in (-.42, .42):
        tb([(x, y + .3, z), (x, y + 1.0, z)], .03, 'trim_brass'); cy(x, y + 1.0, z, .14, .22, 'glass_dome', 6, bev=0); ba(x, y + 1.11, z, .08, 'lamp_green', seg=10)
        cy(x, y + 1.22, z, .16, .08, 'dark', 6, r2=.05)
def g_arc(x, y):
    cy(x, y, 0, .18, 1.1, 'trim_copper', 12)
    for j in range(4): ring(F(x, y + .25 + j * .25, 0), .36 - .05 * j, .05, 'trim_brass')
    ba(x, y + 1.25, 0, .22, 'lamp_cyan')
    for a in range(4): tb([(x, y + 1.25, 0), (x + math.cos(a * 1.57) * .4, y + 1.45, math.sin(a * 1.57) * .4)], .015, 'lamp_cyan')
def g_flak(x, y):
    bx(x, y + .3, 0, .8, .6, 1.0, 'hull', .06); bx(x - .2, y + .65, 0, .3, .1, .7, 'hazard', .01)
    for z in (-.3, -.1, .1, .3):
        for yy in (.18, .42): cyl(F(x + .75, y + yy, z), .06, .8, 'dark', axis='X', verts=8)
def g_prism(x, y):
    cy(x, y, 0, .3, .5, 'hull2', 12); ring(F(x, y + .5, 0), .32, .04, 'trim_brass')
    o = cyl(F(x + .15, y + 1.05, 0), .22, 1.1, 'lamp_violet', verts=6, r2=.04, rot=(0, 0, 0), bevel=0)
    o.rotation_euler = (math.radians(20), 0, 0)
    for k in range(3): cyl(F(x + math.cos(k * 2.1) * .18, y + .75, math.sin(k * 2.1) * .18), .08, .5, 'lamp_violet', verts=6, r2=.01, bevel=0)
def g_depth(x, y):
    ba(x, y + .35, 0, .55, 'hull'); cyl(F(x + .45, y + .75, 0), .3, 1.0, 'dark', verts=14, rot=(0, math.radians(35), 0) if False else None)
    o = bpy.context.object; o.rotation_euler = (0, -math.radians(55), 0); o.location = F(x + .55, y + .8, 0)
    ring(F(x + .95, y + 1.08, 0), .32, .06, 'trim_brass', axis='X', rot=(0, math.radians(35), 0))
def g_spire(x, y):
    bx(x, y + .35, 0, .8, .7, .8, 'hull_dom', .05); cyl(F(x + 1.15, y + .45, 0), .1, 1.6, 'hull_dom', axis='X', verts=10)
    cy(x - .1, y + .7, 0, .18, .9, 'hull_dom', 6, r2=.04); ba(x - .1, y + 1.62, 0, .08, 'lamp_red')
    for z in (-.41, .41): bx(x, y + .4, z, .6, .08, .02, 'lamp_red', 0)

ALL = ['workshop', 'market', 'lab', 'greenhouse', 'refinery', 'reactor', 'chapel', 'archive', 'observatory', 'bathhouse', 'theatre', 'battery', 'lantern', 'arc', 'flak', 'prism', 'depth', 'spire']
for n in (sys.argv[1:] or ALL):
    reset(); mats(); deck()
    if 'x_' + n in globals(): globals()['x_' + n]()
    else: turret(globals()['g_' + n])
    export('ax_' + n); look('look_ax_%s.png' % n, size=(360, 360), views=((20, 25), (300, 30)))
