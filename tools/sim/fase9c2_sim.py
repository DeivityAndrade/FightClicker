"""Simulacao da Fase 9c2 (Regiao TEMPLO e 'comecar mais a frente', em degraus).

Design: docs/fases/fase9c2-design.md. Valores: data/temple.json -> start_ahead e skill_tree. Roda em cima do fase9c1_sim.py (robo da 9c1:
P1d + liga nacional + complexo + ELITE + LINHAGEM + plano B + liga mundial + estadia de 15 min no templo); so ACRESCENTA:
  1. regiao TEMPLO (trava 'temple' = a linhagem ja mudou para o templo) e os degraus na arvore (trava do local seguinte + o degrau anterior);
     o robo POUPA para o degrau que ja aparece e o compra assim que cabe (SIM_DEG_POUPA, SIM_DEG_PRIO); o resto, o mais barato que cabe;
  2. efeito start_location (vale o MAIOR degrau comprado): a campanha comeca no local, mudanca paga, aparelhos basicos montados no nivel
     'apparatus_level', aparelho da arte montado ('art_apparatus') e 'attr_share' dos atributos que o ultimo discipulo tinha ao vencer o
     'anchor_opponent' (sem registro: os atributos do proprio adversario). As lutas nao mudam;
  3. registro da ancora: a cada vitoria sobre o adversario ancora (James / Soberano), guarda os atributos (por linhagem).
SIM_9C2_DEG=0 = sem os degraus (so a regiao TEMPLO); SIM_9C2_TPL=0 = sem a regiao TEMPLO.

Rodar:  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase9c2_sim.py [secao ...]
Secoes:
  rodar      SIM_9C2_LADO=com|sem: roda as linhas (SIM_9C_LINHAS "boxing:2,..." ou as 6) e grava em SIM_9C2_OUT/<lado>
  legado     com as corridas 'com': quando cada degrau abre e e comprado, custo / Legado por campanha no momento, campanhas que a
             LINHAGEM + ELITE + TEMPLO + degraus dao destino ao Legado depois do 1o cinturao mundial
  ganho      'com' x 'sem': tempo ate o cinturao do Vale (James), o nacional (Soberano) e o mundial (Bento) por degrau de inicio
  vigia      'com' x 'sem': campanhas do 1o nacional ao 1o mundial (med; p75) e tempo total ate o 1o mundial
  par        ganho limpo: o mesmo jogador na mesma campanha sem degrau ('sem') e com o degrau N forcado (lado 'forcaN': SIM_FORCE_LV=N,
             SIM_9C2_DEG=0; o degrau entra na 2a campanha em que estaria aberto). SIM_PAR="1:forca1,2:forca2" escolhe as pastas
  teto       o teto da 9c1 com a arvore cheia (regiao TEMPLO + degraus: a 'base' e as variantes comecam no ultimo degrau)
  exportar   tests/data/fase9c2_casos.json
Alavancas: SIM_DEG_CUSTO="c1,c2,c3", SIM_DEG_SHARE="s1,s2,s3", SIM_TPL_CUSTO="c_gate,c_steps,c_bell"; as do fase9c1_sim.
"""
import json
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase9c1_sim as c1  # noqa: E402  (9c1 + 9b + 9a + 8b2 + 8b1 + pilha do P1d)

b9, a9, b2, b1, f8, f5, f4, f2 = c1.b9, c1.a9, c1.b2, c1.b1, c1.f8, c1.f5, c1.f4, c1.f2
P = c1.P
med, pct, mm = f4.mediana, f4.pct, f4.mm
RAIZ = f2.RAIZ
APAR_B = ("punching_bag", "treadmill", "jump_rope")


