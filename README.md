# fvwm3-config

An fvwm3 configuration that mirrors this machine's KDE Plasma panel —
functionality and placement only, no KDE visuals.

Source of truth: `~/.config/plasma-org.kde.plasma.desktop-appletsrc`
(Containments 90/96, `AppletOrder=91;92;93;94;95;116;117;120;109`).

## What mirrors what

| KDE panel (top edge, full width, 46 px — measured from the KDE panel on this 3840x2160 screen) | fvwm3 equivalent |
|---|---|
| Kickoff application launcher (91) | Menu button (fvwm logo) → favorites (the 7 pinned apps) + full XDG application menu + session controls |
| Pager (92) — 1 desktop, 1 row | `FvwmPager`, swallowed into the panel |
| Icon-Only Tasks (93) — 7 pinned launchers | 7 launcher buttons: System Settings, Discover, Dolphin, Firefox ESR, Spectacle, Sidra, Konsole |
| Icon-Only Tasks (93) — running windows | `FvwmIconMan`, swallowed into the panel (click: focus/raise, middle-click: iconify) |
| Margins separator (94) | Flexible gap between the left group and the right group |
| System Tray (95/96) | `stalonetray`, swallowed into the panel |
| System Monitor: CPU cores (116) | `CPU n%` readout, updated every 2 s; click opens `plasma-systemmonitor` |
| System Monitor: Memory (117) | `MEM n%` readout; click opens `plasma-systemmonitor` |
| System Monitor: GPU (120) | `GPU n%` readout (amdgpu `gpu_busy_percent`); click opens `plasma-systemmonitor` |
| Digital Clock (109) | `HH:MM  Day DD Mon` readout; click opens a calendar (`zenity`) |

Also mirrored: single desktop (`DesktopSize 1x1`), panel strut
(`EwmhBaseStruts 0 0 46 0`, so maximized/new windows stay below the panel;
a window too tall to fit below the panel is pushed down to the panel's
bottom edge by `bin/place-below-panel` instead of landing under it),
click-to-focus, Alt+Tab / Shift+Alt+Tab window cycling, Alt+F4 close,
Print → Spectacle. The root window is painted solid at startup
(`xsetroot`), so graphics left behind by the login manager or by closed
windows do not linger on the desktop.

## Ported from fvwm3-default

