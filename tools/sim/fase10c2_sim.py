"""Simulacao da Fase 10c2 (a arte do Gato Preto: O LENCOL como 2a arte / plano B). Design: docs/fases/fase10c2-design.md.
Valores: data/linhagem.json -> black_cat_art (se ja gravado) ou o PADRAO daqui (o ponto de partida do design).

Roda em cima do fase10c1_sim.py (pilha inteira: 10c1 + 10b + 10a + 9c2 + 9b + 9a + 8a1 + 7b2 + 7b1 + 7a1...). So ACRESCENTA:
  1. o 7o laco da luta, tipo "sheet" (_lutar_sheet): o laco SEM ARTE de sempre (mesma escolha de evento, 4 sorteios por ataque:
     r_esq, r_crit, r_var, r_arte) + o PANO:
       - cada acerto DELE em voce que nao te derruba enche 1 pontinho (esquiva/erro nao conta; com o pano no ar ou esperando, nao conta);
       - cheio (hits_to_fill): o pano cobre em L = t_do_acerto + launch_s, ate min(L + cover_s, fim do round de L);
         se faltar menos de min_cover_s para o fim do round: espera o round seguinte (L = inicio do round + round_wait_s);
         no ultimo round: nao lanca (o pano fica cheio ate o fim);
       - coberto: ele NAO ataca (o relogio dele para: o proximo ataque dele anda cover_s), NAO esquiva (seus golpes sempre entram);
         voce bate no ritmo attack_interval x cover_interval_mult e, se o golpe nao derrubou e ele esta <= ko_life_max da vida,
         r_arte < ko (= min(ko_cap, ko_base x F(sua FORCA, RESISTENCIA dele) x ko_mult da tatica)) -> 'lencol_ko';
       - o inicio da cobertura e um evento sem sorteio, antes de tudo no empate; o golpe que estava marcado depois dele e puxado
         para o inicio (o 1o soco debaixo do pano sai na hora).
     A guarda dele (8a1) e a vida inicial (10b, _V10) valem igual; o sorteio que continua (10b, semente negativa) tambem.
  2. plano B (regra 9a): passiva do capuz com fields (ko_base, ko_cap) x mult; entra contra quem trava o seu jeito e NAO tem entrada
     'sheet' em locks. Soberano e Acougueiro ganham entrada 'sheet' (D3): plano B nunca abre contra eles.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10c2_sim.py [secao ...]
Secoes:
  forca    criterio 15: o LENCOL x1 (como se fosse principal) contra as 6 passivas no mesmo vetor e adversario livre
  planob   criterio 16: dia de quem tem a arte (3 mundiais + Bento, vetores da 9b x1,0 e x0,85): sem 2a arte / as 2 do mentor / LENCOL
           (x0,6 e x0,8); escolha do robo; em quantas combinacoes o LENCOL e a melhor
  raros    criterio 17: Visitante (VENCA COM METADE DA VIDA, 500 sementes, x50/x55/x60) e Cornelio (40% da vida, 2 fases, x30/x45)
           sem 2a arte, com a melhor 2a arte do mentor e com o LENCOL (x0,6 / x0,8)
  ver      criterio 13: lutas em que o plano B LENCOL entra (melhor tatica): >= 1 pano antes do fim, 1o pano (s), panos por luta,
           K.O. debaixo do pano; x1 e x2 (e o laco forcado, para quem nao escolheria o plano B)
  honesta  criterio 8: previa x real (Bento x0,85: previa 200 x 1.000; Visitante x50: previa 500 x 1.000), com o LENCOL de 2a arte
  ident    criterio 7: Soberano, Acougueiro e quem nao trava: com e sem o LENCOL, lutas identicas
  teto     criterio 18: o teto da 9c2 com a variante tudo_max + LENCOL (x0,8) como 2a arte; SIM_NF jogadores
  exportar tests/data/fase10c2_casos.json (lutas exatas com sorteios explicitos + bordas + estado + plano B)
Alavancas: SIM_10C2_P="campo=v;campo=v" (passiva), SIM_10C2_N (sementes da previa do Visitante; 500), SIM_10C2_FAT, SIM_COMBOS, SIM_PROC.
"""
import copy
import json
import math
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10c1_sim as c1  # noqa: E402  (a pilha inteira)

b10 = c1.b10
f8, r2, a9, a10 = c1.f8, c1.r2, c1.a9, c1.a10
f3, f7, f7b, f7c = b10.f3, b10.f7, b10.f7b, b10.f7c
b9 = sys.modules["fase9b_sim"]
med, pct = c1.med, c1.pct
RAIZ = c1.RAIZ
TN = c1.TN
TIPO = c1.TIPO
ARTES = ("boxing", "bjj", "muay_thai")
TIPO1 = {"boxing": "fast_hands", "bjj": "submission", "muay_thai": "shin"}
NT = {"fast_hands": "Mao", "submission": "Fin", "shin": "Canela", "sheet": "LENCOL"}

# =================================================================== a passiva (dado ou padrao)
PADRAO = {
    "type": "sheet", "damage_mult": 0.8, "taken_mult": 1.0, "interval_mult": 1.0, "need_ahead": 0,
    "hits_to_fill": 3, "launch_s": 0.3, "cover_s": 1.2, "cover_interval_mult": 0.5, "min_cover_s": 0.4, "round_wait_s": 0.9,
    "ko_life_max": 0.4, "ko_base": 0.3, "ko_strength_min": 0.5, "ko_strength_max": 1.5, "ko_cap": 0.45,
    "tactics": {"aggressive": {"ko_mult": 1.0}, "defensive": {"ko_mult": 1.0}, "counter": {"ko_mult": 1.0}},
}
FIELDS_B = ["ko_base", "ko_cap"]
with open(os.path.join(RAIZ, "data", "linhagem.json"), encoding="utf-8") as _fh:
    _LIN = json.load(_fh)
SHEET = copy.deepcopy((_LIN.get("black_cat_art") or {}).get("passive") or PADRAO)
SHEET.pop("_doc", None)
FIELDS_B = list(a9.PB["fields"].get("sheet", FIELDS_B))
if os.environ.get("SIM_10C2_P"):
    for item in os.environ["SIM_10C2_P"].split(";"):
        k, v = item.split("=")
        SHEET[k] = float(v) if "." in v else int(v)
