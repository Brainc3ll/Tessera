#!/usr/bin/env python3
"""Draws the block icons (Media/Icons/<block key>.tga): white lines on transparent, 64 x 64, drawn on a
64-unit grid at 8x and reduced so the edges are smooth. The game tints them: the text color, white, or
the color of the block's category (Core/DrawnIcons.lua). One file per block.
Run:  python3 tools/make_block_icons.py [preview.png]   (needs Pillow)"""
import math
import os
import sys
from PIL import Image, ImageDraw, ImageFont

K = 8                      # drawing scale: 64 units -> 512 px
OUT = 64
STROKE = 5                 # in units
WHITE = (255, 255, 255, 255)


class Pen:
    def __init__(self):
        self.im = Image.new("RGBA", (64 * K, 64 * K), (255, 255, 255, 0))
        self.d = ImageDraw.Draw(self.im)

    def u(self, v):
        return v * K

    def dot(self, x, y, r):
        self.d.ellipse([self.u(x - r), self.u(y - r), self.u(x + r), self.u(y + r)], fill=WHITE)

    def ln(self, x1, y1, x2, y2, w=STROKE):
        self.d.line([(self.u(x1), self.u(y1)), (self.u(x2), self.u(y2))], fill=WHITE, width=int(self.u(w)))
        self.dot(x1, y1, w / 2)
        self.dot(x2, y2, w / 2)

    def path(self, pts, closed=False, w=STROKE):
        seq = list(pts) + ([pts[0]] if closed else [])
        for a, b in zip(seq, seq[1:]):
            self.ln(a[0], a[1], b[0], b[1], w)

    def ring(self, cx, cy, r, w=STROKE):
        self.d.ellipse([self.u(cx - r), self.u(cy - r), self.u(cx + r), self.u(cy + r)],
                       outline=WHITE, width=int(self.u(w)))

    def disc(self, cx, cy, r):
        self.dot(cx, cy, r)

    def arc(self, cx, cy, r, a0, a1, w=STROKE):
        """Degrees, 0 = right, 90 = down (screen), clockwise."""
        pts = []
        n = max(8, int(abs(a1 - a0) / 4))
        for i in range(n + 1):
            a = math.radians(a0 + (a1 - a0) * i / n)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
        self.path(pts, False, w)
        return pts

    def rect(self, x1, y1, x2, y2, r=3, w=STROKE):
        self.d.rounded_rectangle([self.u(x1), self.u(y1), self.u(x2), self.u(y2)], radius=self.u(r),
                                 outline=WHITE, width=int(self.u(w)))

    def result(self):
        return self.im.resize((OUT, OUT), Image.LANCZOS)


def ellipse_arc(p, cx, cy, rx, ry, a0, a1, w=STROKE):
    pts = []
    n = max(8, int(abs(a1 - a0) / 4))
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts.append((cx + rx * math.cos(a), cy + ry * math.sin(a)))
    p.path(pts, False, w)


def arrowhead(p, x, y, dx, dy, size=11, w=STROKE):
    n = math.hypot(dx, dy)
    dx, dy = dx / n, dy / n
    for sgn in (1, -1):
        a = math.radians(150 * sgn)
        bx = dx * math.cos(a) - dy * math.sin(a)
        by = dx * math.sin(a) + dy * math.cos(a)
        p.ln(x, y, x + bx * size, y + by * size, w)


def person(p, cx, top, s=1.0):
    p.ring(cx, top + 6 * s, 6 * s, STROKE * 0.9)
    p.arc(cx, top + 30 * s, 13 * s, 180, 360, STROKE * 0.9)


def heart_points(cx, cy, s):
    pts = []
    for i in range(0, 361, 6):
        t = math.radians(i)
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + x * s, cy - y * s))
    return pts


