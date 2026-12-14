"""Simulacao da Fase 10d2 (Torneio secreto: o ciborgue). Design: docs/fases/fase10d2-design.md.
Valores: data/league_secret.json, 2o adversario (opp_sec_ciborgue). Enquanto o Programador nao grava o 2o no arquivo, vale o PADRAO_CIB
daqui (NUMEROS PROVISORIOS, design §1 e §10).

Roda em cima do fase10d1_sim.py (pilha inteira + o urso). So ACRESCENTA:
  1. o modo EMPERRA do mesmo roteiro (passive.bear com "heavy": "jam"; D6 da 10d1: mesmo formato, outra order, outros numeros):
       - sem SUBIDA: o 1o ataque dele e o 1o da ordem, no horario de sempre;
       - "scratch" = o golpe de maquina (dano x scratch_mult, critico e esquiva de sempre), um a cada scratch_gap_s (o TIQUE);
       - "paw" = o EMPERRA: NAO e golpe (nenhum sorteio, nenhum dano, nenhum evento de golpe); o braço trava na hora t e a JANELA
         ABERTA vale de (t, t + open_s]: seus golpes (normais e contragolpes) saem x open_mult. stand_s = 0: a janela comeca junto com
         o gesto (criterio 17). Emperra em qualquer estado (chao, clinch): e defeito da maquina, nao ataque (jam_free_only = false);
       - intervalos: proximo e o emperra -> on4_s; depois do emperra -> recover_s; entre golpes -> scratch_gap_s; x o fator de lentidao
         que o laco ja aplica (Canela: o metal amassa). O pano empurra como sempre;
       - letreiro do round (quiet): o emperra nunca comeca na faixa proibida; se cairia nela, ele da UM GOLPE A MAIS (o tique continua)
         e emperra depois dele;
       - ele nunca contragolpeia (como o urso).
  2. o ciborgue na ESCADA depois do urso (indice 19; 20 = escada completa), data de sempre (prep_days depois da vitoria sobre o urso).
  3. medidas: ritmo (campanhas da 1a chegada ao templo ate a 1a vitoria sobre o ciborgue), taticas, sinal (emperra visivel), 1o emperra,
     janela, tela, 2a arte (incl. O LENCOL), previa x real, desafio raro.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10d2_sim.py [secao ...]
Secoes:
  sonda      sem carreira: o ciborgue contra o vetor do urso (fase10d1_vetores.json) x SIM_10D2_FAT (padrao 1,1.5,2)
  carreira   carreiras (SIM_N10D x SIM_K10D, 6 combinacoes, SIM_CPS): grava em SIM_10D2_OUT
  ritmo      com as carreiras: 1a chegada ao templo -> 1a vitoria sobre o ciborgue, previa, vetores (grava tools/sim/fase10d2_vetores.json)
  luta       no vetor mediano da luta do ciborgue x SIM_10D2_LFAT (0.85,1.0): taticas, sinal, 1o emperra, janela, tela, 2a arte
  honesta    previa (200) x real (SIM_10D2_NH=1000), vetor x 0,7..1,3, as 6 combinacoes, sem e com O LENCOL
  desafio    o raro (ko_open: vencer com o golpe final dentro da janela) no vetor mediano
  exportar   tests/data/fase10d2_casos.json (so depois dos numeros fecharem)
Alavancas: SIM_10D2_ADV="F,A,R", SIM_10D2_ROT="campo=v;..." (roteiro), SIM_10D2_ORDEM="scratch,scratch,paw",
SIM_10D2_LOCK="submission.sub_cap=0.5;...", SIM_10D2_DIAS, SIM_10D2_ON=0 (sem o ciborgue), SIM_10D2_PRESO=1 (so emperra livre).
"""
import copy
import json
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10d1_sim as d1  # noqa: E402  (a pilha inteira + o urso)

cs, b10, a9, f8 = d1.cs, d1.b10, d1.a9, d1.f8
f5, b1, b2, b9, c1, c2 = d1.f5, d1.b1, d1.b2, d1.b9, d1.c1, d1.c2
P = d1.P
med, pct, mm = d1.med, d1.pct, d1.mm
RAIZ, ARTES, NOME = d1.RAIZ, d1.ARTES, d1.NOME
URSO_ID = d1.URSO_ID

