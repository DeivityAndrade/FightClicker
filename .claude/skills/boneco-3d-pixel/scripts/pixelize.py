# Passes do Blender (supersample) -> pixel art na paleta do jogo. Determinístico: mesma entrada, mesmos pixels.
# uso: python pixelize.py <ficha> [clipes...]   (normalmente via run.py): grava strip.png/.gif/.json no ritmo do mocap, para olhar
# O exporta.py importa daqui as mesmas contas (raster, pinta, carimbo, contorno) para montar as folhas e camadas do jogo.
import os, re, sys, json
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import confere  # mesma regra de impacto da conferência
import ficha

ST = {  # estilo: ajustado uma vez, vale para todo personagem
    "light": [0.55, 0.65, 0.52],   # câmera: x = direita da tela (frente do lutador), y = cima, z = para o olho
    "bands": [0.28, 0.72],         # n·L abaixo de 0,28 = sombra; acima de 0,72 = luz
    "highlight": 0.93,             # 4º tom (só rampas com 4 cores)
    "coverage": 0.40,              # fração mínima do bloco coberta para virar pixel
    "inner_line_m": 0.06,          # salto de profundidade que vira linha interna
    "far_m": 0.06,                 # mais longe que o tronco + isso = tom abaixo
    "head_rot_step": 15,           # cabeça carimbada gira em degraus de 15°; abaixo de head_rot_dead fica reta
    "head_rot_dead": 10,
    "head_side_min": 2.5,          # frente na tela (px) mais curta que isso = rosto de frente/costas: segura o lado anterior
    "head_up_min": 2.5,            # vetor cima (px) mais curto que isso = topo para a câmera
    "head_side_sin": 0.5,          # cima e frente precisam formar mais de 30° na tela para trocar o lado
    "head_rest": 10.0,             # postura normal da cabeça no mocap (graus para a frente): só gira o carimbo o que fugir disso
    "head_offset": [0, 0],         # px, ajuste fino do carimbo da cabeça sobre o marcador
    "play_fps": 12,                # ritmo de sprite: poses-chave seguradas, tocadas a 12 fps
    "keys_per_s": 6,               # poses-chave por segundo (12 fps / 6 = cada pose segura ~2 tiques; 4 ficou travado)
    "key_min_px": 1.0,             # pose que foge menos que isso da interpolação não vira chave
}

# paleta = a do jogo (fonte única: tools/art/pixel_lib.gd)
with open(os.path.join(ficha.PROJ, "tools", "art", "pixel_lib.gd"), encoding="utf-8") as _f:
    PAL = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in re.findall(r'"(\w+)":\s*"([0-9a-f]{6})"', _f.read())}
INK = PAL["ink"]
# cabeça = mapa de pixels desenhado do jogo (cabecas.json, exportado do personagem_lib.gd), não o volume 3D
CABECAS = ficha.le(ficha.DADOS, "cabecas.json")
L = np.array(ST["light"], float)
L /= np.linalg.norm(L)
_lin = np.vectorize(lambda v: 12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055)


def cor(c):  # nome da paleta, "#rrggbb" ou "rrggbb"
    if isinstance(c, tuple):
        return c
    return PAL[c] if c in PAL else tuple(int(c.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))


class Cabeca:
    """Mapa de uma cabeça do jogo: linhas, expressões (linhas trocadas), âncora e cor de cada letra."""

    def __init__(self, nome, legenda=None):
        d = CABECAS[nome]
        self.rows, self.ax, self.ay = d["rows"], *d["anchor"]
        self.legenda = {k: cor(v) for k, v in {**d["legend"], **(legenda or {})}.items()}
        self.faces = {f: {int(k): v for k, v in m.items()} for f, m in d["faces"].items()}
        # "effort" (cenho franzido, dente cerrado) o jogo só tem em 3/4: desenhado sobre a cabeça padrão de perfil e levado para a
        # cabeça do personagem só onde ela tem rosto (cabelo, boné e barba ficam)
        if "effort" not in self.faces:
            p, muda = CABECAS["padrao"], {}
            for j, linha in {5: "HHHHHHsssbbl..", 11: "...SSsssxxxSs.."}.items():
                y = j + self.ay - p["anchor"][1]
                r = list(self.rows[y])
                for i, ch in enumerate(linha[:14]):
                    x = i + self.ax - p["anchor"][0]
                    if ch != p["rows"][j][i] and 0 <= x < len(r) and r[x] in "sSlebmxEuo":
                        r[x] = ch
                muda[y] = "".join(r)
            self.faces["effort"] = muda

    def linhas(self, face):
        rows = list(self.rows)
        for k, r in self.faces.get(face, {}).items():
            rows[k] = r
        return rows


