"""Simulacao da Fase 10c1 (Gato Preto: o capitulo final, O VISITANTE). Design: docs/fases/fase10c1-design.md.
Valores: data/ronda.json -> nights.world.final (fighter night_final; passiva adv_borracha = guard + locks que o motor JA TEM).

Roda em cima do fase10b_sim.py (pilha inteira: 10a + 9c2 + 8b4 + 9a + 8a1...). So ACRESCENTA (nenhum arquivo antigo e editado).
NENHUMA mudanca nos lacos da luta: a BORRACHA e feita com 2 pecas que o motor ja tem desde a 8a1:
  - guard {rounds 1, taken_mult}: no 1o round (t < round_length) todo golpe que acerta nele sai x taken_mult (o BOING!; a do Nonato);
  - locks {tipo: {campo: mult}}: so nos 3 jeitos de agarrar (Finalizacao, Por cima, Clinch): o acabamento escorrega a luta inteira
    (o ESCORREGOU!; a do Magno/Bento). Os jeitos de bater (Mao rapida, Contragolpista, Canela) nao tem entrada: so o BOING!.
  - plano B: jeito travado -> a 2a arte entra se for melhor (regra 9a, usa_b). Quem agarra e tem 2a arte de bater escapa do ESCORREGOU!.
Pistas: as da chave (clues.guard_add na guarda, clues.lock_add nas travas, clue.agility_cut na agilidade) = chave_mundial.com_pistas.
Desafio: o do dado (clean_win min_life 0,5: VENCA COM METADE DA VIDA). Medidos tambem: K.O. no 1o round e vitoria com SIM_10C_MINLIFE.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10c1_sim.py [secao ...]
Secoes:
  sonda    o Visitante contra o vetor de cada combinacao (Bento x fator: SIM_10C_FAT), SIM_10C_N sementes (500): por tatica (vitoria),
           desafio (K.O. no 1o round) e o alternativo (clean_win 0,7), com 0/1/2 pistas (SIM_10C_PIS)
  ver      o que se ve (melhor tatica): duracao, BOING! (golpe seu que acerta no 1o round), passa do gongo (A FANTASIA RASGOU),
           ESCORREGOU! (a trava mudou um acerto), K.O. (e K.O. no 1o round), vitoria por pontos
  planob   com 2a arte (mult 0,6 e 0,8): so os 3 jeitos de agarrar mudam (o plano B de bater escapa da trava)
  honesta  previa de 500 x real de 1.000 lutas (sementes novas) no ponto de calibre
  exportar tests/data/fase10c1_casos.json
Alavancas: SIM_10C_FAT, SIM_10C_FATH, SIM_10C_S="F,A,R" (em T), SIM_10C_SOMA (soma em T, mesma forma), SIM_10C_FORMA="F/A/R",
SIM_10C_GUARD="rounds,taken_mult", SIM_10C_LOCKS (json no lugar de passive.locks), SIM_10C_CUT (agility_cut), SIM_10C_PIS, SIM_10C_N, SIM_10C_MINLIFE (0,7),
SIM_COMBOS, SIM_PROC.
"""
import copy
import json
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10b_sim as b10  # noqa: E402  (a pilha inteira)

f8, r2, a9 = b10.f8, b10.r2, b10.a9
a10 = b10.a10
med, pct = b10.med, b10.pct
RAIZ = b10.RAIZ
W = b10.W
CLUES = W["clues"]
TIPO = b10.TIPO
NPREV = int(os.environ.get("SIM_10C_N", "500"))
MINLIFE = float(os.environ.get("SIM_10C_MINLIFE", "0.7"))
TN = {"aggressive": "AGR", "defensive": "DEF", "counter": "CON"}

# o bloco do dado (se ja gravado) ou o ponto de partida do design
_PADRAO = {"strength": 26e12, "agility": 22e12, "endurance": 32e12,
           "passive": {"id": "adv_borracha", "guard": {"rounds": 1, "taken_mult": 0.5},
                       "locks": {"submission": {"sub_base": 0.5, "sub_cap": 0.5}, "top_control": {"td_base": 0.5, "td_cap": 0.5},
                                 "thai_clinch": {"clinch_base": 0.5, "clinch_cap": 0.5}}},
           "challenge": {"type": "early_finish", "max_round": 1}, "clue": {"agility_cut": 0.0}}
NF = W.get("final", {}).get("fighter") or _PADRAO


