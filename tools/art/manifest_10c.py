# Fase 10c1 (UI/UX): registra no manifest a arte do VISITANTE (o chefe final, o ET de borracha): o corpo night_w4 (128x136), a mascara solta, a ARENA do Brejo F.C.
# (a luta parada, o campinho aceso, os postes, a janela da Dona Neide, os refletores, o circulo, o disco, o cone e a escadinha), os premios (cartao, bola, paginas
# do album, carimbo), o icone da passiva adv_borracha e o estilo world_disco. Tambem cria fight_layout.arenas.arena_brejo e a camada placar_brejo do menu
# (assets/sprites/menu/parede.json, requires black_cat_final_won: true, o que menu_opcoes._requisito_ok le).
#   python -I tools/art/manifest_10c.py
# Le tools/art/fase10c_viloes.json (Artista de Personagens) e tools/art/fase10c_pecas.json (Diretor de Arte); so acrescenta/atualiza as chaves desta fase.
# Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
PAREDE = os.path.join(ROOT, "assets", "sprites", "menu", "parede.json")
META_VILOES = os.path.join(ROOT, "tools", "art", "fase10c_viloes.json")
META_PECAS = os.path.join(ROOT, "tools", "art", "fase10c_pecas.json")
RES = "res://assets/sprites/"
ARENA = "arena_brejo"


def inteiro(v):
    if isinstance(v, float) and v.is_integer():
        return int(v)
    if isinstance(v, list):
        return [inteiro(x) for x in v]
    if isinstance(v, dict):
        return {k: inteiro(x) for k, x in v.items()}
    return v


def gravar(caminho, raw, obj):
    out = json.dumps(obj, indent="\t", ensure_ascii=False).replace("\n", "\r\n")
    if raw.endswith("\r\n"):
        out += "\r\n"
    if out == raw:
        return False
    open(caminho, "wb").write(out.encode("utf-8"))
    return True


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B, FL = m["sprites"], m["by_data_id"], m["fight_layout"]
    # 1) o Visitante: folhas (corpo, mascara solta, retratos) e o mapa de acoes
    v = json.load(open(META_VILOES, encoding="utf-8"))
    for sid, d in v["sprites"].items():
        S[sid] = dict(sorted(inteiro(d).items()))
    for did, d in v["by_data_id"].items():
        B[did] = inteiro(d)
    # 2) pecas do Diretor de Arte: arena do Brejo, luzes, disco, premios, icones. A `mascara_solta` do Diretor de Arte NAO entra (vale a do Artista:
    #    night_w4_mascara_solta). O marco do menu le black_cat_final_won (o que o menu_opcoes sabe ler).
    p = json.load(open(META_PECAS, encoding="utf-8"))
    p.pop("_layout", None)
    p.pop("mascara_solta", None)
    for sid, d in p.items():
        if d.get("reuse"):
            continue
        e = {k: inteiro(x) for k, x in d.items() if k not in ("rel", "replaces")}
        e["file"] = RES + d["rel"]
        if "requires" in e:
            e["requires"] = {"black_cat_final_won": True}
        S[sid] = dict(sorted(e.items()))
    # 3) o icone da passiva BORRACHA (HUD 9x9 e sinal 16x16)
    ps = B["opp_passives"]
    ps["adv_borracha"] = {"icon": "adv_borracha", "icon_9": "adv_borracha_9",
                          "note": "Fase 10c1: BORRACHA. BOING! (1o round) e ESCORREGOU! (quem agarra): icone + texto da luta (ui/luta_visitante.gd)."}
    # 4) a arena (mesma geometria da arena do Ringue; as camadas das luzes e do disco sao lidas por ui/luta_visitante.gd)
    a = copy.deepcopy(FL["arenas"]["arena_ringue"])
    a.pop("note", None)
    a["lugar"] = "Capitulo final, o campinho do BREJO F.C. a noite (parado: so o povo de pijama mexe), o disco no alto e o circulo queimado no chao"
    a["ropes_overlay"] = ARENA + "_ropes_side"
    a["lamp"] = False
    a["lights"] = {"base": ARENA + "_acesa_bg", "dark": ARENA + "_escura_bg", "postes": "brejo_postes", "janela": "brejo_janela_neide",
                   "refletores": "brejo_refletores", "circulo": "brejo_circulo", "cone": "ufo_cone", "escada": "ufo_escada", "disco": "ufo_disco"}
    a["victory_crowd_back"] = ARENA + "_vitoria_crowd_back"
    a["note"] = "Fase 10c1: mesmas camadas e posicoes das outras arenas (_bg, _crowd_back, _crowd_front, _ropes_side). A luta e uma foto parada; as luzes so mexem com o relogio parado (entrada e ida embora)."
    FL["arenas"][ARENA] = a
    mudou = gravar(PATH, raw, m)
    # 5) a camada placar_brejo na parede do menu
    rawp = open(PAREDE, "rb").read().decode("utf-8")
    par = json.loads(rawp)
    camada = {"file": RES + "menu/menu_item_placar_brejo.png", "id": "placar_brejo",
              "note": "o placar pintado do Brejo F.C. (BREJO 0 x 0 ???) com o ??? riscado e um gato desenhado, pendurado na parede (O Visitante vencido). Gerador: tools/art/make_arte_fase10c.gd.",
              "pos": [536, 278], "requires": {"black_cat_final_won": True}, "size": [70, 50]}
    L = par["layers"]
    for i, c in enumerate(L):
        if c.get("id") == "placar_brejo":
            L[i] = camada
            break
    else:
        L.append(camada)
    par["requires_legenda"]["black_cat_final_won"] = "permanent.black_cat.world.night_final.won >= 1 (10c1; o menu_opcoes._requisito_ok ja le)"
    mudou_p = gravar(PAREDE, rawp, par)
    if not (mudou or mudou_p):
        print("manifest: 10c ja aplicada")
        return
    print("manifest: 10c aplicada (%d folhas do Visitante, %d pecas, camada placar_brejo)" % (len(v["sprites"]), len(p)))


if __name__ == "__main__":
    main()