class Boneco:
    """Ficha + render de um personagem: tudo que pinta um quadro."""

    def __init__(self, nome):
        self.cfg = ficha.carrega(nome)
        self.out = os.path.join(ficha.TMP, "out", self.cfg["name"])
        self.meta = ficha.le(self.out, "meta.json")
        self.clips = {c: ficha.le(self.out, c, "meta.json") for c in self.cfg["clips"] if os.path.exists(os.path.join(self.out, c, "meta.json"))}
        self.names = list(self.meta["ids"])
        self.id_rgb = _lin(np.array([self.meta["ids"][n] for n in self.names], float)) * 255  # o PNG sai em sRGB
        self.fw, self.fh = self.meta["frame"]
        self.ppm = self.meta["px_per_m"]

    def rampas(self, troca=None):
        # cava/decote ("collar"), manga, canela e cós: se a roupa não disser nada, são pele e calção
        m = {**self.cfg["materials"], **(troca or {})}
        for n, base in (("collar", "skin"), ("sleeve", "skin"), ("sock", "skin"), ("waist", "shorts")):
            m.setdefault(n, m[base])
        return [[cor(c) for c in m.get(n, ["ink"])] for n in self.names]

    def rosto(self, clip, k):  # nome fixo ou linha do tempo [[segundos, nome], ...] (vale a última já alcançada)
        return face_at(self.cfg["clips"][clip].get("face", "normal"), k / self.clips[clip]["fps"])


def srgb_to_lin(v):
    return np.where(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055) ** 2.4)


def load(path):
    return np.asarray(Image.open(path).convert("RGBA"), float) / 255.0


def raster(b, clip, i):
    # 3 passes de um quadro -> por pixel: (coberto, material, normal, profundidade)
    names, ss, (dmin, dmax) = b.names, b.meta["supersample"], b.meta["depth_range"]
    idp, nrm, dep = (load(os.path.join(b.out, clip, "raw", "%s_%03d.png" % (k, i))) for k in ("id", "nrm", "dep"))
    cov = idp[..., 3] > 0.5
    ids = np.argmin(((idp[..., None, :3] * 255 - b.id_rgb[None, None]) ** 2).sum(-1), -1)
    n = srgb_to_lin(nrm[..., :3]) * 2 - 1
    n[..., 2] *= -1  # câmera do Blender: z para dentro da tela; aqui z = para o olho
    z = dmin + srgb_to_lin(dep[..., 0]) * (dmax - dmin)
    H, W = b.fh, b.fw

    def blocks(a):
        return a.reshape(H, ss, W, ss, *a.shape[2:]).swapaxes(1, 2).reshape(H, W, ss * ss, *a.shape[2:])

    cb, ib, nb, zb = blocks(cov), blocks(ids), blocks(n), blocks(z)
    opaque = cb.mean(-1) >= ST["coverage"]
    zb = np.where(cb, zb, np.inf)
    # id do pixel: o mais frequente no bloco; empate -> o mais perto
    counts = np.stack([((ib == k) & cb).sum(-1) for k in range(len(names))], -1)
    near = np.stack([np.where((ib == k) & cb, zb, np.inf).min(-1) for k in range(len(names))], -1)
    score = counts * 1000 - near
    score[counts == 0] = -np.inf
    pid = score.argmax(-1)
    if "rope" in names:  # corda (1 px): ganha o bloco mesmo cobrindo pouco, senão some no fundo e atrás do corpo
        fino = counts[..., names.index("rope")] >= 2
        pid, opaque = np.where(fino, names.index("rope"), pid), opaque | fino
    sel = (ib == pid[..., None]) & cb
    nn = (nb * sel[..., None]).sum(-2)
    nn /= np.maximum(np.linalg.norm(nn, axis=-1, keepdims=True), 1e-6)
    pz = np.where(sel, zb, np.inf).min(-1)
    return opaque, pid, nn, pz


