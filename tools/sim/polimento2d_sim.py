"""Simulacao do Polimento 2d: APARADOR (Muay Thai) e o sorteio dos convites com a vaga dividida (slot).

Design: docs/fases/polimento2d-design.md. Valores: data/minigames.json (blocos "pads" e "invite.draw").
Reaproveita polimento2c_sim.py (sorteio, semente, corrida do teto da 8b4) e fase7a2_sim.py (Choque, para comparar).

Rodar (nao ha python no PATH):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento2d_sim.py [secao ...]
Secoes: pads (perfis x nivel), qa (1a partida da vida no modelo do QA: reacao 0,25 s + 0,30 s de mao, erro de mira normal
        sigma 8 px), sorteio (regra pura com slot; P2c x P2d), ritmo (convites por hora de sala: main x P2d),
        casos (imprime os casos exatos do design), teto (corrida da 8b4 com o Aparador no sorteio do Muay Thai; SIM_P2D_TETO=1).
Alavancas: SIM_NA (partidas por celula; 400), SIM_NQ (jogadores do QA; 5000), SIM_NF (jogadores do teto; 24),
           SIM_COMBOS (no teto; padrao so as 2 do Muay Thai, as outras 4 nao mudam: so o sorteio do Muay Thai mudou),
           SIM_TETO_VARS, SIM_CPS, SIM_CTR_F.
"""
import math
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

import polimento2c_sim as p2c  # noqa: E402  (carrega o minigames.json)

MG = p2c.MG
A = MG["pads"]
DRAW = MG["invite"]["draw"]
PASSO = 0.02
EPS = 1e-9
TIDS = [t["id"] for t in A["targets"]]
TGT = {t["id"]: t for t in A["targets"]}
# Centros sugeridos (tela 640x360) para o robo; a UI decide os de verdade (manifest minigame_layout.pads), com as mesmas regras.
POS = {"high": (360, 124), "mid": (430, 164), "chest": (368, 204), "low": (400, 276)}


# =================================================================== logica do Aparador (referencia exata do AparadorLogica)
def sequencia_de(rng):
    """seq_drawn alvos [(id, ouro)]. O 1o e o first_pad (peito, sem ouro, sem sorteio). Do 2o em diante: 2 sorteios por alvo,
    sempre nesta ordem: u1 = posicao (pesos, sem repetir o anterior), u2 = ouro (u2 < gold_chance e indice >= gold_after)."""
    seq = [(A["first_pad"]["target"], False)]
    ant = seq[0][0]
    for i in range(1, int(A["seq_drawn"])):
        u1, u2 = rng.random(), rng.random()
        ids = [t for t in TIDS if t != ant]
        tot = sum(TGT[t]["weight"] for t in ids)
        x, acc, esc = u1 * tot, 0.0, ids[-1]
        for t in ids:
            acc += TGT[t]["weight"]
            if x < acc:
                esc = t
                break
        seq.append((esc, i >= int(A["gold_after"]) and u2 < A["gold_chance"]))
        ant = esc
    return seq


def tier_de(combo):
    t = A["tiers"][0]
    for x in A["tiers"]:
        if combo >= x["combo"]:
            t = x
    return t


