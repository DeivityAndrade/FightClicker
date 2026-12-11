"""Simulacao da Fase 10c1 (Gato Preto: o capitulo final, o CAPITAO NAUFRAGIO). Design: docs/fases/fase10c1-design.md.
Valores: data/ronda.json -> nights.world.final (fighter night_final; passiva adv_mare_cheia, bloco tide).

Roda em cima do fase10b_sim.py (pilha inteira: 10a + 9c2 + 8b4 + 9a + 8a1...). So ACRESCENTA (nenhum arquivo antigo e editado):
  1. os 6 lacos da luta (base, arte, shin, contra, cima, clinch) sao recompilados a partir do MESMO fonte que a 8a1 remenda, com as 3
     mudancas da 10b (guarda 8a1, vida inicial, sorteio que continua) e mais A MARE (vale SO contra quem tem passive.tide):
       - CONTA: comeca em tide.start; cada ataque NORMAL dele (nao o contragolpe) soma 1, no mesmo ponto em que attacks[quem] += 1
         (antes da esquiva);
       - ONDA: o ataque em que a conta fica multipla de every (start 1, every 3: o 2o, o 5o, o 8o...). A sua esquiva contra ela sai
         x wave_dodge_mult (teto dodge_cap); se acerta, o dano sai x wave_mult, na linha da guarda (depois do spread);
       - MARE BAIXA: da ONDA (acertando ou nao) ate t_onda + low_s, todo golpe SEU que acerta nele sai x low_mult.
       - Os 3 numeros: tide x types[seu jeito] (+ clue.steps das pistas; pisos) e, na luta, x tactics[sua tatica].
     Nenhum sorteio novo: o rng gasta igual. Sem tide: identico (secao 'ident').
  2. desafio no_wave: vencer sem nenhuma ONDA acertar (esquivadas ou ele caiu antes).
  3. pistas: cada pista soma clue.steps[i] (pista 1: wave_mult; pista 2: low_s). Previa honesta (o adversario ja vem afrouxado).
  4. ponto de calibre: vetor do Bento x50 (~84T, ~p86 das noites do templo; a corrida da chave da 10a: p85 73T, p90 132T).

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10c1_sim.py [secao ...]
Secoes:
  ident    sem tide = os lacos da 10b (lutas exatas); com tide e mult 1 = sem tide (a conta nao mexe no sorteio)
  sonda    o Naufragio contra o vetor de cada combinacao (Bento x fator: SIM_10C_FAT), 500 sementes: por tatica (vitoria / desafio),
           melhor - pior tatica, com 0/1/2 pistas (SIM_10C_PIS)
  ver      o que se ve (melhor tatica): duracao, % de lutas com o 1o ataque dele (MARE SOBE!), com ONDA, ONDAS por luta, % K.O. antes
  planob   com 2a arte (nao deve mudar nada: ele nao trava)
  honesta  previa de 500 x real de 1.000 lutas (sementes novas) no ponto de calibre
  exportar tests/data/fase10c1_casos.json
Alavancas: SIM_10C_FAT (fatores do vetor do Bento), SIM_10C_FATH (calibre da honesta), SIM_10C_S="F,A,R" (em T), SIM_10C_SOMA (soma em T,
mesma forma), SIM_10C_TIDE (json que sobrepoe o bloco tide), SIM_10C_TYPES (json no lugar de tide.types), SIM_10C_STEPS
(json no lugar de clue.steps), SIM_10C_PIS, SIM_10C_N (sementes da previa, padrao 500), SIM_COMBOS, SIM_PROC.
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
import fase10b_sim as b10  # noqa: E402  (a pilha inteira, com vida inicial e sorteio que continua)

f8, r2, b1, f5, a9 = b10.f8, b10.r2, b10.b1, b10.f5, b10.a9
f3, f7, f7b, f7c = b10.f3, b10.f7, b10.f7b, b10.f7c
med, pct = b10.med, b10.pct
RAIZ = b10.RAIZ
W = b10.W
CLUES = W["clues"]
FIN = W["final"]
NF = FIN["fighter"]
NPREV = int(os.environ.get("SIM_10C_N", "500"))
TIPO = b10.TIPO

# =================================================================== 1. A MARE nos 6 lacos
_MARE = {}          # (F, A, R) -> tide resolvido (pistas aplicadas)
_NADA = {}
_MH = [0, 0, 0]     # [ondas que acertaram, ondas jogadas, ataques dele] da ultima luta (1 processo = 1 luta por vez)
_LV = re.compile(r"^(\s*)vida = \[vmax\[0\] \* _V10\[0\], vmax\[1\]\]\n", re.M)
_LATQ = re.compile(r"^(\s*)cont\[\"atq\"\]\[quem\] \+= 1\n", re.M)
_LGUARDA = re.compile(r"^(\s*)if alvo == 1 and t < self\.guard_t:\n", re.M)


def _remendar10c(mod, fn):
    src = textwrap.dedent(inspect.getsource(fn))
    novo, n = f8._LINHA.subn(lambda m: m.group(0) + (
        "%sif alvo == 1 and t < self.guard_t:\n%s    d *= self.guard_m\n%sif self.blk8 is not None:\n%s    self.blk8(self, locals())\n"
        % ((m.group(1),) * 4)), src)
    assert n == 1, (fn.__name__, "guarda", n)
    novo, n = b10._LINHA_VIDA.subn("vida = [vmax[0] * _V10[0], vmax[1]]", novo)
    assert n == 1, (fn.__name__, "vida", n)
    novo, n = b10._LINHA_RNG.subn("_rng10(semente)", novo)
    assert n == 1, (fn.__name__, "rng", n)
    # A MARE: estado da luta
    novo, n = _LV.subn(lambda m: m.group(0) + "".join(m.group(1) + x + "\n" for x in (
        "_mc = _MARE.get(tuple(adv)[:3])",
        "_mt = _mc['tactics'].get(tatica, _NADA) if _mc is not None else _NADA",
        "_mn = _mc.get('start', 0) if _mc is not None else 0", "_mb = -1.0", "_mw = False", "_MH[0] = 0", "_MH[1] = 0", "_MH[2] = 0")), novo)
    assert n == 1, (fn.__name__, "mare-ini", n)
    # A MARE: conta o ataque dele; a ONDA (esquiva sua x wave_dodge_mult) e a mare baixa comecam aqui
    novo, n = _LATQ.subn(lambda m: m.group(0) + "".join(m.group(1) + x + "\n" for x in (
        "_mw = False",
        "if _mc is not None and quem == 1 and not eh_contra:",
        "    _mn += 1",
        "    _MH[2] += 1",
        "    if _mn % _mc['every'] == 0:",
        "        _mw = True",
        "        _MH[1] += 1",
        "        _mb = t + _mc['low_s']",
        "        esq = min(c['dodge_cap'], esq * _mc.get('wave_dodge_mult', 1.0) * _mt.get('wave_dodge_mult', 1.0))")), novo)
    assert n == 1, (fn.__name__, "mare-atq", n)
    # A MARE: dano (na linha da guarda, antes dela)
    novo, n = _LGUARDA.subn(lambda m: "".join(m.group(1) + x + "\n" for x in (
        "if _mw and alvo == 0:",
        "    d *= _mc['wave_mult'] * _mt.get('wave_mult', 1.0)",
        "    _MH[0] += 1",
        "elif _mc is not None and alvo == 1 and t <= _mb:",
        "    d *= _mc['low_mult'] * _mt.get('low_mult', 1.0)")) + m.group(0), novo, count=1)
    assert n == 1, (fn.__name__, "mare-dano", n)
    if "c = self.c" not in novo and "c = " not in novo.split("while")[0]:
        raise AssertionError((fn.__name__, "sem c"))
    mod.__dict__["_rng10"] = b10._mk_rng(mod)
    mod.__dict__["_V10"] = b10._V10
    mod.__dict__["_MARE"] = _MARE
    mod.__dict__["_NADA"] = _NADA
    mod.__dict__["_MH"] = _MH
    ns = {}
    exec(compile(novo, "<10c1:%s>" % fn.__name__, "exec"), mod.__dict__, ns)
    return ns[fn.__name__]


ANTES = {"f3": f3.Regras.lutar, "7a1": f7b._lutar_arte_velho, "shin": f7b._lutar_shin, "contra": f7c._lutar_contra,
         "cima": f7c._lutar_cima, "clinch": f7c._lutar_clinch}
f3.Regras.lutar = _remendar10c(f3, f8.ORIG["f3"])
f7b._lutar_arte_velho = _remendar10c(f7, f8.ORIG["7a1"])
f7b._lutar_shin = _remendar10c(f7b, f8.ORIG["shin"])
f7c._lutar_contra = _remendar10c(f7c, f8.ORIG["contra"])
f7c._lutar_cima = _remendar10c(f7c, f8.ORIG["cima"])
f7c._lutar_clinch = _remendar10c(f7c, f8.ORIG["clinch"])


# =================================================================== 2. o Naufragio
def _tide_base():
    t = copy.deepcopy(NF["passive"]["tide"])
    if os.environ.get("SIM_10C_TIDE"):
        t.update(json.loads(os.environ["SIM_10C_TIDE"]))
    t.pop("_doc", None)
    return t


def _stats():
    s = (NF["strength"], NF["agility"], NF["endurance"])
    if os.environ.get("SIM_10C_S"):
        s = tuple(float(x) * 1e12 for x in os.environ["SIM_10C_S"].split(","))
    if os.environ.get("SIM_10C_SOMA"):
        s = tuple(x * float(os.environ["SIM_10C_SOMA"]) * 1e12 / sum(s) for x in s)
    return s


S = _stats()
STEPS = json.loads(os.environ["SIM_10C_STEPS"]) if os.environ.get("SIM_10C_STEPS") else NF["clue"]["steps"]


TYPES = json.loads(os.environ["SIM_10C_TYPES"]) if os.environ.get("SIM_10C_TYPES") else None


def tide_com_pistas(n, tipo=""):
    """O bloco tide RESOLVIDO para o jeito do jogador e n pistas (o que o preparar() do motor faz):
    1) wave_mult e low_mult x types[tipo] (sem arte / tipo sem entrada: x1); 2) + clue.steps[0..n-1] (campo a campo);
    3) pisos: wave_mult >= 1, low_s >= 0. As taticas ficam em 'tactics' (multiplicam na luta)."""
    t = _tide_base()
    ty = TYPES if TYPES is not None else t.get("types", {})
    t.pop("types", None)
    for k, v in ty.get(tipo, {}).items():
        t[k] = t[k] * v
    for i in range(min(n, len(STEPS))):
        for k, v in STEPS[i].items():
            t[k] = t[k] + v
    t["wave_mult"] = max(1.0, t["wave_mult"])
    t["low_s"] = max(0.0, t["low_s"])
    return t


def naufragio(n=0, tipo="", escala=1.0):
    """O lutador com n pistas, contra o jeito 'tipo'. Atributos com desvio minimo (chave unica do f8.PAS / _MARE)."""
    f = {"id": "night_final", "strength": S[0] * escala + n * 1e-3 + (0.5 if tipo else 0) + hash(tipo) % 97 * 1e-6,
         "agility": S[1] * escala, "endurance": S[2] * escala,
         "passive": {"id": NF["passive"]["id"]}, "challenge": NF["challenge"], "pistas": n}
    k = (f["strength"], f["agility"], f["endurance"])
    f8.PAS[k] = f["passive"]          # sem locks e sem guarda: plano B nunca entra (usa_b), nada da 8a1 muda
    _MARE[k] = tide_com_pistas(n, tipo)
    return f


def luta(R, jog, f, tat, semente, registro=False):
    r = R.lutar(jog, r2.adv_de(f), tat, semente, registro)
    r["ondas_pegas"], r["ondas"], r["atq_dele"] = _MH[0], _MH[1], _MH[2]
    return r


def previa(R, jog, f, n=None):
    """Por tatica: vitoria, desafio (vitoria sem ONDA acertar). Mesmas sementes 1..n (a previa do jogo)."""
    n = n or NPREV
    out = {}
    for t in R.tac_ids:
        w = d = 0
        for s in range(1, n + 1):
            r = luta(R, jog, f, t, s)
            if r["win"]:
                w += 1
                d += r["ondas_pegas"] == 0
        out[t] = {"win": w / n, "ch": d / n}
    bt = max(R.tac_ids, key=lambda t: (out[t]["win"], out[t]["ch"]))
    return bt, out


# =================================================================== sonda
def _vet(a, k, fat):
    return tuple(x * fat for x in b10._vetores()["%s|%d|opp_mun_champ" % (a, k)][:3])


def _fats(env="SIM_10C_FAT", padrao="40,50,60,70,80"):
    return [float(x) for x in os.environ.get(env, padrao).split(",")]


def _sonda_um(args):
    a, k, fat, npis, arte2, mult = args
    b10._init()
    R = f8.regras(a, k)
    a9.B["pas"] = a9.passiva_b(arte2, mult) if arte2 else None
    a9._SEL.clear()
    jog = _vet(a, k, fat)
    f = naufragio(npis, TIPO.get((a, k), ""))
    bt, out = previa(R, jog, f)
    return args, bt, out, sum(jog)


TN = {"aggressive": "AGR", "defensive": "DEF", "counter": "CON"}


def sec_sonda():
    fats = _fats()
    pis = [int(x) for x in os.environ.get("SIM_10C_PIS", "0").split(",")]
    tarefas = [(a, k, fat, n, "", 0.0) for n in pis for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_sonda_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    tb = _tide_base()
    print("\n## Naufragio %s (soma %.3gT); tide %s; %d sementes" % ("/".join("%.3gT" % (x / 1e12) for x in S), sum(S) / 1e12,
                                                                     json.dumps(tb), NPREV))
    for n in pis:
        print("\n### %d pistas: celula = melhor tatica **vitoria** (AGR/DEF/CON) | desafio (a maior entre as 3 taticas) | melhor - pior" % n)
        print("| combinacao | " + " | ".join("Bento x%g" % f for f in fats) + " |")
        print("|---|" + "---|" * len(fats))
        tots = {f: [] for f in fats}
        gaps = {f: [] for f in fats}
        for (a, k) in f8.COMBOS:
            cel = []
            for fat in fats:
                _, bt, out, soma = D[(a, k, fat, n, "", 0.0)]
                ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
                tots[fat].append(out[bt]["win"])
                gaps[fat].append(max(ws) - min(ws))
                chm = max(out[t]["ch"] for t in out)
                cel.append("**%.0f%%** %s (%s) | %.0f%% | %.0f" % (100 * out[bt]["win"], TN[bt], "/".join("%.0f" % (100 * w) for w in ws),
                                                               100 * chm, 100 * (max(ws) - min(ws))))
            print("| %s %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], " | ".join(cel)), flush=True)
        print("| **mediana (faixa)** | " + " | ".join("**%.0f%%** (%.0f-%.0f); gap min %.0f" % (
            100 * med(tots[f]), 100 * min(tots[f]), 100 * max(tots[f]), 100 * min(gaps[f])) for f in fats) + " |")
    somas = {f: med([D[(a, k, f, pis[0], "", 0.0)][3] for (a, k) in f8.COMBOS]) for f in fats}
    print("\nSoma do jogador (mediana das 6): " + ", ".join("x%g = %.3gT" % (f, somas[f] / 1e12) for f in fats))


def sec_planob():
    fats = _fats(padrao="60")
    mults = [a9.PB["base_mult"], a9.PB["max_mult"]]
    tarefas = [(a, k, fat, 0, a2, m) for (a, k) in f8.COMBOS for a2 in ("boxing", "bjj", "muay_thai") if a2 != a for m in mults
               for fat in fats]
    tarefas += [(a, k, fat, 0, "", 0.0) for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_sonda_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    dif = 0
    for (a, k, fat, n, a2, m), bt, out, _ in res:
        if a2:
            sem = D[(a, k, fat, 0, "", 0.0)][2]
            dif += sum(1 for t in out if abs(out[t]["win"] - sem[t]["win"]) > 1e-12)
    print("\n## Plano B contra o Naufragio: %d casos x 3 taticas, %d diferentes de sem 2a arte (tem que ser 0: ele nao trava)" % (
        sum(1 for r in res if r[0][4]), dif))


# =================================================================== o que se ve
def _ver_um(args):
    a, k, fat = args
    b10._init()
    R = f8.regras(a, k)
    a9.B["pas"] = None
    jog = _vet(a, k, fat)
    f = naufragio(0, TIPO.get((a, k), ""))
    bt, out = previa(R, jog, f)
    dur, atq, onda, nondas, pegas, ko = [], 0, 0, [], [], 0
    for s in range(1, NPREV + 1):
        r = luta(R, jog, f, bt, s, registro=True)
        dur.append(r["t_ko"] if r["ko"] else r["t"])
        atq += r["atq_dele"] > 0
        onda += r["ondas"] > 0
        nondas.append(r["ondas"])
        pegas.append(r["ondas_pegas"])
        ko += bool(r["ko"]) and r["win"]
    return args, bt, out[bt]["win"], med(dur), pct(dur, .9), atq / NPREV, onda / NPREV, med(nondas), sum(pegas) / NPREV, ko / NPREV


def sec_ver():
    fats = _fats(padrao="40,60,80,120,200")
    tarefas = [(a, k, fat) for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_ver_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## O que se ve (melhor tatica, %d sementes): vitoria | duracao med (p90) s | ataca 1 vez (MARE SOBE!) | chega a 1 ONDA | "
          "ONDAS por luta (med) | ONDAS que acertam por luta (media) | vitorias por K.O." % NPREV)
    print("| combinacao | " + " | ".join("x%g" % f for f in fats) + " |")
    print("|---|" + "---|" * len(fats))
    for (a, k) in f8.COMBOS:
        cel = []
        for fat in fats:
            _, bt, w, dm, d9, at, on, nm, pg, ko = D[(a, k, fat)]
            cel.append("%.0f%% %s | %.1f (%.1f) | %.0f%% | %.0f%% | %.0f | %.2f | %.0f%%" % (100 * w, TN[bt], dm, d9, 100 * at, 100 * on, nm, pg,
                                                                                    100 * ko))
        print("| %s %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], " | ".join(cel)), flush=True)


# =================================================================== identidade e honestidade
def sec_ident():
    b10._init()
    rng = random.Random(11)
    dif = dif2 = n = 0
    for (a, k) in [(None, 0)] + list(f8.COMBOS):
        R = f8.regras(a, k)
        for _ in range(40):
            jog = tuple(rng.uniform(0.5, 2.0) * 1e12 for _ in range(3))
            adv = tuple(rng.uniform(0.5, 2.0) * 1e12 for _ in range(3))
            t = rng.choice(R.tac_ids)
            s = rng.randrange(1, 10 ** 6)
            nova = R.lutar(jog, adv, t, s)
            sv = (f3.Regras.lutar, f7b._lutar_arte_velho, f7b._lutar_shin, f7c._lutar_contra, f7c._lutar_cima, f7c._lutar_clinch)
            (f3.Regras.lutar, f7b._lutar_arte_velho, f7b._lutar_shin, f7c._lutar_contra, f7c._lutar_cima, f7c._lutar_clinch) = (
                ANTES["f3"], ANTES["7a1"], ANTES["shin"], ANTES["contra"], ANTES["cima"], ANTES["clinch"])
            try:
                velha = R.lutar(jog, adv, t, s)
            finally:
                (f3.Regras.lutar, f7b._lutar_arte_velho, f7b._lutar_shin, f7c._lutar_contra, f7c._lutar_cima, f7c._lutar_clinch) = sv
            n += 1
            if (nova["win"], nova["ko"], nova["t_ko"], tuple(nova["pct"])) != (velha["win"], velha["ko"], velha["t_ko"], tuple(velha["pct"])):
                dif += 1
            # com tide e todos os mult 1: igual a sem tide (a conta nao gasta sorteio)
            k1 = (adv[0] + 7e-3, adv[1], adv[2])
            _MARE[k1] = {"every": 3, "wave_mult": 1.0, "low_s": 1.8, "low_mult": 1.0, "tactics": {}}
            neutra = R.lutar(jog, k1, t, s)
            _MARE.pop(k1)
            sem = R.lutar(jog, k1, t, s)
            if (neutra["win"], neutra["ko"], neutra["t_ko"], tuple(neutra["pct"])) != (sem["win"], sem["ko"], sem["t_ko"], tuple(sem["pct"])):
                dif2 += 1
    print("ident: %d lutas exatas; %d diferentes da 10b (tem que ser 0); %d diferentes com tide neutra (tem que ser 0)" % (n, dif, dif2))


def _honesta_um(args):
    a, k, fat = args
    b10._init()
    R = f8.regras(a, k)
    a9.B["pas"] = None
    jog = _vet(a, k, fat)
    f = naufragio(0, TIPO.get((a, k), ""))
    bt, out = previa(R, jog, f)
    w = sum(luta(R, jog, f, bt, 700000 + s)["win"] for s in range(1000))
    return args, bt, out[bt]["win"], w / 1000.0


def sec_honesta():
    fat = float(os.environ.get("SIM_10C_FATH", "60"))
    with Pool(f8._proc()) as pool:
        res = pool.map(_honesta_um, [(a, k, fat) for (a, k) in f8.COMBOS], chunksize=1)
    print("\n## Previa honesta (Bento x%g): previa %d sementes x real 1.000 lutas (sementes novas)" % (fat, NPREV))
    print("| combinacao | tatica | previa | real | diferenca |")
    print("|---|---|---|---|---|")
    for (a, k, f), bt, p, r in res:
        print("| %s %s | %s | %.1f%% | %.1f%% | %+.1f |" % (f8.NOME[a], f8.NOME_P[(a, k)], TN[bt], 100 * p, 100 * r, 100 * (r - p)))


# =================================================================== exportar
def _exp_um(args):
    a, k, npis, m = args
    b10._init()
    R = f8.regras(a, k) if a else f8.regras(None, 0)
    a9.B["pas"] = None
    soma = sum(S)
    jog = (0.36 * soma * m, 0.30 * soma * m, 0.34 * soma * m)
    f = naufragio(npis, TIPO.get((a, k), ""))
    _, out = previa(R, jog, f, 200)
    casos = []
    for t in R.tac_ids:
        casos.append({"art": a or "", "passive": k, "type": TIPO.get((a, k), ""), "clues": npis, "player": list(jog), "tactic": t,
                      "opp": [S[0], S[1], S[2]], "tide": _MARE[(f["strength"], f["agility"], f["endurance"])],
                      "chance_200": out[t]["win"], "challenge_200": out[t]["ch"]})
    # 3 lutas registradas por tatica (sementes 1..3): contagens exatas so valem no Python; no Godot o teste confere as REGRAS no registro
    return casos


def sec_exportar():
    tarefas = [(a, k, n, m) for (a, k) in [(None, 0)] + list(f8.COMBOS) for n in range(CLUES["max"] + 1) for m in (0.85, 1.0, 1.15)]
    with Pool(f8._proc()) as pool:
        res = pool.map(_exp_um, tarefas, chunksize=1)
    casos = [c for r in res for c in r]
    p = os.path.join(RAIZ, "tests", "data", "fase10c1_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump({"_doc": "Fase 10c1 (docs/fases/fase10c1-design.md). Gerado por tools/sim/fase10c1_sim.py exportar a partir de data/ronda.json -> "
                           "nights.world.final.fighter (night_final). Luta de 1 fase contra o Naufragio com A MARE (tide ja com as pistas: "
                           "clue.steps somados). chance_200 = vitoria nas sementes 1..200; challenge_200 = vitoria sem nenhuma ONDA acertar. "
                           "As sementes do Python nao sao as do Godot: o teste compara a chance (estatistica, <= 15 pontos por caso, media <= 0,04). "
                           "Jogador = (0,36; 0,30; 0,34) x soma do Naufragio x m (m = 0,85; 1; 1,15). Sem arte: art ''.",
                   "clues": CLUES, "steps": STEPS, "casos": casos}, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d casos)" % (p, len(casos)))


def main():
    secs = sys.argv[1:] or ["ident", "sonda"]
    for s in secs:
        {"ident": sec_ident, "sonda": sec_sonda, "planob": sec_planob, "ver": sec_ver, "honesta": sec_honesta,
         "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