The panel and desktop layer is written from scratch, but the general
window-management layer is ported from fvwm3's shipped default config
(`/usr/share/fvwm3/default-config/config`, described at
[fvwm.org/Wiki/DefaultConfig](https://www.fvwm.org/Wiki/DefaultConfig/)),
adapted to this setup (single desktop, top panel, `x-terminal-emulator`,
`dmenu_run`):

- Bindings: titlebar buttons (window-ops menu, close, maximize, iconify),
  drag-to-move/resize, double-click-titlebar maximize, wheel-to-shade,
  root-click menus, Ctrl+Alt+Arrow window shuffling (Shift: grow),
  Alt+F1/Menu → application menu, Super_R → terminal, Alt+Space →
  `dmenu_run` (bound only when dmenu is installed).
- Menus: window-ops (short/long/icon), man pages, quit confirmation
  (`FvwmScript-ConfirmQuit`), `FvwmIdent`.
- Behavior: SloppyFocus, opaque move/resize, snap attraction, numlock
  ignored, transient stacking, `Lenience` (java/electron focus quirk).
- Style: the default config's Art-Deco blue colorsets (0–14), menu style,
  and titlebar button vectors; fonts sized for this 144 dpi session.

Iconified windows do not get desktop icons (`Style * !Icon`) — like
Plasma, minimized windows live in the panel's task manager only. This
also avoids fvwm stacking desktop icons underneath the top panel.

## Files

- `fvwm3rc` — main configuration
- `bin/panel-geometry` — computes the panel layout from the screen width
- `bin/panel-status` — updates the CPU/MEM/GPU/clock buttons (exits when fvwm3 exits)
- `bin/place-below-panel` — pushes windows that fvwm placed under the panel down to its bottom edge
- `bin/set-default-session` — makes SDDM preselect FVWM3 (needs root)
- `icons/72/` — launcher icons, rendered at 72 px
- `icons/36/` — the same icons at 36 px, for the 46 px panel buttons
- `Xresources` — `Xft.dpi: 144`, matching the KDE session's font scale
- `install.sh` — copies everything to `~/.fvwm` (fvwm3's default `FVWM_USERDIR`)

## Install

```sh
./install.sh
```

## Switching the default window manager

No login-manager change is needed. SDDM already starts X11 sessions and
`fvwm3.desktop` is installed in `/usr/share/xsessions/`. Either pick
**FVWM3** in SDDM's session menu once (SDDM then preselects it from then
on), or set it without logging in:

```sh
sudo bin/set-default-session
```

## Replacing the Plasma tray applets

The KDE tray applets are Plasma shell applets and cannot run outside
plasmashell. Standalone replacements are started by `bin/autostart` (each
skipped when not installed).

Tray protocol reality (verified by testing): stalonetray speaks XEmbed
only. GTK/appindicator applets fall back to XEmbed icons when no
StatusNotifierWatcher exists, so they show up. Qt 6 moved `QSystemTrayIcon`
to StatusNotifierItem with no XEmbed fallback, so Qt6/KF6 tray apps
(`copyq`, `nm-tray`, `kdeconnect-indicator`) run but cannot show icons
here — pick the GTK alternatives.

| Plasma applet | Replacement | Shows in tray | Install |
|---|---|---|---|
| Network | `nm-applet` (`network-manager-gnome`) | yes | `sudo apt install network-manager-gnome` |
| Bluetooth | `blueman-applet` | yes (verified) | `sudo apt install blueman` |
| Volume | `pasystray` | yes (verified) | `sudo apt install pasystray` |
| Clipboard | `diodon` | yes (verified) | `sudo apt install diodon` |
| Notifications | `dunst` | (no icon needed) | `sudo apt install dunst` |
| Keyboard layout | `gxkb` | yes (verified) | `sudo apt install gxkb` |
| Print manager | `print-applet` | yes | ships with KDE's print-manager |
| Media controller | `playerctl` on the media keys | n/a | `sudo apt install playerctl` |
| Brightness | `brightnessctl` on the brightness keys | n/a | `sudo apt install brightnessctl` |
| KDE Connect | `kdeconnect-indicator` | no (SNI-only); daemon + notifications still work | already installed |
| Weather | none — no lightweight standalone equivalent | — | — |
| Vault, camera indicator, kscreen, device notifier, input method | Plasma-specific | — | — |

One command for everything:

```sh
sudo apt install network-manager-gnome blueman pasystray diodon dunst gxkb playerctl brightnessctl
```

`copyq` and `nm-tray` (already installed) still run as fallbacks but their
icons will not appear; `copyq show` opens its window from a keybinding or
the menu. `clipit` is a deprecated wrapper that only pops a dialog — not
used.

If you want full StatusNotifier support (Qt6 app icons, Electron apps like
Signal/Telegram), the bridge is
[snixembed](https://sr.ht/~steef/snixembed/) (SNI → XEmbed proxy, replaces
stalonetray). It is not packaged in Debian; building it needs
`sudo apt install build-essential meson valac libgtk-3-dev` — ask and it
can be set up.

Volume, media and brightness keys work without any of the applets
(`pactl`, `playerctl`, `brightnessctl` are bound to the XF86 keys in
`fvwm3rc`).

## Known deviations (function, not style)

- The KDE tray applets (volume, network, bluetooth, clipboard, …) are
  Plasma shell applets and do not exist outside plasmashell. The tray slot
  shows XEmbed tray icons only; apps that publish StatusNotifier items
  (most modern tray apps) need an SNI host, which plain fvwm3 does not provide.
- Task buttons show the window class name; `FvwmIconMan` in fvwm3 1.1.2
  does not render mini icons.
- The system monitors are text readouts rather than bar/pie charts.
- fvwm3 quirk: quitting while a menu is open waits for the menu to close
  first (reproduces with any fvwm3 menu, not specific to this config).
