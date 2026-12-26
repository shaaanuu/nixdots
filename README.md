# nixdots

NixOS + Home Manager config for a minimal SwayFX setup across two laptops.

![1](screenshots/1.png)
![2](screenshots/2.png)
![3](screenshots/3.png)
![4](screenshots/4.png)
![5](screenshots/5.png)

## Hosts

| Host | Machine | Hardware | Boot |
|---|---|---|---|
| toshiba | Toshiba Satellite C850-B907 | Intel i3 + HD 4000 | Legacy GRUB |
| zephy | ASUS ROG Zephyrus G14 GA401QM | Ryzen 9 + AMD + RTX 3060 | EFI GRUB |

Both hosts share one flake, one `flake.lock`, one Home Manager configuration,
and the same desktop/application setup.

## Stack

| Role | Package |
| --- | --- |
| WM | [SwayFX](https://github.com/WillPower3309/swayfx) |
| Font | [JetBrainsMono Nerd Font](https://github.com/ryanoasis/nerd-fonts) |
| Bar | [Waybar](https://github.com/Alexays/Waybar) |
| Launcher | [Rofi](https://github.com/davatorium/rofi) |
| Terminal | [Foot](https://codeberg.org/dnkl/foot) |
| Notifications | [Mako](https://github.com/emersion/mako) |
| Editor | [Zed](https://zed.dev/) + [Neovim](https://github.com/neovim/neovim) + [VSCodium](https://github.com/VSCodium/vscodium) |
| Browser | [LibreWolf](https://librewolf.net/)|
| File manager | [Yazi](https://github.com/sxyazi/yazi) + [Thunar](https://gitlab.xfce.org/xfce/thunar) |
| Shell | [Zsh](https://www.zsh.org/) + [Oh-My-Zsh](https://github.com/ohmyzsh/ohmyzsh) |
| Login | [SDDM](https://github.com/sddm/sddm/) + [SilentSDDM](https://github.com/uiriansan/SilentSDDM) |
| Theme | [Catppuccin Mocha (color scheme)](https://catppuccin.com/palette/) + [Papirus-Dark (icons)](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme/) + [Bibata-Modern-Classic (cursor)](https://github.com/ful1e5/Bibata_Cursor) |
| AI | [opencode](https://opencode.ai/) |

## Fresh Install

### Install [NixOS](https://nixos.org/download/#nixos-iso) normally, then clone this dots

```bash
git clone https://github.com/shaaanuu/nixdots ~/nixdots
```

### Symlink to /etc/nixos

```bash
sudo ln -s /home/{USER}/nixdots /etc/nixos
```

change `{USER}` with your username.

### Hardware configuration

Each host has its own generated hardware file at `hosts/<host>/hardware-configuration.nix`,
imported only by that host's `default.nix`. When adding a new machine, generate a
fresh hardware configuration for it instead of copying another host's UUIDs,
filesystems, kernel modules or bootloader settings.

### Build

Toshiba:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#toshiba
```

Zephy:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#zephy
```

> The `update` alias in zsh picks the right host automatically via the `hostName`
> injected by `flake.nix`, so after the first build just run `update` on either machine.

`upgrade` is separate: it updates the shared `flake.lock`
(`sudo nix flake update --flake /etc/nixos`) without activating anything.
After upgrading inputs, rebuild only your own host with `update`.

## Structure

- `modules/common.nix` — shared NixOS modules, packages, services, desktop basics and environment.
- `hosts/toshiba/default.nix`, `hosts/zephy/default.nix` — host-specific NixOS settings
  (hostname, state version, bootloader, GPU/CPU, optional services).
- `hosts/<host>/hardware-configuration.nix` — generated, host-specific hardware files.
- `modules/ollama.nix` — CUDA Ollama service, imported only by Zephy.
- `home.nix` — one shared Home Manager configuration for `shaaanuu`.
- `config/` — external application configurations symlinked via `mkOutOfStoreSymlink` in `home.nix`.
- `assets/` — avatar, wallpaper and other static assets.

## Modules

### `modules/librewolf.nix`

LibreWolf with:

- Forced installation of [Nook startpage](https://addons.mozilla.org/en-US/firefox/addon/startpage-nook/) (built by [me](https://github.com/shaaanuu/nook)).
- [DuckDuckGo](https://duckduckgo.com/) as the default search engine.
- Search shortcuts: `@ddg` / `@duck` for [DuckDuckGo](https://duckduckgo.com/), `@nix` for [NixOS Packages](https://search.nixos.org/packages), and `@w` / `@wiki` for [Wikipedia](https://en.wikipedia.org/).
- DNS-over-HTTPS via [Quad9](https://quad9.net/) in TRR-only mode.
- Vertical tabs, smooth-scrolling tweaks, and custom `userChrome.css`.

### `modules/wireguard.nix`

ProtonVPN WireGuard interface. Needs private key at:

```bash
sudo mkdir -p /etc/wireguard
snvim /etc/wireguard/proton.key  # paste the key
```

### `modules/swaycut.nix`

Custom screenshot tool made by [me](https://github.com/shaaanuu/swaycut). Bindings are `Print`, `Super+Print`, `Super+Shift+Print`.

### `modules/android.nix`

Android SDK with flutter.

Run this once after initial setup, and again any time you modify android package versions in `android.nix`.

```bash
flutter config --android-sdk "$ANDROID_HOME"
```

## Aliases

| Alias | Command |
| --- | --- |
| `update` | `sudo nixos-rebuild switch --flake /etc/nixos#<host>` (automatic) |
| `upgrade` | `sudo nix flake update --flake /etc/nixos` |
| `clean` | `sudo nix-collect-garbage -d` |
| `vpn` | Start WireGuard ProtonVPN |
| `vpn-off` | Stop WireGuard ProtonVPN |
| `snvim` | `sudo -E nvim` (preserves env, so the theme works) |
| `shutdown` | `sudo shutdown now` |
| `restart` / `reboot` | `sudo reboot now` |

Some would say it's not a good way to include `sudo` in it, but i don't care. I like this.

## Configs

All configs under `config/` are symlinked via `home.nix` using `mkOutOfStoreSymlink` so edits are live without rebuilding.

Currently rewriting most of this as possible in nix way into `modules/`.

## Keybindings

`Mod` = Super

| Key | Action |
| --- | --- |
| `Mod+Return` | Terminal (foot) |
| `Mod+d` | Rofi launcher |
| `Mod+q` | Kill window |
| `Mod+h/j/k/l` or arrow keys | Focus left/down/up/right |
| `Mod+Shift+h/j/k/l` | Move window |
| `Mod+f` | Fullscreen toggle |
| `Mod+v` | Split vertical |
| `Mod+Shift+v` | Split horizontal |
| `Mod+s/w/e` | Layout stack/tabbed/split |
| `Mod+Shift+Space` | Float toggle |
| `Mod+Space` | Focus float/tile toggle |
| `Mod+r` | Resize mode |
| `Mod+Shift+r` | Reload config |
| `Mod+Shift+q` | Exit swayfx |
| `Mod+1..0` | Switch workspace |
| `Mod+Shift+1..0` | Move to workspace |
| `Print` | Screenshot: focused workspace |
| `Mod+Print` | Screenshot: focused window |
| `Mod+Shift+Print` | Screenshot: region |
| `XF86AudioRaise/Lower/Mute` | Volume (My keyboard has this special button) |

## Notes

- **Bootloader** is host-specific: legacy GRUB on `/dev/sda` for toshiba, EFI GRUB on `/boot` for zephy.
- **Username** is hardcoded to `shaaanuu` throughout. Global find-replace if forking. (lazy, that's why).
- **Toshiba-only**: `LIBVA_DRIVER_NAME=i965`, `intel-vaapi-driver`, `libvdpau-va-gl`, `auto-cpufreq` (powersave + no turbo on battery, performance + auto turbo on charger).
- **Zephy-only**: AMD/NVIDIA drivers with PRIME offload, `asusd`, CUDA Ollama (`modules/ollama.nix`).
- **nix substituters** include SJTU/USTC mirrors (currently for me, this is the fastest and less error showing ones).
- **[Bun](https://bun.sh/)** paths set in zsh init (no installation process included).
- **iOS** support via `usbmuxd` + `ifuse` + `libimobiledevice`.

> THIS CONFIG IS HEAVILY UNDER DEVELOPMENT AND NOT A PERFECT ONE. DON'T BLAME ME IF YOU GOT ANY ISSUES WITH THIS.
> IF YOU FOUND ANY ISSUES, PLEASE CONSIDER [REPORTING](https://github.com/shaaanuu/nixdots/issues) IT.
