# Custom SDDM Theme

A fullscreen SDDM login theme with a clock, date, user carousel, session
selector, rotating wallpapers, and power controls. The theme is written in
QML and includes the wallpapers shown by the login screen.

The repository contains two supported variants:

| Branch | SDDM / Qt target | Installation model |
| --- | --- | --- |
| `main` | Legacy SDDM theme metadata, QtQuick 2.15 | Manual installation |
| `nix_flake` | SDDM Qt6 metadata and a Nix package | Nix build or manual installation |

## Features

- Live 24-hour clock and date display
- User avatar carousel backed by SDDM's user model
- Password login and session selection
- Wallpaper rotation every 15 seconds with a cross-fade
- Sleep, hibernate, reboot, and shutdown controls
- Theme colors and opacity values configurable through `theme.conf`

## Prerequisites

### All installations

- Linux with SDDM installed and enabled
- A working SDDM greeter session
- A display server supported by the installed SDDM version
- The `Anurati-Regular.otf` font installed at:
   `/usr/share/fonts/TTF/Anurati-Regular.otf`

The font is used for the weekday and date labels. Install it through your
distribution's package or font-management workflow, or change `FontLoader` in
`Main.qml` to point to a font available on your system.

### Manual Qt dependencies

The `main` branch imports `QtQuick`, `QtQuick.Controls`, `QtQuick.Layouts`, and
`QtGraphicalEffects`. These modules must be available to the Qt runtime used by
your SDDM package. Package names vary by distribution; on Arch Linux they are
usually provided by `qt5-declarative` and `qt5-quickcontrols2`.

## Installation

### Manual installation (`main`)

Clone the repository and copy the theme to the directory expected by the QML
wallpaper list:

```bash
git clone https://github.com/sddm-dots.git
cd sddm_dots
git checkout main

sudo install -d /usr/share/sddm/themes/custom
sudo cp -r Main.qml metadata.desktop theme.conf wallpapers \
   /usr/share/sddm/themes/custom/
```

Then set the theme in `/etc/sddm.conf`:

```ini
[Theme]
Current=custom
```

Restart SDDM, or reboot, to load the new greeter:

```bash
sudo systemctl restart sddm
```

Restarting SDDM ends the current graphical session. Test from a TTY or use a
reboot if you are unsure about your display-manager setup.

### Installing from a local checkout

For an existing checkout, the copy step can be repeated after every change:

```bash
sudo cp -r Main.qml metadata.desktop theme.conf wallpapers \
   /usr/share/sddm/themes/custom/
```

The wallpaper URLs in `Main.qml` intentionally reference
`/usr/share/sddm/themes/custom/wallpapers`. If you install under another theme
directory, update those URLs before copying the files.

## NixOS and Qt6

The `nix_flake` branch contains the Nix flake and Qt6 SDDM metadata. It builds a
package named `sddm-theme-katharsis23` and installs the theme as
`custom-theme` under `$out/share/sddm/themes/custom-theme`.

```bash
git fetch origin nix_flake: nix_flake
git switch nix_flake
nix build .#default
```

The build result can be tested or installed manually with:

```bash
sudo cp -r result/share/sddm/themes/custom-theme \
   /usr/share/sddm/themes/
```

Select the Qt6 theme with:

```ini
[Theme]
Current=custom-theme
```

The flake currently provides a package, not a complete NixOS module. For a
declarative NixOS setup, add the package produced by this flake to
`environment.systemPackages`, then set SDDM's current theme to
`custom-theme`. The exact input name depends on how the repository is added to
your system flake.

The flake declares `x86_64-linux` and `aarch64-linux` support and follows the
`nixos-unstable` nixpkgs input recorded in `flake.lock`.

## Configuration

`theme.conf` controls values read by the theme:

```ini
[General]
Background="raiden.jpg"
ThemeColor="#c6a0f6"
TextColor="#cdd6f4"
CardBackground="#F21a1830"
InputBackground="#D411111b"
CardOpacity=0.85
```

The current QML also defines layout, font sizes, opacity, and the wallpaper
list near the top of `Main.qml`. Wallpaper entries must use paths that the SDDM
greeter can read.

## Repository layout

```text
Main.qml             Theme UI and SDDM actions
metadata.desktop     SDDM theme metadata
theme.conf           User-facing theme configuration
wallpapers/          Bundled wallpaper assets
flake.nix            Nix package definition (`nix_flake` only)
flake.lock           Locked nixpkgs input (`nix_flake` only)
```

## Troubleshooting

- **Theme does not appear:** verify the theme directory contains
   `metadata.desktop`, and confirm `Current` matches the directory name.
- **Wallpaper is missing:** install under `/usr/share/sddm/themes/custom` on
   `main`, or update the absolute wallpaper paths in `Main.qml`.
- **Font falls back:** verify the Anurati font path and restart SDDM after
   installing the font.
- **Qt import errors:** install the Qt modules required by the SDDM package;
   do not mix Qt5 modules with a Qt6-only SDDM greeter.
- **Login actions fail:** check the SDDM journal with
   `journalctl -u sddm -b` and verify that the selected session is installed.

## License

No license file is currently included in the repository. 