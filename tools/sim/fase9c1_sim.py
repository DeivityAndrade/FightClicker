"""Simulacao da Fase 9c1 (Chegar ao templo, local 5): depois do cinturao mundial o robo paga a mudanca para o TEMPLO NA MONTANHA,
fica SIM_STINT9 s (padrao 900) comprando (gerador novo do templo, reforcos dele, 7a melhoria dos aparelhos, LOJA) e passa o posto.
Sem luta nova. Mede: 1a compra do gerador novo, tempo morto no templo, 1 clique / renda no fim, dinheiro na hora da mudanca, Legado;
'nada muda antes' (o mesmo jogador com e sem o templo, igual ate a 1a vitoria sobre o campeao mundial) e o TETO com a liga mundial
(premios e ciclo mundiais) e o templo.

Design: docs/fases/fase9c1-design.md. Valores: data/temple.json. Roda em cima do fase9b_sim.py (robo da 9b: P1d + liga nacional +
complexo + ELITE + LINHAGEM + plano B + liga mundial); so ACRESCENTA (nenhum arquivo antigo e editado; os remendos ficam aqui).
SIM_9C_ON=0 (ou sem data/temple.json) = robo da 9b, byte a byte.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase9c1_sim.py [secao ...]
Secoes:
  rodar      roda as linhas (SIM_9C_LINHAS "bjj:1,..." ou as 6) com o templo LIGADO e grava em SIM_9C_OUT/on
  base       o mesmo com o templo DESLIGADO (= 9b) em SIM_9C_OUT/off (para o ident e o Legado)
  templo     com as corridas 'on': estadia no templo (dinheiro, 1a compra, gerador novo, morto, clique/renda, reforcos, 7a melhoria)
  ident      'on' x 'off': cada jogador igual (lutas, vitorias, fins, Legado) ate a campanha da 1a vitoria sobre o campeao mundial
             (inclusive); depois, a diferenca de Legado por campanha (o que a estadia acrescenta)
  teto       o teto da 2a/8b1/8b2 (forca: campanha sem calendario, arvore/hall cheios, CENTRO cheio e vazio, variantes da Ronda) agora
             ate o campeao MUNDIAL (premios e ciclo mundiais dentro); o templo fica fora por construcao (so existe depois da ultima luta)
  exportar   tests/data/fase9c1_casos.json (precos, reforcos, 7a melhoria, mudanca, mult do local, tabela da dica de 2a arte)
Alavancas: SIM_TPL="custo,mult" (mudanca), SIM_TPL_GEN="base,cresc,prod", SIM_TPL_UP="c1,c2,c3,c4", SIM_UP7="basico,arte",
SIM_STINT9 (s no templo), SIM_N9 (jogadores; 11), SIM_K9 (campanhas; 18), SIM_CPS, SIM_9C_OUT (pasta), SIM_NF (jogadores do teto; 24),
SIM_CTR_F ("1,0"), SIM_PROC.
"""
import json
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase9b_sim as b9  # noqa: E402  (9b + 9a + 8b2 + 8b1 + pilha do P1d)

a9, b2, b1, f8, f5, f4, f2 = b9.a9, b9.b2, b9.b1, b9.f8, b9.f5, b9.f4, b9.f2
P = b9.P
med, pct, mm = f4.mediana, f4.pct, f4.mm
RAIZ = f2.RAIZ
ARTES_BASICAS = ("punching_bag", "treadmill", "jump_rope")


# =================================================================== dados
def carregar():
    p = os.path.join(RAIZ, "data", "temple.json")
    if not os.path.exists(p):
        return None
    with open(p, encoding="utf-8") as fh:
        T = json.load(fh)
    loc = T["location_data"]
    if os.environ.get("SIM_TPL"):
        c, m = os.environ["SIM_TPL"].split(",")
        loc["move"]["cost"], loc["training_mult"] = float(c), float(m)
    g = T["generators"][0]
    if os.environ.get("SIM_TPL_GEN"):
        b, cr, pr = (float(x) for x in os.environ["SIM_TPL_GEN"].split(","))
        g.update(base_cost=b, growth=cr, production=pr)
    if os.environ.get("SIM_TPL_UP"):
        for u, c in zip(T["crew_upgrades"], os.environ["SIM_TPL_UP"].split(",")):
            u["cost"] = float(c)
    if os.environ.get("SIM_UP7"):
        cb, ca = (float(x) for x in os.environ["SIM_UP7"].split(","))
        for u in T["apparatus_upgrades"]:
            u["cost"] = cb if u["apparatus"] in ARTES_BASICAS else ca
    return T


