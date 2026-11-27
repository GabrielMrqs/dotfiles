
[ ! -r "$HOME/.cargo/env" ] || . "$HOME/.cargo/env"

# Graphical logins can start Sway without reading the Fish configuration.
case $PATH in
    "$HOME/.local/bin"|"$HOME/.local/bin":*) ;;
    *) export PATH="$HOME/.local/bin${PATH:+:$PATH}" ;;
esac
export XDG_DATA_DIRS="${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
