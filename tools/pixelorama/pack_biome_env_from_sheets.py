#!/usr/bin/env python3
"""Slice generated 3/4 top-down biome pixel-art sheets, remove #FF00FF chroma-key
background via border flood-fill, downscale cleanly to exact env atlas dimensions,
quantize strictly to Resurrect 64 + #000000, and pack into env/atlas.png + atlas.json
while preserving all existing cinder, rime, and glacial-tile-0..2 frames verbatim.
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
        dr = r - pr
        dg = g - pg
        db = b - pb
        # Perceptual weighted distance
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


def is_magenta_bg(r: int, g: int, b: int) -> bool:
    return r > 155 and b > 155 and g < 135 and (r - g) > 55 and (b - g) > 55


def is_magenta_fringe(r: int, g: int, b: int) -> bool:
    return r > 125 and b > 125 and g < 115 and min(r, b) - g > 38


def crop_and_key(rows: list[bytearray], x0: int, y0: int, x1: int, y1: int, keep_square_fill: bool = False) -> tuple[int, int, list[bytearray]]:
    cw = x1 - x0
    ch = y1 - y0
    sub = [bytearray(rows[y][x0 * 4 : x1 * 4]) for y in range(y0, y1)]

    # Flood-fill magenta background from all 4 borders of the cell
    visited = [bytearray(cw) for _ in range(ch)]
    q: collections.deque[tuple[int, int]] = collections.deque()

    def try_seed(sx: int, sy: int) -> None:
        if visited[sy][sx]:
            return
        off = sx * 4
        r, g, b, _ = sub[sy][off : off + 4]
        if is_magenta_bg(r, g, b):
            visited[sy][sx] = 1
            q.append((sx, sy))

    for x in range(cw):
        try_seed(x, 0)
        try_seed(x, ch - 1)
    for y in range(ch):
        try_seed(0, y)
        try_seed(cw - 1, y)

    while q:
        cx, cy = q.popleft()
        off = cx * 4
        sub[cy][off : off + 4] = b"\x00\x00\x00\x00"
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = cx + dx, cy + dy
            if 0 <= nx < cw and 0 <= ny < ch and not visited[ny][nx]:
                noff = nx * 4
                r, g, b, _ = sub[ny][noff : noff + 4]
                if is_magenta_bg(r, g, b):
                    visited[ny][nx] = 1
                    q.append((nx, ny))

    # Also remove interior pure-magenta holes (e.g. under trellis arch) that are clearly pure chroma key
    if not keep_square_fill:
        for y in range(ch):
            row = sub[y]
            for x in range(cw):
                off = x * 4
                if row[off + 3] == 0:
                    continue
                r, g, b = row[off], row[off + 1], row[off + 2]
                if r > 210 and b > 210 and g < 60:
                    row[off : off + 4] = b"\x00\x00\x00\x00"

    # Clean 1px JPEG magenta halo bordering transparent pixels
    for _pass in range(2):
        to_clear: list[tuple[int, int, bool]] = []
        for y in range(ch):
            for x in range(cw):
                off = x * 4
                if sub[y][off + 3] == 0:
                    continue
                r, g, b = sub[y][off], sub[y][off + 1], sub[y][off + 2]
                if not is_magenta_fringe(r, g, b):
                    continue
                touches_t = False
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if nx < 0 or ny < 0 or nx >= cw or ny >= ch or sub[ny][nx * 4 + 3] == 0:
                        touches_t = True
                        break
                if touches_t:
                    # Dark pinkish halo -> black outline; bright magenta halo -> transparent
                    to_clear.append((x, y, (r + b) < 340))
        for x, y, make_black in to_clear:
            off = x * 4
            if make_black:
                sub[y][off : off + 4] = b"\x00\x00\x00\xff"
            else:
                sub[y][off : off + 4] = b"\x00\x00\x00\x00"

    # Tight bounding box
    min_x, min_y, max_x, max_y = cw, ch, -1, -1
    for y in range(ch):
        row = sub[y]
        for x in range(cw):
            if row[x * 4 + 3] > 20:
                if x < min_x: min_x = x
                if x > max_x: max_x = x
                if y < min_y: min_y = y
                if y > max_y: max_y = y
    if max_x < min_x:
        return 1, 1, [bytearray(b"\x00\x00\x00\x00")]
    tw = max_x - min_x + 1
    th = max_y - min_y + 1
    tight = [bytearray(sub[y][min_x * 4 : (max_x + 1) * 4]) for y in range(min_y, max_y + 1)]
    return tw, th, tight


def resize_box_quantize(
    src_w: int,
    src_h: int,
    src_rows: list[bytearray],
    dst_w: int,
    dst_h: int,
    fit_mode: str = "stretch",  # "stretch" | "contain_center" | "contain_bottom"
) -> list[bytearray]:
    out_rows = [bytearray(b"\x00\x00\x00\x00" * dst_w) for _ in range(dst_h)]
    if fit_mode == "stretch":
        rw, rh = dst_w, dst_h
        ox, oy = 0, 0
    else:
        scale = min(dst_w / max(1, src_w), dst_h / max(1, src_h))
        rw = max(1, int(round(src_w * scale)))
        rh = max(1, int(round(src_h * scale)))
        ox = (dst_w - rw) // 2
        oy = (dst_h - rh) if fit_mode == "contain_bottom" else (dst_h - rh) // 2

    for dy in range(rh):
        sy0 = int(dy * src_h / rh)
        sy1 = max(sy0 + 1, int((dy + 1) * src_h / rh))
        sy1 = min(src_h, sy1)
        for dx in range(rw):
            sx0 = int(dx * src_w / rw)
            sx1 = max(sx0 + 1, int((dx + 1) * src_w / rw))
            sx1 = min(src_w, sx1)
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
            ar = tr // opq
            ag = tg // opq
            ab = tb // opq
            qr, qg, qb = quantize_rgb(ar, ag, ab)
            doff = (ox + dx) * 4
            out_rows[oy + dy][doff : doff + 4] = bytes((qr, qg, qb, 255))
    return out_rows


def blit(dest_rows: list[bytearray], src_rows: list[bytearray], dx: int, dy: int) -> None:
    sw = len(src_rows[0]) // 4
    for y, srow in enumerate(src_rows):
        doff = dx * 4
        dest_rows[dy + y][doff : doff + sw * 4] = srow


def find_non_magenta_spans_y(rows: list[bytearray], w: int, h: int) -> list[tuple[int, int]]:
    spans: list[tuple[int, int]] = []
    in_span = False
    start = 0
    for y in range(h):
        row = rows[y]
        non_mag = 0
        for x in range(0, w, 2):
            off = x * 4
            if not is_magenta_bg(row[off], row[off + 1], row[off + 2]):
                non_mag += 1
        has_content = non_mag > 6
        if has_content and not in_span:
            start = y
            in_span = True
        elif not has_content and in_span:
            if y - start >= 24:
                spans.append((max(0, start - 2), min(h, y + 2)))
            in_span = False
    if in_span and h - start >= 24:
        spans.append((max(0, start - 2), h))
    return spans


def find_non_magenta_spans_x(rows: list[bytearray], w: int, y0: int, y1: int) -> list[tuple[int, int]]:
    spans: list[tuple[int, int]] = []
    in_span = False
    start = 0
    for x in range(w):
        non_mag = 0
        for y in range(y0, y1, 2):
            off = x * 4
            if not is_magenta_bg(rows[y][off], rows[y][off + 1], rows[y][off + 2]):
                non_mag += 1
        has_content = non_mag > 3
        if has_content and not in_span:
            start = x
            in_span = True
        elif not has_content and in_span:
            if x - start >= 24:
                spans.append((max(0, start - 2), min(w, x + 2)))
            in_span = False
    if in_span and w - start >= 24:
        spans.append((max(0, start - 2), w))
    return spans


def extract_row_objects(rows: list[bytearray], w: int, y0: int, y1: int, expected: int, keep_square_fill: bool) -> list[tuple[int, int, list[bytearray]]]:
    xspans = find_non_magenta_spans_x(rows, w, y0, y1)
    if len(xspans) == expected:
        return [crop_and_key(rows, x0, y0, x1, y1, keep_square_fill=keep_square_fill) for x0, x1 in xspans]
    # Fallback to even split if two items almost touch
    items = []
    for c in range(expected):
        x0 = int(c * w / expected)
        x1 = int((c + 1) * w / expected)
        items.append(crop_and_key(rows, x0, y0, x1, y1, keep_square_fill=keep_square_fill))
    return items


def main() -> int:
    # Read original preserved top portion (0..572, 0..1620) from current atlas
    orig_w, orig_h, cur_rows = read_png_rgba(ATLAS_PNG)
    atlas_data = json.loads(ATLAS_JSON.read_text())
    frames: dict[str, dict[str, int]] = atlas_data["frames"]

    new_w = 1024
    new_h = 3600
    out_rows = [bytearray(b"\x00\x00\x00\x00" * new_w) for _ in range(new_h)]

    # Preserve original 0..572 x 0..1620 (cinder, rime, glacial-tile-0..2, ambient-*)
    keep_w = min(572, orig_w)
    keep_h = min(1620, orig_h)
    for y in range(keep_h):
        out_rows[y][0 : keep_w * 4] = cur_rows[y][0 : keep_w * 4]

    # Clear the glacial-tile-3 and glacial-tile-rune-0..3 area (x=215..572, y=285..355)
    for y in range(285, 355):
        out_rows[y][215 * 4 : keep_w * 4] = b"\x00\x00\x00\x00" * (keep_w - 215)

    # Load circles and portals sheets
    cw, ch, c_rows = read_png_rgba(SCRATCH / "src_circles.png")
    pw, ph, p_rows = read_png_rgba(SCRATCH / "src_portals.png")

    circle_boxes = {
        "glacial": (0, 0, 342, 346),
        "foundry": (342, 0, 682, 346),
        "putrid": (682, 0, cw, 346),
        "aether": (0, 346, 350, 685),
        "prima": (340, 685, 700, ch),
    }

    portal_boxes = {
        "glacial": (0, 0, 342, 345),
        "foundry": (342, 0, 682, 345),
        "putrid": (682, 0, pw, 345),
        "aether": (330, 335, 690, 675),
        "prima": (640, 670, pw, ph),
    }

    prop_specs = {
        "glacial": ("glacial-monolith", 58, 104),
        "foundry": ("copper-coil", 58, 104),
        "putrid": ("alchemical-trellis", 72, 104),
        "aether": ("astral-obelisk", 64, 104),
        "prima": ("philosophers-column", 58, 104),
    }

    qa_rows = [bytearray(b"\x14\x11\x16\xff" * 960) for _ in range(5 * 336)]

    cursor_y = 1624
    for b_idx, theme in enumerate(("glacial", "foundry", "putrid", "aether", "prima")):
        sw, sh, s_rows = read_png_rgba(SCRATCH / f"src_{theme}.png")
        yspans = find_non_magenta_spans_y(s_rows, sw, sh)
        assert len(yspans) >= 3, f"{theme}: expected 3 row bands, got {yspans}"
        r0, r1, r2 = yspans[0], yspans[1], (yspans[2][0], yspans[-1][1])
        floor_tiles = extract_row_objects(s_rows, sw, r0[0], r0[1], 4, keep_square_fill=True)
        rune_tiles = extract_row_objects(s_rows, sw, r1[0], r1[1], 4, keep_square_fill=True)
        row3 = extract_row_objects(s_rows, sw, r2[0], r2[1], 3, keep_square_fill=False)
        prop_raw, haz_raw, vol_raw = row3[0], row3[1], row3[2]

        if theme == "glacial":
            # Keep original glacial-tile-0..2, place high-craft glacial-tile-3 and 4 rune tiles
            t3 = resize_box_quantize(*floor_tiles[2], 64, 64, "stretch")
            blit(out_rows, t3, 215, 285)
            frames["glacial-tile-3"] = {"x": 215, "y": 285, "w": 64, "h": 64}
            for r in range(4):
                rt = resize_box_quantize(*rune_tiles[r], 64, 64, "stretch")
                rx = 285 + r * 70
                blit(out_rows, rt, rx, 285)
                frames[f"glacial-tile-rune-{r}"] = {"x": rx, "y": 285, "w": 64, "h": 64}
            # Put tiles on QA sheet too
            for v in range(4):
                blit(qa_rows, resize_box_quantize(*floor_tiles[v], 64, 64, "stretch"), 8 + v * 68, b_idx * 336 + 8)
            for r in range(4):
                blit(qa_rows, resize_box_quantize(*rune_tiles[r], 64, 64, "stretch"), 288 + r * 68, b_idx * 336 + 8)
        else:
            for v in range(4):
                ft = resize_box_quantize(*floor_tiles[v], 64, 64, "stretch")
                tx = 8 + v * 70
                blit(out_rows, ft, tx, cursor_y)
                frames[f"{theme}-tile-{v}"] = {"x": tx, "y": cursor_y, "w": 64, "h": 64}
                blit(qa_rows, ft, 8 + v * 68, b_idx * 336 + 8)
            for r in range(4):
                rt = resize_box_quantize(*rune_tiles[r], 64, 64, "stretch")
                rx = 288 + r * 70
                blit(out_rows, rt, rx, cursor_y)
                frames[f"{theme}-tile-rune-{r}"] = {"x": rx, "y": cursor_y, "w": 64, "h": 64}
                blit(qa_rows, rt, 288 + r * 68, b_idx * 336 + 8)
            cursor_y += 72

        prop_id, prop_w, prop_h = prop_specs[theme]
        prop_img = resize_box_quantize(*prop_raw, prop_w, prop_h, "contain_bottom")
        blit(out_rows, prop_img, 8, cursor_y)
        frames[prop_id] = {"x": 8, "y": cursor_y, "w": prop_w, "h": prop_h}
        blit(qa_rows, prop_img, 8, b_idx * 336 + 80)

        vol_img = resize_box_quantize(*vol_raw, 36, 36, "contain_bottom")
        blit(out_rows, vol_img, 88, cursor_y)
        frames[f"{theme}-volatile"] = {"x": 88, "y": cursor_y, "w": 36, "h": 36}
        blit(qa_rows, vol_img, 88, b_idx * 336 + 80)

        haz_img = resize_box_quantize(*haz_raw, 128, 128, "contain_center")
        blit(out_rows, haz_img, 134, cursor_y)
        frames[f"{theme}-hazard-0"] = {"x": 134, "y": cursor_y, "w": 128, "h": 128}
        frames[f"{theme}-hazard-1"] = {"x": 0, "y": 0, "w": 0, "h": 0}
        blit(qa_rows, haz_img, 134, b_idx * 336 + 80)

        por_raw = crop_and_key(p_rows, *portal_boxes[theme], keep_square_fill=False)
        por_img = resize_box_quantize(*por_raw, 140, 137, "contain_center")
        blit(out_rows, por_img, 272, cursor_y)
        frames[f"{theme}-portal"] = {"x": 272, "y": cursor_y, "w": 140, "h": 137}
        blit(qa_rows, por_img, 272, b_idx * 336 + 80)

        cir_raw = crop_and_key(c_rows, *circle_boxes[theme], keep_square_fill=False)
        cir_img = resize_box_quantize(*cir_raw, 320, 315, "contain_center")
        blit(out_rows, cir_img, 424, cursor_y)
        frames[f"{theme}-circle"] = {"x": 424, "y": cursor_y, "w": 320, "h": 315}
        blit(qa_rows, cir_img, 580, b_idx * 336 + 10)

        cursor_y += 324

    final_h = cursor_y + 8
    final_w = max(572, max(int(v["x"]) + int(v["w"]) for v in frames.values()) + 8)
    trimmed = [row[: final_w * 4] for row in out_rows[:final_h]]

    write_png_rgba(ATLAS_PNG, final_w, final_h, trimmed)
    ATLAS_JSON.write_text(json.dumps(atlas_data, indent=2) + "\n")
    write_png_rgba(SCRATCH / "qa_packed_biomes.png", 960, 5 * 336, qa_rows)
    print(f"Packed {ATLAS_PNG} ({final_w}x{final_h}) with {len(frames)} frames; QA sheet at {SCRATCH / 'qa_packed_biomes.png'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
