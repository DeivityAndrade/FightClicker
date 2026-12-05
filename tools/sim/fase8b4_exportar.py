"""Fase 8b4: grava tests/data/fase8b4_casos.json (lutas exatas contra o campeao, sorteios explicitos). Uso: python -I tools/sim/fase8b4_exportar.py"""
import inspect
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fase8b4_sim as s4  # noqa: E402

b3 = s4.b3
camp = dict(s4._CP, id="opp_ringue_campeao", strength=s4.CP_FAR[0], agility=s4.CP_FAR[1], endurance=s4.CP_FAR[2], passive=s4.PAS_CP,
            challenge=s4.CH_CP)
b3.FIG = [camp]
src = inspect.getsource(b3.sec_exportar)
src = src.replace("fase8b3_casos.json", "fase8b4_casos.json").replace("Fase 8b3: lutas contra os 2 do Ringue", "Fase 8b4: lutas contra o campeao do Ringue")
src = src.replace("tools/sim/fase8b3_sim.py exportar", "tools/sim/fase8b4_sim.py (exportar do campeao)")
exec(src, b3.__dict__)
b3.sec_exportar()
