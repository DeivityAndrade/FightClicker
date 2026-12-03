"""Simulacao do Polimento 1, parte P1b: o trunfo dos aparelhos das artes e o equilibrio D1 no centro.

Design: docs/fases/polimento1-p1b-design.md. Valores: data/training.json -> apparatus[].perk (aparelhos com "art") e
data/arts.json -> arts[bjj].rule (o bonus da equipe do Jiu-jitsu). Roda em cima dos simuladores de sempre; so ACRESCENTA
(nenhum arquivo antigo e editado; os remendos ficam aqui e valem em todos os processos, porque sao feitos ao importar):
  1. TRUNFO do aparelho da arte (so com o foco nele; sem "perk" nos dados = o jogo de antes, byte a byte):
     - "rhythm" (Pera, Boxe): o clique MANUAL na pera vale x(1 + bonus_max) com o ritmo cheio (o robo clica sem parar:
       enche em `max` cliques, ~3 s; a rampa e ignorada). Multiplica a parte do aparelho do clique (nao o "clique com a equipe");
     - "grip" (Boneco, Jiu-jitsu): todo soco no boneco (mao e Metronomo) vale x(1 + min(bonus_max, bonus_max x s / fill_s)),
       onde s = segundos de sala com o foco no boneco sem trocar. Trocar de foco zera;
     - "marks" (Saco de chute, Muay Thai): cada critico MANUAL no saco marca 1; com `marks_max` marcas, o proximo clique manual
       e o CHUTE RODADO: o clique inteiro (com o clique com a equipe) x spin_mult. Media: (n x E + spin) / ((n + 1) x E),
       n = marks_max / chance do critico, E = clique medio com critico;
  2. o robo escolhe o aparelho da arte quando mult x trunfo >= o do saco (antes: so o mult);
  3. SIM_IGNORA=1: o robo nunca compra o aparelho da arte (para a medida "quem usa x quem ignora").
Alavancas: SIM_PERK=0 (sem trunfo), SIM_PERKV="speed_bag.bonus_max=1.0;grappling_dummy.fill_s=300;kick_bag.spin_mult=8",
SIM_JJR="start,per_minute,cap" (regra do Jiu-jitsu), SIM_IGNORA=1.

Rodar (Python do Blender com -I):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento1_sim.py [secao ...]
Secoes:
  usa      (criterio 1) quem usa o aparelho x quem ignora: Treino ganho nos 10 min de sala depois de montar o aparelho
           (campanha da 1a chegada a academia e as seguintes) e nos 10 primeiros min do centro; mais a fatia de cada canal
           (clique, clique com a equipe, Metronomo, equipe) no centro;
  sonda    (D1) fase8b1_sim sonda com os remendos (crescimento no centro por arte);
  campanha fase8b1_sim campanha (1o Cinturao do Vale e o resto, com os remendos);
  teto / chefe  ronda2a_sim com os remendos (o jogo de hoje, sem a liga nacional);
  exportar tests/data/polimento1_casos.json (casos exatos das contas novas).
"""
import copy
import json
import math
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase2_sim as f2  # noqa: E402
import fase4_sim as f4  # noqa: E402
import fase4b_sim as f4b  # noqa: E402
import fase5_sim as f5  # noqa: E402

med, pct, mm = f4.mediana, f4.pct, f4.mm
RAIZ = f2.RAIZ
SIGS = ("speed_bag", "grappling_dummy", "kick_bag")


# =================================================================== dados
def carregar_perks():
    if os.environ.get("SIM_PERK", "1") == "0":
        return {}
    with open(os.path.join(RAIZ, "data", "training.json"), encoding="utf-8") as fh:
        T = json.load(fh)
    P = {ap["id"]: dict(ap["perk"]) for ap in T["apparatus"] if ap.get("art") and ap.get("perk")}
    for item in [x for x in os.environ.get("SIM_PERKV", "").split(";") if x]:
        chave, v = item.split("=")
        ap, campo = chave.split(".")
        P.setdefault(ap, {})[campo] = float(v)
    return P


