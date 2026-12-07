"""Simulacao da Fase 9b (Liga mundial): 4 lutas saindo do COMPLEXO (3 mundiais que fecham uma arte cada e o campeao mundial, a lenda
que 'le o seu jeito'), cinturao mundial, ritmo (campanhas do 1o nacional ao 1o mundial), equilibrio das 6 combinacoes com e sem a 2a
arte, tempo morto no complexo, Legado (LINHAGEM e ELITE) e os vetores para o motor real (tools/sim/fase9b_motor.gd).

Design: docs/fases/fase9b-design.md. Valores: data/league_world.json. Roda em cima do fase9a_sim.py (robo do jogo de hoje: P1d + liga
nacional + complexo + ELITE + LINHAGEM + plano B); so ACRESCENTA (nenhum arquivo antigo e editado; os remendos ficam aqui):
  1. os 4 mundiais no fim da escada (no simulador com location "gym", para o laco antigo tratar como "depois da academia"; no jogo
     eles tem location "elite");
  2. a mudanca para o complexo acontece NA HORA em que o robo vence o campeao nacional (o mesmo $100.000 e x8 da 8b2; a estadia de
     15 min da 8b2 sai: o robo fica no complexo seguindo o calendario mundial, a regra de sempre: antes da data so luta no VERDE, no dia
     luta no AMARELO e passa o posto no VERMELHO);
  3. o campeao mundial le o jeito PRINCIPAL do jogador: locks = {seu_tipo: read[seu_tipo]} (mesma conta do James preparado). O tipo do
     plano B fica livre, entao o plano B entra contra ele (regra da 9a).
SIM_9B_ON=0 (ou sem data/league_world.json) = robo da 9a, byte a byte (o T_MAX e o mesmo).

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase9b_sim.py [secao ...]
Secoes:
  sonda      mundiais impossiveis e data longe: atributos (F+A+R) do robo X min depois de chegar ao complexo, por campanha
  rodar      roda as linhas (SIM_9B_LINHAS "boxing:1:bjj,..." ou as 18) e grava em SIM_9B_OUT
  campanha   com as corridas gravadas: 1o mundial (campanhas depois do 1o nacional), tempo, equilibrio, morto no complexo, clique, tela,
             onde empaca, Legado (LINHAGEM / ELITE)
  vetores    grava em tools/sim/fase9b_vetores.json a mediana dos atributos com que cada combinacao lutou com cada mundial (para o motor real)
  ident      o mesmo jogador com e sem a liga mundial: tudo igual ate a vitoria sobre o campeao nacional (inclusive)
Alavancas: SIM_9B_ADV="opp_mun_1=F,A,R;..." (atributos), SIM_9B_DIAS="d1,d2,d3,d4", SIM_9B_LOCK="opp_mun_1.fast_hands.ko_cap=0.3;..."
('read' no campeao: opp_mun_champ.read.shin.spin_ko=0.3), SIM_9B_PRIZE="m,f;m,f;m,f;m,f", SIM_9B_ESC="x" (multiplica F/A/R dos 4),
SIM_N9 (jogadores; 8), SIM_K9 (campanhas; 20), SIM_CPS, SIM_9B_OUT (pasta das corridas).
"""
import copy
import json
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase9a_sim as a9  # noqa: E402  (9a + 8b2 + 8b1 + pilha do P1d)

b2, b1, f8, f5, f4, f2 = a9.b2, a9.b1, a9.f8, a9.f5, a9.f4, a9.f2
P = b2.P
med, pct, mm = f4.mediana, f4.pct, f4.mm
RAIZ = f2.RAIZ
TIPO_DA = f8.TIPO_DA
NOME_T = b1.NOME_T
ARTES = a9.ARTES
TIPO1 = a9.TIPO1


