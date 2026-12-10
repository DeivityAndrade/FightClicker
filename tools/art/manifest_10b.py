# Fase 10b (UI/UX): registra no manifest a arte do CHEFE CORNELIO (2 fases): o Cornelio, o Magno dourado, o momento (transform), as cartas, o
# lencol do vulto, a lona subindo, a arena da fase 2, a Lua Torta, a lua real, o trofeu, as paginas do album, o estilo e o marco do menu.
#   python -I tools/art/manifest_10b.py
# Le tools/art/fase10b_viloes.json (Artista de Personagens) e tools/art/fase10b_pecas.json (Diretor de Arte); so acrescenta/atualiza as chaves
# desta fase. Mantem o formato (tab, CRLF, UTF-8). Rodar de novo nao muda nada.
import json
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
PATH = os.path.join(ROOT, "assets", "sprites", "manifest.json")
META_VILOES = os.path.join(ROOT, "tools", "art", "fase10b_viloes.json")
META_PECAS = os.path.join(ROOT, "tools", "art", "fase10b_pecas.json")
RES = "res://assets/sprites/"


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
    S, B = m["sprites"], m["by_data_id"]
    # 1) viloes: folhas (Cornelio, Magno dourado, retratos, lencol do vulto) e o mapa de acoes dos 2 lutadores
    v = json.load(open(META_VILOES, encoding="utf-8"))
    for sid, d in v["sprites"].items():
        S[sid] = dict(sorted(inteiro(d).items()))
    for did, d in v["by_data_id"].items():
        B[did] = inteiro(d)
    # 2) pecas do Diretor de Arte (lona, arena da fase 2, Lua Torta, lua real, cartas, trofeus, album, estilo, marco do menu)
    p = json.load(open(META_PECAS, encoding="utf-8"))
    p.pop("_layout", None)
    for sid, d in p.items():
        if d.get("reuse"):
            continue
        e = {k: inteiro(x) for k, x in d.items() if k not in ("rel", "replaces")}
        e["file"] = RES + d["rel"]
        S[sid] = dict(sorted(e.items()))
    # 3) a chave de 3 degraus ganha o retrato do 3o degrau (o Cornelio)
    passos = B.get("chave_mundial", {}).get("bracket", {}) and B["chave_mundial"].get("steps", [])
    if passos and len(passos) >= 3:
        passos[2] = {"portrait": "portrait_night_w3", "portrait_silhouette": "portrait_night_w3_silhouette"}
    out = json.dumps(m, indent="\t", ensure_ascii=False).replace("\n", "\r\n") + "\r\n"
    if out == raw:
        print("manifest: 10b ja aplicada")
        return
    open(PATH, "wb").write(out.encode("utf-8"))
    print("manifest: 10b aplicada (%d folhas dos viloes, %d pecas)" % (len(v["sprites"]), len(p)))


if __name__ == "__main__":
    main()
