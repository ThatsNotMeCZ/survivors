#!/usr/bin/env python3
"""Generate horizontally seamless 128x280 arena-rim-strip.png (7 biome rows x 40px)
quantized to Resurrect 64 palette for polar-mapped circular arena borders.
"""
from __future__ import annotations

import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAL_PATH = ROOT / "tools/pixelorama/resurrect-64.pal"
OUT_PNG = ROOT / "Godot/hermetic-rifts/assets/sprites/generated/env/arena-rim-strip.png"

INK = (12, 10, 13)


def load_palette(path: Path) -> list[tuple[int, int, int]]:
    colors: list[tuple[int, int, int]] = [INK]
    for line in path.read_text().splitlines()[3:]:
        parts = line.strip().split()
        if len(parts) == 3:
            colors.append((int(parts[0]), int(parts[1]), int(parts[2])))
    return colors


PALETTE = load_palette(PAL_PATH)


def nearest_pal(r: int, g: int, b: int) -> tuple[int, int, int]:
    best = PALETTE[0]
    best_d = 1 << 30
    for pr, pg, pb in PALETTE:
        d = (r - pr) ** 2 + (g - pg) ** 2 + (b - pb) ** 2
        if d < best_d:
            best_d = d
            best = (pr, pg, pb)
    return best


def hcol(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return nearest_pal(int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


THEMES: list[tuple[str, dict[str, tuple[int, int, int]]]] = [
    ("cinder", {
        "dark": hcol("#2e222f"),
        "mid": hcol("#3e3546"),
        "light": hcol("#625565"),
        "trim": hcol("#9e4539"),
        "glow": hcol("#f79617"),
        "hot": hcol("#f9c22b"),
    }),
    ("rime", {
        "dark": hcol("#323353"),
        "mid": hcol("#484a77"),
        "light": hcol("#9babB2"),
        "trim": hcol("#4d9be6"),
        "glow": hcol("#8fd3ff"),
        "hot": hcol("#ffffff"),
    }),
    ("glacial", {
        "dark": hcol("#2e222f"),
        "mid": hcol("#323353"),
        "light": hcol("#4d65b4"),
        "trim": hcol("#4d9be6"),
        "glow": hcol("#8fd3ff"),
        "hot": hcol("#ffffff"),
    }),
    ("foundry", {
        "dark": hcol("#2e222f"),
        "mid": hcol("#4c3e24"),
        "light": hcol("#676633"),
        "trim": hcol("#cd683d"),
        "glow": hcol("#fbb954"),
        "hot": hcol("#fbff86"),
    }),
    ("putrid", {
        "dark": hcol("#2e222f"),
        "mid": hcol("#374e4a"),
        "light": hcol("#547e64"),
        "trim": hcol("#165a4c"),
        "glow": hcol("#1ebc73"),
        "hot": hcol("#91db69"),
    }),
    ("aether", {
        "dark": hcol("#2e222f"),
        "mid": hcol("#45293f"),
        "light": hcol("#6b3e75"),
        "trim": hcol("#905ea9"),
        "glow": hcol("#a884f3"),
        "hot": hcol("#eaaded"),
    }),
    ("prima", {
        "dark": hcol("#2e222f"),
        "mid": hcol("#6e2727"),
        "light": hcol("#9e4539"),
        "trim": hcol("#b33831"),
        "glow": hcol("#f79617"),
        "hot": hcol("#f9c22b"),
    }),
]


def bayer4(x: int, y: int) -> float:
    mat = (
        0, 8, 2, 10,
        12, 4, 14, 6,
        3, 11, 1, 9,
        15, 7, 13, 5,
    )
    return mat[(y & 3) * 4 + (x & 3)] / 16.0


def write_png_rgba(path: Path, w: int, h: int, rows: list[bytearray]) -> None:
    def chunk(typ: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + typ + data + struct.pack(">I", zlib.crc32(typ + data) & 0xFFFFFFFF)

    raw = bytearray()
    for row in rows:
        raw.append(0)
        raw.extend(row)
    comp = zlib.compress(bytes(raw), 6)
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", ihdr))
        f.write(chunk(b"IDAT", comp))
        f.write(chunk(b"IEND", b""))


def main() -> int:
    W = 128
    ROW_H = 40
    H = ROW_H * len(THEMES)
    rows = [bytearray(b"\x00\x00\x00\x00" * W) for _ in range(H)]

    for r_idx, (_name, pal) in enumerate(THEMES):
        y0 = r_idx * ROW_H
        for y in range(ROW_H):
            for x in range(W):
                # Periodic along X (period 128 -> bricks of 32, studs of 64)
                wave = math.sin((x / W) * math.tau * 4.0)
                brick_x = x % 32
                stud_dx = ((x + 32) % 64) - 32
                stud_dy = y - 15

                r, g, b, a = 0, 0, 0, 0
                if y < 4:
                    # Inner floor drop-shadow bevel
                    alphas = (60, 110, 170, 230)
                    r, g, b, a = (*INK, alphas[y])
                elif y == 4:
                    r, g, b, a = (*INK, 255)
                elif y <= 7:
                    # Top bevel highlight along inner lip
                    col = pal["light"] if brick_x not in (0, 31) else pal["mid"]
                    r, g, b, a = (*col, 255)
                elif y <= 23:
                    # Carved stone parapet with periodic masonry & rune medallions
                    col = pal["mid"]
                    if brick_x == 0:
                        col = INK
                    elif brick_x == 1:
                        col = pal["light"]
                    elif brick_x == 31:
                        col = pal["dark"]
                    elif y in (10, 20):
                        col = pal["trim"] if (x % 8) < 6 else pal["dark"]
                    elif abs(stud_dx) <= 4 and abs(stud_dy) <= 4:
                        d = abs(stud_dx) + abs(stud_dy)
                        if d == 5 or (abs(stud_dx) == 4 and abs(stud_dy) == 4):
                            col = INK
                        elif d <= 1:
                            col = pal["hot"]
                        elif d <= 3:
                            col = pal["glow"]
                        else:
                            col = pal["trim"]
                    elif ((x * 7 + y * 13) % 19) == 0:
                        col = pal["dark"]
                    r, g, b, a = (*col, 255)
                elif y <= 27:
                    # Outer stepped ledge
                    col = pal["dark"] if brick_x != 0 else INK
                    if y == 24:
                        col = pal["trim"] if (x % 16) < 12 else pal["dark"]
                    r, g, b, a = (*col, 255)
                else:
                    # Jagged outer cliff dithering into void
                    cliff_depth = 30.0 + wave * 1.8 + math.cos((x / W) * math.tau * 8.0) * 1.2
                    if y <= cliff_depth:
                        r, g, b, a = (*INK, 255)
                    else:
                        t = min(1.0, max(0.0, (y - cliff_depth) / 8.0))
                        if t < bayer4(x, y):
                            r, g, b, a = (*pal["dark"], 200)
                        else:
                            r, g, b, a = (0, 0, 0, 0)

                off = x * 4
                rows[y0 + y][off : off + 4] = bytes((r, g, b, a))

    write_png_rgba(OUT_PNG, W, H, rows)
    print(f"Wrote {OUT_PNG} ({W}x{H})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