PERK = carregar_perks()
IGNORA = os.environ.get("SIM_IGNORA") == "1"
USA = os.environ.get("SIM_USA", "1") == "1"   # robo que se compromete com o aparelho da arte
with open(os.path.join(RAIZ, "data", "training.json"), encoding="utf-8") as _fh:
    _CLK = json.load(_fh)["click"]
CRIT_C, CRIT_M = float(_CLK["crit_chance"]), float(_CLK["crit_multiplier"])
with open(os.path.join(RAIZ, "data", "arts.json"), encoding="utf-8") as _fh:
    _JJR = next(a for a in json.load(_fh)["arts"] if a["id"] == "bjj")["rule"]
# D1: o bonus da equipe do Jiu-jitsu vale no Grito da equipe (clique com a equipe)? Dados: rule.applies_to_shout (padrao true).
JJ_GRITO = {"grito": False, "sim": True}.get(os.environ.get("SIM_D1", ""), bool(_JJR.get("applies_to_shout", True)))


# =================================================================== contas do trunfo (as mesmas do jogo; ver o design)
def fator_ritmo(p, nivel=None):
    """Pera: multiplicador do clique manual (parte do aparelho) com `nivel` de ritmo (None = cheio)."""
    n = p["max"] if nivel is None else max(0, min(int(p["max"]), int(nivel)))
    return 1.0 + float(p["bonus_max"]) * n / float(p["max"])


def fator_pegada(p, s):
    """Boneco: multiplicador de todo soco no boneco depois de `s` segundos de sala com o foco nele."""
    return 1.0 + min(float(p["bonus_max"]), float(p["bonus_max"]) * max(0.0, s) / float(p["fill_s"]))


def mt_crit_ef(self):
    """(chance, mult) do critico do clique manual nesta carreira (Muay Thai com o estilo; senao o de sempre)."""
    try:
        import fase7b1_sim as f7b
        if self.arte == "muay_thai":
            return f7b.mt_crit(self.style_bonus.get("muay_thai", 0.0))
    except Exception:
        pass
    return CRIT_C, CRIT_M


def fator_marcas(p, chance, mult):
    """Saco de chute: media do clique manual com o chute rodado / sem ele (crit chance e mult efetivos)."""
    e = 1.0 + chance * (mult - 1.0)
    n = float(p["marks_max"]) / max(1e-9, chance)
    return (n * e + float(p["spin_mult"])) / ((n + 1.0) * e)


# =================================================================== remendos
_foco0 = f5.Carreira5.foco
_por_soco0 = f5.Carreira5.por_soco
_cc0 = f5.Carreira5.cc_share
_somar0 = f5.Carreira5.somar
_def_arte0 = f5.Carreira5.definir_arte
_CARS = []


def _perk(self):
    return PERK.get(self.sig) if getattr(self, "sig", None) else None


def _fator_decisao(self):
    """Quanto o trunfo vale 'em regime' (para a escolha do foco)."""
    p = _perk(self)
    if not p:
        return 1.0
    if p["type"] == "rhythm":
        fm = fator_ritmo(p)
        # so o clique manual: pesa pela fatia da mao no soco
        mao = self.cps * self.__dict__.get("_bf", 1.0)
        tot = mao + self.metro_s()
        return (mao * fm + self.metro_s()) / tot if tot > 0 else 1.0
    if p["type"] == "grip":
        return 1.0 + float(p["bonus_max"])
    if p["type"] == "marks":
        ch, m = mt_crit_ef(self)
        return fator_marcas(p, ch, m)
    return 1.0


def foco(self):
    a = _foco0(self)
    if self.sig and self.sig in self.owned and a == f5.BAG and USA and not (self.t < self.teste_ate):
        if self.mult_ap(self.sig) * _fator_decisao(self) >= self.mult_ap(f5.BAG):
            a = self.sig
    self.__dict__["_fa"] = a
    return a


_pesos0 = f5.Carreira5.pesos


