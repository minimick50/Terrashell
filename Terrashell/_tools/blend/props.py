# planet-job and city props that were cruder than everything round them
import sys; sys.path.insert(0, '/home/claude/blend')
from bk import *

def pm():
    borrow('s_frigate', {'hull': 'hull_0', 'hull2': 'hull2_5', 'dark': 'dark_2', 'hazard': 'hazard_4', 'lamp': 'lamp_6', 'glow': 'glowSoft_17', 'glassw': 'glass_10'})
    mat('trim_brass', (.78, .55, .25), .35, .85)
    mat('trim_copper', (.7, .38, .2), .4, .8)

def skim():
    """Skimmers: a gas-scoop tanker hanging under its mooring ring, intake funnel down into the storms"""
    reset(); pm()
    ring((0, 0, 3.4), 3.6, .35, 'hull2', axis='Z')                     # mooring ring
    for i in range(6):
        a = i * math.pi / 3; box((math.cos(a) * 3.6, math.sin(a) * 3.6, 3.4), (.7, .7, .8), 'dark', rot=(0, 0, a))
        ball((math.cos(a) * 3.6, math.sin(a) * 3.6, 3.95), .14, 'lamp', seg=8)
    for i in range(3):
        a = i * 2 * math.pi / 3 + .5
        tube([(math.cos(a) * 3.4, math.sin(a) * 3.4, 3.3), (0, 0, 1.6)], .06, 'trim_brass')
    cyl((0, 0, .6), 1.9, 5.5, 'hull', axis='Y', verts=20, uv=.5)            # the tanker
    for k in range(4): ring((0, -2.2 + k * 1.45, .6), 1.95, .1, 'trim_brass', axis='Y', seg=32)
    ball((0, -2.75, .6), 1.9, 'hull', scale=(1, .5, 1), uv=.5)
    ball((0, 2.75, .6), 1.9, 'hull2', scale=(1, .4, 1), uv=.5)
    box((0, 0, 2.55), (1.2, 3.6, .5), 'hull2', uv=.5)
    for k in range(5): box((.61, -1.6 + k * .8, 2.55), (.04, .35, .2), 'lamp', bevel=0)
    # intake: a funnel reaching down, lit inside
    cyl((0, -.5, -2.2), .7, 2.6, 'dark', verts=16)
    cyl((0, -.5, -4.1), 2.0, 1.4, 'trim_copper', verts=24, r2=.75)
    cyl((0, -.5, -4.75), 1.85, .1, 'glow', verts=24, bevel=0)
    for i in range(8):
        a = i * math.pi / 4; box((math.cos(a) * 1.4, -.5 + math.sin(a) * 1.4, -4.1), (.12, .12, 1.4), 'dark', rot=(0, 0, a))
    # side tanks and a little bridge
    for sx in (-1, 1):
        cyl((sx * 2.3, .4, .0), .7, 3.6, 'hull2', axis='Y', verts=16, uv=.5)
        ball((sx * 2.3, -1.4, .0), .7, 'hull2', scale=(1, .6, 1))
        box((sx * 1.6, .4, .3), (.6, 1.2, .3), 'dark')
    box((0, -2.2, 2.0), (1.4, 1.0, 1.0), 'hull2', uv=.5)
    box((0, -2.72, 2.1), (1.1, .05, .35), 'glassw', bevel=0)
    cyl((0, 3.6, .6), .9, .8, 'dark', axis='Y', verts=16, r2=.6)
    glow((0, 4.1, .6), .8)
    export('o_skim'); look('/tmp/look_o_skim.png')

def lantern():
    """a street lantern: brass post-top lantern, glass panes, a modest flame"""
    reset(); pm()
    mat('glass_pane', (.9, .75, .5), .1, 0, alpha=.35)
    mat('lamp_flame', (1, .7, .35), .4, 0, em=(1, .62, .28), ems=1.3)
    cyl((0, 0, .05), .44, .1, 'dark', verts=6)
    cyl((0, 0, 1.15), .42, .1, 'dark', verts=6)
    ring((0, 0, 1.95), .14, .03, 'trim_brass', axis='X')
    cyl((0, 0, 1.45), .5, .5, 'trim_brass', verts=6, r2=.08)
    ball((0, 0, 1.75), .07, 'trim_brass', seg=8)
    for i in range(6):
        a = i * math.pi / 3 + math.pi / 6; box((math.cos(a) * .4, math.sin(a) * .4, .6), (.05, .05, 1.1), 'trim_brass', rot=(0, 0, a), bevel=0)
    cyl((0, 0, .6), .38, 1.0, 'glass_pane', verts=6, bevel=0, cap=False)
    ball((0, 0, .55), .2, 'lamp_flame', scale=(1, 1, 1.5), seg=12)
    cyl((0, 0, .2), .1, .3, 'dark', verts=8)
    export('p_lantern'); look('/tmp/look_p_lantern.png')

