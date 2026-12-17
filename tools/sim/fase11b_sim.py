"""Simulacao da Fase 11b (o fim: revanche, foto, creditos). Design: docs/fases/fase11b-design.md.
Roda em cima do fase11a_sim.py (o John da 11a, o motor de sempre). So ACRESCENTA a regra da REVANCHE ("ele tambem treina"):

  S_jog = F + A + R do lutador (atributos crus, os da luta)
  S_J   = (F + A + R do John) x art_mult[arte principal]
  k     = max(1, S_jog / (rho x S_J))          rho = final_fight.rematch.ratio (0,96)
  John da revanche = [F, A, R] x art_mult x k   (piso = o John da 1a luta)

Secoes:
  calibrar   chance (melhor tatica, 200 sementes) x razao de forca, por combinacao, no vetor do 'ponto da luta' da 11a
             (tests/data/fase11a_casos.json -> fight_points); acha a razao de somas para 50/65/75/85%; chance com a regra (rho) em
             3 escalas (o motor e homogeneo: a chance so depende da razao) e com o John FIXO ja vencido (x1,1 a x2 do ponto da luta).
  exportar   tests/data/fase11b_casos.json (k da revanche, disponibilidade/botao, foto, creditos, ficha).
Rodar: "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" -I tools/sim/fase11b_sim.py calibrar exportar
"""
import json
import math
import os
import sys
from multiprocessing import Pool

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import fase11a_sim as s  # noqa: E402

RAIZ = s.RAIZ
RHO = float(os.environ.get("SIM_11B_RHO", "0.96"))
CASOS11A = os.path.join(RAIZ, "tests", "data", "fase11a_casos.json")
SAIDA = os.path.join(RAIZ, "tests", "data", "fase11b_casos.json")


# =================================================================== regra da revanche
def soma_john(arte):
    m = float(s.JOHN.get("art_mult", {}).get(arte, 1.0))
    return (s.JOHN["strength"] + s.JOHN["agility"] + s.JOHN["endurance"]) * m


def fator_revanche(jog, arte, rho=RHO):
    return max(1.0, sum(jog) / (rho * soma_john(arte)))


def john_revanche(jog, arte, rho=RHO):
    k = fator_revanche(jog, arte, rho)
    m = float(s.JOHN.get("art_mult", {}).get(arte, 1.0))
    return [s.JOHN["strength"] * m * k, s.JOHN["agility"] * m * k, s.JOHN["endurance"] * m * k], k


# =================================================================== calibrar
def _melhor(R, j, adv, n=200):
    ps = {t: s.chance(R, j, adv, t, n) for t in s.TATS}
    b = max(s.TATS, key=lambda t: ps[t])
    return ps[b], b


def _um(args):
    key, jog = args
    a, k = key.split("@")
    k = int(k)
    R = s.regras(a, k)
    adv = s.adv_john(1.0, a)
    S, SJ = sum(jog), soma_john(a)
    out = {"key": key, "S_over_SJ": S / SJ}
    out["fixo"] = {}
    for c in (1.0, 1.1, 1.2, 1.3, 1.5, 2.0):
        out["fixo"][str(c)] = round(_melhor(R, tuple(x * c for x in jog), adv)[0], 3)
    for alvo in (0.5, 0.65, 0.75, 0.85):
        lo, hi = 0.6, 2.0
        for _ in range(9):
            m = (lo + hi) / 2
            if _melhor(R, tuple(x * m for x in jog), adv)[0] >= alvo:
                hi = m
            else:
                lo = m
        out["r%d" % int(alvo * 100)] = round(hi * S / SJ, 4)
    # a regra: o jogador ja passou do piso (k = 10 e 1000); a chance fica parada
    out["regra"] = {}
    for kk in (1.0, 10.0, 1000.0):
        alvo_S = RHO * SJ * kk
        j = tuple(x * alvo_S / S for x in jog)
        adv_r, kr = john_revanche(j, a)
        s.f8.PAS[tuple(adv_r)] = s.JOHN["passive"]
        out["regra"][str(kk)] = [round(kr, 4), round(_melhor(R, j, tuple(adv_r))[0], 3)]
    return out


