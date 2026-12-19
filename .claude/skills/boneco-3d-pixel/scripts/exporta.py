# Render do Blender -> folhas do jogo: assets/sprites/boneco3d/*.png + manifest_boneco3d.json (por cima do manifest.json, ver UiTema).
# uso: python exporta.py <ficha com "acoes">   (run.py chama no fim). Não precisa de Blender: cor e cabeça novas saem em segundos.
#
# "exporta" da ficha:  prefixo       nome das folhas no jogo (fight_player_, fighter_, opp_tank_)
#                      guarda_roupa  também as 5 luvas, o discípulo pronto (_disc) e o discípulo em camadas (_disc_layered)
#                      vira          personagem virado para a esquerda (adversário)
#                      ritmo         multiplica o fps (adversário lento < 1)
#                      alvo          {"de": ações, "x": px}: desloca o pivô para a luva encostar a x px do ponto onde o jogo põe o lutador
# Camadas: as mesmas do discípulo do jogo (docs no manifest, by_data_id.disciple_layers). O teste aqui embaixo monta as camadas pela
# regra do DiscVisual e exige resultado idêntico, pixel a pixel, ao quadro desenhado de uma vez só.
import collections, copy, json, os, sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import confere, ficha
import pixelize as px

JOGO = os.path.join(ficha.PROJ, "assets", "sprites")
SAIDA = os.path.join(JOGO, "boneco3d")
CAMINHO = os.path.join(JOGO, "manifest_boneco3d.json")
RES = "res://assets/sprites/boneco3d/"
BASE = ficha.le(JOGO, "manifest.json")
PAL = BASE["by_data_id"]["disciple_palette"]
CHAVE = {campo: {s: px.cor(v) for s, v in slots.items()} for campo, slots in PAL["keys"].items()}
CORTES = ("short", "buzz", "volume", "bun")
LUVAS = {"": ["r0", "r1", "r2", "r3"], **{"_" + k: list(v.values()) for k, v in BASE["palette_swap_glove"]["variants"].items() if k != "glove_old"}}
# símbolo da escola (R de raiz, 3x5): o mesmo do personagem_lib.gd SYMBOL.side / SYMBOL.leg
SIMBOLO = ("AA.", "A.A", "AA.", "A.A", "A.A")

_c = lambda campo, *slots: [CHAVE[campo][s] for s in slots]
PELE, TOPO = _c("skin", "shadow", "base", "light"), _c("top_color", "dark", "mid", "light")
DISC = {"skin": PELE, "shirt": PELE, "collar": PELE, "sleeve": PELE, "sock": PELE,
        "shorts": _c("shorts_color", "dark", "mid", "light"), "waist": _c("shorts_color", "mid", "band", "band")}
TOPS = {"tank": {"shirt": TOPO}, "tee": {"shirt": TOPO, "collar": TOPO, "sleeve": TOPO}}
MEIA = {"sock": _c("socks", "shadow", "base", "base")}
LEG_DISC = {"H": CHAVE["hair_color"]["dark"], "h": CHAVE["hair_color"]["light"], "b": CHAVE["hair_color"]["brow"],
            "S": PELE[0], "E": PELE[0], "m": PELE[0], "s": PELE[1], "l": PELE[2],
            "F": CHAVE["headband_color"]["light"], "G": CHAVE["headband_color"]["dark"]}


def vazio(b):
    return np.zeros((b.fh, b.fw, 4), np.uint8)


def so_diferenca(novo, velho):  # só os pixels que a peça de roupa muda
    out = novo.copy()
    out[(novo == velho).all(-1)] = 0
    return out


def soma(destino, camada):
    out = destino.copy()
    m = camada[..., 3] > 0
    out[m] = camada[m]
    return out


def simbolo(b, Q, marcador, materiais, espelho):
    # Estampa só onde há a roupa certa por baixo. De perfil e em guarda o braço tampa o peito: em cada quadro ela vai para o ponto
    # visível mais perto do marcador, com custo por se afastar do lugar que tinha no quadro anterior (não fica pulando).
    ids = [b.names.index(m) for m in materiais]
    letra = [(i, j) for j, l in enumerate(SIMBOLO) for i, ch in enumerate(l[::-1] if espelho else l) if ch == "A"]  # folha virada: a letra não vira
    folhas, antes = [], None
    for q in Q:
        pano = q.opaque & np.isin(q.pid, ids)
        x0, y0 = int(round(q.loc[marcador][0])) - 1, int(round(q.loc[marcador][1])) - 2
        vis = lambda dx, dy: [(x0 + dx + i, y0 + dy + j) for i, j in letra
                              if 0 <= y0 + dy + j < b.fh and 0 <= x0 + dx + i < b.fw and pano[y0 + dy + j, x0 + dx + i]]
        custo = lambda d: (3 * (len(letra) - len(vis(*d))) + np.hypot(*d) + (0.7 * np.hypot(d[0] - antes[0], d[1] - antes[1]) if antes else 0), d)
        antes = min(((dx, dy) for dy in range(-10, 11) for dx in range(-10, 11)), key=custo)
        out = vazio(b)
        for x, y in vis(*antes):
            out[y, x] = (*CHAVE["school_symbol"]["base"], 255)
        folhas.append(out)
    return folhas


