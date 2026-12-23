#!/usr/bin/env bash
# Install uyanArch: clone each component and run its own installer, in dependency order.
#
#   ./install.sh                     everything: extras, settings, hyprland, waybar, dashboard
#   ./install.sh waybar dashboard    only these (short names)
#   ./install.sh --dry-run           show what every installer would do, change nothing
#   ./install.sh --link              symlink instead of copy (git pull then updates the live config)
#   ./install.sh --enable            also enable the components' systemd user services
#
# Sources go to $UYANARCH_SRC (default ~/.local/share/uyanarch/src). Each component backs up
# whatever it replaces in ~/.config/uyanarch-backup/, and its ./uninstall.sh puts it back.
# Nothing here runs sudo: missing packages are listed with the command to install them.
set -euo pipefail

ORDER=(extras settings hyprland waybar dashboard)
src="${UYANARCH_SRC:-$HOME/.local/share/uyanarch/src}"
base="${UYANARCH_GIT:-https://github.com/hanzoolo}"   # e.g. git@github.com:hanzoolo for SSH

pass=() pick=()
for a in "$@"; do
  case "$a" in
    --dry-run|-n|--link|--enable) pass+=("$a") ;;
    -h|--help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "unknown option: $a" >&2; exit 2 ;;
    *) pick+=("$a") ;;
  esac
done
[ ${#pick[@]} -eq 0 ] && { pick=("${ORDER[@]}"); export UYANARCH_ALL=1; }
for p in "${pick[@]}"; do
  [[ " ${ORDER[*]} " == *" $p "* ]] || { echo "unknown component: $p (one of: ${ORDER[*]})" >&2; exit 2; }
done

command -v git >/dev/null || { echo "git is needed: sudo pacman -S git" >&2; exit 1; }
mkdir -p "$src"
for c in "${ORDER[@]}"; do
  [[ " ${pick[*]} " == *" $c "* ]] || continue
  repo="uyanArch-$c" dir="$src/uyanArch-$c"
  echo
  if [ -d "$dir/.git" ]; then
    git -C "$dir" pull --ff-only --quiet || echo "(could not update $repo; using what is there)"
  else
    git clone --quiet "$base/$repo.git" "$dir"
  fi
  bash "$dir/install.sh" ${pass[@]+"${pass[@]}"}
done

cat <<'EOF'

uyanArch is in place. Log in to Hyprland (`uwsm start hyprland` from a TTY), then:
  SUPER+/  every keybind      SUPER+I  settings      SUPER+D  dashboard
  SUPER+SHIFT+W  pick a look (15 themes)
To undo a component: ~/.local/share/uyanarch/src/uyanArch-<name>/uninstall.sh
EOF
