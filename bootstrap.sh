#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

mode=${1:---help}
if [[ $# -gt 0 ]]; then shift; fi
if [[ $mode == --apply ]]; then exec python3 install.py "$@"; fi
if [[ $mode == --help ]]; then
    cat <<'EOF'
Usage: ./bootstrap.sh MODE [--profile desktop|thinkpad] [--dry-run]
  --packages   Full Arch upgrade and install shared and profile packages
  --aur        Full upgrade via paru and install shared and profile AUR packages
  --apply      Set up directories and apply dotfiles (see install.py --help)
  --services   Enable NetworkManager and the user audio units for future sessions
  --report     Compare the selected profile with the installed system
EOF
    exit
fi

profile=desktop
if [[ $mode == --thinkpad-packages ]]; then
    mode=--packages
    profile=thinkpad
fi
dry_run=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --profile)
            [[ $# -ge 2 ]] || { echo 'Missing profile name.' >&2; exit 2; }
            profile=$2
            shift
            ;;
        --dry-run) dry_run=true ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
case "$profile" in desktop|thinkpad) ;; *) echo 'Invalid profile.' >&2; exit 2 ;; esac
[[ $EUID -ne 0 ]] || { echo 'Run as the destination user.' >&2; exit 1; }

official=()
aur=()
if [[ $mode == --packages || $mode == --aur || $mode == --report ]]; then
    official_lists=(packages/{official,development}.txt "packages/$profile.txt")
    aur_lists=(packages/aur.txt)
    if [[ $profile == thinkpad ]]; then aur_lists+=(packages/thinkpad-aur.txt); fi
    official_names=$(sed -E '/^(#|[[:space:]]*$)/d' "${official_lists[@]}")
    aur_names=$(sed -E '/^(#|[[:space:]]*$)/d' "${aur_lists[@]}")
    mapfile -t official <<< "$official_names"
    mapfile -t aur <<< "$aur_names"
fi

run() {
    printf '%q ' "$@"
    printf '\n'
    if ! "$dry_run"; then "$@"; fi
}

case "$mode" in
    --packages) run sudo pacman -Syu --needed "${official[@]}" ;;
    --aur) run paru -Syu --needed "${aur[@]}" ;;
    --services)
        run sudo systemctl enable NetworkManager.service
        run systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service
        ;;
    --report)
        installed=$(pacman -Q)
        explicit=$(pacman -Qeq)
        export LC_ALL=C
        wanted=$(printf '%s\n' "${official[@]}" "${aur[@]}" | sort -u)
        printf 'Missing from %s profile:\n' "$profile"
        comm -23 <(printf '%s\n' "$wanted") <(awk '{print $1}' <<< "$installed" | sort)
        printf '\nInstalled explicit packages outside the profile (including base OS; kept):\n'
        comm -13 <(printf '%s\n' "$wanted") <(sort <<< "$explicit")
        printf '\nProfile package version differences (desktop capture -> local; informational):\n'
        awk 'FILENAME == ARGV[1] { wanted[$1]=1; next }
             FILENAME == ARGV[2] { if ($1 in wanted) captured[$1]=$2; next }
             ($1 in captured) && captured[$1] != $2 { print $1, captured[$1], "->", $2 }' \
            <(printf '%s\n' "$wanted") packages/inventory/pacman-all.txt <(printf '%s\n' "$installed")
        ;;
    *) echo "Unknown mode: $mode (see --help)" >&2; exit 2 ;;
esac
