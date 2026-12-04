"""Simulacao da Fase 8b3 (Ringue da Lua: a chave). Design: docs/fases/fase8b3-design.md. Valores: data/ronda.json -> nights.ringue
e legend.levels[5] (lenda nivel 6).

Roda em cima do fase8b2_sim.py (base p1d: o jogo de hoje com a liga nacional, o complexo e a regiao ELITE; Ronda 1, brigas e Apagao
ligados, robo medio na Ronda, briga/chefe com >= 50%). So ACRESCENTA:
  1. regra da 8b2 (revisao): o capuz NAO aparece no complexo (local elite) -> nenhuma noite na estadia do complexo;
  2. o Ringue e um OBSERVADOR: a noite do Ringue congela o jogo e nao da nada de economia; a lenda dele (1 a 4) chega depois de todos
     os limiares que abrem alguma coisa (a lenda 6 e uma das 3 travas). Por isso a carreira e a mesma com e sem o Ringue (criterio 12
     por construcao) e cada escala de SIM_RG_ESC tem o seu robo, na MESMA carreira (como o 'chefe' da 2a2);
  3. robo do Ringue: com o Ringue aberto (lenda >= L6, Apagao vencido, cinturao nacional na linhagem, fora do complexo), briga com
     o proximo degrau se a previa (200 sementes, melhor tatica) der >= SIM_LIM2A (0,5); depois de vencer os 2, volta pelo cartao
     DESAFIO com a tatica de maior chance de desafio (vitoria >= 0,5 nela). SUSTO na aproximacao com a chance do perfil medio.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase8b3_sim.py [secao ...]
Secoes:
  chave    campanhas de verdade: lenda por campanha depois do 1o cinturao nacional, quando o Ringue abriria com cada limiar de
           SIM_L6S, Apagao (D9: abre / 1a vitoria / vence na 1a noite aberta), e a chave por escala (abre, 1a vitoria do Lobo e do
           Vampiro, noites ate vencer, vence na 1a noite, nunca, desafio por tentativa, atributos no fim da chave para a 8b4).
           SIM_CACHE3=arquivo grava os resultados (json) para rodar 'relatorio' de novo sem simular.
  aprox    aproximacao dos 2 do Ringue (SUSTO / VISTO / TEMPO por perfil).
  teto     o teto da 8b2 (ronda2a teto com a liga nacional e a ELITE cheia), com os remendos daqui (criterio 13).
  exportar tests/data/fase8b3_casos.json (lutas exatas contra os 2 do Ringue, previa de 200 sementes, destrave).
Alavancas: SIM_L6 (limiar da lenda 6 do robo; padrao = data), SIM_L6S ("120,130,..." so para a tabela de abertura), SIM_RG_ESC
("1.0"; varias = sondas, escala sobre os atributos dos 2), SIM_RG="lobo=F,A,R;vampiro=F,A,R", SIM_BOSS_REQ="lenda=110" (Apagao,
via polimento1d_sim), SIM_N3 (jogadores; 8), SIM_K3 (campanhas; 16), SIM_CPS, SIM_COMBOS, SIM_PROC.
"""
import json
import math
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase8b2_sim as b2  # noqa: E402  (8b2 + 8b1 + a pilha do P1d ao importar)

b1 = b2.b1
f4, f5, f8 = b2.f4, b2.f5, b2.f8
P = b2.P
r2 = P.r2
rs = r2.rs
med, pct = f4.mediana, f4.pct
RAIZ = b2.RAIZ

# =================================================================== dados
with open(os.path.join(RAIZ, "data", "ronda.json"), encoding="utf-8") as _fh:
    _D = json.load(_fh)
