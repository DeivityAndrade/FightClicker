"""Simulacao do Polimento 2e: NA MEDIDA (Boxe), na vaga de treino do sorteio (slot "train", como o Aparador).

Design: docs/fases/polimento2e-design.md. Valores: data/minigames.json (blocos "medida", "invite.kinds.medida", "invite.draw.kinds.medida").
Reaproveita polimento2d_sim.py (sorteio com vagas, ritmo, regra do teto) e polimento2c_sim.py (semente, corrida da 8b4).

Rodar (nao ha python no PATH):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento2e_sim.py [secao ...]
Secoes: medida (perfis x nivel), seguintes (medio nos niveis 0 a 5, partidas seguintes; R3), qa (1a partida da vida no modelo do QA), meio (anti "clica sempre no meio"), finta (fintas por troca
        na 1a vez), sorteio (Boxe x main), ritmo, casos (casos exatos do design), teto (corrida da 8b4 com o Na Medida no Boxe;
        SIM_P2E_TETO=1).
D5 do dono (2026-12-06): vermelho e finta perdem medida.block_penalty ponto (piso 0); block_s 0,60. Perfil novo: aleatorio.
Alavancas: SIM_NA (partidas por celula; 400), SIM_NQ (jogadores do QA; 5000), SIM_NF (jogadores do teto; 24), SIM_COMBOS, SIM_TETO_VARS.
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
M = MG["medida"]
DRAW = MG["invite"]["draw"]
PASSO = 0.02
EPS = 1e-9


# =================================================================== logica do Na Medida (referencia exata do MedidaLogica)
def _centro(u, ant):
    """Centro em [center_min, center_max] a pelo menos min_shift do anterior (ant None = sem restricao).
    Mapeia u (0..1) no comprimento livre, da esquerda para a direita."""
    lo, hi, s = M["center_min"], M["center_max"], M["min_shift"]
    if ant is None:
        return lo + u * (hi - lo)
    a1, b1 = lo, min(hi, ant - s)          # pedaco da esquerda
    a2, b2 = max(lo, ant + s), hi          # pedaco da direita
    l1, l2 = max(0.0, b1 - a1), max(0.0, b2 - a2)
    if l1 + l2 <= EPS:
        return lo + u * (hi - lo)
    x = u * (l1 + l2)
    return a1 + x if x < l1 else a2 + (x - l1)


def brechas_de(rng):
    """gaps_drawn brechas [{c, w, fu, c2}]. A 1a e o first_gap (sem sorteio; w absoluta; fu = 1 = nunca finta).
    Da 2a em diante: 4 sorteios por brecha, sempre nesta ordem: u_c (centro, longe do centro anterior), u_w (largura base),
    u_f (finta: compara com feint_chance do nivel na hora), u_c2 (centro depois da finta, longe do c desta)."""
    f = M["first_gap"]
    seq = [{"c": f["center"], "w": f["width"], "fu": 1.0, "c2": f["center"], "fixa": True}]
    ant = f["center"]
    for _ in range(1, int(M["gaps_drawn"])):
        uc, uw, uf, uc2 = rng.random(), rng.random(), rng.random(), rng.random()
        c = _centro(uc, ant)
        w = M["width_min"] + uw * (M["width_max"] - M["width_min"])
        seq.append({"c": c, "w": w, "fu": uf, "c2": _centro(uc2, c), "fixa": False})
        ant = c
    return seq


class Medida:
    def __init__(self, nivel, seq, primeira_vez=False):
        self.nivel = max(0, min(nivel, len(M["levels"]) - 1))
        self.L = M["levels"][self.nivel]
        self.seq = seq
        self.primeira = primeira_vez
        self.slow = M["first_time"]["slow_mult"] if primeira_vez else 1.0
        self.fase = "contagem"          # contagem | jogando | intervalo | fim
        self.contagem = M["countdown_s"]
        self.intervalo = 0.0
        self.troca = 1
        self.relogio = 0.0              # tempo da troca
        self.t = 0.0                    # tempo de jogo (contagem e intervalos nao contam): = relogio + 10 s x trocas acabadas
        self.p, self.dir = 0.0, 1
        self.momento = "brecha"         # brecha | pausa | finta | queda
        self.ate = 0.0                  # fim da pausa / da piscada / da queda (em t)
        self.indice = 0                 # quantas brechas ja sairam
        self.b = None                   # brecha atual {c, w, finta, fintou}
        self.vista_desde = 0.0
        self.ultima_finta = False
        self.fintas_marcadas = 0
        self.marcas = 0
        self.pontos = self.verdes = self.jabs = self.bloqueios = self.diretos = self.fintas = self.caiu_finta = self.perdidos = 0
        self.por_troca = [0] * int(M["rounds"])
        self.fintas_troca = [0] * int(M["rounds"])
        self.saiu = False
        self.eventos = []
        self._nova_brecha()             # a 1a ja fica parada a vista na contagem

    # ---- leitura
    def rc(self):
        return M["round_cfg"][min(self.troca, len(M["round_cfg"])) - 1]

    def vel(self):
        return 1.0 / (self.L["sweep_s"] * self.rc()["sweep_mult"] * self.slow)

    def zona(self, p=None):
        p = self.p if p is None else p
        if self.momento == "finta":
            return "finta"
        if self.momento != "brecha":
            return ""
        d = abs(p - self.b["c"])
        if d <= self.b["w"] / 2 + EPS:
            return "verde"
        if d <= self.b["w"] / 2 + M["yellow_pad"] + EPS:
            return "amarelo"
        return "vermelho"

    # ---- brechas
    def _nova_brecha(self):
        g = self.seq[self.indice % len(self.seq)]
        rc = self.rc()
        if g["fixa"] and self.indice == 0:
            w = g["w"]
        else:
            w = g["w"] * self.L["width_mult"] * rc["width_mult"]
        meia = w / 2 + M["yellow_pad"]
        c = min(max(g["c"], meia), 1 - meia)
        finta = (self.indice > 0 and rc["feints"] and not self.ultima_finta and g["fu"] < self.L["feint_chance"]
                 and (not self.primeira or self.fintas_marcadas < M["first_time"]["max_feints"]))
        if finta:
            self.fintas_marcadas += 1
        c2 = min(max(g["c2"], meia), 1 - meia)
        self.b = {"c": c, "w": w, "finta": finta, "fintou": False, "c2": c2}
        self.ultima_finta = finta
        self.indice += 1
        self.momento = "brecha"
        self.vista_desde = self.t
        self.eventos.append("brecha")

    def _pausa(self, s):
        self.momento = "pausa"
        self.ate = self.t + s

    # ---- acao
    def bater(self):
        """Clique (qualquer lugar da tela). Devolve o evento: verde | carregou | direto | jab | bloqueio | fintou | "" (ignorado)."""
        if self.fase != "jogando" or self.momento in ("pausa", "queda"):
            return ""
        z = self.zona()
        if z in ("vermelho", "finta"):
            self.bloqueios += 1
            self.marcas = 0
            ev = "bloqueio"
            if z == "finta":
                self.caiu_finta += 1
                ev = "fintou"
            # D5 (dono): o vermelho perde block_penalty pontos, com piso em 0 (o total nunca fica negativo)
            perda = min(int(M.get("block_penalty", 0)), self.pontos)
            self.pontos -= perda
            self.por_troca[self.troca - 1] -= perda
            self.perdidos += perda
            self.eventos.append(ev)
            self._pausa(M["block_s"])
            return ev
        if z == "amarelo":
            self.jabs += 1
            self.marcas = 0
            self._somar(M["jab_points"])
            self.eventos.append("jab")
            self._pausa(M["jab_s"])
            return "jab"
        # verde
        self.verdes += 1
        if self.marcas >= M["direto_marks"]:
            self.diretos += 1
            self.marcas = 0
            self._somar(M["green_points"] + M["direto_bonus"])
            self.eventos.append("direto")
            self.momento = "queda"
            self.ate = self.t + M["knockdown_s"]
            return "direto"
        self.marcas += 1
        self._somar(M["green_points"])
        ev = "carregou" if self.marcas >= M["direto_marks"] else "verde"
        self.eventos.append(ev)
        self._pausa(M["hit_s"])
        return ev

    def _somar(self, n):
        self.pontos += n
        self.por_troca[self.troca - 1] += n

    def sair(self):
        if self.fase != "fim":
            self.saiu = True
            self.fase = "fim"

    def _mover(self):
        self.p += self.dir * self.vel() * PASSO
        if self.p > 1.0:
            self.p, self.dir = 2.0 - self.p, -1
        elif self.p < 0.0:
            self.p, self.dir = -self.p, 1

    def _vindo(self):
        """O ponteiro, vindo na direcao do verde, ACABOU de cruzar a marca de feint.at antes da borda (neste passo):
        at - passo < distancia <= at, com passo = velocidade x PASSO. Brecha que nasce ja perto nao finta nessa passagem."""
        c, w = self.b["c"], self.b["w"]
        if self.dir > 0 and self.p < c - w / 2:
            d = (c - w / 2) - self.p
        elif self.dir < 0 and self.p > c + w / 2:
            d = self.p - (c + w / 2)
        else:
            return False
        at = M["feint"]["at"]
        return at - self.vel() * PASSO < d <= at + EPS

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
        if self.relogio >= M["round_s"] - EPS:
            self.eventos.append("fim_troca")
            if self.troca >= int(M["rounds"]):
                self.fase = "fim"
                self.momento = "pausa"
                self.eventos.append("fim")
                return
            self.troca += 1
            self.relogio = 0.0
            self.p, self.dir = 0.0, 1
            self.fase = "intervalo"
            self.intervalo = M["break_s"]
            self._nova_brecha()                # a brecha da troca nova fica parada a vista no intervalo
            return
        self._mover()
        if self.momento in ("pausa", "queda") and self.t >= self.ate - EPS:
            self._nova_brecha()
        elif self.momento == "finta" and self.t >= self.ate - EPS:
            self.b["c"] = self.b["c2"]
            self.momento = "brecha"
            self.vista_desde = self.t
            self.eventos.append("reaparece")
        elif (self.momento == "brecha" and self.b["finta"] and not self.b["fintou"]
              and self.t - self.vista_desde >= M["feint"]["min_s"] - EPS and self._vindo()):
            self.b["fintou"] = True
            self.momento = "finta"
            self.ate = self.t + M["feint"]["blink_s"]
            self.fintas += 1
            self.fintas_troca[self.troca - 1] += 1
            self.eventos.append("finta")

    def venceu(self):
        return self.pontos >= M["goal"]

    def nota(self):
        fl = M["reward"]["floor"]
        return fl + (1 - fl) * min(1.0, self.pontos / M["goal"])

    def acertos(self):
        return self.verdes + self.jabs


# =================================================================== robos
# reac: s entre ver a brecha e conseguir mirar (media, desvio); sigma: erro do clique em s em volta do instante em que o ponteiro
# passa no centro do verde; lapso: chance de deixar passar uma passagem; le: chance de ler a finta (precisa de reac antes do clique).
PERFIS = {
    "parado":    None,
    "afobado":   {"spam": 0.15},                       # clica a cada 0,15 s, sem olhar
    "meio":      {"meio": True},                       # clica toda vez que o ponteiro passa no meio da barra
    "aleatorio": {"aleat": (0.20, 1.00)},               # clica sem olhar, em intervalos sorteados de 0,2 a 1,0 s
    "distraido": {"reac": (0.45, 0.08), "sigma": 0.070, "lapso": 0.15, "le": 0.30},
    "novato":    {"reac": (0.45, 0.10), "sigma": 0.060, "lapso": 0.08, "le": 0.40},
    "medio":     {"reac": (0.30, 0.05), "sigma": 0.045, "lapso": 0.05, "le": 0.60},
    "bom":       {"reac": (0.25, 0.04), "sigma": 0.030, "lapso": 0.02, "le": 0.85},
    "perfeito":  {"reac": (0.20, 0.00), "sigma": 0.000, "lapso": 0.00, "le": 1.00},
    "qa":        {"reac": (0.25, 0.00), "sigma": 0.040, "lapso": 0.00, "le": 1.00},
}


def tempo_ate(j, alvo, depois):
    """Menor tempo >= depois (a partir de agora) em que o ponteiro passa em `alvo`, na velocidade atual."""
    v = j.vel()
    s0 = j.p if j.dir > 0 else 2.0 - j.p
    melhor = None
    for st in (alvo, 2.0 - alvo):
        d = ((st - s0) % 2.0) / v
        per = 2.0 / v
        while d < depois - EPS:
            d += per
        melhor = d if melhor is None else min(melhor, d)
    return melhor


def jogar(nivel, perfil, semente, primeira=False, seq=None):
    rng = random.Random(semente)
    j = Medida(nivel, seq or brechas_de(rng), primeira)
    P = PERFIS[perfil]
    rr = random.Random(semente * 31 + 7)
    plano = None          # instante (em t) do clique planejado
    visto = None          # (indice, vista_desde) da brecha planejada
    prox_spam = 0.0
    while j.fase != "fim":
        if P is not None and j.fase == "jogando":
            if "spam" in P:
                if j.t >= prox_spam - EPS:
                    j.bater()
                    prox_spam = j.t + P["spam"]
            elif "aleat" in P:
                if j.t >= prox_spam - EPS:
                    j.bater()
                    prox_spam = j.t + rr.uniform(*P["aleat"])
            elif "meio" in P:
                p0 = j.p
                # clica no passo em que o ponteiro cruza 0,5 (olha o proximo passo)
                v = j.vel() * PASSO
                prox = p0 + j.dir * v
                if j.momento != "queda" and (p0 - 0.5) * (prox - 0.5) <= 0:
                    j.bater()
            elif j.momento == "brecha":
                chave = (j.indice, j.vista_desde)
                if visto != chave:
                    visto = chave
                    reac = max(0.05, rr.gauss(*P["reac"]))
                    d = tempo_ate(j, j.b["c"], reac)
                    if rr.random() < P["lapso"]:
                        d += 1.0 / j.vel()          # deixa passar uma passagem
                    erro = max(-3 * P["sigma"], min(3 * P["sigma"], rr.gauss(0, P["sigma"]))) if P["sigma"] > 0 else 0.0
                    plano = j.t + d + erro
                if plano is not None and j.t >= plano - EPS:
                    j.bater()
                    plano = None
            elif j.momento == "finta":
                if plano is not None:
                    inicio = j.ate - M["feint"]["blink_s"]
                    reac = P["reac"][0]
                    if plano - inicio >= reac - EPS and rr.random() < P["le"]:
                        plano = None                 # leu: espera o verde reaparecer
                    elif j.t >= plano - EPS:
                        j.bater()                    # caiu na finta
                        plano = None
                    if plano is None:
                        visto = None
            else:
                if j.momento in ("pausa", "queda"):
                    plano = None
                    visto = None
        j.passo1()
    return j


def med(xs):
    return sum(xs) / len(xs) if xs else 0.0


# =================================================================== secoes
def sec_medida(n):
    print("\n## Na Medida: verdes / jabs / bloqueios / DIRETOS / pontos / META (%%) / nota (%% do premio), %d partidas por celula" % n)
    print("| perfil | " + " | ".join("nivel %d" % lv for lv in (0, 2, 3, 5)) + " |")
    print("|---|---|---|---|---|")
    for p in ["parado", "afobado", "aleatorio", "meio", "distraido", "novato", "medio", "bom", "perfeito"]:
        cel = []
        for lv in (0, 2, 3, 5):
            r = [jogar(lv, p, 5000 + s) for s in range(n)]
            cel.append("%.1f / %.1f / %.1f / %.1f / %.0f / %.0f%% / %.0f%%" % (
                med([x.verdes for x in r]), med([x.jabs for x in r]), med([x.bloqueios for x in r]), med([x.diretos for x in r]),
                med([x.pontos for x in r]), 100 * med([x.venceu() for x in r]), 100 * med([x.nota() for x in r])))
        print("| %s | %s |" % (p, " | ".join(cel)), flush=True)
    print("\n## Brechas por partida e fintas (media), nivel 0 / 5; duracao jogada (s, sem contagem e intervalos)")
    for p in ["medio", "bom", "perfeito"]:
        r0 = [jogar(0, p, 5000 + s) for s in range(n)]
        r5 = [jogar(5, p, 5000 + s) for s in range(n)]
        print("- %s: %.1f / %.1f brechas; fintas %.2f / %.2f (caiu em %.2f / %.2f); t %.1f / %.1f s" % (
            p, med([x.indice for x in r0]), med([x.indice for x in r5]), med([x.fintas for x in r0]), med([x.fintas for x in r5]),
            med([x.caiu_finta for x in r0]), med([x.caiu_finta for x in r5]), med([x.t for x in r0]), med([x.t for x in r5])))


def sec_seguintes(n):
    """R3 da revisao: robo medio nas partidas seguintes a 1a da vida (primeira_vez false), niveis 0 a 5."""
    print("\n## Medio, partidas seguintes, niveis 0 a 5 (%d partidas): META / nota / pontos" % n)
    for lv in range(len(M["levels"])):
        r = [jogar(lv, "medio", 5000 + s, primeira=False) for s in range(n)]
        print("- nivel %d: META %.0f%%, nota %.0f%%, pontos %.1f" % (lv, 100 * med([x.venceu() for x in r]),
                                                                  100 * med([x.nota() for x in r]), med([x.pontos for x in r])))


def sec_qa(n):
    print("\n## 1a partida da vida (primeira_vez), modelo do QA e perfis; %d jogadores por linha" % n)
    print("| perfil | nivel | verdes | verdes+jabs (acertos) | >= 10 acertos | 1a brecha (aula) no verde | 1o golpe ate (s de jogo) | bloqueios | pontos | META |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for p in ("qa", "novato", "medio", "distraido"):
        for lv in (0, 2, 5):
            r, aula, t1 = [], 0, []
            for s in range(n):
                x = jogar(lv, p, 90000 + s, primeira=True)
                r.append(x)
                golpes = [e for e in x.eventos if e in ("verde", "carregou", "direto", "jab", "bloqueio", "fintou")]
                if golpes and golpes[0] in ("verde", "carregou"):
                    aula += 1
            # 1o golpe: rodar de novo so ate o 1o evento (barato)
            for s in range(min(n, 500)):
                rng = random.Random(90000 + s)
                x = jogar_ate_1o(lv, p, 90000 + s)
                t1.append(x)
            print("| %s | %d | %.1f | %.1f | %.1f%% | %.1f%% | %.2f | %.1f | %.0f | %.0f%% |" % (
                p, lv, med([x.verdes for x in r]), med([x.acertos() for x in r]), 100 * med([x.acertos() >= 10 for x in r]),
                100 * aula / n, med(t1), med([x.bloqueios for x in r]), med([x.pontos for x in r]), 100 * med([x.venceu() for x in r])),
                flush=True)
    r = [jogar(5, "qa", 91000 + s, primeira=False) for s in range(n)]
    print("- QA, nivel 5, partidas seguintes: %.1f acertos (%.1f verdes), >= 10 em %.1f%%" % (
        med([x.acertos() for x in r]), med([x.verdes for x in r]), 100 * med([x.acertos() >= 10 for x in r])))


def jogar_ate_1o(nivel, perfil, semente):
    """Tempo de jogo (s depois do VAI) ate o 1o golpe do robo na 1a partida da vida."""
    rng = random.Random(semente)
    seq = brechas_de(rng)
    j = Medida(nivel, seq, True)
    P = PERFIS[perfil]
    rr = random.Random(semente * 31 + 7)
    while j.fase == "contagem":
        j.passo1()
    reac = max(0.05, rr.gauss(*P["reac"]))
    d = tempo_ate(j, j.b["c"], reac)
    return d


def sec_meio(n):
    print("\n## Anti 'clica sempre no meio' e anti 'clica em tudo' (%d partidas por celula): verdes / jabs / bloqueios / pontos / META / nota" % n)
    for p in ("meio", "afobado", "aleatorio", "distraido", "medio"):
        cel = []
        for lv in (0, 2, 5):
            r = [jogar(lv, p, 7000 + s) for s in range(n)]
            cel.append("n%d %.1f / %.1f / %.1f / %.0f / %.0f%% / %.0f%% (max %.0f%%)" % (
                lv, med([x.verdes for x in r]), med([x.jabs for x in r]), med([x.bloqueios for x in r]), med([x.pontos for x in r]),
                100 * med([x.venceu() for x in r]), 100 * med([x.nota() for x in r]), 100 * max(x.nota() for x in r)))
        print("- %s: %s" % (p, "; ".join(cel)), flush=True)


def sec_finta(n):
    print("\n## Fintas por troca (fintas que aconteceram), %d partidas" % n)
    for prim in (True, False):
        for lv in (0, 5):
            for p in ("qa", "medio", "parado"):
                r = [jogar(lv, p, 3000 + s, primeira=prim) for s in range(n)]
                tot = [sum(x.fintas_troca) for x in r]
                print("- %s, nivel %d, %s: por troca %s; por partida media %.2f, max %d; partidas com > 1: %.1f%%; caiu %.2f" % (
                    "1a vez" if prim else "seguintes", lv, p,
                    " / ".join("%.2f" % med([x.fintas_troca[i] for x in r]) for i in range(int(M["rounds"]))),
                    med(tot), max(tot), 100 * med([t > 1 for t in tot]), med([x.caiu_finta for x in r])), flush=True)


def sec_sorteio(n):
    print("\n## Sorteio (regra das vagas da P2d, com medida na vaga train), %d convites por cenario, 12 por campanha" % n)
    sortear = p2d.sortear
    slot_de = p2d.slot_de
    for nome, eleg, pluta in (("main (P2d), Boxe: Choque + Demo, vence", ["spar", "demo"], 0.5),
                              ("P2e, Boxe, vence", ["spar", "medida", "demo"], 0.5),
                              ("P2e, Boxe, sem AQUECIDO", ["spar", "medida", "demo"], None),
                              ("P2e, Boxe, guarda o AQUECIDO e nao luta", ["spar", "medida", "demo"], 0.0),
                              ("P2e, Muay Thai (= P2d)", ["spar", "pads", "demo"], 0.5)):
        rng = random.Random(42)
        cont = {k: 0 for k in eleg}
        rep = tri = camp = 0
        primeira = [0, 0, 0, 0]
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
            fd = hist.index("demo") if "demo" in hist else 99
            primeira[min(fd, 3)] += 1
        tot = sum(cont.values())
        tr = sum(v for k, v in cont.items() if slot_de(k) == "train")
        print("- %s: %s; treino %.0f%%; repete %.0f%%; 3 iguais %d; 1a Demo no convite 1/2/3/4+ %s" % (
            nome, " / ".join("%s %.0f%%" % (k, 100 * v / tot) for k, v in cont.items()), 100 * tr / tot, 100 * rep / tot, tri,
            " / ".join("%.0f%%" % (100 * x / camp) for x in primeira)))
    # identidade: quem nao e do Boxe sorteia igual a main (P2d) em qualquer u; Boxe tem a mesma vaga que a main
    ok = tot = 0
    rr = random.Random(7)
    for _ in range(200000):
        eleg = rr.choice([["spar", "demo"], ["spar"], ["demo"], ["spar", "pads", "demo"]])
        ult = rr.choice(["", "spar", "demo"] + (["pads"] if "pads" in eleg else []))
        seg = rr.randint(0, 3) if ult else 0
        w, u = rr.random() < 0.5, rr.random()
        tot += 1
        # na main (P2d) o data nao tinha "medida": o sorteio so ve os elegiveis, entao a lista sem medida e a mesma
        ok += sortear(eleg, ult, seg, w, u) == p2d_main_sortear(eleg, ult, seg, w, u)
    print("- identidade sem Na Medida (P2e == P2d em %d sorteios aleatorios, Boxe sem medida / JJ / MT / sem arte): %d iguais" % (tot, ok))
    ok = tot = 0
    rr = random.Random(11)
    for _ in range(20000):
        ua, sa, ub, sb, w = "", 0, "", 0, False
        for i in range(12):
            u = rr.random()
            ka = p2d_main_sortear(["spar", "demo"], ua, sa, w, u)
            kb = sortear(["spar", "medida", "demo"], ub, sb, w, u)
            tot += 1
            ok += ka == ("spar" if kb == "medida" else kb)
            sa = sa + 1 if (ua and slot_de(ka) == slot_de(ua)) else 1
            ua = ka
            sb = sb + 1 if (ub and slot_de(kb) == slot_de(ub)) else 1
            ub = kb
            if DRAW["kinds"][ka].get("gives_warm") and rr.random() < 0.7:
                w = True
            elif w and rr.random() < 0.5:
                w = False
    print("- identidade de vaga (Boxe P2e x main, mesmos u, %d convites): %d com a mesma vaga" % (tot, ok))


def p2d_main_sortear(eleg, ultimo, seguidos, warm, u):
    """O sorteio da main (P2d): o data da main nao tem 'medida'; tirar a entrada e sortear com a mesma funcao."""
    k = DRAW["kinds"].pop("medida", None)
    try:
        return p2d.sortear([e for e in eleg if e != "medida"], ultimo, seguidos, warm, u)
    finally:
        if k is not None:
            # devolve na mesma posicao (a ordem dos kinds nao importa para o sorteio: ele usa a ordem de eleg)
            DRAW["kinds"]["medida"] = k


def sec_ritmo():
    p2d.sec_ritmo()


# =================================================================== casos exatos
SEQ_CASOS = None


def seq_casos():
    """Brechas fixas dos casos: a 1a (aula) e 9 a seguir, repetidas. c2 = centro depois da finta. fu = 0 = finta (se a troca e o
    nivel deixarem; nivel 0: chance 0,10), fu = 1 = nunca."""
    base = [(0.30, 0.20, 1.0, 0.30), (0.70, 0.16, 1.0, 0.70), (0.40, 0.12, 0.0, 0.75), (0.75, 0.18, 1.0, 0.75),
            (0.25, 0.14, 1.0, 0.25), (0.55, 0.20, 1.0, 0.55), (0.22, 0.12, 1.0, 0.22), (0.78, 0.16, 1.0, 0.78),
            (0.50, 0.14, 1.0, 0.50)]
    f = M["first_gap"]
    s = [{"c": f["center"], "w": f["width"], "fu": 1.0, "c2": f["center"], "fixa": True}]
    while len(s) < 96:
        for c, w, fu, c2 in base:
            s.append({"c": c, "w": w, "fu": fu, "c2": c2, "fixa": False})
    return s[:96]


def seq_finta():
    """A aula, depois uma brecha com finta (c 0,40 w 0,16 -> c2 0,75), depois as 9 de seq_casos repetidas."""
    f = M["first_gap"]
    q = [{"c": f["center"], "w": f["width"], "fu": 1.0, "c2": f["center"], "fixa": True},
         {"c": 0.40, "w": 0.16, "fu": 0.0, "c2": 0.75, "fixa": False}]
    base = seq_casos()[1:10]
    while len(q) < 96:
        q += [dict(g) for g in base]
    return q[:96]


def roteiro(nome, cliques, nivel=0, primeira=False, mostrar=14, seq=None):
    """cliques = passos (k-esima chamada de passo(0.02), contada de 0 na criacao) em que bater() e chamado ANTES do passo."""
    j = Medida(nivel, seq or seq_casos(), primeira)
    k = 0
    log = []
    cl = set(cliques)
    n0 = 0
    while j.fase != "fim" and k < 5000:
        if k in cl:
            ev = j.bater()
            log.append("k%d p%.4f %s" % (k, j.p, ev or "ignorado"))
        j.passo1()
        for e in j.eventos[n0:]:
            if e in ("finta", "reaparece"):
                log.append("depois do passo %d: %s (p %.4f, c %.2f, t %.2f)" % (k, e, j.p, j.b["c"], j.t))
        n0 = len(j.eventos)
        k += 1
    print("- %s: pontos %d (trocas %s), verdes %d, jabs %d, bloqueios %d, DIRETOS %d, fintas %d, brechas %d, nota %.4f, META %s, passos %d" % (
        nome, j.pontos, j.por_troca, j.verdes, j.jabs, j.bloqueios, j.diretos, j.fintas, j.indice, j.nota(), j.venceu(), k))
    if log:
        print("    " + "; ".join(log[:mostrar]))
    return j


def no_centro(nome, nivel=0, primeira=False, mostrar=16, atraso=0):
    """Robo exato: clica no 1o passo em que o ponteiro esta no verde e a distancia ao centro e <= a de um passo, depois de `atraso`
    passos com a brecha a vista. Le todas as fintas (nunca clica piscando)."""
    j = Medida(nivel, seq_casos(), primeira)
    k = 0
    log = []
    vista_k = None
    chave = None
    while j.fase != "fim" and k < 5000:
        if j.fase == "jogando" and j.momento == "brecha":
            ch = (j.indice, j.vista_desde)
            if ch != chave:
                chave, vista_k = ch, k
            passo = j.vel() * PASSO
            if k - vista_k >= atraso and abs(j.p - j.b["c"]) <= passo / 2 + EPS:
                ev = j.bater()
                log.append("#%d k%d c%.2f %s m%d p%d" % (j.indice, k, j.b["c"], ev, j.marcas, j.pontos))
        j.passo1()
        k += 1
    print("- %s: pontos %d (trocas %s), verdes %d, jabs %d, bloqueios %d, DIRETOS %d, fintas %d, brechas %d, nota %.4f, META %s, passos %d" % (
        nome, j.pontos, j.por_troca, j.verdes, j.jabs, j.bloqueios, j.diretos, j.fintas, j.indice, j.nota(), j.venceu(), k))
    print("    " + "; ".join(log[:mostrar]))
    return j


def sec_casos():
    print("\n## Casos exatos (seq_casos: aula c0,60 w0,30; depois %s ... ; passo k = k-esima chamada de passo(0.02))" %
          [(g["c"], g["w"], "finta" if g["fu"] == 0 else "") for g in seq_casos()[1:10]])
    # tempos sem clique
    j = Medida(0, seq_casos())
    k = 0
    marcos = []
    ult = None
    while j.fase != "fim":
        f0, tr0 = j.fase, j.troca
        j.passo1()
        if j.fase != f0 or j.troca != tr0:
            marcos.append("k%d %s->%s troca %d" % (k, f0, j.fase, j.troca))
        k += 1
    print("  marcos sem clique: %s; total %d passos; ponteiro ida %.2f s (nivel 0)" % (marcos, k, M["levels"][0]["sweep_s"]))
    # posicao do ponteiro
    j = Medida(0, seq_casos())
    k = 0
    pos = {}
    while j.fase != "fim" and k < 260:
        j.passo1()
        if k in (99, 100, 110, 124, 154, 155, 160, 209):
            pos[k] = round(j.p, 4)
        k += 1
    print("  ponteiro depois do passo k (nivel 0, troca 1): %s" % pos)
    roteiro("C1 parado", [])
    roteiro("C2 clica no passo 50 (contagem)", [50])
    # 1a brecha c0,60 w0,30: verde 0,45-0,75; o ponteiro (ida 1,10 s) chega a 0,45 em 0,495 s -> passo 100+25
    roteiro("C3 clica nos passos 130 (verde da aula) e 131 (pausa)", [130, 131])
    roteiro("C4 clica no passo 122 (amarelo da aula: p 0,40)", [122])
    roteiro("C5 clica no passo 105 (vermelho)", [105, 115, 160])
    roteiro("C6 verde no 130 e vermelho no 160 (D5: -1)", [130, 160])
    roteiro("F1 seq_finta, parado", [], seq=seq_finta())
    roteiro("F2 seq_finta, clica no 743 (piscando)", [743], seq=seq_finta())
    roteiro("F2b seq_finta, clica no 750 (piscando)", [750], seq=seq_finta())
    roteiro("F3 seq_finta, clica no 741 (antes da finta)", [741], seq=seq_finta())
    roteiro("F4 seq_finta, clica no 825 (verde novo)", [825], seq=seq_finta())
    roteiro("F5 seq_finta, clica no 790 (lugar velho)", [790], seq=seq_finta())
    roteiro("F6 seq_finta, verde no 825 e vermelho no 850 (D5: -1)", [825, 850], seq=seq_finta())
    roteiro("F7 seq_finta, verde no 825 e jab no 870", [825, 870], seq=seq_finta())
    no_centro("D1 no centro de todo verde, nivel 0")
    no_centro("D2 no centro de todo verde, nivel 5", nivel=5)
    no_centro("D3 no centro de todo verde, nivel 0, primeira_vez", primeira=True)
    for c, u, ant in ((None, 0.0, None), (None, 1.0, None), (None, 0.5, 0.60), (None, 0.0, 0.60), (None, 0.99, 0.60), (None, 0.5, 0.30)):
        print("  _centro(u=%.2f, anterior=%s) = %.4f" % (u, ant, _centro(u, ant)))
    print("  treino com nota: pontos 0 -> %.4f; 20 -> %.4f; 40 -> %.4f; %d -> %.4f" % tuple(
        [M["reward"]["floor"] + (1 - M["reward"]["floor"]) * min(1.0, p / M["goal"]) for p in (0, 20, 40)] + [M["goal"],
         M["reward"]["floor"] + (1 - M["reward"]["floor"]) * 1.0]))
    rng = random.Random(0)
    b = brechas_de(rng)
    print("  brechas_de(random.Random(0)) (so referencia do Python): %s" % [(round(g["c"], 3), round(g["w"], 3), round(g["fu"], 3), round(g["c2"], 3)) for g in b[:4]])
    for i, (eleg, ult, seg, warm, u) in enumerate([
            (["spar", "medida", "demo"], "", 0, False, 0.24), (["spar", "medida", "demo"], "", 0, False, 0.26),
            (["spar", "medida", "demo"], "", 0, False, 0.51), (["spar", "medida", "demo"], "medida", 1, False, 0.20),
            (["spar", "medida", "demo"], "medida", 1, False, 0.30), (["spar", "medida", "demo"], "", 0, True, 0.0),
            (["spar", "medida", "demo"], "demo", 2, True, 0.30), (["spar", "medida", "demo"], "demo", 2, True, 0.70),
            (["spar", "medida", "demo"], "medida", 2, False, 0.40), (["spar", "medida", "demo"], "spar", 1, False, 0.40)]):
        print("  M%d sortear(%s, ultimo=%r, seguidos=%d, warm=%s, u=%.2f) = %s" % (i + 1, eleg, ult, seg, warm, u, p2d.sortear(eleg, ult, seg, warm, u)))


# =================================================================== teto: Na Medida no sorteio do Boxe, na corrida da 8b4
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
        if tipo not in ("pads", "medida"):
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
    print("regra do convite: sorteio P2e (vagas: Choque + Aparador no Muay Thai, Choque + Na Medida no Boxe)", flush=True)
    b4.b2.sec_teto()


if os.environ.get("SIM_P2E_TETO") == "1":   # nos processos filhos (spawn) a regra tem de estar instalada tambem
    os.environ.setdefault("SIM_STUDY", "own")
    os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")
    os.environ.setdefault("SIM_COMBOS", "boxing:1,boxing:2")
    import fase8b4_sim as _b4  # noqa: E402,F401
    _instalar_regra()


def main():
    secs = sys.argv[1:] or ["medida", "qa", "meio", "finta", "sorteio", "ritmo", "casos"]
    if "medida" in secs:
        sec_medida(int(os.environ.get("SIM_NA", "400")))
    if "seguintes" in secs:
        sec_seguintes(int(os.environ.get("SIM_NA", "400")))
    if "qa" in secs:
        sec_qa(int(os.environ.get("SIM_NQ", "5000")))
    if "meio" in secs:
        sec_meio(int(os.environ.get("SIM_NA", "400")))
    if "finta" in secs:
        sec_finta(int(os.environ.get("SIM_NA", "400")))
    if "sorteio" in secs:
        sec_sorteio(30000)
    if "ritmo" in secs:
        sec_ritmo()
    if "casos" in secs:
        sec_casos()
    if "teto" in secs:
        if os.environ.get("SIM_P2E_TETO") != "1":
            print("rode o teto com SIM_P2E_TETO=1 (a regra precisa estar instalada nos processos filhos)")
            return
        sec_teto()


if __name__ == "__main__":
    main()
