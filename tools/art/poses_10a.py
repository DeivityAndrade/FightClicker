# Fase 10a (Artista de Personagens): poses de LUTA dos vilões da chave mundial -> tools/art/golpes_10a_adv.json. Mesmo
# formato do poses_9b.py: as poses são DADOS (quadros-chave), o rig comum (make_sprites_elenco.gd, modo "viloes10a")
# desenha com o corpo de tools/art/viloes10a_lib.gd (portado da amostra aprovada). Rodar: python tools/art/poses_10a.py
#   magno_idle    (no lugar do idle) Magno: reto, na ponta dos pés, queixo erguido, guarda alta e solta; balança de leve
#                 e a cauda da casaca vai atrás
#   nonato_idle   (no lugar do idle) Nonato: guarda à moda antiga, o braço da frente esticado MEDINDO (vai e volta 1 px), o
#                 punho de trás no queixo; respira devagar
#   nonato_victory (no lugar do victory) "luta pontual": baixa a guarda, a luva de trás nas costas, a da frente sobe à
#                 altura do rosto (o cumprimento antigo) e ele acena com a cabeça; sem pular
#   glow          Nonato BRILHANTE (rounds 1 e 2, adv_brilho): a guarda com o corpo meio transparente, 1 tom acima, halo
#                 maior; o halo "respira" (pontilhado anda) — para a tela trocar o idle enquanto a guarda vale
#   pass_through  (assinatura do Nonato, "ATRAVESSOU") o soco passa por dentro: o corpo ondula na altura do peito e um anel
#                 frio atravessa; ele nem pisca (pico = quadro 1)
#   glow_off      "O BRILHO APAGOU": o brilho falha 2 vezes, faíscas frias caem, ele olha a luva da frente (de novo de
#                 carne e osso, ou quase) e volta à guarda sólida
# As folhas grandes do Magno (aviso, sumiço, vitória com a cartola, entrada, momento) e o coelho ficam no
# make_sprites_fase10a.gd (quadro 128x136: a cartola não cabe no 112x104 quando sobe).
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

# ================================================================== MAGNO (night_w1, escala 1,14)
WG = ["night_w1"]
# a guarda da amostra aprovada (mãos 20,-67 / 13,-76 depois da escala)
GG = P(hf=[17.5, -58.8], hb=[11.4, -66.7], pf=[-0.4, 1], tail_sw=0.0)
R["magno_idle"] = anim(4, 5.0, [
    KP(0, GG),
    KP(1, P(GG, hip=[0, -38], top=[2, -62], head=[5, -72], hf=[17.5, -59.6], hb=[11.4, -67.4], shoef="ball", tail_sw=0.8)),
    KP(2, P(GG, hip=[0, -36.5], top=[2, -60.5], head=[5, -70.5], tail_sw=1.4)),
    KP(3, P(GG, hf=[17.8, -58.6], tail_sw=0.4)),
], WG, "Magno (substitui o idle do rig): reto, na ponta dos pés, queixo erguido, guarda alta e solta; sobe e desce de leve e a cauda da casaca vai atrás.",
    loop=True, rename="idle")

# ================================================================== NONATO (night_w2, escala 1,1)
WN = ["night_w2"]
# a guarda à moda antiga da amostra (mãos 26,-66 / 14,-73 depois da escala)
GN = P(hf=[23.6, -60], hb=[12.7, -66.4], pf=[-0.2, 1])
R["nonato_idle"] = anim(4, 3.0, [
    KP(0, GN),
    KP(1, P(GN, hf=[25, -60.2])),
    KP(2, P(GN, top=[2, -62], head=[5, -72], hf=[24.4, -61], hb=[12.7, -67.2])),
    KP(3, P(GN, hf=[23, -59.8])),
], WN, "Nonato (substitui o idle do rig): guarda alta à moda antiga, o braço da frente esticado MEDINDO (vai e volta), o punho de trás no queixo; respira devagar (o peito sobe 1 px).",
    loop=True, rename="idle")
VN = P(GN, top=[2, -62], head=[6, -73], hf=[19, -75], hb=[-4, -42], pb=[-1, 0.2], gkf="up")
R["nonato_victory"] = anim(4, 3.0, [
    KP(0, P(VN, hf=[18, -55])),
    KP(1, VN),
    KP(2, P(VN, head=[7, -71.5], hrot=10.0)),
    KP(3, VN),
], WN, "Nonato vence (substitui o victory do rig): 'luta pontual'. Não pula: baixa a guarda, põe a luva de trás nas costas, ergue a da frente até o rosto (o cumprimento antigo) e acena com a cabeça.",
    loop=True, rename="victory")
R["glow"] = anim(4, 4.0, [
    KP(0, P(GN, glow=1.0, ph=0.0)),
    KP(1, P(GN, hf=[25, -60.2], glow=1.0, ph=1.0)),
    KP(2, P(GN, top=[2, -62], head=[5, -72], hf=[24.4, -61], hb=[12.7, -67.2], glow=1.0, ph=2.0)),
    KP(3, P(GN, hf=[23, -59.8], glow=1.0, ph=3.0)),
], WN, "Nonato BRILHANTE (adv_brilho, rounds 1 e 2): a mesma guarda do idle com o corpo meio transparente, 1 tom acima, os pés somem um pouco e o halo maior respira. Para a tela usar no lugar do idle enquanto a guarda vale.",
    loop=True)
R["pass_through"] = anim(5, 10.0, [
    KP(0, P(GN, glow=1.0)),
    KP(1, P(GN, glow=1.0, wave=3.0, wave_y=-55.0, hrot=-3.0)),
    KP(2, P(GN, glow=1.0, wave=2.0, wave_y=-55.0, hrot=-2.0)),
    KP(3, P(GN, glow=1.0, wave=1.0, wave_y=-55.0)),
    KP(4, P(GN, glow=1.0)),
], WN, "Nonato (assinatura, ATRAVESSOU): o soco passa por dentro dele; o corpo brilhante ondula na altura do peito e um anel frio atravessa (pico = quadro 1). Ele nem pisca: os pés não saem do lugar.",
    peak_frame=1)
R["glow_off"] = anim(6, 8.0, [
    KP(0, P(GN, glow=1.0)),
    KP(1, P(GN, glow=0.15, sparks=1.0)),
    KP(2, P(GN, glow=0.8)),
    KP(3, P(GN, glow=0.0, sparks=1.0, head=[6, -70], hrot=14.0, hf=[21, -57])),
    KP(4, P(GN, glow=0.0, sparks=0.6, head=[6, -70], hrot=12.0, hf=[21, -57])),
    KP(5, GN),
], WN, "Nonato, O BRILHO APAGOU (fim da guarda): o brilho falha duas vezes, faíscas frias caem, ele olha a luva da frente (sólida de novo) e volta à guarda. O último quadro = idle[0] (sólido).",
    peak_frame=3)

dados = {"_sobre": "Fase 10a: poses dos vilões da chave mundial (rig comum; make_golpes_jogador.gd só expande, make_sprites_elenco.gd modo viloes10a desenha com viloes10a_lib.gd). 'rename' = nome da ação no manifest. Gerado por tools/art/poses_10a.py.",
         "moves": {}, "reactions": R}
json.dump(dados, open(os.path.join(AQUI, "golpes_10a_adv.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: golpes_10a_adv.json (%d reações)" % len(R))
