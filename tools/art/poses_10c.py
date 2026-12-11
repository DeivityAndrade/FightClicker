# Fase 10c (Artista de Personagens): poses do CAPITÃO NAUFRÁGIO (night_w4) -> tools/art/poses_10c.json.
# As poses são DADOS (quadros-chave autorais); tools/art/make_sprites_fase10c.gd interpola, põe o atraso (aba do casaco,
# tranças, pombo) e desenha com o corpo de tools/art/viloes10c_lib.gd. Rodar: python tools/art/poses_10c.py
# Espaço do corpo 1,0 (a lib multiplica por KS = 1,15): pivô entre os pés, virado à DIREITA, y negativo para cima.
# Mesmos nomes, quadros e fps das folhas do night_w3 (Cornélio) para as ações do rig e as reações; as folhas novas são as da
# passiva A MARÉ (tide_call, wave_rise, wave_break, low_tide), a entrada e a vela (sail).
# Regras de recorte (modo split): o CORPO cabe de x -48 a +106 e até 146 px de altura (unidades do quadro, já x1,15).
import json, os, copy

AQUI = os.path.dirname(os.path.abspath(__file__))


def A(pos, ang, **o):
    d = {"pos": list(pos), "ang": ang, "layer": "back", "hand": "hb", "crava": 1}
    d.update({k: (list(v) if isinstance(v, tuple) else v) for k, v in o.items()})
    return d


# âncora de pé no chão atrás dele, presa pela corrente enrolada no antebraço de trás (a guarda da amostra)
AN_G = A((-30, -40), 16.0, wrap=True, len=40)
# âncora parada atrás, para as reações no chão (ele larga a corrente; a ponta fica no chão)
AN_CH = A((-46, -40), 6.0, hand="none", end=(-14, -2), sag=2.0)

BASE = {"hip": [-2, -43], "top": [13, -80], "head": [25, -89], "hrot": 6.0, "sf": [15, -76], "sb": [4, -79],
        "hf": [41, -79], "hb": [-7, -52], "toef": [29, -1], "toeb": [-10, -1], "kf": [1.0, 0.1], "kb": [1.0, 0.35],
        "pf": [-0.4, 1.0], "pb": [-1.0, 0.3], "shoef": "flat", "shoeb": "ball", "face": "normal", "gkf": "", "gkb": "",
        "coat_sw": 1.0, "braid_sw": -1.0, "hem_add": 0.0, "waist_load": 1.0, "hat_off": [0, 0], "hat_rot": 0.0,
        "pombo": "pousado", "anchor": AN_G}


def P(base=None, **o):
    d = copy.deepcopy(base if base is not None else BASE)
    for k, v in o.items():
        d[k] = list(v) if isinstance(v, tuple) else v
    # tronco: se mexeu no top e não deu os ombros, os ombros andam junto
    if "top" in o and "sf" not in o:
        t0 = (base or BASE)["top"]
        dx, dy = d["top"][0] - t0[0], d["top"][1] - t0[1]
        d["sf"] = [(base or BASE)["sf"][0] + dx, (base or BASE)["sf"][1] + dy]
        d["sb"] = [(base or BASE)["sb"][0] + dx, (base or BASE)["sb"][1] + dy]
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


def pomb(**m):
    """fr com o estado do pombo por quadro: pomb(**{"1": "assustado", ...})"""
    return {int(k): {"pombo": v} for k, v in m.items()}


def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out.setdefault(k, {}).update(v)
    return out


G = P()
R = {}

# ================================================================================ AÇÕES DO RIG
R["idle"] = anim(4, 3.5, [
    K(0, G),
    K(1, P(G, top=(13, -79.2), head=(25, -88.2), hf=(41, -78.4), hb=(-7, -51.5))),
    K(2, P(G, hip=(-2, -42.4), top=(13, -79.6), head=(25, -88.6), hf=(41.5, -78.8))),
    K(3, P(G, hf=(40.6, -79.2), hb=(-7.3, -52.2))),
], "Guarda (substitui o idle do rig): curvado, o peso na perna de trás (a cintura de trás carregada), punho de corda da frente alto, a âncora de pé atrás presa pela corrente no antebraço; respira devagar, a aba e as tranças vão atrás, o pombo no ombro.",
    loop=True)

JB0 = P(G, top=(11, -80), head=(23, -89.5), hf=(36, -78), hip=(-3, -43))
JB1 = P(G, hip=(1, -43), top=(18, -79), head=(30, -88), hrot=8.0, hf=(47, -80), hb=(-5, -54), waist_load=0.4, shoeb="ball")
R["jab"] = anim(4, 13.5, [
    K(0, JB0), K(1, JB1, ease="out"), K(2, P(JB1, hf=(43, -80), top=(16, -79.5), head=(28, -88.5))), K(3, G),
], "Jab de corda: recolhe o punho, estica o braço da frente inteiro (o ombro vai junto), volta. O pombo se assusta no contato.",
    fr=pomb(**{"1": "assustado", "2": "assustado"}), hit_frame=1)

HV0 = P(G, hip=(-4, -43), top=(7, -80), head=(18, -89), hrot=0.0, hb=(-16, -70), hf=(36, -74), sb=(-1, -78), pb=(-0.5, 1.0),
        anchor=A((-30, -40), 16.0, wrap=True, len=40), face="normal")
