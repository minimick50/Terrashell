#!/bin/bash
# publish.sh [windows|linux]    put the packed game on GitHub, replacing whatever version was there. both, if you don't say. run pack.sh first
# GitHub takes no file over 100 MB, so the program goes up in pieces and a small starter joins them on the player's computer, once.
# each branch has no history to speak of: every version replaces the last, so old downloads don't pile up. the links never change:
#   https://github.com/minimick50/Terrashell/archive/refs/heads/play.zip          PLAY.bat
#   https://github.com/minimick50/Terrashell/archive/refs/heads/play-linux.zip    Terrashell.x86_64
# the owner's page of games finds both by itself: a branch with "play" in its name, and in it a .bat that starts with PLAY, or a file that ends in .x86_64
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; set -e
V="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$GAME/project.godot")"; U="$(git -C "$REPO" remote get-url origin)"
T="${TRAILER:+$'\n\n'$TRAILER}"; ALL="${1:-windows linux}"
declare -A PROGRAM=([windows]=Terrashell.exe [linux]=terrashell) BRANCH=([windows]=play [linux]=play-linux) START=([windows]=PLAY.bat [linux]=Terrashell.x86_64)
for S in $ALL; do B="$BUILD/$S/Terrashell"
  [ -s "$B/${PROGRAM[$S]}" ] && grep -q "version $V[: ]" "$B/README.txt" || { echo "Run pack.sh first: there's no $S build of $V."; exit 1; }; done
D="$(mktemp -d "$TS_OUT/play.XXXX")"; trap 'rm -rf "$D"' EXIT
starter_windows(){ cat > PLAY.bat <<E
@echo off
cd /d "%~dp0"
if exist Terrashell.exe goto play
if not exist game.part1 goto missing
echo Putting Terrashell together. This happens once and takes about a minute...
copy /b $(echo $P | tr ' ' '+') joining.tmp >nul
if errorlevel 1 goto bad
certutil -hashfile joining.tmp SHA256 | findstr /i "$H" >nul
if errorlevel 1 goto bad
ren joining.tmp Terrashell.exe
del $P
:play
start "" Terrashell.exe
exit /b
:missing
echo Unzip the whole download first, then run PLAY.bat from the unzipped folder.
pause
exit /b
:bad
if exist joining.tmp del joining.tmp
echo The download looks damaged, or the disk is full. Please download it again.
pause
E
sed -i 's/$/\r/' PLAY.bat; }
starter_linux(){ cat > Terrashell.x86_64 <<E
#!/bin/sh
# starts Terrashell. the first time, it joins the pieces the game was downloaded in
cd "\$(dirname "\$(readlink -f "\$0")")" || exit 1
tell(){
	# somebody who double-clicked it has no terminal to read
	echo "\$1" >&2
	if [ ! -t 2 ]; then
		if command -v zenity >/dev/null 2>&1; then zenity --error --title=Terrashell --text="\$1"
		elif command -v kdialog >/dev/null 2>&1; then kdialog --title Terrashell --error "\$1"
		elif command -v notify-send >/dev/null 2>&1; then notify-send Terrashell "\$1"; fi
	fi
	exit 1
}
if [ ! -s terrashell ]; then
	[ -s game.part1 ] || tell "Unzip the whole download first, then run Terrashell.x86_64 from the unzipped folder."
	echo "Putting Terrashell together. This happens once and takes a few seconds..."
	cat $P > joining.tmp || { rm -f joining.tmp; tell "There isn't room on the disk to put the game together. It needs about 300 MB more."; }
	if command -v sha256sum >/dev/null 2>&1 && [ "\$(sha256sum joining.tmp | cut -d' ' -f1)" != "$H" ]; then
		rm -f joining.tmp
		tell "The download looks damaged. Please download it again."
	fi
	mv joining.tmp terrashell && rm -f $P
fi
chmod +x terrashell 2>/dev/null
exec ./terrashell "\$@"
E
chmod +x Terrashell.x86_64
"$PY" - <<'E'
# the first page of the guide says how to start it on Windows
s=open('README.txt',encoding='utf-8').read()
a=s.index("Extract the zip"); b=s.index("\n\n",a)
s=s[:a]+"""This is the Linux version, for 64-bit PCs with a graphics card that can do Vulkan.
Unzip it, open the folder and run Terrashell.x86_64. The first time, it puts the game together, which takes a few seconds.
If double-clicking does nothing: right click it > Properties > allow it to run as a program. Or open a terminal in the folder and type
  sh Terrashell.x86_64

ON A STEAM DECK
1. Hold the power button, choose Switch to Desktop, and download the zip there.
2. Right click it > Extract. In the folder that makes, right click Terrashell.x86_64 > Add to Steam.
3. Go back to Gaming Mode. It's in your Library, under Non-Steam.
The buttons, sticks and triggers all work as they are. For a mouse as well, choose the controller layout called Gamepad With Mouse Trackpad.
If it runs slowly, Menu, Settings, Graphics: Fast. The words are larger there to begin with, and Text size changes them."""+s[b:]
open('README.txt','w',encoding='utf-8').write(s)
E
}
for S in $ALL; do
  B="$BUILD/$S/Terrashell"; N="${BRANCH[$S]}"; G="${START[$S]}"; mkdir -p "$D/$S/up" "$D/$S/down"; cd "$D/$S/up"
  cp -r "$B/portraits" "$B/README.txt" .; split -b 95M -d -a 1 --numeric-suffixes=1 "$B/${PROGRAM[$S]}" game.part
  H=$(sha256sum "$B/${PROGRAM[$S]}" | cut -d' ' -f1); P=$(echo $(ls game.part?)); starter_$S
  printf '* -text\n.gitattributes export-ignore\n' > .gitattributes
  git init -q -b "$N" .; git config user.name Claude; git config user.email noreply@anthropic.com; git remote add origin "$U"; git config http.postBuffer 1048576000
  git add .gitattributes "$G" README.txt portraits; git commit -qm "Terrashell version $V for ${S^}, ready to play$T"; git push -q --force origin "$N"
  # a piece at a time: one push of everything is more than some connections allow
  for p in $P; do git add $p; git commit -qm "Terrashell version $V, $p$T"; git push -q origin "$N"; done
  cd "$D/$S/down"; curl -sSL -o p.zip "${U%.git}/archive/refs/heads/$N.zip"; unzip -q p.zip -d x
  K=$(cat x/*/game.part? | sha256sum | cut -d' ' -f1); ls -la p.zip | awk '{print "download",$5/1e6,"MB"}'
  [ "$K" = "$H" ] || { echo "THE $S DOWNLOAD DOESN'T MATCH"; exit 1; }
  if [ "$S" = linux ]; then [ -x "$(echo x/*/$G)" ] || { echo "THE LINUX STARTER CAN'T BE RUN"; exit 1; }; fi
  echo "published $V for $S and downloaded it back: the same, $H"
done
