# Contributing

Thanks for helping. usbpower is a single Python script with no dependencies, and it should stay that way.

## Reporting a problem

Open an issue using the bug report template, and include:

- your Mac model and macOS version (`sw_vers`, and **About This Mac**),
- your WhatCable version (`whatcable --version`),
- the output of `usbpower --no-color`, and what you expected instead.

Before you paste output, remove anything private: serial numbers, IP addresses and device names you'd rather not share.

## Changing the code

- Keep it standard-library only, and compatible with the Python 3.9 that ships with macOS.
- Keep it read-only. Never write SMC keys, system settings or phone settings.
- Say in the output whether a figure is measured or declared.
- Check your change on a real Mac: `./usbpower`, `./usbpower --no-color` and `./usbpower -w 1`.
- If the output changes, regenerate the screenshot:

  ```sh
  python3 - <<'PY' > /tmp/shot.ansi
  import os, pty, subprocess, sys
  m, s = pty.openpty(); p = subprocess.Popen(["./usbpower"], stdout=s, stderr=s); os.close(s)
  out = b""
  while True:
      try: d = os.read(m, 65536)
      except OSError: break
      if not d: break
      out += d
  sys.stdout.buffer.write(out)
  PY
  python3 scripts/ansi2svg.py < /tmp/shot.ansi > docs/screenshot.svg
  ```

- If you change `install.sh`, run `shellcheck -s sh install.sh`, and test it against a local release folder:

  ```sh
  mkdir -p /tmp/rel/latest/download && cp usbpower /tmp/rel/latest/download/
  (cd /tmp/rel/latest/download && shasum -a 256 usbpower > usbpower.sha256)
  USBPOWER_RELEASES=file:///tmp/rel USBPOWER_BIN_DIR=/tmp/bin sh install.sh --no-whatcable
  ```

- Add a line under `## [Unreleased]` in [CHANGELOG.md](CHANGELOG.md).

## Releasing

1. Set `__version__` in `usbpower`, and move the `[Unreleased]` notes in CHANGELOG.md under the new version.
2. Commit, then tag and push: `git tag vX.Y.Z && git push origin main vX.Y.Z`.
3. The release workflow checks that the tag matches `__version__`, then publishes the release
   with `usbpower` and `usbpower.sha256` attached. The installer picks it up straight away.