RG = _D["nights"].get("ringue")
assert RG, "data/ronda.json sem nights.ringue"
LV = _D["legend"]["levels"]
L6 = int(os.environ.get("SIM_L6", str(LV[5] if len(LV) > 5 else 140)))
L6S = [int(x) for x in os.environ.get("SIM_L6S", "100,110,120,130,140,150,160,180").split(",")]
FIG = [dict(f) for f in RG["fighters"] if not f.get("hidden") and f["id"] != "opp_ringue_campeao"]  # 8b4: o campeao e do fase8b4_sim
if os.environ.get("SIM_RG"):
    for item in os.environ["SIM_RG"].split(";"):
        i, v = item.split("=")
        F, A, R = (float(x) for x in v.split(","))
        next(f for f in FIG if f["id"].endswith(i)).update(strength=F, agility=A, endurance=R)
if os.environ.get("SIM_RG_CH"):   # "lobo=early_finish:2;vampiro=clean_win:0.7"
    for item in os.environ["SIM_RG_CH"].split(";"):
        i, v = item.split("=")
        t, x = v.split(":")
        f = next(f for f in FIG if f["id"].endswith(i))
        f["challenge"] = dict(f["challenge"], type=t, **({"max_round": int(x)} if t != "clean_win" else {"min_life": float(x)}))
ESC = [float(x) for x in os.environ.get("SIM_RG_ESC", "1.0").split(",")]
TR = []   # trilhas: por escala, os 2 lutadores escalados
for m in ESC:
    lst = []
    for f in FIG:
        g = dict(f, esc=m, strength=f["strength"] * m, agility=f["agility"] * m, endurance=f["endurance"] * m)
        lst.append(g)
        f8.PAS[(g["strength"], g["agility"], g["endurance"])] = f["passive"]
    TR.append(lst)
LIM = r2.LIM
NCH = 200
_R3 = {}
APROX3 = {}


def _zerar3():
    _R3.clear()
    _R3.update({"nb": None, "noites": [], "tr": [{"won": {}, "ch": {}, "tent": [], "abre": None, "abre_p": None, "fim_attr": None}
                                                 for _ in TR], "rng": random.Random(12345)})


_zerar3()
_zl_ant = r2._zerar_l


def _zerar_l(semente):
    _zl_ant(semente)
    _zerar3()
    _R3["rng"] = random.Random(semente * 97 + 13)


r2._zerar_l = _zerar_l


def _desafio(f, r, susto):
    return r2.desafio(f, r, susto)


def _melhor(R, jog, f):
    return r2.melhor(R, jog, f, NCH)


def _boss_won():
    t = r2._L.get("chefe_t")
    return bool(t) and any(x["win"] for x in t[0])


# =================================================================== a noite
_noite_ant = r2.Carreira2a._noite


def _noite(self):
    if getattr(self, "_elt_feito", False):
        return                      # 8b2 (revisao): o capuz nao aparece no complexo
    lenda = rs._ST["lenda"] + self.lenda_c
    bw = _boss_won()
    nb = _R3["nb"] is not None
    if nb:
        _R3["noites"].append((self.k, lenda, bw, sum(self.attr)))
    if nb and bw and lenda >= L6 and self.arte:
        jog = tuple(self.attr)
        rng = _R3["rng"]
        for i, lst in enumerate(TR):
            st = _R3["tr"][i]
            if st["abre"] is None:
                st["abre"] = self.k
                st["abre_p"] = [_melhor(self.R, jog, f)[1] for f in lst]
            prox = next((f for f in lst if not st["won"].get(f["id"])), None)
            if prox is not None:
                bt, p, pd, out = _melhor(self.R, jog, prox)
                st.setdefault("disp", {}).setdefault(prox["id"], 0)
                st["disp"][prox["id"]] += 1
                if p < LIM:
                    continue
                caca = False
                f = prox
            else:
                f = next((x for x in lst if not st["ch"].get(x["id"])), None)
                if f is None:
                    continue
                bt0, p0, pd0, out = _melhor(self.R, jog, f)
                tc = max(self.R.tac_ids, key=lambda t: (out[t][1], out[t][0]))
                if out[tc][0] < LIM:
                    continue
                bt, p, pd = tc, out[tc][0], out[tc][1]
                caca = True
            susto = rng.random() < APROX3.get(f["id"], 0.0)
            r = self.R.lutar(jog, r2.adv_de(f), bt, rng.randrange(1 << 30) + 1000)
            ch = _desafio(f, r, susto)
            st["tent"].append({"f": f["id"], "k": self.k, "p": p, "pd": pd, "win": bool(r["win"]), "ch": ch, "caca": caca,
                               "noite": st.get("disp", {}).get(f["id"], 0), "abre": st["abre"]})
            if r["win"] and not st["won"].get(f["id"]):
                st["won"][f["id"]] = self.k
                if f is lst[-1]:
                    st["fim_attr"] = list(jog)
            if ch:
                st["ch"][f["id"]] = self.k
    _noite_ant(self)