HV1 = P(G, hip=(0, -43), top=(14, -80), head=(26, -88.5), hb=(14, -86), hf=(34, -72), pb=(-0.4, 1.0), coat_sw=2.0,
        anchor=A((-27, -40), 13.0, wrap=True, len=40))
HV2 = P(G, hip=(5, -42), top=(23, -77), head=(35, -84), hrot=12.0, hb=(45, -81), hf=(30, -68), sb=(16, -77), sf=(25, -73),
        pb=(-0.3, 1.0), toeb=(-6, -1), shoeb="ball", face="grito", waist_load=0.0,
        anchor=A((-21, -40), 8.0, wrap=True, len=40))
R["heavy"] = anim(5, 11.5, [
    K(0, HV0), K(1, HV1, ease="in"), K(2, HV2, ease="out"),
    K(3, P(HV2, hb=(44, -80), top=(20, -78), head=(32, -86), face="normal")), K(4, G),
], "Cruzado pesado com o punho de trás, o da corrente: arma o ombro para trás, gira o quadril, o pé de trás empurra e o punho cruza; a corrente arrasta a âncora uns palmos. O pombo foge no golpe e volta no fim.",
    fr=pomb(**{"1": "assustado", "2": "voando", "3": "voando", "4": "pousando"}), hit_frame=2, hit_on="hand_back")

HT1 = P(G, hip=(-4, -43), top=(8, -80), head=(18, -90), hrot=-10.0, hf=(36, -84), hb=(-9, -56), face="grito")
R["hit"] = anim(3, 11.5, [
    K(0, P(G, top=(10, -80), head=(21, -90), hrot=-4.0)), K(1, HT1, ease="out"), K(2, P(HT1, top=(10, -80), head=(21, -89.5), hrot=-4.0, face="normal")),
], "Leva o golpe: a cabeça vai para trás, o chapéu sacode, o punho abre.",
    fr=pomb(**{"0": "assustado", "1": "assustado", "2": "assustado"}))

DG1 = P(G, hip=(-6, -41), top=(1, -76), head=(11, -84), hrot=-6.0, hf=(28, -82), hb=(-12, -54), toeb=(-12, -1), coat_sw=-1.0)
R["dodge"] = anim(4, 13.5, [
    K(0, P(G, hip=(-4, -42), top=(7, -78), head=(18, -87))), K(1, DG1, ease="out"), K(2, P(DG1, top=(2, -76.5), head=(12, -84.5))), K(3, G),
], "Esquiva de velho: joga o tronco para trás e para baixo sem tirar os pés, a guarda sobe para o rosto.",
    fr=pomb(**{"1": "assustado", "2": "assustado"}))

BL1 = P(G, hip=(-3, -42), top=(12, -79), head=(23, -86), hrot=12.0, hf=(33, -90), hb=(26, -88), pb=(-0.3, 1.0), pf=(-0.3, 1.0),
        gkf="up", gkb="up", anchor=A((-30, -40), 16.0, wrap=True, len=48))
R["block"] = anim(3, 11.5, [
    K(0, P(BL1, hf=(36, -86), hb=(18, -78))), K(1, BL1, ease="out"), K(2, P(BL1, hf=(34, -89), hb=(25, -87))),
], "Bloqueio: os dois punhos de corda na frente do rosto, o queixo enterrado na barba; a corrente estica.")

TI = P(G, hip=(-2, -41), top=(12, -76), head=(24, -83), hrot=14.0, hf=(34, -62), hb=(-4, -49), face="cansado", gkf="diagdown",
       coat_sw=0.0, braid_sw=1.0, anchor=A((-30, -40), 16.0, wrap=True, len=40))
R["tired"] = anim(4, 5.5, [
    K(0, TI), K(1, P(TI, top=(12, -75), head=(24, -82), hf=(34, -61))), K(2, P(TI, top=(12, -74.5), head=(24, -81.5), hf=(34, -60.5))), K(3, P(TI, top=(12, -75.5), head=(24, -82.5))),
], "Cansado: curvado, os punhos caem, a sobrancelha cobre o olho pintado, bufa (o suor salta).",
    fr={0: {"sweat": 0}, 2: {"sweat": 1}}, loop=True)

VI = P(G, hip=(-1, -43), top=(9, -80), head=(19, -91), hrot=-8.0, hf=(28, -58), hb=(-12, -97), pb=(-1.0, 0.4), gkb="up",
       gkf="diagdown", face="grito", waist_load=0.0, pombo="chapeu", anchor=A((-26, -62), 6.0, hand="hb", sag=1.0, crava=0))
R["victory"] = anim(4, 4.0, [
    K(0, VI), K(1, P(VI, hb=(-12, -98), top=(9, -80.6), head=(19, -91.6), anchor=A((-26, -63), 2.0, hand="hb", sag=1.0, crava=0))),
    K(2, P(VI, face="normal", anchor=A((-26, -62), -2.0, hand="hb", sag=1.0, crava=0))), K(3, P(VI, face="normal", top=(9, -79.6), head=(19, -90.6), anchor=A((-26, -62), 3.0, hand="hb", sag=1.0, crava=0))),
], "Vence: endireita a corcunda, a mão da frente na barriga e ERGUE A ÂNCORA pela corrente com o braço de trás (ela balança pendurada), gritando; o pombo pousa no chapéu (o que o conceito pede na derrota do vulto).",
    loop=True)

