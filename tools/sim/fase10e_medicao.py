"""Medicao de ritmo da Fase 10e1 (escopo docs/fases/fase10e-escopo.md §3.0). Resultado: docs/fases/fase10e1-medicao.md.

Roda em cima do fase10d2_sim.py (pilha inteira + urso + PRENSA, valores de data/league_secret.json). So MEDE; nao muda regra.
Acrescenta:
  - por campanha: motivo do fim (derrota / passou / topo), contra quem, quantas vitorias, se chegou ao templo, se ficou sem dinheiro
    para mudar, e todas as lutas da liga secreta (hora, vitoria, previa);
  - (opcional) um MESTRE-SONDA depois da PRENSA (indice 20): copia da PRENSA (mesmo roteiro EMPERRA, so para ter uma passiva de
    1 regra) com atributos x SIM_10E_M e data SIM_10E_DIAS dias depois da vitoria sobre a PRENSA; trava Por cima e Clinch (E6).
    NAO e o design do mestre: serve so para medir o espaco que sobra (quantas idas ele custa para cada forca/data).

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase10e_medicao.py [secao ...]
Secoes:
  carreira   10 x 18 x 6 combinacoes (SIM_N10D, SIM_K10D, SIM_CPS=4): grava em SIM_10E_OUT
  ritmo      tabelas: idas e campanhas ate urso / PRENSA / mestre-sonda, cauda, nunca
  jj         linha do tempo por jogador (SIM_10E_JJ="bjj:1" por padrao) + causas das campanhas sem templo
  cresc      crescimento depois da vitoria sobre a PRENSA (use com SIM_10D_STINT grande ou com o mestre-sonda impossivel)
Alavancas: SIM_10E_MESTRE=1, SIM_10E_M (forca x PRENSA), SIM_10E_DIAS (8).
"""
import copy
import json
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase10d2_sim as d2  # noqa: E402

d1, f8, f5, b1, b9, P = d2.d1, d2.f8, d2.f5, d2.b1, d2.b9, d2.P
med, pct, mm, NOME = d2.med, d2.pct, d2.mm, d2.NOME
URSO_ID, CIB_ID = d2.URSO_ID, d2.CIB_ID
MESTRE_ID = "opp_sec_mestre_sonda"
ON_M = os.environ.get("SIM_10E_MESTRE", "0") == "1"
SEC = (URSO_ID, CIB_ID, MESTRE_ID)


def _mestre():
    m = float(os.environ.get("SIM_10E_M", "1.0"))
    o = copy.deepcopy(d2.CIB)
    o["id"] = MESTRE_ID
    o["strength"], o["agility"], o["endurance"] = (o["strength"] * m * 1.0000001, o["agility"] * m, o["endurance"] * m)
    o["prep_days"] = int(os.environ.get("SIM_10E_DIAS", "8"))
    o["passive"]["locks"] = {"top_control": {"td_base": 0.5, "td_cap": 0.5}, "thai_clinch": {"clinch_base": 0.5, "clinch_cap": 0.5}}
    return o


MESTRE = _mestre()
f8.PAS[(MESTRE["strength"], MESTRE["agility"], MESTRE["endurance"])] = MESTRE["passive"]

_init_d2 = f8._init8


def _init10e(quieto=True):
    _init_d2(quieto)
    R = f5.DADOS[0]
    R.opp = [o for o in R.opp if o["id"] != MESTRE_ID]
    if not ON_M:
        return
    R.opp = R.opp + [dict(MESTRE, location="gym", league="secret")]
    f5.CAL["prep"][MESTRE_ID] = int(MESTRE["prep_days"])


f8._init8 = _init10e

_INFO = []
_rodar_d2 = P.r2.Carreira2a.rodar


