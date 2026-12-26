#!/usr/bin/env python3
# board.py BOARD.pdf OUT [PICTURES]    make the owner's story and design board again (it's on their page of games, boards/terrashell.pdf)
# BOARD.pdf is the board as it is now: every picture is taken from there, in order, unless PICTURES holds a newer one of the same name (c_NAME.png or t_NAME.png)
# their rules: about 20 MB, no loading pages, no picture used twice, one picture of the main screen at most. then: node board.js OUT/board.html OUT/terrashell.pdf
# new pictures without buttons over them: in a copy of the game, let shot() hide every CanvasLayer and save again as c_NAME.png, and run the tests with --resolution 1920x1080
# a new picture that isn't on the board yet has to be in PICTURES. adding or moving one means giving all the others too, since the old board only knows them by their place
import glob,html,os,re,subprocess,sys
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__))+'/'; O=sys.argv[2].rstrip('/')+'/'; NEW=sys.argv[3].rstrip('/')+'/' if len(sys.argv)>3 else None
VERSION=re.search(r'config/version="(.*?)"',open(HERE+'../../project.godot').read()).group(1)
os.makedirs(O+'i',exist_ok=True); os.makedirs(O+'old',exist_ok=True)
subprocess.run(['pdfimages','-j',sys.argv[1],O+'old/p'],check=True)
OLD=sorted(glob.glob(O+'old/p-*.jpg'))
used={}
def pic(k,q=90,w=1440):
    a,n=k.split(':'); n,_,crop=n.partition('@')
    assert not any(u.split('@')[0]==k.split('@')[0] for u in used),'used twice: '+k
    j=O+'i/%s_%s.jpg'%(a,n); f=NEW+'%s_%s.png'%(a,n) if NEW else ''
    if f and os.path.exists(f):
        im=Image.open(f).convert('RGB')
        if crop:
            cx,cy,z=map(float,crop.split(',')); W,H=im.size; im=im.crop((round((cx-z/2)*W),round((cy-z/2)*H),round((cx+z/2)*W),round((cy+z/2)*H)))
        if w<im.width: im=im.resize((w,round(im.height*w/im.width)),Image.LANCZOS)
        im.save(j,quality=q,subsampling=0,optimize=True)
    elif len(used)<len(OLD): open(j,'wb').write(open(OLD[len(used)],'rb').read())
    else: missing.append(k)
    used[k]=1
    return 'i/%s_%s.jpg'%(a,n)
missing=[]; P=[]; e=html.escape
def fig(k,h,t,d,n=None,pos=None):
    st=' style="object-position:%s"'%pos if pos else ''
    return '<div class=f><div class=i style="height:%dpx"><img src="%s"%s>%s</div><h3>%s</h3><p>%s</p></div>'%(h,pic(k,w=1920 if h>500 else 1440),st,'<div class=n>%d</div>'%n if n else '',e(t),e(d))
def page(body,foot=True,cls=''):
    n=len(P)+1; P.append('<section class="p %s">%s%s</section>'%(cls,body,'<div class=foot><span>Terrashell</span><span>%d</span></div>'%n if foot else ''))
def top(t,d=''): return '<div class=top><h1>%s</h1>%s</div>'%(e(t),'<p>%s</p>'%e(d) if d else '')
def six(t,d,L,h=292,n0=None): page(top(t,d)+'<div class=g>'+''.join(fig(k,h,a,b,n0+i if n0 else None) for i,(k,a,b) in enumerate(L))+'</div>')
def big(t,d,A,B,h=(675,258),n0=None):
    page(top(t,d)+'<div class=side>'+fig(A[0],h[0],A[1],A[2],n0)+'<div class=col>'+''.join(fig(k,h[1],a,b,n0+1+i if n0 else None) for i,(k,a,b) in enumerate(B))+'</div></div>')

