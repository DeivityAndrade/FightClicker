# Fase 10a (UI/UX): registra no manifest a arte da CHAVE MUNDIAL DA NOITE (Magno Sumico e Seu Nonato, retratos, arena do Circo Lua Torta,
# Ginasio da Rua 9, Capivarao, album, icones, lencol, chave de 3 degraus) e os pontos do capuz no complexo e no templo.
#   python -I tools/art/manifest_10a.py
# Le tools/art/fase10a_viloes.json (Artista de Personagens) e tools/art/fase10a_pecas.json (Diretor de Arte); so acrescenta/atualiza as chaves
# desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META_VILOES = os.path.join(ROOT, "tools", "art", "fase10a_viloes.json")
META_PECAS = os.path.join(ROOT, "tools", "art", "fase10a_pecas.json")
RES = "res://assets/sprites/"
ARENAS = {
    "arena_noite_mundial": {"lugar": "Chave mundial, CIRCO LUA TORTA por dentro da lona [ROT arena_noite_mundial_name] (picadeiro virado ringue, placa e moldura da entrada com lampadinhas correndo, trapezio parado, 3 cadeiras dobraveis na beira para o coelho)",
                            "lights": "arena_noite_mundial_luzes", "swap": "arena_ringue"},
    "arena_ginasio_rua9": {"lugar": "Chave mundial, GINASIO DA RUA 9 (o momento do Seu Nonato: 5 lampadas acendem uma a uma, cadeiras vazias aplaudem)",
                           "lights": "ginasio_rua9_lights", "bulb": "ginasio_rua9_bulb"},
}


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
    S, B, LY, FL = m["sprites"], m["by_data_id"], m["layout"], m["fight_layout"]
    # 1) viloes: folhas, retratos e o mapa de acoes
    v = json.load(open(META_VILOES, encoding="utf-8"))
    for sid, d in v["sprites"].items():
        S[sid] = dict(sorted(inteiro(d).items()))
    for did, d in v["by_data_id"].items():
        B[did] = inteiro(d)
    # 2) pecas do Diretor de Arte
    p = json.load(open(META_PECAS, encoding="utf-8"))
    pontos = p.pop("_layout", {})
    for sid, d in p.items():
        if d.get("reuse"):
            continue  # arena_noite_mundial_swap: o lencol troca para as camadas arena_ringue_* que ja existem
        e = {k: inteiro(x) for k, x in d.items() if k not in ("rel", "replaces")}
        e["file"] = RES + d["rel"]
        S[sid] = dict(sorted(e.items()))
    S.pop("arena_noite_mundial_neon", None)  # o neon do terraco saiu: as luzes do circo (arena_noite_mundial_luzes) tomaram o lugar
    # 3) arenas (mesma geometria da arena do Ringue)
    base = FL["arenas"]["arena_ringue"]
    for aid, extra in ARENAS.items():
        a = copy.deepcopy(base)
        a["ropes_overlay"] = aid + "_ropes_side"
        a.pop("note", None)
        a.update(extra)
        a["note"] = "Fase 10a: mesmas camadas e posicoes das outras arenas (_bg, _crowd_back, _crowd_front, _ropes_side). Sem _lamp e sem telao."
        if aid == "arena_noite_mundial":
            a["coelho_seat"] = copy.deepcopy(S["arena_noite_mundial_bg"]["coelho_seat"])
        FL["arenas"][aid] = a
    # 3b) passivas dos viloes (icone 16 e 9, e o icone da guarda aberta do Nonato) e o mapa da chave de 3 degraus do Esconderijo
    OP = B["opp_passives"]
    OP["adv_sumico"] = {"icon": "adv_sumico", "icon_9": "adv_sumico_9", "note": "Fase 10a: SOME E VOLTA. Sem banner de texto: o sinal SUMIU! e o icone da cartola + o texto da luta (ui/luta_mundo.gd)."}
    OP["adv_brilho"] = {"icon": "adv_brilho", "icon_9": "adv_brilho_9", "icon_open": "adv_brilho_open", "icon_open_9": "adv_brilho_open_9",
                        "note": "Fase 10a: BRILHO. ATRAVESSOU na guarda e O BRILHO APAGOU na abertura: icone + texto da luta (ui/luta_mundo.gd)."}
    br = S["ui_world_bracket"]
    B["chave_mundial"] = {
        "_nota": "Fase 10a: mapa da chave de 3 degraus (aba CHAVE MUNDIAL do Esconderijo). Mesmo desenho e vagas da ui_ringue_bracket; vencido/trancado reaproveitam as pecas do Ringue.",
        "bracket": {"sprite": "ui_world_bracket", "size": [300, 160], "slots": inteiro(br["slots"]), "slot_frame": inteiro(br["slot_size"]),
                    "portrait_offset": inteiro(br["portrait_offset"]), "name_plate_offset": inteiro(br["name_plate"][:2]),
                    "name_plate_size": inteiro(br["name_plate"][2:]), "won_overlay": "ui_ringue_slot_won", "won_offset": [-6, 0],
                    "lock_overlay": "ui_ringue_slot_lock", "mystery": "ui_world_slot_mystery",
                    "current_overlays": ["ui_world_atual_1", "ui_world_atual_2", "ui_world_atual_3"]},
        "key_icon": "icon_world_key", "key_icon_9": "icon_world_key_9", "clue_icon_9": "icon_world_clue_9", "clue_empty_9": "icon_world_clue_empty_9",
        "clue_icon": "icon_world_clue", "clue_empty": "icon_world_clue_empty", "album_icon": "icon_world_album", "album_icon_9": "icon_world_album_9",
        "bust": "capivarao_bust", "bust_frame": "capivarao_bust_frame", "cover": "comic_world_cover", "page_missing": "comic_page_missing",
        "steps": [{"portrait": "portrait_night_w1", "portrait_silhouette": "portrait_night_w1_silhouette"},
                  {"portrait": "portrait_night_w2", "portrait_silhouette": "portrait_night_w2_silhouette"}, {}]}
    # 4) capuz no complexo e no templo
    for nome, d in pontos.items():
        LY[nome] = list(d["point"])
        LY[nome + "_info"] = {"location": d["location"], "sprite": d["sprite"], "anchor": d["anchor"], "size": inteiro(d["size"]),
                              "layer": d["layer"], "z": d["z"], "frames": {"idle": 0, "hover": 1}, "object_text": "hood_hover",
                              "click_rect": inteiro(d["click_rect"]), "scale": d.get("scale", 1.0),
                              "when": "GameState.capuz_visivel() != '' (so com a chave mundial aberta e algo a fazer)", "_nota": d["note"]}
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 10a ja aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 10a aplicada (%d folhas dos viloes, %d pecas, %d pontos do capuz)" % (len(v["sprites"]), len(p), len(pontos)))


if __name__ == "__main__":
    main()
