# Ficha do personagem = só o que é DELE (corpo, cabeça, cores). Os clipes vêm da biblioteca comum (clipes.json).
#   "herda": "lutador"       começa da ficha do outro e troca só o que estiver escrito aqui
#   "acoes": "luta"          grupo do acoes.json: só os quadros que o jogo usa são renderizados (rápido); o exporta.py faz as folhas
#   "so": ["idle", "jab"]    com "acoes": só estas ações do grupo
#   "clips": ["idle", "jab"] nomes da biblioteca (ou {"idle": {...troca...}}); sem "clips" = a biblioteca inteira
# Cabeças: cabecas.json, exportado do código do jogo por dump_cabecas.gd (nunca editar à mão).
import json, os

PROJ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
DADOS = os.path.join(PROJ, "tools", "art", "boneco3d")
TMP = os.path.abspath(os.environ.get("BONECO_TMP", os.path.join(PROJ, "tmp")))  # mocaps (fora do git) e renders


def le(*p):
    with open(os.path.join(*p), encoding="utf-8") as f:
        return json.load(f)


def junta(a, b):  # troca funda: dicionário entra em dicionário, o resto substitui
    out = dict(a)
    for k, v in b.items():
        out[k] = junta(out[k], v) if isinstance(v, dict) and isinstance(out.get(k), dict) else v
    return out


def carrega(nome):  # nome da ficha ("muralha") ou caminho de um json
    c = le(nome) if nome.endswith(".json") else le(DADOS, "personagens", nome + ".json")
    if "herda" in c:
        c = junta(carrega(c.pop("herda")), {**c, "_resolvida": False})
        c.pop("_resolvida")
    lib = le(DADOS, "clipes.json")
    if "acoes" in c:
        grupo = le(DADOS, "acoes.json")[c["acoes"]]
        c["folhas"] = {a: v for a, v in grupo.items() if a in c.get("so", grupo)}
        quadros = {}
        for v in c["folhas"].values():
            for clip in (v["clip"], v.get("corda")):
                if clip:
                    quadros.setdefault(clip, set()).update(v["src"])
        c["clips"] = {n: {"quadros": sorted(q)} for n, q in quadros.items()}
    q = c.get("clips", list(lib))
    q = {n: {} for n in q} if isinstance(q, list) else q
    c["clips"] = {n: junta(lib.get(n, {}), v) for n, v in q.items()}
    for n, v in c["clips"].items():
        assert "fbx" in v, "clipe '%s' não existe em clipes.json" % n
    return c


if __name__ == "__main__":
    assert junta({"a": {"x": 1, "y": 2}, "b": [1]}, {"a": {"y": 3}, "b": [2]}) == {"a": {"x": 1, "y": 3}, "b": [2]}
    for f in sorted(os.listdir(os.path.join(DADOS, "personagens"))):
        print(f, len(carrega(f[:-5])["clips"]), "clipes")