SHEET_LOCK = {"ko_base": 0.5, "ko_cap": 0.5}     # entrada do Soberano e do Acougueiro (D3): so existir ja fecha o plano B


def lencol(mult=1.0):
    P = copy.deepcopy(SHEET)
    for campo in FIELDS_B:
        P[campo] = P[campo] * mult
    return P


# =================================================================== 1. o 7o laco
def _fator(meu, dele, a, b):
    return min(max(2.0 * meu / (meu + dele), a), b) if meu + dele > 0 else 1.0


def estado_sheet(self, jog, adv, tatica):
    """O estado fixo (previa): fator de forca, chance de K.O. debaixo do pano, chance dele te acertar e quanto leva para encher."""
    P = self.pas
    c = self.c
    ej, ea = self.efetivos(jog), self.efetivos(adv)
    tp = P["tactics"].get(tatica, {})
    ff = _fator(ej[0], ea[2], P["ko_strength_min"], P["ko_strength_max"])
    ko = min(P["ko_cap"], P["ko_base"] * ff * tp.get("ko_mult", 1.0))
    tj = f7c._tj(self, tatica)
    acerto = 1.0 - self.golpe(ea, ej, self.NEUTRA, tj)[2]      # chance de um ataque normal dele entrar em voce
    n = int(P["hits_to_fill"])
    return {"kind": "sheet", "hits_to_fill": n, "cover_s": P["cover_s"], "launch_s": P["launch_s"], "str_factor": ff,
            "ko_chance": ko, "ko_life": P["ko_life_max"], "opp_hit": acerto,
            "fill_s": n * c["attack_interval"] / acerto if acerto > 0 else 99.0}


def _fim_round(c, L):
    rl, lim = c["round_length"], c["time_limit"]
    nr = int(round(lim / rl))
    r = int(math.floor(L / rl + 1e-9))
    return lim if r + 1 >= nr else (r + 1) * rl, r + 1 >= nr


def _rng(semente):
    r = b10._RNG10.get(semente) if isinstance(semente, int) and semente < 0 else None
    return r if r is not None else random.Random(semente)


def _lutar_sheet(self, jog, adv, tatica, semente, registro, sorteios=None):
    c = self.c
    P = self.pas
    est = estado_sheet(self, jog, adv, tatica)
    rng = _rng(semente) if sorteios is None else None
    fila = list(sorteios) if sorteios is not None else None
    usados = 0
    ef, tj, ta, vmax, prox, cont = f7c._base(self, jog, adv, tatica)
    tac = (tj, ta)
    vida = [vmax[0] * b10._V10[0], vmax[1]]
    num = (self.golpe(ef[0], ef[1], tj, ta), self.golpe(ef[1], ef[0], ta, tj))
    base = c["attack_interval"]
    iv_j = base * P["interval_mult"]
    iv_c = base * P["cover_interval_mult"]
    lim, spread, cm = c["time_limit"], c["damage_spread"], c["crit_multiplier"]
    n_enche = int(P["hits_to_fill"])
    ko = est["ko_chance"]
    ko_vida = P["ko_life_max"]
    guard_t, guard_m = self.guard_t, self.guard_m
    contra = []
    ev = []
    pano = 0
    pend = None          # (L, fim, t_do_acerto, esperou)
    cob = None           # (inicio, fim)
    cheio_sem_tempo = False
    panos = []
    tentativas = 0
    while True:
        cands = [(prox[0], 1, 0), (prox[1], 1, 1)] + [(tc, 0, qc) for (tc, qc) in contra]
        if pend is not None:
            cands.append((pend[0], -1, -1))
        t, tipo, quem = min(cands)
        if t > lim + 1e-9:
            break
        if tipo == -1:                                   # o pano cobre (sem sorteio)
            ci, cf = pend[0], pend[1]
            cob = (ci, cf)
            panos.append({"hit_t": pend[2], "t0": ci, "t1": cf, "waited": pend[3]})
            pend = None
            if prox[0] > ci:
                prox[0] = ci                             # o 1o soco debaixo do pano sai na hora
            prox[1] = max(prox[1] + P.get("opp_pause", 0.0) * (cf - ci), cf)   # coberto ele nao ataca; opp_pause = quanto do tempo coberto ele perde
            if registro:
                ev.append({"t": ci, "who": -1, "type": "sheet_on", "until": cf})
            continue
        eh_contra = tipo == 0
        coberto = cob is not None and cob[0] - 1e-9 <= t < cob[1] - 1e-9
        if eh_contra:
            contra.remove((t, quem))
        elif quem == 0:
            prox[0] = t + (iv_c if coberto else iv_j)
        else:
            prox[1] += base
        alvo = 1 - quem
        dano, crit, esq, _ = num[quem]
        if coberto and quem == 0:
            esq = 0.0                                    # debaixo do pano ele nao esquiva
        if fila is not None:
            r_esq, r_crit, r_var, r_arte = fila[usados], fila[usados + 1], fila[usados + 2], fila[usados + 3]
            usados += 4
        else:
            r_esq = rng.random(); r_crit = rng.random(); r_var = rng.random(); r_arte = rng.random()
        cont["atq"][quem] += 1
        if not eh_contra and r_esq < esq:
            cont["esquivas"][alvo] += 1
            if tac[alvo]["counter_mult"] > 0 and t + c["counter_delay"] <= lim + 1e-9:
                contra.append((t + c["counter_delay"], alvo))
            if registro:
                ev.append({"t": t, "who": quem, "type": "dodge", "counter": False, "damage": 0.0, "life_after": vida[alvo],
                           "sheet": pano if not cheio_sem_tempo else n_enche, "covered": coberto, "finish": ""})
            continue
        e_crit = r_crit < crit
        d = dano * ((1 + (cm - 1) * (1 - tac[alvo]["crit_guard"])) if e_crit else 1.0)
        if eh_contra:
            d *= tac[quem]["counter_mult"]
            cont["dano_contra"][quem] += d * (1 + spread * (2 * r_var - 1))
        d *= 1 + spread * (2 * r_var - 1)
        if alvo == 1 and t < guard_t:
            d *= guard_m
        vida[alvo] -= d
        cont["acertos"][quem] += 1
        cont["dano"][quem] += d
        if e_crit:
            cont["crits"][quem] += 1
        if eh_contra:
            cont["contras"][quem] += 1
        metodo = None
        if vida[alvo] <= 1e-9 * vmax[alvo]:
            metodo = "dano" if quem == 0 else "dano_dele"
        elif quem == 0:
            if coberto and vida[1] <= ko_vida * vmax[1]:
                tentativas += 1
                if r_arte < ko:
                    metodo = "lencol_ko"
        elif pend is None and not cheio_sem_tempo and (cob is None or t >= cob[1] - 1e-9):
            pano += 1                                    # acerto dele que nao derrubou: 1 pontinho
            if pano >= n_enche:
                pano = 0
                L = t + P["launch_s"]
                fim, ultimo = _fim_round(c, L)
                esperou = False
                if fim - L < P["min_cover_s"] - 1e-9:
                    if ultimo:
                        cheio_sem_tempo = True
                    else:
                        L = fim + P["round_wait_s"]
                        fim, ultimo = _fim_round(c, L)
                        esperou = True
                if not cheio_sem_tempo:
                    pend = (L, min(L + P["cover_s"], fim), t, esperou)
        if registro:
            ev.append({"t": t, "who": quem, "type": "crit" if e_crit else "hit", "counter": eh_contra, "damage": d,
                       "life_after": max(0.0, vida[alvo]),
                       "sheet": n_enche if (pend is not None or cheio_sem_tempo) else pano, "covered": coberto,
                       "finish": metodo or ""})
        if metodo:
            r = f7c._fim(self, adv, tatica, jog, semente, quem == 0, True, t, vida, vmax, cont, ev, metodo,
                         {"tentativas": tentativas, "est": est, "panos": panos, "cheio_sem_tempo": cheio_sem_tempo, "usados": usados})
            return r
    p0, p1 = vida[0] / vmax[0], vida[1] / vmax[1]
    return f7c._fim(self, adv, tatica, jog, semente, p0 > p1, False, lim, vida, vmax, cont, ev, "pontos",
                    {"tentativas": tentativas, "est": est, "panos": panos, "cheio_sem_tempo": cheio_sem_tempo, "usados": usados})


