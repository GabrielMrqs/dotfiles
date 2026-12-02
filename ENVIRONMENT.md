# Desktop capture

Captured on the Arch desktop on 2026-11-27. The local source checkout was clean at `b407f1b`, with no remote. The live configuration consisted of regular files, not links into the checkout. The live Print binding, launcher, desktop entries and Savage Wind floating rule were checked against the snapshot. The prior shell differences were startup guards for Rustup and explicit Wayland session environment; the Waybar difference was whitespace. Hardware-specific monitor mode and private app settings were kept out of the shared config.

## Packages

| Inventory (`packages/inventory/`) | Count | Command |
| --- | ---: | --- |
| `pacman-all.txt` | 1,040 | `pacman -Q` |
| `pacman-official.txt` | 1,031 | `pacman -Qn` |
| `pacman-foreign.txt` | 9 | `pacman -Qm` |
| `pacman-explicit.txt` | 106 | `pacman -Qe` |
| `pacman-dependencies.txt` | 934 | `pacman -Qd` |

“Official” means present in the desktop's configured `core`, `extra` or `multilib` sync databases. Of the nine foreign packages, eight are AUR install targets; `paru-debug` is a generated split debug package, recorded for reference. There was no Flatpak command or installed system/user Flatpak application tree (only leftover user Flatpak metadata). Versions are an audit snapshot. Refresh with the individual queries above on the reference desktop and reconcile explicit roots and runtime dependencies before committing. Avoid partial upgrades or installing the captured transitives as explicit roots.

- [`official.txt`](packages/official.txt): 85 shared official roots, including Fish, Alacritty, Waybar, SwayNC, Thunar, j4-dmenu-desktop, wmenu, GTK/portal components, PipeWire, VLC, OBS, Discord, DBeaver, Godot, Steam, Lutris, Wine, UMU, MangoHud, GameMode, Prism Launcher and NSZ.
- [`development.txt`](packages/development.txt): 27 shared official development roots, including Git/GitHub CLI, OpenCode, Neovim, Zed, Docker/Compose, Azure CLI, Clang/LLD, CMake/Ninja, .NET, JDK 17, Node/npm/pnpm, Python tooling and Vulkan development tools.
- [`aur.txt`](packages/aur.txt): Google Chrome, nb, paru, Spotifast, Sunshine, SwayFX, Wayshot and WinBoat.
- [`platform.txt`](packages/platform.txt): desktop base OS/boot choices (including GRUB and the standard Arch kernel); these are recorded rather than installed over an existing OS.
- [`desktop.txt`](packages/desktop.txt): Ryzen 5 5600G / Radeon RX 6600-series, AMD microcode, AMD GPU firmware and Vulkan (64-bit and 32-bit). Active external monitor: 2560×1440 at ~180 Hz, scale 1. If needed, put `output "CONNECTOR" mode 2560x1440@180Hz` in `~/.config/sway/local.d/outputs.conf`, using the live connector from `swaymsg -t get_outputs`.
- [`thinkpad.txt`](packages/thinkpad.txt): i7-1365U / Intel iGPU, Intel microcode/firmware, Intel media acceleration and Vulkan (64-bit and 32-bit), battery/backlight support, swayidle and swaylock. Panel mode and device names are automatic. Sway enables tap, natural scrolling and disable-while-typing on touchpads and leaves the TrackPoint on defaults. Waybar adds battery and brightness. The idle profile locks after 5 minutes, powers the displays off after 10, and locks before suspend. It leaves system suspend, lid handling and charging policy to the laptop. Verify brightness, locking and resume on the actual hardware. [`thinkpad-aur.txt`](packages/thinkpad-aur.txt) adds Twingate.

The 2026-12-02 desktop audit found six explicit additions since the inventory snapshot. `j4-dmenu-desktop` is now a shared install target. `nvme-cli`, `poppler`, `smartmontools`, `socat` and `zram-generator` were also present; the launcher and shared desktop configuration do not require them.

## Desktop, browser and services

