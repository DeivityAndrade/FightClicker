"""Simulacao da Fase 10f2 (Regiao DOJO da arvore + medicoes do fim da Fase 10). Design: docs/fases/fase10f2-design.md.
Valores: data/dojo.json -> skill_tree (quando o Programador gravar); ate la vale o PADRAO_ARVORE daqui (os numeros do design §2).

Roda em cima do fase10f1_sim.py (pilha inteira + torneio secreto + dojo + volta da vitoria). So ACRESCENTA:
  1. regiao DOJO (trava 'dojo' = a linhagem ja mudou para o dojo; permanent.dojo_reached), nos com efeitos que ja existem; o robo compra
     como sempre (o mais barato que cabe, depois de LINHAGEM/ELITE/TEMPLO/degraus);
  2. estadia no dojo = SIM_10F1_STINT (padrao AQUI: 600 s = o aviso dos 10 min; o robo passa o posto quando o HUD pede);
  3. medidas: quando a regiao abre, o Legado guardado nessa hora, campanhas ate fechar; tempo da campanha inteira por degrau de inicio
     (F5: centro -> dojo); chegada ao dojo (renda, 1o COMPASSO, clique / renda) para o teste no motor; teto com tudo junto.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10f2_sim.py [secao ...]
Secoes:
  carreira   SIM_N10D (10) x SIM_K10F2 (30) x combinacoes (SIM_COMBOS), 4/s; grava em SIM_10F2_OUT (SIM_10F2_ON=0: sem a regiao)
  legado     abertura da regiao, Legado guardado, Legado por campanha depois, campanhas ate fechar (cada no e a regiao inteira)
  f5         tempo da campanha inteira (comeco -> chegada ao dojo; e com a estadia) por degrau de inicio, mediana e p90
  chegada    a chegada ao dojo (com e sem a regiao): renda, 1o COMPASSO, clique / renda: a referencia do teste no motor
  ident      com a regiao x sem (SIM_10F2_BASE): mesmo jogador igual ate a 1a compra de no do DOJO (inclusive a campanha da compra)
  ganho      com x sem: campanhas que chegam ao dojo, tempo ate o dono, Legado por campanha, depois de a regiao fechar
  teto       o teto de sempre (fase10d1_sim.sec_teto: forca, sem calendario, arvore/hall/CENTRO cheios + O LENCOL) com a regiao DOJO
             na arvore cheia. Rodar com SIM_10C2_TETO=1 (o remendo vale no import, tambem nos processos do Pool)
  exportar   tests/data/fase10f2_casos.json (nos, custos, bonus com a regiao, rasgo, botao, referencia do teste no motor)
Alavancas: SIM_10F2_CUSTO="c1,c2,c3,c4" (na ordem de PADRAO_ARVORE), SIM_10F2_ON, SIM_10F1_STINT, SIM_N10D, SIM_K10F2, SIM_10F2_S0.

Nota (pct): pct(v, q) e o do fase4_sim: q e FRACAO (0,9). pct(v, 90) devolve o MAXIMO. Aqui so se usa pct(v, .9).
"""
import json
import math
import os
import sys
from multiprocessing import Pool

os.environ.setdefault("SIM_10F1_STINT", "600")
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10f1_sim as f1  # noqa: E402
import polimento1_sim as p1  # noqa: E402  (ja carregado pela pilha: _perk com o perk_bonus do P1d, fator_marcas)

e2, d1, b1, f8, P = f1.e2, f1.d1, f1.b1, f1.f8, f1.P
b2 = f1.b2
med, pct, mm, NOME = f1.med, f1.pct, f1.mm, f1.NOME
RAIZ = f1.RAIZ
f5 = sys.modules["fase5_sim"]
GEN, LOC, VL = f1.GEN, f1.LOC, f1.VL

# =================================================================== dados (PADRAO = design §2 ate o Programador gravar dojo.json -> skill_tree)
PADRAO_ARVORE = {
    "region": {"id": "dojo", "name": "DOJO", "lock": "dojo", "icon": "region_dojo"},
    "nodes": [
        {"id": "doj_margin", "region": "dojo", "kind": "small", "pos": [30, 0], "root": True, "lock": "dojo",
         "neighbors": ["tpl_bell", "doj_pencil", "doj_ring"], "cost": 60000,
         "effect": {"type": "passive_bonus", "value": 0.5}},
        {"id": "doj_pencil", "region": "dojo", "kind": "small", "pos": [32, -1], "root": False, "lock": "dojo",
         "neighbors": ["doj_margin", "doj_day"], "cost": 80000,
         "effect": {"type": "click_bonus", "value": 0.5}},
        {"id": "doj_ring", "region": "dojo", "kind": "milestone", "pos": [32, 1], "root": False, "lock": "dojo",
         "neighbors": ["doj_margin", "doj_day"], "cost": 100000,
         "effect": {"type": "gym_training_bonus", "value": 0.5}},
        {"id": "doj_day", "region": "dojo", "kind": "milestone", "pos": [34, 0], "root": False, "lock": "dojo",
         "neighbors": ["doj_pencil", "doj_ring"], "cost": 130000,
         "effect": {"type": "prep_days_bonus", "value": 1}},
    ],
}


