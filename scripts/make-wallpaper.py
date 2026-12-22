#!/usr/bin/env python3
import os
import sys
from PIL import Image, ImageDraw, ImageFont

out_dir = sys.argv[1] if len(sys.argv) > 1 else "."
os.makedirs(out_dir, exist_ok=True)

# --- 1. Wallpaper limpio con solo círculo y "HP" al centro (supersampled 2x para bordes suaves) ---
W, H = 1920, 1080
S = 2
img = Image.new("RGB", (W * S, H * S), (11, 17, 32))
draw = ImageDraw.Draw(img)

for y in range(H * S):
    t = y / (H * S - 1)
    r = int(11 + (22 - 11) * t)
    g = int(17 + (32 - 17) * t)
    b = int(32 + (54 - 32) * t)
    draw.line([(0, y), (W * S, y)], fill=(r, g, b))

cx, cy = (W * S) // 2, (H * S) // 2
rad = 115 * S
# Círculo limpio y sutil
draw.ellipse(
    (cx - rad, cy - rad, cx + rad, cy + rad),
    fill=(17, 25, 45),
    outline=(226, 232, 240),
    width=4 * S,
)

font_hp = None
for fp in [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
]:
    if os.path.exists(fp):
        font_hp = ImageFont.truetype(fp, 78 * S)
        break
if font_hp is None:
    font_hp = ImageFont.load_default()

text = "HP"
tb = draw.textbbox((0, 0), text, font=font_hp)
tw = tb[2] - tb[0]
th = tb[3] - tb[1]
draw.text((cx - tw // 2 - tb[0], cy - th // 2 - tb[1]), text, fill=(248, 250, 252), font=font_hp)

wallpaper = img.resize((W, H), Image.LANCZOS)
wp_path = os.path.join(out_dir, "wallpaper.png")
wallpaper.save(wp_path, "PNG")
print(f"Wallpaper generado en {wp_path}")

# --- 2. Ícono limpio de solcito para el brillo en la barra inferior (48x48 supersampled -> 24x24) ---
import math
IS = 96
sun = Image.new("RGBA", (IS, IS), (0, 0, 0, 0))
sd = ImageDraw.Draw(sun)
sc = IS // 2
color = (241, 245, 249, 255)

# Centro del sol
sr = 16
sd.ellipse((sc - sr, sc - sr, sc + sr, sc + sr), fill=color)

# 8 rayos limpios
for i in range(8):
    ang = i * (math.pi / 4)
    x1 = sc + math.cos(ang) * 24
    y1 = sc + math.sin(ang) * 24
    x2 = sc + math.cos(ang) * 36
    y2 = sc + math.sin(ang) * 36
    sd.line([(x1, y1), (x2, y2)], fill=color, width=7)

sun_small = sun.resize((22, 22), Image.LANCZOS)
sun_path = os.path.join(out_dir, "sun.png")
sun_small.save(sun_path, "PNG")
print(f"Ícono de brillo generado en {sun_path}")

# --- 3. Ícono limpio de parlante para el volumen en la barra inferior ---
vol = Image.new("RGBA", (IS, IS), (0, 0, 0, 0))
vd = ImageDraw.Draw(vol)
# Cuerpo del parlante
vd.polygon([(16, 36), (34, 36), (54, 18), (54, 78), (34, 60), (16, 60)], fill=color)
# Ondas de sonido
vd.arc((48, 30, 72, 66), start=-55, end=55, fill=color, width=6)
vd.arc((56, 20, 86, 76), start=-55, end=55, fill=color, width=6)
vol_small = vol.resize((22, 22), Image.LANCZOS)
vol_path = os.path.join(out_dir, "volume.png")
vol_small.save(vol_path, "PNG")
print(f"Ícono de volumen generado en {vol_path}")
