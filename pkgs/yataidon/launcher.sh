#!/usr/bin/env bash
set -euo pipefail

STORE="@out@/share/yataidon"
GAMEDIR="${YATAIDON_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/yataidon}"

mkdir -p "$GAMEDIR/Songs"

if [ -d "$STORE/Songs" ]; then
  for d in "$STORE/Songs"/*; do
    [ -d "$d" ] || continue
    name=$(basename "$d")
    [ -e "$GAMEDIR/Songs/$name" ] && continue
    cp -r --no-preserve=mode "$d" "$GAMEDIR/Songs/$name"
  done
fi

rm -rf "$GAMEDIR/shader"
ln -s "$STORE/shader" "$GAMEDIR/shader"

# skins are no longer bundled; the game downloads them into a writable Skins dir.
# drop the read-only store symlink left by older versions of this package.
if [ -L "$GAMEDIR/Skins" ]; then
  rm "$GAMEDIR/Skins"
fi

# pull the most up to date binary from the store
install -m 755 "$STORE/YataiDON" "$GAMEDIR/YataiDON"

# updates come from nix; the in-game updater would swap in an unpatched binary
if [ ! -f "$GAMEDIR/config.toml" ]; then
  printf '[general]\nauto_update = false\n' > "$GAMEDIR/config.toml"
else
  sed -i 's/^auto_update = true$/auto_update = false/' "$GAMEDIR/config.toml"
fi

# prefer wayland video driver
if [ -z "${SDL_VIDEODRIVER:-}" ] && [ -n "${WAYLAND_DISPLAY:-}" ]; then
    export SDL_VIDEODRIVER=wayland
fi

cd "$GAMEDIR"
exec ./YataiDON "$@"
