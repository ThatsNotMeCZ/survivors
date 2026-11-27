#!/usr/bin/env python3
"""Extract 4 unused authored 3/4 top-down props from tools/pixelorama/world_ref.jpeg
and build 4 biome-native 3/4 top-down variants strictly in Resurrect 64 + #000000,
packing all 8 into assets/sprites/env/atlas.png + atlas.json.
"""
from __future__ import annotations

import collections
import json
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAL_PATH = ROOT / "tools/pixelorama/resurrect-64.pal"
ATLAS_PNG = ROOT / "Godot/hermetic-rifts/assets/sprites/env/atlas.png"
ATLAS_JSON = ROOT / "Godot/hermetic-rifts/assets/sprites/env/atlas.json"
SCRATCH = Path("/Users/thatsnotmac/.gemini/antigravity/brain/aad573ad-f96a-4c3e-b91b-24e3bc0edaf3/scratch")
WORLD_REF_PNG = SCRATCH / "world_ref.png"


def load_palette(path: Path) -> list[tuple[int, int, int]]:
    colors: list[tuple[int, int, int]] = [(0, 0, 0)]
    for line in path.read_text().splitlines()[3:]:
        parts = line.strip().split()
        if len(parts) == 3:
            colors.append((int(parts[0]), int(parts[1]), int(parts[2])))
    return colors


PALETTE = load_palette(PAL_PATH)
_PAL_CACHE: dict[tuple[int, int, int], tuple[int, int, int]] = {}


def quantize_rgb(r: int, g: int, b: int) -> tuple[int, int, int]:
    if r < 26 and g < 26 and b < 26:
        return (0, 0, 0)
    key = (r >> 2, g >> 2, b >> 2)
    cached = _PAL_CACHE.get(key)
    if cached is not None:
        return cached
    best = PALETTE[0]
    best_d = 1 << 30
    for pr, pg, pb in PALETTE:
        dr, dg, db = r - pr, g - pg, b - pb
        d = 2 * dr * dr + 4 * dg * dg + 3 * db * db
        if d < best_d:
            best_d = d
            best = (pr, pg, pb)
    _PAL_CACHE[key] = best
    return best


def read_png_rgba(path: Path) -> tuple[int, int, list[bytearray]]:
    data = path.read_bytes()
    pos = 8
    idat = bytearray()
    w = h = bit = ctype = 0
    while pos < len(data):
        ln, typ = struct.unpack(">I4s", data[pos : pos + 8])
        chunk = data[pos + 8 : pos + 8 + ln]
        pos += 12 + ln
        if typ == b"IHDR":
            w, h, bit, ctype, *_ = struct.unpack(">IIBBBBB", chunk)
        elif typ == b"IDAT":
            idat.extend(chunk)
        elif typ == b"IEND":
            break
    raw = zlib.decompress(bytes(idat))
    bpp = {6: 4, 2: 3}[ctype]
    stride = w * bpp
    rows: list[bytearray] = []
    idx = 0
    prev = bytearray(stride)
    for _ in range(h):
        ft = raw[idx]
        idx += 1
        row = bytearray(raw[idx : idx + stride])
        idx += stride
        if ft == 1:
            for i in range(bpp, stride):
                row[i] = (row[i] + row[i - bpp]) & 0xFF
        elif ft == 2:
            for i in range(stride):
                row[i] = (row[i] + prev[i]) & 0xFF
        elif ft == 3:
            for i in range(stride):
                a = row[i - bpp] if i >= bpp else 0
                row[i] = (row[i] + ((a + prev[i]) >> 1)) & 0xFF
        elif ft == 4:
            for i in range(stride):
                a = row[i - bpp] if i >= bpp else 0
                b = prev[i]
                c = prev[i - bpp] if i >= bpp else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                row[i] = (row[i] + pr) & 0xFF
        prev = row
        if bpp == 4:
            rows.append(row)
        else:
            rgba = bytearray(w * 4)
            for x in range(w):
                rgba[x * 4] = row[x * 3]
                rgba[x * 4 + 1] = row[x * 3 + 1]
                rgba[x * 4 + 2] = row[x * 3 + 2]
                rgba[x * 4 + 3] = 255
            rows.append(rgba)
    return w, h, rows


def write_png_rgba(path: Path, w: int, h: int, rows: list[bytearray]) -> None:
    def chunk(typ: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + typ + data + struct.pack(">I", zlib.crc32(typ + data) & 0xFFFFFFFF)

    raw = bytearray()
    for row in rows:
        raw.append(0)
        raw.extend(row)
    comp = zlib.compress(bytes(raw), 6)
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    with path.open("wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", ihdr))
        f.write(chunk(b"IDAT", comp))
        f.write(chunk(b"IEND", b""))


