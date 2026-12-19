# Security

## What usbpower touches

usbpower is read-only. It runs as your user, with no `sudo`, and:

- reads the IOKit registry (`ioreg`) and `system_profiler`,
- opens the AppleSMC user client and only **reads** keys (SMC commands 9 "key info" and 5 "read").
  It never sends the write command,
- runs the WhatCable CLI with `--json`,
- runs `adb shell` with read-only commands (`cat` under `/sys/class/power_supply`, `getprop`, `dumpsys usb`),
- runs `ps` to name a charge-limiter app if one is running.

usbpower itself makes no network requests, and it writes no files.

## Reporting a vulnerability

Please report security problems privately through
[GitHub's private vulnerability reporting](https://github.com/freefaler/usbpower/security/advisories/new),
not in a public issue.

## The installer

`install.sh` downloads usbpower from this repository's GitHub releases over HTTPS,
and installs it only if its SHA-256 checksum matches the `usbpower.sha256` published with the release.
If WhatCable is missing and you agree, it installs it through Homebrew,
or downloads `WhatCable.zip` from WhatCable's GitHub releases and installs it only if
`codesign` verifies the app and its signing team is WhatCable's developer (`M4RUJ7W6MP`).
It never uses `sudo`.
