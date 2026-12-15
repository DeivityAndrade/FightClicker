# Fase 10e1 (UI/UX): registra no manifest a arte de O VIGIA (3o do torneio secreto, "A sombra repete"):
#  - as folhas opp_sec_mestre_* (o mestre e a camada da sombra, opp_sec_mestre_sombra_*) e os 2 retratos de tools/art/fase10e1_mestre_sprites.json
#    (quadro 220x156, pivo 100,146; a sombra e uma camada propria, mesmo quadro e mesmo pivo, desenhada ATRAS do mestre);
#  - os trofeus trophy_mestre / trophy_mestre_rare (44x30, pivo 22,29: a LANTERNA DO VIGIA). Se o PNG do Artista nao existe, gera um PLACEHOLDER (nunca sobrescreve);
#  - by_data_id.opp_sec_mestre (acoes, retrato, escala, fight_dx) e by_data_id.mestre_hud (cores e tempos de apresentacao da luta).
# FALTA DA ARTE: enquanto uma faixa pedida nao estiver no registro (ground_jab, clinch_jab, window_ground, window_clinch, sombra_bow), a acao usa a faixa mais proxima
# (ver FALLBACK); quando o Artista entregar e o registro tiver a faixa, e so rodar de novo: a faixa de verdade ganha.
#   python -I tools/art/manifest_10e1.py
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import json
import os
import struct
import zlib

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
REG = os.path.join(ROOT, "tools", "art", "fase10e1_mestre_sprites.json")
TROFEUS = os.path.join(ROOT, "assets", "sprites", "chave_mundial")
RES = "res://assets/sprites/"
PREFIXO = "opp_sec_mestre_"

# acao pedida pelo dado -> faixa mais proxima enquanto a de verdade nao existe
FALLBACK = {
    "ground_jab": "ground_punch",
    "clinch_jab": "clinch_punch",
    "window_ground": "ground_bottom_idle",
    "window_clinch": "held_clinch",
    "sombra_bow": "sombra_hold",
    "block": "hit",
    "signature": "hit",
    "tired": "idle",
    "walk": "entrance",
}


PEDIDAS = ["ground_jab", "clinch_jab", "window_ground", "window_clinch", "sombra_bow"]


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


# ---------------------------------------------------------------------------------------------- trofeus placeholder (PNG RGBA sem PIL)
def _png(w, h, px):
    raw = b""
    for y in range(h):
        raw += b"\x00" + b"".join(bytes(px[y][x]) for x in range(w))

    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")


