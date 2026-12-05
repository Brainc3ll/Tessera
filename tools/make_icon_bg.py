#!/usr/bin/env python3
"""Draws Media/Looks/bg_rounded.tga: a white rounded square (64 px, soft edge) that the game tints
for the icon background (Core/DrawnIcons.lua). The round one is hd_disc, the square is WHITE8X8."""
import os
from PIL import Image, ImageDraw

here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Media", "Looks")
SIZE, SCALE, RADIUS = 64, 4, 14
big = Image.new("L", (SIZE * SCALE, SIZE * SCALE), 0)
ImageDraw.Draw(big).rounded_rectangle((0, 0, SIZE * SCALE - 1, SIZE * SCALE - 1), radius=RADIUS * SCALE, fill=255)
alpha = big.resize((SIZE, SIZE), Image.LANCZOS)
out = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
out.putalpha(alpha)
out.save(os.path.join(here, "bg_rounded.tga"))
