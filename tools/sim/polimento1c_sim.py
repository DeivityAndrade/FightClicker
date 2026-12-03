"""Simulacao do Polimento 1, parte P1c: comprar no da arvore NO MEIO da campanha, so com o Legado ja guardado.

Design: docs/fases/polimento1-p1c-design.md. Roda em cima do polimento1_sim.py (trunfos do P1b) + ronda2a_sim.py (o jogo de hoje:
8a2 + Ronda 1 e 2a + chefe). So ACRESCENTA (nenhum arquivo antigo e editado):
  1. modos do robo (MODOS, abaixo): 'fim' = o de hoje (compra tudo no fim de cada campanha); 'fim_meio' = o mesmo + compra no
     meio toda vez que uma trava abre (academia/artes na 1a mudanca, CENTRO, nivel da lenda do Gato Preto subindo NOITE A NOITE),
     com o Legado que SOBROU (o da campanha atual nunca entra); 'sala_hoje' / 'sala_p1c' = o jogador que nao compra na tela de
     fim e so abre a arvore na sala (aos SIM_SALA_S s de cada campanha e quando uma trava abre), na regra de hoje (vale na
     proxima campanha) e na do P1c (vale na hora);
  2. o no comprado no meio vale NA HORA, pela regra do design (secao 1): bonus somados na hora; Metronomo sobe para o nivel do no
     se estiver abaixo; equipe de saida completa ate o numero do no (max, como no jogo); corda monta se nao tiver; dias de preparo
     valem para a luta ja marcada; Caderno do velho ja conta no Legado desta campanha.
  Modo 'fim' = o robo de hoje, byte a byte (a secao 'ident' prova).

Rodar (Python do Blender com -I):
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/polimento1c_sim.py [secao ...]
Secoes:
  curva   (criterio 4) mesmas sementes nos 4 modos: 1o Kid, 1o James, Apagao (abre / 1a vitoria), tempo morto
          (p90 por campanha), quantas compras no meio, Legado gasto no meio e quais nos; mediana por arte;
  ident   modo 'fim' dentro deste arquivo == ronda2a_sim chefe (mesmas campanhas, vitorias, Legado e lutas);
  teto    = ronda2a_sim teto com os trunfos (a medida usa a arvore cheia: a regra do P1c nao muda nada nela).
Alavancas: SIM_MODOS ("fim,fim_meio,sala_hoje,sala_p1c"), SIM_SALA_S (120), SIM_NC1 (jogadores por combinacao; 12), SIM_KC1 (campanhas; 14), SIM_CPS ("4,3"), SIM_COMBOS (como na 7b2).
"""
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import polimento1_sim as p1  # noqa: E402,F401  (trunfos do P1b: remendos ao importar)
import ronda2a_sim as r2  # noqa: E402  (traz ronda_sim, 8a2, 8a1, 7a2...)
import ronda_sim as rs  # noqa: E402
import fase4_sim as f4  # noqa: E402
import fase5_sim as f5  # noqa: E402
import fase8a1_sim as f8  # noqa: E402
import fase8a2_sim as c8  # noqa: E402
import fase7b1_sim as f7b  # noqa: E402

med, pct, mm = f4.mediana, f4.pct, f4.mm

# Modos do robo (um por linhagem):
#   "fim"       o de hoje: compra tudo o que cabe no fim de cada campanha (o otimo);
#   "fim_meio"  P1c, jogador otimo: o mesmo + compra no meio quando uma trava abre (vale na hora);
#   "sala_hoje" jogador que so abre a arvore na sala: nada no fim; compra tudo aos SALA_S s de sala de cada campanha e quando uma
#               trava abre, REGRA DE HOJE (o no so vale na proxima campanha);
#   "sala_p1c"  o mesmo jogador com a regra do P1c (vale na hora).
MODOS = ("fim", "fim_meio", "sala_hoje", "sala_p1c")
MODO = ["fim"]
SALA_S = float(os.environ.get("SIM_SALA_S", "120"))
# Estado da linhagem (um jogador por vez em cada processo)
LIN = {}


