@echo off
cd /d "%~dp0"
git rm -r -q --cached --ignore-unmatch .idea
git add .
git commit -m "Guncelleme %date%"
git push
echo.
git status -sb
pause
