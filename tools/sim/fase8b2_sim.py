"""Simulacao da Fase 8b2 (Complexo de elite, local 4): mudanca depois do cinturao nacional, Comissao tecnica (gerador so do
complexo) com 5 reforcos, 6a melhoria dos aparelhos, regiao ELITE da arvore (destino do Legado) e o respeito do James.

Design: docs/fases/fase8b2-design.md. Valores: data/elite.json. Roda em cima do fase8b1_sim.py (base p1d: o jogo de hoje com a liga
nacional); so ACRESCENTA (nenhum arquivo antigo e editado; os remendos ficam aqui):
  1. depois de vencer o campeao nacional (escada inteira = "topo"), o robo paga a mudanca e fica SIM_STINT8 s (padrao 900) no
     complexo, comprando (Comissao, reforcos, 6a melhoria, LOJA). Sem luta nova. Depois passa o posto (o fim continua "topo");
  2. regiao ELITE (trava "elite"): so aparece depois da 1a mudanca da linhagem para o complexo; o robo compra como sempre
     (o mais barato que cabe, no fim e/ou no meio conforme o modo do P1c);
  3. respeito do James: 1a vitoria sobre o James preparado numa campanha que comecou com o complexo ja alcancado.
SIM_ELITE=0 (ou sem data/elite.json) = robo da 8b1, byte a byte.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase8b2_sim.py [secao ...]
Secoes: estadia (complexo: tempo morto, compras, clique x renda; Legado e regiao ELITE; respeito; ritmo do campeao depois da ELITE),
teto (ronda2a teto com a liga nacional e a regiao ELITE cheia), exportar (tests/data/fase8b2_casos.json).
As secoes da 8b1 (campanha trava saida honesta ident chefe) rodam pelo fase8b1_sim.py (a 8b2 nao muda nada antes do 1o cinturao
nacional; ver design secao 8).
Alavancas: SIM_N8B (jogadores; 16), SIM_K8B (campanhas; 16), SIM_CPS, SIM_COMBOS ("boxing:1,boxing:2,bjj:1,..." como na 7b2),
SIM_STINT8 (s no complexo), SIM_ELT="custo,mult" (mudanca), SIM_STAFF="base,cresc,prod", SIM_STAFF_UP="c1,c2,c3,c4,c5",
SIM_UP6="basico,arte", SIM_ELT_NOS="elt_catraca=20000;...", SIM_ELITE_TETO=1 (teto com a ELITE cheia; 0 = sem).
"""
import copy
import json
import math
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase8b1_sim as b1  # noqa: E402  (8b1 + a pilha do P1d ao importar)

f2, f4, f5, f6, f8, f82 = b1.f2, b1.f4, b1.f5, b1.f6, b1.f8, b1.f82
P = b1._base().P               # polimento1d_sim
med, pct, mm = f4.mediana, f4.pct, f4.mm
RAIZ = f2.RAIZ


# =================================================================== dados
def carregar():
    p = os.path.join(RAIZ, "data", "elite.json")
    if not os.path.exists(p):
        return None
    with open(p, encoding="utf-8") as fh:
        E = json.load(fh)
    loc = E["location_data"]
    if os.environ.get("SIM_ELT"):
        c, m = os.environ["SIM_ELT"].split(",")
        loc["move"]["cost"], loc["training_mult"] = float(c), float(m)
    g = E["generators"][0]
    if os.environ.get("SIM_STAFF"):
        b, cr, pr = (float(x) for x in os.environ["SIM_STAFF"].split(","))
        g.update(base_cost=b, growth=cr, production=pr)
    if os.environ.get("SIM_STAFF_UP"):
        for u, c in zip(E["crew_upgrades"], os.environ["SIM_STAFF_UP"].split(",")):
            u["cost"] = float(c)
    if os.environ.get("SIM_STAFF_NEED"):
        for u, c in zip(E["crew_upgrades"], os.environ["SIM_STAFF_NEED"].split(",")):
            u["need"] = int(c)
    if os.environ.get("SIM_UP6"):
        cb, ca = (float(x) for x in os.environ["SIM_UP6"].split(","))
        for u in E["apparatus_upgrades"]:
            u["cost"] = ca if u["apparatus"] in ("speed_bag", "grappling_dummy", "kick_bag") else cb
    if os.environ.get("SIM_ELT_NOS"):
        for item in os.environ["SIM_ELT_NOS"].split(";"):
            i, v = item.split("=")
            next(n for n in E["skill_tree"]["nodes"] if n["id"] == i)["cost"] = int(v)
    if os.environ.get("SIM_ELT_EF"):      # "elt_pico=gym_training_bonus:0.5;..."
        for item in os.environ["SIM_ELT_EF"].split(";"):
            i, v = item.split("=")
            t, x = v.split(":")
            next(n for n in E["skill_tree"]["nodes"] if n["id"] == i)["effect"] = {"type": t, "value": float(x)}
    return E


