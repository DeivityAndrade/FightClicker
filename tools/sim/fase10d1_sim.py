"""Simulacao da Fase 10d1 (Torneio secreto: o convite e o urso). Design: docs/fases/fase10d1-design.md.
Valores: data/league_secret.json (o urso: atributos, premio, prep_days, travas e o roteiro 'bear').

Roda em cima do fase10c2_sim.py (pilha inteira: O LENCOL + 10c1 + 10b + 10a + 9c2 + 9c1 + 9b + 9a + 8b2 + 8b1 + P1d ...). So ACRESCENTA:
  1. o ROTEIRO DO URSO nos 7 lacos da luta (sem sorteio novo; mesmo remendo por texto que a 8a1/10b usam):
       - ataques normais dele numa ordem fixa (order: paw, scratch, scratch, ...). O 1o ataque sai stand_s mais tarde que o de sempre
         (ele LEVANTA no horario do 1o ataque e a PATADA vem stand_s depois);
       - PATADA (paw): so sai se ele esta LIVRE agora e livre desde stand_s antes (livre = nao esta no chao do Por cima, preso no Clinch,
         coberto pelo pano, nem no chao da Finalizacao depois da queda visual); senao vira arranhao ('lost'). Patada = dano x paw_mult,
         critico garantido (a Defensiva segura: crit_guard), esquiva sua + paw_dodge_add x dodge_mult da sua tatica (teto dodge_cap);
       - ARRANHAO (scratch / lost): dano x scratch_mult, critico e esquiva de sempre;
       - depois da patada: JANELA ABERTA de open_s (t em (T, T + open_s]): seus golpes (normais e contragolpes) saem x open_mult;
       - intervalo ate o proximo: patada -> on4_s + stand_s; arranhao -> recover_s (se o atual foi patada) ou scratch_gap_s; x o fator de
         lentidao que o laco ja aplica (Canela: 1 + slow x marcas). O pano empurra o ataque dele como sempre;
       - ele NUNCA contragolpeia (o contragolpe dele some sem sorteio).
  2. o urso na ESCADA, depois do Bento (no simulador location "gym", como os mundiais na 9b) e a MUDANCA PARA O TEMPLO na hora da vitoria
     sobre o Bento (o mesmo $500.000 e x16 da 9c1; a estadia de 15 min da 9c1 vira: espera a data do urso no templo, luta pela regra do
     calendario de sempre: antes da data so no VERDE, no dia no AMARELO, passa o posto no VERMELHO; venceu = fica ate fechar 15 min no
     templo e passa o posto; perdeu = derrota de liga);
  3. medidas: ritmo do urso (campanhas da 1a chegada ao templo ate a 1a vitoria), vetores da luta, taticas, sinal, prevista x real,
     2a arte (as 3 escolhas, incl. O LENCOL), tempo ate o urso, tempo morto no templo, clique, teto.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10d1_sim.py [secao ...]
Secoes:
  sonda      sem carreira: o urso contra o vetor do Bento (fase9b_vetores.json) x SIM_10D_FAT (padrao 2,4,8): taticas, sinal, tela
  carreira   carreiras de verdade (SIM_N10D jogadores x SIM_K10D campanhas, 6 combinacoes, SIM_CPS): grava em SIM_10D_OUT
  ritmo      com as carreiras: campanhas da 1a chegada ao templo ate a 1a vitoria sobre o urso, previa na hora da luta, tempo ate o urso,
             tempo morto no templo, clique/renda, vetores (grava tools/sim/fase10d1_vetores.json)
  luta       no vetor mediano da luta (fase10d1_vetores.json) x 0,8 / 1,0: as 3 taticas, melhor - pior, sinal (EM PE antes do fim),
             aviso >= 0,8 s em 100% das patadas, patadas por luta, tela, as 3 escolhas de 2a arte (x0,6) e quem o robo escolhe
  honesta    previa (200 sementes) x real (1.000 sementes novas), vetor x 0,7..1,3, as 6 combinacoes, com e sem 2a arte
  teto       o teto da 10c2 (forca, tudo junto + O LENCOL) com o urso como trecho novo (SIM_10C2_TETO=1)
  exportar   tests/data/fase10d1_casos.json (lutas exatas contra o urso nos 7 lacos, com sorteios gravados, + bordas)
Alavancas: SIM_10D_ADV="F,A,R", SIM_10D_BEAR="campo=v;..." (roteiro), SIM_10D_LOCK="fast_hands.ko_cap=0.3;...", SIM_10D_DIAS (prep),
SIM_10D_ON=0 (sem o urso = robo da 10c2), SIM_N10D (8), SIM_K10D (16), SIM_CPS (4), SIM_10D_OUT, SIM_PROC.
"""
import copy
import inspect
import json
import math
import os
import random
import re
import sys
import textwrap
from multiprocessing import Pool

os.environ.setdefault("SIM_CPS", "4")
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10c2_sim as cs  # noqa: E402  (a pilha inteira)

b10, a9, f8 = cs.b10, cs.a9, cs.f8
f3, f7, f7b, f7c = cs.f3, cs.f7, cs.f7b, cs.f7c
b9 = cs.b9
c1 = sys.modules["fase9c1_sim"]
c2 = sys.modules["fase9c2_sim"]
b2, b1, f5, f4 = b9.b2, b9.b1, b9.f5, b9.f4
P = c1.P
med, pct = cs.med, cs.pct
RAIZ = cs.RAIZ
TIPO = cs.TIPO
ARTES = cs.ARTES
TIPO1 = cs.TIPO1
mm = f4.mm