# =================================================================== dados
def carregar():
    p = os.path.join(RAIZ, "data", "league_world.json")
    if not os.path.exists(p):
        return None, []
    with open(p, encoding="utf-8") as fh:
        L = json.load(fh)
    ops = [copy.deepcopy(o) for o in L["opponents"]]
    esc = float(os.environ.get("SIM_9B_ESC", "1"))
    for o in ops:
        for c in ("strength", "agility", "endurance"):
            o[c] = float(o[c]) * esc
    if os.environ.get("SIM_9B_ADV"):
        for item in os.environ["SIM_9B_ADV"].split(";"):
            i, v = item.split("=")
            F, A, R = (float(x) for x in v.split(","))
            next(o for o in ops if o["id"] == i).update(strength=F, agility=A, endurance=R)
    if os.environ.get("SIM_9B_DIAS"):
        for o, d in zip(ops, os.environ["SIM_9B_DIAS"].split(",")):
            o["prep_days"] = int(d)
    if os.environ.get("SIM_9B_PRIZE"):
        for o, v in zip(ops, os.environ["SIM_9B_PRIZE"].split(";")):
            mo, fa = v.split(",")
            o["prize_money"], o["prize_fame"] = float(mo), float(fa)
    if os.environ.get("SIM_9B_LOCK"):
        for item in os.environ["SIM_9B_LOCK"].split(";"):
            k, v = item.split("=")
            pt = k.split(".")
            o = next(x for x in ops if x["id"] == pt[0])
            if pt[1] == "read":
                o["passive"].setdefault("read", {}).setdefault(pt[2], {})[pt[3]] = float(v)
            else:
                o["passive"].setdefault("locks", {}).setdefault(pt[1], {})[pt[2]] = float(v)
    if os.environ.get("SIM_9B_SONDA") == "1":     # sonda: ninguem vence e a data fica longe (o robo so treina no complexo)
        for o in ops:
            o.update(strength=1e18, agility=1e18, endurance=1e18, prep_days=int(os.environ.get("SIM_9B_SONDA_DIAS", "120")))
            o["passive"] = {}
    return L, ops


LIGA, MUN = carregar()
ON = bool(MUN) and os.environ.get("SIM_9B_ON", "1") == "1"
MUN_IDS = [o["id"] for o in MUN]
WCHAMP = next((o for o in MUN if o.get("world_belt")), MUN[-1] if MUN else None)
WCHAMP_ID = WCHAMP["id"] if WCHAMP else None
CURTO9 = {"opp_mun_1": "Mun1", "opp_mun_2": "Mun2", "opp_mun_3": "Mun3", "opp_mun_champ": "Lenda"}
f8.CURTO.update(CURTO9)
f5.OPP_CURTO.update(CURTO9)
a9.CURTO.update(CURTO9)


def _t(o):
    return (o["strength"], o["agility"], o["endurance"])


def passiva_campeao(tipo):
    """Passiva efetiva do campeao mundial para quem luta com o jeito 'tipo' ('' = sem arte: nada)."""
    pv = {"id": WCHAMP["passive"].get("id", "")}
    rd = WCHAMP["passive"].get("read", {})
    if tipo and tipo in rd:
        pv["locks"] = {tipo: dict(rd[tipo])}
    if WCHAMP["passive"].get("guard"):
        pv["guard"] = dict(WCHAMP["passive"]["guard"])
    return pv


PV_CH = {}
for o in MUN:
    if o is not WCHAMP and o.get("passive"):
        f8.PAS[_t(o)] = o["passive"]
if WCHAMP:
    for tp in [""] + list(b1.TIPOS):
        PV_CH[tp] = passiva_campeao(tp)
    f8.PAS[_t(WCHAMP)] = PV_CH[""]


def usar_leitura(tipo):
    if WCHAMP:
        f8.PAS[_t(WCHAMP)] = PV_CH.get(tipo, PV_CH[""])


# =================================================================== escada: os mundiais depois dos nacionais
_init_ant = f8._init8


def _init9b(quieto=True):
    _init_ant(quieto)
    R = f5.DADOS[0]
    R.opp = [o for o in R.opp if o["id"] not in MUN_IDS]
    if not ON:
        return
    R.opp = R.opp + [dict(o, location="gym", league="world") for o in MUN]
    for o in MUN:
        f5.CAL["prep"][o["id"]] = int(o["prep_days"])


f8._init8 = _init9b


# =================================================================== mudanca para o complexo na hora da vitoria sobre o campeao nacional
_TL = {}


def _zerar9b():
    _TL.clear()
    _TL.update({"camp": []})


_zerar9b()
_zerar_ant = b2.f82._zerar_linhagem


def _zerar_linhagem9b():
    _zerar_ant()
    _zerar9b()