# K.O.: cai SENTADO, encostado na própria âncora (ela fica de pé atrás dele). Os joelhos cedem primeiro, depois o tronco.
SIT = P(G, hip=(-6, -13), top=(-10, -49), head=(-1, -60), hrot=12.0, sf=(-8, -46), sb=(-17, -48),
        toef=(32, -2), toeb=(20, -1), kf=(0.3, -1.0), kb=(0.3, -1.0), shoef="flat", shoeb="flat",
        hf=(14, -22), hb=(-22, -14), pf=(0.2, 1.0), pb=(-0.6, 1.0), gkf="diagdown", gkb="diagdown",
        face="cansado", hat_off=(-1, -2), hat_rot=-12.0, waist_load=0.0, coat_sw=0.0,
        anchor=A((-34, -40), 10.0, hand="none", end=(-22, -2), sag=2.0))
KO0 = P(G, hip=(-5, -43), top=(5, -80), head=(14, -90), hrot=-14.0, hf=(34, -88), hb=(-12, -60), face="grito")
KO1 = P(G, hip=(-4, -31), top=(2, -67), head=(11, -77), hrot=6.0, toef=(28, -1), toeb=(-6, -1), kf=(1.0, -0.4), kb=(1.0, -0.4),
        hf=(26, -50), hb=(-16, -40), face="cansado", gkf="diagdown", anchor=A((-34, -40), 10.0, wrap=True, len=46))
KO2 = P(SIT, hip=(-6, -11), top=(-9, -46), head=(-1, -57), hrot=4.0, hat_off=(-3, -8), hat_rot=-22.0, hf=(15, -20), hb=(-23, -12))
R["ko"] = anim(5, 9.5, [
    K(0, KO0), K(1, KO1, ease="in"), K(2, KO2, ease="in"), K(3, P(SIT, hat_off=(-2, -3), hat_rot=-16.0)), K(4, P(SIT, hrot=18.0, head=(0, -59))),
], "K.O. SENTADO: a cabeça vai para trás, os joelhos cedem, ele cai sentado encostado na âncora (o chapéu pula e volta torto) e fica ali, zonzo. O pombo foge e pousa no joelho dele.",
    fr=merge(pomb(**{"0": "assustado", "1": "voando", "2": "voando", "3": "voando"}),
             {4: {"pombo": "joelho", "pombo_pos": [16, -36]}, 3: {"pombo_to": [10, -40]}}),
    hold_last=True)

# ================================================================================ REAÇÕES (as 17 dos lutadores da chave)
HH1 = P(G, hip=(-4, -43), top=(7, -80), head=(16, -91), hrot=-12.0, hf=(36, -86), hb=(-10, -58), face="grito", coat_sw=-1.0)
R["hit_head"] = anim(7, 14.0, [
    K(0, G), K(1, HH1, ease="out"), K(2, P(HH1, head=(14, -90.5), hrot=-15.0)), K(3, P(HH1, head=(17, -90), hrot=-9.0, face="normal")),
    K(4, P(G, top=(10, -80), head=(21, -89.5), hrot=-2.0)), K(6, G),
], "Soco na cabeça: o queixo sobe e a cabeça vai para trás com o chapéu, depois volta à guarda.",
    fr=pomb(**{"1": "assustado", "2": "voando", "3": "voando", "4": "voando", "5": "pousando"}))

HB1 = P(G, hip=(-4, -42), top=(18, -74), head=(31, -79), hrot=20.0, hf=(28, -58), hb=(17, -55), face="grito", gkf="diagdown", gkb="diagdown",
        anchor=A((-30, -40), 16.0, wrap=True, len=48))
R["hit_body"] = anim(7, 14.0, [
    K(0, G), K(1, HB1, ease="out"), K(2, P(HB1, top=(20, -72), head=(33, -77), hrot=24.0)), K(3, P(HB1, top=(19, -73), head=(32, -78))),
    K(5, P(G, top=(15, -78), head=(27, -86), hrot=10.0)), K(6, G),
], "Soco no corpo: dobra sobre a barriga de barril, as mãos descem para a pança, a barba encosta no peito; levanta devagar.",
    fr=pomb(**{"1": "assustado", "2": "assustado"}))

HL1 = P(G, hip=(0, -37), top=(13, -74), head=(25, -83), hrot=10.0, toef=(27, -1), kf=(1.0, -0.2), hf=(38, -70), hb=(-6, -48), face="grito")
R["hit_leg"] = anim(7, 14.0, [
    K(0, G), K(1, HL1, ease="out"), K(2, P(HL1, hip=(1, -35), top=(14, -72), head=(26, -81))), K(3, P(HL1, face="normal")),
    K(5, P(G, hip=(-1, -41), top=(13, -78), head=(25, -87))), K(6, G),
], "Chute na perna: o joelho da frente cede, ele afunda e manca um passo, volta.",
    fr=pomb(**{"1": "assustado", "2": "assustado"}))

