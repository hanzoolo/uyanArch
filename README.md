<h1 align="center">uyanArch</h1>

<p align="center"><b>A hand-built Arch Linux + Hyprland desktop.</b><br>
Its own dashboard, settings app, theme engine, quick-settings panels and Waybar, written in Python + GTK 4 on top of plain config files.</p>

![The uyanArch desktop with Quick Settings open](docs/screenshots/desktop.jpg)

<p align="center">
  <img src="docs/screenshots/desktop-cyberpunk.jpg" width="49%" alt="Cyberpunk look">
  <img src="docs/screenshots/desktop-daylight.jpg" width="49%" alt="Daylight look">
</p>

<p align="center"><i>Real captures of the desktop running with demo data, in three of its 15 looks: Tokyo Night, Cyberpunk, Daylight.</i></p>

---

## Why I made it

I built this on the laptop I use every day (dual-booted with Windows) to learn Linux properly: system administration, software development and engineering practice. The goal was never only to keep it working, but to understand it, make deliberate changes and become able to build things on my own. It also grew out of wanting to adjust my own desktop without asking an AI each time.

I built it with Claude Code as a partner, and each tool started from something that bothered me day to day.

## What's inside

uyanArch is split into components, one repository each, so you can take the parts you like.

| Component | What it is |
|---|---|
| [**uyanArch-hyprland**](https://github.com/hanzoolo/uyanArch-hyprland) | The session: self-describing keybinds, monitor profiles, lock screen, shaders, and the GTK4 panels (Quick Settings, Wi-Fi, Bluetooth, night light, Alt+Tab with previews, cheat sheets) |
| [**uyanArch-waybar**](https://github.com/hanzoolo/uyanArch-waybar) | A floating pill bar with rings (AI usage, Pomodoro, RAM, fan, temperature), a media visualiser, and a look engine that generates its layout |
| [**uyanArch-settings**](https://github.com/hanzoolo/uyanArch-settings) | **SUPER+I**: a settings app for the whole desktop, plus the theme engine that recolours every tool at once |
| [**uyanArch-dashboard**](https://github.com/hanzoolo/uyanArch-dashboard) | **SUPER+D**: tasks + Pomodoro, routine and focus stats, system health, Claude usage, an Obsidian note graph and a live system map |
| [**uyanArch-extras**](https://github.com/hanzoolo/uyanArch-extras) | fish prompt, foot, mako, rofi, fastfetch |

And the apps built alongside it:

| Project | |
|---|---|
| [**UYANIXUS**](https://github.com/hanzoolo/uyanixus) | Claude discussing with ChatGPT, Gemini and Grok in one conversation (GTK4) |
| [**Knowledge Hub**](https://github.com/hanzoolo/knowledge-hub) | topic → verified study pack (claims checked against their sources), with a GTK4 reader |
| [**lo-claude**](https://github.com/hanzoolo/lo-claude) | Claude Code inside LibreOffice: an MCP server + a sidebar panel |
| [**SHELMS**](https://github.com/hanzoolo/shelms) | an offline handout organizer and PDF reader for students (Flutter, Android) |
| [**RBIM**](https://github.com/hanzoolo/RBIM) | an offline barangay census app (Android, early stage) |

## A closer look

<table>
<tr>
<td width="50%"><img src="docs/screenshots/dashboard.jpg" alt="Dashboard"><br><b>Dashboard</b> (SUPER+D): tasks, Pomodoro, routine, focus statistics and system health.</td>
<td width="50%"><img src="docs/screenshots/alt-tab.jpg" alt="Alt+Tab switcher"><br><b>Alt+Tab</b> with live previews of every window.</td>
</tr>
<tr>
<td><img src="docs/screenshots/system-map.jpg" alt="System map"><br><b>System map</b>: every tool on the machine as a board, with features, live status, and what needs what.</td>
<td><img src="docs/screenshots/night-light.jpg" alt="Night light settings"><br><b>Night light</b>, with a split-screen preview of your real screen.</td>
</tr>
<tr>
<td><img src="docs/screenshots/uyanixus.jpg" alt="UYANIXUS"><br><b>UYANIXUS</b>: Claude leads, and the web models join in with an @ mention.</td>
<td><img src="docs/screenshots/kh-reader.jpg" alt="Knowledge Hub reader"><br><b>Knowledge Hub</b>: study packs where each claim carries its verified source.</td>
</tr>
</table>

## How it fits together

```mermaid
flowchart LR
  subgraph look["Look (uyanArch-settings)"]
    themes["themes.py<br/>15 looks"] --> design["design.py<br/>shared colours + shape"]
  end
  themes -- recolours --> waybar["Waybar pill"]
  themes -- recolours --> hypr["Hyprland borders,<br/>lock screen, shaders"]
  themes -- recolours --> extras["foot · mako · rofi · GTK"]
  design --> panels["Hyprland panels<br/>(Quick Settings, Wi-Fi, …)"]
  design --> dash["Dashboard"]
  design --> settings["Settings (SUPER+I)"]
  waybar -- icons open --> panels
  dash -- "tasks.json · focus log" --- pomo["Pomodoro ring<br/>(pomoctl)"]
  pomo --> waybar
  collector["ai-usage-collect.timer"] --> waybar
  collector --> dash
  settings -- "edits the native config,<br/>backup first" --> hypr & waybar & extras & dash
```

- **The config files are the truth.** Settings doesn't keep its own database. It reads `hyprland.conf`, `config.jsonc`, `foot.ini` and the rest, changes only the line it means to, and backs up the file first.
- **One look for everything.** The theme engine swaps colour *literals* in about 20 files, so each one stays ordinary, readable config. `design.py` gives every GTK4 tool the same colours and rounding.
- **Cheap to leave running.** The GTK4 tools use software rendering (`GSK_RENDERER=cairo`), about 57 MiB instead of about 200 with the GPU renderer, and release pages they aren't showing.
- **Plain Python 3 + PyGObject.** No build step, no venv: read the code, change it, restart the tool.

## Install

On Arch Linux, with Hyprland installed:

```sh
git clone https://github.com/hanzoolo/uyanArch
cd uyanArch
./install.sh --dry-run     # see what would change
./install.sh               # install everything (or: ./install.sh waybar dashboard)
./install.sh --enable      # …and enable the background services
```

Each component checks its packages, lists the missing ones with the `pacman` command to install them (it never runs sudo itself), backs up every file it replaces, and can be removed again with its own `./uninstall.sh`.

Set the dark GTK theme once, so the GTK apps match the screenshots:

```sh
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
```

**Before you log in**, open `~/.config/hypr/monitors.conf` (your screens) and `~/.config/hypr/conf.d/keybinds.conf` (your browser, editor and file manager).

## Tested on

| | |
|---|---|
| Machine | Acer Predator Triton 300 (PT315-51): i7-9750H, GTX 1650 Mobile, 16 GB, 1920×1080 @ 144 Hz (+ an external HDMI screen) |
| System | Arch Linux, kernel 7.3, Hyprland 0.56.2 (uwsm, no display manager), Waybar 0.16, GTK 4.24, Python 3.14 |

It was built for one machine and then made general. Laptop-specific parts (NBFC fan modes, the Predator text logo) are optional and switchable. Expect to adjust monitor names and app keys for yours.

## License

MIT. Every repository carries its own LICENSE.