def carregar():
    p = os.path.join(RAIZ, "data", "dojo.json")
    T = None
    if os.path.exists(p):
        with open(p, encoding="utf-8") as fh:
            T = json.load(fh).get("skill_tree")
    if not T:
        T = json.loads(json.dumps(PADRAO_ARVORE))
    if os.environ.get("SIM_10F2_CUSTO"):
        for n, c in zip(T["nodes"], os.environ["SIM_10F2_CUSTO"].split(",")):
            n["cost"] = float(c)
    return T


ARV = carregar()
NOS = ARV["nodes"]
NOS_IDS = {n["id"] for n in NOS}
ON2 = f1.ON and os.environ.get("SIM_10F2_ON", "1") == "1"
K10F2 = int(os.environ.get("SIM_K10F2", "30"))

# =================================================================== estado da linhagem
_S2 = {}


def _zerar():
    _S2.clear()
    _S2.update({"dojo": False, "camp": [], "compras": [], "snap": None})


_zerar()
_zerar_ant = b2.f82._zerar_linhagem


def _zerar_linhagem():
    _zerar_ant()
    _zerar()


b2.f82._zerar_linhagem = _zerar_linhagem

# =================================================================== arvore: regiao DOJO
_trava_ant = f5.trava_ok
_mapa_ant = f5.mapa_de
_comprar_ant = f5.comprar_mapa


def _trava(n, flags):
    if n.get("lock") == "dojo":
        return ON2 and _S2["dojo"]
    return _trava_ant(n, flags)


def _mapa(tree):
    m = _mapa_ant(tree)
    if m is None or not ON2:
        return m
    for n in NOS:
        n2 = dict(n)
        n2["neighbors"] = [v for v in n["neighbors"] if v in m or v in NOS_IDS]
        m[n["id"]] = n2
    return m


def _comprar(mapa, comprados, legado, flags, artes_robo):
    antes = set(comprados)
    l0 = legado
    c, l = _comprar_ant(mapa, comprados, legado, flags, artes_robo)
    falta = sorted(i for i, n in mapa.items() if i not in c and i not in NOS_IDS and n.get("requires_art", "") in ("",) + tuple(artes_robo)
                   and _trava_ant(n, flags))
    _S2["compras"].append({"novos": sorted(i for i in set(c) - antes if i in NOS_IDS), "antes": l0, "sobra": l,
                           "dojo": sorted(i for i in c if i in NOS_IDS), "aberta": bool(ON2 and _S2["dojo"]), "falta_outros": len(falta)})
    _S2["comp_atual"] = sorted(c)        # os nos que valem na PROXIMA campanha (a foto da chegada usa estes)
    return c, l


f5.trava_ok = _trava
f5.mapa_de = _mapa
f5.comprar_mapa = _comprar

# =================================================================== campanha: chegada ao dojo, degrau de inicio, tempos
_mudar_ant = f1._mudar_dojo


def _mudar(self):
    _mudar_ant(self)
    dj = self.__dict__.get("dj10")
    if dj is None:
        return
    a = self.foco()
    # R1 da 10f2: o que o teste no motor precisa para comparar igual com igual.
    #  - art_seconds: tempo de sala com a arte (o jogo: arte_segundos; o bonus do Jiu-jitsu na equipe anda com ele e NAO zera no MUDAR);
    #  - perk_avg: a media da CANELA (chute rodado) que valor_clique() ja traz; o por_clique() do jogo e o clique SEM ela (o rodado e
    #    um soco a parte em clicar()). click_plain = valor_clique / perk_avg = o por_clique() do jogo.
    sala = (self.t - self.t_arte0) - (getattr(self, "t_mg", 0.0) - getattr(self, "t_mg_arte0", 0.0)) if self.arte else 0.0
    pk = p1._perk(self)
    pf = 1.0
    if pk and pk["type"] == "marks" and self.__dict__.get("_fa") == self.sig:
        ch_, mu_ = p1.mt_crit_ef(self)
        pf = p1.fator_marcas(pk, ch_, mu_)
    dj["c2x"] = {"art_seconds": float(sala), "art_crew_bonus": float(self.jj_bonus()), "perk_avg": float(pf)}
    dj["c2"] = {"saldo": float(self.saldo), "total": float(b2._renda(self)), "renda": float(self.renda_sem_mao(a)),
                "clique": float(self.valor_clique(a)), "cps": float(self.cps), "media_crit": float(self.media_crit),
                "custo0": float(f1.f2.custo_gerador(GEN, 0)), "loc": float(self.loc),
                "b": {k: float(self.b.get(k, 0.0)) for k in ("click_bonus", "passive_bonus", "gym_training_bonus", "crew_click_bonus")}}
    if os.environ.get("SIM_10F2_SNAP") == "1" and _S2["snap"] is None:
        _S2["snap"] = _foto(self)