T9 = carregar()
LOC9 = T9["location_data"] if T9 else None
GEN9 = T9["generators"][0] if T9 else None
UP7 = {u["apparatus"]: u for u in T9["apparatus_upgrades"]} if T9 else {}
REFS9 = [{"id": u["id"], "gen": u["generator"], "need": u["need"], "cost": u["cost"], "mult": u["mult"]}
         for u in T9["crew_upgrades"]] if T9 else []
STINT9 = float(os.environ.get("SIM_STINT9", "900"))


def ligado():
    return T9 is not None and b9.ON and os.environ.get("SIM_9C_ON", "1") == "1"


if ligado():          # os reforcos do gerador do templo entram na lista do P1d (mesma regra dos reforcos da Comissao, 8b2)
    P.P1D["reforcos"] = [r for r in P.P1D["reforcos"] if r["id"] not in {x["id"] for x in REFS9}] + REFS9

# =================================================================== multiplicador do local (no meio da estadia um no pode mudar o bonus)
_treino_loc_ant = P.pc._treino_loc


def _treino_loc9c(self):
    if getattr(self, "tp9c_t0", None) is not None:
        return float(LOC9["training_mult"]) * (1.0 + self.b.get("gym_training_bonus", 0.0))
    return _treino_loc_ant(self)


P.pc._treino_loc = _treino_loc9c

# =================================================================== a estadia no templo (depois da vitoria sobre o campeao mundial)
_EST = {"lista": []}
_rodar_ant = P.r2.Carreira2a.rodar      # o de fora (9b -> 9a -> 8b2 -> ...)
_loop = b2._loop                         # o laco de sempre (Carreira5.rodar)


def _gen_refs(self):
    return sorted(x for x in self.__dict__.get("_p1d", {}).get("refs", ()) if x in {r["id"] for r in REFS9})


def _rodar9c(self):
    if getattr(self, "_r9c", False):
        return _rodar_ant(self)
    self._r9c = True
    r = _rodar_ant(self)
    if not ligado() or not getattr(self, "wb9b", None) or not self.fim or self.fim[0] != "topo":
        return r
    custo = float(LOC9["move"]["cost"])
    din0 = self.dinheiro
    if self.dinheiro + 1e-9 < custo:
        _EST["lista"].append({"k": self.k, "sem_dinheiro": True, "din": din0})
        return r
    self.dinheiro -= custo
    gid = GEN9["id"]
    self.tp9c_t0 = self.t
    self.loc = _treino_loc9c(self)
    self.gens = list(self.gens) + [GEN9]
    self.qtd[gid] = 0
    for a in list(self.ups):
        if a in UP7:
            self.ups[a] = list(self.ups[a]) + [UP7[a]]
    t0 = self.t
    a0 = self.foco()
    clique0, renda0, total0, saldo0 = self.valor_clique(a0), self.renda_sem_mao(a0), b2._renda(self), self.saldo
    ev, ev_ne, up7_t, gen1 = [], [], [], [None]
    amostras = {}
    marcas = [60, 120, 300, 600, STINT9 - 10]
    last = [b2._sig(self)]
    cg, cl = self.comprar_garagem, self.comprar_loja

    def checar():
        s = b2._sig(self)
        if s != last[0]:
            ev.append(self.t - t0)
            if s[0] == last[0][0] or s[1:] != last[0][1:]:      # algo alem de 1 unidade da equipe
                ev_ne.append(self.t - t0)
            last[0] = s
        if gen1[0] is None and self.qtd.get(gid, 0) > 0:
            gen1[0] = self.t - t0
        for ap in self.ups:
            if ap in UP7 and self.nivel.get(ap, 0) == len(self.ups[ap]) and ap not in [x[0] for x in up7_t]:
                up7_t.append((ap, self.t - t0))

    def cg2():
        cg()
        checar()
        dt = self.t - t0
        while marcas and dt >= marcas[0]:
            a = self.foco()
            amostras[marcas.pop(0)] = (self.valor_clique(a), self.renda_sem_mao(a), self.qtd[gid], b2._renda(self), len(_gen_refs(self)),
                                      len(up7_t))

    def cl2():
        cl()
        checar()
    self.comprar_garagem = cg2
    self.comprar_loja = cl2
    self.fim = None
    self.t_max = self.t + STINT9
    _loop(self)
    del self.comprar_garagem
    del self.comprar_loja

    def maior_gap(lst, ate):
        lst = [0.0] + sorted(x for x in lst if x <= ate) + [ate]
        return max((b - a) for a, b in zip(lst, lst[1:]))
    a = self.foco()
    _EST["lista"].append({
        "k": self.k, "arte": self.arte, "din": din0, "saldo0": saldo0, "total0": total0, "clique0": clique0, "renda0": renda0,
        "p1": ev[0] if ev else None, "gen1": gen1[0], "gap10": maior_gap(ev, 600.0), "gap10_ne": maior_gap(ev_ne, 600.0),
        "gap15": maior_gap(ev, STINT9), "up7": sorted(t for _, t in up7_t), "gen": self.qtd[gid], "refs": _gen_refs(self),
        "amostras": {str(int(k)): v for k, v in amostras.items()}, "clique_fim": self.valor_clique(a), "renda_fim": self.renda_sem_mao(a),
        "total_fim": b2._renda(self), "ultimo_ev": ev[-1] if ev else None,
        "loc_antes": float(b2.LOC["training_mult"]), "loc_tpl": float(LOC9["training_mult"])})
    self.fim = ("topo", self.t)
    return self


