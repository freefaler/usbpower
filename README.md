<div align="center">

# usbpower

**See where every watt and every bit goes on your Mac's USB-C ports.**

One command shows which charger is powering your Mac, why the battery is or isn't charging,
what each port, cable and device can do, and what is holding your charging speed or data speed back.

![macOS](https://img.shields.io/badge/macOS-Apple%20Silicon-black?logo=apple)
![Python](https://img.shields.io/badge/python-3.9%2B-3776AB?logo=python&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-none-brightgreen)
![License](https://img.shields.io/badge/license-MIT-blue)

<img src="docs/screenshot.svg" alt="usbpower output: charger offers, live power in, battery state, and a per-port device tree with power and data-speed verdicts" width="900">

</div>

## Why

- **"Why isn't my Mac charging?"** usbpower reads the Mac's own charge controller and tells you:
  battery full, macOS charge limit, Optimised Battery Charging, a charge-limiter app such as AlDente,
  or a charger that's too weak.
- **"Why does my phone charge so slowly on this dock?"** It shows what the port offers,
  what the phone actually draws, and which one is the limit.
- **"Why is this device stuck at USB 2?"** It spots devices on a USB 2 link that's plugged into
  a 10 Gb/s port, and says whether the cause is the cable or the device.

## Features

- **Power in.** Every USB-PD offer from every charger, with its voltage steps, the port it's on,
  and which offer is in use.
- **Live power.** What comes in from the charger, what the Mac uses, how much goes into or out of the battery,
  and how much headroom is left.
- **Charge state with a reason.** `charging`, `on hold`, `full`, `on battery`, and why.
- **Charging bottleneck.** The charger, the cable, the port or the Mac itself, whichever is the lowest.
- **Ports and devices.** Each USB-C port's cable rating, its data link,
  and the full device tree behind it (hubs and docks included), with each device's declared power budget.
- **Data-speed verdicts.** A link-speed badge on every device. A note when a device runs slower
  than its port allows, and a note when a monitor's video takes the fast lanes.
- **Android phones over adb.** Live voltage, current and watts from the phone itself, the USB-PD offer it sees,
  battery flow and temperature, and what limits its charging. Works over USB or wireless debugging.
- **Watch mode.** Refreshes in place, full screen, and scrolls with the arrow keys. It logs plug-ins, unplugs, devices that drop and come back,
  connection glitches and overcurrent events.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/freefaler/usbpower/main/install.sh | sh
```

Then run `usbpower`.

The installer:

1. downloads the latest release of `usbpower` into `~/.local/bin`
   and checks it against the release's SHA-256 checksum,
2. offers to install [WhatCable](https://github.com/darrylmorley/whatcable), which usbpower needs for port and cable details.
   With Homebrew it runs `brew install --cask whatcable`. Without it, it downloads `WhatCable.zip`
   and installs it only if the app is signed by WhatCable's developer and the signature verifies,
3. tells you how to add `~/.local/bin` to your PATH if it isn't there yet.

It needs no `sudo`, and it uses the Python 3 that comes with macOS.
To read the installer before you run it, open [install.sh](install.sh).

Options go after `sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/freefaler/usbpower/main/install.sh | sh -s -- --version v0.1.0
```

| Option | What it does |
| --- | --- |
| `--version vX.Y.Z` | Install that release instead of the latest. |
| `--no-whatcable` | Don't offer to install WhatCable. |
| `--yes` | Install WhatCable without asking, for scripts. |
| `--uninstall` | Remove usbpower. WhatCable stays. |
| `USBPOWER_BIN_DIR=…` | Install somewhere other than `~/.local/bin`, for example `curl … \| USBPOWER_BIN_DIR=~/bin sh`. |

**Update:** run the install command again. It replaces usbpower with the latest release.

**Uninstall:** `rm ~/.local/bin/usbpower`, or run the installer with `--uninstall`.

<details>
<summary>Install by hand</summary>

```sh
# WhatCable: brew install --cask whatcable
#   or download WhatCable.zip from https://github.com/darrylmorley/whatcable/releases/latest and move it to /Applications

mkdir -p ~/.local/bin
curl -fsSL -o ~/.local/bin/usbpower https://github.com/freefaler/usbpower/releases/latest/download/usbpower
chmod +x ~/.local/bin/usbpower
```

</details>

<details>
<summary>Run from a git checkout</summary>

```sh
git clone https://github.com/freefaler/usbpower.git ~/src/usbpower
ln -s ~/src/usbpower/usbpower ~/.local/bin/usbpower
```

Update with `git -C ~/src/usbpower pull`. The installer leaves a symlinked usbpower alone.

</details>

## Usage

```text
usbpower              one snapshot
usbpower -w [SEC]     watch mode: refresh every SEC seconds (default 2); ↑/↓ scroll, q or Ctrl+C to stop
usbpower --no-color   plain text, for logs and pipes
usbpower --version    print the version
usbpower -h           help
```

## Reading the output

| Line | What it means |
| --- | --- |
| `Offer N … ◀ in use` | A USB-PD charger's best offer. The steps are every voltage/current pair it advertises. The Mac charges from one port at a time. |
| `Input now` / `Mac uses` | Live power from the SMC sensors. Each sensor averages on its own, so the two can differ for a moment. The bar is scaled to the offer in use. |
| `Battery … into battery` | Battery flow from the battery controller, which macOS updates about once a minute. |
| `Battery … on hold` | The battery isn't charging; the grey line below says why. |
| `Limit` | The lowest of charger offer, cable rating and port maximum, then how much of it the Mac actually takes. |
| `Cable` | The cable's e-marker rating. Without an e-marker, assume 3 A / 60 W. A ⚠ line appears when WhatCable has a warning about the cable's data. |
| `Chain` | The Thunderbolt devices on the port, nearest first. A branch gets its own line. |
| `Data` | The port's data link: full speed, held back, or USB 2 only because video takes the fast lanes. |
| `Display` | Each monitor on the port, its current mode, and whether something holds the picture back. |
| `• device [10G]  ████ 896/900 mA` | The device's link speed and the power it **declares** it needs against what the port allows, at 5 V. |
| `• device [480M]  500 mA allocated` | The same line on macOS 26, which reports only the current it allocates to the device. |
| `data` under a device | Why the device is slower than its port. |
| `live in` / `port` / `limit` under a phone | Readings from the phone over adb. These are **measured**, not declared. |

Bars are green below 90 %, yellow up to 100 % and red above.

> **Measured or declared?** Mac input, load, battery flow and phone figures are measurements.
> The figures for devices behind a port are budgets: what the devices declare, or on macOS 26 what macOS allocates to them.
> macOS on Apple Silicon laptops has no per-port meter for what each downstream device actually draws.

## Android phones

1. Turn on **Developer options → USB debugging**. **Wireless debugging** works too.
2. Install `adb` (Android platform-tools) and accept the prompt on the phone.
3. Run `usbpower`. The phone's lines appear under it in the device tree.
   If it's only reachable over Wi-Fi, they appear in a section of their own.

usbpower only reads `/sys/class/power_supply` and `dumpsys usb` on the phone. It never changes a setting.

## How it works

| Source | What usbpower takes from it |
| --- | --- |
| [WhatCable](https://github.com/darrylmorley/whatcable) CLI (`--json`) | Ports, cables (e-markers), the Thunderbolt chain, the device tree, data-link and display verdicts |
| `ioreg` AppleSmartBattery | Charger offers, the offer in use, battery power, each port's maximum power. Also input and load when the SMC sensors can't be read |
| `ioreg` port controllers | Per-port plug, connection and overcurrent counters (watch mode) |
| AppleSMC (read-only) | Live input and system load; live charge keys: charger present, battery full, charge limit, inhibit flags |
| `system_profiler SPUSBDataType` | Each device's declared current and the current its port allows |
| `system_profiler SPUSBHostDataType` (macOS 26) | The current macOS allocates to each device |
| `adb` | Phone readings |

Everything is read-only. usbpower never writes SMC keys, system settings or phone settings.
See [SECURITY.md](SECURITY.md).

## Limitations

- **No measured draw for devices behind a port.** See the note above. WhatCable can read measured per-port output
  on Macs that publish it; Apple Silicon laptops on macOS 15 don't.
- **Charge-limiter detection relies on an unofficial key.** `CHTE` is the SMC key charge-limiter apps use
  to pause charging. Its meaning comes from those tools, not from Apple.
  usbpower names the app when it finds a known one running (AlDente, BatFi, Battery Toolkit, batt).
- **Identical chargers.** Each charger offer is matched to its port by the far end's vendor and product ID.
  Two identical monitors are told apart by port order.
- **Phones can't report their own USB speed** without root, so a phone on a USB 2 link
  gets the possible causes rather than one cause.

## Requirements

- macOS on Apple Silicon. Tested on macOS 15 and macOS 26 with an M1 Max.
- Python 3.9 or newer. The one that ships with macOS is enough; no packages are needed.
- [WhatCable](https://github.com/darrylmorley/whatcable) 1.5 or newer in `/Applications`,
  or `whatcable` on your PATH.
- Optional: `adb` for phone readings.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `WhatCable not found` | Run `brew install --cask whatcable`, or run the installer again and answer yes. WhatCable must be in `/Applications`, or its CLI (`WhatCable.app/Contents/Helpers/whatcable`) on your PATH. |
| No phone lines | Run `adb devices`. The phone must be listed as `device`, not `unauthorized` or `offline`. |
| Phone charges but never appears on USB | It's charging without a data connection. Try another cable, and check the phone's USB mode. |
| `Battery … SMC unreadable` | The SMC couldn't be opened. usbpower falls back to the battery record, which can lag up to a minute, for the charge state, input and load. |

## Contributing

Bug reports with your Mac model, macOS version and `usbpower --no-color` output are the most useful thing.
See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). usbpower ports logic from WhatCable (MIT); see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Acknowledgements

[WhatCable](https://github.com/darrylmorley/whatcable) by Darryl Morley does the hard work of reading
USB-C ports, cables and Thunderbolt links. usbpower's charge-state logic, SMC read layout,
fault-counter rules and charging and data-speed diagnostics follow WhatCable's.
