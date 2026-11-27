set -g fish_greeting
set -Ux EDITOR nvim
set -Ux VISUAL nvim

fish_add_path ~/.local/bin

if status is-login
    if not set -q WAYLAND_DISPLAY; and set -q XDG_VTNR; and test "$XDG_VTNR" = 1
        set -gx XDG_CURRENT_DESKTOP sway
        set -gx XDG_SESSION_TYPE wayland
        exec sway
    end
end
