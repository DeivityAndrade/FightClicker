"""Simulacao do Polimento 2c (Demonstracao na praca, no lugar da Panfletagem) e do SORTEIO dos convites do seu Osmar.

Design: docs/fases/polimento2c-design.md. Valores: data/minigames.json (blocos "demo" e "invite.draw").
Reaproveita fase7a2_sim.py (Panfletagem, para comparar; os numeros dela ficam em fase7a2_sim.FLYERS_HIST desde que sairam do JSON) e, no teto, a corrida inteira da 8b4 (fase8b4_sim -> 8b3 -> 8b2 -> 8b1 ->
ronda2a), trocando so a ESCOLHA do convite (alternar -> sorteio). A Demonstracao dura o mesmo que a Panfletagem e paga a FAMA pela
mesma conta, entao no teto ela entra no lugar do "flyers" do simulador sem mudar mais nada.

Rodar (nao ha python no PATH):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento2c_sim.py [secao ...]
Secoes: demo (perfis x nivel, comparado com a Panfletagem), primeira (1a tabua na 1a tentativa), reacao (1a tabua no modelo
        do QA: reacao 0,25/0,30 s, erro +-0,08; SIM_NR jogadores), sorteio (regra pura),
        teto (corrida inteira da 8b4, 24 jogadores; SIM_P2C_REGRA=sorteio|alterna), casos (imprime os casos exatos do design).
Alavancas: SIM_ND (partidas por celula; 300), SIM_NF (jogadores do teto; 24), SIM_COMBOS, SIM_CPS, SIM_CTR_F, SIM_TETO_VARS.
"""
import json
import math
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
RAIZ = os.path.dirname(os.path.dirname(AQUI))

with open(os.path.join(RAIZ, "data", "minigames.json"), encoding="utf-8") as _fh:
    MG = json.load(_fh)
D = MG["demo"]
DRAW = MG["invite"].get("draw", {"last_mult": 0.5, "max_repeat": 2, "warm_excludes": True,
                                 "kinds": {"spar": {"weight": 1.0, "gives_warm": True}, "demo": {"weight": 1.0, "gives_warm": False}}})
PASSO = 0.02


# =================================================================== logica da Demonstracao (referencia exata do DemoLogica)
class Demo:
    def __init__(self, nivel, centros, primeira_vez=False):
        self.nivel = max(0, min(nivel, len(D["levels"]) - 1))
        self.L = D["levels"][self.nivel]
        self.centros = centros
        self.primeira = primeira_vez
        self.fase = "contagem"
        self.contagem = D["countdown_s"]
        self.tempo = 0.0
        self.estado = "pronto"   # pronto | carregando | golpe
        self.p = 0.0
        self.acertos = 0
        self.erros = 0
        self.cedo = 0
        self.tarde = 0
        self.tentativa = 0
        self.golpe_ate = 0.0
        self.segurando = False
        self.saiu = False
        self.eventos = []
        self._preparar()

    def _preparar(self):
        piles = D["piles"]
        pile = piles[min(self.acertos, len(piles) - 1)]
        FP = D["first_plank"]
        if self.acertos == 0:           # 1a tabua: sempre igual, em qualquer nivel (a frase de instrucao basta)
            c, w, f = FP["center"], FP["width"], FP["fill_s"]
        else:
            c = self.centros[self.tentativa % len(self.centros)]
            w = pile["width"] * self.L["width_mult"]
            f = self.L["fill_s"]
        self.z0 = max(D["zone_lo"], c - w / 2)
        self.z1 = min(D["zone_hi"], c + w / 2)
        if self.primeira:
            f *= D["first_time"]["slow_mult"]
        self.fill = f

    def apertar(self):
        if self.fase == "fim":
            return
        self.segurando = True
        if self.fase == "jogando" and self.estado == "pronto":
            self.estado = "carregando"
            self.p = 0.0

    def soltar(self):
        self.segurando = False
        if self.fase == "jogando" and self.estado == "carregando":
            self._resolver()

    def sair(self):
        if self.fase != "fim":
            self.saiu = True
            self.fase = "fim"

    def _resolver(self):
        if self.p < self.z0 - 1e-9:
            r = "cedo"
        elif self.p <= self.z1 + 1e-9:
            r = "acerto"
        else:
            r = "tarde"
        self.tentativa += 1
        if r == "acerto":
            self.acertos += 1
            self.golpe_ate = self.tempo + D["hit_s"]
        else:
            self.erros += 1
            if r == "cedo":
                self.cedo += 1
            else:
                self.tarde += 1
            self.golpe_ate = self.tempo + D["miss_s"]
        self.estado = "golpe"
        self.eventos.append(r)
        return r

    def passo1(self):
        """Um passo fixo de PASSO segundos."""
        if self.fase == "fim":
            return
        if self.fase == "contagem":
            self.contagem -= PASSO
            if self.contagem <= 1e-9:
                self.fase = "jogando"
                if self.segurando:
                    self.estado = "carregando"
                    self.p = 0.0
            return
        self.tempo += PASSO
        if self.estado == "carregando":
            self.p = min(1.0, self.p + PASSO / self.fill)
            if self.p >= 1.0 - 1e-9:
                self._resolver()          # passou do ponto: TARDE automatico
        elif self.estado == "golpe" and self.tempo >= self.golpe_ate - 1e-9:
            self.estado = "pronto"
            self._preparar()
            if self.segurando:
                self.estado = "carregando"
                self.p = 0.0
        if self.tempo >= D["duration_s"] - 1e-9:
            self.fase = "fim"
            self.eventos.append("fim")

    def nota(self):
        fl = D["reward"]["floor"]
        return fl + (1 - fl) * min(1.0, self.acertos / D["goal"])