def com_borda(b, ras, img, opaque):
    out = img.copy()
    out[px.borda(opaque)] = (*px.INK, 255)
    return out


class Quadro:
    """Um quadro de uma ação, com o que é comum a todas as roupas já calculado."""

    def __init__(self, b, clip, k, face, pose):
        self.b, self.face, self.pose = b, face, pose
        self.loc, self.ras = b.clips[clip]["locators"][k], px.raster(b, clip, k)

    def inteiro(self, cab, troca=None):
        return px.quadro(self.b, self.ras, self.b.rampas(troca), cab, self.loc, self.face, self.pose)

    def corpo(self, troca):
        img, self.opaque, self.pid = px.pinta(self.b, self.ras, self.b.rampas(troca))
        return com_borda(self.b, self.ras, img, self.opaque)

    def cabeca(self, cab):  # carimbo inteiro + o contorno dele onde não há corpo
        out, solido = vazio(self.b), self.opaque.copy()
        for (x, y), ch in px.carimbo(self.b, cab, self.loc, self.face, self.pose).items():
            out[y, x] = (*cab.legenda[ch], 255)
            solido[y, x] = True
        fora = px.borda(solido) & ~px.borda(self.opaque)
        out[fora] = (*px.INK, 255)
        return out

    def faixa(self, cab):
        out = vazio(self.b)
        for (x, y), ch in px.carimbo(self.b, cab, self.loc, self.face, self.pose).items():
            if ch in "FG":
                out[y, x] = (*cab.legenda[ch], 255)
        return out

    def mascara(self):
        out = vazio(self.b)
        out[px.na_frente(self.b, self.opaque, self.ras[3], self.loc)] = 255
        return out


def monta(base, cabeca, faixa, mascara):  # mesma ordem do DiscVisual.textura
    out = soma(base, cabeca)
    if faixa is not None:
        out = soma(out, faixa)
    m = (mascara[..., 3] > 0) & (base[..., 3] > 0)
    out[m] = base[m]
    return out


def visual_padrao(img):  # troca as cores-chave pelo visual padrão do discípulo
    out = img.copy()
    for campo, slots in CHAVE.items():
        op = next(o for o in PAL["options"][campo] if o["id"] == PAL["default"].get(campo, "blue"))
        for s, c in slots.items():
            if s in op["ramp"]:
                out[(img[..., :3] == c).all(-1) & (img[..., 3] > 0), :3] = px.cor(op["ramp"][s])
    return out