HU1 = P(G, hip=(-1, -43), top=(10, -79), head=(20, -88), hrot=-24.0, shoef="ball", hf=(34, -88), hb=(-9, -60), face="grito",
        hat_off=(-1, -1), hat_rot=-10.0)
R["hit_up"] = anim(7, 14.0, [
    K(0, G), K(1, HU1, ease="out"), K(2, P(HU1, head=(19, -88.5), hrot=-28.0, hat_off=(-2, -2), hat_rot=-18.0)), K(3, P(HU1, hat_off=(-1, -2), hat_rot=-8.0)),
    K(4, P(G, top=(11, -81), head=(22, -91), hrot=-8.0, face="normal")), K(6, G),
], "Gancho por baixo: o queixo sobe, ele sobe na ponta das galochas, o chapéu salta da cabeça e cai de volta.",
    fr=pomb(**{"1": "assustado", "2": "voando", "3": "voando", "4": "voando", "5": "pousando"}))

HS1 = P(G, hip=(-6, -43), top=(4, -78), head=(12, -87), hrot=-30.0, hf=(34, -89), hb=(-22, -70), pb=(0.4, 1.0), face="grito",
        hat_rot=-20.0, hat_off=(-2, -2), coat_sw=-4.0)
HS2 = P(G, hip=(-8, -41), top=(4, -75), head=(14, -83), hrot=22.0, hf=(26, -64), hb=(-18, -52), face="cansado", hat_rot=-12.0, coat_sw=4.0)
R["hit_spin"] = anim(8, 12.0, [
    K(0, G), K(1, HS1, ease="out"), K(2, P(HS1, head=(10, -87), hrot=-36.0)), K(3, HS2), K(4, P(HS2, top=(7, -76), head=(18, -84), hrot=14.0)),
    K(5, P(HS2, hip=(-5, -42), top=(9, -77), head=(20, -86), hrot=8.0)), K(7, G),
], "Golpe giratório: a cabeça roda, os braços abrem, ele cambaleia de lado com o chapéu torto e se acha de novo.",
    fr=pomb(**{"1": "assustado", "2": "voando", "3": "voando", "4": "voando", "5": "voando", "6": "pousando"}))

CL = P(G, hip=(0, -42), top=(17, -77), head=(30, -85), hrot=14.0, hf=(36, -70), hb=(30, -72), pb=(-0.3, 1.0), gkf="diagdown", gkb="diagdown",
       anchor=A((-30, -40), 16.0, wrap=True, len=52))
R["hit_clinch"] = anim(6, 14.0, [
    K(0, CL), K(1, P(CL, top=(14, -79), head=(26, -88), hrot=4.0, face="grito"), ease="out"), K(2, P(CL, top=(13, -79), head=(25, -88), hrot=0.0, face="grito")),
    K(3, P(CL, top=(15, -78), head=(28, -86), face="normal")), K(5, CL),
], "Leva o golpe no clinch: agarrado, a cabeça dá o tranco para trás e volta para o ombro do vulto.",
    fr=pomb(**{"1": "assustado", "2": "assustado"}))

HC = P(CL, hip=(1, -41), top=(20, -75), head=(33, -81), hrot=22.0, hf=(40, -72), hb=(36, -74), face="grito")
R["held_clinch"] = anim(9, 12.0, [
    K(0, CL), K(1, HC), K(2, P(HC, top=(22, -74), head=(35, -80))), K(3, P(HC, top=(18, -75), head=(31, -82))),
    K(4, P(HC, hip=(1, -38), top=(21, -71), head=(34, -77), hrot=26.0)), K(5, P(HC, hip=(1, -37), top=(22, -70), head=(35, -76))),
    K(6, P(HC, hip=(1, -38), top=(19, -72), head=(32, -78))), K(7, P(HC, face="normal")), K(8, CL),
], "Preso no clinch: curvado sobre o vulto, os punhos de corda agarrando, se debate (o tronco vai e volta) e é empurrado para baixo.",
    fr=pomb(**{"1": "assustado", "2": "voando", "3": "voando", "4": "voando", "5": "voando", "6": "voando", "7": "pousando"}))

# queda (knockdown) e levanta
UP1 = P(G, hip=(4, -24), top=(20, -54), head=(32, -62), hrot=26.0, toef=(30, -1), toeb=(-4, -1), kf=(1.0, -0.5), kb=(1.0, -0.2),
        hf=(30, -30), hb=(10, -26), gkf="diagdown", gkb="diagdown", face="cansado", anchor=A((-30, -40), 16.0, wrap=True, len=46))
UP2 = P(G, hip=(0, -36), top=(15, -70), head=(28, -79), hrot=16.0, hf=(36, -56), hb=(-2, -44), face="cansado")
R["fall"] = anim(9, 12.0, [
    K(0, KO0), K(1, KO1, ease="in"), K(2, P(KO1, hip=(-5, -22), top=(-4, -58), head=(5, -69))), K(3, KO2, ease="in"),
    K(4, P(SIT, hat_off=(-2, -4), hat_rot=-16.0)), K(5, P(SIT, hrot=4.0, face="normal")), K(6, UP1), K(7, UP2), K(8, G),
], "Knockdown: cai sentado encostado na âncora (4 = no chão), sacode a cabeça, apoia a mão no joelho e se levanta, puxando a corrente de volta.",
    fr=pomb(**{"0": "assustado", "1": "voando", "2": "voando", "3": "voando", "4": "voando", "5": "voando", "6": "voando", "7": "pousando"}),
    ground_frame=4)

