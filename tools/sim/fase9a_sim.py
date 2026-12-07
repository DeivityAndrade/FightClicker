"""Simulacao da Fase 9a (segunda arte como PLANO B, regiao LINHAGEM, travas do Acougueiro, minigame com 2 artes).

Design: docs/fases/fase9a-design.md. Valores: data/linhagem.json (plano B, mentor, minigame, nos LINHAGEM) e data/ronda.json
(travas do Acougueiro). Roda em cima do fase8b2_sim.py (robo do jogo de hoje: P1d + liga nacional + complexo + ELITE); so ACRESCENTA:
  1. PLANO B: com a 2a arte (SIM_9A_B = "boxing" | "bjj" | "muay_thai"; "" = sem), contra quem tem locks[tipo da sua passiva] e NAO
     tem locks[tipo do plano B], a luta usa a passiva 1 da 2a arte com fields x mult (mult = base_mult + nos plan_b_bonus) e extra 0.
     Mesmo motor (a escolha e so qual passiva vai para o motor). Previa, risco e luta usam a mesma escolha (honesta por construcao).
  2. Regiao LINHAGEM (trava "lineage" = 1o cinturao nacional da linhagem). O robo compra como sempre (o mais barato que cabe).
     A 2a arte vale a partir da campanha SEGUINTE a compra do lin_mentor (escolhe na chegada a academia).
  3. O James preparado grava o tipo com que a escola venceu DE VERDADE (plano B conta como o tipo do plano B).

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase9a_sim.py [secao ...]
Secoes:
  acougueiro   travas do Acougueiro com o vetor proprio de cada combinacao (P2b), varredura (SIM_9A_CP, SIM_9A_SUB) + desafio
  estados      robo (8b2) sem 2a arte: guarda os atributos de cada luta do dia por combinacao e adversario em SIM_CACHE9A
  planob       com o cache: para cada adversario com trava e cada (combinacao, 2a arte): melhor tatica com e sem plano B
               (treino mediano do degrau x1,0 e x0,85), base_mult e com a LINHAGEM cheia; escolha do robo (2a arte "certa")
  honesta      previa x real em 1000 lutas por adversario com trava e cada (combinacao, 2a arte)
  campanha     robo com LINHAGEM e plano B (18 linhas: 6 sem 2a arte + 12 com): LINHAGEM fecha, ELITE fecha, tempo ate o campeao
  minigame     sorteio do convite com 2 artes (vagas, nunca 3 iguais, convites por hora) - puro, sem robo
Alavancas: SIM_9A_BASE (base_mult), SIM_9A_MAX, SIM_9A_LIN="lin_mentor=10000;..." (custos), SIM_9A_CP="ko_per_charge,ko_cap"
(lista ";"), SIM_9A_SUB="sub_base,sub_cap[,grip]" (lista ";"), SIM_N9 (jogadores; 8), SIM_K9 (campanhas; 20), SIM_CPS, SIM_COMBOS,
SIM_9A_LINHAS ("boxing:1:bjj,..." linhas da campanha), SIM_CACHE9A (arquivo do cache de estados).
"""
import copy
import json
import os
import random
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase8b2_sim as b2  # noqa: E402  (8b2 + 8b1 + pilha do P1d)

b1, f8, f5, f4, f2 = b2.b1, b2.f8, b2.f5, b2.f4, b2.f2
f7c = f8.f7c
f7 = f8.f7
med, pct, mm = f4.mediana, f4.pct, f4.mm
RAIZ = f2.RAIZ
ARTES = ("boxing", "bjj", "muay_thai")
TIPO1 = {"boxing": "fast_hands", "bjj": "submission", "muay_thai": "shin"}
NOME_T = b1.NOME_T
CACHE = os.environ.get("SIM_CACHE9A", os.path.join(os.environ.get("TEMP", "."), "fase9a_estados.json"))

with open(os.path.join(RAIZ, "data", "linhagem.json"), encoding="utf-8") as _fh:
    LIN = json.load(_fh)
PB = LIN["plan_b"]
if os.environ.get("SIM_9A_FIELDS"):          # ex.: shin=spin_ko+mark_per_kick;submission=sub_base+sub_cap
    for item in os.environ["SIM_9A_FIELDS"].split(";"):
        t, cs = item.split("=")
        PB["fields"][t] = cs.split("+")
if os.environ.get("SIM_9A_ARTMULT"):         # ex.: muay_thai=0.8 (multiplica o mult so dessa 2a arte)
    PB["art_mult"] = {x.split("=")[0]: float(x.split("=")[1]) for x in os.environ["SIM_9A_ARTMULT"].split(";")}
if os.environ.get("SIM_9A_BASE"):
    PB["base_mult"] = float(os.environ["SIM_9A_BASE"])
if os.environ.get("SIM_9A_MAX"):
    PB["max_mult"] = float(os.environ["SIM_9A_MAX"])
NOS = LIN["skill_tree"]["nodes"]
if os.environ.get("SIM_9A_LIN"):
    for item in os.environ["SIM_9A_LIN"].split(";"):
        i, v = item.split("=")
        next(n for n in NOS if n["id"] == i)["cost"] = int(v)
NOS_IDS = [n["id"] for n in NOS]
TIPOS_LUTA = ("second_art", "plan_b_bonus")