def star_points(cx, cy, ro, ri):
    pts = []
    for i in range(10):
        a = math.radians(-90 + i * 36)
        r = ro if i % 2 == 0 else ri
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def clockhands(p, cx, cy, a=-90, b=0, la=13, lb=10):
    p.ln(cx, cy, cx + la * math.cos(math.radians(a)), cy + la * math.sin(math.radians(a)))
    p.ln(cx, cy, cx + lb * math.cos(math.radians(b)), cy + lb * math.sin(math.radians(b)))


# ---- character
def gold(p):
    ellipse_arc(p, 32, 16, 22, 8, 0, 360)
    p.ln(10, 16, 10, 40); p.ln(54, 16, 54, 40)
    ellipse_arc(p, 32, 28, 22, 8, 0, 180); ellipse_arc(p, 32, 40, 22, 8, 0, 180)
def bags(p):
    p.rect(11, 20, 53, 58, 14); p.arc(32, 16, 7, 180, 360); p.ln(11, 34, 53, 34, 4); p.rect(24, 42, 40, 52, 3, 4)
def durability(p):
    p.ln(14, 52, 36, 30, 6); p.ln(24, 18, 46, 40, 10)
def xp(p): p.path(star_points(32, 33, 26, 11.5), True)
def level(p):
    p.path([(18, 34), (32, 20), (46, 34)]); p.path([(18, 52), (32, 38), (46, 52)])
def itemLevel(p):
    p.path([(19, 14), (45, 14), (56, 27), (32, 54), (8, 27), (19, 14)]); p.ln(8, 27, 56, 27, 4)
def speed(p):
    p.arc(32, 42, 24, 180, 360); p.ln(8, 42, 56, 42); p.ln(32, 42, 44, 26); p.dot(32, 42, 4)
def regen(p): p.path(heart_points(32, 28, 1.62), True)
def stats(p):
    p.ln(16, 52, 16, 36); p.ln(32, 52, 32, 16); p.ln(48, 52, 48, 28); p.ln(8, 56, 56, 56, 4)
def talents(p):
    for x, y in ((32, 14), (14, 46), (50, 46)): p.ring(x, y, 7, STROKE * 0.9)
    p.ln(29, 20, 17, 40, 4); p.ln(35, 20, 47, 40, 4); p.ln(22, 46, 42, 46, 4)
def rested(p):
    oc, orad, ic, irad = (30, 33), 23, (42, 25), 19
    outer = [(oc[0] + orad * math.cos(math.radians(a)), oc[1] + orad * math.sin(math.radians(a))) for a in range(0, 360, 4)]
    inner = [(ic[0] + irad * math.cos(math.radians(a)), ic[1] + irad * math.sin(math.radians(a))) for a in range(0, 360, 4)]
    out_pts = [q for q in outer if math.hypot(q[0] - ic[0], q[1] - ic[1]) >= irad]
    in_pts = [q for q in inner if math.hypot(q[0] - oc[0], q[1] - oc[1]) <= orad]
    def order(pts, c):
        return sorted(pts, key=lambda q: math.atan2(q[1] - c[1], q[0] - c[0]))
    # outer arc: the long way round; start it after the gap so it is one run
    out_sorted = order(out_pts, oc)
    gaps = [(math.atan2(out_sorted[(i + 1) % len(out_sorted)][1] - oc[1], out_sorted[(i + 1) % len(out_sorted)][0] - oc[0])
             - math.atan2(out_sorted[i][1] - oc[1], out_sorted[i][0] - oc[0])) % (2 * math.pi) for i in range(len(out_sorted))]
    k = max(range(len(gaps)), key=lambda i: gaps[i])
    out_run = out_sorted[k + 1:] + out_sorted[:k + 1]
    in_sorted = order(in_pts, ic)
    gaps = [(math.atan2(in_sorted[(i + 1) % len(in_sorted)][1] - ic[1], in_sorted[(i + 1) % len(in_sorted)][0] - ic[0])
             - math.atan2(in_sorted[i][1] - ic[1], in_sorted[i][0] - ic[0])) % (2 * math.pi) for i in range(len(in_sorted))]
    k = max(range(len(gaps)), key=lambda i: gaps[i])
    in_run = in_sorted[k + 1:] + in_sorted[:k + 1]
    if math.hypot(out_run[-1][0] - in_run[0][0], out_run[-1][1] - in_run[0][1]) > math.hypot(out_run[-1][0] - in_run[-1][0], out_run[-1][1] - in_run[-1][1]):
        in_run.reverse()
    p.path(out_run + in_run, True)
