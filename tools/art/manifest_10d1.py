# Fase 10d1 (UI/UX): registra no manifest a arte do TORNEIO DO NAO CONSTA e do urso ARMANDO PARDO:
#  - as folhas do urso (opp_sec_urso_*, retrato, silhueta, bear_partner_*) de tools/art/fase10d_urso_sprites.json;
#  - as pecas de tools/art/fase10d1_pecas.json (banco, envelope por hora, pano alto/baixo, efeitos, icone EM PE!, trofeus);
#  - o bafo (fx_urso_breath, lido do PNG), as 4 camadas da arena HANGAR (arena_hangar_*) no contrato das arenas do Brejo e do Circo;
#  - by_data_id.opp_sec_urso (acoes, retrato, escala, fight_dx), by_data_id.urso_hud (cor do numero dourado, efeitos), by_data_id.sheet_hud (pano do urso),
#    layout.temple_bear_partner_spot e o alias trophy_urso / trophy_urso_rare (os ids que o dado league_secret.json usa).
#   python -I tools/art/manifest_10d1.py
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import json
import os
import struct

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
URSO = os.path.join(ROOT, "tools", "art", "fase10d_urso_sprites.json")
PECAS = os.path.join(ROOT, "tools", "art", "fase10d1_pecas.json")
RES = "res://assets/sprites/"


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