- **SwayFX**: the live `bindsym Print exec wayshot --clipboard - -g >/dev/null` selects a region and copies it to the clipboard. The shared keyboard layout is BR ABNT2. Use a local override if the ThinkPad keyboard needs a different layout.
- **D-Bus and portals**: Sway includes the SwayFX package's `/etc/sway/config.d/50-systemd-user.conf`. That file imports `DISPLAY`, `WAYLAND_DISPLAY`, `SWAYSOCK` and `XDG_CURRENT_DESKTOP` into the user environment; there is no extra D-Bus session launcher in the shared config. GTK is the fallback portal; wlr handles ScreenCast/Screenshot using wmenu for output selection.
- **Appearance**: GTK 3/4 and LXQt have minimal overrides; use system Qt defaults. Fonts and cursors come from Arch packages. Waybar's Comic Sans MS declaration resolves to Noto Sans on the desktop. The desktop wallpaper lives at `~/Images/chines.jpg`; its redistribution rights could not be verified. If you have a lawful local copy, put `output * bg ~/Images/chines.jpg fill` in `~/.config/sway/local.d/wallpaper.conf`. The fallback is solid black. Copy the [Gammastep template](examples/gammastep/config.ini.example) to `~/.config/gammastep/config.ini` and set coordinates locally to use the desktop's day/night temperatures.
- **Chrome**: installed from AUR `google-chrome` (`158.0.8127.88-1` at capture). The package desktop entry `google-chrome.desktop` launches `/usr/bin/google-chrome-stable %U`; its normal and incognito actions use the same wrapper. It is the default for HTTP(S) and HTML. No desktop override, custom `chrome-flags.conf`, Chrome policies, forced Ozone/device scale, custom GPU flags, or explicit acceleration override was found. The active browser process had no forced Wayland flags; backend auto-selection was left to Chrome and XWayland remains available. Check `chrome://version` for the actual command line and `chrome://gpu` for backend/acceleration on the destination; GPU capability differs by host. The desktop uses Chrome's built-in dark appearance, no extension theme and 125% default page zoom; set these under **Settings → Appearance**. No profile, browser state, or per-site settings are migrated. Chromium and Chrome for Testing had leftover config directories with no verified separate installation.
- **Audio and base services**: desktop audio is PipeWire with `pipewire-pulse` and WirePlumber. The capture includes the pavucontrol preferences and multimedia bindings. NetworkManager and timesyncd were enabled. Keyring starts in Sway and has a user socket. XDG user-dir and other packaged units use distribution defaults. No audio device IDs, mixer volumes or PulseAudio cookie are copied.
- **Optional services**: the desktop had `sshd.service`, `tailscaled.service`, `docker.socket` and the Sunshine graphical user service enabled. Enable locally when needed with `sudo systemctl enable sshd.service`, `sudo systemctl enable tailscaled.service`, `sudo systemctl enable docker.socket`, or `systemctl --user enable app-dev.lizardbyte.app.Sunshine.service`. After logging into Sway, Sunshine can be started with `systemctl --user start app-dev.lizardbyte.app.Sunshine.service`; configure streaming and re-pair clients locally. Use Tailscale's normal sign-in. The private project watcher and its systemd drop-in are excluded. System time sync, SSH keys, firewall and service credentials are machine-local.
- **Git and OpenCode**: set your name/email locally and use `gh auth login` / `gh auth setup-git` for the GitHub credential helper pattern shown in `examples/git/`. The OpenCode seed includes the desktop Ponytail plugin. Authenticate providers separately. Add MCP servers through OpenCode using local credentials; the capture does not include endpoint details, private MCP configuration, history or service registration. For the original RTK integration, install RTK below and run `rtk init -g --opencode` after reviewing the options.
- **XDG/MIME**: programs use `~/.config`, user executables use `~/.local/bin`, data goes under `~/.local/share`. Thunar settings, pavucontrol, Zed, VS Code, Chrome flags, XDG dirs and MIME defaults are seeds. On an existing install, merge wanted associations from `seeds/.config/mimeapps.list` or set the default browser with `xdg-settings set default-web-browser google-chrome.desktop`. Lose no associations by replacing only the relevant keys. VS Code text-file mappings rely on the vendor desktop entry.

If an existing `user-dirs.dirs` uses other paths, keep them or set the matching ones with `xdg-user-dirs-update --set PICTURES "$HOME/Images"` and `xdg-user-dirs-update --set PROJECTS "$HOME/Projects"`.

## Application launcher

Super+D runs `j4-dmenu-desktop --no-generic --term-mode=alacritty --dmenu="wmenu -i -b -N 000000"`. The list uses `Name` from the host's XDG `.desktop` entries, omits `GenericName` aliases, and excludes `Hidden` and `NoDisplay` entries. The live command does not enable `--use-xdg-de` or check `TryExec`, so keep app-specific entries local if the software isn't installed on both hosts. Terminal entries open in Alacritty. The stock `wmenu` matches without regard to case and opens at the bottom with a black normal background.

Both packages come from Arch `extra`; `dmenu` is not needed with this backend. The portal still uses the stock `wmenu` with its own flags. The desktop's old patched `~/.local/bin/wmenu-run` is no longer used by Super+D or required on a new install.

## Manual software, games and development directories

