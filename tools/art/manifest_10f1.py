# Fase 10f1 (UI/UX): registra no manifest a arte do DOJO NO FIM DA REALIDADE ("Pagina em branco", aprovada pelo dono): o cenario,
# O COMPASSO (parado, tracando, roda no chao), o sinal, o rasgo do critico, os 37 aparelhos `_dojo`, o icone e a vista do menu,
# e os pontos do local `dojo` (Osmar, mentores, sinal, 6 pontos do rasgo, compasso e rodas).
#   python -I tools/art/manifest_10f1.py
# Le tools/art/fase10f_dojo_sprites.json (Diretor de Arte); so acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF,
# UTF-8). Rodar de novo nao muda nada.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META = os.path.join(ROOT, "tools", "art", "fase10f_dojo_sprites.json")
META_ICONES = os.path.join(ROOT, "tools", "art", "fase10f_dojo_icones.json")  # icone do HUD e cartao da mudanca (make_arte_fase10f_dojo_icones.gd)
COPY_KEYS = ("positions", "loop", "sort_y", "sort_y_offset", "layer", "z", "anim", "hit_frame", "facing", "frames_note", "tick_frames", "hands")
GEN = " Gerador: tools/art/make_arte_fase10f_dojo.gd (+ manifest_10f1.py). Fase 10f1."
LOCATION_ID = "dojo"
SUFFIX = "_dojo"
GEN_ID = "dojo_compass"
PREGO_CORDA = [181, 111]  # a corda pende do gancho do pilar esquerdo (rope_hook do json de arte)

# Pontos do dojo (640x360). O Osmar, os mentores e a foto seguem os do templo (a sala e a mesma, so o cenario muda).
PONTOS = {
    "dojo_coach_spot": [196, 236],
    "dojo_mentor_spot": [48, 252],
    "dojo_mentor_2_spot": [236, 254],
    "dojo_metronome_spot": [452, 205],
    "dojo_sign_spot": [116, 247],
    "dojo_compass_spot": [414, 241],  # pe (agulha) do compasso: pivo (48,120) da folha
}
# Rodas a lapis no chao: a 1a no pe do compasso (1 unidade); depois aos 5, 12 e 25 (draw_thresholds). Centro de cada roda (pivo 37,11).
RODAS = [[410, 247], [372, 314], [260, 318], [522, 292]]
# 6 pontos do rasgo do critico (canto de cima a esquerda do quadro 120x120; o 3o valor = espelhado). A linha do rasgo ocupa x 14..75, y 14..106
# do quadro (espelhada: 45..106): em nenhum dos 6 ela toca o retangulo do alvo (273,150,98,142) nem a area dos numeros do clique (290,80,140,100).
RASGOS = [[196, 44, 0], [176, 90, 0], [150, 36, 0], [430, 36, 0], [410, 100, 1], [110, 90, 1]]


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
    meta = json.load(open(META, encoding="utf-8"))["sprites"]
    meta.update(json.load(open(META_ICONES, encoding="utf-8"))["sprites"])
    reais = 0
    for sid, d in meta.items():
        if "from" in d:  # aparelho _dojo: mesmo tamanho/quadros/fps/pivo/anim da folha de origem
            origem = S[d["from"]]
            e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": inteiro(d["frame_size"]), "frames": d["frames"],
                 "fps": d["fps"], "pivot": inteiro(d["pivot"])}
            for k in COPY_KEYS:
                if k in origem:
                    e[k] = copy.deepcopy(origem[k])
            if sid.startswith("rope_") and sid.endswith("_idle" + SUFFIX):
                e["positions"] = dict(e.get("positions", {}), prego=PREGO_CORDA)
            e["note"] = "Fase 10f1: versao do DOJO de %s (sufixo %s): mesma forma, quadros, pivo e anim; remendo e reforco.%s" % (d["from"], SUFFIX, GEN)
            S[sid] = e
            reais += 1
        else:
            e = {k: inteiro(v) for k, v in d.items() if k not in ("rel", "notes")}
            e["file"] = "res://assets/sprites/" + d["rel"]
            if d.get("notes"):
                e["note"] = d["notes"]
            S[sid] = dict(sorted(e.items()))
    # o rasgo e a vista do menu tem o id que o data/dojo.json pede
    tear = copy.deepcopy(S["dojo_tear"])
    tear["note"] = "Fase 10f1: rasgo do critico (4 quadros 120x120, so a linha do rasgo; o resto e transparente). Mesma folha de dojo_tear." + GEN
    S["fx_dojo_tear"] = tear
    S["menu_dojo_view"] = copy.deepcopy(S["menu_parede_dojo"])
    # pontos
    for k, v in PONTOS.items():
        LY[k] = v
    for i, r in enumerate(RASGOS):
        LY["dojo_tear_spot_%d" % (i + 1)] = r
    for i, r in enumerate(RODAS):
        LY["dojo_compass_ring_%d" % (i + 1)] = r
    # o local: parte do templo (sala, pontos, gente) com cenario, icone e cartao do dojo
    t = copy.deepcopy(B["temple"])
    pts = dict(t.get("points", {}))
    pts.update({"coach": "dojo_coach_spot", "mentor": "dojo_mentor_spot", "mentor_2": "dojo_mentor_2_spot", "metronome": "dojo_metronome_spot"})
    for k in ("mural", "photo", "clipping", "black_cat_clipping", "james_poster", "league_poster"):
        pts.pop(k, None)
    B[LOCATION_ID] = {
        "bg": "dojo_bg", "no_lamp": True, "scene": "dojo", "icon": "icon_location_dojo", "suffix": SUFFIX,
        "sprite_rule": "nome do sprite + _dojo (bag_l1_idle -> bag_l1_idle_dojo).",
        "fighter": t["fighter"], "metronome": {"pos": PONTOS["dojo_metronome_spot"], "note": "No chao, junto da parede de madeira."},
        "people_pos": t["people_pos"], "students_pos": t["students_pos"], "points": pts, "chain": t.get("chain", {}),
        "no_scenes": "Sem cena no dojo: a chegada e a vista por ~1,5 s e os 3 baloes do Osmar.",
        "move_icon": "icon_dojo_compass",
        "move_card": {"normal": "ui_move_card_dojo", "ready": "ui_move_card_dojo_ready", "dim": "ui_move_card_dojo_dim"},
        "note": "Fase 10f1 (UI/UX): local 6, a sala de madeira em pe numa pagina em branco (fase10f_dojo_sprites.json). Sem parede de itens: o cenario e a pagina. "
                "Icone do HUD (icon_location_dojo) e cartao da mudanca (ui_move_card_dojo*): fase10f_dojo_icones.json.",
    }
    B[GEN_ID] = {"icon": "icon_dojo_compass", "people": [], "rings": ["dojo_compass_ring_%d" % (i + 1) for i in range(len(RODAS))],
                 "_nota": "Fase 10f1: O COMPASSO nao tem gente: o sprite dojo_compass_* e as rodas no chao (1, 5, 12 e 25 unidades) sao desenhados por ui/cenario_dojo.gd."}
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 10f1 ja aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 10f1 aplicada (%d sprites do dojo, %d aparelhos _dojo)" % (len(meta), reais))


if __name__ == "__main__":
    main()
