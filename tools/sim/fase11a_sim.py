"""Simulacao da Fase 11a (a ULTIMA LUTA no dojo: o John Bullet mais velho). Design: docs/fases/fase11a-design.md.
Valores: data/dojo.json -> final_fight (quando o Programador gravar); ate la vale o PADRAO_JOHN daqui (os numeros do design §3).

Roda em cima do fase10f2_sim.py (pilha inteira + torneio secreto + dojo + volta da vitoria + regiao DOJO). So ACRESCENTA:
  1. a 1a ESTADIA no dojo de cada linhagem gravada de 15 em 15 s (atributos F/A/R, renda), estadia de SIM_11A_STINT s (padrao 1800 = 30
     min; nada muda antes da chegada); a linhagem PARA no fim dessa estadia (so ela interessa a F5);
  2. o JOHN (adversario do dojo) = o roteiro do urso da 10d1 (passive.bear SEM 'heavy': o modo de sempre; nenhum codigo novo de luta):
     os DOIS TOQUES sao o EM PE (stand_s 1,0), o GANCHO e a patada (paw), os golpes comuns sao o arranhao (scratch). Sem travas;
     o vetor dele x art_mult[arte principal do lutador];
  3. medidas: chance na chegada, minuto da 1a vitoria (robo VERDE = previa >= 90%, e robo TEIMOSO = tenta na chegada e a cada 60 s),
     taticas, gancho (avisos, interrompidos, que acertam), motivo da derrota, 'faltou', tela, teto do trecho novo.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase11a_sim.py [secao ...]
Secoes:
  carreira   SIM_N11A (20) jogadores x SIM_K11A (24, teto de campanhas) x combinacoes (SIM_COMBOS), 4/s; grava SIM_11A_OUT/<arte>@<k>.json
  forca      com as estadias gravadas: chance na chegada e minuto da 1a vitoria (VERDE e TEIMOSO), por combinacao; SIM_11A_JOHN="F,A,R"
  grade      forca para uma lista de fatores sobre o vetor (SIM_11A_FATS="0.8,1,1.2"), so a mediana/p90/chegada (calibracao)
  luta       no ponto da vitoria (o vetor do jogador no minuto da 1a vitoria VERDE, mediana): taticas, gancho, motivos, faltou, tela
  teto       o trecho novo (chegada -> 1a vitoria VERDE): base x variantes (renda +5% = so_regiao/tudo_max; 2a arte nao abre: sem travas)
  exportar   tests/data/fase11a_casos.json (dados do John, lutas exatas com sorteios, motivos, faltou, botao, trava da Carreira 1)
Alavancas: SIM_11A_JOHN="F,A,R", SIM_11A_ARTM="boxing=0.9,bjj=1,muay_thai=1.15", SIM_11A_BEAR="campo=v;...", SIM_11A_SHAPES="F,A,R;..." (grade),
SIM_11A_NPREV (sementes da previa; 200), SIM_11A_STINT, SIM_N11A, SIM_K11A, SIM_11A_S0, SIM_11A_OUT, SIM_PROC.
"""
import copy
import json
import os
import random
import sys
from multiprocessing import Pool

os.environ["SIM_10F1_STINT"] = os.environ.get("SIM_11A_STINT", "1800")
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10f2_sim as g2  # noqa: E402

f1, d1, f8, P, b1 = g2.f1, g2.d1, g2.f8, g2.P, g2.b1
b2 = g2.b2
med, pct, mm, NOME = g2.med, g2.pct, g2.mm, g2.NOME
RAIZ = g2.RAIZ
TATS = ("aggressive", "defensive", "counter")