R["fall_spin"] = anim(10, 12.0, [
    K(0, G), K(1, HS1, ease="out"), K(2, P(HS1, head=(10, -87), hrot=-36.0)), K(3, HS2), K(4, P(KO1, hrot=20.0, face="grito")),
    K(5, KO2, ease="in"), K(6, P(SIT, hat_off=(-2, -3), hat_rot=-18.0)), K(7, UP1), K(8, UP2), K(9, G),
], "Gira e cai: a cabeça roda, ele cambaleia, cai sentado (5 = no chão) e levanta.",
    fr=pomb(**{"1": "assustado", "2": "voando", "3": "voando", "4": "voando", "5": "voando", "6": "voando", "7": "voando", "8": "pousando"}),
    ground_frame=5)

# deitado de costas: o quadril vai para a frente para a cabeça caber no recorte (como o dx do Cornélio, mas desenhado assim)
LY = P(G, hip=(22, -15), top=(-14, -24), head=(-28, -24), hrot=-84.0, sf=(-12, -27), sb=(-14, -20),
       toef=(44, -2), toeb=(36, -1), kf=(0.2, -1.0), kb=(0.2, -1.0), shoef="flat", shoeb="flat",
       hf=(-2, -6), hb=(-30, -3), pf=(0.0, 1.0), pb=(0.0, 1.0), gkf="diagdown", gkb="diagdown", face="cansado",
       hat="fly", hat_pos=(-37, -1), hat_rot=-8.0, waist_load=0.0, coat_sw=0.0, braid_sw=2.0, anchor=AN_CH)
KB1 = P(G, hip=(-3, -43), top=(-4, -78), head=(4, -87), hrot=-20.0, hf=(28, -70), hb=(-16, -66), face="grito", hat_off=(-2, -4), hat_rot=-14.0)
KB2 = P(G, hip=(4, -32), top=(-16, -60), head=(-12, -72), hrot=-46.0, toef=(36, -1), toeb=(10, -1), kf=(1.0, -0.6), kb=(1.0, -0.6),
        hf=(12, -62), hb=(-30, -58), face="grito", hat="fly", hat_pos=(-22, -92), hat_rot=-40.0, anchor=AN_CH)
KB3 = P(LY, hip=(16, -16), top=(-14, -28), head=(-26, -34), hrot=-70.0, toef=(44, -10), toeb=(36, -6), hf=(6, -46), hb=(-30, -30),
        hat_pos=(-36, -40), hat_rot=-40.0)
R["ko_back"] = anim(7, 12.0, [
    K(0, KB1), K(1, P(KB1, top=(-8, -76), head=(-1, -85), hrot=-28.0, hf=(22, -68))), K(2, KB2, ease="in"), K(3, KB3, ease="in"),
    K(4, P(LY, hip=(22, -16), top=(-14, -26), head=(-28, -27), toef=(44, -6), hat_pos=(-37, -6), hat_rot=-20.0)), K(5, P(LY, top=(-14, -23), head=(-28, -23))), K(6, LY),
], "K.O. para trás: tomba de costas como um mastro, o chapéu voa, a barba e as tranças caem sobre o peito; a âncora fica de pé.",
    fr=pomb(**{"0": "assustado", "1": "voando", "2": "voando", "3": "voando", "4": "voando", "5": "voando", "6": "voando"}),
    ground_frame=4)

KN1 = P(G, hip=(2, -30), top=(14, -64), head=(26, -73), hrot=14.0, toef=(26, -1), toeb=(-8, -1), kf=(1.0, 0.6), kb=(1.0, 0.6),
        hf=(30, -44), hb=(6, -38), face="cansado", gkf="diagdown", gkb="diagdown", anchor=A((-30, -40), 16.0, wrap=True, len=50))
KN2 = P(KN1, hip=(0, -22), top=(14, -56), head=(26, -65), toef=(18, -1), toeb=(-14, -1), shoef="ball", shoeb="ball", hf=(28, -30), hb=(4, -28))
FD = P(G, hip=(-10, -20), top=(24, -20), head=(38, -18), hrot=86.0, sf=(22, -24), sb=(20, -16), toef=(-36, -8), toeb=(-40, -7),
       kf=(0.0, -1.0), kb=(0.0, -1.0), shoef="kneel", shoeb="kneel", hf=(44, -4), hb=(30, -2), gkf="diagdown", gkb="diagdown",
       face="cansado", hat="fly", hat_pos=(-20, -1), hat_rot=0.0, waist_load=0.0, coat_sw=0.0, anchor=AN_CH)
