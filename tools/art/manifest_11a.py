# Fase 11a (UI/UX): registra no manifest a arte da ULTIMA LUTA (o John Bullet mais velho no dojo):
#  - as 27 folhas opp_john_old_* + os 2 retratos de tools/art/fase11_john_sprites.json (quadro 112x104, pivo 56,98, virado a esquerda);
#  - o palco: arena_dojo_bg, a esteirinha (arena_dojo_sign), a porta a lapis (final_door_pencil, 4 quadros), os feixes brancos (arena_dojo_beams e
#    arena_dojo_beam), a faisca dos toques (fx_tap_spark) e o brilho do simbolo (fx_emblem_glow);
#  - fight_layout.arenas.arena_dojo (sem torcida) e by_data_id.opp_final_john (o adversario `adv_john`: acoes ligadas as folhas old) e john_hud
#    (o que ui/luta_john.gd le: pontos da esteirinha, da porta, da faisca e do brilho).
#   python -I tools/art/manifest_11a.py            (idempotente: rodar de novo nao muda nada)
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Depois: Godot --headless --import (gera os .import dos PNG novos).
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
REG = os.path.join(ROOT, "tools", "art", "fase11_john_sprites.json")
ARENA = "res://assets/sprites/dojo/arena/"
GEN = " Fase 11a (tools/art/make_arte_fase11_arena_dojo.gd; registrado por manifest_11a.py)."

PECAS = {
    "arena_dojo_bg": {"file": ARENA + "arena_dojo_bg.png", "frame_size": [640, 360], "frames": 1, "fps": 0, "pivot": [0, 0], "pos": [0, 0],
                      "layer": "fundo", "z": -100,
                      "note": "O dojo visto de perto (arena da ULTIMA LUTA): parede de madeira de pe na pagina em branco, assoalho, papel a direita. Parado (J6). A lampada (320,62), o fio, o batente da porta e a sombra da esteirinha ja estao nele." + GEN},
    "arena_dojo_sign": {"file": ARENA + "arena_dojo_sign.png", "frame_size": [94, 88], "frames": 1, "fps": 0, "pivot": [46, 74], "spot": [346, 318],
                        "layer": "frente_do_fundo", "z": -30,
                        "note": "A esteirinha do dojo (o sinal) sob os pes do John: pivo (46,74) = os dois pes marcados em (346,318)." + GEN},
    "final_door_pencil": {"file": ARENA + "final_door_pencil.png", "frame_size": [112, 150], "frames": 4, "fps": 8, "pivot": [0, 0], "pos": [370, 150],
                          "layer": "frente_do_fundo", "z": -40, "loop": False,
                          "anim": {"closed": [0], "third": [1], "jammed": [2], "jolt": [3, 2]},
                          "note": "A porta de enrolar a grafite sobre o papel. 0 fechada, 1 a 1/3, 2 emperrada (borda em y 194), 3 tranco de 1 px (volta ao 2)." + GEN},
    "arena_dojo_beams": {"file": ARENA + "arena_dojo_beams.png", "frame_size": [640, 360], "frames": 1, "fps": 0, "pivot": [0, 0], "pos": [0, 0],
                         "layer": "frente", "z": 600,
                         "note": "Os 3 feixes brancos do R1 (so os pixels do feixe), por cima de tudo. Aparecem so na cena do Reencontro." + GEN},
    "arena_dojo_beam": {"file": ARENA + "arena_dojo_beam.png", "frame_size": [80, 290], "frames": 1, "fps": 0, "pivot": [40, 0],
                        "note": "1 feixe solto (pivo no topo) para varrer a porta no R1." + GEN},
    "fx_tap_spark": {"file": ARENA + "fx_tap_spark.png", "frame_size": [13, 13], "frames": 3, "fps": 15, "pivot": [6, 6], "loop": False,
                     "note": "A faisca creme dos dois toques de luvas (3 quadros de 13x13, maior e mais clara depois do QA B4). Vai em (OP.x-16, OP.y-56)." + GEN},
    "fx_emblem_glow": {"file": ARENA + "fx_emblem_glow.png", "frame_size": [25, 25], "frames": 2, "fps": 4, "pivot": [12, 12], "loop": False,
                       "note": "O brilho creme do simbolo da escola no peito do discipulo (R8, 2 quadros). Vai em (PL.x+4, PL.y-48)." + GEN},
}