# =================================================================== dados (PROVISORIOS ate o Programador gravar em league_secret.json)
PADRAO_CIB = {
    "id": "opp_sec_ciborgue", "location": "temple", "league": "secret", "profile": "EQUILIBRADO", "style": "cyborg",
    "strength": 1.2e13, "agility": 4.0e12, "endurance": 1.3e13,
    "prize_money": 1000000, "prize_fame": 1500, "prep_days": 8, "belt": False,
    "passive": {
        "id": "adv_ciborgue",
        "locks": {"submission": {"sub_base": 0.5, "sub_cap": 0.5}, "counter_punch": {"ko_per_charge": 0.5, "ko_cap": 0.5}},
        "bear": {"heavy": "jam", "order": ["paw", "scratch", "scratch"], "stand_s": 0.0, "on4_s": 1.0, "recover_s": 1.4,
                 "scratch_gap_s": 1.0, "paw_mult": 0.0, "paw_crit": False, "paw_dodge_add": 0.0, "scratch_mult": 0.6,
                 "open_s": 1.0, "open_mult": 2.0, "jam_free_only": False,
                 "quiet": {"fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 0.7, "after_s": 1.2, "fill": "scratch"}},
    },
    "challenge": {"type": "ko_open", "text": "secret_cib_ch"},
}


def carregar():
    o = None
    p = os.path.join(RAIZ, "data", "league_secret.json")
    if os.path.exists(p):
        with open(p, encoding="utf-8") as fh:
            L = json.load(fh)
        o = next((copy.deepcopy(x) for x in L.get("opponents", []) if x.get("id") == PADRAO_CIB["id"]), None)
    if o is None:
        o = copy.deepcopy(PADRAO_CIB)
    if os.environ.get("SIM_10D2_ADV"):
        o["strength"], o["agility"], o["endurance"] = (float(x) for x in os.environ["SIM_10D2_ADV"].split(","))
    if os.environ.get("SIM_10D2_DIAS"):
        o["prep_days"] = int(os.environ["SIM_10D2_DIAS"])
    rot = o["passive"]["bear"]
    rot.pop("_doc", None)
    if os.environ.get("SIM_10D2_ROT"):
        for item in os.environ["SIM_10D2_ROT"].split(";"):
            k, v = item.split("=")
            rot[k] = float(v)
    if os.environ.get("SIM_10D2_ORDEM"):
        rot["order"] = os.environ["SIM_10D2_ORDEM"].split(",")
    if os.environ.get("SIM_10D2_PRESO") == "1":
        rot["jam_free_only"] = True
    if os.environ.get("SIM_10D2_LOCK"):
        for item in os.environ["SIM_10D2_LOCK"].split(";"):
            k, v = item.split("=")
            tp, campo = k.split(".")
            o["passive"].setdefault("locks", {}).setdefault(tp, {})[campo] = float(v)
    for k in ("strength", "agility", "endurance"):
        o[k] = float(o[k])
    return o


CIB = carregar()
CIB_ID = CIB["id"]
ON2 = d1.ON and os.environ.get("SIM_10D2_ON", "1") == "1"


def adv_cib():
    return (CIB["strength"], CIB["agility"], CIB["endurance"])


f8.PAS[adv_cib()] = CIB["passive"]


# =================================================================== 1. o modo EMPERRA do roteiro
class Roteiro(d1.Urso):
    """O roteiro da 10d1 + o modo 'jam' (ciborgue). Sem 'heavy': 'jam' e exatamente o Urso."""

    def __init__(self, B, c, chao_em=None):
        super().__init__(B, c, chao_em)
        self.jam = B.get("heavy") == "jam"
        if self.jam:
            self.primeiro = False          # sem subida: o 1o ataque e o 1o da ordem
        self.jam_lost = 0                  # emperra que nao saiu (so com jam_free_only)
        self.jan_hit = set()               # indices das janelas em que pelo menos 1 golpe seu entrou

    def _na_faixa(self, t):
        return any(a + 1e-9 < t < b - 1e-9 for (a, b) in self.zonas)

    def ataque(self, t, prox, base, livre, desde):
        if not self.jam:
            return super().ataque(t, prox, base, livre, desde)
        B = self.B
        f = (prox[1] - t) / base
        tipo = self.order[self.k % len(self.order)]
        cur = "scratch"
        avanca = True
        if tipo == "paw":
            if self._na_faixa(t):
                avanca = False                     # o emperra cairia no letreiro do round: mais um tique, emperra no proximo
                self.extras += 1
            elif livre or not B.get("jam_free_only", False):
                cur = "jam"
            else:
                self.jam_lost += 1
        if avanca:
            self.k += 1
        nxt = self.order[self.k % len(self.order)]
        if cur == "jam":
            g = B["recover_s"]
        elif nxt == "paw":
            g = B["on4_s"]
        else:
            g = B["scratch_gap_s"]
        prox[1] = t + g * f
        self.cur = cur
        self.log.append((t, cur))
        if cur == "jam":
            self.paws.append(t)                    # a janela abre AGORA
            return True                            # nao e golpe: nenhum sorteio
        return False

    def acerto(self, quem, t):
        super().acerto(quem, t)
        if self.jam and quem == 0 and self.postura == "open":
            self.jan_hit.add(len(self.paws) - 1)       # esta janela levou pelo menos 1 golpe seu

    def em_pe(self, t, prox, desde):
        if self.jam:
            return False
        return super().em_pe(t, prox, desde)


d1.Urso = Roteiro          # _urso_novo (d1) cria o roteiro por este nome
d1.__dict__["Urso"] = Roteiro


DESAFIO = os.environ.get("SIM_10D2_DESAFIO", "ko_open")


def desafio_ok(r, U):
    """Desafio raro. all_windows (proposta): vencer com pelo menos 1 golpe seu em TODAS as janelas (nenhum emperra desperdicado; uma
    janela cortada pelo fim da luta nao conta). ko_open (medido e descartado): golpe final dentro da janela."""
    if not (r["win"] and U is not None and U.paws):
        return False
    if DESAFIO == "ko_open":
        if not r["ko"]:
            return False
        t = r["t_ko"]
        return any(p + 1e-9 < t <= p + U.B["open_s"] + 1e-9 for p in U.paws)
    if DESAFIO.startswith("before"):               # before3 = vencer antes do fim, antes do 3o emperra
        n = int(DESAFIO[6:])
        return bool(r["ko"]) and len([p for p in U.paws if p < r["t_ko"] - 1e-9]) < n
    fim = r["t_ko"] if r["ko"] and r["t_ko"] is not None else r["t"]
    return all(i in U.jan_hit for i, p in enumerate(U.paws) if p + U.B["open_s"] <= fim + 1e-9)


# =================================================================== 2. o ciborgue na escada, depois do urso
_init_d1 = f8._init8


def _init10d2(quieto=True):
    _init_d1(quieto)
    R = f5.DADOS[0]
    R.opp = [o for o in R.opp if o["id"] != CIB_ID]
    if not ON2:
        return
    R.opp = R.opp + [dict(CIB, location="gym", league="secret")]
    f5.CAL["prep"][CIB_ID] = int(CIB["prep_days"])


f8._init8 = _init10d2
_tl_d1 = P.r2.Carreira2a.talvez_lutar


def _talvez10d2(self):
    v0 = self.vitorias
    n0 = len(self.lutas)
    if not hasattr(self, "cib10"):
        self.cib10 = []
    _tl_d1(self)
    if not ON2:
        return
    tp = getattr(self, "tp10", None)
    for l in self.lutas[n0:]:
        if l["opp"] == CIB_ID:
            plan_b = bool(a9.B["pas"] is not None and a9.escolhe_b(self.R, tuple(l["attr"]), adv_cib(), l["tat"]))
            self.cib10.append({"win": bool(l["win"]), "p": l["p"], "attr": list(l["attr"]), "tat": l["tat"], "tela": l["tela"],
                               "dt": self.t - (tp["t0"] if tp else self.t), "b": plan_b,
                               "dt_urso": self.t - (tp["t0"] + tp["win_dt"]) if tp and "win_dt" in tp else None})
    if self.fim and self.fim[0] == "passou" and self.fim[2] == CIB_ID:
        self.cib10.append({"win": None, "passou": True, "attr": list(self.fim[3]), "dt": self.t - (tp["t0"] if tp else self.t)})
    if self.vitorias > v0 and v0 < len(self.R.opp) and self.R.opp[v0]["id"] == CIB_ID and tp is not None:
        tp["cib_dt"] = self.t - tp["t0"]


P.r2.Carreira2a.talvez_lutar = _talvez10d2
_rodar_d1 = P.r2.Carreira2a.rodar


def _rodar10d2(self):
    if getattr(self, "_r10d2", False):
        return _rodar_d1(self)
    self._r10d2 = True
    self.cib10 = []
    n = len(d1._T["camp"])
    r = _rodar_d1(self)
    if len(d1._T["camp"]) > n and "t0" in d1._T["camp"][-1]:
        tp = getattr(self, "tp10", None) or {}
        d1._T["camp"][-1]["cib"] = list(self.cib10)
        d1._T["camp"][-1]["cib_dt"] = tp.get("cib_dt")
    return r


P.r2.Carreira2a.rodar = _rodar10d2


def seq(args):
    d1._zerar10d()
    recs, cs_, lc, tl, est, camp, compras = c2.seq(args)
    return [{"k": r["k"], "fim": r["fim"], "t": r["t"], "t_ini": r.get("t_ini", 0.0), "t_fim": r.get("t_fim", 0.0),
             "legado": r.get("legado", 0), "vit": {o: r["vit_t"][o] for o in ("opp_mun_champ", URSO_ID, CIB_ID) if o in r["vit_t"]}}
            for r in recs], list(d1._T["camp"])


def rodar_linha(arte, k, cps, n, K):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=d1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


OUT = os.environ.get("SIM_10D2_OUT", os.path.join(os.environ.get("TEMP", "."), "fase10d2_corridas"))


def sec_carreira():
    n = int(os.environ.get("SIM_N10D", "8"))
    K = int(os.environ.get("SIM_K10D", "16"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        for cps in b1._cps_l():
            res = rodar_linha(a, k, cps, n, K)
            nome = os.path.join(OUT, "%s@%d@%d.json" % (a, k, cps))
            with open(nome, "w", encoding="utf-8") as fh:
                json.dump(res, fh)
            print("gravado %s" % nome, flush=True)


def carregar_corridas():
    out = {}
    if not os.path.isdir(OUT):
        return out
    for f in sorted(os.listdir(OUT)):
        if f.endswith(".json"):
            a, k, cps = f[:-5].split("@")
            with open(os.path.join(OUT, f), encoding="utf-8") as fh:
                out[(a, int(k), int(cps))] = json.load(fh)
    return out


def sec_ritmo():
    C = carregar_corridas()
    print("\n## Ritmo do ciborgue (corridas em %s). Ciborgue F/A/R %.3g/%.3g/%.3g, prep %d dias" % (
        OUT, CIB["strength"], CIB["agility"], CIB["endurance"], CIB["prep_days"]))
    print("| combinacao | cps | jogadores | 1a chegada (med) | urso: campanhas ate vencer (med; max) | ciborgue: campanhas da 1a chegada ate vencer "
          "(med; p90; max; nunca) | visitas ao ciborgue ate vencer (med; max) | previa na 1a luta (med; p25) | vitoria real | passou "
          "| tempo total ate o ciborgue (med) | min do urso ao ciborgue (med) | min no templo na campanha (med; max) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    vets, tempos = {}, {}
    for (a, k, cps), res in sorted(C.items()):
        chg, dku, dk, nunca, vis, p1, wins, lutas, pas, tt, dtu, dur = [], [], [], 0, [], [], 0, 0, 0, [], [], []
        attrs = []
        for recs, camp in res:
            st = sorted([c for c in camp if "t0" in c], key=lambda x: x["k"])
            if not st:
                continue
            k0 = st[0]["k"]
            chg.append(k0)
            ku = next((c["k"] for c in st if any(u.get("win") for u in c["urso"])), None)
            dku.append(99 if ku is None else ku - k0)
            kw = next((c["k"] for c in st if any(u.get("win") for u in c.get("cib", []))), None)
            if kw is None:
                nunca += 1
                dk.append(99)
            else:
                dk.append(kw - k0)
                r = next(x for x in recs if x["k"] == kw)
                if CIB_ID in r["vit"]:
                    tt.append(r["t_ini"] + r["vit"][CIB_ID])
            first = True
            nv = 0
            for c in st:
                dur.append(c["dur"] / 60)
                cl = c.get("cib", [])
                if cl:
                    nv += 1
                for u in cl:
                    if u.get("passou"):
                        pas += 1
                        continue
                    lutas += 1
                    wins += 1 if u["win"] else 0
                    attrs.append(u["attr"])
                    if u.get("dt_urso") is not None:
                        dtu.append(u["dt_urso"] / 60)
                    if first:
                        p1.append(u["p"])
                        first = False
                if any(u.get("win") for u in cl) and nv > 0:
                    vis.append(nv)
                    nv = -10 ** 6
        vets["%s|%d" % (a, k)] = d1._vet_med(attrs) + [len(attrs)] if attrs else None
        if cps == 4:
            tempos[(a, k)] = med(tt) if tt else None
        print("| %s | %d/s | %d | %.1f | %s; %s | %s; %s; %s; %d | %s; %s | %s; %s | %d de %d (%s) | %d | %s | %s | %s; %s |" % (
            NOME[(a, k)], cps, len(chg), med(chg) if chg else 0, med(dku) if dku else "-", max(dku) if dku else "-",
            med(dk) if dk else "-", pct(dk, 90) if dk else "-", max(dk) if dk else "-", nunca,
            med(vis) if vis else "-", max(vis) if vis else "-",
            "%.0f%%" % (100 * med(p1)) if p1 else "-", "%.0f%%" % (100 * pct(p1, 25)) if p1 else "-",
            wins, lutas, "%.0f%%" % (100 * wins / lutas) if lutas else "-", pas,
            mm(med(tt)) if tt else "-", "%.1f" % med(dtu) if dtu else "-", "%.1f" % med(dur) if dur else "-",
            "%.1f" % max(dur) if dur else "-"), flush=True)
    vv = [x for x in tempos.values() if x]
    if vv:
        print("- tempo total ate a 1a vitoria sobre o ciborgue, 4/s: min %s, max %s -> diferenca %.0f%% (meta <= 28%%)" % (
            mm(min(vv)), mm(max(vv)), 100 * (max(vv) / min(vv) - 1)))
    print("\n## Templo (todas as estadias, urso + ciborgue)")
    print("| combinacao | cps | estadias | maior intervalo sem compra (p90; max) | 1 clique / renda sem a mao no fim (min; med) |")
    print("|---|---|---|---|---|")
    for (a, k, cps), res in sorted(C.items()):
        st = [c for recs, camp in res for c in camp if "t0" in c]
        gp = [c["gap"] for c in st]
        cr = [c["clique"] / c["renda"] for c in st if c["renda"] > 0]
        print("| %s | %d/s | %d | %s; %s | %.0f%%; %.0f%% |" % (NOME[(a, k)], cps, len(st), mm(pct(gp, 90)) if gp else "-",
              mm(max(gp)) if gp else "-", 100 * min(cr) if cr else 0, 100 * med(cr) if cr else 0), flush=True)
    with open(os.path.join(AQUI, "fase10d2_vetores.json"), "w", encoding="utf-8") as fh:
        json.dump(vets, fh, indent=1)
    print("- vetores gravados em tools/sim/fase10d2_vetores.json")


# =================================================================== medidas de luta
def _vetores(nome="fase10d2_vetores.json"):
    p = os.path.join(AQUI, nome)
    if not os.path.exists(p):
        p = os.path.join(AQUI, "fase10d1_vetores.json")
    with open(p, encoding="utf-8") as fh:
        return json.load(fh)


def _luta_um(args):
    a, k, jog, n, arte2, mult = args
    pas_b = (cs.lencol(mult) if arte2 == "gato_preto" else a9.passiva_b(arte2, mult)) if arte2 else None
    R = d1.regras(a, k, pas_b)
    adv = adv_cib()
    out = {}
    for t in R.tac_ids:
        w = sinal = jams = ch = opn = 0
        prim, tela, ko = [], [], 0
        usa_b = bool(pas_b is not None and a9.escolhe_b(R, jog, adv, t))
        for s in range(1, n + 1):
            r = R.lutar(jog, adv, t, 100000 + s)
            U = d1._ULT[0]
            w += 1 if r["win"] else 0
            ko += 1 if r["ko"] else 0
            ch += 1 if desafio_ok(r, U) else 0
            tela.append(R.tela(r))
            if U is not None and U.paws:
                sinal += 1
                prim.append(U.paws[0])
            jams += len(U.paws) if U else 0
            opn += U.open_hits if U and hasattr(U, "open_hits") else 0
        out[t] = {"win": w / n, "sinal": sinal / n, "jams": jams / n, "prim": (min(prim) if prim else -1, med(prim) if prim else -1,
                  max(prim) if prim else -1), "tela": (min(tela), med(tela), max(tela)), "b": usa_b, "ch": ch / n, "ko": ko / n}
    return args[:2] + (arte2, mult), out


def sec_sonda():
    fats = [float(x) for x in os.environ.get("SIM_10D2_FAT", "1,1.5,2").split(",")]
    V = d1._vetores10d()
    print("\n## Sonda: o ciborgue (F/A/R %.3g/%.3g/%.3g) contra o vetor do urso x fator; 200 sementes" % adv_cib())
    tarefas = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), 200, "", 0.6) for (a, k) in d1._combos() for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    print("| combinacao | fator | Agressivo | Defensivo | Contra | melhor - pior | sinal | emperra/luta | 1o emperra (min; med; max) | tela (min; med; max) |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for (args, out), tk in zip(res, tarefas):
        fat = tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0]
        ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
        print("| %s | x%.2f | %.0f%% | %.0f%% | %.0f%% | %.0f | %.0f%% | %.1f | %.1f; %.1f; %.1f | %.1f; %.1f; %.1f |" % (
            NOME[(tk[0], tk[1])], fat, *[100 * x for x in ws], 100 * (max(ws) - min(ws)), 100 * min(out[t]["sinal"] for t in out),
            med([out[t]["jams"] for t in out]), *out["defensive"]["prim"], *out["defensive"]["tela"]), flush=True)


def sec_luta():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10D2_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10D2_N", "300"))
    tarefas = []
    for (a, k) in d1._combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            jog = tuple(x * fat for x in v[:3])
            for arte2 in [""] + [x for x in ARTES if x != a] + ["gato_preto"]:
                tarefas.append((a, k, jog, n, arte2, 0.6))
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    R = {(tk[0], tk[1], round(tk[2][0], 3), tk[4]): out for (key, out), tk in zip(res, tarefas)}
    print("\n## Luta no vetor mediano (%d sementes). Ciborgue %.3g/%.3g/%.3g" % (n, *adv_cib()))
    print("| combinacao | vetor | Agressivo | Defensivo | Contra | melhor - pior | sinal (emperra antes do fim) | emperra/luta | 1o emperra (min; med; max) | K.O. | tela (min; med; max) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for (a, k) in d1._combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            out = R[(a, k, round(v[0] * fat, 3), "")]
            ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
            print("| %s | x%.2f | %.0f%% | %.0f%% | %.0f%% | %.0f | %.0f%% | %.1f | %.1f; %.1f; %.1f | %.0f%% | %.1f; %.1f; %.1f |" % (
                NOME[(a, k)], fat, *[100 * x for x in ws], 100 * (max(ws) - min(ws)), 100 * min(out[t]["sinal"] for t in out),
                med([out[t]["jams"] for t in out]), min(out[t]["prim"][0] for t in out), med([out[t]["prim"][1] for t in out]),
                max(out[t]["prim"][2] for t in out), 100 * med([out[t]["ko"] for t in out]),
                min(out[t]["tela"][0] for t in out), med([out[t]["tela"][1] for t in out]), max(out[t]["tela"][2] for t in out)), flush=True)
    print("\n## As 3 escolhas de 2a arte (plano B x0,6): melhor tatica; quem o robo escolhe")
    print("| combinacao | vetor | sem 2a arte | 2a arte A | 2a arte B | O LENCOL | escolha do robo |")
    print("|---|---|---|---|---|---|---|")
    escolha = {}
    for (a, k) in d1._combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            row, best = [], {}
            for arte2 in [""] + [x for x in ARTES if x != a] + ["gato_preto"]:
                out = R[(a, k, round(v[0] * fat, 3), arte2)]
                bt = max(out, key=lambda t: out[t]["win"])
                row.append("%s %.1f%%%s" % (arte2 or "-", 100 * out[bt]["win"], " (B)" if out[bt]["b"] else ""))
                if arte2:
                    best[arte2] = out[bt]["win"]
            top = max(best.values())
            ganh = [x for x in best if abs(best[x] - top) < 1e-9]
            for x in ganh:
                escolha[x] = escolha.get(x, 0.0) + 1.0 / len(ganh)
            print("| %s | x%.2f | %s | %s | %s | %s | %s |" % (NOME[(a, k)], fat, *row, "/".join(ganh)), flush=True)
    tot = sum(escolha.values())
    print("- fatia de cada 2a arte nas escolhas: %s (meta: nenhuma > 50%%)" % ", ".join(
        "%s %.0f%%" % (x, 100 * v / tot) for x, v in sorted(escolha.items())))


def sec_desafio():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10D2_LFAT", "0.85,1.0,1.15").split(",")]
    n = int(os.environ.get("SIM_10D2_N", "400"))
    tarefas = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, "", 0.6) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k))
               for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    print("\n## Desafio raro (golpe final dentro da janela), %d sementes" % n)
    print("| combinacao | vetor | desafio Agr / Def / Con | vitoria Agr / Def / Con | melhor p/ desafio |")
    print("|---|---|---|---|---|")
    T = ("aggressive", "defensive", "counter")
    for (args, out), tk in zip(res, tarefas):
        fat = tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0]
        print("| %s | x%.2f | %s | %s | %.1f%% |" % (NOME[(tk[0], tk[1])], fat, " / ".join("%.1f%%" % (100 * out[t]["ch"]) for t in T),
              " / ".join("%.0f%%" % (100 * out[t]["win"]) for t in T), 100 * max(out[t]["ch"] for t in T)), flush=True)