# =================================================================== plano B (a mesma regra do jogo)
def passiva_b(arte2, mult):
    """Passiva 1 da 2a arte com os campos do 'jeito' x mult (a original nao muda)."""
    P = copy.deepcopy(f7c.P1[arte2])
    mult = mult * PB.get("art_mult", {}).get(arte2, 1.0)
    for campo in PB["fields"][P["type"]]:
        P[campo] = P[campo] * mult
    return P


def mult_de(nos):
    m = PB["base_mult"] + sum(n["effect"]["value"] for n in NOS if n["id"] in nos and n["effect"]["type"] == "plan_b_bonus")
    return min(m, PB["max_mult"])


def trava_ativa(pv, tipo):
    """Trava ativa = locks[tipo] existe e tem algum multiplicador < 1 (a 'trava' >= 1 do Acougueiro na Finalizacao nao conta)."""
    lk = ((pv or {}).get("locks", {}) or {}).get(tipo)
    return bool(lk) and any(float(v) < 1.0 for v in lk.values())


def usa_b(tipo_main, tipo_b, pv):
    """A regra: ele trava o seu jeito (trava ativa, < 1) e NAO tem locks[tipo do plano B] (qualquer valor). Assim quem tem entrada para os
    dois jeitos (Soberano, Acougueiro, inclusive a 'chave cedida' x1,25 dele) nunca abre o plano B (design 9a secao 2.1, decisao do 9a2)."""
    tem_b = bool(((pv or {}).get("locks", {}) or {}).get(tipo_b))
    return bool(tipo_b) and trava_ativa(pv, tipo_main) and not tem_b


B = {"pas": None}          # plano B ativo no processo (um jogador por vez)
_lutar8 = f7.RegrasArte.lutar            # o da 8a1 (com a passiva dele)
_estado8 = f7.RegrasArte.estado_passiva
_SEL = {}


def _rb(R):
    """As mesmas regras com a passiva do plano B (extra 0). Cache por passiva."""
    P = B["pas"]
    cache = R.__dict__.setdefault("_rb9", {})
    Rb = cache.get(id(P))
    if Rb is None:
        Rb = copy.copy(R)
        Rb.__dict__.pop("_rb9", None)
        Rb._c8 = {}
        Rb.pas = P
        Rb.extra = 0.0
        Rb._b9 = True
        cache[id(P)] = Rb
    return Rb


def escolhe_b(R, jog, adv, tatica):
    """A regra da secao 2.1: trava ativa no seu jeito, livre no do plano B E, NESTA tatica, a chance do plano B (mesmas sementes 1..samples
    da previa) maior que a da principal. Empate = principal."""
    P = B["pas"]
    if P is None or R.pas is None or R.__dict__.get("_b9") or R.__dict__.get("_ja8") or not usa_b(R.pas["type"], P["type"], f8.PAS.get(tuple(adv))):
        return False
    key = (id(R), tuple(jog), tuple(adv), tatica, id(P), id(f8.PAS.get(tuple(adv))))
    v = _SEL.get(key)
    if v is None:
        if len(_SEL) > 200000:
            _SEL.clear()
        n = R.risk["samples"]
        Rb = _rb(R)
        wm = sum(_lutar8(R, jog, adv, tatica, s)["win"] for s in range(1, n + 1))
        wb = sum(_lutar8(Rb, jog, adv, tatica, s)["win"] for s in range(1, n + 1))
        v = wb > wm
        _SEL[key] = v
    return v


def lutar9(self, jog, adv, tatica, semente, registro=False):
    if B["pas"] is not None and escolhe_b(self, jog, adv, tatica):
        return _lutar8(_rb(self), jog, adv, tatica, semente, registro)
    return _lutar8(self, jog, adv, tatica, semente, registro)


def estado9(self, jog, adv, tatica):
    if B["pas"] is not None and escolhe_b(self, jog, adv, tatica):
        return _estado8(_rb(self), jog, adv, tatica)
    return _estado8(self, jog, adv, tatica)


f7.RegrasArte.lutar = lutar9
f7.RegrasArte.estado_passiva = estado9


def tipo_efetivo(R, jog, adv, tatica):
    if R.pas is None:
        return ""
    return B["pas"]["type"] if escolhe_b(R, jog, adv, tatica) else R.pas["type"]


def _gravar9(self):
    ult = self.lutas[-1] if self.lutas else None
    if b1.JN and ult is not None and ult["opp"] in ("opp_james", b1.JN_ID):
        o = next(x for x in self.R.opp if x["id"] == ult["opp"])
        tp = tipo_efetivo(self.R, tuple(ult["attr"]), (o["strength"], o["agility"], o["endurance"]), ult["tat"])
    else:
        tp = b1._tipo(self)
    if b1._S8["last_k"] != self.k:
        b1._S8["prev"] = b1._S8["last"]
    b1._S8["last"], b1._S8["last_k"] = tp, self.k


b1._gravar_vitoria_james = _gravar9


# =================================================================== regiao LINHAGEM no robo
_L9 = {}


def _zerar9():
    _L9.clear()
    _L9.update({"nos": set(), "camp": []})


_zerar9()
_zerar_ant = b2.f82._zerar_linhagem


def _zerar_linhagem9():
    _zerar_ant()
    _zerar9()
    B["pas"] = None


b2.f82._zerar_linhagem = _zerar_linhagem9
_trava_ant = f5.trava_ok
_mapa_ant = f5.mapa_de
_comprar_ant = f5.comprar_mapa
_bonus_ant = f5.bonus54


def _trava9(n, flags):
    if n.get("lock") == "lineage":
        return b1._S8.get("nb", 0) > 0
    return _trava_ant(n, flags)


