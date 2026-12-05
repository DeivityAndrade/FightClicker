"""Simulacao da Fase 8b4 (Ringue da Lua: o campeao). Design: docs/fases/fase8b4-design.md. Valores: data/ronda.json -> nights.ringue
(fighters[2] = opp_ringue_campeao, o Acougueiro).

Roda em cima do fase8b3_sim.py (que roda em cima do 8b2/8b1/P1d). So ACRESCENTA um robo da chave INTEIRA (Lobo -> Vampiro -> campeao),
com varias TRILHAS na mesma carreira (o Ringue e observador: congela o jogo e nao da economia, entao a carreira e a mesma em todas):
  trilha = (limiar da lenda 6 do robo, escala do Vampiro, campeao F/A/R, passiva, desafio).
Regra do robo (a mesma da 8b3): com o Ringue aberto, luta com o proximo degrau se a previa (200 sementes, melhor tatica) >= 0,5; depois
de vencer tudo, volta pelo DESAFIO com a tatica de maior chance de desafio (vitoria >= 0,5 nela).

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase8b4_sim.py chave
  SIM_N3 (jogadores; 6), SIM_K3 (campanhas; 20), SIM_CPS, SIM_COMBOS, SIM_PROC, SIM_CACHE4=arquivo.json (grava),
  SIM_MERGE4="a.json,b.json" (so o relatorio), SIM_TRILHAS="L6:vesc:F,A,R:cw0.8;..." (padrao: as do design), SIM_BOSS_REQ=lenda=110.
  teto / exportar: ver o fase8b3_sim (teto = a mesma corrida; exportar = tests/data/fase8b4_casos.json, campeao).
"""
import json
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase8b3_sim as b3  # noqa: E402

b1, b2, f8, f5, r2, rs, P = b3.b1, b3.b2, b3.f8, b3.f5, b3.r2, b3.rs, b3.P
med, pct = b3.med, b3.pct
RAIZ = b3.RAIZ

with open(os.path.join(RAIZ, "data", "ronda.json"), encoding="utf-8") as _fh:
    _RG = json.load(_fh)["nights"]["ringue"]
_CP = next(f for f in _RG["fighters"] if f["id"] == "opp_ringue_campeao")
LOCKS = {"fast_hands": {"ko_per_streak": .5, "ko_cap": .5}, "counter_punch": {"ko_per_charge": .5, "ko_cap": .5},
         "submission": {"sub_base": .5, "sub_cap": .5}, "top_control": {"td_base": .5, "td_cap": .5},
         "shin": {"spin_ko": .5}, "thai_clinch": {"clinch_base": .7, "clinch_cap": .7}}
PAS_CP = _CP.get("passive") or {"id": "adv_acougueiro", "guard": {"rounds": 1, "taken_mult": 0.6}, "locks": LOCKS}
CH_CP = _CP.get("challenge") or {"type": "clean_win", "min_life": 0.8}
CP_FAR = (_CP.get("strength", 2.77e9), _CP.get("agility", 1.54e9), _CP.get("endurance", 3.39e9))

b3.TR.clear()   # desliga o robo da 8b3 (o daqui faz a chave inteira)
LOBO, VAMP = (dict(f) for f in b3.FIG)


def _trilhas():
    spec = os.environ.get("SIM_TRILHAS", "120:0.7:%g,%g,%g:cw0.8" % CP_FAR)
    out = []
    for item in spec.split(";"):
        l6, ve, far, ch = item.split(":")
        F, A, R = (float(x) for x in far.split(","))
        if F < 1e6:
            F, A, R = F * 1e9, A * 1e9, R * 1e9
        chd = {"type": "clean_win", "min_life": float(ch[2:])} if ch.startswith("cw") else {"type": "early_finish", "max_round": int(ch[2:])}
        ve = float(ve)
        v = dict(VAMP, strength=VAMP["strength"] / 0.7 * ve, agility=VAMP["agility"] / 0.7 * ve, endurance=VAMP["endurance"] / 0.7 * ve)
        c = dict(_CP, id="opp_ringue_campeao", strength=F, agility=A, endurance=R, passive=PAS_CP, challenge=chd)
        for f in (v, c):
            f8.PAS[(f["strength"], f["agility"], f["endurance"])] = f["passive"]
        out.append({"nome": item, "l6": int(l6), "lst": [LOBO, v, c]})
    return out


TRI = _trilhas()
_R4 = {}


def _zerar4():
    _R4.clear()
    _R4.update({"tr": [{"won": {}, "ch": {}, "tent": [], "abre": None, "disp": {}, "chega": None, "chega_k": None, "fim2": None}
                       for _ in TRI], "rng": random.Random(4242)})


_zerar4()
_zl_ant = r2._zerar_l


def _zerar_l(semente):
    _zl_ant(semente)
    _zerar4()
    _R4["rng"] = random.Random(semente * 89 + 7)


r2._zerar_l = _zerar_l
_noite3 = r2.Carreira2a._noite