page('''<img src="%s" style="position:absolute;inset:0;width:1920px;height:1080px;object-fit:cover">
<div style="position:absolute;inset:0;background:linear-gradient(180deg,#0d0c0c00 38%%,#0d0c0ce8 88%%,#0d0c0c)"></div>
<div style="position:absolute;left:80px;bottom:78px"><div style="font:600 180px/1 BC;color:#fff">Terrashell</div>
<div style="font-size:37px;color:#fff;margin-top:22px">Space strategy game about miniature cities under glass</div>
<div style="font-size:28px;color:#e8dfd2;margin-top:10px">Miniature civilisations under glass, adrift in the dark. Start with one.</div></div>
<div style="position:absolute;right:80px;bottom:82px;border:2px solid #fff;border-radius:40px;color:#fff;font:600 27px/1 BC;padding:17px 24px">Story / Design board</div>'''%pic('o:000'),False)

num=lambda n,t:'<div><div style="font:600 64px/1.1 BC;color:#e0924b">%s</div><div>%s</div></div>'%(n,t)
page('<div style="position:absolute;left:80px;top:215px;width:790px"><h1>What it is</h1><p style="font-size:30px;line-height:1.5;color:#f2e9dc;margin-top:26px">You are the founder of one small city, sealed in a glass bubble and drifting in space. You build more bubbles, join them with tram lines, and grow a network that spreads across five galaxies. Along the way you look after the people inside, build a fleet, and take on whatever is guarding the next gate.</p><div style="display:grid;grid-template-columns:repeat(3,1fr);gap:26px 20px;margin-top:44px">'
 +num(5,'galaxies in every game')+num(203,'places on the map')+num(10,'kinds of city bubble')+num(18,'buildings and bubble guns')+num(20,'kinds of ship')+num(61,'technologies to research')
 +'</div></div><div class=f style="position:absolute;left:920px;top:255px;width:920px"><div class=i style="height:517px"><img src="%s"></div><p style="margin-top:14px">The main screen</p></div>'%pic('o:001'))

six('The story','',[('o:002','One city and a ship','You start with a single Home City and an old ship called the Wayfarer. A small card in the corner always says what would help most.'),
 ('o:003','The first bubbles','Ore comes first, then metal, then food and water. Each job gets a bubble of its own, and a tram line to join it up.'),
 ('c:rm_market_a','A look inside','Every city has room for three buildings. Once one is open, you can go through the door and see who is in there.'),
 ('o:005','The first fight','Sooner or later somebody comes for what you have. You build a shipyard, then warships, and stand between them and the glass.'),
 ('o:006','Something at the gate','The way to each new place is a gate, and something old is holding it. The Keeper is a lighthouse whose beam burns whatever it touches.'),
 ('o:007','A network of lights','With the gate open you settle the place behind it, then the next. Trams, trucks and haulers fill the lanes between them.')],n0=1)
big('The story, continued','',('o:008','A new galaxy','The second galaxy belongs to somebody else, and it is different every game. It might be the Dead, whose wrecked ships can rise and fight again.'),
 [('o:009','More than one pair of hands','By now there are more cities than you can run alone. Stewards look after whole galaxies, fleets follow standing orders, and an Assembly of your own people votes on the laws.'),
  ('o:010','Five galaxies','The whole map is five great spirals, with your empire lit up inside them. The last one belongs to the Crimson Dominion.')],n0=7)

six('The bubbles','Each kind of city does one job and has its own look, its own traffic and its own crowd.',[
 ('o:011','Mining World','A terraced quarry that digs the ore everything else is made from.'),('o:012','Foundry','Smelts ore into metal round an open crucible.'),('o:013','Ice World','Drills a living glacier for water and blue crystal.'),
 ('o:014','Agri World','A glasshouse and terraces that feed everybody.'),('o:015','Garden World','Waterfalls and a domed hall, for wealth and happier people.'),('o:016','Shipyard','Warships are built here, on the slip.')],h=302)
six('More bubbles','The nine specialists each have a second design as well, so no two networks look the same.',[
 ('c:tour_energy','Reactor World','A plasma column that powers the whole network.'),('c:tour_research','Research World','An observatory and laboratories, looking for the next idea.'),('c:tour_military','Citadel','Turrets, silos and room for a bigger fleet.'),
 ('c:tour_foundry2','Foundry, second design','A row of tall chimneys over the furnaces.'),('c:tour_farm2','Agri World, second design','Green terraces going up to the mill.'),('c:tour_shipyard2','Shipyard, second design','The whole ship stands upright while they build it.')],h=302)

