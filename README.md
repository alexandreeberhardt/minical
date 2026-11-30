# MiniCal

A tiny calendar for the macOS menu bar.

The menu bar shows today's date (`dim. 29`). Click it to open a month calendar in the standard system panel, with the same translucent material as Control Center.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshot-dark.png">
    <img src="docs/screenshot-light.png" alt="MiniCal panel open under its menu bar item, showing November 2026" width="600">
  </picture>
</p>

## Features

- Month grid of six weeks, with days from adjacent months greyed out.
- Today is filled with the accent color; a clicked day gets a ring.
- Arrows switch months; clicking the month title jumps back to today.
- Follows light and dark mode.
- Settings window with a live preview of the panel and the menu bar.
- Interface in English or French, following the system language.
- Optional: events from the macOS calendars, with a dot under each busy day and the list of the selected day under the grid. Off by default; macOS asks for calendar access only when you turn it on.
- Updates itself at midnight.
- No Dock icon, no window: it lives only in the menu bar.
- Registers itself as a login item on first launch.

## Requirements

- macOS 14 or later
- Swift 5.9 or later (the Xcode Command Line Tools are enough)

## Download

Grab `MiniCal.zip` from the [latest release](https://github.com/alexandreeberhardt/minical/releases/latest), unzip it and move `MiniCal.app` to `/Applications`.

The app is not notarized, so macOS blocks it the first time with "Apple could not verify MiniCal". Click Done, then open System Settings › Privacy & Security and click Open Anyway. Or run:

```sh
xattr -dr com.apple.quarantine /Applications/MiniCal.app
```

## Build from source

```sh
./build.sh
cp -R build/MiniCal.app ~/Applications/
open ~/Applications/MiniCal.app
```

`build.sh` compiles a release build, wraps it in an app bundle with `LSUIElement` set, and signs it ad hoc.

## Usage

- Open the calendar: click the date in the menu bar.
- Open settings or quit: right-click the date in the menu bar.

## Customization

Everything below changes in the settings window and shows up immediately in its preview.

<p align="center">
  <img src="docs/settings.png" alt="MiniCal settings window, with a live preview of the panel on the left and the options on the right" width="720">
</p>

- Menu bar text: `dim. 29`, `29 nov.`, `dim. 29 nov.`, the week number, an icon, or any date format.
- Presets: Default, Google, Minimal and Soft, in one click.
- Accent color: the macOS one, a palette, or any color.
- How today and the selected day are marked.
- Size, transparency (glass, frosted, opaque) and font (SF Pro, rounded, monospaced).
- First day of the week and week numbers.
- Calendar language: the system one, or English, French, Spanish, German, Italian or Portuguese.
- Calendar events.
- Launch at login.

Run `open MiniCal.app --args --settings` to open the settings window at launch.

## Project layout

```
Sources/MiniCal/MiniCalApp.swift    menu bar item and first-launch setup
Sources/MiniCal/AppDelegate.swift   right-click menu and settings window
Sources/MiniCal/CalendarView.swift  month grid
Sources/MiniCal/SettingsView.swift  settings with live preview
Sources/MiniCal/Preferences.swift   setting keys, options and presets
Sources/MiniCal/EventStore.swift    reads events once calendar access is granted
Sources/MiniCal/MenuBarLabel.swift  text or icon shown in the menu bar
Resources/*.lproj                   interface translations
build.sh                            builds build/MiniCal.app
release.sh                          builds a universal app and zips it
```

## License

[MIT](LICENSE)