def _honesta_um(args):
    a, k, jog, arte2, mult, nh = args
    pas_b = (cs.lencol(mult) if arte2 == "gato_preto" else a9.passiva_b(arte2, mult)) if arte2 else None
    R = d1.regras(a, k, pas_b)
    adv = adv_cib()
    out = []
    for t in R.tac_ids:
        prev = sum(R.lutar(jog, adv, t, s)["win"] for s in range(1, 201)) / 200
        real = sum(R.lutar(jog, adv, t, 500000 + s)["win"] for s in range(nh)) / nh
        out.append((t, prev, real))
    return out


def sec_honesta():
    V = _vetores()
    nh = int(os.environ.get("SIM_10D2_NH", "1000"))
    fats = [float(x) for x in os.environ.get("SIM_10D2_HFAT", "0.7,0.85,1.0,1.15,1.3").split(",")]
    tarefas = []
    for (a, k) in d1._combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            jog = tuple(x * fat for x in v[:3])
            tarefas.append((a, k, jog, "", 0.6, nh))
            tarefas.append((a, k, jog, "gato_preto", 0.6, nh))
    with Pool(f8._proc()) as pool:
        res = pool.map(_honesta_um, tarefas, chunksize=1)
    difs, pior = [], (0.0, "")
    for out, tk in zip(res, tarefas):
        for t, p, r in out:
            d = abs(p - r) * 100
            difs.append(d)
            if d > pior[0]:
                pior = (d, "%s %s x%.2f %s: previa %.1f%%, real %.1f%%" % (NOME[(tk[0], tk[1])], tk[3] or "-",
                        tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0], t, 100 * p, 100 * r))
    print("\n## Previa (200) x real (%d), %d pontos" % (nh, len(difs)))
    print("- media %.1f pontos; p90 %.1f; pior %.1f (%s). Meta: <= 5" % (sum(difs) / len(difs), pct(difs, 90), pior[0], pior[1]))