def _noite(self):
    if not getattr(self, "_elt_feito", False) and b3._R3["nb"] is not None and self.arte and b3._boss_won():
        lenda = rs._ST["lenda"] + self.lenda_c
        jog = tuple(self.attr)
        rng = _R4["rng"]
        for i, T in enumerate(TRI):
            if lenda < T["l6"]:
                continue
            st = _R4["tr"][i]
            lst = T["lst"]
            if st["abre"] is None:
                st["abre"] = self.k
            prox = next((f for f in lst if not st["won"].get(f["id"])), None)
            if prox is not None:
                bt, p, pd, out = b3._melhor(self.R, jog, prox)
                st["disp"][prox["id"]] = st["disp"].get(prox["id"], 0) + 1
                if prox is lst[2] and st["chega"] is None:
                    st["chega"] = [p, pd, sum(jog), self.k]     # quem acabou de chegar ao campeao (1a noite com ele no cartao)
                if p < b3.LIM:
                    continue
                caca, f = False, prox
            else:
                f = next((x for x in lst if not st["ch"].get(x["id"])), None)
                if f is None:
                    continue
                _, _, _, out = b3._melhor(self.R, jog, f)
                tc = max(self.R.tac_ids, key=lambda t: (out[t][1], out[t][0]))
                if out[tc][0] < b3.LIM:
                    continue
                bt, p, pd = tc, out[tc][0], out[tc][1]
                caca = True
            r = self.R.lutar(jog, r2.adv_de(f), bt, rng.randrange(1 << 30) + 1000)
            ch = r2.desafio(f, r, False)
            st["tent"].append({"f": f["id"], "k": self.k, "p": p, "pd": pd, "win": bool(r["win"]), "ch": ch, "caca": caca,
                               "noite": st["disp"].get(f["id"], 0), "soma": sum(jog)})
            if r["win"] and not st["won"].get(f["id"]):
                st["won"][f["id"]] = self.k
            if ch:
                st["ch"][f["id"]] = self.k
    _noite3(self)


r2.Carreira2a._noite = _noite


def seq(args):
    d = b3.seq(args)
    return {"nb": d["nb"], "boss_win": d["boss_win"], "kmax": d["kmax"], "tr": _R4["tr"]}