def fama_demo(prize, acertos):
    R = D["reward"]
    nota = R["floor"] + (1 - R["floor"]) * min(1.0, acertos / D["goal"])
    return max(1, int(math.floor(max(R["min_fame"], R["fame_share"] * prize) * nota + 0.5)))


def centros_de(rng):
    return [rng.uniform(D["center_min"], D["center_max"]) for _ in range(int(D["centers_drawn"]))]


# =================================================================== robos
# sigma: erro do instante de soltar (s); vies (s, + = tarde); pensa: s entre ficar pronto e apertar; lapso: chance de soltar a esmo;
# tap: aperta e solta logo (afobado); segura: nunca solta (TARDE automatico).
PERFIS = {
    "parado":    None,
    "afobado":   {"tap": True, "pensa": 0.10},
    "distraido": {"sigma": 0.13, "vies": 0.02, "pensa": 0.9, "lapso": 0.25},
    "medio":     {"sigma": 0.09, "vies": 0.01, "pensa": 0.5, "lapso": 0.10},
    "bom":       {"sigma": 0.06, "vies": 0.0, "pensa": 0.35, "lapso": 0.03},
    "perfeito":  {"sigma": 0.0, "vies": 0.0, "pensa": 0.25, "lapso": 0.0},
    "novato":    {"sigma": 0.15, "vies": 0.05, "pensa": 1.2, "lapso": 0.0},   # nunca viu: so leu a frase
}


def jogar_demo(nivel, perfil, semente, primeira=False, ate_1a=False):
    rng = random.Random(semente)
    j = Demo(nivel, centros_de(rng), primeira)
    P = PERFIS[perfil]
    rr = random.Random(semente * 31 + 7)
    alvo_aperto = None
    alvo_p = None
    while j.fase != "fim":
        if P is not None and j.fase == "jogando":
            if j.estado == "pronto" and not j.segurando:
                if alvo_aperto is None:
                    alvo_aperto = j.tempo + max(0.0, rr.gauss(P["pensa"], 0.1 * P["pensa"]))
                if j.tempo >= alvo_aperto - 1e-9:
                    j.apertar()
                    alvo_aperto = None
                    if P.get("tap"):
                        alvo_p = rr.uniform(0.03, 0.30)
                    elif rr.random() < P.get("lapso", 0.0):
                        alvo_p = rr.uniform(0.15, 1.05)
                    else:
                        c = (j.z0 + j.z1) / 2
                        alvo_p = c + rr.gauss(P["vies"], P["sigma"]) / j.fill if P["sigma"] > 0 else c + P["vies"] / j.fill
            if j.estado == "carregando" and alvo_p is not None and j.p >= alvo_p - 1e-9:
                j.soltar()
                alvo_p = None
            if j.estado == "golpe" and j.segurando:
                j.soltar()
                alvo_p = None
            if ate_1a and j.tentativa >= 1:
                return j
        j.passo1()
    return j


