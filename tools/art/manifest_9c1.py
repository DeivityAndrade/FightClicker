# Fase 9c1 (UI/UX): registra no manifest a arte do TEMPLO NA MONTANHA (camadas por hora, objetos do Osmar, lampiao, mascaras de dither),
# a GENTE QUE SOBE A SERRA (gerador temple_climbers + 4 reforcos) e os pontos do local `temple`.
#   python -I tools/art/manifest_9c1.py
# Le tools/art/fase9c1_templo_sprites.json (gerador da arte do templo) e tools/art/fase9c1_serra.json (Artista de Personagens);
# so acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
# DUBLES: os 6 aparelhos `_temple` ainda nao existem; ate chegarem, `<aparelho>_temple` copia a folha `_elite` (entrada com "DUBLE" na
# nota). Quando o Diretor de Arte entregar os verdadeiros, e so registrar sprites com o mesmo nome (sem "DUBLE" na nota): este script
# nao sobrescreve entrada verdadeira.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META_TEMPLO = os.path.join(ROOT, "tools", "art", "fase9c1_templo_sprites.json")
META_SERRA = os.path.join(ROOT, "tools", "art", "fase9c1_serra.json")
META_APAR = os.path.join(ROOT, "tools", "art", "fase9c1_aparelhos.json")
META_PECAS = os.path.join(ROOT, "tools", "art", "fase9c1_pecas.json")  # Diretor de Arte: quadro de avisos, icones, cartao da mudanca, fundo do menu
COPY_KEYS = ("positions", "loop", "sort_y", "sort_y_offset", "layer", "z", "anim", "hit_frame", "facing", "frames_note", "tick_frames", "hands")
PREGO_CORDA = [176, 112]  # no templo nao ha parede atras de (296,166): a corda pende do prego do pilar esquerdo
GEN = " Gerador: tools/art/make_arte_fase9c1_templo.gd (+ manifest_9c1.py). direcao-visual.md 48."
LOCATION_ID = "temple"
SUFFIX = "_temple"
GEN_ID = "temple_climbers"
DUBLE_TAG = "DUBLE (9c1)"

APARELHOS = ("bag_", "rope_", "treadmill_", "speed_bag_", "grappling_dummy_", "kick_bag_")
OUTROS_DUBLES = ("wall_mural", "wall_photo_old", "wall_clipping_black_cat", "garage_crate")

# pontos do templo (640x360). Parede nao existe: tudo pendurado em pilar, viga ou ruina (ver docs/arte/direcao-visual.md 48).
PONTOS = {
    "temple_coach_spot": [196, 236],
    "temple_mentor_spot": [48, 252],
    "temple_mentor_2_spot": [236, 254],
    "temple_mural_spot": [266, 38],               # pendurado na viga, a esquerda da corda do saco (55x23)
    "temple_photo_spot": [156, 108],              # pilar esquerdo (18x21)
    "temple_clipping_black_cat_spot": [150, 134],  # pilar esquerdo, abaixo da foto (23x28)
    "temple_league_poster_spot": [148, 44],       # pilar esquerdo, no alto (38x54); o pilar direito tem a pera e o recorte do Vale
    "temple_clipping_spot": [459, 112],           # pilar direito, abaixo do cartaz (36x36)
    "temple_james_poster_spot": [372, 40],        # pendurado na viga, a direita da corda (46x62)
    "temple_metronome_spot": [506, 172],          # em cima do parapeito, ao lado do pilar direito (18x26)
}
TAMANHOS = {"temple_photo_spot": [18, 21], "temple_clipping_black_cat_spot": [23, 28],
            "temple_league_poster_spot": [38, 54], "temple_clipping_spot": [36, 36], "temple_james_poster_spot": [46, 62]}