_lutar_arte_ant = f7.RegrasArte._lutar_arte


def _lutar_arte10c2(self, jog, adv, tatica, semente, registro):
    if self.pas is not None and self.pas["type"] == "sheet":
        return _lutar_sheet(self, jog, adv, tatica, semente, registro)
    return _lutar_arte_ant(self, jog, adv, tatica, semente, registro)


f7.RegrasArte._lutar_arte = _lutar_arte10c2
_estado_ra_ant = f8._estado_ra


def _estado_ra10c2(self, jog, adv, tatica):
    if self.pas is not None and self.pas["type"] == "sheet":
        return estado_sheet(self, jog, adv, tatica)
    return _estado_ra_ant(self, jog, adv, tatica)


f8._estado_ra = _estado_ra10c2

# =================================================================== 2. plano B: Soberano e Acougueiro tem entrada 'sheet' (D3)
_usa_b_ant = a9.usa_b


def _trava_tudo(pv):
    lk = (pv or {}).get("locks", {}) or {}
    return len([t for t in lk if t != "sheet"]) >= 6


def usa_b10c2(tipo_main, tipo_b, pv):
    if tipo_b == "sheet" and _trava_tudo(pv):
        return False                                     # = locks.sheet existe (o dado do Soberano e do Acougueiro)
    return _usa_b_ant(tipo_main, tipo_b, pv)


a9.usa_b = usa_b10c2


def regras_com(a, k, pas_b):
    b10._init(a or "boxing", k or 1)
    R = f8.regras(a, k) if a else f8._R()
    a9.B["pas"] = pas_b
    a9._SEL.clear()
    return R


def regras_lencol_principal(mult=1.0):
    """O LENCOL como se fosse a passiva principal (so para o criterio 15): RegrasArte com pas = lencol, extra 0."""
    R0 = f8.regras("boxing", 1)
    R = copy.copy(R0)
    R.__dict__.pop("_c8", None)
    R.__dict__.pop("_rb9", None)
    R.pas = lencol(mult)
    R.extra = 0.0
    return R


def _vet(a, k, oid, fat=1.0):
    return tuple(x * fat for x in b10._vetores()["%s|%d|%s" % (a, k, oid)][:3])


def _best(R, jog, adv, n=200, cond=None):
    out = {}
    for t in R.tac_ids:
        w = d = 0
        for s in range(1, n + 1):
            r = R.lutar(jog, adv, t, s)
            if r["win"]:
                w += 1
                if cond and cond(r):
                    d += 1
        out[t] = (w / n, d / n)
    bt = max(R.tac_ids, key=lambda t: out[t])
    return bt, out


MUN = ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]
CURTO = {"opp_mun_1": "Cadeado", "opp_mun_2": "Piao", "opp_mun_3": "Mare", "opp_mun_champ": "Bento"}


def _adv_mun(oid, tipo):
    o = next(x for x in b9.MUN if x["id"] == oid)
    if oid == b9.WCHAMP_ID:
        b9.usar_leitura(tipo)
    return b9._t(o)


# =================================================================== forca (criterio 15)
def _forca_um(args):
    a, k, oid, fat = args
    b10._init(a, k)
    jog = _vet(a, k, oid, fat)
    o = next(x for x in b9.MUN if x["id"] == oid)
    adv = (o["strength"] * 1.000001, o["agility"], o["endurance"])     # o mesmo corpo, SEM passiva (livre)
    f8.PAS.pop(adv, None)
    a9.B["pas"] = None
    out = {}
    for (a2, k2) in f8.COMBOS:
        R = f8.regras(a2, k2)
        out["%s%d" % (a2, k2)] = _best(R, jog, adv)[1]
    out["sem"] = _best(f8._R(), jog, adv)[1]
    for m in (1.0, 0.6):
        out["lencol%.1f" % m] = _best(regras_lencol_principal(m), jog, adv)[1]
    return args, {k_: max(v[0] for v in d.values()) for k_, d in out.items()}