P.r2.Carreira2a.rodar = _rodar9c


# =================================================================== um jogador / linhas
def seq(args):
    _EST["lista"] = []
    recs, camp, est, cs, lc, tl = b9.seq(args)
    return recs, cs, lc, tl, list(_EST["lista"])


def rodar_linha(arte, k, cps, n, K):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=b9._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


OUT = os.environ.get("SIM_9C_OUT", os.path.join(os.environ.get("TEMP", "."), "fase9c1_corridas"))


def _linhas():
    spec = os.environ.get("SIM_9C_LINHAS", "")
    if spec:
        return [(x.split(":")[0], int(x.split(":")[1])) for x in spec.split(",")]
    return list(f8.COMBOS)


def sec_rodar(n, K, lado):
    os.environ["SIM_9C_ON"] = "1" if lado == "on" else "0"
    pasta = os.path.join(OUT, lado)
    os.makedirs(pasta, exist_ok=True)
    for (a, k) in _linhas():
        for cps in b1._cps_l():
            res = rodar_linha(a, k, cps, n, K)
            dump = []
            for recs, cs, lc, tl, est in res:
                dump.append({"recs": [{"k": r["k"], "fim": r["fim"], "legado": r.get("legado", 0), "vit_t": r["vit_t"],
                                       "t_ini": r.get("t_ini", 0.0)} for r in recs],
                             "wb": [c["k"] for c in tl if c["wb"]], "nb": [c["k"] for c in cs if c["nb"]], "est": est})
            nome = os.path.join(pasta, "%s@%d@%d.json" % (a, k, cps))
            with open(nome, "w", encoding="utf-8") as fh:
                json.dump(dump, fh)
            print("gravado %s" % nome, flush=True)


def carregar_corridas(lado):
    pasta = os.path.join(OUT, lado)
    out = {}
    if not os.path.isdir(pasta):
        return out
    for f in sorted(os.listdir(pasta)):
        if f.endswith(".json"):
            a, k, cps = f[:-5].split("@")
            with open(os.path.join(pasta, f), encoding="utf-8") as fh:
                out[(a, int(k), int(cps))] = json.load(fh)
    return out