b2.f82._zerar_linhagem = _zerar_linhagem9b

_treino_loc_ant = P.pc._treino_loc


def _treino_loc9b(self):
    if getattr(self, "cx9b_t0", None) is not None:
        return float(b2.LOC["training_mult"]) * (1.0 + self.b.get("gym_training_bonus", 0.0))
    return _treino_loc_ant(self)


P.pc._treino_loc = _treino_loc9b


def _mudar_complexo(self):
    custo = float(b2.LOC["move"]["cost"])
    self.din_cx9b = self.dinheiro
    if self.dinheiro + 1e-9 < custo:
        self.cx9b_sem = True
        self.fim = ("topo", self.t)
        return
    self.dinheiro -= custo
    b2._SE["elite"] = True
    self.loc = float(b2.LOC["training_mult"]) * (1.0 + self.b.get("gym_training_bonus", 0.0))
    self.gens = list(self.gens) + [b2.GEN]
    self.qtd[b2.GEN["id"]] = 0
    for a in list(self.ups):
        if a in b2.UP6:
            self.ups[a] = list(self.ups[a]) + [b2.UP6[a]]
    self.cx9b_t0 = self.t
    self.cx9b_attr0 = tuple(self.attr)
    self.cx9b_am = []
    self.cx9b_i = 0
    self.morto_antes9b = max(self.morto_pre, self.morto_max, self.morto)
    self.morto_pre, self.morto_max, self.morto = self.morto_antes9b, 0.0, 0.0
    self.cx9b_sig = [b2._sig(self)]
    self.cx9b_ev = []


SONDA_MIN = [0, 2, 5, 8, 10, 15, 20, 25, 30, 40, 50, 60]
_tl_ant = P.r2.Carreira2a.talvez_lutar


def _talvez9b(self):
    v0 = self.vitorias
    n0 = len(self.lutas)
    if ON and not self.fim and v0 < len(self.R.opp) and self.R.opp[v0]["id"] == WCHAMP_ID:
        usar_leitura(b1._tipo(self))
    _tl_ant(self)
    if not ON:
        return
    t0 = getattr(self, "cx9b_t0", None)
    if t0 is not None:
        s = b2._sig(self)
        if s != self.cx9b_sig[0]:
            self.cx9b_ev.append(self.t - t0)
            self.cx9b_sig[0] = s
        while self.cx9b_i < len(SONDA_MIN) and self.t - t0 >= 60 * SONDA_MIN[self.cx9b_i]:
            self.cx9b_am.append((SONDA_MIN[self.cx9b_i], tuple(self.attr)))
            self.cx9b_i += 1
    for l in self.lutas[n0:]:
        if l["opp"] in MUN_IDS:
            o = next(x for x in self.R.opp if x["id"] == l["opp"])
            plan_b = bool(a9.B["pas"] is not None and a9.escolhe_b(self.R, tuple(l["attr"]), _t(o), l["tat"]))
            self.mun9b.append({"opp": l["opp"], "win": bool(l["win"]), "p": l["p"], "dt": self.t - (t0 or self.t), "attr": list(l["attr"]),
                               "tat": l["tat"], "tela": l["tela"], "b": plan_b})
    if self.fim and self.fim[0] == "passou" and self.fim[2] in MUN_IDS:
        self.mun9b.append({"opp": self.fim[2], "win": None, "passou": True, "dt": self.t - (t0 or self.t), "attr": list(self.fim[3])})
    if self.vitorias <= v0:
        return
    oid = self.R.opp[v0]["id"]
    if oid == b1.CHAMP_ID and t0 is None:
        _mudar_complexo(self)
    if oid == WCHAMP_ID:
        a = self.foco()
        self.wb9b = {"t": self.t, "dt": self.t - (t0 or self.t), "clique": self.valor_clique(a), "renda": self.renda_sem_mao(a),
                     "attr": list(self.attr)}


P.r2.Carreira2a.talvez_lutar = _talvez9b

_rodar_ant = P.r2.Carreira2a.rodar        # o de fora (9a: plano B -> 8b2)