def sec_forca():
    fats = [float(x) for x in os.environ.get("SIM_10C2_FAT", "0.85,1.0").split(",")]
    tarefas = [(a, k, oid, fat) for (a, k) in f8.COMBOS for oid in ("opp_mun_champ", "opp_mun_2") for fat in fats]
    with Pool(f8._proc()) as pool:
        res = pool.map(_forca_um, tarefas, chunksize=1)
    print("\n## Criterio 15: o LENCOL x1 (como passiva principal) x as 6 passivas, no MESMO vetor (o da combinacao) contra o adversario LIVRE "
          "(sem passiva); melhor tatica, 200 sementes")
    cols = ["%s%d" % c for c in f8.COMBOS]
    print("| vetor de | contra | x | sem arte | " + " | ".join(f8.NOME[a] + " " + f8.NOME_P[(a, k)] for (a, k) in f8.COMBOS) +
          " | mediana das 6 | LENCOL x1 | LENCOL x0,6 |")
    print("|---|---|---|---|" + "---|" * 6 + "---|---|---|")
    abaixo = 0
    difs = []
    for args, d in res:
        a, k, oid, fat = args
        md = med([d[x] for x in cols])
        abaixo += d["lencol1.0"] < md
        difs.append(d["lencol1.0"] - md)
        print("| %s %s | %s | %.2f | %.0f%% | %s | %.0f%% | **%.0f%%** | %.0f%% |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], CURTO[oid], fat, 100 * d["sem"], " | ".join("%.0f%%" % (100 * d[x]) for x in cols),
            100 * md, 100 * d["lencol1.0"], 100 * d["lencol0.6"]), flush=True)
    print("- LENCOL x1 abaixo da mediana das 6 em %d de %d pontos; diferenca media %+.1f pontos (meta < 0)" % (abaixo, len(res), 100 * sum(difs) / len(difs)))


# =================================================================== plano B no dia (criterio 16)
def _planob_um(args):
    a, k, oid, fat, a2, m = args
    b10._init(a, k)
    jog = _vet(a, k, oid, fat)
    adv = _adv_mun(oid, TIPO[(a, k)])
    if a2 == "":
        pb = None
    elif a2 == "sheet":
        pb = lencol(m)
    else:
        pb = a9.passiva_b(a2, m)
    R = f8.regras(a, k)
    a9.B["pas"] = pb
    a9._SEL.clear()
    bt, out = _best(R, jog, adv)
    usa = a9.escolhe_b(R, jog, adv, bt) if pb is not None else False
    return args, out[bt][0], bt, usa


def sec_planob():
    fats = [float(x) for x in os.environ.get("SIM_10C2_FAT", "1.0,0.85").split(",")]
    mults = (0.6, 0.8)
    tarefas = []
    for (a, k) in f8.COMBOS:
        for oid in MUN:
            for fat in fats:
                tarefas.append((a, k, oid, fat, "", 0.0))
                for a2 in [x for x in ARTES if x != a] + ["sheet"]:
                    for m in mults:
                        tarefas.append((a, k, oid, fat, a2, m))
    with Pool(f8._proc()) as pool:
        res = pool.map(_planob_um, tarefas, chunksize=1)
    D = {r[0]: r for r in res}
    print("\n## Criterio 16: o dia de quem tem a arte (3 mundiais + Bento; vetor da 9b com que o robo lutou x fator). Melhor tatica, 200 sementes."
          " Celula: sem 2a arte -> plano B x0,6 / x0,8 (o plano B so entra contra quem trava o seu jeito e so se for melhor)")
    print("| combinacao | contra | x | sem | " + " | ".join(["2a arte A", "2a arte B", "LENCOL"]) + " |")
    print("|---|---|---|---|---|---|---|")
    escolha = {}
    for (a, k) in f8.COMBOS:
        segs = [x for x in ARTES if x != a] + ["sheet"]
        for oid in MUN:
            for fat in fats:
                sem = D[(a, k, oid, fat, "", 0.0)][1]
                cel = []
                for a2 in segs:
                    vs = [D[(a, k, oid, fat, a2, m)] for m in mults]
                    cel.append("%s %s" % (NT[TIPO1.get(a2, "sheet")], " / ".join("%.0f%%%s" % (100 * v[1], "*" if v[3] else "") for v in vs)))
                    if fat == min(fats):
                        escolha.setdefault((a, k), {}).setdefault(a2, []).append(vs[0][1])
                print("| %s %s | %s | %.2f | %.0f%% | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], CURTO[oid], fat, 100 * sem, " | ".join(cel)),
                      flush=True)
    print("(* = o plano B entrou na melhor tatica)")
    print("\n### Escolha do robo: a 2a arte com a maior chance media contra os 4 (x%.2f, x0,6; empate = dividido)" % min(fats))
    cont = {x: 0.0 for x in ARTES + ("sheet",)}
    melhor_lencol = 0
    for (a, k), d in escolha.items():
        medias = {x: sum(v) / len(v) for x, v in d.items()}
        topo = max(medias.values())
        bons = [x for x, v in medias.items() if v >= topo - 0.005]
        for bx in bons:
            cont[bx] += 1.0 / len(bons)
        melhor_lencol += "sheet" in bons
        print("- %s %s: %s -> %s" % (f8.NOME[a], f8.NOME_P[(a, k)], ", ".join("%s %.1f%%" % (NT[TIPO1.get(x, "sheet")], 100 * v)
                                                                             for x, v in medias.items()), "/".join(NT[TIPO1.get(y, "sheet")] for y in bons)))
    tot = sum(cont.values())
    print("- contagem: %s; maior fatia %.0f%% (meta <= 50%%); LENCOL a melhor em %d de 6 (meta <= 3)" % (
        ", ".join("%s %.1f" % (NT[TIPO1.get(x, "sheet")], v) for x, v in cont.items()), 100 * max(cont.values()) / tot, melhor_lencol))


