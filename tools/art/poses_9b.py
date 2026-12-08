# Fase 9b (Artista de Personagens): poses de LUTA da liga mundial -> tools/art/golpes_9b_adv.json. Mesmo formato do
# poses_8b4.py: as poses são DADOS (quadros-chave), o rig comum (make_sprites_elenco.gd, modo "mundial") desenha com o
# corpo de tools/art/mundial_lib.gd. Rodar: python tools/art/poses_9b.py (grava só o JSON).
#   cad_idle      (no lugar do idle) Cadeado: guarda FECHADA, luvas coladas nas bochechas, cotovelos no corpo, quica
#                 na ponta dos pés
#   padlock       (assinatura do Cadeado, "TRANCOU") junta as luvas na frente do rosto (o cadeado fecha), segura,
#                 espia por cima da luva da frente e fecha de novo
#   piao_idle     (no lugar do idle) Pião: base baixa e larga, mãos à frente para pegar, o peso balança de um lado
#                 para o outro como pião que está parando
#   spin          (assinatura do Pião, "GIROU") torce o tronco, cruza as pernas no giro com os braços abertos, aterrissa
#                 na outra base (troca a perna da frente) e volta, levantando poeira
#   mare_idle     (no lugar do idle) Maré: guarda alta de muay thai, calcanhar da frente leve, o corpo sobe e desce no
#                 ritmo e a trança balança
#   tide          (assinatura da Maré, "JÁ SAIU") recua deslizando (a maré baixa), segura longe e volta (a maré sobe)
#   bento_idle    (no lugar do idle) Bento: o muro inclinado, mão da frente baixa e comprida medindo a distância, a de
#                 trás embaixo do queixo; respira devagar (os ombros sobem 1 px)
#   bento_victory (no lugar do victory) "segunda eu pego no cais": baixa a guarda e toca a fita na sobrancelha (o
#                 cumprimento do cais), sem pular
#   stand_firm    (assinatura do Bento, "NÃO CAIU") recebe o soco de guarda fechada, a cabeça vira 1 quadro, os pés
#                 não saem do lugar; balança a cabeça devagar e volta a guarda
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

# ================================================================== CADEADO (opp_mun_1, escala 1,08)
WC = ["opp_mun_1"]
GC = P(hf=[13.5, -65], hb=[10, -63], pf=[0.3, 1], pb=[0.2, 1], shoeb="ball", gkf="up", gkb="up")
R["cad_idle"] = anim(4, 6.0, [
    KP(0, GC),
    KP(1, P(GC, hip=[0, -38.5], top=[2, -62.5], head=[5, -72.5], hf=[13.5, -66], hb=[10, -64], shoef="ball")),
    KP(2, P(GC, hip=[0, -36], top=[2, -60], head=[5, -70], hf=[13.5, -64.5], hb=[10, -62.5])),
    KP(3, GC),
], WC, "Cadeado (substitui o idle do rig): guarda FECHADA, luvas coladas nas bochechas e cotovelos no corpo; quica curto na ponta dos pés.",
    loop=True, rename="idle")
LOCK = P(GC, hf=[14, -70], hb=[13.5, -69.5], pf=[0.6, 1], pb=[0.5, 1], gkf="up", gkb="up", far_glove_front=True)
R["padlock"] = anim(6, 6.0, [
    KP(0, GC),
    KP(1, P(LOCK, top=[1.5, -61], head=[4.5, -71])),
    KP(2, P(LOCK, top=[1, -61], head=[4, -71], hip=[-0.5, -37])),
    KP(3, P(LOCK, top=[1, -61], head=[4.5, -71], hf=[13, -63], gkf="diag")),
    KP(4, P(LOCK, top=[1.5, -61], head=[4.5, -71])),
    KP(5, GC),
], WC, "Cadeado (assinatura, TRANCOU / LEU O CONTRA): junta as duas luvas na frente do rosto como um cadeado fechando (pico = quadro 2), segura, espia por cima da luva da frente e tranca de novo.",
    peak_frame=2)

# ================================================================== PIÃO (opp_mun_2, escala 1,04)
WP = ["opp_mun_2"]
GP = P(hf=[21, -50], hb=[15, -54], pf=[0.5, 1], pb=[0.3, 1], kf=[1, 0.2], kb=[1, 0.2])
R["piao_idle"] = anim(4, 4.0, [
    KP(0, GP),
    KP(1, P(GP, hip=[1, -37], top=[3.5, -61], head=[6.5, -71], hf=[22, -50], hb=[16, -54])),
    KP(2, P(GP, hip=[0, -36], top=[2, -60], head=[5, -70])),
    KP(3, P(GP, hip=[-1, -37], top=[0.5, -61], head=[3.5, -71], hf=[20, -50], hb=[14, -54])),
], WP, "Pião (substitui o idle do rig): base baixa e larga, mãos à frente prontas para pegar; o peso balança de um lado para o outro, como pião que está parando.",
    loop=True, rename="idle")
R["spin"] = anim(6, 8.0, [
    KP(0, GP),
    KP(1, P(GP, top=[-1, -60], head=[2, -70], tw=-1.5, hf=[12, -56], hb=[4, -58], hrot=-6.0)),
    KP(2, P(GP, top=[2, -61], head=[4, -71], toef=[8, -1], toeb=[4, -1], shoef="ball", shoeb="ball", tw=2.5,
            hf=[26, -60], hb=[-10, -57], pb=[-1, 0.2], hrot=4.0, fx="poeira:6,-1;poeira:-4,-1")),
    KP(3, P(GP, legs_swap=True, toef=[-4, -1], toeb=[17, -1], tw=1.5, hf=[22, -54], hb=[18, -57], fx="poeira:14,-1")),
    KP(4, P(GP, tw=0.6, hip=[0, -36], top=[3, -60], head=[6, -70])),
    KP(5, GP),
], WP, "Pião (assinatura, GIROU / SAIU DA CHAVE): torce o tronco, gira com as pernas cruzadas e os braços abertos (poeira), aterrissa na outra base (pico = quadro 3) e volta.",
    peak_frame=3)

