# Fase 10c1 (UI/UX): registra no manifest a arte do CAPITAO NAUFRAGIO (o chefe final): o corpo night_w4 (128x136), a ancora em camada por acao
# (224x200), o pombo (16x14), a vela (o lencol), as acoes da mare (tide_call, wave_rise, wave_break, low_tide) e a ARENA do Naufragio (parada, o rio
# subindo, navegando em 5 camadas com paralaxe, a vitoria). Tambem cria fight_layout.arenas.arena_naufragio.
#   python -I tools/art/manifest_10c.py
# Le tools/art/fase10c_viloes.json (Artista de Personagens) e tools/art/fase10c_pecas.json (Diretor de Arte); so acrescenta/atualiza as chaves desta
# fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import copy
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META_VILOES = os.path.join(ROOT, "tools", "art", "fase10c_viloes.json")
META_PECAS = os.path.join(ROOT, "tools", "art", "fase10c_pecas.json")
RES = "res://assets/sprites/"
ARENA = "arena_naufragio"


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
    S, B, FL = m["sprites"], m["by_data_id"], m["fight_layout"]
    # 1) o capitao: folhas, camadas da ancora, pombo, vela, retratos e o mapa de acoes
    v = json.load(open(META_VILOES, encoding="utf-8"))
    for sid, d in v["sprites"].items():
        S[sid] = dict(sorted(inteiro(d).items()))
    for did, d in v["by_data_id"].items():
        B[did] = inteiro(d)
    # 2) pecas do Diretor de Arte: a arena do Naufragio
    p = json.load(open(META_PECAS, encoding="utf-8"))
    p.pop("_layout", None)
    for sid, d in p.items():
        if d.get("reuse"):
            continue
        e = {k: inteiro(x) for k, x in d.items() if k not in ("rel", "replaces")}
        e["file"] = RES + d["rel"]
        S[sid] = dict(sorted(e.items()))
    # 3) a arena (mesma geometria da arena do Ringue; as camadas do navegando e do momento sao lidas por ui/luta_naufragio.gd)
    a = copy.deepcopy(FL["arenas"]["arena_ringue"])
    a.pop("note", None)
    a["lugar"] = "Capitulo final, CONVES do navio encalhado na Avenida do Rio (parado), o rio subindo e o navio navegando (ui/luta_naufragio.gd)"
    a["ropes_overlay"] = ARENA + "_ropes_side"
    a["lamp"] = False
    a["river"] = {"sprite": ARENA + "_rio_sobe", "semaphore": ARENA + "_semaforo", "speech_frame": 5}
    a["sail"] = {"speed": 90.0, "viaduct_every_s": 28.0, "viaduct_first_s": 1.0, "viaduct_speed_mult": 1.2, "viaduct_lower_x": 840, "viaduct_clear_x": -280,
                 "layers": ["nav_ceu", "nav_cidade", "nav_fachadas", "nav_agua", "nav_viaduto", "nav_navio"]}
    a["victory_bg"] = ARENA + "_vitoria_bg"
    a["note"] = "Fase 10c1: mesmas camadas e posicoes das outras arenas (_bg, _crowd_back, _crowd_front, _ropes_side). A velocidade do fundo e o ritmo do viaduto sao de tela (a luta e curta: 90 px/s em vez dos 24 sugeridos)."
    FL["arenas"][ARENA] = a
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 10c ja aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 10c aplicada (%d folhas do capitao, %d pecas da arena)" % (len(v["sprites"]), len(p)))


if __name__ == "__main__":
    main()
