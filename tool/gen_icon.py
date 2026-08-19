#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only

import os
from PIL import Image, ImageDraw

SIZE = 1024
bg = (255, 255, 255, 255)
fg = (17, 17, 17, 255)

os.makedirs("assets/icon", exist_ok=True)

img = Image.new("RGBA", (SIZE, SIZE), bg)
draw = ImageDraw.Draw(img)

pad = SIZE * 0.12
cols, rows = 6, 4
grid_w = SIZE - 2 * pad
grid_h = SIZE - 2 * pad
cell_w = grid_w / cols
cell_h = grid_h / rows
r = min(cell_w, cell_h) * 0.16

for row in range(rows):
    for col in range(cols):
        cx = pad + cell_w * col + cell_w / 2
        cy = pad + cell_h * row + cell_h / 2
        draw.ellipse(
            [cx - r, cy - r, cx + r, cy + r],
            fill=fg,
        )

img.save("assets/icon/icon.png")

fore = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
fdraw = ImageDraw.Draw(fore)
fg_dots = (17, 17, 17, 255)

pad = SIZE * 0.25
grid_w = SIZE - 2 * pad
grid_h = SIZE - 2 * pad
cell_w = grid_w / cols
cell_h = grid_h / rows
r = min(cell_w, cell_h) * 0.17

for row in range(rows):
    for col in range(cols):
        cx = pad + cell_w * col + cell_w / 2
        cy = pad + cell_h * row + cell_h / 2
        fdraw.ellipse(
            [cx - r, cy - r, cx + r, cy + r],
            fill=fg_dots,
        )

fore.save("assets/icon/icon_foreground.png")
print("icons generated")