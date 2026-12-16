"""Simulacao da Fase 10e1 (Torneio secreto: O MESTRE E A SOMBRA, 'O Vigia'). Design: docs/fases/fase10e1-design.md.
Valores: data/league_secret.json, 3o adversario (opp_sec_mestre). Enquanto o Programador nao grava o 3o no arquivo, vale o PADRAO_MESTRE
daqui (os numeros do design §10.1).

Roda em cima do fase10e_medicao.py (que roda em cima do fase10d2_sim.py: pilha inteira + urso + PRENSA). So ACRESCENTA:
  1. o modo ECO do mesmo roteiro (passive.bear com "heavy": "echo"; o formato da 10d1/10d2, outra order, outros numeros):
       - sem SUBIDA: o 1o ataque dele e o 1o da ordem, no horario de sempre;
       - "scratch" = o JAB (dano x scratch_mult, critico e esquiva de sempre). Sem lanterna, sem eco;
       - "paw" = o GOLPE FORTE: a lanterna acende em t - lead_s (so tela), o forte bate em t (dano x paw_mult, critico e esquiva de
         sempre) e o ECO da sombra bate em t + echo_s (FIXO: nao anda com a lentidao da Canela; so o pano pode empurrar). O eco e um golpe
         com sorteios proprios: dano x echo_mult, critico garantido se echo_crit (a Defensiva segura: crit_guard), esquiva sua +
         echo_dodge_add x dodge_mult da sua tatica (teto dodge_cap). O eco SEMPRE sai (forte esquivado ou nao; em pe, no chao, no clinch);
       - JANELA: (eco, eco + open_s]: seus golpes (normais e contragolpes) saem x open_mult. Quem esquiva o eco contragolpeia em
         eco + counter_delay (0,5 s) = dentro da janela;
       - intervalos: depois do eco -> recover_s; proximo e o forte -> on4_s; entre jabs -> scratch_gap_s; x o fator de lentidao do laco;
       - letreiro do round (quiet): a LANTERNA (t - lead_s) nunca acende na faixa (R - text_s, R + sign_s + after_s) nem antes de
         fight_sign_end_s + after_s, e o forte so sai se o eco cabe no tempo (t + echo_s <= time_limit); senao ele da UM JAB a mais
         (a ordem nao anda) e tenta de novo;
       - ele nunca contragolpeia (como o urso e a PRENSA).
  2. o mestre na ESCADA depois da PRENSA (indice 20; 21 = escada completa), data de sempre (prep_days depois da vitoria sobre a PRENSA).
  3. medidas: ritmo (idas e campanhas ate o mestre, pelo mesmo contador da medicao), taticas, sinal, eco, janela, tela, 2a arte
     (incl. O LENCOL), previa x real, desafio raro, motivo da derrota.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10e1_sim.py [secao ...]
Secoes:
  ancora     das corridas C da medicao (SIM_10E_FONTE, padrao %TEMP%/f10e_C): vetor do robo na vitoria sobre a PRENSA + 3 min (6 dias)
             -> tools/sim/fase10e1_ancora.json (o vetor 'no dia' do mestre, para calibrar antes da carreira)
  calib      as 3 taticas contra a ancora (ou fase10e1_vetores.json com SIM_10E1_VET=luta) x SIM_10E1_LFAT (0.85,1.0)
  carreira   10 x SIM_K10D (24) x 6 combinacoes, 4/s, com o mestre: grava em SIM_10E1_OUT
  ritmo      idas / campanhas ate urso, PRENSA e mestre (contador da medicao), lutas, previa, passou; grava fase10e1_vetores.json
  projecao   o orcamento do titulo (10e2) a partir da vitoria sobre o mestre
  luta       vetor mediano da luta x 0,85 / 1,0: taticas, sinal, eco, janela, tela, 2a arte e quem o robo escolhe
  honesta    previa (200) x real (SIM_10E1_NH=1000), vetor x 0,7..1,3, sem e com O LENCOL
  desafio    o raro (no_heavy: vencer sem levar golpe forte, nem dele nem da sombra) no vetor mediano x 0,85 / 1,0 / 1,15
  exportar   tests/data/fase10e1_casos.json (so depois dos numeros fecharem)
Alavancas: SIM_10E1_ADV="F,A,R", SIM_10E1_ROT="campo=v;...", SIM_10E1_LOCK="top_control.td_cap=0.5;...", SIM_10E1_DIAS,
SIM_10E1_ON=0 (sem o mestre), SIM_N10D (10), SIM_K10D (24), SIM_PROC.
"""
import copy
import json
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
os.environ.setdefault("SIM_10E_MESTRE", "0")      # a sonda da medicao fica DESLIGADA: aqui entra o mestre de verdade
import fase10e_medicao as m10  # noqa: E402