f1._mudar_dojo = _mudar


def _simples(v, prof=0):
    if isinstance(v, (int, float, str, bool)) or v is None:
        return v
    if prof > 2:
        return None
    if isinstance(v, (list, tuple, set)):
        r = [_simples(x, prof + 1) for x in v]
        return r if len(r) <= 64 else None
    if isinstance(v, dict):
        r = {str(k): _simples(x, prof + 1) for k, x in v.items()}
        return r if len(r) <= 64 else None
    return None


def _foto(self):
    """Estado do robo na chegada ao dojo, logo DEPOIS do MUDAR (ids do jogo): o que o teste no motor monta no save."""
    st = self.__dict__.get("_p1d", {})
    f6 = sys.modules["fase6c2_sim"]
    cheio = f6.efeitos_hall(set(f6.HALL_CHEIO_IDS), int(self.h.get("retratos_contam", 0)))
    c2_ = self.dj10["c2"]
    return {
        "campaign": self.k, "art": self.arte, "art_apparatus": self.sig, "attributes": [float(x) for x in self.attr],
        "training": float(self.saldo), "money_after_move": float(self.dinheiro),
        "generators": {k: int(v) for k, v in self.qtd.items()}, "paid_generators": {k: int(v) for k, v in self.pqtd.items()},
        "apparatus_owned": sorted(self.owned), "apparatus_levels": {k: int(v) for k, v in self.nivel.items()},
        "crew_upgrades": sorted(st.get("refs", [])), "megaphone": int(st.get("mega", 0)), "whistle": bool(st.get("apito")),
        "school_lessons": int(st.get("aulas", 0)), "school_material": int(st.get("material", 0)),
        "metronome_level": int(self.metro), "glove_level": int(self.luva), "crew_click": int(self.cc),
        "skill_nodes": list(_S2.get("comp_atual", [])), "hall_full": {k: v for k, v in self.h.items() if k != "start_training"} ==
        {k: v for k, v in cheio.items() if k != "start_training"}, "portraits_counted": int(self.h.get("retratos_contam", 0)),
        "check": {"mult_local": float(self.loc), "hall_mult": float(self.hm), "hall_crew": float(self.hcrew),
                  "click_bonus": float(self.b.get("click_bonus", 0.0)), "passive_bonus": float(self.b.get("passive_bonus", 0.0)),
                  "gym_training_bonus": float(self.b.get("gym_training_bonus", 0.0)), "crew_click_bonus": float(self.b.get("crew_click_bonus", 0.0)),
                  "art_rule_bonus": float(self.b.get("art_rule_bonus", {}).get(self.arte or "", 0.0)), "media_crit": float(self.media_crit)},
        "expected": {"total_per_s_4cps": c2_["total"], "passive_per_s": c2_["renda"], "click": c2_["clique"],
                     "first_compass_cost": c2_["custo0"],
                     "first_compass_s": max(0.0, c2_["custo0"] - c2_["saldo"]) / c2_["total"] if c2_["total"] > 0 else None,
                     "click_over_passive": c2_["clique"] / c2_["renda"] if c2_["renda"] > 0 else None,
                     # R1: 'click' e a MEDIA com a CANELA; 'click_plain' = por_clique() do jogo (sem o rodado); art_crew_bonus = bonus_arte_equipe()
                     "click_plain": c2_["clique"] / self.dj10["c2x"]["perk_avg"], "click_perk_avg": self.dj10["c2x"]["perk_avg"],
                     "art_crew_bonus": self.dj10["c2x"]["art_crew_bonus"]},
        "art_seconds": self.dj10["c2x"]["art_seconds"],
    }


_rodar_ant = P.r2.Carreira2a.rodar