r2.Carreira2a._noite = _noite

_rodar_ant = r2.Carreira2a.rodar


def _rodar(self):
    r = _rodar_ant(self)
    if getattr(self, "_r3_feito", False):
        return r
    self._r3_feito = True
    if _R3["nb"] is None and b1.CHAMP_ID in [o["id"] for o in self.R.opp[:self.vitorias]]:
        _R3["nb"] = self.k
    return r


r2.Carreira2a.rodar = _rodar


def _init_w(arte, k, on=True):
    b1._init_w(arte, k, on)
    APROX3.clear()
    for f in FIG:
        APROX3[f["id"]] = sum(rs.jogar_robo("medio", 93000 + s, r2.cfg_aprox(f))[0] for s in range(300)) / 300.0


def seq(args):
    recs, camp, est, cs = b2.seq(args)
    L = recs[0].get("_L8", {}) if recs else {}
    t = L.get("chefe_t") or [[]]
    w = next((x for x in t[0] if x["win"]), None)
    fim_lenda = {}
    ac = 0
    for k, n, g in rs._ST["rondas"]:
        ac += g
        fim_lenda[k] = ac
    return {"nb": _R3["nb"], "noites": list(_R3["noites"]), "tr": _R3["tr"], "fim_lenda": fim_lenda,
            "boss_open": (L.get("boss_open_k") or [None])[0], "boss_win": w["k"] if w else None, "boss_noite": w["noite"] if w else None,
            "kmax": max((r["k"] for r in recs), default=0)}


def rodar_combo(arte, k, cps, n, K):
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=_init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


# =================================================================== medidas
def _fk(x):
    return "-" if x is None else (("%.0f" % x) if abs(x - round(x)) < 1e-9 else ("%.1f" % x))


def _q(v, q=None):
    v = [x for x in v if x is not None]
    if not v:
        return None
    return pct(v, q) if q else med(v)


def sec_chave(n, K):
    cache = os.environ.get("SIM_CACHE3", "")
    if os.environ.get("SIM_MERGE3"):      # "a.json,b.json": junta caches (rodadas em pedacos) e so faz o relatorio
        TUDO = {}
        for c in os.environ["SIM_MERGE3"].split(","):
            with open(c, encoding="utf-8") as fh:
                TUDO.update(json.load(fh))
        relatorio(TUDO, K)
        return
    if cache and os.path.exists(cache) and os.environ.get("SIM_REUSE3") == "1":
        with open(cache, encoding="utf-8") as fh:
            TUDO = json.load(fh)
    else:
        TUDO = {}
        for (a, k) in f8.COMBOS:
            for cps in b1._cps_l():
                TUDO["%s|%d|%d" % (a, k, cps)] = rodar_combo(a, k, cps, n, K)
                print("  ... %s %d %d/s feito" % (a, k, cps), flush=True)
        if cache:
            with open(cache, "w", encoding="utf-8") as fh:
                json.dump(TUDO, fh)
    relatorio(TUDO, K)


