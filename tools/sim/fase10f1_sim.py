"""Simulacao da Fase 10f1 (Chegar ao dojo no fim da realidade, local 6, o ultimo). Design: docs/fases/fase10f1-design.md.
Valores: data/dojo.json (quando o Programador gravar); ate la vale o PADRAO_DOJO daqui (os numeros do design §10.1).

Roda em cima do fase10e2_sim.py (pilha inteira + urso + PRENSA + Vigia + dono do torneio). So ACRESCENTA:
  1. na VITORIA sobre o dono do torneio (indice 21 -> 22, escada completa) o robo paga o MUDAR e vai para o DOJO: treino x32 (x a
     arvore), gerador novo do dojo + 4 reforcos (mesma regra dos reforcos do P1d); fica SIM_10F1_STINT s (padrao 1800) no dojo,
     comprando, e passa o posto;
  2. a VOLTA DA VITORIA: o pote do fim ganha floor(B x cap x (1 - 0,5^(s / meia_vida))), B = pote na chegada (congelado),
     s = segundos de sala no dojo (teto de s: end_s). Entra no pote como a escolinha (o legacy_bonus vem por cima, como sempre);
  3. medidas: dinheiro na vitoria, renda na chegada, 1o gerador novo, tempo morto, clique/renda, curva da renda e da volta da vitoria,
     o ponto em que passar o posto vira a melhor escolha (ritmo de Legado da linhagem com estadia S, para todo S), nada muda antes.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10f1_sim.py [secao ...]
Secoes:
  carreira   SIM_N10D (10) x SIM_K10D (24) x combinacoes (SIM_COMBOS "bjj:1,..."), 4/s, com o dojo: grava em SIM_10F1_OUT
  juntar     junta pastas (SIM_10F1_JUNTA="A;B") em SIM_10F1_OUT
  dojo       estadia: dinheiro, renda na chegada, 1o gerador, tempo morto, gerador/reforcos aos 5/10/15/30 min, clique/renda
  volta      a volta da vitoria: B, bonus aos 5/10/15/20/30 min, ritmo de Legado x S (estadia), S otimo por jogador, cruzamentos
             (SIM_10F1_CAP / SIM_10F1_HL trocam cap e meia-vida SO na conta, sem rodar de novo)
  grade      S* e ganho de ritmo para uma grade de (cap, meia-vida) (SIM_10F1_CAPS, SIM_10F1_HLS), so na conta
  ident      corridas do dojo x corridas sem dojo (SIM_10F1_BASE, padrao %TEMP%/f10e2_fin), mesmo jogador: igual ate a campanha da
             1a vitoria sobre o dono (inclusive, ate a vitoria)
  exportar   tests/data/fase10f1_casos.json (precos do gerador, producao com reforcos, reforcos, mudanca, mult do local, curva da volta)
Alavancas: SIM_10F1_MOVE="custo,mult", SIM_10F1_GEN="base,cresc,prod", SIM_10F1_UP="c1,c2,c3,c4", SIM_10F1_CAP, SIM_10F1_HL (s),
SIM_10F1_STINT (s), SIM_10F1_ON=0 (sem dojo = 10e2), SIM_N10D, SIM_K10D, SIM_10F1_S0, SIM_PROC.
"""
import copy
import json
import math
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10e2_sim as e2  # noqa: E402

m10, d1, f8, b1, b9, P = e2.m10, e2.d1, e2.f8, e2.b1, e2.b9, e2.P
c1 = d1.c1
b2, f4, f2 = b9.b2, b9.f4, b9.f2
med, pct, mm, NOME = e2.med, e2.pct, e2.mm, e2.NOME
RAIZ = e2.RAIZ
DONO_ID = e2.DONO_ID

