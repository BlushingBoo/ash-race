# Ash Race

Ash Race is an unofficial mod for **Idols of Ash** 1.41. It adds lobbies where climbers race down a shaft generated from a shared seed. The host picks the difficulty, and every player gets the same layout.

This repository contains only the mod. It does not include Idols of Ash. You need your own copy of the game.

## What the mod adds

- **Ash Race** on the main menu
- Steam lobbies with a 5-letter code, using the Steam networking already shipped with the Steam build
- Direct lobbies on port `24567`, for the same network or a forwarded port
- A solo practice race
- Three difficulties:
  - **Ash**: about 2500 m, Normal balance, 2 centipedes (500 m, 1500 m)
  - **Nightmare**: about 4000 m, Nightmare balance, 4 centipedes (500 m, 1500 m, 2500 m, 3500 m), fewer checkpoints
  - **Cinder**: about 6000 m, Unleashed balance, 6 centipedes (500 m, 1500 m, 2500 m, 3500 m, 4500 m, 5500 m), half as many checkpoints per distance
- **Free-For-All** and **Teams** racing modes, with lobby role selection (**Climber** / **Spectator**), team selection (**Ember** / **Ash**), and optional **Lives** limit (`0` = unlimited, `1–99` = out-of-lives elimination ranked by active checkpoint depth, tiebroken by survival time)
- Live depth-based placements, a **Hold-Tab** scorecard with active **Checkpoint** depth, team scores & spectator count, top-center finisher/elimination announcements, and FPS free-cam **Spectate** mode (via lobby role, pause-menu **Surrender**, or post-finish/elimination **Spectate**) with through-terrain climber nameplates
- Other climbers appear as named figures. Each player still runs the descent locally, so one person's fall does not move anyone else.
- Falling or dying returns you to the last ledge you stood on and respawns health pickups. The clock keeps running.

The generated shaft is built by the mod. It is separate from the authored campaign maps. Each race is a closed cavern: the outer wall is a ring of long faces, and the descent inside is built from larger structures that stay attached to that wall.

## Install

1. Start Idols of Ash once, then quit, so the game creates its user folder.
2. Copy `install.bat`, `override.cfg`, and the `ash_race` folder into the game folder, next to `idols_of_ash.exe`. The `ash_race` folder has to be there when the installer runs. It contains five scripts: `race_main.gd`, `race_gen.gd`, `race_world.gd`, `race_net.gd`, and `race_ui.gd`. `install.bat` and `override.cfg` alone are not enough.
3. Run `install.bat`. It copies the scripts into the Idols of Ash user folder. The Steam folder itself only needs `override.cfg` after that.
4. Start the game. A short **Ash Race loaded** line should appear. Open **ASH RACE** from the main menu.

The installer copies the scripts to:

```text
%APPDATA%\Godot\app_userdata\Idols of Ash\ash_race\
```

and places `override.cfg` next to the executable. If you already have an `override.cfg` from another mod, the installer adds the Ash Race autoload to that file.

To remove the mod, delete `override.cfg`. You can also delete the `ash_race` user folder.

## Play

Ash Race is available as soon as the mod loads. It is not unlocked by finishing the campaign, and it does not use cloud saves. The game keeps campaign progress in local files under the Idols of Ash user folder.

If the mod loaded, a short **Ash Race loaded** line appears at the top left. Open **ASH RACE** from the main menu. During a race, pause and choose **BACK TO MAIN MENU**. Ash Race stays on the menu afterward.

**Practice:** open Ash Race, choose **Change difficulty** until the difficulty you want is shown, then **Practice this difficulty**.

**Steam lobby:**

1. The host chooses **Host Steam lobby** and either shares the 5-letter code or invites friends directly through Steam (**Invite Steam friends** or Steam's **Invite to Game** / **Join Game** context menu).
2. Other players join via **Join Steam lobby** with the 5-letter code or by accepting a Steam invite.
3. The host can reroll the seed, change the difficulty, switch Free-For-All / Teams, or set a Lives limit.
4. The host chooses **Start race**. After a race, players can click **Return to lobby** (from the results screen or pause menu) to stay in the same lobby for another round.

**Direct lobby:**

1. The host chooses **Host direct lobby**. The lobby listens on port `24567`.
2. Other players choose **Join direct lobby** and enter the host's IP address.
3. The host starts the race.

Steam must be running for Steam lobbies. If Steam is unavailable, use a direct lobby.

## Notes

- Built against the Steam Windows build of Idols of Ash **1.41**, Godot 4.6.3.
- A game update can rename scenes or scripts and break the menu hook or the race scene.
- The mod writes `ash_race.log` in the `ash_race` user folder.
- Unofficial, and not affiliated with Leafy Games.