def sec_calibrar():
    fp = json.load(open(CASOS11A, encoding="utf-8"))["fight_points"]
    with Pool(min(6, s.f8._proc())) as p:
        res = p.map(_um, sorted(fp.items()))
    print("\n## Revanche: chance (melhor tatica, 200 sementes) x forca; rho = %.2f" % RHO)
    print("| combinacao | razao de somas p/ 50%% / 65%% / 75%% / 85%% | regra: k=1 / k=10 / k=1000 | John FIXO: jogador x1,0 / 1,1 / 1,2 / 1,3 / 1,5 / 2,0 do ponto da luta |")
    print("|---|---|---|---|")
    for o in res:
        print("| %s | %.2f / %.2f / %.2f / %.2f | %s | %s |" % (
            s.NOME[tuple([o["key"].split("@")[0], int(o["key"].split("@")[1])])], o["r50"], o["r65"], o["r75"], o["r85"],
            " / ".join("%.0f%%" % (100 * o["regra"][x][1]) for x in ("1.0", "10.0", "1000.0")),
            " / ".join("%.0f%%" % (100 * o["fixo"][x]) for x in ("1.0", "1.1", "1.2", "1.3", "1.5", "2.0"))), flush=True)
    r75 = [o["r75"] for o in res]
    print("- r75 por combinacao: %s; media %.3f (rho escolhido %.2f)" % (", ".join("%.3f" % x for x in r75), sum(r75) / len(r75), RHO))
    return res


# =================================================================== exportar
def _creditos(n):
    """Design §6.3: paginas de fotos das geracoes."""
    tam = 6 if n <= 36 else int(math.ceil(n / 6.0))
    pags = int(math.ceil(n / float(tam)))
    dur = 2.5 + 3.0 * pags + 3 * 2.5 + 2.0 + 3.0
    return {"generations": n, "page_size": tam, "pages": pags, "seconds": round(dur, 2)}


