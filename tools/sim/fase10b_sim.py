"""Simulacao da Fase 10b (Gato Preto mundial: o chefe CORNELIO, 2 fases na mesma luta). Design: docs/fases/fase10b-design.md.
Valores: data/ronda.json -> nights.world.fighters[2] (night_w3: fase 1 = o Magno "com tudo", fase 2 = o Cornelio).

Roda em cima do fase10a_sim.py (pilha inteira: 9c2 + 8b4 + 9a + 8a1...). So ACRESCENTA (nenhum arquivo antigo e editado):
  1. os 6 lacos da luta (base, arte, shin, contra, cima, clinch) sao recompilados a partir do MESMO fonte que a 8a1 remenda (a linha da
     guarda da 8a1 entra igual) com 2 mudancas que valem SO quando pedidas:
       - VIDA INICIAL do jogador: vida = [vmax0 x _V10[0], vmax1] (padrao 1,0 = identico);
       - SORTEIO QUE CONTINUA: a semente pode ser uma chave negativa registrada em _RNG10 -> o MESMO Random segue da fase 1 para a fase 2
         (o jogo: rodar(cen1, rng) e rodar(cen2, rng) com o mesmo RandomNumberGenerator).
     Conferido na secao 'ident': sem vida inicial e com semente inteira, resultado igual ao da pilha de antes (lutas exatas).
  2. luta2(): fase 1 (Magno) e, se venceu, fase 2 (Cornelio) com a vida que sobrou (+ heal) ou cheia (plano B, modo 'cheia').
     A leitura do Cornelio ('JA VI ISSO') = locks {seu jeito principal: read[seu jeito]} (a do Bento, sem guarda). Plano B escapa (regra 9a).
  3. a escolha do plano B (9a: chance do B > chance da principal nas sementes da previa) e feita com a vida CHEIA (como no jogo: o motor de
     cada fase e escolhido antes da luta).

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10b_sim.py [secao ...]
Secoes:
  ident    os lacos remendados = os de antes (vida 1,0, semente inteira) em lutas exatas das 6 combinacoes
  sonda    sem carreira: o chefe (2 fases) contra o vetor de cada combinacao (Bento x fator: SIM_10B_FAT, padrao 10,20,30,45,60,100),
           melhor tatica, 200 sementes: TOTAL, fase 1, fase 2 (condicional), vida media ao fim da fase 1, desafio, com 0/1/2 pistas;
           modos 'continua' (vida passa) e 'cheia' (plano B honesto: fase 2 com vida cheia)
  planob   o mesmo, com a 2a arte (plano B base_mult e com a LINHAGEM cheia) para as 12 (combinacao, 2a arte)
  ver      o que o jogador VE em toda luta (fase 1: 1o ataque do Magno antes do K.O.; fase 2: 1o golpe do jogador; duracoes) por fator
  honesta  1.000 lutas (sementes novas) x previa de 200: diferenca por combinacao no ponto de calibre
  exportar tests/data/fase10b_casos.json
Alavancas: SIM_10B_FAT, SIM_10B_S1="F,A,R" (Magno da fase 1), SIM_10B_S2="F,A,R" (Cornelio), SIM_10B_READ (valor da leitura em todos os
campos; padrao = data), SIM_10B_HEAL (vida devolvida na virada; padrao = data), SIM_10B_MODOS ("continua,cheia"), SIM_10B_CUT (corte de
agilidade por pista), SIM_10B_SOMA1/SOMA2 (soma em T, mesma forma), SIM_10B_FORMA2, SIM_10B_READT ("*.damage_mult=0.8;shin.spin_ko=0.4"),
SIM_10B_MINLIFE, SIM_10B_PIS, SIM_10B_FATH, SIM_COMBOS, SIM_PROC.
"""
import copy
import inspect
import json
import os
import random
import re
import sys
import textwrap
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10a_sim as a10  # noqa: E402  (a pilha inteira)

