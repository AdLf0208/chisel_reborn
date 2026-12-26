#!/usr/bin/env python3
"""Draw the port's four replacement pillar textures — original art, own pixels.

Review of chisel 0.2.75 (#4136) found two carried textures were recolours of Minecraft's
quartz pillar (`block/pillar/blackstone.png` = `quartz_pillar_side`, `blackstone_top.png` =
`quartz_pillar_top`), and a full scan of the carried tree found the same for
`block/pillar/nether_brick.png` / `nether_brick_top.png` (palette-swapped vanilla
`purpur_pillar_side` / `purpur_pillar_top` with a few pixels edited).

This generator replaces those four files with the port's own drawings in the same fluted /
brick-pillar style as the other carried pillar textures.  No Minecraft texture is read here:
every pixel comes from the palettes and the deterministic pattern rules below.

The output is deterministic: each PNG is an indexed-colour image written with stored
(uncompressed) deflate blocks, so the same palette and rules always give the same bytes, and
`--check` re-renders in memory and compares byte for byte.

    python3 tools/gen_assets.py            # write the four textures
    python3 tools/gen_assets.py --check    # exit 1 if any file differs from what it would write

Palette (blackstone, five shades; nether_brick, seven shades):

    a #1a161c  b #26212b  c #342e3a  d #433c4a  e #564e5e   (blackstone)
    a #160b0e  b #200f13  c #2c1419  d #38191e  e #462025
    f #562a2f  g #68373b                                    (nether_brick)
"""

from __future__ import annotations

import argparse
from pathlib import Path
import struct
import sys
import zlib

ROOT = Path(__file__).resolve().parents[1]
TEXTURES = ROOT / "assets" / "chisel" / "textures" / "block" / "pillar"

BLACKSTONE = {
    "a": (0x1A, 0x16, 0x1C),
    "b": (0x26, 0x21, 0x2B),
    "c": (0x34, 0x2E, 0x3A),
    "d": (0x43, 0x3C, 0x4A),
    "e": (0x56, 0x4E, 0x5E),
}
NETHER_BRICK = {
    "a": (0x16, 0x0B, 0x0E),
    "b": (0x20, 0x0F, 0x13),
    "c": (0x2C, 0x14, 0x19),
    "d": (0x38, 0x19, 0x1E),
    "e": (0x46, 0x20, 0x25),
    "f": (0x56, 0x2A, 0x2F),
    "g": (0x68, 0x37, 0x3B),
}


def blackstone_side() -> list[str]:
    """Two fluted panels split by a dark seam, with staggered 4-row joints and notches."""
    rows = []
    for y in range(16):
        row = [""] * 16
        for x in (0, 7, 8, 15):
            row[x] = "a"
        left = list("edccbb")
        right = list("edccbb")
        if y % 4 == 3:
            left = list("baaaab")
        else:
            if y % 4 == 0:
                left[2] = "e"
            elif y % 4 == 2:
                left[3] = "d"
            else:
                left[4] = "c"
        if y % 4 == 1:
            right = list("baaaab")
        else:
            if y % 4 == 0:
                right[3] = "d"
            elif y % 4 == 2:
                right[2] = "e"
            else:
                right[1] = "e"
        for i, ch in enumerate(left):
            row[1 + i] = ch
        for i, ch in enumerate(right):
            row[9 + i] = ch
        if y % 4 == 0:
            row[7], row[8] = "b", "a"
        elif y % 4 == 2:
            row[7], row[8] = "a", "b"
        rows.append("".join(row))
    return rows


def blackstone_top() -> list[str]:
    """Concentric bevels around a raised centre: the pillar's end face."""
    rows = []
    for y in range(16):
        row = []
        for x in range(16):
            d = min(x, y, 15 - x, 15 - y)
            if d == 0:
                ch = "a"
            elif d == 1:
                ch = "e" if (x == 1 or y == 1) and not (x == 14 or y == 14) else "b"
            elif d == 2:
                ch = "c"
                if x in (2, 13) and y in (2, 13):
                    ch = "e" if (x == 2 and y == 2) or (x == 13 and y == 13) else "b"
            elif d == 3:
                ch = "b"
            elif d == 4:
                ch = "d"
            elif d == 5:
                ch = "c"
            elif d == 6:
                ch = "d"
            else:
                ch = "e"
            row.append(ch)
        rows.append("".join(row))
    return rows