E = carregar()
ON = E is not None and os.environ.get("SIM_ELITE", "1") == "1"
STINT = float(os.environ.get("SIM_STINT8", "900"))
LOC = E["location_data"] if E else None
GEN = E["generators"][0] if E else None
UP6 = {u["apparatus"]: u for u in E["apparatus_upgrades"]} if E else {}
NOS = E["skill_tree"]["nodes"] if E else []
NOS_IDS = [n["id"] for n in NOS]
REFS = [{"id": u["id"], "gen": u["generator"], "need": u["need"], "cost": u["cost"], "mult": u["mult"]}
        for u in E["crew_upgrades"]] if E else []
if ON:                                  # os reforcos da Comissao entram na lista do P1d (mesma regra dos reforcos de hoje)
    P.P1D["reforcos"] = [r for r in P.P1D["reforcos"] if r["id"] not in {x["id"] for x in REFS}] + REFS

# estado da LINHAGEM
_SE = {}


def _zerar_se():
    _SE.clear()
    _SE.update({"elite": False, "estadias": [], "camp": [], "compras": []})


_zerar_se()
_zerar_ant = f82._zerar_linhagem


def _zerar_linhagem():
    _zerar_ant()
    _zerar_se()


f82._zerar_linhagem = _zerar_linhagem


# =================================================================== arvore: regiao ELITE
_trava_ant = f5.trava_ok
_mapa_ant = f5.mapa_de


def _trava(n, flags):
    if n.get("lock") == "elite":
        return ON and _SE["elite"]
    return _trava_ant(n, flags)


def _mapa(tree):
    m = _mapa_ant(tree)
    if m is None or not ON:
        return m
    for n in NOS:
        n2 = dict(n)
        n2["neighbors"] = [v for v in n["neighbors"] if v in m or v in NOS_IDS]
        m[n["id"]] = n2
    return m


f5.trava_ok = _trava
f5.mapa_de = _mapa
_comprar_ant = f5.comprar_mapa


def _comprar(mapa, comprados, legado, flags, artes_robo):
    c, l = _comprar_ant(mapa, comprados, legado, flags, artes_robo)
    _SE.setdefault("compras", []).append((sorted(i for i in c if i in NOS_IDS), l, len(c)))
    return c, l


f5.comprar_mapa = _comprar


# =================================================================== a estadia no complexo
_rodar_ant = P.r2.Carreira2a.rodar      # o de fora (P1d guarda -> 2a -> Ronda -> 8b1 -> 8a2 -> laco)
_loop = f82._rodar_orig                  # o laco de sempre (Carreira5.rodar)


def _sig(self):
    st = self.__dict__.get("_p1d", {})
    return (sum(self.qtd.values()), sum(self.nivel.values()), sum(self.pqtd.values()), len(st.get("refs", ())), self.luva, self.metro,
            st.get("mega", 0), int(bool(st.get("apito"))), self.cc)


def _renda(self):
    a = self.foco()
    return self.cps * self.valor_clique(a) * self.media_crit + self.renda_sem_mao(a)