def pesos(self):
    """Quem USA o aparelho da arte (SIM_USA=1, padrao) da a ele, nas compras de melhoria, o peso do saco: sobe as tecnicas junto
    e troca o foco quando mult x trunfo passa o saco. Sem isso o robo de sempre quase nunca sobe a tecnica (o peso vem do tempo
    de foco), e o aparelho fica parado no nivel 1 na campanha em que a arte chega."""
    w = _pesos0(self)
    if USA and self.sig and self.sig in self.owned and not IGNORA and self.sig in w:
        w = dict(w)
        w[self.sig] = max(w[self.sig], w.get(f5.BAG, 0.0))
    return w


def _get_bf(self):
    f = self.__dict__.get("_bf", 1.0)
    p = _perk(self)
    if p and self.__dict__.get("_fa") == self.sig:
        if p["type"] == "rhythm":
            f *= fator_ritmo(p)
        elif p["type"] == "marks":
            ch, m = mt_crit_ef(self)
            f *= fator_marcas(p, ch, m)
    return f


def _set_bf(self, v):
    self.__dict__["_bf"] = v


def por_soco(self, a):
    v = _por_soco0(self, a)
    p = _perk(self)
    if p and p["type"] == "grip" and a == self.sig:
        s = self.__dict__.get("_hold", 0.0) if self.__dict__.get("_fa") == self.sig else float(p["fill_s"])
        v *= fator_pegada(p, s)
    return v


def cc_share(self):
    v = _cc0(self)
    if v and not JJ_GRITO and getattr(self, "arte", None) == "bjj":
        v /= 1.0 + self.jj_bonus()          # D1: o Grito copia a equipe SEM o bonus do Jiu-jitsu
    p = _perk(self)
    if v and p and p["type"] == "marks" and self.__dict__.get("_fa") == self.sig:
        ch, m = mt_crit_ef(self)
        v *= fator_marcas(p, ch, m)
    if v and p and p["type"] == "grip" and p.get("shout", 0) and self.__dict__.get("_fa") == self.sig:
        v *= fator_pegada(p, self.__dict__.get("_hold", 0.0))   # a pegada tambem vale no Grito (clique inteiro)
    return v


def definir_arte(self, arte):
    _def_arte0(self, arte)
    if IGNORA and self.sig:
        self.unlocks = [u for u in self.unlocks if u.get("apparatus") != self.sig]


def somar(self, a, g):
    _somar0(self, a, g)
    d = self.__dict__
    if "_gt" not in d:
        d["_gt"] = 0.0
        d["_serie"] = []
        d["_px"] = 0.0
        d["_hold"] = 0.0
        d["_last"] = (None, 0.0)
        d["_t_sig"] = None
        d["_ctr"] = None
        _CARS.append(self)
    d["_gt"] += g
    clk = getattr(self, "clk", self.t)
    la, lc = d["_last"]
    if a == self.sig and la == self.sig:
        d["_hold"] += max(0.0, clk - lc)
    elif a != self.sig:
        d["_hold"] = 0.0
    d["_last"] = (a, clk)
    if d["_t_sig"] is None and self.sig and self.sig in self.owned:
        d["_t_sig"] = clk
    if d["_ctr"] is None and getattr(self, "ctr_t0", None) is not None:
        d["_ctr"] = clk
    if clk >= d["_px"]:
        d["_px"] = clk + 15.0
        d["_serie"].append((clk, d["_gt"], self.treino_clique, self.treino_cc, self.treino_metro,
                            getattr(self, "treino_assist", 0.0), getattr(self, "treino_bolsa", 0.0), a))


f5.Carreira5.foco = foco
f5.Carreira5.pesos = pesos
f5.Carreira5.boxe_f = property(_get_bf, _set_bf)
f5.Carreira5.por_soco = por_soco
f5.Carreira5.cc_share = cc_share
f5.Carreira5.definir_arte = definir_arte
f5.Carreira5.somar = somar

# Os simuladores da 7b1 em diante trocam definir_arte ao importar; refaz o remendo por cima deles.
import fase7b1_sim as _f7b  # noqa: E402,F401

_def_arte1 = f5.Carreira5.definir_arte