# =================================================================== dados
def carregar():
    p = os.path.join(RAIZ, "data", "temple.json")
    with open(p, encoding="utf-8") as fh:
        T = json.load(fh)
    if "skill_tree" not in T or "start_ahead" not in T:
        return None, None
    nos = T["skill_tree"]["nodes"]
    degs = [n for n in nos if n["effect"]["type"] == "start_location"]
    tpls = [n for n in nos if n["effect"]["type"] != "start_location"]
    if os.environ.get("SIM_DEG_CUSTO"):
        for n, c in zip(sorted(degs, key=lambda x: x["effect"]["value"]), os.environ["SIM_DEG_CUSTO"].split(",")):
            n["cost"] = float(c)
    if os.environ.get("SIM_TPL_CUSTO"):
        for n, c in zip(tpls, os.environ["SIM_TPL_CUSTO"].split(",")):
            n["cost"] = float(c)
    sa = T["start_ahead"]
    if os.environ.get("SIM_DEG_SHARE"):
        for L, s in zip(sa["locations"], os.environ["SIM_DEG_SHARE"].split(",")):
            L["attr_share"] = float(s)
    if os.environ.get("SIM_9C2_DEG", "1") != "1":
        nos = [n for n in nos if n["effect"]["type"] != "start_location"]
    if os.environ.get("SIM_9C2_TPL", "1") != "1":
        nos = [n for n in nos if n["region"] != "temple" or n["effect"]["type"] == "start_location"]
        for n in nos:
            if n["id"] == "tpl_start_elite":
                n["lock"] = "temple"
    return nos, sa


NOS, SA = carregar()
NOS_IDS = {n["id"] for n in NOS} if NOS else set()
DEG_IDS = {n["id"] for n in NOS if n["effect"]["type"] == "start_location"} if NOS else set()
LOCS = {L["level"]: L for L in SA["locations"]} if SA else {}
ANCORA = {L["anchor_opponent"]: L["location"] for L in SA["locations"]} if SA else {}
ON = NOS is not None
FORCE = int(os.environ.get("SIM_FORCE_LV", "0"))

_S = {}


def _zerar():
    _S.clear()
    _S.update({"temple": False, "anc": {}, "camp": [], "compras": []})


_zerar()
_zerar_ant = b2.f82._zerar_linhagem


def _zerar_linhagem():
    _zerar_ant()
    _zerar()


b2.f82._zerar_linhagem = _zerar_linhagem

# =================================================================== arvore
_trava_ant = f5.trava_ok
_mapa_ant = f5.mapa_de
_comprar_ant = f5.comprar_mapa
_bonus_ant = f5.bonus54


def _trava(n, flags):
    if n.get("lock") == "temple":
        return ON and _S["temple"]
    return _trava_ant(n, flags)


def _mapa(tree):
    m = _mapa_ant(tree)
    if m is None or not ON:
        return m
    for n in NOS:
        n2 = dict(n)
        n2["neighbors"] = [v for v in n["neighbors"] if v in m or v in NOS_IDS]
        m[n["id"]] = n2
    return m


PRIO = os.environ.get("SIM_DEG_PRIO", "1") == "1"
POUPA = os.environ.get("SIM_DEG_POUPA", "1") == "1"   # quem quer o degrau poupa o Legado para ele


def _comprar(mapa, comprados, legado, flags, artes_robo):
    """SIM_DEG_PRIO=1: o jogador que quer comecar mais a frente compra o degrau visivel assim que cabe; depois o robo de sempre."""
    antes = set(comprados)
    if PRIO and ON:
        comprados = set(comprados)
        while True:
            vis = [mapa[i] for i in f5.visiveis(mapa, comprados, flags) if i in DEG_IDS and mapa[i]["cost"] <= legado]
            if not vis:
                break
            n = min(vis, key=lambda x: x["cost"])
            comprados.add(n["id"])
            legado -= n["cost"]
        if POUPA and any(i in DEG_IDS for i in f5.visiveis(mapa, comprados, flags)):
            _S["compras"].append((sorted(i for i in set(comprados) - antes if i in NOS_IDS), legado))
            return comprados, legado      # poupa para o degrau que ja aparece (nao gasta em outro no)
    c, l = _comprar_ant(mapa, comprados, legado, flags, artes_robo)
    _S["compras"].append((sorted(i for i in set(c) - antes if i in NOS_IDS), l))
    return c, l


def _bonus(mapa, comprados, arte):
    b = _bonus_ant(mapa, {i for i in comprados if i not in DEG_IDS}, arte)
    lv = 0      # cada degrau comprado adianta UM local (soma), limitado por max_level
    for i in comprados:
        if i in DEG_IDS and i in mapa:
            lv += int(mapa[i]["effect"]["value"])
    b["start_location"] = min(lv, int(SA["max_level"])) if SA else 0
    return b


f5.trava_ok = _trava
f5.mapa_de = _mapa
f5.comprar_mapa = _comprar
f5.bonus54 = _bonus