def _zerar_lin():
    LIN.clear()
    LIN.update({"mapa": None, "artes_robo": None, "flags": None, "comprados": set(), "legado": 0,
                "meio_c": set(), "meio_gasto": 0, "compras": [], "assin": None})


_zerar_lin()

# =================================================================== compra no fim da campanha (a de sempre), com o que o meio gastou
_comprar_ant = f5.comprar_mapa          # ronda_sim._comprar -> 8a2._comprar_mapa -> fase5 (registram por campanha)
_comprar_base = c8._comprar_mapa_orig   # fase5 original (o robo: o mais barato que cabe); nao registra nada


def _nada(mapa, comprados, legado, flags, artes_robo):
    return set(comprados), legado


def _comprar_fim(mapa, comprados, legado, flags, artes_robo):
    comprados = set(comprados) | LIN["meio_c"]
    legado = legado - LIN["meio_gasto"]
    LIN["meio_c"], LIN["meio_gasto"] = set(), 0
    if MODO[0].startswith("sala"):
        c8._comprar_mapa_orig = _nada       # o jogador da sala nao compra na tela de fim (os registros por campanha continuam)
        try:
            c, l = _comprar_ant(mapa, comprados, legado, flags, artes_robo)
        finally:
            c8._comprar_mapa_orig = _comprar_base
    else:
        c, l = _comprar_ant(mapa, comprados, legado, flags, artes_robo)
    LIN.update(mapa=mapa, artes_robo=artes_robo, flags={"gym": flags["gym"], "arts": set(flags["arts"])}, comprados=set(c), legado=l)
    return c, l


f5.comprar_mapa = _comprar_fim


# =================================================================== compra no meio
def _assinatura(self):
    lenda = rs._ST["lenda"] + getattr(self, "lenda_c", 0)
    sala = MODO[0].startswith("sala") and getattr(self, "clk", self.t) >= SALA_S
    return (bool(self.mudou), bool(c8._ST.get("centro")), rs.nivel(lenda) if rs.ON else 0, sala)


def _treino_loc(self):
    gtb = self.b.get("gym_training_bonus", 0.0)
    if getattr(self, "ctr_t0", None) is not None and c8.LOC is not None:
        return float(c8.LOC["training_mult"]) * (1.0 + gtb)
    if self.mudou:
        return self.P["move"]["training_mult"] * (1.0 + gtb)
    return self.loc


def _aplicar(self, novos):
    """A regra do design (secao 1) no robo: o no comprado agora vale agora."""
    arte = self.arte or getattr(self, "arte_chegada", None)
    style_antes = dict(self.style_bonus)
    fight_antes = dict(self.b.get("art_fight_bonus", {}))
    nb = f5.bonus54(LIN["mapa"], LIN["comprados"] | LIN["meio_c"], arte)
    self.b.clear()
    self.b.update(nb)
    self.style_bonus.clear()
    self.style_bonus.update(nb["art_rule_bonus"])
    for i in novos:
        ef = LIN["mapa"][i]["effect"]
        t, v = ef["type"], ef["value"]
        if t == "metronome_start":
            self.metro = max(self.metro, min(int(v), len(self.metro_niveis)))
        elif t == "start_generator":
            g = ef["target"]
            if g in self.qtd:
                self.qtd[g] = max(self.qtd[g], int(v))
        elif t == "rope_installed":
            na_caixa = any(x[0] == ("ap", "jump_rope") for x in getattr(self, "caixas", []))
            if "jump_rope" not in self.owned and not na_caixa:
                self.owned.add("jump_rope")
                self.t_ap.setdefault("jump_rope", self.t)
        elif t == "gym_training_bonus":
            self.loc = _treino_loc(self)
    if self.arte and self.style_bonus.get(self.arte, 0.0) != style_antes.get(self.arte, 0.0):
        rt = self.P["arts"][self.arte]["rule"]["type"]
        if rt == "manual_click_bonus":
            self.boxe_f = 1.0 + self.P["arts"][self.arte]["rule"]["value"] * (1.0 + self.style_bonus.get(self.arte, 0.0))
        elif rt == "click_crit_bonus":
            self.boxe_f = f7b.mt_fator_clique(self.style_bonus.get(self.arte, 0.0))
        # Jiu-jitsu: jj_bonus le style_bonus na hora
    if self.arte and nb.get("art_fight_bonus", {}).get(self.arte, 0.0) != fight_antes.get(self.arte, 0.0):
        self.R = f5.regras_arte(self.R_base, self.P["arts"][self.arte], nb["art_fight_bonus"].get(self.arte, 0.0), self.arte)


