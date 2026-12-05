# Polimento 2c (Diretor de Arte): registra a arte da DEMONSTRAÇÃO NA PRAÇA no assets/sprites/manifest.json.
# Uso (depois dos dois geradores; ver o topo de tools/art/make_arte_polimento2c.gd):
#   python tools/art/manifest_p2c.py <tmp>/out_j <tmp>/out
#     <out_j> = saída do make_golpes_jogador.gd com golpes_p2c.json (lutador, 5 luvas + camadas)
#     <out>   = saída do make_arte_polimento2c.gd (p2c_sprites.json e p2c_layout.json)
# 1) copia as folhas do lutador de <out_j> para assets/sprites/characters e assets/sprites/disciple;
# 2) grava no manifest: sprites (cenário, pilhas, público, vulto, ícone, lutador plano + _layered) e minigame_layout.demo.
# Só acrescenta/atualiza as chaves desta lista; lê o manifest na hora de gravar. Mantém tab, CRLF e UTF-8. Rodar de novo não muda nada.
import json, os, sys, shutil

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
GL = ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]
GEN = " Gerador: tools/art/make_arte_polimento2c.gd + poses_p2c.py (lutador: make_golpes_jogador.gd com golpes_p2c.json) + manifest_p2c.py."
NOTA = {
    "demo_idle": "Demonstração, PARADO ao lado da pilha (loop, respira).",
    "demo_charge": "CARREGANDO: 0 começo, 1 meio, 2 punho lá em cima (tenso). Quadro = min(floor(p*3), 2) pela posição p do ponteiro; o 2 fica até soltar.",
    "demo_strike": "QUEBROU: martelo de cima para baixo que atravessa a pilha. No hit_frame (2) trocar a pilha pela demo_pile_*_break; depois fica de pé satisfeito.",
    "demo_miss_early_1": "CEDO com 1 unidade na pilha: a mão bate em cima e fica parada, cara de 'ué'. Segurar o último quadro até o miss_s acabar. Sem dor.",
    "demo_miss_early_2": "CEDO com 2 unidades na pilha (a mão para no topo de 2). Segurar o último quadro. Sem dor.",
    "demo_miss_early_3": "CEDO com 3 unidades na pilha (a mão para no topo de 3). Segurar o último quadro. Sem dor.",
    "demo_miss_late": "TARDE (bateu no ar): o martelo passa da ponta da pilha, meio passo, quase perde o equilíbrio e volta sem graça. Segurar o último quadro. Sem dor.",
}
LOOP = {"demo_idle"}


def copia(J):
    n = 0
    for sub in ("characters", "disciple"):
        src = os.path.join(J, sub)
        dst = os.path.join(ROOT, "assets", "sprites", sub)
        for f in sorted(os.listdir(src)):
            if f.startswith("fighter_demo_") and f.endswith(".png"):
                a, b = os.path.join(src, f), os.path.join(dst, f)
                if not os.path.exists(b) or open(a, "rb").read() != open(b, "rb").read():
                    shutil.copyfile(a, b)
                    n += 1
    return n


def layered(flat_id, base, gsuf, e, cam):
    d = "res://assets/sprites/disciple/"
    an = cam[base]["anchors"]
    for a in an:
        a.setdefault("flipped", False)
    h = an[0]["head"]
    lay = {"body": d + base + gsuf + "_disc_body.png",
           "top": {"tank": d + base + "_disc_top_tank.png", "tee": d + base + "_disc_top_tee.png"},
           "socks": d + base + "_disc_socks.png",
           "school_symbol": {"chest": d + base + "_disc_symbol_chest.png", "leg": d + base + "_disc_symbol_leg.png"},
           "head": {c: d + base + "_disc_head_%s.png" % c for c in ["short", "buzz", "volume", "bun"]},
           "band": d + base + "_disc_band.png", "front_mask": d + base + "_disc_front.png",
           "order": ["body", "top", "socks", "school_symbol", "head", "band", "front_mask"]}
    out = {k: e[k] for k in ["action", "facing", "fps", "frame_size", "frames", "loop", "pivot"] if k in e}
    out.update({"file": lay["body"], "palette_swap": "disciple_palette", "same_as": flat_id, "who": "discipulo",
                "layers": lay, "head_anchor": [h[0], h[1] - 10], "anchors": an,
                "note": "Discípulo EM CAMADAS (Polimento 2c): mesmos quadros, fps, pivô e hit de %s; montar na ordem de layers.order e "
                        "trocar as cores-chave (by_data_id.disciple_palette). Símbolo R já no lado certo (folha não espelhada)." % flat_id})
    return out


def lutador(J):
    gm = json.load(open(os.path.join(J, "golpes_manifest.json"), encoding="utf-8"))
    cam = json.load(open(os.path.join(J, "disciple", "camadas_golpes.json"), encoding="utf-8"))
    S = {}
    for nm in NOTA:
        for g in GL:
            k = "fighter_%s%s_disc" % (nm, g)
            e = dict(gm[k])
            e.pop("positions", None)
            e["frame_size"] = [int(v) for v in e["frame_size"]]
            e["pivot"] = [int(v) for v in e["pivot"]]
            e["loop"] = nm in LOOP
            e["action"] = nm
            e["who"] = "discipulo"
            if nm in ("demo_strike", "demo_miss_late") or nm.startswith("demo_miss_early"):
                e["hit_frame"] = int(e["hit_frame"])
                e["hit_point"] = [float(v) for v in e["hit_point"]]
                e["hold_last"] = True
            else:
                e.pop("hit_frame", None)
                e.pop("hit_point", None)
            if nm == "demo_charge":
                e["fps"] = 0.0
                e["frame_by"] = "fill"
            e["note"] = "Polimento 2c: " + NOTA[nm] + " Mãos nuas: as 5 luvas dão o mesmo corpo. Tela: minigame_layout.demo.fighter_spot (pivô nos pés)."
            S[k] = e
            S[k + "_layered"] = layered(k, "fighter_" + nm, g, e, cam)
    return S


def main():
    J, O = sys.argv[1], sys.argv[2]
    nc = copia(J)
    S = json.load(open(os.path.join(O, "p2c_sprites.json"), encoding="utf-8"))
    for k in S:
        S[k]["note"] = S[k].get("note", "") + GEN
    S.update(lutador(J))
    for k, v in S.items():
        f = v["file"].replace("res://", "")
        assert os.path.exists(os.path.join(ROOT, f)), "falta o PNG de " + k + ": " + f
    lay = json.load(open(os.path.join(O, "p2c_layout.json"), encoding="utf-8"))
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    for k, v in S.items():
        m["sprites"][k] = v
    m["minigame_layout"]["demo"] = lay
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: P2c já aplicado (%d PNG copiados)" % nc)
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: P2c aplicado (%d sprites, minigame_layout.demo; %d PNG do lutador copiados)" % (len(S), nc))


if __name__ == "__main__":
    main()
