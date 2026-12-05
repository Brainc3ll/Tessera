#!/usr/bin/env python3
"""Draws the icons of the options window's page list (Media/Skin/i_*.tga): white on transparent,
32 x 32, drawn large and reduced so the edges are smooth. The list shows them at 16 px: exactly half
their size, so every pixel is an average of four and nothing doubles. One icon per page.
Run:  python3 tools/make_nav_icons.py   (needs Pillow)"""
import os
from PIL import Image, ImageDraw

S = 512          # drawing size
OUT = 32         # file size
W = 44           # stroke width at drawing size (about 3 px in the file)
WHITE = (255, 255, 255, 255)


def canvas():
    im = Image.new("RGBA", (S, S), (255, 255, 255, 0))
    return im, ImageDraw.Draw(im)


def dot(d, x, y, r, fill=WHITE):
    d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def line(d, a, b, w=W):
    d.line([a, b], fill=WHITE, width=w)
    dot(d, a[0], a[1], w / 2)
    dot(d, b[0], b[1], w / 2)


def blocks(d):
    for x in (40, 280):
        for y in (40, 280):
            d.rounded_rectangle([x, y, x + 192, y + 192], radius=44, outline=WHITE, width=W)


def place(d):
    d.ellipse([126, 126, 386, 386], outline=WHITE, width=W)
    line(d, (256, 30), (256, 482))
    line(d, (30, 256), (482, 256))


def layouts(d):
    d.rounded_rectangle([40, 60, 472, 452], radius=56, outline=WHITE, width=W)
    line(d, (200, 82), (200, 430), W - 6)
    line(d, (200, 256), (450, 256), W - 6)


def style(d):
    d.ellipse([40, 40, 472, 472], outline=WHITE, width=W)
    d.pieslice([100, 100, 412, 412], start=90, end=270, fill=WHITE)


def general(d):
    for y, x in ((110, 340), (256, 170), (402, 300)):
        line(d, (40, y), (472, y), 36)
        dot(d, x, y, 66)


def tips(d):
    d.rounded_rectangle([40, 50, 472, 350], radius=80, outline=WHITE, width=W)
    line(d, (140, 340), (110, 462))
    line(d, (110, 462), (250, 350))
    line(d, (140, 160), (372, 160), 36)
    line(d, (140, 240), (300, 240), 36)


def access(d):
    dot(d, 256, 92, 62)
    line(d, (44, 200), (468, 200))
    line(d, (256, 200), (256, 330))
    line(d, (256, 330), (160, 472))
    line(d, (256, 330), (352, 472))


def profiles(d):
    d.ellipse([166, 50, 346, 230], outline=WHITE, width=W)
    d.arc([60, 290, 452, 682], start=180, end=360, fill=WHITE, width=W)


def broker(d):
    d.rounded_rectangle([40, 90, 472, 222], radius=62, outline=WHITE, width=W)
    d.rounded_rectangle([40, 290, 472, 422], radius=62, outline=WHITE, width=W)


def help_(d):
    d.arc([136, 40, 376, 280], start=180, end=450, fill=WHITE, width=W + 4)
    line(d, (256, 280), (256, 340), W + 4)
    dot(d, 256, 440, 44)


def about(d):
    d.ellipse([40, 40, 472, 472], outline=WHITE, width=W)
    dot(d, 256, 150, 34)
    line(d, (256, 232), (256, 372), W + 4)


ICONS = {"i_blocks": blocks, "i_place": place, "i_layouts": layouts, "i_style": style, "i_general": general,
         "i_tips": tips, "i_access": access, "i_profiles": profiles, "i_broker": broker, "i_help": help_,
         "i_about": about}

if __name__ == "__main__":
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Media", "Skin")
    for name, draw in ICONS.items():
        im, d = canvas()
        draw(d)
        im.resize((OUT, OUT), Image.LANCZOS).save(os.path.join(here, name + ".tga"))
        print("wrote", name)
