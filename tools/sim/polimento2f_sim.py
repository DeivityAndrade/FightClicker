"""Simulacao do Polimento 2f: PEGADA (Jiu-jitsu), na vaga de treino do sorteio (slot "train", como o Aparador e o Na Medida).

Design: docs/fases/polimento2f-design.md. Valores: data/minigames.json (blocos "pegada", "invite.kinds.pegada", "invite.draw.kinds.pegada").
Reaproveita polimento2d_sim.py (sorteio com vagas, ritmo) e polimento2c_sim.py (semente, corrida da 8b4).

Rodar (nao ha python no PATH):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento2f_sim.py [secao ...]
Regra-chave: o encaixe FOGE DA SUA FAIXA (alvo a min_shift do centro da faixa na hora do movimento) e so enche depois de grip_s
seguidos dentro; e isso que deixa "segurar sempre", "soltar sempre" e o pisca-pisca no piso.
Secoes: pegada (perfis x nivel, partidas seguintes), qa (1a partida da vida: robo do QA e perfis; criterio 1 e "vence >= 1 rodada"),
        afobados (anti "clica em tudo": segurar sempre, soltar sempre, ritmo fixo (varredura), aleatorio, afobado),
        duracao (s da partida, do VAI ao fim, e da tela inteira), sorteio (JJ x main), ritmo, casos (casos exatos do design),
        teto (corrida da 8b4 com a Pegada no JJ; SIM_P2F_TETO=1).
Alavancas: SIM_NA (partidas por celula; 400), SIM_NQ (jogadores do QA; 2000), SIM_NF (jogadores do teto; 24), SIM_COMBOS, SIM_TETO_VARS.
"""
import math
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

import polimento2c_sim as p2c  # noqa: E402  (carrega o minigames.json)
import polimento2d_sim as p2d  # noqa: E402  (sorteio com vagas)

MG = p2c.MG
G = MG["pegada"]
DRAW = MG["invite"]["draw"]
PASSO = 0.02
EPS = 1e-9


# =================================================================== logica da Pegada (referencia exata do PegadaLogica)
def centro_de(u, ant):
    """Alvo do encaixe em [m_min, m_max] a pelo menos min_shift do anterior (ant None = sem restricao).
    Mapeia u (0..1) no comprimento livre, da esquerda (baixo) para a direita (cima). Igual ao centro_de do Na Medida."""
    lo, hi, s = G["m_min"], G["m_max"], G["min_shift"]
    if ant is None:
        return lo + u * (hi - lo)
    a1, b1 = lo, min(hi, ant - s)
    a2, b2 = max(lo, ant + s), hi
    l1, l2 = max(0.0, b1 - a1), max(0.0, b2 - a2)
    if l1 + l2 <= EPS:
        return lo + u * (hi - lo)
    x = u * (l1 + l2)
    return a1 + x if x < l1 else a2 + (x - l1)


def movimentos_de(rng):
    """moves_drawn movimentos do encaixe [{ut, ud, ux}]. 3 sorteios por movimento, sempre nesta ordem:
    u_t (para onde ele foge: o alvo sai na hora do movimento, centro_de(u_t, centro da SUA faixa), longe dela),
    u_d (fracao da espera parada), u_x (escapada?)."""
    seq = []
    for _ in range(int(G["moves_drawn"])):
        ut, ud, ux = rng.random(), rng.random(), rng.random()
        seq.append({"ut": ut, "ud": ud, "ux": ux})
    return seq