def _rodar(self):
    r = _rodar_ant(self)
    if getattr(self, "_elt_feito", False):
        return r
    self._elt_feito = True
    elite_antes = _SE["elite"]
    nb = b1.CHAMP_ID in [o["id"] for o in self.R.opp[:self.vitorias]]
    jn_win = b1.JN_ID in [o["id"] for o in self.R.opp[:self.vitorias]]
    _SE["camp"].append({"k": self.k, "elite_antes": elite_antes, "nb": nb, "jn_win": jn_win})
    if not ON or not nb or not self.fim or self.fim[0] != "topo" or os.environ.get("SIM_STAY8", "1") != "1":
        return r
    custo = float(LOC["move"]["cost"])
    din0 = self.dinheiro
    if self.dinheiro + 1e-9 < custo:
        _SE["estadias"].append({"k": self.k, "sem_dinheiro": True, "din": din0})
        return r
    primeira = not _SE["elite"]
    _SE["elite"] = True
    self.dinheiro -= custo
    self.loc = float(LOC["training_mult"]) * (1.0 + self.b.get("gym_training_bonus", 0.0))
    self.gens = list(self.gens) + [GEN]
    self.qtd[GEN["id"]] = 0
    for a in list(self.ups):
        if a in UP6:
            self.ups[a] = list(self.ups[a]) + [UP6[a]]
    t0 = self.t
    a0 = self.foco()
    clique0, renda0 = self.valor_clique(a0), self.renda_sem_mao(a0)
    total0, saldo0 = _renda(self), self.saldo
    ev = []
    ev_ne = []
    amostras = {}
    marcas = [60, 120, 300, 600, STINT - 10]
    last = [_sig(self)]
    cg = self.comprar_garagem
    cl = self.comprar_loja
    up6_t = []

    def checar(nome):
        s = _sig(self)
        if s != last[0]:
            ev.append(self.t - t0)
            if s[0] == last[0][0] or s[1:] != last[0][1:]:      # algo alem de 1 unidade da equipe
                ev_ne.append(self.t - t0)
            last[0] = s
        for a in self.ups:
            if a in UP6 and self.nivel.get(a, 0) == len(self.ups[a]) and a not in [x[0] for x in up6_t]:
                up6_t.append((a, self.t - t0))

    def cg2():
        cg()
        checar("g")
        dt = self.t - t0
        while marcas and dt >= marcas[0]:
            a = self.foco()
            amostras[marcas.pop(0)] = (self.valor_clique(a), self.renda_sem_mao(a), self.qtd[GEN["id"]], _renda(self),
                                      len([x for x in self.__dict__.get("_p1d", {}).get("refs", ()) if x.startswith("staff_")]),
                                      len(up6_t))

    def cl2():
        cl()
        checar("l")
    self.comprar_garagem = cg2
    self.comprar_loja = cl2
    self.fim = None
    self.t_max = self.t + STINT
    _loop(self)
    del self.comprar_garagem
    del self.comprar_loja

    def maior_gap(lst, ate):
        lst = sorted(x for x in lst if x <= ate) + [ate]
        lst = [0.0] + lst
        return max((b - a) for a, b in zip(lst, lst[1:]))
    a = self.foco()
    _SE["estadias"].append({
        "k": self.k, "primeira": primeira, "din": din0, "saldo0": saldo0, "total0": total0, "clique0": clique0, "renda0": renda0,
        "p1": ev[0] if ev else None, "gap10": maior_gap(ev, 600.0), "gap10_ne": maior_gap(ev_ne, 600.0),
        "gap15": maior_gap(ev, STINT), "up6": sorted(t for _, t in up6_t), "staff": self.qtd[GEN["id"]],
        "refs": sorted(x for x in self.__dict__.get("_p1d", {}).get("refs", ()) if x.startswith("staff_")),
        "amostras": amostras, "arte": self.arte, "clique_fim": self.valor_clique(a), "renda_fim": self.renda_sem_mao(a),
        "total_fim": _renda(self), "ultimo_ev": ev[-1] if ev else None})
    self.fim = ("topo", self.t)
    return self


P.r2.Carreira2a.rodar = _rodar


# =================================================================== um jogador
def seq(args):
    _zerar_se()
    recs, camp = b1.seq_base(args)
    for r, (elt, l, nn) in zip(recs, _SE.get("compras", [])):
        r["comprados"], r["legado_sobra8"], r["n_nos"] = elt, l, nn
    est = list(_SE["estadias"])
    cs = list(_SE["camp"])
    return recs, camp, est, cs


def rodar_combo(arte, k, cps, n, K):
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=b1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


def _combos():
    return list(f8.COMBOS)          # escolha com SIM_COMBOS="boxing:1,bjj:2,..." (como na 7b2)


