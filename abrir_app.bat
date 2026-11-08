@echo off
cd /d "%~dp0"
set "PATH=C:\flutter\bin;%PATH%"
echo A abrir o SubTrack no Chrome... (nao feche esta janela enquanto usa a app)
call flutter run -d chrome
pause
