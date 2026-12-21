# the Hush fighter, frigate and cruiser, built in the style of the design pack's Hush corvette and flagship:
# banded armour round a dark core, mandibles at the head, swept fins with violet edges, a glowing engine ring
import sys; sys.path.insert(0, '/home/claude/blend')
from bk import *

def hush(name, bands, fins, pods=False, arc=False, spikes=0, R=1.0):
    reset()
    borrow('h_flagship', {'core': 'm_0', 'plate': 'm_1', 'band': 'm_2', 'rail': 'm_3', 'pod': 'm_4', 'vio': 'm_5', 'disc': 'm_6', 'edge': 'm_7', 'blue': 'm_8', 'arcm': 'm_9'})
    L = bands * 1.0
    prof = lambda t: R * (0.62 + 0.55 * math.sin(math.pi * min(1, max(0, t * 1.05 + .02))) ** .7)   # thick in the middle, narrow head and tail
    y0 = -L / 2
    cyl((0, 0, 0), R * .55, L + .6, 'core', axis='Y', verts=20)
    for i in range(bands):
        t = (i + .5) / bands; r = prof(t); y = y0 + (i + .5) * L / bands
        cyl((0, y, 0), r, L / bands * .82, 'band' if i % 2 == 0 else 'plate', axis='Y', verts=28, bevel=.04, uv=.6)
        cyl((0, y + L / bands * .44, 0), r * .9, .08, 'core', axis='Y', verts=28, bevel=0)          # the seam between plates
    # head: a rounded plate cap and two curved mandibles
    ball((0, y0 - .15, 0), prof(0) * 1.02, 'plate', scale=(1, .8, .9), uv=.6)
    for sx in (-1, 1):
        tube([(sx * .35 * R, y0 - .45, -.05), (sx * .9 * R, y0 - 1.1, 0), (sx * .85 * R, y0 - 1.75, .05), (sx * .4 * R, y0 - 2.15, .05)], .16 * R, 'core', r_end=.05 * R)
        ball((sx * .45 * R, y0 - .55, .25 * R), .09 * R, 'blue')                                    # eyes
    # tail: a tapering cone and the engine ring
    yt = -y0
    cyl((0, yt + .35, 0), prof(1) * .95, .7, 'core', axis='Y', verts=28, r2=prof(1) * .7)
    ring((0, yt + .72, 0), prof(1) * .62, .09 * R, 'core', axis='Y')
    cyl((0, yt + .74, 0), prof(1) * .55, .06, 'disc', axis='Y', verts=28, bevel=0)
    glow((0, yt + .8, 0), prof(1) * 1.1, c='b9a8ff')
    # spine rail along the back
    box((0, 0, max(prof(.5), R) + .02), (.05 * R, L * .7, .04 * R), 'rail', bevel=0)
    # fins in pairs, swept back, violet edged
    for j in range(fins):
        y = y0 + L * (.3 + .45 * j / max(1, fins - 1)) if fins > 1 else 0
        for sx in (-1, 1):
            w = 1.6 * R * (1 - .15 * j); r_ = prof((y - y0) / L) * .8
            pts = [(0, 0), (w, .55 * R), (w * 1.05, 1.15 * R), (0, .75 * R)]
            o = wedge([(sx * (r_ + x), y + yy) for x, yy in pts], .06 * R, 'pod', loc=(0, 0, -.15 * R), rot=(0, sx * .25, 0), uv=.6)
            e = [(w * .97, .55 * R), (w * 1.07, .55 * R), (w * 1.1, 1.15 * R), (w * 1.0, 1.15 * R)]
            wedge([(sx * (r_ + x), y + yy) for x, yy in e], .075 * R, 'edge', loc=(0, 0, -.15 * R), rot=(0, sx * .25, 0), bevel=0)
    # side pods (cruiser): armoured cylinders with violet lights and their own engines
    if pods:
        for sx in (-1, 1):
            x = sx * (prof(.5) + .55 * R); cyl((x, 0, -.25 * R), .42 * R, L * .5, 'pod', axis='Y', verts=20, bevel=.04, uv=.6)
            ball((x, -L * .25, -.25 * R), .42 * R, 'pod', scale=(1, 1.3, 1))
            for k in range(4): ball((x + sx * .4 * R, -L * .18 + k * L * .12, -.25 * R), .07 * R, 'vio')
            cyl((x, L * .25 + .05, -.25 * R), .3 * R, .05, 'disc', axis='Y', bevel=0)
            glow((x, L * .25 + .1, -.25 * R), .7 * R, c='b9a8ff')
            box((x * .7, 0, -.2 * R), (abs(x) * .5, .5 * R, .14 * R), 'core')
    # dorsal arc of spikes (flagship family)
    if arc:
        pts = [(0, -L * .15 + math.cos(a) * 0, max(prof(.5), R) + math.sin(a) * 1.1 * R) for a in [i * math.pi / 10 for i in range(11)]]
        pts = [(0, -L * .12 + L * .24 * i / 10, max(prof(.5), R) + math.sin(math.pi * i / 10) * 1.2 * R) for i in range(11)]
        tube(pts, .07 * R, 'arcm')
    for k in range(spikes):
        y = y0 + L * (k + .5) / spikes
        cyl((0, y, prof((y - y0) / L) + .25 * R), .09 * R, .5 * R, 'core', r2=.005, verts=8, bevel=0)
    # small violet lights along the lower seams
    for i in range(bands):
        y = y0 + (i + .9) * L / bands
        for sx in (-1, 1): ball((sx * prof((i + .9) / bands) * .7, y, -prof((i + .9) / bands) * .7), .06 * R, 'vio', seg=10)
    export(name)
    look('/tmp/look_%s.png' % name)

which = sys.argv[1:] if len(sys.argv) > 1 else ['h_fighter', 'h_frigate', 'h_cruiser']
if 'h_fighter' in which: hush('h_fighter', 3, 1, R=.8)
if 'h_frigate' in which: hush('h_frigate', 5, 2, spikes=3)
if 'h_cruiser' in which: hush('h_cruiser', 7, 3, pods=True, arc=True, spikes=4)