# =================================================================== medidas
def marcos(recs, cs):
    """1o cinturao nacional, 1a mudanca para o complexo, regiao ELITE, respeito, tempo ate o campeao por campanha."""
    k_nb = next((c["k"] for c in cs if c["nb"]), None)
    k_el = next((c["k"] for c in cs if c["nb"]), None)
    resp = next((c["k"] for c in cs if c["elite_antes"] and c["jn_win"]), None)
    por_k = {r["k"]: r for r in recs}
    nos = {}
    for r in recs:
        nos[r["k"]] = (len(r.get("comprados", [])), r.get("legado_sobra", 0))
    fecha = next((k for k in sorted(nos) if nos[k][0] == len(NOS_IDS)), None)
    primeiro = next((k for k in sorted(nos) if nos[k][0] >= 1), None)
    # tempo ate vencer o campeao em cada campanha (s de jogo da campanha) e campanha
    tch = {}
    for r in recs:
        if b1.CHAMP_ID in r["vit_t"]:
            tch[r["k"]] = r["vit_t"][b1.CHAMP_ID]
    return {"k_nb": k_nb, "k_el": k_el, "resp": resp, "nos": nos, "fecha": fecha, "primeiro": primeiro, "tch": tch,
            "fins": {r["k"]: r["fim"] for r in recs}}