R["ko_knees"] = anim(7, 9.0, [
    K(0, KO0), K(1, KN1, ease="in"), K(2, KN2, ease="in"), K(3, P(KN2, top=(16, -55), head=(29, -63), hrot=24.0)),
    K(4, P(KN2, hip=(4, -20), top=(26, -42), head=(38, -46), hrot=50.0, hf=(40, -14), hb=(26, -12), hat="fly", hat_pos=(30, -72), hat_rot=20.0)),
    K(5, FD, ease="in"), K(6, P(FD, top=(24, -19), head=(38, -17))),
], "K.O. de joelhos: as pernas cedem, cai de joelhos (galochas de lado), balança e tomba de cara no chão (5 = no chão); o chapéu rola.",
    fr=pomb(**{"0": "assustado", "1": "voando", "2": "voando", "3": "voando", "4": "voando", "5": "voando", "6": "voando"}),
    ground_frame=5)

GB = P(LY, hip=(24, -14), top=(-10, -18), head=(-24, -19), hrot=-80.0, toef=(46, -2), toeb=(38, -1), kf=(0.2, -1.0), kb=(0.2, -1.0),
       hf=(6, -38), hb=(-2, -34), gkf="up", gkb="up", face="normal", hat="head", hat_off=(0, 0), hat_rot=0.0, pombo="", anchor=AN_CH)
R["ground_bottom_idle"] = anim(4, 5.0, [
    K(0, GB), K(1, P(GB, top=(-10, -19), hf=(6, -39), hb=(-2, -35))), K(2, P(GB, top=(-10, -19.5), head=(-24, -19.5))), K(3, P(GB, hf=(6.5, -38.5))),
], "Por baixo no chão: de costas, os joelhos para cima e os punhos de corda guardando o rosto; respira.",
    loop=True)
GH1 = P(GB, head=(-26, -17), hrot=-90.0, hf=(2, -30), hb=(-8, -28), face="grito")
R["ground_hit"] = anim(6, 14.0, [
    K(0, GB), K(1, GH1, ease="out"), K(2, P(GH1, head=(-27, -16))), K(3, P(GH1, face="normal")), K(5, GB),
], "Leva golpe no chão: a cabeça bate para trás, a guarda abre, volta.")
GP2 = P(GB, top=(-6, -20), head=(-20, -22), hrot=-74.0, hf=(16, -46), hb=(-4, -32), gkf="", face="grito")
R["ground_punch"] = anim(7, 14.0, [
    K(0, GB), K(1, P(GB, hf=(0, -34))), K(2, P(GP2, hf=(10, -44))), K(3, GP2, ease="out"), K(4, P(GP2, hf=(12, -44))), K(6, GB),
], "Soca por baixo: do chão, estica o punho de corda para cima e para a frente (3 = contato).",
    hit_frame=3)
TP = P(GB, hf=(12, -18), hb=(-6, -30), face="cansado", gkf="diagdown")
R["tap_out"] = anim(8, 10.0, [
    K(0, GB), K(1, TP), K(2, P(TP, hf=(14, -3))), K(3, TP), K(4, P(TP, hf=(14, -3))), K(5, TP), K(6, P(TP, hf=(14, -3))), K(7, TP),
], "Desiste: de costas, bate a mão de corda no convés três vezes.")

LM = P(G, hip=(-3, -41), top=(10, -77), head=(22, -86), hrot=10.0, toef=(25, -1), kf=(1.0, 0.0), hf=(36, -70), hb=(-8, -50),
       face="cansado", gkf="diagdown")
R["limp"] = anim(4, 4.0, [
    K(0, LM), K(1, P(LM, hip=(-4, -40), top=(9, -76), head=(21, -85))), K(2, P(LM, hip=(-3, -40.5), top=(10, -76.5), head=(22, -85.5), hf=(36, -69))), K(3, LM),
], "Mancando: o peso todo na perna de trás, a da frente só encosta, a guarda caída.",
    loop=True)
LH = P(LM, hip=(-4, -39), top=(10, -73), head=(22, -81), hrot=18.0, hf=(28, -44), hb=(-8, -46), gkb="diagdown")
R["limp_heavy"] = anim(4, 4.0, [
    K(0, LH), K(1, P(LH, hip=(-5, -38), top=(9, -72), head=(21, -80))), K(2, P(LH, hip=(-4, -38.5), top=(10, -72.5), head=(22, -80.5))), K(3, LH),
], "Mancando muito: curvado até a âncora, a mão da frente pendurada, a barba quase no peito.",
    fr={0: {"sweat": 0}, 2: {"sweat": 1}}, loop=True)

# ================================================================================ ENTRADA E A PASSIVA A MARÉ
EN = P(G, hip=(-1, -43), top=(11, -81), head=(20, -93), hrot=-16.0, hf=(45, -78), hb=(-7, -52), pf=(-0.6, 1.0), gkf="side",
       face="grito", waist_load=0.3)
R["entrance"] = anim(2, 3.0, [
    K(0, EN), K(1, P(EN, top=(11, -80.4), head=(20, -92.4), hf=(45, -77.4), face="normal")),
], "Entrada (letreiro do momento): de pé no convés, aponta o rumo com o braço esticado (abaixo da barba, o rosto aparece), a cabeça para trás, e grita 'rio à vista!'; o pombo bate as asas.",
    fr=pomb(**{"0": "pousado", "1": "assustado"}), loop=True)