ARENA_DOJO = {
    "lugar": "o dojo (a ULTIMA LUTA: o John mais velho)", "lamp": False, "no_crowd": True, "ground_free_x": [200, 440],
    "sign": "arena_dojo_sign", "door": "final_door_pencil",
}

JOHN_HUD = {
    "_nota": "Fase 11a (ui/luta_john.gd, ui/janela_final.gd): o que a tela da ULTIMA LUTA le. sign = a esteirinha (spot = os pes dele); door = a porta a lapis, 'jammed' (quadro 2) durante a luta; "
             "spark_at = onde a faisca dos toques nasce (relativo ao pivo dele: OP.x-16, OP.y-56); glow_at = o brilho do simbolo no peito do discipulo (PL.x+4, PL.y-48). "
             "Tempos do aviso (taps_at_s, gesture_s, wind_from_s, antic_from_s) vem do dado `john_screen` do dojo.json; estes sao so o reserva.",
    "sign": "arena_dojo_sign", "sign_spot": [346, 318], "door": "final_door_pencil", "door_pos": [370, 150], "door_quadro": 2,
    "beams": "arena_dojo_beams", "beam": "arena_dojo_beam", "spark": "fx_tap_spark", "spark_at": [-16, -56],
    "glow": "fx_emblem_glow", "glow_at": [4, -48],
    "taps_at_s": [0.11, 0.33], "gesture_s": 0.44, "wind_from_s": 0.44, "antic_from_s": 0.85,
    "portrait": "portrait_opp_john_old", "portrait_silhouette": "portrait_opp_john_old_silhouette",
}


def inteiro(v):
    if isinstance(v, float) and v.is_integer():
        return int(v)
    if isinstance(v, list):
        return [inteiro(x) for x in v]
    if isinstance(v, dict):
        return {k: inteiro(x) for k, x in v.items()}
    return v


def existe(caminho_res):
    return os.path.exists(os.path.join(ROOT, caminho_res.replace("res://", "")))


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B = m["sprites"], m["by_data_id"]
    reg = json.load(open(REG, encoding="utf-8"))
    n = 0
    faltam = []
    for sid, d in reg["sprites"].items():
        e = inteiro(dict(d))
        S[sid] = dict(sorted(e.items()))
        if not existe(str(e.get("file", ""))):
            faltam.append(sid)
        n += 1
    for sid, d in PECAS.items():
        S[sid] = dict(sorted(inteiro(dict(d)).items()))
        if not existe(str(d["file"])):
            faltam.append(sid)
        n += 1
    m["fight_layout"]["arenas"]["arena_dojo"] = dict(ARENA_DOJO)
    B["opp_final_john"] = {
        "_nota": "Fase 11a: o John Bullet MAIS VELHO da ULTIMA LUTA (adversario `adv_john`, id opp_final_john; quadro 112x104, pivo 56,98, virado a esquerda, scale 1,0 = o mesmo corpo do jogador). "
                 "`actions` liga o motor as folhas opp_john_old_*: idle = guarda; heavy_wind (aviso, 3 quadros) e heavy_hook (o gancho, quadro 0 = contato) sao as da tela (ui/luta_john.gd); "
                 "stand_arms_low = a janela aberta depois do gancho (2 quadros de recuperacao) e a pose de quem venceu. Retrato e silhueta de grafite (antes do Reencontro).",
        "actions": dict(sorted(reg["by_data_id_actions"].items())), "color": "r2", "facing": "esquerda", "name_hint": "John Bullet",
        "portrait": "portrait_opp_john_old", "portrait_silhouette": "portrait_opp_john_old_silhouette", "portrait_frame": "ui_portrait_frame",
        "pos": [346, 318], "profile": "FORTE", "scale": 1.0,
    }
    B["john_hud"] = JOHN_HUD
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n")
    if raw.endswith("\r\n"):
        out += "\r\n"
    if out != raw:
        open(PATH, "wb").write(out.encode("utf-8"))
        print("manifest: 11a aplicada (%d folhas/pecas, opp_final_john, john_hud, arena_dojo)" % n)
    else:
        print("manifest: 11a ja aplicada")
    if faltam:
        print("ARQUIVO FALTANDO para: " + ", ".join(faltam))


if __name__ == "__main__":
    main()