class Aparador:
    def __init__(self, nivel, seq, primeira_vez=False):
        self.nivel = max(0, min(nivel, len(A["levels"]) - 1))
        self.seq = seq
        self.slow = A["first_time"]["slow_mult"] if primeira_vez else 1.0
        self.fase = "contagem"
        self.contagem = A["countdown_s"]
        self.tempo = 0.0
        self.momento = "espera"      # espera (sem aparador) | alvo
        self.prox_em = 0.0           # espera: quando sobe o proximo
        self.alvo = None             # (id, ouro)
        self.alvo_ate = 0.0
        self.trava_ate = -1.0
        self.indice = 0              # quantos aparadores ja subiram
        self.combo = self.melhor = self.marcas = 0
        self.pontos = self.acertos = self.foras = self.perdidos = self.ouros = self.rodados = 0
        self.por_alvo = {t: 0 for t in TIDS}
        self.saiu = False
        self.eventos = []

    def _subir(self):
        alvo = self.seq[self.indice % len(self.seq)]
        if self.indice == 0:
            vida = A["first_pad"]["life_s"]
        else:
            vida = A["levels"][self.nivel]["life_s"] * tier_de(self.combo)["life_mult"]
        self.alvo = alvo
        self.alvo_ate = self.tempo + vida * self.slow
        self.momento = "alvo"
        self.indice += 1
        self.eventos.append("sobe")

    def _esperar(self, gap):
        self.momento = "espera"
        self.alvo = None
        self.prox_em = self.tempo + gap * self.slow

    def bater(self, tid):
        """tid = id do aparador clicado, ou "" = clicou fora de todos. Devolve o evento ("" = ignorado)."""
        if self.fase != "jogando" or self.momento != "alvo" or self.tempo < self.trava_ate - EPS:
            return ""
        if tid != self.alvo[0]:
            self.foras += 1
            self.combo = 0
            self.marcas = 0
            self.eventos.append("fora")
            self._esperar(A["miss_gap_s"])     # o Osmar baixa o aparador: esse ja era
            return "fora"
        ouro = self.alvo[1]
        self.combo += 1
        self.melhor = max(self.melhor, self.combo)
        pts = (A["gold_points"] if ouro else A["hit_points"]) + tier_de(self.combo)["bonus"]
        ev = "acerto"
        if tid == "low":
            self.marcas += 1
            if self.marcas >= A["spin_marks"]:
                pts += A["spin_bonus"]
                self.marcas = 0
                self.rodados += 1
                ev = "rodado"
        if ouro:
            self.ouros += 1
            ev = "ouro" if ev == "acerto" else ev
        self.acertos += 1
        self.por_alvo[tid] += 1
        self.pontos += pts
        self.eventos.append(ev)
        self._esperar(tier_de(self.combo)["gap_s"])
        return ev

    def sair(self):
        if self.fase != "fim":
            self.saiu = True
            self.fase = "fim"

    def passo1(self):
        if self.fase == "fim":
            return
        if self.fase == "contagem":
            self.contagem -= PASSO
            if self.contagem <= EPS:
                self.fase = "jogando"
                self._esperar(A["start_gap_s"] / self.slow)   # a espera inicial nao fica mais lenta
            return
        self.tempo += PASSO
        if self.tempo >= A["duration_s"] - EPS:
            self.fase = "fim"
            self.momento = "espera"
            self.alvo = None
            self.eventos.append("fim")
            return
        if self.momento == "alvo" and self.tempo >= self.alvo_ate - EPS:
            self.perdidos += 1
            self.combo = 0
            self.marcas = 0
            self.eventos.append("passou")
            self._esperar(A["tiers"][0]["gap_s"])
        if self.momento == "espera" and self.tempo >= self.prox_em - EPS:
            self._subir()

    def venceu(self):
        return self.pontos >= A["goal"]

    def nota(self):
        fl = A["reward"]["floor"]
        return fl + (1 - fl) * min(1.0, self.pontos / A["goal"])


# =================================================================== robos
# reac: s entre o aparador subir e a mao comecar a ir (media, desvio); mao: s de movimento (media, desvio); sigma: erro de mira em px
# (normal, por eixo); corr: s para tentar de novo depois de errar (alem da trava); lapso: chance de demorar +lapso_s num aparador.
PERFIS = {
    "parado":    None,
    "afobado":   {"spam": 0.15, "sigma": 8},                     # clica num aparador qualquer a cada 0,15 s, sem olhar
    "um_lugar":  {"fixo": "chest", "spam": 0.17, "sigma": 4},    # metralhadora parada no peito
    "distraido": {"reac": (0.42, 0.08), "mao": (0.36, 0.06), "sigma": 11, "corr": 0.20, "lapso": 0.15, "lapso_s": 0.5},
    "novato":    {"reac": (0.45, 0.10), "mao": (0.40, 0.08), "sigma": 12, "corr": 0.25, "lapso": 0.08, "lapso_s": 0.4},
    "medio":     {"reac": (0.30, 0.05), "mao": (0.30, 0.05), "sigma": 8, "corr": 0.15, "lapso": 0.05, "lapso_s": 0.4},
    "bom":       {"reac": (0.25, 0.04), "mao": (0.24, 0.04), "sigma": 6, "corr": 0.12, "lapso": 0.02, "lapso_s": 0.3},
    "perfeito":  {"reac": (0.20, 0.0), "mao": (0.18, 0.0), "sigma": 3, "corr": 0.10, "lapso": 0.0, "lapso_s": 0.0},
    "qa":        {"reac": (0.25, 0.0), "mao": (0.30, 0.0), "sigma": 8, "corr": 0.15, "lapso": 0.0, "lapso_s": 0.0},
}


