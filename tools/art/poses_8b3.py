# Fase 8b3 (Artista de Personagens): poses do RINGUE DA LUA -> tools/art/golpes_8b3_adv.json.
# Mesmo formato do poses_8b1.py: as poses são DADOS (quadros-chave), o rig comum (make_sprites_elenco.gd, modo "ringue") desenha,
# com o corpo do bicho de tools/art/ringue_lua_lib.gd. Rodar: python tools/art/poses_8b3.py (grava só o JSON).
#   lobo_idle  Clóvis/lobo (no lugar do idle do rig): curvado, garras abertas BAIXAS na frente, respira pesado (ombro 1 px)
#   roar       Clóvis/lobo (assinatura): agacha, abre os braços com as garras e ruge para o vulto, volta
#   declaim    Lúcio (assinatura): endireita, leva a mão ao peito, ergue a outra para a lua e declama de boca aberta
#              (presas), a capa voa; curva a cabeça (fim do verso) e volta à guarda
# Geometria: espaço do jogador (pivô entre os pés, virado à DIREITA, y negativo para cima), ANTES da escala do corpo
# (lobo 1,18; Lúcio 1,10) e antes da personalidade (o lobo já ganha inclinação e cabeça baixa no opp_def).
# "flare" = quanto a barra da capa do Lúcio voa para trás (px).
import json, os, copy

AQUI = os.path.dirname(os.path.abspath(__file__))

BASE = {"hip": [0, -37], "top": [2, -61], "head": [5, -71], "hrot": 0.0, "tw": 0.3,
        "hf": [16, -59], "hb": [12, -61], "pf": [-0.4, 1], "pb": [-0.3, 1], "far_glove_front": False,
        "shoef": "flat", "shoeb": "flat", "toef": [15, -1], "toeb": [-3, -1], "kf": [1, 0.15], "kb": [1, 0.15],
        "face": "normal", "fx": "", "prop": "", "pp": [0, 0], "pa": 0.0}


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

# ------------------------------------------------------------------ o lobo: guarda de bicho
# As garras ficam baixas e abertas na frente (não é guarda de boxe): o braço comprido quase reto, o ombro alto.
GW = P(hip=[0, -37], top=[2, -61], head=[5, -71], hf=[24, -30], hb=[18, -33], pf=[0.3, 1], pb=[0.2, 1], tw=0.0)
R["lobo_idle"] = anim(4, 5.0, [
    KP(0, GW),
    KP(1, P(GW, top=[2, -62], head=[5, -72], hf=[24, -31], hb=[18, -34])),
    KP(2, P(GW, top=[2, -62], head=[5, -71], hf=[25, -30], hb=[18, -33])),
    KP(3, P(GW, hip=[0, -36], top=[2, -60], head=[5, -70], hf=[24, -29], hb=[18, -32])),
], ["opp_ringue_lobo"], "Lobo (substitui o idle do rig): curvado, garras abertas baixas na frente, respira pesado (o dorso sobe 1 px).",
    loop=True, rename="idle")

# Assinatura: 0 agacha juntando as garras; 1 abre os braços; 2-4 RUGE (pico 2), a cabeça sobe e treme 1 px; 5 baixa os braços;
# 6-7 volta para a guarda baixa.
R["roar"] = anim(8, 10.0, [
    KP(0, P(GW, hip=[-2, -34], top=[0, -57], head=[4, -64], hf=[20, -32], hb=[14, -34])),
    KP(1, P(GW, hip=[-2, -35], top=[-1, -59], head=[3, -67], hrot=-8.0, hf=[30, -54], hb=[-14, -64], pb=[-1, 0.3], face="roar"), "out"),
    KP(2, P(GW, hip=[-2, -36], top=[0, -61], head=[5, -70], hrot=-22.0, hf=[33, -58], hb=[-17, -70], pb=[-1, 0.3], face="roar")),
    KP(3, P(GW, hip=[-2, -36], top=[0, -61], head=[6, -70], hrot=-20.0, hf=[33, -57], hb=[-17, -69], pb=[-1, 0.3], face="roar")),
    KP(4, P(GW, hip=[-2, -36], top=[0, -61], head=[5, -70], hrot=-22.0, hf=[33, -58], hb=[-17, -70], pb=[-1, 0.3], face="roar")),
    KP(5, P(GW, hip=[-1, -36], top=[1, -60], head=[5, -69], hf=[25, -42], hb=[6, -44], face="roar")),
    KP(7, GW),
], ["opp_ringue_lobo"], "Lobo (assinatura): agacha, abre os braços com as garras e ruge para o vulto (pico = quadro 2), a cabeça treme 1 px e volta à guarda baixa. Sem sangue.",
    peak_frame=2)

