"""Simulacao da Fase 12a (ESCADA DE PAPEL no dojo + RECORDE DA ESCOLA + no repetivel 'Costume da casa'). Design: docs/fases/fase12a-design.md.
Valores: data/escada.json (o Designer e dono dos valores; o simulador le dele, o arquivo e obrigatorio).

Roda em cima do fase11a_sim.py (pilha inteira ate o John). So ACRESCENTA:
  1. carreira: TODAS as estadias no dojo de cada linhagem (nao para na 1a), gravadas de 15 em 15 s (F/A/R, renda), estadia de
     SIM_12A_STINT s (padrao 3600); e por campanha: duracao, Legado ganho, Legado que sobrou depois das compras do robo;
  2. a escada: o adversario de cada andar (montagem por formula, igual em toda campanha), o andar marcado (chefe conhecido x mult);
  3. medidas: andares por minuto em cada estadia (robo VERDE: luta quando a previa >= 90%; robo TIPICO: luta quando >= 60%), parede,
     recorde da escola campanha a campanha (com o Legado do recorde e o no repetivel), Legado/hora escada x campanha nova.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase12a_sim.py [secao ...]
Secoes:
  carreira   SIM_N12A (8) x SIM_K12A (20) x combinacoes (SIM_COMBOS); grava SIM_12A_OUT/<arte>@<k>.json
  montagem   os 40 primeiros andares (nome, corpo, cor, traco, vetor) e as checagens (vizinhos, ciclo do traco)
  subida     com as estadias gravadas: andar por minuto na 1a campanha depois do fim (do minuto da vitoria sobre o John) e nas seguintes
  escola     a linhagem inteira depois do fim: recorde por campanha, Legado do recorde, nivel do no, campanhas para +10 andares,
             Legado/hora escada x passar o posto (grava o cache _escola_cache.json em SIM_12A_OUT)
  escola_rel so o relatorio da escola, do cache (para mexer no custo do no: SIM_12A_NODE="base,crescimento,teto")
  exportar   tests/data/fase12a_casos.json (montagem, vetores, Legado do recorde, custo do no, lutas exatas de 3 andares)
Alavancas: SIM_12A_STINT, SIM_N12A, SIM_K12A, SIM_12A_OUT, SIM_12A_NPREV (sementes da previa do robo; 60), SIM_12A_BANDS ("1:1.09,31:1.1,..."),
SIM_12A_BASE (forca do andar 1 / John), SIM_12A_NODE, SIM_12A_COMBOS, SIM_12A_ROBO (tipico|verde), SIM_12A_SAIDA, SIM_12A_MAX, SIM_12A_REP, SIM_PROC.
"""
import copy
import json
import math
import os
import random
import sys
from multiprocessing import Pool

os.environ["SIM_11A_STINT"] = os.environ.get("SIM_12A_STINT", "3600")
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase11a_sim as fa  # noqa: E402

g2, f1, d1, f8, P, b1, b2 = fa.g2, fa.f1, fa.d1, fa.f8, fa.P, fa.b1, fa.b2
med, pct, mm, NOME = fa.med, fa.pct, fa.mm, fa.NOME
RAIZ = fa.RAIZ
TATS = fa.TATS
JOHN = fa.JOHN

with open(os.path.join(RAIZ, "data", "escada.json"), encoding="utf-8") as _fh:
    ESC = json.load(_fh)
if os.environ.get("SIM_12A_BANDS"):          # "1:1.09,21:1.11,..."
    ESC["curve"]["bands"] = [[int(x.split(":")[0]), float(x.split(":")[1])] for x in os.environ["SIM_12A_BANDS"].split(",")]
if os.environ.get("SIM_12A_NODE"):            # "base,crescimento,teto"
    _b, _g, _c = (float(x) for x in os.environ["SIM_12A_NODE"].split(","))
    ESC["repeat_node"].update({"cost_base": _b, "cost_growth": _g, "cost_cap": _c})
if os.environ.get("SIM_12A_BASE"):
    ESC["curve"]["first_floor_mult"] = float(os.environ["SIM_12A_BASE"])

# =================================================================== 1. carreira: todas as estadias no dojo
PASSO = 15.0
_T = {"recs": {}, "camp": []}
_tl_base = fa._tl_ant          # o talvez_lutar da 10f2 (sem o gravador da 11a)
_rodar_base = fa._rodar_ant    # o rodar da 10f2 (sem o Parar da 11a)


def _talvez12(self):
    _tl_base(self)
    dj = self.__dict__.get("dj10")
    if dj is None:
        return
    rec = _T["recs"].get(self.k)
    if rec is None:
        rec = {"k": self.k, "t0": dj["t0"], "art": self.arte, "traj": [], "total0": float(b2._renda(self)), "B": float(dj["B"])}
        _T["recs"][self.k] = rec
    dt = self.t - dj["t0"]
    if not rec["traj"] or dt >= rec["traj"][-1][0] + PASSO - 1e-9:
        rec["traj"].append([round(dt, 2)] + [float(x) for x in self.attr] + [float(b2._renda(self))])