def tamanho_png(res_path):
    p = os.path.join(ROOT, res_path.replace("res://", ""))
    d = open(p, "rb").read(32)
    return struct.unpack(">II", d[16:24])


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B, L = m["sprites"], m["by_data_id"], m["layout"]
    urso = json.load(open(URSO, encoding="utf-8"))
    pecas = json.load(open(PECAS, encoding="utf-8"))
    n = 0
    for fonte in (urso["sprites"], pecas["sprites"]):
        for sid, d in fonte.items():
            if sid.startswith("_"):
                continue
            e = inteiro(dict(d))
            if "rel" in e:
                e.pop("rel")
            S[sid] = dict(sorted(e.items()))
            n += 1
    # o bafo: 3 quadros de 16x12 (o PNG tem 48x12), no meio do quadro
    b_file = RES + "opponents/opp_sec_urso/fx_urso_breath.png"
    S["fx_urso_breath"] = {"file": b_file, "fps": 12, "frame_size": [16, 12], "frames": 3, "pivot": [8, 6], "loop": False,
                           "note": "Fase 10d1: o BAFO do urso aberto (storyboard D2): 3 quadros a 12 qps, 1 vez, a cada 0,4 s na boca (open.breath_at, ja virado para a esquerda)."}
    # a arena HANGAR (as camadas do Brejo/Circo: bg 0,0; crowd_back 0,180; crowd_front 0,312; ropes_side 0,196)
    h = RES + "chave_mundial/hangar/"
    S["arena_hangar_bg"] = {"file": h + "arena_hangar_bg.png", "fps": 0, "frame_size": [640, 360], "frames": 1, "pivot": [0, 0], "pos": [0, 0], "layer": "fundo", "z": -100,
                            "note": "Fase 10d1: ARENA DA LUTA do urso: o HANGAR DO DIRIGIVEL PARADO (parado: nada pisca; so o povo mexe). Mesmo contrato das outras arenas (docs/arte/direcao-visual.md)."}
    S["arena_hangar_crowd_back"] = {"file": h + "arena_hangar_crowd_back.png", "fps": 4, "frame_size": [640, 100], "frames": 2, "pivot": [0, 0], "pos": [0, 180], "loop": True,
                                    "note": "Fase 10d1: o povo de tras do hangar. Laco [0,1]."}
    S["arena_hangar_crowd_front"] = {"file": h + "arena_hangar_crowd_front.png", "fps": 4, "frame_size": [640, 48], "frames": 2, "pivot": [0, 0], "pos": [0, 312], "loop": True,
                                     "note": "Fase 10d1: o povo da frente do hangar. Laco [0,1]."}
    S["arena_hangar_ropes_side"] = {"file": h + "arena_hangar_ropes_side.png", "fps": 0, "frame_size": [640, 161], "frames": 1, "pivot": [0, 0], "pos": [0, 196],
                                    "note": "Fase 10d1: as cordas laterais por cima dos lutadores. Chao livre x 200..440 vazio."}
    # os ids de troféu que o dado usa (league_secret.json -> trophy.sprite / sprite_rare)
    S["trophy_urso"] = dict(S["trophy_secret_perna"])
    S["trophy_urso_rare"] = dict(S["trophy_secret_perna_rare"])
    # o lutador: as acoes que a tela pede e o urso nao tem (block, signature) caem na pose de levar golpe
    acoes = {}
    for sid in S:
        if sid.startswith("opp_sec_urso_"):
            acoes[sid[len("opp_sec_urso_"):]] = sid
    acoes["block"] = "opp_sec_urso_hit"
    acoes["signature"] = "opp_sec_urso_hit"
    acoes["entrance"] = "opp_sec_urso_walk"
    B["opp_sec_urso"] = {
        "_nota": "Fase 10d1: ARMANDO PARDO, o urso do torneio secreto (quadro 176x144, pivo 95,138; de 4 = 66 px, em pe = 118 px). Poses do storyboard em tools/art/fase10d_urso_sprites.json (storyboard_poses). "
                 "fight_dx 14: o pivo de luta dele fica em x 360 (a patada alcanca o discipulo em 296). A tela (ui/luta_urso.gd) escolhe as poses pelos eventos do motor (bear.*).",
        "actions": dict(sorted(acoes.items())), "color": "r2", "facing": "esquerda", "name_hint": "Armando Pardo",
        "portrait": "portrait_opp_sec_urso", "portrait_silhouette": "portrait_opp_sec_urso_silhouette", "portrait_frame": "ui_portrait_frame",
        "pos": [346, 318], "profile": "FORTE", "scale": 1.0, "fight_dx": 14,
    }
    B["urso_hud"] = {
        "_nota": "Fase 10d1 (ui/luta_urso.gd): o que a tela da luta do urso le. open_color = a cor Y0 do numero dourado da janela aberta (mais quente e escura que o Y1 normal; storyboard U4/D3); "
                 "glint = o brilho 1 vez; stand_icon = o icone 16x16 do aviso EM PE!; bench = o banco do corner (6 quadros: inteiro, quebra_a, quebra_b, destrocos, destrocos_2, destrocos_3).",
        "open_color": "Y0", "glint": "fx_open_glint", "stand_icon": "icon_urso_stand", "bench": "hangar_bench", "bench_pos": [478, 318], "bench_bear_dx": -32,
        "paw_trail": "fx_urso_paw_trail", "claw": "fx_urso_claw", "dust": "fx_urso_dust", "breath": "fx_urso_breath",
        "stand_head": [-21, -106], "cover": {"alto": "sheet_cover_urso_alto", "baixo": "sheet_cover_urso_baixo"},
        "envelope": {"hour_prefix": "temple_obj_envelope_", "glint_frame": 1}, "trophy": "trophy_urso", "trophy_rare": "trophy_urso_rare",
    }
    sh = B["sheet_hud"]
    sh["cover_top"] = dict(sh.get("cover_top", {}), alto=122, baixo=70)
    sh["cover_half"] = dict(sh.get("cover_half", {}), alto=56, baixo=79)
    sh["cover_urso"] = {"alto": "sheet_cover_urso_alto", "baixo": "sheet_cover_urso_baixo"}
    # o canto do urso no templo: longe do saco (303,272), dos botoes, do HUD, do caixote e do Osmar (548,250)
    L["temple_bear_partner_spot"] = [236, 324]
    if gravar(PATH, raw, m):
        print("manifest: 10d1 aplicada (%d pecas, hangar, opp_sec_urso, urso_hud)" % n)
    else:
        print("manifest: 10d1 ja aplicada")


if __name__ == "__main__":
    main()