def _talvez_meio(self):
    if MODO[0] == "fim" or LIN["mapa"] is None or self.fim:
        return
    a = _assinatura(self)
    if a == LIN["assin"]:
        return
    LIN["assin"] = a
    if MODO[0].startswith("sala") and not a[3]:
        return                              # o jogador da sala so abre a arvore depois de SALA_S s
    flags = {"gym": LIN["flags"]["gym"] or self.mudou, "arts": set(LIN["flags"]["arts"]) | ({"boxing", "bjj"} if self.mudou else set())}
    disp = LIN["legado"] - LIN["meio_gasto"]
    ja = LIN["comprados"] | LIN["meio_c"]
    lenda0 = rs._ST["lenda"]
    rs._ST["lenda"] = lenda0 + getattr(self, "lenda_c", 0)   # a lenda subiu NESTA campanha (noite a noite)
    try:
        c, l = _comprar_base(LIN["mapa"], ja, disp, flags, LIN["artes_robo"])
    finally:
        rs._ST["lenda"] = lenda0
    novos = sorted(set(c) - ja)
    if not novos:
        return
    LIN["meio_c"] |= set(novos)
    LIN["meio_gasto"] += disp - l
    LIN["compras"].append({"k": self.k, "clk": getattr(self, "clk", self.t), "nos": novos, "gasto": disp - l})
    if MODO[0] != "sala_hoje":
        _aplicar(self, novos)               # regra do P1c: vale na hora (na regra de hoje so na proxima campanha)


_tl_2a = r2.Carreira2a.talvez_lutar


def _talvez(self):
    r = _tl_2a(self)
    _talvez_meio(self)
    return r


r2.Carreira2a.talvez_lutar = _talvez

_init_2a = r2.Carreira2a.__init__


def _init(self, *a, **kw):
    _init_2a(self, *a, **kw)
    # o que ja estava aberto no comeco foi visto no fim da anterior (o jogador da sala ainda nao abriu a arvore: sala=False)
    LIN["assin"] = _assinatura(self)


r2.Carreira2a.__init__ = _init


# =================================================================== uma linhagem
def seq(args):
    MODO[0] = args[-1]
    _zerar_lin()
    recs, L = r2.seq(args[:-1])
    return recs, L, list(LIN["compras"])


def rodar_combo(arte, k, cps, n, K, modo):
    tarefas = [(cps, 1000 + s, K, "padrao", arte, "normal", f5.T_MAX5, modo) for s in range(n)]
    with Pool(f8._proc(), initializer=r2._init_w, initargs=(arte, k, True, "medio", "nenhum", True, False, True)) as pool:
        return pool.map(seq, tarefas, chunksize=1)


def _marcos(recs, L):
    out = {}
    for opp, nome in (("opp_gym_2", "kid"), ("opp_james", "james")):
        r = next((r for r in recs if opp in r["vit_t"]), None)
        out[nome + "_k"] = r["k"] if r else 99
        out[nome + "_t"] = (r["t_ini"] + r["vit_t"][opp]) / 60.0 if r else None
    out["abre"] = L["boss_open_k"][0] if L["boss_open_k"] else 99
    t = L["chefe_t"][0] if L["chefe_t"] else []
    w = next((x for x in t if x["win"]), None)
    out["vence"] = w["k"] if w else 99
    out["morto"] = [r["morto"] / 60.0 for r in recs]
    out["gaps"] = [max(g for g in r["gaps"] if g is not None) / 60.0 for r in recs]
    return out