def definir_arte2(self, arte):
    _def_arte1(self, arte)
    if IGNORA and self.sig:
        self.unlocks = [u for u in self.unlocks if u.get("apparatus") != self.sig]


if _def_arte1 is not definir_arte:
    f5.Carreira5.definir_arte = definir_arte2


# =================================================================== medida: quem usa x quem ignora
def _interp(serie, x, col=1):
    if not serie or x < serie[0][0]:
        return None
    for (c0, *v0), (c1, *v1) in zip(serie, serie[1:]):
        if c0 <= x <= c1:
            f = (x - c0) / (c1 - c0) if c1 > c0 else 0.0
            return v0[col - 1] + f * (v1[col - 1] - v0[col - 1])
    return None


def _resumo_car(c):
    d = c.__dict__
    ids = [o["id"] for o in c.R.opp[:c.vitorias]]
    return {"k": getattr(c, "k", 0), "arte": c.arte, "t_sig": d.get("_t_sig"), "ctr": d.get("_ctr"),
            "serie": d.get("_serie", []), "mudou": getattr(c, "mudou", False), "vale": "opp_james" in ids,
            "kid": "opp_gym_2" in ids, "clk": getattr(c, "clk", 0.0), "fim": (c.fim or ("",))[0]}


def _variante(spec):
    """'nome' ou 'nome@chave=valor|chave=valor'. 'hoje' = sem trunfo e Grito com o bonus do JJ; 'd1' = sem trunfo e o Grito sem
    o bonus; qualquer outro nome = os trunfos dos dados (+ SIM_PERKV) e o Grito como nos dados. Chaves: 'ap.campo' ou 'grito' (0/1)."""
    nome, _, ov = spec.partition("@")
    if nome == "hoje":
        v = {"nome": spec, "perk": {}, "grito": True}
    elif nome == "d1":
        v = {"nome": spec, "perk": {}, "grito": False}
    else:
        v = {"nome": spec, "perk": copy.deepcopy(PERK), "grito": JJ_GRITO}
    for item in [x for x in ov.split("|") if x]:
        chave, val = item.split("=")
        if chave == "grito":
            v["grito"] = val == "1"
        elif chave == "usa":
            v["usa"] = val == "1"
        elif chave in ("boxe", "mt_mult", "mt_chance", "jj_cap", "jj_start", "jj_rate"):
            v.setdefault("arts", {})[chave] = float(val)
        else:
            ap, campo = chave.split(".")
            v["perk"].setdefault(ap, {})[campo] = float(val)
    return v


def _seq_usa(t):
    """Uma linhagem com a variante (trunfos, D1, ignora): devolve o resumo de cada campanha."""
    global PERK, JJ_GRITO, IGNORA
    import fase8a2_sim as f82
    (cps, seed, K, arte, var, ign) = t
    global USA
    PERK, JJ_GRITO, IGNORA, USA = var["perk"], var["grito"], bool(ign), var.get("usa", True)
    _aplicar_artes(var.get("arts", {}))
    _CARS.clear()
    f82.seq((cps, seed, K, "padrao", arte, "normal", f5.T_MAX5))
    out = []
    vistos = set()
    for c in _CARS:
        if id(c) in vistos:
            continue
        vistos.add(id(c))
        out.append(_resumo_car(c))
    return (cps, seed, var["nome"], bool(ign), out)


_ARTS0 = {}


def _aplicar_artes(ov):
    """Variante: troca a regra das artes (boxe = value do Boxe; mt_mult/mt_chance = mult_add/chance_add do Muay Thai;
    jj_* = regra do Jiu-jitsu) nos dados ja carregados do processo. Sem chave = o valor dos dados."""
    try:
        P = f5.DADOS[-1]
        arts = P["arts"]
    except Exception:
        return
    rmt = _f7b.RULE_MT
    if not _ARTS0:
        _ARTS0.update({a: copy.deepcopy(arts[a]["rule"]) for a in arts})
        _ARTS0["_mt"] = dict(rmt)
    for a in arts:
        arts[a]["rule"].clear()
        arts[a]["rule"].update(copy.deepcopy(_ARTS0[a]))
    rmt.clear()
    rmt.update(_ARTS0["_mt"])
    if "boxe" in ov and "boxing" in arts:
        arts["boxing"]["rule"]["value"] = ov["boxe"]
    if "mt_mult" in ov:
        rmt["mult_add"] = ov["mt_mult"]
    if "mt_chance" in ov:
        rmt["chance_add"] = ov["mt_chance"]
    if "bjj" in arts:
        for k_, c_ in (("jj_cap", "cap"), ("jj_start", "start"), ("jj_rate", "per_minute")):
            if k_ in ov:
                arts["bjj"]["rule"][c_] = ov[k_]


