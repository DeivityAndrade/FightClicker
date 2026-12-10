# Fase 10b (Artista de Personagens): poses de LUTA do chefe da chave mundial -> tools/art/golpes_10b_adv.json. Mesmo
# formato do poses_10a.py: as poses são DADOS (quadros-chave), o rig comum (make_sprites_elenco.gd, modo "viloes10b")
# desenha com o corpo de tools/art/viloes10b_lib.gd. Rodar: python tools/art/poses_10b.py
#   magno_idle     (fase 1, night_w3_p1, no lugar do idle) o mesmo idle do Magno da 10a (a casaca é que é dourada)
#   cornelio_idle  (fase 2, night_w3, no lugar do idle) a guarda da amostra aprovada: alto, peito de barril, as luvas
#                  brancas altas e soltas; respira devagar, a capa e a orelha vão atrás sozinhas (atraso do viloes10b_lib)
# As folhas grandes (entrada, a carta, o JÁ VI!, o aplauso, a reverência, o Magno sugado pela cartola) e as do Magno
# dourado com a cartola subindo ficam no make_sprites_fase10b.gd.
# Geometria: espaço do jogador (pivô entre os pés, virado à DIREITA, y negativo para cima), ANTES da escala do corpo e
# da personalidade (opp_def). As MÃOS das reações vão só x escala (sem a inclinação).
import json, os, copy

AQUI = os.path.dirname(os.path.abspath(__file__))

BASE = {"hip": [0, -37], "top": [2, -61], "head": [5, -71], "hrot": 0.0, "tw": 0.0,
        "hf": [16, -59], "hb": [12, -61], "pf": [-0.4, 1], "pb": [-0.3, 1], "far_glove_front": False,
        "shoef": "flat", "shoeb": "flat", "toef": [15, -1], "toeb": [-3, -1], "kf": [1, 0.15], "kb": [1, 0.15],
        "face": "normal", "fx": "", "prop": "", "pp": [0, 0], "pa": 0.0, "bsw": 0.0, "legs_swap": False}


def P(base=None, **o):
    d = copy.deepcopy(base if base is not None else BASE)
    d.update(o)
    return d


def KP(at, pose, ease="inout", hold=0):
    k = copy.deepcopy(pose)
    k["at"] = at
    k["ease"] = ease
    if hold:
        k["hold"] = hold
    return k


def anim(n, fps, keys, who, ideia, **extra):
    g = {"_ideia": ideia, "who": who, "n": n, "fps": fps, "hit_frame": 0, "keys": keys}
    g.update(extra)
    return g


R = {}

# ================================================================== MAGNO "COM TUDO" (night_w3_p1, escala 1,14)
WG = ["night_w3_p1"]
GG = P(hf=[17.5, -58.8], hb=[11.4, -66.7], pf=[-0.4, 1], tail_sw=0.0)
R["magno_idle"] = anim(4, 5.0, [
    KP(0, GG),
    KP(1, P(GG, hip=[0, -38], top=[2, -62], head=[5, -72], hf=[17.5, -59.6], hb=[11.4, -67.4], shoef="ball", tail_sw=0.8)),
    KP(2, P(GG, hip=[0, -36.5], top=[2, -60.5], head=[5, -70.5], tail_sw=1.4)),
    KP(3, P(GG, hf=[17.8, -58.6], tail_sw=0.4)),
], WG, "Magno 'com tudo' (fase 1 do chefe; substitui o idle do rig): o idle do Magno da 10a, reto, na ponta dos pés, a cauda da casaca dourada vai atrás.",
    loop=True, rename="idle")

# ================================================================== CORNÉLIO (night_w3, escala 1,3)
WC = ["night_w3"]
# a guarda da amostra aprovada (mãos 29,-77 / 24,-87 depois da escala)
GC = P(hf=[22.3, -59.2], hb=[18.5, -66.9], pf=[-0.4, 1], pb=[-0.3, 1])
R["cornelio_idle"] = anim(4, 3.5, [
    KP(0, GC),
    KP(1, P(GC, top=[2, -62], head=[5, -72], hf=[22.3, -59.9], hb=[18.5, -67.6])),
    KP(2, P(GC, hip=[0, -36.5], top=[2, -61.5], head=[5, -71.5], hf=[22.6, -59.5])),
    KP(3, P(GC, hf=[22.0, -59.0], hb=[18.3, -66.6])),
], WC, "Cornélio (substitui o idle do rig): a guarda da amostra, alto e sem pressa, luvas brancas altas; o peito sobe 1 px, a barra da capa ondula e a orelha caída balança com a cabeça.",
    loop=True, rename="idle")

dados = {"_sobre": "Fase 10b: poses do chefe da chave mundial (rig comum; make_golpes_jogador.gd só expande, make_sprites_elenco.gd modo viloes10b desenha com viloes10b_lib.gd). 'rename' = nome da ação no manifest. Gerado por tools/art/poses_10b.py.",
         "moves": {}, "reactions": R}
json.dump(dados, open(os.path.join(AQUI, "golpes_10b_adv.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: golpes_10b_adv.json (%d reações)" % len(R))
