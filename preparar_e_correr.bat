@echo off
setlocal
cd /d "%~dp0"
set LOG=%~dp0log_preparacao.txt
echo ==== SubTrack %date% %time% ==== > "%LOG%"

rem Procurar o Flutter no PATH ou em pastas habituais
where flutter >nul 2>nul
if errorlevel 1 (
  for %%D in ("C:\flutter" "C:\src\flutter" "C:\dev\flutter" "%USERPROFILE%\flutter" "%USERPROFILE%\dev\flutter" "%USERPROFILE%\Documents\flutter" "%USERPROFILE%\development\flutter" "%LOCALAPPDATA%\flutter" "%USERPROFILE%\AppData\Roaming\flutter" "C:\Program Files\flutter" "D:\flutter" "E:\flutter") do (
    if exist "%%~D\bin\flutter.bat" set "PATH=%%~D\bin;%PATH%"
  )
)
where flutter >> "%LOG%" 2>&1
if errorlevel 1 (
  echo FLUTTER_NAO_ENCONTRADO >> "%LOG%"
  echo O Flutter nao foi encontrado. Feche esta janela.
  pause
  exit /b 1
)

echo A preparar o projeto... (o registo fica em log_preparacao.txt)
echo ==== flutter --version ==== >> "%LOG%"
call flutter --version >> "%LOG%" 2>&1
echo ==== flutter create ==== >> "%LOG%"
call flutter create . --project-name subtrack --org pt.ispgaya --platforms=android,windows,web >> "%LOG%" 2>&1
echo ==== flutter pub get ==== >> "%LOG%"
call flutter pub get >> "%LOG%" 2>&1
echo ==== flutter analyze ==== >> "%LOG%"
call flutter analyze >> "%LOG%" 2>&1
echo ==== flutter test ==== >> "%LOG%"
call flutter test >> "%LOG%" 2>&1
echo ==== flutter devices ==== >> "%LOG%"
call flutter devices >> "%LOG%" 2>&1
echo ==== FIM_PREPARACAO ==== >> "%LOG%"

echo.
echo A abrir a app no Chrome...
call flutter run -d chrome
pause