f8, r2, b1, f5 = a10.f8, a10.r2, a10.b1, a10.f5
f3, f7, f7b, f7c = f8.f3, f8.f7, f8.f7b, f8.f7c
a9 = sys.modules["fase9a_sim"]
med, pct = a10.med, a10.pct
RAIZ = a10.RAIZ
NCH = 200

W = a10.W
CLUES = W["clues"]
BOSS = next(f for f in W["fighters"] if f["id"] == "night_w3")
TIPO = {("boxing", 1): "fast_hands", ("boxing", 2): "counter_punch", ("bjj", 1): "submission", ("bjj", 2): "top_control",
        ("muay_thai", 1): "shin", ("muay_thai", 2): "thai_clinch"}

# =================================================================== 1. os 6 lacos com vida inicial e sorteio que continua
_V10 = [1.0]
_RNG10 = {}
_LINHA_VIDA = re.compile(r"vida = \[vmax\[0\], vmax\[1\]\]")
_LINHA_RNG = re.compile(r"(random\.Random|RNG)\(semente\)")


def _mk_rng(mod):
    def _rng10(s):
        r = _RNG10.get(s) if isinstance(s, int) and s < 0 else None
        if r is not None:
            return r
        return mod.__dict__.get("RNG", random.Random)(s)
    return _rng10


def _remendar10(mod, fn):
    src = textwrap.dedent(inspect.getsource(fn))
    novo, n = f8._LINHA.subn(lambda m: m.group(0) + (
        "%sif alvo == 1 and t < self.guard_t:\n%s    d *= self.guard_m\n%sif self.blk8 is not None:\n%s    self.blk8(self, locals())\n"
        % ((m.group(1),) * 4)), src)
    assert n == 1, (fn.__name__, "guarda", n)
    novo, n = _LINHA_VIDA.subn("vida = [vmax[0] * _V10[0], vmax[1]]", novo)
    assert n == 1, (fn.__name__, "vida", n)
    novo, n = _LINHA_RNG.subn("_rng10(semente)", novo)
    assert n == 1, (fn.__name__, "rng", n)
    mod.__dict__["_rng10"] = _mk_rng(mod)
    mod.__dict__["_V10"] = _V10
    ns = {}
    exec(compile(novo, "<10b:%s>" % fn.__name__, "exec"), mod.__dict__, ns)
    return ns[fn.__name__]


ANTES = {"f3": f3.Regras.lutar, "7a1": f7b._lutar_arte_velho, "shin": f7b._lutar_shin, "contra": f7c._lutar_contra,
         "cima": f7c._lutar_cima, "clinch": f7c._lutar_clinch}
f3.Regras.lutar = _remendar10(f3, f8.ORIG["f3"])
f7b._lutar_arte_velho = _remendar10(f7, f8.ORIG["7a1"])
f7b._lutar_shin = _remendar10(f7b, f8.ORIG["shin"])
f7c._lutar_contra = _remendar10(f7c, f8.ORIG["contra"])
f7c._lutar_cima = _remendar10(f7c, f8.ORIG["cima"])
f7c._lutar_clinch = _remendar10(f7c, f8.ORIG["clinch"])

_escolhe_ant = a9.escolhe_b


def _escolhe10(R, jog, adv, tatica):
    """A escolha do plano B e feita com a vida cheia (antes da luta), como no jogo."""
    v = _V10[0]
    _V10[0] = 1.0
    try:
        return _escolhe_ant(R, jog, adv, tatica)
    finally:
        _V10[0] = v


a9.escolhe_b = _escolhe10


# =================================================================== 2. o chefe
def _env3(nome, padrao):
    v = os.environ.get(nome)
    return tuple(float(x) for x in v.split(",")) if v else padrao