def sec_exportar():
    casos = {"_doc": "Fase 11b (design docs/fases/fase11b-design.md). Gerado por tools/sim/fase11b_sim.py exportar. Tolerancia 1e-6 relativa.",
             "john": {"strength": s.JOHN["strength"], "agility": s.JOHN["agility"], "endurance": s.JOHN["endurance"],
                      "art_mult": s.JOHN["art_mult"]},
             "rematch": {"ratio": RHO, "floor": 1.0}}
    # 1. k da revanche
    L = []
    for arte in ("boxing", "bjj", "muay_thai", "unknown"):
        SJ = soma_john(arte)
        for (rot, jog) in (("chegada", (3e13, 2e13, 1.5e13)), ("abaixo_do_piso", (2e14, 1.5e14, 2e14)),
                           ("no_piso", tuple(x * RHO * SJ / 6e14 for x in (2e14, 2e14, 2e14))),
                           ("acima", (1e15, 8e14, 6e14)), ("muito_acima", (3e18, 1e18, 2e18))):
            adv, k = john_revanche(jog, arte)
            L.append({"label": rot, "art": arte, "player": list(jog), "k": k, "john": adv})
    casos["rematch_k"] = L
    # 2. disponibilidade e botao (s = relogio da volta da vitoria; hint 600, end 2400)
    B = []
    def linha(rot, dojo, lutador, won, marco, s_, camp, fwc, final, rev, modo, hl):
        B.append({"label": rot, "in_dojo": dojo, "fighter": lutador, "won": won, "cena_vitoria_final": marco, "s": s_,
                  "campaign": camp, "first_win_campaign": fwc,
                  "expect": {"final_disponivel": final, "revanche_disponivel": rev, "mode": modo, "highlight": hl}})
    linha("fora_do_dojo_venceu", False, "disciple", 1, True, 0.0, 13, 12, False, False, "fight", False)
    linha("dojo_antes_da_1a", True, "disciple", 0, False, 300.0, 12, -1, True, False, "final", True)
    linha("dojo_venceu_agora_antes_da_cena", True, "disciple", 1, False, 630.0, 12, 12, False, False, "retire", True)
    linha("dojo_campanha_da_vitoria_s_480", True, "disciple", 1, True, 480.0, 12, 12, False, True, "retire", True)
    linha("dojo_campanha_da_vitoria_s_700", True, "disciple", 1, True, 700.0, 12, 12, False, True, "retire", True)
    linha("dojo_outra_campanha_s_0", True, "disciple", 3, True, 0.0, 14, 12, False, True, "retire", False)
    linha("dojo_outra_campanha_s_599", True, "disciple", 3, True, 599.9, 14, 12, False, True, "retire", False)
    linha("dojo_outra_campanha_s_600", True, "disciple", 3, True, 600.0, 14, 12, False, True, "retire", True)
    linha("dojo_john_lutador", True, "first", 1, True, 700.0, 1, 12, False, False, "retire", True)
    casos["availability"] = B
    # 3. ficha e foto (validacao ao carregar)
    look = {"_": "qualquer look valido do disciples.json"}
    casos["photo_validation"] = [
        {"label": "sem_ficha", "final_john": None, "expect": {"won": 0, "photo": None}},
        {"label": "foto_sem_vitoria", "final_john": {"won": 0, "lost": 2, "first_win_campaign": -1,
                                                       "photo": {"campaign": 12, "name": "TITO", "look": look, "art": "boxing"}},
         "expect": {"won": 0, "photo": None, "warn": True}},
        {"label": "foto_campanha_errada", "final_john": {"won": 1, "lost": 3, "first_win_campaign": 12,
                                                           "photo": {"campaign": 9, "name": "TITO", "look": look, "art": "boxing"}},
         "expect": {"won": 1, "photo_campaign": 12, "warn": True}},
        {"label": "vitoria_sem_foto_roster", "final_john": {"won": 1, "lost": 3, "first_win_campaign": 12},
         "roster_has_campaign": 12, "expect": {"photo_from": "roster", "photo_campaign": 12, "warn": False}},
        {"label": "vitoria_sem_foto_atual", "final_john": {"won": 1, "lost": 3, "first_win_campaign": 12},
         "current_campaign": 12, "expect": {"photo_from": "current", "photo_campaign": 12, "warn": False}},
        {"label": "vitoria_sem_foto_nada", "final_john": {"won": 1, "lost": 3, "first_win_campaign": 12},
         "expect": {"photo_from": "fallback", "photo": {"campaign": 12, "name": "", "look": None, "art": ""}, "warn": True}},
        {"label": "nome_sujo", "final_john": {"won": 1, "lost": 0, "first_win_campaign": 12,
                                               "photo": {"campaign": 12, "name": "  ti@to ", "look": look, "art": "boxing"}},
         "expect": {"photo_name": "limpar_nome('  ti@to ')"}},
    ]
    # 4. creditos (paginas das geracoes)
    casos["credits"] = [_creditos(n) for n in (2, 6, 7, 13, 17, 36, 37, 60, 120)]
    # 5. contagem (1a vitoria + revanches no mesmo contador; revanche nunca muda first_win_campaign nem a foto)
    casos["counter"] = [
        {"label": "1a_vitoria", "before": {"won": 0, "lost": 4, "first_win_campaign": -1}, "kind": "final", "win": True, "campaign": 12,
         "after": {"won": 1, "lost": 4, "first_win_campaign": 12, "photo_campaign": 12}},
        {"label": "revanche_vence", "before": {"won": 1, "lost": 4, "first_win_campaign": 12}, "kind": "rematch", "win": True, "campaign": 15,
         "after": {"won": 2, "lost": 4, "first_win_campaign": 12, "photo_campaign": 12}},
        {"label": "revanche_perde", "before": {"won": 2, "lost": 4, "first_win_campaign": 12}, "kind": "rematch", "win": False, "campaign": 15,
         "after": {"won": 2, "lost": 5, "first_win_campaign": 12, "photo_campaign": 12}},
    ]
    with open(SAIDA, "w", encoding="utf-8") as fh:
        json.dump(casos, fh, ensure_ascii=False, indent=1)
    print("gravado %s (%d k, %d botao, %d foto, %d creditos)" % (SAIDA, len(L), len(B), len(casos["photo_validation"]), len(casos["credits"])))


def main():
    secs = sys.argv[1:] or ["calibrar", "exportar"]
    for x in secs:
        {"calibrar": sec_calibrar, "exportar": sec_exportar}[x]()


if __name__ == "__main__":
    main()
