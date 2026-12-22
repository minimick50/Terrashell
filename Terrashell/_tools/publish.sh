#!/bin/bash
# publish.sh    put the packed Windows game on the branch "play", replacing whatever version was there. run pack.sh first
# GitHub takes no file over 100 MB, so the program goes up in pieces and PLAY.bat joins them on the player's computer, once.
# the branch has no history: each version replaces the last, so old downloads don't pile up. the link never changes:
#   https://github.com/minimick50/Terrashell/archive/refs/heads/play.zip
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; set -e
V="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$GAME/project.godot")"; B="$BUILD/windows/Terrashell"; U="$(git -C "$REPO" remote get-url origin)"
[ -s "$B/Terrashell.exe" ] && grep -q "version $V" "$B/README.txt" || { echo "Run pack.sh first: there's no build of $V."; exit 1; }
D="$(mktemp -d "$TS_OUT/play.XXXX")"; trap 'rm -rf "$D"' EXIT; mkdir "$D/up" "$D/down"; cd "$D/up"
cp -r "$B/portraits" "$B/README.txt" .; split -b 95M -d -a 1 --numeric-suffixes=1 "$B/Terrashell.exe" game.part
H=$(sha256sum "$B/Terrashell.exe" | cut -d' ' -f1); P=$(ls game.part?); J=$(echo $P | tr ' ' '+')
cat > PLAY.bat <<E
@echo off
cd /d "%~dp0"
if exist Terrashell.exe goto play
if not exist game.part1 goto missing
echo Putting Terrashell together. This happens once and takes about a minute...
copy /b $J joining.tmp >nul
if errorlevel 1 goto bad
certutil -hashfile joining.tmp SHA256 | findstr /i "$H" >nul
if errorlevel 1 goto bad
ren joining.tmp Terrashell.exe
del $(echo $P)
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
sed -i 's/$/\r/' PLAY.bat; printf '* -text\n.gitattributes export-ignore\n' > .gitattributes
git init -q -b play .; git config user.name Claude; git config user.email noreply@anthropic.com; git remote add origin "$U"; git config http.postBuffer 1048576000
T="${TRAILER:+$'\n\n'$TRAILER}"
git add .gitattributes PLAY.bat README.txt portraits; git commit -qm "Terrashell version $V for Windows, ready to play$T"; git push -q --force origin play
# a piece at a time: one push of everything is more than some connections allow
for p in $P; do git add $p; git commit -qm "Terrashell version $V, $p$T"; git push -q origin play; done
cd "$D/down"; curl -sSL -o p.zip "${U%.git}/archive/refs/heads/play.zip"; "$PY" -I -m zipfile -e p.zip x
G=$(cat x/*/game.part? | sha256sum | cut -d' ' -f1); ls -la p.zip | awk '{print "download",$5/1e6,"MB"}'
[ "$G" = "$H" ] && echo "published $V and downloaded it back: the same, $H" || { echo "THE DOWNLOAD DOESN'T MATCH"; exit 1; }