def relatorio(TUDO, K):
    print("\n## Ringue da Lua: L6 do robo %d; Apagao legend_min %s; escalas %s; lutadores %s" % (
        L6, P.P1D["chefe"]["lenda"], ESC, [(f["id"], f["strength"] / 1e9, f["agility"] / 1e9, f["endurance"] / 1e9, f["passive"]["id"],
                                            f["challenge"]) for f in FIG]))
    print("\n### A) Lenda e destrave (por linha; campanha do 1o cinturao nacional = N)")
    print("| combinacao | cps | 1o nacional N (med) | lenda no fim de N, N+1, N+2 (med) | Apagao abre / 1a vitoria (med) | Apagao vence na 1a noite aberta | "
          "Ringue abre, campanhas depois de N, por limiar " + "/".join(str(x) for x in L6S) + " (med; '-' = <50% abrem) |")
    print("|---|---|---|---|---|---|---|")
    G = {"lag": {x: [] for x in L6S}, "b1": [], "bo": [], "bw": [], "nb": [], "lagA": []}
    for key, res in TUDO.items():
        a, k, cps = key.split("|")
        nbs = [x["nb"] for x in res if x["nb"]]
        fl = [[x["fim_lenda"].get(str(x["nb"] + d), x["fim_lenda"].get(x["nb"] + d)) if x["nb"] else None for d in (0, 1, 2)] for x in res]
        bo = [x["boss_open"] for x in res]
        bw = [x["boss_win"] for x in res]
        b1n = [1 if x["boss_noite"] == 1 else 0 for x in res if x["boss_win"]]
        G["b1"] += b1n
        G["bo"] += [x for x in bo if x]
        G["bw"] += [x if x else 99 for x, o in zip(bw, bo) if o]
        G["nb"] += nbs
        lags = []
        for T in L6S:
            ll = []
            for x in res:
                if not x["nb"]:
                    continue
                ab = next((kk for kk, le, bwn, _ in x["noites"] if bwn and le >= T), None)
                ll.append((ab - x["nb"]) if ab is not None else 99)
            G["lag"][T] += ll
            m = _q(ll)
            lags.append(_fk(m) if m is not None and m < 99 else "-")
        print("| %s %s | %s/s | %s | %s | %s / %s | %.0f%% (%d) | %s |" % (
            f8.NOME[a], f8.NOME_P[(a, int(k))], cps, _fk(_q(nbs)),
            " / ".join(_fk(_q([v[d] for v in fl if v[d] is not None])) for d in range(3)),
            _fk(_q([x for x in bo if x])), _fk(_q([x for x in bw if x])), 100 * sum(b1n) / max(1, len(b1n)), len(b1n), " / ".join(lags)),
            flush=True)
    print("- Todas: 1o nacional %s; Apagao abre %s, 1a vitoria %s (contando quem nao venceu: 99), vence na 1a noite aberta %.0f%% (%d)" % (
        _fk(_q(G["nb"])), _fk(_q(G["bo"])), _fk(_q(G["bw"])), 100 * sum(G["b1"]) / max(1, len(G["b1"])), len(G["b1"])))
    for T in L6S:
        ll = G["lag"][T]
        print("  - limiar %d: Ringue abre N+%s (p25 %s, p75 %s); nunca ate a %d: %.0f%%; abre ja na N+1: %.0f%%" % (
            T, _fk(_q(ll)), _fk(_q(ll, .25)), _fk(_q(ll, .75)), K, 100 * sum(1 for x in ll if x >= 99) / max(1, len(ll)),
            100 * sum(1 for x in ll if x <= 1) / max(1, len(ll))))
    print("\n### A2) Atributos do discipulo nas noites (soma F+A+R, bilhoes), por N+d")
    print("| N+d | noites | soma med | p90 | maior da campanha (med) |")
    print("|---|---|---|---|---|")
    for d in range(0, 7):
        allv, mx = [], []
        for key, res in TUDO.items():
            for x in res:
                if not x["nb"]:
                    continue
                v = [s for kk, le, bwn, s in x["noites"] if kk == x["nb"] + d]
                allv += v
                if v:
                    mx.append(max(v))
        if allv:
            print("| N+%d | %d | %.2f | %.2f | %.2f |" % (d, len(allv), med(allv) / 1e9, pct(allv, .9) / 1e9, med(mx) / 1e9))
    print("\n### B) A chave, por escala (robo com o limiar %d)" % L6)
    for i, m in enumerate(ESC):
        print("\n#### escala %.2f: %s" % (m, ", ".join("%s %.2fB/%.2fB/%.2fB" % (f["id"], f["strength"] * m / 1e9, f["agility"] * m / 1e9,
                                                                               f["endurance"] * m / 1e9) for f in FIG)))
        print("| combinacao | cps | abre (N+, med) | previa na noite que abre: " + " / ".join(f["id"][11:] for f in FIG) +
              " (med) | 1a vitoria (campanhas depois de abrir, med; nunca) | noites abertas ate vencer (med) | vence na 1a noite | "
              "desafio por tentativa | desafio na 1a vitoria |")
        print("|---|---|---|---|---|---|---|---|---|")
        TOT = {f["id"]: {"lagw": [], "noite": [], "n1": [], "ch": [], "ch1": [], "nunca": 0, "tot": 0, "lagw_all": [], "linha": []} for f in FIG}
        AB = []
        FIMA = []
        for key, res in TUDO.items():
            a, k, cps = key.split("|")
            ab, pa = [], [[] for _ in FIG]
            loc = {f["id"]: {"lagw": [], "noite": [], "n1": [], "ch": [], "ch1": [], "nunca": 0, "tot": 0} for f in FIG}
            for x in res:
                st = x["tr"][i]
                if st["abre"] is None:
                    continue
                ab.append(st["abre"] - x["nb"])
                AB.append(st["abre"] - x["nb"])
                for j, p in enumerate(st["abre_p"]):
                    pa[j].append(p)
                if st["fim_attr"]:
                    FIMA.append(st["fim_attr"])
                prev_k = st["abre"]
                for f in FIG:
                    fid = f["id"]
                    d = loc[fid]
                    T = TOT[fid]
                    d["tot"] += 1
                    T["tot"] += 1
                    tw = [t for t in st["tent"] if t["f"] == fid]
                    w = next((t for t in tw if t["win"]), None)
                    for t in tw:
                        if not t["caca"] or True:
                            d["ch"].append(1 if t["ch"] else 0)
                            T["ch"].append(1 if t["ch"] else 0)
                    if w:
                        lw = w["k"] - (prev_k if prev_k is not None else st["abre"])
                        d["lagw"].append(lw)
                        T["lagw"].append(lw)
                        T["lagw_all"].append(lw)
                        d["noite"].append(w["noite"])
                        T["noite"].append(w["noite"])
                        d["n1"].append(1 if w["noite"] == 1 else 0)
                        T["n1"].append(1 if w["noite"] == 1 else 0)
                        d["ch1"].append(1 if w["ch"] else 0)
                        T["ch1"].append(1 if w["ch"] else 0)
                        prev_k = w["k"]
                        T["linha"].append((key, w["k"] - x["nb"]))
                    else:
                        d["nunca"] += 1
                        T["nunca"] += 1
                        T["lagw_all"].append(99)
                        prev_k = None
            if not ab:
                print("| %s %s | %s/s | nunca abre | | | | | | |" % (f8.NOME[a], f8.NOME_P[(a, int(k))], cps))
                continue
            print("| %s %s | %s/s | %s (%d de %d) | %s | %s | %s | %s | %s | %s |" % (
                f8.NOME[a], f8.NOME_P[(a, int(k))], cps, _fk(_q(ab)), len(ab), len(res),
                " / ".join("%.0f%%" % (100 * _q(p)) if p else "-" for p in pa),
                " / ".join("%s; %d" % (_fk(_q(loc[f["id"]]["lagw"])), loc[f["id"]]["nunca"]) for f in FIG),
                " / ".join(_fk(_q(loc[f["id"]]["noite"])) for f in FIG),
                " / ".join("%.0f%%" % (100 * sum(loc[f["id"]]["n1"]) / max(1, len(loc[f["id"]]["n1"]))) for f in FIG),
                " / ".join("%.0f%%" % (100 * sum(loc[f["id"]]["ch"]) / max(1, len(loc[f["id"]]["ch"]))) for f in FIG),
                " / ".join("%.0f%%" % (100 * sum(loc[f["id"]]["ch1"]) / max(1, len(loc[f["id"]]["ch1"]))) for f in FIG)), flush=True)
        for f in FIG:
            T = TOT[f["id"]]
            por_linha = {}
            for key, v in T["linha"]:
                por_linha.setdefault(key, []).append(v)
            lenta = max((med(v), kk) for kk, v in por_linha.items()) if por_linha else (None, "")
            print("- %s: abre N+%s; 1a vitoria %s campanhas depois do degrau anterior (p25-p75 %s-%s; com quem nao venceu %s); noites abertas "
                  "ate vencer %s (p75 %s); vence na 1a noite %.0f%%; nunca ate a %d: %d de %d (%.0f%%); desafio %.0f%% por tentativa (%d), %.0f%% na 1a "
                  "vitoria; linha mais lenta: N+%s (%s)" % (
                      f["id"], _fk(_q(AB)), _fk(_q(T["lagw"])), _fk(_q(T["lagw"], .25)), _fk(_q(T["lagw"], .75)),
                      _fk(_q(T["lagw_all"])), _fk(_q(T["noite"])), _fk(_q(T["noite"], .75)),
                      100 * sum(T["n1"]) / max(1, len(T["n1"])), K, T["nunca"], T["tot"], 100 * T["nunca"] / max(1, T["tot"]),
                      100 * sum(T["ch"]) / max(1, len(T["ch"])), len(T["ch"]), 100 * sum(T["ch1"]) / max(1, len(T["ch1"])),
                      _fk(lenta[0]), lenta[1]))
        if FIMA:
            print("- atributos do discipulo na noite em que vence o 2o degrau (para a 8b4): F %.2fB / A %.2fB / R %.2fB (med; soma med %.2fB, p25 %.2fB, p75 %.2fB)" % (
                med([v[0] for v in FIMA]) / 1e9, med([v[1] for v in FIMA]) / 1e9, med([v[2] for v in FIMA]) / 1e9,
                med([sum(v) for v in FIMA]) / 1e9, pct([sum(v) for v in FIMA], .25) / 1e9, pct([sum(v) for v in FIMA], .75) / 1e9))