# =================================================================== dados (PADRAO = design §10.1 ate o Programador gravar data/dojo.json)
PADRAO_DOJO = {
    "location_data": {"id": "dojo", "training_mult": 32.0, "apparatus_suffix": "_dojo", "fight_arena": "",
                      "move": {"id": "move_dojo", "cost": 1000000, "currency": "money", "requires": "secret_owner"}},
    "generators": [{"id": "dojo_compass", "location": "dojo", "base_cost": 1.0e13, "growth": 1.25, "production": 5.0e6,
                    "draw_thresholds": [1, 5, 12, 25]}],
    "crew_upgrades": [
        {"id": "compass_up_1", "generator": "dojo_compass", "need": 1, "cost": 2.5e13, "mult": 2},
        {"id": "compass_up_2", "generator": "dojo_compass", "need": 3, "cost": 7.5e13, "mult": 2},
        {"id": "compass_up_3", "generator": "dojo_compass", "need": 6, "cost": 2.0e14, "mult": 2},
        {"id": "compass_up_4", "generator": "dojo_compass", "need": 10, "cost": 6.0e14, "mult": 2},
    ],
    "victory_lap": {"cap_share": 0.75, "half_life_s": 300.0, "end_s": 2400.0, "hint_s": 600.0},
}


def carregar():
    p = os.path.join(RAIZ, "data", "dojo.json")
    if os.path.exists(p):
        with open(p, encoding="utf-8") as fh:
            T = json.load(fh)
    else:
        T = copy.deepcopy(PADRAO_DOJO)
    loc = T["location_data"]
    if os.environ.get("SIM_10F1_MOVE"):
        c, m = os.environ["SIM_10F1_MOVE"].split(",")
        loc["move"]["cost"], loc["training_mult"] = float(c), float(m)
    g = T["generators"][0]
    if os.environ.get("SIM_10F1_GEN"):
        b, cr, pr = (float(x) for x in os.environ["SIM_10F1_GEN"].split(","))
        g.update(base_cost=b, growth=cr, production=pr)
    if os.environ.get("SIM_10F1_UP"):
        for u, c in zip(T["crew_upgrades"], os.environ["SIM_10F1_UP"].split(",")):
            u["cost"] = float(c)
    V = T["victory_lap"]
    if os.environ.get("SIM_10F1_CAP"):
        V["cap_share"] = float(os.environ["SIM_10F1_CAP"])
    if os.environ.get("SIM_10F1_HL"):
        V["half_life_s"] = float(os.environ["SIM_10F1_HL"])
    return T


T10 = carregar()
LOC = T10["location_data"]
GEN = T10["generators"][0]
REFS = [{"id": u["id"], "gen": u["generator"], "need": u["need"], "cost": u["cost"], "mult": u["mult"]} for u in T10["crew_upgrades"]]
VL = T10["victory_lap"]
STINT = float(os.environ.get("SIM_10F1_STINT", "1800"))
ON = e2.ON4 and os.environ.get("SIM_10F1_ON", "1") == "1"

if ON:
    P.P1D["reforcos"] = [r for r in P.P1D["reforcos"] if r["id"] not in {x["id"] for x in REFS}] + REFS


# =================================================================== a volta da vitoria (formula exata; a mesma do jogo)
def volta(B, s, cap=None, hl=None, end=None):
    """Legado da volta da vitoria com s segundos de sala no dojo: floor(B x cap x (1 - 0,5^(min(s, end)/hl))); s >= end = teto exato."""
    cap = VL["cap_share"] if cap is None else cap
    hl = VL["half_life_s"] if hl is None else hl
    end = VL["end_s"] if end is None else end
    if s <= 0:
        return 0
    if s >= end:
        return int(math.floor(B * cap + 1e-9))
    return int(math.floor(B * cap * (1.0 - 0.5 ** (s / hl)) + 1e-9))


def ritmo_volta(B, s, cap=None, hl=None):
    """Legado por minuto da volta no segundo s (derivada; so para o HUD e para as contas)."""
    cap = VL["cap_share"] if cap is None else cap
    hl = VL["half_life_s"] if hl is None else hl
    return B * cap * math.log(2) / hl * 0.5 ** (s / hl) * 60.0


# =================================================================== multiplicador do local
_treino_loc_ant = P.pc._treino_loc


def _treino_loc10f(self):
    if getattr(self, "dj10", None) is not None:
        return float(LOC["training_mult"]) * (1.0 + self.b.get("gym_training_bonus", 0.0))
    return _treino_loc_ant(self)


P.pc._treino_loc = _treino_loc10f

# =================================================================== pote do fim: + volta da vitoria
_pote_ant = f4.Carreira4.pote


def _pote10f(self):
    p = _pote_ant(self)
    dj = self.__dict__.get("dj10")
    if dj is not None:
        p += volta(dj["B"], self.t - dj["t0"])
    return p