def pet(p):
    p.ring(32, 42, 11)
    for x, y in ((12, 30), (23, 14), (41, 14), (52, 30)): p.ring(x, y, 5.5, STROKE * 0.8)
def weaponEnchant(p):
    p.ln(12, 52, 42, 22); p.ln(16, 40, 24, 48, 4); p.ln(8, 56, 14, 50, 4)
    p.ln(50, 8, 50, 22, 3.5); p.ln(43, 15, 57, 15, 3.5)
def longBuffs(p):
    p.path([(17, 10), (47, 10), (32, 32), (47, 54), (17, 54), (32, 32)], True)
def corpse(p):
    p.ring(32, 27, 19); p.rect(23, 44, 41, 56, 3)
    p.dot(25, 28, 4.5); p.dot(39, 28, 4.5); p.ln(32, 35, 32, 39, 3)


# ---- progress
def quests(p): p.ln(32, 8, 32, 38, 6); p.dot(32, 52, 4.2)
def reputation(p):
    p.ln(14, 8, 14, 58); p.path([(14, 12), (52, 12), (42, 24), (52, 36), (14, 36)], True)
def currency(p):
    p.ring(24, 24, 15); p.ring(40, 40, 17)
def ammo(p):
    p.ln(12, 52, 50, 14); p.path([(36, 14), (50, 14), (50, 28)]); p.ln(17, 47, 11, 41, 4); p.ln(24, 40, 18, 34, 4)
def goal(p):
    p.ring(32, 32, 24); p.ring(32, 32, 12, STROKE * 0.8); p.dot(32, 32, 3.5)
def reagents(p):
    p.path([(25, 10), (39, 10), (39, 26), (54, 52), (10, 52), (25, 26)], True); p.ln(21, 10, 43, 10); p.ln(18, 40, 46, 40, 4)
def xpRate(p):
    p.path([(8, 46), (22, 32), (34, 40), (54, 16)]); p.path([(42, 16), (54, 16), (54, 28)])
def goldSession(p):
    p.ring(26, 40, 17); p.ring(26, 40, 7, STROKE * 0.7)
    p.ring(47, 16, 11, 4); clockhands(p, 47, 16, -90, 0, 6, 5)


# ---- Forever
def weaponSkills(p):
    p.ln(12, 52, 50, 14); p.ln(52, 52, 14, 14); p.ln(8, 40, 22, 54, 4); p.ln(56, 40, 42, 54, 4)
def legacy(p):
    p.path([(8, 16), (30, 22), (30, 54), (8, 48)], True); p.path([(56, 16), (34, 22), (34, 54), (56, 48)], True)
def comprehension(p):
    p.rect(7, 8, 57, 44, 10); p.path([(19, 43), (15, 56), (29, 44)])
    p.path([(23, 34), (32, 14), (41, 34)], False, 4.5); p.ln(26, 28, 38, 28, 4)
def camping(p):
    p.path([(6, 54), (32, 10), (58, 54)], True); p.path([(23, 54), (32, 36), (41, 54)])
def honor(p):
    p.ring(32, 24, 16); p.ln(24, 38, 17, 58); p.ln(40, 38, 47, 58); p.path(star_points(32, 24, 8, 3.6), True, 3.5)


# ---- system
def fps(p):
    p.rect(7, 10, 57, 42, 5); p.ln(32, 42, 32, 52); p.ln(20, 54, 44, 54)
    p.path([(14, 32), (22, 24), (30, 30), (42, 18)], False, 3.5)
