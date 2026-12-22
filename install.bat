@echo off
setlocal EnableExtensions
set "SCRIPT_DIR=%~dp0"
set "GAME="

if exist "%SCRIPT_DIR%idols_of_ash.exe" (
  set "GAME=%SCRIPT_DIR%"
) else (
  for /f "usebackq delims=" %%G in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath; $libs = @(); if ($steam) { $libs += $steam; $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'; if (Test-Path $vdf) { foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '\"path\"\s+\"([^\"]+)\"')) { $libs += ($m.Groups[1].Value -replace '\\\\', '\') } } }; foreach ($lib in ($libs | Select-Object -Unique)) { $cand = Join-Path $lib 'steamapps\common\IdolsOfAsh'; if (Test-Path (Join-Path $cand 'idols_of_ash.exe')) { Write-Output ($cand + '\'); break } }"`) do set "GAME=%%G"
)

if not defined GAME (
  echo Could not find Idols of Ash automatically.
  echo Copy install.bat, override.cfg, and the ash_race folder into the Idols of Ash game folder,
  echo next to idols_of_ash.exe, then run install.bat again.
  pause
  exit /b 1
)

if not exist "%SCRIPT_DIR%ash_race\race_loader.gd" (
  echo The ash_race folder is missing next to install.bat.
  echo Extract the full zip archive and run install.bat again.
  echo That folder must contain: race_loader.gd, race_main.gd, race_gen.gd, race_world.gd, race_net.gd, race_ui.gd, and race_blocks.gd.
  pause
  exit /b 1
)

set "DEST=%APPDATA%\Godot\app_userdata\Idols of Ash\ash_race"
mkdir "%DEST%" >nul 2>&1
xcopy /E /I /Y "%SCRIPT_DIR%ash_race" "%DEST%" >nul
if not exist "%DEST%\race_loader.gd" (
  echo Could not copy the Ash Race scripts to:
  echo %DEST%
  pause
  exit /b 1
)

if exist "%GAME%override.cfg" (
  findstr /I /C:"AshRace=" "%GAME%override.cfg" >nul
  if errorlevel 1 (
    findstr /I /C:"[autoload]" "%GAME%override.cfg" >nul
    if errorlevel 1 (
      echo.>>"%GAME%override.cfg"
      echo [autoload]>>"%GAME%override.cfg"
      echo AshRace="*user://ash_race/race_loader.gd">>"%GAME%override.cfg"
    ) else (
      powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = '%GAME%override.cfg'; $txt = Get-Content $p -Raw; $txt = [regex]::Replace($txt, '(?im)^(\[autoload\]\s*\r?\n)', \"$1AshRace=`\"*user://ash_race/race_loader.gd`\"`r`n\", 1); Set-Content -Path $p -Value $txt -NoNewline -Encoding UTF8"
    )
    echo Added AshRace to the existing override.cfg.
  ) else (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = '%GAME%override.cfg'; $txt = Get-Content $p -Raw; $txt = [regex]::Replace($txt, '(?im)^AshRace=.*$', 'AshRace=\"*user://ash_race/race_loader.gd\"'); Set-Content -Path $p -Value $txt -NoNewline -Encoding UTF8"
    echo Updated AshRace entry in override.cfg.
  )
) else (
  copy /Y "%SCRIPT_DIR%override.cfg" "%GAME%override.cfg" >nul
  echo Installed override.cfg to:
  echo %GAME%override.cfg
)

echo.
echo Ash Race scripts are installed in:
echo %DEST%
echo Game folder:
echo %GAME%
echo Start Idols of Ash and open ASH RACE from the main menu.
pause
endlocal