CH = P(G, hip=(-1, -43), top=(2, -80), head=(10, -92), hrot=-16.0, sf=(5, -76), sb=(-5, -78), hf=(32, -96), hb=(-22, -92),
       pf=(0.0, 1.0), pb=(0.0, 1.0), toef=(25, -1), toeb=(-14, -1), coat_sw=2.0, braid_sw=-2.0, face="grito", waist_load=0.0,
       gkf="up", gkb="up", anchor=A((-38, -37), 0.0, sag=14.0))
R["tide_call"] = anim(6, 6.0, [
    K(0, G), K(1, P(G, top=(8, -81), head=(19, -91), hf=(36, -66), hb=(-14, -62), anchor=A((-34, -38), 8.0, len=44))),
    K(2, P(CH, hf=(38, -86), hb=(-20, -80), head=(13, -93), hrot=-10.0)), K(3, CH, ease="out"),
    K(4, P(CH, hf=(32, -96.5), hb=(-22, -92.5), top=(2, -80.4), head=(10, -92.4))), K(5, CH),
], "AVISO DA ONDA (chama a maré): solta a guarda, abre os dois braços e sobe devagar como quem puxa a água; ereto, a cabeça para trás, grita. A âncora fica de pé, a corrente frouxa. ~1 s, segura no último.",
    fr=pomb(**{"2": "assustado", "3": "assustado", "4": "assustado", "5": "assustado"}), hold_last=True, peak_frame=3)

WR0 = P(G, hip=(-2, -40), top=(14, -72), head=(26, -80), hrot=16.0, hf=(20, -50), hb=(8, -52), pf=(-0.3, 1.0), pb=(-0.3, 1.0),
        gkf="diagdown", gkb="diagdown", face="normal", anchor=A((-30, -40), 16.0, hand="hb", len=46))
WR1 = P(G, hip=(-3, -42), top=(2, -78), head=(12, -88), hrot=-4.0, hf=(-2, -64), hb=(-10, -62), pf=(0.3, 1.0), pb=(0.3, 1.0),
        face="grito", coat_sw=-2.0, anchor=A((-36, -58), 30.0, hand="hb", sag=3.0, alga=0.8))
WR2 = P(G, hip=(-2, -43), top=(-6, -80), head=(4, -91), hrot=-8.0, hf=(-8, -94), hb=(-16, -96), pf=(1.0, -0.2), pb=(1.0, -0.2),
        gkf="up", gkb="up", face="grito", coat_sw=-3.0, braid_sw=-3.0, anchor=A((-30, -98), 95.0, hand="hb", sag=-1.0))
WR3 = P(G, hip=(-2, -43), top=(-12, -78), head=(-3, -88), hrot=-10.0, sf=(-9, -74), sb=(-17, -76), hf=(-17, -100), hb=(-24, -98),
        pf=(1.0, -0.2), pb=(1.0, -0.2), gkf="up", gkb="up", toef=(26, -1), toeb=(-15, -1), shoef="ball", coat_sw=-3.0, braid_sw=-3.0,
        face="grito", hat_off=(-1, -1), hat_rot=-6.0, waist_load=0.0, anchor=A((-32, -110), 135.0, hand="hb", sag=-2.0))
R["wave_rise"] = anim(6, 8.0, [
    K(0, WR0), K(1, WR1, ease="in"), K(2, WR2), K(3, WR3, ease="out"),
    K(4, P(WR3, hf=(-17, -100.8), hb=(-24, -98.8), top=(-12, -78.6), anchor=A((-32, -111), 137.0, hand="hb", sag=-2.0))), K(5, WR3),
], "ONDA SOBE: agarra a corrente com as duas mãos, gira o tronco e arranca a âncora do chão; ela passa por trás e sobe até em cima da cabeça, de boca para baixo, e ele segura lá (o pé da frente na ponta). O pombo foge. Segura no último.",
    fr=merge(pomb(**{"0": "assustado", "1": "voando", "2": "voando", "3": "voando", "4": "voando", "5": "voando"}),
             {k: {"pombo_to": [-30, -44]} for k in range(1, 6)}),
    hold_last=True, peak_frame=3)

WB0 = P(WR3, hip=(-1, -43), top=(-8, -79), head=(1, -89), hf=(2, -101), hb=(-6, -99), anchor=A((-14, -112), 160.0, hand="hb", sag=-2.0))
WB1 = P(G, hip=(4, -42), top=(18, -78), head=(30, -86), hrot=8.0, sf=(20, -74), sb=(11, -77), hf=(40, -96), hb=(34, -98),
        pf=(0.6, 1.0), pb=(0.6, 1.0), gkf="up", gkb="up", face="grito", toef=(36, -1), toeb=(-8, -1), shoeb="ball", waist_load=0.0,
        anchor=A((44, -104), 250.0, hand="hf", layer="front", sag=-1.0, alga=0.6))
WB2 = P(G, hip=(4, -40), top=(24, -72), head=(36, -78), hrot=18.0, sf=(25, -68), sb=(16, -71), hf=(47, -48), hb=(41, -52),
        pf=(-0.2, 1.0), pb=(-0.2, 1.0), toef=(38, -1), toeb=(-8, -1), shoeb="ball", coat_sw=7.0, braid_sw=4.0, face="grito",
        kf=(1.0, -0.1), hem_add=-1.0, waist_load=0.0, anchor=A((62, -30), 308.0, layer="front", hand="hf", sag=1.5, alga=0.7, crava=2))