def onde(alvo_id, sigma, rr):
    """Ponto do clique mirando o centro de alvo_id com erro normal sigma (recortado em 3 sigma). Devolve o id clicado ou ""."""
    cx, cy = POS[alvo_id]
    dx = max(-3 * sigma, min(3 * sigma, rr.gauss(0, sigma))) if sigma > 0 else 0.0
    dy = max(-3 * sigma, min(3 * sigma, rr.gauss(0, sigma))) if sigma > 0 else 0.0
    x, y = cx + dx, cy + dy
    for t in TIDS:
        px, py = POS[t]
        if math.hypot(x - px, y - py) <= TGT[t]["radius_px"] + EPS:
            return t
    return ""


def jogar(nivel, perfil, semente, primeira=False):
    rng = random.Random(semente)
    j = Aparador(nivel, sequencia_de(rng), primeira)
    P = PERFIS[perfil]
    rr = random.Random(semente * 31 + 7)
    clique_em = None
    visto = -1
    while j.fase != "fim":
        if P is not None and j.fase == "jogando":
            if "spam" in P:
                if clique_em is None or j.tempo >= clique_em - EPS:
                    mira = P.get("fixo") or rr.choice(TIDS)
                    if j.momento == "alvo":
                        j.bater(onde(mira, P["sigma"], rr))
                    clique_em = j.tempo + P["spam"]
            elif j.momento == "alvo":
                if visto != j.indice:          # aparador novo: planeja o clique
                    visto = j.indice
                    t = max(0.05, rr.gauss(*P["reac"])) + max(0.05, rr.gauss(*P["mao"]))
                    if rr.random() < P["lapso"]:
                        t += P["lapso_s"]
                    clique_em = j.tempo + t
                if clique_em is not None and j.tempo >= clique_em - EPS:
                    ev = j.bater(onde(j.alvo[0], P["sigma"], rr))
                    if ev == "fora":
                        clique_em = j.trava_ate + P["corr"]
                    elif ev == "":
                        clique_em = j.trava_ate + EPS
                    else:
                        clique_em = None
        j.passo1()
    return j


def med(xs):
    return sum(xs) / len(xs) if xs else 0.0


# =================================================================== secoes
def sec_pads(n):
    print("\n## Aparador: acertos / foras / pontos / META (%%) / nota (%% do premio) / rodados / ouros, %d partidas por celula" % n)
    print("| perfil | " + " | ".join("nivel %d" % lv for lv in (0, 2, 3, 5)) + " |")
    print("|---|---|---|---|---|")
    for p in ["parado", "afobado", "um_lugar", "distraido", "novato", "medio", "bom", "perfeito"]:
        cel = []
        for lv in (0, 2, 3, 5):
            r = [jogar(lv, p, 5000 + s) for s in range(n)]
            cel.append("%.1f / %.1f / %.0f / %.0f%% / %.0f%% / %.1f / %.1f" % (
                med([x.acertos for x in r]), med([x.foras for x in r]), med([x.pontos for x in r]),
                100 * med([x.venceu() for x in r]), 100 * med([x.nota() for x in r]), med([x.rodados for x in r]),
                med([x.ouros for x in r])))
        print("| %s | %s |" % (p, " | ".join(cel)), flush=True)
    print("\n## Aparadores que subiram por partida (media) e melhor sequencia (media), nivel 0 / 5")
    for p in ["distraido", "medio", "bom", "perfeito"]:
        r0 = [jogar(0, p, 5000 + s) for s in range(n)]
        r5 = [jogar(5, p, 5000 + s) for s in range(n)]
        print("- %s: %.1f / %.1f subiram; melhor sequencia %.1f / %.1f" % (p, med([x.indice for x in r0]), med([x.indice for x in r5]),
                                                                       med([x.melhor for x in r0]), med([x.melhor for x in r5])))


