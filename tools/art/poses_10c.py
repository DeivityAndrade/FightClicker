# Fase 10c1 (Artista de Personagens): poses do VISITANTE (night_final; folhas night_w4_*) -> tools/art/poses_10c.json.
# As poses são DADOS (quadros-chave autorais); tools/art/make_sprites_fase10c.gd interpola e desenha com o corpo de
# tools/art/viloes10c_lib.gd (o corpo da amostra aprovada, make_amostra_fase10b.gd seção B). Rodar: python -I tools/art/poses_10c.py
# Espaço do QUADRO 128x136 (pivô entre os pés, na sola; virado à DIREITA; y negativo para cima): as mesmas unidades do
# VIS_BASE da amostra, sem escala extra. Mesmos nomes, quadros e fps das folhas do night_w3 (Cornélio) para as ações do
# rig e as reações; as folhas novas são as do storyboard (docs/fases/fase10c1-storyboard.md §2.4, §3.3, §4.5).
#
# O tronco manda: C(hip, top, ...) calcula ombros e cabeça pela inclinação do tronco (o pescoço comprido de borracha tem
# sempre o mesmo comprimento; a cabeça gira junto com o tronco + "hr" de giro próprio). Braço 31,4 px, perna 42 px.
import json, os, copy, math

AQUI = os.path.dirname(os.path.abspath(__file__))

# guarda da amostra aprovada (VIS_BASE + as luvas da visitante_guarda)
HIP0, TOP0 = (0, -44), (1, -71)
OFF_SF, OFF_SB, OFF_HD = (2, 3), (-3, 2), (4, -18)   # top -> ombro da frente / de trás / cabeça (na guarda)
BASE = {"hip": [0, -44], "top": [1, -71], "head": [5, -89], "hrot": 0.0, "sf": [3, -68], "sb": [-2, -69],
        "hf": [24, -70], "hb": [16, -78], "toef": [17, -1], "toeb": [-6, -1], "kf": [1.0, 0.1], "kb": [1.0, 0.1],
        "pf": [0.4, 1.0], "pb": [0.3, 1.0], "shoef": "flat", "shoeb": "flat", "face": "normal", "gkf": "", "gkb": "",
        "far_glove_front": False, "head_mode": "mask", "hat": "head", "hat_off": [0, 0], "hat_rot": 0.0, "hat_pos": [0, 0],
        "rings": 0, "mask_hand": "", "mask_off": [0, 6], "mask_rot": 0.0}
ANG0 = math.degrees(math.atan2(TOP0[0] - HIP0[0], -(TOP0[1] - HIP0[1])))


def rot(v, deg):
    a = math.radians(deg)
    return [v[0] * math.cos(a) - v[1] * math.sin(a), v[0] * math.sin(a) + v[1] * math.cos(a)]


def P(base=None, **o):
    """Copia a pose e aplica o que mudou. Se mexeu no hip/top e não deu ombros/cabeça, eles vêm do tronco."""
    b = base if base is not None else BASE
    d = copy.deepcopy(b)
    for k, v in o.items():
        if k == "hr":
            continue
        d[k] = list(v) if isinstance(v, tuple) else v
    hr = float(o.get("hr", b.get("_hr", 0.0)))
    d["_hr"] = hr
    if "hip" in o or "top" in o or "hr" in o:
        hip, top = d["hip"], d["top"]
        lean = math.degrees(math.atan2(top[0] - hip[0], -(top[1] - hip[1]))) - ANG0
        for key, off in (("sf", OFF_SF), ("sb", OFF_SB), ("head", OFF_HD)):
            if key not in o:
                r = rot(off, lean)
                d[key] = [round(top[0] + r[0], 2), round(top[1] + r[1], 2)]
        if "hrot" not in o:
            d["hrot"] = round(lean + hr, 2)
    return d


def K(at, pose, ease="inout", hold=0):
    k = copy.deepcopy(pose)
    k["at"] = at
    k["ease"] = ease
    if hold:
        k["hold"] = hold
    return k


def anim(n, fps, keys, ideia, fr=None, **extra):
    g = {"_ideia": ideia, "n": n, "fps": fps, "keys": keys}
    if fr:
        g["fr"] = {str(k): v for k, v in fr.items()}
    g.update(extra)
    return g


G = P()
R = {}

