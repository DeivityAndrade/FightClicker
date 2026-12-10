"""Simulacao da Fase 10a (Gato Preto mundial: a chave). Design: docs/fases/fase10a-design.md. Valores: data/ronda.json -> nights.world
(requires.legend_min: lenda minima, sem nivel novo).

Roda em cima do fase9c2_sim.py (robo do jogo de hoje: P1d + liga nacional + complexo + ELITE + LINHAGEM + liga mundial + templo + regiao
TEMPLO e degraus) e do fase8b4_sim.py (o robo do Ringue da Lua inteiro, Lobo -> Vampiro -> Acougueiro, nas noites da garagem, academia e
centro). So ACRESCENTA (nenhum arquivo antigo e editado; os remendos ficam aqui):
  1. regra da 8b2 + 10a: no complexo e no templo o capuz so aparece para a CHAVE MUNDIAL (aberta e com algo a fazer). Fora disso, nenhuma
     noite la. Nos outros locais a noite e a de sempre (SUSTO, brigas, Apagao, Ringue);
  2. a chave mundial e um OBSERVADOR (congela o jogo, so lenda e Dossie): a carreira e a mesma em todas as trilhas. A lenda da noite mundial
     (1 a 4, a da briga) vem da trilha 0;
  3. destrave = cinturao mundial na linhagem + degrau do Ringue vencido (requires.ringue_won; SIM_10A_RG; trilha 0 do robo da 8b4) + lenda >= legend_min (L7, por trilha);
  4. robo da chave: com a chave aberta, luta com o proximo degrau se a previa (200 sementes, melhor tatica) >= LIM (SIM_10A_LIM, 0,5);
     depois dos 2, volta pelo DESAFIO (tatica de maior chance de desafio, vitoria >= LIM nela). Robo "teimoso" (SIM_10A_LIM=0) luta sempre;
  5. PISTAS do Capivarao: cada derrota para um vilao da chave da 1 pista dele (ate clues.max). Cada pista afrouxa a passiva dele SO A NOITE:
     guarda (taken_mult + guard_add) e travas (cada campo + lock_add, teto 1). Previa honesta: a previa ja conta as pistas.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10a_sim.py [secao ...]
Secoes:
  sonda    sem carreira: os 2 viloes (x escala) contra o vetor de cada combinacao em cada ponto do complexo (tools/sim/fase9b_vetores.json:
           chegada, antes de cada mundial e do Bento) e no templo (vetor do Bento x SIM_10A_TPL, padrao 2 e 4). Vitoria e desafio, melhor tatica
  chave    carreiras de verdade (SIM_N10 jogadores x SIM_K10 campanhas, 6 combinacoes a 4/s): destrave (cinturao mundial, campeao do Ringue,
           lenda), noites no complexo/templo, previa de quem acabou de destravar, 1a vitoria de cada vilao, nunca ate a 20a, desafio por
           tentativa, pistas usadas. SIM_CACHE10=arquivo.json grava; SIM_MERGE10="a.json,b.json" so faz o relatorio
  aprox    aproximacao dos 2 (SUSTO / VISTO / TEMPO por perfil)
  exportar tests/data/fase10a_casos.json (lutas exatas contra os 2, com 0, 1 e 2 pistas, previa de 200 sementes)
Alavancas: SIM_TRILHAS10="L7:e1:e2:pistas;..." (lenda 7, escala do vilao 1, escala do vilao 2, pistas max; padrao = data),
SIM_10A_LIM (0,5), SIM_N10 (3), SIM_K10 (20), SIM_CPS (4), SIM_COMBOS, SIM_PROC.
"""
import copy
import json
import os
import random
import sys
from multiprocessing import Pool

os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")   # o Apagao de hoje (D9 da 8b3)
os.environ.setdefault("SIM_CPS", "4")
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase9c2_sim as c2  # noqa: E402  (9c2 + 9c1 + 9b + 9a + 8b2 + 8b1 + pilha do P1d)
import fase8b4_sim as b4  # noqa: E402  (Ringue inteiro; importado DEPOIS: os remendos dele ficam por baixo dos daqui)

b3, b9, c1 = b4.b3, c2.b9, c2.c1
b1, b2, f8, f5, r2, rs = b4.b1, b4.b2, b4.f8, b4.f5, b4.r2, b4.rs
P = c2.P
med, pct = b4.med, b4.pct
RAIZ = b4.RAIZ

# =================================================================== dados
with open(os.path.join(RAIZ, "data", "ronda.json"), encoding="utf-8") as _fh:
    _D = json.load(_fh)