# =================================================================== raros (criterio 17)
def _vis_um(args):
    a, k, fat, a2, m = args
    b10._init(a, k)
    R = f8.regras(a, k)
    a9.B["pas"] = None if a2 == "" else (lencol(m) if a2 == "sheet" else a9.passiva_b(a2, m))
    a9._SEL.clear()
    jog = c1._vet(a, k, fat)
    bt, out = c1.previa(R, jog, c1.visitante(0), int(os.environ.get("SIM_10C2_N", "500")))
    usa = a9.escolhe_b(R, jog, r2.adv_de(c1.visitante(0)), bt) if a2 else False
    return args, out[bt]["win"], max(out[t]["ch"] for t in out), bt, usa


def _cor_um(args):
    a, k, fat, a2, m = args
    b10._init(a, k)
    R = f8.regras(a, k)
    a9.B["pas"] = None if a2 == "" else (lencol(m) if a2 == "sheet" else a9.passiva_b(a2, m))
    a9._SEL.clear()
    jog = c1._vet(a, k, fat)
    f1 = b10.fase1()
    f2 = b10.fase2(TIPO[(a, k)], 0)
    bt, out = b10.previa(R, jog, f1, f2, "continua", 200)
    return args, out[bt]["tot"], max(out[t]["ch"] for t in out), bt, False


def sec_raros():
    mults = (0.6, 0.8)
    fv = [float(x) for x in os.environ.get("SIM_10C2_FATV", "50,55,60").split(",")]
    fc = [float(x) for x in os.environ.get("SIM_10C2_FATC", "30,45").split(",")]
    for nome, fn, fats in (("Visitante (VENCA COM METADE DA VIDA; previa de %s sementes)" % os.environ.get("SIM_10C2_N", "500"), _vis_um, fv),
                           ("Cornelio (2 fases, VENCA COM 40%% DA VIDA; 200 sementes)", _cor_um, fc)):
        tarefas = []
        for (a, k) in f8.COMBOS:
            for fat in fats:
                tarefas.append((a, k, fat, "", 0.0))
                for a2 in [x for x in ARTES if x != a] + ["sheet"]:
                    for m in mults:
                        tarefas.append((a, k, fat, a2, m))
        with Pool(f8._proc()) as pool:
            res = pool.map(fn, tarefas, chunksize=1)
        D = {r[0]: r for r in res}
        print("\n## %s: vitoria (melhor tatica) | desafio (maior das 3). Bento x fator" % nome)
        print("| combinacao | x | sem 2a arte | 2a arte A x0,6/x0,8 | 2a arte B x0,6/x0,8 | LENCOL x0,6 | LENCOL x0,8 |")
        print("|---|---|---|---|---|---|---|")
        pior = 0.0
        for (a, k) in f8.COMBOS:
            for fat in fats:
                s = D[(a, k, fat, "", 0.0)]
                cel = []
                for a2 in [x for x in ARTES if x != a]:
                    vs = [D[(a, k, fat, a2, m)] for m in mults]
                    cel.append("%s %s" % (NT[TIPO1[a2]], " / ".join("%.0f%% (%.0f%%)" % (100 * v[1], 100 * v[2]) for v in vs)))
                for m in mults:
                    v = D[(a, k, fat, "sheet", m)]
                    cel.append("**%.0f%% (%.0f%%)**" % (100 * v[1], 100 * v[2]))
                    if fat == min(fats):
                        pior = max(pior, v[2])
                print("| %s %s | %g | %.0f%% (%.0f%%) | %s |" % (f8.NOME[a], f8.NOME_P[(a, k)], fat, 100 * s[1], 100 * s[2], " | ".join(cel)),
                      flush=True)
        print("- desafio com o LENCOL no ponto de calibre (x%g): maior %.0f%% (meta <= 20%%)" % (min(fats), 100 * pior))


# =================================================================== ver (criterio 13)
def _ver_um(args):
    a, k, oid, fat, forcado = args
    b10._init(a, k)
    R = f8.regras(a, k)
    pb = lencol(0.6)
    if oid == "night_final":
        f = c1.visitante(0)
        adv = r2.adv_de(f)
        jog = c1._vet(a, k, 50 * fat)
    else:
        adv = _adv_mun(oid, TIPO[(a, k)])
        jog = _vet(a, k, oid, 0.85 * fat)
    a9.B["pas"] = pb
    a9._SEL.clear()
    bt, _ = _best(R, jog, adv)
    usa = a9.escolhe_b(R, jog, adv, bt)
    if not usa and not forcado:
        return args, None
    Rb = a9._rb(R)
    n = lutas = um = ko_cob = vit = 0
    primeiro, qtd, dur = [], [], []
    for s in range(1, 301):
        r = a9._lutar8(Rb, jog, adv, bt, s, False)
        lutas += 1
        fim = r["t_ko"] if r["ko"] else r["t"]
        dur.append(fim)
        ps = [p for p in r["panos"] if p["t0"] < fim - 1e-9]
        um += bool(ps)
        qtd.append(len(ps))
        if ps:
            primeiro.append(ps[0]["t0"])
        vit += r["win"]
        ko_cob += r["metodo"] == "lencol_ko"
    return args, (bt, um / lutas, med(primeiro) if primeiro else -1, med(qtd), vit / lutas, ko_cob / max(1, vit), med(dur), usa)