d2 = m10.d2
d1, f8, f5, b1, b9, P = m10.d1, m10.f8, m10.f5, m10.b1, m10.b9, m10.P
cs, a9, b10 = d1.cs, d1.a9, d1.b10
med, pct, mm, NOME = m10.med, m10.pct, m10.mm, m10.NOME
RAIZ, ARTES = d1.RAIZ, d1.ARTES
URSO_ID, CIB_ID = m10.URSO_ID, m10.CIB_ID

# =================================================================== dados (PADRAO = design §10.1 ate o Programador gravar)
PADRAO_MESTRE = {
    "id": "opp_sec_mestre", "location": "temple", "league": "secret", "profile": "EQUILIBRADO", "style": "vigia",
    "strength": 1.6e13, "agility": 3.0e12, "endurance": 2.0e13,
    "prize_money": 1250000, "prize_fame": 1800, "prep_days": 6, "belt": False,
    "passive": {
        "id": "adv_mestre",
        "locks": {"top_control": {"td_base": 0.5, "td_cap": 0.5}, "thai_clinch": {"clinch_base": 0.5, "clinch_cap": 0.5}},
        "bear": {"heavy": "echo", "order": ["paw", "scratch"], "stand_s": 0.0,
                 "lead_s": 0.3, "echo_s": 0.5, "on4_s": 1.1, "recover_s": 0.9, "scratch_gap_s": 1.0,
                 "paw_mult": 0.8, "paw_crit": False, "paw_dodge_add": 0.0, "scratch_mult": 0.4,
                 "echo_mult": 1.0, "echo_crit": True, "echo_dodge_add": 0.15,
                 "open_s": 0.5, "open_mult": 2.5, "jam_free_only": False,
                 "quiet": {"fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 1.3, "after_s": 0.2, "fill": "scratch"}},
    },
    "challenge": {"type": "no_heavy", "text": "secret_mestre_ch"},
}


def carregar():
    o = None
    p = os.path.join(RAIZ, "data", "league_secret.json")
    if os.path.exists(p):
        with open(p, encoding="utf-8") as fh:
            L = json.load(fh)
        o = next((copy.deepcopy(x) for x in L.get("opponents", []) if x.get("id") == PADRAO_MESTRE["id"]), None)
    if o is None:
        o = copy.deepcopy(PADRAO_MESTRE)
    if os.environ.get("SIM_10E1_ADV"):
        o["strength"], o["agility"], o["endurance"] = (float(x) for x in os.environ["SIM_10E1_ADV"].split(","))
    if os.environ.get("SIM_10E1_DIAS"):
        o["prep_days"] = int(os.environ["SIM_10E1_DIAS"])
    rot = o["passive"]["bear"]
    rot.pop("_doc", None)
    if os.environ.get("SIM_10E1_ROT"):
        for item in os.environ["SIM_10E1_ROT"].split(";"):
            k, v = item.split("=")
            rot[k] = float(v)
    if os.environ.get("SIM_10E1_ORDEM"):
        rot["order"] = os.environ["SIM_10E1_ORDEM"].split(",")
    if os.environ.get("SIM_10E1_QUIET"):
        for item in os.environ["SIM_10E1_QUIET"].split(";"):
            k, v = item.split("=")
            rot["quiet"][k] = float(v)
    if os.environ.get("SIM_10E1_LOCK"):
        for item in os.environ["SIM_10E1_LOCK"].split(";"):
            k, v = item.split("=")
            tp, campo = k.split(".")
            o["passive"].setdefault("locks", {}).setdefault(tp, {})[campo] = float(v)
    for k in ("strength", "agility", "endurance"):
        o[k] = float(o[k])
    return o


MESTRE = carregar()
MESTRE_ID = MESTRE["id"]
ON3 = d2.ON2 and os.environ.get("SIM_10E1_ON", "1") == "1"


def adv_mestre():
    return (MESTRE["strength"], MESTRE["agility"], MESTRE["endurance"])


f8.PAS[adv_mestre()] = MESTRE["passive"]

# o contador da medicao passa a olhar o mestre de verdade
m10.MESTRE_ID = MESTRE_ID
m10.SEC = (URSO_ID, CIB_ID, MESTRE_ID)


# =================================================================== 1. o modo ECO do roteiro
class Roteiro(d2.Roteiro):
    """O roteiro da 10d1/10d2 + o modo 'echo' (o mestre). Sem 'heavy': 'echo' e exatamente o da 10d2."""

    def __init__(self, B, c, chao_em=None):
        super().__init__(B, c, chao_em)
        self.eco = B.get("heavy") == "echo"
        if self.eco:
            self.primeiro = False          # sem subida
        self.pend = None                   # hora do forte cujo eco ainda vai bater
        self.fortes = []                   # contato de cada forte
        self.lanternas = []                # lanterna acende (forte - lead_s)
        self.echo_hits = 0                 # ecos que acertaram (desafio: vencer com 0)
        self.forte_hits = 0                # fortes que acertaram
        self.echo_dano = 0.0               # dano dos ecos que acertaram (motivo da derrota)
        self.dano_levado = 0.0

    def ataque(self, t, prox, base, livre, desde):
        if not self.eco:
            return super().ataque(t, prox, base, livre, desde)
        B = self.B
        n = len(self.order)
        f = (prox[1] - t) / base
        if self.pend is not None:                      # a sombra repete o forte
            cur = "echo"
            self.pend = None
            self.paws.append(t)                        # a janela abre no eco: (t, t + open_s]
            prox[1] = t + B["recover_s"] * f
        else:
            tipo = self.order[self.k % n]
            cur = "scratch"
            avanca = True
            if tipo == "paw":
                if self._na_faixa(t - B["lead_s"]) or t + B["echo_s"] > self.c["time_limit"] + 1e-9:
                    avanca = False                     # a lanterna acenderia no letreiro do round (ou o eco nao caberia no tempo):
                    self.extras += 1                   # mais um jab
                else:
                    cur = "paw"
            if avanca:
                self.k += 1
            if cur == "paw":
                self.pend = t
                self.fortes.append(t)
                self.lanternas.append(t - B["lead_s"])
                prox[1] = t + B["echo_s"]              # FIXO: a sombra repete sempre 0,5 s depois
            else:
                nxt = self.order[self.k % n]
                prox[1] = t + (B["on4_s"] if nxt == "paw" else B["scratch_gap_s"]) * f
        self.cur = cur
        self.log.append((t, cur))
        return False

    def em_pe(self, t, prox, desde):
        if self.eco:
            return False
        return super().em_pe(t, prox, desde)

    def numeros(self, quem, t, dano, crit, esq, tac, prox, livre, desde):
        if not self.eco:
            return super().numeros(quem, t, dano, crit, esq, tac, prox, livre, desde)
        B = self.B
        if quem == 1:
            self.postura = ""
            if self.cur == "echo":
                return (dano * B["echo_mult"], 1.0 if B.get("echo_crit", False) else crit,
                        min(B.get("echo_dodge_cap", self.c["dodge_cap"]), esq + B["echo_dodge_add"] * tac[0]["dodge_mult"]))
            if self.cur == "paw":
                return dano * B["paw_mult"], crit, esq
            return dano * B["scratch_mult"], crit, esq
        if self.paws and t > self.paws[-1] + 1e-9 and t <= self.paws[-1] + B["open_s"] + 1e-9:
            self.postura, m = "open", B["open_mult"]
        else:
            self.postura, m = ("guard" if livre else "held"), 1.0
        self.plog.append((t, self.postura))
        return dano * m, crit, esq

    def acerto(self, quem, t):
        super().acerto(quem, t)
        if self.eco:
            if quem == 1 and self.cur == "echo":
                self.echo_hits += 1
            if quem == 1 and self.cur == "paw":
                self.forte_hits += 1
            if quem == 0 and self.postura == "open":
                self.jan_hit.add(len(self.paws) - 1)


d1.Urso = Roteiro
d1.__dict__["Urso"] = Roteiro


DESAFIO = os.environ.get("SIM_10E1_DESAFIO", "no_heavy")


def desafio_ok(r, U):
    """Desafio raro (design §5). no_heavy (o escolhido): venceu, houve pelo menos 1 eco e NENHUM golpe forte acertou, nem o dele nem o
    da sombra (esquivado nao conta; defendido na guarda conta; o jab pode). Medidos e descartados: no_echo (so o eco), no_echo2 (so o
    eco, com >= 2 ecos), ko_open (golpe final na janela)."""
    if not (r["win"] and U is not None and U.paws):
        return False
    if DESAFIO == "no_echo":
        return U.echo_hits == 0
    if DESAFIO == "no_echo2":
        return U.echo_hits == 0 and len(U.paws) >= 2
    if DESAFIO == "no_heavy":
        return U.echo_hits == 0 and U.forte_hits == 0
    if DESAFIO == "ko_open":
        return bool(r["ko"]) and any(p + 1e-9 < r["t_ko"] <= p + U.B["open_s"] + 1e-9 for p in U.paws)
    return False


def motivo(r, U, travado_sem_b):
    """Motivo da derrota (design §4), o 1o que valer: lock, window, echo, shadow."""
    if r["win"]:
        return ""
    if travado_sem_b:
        return "lock"
    if U.paws and not U.jan_hit:
        return "window"                                # houve eco e nenhum golpe seu caiu numa janela (open_hits == 0)
    ec = set(round(p, 6) for p in U.paws)
    de = dt = 0.0
    for e in r["ev"]:
        if e.get("who") == 1 and e.get("type") in ("hit", "crit") and not e.get("counter"):
            dt += e.get("damage", 0.0)
            if round(e["t"], 6) in ec:
                de += e.get("damage", 0.0)
    if dt > 0 and de >= 0.5 * dt:
        return "echo"
    return "shadow"


# =================================================================== 2. o mestre na escada, depois da PRENSA
_init_m10 = f8._init8


def _init10e1(quieto=True):
    _init_m10(quieto)
    R = f5.DADOS[0]
    R.opp = [o for o in R.opp if o["id"] != MESTRE_ID]
    if not ON3:
        return
    R.opp = R.opp + [dict(MESTRE, location="gym", league="secret")]
    f5.CAL["prep"][MESTRE_ID] = int(MESTRE["prep_days"])


f8._init8 = _init10e1

OUT = os.environ.get("SIM_10E1_OUT", os.path.join(os.environ.get("TEMP", "."), "fase10e1_corridas"))
m10.OUT = OUT


def _rodar_linha(arte, k, n, K, s0):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(4, s0 + s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=d1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(m10.seq, tarefas, chunksize=1)


def sec_carreira():
    """SIM_10E1_S0 = 1o jogador (padrao 0). Para juntar 2 corridas: secao 'juntar' com SIM_10E1_JUNTA="pastaA;pastaB"."""
    n = int(os.environ.get("SIM_N10D", "10"))
    K = int(os.environ.get("SIM_K10D", "24"))
    s0 = int(os.environ.get("SIM_10E1_S0", "0"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        res = _rodar_linha(a, k, n, K, s0)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s" % nome, flush=True)


def sec_ritmo():
    m10.sec_ritmo()
    C = m10.carregar()
    print("\n## Mestre: 1a luta e estadia (todas as idas)")
    print("| combinacao | minutos da PRENSA ao mestre (med; max) | min no templo na ida da vitoria (med; max) | previa na 1a luta (med; p25) | "
          "idas do mestre = idas da PRENSA | 'nunca' mestre / 'nunca' PRENSA |")
    print("|---|---|---|---|---|---|")
    vets = {}
    for (a, k), res in sorted(C.items()):
        dpm, est, p1, iguais, tot, nm, npr, attrs = [], [], [], 0, 0, 0, 0, []
        for _, _, inf in res:
            j = m10._por_jogador(inf)
            if not j["k0"]:
                continue
            tot += 1
            nm += j["mestre"] is None
            npr += j["prensa"] is None
            iguais += j["idas_mestre"] is not None and j["idas_mestre"] == j["idas_prensa"]
            first = True
            for c in sorted(inf, key=lambda x: x["k"]):
                wp = next((s for s in c["sec"] if s["opp"] == CIB_ID and s["win"]), None)
                for s in c["sec"]:
                    if s["opp"] != MESTRE_ID:
                        continue
                    attrs.append(s["attr"])
                    if first:
                        p1.append(s["p"])
                        first = False
                    if s["win"]:
                        est.append(s["dt"] / 60)
                        if wp:
                            dpm.append((s["dt"] - wp["dt"]) / 60)
        vets["%s|%d" % (a, k)] = d1._vet_med(attrs) + [len(attrs)] if attrs else None
        print("| %s | %s; %s | %s; %s | %s; %s | %d de %d | %d / %d |" % (
            NOME[(a, k)], m10._n(med(dpm)) if dpm else "-", m10._n(max(dpm)) if dpm else "-", m10._n(med(est)) if est else "-",
            m10._n(max(est)) if est else "-", "%.0f%%" % (100 * med(p1)) if p1 else "-", "%.0f%%" % (100 * pct(p1, 25)) if p1 else "-",
            iguais, tot - nm, nm, npr), flush=True)
    with open(os.path.join(AQUI, "fase10e1_vetores.json"), "w", encoding="utf-8") as fh:
        json.dump(vets, fh, indent=1)
    print("- vetores gravados em tools/sim/fase10e1_vetores.json")
    # templo: tempo morto e clique (as mesmas medidas da 10d2, sobre a estadia inteira)
    print("\n## Templo (estadias com o mestre)")
    print("| combinacao | estadias | maior intervalo sem compra (p90; max) | 1 clique / renda sem a mao (min; med) | estadia em min (med; max) |")
    print("|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        st = [c for recs, camp, inf in res for c in camp if "t0" in c]
        gp = [c["gap"] for c in st if "gap" in c]
        cr = [c["clique"] / c["renda"] for c in st if c.get("renda", 0) > 0]
        du = [c["dur"] / 60 for c in st if "dur" in c]
        print("| %s | %d | %s; %s | %.0f%%; %.0f%% | %s; %s |" % (
            NOME[(a, k)], len(st), mm(pct(gp, .9)) if gp else "-", mm(max(gp)) if gp else "-", 100 * min(cr) if cr else 0,
            100 * med(cr) if cr else 0, m10._n(med(du)) if du else "-", m10._n(max(du)) if du else "-"), flush=True)


def sec_projecao():
    """Orcamento do titulo (10e2): o dono do torneio cai na mesma ida da 1a vitoria sobre o mestre (j = 0) ou j idas uteis depois
    (ida util = templo com o mestre vencido)."""
    C = m10.carregar()
    print("\n## Projecao 10e2: topo j idas uteis depois do 1o mestre. Celula: idas med; p90; nunca / campanhas med; p90")
    print("| combinacao | j = 0 | j = 1 |")
    print("|---|---|---|")
    for (a, k), res in sorted(C.items()):
        cels = []
        for j in (0, 1):
            iv, cv, nn = [], [], 0
            for _, _, inf in res:
                jj = m10._por_jogador(inf)
                if not jj["k0"]:
                    continue
                uteis = [c["k"] for c in jj["info"] if c["templo"] and any(s["opp"] == MESTRE_ID and s["win"] for s in c["sec"])]
                if len(uteis) <= j:
                    nn += 1
                    iv.append(99)
                    cv.append(99)
                    continue
                kt = uteis[j]
                iv.append(len([x for x in jj["templos"] if x <= kt]))
                cv.append(kt - jj["k0"] + 1)
            cels.append(("%s; %s; %d / %s; %s" % (m10._n(med(iv)), m10._n(pct(iv, .9)), nn, m10._n(med(cv)), m10._n(pct(cv, .9))))
                        .replace("99", "nunca"))
        print("| %s | %s | %s |" % (NOME[(a, k)], *cels))


# =================================================================== ancora (antes da carreira)
def sec_ancora():
    fonte = os.environ.get("SIM_10E_FONTE", os.path.join(os.environ.get("TEMP", "."), "f10e_C"))
    dias = float(os.environ.get("SIM_10E1_ANC_S", "180"))
    out = {}
    print("\n## Ancora: vetor na 1a vitoria sobre a PRENSA + %.0f s (fonte %s)" % (dias, fonte))
    for f in sorted(os.listdir(fonte)):
        if not f.endswith(".json"):
            continue
        a, k = f[:-5].split("@")
        with open(os.path.join(fonte, f), encoding="utf-8") as fh:
            res = json.load(fh)
        vs = []
        for _, _, inf in res:
            for c in sorted(inf, key=lambda x: x["k"]):
                w = next((s for s in c["sec"] if s["opp"] == CIB_ID and s["win"]), None)
                if not w:
                    continue
                am = [q for q in c["am"] if q[0] >= w["dt"] + dias - 1e-6]
                if am:
                    vs.append(am[0][1:4])
                break
        out["%s|%s" % (a, k)] = d1._vet_med(vs) + [len(vs)] if vs else None
        print("- %s: %s (%d)" % (NOME[(a, int(k))], ", ".join("%.3g" % x for x in out["%s|%s" % (a, k)][:3]), len(vs)))
    with open(os.path.join(AQUI, "fase10e1_ancora.json"), "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=1)


# =================================================================== medidas de luta
def _vetores():
    nome = "fase10e1_vetores.json" if os.environ.get("SIM_10E1_VET", "luta") == "luta" else "fase10e1_ancora.json"
    p = os.path.join(AQUI, nome)
    if not os.path.exists(p):
        p = os.path.join(AQUI, "fase10e1_ancora.json")
    with open(p, encoding="utf-8") as fh:
        return json.load(fh)


def _luta_um(args):
    a, k, jog, n, arte2, mult = args
    pas_b = (cs.lencol(mult) if arte2 == "gato_preto" else a9.passiva_b(arte2, mult)) if arte2 else None
    R = d1.regras(a, k, pas_b)
    adv = adv_mestre()
    trav = {"bjj": {2: "top_control"}, "muay_thai": {2: "thai_clinch"}}.get(a, {}).get(k)
    out = {}
    for t in R.tac_ids:
        w = sinal = ecos = fortes = ch = ko = jan = jan_hit = 0
        prim, tela, lead_min, mot = [], [], 9.0, {}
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
            if U is not None and U.lanternas:
                prim.append(U.lanternas[0])
            ecos += len(U.paws) if U else 0
            fortes += len(U.fortes) if U else 0
            for i, e in enumerate(U.paws if U else []):
                lead_min = min(lead_min, e - U.lanternas[i])
            fim = r["t_ko"] if r["ko"] and r["t_ko"] is not None else r["t"]
            cheias = [i for i, p in enumerate(U.paws) if p + U.B["open_s"] <= fim + 1e-9] if U else []
            jan += len(cheias)
            jan_hit += len([i for i in cheias if i in U.jan_hit])
            if not r["win"]:
                r = R.lutar(jog, adv, t, 100000 + s, True)       # a mesma luta com os eventos (dano por golpe)
                U = d1._ULT[0]
                mm_ = motivo(r, U, bool(trav) and not usa_b)
                mot[mm_] = mot.get(mm_, 0) + 1
        out[t] = {"win": w / n, "sinal": sinal / n, "ecos": ecos / n, "fortes": fortes / n,
                  "prim": (min(prim) if prim else -1, med(prim) if prim else -1, max(prim) if prim else -1),
                  "tela": (min(tela), med(tela), max(tela)), "b": usa_b, "ch": ch / n, "ko": ko / n, "lead_min": lead_min,
                  "jan_hit": jan_hit / jan if jan else 0.0, "mot": mot}
    return args[:2] + (arte2, mult), out


def sec_calib():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10E1_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10E1_N", "200"))
    T = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, "", 0.6) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k))
         for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, T, chunksize=1)
    print("## calib mestre %.3g/%.3g/%.3g  rot %s" % (*adv_mestre(), os.environ.get("SIM_10E1_ROT", "-")))
    for (key, out), tk in zip(res, T):
        ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
        bt = max(out, key=lambda t: out[t]["win"])
        print("%-20s x%.2f  A/D/C %3.0f %3.0f %3.0f  (d %2.0f)  fortes %.1f ecos %.1f  1a lanterna %.1f  sinal %.2f  lead %.2f  jan %.0f%%  "
              "tela %.1f/%.1f/%.1f  ko %.0f%%  ch %.0f%%" % (
                  NOME[(tk[0], tk[1])], tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0], *[100 * w for w in ws], 100 * (max(ws) - min(ws)),
                  med([out[t]["fortes"] for t in out]), med([out[t]["ecos"] for t in out]), med([out[t]["prim"][1] for t in out]),
                  min(out[t]["sinal"] for t in out), min(out[t]["lead_min"] for t in out), 100 * out[bt]["jan_hit"],
                  *out[bt]["tela"], 100 * out[bt]["ko"], 100 * max(out[t]["ch"] for t in out)), flush=True)


def sec_luta():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10E1_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10E1_N", "300"))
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
    print("\n## Luta no vetor mediano (%d sementes). Mestre %.3g/%.3g/%.3g" % (n, *adv_mestre()))
    print("| combinacao | vetor | Agressivo | Defensivo | Contra | melhor - pior | sinal (eco antes do fim) | fortes / ecos por luta | "
          "1a lanterna (min; med; max) | lanterna -> eco (min) | janelas com golpe seu (melhor tatica) | K.O. | tela (min; med; max) | "
          "motivo da derrota (melhor tatica) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    for (a, k) in d1._combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            out = R[(a, k, round(v[0] * fat, 3), "")]
            ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
            bt = max(out, key=lambda t: out[t]["win"])
            mo = out[bt]["mot"]
            tm = sum(mo.values()) or 1
            print("| %s | x%.2f | %.0f%% | %.0f%% | %.0f%% | %.0f | %.0f%% | %.1f / %.1f | %.1f; %.1f; %.1f | %.2f | %.0f%% | %.0f%% | "
                  "%.1f; %.1f; %.1f | %s |" % (
                      NOME[(a, k)], fat, *[100 * x for x in ws], 100 * (max(ws) - min(ws)), 100 * min(out[t]["sinal"] for t in out),
                      med([out[t]["fortes"] for t in out]), med([out[t]["ecos"] for t in out]),
                      min(out[t]["prim"][0] for t in out), med([out[t]["prim"][1] for t in out]), max(out[t]["prim"][2] for t in out),
                      min(out[t]["lead_min"] for t in out), 100 * out[bt]["jan_hit"], 100 * out[bt]["ko"],
                      min(out[t]["tela"][0] for t in out), med([out[t]["tela"][1] for t in out]), max(out[t]["tela"][2] for t in out),
                      ", ".join("%s %.0f%%" % (x, 100 * y / tm) for x, y in sorted(mo.items(), key=lambda z: -z[1])) or "-"), flush=True)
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
    fats = [float(x) for x in os.environ.get("SIM_10E1_LFAT", "0.85,1.0,1.15").split(",")]
    n = int(os.environ.get("SIM_10E1_N", "400"))
    tarefas = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, "", 0.6) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k))
               for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    print("\n## Desafio raro (%s), %d sementes" % (DESAFIO, n))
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
    adv = adv_mestre()
    out = []
    for t in R.tac_ids:
        prev = sum(R.lutar(jog, adv, t, s)["win"] for s in range(1, 201)) / 200
        real = sum(R.lutar(jog, adv, t, 500000 + s)["win"] for s in range(nh)) / nh
        out.append((t, prev, real))
    return out