def neighbours(a, fill):
    p = np.pad(a, 1, constant_values=fill)
    return [p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]]


def limpa(opaque, pid):
    """Tira o volume 3D da cabeça (o mapa desenhado entra depois) e o pixel órfão (cercado por outro material)."""
    opaque = opaque & (pid != CABECA_ID)
    nb = neighbours(pid, -1)
    same = np.stack([x == pid for x in nb]).any(0)
    allv = np.stack(nb)
    uni = (allv == allv[0]).all(0) & (allv[0] >= 0)
    return opaque, np.where(opaque & ~same & uni, allv[0], pid)


CABECA_ID = 9  # posição de "head" em IDS (build_render.py); Boneco confere


def pinta(b, ras, rampas):
    """Corpo sem cabeça e sem contorno -> (imagem RGBA, coberto, material)."""
    opaque, pid, nn, pz = ras
    opaque, pid = limpa(opaque, pid)
    lam = (nn * L).sum(-1)
    H, W = pid.shape
    tor = opaque & (pid == b.names.index("shirt"))
    zc = np.median(pz[tor]) if tor.any() else np.median(pz[opaque])
    img = np.zeros((H, W, 4), np.uint8)
    for y in range(H):
        for x in range(W):
            if not opaque[y, x]:
                continue
            r = rampas[pid[y, x]]
            # rampa de 3: [sombra, base, luz]; de 4: + brilho; de 1: cor única
            if len(r) == 1:
                t = 0
            else:
                t = 0 if lam[y, x] < ST["bands"][0] else (1 if lam[y, x] < ST["bands"][1] else 2)
                if len(r) >= 4 and lam[y, x] >= ST["highlight"]:
                    t = 3
                t = min(t, len(r) - 1)
            if ST.get("far_m") and pz[y, x] > zc + ST["far_m"] and len(r) > 1:
                t = max(0, t - 1)  # lado de lá do corpo: um tom abaixo (separa braço/perna de trás)
            img[y, x] = (*r[t], 255)
    # linha interna: o pixel de trás encostado num da frente (salto de profundidade) escurece
    pzf = np.where(opaque, pz, np.inf)
    for (dy, dx) in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        q = np.roll(np.roll(pzf, dy, 0), dx, 1)
        with np.errstate(invalid="ignore"):
            mask = opaque & np.isfinite(q) & (pzf - q > ST["inner_line_m"])
        for y, x in zip(*np.nonzero(mask)):
            r = rampas[pid[y, x]]
            img[y, x] = (*(INK if len(r) == 1 else r[0]), 255)
    return img, opaque, pid


def borda(solid):  # contorno ink de 1 px por fora da silhueta
    return ~solid & np.stack(neighbours(solid, False)).any(0)


def na_frente(b, opaque, pz, loc):
    """Pixels do corpo na frente da cabeça (luva no rosto): ficam por cima do carimbo."""
    return opaque & (pz < loc["head"][2] - b.cfg["body"]["head"][0])


def carimbo(b, cab, loc, face, pose):
    """Mapa da cabeça girado e posicionado -> {(x, y): letra}, sem esconder o que fica atrás da luva."""
    rows = cab.linhas(face)
    mirror, ang = pose
    ax, ox = cab.ax, ST["head_offset"][0]
    if mirror:
        rows = [r[::-1] for r in rows]
        ax, ox = len(rows[0]) - 1 - ax, -ox
    px, py = int(round(loc["head"][0])) + ox, int(round(loc["head"][1])) + ST["head_offset"][1]
    return {(px + dx, py + dy): ch for (dx, dy), ch in rotate_head(rows, ang, ax, cab.ay, cab.legenda).items()
            if 0 <= py + dy < b.fh and 0 <= px + dx < b.fw}


