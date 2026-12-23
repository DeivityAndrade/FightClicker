# Folha de contato: cada clipe numa linha, quadros espaçados, ampliado (para olhar a pose e o pixel).
# uso: python sheet.py <out/personagem> <saida.png> [zoom] [max_quadros] [clipes...]
import json, os, sys
from PIL import Image

d, out = sys.argv[1], sys.argv[2]
zoom = int(sys.argv[3]) if len(sys.argv) > 3 else 4
maxf = int(sys.argv[4]) if len(sys.argv) > 4 else 8
only = sys.argv[5:]
with open(os.path.join(d, "meta.json")) as f:
    fw, fh = json.load(f)["frame"]
rows = []
for clip in only or sorted(c for c in os.listdir(d) if os.path.exists(os.path.join(d, c, "strip.png"))):
    s = Image.open(os.path.join(d, clip, "strip.png"))
    n = s.width // fw
    idx = sorted(set(round(i * (n - 1) / max(1, maxf - 1)) for i in range(min(n, maxf))))
    rows.append([s.crop((i * fw, 0, (i + 1) * fw, fh)) for i in idx])
W = max(len(r) for r in rows) * fw
sheet = Image.new("RGBA", (W, fh * len(rows)), (58, 58, 70, 255))
for y, r in enumerate(rows):
    for x, f in enumerate(r):
        sheet.alpha_composite(f, (x * fw, y * fh))
sheet.resize((sheet.width * zoom, sheet.height * zoom), Image.NEAREST).save(out)
print(out, sheet.size)
