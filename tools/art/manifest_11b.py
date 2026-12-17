# Fase 11b (UI/UX): registra no manifest a arte final do FIM (vitoria final, foto, creditos, cartaz do menu, selo do mural):
#  - as poses novas de tools/art/fase11b_poses_sprites.json (discipulo em camadas, John velho de luta e de sala, busto da foto) e a lista de acoes
#    nova em by_data_id.opp_final_john.actions (ground_to_sit, sit_reach, rise_pulled, handclasp, ko_sit_look);
#  - as pecas de assets/sprites/ending/ (foto, moldura, mao do Osmar, paper_wipe, creditos), o cartaz do menu e os 3 selos do mural;
#  - os pontos layout.*_final_photo_spot (canto de cima da moldura) e by_data_id.final_photo (o que ui/foto_final.gd le).
#   python -I tools/art/manifest_11b.py            (idempotente: rodar de novo nao muda nada)
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Depois: Godot --headless --import (gera os .import dos PNG novos).
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
REG = os.path.join(ROOT, "tools", "art", "fase11b_poses_sprites.json")
E = "res://assets/sprites/ending/"
GEN = " Fase 11b (tools/art/make_arte_fase11b.gd; registrado por manifest_11b.py)."


def peca(nome, w, h, frames=1, fps=0, pivot=(0, 0), nota="", **extra):
    d = {"file": E + nome + ".png", "frame_size": [w, h], "frames": frames, "fps": fps, "pivot": list(pivot), "note": nota + GEN}
    d.update(extra)
    return d


PECAS = {
    "final_photo_bg": peca("final_photo_bg", 34, 22, nota="Fundo da foto nova: papel com a poca amarela da lampada. Fica em (3,3) da moldura 40x28 (compacta: recorte x1..32 em (2,2))."),
    "final_photo_frame": peca("final_photo_frame", 40, 28, 2, 0, anim={"pin": [0], "nopin": [1]},
                              nota="Moldura de madeira clara da foto nova (40x28, com contorno). Q0 com percevejo, Q1 sem. Por cima do fundo e dos bustos; furo 34x22 em (3,3)."),
    "final_photo_frame_compact": peca("final_photo_frame_compact", 36, 26, 2, 0, anim={"pin": [0], "nopin": [1]},
                                      nota="Moldura compacta 36x26 para a parede apertada da academia (furo 32x22 em (2,2))."),
    "hand_pin_photo": peca("hand_pin_photo", 32, 86, 3, 5, (12, 80), loop=False, anim={"hold": [0], "pin": [1], "leave": [2]},
                           nota="A mao e a manga do Osmar que prendem a foto (V7, 3 quadros 32x86). Pivo (12,80) = o percevejo da foto presa."),
    "paper_wipe_garage": peca("paper_wipe_garage", 192, 136, 8, 10, loop=False, nota="V8: o papel come a cor da parede da garagem (8 quadros 192x136, regiao (172,48,192,136) a 2x). A foto nova fica colorida."),
    "paper_wipe_screen": peca("paper_wipe_screen", 640, 360, 8, 10, loop=False, nota="Papel que come a cor da tela inteira (8 quadros 640x360): V8 e E1 (ao contrario)."),
    "credits_page_tile": peca("credits_page_tile", 190, 360, nota="Pagina em branco dos creditos (tile)."),
    "credits_thread": peca("credits_thread", 64, 3, nota="O fio de lapis (tile horizontal)."),
    "credits_thread_span": peca("credits_thread_span", 76, 8, nota="Trecho do fio com a curva entre dois retratos."),
    "credits_pin": peca("credits_pin", 3, 3, nota="Percevejo dos retratos."),
    "credits_portrait_frame": peca("credits_portrait_frame", 62, 66, nota="Moldura de papel do retrato de uma geracao (a lapis)."),
    "credits_portrait_frame_old": peca("credits_portrait_frame_old", 42, 48, nota="Moldura de papel menor (versao compacta para paginas cheias)."),
    "credits_old_photo_pencil": peca("credits_old_photo_pencil", 36, 42, nota="A foto antiga a lapis (primeira do fio)."),
    "credits_john_young_pencil": peca("credits_john_young_pencil", 56, 60, nota="O retrato do John jovem a lapis."),
    "credits_lamp_light": peca("credits_lamp_light", 241, 300, nota="A lampada pendurada e a poca amarela sobre a foto nova (unica luz quente)."),
    "credits_text_band": peca("credits_text_band", 400, 44, nota="Faixa de papel da area dos textos dos creditos."),
    "menu_item_foto_final": {"file": "res://assets/sprites/menu/menu_item_foto_final.png", "frame_size": [56, 54], "frames": 1, "fps": 0, "pivot": [0, 0],
                             "photo_at": [8, 4], "note": "Cartaz do menu: moldura de papel com a tira ATE ONDE CHEGAMOS; a foto (34x22 do furo + moldura) entra por codigo em (8,4)." + GEN},
    "ui_mural_seal_john": {"file": "res://assets/sprites/ui/mural/ui_mural_seal_john.png", "frame_size": [20, 24], "frames": 1, "fps": 0, "pivot": [0, 0],
                           "anchor_on_frame": [-6, 48], "note": "Selo VENCEU O JOHN no retrato de quem venceu: 20x24, embaixo a ESQUERDA da moldura 62x66 em (-6,48) (o ui_mural_seal fica a direita)." + GEN},
    "ui_mural_seal_john_text": {"file": "res://assets/sprites/ui/mural/ui_mural_seal_john_text.png", "frame_size": [94, 13], "frames": 1, "fps": 0, "pivot": [0, 0],
                                "note": "Faixa de texto do selo (so se couber)." + GEN},
    "ui_seal_john": {"file": "res://assets/sprites/ui/mural/ui_seal_john.png", "frame_size": [18, 13], "frames": 1, "fps": 0, "pivot": [0, 0],
                     "nine_slice": {"left": 6, "top": 3, "right": 6, "bottom": 3},
                     "note": "Faixa 9-slice 18x13 (6/3/6/3) da cor do selo do John: fundo da faixa ATE ONDE CHEGAMOS do mural." + GEN},
}