def _rodar9b(self):
    if getattr(self, "_r9b", False):
        return _rodar_ant(self)
    self._r9b = True
    self.mun9b = []
    self.wb9b = None
    r = _rodar_ant(self)
    t0 = getattr(self, "cx9b_t0", None)
    ev = getattr(self, "cx9b_ev", [])
    fim_t = self.fim[1] if self.fim else self.t

    def gap(lst, ini, fim):
        pts = [ini] + sorted(x for x in lst if ini <= x <= fim) + [fim]
        return max((b - a) for a, b in zip(pts, pts[1:])) if fim > ini else 0.0
    _TL["camp"].append({
        "k": self.k, "cx": t0 is not None, "t_cx": t0, "din_cx": getattr(self, "din_cx9b", None), "attr_cx": getattr(self, "cx9b_attr0", None),
        "am": list(getattr(self, "cx9b_am", [])), "mun": list(self.mun9b), "wb": self.wb9b, "fim": list(self.fim[:3]) if self.fim else None,
        "t_fim": fim_t,
        "morto_cx": max(self.morto_max, self.morto) if t0 is not None else None,
        "gap_compra": gap(ev, 0.0, fim_t - t0) if t0 is not None else None,
        "min_cx": (fim_t - t0) / 60.0 if t0 is not None else None})
    return r


P.r2.Carreira2a.rodar = _rodar9b
# =================================================================== um jogador / linhas
def seq(args):
    _zerar9b()
    recs, camp, est, cs, lc = a9.seq(args)
    return recs, camp, est, cs, lc, list(_TL["camp"])


def _init_w(arte, k, on):
    b1._init_w(arte, k, on)


def rodar_linha(arte, k, arte2, cps, n, K):
    os.environ["SIM_9A_B"] = arte2
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=_init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


OUT = os.environ.get("SIM_9B_OUT", os.path.join(os.environ.get("TEMP", "."), "fase9b_corridas"))


def _linhas():
    spec = os.environ.get("SIM_9B_LINHAS", "")
    if spec:
        return [(x.split(":")[0], int(x.split(":")[1]), x.split(":")[2] if len(x.split(":")) > 2 else "") for x in spec.split(",")]
    out = []
    for (a, k) in f8.COMBOS:
        out.append((a, k, ""))
        for arte2 in ARTES:
            if arte2 != a:
                out.append((a, k, arte2))
    return out


def sec_rodar(n, K):
    os.makedirs(OUT, exist_ok=True)
    for (a, k, arte2) in _linhas():
        for cps in b1._cps_l():
            res = rodar_linha(a, k, arte2, cps, n, K)
            dump = []
            for recs, camp, est, cs, lc, tl in res:
                dump.append({"recs": [{"k": r["k"], "fim": r["fim"], "legado": r.get("legado", 0), "legado_sobra": r.get("legado_sobra", 0),
                                       "vit_t": r["vit_t"], "comprados": r.get("comprados", []), "t_ini": r.get("t_ini", 0.0)} for r in recs],
                             "cs": cs, "lc": lc, "tl": tl})
            nome = os.path.join(OUT, "%s@%d@%s@%d.json" % (a, k, arte2 or "-", cps))
            with open(nome, "w", encoding="utf-8") as fh:
                json.dump(dump, fh)
            print("gravado %s" % nome, flush=True)


def carregar_corridas():
    out = {}
    for f in sorted(os.listdir(OUT)):
        if f.endswith(".json"):
            a, k, arte2, cps = f[:-5].split("@")
            with open(os.path.join(OUT, f), encoding="utf-8") as fh:
                out[(a, int(k), "" if arte2 == "-" else arte2, int(cps))] = json.load(fh)
    return out


# =================================================================== medidas
def _tempo_acum(recs, k_alvo, t_no_alvo):
    """Tempo de jogo acumulado ate o inicio da campanha k_alvo (com o OVERHEAD de sempre) + t_no_alvo (s)."""
    r = next(x for x in recs if x["k"] == k_alvo)
    return float(r.get("t_ini") or 0.0) + t_no_alvo