def _init_usa(arte, k):
    import fase8a2_sim as f82
    f82._init_w(arte, k, True)


def rodar_usa(arte, k, tarefas):
    with Pool(int(os.environ.get("SIM_PROC", str(max(1, (os.cpu_count() or 2) - 1)))), initializer=_init_usa,
              initargs=(arte, k)) as pool:
        return pool.map(_seq_usa, tarefas, chunksize=1)


def _ganho(serie, t0, dur=600.0):
    a, b = _interp(serie, t0), _interp(serie, t0 + dur)
    return (b - a) if a is not None and b is not None else None


def _canais(serie, t0, dur=600.0):
    """Fatias do Treino ganho em [t0, t0+dur]: clique da mao (sem a equipe), clique com a equipe, Metronomo, equipe."""
    v = [(_interp(serie, t0, j), _interp(serie, t0 + dur, j)) for j in range(1, 7)]
    if any(x is None or y is None for x, y in v):
        return None
    tot, cl, cc, me, asx, bo = (y - x for x, y in v)
    if tot <= 0:
        return None
    return {"mao": (cl - cc) / tot, "cc": cc / tot, "metro": (me + asx) / tot, "equipe": (tot - cl - me - asx - bo) / tot,
            "bolsa": bo / tot}


def sec_usa(n, K):
    """Criterio 1 (usa x ignora), D1 (Treino ganho nos D1MIN primeiros minutos de centro) e o 1o Cinturao do Vale, por variante.
    SIM_VARS="hoje;prop" (variantes; ver _variante), SIM_IGN="hoje,prop" (variantes que tambem rodam o 'ignora')."""
    import fase8a1_sim as f8
    d1min = float(os.environ.get("SIM_D1MIN", "25"))
    vars_ = [_variante(x) for x in os.environ.get("SIM_VARS", "hoje;prop").split(";") if x]
    ign_de = set(x for x in os.environ.get("SIM_IGN", "").split(",") if x)
    cps_l = tuple(int(x) for x in os.environ.get("SIM_CPS", "4,3").split(","))
    print("\n## P1b: quem usa o aparelho da arte x quem ignora (mesmas sementes; Treino ganho em 10 min de sala), D1 e o Vale. "
          "%d jogadores x %d campanhas" % (n, K))
    for v in vars_:
        print("- variante %s: trunfos %s; Grito com o bonus do JJ: %s" % (v["nome"], json.dumps(v["perk"], ensure_ascii=False), v["grito"]))
    print("| combinacao | cps | variante | academia 1a campanha: usa x ignora (med; p25) | academia campanhas 2+ | centro 10 min "
          "| D1: ganho em %.0f min de centro (med) | 1o Vale: campanha (med; p90) / sala ate o centro na campanha do Vale (med) "
          "| fatias academia: mao / c.equipe / metro / equipe | fatias centro |" % d1min)
    print("|---|---|---|---|---|---|---|---|---|---|", flush=True)
    D1 = {}
    for (a, k) in f8.COMBOS:
        tarefas = [(cps, 1000 + s_, K, a, v, ign) for v in vars_ for ign in ((False, True) if v["nome"] in ign_de else (False,))
                   for cps in cps_l for s_ in range(n)]
        res = rodar_usa(a, k, tarefas)
        if os.environ.get("SIM_DUMP"):
            import pickle
            with open("%s_%s_%d.pkl" % (os.environ["SIM_DUMP"], a, k), "wb") as fh:
                pickle.dump(res, fh)
        por = {}
        for (cps, seed, nome, ign, out) in res:
            por[(cps, seed, nome, ign)] = out
        for cps in cps_l:
            for v in vars_:
                nome = v["nome"]
                r1, r2, rc, fat, fac, d1, vale_k, vale_t = [], [], [], [], [], [], [], []
                for s_ in range(n):
                    us = por.get((cps, 1000 + s_, nome, False), [])
                    ig = por.get((cps, 1000 + s_, nome, True), [])
                    ig_k = {}
                    for c in ig:
                        ig_k.setdefault(c["k"], c)
                    ks = [x["k"] for x in us if x["arte"] == a]
                    k_min = min(ks or [0])
                    kv = [x for x in us if x["vale"]]
                    vale_k.append(min(x["k"] for x in kv) if kv else 99)
                    if kv:
                        c0 = min(kv, key=lambda x: x["k"])
                        if c0["ctr"] is not None:
                            vale_t.append(c0["ctr"])
                    for c in us:
                        if c["arte"] != a:
                            continue
                        if c["t_sig"] is not None:
                            f = _canais(c["serie"], c["t_sig"])
                            if f:
                                fac.append(f)
                        if c["ctr"] is not None:
                            g = _ganho(c["serie"], c["ctr"], 60 * d1min)
                            if g:
                                d1.append(g)
                            f = _canais(c["serie"], c["ctr"])
                            if f:
                                fat.append(f)
                        o = ig_k.get(c["k"])
                        if not o:
                            continue
                        if c["t_sig"] is not None:
                            gu, gi = _ganho(c["serie"], c["t_sig"]), _ganho(o["serie"], c["t_sig"])
                            if gu and gi:
                                (r1 if c["k"] == k_min else r2).append(gu / gi - 1)
                        if c["ctr"] is not None and o["ctr"] is not None:
                            gu, gi = _ganho(c["serie"], c["ctr"]), _ganho(o["serie"], o["ctr"])
                            if gu and gi:
                                rc.append(gu / gi - 1)
                D1.setdefault((nome, cps, a), []).extend(d1)

                def cel(x):
                    return "%+.0f%%; %+.0f%% (n%d)" % (100 * med(x), 100 * pct(x, 0.25), len(x)) if x else "-"

                def fs(lst):
                    return " / ".join("%.0f%%" % (100 * med([f[j] for f in lst])) for j in ("mao", "cc", "metro", "equipe")) if lst else "-"
                vm, v9 = med(vale_k), pct(vale_k, 0.9)
                vfin = [x for x in vale_k if x != 99]
                vk = "%s; %s; media %.1f (%d de %d)" % (vm if vm != 99 else "nunca", v9 if v9 != 99 else "nunca",
                                                    sum(vfin) / max(1, len(vfin)), len(vfin), len(vale_k))
                print("| %s %s | %d/s | %s | %s | %s | %s | %s (n%d) | %s / %s | %s | %s |" % (
                    f8.NOME[a], f8.NOME_P[(a, k)], cps, nome, cel(r1), cel(r2), cel(rc),
                    ("%.3g" % med(d1)) if d1 else "-", len(d1), vk, mm(med(vale_t)) if vale_t else "-", fs(fac), fs(fat)), flush=True)
    for v in vars_:
        for cps in cps_l:
            vs = {a: med(lst) for (nm, c, a), lst in D1.items() if nm == v["nome"] and c == cps and lst}
            if len(vs) >= 2:
                print("- D1 %s %d/s: ganho em %.0f min de centro, mediana por arte: %s -> diferenca %.0f%%" % (
                    v["nome"], cps, d1min, ", ".join("%s %.3g" % (f8.NOME[a], x) for a, x in vs.items()),
                    100 * (max(vs.values()) / min(vs.values()) - 1)), flush=True)