def sec_qa(n):
    print("\n## 1a partida da vida (primeira_vez), modelo do QA e perfis; %d jogadores por linha" % n)
    print("| perfil | nivel | acertos (media) | >= 10 acertos | 1o aparador (peito) acertado | foras | pontos | META |")
    print("|---|---|---|---|---|---|---|---|")
    for p in ("qa", "novato", "medio", "distraido"):
        for lv in (0, 2, 5):
            r = [jogar(lv, p, 90000 + s, primeira=True) for s in range(n)]
            prim = sum(1 for x in r if x.eventos.count("sobe") >= 1 and x.eventos[x.eventos.index("sobe") + 1] in ("acerto", "ouro"))
            print("| %s | %d | %.1f | %.1f%% | %.1f%% | %.1f | %.0f | %.0f%% |" % (
                p, lv, med([x.acertos for x in r]), 100 * med([x.acertos >= 10 for x in r]), 100 * prim / n,
                med([x.foras for x in r]), med([x.pontos for x in r]), 100 * med([x.venceu() for x in r])), flush=True)
    # pior caso do QA: tudo no nivel 5, 2a partida em diante (sem o slow)
    r = [jogar(5, "qa", 91000 + s, primeira=False) for s in range(n)]
    print("- QA, nivel 5, partidas seguintes: %.1f acertos, >= 10 em %.1f%%" % (med([x.acertos for x in r]), 100 * med([x.acertos >= 10 for x in r])))


# ---------------------------------------------------------------- sorteio com slot
def slot_de(k):
    """Vaga do convite: kinds[k].slot, ou o proprio id."""
    return DRAW["kinds"].get(k, {}).get("slot", k) if k else ""


def peso_slot(s, k_exemplo):
    sl = DRAW.get("slots", {})
    if s in sl:
        return float(sl[s].get("weight", 1.0))
    return float(DRAW["kinds"].get(k_exemplo, {}).get("weight", 1.0))


def sortear(eleg, ultimo, seguidos, warm, u):
    """Regra pura da P2d (P2c com VAGAS). eleg na ordem do data; u em [0, 1). seguidos = vezes seguidas que a VAGA do ultimo saiu.
    1) a vaga do ultimo, se ja saiu max_repeat vezes seguidas, sai da lista inteira (se sobrar alguem);
    2) AQUECIDO guardado: saem os que dao AQUECIDO (se sobrar alguem);
    3) sorteio da VAGA: peso = slots[s].weight (sem slot: weight do proprio id), x last_mult se for a vaga do ultimo;
    4) dentro da vaga, com o mesmo u (a posicao dentro do pedaco da vaga): peso = weight do id, x last_mult se for o proprio ultimo."""
    kinds = DRAW["kinds"]
    if not eleg:
        return ""
    lista = list(eleg)
    sult = slot_de(ultimo)
    if ultimo and seguidos >= DRAW["max_repeat"]:
        sem = [k for k in lista if slot_de(k) != sult]
        if sem:
            lista = sem
    if warm and DRAW.get("warm_excludes", True):
        sem = [k for k in lista if not kinds.get(k, {}).get("gives_warm", False)]
        if sem:
            lista = sem
    if len(lista) == 1:
        return lista[0]
    vagas = []                     # [(slot, [ids])] na ordem da 1a aparicao
    for k in lista:
        s = slot_de(k)
        for v in vagas:
            if v[0] == s:
                v[1].append(k)
                break
        else:
            vagas.append((s, [k]))
    pesos = []
    for s, ks in vagas:
        w = peso_slot(s, ks[0])
        if ultimo and s == sult:
            w *= DRAW["last_mult"]
        pesos.append(w)
    tot = sum(pesos)
    if tot <= 0:
        return lista[0]
    x, acc = u * tot, 0.0
    esc, dentro = len(vagas) - 1, 0.0
    for i, w in enumerate(pesos):
        if x < acc + w:
            esc, dentro = i, ((x - acc) / w if w > 0 else 0.0)
            break
        acc += w
    else:
        dentro = 1.0 - 1e-12
    ks = vagas[esc][1]
    if len(ks) == 1:
        return ks[0]
    pk = [float(kinds.get(k, {}).get("weight", 1.0)) * (DRAW["last_mult"] if k == ultimo else 1.0) for k in ks]
    tk = sum(pk)
    if tk <= 0:
        return ks[0]
    y, acc2 = dentro * tk, 0.0
    for k, w in zip(ks, pk):
        acc2 += w
        if y < acc2:
            return k
    return ks[-1]


