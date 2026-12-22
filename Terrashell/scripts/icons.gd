class_name Icons
# every small picture in the interface, drawn as lines on a 24 by 24 grid and coloured by whoever uses it
const S='<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">%s</svg>'
const I={
	# goods
	cr='<circle cx="12" cy="12" r="8.5"/><path d="M14.8 9.2a3.6 3.6 0 1 0 0 5.6"/>',
	food='<path d="M12 21V9"/><path d="M12 12c-4 0-5.500-2.500-5.500-5.500C10 6.500 12 8.500 12 12z" fill="#fff"/><path d="M12 9c0-3.500 2-5.500 5.500-5.500C17.500 7 15.500 9 12 9z" fill="#fff"/><path d="M12 17c3 0 5-1.500 5.500-4.500C14 12.500 12 14 12 17z" fill="#fff"/>',
	water='<path d="M12 3c3.500 4.500 6 7.500 6 11a6 6 0 0 1-12 0c0-3.500 2.500-6.500 6-11z"/><path d="M9.300 14.500a2.800 2.800 0 0 0 2.400 2.700"/>',
	energy='<path d="M13.500 2.500 5.500 13.500h5.500l-1 8 8.500-11.500h-5.800z" fill="#fff" stroke-width="1.200"/>',
	ore='<path d="M4 15.500 7 8l5.500-3.500L18 7l2.500 7-3 5h-10z"/><path d="M7 8l4.500 4L18 7M11.500 12l-1 7M11.500 12l9 2"/>',
	metal='<path d="M3 17.500 5.200 12h5.600l2.200 5.500zM11.500 17.500l2-5.500h5.300l2.200 5.500z"/><path d="M7.300 10 9.300 5h5.400l2 5z"/>',
	crystal='<path d="M12 2.500 17 8l-1.500 9L12 21.500 8.500 17 7 8z"/><path d="M7 8h10M12 2.500 10 8l2 13.500M12 2.500 14 8"/>',
	circuits='<rect x="6.500" y="6.500" width="11" height="11" rx="1.500"/><rect x="10" y="10" width="4" height="4" fill="#fff"/><path d="M9.500 6.500V3M14.500 6.500V3M9.500 21v-3.500M14.500 21v-3.500M6.500 9.500H3M6.500 14.500H3M21 9.500h-3.500M21 14.500h-3.500"/>',
	hull='<path d="M4 5h16v14H4z"/><path d="M4 12h16M11 5v7M14 12v7"/><path d="M6.500 7.700h.01M17.500 7.700h.01M6.500 16.300h.01M17.500 16.300h.01" stroke-width="2.200"/>',
	ammo='<path d="M8 21V10c0-3 1.500-5.500 4-7.500 2.500 2 4 4.500 4 7.500v11z"/><path d="M8 17.500h8M8 11h8"/>',
	rp='<path d="M9.500 3h5M10.500 3v6.500L5 18.500A1.700 1.700 0 0 0 6.500 21h11a1.700 1.700 0 0 0 1.500-2.500L13.500 9.500V3"/><path d="M7.500 15.500h9" /><path d="M8 17l-1 2h10l-1-2z" fill="#fff"/>',
	# finer goods
	glass='<path d="M8.500 3h7l1.500 6a5 5 0 0 1-10 0z"/><path d="M12 14v6M8.500 20.500h7M7.200 8.500h9.600"/><path d="M9.500 5l-.6 2.500"/>',
	parts='<circle cx="12" cy="12" r="5.200"/><circle cx="12" cy="12" r="1.800" fill="#fff"/><path d="M12 6.800V3.500M12 20.500v-3.300M6.800 12H3.500M20.500 12h-3.300M8.300 8.300 6 6M18 18l-2.300-2.300M15.700 8.300 18 6M6 18l2.300-2.300" stroke-width="2.600"/>',
	cloth='<path d="M8.500 4 4 7l2 4 2-1v10h8V10l2 1 2-4-4.500-3c-.5 1.800-1.800 2.700-3.500 2.700S9 5.800 8.500 4z"/><path d="M12 11.500v5.500"/>',
	brandy='<path d="M10 2.800h4v5c0 1.400 2.500 2 2.500 4.500V21h-9v-8.700c0-2.500 2.500-3.100 2.500-4.500z"/><path d="M7.500 13.500h9v4.500h-9z" fill="#fff"/><path d="M10 5h4"/>',
	instr='<circle cx="12" cy="13" r="7.800"/><path d="M12 5.200V2.500M10 2.500h4"/><path d="M15 10l-2 4.200L9 16l2-4.200z" fill="#fff"/>',
	engine='<path d="M4 9h3l2-2.500h6l2 2.500h3v7h-3l-2 2.500H9L7 16H4z"/><circle cx="12" cy="12.500" r="2.800" fill="#fff"/><path d="M12 6.500V3.500M9.500 3.500h5"/>',
	oil='<path d="M7 20.500h10M8.500 20.500 7.500 11h9l-1 9.500M9 11c0-2 1-3 1-4.500h4c0 1.500 1 2.500 1 4.500"/><path d="M12 2.300c1.200 1.400 1.200 2.600 0 3.600-1.200-1-1.200-2.200 0-3.600z" fill="#fff"/><path d="M12 13.500v4"/>',
	cogs='<circle cx="9" cy="9.500" r="4"/><circle cx="16.500" cy="16.500" r="3"/><path d="M9 5.500v-2M9 15.500v-2M5 9.500H3M15 9.500h-2M6.200 6.700 4.800 5.300M13.200 5.300l-1.400 1.400M6.200 12.300l-1.400 1.400M16.500 13.500v-1.300M16.500 20.800v-1.300M13.500 16.500h-1.300M20.800 16.500h-1.300" stroke-width="2.200"/><circle cx="9" cy="9.500" r="1.100" fill="#fff"/>',
	chitin='<path d="M12 3c4.500 1.500 7 5 7 9.500 0 4-3 7-7 8.500-4-1.500-7-4.500-7-8.500C5 8 7.500 4.500 12 3z"/><path d="M12 3v18M12 8.500c-2.500 0-4.500.8-6 2.500M12 8.500c2.500 0 4.500.8 6 2.500M12 13.500c-2.200 0-4 .8-5.500 2.500M12 13.500c2.200 0 4 .8 5.500 2.500"/>',
	chime='<path d="M4 5.500h16M7 5.500v10M12 5.500v14M17 5.500v7.500"/><path d="M5.700 15.500h2.600M10.700 19.500h2.600M15.700 13h2.600" stroke-width="2.800"/><path d="M12 5.500V3"/>',
	pearl='<circle cx="12" cy="9.500" r="4" fill="#fff"/><path d="M2.500 12.500c3 5 6 7.500 9.500 7.500s6.500-2.500 9.500-7.500c-2 .8-3.500 1-5 .8M2.500 12.500c2 .8 3.500 1 5 .8"/>',
	black='<path d="M3.500 16.500 6 10h12l2.500 6.500z" fill="#fff"/><path d="M7.500 10 9.500 5.500h5l2 4.500M8 19.500h8"/>',
	# the bar down the side
	missions='<path d="M6 21V4"/><path d="M6 4.500h11.500L15 8.500l2.500 4H6z" fill="#fff"/>',
	build='<path d="M5 21V6h13M5 6l4-3.500M9 6v3.500M16 6v5"/><path d="M13.500 11h5v4h-5z" fill="#fff"/><path d="M3 21h8"/>',
	city='<circle cx="12" cy="11.500" r="8.500"/><path d="M5 15.500h14"/><path d="M8.500 15V11h2.500V8h3v4.500h2V15z" fill="#fff" stroke-width="1"/>',
	fleet='<path d="M12 2.500c2.500 2.500 3.500 5.500 3.500 9V17h-7v-5.500c0-3.500 1-6.500 3.500-9z"/><path d="M8.500 12 4 16.500V19l4.500-2M15.500 12l4.500 4.500V19l-4.500-2M10.500 20.500h3"/>',
	paths='<circle cx="5.500" cy="18" r="2.500" fill="#fff"/><circle cx="12" cy="9.500" r="2.500"/><circle cx="19" cy="15" r="2.500"/><circle cx="17" cy="4.500" r="2"/><path d="M7 16l3.300-4.300M14.200 11l2.800 2.300M13.700 7.800l1.800-1.900"/>',
	site='<circle cx="12" cy="12" r="5.500"/><path d="M6.700 13.500C3.500 15.800 2 17.900 2.700 18.900c1 1.600 6-.2 11.300-4s8.600-8.200 7.600-9.700c-.6-1-3-.5-6.100 1"/>',
	research='<circle cx="12" cy="12" r="1.800" fill="#fff"/><ellipse cx="12" cy="12" rx="9.500" ry="3.800"/><ellipse cx="12" cy="12" rx="9.500" ry="3.800" transform="rotate(60 12 12)"/><ellipse cx="12" cy="12" rx="9.500" ry="3.800" transform="rotate(120 12 12)"/>',
	market='<path d="M12 4v16M8 20.500h8M4.500 7.500 12 5.500l7.500 2"/><path d="M4.500 7.500 2 14h5zM19.500 7.500 17 14h5z"/><path d="M2 14a2.500 2.500 0 0 0 5 0zM17 14a2.500 2.500 0 0 0 5 0z" fill="#fff"/>',
	council='<path d="M3 9.500 12 4l9 5.500zM4 20.500h16M5.500 17.500h13"/><path d="M7 9.500v8M12 9.500v8M17 9.500v8"/>',
	crew='<circle cx="9" cy="8" r="3.500"/><path d="M2.500 20c.3-4 2.800-6.500 6.500-6.500s6.200 2.500 6.500 6.500z"/><path d="M15.500 4.800a3.300 3.300 0 0 1 0 6.400M17.500 14c2.400.8 3.800 2.900 4 6"/>',
	journal='<path d="M5 4.500A2 2 0 0 1 7 3h12v15H7a2 2 0 0 0-2 1.500z"/><path d="M5 19.500A1.700 1.700 0 0 0 7 21h12v-3M9 7.500h6M9 11h4"/>',
	# the top right corner
	inside='<path d="M5 21V4.500L14 3v18M3 21h18M14 6h5v15"/><path d="M11 12h.01" stroke-width="2.600"/>',
	home='<path d="M3.500 11.500 12 4l8.500 7.500M6 9.800V20h12V9.800M10 20v-6h4v6"/>',
	network='<circle cx="12" cy="12" r="3" fill="#fff"/><circle cx="4.500" cy="6" r="2"/><circle cx="19.500" cy="6" r="2"/><circle cx="4.500" cy="18" r="2"/><circle cx="19.500" cy="18" r="2"/><path d="M6 7.200l3.500 2.800M18 7.200 14.500 10M6 16.800 9.500 14M18 16.800 14.500 14"/>',
	system='<circle cx="12" cy="12" r="3" fill="#fff"/><circle cx="12" cy="12" r="9"/><circle cx="18.500" cy="5.800" r="1.700" fill="#fff"/><path d="M12 5.700a6.300 6.300 0 0 0-6.300 6.300"/>',
	galaxy='<path d="M12 12c0-2 3-2.500 4.200-.6 1.600 2.600-.7 6.100-4.200 6.100-4.800 0-7.500-4-6.500-8.200M12 12c0 2-3 2.500-4.200.6C6.200 10 8.500 6.500 12 6.500c4.800 0 7.500 4 6.500 8.200"/><circle cx="12" cy="12" r="1.200" fill="#fff"/>',
	pause='<path d="M8.500 5v14M15.500 5v14" stroke-width="3.600"/>',
	play='<path d="M7.500 4.500v15l12-7.500z" fill="#fff"/>',
	fast='<path d="M3.500 5.500v13l8-6.500zM12.500 5.500v13l8-6.500z" fill="#fff"/>',
	menu='<path d="M4 6.500h16M4 12h16M4 17.500h16" stroke-width="2.300"/>',
	photo='<path d="M3 8h4.500L9 5.500h6L16.500 8H21v11.500H3z"/><circle cx="12" cy="13.300" r="3.600"/>',
	close='<path d="M6 6l12 12M18 6 6 18" stroke-width="2.300"/>',
	# facts and figures
	clock='<circle cx="12" cy="12" r="8.500"/><path d="M12 7v5l3.500 2.500"/>',
	heart='<path d="M12 20C5 15 3 11.500 3.500 8.300 4.200 4.500 9.500 3.500 12 7.500c2.500-4 7.800-3 8.500.8.500 3.200-1.500 6.700-8.500 11.700z"/>',
	shield='<path d="M12 3l7.500 2.500V12c0 4.500-3 7.500-7.500 9-4.500-1.500-7.500-4.500-7.500-9V5.500z"/>',
	mood='<circle cx="12" cy="12" r="8.500"/><path d="M8.500 14c1.800 2.600 5.200 2.600 7 0M9 9.500h.01M15 9.500h.01" stroke-width="2.200"/>',
	sword='<path d="M4 20l3-3M5 15l4 4M7.500 16.500 19.500 4.500V3h-1.500L6 15"/><path d="M20 20l-3-3M19 15l-4 4M14.500 14.500l2 2M10 10 4.500 4.500"/>',
	speed='<path d="M4 17a9 9 0 1 1 16 0"/><path d="M12 14l4-5"/><circle cx="12" cy="14.500" r="1.500" fill="#fff"/>',
	range='<circle cx="12" cy="12" r="7.500"/><circle cx="12" cy="12" r="2.500"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
	berth='<circle cx="12" cy="5" r="2.200"/><path d="M12 7.200V21M7 10.500h10M4 14c.5 4.500 3.500 7 8 7s7.500-2.500 8-7"/>',
	up='<path d="M12 20V5M5.500 11.500 12 5l6.500 6.500" stroke-width="2.300"/>',
	road='<path d="M7 21 10 3h4l3 18"/><path d="M12 6v2M12 11v2.500M12 17v3"/>',
	star='<path d="M12 3l2.700 5.800 6.300.8-4.600 4.300 1.200 6.300L12 17.100l-5.600 3.100 1.200-6.300L3 9.600l6.300-.8z" fill="#fff"/>',
	lock='<rect x="5" y="10.500" width="14" height="10" rx="1.500"/><path d="M8 10.500V8a4 4 0 0 1 8 0v2.500M12 14.500v2.500"/>',
	check='<path d="M4.500 12.500l5 5L19.500 7" stroke-width="2.800"/>',
	eye='<path d="M2 12c3-5 6.500-7 10-7s7 2 10 7c-3 5-6.500 7-10 7s-7-2-10-7z"/><circle cx="12" cy="12" r="3"/>',
	tools='<path d="M14.500 6.500a4.500 4.500 0 0 1 5.700-3.200L17.500 6l.5 2 2 .5 2.700-2.700a4.500 4.500 0 0 1-6 5.700L8 20.200A2.500 2.500 0 0 1 4.300 16.500l8.700-8.700"/>',
	gate='<circle cx="12" cy="12" r="8.500"/><circle cx="12" cy="12" r="5"/><path d="M12 3.500V7M12 17v3.500M3.500 12H7M17 12h3.500"/>',
	warn='<path d="M12 3.500 22 20H2z"/><path d="M12 9.500V14M12 17h.01" stroke-width="2.300"/>',
	letter='<path d="M3 6h18v13H3z"/><path d="M3 7l9 7 9-7"/>',
	gift='<path d="M4 11h16v10H4zM3 7h18v4H3zM12 7v14"/><path d="M12 7C9 7 7 6 7.500 4.200 8.200 2.500 11 3.500 12 7c1-3.500 3.800-4.500 4.500-2.800C17 6 15 7 12 7z"/>',
	mech='<rect x="7" y="7.500" width="10" height="7" rx="1.500"/><path d="M10 11h.01M14 11h.01" stroke-width="2.400"/><path d="M12 7.500V4M7 10H3.500v5M17 10h3.500v5M9.500 14.500V21M14.500 14.500V21M8 21h3M13 21h3"/>',
	wreck='<path d="M3 15l6-2 2-5 4 1 1 4 5 1-3 5H7z"/><path d="M9 13l3 2 4-2M12 4l1 2M17 5l-1 2"/>'}
static var made={}
static func tex(k):
	if not made.has(k):
		made[k]=null
		if I.has(k):
			var im=Image.new()
			if im.load_svg_from_string(S%I[k],.75)==OK:
				im.generate_mipmaps()
				made[k]=ImageTexture.create_from_image(im)
	return made[k]
static func pic(k):
	# a photograph of the real thing, taken in the game by _tools/pics.sh
	if not made.has("p_"+k):
		var p="res://icons/pic/%s.jpg"%k
		made["p_"+k]=load(p) if ResourceLoader.exists(p) else null
	return made["p_"+k]
