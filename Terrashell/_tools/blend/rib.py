# the Long Rib's head and tail, in the bone and amber of the design pack's rib segment (b_ribs)
import sys; sys.path.insert(0, '/home/claude/blend')
from bk import *

def mats():
    borrow('b_ribs', {'bone': 'm_0', 'bone2': 'm_1', 'amber': 'm_2', 'glow': 'm_3'})

def flange(y, r, axis_len=.5):
    ring((0, y, 0), r * .82, r * .17, 'bone2', axis='Y')                              # a bone collar, open in the middle
    cyl((0, y, 0), r * .66, axis_len * .5, 'amber', axis='Y', verts=28, bevel=0)      # the lit core showing through
    ring((0, y - r * .12, 0), r * .82, r * .05, 'glow', axis='Y')
    for i in range(10):
        a = i * math.pi / 5; ball((math.cos(a) * r * .82, y - r * .17, math.sin(a) * r * .82), r * .08, 'bone', seg=10)

def head():
    reset(); mats()
    # skull: long and low, a heavy brow, sockets lit from inside
    ball((0, -1.2, .3), 1.9, 'bone', scale=(.85, 1.55, .72), uv=.5)
    ball((0, -3.6, .1), 1.05, 'bone', scale=(.8, 1.3, .6), uv=.5)                  # snout
    for sx in (-1, 1):
        ball((sx * 1.0, -2.2, .95), .62, 'bone2', scale=(1.2, 1.0, .55), uv=.5)       # brow
        ball((sx * 1.3, -2.45, .62), .34, 'glow', seg=16)                               # eyes
        tube([(sx * .9, -.2, 1.1), (sx * 1.6, .8, 2.3), (sx * 1.5, 2.2, 3.1), (sx * .9, 3.4, 3.3)], .32, 'bone2', r_end=.05)   # horns
        for k in range(4):                                                             # cheek spurs
            tube([(sx * 1.35, -1.6 + k * .7, -.2), (sx * 2.1, -1.3 + k * .7, -.6), (sx * 2.3, -.9 + k * .7, -1.3)], .18, 'bone', r_end=.05)
    # jaw hanging a little open, the amber light inside
    ball((0, -2.4, -.75), 1.25, 'bone2', scale=(.78, 1.65, .38), uv=.5)
    ball((0, -2.3, -.2), .8, 'amber', scale=(.7, 1.6, .35))
    for i in range(7):                                                                 # teeth
        x = -.6 + i * .2
        cyl((x, -4.2 + abs(x) * .9, -.25), .07, .4, 'bone', r2=.01, verts=8, bevel=0)
    # neck and the flange the first rib segment hangs from
    cyl((0, 1.4, 0), 1.0, 1.6, 'bone2', axis='Y', verts=24, uv=.5)
    flange(2.4, 1.7)
    for k in range(3):
        for sx in (-1, 1):
            y = .8 + k * .55
            tube([(sx * .9, y, .2), (sx * 1.9, y, .4), (sx * 2.5, y + .15, -.5), (sx * 2.4, y + .25, -1.5), (sx * 1.7, y + .3, -2.2)], .24, 'bone', r_end=.07)
    cyl((0, 1.0, 1.6), .15, 1.6, 'bone2', r2=.02, verts=10, bevel=0, rot=(-.5, 0, 0))   # dorsal spine
    export('b_riba'); look('/tmp/look_b_riba.png')

def tail():
    reset(); mats()
    y = 0.0; r = 1.7
    spine = []
    for k in range(6):
        flange(y, r, .45)
        cyl((0, y + .45, 0), r * .55, .5, 'bone', axis='Y', verts=20, uv=.5)
        for sx in (-1, 1):
            tube([(sx * r * .5, y + .3, .1), (sx * r * 1.15, y + .35, .0), (sx * r * 1.25, y + .55, -.8 * r), (sx * r * .9, y + .7, -1.25 * r)], .17 * r, 'bone', r_end=.05)
        cyl((0, y + .2, r * .95), .1 * r, .9 * r, 'bone2', r2=.01, verts=8, bevel=0, rot=(-.35, 0, 0))
        spine.append((0, y, 0)); y += 1.35 * (r / 1.7) + .5; r *= .8
    tube(spine + [(0, y + .5, 0)], .35, 'bone2', r_end=.12)
    # the tail blade: two bone vanes with a lit seam
    wedge([(0, 0), (1.3, .9), (.2, 4.2), (0, 4.6), (-.2, 4.2), (-1.3, .9)], .16, 'bone', loc=(0, y, 0), rot=(0, 0, 0), uv=.5)
    wedge([(0, 0), (.25, .6), (0, 4.3), (-.25, .6)], .2, 'glow', loc=(0, y + .1, 0), bevel=0)
    wedge([(0, 0), (.9, .6), (.15, 3.2), (0, 3.5), (-.15, 3.2), (-.9, .6)], .14, 'bone2', loc=(0, y + .3, 0), rot=(0, math.pi / 2, 0), uv=.5)
    export('b_ribt'); look('/tmp/look_b_ribt.png')

w = sys.argv[1:] or ['head', 'tail']
if 'head' in w: head()
if 'tail' in w: tail()