def _mapa9(tree):
    m = _mapa_ant(tree)
    if m is None:
        return m
    for n in NOS:
        n2 = dict(n)
        n2["neighbors"] = [v for v in n["neighbors"] if v in m or v in NOS_IDS]
        m[n["id"]] = n2
    return m


def _comprar9(mapa, comprados, legado, flags, artes_robo):
    c, l = _comprar_ant(mapa, comprados, legado, flags, artes_robo)
    _L9["nos"] = {i for i in c if i in NOS_IDS}
    return c, l


def _bonus9(mapa, comprados, arte):
    return _bonus_ant(mapa, {i for i in comprados if not (i in NOS_IDS and mapa.get(i, {}).get("effect", {}).get("type") in TIPOS_LUTA)},
                      arte)


f5.trava_ok = _trava9
f5.mapa_de = _mapa9
f5.comprar_mapa = _comprar9
f5.bonus54 = _bonus9

_rodar_ant = b2.P.r2.Carreira2a.rodar      # o de fora (8b2: estadia no complexo)


def _rodar9(self):
    if getattr(self, "_r9", False):
        return _rodar_ant(self)
    self._r9 = True
    arte2 = os.environ.get("SIM_9A_B", "")
    nos0 = set(_L9["nos"])
    ativo = bool(arte2) and "lin_mentor" in nos0 and arte2 != self.arte
    B["pas"] = passiva_b(arte2, mult_de(nos0)) if ativo else None
    r = _rodar_ant(self)
    B["pas"] = None
    _L9["camp"].append({"k": self.k, "b": ativo, "nos": sorted(nos0), "nos_fim": sorted(_L9["nos"]),
                        "att": [(l["opp"], list(l["attr"]), bool(l["win"])) for l in self.lutas if l["opp"] in DIA]})
    return r


b2.P.r2.Carreira2a.rodar = _rodar9


def seq(args):
    _zerar9()
    recs, camp, est, cs = b2.seq(args)
    return recs, camp, est, cs, list(_L9["camp"])


def rodar_linha(arte, k, arte2, cps, n, K):
    os.environ["SIM_9A_B"] = arte2
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=b1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


# =================================================================== estados (cache dos atributos por luta do dia)
DIA = ["opp_reg_1", "opp_reg_2", "opp_reg_3", "opp_james", "opp_nac_1", "opp_nac_2", "opp_james_nac", "opp_nac_champ"]
CURTO = {"opp_reg_1": "Bigorna", "opp_reg_2": "Estaca", "opp_reg_3": "Sabao", "opp_james": "James", "opp_nac_1": "Lince",
         "opp_nac_2": "Jequitiba", "opp_james_nac": "JamesN", "opp_nac_champ": "Soberano", "tire": "Pneu", "gate": "Portao",
         "apagao": "Apagao", "opp_ringue_lobo": "Lobo", "opp_ringue_campeao": "Acougueiro"}


def sec_estados():
    """Atributos de cada luta do dia por combinacao e adversario, tirados das corridas gravadas (secao rodar). Todas as campanhas
    (antes e depois da 2a arte: a 2a arte nao muda o treino, so a luta)."""
    est = {}
    for (a, k, arte2, cps), res in carregar_corridas().items():
        for pl in res:
            for c in pl["lc"]:
                for oid, at, _w in c["att"]:
                    est.setdefault("%s|%d|%s" % (a, k, oid), []).append(at)
    with open(CACHE, "w", encoding="utf-8") as fh:
        json.dump(est, fh)
    print("gravado %s (%d chaves; lutas por chave: min %d)" % (CACHE, len(est), min(len(v) for v in est.values())))


def carregar_estados():
    with open(CACHE, encoding="utf-8") as fh:
        return json.load(fh)


def _vet(lst):
    return tuple(med([x[i] for x in lst]) for i in range(3))


# =================================================================== motor: regras de cada combinacao (com ou sem plano B)
def _regras(a, k):
    return f7c.regras(a, k) if a else f8._R()


def adv_do_dia(oid):
    return f8._adv(oid)


def _pv(oid, estudo=None):
    if oid == b1.JN_ID:
        b1.usar_estudo(estudo or "")
    return f8.PAS.get(adv_do_dia(oid))


def melhor(R, jog, adv, n=200):
    ps = {t: R.chance(jog, adv, t, n) for t in R.tac_ids}
    bt = max(R.tac_ids, key=lambda t: ps[t])
    return ps[bt], bt, ps


def _planob_um(args):
    a, k, arte2, mult, oid, jog = args
    estudo = TIPO_DA[(a, k)] if oid == b1.JN_ID else None
    R = _regras(a, k)
    _pv(oid, estudo)
    adv = adv_do_dia(oid)
    B["pas"] = None
    sem = melhor(R, jog, adv)
    B["pas"] = passiva_b(arte2, mult) if arte2 else None
    com = melhor(R, jog, adv)
    B["pas"] = None
    sl = melhor(f8.sem_passiva_adv(R), jog, adv)
    return a, k, arte2, mult, oid, sem[0], sem[1], com[0], com[1], sl[0]


TIPO_DA = f8.TIPO_DA


def _init_motor():
    f8._init8(quieto=True)


def travados(a, k):
    """Adversarios do dia que travam o jeito da combinacao (o James preparado: estudando o SEU jeito)."""
    tp = TIPO_DA[(a, k)]
    out = []
    for oid in DIA:
        if oid == b1.JN_ID:
            out.append(oid)
            continue
        pv = f8.PAS.get(adv_do_dia(oid))
        if any(usa_b(tp, TIPO1[x], pv) for x in ARTES if x != a):
            out.append(oid)
    return out


