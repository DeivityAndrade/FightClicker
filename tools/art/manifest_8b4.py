# Fase 8b4 (Diretor de Arte): registra no manifest os PRÊMIOS do campeão do Ringue da Lua (troféus, fita CAMPEÃO, marco do
# menu, CAPUZ DE VISEIRA EMBAÇADA). Rodar depois do make_arte_fase8b4.gd:
#   python tools/art/manifest_8b4.py
# Lê tools/art/fase8b4_sprites.json (gravado pelo gerador) e só acrescenta/atualiza as chaves desta fase. Também acrescenta a
# camada "ringue" ao assets/sprites/menu/parede.json. Mantém o formato (tab, CRLF, UTF-8). Rodar de novo não muda nada.
# Não mexe em by_data_id.opp_ringue_campeao nem em retratos de adversário (são do Artista de Personagens).
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
WALL = os.path.join(ROOT, "assets", "sprites", "menu", "parede.json")
META = os.path.join(ROOT, "tools", "art", "fase8b4_sprites.json")
GEN = "Gerador: tools/art/make_arte_fase8b4.gd (+ manifest_8b4.py). direcao-visual.md §43."
RES = "res://assets/sprites/"

NOTES = {
    "trophy_ringue_gancho": ("Fase 8b4: troféu do Esconderijo GANCHO DA CÂMARA FRIA [ROT] (campeão do Ringue vencido): gancho de aço com "
                             "geada pendurado num pedaço do trilho da câmara fria, em cavalete de 2 pés sobre a tábua de corte. 44x30, "
                             "pivô (22,29) = meio da base; no nicho 64x38 da prateleira fica em (10,7) do nicho, como o do Apagão. Sem sangue."),
    "trophy_ringue_corrente": ("Fase 8b4: troféu RARO CORRENTE DO BALCÃO [ROT] (desafio do campeão): o mesmo cavalete em latão polido, "
                               "a corrente de ouro do carrinho até o gancho e o resto enrolado na tábua escura, 2 brilhos. TROCA o normal "
                               "no mesmo lugar. 44x30, pivô (22,29)."),
    "ui_ringue_slot_champ": ("Fase 8b4: fita CAMPEÃO [ROT] de ouro + lua + carimbo do gato por cima da vaga 3 vencida (48x36: desenhar em "
                             "vaga - (6,0), como o ui_ringue_slot_won). O retrato 32x32 da vaga = portrait_opp_ringue_campeao (Artista) em "
                             "vaga + (2,2), no lugar do ui_ringue_slot_mystery."),
    "menu_item_ringue": ("Fase 8b4: marco da parede do menu FECHOU O / AÇOUGUE / DA LUA [ROT] (campeão do Ringue vencido). Cartaz de "
                         "papel do tema C, foto do telhado com a lua, o vulto de braço erguido e o gancho na gambiarra; tarja azul-noite. "
                         "57x69 em (139,276), espelho do cartaz do Apagão; luz do menu já pintada. Camada 'ringue' do menu/parede.json."),
    "portrait_vulto_viseira": ("Fase 8b4: retrato 32x32 do vulto com o CAPUZ DE VISEIRA EMBAÇADA (prêmio raro, só visual). Mesmo recorte "
                               "do portrait_vulto, a viseira embaçada por cima da faixa."),
}