def _lanterna(raro):
    w, h = 44, 30
    px = [[(0, 0, 0, 0) for _ in range(w)] for _ in range(h)]
    tinta, ouro, claro, escuro = (40, 28, 16, 255), (212, 160, 40, 255), (250, 214, 90, 255), (140, 96, 24, 255)
    madeira, m_claro, placa = (112, 72, 40, 255), (150, 100, 56, 255), (236, 196, 80, 255)
    lilas, lilas_c = (122, 79, 160, 255), (176, 122, 216, 255)
    vidro = (250, 240, 170, 255) if raro else (60, 52, 70, 255)

    def ret(x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px[y][x] = c
    ret(3, 23, 40, 29, tinta)  # pedestal
    ret(4, 24, 39, 28, madeira)
    ret(4, 24, 39, 24, m_claro)
    ret(16, 25, 27, 27, placa)
    ret(18, 26, 25, 26, escuro)
    ret(10, 14, 33, 22, tinta)  # corpo da lanterna deitada
    ret(11, 15, 32, 21, ouro)
    ret(11, 15, 32, 16, claro)
    ret(11, 20, 32, 21, escuro)
    for x in range(18, 30, 3):  # aneis do grip
        ret(x, 15, x, 21, escuro)
    ret(5, 11, 12, 22, tinta)  # cabeca com a lente
    ret(6, 12, 11, 21, ouro)
    ret(6, 14, 8, 19, vidro)
    ret(30, 10, 33, 13, tinta)  # botao
    ret(31, 11, 32, 12, claro)
    if raro:
        for (x, y) in [(2, 14), (3, 18), (1, 10)]:  # luz
            px[y][x] = claro
        for (x, y) in [(6, 5), (37, 8), (9, 3), (34, 3), (39, 15), (7, 8)]:
            px[y][x] = claro
        for x in range(12, 32, 2):  # a sombra lilas pontilhada no corpo
            px[17][x] = lilas
            px[19][x + 1 if x + 1 < 32 else x] = lilas_c
    return _png(w, h, px)


def trofeus():
    for nome, raro in (("trophy_mestre", False), ("trophy_mestre_rare", True)):
        p = os.path.join(TROFEUS, nome + ".png")
        if not os.path.exists(p):
            open(p, "wb").write(_lanterna(raro))
            print("trofeu placeholder criado: " + nome)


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
        S[sid] = dict(sorted(e.items()))
        n += 1
    for nome, raro in (("trophy_mestre", False), ("trophy_mestre_rare", True)):
        S[nome] = {"file": RES + "chave_mundial/" + nome + ".png", "fps": 0, "frame_size": [44, 30], "frames": 1, "pivot": [22, 29],
                   "note": "Fase 10e1: troféu do VIGIA: " + ("a LANTERNA DO VIGIA DOURADA (apagada, vidro escuro)" if not raro else "a LANTERNA ASSINADA (acesa, com a sombra lilás pintada no corpo)") + ". 44x30, pivô (22,29) como os outros troféus."}
    acoes = {}
    for sid in S:
        if sid.startswith(PREFIXO) and not sid.startswith(PREFIXO + "portrait"):
            acoes[sid[len(PREFIXO):]] = sid
    faltam = []
    for pedida, perto in FALLBACK.items():
        if pedida not in acoes:
            if perto in acoes:
                acoes[pedida] = acoes[perto]
            faltam.append(pedida)
    reais = [k for k in FALLBACK if k in acoes and acoes[k] == PREFIXO + k]
    B["opp_sec_mestre"] = {
        "_nota": "Fase 10e1: O VIGIA, o 3º do torneio secreto (quadro 220x156, pivô 100,146; 110 px em guarda). Poses em tools/art/fase10e1_mestre_sprites.json (storyboard_poses). "
                 "A sombra é camada própria (opp_sec_mestre_sombra_*), desenhada atrás dele no mesmo pivô; cada faixa diz em shadow_layer qual sombra fica por baixo. "
                 "fight_dx 14: o pivô de luta dele fica em x 360 (o direto, hit_point -57, e o eco, -60, alcançam o discípulo em ~300). A tela (ui/luta_mestre.gd) escolhe as poses pelos eventos do motor (mestre.*).",
        "actions": dict(sorted(acoes.items())), "color": "p2", "facing": "esquerda", "name_hint": "O Vigia",
        "portrait": "portrait_opp_sec_mestre", "portrait_silhouette": "portrait_opp_sec_mestre_silhouette", "portrait_frame": "ui_portrait_frame",
        "pos": [346, 318], "profile": "EQUILIBRADO", "scale": 1.0, "fight_dx": 14,
    }
    B["mestre_hud"] = {
        "_nota": "Fase 10e1 (ui/luta_mestre.gd): o que a tela da luta do VIGIA lê. A lanterna e a sombra vêm pintadas nas folhas (lantern_through_sheet): a tela só troca a faixa da sombra (rise, hold, echo, sink, idle) no tempo certo. "
                 "tira_quadros = os 3 quadros da tirinha da prévia: [faixa do mestre, quadro, faixa da sombra, quadro] (1 lanterna acesa com a sombra de pé, 2 o eco batendo, 3 a janela com a sombra deitada). "
                 "tira_recorte = o pedaço do quadro (x, y, largura, altura) que a tirinha mostra, em pixels do quadro 220x156. fall_x = onde ele entra andando na vinheta.",
        "tira_quadros": [["heavy", 0, "sombra_hold", 0], ["echo_wait", 0, "sombra_echo", 1], ["window", 0, "sombra_idle", 0]],
        "tira_recorte": [28, 20, 144, 128], "walk_from_x": 700, "bow_fps": 4.0,
        "trophy": "trophy_mestre", "trophy_rare": "trophy_mestre_rare",
    }
    if gravar(PATH, raw, m):
        print("manifest: 10e1 aplicada (%d folhas, opp_sec_mestre, mestre_hud, 2 trofeus)" % n)
    else:
        print("manifest: 10e1 ja aplicada")
    if faltam:
        print("faixas pedidas sem arte (usando a mais proxima): " + ", ".join(k for k in faltam if k in PEDIDAS and k not in reais))


if __name__ == "__main__":
    main()