W = _D["nights"]["world"]
LV = _D["legend"]["levels"]
FIGW = [dict(f) for f in W["fighters"] if not f.get("hidden")]
CLUES = W["clues"]
LIM = float(os.environ.get("SIM_10A_LIM", "0.5"))
NCH = 200
CHAMP_RG = os.environ.get("SIM_10A_RG", W["requires"].get("ringue_won", "opp_ringue_vampiro"))   # degrau do Ringue exigido


def com_pistas(f, n):
    """O vilao com n pistas: passiva afrouxada (so a noite). Atributos com um desvio minimo para a chave do f8.PAS ser unica."""
    pv = copy.deepcopy(f["passive"])
    if n > 0:
        if "guard" in pv:
            pv["guard"]["taken_mult"] = min(1.0, pv["guard"]["taken_mult"] + n * CLUES["guard_add"])
        for tp, campos in pv.get("locks", {}).items():
            for c, v in list(campos.items()):
                if c.endswith("_base") or c.endswith("_cap") or c in ("ko_per_streak", "ko_per_charge", "spin_ko"):
                    campos[c] = min(1.0, v + n * CLUES["lock_add"])
    g = dict(f, passive=pv, strength=f["strength"] + n * 1e-3, agility=f["agility"], endurance=f["endurance"], pistas=n)
    f8.PAS[(g["strength"], g["agility"], g["endurance"])] = pv
    return g


def magno_agil(f, n):
    """Pista do Magno (B3): cada pista tira clues.agility_cut da AGILIDADE dele (a cartola treme e voce sabe onde ele volta). A trava fica."""
    corte = float(f.get("clue", {}).get("agility_cut", 0.0))
    g = com_pistas(f, n)
    if corte > 0 and n > 0:
        g = dict(g, agility=f["agility"] * (1.0 - corte * n), strength=g["strength"] + 1e-4)
        f8.PAS[(g["strength"], g["agility"], g["endurance"])] = g["passive"]
    return g


def _trilhas():
    spec = os.environ.get("SIM_TRILHAS10", "%d:1:1:%d" % (W["requires"]["legend_min"], CLUES["max"]))
    out = []
    for item in spec.split(";"):
        l7, e1, e2, pm = item.split(":")
        lst = []
        for f, e in zip(FIGW, (float(e1), float(e2))):
            base = dict(f, strength=f["strength"] * e, agility=f["agility"] * e, endurance=f["endurance"] * e)
            lst.append([magno_agil(base, n) for n in range(int(pm) + 1)])
        out.append({"nome": item, "l7": int(l7), "pm": int(pm), "lst": lst})
    return out


TRI = _trilhas()
APROX10 = {}
_W = {}


def _zerar10(semente=0):
    _W.clear()
    _W.update({"wb": None, "rg": None, "lenda_k": {}, "noites": [],
               "tr": [{"won": {}, "ch": {}, "lost": {}, "tent": [], "abre": None, "abre_p": None, "disp": {}} for _ in TRI],
               "rng": random.Random(semente * 71 + 5)})


_zerar10()
_zl_ant = r2._zerar_l


def _zerar_l(semente):
    _zl_ant(semente)
    _zerar10(semente)


r2._zerar_l = _zerar_l


def _local(self):
    if getattr(self, "tp9c_t0", None) is not None:
        return "temple"
    if getattr(self, "cx9b_t0", None) is not None:
        return "elite"
    return ""


def _ringue_won():
    t = b4._R4["tr"][0]["won"].get(CHAMP_RG) if b4._R4.get("tr") else None
    return t is not None


# =================================================================== a noite
_noite_ant = r2.Carreira2a._noite


