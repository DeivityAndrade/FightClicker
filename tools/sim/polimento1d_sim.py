"""Simulacao do Polimento 1, parte P1d: mais coisa para comprar (arvore mais funda, loja, equipe) e o auto-clique (Metronomo 6+).

Design: docs/fases/polimento1-p1d-design.md. Roda em cima do polimento1c_sim.py (compra no meio da campanha, P1c) + polimento1_sim.py
(trunfos, P1b) + ronda2a_sim.py (o jogo de hoje com Ronda, brigas e o Apagao). So ACRESCENTA (nenhum arquivo antigo e editado; os
remendos ficam aqui e valem ao importar). Os numeros novos estao em P1D (abaixo): sao os mesmos do design; o Programador os passa
para data/*.json. Com SIM_P1D=0 nada novo entra e o resultado e o do P1c (secao 'ident').

O que entra no robo:
  1. LOJA ($): Megafone (+1 s no Grito, academia em diante), Carro de som (+1 s, depois do Kid), Apito (luva dourada aparece mais),
     luvas 5 e 6 (x1,5, academia / depois do Kid), Metronomo 6, 7 e 8 (so no CENTRO, cada nivel liberado por um no da regiao CENTRO);
  2. EQUIPE (Treino): Parceiro de sparring (academia em diante) e 4 REFORCOS (x2 na producao de um tipo de equipe, com N dele);
  3. ARVORE: 12 nos novos, 1 nivel mais fundo em cada regiao (ver P1D["nos"]); efeitos novos: frenzy_bonus, perk_bonus,
     crew_tier_mult, start_money, sponsor_early, arrival_generator, metronome_cap, night_money;
  4. APAGAO: limiar de abertura novo (P1D["chefe"]: cinturoes regionais minimos e/ou lenda minima), alavanca do Diretor.

Rodar (Python do Blender com -I):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento1d_sim.py [secao ...]
Secoes:
  curva    modos fim_meio e sala_p1c (P1c), 6 combinacoes x 3 e 4 cliques/s: 1o Kid / James, Apagao (abre, 1a vitoria; mediana e p25),
           tempo morto p90 e ESPERA por item novo p90 (criterio 1) por combinacao; auto-clique no centro (criterio 3);
           Treino ganho no centro por arte (D1);
  centro3  prova do centro a 3/s com o MESMO save: na chegada ao centro o robo e copiado; a copia ignora o aparelho da arte;
  teto     = ronda2a_sim teto com tudo do P1d;
  exportar tests/data/polimento1d_casos.json (casos exatos para o teste do Godot).
Alavancas: SIM_P1D=0 (sem nada do P1d), SIM_BOSS_REQ="belts=2,lenda=0", SIM_MODOS ("fim_meio,sala_p1c"), SIM_NC1 (jogadores; 10),
SIM_KC1 (campanhas; 14), SIM_CPS ("4,3"), SIM_COMBOS (como na 7b2), SIM_P1D_SEM="id,id" (tira itens/nos do P1d, para medir a parte de cada um).
"""
import copy
import json
import math
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import polimento1c_sim as pc  # noqa: E402  (P1c + P1b + ronda2a: remendos ao importar)
import polimento1_sim as p1  # noqa: E402
import ronda2a_sim as r2  # noqa: E402
import ronda_sim as rs  # noqa: E402
import fase2_sim as f2  # noqa: E402
import fase4_sim as f4  # noqa: E402
import fase4b_sim as f4b  # noqa: E402
import fase5_sim as f5  # noqa: E402
import fase6c2_sim as f6  # noqa: E402
import fase8a1_sim as f8  # noqa: E402
import fase8a2_sim as c8  # noqa: E402

med, pct = f4.mediana, f4.pct
ON = os.environ.get("SIM_P1D", "1") == "1"
SEM = set(x for x in os.environ.get("SIM_P1D_SEM", "").split(",") if x)
# Medido e cortado (design 2): o Apito dourado (espera da Luva Dourada x0,7) somado ao Segundo folego dava ~+35% no clique inteiro
# (mao + Grito) e abria o D1 a 4/s (24% -> 12% sem ele). SIM_P1D_APITO=1 o devolve, para medir.
if os.environ.get("SIM_P1D_APITO", "") != "1":
    SEM.add("golden_whistle")

# =================================================================== os numeros do P1d (= design, secoes 2 a 5)
P1D = {
    # ---- arvore: 12 nos novos (regiao, posicao, vizinhos, custo em Legado, efeito)
    "nos": [
        {"id": "body_second_wind", "region": "body", "kind": "milestone", "pos": [-4, -4], "neighbors": ["body_heavy_hands"],
         "cost": 1500, "effect": {"type": "frenzy_bonus", "value": 3}},
        {"id": "career_agent", "region": "career", "kind": "milestone", "pos": [4, -4], "neighbors": ["career_purse_2"],
         "cost": 2500, "effect": {"type": "sponsor_early", "value": 1}},
        {"id": "gar_mutirao", "region": "garage", "kind": "milestone", "pos": [-11, 0], "neighbors": ["gar_shoes"],
         "cost": 1200, "effect": {"type": "crew_tier_mult", "value": 2, "targets": ["neighbor_kid", "retired_uncle"]}},
        {"id": "camp_bank", "region": "campaign", "kind": "milestone", "pos": [11, 1], "neighbors": ["camp_extra_day"],
         "cost": 2500, "effect": {"type": "start_money", "value": 800}},
        {"id": "gym_sparring_crew", "region": "gym", "kind": "milestone", "pos": [10, -10], "neighbors": ["gym_partner"], "lock": "gym",
         "cost": 3000, "effect": {"type": "arrival_generator", "value": 5, "target": "gym_sparring"}},
        {"id": "box_tempo", "region": "boxing", "kind": "milestone", "pos": [0, -10], "neighbors": ["box_bell"], "lock": "art:boxing",
         "requires_art": "boxing", "cost": 3000, "effect": {"type": "perk_bonus", "value": 0.35}},
        {"id": "bjj_mount", "region": "bjj", "kind": "milestone", "pos": [0, 10], "neighbors": ["bjj_patience"], "lock": "art:bjj",
         "requires_art": "bjj", "cost": 3000, "effect": {"type": "perk_bonus", "value": 0.25}},
        {"id": "mt_spin", "region": "muay_thai", "kind": "milestone", "pos": [9, 6], "neighbors": ["mt_oil"], "lock": "art:muay_thai",
         "requires_art": "muay_thai", "cost": 3000, "effect": {"type": "perk_bonus", "value": 4}},
    ],
    "nos_centro": [
        {"id": "ctr_metro_6", "region": "center", "kind": "milestone", "pos": [14, -2], "neighbors": ["ctr_door", "ctr_metro_7"],
         "lock": "center", "cost": 6000, "effect": {"type": "metronome_cap", "value": 6}},
        {"id": "ctr_metro_7", "region": "center", "kind": "small", "pos": [16, -2], "neighbors": ["ctr_metro_6", "ctr_metro_8"],
         "lock": "center", "cost": 9000, "effect": {"type": "metronome_cap", "value": 7}},
        {"id": "ctr_metro_8", "region": "center", "kind": "milestone", "pos": [18, -2], "neighbors": ["ctr_metro_7"],
         "lock": "center", "cost": 13000, "effect": {"type": "metronome_cap", "value": 8}},
    ],
    "nos_gato": [
        {"id": "cat_lantern", "region": "black_cat", "kind": "milestone", "pos": [15, 7], "neighbors": ["cat_watch"],
         "lock": "black_cat:5", "cost": 12000, "effect": {"type": "night_money", "value": 2000}},
    ],
    # ---- loja ($)
    "megafone": [  # Grito da equipe +1 s cada (crew_share), em ordem
        {"id": "crew_click_2", "cost": 10000, "share": 0.5, "min_location": "center", "after_kid": False},
    ],
    # material da escolinha: compra n custa base x growth^n em $ e poe `legacy` Legado no pote
    "material": {"id": "school_gear", "base_cost": 2000, "growth": 1.5, "legacy": 25, "min_location": "gym", "reserva": 2.0},
    "apito": {"id": "golden_whistle", "cost": 3000, "wait_mult": 0.7, "min_location": "gym"},
    "luvas": [],   # (medido e cortado: luva 5/6 x1,5 multiplicava tambem o Metronomo; ver design 7)
    "metronomo": [  # niveis 6+: so no centro, ate o nivel liberado pelos nos (metronome_cap)
        {"id": "metronome_l6", "cost": 10000, "interval": 0.36},
        {"id": "metronome_l7", "cost": 20000, "interval": 0.33},
        {"id": "metronome_l8", "cost": 35000, "interval": 0.30},
    ],
    # ---- equipe (Treino)
    "sparring": {"id": "gym_sparring", "base_cost": 100000, "growth": 1.25, "production": 40, "min_location": "gym"},
    "reforcos": [  # x mult na producao de `gen` com `need` dele; custo em Treino
        {"id": "crew_up_neighbor", "gen": "neighbor_kid", "need": 25, "cost": 300000, "mult": 2},
        {"id": "crew_up_uncle", "gen": "retired_uncle", "need": 25, "cost": 5000000, "mult": 2},
        {"id": "crew_up_students", "gen": "center_students", "need": 10, "cost": 500000000, "mult": 2},
        {"id": "crew_up_students_2", "gen": "center_students", "need": 20, "cost": 8000000000, "mult": 2},
    ],
    # escolinha: aula n custa base x growth^n Treino e poe `legacy` Legado no pote (entra no fim, como a fama)
    "escolinha": {"id": "school_class", "base_cost": 500000, "growth": 1.15, "legacy": 15, "min_location": "gym", "reserva": 2.0},
    # ---- Apagao: limiar de abertura (alem de lenda nivel 5, os 3 bandidos e 1 cinturao): cinturoes regionais minimos, lenda minima
    "chefe": {"belts": 1, "lenda": 100},
}
for _x in [x for x in os.environ.get("SIM_BOSS_REQ", "").split(",") if x]:
    _k, _v = _x.split("=")
    P1D["chefe"][_k] = float(_v)