def quadro(b, ras, rampas, cab, loc, face, pose):
    """Quadro inteiro: corpo + cabeça + contorno."""
    img, opaque, _ = pinta(b, ras, rampas)
    frente = na_frente(b, opaque, ras[3], loc)
    for (x, y), ch in carimbo(b, cab, loc, face, pose).items():
        if not frente[y, x]:
            img[y, x] = (*cab.legenda[ch], 255)
    img[borda(img[..., 3] > 0)] = (*INK, 255)
    return img


def head_angle(l):
    return float(np.degrees(np.arctan2(l["head_top"][0] - l["head"][0], l["head"][1] - l["head_top"][1])))  # + = topo para a frente


def head_poses(locs, ppm):
    # (espelha?, ângulo) de cada quadro do clipe, numa passada só. O mapa é de perfil para a direita.
    # Lado = sinal de cima x frente na tela (head->head_top, head->head_front); positivo = rosto para a direita.
    # Rosto apontando para a câmera / para longe (frente curta na tela): segura o lado do quadro anterior (não pisca).
    out, mirror = [], False
    for l in locs:
        ux, uy = l["head_top"][0] - l["head"][0], l["head_top"][1] - l["head"][1]
        fx, fy = l["head_front"][0] - l["head"][0], l["head_front"][1] - l["head"][1]
        lu, lf = np.hypot(ux, uy), np.hypot(fx, fy)
        up_ok = lu >= ST["head_up_min"] and lu >= abs(l["head_top"][2] - l["head"][2]) * ppm  # topo mais de lado que para a câmera
        f_ok = lf > ST["head_side_min"] and lf >= abs(l["head_front"][2] - l["head"][2]) * ppm  # rosto mais de perfil que de frente
        if up_ok and f_ok and abs(ux * fy - uy * fx) > ST["head_side_sin"] * lu * lf:
            mirror = ux * fy - uy * fx < 0  # só troca com o perfil bem definido; senão segura o lado anterior (não pisca)
        if not up_ok and f_ok:  # topo apontado para a câmera: "cima" vem da frente girada 90°
            ux, uy = (-fy, fx) if mirror else (fy, -fx)
        ang = float(np.degrees(np.arctan2(ux, -uy))) - (-ST["head_rest"] if mirror else ST["head_rest"])
        ang = (ang + 180) % 360 - 180
        out.append((mirror, 0.0 if abs(ang) < ST["head_rot_dead"] else round(ang / ST["head_rot_step"]) * ST["head_rot_step"]))
    return out


FEAT = set("exbmE")  # traços (olho, sobrancelha, boca, orelha): giram como peças rígidas, sem deformar
SUB = [(k + 0.5) / 4 - 0.5 for k in range(4)]


def feature_groups(rows):
    # traços vizinhos (8 direções) formam uma peça: sobrancelha + olho andam juntos, a boca é outra peça
    seen, groups = set(), []
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch in FEAT and (i, j) not in seen:
                stack, g = [(i, j)], []
                seen.add((i, j))
                while stack:
                    x, y = stack.pop()
                    g.append((x, y, rows[y][x]))
                    for nx in (x - 1, x, x + 1):
                        for ny in (y - 1, y, y + 1):
                            if 0 <= ny < len(rows) and 0 <= nx < len(rows[ny]) and rows[ny][nx] in FEAT and (nx, ny) not in seen:
                                seen.add((nx, ny))
                                stack.append((nx, ny))
                groups.append(g)
    return groups