def latency(p):
    p.arc(32, 50, 9, 225, 315); p.arc(32, 50, 21, 225, 315); p.arc(32, 50, 33, 225, 315); p.dot(32, 50, 4)
def memory(p):
    p.rect(16, 16, 48, 48, 4)
    for t in (24, 32, 40):
        p.ln(t, 6, t, 16, 4); p.ln(t, 48, t, 58, 4); p.ln(6, t, 16, t, 4); p.ln(48, t, 58, t, 4)
def volume(p):
    p.path([(8, 25), (18, 25), (31, 13), (31, 51), (18, 39), (8, 39)], True)
    p.arc(36, 32, 9, -50, 50); p.arc(36, 32, 19, -50, 50)
def played(p):
    p.ring(32, 36, 20); p.ln(26, 8, 38, 8); p.ln(32, 8, 32, 16); clockhands(p, 32, 36, -90, 30, 11, 9)
def streamer(p):
    p.rect(6, 18, 40, 46, 6); p.path([(40, 28), (57, 18), (57, 46), (40, 36)], True)


# ---- social
def friends(p):
    p.ring(22, 22, 8); p.arc(22, 58, 18, 205, 335)
    p.ring(43, 25, 7, STROKE * 0.9); p.arc(43, 60, 15, 215, 325, STROKE * 0.9)
def guild(p):
    p.path([(14, 10), (50, 10), (50, 34), (32, 56), (14, 34)], True); p.ln(14, 22, 50, 22, 4)
def mail(p):
    p.rect(7, 15, 57, 49, 5); p.path([(8, 18), (32, 36), (56, 18)])
def loot(p):
    p.rect(9, 14, 55, 30, 10); p.rect(9, 30, 55, 55, 4); p.ln(32, 30, 32, 42, 5)
def group(p):
    p.ring(32, 18, 7); p.ring(14, 28, 6.5, STROKE * 0.9); p.ring(50, 28, 6.5, STROKE * 0.9)
    p.arc(32, 56, 14, 215, 325); p.arc(14, 58, 11, 215, 325, STROKE * 0.9); p.arc(50, 58, 11, 215, 325, STROKE * 0.9)
def whispers(p):
    p.rect(7, 10, 57, 42, 10); p.path([(18, 41), (14, 54), (28, 42)])
    for x in (22, 32, 42): p.dot(x, 26, 3.2)


# ---- world
def time_(p): p.ring(32, 32, 24); clockhands(p, 32, 32, -90, 0, 14, 11)
def serverTime(p):
    p.ring(32, 32, 24)
    for a in (0, 90, 180, 270):
        c, sn = math.cos(math.radians(a)), math.sin(math.radians(a))
        p.ln(32 + 15 * c, 32 + 15 * sn, 32 + 19 * c, 32 + 19 * sn, 3.5)
    clockhands(p, 32, 32, -90, 20, 11, 8)
def date(p):
    p.rect(8, 14, 56, 56, 6); p.ln(8, 27, 56, 27, 4); p.ln(21, 7, 21, 19); p.ln(43, 7, 43, 19)
    for x in (20, 32, 44):
        for y in (37, 47): p.dot(x, y, 2.6)
def coords(p):
    pts = p.arc(32, 26, 17, 140, 400); p.path([pts[-1], (32, 58), pts[0]]); p.dot(32, 26, 5)
def zone(p):
    p.path([(8, 16), (24, 10), (40, 16), (56, 10), (56, 48), (40, 54), (24, 48), (8, 54)], True)
    p.ln(24, 10, 24, 48, 4); p.ln(40, 16, 40, 54, 4)
def subzone(p):
    p.ln(30, 8, 30, 58); p.path([(30, 12), (50, 12), (57, 20), (50, 28), (30, 28)], True)
    p.path([(30, 36), (14, 36), (7, 44), (14, 52), (30, 52)], True)