# ================================================================================ AÇÕES DO RIG
R["idle"] = anim(4, 3.5, [
    K(0, G),
    K(1, P(G, top=(1, -70.5), hf=(24, -69.5), hb=(16, -77.5))),
    K(2, P(G, hip=(0, -43.6), top=(1, -70.2), hf=(24.4, -69.4), hb=(16.2, -77.2))),
    K(3, P(G, top=(1, -70.6), hf=(24.2, -69.8))),
], "Guarda da amostra aprovada: comprido e reto demais (quem imita gente não relaxa), luvas de borracha de 3 dedos altas; respira devagar (o peito sobe menos de 1 px), a antena balança junto.",
    loop=True)

JB0 = P(G, top=(0, -71), hf=(19, -72), hb=(15, -78))
JB1 = P(G, hip=(2, -44), top=(6, -71), hf=(38, -72), hb=(16, -77), shoeb="ball", toeb=(-6, -1), pf=(0.3, 1.0))
R["jab"] = anim(4, 13.5, [
    K(0, JB0), K(1, JB1, ease="out"), K(2, P(JB1, top=(4, -71), hf=(33, -72))), K(3, G),
], "Jab certinho de manual: recolhe a luva, estica o braço da frente inteiro com o ombro junto (o tronco avança 5 px, o calcanhar de trás sobe), volta.",
    hit_frame=1)

HV0 = P(G, hip=(-2, -44), top=(-3, -71), hb=(-8, -76), hf=(21, -73), pb=(-0.6, 1.0))
HV1 = P(G, hip=(0, -44), top=(3, -71), hb=(14, -81), hf=(22, -68), pb=(0.2, 1.0))
HV2 = P(G, hip=(4, -43), top=(11, -70), hr=4.0, hb=(37, -75), hf=(20, -62), toeb=(-3, -1), shoeb="ball", pb=(0.3, 1.0),
        gkf="diagdown")
R["heavy"] = anim(5, 11.5, [
    K(0, HV0), K(1, HV1, ease="in"), K(2, HV2, ease="out"),
    K(3, P(HV2, top=(9, -70.5), hb=(34, -75))), K(4, G),
], "Direto de trás (o golpe forte): arma o ombro de trás para trás, gira o quadril, o pé de trás empurra na ponta e o corpo inteiro avança atrás da luva; passa um pouco do alvo e volta.",
    hit_frame=2, hit_on="hand_back")

HT1 = P(G, hip=(-2, -44), top=(-4, -70), hr=-8.0, hf=(20, -78), hb=(12, -82), hat_off=(0, -2), hat_rot=-6.0)
R["hit"] = anim(3, 11.5, [
    K(0, P(G, top=(-1, -71), hr=-3.0)), K(1, HT1, ease="out"), K(2, P(HT1, top=(-2, -70.5), hr=-4.0, hat_off=(0, -1), hat_rot=-2.0)),
], "Leva o golpe: a cabeça vai para trás no pescoço de borracha, o chapéu dá um pulinho, as luvas abrem.")

DG1 = P(G, hip=(-3, -43), top=(-8, -69), hr=-4.0, hf=(16, -76), hb=(8, -80), toeb=(-7, -1))
R["dodge"] = anim(4, 13.5, [
    K(0, P(G, hip=(-1, -44), top=(-3, -70.5))), K(1, DG1, ease="out"), K(2, P(DG1, top=(-7, -69.5))), K(3, G),
], "Esquiva: joga o tronco comprido para trás sem tirar os pés (o pescoço vai junto, como uma vara), a guarda sobe para o rosto.")

BL1 = P(G, top=(1, -70), hr=10.0, hf=(20, -84), hb=(17, -86), gkf="up", gkb="up", far_glove_front=True, pf=(0.2, 1.0), pb=(0.2, 1.0))
R["block"] = anim(3, 11.5, [
    K(0, P(BL1, hf=(22, -80), hb=(17, -80))), K(1, BL1, ease="out"), K(2, P(BL1, hf=(20, -83), hb=(17, -85))),
], "Bloqueio: as duas luvas de 3 dedos na frente da máscara, o queixo de borracha enterrado.")

TI = P(G, hip=(0, -43), top=(3, -67), hr=10.0, hf=(22, -56), hb=(12, -58), gkf="diagdown", gkb="diagdown")
R["tired"] = anim(4, 5.5, [
    K(0, TI), K(1, P(TI, top=(3, -66.4), hf=(22, -55.4))), K(2, P(TI, top=(3, -66), hf=(22, -55), hat_off=(0, 1))),
    K(3, P(TI, top=(3, -66.6))),
], "Cansado: a fantasia murcha um pouco (o tronco desce, os ombros caem), as luvas pesam, a cabeça pende no pescoço comprido. O sorriso da máscara continua o mesmo (é a graça).",
    loop=True)

