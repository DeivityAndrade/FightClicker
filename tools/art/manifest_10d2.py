# Fase 10d2 (UI/UX): registra no manifest a arte do ciborgue A PRENSA (2o do torneio secreto):
#  - as 26 folhas opp_sec_ciborgue_* e os 2 retratos de tools/art/fase10d2_ciborgue_sprites.json (quadro 176x144, pivo 90,138);
#    C6: o "tss" sai SO no contato do direto (heavy / ground_punch, quadro 1): o `tique_frame` do idle e a nota do held_clinch saem do registro;
#  - os troféus PLACEHOLDER trophy_cib / trophy_cib_rare (44x30, pivo 22,29: o PARAFUSO DA PRENSA); os PNGs são gerados aqui se não existirem;
#  - by_data_id.opp_sec_ciborgue (acoes, retrato, escala, fight_dx) e by_data_id.cyborg_hud (onde fica a luz-piloto em cada pose, cores, tempos de apresentacao).
# A arena e a do urso (arena_hangar_*, ja no manifest da 10d1).
#   python -I tools/art/manifest_10d2.py
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import json
import os
import struct
import zlib

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
REG = os.path.join(ROOT, "tools", "art", "fase10d2_ciborgue_sprites.json")
TROFEUS = os.path.join(ROOT, "assets", "sprites", "chave_mundial")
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


# ---------------------------------------------------------------------------------------------- troféus placeholder (PNG RGBA sem PIL)
def _png(w, h, px):
    raw = b""
    for y in range(h):
        raw += b"\x00" + b"".join(bytes(px[y][x]) for x in range(w))

    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")