page('<div style="display:grid;grid-template-columns:400px 1fr 1fr;column-gap:40px;row-gap:22px"><div style="grid-row:span 2"><h1>Life under the glass</h1><p style="font-size:27px;line-height:1.5;color:#f2e9dc;margin-top:24px">One turn of the mouse wheel after another takes you from a whole galaxy down to a street, through a door, and up to somebody\'s face.</p></div>'
 +fig('o:017',382,'On the street','People work, wait, talk and wave to each other.')+fig('c:wheel_face',382,'Face to face','Everybody has somewhere to be, and something to say about it.')
 +fig('c:wheel_street1',382,'The middle of town','Lorries come round past the market stalls and the campfire.')+fig('o:020',382,'The trams','Tram lines carry people and goods between the bubbles.')+'</div>')
six('Through the door','Twelve buildings have an inside you can look round. What you put in a city changes what it is good at.',[
 ('c:rm_bathhouse_a','The bathhouse','A tiled pool, a waterfall and lanterns on the water.'),('c:rm_chapel_b','The chapel','Stained glass, an organ and a bell of its own.'),('c:rm_archive_a','The archive','Ten thousand books, with ladders on a rail to reach them.'),
 ('c:rm_lab_a','The laboratory','A globe full of lightning, and a board nobody may rub out.'),('c:rm_reactor_a','The reactor core','A small sun you can look into, with turbines along the walls.'),('c:rm_refinery_a','The refinery','A ladle that pours, and bars cooling from yellow to black.')],h=302)
six('Six more rooms','People work, sit, read and talk in every one of them.',[
 ('c:rm_theatre_a','The theatre','Red seats, brass lamps and two shows a night.'),('c:rm_market_c','The market hall','Stalls round a fountain that runs, and prices that move.'),('c:rm_greenhouse_a','The greenhouse','Real trees under the glass, for food, water and calm.'),
 ('c:rm_workshop_a','The workshop','A ship engine on the stand, and a mech in for repairs.'),('c:rm_observatory_a','The observatory','Star charts on the walls and the sky through the slit.'),('c:rm_battery_a','The gun battery','A gun called Maud, and the crew who live with her.')],h=302)

big('The raiders','The first galaxy belongs to four raider captains. Each holds a corner of it and fights in their own way.',('c:toll_gate','The toll gate','The Toll King puts barriers across your roads and takes one crate in three. Fight him or pay him. Either way he leaves his ledgers behind, and there is something in them about every captain.'),
 [('c:chair_moot','The Empty Chair','When the Toll King is gone, every captain who is left wants his job. They all meet in one of your places to settle it.'),
  ('c:capt_raiders@.53,.56,.55','Captains with a grudge','Some get away, come back stronger, and remember you.')])
six('Enemies','Three of five enemies turn up in the middle of each game, chosen at random. Each fights its own way, and each has a story of its own to finish.',[
 ('c:foe_undead@.5,.47,.52','The Dead','Wrecks that get up and fight again.'),('o:025','The Swarm','Twice as many ships as anybody else, each about half as strong.'),('o:026','The Machines','Heavy armour, slow to turn, and very hard to stop.'),
 ('c:foe_shard@.47,.55,.5','The Shardborn','Never quite where you are aiming.'),('c:foe_abyss@.46,.5,.56','The Deep','Goes dark, then hits hardest on the way out of it.'),('c:front_there@.5,.52,.74','The Crimson Dominion','The last galaxy is theirs, and they live in walled fortresses.')],h=302)