VI0 = P(G, top=(1, -72), hr=-6.0, hf=(10, -97), hb=(-6, -96), gkf="up", gkb="up", pf=(0.6, 0.6), pb=(-0.4, 0.8))
R["victory"] = anim(4, 4.0, [
    K(0, VI0), K(1, P(VI0, top=(-1, -72), hr=-10.0, hf=(8, -98), hb=(-8, -95), hat_off=(0, -3))),
    K(2, P(VI0, hat_off=(0, -1))), K(3, P(VI0, top=(3, -72), hr=-2.0, hf=(12, -97), hb=(-4, -97))),
], "Vence: as duas luvas para cima e balança de um lado para o outro como um boneco de posto; o chapéu pula na antena.",
    loop=True)

# K.O.: cai de COSTAS. 0 = o impacto (a máscara já se solta: "slip"), 1 = os joelhos cedem e ele tomba (a máscara voa:
# rosto verde, o chapéu no ar), 2 = bate no chão, 3-4 = deitado zonzo (o 3º quadro em diante, sem máscara).
KO0 = P(G, hip=(-2, -44), top=(-5, -71), hr=-12.0, hf=(18, -82), hb=(6, -86), head_mode="slip", hat_off=(-1, -6), hat_rot=-20.0,
        gkf="up", gkb="up")
KO1 = P(G, hip=(-6, -31), top=(-14, -56), hr=-14.0, toef=(16, -1), toeb=(-4, -1), kf=(1.0, -0.3), kb=(1.0, -0.3),
        hf=(6, -64), hb=(-22, -58), head_mode="et", hat="fly", hat_pos=(-16, -104), hat_rot=-60.0, gkf="up", gkb="side")
LY = P(G, hip=(14, -12), top=(-13, -16), head=(-33, -14), hrot=-86.0, sf=(-12, -19), sb=(-14, -12),
       toef=(44, -2), toeb=(38, -1), kf=(0.2, -1.0), kb=(0.2, -1.0), shoef="up", shoeb="up",
       hf=(-4, -6), hb=(-28, -3), pf=(0.0, -1.0), pb=(0.0, 1.0), gkf="diagdown", gkb="diagdown",
       head_mode="et", face="zonzo", hat="fly", hat_pos=(-52, -1), hat_rot=-8.0)
KO2 = P(LY, hip=(12, -14), top=(-13, -19), head=(-33, -18), hrot=-80.0, sf=(-12, -22), sb=(-14, -15), hf=(-2, -12), hb=(-28, -8),
        toef=(42, -8), toeb=(36, -4), hat_pos=(-46, -22), hat_rot=-90.0, face="normal")
R["ko"] = anim(5, 9.5, [
    K(0, KO0), K(1, KO1, ease="in"), K(2, KO2, ease="in"), K(3, P(LY, hat_pos=(-51, -3), hat_rot=-20.0)), K(4, LY),
], "K.O. de costas: o impacto solta a máscara (0), os joelhos cedem e ele tomba para trás com o chapéu no ar (1: a máscara já saiu, a camada mascara_solta voa), bate no chão (2) e fica deitado com o ROSTO VERDE para cima, o olho amarelo zonzo; o chapéu cai ao lado da cabeça.",
    hold_last=True, mask_off_frame=1)

# ================================================================================ REAÇÕES (as 17 dos lutadores da chave)
HH1 = P(G, hip=(-2, -44), top=(-4, -70.5), hr=-14.0, hf=(20, -80), hb=(10, -84), hat_off=(-1, -4), hat_rot=-14.0)
R["hit_head"] = anim(7, 14.0, [
    K(0, G), K(1, HH1, ease="out"), K(2, P(HH1, top=(-5, -70.5), hr=-18.0, hat_off=(-1, -5), hat_rot=-18.0)),
    K(3, P(HH1, top=(-3, -70.8), hr=-8.0, hat_off=(0, -2), hat_rot=-6.0)),
    K(4, P(G, top=(0, -71), hr=-2.0, hat_off=(0, -1))), K(6, G),
], "Soco na cabeça: o queixo sobe, a cabeça vai para trás no pescoço comprido e o chapéu pula na antena; volta à guarda.")