def sec_campanha():
    C = carregar_corridas()
    print("\n## Liga mundial (robo 9a/8b2, base %s, %s; corridas em %s). Mundiais: %s; dias %s; premios %s" % (
        b1.BASE, b1.MODO8B, OUT, [(o["id"], "%.3g/%.3g/%.3g" % _t(o)) for o in MUN], [o["prep_days"] for o in MUN],
        [(o["prize_money"], o["prize_fame"]) for o in MUN]), flush=True)
    print("| combinacao | 2a arte | cps | 1o nacional (camp med) | 1o mundial: campanhas depois do 1o nacional (med; p25-p75; distribuicao 0/1/2/3/4/5/6+; nunca) | "
          "tempo acumulado ate o 1o mundial (med) | tempo no complexo ate o campeao mundial (med; camp. depois do 1o mundial) | morto no complexo (p90; max) | "
          "maior gap sem compra no complexo (p90) | clique/renda no cinturao mundial (med; min) | tela (min-max) | prévia na vitoria sobre a lenda (med) | "
          "plano B usado contra Mun/lenda (% lutas) | fins no complexo (3 mais comuns) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    T = {}
    for (a, k, arte2, cps), res in sorted(C.items()):
        ks, dk, tac, tcx, morto, gapc, ck, tela, pv, bu, bt, fins = [], [], [], [], [], [], [], [], [], 0, 0, {}
        for pl in res:
            recs, cs, tl = pl["recs"], pl["cs"], pl["tl"]
            k_nb = next((c["k"] for c in cs if c["nb"]), None)
            k_wb = next((c["k"] for c in tl if c["wb"]), None)
            if k_nb is None:
                continue
            ks.append(k_nb)
            dk.append((k_wb - k_nb) if k_wb is not None else 99)
            if k_wb is not None:
                cw = next(c for c in tl if c["k"] == k_wb)
                tac.append(_tempo_acum(recs, k_wb, cw["wb"]["t"]))
            for c in tl:
                if not c["cx"]:
                    continue
                if c["morto_cx"] is not None:
                    morto.append(c["morto_cx"])
                if c["gap_compra"] is not None:
                    gapc.append(c["gap_compra"])
                if c["wb"]:
                    if k_wb is not None and c["k"] > k_wb:
                        tcx.append(c["wb"]["dt"])
                    if c["wb"]["renda"] > 0:
                        ck.append(c["wb"]["clique"] / c["wb"]["renda"])
                for l in c["mun"]:
                    if l.get("tela") is not None:
                        tela.append(l["tela"])
                    if l.get("win") is not None:
                        bt += 1
                        bu += 1 if l.get("b") else 0
                    if l.get("win") and l["opp"] == WCHAMP_ID:
                        pv.append(l["p"])
                f = c["fim"]
                chave = "%s %s" % (f[0], CURTO9.get(f[2], f[2]) if len(f) > 2 and isinstance(f[2], str) else "") if f else "-"
                if f and f[0] == "topo":
                    chave = "campeao mundial"
                fins[chave] = fins.get(chave, 0) + 1
        if not ks:
            continue
        dist = [sum(1 for x in dk if x == i) for i in range(6)] + [sum(1 for x in dk if 6 <= x < 99)]
        T[(a, k, arte2, cps)] = (med(tac) if tac else None, med(dk))
        top = sorted(fins.items(), key=lambda x: -x[1])[:3]
        print("| %s %s | %s | %d/s | %s | %s; %s-%s; %s; %d | %s | %s | %s; %s | %s | %s; %s | %.1f-%.1f s | %s | %s | %s |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]] if arte2 else "-", cps, f4.fmtk(med(ks)),
            f4.fmtk(med(dk)), f4.fmtk(pct(dk, .25)), f4.fmtk(pct(dk, .75)), "/".join(str(x) for x in dist), sum(1 for x in dk if x >= 99),
            mm(med(tac)) if tac else "-", mm(med(tcx)) if tcx else "-", mm(pct(morto, .9)) if morto else "-", mm(max(morto)) if morto else "-",
            mm(pct(gapc, .9)) if gapc else "-", "%.0f%%" % (100 * med(ck)) if ck else "-", "%.0f%%" % (100 * min(ck)) if ck else "-",
            min(tela) if tela else 0, max(tela) if tela else 0, "%.0f%%" % (100 * med(pv)) if pv else "-",
            "%.0f%%" % (100.0 * bu / bt) if bt else "-", ", ".join("%s %d" % x for x in top)), flush=True)
    for cps in b1._cps_l():
        for com_b in (False, True):
            v = [(x[0], kk) for kk, x in T.items() if kk[3] == cps and x[0] and (bool(kk[2]) == com_b)]
            if len(v) >= 2:
                lo, hi = min(v), max(v)
                print("- %d/s, %s: tempo acumulado ate o 1o mundial %s (%s %s %s) a %s (%s %s %s): diferenca %.0f%% (meta <= 15%%; 28%% aceito)" % (
                    cps, "com 2a arte" if com_b else "sem 2a arte", mm(lo[0]), lo[1][0][:3], lo[1][1], lo[1][2][:3], mm(hi[0]), hi[1][0][:3],
                    hi[1][1], hi[1][2][:3], 100 * (hi[0] / lo[0] - 1)))
    sec_empaca(C)
    sec_legado(C)