def sec_ver():
    tarefas = [(a, k, oid, fat, forc) for (a, k) in f8.COMBOS for oid in ("opp_mun_champ", "night_final") for fat in (1.0, 2.0)
               for forc in (False, True)]
    with Pool(f8._proc()) as pool:
        res = pool.map(_ver_um, tarefas, chunksize=1)
    print("\n## Criterio 13: o pano cai >= 1 vez antes do fim (300 lutas, melhor tatica, LENCOL x0,6). Bento: vetor x0,85 (x2 = x1,7); "
          "Visitante: x50 (x2 = x100). 'escolhido' = so se o plano B entra; 'forcado' = o laco do LENCOL mesmo quando a principal ganharia")
    print("| combinacao | contra | jogador | modo | tatica | >= 1 pano | 1o pano (s, med) | panos/luta | vitoria | K.O. debaixo do pano (das vitorias) | luta (s) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    piores = []
    for args, v in res:
        a, k, oid, fat, forc = args
        if v is None:
            print("| %s %s | %s | x%g | escolhido | (plano B nao entra) | | | | | | |" % (f8.NOME[a], f8.NOME_P[(a, k)], "Bento" if oid != "night_final" else "Visitante", fat))
            continue
        bt, um, pr, q, w, kc, d, usa = v
        piores.append((um, args))
        print("| %s %s | %s | x%g | %s | %s | **%.0f%%** | %.1f | %.0f | %.0f%% | %.0f%% | %.1f |" % (
            f8.NOME[a], f8.NOME_P[(a, k)], "Bento" if oid != "night_final" else "Visitante", fat, "forcado" if forc else "escolhido", TN[bt],
            100 * um, pr, q, 100 * w, 100 * kc, d), flush=True)
    piores.sort()
    print("- pior: %.0f%% (%s)" % (100 * piores[0][0], piores[0][1]))


# =================================================================== honesta (criterio 8)
def _hon_um(args):
    a, k, oid, fat, n = args
    b10._init(a, k)
    R = f8.regras(a, k)
    a9.B["pas"] = lencol(0.6)
    a9._SEL.clear()
    if oid == "night_final":
        adv = r2.adv_de(c1.visitante(0))
        jog = c1._vet(a, k, fat)
    else:
        adv = _adv_mun(oid, TIPO[(a, k)])
        jog = _vet(a, k, oid, fat)
    bt, out = _best(R, jog, adv, n)
    usa = a9.escolhe_b(R, jog, adv, bt)
    w = sum(R.lutar(jog, adv, bt, 900000 + s)["win"] for s in range(1000))
    return args, bt, out[bt][0], w / 1000.0, usa


def sec_honesta():
    fb = [float(x) for x in os.environ.get("SIM_10C2_FATB", "0.85").split(",")]
    fv = [float(x) for x in os.environ.get("SIM_10C2_FATV", "50").split(",")]
    tarefas = [(a, k, "opp_mun_champ", f, 200) for f in fb for (a, k) in f8.COMBOS] + [(a, k, "night_final", f, 500) for f in fv for (a, k) in f8.COMBOS]
    with Pool(f8._proc()) as pool:
        res = pool.map(_hon_um, tarefas, chunksize=1)
    print("\n## Criterio 8: previa x real (1.000 lutas, sementes novas), com o LENCOL de 2a arte (x0,6)")
    print("| combinacao | contra | tatica | plano B? | previa | real | diferenca |")
    print("|---|---|---|---|---|---|---|")
    pior = 0
    for args, bt, p, w, usa in res:
        a, k, oid, fat, n = args
        pior = max(pior, abs(w - p))
        print("| %s %s | %s x%g (%d) | %s | %s | %.1f%% | %.1f%% | %+.1f |" % (f8.NOME[a], f8.NOME_P[(a, k)], "Bento" if oid != "night_final" else "Visitante",
                                                                         fat, n, TN[bt], "sim" if usa else "nao", 100 * p, 100 * w, 100 * (w - p)))
    so_b = [abs(w - p) for args, bt, p, w, usa in res if usa]
    print("- pior: %.1f pontos (meta <= 5); so as lutas com o plano B: %d, pior %.1f, media %.1f" % (
        100 * pior, len(so_b), 100 * max(so_b or [0]), 100 * sum(so_b) / max(1, len(so_b))))


# =================================================================== ident (criterio 7)
def _ident_um(args):
    a, k, qual = args
    b10._init(a, k)
    R = f8.regras(a, k)
    if qual == "soberano":
        o = next(x for x in f8._R().opp if x["id"] == "opp_nac_champ")
        adv = (o["strength"], o["agility"], o["endurance"])
        jog = tuple(x * 1.05 for x in adv)
    elif qual == "acougueiro":
        adv = a9._cp_adv(copy.deepcopy(a9.CP["passive"]))
        jog = a9.VETOR[(a, k)]
    else:      # Nonato: so guarda, nao trava jeito
        f = next(x for x in a10.W["fighters"] if x["id"] == "night_w2")
        adv = r2.adv_de(a10.com_pistas(f, 0))
        jog = c1._vet(a, k, 30)
    out = []
    for pb in (None, lencol(0.8)):
        a9.B["pas"] = pb
        a9._SEL.clear()
        rs = []
        for t in R.tac_ids:
            for s in range(1, 201):
                r = R.lutar(jog, adv, t, s)
                rs.append((r["win"], r["ko"], round(r["t"], 6), round(r["pct"][0], 9), round(r["pct"][1], 9)))
        out.append(rs)
    return args, out[0] == out[1], sum(x[0] for x in out[0]) / len(out[0])


def sec_ident():
    tarefas = [(a, k, q) for (a, k) in f8.COMBOS for q in ("soberano", "acougueiro", "nonato")]
    with Pool(f8._proc()) as pool:
        res = pool.map(_ident_um, tarefas, chunksize=1)
    print("\n## Criterio 7: com e sem o LENCOL de 2a arte (x0,8), 3 taticas x 200 sementes: lutas identicas?")
    for args, ig, w in res:
        print("- %s %s x %s: %s (vitoria media %.0f%%)" % (f8.NOME[args[0]], f8.NOME_P[(args[0], args[1])], args[2], "IDENTICAS" if ig else "DIFEREM", 100 * w))
    print("- todas identicas: %s" % all(r[1] for r in res))


# =================================================================== teto (criterio 18)
_TETO = {"on": False}


def _forca10c2(args):
    rs = sys.modules["ronda2a_sim"]
    cps, semente, vi, arte, ctr = args
    nome = rs.VARS[vi][0]
    a2 = nome.split(":")[1] if nome.startswith("tudo_max_b") else ""
    if a2 == arte:
        a2 = ""
    os.environ["SIM_9A_B"] = a2
    a9._L9["nos"] = {n["id"] for n in a9.NOS} if a2 else set()
    a9._SEL.clear()
    try:
        return _TETO["base"](args)
    finally:
        os.environ["SIM_9A_B"] = ""
        a9._L9["nos"] = set()
        a9.B["pas"] = None


def _patch_teto():
    """Variantes novas do teto (tudo_max + 2a arte x0,8 com a LINHAGEM cheia), uma por 2a arte em SIM_10C2_TETO_B (padrao sheet). Feito no
    import (SIM_10C2_TETO=1) para valer tambem nos processos do Pool."""
    if _TETO["on"]:
        return
    _TETO["on"] = True
    rs = sys.modules["ronda2a_sim"]
    _TETO["base"] = rs._forca_um
    pb_ant = a9.passiva_b
    a9.passiva_b = lambda arte2, mult: lencol(mult) if arte2 == "sheet" else pb_ant(arte2, mult)
    rs._forca_um = _forca10c2
    for x in os.environ.get("SIM_10C2_TETO_B", "sheet").split(","):
        rs.VARS.append(("tudo_max_b:%s" % x, "todos_max", ["cat_rooftop", "cat_watch", "cat_thanks"]))


if os.environ.get("SIM_10C2_TETO") == "1":
    _patch_teto()


def sec_teto():
    """O teto da 9c2 (c2.sec_teto -> 9c1 -> 8b1.sec_ronda) com as variantes de _patch_teto. O robo da forca escolhe o plano B pela regra de
    sempre (trava + so se for melhor). Rodar com SIM_10C2_TETO=1 (os processos do Pool precisam do remendo no import)."""
    os.environ["SIM_10C2_TETO"] = "1"
    _patch_teto()
    f8._init8(quieto=True)
    os.environ["SIM_STAY8"] = "0"
    a10.c2.sec_teto()


# =================================================================== exportar
class Gravador(random.Random):
    ultimo = None

    def __init__(self, semente=None):
        super().__init__(semente)
        self.sorteados = []
        Gravador.ultimo = self

    def random(self):
        x = super().random()
        self.sorteados.append(x)
        return x


def _ev_json(e):
    if e["who"] == -1:
        return [round(e["t"], 9), -1, "sheet_on", False, 0.0, e["until"], 0, False, ""]
    return [e["t"], e["who"], e["type"], bool(e.get("counter", False)), e.get("damage", 0.0), e.get("life_after", 0.0),
            e.get("sheet", 0), bool(e.get("covered", False)), e.get("finish", "")]


FIM = {"dano": "damage", "dano_dele": "damage", "pontos": "points", "lencol_ko": "sheet_ko"}


def _caso(R, jog, adv, tat, semente=None, draws=None, guard=None, life0=1.0, rotulo=""):
    R.guard_t, R.guard_m = (guard[0] * R.c["round_length"], guard[1]) if guard else (-1.0, 1.0)
    b10._V10[0] = life0
    try:
        if draws is None:
            g = Gravador(semente)
            b10._RNG10[-999] = g
            r = _lutar_sheet(R, jog, adv, tat, -999, True)
            b10._RNG10.pop(-999, None)
            draws = list(g.sorteados)
        else:
            r = _lutar_sheet(R, jog, adv, tat, 0, True, sorteios=draws)
    finally:
        b10._V10[0] = 1.0
        R.guard_t, R.guard_m = -1.0, 1.0
    est = estado_sheet(R, jog, adv, tat)
    return {"label": rotulo, "player": list(jog), "opponent": list(adv), "tactic": tat, "passive": copy.deepcopy(R.pas),
            "guard": {"rounds": guard[0], "taken_mult": guard[1]} if guard else None, "life0": life0,
            "draws": draws[:r["usados"]] if r["usados"] else draws, "win": r["win"], "ko": r["ko"],
            "t_ko": r["t_ko"] if r["t_ko"] is not None else -1.0, "t_end": r["t"], "pct_player": r["pct"][0], "pct_opponent": r["pct"][1],
            "vmax": list(r["vmax"]), "finish": FIM[r["metodo"]], "attempts": r["tentativas"],
            "covers": [[p["hit_t"], p["t0"], p["t1"], p["waited"]] for p in r["panos"]], "full_no_time": r["cheio_sem_tempo"],
            "draws_used": r["usados"] if draws is not None else 0,
            "events": [_ev_json(e) for e in r["ev"]],
            "est": {kk: v for kk, v in est.items() if isinstance(v, (int, float, bool, str))}}


def sec_exportar():
    b10._init("boxing", 1)
    R = regras_lencol_principal(1.0)
    R0 = f8._R()
    rng = random.Random(1012)
    casos = []
    advs = [b9._t(o) for o in b9.MUN] + [(o["strength"], o["agility"], o["endurance"]) for o in R0.opp[6:]]
    for i in range(120):
        adv = advs[rng.randrange(len(advs))]
        m = rng.uniform(0.6, 1.4)
        w = [rng.random() + 0.3 for _ in range(3)]
        s = sum(w)
        jog = tuple(sum(adv) * m * x / s for x in w)
        tat = R.tac_ids[i % 3]
        mult = (1.0, 0.6, 0.8)[(i // 3) % 3]
        R.pas = lencol(mult)
        guard = [(1, 0.5), (2, 0.6), None, None][i % 4]
        life0 = 1.0 if i % 5 else 0.7
        casos.append(_caso(R, jog, adv, tat, semente=50000 + i, guard=guard, life0=life0, rotulo="aleatorio_%d" % i))
    R.pas = lencol(1.0)
    # bordas com sorteios escolhidos (r_esq 0,99 = ninguem esquiva; r_crit 0,99 = sem critico; r_var 0,5 = dano medio; r_arte 0,99 = sem K.O.
    # do pano / 0,0 = o K.O. do pano sai sempre que pode). O jogador e procurado (escala) ate a luta cair no caso pedido.
    def _busca(rot, t, dr, ok, adv=(1e9, 1e9, 1e9), forma=(1.0, 1.0, 1.0), pas=None, guard=None, life0=1.0):
        R.pas = pas or lencol(1.0)
        for i in range(1, 400):
            e = 0.05 * i
            jog = tuple(e * x * 1e9 for x in forma)
            cc = _caso(R, jog, adv, t, draws=list(dr), guard=guard, life0=life0, rotulo=rot)
            if ok(cc):
                return cc
        raise SystemExit("borda sem caso: " + rot)
    sem = [0.99, 0.99, 0.5, 0.99] * 80
    ko0 = [0.99, 0.99, 0.5, 0.0] * 80
    bordas = [
        _busca("pontos_com_2_panos", "aggressive", sem, lambda c: c["finish"] == "points" and len(c["covers"]) >= 2, forma=(0.3, 1.0, 3.0)),
        _busca("ko_debaixo_do_pano", "aggressive", ko0, lambda c: c["finish"] == "sheet_ko", forma=(1.0, 1.0, 2.0)),
        _busca("terceiro_golpe_derruba_sem_pano", "aggressive", sem,
               lambda c: not c["win"] and c["ko"] and len([e for e in c["events"] if e[1] == 1 and e[2] in ("hit", "crit")]) == 3, forma=(0.01, 0.5, 1.0),
               adv=(3e9, 1e9, 1e9)),
        _busca("contra_ataque_com_pano", "counter", [0.99, 0.99, 0.5, 0.99, 0.0, 0.99, 0.5, 0.99] * 50,
               lambda c: len(c["covers"]) >= 1 and any(e[3] for e in c["events"]), forma=(0.3, 1.0, 3.0)),
        _busca("guarda_1_round_life0", "defensive", sem, lambda c: len(c["covers"]) >= 1, forma=(0.5, 1.0, 3.0), guard=(1, 0.5), life0=0.7),
        _busca("espera_o_round", "aggressive", sem, lambda c: any(x[3] for x in c["covers"]), forma=(0.3, 1.0, 3.0),
               pas=dict(lencol(1.0), launch_s=0.5)),
        _busca("cheio_sem_tempo_no_fim", "aggressive", sem, lambda c: c["full_no_time"], forma=(0.3, 1.0, 3.0),
               pas=dict(lencol(1.0), hits_to_fill=9, launch_s=0.5)),
        _busca("cobertura_cortada_no_gongo", "aggressive", sem, lambda c: any(x[2] < x[1] + 1.2 - 1e-6 for x in c["covers"]),
               forma=(0.3, 1.0, 3.0)),
    ]
    casos.extend(bordas)
    R.pas = lencol(1.0)
    p = os.path.join(RAIZ, "tests", "data", "fase10c2_casos.json")
    rule = []
    pvs = {"bigorna": {"locks": {"fast_hands": {"ko_per_streak": 0.0, "ko_cap": 0.0}}},
           "soberano": {"locks": {t: {"x": 0.5} for t in ("fast_hands", "counter_punch", "submission", "top_control", "shin", "thai_clinch", "sheet")}},
           "acougueiro_fin": {"locks": {"submission": {"sub_base": 1.25}, "fast_hands": {"ko_cap": 0.5}, "sheet": {"ko_base": 0.5}}},
           "nonato": {"guard": {"rounds": 2, "taken_mult": 0.5}},
           "visitante": {"guard": {"rounds": 1, "taken_mult": 0.5}, "locks": {"fast_hands": {"damage_mult": 0.9}, "submission": {"sub_base": 0.8}}},
           "maior_que_1": {"locks": {"shin": {"spin_ko": 1.25}}}}
    for nome, pv in pvs.items():
        for tm in ("fast_hands", "counter_punch", "submission", "top_control", "shin", "thai_clinch"):
            rule.append({"opp": nome, "opp_passive": pv, "main_type": tm, "plan_b_type": "sheet",
                         "uses_b": bool(_usa_b_ant(tm, "sheet", pv))})
    with open(p, "w", encoding="utf-8") as fh:
        json.dump({"_doc": "Fase 10c2 (docs/fases/fase10c2-design.md). Gerado por tools/sim/fase10c2_sim.py exportar. 'exatos': lutas do 7o laco "
                           "(passiva type sheet, O LENCOL) com os sorteios explicitos (4 por ataque: r_esq, r_crit, r_var, r_arte; o inicio da "
                           "cobertura nao sorteia): use Luta.lutar_com_sorteios com passiva = 'passive' e a passiva do adversario so com 'guard' "
                           "(quando nao nulo); life0 = vida inicial do jogador (cen.life0). Esperado EXATO (1e-6): win, ko, t_ko, t_end, pct, "
                           "finish, attempts, covers [[t_do_acerto, t0, t1, esperou]], full_no_time e os eventos [t, quem (-1 = o pano cobre), "
                           "tipo, contragolpe, dano, vida_depois (no sheet_on: t1), pontinhos depois, coberto, finish]. 'rule': usa_b com o tipo "
                           "sheet (lado do plano B: QUALQUER entrada locks.sheet fecha). 'plan_b': campos x mult.",
                   "passive": SHEET, "plan_b_fields": FIELDS_B,
                   "plan_b": [{"mult": m, "passive": lencol(m)} for m in (0.6, 0.7, 0.8)],
                   "exatos": casos, "rule": rule}, fh, ensure_ascii=False, indent=1)
    fins = {}
    for c_ in casos:
        fins[c_["finish"]] = fins.get(c_["finish"], 0) + 1
    print("gravado %s: %d casos exatos (%s), %d de regra; com pano: %d; esperou o round: %d; cheio sem tempo: %d" % (
        p, len(casos), fins, len(rule), sum(1 for c_ in casos if c_["covers"]), sum(1 for c_ in casos if any(x[3] for x in c_["covers"])),
        sum(1 for c_ in casos if c_["full_no_time"])))


def main():
    print("O LENCOL: %s; plano B: %s" % (json.dumps({k: v for k, v in SHEET.items() if k != "tactics"}), FIELDS_B), flush=True)
    for s in sys.argv[1:] or ["forca"]:
        {"forca": sec_forca, "planob": sec_planob, "raros": sec_raros, "ver": sec_ver, "honesta": sec_honesta, "ident": sec_ident,
         "teto": sec_teto, "exportar": sec_exportar}[s]()


if __name__ == "__main__":
    main()