class Exporta:
    def __init__(self, nome):
        self.b = px.Boneco(nome)
        assert self.b.names.index("head") == px.CABECA_ID
        self.op = self.b.cfg["exporta"]
        self.cab = px.Cabeca(self.b.cfg["head"], self.b.cfg.get("head_legend"))
        self.sprites = {}
        self.pasta = os.path.join(SAIDA, nome)
        os.makedirs(self.pasta, exist_ok=True)
        for velho in os.listdir(self.pasta):
            if velho.endswith(".png"):
                os.remove(os.path.join(self.pasta, velho))
        self.problemas = []

    def grava(self, arquivo, quadros):
        if self.op.get("vira") or self.virado:
            quadros = [q[:, ::-1] for q in quadros]
        Image.fromarray(np.concatenate(quadros, 1)).save(os.path.join(self.pasta, arquivo + ".png"), optimize=True)
        return "%s%s/%s.png" % (RES, self.b.cfg["name"], arquivo)

    def rel(self, p, y_extra=0):  # ponto do render -> relativo ao pivô, já no lado certo
        x, y = round(p[0] - self.pivo[0]), round(p[1] - self.pivo[1]) + y_extra
        return [-x if self.op.get("vira") or self.virado else x, y]

    def acao(self, nome, a):
        b, op = self.b, self.op
        clip, src = a["clip"], a["src"]
        info = b.clips[clip]
        self.virado = a.get("vira", False)
        poses = px.head_poses(info["locators"], b.ppm)
        Q = [Quadro(b, clip, k, a.get("face") or b.rosto(clip, k), poses[k]) for k in src]
        locs = [q.loc for q in Q]
        self.pivo = list(b.meta["pivot"])
        if "hit" in a and nome in op.get("alvo", {}).get("de", []) or nome == "idle" and "alvo" in op:
            self.pivo[0] += self.recuo
        self.confere(nome, a, info)

        fps = round(a["fps"] * op.get("ritmo", 1), 2)
        pivo = [b.fw - self.pivo[0] if op.get("vira") or self.virado else self.pivo[0], self.pivo[1]]
        novo = {"frames": len(src), "fps": fps, "frame_size": [b.fw, b.fh], "pivot": pivo,
                "hands": [{"hand_front": self.rel(l["glove_left"]), "hand_back": self.rel(l["glove_right"])} for l in locs],
                "head_anchor": self.rel(locs[0]["head"], -11)}
        if "hit" in a:
            novo["hit_frame"] = a["hit"]
            novo["hit_point"] = self.rel(confere.luva_da_frente(locs[a["hit"]]))
        if nome.startswith("ko"):
            novo["ground_frame"] = a["chao"]  # sem herdar: o da folha velha é de outra queda
        ancoras = [{"face": q.face, "flipped": self.virado, "head": self.rel(q.loc["head"]), "head_rot": q.pose[1], "hip": self.rel(q.loc["hip"]),
                    "top": self.rel(q.loc["neck"]), "view": "side"} for q in Q]
        base = op["prefixo"] + nome
        if not op.get("guarda_roupa"):
            self.entra(base, {**novo, "file": self.grava(base, [q.inteiro(self.cab) for q in Q])})
            return
        # comuns a todas as luvas: cortes, faixa, roupas, meião, símbolo e máscara
        corpo0 = [q.corpo(DISC) for q in Q]
        tops = {t: [so_diferenca(q.corpo({**DISC, **tr}), c) for q, c in zip(Q, corpo0)] for t, tr in TOPS.items()}
        meia = [so_diferenca(q.corpo({**DISC, **MEIA}), c) for q, c in zip(Q, corpo0)]
        cortes = {c: px.Cabeca("disc_" + c, LEG_DISC) for c in CORTES}
        cabs = {c: [q.cabeca(cab) for q in Q] for c, cab in cortes.items()}
        cab_faixa = px.Cabeca("disc_short_faixa", LEG_DISC)
        faixa, masc = [q.faixa(cab_faixa) for q in Q], [q.mascara() for q in Q]
        peito = simbolo(b, Q, "sym_chest", ("shirt", "collar"), self.virado)
        coxa = simbolo(b, Q, "sym_leg", ("shorts",), self.virado)
        for q, c, i in zip(Q, corpo0, range(len(Q))):  # camadas montadas == desenhado de uma vez, em todos os cortes, nu e de camiseta
            for corte, cab in cortes.items():
                for t in (None, "tank", "tee"):
                    baixo = soma(c, tops[t][i]) if t else c
                    direto = q.inteiro(cab, {**DISC, **(TOPS[t] if t else {})})
                    assert (monta(baixo, cabs[corte][i], None, masc[i]) == direto).all(), (nome, i, corte, t)
        camadas = {"order": ["body", "top", "socks", "school_symbol", "head", "band", "front_mask"],
                   "top": {t: self.grava("%s_disc_top_%s" % (base, t), v) for t, v in tops.items()},
                   "socks": self.grava(base + "_disc_socks", meia),
                   "head": {c: self.grava("%s_disc_head_%s" % (base, c), v) for c, v in cabs.items()},
                   "band": self.grava(base + "_disc_band", faixa), "front_mask": self.grava(base + "_disc_front", masc),
                   "school_symbol": {"chest": self.grava(base + "_disc_symbol_chest", peito), "leg": self.grava(base + "_disc_symbol_leg", coxa)}}
        for luva, rampa in LUVAS.items():
            n = base + luva
            self.entra(n, {**novo, "file": self.grava(n, [q.inteiro(self.cab, {"glove": rampa}) for q in Q])})
            corpo = [q.corpo({**DISC, "glove": rampa}) for q in Q]
            pronto = [visual_padrao(monta(soma(c, t), h, None, m)) for c, t, h, m in zip(corpo, tops["tank"], cabs["short"], masc)]  # regata branca, como as outras folhas _disc
            self.entra(n + "_disc", {**novo, "file": self.grava(n + "_disc", pronto)})
            arq = self.grava(n + "_disc_body", corpo)
            self.entra(n + "_disc_layered", {**novo, "file": arq, "anchors": ancoras, "layers": {"body": arq, **camadas}})

    def confere(self, nome, a, info):  # o trecho que vai pro jogo, e só ele, passa pelas regras
        guarda = [self.b.clips[v["clip"]]["locators"][k] for v in [self.b.cfg["folhas"]["idle"]] for k in v["src"]]
        r = confere.confere(nome, info["locators"], guarda, {"janela": [min(a["src"]), max(a["src"])], "loop": nome == "run"})
        p = [x for x in r["problemas"]]
        if "hit" in a:
            locs, k = info["locators"], a["src"][a["hit"]]
            alc = lambda i: confere.luva_da_frente(locs[i])[0] - locs[i]["head"][0]
            if alc(k) < max(alc(i) for i in a["src"]) - 0.5:
                p.append("hit não é o quadro mais esticado")
        if p:
            self.problemas.append("%s: %s" % (nome, "; ".join(p)))

    def entra(self, nome, novo):
        velho = copy.deepcopy(BASE["sprites"][nome])  # posições, ordem de desenho, loop e afins continuam os do jogo
        for k in ("note", "frames_note", "hit_point_note", "note_disc", "same_as", "anchors", "layers", "scale"):
            velho.pop(k, None)
        if "hit_point" in novo and velho.get("positions", {}).get("foco_saco") and "fighter_" in nome:  # na sala o ponto é absoluto
            p = velho["positions"]["foco_saco"]
            novo = {**novo, "hit_point": [p[0] + novo["hit_point"][0], p[1] + novo["hit_point"][1]]}
        self.sprites[nome] = {**velho, **novo}

    def corda(self, a):
        # a corda 3D vira duas folhas do equipamento. O render já esconde o que passa atrás do corpo: tudo que aparece vai na folha da
        # frente e a de trás fica vazia. Último quadro = repouso: corda a prumo das luvas até o chão.
        b, ids = self.b, None
        linhas = []
        for k in a["src"][:-1]:
            op, pid, _, _ = px.raster(b, a["corda"], k)
            linhas.append(op & (pid == b.names.index("rope")))
        l, m = b.clips[a["clip"]]["locators"][a["src"][-1]], np.zeros((b.fh, b.fw), bool)
        chao = b.meta["pivot"][1]
        (x0, y0), (x1, y1) = (tuple(int(round(v)) for v in l[g][:2]) for g in ("glove_left", "glove_right"))
        m[y0 + 3:chao, x0] = m[y1 + 3:chao, x1] = True
        m[chao - 1, min(x0, x1):max(x0, x1) + 1] = True
        linhas.append(m)
        nada = self.grava("rope_vazia", [vazio(b)] * len(linhas))
        for nome, velho in BASE["sprites"].items():
            if not nome.startswith("rope_l") or "_swing" not in nome:
                continue
            e = {k: v for k, v in velho.items() if k != "frames_note"}
            e.update(frames=len(linhas), frame_size=[b.fw, b.fh], pivot=list(b.meta["pivot"]), file=nada)
            if "_back" not in nome:
                im = np.array(Image.open(os.path.join(JOGO, velho["file"].split("sprites/")[1])).convert("RGBA"))
                cores = collections.Counter(tuple(int(v) for v in c) for c in im[im[..., 3] > 0][:, :3])
                cores.pop(px.INK, None)
                c = max(sorted(cores), key=cores.get)
                q = []
                for mk in linhas:
                    f = vazio(b)
                    f[mk] = (*c, 255)
                    q.append(f)
                e["file"] = self.grava(nome, q)
            self.sprites[nome] = e

    def tudo(self):
        self.virado, folhas = False, self.b.cfg["folhas"]
        alvo, self.recuo = self.op.get("alvo"), 0
        if alvo:  # um recuo só para a parada e os golpes: o lutador não anda ao emendar um no outro
            alc = sorted(confere.luva_da_frente(self.b.clips[v["clip"]]["locators"][v["src"][v["hit"]]])[0] - self.b.meta["pivot"][0]
                         for n, v in folhas.items() if n in alvo["de"] and "hit" in v)
            self.recuo = round(alc[len(alc) // 2] - alvo["x"])
        for nome, a in folhas.items():
            self.acao(nome, a)
            if "corda" in a:
                self.corda(a)
        m = ficha.le(CAMINHO) if os.path.exists(CAMINHO) else {"_sobre": "Folhas do boneco 3D (.claude/skills/boneco-3d-pixel), gravadas pelo exporta.py. "
            "Entram por cima do manifest.json (UiTema.manifest). 'ligado' por ficha: false = volta a arte de antes, sem apagar nada.", "ligado": {}, "fichas": {}}
        m["ligado"].setdefault(self.b.cfg["name"], True)
        m["fichas"][self.b.cfg["name"]] = self.sprites
        with open(CAMINHO, "w", encoding="utf-8", newline="\n") as f:
            json.dump(m, f, ensure_ascii=False, indent="\t", sort_keys=True)
            f.write("\n")
        print("EXPORTA|%s|%d folhas, %d ações, recuo %d px" % (self.b.cfg["name"], len(self.sprites), len(folhas), self.recuo))
        for p in self.problemas:
            print("CONFERE|PROBLEMA|" + p)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    Exporta(sys.argv[1]).tudo()