def _parafuso(raro):
    w, h = 44, 30
    px = [[(0, 0, 0, 0) for _ in range(w)] for _ in range(h)]
    tinta, ouro, claro, escuro = (40, 28, 16, 255), (212, 160, 40, 255), (250, 214, 90, 255), (140, 96, 24, 255)
    madeira, m_claro, placa = (112, 72, 40, 255), (150, 100, 56, 255), (236, 196, 80, 255)

    def ret(x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px[y][x] = c
    ret(3, 23, 40, 29, tinta)  # pedestal
    ret(4, 24, 39, 28, madeira)
    ret(4, 24, 39, 24, m_claro)
    ret(16, 25, 27, 27, placa)
    ret(18, 26, 25, 26, escuro)
    ret(18, 12, 25, 22, tinta)  # haste com rosca
    ret(19, 12, 24, 22, ouro)
    for y in range(13, 22, 2):
        ret(19, y, 24, y, escuro)
    ret(19, 12, 20, 22, claro)
    ret(13, 4, 30, 12, tinta)  # cabeca sextavada
    ret(14, 5, 29, 11, ouro)
    ret(13, 4, 14, 5, (0, 0, 0, 0))
    ret(29, 4, 30, 5, (0, 0, 0, 0))
    ret(13, 11, 14, 12, (0, 0, 0, 0))
    ret(29, 11, 30, 12, (0, 0, 0, 0))
    ret(15, 5, 28, 6, claro)
    ret(15, 10, 28, 11, escuro)
    ret(19, 7, 24, 9, tinta)  # fenda
    ret(20, 8, 23, 8, escuro)
    if raro:
        for (x, y) in [(6, 8), (37, 8), (9, 3), (34, 3), (4, 15), (39, 15), (7, 19), (36, 19)]:
            px[y][x] = claro
            px[y][x + 1] = ouro
        for (x, y) in [(10, 12), (33, 12), (12, 17), (31, 17)]:
            px[y][x] = ouro
        for (x, y) in [(15, 8), (16, 9), (17, 8), (26, 9), (27, 8), (28, 9)]:  # a assinatura riscada na cabeca
            px[y][x] = tinta
        ret(30, 24, 36, 24, claro)
    return _png(w, h, px)


def trofeus():
    for nome, raro in (("trophy_cib", False), ("trophy_cib_rare", True)):
        p = os.path.join(TROFEUS, nome + ".png")
        if not os.path.exists(p):
            open(p, "wb").write(_parafuso(raro))


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B = m["sprites"], m["by_data_id"]
    reg = json.load(open(REG, encoding="utf-8"))
    trofeus()
    n = 0
    for sid, d in reg["sprites"].items():
        if sid.startswith("_"):
            continue
        e = inteiro(dict(d))
        if sid == "opp_sec_ciborgue_idle":
            e.pop("tique_frame", None)  # C6: o idle nao tem "tss"
            e["note"] = "A PRENSA em guarda canhota (o braço de metal é o da frente, do lado de cá = o ESQUERDO dele). Sem 'tss' aqui (C6): o 'tss' sai só no contato do direto (heavy, quadro 1)."
        if sid == "opp_sec_ciborgue_held_clinch":
            e["note"] = "Preso no clinch: curvado para a frente, a cabeça baixa presa debaixo do braço do lutador, a prensa pendurada empurrando; se debate 1 px. Sem 'tss' (C6)."
        S[sid] = dict(sorted(e.items()))
        n += 1
    for nome, raro in (("trophy_cib", False), ("trophy_cib_rare", True)):
        S[nome] = {"file": RES + "chave_mundial/" + nome + ".png", "fps": 0, "frame_size": [44, 30], "frames": 1, "pivot": [22, 29],
                   "note": "Fase 10d2 (PLACEHOLDER até o polimento): troféu da PRENSA: o PARAFUSO DA PRENSA " + ("ASSINADO (halo, brilhinhos e a assinatura riscada na cabeça)" if raro else "DOURADO (cabeça sextavada, rosca, pedestal de madeira com plaquinha)") + ". 44x30, pivô (22,29) como os outros troféus."}
    acoes = {}
    for sid in S:
        if sid.startswith("opp_sec_ciborgue_"):
            acoes[sid[len("opp_sec_ciborgue_"):]] = sid
    acoes["block"] = "opp_sec_ciborgue_hit"
    acoes["signature"] = "opp_sec_ciborgue_hit"
    acoes["tired"] = "opp_sec_ciborgue_idle"  # ele não cansa
    acoes["walk"] = "opp_sec_ciborgue_idle"
    B["opp_sec_ciborgue"] = {
        "_nota": "Fase 10d2: A PRENSA, o ciborgue do torneio secreto (quadro 176x144, pivô 90,138; 109 px em guarda). Poses em tools/art/fase10d2_ciborgue_sprites.json (storyboard_poses). "
                 "fight_dx 14: o pivô de luta dele fica em x 360 (o direto, hit_point -65, alcança o discípulo em 295). A tela (ui/luta_ciborgue.gd) escolhe as poses pelos eventos do motor (cyborg.*).",
        "actions": dict(sorted(acoes.items())), "color": "r2", "facing": "esquerda", "name_hint": "A Prensa",
        "portrait": "portrait_opp_sec_ciborgue", "portrait_silhouette": "portrait_opp_sec_ciborgue_silhouette", "portrait_frame": "ui_portrait_frame",
        "pos": [346, 318], "profile": "FORTE", "scale": 1.0, "fight_dx": 14,
    }
    B["cyborg_hud"] = {
        "_nota": "Fase 10d2 (ui/luta_ciborgue.gd): o que a tela da luta da PRENSA le. light_at = a luz-piloto pintada na folha, relativa ao pivô, por pose (em pé jam_hold -7,-82; no chão 24,-31; preso -21,-63); "
                 "a tela acende um halo vermelho em volta dela na janela e um verde no 'plim'. elbow_at = o cotovelo travado (onde saem faísca e vapor). taps = as horas dos tapas no cotovelo desde o gesto (0,3 e 0,7 s, o quadro 1 do jam_hold). "
                 "tss_sheets = só nestas folhas o 'tss' sai (quadro hit_frame = o contato, C6). trophy = o PARAFUSO DA PRENSA (comum e assinado).",
        "light_at": {"stand": [-7, -82], "ground": [24, -31], "clinch": [-21, -63]},
        "elbow_at": {"stand": [-22, -74], "ground": [8, -46], "clinch": [-30, -66]},
        "taps": [0.3, 0.7], "tss_sheets": ["heavy", "ground_punch"], "light_red": "R3", "light_green": "G3",
        "fall_from_y": -30, "trophy": "trophy_cib", "trophy_rare": "trophy_cib_rare",
    }
    if gravar(PATH, raw, m):
        print("manifest: 10d2 aplicada (%d folhas, opp_sec_ciborgue, cyborg_hud, 2 trofeus)" % n)
    else:
        print("manifest: 10d2 ja aplicada")


if __name__ == "__main__":
    main()
