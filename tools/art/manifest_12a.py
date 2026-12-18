# Fase 12a (Diretor de Arte): registra no manifest as pecas da ESCADA DE PAPEL (tools/art/fase12a_sprites.json, gerado por
# tools/art/make_arte_fase12a.gd): folha do letreiro (comum e marcado), virada de pagina, placa do recorde, 3 icones e o icone do no
# Costume da casa (skill_doj_habit). As cores dos adversarios ficam em data/escada_cores.json (nao vao para o manifest).
#   python -I tools/art/manifest_12a.py            (idempotente: rodar de novo nao muda nada)
# So acrescenta/atualiza as chaves desta fase. Mantem o formato (tab, CRLF, UTF-8). Depois: Godot --headless --import.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
REG = os.path.join(ROOT, "tools", "art", "fase12a_sprites.json")
COPY_KEYS = ("loop", "text_rect", "text_center_x")


def main():
    raw = open(PATH, "rb").read().decode("utf-8")
    m = json.loads(raw)
    S = m["sprites"]
    reg = json.load(open(REG, encoding="utf-8"))["sprites"]
    faltam = []
    for sid, d in reg.items():
        e = {"file": "res://assets/sprites/" + d["rel"], "frame_size": d["frame_size"], "frames": d["frames"], "fps": d["fps"],
             "pivot": d["pivot"], "note": d["notes"]}
        for k in COPY_KEYS:
            if k in d:
                e[k] = d[k]
        S[sid] = dict(sorted(e.items()))
        if not os.path.exists(os.path.join(ROOT, "assets", "sprites", d["rel"])):
            faltam.append(sid)
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n")
    if raw.endswith("\r\n"):
        out += "\r\n"
    if out != raw:
        open(PATH, "wb").write(out.encode("utf-8"))
        print("manifest: 12a aplicada (%d pecas)" % len(reg))
    else:
        print("manifest: 12a ja aplicada")
    if faltam:
        print("ARQUIVO FALTANDO para: " + ", ".join(faltam))


if __name__ == "__main__":
    main()