def _rodar(self):
    if getattr(self, "_r10f2", False):
        return _rodar_ant(self)
    self._r10f2 = True
    lv = int(self.b.get("start_location", 0) or 0)
    r = _rodar_ant(self)
    dj = self.__dict__.get("dj10")
    rec = {"k": self.k, "lv": lv, "fim": self.fim[0] if self.fim else None, "t": float(self.t), "dojo": None,
           "prep": int(self.b.get("prep_days_bonus", 0) or 0)}
    if dj is not None:
        if ON2:
            _S2["dojo"] = True
        rec["dojo"] = {"t0": dj["t0"], "dur": self.t - dj["t0"], "B": dj["B"], "c2": dj.get("c2"),
                       "gen1": dj.get("gen1"), "am": {m: dj["am"][m][:4] for m in ("300", "600") if m in dj["am"]}}
    _S2["camp"].append(rec)
    return r


P.r2.Carreira2a.rodar = _rodar


def seq(args):
    _zerar()
    recs, camp, info = f1.m10.seq(args)
    return recs, list(_S2["camp"]), list(_S2["compras"]), _S2["snap"], [{"k": x.get("k"), "fim": x.get("fim"), "opp": x.get("opp"), "idx": x.get("idx"), "liga": x.get("liga")} for x in info]


# =================================================================== corridas
OUT = os.environ.get("SIM_10F2_OUT", os.path.join(os.environ.get("TEMP", "."), "f10f2_com"))