def sec_planob():
    _init_motor()
    est = carregar_estados()
    mults = sorted({PB["base_mult"], min(PB["max_mult"], mult_de(NOS_IDS))})
    if os.environ.get("SIM_9A_MULTS"):
        mults = [float(x) for x in os.environ["SIM_9A_MULTS"].split(",")]
    esc = [float(x) for x in os.environ.get("SIM_9A_ESC", "1,0.85").split(",")]
    tarefas = []
    for (a, k) in f8.COMBOS:
        for oid in travados(a, k):
            lst = est.get("%s|%d|%s" % (a, k, oid))
            if not lst:
                continue
            v = _vet(lst)
            for e in esc:
                jog = tuple(e * x for x in v)
                for arte2 in [x for x in ARTES if x != a]:
                    for m in mults:
                        tarefas.append((a, k, arte2, m, oid + "@%.2f" % e, jog))
    with Pool(f8._proc(), initializer=_init_motor) as pool:
        res = pool.map(_planob_x, tarefas, chunksize=1)
    tab = {}
    for a, k, arte2, m, oo, s, st, c, ct, sl in res:
        tab[(a, k, arte2, m, oo)] = (s, st, c, ct, sl)
    print("\n## Plano B contra quem trava o seu jeito (melhor tatica; 200 sementes). Treino = mediana dos atributos da combinacao "
          "naquele degrau (robo 8b2) x1,0 e x0,85. mult = %s. 'sem trava' = o mesmo adversario sem a passiva dele." % mults)
    print("| adversario | combinacao | treino | sem 2a arte | sem trava | plano B (%s): as duas 2as artes |" % " / ".join("x%.2f" % m for m in mults))
    print("|---|---|---|---|---|---|")
    piores = []
    escolha = {}
    for (a, k) in f8.COMBOS:
        for oid in travados(a, k):
            for e in esc:
                oo = oid + "@%.2f" % e
                linhas = [(arte2, [tab.get((a, k, arte2, m, oo)) for m in mults]) for arte2 in ARTES if arte2 != a]
                if not linhas[0][1][0]:
                    continue
                s, st, _, _, sl = linhas[0][1][0]
                cel = []
                for arte2, vs in linhas:
                    cel.append("%s: %s" % (NOME_T[TIPO1[arte2]], " / ".join("%.0f%% %s" % (100 * v[2], v[3][:3]) for v in vs)))
                    if e == 1.0:
                        piores.append((vs[0][2] - s, a, k, arte2, oid))
                    else:
                        escolha.setdefault((a, k), {}).setdefault(arte2, []).append(vs[0][2])
                print("| %s | %s %s | x%.2f | %.0f%% %s | %.0f%% | %s |" % (CURTO[oid], f8.NOME[a], f8.NOME_P[(a, k)], e, 100 * s, st[:3],
                                                                         100 * sl, " ; ".join(cel)), flush=True)
    print("\n### Ganho do plano B (pontos, x1,0, base_mult): pior e melhor")
    piores.sort()
    for d, a, k, arte2, oid in piores[:5] + piores[-5:]:
        print("- %s %s + %s contra %s: %+.0f" % (f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]], CURTO[oid], 100 * d))
    print("\n### Escolha do robo: a 2a arte com a maior chance media contra quem trava o jeito dele (x0,85, base_mult; empate = metade para cada)")
    cont = {x: 0 for x in ARTES}
    for (a, k), d in escolha.items():
        medias = {x: sum(v) / len(v) for x, v in d.items()}
        topo = max(medias.values())
        bons = [x for x, v in medias.items() if v >= topo - 0.005]
        for bx in bons:
            cont[bx] += 1.0 / len(bons)
        bx = "/".join(bons)
        print("- %s %s: %s -> %s" % (f8.NOME[a], f8.NOME_P[(a, k)], ", ".join("%s %.0f%%" % (NOME_T[TIPO1[x]], 100 * v)
                                                                             for x, v in medias.items()), " / ".join(NOME_T[TIPO1[y]] for y in bx.split("/"))))
    tot = sum(cont.values())
    print("- contagem: %s (maior fatia %.0f%%; meta <= 50%%)" % (", ".join("%s %.1f" % (NOME_T[TIPO1[x]], v) for x, v in cont.items()),
                                                                 100 * max(cont.values()) / tot if tot else 0))


def _planob_x(args):
    a, k, arte2, m, oo, jog = args
    oid = oo.split("@")[0]
    r = _planob_um((a, k, arte2, m, oid, jog))
    return r[0], r[1], r[2], r[3], oo, r[5], r[6], r[7], r[8], r[9]


# =================================================================== previa honesta com plano B
def _honesta_um(args):
    a, k, arte2, oid, lst, nh, semente = args
    estudo = TIPO_DA[(a, k)] if oid == b1.JN_ID else None
    R = _regras(a, k)
    _pv(oid, estudo)
    adv = adv_do_dia(oid)
    B["pas"] = passiva_b(arte2, PB["base_mult"]) if arte2 else None
    rng = random.Random(semente)
    sp = sw = 0.0
    for _ in range(nh):
        base = lst[rng.randrange(len(lst))]
        e = 0.6 + 0.8 * rng.random()
        jog = tuple(x * e for x in base)
        tat = R.tac_ids[rng.randrange(3)]
        sp += R.chance(jog, adv, tat, R.risk["samples"])
        sw += R.lutar(jog, adv, tat, rng.randrange(1 << 31) + 100000)["win"]
    B["pas"] = None
    return a, k, arte2, oid, sp / nh, sw / nh