def _rodar12(self):
    if getattr(self, "_r12", False):
        return _rodar_base(self)
    self._r12 = True
    r = _rodar_base(self)
    try:
        g = float(self.legado_ganho())
    except Exception:  # noqa: BLE001
        g = None
    dj = self.__dict__.get("dj10")
    _T["camp"].append({"k": self.k, "t": float(self.t), "fim": (self.fim or ("?",))[0], "ganho": g,
                       "dojo": dj is not None, "t0": float(dj["t0"]) if dj else None})
    return r


P.r2.Carreira2a.talvez_lutar = _talvez12
P.r2.Carreira2a.rodar = _rodar12

KEEP = ("k", "fim", "t", "ganho", "legado_sobra", "nos_depois")


def seq(args):
    _T["recs"] = {}
    _T["camp"] = []
    out = g2.seq(args)
    recs = out[0] if isinstance(out, tuple) else out
    slim = []
    for r in recs or []:
        if isinstance(r, dict):
            slim.append({k: r[k] for k in KEEP if k in r})
    return {"stays": [v for _, v in sorted(_T["recs"].items())], "camp": list(_T["camp"]), "recs": slim}


OUT = os.environ.get("SIM_12A_OUT", os.path.join(os.environ.get("TEMP", "."), "f12a_estadias"))