# =================================================================== dados (PADRAO = design §3 ate o Programador gravar dojo.json -> final_fight)
PADRAO_JOHN = {
    "id": "opp_final_john",
    "strength": 2.5e14, "agility": 1.1e14, "endurance": 2.5e14,
    "art_mult": {"boxing": 0.9, "bjj": 1.0, "muay_thai": 1.15},
    "passive": {
        "id": "adv_john",
        "bear": {"order": ["paw", "scratch", "scratch"], "stand_s": 1.0, "on4_s": 0.6, "recover_s": 1.4, "scratch_gap_s": 1.1,
                 "paw_mult": 1.0, "paw_crit": True, "paw_dodge_add": 0.15, "scratch_mult": 0.6, "open_s": 1.0, "open_mult": 1.5,
                 "quiet": {"fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 0.7, "after_s": 1.2, "fill": "scratch"}},
    },
}


def carregar():
    p = os.path.join(RAIZ, "data", "dojo.json")
    J = None
    if os.path.exists(p):
        with open(p, encoding="utf-8") as fh:
            J = json.load(fh).get("final_fight")
    if not J:
        J = copy.deepcopy(PADRAO_JOHN)
    if os.environ.get("SIM_11A_JOHN"):
        J["strength"], J["agility"], J["endurance"] = (float(x) for x in os.environ["SIM_11A_JOHN"].split(","))
    if os.environ.get("SIM_11A_ARTM"):
        J["art_mult"] = {x.split("=")[0]: float(x.split("=")[1]) for x in os.environ["SIM_11A_ARTM"].split(",")}
    if os.environ.get("SIM_11A_BEAR"):
        for item in os.environ["SIM_11A_BEAR"].split(";"):
            k, v = item.split("=")
            J["passive"]["bear"][k] = (v.lower() == "true") if v.lower() in ("true", "false") else float(v)
    return J


JOHN = carregar()


def adv_john(fat=1.0, arte=None):
    """Vetor do John contra quem luta com 'arte' (design §3.2: art_mult por arte principal; ausente = 1)."""
    fat *= float(JOHN.get("art_mult", {}).get(arte, 1.0)) if arte else 1.0
    v = (JOHN["strength"] * fat, JOHN["agility"] * fat, JOHN["endurance"] * fat)
    f8.PAS[v] = JOHN["passive"]
    return v


# =================================================================== 1. a 1a estadia no dojo, gravada (e a linhagem para depois dela)
PASSO = 15.0
_T = {"rec": None, "out": []}


class Parar(Exception):
    pass


_tl_ant = P.r2.Carreira2a.talvez_lutar


def _talvez11(self):
    _tl_ant(self)
    dj = self.__dict__.get("dj10")
    if dj is None:
        return
    rec = _T["rec"]
    if rec is None or rec["k"] != self.k:
        a = self.foco()
        rec = {"k": self.k, "t0": dj["t0"], "art": self.arte, "traj": [],
               "total0": float(b2._renda(self)), "renda0": float(self.renda_sem_mao(a)), "clique0": float(self.valor_clique(a)),
               "loc": float(self.loc)}
        _T["rec"] = rec
    dt = self.t - dj["t0"]
    if not rec["traj"] or dt >= rec["traj"][-1][0] + PASSO - 1e-9:
        rec["traj"].append([round(dt, 2)] + [float(x) for x in self.attr] + [float(b2._renda(self))])


P.r2.Carreira2a.talvez_lutar = _talvez11
_rodar_ant = P.r2.Carreira2a.rodar


def _rodar11(self):
    if getattr(self, "_r11", False):
        return _rodar_ant(self)
    self._r11 = True
    r = _rodar_ant(self)
    if _T["rec"] is not None and _T["rec"]["k"] == self.k:
        _T["out"].append(_T["rec"])
        raise Parar()
    return r


P.r2.Carreira2a.rodar = _rodar11


def seq(args):
    _T["rec"] = None
    _T["out"] = []
    try:
        g2.seq(args)
    except Parar:
        pass
    return list(_T["out"])


OUT = os.environ.get("SIM_11A_OUT", os.path.join(os.environ.get("TEMP", "."), "f11a_estadias"))


def sec_carreira():
    n = int(os.environ.get("SIM_N11A", "20"))
    K = int(os.environ.get("SIM_K11A", "24"))
    s0 = int(os.environ.get("SIM_11A_S0", "0"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        os.environ["SIM_9A_B"] = ""
        os.environ["SIM_STAY8"] = "0"
        tarefas = [b1._tarefa(4, s0 + s, K, a) for s in range(n)]
        with Pool(f8._proc(), initializer=d1._init_w, initargs=(a, k, True)) as pool:
            res = pool.map(seq, tarefas, chunksize=1)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s (%d de %d chegaram ao dojo)" % (nome, sum(1 for x in res if x), n), flush=True)


def carregar_estadias(pasta=None):
    pasta = pasta or OUT
    out = {}
    for f in sorted(os.listdir(pasta)):
        if f.endswith(".json") and "@" in f:
            a, k = f[:-5].split("@")
            with open(os.path.join(pasta, f), encoding="utf-8") as fh:
                out[(a, int(k))] = [x[0] for x in json.load(fh) if x]
    return out


# =================================================================== 2. lutas contra o John
_R = {}


def regras(a, k):
    if (a, k) not in _R:
        _R[(a, k)] = d1.regras(a, k, None)
    return _R[(a, k)]


def chance(R, jog, adv, tat, n=200, s0=1):
    return sum(1 for s in range(s0, s0 + n) if R.lutar(jog, adv, tat, s)["win"]) / n


NPREV = int(os.environ.get("SIM_11A_NPREV", "200"))


def previa(R, jog, adv, n=None):
    """A previa do jogo: 200 sementes (1..200) por tatica; o robo escolhe a melhor. SIM_11A_NPREV so para calibrar mais rapido."""
    n = n or NPREV
    ps = {t: chance(R, jog, adv, t, n) for t in TATS}
    b = max(TATS, key=lambda t: ps[t])
    return b, ps


def _vet(p):
    return (p[1], p[2], p[3])


TENTATIVA_S = 30.0      # uma tentativa ocupa ~30 s de tela (intro curta + luta + derrota + volta); o treino da equipe continua
TEIMOSO_S = 60.0        # o robo TEIMOSO tenta na chegada e a cada 60 s


def _jogador(args):
    """Um jogador: chance na chegada (melhor tatica), minuto da 1a vitoria VERDE e TEIMOSO (sementes da tentativa = 50000 + i)."""
    a, k, rec, fat, sid, vj = args
    JOHN["strength"], JOHN["agility"], JOHN["endurance"] = vj          # o processo do Pool nao ve o JOHN mudado no pai
    R = regras(a, k)
    adv = adv_john(fat, a)
    traj = rec["traj"]
    tat0, ps0 = previa(R, _vet(traj[0]), adv)
    rng = random.Random(9000 + sid)
    # VERDE: a cada passo, previa; se >= 90%, luta (1 semente nova); perdeu: proxima tentativa >= 30 s depois
    verde = None
    prox = 0.0
    for p in traj:
        if p[0] + 1e-9 < prox:
            continue
        tat, ps = previa(R, _vet(p), adv)
        if ps[tat] >= R.risk["easy_min"] - 1e-9:
            r = R.lutar(_vet(p), adv, tat, 50000 + rng.randrange(10 ** 6))
            if r["win"]:
                verde = p[0]
                break
            prox = p[0] + TENTATIVA_S
    # TEIMOSO: tenta na chegada e a cada 60 s com a melhor tatica da previa
    teim = None
    tent = 0
    prox = 0.0
    for p in traj:
        if p[0] + 1e-9 < prox:
            continue
        tat, ps = previa(R, _vet(p), adv)
        tent += 1
        r = R.lutar(_vet(p), adv, tat, 50000 + rng.randrange(10 ** 6))
        if r["win"]:
            teim = p[0]
            break
        prox = p[0] + TEIMOSO_S
    return {"a": a, "k": k, "c0": ps0[tat0], "tat0": tat0, "verde": verde, "teim": teim, "tent": tent,
            "total0": rec["total0"], "fim": traj[-1][0]}


def _medir(E, fat=1.0):
    tarefas = []
    for (a, k), L in sorted(E.items()):
        for i, rec in enumerate(L):
            tarefas.append((a, k, rec, fat, i, (JOHN["strength"], JOHN["agility"], JOHN["endurance"])))
    with Pool(f8._proc()) as pool:
        return pool.map(_jogador, tarefas, chunksize=2)


def _min(x):
    return x / 60.0


def _resumo(res, chave):
    v = [r[chave] for r in res]
    ok = [x for x in v if x is not None]
    nunca = len(v) - len(ok)
    vv = sorted(ok) + [1e9] * nunca          # quem nao venceu na estadia conta como "depois do fim"
    return med(vv), pct(vv, .9), nunca


def sec_forca():
    E = carregar_estadias()
    res = _medir(E)
    print("\n## John %.3g / %.3g / %.3g (F/A/R); gancho x%.2f, critico %s; estadia gravada %.0f min" % (
        JOHN["strength"], JOHN["agility"], JOHN["endurance"], JOHN["passive"]["bear"]["paw_mult"], JOHN["passive"]["bear"]["paw_crit"],
        f1.STINT / 60))
    print("| combinacao | jogadores | renda na chegada (med) | chance na chegada (media; max) | vencem no minuto 0 (TEIMOSO) | "
          "VERDE: 1a vitoria (med; p90) | TEIMOSO: 1a vitoria (med; p90) | tentativas do TEIMOSO (med) | nao venceram em 30 min |")
    print("|---|---|---|---|---|---|---|---|---|")
    meds = {}
    TODOS = []
    for (a, k) in sorted(E):
        R_ = [r for r in res if (r["a"], r["k"]) == (a, k)]
        if not R_:
            continue
        TODOS += R_
        mv, pv, nv = _resumo(R_, "verde")
        mt, pt_, nt = _resumo(R_, "teim")
        meds[(a, k)] = mv
        z = sum(1 for r in R_ if r["teim"] == 0.0)
        print("| %s | %d | %.2g | %.0f%%; %.0f%% | %d de %d | %s; %s | %s; %s | %s | %d / %d |" % (
            NOME[(a, k)], len(R_), med([r["total0"] for r in R_]), 100 * sum(r["c0"] for r in R_) / len(R_), 100 * max(r["c0"] for r in R_),
            z, len(R_), mm(mv) if mv < 1e8 else "-", mm(pv) if pv < 1e8 else "nunca", mm(mt) if mt < 1e8 else "-",
            mm(pt_) if pt_ < 1e8 else "nunca", g2._f(med([r["tent"] for r in R_])), nv, nt), flush=True)
    mv, pv, nv = _resumo(TODOS, "verde")
    mt, pt_, nt = _resumo(TODOS, "teim")
    z = sum(1 for r in TODOS if r["teim"] == 0.0)
    print("- TODAS: VERDE mediana %s, p90 %s; TEIMOSO mediana %s, p90 %s; vencem no minuto 0: %d de %d (%.0f%%); chance media na chegada %.0f%%" % (
        mm(mv), mm(pv) if pv < 1e8 else "nunca", mm(mt), mm(pt_) if pt_ < 1e8 else "nunca", z, len(TODOS), 100 * z / len(TODOS),
        100 * sum(r["c0"] for r in TODOS) / len(TODOS)))
    vals = [v for v in meds.values() if v < 1e8]
    if vals:
        mm_ = med(vals)
        print("- medianas VERDE por combinacao: %s; mediana das medianas %s; maior desvio %+.0f%% / %+.0f%% (meta +-15%%)" % (
            ", ".join("%s %s" % (NOME[c], mm(v)) for c, v in sorted(meds.items())), mm(mm_), 100 * (min(vals) / mm_ - 1), 100 * (max(vals) / mm_ - 1)))
    return res


def sec_grade():
    E = carregar_estadias()
    fats = [float(x) for x in os.environ.get("SIM_11A_FATS", "0.8,1,1.2").split(",")]
    if os.environ.get("SIM_11A_SHAPES"):        # "F,A,R;F,A,R": varios vetores (fator 1)
        for sh in os.environ["SIM_11A_SHAPES"].split(";"):
            JOHN["strength"], JOHN["agility"], JOHN["endurance"] = (float(x) for x in sh.split(","))
            _grade_linha(E, 1.0, sh)
        return
    print("\n## Grade: John x fator (%.3g / %.3g / %.3g)" % (JOHN["strength"], JOHN["agility"], JOHN["endurance"]))
    print("| fator | " + " | ".join(NOME[c] for c in sorted(E)) + " | TODAS VERDE (med; p90) | TEIMOSO (med; p90) | minuto 0 |")
    print("|---|" + "---|" * len(E) + "---|---|---|")
    for fat in fats:
        res = _medir(E, fat)
        cel = []
        for c in sorted(E):
            R_ = [r for r in res if (r["a"], r["k"]) == c]
            mv, pv, _ = _resumo(R_, "verde")
            cel.append("%s; %s" % (mm(mv) if mv < 1e8 else "-", mm(pv) if pv < 1e8 else "nunca"))
        mv, pv, _ = _resumo(res, "verde")
        mt, pt_, _ = _resumo(res, "teim")
        z = sum(1 for r in res if r["teim"] == 0.0)
        print("| x%.2f | %s | %s; %s | %s; %s | %.0f%% |" % (fat, " | ".join(cel), mm(mv), mm(pv) if pv < 1e8 else "nunca", mm(mt),
                                                         mm(pt_) if pt_ < 1e8 else "nunca", 100 * z / len(res)), flush=True)


# =================================================================== 3. a luta por dentro (taticas, gancho, motivo, faltou, tela)
MOTIVO = {"heavy_share": 0.5, "order": ["heavy", "points", "jabs"]}   # design §5.2: a 1a que valer


def detalhe(R, jog, adv, tat, semente):
    """Uma luta com registro: resultado + o que o roteiro fez (avisos, ganchos, interrompidos, janela) + motivo e faltou da derrota."""
    r = R.lutar(jog, adv, tat, semente, True)
    U = d1._ULT[0]
    B = JOHN["passive"]["bear"]
    paws = list(U.paws) if U is not None else []
    log = list(U.log) if U is not None else []
    dano_gancho = dano_dele = 0.0
    open_hits = 0
    atq = esq = 0
    for e in r.get("ev", []):
        if e.get("who") == 1 and e.get("type") in ("hit", "crit"):
            d = float(e.get("damage", 0.0))
            dano_dele += d
            if any(abs(e["t"] - p) < 1e-9 for p in paws):
                dano_gancho += d
        if e.get("who") == 0:
            if e.get("type") == "dodge":
                atq += 1
                esq += 1
            elif e.get("type") in ("hit", "crit"):
                atq += 1
                if any(p < e["t"] <= p + B["open_s"] + 1e-9 for p in paws):
                    open_hits += 1
    out = {"win": bool(r["win"]), "ko": bool(r["ko"]), "t": float(r["t"]), "tela": float(R.tela(r)), "pct": [float(x) for x in r["pct"]],
           "paws": len(paws), "paw_hits": int(U.paw_hits) if U is not None else 0, "lost_vis": int(U.lost_vis) if U is not None else 0,
           "lost": sum(1 for (_, c) in log if c == "lost"), "open_hits": open_hits, "heavy_damage": dano_gancho, "damage_taken": dano_dele,
           "player_attacks": atq, "player_dodged": esq,
           "first_warning": (paws[0] - B["stand_s"]) if paws else None}
    out["reason"] = motivo(out) if not out["win"] else ""
    out["short"] = faltou(out) if not out["win"] else None
    return out


def motivo(x):
    """Design §5.2: a 1a que valer."""
    if x["damage_taken"] > 0 and x["heavy_damage"] >= MOTIVO["heavy_share"] * x["damage_taken"] - 1e-12:
        return "heavy"
    if not x["ko"]:
        return "points"
    return "jabs"


def faltou(x):
    """Design §5.1: K.O. sofrido -> ['ko', ceil(100 x vida dele)]; pontos -> ['points', ceil(100 x (vida dele - sua vida))]; 1..100."""
    import math as _m
    if x["ko"]:
        return ["ko", max(1, min(100, int(_m.ceil(100.0 * x["pct"][1] - 1e-9))))]
    return ["points", max(1, min(100, int(_m.ceil(100.0 * (x["pct"][1] - x["pct"][0]) - 1e-9))))]


def _ponto_da_luta(E, res):
    """Vetor de cada jogador no passo em que a previa (melhor tatica) passou de 50% pela 1a vez: o 'ponto da luta'."""
    out = {}
    for (a, k), L in E.items():
        R = regras(a, k)
        adv = adv_john(1.0, a)
        vs = []
        for rec in L:
            for p in rec["traj"]:
                tat, ps = previa(R, _vet(p), adv, 100)
                if ps[tat] >= 0.5:
                    vs.append(_vet(p))
                    break
        if vs:
            out[(a, k)] = tuple(med([v[i] for v in vs]) for i in range(3))
    return out


def _luta_um(args):
    a, k, jog, fat, n = args
    R = regras(a, k)
    adv = adv_john(1.0, a)
    j = tuple(x * fat for x in jog)
    out = {}
    for t in TATS:
        L = [detalhe(R, j, adv, t, 100000 + s) for s in range(n)]
        out[t] = L
    return (a, k, fat), out


def sec_luta():
    E = carregar_estadias()
    pts = _ponto_da_luta(E, None)
    n = int(os.environ.get("SIM_11A_N", "300"))
    fats = [float(x) for x in os.environ.get("SIM_11A_LFAT", "0.85,1.0,1.15").split(",")]
    tarefas = [(a, k, v, f, n) for (a, k), v in sorted(pts.items()) for f in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_luta_um, tarefas, chunksize=1)
    print("\n## Ponto da luta (vetor mediano no 1o passo com previa >= 50%%), %d sementes; John %.3g/%.3g/%.3g" % (
        n, JOHN["strength"], JOHN["agility"], JOHN["endurance"]))
    print("| combinacao | vetor F/A/R | fator | Agr / Def / Con (melhor - pior) | avisos por luta | ganchos que saem / interrompidos a vista | "
          "ganchos que acertam | golpes seus na janela (por gancho) | 1o aviso (s) | tela (min; med; max) | motivo nas derrotas (melhor tatica) | faltou (med; p90) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|")
    for (key, out) in res:
        a, k, fat = key
        ws = {t: sum(x["win"] for x in out[t]) / len(out[t]) for t in TATS}
        b = max(TATS, key=lambda t: ws[t])
        L = out[b]
        av = [x["paws"] + x["lost_vis"] for x in L]            # avisos que aparecem (o gancho saiu ou foi cortado a vista)
        pw = [x["paws"] for x in L]
        lv = [x["lost_vis"] for x in L]
        ph = [x["paw_hits"] for x in L]
        oh = sum(x["open_hits"] for x in L) / max(1, sum(pw))
        fw = [x["first_warning"] for x in L if x["first_warning"] is not None]
        te = [x["tela"] for x in L]
        mot = {}
        fal = []
        for x in L:
            if not x["win"]:
                mot[x["reason"]] = mot.get(x["reason"], 0) + 1
                fal.append(x["short"][1])
        nd = sum(mot.values())
        print("| %s | %.2g/%.2g/%.2g | x%.2f | %s (%.0f) | %.1f | %.1f / %.2f | %.2f | %.0f%% | %s | %.1f; %.1f; %.1f | %s | %s |" % (
            NOME[(a, k)], *pts[(a, k)], fat, " / ".join(("**%.0f**" if t == b else "%.0f") % (100 * ws[t]) for t in TATS),
            100 * (max(ws.values()) - min(ws.values())), sum(av) / len(L), sum(pw) / len(L), sum(lv) / len(L), sum(ph) / len(L), 100 * oh,
            "%.2f-%.2f" % (min(fw), max(fw)) if fw else "-", min(te), med(te), max(te),
            ", ".join("%s %.0f%%" % (m, 100 * c / nd) for m, c in sorted(mot.items(), key=lambda kv: -kv[1])) if nd else "-",
            ("%d; %d" % (med(fal), pct(fal, .9))) if fal else "-"), flush=True)
    # regra J1: todo gancho que sai tem o aviso inteiro (livre desde T - stand_s); checado nos casos do exportar
    return pts


# =================================================================== 4. teto: o trecho novo (chegada -> 1a vitoria VERDE)
def sec_teto():
    """O robo de forca do teto nao chega ao dojo (como o urso na 10d1); o trecho novo e medido nas estadias de verdade. Variante = renda do
    trecho x(1+g) (tudo_max e so_regiao dao no maximo +5% na equipe: cat_thanks +0,2 sobre 3,7; O LENCOL e as 2as artes nao abrem: o John nao
    trava nada). Equivale ao John x 1/(1+g). Ganho = 1 - mediana(variante) / mediana(base), por combinacao."""
    E = carregar_estadias()
    gs_ = [float(x) for x in os.environ.get("SIM_11A_TETO_G", "0.05,0.10").split(",")]
    base = _medir(E, 1.0)
    print("\n## Teto do trecho novo (chegada ao dojo -> 1a vitoria, robo VERDE)")
    print("| combinacao | base (med) | " + " | ".join("renda +%.0f%%: med; ganho" % (100 * g) for g in gs_) + " |")
    print("|---|---|" + "---|" * len(gs_))
    V = {g: _medir(E, 1.0 / (1.0 + g)) for g in gs_}
    for c in sorted(E):
        b = _resumo([r for r in base if (r["a"], r["k"]) == c], "verde")[0]
        cel = []
        for g in gs_:
            v = _resumo([r for r in V[g] if (r["a"], r["k"]) == c], "verde")[0]
            cel.append("%s; %.1f%%" % (mm(v), 100 * (1 - v / b)))
        print("| %s | %s | %s |" % (NOME[c], mm(b), " | ".join(cel)), flush=True)


# =================================================================== 5. exportar (casos exatos para o motor + regras de tela)
def _caso(R, jog, tat, semente, rotulo, arte=None):
    adv = adv_john(1.0, arte)
    b10 = d1.b10
    g = d1.Gravador(semente)
    b10._RNG10[-999] = g
    R2 = f8._com_adv(R, adv)
    try:
        r = R2._lutar_arte(jog, adv, tat, -999, True)
    finally:
        b10._RNG10.pop(-999, None)
    U = d1._ULT[0]
    B = JOHN["passive"]["bear"]
    evs = []
    for e in r["ev"]:
        if e.get("who") == -1:
            evs.append([round(e["t"], 9), -1, "sheet_on", e.get("until", 0.0)])
        else:
            evs.append([e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0), e.get("life_after", 0.0),
                        e.get("finish", "")])
    paws = list(U.paws)
    dano_g = dano = 0.0
    oh = atq = esq = 0
    for e in r["ev"]:
        if e.get("who") == 1 and e.get("type") in ("hit", "crit"):
            dano += e.get("damage", 0.0)
            if any(abs(e["t"] - q) < 1e-9 for q in paws):
                dano_g += e.get("damage", 0.0)
        if e.get("who") == 0 and e.get("type") == "dodge":
            atq += 1
            esq += 1
        elif e.get("who") == 0 and e.get("type") in ("hit", "crit"):
            atq += 1
            if any(q < e["t"] <= q + B["open_s"] + 1e-9 for q in paws):
                oh += 1
    x = {"win": bool(r["win"]), "ko": bool(r["ko"]), "pct": list(r["pct"]), "heavy_damage": dano_g, "damage_taken": dano,
         "player_attacks": atq, "player_dodged": esq}
    return {"label": rotulo, "player": list(jog), "opponent": list(adv), "tactic": tat, "passive": copy.deepcopy(R2.pas),
            "draws": list(g.sorteados), "win": r["win"], "ko": r["ko"], "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0,
            "t_end": r["t"], "pct_player": r["pct"][0], "pct_opponent": r["pct"][1], "vmax": list(r["vmax"]),
            "finish": d1.FIM.get(r["metodo"], r["metodo"]), "bear_moves": [[t, cur] for (t, cur) in U.log], "paws": paws,
            "warning_starts": [q - B["stand_s"] for q in paws], "paw_hits": U.paw_hits, "lost_visible": U.lost_vis, "open_hits": oh,
            "heavy_damage": dano_g, "damage_taken": dano, "player_attacks": atq, "player_dodged": esq,
            "reason": "" if r["win"] else motivo(x), "short": None if r["win"] else faltou(x), "events": evs}


def sec_exportar():
    E = carregar_estadias()
    pts = _ponto_da_luta(E, None)
    casos = []
    rng = random.Random(11011)
    for (a, k) in f8.COMBOS:
        v = pts.get((a, k))
        if not v:
            continue
        for i in range(12):
            R = regras(a, k)
            fat = 0.7 + 0.06 * i
            jog = tuple(x * fat for x in v)
            casos.append(_caso(R, jog, TATS[i % 3], 7100 + 37 * i + len(casos), "%s_%d_%d" % (a, k, i), a))
    hold = rng  # noqa: F841
    hint = f1.VL["hint_s"]
    endv = f1.VL["end_s"]
    botao = []
    for (loc, s_, won, quem) in (("dojo", 0, 0, "disciple"), ("dojo", 599.9, 0, "disciple"), ("dojo", 600, 0, "disciple"),
                                 ("dojo", 2400, 0, "disciple"), ("dojo", 0, 1, "disciple"), ("dojo", 600, 1, "disciple"),
                                 ("dojo", 2400, 3, "disciple"), ("dojo", 0, 0, "first"), ("dojo", 700, 0, "first"),
                                 ("temple", 0, 0, "disciple"), ("temple", 0, 1, "disciple")):
        if loc != "dojo":
            exp = {"mode": "fight", "highlight": False, "done": False}
        elif won >= 1 or quem == "first":
            exp = {"mode": "retire", "highlight": s_ >= hint, "done": s_ >= endv}
        else:
            exp = {"mode": "final", "highlight": True, "done": False,
                   "secondary": {"mode": "retire", "highlight": s_ >= hint, "done": s_ >= endv}}
        botao.append({"location": loc, "s": s_, "final_won": won, "fighter": quem, "expect": exp})
    falt = []
    for (ko, pj, po) in ((True, 0.0, 0.231), (True, 0.0, 0.004), (True, 0.0, 1.0), (True, 0.0, 0.5), (False, 0.30, 0.42),
                         (False, 0.50, 0.505), (False, 0.10, 0.90), (False, 0.0, 0.0)):
        falt.append({"ko": ko, "pct_player": pj, "pct_opponent": po, "expect": faltou({"ko": ko, "pct": [pj, po]})})
    mot = []
    for (ko, hd, dt, at, es, exp) in ((True, 60, 100, 40, 2, "heavy"), (True, 50, 100, 40, 2, "heavy"), (True, 49.9, 100, 40, 20, "jabs"),
                                      (False, 10, 100, 40, 30, "points"), (False, 49.9, 100, 40, 0, "points"), (True, 0, 0, 0, 0, "jabs"),
                                      (False, 70, 100, 40, 0, "heavy")):
        x = {"ko": ko, "heavy_damage": hd, "damage_taken": dt, "player_attacks": at, "player_dodged": es}
        assert motivo(x) == exp, (x, motivo(x), exp)
        mot.append({"ko": ko, "heavy_damage": hd, "damage_taken": dt, "player_attacks": at, "player_dodged": es, "expect": exp})
    casos_j = {
        "_doc": "Fase 11a (docs/fases/fase11a-design.md). Gerado por tools/sim/fase11a_sim.py exportar. john = o bloco data/dojo.json -> final_fight "
                "(valores do Designer). cases = lutas exatas contra o John (roteiro do urso da 10d1, sem 'heavy'), com os sorteios gravados: "
                "o motor tem de dar o mesmo fim, vidas, ganchos (paws), avisos (warning_starts = paw - stand_s), motivo e faltou. "
                "main_button = GameState.acao_principal(). short = faltou da derrota. reasons = motivo da derrota (a 1a que valer).",
        "john": JOHN, "reason_rule": MOTIVO, "combat": f8.f5.DADOS[0].c if hasattr(f8, "f5") else None,
        "fight_points": {"%s@%d" % c: list(v) for c, v in pts.items()},
        "cases": casos, "main_button": botao, "short": falt, "reasons": mot,
        "career1_lock": [{"campaign": 1, "first_fighter_campaign": 1, "fighter": "first", "final_available": False},
                         {"campaign": 2, "first_fighter_campaign": 1, "fighter": "disciple", "final_available": True}],
        "defeat_line_rotation": [{"lost_before": n, "line": "final_defeat_%d" % (n % 3 + 1)} for n in range(6)],
        "warning_s": JOHN["passive"]["bear"]["stand_s"],
    }
    pth = os.path.join(RAIZ, "tests", "data", "fase11a_casos.json")
    with open(pth, "w", encoding="utf-8") as fh:
        json.dump(casos_j, fh, ensure_ascii=False, indent=0)
    nf = {}
    for c in casos:
        nf[c["finish"]] = nf.get(c["finish"], 0) + 1
    print("- %d casos em %s; vitorias %d; fins %s; com gancho perdido %d; motivos %s" % (
        len(casos), pth, sum(1 for c in casos if c["win"]), nf, sum(1 for c in casos if any(m[1] == "lost" for m in c["bear_moves"])),
        {m: sum(1 for c in casos if c["reason"] == m) for m in ("heavy", "points", "jabs")}))


def _grade_linha(E, fat, rot):
    res = _medir(E, fat)
    cel = []
    for c in sorted(E):
        R_ = [r for r in res if (r["a"], r["k"]) == c]
        mv, pv, _ = _resumo(R_, "verde")
        cel.append("%s %s;%s" % (NOME[c][:6], mm(mv) if mv < 1e8 else "-", mm(pv) if pv < 1e8 else "nunca"))
    mv, pv, _ = _resumo(res, "verde")
    print("| %s | %s | %s; %s |" % (rot, " | ".join(cel), mm(mv), mm(pv) if pv < 1e8 else "nunca"), flush=True)


def main():
    secs = sys.argv[1:] or ["forca"]
    print("11a: John %s; estadia gravada %.0f s" % ("data/dojo.json" if os.path.exists(os.path.join(RAIZ, "data", "dojo.json")) and
                                                   "final_fight" in json.load(open(os.path.join(RAIZ, "data", "dojo.json"), encoding="utf-8"))
                                                   else "PADRAO", f1.STINT), flush=True)
    for s in secs:
        {"carreira": sec_carreira, "forca": sec_forca, "grade": sec_grade, "luta": sec_luta, "teto": sec_teto,
         "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