for _x in [x for x in os.environ.get("SIM_P1DV", "").split(";") if x]:   # "metronomo.0.interval=0.34;sparring.production=60"
    _k, _v = _x.split("=")
    _o = P1D
    _p = _k.split(".")
    for _q in _p[:-1]:
        _o = _o[int(_q)] if isinstance(_o, list) else _o[_q]
    _o[_p[-1]] = float(_v)

NOVOS_TIPOS = ("frenzy_bonus", "perk_bonus", "crew_tier_mult", "start_money", "sponsor_early", "arrival_generator", "metronome_cap",
               "night_money")
NOS_NOVOS = [n for n in P1D["nos"] + P1D["nos_centro"] + P1D["nos_gato"] if n["id"] not in SEM] if ON else []
IDS_NOVOS = {n["id"] for n in NOS_NOVOS}


def _ativo(item_id):
    return ON and item_id not in SEM


# =================================================================== arvore: nos novos no mapa e efeitos
def _injetar_nos():
    """Chamado no inicializador de cada processo (depois do r2._init_w, que recarrega os dados)."""
    if not ON:
        return
    tree = f5.DADOS[5]
    ids = {n["id"] for n in tree["nodes"]}
    for n in P1D["nos"]:
        if n["id"] in SEM or n["id"] in ids:
            continue
        tree["nodes"].append(dict(n, root=False))
        for v in n["neighbors"]:                       # o vizinho antigo passa a apontar para o no novo (aresta nos 2 sentidos)
            o = next((x for x in tree["nodes"] if x["id"] == v), None)
            if o is not None and n["id"] not in o["neighbors"]:
                o["neighbors"] = list(o["neighbors"]) + [n["id"]]
    for lista, mod in ((P1D["nos_centro"], c8), (P1D["nos_gato"], rs)):
        for n in lista:
            if n["id"] in SEM or n["id"] in mod.NOS_IDS:
                continue
            mod.NOS.append(dict(n, root=False))
            mod.NOS_IDS.append(n["id"])
            for v in n["neighbors"]:
                o = next((x for x in mod.NOS if x["id"] == v), None)
                if o is not None and n["id"] not in o["neighbors"]:
                    o["neighbors"] = list(o["neighbors"]) + [n["id"]]


_bonus_ant = f5.bonus54


def _bonus(mapa, comprados, arte):
    novos = {i for i in comprados if i in IDS_NOVOS}
    b = _bonus_ant(mapa, set(comprados) - {i for i in novos if mapa.get(i, {}).get("effect", {}).get("type") in NOVOS_TIPOS}, arte)
    b.setdefault("frenzy_bonus", 0.0)
    b.setdefault("perk_bonus", 0.0)
    b.setdefault("crew_tier_mult", {})
    b.setdefault("start_money", 0)
    b.setdefault("sponsor_early", 0)
    b.setdefault("arrival_generator", {})
    b.setdefault("metronome_cap", 5)
    b.setdefault("night_money", 0.0)
    for i in novos:
        n = mapa.get(i)
        if n is None:
            continue
        ra = n.get("requires_art", "")
        if ra and ra != arte:
            continue
        ef = n["effect"]
        t, v = ef["type"], ef["value"]
        if t not in NOVOS_TIPOS:
            continue
        if t == "crew_tier_mult":
            for g in ef["targets"]:
                b[t][g] = b[t].get(g, 1.0) * v
        elif t == "arrival_generator":
            b[t][ef["target"]] = max(b[t].get(ef["target"], 0), int(v))
        elif t == "metronome_cap":
            b[t] = max(b[t], int(v))
        else:
            b[t] += v
    return b


f5.bonus54 = _bonus


# =================================================================== estado por carreira
def _st(self):
    d = self.__dict__.get("_p1d")
    if d is None:
        d = {"mega": 0, "apito": False, "refs": set(), "gens_v": None, "metro_ext": False, "spar": False, "luvas_ext": 0,
             "amostras": [], "ctr": [], "px": 0.0, "pc": 0.0}
        self.__dict__["_p1d"] = d
        if ON:
            self.luvas = list(self.luvas)
            self.metro_niveis = list(self.metro_niveis)
    return d


LOCN = {"garage": 0, "gym": 1, "center": 2}


def _loc_nivel(self):
    if getattr(self, "ctr_t0", None) is not None:
        return 2
    return 1 if self.mudou else 0


def _depois_do_kid(self):
    return r2.IDX_KID is not None and self.vitorias > r2.IDX_KID


def _mult_gen(self, gid):
    m = float(self.b.get("crew_tier_mult", {}).get(gid, 1.0)) if ON else 1.0
    for rf in P1D["reforcos"]:
        if rf["gen"] == gid and rf["id"] in _st(self)["refs"]:
            m *= rf["mult"]
    return m


def _refaz_gens(self):
    """self.gens com a producao ja multiplicada (no da garagem, reforcos). A lista guarda o dado original em '_g0'."""
    if not ON:
        return
    st = _st(self)
    chave = (tuple(sorted(st["refs"])), tuple(sorted(self.b.get("crew_tier_mult", {}).items())), len(self.gens))
    if st["gens_v"] == chave and all("_g0" in g for g in self.gens):
        return
    novos = []
    for g in self.gens:
        g0 = g.get("_g0", g)
        novos.append(dict(g0, production=float(g0["production"]) * _mult_gen(self, g0["id"]), _g0=g0))
    self.gens = novos
    st["gens_v"] = (chave[0], chave[1], len(self.gens))


SPAR = dict(P1D["sparring"], name="Parceiro de sparring")


