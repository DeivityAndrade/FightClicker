"""Simulacao da Fase 10e2 (Torneio secreto: o DONO DO TORNEIO, 'O Sobretudo', 2 fases). Design: docs/fases/fase10e2-design.md.
Valores: data/league_secret.json, 4o adversario (opp_sec_demonio). Enquanto o Programador nao grava o 4o no arquivo, vale o PADRAO_DONO
daqui (os numeros do design §10.1).

Roda em cima do fase10e1_sim.py (pilha inteira + urso + PRENSA + Vigia). So ACRESCENTA:
  1. dois modos novos do mesmo roteiro (passive.bear; mesmo formato da 10d1/10d2/10e1):
       - "draw" (fase 1, O CACADOR, o SAQUE): ordem [paw, scratch, scratch] = SAQUE, jab, jab. O SAQUE tem AVISO de stand_s (a mao
         pairando sobre o coldre vazio): o aviso comeca em T - stand_s e o soco sai em T (dano x paw_mult, critico garantido se paw_crit;
         a Defensiva segura: crit_guard). DUELO CORTADO: se um golpe seu ACERTA (normal ou contragolpe; esquivado nao conta) em
         [T - stand_s, T] com ele livre desde o comeco do aviso, o saque NAO sai (nenhum sorteio), ele cambaleia e abre a JANELA
         (t_b, t_b + open_s] com seus golpes x open_mult; o proximo ataque dele vem em t_b + break_recover_s. No empate (seu golpe em T)
         voce saca primeiro (o laco ja processa o jogador antes). Preso/no chao/coberto no aviso = o saque vira golpe comum ('lost',
         como a patada do urso);
       - "soul" (fase 2, O DEMONIO, a ALMA): ordem [paw, scratch, scratch] = AGARRAO, direto, direto. AVISO de stand_s (a mao de brasa
         abre); o agarrao e um golpe com os 4 sorteios de sempre (dano x paw_mult, esquiva + paw_dodge_add x dodge_mult da sua tatica).
         Se ACERTA: ele rouba a ALMA = a vida que o golpe tirou de voce, e a barra dele SOBE soul_heal x vida maxima dele (teto: cheia).
         Depois ele engole de olhos fechados: JANELA (T, T + open_s]. O 1o golpe seu que acerta na janela SOLTA a alma: voce recebe de
         volta o que perdeu no agarrao e ele perde o que tinha ganho (alem do dano do golpe). No maximo soul_max agarroes que acertam
         por luta; depois so diretos.
  2. a LUTA DE 2 FASES (luta_inteira da 10b): fase 1 contra o cacador (phase1: F/A/R e passiva proprias); se venceu, fase 2 contra o
     demonio com a vida que sobrou (carry_life, heal 0) e o MESMO sorteio continuando. Perder na fase 2 = perder a luta. Relogio de
     sempre em cada fase (16 s). A previa e a chance da luta inteira.
  3. o dono na ESCADA depois do mestre (indice 21; 22 = escada completa), data de sempre (prep_days depois da vitoria sobre o mestre).
  4. medidas: ritmo (idas e campanhas ate o titulo), taticas, sinais, saque, duelo cortado, almas, tempos de fase, previa x real,
     desafio raro, motivo da derrota.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10e2_sim.py [secao ...]
Secoes:
  ancora     das corridas da 10e1 (SIM_10E2_FONTE, padrao %TEMP%/f10e1_v20): vetor do robo na 1a vitoria sobre o mestre + SIM_10E2_ANC_S
             (180 s) -> tools/sim/fase10e2_ancora.json
  calib      as 3 taticas contra a ancora (ou fase10e2_vetores.json com SIM_10E2_VET=luta) x SIM_10E2_LFAT (0.85,1.0)
  carreira   SIM_N10D (10) x SIM_K10D (24) x 6 combinacoes, 4/s, com o dono: grava em SIM_10E2_OUT
  juntar     junta pastas (SIM_10E2_JUNTA="A;B") em SIM_10E2_OUT
  ritmo      idas / campanhas ate urso, PRENSA, mestre e DONO (titulo), lutas, previa, passou; grava fase10e2_vetores.json
  luta       vetor mediano da luta x 0,85 / 1,0: taticas, fases, sinais, saque, almas, tempos, motivo da derrota
  honesta    previa (200) x real (SIM_10E2_NH=1000), vetor x 0,7..1,3
  desafio    o raro (SIM_10E2_DESAFIO: no_soul | no_grab | no_draw) no vetor mediano x 0,85 / 1,0 / 1,15
  exportar   tests/data/fase10e2_casos.json (100 casos exatos, as 2 fases com o sorteio continuando)
Alavancas: SIM_10E2_S1="F,A,R" (cacador), SIM_10E2_S2="F,A,R" (demonio), SIM_10E2_R1="campo=v;..." (roteiro da fase 1),
SIM_10E2_R2 (roteiro da fase 2), SIM_10E2_DIAS, SIM_10E2_ON=0 (sem o dono), SIM_N10D, SIM_K10D, SIM_PROC.
"""
import copy
import json
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10e1_sim as e1  # noqa: E402

m10, d2 = e1.m10, e1.d2
d1, f8, f5, b1, b9, P = e1.d1, e1.f8, e1.f5, e1.b1, e1.b9, e1.P
cs, a9, b10 = e1.cs, e1.a9, e1.b10
f7 = d1.cs.f7
med, pct, mm, NOME = e1.med, e1.pct, e1.mm, e1.NOME
RAIZ, ARTES = e1.RAIZ, e1.ARTES
URSO_ID, CIB_ID, MESTRE_ID = e1.URSO_ID, e1.CIB_ID, e1.MESTRE_ID