def _f(M, c):
    v = [m[c] for m in M if m[c] is not None]
    return med(v) if v else None


def _fk(x, nunca=False):
    if x is None or (nunca and x >= 99):
        return "-"
    return ("%.0f" % x) if abs(x - round(x)) < 1e-9 else ("%.1f" % x)


def sec_curva(n, K):
    modos = [m for m in os.environ.get("SIM_MODOS", ",".join(MODOS)).split(",") if m]
    print("\n## P1c: compra no meio da campanha (so Legado guardado); mesmas sementes; %d jogadores x %d campanhas; robo medio na Ronda, "
          "briga e chefe ligados (= ronda2a chefe). Modos: %s; jogador da sala abre a arvore aos %.0f s de sala" % (n, K, ", ".join(modos), SALA_S))
    print("| combinacao | cps | modo | compras no meio por linhagem / Legado gasto no meio (med) | 1o Kid: campanha / min | 1o James: campanha / min | "
          "Apagao abre / 1a vitoria (med) | morto p90 (min) | maior intervalo sem compra p90 (min) |")
    print("|---|---|---|---|---|---|---|---|---|")
    G = {m: {"abre": [], "vence": [], "morto": [], "gaps": []} for m in modos}
    PAR = {}
    NOS = {m: {} for m in modos}
    for (a, k) in f8.COMBOS:
        for cps in r2._cps_l():
            R = {}
            for modo in modos:
                res = rodar_combo(a, k, cps, n, K, modo)
                M = [_marcos(recs, L) for recs, L, _ in res]
                C = [c for _, _, c in res]
                R[modo] = M
                g = G[modo]
                for m in M:
                    g["abre"].append(m["abre"])
                    g["vence"].append(m["vence"])
                    g["morto"] += m["morto"]
                    g["gaps"] += m["gaps"]
                for cs in C:
                    for c in cs:
                        for i in c["nos"]:
                            NOS[modo][i] = NOS[modo].get(i, 0) + 1
                print("| %s %s | %d/s | %s | %s / %s | %s / %s | %s / %s | %s / %s | %.1f | %.1f |" % (
                    f8.NOME[a], f8.NOME_P[(a, k)], cps, modo, "%.0f" % med([len(c) for c in C]), "%.0f" % med([sum(x["gasto"] for x in c) for c in C]),
                    _fk(_f(M, "kid_k"), True), _fk(_f(M, "kid_t")), _fk(_f(M, "james_k"), True), _fk(_f(M, "james_t")),
                    _fk(_f(M, "abre"), True), _fk(_f(M, "vence"), True),
                    pct([x for m in M for x in m["morto"]], .9), pct([x for m in M for x in m["gaps"]], .9)), flush=True)
            for base, novo in (("fim", "fim_meio"), ("sala_hoje", "sala_p1c"), ("fim", "sala_p1c")):
                if base in R and novo in R:
                    lst = PAR.setdefault((a, base, novo), [])
                    for x, y in zip(R[base], R[novo]):
                        lst.append((x["james_t"], y["james_t"], x["kid_t"], y["kid_t"], x["james_k"], y["james_k"], x["abre"], y["abre"]))
    print("\n### Aceleracao por arte (mesmo jogador; positivo = mais rapido)")
    print("| arte | comparacao | pares | 1o Kid: tempo (mediana do ganho) | 1o James: tempo (mediana do ganho) | 1o James: campanhas a menos (media) | Apagao abre: campanhas a menos (media) |")
    print("|---|---|---|---|---|---|---|")
    for (a, base, novo), pa in PAR.items():
        gk = [100 * (1 - y / x) for (_, _, x, y, _, _, _, _) in pa if x and y]
        gj = [100 * (1 - y / x) for (x, y, _, _, _, _, _, _) in pa if x and y]
        dk = [x - y for (_, _, _, _, x, y, _, _) in pa if x < 99 and y < 99]
        da = [x - y for (_, _, _, _, _, _, x, y) in pa if x < 99 and y < 99]
        print("| %s | %s -> %s | %d | %+.1f%% | %+.1f%% | %.2f | %.2f |" % (
            f8.NOME[a], base, novo, len(pa), med(gk) if gk else float("nan"), med(gj) if gj else float("nan"),
            sum(dk) / max(1, len(dk)), sum(da) / max(1, len(da))))
    print()
    for modo in modos:
        g = G[modo]
        ab = [x for x in g["abre"] if x < 99]
        vc = [x for x in g["vence"] if x < 99]
        print("- %s: Apagao abre med %s (p25-p75 %s-%s; mais cedo %s; %d de %d), 1a vitoria med %s (p25-p75 %s-%s; %d de %d); "
              "morto p90 %.1f min (max %.1f); maior intervalo sem compra p90 %.1f min" % (
                  modo, _fk(med(ab) if ab else None, True), _fk(pct(ab, .25) if ab else None, True), _fk(pct(ab, .75) if ab else None, True),
                  min(ab) if ab else "-", len(ab), len(g["abre"]),
                  _fk(med(vc) if vc else None, True), _fk(pct(vc, .25) if vc else None, True), _fk(pct(vc, .75) if vc else None, True), len(vc), len(g["vence"]),
                  pct(g["morto"], .9), max(g["morto"]), pct(g["gaps"], .9)))
        if NOS[modo]:
            print("  nos comprados no meio (vezes): " + ", ".join("%s %d" % (i, c) for i, c in sorted(NOS[modo].items(), key=lambda x: -x[1])))