def inteiro(v):
    if isinstance(v, float) and v.is_integer():
        return int(v)
    if isinstance(v, list):
        return [inteiro(x) for x in v]
    if isinstance(v, dict):
        return {k: inteiro(x) for k, x in v.items()}
    return v


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B, LY = m["sprites"], m["by_data_id"], m["layout"]
    # 1) arte do templo
    meta = json.load(open(META_TEMPLO, encoding="utf-8"))
    for sid, d in meta.items():
        e = {k: inteiro(v) for k, v in d.items() if k != "rel"}
        e["file"] = "res://assets/sprites/" + d["rel"]
        if "note" in e and not e["note"].endswith(GEN):
            e["note"] += GEN
        S[sid] = dict(sorted(e.items()))
    # 2) gente da serra
    serra = json.load(open(META_SERRA, encoding="utf-8"))
    for sid, d in serra["sprites"].items():
        S[sid] = inteiro(d)
    src = serra["by_data_id"][GEN_ID]
    B[GEN_ID] = {"people": list(src["people"]), "crew_people": dict(src["crew_people"]), "icon": "icon_students",
                 "_nota": ("Fase 9c1: Dona Neusa aparece com 1+ unidade; cada reforco climb_up_N comprado poe a pessoa dele na cena (crew_people). "
                           "icon = icon_students como substituto ate o Diretor de Arte desenhar o icone dos SUBIDORES. " + src["_nota"])}
    # 2b) os 6 aparelhos _temple verdadeiros (Diretor de Arte): mesmo tamanho/quadros/fps/pivo/anim da folha de origem
    reais = 0
    if os.path.exists(META_APAR):
        ap = json.load(open(META_APAR, encoding="utf-8"))
        for sid, d in ap.items():
            e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": inteiro(d["frame_size"]), "frames": d["frames"],
                 "fps": d["fps"], "pivot": inteiro(d["pivot"])}
            for k in COPY_KEYS:
                if k in S[d["from"]]:
                    e[k] = copy.deepcopy(S[d["from"]][k])
            if sid.startswith("rope_") and sid.endswith("_idle" + SUFFIX):
                e["positions"] = dict(e.get("positions", {}), prego=PREGO_CORDA)
            e["note"] = "Fase 9c1: versao do TEMPLO de %s (sufixo %s): mesma forma, quadros, pivo e anim; pele de templo.%s" % (d["from"], SUFFIX, GEN)
            S[sid] = e
            reais += 1
    # 3) dubles dos aparelhos (folhas _elite -> _temple): so onde o verdadeiro ainda nao existe
    dubles = 0
    for sid in list(S):
        if not sid.endswith("_elite"):
            continue
        base = sid[:-len("_elite")]
        if not (base.startswith(APARELHOS) or base.startswith(OUTROS_DUBLES)):
            continue
        novo = base + SUFFIX
        if novo in S:
            continue  # verdadeiro (2b) ou dubla ja registrado
        e = copy.deepcopy(S[sid])
        e["note"] = "%s: folha do templo ainda nao desenhada; usa a do complexo (%s). Trocar pelo sprite verdadeiro." % (DUBLE_TAG, sid)
        S[novo] = e
        dubles += 1
    # 3b) pecas do Diretor de Arte (quadro de avisos, icones, cartao da mudanca, fundo do menu): entram como estao
    pecas = json.load(open(META_PECAS, encoding="utf-8")) if os.path.exists(META_PECAS) else {}
    for sid, d in pecas.items():
        e = {k: inteiro(v) for k, v in d.items() if k not in ("rel", "replaces")}
        e["file"] = "res://assets/sprites/" + d["rel"]
        S[sid] = dict(sorted(e.items()))
    if "temple_notice_board" not in pecas:  # o quadro agora e a estrutura em pe, com uma folha por hora (temple_notice_board_<hora>)
        S.pop("temple_notice_board", None)
        LY.pop("temple_notice_board_spot", None)
        LY.pop("temple_notice_board_spot_info", None)
    # 4) aliases de interface (icone e cartao da mudanca ainda sao os do complexo)
    # 5) pontos
    for k, v in PONTOS.items():
        LY[k] = v
    for k, t in TAMANHOS.items():
        pos = PONTOS[k]
        LY[k + "_info"] = {"location": LOCATION_ID, "size": t, "click_rect": pos + t, "layer": "wall", "z": -45,
                           "_nota": "Fase 9c1: o templo nao tem parede; pendurado no pilar/viga. Ver direcao-visual.md 48."}
    # clipping do vulto no templo: copia o do centro (sprites por nivel) com o click_rect novo
    cc = copy.deepcopy(LY["center_clipping_black_cat_spot_info"])
    cc.update({"location": LOCATION_ID, "click_rect": PONTOS["temple_clipping_black_cat_spot"] + TAMANHOS["temple_clipping_black_cat_spot"]})
    LY["temple_clipping_black_cat_spot_info"] = cc
    LY["temple_alley_clipping_spot"] = {"tire": [3, 92], "bike": [23, 92], "gate": [13, 108]}
    ca = copy.deepcopy(LY["elite_alley_clipping_spot_info"])
    ca.update({"location": LOCATION_ID, "click_rect": [3, 92, 35, 34],
               "_nota": "Fase 9c1: recortes do beco no alto da ruina, a esquerda do arco (o templo nao tem parede)."})
    LY["temple_alley_clipping_spot_info"] = ca
    # objetos do Osmar: ponto = canto de cima a esquerda de cada um (hover_rect = a area inteira)
    for sid, d in meta.items():
        if sid.startswith("temple_obj_") and sid.endswith("_afternoon") and d.get("spot"):
            LY[d["spot"]] = inteiro(d["pos"])
            LY[d["spot"] + "_info"] = {"location": LOCATION_ID, "sprite_by_hour": sid[:-len("_afternoon")] + "_<hora>",
                                       "click_rect": inteiro(d["hover_rect"]), "layer": "wall", "z": inteiro(d.get("z", -80)),
                                       "_nota": "Fase 9c1: objeto do Osmar (so hover, sem clique)."}
    if "temple_notice_board" in S:
        nb = S["temple_notice_board"]
        LY["temple_notice_board_spot"] = list(nb["pos"])
        LY["temple_notice_board_spot_info"] = {"location": LOCATION_ID, "size": list(nb["frame_size"]), "click_rect": list(nb["click_rect"]),
                                               "layer": "wall", "z": nb.get("z", -45), "_nota": "Fase 9c1: quadro de avisos de madeira; o clique abre o pop-up."}
    # 6) o local
    el = copy.deepcopy(B["elite"])
    pts = dict(el["points"])
    pts.update({"coach": "temple_coach_spot", "mentor": "temple_mentor_spot", "mentor_2": "temple_mentor_2_spot",
                "mural": "temple_mural_spot", "photo": "temple_photo_spot", "clipping": "temple_clipping_spot",
                "black_cat_clipping": "temple_clipping_black_cat_spot", "james_poster": "temple_james_poster_spot",
                "league_poster": "temple_league_poster_spot", "metronome": "temple_metronome_spot"})
    pts.pop("staff", None)
    pts.pop("alley_clipping", None)
    B[LOCATION_ID] = {
        "bg": "temple_terrace_afternoon", "no_lamp": True, "scene": "temple", "icon": "icon_location_elite", "suffix": SUFFIX,
        "sprite_rule": "nome do sprite + _temple (bag_l1_idle -> bag_l1_idle_temple); enquanto o aparelho verdadeiro nao existe, e o dubla do complexo.",
        "fighter": el["fighter"], "metronome": {"pos": PONTOS["temple_metronome_spot"], "note": "Em cima do parapeito, ao lado do pilar direito."},
        "people_pos": dict(el["people_pos"], neighbor_1=[84, 322]), "students_pos": dict(el["students_pos"], student_4=[102, 292]),  # o quadro de avisos ocupa x 2..70: a aluna 4 e o vizinho 1 saem de tras dele "points": pts, "chain": el["chain"],
        "no_scenes": "Sem cena no templo: a chegada e a vista por ~1,5 s e os 3 baloes do Osmar.",
        "move_icon": "icon_move_elite", "move_icon_9": "icon_move_elite_9",
        "move_card": copy.deepcopy(el["move_card"]), "move_zoom": "ui_badge_elite_zoom",
        "note": "Fase 9c1 (UI/UX): local 5, cenario em camadas por hora (templo_sprites.json). Icone, cartao e cracha sao os do complexo ate o Diretor de Arte desenhar os do templo.",
    }
    if "icon_location_temple" in S:
        t = B[LOCATION_ID]
        t.update({"icon": "icon_location_temple", "move_icon": "icon_move_temple", "move_icon_9": "icon_move_temple_9",
                  "move_card": {"normal": "ui_move_card_temple", "ready": "ui_move_card_temple_ready", "dim": "ui_move_card_temple_dim"},
                  "move_zoom": "ui_badge_temple_zoom"})
        t["note"] = "Fase 9c1 (UI/UX): local 5, cenario em camadas por hora (templo_sprites.json). Icones, cartao e placa do templo: fase9c1_pecas.json."
    if "temple_notice_board_afternoon" in S:
        LY["temple_notice_board_spot"] = list(S["temple_notice_board_afternoon"]["pos"])
    if "icon_climbers" in S:
        B[GEN_ID]["icon"] = "icon_climbers"
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 9c1 ja aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 9c1 aplicada (%d sprites do templo, %d da serra, %d aparelhos _temple, %d dubles)" % (len(meta), len(serra["sprites"]), reais, dubles))


if __name__ == "__main__":
    main()