def _abrir_academia(self):
    """Na academia (e no centro): Parceiro de sparring na equipe, luvas 5 e 6 na loja; no 'chegam N de saida' (completa ate N)."""
    st = _st(self)
    if not self.mudou:
        return
    if st["spar"]:
        n = int(self.b.get("arrival_generator", {}).get(SPAR["id"], 0))
        if n and self.qtd.get(SPAR["id"], 0) < n and SPAR["id"] in self.qtd:
            self.qtd[SPAR["id"]] = n
        return
    st["spar"] = True
    if _ativo(SPAR["id"]) and SPAR["id"] not in [g.get("id") for g in self.gens]:
        self.gens = list(self.gens) + [dict(SPAR)]
        self.qtd[SPAR["id"]] = max(self.qtd.get(SPAR["id"], 0), int(self.b.get("arrival_generator", {}).get(SPAR["id"], 0)))
        st["gens_v"] = None


def _luvas_disp(self):
    """Quantas luvas da escada estao a venda agora (as 4 de sempre + as do P1d liberadas pelo local / Kid)."""
    st = _st(self)
    n0 = len(self.luvas) - st["luvas_ext"]
    for L in P1D["luvas"]:
        if not _ativo(L["id"]) or L["id"] in [x["id"] for x in self.luvas]:
            continue
        if _loc_nivel(self) >= 1 and (not L["after_kid"] or _depois_do_kid(self)):
            self.luvas.append({"id": L["id"], "cost": L["cost"], "click_multiplier": L["click_multiplier"]})
            st["luvas_ext"] += 1
    return n0


def _metro_disp(self):
    """Niveis 6+ do Metronomo: so no centro, ate o nivel liberado pelos nos (um no comprado no meio vale na hora)."""
    st = _st(self)
    if getattr(self, "ctr_t0", None) is None or not ON:
        return
    cap = int(self.b.get("metronome_cap", 5))
    ids = [x.get("id") for x in self.metro_niveis]
    for i, M in enumerate(P1D["metronomo"]):
        if 6 + i <= cap and _ativo(M["id"]) and M["id"] not in ids and len(self.metro_niveis) == 5 + i:
            self.metro_niveis.append(dict(M))
            ids.append(M["id"])


# =================================================================== remendos
_init_ant = f6.Carreira6.__init__


def _init(self, *a, **kw):
    _init_ant(self, *a, **kw)
    _st(self)
    if ON and self.b.get("start_money") and not rs.ON:
        self.dinheiro += float(self.b["start_money"])   # (com a Ronda ligada o ronda_sim ja soma start_money)
    _refaz_gens(self)


f6.Carreira6.__init__ = _init

_cc_ant = f5.Carreira5.cc_share


def _cc(self):
    v = _cc_ant(self)
    if not v or not ON:
        return v
    st = _st(self)
    base = f5.F52["cc_share"] + self.b.get("crew_click_bonus", 0.0)
    extra = sum(m["share"] for m in P1D["megafone"][:st["mega"]])
    return v * (base + extra) / base if base > 0 else v


f5.Carreira5.cc_share = _cc

_fren_ant = f5.Carreira5.fren_passo


def _fren(self, dt):
    if not ON:
        return _fren_ant(self, dt)
    st = _st(self)
    w0, r0 = self.ev_wait, self.fren_rest
    r = _fren_ant(self, dt)
    if st["apito"] and self.ev_wait > w0 + 1e-9:
        self.ev_wait *= P1D["apito"]["wait_mult"]
    if self.fren_rest > r0 + 1e-9 and self.b.get("frenzy_bonus"):
        self.fren_rest += float(self.b["frenzy_bonus"])
    return r


f5.Carreira5.fren_passo = _fren

_perk_ant = p1._perk


def _perk(self):
    p = _perk_ant(self)
    if not p or not ON or not self.b.get("perk_bonus"):
        return p
    p = dict(p)
    v = float(self.b["perk_bonus"])
    if p["type"] in ("rhythm", "grip"):
        p["bonus_max"] = float(p["bonus_max"]) + v
    elif p["type"] == "marks":
        p["spin_mult"] = float(p["spin_mult"]) + v
    return p


p1._perk = _perk


def _fren_med_com(self, wait_mult=1.0, extra_s=0.0):
    """Media do FRENESI (a mesma conta do Carreira5.__init__) com a espera x wait_mult e +extra_s de FRENESI."""
    if self.pega <= 0:
        return 1.0
    L, q = f4b.LUVA, f5.F52["crew_chance"]
    ciclo = (L["wait_min"] + L["wait_max"]) / 2.0 * wait_mult + self.pega * f4b.ROBO_LUVA["react"] + (1 - self.pega) * L["visible_seconds"]
    return 1.0 + (L["frenzy_mult"] - 1.0) * min(1.0, self.pega * (1 - q) * (L["frenzy_seconds"] + extra_s) / ciclo)


def _comprar_loja(self):
    _comprar_loja_base(self)
    if not ON:
        return
    st = _st(self)
    Mt = P1D["material"]
    guarda = self.P["move"]["cost"] if (self.cinturao and not self.mudou and not self.belt_ends) else 0.0
    if _ativo(Mt["id"]) and _loc_nivel(self) >= LOCN[Mt["min_location"]]:
        pend = _pendente_dinheiro(self)
        while True:
            c = Mt["base_cost"] * Mt["growth"] ** st.get("material", 0)
            if self.dinheiro - guarda + 1e-9 < c + pend:     # guarda para a proxima luva/Metronomo/Grito/Megafone/Apito
                break
            self.dinheiro -= c
            st["material"] = st.get("material", 0) + 1
            self.eventos.append((self.t, Mt["id"]))


def _pendente_treino(self):
    """Soma dos precos das proximas compras de Treino que dao poder (aparelho, proxima melhoria de cada aparelho, reforcos)."""
    ps = []
    u = self.proximo_unlock()
    if u is not None:
        ps.append(float(u["cost"]))
    for a in self.aps():
        if a in self.owned and self.nivel.get(a, 0) < len(self.ups.get(a, [])):
            ps.append(float(self.ups[a][self.nivel[a]]["cost"]))
    st = _st(self)
    for rf in P1D["reforcos"]:
        if _ativo(rf["id"]) and rf["id"] not in st["refs"] and self.qtd.get(rf["gen"], 0) >= rf["need"]:
            ps.append(float(rf["cost"]))
    return sum(ps)   # a aula so usa a sobra de verdade: o robo guarda para TODO o poder pendente (aparelho, melhorias, reforcos)


def _pendente_dinheiro(self):
    """Preco da proxima compra de dinheiro que importa (luva, Metronomo, Grito, Megafone, Apito); 0 se nao ha nenhuma."""
    ps = []
    if self.luva < len(self.luvas):
        ps.append(float(self.luvas[self.luva]["cost"]))
    if self.metro < len(self.metro_niveis):
        ps.append(float(self.metro_niveis[self.metro]["cost"]))
    if f5.F52["cc_cost"] > 0 and self.cc == 0:
        ps.append(f5.F52["cc_cost"])
    st = _st(self)
    if self.cc and st["mega"] < len(P1D["megafone"]):
        M = P1D["megafone"][st["mega"]]
        if _ativo(M["id"]) and _loc_nivel(self) >= LOCN[M["min_location"]]:
            ps.append(float(M["cost"]))
    A = P1D["apito"]
    if not st["apito"] and _ativo(A["id"]) and _loc_nivel(self) >= 1:
        ps.append(float(A["cost"]))
    return min(ps) if ps else 0.0