def sec_estadia(n, K):
    print("\n## Complexo de elite (base %s, modo %s; %d jogadores x %d campanhas; estadia %d s). Mudanca $%d, x%.1f; Comissao %s; reforcos %s; "
          "6a melhoria %s; ELITE %s" % (b1.BASE, b1.MODO8B, n, K, STINT, LOC["move"]["cost"], LOC["training_mult"],
                                        (GEN["base_cost"], GEN["growth"], GEN["production"]), [(r["need"], r["cost"]) for r in REFS],
                                        sorted({u["cost"] for u in UP6.values()}), [(x["id"], x["cost"], x["effect"]["type"], x["effect"]["value"]) for x in NOS]),
          flush=True)
    print("| combinacao | cps | estadias (1as) | sem dinheiro | $ ao vencer o campeao (min) | Treino guardado / Treino/s na chegada (med) | "
          "1a compra (med; p90) | maior gap sem compra 10 min (med; p90; max) | so equipe fora (p90; max) | gap 15 min (p90) | "
          "6as melhorias: med compradas (as 4 do robo em N de M) / ultima (med; p90) | Comissao 5/10/15 min | reforcos 5/10/15 min | Treino/s 10 min x chegada | "
          "clique / renda sem a mao: chegada -> fim (min) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    OUT = {}
    for cps in b1._cps_l():
        for (a, k) in _combos():
            res = rodar_combo(a, k, cps, n, K)
            OUT[(a, k, cps)] = res
            if os.environ.get("SIM_PKL8"):
                import pickle
                with open(os.environ["SIM_PKL8"], "wb") as fh:
                    pickle.dump(OUT, fh)
            est = [e for _, _, es, _ in res for e in es if not e.get("sem_dinheiro")]
            sem = sum(1 for _, _, es, _ in res for e in es if e.get("sem_dinheiro"))
            din = [e["din"] for _, _, es, _ in res for e in es]
            if not est:
                print("| %s %s | %d/s | 0 | %d | - |" % (f8.NOME[a], f8.NOME_P[(a, k)], cps, sem), flush=True)
                continue
            g10 = [e["gap10"] for e in est]
            gne = [e["gap10_ne"] for e in est]
            g15 = [e["gap15"] for e in est]
            p1 = [e["p1"] for e in est if e["p1"] is not None]
            full = [e for e in est if len(e["up6"]) >= 4]
            ult = [e["up6"][-1] for e in est if e["up6"]]
            n6 = [len(e["up6"]) for e in est]

            def am(m, i):
                v = [e["amostras"][m][i] for e in est if m in e["amostras"]]
                return med(v) if v else float("nan")
            ganho = [e["amostras"][600][3] / e["total0"] for e in est if 600 in e["amostras"] and e["total0"] > 0]
            ck0 = [e["clique0"] / e["renda0"] for e in est if e["renda0"] > 0]
            ck1 = [e["clique_fim"] / e["renda_fim"] for e in est if e["renda_fim"] > 0]
            print("| %s %s | %d/s | %d (%d) | %d | $%s | %.3g / %.3g | %s; %s | %s; %s; %s | %s; %s | %s | %.0f (%d de %d) / %s; %s | %s / %s / %s | %s / %s / %s | x%.1f | %.0f%% -> %.0f%% (%.0f%%) |" % (
                f8.NOME[a], f8.NOME_P[(a, k)], cps, len(est), sum(1 for e in est if e["primeira"]), sem, "%.0f" % min(din),
                med([e["saldo0"] for e in est]), med([e["total0"] for e in est]), mm(med(p1)) if p1 else "-", mm(pct(p1, .9)) if p1 else "-",
                mm(med(g10)), mm(pct(g10, .9)), mm(max(g10)), mm(pct(gne, .9)), mm(max(gne)), mm(pct(g15, .9)),
                med(n6), len(full), len(est), mm(med(ult)) if ult else "-", mm(pct(ult, .9)) if ult else "-",
                "%.0f" % am(300, 2), "%.0f" % am(600, 2), "%.0f" % am(STINT - 10, 2),
                "%.0f" % am(300, 4), "%.0f" % am(600, 4), "%.0f" % am(STINT - 10, 4),
                med(ganho) if ganho else float("nan"), 100 * med(ck0), 100 * med(ck1), 100 * min(ck1)), flush=True)
    sec_legado(OUT, K)
    return OUT


def sec_legado(OUT, K):
    print("\n## Legado e regiao ELITE; respeito do James; ritmo do campeao depois da ELITE (mediana por linha)")
    print("| combinacao | cps | 1o nacional = 1a mudanca (campanha med) | Legado guardado na 1a mudanca (med; p90) | Legado guardado por campanha depois "
          "(+0..+5) | 1o no ELITE (campanhas depois da 1a mudanca, med) | ELITE fecha (campanhas depois, med; p90; nunca) | respeito "
          "(campanhas depois, med; p90; nunca em %d) | tempo ate o campeao na campanha: antes da ELITE / com a ELITE cheia (med) | campanhas com "
          "cinturao nacional depois (fracao) |" % K)
    print("|---|---|---|---|---|---|---|---|---|---|")
    R = {}
    for (a, k, cps), res in OUT.items():
        ks, L0, Lk, prim, fe, rp, t_ant, t_dep, frac = [], [], {}, [], [], [], [], [], []
        gan = {}
        nel = {}
        for recs, camp, est, cs in res:
            m = marcos(recs, cs)
            if m["k_el"] is None:
                continue
            k1 = m["k_el"]
            ks.append(k1)
            L0.append(m["nos"].get(k1, (0, 0))[1])
            for d in range(0, 6):
                if k1 + d in m["nos"]:
                    Lk.setdefault(d, []).append(m["nos"][k1 + d][1])
            for r in recs:
                d = r["k"] - k1
                if -2 <= d <= 8:
                    gan.setdefault(d, []).append(r.get("legado", 0))
                    nel.setdefault(d, []).append(m["nos"].get(r["k"], (0, 0))[0])
            prim.append((m["primeiro"] - k1) if m["primeiro"] else 99)
            fe.append((m["fecha"] - k1) if m["fecha"] else 99)
            rp.append((m["resp"] - k1) if m["resp"] else 99)
            kf = m["fecha"]
            for kk, t in m["tch"].items():
                if kk <= k1:
                    t_ant.append(t)
                elif kf is not None and kk > kf:
                    t_dep.append(t)
            depois = [kk for kk in m["fins"] if kk > k1]
            if depois:
                frac.append(sum(1 for kk in depois if kk in m["tch"]) / len(depois))
        R[(a, k, cps)] = {"t_ant": med(t_ant) if t_ant else None, "t_dep": med(t_dep) if t_dep else None}
        print("| %s %s | %d/s | %s | %s; %s | %s | %s | %s; %s; %d | %s; %s; %d | %s / %s | %.0f%% |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], cps, f4.fmtk(med(ks)) if ks else "-",
            "%.0f" % med(L0) if L0 else "-", "%.0f" % pct(L0, .9) if L0 else "-",
            " ".join("%.0f" % med(Lk[d]) for d in sorted(Lk)),
            f4.fmtk(med(prim)) if prim else "-",
            f4.fmtk(med(fe)) if fe else "-", f4.fmtk(pct(fe, .9)) if fe else "-", sum(1 for x in fe if x >= 99),
            f4.fmtk(med(rp)) if rp else "-", f4.fmtk(pct(rp, .9)) if rp else "-", sum(1 for x in rp if x >= 99),
            mm(med(t_ant)) if t_ant else "-", mm(med(t_dep)) if t_dep else "-", 100 * med(frac) if frac else 0), flush=True)
        print("  - Legado ganho por campanha (d = campanha - 1a mudanca; med [n]): %s" % "; ".join(
            "%+d: %.0f [%d]" % (d, med(gan[d]), len(gan[d])) for d in sorted(gan)), flush=True)
        print("  - nos ELITE comprados no fim da campanha (med; media): %s" % "; ".join(
            "%+d: %.0f; %.1f" % (d, med(nel[d]), sum(nel[d]) / len(nel[d])) for d in sorted(nel)), flush=True)
    for cps in b1._cps_l():
        for chave in ("t_ant", "t_dep"):
            v = [x[chave] for (a, k, c), x in R.items() if c == cps and x[chave]]
            if len(v) >= 2:
                print("- %d/s, tempo ate o campeao %s: %s a %s (diferenca entre as combinacoes %.0f%%)" % (
                    cps, "antes da ELITE" if chave == "t_ant" else "com a ELITE cheia", mm(min(v)), mm(max(v)), 100 * (max(v) / min(v) - 1)))


