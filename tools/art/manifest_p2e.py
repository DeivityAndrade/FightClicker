# Polimento 2e (Diretor de Arte): registra a arte do NA MEDIDA no assets/sprites/manifest.json.
# Uso (depois dos dois geradores; ver o topo de tools/art/make_arte_polimento2e.gd):
#   python tools/art/manifest_p2e.py <tmp>/out_j <tmp>/out
#     <out_j> = saída do make_golpes_jogador.gd com golpes_p2e.json (lutador BUFANDO, 5 luvas + camadas)
#     <out>   = saída do make_arte_polimento2e.gd (p2e_sprites.json e p2e_layout.json)
# 1) copia as folhas do lutador de <out_j> para assets/sprites/fight e assets/sprites/disciple;
# 2) grava no manifest: sprites (fundo, cordas, parceiro, Osmar, sopro, ícone, lutador plano + _layered) e minigame_layout.medida.
# Só acrescenta/atualiza as chaves desta lista; lê o manifest na hora de gravar. Mantém tab, CRLF e UTF-8. Rodar de novo não muda nada.
import json, os, sys, shutil

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
GL = ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]
GEN = " Gerador: tools/art/make_arte_polimento2e.gd + poses_p2e.py (lutador: make_golpes_jogador.gd com golpes_p2e.json) + manifest_p2e.py."
MOUTH = [[13, -64], [13, -65]]
NOTA = ("Polimento 2e, Na Medida: BUFANDO (vermelho e caiu na finta, D5: perde 1 ponto). Ombros caídos, guarda frouxa no peito, "
        "cabeça baixa e para a frente, bochecha cheia (0) e soltando o ar (1); loop durante a pausa de 0,9 s, a partir do hit_frame "
        "do spar_partner_box_block_tap. mouth_point = boca por quadro (relativa ao pivô; o sopro medida_fx_puff sai dali). "
        "Desenhar x2 com o pivô em minigame_layout.medida.fighter_feet.")


def copia(J):
    n = 0
    for sub in ("fight", "disciple"):
        src = os.path.join(J, sub)
        dst = os.path.join(ROOT, "assets", "sprites", sub)
        for f in sorted(os.listdir(src)):
            if f.startswith("fight_player_medida_") and f.endswith(".png"):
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
    out = {k: e[k] for k in ["action", "facing", "fps", "frame_size", "frames", "loop", "pivot", "mouth_point"] if k in e}
    out.update({"file": lay["body"], "palette_swap": "disciple_palette", "same_as": flat_id, "who": "discipulo",
                "layers": lay, "head_anchor": [h[0], h[1] - 10], "anchors": an,
                "note": "Discípulo EM CAMADAS (Polimento 2e): mesmos quadros, fps e pivô de %s; montar na ordem de layers.order e "
                        "trocar as cores-chave (by_data_id.disciple_palette). Desenhar x2 (minigame_layout.medida)." % flat_id})
    return out


def lutador(J):
    gm = json.load(open(os.path.join(J, "golpes_manifest.json"), encoding="utf-8"))
    cam = json.load(open(os.path.join(J, "disciple", "camadas_golpes.json"), encoding="utf-8"))
    S = {}
    for g in GL:
        k = "fight_player_medida_puff%s_disc" % g
        e = dict(gm[k])
        e["frame_size"] = [int(v) for v in e["frame_size"]]
        e["pivot"] = [int(v) for v in e["pivot"]]
        e["loop"] = True
        e["who"] = "discipulo"
        e["mouth_point"] = MOUTH
        e["scale"] = 2
        e["note"] = NOTA
        S[k] = e
        S[k + "_layered"] = layered(k, "fight_player_medida_puff", g, e, cam)
    return S


def main():
    J, O = sys.argv[1], sys.argv[2]
    nc = copia(J)
    S = json.load(open(os.path.join(O, "p2e_sprites.json"), encoding="utf-8"))
    for k in S:
        S[k]["note"] = S[k].get("note", "") + GEN
    S.update(lutador(J))
    for k, v in S.items():
        f = v["file"].replace("res://", "")
        assert os.path.exists(os.path.join(ROOT, f)), "falta o PNG de " + k + ": " + f
        for lv in (v.get("layers") or {}).values():
            for p in (lv.values() if isinstance(lv, dict) else [lv]):
                if isinstance(p, str) and p.startswith("res://"):
                    assert os.path.exists(os.path.join(ROOT, p.replace("res://", ""))), "falta camada " + p
    lay = json.load(open(os.path.join(O, "p2e_layout.json"), encoding="utf-8"))
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    for k, v in S.items():
        m["sprites"][k] = v
    m["minigame_layout"]["medida"] = lay
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: P2e já aplicado (%d PNG copiados)" % nc)
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: P2e aplicado (%d sprites, minigame_layout.medida; %d PNG do lutador copiados)" % (len(S), nc))


if __name__ == "__main__":
    main()