def _noite10(self):
    loc = _local(self)
    if getattr(self, "wb9b", None) and _W["wb"] is None:
        _W["wb"] = self.k
    if _W["rg"] is None and _ringue_won():
        _W["rg"] = self.k
    if not loc:
        _noite_ant(self)
        return
    # complexo / templo: so a chave mundial
    lenda = rs._ST["lenda"] + self.lenda_c
    if _W["wb"] is None or _W["rg"] is None or not self.arte:
        return
    jog = tuple(self.attr)
    t0 = self.tp9c_t0 if loc == "temple" else self.cx9b_t0
    _W["noites"].append({"k": self.k, "loc": loc, "dt": self.t - t0, "soma": sum(jog), "lenda": lenda})
    rng = _W["rng"]
    ganho = None
    for i, T in enumerate(TRI):
        if lenda < T["l7"]:
            continue
        st = _W["tr"][i]
        if st["abre"] is None:
            st["abre"] = self.k
        lst = T["lst"]
        prox = next((j for j in range(len(lst)) if not st["won"].get(lst[j][0]["id"])), None)
        if prox is not None:
            fid = lst[prox][0]["id"]
            f = lst[prox][min(st["lost"].get(fid, 0), T["pm"])]
            bt, p, pd, out = r2.melhor(self.R, jog, f, NCH)
            st["disp"][fid] = st["disp"].get(fid, 0) + 1
            if st["disp"][fid] == 1:
                st.setdefault("chega", {})[fid] = [p, pd, sum(jog), self.k, loc, self.t - t0]
            if p < LIM:
                continue
            caca = False
        else:
            j = next((j for j in range(len(lst)) if not st["ch"].get(lst[j][0]["id"])), None)
            if j is None:
                continue
            fid = lst[j][0]["id"]
            f = lst[j][min(st["lost"].get(fid, 0), T["pm"])]
            _, _, _, out = r2.melhor(self.R, jog, f, NCH)
            tc = max(self.R.tac_ids, key=lambda t: (out[t][1], out[t][0]))
            if out[tc][0] < max(LIM, 0.5):
                continue
            bt, p, pd = tc, out[tc][0], out[tc][1]
            caca = True
        susto = rng.random() < APROX10.get(fid, 0.0)
        r = self.R.lutar(jog, r2.adv_de(f), bt, rng.randrange(1 << 30) + 1000)
        ch = r2.desafio(f, r, susto)
        st["tent"].append({"f": fid, "k": self.k, "p": p, "pd": pd, "win": bool(r["win"]), "ch": ch, "caca": caca, "loc": loc,
                           "pistas": f["pistas"], "noite": st["disp"].get(fid, 0), "soma": sum(jog)})
        if r["win"] and not st["won"].get(fid):
            st["won"][fid] = self.k
        elif not r["win"] and not st["won"].get(fid):
            st["lost"][fid] = st["lost"].get(fid, 0) + 1
        if ch:
            st["ch"][fid] = self.k
        if i == 0:
            L = r2.A2["legend"]
            ganho = L["floor"] + (L["per_scare"] if susto else 0) + (L["win"] if r["win"] else 0)
    if ganho is not None:
        self.lenda_c += ganho


r2.Carreira2a._noite = _noite10

_rodar_ant = r2.Carreira2a.rodar


def _rodar10(self):
    if getattr(self, "_r10", False):
        return _rodar_ant(self)
    self._r10 = True
    r = _rodar_ant(self)
    if getattr(self, "wb9b", None) and _W["wb"] is None:
        _W["wb"] = self.k
    if _W["rg"] is None and _ringue_won():
        _W["rg"] = self.k
    _W["lenda_k"][self.k] = rs._ST["lenda"] + self.lenda_c
    return r


r2.Carreira2a.rodar = _rodar10


# =================================================================== um jogador / linhas
def _init_w(arte, k, on=True):
    b3._init_w(arte, k, on)
    r2.RL = f5.DADOS[0].c["round_length"]
    APROX10.clear()
    for f in FIGW:
        APROX10[f["id"]] = sum(rs.jogar_robo("medio", 95000 + s, r2.cfg_aprox(f))[0] for s in range(300)) / 300.0


def seq(args):
    out = c2.seq(args)
    recs = out[0]
    return {"wb": _W["wb"], "rg": _W["rg"], "rg_tr": b4._R4["tr"][0]["won"], "lenda_k": _W["lenda_k"], "noites": _W["noites"],
            "tr": _W["tr"], "kmax": max((r["k"] for r in recs), default=0)}