def rodar_combo(arte, k, cps, n, K):
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(min(n, f8._proc()), initializer=b3._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


def _q(v, q=None):
    v = [x for x in v if x is not None]
    if not v:
        return None
    return pct(v, q) if q else med(v)


def _f(x):
    return "-" if x is None else ("%.0f" % x if abs(x - round(x)) < 1e-9 else "%.1f" % x)


def relatorio(TUDO, K):
    ids = ["opp_ringue_lobo", "opp_ringue_vampiro", "opp_ringue_campeao"]
    for i, T in enumerate(TRI):
        print("\n## Trilha %s (L6 %d; Vampiro %.2fB/%.2fB/%.2fB; campeao %.2fB/%.2fB/%.2fB, desafio %s)" % (
            T["nome"], T["l6"], *[x / 1e9 for x in (T["lst"][1]["strength"], T["lst"][1]["agility"], T["lst"][1]["endurance"])],
            *[x / 1e9 for x in (T["lst"][2]["strength"], T["lst"][2]["agility"], T["lst"][2]["endurance"])], T["lst"][2]["challenge"]))
        print("| linha | abre (camp.) | Lobo 1a vit (camp.) | Vampiro | campeao | nunca ate 17: L/V/C | nunca ate 20: L/V/C | Lobo->Vamp | Vamp->Camp | "
              "previa do campeao quem chega (med) | desafio C por tentativa |")
        print("|---|---|---|---|---|---|---|---|---|---|---|")
        G = {"n": 0, "n17": [0, 0, 0], "n20": [0, 0, 0], "lv": [], "vc": [], "chega": [], "chega_s": [], "chC": [], "chV": [], "chL": [],
             "wk": [[], [], []], "abre": [], "chega_lin": {}, "chC_soma": [], "c_won_ch": 0, "c_won": 0}
        for key, res in sorted(TUDO.items()):
            n = len(res)
            loc = {"n17": [0, 0, 0], "n20": [0, 0, 0], "wk": [[], [], []], "lv": [], "vc": [], "chega": [], "chC": [], "abre": []}
            for x in res:
                st = x["tr"][i]
                G["n"] += 1
                if st["abre"] is not None:
                    loc["abre"].append(st["abre"])
                wk = [st["won"].get(f) for f in ids]
                for j in range(3):
                    if wk[j] is None or wk[j] > 17:
                        loc["n17"][j] += 1
                    if wk[j] is None or wk[j] > 20:
                        loc["n20"][j] += 1
                    loc["wk"][j].append(wk[j] if wk[j] is not None else 99)
                if wk[0] and wk[1]:
                    loc["lv"].append(wk[1] - wk[0])
                if wk[1] and wk[2]:
                    loc["vc"].append(wk[2] - wk[1])
                if st["chega"]:
                    loc["chega"].append(st["chega"][0])
                    G["chega_s"].append(st["chega"][2])
                for t in st["tent"]:
                    if t["f"] == ids[2]:
                        loc["chC"].append(1 if t["ch"] else 0)
                        G["chC_soma"].append((t["soma"], t["ch"]))
                    elif t["f"] == ids[1]:
                        G["chV"].append(1 if t["ch"] else 0)
                    else:
                        G["chL"].append(1 if t["ch"] else 0)
                if st["won"].get(ids[2]):
                    G["c_won"] += 1
                    G["c_won_ch"] += 1 if st["ch"].get(ids[2]) else 0
            for j in range(3):
                G["n17"][j] += loc["n17"][j]
                G["n20"][j] += loc["n20"][j]
                G["wk"][j] += loc["wk"][j]
            G["lv"] += loc["lv"]
            G["vc"] += loc["vc"]
            G["chega"] += loc["chega"]
            G["chC"] += loc["chC"]
            G["abre"] += loc["abre"]
            a, k, cps = key.split("|")
            print("| %s %s %s/s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (
                f8.NOME[a], f8.NOME_P[(a, int(k))], cps, _f(_q(loc["abre"])),
                *[_f(_q(loc["wk"][j])) if _q(loc["wk"][j]) != 99 else "nunca" for j in range(3)],
                "/".join("%d" % v for v in loc["n17"]), "/".join("%d" % v for v in loc["n20"]),
                _f(_q(loc["lv"])), _f(_q(loc["vc"])), ("%.0f%%" % (100 * _q(loc["chega"]))) if loc["chega"] else "-",
                ("%.0f%% (%d)" % (100 * sum(loc["chC"]) / len(loc["chC"]), len(loc["chC"]))) if loc["chC"] else "-"), flush=True)
        N = max(1, G["n"])
        print("- TODAS (%d linhagens): nunca ate a 17a: Lobo %.0f%%, Vampiro %.0f%%, campeao %.0f%%; nunca ate a 20a: %.0f%% / %.0f%% / %.0f%%" % (
            G["n"], *[100 * v / N for v in G["n17"]], *[100 * v / N for v in G["n20"]]))
        print("- 1a vitoria (campanha, med; p25-p75): Lobo %s (%s-%s), Vampiro %s (%s-%s), campeao %s (%s-%s)" % tuple(
            _f(_q(G["wk"][j], q)) for j in range(3) for q in (None, .25, .75)))
        print("- distancia Lobo->Vampiro %s camp. (p25 %s, p75 %s); Vampiro->campeao %s (p25 %s, p75 %s)" % (
            _f(_q(G["lv"])), _f(_q(G["lv"], .25)), _f(_q(G["lv"], .75)), _f(_q(G["vc"])), _f(_q(G["vc"], .25)), _f(_q(G["vc"], .75))))
        if G["chega"]:
            print("- previa do campeao na 1a noite em que ele aparece (quem acabou de chegar): med %.0f%%, p25 %.0f%%, p75 %.0f%%; soma do discipulo "
                  "med %.2fB (p25 %.2fB, p75 %.2fB)" % (100 * _q(G["chega"]), 100 * _q(G["chega"], .25), 100 * _q(G["chega"], .75),
                                                       _q(G["chega_s"]) / 1e9, _q(G["chega_s"], .25) / 1e9, _q(G["chega_s"], .75) / 1e9))
        print("- desafio por tentativa: Lobo %.0f%% (%d), Vampiro %.0f%% (%d), campeao %.0f%% (%d); campeao vencido com o desafio cumprido "
              "ate o fim: %d de %d" % (
                  100 * sum(G["chL"]) / max(1, len(G["chL"])), len(G["chL"]), 100 * sum(G["chV"]) / max(1, len(G["chV"])), len(G["chV"]),
                  100 * sum(G["chC"]) / max(1, len(G["chC"])), len(G["chC"]), G["c_won_ch"], G["c_won"]))


def sec_chave(n, K):
    if os.environ.get("SIM_MERGE4"):
        TUDO = {}
        for c in os.environ["SIM_MERGE4"].split(","):
            with open(c, encoding="utf-8") as fh:
                TUDO.update(json.load(fh))
        relatorio(TUDO, K)
        return
    TUDO = {}
    for (a, k) in f8.COMBOS:
        for cps in b1._cps_l():
            TUDO["%s|%d|%d" % (a, k, cps)] = rodar_combo(a, k, cps, n, K)
            print("  ... %s %d %d/s feito" % (a, k, cps), flush=True)
    if os.environ.get("SIM_CACHE4"):
        with open(os.environ["SIM_CACHE4"], "w", encoding="utf-8") as fh:
            json.dump(TUDO, fh)
    relatorio(TUDO, K)


def main():
    secs = sys.argv[1:] or ["chave"]
    if "chave" in secs:
        sec_chave(int(os.environ.get("SIM_N3", "6")), int(os.environ.get("SIM_K3", "20")))
    if "teto" in secs:
        b2.sec_teto()


if __name__ == "__main__":
    main()