def sec_sorteio(n):
    print("\n## Sorteio (regra pura com slot), %d convites por cenario, 12 convites por campanha" % n)
    print("| cenario | parte de cada um | treino (Choque+Aparador) | repete o anterior | 3 iguais | 1a Demonstracao no convite 1/2/3/4+ |")
    print("|---|---|---|---|---|---|")
    for nome, eleg, pluta, fn in (("P2c (main): Choque + Demo, vence", ["spar", "demo"], 0.5, p2c.sortear),
                                  ("P2c (main): Choque + Demo, sem AQUECIDO", ["spar", "demo"], None, p2c.sortear),
                                  ("P2d, NAO Muay Thai, vence (= main?)", ["spar", "demo"], 0.5, sortear),
                                  ("P2d, Muay Thai, vence", ["spar", "pads", "demo"], 0.5, sortear),
                                  ("P2d, Muay Thai, sem AQUECIDO", ["spar", "pads", "demo"], None, sortear),
                                  ("P2d, Muay Thai, guarda o AQUECIDO e nao luta", ["spar", "pads", "demo"], 0.0, sortear)):
        rng = random.Random(42)
        cont = {k: 0 for k in eleg}
        rep = tri = camp = 0
        primeira = [0, 0, 0, 0]
        while sum(cont.values()) < n:
            camp += 1
            ult, seg, warm, hist = "", 0, False, []
            for i in range(12):
                k = fn(eleg, ult, seg, warm, rng.random())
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
        tr = cont.get("spar", 0) + cont.get("pads", 0)
        print("| %s | %s | %.0f%% | %.0f%% | %d | %s |" % (nome, " / ".join("%s %.0f%%" % (k, 100 * v / tot) for k, v in cont.items()),
                                                          100 * tr / tot, 100 * rep / tot, tri,
                                                          " / ".join("%.0f%%" % (100 * x / camp) for x in primeira)))
    # identidade: para quem nao tem o Aparador, a regra nova da o mesmo que a da P2c em qualquer u
    ok = tot = 0
    rr = random.Random(7)
    for _ in range(200000):
        eleg = rr.choice([["spar", "demo"], ["spar"], ["demo"]])
        ult = rr.choice(["", "spar", "demo"])
        seg = rr.randint(0, 3) if ult else 0
        w, u = rr.random() < 0.5, rr.random()
        tot += 1
        ok += sortear(eleg, ult, seg, w, u) == p2c.sortear(eleg, ult, seg, w, u)
    print("- identidade sem Aparador (P2d == P2c em %d sorteios aleatorios): %d iguais" % (tot, ok))
    # identidade de VAGA: o Muay Thai tem a mesma sequencia de vagas da main (Aparador conta como Choque), com as mesmas sementes
    ok = tot = 0
    rr = random.Random(11)
    for _ in range(20000):
        ua, sa, ub, sb, w = "", 0, "", 0, False
        for i in range(12):
            u = rr.random()
            ka = p2c.sortear(["spar", "demo"], ua, sa, w, u)
            kb = sortear(["spar", "pads", "demo"], ub, sb, w, u)
            tot += 1
            ok += ka == ("spar" if kb == "pads" else kb)
            sa = sa + 1 if ka == ua else 1
            ua = ka
            sb = sb + 1 if (ub and slot_de(kb) == slot_de(ub)) else 1
            ub = kb
            if DRAW["kinds"][ka].get("gives_warm") and rr.random() < 0.7:
                w = True
            elif w and rr.random() < 0.5:
                w = False
    print("- identidade de vaga (Muay Thai x main, mesmos u, %d convites): %d com a mesma vaga" % (tot, ok))