# ================================================================== MARÉ (opp_mun_3, escala 1,12)
WM = ["opp_mun_3"]
GM = P(hf=[16, -64.5], hb=[10.5, -66], pf=[0.2, 1], pb=[0.1, 1], shoef="ball", toef=[14, -1], toeb=[-4, -1])
R["mare_idle"] = anim(4, 4.0, [
    KP(0, P(GM, bsw=0.0)),
    KP(1, P(GM, hip=[0, -38], top=[2, -62], head=[5, -72], hf=[16, -65.5], hb=[10.5, -67], bsw=-1.5)),
    KP(2, P(GM, bsw=0.5)),
    KP(3, P(GM, hip=[0, -36.5], top=[2, -60.5], head=[5, -70.5], bsw=1.5)),
], WM, "Maré (substitui o idle do rig): guarda alta de muay thai, calcanhar da frente leve; o corpo sobe e desce no ritmo e a trança balança.",
    loop=True, rename="idle")
def mx(dx, **o):
    p = P(GM, hip=[dx, -37], top=[dx - 1.5, -61], head=[dx + 1, -71], toef=[14 + dx, -1], toeb=[-4 + dx, -1],
          hf=[14 + dx, -63], hb=[8 + dx, -65])
    p.update(o)
    return p
R["tide"] = anim(6, 6.0, [
    KP(0, P(GM, bsw=0.0)),
    KP(1, mx(-5, bsw=2.0, shoeb="ball")),
    KP(2, mx(-8, bsw=3.0, shoef="ball")),
    KP(3, mx(-8, bsw=2.0, shoef="flat", top=[-8, -61.5], head=[-5.5, -71.5])),
    KP(4, mx(-3, bsw=-2.0, shoef="ball")),
    KP(5, P(GM, bsw=-1.0)),
], WM, "Maré (assinatura, JÁ SAIU / ESCAPOU!): recua deslizando (a maré baixa), segura longe (pico = quadro 3) e volta para a guarda (a maré sobe), a trança atrasada no balanço.",
    peak_frame=3)

# ================================================================== BENTO (opp_mun_champ, escala 1,15)
WB = ["opp_mun_champ"]
# o muro inclinado (a guarda da amostra v3 aprovada: mão da frente em 33,-54 e a de trás em 31,-65 a partir do pivô)
GB = P(hip=[-3, -37], top=[6, -60], head=[12, -70], hrot=6.0, hf=[28.7, -47], hb=[27, -56.5], pf=[0.1, 1], pb=[-0.2, 1],
       kf=[1, -0.1], kb=[1, 0.1], toef=[13, -1], toeb=[-5, -1])
R["bento_idle"] = anim(4, 3.0, [
    KP(0, GB),
    KP(1, P(GB, top=[6, -61], head=[12, -71], hf=[28.7, -48], hb=[27, -57.5])),
    KP(2, P(GB, top=[6, -61], head=[12, -71], hf=[28.7, -48], hb=[27, -57.5])),
    KP(3, GB),
], WB, "Bento (substitui o idle do rig): o muro inclinado. Mão da frente baixa e comprida medindo a distância, a de trás embaixo do queixo; respira devagar (os ombros sobem 1 px).",
    loop=True, rename="idle")
VB = P(GB, top=[5, -61], head=[11, -72], hrot=0.0, hf=[17, -31], hb=[20, -45], pf=[0.2, 1], pb=[-0.3, 1])
R["bento_victory"] = anim(4, 3.0, [
    KP(0, VB),
    KP(1, P(VB, hb=[21, -63], pb=[-0.6, 0.6], gkb="up")),
    KP(2, P(VB, hb=[21, -63], pb=[-0.6, 0.6], gkb="up", hrot=8.0, head=[12, -71])),
    KP(3, VB),
], WB, "Bento vence (substitui o victory do rig): 'segunda eu pego no cais'. Não pula nem ergue os braços: baixa a guarda, toca a fita da mão na sobrancelha (o cumprimento do cais) e acena com a cabeça.",
    loop=True, rename="victory")
FB = P(GB, hf=[25, -52], hb=[23, -60])
R["stand_firm"] = anim(6, 6.0, [
    KP(0, GB),
    KP(1, P(FB, top=[4, -60], head=[9, -69], hrot=-10.0, face="pain")),
    KP(2, P(FB, top=[5, -60], head=[11, -70], hrot=2.0)),
    KP(3, P(FB, head=[12, -70], hrot=9.0)),
    KP(4, P(FB, head=[12, -70], hrot=-3.0)),
    KP(5, GB),
], WB, "Bento (assinatura, NÃO CAIU / AGUENTOU!): recebe o soco de guarda fechada, a cabeça vira 1 quadro e os pés não saem do lugar (pico = quadro 2: 'nem mexeu'); balança a cabeça devagar e volta ao muro.",
    peak_frame=2)

dados = {"_sobre": "Fase 9b: poses da liga mundial (rig comum; make_golpes_jogador.gd só expande, make_sprites_elenco.gd modo mundial desenha com mundial_lib.gd). 'rename' = nome da ação no manifest. Gerado por tools/art/poses_9b.py.",
         "moves": {}, "reactions": R}
json.dump(dados, open(os.path.join(AQUI, "golpes_9b_adv.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: golpes_9b_adv.json (%d reações)" % len(R))