def rodar_combo(arte, k, cps, n, K):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(min(n, f8._proc()), initializer=_init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


# =================================================================== sonda (sem carreira)
def sec_sonda():
    b1._init_w("boxing", 1, True)
    r2.RL = f5.DADOS[0].c["round_length"]
    with open(os.path.join(AQUI, "fase9b_vetores.json"), encoding="utf-8") as fh:
        V = json.load(fh)
    escs = [float(x) for x in os.environ.get("SIM_10A_ESC", "0.5,1,2").split(",")]
    tpl = [float(x) for x in os.environ.get("SIM_10A_TPL", "2,4").split(",")]
    pontos = ["chegada", "opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]
    # SIM_10A_PTS="opp_mun_2*1.6,opp_mun_champ*10": pontos extras = vetor do ponto x fator (ex.: a noite mediana do complexo e do templo)
    extras = [x for x in os.environ.get("SIM_10A_PTS", "").split(",") if x]
    for fi, f0 in enumerate(FIGW):
        print("\n## %s (%.3gB/%.3gB/%.3gB; passiva %s; desafio %s) x escala: vitoria / desafio, melhor tatica (%d sementes)" % (
            f0["id"], f0["strength"] / 1e9, f0["agility"] / 1e9, f0["endurance"] / 1e9, f0["passive"]["id"], f0["challenge"], NCH))
        cab = pontos + ["templo x%g" % t for t in tpl] + extras
        if os.environ.get("SIM_10A_SO_EXTRAS"):
            cab = extras
        print("| combinacao | escala | " + " | ".join(cab) + " |")
        print("|---|---|" + "---|" * len(cab))
        for (a, k) in f8.COMBOS:
            R = f8.regras(a, k)
            for e in escs:
                cel = []
                for pnt in cab:
                    if "*" in pnt:
                        nome, fat = pnt.split("*")
                        v = [x * float(fat) for x in V["%s|%d|%s" % (a, k, nome)][:3]]
                    elif pnt.startswith("templo"):
                        v = [x * float(pnt.split("x")[1]) for x in V["%s|%d|opp_mun_champ" % (a, k)][:3]]
                    else:
                        v = V["%s|%d|%s" % (a, k, pnt)][:3]
                    linha = []
                    for n in sorted({0, CLUES["max"]}):
                        f = com_pistas(dict(f0, strength=f0["strength"] * e, agility=f0["agility"] * e, endurance=f0["endurance"] * e), n)
                        bt, p, pd, out = r2.melhor(R, tuple(v), f, NCH)
                        pdm = max(o[1] for o in out.values() if o[0] >= 0.5) if any(o[0] >= 0.5 for o in out.values()) else 0.0
                        linha.append("%.0f/%.0f" % (100 * p, 100 * pdm))
                    cel.append(" ".join(linha))
                print("| %s %s | %g | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], e, " | ".join(cel)), flush=True)
    print("\n(cada celula: 'vitoria/desafio sem pista' e 'com %d pistas'; desafio = melhor chance de desafio entre as taticas com vitoria >= 50%%)"
          % CLUES["max"])
    print("Somas dos vetores (B):")
    for (a, k) in f8.COMBOS:
        print("- %s %s: %s" % (f8.NOME[a], f8.NOME_P[(a, k)], ", ".join("%s %.0f" % (p, sum(V["%s|%d|%s" % (a, k, p)][:3]) / 1e9)
                                                                       for p in pontos)))


# =================================================================== chave (carreiras de verdade)
def _q(v, q=None):
    v = [x for x in v if x is not None]
    if not v:
        return None
    return pct(v, q) if q else med(v)


def _f(x):
    return "-" if x is None else ("%.0f" % x if abs(x - round(x)) < 1e-9 else "%.1f" % x)


def relatorio(TUDO, K):
    ids = [f["id"] for f in FIGW]
    print("\n## Destrave (todas as linhas; campanha em que cada trava fecha, mediana; lenda no fim da campanha)")
    print("| linha | n | 1o cinturao mundial | campeao do Ringue | lenda no fim da campanha do Ringue (med; p25-p75) | lenda +1 / +2 campanhas |")
    print("|---|---|---|---|---|---|")
    LR = []
    for key, res in sorted(TUDO.items()):
        wb = [x["wb"] for x in res]
        rg = [x["rg"] for x in res]
        lr, l1, l2 = [], [], []
        for x in res:
            lk = {int(k): v for k, v in x["lenda_k"].items()}
            if x["rg"] is not None:
                lr.append(lk.get(x["rg"]))
                l1.append(lk.get(x["rg"] + 1))
                l2.append(lk.get(x["rg"] + 2))
        LR += [v for v in lr if v is not None]
        a, k, cps = key.split("|")
        print("| %s %s %s/s | %d | %s (sem: %d) | %s (sem: %d) | %s (%s-%s) | %s / %s |" % (
            f8.NOME[a], f8.NOME_P[(a, int(k))], cps, len(res), _f(_q(wb)), sum(1 for v in wb if v is None), _f(_q(rg)),
            sum(1 for v in rg if v is None), _f(_q(lr)), _f(_q(lr, .25)), _f(_q(lr, .75)), _f(_q(l1)), _f(_q(l2))))
    if LR:
        print("- lenda no fim da campanha do campeao do Ringue, todas: med %s, p10 %s, p25 %s, p75 %s" % (
            _f(_q(LR)), _f(_q(LR, .1)), _f(_q(LR, .25)), _f(_q(LR, .75))))
    for i, T in enumerate(TRI):
        print("\n## Trilha %s (lenda min %d; %s; pistas ate %d)" % (T["nome"], T["l7"], "; ".join(
            "%s %.0fB/%.0fB/%.0fB" % (l[0]["id"], l[0]["strength"] / 1e9, l[0]["agility"] / 1e9, l[0]["endurance"] / 1e9) for l in T["lst"]),
            T["pm"]))
        print("| linha | abre (camp.) | w1 1a vit | w2 1a vit | nunca ate 20: w1/w2 | abre->w1 | w1->w2 | previa 1a noite w1 / w2 (med) | "
              "melhor previa na campanha de abrir (med) | noites mundiais por campanha aberta (med) | desafio w1 / w2 por tentativa | vit. com pista |")
        print("|---|---|---|---|---|---|---|---|---|---|---|---|")
        G = {"n": 0, "n20": [0, 0], "wk": [[], []], "aw": [], "ww": [], "ch1": [[], []], "chd": [[], []], "melhor": [], "npc": [],
             "pis": 0, "vit": 0, "soma1": [[], []], "loc1": [[], []], "abre": [], "noite_vit": [[], []], "tent_vit": [[], []]}
        for key, res in sorted(TUDO.items()):
            loc = {"n20": [0, 0], "wk": [[], []], "aw": [], "ww": [], "ch1": [[], []], "chd": [[], []], "melhor": [], "npc": [],
                   "abre": [], "pis": 0, "vit": 0}
            for x in res:
                st = x["tr"][i]
                G["n"] += 1
                if st["abre"] is not None:
                    loc["abre"].append(st["abre"])
                wk = [st["won"].get(f) for f in ids]
                for j in range(2):
                    if wk[j] is None or wk[j] > 20:
                        loc["n20"][j] += 1
                    loc["wk"][j].append(wk[j] if wk[j] is not None else 99)
                    c = st.get("chega", {}).get(ids[j])
                    if c:
                        loc["ch1"][j].append(c[0])
                        G["soma1"][j].append(c[2])
                        G["loc1"][j].append(c[4])
                if st["abre"] is not None and wk[0]:
                    loc["aw"].append(wk[0] - st["abre"])
                if wk[0] and wk[1]:
                    loc["ww"].append(wk[1] - wk[0])
                if st["abre"] is not None:
                    ps = [t["p"] for t in st["tent"] if t["k"] == st["abre"]]
                    noites = [nn for nn in x["noites"] if nn["k"] == st["abre"]]
                    loc["melhor"].append(max(ps) if ps else (st.get("chega", {}).get(ids[0], [0])[0] if noites else None))
                    for kk in range(st["abre"], x["kmax"] + 1):
                        loc["npc"].append(sum(1 for nn in x["noites"] if nn["k"] == kk and nn["lenda"] >= T["l7"]))
                for t in st["tent"]:
                    j = ids.index(t["f"])
                    loc["chd"][j].append(1 if t["ch"] else 0)
                    if t["win"] and wk[j] == t["k"] and not t["caca"]:
                        G["noite_vit"][j].append(t["noite"])
                        G["tent_vit"][j].append(sum(1 for u in st["tent"] if u["f"] == t["f"] and not u["caca"] and u["k"] <= t["k"]))
                        loc["vit"] += 1
                        loc["pis"] += 1 if t["pistas"] > 0 else 0
            for kk in ("aw", "ww", "melhor", "npc", "abre"):
                G.setdefault(kk, [])
                G[kk] += loc[kk]
            for j in range(2):
                G["n20"][j] += loc["n20"][j]
                G["wk"][j] += loc["wk"][j]
                G["ch1"][j] += loc["ch1"][j]
                G["chd"][j] += loc["chd"][j]
            G["pis"] += loc["pis"]
            G["vit"] += loc["vit"]
            a, k, cps = key.split("|")
            print("| %s %s %s/s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %d de %d |" % (
                f8.NOME[a], f8.NOME_P[(a, int(k))], cps, _f(_q(loc["abre"])),
                *[("nunca" if _q(loc["wk"][j]) == 99 else _f(_q(loc["wk"][j]))) for j in range(2)],
                "/".join("%d" % v for v in loc["n20"]), _f(_q(loc["aw"])), _f(_q(loc["ww"])),
                " / ".join(("%.0f%%" % (100 * _q(loc["ch1"][j]))) if loc["ch1"][j] else "-" for j in range(2)),
                ("%.0f%%" % (100 * _q(loc["melhor"]))) if _q(loc["melhor"]) is not None else "-", _f(_q(loc["npc"])),
                " / ".join(("%.0f%% (%d)" % (100 * sum(loc["chd"][j]) / len(loc["chd"][j]), len(loc["chd"][j]))) if loc["chd"][j] else "-"
                           for j in range(2)), loc["pis"], loc["vit"]), flush=True)
        N = max(1, G["n"])
        print("- TODAS (%d linhagens): abre na campanha %s (p25 %s, p75 %s); nunca ate a 20a: w1 %.0f%%, w2 %.0f%%" % (
            G["n"], _f(_q(G["abre"])), _f(_q(G["abre"], .25)), _f(_q(G["abre"], .75)), 100 * G["n20"][0] / N, 100 * G["n20"][1] / N))
        print("- 1a vitoria (campanha, med; p25-p75): w1 %s (%s-%s), w2 %s (%s-%s); abre->w1 %s (p75 %s); w1->w2 %s (p75 %s)" % (
            *[_f(_q(G["wk"][j], q)) for j in range(2) for q in (None, .25, .75)], _f(_q(G["aw"])), _f(_q(G["aw"], .75)),
            _f(_q(G["ww"])), _f(_q(G["ww"], .75))))
        for j in range(2):
            if G["ch1"][j]:
                print("- %s: previa na 1a noite em que aparece med %.0f%% (p25 %.0f%%, p75 %.0f%%); soma do discipulo med %.0fB; local %s; noites "
                      "com ele no cartao ate vencer med %s (p75 %s); tentativas ate vencer med %s" % (
                          ids[j], 100 * _q(G["ch1"][j]), 100 * _q(G["ch1"][j], .25), 100 * _q(G["ch1"][j], .75), _q(G["soma1"][j]) / 1e9,
                          "/".join("%s %d" % (lc, G["loc1"][j].count(lc)) for lc in ("elite", "temple")),
                          _f(_q(G["noite_vit"][j])), _f(_q(G["noite_vit"][j], .75)), _f(_q(G["tent_vit"][j]))))
        print("- melhor previa na campanha em que a chave abre (med) %s; noites mundiais por campanha com a chave aberta: med %s (p25 %s, p75 %s)"
              % (("%.0f%%" % (100 * _q(G["melhor"]))) if _q(G["melhor"]) is not None else "-", _f(_q(G["npc"])), _f(_q(G["npc"], .25)),
                 _f(_q(G["npc"], .75))))
        print("- desafio por tentativa: w1 %s, w2 %s; vitorias com pista: %d de %d" % (
            *[("%.0f%% (%d)" % (100 * sum(G["chd"][j]) / len(G["chd"][j]), len(G["chd"][j]))) if G["chd"][j] else "-" for j in range(2)],
            G["pis"], G["vit"]))
    # noites no complexo/templo (todas as linhagens, depois do cinturao e do Ringue)
    S = {"elite": [], "temple": []}
    for res in TUDO.values():
        for x in res:
            for nn in x["noites"]:
                S[nn["loc"]].append((nn["dt"], nn["soma"]))
    for lc, v in S.items():
        if v:
            v.sort()
            print("- noites no %s: %d; minutos desde a chegada med %.1f; soma do discipulo p10 %.0fB, p25 %.0fB, med %.0fB, p75 %.0fB, p90 %.0fB" % (
                lc, len(v), med([a for a, _ in v]) / 60, pct([b for _, b in v], .1) / 1e9, pct([b for _, b in v], .25) / 1e9,
                med([b for _, b in v]) / 1e9, pct([b for _, b in v], .75) / 1e9, pct([b for _, b in v], .9) / 1e9))


def sec_chave(n, K):
    if os.environ.get("SIM_MERGE10"):
        TUDO = {}
        for c in os.environ["SIM_MERGE10"].split(","):
            with open(c, encoding="utf-8") as fh:
                TUDO.update(json.load(fh))
        relatorio(TUDO, K)
        return
    TUDO = {}
    for (a, k) in f8.COMBOS:
        for cps in b1._cps_l():
            TUDO["%s|%d|%d" % (a, k, cps)] = rodar_combo(a, k, cps, n, K)
            print("  ... %s %d %d/s feito" % (a, k, cps), flush=True)
            if os.environ.get("SIM_CACHE10"):
                with open(os.environ["SIM_CACHE10"], "w", encoding="utf-8") as fh:
                    json.dump(TUDO, fh)
    relatorio(TUDO, K)


# =================================================================== aproximacao
def _aprox_um(args):
    fid, perfil, s = args
    f = next(x for x in FIGW if x["id"] == fid)
    sustos, _, dur, vistos = rs.jogar_robo(perfil, 70000 + s, r2.cfg_aprox(f))
    return sustos, vistos, dur - rs.PREMIO_S


def sec_aprox(n):
    print("\n## Aproximacao da chave mundial (1 ocorrencia, ate %.0f s); %d partidas por perfil" % (r2.A2["approach_s"], n))
    print("| vilao | perfil | SUSTO | VISTO | TEMPO | duracao med (p90) |")
    print("|---|---|---|---|---|---|")
    with Pool(f8._proc()) as pool:
        for f in FIGW:
            for perfil in ("atento", "medio", "distraido"):
                res = pool.map(_aprox_um, [(f["id"], perfil, s) for s in range(n)], chunksize=50)
                su = sum(r[0] for r in res) / n
                vi = sum(r[1] for r in res) / n
                print("| %s | %s | %.0f%% | %.0f%% | %.0f%% | %.1f s (%.1f) |" % (f["id"], perfil, 100 * su, 100 * vi, 100 * (1 - su - vi),
                                                                         med([r[2] for r in res]), pct([r[2] for r in res], .9)), flush=True)


# =================================================================== exportar
def sec_exportar():
    """tests/data/fase10a_casos.json: lutas exatas contra os 2 da chave (sem arte + 6 combinacoes) com 0, 1 e 2 pistas, 3 tamanhos de
    jogador, todas as taticas, semente 77 (win, ko, t_ko, pct) e a previa de 200 sementes. O motor e o de sempre: o teste confere a
    passiva afrouxada pelas pistas (com_pistas) e a regra do desafio."""
    b1._init_w("boxing", 1, True)
    r2.RL = f5.DADOS[0].c["round_length"]
    casos = []
    for (a, k) in [(None, 0)] + list(f8.COMBOS):
        R = f8.regras(a, k) if a else f8.regras(None, 0)
        for f0 in FIGW:
            for npis in range(CLUES["max"] + 1):
                f = magno_agil(f0, npis)
                adv = r2.adv_de(f)
                soma = f0["strength"] + f0["agility"] + f0["endurance"]
                for m in (0.8, 1.0, 1.25):
                    jog = (0.3 * soma * m, 0.3 * soma * m, 0.4 * soma * m)
                    for t in R.tac_ids:
                        r = R.lutar(jog, adv, t, 77)
                        casos.append({"art": a or "", "passive": k, "fighter": f0["id"], "clues": npis, "player": list(jog), "tactic": t,
                                      "seed": 77, "opp": [f["strength"], f["agility"], f["endurance"]], "win": bool(r["win"]), "ko": bool(r["ko"]), "t_ko": r["t_ko"], "pct": list(r["pct"]),
                                      "challenge": bool(r2.desafio(f, r, False)), "chance_200": R.chance(jog, adv, t, 200),
                                      "passive_used": f["passive"]})
    p = os.path.join(RAIZ, "tests", "data", "fase10a_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump({"_doc": "Fase 10a (docs/fases/fase10a-design.md). Gerado por tools/sim/fase10a_sim.py exportar a partir de "
                           "data/ronda.json -> nights.world. Jogador = (0,3; 0,3; 0,4) x soma do vilao x m. opp = atributos do vilao COM as pistas (B3: agilidade do Magno x (1 - agility_cut x pistas); a forca tem +1e-3 por pista so para a chave do simulador, ignore).", "clues": CLUES,
                   "casos": casos}, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d casos)" % (p, len(casos)))


# =================================================================== B3 do QA: o Magno precisa SE MOSTRAR em quase toda luta
VIS = {}


def _b3_um(R, jog, f, n=200, cedo=2.5):
    """Melhor tatica: vitoria, duracao media, % de lutas com >= 1 esquiva DELE (sumico) ate `cedo` s e em qualquer hora, % com SUMIU! da
    trava, 1a esquiva dele (mediana)."""
    bt, p, pd, out = r2.melhor(R, jog, f, n)
    adv = r2.adv_de(f)
    dur, cedo_n, alg, blk, t1, vis_n, vis1 = [], 0, 0, 0, [], [], []
    for s in range(1, n + 1):
        r = R.lutar(jog, adv, bt, s, registro=True)
        dur.append(r["t_ko"] if r["ko"] else r["t"])
        es = [e["t"] for e in r["ev"] if e["who"] == 0 and e["type"] == "dodge"]
        cedo_n += 1 if any(t <= cedo for t in es) else 0
        alg += 1 if es else 0
        if es:
            t1.append(es[0])
        blk += 1 if r.get("bloqueios", 0) > 0 else 0
        # regra B3 (so tela): 1o ataque DELE = sumico; depois 1 a cada `trick_every`; toda esquiva dele = sumico
        atq = [e["t"] for e in r["ev"] if e["who"] == 1]
        cada = int(f.get("signal", {}).get("trick_every", 3))
        vis = sorted(set([t for i, t in enumerate(atq) if i % cada == 0] + es))
        vis_n.append(len(vis))
        vis1.append(vis[0] if vis else None)
    vv = [x for x in vis1 if x is not None]
    VIS.update({"com": len(vv) / n, "media": sum(vis_n) / n, "t1": med(vv) if vv else None, "t1_max": max(vv) if vv else None})
    return p, pd, sum(dur) / n, cedo_n / n, alg / n, blk / n, (med(t1) if t1 else None)


def sec_b3():
    b1._init_w("boxing", 1, True)
    r2.RL = f5.DADOS[0].c["round_length"]
    with open(os.path.join(AQUI, "fase9b_vetores.json"), encoding="utf-8") as fh:
        V = json.load(fh)
    fat = float(os.environ.get("SIM_B3_FAT", "1.6"))   # a noite mediana do complexo = vetor do Piao x 1,6 (~110B)
    formas = [tuple(float(y) for y in x.split("/")) for x in os.environ.get("SIM_B3_FORMAS", "%g/%g/%g" % tuple(FIGW[0][c] / (FIGW[0]["strength"] + FIGW[0]["agility"] + FIGW[0]["endurance"]) for c in ("strength", "agility", "endurance"))).split(";")]
    somas = [float(x) * 1e9 for x in os.environ.get("SIM_B3_SOMAS", "%g" % ((FIGW[0]["strength"] + FIGW[0]["agility"] + FIGW[0]["endurance"]) / 1e9)).split(",")]
    cortes = [float(x) for x in os.environ.get("SIM_B3_CORTE", "-1").split(",")]   # -1 = o do dado
    f0 = FIGW[0]
    print("\n## B3: Magno na noite mediana do complexo (vetor opp_mun_2 x %.1f), melhor tatica, 200 sementes" % fat)
    print("| forma F/A/R | soma | corte de agilidade por pista | combinacao | previa 0 / 1 / 2 pistas | duracao media (s) | luta com sumico ate 2,5 s | "
          "com sumico | com SUMIU! da trava | 1a esquiva dele (med, s) | desafio (0 pistas) | regra B3: lutas com sumico visivel; por luta; 1o (med/max, s) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|")
    for fo in formas:
        for S in somas:
            for corte in cortes:
                base = dict(f0, strength=S * fo[0], agility=S * fo[1], endurance=S * fo[2],
                            clue={"agility_cut": corte if corte >= 0 else float(f0.get("clue", {}).get("agility_cut", 0.0))})
                ps = []
                for (a, k) in f8.COMBOS:
                    R = f8.regras(a, k)
                    jog = tuple(x * fat for x in V["%s|%d|opp_mun_2" % (a, k)][:3])
                    linhas = [_b3_um(R, jog, magno_agil(base, n)) for n in range(CLUES["max"] + 1)]
                    p0 = _b3_um(R, jog, magno_agil(base, 0))   # de novo, para o VIS ser o de 0 pistas
                    ps.append(p0[0])
                    print("| %s | %.0fB | %g | %s %s | %s | %.1f | %.0f%% | %.0f%% | %.0f%% | %s | %.0f%% | %.0f%%; %.1f; %s/%s |" % (
                        "/".join("%g" % x for x in fo), S / 1e9, corte, f8.NOME[a], f8.NOME_P[(a, k)],
                        " / ".join("%.0f%%" % (100 * l[0]) for l in linhas), p0[2], 100 * p0[3], 100 * p0[4], 100 * p0[5],
                        "-" if p0[6] is None else "%.1f" % p0[6], 100 * p0[1],
                        100 * VIS["com"], VIS["media"], "-" if VIS["t1"] is None else "%.1f" % VIS["t1"],
                        "-" if VIS["t1_max"] is None else "%.1f" % VIS["t1_max"]), flush=True)
                print("| | | | **mediana das 6** | **%.0f%%** (%.0f-%.0f%%) | | | | | | | |" % (100 * med(ps), 100 * min(ps), 100 * max(ps)))


def main():
    secs = sys.argv[1:] or ["sonda"]
    if "b3" in secs:
        sec_b3()
    if "sonda" in secs:
        sec_sonda()
    if "aprox" in secs:
        sec_aprox(int(os.environ.get("SIM_NAP", "300")))
    if "chave" in secs:
        sec_chave(int(os.environ.get("SIM_N10", "3")), int(os.environ.get("SIM_K10", "20")))
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