# =================================================================== secoes
def sec_demo(n):
    import fase7a2_sim as f72
    prizes = [10, 30, 60, 100, 120, 200]
    print("\n## Demonstracao: acertos (media) / erros / tentativas / nota (%% do maximo), %d partidas; e a Panfletagem do mesmo perfil" % n)
    print("| perfil | " + " | ".join("nivel %d" % lv for lv in range(6)) + " | FAMA/partida demo / panf (media dos 6 niveis) | razao |")
    print("|---|" + "---|" * 8)
    for p in ["parado", "afobado", "distraido", "medio", "bom", "perfeito"]:
        cel = []
        fd = fp = 0.0
        for lv in range(6):
            r = [jogar_demo(lv, p, 5000 + s) for s in range(n)]
            nd = sum(x.nota() for x in r) / n
            pan = [f72.jogar_panfleto(lv, p, 9000 + s)[0] for s in range(n)]
            np_ = sum(f72.nota_panf(a) for a in pan) / n
            fd += sum(fama_demo(prizes[lv], x.acertos) for x in r) / n
            fp += sum(f72.fama_panf(prizes[lv], a) for a in pan) / n
            cel.append("%.1f / %.1f / %.1f / %.0f%% (panf %.0f%%)" % (sum(x.acertos for x in r) / n, sum(x.erros for x in r) / n,
                                                                 sum(x.tentativa for x in r) / n, 100 * nd, 100 * np_))
        print("| %s | %s | %.1f / %.1f | %.2f |" % (p, " | ".join(cel), fd / 6, fp / 6, (fd / fp) if fp else 0), flush=True)


def sec_primeira(n):
    print("\n## 1a tabua na 1a tentativa (primeira vez na vida), %d jogadores por linha" % n)
    print("| perfil | nivel 0 | nivel 2 | nivel 5 | partida inteira na 1a vez: acertos (nivel 0) |")
    print("|---|---|---|---|---|")
    for p in ["novato", "distraido", "medio"]:
        cel = []
        for lv in (0, 2, 5):
            ok = sum(1 for s in range(n) if jogar_demo(lv, p, 700 + s, primeira=True, ate_1a=True).acertos == 1)
            cel.append("%.1f%%" % (100.0 * ok / n))
        r = [jogar_demo(0, p, 700 + s, primeira=True) for s in range(min(n, 300))]
        print("| %s | %s | %.1f |" % (p, " | ".join(cel), sum(x.acertos for x in r) / len(r)))


def sec_reacao(n, reacoes=(0.25, 0.30)):
    """Modelo do QA (tests/qa_p2c_primeira.gd): 1a tabua, reacao fixa, erro uniforme +-0,08 na barra.
    A = mira no centro e solta 'reacao' depois de ver o ponteiro chegar (atraso puro); B = solta 'reacao' depois de o
    ponteiro ENTRAR no verde; C = compensa a reacao e mira no centro. Meta do criterio 1: A >= 90% na 1a vez e depois."""
    print("\n## 1a tabua, modelo do QA (erro uniforme +-0,08 na barra), %d jogadores por linha" % n)
    print("| reacao | partida | faixa | fill | A centro+atraso (tarde / cedo) | B entrou+atraso | C compensa |")
    print("|---|---|---|---|---|---|---|")
    rng = random.Random(12345)
    cent = [0.7] * 4
    for reac in reacoes:
        for primeira in (True, False):
            res = {"A": 0, "B": 0, "C": 0, "tA": 0, "cA": 0}
            j0 = Demo(0, cent, primeira)
            for _ in range(n):
                for modo in ("A", "B", "C"):
                    j = Demo(0, cent, primeira)
                    lead = reac / j.fill
                    alvo = {"A": (j.z0 + j.z1) / 2 + lead, "B": j.z0 + lead, "C": (j.z0 + j.z1) / 2}[modo]
                    alvo += rng.uniform(-0.08, 0.08)
                    for _k in range(120):
                        j.passo1()
                    j.apertar()
                    g = 0
                    while j.p < alvo and j.fase != "fim" and g < 5000:
                        j.passo1()
                        g += 1
                        if j.estado != "carregando":
                            break
                    j.soltar()
                    if "acerto" in j.eventos:
                        res[modo] += 1
                    elif modo == "A":
                        res["tA" if "tarde" in j.eventos else "cA"] += 1
            print("| %.2f s | %s | %.2f-%.2f | %.4f s | %.1f%% (%.1f / %.1f) | %.1f%% | %.1f%% |" % (
                reac, "1a vez da vida" if primeira else "seguintes", j0.z0, j0.z1, j0.fill, 100.0 * res["A"] / n,
                100.0 * res["tA"] / n, 100.0 * res["cA"] / n, 100.0 * res["B"] / n, 100.0 * res["C"] / n), flush=True)