# =================================================================== comeco mais a frente
def _ancora(lv):
    L = LOCS[lv]
    a = _S["anc"].get(L["location"])
    if a is None:
        o = next(x for x in f5.DADOS[0].opp if x["id"] == L["anchor_opponent"])
        a = (o["strength"], o["agility"], o["endurance"])
    return [float(L["attr_share"]) * x for x in a]


def aplicar_inicio(self, lv):
    """O que a campanha ganha ao comecar no degrau lv (1 academia, 2 centro, 3 complexo)."""
    L = LOCS[lv]
    carry = _ancora(lv)
    for i in range(3):
        self.attr[i] += carry[i]
    for ap in APAR_B:
        if ap not in self.owned:
            self.owned.add(ap)
            self.t_ap[ap] = 0.0
        self.nivel[ap] = max(self.nivel[ap], min(int(L["apparatus_level"]), len(self.ups[ap])))
    if L.get("art_apparatus") and self.sig and self.sig not in self.owned:
        self.owned.add(self.sig)
        self.t_ap[self.sig] = 0.0
    # academia
    self.mudou = True
    self.t_move = 0.0
    self.eventos.append((0.0, "MUDA academia"))
    if self.arte is None and self.arte_chegada:
        self.definir_arte(self.arte_chegada)
    self.loc = self.P["move"]["training_mult"] * (1.0 + self.b.get("gym_training_bonus", 0.0))
    if lv >= 2 and b2.f82.C is not None:
        din = self.dinheiro
        self.dinheiro += float(b2.f82.LOC["move"]["cost"])
        b1._mudar_centro(self)
        self.dinheiro = din
    if lv >= 3:
        din = self.dinheiro
        self.dinheiro += float(b2.LOC["move"]["cost"])
        b9._mudar_complexo(self)
        self.dinheiro = din
    return carry


_tl_ant = P.r2.Carreira2a.talvez_lutar


def _talvez(self):
    v0 = self.vitorias
    _tl_ant(self)
    for i in range(v0, self.vitorias):
        oid = self.R.opp[i]["id"]
        if oid in ANCORA:
            _S["anc"][ANCORA[oid]] = tuple(self.attr)


P.r2.Carreira2a.talvez_lutar = _talvez
_rodar_ant = P.r2.Carreira2a.rodar


def _rodar(self):
    if getattr(self, "_r9c2", False):
        return _rodar_ant(self)
    self._r9c2 = True
    lv = int(self.b.get("start_location", 0)) if ON else 0
    forc = False
    if FORCE:      # par: a mesma linhagem do lado 'sem', com o degrau FORCE so na 2a campanha em que ele estaria aberto
        aberto = {1: b2.f82._ST.get("centro"), 2: b2._SE.get("elite"), 3: _S["temple"]}[FORCE]
        if aberto and "open_k" not in _S:
            _S["open_k"] = self.k
        trig = _S.get("open_k", 10 ** 6) + 1
        if self.k == trig:
            lv, forc = FORCE, True
        elif self.k > trig:
            self.t_max = self.t          # o resto da linhagem nao interessa: acaba na hora
    carry = aplicar_inicio(self, lv) if lv > 0 else None
    r = _rodar_ant(self)
    if getattr(self, "tp9c_t0", None) is not None:
        _S["temple"] = True
    morto = max(getattr(self, x, 0.0) or 0.0 for x in ("morto_pre", "morto_max", "morto", "morto_antes8", "morto_antes9b"))
    _S["camp"].append({"k": self.k, "lv": lv, "carry": sum(carry) if carry else 0.0, "morto": morto, "forc": forc})
    return r


P.r2.Carreira2a.rodar = _rodar


# =================================================================== um jogador / linhas
def seq(args):
    _zerar()
    recs, cs, lc, tl, est = c1.seq(args)
    return recs, cs, lc, tl, est, list(_S["camp"]), list(_S["compras"])


def _init_w(arte, k, on):
    b1._init_w(arte, k, on)