# =================================================================== dados (PADRAO = design §10.1 ate o Programador gravar)
PADRAO_DONO = {
    "id": "opp_sec_demonio", "location": "temple", "league": "secret", "profile": "FORTE", "style": "sobretudo",
    "strength": 3.6e13, "agility": 5.0e12, "endurance": 2.0e13,
    "prize_money": 2000000, "prize_fame": 2500, "prep_days": 6, "belt": False,
    "passive": {
        "id": "adv_demonio",
        "bear": {"heavy": "soul", "order": ["paw", "scratch", "scratch"], "stand_s": 0.8, "on4_s": 0.6, "recover_s": 1.5,
                 "scratch_gap_s": 1.4, "paw_mult": 1.0, "paw_crit": False, "paw_dodge_add": 0.15, "scratch_mult": 0.8,
                 "open_s": 1.0, "open_mult": 1.0, "soul_heal": 0.12, "soul_max": 2,
                 "quiet": {"fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 1.8, "after_s": 0.2, "fill": "scratch"}},
    },
    "phase1": {
        "strength": 2.2e13, "agility": 1.2e13, "endurance": 2.0e13,
        "passive": {
            "id": "adv_cacador",
            "bear": {"heavy": "draw", "order": ["paw", "scratch", "scratch"], "stand_s": 1.0, "on4_s": 0.5, "recover_s": 1.0,
                     "scratch_gap_s": 0.9, "paw_mult": 1.8, "paw_crit": True, "paw_dodge_add": 0.0, "scratch_mult": 0.5,
                     "open_s": 1.8, "open_mult": 1.5, "break_recover_s": 2.2, "break_tactics": ["aggressive"],
                     "quiet": {"fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 1.0, "after_s": 0.2, "fill": "scratch"}},
        },
    },
    "between": {"carry_life": True, "heal": 0.0, "turn_s": 3.0, "turn_s_short": 1.0},
    "challenge": {"type": "ko_soul", "text": "secret_dono_ch"},
}


def _aplica_rot(rot, var):
    if os.environ.get(var):
        for item in os.environ[var].split(";"):
            k, v = item.split("=")
            rot[k] = float(v)


def carregar():
    o = None
    p = os.path.join(RAIZ, "data", "league_secret.json")
    if os.path.exists(p):
        with open(p, encoding="utf-8") as fh:
            L = json.load(fh)
        o = next((copy.deepcopy(x) for x in L.get("opponents", []) if x.get("id") == PADRAO_DONO["id"]), None)
    if o is None:
        o = copy.deepcopy(PADRAO_DONO)
    if os.environ.get("SIM_10E2_S2"):
        o["strength"], o["agility"], o["endurance"] = (float(x) for x in os.environ["SIM_10E2_S2"].split(","))
    if os.environ.get("SIM_10E2_S1"):
        p1 = o["phase1"]
        p1["strength"], p1["agility"], p1["endurance"] = (float(x) for x in os.environ["SIM_10E2_S1"].split(","))
    if os.environ.get("SIM_10E2_DIAS"):
        o["prep_days"] = int(os.environ["SIM_10E2_DIAS"])
    for pv in (o["passive"], o["phase1"]["passive"]):
        pv["bear"].pop("_doc", None)
        pv["bear"].get("quiet", {}).pop("_doc", None)
    _aplica_rot(o["phase1"]["passive"]["bear"], "SIM_10E2_R1")
    _aplica_rot(o["passive"]["bear"], "SIM_10E2_R2")
    if os.environ.get("SIM_10E2_HEAL"):
        o["between"]["heal"] = float(os.environ["SIM_10E2_HEAL"])
    for x in (o, o["phase1"]):
        for k in ("strength", "agility", "endurance"):
            x[k] = float(x[k])
    return o


DONO = carregar()
DONO_ID = DONO["id"]
ON4 = e1.ON3 and os.environ.get("SIM_10E2_ON", "1") == "1"
K2 = (DONO["strength"], DONO["agility"], DONO["endurance"])                                  # a chave da escada = o demonio
K1 = (DONO["phase1"]["strength"], DONO["phase1"]["agility"], DONO["phase1"]["endurance"])   # o cacador (so dentro da luta)
f8.PAS[K2] = DONO["passive"]
f8.PAS[K1] = DONO["phase1"]["passive"]
ENTRE = DONO["between"]

m10.SEC = (URSO_ID, CIB_ID, MESTRE_ID, DONO_ID)


# =================================================================== 1. os modos SAQUE e ALMA do roteiro
class Roteiro(e1.Roteiro):
    """O roteiro da 10d1..10e1 + 'draw' (cacador) e 'soul' (demonio). Sem esses 'heavy': exatamente o da 10e1."""

    def __init__(self, B, c, chao_em=None):
        super().__init__(B, c, chao_em)
        h = B.get("heavy")
        self.draw = h == "draw"
        self.soul = h == "soul"
        self.saque_em = None        # T do proximo saque/agarrao agendado (o aviso comeca em T - stand_s); None = o proximo nao e
        self.quebra = None          # hora do golpe seu que cortou o duelo do aviso atual
        self.quebras = []           # janelas do duelo cortado (inicio)
        self.avisos = []            # [(S, T, como)]: como = paw (saiu) | broken (cortado) | lost (preso/chao/pano no meio)
        self.saque_hits = 0
        self.saque_dano = 0.0
        self.dano_dele = 0.0
        self.almas = []             # [{t, d, heal, back}] agarroes que acertaram
        self.agarroes = 0           # agarroes que sairam (acertando ou nao)
        self._liv0 = False
        self.inicios = []           # comeco de cada aviso agendado (o sinal aparece aqui, mesmo se a luta acabar antes do golpe)

    def _soul_max(self):
        return self.soul and len(self.almas) >= int(self.B.get("soul_max", 99))

    def ataque(self, t, prox, base, livre, desde):
        if not (self.draw or self.soul):
            return super().ataque(t, prox, base, livre, desde)
        B = self.B
        n = len(self.order)
        if self.primeiro:
            self.primeiro = False
            prox[1] = self._fora_do_letreiro(t) + B["stand_s"]   # o aviso comeca no horario do 1o ataque; o saque/agarrao vem stand_s depois
            self.saque_em = prox[1]
            self.inicios.append(prox[1] - B["stand_s"])
            return True
        f = (prox[1] - t) / base
        tipo = "scratch" if self.extra else self.order[self.k % n]
        if tipo == "paw" and self._soul_max():
            tipo = "scratch"                                     # relicario cheio: so diretos
        if tipo == "paw":
            if self.draw and self.quebra is not None:
                cur = "broken"
            elif livre and desde <= t - B["stand_s"] + 1e-9:
                cur = "paw"
            else:
                cur = "lost"
            self.avisos.append((round(t - B["stand_s"], 9), t, cur))
        else:
            cur = "scratch"
        if not self.extra:
            self.k += 1
        self.extra = False
        t0 = t
        if cur == "broken":
            t0, g = self.quebra, B["break_recover_s"]
            self.quebra = None
        elif cur == "paw":
            g = B["recover_s"]
        else:
            g = B["scratch_gap_s"]
        nxt = self.order[self.k % n]
        self.saque_em = None
        if nxt == "paw" and not self._soul_max():
            prox[1] = t + (B["on4_s"] + B["stand_s"]) * f
            s0 = prox[1] - B["stand_s"]
            s1 = self._fora_do_letreiro(s0)
            if s1 > s0 + 1e-9:
                if B.get("quiet", {}).get("fill", "scratch") == "scratch":
                    self.extra = True                            # o aviso cairia no letreiro do round: mais um golpe comum antes
                    self.extras += 1
                    prox[1] = max(t + 0.05, t0 + g * f)
                else:
                    prox[1] = s1 + B["stand_s"]
            if not self.extra:
                self.saque_em = prox[1]
                self.inicios.append(prox[1] - B["stand_s"])
        else:
            prox[1] = max(t + 0.05, t0 + g * f)
        self.cur = cur
        self.log.append((t, cur))
        if cur == "paw":
            self.paws.append(t)
            if self.soul:
                self.agarroes += 1
        if cur == "broken":
            return True                                          # o saque nao sai: nenhum sorteio
        return False

    def em_pe(self, t, prox, desde):
        if self.draw or self.soul:
            return False
        return super().em_pe(t, prox, desde)

    def numeros(self, quem, t, dano, crit, esq, tac, prox, livre, desde):
        if not (self.draw or self.soul):
            return super().numeros(quem, t, dano, crit, esq, tac, prox, livre, desde)
        B = self.B
        if quem == 1:
            self.postura = ""
            if self.cur == "paw":
                return (dano * B["paw_mult"], 1.0 if B.get("paw_crit", False) else crit,
                        min(B.get("paw_dodge_cap", self.c["dodge_cap"]), esq + B["paw_dodge_add"] * tac[0]["dodge_mult"]))
            return dano * B["scratch_mult"], crit, esq
        self._liv0 = bool(livre) and self.saque_em is not None and desde <= self.saque_em - B["stand_s"] + 1e-9
        m = 1.0
        if self.draw and self.quebras and self.quebras[-1] + 1e-9 < t <= self.quebras[-1] + B["open_s"] + 1e-9:
            self.postura, m = "open", B["open_mult"]
        elif self.soul and self.almas and self.almas[-1]["t"] + 1e-9 < t <= self.almas[-1]["t"] + B["open_s"] + 1e-9:
            self.postura, m = "open", B["open_mult"]
        else:
            self.postura = "guard" if livre else "held"
        self.plog.append((t, self.postura))
        return dano * m, crit, esq

    def acerto(self, quem, t):
        super().acerto(quem, t)
        if not (self.draw or self.soul):
            return
        B = self.B
        L = sys._getframe(1).f_locals
        d, vida, vmax = L["d"], L["vida"], L["vmax"]
        if quem == 1:
            self.dano_dele += d
            if self.cur == "paw":
                if self.draw:
                    self.saque_hits += 1
                    self.saque_dano += d
                else:
                    heal = max(0.0, min(vmax[1] - vida[1], B["soul_heal"] * vmax[1]))
                    vida[1] += heal                              # a barra dele SOBE
                    self.almas.append({"t": t, "d": d, "heal": heal, "back": None})
            return
        forte = bool(L.get("e_crit")) or bool(L.get("eh_contra")) or L.get("tatica") in B.get("break_tactics", [])
        if self.draw and forte and self.quebra is None and self.saque_em is not None and self._liv0 and \
                self.saque_em - B["stand_s"] - 1e-9 <= t <= self.saque_em + 1e-9:
            self.quebra = t                                      # duelo cortado: voce sacou primeiro
            self.quebras.append(t)
        if self.postura == "open":
            if self.draw:
                self.jan_hit.add(len(self.quebras) - 1)
            else:
                a = self.almas[-1]
                self.jan_hit.add(len(self.almas) - 1)
                if a["back"] is None:                            # a alma volta: a sua vida volta, a dele desce
                    vida[0] = min(vmax[0], vida[0] + a["d"])
                    vida[1] -= a["heal"]
                    a["back"] = t


d1.Urso = Roteiro
d1.__dict__["Urso"] = Roteiro


# =================================================================== 2. a luta de 2 fases
_lutar_ant = f7.RegrasArte.lutar
_DENTRO = [False]
_ULT2 = [None, None]


def _junta(r1, r2):
    if r2 is None:
        r = dict(r1)
        r.update({"fase": 1, "t1": r1["t"], "t2": 0.0, "r1": r1, "r2": None})
        return r
    r = dict(r2)
    r.update({"fase": 2, "t1": r1["t"], "t2": r2["t"], "t": r1["t"] + TURN[0] + r2["t"], "r1": r1, "r2": r2,
              "life_start_2": b10._V10[0]})
    return r


TURN = [float(ENTRE.get("turn_s_short", 1.0))]


def luta_inteira(R, jog, tatica, semente, registro=False):
    """A luta inteira: fase 1 (cacador) e, se venceu, fase 2 (demonio) com a vida que sobrou; o MESMO sorteio continua."""
    _DENTRO[0] = True
    own = not (isinstance(semente, int) and semente < 0 and semente in b10._RNG10)
    key = (-5000000 - semente) if own else semente
    if own:
        b10._RNG10[key] = random.Random(semente)
    v0 = b10._V10[0]
    try:
        r1 = _lutar_ant(R, jog, K1, tatica, key, registro)
        U1 = d1._ULT[0]
        U2 = None
        if not r1["win"]:
            r = _junta(r1, None)
        else:
            b10._V10[0] = min(1.0, r1["pct"][0] + float(ENTRE.get("heal", 0.0))) if ENTRE.get("carry_life", True) else 1.0
            r2 = _lutar_ant(R, jog, K2, tatica, key, registro)
            U2 = d1._ULT[0]
            r = _junta(r1, r2)
    finally:
        b10._V10[0] = v0
        _DENTRO[0] = False
        if own:
            b10._RNG10.pop(key, None)
    _ULT2[0], _ULT2[1] = U1, U2
    return r


def lutar10e2(self, jog, adv, tatica, semente, registro=False):
    if _DENTRO[0] or tuple(adv[:3]) != K2:
        return _lutar_ant(self, jog, adv, tatica, semente, registro)
    return luta_inteira(self, jog, tatica, semente, registro)


f7.RegrasArte.lutar = lutar10e2


def desafio_ok(r, U1, U2, qual=None):
    """Desafio raro (design §5). no_soul (o escolhido): vencer sem perder nenhuma alma = nenhum agarrao terminou com a alma presa
    (esquivado, ou solta na janela), com pelo menos 1 agarrao. no_grab: nenhum agarrao acertou (com >= 1). no_draw: nenhum saque acertou
    (com >= 1 aviso na fase 1)."""
    qual = qual or os.environ.get("SIM_10E2_DESAFIO", "ko_soul")
    if not r["win"] or U2 is None:
        return False
    if qual == "no_soul":
        return U2.agarroes >= 1 and all(a["back"] is not None for a in U2.almas)
    if qual == "no_grab":
        return U2.agarroes >= 1 and not U2.almas
    if qual == "no_draw":
        return bool(U1.avisos) and U1.saque_hits == 0
    if qual == "no_sign_hit":
        return U2.agarroes >= 1 and not U2.almas and U1.saque_hits == 0 and any(c == "paw" or c == "broken" for (_, _, c) in U1.avisos)
    if qual == "ko_soul":
        r2 = r["r2"]
        return bool(r2["ko"]) and any(a["t"] + 1e-9 < r2["t_ko"] <= a["t"] + U2.B["open_s"] + 1e-9 for a in U2.almas)
    if qual == "all_broken":
        return bool(U1.avisos) and all(c == "broken" for (_, _, c) in U1.avisos) and U2.agarroes >= 1 and all(a["back"] is not None for a in U2.almas)
    return False


DESAFIOS = ("no_soul", "no_grab", "no_draw", "no_sign_hit", "ko_soul", "all_broken")


def motivo(r, U1, U2):
    """Motivo da derrota (design §4): fase 1 -> draw (os saques fizeram >= 40% do dano dele) | hunter; fase 2 -> soul (ficou com
    pelo menos 1 alma) | demon."""
    if r["win"]:
        return ""
    if r["fase"] == 1:
        return "draw" if U1.dano_dele > 0 and U1.saque_dano >= 0.4 * U1.dano_dele else "hunter"
    return "soul" if any(a["back"] is None for a in U2.almas) else "demon"


# =================================================================== 3. o dono na escada, depois do mestre
_init_e1 = f8._init8


def _init10e2(quieto=True):
    _init_e1(quieto)
    R = f5.DADOS[0]
    R.opp = [o for o in R.opp if o["id"] != DONO_ID]
    if not ON4:
        return
    R.opp = R.opp + [{"id": DONO_ID, "strength": K2[0], "agility": K2[1], "endurance": K2[2], "location": "gym", "league": "secret",
                      "prize_money": DONO["prize_money"], "prize_fame": DONO["prize_fame"], "prep_days": DONO["prep_days"],
                      "belt": False, "profile": DONO.get("profile", "FORTE"), "passive": DONO["passive"]}]
    f5.CAL["prep"][DONO_ID] = int(DONO["prep_days"])


f8._init8 = _init10e2

OUT = os.environ.get("SIM_10E2_OUT", os.path.join(os.environ.get("TEMP", "."), "fase10e2_corridas"))
m10.OUT = OUT


def _rodar_linha(arte, k, n, K, s0):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(4, s0 + s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=d1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(m10.seq, tarefas, chunksize=1)


def sec_carreira():
    n = int(os.environ.get("SIM_N10D", "10"))
    K = int(os.environ.get("SIM_K10D", "24"))
    s0 = int(os.environ.get("SIM_10E2_S0", "0"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        res = _rodar_linha(a, k, n, K, s0)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s" % nome, flush=True)


def sec_juntar():
    os.makedirs(OUT, exist_ok=True)
    pastas = os.environ["SIM_10E2_JUNTA"].split(";")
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


def _por_jogador(info):
    info = sorted(info, key=lambda x: x["k"])
    tk = [c["k"] for c in info if c["templo"]]
    j = {"k0": tk[0] if tk else None, "templos": tk, "info": info}
    for nome, oid in (("urso", URSO_ID), ("prensa", CIB_ID), ("mestre", MESTRE_ID), ("dono", DONO_ID)):
        kw = next((c["k"] for c in info if any(s["opp"] == oid and s["win"] for s in c["sec"])), None)
        j[nome] = kw
        j["idas_" + nome] = len([x for x in tk if x <= kw]) if kw else None
        j["cal_" + nome] = (kw - tk[0] + 1) if kw else None
    return j


def _cel(v, nn):
    v2 = v + [99] * nn
    if not v2:
        return "-"
    return ("%s; %s" % (m10._n(med(v2)), m10._n(pct(v2, .9)))).replace("99", "nunca") + (" (nunca %d)" % nn if nn else "")


def sec_ritmo():
    C = m10.carregar()
    print("\n## Ritmo (%s). Idas = campanhas que chegam ao templo, contando a da vitoria; campanhas = de calendario, da 1a chegada ate a "
          "da vitoria, inclusivo (D2). Celula: mediana; p90 (nunca = chegou e nao venceu)" % OUT)
    print("| combinacao | jogadores | nunca chegou | mestre: idas | mestre: campanhas | DONO: idas | DONO: campanhas | dono na mesma ida do "
          "mestre | lutas / vitorias com o dono | passou | previa na 1a luta (med; p25) | min do mestre ao dono (med; max) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|")
    vets = {}
    for (a, k), res in sorted(C.items()):
        js = [_por_jogador(inf) for _, _, inf in res]
        chg = [j for j in js if j["k0"]]
        lin = "| %s | %d | %d |" % (NOME[(a, k)], len(js), len(js) - len(chg))
        for g in ("mestre", "dono"):
            iv = [j["idas_" + g] for j in chg if j["idas_" + g]]
            cv = [j["cal_" + g] for j in chg if j["cal_" + g]]
            nn = len(chg) - len(iv)
            lin += " %s | %s |" % (_cel(iv, nn), _cel(cv, nn))
        mesma = sum(1 for j in chg if j["idas_dono"] is not None and j["idas_dono"] == j["idas_mestre"])
        lu = w = pas = 0
        p1, dm, attrs = [], [], []
        for _, _, inf in res:
            first = True
            for c in sorted(inf, key=lambda x: x["k"]):
                if c["fim"] == "passou" and c["opp"] == DONO_ID:
                    pas += 1
                wm = next((s for s in c["sec"] if s["opp"] == MESTRE_ID and s["win"]), None)
                for s in c["sec"]:
                    if s["opp"] != DONO_ID:
                        continue
                    lu += 1
                    w += s["win"]
                    attrs.append(s["attr"])
                    if first:
                        p1.append(s["p"])
                        first = False
                    if s["win"] and wm:
                        dm.append((s["dt"] - wm["dt"]) / 60)
        vets["%s|%d" % (a, k)] = d1._vet_med(attrs) + [len(attrs)] if attrs else None
        lin += " %d de %d | %d / %d | %d | %s | %s |" % (
            mesma, len([j for j in chg if j["idas_mestre"]]), lu, w, pas,
            "%.0f%%; %.0f%%" % (100 * med(p1), 100 * pct(p1, 25)) if p1 else "-",
            "%s; %s" % (m10._n(med(dm)), m10._n(max(dm))) if dm else "-")
        print(lin, flush=True)
    with open(os.path.join(AQUI, "fase10e2_vetores.json"), "w", encoding="utf-8") as fh:
        json.dump(vets, fh, indent=1)
    print("- vetores gravados em tools/sim/fase10e2_vetores.json")
    print("\n## Campanhas ate o titulo, por jogador (inclusivo; x = nunca)")
    for (a, k), res in sorted(C.items()):
        js = [_por_jogador(inf) for _, _, inf in res]
        print("- %s: %s" % (NOME[(a, k)], ", ".join(str(j["cal_dono"]) if j["cal_dono"] else ("x" if j["k0"] else "-")
                                                    for j in sorted(js, key=lambda j: (j["cal_dono"] or 99)))))
    print("\n## Templo (estadias)")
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
    # tempo ate a 1a vitoria sobre o dono (criterio 6: diferenca entre combinacoes)
    print("\n## Tempo de jogo ate a 1a vitoria sobre o dono (min, mediana por combinacao; so quem venceu)")
    tt = {}
    for (a, k), res in sorted(C.items()):
        ts = []
        for recs, _, inf in res:
            for c in sorted(inf, key=lambda x: x["k"]):
                s = next((s for s in c["sec"] if s["opp"] == DONO_ID and s["win"]), None)
                if s:
                    r0 = next((r for r in recs if r["k"] == c["k"]), None)
                    if r0 is not None:
                        ts.append((r0.get("t_ini", 0.0) + (c["t0"] or 0.0) + s["dt"]) / 60)
                    break
        if ts:
            tt[(a, k)] = med(ts)
            print("- %s: %s min (%d)" % (NOME[(a, k)], m10._n(med(ts)), len(ts)))
    if tt:
        print("- diferenca (max/min - 1): %.0f%%" % (100 * (max(tt.values()) / min(tt.values()) - 1)))


# =================================================================== ancora
def sec_ancora():
    fonte = os.environ.get("SIM_10E2_FONTE", os.path.join(os.environ.get("TEMP", "."), "f10e1_v20"))
    dt = float(os.environ.get("SIM_10E2_ANC_S", "180"))
    out = {}
    print("\n## Ancora: vetor na 1a vitoria sobre o mestre + %.0f s (fonte %s)" % (dt, fonte))
    for f in sorted(os.listdir(fonte)):
        if not f.endswith(".json"):
            continue
        a, k = f[:-5].split("@")
        with open(os.path.join(fonte, f), encoding="utf-8") as fh:
            res = json.load(fh)
        vs = []
        for _, _, inf in res:
            for c in sorted(inf, key=lambda x: x["k"]):
                w = next((s for s in c["sec"] if s["opp"] == MESTRE_ID and s["win"]), None)
                if not w:
                    continue
                am = [q for q in c["am"] if q[0] >= w["dt"] + dt - 1e-6]
                if am:
                    vs.append(am[0][1:4])
                break
        out["%s|%s" % (a, k)] = d1._vet_med(vs) + [len(vs)] if vs else None
        if vs:
            print("- %s: %s (%d)" % (NOME[(a, int(k))], ", ".join("%.3g" % x for x in out["%s|%s" % (a, k)][:3]), len(vs)))
    with open(os.path.join(AQUI, "fase10e2_ancora.json"), "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=1)


# =================================================================== medidas de luta
def _vetores():
    nome = "fase10e2_vetores.json" if os.environ.get("SIM_10E2_VET", "luta") == "luta" else "fase10e2_ancora.json"
    p = os.path.join(AQUI, nome)
    if not os.path.exists(p):
        p = os.path.join(AQUI, "fase10e2_ancora.json")
    with open(p, encoding="utf-8") as fh:
        return json.load(fh)


def _luta_um(args):
    a, k, jog, n = args[:4]
    R = d1.regras(a, k, None)
    intro, outro = R.c["intro_seconds"], R.c["outro_seconds"]
    out = {}
    for t in R.tac_ids:
        z = {"win": 0, "w1": 0, "v1": [], "t1": [], "t2": [], "tela": [], "tela1": [], "s1": 0, "s2": 0, "n2": 0, "avisos": 0, "quebras": 0,
             "saques": 0, "saque_hits": 0, "agarroes": 0, "almas": 0, "voltas": 0, "lead1": 9.0, "lead2": 9.0, "prim1": [], "prim2": [],
             "ch": {q: 0 for q in DESAFIOS}, "mot": {}, "ko1": 0, "pontos1": 0, "fim2": {}, "jan1": 0, "jan1_hit": 0}
        for s in range(1, n + 1):
            r = R.lutar(jog, K2, t, 100000 + s)
            U1, U2 = _ULT2
            r1 = r["r1"]
            z["win"] += r["win"]
            fim1 = r1["t_ko"] if r1["ko"] and r1["t_ko"] is not None else r1["t"]
            z["s1"] += any(S < fim1 - 1e-9 for S in U1.inicios)
            z["avisos"] += len(U1.avisos)
            z["quebras"] += len(U1.quebras)
            z["saques"] += sum(1 for (S, T, c) in U1.avisos if c == "paw")
            z["saque_hits"] += U1.saque_hits
            for (S, T, c) in U1.avisos:
                z["lead1"] = min(z["lead1"], T - S)
            if U1.avisos:
                z["prim1"].append(U1.avisos[0][0])
            for i, q in enumerate(U1.quebras):
                if q + U1.B["open_s"] <= fim1 + 1e-9:
                    z["jan1"] += 1
                    z["jan1_hit"] += i in U1.jan_hit
            z["t1"].append(r1["t"])
            if r1["win"]:
                z["w1"] += 1
                z["v1"].append(r1["pct"][0])
                z["ko1"] += bool(r1["ko"])
                z["pontos1"] += not r1["ko"]
                r2 = r["r2"]
                z["n2"] += 1
                fim2 = r2["t_ko"] if r2["ko"] and r2["t_ko"] is not None else r2["t"]
                z["s2"] += any(S < fim2 - 1e-9 for S in U2.inicios)
                z["t2"].append(r2["t"])
                z["agarroes"] += U2.agarroes
                z["almas"] += len(U2.almas)
                z["voltas"] += sum(1 for x in U2.almas if x["back"] is not None)
                for (S, T, c) in U2.avisos:
                    z["lead2"] = min(z["lead2"], T - S)
                if U2.avisos:
                    z["prim2"].append(U2.avisos[0][0])
                fm = d1.FIM.get(r2.get("metodo"), r2.get("metodo"))
                z["fim2"][fm] = z["fim2"].get(fm, 0) + 1
                z["tela"].append(intro + r1["t"] + float(ENTRE["turn_s"]) + r2["t"] + outro)
            else:
                z["tela1"].append(intro + r1["t"] + outro)
            for q in DESAFIOS:
                z["ch"][q] += desafio_ok(r, U1, U2, q)
            mo = motivo(r, U1, U2)
            if mo:
                z["mot"][mo] = z["mot"].get(mo, 0) + 1
        out[t] = z
    return args, out


def _resumo(out, n):
    T = ("aggressive", "defensive", "counter")
    ws = [out[t]["win"] / n for t in T]
    bt = T[max(range(3), key=lambda i: ws[i])]
    return ws, bt


def sec_calib():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10E2_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10E2_N", "200"))
    T = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, f) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k)) for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, T, chunksize=1)
    print("## calib cacador %.3g/%.3g/%.3g  demonio %.3g/%.3g/%.3g  R1 %s  R2 %s" % (
        *K1, *K2, os.environ.get("SIM_10E2_R1", "-"), os.environ.get("SIM_10E2_R2", "-")))
    for (tk, out) in res:
        ws, bt = _resumo(out, n)
        z = out[bt]
        print("%-20s x%.2f  A/D/C %3.0f %3.0f %3.0f (d %2.0f) | melhor: f1 %3.0f%% v1 %.2f  f2|1 %3.0f%%  avisos %.1f cort %.1f saq %.1f acert %.1f "
              "| agarr %.1f almas %.2f voltas %.2f | t1 %.1f t2 %.1f tela %.1f/%.1f | ko1 %.0f%% | ch %.0f%%" % (
                  NOME[(tk[0], tk[1])], tk[4], *[100 * w for w in ws], 100 * (max(ws) - min(ws)),
                  100 * z["w1"] / n, med(z["v1"]) if z["v1"] else 0, 100 * z["win"] / max(1, z["w1"]),
                  z["avisos"] / n, z["quebras"] / n, z["saques"] / n, z["saque_hits"] / n,
                  z["agarroes"] / max(1, z["n2"]), z["almas"] / max(1, z["n2"]), z["voltas"] / max(1, z["n2"]),
                  med(z["t1"]), med(z["t2"]) if z["t2"] else 0, med(z["tela"]) if z["tela"] else 0, max(z["tela"]) if z["tela"] else 0,
                  100 * z["ko1"] / max(1, z["w1"]), 100 * max(out[t]["ch"]["no_soul"] for t in out) / n), flush=True)


def sec_luta():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10E2_LFAT", "0.85,1.0").split(",")]
    n = int(os.environ.get("SIM_10E2_N", "300"))
    T = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, f) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k)) for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, T, chunksize=1)
    print("\n## Luta no vetor mediano (%d sementes). Cacador %.3g/%.3g/%.3g; demonio %.3g/%.3g/%.3g" % (n, *K1, *K2))
    print("| combinacao | vetor | Agr / Def / Con (melhor - pior) | fase 1 (melhor) | vida ao fim da fase 1 (med) | fase 2 dado a 1 | "
          "K.O. na fase 1 / pontos | motivo da derrota (melhor) |")
    print("|---|---|---|---|---|---|---|---|")
    for (tk, out) in res:
        ws, bt = _resumo(out, n)
        z = out[bt]
        tm = sum(z["mot"].values()) or 1
        print("| %s | x%.2f | %.0f / %.0f / %.0f (%.0f) | %.0f%% | %.0f%% | %.0f%% | %d / %d | %s |" % (
            NOME[(tk[0], tk[1])], tk[4], *[100 * w for w in ws], 100 * (max(ws) - min(ws)), 100 * z["w1"] / n,
            100 * med(z["v1"]) if z["v1"] else 0, 100 * z["win"] / max(1, z["w1"]), z["ko1"], z["pontos1"],
            ", ".join("%s %.0f%%" % (x, 100 * y / tm) for x, y in sorted(z["mot"].items(), key=lambda q: -q[1])) or "-"), flush=True)
    print("\n## Sinais, saque e almas (todas as taticas juntas)")
    print("| combinacao | vetor | sinal fase 1 | sinal fase 2 | aviso -> golpe (min f1; f2) | 1o aviso f1 (med; max) | 1o aviso f2 (med; max) | "
          "avisos f1 / cortados / saques / saques que acertam (por luta) | janelas do corte com golpe seu | agarroes / almas / voltaram "
          "(por fase 2) | fase 1 (min; med; max s) | fase 2 (min; med; max) | tela total (med; max) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    for (tk, out) in res:
        tot = {}
        for t in out:
            for key, v in out[t].items():
                if isinstance(v, (int, float)) and key not in ("lead1", "lead2"):
                    tot[key] = tot.get(key, 0) + v
                elif isinstance(v, list):
                    tot.setdefault(key, []).extend(v)
        nn = 3 * n
        n2 = max(1, tot["n2"])
        print("| %s | x%.2f | %.0f%% | %.0f%% | %.2f; %.2f | %.1f; %.1f | %.1f; %.1f | %.1f / %.1f / %.1f / %.1f | %.0f%% | %.1f / %.2f / %.2f | "
              "%.1f; %.1f; %.1f | %.1f; %.1f; %.1f | %.1f; %.1f |" % (
                  NOME[(tk[0], tk[1])], tk[4], 100 * tot["s1"] / nn, 100 * tot["s2"] / n2,
                  min(out[t]["lead1"] for t in out), min(out[t]["lead2"] for t in out),
                  med(tot["prim1"]), max(tot["prim1"]), med(tot["prim2"]) if tot["prim2"] else 0, max(tot["prim2"]) if tot["prim2"] else 0,
                  tot["avisos"] / nn, tot["quebras"] / nn, tot["saques"] / nn, tot["saque_hits"] / nn,
                  100 * tot["jan1_hit"] / max(1, tot["jan1"]),
                  tot["agarroes"] / n2, tot["almas"] / n2, tot["voltas"] / n2,
                  min(tot["t1"]), med(tot["t1"]), max(tot["t1"]), min(tot["t2"]), med(tot["t2"]), max(tot["t2"]),
                  med(tot["tela"]), max(tot["tela"])), flush=True)


def sec_desafio():
    V = _vetores()
    fats = [float(x) for x in os.environ.get("SIM_10E2_LFAT", "0.85,1.0,1.15").split(",")]
    n = int(os.environ.get("SIM_10E2_N", "400"))
    T = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), n, f) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k)) for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, T, chunksize=1)
    print("\n## Desafio raro (%d sementes; melhor tatica para o desafio)" % n)
    print("| combinacao | vetor | %s | vitoria (melhor) |" % " | ".join(DESAFIOS))
    print("|---|---|" + "---|" * (len(DESAFIOS) + 1))
    for (tk, out) in res:
        ws, bt = _resumo(out, n)
        print("| %s | x%.2f | %s | %.0f%% |" % (
            NOME[(tk[0], tk[1])], tk[4], " | ".join("%.1f%%" % (100 * max(out[t]["ch"][q] for t in out) / n) for q in DESAFIOS),
            100 * max(ws)), flush=True)


