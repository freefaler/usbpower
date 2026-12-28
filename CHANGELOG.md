# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- `install.sh`: a one-line installer that downloads the latest release, checks its SHA-256 checksum,
  offers to install WhatCable (through Homebrew, or a signature-checked download) and prints PATH help.
  Running it again updates usbpower; `--uninstall` removes it.
- Releases now carry `usbpower` and `usbpower.sha256` as assets, built by a GitHub Actions workflow on each `v*` tag.
- Per port: the Thunderbolt devices in order (`Chain`), each monitor's mode and verdict (`Display`),
  and WhatCable's cable warnings.

### Fixed

- `Input now` and `Mac uses` are live. They came from the battery record, which macOS refreshes
  about once a minute, so watch mode repeated the same figure. They now come from the SMC power sensors,
  with the battery record as the fallback.
- Device current is back on macOS 26, where `system_profiler SPUSBDataType` is empty. It now falls back to
  `SPUSBHostDataType`, which reports only the current allocated to each device, so there is no bar.
- Watch mode no longer fills the scrollback when its output is taller than the window. It runs full screen,
  ↑/↓ scroll and `q` quits.

## [0.1.0] - 2026-12-19

### Added

- Power in: every USB-PD charger offer with its voltage steps and port, and the offer in use.
- Live input power, Mac load, battery flow and headroom.
- Battery charge state with a reason, read from the SMC (read-only): full,
  macOS charge limit, macOS hold, charge-limiter app, input inhibited, weak charger.
- Charging bottleneck for the Mac: charger, cable, port or the Mac itself.
- Per-port cable rating, data-link verdict and the device tree with declared power budgets.
- Link-speed badges and data-speed notes per device, including USB 2 links on faster ports.
- Android phones over adb (USB or wireless): live input, USB-PD offer, battery flow,
  temperature, Type-C roles and what limits charging.
- Watch mode (`-w`) with an event log: plug-ins, unplugs, drop-and-return,
  connection glitches and overcurrent.
- `scripts/ansi2svg.py` to regenerate the README screenshot.

[Unreleased]: https://github.com/freefaler/usbpower/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/freefaler/usbpower/releases/tag/v0.1.0
