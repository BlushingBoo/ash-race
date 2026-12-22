#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOLOAD_ENTRY='AshRace="*user://ash_race/race_loader.gd"'
MODE="install"

if [[ "${1:-}" == "--uninstall" ]]; then
  MODE="uninstall"
elif [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  echo "Usage: bash install.sh [--uninstall]"
  exit 0
fi

find_steam_roots() {
  local -a candidates=(
    "$HOME/.local/share/Steam"
    "$HOME/.steam/steam"
    "$HOME/.steam/root"
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
  )
  local -a seen=()
  local root vdf path real

  for root in "${candidates[@]}"; do
    [[ -d "$root" ]] || continue
    real="$(readlink -f "$root" 2>/dev/null || echo "$root")"
    if [[ " ${seen[*]-} " != *" $real "* ]]; then
      seen+=("$real")
      echo "$real"
    fi

    vdf="$real/steamapps/libraryfolders.vdf"
    if [[ -f "$vdf" ]]; then
      while IFS= read -r path; do
        [[ -d "$path" ]] || continue
        real="$(readlink -f "$path" 2>/dev/null || echo "$path")"
        if [[ " ${seen[*]-} " != *" $real "* ]]; then
          seen+=("$real")
          echo "$real"
        fi
      done < <(grep -oE '"path"[[:space:]]+"[^"]+"' "$vdf" | sed -E 's/"path"[[:space:]]+"([^"]+)"/\1/; s|\\\\|\\|g')
    fi
  done
}

find_game_dir() {
  if [[ -f "$SCRIPT_DIR/idols_of_ash.exe" || -f "$SCRIPT_DIR/idols_of_ash.x86_64" ]]; then
    echo "$SCRIPT_DIR"
    return 0
  fi

  local root cand
  while IFS= read -r root; do
    cand="$root/steamapps/common/IdolsOfAsh"
    if [[ -f "$cand/idols_of_ash.exe" || -f "$cand/idols_of_ash.x86_64" ]]; then
      echo "$cand"
      return 0
    fi
  done < <(find_steam_roots)

  return 1
}

find_proton_dest() {
  local game_dir="$1"
  local steamapps
  steamapps="$(cd "$game_dir/../.." && pwd)"
  [[ -d "$steamapps" ]] || return 1

  local manifest appid=""
  for manifest in "$steamapps"/appmanifest_*.acf; do
    [[ -f "$manifest" ]] || continue
    if grep -qiE '"installdir"[[:space:]]+"IdolsOfAsh"' "$manifest"; then
      appid="$(grep -oE '"appid"[[:space:]]+"[0-9]+"' "$manifest" | head -n1 | grep -oE '[0-9]+')"
      [[ -n "$appid" ]] && break
    fi
  done
  [[ -n "$appid" ]] || return 1

  local sub="compatdata/$appid/pfx/drive_c/users/steamuser/AppData/Roaming/Godot/app_userdata/Idols of Ash/ash_race"
  # Check the game's own library first, then all other Steam roots (e.g. Steam Deck microSD game + internal compatdata).
  if [[ -d "$steamapps/compatdata/$appid/pfx" ]]; then
    echo "$steamapps/$sub"
    return 0
  fi

  local root
  while IFS= read -r root; do
    if [[ -d "$root/steamapps/compatdata/$appid/pfx" ]]; then
      echo "$root/steamapps/$sub"
      return 0
    fi
  done < <(find_steam_roots)

  return 1
}

merge_override_cfg() {
  local cfg="$1"
  local src="$2"
  if [[ ! -f "$cfg" ]]; then
    cp "$src" "$cfg"
    echo "Installed override.cfg to:"
    echo "  $cfg"
    return 0
  fi

  if grep -qi '^AshRace=' "$cfg"; then
    local tmp
    tmp="$(mktemp)"
    awk -v entry="$AUTOLOAD_ENTRY" '
      tolower($0) ~ /^ashrace=/ { print entry; next }
      { print }
    ' "$cfg" > "$tmp"
    mv "$tmp" "$cfg"
    echo "Updated AshRace entry in override.cfg:"
    echo "  $cfg"
    return 0
  fi

  if grep -qi '^\[autoload\]' "$cfg"; then
    local tmp
    tmp="$(mktemp)"
    awk -v entry="$AUTOLOAD_ENTRY" '
      BEGIN { done = 0 }
      { print }
      !done && tolower($0) ~ /^\[autoload\][[:space:]]*\r?$/ {
        print entry
        done = 1
      }
    ' "$cfg" > "$tmp"
    mv "$tmp" "$cfg"
  else
    printf '\n[autoload]\n%s\n' "$AUTOLOAD_ENTRY" >> "$cfg"
  fi
  echo "Added AshRace to existing override.cfg:"
  echo "  $cfg"
}

remove_from_override_cfg() {
  local cfg="$1"
  [[ -f "$cfg" ]] || return 0

  local tmp has_other
  tmp="$(mktemp)"
  grep -viE '^[[:space:]]*AshRace=' "$cfg" > "$tmp" || true
  has_other="$(grep -vE '^[[:space:]]*($|;|\[autoload\])' "$tmp" || true)"

  if [[ -n "$has_other" ]]; then
    mv "$tmp" "$cfg"
    echo "Removed AshRace from override.cfg:"
    echo "  $cfg"
  else
    rm -f "$tmp" "$cfg"
    echo "Removed override.cfg:"
    echo "  $cfg"
  fi
}

GAME="$(find_game_dir || true)"
if [[ -z "$GAME" ]]; then
  echo "Could not find Idols of Ash automatically."
  echo "Copy install.sh, override.cfg, and the ash_race folder into your IdolsOfAsh game folder"
  echo "(next to idols_of_ash.exe or idols_of_ash.x86_64), then run: bash install.sh"
  exit 1
fi

if [[ -f "$GAME/idols_of_ash.exe" ]]; then
  DEST="$(find_proton_dest "$GAME" || true)"
  if [[ -z "$DEST" ]]; then
    echo "Found Idols of Ash (Proton) at: $GAME"
    echo "Could not find its Steam Proton prefix (appmanifest_*.acf / compatdata)."
    echo "Launch Idols of Ash once through Steam/Proton, then run install.sh again."
    exit 1
  fi
else
  DEST="${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/Idols of Ash/ash_race"
fi

if [[ "$MODE" == "uninstall" ]]; then
  remove_from_override_cfg "$GAME/override.cfg"
  if [[ -d "$DEST" ]]; then
    rm -rf "$DEST"
    echo "Removed scripts folder:"
    echo "  $DEST"
  fi
  echo "Ash Race uninstalled."
  exit 0
fi

for f in race_loader.gd race_main.gd race_gen.gd race_world.gd race_net.gd race_ui.gd race_blocks.gd; do
  if [[ ! -f "$SCRIPT_DIR/ash_race/$f" ]]; then
    echo "Missing $SCRIPT_DIR/ash_race/$f"
    echo "Extract the full archive and run install.sh again."
    exit 1
  fi
done

mkdir -p "$DEST"
cp -f "$SCRIPT_DIR"/ash_race/*.gd "$DEST/"
merge_override_cfg "$GAME/override.cfg" "$SCRIPT_DIR/override.cfg"

echo
echo "Ash Race scripts are installed in:"
echo "  $DEST"
echo "Game folder:"
echo "  $GAME"
echo "Start Idols of Ash and open ASH RACE from the main menu."