# Vitória (substitui a do rig: os braços para o alto saíam do quadro 112x104 no bicho grande): fica curvado, abre os
# braços para os lados na altura do ombro com as garras abertas e UIVA com o focinho para a lua (2 tempos de peito).
R["lobo_victory"] = anim(4, 4.5, [
    KP(0, P(GW, hip=[-1, -36], top=[0, -60], head=[3, -69], hrot=-34.0, hf=[31, -46], hb=[-16, -66], face="roar")),
    KP(1, P(GW, hip=[-1, -36], top=[0, -61], head=[3, -70], hrot=-40.0, hf=[32, -47], hb=[-17, -68], face="roar")),
    KP(2, P(GW, hip=[-1, -36], top=[0, -61], head=[3, -70], hrot=-42.0, hf=[32, -48], hb=[-17, -69], face="roar")),
    KP(3, P(GW, hip=[-1, -36], top=[0, -60], head=[3, -69], hrot=-38.0, hf=[31, -47], hb=[-16, -67], face="roar")),
], ["opp_ringue_lobo"], "Lobo vence (substitui o victory do rig): curvado, braços abertos na altura do ombro com as garras, uiva para a lua. Cabe no quadro. Sem sangue.",
    loop=True, rename="victory")

# ------------------------------------------------------------------ Lúcio: declama
GV = P(hip=[0, -37], top=[2, -61], head=[5, -71], hf=[15, -57], hb=[11, -60], pf=[-0.5, 1], pb=[-0.4, 1], tw=0.3)
R["declaim"] = anim(9, 8.0, [
    KP(0, GV),
    KP(1, P(GV, top=[1, -62], head=[4, -72], hrot=-6.0, hf=[12, -58], hb=[9, -56], flare=1)),
    KP(2, P(GV, top=[0, -62], head=[3, -73], hrot=-12.0, hf=[16, -72], hb=[8, -55], pf=[0.6, 0.6], face="joy", flare=3), "out"),
    KP(3, P(GV, top=[0, -62], head=[3, -73], hrot=-16.0, hf=[18, -78], hb=[8, -55], pf=[0.6, 0.6], face="joy", flare=4)),
    KP(4, P(GV, top=[0, -62], head=[3, -73], hrot=-16.0, hf=[18, -78], hb=[8, -55], pf=[0.6, 0.6], face="joy", flare=3)),
    KP(5, P(GV, top=[1, -62], head=[4, -72], hrot=-10.0, hf=[18, -74], hb=[8, -55], pf=[0.6, 0.6], flare=2)),
    KP(6, P(GV, top=[3, -60], head=[7, -69], hrot=12.0, hf=[16, -60], hb=[9, -55], flare=1)),
    KP(8, GV),
], ["opp_ringue_vampiro"], "Lúcio (assinatura): endireita, leva a mão de trás ao peito e ergue a da frente para a lua, declama de boca aberta (presas à mostra, pico = quadro 3) com a capa voando, curva a cabeça no fim do verso e volta à guarda. Sem sangue.",
    peak_frame=3)

dados = {"_sobre": "Fase 8b3: poses dos lutadores do Ringue da Lua (rig comum; make_golpes_jogador.gd só expande, make_sprites_elenco.gd modo ringue desenha com ringue_lua_lib.gd). 'rename' = nome da ação no manifest. Gerado por tools/art/poses_8b3.py.",
         "moves": {}, "reactions": R}
json.dump(dados, open(os.path.join(AQUI, "golpes_8b3_adv.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: golpes_8b3_adv.json (%d reações)" % len(R))