P1 = BOSS["phase1"]
S1 = _env3("SIM_10B_S1", (P1["strength"], P1["agility"], P1["endurance"]))
S2 = _env3("SIM_10B_S2", (BOSS["strength"], BOSS["agility"], BOSS["endurance"]))
# SIM_10B_SOMA1 / SIM_10B_SOMA2 (em T): mesma forma, outra soma. SIM_10B_FORMA2="F/A/R" (fracoes) troca a forma do Cornelio.
if os.environ.get("SIM_10B_FORMA2"):
    _fo = [float(x) for x in os.environ["SIM_10B_FORMA2"].split("/")]
    S2 = tuple(sum(S2) * x / sum(_fo) for x in _fo)
if os.environ.get("SIM_10B_SOMA1"):
    S1 = tuple(x * float(os.environ["SIM_10B_SOMA1"]) * 1e12 / sum(S1) for x in S1)
if os.environ.get("SIM_10B_SOMA2"):
    S2 = tuple(x * float(os.environ["SIM_10B_SOMA2"]) * 1e12 / sum(S2) for x in S2)
READ_V = os.environ.get("SIM_10B_READ")
HEAL = float(os.environ.get("SIM_10B_HEAL", str(BOSS["between"].get("heal", 0.0))))
CUT = float(os.environ.get("SIM_10B_CUT", str(BOSS.get("clue", {}).get("agility_cut", 0.0))))
MAGNO = next(f for f in W["fighters"] if f["id"] == P1["passive_from"])


def fase1():
    """O Magno 'com tudo': passiva do Magno da 10a, sem pistas (as pistas do chefe sao do coelho)."""
    f = {"id": "night_w3_p1", "strength": S1[0], "agility": S1[1], "endurance": S1[2], "passive": copy.deepcopy(MAGNO["passive"]),
         "challenge": BOSS["challenge"]}
    f8.PAS[(f["strength"], f["agility"], f["endurance"])] = f["passive"]
    return f


def leitura(tipo):
    rd = copy.deepcopy(BOSS["passive"]["read"])
    if READ_V is not None:
        for t in rd:
            for c in rd[t]:
                rd[t][c] = float(READ_V)
    if os.environ.get("SIM_10B_READT"):      # ex.: "*.damage_mult=0.8;shin.spin_ko=0.4" (* = os 6 jeitos)
        for item in os.environ["SIM_10B_READT"].split(";"):
            k, v = item.split("=")
            t, c = k.split(".")
            for tt in (rd if t == "*" else [t]):
                rd[tt][c] = float(v)
    pv = {"id": BOSS["passive"]["id"]}
    if tipo and tipo in rd:
        pv["locks"] = {tipo: rd[tipo]}
    return pv


def fase2(tipo, n):
    """O Cornelio com n pistas, lendo o jeito 'tipo'. Pista: cada campo da leitura + lock_add (teto 1) e agilidade x (1 - CUT x n)."""
    pv = leitura(tipo)
    for t, campos in pv.get("locks", {}).items():
        for c, v in list(campos.items()):
            campos[c] = min(1.0, v + n * CLUES["lock_add"])
    ag = S2[1] * (1.0 - CUT * n)
    f = {"id": "night_w3", "strength": S2[0] + n * 1e-3 + (0.5 if tipo else 0) + hash(tipo) % 97 * 1e-6, "agility": ag,
         "endurance": S2[2], "passive": pv, "challenge": BOSS["challenge"], "pistas": n}
    f8.PAS[(f["strength"], f["agility"], f["endurance"])] = pv
    return f


def luta2(R, jog, f1, f2, tat, semente, modo="continua", registro=False):
    """A luta inteira: 1 semente. Devolve {win, fase (em que acabou), v1 (vida ao fim da fase 1), pct_final, r1, r2}."""
    key = -1 - semente
    _RNG10[key] = random.Random(semente)
    try:
        r1 = R.lutar(jog, r2.adv_de(f1), tat, key, registro)
        if not r1["win"]:
            return {"win": False, "fase": 1, "v1": 0.0, "pct": 0.0, "r1": r1, "r2": None}
        v1 = r1["pct"][0]
        _V10[0] = min(1.0, v1 + HEAL) if modo == "continua" else 1.0
        rr = R.lutar(jog, r2.adv_de(f2), tat, key, registro)
        return {"win": bool(rr["win"]), "fase": 2, "v1": v1, "pct": rr["pct"][0] if rr["win"] else 0.0, "r1": r1, "r2": rr}
    finally:
        _V10[0] = 1.0
        _RNG10.pop(key, None)