def sec_empaca(C):
    """Onde cada linha perde / passa o posto na liga mundial, e a 1a campanha (contada da 1a no complexo = 1) em que cada mundial vira vencivel."""
    print("\n### Onde empaca (perdeu / passou o posto por mundial, todas as campanhas no complexo) e plano B")
    print("| combinacao | 2a arte | cps | Mun1 perdeu/passou | Mun2 | Mun3 | Lenda | vitorias sobre a lenda com plano B |")
    print("|---|---|---|---|---|---|---|---|")
    for (a, k, arte2, cps), res in sorted(C.items()):
        cont = {o: [0, 0] for o in MUN_IDS}
        vb = [0, 0]
        for pl in res:
            for c in pl["tl"]:
                for l in c["mun"]:
                    if l.get("passou"):
                        cont[l["opp"]][1] += 1
                    elif l.get("win") is False:
                        cont[l["opp"]][0] += 1
                    if l.get("win") and l["opp"] == WCHAMP_ID:
                        vb[1] += 1
                        vb[0] += 1 if l.get("b") else 0
        print("| %s %s | %s | %d/s | %s | %d de %d |" % (f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]] if arte2 else "-", cps,
                                                    " | ".join("%d/%d" % tuple(cont[o]) for o in MUN_IDS), vb[0], vb[1]))


def sec_legado(C):
    print("\n### Legado: LINHAGEM e ELITE fecham (campanhas depois do 1o nacional, mediana) e Legado por campanha depois do 1o mundial")
    print("| combinacao | 2a arte | cps | LINHAGEM fecha (med; nunca) | ELITE fecha (med; nunca) | Legado/campanha depois do 1o mundial (med; media) | "
          "campanhas com cinturao mundial depois do 1o (fracao) |")
    print("|---|---|---|---|---|---|---|")
    for (a, k, arte2, cps), res in sorted(C.items()):
        fe, ef, leg, frac = [], [], [], []
        for pl in res:
            m = a9._marcos9(pl["recs"], pl["cs"], pl["lc"])
            if m["k_nb"] is None:
                continue
            k1 = m["k_nb"]
            fe.append((m["fecha"] - k1) if m["fecha"] else 99)
            ef.append((m["elt_fecha"] - k1) if m["elt_fecha"] else 99)
            k_wb = next((c["k"] for c in pl["tl"] if c["wb"]), None)
            if k_wb is not None:
                dep = [c for c in pl["tl"] if c["k"] > k_wb]
                leg += [m["leg"].get(c["k"], 0) for c in dep]
                if dep:
                    frac.append(sum(1 for c in dep if c["wb"]) / len(dep))
        print("| %s %s | %s | %d/s | %s; %d | %s; %d | %s; %s | %s |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]] if arte2 else "-", cps, f4.fmtk(med(fe)) if fe else "-",
            sum(1 for x in fe if x >= 99), f4.fmtk(med(ef)) if ef else "-", sum(1 for x in ef if x >= 99),
            "%.0f" % med(leg) if leg else "-", "%.0f" % (sum(leg) / len(leg)) if leg else "-", "%.0f%%" % (100 * med(frac)) if frac else "-"))