def is_white_bg(r: int, g: int, b: int) -> bool:
    return r > 228 and g > 228 and b > 228


def crop_white_bg(rows: list[bytearray], x0: int, y0: int, x1: int, y1: int) -> tuple[int, int, list[bytearray]]:
    cw = x1 - x0
    ch = y1 - y0
    sub = [bytearray(rows[y][x0 * 4 : x1 * 4]) for y in range(y0, y1)]
    visited = [bytearray(cw) for _ in range(ch)]
    q: collections.deque[tuple[int, int]] = collections.deque()

    def seed(sx: int, sy: int) -> None:
        if visited[sy][sx]:
            return
        off = sx * 4
        if is_white_bg(sub[sy][off], sub[sy][off + 1], sub[sy][off + 2]):
            visited[sy][sx] = 1
            q.append((sx, sy))

    for x in range(cw):
        seed(x, 0)
        seed(x, ch - 1)
    for y in range(ch):
        seed(0, y)
        seed(cw - 1, y)

    while q:
        cx, cy = q.popleft()
        sub[cy][cx * 4 : cx * 4 + 4] = b"\x00\x00\x00\x00"
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = cx + dx, cy + dy
            if 0 <= nx < cw and 0 <= ny < ch and not visited[ny][nx]:
                off = nx * 4
                if is_white_bg(sub[ny][off], sub[ny][off + 1], sub[ny][off + 2]):
                    visited[ny][nx] = 1
                    q.append((nx, ny))

    min_x, min_y, max_x, max_y = cw, ch, -1, -1
    for y in range(ch):
        row = sub[y]
        for x in range(cw):
            if row[x * 4 + 3] > 20:
                if x < min_x: min_x = x
                if x > max_x: max_x = x
                if y < min_y: min_y = y
                if y > max_y: max_y = y
    tw = max_x - min_x + 1
    th = max_y - min_y + 1
    tight = [bytearray(sub[y][min_x * 4 : (max_x + 1) * 4]) for y in range(min_y, max_y + 1)]
    return tw, th, tight


def resize_quantize(src_w: int, src_h: int, src_rows: list[bytearray], dst_w: int, dst_h: int, remap_fn=None) -> list[bytearray]:
    out = [bytearray(b"\x00\x00\x00\x00" * dst_w) for _ in range(dst_h)]
    scale = min(dst_w / max(1, src_w), dst_h / max(1, src_h))
    rw = max(1, int(round(src_w * scale)))
    rh = max(1, int(round(src_h * scale)))
    ox = (dst_w - rw) // 2
    oy = dst_h - rh
    for dy in range(rh):
        sy0 = int(dy * src_h / rh)
        sy1 = min(src_h, max(sy0 + 1, int((dy + 1) * src_h / rh)))
        for dx in range(rw):
            sx0 = int(dx * src_w / rw)
            sx1 = min(src_w, max(sx0 + 1, int((dx + 1) * src_w / rw)))
            tr = tg = tb = ta = cnt = opq = 0
            for sy in range(sy0, sy1):
                srow = src_rows[sy]
                for sx in range(sx0, sx1):
                    off = sx * 4
                    a = srow[off + 3]
                    cnt += 1
                    if a >= 128:
                        tr += srow[off]
                        tg += srow[off + 1]
                        tb += srow[off + 2]
                        opq += 1
                    ta += a
            if opq == 0 or (ta / max(1, cnt)) < 110:
                continue
            r, g, b = tr // opq, tg // opq, tb // opq
            if remap_fn is not None:
                r, g, b = remap_fn(r, g, b)
            qr, qg, qb = quantize_rgb(r, g, b)
            doff = (ox + dx) * 4
            out[oy + dy][doff : doff + 4] = bytes((qr, qg, qb, 255))
    return out


def remap_foundry(r: int, g: int, b: int) -> tuple[int, int, int]:
    # Warm volcanic stone + lava -> brass/iron pylon with glowing gold veins
    if r > 120 and r - b > 45:
        return (min(255, int(r * 1.05)), min(255, int(g * 1.35 + 40)), max(0, int(b * 0.75)))
    return (min(255, int(r * 1.15 + 10)), min(255, int(g * 1.02 + 8)), max(0, int(b * 0.80)))