def previa(R, jog, f1, f2, modo, n=NCH):
    """Por tatica: total, fase 1, fase 2 condicional, vida media ao fim da fase 1 (vencidas), desafio (vida final >= min_life)."""
    ml = float(os.environ.get("SIM_10B_MINLIFE", BOSS["challenge"]["min_life"]))
    out = {}
    for t in R.tac_ids:
        w1 = w = d = 0
        vs = []
        for s in range(1, n + 1):
            x = luta2(R, jog, f1, f2, t, s, modo)
            if x["fase"] == 2:
                w1 += 1
                vs.append(x["v1"])
            if x["win"]:
                w += 1
                if modo == "continua":
                    d += x["pct"] >= ml - 1e-9
                else:   # plano B honesto: vida perdida somada nas 2 fases <= 1 - min_life
                    d += (1 - x["v1"]) + (1 - x["pct"]) <= (1 - ml) + 1e-9
        out[t] = {"tot": w / n, "f1": w1 / n, "f2": (w / w1) if w1 else 0.0, "v1": (sum(vs) / len(vs)) if vs else 0.0, "ch": d / n}
    bt = max(R.tac_ids, key=lambda t: (out[t]["tot"], out[t]["ch"]))
    return bt, out


# =================================================================== sonda
V = None


def _vetores():
    global V
    if V is None:
        with open(os.path.join(AQUI, "fase9b_vetores.json"), encoding="utf-8") as fh:
            V = json.load(fh)
    return V


def _init(arte="boxing", k=1):
    b1._init_w(arte, k, True)
    r2.RL = f5.DADOS[0].c["round_length"]


def _sonda_um(args):
    a, k, fat, modo, npis, arte2, mult = args
    _init()
    R = f8.regras(a, k)
    a9.B["pas"] = a9.passiva_b(arte2, mult) if arte2 else None
    a9._SEL.clear()
    jog = tuple(x * fat for x in _vetores()["%s|%d|opp_mun_champ" % (a, k)][:3])
    f1, f2 = fase1(), fase2(TIPO[(a, k)], npis)
    bt, out = previa(R, jog, f1, f2, modo)
    pdm = max((o["ch"] for o in out.values() if o["tot"] >= 0.3), default=0.0)
    return args, bt, out[bt], pdm, sum(jog)


def _fats():
    return [float(x) for x in os.environ.get("SIM_10B_FAT", "10,20,30,45,60,100").split(",")]


def _modos():
    return os.environ.get("SIM_10B_MODOS", "continua,cheia").split(",")