class Pegada:
    def __init__(self, nivel, seq, primeira_vez=False):
        self.nivel = max(0, min(nivel, len(G["levels"]) - 1))
        self.L = G["levels"][self.nivel]
        self.seq = seq
        self.primeira = primeira_vez
        self.slow = G["first_time"]["slow_mult"] if primeira_vez else 1.0
        self.h = self.L["band_h"]
        self.fase = "contagem"        # contagem | jogando | intervalo | fim
        self.contagem = G["countdown_s"]
        self.intervalo = 0.0
        self.rodada = 1
        self.relogio = 0.0            # tempo da rodada
        self.t = 0.0                  # tempo de jogo (sem contagem e intervalos)
        self.segurando = False
        # encaixe
        self.m = G["aula"]["center"]
        self.m_estado = "aula"        # aula | indo | parado
        self.m_ate = G["aula"]["hold_s"]   # fim da aula / da espera (em relogio da rodada 1 na aula; em t depois)
        self.indice = 0               # movimentos ja comecados
        self.mov = None               # {alvo, vel}
        # faixa (y = pe da faixa)
        self.y = 0.0
        self.v = 0.0
        self._centrar_faixa()
        # posicao
        self.pos = 0                  # 0 guarda, 1 passagem, 2 montada
        self.barra = G["start_fill"]
        self.firme = 0.0
        self.momento = "luta"         # luta | passou | raspou
        self.ate = 0.0
        # placar
        self.vitorias = self.derrotas = 0
        self.melhor_rod = [0] * int(G["rounds"])
        self.resultado_rod = [""] * int(G["rounds"])   # "sua" | "dele" | ""
        self.subidas = self.raspadas = self.finalizacoes = self.escapadas = 0
        self.dentro_s = 0.0
        self.firme = 0.0              # s seguidos com o encaixe dentro da faixa
        self.saiu = False
        self.eventos = []
        self.t_eventos = []

    # ---- leitura
    def vel_m(self, dart):
        v = self.L["speed"] * G["pos_speed"][min(self.pos, len(G["pos_speed"]) - 1)] / self.slow
        return v * (G["dart_mult"] if dart else 1.0)

    def centro(self):
        return self.y + self.h / 2

    def dentro(self):
        return abs(self.m - self.centro()) <= self.h / 2 + EPS

    def pontos(self):
        return sum(self.melhor_rod)

    def venceu(self):
        return self.vitorias >= int(G["wins_needed"])

    def nota(self):
        fl = G["reward"]["floor"]
        return fl + (1 - fl) * min(1.0, self.pontos() / G["goal"])

    def _ev(self, e):
        self.eventos.append(e)
        self.t_eventos.append((self.t, e))

    def _centrar_faixa(self):
        self.y = min(max(self.m - self.h / 2, 0.0), 1.0 - self.h)
        self.v = 0.0

    # ---- entrada
    def segurar(self, sim):
        self.segurando = bool(sim)

    def sair(self):
        if self.fase != "fim":
            self.saiu = True
            self.fase = "fim"

    # ---- encaixe
    def _proximo_mov(self):
        g = self.seq[self.indice % len(self.seq)]
        dart = g["ux"] < self.L["dart_chance"]
        # ELE FOGE DA SUA FAIXA: o alvo fica a pelo menos min_shift do centro da faixa neste instante
        self.mov = {"alvo": centro_de(g["ut"], self.centro()), "dart": dart, "ud": g["ud"]}
        self.indice += 1
        self.m_estado = "indo"
        if dart:
            self.escapadas += 1
            self._ev("escapada")

    def _mover_encaixe(self):
        if self.m_estado == "aula":
            if self.t >= self.m_ate - EPS:
                self._proximo_mov()
            else:
                return
        if self.m_estado == "parado":
            if self.t >= self.m_ate - EPS:
                self._proximo_mov()
            else:
                return
        # indo
        a = self.mov["alvo"]
        d = self.vel_m(self.mov["dart"]) * PASSO
        if abs(a - self.m) <= d + EPS:
            self.m = a
            self.m_estado = "parado"
            dw = self.L["dwell_min"] + self.mov["ud"] * (self.L["dwell_max"] - self.L["dwell_min"])
            self.m_ate = self.t + dw * self.slow
        else:
            self.m += d if a > self.m else -d

    def _mover_faixa(self):
        if self.segurando:
            self.v = min(self.v + G["up_acc"] * PASSO, G["v_max"])
        else:
            self.v = max(self.v - G["down_acc"] * PASSO, -G["v_max"])
        self.y += self.v * PASSO
        if self.y < 0.0:
            self.y, self.v = 0.0, 0.0
        elif self.y > 1.0 - self.h:
            self.y, self.v = 1.0 - self.h, 0.0

    # ---- rodadas
    def _fim_rodada(self, dono):
        r = self.rodada - 1
        self.resultado_rod[r] = dono
        if dono == "sua":
            self.vitorias += 1
            self.melhor_rod[r] = int(G["positions"])
        else:
            self.derrotas += 1
        self._ev("rodada_" + dono)
        need = int(G["wins_needed"])
        if self.vitorias >= need or self.derrotas >= need or self.rodada >= int(G["rounds"]):
            self.fase = "fim"
            self._ev("fim")
            return
        self.rodada += 1
        self.relogio = 0.0
        self.fase = "intervalo"
        self.intervalo = G["break_s"]
        self.pos = 0
        self.barra = G["start_fill"]
        self.firme = 0.0
        self.momento = "luta"
        self.segurando = False
        self.y, self.v = 0.0, 0.0           # rodada nova: a faixa comeca no pe da barra (so a aula comeca em volta do encaixe)
        self._mexer_ja(self.t)

    def _mexer_ja(self, quando):
        """Depois de toda mudanca de posicao (subiu, raspou, rodada nova) o encaixe sai do lugar: o proximo movimento comeca
        em `quando` (fim da pausa), sem a espera parada. Um movimento ja em curso continua (ele ja esta saindo)."""
        if self.m_estado == "indo":
            return
        self.m_estado = "parado"           # tambem acaba a aula (a aula e so a 1a posicao)
        self.m_ate = quando

    def passo1(self):
        if self.fase == "fim":
            return
        if self.fase == "contagem":
            self.contagem -= PASSO
            if self.contagem <= EPS:
                self.fase = "jogando"
            return
        if self.fase == "intervalo":
            self.intervalo -= PASSO
            if self.intervalo <= EPS:
                self.fase = "jogando"
            return
        self.t += PASSO
        self.relogio += PASSO
        if self.relogio >= G["round_s"] - EPS:
            self._ev("tempo")
            self._fim_rodada("dele")
            return
        if self.momento in ("passou", "raspou"):
            if self.t >= self.ate - EPS:
                self.momento = "luta"
            return                                     # tudo parado na pausa (anim da passagem / da raspada)
        self._mover_encaixe()
        self._mover_faixa()
        if self.dentro():
            self.dentro_s += PASSO
            self.firme += PASSO
            if self.firme >= G.get("grip_s", 0.0) - EPS:      # so enche depois de grip_s seguidos dentro (encaixou)
                self.barra += PASSO / G["fill_s"]
        else:
            self.firme = 0.0
            self.barra -= PASSO / G["drain_s"]
        if self.barra >= 1.0 - EPS:
            self.pos += 1
            self.subidas += 1
            r = self.rodada - 1
            if self.pos >= int(G["positions"]):
                self.finalizacoes += 1
                self._ev("finalizou")
                self._fim_rodada("sua")
                return
            self.melhor_rod[r] = max(self.melhor_rod[r], self.pos)
            self.barra = G["start_fill"]
            self.firme = 0.0
            self.momento = "passou"
            self.ate = self.t + G["pass_s"]
            self.v = 0.0
            self._mexer_ja(self.ate)
            self._ev("subiu")
        elif self.barra <= EPS:
            self.raspadas += 1
            self.pos = max(0, self.pos - 1)
            self.barra = G["start_fill"]
            self.firme = 0.0
            self.momento = "raspou"
            self.ate = self.t + G["sweep_s"]
            self.v = 0.0
            self._mexer_ja(self.ate)
            self._ev("raspou")