def scale2x(g):
    # Scale2x (EPX) numa grade de letras: dobra o tamanho mantendo diagonais lisas (base do RotSprite)
    H, W = len(g), len(g[0])
    at = lambda x, y: g[y][x] if 0 <= y < H and 0 <= x < W else "."
    out = [[None] * (2 * W) for _ in range(2 * H)]
    for y in range(H):
        for x in range(W):
            P, A, B, C, D = g[y][x], at(x, y - 1), at(x + 1, y), at(x - 1, y), at(x, y + 1)
            out[2 * y][2 * x] = A if C == A and C != D and A != B else P
            out[2 * y][2 * x + 1] = B if A == B and A != C and B != D else P
            out[2 * y + 1][2 * x] = C if D == C and D != B and C != A else P
            out[2 * y + 1][2 * x + 1] = D if B == D and B != A and D != C else P
    return out


def rotate_head(rows, ang, ax, ay, letras):
    # mapa girado -> {(dx, dy) a partir da âncora: letra}. Silhueta e sombras: RotSprite (Scale2x 3x = 8x, gira,
    # amostra o centro de cada pixel): mantém nariz, cabelo e contorno sem serrilha nem pixel solto.
    # Traços: cada peça leva o centro girado pelo ângulo todo, mas o desenho dela só gira em passos de 90° (exato),
    # então olho/boca nunca esticam, encolhem ou se espalham (girar pixel a pixel deixava a boca torta e o olho solto).
    c, s = np.cos(np.radians(ang)), np.sin(np.radians(ang))
    big = [["s" if ch in FEAT else (ch if ch in letras else ".") for ch in r] for r in rows]
    for _ in range(3):
        big = scale2x(big)
    out = {}
    for y in range(-12, 13):
        for x in range(-12, 13):
            u, v = c * x + s * y + ax + 0.5, -s * x + c * y + ay + 0.5  # rotação inversa, em pixels do desenho
            i, j = int(np.floor(u * 8)), int(np.floor(v * 8))
            if 0 <= j < len(big) and 0 <= i < len(big[0]) and big[j][i] != ".":
                out[(x, y)] = big[j][i]
    q = int(np.floor(ang / 90 + 0.5)) % 4
    for g in feature_groups(rows):
        cx = sum(p[0] for p in g) / len(g) - ax
        cy = sum(p[1] for p in g) / len(g) - ay
        rx, ry = c * cx - s * cy, s * cx + c * cy
        for i, j, ch in g:
            ox, oy = i - ax - cx, j - ay - cy
            for _ in range(q):
                ox, oy = -oy, ox
            out[(int(np.floor(rx + ox + 0.5)), int(np.floor(ry + oy + 0.5)))] = ch
    return out


_rows0 = ["....", ".ss.", ".se.", "...."]
assert rotate_head(_rows0, 0, 1, 1, "se") == {(0, 0): "s", (1, 0): "s", (0, 1): "s", (1, 1): "e"}
for _a in (15, 30, 45, 60, 90, -45, -120):  # peças rígidas: mesma quantidade de pixels e mesmo desenho (a menos de 90°)
    _p = CABECAS["padrao"]
    _r = rotate_head(_p["rows"], _a, *_p["anchor"], _p["legend"])
    assert sum(v in FEAT for v in _r.values()) == sum(ch in FEAT for r in _p["rows"] for ch in r), _a


def face_at(face, t):
    # "face" do clipe: nome fixo ou linha do tempo [[segundos, nome], ...] (vale a última já alcançada)
    if isinstance(face, str):
        return face
    return [n for s, n in face if s <= t + 1e-6][-1] if face and face[0][0] <= t + 1e-6 else "normal"


assert face_at([[0, "normal"], [0.3, "pain"]], 0.2) == "normal" and face_at([[0, "normal"], [0.3, "pain"]], 0.3) == "pain"