def _rodar_linha(arte, k, n, K, s0):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(4, s0 + s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=d1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


def sec_carreira():
    n = int(os.environ.get("SIM_N10D", "10"))
    s0 = int(os.environ.get("SIM_10F2_S0", "0"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        res = _rodar_linha(a, k, n, K10F2, s0)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s" % nome, flush=True)


def carregar_corridas(pasta=None):
    pasta = pasta or OUT
    out = {}
    for f in sorted(os.listdir(pasta)):
        if f.endswith(".json") and "@" in f:
            a, k = f[:-5].split("@")
            with open(os.path.join(pasta, f), encoding="utf-8") as fh:
                out[(a, int(k))] = json.load(fh)
    return out


_f = f1._f


def _p(v, q):
    return pct(v, q) if v else None


# =================================================================== legado: a regiao DOJO dura quanto?
def _jogador(pl):
    """(k de abertura, Legado guardado na abertura, k em que cada no foi comprado, k em que fechou, Legado por campanha depois)."""
    recs, camp, compras = pl[0], pl[1], pl[2]
    kab = None
    guard = None
    compra_k = {}
    leg_dep = []
    falta = None
    for r, c in zip(recs, compras):
        if kab is None and c["aberta"]:
            kab = r["k"]
            guard = c["antes"]          # o Legado guardado + o desta campanha, na hora em que a regiao aparece
            falta = c["falta_outros"]
        if kab is not None and r["k"] > kab:
            leg_dep.append(r["legado"])
        for i in c["novos"]:
            compra_k[i] = r["k"]
    fecha = max(compra_k.values()) if len(compra_k) == len(NOS_IDS) else None
    return kab, guard, compra_k, fecha, leg_dep, falta


def sec_legado():
    C = carregar_corridas()
    custo = {n["id"]: n["cost"] for n in NOS}
    tot = sum(custo.values())
    print("\n## Regiao DOJO: %s (total %s). Estadia %.0f min. Robo: o mais barato que cabe" % (
        ", ".join("%s %s" % (n["id"], _f(n["cost"])) for n in NOS), _f(tot), f1.STINT / 60))
    print("| combinacao | abriu (jog.) | abre na campanha (med) | outros nos faltando na abertura (max) | Legado guardado na abertura (med; max) | "
          "Legado/campanha depois (med; media) | custo total / Legado medio por campanha | " +
          " | ".join("%s: campanhas ate comprar (med)" % n["id"] for n in NOS) + " | regiao fecha: campanhas depois de abrir (med; p25-p75; max) | nao fechou |")
    print("|---|---|---|---|---|---|---|" + "---|" * len(NOS) + "---|---|")
    TODOS = []
    for (a, k), res in sorted(C.items()):
        J = [_jogador(pl) for pl in res]
        J = [j for j in J if j[0] is not None]
        if not J:
            print("| %s | 0 |" % NOME[(a, k)])
            continue
        ldep = [x for j in J for x in j[4]]
        media = sum(ldep) / len(ldep) if ldep else 0.0
        fech = [j[3] - j[0] for j in J if j[3] is not None]
        TODOS += fech
        cols = []
        for n in NOS:
            v = [j[2][n["id"]] - j[0] for j in J if n["id"] in j[2]]
            cols.append("%s" % (_f(med(v)) if v else "-"))
        print("| %s | %d de %d | %s | %d | %s; %s | %s; %s | %.1f | %s | %s; %s-%s; %s | %d |" % (
            NOME[(a, k)], len(J), len(res), _f(med([j[0] for j in J])), max(j[5] for j in J), _f(med([j[1] for j in J])),
            _f(max(j[1] for j in J)), _f(med(ldep)) if ldep else "-", _f(media), tot / media if media else 0, " | ".join(cols),
            _f(med(fech)) if fech else "-", _f(_p(fech, .25)), _f(_p(fech, .75)), _f(max(fech)) if fech else "-",
            len(J) - len(fech)), flush=True)
    if TODOS:
        print("- TODAS: a regiao fecha %s campanhas depois de abrir (mediana); p25 %s, p75 %s, max %s (meta 4-7 na mediana)" % (
            _f(med(TODOS)), _f(pct(TODOS, .25)), _f(pct(TODOS, .75)), _f(max(TODOS))))


# =================================================================== F5: tempo da campanha inteira por degrau de inicio
def sec_f5():
    C = carregar_corridas()
    print("\n## F5: tempo de SALA da campanha inteira que chega ao dojo, por degrau de inicio (0 garagem, 1 academia, 2 centro). "
          "'ate o dojo' = do comeco a chegada; 'com a estadia' = + %.0f min no dojo" % (f1.STINT / 60))
    print("| combinacao | degrau | campanhas | ate o dojo (med; p90; max) | com a estadia (med; p90) | campanhas desse degrau que chegam ao dojo |")
    print("|---|---|---|---|---|---|")
    G = {}
    for (a, k), res in sorted(C.items()):
        por = {}
        for pl in res:
            for c in pl[1]:
                por.setdefault(c["lv"], []).append(c)
        for lv in sorted(por):
            cs = [c for c in por[lv] if c["dojo"]]
            if not cs:
                continue
            ate = [c["dojo"]["t0"] for c in cs]
            com = [c["t"] for c in cs]
            G.setdefault(lv, []).extend(ate)
            print("| %s | %d | %d | %s; %s; %s | %s; %s | %d de %d |" % (
                NOME[(a, k)], lv, len(cs), mm(med(ate)), mm(pct(ate, .9)), mm(max(ate)), mm(med(com)), mm(pct(com, .9)), len(cs), len(por[lv])),
                flush=True)
    for lv in sorted(G):
        print("- TODAS degrau %d: ate o dojo mediana %s, p90 %s (%d campanhas)" % (lv, mm(med(G[lv])), mm(pct(G[lv], .9)), len(G[lv])))
    # as campanhas que NAO chegam ao dojo: como acabam e onde (so as corridas que gravaram o 'info')
    print("\n## Campanhas DEPOIS da 1a chegada da linhagem ao dojo: quantas chegam de novo e, as que nao chegam, como e onde acabam")
    print("| combinacao | degrau | campanhas | chegam ao dojo | nao chegam: fim (contagem) | tempo ate o fim (med; p90) | onde acabam (as 3 mais comuns) |")
    print("|---|---|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        por = {}
        tot = {}
        for pl in res:
            info = {x["k"]: x for x in pl[4]} if len(pl) > 4 and pl[4] else {}
            kab = next((c["k"] for c in pl[1] if c["dojo"]), None)
            if kab is None:
                continue
            for c in pl[1]:
                if c["k"] <= kab:
                    continue
                tot.setdefault(c["lv"], [0, 0])
                tot[c["lv"]][0] += 1
                tot[c["lv"]][1] += bool(c["dojo"])
                if not c["dojo"]:
                    por.setdefault(c["lv"], []).append((c, info.get(c["k"])))
        for lv in sorted(por):
            L = por[lv]
            fins = {}
            onde = {}
            for c, x in L:
                fins[c["fim"]] = fins.get(c["fim"], 0) + 1
                if x and x.get("opp"):
                    o = x["opp"] if isinstance(x["opp"], str) else str(x["opp"])
                    onde[o] = onde.get(o, 0) + 1
            t = [c["t"] for c, _ in L]
            top = sorted(onde.items(), key=lambda kv: -kv[1])[:3]
            print("| %s | %d | %d | %d | %s | %s; %s | %s |" % (NOME[(a, k)], lv, tot[lv][0], tot[lv][1], ", ".join("%s %d" % kv for kv in sorted(fins.items())),
                                                     mm(med(t)), mm(pct(t, .9)), ", ".join("%s %d" % kv for kv in top) if top else "-"))


# =================================================================== chegada: a referencia do teste no motor
def sec_chegada():
    C = carregar_corridas()
    print("\n## Chegada ao dojo (todas as estadias): renda total/s (4 cliques/s), renda sem a mao, 1 clique, 1o COMPASSO = max(0, custo - saldo) / "
          "renda total, clique / renda sem a mao. 'sem DOJO' = estadias antes de qualquer no da regiao")
    print("| combinacao | nos do DOJO | estadias | renda total/s (med; p10-p90) | renda sem a mao (med) | 1 clique (med) | 1o COMPASSO calculado (med; p90; max) | "
          "1o COMPASSO no robo (med; p90) | clique / renda (med; min) |")
    print("|---|---|---|---|---|---|---|---|---|")
    REF = {}
    for (a, k), res in sorted(C.items()):
        grupos = {}
        for pl in res:
            comp = pl[2]
            for i, c in enumerate(pl[1]):
                if not c["dojo"] or not c["dojo"].get("c2"):
                    continue
                n_doj = len(comp[i - 1]["dojo"]) if i > 0 else 0       # nos comprados ANTES desta campanha
                grupos.setdefault(n_doj, []).append(c["dojo"])
        for nd in sorted(grupos):
            E = grupos[nd]
            tot = [e["c2"]["total"] for e in E]
            ren = [e["c2"]["renda"] for e in E]
            ck = [e["c2"]["clique"] for e in E]
            g1c = [max(0.0, e["c2"]["custo0"] - e["c2"]["saldo"]) / e["c2"]["total"] for e in E]
            g1r = [e["gen1"] for e in E if e["gen1"] is not None]
            cr = [e["c2"]["clique"] / e["c2"]["renda"] for e in E if e["c2"]["renda"] > 0]
            print("| %s | %d | %d | %.2g; %.2g-%.2g | %.2g | %.2g | %s; %s; %s | %s; %s | %.0f%%; %.0f%% |" % (
                NOME[(a, k)], nd, len(E), med(tot), pct(tot, .1), pct(tot, .9), med(ren), med(ck), mm(med(g1c)), mm(pct(g1c, .9)),
                mm(max(g1c)), mm(med(g1r)) if g1r else "-", mm(pct(g1r, .9)) if g1r else "-", 100 * med(cr), 100 * min(cr)), flush=True)
            REF.setdefault("%s@%d" % (a, k), {})[str(nd)] = {
                "stays": len(E), "total_per_s_med": med(tot), "total_per_s_p10": pct(tot, .1), "total_per_s_p90": pct(tot, .9),
                "passive_per_s_med": med(ren), "click_med": med(ck), "first_compass_s_med": med(g1c), "first_compass_s_p90": pct(g1c, .9),
                "click_over_passive_med": med(cr), "click_over_passive_min": min(cr)}
    return REF


# =================================================================== ident e ganho
def sec_ident():
    base = os.environ.get("SIM_10F2_BASE", os.path.join(os.environ.get("TEMP", "."), "f10f2_sem"))
    on, off = carregar_corridas(), carregar_corridas(base)
    print("\n## Sem os nos = igual: com a regiao (%s) x sem (%s), mesmo jogador, ate a campanha da 1a compra de no do DOJO (inclusive)" % (OUT, base))
    print("| combinacao | jogadores iguais | campanhas comparadas | jogadores que compraram algum no |")
    print("|---|---|---|---|")
    tot = ig = 0
    for chave in sorted(on):
        if chave not in off:
            continue
        iguais = camps = compr = 0
        for p_on, p_off in zip(on[chave], off[chave]):
            k1 = next((r["k"] for r, c in zip(p_on[0], p_on[2]) if c["novos"]), 10 ** 6)
            compr += k1 < 10 ** 6
            ok = True
            for x, y in zip(p_off[0], p_on[0]):
                if x["k"] > k1:
                    break
                camps += 1
                ok = ok and x["fim"] == y["fim"] and x["legado"] == y["legado"] and abs(x["t"] - y["t"]) < 1e-6 and x.get("vit") == y.get("vit")
            iguais += ok
        tot += len(on[chave])
        ig += iguais
        print("| %s | %d de %d | %d | %d |" % (NOME[chave], iguais, len(on[chave]), camps, compr))
    print("- TOTAL: %d de %d jogadores iguais ate a 1a compra (inclusive)" % (ig, tot))


def sec_ganho():
    base = os.environ.get("SIM_10F2_BASE", os.path.join(os.environ.get("TEMP", "."), "f10f2_sem"))
    on, off = carregar_corridas(), carregar_corridas(base)
    print("\n## Ganho da regiao: campanhas depois de a regiao FECHAR (com) x as mesmas campanhas (sem), mesmo jogador")
    print("| combinacao | campanhas | chegam ao dojo: sem -> com | tempo ate o dojo (med): sem -> com | Legado/campanha (med): sem -> com | "
          "Legado/campanha (media): sem -> com | Legado por minuto de sala: sem -> com |")
    print("|---|---|---|---|---|---|---|")
    for chave in sorted(on):
        if chave not in off:
            continue
        n = c0 = c1_ = 0
        t0, t1, l0, l1, d0, d1 = [], [], [], [], [], []
        for p_on, p_off in zip(on[chave], off[chave]):
            kab, _, _, fecha, _, _ = _jogador(p_on)
            if fecha is None:
                continue
            cam_on = {c["k"]: c for c in p_on[1]}
            cam_off = {c["k"]: c for c in p_off[1]}
            ron = {r["k"]: r for r in p_on[0]}
            roff = {r["k"]: r for r in p_off[0]}
            for kk in ron:
                if kk <= fecha or kk not in roff:
                    continue
                n += 1
                a_, b_ = cam_off.get(kk), cam_on.get(kk)
                c0 += bool(a_ and a_["dojo"])
                c1_ += bool(b_ and b_["dojo"])
                if a_ and a_["dojo"]:
                    t0.append(a_["dojo"]["t0"])
                if b_ and b_["dojo"]:
                    t1.append(b_["dojo"]["t0"])
                l0.append(roff[kk]["legado"])
                l1.append(ron[kk]["legado"])
                d0.append(roff[kk]["t_fim"] - roff[kk]["t_ini"])
                d1.append(ron[kk]["t_fim"] - ron[kk]["t_ini"])
        if n:
            print("| %s | %d | %d -> %d | %s -> %s | %s -> %s | %s -> %s | %.0f -> %.0f |" % (
                NOME[chave], n, c0, c1_, mm(med(t0)) if t0 else "-", mm(med(t1)) if t1 else "-", _f(med(l0)), _f(med(l1)),
                _f(sum(l0) / n), _f(sum(l1) / n), 60 * sum(l0) / sum(d0), 60 * sum(l1) / sum(d1)), flush=True)


# =================================================================== teto
def sec_teto():
    if os.environ.get("SIM_10C2_TETO") != "1":
        raise SystemExit("rodar o teto com SIM_10C2_TETO=1 (o remendo do teto vale no import, tambem nos processos do Pool)")
    print("\n## Teto com a regiao DOJO %s na arvore cheia (%s)" % ("LIGADA" if ON2 else "DESLIGADA", ", ".join(n["id"] for n in NOS)))
    d1.sec_teto()


# =================================================================== sonda (estado do robo na chegada ao dojo: base do teste no motor)
def sec_sonda():
    os.environ["SIM_10F2_SNAP"] = "1"
    out = {}
    for (a, k) in d1._combos():
        d1._init_w(a, k, True)
        os.environ["SIM_9A_B"] = ""
        os.environ["SIM_STAY8"] = "0"
        for s in range(int(os.environ.get("SIM_10F2_SONDA_N", "3"))):
            r = seq(b1._tarefa(4, s, K10F2, a))
            if r[3] is not None:
                out["%s@%d" % (a, k)] = {"seed": s, "state": r[3]}
                print("- %s: semente %d, %d campos" % (NOME[(a, k)], s, len(r[3])), flush=True)
                break
    p = os.path.join(os.environ.get("TEMP", "."), "f10f2_sonda.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
    print("gravado %s" % p)


# =================================================================== exportar
RASGO = {  # design §5: os 6 pontos novos (x, y, espelhado) do quadro 120x120; a linha visivel e 62x92 a partir de (+14|+45, +14)
    "spots": [[136, 20, 0], [430, 36, 0], [40, 40, 0], [410, 100, 1], [100, 110, 1], [480, 40, 0]],
    "line_rect": {"x0": 14, "x0_mirrored": 45, "y0": 14, "w": 62, "h": 92},
    "r_box": [222, 118, 32, 32], "r_margin": 8, "target": [273, 150, 98, 142],
}


def _ret(sp):
    L = RASGO["line_rect"]
    x0 = L["x0_mirrored"] if sp[2] else L["x0"]
    return [sp[0] + x0, sp[1] + L["y0"], L["w"], L["h"]]


def _cruza(a, b):
    return a[0] < b[0] + b[2] and b[0] < a[0] + a[2] and a[1] < b[1] + b[3] and b[1] < a[1] + a[3]


def sec_exportar():
    custo = {n["id"]: n["cost"] for n in NOS}
    m = RASGO["r_margin"]
    rb = RASGO["r_box"]
    rbm = [rb[0] - m, rb[1] - m, rb[2] + 2 * m, rb[3] + 2 * m]
    ret = [_ret(sp) for sp in RASGO["spots"]]
    for i, r in enumerate(ret):
        assert not _cruza(r, rbm), "ponto %d cruza o R" % (i + 1)
        assert not _cruza(r, RASGO["target"]), "ponto %d cruza o alvo" % (i + 1)
    casos = {
        "_doc": "Fase 10f2 (docs/fases/fase10f2-design.md). Gerado por tools/sim/fase10f2_sim.py exportar a partir de data/dojo.json -> skill_tree "
                "(ou do PADRAO_ARVORE do simulador, igual ao design §2).",
        "region": ARV["region"],
        "nodes": [{"id": n["id"], "kind": n["kind"], "root": n["root"], "lock": n["lock"], "neighbors": n["neighbors"], "cost": n["cost"],
                   "effect": n["effect"]} for n in NOS],
        "total_cost": sum(custo.values()),
        "new_neighbor_of_old_node": {"tpl_bell": "doj_margin"},
        "bonus_examples": [],
        "mult_local_dojo": [],
        "tear_spots": [{"spot": "dojo_tear_spot_%d" % (i + 1), "value": sp, "line_rect": ret[i]} for i, sp in enumerate(RASGO["spots"])],
        "tear_forbidden": {"r_box_with_margin": rbm, "target": RASGO["target"]},
        "main_button": [],
    }
    base = {"click_bonus": 4.25, "passive_bonus": 3.2, "gym_training_bonus": 2.0, "prep_days_bonus": 2}   # arvore cheia de antes, sem nos de arte (com GATO PRETO)
    for comp in ([], ["doj_margin"], ["doj_margin", "doj_pencil"], ["doj_margin", "doj_ring"], [n["id"] for n in NOS]):
        b = dict(base)
        for i in comp:
            ef = next(n for n in NOS if n["id"] == i)["effect"]
            b[ef["type"]] = b.get(ef["type"], 0) + ef["value"]
        casos["bonus_examples"].append({"bought": comp, "before": base, "after": b})
    for g in (2.0, 2.5):
        casos["mult_local_dojo"].append({"gym_training_bonus": g, "mult": LOC["training_mult"] * (1.0 + g)})
    # botao principal no dojo (design §3): modo e destaque por tempo de sala, a partir da curva da volta
    for s in (0, 1, 299.9, 599.9, 600, 1200, 2399.9, 2400, 5000):
        casos["main_button"].append({"location": "dojo", "s": s, "mode": "retire", "highlight": s >= VL["hint_s"], "done": s >= VL["end_s"]})
    casos["main_button"].append({"location": "temple", "s": 0, "mode": "fight", "highlight": False, "done": False})
    ref_p = os.path.join(os.environ.get("TEMP", "."), "f10f2_ref.json")
    if os.path.exists(ref_p):
        with open(ref_p, encoding="utf-8") as fh:
            casos["engine_reference"] = json.load(fh)
    sonda_p = os.path.join(os.environ.get("TEMP", "."), "f10f2_sonda.json")
    if os.path.exists(sonda_p):
        with open(sonda_p, encoding="utf-8") as fh:
            casos["engine_states"] = {
                "_doc": "Estado REAL do robo (fase10f2_sim.py sonda) logo depois do MUDAR para o dojo, na 1a campanha que vence o dono do "
                        "torneio, 1 jogador por combinacao. O teste no motor monta o save com isto, confere 'check' (montagem: tolerancia 1e-6) "
                        "e compara 'expected' com o motor (tolerancia 2x para cima e para baixo). Ver design §4.",
                "tolerance": 2.0, "cps": 4, "combos": json.load(fh)}
    p = os.path.join(RAIZ, "tests", "data", "fase10f2_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s" % p)


def sec_ref():
    """Grava em %TEMP%/f10f2_ref.json a referencia do teste no motor (sec_chegada, so as estadias sem nos do DOJO)."""
    REF = sec_chegada()
    out = {"_doc": "Mediana do simulador na chegada ao dojo, estadias SEM nos da regiao DOJO (n_doj 0). Tolerancia do teste: 2x para cima e para baixo.",
           "combos": {c: v.get("0") for c, v in REF.items() if v.get("0")}}
    p = os.path.join(os.environ.get("TEMP", "."), "f10f2_ref.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
    print("gravado %s" % p)


def main():
    secs = sys.argv[1:] or ["legado"]
    print("10f2 %s; regiao DOJO %s; estadia %.0f s; %s" % (
        "data/dojo.json" if os.path.exists(os.path.join(RAIZ, "data", "dojo.json")) else "-", "LIGADA" if ON2 else "DESLIGADA", f1.STINT,
        ", ".join("%s %s %s+%s" % (n["id"], _f(n["cost"]), n["effect"]["type"], n["effect"]["value"]) for n in NOS)), flush=True)
    for s in secs:
        {"carreira": sec_carreira, "legado": sec_legado, "f5": sec_f5, "chegada": sec_chegada, "ident": sec_ident, "ganho": sec_ganho,
         "teto": sec_teto, "sonda": sec_sonda, "exportar": sec_exportar, "ref": sec_ref}[s]()


if __name__ == "__main__":
    main()