six('Guardians','The gates are held by something bigger. Each one shows what it is about to do, and has something you need to break first.',[
 ('o:021','The Reed','One blade, very fast. It draws a line before it charges.'),('c:b_choir','The Choir','A great bell and the five who sing to it.'),('c:b_rib','The Long Rib','A spine with a furnace in its head that winds round your city.'),
 ('c:b_cathedral','The Cathedral','Every window is lit and there is nobody inside.'),('c:b_unheard','The Unheard','It can take hold of a ship. Go and look for it.'),('c:b_throne','The Crimson Throne','The end of the Dominion, if you can put out its lamps.')],h=302)

big('Ships','Command a fleet from above, or pick any ship and fly it yourself. What you fit to a ship shows on its hull.',('o:027','The hangar','Swap guns, shields, plating and engines on the real ship, or have your yards keep the whole fleet fitted for you.'),
 [('c:wake_near','The fleet','From small interceptors to carriers and flagships, with a trail of light behind each.'),('o:029','In the pilot seat','Fly, dodge, mine rocks and fight with your own hands.')])
big('When it goes wrong','A fleet mends, forms up and goes in together, and the game tells you honestly whether you would win before you send it.',('c:glass_cracks','The glass cracks','A city shows where it has been hit. Stop them in time and it can be mended.'),
 [('c:glass_t03','A city goes dark','When the dome goes, it goes in a burst of flying panes. You can build it again.'),('c:bk_3','Big ships break in two','Fire runs along the crack, and the two halves drift off as wreckage you can salvage.')])
big('The bigger picture','Zoom out and the bubble becomes a network, then a star system, then five galaxies.',('c:gal_system','The star system','Claim planets and give each one up to three jobs.'),
 [('t:war_map','The empire map','Every place, who holds it, and where the front is.'),('o:032','Research','Sixty-one projects, some of them learned from your enemies.')])
big('The Long Night','The last act. The Throne\'s red lamps were keeping something out. Now the dark is coming in from the edges, one place at a time.',('c:night_lantern','Lighting a lantern','Every galaxy needs a great lantern to push the night back. The dark sees each one you light, and goes for the next.'),
 [('c:night_building','Building one','Two can go up at a time, so you choose which galaxy to save first.'),('c:night_galaxies','Seen from far off','The dark lies across the stars and puts them out. Lit lanterns shine.')])

ht=[('Build a network','Add bubbles, join them with lines and choose what each city works on. Goods go from raw to refined to finished, and somebody has to carry them.'),('Make a few big choices','There are no long lists of small chores. Cities choose a trade to be known for, places take on a role, and laws last.'),
('Command or fly','Give orders from above with the mouse, or press F to take the controls of any ship you have picked.'),('Read the fight','Guardians show what they are about to do and which parts to break first. Getting out of the way matters as much as firepower.'),
('Take back ground','The enemy has shipyards, stores and keeps that lean on each other. Go straight for the lord of a region, or take it apart from the outside in.'),('Look after people','Cities want food, then cloth, then finer things. Give them a theatre, a chapel or a festival and they work better.'),
('Follow the stories','Your crew, your neighbours, the peoples you meet and the enemies you fight each have a story. How you end it leaves you something for good.'),('Hand things over','Stewards run whole galaxies, governors mend their own cities, fleets guard or attack without being told twice, and a home guard sees to raiders.')]
ct=[('Pick a bubble or ship','Left click'),('Give an order','Right click'),('Turn the view','Right drag'),('Zoom','Mouse wheel'),('Move about','W A S D'),('Build','B'),('Fleet','N'),('Empire map','U'),('Research','T'),('Pick all warships','G'),('Fly a ship, or leave it','F'),('Go to the last trouble','Space'),('Photo mode','O'),('Pause','P')]
page('<div style="display:grid;grid-template-columns:1fr 640px;column-gap:70px"><div><h1>How it plays</h1><div style="display:grid;grid-template-columns:1fr 1fr;gap:34px 46px;margin-top:36px">'+''.join('<div><h3 style="font-size:28px;margin-bottom:4px">%s</h3><p style="font-size:24px;line-height:1.42">%s</p></div>'%(e(a),e(b)) for a,b in ht)
 +'</div></div><div class=box style="padding:32px 40px 26px"><h2>Controls</h2>'+''.join('<div style="display:grid;grid-template-columns:1fr 1fr;border-top:1px solid #6b5f50;padding:12px 0;font-size:23px;line-height:1.35"><span style="color:#f2e9dc">%s</span><span>%s</span></div>'%(e(a),e(b)) for a,b in ct)+'</div></div>')