# =================================================================== secoes que reaproveitam os outros simuladores
def sec_8b1(secs):
    import fase8b1_sim as f8b
    sys.argv = [sys.argv[0]] + secs
    f8b.main()


def sec_ronda(secs):
    import ronda2a_sim as r2
    sys.argv = [sys.argv[0]] + secs
    r2.main()


# =================================================================== maquina de estado do trunfo (referencia exata para o Godot)
class Trunfo:
    """O mesmo estado do jogo (scripts/estado/aparelhos.gd): ritmo (int), ritmo_t (s), pegada_s (s), marcas (int).
    tick(dt, sala, foco) e soco(auto, critico) devolvem o multiplicador aplicado; trocar(foco) zera tudo."""

    def __init__(self, perks, foco):
        self.P = perks
        self.foco = foco
        self.ritmo, self.ritmo_t, self.pegada_s, self.marcas = 0, 0.0, 0.0, 0

    def perk(self):
        return self.P.get(self.foco)

    def trocar(self, foco):
        if foco != self.foco:
            self.foco = foco
            self.ritmo, self.ritmo_t, self.pegada_s, self.marcas = 0, 0.0, 0.0, 0

    def tick(self, dt, sala=True):
        p = self.perk()
        if not p:
            return
        if p["type"] == "rhythm":
            if self.ritmo <= 0:
                self.ritmo_t = 0.0
                return
            self.ritmo_t += dt
            while self.ritmo > 0 and self.ritmo_t >= float(p["decay_s"]) - 1e-9:
                self.ritmo -= 1
                self.ritmo_t -= float(p["decay_s"])
            if self.ritmo <= 0:
                self.ritmo_t = 0.0
        elif p["type"] == "grip" and sala:
            self.pegada_s = min(float(p["fill_s"]), self.pegada_s + dt)

    def mult(self, auto):
        """Multiplicador da parte do aparelho do soco (antes do critico): ritmo (so mao) ou pegada (mao e auto)."""
        p = self.perk()
        if not p:
            return 1.0
        if p["type"] == "rhythm":
            return 1.0 if auto else fator_ritmo(p, self.ritmo)
        if p["type"] == "grip":
            return fator_pegada(p, self.pegada_s)
        return 1.0

    def rodado_pronto(self, auto):
        p = self.perk()
        return bool(p) and p["type"] == "marks" and not auto and self.marcas >= int(p["marks_max"])

    def soco(self, auto, critico):
        """Um soco: devolve (mult_trunfo, rodado, critico_final, mult_final_sem_frenesi_sobre_por_clique_sem_trunfo).
        Ordem: o critico ja foi sorteado (1 randf, como sempre); rodado ignora o sorteio; depois o estado anda."""
        p = self.perk()
        m = self.mult(auto)
        rodado = self.rodado_pronto(auto)
        if p and p["type"] == "rhythm" and not auto:
            self.ritmo = min(int(p["max"]), self.ritmo + 1)
            self.ritmo_t = 0.0
        if p and p["type"] == "marks" and not auto:
            if rodado:
                self.marcas = 0
            elif critico:
                self.marcas += 1
        return m, rodado, (critico or rodado)