def _comprar_loja_base(self):
    """f5.Carreira5.comprar_loja (o robo de sempre: a melhor razao ganho/preco) + os itens novos da loja do P1d."""
    if CENTRO3[0] and getattr(self, "ctr_t0", None) is not None and not self.__dict__.get("_forked"):
        _bifurcar(self)
    if ON:
        _st(self)
        _abrir_academia(self)
        _luvas_disp(self)
        _metro_disp(self)
    st = _st(self) if ON else None
    fe = self.fator_equipe()
    guarda = self.P["move"]["cost"] if (self.cinturao and not self.mudou and not self.belt_ends) else 0.0
    while True:
        livre = self.dinheiro - guarda
        ops = []
        for g in self.pgens:
            c = f2.custo_gerador(g, self.pqtd[g["id"]])
            ops.append((g["production"] * (1 + self.b["passive_bonus"]) * fe / c, "pgen", g["id"], c))
        if self.luva < len(self.luvas) and self.luva_fechada == 0:
            L = self.luvas[self.luva]
            ganho = self.clique_medio() * (L["click_multiplier"] - 1)
            ops.append((ganho / L["cost"], "luva", L["id"], float(L["cost"])))
        if self.metro < len(self.metro_niveis):
            M = self.metro_niveis[self.metro]
            novo = 1.0 / M["interval"]
            w = self.pesos()
            ganho = sum(self.por_soco(a) * w.get(a, 0.0) for a in self.aps()) * (novo - self.metro_s())
            ops.append((ganho / M["cost"], "metro", M["id"], float(M["cost"])))
        if f5.F52["cc_cost"] > 0 and self.cc == 0:
            ganho = (f5.F52["cc_share"] + self.b.get("crew_click_bonus", 0.0)) * self.passivo() * self.cps * self.media_crit * self.fren_med
            ops.append((ganho / f5.F52["cc_cost"], "cc", "crew_click", f5.F52["cc_cost"]))
        if ON:
            if self.cc and st["mega"] < len(P1D["megafone"]):
                M = P1D["megafone"][st["mega"]]
                if _ativo(M["id"]) and _loc_nivel(self) >= LOCN[M["min_location"]] and (not M["after_kid"] or _depois_do_kid(self)):
                    ganho = M["share"] * self.passivo() * self.cps * self.media_crit * self.fren_med
                    ops.append((ganho / M["cost"], "mega", M["id"], float(M["cost"])))
            A = P1D["apito"]
            if not st["apito"] and _ativo(A["id"]) and _loc_nivel(self) >= 1 and self.pega > 0:
                novo = _fren_med_com(self, A["wait_mult"], self.b.get("frenzy_bonus", 0.0))
                velho = _fren_med_com(self, 1.0, self.b.get("frenzy_bonus", 0.0))
                ganho = (self.clique_medio() + self.passivo()) * (novo / velho - 1.0)
                ops.append((ganho / A["cost"], "apito", A["id"], float(A["cost"])))
        if not ops:
            return
        ops.sort(reverse=True)
        _, tipo, id_, c = ops[0]
        if livre + 1e-9 < c:
            cabe = [o for o in ops if o[3] <= livre + 1e-9]
            if not (self.perigoso and cabe):
                return
            _, tipo, id_, c = cabe[0]
        self.dinheiro -= c
        if tipo == "pgen":
            self.pqtd[id_] += 1
            self.eventos.append((self.t, ("1o " if self.pqtd[id_] == 1 else "loja ") + id_))
        elif tipo == "cc":
            self.cc = 1
            self.eventos.append((self.t, id_))
        elif tipo == "mega":
            st["mega"] += 1
            self.eventos.append((self.t, id_))
        elif tipo == "apito":
            st["apito"] = True
            self.eventos.append((self.t, id_))
        elif tipo == "luva":
            self.luva += 1
            self.eventos.append((self.t, id_))
            if id_ == "glove_l3":
                self.t_l3 = self.t
            if f5.CAIXA:
                self.luva_fechada += 1
                self.nova_caixa("luva", id_)
        else:
            self.metro += 1
            self.metro_compras.append(self.t)
            self.eventos.append((self.t, id_))


c8._loja_orig = _comprar_loja       # o c8._loja (registro no centro) chama este

_cg_ant = f5.Carreira5.comprar_garagem


def _comprar_garagem(self):
    if ON:
        _st(self)
        _abrir_academia(self)
        _refaz_gens(self)
    _cg_ant(self)
    if not ON:
        return
    st = _st(self)
    for rf in P1D["reforcos"]:
        if rf["id"] in st["refs"] or not _ativo(rf["id"]) or self.qtd.get(rf["gen"], 0) < rf["need"]:
            continue
        if self.saldo + 1e-9 >= rf["cost"]:
            self.saldo -= rf["cost"]
            st["refs"].add(rf["id"])
            self.eventos.append((self.t, rf["id"]))
            _refaz_gens(self)
    E = P1D["escolinha"]
    if _ativo(E["id"]) and _loc_nivel(self) >= 1:
        pend = _pendente_treino(self)
        while True:
            c = E["base_cost"] * E["growth"] ** st.get("aulas", 0)
            if self.saldo + 1e-9 < c + pend:       # o robo guarda para a proxima melhoria/aparelho; a aula usa o que sobra
                break
            self.saldo -= c
            st["aulas"] = st.get("aulas", 0) + 1


f5.Carreira5.comprar_garagem = _comprar_garagem

_pote_ant = f4.Carreira4.pote


def _pote(self):
    p = _pote_ant(self)
    if ON:
        st = self.__dict__.get("_p1d")
        if st and st.get("aulas"):
            p += int(st["aulas"]) * int(P1D["escolinha"]["legacy"])
        if st and st.get("material"):
            p += int(st["material"]) * int(P1D["material"]["legacy"])
    return p


f4.Carreira4.pote = _pote

# patrocinio cedo (career_agent) e dinheiro por noite (cat_lantern)
_tl_ant = r2.Carreira2a.talvez_lutar    # = o do P1c (compra no meio) por cima do 2a


def _talvez(self):
    req0 = c8.SP["requires_regional_belts"] if c8.SP else None
    if ON and c8.SP and self.b.get("sponsor_early"):
        c8.SP["requires_regional_belts"] = max(0, req0 - int(self.b["sponsor_early"]))
    try:
        r = _tl_ant(self)
    finally:
        if c8.SP:
            c8.SP["requires_regional_belts"] = req0
    _amostrar(self)
    return r


r2.Carreira2a.talvez_lutar = _talvez

_noite_ant = r2.Carreira2a._noite


NOITES = []


def _noite(self):
    lenda = rs._ST["lenda"] + self.lenda_c
    prox = next((x for x in r2.BANDS if x["id"] not in r2._L["won"]), None)
    NOITES.append((self.k, len(r2._L.get("cinto", [])), lenda, prox is None and bool(r2._L.get("belt")) and bool(self.arte)
                   and rs.nivel(lenda) >= r2.BOSS["requires"]["legend_level"]))
    _noite_ant(self)
    if ON and self.b.get("night_money"):
        self.dinheiro += float(self.b["night_money"])
        self.dinheiro_total += float(self.b["night_money"])


r2.Carreira2a._noite = _noite

_chefe_ant = r2.Carreira2a._noite_chefe


def _noite_chefe(self, jog, rng):
    """Limiar de abertura do Apagao (P1D['chefe']): cinturoes regionais da linhagem e lenda minimos. Antes de abrir, a noite e uma
    noite comum (a do ronda2a, sem chefe)."""
    if not r2._L.get("boss_open_k"):
        cintos = len(r2._L.get("cinto", []))
        lenda = rs._ST["lenda"] + self.lenda_c
        if cintos < P1D["chefe"]["belts"] or lenda < P1D["chefe"]["lenda"]:
            return False
    return _chefe_ant(self, jog, rng)


r2.Carreira2a._noite_chefe = _noite_chefe