HB1 = P(G, hip=(-3, -43), top=(4, -67), hr=12.0, hf=(16, -56), hb=(10, -54), gkf="diagdown", gkb="diagdown", rings=1, hat_off=(0, -3))
R["hit_body"] = anim(7, 14.0, [
    K(0, G), K(1, HB1, ease="out"), K(2, P(HB1, top=(5, -66), hr=14.0, rings=2, hat_off=(0, -1))),
    K(3, P(HB1, top=(5, -66.5), rings=0, hat_off=(0, 0))),
    K(5, P(G, top=(2, -70), hr=4.0)), K(6, G),
], "Soco no corpo: dobra sobre a barriga de borracha (que faz a onda), as luvas descem para a barriga; levanta devagar.")

HL1 = P(G, hip=(1, -38), top=(3, -65), hr=6.0, toef=(16, -1), kf=(1.0, -0.2), hf=(26, -64), hb=(16, -70))
R["hit_leg"] = anim(7, 14.0, [
    K(0, G), K(1, HL1, ease="out"), K(2, P(HL1, hip=(1, -37), top=(3, -64))), K(3, HL1),
    K(5, P(G, hip=(0, -42), top=(1, -69))), K(6, G),
], "Chute na perna: o joelho da frente cede, ele afunda (a perna comprida dobra como borracha) e volta.")

HU1 = P(G, hip=(-1, -45), top=(-2, -72), hr=-24.0, shoef="ball", hf=(18, -82), hb=(8, -86), hat_off=(-1, -6), hat_rot=-16.0)
R["hit_up"] = anim(7, 14.0, [
    K(0, G), K(1, HU1, ease="out"), K(2, P(HU1, hr=-28.0, hat_off=(-2, -9), hat_rot=-24.0)), K(3, P(HU1, hat_off=(-1, -4), hat_rot=-10.0)),
    K(4, P(G, top=(0, -72), hr=-8.0, hat_off=(0, -1))), K(6, G),
], "Gancho por baixo: o queixo sobe, ele sobe na ponta do sapato e o chapéu salta pela antena e cai de volta.")

HS1 = P(G, hip=(-3, -44), top=(-6, -70), hr=-26.0, hf=(20, -82), hb=(-14, -72), pb=(0.4, 1.0), hat_rot=-20.0, hat_off=(-2, -3))
HS2 = P(G, hip=(-5, -42), top=(-4, -68), hr=18.0, hf=(16, -60), hb=(-12, -54), hat_rot=-12.0, hat_off=(-1, -1))
R["hit_spin"] = anim(8, 12.0, [
    K(0, G), K(1, HS1, ease="out"), K(2, P(HS1, hr=-32.0)), K(3, HS2), K(4, P(HS2, top=(-2, -69), hr=10.0)),
    K(5, P(HS2, hip=(-3, -43), top=(0, -70), hr=6.0)), K(7, G),
], "Golpe giratório: a cabeça roda no pescoço, os braços abrem, ele cambaleia de lado com o chapéu torto e se acha de novo.")

CL = P(G, hip=(0, -43), top=(6, -69), hr=8.0, hf=(26, -66), hb=(22, -68), pb=(-0.3, 1.0), gkf="diagdown", gkb="diagdown")
R["hit_clinch"] = anim(6, 14.0, [
    K(0, CL), K(1, P(CL, top=(3, -70), hr=-4.0), ease="out"), K(2, P(CL, top=(2, -70), hr=-8.0)),
    K(3, P(CL, top=(4, -69.5), hr=2.0)), K(5, CL),
], "Leva o golpe no clinch: agarrado, a cabeça dá o tranco para trás e volta.")

HC = P(CL, hip=(1, -42), top=(9, -67), hr=14.0, hf=(28, -64), hb=(25, -66))
R["held_clinch"] = anim(9, 12.0, [
    K(0, CL), K(1, HC), K(2, P(HC, top=(11, -66))), K(3, P(HC, top=(7, -67.5))),
    K(4, P(HC, hip=(1, -39), top=(10, -63), hr=20.0)), K(5, P(HC, hip=(1, -38), top=(11, -62))),
    K(6, P(HC, hip=(1, -39), top=(8, -64))), K(7, HC), K(8, CL),
], "Preso no clinch: curvado sobre o vulto, as luvas agarrando, se debate (o tronco vai e volta) e é empurrado para baixo.")

