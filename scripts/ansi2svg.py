#!/usr/bin/env python3
"""Render ANSI-coloured terminal text as an SVG "screenshot".

Usage: script -q /dev/null ./usbpower | python3 scripts/ansi2svg.py > docs/screenshot.svg

Handles the SGR codes usbpower uses (bold, dim, red, green, yellow, cyan).
Standard library only.
"""
import html
import re
import sys

FG = "#d4d4d4"
BG = "#1e1e1e"
COLOURS = {"31": "#f14c4c", "32": "#23d18b", "33": "#e5c07b", "36": "#29b8db"}
CHAR_W, LINE_H, PAD = 8.4, 18, 16
SGR = re.compile(r"\x1b\[([0-9;]*)m")


def spans(line):
    """(text, colour, bold, dim) runs for one line."""
    state = {"fg": None, "bold": False, "dim": False}
    pos, out = 0, []
    for m in SGR.finditer(line):
        if m.start() > pos:
            out.append((line[pos:m.start()], dict(state)))
        for code in (m.group(1) or "0").split(";"):
            if code in ("", "0"):
                state = {"fg": None, "bold": False, "dim": False}
            elif code == "1":
                state["bold"] = True
            elif code == "2":
                state["dim"] = True
            elif code in COLOURS:
                state["fg"] = COLOURS[code]
        pos = m.end()
    if pos < len(line):
        out.append((line[pos:], dict(state)))
    return out


def main():
    text = sys.stdin.read().replace("\r", "")
    text = re.sub(r"\x1b\[[HJ]", "", text)
    lines = text.rstrip("\n").split("\n")
    width = max(len(SGR.sub("", ln)) for ln in lines)
    w, h = int(width * CHAR_W + 2 * PAD), int(len(lines) * LINE_H + 2 * PAD + 24)
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
           f'<rect width="{w}" height="{h}" rx="8" fill="{BG}"/>',
           '<circle cx="20" cy="16" r="5" fill="#ff5f56"/><circle cx="36" cy="16" r="5" fill="#ffbd2e"/>'
           '<circle cx="52" cy="16" r="5" fill="#27c93f"/>',
           '<g font-family="SFMono-Regular,Menlo,Consolas,monospace" font-size="14" xml:space="preserve">']
    for i, line in enumerate(lines):
        y = PAD + 24 + i * LINE_H + 12
        parts, col = [], 0
        for chunk, st in spans(line):
            # Pin every run to its column so glyph-width differences (block
            # characters in fallback fonts) never shift the columns after it.
            attrs = [f'x="{PAD + col * CHAR_W:.1f}"', f'fill="{st["fg"] or FG}"']
            col += len(chunk)
            if st["bold"]:
                attrs.append('font-weight="bold"')
            if st["dim"]:
                attrs.append('fill-opacity="0.55"')
            body = html.escape(chunk).replace(" ", "\u00a0")
            parts.append(f'<tspan {" ".join(attrs)}>{body}</tspan>')
        out.append(f'<text x="{PAD}" y="{y}">{"".join(parts)}</text>')
    out.append("</g></svg>")
    print("\n".join(out))


if __name__ == "__main__":
    main()