# =================================================================== dados
PADRAO_BEAR = {"order": ["paw", "scratch", "scratch"], "stand_s": 1.0, "on4_s": 0.6, "recover_s": 1.6, "scratch_gap_s": 1.2,
               "paw_mult": 1.5, "paw_crit": True, "paw_dodge_add": 0.15, "scratch_mult": 0.5, "open_s": 1.0, "open_mult": 1.5,
               "on4_guard_mult": 1.0,
               "quiet": {"fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 0.7, "after_s": 1.2, "fill": "scratch"}}


def carregar():
    p = os.path.join(RAIZ, "data", "league_secret.json")
    if not os.path.exists(p):
        return None, None
    with open(p, encoding="utf-8") as fh:
        L = json.load(fh)
    o = copy.deepcopy(L["opponents"][0])
    if os.environ.get("SIM_10D_ADV"):
        o["strength"], o["agility"], o["endurance"] = (float(x) for x in os.environ["SIM_10D_ADV"].split(","))
    if os.environ.get("SIM_10D_DIAS"):
        o["prep_days"] = int(os.environ["SIM_10D_DIAS"])
    pv = o["passive"]
    bear = dict(PADRAO_BEAR)
    bear.update({k: v for k, v in pv.get("bear", {}).items() if k != "_doc"})
    if os.environ.get("SIM_10D_BEAR"):
        for item in os.environ["SIM_10D_BEAR"].split(";"):
            k, v = item.split("=")
            bear[k] = float(v)
    pv["bear"] = bear
    if os.environ.get("SIM_10D_LOCK"):
        for item in os.environ["SIM_10D_LOCK"].split(";"):
            k, v = item.split("=")
            tp, campo = k.split(".")
            pv.setdefault("locks", {}).setdefault(tp, {})[campo] = float(v)
    for k in ("strength", "agility", "endurance"):
        o[k] = float(o[k])
    return L, o


LIGA, URSO = carregar()
URSO_ID = URSO["id"] if URSO else "opp_sec_urso"
ON = URSO is not None and os.environ.get("SIM_10D_ON", "1") == "1"


def desafio_ok(r, U):
    """Desafio raro (D3, design §5.1): venceu, nenhuma patada acertou e terminou com pelo menos challenge.min_life da vida."""
    ch = URSO.get("challenge", {})
    return bool(r["win"] and U is not None and U.paw_hits == 0 and r["pct"][0] >= float(ch.get("min_life", 0.0)) - 1e-9)


def adv_urso():
    return (URSO["strength"], URSO["agility"], URSO["endurance"])


if URSO:
    f8.PAS[adv_urso()] = URSO["passive"]


# =================================================================== 1. o roteiro do urso (estado de uma luta)
class Urso:
    """Estado do roteiro numa luta. Nenhum sorteio. 'log' = [(t, 'paw'|'scratch'|'lost', stand_from)] dos ataques normais dele."""

    def __init__(self, B, c, chao_em=None):
        self.B = B
        self.c = c
        self.order = list(B["order"])
        self.k = 0
        self.primeiro = True
        self.cur = ""
        self.paws = []
        self.log = []
        self.chao_em = chao_em       # Finalizacao: o 1o acerto seu com a pegada >= ground_at_grip leva a luta ao chao (visual 7a1)
        self.chao = False
        self.desde = 0.0             # Por cima: quando ele levantou pela ultima vez
        self.pulos = 0               # contragolpes dele que sumiram
        self.postura = ""            # do golpe do jogador deste evento: open | guard | stand | held
        self.plog = []               # [(t, postura)] de cada ataque do jogador
        self.paw_hits = 0            # patadas que ACERTARAM (desafio raro: vencer com 0)
        self.hits = 0                # golpes dele que acertaram (qualquer um)
        self.lost_vis = 0            # patadas perdidas com ele livre na hora (foi pego durante o aviso e soltou)
        self.zonas = self._zonas(B.get("quiet"), c)
        self.empurros = 0            # subidas empurradas para fora do letreiro do round
        self.extra = False           # o proximo ataque e um arranhao a mais (a subida caia no letreiro)
        self.extras = 0

    @staticmethod
    def _zonas(q, c):
        """Faixas em que uma SUBIDA (inicio do EM PE) nao pode comecar (storyboard 10d1 §3.0): o texto do aviso (text_s) nao pode
        estar na tela quando o letreiro do round entra, e a subida espera after_s depois de o letreiro sair. LUTEM! sai em fight_sign_end_s;
        o letreiro do round k entra em k x round_length e fica sign_s."""
        if not q:
            return []
        z = [(-1e9, q["fight_sign_end_s"] + q["after_s"])]
        rl, lim = c["round_length"], c["time_limit"]
        k = 1
        while k * rl < lim - 1e-9:
            R = k * rl
            z.append((R - q["text_s"], R + q["sign_s"] + q["after_s"]))
            k += 1
        return z

    def _fora_do_letreiro(self, s0):
        s = s0
        for (a, b) in self.zonas:
            if a + 1e-9 < s < b - 1e-9:
                s = b
        if s > s0 + 1e-9:
            self.empurros += 1
        return s

    def ataque(self, t, prox, base, livre, desde):
        B = self.B
        if self.primeiro:
            self.primeiro = False
            prox[1] = self._fora_do_letreiro(t) + B["stand_s"]     # ele levanta agora (ou quando o letreiro deixa); a patada vem stand_s depois
            return True
        f = (prox[1] - t) / base
        tipo = "scratch" if self.extra else self.order[self.k % len(self.order)]
        if tipo == "paw":
            cur = "paw" if (livre and desde <= t - B["stand_s"] + 1e-9) else "lost"
        else:
            cur = "scratch"
        if not self.extra:
            self.k += 1
        self.extra = False
        nxt = self.order[self.k % len(self.order)]
        g_sc = B["recover_s"] if cur == "paw" else B["scratch_gap_s"]
        if nxt == "paw":
            prox[1] = t + (B["on4_s"] + B["stand_s"]) * f
            s0 = prox[1] - B["stand_s"]
            s1 = self._fora_do_letreiro(s0)
            if s1 > s0 + 1e-9:
                if B.get("quiet", {}).get("fill", "scratch") == "scratch":
                    self.extra = True                    # a subida cairia no letreiro: ele arranha mais uma vez e tenta de novo
                    self.extras += 1
                    prox[1] = t + g_sc * f
                else:
                    prox[1] = s1 + B["stand_s"]          # espera de 4 ate o letreiro deixar
        else:
            prox[1] = t + g_sc * f
        self.cur = cur
        if cur == "lost" and livre:
            self.lost_vis += 1                           # levantou (parte do aviso) e foi pego no meio: patada evitada a vista
        if cur == "paw":
            self.paws.append(t)
        self.log.append((t, cur))
        return False

    def em_pe(self, t, prox, desde):
        """Ele esta EM PE (aviso) em t: o proximo ataque normal dele e a patada, falta <= stand_s para ela e ele esta livre desde o
        comeco do aviso (quem chamou ja sabe que esta livre agora)."""
        B = self.B
        if self.extra or self.order[self.k % len(self.order)] != "paw":
            return False
        if self.primeiro:
            n0 = self.empurros
            tp = self._fora_do_letreiro(prox[1]) + B["stand_s"]
            self.empurros = n0
        else:
            tp = prox[1]
        return t >= tp - B["stand_s"] - 1e-9 and desde <= tp - B["stand_s"] + 1e-9

    def numeros(self, quem, t, dano, crit, esq, tac, prox, livre, desde):
        """Numeros do golpe deste evento. Jogador: janela aberta (x open_mult) > em pe (x1) > de 4 livre (guarda x on4_guard_mult)."""
        B = self.B
        if quem == 1:
            self.postura = ""
            if self.cur == "paw":
                return (dano * B["paw_mult"], 1.0 if B.get("paw_crit", True) else crit,
                        min(B.get("paw_dodge_cap", self.c["dodge_cap"]), esq + B["paw_dodge_add"] * tac[0]["dodge_mult"]))
            return dano * B["scratch_mult"], crit, esq
        if self.paws and t > self.paws[-1] + 1e-9 and t <= self.paws[-1] + B["open_s"] + 1e-9:
            self.postura, m = "open", B["open_mult"]
        elif livre and not self.em_pe(t, prox, desde):
            self.postura, m = "guard", B.get("on4_guard_mult", 1.0)
        else:
            self.postura, m = ("stand" if livre else "held"), 1.0
        self.plog.append((t, self.postura))
        return dano * m, crit, esq

    def acerto(self, quem, t):
        if quem == 1:
            self.hits += 1
        if quem == 1 and self.cur == "paw" and self.paws and abs(t - self.paws[-1]) < 1e-9:
            self.paw_hits += 1
        if quem == 0 and self.chao_em is not None and not self.chao:
            if (min(1.0, t / self.chao_em[1]) if self.chao_em[1] > 0 else 0.0) >= self.chao_em[0]:
                self.chao = True


def _urso_novo(R, adv, chao_em=None):
    pv = f8.PAS.get(tuple(adv[:3]))
    if not pv or "bear" not in pv:
        return None
    U = Urso(pv["bear"], R.c, chao_em)
    _ULT[0] = U
    return U


_ULT = [None]          # o ultimo Urso criado (as medidas leem o log)

# =================================================================== 1b. o remendo nos 7 lacos (texto; sem editar os arquivos antigos)
_L_PROX = re.compile(r"^(\s*)prox\[1\] \+= [^\n]*\n", re.M)
_L_NUM = re.compile(r"^(\s*)dano, crit, esq, _ = \w+\[quem\]\n", re.M)
_L_CONTRA = re.compile(r"^(\s*)contra\.remove\(\(t, quem\)\)\n", re.M)
_L_HIT = re.compile(r"^(\s*)d \*= 1 \+ spread \* \(2 \* r_var - 1\)\n", re.M)
_L_WHILE = re.compile(r"^(\s*)while True:\n", re.M)
_L_LEV = re.compile(r"^(\s*)levantou \+= 1\n", re.M)
_L_TD = re.compile(r"^(\s*)elif r_arte < td:\n", re.M)
_L_CL = re.compile(r"^(\s*)elif vida\[1\] <= cl_vida \* vmax\[1\] and r_arte < ent:\n", re.M)
EM_PE_FIRME = os.environ.get("SIM_10D_FIRME", "0") == "1"   # medido e descartado (D-nota no design §11)

LIVRE = {  # (livre agora, livre desde, chao_em na criacao)
    "7a1": ("not U.chao", "0.0", "None if box else (P.get('ground_at_grip', 0.5), t_cheia)"),
    "shin": ("True", "0.0", "None"),
    "contra": ("True", "0.0", "None"),
    "cima": ("not chao", "U.desde", "None"),
    "clinch": ("not preso", "max(0.0, preso_ate)", "None"),
    "sheet": ("not coberto", "(cob[1] if cob is not None else 0.0)", "None"),
}


def _sub1(rx, fn, src, nome, onde):
    novo, n = rx.subn(fn, src, count=1)
    assert n == 1, (nome, onde, n)
    return novo


def _remendo_urso(src, nome):
    livre, desde, chao = LIVRE[nome]
    src = _sub1(_L_WHILE, lambda m: "%sU = _urso_novo(self, adv, %s)\n%s" % (m.group(1), chao, m.group(0)), src, nome, "while")
    src = _sub1(_L_CONTRA, lambda m: m.group(0) + "%sif U is not None and quem == 1:\n%s    U.pulos += 1\n%s    continue\n"
                % ((m.group(1),) * 3), src, nome, "contra")
    src = _sub1(_L_PROX, lambda m: m.group(0) + "%sif U is not None and U.ataque(t, prox, base, %s, %s):\n%s    continue\n"
                % (m.group(1), livre, desde, m.group(1)), src, nome, "prox")
    src = _sub1(_L_NUM, lambda m: m.group(0) + "%sif U is not None:\n%s    dano, crit, esq = U.numeros(quem, t, dano, crit, esq, tac, prox, %s, %s)\n"
                % (m.group(1), m.group(1), livre, desde), src, nome, "num")
    src = _sub1(_L_HIT, lambda m: m.group(0) + "%sif U is not None:\n%s    U.acerto(quem, t)\n" % ((m.group(1),) * 2), src, nome, "hit")
    if nome == "cima":
        src = _sub1(_L_LEV, lambda m: m.group(0) + "%sif U is not None:\n%s    U.desde = t\n" % ((m.group(1),) * 2), src, nome, "lev")
        if EM_PE_FIRME:      # em pe ninguem derruba o urso
            src = _sub1(_L_TD, lambda m: "%selif r_arte < td and not (U is not None and U.em_pe(t, prox, U.desde)):\n" % m.group(1),
                        src, nome, "td")
    if nome == "clinch" and EM_PE_FIRME:
        src = _sub1(_L_CL, lambda m: "%selif vida[1] <= cl_vida * vmax[1] and r_arte < ent and not (U is not None and "
                    "U.em_pe(t, prox, max(0.0, preso_ate))):\n" % m.group(1), src, nome, "cl")
    return src


def _remendar_10b_urso(mod, fn, nome):
    """O remendo da 10b (guarda, vida inicial, sorteio que continua) + o do urso, sobre o original."""
    src = textwrap.dedent(inspect.getsource(fn))
    novo, n = f8._LINHA.subn(lambda m: m.group(0) + (
        "%sif alvo == 1 and t < self.guard_t:\n%s    d *= self.guard_m\n%sif self.blk8 is not None:\n%s    self.blk8(self, locals())\n"
        % ((m.group(1),) * 4)), src)
    assert n == 1, (fn.__name__, "guarda", n)
    novo, n = b10._LINHA_VIDA.subn("vida = [vmax[0] * _V10[0], vmax[1]]", novo)
    assert n == 1, (fn.__name__, "vida", n)
    novo, n = b10._LINHA_RNG.subn("_rng10(semente)", novo)
    assert n == 1, (fn.__name__, "rng", n)
    novo = _remendo_urso(novo, nome)
    mod.__dict__["_rng10"] = b10._mk_rng(mod)
    mod.__dict__["_V10"] = b10._V10
    mod.__dict__["_urso_novo"] = _urso_novo
    ns = {}
    exec(compile(novo, "<10d1:%s>" % fn.__name__, "exec"), mod.__dict__, ns)
    return ns[fn.__name__]


def _remendar_sheet(fn):
    src = textwrap.dedent(inspect.getsource(fn))
    novo = _remendo_urso(src, "sheet")
    cs.__dict__["_urso_novo"] = _urso_novo
    ns = {}
    exec(compile(novo, "<10d1:sheet>", "exec"), cs.__dict__, ns)
    return ns[fn.__name__]


SHEET_ORIG = cs._lutar_sheet
if URSO:
    f7b._lutar_arte_velho = _remendar_10b_urso(f7, f8.ORIG["7a1"], "7a1")
    f7b._lutar_shin = _remendar_10b_urso(f7b, f8.ORIG["shin"], "shin")
    f7c._lutar_contra = _remendar_10b_urso(f7c, f8.ORIG["contra"], "contra")
    f7c._lutar_cima = _remendar_10b_urso(f7c, f8.ORIG["cima"], "cima")
    f7c._lutar_clinch = _remendar_10b_urso(f7c, f8.ORIG["clinch"], "clinch")
    cs._lutar_sheet = _remendar_sheet(SHEET_ORIG)

# =================================================================== 2. o urso na escada + mudanca para o templo na vitoria sobre o Bento
_init_ant = f8._init8


def _init10d(quieto=True):
    _init_ant(quieto)
    R = f5.DADOS[0]
    R.opp = [o for o in R.opp if o["id"] != URSO_ID]
    if not ON:
        return
    R.opp = R.opp + [dict(URSO, location="gym", league="secret")]
    f5.CAL["prep"][URSO_ID] = int(URSO["prep_days"])


f8._init8 = _init10d
_ligado9c = c1.ligado
c1.ligado = lambda: _ligado9c() and not ON          # a estadia de 15 min da 9c1 sai: quem cuida do templo e a 10d1

STINT = float(os.environ.get("SIM_10D_STINT", "900"))
_T = {"camp": []}


def _zerar10d():
    _T.clear()
    _T.update({"camp": []})


def _mudar_templo(self):
    LOC9, GEN9, UP7 = c1.LOC9, c1.GEN9, c1.UP7
    custo = float(LOC9["move"]["cost"])
    self.din_tp10 = self.dinheiro
    if self.dinheiro + 1e-9 < custo:
        self.tp10_sem = True
        return False
    self.dinheiro -= custo
    self.tp9c_t0 = self.t
    self.loc = c1._treino_loc9c(self)
    self.gens = list(self.gens) + [GEN9]
    self.qtd[GEN9["id"]] = 0
    for a in list(self.ups):
        if a in UP7:
            self.ups[a] = list(self.ups[a]) + [UP7[a]]
    self.tp10 = {"t0": self.t, "attr0": tuple(self.attr), "ev": [], "sig": [b2._sig(self)], "gen1": None,
                 "clique0": self.valor_clique(self.foco()), "renda0": self.renda_sem_mao(self.foco()), "am": []}
    return True


_tl_ant = P.r2.Carreira2a.talvez_lutar


def _talvez10d(self):
    v0 = self.vitorias
    n0 = len(self.lutas)
    if not hasattr(self, "urso10"):
        self.urso10 = []
    _tl_ant(self)
    if not ON:
        return
    tp = getattr(self, "tp10", None)
    if tp is not None:
        s = b2._sig(self)
        if s != tp["sig"][0]:
            tp["ev"].append(self.t - tp["t0"])
            tp["sig"][0] = s
        if tp["gen1"] is None and self.qtd.get(c1.GEN9["id"], 0) > 0:
            tp["gen1"] = self.t - tp["t0"]
        while self.t - tp["t0"] >= 30.0 * len(tp["am"]):
            tp["am"].append([round(self.t - tp["t0"], 1)] + list(self.attr))   # atributos a cada 30 s de templo (calibragem)
        if "data" not in tp and self.data_prox() is not None:
            tp["data"] = self.data_prox()
            tp["dia0"] = self.dia()
    for l in self.lutas[n0:]:
        if l["opp"] == URSO_ID:
            plan_b = bool(a9.B["pas"] is not None and a9.escolhe_b(self.R, tuple(l["attr"]), adv_urso(), l["tat"]))
            self.urso10.append({"win": bool(l["win"]), "p": l["p"], "attr": list(l["attr"]), "tat": l["tat"], "tela": l["tela"],
                                "dt": self.t - (tp["t0"] if tp else self.t), "b": plan_b})
    if self.fim and self.fim[0] == "passou" and self.fim[2] == URSO_ID:
        self.urso10.append({"win": None, "passou": True, "attr": list(self.fim[3]), "dt": self.t - (tp["t0"] if tp else self.t)})
    if self.vitorias <= v0:
        return
    oid = self.R.opp[v0]["id"]
    if oid == b9.WCHAMP_ID and getattr(self, "tp9c_t0", None) is None:
        if not _mudar_templo(self):
            self.fim = ("topo", self.t)
    if oid == URSO_ID and tp is not None:
        tp["win_dt"] = self.t - tp["t0"]


P.r2.Carreira2a.talvez_lutar = _talvez10d
_rodar_ant = P.r2.Carreira2a.rodar


def _rodar10d(self):
    if getattr(self, "_r10d", False):
        return _rodar_ant(self)
    self._r10d = True
    self.urso10 = []
    r = _rodar_ant(self)
    tp = getattr(self, "tp10", None)
    if ON and tp is not None and self.fim and self.fim[0] == "topo" and "win_dt" in tp:
        resta = tp["t0"] + STINT - self.t                 # venceu o urso: fica ate fechar 15 min no templo, comprando, e passa o posto
        if resta > 0:
            self.fim = None
            self.t_max = self.t + resta
            b2._loop(self)
            self.fim = ("topo", self.t)
    if tp is not None:
        a = self.foco()
        fim_t = self.fim[1] if self.fim else self.t

        def gap(lst, ate):
            pts = [0.0] + sorted(x for x in lst if x <= ate) + [ate]
            return max(b - a_ for a_, b in zip(pts, pts[1:])) if ate > 0 else 0.0
        dur = fim_t - tp["t0"]
        _T["camp"].append({"k": self.k, "t0": tp["t0"], "dur": dur, "gen1": tp["gen1"], "gap": gap(tp["ev"], dur),
                           "gap10": gap(tp["ev"], min(dur, 600.0)), "clique0": tp["clique0"], "renda0": tp["renda0"],
                           "clique": self.valor_clique(a), "renda": self.renda_sem_mao(a), "attr0": list(tp["attr0"]),
                           "urso": list(self.urso10), "fim": list(self.fim[:3]) if self.fim else None, "din": self.din_tp10,
                           "win_dt": tp.get("win_dt"), "am": tp["am"], "data": tp.get("data"), "dia0": tp.get("dia0")})
    elif getattr(self, "tp10_sem", False):
        _T["camp"].append({"k": self.k, "sem_dinheiro": True, "din": self.din_tp10})
    return r


P.r2.Carreira2a.rodar = _rodar10d


def seq(args):
    _zerar10d()
    recs, cs_, lc, tl, est, camp, compras = c2.seq(args)
    return [{"k": r["k"], "fim": r["fim"], "t": r["t"], "t_ini": r.get("t_ini", 0.0), "t_fim": r.get("t_fim", 0.0),
             "legado": r.get("legado", 0), "vit": {o: r["vit_t"][o] for o in ("opp_mun_champ", URSO_ID) if o in r["vit_t"]}}
            for r in recs], list(_T["camp"])


def _init_w(arte, k, on):
    b1._init_w(arte, k, on)


def rodar_linha(arte, k, cps, n, K):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=_init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


OUT = os.environ.get("SIM_10D_OUT", os.path.join(os.environ.get("TEMP", "."), "fase10d1_corridas"))
NOME = {("boxing", 1): "Boxe Mao rapida", ("boxing", 2): "Boxe Contragolpista", ("bjj", 1): "JJ Finalizacao",
        ("bjj", 2): "JJ Por cima", ("muay_thai", 1): "MT Canela", ("muay_thai", 2): "MT Clinch"}


def _combos():
    spec = os.environ.get("SIM_COMBOS", "")
    if spec:
        return [(x.split(":")[0], int(x.split(":")[1])) for x in spec.split(",")]
    return list(f8.COMBOS)


def sec_carreira():
    n = int(os.environ.get("SIM_N10D", "8"))
    K = int(os.environ.get("SIM_K10D", "16"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in _combos():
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


def _vet_med(lst):
    return [med([v[i] for v in lst]) for i in range(3)] if lst else None


def sec_ritmo():
    C = carregar_corridas()
    print("\n## Ritmo do urso (corridas em %s). Urso: F/A/R %.3g/%.3g/%.3g, prep %d dias" % (
        OUT, URSO["strength"], URSO["agility"], URSO["endurance"], URSO["prep_days"]))
    print("| combinacao | cps | jogadores | 1a chegada ao templo (campanha, med) | campanhas da 1a chegada ate a 1a vitoria (med; p90; max; nunca) "
          "| previa na 1a luta (med) | lutas: vitoria real | passou | tempo total ate o urso (med) | min no templo ate a luta (med) |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    vets = {}
    tempos = {}
    for (a, k, cps), res in sorted(C.items()):
        dk, chg, nunca, p1, wins, lutas, pas, tt, dtl = [], [], 0, [], 0, 0, 0, [], []
        attrs = []
        for recs, camp in res:
            temple_ks = [c["k"] for c in camp if "t0" in c]
            if not temple_ks:
                continue
            k0 = min(temple_ks)
            chg.append(k0)
            kw = next((c["k"] for c in sorted(camp, key=lambda x: x["k"]) if "t0" in c and any(u.get("win") for u in c["urso"])), None)
            if kw is None:
                nunca += 1
                dk.append(99)
            else:
                dk.append(kw - k0)
                r = next(x for x in recs if x["k"] == kw)
                tt.append(r["t_ini"] + r["vit"][URSO_ID] if URSO_ID in r["vit"] else None)
            first = True
            for c in camp:
                for u in c.get("urso", []):
                    if u.get("passou"):
                        pas += 1
                        continue
                    lutas += 1
                    wins += 1 if u["win"] else 0
                    attrs.append(u["attr"])
                    dtl.append(u["dt"])
                    if first:
                        p1.append(u["p"])
                        first = False
        tt = [x for x in tt if x is not None]
        vets["%s|%d" % (a, k)] = _vet_med(attrs) + [len(attrs)] if attrs else None
        if cps == 4:
            tempos[(a, k)] = med(tt) if tt else None
        print("| %s | %d/s | %d | %.1f | %s; %s; %s; %d | %s | %d de %d (%s) | %d | %s | %s |" % (
            NOME[(a, k)], cps, len(chg), med(chg) if chg else 0, med(dk) if dk else "-", pct(dk, 90) if dk else "-", max(dk) if dk else "-",
            nunca, "%.0f%%" % (100 * med(p1)) if p1 else "-", wins, lutas, "%.0f%%" % (100 * wins / lutas) if lutas else "-", pas,
            mm(med(tt)) if tt else "-", "%.1f" % (med(dtl) / 60) if dtl else "-"), flush=True)
    vv = [x for x in tempos.values() if x]
    if vv:
        print("- tempo total ate a 1a vitoria sobre o urso, 4/s: min %s, max %s -> diferenca %.0f%% (meta <= 28%%)" % (
            mm(min(vv)), mm(max(vv)), 100 * (max(vv) / min(vv) - 1)))
    print("\n## Templo com o urso (todas as estadias)")
    print("| combinacao | cps | estadias | 1o gerador (med; p90) | maior intervalo sem compra (p90; max) | nos 10 min (p90) | 1 clique / renda sem a mao no fim (min; med) |")
    print("|---|---|---|---|---|---|---|")
    for (a, k, cps), res in sorted(C.items()):
        st = [c for recs, camp in res for c in camp if "t0" in c]
        g1 = [c["gen1"] for c in st if c["gen1"] is not None]
        gp = [c["gap"] for c in st]
        g10 = [c["gap10"] for c in st]
        cr = [c["clique"] / c["renda"] for c in st if c["renda"] > 0]
        sem = sum(1 for recs, camp in res for c in camp if c.get("sem_dinheiro"))
        print("| %s | %d/s | %d (+%d sem dinheiro) | %s; %s | %s; %s | %s | %.0f%%; %.0f%% |" % (
            NOME[(a, k)], cps, len(st), sem, mm(med(g1)) if g1 else "-", mm(pct(g1, 90)) if g1 else "-", mm(pct(gp, 90)) if gp else "-",
            mm(max(gp)) if gp else "-", mm(pct(g10, 90)) if g10 else "-", 100 * min(cr) if cr else 0, 100 * med(cr) if cr else 0), flush=True)
    with open(os.path.join(AQUI, "fase10d1_vetores.json"), "w", encoding="utf-8") as fh:
        json.dump(vets, fh, indent=1)
    print("- vetores gravados em tools/sim/fase10d1_vetores.json")


# =================================================================== medidas de luta (vetor)
def _vetores10d():
    with open(os.path.join(AQUI, "fase10d1_vetores.json"), encoding="utf-8") as fh:
        return json.load(fh)


def regras(a, k, pas_b=None):
    b10._init(a, k)
    R = f8.regras(a, k)
    a9.B["pas"] = pas_b
    a9._SEL.clear()
    return R


def _luta_um(args):
    a, k, jog, n, arte2, mult = args
    pas_b = (cs.lencol(mult) if arte2 == "gato_preto" else a9.passiva_b(arte2, mult)) if arte2 else None
    R = regras(a, k, pas_b)
    adv = adv_urso()
    out = {}
    for t in R.tac_ids:
        w = sinal = paws = lead_ok = lead_tot = n_lost = ch = 0
        chv = [0, 0, 0]
        tela = []
        usa_b = bool(pas_b is not None and a9.escolhe_b(R, jog, adv, t))
        for s in range(1, n + 1):
            r = R.lutar(jog, adv, t, 100000 + s)
            U = _ULT[0]
            w += 1 if r["win"] else 0
            ch += 1 if desafio_ok(r, U) else 0
            if r["win"] and U is not None and U.paw_hits == 0:
                ev_ = len(U.paws) + sum(1 for (_, c_) in U.log if c_ == "lost")   # evitadas: esquivadas ou perdidas
                vida_ = r["pct"][0]
                chv[0] += 1 if vida_ >= 0.6 else 0           # e com 60% da vida
                chv[1] += 1 if vida_ >= 0.75 else 0          # e com 75% da vida
                chv[2] += 1 if vida_ >= 0.9 else 0           # e com 90% da vida
            tela.append(R.tela(r))
            sinal += 1 if (U is not None and not U.primeiro) else 0      # ele levantou (1o ataque dele) antes do fim
            for (tt, cur) in (U.log if U else []):
                if cur == "paw":
                    paws += 1
                    lead_tot += 1
                    lead_ok += 1          # por construcao: livre desde tt - stand_s (o teste confere em 'exportar')
                elif cur == "lost":
                    n_lost += 1
        out[t] = {"win": w / n, "sinal": sinal / n, "paws": paws / n, "lost": n_lost / n, "tela": (min(tela), med(tela), max(tela)),
                  "b": usa_b, "ch": ch / n, "chv": [x / n for x in chv]}
    return args[:2] + (arte2, mult), out


def sec_desafio():
    """Desafio raro (D3 aprovado): vencer o urso sem levar nenhuma patada (patada esquivada ou perdida nao conta).
    Chance por tatica no vetor mediano x fatores; 'robo' = a tatica que o robo escolhe (maior vitoria); 'max' = a melhor para o desafio."""
    V = _vetores10d()
    fats = [float(x) for x in os.environ.get("SIM_10D_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10D_N", "400"))
    tarefas = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, "", 0.6) for (a, k) in _combos() if V.get("%s|%d" % (a, k)) for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    print("\n## Desafio raro: vencer sem levar patada e com >= %.0f%% da vida (%d sementes)" % (
        100 * float(URSO.get("challenge", {}).get("min_life", 0.0)), n))
    print("| combinacao | vetor | desafio Agr / Def / Con | vitoria Agr / Def / Con | desafio na tatica do robo | melhor tatica p/ desafio |")
    print("|---|---|---|---|---|---|")
    for (args, out), tk in zip(res, tarefas):
        T = ("aggressive", "defensive", "counter")
        fat = tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0]
        robo = max(T, key=lambda t: out[t]["win"])
        print("| %s | x%.2f | %s | %s | %.1f%% (%s) | %.1f%% |" % (NOME[(tk[0], tk[1])], fat, " / ".join("%.1f%%" % (100 * out[t]["ch"]) for t in T),
              " / ".join("%.0f%%" % (100 * out[t]["win"]) for t in T), 100 * out[robo]["ch"], robo, 100 * max(out[t]["ch"] for t in T)), flush=True)
        print("|  | por tatica A/D/C: vida>=60 %s; vida>=75 %s; vida>=90 %s |  |  |  |  |" % tuple(
            " / ".join("%.1f" % (100 * out[t]["chv"][i]) for t in T) for i in range(3)), flush=True)


def sec_sonda():
    fats = [float(x) for x in os.environ.get("SIM_10D_FAT", "2,4,8").split(",")]
    V = b10._vetores()
    print("\n## Sonda: o urso (F/A/R %.3g/%.3g/%.3g) contra o vetor do Bento (9b) x fator; 200 sementes; vitoria por tatica" % adv_urso())
    tarefas = []
    for (a, k) in _combos():
        for fat in fats:
            jog = tuple(x * fat for x in V["%s|%d|opp_mun_champ" % (a, k)][:3])
            tarefas.append((a, k, jog, 200, "", 0.6))
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    print("| combinacao | fator | Agressivo | Defensivo | Contra | melhor - pior | sinal | patadas/luta | tela (min; med; max) |")
    print("|---|---|---|---|---|---|---|---|---|")
    for (args, out), tk in zip(res, tarefas):
        a, k = tk[0], tk[1]
        fat = tk[2][0] / V["%s|%d|opp_mun_champ" % (a, k)][0]
        ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
        print("| %s | x%.1f | %.0f%% | %.0f%% | %.0f%% | %.0f | %.0f%% | %.1f | %.1f; %.1f; %.1f |" % (
            NOME[(a, k)], fat, *[100 * x for x in ws], 100 * (max(ws) - min(ws)), 100 * min(out[t]["sinal"] for t in out),
            med([out[t]["paws"] for t in out]), *out["defensive"]["tela"]), flush=True)


def sec_luta():
    V = _vetores10d()
    fats = [float(x) for x in os.environ.get("SIM_10D_LFAT", "0.8,1.0").split(",")]
    n = int(os.environ.get("SIM_10D_N", "300"))
    tarefas = []
    for (a, k) in _combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            jog = tuple(x * fat for x in v[:3])
            tarefas.append((a, k, jog, n, "", 0.6))
            for arte2 in [x for x in ARTES if x != a] + ["gato_preto"]:
                tarefas.append((a, k, jog, n, arte2, 0.6))
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    R = {}
    for (key, out), tk in zip(res, tarefas):
        R[(tk[0], tk[1], round(tk[2][0], 3), tk[4])] = out
    print("\n## Luta no vetor mediano da luta contra o urso (fase10d1_vetores.json), %d sementes" % n)
    print("| combinacao | vetor | Agressivo | Defensivo | Contra | melhor - pior | sinal (EM PE antes do fim) | patadas/luta | patada perdida/luta | tela (min; med; max) |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    escolha = {}
    for (a, k) in _combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            out = R[(a, k, round(v[0] * fat, 3), "")]
            ws = [out[t]["win"] for t in ("aggressive", "defensive", "counter")]
            print("| %s | x%.2f | %.0f%% | %.0f%% | %.0f%% | %.0f | %.0f%% | %.1f | %.2f | %.1f; %.1f; %.1f |" % (
                NOME[(a, k)], fat, *[100 * x for x in ws], 100 * (max(ws) - min(ws)), 100 * min(out[t]["sinal"] for t in out),
                med([out[t]["paws"] for t in out]), med([out[t]["lost"] for t in out]),
                min(out[t]["tela"][0] for t in out), med([out[t]["tela"][1] for t in out]), max(out[t]["tela"][2] for t in out)))
    print("\n## As 3 escolhas de 2a arte (plano B x0,6) contra o urso: melhor tatica; quem o robo escolhe (a de maior chance)")
    print("| combinacao | vetor | sem 2a arte | 2a arte A | 2a arte B | O LENCOL | escolha do robo |")
    print("|---|---|---|---|---|---|---|")
    for (a, k) in _combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            row = []
            best = {}
            for arte2 in [""] + [x for x in ARTES if x != a] + ["gato_preto"]:
                out = R[(a, k, round(v[0] * fat, 3), arte2)]
                bt = max(out, key=lambda t: out[t]["win"])
                row.append("%.1f%%%s" % (100 * out[bt]["win"], " (B)" if out[bt]["b"] else ""))
                if arte2:
                    best[arte2] = out[bt]["win"]
            top = max(best.values())
            ganh = [x for x in best if abs(best[x] - top) < 1e-9]
            for x in ganh:
                escolha[x] = escolha.get(x, 0.0) + 1.0 / len(ganh)
            print("| %s | x%.2f | %s | %s | %s | %s | %s |" % (NOME[(a, k)], fat, *row, "/".join(ganh)))
    tot = sum(escolha.values())
    print("- fatia de cada 2a arte nas escolhas: %s (meta: nenhuma > 50%%)" % ", ".join(
        "%s %.0f%%" % (x, 100 * v / tot) for x, v in sorted(escolha.items())))


def _honesta_um(args):
    a, k, jog, arte2, mult, nh = args
    pas_b = (cs.lencol(mult) if arte2 == "gato_preto" else a9.passiva_b(arte2, mult)) if arte2 else None
    R = regras(a, k, pas_b)
    adv = adv_urso()
    out = []
    for t in R.tac_ids:
        prev = sum(R.lutar(jog, adv, t, s)["win"] for s in range(1, 201)) / 200
        real = sum(R.lutar(jog, adv, t, 500000 + s)["win"] for s in range(nh)) / nh
        out.append((t, prev, real))
    return args[:2] + (arte2,), round(jog[0] / 1.0, 1), out


def sec_honesta():
    V = _vetores10d()
    nh = int(os.environ.get("SIM_10D_NH", "1000"))
    fats = [float(x) for x in os.environ.get("SIM_10D_HFAT", "0.7,0.85,1.0,1.15,1.3").split(",")]
    tarefas = []
    for (a, k) in _combos():
        v = V.get("%s|%d" % (a, k))
        if not v:
            continue
        for fat in fats:
            jog = tuple(x * fat for x in v[:3])
            tarefas.append((a, k, jog, "", 0.6, nh))
            tarefas.append((a, k, jog, "gato_preto", 0.6, nh))
    with Pool(f8._proc()) as pool:
        res = pool.map(_honesta_um, tarefas, chunksize=1)
    difs = []
    pior = (0.0, "")
    for (key, _, out), tk in zip(res, tarefas):
        for t, p, r in out:
            d = abs(p - r) * 100
            difs.append(d)
            if d > pior[0]:
                pior = (d, "%s %s x%.2f %s: previa %.1f%%, real %.1f%%" % (
                    NOME[(tk[0], tk[1])], tk[3] or "-", tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0], t, 100 * p, 100 * r))
    print("\n## Previa (200) x real (%d), %d pontos (6 combinacoes x %d fatores x 3 taticas x sem/LENCOL)" % (nh, len(difs), len(fats)))
    print("- media %.1f pontos; p90 %.1f; pior %.1f (%s). Meta: <= 5" % (sum(difs) / len(difs), pct(difs, 90), pior[0], pior[1]))


# =================================================================== teto
def sec_teto():
    os.environ["SIM_10C2_TETO"] = "1"
    cs._patch_teto()
    f8._init8(quieto=True)
    os.environ["SIM_STAY8"] = "0"
    _alvos = list(b1.NAC_IDS)
    b1.NAC_IDS = _alvos + [URSO_ID]
    os.environ["SIM_9C_ON"] = "0"
    b1.NAC_IDS = list(b1.NAC_IDS) + list(b9.MUN_IDS)
    b1.sec_ronda(["teto"])


# =================================================================== exportar
class Gravador(random.Random):
    def __init__(self, semente=None):
        super().__init__(semente)
        self.sorteados = []

    def random(self):
        x = super().random()
        self.sorteados.append(x)
        return x


FIM = {"dano": "damage", "dano_dele": "damage", "pontos": "points", "nocaute": "knockout", "finalizacao": "submission",
       "chute_rodado": "spin_kick", "lencol_ko": "sheet_ko"}
FIM.update(getattr(f7c, "FINISH_JOGO", {}))


def _caso(R, jog, tat, semente, rotulo, life0=1.0):
    adv = adv_urso()
    g = Gravador(semente)
    b10._RNG10[-999] = g
    b10._V10[0] = life0
    R2 = f8._com_adv(R, adv)
    try:
        r = R2._lutar_arte(jog, adv, tat, -999, True) if R2.pas is not None else None
    finally:
        b10._RNG10.pop(-999, None)
        b10._V10[0] = 1.0
    U = _ULT[0]
    evs = []
    for e in r["ev"]:
        if e.get("who") == -1:
            evs.append([round(e["t"], 9), -1, "sheet_on", e.get("until", 0.0)])
        else:
            evs.append([e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0), e.get("life_after", 0.0),
                        e.get("finish", "")])
    return {"label": rotulo, "player": list(jog), "opponent": list(adv), "tactic": tat, "passive": copy.deepcopy(R2.pas),
            "bear": copy.deepcopy(URSO["passive"]["bear"]), "life0": life0, "draws": list(g.sorteados), "win": r["win"], "ko": r["ko"],
            "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0, "t_end": r["t"], "pct_player": r["pct"][0], "pct_opponent": r["pct"][1],
            "vmax": list(r["vmax"]), "finish": FIM.get(r["metodo"], r["metodo"]),
            "bear_moves": [[t, cur] for (t, cur) in U.log], "paws": list(U.paws), "paw_hits": U.paw_hits,
            "challenge": desafio_ok(r, U), "counters_dropped": U.pulos, "events": evs}


def sec_exportar():
    V = _vetores10d()
    casos = []
    rng = random.Random(10041)
    for (a, k) in f8.COMBOS:
        v = V.get("%s|%d" % (a, k))
        for i in range(14):
            R = regras(a, k, None)
            fat = rng.uniform(0.5, 1.6)
            w = [rng.random() + 0.4 for _ in range(3)]
            s = sum(w)
            jog = tuple(v[j] * fat * 3 * w[j] / s for j in range(3))
            tat = R.tac_ids[i % 3]
            casos.append(_caso(R, jog, tat, 7000 + 31 * i + len(casos), "%s_%d_%d" % (a, k, i)))
    # plano B O LENCOL (laco sheet) contra o urso: Mao rapida e Canela travados
    for (a, k) in (("boxing", 1), ("muay_thai", 1)):
        v = V.get("%s|%d" % (a, k))
        for i in range(8):
            R = regras(a, k, None)
            Rb = copy.copy(R)
            Rb.__dict__.pop("_rb9", None)
            Rb._c8 = {}
            Rb.pas = cs.lencol(0.6)
            Rb.extra = 0.0
            fat = 0.6 + 0.1 * i
            jog = tuple(x * fat for x in v[:3])
            casos.append(_caso(Rb, jog, R.tac_ids[i % 3], 9100 + i, "sheet_%s_%d" % (a, i)))
    exatos = {"bear": URSO["passive"]["bear"], "locks": URSO["passive"].get("locks", {}), "combat": f5.DADOS[0].c, "cases": casos}
    p = os.path.join(RAIZ, "tests", "data", "fase10d1_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(exatos, fh, indent=0)
    nf = {}
    for c in casos:
        nf[c["finish"]] = nf.get(c["finish"], 0) + 1
    lost = sum(1 for c in casos if any(m[1] == "lost" for m in c["bear_moves"]))
    print("- %d casos gravados em %s; fins %s; %d com patada perdida; %d com contragolpe dele sumido" % (
        len(casos), p, nf, lost, sum(1 for c in casos if c["counters_dropped"])))


def main():
    secs = sys.argv[1:] or ["sonda"]
    for s in secs:
        {"sonda": sec_sonda, "desafio": sec_desafio, "carreira": sec_carreira, "ritmo": sec_ritmo, "luta": sec_luta, "honesta": sec_honesta,
         "teto": sec_teto, "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