def sec_honesta(nh):
    _init_motor()
    est = carregar_estados()
    tarefas = []
    for (a, k) in f8.COMBOS:
        for oid in travados(a, k):
            lst = est.get("%s|%d|%s" % (a, k, oid))
            if lst:
                for arte2 in [x for x in ARTES if x != a]:
                    tarefas.append((a, k, arte2, oid, lst, nh, 99))
    with Pool(f8._proc(), initializer=_init_motor) as pool:
        res = pool.map(_honesta_um, tarefas, chunksize=1)
    pior = 0.0
    print("\n## Previa honesta com plano B (%d lutas; atributos reais x0,6..1,4; tatica sorteada; James estudando o jeito principal)" % nh)
    print("| adversario | combinacao + 2a arte | previa | real | diferenca |")
    print("|---|---|---|---|---|")
    for a, k, arte2, oid, p, w in res:
        pior = max(pior, abs(w - p))
        print("| %s | %s %s + %s | %.1f%% | %.1f%% | %+.1f |" % (CURTO[oid], f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]],
                                                            100 * p, 100 * w, 100 * (w - p)))
    print("- pior: %.1f pontos (meta <= 5)" % (100 * pior))


# =================================================================== Acougueiro: travas com o vetor proprio
with open(os.path.join(RAIZ, "data", "ronda.json"), encoding="utf-8") as _fh:
    _RG = json.load(_fh)["nights"]
CP = next(f for f in _RG["ringue"]["fighters"] if f["id"] == "opp_ringue_campeao")
NOITE = {"tire": next(b for b in _RG["alley"]["bandits"] if b["id"] == "tire"),
         "gate": next(b for b in _RG["alley"]["bandits"] if b["id"] == "gate"),
         "apagao": _RG["alley"]["boss"], "opp_ringue_lobo": _RG["ringue"]["fighters"][0]}
# Mediana do vetor (F, A, R) de quem venceu o Vampiro, por combinacao (polimento2b-design.md; o mesmo do polimento2b_motor.gd).
VETOR = {(None, 0): (2.39e9, 2.10e9, 2.49e9), ("boxing", 1): (2.199e9, 2.475e9, 2.384e9), ("boxing", 2): (2.578e9, 2.912e9, 2.484e9),
         ("bjj", 1): (1.503e9, 1.293e9, 3.856e9), ("bjj", 2): (1.673e9, 1.478e9, 4.229e9),
         ("muay_thai", 1): (2.533e9, 1.903e9, 2.295e9), ("muay_thai", 2): (2.666e9, 1.932e9, 2.328e9)}


def _cp_adv(pas):
    adv = (float(CP["strength"]), float(CP["agility"]), float(CP["endurance"]))
    f8.PAS[adv] = pas
    return adv


def _acoug_um(args):
    a, k, pas, esc, n = args
    adv = _cp_adv(pas)
    R = _regras(a, k)
    v = VETOR[(a, k)]
    jog = tuple(esc * x for x in v)
    best = des = 0.0
    for t in R.tac_ids:
        w = c = 0
        for s in range(1, n + 1):
            r = R.lutar(jog, adv, t, s)
            if r["win"]:
                w += 1
                c += r["pct"][0] >= 0.8 - 1e-9
        best = max(best, w / n)
        if w / n >= 0.5:
            des = max(des, c / n)
    return a, k, esc, json.dumps(pas["locks"], sort_keys=True), best, des


def sec_acougueiro():
    _init_motor()
    base = copy.deepcopy(CP["passive"])
    def _lista(env, padrao):
        out = []
        for item in os.environ.get(env, padrao).split(";"):
            out.append({c.split("=")[0]: float(c.split("=")[1]) for c in item.split(",") if c})
        return out
    cps = _lista("SIM_9A_CP", "ko_per_charge=0.5,ko_cap=0.5,counter_power=0.8;ko_per_charge=0.5,ko_cap=0.5,counter_power=0.7;"
                 "ko_per_charge=0.5,ko_cap=0.5,dodge_add=0.5;ko_per_charge=0.5,ko_cap=0.5,dodge_add=0.5,counter_power=0.8")
    subs = _lista("SIM_9A_SUB", "sub_base=1,sub_cap=1;sub_base=1,sub_cap=1,grip_per_round=1.25;sub_base=1,sub_cap=1,grip_per_round=1.5")
    n = int(os.environ.get("SIM_9A_NS", "400"))
    tarefas = []
    for (a, k) in [(None, 0)] + list(f8.COMBOS):
        for esc in (1.0, 1.25):
            tarefas.append((a, k, base, esc, n))
    for c in cps:
        p = copy.deepcopy(base)
        p["locks"]["counter_punch"] = c
        for esc in (1.0, 1.25):
            tarefas.append(("boxing", 2, p, esc, n))
    for c in subs:
        p = copy.deepcopy(base)
        p["locks"]["submission"] = c
        for esc in (1.0, 1.25):
            tarefas.append(("bjj", 1, p, esc, n))
    with Pool(f8._proc(), initializer=_init_motor) as pool:
        res = pool.map(_acoug_um, tarefas, chunksize=1)
    print("\n## Acougueiro com o vetor proprio de cada combinacao (melhor tatica; %d sementes; desafio = vitoria com >= 80%% de vida, "
          "so nas taticas >= 50%%)" % n)
    print("| combinacao | travas (so o jeito dela) | x1,0 vitoria / desafio | x1,25 vitoria / desafio |")
    print("|---|---|---|---|")
    lin = {}
    for a, k, esc, lk, w, d in res:
        lin.setdefault((a, k, lk), {})[esc] = (w, d)
    for (a, k, lk), v in lin.items():
        tp = TIPO_DA.get((a, k), "")
        loc = json.loads(lk).get(tp, {}) if tp else {}
        print("| %s %s | %s | %.0f%% / %.0f%% | %.0f%% / %.0f%% |" % (f8.NOME[a], f8.NOME_P.get((a, k), ""), loc or "-",
                                                                100 * v[1.0][0], 100 * v[1.0][1], 100 * v[1.25][0], 100 * v[1.25][1]))