def nether_brick_side() -> list[str]:
    """Staggered 4-row brick courses between dark edge grooves."""
    rows = []
    for y in range(16):
        course = y // 4
        inner = y % 4
        row = []
        for x in range(16):
            if x in (0, 15):
                ch = "a" if inner != 1 else "b"
            else:
                if course % 2 == 0:
                    joint = x in (3, 11)
                else:
                    joint = x == 7
                if inner == 3:
                    ch = "a" if joint else "b"
                elif joint:
                    ch = "a"
                elif inner == 0:
                    ch = "g" if (x + course) % 5 == 0 else "f"
                elif inner == 1:
                    ch = "d" if (x * 3 + course) % 7 == 0 else "e"
                else:
                    ch = "c" if (x + course * 2) % 6 == 0 else "d"
            row.append(ch)
        rows.append("".join(row))
    return rows


def nether_brick_top() -> list[str]:
    """A square brick frame with joints around a recessed, raised-centre panel."""
    rows = []
    for y in range(16):
        row = []
        for x in range(16):
            d = min(x, y, 15 - x, 15 - y)
            if d == 0:
                ch = "a"
            elif d == 1:
                ch = "f" if (x == 1 or y == 1) and not (x == 14 or y == 14) else "c"
            elif d == 2:
                ch = "b" if (x in (4, 8, 11) or y in (4, 8, 11)) else "e"
            elif d == 3:
                ch = "d"
            elif d == 4:
                ch = "b"
            elif d == 5:
                ch = "e"
            elif d == 6:
                ch = "c"
            else:
                ch = "g"
            row.append(ch)
        rows.append("".join(row))
    return rows


def indexed_png(palette: dict[str, tuple[int, int, int]], rows: list[str]) -> bytes:
    """A 16x16 8-bit indexed PNG with stored deflate blocks: same input, same bytes."""
    if len(rows) != 16 or any(len(r) != 16 for r in rows):
        raise SystemExit("every texture grid must be 16x16")
    keys = list(palette)
    index = {k: i for i, k in enumerate(keys)}
    raw = bytearray()
    for row in rows:
        raw.append(0)  # filter: none
        for ch in row:
            if ch not in index:
                raise SystemExit(f"grid uses colour {ch!r} not in the palette")
            raw.append(index[ch])

    def chunk(kind: bytes, payload: bytes) -> bytes:
        return (
            struct.pack(">I", len(payload))
            + kind
            + payload
            + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)
        )

    plte = b"".join(bytes(rgb) for rgb in palette.values())
    data = bytes(raw)
    deflate = bytearray(b"\x78\x01")
    for start in range(0, len(data), 0xFFFF):
        block = data[start : start + 0xFFFF]
        final = 1 if start + 0xFFFF >= len(data) else 0
        deflate.append(final)
        deflate.extend(struct.pack("<HH", len(block), len(block) ^ 0xFFFF))
        deflate.extend(block)
    deflate.extend(struct.pack(">I", zlib.adler32(data) & 0xFFFFFFFF))
    header = struct.pack(">IIBBBBB", 16, 16, 8, 3, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"PLTE", plte)
        + chunk(b"IDAT", bytes(deflate))
        + chunk(b"IEND", b"")
    )


def build_files() -> dict[str, bytes]:
    return {
        "blackstone.png": indexed_png(BLACKSTONE, blackstone_side()),
        "blackstone_top.png": indexed_png(BLACKSTONE, blackstone_top()),
        "nether_brick.png": indexed_png(NETHER_BRICK, nether_brick_side()),
        "nether_brick_top.png": indexed_png(NETHER_BRICK, nether_brick_top()),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true",
                        help="re-render in memory and exit 1 if a file differs")
    args = parser.parse_args()
    files = build_files()
    problems = []
    for name, data in files.items():
        path = TEXTURES / name
        if args.check:
            if not path.is_file():
                problems.append(f"{name}: missing")
            elif path.read_bytes() != data:
                problems.append(f"{name}: on disk differs from the generated drawing")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
            print(f"wrote {path.relative_to(ROOT)} ({len(data)} B)")
    if problems:
        for problem in problems:
            print(problem, file=sys.stderr)
        return 1
    if args.check:
        print(f"gen_assets: {len(files)} replacement pillar textures match the generator")
    return 0


if __name__ == "__main__":
    sys.exit(main())