f4.Carreira4.pote = _pote10f


# =================================================================== a mudanca (na vitoria sobre o dono) e a estadia
def _mudar_dojo(self):
    custo = float(LOC["move"]["cost"])
    din = self.dinheiro
    if din + 1e-9 < custo:
        self.dj10_sem = din
        return
    B = _pote_ant(self)
    self.dinheiro -= custo
    gid = GEN["id"]
    a = self.foco()
    self.dj10 = {"t0": self.t, "B": B, "din": din, "lb": float(self.b.get("legacy_bonus", 0.0)),
                 "clique_t": self.valor_clique(a), "renda_t": self.renda_sem_mao(a), "total_t": b2._renda(self)}
    self.loc = _treino_loc10f(self)
    self.gens = list(self.gens) + [GEN]
    self.qtd[gid] = 0
    a = self.foco()
    st = self.__dict__.get("_p1d", {})
    self.dj10.update({"clique0": self.valor_clique(a), "renda0": self.renda_sem_mao(a), "total0": b2._renda(self), "saldo0": self.saldo,
                      "ev": [], "ev_ne": [], "sig": [b2._sig(self)], "gen1": None, "am": {}, "aulas0": st.get("aulas", 0)})


_tl_ant = P.r2.Carreira2a.talvez_lutar
MARCAS = (60, 120, 300, 600, 900, 1200, 1800)


def _talvez10f(self):
    v0 = self.vitorias
    _tl_ant(self)
    if not ON:
        return
    dj = self.__dict__.get("dj10")
    if dj is not None:
        s = b2._sig(self)
        dt = self.t - dj["t0"]
        if s != dj["sig"][0]:
            dj["ev"].append(dt)
            if s[0] == dj["sig"][0][0] or s[1:] != dj["sig"][0][1:]:       # algo alem de 1 unidade da equipe
                dj["ev_ne"].append(dt)
            dj["sig"][0] = s
        if dj["gen1"] is None and self.qtd.get(GEN["id"], 0) > 0:
            dj["gen1"] = dt
        for m in MARCAS:
            if dt >= m and str(m) not in dj["am"]:
                a = self.foco()
                st = self.__dict__.get("_p1d", {})
                dj["am"][str(m)] = [self.valor_clique(a), self.renda_sem_mao(a), self.qtd.get(GEN["id"], 0), b2._renda(self),
                                    len([x for x in st.get("refs", ()) if x in {r["id"] for r in REFS}]), st.get("aulas", 0)]
        return
    if self.vitorias > v0 and self.R.opp[self.vitorias - 1]["id"] == DONO_ID and getattr(self, "dj10_sem", None) is None:
        _mudar_dojo(self)


P.r2.Carreira2a.talvez_lutar = _talvez10f

_REG = {"dj": []}
_rodar_ant = P.r2.Carreira2a.rodar


def _rodar10f(self):
    if getattr(self, "_r10f", False):
        return _rodar_ant(self)
    self._r10f = True
    r = _rodar_ant(self)
    dj = self.__dict__.get("dj10")
    if ON and dj is not None:
        resta = dj["t0"] + STINT - self.t
        if resta > 0:
            self.fim = None
            self.t_max = self.t + resta
            b2._loop(self)
        self.fim = ("topo", self.t)
        a = self.foco()
        st = self.__dict__.get("_p1d", {})
        dur = self.t - dj["t0"]
        g_com = self.legado_ganho()                      # pote x (retire_share + belt share): a volta entra no pote, como a escolinha
        self.__dict__["dj10"] = None
        g_sem = self.legado_ganho()
        self.__dict__["dj10"] = dj
        bonus = volta(dj["B"], dur)
        mult = (g_com - g_sem) * (1.0 + dj["lb"]) / bonus if bonus > 0 else 0.0

        def gap(lst, ate):
            pts = [0.0] + sorted(x for x in lst if x <= ate) + [ate]
            return max(b - a_ for a_, b in zip(pts, pts[1:])) if ate > 0 else 0.0
        _REG["dj"].append({"k": self.k, "t0": dj["t0"], "dur": dur, "B": dj["B"], "lb": dj["lb"], "din": dj["din"],
                           "clique_t": dj["clique_t"], "renda_t": dj["renda_t"], "total_t": dj["total_t"],
                           "clique0": dj["clique0"], "renda0": dj["renda0"], "total0": dj["total0"], "saldo0": dj["saldo0"],
                           "gen1": dj["gen1"], "gap10": gap(dj["ev"], min(dur, 600.0)), "gap15": gap(dj["ev"], min(dur, 900.0)),
                           "gap30": gap(dj["ev"], dur), "gap10_ne": gap(dj["ev_ne"], min(dur, 600.0)),
                           "clique": self.valor_clique(a), "renda": self.renda_sem_mao(a), "total": b2._renda(self),
                           "gen": self.qtd.get(GEN["id"], 0), "am": dj["am"], "aulas0": dj["aulas0"], "aulas": st.get("aulas", 0),
                           "bonus": bonus, "mult": mult, "g_com": g_com, "g_sem": g_sem, "ultimo_ev": dj["ev"][-1] if dj["ev"] else None})
    elif ON and getattr(self, "dj10_sem", None) is not None:
        _REG["dj"].append({"k": self.k, "sem_dinheiro": True, "din": self.dj10_sem})
    return r


