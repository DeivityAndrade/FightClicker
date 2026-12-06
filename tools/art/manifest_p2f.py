# Polimento 2f (Diretor de Arte): registra a arte da PEGADA no assets/sprites/manifest.json.
# Uso (depois do gerador; ver o topo de tools/art/make_arte_polimento2f.gd):
#   python tools/art/manifest_p2f.py <tmp>/out
#     <out> = saída do make_arte_polimento2f.gd (p2f_sprites.json, p2f_layout.json, p2f_camadas.json)
# Grava: sprites (fundo, parceiro, lutador plano + _layered, Osmar, barra, ícone) e minigame_layout.pegada.
# Só acrescenta/atualiza as chaves desta fase; lê o manifest na hora de gravar. Mantém tab, CRLF e UTF-8. Rodar de novo não muda nada.
import json, os, sys, copy

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
GL = ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]
GEN = " Gerador: tools/art/make_arte_polimento2f.gd + poses_p2f.py + manifest_p2f.py."


def head_extra(an):
    boxes = [a["head_box"] for a in an if a.get("head_box")]
    if boxes:
        x0 = min(b[0] for b in boxes); y0 = min(b[1] for b in boxes)
        x1 = max(b[0] + b[2] for b in boxes); y1 = max(b[1] + b[3] for b in boxes)
    for a in an:
        if boxes:
            a["head_box_max"] = [x0, y0, x1 - x0, y1 - y0]
        a.setdefault("flipped", False)
        for k in ("head", "hip", "top"):
            if k in a:
                a[k] = [int(round(v)) for v in a[k]]
        if "head_rot" in a and float(a["head_rot"]).is_integer():
            a["head_rot"] = int(a["head_rot"])
    h = an[0]["head"]
    return an, [h[0], h[1] - 11]


def layered(flat_id, base, gsuf, e, meta):
    d = "res://assets/sprites/disciple/"
    an, ha = head_extra(copy.deepcopy(meta[base + gsuf]["anchors"]))
    lay = {"body": d + base + gsuf + "_disc_body.png",
           "top": {"tank": d + base + "_disc_top_tank.png", "tee": d + base + "_disc_top_tee.png"},
           "socks": d + base + "_disc_socks.png",
           "school_symbol": {"chest": d + base + "_disc_symbol_chest.png", "leg": d + base + "_disc_symbol_leg.png"},
           "head": {c: d + base + "_disc_head_%s.png" % c for c in ["short", "buzz", "volume", "bun"]},
           "band": d + base + "_disc_band.png", "front_mask": d + base + "_disc_front.png",
           "order": ["body", "top", "socks", "school_symbol", "head", "band", "front_mask"]}
    out = {k: copy.deepcopy(v) for k, v in e.items() if k not in ("file", "note", "who")}
    out.update({"file": lay["body"], "palette_swap": "disciple_palette", "same_as": flat_id, "who": "discipulo",
                "layers": lay, "head_anchor": ha, "anchors": an,
                "note": "Discípulo EM CAMADAS (Polimento 2f): mesmos quadros, fps, pivô e contatos de %s; montar na ordem de "
                        "layers.order e trocar as cores-chave (by_data_id.disciple_palette). Desenhar x2 POR CIMA do parceiro "
                        "(minigame_layout.pegada)." % flat_id})
    return out


def main():
    O = sys.argv[1]
    S = json.load(open(os.path.join(O, "p2f_sprites.json"), encoding="utf-8"))
    meta = json.load(open(os.path.join(O, "p2f_camadas.json"), encoding="utf-8"))
    extra = {}
    for k in list(S):
        S[k]["note"] = S[k].get("note", "") + GEN
        for kk in ("frame_size", "pivot", "contact_frames", "contact_point", "nine_slice"):
            if kk in S[k]:
                S[k][kk] = [int(v) for v in S[k][kk]]
        for kk in ("frames", "loop_count"):
            if kk in S[k]:
                S[k][kk] = int(S[k][kk])
        if "head_anchor" in S[k]:
            S[k]["head_anchor"] = [int(v) for v in S[k]["head_anchor"]]
        if k.startswith("fight_player_pegada_"):
            nm = k[len("fight_player_pegada_"):-len("_disc")]
            gsuf = next((g for g in GL[1:] if nm.endswith(g)), "")
            acao = nm[:len(nm) - len(gsuf)] if gsuf else nm
            extra[k + "_layered"] = layered(k, "fight_player_pegada_" + acao, gsuf, S[k], meta)
    S.update(extra)
    for k, v in S.items():
        assert os.path.exists(os.path.join(ROOT, v["file"].replace("res://", ""))), "falta o PNG de " + k
        for lv in (v.get("layers") or {}).values():
            for p in (lv.values() if isinstance(lv, dict) else [lv]):
                if isinstance(p, str) and p.startswith("res://"):
                    assert os.path.exists(os.path.join(ROOT, p.replace("res://", ""))), "falta camada " + p
    lay = json.load(open(os.path.join(O, "p2f_layout.json"), encoding="utf-8"))
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    for k, v in S.items():
        m["sprites"][k] = v
    m["minigame_layout"]["pegada"] = lay
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: P2f já aplicado")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: P2f aplicado (%d sprites, minigame_layout.pegada)" % len(S))


if __name__ == "__main__":
    main()
