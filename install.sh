#!/bin/sh
# Install or update usbpower, and WhatCable if it's missing.
#
#   curl -fsSL https://raw.githubusercontent.com/freefaler/usbpower/main/install.sh | sh
#
# Options (after `sh -s --` when piped):
#   --version vX.Y.Z   install that release instead of the latest
#   --no-whatcable     don't offer to install WhatCable
#   --yes              install WhatCable without asking
#   --uninstall        remove usbpower (WhatCable stays)
#
# Environment:
#   USBPOWER_BIN_DIR   where to put usbpower (default ~/.local/bin)
#   USBPOWER_RELEASES  where releases are downloaded from (for testing)
#
# Running it again updates usbpower in place.

set -eu

REPO="freefaler/usbpower"
BIN_DIR="${USBPOWER_BIN_DIR:-$HOME/.local/bin}"
RELEASES="${USBPOWER_RELEASES:-https://github.com/$REPO/releases}"
WHATCABLE_ZIP="https://github.com/darrylmorley/whatcable/releases/latest/download/WhatCable.zip"
WHATCABLE_TEAM="M4RUJ7W6MP"   # Darryl Morley's Developer ID

version=""
whatcable="ask"
action="install"

if [ -t 2 ] && [ -z "${NO_COLOR:-}" ]; then b=$(printf '\033[1m'); y=$(printf '\033[33m'); r=$(printf '\033[31m'); n=$(printf '\033[0m'); else b=; y=; r=; n=; fi
say()  { printf '%s\n' "$*"; }
step() { printf '%s==>%s %s\n' "$b" "$n" "$*" >&2; }
warn() { printf '%swarning:%s %s\n' "$y" "$n" "$*" >&2; }
die()  { printf '%serror:%s %s\n' "$r" "$n" "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --version)      [ $# -ge 2 ] || die "--version needs a tag, such as v0.1.0"; version="$2"; shift ;;
    --no-whatcable) whatcable="no" ;;
    --yes|-y)       whatcable="yes" ;;
    --uninstall)    action="uninstall" ;;
    -h|--help)      say "usage: install.sh [--version vX.Y.Z] [--no-whatcable] [--yes] [--uninstall]"; exit 0 ;;
    *)              die "unknown option: $1" ;;
  esac
  shift
done

target="$BIN_DIR/usbpower"

# A symlink means a git checkout (or a package manager) owns usbpower. Leave it alone.
if [ -L "$target" ]; then
  die "$target is a symlink to $(readlink "$target"). Update that checkout with git pull instead."
fi

if [ "$action" = "uninstall" ]; then
  if [ -f "$target" ] && grep -q 'usbpower' "$target" 2>/dev/null; then
    rm -f "$target"
    say "Removed $target. WhatCable is still in /Applications; move it to the Trash to remove it."
  else
    say "usbpower isn't installed in $BIN_DIR."
  fi
  exit 0
fi

# --- checks -----------------------------------------------------------------

[ "$(uname -s)" = "Darwin" ] || die "usbpower only runs on macOS."
[ "$(uname -m)" = "arm64" ] || warn "usbpower is tested on Apple Silicon only. On an Intel Mac, some readings may be missing."

# /usr/bin/python3 is a stub until the Command Line Tools are installed; running it would open a dialog.
if ! command -v python3 >/dev/null 2>&1 \
   || { [ "$(command -v python3)" = "/usr/bin/python3" ] && ! xcode-select -p >/dev/null 2>&1; }; then
  die "Python 3 isn't installed. Run: xcode-select --install   then run this installer again."
fi
python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' \
  || die "usbpower needs Python 3.9 or newer; $(command -v python3) is $(python3 -V 2>&1)."

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT INT TERM

# --- usbpower ---------------------------------------------------------------

if [ -n "$version" ]; then
  url="$RELEASES/download/$version"
else
  url="$RELEASES/latest/download"
fi

step "Downloading usbpower ${version:-(latest release)}"
curl -fsSL --retry 2 -o "$tmp/usbpower" "$url/usbpower" \
  || die "download failed: $url/usbpower"
curl -fsSL --retry 2 -o "$tmp/usbpower.sha256" "$url/usbpower.sha256" \
  || die "download failed: $url/usbpower.sha256"

expected="$(awk '{print $1; exit}' "$tmp/usbpower.sha256")"
actual="$(shasum -a 256 "$tmp/usbpower" | awk '{print $1}')"
[ "$expected" = "$actual" ] || die "checksum mismatch: expected $expected, got $actual."