def sec_carreira():
    n = int(os.environ.get("SIM_N12A", "8"))
    K = int(os.environ.get("SIM_K12A", "20"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        os.environ["SIM_9A_B"] = ""
        os.environ["SIM_STAY8"] = "0"
        tarefas = [b1._tarefa(4, s, K, a) for s in range(n)]
        with Pool(f8._proc(), initializer=d1._init_w, initargs=(a, k, True)) as pool:
            res = pool.map(seq, tarefas, chunksize=1)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s (%d de %d chegaram ao dojo)" % (nome, sum(1 for x in res if x["stays"]), n), flush=True)


def carregar_linhagens(pasta=None):
    pasta = pasta or OUT
    out = {}
    for f in sorted(os.listdir(pasta)):
        if f.endswith(".json") and "@" in f:
            a, k = f[:-5].split("@")
            with open(os.path.join(pasta, f), encoding="utf-8") as fh:
                out[(a, int(k))] = json.load(fh)
    return out


# =================================================================== 2. montagem do andar (formula; a mesma do jogo, design §3)
def _dados_adv():
    out = {}
    for f in ("opponents.json", "league_regional.json", "league_national.json", "league_world.json", "league_secret.json"):
        with open(os.path.join(RAIZ, "data", f), encoding="utf-8") as fh:
            J = json.load(fh)
        L = J.get("opponents", []) if isinstance(J, dict) else J
        for o in L:
            out[o["id"]] = o
    return out


ADV = _dados_adv()


def crescimento(j):
    """Crescimento do andar j-1 para o andar j: o da faixa (curve.bands = [[a_partir_do_andar, crescimento], ...], em ordem)."""
    g = 1.0
    for (a, x) in ESC["curve"]["bands"]:
        if j >= a:
            g = x
    return g


_M = [None, None]


def forca(n):
    """m(n) = first_floor_mult x produto de crescimento(j), j = 2..n (a forca do andar em 'Johns')."""
    if _M[0] is None or _M[1] != json.dumps(ESC["curve"]):
        _M[0] = [0.0, float(ESC["curve"]["first_floor_mult"])]
        _M[1] = json.dumps(ESC["curve"])
    L = _M[0]
    while len(L) <= n:
        L.append(L[-1] * crescimento(len(L)))
    return L[n]


def montar(n):
    """O andar n (>= 1): {floor, marked, boss, body, profile, tint, trait, first, nick, epithet, mult}. Sem vetor (depende da arte)."""
    M = ESC["marked"]
    out = {"floor": n, "marked": n % M["every"] == 0, "mult": forca(n)}
    if out["marked"]:
        cyc = M["cycle"]
        c = cyc[(n // M["every"] - 1) % len(cyc)]
        out["boss"] = c["id"]
        out["mult"] *= float(c["mult"])
        return out
    B = ESC["bodies"]
    body = B[(n * ESC["body_step"] + (n // M["every"]) * ESC.get("body_block_add", 0)) % len(B)]
    T = ESC["tints"]
    TR = ESC["traits"]
    TB = ESC["trait_block"]
    b = (n - 1) // M["every"]
    i = (n - 1) % M["every"]
    ini = (b * TB["start_mul"] + TB["start_add"]) % len(TR)
    passo = TB["steps"][(b * TB["step_mul"] + TB["step_add"]) % len(TB["steps"])]
    N = ESC["names"]
    nf, nn = len(N["first"]), len(N["nick"])
    r, q = n % nf, n // nf
    out.update({"body": body["id"], "profile": body["profile"], "tint": T[(n * ESC["tint_step"] + ESC["tint_add"]) % len(T)],
                "trait": TR[(ini + i * passo) % len(TR)],
                "first": N["first"][(r * N["first_step"]) % nf], "nick": N["nick"][(r * N["nick_step"] + q) % nn],
                "epithet": N["epithets"][(n // M["every"]) % len(N["epithets"])] if n >= N["epithet_from"] else ""})
    return out


def _passiva_por_id(pid):
    for o in ADV.values():
        p = o.get("passive")
        if p and p.get("id") == pid:
            return copy.deepcopy(p)
    raise KeyError(pid)


def vetor(n, arte, tipo_jog=None):
    """Vetor [F, A, R] do andar n contra quem luta com 'arte' (x art_mult) e a passiva dele (como o jogo monta)."""
    A = montar(n)
    ref = ESC["reference"]["vector"]
    am = float(ESC["reference"]["art_mult"].get(arte, 1.0))
    if A["marked"]:
        o = ADV[A["boss"]]
        bv = [o["strength"], o["agility"], o["endurance"]]
        s = sum(ref) / sum(bv)
        v = tuple(x * s * A["mult"] * am for x in bv)
        pv = copy.deepcopy(o.get("passive") or {})
        if "read" in pv:                       # Bento: a leitura vira trava do seu jeito principal (como o jogo: passiva_lida)
            rd = pv.pop("read")
            pv["locks"] = {tipo_jog: rd[tipo_jog]} if tipo_jog in rd else {}
        if "study" in pv:
            pv.pop("study")
    else:
        pf = ESC["profiles"][A["profile"]]
        v = tuple(ref[i] * pf[i] * A["mult"] * am for i in range(3))
        pv = _passiva_por_id(A["trait"])
    return v, pv


def adv_do_andar(n, arte, R):
    v, pv = vetor(n, arte, (R.pas or {}).get("type"))
    f8.PAS[v] = pv if pv else {}
    if not pv:
        f8.PAS.pop(v, None)
    return v


def legado_do_andar(n):
    L = ESC["record_legacy"]
    x = L["per_floor"] + L["per_floor_n"] * n
    if n % ESC["marked"]["every"] == 0:
        x *= L["marked_mult"]
    return int(x)


def mult_no(nivel):
    """Treino x (1 + value)^nivel (o no se multiplica a cada nivel: cada nivel vale o mesmo numero de andares)."""
    return (1.0 + float(ESC["repeat_node"]["effect"]["value"])) ** nivel


def custo_no(nivel):
    """Custo do nivel nivel+1 do no repetivel (nivel = niveis ja comprados): min(cap, ceil3(base x growth^nivel))."""
    N = ESC["repeat_node"]
    c = N["cost_base"] * N["cost_growth"] ** nivel
    c = min(float(N["cost_cap"]), c)
    return int(math.ceil(c / 1000.0 - 1e-9) * 1000)


def sec_montagem():
    print("\n## Montagem dos andares 1-40 (art_mult 1; vetor em T = 1e12)")
    print("| andar | marcado | corpo / perfil | cor | traco | nome | x John | F / A / R (T) | Legado do recorde |")
    print("|---|---|---|---|---|---|---|---|---|")
    for n in range(1, 41):
        A = montar(n)
        v, pv = vetor(n, "bjj", "submission")
        print("| %d | %s | %s | %s | %s | %s | %.2f | %.0f / %.0f / %.0f | %d |" % (
            n, A.get("boss", "") if A["marked"] else "", ("%s / %s" % (A["body"], A["profile"])) if not A["marked"] else "-",
            A.get("tint", "-"), pv.get("id", ""), ("%s %s %s" % (A["first"], A["nick"], A["epithet"])).strip() if not A["marked"] else "(chefe)",
            A["mult"], v[0] / 1e12, v[1] / 1e12, v[2] / 1e12, legado_do_andar(n)))
    # checagens
    viz_f = viz_n = 0
    pares = set()
    for n in range(1, 901):
        A = montar(n)
        if A["marked"]:
            continue
        pares.add((A["first"], A["nick"]))
        for d in range(1, 11):
            B = montar(n + d)
            if B["marked"]:
                continue
            viz_f += A["first"] == B["first"]
            viz_n += A["nick"] == B["nick"]
    blocos_ok = all(sorted(montar(10 * b + i)["trait"] for i in range(1, 10)) == sorted(ESC["traits"]) for b in range(0, 100))
    seg = sum(1 for n in range(1, 1000) if not montar(n)["marked"] and not montar(n + 1)["marked"] and montar(n)["trait"] == montar(n + 1)["trait"])
    print("- andares 1-900: %d pares de nome distintos (de %d andares comuns); repeticoes de 1o nome / apelido a <= 10 andares: %d / %d; "
          "cada bloco de 9 tem os 9 tracos: %s; traco igual em andares vizinhos: %d" % (
              len(pares), sum(1 for n in range(1, 901) if not montar(n)["marked"]), viz_f, viz_n, blocos_ok, seg))
    print("- custo do no repetivel, niveis 1-15: %s" % ", ".join("%dk" % (custo_no(i) // 1000) for i in range(15)))


# =================================================================== 3. a subida numa estadia
NPREV = int(os.environ.get("SIM_12A_NPREV", "60"))
T_LUTA = 20.0          # s de sala parada por luta (previa + luta curta + janela), o relogio da sala nao anda
ESPERA_DERROTA = 30.0  # s de sala antes de tentar o mesmo andar de novo


def _chance(R, jog, adv, n, s0=1):
    return {t: sum(1 for s in range(s0, s0 + n) if R.lutar(jog, adv, t, s)["win"]) / n for t in TATS}


def _previa(R, jog, adv):
    c = _chance(R, jog, adv, 12)
    if max(c.values()) < 0.25:
        return max(TATS, key=lambda t: c[t]), c
    c = _chance(R, jog, adv, NPREV)
    return max(TATS, key=lambda t: c[t]), c


def subir(R, arte, traj, mult, inicio_s, limiar, sid, andar0=0, ate_s=None):
    """Uma estadia. traj = [[s, F, A, R, renda]...] (s = segundos de sala no dojo). mult = no repetivel (x atributos).
    Comeca em inicio_s (s de sala) no andar andar0. Robo: a cada passo abre a previa do proximo andar; se a melhor tatica >= limiar, luta
    (semente nova); vence -> sobe e olha o seguinte no mesmo passo; perde -> espera 30 s de sala. Devolve [(s_sala, lutas_ate_ali, andar)]."""
    rng = random.Random(77000 + sid)
    andar = andar0
    lutas = 0
    prox = inicio_s
    hist = []
    for p in traj:
        s = p[0]
        if s + 1e-9 < inicio_s or s + 1e-9 < prox:
            continue
        if ate_s is not None and s > ate_s + 1e-9:
            break
        jog = (p[1] * mult, p[2] * mult, p[3] * mult)
        while True:
            adv = adv_do_andar(andar + 1, arte, R)
            tat, ps = _previa(R, jog, adv)
            if ps[tat] < limiar - 1e-9:
                break
            lutas += 1
            r = R.lutar(jog, adv, tat, 50000 + rng.randrange(10 ** 6))
            if r["win"]:
                andar += 1
                hist.append((s, lutas, andar))
            else:
                prox = s + ESPERA_DERROTA
                break
    return andar, lutas, hist


def _john_vencido(R, arte, traj):
    """Minuto da 1a vitoria sobre o John (robo VERDE da 11a, previa de NPREV)."""
    adv = fa.adv_john(1.0, arte)
    rng = random.Random(4242)
    prox = 0.0
    for p in traj:
        if p[0] + 1e-9 < prox:
            continue
        tat, ps = _previa(R, (p[1], p[2], p[3]), adv)
        if ps[tat] >= 0.9:
            if R.lutar((p[1], p[2], p[3]), adv, tat, 50000 + rng.randrange(10 ** 6))["win"]:
                return p[0]
            prox = p[0] + ESPERA_DERROTA
    return None


LIMIAR = {"verde": 0.9, "tipico": 0.6}


def _uma_estadia(args):
    a, k, idx, j, st, mult, inicio, andar0, limiar = args
    R = fa.regras(a, k)
    if inicio == "john":
        inicio = _john_vencido(R, a, st["traj"])
        if inicio is None:
            return (a, k, idx, j, None)
    andar, lutas, hist = subir(R, a, st["traj"], mult, inicio, limiar, idx * 100 + j, andar0)
    return (a, k, idx, j, {"inicio": inicio, "andar": andar, "lutas": lutas, "hist": hist, "fim": st["traj"][-1][0]})


def _andar_em(hist, s, andar0=0):
    x = andar0
    for (t, _, f) in hist:
        if t <= s + 1e-9:
            x = f
    return x


def _parede(hist, inicio, fim, andar0=0, sem_andar_s=600.0):
    """1o momento (s de sala) em que se passam sem_andar_s sem andar novo; fim da estadia se nunca."""
    ult = inicio
    for (t, _, f) in hist:
        if t - ult >= sem_andar_s:
            return ult
        ult = t
    return ult if fim - ult >= sem_andar_s else None


def sec_subida():
    E = carregar_linhagens()
    lim = LIMIAR[os.environ.get("SIM_12A_ROBO", "tipico")]
    tarefas = []
    for (a, k), L in sorted(E.items()):
        for idx, lin in enumerate(L):
            if not lin["stays"]:
                continue
            st = lin["stays"][0]
            tarefas.append((a, k, idx, 0, st, 1.0, "john", 0, lim))
            if len(lin["stays"]) > 1:
                tarefas.append((a, k, idx, 1, lin["stays"][1], 1.0, 0.0, 0, lim))
    with Pool(f8._proc()) as pool:
        res = pool.map(_uma_estadia, tarefas, chunksize=1)
    print("\n## Subida (robo %s, limiar %.0f%%; previa %d sementes; curva %s, andar 1 = John x%.2f; marcado: mult por chefe %d)" % (
        os.environ.get("SIM_12A_ROBO", "tipico"), 100 * lim, NPREV, ESC["curve"]["bands"], ESC["curve"]["first_floor_mult"], 0))
    for j, rot in ((0, "1a campanha depois do fim (a do John; a escada abre na vitoria)"), (1, "estadia seguinte (sem no repetivel; escada do andar 1)")):
        print("\n### %s" % rot)
        print("| combinacao | jogadores | abre (min de sala) | andar: +5 / +10 / +15 / +20 / +30 / +45 min | 1o andar (min) | parede (min; 10 min sem andar novo) | andar na parede | lutas (med) |")
        print("|---|---|---|---|---|---|---|---|")
        tod = []
        for (a, k) in sorted(E):
            R_ = [r[4] for r in res if r[0] == a and r[1] == k and r[3] == j and r[4]]
            if not R_:
                continue
            tod += R_
            print(_linha_subida(NOME[(a, k)], R_), flush=True)
        if tod:
            print(_linha_subida("**TODAS**", tod), flush=True)
    return res


def _linha_subida(nome, R_):
    cel = []
    for dm in (5, 10, 15, 20, 30, 45):
        cel.append("%d" % med([_andar_em(r["hist"], r["inicio"] + 60 * dm) for r in R_]))
    pr = [r["hist"][0][0] / 60 for r in R_ if r["hist"]]
    pa = []
    pa_f = []
    for r in R_:
        w = _parede(r["hist"], r["inicio"], r["fim"])
        pa.append(w / 60 if w is not None else 99)
        pa_f.append(_andar_em(r["hist"], w) if w is not None else r["andar"])
    return "| %s | %d | %.1f | %s | %.1f | %.0f | %d | %d |" % (
        nome, len(R_), med([r["inicio"] / 60 for r in R_]), " / ".join(cel), med(pr) if pr else -1, med(pa), med(pa_f), med([r["lutas"] for r in R_]))


# =================================================================== 4. a escola: linhagem depois do fim (recorde, Legado do recorde, no repetivel)
GRADE_N = [0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 17, 20, 24, 28, 33, 40]   # niveis do no em que cada estadia e simulada (o resto: o nivel da grade logo abaixo)
PASSO_ESC = int(os.environ.get("SIM_12A_PASSO", "2"))  # olha a previa a cada PASSO_ESC pontos da trajetoria (2 = 30 s)
COMBOS_ESC = os.environ.get("SIM_12A_COMBOS", "boxing:1,bjj:1,muay_thai:1")


def _combos_esc():
    return [(x.split(":")[0], int(x.split(":")[1])) for x in COMBOS_ESC.split(",")]


def _k1(lin):
    return lin["stays"][0]["k"] if lin["stays"] else None


def _pool(L):
    """Estadias depois da 1a (a do John), de todas as linhagens da combinacao: (linhagem, estadia)."""
    out = []
    for i, lin in enumerate(L):
        for st in lin["stays"][1:]:
            out.append((i, st))
    return out


def _uma_grade(args):
    a, k, pid, st, lv, lim = args
    R = fa.regras(a, k)
    v = float(ESC["repeat_node"]["effect"]["value"])
    traj = st["traj"][::PASSO_ESC]
    andar, lutas, hist = subir(R, a, traj, mult_no(lv), 0.0, lim, pid * 37 + lv)
    return (a, k, pid, lv), {"hist": hist, "fim": traj[-1][0], "andar": andar, "lutas": lutas}


def _uma_primeira(args):
    a, k, i, st, lim = args
    R = fa.regras(a, k)
    j = _john_vencido(R, a, st["traj"][::PASSO_ESC])
    if j is None:
        return (a, k, i), None
    andar, lutas, hist = subir(R, a, st["traj"][::PASSO_ESC], 1.0, j, lim, 9000 + i)
    return (a, k, i), {"inicio": j, "hist": hist, "fim": st["traj"][-1][0], "andar": andar, "lutas": lutas}


SAIDA_SEM_ANDAR = float(os.environ.get("SIM_12A_SAIDA", "300"))   # o jogador passa o posto depois de 5 min de sala sem andar novo
SAIDA_MAX = float(os.environ.get("SIM_12A_MAX", "2700"))          # ... ou aos 45 min de sala (a volta da vitoria fecha aos 40)


def _saida(hist, inicio, fim):
    """s de sala em que o jogador passa o posto: 10 min sem andar novo (ou o fim da gravacao)."""
    ult = inicio
    for (t, _, f) in hist:
        if t - ult >= SAIDA_SEM_ANDAR:
            return ult + SAIDA_SEM_ANDAR
        ult = t
    return min(fim, ult + SAIDA_SEM_ANDAR, SAIDA_MAX)


def _climb_ate(hist, ate):
    return [(t, l, f) for (t, l, f) in hist if t <= ate + 1e-9]


def sec_escola():
    E = carregar_linhagens()
    lim = LIMIAR[os.environ.get("SIM_12A_ROBO", "tipico")]
    combos = [c for c in _combos_esc() if c in E]
    t_prim, t_grade = [], []
    for (a, k) in combos:
        L = E[(a, k)]
        for i, lin in enumerate(L):
            if lin["stays"]:
                t_prim.append((a, k, i, lin["stays"][0], lim))
        for pid, (i, st) in enumerate(_pool(L)):
            for lv in GRADE_N:
                t_grade.append((a, k, pid, st, lv, lim))
    with Pool(f8._proc()) as pool:
        prim = dict(pool.map(_uma_primeira, t_prim, chunksize=1))
        grade = dict(pool.map(_uma_grade, t_grade, chunksize=1))
    with open(os.path.join(OUT, "_escola_cache.json"), "w", encoding="utf-8") as fh:
        json.dump({"prim": {"%s|%d|%d" % kk: v for kk, v in prim.items()}, "grade": {"%s|%d|%d|%d" % kk: v for kk, v in grade.items()}}, fh)
    _escola_relatorio(E, combos, prim, grade)


def _escola_cache():
    with open(os.path.join(OUT, "_escola_cache.json"), encoding="utf-8") as fh:
        J = json.load(fh)
    prim = {}
    for kk, v in J["prim"].items():
        a, k, i = kk.split("|")
        prim[(a, int(k), int(i))] = v
    grade = {}
    for kk, v in J["grade"].items():
        a, k, p, lv = kk.split("|")
        grade[(a, int(k), int(p), int(lv))] = v
    return prim, grade


def sec_escola_rel():
    E = carregar_linhagens()
    prim, grade = _escola_cache()
    _escola_relatorio(E, [c for c in _combos_esc() if c in E], prim, grade)


def _ganho10(st_camp, B):
    """Legado da campanha se o jogador passa o posto aos 10 min de dojo (o robo ficou SIM_12A_STINT): tira a volta que passou dos 10 min."""
    return st_camp["ganho"] - (f1.volta(B, f1.STINT) - f1.volta(B, 600.0))


def _legado_hist(hist, recorde):
    return sum(legado_do_andar(f) for (_, _, f) in hist if f > recorde)


def _escola_relatorio(E, combos, prim, grade):
    NC = int(os.environ.get("SIM_12A_NCAMP", "20"))
    REP = int(os.environ.get("SIM_12A_REP", "200"))
    v = float(ESC["repeat_node"]["effect"]["value"])
    print("\n## A escola depois do fim (robo tipico: luta com previa >= %.0f%%; passa o posto com %d min de sala sem andar novo, teto %d min)" % (
        100 * LIMIAR[os.environ.get("SIM_12A_ROBO", "tipico")], SAIDA_SEM_ANDAR / 60, SAIDA_MAX / 60))
    print("No repetivel: treino x%.2f por nivel; custo %s...; Legado do recorde: %d + %d x andar (marcado x%d)" % (
        1 + v, ", ".join("%dk" % (custo_no(i) // 1000) for i in range(10)), ESC["record_legacy"]["per_floor"], ESC["record_legacy"]["per_floor_n"],
        ESC["record_legacy"]["marked_mult"]))
    print("| combinacao | 1a campanha: andar (med; p10-p90) | Legado do recorde na 1a | chega ao dojo (por campanha) | Legado/campanha depois do fim (media) | "
          "recorde depois de 2 / 5 / 10 / 20 campanhas | campanhas p/ passar o recorde (med; p90) | campanhas p/ +10 andares (med) | no: nivel em 5 / 10 / 20 | Legado do recorde por campanha (med das que pagam) |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for (a, k) in combos:
        L = E[(a, k)]
        pr = [(i, prim.get((a, k, i))) for i in range(len(L)) if prim.get((a, k, i))]
        if not pr:
            continue
        # campanhas depois do fim
        pos = []
        for lin in L:
            k1 = _k1(lin)
            if k1 is None:
                continue
            for c in lin["camp"]:
                if c["k"] > k1 and c.get("ganho") is not None:
                    B = next((s_["B"] for s_ in lin["stays"] if s_["k"] == c["k"]), None)
                    pos.append((c, B))
        p_dojo = sum(1 for c, _ in pos if c["dojo"]) / max(1, len(pos))
        t_pos = [((c["t0"] + 600.0) if c["dojo"] and c.get("t0") is not None else c["t"]) for c, _ in pos]
        g_pos = [(_ganho10(c, B) if (c["dojo"] and B) else c["ganho"]) for c, B in pos]
        g_med = sum(g_pos) / max(1, len(g_pos))
        npool = len(_pool(L))
        rng = random.Random(1212)
        recs_por_c = [[] for _ in range(NC + 1)]
        passar, mais10, niveis = [], [], [[] for _ in range(NC + 1)]
        pagos = []
        prim_and = []
        prim_leg = []
        prim_h = []
        estadias, lutas_e, abaixo, melhoras = [], [], [], []
        gaps = []
        n_dojo_tarde, bateu_tarde = [0], [0]
        passar_d = []
        for rep in range(REP):
            i0, P0 = pr[rep % len(pr)]
            sai = _saida(P0["hist"], P0["inicio"], P0["fim"])
            h0 = _climb_ate(P0["hist"], sai)
            rec = h0[-1][2] if h0 else 0
            banco = _legado_hist(h0, 0)
            prim_and.append(rec)
            prim_leg.append(banco)
            prim_h.append(banco / max(1.0, (sai - P0["inicio"]) / 3600.0 + T_LUTA * len(h0) / 3600.0))
            nivel = 0
            recs_por_c[0].append(rec)
            alvo = rec
            c_passou = None
            nd_rep = 0
            c_mais10 = None
            for c in range(1, NC + 1):
                if c >= 6:                                       # arvore cheia: o Legado da campanha vai para o no
                    banco += rng.choice(g_pos) if g_pos else 0
                if rng.random() < p_dojo and npool:
                    nd_rep += 1
                    if c >= 6:
                        n_dojo_tarde[0] += 1
                    pid = rng.randrange(npool)
                    lvg = max(x for x in GRADE_N if x <= nivel)
                    G = grade.get((a, k, pid, lvg))
                    if G:
                        sai = _saida(G["hist"], 0.0, G["fim"])
                        h = _climb_ate(G["hist"], sai)
                        andar = h[-1][2] if h else 0
                        estadias.append(sai / 60.0)
                        lutas_e.append(h[-1][1] if h else 0)
                        abaixo.append(min(andar, rec))
                        if andar > rec and c >= 6:
                            melhoras.append(c)
                            bateu_tarde[0] += 1
                        ganho_r = _legado_hist(h, rec)
                        if ganho_r:
                            pagos.append(ganho_r)
                        banco += ganho_r
                        if andar > rec:
                            rec = andar
                while banco >= custo_no(nivel):
                    banco -= custo_no(nivel)
                    nivel += 1
                recs_por_c[c].append(rec)
                niveis[c].append(nivel)
                if c_passou is None and rec > alvo:
                    c_passou = c
                    passar_d.append(nd_rep)
                if c_mais10 is None and rec >= alvo + 10:
                    c_mais10 = c
            passar.append(c_passou if c_passou is not None else 99)
            mel = sorted(set(melhoras))
            melhoras.clear()
            if mel:
                gaps.append((NC - 5) / len(mel))
            else:
                gaps.append(99)
            mais10.append(c_mais10 if c_mais10 is not None else 99)
        print("| %s | %d; %d-%d | %s | %.0f%% | %.0fk | %s | %s; %s | %s | %s | %s |" % (
            NOME[(a, k)], med(prim_and), pct(sorted(prim_and), .1), pct(sorted(prim_and), .9), "%.1fk" % (med(prim_leg) / 1000), 100 * p_dojo, g_med / 1000,
            " / ".join("%d" % med(recs_por_c[c]) for c in (2, 5, 10, 20) if c <= NC), med(passar), pct(sorted(passar), .9),
            med(mais10) if med(mais10) < 99 else ">%d" % NC, " / ".join("%d" % med(niveis[c]) for c in (5, 10, 20) if c <= NC),
            ("%.1fk" % (med(pagos) / 1000)) if pagos else "-"), flush=True)
        print("|  | estadia depois do fim (med): %.0f min de sala, %d lutas, %d delas em andar abaixo do recorde; campanhas entre recordes (6-%d, med): %.1f |"
              "  |  |  |  |  |  |  |  |" % (med(estadias), med(lutas_e), med(abaixo), NC, med(gaps)), flush=True)
        print("|  | 1o recorde passado: na %s campanha que chega ao dojo (med; p90 %s) |  |  |  |  |  |  |  |  |" % (
            med(passar_d) if passar_d else "-", pct(sorted(passar_d), .9) if passar_d else "-"), flush=True)
        print("|  | campanhas 6-%d que chegam ao dojo e batem o recorde: %.0f%% (%d de %d) |  |  |  |  |  |  |  |  |" % (
            NC, 100.0 * bateu_tarde[0] / max(1, n_dojo_tarde[0]), bateu_tarde[0], n_dojo_tarde[0]), flush=True)
        print("|  | Legado/hora: escada na 1a campanha (recorde, med) %.0fk/h x campanha nova depois do fim %.0fk/h (passa o posto aos 10 min de dojo) |"
              "  |  |  |  |  |  |  |  |" % (med(prim_h) / 1000, sum(g_pos) / max(1.0, sum(t_pos)) * 3.6), flush=True)



# =================================================================== 5. exportar (casos exatos para o Programador)
def _caso12(R, arte, n, jog, tat, semente, rotulo):
    adv = adv_do_andar(n, arte, R)
    b10 = d1.b10
    g = d1.Gravador(semente)
    b10._RNG10[-999] = g
    R2 = f8._com_adv(R, adv)
    try:
        r = R2._lutar_arte(jog, adv, tat, -999, True)
    finally:
        b10._RNG10.pop(-999, None)
    evs = []
    for e in r["ev"]:
        if e.get("who") == -1:
            continue
        evs.append([e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0), e.get("life_after", 0.0), e.get("finish", "")])
    return {"label": rotulo, "art": arte, "floor": n, "player": list(jog), "opponent": list(adv), "opp_passive": copy.deepcopy(f8.PAS.get(adv, {})),
            "player_passive": copy.deepcopy(R2.pas), "tactic": tat, "draws": list(g.sorteados), "win": bool(r["win"]), "ko": bool(r["ko"]),
            "t_end": r["t"], "pct_player": r["pct"][0], "pct_opponent": r["pct"][1], "vmax": list(r["vmax"]),
            "finish": d1.FIM.get(r["metodo"], r["metodo"]), "events": evs}


def sec_exportar():
    andares = []
    for n in list(range(1, 66)) + [99, 100, 101, 250, 899, 900, 901]:
        A = montar(n)
        x = {"floor": n, "marked": A["marked"], "mult": A["mult"], "record_legacy": legado_do_andar(n)}
        if A["marked"]:
            x["boss"] = A["boss"]
        else:
            x.update({k: A[k] for k in ("body", "profile", "tint", "trait", "first", "nick", "epithet")})
        x["vector"] = {}
        for arte, tipo in (("boxing", "fast_hands"), ("bjj", "submission"), ("muay_thai", "shin")):
            v, pv = vetor(n, arte, tipo)
            x["vector"][arte] = list(v)
            if arte == "boxing":
                x["passive_id"] = pv.get("id", "")
        andares.append(x)
    # Legado do recorde: (recorde antes, andares vencidos nesta luta em ordem) -> Legado e recorde depois
    legado = []
    for (rec, vencidos) in ((0, [1]), (0, [1, 2, 3]), (12, [1, 2, 3]), (12, [12]), (12, [13]), (9, [10]), (19, [20, 21]), (30, list(range(1, 33)))):
        r = rec
        tot = 0
        for f in vencidos:
            if f > r:
                tot += legado_do_andar(f)
                r = f
        legado.append({"record_before": rec, "won_floors": vencidos, "legacy": tot, "record_after": r})
    custos = [{"level_owned": i, "cost_next": custo_no(i), "training_mult_after": mult_no(i + 1), "text_pct_after": int(math.floor(100 * (mult_no(i + 1) - 1) + 1e-6))} for i in range(25)]
    casos = []
    for (a, k) in (("boxing", 1), ("bjj", 1), ("muay_thai", 1)):
        R = fa.regras(a, k)
        for j, n in enumerate((1, 4, 7, 13, 15, 22)):
            v, _ = vetor(n, a, (R.pas or {}).get("type"))
            fat = 0.9 + 0.05 * j
            jog = (v[0] * fat, v[1] * fat * 1.1, v[2] * fat)
            casos.append(_caso12(R, a, n, jog, TATS[j % 3], 12000 + 31 * j + len(casos), "%s_%d_andar%d" % (a, k, n)))
    J = {"_doc": "Fase 12a (docs/fases/fase12a-design.md). Gerado por tools/sim/fase12a_sim.py exportar com data/escada.json. floors = montagem "
                 "(o mesmo andar da sempre o mesmo adversario; vector por arte principal ja x art_mult), record_legacy = Legado do recorde "
                 "(so andar acima do recorde da escola paga), node_costs = custo do no repetivel, cases = lutas exatas (sorteios gravados) "
                 "contra andares comuns: o motor tem de dar o mesmo fim, vidas e eventos.",
         "escada": ESC, "floors": andares, "record_legacy_cases": legado, "node_costs": custos, "cases": casos}
    pth = os.path.join(RAIZ, "tests", "data", "fase12a_casos.json")
    with open(pth, "w", encoding="utf-8") as fh:
        json.dump(J, fh, ensure_ascii=False, indent=0)
    print("- %d andares, %d casos de Legado, %d custos, %d lutas (%d vitorias) em %s" % (
        len(andares), len(legado), len(custos), len(casos), sum(1 for c in casos if c["win"]), pth))


def main():
    secs = sys.argv[1:] or ["montagem"]
    for s in secs:
        {"carreira": sec_carreira, "montagem": sec_montagem, "subida": sec_subida, "escola": sec_escola,
         "escola_rel": sec_escola_rel, "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