def _rodar10e(self):
    if getattr(self, "_r10e", False):
        return _rodar_d2(self)
    self._r10e = True
    n0 = len(self.lutas) if hasattr(self, "lutas") else 0
    r = _rodar_d2(self)
    ids = [o["id"] for o in self.R.opp]
    fim = self.fim or ("?", self.t)
    oid = fim[2] if len(fim) > 2 else None
    tp = getattr(self, "tp10", None)
    _INFO.append({
        "k": self.k, "fim": fim[0], "opp": oid, "idx": ids.index(oid) if oid in ids else None,
        "liga": next((o.get("league") or o.get("location") for o in self.R.opp if o["id"] == oid), None),
        "vit": self.vitorias, "n_opp": len(ids), "wchamp_idx": ids.index(b9.WCHAMP_ID) if b9.WCHAMP_ID in ids else None,
        "templo": tp is not None, "sem_din": bool(getattr(self, "tp10_sem", False)),
        "t0": tp["t0"] if tp else None, "t_fim": self.t,
        "sec": [{"opp": l["opp"], "win": bool(l["win"]), "p": l["p"], "dt": l["t"] - (tp["t0"] if tp else 0.0), "attr": list(l["attr"])}
                for l in self.lutas if l["opp"] in SEC],
        "am": tp["am"] if tp else [],
    })
    return r


P.r2.Carreira2a.rodar = _rodar10e


def seq(args):
    _INFO.clear()
    recs, camp = d2.seq(args)
    return recs, camp, list(_INFO)


def rodar_linha(arte, k, cps, n, K):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=d1._init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


OUT = os.environ.get("SIM_10E_OUT", os.path.join(os.environ.get("TEMP", "."), "fase10e_corridas"))


def sec_carreira():
    n = int(os.environ.get("SIM_N10D", "10"))
    K = int(os.environ.get("SIM_K10D", "18"))
    os.makedirs(OUT, exist_ok=True)
    for (a, k) in d1._combos():
        res = rodar_linha(a, k, 4, n, K)
        nome = os.path.join(OUT, "%s@%d.json" % (a, k))
        with open(nome, "w", encoding="utf-8") as fh:
            json.dump(res, fh)
        print("gravado %s" % nome, flush=True)


def carregar():
    out = {}
    for f in sorted(os.listdir(OUT)):
        if f.endswith(".json"):
            a, k = f[:-5].split("@")
            with open(os.path.join(OUT, f), encoding="utf-8") as fh:
                out[(a, int(k))] = json.load(fh)
    return out


def _por_jogador(info):
    """Resumo de 1 jogador: campanha da 1a chegada, e para cada degrau (urso, PRENSA, mestre) a campanha da 1a vitoria."""
    info = sorted(info, key=lambda x: x["k"])
    tk = [c["k"] for c in info if c["templo"]]
    j = {"k0": tk[0] if tk else None, "templos": tk, "info": info}
    for nome, oid in (("urso", URSO_ID), ("prensa", CIB_ID), ("mestre", MESTRE_ID)):
        kw = next((c["k"] for c in info if any(s["opp"] == oid and s["win"] for s in c["sec"])), None)
        j[nome] = kw
        j["idas_" + nome] = len([x for x in tk if x <= kw]) if kw else None
        j["cal_" + nome] = (kw - tk[0] + 1) if kw else None
    return j


def _fmt(v, tot, nunca):
    if not v:
        return "- (nunca %d)" % nunca
    return "%s; %s; %s (nunca %d)" % (_n(med(v)), _n(pct(v, 90)), _n(max(v)), nunca)


def _n(x):
    if x is None:
        return "-"
    return ("%.1f" % x).rstrip("0").rstrip(".").replace(".", ",")


