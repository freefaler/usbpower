# Security

## What usbpower touches

usbpower is read-only. It runs as your user, with no `sudo`, and:

- reads the IOKit registry (`ioreg`) and `system_profiler`,
- opens the AppleSMC user client and only **reads** keys (SMC commands 9 "key info" and 5 "read").
  It never sends the write command,
- runs the WhatCable CLI with `--json`,
- runs `adb shell` with read-only commands (`cat` under `/sys/class/power_supply`, `getprop`, `dumpsys usb`),
- runs `ps` to name a charge-limiter app if one is running.

It makes no network requests, and it writes no files.

## Reporting a vulnerability

Please report security problems privately to the repository owner,
or through GitHub's private vulnerability reporting once the repository is public,
rather than in a public issue.