def sec_ritmo():
    """Convites por hora de sala: o relogio nao depende do tipo, entao o numero e o mesmo. Conta do relogio da main
    (1o aos first_after_s, depois a cada interval_s; ignorado) numa sessao de 1 h e 4 h de sala."""
    I = MG["invite"]
    print("\n## Ritmo: convites por hora de sala (relogio da main, igual para os 3 tipos)")
    for h in (1, 4, 10):
        t, n = I["first_after_s"], 0
        while t <= h * 3600:
            n += 1
            t += I["interval_s"]
        print("- %d h de sala: %d convites = %.2f/h (main e P2d: o sorteio escolhe o tipo, nao cria convite)" % (h, n, n / h))


def sec_casos():
    seq = [("chest", False), ("high", False), ("low", False), ("mid", False), ("low", True), ("high", False), ("low", False),
           ("chest", False), ("low", False), ("mid", False)] * 10
    print("\n## Casos exatos (seq = %s ... x10; nivel 0; primeira_vez false; passo k = k-esima chamada de passo(0.02))" % seq[:10])

    def roteiro(nome, acoes, nivel=0, primeira=False, s=seq):
        j = Aparador(nivel, s, primeira)
        log = []
        k = 0
        acoes = sorted(acoes)
        i = 0
        while j.fase != "fim" and k < 3000:
            while i < len(acoes) and acoes[i][0] == k:
                ev = j.bater(acoes[i][1])
                log.append("%d:%s->%s" % (k, acoes[i][1] or "fora", ev or "ignorado"))
                i += 1
            j.passo1()
            k += 1
        print("- %s: pontos %d, acertos %d, foras %d, perdidos %d, ouros %d, rodados %d, subiram %d, melhor %d, nota %.4f, META %s; %s" % (
            nome, j.pontos, j.acertos, j.foras, j.perdidos, j.ouros, j.rodados, j.indice, j.melhor, j.nota(), j.venceu(), log[:12]))
        return j

    # tempos de subida sem cliques
    j = Aparador(0, seq)
    subidas = []
    k = 0
    while j.fase != "fim":
        n0 = j.indice
        j.passo1()
        k += 1
        if j.indice != n0:
            subidas.append((k - 1, round(j.tempo, 2), j.alvo[0], round(j.alvo_ate, 2)))
    print("  subidas sem clique (passo, tempo, alvo, baixa em): %s ... total %d" % (subidas[:5], len(subidas)))
    jp = Aparador(0, seq, True)
    k = 0
    while jp.indice < 2:
        jp.passo1()
        k += 1
    print("  primeira_vez: 2o aparador sobe no passo %d, tempo %.2f, baixa em %.2f" % (k - 1, jp.tempo, jp.alvo_ate))
    roteiro("A1 parado", [])
    # 1o aparador sobe no passo 125 (tempo 0,50): fica ate 2,10
    roteiro("A2 acerta o 1o (peito) no passo 150", [(150, "chest")])
    roteiro("A3 clica fora no 150 e acerta no 160 (travado) e no 170", [(150, "high"), (160, "chest"), (170, "chest")])
    roteiro("A4 clique sem aparador (passo 110)", [(110, "chest")])
    # acerta tudo o mais cedo possivel: 1 passo depois de subir
    j = Aparador(0, seq)
    k = 0
    log = []
    while j.fase != "fim":
        if j.momento == "alvo" and j.fase == "jogando":
            ev = j.bater(j.alvo[0])
            log.append(ev)
        j.passo1()
        k += 1
    print("- A5 perfeito instantaneo (bate no passo em que ve o aparador): pontos %d, acertos %d, ouros %d, rodados %d, eventos %s" % (
        j.pontos, j.acertos, j.ouros, j.rodados, log[:12]))
    # B: bate em todo aparador `atraso` passos depois de ele subir (no aparador certo), com foras forcados nos indices de `fora_em`
    def bate_atrasado(nome, atraso, fora_em=(), nivel=0, primeira=False):
        j = Aparador(nivel, seq, primeira)
        sub_k = None
        k = 0
        det = []
        while j.fase != "fim":
            if j.momento == "alvo" and sub_k is None:
                sub_k = k
            if j.momento == "alvo" and sub_k is not None and k == sub_k + atraso:
                i = j.indice
                alvo = j.alvo
                ev = j.bater("" if i in fora_em else alvo[0])
                det.append("#%d %s%s k%d c%d m%d p%d %s" % (i, alvo[0], "*" if alvo[1] else "", k, j.combo, j.marcas, j.pontos, ev))
            if j.momento != "alvo":
                sub_k = None
            j.passo1()
            k += 1
        print("- %s: pontos %d, acertos %d, foras %d, perdidos %d, ouros %d, rodados %d, subiram %d, melhor %d, nota %.4f, META %s" % (
            nome, j.pontos, j.acertos, j.foras, j.perdidos, j.ouros, j.rodados, j.indice, j.melhor, j.nota(), j.venceu()))
        print("    " + "; ".join(det[:14]))
        return j
    bate_atrasado("B1 bate 25 passos (0,50 s) depois de subir, nivel 0", 25)
    bate_atrasado("B2 igual, mas clica fora no 6o aparador", 25, fora_em=(6,))
    bate_atrasado("B3 bate 25 passos depois, nivel 5", 25, nivel=5)
    bate_atrasado("B4 bate 40 passos (0,80 s) depois, nivel 5 (a sequencia acelera e ele passa a perder)", 40, nivel=5)
    bate_atrasado("B5 bate 25 passos depois, nivel 0, primeira_vez", 25, primeira=True)
    for c in (0, 4, 5, 9, 10, 30):
        t = tier_de(c)
        print("  tier(combo %d): vida x%.2f, espera %.2f, bonus %d" % (c, t["life_mult"], t["gap_s"], t["bonus"]))
    rng = random.Random(0)
    rng_seq = sequencia_de(rng)
    print("  sequencia_de(random.Random(0)) (so referencia do Python; o Godot usa o seu rng): %s" % rng_seq[:8])
    for (u1, ant) in ((0.0, "chest"), (0.35, "chest"), (0.99, "chest"), (0.30, "high"), (0.50, "low")):
        ids = [t for t in TIDS if t != ant]
        tot = sum(TGT[t]["weight"] for t in ids)
        x, acc, esc = u1 * tot, 0.0, ids[-1]
        for t in ids:
            acc += TGT[t]["weight"]
            if x < acc:
                esc = t
                break
        print("  posicao(u1=%.2f, anterior=%s) = %s" % (u1, ant, esc))
    print("  treino com nota: pontos 0 -> %.4f; 20 -> %.4f; 40 -> %.4f; 55 -> %.4f" % tuple(
        A["reward"]["floor"] + (1 - A["reward"]["floor"]) * min(1.0, p / A["goal"]) for p in (0, 20, 40, 55)))
    for k_, (eleg, ult, seg, warm, u) in enumerate([
            (["spar", "pads", "demo"], "", 0, False, 0.24), (["spar", "pads", "demo"], "", 0, False, 0.26),
            (["spar", "pads", "demo"], "", 0, False, 0.49), (["spar", "pads", "demo"], "", 0, False, 0.51),
            (["spar", "pads", "demo"], "pads", 1, False, 0.20), (["spar", "pads", "demo"], "pads", 1, False, 0.30),
            (["spar", "pads", "demo"], "demo", 2, False, 0.49), (["spar", "pads", "demo"], "demo", 2, False, 0.51),
            (["spar", "pads", "demo"], "", 0, True, 0.0), (["spar", "pads", "demo"], "demo", 2, True, 0.30),
            (["spar", "pads", "demo"], "demo", 2, True, 0.70), (["spar", "pads", "demo"], "pads", 2, False, 0.40),
            (["spar", "demo"], "spar", 1, False, 0.30), (["spar", "demo"], "spar", 1, False, 0.34)]):
        print("  P%d sortear(%s, ultimo=%r, seguidos=%d, warm=%s, u=%.2f) = %s" % (k_ + 1, eleg, ult, seg, warm, u, sortear(eleg, ult, seg, warm, u)))