P.r2.Carreira2a.rodar = _rodar10f


def seq(args):
    _REG["dj"] = []
    recs, camp, info = m10.seq(args)
    return recs, camp, info, list(_REG["dj"])


# =================================================================== corridas
OUT = os.environ.get("SIM_10F1_OUT", os.path.join(os.environ.get("TEMP", "."), "fase10f1_corridas"))


def _rodar_linha(arte, k, n, K, s0):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(4, s0 + s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=d1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


def sec_carreira():
    n = int(os.environ.get("SIM_N10D", "10"))
    K = int(os.environ.get("SIM_K10D", "24"))
    s0 = int(os.environ.get("SIM_10F1_S0", "0"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        res = _rodar_linha(a, k, n, K, s0)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s" % nome, flush=True)


def sec_juntar():
    os.makedirs(OUT, exist_ok=True)
    pastas = os.environ["SIM_10F1_JUNTA"].split(";")
    for f in sorted(os.listdir(pastas[0])):
        if not f.endswith(".json"):
            continue
        tudo = []
        for p in pastas:
            fp = os.path.join(p, f)
            if os.path.exists(fp):
                with open(fp, encoding="utf-8") as fh:
                    tudo += json.load(fh)
        with open(os.path.join(OUT, f), "w", encoding="utf-8") as fh:
            json.dump(tudo, fh)
        print("- %s: %d jogadores" % (f, len(tudo)))


def carregar_corridas(pasta=None):
    pasta = pasta or OUT
    out = {}
    for f in sorted(os.listdir(pasta)):
        if f.endswith(".json"):
            a, k = f[:-5].split("@")
            with open(os.path.join(pasta, f), encoding="utf-8") as fh:
                out[(a, int(k))] = json.load(fh)
    return out


def _f(x):
    """Numero curto: 112.573 -> 113k; 4,2e11 -> 4.2e11; minutos e contagens pequenas ficam como estao."""
    if x is None:
        return "-"
    if abs(x) >= 1e6:
        return "%.2g" % x
    if abs(x) >= 1e4:
        return "%.0fk" % (x / 1000.0)
    if abs(x) >= 100:
        return "%.0f" % x
    return ("%.1f" % x).rstrip("0").rstrip(".")


# =================================================================== medidas
def sec_dojo():
    C = carregar_corridas()
    print("\n## Estadia no dojo (%.0f min; robo da 10e2). MUDAR $%s, x%s; gerador %s (%s, x%s, %s/s); reforcos %s" % (
        STINT / 60, f"{LOC['move']['cost']:,.0f}", LOC["training_mult"], GEN["id"], "%.3g" % GEN["base_cost"], GEN["growth"],
        "%.3g" % GEN["production"], [("%d" % r["need"], "%.3g" % r["cost"]) for r in REFS]))
    print("| combinacao | estadias (1a da linhagem) | sem dinheiro | dinheiro na vitoria (min; med) | renda total: templo -> dojo (med) | "
          "1o gerador (med; p90; max) | maior gap 10 min (med; p90; max) | so aparelho/reforco/loja 10 min (p90; max) | 15 min (p90; max) | "
          "30 min (p90; max) | gerador 5/10/15/30 (med) | reforcos 5/10/15/30 (med) | renda 15 / chegada; 30 / chegada (med) | "
          "1 clique / renda sem a mao: chegada -> 15 min (med; min) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    G = {"gap10": [], "gap15": [], "gen1": [], "ck": [], "din": []}
    for (a, k), res in sorted(C.items()):
        E = [e for pl in res for e in pl[3]]
        ok = [e for e in E if not e.get("sem_dinheiro")]
        prim = sum(1 for pl in res if pl[3] and not pl[3][0].get("sem_dinheiro"))
        if not ok:
            print("| %s | 0 |" % NOME[(a, k)])
            continue
        din = [e["din"] for e in E]
        g1 = [e["gen1"] if e["gen1"] is not None else STINT for e in ok]
        g10 = [e["gap10"] for e in ok]
        g10n = [e["gap10_ne"] for e in ok]
        g15 = [e["gap15"] for e in ok]
        g30 = [e["gap30"] for e in ok]

        def am(i, j):
            v = [e["am"][str(i)][j] for e in ok if str(i) in e["am"]]
            return _f(med(v)) if v else "-"

        def cres(m):
            v = [e["am"][str(m)][3] / e["total0"] for e in ok if str(m) in e["am"] and e["total0"] > 0]
            return "x%.1f" % med(v) if v else "-"
        ck0 = [e["clique0"] / e["renda0"] for e in ok if e["renda0"] > 0]
        ck15 = [e["am"]["900"][0] / e["am"]["900"][1] for e in ok if "900" in e["am"] and e["am"]["900"][1] > 0]
        G["gap10"] += g10
        G["gap15"] += g15
        G["gen1"] += g1
        G["ck"] += ck15
        G["din"] += din
        print("| %s | %d (%d) | %d | %s; %s | %.2g -> %.2g | %s; %s; %s | %s; %s; %s | %s; %s | %s; %s | %s; %s | %s / %s / %s / %s | "
              "%s / %s / %s / %s | %s; %s | %.0f%% -> %.0f%% (%.0f%%) |" % (
                  NOME[(a, k)], len(ok), prim, len(E) - len(ok), f"${min(din):,.0f}", f"${med(din):,.0f}",
                  med([e["total_t"] for e in ok]), med([e["total0"] for e in ok]),
                  mm(med(g1)), mm(pct(g1, .9)), mm(max(g1)), mm(med(g10)), mm(pct(g10, .9)), mm(max(g10)),
                  mm(pct(g10n, .9)), mm(max(g10n)), mm(pct(g15, .9)), mm(max(g15)), mm(pct(g30, .9)), mm(max(g30)),
                  am(300, 2), am(600, 2), am(900, 2), am(1800, 2), am(300, 4), am(600, 4), am(900, 4), am(1800, 4),
                  cres(900), cres(1800), 100 * med(ck0), 100 * med(ck15), 100 * min(ck15) if ck15 else 0), flush=True)
    if G["gen1"]:
        print("- TODAS: 1o gerador p90 %s (max %s); maior gap 10 min p90 %s (max %s); 15 min p90 %s (max %s); 1 clique / renda aos 15 min "
              "min %.0f%%; dinheiro na vitoria min $%s" % (mm(pct(G["gen1"], .9)), mm(max(G["gen1"])), mm(pct(G["gap10"], .9)),
                                                         mm(max(G["gap10"])), mm(pct(G["gap15"], .9)), mm(max(G["gap15"])),
                                                         100 * min(G["ck"]), f"{min(G['din']):,.0f}"))


def _linhagem(res):
    """Por jogador: lista de campanhas a partir da 1a vitoria sobre o dono (inclusive): (legado sem a volta, duracao sem a estadia,
    estadia? B, lb). legado sem a volta = legado - floor(volta(B, dur) x (1 + lb))."""
    out = []
    for recs, camp, info, dj in res:
        djk = {e["k"]: e for e in dj if not e.get("sem_dinheiro")}
        if not djk:
            continue
        k0 = min(djk)
        L = []
        for r in recs:
            if r["k"] < k0:
                continue
            e = djk.get(r["k"])
            dur = r["t_fim"] - r["t_ini"]
            if e:
                extra = int(math.floor(e["g_com"] * (1.0 + e["lb"]) + 1e-9)) - int(math.floor(e["g_sem"] * (1.0 + e["lb"]) + 1e-9))
                L.append((r["legado"] - extra, dur - e["dur"], True, e["B"], e["mult"], r["legado"], dur))
            else:
                L.append((r["legado"], dur, False, 0, 0.0, r["legado"], dur))
        out.append(L)
    return out


def _ritmo(L, S, cap, hl):
    """Legado por minuto da linhagem se toda estadia no dojo durar S s (0 = passa o posto na hora da vitoria)."""
    leg = sum(x[0] + (int(math.floor(volta(x[3], S, cap, hl) * x[4] + 1e-9)) if x[2] else 0) for x in L)
    t = sum(x[1] + (S if x[2] else 0.0) for x in L)
    return 60.0 * leg / t if t > 0 else 0.0


def sec_volta():
    C = carregar_corridas()
    cap, hl = VL["cap_share"], VL["half_life_s"]
    print("\n## Volta da vitoria: cap %.0f%% do pote da chegada, meia-vida %.0f s, teto aos %.0f s, aviso aos %.0f s" % (
        100 * cap, hl, VL["end_s"], VL["hint_s"]))
    print("| combinacao | estadias | B = pote na chegada (med; min; max) | volta aos 5 / 10 / 15 / 20 / 30 min (% do B) | ritmo da volta aos 0 / 10 / 15 min "
          "(Legado/min, med) | ritmo da propria campanha (B / min ate a vitoria, med) | campanhas por estadia (linhagem) |")
    print("|---|---|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        E = [e for pl in res for e in pl[3] if not e.get("sem_dinheiro")]
        if not E:
            continue
        Bs = [e["B"] for e in E]
        own = []
        for recs, camp, info, dj in res:
            rk = {r["k"]: r for r in recs}
            for e in dj:
                if not e.get("sem_dinheiro") and e["k"] in rk:
                    own.append(e["B"] / ((e["t0"] + 1e-9) / 60.0))
        LL = _linhagem(res)
        ncamp = sum(len(L) for L in LL)
        nst = sum(sum(1 for x in L if x[2]) for L in LL)
        Bm = med(Bs)
        print("| %s | %d | %s; %s; %s | %s | %s / %s / %s | %s | %.1f |" % (
            NOME[(a, k)], len(E), _f(Bm), _f(min(Bs)), _f(max(Bs)),
            " / ".join("%.0f%%" % (100 * volta(1e9, 60 * m, cap, hl) / 1e9) for m in (5, 10, 15, 20, 30)),
            _f(ritmo_volta(Bm, 0, cap, hl)), _f(ritmo_volta(Bm, 600, cap, hl)), _f(ritmo_volta(Bm, 900, cap, hl)),
            _f(med(own)) if own else "-", ncamp / nst if nst else 0))
    print("\n## Quando passar o posto: ritmo de Legado da linhagem (todas as campanhas a partir da 1a vitoria sobre o dono) com toda "
          "estadia no dojo = S. S* = o S de maior ritmo, por jogador")
    Ss = [0, 60, 120, 180, 300, 420, 600, 750, 900, 1200, 1500, 1800]
    print("| combinacao | jogadores | ritmo S=0 (passa na hora) | " + " | ".join("S=%s" % mm(s) for s in Ss[1:]) +
          " | S* (med; p10; p90) | ganho em S* sobre S=0 (med) | ritmo em 30 min / em S* (med) |")
    print("|---|---|---|" + "---|" * (len(Ss) - 1) + "---|---|---|")
    TOD = []
    for (a, k), res in sorted(C.items()):
        LL = _linhagem(res)
        if not LL:
            continue
        grade = list(range(0, 2401, 15))
        sst, gan, r30 = [], [], []
        for L in LL:
            rs = [_ritmo(L, s, cap, hl) for s in grade]
            i = max(range(len(grade)), key=lambda j: rs[j])
            sst.append(grade[i])
            gan.append(rs[i] / rs[0] - 1.0 if rs[0] > 0 else 0.0)
            r30.append(_ritmo(L, 1800, cap, hl) / rs[i])
        TOD += sst
        cols = [med([_ritmo(L, s, cap, hl) for L in LL]) for s in Ss]
        print("| %s | %d | %s | %s | %s; %s; %s | +%.0f%% | %.0f%% |" % (
            NOME[(a, k)], len(LL), _f(cols[0]), " | ".join(_f(c) for c in cols[1:]), mm(med(sst)), mm(pct(sst, .1)), mm(pct(sst, .9)),
            100 * med(gan), 100 * med(r30)), flush=True)
    if TOD:
        print("- TODAS: S* mediana %s, p90 %s, max %s (meta: <= 30 min na mediana)" % (mm(med(TOD)), mm(pct(TOD, .9)), mm(max(TOD))))


def sec_grade():
    """S* (mediana dos jogadores, todas as combinacoes) e ganho de ritmo para uma grade de (cap, meia-vida). So conta; nao roda de novo."""
    C = carregar_corridas()
    LL = []
    for res in C.values():
        LL += _linhagem(res)
    caps = [float(x) for x in os.environ.get("SIM_10F1_CAPS", "0.3,0.45,0.6,0.75,0.9").split(",")]
    hls = [float(x) for x in os.environ.get("SIM_10F1_HLS", "180,240,300,360,480").split(",")]
    grade = list(range(0, 2401, 15))
    print("\n## Grade (cap x meia-vida): S* mediana (p90) / ganho de ritmo da linhagem em S* sobre S=0 (med) / volta em S* (%% do B, med). "
          "%d jogadores" % len(LL))
    print("| cap \\ meia-vida | " + " | ".join("%.0f s" % h for h in hls) + " |")
    print("|---|" + "---|" * len(hls))
    for cap in caps:
        cel = []
        for hl in hls:
            ss, gg = [], []
            for L in LL:
                rs = [_ritmo(L, s, cap, hl) for s in grade]
                i = max(range(len(grade)), key=lambda j: rs[j])
                ss.append(grade[i])
                gg.append(rs[i] / rs[0] - 1.0)
            sm = med(ss)
            cel.append("%s (%s) / +%.0f%% / %.0f%%" % (mm(sm), mm(pct(ss, .9)), 100 * med(gg), 100 * volta(1e9, sm, cap, hl) / 1e9))
        print("| %.0f%% | %s |" % (100 * cap, " | ".join(cel)), flush=True)


def sec_ident():
    base = os.environ.get("SIM_10F1_BASE", os.path.join(os.environ.get("TEMP", "."), "f10e2_fin"))
    on, off = carregar_corridas(), carregar_corridas(base)
    print("\n## Nada muda antes: dojo LIGADO (%s) x 10e2 (%s), mesmo jogador (mesma semente), ate a campanha da 1a vitoria sobre o dono" %
          (OUT, base))
    print("| combinacao | jogadores iguais | campanhas comparadas | lutas do torneio secreto comparadas | Legado/campanha depois da 1a vitoria: 10e2 -> com dojo (med) |")
    print("|---|---|---|---|---|")
    tot = ig = 0
    for chave in sorted(on):
        if chave not in off:
            continue
        iguais = camps = lutas = 0
        l0, l1 = [], []
        for p_on, p_off in zip(on[chave], off[chave]):
            info_off = {c["k"]: c for c in p_off[2]}
            kw = next((c["k"] for c in sorted(p_off[2], key=lambda x: x["k"]) if any(s["opp"] == DONO_ID and s["win"] for s in c["sec"])), 10 ** 6)
            ok = True
            info_on = {c["k"]: c for c in p_on[2]}
            for x, y in zip(p_off[0], p_on[0]):
                if x["k"] > kw:
                    break
                camps += 1
                ci, cj = info_off.get(x["k"]), info_on.get(y["k"])
                sx = [(s["opp"], s["win"], round(s["dt"], 6)) for s in (ci["sec"] if ci else [])]
                sy = [(s["opp"], s["win"], round(s["dt"], 6)) for s in (cj["sec"] if cj else [])]
                lutas += len(sx)
                if x["k"] < kw:
                    ok = ok and x["fim"] == y["fim"] and x["legado"] == y["legado"] and abs(x["t"] - y["t"]) < 1e-6 and sx == sy \
                        and x.get("vit") == y.get("vit")
                else:          # a campanha da 1a vitoria sobre o dono: lutas iguais ate a vitoria; o fim e o Legado mudam DEPOIS (dojo)
                    ok = ok and sx == sy and x.get("vit") == y.get("vit")
            iguais += ok
            if kw < 10 ** 6:
                l0 += [r["legado"] for r in p_off[0] if r["k"] > kw]
                l1 += [r["legado"] for r in p_on[0] if r["k"] > kw]
        tot += len(on[chave])
        ig += iguais
        print("| %s | %d de %d | %d | %d | %s -> %s |" % (NOME[chave], iguais, len(on[chave]), camps, lutas,
                                                        _f(med(l0)) if l0 else "-", _f(med(l1)) if l1 else "-"))
    print("- TOTAL: %d de %d jogadores iguais ate a 1a vitoria sobre o dono (inclusive)" % (ig, tot))


def sec_exportar():
    casos = {
        "_doc": "Fase 10f1 (docs/fases/fase10f1-design.md). Gerado por tools/sim/fase10f1_sim.py exportar a partir de data/dojo.json "
                "(ou do PADRAO_DOJO do simulador, igual ao design §10.1).",
        "move": {"cost": LOC["move"]["cost"], "requires": LOC["move"]["requires"], "training_mult": LOC["training_mult"]},
        "mult_local": [{"gym_training_bonus": x, "mult": LOC["training_mult"] * (1.0 + x)} for x in (0.0, 0.5, 1.25)],
        "generator_cost": [{"n": i, "cost": f2.custo_gerador(GEN, i)} for i in range(0, 41)],
        "generator_production": [{"qtd": q, "refs": r, "base_s": GEN["production"] * q * (2 ** r)} for q in (1, 5, 10) for r in range(0, 5)],
        "crew_upgrades": [{"id": u["id"], "need": u["need"], "cost": u["cost"], "mult": u["mult"]} for u in REFS],
        "victory_lap": {"params": VL, "curve": []},
    }
    for B in (0, 1, 999, 40000, 112573, 250000):
        for s in (0, 0.5, 1, 30, 60, 150, 299.9, 300, 600, 900, 1200, 1800, 2399.9, 2400, 3600, 10 ** 6):
            casos["victory_lap"]["curve"].append({"base": B, "s": s, "legacy": volta(B, s),
                                                  "rate_per_min": round(ritmo_volta(B, min(s, VL["end_s"])), 6) if s < VL["end_s"] else 0.0,
                                                  "hint": s >= VL["hint_s"], "done": s >= VL["end_s"]})
    # o pote do APOSENTAR com a volta (previa_aposentar de sempre: pote x retire_share + pote x belt_share com cinturao, x (1 + legacy_bonus))
    casos["retire_examples"] = []
    for B, s, cint, lb in ((64780, 600, True, 0.15), (64780, 0, True, 0.15), (112573, 900, True, 0.0), (40000, 2400, False, 0.25),
                           (64780, 1800, True, 0.15)):
        pote = B + volta(B, s)
        base = int(math.floor(pote * 1.0 + 1e-9))
        bon = int(math.floor(pote * 0.5 + 1e-9)) if cint else 0
        casos["retire_examples"].append({"pot_before": B, "s": s, "lap": volta(B, s), "pot": pote, "belt": cint, "legacy_bonus": lb,
                                         "retire_share": 1.0, "belt_share": 0.5,
                                         "total": int(math.floor((base + bon) * (1.0 + lb) + 1e-9))})
    p = os.path.join(RAIZ, "tests", "data", "fase10f1_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d precos, %d pontos da curva)" % (p, len(casos["generator_cost"]), len(casos["victory_lap"]["curve"])))


def main():
    secs = sys.argv[1:] or ["dojo"]
    print("10f1 %s; dojo %s; MUDAR $%s x%s; gerador %s %.3g x%s %.3g/s; volta cap %.2f meia-vida %.0f s" % (
        "data/dojo.json" if os.path.exists(os.path.join(RAIZ, "data", "dojo.json")) else "PADRAO_DOJO", "LIGADO" if ON else "DESLIGADO",
        f"{LOC['move']['cost']:,.0f}", LOC["training_mult"], GEN["id"], GEN["base_cost"], GEN["growth"], GEN["production"],
        VL["cap_share"], VL["half_life_s"]), flush=True)
    for s in secs:
        {"carreira": sec_carreira, "juntar": sec_juntar, "dojo": sec_dojo, "volta": sec_volta, "grade": sec_grade, "ident": sec_ident,
         "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