def sec_honesta():
    V = _vetores()
    nh = int(os.environ.get("SIM_10E1_NH", "1000"))
    fats = [float(x) for x in os.environ.get("SIM_10E1_HFAT", "0.7,0.85,1.0,1.15,1.3").split(",")]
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
    print("- media %.1f pontos; p90 %.1f; pior %.1f (%s). Meta: <= 5" % (sum(difs) / len(difs), pct(difs, .9), pior[0], pior[1]))


# =================================================================== exportar (so depois dos numeros fecharem)
def _caso(R, jog, tat, semente, rotulo, life0=1.0, travado_sem_b=False):
    adv = adv_mestre()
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
            "bear": copy.deepcopy(MESTRE["passive"]["bear"]), "life0": life0, "draws": list(g.sorteados), "win": r["win"], "ko": r["ko"],
            "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0, "t_end": r["t"], "pct_player": r["pct"][0], "pct_opponent": r["pct"][1],
            "vmax": list(r["vmax"]), "finish": d1.FIM.get(r["metodo"], r["metodo"]),
            "bear_moves": [[t, cur] for (t, cur) in U.log], "lanterns": list(U.lanternas), "heavies": list(U.fortes),
            "echoes": list(U.paws), "echo_hits": U.echo_hits, "windows_hit": sorted(U.jan_hit),
            "challenge": desafio_ok(r, U), "defeat_reason": motivo(r, U, travado_sem_b), "counters_dropped": U.pulos, "events": evs}