# =================================================================== robos
# Modelo de controle (rastreamento): o robo ve o encaixe com atraso `reac` (s) e mede a velocidade dele nesse instante; ve a propria
# faixa com metade do atraso. Quer que a faixa ande na velocidade v_des = pred x vel. do encaixe + kp x (alvo - centro da faixa), com
# alvo = encaixe visto + pred x vel x reac + erro de leitura (normal sigma, sorteado a cada 0,25 s). Segura se a faixa esta mais
# lenta (para cima) que v_des. Troca de estado no maximo a cada `toque` s. Lapso: chance por segundo de travar a mao por `lapso_s`.
PERFIS = {
    "parado":    None,                                   # = "soltar sempre"
    "segurar":   {"fixo": True},                         # segura sempre
    "afobado":   {"ritmo": (0.07, 0.08)},                # martela: aperta 0,07 s, solta 0,08 s, sem olhar
    "aleatorio": {"aleat": (0.10, 1.00)},                # segura/solta por tempos sorteados de 0,1 a 1,0 s, sem olhar
    "distraido": {"reac": 0.34, "sigma": 0.06, "pred": 0.3, "kp": 2.5, "toque": 0.10, "lapso": 0.35, "lapso_s": 0.45},
    "novato":    {"reac": 0.30, "sigma": 0.05, "pred": 0.4, "kp": 2.8, "toque": 0.09, "lapso": 0.18, "lapso_s": 0.40},
    "medio":     {"reac": 0.25, "sigma": 0.04, "pred": 0.6, "kp": 3.0, "toque": 0.08, "lapso": 0.10, "lapso_s": 0.35},
    "bom":       {"reac": 0.20, "sigma": 0.03, "pred": 0.8, "kp": 3.5, "toque": 0.07, "lapso": 0.04, "lapso_s": 0.30},
    "perfeito":  {"reac": 0.14, "sigma": 0.00, "pred": 1.0, "kp": 4.0, "toque": 0.06, "lapso": 0.00, "lapso_s": 0.0},
    "qa":        {"reac": 0.22, "sigma": 0.03, "pred": 0.7, "kp": 3.2, "toque": 0.08, "lapso": 0.00, "lapso_s": 0.0},
}


