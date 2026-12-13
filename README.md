# Pomodoro for Omarchy

A focus timer that sits next to **Stay Awake**. See the remaining time in the bar or open the menu to follow the countdown ring. **Each focus session and break waits for you to press Start.**

| Focus | Break |
| :---: | :---: |
| ![Tomato with a clock and 16 minutes 57 seconds of focus remaining](docs/focus.png) | ![Palm tree and green countdown ring during a five-minute break](docs/break.png) |

## Installation

You need a running Omarchy session with the Quickshell bar, QML plugin support and a Nerd Font with the Pomodoro glyphs. Tested on Omarchy 4.6.1 with JetBrainsMono Nerd Font. Choose **one** of the following methods and run it as your regular user.

### From GitHub

```bash
omarchy plugin add https://github.com/guerrii/pomodoro-omarchy.git --enable
```

Confirm installation and select `centerBegin` to place the timer to the left of the clock on the default bar.

### From a ZIP or a local copy

Choose **Code → Download ZIP**, extract the archive and open a terminal in the directory containing `manifest.json`. If you already have a local copy, open that directory instead.

```bash
bash install.sh
```

The installer validates the plugin, backs up `shell.json` if present and places Pomodoro next to the indicators. It copies the runtime files to `~/.config/omarchy/plugins/guerrii.pomodoro/` and refuses to overwrite an existing installation.

The plugin ID is `guerrii.pomodoro` on every machine. Keep `guerrii` as written, even if your username is different.

## Your first cycle

1. Hover over the **Stay Awake** group. An outlined tomato appears with the **Pomodoro Timer** tooltip. Click it to open the menu.
2. Choose a focus and break pair in minutes from **25 + 5**, **50 + 10**, **45 + 15** or **20 + 5**. Selecting a pair replaces the current session and leaves the timer stopped.
3. Press **Start**. You can close the menu and follow the countdown in the bar. A tomato with a clock marks an active focus session.
4. When time runs out, a notification appears and the icon changes to a palm tree. Press **Start** to begin your break. The next focus cycle will wait for you when the break ends.

| Paused | Custom duration |
| :---: | :---: |
| ![Paused timer with the Resume button](docs/pause.png) | ![Custom controls set to 35 minutes of focus and 8 minutes of rest before confirmation](docs/custom.png) |

- **Pause** stops either countdown. **Resume** continues where you left off.
- **Custom** lets you choose 1 to 99 minutes per phase. Click **−** or **+** to change one minute at a time, or right-click to change five. Confirm with **✓** or return to **Presets** to discard the changes.
- **Skip** moves to the next phase and waits. **Reset** returns to the first cycle with the default durations.

## Settings

These commands show the initial values. Change the durations to set your own defaults. If you have selected a pair, press **Reset** to return to the configured defaults.

```bash
omarchy bar set guerrii.pomodoro focusMinutes 25 --json
omarchy bar set guerrii.pomodoro shortMinutes 5 --json
omarchy bar set guerrii.pomodoro alwaysShow false --json
```

Set `alwaysShow` to `true` to keep the tomato visible while idle. With `false`, it follows the indicators in its section. If it cannot find a compatible group, it stays visible. To move it back next to the Omarchy indicators when the group is present, run

```bash
omarchy bar move guerrii.pomodoro --after omarchy.indicators
```

The plugin follows Omarchy's theme. All monitors share a single session. The timer counts time spent asleep, runs offline and keeps no history. Restarting the shell clears the session.

## Updates and removal

For an installation managed by `omarchy plugin add`, update with

```bash
omarchy plugin update guerrii.pomodoro
```

To uninstall, run the command below. To upgrade a local installation, remove the previous version and run `bash install.sh` from the new copy. Save any edits to the installed directory first.

```bash
omarchy plugin remove guerrii.pomodoro
```

## Development

Run these commands from the repository root to validate the manifest, run the Qt 6 tests and preview the widget in a test bar.

```bash
omarchy plugin validate .
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
omarchy agent look plugin .
```

The [manifest](manifest.json) defines the settings. The [timer](timer/core/Pomodoro.qml) runs independently of the [menu](PomodoroCard.qml). To install your fork alongside the original, replace `guerrii.pomodoro` with a unique ID such as `<username>.pomodoro` in the manifest, widget and installer. Substitute your public handle for `<username>`.

## Credits and license

The four presets were inspired by [binoymanoj's Pomodoro Timer](https://github.com/binoymanoj/pomodoro-omarchy). Icons come from [Nerd Fonts](https://www.nerdfonts.com/cheat-sheet).

[MIT License](LICENSE) · © 2026 guerrii