# ---------------------------------------------------------------- sorteio
def sortear(eleg, ultimo, seguidos, warm, u):
    """Regra pura (referencia exata do jogo). eleg: lista na ordem do data. u em [0, 1)."""
    kinds = DRAW["kinds"]
    if not eleg:
        return ""
    # 1) nunca max_repeat + 1 iguais seguidos (se sobrar outro)
    if seguidos >= DRAW["max_repeat"]:
        sem = [k for k in eleg if k != ultimo]
        if sem:
            eleg = sem
    # 2) AQUECIDO guardado: sai quem da AQUECIDO (se sobrar outro)
    if warm and DRAW.get("warm_excludes", True):
        sem = [k for k in eleg if not kinds.get(k, {}).get("gives_warm", False)]
        if sem:
            eleg = sem
    if len(eleg) == 1:
        return eleg[0]
    pesos = []
    for k in eleg:
        w = float(kinds.get(k, {}).get("weight", 1.0))
        if k == ultimo:
            w *= DRAW["last_mult"]
        pesos.append(w)
    tot = sum(pesos)
    if tot <= 0:
        return eleg[0]
    x = u * tot
    acc = 0.0
    for k, w in zip(eleg, pesos):
        acc += w
        if x < acc:
            return k
    return eleg[-1]


def semente_convite(campanha, n):
    return DRAW.get("seed_a", 1000003) * campanha + DRAW.get("seed_b", 7919) * n + DRAW.get("seed_c", 17)


def sec_sorteio(n):
    print("\n## Sorteio dos convites (regra pura), %d convites por cenario" % n)
    print("| cenario | parte de cada um | repete o anterior | 3 iguais seguidos | convites ate a 1a Demonstracao (1/2/3/4+) |")
    print("|---|---|---|---|---|")
    for nome, eleg, pluta in (("P2c: Choque + Demo, vai em tudo e vence (AQUECIDO)", ["spar", "demo"], 0.5),
                              ("P2c: Choque + Demo, sem AQUECIDO (perde/ignora)", ["spar", "demo"], None),
                              ("P2d (previa): Choque + arte + Demo, vence", ["spar", "art", "demo"], 0.5),
                              ("P2d (previa): Choque + arte + Demo, sem AQUECIDO", ["spar", "art", "demo"], None)):
        DRAW["kinds"].setdefault("art", {"weight": 1.0, "gives_warm": True})
        rng = random.Random(42)
        cont = {k: 0 for k in eleg}
        rep = tri = 0
        primeira = [0, 0, 0, 0]
        camp = 0
        while sum(cont.values()) < n:
            camp += 1
            ult, seg, warm = "", 0, False
            hist = []
            for i in range(12):   # ~12 convites por campanha forte
                k = sortear(eleg, ult, seg, warm, rng.random())
                cont[k] += 1
                if hist and hist[-1] == k:
                    rep += 1
                if len(hist) >= 2 and hist[-1] == k and hist[-2] == k:
                    tri += 1
                hist.append(k)
                seg = seg + 1 if k == ult else 1
                ult = k
                if pluta is not None and DRAW["kinds"][k].get("gives_warm"):
                    warm = True
                if warm and rng.random() < pluta:
                    warm = False   # luta entre um convite e o outro gasta o AQUECIDO
            fd = hist.index("demo") if "demo" in hist else 99
            primeira[min(fd, 3)] += 1
        tot = sum(cont.values())
        print("| %s | %s | %.0f%% | %d | %s |" % (nome, " / ".join("%s %.0f%%" % (k, 100 * v / tot) for k, v in cont.items()),
                                                100 * rep / tot, tri, " / ".join("%.0f%%" % (100 * x / camp) for x in primeira)))
    DRAW["kinds"].pop("art", None)


