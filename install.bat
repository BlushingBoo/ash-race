@echo off
setlocal
set "GAME=%~dp0"
if not exist "%GAME%idols_of_ash.exe" (
  echo Copy install.bat, override.cfg, and the ash_race folder into the Idols of Ash game folder,
  echo next to idols_of_ash.exe, then run install.bat again.
  pause
  exit /b 1
)

if not exist "%GAME%ash_race\race_main.gd" (
  echo The ash_race folder is missing from this game folder.
  echo Copy the whole ash_race folder here, next to idols_of_ash.exe, then run install.bat again.
  echo That folder must contain race_main.gd, race_gen.gd, race_world.gd, race_net.gd, and race_ui.gd.
  pause
  exit /b 1
)

set "DEST=%APPDATA%\Godot\app_userdata\Idols of Ash\ash_race"
mkdir "%DEST%" >nul 2>&1
xcopy /E /I /Y "%GAME%ash_race" "%DEST%" >nul
if not exist "%DEST%\race_main.gd" (
  echo Could not copy the Ash Race scripts to:
  echo %DEST%
  pause
  exit /b 1
)

if exist "%GAME%override.cfg" (
  findstr /C:"AshRace=" "%GAME%override.cfg" >nul
  if errorlevel 1 (
    echo.>>"%GAME%override.cfg"
    echo [autoload]>>"%GAME%override.cfg"
    echo AshRace="*user://ash_race/race_main.gd">>"%GAME%override.cfg"
    echo Added AshRace to the existing override.cfg.
  ) else (
    echo override.cfg already loads Ash Race.
  )
) else (
  copy /Y "%~dp0override.cfg" "%GAME%override.cfg" >nul
  echo Installed override.cfg.
)

echo.
echo Ash Race scripts are installed in:
echo %DEST%
echo Start Idols of Ash. A short "Ash Race loaded" line should appear.
echo Open ASH RACE from the main menu or the pause menu.
pause
endlocal