def rodar_linha(arte, k, cps, n, K):
    os.environ["SIM_9A_B"] = ""
    os.environ["SIM_STAY8"] = "0"
    tarefas = [b1._tarefa(cps, s, K, arte) for s in range(n)]
    with Pool(f8._proc(), initializer=_init_w, initargs=(arte, k, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


OUT = os.environ.get("SIM_9C2_OUT", os.path.join(os.environ.get("TEMP", "."), "fase9c2_corridas"))
VIT = ("opp_tank", "opp_gym_2", "opp_james", "opp_nac_champ", "opp_mun_champ")


def sec_rodar(n, K):
    lado = os.environ.get("SIM_9C2_LADO", "com")
    pasta = os.path.join(OUT, lado)
    os.makedirs(pasta, exist_ok=True)
    for (a, k) in c1._linhas():
        for cps in b1._cps_l():
            res = rodar_linha(a, k, cps, n, K)
            dump = []
            for recs, cs, lc, tl, est, camp, compras in res:
                lv = {c["k"]: (c["lv"], c["carry"], c["morto"]) for c in camp}
                fk = [c["k"] for c in camp if c.get("forc")]
                dump.append({"recs": [{"k": r["k"], "fim": r["fim"], "legado": r.get("legado", 0), "t": r["t"],
                                       "vit": {o: r["vit_t"][o] for o in VIT if o in r["vit_t"]}, "lv": lv.get(r["k"], (0, 0, 0))[0],
                                       "carry": lv.get(r["k"], (0, 0, 0))[1], "morto": lv.get(r["k"], (0, 0, 0))[2]} for r in recs],
                             "wb": [c["k"] for c in tl if c["wb"]], "nb": [c["k"] for c in cs if c["nb"]],
                             "compras": compras, "forc_k": fk[0] if fk else None})
            nome = os.path.join(pasta, "%s@%d@%d.json" % (a, k, cps))
            with open(nome, "w", encoding="utf-8") as fh:
                json.dump(dump, fh)
            print("gravado %s" % nome, flush=True)


def carregar_corridas(lado):
    pasta = os.path.join(OUT, lado)
    out = {}
    if not os.path.isdir(pasta):
        return out
    for f in sorted(os.listdir(pasta)):
        if f.endswith(".json"):
            a, k, cps = f[:-5].split("@")
            with open(os.path.join(pasta, f), encoding="utf-8") as fh:
                out[(a, int(k), int(cps))] = json.load(fh)
    return out


def _nome(a, k):
    return "%s %s" % (f8.NOME[a], f8.NOME_P[(a, k)])


# =================================================================== medidas
def _k_compra(pl, nid):
    """Campanha em que o no foi comprado (as compras sao registradas uma por chamada; a da campanha k e a k-esima chamada de fim)."""
    for i, (ids, _) in enumerate(pl["compras"]):
        if nid in ids:
            return i + 1
    return None


def sec_legado():
    C = carregar_corridas("com")
    degs = [n for n in NOS if n["id"] in DEG_IDS]      # na ordem do arquivo: degrau 1, 2
    tpl = [n["id"] for n in NOS if n["region"] == "temple"]
    print("\n## Legado: degraus e regiao TEMPLO (corridas 'com'). Custos: %s; TEMPLO %s" % (
        ", ".join("%s %d" % (n["id"], n["cost"]) for n in degs), ", ".join("%s %d" % (n["id"], n["cost"]) for n in NOS if n["region"] == "temple")))
    print("| combinacao | cps | degrau | abre (camp med) | comprado (camp med; p90; nunca) | campanhas da abertura a compra (med) | "
          "Legado/campanha nas 3 depois de abrir (media) | custo / Legado por campanha |")
    print("|---|---|---|---|---|---|---|---|")
    GL = []
    for (a, k, cps), res in sorted(C.items()):
        for n in degs:
            lv = degs.index(n) + 1
            ab, cp, dd, lg, nunca = [], [], [], [], 0
            for pl in res:
                rk = {r["k"]: r for r in pl["recs"]}
                if lv == 1:
                    abre = next((r["k"] for r in pl["recs"] if "opp_james" in r["vit"]), None)
                elif lv == 2:
                    abre = pl["nb"][0] if pl["nb"] else None
                else:
                    abre = pl["wb"][0] if pl["wb"] else None
                if abre is None:
                    continue
                ab.append(abre)
                lg += [rk[x]["legado"] for x in range(abre + 1, abre + 4) if x in rk]
                kc = _k_compra(pl, n["id"])
                if kc is None:
                    nunca += 1
                else:
                    cp.append(kc)
                    dd.append(kc - abre)
            if not ab:
                continue
            ml = sum(lg) / len(lg) if lg else 0
            print("| %s | %d/s | %d | %s | %s; %s; %d | %s | %.0f | %.1f |" % (
                _nome(a, k), cps, lv, f4.fmtk(med(ab)), f4.fmtk(med(cp)) if cp else "-", f4.fmtk(pct(cp, .9)) if cp else "-", nunca,
                f4.fmtk(med(dd)) if dd else "-", ml, n["cost"] / ml if ml else 0))
    print("\n| combinacao | cps | 1o mundial (camp med) | TEMPLO + degraus fecham (camp depois do 1o mundial: med; p25-p75; nunca) | "
          "Legado que sobra no fim (med) | Legado/campanha depois do 1o mundial (med; media) |")
    print("|---|---|---|---|---|---|")
    for (a, k, cps), res in sorted(C.items()):
        w, fe, nunca, sobra, lgw = [], [], 0, [], []
        for pl in res:
            if not pl["wb"]:
                continue
            kw = pl["wb"][0]
            w.append(kw)
            ult = None
            todos = set()
            for i, (ids, l) in enumerate(pl["compras"]):
                todos |= set(ids)
                if NOS_IDS <= todos and ult is None:
                    ult = i + 1
            if ult is None:
                nunca += 1
            else:
                fe.append(ult - kw)
            sobra.append(pl["compras"][-1][1] if pl["compras"] else 0)
            lgw += [r["legado"] for r in pl["recs"] if r["k"] > kw]
        if not w:
            continue
        GL += fe
        print("| %s | %d/s | %s | %s; %s-%s; %d | %.0f | %.0f; %.0f |" % (
            _nome(a, k), cps, f4.fmtk(med(w)), f4.fmtk(med(fe)) if fe else "-", f4.fmtk(pct(fe, .25)) if fe else "-",
            f4.fmtk(pct(fe, .75)) if fe else "-", nunca, med(sobra), med(lgw) if lgw else 0, sum(lgw) / len(lgw) if lgw else 0))
    if GL:
        print("- TODAS: TEMPLO + degraus fecham %s campanhas depois do 1o mundial (mediana; p25 %s, p75 %s)" % (
            f4.fmtk(med(GL)), f4.fmtk(pct(GL, .25)), f4.fmtk(pct(GL, .75))))


def sec_ganho():
    com, sem = carregar_corridas("com"), carregar_corridas("sem")
    print("\n## Ganho do degrau: tempo de campanha ate cada vitoria (mediana), campanhas 'com' que comecaram no degrau x campanhas 'sem' das "
          "mesmas linhas a partir da mesma campanha (k >= 1a campanha com o degrau)")
    print("| combinacao | cps | degrau | campanhas | ate o Muralha: com / sem | Kid | James (Vale): com / sem (razao) | Soberano: com / sem (razao) | "
          "Bento: com / sem (razao) | atributos levados (med) | tempo morto da campanha (p90; max): com / sem |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    R = {1: [], 2: [], 3: []}
    M = {"com": [], "sem": []}
    for chave in sorted(com):
        if chave not in sem:
            continue
        a, k, cps = chave
        for lv in (1, 2, 3):
            kmin = [min((r["k"] for r in pl["recs"] if r["lv"] == lv), default=None) for pl in com[chave]]
            cs = [r for pl in com[chave] for r in pl["recs"] if r["lv"] == lv]
            if not cs:
                continue
            ss = []
            for pl, km in zip(sem[chave], kmin):
                if km is not None:
                    ss += [r for r in pl["recs"] if r["k"] >= km]

            def t(lst, o):
                v = [r["vit"][o] for r in lst if o in r["vit"]]
                return med(v) if v else None

            def cel(o):
                x, y = t(cs, o), t(ss, o)
                if x is None or y is None:
                    return "-"
                return "%s / %s (%.0f%%)" % (mm(x), mm(y), 100 * x / y)
            for o, idx in (("opp_james", 1), ("opp_nac_champ", 2), ("opp_mun_champ", 3)):
                x, y = t(cs, o), t(ss, o)
                if x and y and idx == lv:
                    R[lv].append(x / y)
            mc, ms = [r.get("morto", 0) for r in cs], [r.get("morto", 0) for r in ss] or [0]
            M["com"] += mc
            M["sem"] += ms
            print("| %s | %d/s | %d | %d | %s / %s | %s | %s | %s | %s | %.3g | %s; %s / %s; %s |" % (
                _nome(a, k), cps, lv, len(cs), mm(t(cs, "opp_tank") or 0), mm(t(ss, "opp_tank") or 0), cel("opp_gym_2"), cel("opp_james"),
                cel("opp_nac_champ"), cel("opp_mun_champ"), med([r["carry"] for r in cs]), mm(pct(mc, .9)), mm(max(mc)), mm(pct(ms, .9)),
                mm(max(ms))), flush=True)
    if M["com"]:
        print("- tempo morto (todas as campanhas com degrau): p90 %s, max %s; 'sem' nas mesmas campanhas: p90 %s, max %s" % (
            mm(pct(M["com"], .9)), mm(max(M["com"])), mm(pct(M["sem"], .9)), mm(max(M["sem"]))))
    for lv in (1, 2, 3):
        if R[lv]:
            print("- degrau %d: razao (com / sem) no cinturao do proprio degrau (1 Vale, 2 nacional, 3 mundial): med %.0f%%, faixa %.0f-%.0f%%" % (
                lv, 100 * med(R[lv]), 100 * min(R[lv]), 100 * max(R[lv])))


def sec_vigia():
    com, sem = carregar_corridas("com"), carregar_corridas("sem")
    print("\n## Vigia: campanhas do 1o nacional ao 1o mundial e tempo de jogo ate o 1o mundial")
    print("| combinacao | cps | lado | jogadores | 1o nacional (med) | 1o mundial depois do nacional (med; p75; nunca) | tempo ate o 1o mundial (med, min) |")
    print("|---|---|---|---|---|---|---|")
    for chave in sorted(com):
        for lado, C in (("sem", sem), ("com", com)):
            if chave not in C:
                continue
            a, k, cps = chave
            nb, dw, nunca, tt = [], [], 0, []
            for pl in C[chave]:
                if not pl["nb"]:
                    continue
                nb.append(pl["nb"][0])
                if not pl["wb"]:
                    nunca += 1
                    dw.append(99)
                    continue
                dw.append(pl["wb"][0] - pl["nb"][0])
                kw = pl["wb"][0]
                tt.append((sum(r["t"] for r in pl["recs"] if r["k"] < kw) + next(r["vit"]["opp_mun_champ"] for r in pl["recs"]
                                                                                     if r["k"] == kw)) / 60.0)
            print("| %s | %d/s | %s | %d | %s | %s; %s; %d | %.0f |" % (
                _nome(a, k), cps, lado, len(C[chave]), f4.fmtk(med(nb)) if nb else "-", f4.fmtk(med(dw)) if dw else "-",
                f4.fmtk(pct(dw, .75)) if dw else "-", nunca, med(tt) if tt else 0))


def sec_par():
    """Medida limpa do ganho: o mesmo jogador (mesma semente, mesma arvore) na mesma campanha, sem degrau ('sem') e com o degrau N
    (corridas 'forcaN', SIM_FORCE_LV=N com SIM_9C2_DEG=0), na 2a campanha em que o degrau estaria aberto."""
    sem = carregar_corridas("sem")
    print("\n## Ganho do degrau, par limpo (mesma campanha, mesmo jogador): tempo ate a vitoria, mediana com / sem (razao das medianas; "
          "mediana das razoes por par)")
    print("| combinacao | cps | degrau | pares | campanha (med) | James (Vale) | Soberano (nacional) | Bento (mundial) | venceu o cinturao do degrau: com / sem | "
          "tempo morto p90; max: com / sem |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    G = {}
    mapa_l = dict((int(x.split(":")[0]), x.split(":")[1]) for x in os.environ.get("SIM_PAR", "1:forca1,2:forca2,3:forca3").split(","))
    for lv in sorted(mapa_l):
        F = carregar_corridas(mapa_l[lv])
        for chave in sorted(F):
            if chave not in sem:
                continue
            a, k, cps = chave
            pares = []
            for pf, ps in zip(F[chave], sem[chave]):
                if pf.get("forc_k") is None:
                    continue
                rf = next(r for r in pf["recs"] if r["k"] == pf["forc_k"])
                rs = next((r for r in ps["recs"] if r["k"] == pf["forc_k"]), None)
                if rs is not None:
                    pares.append((rf, rs))
            if not pares:
                continue

            def cel(o):
                x = [f["vit"][o] for f, s_ in pares if o in f["vit"]]
                y = [s_["vit"][o] for f, s_ in pares if o in s_["vit"]]
                rz = [f["vit"][o] / s_["vit"][o] for f, s_ in pares if o in f["vit"] and o in s_["vit"]]
                if not x or not y:
                    return "-", None
                return "%s / %s (%.0f%%; %.0f%%)" % (mm(med(x)), mm(med(y)), 100 * med(x) / med(y), 100 * med(rz) if rz else 0), med(x) / med(y)
            o_lv = {1: "opp_james", 2: "opp_nac_champ", 3: "opp_mun_champ"}[lv]
            cs = [cel(o) for o in ("opp_james", "opp_nac_champ", "opp_mun_champ")]
            r_lv = cs[lv - 1][1]
            if r_lv:
                G.setdefault(lv, []).append(r_lv)
            mf, ms = [f.get("morto", 0) for f, _ in pares], [s_.get("morto", 0) for _, s_ in pares]
            G.setdefault("m", []).extend(mf)
            print("| %s | %d/s | %d | %d | %s | %s | %s | %s | %d / %d | %s; %s / %s; %s |" % (
                _nome(a, k), cps, lv, len(pares), f4.fmtk(med([f["k"] for f, _ in pares])), cs[0][0], cs[1][0], cs[2][0],
                sum(1 for f, _ in pares if o_lv in f["vit"]), sum(1 for _, s_ in pares if o_lv in s_["vit"]),
                mm(pct(mf, .9)), mm(max(mf)), mm(pct(ms, .9)), mm(max(ms))), flush=True)
    for lv in (1, 2, 3):
        if G.get(lv):
            print("- degrau %d: com / sem no cinturao do degrau (razao das medianas): %.0f%%-%.0f%% (med %.0f%%)" % (
                lv, 100 * min(G[lv]), 100 * max(G[lv]), 100 * med(G[lv])))
    if G.get("m"):
        print("- tempo morto das campanhas com degrau: p90 %s, max %s" % (mm(pct(G["m"], .9)), mm(max(G["m"]))))


def sec_teto():
    c1.sec_teto()


def sec_exportar():
    casos = {
        "_doc": "Fase 9c2 (docs/fases/fase9c2-design.md). Gerado por tools/sim/fase9c2_sim.py exportar a partir de data/temple.json.",
        "nodes": [{"id": n["id"], "region": n["region"], "lock": n["lock"], "cost": n["cost"], "effect": n["effect"]} for n in NOS],
        "start_ahead": SA,
        "exemplos_inicio": [],
        "nivel_por_compra": [{"comprados": c, "start_level": min(len(c), int(SA["max_level"]))}
                             for c in ([], ["ctr_start_gym"], ["elt_start_center"], ["ctr_start_gym", "elt_start_center"])],
    }
    opp = {o["id"]: o for o in f5.DADOS[0].opp}
    for L in SA["locations"]:
        o = opp[L["anchor_opponent"]]
        reg = [1.2e8, 0.8e8, 2.5e8] if L["level"] == 1 else [4.0e9, 3.0e9, 1.2e10]
        casos["exemplos_inicio"].append({
            "level": L["level"], "location": L["location"],
            "sem_registro": {"attrs": [L["attr_share"] * o[x] for x in ("strength", "agility", "endurance")]},
            "com_registro": {"start_attrs": reg, "attrs": [L["attr_share"] * x for x in reg]},
            "apparatus_level": L["apparatus_level"], "art_apparatus": L["art_apparatus"]})
    p = os.path.join(RAIZ, "tests", "data", "fase9c2_casos.json")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s" % p)


def main():
    secs = sys.argv[1:] or ["legado"]
    f8._init8(quieto=True)
    os.environ["SIM_STAY8"] = "0"
    n, K = int(os.environ.get("SIM_N9", "6")), int(os.environ.get("SIM_K9", "20"))
    print("9c2 %s; degraus %s; TEMPLO %s" % ("LIGADA" if ON else "SEM dados", os.environ.get("SIM_9C2_DEG", "1"),
                                           os.environ.get("SIM_9C2_TPL", "1")), flush=True)
    if "rodar" in secs:
        sec_rodar(n, K)
    if "legado" in secs:
        sec_legado()
    if "ganho" in secs:
        sec_ganho()
    if "vigia" in secs:
        sec_vigia()
    if "par" in secs:
        sec_par()
    if "teto" in secs:
        sec_teto()
    if "exportar" in secs:
        sec_exportar()


if __name__ == "__main__":
    main()