# =================================================================== noite: plano B contra os da noite com trava (Pneu, Portao, Apagao, Lobo)
def sec_noite():
    """Lobo (Ringue) com o vetor de quem chega ao Ringue (VETOR) e o plano B; os do beco so como registro (vem antes do cinturao)."""
    _init_motor()
    print("\n## Noite: Lobo do Ringue (trava Por cima) com o vetor de quem chega ao Ringue x0,7 (o Lobo e o 1o degrau)")
    for (a, k) in f8.COMBOS:
        if TIPO_DA[(a, k)] != "top_control":
            continue
        lobo = NOITE["opp_ringue_lobo"]
        adv = (float(lobo["strength"]), float(lobo["agility"]), float(lobo["endurance"]))
        f8.PAS[adv] = lobo["passive"]
        R = _regras(a, k)
        jog = tuple(0.7 * x for x in VETOR[(a, k)])
        B["pas"] = None
        s = melhor(R, jog, adv)[0]
        for arte2 in ("boxing", "muay_thai"):
            B["pas"] = passiva_b(arte2, PB["base_mult"])
            c = melhor(R, jog, adv)[0]
            print("- %s %s + %s: %.0f%% -> %.0f%%" % (f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]], 100 * s, 100 * c))
        B["pas"] = None


# =================================================================== campanha com LINHAGEM e plano B
def _linhas():
    spec = os.environ.get("SIM_9A_LINHAS", "")
    if spec:
        return [(x.split(":")[0], int(x.split(":")[1]), x.split(":")[2] if len(x.split(":")) > 2 else "") for x in spec.split(",")]
    out = []
    for (a, k) in f8.COMBOS:
        out.append((a, k, ""))
        for arte2 in ARTES:
            if arte2 != a:
                out.append((a, k, arte2))
    return out


OUT9 = os.environ.get("SIM_9A_OUT", os.path.join(os.environ.get("TEMP", "."), "fase9a_corridas"))


def sec_rodar(n, K):
    """Roda as linhas (SIM_9A_LINHAS ou todas) e grava cada uma em OUT9/<arte>_<k>_<2a>_<cps>.json (so o que as medidas usam)."""
    os.makedirs(OUT9, exist_ok=True)
    for (a, k, arte2) in _linhas():
        for cps in b1._cps_l():
            res = rodar_linha(a, k, arte2, cps, n, K)
            dump = []
            for recs, camp, est, cs, lc in res:
                dump.append({"recs": [{"k": r["k"], "fim": r["fim"], "legado": r.get("legado", 0), "legado_sobra": r.get("legado_sobra", 0),
                                       "vit_t": r["vit_t"], "comprados": r.get("comprados", [])} for r in recs],
                             "cs": cs, "lc": lc})
            nome = os.path.join(OUT9, "%s@%d@%s@%d.json" % (a, k, arte2 or "-", cps))
            with open(nome, "w", encoding="utf-8") as fh:
                json.dump(dump, fh)
            print("gravado %s" % nome, flush=True)


def carregar_corridas():
    out = {}
    for f in sorted(os.listdir(OUT9)):
        if f.endswith(".json"):
            a, k, arte2, cps = f[:-5].split("@")
            with open(os.path.join(OUT9, f), encoding="utf-8") as fh:
                out[(a, int(k), "" if arte2 == "-" else arte2, int(cps))] = json.load(fh)
    return out


def _marcos9(recs, cs, lc):
    k_nb = next((c["k"] for c in cs if c["nb"]), None)
    lin_n = {c["k"]: len(c["nos_fim"]) for c in lc}
    fecha = next((kk for kk in sorted(lin_n) if lin_n[kk] == len(NOS_IDS)), None)
    raiz = next((kk for kk in sorted(lin_n) if "lin_mentor" in next(c for c in lc if c["k"] == kk)["nos_fim"]), None)
    b_on = {c["k"] for c in lc if c["b"]}
    elt = {r["k"]: len(r.get("comprados", [])) for r in recs}
    elt_fecha = next((kk for kk in sorted(elt) if elt[kk] == len(b2.NOS_IDS)), None)
    tch = {r["k"]: r["vit_t"][b1.CHAMP_ID] for r in recs if b1.CHAMP_ID in r["vit_t"]}
    return {"k_nb": k_nb, "fecha": fecha, "raiz": raiz, "b_on": b_on, "elt_fecha": elt_fecha, "tch": tch,
            "leg": {r["k"]: r.get("legado", 0) for r in recs}, "sobra": {r["k"]: r.get("legado_sobra", 0) for r in recs}}