# =================================================================== medidas por passo (amostra a cada 10 s de sala)
def _novo_pagavel(self):
    """Ha item NOVO pagavel agora? (Nao conta repetir uma unidade de equipe ou do Nelson.) Devolve o tipo ou ''."""
    s, d = self.saldo, self.dinheiro
    guarda = self.P["move"]["cost"] if (self.cinturao and not self.mudou and not self.belt_ends) else 0.0
    u = self.proximo_unlock()
    if u is not None and u["cost"] <= s + 1e-9:
        return "aparelho"
    for a in self.aps():
        if a in self.owned and self.nivel.get(a, 0) < len(self.ups.get(a, [])) and float(self.ups[a][self.nivel[a]]["cost"]) <= s + 1e-9:
            return "melhoria"
    renda = self.clique_medio() + self.passivo()
    fe = self.fator_equipe() * (1 + self.b["passive_bonus"]) * (1.0 + self.cc_share() * self.cps * self.media_crit)
    for g in self.gens:
        if f2.custo_gerador(g, self.qtd.get(g["id"], 0)) <= s + 1e-9:
            if self.qtd.get(g["id"], 0) == 0:
                return "equipe_nova"
            if float(g["production"]) * fe >= 0.01 * renda:      # +1 da equipe que da >= 1% da renda/s (com o Grito)
                return "equipe_1pct"
    if ON:
        E = P1D["escolinha"]
        if _ativo(E["id"]) and _loc_nivel(self) >= 1 and E["base_cost"] * E["growth"] ** _st(self).get("aulas", 0) <= s + 1e-9:
            return "aula"
    if ON:
        st = _st(self)
        for rf in P1D["reforcos"]:
            if _ativo(rf["id"]) and rf["id"] not in st["refs"] and self.qtd.get(rf["gen"], 0) >= rf["need"] and rf["cost"] <= s + 1e-9:
                return "reforco"
    livre = d - guarda
    if self.luva < len(self.luvas) and self.luva_fechada == 0 and float(self.luvas[self.luva]["cost"]) <= livre + 1e-9:
        return "luva"
    if self.metro < len(self.metro_niveis) and float(self.metro_niveis[self.metro]["cost"]) <= livre + 1e-9:
        return "metronomo"
    if f5.F52["cc_cost"] > 0 and self.cc == 0 and f5.F52["cc_cost"] <= livre + 1e-9:
        return "grito"
    for g in self.pgens:
        if self.pqtd[g["id"]] == 0 and f2.custo_gerador(g, 0) <= livre + 1e-9:
            return "nelson"
    if ON:
        st = _st(self)
        if self.cc and st["mega"] < len(P1D["megafone"]):
            M = P1D["megafone"][st["mega"]]
            if _ativo(M["id"]) and _loc_nivel(self) >= LOCN[M["min_location"]] and (not M["after_kid"] or _depois_do_kid(self)) and M["cost"] <= livre + 1e-9:
                return "megafone"
        A = P1D["apito"]
        if not st["apito"] and _ativo(A["id"]) and _loc_nivel(self) >= 1 and A["cost"] <= livre + 1e-9:
            return "apito"
        Mt = P1D["material"]
        if _ativo(Mt["id"]) and _loc_nivel(self) >= 1 and Mt["base_cost"] * Mt["growth"] ** st.get("material", 0) <= livre + 1e-9:
            return "material"
    # arvore: no a vista que o Legado GUARDADO paga (jogador da sala / compra no meio)
    L = pc.LIN
    if L.get("mapa") is not None and pc.MODO[0] != "fim":
        disp = L["legado"] - L["meio_gasto"]
        ja = L["comprados"] | L["meio_c"]
        flags = {"gym": L["flags"]["gym"] or self.mudou, "arts": set(L["flags"]["arts"]) | ({"boxing", "bjj"} if self.mudou else set())}
        ok = f5.uteis(L["mapa"], L["artes_robo"])
        lenda0 = rs._ST["lenda"]
        rs._ST["lenda"] = lenda0 + getattr(self, "lenda_c", 0)
        try:
            vis = f5.visiveis(L["mapa"], ja, flags)
        finally:
            rs._ST["lenda"] = lenda0
        if any(i in ok and L["mapa"][i]["cost"] <= disp for i in vis):
            return "no"
    return ""


def _amostrar(self):
    st = _st(self)
    clk = self.clk
    if clk + 1e-9 < st["px"]:
        return
    st["px"] = clk + 10.0
    ctr = getattr(self, "ctr_t0", None) is not None
    sig = (st.get("aulas", 0), st.get("material", 0), st["mega"], st["apito"], len(st["refs"]), self.luva, self.metro,
           sum(self.nivel.values()), len(self.owned), sum(1 for v in self.qtd.values() if v > 0), self.cc,
           sum(1 for v in self.pqtd.values() if v > 0), len(pc.LIN.get("meio_c", ()) or ()))
    tipo = _novo_pagavel(self)
    if not tipo and st.get("sig_ant") is not None and sig != st["sig_ant"]:
        tipo = "comprou"          # o robo ja comprou algo novo desde a amostra anterior: havia o que comprar
    st["sig_ant"] = sig
    st["amostras"].append((clk, tipo, ctr, self.vitorias, _loc_nivel(self)))
    if ctr and clk >= st["pc"]:
        st["pc"] = clk + 30.0
        a = self.foco()
        vc = self.valor_clique(a)                      # 1 clique, sem critico, com o Grito
        metro = self.metro_treino_s(a)
        equipe = self.passivo()
        mao_s = self.cps * self.valor_clique(a) * self.media_crit
        st["ctr"].append((clk - (self.__dict__.get("_ctr_clk0") or clk), vc, metro, equipe, mao_s, self.metro, a == self.sig))
        if self.__dict__.get("_ctr_clk0") is None:
            self.__dict__["_ctr_clk0"] = clk


# =================================================================== prova do centro com o MESMO save (usa x ignora o aparelho da arte)
CENTRO3 = [os.environ.get("SIM_CENTRO3", "") == "1"]   # (variavel de ambiente: os processos do Pool herdam)
PARES = []
_foco_ant = f5.Carreira5.foco
_pesos_ant = f5.Carreira5.pesos


def _foco_ign(self):
    a = _foco_ant(self)
    if self.__dict__.get("_ignora") and a == self.sig:
        a = f5.BAG
        self.__dict__["_fa"] = a
    return a


def _pesos_ign(self):
    w = _pesos_ant(self)
    if self.__dict__.get("_ignora") and self.sig in w:
        w = dict(w)
        w[self.sig] = 0.0
    return w


f5.Carreira5.foco = _foco_ign
f5.Carreira5.pesos = _pesos_ign


def _bifurcar(self):
    """Na chegada ao centro: copia o jogador e roda a estadia da copia IGNORANDO o aparelho da arte (foco e tecnicas); o original
    segue usando. Todo o estado global da linhagem e guardado e devolvido, para a copia nao mexer na linhagem."""
    self.__dict__["_forked"] = True
    if not self.sig or self.sig not in self.owned:
        return
    globais = (copy.deepcopy(r2._L), copy.deepcopy(rs._ST), copy.deepcopy(c8._ST), copy.deepcopy(pc.LIN), list(GUARDA))
    cg = self.__dict__.pop("comprar_garagem", None)
    try:
        cp = copy.deepcopy(self)
    finally:
        if cg is not None:
            self.__dict__["comprar_garagem"] = cg
    cp.__dict__["_ignora"] = True
    cp.__dict__["_p1d_guardado"] = True
    gt0 = self.__dict__.get("_gt", 0.0)
    f5.Carreira5.rodar(cp)
    r2._L.clear(); r2._L.update(globais[0])
    rs._ST.clear(); rs._ST.update(globais[1])
    c8._ST.clear(); c8._ST.update(globais[2])
    pc.LIN.clear(); pc.LIN.update(globais[3])
    GUARDA[:] = globais[4]
    self.__dict__["_par"] = (gt0, cp.__dict__.get("_gt", 0.0) - gt0, max(1e-9, cp.t - self.t), self.t)