# =================================================================== exportar (so depois dos numeros fecharem)
def _caso(R, jog, tat, semente, rotulo, life0=1.0):
    adv = adv_cib()
    g = d1.Gravador(semente)
    b10._RNG10[-999] = g
    b10._V10[0] = life0
    R2 = f8._com_adv(R, adv)
    try:
        r = R2._lutar_arte(jog, adv, tat, -999, True) if R2.pas is not None else None
    finally:
        b10._RNG10.pop(-999, None)
        b10._V10[0] = 1.0
    U = d1._ULT[0]
    evs = []
    for e in r["ev"]:
        if e.get("who") == -1:
            evs.append([round(e["t"], 9), -1, "sheet_on", e.get("until", 0.0)])
        else:
            evs.append([e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0), e.get("life_after", 0.0),
                        e.get("finish", "")])
    return {"label": rotulo, "player": list(jog), "opponent": list(adv), "tactic": tat, "passive": copy.deepcopy(R2.pas),
            "bear": copy.deepcopy(CIB["passive"]["bear"]), "life0": life0, "draws": list(g.sorteados), "win": r["win"], "ko": r["ko"],
            "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0, "t_end": r["t"], "pct_player": r["pct"][0], "pct_opponent": r["pct"][1],
            "vmax": list(r["vmax"]), "finish": d1.FIM.get(r["metodo"], r["metodo"]),
            "bear_moves": [[t, cur] for (t, cur) in U.log], "jams": list(U.paws), "challenge": desafio_ok(r, U),
            "counters_dropped": U.pulos, "events": evs}