def sec_vetores():
    """Mediana dos atributos com que cada combinacao (sem e com a 2a arte, juntas) lutou com cada mundial; e o vetor da chegada ao complexo
    (1a e campanhas seguintes). Para o motor real."""
    C = carregar_corridas()
    est = {}
    for (a, k, arte2, cps), res in C.items():
        for pl in res:
            for c in pl["tl"]:
                for l in c["mun"]:
                    if l.get("win") is not None:
                        est.setdefault("%s|%d|%s" % (a, k, l["opp"]), []).append(l["attr"])
                if c["attr_cx"]:
                    est.setdefault("%s|%d|chegada" % (a, k), []).append(list(c["attr_cx"]))
    out = {kk: [med([x[i] for x in v]) for i in range(3)] + [len(v)] for kk, v in est.items()}
    p = os.path.join(AQUI, "fase9b_vetores.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=1, sort_keys=True)
    print("gravado %s (%d chaves)" % (p, len(out)))
    for kk in sorted(out):
        print("- %s: %.3g / %.3g / %.3g (soma %.3g; n %d)" % (kk, out[kk][0], out[kk][1], out[kk][2], sum(out[kk][:3]), out[kk][3]))


def sec_sonda(n, K):
    print("\n## Sonda: atributos (F+A+R) X min depois de chegar ao complexo (mediana), por campanha contada da 1a no complexo (1 = a do 1o "
          "nacional). Mundiais impossiveis, data longe: o robo so treina. Sem 2a arte.")
    for (a, k) in f8.COMBOS:
        for cps in b1._cps_l():
            res = rodar_linha(a, k, os.environ.get("SIM_9A_B", ""), cps, n, K)
            por = {}
            for recs, camp, est, cs, lc, tl in res:
                ks = [c["k"] for c in tl if c["cx"]]
                if not ks:
                    continue
                for c in tl:
                    if not c["cx"]:
                        continue
                    i = min(c["k"] - ks[0] + 1, 4)
                    for m, at in c["am"]:
                        por.setdefault((i, m), []).append(sum(at))
            print("- %s %s %d/s:" % (f8.NOME[a], f8.NOME_P[(a, k)], cps))
            for i in range(1, 5):
                cel = ["%d min %.3g" % (m, med(por[(i, m)])) for m in SONDA_MIN if por.get((i, m))]
                print("  - campanha %d%s (n%d): %s" % (i, "+" if i == 4 else "", len(por.get((i, 0), [])), "; ".join(cel)), flush=True)


def sec_ident(n, K):
    """Sem e com a liga mundial: o mesmo jogador, tudo igual ate a vitoria sobre o campeao nacional (inclusive) em cada campanha."""
    global ON
    print("\n## Nada muda antes do complexo: %d jogadores x 6 combinacoes, ate %d campanhas" % (n, K))
    iguais = tot = lutas = 0
    for (a, k) in f8.COMBOS:
        for cps in b1._cps_l():
            os.environ["SIM_9B_ON"] = "0"
            sem = rodar_linha(a, k, "", cps, n, K)
            os.environ["SIM_9B_ON"] = "1"
            com = rodar_linha(a, k, "", cps, n, K)
            for (rs, *_), (rc, *_) in zip(sem, com):
                tot += 1
                ok = True
                for x, y in zip(rs, rc):
                    if b1.CHAMP_ID in x["vit_t"] and b1.CHAMP_ID in y["vit_t"]:
                        ok = ok and x["vit_t"] == {kk: v for kk, v in y["vit_t"].items() if kk not in MUN_IDS}
                        lutas += len(x["vit_t"])
                        break
                    same = (x["fim"][:1] == y["fim"][:1] and x["vit_t"] == y["vit_t"])
                    ok = ok and same
                    lutas += len(x["vit_t"])
                iguais += ok
    print("- %d de %d jogadores iguais ate o 1o campeao nacional (%d vitorias comparadas)" % (iguais, tot, lutas))


def main():
    secs = sys.argv[1:] or ["campanha"]
    f8._init8(quieto=True)
    os.environ["SIM_STAY8"] = "0"
    n, K = int(os.environ.get("SIM_N9", "8")), int(os.environ.get("SIM_K9", "20"))
    print("9b %s; base %s (%s)" % ("LIGADA" if ON else "DESLIGADA", b1.BASE, b1.MODO8B), flush=True)
    if "sonda" in secs:
        sec_sonda(n, K)
    if "rodar" in secs:
        sec_rodar(n, K)
    if "campanha" in secs:
        sec_campanha()
    if "vetores" in secs:
        sec_vetores()
    if "ident" in secs:
        sec_ident(n, K)


if __name__ == "__main__":
    main()