def sec_campanha():
    C = carregar_corridas()
    print("\n## Campanha com a LINHAGEM e o plano B (robo 8b2, base %s, %s; corridas gravadas em %s). LINHAGEM %s; plano B base %.2f "
          "max %.2f" % (b1.BASE, b1.MODO8B, OUT9, [(x["id"], x["cost"]) for x in NOS], PB["base_mult"], PB["max_mult"]), flush=True)
    print("| combinacao | 2a arte | cps | 1o nacional (camp med) | raiz LINHAGEM (camp depois: med) | LINHAGEM fecha (camp depois: med; "
          "p90; nunca) | ELITE fecha (depois: med; p90; nunca) | campeao na campanha: antes / com plano B (med) | campanhas com cinturao "
          "nacional depois (fracao) |")
    print("|---|---|---|---|---|---|---|---|---|")
    T = {}
    for (a, k, arte2, cps), res in sorted(C.items()):
        if True:
            ks, rz, fe, ef, t_ant, t_b, frac = [], [], [], [], [], [], []
            for pl in res:
                m = _marcos9(pl["recs"], pl["cs"], pl["lc"])
                if m["k_nb"] is None:
                    continue
                k1 = m["k_nb"]
                ks.append(k1)
                rz.append((m["raiz"] - k1) if m["raiz"] else 99)
                fe.append((m["fecha"] - k1) if m["fecha"] else 99)
                ef.append((m["elt_fecha"] - k1) if m["elt_fecha"] else 99)
                for kk, t in m["tch"].items():
                    if kk <= k1:
                        t_ant.append(t)
                    elif (kk in m["b_on"]) if arte2 else (m["raiz"] is not None and kk > m["raiz"]):
                        t_b.append(t)
                depois = [kk for kk in m["leg"] if kk > k1]
                if depois:
                    frac.append(sum(1 for kk in depois if kk in m["tch"]) / len(depois))
            T[(a, k, arte2, cps)] = med(t_b) if t_b else None
            print("| %s %s | %s | %d/s | %s | %s | %s; %s; %d | %s; %s; %d | %s / %s | %.0f%% |" % (
                f8.NOME[a], f8.NOME_P[(a, k)], NOME_T[TIPO1[arte2]] if arte2 else "-", cps, f4.fmtk(med(ks)) if ks else "-",
                f4.fmtk(med(rz)) if rz else "-", f4.fmtk(med(fe)) if fe else "-", f4.fmtk(pct(fe, .9)) if fe else "-",
                sum(1 for x in fe if x >= 99), f4.fmtk(med(ef)) if ef else "-", f4.fmtk(pct(ef, .9)) if ef else "-",
                sum(1 for x in ef if x >= 99), mm(med(t_ant)) if t_ant else "-", mm(med(t_b)) if t_b else "-",
                100 * med(frac) if frac else 0), flush=True)
    for cps in b1._cps_l():
        v = [(x, kk) for kk, x in T.items() if kk[3] == cps and x]
        if len(v) >= 2:
            lo, hi = min(v), max(v)
            print("- %d/s, tempo ate o campeao nas campanhas com a LINHAGEM: %s (%s) a %s (%s): diferenca %.0f%% (meta <= 15%%)" % (
                cps, mm(lo[0]), lo[1][:3], mm(hi[0]), hi[1][:3], 100 * (hi[0] / lo[0] - 1)))


# =================================================================== minigame com 2 artes (sorteio puro, mesma regra do treino_fora.gd)
def _carregar_mg():
    with open(os.path.join(RAIZ, "data", "minigames.json"), encoding="utf-8") as fh:
        return json.load(fh)["invite"]


def sortear(eleg, pesos, slot, ultimo, seguidos, max_rep, last_mult, u):
    """P2d: escolhe a VAGA pelo peso (a do ultimo x last_mult) e, com o mesmo u, o id dentro dela. Sem AQUECIDO guardado."""
    vaga_do = {i: slot.get(i, i) for i in eleg}
    vaga_ult = vaga_do.get(ultimo, ultimo) if ultimo else ""
    if ultimo and seguidos >= max_rep:
        resto = [i for i in eleg if vaga_do[i] != vaga_ult]
        if resto:
            eleg = resto
    vagas = []
    for i in eleg:
        if vaga_do[i] not in vagas:
            vagas.append(vaga_do[i])
    pv = {v: (1.0 if v in ("train",) else sum(pesos[i] for i in eleg if vaga_do[i] == v)) * (last_mult if v == vaga_ult else 1.0)
          for v in vagas}
    tot = sum(pv.values())
    x = u * tot
    acc = 0.0
    vs = vagas[-1]
    for v in vagas:
        if x < acc + pv[v]:
            vs = v
            break
        acc += pv[v]
    pos = (x - acc) / pv[vs] if pv[vs] > 0 else 0.0
    ids = [i for i in eleg if vaga_do[i] == vs]
    pi = {i: pesos[i] * (last_mult if i == ultimo else 1.0) for i in ids}
    t2 = sum(pi.values())
    y = pos * t2
    acc = 0.0
    for i in ids:
        if y < acc + pi[i]:
            return i
        acc += pi[i]
    return ids[-1]


