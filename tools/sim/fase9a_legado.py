"""Fase 9a: replay do Legado com outros precos da LINHAGEM, sem rodar o robo de novo (docs/fases/fase9a-design.md secao 8).

Le as corridas gravadas pelo fase9a_sim.py rodar (SIM_9A_OUT). Para cada linhagem de robo: Legado ganho por campanha, Legado guardado no fim
e quantos nos ELITE / LINHAGEM ela tinha. Daí sai o que foi gasto nos OUTROS nos em cada campanha (ganho + guardado antes - guardado depois -
gasto em ELITE e LINHAGEM). O replay mantem esse gasto (mesma ordem no tempo) e compra ELITE e LINHAGEM pelo mais barato que cabe (a regra do
robo), com os precos novos. Aproximacao: o robo de verdade intercala tudo pelo preco; aqui os outros nos vem primeiro em cada campanha.

Rodar: python -I tools/sim/fase9a_legado.py "10000,15000,15000,25000" "8000,10000,10000,15000" ...
"""
import json
import os
import statistics as st
import sys

OUT9 = os.environ.get("SIM_9A_OUT", os.path.join(os.environ.get("TEMP", "."), "fase9a_corridas"))
ELITE = [("elt_catraca", 8000, []), ("elt_laudo", 14000, ["elt_catraca"]), ("elt_vestiario", 14000, ["elt_catraca"]),
         ("elt_pico", 24000, ["elt_laudo", "elt_vestiario"])]
LIN_IDS = ["lin_mentor", "lin_cruzado", "lin_escola", "lin_raizes"]
LIN_REQ = [[], ["lin_mentor"], ["lin_mentor"], ["lin_cruzado", "lin_escola"]]
CUSTO_LIN_ANTES = [10000, 15000, 15000, 25000]


def gasto_ordem(lista, n):
    """Custo dos n primeiros nos comprados (o mais barato que cabe, respeitando a vizinhanca)."""
    tem, tot = [], 0
    for _ in range(n):
        ops = [x for x in lista if x[0] not in tem and any(r in tem for r in x[2]) or (x[0] not in tem and not x[2])]
        x = min(ops, key=lambda y: (y[1], y[0]))
        tem.append(x[0])
        tot += x[1]
    return tot


def replay(pl, custos):
    lin_novo = [(i, c, r) for i, c, r in zip(LIN_IDS, custos, LIN_REQ)]
    lin_antes = [(i, c, r) for i, c, r in zip(LIN_IDS, CUSTO_LIN_ANTES, LIN_REQ)]
    nb = next((c["k"] for c in pl["cs"] if c["nb"]), None)
    if nb is None:
        return None
    lc = {c["k"]: c for c in pl["lc"]}
    sobra_ant, el_ant, li_ant = 0.0, 0, 0
    leg, tem = 0.0, []
    fecha_el = fecha_li = None
    for r in pl["recs"]:
        k = r["k"]
        el = len(r["comprados"])
        li = len(lc.get(k, {}).get("nos_fim", []))
        gasto_novos = gasto_ordem(ELITE, el) - gasto_ordem(ELITE, el_ant) + gasto_ordem(lin_antes, li) - gasto_ordem(lin_antes, li_ant)
        outros = r["legado"] + sobra_ant - r["legado_sobra"] - gasto_novos
        sobra_ant, el_ant, li_ant = r["legado_sobra"], el, li
        leg += r["legado"] - max(0.0, outros)
        if k < nb:
            continue
        while True:
            ops = [x for x in ELITE + lin_novo if x[0] not in tem and (not x[2] or any(q in tem for q in x[2])) and x[1] <= leg]
            if not ops:
                break
            x = min(ops, key=lambda y: (y[1], y[0]))
            tem.append(x[0])
            leg -= x[1]
        if fecha_el is None and all(x[0] in tem for x in ELITE):
            fecha_el = k - nb
        if fecha_li is None and all(i in tem for i in LIN_IDS):
            fecha_li = k - nb
    raiz = next((i for i, x in enumerate(tem) if x == "lin_mentor"), None)
    return fecha_el, fecha_li, leg


def main():
    precos = [[int(x) for x in s.split(",")] for s in (sys.argv[1:] or ["10000,15000,15000,25000"])]
    dados = {}
    for f in sorted(os.listdir(OUT9)):
        if f.endswith(".json"):
            a, k, a2, cps = f[:-5].split("@")
            with open(os.path.join(OUT9, f), encoding="utf-8") as fh:
                dados[(a, k, a2)] = json.load(fh)
    for custos in precos:
        print("\n## LINHAGEM %s (total %d): campanhas do 1o nacional ate fechar (mediana; nunca em 18) - ELITE | LINHAGEM" % (custos, sum(custos)))
        todos_el, todos_li = [], []
        for (a, k, a2), res in sorted(dados.items()):
            fe, fl = [], []
            for pl in res:
                r = replay(pl, custos)
                if r is None:
                    continue
                fe.append(r[0] if r[0] is not None else 99)
                fl.append(r[1] if r[1] is not None else 99)
            todos_el += fe
            todos_li += fl
            m = lambda v: ("%.1f" % st.median(v)) if v else "-"  # noqa: E731
            print("- %s %s %s: ELITE %s (nunca %d) | LINHAGEM %s (nunca %d) [%d]" % (a, k, a2 or "-", m(fe), sum(1 for x in fe if x >= 99),
                                                                              m(fl), sum(1 for x in fl if x >= 99), len(fl)))
        print("- TODAS: ELITE %.1f (nunca %d de %d) | LINHAGEM %.1f (nunca %d); p25-p75 LINHAGEM %s" % (
            st.median(todos_el), sum(1 for x in todos_el if x >= 99), len(todos_el), st.median(todos_li),
            sum(1 for x in todos_li if x >= 99), st.quantiles(todos_li, n=4)[0::2]))


if __name__ == "__main__":
    main()
