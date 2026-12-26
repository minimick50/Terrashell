@echo off
cd /d "%~dp0"
if exist Terrashell.exe goto play
if not exist game.part1 goto missing
echo Putting Terrashell together. This happens once and takes about a minute...
copy /b game.part1+game.part2+game.part3+game.part4 joining.tmp >nul
if errorlevel 1 goto bad
certutil -hashfile joining.tmp SHA256 | findstr /i "3eda6b5780e6b6f62fcd0e098666d04129dc0f0f22d344b50bcb84d792828786" >nul
if errorlevel 1 goto bad
ren joining.tmp Terrashell.exe
del game.part1 game.part2 game.part3 game.part4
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