def sec_sonda():
    fats, modos = _fats(), _modos()
    pis = [int(x) for x in os.environ.get("SIM_10B_PIS", "0,1,2").split(",")]
    tarefas = [(a, k, fat, modo, n, "", 0.0) for modo in modos for n in pis for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_sonda_um, tarefas, chunksize=1)
    R = {r[0]: r for r in res}
    print("\n## Chefe (2 fases) sem plano B. Fase 1 Magno %s (soma %.3gT); fase 2 Cornelio %s (soma %.3gT); leitura %s; heal %.2f; corte/pista %.2f"
          % ("/".join("%.3gT" % (x / 1e12) for x in S1), sum(S1) / 1e12, "/".join("%.3gT" % (x / 1e12) for x in S2), sum(S2) / 1e12,
             READ_V or "data", HEAL, CUT))
    for modo in modos:
        for n in pis:
            print("\n### modo %s, %d pistas: celula = TOTAL (fase 1 / fase 2 | vida ao fim da fase 1 | desafio)" % (modo, n))
            print("| combinacao | " + " | ".join("Bento x%g" % f for f in fats) + " |")
            print("|---|" + "---|" * len(fats))
            tots = {f: [] for f in fats}
            for (a, k) in f8.COMBOS:
                cel = []
                for fat in fats:
                    _, bt, o, pdm, soma = R[(a, k, fat, modo, n, "", 0.0)]
                    tots[fat].append(o["tot"])
                    cel.append("**%.0f%%** (%.0f/%.0f | %.0f%% | %.0f%%)" % (100 * o["tot"], 100 * o["f1"], 100 * o["f2"], 100 * o["v1"], 100 * o["ch"]))
                print("| %s %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], " | ".join(cel)), flush=True)
            print("| **mediana** | " + " | ".join("**%.0f%%** (%.0f-%.0f)" % (100 * med(tots[f]), 100 * min(tots[f]), 100 * max(tots[f])) for f in fats) + " |")
    somas = {f: med([R[(a, k, f, modos[0], pis[0], "", 0.0)][4] for (a, k) in f8.COMBOS]) for f in fats}
    print("\nSoma do jogador (mediana das 6): " + ", ".join("x%g = %.3gT" % (f, somas[f] / 1e12) for f in fats))


def sec_planob():
    fats = [float(x) for x in os.environ.get("SIM_10B_FAT", "30").split(",")]
    modo = _modos()[0]
    mults = [a9.PB["base_mult"], a9.PB["max_mult"]]
    tarefas = []
    for (a, k) in f8.COMBOS:
        for arte2 in ("boxing", "bjj", "muay_thai"):
            if arte2 == a:
                continue
            for m in mults:
                for fat in fats:
                    tarefas.append((a, k, fat, modo, 0, arte2, m))
    with Pool(f8._proc()) as pool:
        res = pool.map(_sonda_um, tarefas, chunksize=1)
    print("\n## Plano B contra o chefe (modo %s, 0 pistas): TOTAL (fase 1 / fase 2), por mult do plano B" % modo)
    print("| combinacao | 2a arte | " + " | ".join("x%g mult %.1f" % (f, m) for f in fats for m in mults) + " |")
    print("|---|---|" + "---|" * (len(fats) * len(mults)))
    D = {r[0]: r for r in res}
    for (a, k) in f8.COMBOS:
        for arte2 in ("boxing", "bjj", "muay_thai"):
            if arte2 == a:
                continue
            cel = []
            for fat in fats:
                for m in mults:
                    o = D[(a, k, fat, modo, 0, arte2, m)][2]
                    cel.append("%.0f%% (%.0f/%.0f)" % (100 * o["tot"], 100 * o["f1"], 100 * o["f2"]))
            print("| %s %s | %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], f8.NOME[arte2], " | ".join(cel)), flush=True)


# =================================================================== o que o jogador ve
def _ver_um(args):
    a, k, fat = args
    _init()
    R = f8.regras(a, k)
    a9.B["pas"] = None
    jog = tuple(x * fat for x in _vetores()["%s|%d|opp_mun_champ" % (a, k)][:3])
    f1, f2 = fase1(), fase2(TIPO[(a, k)], 0)
    bt, out = previa(R, jog, f1, f2, "continua")
    d1, d2, atq1, g2, blk = [], [], 0, 0, 0
    n2 = 0
    for s in range(1, NCH + 1):
        x = luta2(R, jog, f1, f2, bt, s, "continua", registro=True)
        r1 = x["r1"]
        d1.append(r1["t_ko"] if r1["ko"] else r1["t"])
        atq1 += 1 if any(e["who"] == 1 for e in r1["ev"]) else 0
        if x["r2"] is not None:
            n2 += 1
            rr = x["r2"]
            d2.append(rr["t_ko"] if rr["ko"] else rr["t"])
            g2 += 1 if any(e["who"] == 0 for e in rr["ev"]) else 0
    return args, out[bt]["tot"], med(d1), atq1 / NCH, (med(d2) if d2 else 0), (g2 / n2 if n2 else 0), n2 / NCH


def sec_ver():
    fats = _fats()
    tarefas = [(a, k, fat) for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_ver_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## O que se ve (melhor tatica, 200 sementes, vida continua): celula = total | duracao fase 1 (med, s) | % com 1o ataque do Magno"
          " | duracao fase 2 (med, s) | % das fases 2 com golpe do jogador | % que chega a fase 2")
    print("| combinacao | " + " | ".join("x%g" % f for f in fats) + " |")
    print("|---|" + "---|" * len(fats))
    for (a, k) in f8.COMBOS:
        cel = []
        for fat in fats:
            _, tot, d1, at, d2, g2, n2 = D[(a, k, fat)]
            cel.append("%.0f%% | %.1f | %.0f%% | %.1f | %.0f%% | %.0f%%" % (100 * tot, d1, 100 * at, d2, 100 * g2, 100 * n2))
        print("| %s %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], " | ".join(cel)), flush=True)


# =================================================================== identidade e honestidade
def sec_ident():
    _init()
    rng = random.Random(9)
    dif = 0
    n = 0
    for (a, k) in [(None, 0)] + list(f8.COMBOS):
        R = f8.regras(a, k)
        for _ in range(40):
            jog = tuple(rng.uniform(0.5, 2.0) * 1e12 for _ in range(3))
            f = fase2(TIPO.get((a, k), ""), rng.randrange(3)) if rng.random() < 0.5 else fase1()
            t = rng.choice(R.tac_ids)
            s = rng.randrange(1, 10 ** 6)
            nova = R.lutar(jog, r2.adv_de(f), t, s)
            # a de antes: os lacos da 8a1
            sv = (f3.Regras.lutar, f7b._lutar_arte_velho, f7b._lutar_shin, f7c._lutar_contra, f7c._lutar_cima, f7c._lutar_clinch)
            (f3.Regras.lutar, f7b._lutar_arte_velho, f7b._lutar_shin, f7c._lutar_contra, f7c._lutar_cima, f7c._lutar_clinch) = (
                ANTES["f3"], ANTES["7a1"], ANTES["shin"], ANTES["contra"], ANTES["cima"], ANTES["clinch"])
            try:
                velha = R.lutar(jog, r2.adv_de(f), t, s)
            finally:
                (f3.Regras.lutar, f7b._lutar_arte_velho, f7b._lutar_shin, f7c._lutar_contra, f7c._lutar_cima, f7c._lutar_clinch) = sv
            n += 1
            if (nova["win"], nova["ko"], nova["t_ko"], tuple(nova["pct"])) != (velha["win"], velha["ko"], velha["t_ko"], tuple(velha["pct"])):
                dif += 1
    print("ident: %d lutas exatas, %d diferentes (tem que ser 0)" % (n, dif))
    # sorteio que continua: a fase 2 com chave = a fase 2 com o Random que a fase 1 deixou
    R = f8.regras("boxing", 1)
    jog = (2e12, 2e12, 2e12)
    f1, f2 = fase1(), fase2("fast_hands", 0)
    x = luta2(R, jog, f1, f2, R.tac_ids[0], 5)
    print("luta2 semente 5: fase %d, win %s, vida ao fim da fase 1 %.3f, vida final %.3f" % (x["fase"], x["win"], x["v1"], x["pct"]))


def _honesta_um(args):
    a, k, fat, modo = args
    _init()
    R = f8.regras(a, k)
    a9.B["pas"] = None
    jog = tuple(x * fat for x in _vetores()["%s|%d|opp_mun_champ" % (a, k)][:3])
    f1, f2 = fase1(), fase2(TIPO[(a, k)], 0)
    bt, out = previa(R, jog, f1, f2, modo)
    w = sum(luta2(R, jog, f1, f2, bt, 500000 + s, modo)["win"] for s in range(1000))
    return args, out[bt]["tot"], w / 1000.0


def sec_honesta():
    fat = float(os.environ.get("SIM_10B_FATH", "30"))
    tarefas = [(a, k, fat, m) for (a, k) in f8.COMBOS for m in _modos()]
    with Pool(f8._proc()) as pool:
        res = pool.map(_honesta_um, tarefas, chunksize=1)
    print("\n## Previa honesta (Bento x%g): previa 200 sementes x real 1.000 lutas" % fat)
    print("| combinacao | modo | previa | real | diferenca |")
    print("|---|---|---|---|---|")
    for (a, k, f, m), p, r in res:
        print("| %s %s | %s | %.0f%% | %.1f%% | %+.1f |" % (f8.NOME[a], f8.NOME_P[(a, k)], m, 100 * p, 100 * r, 100 * (r - p)))


# =================================================================== exportar
def sec_exportar():
    """tests/data/fase10b_casos.json: a luta inteira (2 fases) contra o chefe, sem arte + 6 combinacoes, 0/1/2 pistas, 3 tamanhos (m 1; 1,1; 1,25),
    todas as taticas: a previa de 200 sementes (total, fase 1) nos 2 modos. As sementes do Python nao sao as do Godot: o teste compara a
    chance (estatistica), como o da 10a. Mais: os atributos e a passiva de cada fase (exatos)."""
    _init()
    casos = []
    soma2 = sum(S2)
    for (a, k) in [(None, 0)] + list(f8.COMBOS):
        R = f8.regras(a, k) if a else f8.regras(None, 0)
        tipo = TIPO.get((a, k), "")
        for npis in range(CLUES["max"] + 1):
            f1, f2 = fase1(), fase2(tipo, npis)
            for m in (1.0, 1.1, 1.25):
                jog = (0.35 * soma2 * m, 0.3 * soma2 * m, 0.35 * soma2 * m)
                for modo in ("continua", "cheia"):
                    _, out = previa(R, jog, f1, f2, modo)
                    for t in R.tac_ids:
                        casos.append({"art": a or "", "passive": k, "type": tipo, "clues": npis, "player": list(jog), "tactic": t,
                                      "mode": modo,
                                      "phase1_opp": [S1[0], S1[1], S1[2]], "phase1_passive": f1["passive"],
                                      "phase2_opp": [S2[0], S2[1] * (1.0 - CUT * npis), S2[2]], "phase2_passive": f2["passive"],
                                      "chance_200": out[t]["tot"], "phase1_200": out[t]["f1"], "challenge_200": out[t]["ch"]})
    p = os.path.join(RAIZ, "tests", "data", "fase10b_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump({"_doc": "Fase 10b (docs/fases/fase10b-design.md). Gerado por tools/sim/fase10b_sim.py exportar a partir de data/ronda.json -> "
                           "nights.world.fighters[2] (night_w3). A luta inteira = fase 1 (Magno com tudo) + fase 2 (Cornelio) com 1 semente "
                           "(o mesmo RandomNumberGenerator segue). mode 'continua' = a vida do jogador passa da fase 1 para a 2 (+ heal); "
                           "'cheia' = plano B (fase 2 com vida cheia). chance_200 = vitoria nas 2 fases, sementes 1..200; phase1_200 = "
                           "vitoria na fase 1; challenge_200 = vitoria com vida final >= min_life (continua) ou vida perdida somada <= "
                           "1 - min_life (cheia). phase2_opp ja tem o corte de agilidade das pistas; phase2_passive ja e a leitura resolvida "
                           "para o jeito (type) com lock_add das pistas. Jogador = (0,35; 0,3; 0,35) x soma do Cornelio x m (m = 1; 1,1; 1,25).",
                   "heal": HEAL, "min_life": BOSS["challenge"]["min_life"], "clues": CLUES, "casos": casos}, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d casos)" % (p, len(casos)))


def main():
    secs = sys.argv[1:] or ["ident", "sonda"]
    for s in secs:
        {"ident": sec_ident, "sonda": sec_sonda, "planob": sec_planob, "ver": sec_ver, "honesta": sec_honesta,
         "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
