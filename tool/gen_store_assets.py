#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only

import os
import struct
import zlib

WIDTH, HEIGHT = 1024, 500
WHITE = (255, 255, 255)
DARK = (17, 17, 17)
GRAY = (160, 160, 160)

pixels = [[255, 255, 255] for _ in range(WIDTH * HEIGHT)]


def set_pixel(x, y, color):
    if 0 <= x < WIDTH and 0 <= y < HEIGHT:
        pixels[y * WIDTH + x] = list(color)


def blend(x, y, color, a):
    if 0 <= x < WIDTH and 0 <= y < HEIGHT:
        px = pixels[y * WIDTH + x]
        for i in range(3):
            px[i] = int(round(px[i] * (1 - a) + color[i] * a))


def circle(cx, cy, r, outline_only=False, thickness=2):
    y0, y1 = int(cy - r), int(cy + r)
    for y in range(y0, y1 + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            d = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
            if outline_only:
                if abs(d - r) <= thickness:
                    blend(x, y, GRAY, 1.0)
            elif d <= r:
                blend(x, y, DARK, 1.0)
            elif abs(d - r) <= 1:
                blend(x, y, GRAY, 0.6)


GLYPHS = {
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "I": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####"],
    "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "C": [".###.", "#....", "#....", "#....", "#....", "#....", ".###."],
    "A": ["..#..", ".#.#.", "#...#", "#####", "#...#", "#...#", "#...#"],
    "N": ["#...#", "##..#", "#.#.#", "#..#.", "#.#.#", "#..##", "#...#"],
    "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
}


def text(word, x, y, scale, color):
    char_w = 5 * scale
    char_h = 7 * scale
    for ch in word.upper():
        glyph = GLYPHS.get(ch, GLYPHS[" "])
        for row, line in enumerate(glyph):
            for col, cell in enumerate(line):
                if cell == "#":
                    for sy in range(scale):
                        for sx in range(scale):
                            blend(x + col * scale + sx, y + row * scale + sy, color, 1.0)
        x += char_w + scale


cols, rows = 13, 5
cell = 64
dot_r = 15
grid_w = cols * cell
grid_h = rows * cell
x0 = (WIDTH - grid_w) // 2
y0 = 76
filled_count = 34

for row in range(rows):
    for col in range(cols):
        cx = x0 + cell * col + cell // 2
        cy = y0 + cell * row + cell // 2
        idx = row * cols + col
        if idx < filled_count:
            circle(cx, cy, dot_r)
        else:
            circle(cx, cy, dot_r, outline_only=True)

label = "Life Calendar"
label_w = len(label) * (5 * 12) + (len(label) - 1) * 12
text(label, (WIDTH - label_w) // 2, 388, 12, DARK)


def write_png(path):
    raw = bytearray()
    for y in range(HEIGHT):
        raw.append(0)
        for x in range(WIDTH):
            raw.extend(bytes(pixels[y * WIDTH + x]))
    sig = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", WIDTH, HEIGHT, 8, 2, 0, 0, 0)
    idat = zlib.compress(bytes(raw), 9)
    with open(path, "wb") as f:
        f.write(sig)
        f.write(struct.pack(">I", len(ihdr)) + b"IHDR" + ihdr + struct.pack(">I", zlib.crc32(b"IHDR" + ihdr) & 0xFFFFFFFF))
        f.write(struct.pack(">I", len(idat)) + b"IDAT" + idat + struct.pack(">I", zlib.crc32(b"IDAT" + idat) & 0xFFFFFFFF))
        f.write(struct.pack(">I", 0) + b"IEND" + struct.pack(">I", zlib.crc32(b"IEND") & 0xFFFFFFFF))


os.makedirs("assets/store", exist_ok=True)
write_png("assets/store/feature_graphic.png")
print("generated assets/store/feature_graphic.png")