# =================================================================== medidas
def sec_templo():
    C = carregar_corridas("on")
    print("\n## Estadia no templo (%.0f min; robo 9b, sem 2a arte). Mudanca $%s, x%s; gerador %s (%s, x%s, %s/s); reforcos %s; 7a melhoria %s" % (
        STINT9 / 60, f"{LOC9['move']['cost']:,.0f}", LOC9["training_mult"], GEN9["id"], "%.3g" % GEN9["base_cost"], GEN9["growth"],
        "%.3g" % GEN9["production"], [("%d" % r["need"], "%.3g" % r["cost"]) for r in REFS9],
        sorted(set("%.3g" % u["cost"] for u in UP7.values()))))
    print("| combinacao | cps | estadias (1a da linhagem) | sem dinheiro | dinheiro na vitoria sobre o campeao (min; med) | renda total chegada (med) | "
          "1a compra (med; p90) | 1o gerador novo (med; p90; max) | maior gap sem compra 10 min (med; p90; max) | so aparelho/reforco/loja (p90; max) | "
          "15 min (p90; max) | gerador aos 5/10/15 min (med) | reforcos aos 5/10/15 (med) | 7a melhoria: compradas (med) / ultima (med; p90) | "
          "renda 15 min / chegada (med) | 1 clique / renda sem a mao: chegada -> fim (med; min) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    G = {"gap15": [], "gen1": [], "ck": []}
    for (a, k, cps), res in sorted(C.items()):
        E = [e for pl in res for e in pl["est"]]
        ok = [e for e in E if not e.get("sem_dinheiro")]
        sem = len(E) - len(ok)
        prim = sum(1 for pl in res if pl["est"] and not pl["est"][0].get("sem_dinheiro"))
        if not ok:
            print("| %s %s | %d/s | 0 | %d | - |" % (f8.NOME[a], f8.NOME_P[(a, k)], cps, sem))
            continue
        din = [e["din"] for e in E]
        p1 = [e["p1"] if e["p1"] is not None else STINT9 for e in ok]
        g1 = [e["gen1"] if e["gen1"] is not None else STINT9 for e in ok]
        g10 = [e["gap10"] for e in ok]
        g10n = [e["gap10_ne"] for e in ok]
        g15 = [e["gap15"] for e in ok]

        def am(i, j):
            v = [e["amostras"][str(i)][j] for e in ok if str(i) in e["amostras"]]
            return f4.fmtk(med(v)) if v else "-"
        fim_m = str(int(STINT9 - 10))
        u7n = [len(e["up7"]) for e in ok]
        u7l = [e["up7"][-1] for e in ok if e["up7"]]
        cres = [e["total_fim"] / e["total0"] for e in ok if e["total0"] > 0]
        ck0 = [e["clique0"] / e["renda0"] for e in ok if e["renda0"] > 0]
        ck1 = [e["clique_fim"] / e["renda_fim"] for e in ok if e["renda_fim"] > 0]
        G["gap15"] += g15
        G["gen1"] += g1
        G["ck"] += ck1
        print("| %s %s | %d/s | %d (%d) | %d | %s; %s | %.3g | %s; %s | %s; %s; %s | %s; %s; %s | %s; %s | %s; %s | %s / %s / %s | %s / %s / %s | %s / %s; %s | x%.1f | %.0f%% -> %.0f%% (%.0f%%) |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], cps, len(ok), prim, sem, f"${min(din):,.0f}", f"${med(din):,.0f}", med([e["total0"] for e in ok]),
            mm(med(p1)), mm(pct(p1, .9)), mm(med(g1)), mm(pct(g1, .9)), mm(max(g1)), mm(med(g10)), mm(pct(g10, .9)), mm(max(g10)),
            mm(pct(g10n, .9)), mm(max(g10n)), mm(pct(g15, .9)), mm(max(g15)), am(300, 2), am(600, 2), am(fim_m, 2), am(300, 4), am(600, 4),
            am(fim_m, 4), f4.fmtk(med(u7n)), mm(med(u7l)) if u7l else "-", mm(pct(u7l, .9)) if u7l else "-", med(cres) if cres else 0,
            100 * med(ck0), 100 * med(ck1), 100 * min(ck1)), flush=True)
    if G["gap15"]:
        print("- TODAS: maior gap sem compra nos 15 min p90 %s (max %s); 1o gerador novo p90 %s (max %s); 1 clique / renda no fim min %.0f%%" % (
            mm(pct(G["gap15"], .9)), mm(max(G["gap15"])), mm(pct(G["gen1"], .9)), mm(max(G["gen1"])), 100 * min(G["ck"])))


def sec_ident():
    on, off = carregar_corridas("on"), carregar_corridas("off")
    print("\n## Nada muda antes: templo LIGADO x DESLIGADO, mesmo jogador (mesma semente), ate a campanha da 1a vitoria sobre o campeao mundial")
    print("| combinacao | cps | jogadores iguais ate o 1o cinturao mundial | campanhas comparadas | vitorias comparadas | "
          "Legado/campanha depois do 1o mundial: sem -> com templo (med) | 1o mundial (camp med) sem -> com | Legado a mais na campanha do 1o mundial (med; max) |")
    print("|---|---|---|---|---|---|---|---|")
    tot = ig = 0
    for chave in sorted(on):
        if chave not in off:
            continue
        a, k, cps = chave
        iguais = camps = vits = 0
        l0, l1, w0, w1, dl = [], [], [], [], []
        for p_on, p_off in zip(on[chave], off[chave]):
            kw = p_off["wb"][0] if p_off["wb"] else 10 ** 6
            ok = (p_on["wb"][:1] == p_off["wb"][:1])
            for x, y in zip(p_off["recs"], p_on["recs"]):
                if x["k"] > kw:
                    break
                camps += 1
                vits += len(x["vit_t"])
                if x["k"] < kw:
                    ok = ok and x["vit_t"] == y["vit_t"] and x["fim"] == y["fim"] and x["legado"] == y["legado"]
                else:          # a campanha da 1a vitoria sobre o campeao: lutas iguais; o fim e o Legado podem mudar DEPOIS (estadia)
                    ok = ok and x["vit_t"] == y["vit_t"] and x["fim"][:1] == y["fim"][:1]
                    dl.append(y["legado"] - x["legado"])
            iguais += ok
            if p_off["wb"]:
                w0.append(p_off["wb"][0])
                l0 += [r["legado"] for r in p_off["recs"] if r["k"] > p_off["wb"][0]]
            if p_on["wb"]:
                w1.append(p_on["wb"][0])
                l1 += [r["legado"] for r in p_on["recs"] if r["k"] > p_on["wb"][0]]
        tot += len(on[chave])
        ig += iguais
        print("| %s %s | %d/s | %d de %d | %d | %d | %s -> %s | %s -> %s | %s; %s |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], cps, iguais, len(on[chave]), camps, vits, "%.0f" % med(l0) if l0 else "-",
            "%.0f" % med(l1) if l1 else "-", f4.fmtk(med(w0)) if w0 else "-", f4.fmtk(med(w1)) if w1 else "-",
            "%.0f" % med(dl) if dl else "-", "%.0f" % max(dl) if dl else "-"))
    print("- TOTAL: %d de %d jogadores iguais ate a campanha do 1o cinturao mundial (inclusive)" % (ig, tot))