# ---------------------------------------------------------------- teto: Aparador no sorteio do Muay Thai, na corrida da 8b4
def _instalar_regra():
    import fase7a2_sim as f72
    _orig_jogar = f72.Carreira7a2._jogar

    def _elegiveis(self):
        out = []
        if self.arte:
            out.append("spar")
            if self.arte == "muay_thai":
                out.append("pads")
        if f72.JA_CINTO[0] or self.cinturao:
            out.append("flyers")
        return out

    def _escolher(self, eleg):
        e = ["demo" if k == "flyers" else k for k in eleg]
        hist = self.__dict__.setdefault("_p2c_hist", [])
        ult = hist[-1] if hist else ""
        seg = 0
        for k in reversed(hist):
            if slot_de(k) != slot_de(ult):
                break
            seg += 1
        u = random.Random(p2c.semente_convite(1, len(hist)) + int(self.inv_s * 1000)).random()
        k = sortear(e, ult, seg, self.quente, u)
        hist.append(k)
        return "flyers" if k == "demo" else k

    def _jogar(self, tipo):
        if tipo != "pads":
            return _orig_jogar(self, tipo)
        # mesmo formato do Choque (30 s + contagem + overhead; treino pela divisao do aparelho; META = AQUECIDO):
        # roda o do Choque com o max_seconds do Aparador e conta a partida a parte
        S = f72.MG["spar"]["reward"]
        velho = S["max_seconds"]
        S["max_seconds"] = A["reward"]["max_seconds"]
        try:
            _orig_jogar(self, "spar")
        finally:
            S["max_seconds"] = velho
        self.n_conv["spar"] -= 1
        self.n_conv["pads"] = self.n_conv.get("pads", 0) + 1

    f72.Carreira7a2._elegiveis = _elegiveis
    f72.Carreira7a2._escolher = _escolher
    f72.Carreira7a2._jogar = _jogar