def _honesta_um(args):
    a, k, jog, nh = args
    R = d1.regras(a, k, None)
    out = []
    for t in R.tac_ids:
        prev = sum(R.lutar(jog, K2, t, s)["win"] for s in range(1, 201)) / 200
        real = sum(R.lutar(jog, K2, t, 500000 + s)["win"] for s in range(nh)) / nh
        out.append((t, prev, real))
    return out


def sec_honesta():
    V = _vetores()
    nh = int(os.environ.get("SIM_10E2_NH", "1000"))
    fats = [float(x) for x in os.environ.get("SIM_10E2_HFAT", "0.7,0.85,1.0,1.15,1.3").split(",")]
    T = [(a, k, tuple(x * f for x in V["%s|%d" % (a, k)][:3]), nh) for (a, k) in d1._combos() if V.get("%s|%d" % (a, k)) for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_honesta_um, T, chunksize=1)
    difs, pior = [], (0.0, "")
    for out, tk in zip(res, T):
        for t, p, r in out:
            d = abs(p - r) * 100
            difs.append(d)
            if d > pior[0]:
                pior = (d, "%s x%.2f %s: previa %.1f%%, real %.1f%%" % (NOME[(tk[0], tk[1])], tk[2][0] / V["%s|%d" % (tk[0], tk[1])][0],
                                                                         t, 100 * p, 100 * r))
    print("\n## Previa (200) x real (%d), %d pontos" % (nh, len(difs)))
    print("- media %.1f pontos; p90 %.1f; pior %.1f (%s). Meta: <= 5" % (sum(difs) / len(difs), pct(difs, .9), pior[0], pior[1]))