def _base():
    f = copy.deepcopy({k: NF[k] for k in ("strength", "agility", "endurance", "passive", "challenge")})
    f["clue"] = copy.deepcopy(NF.get("clue", {"agility_cut": 0.0}))
    f["passive"].pop("_doc", None)
    s = (f["strength"], f["agility"], f["endurance"])
    if os.environ.get("SIM_10C_FORMA"):
        fo = [float(x) for x in os.environ["SIM_10C_FORMA"].split("/")]
        s = tuple(sum(s) * x / sum(fo) for x in fo)
    if os.environ.get("SIM_10C_S"):
        s = tuple(float(x) * 1e12 for x in os.environ["SIM_10C_S"].split(","))
    if os.environ.get("SIM_10C_SOMA"):
        s = tuple(x * float(os.environ["SIM_10C_SOMA"]) * 1e12 / sum(s) for x in s)
    f["strength"], f["agility"], f["endurance"] = s
    if os.environ.get("SIM_10C_GUARD"):
        r, m = os.environ["SIM_10C_GUARD"].split(",")
        f["passive"]["guard"] = {"rounds": int(r), "taken_mult": float(m)}
    if os.environ.get("SIM_10C_LOCKS"):
        f["passive"]["locks"] = json.loads(os.environ["SIM_10C_LOCKS"])
    if os.environ.get("SIM_10C_CUT"):
        f["clue"]["agility_cut"] = float(os.environ["SIM_10C_CUT"])
    return f


BASE = _base()
S = (BASE["strength"], BASE["agility"], BASE["endurance"])


def visitante(n=0):
    """O Visitante com n pistas: a conta de chave_mundial.com_pistas (guarda + guard_add, travas + lock_add, agilidade x (1 - cut x n))."""
    g = a10.magno_agil(dict(BASE, id="night_final"), n)
    return g


def rl():
    return float(r2.RL)


def ko_r1(r):
    return bool(r["ko"]) and r["win"] and r["t_ko"] is not None and int(r["t_ko"] / rl() + 1e-9) + 1 <= 1


def desafio(r):
    """O desafio do dado: clean_win (pct_player >= min_life) ou early_finish (K.O. ate o round max_round)."""
    ch = BASE["challenge"]
    if not r["win"]:
        return False
    if ch["type"] == "clean_win":
        return r["pct"][0] >= float(ch["min_life"]) - 1e-9
    return bool(r["ko"]) and r["t_ko"] is not None and int(r["t_ko"] / rl() + 1e-9) + 1 <= int(ch["max_round"])


def previa(R, jog, f, n=None):
    """Por tatica: vitoria, desafio do dado (ch), K.O. no 1o round (r1) e vitoria com >= SIM_10C_MINLIFE da vida (c7). Sementes 1..n."""
    n = n or NPREV
    adv = r2.adv_de(f)
    out = {}
    for t in R.tac_ids:
        w = d = k1 = c7 = 0
        for s in range(1, n + 1):
            r = R.lutar(jog, adv, t, s)
            if r["win"]:
                w += 1
                d += desafio(r)
                k1 += ko_r1(r)
                c7 += r["pct"][0] >= MINLIFE - 1e-9
        out[t] = {"win": w / n, "ch": d / n, "r1": k1 / n, "c7": c7 / n}
    bt = max(R.tac_ids, key=lambda t: (out[t]["win"], out[t]["ch"]))
    return bt, out


def _vet(a, k, fat):
    return tuple(x * fat for x in b10._vetores()["%s|%d|opp_mun_champ" % (a, k)][:3])


def _fats(env="SIM_10C_FAT", padrao="40,45,50,55,60"):
    return [float(x) for x in os.environ.get(env, padrao).split(",")]


# =================================================================== sonda
def _sonda_um(args):
    a, k, fat, npis, arte2, mult = args
    b10._init()
    R = f8.regras(a, k)
    a9.B["pas"] = a9.passiva_b(arte2, mult) if arte2 else None
    a9._SEL.clear()
    jog = _vet(a, k, fat)
    bt, out = previa(R, jog, visitante(npis))
    return args, bt, out, sum(jog)