# =================================================================== teto
def sec_teto():
    """ronda2a teto (via fase8b1_sim) com a regiao ELITE no mapa: o _forca_um da 2a compra todos os nos fora do GATO PRETO, entao
    com SIM_ELITE_TETO=1 a ELITE entra cheia; com 0 ela sai (para comparar)."""
    if os.environ.get("SIM_ELITE_TETO", "1") != "1":
        global ON
        ON = False
        os.environ["SIM_ELITE"] = "0"
    os.environ["SIM_STAY8"] = "0"
    b1.sec_ronda(["teto"])


# =================================================================== exportar
def sec_exportar():
    """Contas exatas para o Godot: precos da Comissao (0..40), reforcos, 6a melhoria, mudanca, nos ELITE, mult do local."""
    g = GEN
    casos = {
        "_doc": "Fase 8b2 (docs/fases/fase8b2-design.md). Gerado por tools/sim/fase8b2_sim.py exportar a partir de data/elite.json.",
        "move": {"cost": LOC["move"]["cost"], "requires": LOC["move"]["requires"], "training_mult": LOC["training_mult"]},
        "mult_local": [{"gym_training_bonus": x, "mult": LOC["training_mult"] * (1.0 + x)} for x in (0.0, 0.25, 0.5, 0.75, 1.0, 1.25)],
        "staff_cost": [{"n": i, "cost": f2.custo_gerador(g, i)} for i in range(0, 41)],
        "staff_production": [{"qtd": q, "refs": r, "base_s": g["production"] * q * (2 ** r)} for q in (1, 5, 10, 20) for r in range(0, 6)],
        "staff_upgrades": [{"id": u["id"], "need": u["need"], "cost": u["cost"], "mult": u["mult"]} for u in REFS],
        "apparatus_upgrades": [{"apparatus": u["apparatus"], "id": u["id"], "cost": u["cost"], "multiplier": u["multiplier"]}
                               for u in E["apparatus_upgrades"]],
        "elite_nodes": [{"id": n["id"], "cost": n["cost"], "effect": n["effect"], "root": n.get("root", False)} for n in NOS],
        "elite_region_total": sum(n["cost"] for n in NOS),
    }
    p = os.path.join(RAIZ, "tests", "data", "fase8b2_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d precos da Comissao)" % (p, len(casos["staff_cost"])))


def main():
    f8._init8(quieto=True)
    secs = sys.argv[1:] or ["estadia"]
    print("8b2 %s; base %s (%s)" % ("LIGADA" if ON else "DESLIGADA", b1.BASE, b1.MODO8B), flush=True)
    n, K = int(os.environ.get("SIM_N8B", "16")), int(os.environ.get("SIM_K8B", "16"))
    if "estadia" in secs:
        sec_estadia(n, K)
    if "teto" in secs:
        sec_teto()
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