def _ident_um(args):
    a, k, cps, s, K = args
    r2._init_w(a, k, True, "medio", "nenhum", True, False, True)
    recs, L, _ = seq((cps, 1000 + s, K, "padrao", a, "normal", f5.T_MAX5, "fim"))
    return [(r["fim"], round(r["t"], 6), r["wins"], r["legado"], r["lutas"]) for r in recs], L["boss_open_k"]


IDENT_CODE = """import sys
sys.path.insert(0, %r)
import polimento1_sim, ronda2a_sim as r2, fase5_sim as f5
r2._init_w(%r, %r, True, 'medio', 'nenhum', True, False, True)
out = []
for s in range(%d):
    x, L = r2.seq((%d, 1000 + s, %d, 'padrao', %r, 'normal', f5.T_MAX5))
    out.append(([(r['fim'], round(r['t'], 6), r['wins'], r['legado'], r['lutas']) for r in x], L['boss_open_k']))
print(repr(out))
"""


def sec_ident(n, K):
    """Modo 'fim' aqui == ronda2a chefe sem este arquivo (o arquivo nao muda o robo de hoje)."""
    import subprocess
    print("\n## ident: modo 'fim' == ronda2a_sim + polimento1_sim (outro processo, sem este arquivo)")
    (a, k) = f8.COMBOS[0]
    cps = r2._cps_l()[0]
    mine = [_ident_um((a, k, cps, s, K)) for s in range(n)]
    res = subprocess.run([sys.executable, "-I", "-c", IDENT_CODE % (AQUI, a, k, n, cps, K, a)], capture_output=True, text=True, cwd=AQUI)
    outro = eval(res.stdout.strip().splitlines()[-1])
    iguais = sum(1 for x, y in zip(mine, outro) if repr(x) == repr(y))
    print("- %s %s %d/s: %d de %d linhagens identicas" % (f8.NOME[a], f8.NOME_P[(a, k)], cps, iguais, n))


def main():
    secs = sys.argv[1:] or ["curva"]
    n, K = int(os.environ.get("SIM_NC1", "12")), int(os.environ.get("SIM_KC1", "14"))
    if "ident" in secs:
        sec_ident(min(n, 4), K)
    if "curva" in secs:
        sec_curva(n, K)
    if "teto" in secs:
        sys.argv = [sys.argv[0], "teto"]
        r2.main()


if __name__ == "__main__":
    main()