def sec_teto():
    os.environ.setdefault("SIM_STUDY", "own")
    os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")
    import fase8b4_sim as b4  # noqa: F401
    print("regra do convite: sorteio P2d (slot: Choque e Aparador dividem a vaga do Choque)", flush=True)
    b4.b2.sec_teto()


if os.environ.get("SIM_P2D_TETO") == "1":   # nos processos filhos (spawn) a regra tem de estar instalada tambem
    os.environ.setdefault("SIM_STUDY", "own")
    os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")
    os.environ.setdefault("SIM_COMBOS", "muay_thai:1,muay_thai:2")
    import fase8b4_sim as _b4  # noqa: E402,F401
    _instalar_regra()


def main():
    secs = sys.argv[1:] or ["pads", "qa", "sorteio", "ritmo", "casos"]
    if "pads" in secs:
        sec_pads(int(os.environ.get("SIM_NA", "400")))
    if "qa" in secs:
        sec_qa(int(os.environ.get("SIM_NQ", "5000")))
    if "sorteio" in secs:
        sec_sorteio(30000)
    if "ritmo" in secs:
        sec_ritmo()
    if "casos" in secs:
        sec_casos()
    if "teto" in secs:
        if os.environ.get("SIM_P2D_TETO") != "1":
            print("rode o teto com SIM_P2D_TETO=1 (a regra precisa estar instalada nos processos filhos)")
            return
        sec_teto()


if __name__ == "__main__":
    main()