# queda (knockdown) e levanta: senta e levanta (a máscara fica no lugar: ela só cai no K.O.)
SIT = P(G, hip=(-4, -12), top=(-6, -39), head=(-1, -57), hrot=6.0, sf=(-4, -36), sb=(-9, -37),
        toef=(30, -2), toeb=(22, -1), kf=(0.3, -1.0), kb=(0.3, -1.0), shoef="flat", shoeb="flat",
        hf=(14, -22), hb=(-20, -10), pf=(0.2, 1.0), pb=(-0.6, 1.0), gkf="diagdown", gkb="diagdown")
FA1 = P(G, hip=(-4, -32), top=(-10, -58), hr=-6.0, toef=(16, -1), toeb=(-4, -1), kf=(1.0, -0.4), kb=(1.0, -0.4),
        hf=(10, -62), hb=(-16, -54), gkf="up")
UP1 = P(G, hip=(2, -24), top=(12, -48), hr=16.0, toef=(22, -1), toeb=(-6, -1), kf=(1.0, -0.5), kb=(1.0, -0.2),
        hf=(26, -26), hb=(10, -24), gkf="diagdown", gkb="diagdown")
UP2 = P(G, hip=(0, -38), top=(6, -64), hr=8.0, hf=(24, -56), hb=(12, -60))
R["fall"] = anim(9, 12.0, [
    K(0, P(KO0, head_mode="mask", hat_off=(-1, -3), hat_rot=-10.0)), K(1, FA1, ease="in"), K(2, P(FA1, hip=(-4, -22), top=(-8, -48))),
    K(3, P(SIT, hip=(-4, -10), top=(-7, -37), hat_off=(-1, -5), hat_rot=-16.0), ease="in"),
    K(4, P(SIT, hat_off=(0, -2), hat_rot=-8.0)), K(5, P(SIT, hrot=-4.0)), K(6, UP1), K(7, UP2), K(8, G),
], "Knockdown: tomba sentado (4 = no chão, o chapéu pula e volta torto), sacode a cabeça, apoia a luva no joelho e se levanta reto demais.",
    ground_frame=4)

R["fall_spin"] = anim(10, 12.0, [
    K(0, G), K(1, HS1, ease="out"), K(2, P(HS1, hr=-32.0)), K(3, HS2), K(4, FA1),
    K(5, P(SIT, hip=(-4, -10), top=(-7, -37), hat_off=(-1, -5), hat_rot=-16.0), ease="in"), K(6, P(SIT, hat_off=(0, -2), hat_rot=-8.0)),
    K(7, UP1), K(8, UP2), K(9, G),
], "Gira e cai: a cabeça roda, ele cambaleia, cai sentado (5 = no chão) e levanta.",
    ground_frame=5)

KB1 = P(G, hip=(-3, -44), top=(-7, -70), hr=-16.0, hf=(16, -78), hb=(2, -80), hat_off=(-2, -4), hat_rot=-14.0, head_mode="slip")
KB2 = P(G, hip=(0, -30), top=(-18, -50), hr=-30.0, toef=(24, -1), toeb=(6, -1), kf=(1.0, -0.6), kb=(1.0, -0.6),
        hf=(0, -60), hb=(-34, -52), head_mode="et", hat="fly", hat_pos=(-22, -100), hat_rot=-40.0, gkf="up", gkb="side")
R["ko_back"] = anim(7, 12.0, [
    K(0, P(G, top=(-2, -71), hr=-6.0, hat_off=(0, -2))), K(1, KB1), K(2, KB2, ease="in"), K(3, P(KO2, hat_pos=(-40, -60), hat_rot=-70.0), ease="in"),
    K(4, P(LY, face="normal", hat_pos=(-48, -24), hat_rot=-100.0)), K(5, P(LY, hat_pos=(-51, -4), hat_rot=-30.0)), K(6, LY),
], "K.O. para trás: tomba de costas como uma vara (a máscara solta no 1, voa no 2), bate no chão (4) e fica de rosto verde para cima, zonzo; o chapéu cai ao lado.",
    ground_frame=4, mask_off_frame=2)

KN1 = P(G, hip=(2, -30), top=(8, -57), hr=6.0, toef=(16, -1), toeb=(-10, -1), kf=(1.0, 0.6), kb=(1.0, 0.6),
        hf=(22, -40), hb=(10, -36), gkf="diagdown", gkb="diagdown")
KN2 = P(G, hip=(0, -22), top=(8, -49), hr=8.0, toef=(-4, -2), toeb=(-14, -1), kf=(1.0, 0.0), kb=(1.0, 0.0), shoef="kneel", shoeb="kneel",
        hf=(20, -28), hb=(8, -26), gkf="diagdown", gkb="diagdown")