WB4 = P(WB2, hip=(2, -41), top=(21, -74), head=(33, -81), hrot=14.0, hf=(46, -49), hb=(40, -53), coat_sw=2.0, braid_sw=0.0)
WB5 = P(WB2, hip=(0, -41), top=(18, -74), head=(30, -81), hrot=14.0, hf=(43, -50), hb=(37, -53), face="cansado", coat_sw=0.0,
        braid_sw=1.0, toef=(34, -1), anchor=A((50, -38), 336.0, layer="front", hand="hf", sag=1.0, alga=0.9, crava=1))
R["wave_break"] = anim(6, 12.0, [
    K(0, WB0), K(1, WB1, ease="in"), K(2, WB2, ease="in"), K(3, P(WB2, hip=(4, -39), top=(24, -71), head=(36, -77))),
    K(4, WB4), K(5, WB5),
], "ONDA QUEBRA: o corpo inteiro cai para a frente, a âncora faz o arco por cima da cabeça e crava no asfalto à frente (2 = contato, o hit é na coroa da âncora), o leque de água e as lascas sobem (2 e 3); ele fica curvado sobre a corrente e começa a puxar a âncora de volta.",
    fr=merge(pomb(**{str(k): "voando" for k in range(6)}), {2: {"fx_impact": 0}, 3: {"fx_impact": 1}},
             {k: {"pombo_to": [-34, -40]} for k in range(6)}),
    hit_frame=2, hit_on="anchor")

LT = P(G, hip=(-2, -41), top=(14, -74), head=(27, -80), hrot=14.0, sf=(16, -70), sb=(7, -73), hf=(39, -49), hb=(34, -52),
       pf=(-0.3, 1.0), pb=(-0.3, 1.0), toef=(24, -1), toeb=(-14, -1), shoeb="ball", coat_sw=0.0, braid_sw=1.0, face="cansado",
       gkf="diagdown", gkb="diagdown", waist_load=0.0, anchor=A((42, -42), 0.0, layer="front", hand="hf", sag=1.0, alga=1.0))
R["low_tide"] = anim(6, 4.0, [
    K(0, P(LT, hip=(2, -40), top=(20, -73), head=(33, -79), hf=(46, -49), hb=(40, -52), anchor=A((50, -40), 350.0, layer="front", hand="hf", sag=1.0))),
    K(1, P(LT, top=(15, -73.5), head=(28, -79.5))), K(2, LT), K(3, P(LT, top=(14, -73), head=(27, -79))),
    K(4, P(LT, top=(14, -73.4), head=(27, -79.4))), K(5, P(LT, top=(14, -74), head=(27, -80))),
], "MARÉ BAIXA (a janela, ~1,5 s): endireita a âncora de pé à frente e se curva sobre ela, as duas mãos no cepo, ofegante; a sobrancelha cobre o olho pintado = aberto. O pombo volta para o ombro (0-1); 2-5 emendam em loop.",
    fr=merge(pomb(**{"0": "voando", "1": "pousando"}), {0: {"pombo_to": [-6, -12]}, 2: {"sweat": 0}, 4: {"sweat": 1}}),
    loop_from=2)

# ================================================================================ A VELA VIRA LENÇOL (vitória do vulto)
SAIL0 = P(SIT, hrot=18.0, head=(0, -59), pombo="joelho")
SAIL6 = P(SIT, hrot=-6.0, head=(-1, -60), face="normal", hat_off=(-1, -2), hat_rot=-14.0, pombo="joelho")
SAIL7 = P(SAIL6, hf=(26, -52), pf=(0.6, 1.0), gkf="up", face="grito", hrot=-2.0)
R["sail"] = anim(8, 6.0, [
    K(0, SAIL0), K(5, SAIL0), K(6, SAIL6, ease="step"), K(7, SAIL7, ease="step"),
], "Pano por código (lona creme com as costuras, as dobras pela luz única, o remendo e a corda da barra), assentado sobre a silhueta do próprio capitão.",
    fr={i: {"pombo_pos": [16, -36]} for i in range(8)}, peak_frame=3,
    cloth=[{}, {"top": -190, "bot": -150, "flat": 74, "wave": 4},
           {"top": -190, "bot": -70, "open": 0.32, "wave": 3}, {"top": -190, "bot": 1, "open": 0.42, "wave": 1},
           {"top": -190, "bot": 1, "open": 0.46, "wave": 0.5}, {"top": -190, "bot": -62, "open": 0.3, "wave": 3},
           {"top": -192, "bot": -168, "flat": 78, "wave": 4}, {}])

dados = {"_sobre": "Fase 10c: poses do Capitão Naufrágio (night_w4). Gerado por tools/art/poses_10c.py; desenhado por tools/art/make_sprites_fase10c.gd com o corpo de tools/art/viloes10c_lib.gd.",
         "anims": R}
json.dump(dados, open(os.path.join(AQUI, "poses_10c.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: poses_10c.json (%d folhas)" % len(R))
