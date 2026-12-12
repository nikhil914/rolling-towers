"""Draws flat launcher icons with Pillow: icon_192.png plus adaptive foreground and background at 432."""
import os
from PIL import Image, ImageDraw

INK = (24, 26, 36, 255)
WHITE = (245, 245, 248, 255)
PALETTE = [(235, 80, 80, 255), (250, 170, 60, 255), (250, 220, 80, 255), (90, 200, 110, 255), (80, 150, 240, 255), (170, 110, 230, 255)]


def _hex(c):
    c = c.lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def _mark(slug, d, s):
    """Draws the mark centred in a square of size s (adaptive safe zone is the middle 66%)."""
    u = s / 12.0
    if slug == "hue_loop":
        d.rounded_rectangle([2 * u, 2 * u, 10 * u, 10 * u], radius=1.6 * u, outline=WHITE, width=int(0.7 * u))
        for i in range(3):
            for j in range(3):
                d.rectangle([3.6 * u + i * 1.65 * u, 3.6 * u + j * 1.65 * u, 4.95 * u + i * 1.65 * u, 4.95 * u + j * 1.65 * u], fill=PALETTE[(i + j * 2) % 6])
        d.ellipse([1.3 * u, 8.6 * u, 3.1 * u, 10.4 * u], fill=PALETTE[2], outline=INK, width=int(0.3 * u))
    elif slug == "slip_out":
        for k, (x, y) in enumerate([(3, 3), (3, 6.2), (6.4, 4.6)]):
            col = PALETTE[[4, 3, 1][k]]
            d.rounded_rectangle([x * u, y * u, (x + 2.4) * u, (y + 2.4) * u], radius=0.5 * u, fill=col)
            cx, cy = (x + 1.2) * u, (y + 1.2) * u
            d.polygon([(cx + 0.9 * u, cy), (cx - 0.4 * u, cy - 0.8 * u), (cx - 0.4 * u, cy + 0.8 * u)], fill=WHITE)
        d.polygon([(9.2 * u, 5.0 * u), (10.6 * u, 5.8 * u), (9.2 * u, 6.6 * u)], fill=WHITE)
    elif slug == "pantry_merge":
        d.rounded_rectangle([3.2 * u, 3.6 * u, 8.8 * u, 9.6 * u], radius=1.2 * u, fill=WHITE)
        d.rectangle([3.6 * u, 2.6 * u, 8.4 * u, 3.8 * u], fill=PALETTE[1])
        d.rounded_rectangle([3.8 * u, 6.0 * u, 8.2 * u, 9.0 * u], radius=0.8 * u, fill=PALETTE[0])
        d.ellipse([5.2 * u, 4.4 * u, 6.8 * u, 6.0 * u], fill=PALETTE[3])
    elif slug == "lucky_rolls":
        d.rounded_rectangle([2.6 * u, 2.6 * u, 9.4 * u, 9.4 * u], radius=1.4 * u, fill=WHITE)
        for px, py in [(4.2, 4.2), (7.8, 4.2), (6, 6), (4.2, 7.8), (7.8, 7.8)]:
            d.ellipse([(px - 0.65) * u, (py - 0.65) * u, (px + 0.65) * u, (py + 0.65) * u], fill=PALETTE[0])
    elif slug == "bannerfall":
        d.rectangle([3.4 * u, 2.2 * u, 4.1 * u, 10.2 * u], fill=WHITE)
        d.polygon([(4.1 * u, 2.6 * u), (9.4 * u, 2.6 * u), (8.0 * u, 4.6 * u), (9.4 * u, 6.6 * u), (4.1 * u, 6.6 * u)], fill=PALETTE[0])
        d.ellipse([5.4 * u, 3.6 * u, 7.0 * u, 5.6 * u], fill=PALETTE[2])


def draw(slug, bg, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    col = _hex(bg)
    big = 864
    icon = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(icon)
    d.rounded_rectangle([0, 0, big - 1, big - 1], radius=big // 5, fill=col)
    _mark(slug, d, big)
    icon.resize((192, 192), Image.LANCZOS).save(os.path.join(out_dir, "icon_192.png"))
    Image.new("RGBA", (432, 432), col).save(os.path.join(out_dir, "background.png"))
    fg = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    inner = Image.new("RGBA", (int(big * 0.62), int(big * 0.62)), (0, 0, 0, 0))
    _mark(slug, ImageDraw.Draw(inner), inner.size[0])
    fg.paste(inner, ((big - inner.size[0]) // 2, (big - inner.size[1]) // 2), inner)
    fg.resize((432, 432), Image.LANCZOS).save(os.path.join(out_dir, "foreground.png"))
