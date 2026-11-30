# MiniCal

A tiny calendar for the macOS menu bar.

The menu bar shows today's date (`dim. 29`). Click it to open a month calendar in the standard system panel, with the same translucent material as Control Center.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshot-dark.png">
    <img src="docs/screenshot-light.png" alt="MiniCal panel showing November 2026, today filled in blue and a selected day ringed" width="308">
  </picture>
</p>

## Features

- Month grid of six weeks, starting on Monday, with days from adjacent months greyed out.
- Today is filled with the system accent color; a clicked day gets a ring.
- Arrows switch months; clicking the month title jumps back to today.
- Follows light and dark mode and the accent color set in System Settings.
- Updates itself at midnight.
- No Dock icon, no window: it lives only in the menu bar.
- Registers itself as a login item on first launch.

## Requirements

- macOS 14 or later
- Swift 5.9 or later (the Xcode Command Line Tools are enough)

## Build and install

```sh
./build.sh
cp -R build/MiniCal.app ~/Applications/
open ~/Applications/MiniCal.app
```

`build.sh` compiles a release build, wraps it in an app bundle with `LSUIElement` set, and signs it ad hoc.

## Usage

- Open the calendar: click the date in the menu bar.
- Quit: open the calendar, then press ⌘Q.
- Stop launching at login: System Settings › General › Login Items.

## Project layout

```
Sources/MiniCal/MiniCalApp.swift    menu bar item, date label, login item
Sources/MiniCal/CalendarView.swift  month grid
build.sh                            builds build/MiniCal.app
```

## License

[MIT](LICENSE)
