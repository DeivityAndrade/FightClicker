# Polimento 1 (P1a), item 3 (Artista de Personagens): registra no manifest o JOGO DE CHÃO do Jiu-jitsu no boneco.
# Rodar depois do make_sprites_jj_chao.gd (que grava tools/art/jj_chao_meta.json com as âncoras das camadas):
#   python tools/art/manifest_jj_chao.py
# Só acrescenta/atualiza as chaves fighter_jj_* e grappling_dummy_l*_jj_*. Mantém o formato (tab, CRLF, UTF-8).
# Rodar de novo não muda nada.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "jj_chao_meta.json")
GEN = "Gerador: tools/art/make_sprites_jj_chao.gd (+ manifest_jj_chao.py). Amostra: docs/arte/mockups/polimento1_jj_chao_amostra.png."

GLOVES = ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]
PIVOT = [56, 54]
POS = [322, 281]          # pivô (meio da frente do tatame, no chão) na sala, foco = boneco
SORT_Y = 281
HIT_GROUND = [[14, -12], [22, -15], [16, -14], [24, -24], [-6, -24]]
HIT_ENTRY = [-6, -24]
ABS = lambda p: [POS[0] + p[0], POS[1] + p[1]]
POSICOES = ["guarda fechada (por baixo)", "por cima, na guarda dele", "cem quilos", "montada", "chave de braço"]
PASSAGENS = ["raspou", "passou a guarda", "montou", "finalizou", "puxou para a guarda"]

SHEETS = {
    "fighter_jj_ground": {
        "frames": 15, "fps": 24.0, "loop": False,
        "extra": {
            "pass_frames": [[3 * k, 3 * k + 1, 3 * k + 2] for k in range(5)],
            "contact_frames": [3 * k + 2 for k in range(5)],
            "contact_points": [ABS(p) for p in HIT_GROUND],
            "contact_points_rel": HIT_GROUND,
            "positions_names": POSICOES,
            "pass_names": PASSAGENS,
        },
        "frames_note": ("5 passagens de 3 quadros; a passagem k (quadros 3k..3k+2) sai da posição k e chega na k+1 (mod 5): "
                        "0 raspou (guarda -> por cima), 1 passou a guarda (-> cem quilos), 2 montou (-> montada), "
                        "3 finalizou (-> chave de braço), 4 puxou para a guarda (-> guarda). O 3º quadro de cada passagem é o "
                        "CONTATO (impacto e número em contact_points[k]) e a posição alcançada (igual a fighter_jj_hold[2(k+1)%10])."),
    },
    "fighter_jj_entry": {
        "frames": 3, "fps": 20.0, "loop": False,
        "extra": {"hit_frame": 2, "hit_point": ABS(HIT_ENTRY)},
        "frames_note": ("1º clique no foco do boneco: 0 agacha e pega a gola do boneco sentado, 1 senta puxando, 2 guarda fechada "
                        "(posição 0; contato: impacto e número em hit_point). Depois segue em fighter_jj_ground da passagem 0."),
    },
    "fighter_jj_hold": {
        "frames": 10, "fps": 2.5, "loop": True,
        "extra": {"hold_frames": [[2 * k, 2 * k + 1] for k in range(5)], "positions_names": POSICOES},
        "frames_note": "Parado numa posição (o jogador parou de clicar): quadros [2k, 2k+1] = posição k e a respiração dela (ombros 1 px), em loop lento.",
    },
}

MAT_NOTE = {
    "l0": "boneco de lona crua com faixa de couro, tatame azul",
    "l1": "boneco de couro AZUL CLARO com faixa preta, tatame azul (mais claro que o boneco sentado l1, para separar do tatame)",
    "l0_center": "versão do CENTRO: boneco de lona grafite, tatame vermelho",
    "l1_center": "versão do CENTRO: boneco de couro vermelho com faixa preta, tatame vermelho",
}


def head_extra(an):
    boxes = [a["head_box"] for a in an if a.get("head_box")]
    x0 = min(b[0] for b in boxes); y0 = min(b[1] for b in boxes)
    x1 = max(b[0] + b[2] for b in boxes); y1 = max(b[1] + b[3] for b in boxes)
    for a in an:
        a["head_box_max"] = [x0, y0, x1 - x0, y1 - y0]
        a.setdefault("flipped", False)
        for k in ("head", "hip", "top"):
            if k in a:
                a[k] = [int(round(v)) for v in a[k]]
        if "head_rot" in a and float(a["head_rot"]).is_integer():
            a["head_rot"] = int(a["head_rot"])
    h = an[0]["head"]
    return an, [h[0], h[1] - 11]