def _casos_sequencia():
    """Sequencias exatas: ops = ["t:<dt>" (tique de sala), "f:<foco>" (troca), "m" / "mc" (clique manual / com critico),
    "a" (auto-soco)]. Esperado por soco: [mult_trunfo, rodado, critico_final]."""
    seqs = {
        "pera_enche_e_cai": ["f:speed_bag"] + ["m", "t:0.25"] * 12 + ["t:0.5", "m", "t:1.0", "m", "t:2.0", "m", "a"],
        "pera_lento_2_por_s": ["f:speed_bag"] + ["m", "t:0.5"] * 6 + ["m"],
        "pera_troca_zera": ["f:speed_bag"] + ["m", "t:0.1"] * 5 + ["f:punching_bag", "f:speed_bag", "m"],
        "boneco_enche": ["f:grappling_dummy", "m"] + ["t:30", "m", "a"] * 5 + ["f:punching_bag", "m", "f:grappling_dummy", "a"],
        "boneco_fora_da_sala": ["f:grappling_dummy", "t:60", "m", "x:60", "m"],
        "saco_rodado": ["f:kick_bag", "m", "mc", "m", "mc", "a", "mc", "m", "mc", "m", "mc", "mc", "mc", "m"],
        "saco_auto_nao_marca": ["f:kick_bag", "ac", "ac", "ac", "m", "mc", "mc", "mc", "a", "m"],
    }
    out = {}
    for nome, ops in seqs.items():
        tr = Trunfo(PERK, "punching_bag")
        res = []
        for op in ops:
            if op.startswith("f:"):
                tr.trocar(op[2:])
            elif op.startswith("t:"):
                tr.tick(float(op[2:]), True)
            elif op.startswith("x:"):
                tr.tick(float(op[2:]), False)
            else:
                auto = op.startswith("a")
                crit = op.endswith("c")
                m, rod, cf = tr.soco(auto, crit)
                res.append([op, round(m, 9), rod, cf, tr.ritmo, round(tr.pegada_s, 6), tr.marcas])
        out[nome] = {"ops": ops, "socos": res}
    return out


