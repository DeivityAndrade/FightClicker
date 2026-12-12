# Fase 10c2 (UI/UX): registra no manifest a arte do pano O LENCOL (a 2a arte do Gato Preto): os 3 tamanhos do pano (sheet_cover_p/m/g, 6 quadros), o pano voando
# (sheet_fly), o pano amassado (sheet_floor), os 3 pontinhos (ui_sheet_pip), a placa do aviso (ui_sheet_banner, 9-slice com meio em tile), os icones da passiva
# (passive_sheet*), o icone da arte (art_gato_preto*) e o busto do capuz (mural_portrait_capuz). Tambem cria by_data_id.sheet_hud (o que a tela da luta le).
#   python -I tools/art/manifest_10c2.py
# Le tools/art/fase10c2_pecas.json (Diretor de Arte); so acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META_PECAS = os.path.join(ROOT, "tools", "art", "fase10c2_pecas.json")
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


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S, B = m["sprites"], m["by_data_id"]
    p = json.load(open(META_PECAS, encoding="utf-8"))
    for sid, d in p.items():
        e = {k: inteiro(x) for k, x in d.items() if k not in ("rel", "patch_margins")}
        e["file"] = RES + d["rel"]
        if "patch_margins" in d:  # o formato do manifest e nine_slice {left, top, right, bottom}
            l, t, r, b = [int(x) for x in d["patch_margins"]]
            e["nine_slice"] = {"left": l, "top": t, "right": r, "bottom": b}
        S[sid] = dict(sorted(e.items()))
    B["sheet_hud"] = {
        "pip": "ui_sheet_pip", "count": 3, "step_px": 9, "icon": "passive_sheet", "icon_9": "passive_sheet_9",
        "banner": "ui_sheet_banner", "fly": "sheet_fly", "cover": {"p": "sheet_cover_p", "m": "sheet_cover_m", "g": "sheet_cover_g"},
        "cover_top": {"p": 77, "m": 95, "g": 119},
        "note": "Fase 10c2: O LENCOL na luta (ui/luta_pano.gd). 3 pontinhos de 7x7 (passo 9) depois do icone 9x9, ao lado da SUA vida; o pano em 3 tamanhos "
                "(escolhido pela altura da guarda do adversario, black_cat_art.sheet_view.size_by_height); cover_top = altura do topo do pano acima do pivo."}
    B["gato_preto"] = {"icon": "art_gato_preto", "icon_9": "art_gato_preto_9", "mentor_bust": "mural_portrait_capuz", "passive_icon": "passive_sheet",
                       "passive_icon_9": "passive_sheet_9", "passive_icon_locked": "passive_sheet_locked",
                       "note": "Fase 10c2: a 3a escolha de 2a arte (so plano B). O capuz no prego ocupa o lugar do busto do mentor (BustoMentor, mentor_kind black_cat)."}
    if gravar(PATH, raw, m):
        print("manifest: 10c2 aplicada (%d pecas, sheet_hud, gato_preto)" % len(p))
    else:
        print("manifest: 10c2 ja aplicada")


if __name__ == "__main__":
    main()