def sec_sonda():
    fats = _fats()
    pis = [int(x) for x in os.environ.get("SIM_10C_PIS", "0").split(",")]
    tarefas = [(a, k, fat, n, "", 0.0) for n in pis for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_sonda_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## Visitante %s (soma %.3gT); passiva %s; corte/pista %g; %d sementes" % (
        "/".join("%.3gT" % (x / 1e12) for x in S), sum(S) / 1e12, json.dumps(BASE["passive"]), BASE["clue"].get("agility_cut", 0), NPREV))
    for n in pis:
        print("\n### %d pistas: celula = melhor tatica **vitoria** (AGR/DEF/CON) | desafio do dado (maior das 3) | K.O. no 1o round (maior) | vitoria com %.0f%% da vida (maior)" % (n, 100 * MINLIFE))
        print("| combinacao | " + " | ".join("Bento x%g" % f for f in fats) + " |")
        print("|---|" + "---|" * len(fats))
        tots = {f: [] for f in fats}
        for (a, k) in f8.COMBOS:
            cel = []
            for fat in fats:
                _, bt, out, soma = D[(a, k, fat, n, "", 0.0)]
                ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
                tots[fat].append(out[bt]["win"])
                cel.append("**%.0f%%** %s (%s) | %.0f%% | %.0f%% | %.0f%%" % (100 * out[bt]["win"], TN[bt], "/".join("%.0f" % (100 * w) for w in ws),
                                                                         100 * max(out[t]["ch"] for t in out), 100 * max(out[t]["r1"] for t in out),
                                                                         100 * max(out[t]["c7"] for t in out)))
            print("| %s %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], " | ".join(cel)), flush=True)
        print("| **mediana (faixa)** | " + " | ".join("**%.0f%%** (%.0f-%.0f)" % (
            100 * med(tots[f]), 100 * min(tots[f]), 100 * max(tots[f])) for f in fats) + " |")
    somas = {f: med([D[(a, k, f, pis[0], "", 0.0)][3] for (a, k) in f8.COMBOS]) for f in fats}
    print("\nSoma do jogador (mediana das 6): " + ", ".join("x%g = %.3gT" % (f, somas[f] / 1e12) for f in fats))


def sec_planob():
    fats = _fats(padrao="50")
    mults = [a9.PB["base_mult"], a9.PB["max_mult"]]
    tarefas = [(a, k, fat, 0, a2, m) for (a, k) in f8.COMBOS for a2 in ("boxing", "bjj", "muay_thai") if a2 != a for m in mults
               for fat in fats]
    tarefas += [(a, k, fat, 0, "", 0.0) for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_sonda_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## Plano B contra o Visitante (0 pistas): melhor tatica; sem 2a arte -> mult %.1f / %.1f" % tuple(mults))
    print("| combinacao | 2a arte | " + " | ".join("x%g" % f for f in fats) + " |")
    print("|---|---|" + "---|" * len(fats))
    for (a, k) in f8.COMBOS:
        for a2 in ("boxing", "bjj", "muay_thai"):
            if a2 == a:
                continue
            cel = []
            for fat in fats:
                sem = D[(a, k, fat, 0, "", 0.0)]
                ws = [D[(a, k, fat, 0, a2, m)] for m in mults]
                cel.append("%.0f%% -> %s" % (100 * sem[2][sem[1]]["win"], " / ".join("%.0f%%" % (100 * w[2][w[1]]["win"]) for w in ws)))
            print("| %s %s | %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], f8.NOME[a2], " | ".join(cel)), flush=True)


# =================================================================== o que se ve
def _ver_um(args):
    a, k, fat = args
    b10._init()
    f8.MEDIR = True
    R = f8.regras(a, k)
    a9.B["pas"] = None
    jog = _vet(a, k, fat)
    f = visitante(0)
    bt, out = previa(R, jog, f)
    adv = r2.adv_de(f)
    dur, boing, gongo, escor, ko, kor1, nb = [], 0, 0, 0, 0, 0, []
    for s in range(1, NPREV + 1):
        r = R.lutar(jog, adv, bt, s, registro=True)
        fim = r["t_ko"] if r["ko"] else r["t"]
        dur.append(fim)
        b = [e for e in r["ev"] if e["who"] == 0 and e["type"] in ("hit", "crit") and e["t"] < rl()]
        if r["ko"] and r["win"] and b and b[-1]["t"] == r["t_ko"]:
            b = b[:-1]     # o golpe do K.O. nao conta: "1 acerto que quica ANTES do K.O." (storyboard 8.4)
        boing += bool(b)
        nb.append(len(b))
        gongo += fim >= rl() - 1e-9
        escor += r.get("bloqueios", 0) > 0
        if r["win"] and r["ko"]:
            ko += 1
            kor1 += ko_r1(r)
    n = float(NPREV)
    return args, bt, out[bt]["win"], med(dur), pct(dur, .9), boing / n, med(nb), gongo / n, escor / n, ko / max(1, out[bt]["win"] * n), kor1 / n


def sec_ver():
    fats = _fats(padrao="50,70,100,200")
    tarefas = [(a, k, fat) for (a, k) in f8.COMBOS for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_ver_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## O que se ve (melhor tatica, %d sementes): vitoria | duracao med (p90) s | luta com >= 1 acerto que quica antes do K.O. | BOING! por luta (med) | "
          "passa do gongo do 1o round (numeros voltam a branco) | ESCORREGOU! | vitorias por K.O. | K.O. no 1o round" % NPREV)
    print("| combinacao | " + " | ".join("x%g" % f for f in fats) + " |")
    print("|---|" + "---|" * len(fats))
    for (a, k) in f8.COMBOS:
        cel = []
        for fat in fats:
            _, bt, w, dm, d9, bo, nb, go, es, ko, k1 = D[(a, k, fat)]
            cel.append("%.0f%% %s | %.1f (%.1f) | %.0f%% | %.0f | %.0f%% | %.0f%% | %.0f%% | %.0f%%" % (
                100 * w, TN[bt], dm, d9, 100 * bo, nb, 100 * go, 100 * es, 100 * ko, 100 * k1))
        print("| %s %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], " | ".join(cel)), flush=True)


# =================================================================== honestidade
def _honesta_um(args):
    a, k, fat, n = args
    b10._init()
    R = f8.regras(a, k)
    a9.B["pas"] = None
    jog = _vet(a, k, fat)
    f = visitante(0)
    bt, out = previa(R, jog, f, n)
    adv = r2.adv_de(f)
    w = sum(R.lutar(jog, adv, bt, 700000 + s)["win"] for s in range(1000))
    return args, bt, out[bt]["win"], w / 1000.0


def sec_honesta():
    fat = float(os.environ.get("SIM_10C_FATH", "50"))
    tarefas = [(a, k, fat, n) for (a, k) in f8.COMBOS for n in (NPREV, 200)]
    with Pool(f8._proc()) as pool:
        res = pool.map(_honesta_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## Previa honesta (Bento x%g): previa %d (e 200) sementes x real 1.000 lutas (sementes novas)" % (fat, NPREV))
    print("| combinacao | tatica | previa %d | real | diferenca | (previa 200: diferenca) |" % NPREV)
    print("|---|---|---|---|---|---|")
    for (a, k) in f8.COMBOS:
        _, bt, p, r = D[(a, k, fat, NPREV)]
        _, bt2, p2, r2_ = D[(a, k, fat, 200)]
        print("| %s %s | %s | %.1f%% | %.1f%% | %+.1f | %+.1f |" % (f8.NOME[a], f8.NOME_P[(a, k)], TN[bt], 100 * p, 100 * r, 100 * (r - p),
                                                                 100 * (r2_ - p2)))


# =================================================================== exportar
def _exp_um(args):
    a, k, npis, m = args
    b10._init()
    R = f8.regras(a, k) if a else f8.regras(None, 0)
    a9.B["pas"] = None
    soma = sum(S)
    jog = (0.36 * soma * m, 0.30 * soma * m, 0.34 * soma * m)
    f = visitante(npis)
    _, out = previa(R, jog, f, 200)
    return [{"art": a or "", "passive": k, "type": TIPO.get((a, k), ""), "clues": npis, "player": list(jog), "tactic": t,
             "opp": [f["strength"], f["agility"], f["endurance"]], "opp_passive": f["passive"],
             "chance_200": out[t]["win"], "challenge_200": out[t]["ch"]} for t in R.tac_ids]


def sec_exportar():
    tarefas = [(a, k, n, m) for (a, k) in [(None, 0)] + list(f8.COMBOS) for n in range(CLUES["max"] + 1) for m in (0.9, 1.0, 1.1)]
    with Pool(f8._proc()) as pool:
        res = pool.map(_exp_um, tarefas, chunksize=1)
    casos = [c for r in res for c in r]
    for c in casos:   # o desvio minimo da chave do simulador (strength + n x 1e-3) nao existe no jogo
        c["opp"][0] = S[0]
    p = os.path.join(RAIZ, "tests", "data", "fase10c1_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump({"_doc": "Fase 10c1 (docs/fases/fase10c1-design.md). Gerado por tools/sim/fase10c1_sim.py exportar a partir de data/ronda.json -> "
                           "nights.world.final.fighter (night_final, O VISITANTE). Luta de 1 fase; passiva adv_borracha = guard (1o round, "
                           "taken_mult) + locks nos 3 jeitos de agarrar, ja com as pistas (guard_add, lock_add, agility_cut: a conta de "
                           "chave_mundial.com_pistas; opp ja tem o corte de agilidade). chance_200 = vitoria nas sementes 1..200; challenge_200 = "
                           "vitoria com pct_player >= challenge.min_life (clean_win 0,5). As sementes do Python nao sao as do Godot: o teste compara a "
                           "chance (estatistica, <= 15 pontos por caso, media <= 0,04); opp e opp_passive sao EXATOS. Jogador = (0,36; 0,30; "
                           "0,34) x soma do Visitante x m (m = 0,9; 1; 1,1). Sem arte: art ''.",
                   "clues": CLUES, "agility_cut": BASE["clue"].get("agility_cut", 0.0), "casos": casos}, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d casos)" % (p, len(casos)))


def main():
    for s in sys.argv[1:] or ["sonda"]:
        {"sonda": sec_sonda, "planob": sec_planob, "ver": sec_ver, "honesta": sec_honesta, "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