FD = P(G, hip=(-12, -12), top=(14, -16), head=(34, -13), hrot=86.0, sf=(12, -19), sb=(14, -12), toef=(-40, -5), toeb=(-44, -4),
       kf=(0.0, -1.0), kb=(0.0, -1.0), shoef="kneel", shoeb="kneel", hf=(36, -3), hb=(24, -2), gkf="diagdown", gkb="diagdown",
       head_mode="et", hat="fly", hat_pos=(50, -1), hat_rot=4.0)
R["ko_knees"] = anim(7, 9.0, [
    K(0, P(KO0, head_mode="mask", hat_off=(-1, -3), hat_rot=-8.0)), K(1, KN1, ease="in"), K(2, KN2, ease="in"),
    K(3, P(KN2, top=(10, -48), hr=14.0, hat_off=(1, -2), hat_rot=10.0)),
    K(4, P(KN2, hip=(-2, -18), top=(16, -34), hr=50.0, hf=(30, -12), hb=(18, -10), head_mode="et", hat="fly", hat_pos=(30, -66), hat_rot=30.0)),
    K(5, FD, ease="in"), K(6, P(FD, top=(14, -15.5), head=(34, -12.5))),
], "K.O. de joelhos: as pernas compridas cedem, cai de joelhos, balança e tomba de cara (5 = no chão); a máscara sai no tombo (4) e o chapéu rola para a frente.",
    ground_frame=5, mask_off_frame=4)

GB = P(LY, hip=(16, -12), top=(-10, -16), head=(-30, -15), hrot=-82.0, toef=(36, -18), toeb=(30, -12), kf=(0.6, -1.0), kb=(0.6, -1.0),
       shoef="flat", shoeb="flat", hf=(2, -32), hb=(-8, -30), gkf="up", gkb="up", face="normal", head_mode="mask",
       hat="fly", hat_pos=(-50, -1), hat_rot=-8.0)
R["ground_bottom_idle"] = anim(4, 5.0, [
    K(0, GB), K(1, P(GB, hf=(2, -33), hb=(-8, -31))), K(2, P(GB, top=(-10, -16.5), hf=(2, -32.5))), K(3, P(GB, hf=(2.5, -32))),
], "Por baixo no chão: de costas, os joelhos para cima e as luvas guardando a máscara; respira.",
    loop=True)
GH1 = P(GB, head=(-32, -13), hrot=-90.0, hf=(-2, -24), hb=(-12, -22))
R["ground_hit"] = anim(6, 14.0, [
    K(0, GB), K(1, GH1, ease="out"), K(2, P(GH1, head=(-33, -12))), K(3, GH1), K(5, GB),
], "Leva golpe no chão: a cabeça bate para trás, a guarda abre, volta.")
GP2 = P(GB, top=(-7, -18), head=(-27, -19), hrot=-74.0, hf=(16, -40), hb=(-6, -30), gkf="")
R["ground_punch"] = anim(7, 14.0, [
    K(0, GB), K(1, P(GB, hf=(-2, -28))), K(2, P(GP2, hf=(10, -38))), K(3, GP2, ease="out"), K(4, P(GP2, hf=(12, -38))), K(6, GB),
], "Soca por baixo: do chão, estica a luva para cima e para a frente (3 = contato).",
    hit_frame=3)
TP = P(GB, hf=(10, -14), hb=(-8, -28), gkf="diagdown")
R["tap_out"] = anim(8, 10.0, [
    K(0, GB), K(1, TP), K(2, P(TP, hf=(12, -3))), K(3, TP), K(4, P(TP, hf=(12, -3))), K(5, TP), K(6, P(TP, hf=(12, -3))), K(7, TP),
], "Desiste: de costas, bate a luva de 3 dedos no chão três vezes, educadíssimo.")

LM = P(G, hip=(-2, -42), top=(1, -68), hr=6.0, toef=(14, -1), kf=(1.0, 0.0), hf=(22, -62), hb=(12, -64), gkf="diagdown")
R["limp"] = anim(4, 4.0, [
    K(0, LM), K(1, P(LM, hip=(-3, -41), top=(0, -67))), K(2, P(LM, hip=(-2, -41.5), top=(1, -67.5), hf=(22, -61))), K(3, LM),
], "Mancando: o peso na perna de trás, a da frente só encosta, a guarda caída.",
    loop=True)