def dump(obj):
    return json.dumps(obj, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    meta = json.load(open(META, encoding="utf-8"))
    S, B = m["sprites"], m["by_data_id"]
    for sid, d in meta["sprites"].items():
        e = {"file": RES + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"], "fps": d["fps"], "pivot": d["pivot"],
             "note": NOTES.get(sid, "") + " " + GEN}
        if sid == "portrait_vulto_viseira":
            e["facing"] = "direita"
        S[sid] = e
    # CAPUZ DE VISEIRA: em cada folha do vulto em camadas, layers.head_viseira = as mesmas cabeças com _viseira
    trocas = {RES + src: RES + dst for src, dst, _fw in meta["hood"]}
    n = 0
    for sid, e in S.items():
        if not (sid.startswith("fight_vulto_") or sid.startswith("ronda_vulto_")):
            continue
        lay = e.get("layers")
        if not isinstance(lay, dict) or not isinstance(lay.get("head"), dict):
            continue
        hv = {cut: trocas[p] for cut, p in lay["head"].items() if p in trocas}
        if len(hv) == len(lay["head"]):
            lay["head_viseira"] = hv
            n += 1
    rl = B.setdefault("ringue_lua", {})
    rl["champion_art"] = {
        "trophy": "trophy_ringue_gancho", "trophy_rare": "trophy_ringue_corrente",
        "slot_won_overlay": "ui_ringue_slot_champ", "won_offset": [-6, 0],
        "portrait": "portrait_opp_ringue_campeao",
        "menu_item": "menu_item_ringue",
        "hood_variant": {"id": "viseira", "layer": "head_viseira", "portrait": "portrait_vulto_viseira"},
        "_nota": ("Fase 8b4 (Diretor de Arte). Prateleira: trophy no lugar do campeão (normal) e trophy_rare no MESMO lugar com o "
                  "desafio. Chave: degrau 3 vencido = portrait em slot+(2,2) + slot_won_overlay em slot+won_offset (no lugar do mystery "
                  "e do ui_ringue_slot_won). Capuz: com o prêmio escolhido, as folhas fight_vulto_* e ronda_vulto_* usam "
                  "layers.head_viseira[corte] no lugar de layers.head[corte] (mesmo quadro, pivô e ordem) e o retrato vira "
                  "portrait_vulto_viseira. Só visual; quem não tem o prêmio vê igual a hoje."),
    }
    # 8b4 (Programador): a chave do Esconderijo passa a mostrar o campeão no degrau 3 (retrato e silhueta no lugar do "???")
    steps = rl.get("steps", [])
    if len(steps) >= 3:
        steps[2] = {"opp": "opp_ringue_campeao", "portrait": "portrait_opp_ringue_campeao",
                    "portrait_silhouette": "portrait_opp_ringue_campeao_silhouette", "won_overlay": "ui_ringue_slot_champ"}
    # passiva CAMARA FRIA do campeao: sem arte nova, a do Blindado (guarda) + sinais pelas travas (copia do adv_blindado_study)
    op = B.get("opp_passives")
    if isinstance(op, dict) and isinstance(op.get("adv_blindado_study"), dict):
        op["adv_acougueiro"] = json.loads(json.dumps(op["adv_blindado_study"]))
    out = dump(m)
    if out != raw:
        open(PATH, "wb").write(out.encode("utf-8"))
        print("manifest: 8b4 aplicada (%d sprites, viseira em %d folhas)" % (len(meta["sprites"]), n))
    else:
        print("manifest: 8b4 já aplicada")
    # parede do menu
    wraw = open(WALL, "rb").read().decode("utf-8")
    w = json.loads(wraw)
    w["layers"] = [l for l in w["layers"] if l.get("id") != "ringue"]
    w["layers"].append({
        "file": RES + "menu/menu_item_ringue.png", "id": "ringue",
        "note": ("cartaz FECHOU O AÇOUGUE DA LUA (campeão do Ringue da Lua vencido). Canto livre de baixo à esquerda, espelho do "
                 "Apagão; luz do menu já pintada. Gerador: tools/art/make_arte_fase8b4.gd (confere a folga)."),
        "pos": [139, 276], "requires": {"black_cat_ringue_won": "opp_ringue_campeao"}, "size": [57, 69],
    })
    w.setdefault("requires_legenda", {})["black_cat_ringue_won"] = (
        "permanent.black_cat.ringue.<id>.won >= 1 (8b4; o menu_opcoes._requisito_ok precisa do caso novo: até lá a camada não aparece)")
    wout = json.dumps(w, indent="\t", ensure_ascii=False)
    if "\r\n" in wraw:
        wout = wout.replace("\n", "\r\n")
    if wraw.endswith("\n") and not wout.endswith("\n"):
        wout += "\r\n" if "\r\n" in wraw else "\n"
    if wout != wraw:
        open(WALL, "wb").write(wout.encode("utf-8"))
        print("parede.json: camada ringue")
    else:
        print("parede.json: já tinha")


if __name__ == "__main__":
    main()