# =================================================================== uma linhagem: guarda as medidas por campanha
_rodar_r2 = r2.Carreira2a.rodar
GUARDA = []


def _rodar_guarda(self):
    r = _rodar_r2(self)
    if not getattr(self, "_p1d_guardado", False):
        self._p1d_guardado = True
        st = _st(self)
        GUARDA.append({"k": self.k, "fim": self.fim[0] if self.fim else None, "clk": self.clk, "amostras": list(st["amostras"]),
                       "ctr": list(st["ctr"]), "arte": self.arte, "mega": st["mega"], "apito": st["apito"], "refs": sorted(st["refs"]),
                       "luva": self.luva, "metro": self.metro, "aulas": st.get("aulas", 0), "material": st.get("material", 0), "qtd": dict(self.qtd), "din": self.dinheiro,
                       "ganho_ctr": (p1._ganho(self.__dict__.get("_serie", []), self.__dict__["_ctr"], 840.0)
                                     if self.__dict__.get("_ctr") is not None else None), "sig": self.sig,
                       "par": ((self.__dict__["_par"][1] / self.__dict__["_par"][2],                       # ritmo de ganho: ignora
                                (self.__dict__.get("_gt", 0.0) - self.__dict__["_par"][0]) / max(1e-9, self.t - self.__dict__["_par"][3]),   # usa
                                self.__dict__["_par"][2])
                               if self.__dict__.get("_par") else None)})
    return r


r2.Carreira2a.rodar = _rodar_guarda


def seq(args):
    GUARDA.clear()
    NOITES.clear()
    recs, L, compras = pc.seq(args)
    L = dict(L, p1d_noites=list(NOITES))
    return recs, L, compras, list(GUARDA)


def abre_com(noites, belts, lenda):
    """Campanha em que o Apagao abriria com o limiar (belts, lenda), pelas noites registradas (99 = nunca)."""
    return next((k for k, b, l, ok in noites if ok and b >= belts and l >= lenda), 99)


_r2_init_orig = r2._init_w


def _r2_init(*a, **kw):
    _r2_init_orig(*a, **kw)
    _injetar_nos()


r2._init_w = _r2_init          # vale tambem no 'teto' do ronda2a


def _init_w(arte, k):
    r2._init_w(arte, k, True, "medio", "nenhum", True, False, True)