LH = P(LM, hip=(-3, -40), top=(2, -64), hr=14.0, hf=(18, -44), hb=(6, -46), gkb="diagdown")
R["limp_heavy"] = anim(4, 4.0, [
    K(0, LH), K(1, P(LH, hip=(-4, -39), top=(1, -63))), K(2, P(LH, hip=(-3, -39.5), top=(2, -63.5))), K(3, LH),
], "Mancando muito: curvado, as luvas penduradas, a cabeça pende no pescoço comprido.",
    loop=True)

# ================================================================================ ENTRADA E AS FOLHAS DO STORYBOARD
EN = P(G, top=(1, -72), hf=(13, -99), hb=(10, -60), gkf="up", pf=(0.8, 0.2), hat_off=(1, -4), hat_rot=-4.0)
R["entrance"] = anim(2, 3.0, [
    K(0, EN), K(1, P(EN, hf=(13, -100), hat_off=(1, -5), hat_rot=-8.0)),
], "Letreiro: de pé e reto, levanta o chapéu pela aba como um cavalheiro de filme antigo (a antena sobe junto com a copa... e fica).",
    loop=True)

# --- BORRACHA (storyboard §3): boing (2), mascara (1), arruma (1), murcha (1)
BO0 = P(G, hip=(-3, -44), top=(-7, -70), hr=-4.0, hf=(10, -96), hb=(-10, -92), pf=(-1.0, 0.0), pb=(-1.0, 0.2), gkb="up", gkf="up",
        hat_off=(1, -7), hat_rot=16.0, toef=(15, -1), toeb=(-8, -1), shoeb="ball", rings=1)
R["boing"] = anim(2, 6.5, [
    K(0, BO0), K(1, P(G, hip=(-1, -44), top=(-2, -71), hr=-2.0, hf=(20, -76), hb=(10, -82), hat_off=(0, -3), hat_rot=6.0, rings=2), ease="step"),
], "BOING! (o soco quica): o quadro da amostra aprovada. 0 = o impacto: a barriga de borracha faz ONDA em anéis no ponto do soco, o tronco cede para trás, os braços abrem e o chapéu pula 7 px na antena; 1 = volta (anéis menores, o chapéu descendo). Também é o quadro do ESCORREGOU! (sem o chapéu pular: a tela pode usar só o 1).",
    peak_frame=0)

R["mascara"] = anim(1, 1.0, [
    K(0, P(G, hip=(-2, -44), top=(-5, -70), head=(-3, -88), hrot=-14.0, head_mode="slip",
           hf=(-8, -79), hb=(16, -58), pf=(1.0, 0.3), pb=(0.2, 1.0), hat_off=(-3, -2), hat_rot=-18.0,
           toef=(13, -1), toeb=(-9, -1), shoef="ball")),
], "A MÁSCARA ESCORREGOU (o da amostra B3): o rosto pintado vai parar na nuca, aparece a PELE VERDE com o olho amarelo, e a luva da frente agarra a máscara pela nuca. Segurado 0,45 s.",
    hold_last=True)

R["arruma"] = anim(1, 1.0, [
    K(0, P(G, hip=(-1, -44), top=(-2, -71), head=(2, -89), hrot=-6.0, head_mode="torta",
           hb=(-4, -90), hf=(22, -70), pb=(1.0, 0.0), pf=(0.4, 1.0), gkb="side", hat_off=(-1, -1), hat_rot=-8.0,
           toef=(15, -1), toeb=(-7, -1))),
], "ARRUMA: puxa a máscara de volta pela nuca (a luva de trás atrás da cabeça, a da frente fica na guarda); ela ainda está torta, o queixo verde aparece embaixo. O próximo quadro é a guarda (a máscara no lugar).",
    hold_last=True)

R["murcha"] = anim(1, 1.0, [
    K(0, P(G, hip=(0, -42), top=(3, -64), hr=12.0, hf=(16, -50), hb=(8, -52), gkf="diagdown", gkb="diagdown", hat_off=(0, 1),
           pf=(0.2, 1.0), pb=(0.2, 1.0))),
], "MURCHA (opcional, no gongo do 1º round, 'fsss'): a fantasia perde o ar, os ombros caem, as luvas penduram e a cabeça pende no pescoço comprido.",
    hold_last=True)