chmod +x "$tmp/usbpower"
new_version="$(python3 "$tmp/usbpower" --version 2>/dev/null)" \
  || die "the downloaded file doesn't run. Nothing was installed."

old_version=""
[ -f "$target" ] && old_version="$(python3 "$target" --version 2>/dev/null || true)"

mkdir -p "$BIN_DIR"
mv -f "$tmp/usbpower" "$target"
if [ -z "$old_version" ]; then
  say "Installed $new_version to $target"
elif [ "$old_version" = "$new_version" ]; then
  say "$new_version was already installed; reinstalled it to $target"
else
  say "Updated ${old_version#usbpower } → ${new_version#usbpower } in $target"
fi

# --- WhatCable ----------------------------------------------------------------

have_whatcable() {
  [ -x /Applications/WhatCable.app/Contents/Helpers/whatcable ] || command -v whatcable >/dev/null 2>&1
}

install_whatcable() {
  step "Downloading WhatCable"
  curl -fsSL --retry 2 -o "$tmp/WhatCable.zip" "$WHATCABLE_ZIP" || { warn "WhatCable download failed."; return 1; }
  ditto -x -k "$tmp/WhatCable.zip" "$tmp/wc" || { warn "couldn't unpack WhatCable.zip."; return 1; }
  app="$tmp/wc/WhatCable.app"
  [ -d "$app" ] || { warn "WhatCable.zip has no WhatCable.app inside."; return 1; }

  # Only install it if Apple accepts the signature and it's signed by WhatCable's developer.
  codesign --verify --deep --strict "$app" 2>/dev/null || { warn "WhatCable's signature doesn't verify; not installing it."; return 1; }
  team="$(codesign -dv "$app" 2>&1 | sed -n 's/^TeamIdentifier=//p')"
  [ "$team" = "$WHATCABLE_TEAM" ] || { warn "WhatCable is signed by team '$team', expected $WHATCABLE_TEAM; not installing it."; return 1; }

  dest="/Applications"
  [ -w "$dest" ] || { dest="$HOME/Applications"; mkdir -p "$dest"; }
  ditto "$app" "$dest/WhatCable.app"
  say "Installed WhatCable to $dest/WhatCable.app"
  if [ "$dest" != "/Applications" ]; then
    warn "usbpower looks for WhatCable in /Applications. Move it there, or run: ln -s \"$dest/WhatCable.app/Contents/Helpers/whatcable\" \"$BIN_DIR/whatcable\""
  fi
}

if have_whatcable; then
  :
elif [ "$whatcable" = "no" ]; then
  warn "WhatCable isn't installed. usbpower needs it for port and cable details: https://github.com/darrylmorley/whatcable"
else
  if [ "$whatcable" = "ask" ]; then
    # Piped into sh, stdin is the script, so ask on the terminal.
    if [ -r /dev/tty ] && { : </dev/tty; } 2>/dev/null; then
      printf 'usbpower needs WhatCable (free, MIT) for port and cable details. Install it now? [Y/n] ' >/dev/tty
      read -r reply </dev/tty || reply="n"
      case "$reply" in [nN]*) whatcable="no" ;; *) whatcable="yes" ;; esac
    else
      whatcable="no"
    fi
  fi
  if [ "$whatcable" = "yes" ]; then
    if command -v brew >/dev/null 2>&1; then
      step "brew install --cask whatcable"
      brew install --cask whatcable || warn "brew couldn't install WhatCable."
    else
      install_whatcable || true
    fi
  fi
  have_whatcable || warn "WhatCable isn't installed. Get it from https://github.com/darrylmorley/whatcable or run: brew install --cask whatcable"
fi

# --- PATH -------------------------------------------------------------------

case ":$PATH:" in
  *":$BIN_DIR:"*) say "Run: usbpower" ;;
  *)
    # shellcheck disable=SC2088  # printed for the user to paste, so keep the ~
    case "${SHELL:-}" in
      */zsh)  rc="~/.zshrc" ;;
      */bash) rc="~/.bash_profile" ;;
      */fish) rc="" ;;
      *)      rc="~/.profile" ;;
    esac
    say ""
    say "$BIN_DIR isn't on your PATH yet."
    if [ -n "$rc" ]; then
      say "Add it, then open a new terminal:  echo 'export PATH=\"$BIN_DIR:\$PATH\"' >> $rc"
    else
      say "Add it, then open a new terminal:  fish_add_path $BIN_DIR"
    fi
    say "Or run it now with: $target"
    ;;
esac
