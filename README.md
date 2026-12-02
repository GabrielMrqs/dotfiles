# Arch Linux desktop dotfiles

The AMD/Radeon desktop is the reference for this Arch Linux + SwayFX environment. The `thinkpad` profile targets the Intel ThinkPad T14 Gen 4 (21HE), with the same applications and Twingate as an additional client. The installer never prunes packages. See [ENVIRONMENT.md](ENVIRONMENT.md) for the desktop audit, package classifications, browser settings, manual software, and local setup.

## Deploy on the ThinkPad

Start with a working x86_64 Arch installation and a regular user with sudo. Keep the ThinkPad's bootloader, kernel choice, partitions, network setup and power policy. Enable `[multilib]` in `/etc/pacman.conf` for Steam and 32-bit graphics. On a machine using another network manager, skip the `--services` step or enable just the audio units.

```sh
sudo pacman -Syu --needed git python base-devel
git clone https://github.com/GabrielMrqs/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
./bootstrap.sh --report --profile thinkpad
./bootstrap.sh --packages --profile thinkpad --dry-run
./bootstrap.sh --aur --profile thinkpad --dry-run
./bootstrap.sh --apply --profile thinkpad --dry-run
./bootstrap.sh --services --profile thinkpad --dry-run
./bootstrap.sh --packages --profile thinkpad
```

If `paru` is absent, build it from the AUR as your regular user. Review `PKGBUILD`, `.SRCINFO`, and any local build/install files before running `makepkg`:

```sh
build_dir=$(mktemp -d)
git clone https://aur.archlinux.org/paru.git "$build_dir/paru"
cd "$build_dir/paru"
less PKGBUILD .SRCINFO
makepkg -si
cd "$HOME/dotfiles"
```

Then deploy:

```sh
./bootstrap.sh --aur --profile thinkpad
./bootstrap.sh --apply --profile thinkpad
sway -C -c "$HOME/.config/sway/config"
./bootstrap.sh --services --profile thinkpad  # if using NetworkManager
./bootstrap.sh --report --profile thinkpad
chsh -s /usr/bin/fish
```

`--packages` and `--aur` use full upgrades with interactive confirmation. Review AUR build files and package replacements (e.g. `swayfx` provides Sway) before accepting. `--services` enables units for future sessions and does not start or restart them. To enable audio only: `systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service`.

Fish starts SwayFX on a login shell at TTY1 if there is no Wayland session. From another TTY, run `XDG_CURRENT_DESKTOP=sway XDG_SESSION_TYPE=wayland sway`. Super+D uses `j4-dmenu-desktop` and `wmenu` from the package manifest; see the [launcher behavior, browser options and manually managed tools](ENVIRONMENT.md). If Twingate is already installed, keep its local enrollment. On a fresh install, enroll using your own network and authentication through the [Twingate Linux client instructions](https://www.twingate.com/docs/linux).

Use `--profile desktop` in the same commands for a new AMD desktop install. The original desktop's working files were left in place. For future desktop edits, compare the live files against `home/` and update the portable copies; do not bulk-import the home directory.

## Update or restore

```sh
cd "$HOME/dotfiles"
git status --short
git fetch origin main
git diff HEAD..origin/main
git merge --ff-only origin/main
./bootstrap.sh --report --profile thinkpad
./bootstrap.sh --packages --profile thinkpad --dry-run
./bootstrap.sh --aur --profile thinkpad --dry-run
./bootstrap.sh --apply --profile thinkpad --dry-run
./bootstrap.sh --packages --profile thinkpad
./bootstrap.sh --aur --profile thinkpad
./bootstrap.sh --apply --profile thinkpad
sway -C -c "$HOME/.config/sway/config"
```

Resolve local Git edits before updating. Managed files are symlinks; edits through them change the checkout. `seeds/` files are copied once and leave existing local files untouched (merge settings you want from those templates locally). Sway reads `~/.config/sway/host.d/10-profile.conf`, then `~/.config/sway/local.d/*`. Keep monitor and other host overrides in `local.d`; keep the clone in place while the links are in use. Applying does not reload Sway.

The installer backs up replaced files under `~/.local/state/dotfiles/backups/` in a private directory. Use the restore command printed on install; for example:

```sh
python3 install.py --restore "$HOME/.local/state/dotfiles/backups/NAME" --dry-run
python3 install.py --restore "$HOME/.local/state/dotfiles/backups/NAME"
```

Restore in reverse installation order. It refuses to replace a file that has changed since install; newly created directories are kept.

## Repository map

- `home/` — linked shell and desktop configuration, launchers and scripts.
- `seeds/` — initial mutable preferences, including OpenCode, Chrome and XDG defaults.
- `profiles/` — Sway host overrides and the ThinkPad Waybar overlay.
- `packages/` — shared and host install manifests; `inventory/` contains the complete versioned capture.
- `scripts/` — source build for the legacy `wmenu-run` override.
- `examples/` — local Gammastep and Git templates.
- `tests/` — installer integration tests (`python3 -m unittest discover -s tests -v`).
