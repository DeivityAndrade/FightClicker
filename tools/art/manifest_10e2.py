# Fase 10e2 (UI/UX): registra no manifest a arte do DONO DO TORNEIO (4o do torneio secreto: O COBRADOR, fase 1, e O CREDOR, fase 2):
#  - as folhas opp_sec_demonio_* (cacador_* = fase 1, troca_* = a troca, o resto = o demonio; quadro 176x152, pivo 96,146), a pistola (2 quadros 14x9),
#    o relicario (3 quadros 15x15: 0, 1 e 2 almas) e os 3 retratos de tools/art/fase10e2_dono_sprites.json;
#  - as pecas de tools/art/fase10e2_dono_extras.json: os 3 brilhos de sinal sobre o pano (fx_signal_*), as 2 camadas da arena (arena_hangar_sunset / _ember),
#    o cartaz PROCURA-SE, o carimbo, o verso da ficha e os 2 trofeus (trophy_dono / trophy_dono_rare);
#  - by_data_id.opp_sec_demonio (acoes da fase 2, retratos, escala, fight_dx) e by_data_id.dono_hud (o que a tela da luta, a previa, o cartaz e o dossie leem).
# As folhas da fase 1 NAO entram em `actions` (a tela as escolhe por `opp_sec_demonio_cacador_<acao>`; ver ui/luta_dono.gd `nome_folha`).
#   python -I tools/art/manifest_10e2.py            (idempotente: rodar de novo nao muda nada)
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Depois: Godot --headless --import (gera os .import dos PNG novos).
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
REG = os.path.join(ROOT, "tools", "art", "fase10e2_dono_sprites.json")
EXTRAS = os.path.join(ROOT, "tools", "art", "fase10e2_dono_extras.json")
PREFIXO = "opp_sec_demonio_"
# acao pedida pelo jogo -> faixa mais proxima (so a fase 2; a fase 1 tem o proprio mapa em ui/luta_dono.gd)
FALLBACK = {
    "block": "hit",
    "signature": "hit",
    "tired": "idle",
    "walk": "idle",
    "ko_back": "ko",
    "ko_knees": "ko",
}
NAO_ACAO = ("pistola", "relicario")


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


def existe(caminho_res):
    return os.path.exists(os.path.join(ROOT, caminho_res.replace("res://", "")))


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B = m["sprites"], m["by_data_id"]
    reg = json.load(open(REG, encoding="utf-8"))
    ext = json.load(open(EXTRAS, encoding="utf-8"))
    n = 0
    faltam = []
    for sid, d in reg["sprites"].items():
        if sid.startswith("_"):
            continue
        e = inteiro(dict(d))
        S[sid] = dict(sorted(e.items()))
        if not existe(str(e.get("file", ""))):
            faltam.append(sid)
        n += 1
    for sid, d in list(ext.items()) + list(ext.get("sprites", {}).items()):
        if sid.startswith("_") or sid == "sprites" or not isinstance(d, dict):
            continue
        e = inteiro(dict(d))
        S[sid] = dict(sorted(e.items()))
        if not existe(str(e.get("file", ""))):
            faltam.append(sid)
        n += 1
    acoes = {}
    for sid in S:
        if sid.startswith(PREFIXO) and not sid.startswith(PREFIXO + "cacador_"):
            curto = sid[len(PREFIXO):]
            if curto not in NAO_ACAO:
                acoes[curto] = sid
    for pedida, perto in FALLBACK.items():
        if pedida not in acoes and perto in acoes:
            acoes[pedida] = acoes[perto]
    B["opp_sec_demonio"] = {
        "_nota": "Fase 10e2: O DONO DO TORNEIO, o 4o e ultimo do torneio secreto (quadro 176x152, pivo 96,146). `actions` = a FASE 2 (o demonio, O CREDOR); a fase 1 (O COBRADOR) usa "
                 "opp_sec_demonio_cacador_<acao> (ui/luta_dono.gd `nome_folha`) e a troca usa opp_sec_demonio_troca_*. fight_dx 14: o pivo de luta dele fica em x 360 "
                 "(o direto, hit_point -58..-68, alcanca o discipulo em ~295; o agarrao, hit_point -43 / soul_point -35, deixa ~24 px do peito dele ate a mao de brasa). "
                 "O relicario (3 quadros: 0, 1, 2 almas) e uma camada propria posta em relic_at[quadro] das folhas da fase 2 (relic_visible diz em que quadros aparece).",
        "actions": dict(sorted(acoes.items())), "color": "p2", "facing": "esquerda", "name_hint": "O Cobrador / O Credor",
        "portrait": "portrait_opp_sec_demonio", "portrait_silhouette": "portrait_opp_sec_demonio_silhouette", "portrait_f2": "portrait_opp_sec_demonio_f2",
        "portrait_frame": "ui_portrait_frame", "pos": [346, 318], "profile": "FORTE", "scale": 1.0, "fight_dx": 14,
    }
    B["dono_hud"] = {
        "_nota": "Fase 10e2 (ui/luta_dono.gd, ui/cartao_adversario.gd, ui/cartaz_dono.gd): o que as telas do dono leem. mesa = a mesa do corner (o banco do hangar, quadro 0) com a pistola "
                 "em cima (pistol_at relativo ao pivo da mesa); relic = a camada do relicario; thread = o fio dourado da alma (2 px, y2 em cima e y1 embaixo, ondinha); "
                 "arena_f1 / arena_f2 = as camadas paradas da arena (dourado e brasa); tira_quadros = [folha, quadro] dos 4 quadros da tirinha da previa (recorte tira_recorte, "
                 "em 1/4); poster_* = os retangulos do cartaz PROCURA-SE (112x152, pivo = o prego) e do carimbo; verso_* = o verso da ficha (128x88).",
        "mesa": "hangar_bench", "mesa_pos": [478, 318], "mesa_quadro": 0, "pistol": "opp_sec_demonio_pistola", "pistol_at": [-7, -24], "relic": "opp_sec_demonio_relicario",
        "arena_f1": "arena_hangar_sunset", "arena_f2": "arena_hangar_ember", "arena_z": -90,
        "thread": {"alto": "Y2", "baixo": "Y1", "px": 4, "chest": [4, -61], "soul": "Y2"},
        "glow": {"holster": "fx_signal_holster", "ember": "fx_signal_ember", "lantern": "fx_signal_lantern"},
        "tira_quadros": [["cacador_heavy", 3], ["cacador_draw_broken", 1], ["soul_warn", 0], ["soul_swallow", 0]], "tira_recorte": [40, 10, 112, 136],
        "poster": "secret_wanted_poster", "stamp": "secret_wanted_stamp", "verso": "secret_ficha_verso",
        "trophy": "trophy_dono", "trophy_rare": "trophy_dono_rare",
    }
    if gravar(PATH, raw, m):
        print("manifest: 10e2 aplicada (%d folhas/pecas, opp_sec_demonio, dono_hud)" % n)
    else:
        print("manifest: 10e2 ja aplicada")
    if faltam:
        print("ARQUIVO FALTANDO para: " + ", ".join(faltam))


if __name__ == "__main__":
    main()