# =================================================================== exportar
def _fase(r, U):
    evs = []
    for e in r["ev"]:
        if e.get("who") == -1:
            evs.append([round(e["t"], 9), -1, "sheet_on", e.get("until", 0.0)])
        else:
            evs.append([e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0), e.get("life_after", 0.0),
                        e.get("finish", "")])
    return {"win": r["win"], "ko": r["ko"], "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0, "t_end": r["t"],
            "pct_player": r["pct"][0], "pct_opponent": r["pct"][1], "vmax": list(r["vmax"]), "finish": d1.FIM.get(r["metodo"], r["metodo"]),
            "bear_moves": [[t, cur] for (t, cur) in U.log], "warnings": [[S, T, c] for (S, T, c) in U.avisos],
            "breaks": list(U.quebras), "windows_hit": sorted(U.jan_hit), "draw_hits": U.saque_hits,
            "souls": [[x["t"], x["d"], x["heal"], x["back"] if x["back"] is not None else -1.0] for x in U.almas], "grabs": U.agarroes,
            "counters_dropped": U.pulos, "events": evs}


def _caso(R, jog, tat, semente, rotulo):
    g = d1.Gravador(semente)
    b10._RNG10[-999] = g
    try:
        r = R.lutar(jog, K2, tat, -999, True)
    finally:
        b10._RNG10.pop(-999, None)
    U1, U2 = _ULT2
    return {"label": rotulo, "player": list(jog), "tactic": tat, "player_passive": copy.deepcopy(R.pas),
            "draws": list(g.sorteados), "win": r["win"], "phase_end": r["fase"],
            "life_start_2": r.get("life_start_2", -1.0), "pct_player": r["pct"][0],
            "challenge": desafio_ok(r, U1, U2), "defeat_reason": motivo(r, U1, U2),
            "phase1": _fase(r["r1"], U1), "phase2": _fase(r["r2"], U2) if r["r2"] is not None else None}


