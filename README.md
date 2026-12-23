# Ash Race

Ash Race is an unofficial multiplayer descent mod for **Idols of Ash** 1.41. It adds lobbies where climbers race down a procedurally generated shaft from a shared seed. The host chooses the **Difficulty** and **Length**, and every player gets the same layout.

> This repository contains only the mod. It does not include Idols of Ash—you need your own copy of the game.

## Download (v1.1.3)

Grab either option from the [Releases page](https://github.com/BlushingBoo/ash-race/releases/latest):

- **[AshRace-v1.1.3-Setup.exe](https://github.com/BlushingBoo/ash-race/releases/latest/download/AshRace-v1.1.3-Setup.exe)** — *(Windows, recommended)* Auto-detects your Steam `IdolsOfAsh` folder, installs the mod scripts, configures `override.cfg` safely (preserving other mods), and adds an uninstaller in Windows Apps.
- **[AshRace-v1.1.3.zip](https://github.com/BlushingBoo/ash-race/releases/latest/download/AshRace-v1.1.3.zip)** — *(Windows, portable)* Extract and run `install.bat`. It auto-detects your Steam `IdolsOfAsh` folder (or place the extracted files next to `idols_of_ash.exe` and run `install.bat`).
- **[AshRace-v1.1.3-linux.tar.gz](https://github.com/BlushingBoo/ash-race/releases/latest/download/AshRace-v1.1.3-linux.tar.gz)** — *(Linux / Steam Deck)* Extract and run `bash install.sh`. Auto-detects Steam / Flatpak / Proton prefix (and native Linux builds).

## What the mod adds

- **Ash Race** on the main menu
- Steam lobbies with a 5-letter code or direct Steam invites, using the Steam networking shipped with the Steam build
- Direct lobbies on port `24567`, for LAN or a forwarded port
- A solo practice race
- Independent **Difficulty** and **Length** settings:
  - **Difficulty** (controls balance, checkpoint spacing, and finish lighting):
    - **Ash**: Normal balance, checkpoints every ~230 m
    - **Nightmare**: Nightmare balance, checkpoints every ~345 m (~33% fewer)
    - **Cinder**: Unleashed balance, checkpoints every ~460 m (50% fewer)
  - **Length** (controls shaft depth):
    - **2500m**, **4000m**, or **6000m** — all lengths spawn **2 centipedes** (`500 m` and `1500 m`): the second waits dormant until you drop within `1000 m`, and any centipede left more than `1000 m` above you leapfrogs `~750 m` below you onto the opposite wall (prioritizing out-of-line-of-sight spots) until you're within `1000 m` of the finish.
- Checkpoint bands are spaced evenly across the chosen shaft depth so the finish dais sits one full checkpoint interval below the final band.
- **Free-For-All**, **Teams**, and **Team Rush** racing modes, with lobby role selection (**Climber** / **Spectator**), team selection (**Ember** / **Ash**), and optional **Lives** limit (`0` = unlimited, `1–99` = out-of-lives elimination ranked by active checkpoint depth, tiebroken by survival time)
- **Climb of the Day / Week / Month** time trials with **Steam Leaderboards** (**Global**, **Friends**, and **Around Me**):
  - **Day**: 2500 m, **Ash** difficulty, unlimited lives
  - **Week**: 4000 m, **Nightmare** difficulty, unlimited lives (ISO-8601 week)
  - **Month**: 6000 m, **Cinder** difficulty, unlimited lives
  - Seeds are derived deterministically from the UTC date/week/month (stable across updates when level generation is unchanged), while Steam leaderboards include the mod's 8-character build hash so incompatible builds stay on separate boards.
  - Beating your personal best in solo **Quick Start**, **Free-For-All**, or regular **Teams** lobbies (when seed, difficulty, and length match) prompts you to confirm whether to upload your time to the leaderboard (**Team Rush** races cannot submit times because checkpoints and lives are shared).
- **Full controller navigation** across the main menu (`CLIMB LEADERBOARDS` in the top right), Ash Race lobby menu, Leaderboards viewer (**LB/RB** switch tabs, **B** goes back), and results screen.
- Live depth-based placements, a **Hold-Tab** scorecard with active **Checkpoint** depth, team scores & spectator count, top-center finisher/elimination announcements, and FPS free-cam **Spectate** mode (via lobby role, pause-menu **Surrender**, or post-finish/elimination **Spectate**) with through-terrain climber nameplates
- **Zero-restart auto-updater**: On main menu startup, `race_loader.gd` checks GitHub Releases (`manifest.json`) and prompts to download, SHA-256-verify, and hot-swap new builds without restarting the game (with a **LATER** option to stay on a specific build).
- **Build checksum & lobby version check**: Displays the 8-character build hash on the main menu and rejects mismatched clients when joining a lobby.
- **Other climbers** appear as named figures. Each player runs the descent locally, so one person's fall does not move anyone else.
- Falling or dying returns you to your last checkpoint and respawns health pickups. The clock keeps running.

## Install

### Option 1: Windows Installer (recommended)
1. Start **Idols of Ash** once, then quit, so the game creates its user folder.
2. Run `AshRace-v1.1.3-Setup.exe`.
3. Confirm your `IdolsOfAsh` folder (auto-detected from Steam) and click **Install**.
4. Start **Idols of Ash** and open **ASH RACE** from the main menu.

*(Note: because the installer is unsigned, Windows SmartScreen may show a "Windows protected your PC" prompt—click **More info → Run anyway**.)*

### Option 2: Portable ZIP (`install.bat`)
1. Start **Idols of Ash** once, then quit, so the game creates its user folder.
2. Extract `AshRace-v1.1.3.zip`.
3. Run `install.bat`. It will automatically locate your Steam `IdolsOfAsh` folder. If Steam isn't detected, copy `install.bat`, `override.cfg`, and the `ash_race` folder next to `idols_of_ash.exe` and run `install.bat` again.
4. Start **Idols of Ash** and open **ASH RACE** from the main menu.

### Option 3: Linux / Steam Deck (`install.sh`)

> **Important (Linux / Steam Deck):**
> - **Switch Steam to the Windows build via Proton first:** *Idols of Ash* ships a default native Linux build, which `install.sh` currently does **not** auto-detect if Steam is using the Linux runtime. In Steam, open the game's **Properties → Compatibility**, check **Force the use of a specific Steam Play compatibility tool**, and select **Proton**. Let Steam redownload the Windows build, then launch it **once** (and quit) so the Proton prefix is created.
> - **MicroSD card + internal storage (`compatdata`):** On Steam Deck, if *Idols of Ash* is installed on a microSD card, Steam often stores its Proton `compatdata/<APPID>/` prefix on **internal storage** (`~/.local/share/Steam/steamapps/compatdata/<APPID>/`) instead of on the microSD card. Older versions of `install.sh` (including `v1.0.0`) assumed `compatdata` was on the same drive as the game and could create an unused folder on the microSD card. If the script doesn't place the files in the active prefix, copy the 6 `.gd` scripts manually into the real `compatdata/<APPID>/pfx/drive_c/users/steamuser/AppData/Roaming/Godot/app_userdata/Idols of Ash/ash_race/` folder on internal storage (while keeping `override.cfg` next to `idols_of_ash.exe`).

1. Switch **Idols of Ash** to **Proton** in Steam (see above), start it once, then quit, so the prefix and user folder are created.
2. Extract `AshRace-v1.1.3-linux.tar.gz` and run:
   ```bash
   bash install.sh
   ```
   *(On Steam Deck, switch to Desktop Mode and run it in Konsole.)*
3. Start **Idols of Ash** and open **ASH RACE** from the main menu.

The script searches standard Steam and Flatpak paths plus `libraryfolders.vdf`, detects the game's AppID from `appmanifest_*.acf`, locates the existing Proton prefix across all Steam libraries (`compatdata/<APPID>/pfx/drive_c/users/steamuser/AppData/Roaming/Godot/app_userdata/Idols of Ash/ash_race/`) — or `~/.local/share/godot/app_userdata/Idols of Ash/ash_race/` if a native build is used — and safely updates `override.cfg`.

The scripts (`race_loader.gd`, `race_main.gd`, `race_gen.gd`, `race_world.gd`, `race_net.gd`, `race_ui.gd`, and `race_blocks.gd`) are installed to:

```text
%APPDATA%\Godot\app_userdata\Idols of Ash\ash_race\
```

and `override.cfg` is placed or updated next to `idols_of_ash.exe`. If you already have an `override.cfg` from another mod, the Ash Race autoload line is added without removing your existing settings.

## Uninstall

- **If installed via Setup EXE:** Uninstall **Ash Race** from Windows **Installed apps** (removes the scripts and cleans up `override.cfg`).
- **If installed via ZIP:** Delete `override.cfg` next to `idols_of_ash.exe` (or remove just the `AshRace=` line if you share it with another mod), and optionally delete `%APPDATA%\Godot\app_userdata\Idols of Ash\ash_race\`.
- **If installed via Linux `install.sh`:** Run `bash install.sh --uninstall`.

## Play

Ash Race is available as soon as the mod loads—it does not require finishing the campaign and does not touch cloud saves.

- **Solo:** Open **ASH RACE** from the main menu, pick **Difficulty**, **Length**, **Mode**, **Lives**, and an optional **Seed**, then click **START**.
- **Climb of the Day / Week / Month:** Click **CLIMB LEADERBOARDS** in the top right of the main menu to browse **Global**, **Friends**, or **Around Me** times and hit **QUICK START** for a pure time trial—or pick **DAY** / **WEEK** / **MONTH** inside the Ash Race setup menu to load that seed, difficulty, and length into your lobby.
- **Steam lobby:** Click **HOST** next to **Steam**, then share the 5-letter code or invite friends through Steam.
- **Direct lobby:** Click **HOST** next to **Direct** (port `24567`). Other players enter the host's IP address and click **JOIN**.
- After a race, players can click **Return to lobby** (from the results screen or pause menu) to stay in the same lobby for another round.

Steam must be running for Steam lobbies. If Steam is unavailable, use a direct lobby.

## Notes

- Built against the Steam Windows build of **Idols of Ash 1.41**, **Godot 4.6.3**.
- A game update can rename scenes or scripts and break the menu hook or the race scene.
- The mod writes `ash_race.log` in `%APPDATA%\Godot\app_userdata\Idols of Ash\ash_race\`.
- Unofficial, and not affiliated with Leafy Games.