def remap_putrid(r: int, g: int, b: int) -> tuple[int, int, int]:
    # Volcanic stone + lava -> mossy slate spire with glowing emerald vitriol fissures
    if r > 110 and r - b > 40:
        return (int(r * 0.35), min(255, int(r * 1.05 + 20)), int(g * 0.55 + 20))
    return (int(r * 0.72), min(255, int(g * 1.12 + 12)), int(b * 0.85))


def remap_aether(r: int, g: int, b: int) -> tuple[int, int, int]:
    # Blue ice crystal -> midnight-indigo obsidian & glowing violet-lavender crystal
    lum = (r + g + b) // 3
    if lum < 30:
        return (r, g, b)
    if b > 140 and g > 130:
        return (min(255, int(b * 0.82 + 25)), int(g * 0.52 + 15), min(255, int(b * 1.08 + 15)))
    return (min(255, int(r * 0.95 + 18)), int(g * 0.58), min(255, int(b * 1.05 + 10)))


def remap_prima(r: int, g: int, b: int) -> tuple[int, int, int]:
    # Volcanic crag + orange magma -> jet obsidian crag with glowing solar-gold veins
    if r > 120 and r - b > 45:
        return (min(255, int(r * 1.05 + 10)), min(255, int(g * 1.45 + 35)), max(0, int(b * 0.7)))
    return (int(r * 0.65), int(g * 0.58), int(b * 0.72))


def blit(dest: list[bytearray], src: list[bytearray], dx: int, dy: int) -> None:
    sw = len(src[0]) // 4
    for y, row in enumerate(src):
        dest[dy + y][dx * 4 : dx * 4 + sw * 4] = row


def main() -> int:
    rw, rh, ref_rows = read_png_rgba(WORLD_REF_PNG)
    # In world_ref.jpeg (2000x2000 or similar, scale coordinates proportionally):
    def box(fx0: float, fy0: float, fx1: float, fy1: float) -> tuple[int, int, int, int]:
        return (int(rw * fx0), int(rh * fy0), int(rw * fx1), int(rh * fy1))

    # 4 unused authored 3/4 top-down props in world_ref.jpeg:
    slag_raw = crop_white_bg(ref_rows, *box(0.750, 0.045, 0.870, 0.225))
    magma_raw = crop_white_bg(ref_rows, *box(0.870, 0.005, 0.998, 0.225))
    frost_raw = crop_white_bg(ref_rows, *box(0.755, 0.340, 0.875, 0.535))
    shard_raw = crop_white_bg(ref_rows, *box(0.878, 0.340, 0.998, 0.535))

    new_props: list[tuple[str, list[bytearray], int, int]] = [
        ("slag-spire", resize_quantize(*slag_raw, 60, 96), 60, 96),
        ("magma-crag", resize_quantize(*magma_raw, 62, 104), 62, 104),
        ("frost-spire", resize_quantize(*frost_raw, 60, 100), 60, 100),
        ("glacial-shard", resize_quantize(*shard_raw, 60, 104), 60, 104),
        ("foundry-pylon", resize_quantize(*slag_raw, 60, 96, remap_foundry), 60, 96),
        ("putrid-spire", resize_quantize(*slag_raw, 60, 96, remap_putrid), 60, 96),
        ("aether-spire", resize_quantize(*frost_raw, 60, 100, remap_aether), 60, 100),
        ("prima-crag", resize_quantize(*magma_raw, 62, 104, remap_prima), 62, 104),
    ]

    aw, ah, a_rows = read_png_rgba(ATLAS_PNG)
    atlas_data = json.loads(ATLAS_JSON.read_text())
    frames = atlas_data["frames"]

    # Append a clean row at bottom of env/atlas.png
    extra_h = 120
    new_ah = ah + extra_h
    out_rows = a_rows + [bytearray(b"\x00\x00\x00\x00" * aw) for _ in range(extra_h)]

    qa_w = 560
    qa_h = 120
    qa_rows = [bytearray(b"\x14\x11\x16\xff" * qa_w) for _ in range(qa_h)]

    cx = 8
    cy = ah + 8
    qcx = 8
    for pid, img, pw, ph in new_props:
        blit(out_rows, img, cx, cy)
        frames[pid] = {"x": cx, "y": cy, "w": pw, "h": ph}
        blit(qa_rows, img, qcx, 8)
        cx += pw + 10
        qcx += pw + 8

    write_png_rgba(ATLAS_PNG, aw, new_ah, out_rows)
    ATLAS_JSON.write_text(json.dumps(atlas_data, indent=2) + "\n")
    write_png_rgba(SCRATCH / "qa_extra_obstacles.png", qa_w, qa_h, qa_rows)
    print(f"Added {len(new_props)} obstacle variants to {ATLAS_PNG} ({aw}x{new_ah})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