def sec_exportar():
    V = _vetores()
    casos = []
    rng = random.Random(10042)
    for (a, k) in f8.COMBOS:
        v = V.get("%s|%d" % (a, k))
        for i in range(14):
            R = d1.regras(a, k, None)
            fat = rng.uniform(0.5, 1.6)
            w = [rng.random() + 0.4 for _ in range(3)]
            s = sum(w)
            jog = tuple(v[j] * fat * 3 * w[j] / s for j in range(3))
            casos.append(_caso(R, jog, R.tac_ids[i % 3], 8000 + 31 * i + len(casos), "%s_%d_%d" % (a, k, i)))
    for (a, k) in (("bjj", 1), ("boxing", 2)):
        v = V.get("%s|%d" % (a, k))
        for i in range(8):
            R = d1.regras(a, k, None)
            Rb = copy.copy(R)
            Rb.__dict__.pop("_rb9", None)
            Rb._c8 = {}
            Rb.pas = cs.lencol(0.6)
            Rb.extra = 0.0
            jog = tuple(x * (0.6 + 0.1 * i) for x in v[:3])
            casos.append(_caso(Rb, jog, R.tac_ids[i % 3], 9200 + i, "sheet_%s_%d" % (a, i)))
    exatos = {"bear": CIB["passive"]["bear"], "locks": CIB["passive"].get("locks", {}), "combat": f5.DADOS[0].c, "cases": casos}
    p = os.path.join(RAIZ, "tests", "data", "fase10d2_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(exatos, fh, indent=0)
    print("- %d casos gravados em %s" % (len(casos), p))


def sec_calib():
    """Compacto: so sem 2a arte, as 3 taticas no vetor (fase10d2_vetores.json) x SIM_10D2_LFAT."""
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10D2_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10D2_N", "200"))
    T = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, "", 0.6) for (a, k) in d1._combos() for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, T, chunksize=1)
    print("## calib ciborgue %.3g/%.3g/%.3g" % adv_cib())
    for (key, out), tk in zip(res, T):
        ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
        print("%-20s x%.2f  A/D/C %3.0f %3.0f %3.0f  (d %2.0f)  emperra %.1f  1o %.1f  sinal %.2f  tela %.1f/%.1f/%.1f  ko %.0f%%" % (
            NOME[(tk[0], tk[1])], tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0], *[100 * w for w in ws], 100 * (max(ws) - min(ws)),
            med([out[t]["jams"] for t in out]), med([out[t]["prim"][1] for t in out]), min(out[t]["sinal"] for t in out),
            *out[max(out, key=lambda t: out[t]["win"])]["tela"], 100 * med([out[t]["ko"] for t in out])), flush=True)


def main():
    for s in sys.argv[1:] or ["sonda"]:
        {"sonda": sec_sonda, "carreira": sec_carreira, "ritmo": sec_ritmo, "luta": sec_luta, "honesta": sec_honesta,
         "desafio": sec_desafio, "calib": sec_calib, "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