def rodar_combo(arte, k, cps, n, K, modo):
    tarefas = [(cps, 1000 + s, K, "padrao", arte, "normal", f5.T_MAX5, modo) for s in range(n)]
    with Pool(f8._proc(), initializer=_init_w, initargs=(arte, k)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


# =================================================================== medidas
def esperas(amostras, fim_clk):
    """Para cada amostra: segundos ate a 1a amostra (a partir dela) com item novo pagavel. Sem nenhuma ate o fim: ate o fim."""
    out = []
    prox = None
    for clk, tipo, ctr, v, loc in reversed(amostras):
        if tipo:
            prox = clk
        out.append(((prox if prox is not None else fim_clk) - clk, ctr, loc))
    out.reverse()
    return out


def _fk(x, nunca=False):
    if x is None or (nunca and x >= 99):
        return "-"
    return ("%.0f" % x) if abs(x - round(x)) < 1e-9 else ("%.1f" % x)


def _ganho_centro(serie, t0, dur):
    """Treino ganho entre t0 e t0+dur na serie do P1b (clk, gt...)."""
    if not serie or t0 is None:
        return None
    return p1._ganho(serie, t0, dur)


def sec_curva(n, K):
    modos = [m for m in os.environ.get("SIM_MODOS", "fim_meio,sala_p1c").split(",") if m]
    print("\n## P1d (%s): %d jogadores x %d campanhas; modos %s; chefe: >= %d cinturoes regionais, lenda >= %d" % (
        "LIGADO" if ON else "DESLIGADO = P1c", n, K, ", ".join(modos), P1D["chefe"]["belts"], P1D["chefe"]["lenda"]))
    print("| combinacao | cps | modo | 1o Kid (camp.) | 1o James (camp.; min) | Apagao abre: med / p25 / mais cedo | 1a vitoria med | "
          "morto p90 | espera por item novo: p90 ate o centro / p90 no centro / p50 | auto-clique no centro: clique / renda sem a mao (min) ; "
          "Metronomo / equipe (estadia, med) | compras novas por campanha (med) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    G = {m: {"abre": [], "vence": [], "morto": [], "esp": [], "espc": []} for m in modos}
    D1 = {m: {} for m in modos}
    LIMS = {}
    AUTO = {m: {"cp_min": [], "me": [], "mef": []} for m in modos}
    for (a, k) in f8.COMBOS:
        for cps in r2._cps_l():
            for modo in modos:
                res = rodar_combo(a, k, cps, n, K, modo)
                M = [pc._marcos(recs, L) for recs, L, _, _ in res]
                esp, espc, cpm, me, novas, ganhos = [], [], [], [], [], []
                for recs, L, compras, gd in res:
                    for g in gd:
                        for w, ctr, loc in esperas(g["amostras"], g["clk"]):
                            (espc if ctr else esp).append(w / 60.0)
                        if g["ctr"]:
                            pts = [x for x in g["ctr"] if x[0] >= 120]       # depois dos 2 primeiros min do centro
                            if pts:
                                cpm.append(min(x[1] / max(1e-9, x[2] + x[3]) for x in pts))
                                me.append(sum(x[2] for x in pts) / max(1e-9, sum(x[3] for x in pts)))
                                fim = [x for x in pts if x[0] >= pts[-1][0] - 300]   # ultimos 5 min da estadia
                                AUTO[modo]["mef"].append(sum(x[2] for x in fim) / max(1e-9, sum(x[3] for x in fim)))
                        novas.append(sum(1 for _ in g["amostras"]) and len([1 for e in g["refs"]]) + g["mega"] + int(g["apito"]))
                LIMS.setdefault((a, k, cps, modo), []).extend([L.get("p1d_noites", []) for recs, L, _, _ in res])
                for recs, L, compras, gd in res:
                    pri = next((g for g in gd if g["ganho_ctr"]), None)
                    if pri:
                        D1[modo].setdefault((a, cps), []).append(pri["ganho_ctr"])
                for m in M:
                    G[modo]["abre"].append(m["abre"])
                    G[modo]["vence"].append(m["vence"])
                    G[modo]["morto"] += m["morto"]
                G[modo]["esp"] += esp
                G[modo]["espc"] += espc
                AUTO[modo]["cp_min"] += cpm
                AUTO[modo]["me"] += me
                ab = [m["abre"] for m in M if m["abre"] < 99]
                print("| %s %s | %d/s | %s | %s | %s; %s | %s / %s / %s | %s | %.1f | %.1f / %.1f / %.1f | %s ; %s | %s |" % (
                    f8.NOME[a], f8.NOME_P[(a, k)], cps, modo, _fk(pc._f(M, "kid_k"), True), _fk(pc._f(M, "james_k"), True),
                    _fk(pc._f(M, "james_t")), _fk(med(ab) if ab else None, True), _fk(pct(ab, .25) if ab else None, True),
                    min(ab) if ab else "-", _fk(pc._f(M, "vence"), True),
                    pct([x for m in M for x in m["morto"]], .9), pct(esp, .9) if esp else float("nan"),
                    pct(espc, .9) if espc else float("nan"), pct(esp, .5) if esp else float("nan"),
                    ("%.2f" % min(cpm)) if cpm else "-", ("%.2f" % med(me)) if me else "-", _fk(med(novas)) if novas else "-"), flush=True)
    print()
    for modo in modos:
        g = G[modo]
        ab = [x for x in g["abre"] if x < 99]
        vc = [x for x in g["vence"] if x < 99]
        print("- %s: Apagao abre med %s (p25 %s; mais cedo %s; %d de %d), 1a vitoria med %s (p25-p75 %s-%s); morto p90 %.1f; "
              "espera por item novo p90 %.1f min ate o centro, %.1f no centro; auto-clique: clique/renda sem a mao (pior por "
              "estadia) min %.2f, p10 %.2f; Metronomo/equipe (estadia) med %.2f, p90 %.2f" % (
                  modo, _fk(med(ab) if ab else None), _fk(pct(ab, .25) if ab else None), min(ab) if ab else "-", len(ab), len(g["abre"]),
                  _fk(med(vc) if vc else None), _fk(pct(vc, .25) if vc else None), _fk(pct(vc, .75) if vc else None),
                  pct(g["morto"], .9), pct(g["esp"], .9) if g["esp"] else float("nan"), pct(g["espc"], .9) if g["espc"] else float("nan"),
                  min(AUTO[modo]["cp_min"]) if AUTO[modo]["cp_min"] else float("nan"),
                  pct(AUTO[modo]["cp_min"], .1) if AUTO[modo]["cp_min"] else float("nan"),
                  med(AUTO[modo]["me"]) if AUTO[modo]["me"] else float("nan"), pct(AUTO[modo]["me"], .9) if AUTO[modo]["me"] else float("nan")))


    for modo in modos:
        mf = AUTO[modo]["mef"]
        if mf:
            print("- %s: Metronomo/equipe nos ultimos 5 min de cada estadia no centro: med %.2f, p90 %.2f, fracao de estadias com equipe maior %.0f%%" % (
                modo, med(mf), pct(mf, .9), 100.0 * sum(1 for x in mf if x < 1) / len(mf)))
    lims = [tuple(int(v) for v in x.split(":")) for x in os.environ.get("SIM_LIMIARES", "1:0,2:0,1:80,1:90,2:80,3:0").split(",") if x]
    print("\n### Limiar de abertura do Apagao (contado pelas noites de cada linhagem): mediana / p25 / mais cedo da campanha em que abre")
    print("| combinacao | cps | modo | " + " | ".join("cint>=%d, lenda>=%d" % l for l in lims) + " |")
    print("|---|---|---|" + "---|" * len(lims))
    TOT = {}
    for (a, k, cps, modo), lst in LIMS.items():
        cel = []
        for l in lims:
            ab = [abre_com(nn, l[0], l[1]) for nn in lst]
            TOT.setdefault((modo, l), []).extend(ab)
            ok = [x for x in ab if x < 99]
            cel.append("%s / %s / %s (%d de %d)" % (_fk(med(ab), True), _fk(pct(ab, .25), True), min(ok) if ok else "-", len(ok), len(ab)))
        print("| %s %s | %d/s | %s | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], cps, modo, " | ".join(cel)))
    for (modo, l), ab in sorted(TOT.items()):
        ok = [x for x in ab if x < 99]
        print("- %s cint>=%d lenda>=%d: mediana %s, p25 %s, mais cedo %s (%d de %d abrem em %d campanhas)" % (
            modo, l[0], l[1], _fk(med(ab), True), _fk(pct(ab, .25), True), min(ok) if ok else "-", len(ok), len(ab), K))
    print("\n### D1: Treino ganho nos 14 primeiros min da 1a estadia no centro de cada linhagem (mediana por arte)")
    print("| modo | cps | Boxe | Jiu-jitsu | Muay Thai | diferenca (maior / menor - 1) |")
    print("|---|---|---|---|---|---|")
    for modo in modos:
        for cps in r2._cps_l():
            por = {}
            for (a, c), v in D1[modo].items():
                if c == cps:
                    por.setdefault(a, []).extend(v)
            ms = {a: med(v) for a, v in por.items() if v}
            if len(ms) >= 2:
                print("| %s | %d/s | %s | %s | %s | %.0f%% |" % (modo, cps, *["%.2fB" % (ms[a] / 1e9) if a in ms else "-" for a in ("boxing", "bjj", "muay_thai")],
                                                         100 * (max(ms.values()) / min(ms.values()) - 1)))


def sec_centro3(n, K):
    """Prova do centro a 3/s com o MESMO save: na chegada ao centro o jogador e copiado; a copia ignora o aparelho da arte."""
    CENTRO3[0] = True
    os.environ["SIM_CENTRO3"] = "1"
    modos = [m for m in os.environ.get("SIM_MODOS", "fim_meio,sala_p1c").split(",") if m]
    cps = int(os.environ.get("SIM_CPS3", "3"))
    print("\n## Centro a %d/s, mesmo save: ritmo de Treino ganho (por tempo de jogo) do centro ate o fim da campanha usando o aparelho da arte / ignorando (%d jogadores x %d campanhas)" % (cps, n, K))
    print("| combinacao | modo | pares | usa / ignora - 1 (mediana) | p25 | p75 |")
    print("|---|---|---|---|---|---|")
    POR = {}
    for (a, k) in f8.COMBOS:
        for modo in modos:
            res = rodar_combo(a, k, cps, n, K, modo)
            v = [g["par"][1] / g["par"][0] - 1 for _, _, _, gd in res for g in gd if g.get("par") and g["par"][0] > 0]
            POR.setdefault((a, modo), []).extend(v)
            print("| %s %s | %s | %d | %+.0f%% | %+.0f%% | %+.0f%% |" % (f8.NOME[a], f8.NOME_P[(a, k)], modo, len(v), 100 * med(v) if v else float("nan"),
                                                               100 * pct(v, .25) if v else float("nan"), 100 * pct(v, .75) if v else float("nan")), flush=True)
    for (a, modo), v in POR.items():
        print("- %s %s: %d pares, usa / ignora - 1 mediana %+.0f%%" % (f8.NOME[a], modo, len(v), 100 * med(v) if v else float("nan")))
    CENTRO3[0] = False
    os.environ["SIM_CENTRO3"] = ""


# =================================================================== casos exatos para o Godot
def _r(x, n=6):
    return round(float(x), n)


def sec_exportar():
    """tests/data/polimento1d_casos.json: contas exatas do P1d (formulas do design, secoes 2 a 6), lidas dos valores daqui (P1D)
    e dos dados de hoje (data/training.json, data/shop.json)."""
    import fase7b1_sim as f7b
    with open(os.path.join(f2.RAIZ, "data", "training.json"), encoding="utf-8") as fh:
        T = json.load(fh)
    with open(os.path.join(f2.RAIZ, "data", "shop.json"), encoding="utf-8") as fh:
        S = json.load(fh)
    ge = T["golden_event"]
    perks = {ap["id"]: ap["perk"] for ap in T["apparatus"] if ap.get("perk")}
    niv = S["metronome"]["levels"]
    casos = {"_doc": "P1d: casos exatos (docs/fases/polimento1-p1d-design.md; o Apito dourado foi cortado e nao aparece). Gerado por tools/sim/polimento1d_sim.py exportar. "
                     "Valores do P1d = os do design; os de hoje vem de data/. 'socos_s' = 1 / interval. Locais: garage < gym < center."}
    # 1. Metronomo 6+: so no centro, ate o nivel liberado pelos nos (metronome_cap; padrao 5)
    lv = [{"nivel": i + 1, "interval": x["interval"], "custo": x["cost"], "socos_s": _r(1.0 / x["interval"]), "so_no_centro": False}
          for i, x in enumerate(niv)]
    lv += [{"nivel": 6 + i, "interval": M["interval"], "custo": M["cost"], "socos_s": _r(1.0 / M["interval"]), "so_no_centro": True}
           for i, M in enumerate(P1D["metronomo"])]
    venda = []
    for local in ("garage", "gym", "center"):
        for nos in ([], ["ctr_metro_6"], ["ctr_metro_6", "ctr_metro_7"], ["ctr_metro_6", "ctr_metro_7", "ctr_metro_8"]):
            cap = max([5] + [int(n["effect"]["value"]) for n in P1D["nos_centro"] if n["id"] in nos])
            venda.append({"local": local, "nos": nos, "nivel_maximo_a_venda": cap if local == "center" else 5})
    casos["metronomo"] = {"niveis": lv, "venda": venda}
    # 2. Grito: share = crew_share (1) + crew_click_bonus (nos) + megafones; grito por clique = share x producao_total()
    g = []
    for link in (0.0, 0.5):
        for mega in range(len(P1D["megafone"]) + 1):
            share = float(S["crew_click"]["crew_share"]) + link + sum(m["share"] for m in P1D["megafone"][:mega])
            g.append({"crew_click_bonus": link, "megafones": mega, "share": share, "producao_s": 1000.0, "grito_por_clique": _r(share * 1000.0)})
    casos["grito"] = g
    # 3. Apito e Segundo folego
    fb = next(n["effect"]["value"] for n in P1D["nos"] if n["id"] == "body_second_wind")
    casos["luva_dourada"] = [   # (o Apito dourado foi cortado: so o no Segundo folego mexe aqui)
        {"frenzy_bonus": 0, "wait_min": ge["wait_min"], "wait_max": ge["wait_max"], "frenzy_seconds": ge["frenzy_seconds"]},
        {"frenzy_bonus": fb, "wait_min": ge["wait_min"], "wait_max": ge["wait_max"], "frenzy_seconds": ge["frenzy_seconds"] + fb}]
    # 4. Trunfos com perk_bonus (nos box_tempo / bjj_mount / mt_spin)
    pb = {n["requires_art"]: n["effect"]["value"] for n in P1D["nos"] if n["effect"]["type"] == "perk_bonus"}
    rh, gr, mk = dict(perks["speed_bag"]), dict(perks["grappling_dummy"]), dict(perks["kick_bag"])
    tr = {"ritmo": [], "pegada": [], "rodado": []}
    for com in (False, True):
        r = dict(rh, bonus_max=rh["bonus_max"] + (pb["boxing"] if com else 0))
        for nv in (0, 1, 5, 10):
            tr["ritmo"].append({"no": com, "nivel": nv, "mult": _r(p1.fator_ritmo(r, nv))})
        q = dict(gr, bonus_max=gr["bonus_max"] + (pb["bjj"] if com else 0))
        for sec in (0, 30, 60, 90):
            tr["pegada"].append({"no": com, "segundos": sec, "mult": _r(p1.fator_pegada(q, sec))})
        m = dict(mk, spin_mult=mk["spin_mult"] + (pb["muay_thai"] if com else 0))
        for st_ in (0.0, 0.5):
            ch, mu = f7b.mt_crit(st_)
            tr["rodado"].append({"no": com, "estilo": st_, "spin_mult": m["spin_mult"], "crit_chance": _r(ch), "crit_mult": _r(mu),
                                 "media_do_clique": _r(p1.fator_marcas(m, ch, mu))})
    casos["trunfo"] = tr
    # 5. Equipe: Parceiro de sparring, reforcos, escolinha, chegada na academia, mutirao
    sp = P1D["sparring"]
    casos["sparring"] = {"producao": sp["production"], "custos": [{"tem": q, "custo": _r(sp["base_cost"] * sp["growth"] ** q, 2)} for q in range(6)],
                         "a_venda": {"garage": False, "gym": True, "center": True}}
    casos["reforcos"] = [{"id": rf["id"], "gerador": rf["gen"], "precisa": rf["need"], "custo": rf["cost"], "mult": rf["mult"]}
                         for rf in P1D["reforcos"]]
    E = P1D["escolinha"]
    casos["escolinha"] = {"legado_por_aula": E["legacy"], "a_venda": {"garage": False, "gym": True, "center": True},
                          "aulas": [{"ja_deu": n, "custo_da_proxima": _r(E["base_cost"] * E["growth"] ** n, 2), "legado_no_pote": n * E["legacy"]}
                                    for n in (0, 1, 2, 5, 10, 20)],
                          "pote_exemplo": {"fama": 500, "legacy_per_fame": 2, "cinturao": False, "aulas": 10, "pote": 500 * 2 + 10 * E["legacy"]}}
    Mt = P1D["material"]
    casos["material"] = {"legado_por_unidade": Mt["legacy"], "a_venda": {"garage": False, "gym": True, "center": True},
                         "compras": [{"ja_comprou": n, "custo_da_proxima": _r(Mt["base_cost"] * Mt["growth"] ** n, 2), "legado_no_pote": n * Mt["legacy"]}
                                     for n in (0, 1, 2, 5, 10)],
                         "pote_exemplo": {"fama": 500, "legacy_per_fame": 2, "cinturao": False, "aulas": 10, "material": 4,
                                          "pote": 500 * 2 + 10 * E["legacy"] + 4 * Mt["legacy"]}}
    ag = next(n["effect"]["value"] for n in P1D["nos"] if n["id"] == "gym_sparring_crew")
    casos["chegada_academia"] = [{"no": False, "tem_antes": 0, "tem_depois": 0}, {"no": True, "tem_antes": 0, "tem_depois": ag},
                                 {"no": True, "tem_antes": ag + 2, "tem_depois": ag + 2}]
    mt = next(n["effect"] for n in P1D["nos"] if n["id"] == "gar_mutirao")
    casos["mutirao"] = {"alvos": mt["targets"], "mult": mt["value"],
                        "exemplo": {"vizinhos": 10, "tios": 2, "producao_antes": 10 * 1 + 2 * 8, "producao_depois": mt["value"] * (10 * 1 + 2 * 8)}}
    casos["inicio"] = {"start_money": next(n["effect"]["value"] for n in P1D["nos"] if n["id"] == "camp_bank")}
    casos["noite"] = {"night_money": P1D["nos_gato"][0]["effect"]["value"]}
    casos["patrocinio"] = [{"no": False, "cinturoes_regionais": 0, "fama": 250, "oferta": False},
                           {"no": True, "cinturoes_regionais": 0, "fama": 250, "oferta": True},
                           {"no": True, "cinturoes_regionais": 0, "fama": 150, "oferta": False}]
    ch = P1D["chefe"]
    lmin = int(max(64, ch["lenda"]))
    casos["chefe"] = {"requires": {"legend_level": 5, "all_bandits": True, "regional_belts_min": int(ch["belts"]), "legend_min": int(ch["lenda"])},
                      "exemplos": [{"cinturoes": b, "lenda": l, "abre": b >= ch["belts"] and l >= lmin}
                                   for b in (1, 2, 3) for l in sorted({64, lmin - 1, lmin}) if l >= 64]}
    out = os.path.join(f2.RAIZ, "tests", "data", "polimento1d_casos.json")
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado:", out)


_init_usa_orig = p1._init_usa


def _init_usa(arte, k):
    _init_usa_orig(arte, k)
    _injetar_nos()


p1._init_usa = _init_usa


def sec_usa(n, K):
    """P1b 'usa' (quem usa x ignora o aparelho da arte; D1 = Treino ganho nos SIM_D1MIN min de centro; fatias do centro) com tudo do
    P1d. Rodar com SIM_STINT=1560 SIM_D1MIN=25 (a medida do P1b)."""
    os.environ.setdefault("SIM_VARS", "F")
    os.environ.setdefault("SIM_IGN", "F")
    p1.sec_usa(n, K)


def main():
    secs = sys.argv[1:] or ["curva"]
    n, K = int(os.environ.get("SIM_NC1", "10")), int(os.environ.get("SIM_KC1", "14"))
    if "curva" in secs:
        sec_curva(n, K)
    if "usa" in secs:
        sec_usa(int(os.environ.get("SIM_NP", "10")), int(os.environ.get("SIM_KP", "8")))
    if "exportar" in secs:
        sec_exportar()
    if "centro3" in secs:
        sec_centro3(n, K)
    if "teto" in secs:
        sys.argv = [sys.argv[0], "teto"]
        r2.main()


if __name__ == "__main__":
    main()