# =================================================================== aproximacao
def _aprox_um(args):
    fid, perfil, s = args
    f = next(x for x in FIG if x["id"] == fid)
    sustos, _, dur, vistos = rs.jogar_robo(perfil, 70000 + s, r2.cfg_aprox(f))
    return sustos, vistos, dur - rs.PREMIO_S


def sec_aprox(n):
    print("\n## Aproximacao do Ringue (1 ocorrencia, ate %.0f s); %d partidas por perfil" % (r2.A2["approach_s"], n))
    print("| lutador | perfil | SUSTO | VISTO | TEMPO | duracao med (p90) |")
    print("|---|---|---|---|---|---|")
    with Pool(f8._proc()) as pool:
        for f in FIG:
            for perfil in ("atento", "medio", "distraido"):
                res = pool.map(_aprox_um, [(f["id"], perfil, s) for s in range(n)], chunksize=50)
                su = sum(r[0] for r in res) / n
                vi = sum(r[1] for r in res) / n
                print("| %s | %s | %.0f%% | %.0f%% | %.0f%% | %.1f s (%.1f) |" % (f["id"], perfil, 100 * su, 100 * vi, 100 * (1 - su - vi),
                                                                         med([r[2] for r in res]), pct([r[2] for r in res], .9)), flush=True)