def jogar(nivel, perfil, semente, primeira=False, seq=None, ritmo=None, hist_t=False):
    """ritmo = (s apertado, s solto) para o perfil 'ritmo' (pisca-pisca em ritmo fixo, comecando apertado no VAI)."""
    rng = random.Random(semente)
    j = Pegada(nivel, seq or movimentos_de(rng), primeira)
    P = PERFIS.get(perfil) if perfil != "ritmo" else {"ritmo": ritmo}
    rr = random.Random(semente * 31 + 7)
    hist = []                 # (m, centro, v) por passo de jogo, para o atraso
    ruido, ruido_ate = 0.0, -1.0
    prox_troca = 0.0
    lapso_ate = -1.0
    ciclo0 = None
    while j.fase != "fim":
        if P is not None and j.fase == "jogando":
            if "fixo" in P:
                j.segurar(True)
            elif "ritmo" in P:
                a, b = P["ritmo"]
                if ciclo0 is None:
                    ciclo0 = j.t
                fase_c = (j.t - ciclo0) % (a + b)
                j.segurar(fase_c < a - EPS)
            elif "aleat" in P:
                if j.t >= prox_troca - EPS:
                    j.segurar(not j.segurando)
                    prox_troca = j.t + rr.uniform(*P["aleat"])
            else:
                hist.append((j.m, j.centro(), j.v))
                if j.t < lapso_ate:
                    pass
                elif P["lapso"] > 0 and rr.random() < P["lapso"] * PASSO:
                    lapso_ate = j.t + P["lapso_s"]
                elif j.t >= prox_troca - EPS:
                    k = int(round(P["reac"] / PASSO))
                    i = max(0, len(hist) - 1 - k)
                    m, c, v = hist[i]
                    i2 = max(0, i - 5)
                    vm = (hist[i][0] - hist[i2][0]) / (PASSO * max(1, i - i2))
                    if j.t >= ruido_ate:
                        ruido = rr.gauss(0, P["sigma"]) if P["sigma"] > 0 else 0.0
                        ruido_ate = j.t + 0.25
                    alvo = m + P["pred"] * vm * P["reac"] + ruido
                    # a faixa: o robo sente a propria mao sem atraso de leitura (so de reacao a metade)
                    kc = max(0, len(hist) - 1 - k // 2)
                    _, c2, v2 = hist[kc]
                    v_des = P["pred"] * vm + P["kp"] * (alvo - c2)
                    quer = v2 < v_des
                    if quer != j.segurando:
                        j.segurar(quer)
                        prox_troca = j.t + P["toque"]
        elif j.fase != "jogando":
            hist = []
            ciclo0 = None if j.fase == "intervalo" else ciclo0
        j.passo1()
    return j


def med(xs):
    return sum(xs) / len(xs) if xs else 0.0


def resumo(r):
    return "%.2f / %.1f / %.1f / %.0f%% / %.0f%% / %.0f%%" % (
        med([x.vitorias for x in r]), med([x.raspadas for x in r]), med([x.pontos() for x in r]),
        100 * med([x.vitorias >= 1 for x in r]), 100 * med([x.venceu() for x in r]), 100 * med([x.nota() for x in r]))


# =================================================================== secoes
TODOS = ["parado", "segurar", "afobado", "aleatorio", "distraido", "novato", "medio", "bom", "perfeito"]


def sec_pegada(n):
    print("\n## Pegada (partidas seguintes): rodadas vencidas / raspadas / pontos / vence >= 1 rodada / META / nota, %d partidas" % n)
    print("| perfil | nivel 0 | nivel 2 | nivel 3 | nivel 5 |")
    print("|---|---|---|---|---|")
    for p in TODOS:
        cel = [resumo([jogar(lv, p, 5000 + s) for s in range(n)]) for lv in (0, 2, 3, 5)]
        print("| %s | %s |" % (p, " | ".join(cel)), flush=True)
    print("\n## Medio, partidas seguintes, niveis 0 a 5: vence >= 1 rodada / META / nota / tempo dentro da faixa")
    for lv in range(6):
        r = [jogar(lv, "medio", 5000 + s) for s in range(n)]
        print("- nivel %d: >=1 rodada %.0f%%, META %.0f%%, nota %.0f%%, dentro %.0f%% do tempo de jogo" % (
            lv, 100 * med([x.vitorias >= 1 for x in r]), 100 * med([x.venceu() for x in r]), 100 * med([x.nota() for x in r]),
            100 * med([x.dentro_s / max(x.t, EPS) for x in r])), flush=True)


def t_primeira_subida(j):
    for t, e in j.t_eventos:
        if e in ("subiu", "finalizou"):
            return t
    return None


def sec_qa(n):
    print("\n## 1a partida da vida (primeira_vez), %d jogadores por linha" % n)
    print("| perfil | nivel | vence >= 1 rodada | META | rodadas | aula (1a posicao sem raspar) | 1a subida (s depois do VAI) | raspadas | pontos | nota |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for p in ("qa", "novato", "medio", "distraido"):
        for lv in (0, 2, 5):
            r = [jogar(lv, p, 90000 + s, primeira=True) for s in range(n)]
            aula = med([1.0 if (x.t_eventos and [e for _, e in x.t_eventos if e in ("subiu", "raspou", "finalizou", "tempo")][:1] == ["subiu"]) else 0.0 for x in r])
            t1 = [t_primeira_subida(x) for x in r]
            t1 = [t for t in t1 if t is not None]
            print("| %s | %d | %.1f%% | %.0f%% | %.2f | %.1f%% | %.2f | %.1f | %.1f | %.0f%% |" % (
                p, lv, 100 * med([x.vitorias >= 1 for x in r]), 100 * med([x.venceu() for x in r]), med([x.vitorias for x in r]),
                100 * aula, med(t1), med([x.raspadas for x in r]), med([x.pontos() for x in r]), 100 * med([x.nota() for x in r])), flush=True)


RITMOS = [(a, b) for a in (0.08, 0.1, 0.12, 0.15, 0.2, 0.3, 0.5, 0.8) for b in (0.08, 0.1, 0.12, 0.15, 0.2, 0.3, 0.5, 0.8)]


def sec_afobados(n):
    print("\n## Anti 'clica em tudo' (%d partidas por celula, partidas seguintes e 1a vez): rodadas / raspadas / pontos / >= 1 rodada / META / nota" % n)
    for prim in (False, True):
        for p in ("parado", "segurar", "afobado", "aleatorio"):
            cel = []
            for lv in (0, 2, 5):
                r = [jogar(lv, p, 7000 + s, primeira=prim) for s in range(n)]
                cel.append("n%d %s (max %d rodadas)" % (lv, resumo(r), max(x.vitorias for x in r)))
            print("- %s%s: %s" % (p, " (1a vez)" if prim else "", "; ".join(cel)), flush=True)
    print("\n## Ritmo fixo (pisca-pisca): %d ritmos (apertado s, solto s) de 0,08 a 0,8 s; %d partidas cada; o PIOR de todos" % (len(RITMOS), n // 4))
    for prim in (False, True):
        for lv in (0, 5):
            pior = None
            tot_r = 0
            for rt in RITMOS:
                r = [jogar(lv, "ritmo", 7000 + s, primeira=prim, ritmo=rt) for s in range(n // 4)]
                v = med([x.vitorias >= 1 for x in r])
                tot_r += sum(x.vitorias for x in r)
                cand = (v, med([x.nota() for x in r]), rt, med([x.venceu() for x in r]), max(x.vitorias for x in r))
                if pior is None or cand[:2] > pior[:2]:
                    pior = cand
            print("- ritmo fixo%s, nivel %d: pior ritmo %s: >= 1 rodada %.1f%%, nota %.0f%%, META %.1f%%, max %d rodadas; rodadas vencidas em todos os ritmos: %d" % (
                " (1a vez)" if prim else "", lv, pior[2], 100 * pior[0], 100 * pior[1], 100 * pior[3], pior[4], tot_r), flush=True)


def sec_duracao(n):
    print("\n## Duracao: s de jogo (VAI ao fim, sem contagem/intervalos) e s de tela (com contagem e intervalos), %d partidas" % n)
    teto = G["countdown_s"] + int(G["rounds"]) * G["round_s"] + (int(G["rounds"]) - 1) * G["break_s"]
    print("- maximo possivel: %.1f s de tela (contagem %.1f + %d x %.1f + %d x %.1f)" % (
        teto, G["countdown_s"], int(G["rounds"]), G["round_s"], int(G["rounds"]) - 1, G["break_s"]))
    for p in ("parado", "medio", "bom", "perfeito"):
        for lv in (0, 5):
            r = [jogar(lv, p, 4000 + s) for s in range(n)]
            tela = [G["countdown_s"] + x.t + (x.rodada - 1) * G["break_s"] for x in r]
            print("- %s, nivel %d: jogo %.1f s (max %.1f), tela %.1f s (max %.1f)" % (p, lv, med([x.t for x in r]), max(x.t for x in r), med(tela), max(tela)))


def sec_sorteio(n):
    print("\n## Sorteio (regra das vagas da P2d, com pegada na vaga train), %d convites por cenario, 12 por campanha" % n)
    sortear = p2d.sortear
    slot_de = p2d.slot_de
    for nome, eleg, pluta in (("main (P2e), JJ: Choque + Demo, vence", ["spar", "demo"], 0.5),
                              ("P2f, JJ, vence", ["spar", "pegada", "demo"], 0.5),
                              ("P2f, JJ, sem AQUECIDO", ["spar", "pegada", "demo"], None),
                              ("P2f, JJ, guarda o AQUECIDO e nao luta", ["spar", "pegada", "demo"], 0.0),
                              ("P2f, Boxe (= P2e)", ["spar", "medida", "demo"], 0.5),
                              ("P2f, Muay Thai (= P2d)", ["spar", "pads", "demo"], 0.5)):
        rng = random.Random(42)
        cont = {k: 0 for k in eleg}
        rep = tri = camp = 0
        while sum(cont.values()) < n:
            camp += 1
            ult, seg, warm, hist = "", 0, False, []
            for i in range(12):
                k = sortear(eleg, ult, seg, warm, rng.random())
                cont[k] += 1
                rep += 1 if hist and hist[-1] == k else 0
                tri += 1 if len(hist) >= 2 and hist[-1] == k and hist[-2] == k else 0
                hist.append(k)
                seg = seg + 1 if (ult and slot_de(k) == slot_de(ult)) else 1
                ult = k
                if pluta is not None and DRAW["kinds"][k].get("gives_warm"):
                    warm = True
                if warm and pluta and rng.random() < pluta:
                    warm = False
        tot = sum(cont.values())
        tr = sum(v for k, v in cont.items() if slot_de(k) == "train")
        print("- %s: %s; treino %.0f%%; repete o anterior %.0f%%; 3 iguais %d" % (
            nome, " / ".join("%s %.0f%%" % (k, 100 * v / tot) for k, v in cont.items()), 100 * tr / tot, 100 * rep / tot, tri))
    ok = tot = 0
    rr = random.Random(7)
    for _ in range(200000):
        eleg = rr.choice([["spar", "demo"], ["spar"], ["demo"], ["spar", "pads", "demo"], ["spar", "medida", "demo"]])
        ult = rr.choice(["", "spar", "demo"] + [k for k in eleg if k in ("pads", "medida")])
        seg = rr.randint(0, 3) if ult else 0
        w, u = rr.random() < 0.5, rr.random()
        tot += 1
        ok += sortear(eleg, ult, seg, w, u) == main_sortear(eleg, ult, seg, w, u)
    print("- identidade sem Pegada (P2f == main em %d sorteios aleatorios: JJ sem pegada, Boxe, Muay Thai, sem arte): %d iguais" % (tot, ok))
    ok = tot = 0
    rr = random.Random(11)
    for _ in range(20000):
        ua, sa, ub, sb, w = "", 0, "", 0, False
        for i in range(12):
            u = rr.random()
            ka = main_sortear(["spar", "demo"], ua, sa, w, u)
            kb = sortear(["spar", "pegada", "demo"], ub, sb, w, u)
            tot += 1
            ok += ka == ("spar" if kb == "pegada" else kb)
            sa = sa + 1 if (ua and slot_de(ka) == slot_de(ua)) else 1
            ua = ka
            sb = sb + 1 if (ub and slot_de(kb) == slot_de(ub)) else 1
            ub = kb
            if DRAW["kinds"][ka].get("gives_warm") and rr.random() < 0.7:
                w = True
            elif w and rr.random() < 0.5:
                w = False
    print("- identidade de vaga (JJ P2f x main, mesmos u, %d convites): %d com a mesma vaga" % (tot, ok))


def main_sortear(eleg, ultimo, seguidos, warm, u):
    """O sorteio da main (P2e): o data da main nao tem 'pegada'; tirar a entrada e sortear com a mesma funcao."""
    k = DRAW["kinds"].pop("pegada", None)
    try:
        return p2d.sortear([e for e in eleg if e != "pegada"], ultimo, seguidos, warm, u)
    finally:
        if k is not None:
            DRAW["kinds"]["pegada"] = k


def sec_ritmo():
    p2d.sec_ritmo()


# =================================================================== casos exatos
def seq_casos():
    """Movimentos fixos dos casos (ut, ud, ux): repetidos ate moves_drawn. ux 0 = escapada (se o nivel deixar), 1 = nunca."""
    base = [(0.80, 0.0, 1.0), (0.30, 0.5, 1.0), (0.75, 1.0, 0.0), (0.20, 0.0, 1.0), (0.60, 0.5, 1.0), (0.15, 1.0, 1.0)]
    s = []
    while len(s) < int(G["moves_drawn"]):
        for a, ud, ux in base:
            s.append({"ut": a, "ud": ud, "ux": ux})
    return s[:int(G["moves_drawn"])]


def roteiro(nome, segura, nivel=0, primeira=False, mostrar=14, seq=None, ate=None):
    """segura = lista de (passo_ini, passo_fim): segurar(true) antes do passo_ini, segurar(false) antes do passo_fim.
    Passo k = k-esima chamada de passo(0.02), contada de 0 na criacao; as chamadas de segurar() do passo k vem antes dele."""
    j = Pegada(nivel, seq or seq_casos(), primeira)
    k = 0
    n0 = 0
    log = []
    ini = {a: True for a, b in segura}
    fim = {b: False for a, b in segura}
    while j.fase != "fim" and k < 6000 and (ate is None or k < ate):
        if k in ini:
            j.segurar(True)
        if k in fim:
            j.segurar(False)
        j.passo1()
        for e in j.eventos[n0:]:
            log.append("k%d %s (pos %d, barra %.3f, m %.3f, faixa %.3f-%.3f, t %.2f)" % (k, e, j.pos, j.barra, j.m, j.y, j.y + j.h, j.t))
        n0 = len(j.eventos)
        k += 1
    print("- %s: rodadas %d x %d (%s), pontos %d %s, subidas %d, raspadas %d, META %s, nota %.4f, passos %d, t %.2f" % (
        nome, j.vitorias, j.derrotas, j.resultado_rod, j.pontos(), j.melhor_rod, j.subidas, j.raspadas, j.venceu(), j.nota(), k, j.t))
    if log:
        print("    " + "; ".join(log[:mostrar]))
    return j


def rastreio(nome, nivel=0, primeira=False, mostrar=12):
    """Robo exato (sem atraso, sem ruido): segura se o centro da faixa esta abaixo do encaixe - 0,25 x velocidade da faixa."""
    j = Pegada(nivel, seq_casos(), primeira)
    k = 0
    n0 = 0
    log = []
    while j.fase != "fim" and k < 6000:
        if j.fase == "jogando":
            j.segurar((j.m - j.centro()) - 0.25 * j.v > -0.02)
        j.passo1()
        for e in j.eventos[n0:]:
            if e != "escapada":
                log.append("k%d %s" % (k, e))
        n0 = len(j.eventos)
        k += 1
    print("- %s: rodadas %d x %d, pontos %d %s, subidas %d, raspadas %d, META %s, nota %.4f, passos %d, t %.2f, dentro %.2f s" % (
        nome, j.vitorias, j.derrotas, j.pontos(), j.melhor_rod, j.subidas, j.raspadas, j.venceu(), j.nota(), k, j.t, j.dentro_s))
    print("    " + "; ".join(log[:mostrar]))
    return j


def sec_casos():
    print("\n## Casos exatos (seq_casos: %s ... repetidos; nivel 0; passo k = k-esima chamada de passo(0.02))" % seq_casos()[:6])
    # marcos sem entrada
    j = Pegada(0, seq_casos())
    k = 0
    marcos = []
    while j.fase != "fim":
        f0, r0, p0, e0 = j.fase, j.rodada, j.pos, len(j.eventos)
        j.passo1()
        if j.fase != f0 or j.rodada != r0:
            marcos.append("k%d %s->%s rodada %d" % (k, f0, j.fase, j.rodada))
        for e in j.eventos[e0:]:
            if e in ("raspou", "subiu"):
                marcos.append("k%d %s" % (k, e))
        k += 1
    print("  T1 marcos sem entrada: %s; total %d passos" % (marcos[:14], k))
    # faixa e encaixe
    j = Pegada(0, seq_casos())
    k = 0
    pos = {}
    while j.fase != "fim" and k < 300:
        j.segurar(100 <= k < 130)
        j.passo1()
        if k in (99, 100, 105, 110, 129, 130, 140, 150, 160, 224, 225, 250):
            pos[k] = (round(j.y, 4), round(j.v, 4), round(j.m, 4), round(j.barra, 4), j.m_estado)
        k += 1
    print("  T2 (segura do passo 100 ao 129) depois do passo k: (pe da faixa, vel, encaixe, barra, estado do encaixe): %s" % pos)
    roteiro("C1 nada", [], mostrar=8)
    roteiro("C2 segurar(true) uma vez antes do passo 0 (a rodada nova zera: rodada 2 solta)", [(0, 99999)], mostrar=8)
    j = Pegada(0, seq_casos())
    k = 0
    while j.fase != "fim":
        j.segurar(True)                       # C2b: segura de verdade (antes de todo passo, inclusive depois do intervalo)
        j.passo1()
        k += 1
    print("- C2b segurar(true) antes de todo passo: rodadas %d x %d, raspadas %d, nota %.4f, passos %d" % (
        j.vitorias, j.derrotas, j.raspadas, j.nota(), k))
    roteiro("C3 segura 100-111, depois nada", [(100, 112)], mostrar=6)
    rastreio("R1 rastreio exato, nivel 0")
    rastreio("R2 rastreio exato, nivel 5", nivel=5)
    rastreio("R3 rastreio exato, nivel 0, primeira_vez", primeira=True)
    for u, ant in ((0.0, None), (1.0, None), (0.5, 0.45), (0.0, 0.45), (0.99, 0.45), (0.5, 0.80)):
        print("  centro_de(u=%.2f, anterior=%s) = %.4f" % (u, ant, centro_de(u, ant)))
    print("  nota: pontos 0 -> %.4f; 2 -> %.4f; 3 -> %.4f; 5 -> %.4f; 6 -> %.4f" % tuple(
        G["reward"]["floor"] + (1 - G["reward"]["floor"]) * min(1.0, p / G["goal"]) for p in (0, 2, 3, 5, 6)))
    for i, (eleg, ult, seg, warm, u) in enumerate([
            (["spar", "pegada", "demo"], "", 0, False, 0.24), (["spar", "pegada", "demo"], "", 0, False, 0.26),
            (["spar", "pegada", "demo"], "", 0, False, 0.51), (["spar", "pegada", "demo"], "pegada", 1, False, 0.20),
            (["spar", "pegada", "demo"], "pegada", 1, False, 0.30), (["spar", "pegada", "demo"], "", 0, True, 0.0),
            (["spar", "pegada", "demo"], "demo", 2, True, 0.30), (["spar", "pegada", "demo"], "demo", 2, True, 0.70),
            (["spar", "pegada", "demo"], "pegada", 2, False, 0.40), (["spar", "pegada", "demo"], "spar", 1, False, 0.40)]):
        print("  G%d sortear(%s, ultimo=%r, seguidos=%d, warm=%s, u=%.2f) = %s" % (i + 1, eleg, ult, seg, warm, u, p2d.sortear(eleg, ult, seg, warm, u)))


# =================================================================== teto: Pegada no sorteio do JJ, na corrida da 8b4
def _instalar_regra():
    import fase7a2_sim as f72
    _orig_jogar = f72.Carreira7a2._jogar

    def _elegiveis(self):
        out = []
        if self.arte:
            out.append("spar")
            if self.arte == "muay_thai":
                out.append("pads")
            if self.arte == "boxing":
                out.append("medida")
            if self.arte == "bjj":
                out.append("pegada")
        if f72.JA_CINTO[0] or self.cinturao:
            out.append("flyers")
        return out

    def _escolher(self, eleg):
        e = ["demo" if k == "flyers" else k for k in eleg]
        hist = self.__dict__.setdefault("_p2c_hist", [])
        ult = hist[-1] if hist else ""
        seg = 0
        for k in reversed(hist):
            if p2d.slot_de(k) != p2d.slot_de(ult):
                break
            seg += 1
        u = random.Random(p2c.semente_convite(1, len(hist)) + int(self.inv_s * 1000)).random()
        k = p2d.sortear(e, ult, seg, self.quente, u)
        hist.append(k)
        return "flyers" if k == "demo" else k

    def _jogar(self, tipo):
        if tipo not in ("pads", "medida", "pegada"):
            return _orig_jogar(self, tipo)
        # mesmo formato do Choque (treino pela divisao do aparelho; META = AQUECIDO): roda o do Choque com o max_seconds do minigame
        S = f72.MG["spar"]["reward"]
        velho = S["max_seconds"]
        S["max_seconds"] = MG[tipo]["reward"]["max_seconds"]
        try:
            _orig_jogar(self, "spar")
        finally:
            S["max_seconds"] = velho
        self.n_conv["spar"] -= 1
        self.n_conv[tipo] = self.n_conv.get(tipo, 0) + 1

    f72.Carreira7a2._elegiveis = _elegiveis
    f72.Carreira7a2._escolher = _escolher
    f72.Carreira7a2._jogar = _jogar


def sec_teto():
    import fase8b4_sim as b4  # noqa: F401
    print("regra do convite: sorteio P2f (vagas: Choque + Aparador no MT, + Na Medida no Boxe, + Pegada no JJ)", flush=True)
    b4.b2.sec_teto()


if os.environ.get("SIM_P2F_TETO") == "1":   # nos processos filhos (spawn) a regra tem de estar instalada tambem
    os.environ.setdefault("SIM_STUDY", "own")
    os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")
    os.environ.setdefault("SIM_COMBOS", "bjj:1,bjj:2")
    import fase8b4_sim as _b4  # noqa: E402,F401
    _instalar_regra()


def main():
    secs = sys.argv[1:] or ["pegada", "qa", "afobados", "duracao", "sorteio", "ritmo", "casos"]
    na = int(os.environ.get("SIM_NA", "400"))
    if "pegada" in secs:
        sec_pegada(na)
    if "qa" in secs:
        sec_qa(int(os.environ.get("SIM_NQ", "2000")))
    if "afobados" in secs:
        sec_afobados(na)
    if "duracao" in secs:
        sec_duracao(na)
    if "sorteio" in secs:
        sec_sorteio(30000)
    if "ritmo" in secs:
        sec_ritmo()
    if "casos" in secs:
        sec_casos()
    if "teto" in secs:
        if os.environ.get("SIM_P2F_TETO") != "1":
            print("rode o teto com SIM_P2F_TETO=1 (a regra precisa estar instalada nos processos filhos)")
            return
        sec_teto()


if __name__ == "__main__":
    main()
