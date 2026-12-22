#!/usr/bin/env python3
import os
import sys
from PIL import Image, ImageDraw, ImageFont

out_path = sys.argv[1] if len(sys.argv) > 1 else "wallpaper.png"
W, H = 1920, 1080
img = Image.new("RGB", (W, H), (15, 23, 42))
draw = ImageDraw.Draw(img)

# Subtle dark navy-to-slate vertical gradient
for y in range(H):
    t = y / (H - 1)
    r = int(12 + (24 - 12) * t)
    g = int(18 + (36 - 18) * t)
    b = int(34 + (58 - 34) * t)
    draw.line([(0, y), (W, y)], fill=(r, g, b))

# Subtle minimal accent ring in center
cx, cy = W // 2, H // 2 - 30
draw.ellipse((cx - 72, cy - 110, cx + 72, cy + 34), outline=(56, 189, 248), width=4)
draw.ellipse((cx - 52, cy - 90, cx + 52, cy + 14), outline=(99, 102, 241), width=2)

# Load font
font_title = None
font_sub = None
for fp in [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
]:
    if os.path.exists(fp):
        font_title = ImageFont.truetype(fp, 54)
        font_sub = ImageFont.truetype(fp.replace("-Bold", ""), 22) if os.path.exists(fp.replace("-Bold", "")) else ImageFont.truetype(fp, 22)
        break
if font_title is None:
    font_title = ImageFont.load_default()
    font_sub = ImageFont.load_default()

title = "Profesor OS"
sub = "Rápido  ·  Simple  ·  Ligero"

tb = draw.textbbox((0, 0), title, font=font_title)
tw = tb[2] - tb[0]
draw.text((cx - tw // 2, cy + 56), title, fill=(241, 245, 249), font=font_title)

sb = draw.textbbox((0, 0), sub, font=font_sub)
sw = sb[2] - sb[0]
draw.text((cx - sw // 2, cy + 126), sub, fill=(148, 163, 184), font=font_sub)

# Letter "P" inside the ring
pb = draw.textbbox((0, 0), "P", font=font_title)
pw = pb[2] - pb[0]
ph = pb[3] - pb[1]
draw.text((cx - pw // 2, cy - 38 - ph // 2 - 4), "P", fill=(224, 242, 254), font=font_title)

os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
img.save(out_path, "PNG")
print(f"Wallpaper generado en {out_path}")