big('On a Steam Deck','The whole game plays with a controller, on a Deck or any other pad, and it always shows the buttons in your hands.',('t:pad_world','In your hands','Both sticks move and turn the view. The ring in the middle takes hold of whatever is nearest, and a row along the bottom says what every button does just now.'),
 [('t:pad_chart','Every button, drawn','What each one does out in the world, and in blue what it does when you fly.'),('t:pad_fly','Made for flying','Steer with one stick and set your speed with the other. The triggers aim and fire.')])
inc=[('Cities',['Home City and 9 kinds of specialist','A second design for each specialist','City levels from 1 to 10','11 buildings and 7 kinds of bubble gun','12 rooms to look inside','Festivals for every kind of city','Governors who mend their own cities']),
('The map',['5 galaxies, new every game','203 places','Planets with up to three jobs each','Free ports in the later galaxies','5 great works to build','Dozens of derelicts and oddities to find']),
('Friends and rivals',['Six crew, each with a story','Four other peoples to befriend','Two trading neighbours','An Assembly that votes on the laws','Captains who hold a grudge','Whoever the monsters leave behind, looking for a home']),
('Enemies',['Raiders, four captains and the Toll King','The Dead','The Machines','The Swarm','The Shardborn','The Deep','The Crimson Dominion']),
('Fleet',['20 kinds of ship','Parts to find, make and fit','Up to 8 fleets with standing orders','A home guard','Convoys, sieges and yard raids to take on','Flying and dogfighting by hand']),
('Ways to play',['New game with your own founder','Late-game sandbox','Long-war sandbox','Danger settings','Photo mode','Mouse and keys, or a controller','Windows, Linux and Steam Deck'])]
page(top('Everything included')+'<div class=g style="column-gap:36px;row-gap:28px">'+''.join('<div class=box style="height:385px"><h2>%s</h2><ul>%s</ul></div>'%(e(a),''.join('<li>%s</li>'%e(x) for x in L)) for a,L in inc)+'</div>')
sw=[('brass','#c69668','#0d0c0c'),('copper','#97593f','#fff'),('lamp cream','#e9cba2','#0d0c0c'),('foundry red','#cb583b','#0d0c0c'),('farm green','#a4ae6a','#0d0c0c'),('deep space blue','#1f3f60','#fff')]
page('<div style="display:grid;grid-template-columns:1fr 890px;column-gap:90px"><div><h1>The look</h1><p style="font-size:30px;line-height:1.55;color:#f2e9dc;margin-top:26px">A detailed, warmly lit industrial miniature under glass, all brass, copper, cream and rust against dark space. The Dominion is black and red, and ancient things are cold blue and violet.</p><div style="font:600 96px/1 BC;color:#f2e9dc;margin:62px 0 44px">Terrashell</div><h3>Get it</h3><p style="font-size:26px;line-height:1.45"><a href="https://minimick50.github.io/" style="color:#f2e9dc">minimick50.github.io</a><br>Windows, Linux and Steam Deck<br>Version '+VERSION+'<br>Made with Godot 4.4 and Blender</p></div><div style="display:grid;grid-template-columns:1fr 1fr;gap:18px">'
 +''.join('<div style="height:298px;border-radius:12px;background:%s;color:%s;padding:24px;display:flex;flex-direction:column;justify-content:flex-end"><b style="font:600 27px/1.3 BC">%s</b>%s</div>'%(c,t,n,c) for n,c,t in sw)+'</div></div>')
css=open(HERE+'board.css').read().replace('font/','file://'+HERE+'../../tex/')
open(O+'board.html','w').write('<!doctype html><html lang=en><meta charset=utf-8><title>Terrashell: story and design board</title><style>'+css+'</style><body>'+''.join(P))
print(len(P),'pages',len(used),'pictures; missing:',missing)
