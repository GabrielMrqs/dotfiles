#!/usr/bin/env bash
set -euo pipefail

case "${1:---check}" in
    --check|--install) mode=${1:---check} ;;
    *) echo "Usage: $0 [--check|--install]" >&2; exit 2 ;;
esac
[[ $# -le 1 && $EUID -ne 0 ]] || exit 2
destination="$HOME/.local/bin/wmenu-run"
if [[ $mode == --install && ( -e $destination || -L $destination ) ]]; then
    printf 'Existing override kept: %s\n' "$destination"
    exit
fi

build=$(mktemp -d)
trap 'rm -rf -- "$build"' EXIT
git clone --quiet --depth 1 --branch 0.2.0 https://codeberg.org/adnano/wmenu.git "$build/source"
test "$(git -C "$build/source" rev-parse HEAD)" = 0a38d45abba5b04775b000a8deafb141d230687b
curl -fsSL --retry 2 https://codeberg.org/adnano/wmenu/pulls/82.patch -o "$build/pr82.patch"
printf '%s  %s\n' ff2db79ae190350ce8ee634deb37975a61c2dcf79d0c1ebbd27a443a27074948 \
    "$build/pr82.patch" | sha256sum -c -
git -C "$build/source" apply "$build/pr82.patch"
meson setup --buildtype=release "$build/out" "$build/source"
meson compile -C "$build/out" wmenu-run
test "$("$build/out/wmenu-run" -v)" = 'wmenu 0.2.0'

if [[ $mode == --install ]]; then
    mkdir -p -- "$HOME/.local/bin"
    # Refuse to overwrite an override created while the build was running.
    (set -o noclobber; cat "$build/out/wmenu-run" > "$destination")
    chmod 0755 -- "$destination"
fi