def main():
    with open(PATH, encoding="utf-8") as f:
        m = json.load(f)
    meta = json.load(open(META, encoding="utf-8"))
    S = m["sprites"]
    d = "res://assets/sprites/disciple/"
    for sh, info in SHEETS.items():
        for g in GLOVES:
            k = sh + g + "_disc"
            e = {
                "file": "res://assets/sprites/characters/%s.png" % k,
                "frame_size": [112, 60], "frames": info["frames"], "fps": info["fps"], "pivot": PIVOT, "loop": info["loop"],
                "positions": {"foco_boneco": POS}, "sort_y": SORT_Y + 1, "facing": "direita",
                "frames_note": info["frames_note"], "who": "discipulo",
                "note": ("Polimento 1: jogo de chão do Jiu-jitsu no foco do boneco (no lugar do fighter_punch), com a luva equipada. "
                         "Desenhar POR CIMA da folha grappling_dummy_lN%s (mesmo quadro, pivô e posição): onde o boneco passa na "
                         "frente do lutador esta folha tem um buraco. %s" % (sh.replace("fighter", ""), GEN)),
            }
            e.update(copy.deepcopy(info["extra"]))
            S[k] = e
            an, ha = head_extra(copy.deepcopy(meta[sh + g]["anchors"]))
            base = sh
            lay = {"body": d + base + g + "_disc_body.png",
                   "top": {"tank": d + base + "_disc_top_tank.png", "tee": d + base + "_disc_top_tee.png"},
                   "socks": d + base + "_disc_socks.png",
                   "school_symbol": {"chest": d + base + "_disc_symbol_chest.png", "leg": d + base + "_disc_symbol_leg.png"},
                   "head": {c: d + base + "_disc_head_%s.png" % c for c in ["short", "buzz", "volume", "bun"]},
                   "band": d + base + "_disc_band.png", "front_mask": d + base + "_disc_front.png",
                   "order": ["body", "top", "socks", "school_symbol", "head", "band", "front_mask"]}
            el = {kk: copy.deepcopy(e[kk]) for kk in e if kk not in ("file", "note", "who")}
            el.update({"file": lay["body"], "palette_swap": "disciple_palette", "same_as": k, "who": "discipulo",
                       "layers": lay, "head_anchor": ha, "anchors": an,
                       "note": ("Discípulo EM CAMADAS (Polimento 1): mesmos quadros, fps, pivô e contatos de %s; montar na ordem de "
                                "layers.order e trocar as cores-chave (by_data_id.disciple_palette)." % k)})
            S[k + "_layered"] = el
        for mk, note in MAT_NOTE.items():
            n = mk.replace("_center", "")
            k = "grappling_dummy_%s%s%s" % (n, sh.replace("fighter", ""), "_center" if mk.endswith("_center") else "")
            e = {
                "file": "res://assets/sprites/equipment/%s.png" % k,
                "frame_size": [112, 60], "frames": info["frames"], "fps": info["fps"], "pivot": PIVOT, "loop": info["loop"],
                "positions": {"foco_boneco": POS}, "sort_y": SORT_Y,
                "frames_note": "Mesmos quadros de %s_disc (tocar junto, quadro a quadro)." % sh,
                "note": ("Polimento 1: o boneco inteiro no jogo de chão do Jiu-jitsu, com o tatame comprido (104 px, pivô = meio da "
                         "frente do tatame). %s. O lutador (%s*_disc) vai por cima. %s" % (note, sh, GEN)),
            }
            if "hit_frame" in info["extra"]:
                e["hit_frame"] = info["extra"]["hit_frame"]
            if "contact_frames" in info["extra"]:
                e["contact_frames"] = info["extra"]["contact_frames"]
            S[k] = e
    for k, e in S.items():
        if k.startswith("fighter_jj_") or "_jj_" in k:
            fs = [e["file"]]
            if "layers" in e:
                L = e["layers"]
                for v in L.values():
                    if isinstance(v, str):
                        fs.append(v)
                    elif isinstance(v, dict):
                        fs += list(v.values())
            for f in fs:
                assert os.path.exists(os.path.join(ROOT, f.replace("res://", ""))), "falta " + f
    txt = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    with open(PATH, "wb") as f:
        f.write(txt.encode("utf-8"))
    print("ok:", sum(1 for k in S if "_jj_" in k), "chaves jj")


main()