# =================================================================== casos exatos (tests/data/polimento1_casos.json)
def sec_exportar():
    """tests/data/polimento1_casos.json: tabelas do trunfo, sequencias exatas da maquina de estado e o Grito do Jiu-jitsu (D1)."""
    casos = {"_doc": "Polimento 1 P1b (docs/fases/polimento1-p1b-design.md): contas do trunfo dos aparelhos das artes e do D1. "
                     "Gerado por tools/sim/polimento1_sim.py exportar a partir de data/training.json e data/arts.json. "
                     "sequencias: ops 'f:<foco>' troca o foco; 't:<s>' tique de sala; 'x:<s>' tique fora da sala (luta, minigame); "
                     "'m'/'mc' clique manual sem/com critico sorteado; 'a'/'ac' auto-soco. socos: [op, mult do trunfo (parte do "
                     "aparelho), rodado, critico final, ritmo depois, pegada_s depois, marcas depois].",
             "perk": PERK, "rhythm": [], "grip": [], "marks": [], "sequencias": _casos_sequencia(), "shout_bjj": []}
    p = PERK.get("speed_bag")
    if p:
        for nivel in range(0, int(p["max"]) + 3):
            casos["rhythm"].append({"level": nivel, "mult": round(fator_ritmo(p, nivel), 9)})
    p = PERK.get("grappling_dummy")
    if p:
        for s_ in (0, 1, 15, 30, 44.5, 45, 59.5, 60, 90, 120, 600):
            casos["grip"].append({"seconds": s_, "mult": round(fator_pegada(p, s_), 9)})
    p = PERK.get("kick_bag")
    if p:
        for (ch, m) in ((0.2, 4.1), (0.2, 4.65), (0.2, 5.2), (0.1, 3.0)):
            casos["marks"].append({"crit_chance": ch, "crit_mult": m, "avg_factor": round(fator_marcas(p, ch, m), 9)})
    # D1: Grito = crew_share x producao_total / (1 + bonus da equipe do JJ) quando rule.applies_to_shout == false
    for (share, prod, bonus) in ((1.0, 1000.0, 0.3), (1.0, 1000.0, 1.3), (1.5, 2.5e9, 2.6), (1.0, 0.0, 1.3), (1.5, 123456.0, 0.0)):
        casos["shout_bjj"].append({"crew_share": share, "production": prod, "bjj_bonus": bonus,
                                   "shout": (share * prod / (1.0 + bonus)) if not JJ_GRITO else share * prod})
    out = os.path.join(RAIZ, "tests", "data", "polimento1_casos.json")
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s" % out)


def main():
    secs = sys.argv[1:] or ["usa"]
    if "usa" in secs:
        os.environ.setdefault("SIM_STINT", "1560")   # 26 min no centro (o D1 mede 25)
        sec_usa(int(os.environ.get("SIM_NP", "12")), int(os.environ.get("SIM_KP", "4")))
    rest8 = [s for s in secs if s in ("sonda", "campanha", "ident")]
    if rest8:
        sec_8b1(rest8)
    restr = [s for s in secs if s in ("teto", "chefe")]
    if restr:
        sec_ronda(restr)
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