| Observed item | Recreate on the ThinkPad |
| --- | --- |
| GitHub Copilot AppImage | Obtain the same trusted release separately, put it at `~/Applications/GitHub-Copilot.AppImage`, `chmod +x` and sign in. The helper and URI desktop entries are included. AppImage release version unverified. |
| Longshot Launcher AppImage | Install it separately if wanted and let its installer register the local `Longshot Launcher` desktop entry. Its executable, entry, icon and game data remain local. |
| Savage Wind AppImage | Obtain the licensed build separately and place it at `~/Games/Recomp/Savage Wind/Savage_Wind.AppImage`; make it executable. The included launcher supports `--game` and `--config`. Supply your own legally obtained game data under `~/Games/ROMs/` as required. AppImage release version unverified. |
| God of War in Lutris | Install from your own legitimate source to `~/Games/Ports/God of War/` with a local Wine prefix and your chosen Lutris runner. The desktop shortcut uses Lutris ID `1`; update the command and desktop entry if the destination assigns a different ID. |
| Steam games | Install Core Keeper (`1621690`), Darkest Dungeon (`262060`) and Dark Souls Remastered (`570940`) from your own library. Launchers are included; Steam installs its redistributables, Proton Experimental, Proton 11.0 and scout/soldier/4.0 runtimes as needed. |
| GE-Proton | The Steam compatibility-tools directory contained GE-Proton 11-12 and 11-14. Obtain the upstream GE-Proton release if a game requires it and place it under `~/.local/share/Steam/compatibilitytools.d/`. |
| RTK 1.2.0 | Install the upstream `rtk-ai/rtk` release to `~/.local/bin`; the [v1.2.0 tag](https://github.com/rtk-ai/rtk/tree/v1.2.0) is the source reference. Recreate any personal filters locally. |
| JetBrains | CLion and RustRover 2026.2 configuration and a JetBrains daemon were found. Install through JetBrains as needed and sign in; the included handler expects the daemon at `~/.local/share/JetBrains/Daemon/bundles/current/jetbrainsd/bin/jetbrainsd`. IDE installation paths were not verified. |
| VS Code | A prior `visual-studio-code-bin` build checkout and settings/extensions were found, but no installed package or `code` executable. If needed, reinstall the vendor build and use the sanitized settings seed. The extension `grapecity.gc-excelviewer`, Python/Debugpy/Pylance/Python Environments, and `shahilkumar.docxreader` directories were observed. |
| WinBoat | Included via AUR `winboat-bin`; `/usr/local/bin/winboat` was an unmanaged link to the package-owned `/opt/winboat/winboat`. Use the package launcher. Recreate Docker/VM setup locally and verify virtualization support. |

Node `26.13.1`, npm `12.2.3`, pnpm `12.23.0`, Python `3.14.10` and uv `0.13.10` were observed. npm's global listing contained its bundled tooling; pnpm reported no global packages. .NET SDK `10.0.114` and runtime `10.0.14` were observed, with `dotnet-ef 8.0.22` as a user-global tool (`dotnet tool install --global dotnet-ef --version 8.0.22` for the same version). Java 17 and Java 27 were available, with 27 the desktop default supplied through DBeaver's JDK dependency. `archlinux-java status` reports the target default.

Rustup was installed in `~/.cargo/bin`. Install it via the official Rustup installer or the Arch `rustup` package (avoid two competing `rustup` binaries), then run:

```sh
rustup default stable
rustup component add rust-analyzer rustfmt rust-src
rustup toolchain install nightly-2026-08-20
```

Stable reported `rustc 1.98.0`; the dated nightly was installed alongside it. The repository includes Neovim's package lock; the first run downloads its plugins. Development work belongs in `~/Projects/`; clone private projects and set up their own toolchains separately. The installer makes the top-level project/application/image folders and the `~/Games/{Ports,Recomp,ROMs}` hierarchy. Game libraries, proprietary binaries, Windows prefixes, ROMs, saves, personal files and app data are not stored here.

## Publication review

Published as a new snapshot on top of the remote's pre-existing NixOS history, with no local Arch history imported. Old public NixOS commits still contain their original machine-specific configuration. The snapshot excludes private network/host identifiers, disk IDs, location, SSH/GPG material, VPN/MCP authentication, browser and application profiles, service state, corporate settings, AI histories and shell histories. Use files outside the repository for these settings; ignored paths are a secondary safeguard.

Desktop validation: six installer tests (including both SwayFX profiles), shell/Lua/config/desktop-entry syntax checks, package-list comparison with live pacman, official package target resolution, and package/AUR/service/config dry runs for both profiles. The pinned `wmenu-run` source built successfully in a temporary directory. Gitleaks checked the staged snapshot and existing histories. The ThinkPad was not used; its graphics, suspend, Twingate enrollment, and interactive games still need on-device validation.