# --- ENTRADA (storyboard §2): desce (2), gravata_aceno (3)
R["desce"] = anim(2, 4.0, [
    K(0, P(G, hip=(-1, -47), top=(1, -74), toef=(12, -1), toeb=(-12, -16), kb=(1.0, -0.3), shoeb="ball", hf=(16, -72), hb=(-16, -66),
           pb=(-0.5, 1.0), gkb="side")),
    K(1, P(G, hip=(0, -54), top=(2, -81), toef=(14, -8), toeb=(-6, -12), kf=(1.0, -0.6), kb=(1.0, -0.6), shoef="ball", shoeb="ball",
           hf=(12, -104), hb=(-14, -74), gkf="up", pf=(0.8, 0.0), hat_off=(0, -1)), ease="step"),
], "DESCE a escadinha: 0 = um pé no chão e o de trás ainda no degrau (a luva de trás no corrimão); 1 = o pulinho (os dois pés no ar, 6-8 px acima do chão) com a luva da frente segurando o chapéu. Serve também no ar, escorregando pelo cone de luz.")

GR0 = P(G, top=(1, -72), hf=(8, -73), hb=(4, -60), pf=(0.6, 1.0), pb=(0.6, 1.0), gkf="side", gkb="diagdown")
AC = P(G, top=(1, -72), hr=-4.0, hf=(-6, -98), ef=(12, -84), hb=(10, -60), gkf="up", pb=(0.6, 1.0))
R["gravata_aceno"] = anim(3, 5.0, [
    K(0, GR0), K(1, AC, ease="step"), K(2, P(AC, hf=(-10, -96), ef=(11, -84), hr=-2.0), ease="step"),
], "GRAVATA E ACENO: 0 = ajeita o nó da gravata (a luva da frente no nó, a de trás puxando a ponta); 1-2 = acena com a MÃO ERRADA: o cotovelo para a frente e a luva de 3 dedos virada PARA TRÁS, para ele mesmo (é a mania da ficha). Reusada na derrota do jogador e na subida da vitória.")

# --- A IDA EMBORA (storyboard §4): senta_mascara (2), sobe (2)
SM = P(SIT, head_mode="et", hat="fly", hat_pos=(-26, -1), hat_rot=-6.0, hr=0.0)
R["senta_mascara"] = anim(2, 2.5, [
    K(0, P(SM, top=(6, -38), hf=(25, -10), hb=(-12, -8), gkf="diagdown", pf=(0.4, -1.0),
           mask_hand="hf", mask_off=(5, 3), mask_rot=0.0)),
    K(1, P(SM, head=(-1, -57), hrot=-4.0, head_mode="torta", hf=(12, -62), hb=(-20, -10), gkf="up", pf=(0.6, 1.0)), ease="step"),
], "SENTA E PÕE A MÁSCARA: 0 = sentado no chão, rosto verde, estica a luva e pega a máscara caída (a máscara vai na mão: some a camada mascara_solta); 1 = enfia a máscara TORTA (o queixo verde aparece, o olho amarelo no buraco) e ajeita com a luva. O chapéu fica no chão ao lado.",
    hold_last=True)

SB = P(G, hip=(0, -47), top=(-1, -74), hr=-4.0, toef=(8, -1), toeb=(-6, -14), kb=(1.0, -0.4), shoeb="ball",
       hf=(-10, -62), hb=(-14, -60), pf=(-1.0, 0.6), pb=(-1.0, 0.6), gkf="side", gkb="side", head_mode="torta")
R["sobe"] = anim(2, 4.0, [
    K(0, SB),
    K(1, P(SB, hip=(-1, -55), top=(-2, -82), toef=(-6, -15), toeb=(8, -8), kf=(1.0, -0.5), kb=(1.0, 0.1), shoef="ball", shoeb="ball",
           hf=(-12, -70), hb=(-16, -68)), ease="step"),
], "SOBE a escadinha DE COSTAS (de frente para a plateia), a máscara torta: as duas luvas atrás no corrimão e um pé de cada vez para trás e para cima (0 = o pé de trás no degrau, 1 = troca de pé, o corpo 8 px mais alto). O topo é a pose gravata_aceno.")

dados = {"_sobre": "Fase 10c1: poses do Visitante (night_final, folhas night_w4_*). Gerado por tools/art/poses_10c.py; desenhado por tools/art/make_sprites_fase10c.gd com o corpo de tools/art/viloes10c_lib.gd.",
         "anims": R}
json.dump(dados, open(os.path.join(AQUI, "poses_10c.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: poses_10c.json (%d folhas)" % len(R))