def cart():
    """a mine cart: riveted steel tub on four wheels, a heap of ore"""
    reset(); pm()
    mat('rock_ore', (.42, .3, .2), .9, .05)
    box((0, 0, .45), (1.0, 1.4, .6), 'hull2', uv=.5)
    box((0, 0, .78), (1.1, 1.5, .08), 'trim_copper', bevel=.01)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl((sx * .52, sy * .45, .18), .2, .1, 'dark', axis='X', verts=12)
            cyl((sx * .58, sy * .45, .18), .08, .04, 'trim_brass', axis='X', verts=8)
        for k in range(5): ball((sx * .505, -.55 + k * .275, .62), .025, 'trim_brass', seg=6)
    box((0, 0, .17), (.7, 1.2, .1), 'dark')
    import random; r = random.Random(2)
    for i in range(9): ball((r.uniform(-.35, .35), r.uniform(-.5, .5), .82 + r.uniform(0, .15)), r.uniform(.14, .22), 'rock_ore', seg=8)
    export('p_cart'); look('/tmp/look_p_cart.png')

def dish():
    """a dish aerial on a turret base"""
    reset(); pm()
    cyl((0, 0, .15), .45, .3, 'dark', verts=12)
    cyl((0, 0, .5), .2, .5, 'hull2', verts=12)
    box((0, 0, .8), (.5, .3, .2), 'hull2')
    o = cyl((0, -.1, 1.25), .75, .32, 'hull2', verts=28, r2=.18, cap=False, bevel=0); o.rotation_euler = (math.pi / 2 + .5, 0, 0)
    o = cyl((0, -.02, 1.22), .2, .12, 'dark', verts=16); o.rotation_euler = (math.pi / 2 + .5, 0, 0)
    ring((0, -.12, 1.25), .74, .05, 'trim_brass', rot=(-(math.pi / 2 - .5), 0, 0))
    tube([(0, -.25, 1.2), (0, -.9, 1.55)], .03, 'trim_brass')
    tube([(.5, -.2, .9), (0, -.9, 1.55)], .02, 'trim_brass'); tube([(-.5, -.2, .9), (0, -.9, 1.55)], .02, 'trim_brass')
    ball((0, -.92, 1.56), .06, 'lamp', seg=8)
    export('p_dish'); look('/tmp/look_p_dish.png')

def drone():
    """a little cargo drone: four ducted fans and a crate"""
    reset(); pm()
    box((0, 0, 0), (.5, .7, .25), 'hull', uv=.5)
    box((0, 0, -.25), (.4, .4, .3), 'hazard', uv=.5)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((sx * .3, sy * .35, 0), (.35, .06, .06), 'dark', rot=(0, 0, math.atan2(sy * .35, sx * .3)))
            ring((sx * .5, sy * .55, .05), .2, .04, 'trim_brass')
            box((sx * .5, sy * .55, .05), (.34, .04, .01), 'dark', bevel=0)
    ball((0, -.36, .03), .06, 'lamp', seg=8)
    export('p_drone'); look('/tmp/look_p_drone.png')

def wheel():
    """a cart or cog wheel"""
    reset(); pm()
    ring((0, 0, 0), .8, .1, 'trim_brass', axis='X', seg=32)
    cyl((0, 0, 0), .2, .3, 'dark', axis='X', verts=12)
    for i in range(8):
        a = i * math.pi / 4; box((0, math.cos(a) * .45, math.sin(a) * .45), (.08, .08, .7), 'hull2', rot=(a - math.pi / 2, 0, 0), bevel=0)
    for i in range(12):
        a = i * math.pi / 6; box((0, math.cos(a) * .92, math.sin(a) * .92), (.16, .14, .14), 'dark', rot=(a - math.pi / 2, 0, 0), bevel=.01)
    export('p_wheel'); look('/tmp/look_p_wheel.png')

def ring2():
    """a hoop of riveted brass"""
    reset(); pm()
    ring((0, 0, 0), .7, .08, 'trim_brass', axis='Y', seg=36)
    for i in range(16):
        a = i * math.pi / 8; ball((math.cos(a) * .7, 0, math.sin(a) * .7), .11, 'dark', seg=8)
    export('p_ring2'); look('/tmp/look_p_ring2.png')

w = sys.argv[1:] or ['skim', 'lantern', 'cart', 'dish', 'drone', 'wheel', 'ring2']
for f in w: globals()[f]()