# ---------------------------------------------------------------- casos exatos
def sec_casos():
    print("\n## Casos exatos da Demonstracao (1a tabua = first_plank; depois centros[tentativa] de [0.60, 0.80, 0.65, 0.75] x 16, nivel 0, primeira_vez false)")
    cent = [0.60, 0.80, 0.65, 0.75] * 16

    def roteiro(nome, acoes, nivel=0, primeira=False):
        j = Demo(nivel, cent, primeira)
        log = []
        t = 0
        acoes = sorted(acoes)
        i = 0
        while j.fase != "fim" and t < 2000:
            while i < len(acoes) and acoes[i][0] == t:
                if acoes[i][1] == "a":
                    j.apertar()
                else:
                    j.soltar()
                i += 1
            j.passo1()
            t += 1
        print("- %s: acertos %d, erros %d (cedo %d, tarde %d), tentativas %d, eventos %s, nota %.4f, FAMA (Dudu 10 / Kid 200) %d / %d" % (
            nome, j.acertos, j.erros, j.cedo, j.tarde, j.tentativa, j.eventos[:8], j.nota(), fama_demo(10, j.acertos), fama_demo(200, j.acertos)))
        return j

    # passo 100 = fim da contagem (2 s). fill da 1a tabua no nivel 0 = 1,5 x 1,3 = 1,95 s -> p sobe 0,02/1,95 por passo.
    roteiro("C1 parado", [])
    roteiro("C2 segura sempre", [(0, "a")])
    roteiro("C3 1a tabua no meio (aperta no passo 101, solta no 101+68)", [(101, "a"), (169, "s")])
    roteiro("C4 1a tabua cedo (solta 20 passos depois)", [(101, "a"), (121, "s")])
    j = Demo(0, cent)
    print("  zona da 1a tabua nivel 0: z0 %.4f z1 %.4f fill %.4f; nivel 5: " % (j.z0, j.z1, j.fill), end="")
    j5 = Demo(5, cent)
    print("z0 %.4f z1 %.4f fill %.4f; nivel 0 primeira vez: fill %.4f" % (j5.z0, j5.z1, j5.fill, Demo(0, cent, True).fill))
    for k, (u, ult, seg, warm, eleg) in enumerate([
            (0.10, "", 0, False, ["spar", "demo"]), (0.60, "", 0, False, ["spar", "demo"]),
            (0.30, "spar", 1, False, ["spar", "demo"]), (0.34, "spar", 1, False, ["spar", "demo"]),
            (0.0, "spar", 2, False, ["spar", "demo"]), (0.99, "demo", 2, False, ["spar", "demo"]),
            (0.0, "", 0, True, ["spar", "demo"]), (0.5, "demo", 2, True, ["spar", "demo"]), (0.5, "", 0, False, ["demo"]),
            (0.5, "", 0, False, ["spar"])]):
        print("  S%d sortear(%s, ultimo=%r, seguidos=%d, warm=%s, u=%.2f) = %s" % (k + 1, eleg, ult, seg, warm, u, sortear(eleg, ult, seg, warm, u)))
    for c, nn in ((1, 0), (2, 0), (2, 3), (7, 12)):
        print("  semente_convite(campanha=%d, n=%d) = %d" % (c, nn, semente_convite(c, nn)))


# ---------------------------------------------------------------- teto: troca so a escolha do convite na corrida da 8b4
REGRA = os.environ.get("SIM_P2C_REGRA", "sorteio")


def _instalar_regra():
    import fase7a2_sim as f72

    def _escolher(self, eleg):
        if REGRA == "alterna":
            return _orig(self, eleg)
        e = ["demo" if k == "flyers" else k for k in eleg]
        hist = self.__dict__.setdefault("_p2c_hist", [])
        ult = hist[-1] if hist else ""
        seg = 0
        for k in reversed(hist):
            if k != ult:
                break
            seg += 1
        u = random.Random(semente_convite(1, len(hist)) + int(self.inv_s * 1000)).random()
        k = sortear(e, ult, seg, self.quente, u)
        hist.append(k)
        return "flyers" if k == "demo" else k

    _orig = f72.Carreira7a2._escolher
    f72.Carreira7a2._escolher = _escolher


def sec_teto():
    os.environ.setdefault("SIM_STUDY", "own")
    os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")
    import fase8b4_sim as b4  # noqa: F401  (traz a corrida inteira)
    print("regra do convite: %s" % REGRA, flush=True)
    b4.b2.sec_teto()


if os.environ.get("SIM_P2C_TETO") == "1":   # nos processos filhos (spawn) a regra tem de estar instalada tambem
    os.environ.setdefault("SIM_STUDY", "own")
    os.environ.setdefault("SIM_BOSS_REQ", "lenda=110")
    import fase8b4_sim as _b4  # noqa: E402,F401
    _instalar_regra()


def main():
    secs = sys.argv[1:] or ["demo", "primeira", "reacao", "sorteio", "casos"]
    n = int(os.environ.get("SIM_ND", "300"))
    if "demo" in secs:
        import fase7a2_sim as f72
        f72.f7._init7(quieto=True)
        sec_demo(n)
    if "primeira" in secs:
        sec_primeira(1000)
    if "reacao" in secs:
        sec_reacao(int(os.environ.get("SIM_NR", "20000")))
    if "sorteio" in secs:
        sec_sorteio(20000)
    if "casos" in secs:
        sec_casos()
    if "teto" in secs:
        if os.environ.get("SIM_P2C_TETO") != "1":
            print("rode o teto com SIM_P2C_TETO=1 (a regra precisa estar instalada nos processos filhos)")
            return
        sec_teto()


if __name__ == "__main__":
    main()