def hearthstone(p):
    p.path([(6, 32), (32, 8), (58, 32)]); p.path([(14, 27), (14, 56), (50, 56), (50, 27)]); p.rect(26, 40, 38, 56, 2, 4)
def instances(p):
    p.ln(10, 56, 54, 56); p.ln(16, 56, 16, 30); p.ln(48, 56, 48, 30); p.arc(32, 30, 16, 180, 360)
    p.arc(32, 32, 7, 180, 360, 3.5); p.ln(25, 32, 25, 56, 3.5); p.ln(39, 32, 39, 56, 3.5)
def reset(p):
    pts = p.arc(32, 33, 21, -50, 270)
    x, y = pts[-1]
    th = math.radians(270)
    arrowhead(p, x, y, -math.sin(th), math.cos(th), 12)


# ---- professions and menu
def microMenu(p):
    p.rect(7, 8, 57, 56, 8); p.ln(18, 22, 46, 22); p.ln(18, 32, 46, 32); p.ln(18, 42, 46, 42)
def profession1(p):
    p.path([(8, 18), (50, 18), (58, 12), (58, 26), (46, 30), (38, 32), (38, 42), (48, 48), (48, 56), (16, 56), (16, 48), (26, 42), (26, 32), (14, 28)], True, 4.5)
def profession2(p):
    p.ring(32, 32, 14)
    for a in range(0, 360, 45):
        c, sn = math.cos(math.radians(a)), math.sin(math.radians(a))
        p.ln(32 + 17 * c, 32 + 17 * sn, 32 + 25 * c, 32 + 25 * sn, 6)
def cooking(p):
    p.rect(11, 30, 53, 54, 9); p.ln(7, 30, 57, 30); p.ln(32, 22, 32, 30)
    p.ln(22, 8, 22, 18, 4); p.ln(42, 8, 42, 18, 4)
def firstAid(p):
    p.rect(7, 7, 57, 57, 11); p.ln(32, 18, 32, 46, 6.5); p.ln(18, 32, 46, 32, 6.5)
def fishing(p):
    ellipse_arc(p, 26, 32, 18, 12, 0, 360); p.path([(44, 32), (57, 20), (57, 44)], True)
    p.dot(18, 29, 2.8)


ICONS = {fn.__name__.rstrip("_"): fn for fn in (
    gold, bags, durability, xp, level, itemLevel, speed, regen, stats, talents, rested, pet, weaponEnchant,
    longBuffs, corpse, quests, reputation, currency, ammo, goal, reagents, xpRate, goldSession,
    weaponSkills, legacy, comprehension, camping, honor, fps, latency, memory, volume, played, streamer,
    friends, guild, mail, loot, group, whispers, time_, serverTime, date, coords, zone, subzone,
    hearthstone, instances, reset, microMenu, profession1, profession2, cooking, firstAid, fishing)}

if __name__ == "__main__":
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Media", "Icons")
    os.makedirs(here, exist_ok=True)
    images = {}
    for name, fn in ICONS.items():
        pen = Pen()
        fn(pen)
        images[name] = pen.result()
        images[name].save(os.path.join(here, name + ".tga"))
    print(len(ICONS), "icons")
    if len(sys.argv) > 1:
        cols = 10
        rows = (len(images) + cols - 1) // cols
        cell = 150
        sheet = Image.new("RGBA", (cols * cell, rows * cell), (50, 50, 55, 255))
        d = ImageDraw.Draw(sheet)
        for i, (name, im) in enumerate(images.items()):
            x, y = (i % cols) * cell, (i // cols) * cell
            big = im.resize((96, 96), Image.LANCZOS)
            sheet.paste(big, (x + 27, y + 8), big)
            d.text((x + 6, y + 112), name, fill=(220, 220, 220, 255))
        sheet.save(sys.argv[1])