def sec_exportar():
    V = _vetores()
    casos = []
    rng = random.Random(10051)
    for (a, k) in f8.COMBOS:
        v = V.get("%s|%d" % (a, k))
        trav = (a, k) in (("bjj", 2), ("muay_thai", 2))
        for i in range(14):
            R = d1.regras(a, k, None)
            fat = rng.uniform(0.5, 1.6)
            w = [rng.random() + 0.4 for _ in range(3)]
            s = sum(w)
            jog = tuple(v[j] * fat * 3 * w[j] / s for j in range(3))
            casos.append(_caso(R, jog, R.tac_ids[i % 3], 8100 + 31 * i + len(casos), "%s_%d_%d" % (a, k, i), travado_sem_b=trav))
    for (a, k) in (("bjj", 2), ("muay_thai", 2)):
        v = V.get("%s|%d" % (a, k))
        for i in range(8):
            R = d1.regras(a, k, None)
            Rb = copy.copy(R)
            Rb.__dict__.pop("_rb9", None)
            Rb._c8 = {}
            Rb.pas = cs.lencol(0.6)
            Rb.extra = 0.0
            jog = tuple(x * (0.6 + 0.1 * i) for x in v[:3])
            casos.append(_caso(Rb, jog, R.tac_ids[i % 3], 9300 + i, "sheet_%s_%d" % (a, i)))
    exatos = {"bear": MESTRE["passive"]["bear"], "locks": MESTRE["passive"].get("locks", {}), "combat": f5.DADOS[0].c, "cases": casos}
    p = os.path.join(RAIZ, "tests", "data", "fase10e1_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(exatos, fh, indent=0)
    fins = {}
    for c in casos:
        fins[c["finish"]] = fins.get(c["finish"], 0) + 1
    print("- %d casos gravados em %s; vitorias %d; fins %s; com eco %d; desafio %d; lanterna->eco min %.3f" % (
        len(casos), p, sum(c["win"] for c in casos), fins, sum(1 for c in casos if c["echoes"]), sum(c["challenge"] for c in casos),
        min(e - l for c in casos for e, l in zip(c["echoes"], c["lanterns"]))))


def sec_juntar():
    """Junta as corridas das pastas de SIM_10E1_JUNTA ("A;B") em SIM_10E1_OUT."""
    os.makedirs(OUT, exist_ok=True)
    pastas = os.environ["SIM_10E1_JUNTA"].split(";")
    for f in sorted(os.listdir(pastas[0])):
        if not f.endswith(".json"):
            continue
        tudo = []
        for p in pastas:
            with open(os.path.join(p, f), encoding="utf-8") as fh:
                tudo += json.load(fh)
        with open(os.path.join(OUT, f), "w", encoding="utf-8") as fh:
            json.dump(tudo, fh)
        print("- %s: %d jogadores" % (f, len(tudo)))


def main():
    for s in sys.argv[1:] or ["calib"]:
        {"ancora": sec_ancora, "calib": sec_calib, "carreira": sec_carreira, "ritmo": sec_ritmo, "projecao": sec_projecao,
         "luta": sec_luta, "honesta": sec_honesta, "desafio": sec_desafio, "exportar": sec_exportar, "juntar": sec_juntar}[s]()


if __name__ == "__main__":
    main()