def sec_exportar():
    V = _vetores()
    casos = []
    rng = random.Random(10052)
    for (a, k) in f8.COMBOS:
        v = V.get("%s|%d" % (a, k))
        for i in range(16):
            R = d1.regras(a, k, None)
            fat = rng.uniform(0.5, 1.6)
            w = [rng.random() + 0.4 for _ in range(3)]
            s = sum(w)
            jog = tuple(v[j] * fat * 3 * w[j] / s for j in range(3))
            casos.append(_caso(R, jog, R.tac_ids[i % 3], 8200 + 37 * i + len(casos), "%s_%d_%d" % (a, k, i)))
    for (a, k) in (("bjj", 2), ("muay_thai", 2)):
        v = V.get("%s|%d" % (a, k))
        for i in range(2):
            R = d1.regras(a, k, None)
            jog = tuple(x * (0.9 + 0.2 * i) for x in v[:3])
            casos.append(_caso(R, jog, R.tac_ids[i % 3], 9400 + i, "extra_%s_%d" % (a, i)))
    B1 = DONO["phase1"]["passive"]["bear"]
    B2 = DONO["passive"]["bear"]
    exatos = {"_doc": "Fase 10e2 (docs/fases/fase10e2-design.md). Gerado por tools/sim/fase10e2_sim.py exportar. Cada caso = a luta inteira "
                      "contra o dono do torneio: fase 1 (cacador, roteiro draw) e, se venceu, fase 2 (demonio, roteiro soul) com "
                      "life0 = pct_player da fase 1 (+ heal) e a MESMA lista de sorteios continuando (draws = fase 1 seguida da fase 2; "
                      "4 por ataque, como sempre). warnings = [S, T, paw|broken|lost]; breaks = inicio de cada janela do duelo cortado; "
                      "souls = [t, vida tirada, cura dele, t da volta ou -1].",
              "phase1_opp": list(K1), "phase2_opp": list(K2), "phase1_bear": B1, "phase2_bear": B2, "between": ENTRE,
              "combat": f5.DADOS[0].c, "cases": casos}
    p = os.path.join(RAIZ, "tests", "data", "fase10e2_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(exatos, fh, indent=0)
    fins = {}
    for c in casos:
        ph = c["phase2"] or c["phase1"]
        fins[ph["finish"]] = fins.get(ph["finish"], 0) + 1
    print("- %d casos gravados em %s; vitorias %d; chegam a fase 2 %d; fins %s; cortes %d; saques que acertam %d; almas %d (voltaram %d); "
          "desafio %d; motivos %s" % (
              len(casos), p, sum(c["win"] for c in casos), sum(1 for c in casos if c["phase2"]), fins,
              sum(len(c["phase1"]["breaks"]) for c in casos), sum(c["phase1"]["draw_hits"] for c in casos),
              sum(len(c["phase2"]["souls"]) for c in casos if c["phase2"]),
              sum(1 for c in casos if c["phase2"] for s in c["phase2"]["souls"] if s[3] >= 0), sum(c["challenge"] for c in casos),
              {m: sum(1 for c in casos if c["defeat_reason"] == m) for m in ("draw", "hunter", "soul", "demon")}))


def main():
    for s in sys.argv[1:] or ["calib"]:
        {"ancora": sec_ancora, "calib": sec_calib, "carreira": sec_carreira, "juntar": sec_juntar, "ritmo": sec_ritmo,
         "luta": sec_luta, "honesta": sec_honesta, "desafio": sec_desafio, "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