# Canto de cima a esquerda da MOLDURA (pontos do Diretor de Arte, docs/arte/mockups/fase11b_final.png)
PONTOS = {
    "garage_final_photo_spot": [262, 108],
    "gym_final_photo_spot": [128, 152],
    "center_final_photo_spot": [177, 91],
    "temple_final_photo_spot": [455, 52],
    "dojo_final_photo_spot": [261, 101],
}

FINAL_PHOTO = {
    "_nota": "Fase 11b (ui/foto_final.gd): como a foto nova e montada por codigo. Moldura 40x28 (compacta 36x26 na academia); fundo em inner_at; o discipulo (retrato do mural, recorte) e o busto do John por cima; a moldura por ultimo. "
             "Pontos = canto de cima a esquerda da moldura. A foto antiga fica ao lado (a nova nao cobre nada).",
    "bg": "final_photo_bg", "frame": "final_photo_frame", "frame_compact": "final_photo_frame_compact", "john_bust": "final_photo_john",
    "inner_at": [3, 3], "inner_size": [34, 22], "compact_inner_at": [2, 2], "compact_inner_size": [32, 22], "compact_locations": ["gym"],
    "disciple_bust_sheet": "mural_portrait_disc", "disciple_at": [0, 0],
    "hover_rect_pad": 0, "menu_card": "menu_item_foto_final", "menu_pos": [409, 122],
    "john_room": {"idle": "john_old_room_idle", "train": "john_old_room_train", "look": "john_old_room_look", "ready": "john_old_room_ready", "gesture": "john_old_room_gesture_short"},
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
    S, B, L = m["sprites"], m["by_data_id"], m["layout"]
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
    for k, v in PONTOS.items():
        L[k] = list(v)
    acoes = B["opp_final_john"]["actions"]
    for k, v in reg["by_data_id_actions"].items():
        acoes[k] = v
    B["opp_final_john"]["actions"] = dict(sorted(acoes.items()))
    B["final_photo"] = FINAL_PHOTO
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n")
    if raw.endswith("\r\n"):
        out += "\r\n"
    if out != raw:
        open(PATH, "wb").write(out.encode("utf-8"))
        print("manifest: 11b aplicada (%d folhas/pecas, %d pontos, final_photo, opp_final_john.actions)" % (n, len(PONTOS)))
    else:
        print("manifest: 11b ja aplicada")
    if faltam:
        print("ARQUIVO FALTANDO para: " + ", ".join(faltam))


if __name__ == "__main__":
    main()