def key_poses(locs, src_fps, forced=()):
    # poses-chave (Douglas-Peucker guloso no tempo): entra, uma a uma, a pose que mais foge da linha reta entre as chaves
    # vizinhas (luvas + cabeça), até keys_per_s chaves por segundo ou erro abaixo de key_min_px
    P = np.array([[*l["glove_left"][:2], *l["glove_right"][:2], *l["head"][:2]] for l in locs], float).reshape(len(locs), 3, 2)
    keys = sorted({0, len(locs) - 1, *forced})  # forced = impacto do golpe: a luva mais esticada SEMPRE aparece
    want = max(len(keys), round(len(locs) / src_fps * ST["keys_per_s"]))
    while len(keys) < want:
        best = (ST["key_min_px"], None)
        for a, b in zip(keys, keys[1:]):
            if b - a < 3:  # chave vizinha colada não vira segura; mantém ao menos 1 quadro-fonte entre elas
                continue
            t = (np.arange(a + 2, b - 1) - a) / (b - a)
            err = np.linalg.norm(P[a + 2:b - 1] - (P[a] + (P[b] - P[a]) * t[:, None, None]), axis=-1).max(-1)
            if len(err) and err.max() > best[0]:
                best = (err.max(), a + 2 + int(err.argmax()))
        if best[1] is None:
            break
        keys = sorted(keys + [best[1]])
    return keys


def timeline(keys, n, src_fps):
    # cada tique de play_fps mostra a última chave já alcançada = segura (hold) até a próxima
    out = []
    for j in range(max(1, round(n / src_fps * ST["play_fps"]))):
        f = j / ST["play_fps"] * src_fps
        out.append(max(k for k in keys if k <= f + 1e-6))
    return out


assert timeline([0, 3, 9], 12, ST["play_fps"]) == [0, 0, 0, 3, 3, 3, 3, 3, 3, 9, 9, 9]

def main():
    b = Boneco(sys.argv[1])
    assert b.names.index("head") == CABECA_ID
    cab, rampas = Cabeca(b.cfg["head"], b.cfg.get("head_legend")), b.rampas()
    for clip in sys.argv[2:] or b.clips:
        info, cc = b.clips[clip], b.cfg["clips"][clip]
        locs, d = info["locators"], os.path.join(b.out, clip)
        imp = confere.confere(clip, locs, b.clips["idle"]["locators"], cc).get("impacto") if "idle" in b.clips and "quadros" not in cc else None
        todas = cc.get("keys") == "todas" or "quadros" in cc  # loop (corrida, corda): sem segura, todo quadro no fps do mocap
        keys = cc.get("quadros", list(range(len(locs)))) if todas else key_poses(locs, info["fps"], [] if imp is None else [imp])
        fps = info["fps"] if todas else ST["play_fps"]
        poses = head_poses(locs, b.ppm)
        shaded = {k: quadro(b, raster(b, clip, k), rampas, cab, locs[k], b.rosto(clip, k), poses[k]) for k in keys}
        tl = keys if todas else timeline(keys, info["frames"], info["fps"])
        frames = [shaded[k] for k in tl]
        hit = {} if imp is None else {"hit_frame": tl.index(imp), "hit_point": [round(v) for v in confere.luva_da_frente(locs[imp])[:2]]}
        with open(os.path.join(d, "strip.json"), "w", encoding="utf-8") as f:
            json.dump({"frames": len(frames), "fps": fps, "frame_size": [b.fw, b.fh], "src": tl, **hit}, f)
        Image.fromarray(np.concatenate(frames, 1)).save(os.path.join(d, "strip.png"))  # chave repetida = segura
        gif = []
        for f in frames:
            im = Image.new("RGBA", (b.fw, b.fh), (58, 58, 70, 255))
            im.alpha_composite(Image.fromarray(f))
            gif.append(im.resize((b.fw * 4, b.fh * 4), Image.NEAREST).convert("P", palette=Image.ADAPTIVE))
        gif[0].save(os.path.join(d, "preview.gif"), save_all=True, append_images=gif[1:], duration=int(1000 / fps), loop=0, disposal=2)
        print("PIX|%s|%d chaves de %d -> %d quadros a %d fps" % (clip, len(keys), info["frames"], len(frames), fps))


if __name__ == "__main__":
    main()