def sec_minigame(N=30000):
    inv = _carregar_mg()
    dr = inv["draw"]
    split = LIN["minigame"]["second_art_split"]
    slot = {i: d.get("slot", i) for i, d in dr["kinds"].items()}
    arte_mg = {d.get("art"): i for i, d in inv["kinds"].items() if d.get("art")}
    print("\n## Minigame com 2 artes (vaga train dividida; split %.2f). %d convites seguidos por linha; sem AQUECIDO guardado" % (split, N))
    print("| principal + 2a arte | Choque | minigame da principal | minigame da 2a | Demonstracao | 3 iguais seguidos (id) | 3 vagas train seguidas |")
    print("|---|---|---|---|---|---|---|")
    for a in ARTES:
        for a2 in [""] + [x for x in ARTES if x != a]:
            eleg = ["spar", arte_mg[a]] + ([arte_mg[a2]] if a2 else []) + ["demo"]
            pesos = {i: float(dr["kinds"][i]["weight"]) for i in eleg}
            if a2:
                pesos[arte_mg[a]] *= (1 - split)
                pesos[arte_mg[a2]] *= split
            rng = random.Random(5)
            ult, seg, cont, tres, tres_v = "", 0, {i: 0 for i in eleg}, 0, 0
            hist = []
            for _ in range(N):
                i = sortear(eleg, pesos, slot, ult, seg, dr["max_repeat"], dr["last_mult"], rng.random())
                cont[i] += 1
                seg = seg + 1 if (ult and slot.get(i, i) == slot.get(ult, ult)) else 1
                ult = i
                hist.append(i)
                if len(hist) >= 3 and hist[-1] == hist[-2] == hist[-3]:
                    tres += 1
                if len(hist) >= 3 and all(slot.get(h, h) == "train" for h in hist[-3:]):
                    tres_v += 1
            f = lambda i: "%.1f%%" % (100 * cont[i] / N) if i in cont else "-"  # noqa: E731
            print("| %s + %s | %s | %s | %s | %s | %d | %d |" % (f8.NOME[a], f8.NOME[a2] if a2 else "-", f("spar"), f(arte_mg[a]),
                                                               f(arte_mg[a2]) if a2 else "-", f("demo"), tres, tres_v))


# =================================================================== casos exatos para o teste do Programador
def sec_exportar():
    """tests/data/fase9a_casos.json: passiva do plano B por arte e mult, a regra usa_b em casos de dado real, o peso do minigame com 2 artes
    e a LINHAGEM (nos e total). As chances com sementes saem do motor real (tools/sim/fase9a_motor.gd planob) e ficam no design."""
    _init_motor()
    mults = sorted({round(PB["base_mult"] + x, 4) for x in (0.0, 0.1, 0.2)} | {PB["max_mult"]})
    pas = []
    for a2 in ARTES:
        for m in mults:
            P = passiva_b(a2, min(m, PB["max_mult"]))
            pas.append({"art": a2, "mult": m, "type": P["type"], "fields": {c: P[c] for c in PB["fields"][P["type"]]}})
    regra = []
    advs = {o: f8.PAS.get(adv_do_dia(o)) for o in DIA if o != b1.JN_ID}
    for oid, pv in advs.items():
        for (a, k), tp in TIPO_DA.items():
            for a2 in ARTES:
                if a2 == a:
                    continue
                regra.append({"opponent": oid, "art": a, "passive": k, "second_art": a2, "plan_b": usa_b(tp, TIPO1[a2], pv)})
    for est in [""] + list(b1.TIPOS):
        pv = b1.PV.get(est, b1.PV[""])
        for (a, k), tp in TIPO_DA.items():
            for a2 in ARTES:
                if a2 != a:
                    regra.append({"opponent": b1.JN_ID, "studied": est, "art": a, "passive": k, "second_art": a2,
                                  "plan_b": usa_b(tp, TIPO1[a2], pv)})
    cp = CP["passive"]
    for (a, k), tp in TIPO_DA.items():
        for a2 in ARTES:
            if a2 != a:
                regra.append({"opponent": "opp_ringue_campeao", "art": a, "passive": k, "second_art": a2, "plan_b": usa_b(tp, TIPO1[a2], cp)})
    casos = {
        "_doc": "Fase 9a (docs/fases/fase9a-design.md). Gerado por tools/sim/fase9a_sim.py exportar a partir de data/linhagem.json e data/ronda.json.",
        "plan_b": {"base_mult": PB["base_mult"], "max_mult": PB["max_mult"], "passives": pas},
        "rule": regra,
        "lineage_nodes": [{"id": n["id"], "cost": n["cost"], "effect": n["effect"], "root": n.get("root", False)} for n in NOS],
        "lineage_total": sum(n["cost"] for n in NOS),
        "mult_by_nodes": [{"nodes": sorted(c), "mult": mult_de(c)} for c in ([], ["lin_mentor"], ["lin_mentor", "lin_cruzado"],
                                                                              ["lin_mentor", "lin_cruzado", "lin_raizes"], NOS_IDS)],
        "minigame_split": LIN["minigame"]["second_art_split"],
    }
    pth = os.path.join(RAIZ, "tests", "data", "fase9a_casos.json")
    with open(pth, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d casos da regra)" % (pth, len(regra)))


def main():
    secs = sys.argv[1:] or ["acougueiro"]
    f8._init8(quieto=True)
    if "acougueiro" in secs:
        sec_acougueiro()
    if "noite" in secs:
        sec_noite()
    if "rodar" in secs:
        sec_rodar(int(os.environ.get("SIM_N9", "4")), int(os.environ.get("SIM_K9", "18")))
    if "estados" in secs:
        sec_estados()
    if "planob" in secs:
        sec_planob()
    if "honesta" in secs:
        sec_honesta(int(os.environ.get("SIM_NH9", "1000")))
    if "campanha" in secs:
        sec_campanha()
    if "minigame" in secs:
        sec_minigame()
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