def sec_teto():
    """O teto de sempre (fase8b1_sim.sec_ronda, via 8b2 com a ELITE cheia) com os 4 mundiais como trechos novos. O robo da forca muda para
    o complexo na vitoria sobre o campeao nacional (remendo da 9b) e luta a liga mundial com os premios mundiais; o templo nao entra
    (desligado aqui: ele so existe depois da ultima luta)."""
    os.environ["SIM_9C_ON"] = "0"
    os.environ["SIM_STAY8"] = "0"
    b1.NAC_IDS = list(b1.NAC_IDS) + list(b9.MUN_IDS)
    b1.sec_ronda(["teto"])


def sec_exportar():
    """Contas exatas para o Godot (tests/data/fase9c1_casos.json): precos do gerador do templo (0..40), reforcos, 7a melhoria, mudanca,
    mult do local e a tabela da dica de 2a arte contra o campeao mundial."""
    casos = {
        "_doc": "Fase 9c1 (docs/fases/fase9c1-design.md). Gerado por tools/sim/fase9c1_sim.py exportar a partir de data/temple.json.",
        "move": {"cost": LOC9["move"]["cost"], "requires": LOC9["move"]["requires"], "training_mult": LOC9["training_mult"]},
        "mult_local": [{"gym_training_bonus": x, "mult": LOC9["training_mult"] * (1.0 + x)} for x in (0.0, 0.5, 1.25)],
        "climbers_cost": [{"n": i, "cost": f2.custo_gerador(GEN9, i)} for i in range(0, 41)],
        "climbers_production": [{"qtd": q, "refs": r, "base_s": GEN9["production"] * q * (2 ** r)} for q in (1, 5, 10) for r in range(0, 5)],
        "climbers_upgrades": [{"id": u["id"], "need": u["need"], "cost": u["cost"], "mult": u["mult"]} for u in REFS9],
        "apparatus_upgrades": [{"apparatus": u["apparatus"], "id": u["id"], "cost": u["cost"], "multiplier": u["multiplier"]}
                               for u in T9["apparatus_upgrades"]],
        "objects": [{"id": o["id"], "source_line": o["source_line"]} for o in T9["objects"]],
        "bento_plan_b_tip": T9["bento_plan_b_tip"]["by_type"],
    }
    p = os.path.join(RAIZ, "tests", "data", "fase9c1_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d precos do gerador)" % (p, len(casos["climbers_cost"])))


def main():
    secs = sys.argv[1:] or ["templo"]
    f8._init8(quieto=True)
    os.environ["SIM_STAY8"] = "0"
    n, K = int(os.environ.get("SIM_N9", "11")), int(os.environ.get("SIM_K9", "18"))
    print("9c1 %s; 9b %s; base %s (%s)" % ("com templo.json" if T9 else "SEM templo.json", "LIGADA" if b9.ON else "DESLIGADA", b1.BASE,
                                           b1.MODO8B), flush=True)
    if "rodar" in secs:
        sec_rodar(n, K, "on")
    if "base" in secs:
        sec_rodar(n, K, "off")
    if "templo" in secs:
        sec_templo()
    if "ident" in secs:
        sec_ident()
    if "teto" in secs:
        sec_teto()
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