def sec_ritmo():
    C = carregar()
    graus = ["urso", "prensa"] + (["mestre"] if any(any(s["opp"] == MESTRE_ID for c in inf for s in c["sec"])
                                                  for res in C.values() for _, _, inf in res) else [])
    print("\n## Ritmo por combinacao (%s). Idas = campanhas que chegam ao templo, contando a da vitoria. Campanhas = de calendario, "
          "da 1a chegada ate a da vitoria, as duas inclusas. Celula: mediana; p90; max (nunca = chegou ao templo e nao venceu nas 18)" % OUT)
    cab = "| combinacao | jogadores | nunca chegou ao templo | 1a chegada (med; min; max) |"
    for g in graus:
        cab += " %s: idas | %s: campanhas |" % (g, g)
    print(cab)
    print("|" + "---|" * (4 + 2 * len(graus)))
    for (a, k), res in sorted(C.items()):
        js = [_por_jogador(inf) for _, _, inf in res]
        chg = [j for j in js if j["k0"]]
        lin = "| %s | %d | %d | %s; %s; %s |" % (NOME[(a, k)], len(js), len(js) - len(chg), _n(med([j["k0"] for j in chg])),
                                                min([j["k0"] for j in chg] or ["-"]), max([j["k0"] for j in chg] or ["-"]))
        for g in graus:
            iv = [j["idas_" + g] for j in chg if j["idas_" + g]]
            cv = [j["cal_" + g] for j in chg if j["cal_" + g]]
            nn = len(chg) - len(iv)
            # nunca conta como 99 na mediana (pior caso), como na 10d2
            iv2 = iv + [99] * nn
            cv2 = cv + [99] * nn
            lin += " %s | %s |" % (_fmt(iv2, len(chg), nn), _fmt(cv2, len(chg), nn))
        print(lin.replace("99", "nunca"), flush=True)
    # lutas contra cada degrau
    print("\n## Lutas na liga secreta (todas as idas)")
    print("| combinacao | degrau | lutas | vitorias | previa na 1a luta (med) | passou (VERMELHO) |")
    print("|---|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        for g, oid in (("urso", URSO_ID), ("prensa", CIB_ID), ("mestre", MESTRE_ID)):
            lu = w = pas = 0
            p1 = []
            for _, _, inf in res:
                first = True
                for c in sorted(inf, key=lambda x: x["k"]):
                    for s in c["sec"]:
                        if s["opp"] == oid:
                            lu += 1
                            w += s["win"]
                            if first:
                                p1.append(s["p"])
                                first = False
                    if c["fim"] == "passou" and c["opp"] == oid:
                        pas += 1
            if lu or pas:
                print("| %s | %s | %d | %d | %s | %d |" % (NOME[(a, k)], g, lu, w, "%.0f%%" % (100 * med(p1)) if p1 else "-", pas))


def _marca(c):
    if c["templo"]:
        ws = [s["opp"] for s in c["sec"] if s["win"]]
        m = "T"
        m += "u" if URSO_ID in ws else ""
        m += "p" if CIB_ID in ws else ""
        m += "m" if MESTRE_ID in ws else ""
        if c["fim"] in ("derrota", "passou") and c["opp"] in SEC:
            m += "(%s %s)" % ("perdeu" if c["fim"] == "derrota" else "passou", {URSO_ID: "urso", CIB_ID: "prensa", MESTRE_ID: "mestre"}[c["opp"]])
        return m
    if c["sem_din"]:
        return "M$"            # venceu o campeao mundial, sem dinheiro para mudar
    if c["wchamp_idx"] is not None and c["idx"] is not None:
        falta = c["wchamp_idx"] - c["idx"]
        return "%s%s-%d" % ("d" if c["fim"] == "derrota" else ("p" if c["fim"] == "passou" else c["fim"][:1]), (c["liga"] or "?")[:3], falta)
    return c["fim"]


def sec_jj():
    C = carregar()
    alvo = [tuple((x.split(":")[0], int(x.split(":")[1]))) for x in os.environ.get("SIM_10E_JJ", "bjj:1").split(",")]
    print("\nLegenda: T = chegou ao templo (u urso vencido, p PRENSA vencida); M$ = venceu o campeao mundial sem dinheiro para mudar; "
          "dXXX-n = derrota na liga XXX a n lutas do campeao mundial; pXXX-n = passou o posto (VERMELHO) nessa liga")
    for key in alvo:
        res = C.get(key)
        if not res:
            continue
        print("\n## %s: linha do tempo por jogador" % NOME[key])
        for i, (_, _, inf) in enumerate(res):
            inf = sorted(inf, key=lambda x: x["k"])
            print("- jogador %d: %s" % (i, " ".join("%d:%s" % (c["k"], _marca(c)) for c in inf)))
    # causas das campanhas sem templo depois da 1a chegada, todas as combinacoes
    print("\n## Campanhas sem templo depois da 1a chegada (todas as combinacoes)")
    print("| combinacao | campanhas depois da 1a chegada | sem templo | derrota (liga: n) | passou (liga: n) | sem dinheiro | lutas que faltavam ate o campeao (med) |")
    print("|---|---|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        tot = sem = sd = 0
        der, pas, falta = {}, {}, []
        for _, _, inf in res:
            j = _por_jogador(inf)
            if not j["k0"]:
                continue
            for c in j["info"]:
                if c["k"] <= j["k0"]:
                    continue
                tot += 1
                if c["templo"]:
                    continue
                sem += 1
                if c["sem_din"]:
                    sd += 1
                    continue
                d = der if c["fim"] == "derrota" else pas
                d[c["liga"]] = d.get(c["liga"], 0) + 1
                if c["wchamp_idx"] is not None and c["idx"] is not None:
                    falta.append(c["wchamp_idx"] - c["idx"])
        print("| %s | %d | %d (%.0f%%) | %s | %s | %d | %s |" % (NOME[(a, k)], tot, sem, 100 * sem / tot if tot else 0,
              ", ".join("%s: %d" % x for x in sorted(der.items(), key=lambda x: str(x[0]))) or "-",
              ", ".join("%s: %d" % x for x in sorted(pas.items(), key=lambda x: str(x[0]))) or "-", sd,
              _n(med(falta)) if falta else "-"))
    # quem perde para quem (derrotas fora do templo depois da 1a chegada), por adversario
    print("\n## Adversarios que barram a volta ao templo (derrota/passou depois da 1a chegada)")
    for (a, k), res in sorted(C.items()):
        cnt = {}
        for _, _, inf in res:
            j = _por_jogador(inf)
            if not j["k0"]:
                continue
            for c in j["info"]:
                if c["k"] > j["k0"] and not c["templo"] and not c["sem_din"]:
                    cnt["%s %s" % (c["fim"], c["opp"])] = cnt.get("%s %s" % (c["fim"], c["opp"]), 0) + 1
        print("- %s: %s" % (NOME[(a, k)], ", ".join("%s x%d" % x for x in sorted(cnt.items(), key=lambda x: -x[1])) or "-"))


def sec_cresc():
    """Na campanha da 1a vitoria sobre a PRENSA: a que minuto do templo ela cai, e o crescimento do vetor (F+A+R) depois dela."""
    C = carregar()
    print("\n## Depois da 1a vitoria sobre a PRENSA (mesma ida): minuto da vitoria e vetor x (soma F+A+R) relativo ao da vitoria")
    print("| combinacao | min no templo na vitoria (med; max) | +2 min | +3 min | +4 min | +5 min | +6 min | amostras +6 |")
    print("|---|---|---|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        tw, gr = [], {x: [] for x in (2, 3, 4, 5, 6)}
        for _, _, inf in res:
            for c in sorted(inf, key=lambda x: x["k"]):
                w = next((s for s in c["sec"] if s["opp"] == CIB_ID and s["win"]), None)
                if not w:
                    continue
                tw.append(w["dt"] / 60)
                s0 = sum(w["attr"])
                for x in gr:
                    am = [q for q in c["am"] if q[0] >= w["dt"] + 60 * x - 1e-6]
                    if am:
                        gr[x].append(sum(am[0][1:4]) / s0)
                break
        print("| %s | %s; %s | %s | %d |" % (NOME[(a, k)], _n(med(tw)), _n(max(tw)),
              " | ".join("x%s" % _n(med(gr[x])) if gr[x] else "-" for x in gr), len(gr[6])))
    print("\n## Ida seguinte a 1a vitoria sobre a PRENSA (escada zerada): minuto em que vence urso e PRENSA de novo")
    print("| combinacao | idas medidas | urso (min, med; max) | PRENSA (min, med; max) | vetor na PRENSA / vetor da 1a vitoria (med) |")
    print("|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        tu, tc, rv, n = [], [], [], 0
        for _, _, inf in res:
            st = [c for c in sorted(inf, key=lambda x: x["k"]) if c["templo"]]
            i0 = next((i for i, c in enumerate(st) if any(s["opp"] == CIB_ID and s["win"] for s in c["sec"])), None)
            if i0 is None or i0 + 1 >= len(st):
                continue
            w0 = next(s for s in st[i0]["sec"] if s["opp"] == CIB_ID and s["win"])
            c = st[i0 + 1]
            n += 1
            u = next((s for s in c["sec"] if s["opp"] == URSO_ID and s["win"]), None)
            p = next((s for s in c["sec"] if s["opp"] == CIB_ID and s["win"]), None)
            if u:
                tu.append(u["dt"] / 60)
            if p:
                tc.append(p["dt"] / 60)
                rv.append(sum(p["attr"]) / sum(w0["attr"]))
        print("| %s | %d | %s; %s | %s; %s | x%s |" % (NOME[(a, k)], n, _n(med(tu)) if tu else "-", _n(max(tu)) if tu else "-",
              _n(med(tc)) if tc else "-", _n(max(tc)) if tc else "-", _n(med(rv)) if rv else "-"))


def sec_projecao():
    """Se o topo (mestre, ou mestre + dono) exigir j idas UTEIS a mais depois da 1a vitoria sobre a PRENSA (ida util = ida em que a
    PRENSA cai de novo, porque a escada zera), em que ida e em que campanha de calendario o topo cai? Supoe que o degrau novo cai na
    1a tentativa de cada ida util (cenario otimista: mede so o custo de chegar la)."""
    C = carregar()
    print("\n## Projecao: topo j idas uteis depois da 1a PRENSA (ida util = templo com PRENSA vencida). Celula: idas; campanhas "
          "(1a chegada ate o topo, inclusas) -> mediana; p90; nunca nas 18")
    print("| combinacao | j = 0 (mesma ida da 1a PRENSA) | j = 1 | j = 2 | campanhas entre 2 idas uteis seguidas (med; max) |")
    print("|---|---|---|---|---|")
    for (a, k), res in sorted(C.items()):
        cels, gaps = [], []
        for j in (0, 1, 2):
            iv, cv, nn = [], [], 0
            for _, _, inf in res:
                jj = _por_jogador(inf)
                if not jj["k0"]:
                    continue
                uteis = [c["k"] for c in jj["info"] if c["templo"] and any(s["opp"] == CIB_ID and s["win"] for s in c["sec"])]
                if j == 0:
                    gaps += [b - a_ for a_, b in zip(uteis, uteis[1:])]
                if len(uteis) <= j:
                    nn += 1
                    iv.append(99)
                    cv.append(99)
                    continue
                kt = uteis[j]
                iv.append(len([x for x in jj["templos"] if x <= kt]))
                cv.append(kt - jj["k0"] + 1)
            cels.append("%s; %s; %d" % (_n(med(iv)), _n(pct(iv, 90)), nn) + " / " + "%s; %s" % (_n(med(cv)), _n(pct(cv, 90))))
        print(("| %s | %s | %s | %s | %s; %s |" % (NOME[(a, k)], *cels, _n(med(gaps)) if gaps else "-", _n(max(gaps)) if gaps else "-"))
              .replace("99", "nunca"))


def main():
    for s in sys.argv[1:] or ["ritmo"]:
        {"carreira": sec_carreira, "ritmo": sec_ritmo, "jj": sec_jj, "cresc": sec_cresc, "projecao": sec_projecao}[s]()


if __name__ == "__main__":
    main()