# =================================================================== exportar
def sec_exportar():
    """tests/data/fase8b3_casos.json: lutas contra os 2 do Ringue (sem arte e 6 combinacoes) com SORTEIOS EXPLICITOS (a mesma lista
    de numeros e consumida pelo Python e pelo GDScript, golpe a golpe), no formato do ronda2a_casos.json. Atributos do jogador em 3
    tamanhos, todas as taticas, semente 77 (o Python sorteia com ela; o Godot recebe os `draws`)."""
    import types
    b1._init8b(True)
    r2.RL = f5.DADOS[0].c["round_length"]
    G = f8.f7c.Gravador
    shim = types.SimpleNamespace(Random=G)
    velhos = (f8.f3.random, f8.f7.random, f8.f7b.random)
    f8.f3.random = f8.f7.random = f8.f7b.random = shim
    f8.f7c.RNG = G
    fim = {"dano": "damage", "dano_dele": "damage", "pontos": "points", "nocaute": "knockout", "finalizacao": "submission",
           "chute_rodado": "spin_kick"}
    fim.update(f8.f7c.FINISH_JOGO)
    casos = []
    try:
        for (a, k) in [(None, 0)] + list(f8.COMBOS):
            R = f8.regras(a, k) if a else f8.regras(None, 0)
            for f in FIG:
                adv = r2.adv_de(f)
                for jog in ((2.0e9, 2.0e9, 4.0e9), (4.0e9, 4.0e9, 8.0e9), (8.0e9, 8.0e9, 16.0e9)):
                    for t in R.tac_ids:
                        r = R.lutar(jog, adv, t, 77, registro=True)
                        ev = [[e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0),
                               e.get("life_after", 0.0)] for e in r["ev"]]
                        casos.append({"arte": a or "", "passiva": k, "lutador": f["id"], "jog": list(jog), "tatica": t, "semente": 77,
                                      "draws": list(G.ultimo.sorteados), "win": bool(r["win"]), "ko": bool(r["ko"]),
                                      "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0, "t_end": r["t"], "pct": list(r["pct"]),
                                      "events": ev, "finish": fim[r.get("metodo", ("dano" if r["win"] else "dano_dele") if r["ko"] else "pontos")],
                                      "chance_200": R.chance(jog, adv, t, 200),
                                      "challenge_done": bool(r2.desafio(f, r, False))})
    finally:
        f8.f3.random, f8.f7.random, f8.f7b.random = velhos
        f8.f7c.RNG = random.Random
    destino = os.path.join(RAIZ, "tests", "data", "fase8b3_casos.json")
    with open(destino, "w", encoding="utf-8") as fh:
        json.dump({"_doc": "Fase 8b3: lutas contra os 2 do Ringue (sem arte e 6 combinacoes; nos 0). draws = todos os sorteios na ordem; "
                           "chance_200 = previa do Python (sementes 1..200); challenge_done = o desafio do lutador cumprido naquela luta. "
                           "Destrave: lenda >= legend.levels[5], Apagao vencido, cinturao nacional. Gerado por tools/sim/fase8b3_sim.py exportar.",
                   "l6": L6, "exatos": casos}, fh, ensure_ascii=False)
    print("gravado %s: %d casos" % (destino, len(casos)))


def main():
    secs = sys.argv[1:] or ["chave"]
    if "aprox" in secs:
        sec_aprox(int(os.environ.get("SIM_NA", "2000")))
    if "chave" in secs:
        sec_chave(int(os.environ.get("SIM_N3", "8")), int(os.environ.get("SIM_K3", "16")))
    if "teto" in secs:
        b2.sec_teto()
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
