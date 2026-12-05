# Polimento 2d (Diretor de Arte, skill padrao-personagem): poses do APARADOR (Muay Thai) -> tools/art/golpes_p2d.json.
# As poses são DADOS (quadros-chave no formato do golpes.json / golpes_7b1.json); este script só evita digitar o mesmo
# dicionário 200 vezes e CONFERE os contatos (IK igual ao do personagem_lib.gd) contra os alvos.
# Rodar: python tools/art/poses_p2d.py   (grava tools/art/golpes_p2d.json; não mexe em mais nada)
# Seções do JSON:
#   moves  -> discípulo, vista de luta (112x104, pivô 56,98), make_golpes_jogador.gd com FC_LUTADOR=disc FC_CAMADAS=1
#             FC_GOLPES=este arquivo. A guarda é a mt_idle de sempre (já existe; não é gerada de novo).
#   osmar  -> o seu Osmar com os aparadores (make_arte_polimento2d.gd). Desenhado virado à DIREITA (espaço local dele) e
#             espelhado no fim: x local = PADS_GAP - x do lutador.
# Geometria (px da arte, NATIVO; a tela desenha tudo x3): pivô do lutador em (0,0), pivô do Osmar em (PADS_GAP, 0).
# Os 4 alvos (centro do aparador) ficam a >= 22 px nativos um do outro (= 66 px na tela, regra dos 64 do design).
import json, os, copy, math

AQUI = os.path.dirname(os.path.abspath(__file__))
PADS_GAP = 56            # distância entre os pivôs (nativo)
ESCALA = 3               # a tela desenha lutador, Osmar e aparadores x3 (plano fechado)
# centro de cada aparador levantado, no espaço do LUTADOR (nativo)
ALVOS = {"high": [32, -73], "mid": [48, -56], "chest": [31, -40], "low": [46, -20]}
FACE = 3                 # a face do aparador fica 3 px antes do centro (o aparador tem 7-8 px de espessura)


def local_osmar(p):
    return [PADS_GAP - p[0], p[1]]


# ================================================================== IK (cópia do personagem_lib.gd, só para conferir)
def v(a):
    return [float(a[0]), float(a[1])]


def add(a, b):
    return [a[0] + b[0], a[1] + b[1]]


def sub(a, b):
    return [a[0] - b[0], a[1] - b[1]]


def mul(a, k):
    return [a[0] * k, a[1] * k]


def norm(a):
    d = math.hypot(a[0], a[1])
    return [a[0] / d, a[1] / d] if d > 1e-6 else [0.0, 1.0]


def rot(a, ang):
    c, s = math.cos(ang), math.sin(ang)
    return [a[0] * c - a[1] * s, a[0] * s + a[1] * c]


def ik(a, c, l1, l2, prefer):
    d = sub(c, a)
    dist = math.hypot(*d)
    dd = max(abs(l1 - l2) + 0.01, min(dist, l1 + l2 - 0.001))
    dn = norm(d)
    ang = math.acos(max(-1.0, min(1.0, (l1 * l1 + dd * dd - l2 * l2) / (2.0 * l1 * dd))))
    e1 = add(a, mul(rot(dn, ang), l1))
    e2 = add(a, mul(rot(dn, -ang), l1))
    p1 = sub(e1, a)[0] * prefer[0] + sub(e1, a)[1] * prefer[1]
    p2 = sub(e2, a)[0] * prefer[0] + sub(e2, a)[1] * prefer[1]
    return e1, dist


SHOE = {"flat": [-7, -4], "ball": [-8, -5]}


def corpo(q):
    """pontos do rig de luta (espaço do pivô, já com o dx)."""
    O = [float(q.get("dx", 0.0)), 0.0]
    hip = add(O, v(q["hip"]))
    top = add(O, v(q["top"]))
    dn = norm(sub(top, hip))
    fr = [-dn[1], dn[0]]
    sf = add(O, v(q["sf"])) if "sf" in q else add(add(top, mul(fr, 2.0)), mul(dn, -3.0))
    hf = add(O, v(q["hf"]))
    ef = add(O, v(q["ef"])) if "ef" in q else ik2(sf, hf, 12.0, 13.0, q["pf"])
    nh = add(add(hip, mul(fr, 1.5)), mul(dn, -1.0))
    toe = add(O, v(q["toeb"]))
    a = math.radians(float(q.get("angb", 0.0)))
    ankle = add(toe, rot(SHOE[q.get("shoeb", "flat")], a))
    knee = ik2(nh, ankle, 17.5, 16.5, q["kb"]) if q.get("legs_swap") else None
    return {"sf": sf, "hf": hf, "ef": ef, "knee": knee, "ankle": ankle, "nh": nh}


def ik2(a, c, l1, l2, prefer):
    d = sub(c, a)
    dist = math.hypot(*d)
    dd = max(abs(l1 - l2) + 0.01, min(dist, l1 + l2 - 0.001))
    dn = norm(d)
    ang = math.acos(max(-1.0, min(1.0, (l1 * l1 + dd * dd - l2 * l2) / (2.0 * l1 * dd))))
    e1 = add(a, mul(rot(dn, ang), l1))
    e2 = add(a, mul(rot(dn, -ang), l1))
    d1 = sub(e1, a)[0] * prefer[0] + sub(e1, a)[1] * prefer[1]
    d2 = sub(e2, a)[0] * prefer[0] + sub(e2, a)[1] * prefer[1]
    return e1 if d1 >= d2 else e2


# ================================================================== LUTADOR (perfil, virado à direita)
BASE = {"hip": [0, -37], "top": [2, -61], "head": [5, -71], "hrot": 0.0, "tw": 0.3,
        "hf": [14, -58], "hb": [5, -61], "pf": [-0.4, 1], "pb": [-0.3, 1], "far_glove_front": False,
        "shoef": "flat", "shoeb": "flat", "toef": [15, -1], "toeb": [-3, -1], "kf": [1, 0.15], "kb": [1, 0.15],
        "angf": 0.0, "angb": 0.0, "dx": 0.0, "hc": [0, 0], "legs_swap": False, "face": "normal"}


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


def anim(n, fps, keys, hit=0, ideia="", **extra):
    g = {"_ideia": ideia, "n": n, "fps": fps, "hit_frame": hit, "keys": keys}
    g.update(extra)
    return g


# guarda tailandesa = mt_idle quadro 0 (o Aparador começa e termina nela)
GUARDA = P(hip=[-1, -38], top=[0, -62], head=[3, -72], tw=0.6, hf=[12, -68], hb=[9, -70], far_glove_front=True,
           pf=[-0.1, 1], pb=[-0.1, 1], toef=[13, -1], shoef="ball", toeb=[-5, -1], kf=[1, 0.1], kb=[1, 0.1])

H, M, C, LO = ALVOS["high"], ALVOS["mid"], ALVOS["chest"], ALVOS["low"]

# ---- SOCO ALTO (jab no aparador alto): sem passo; a luva da frente sobe na diagonal até a face do aparador
JB_ARMA = P(GUARDA, hip=[-2, -37], top=[-1, -61], head=[2, -71], hf=[10, -67], tw=0.6)
JB_CONTATO = P(GUARDA, hip=[1, -38], top=[4, -62], head=[7, -72], tw=1.2, hf=[H[0] - 8, H[1]], pf=[-0.5, 1],
               shoeb="ball", toeb=[-3, -1], far_glove_front=True, hb=[11, -69], hc=[H[0] - 3, H[1]])
JB_VOLTA = P(GUARDA, hip=[0, -38], top=[2, -62], head=[5, -72], tw=0.8, hf=[18, -68], pf=[-0.5, 1], toeb=[-4, -1])

# ---- COTOVELO NO MEIO (pose nova, só do Aparador; D1): passo grande para dentro (clinch), o braço da frente dobra
# fechado (a luva vem para a têmpora) e a PONTA do cotovelo bate na horizontal, na altura do ombro
EL_DX = 24.0
EL_ARMA = P(GUARDA, dx=6.0, hip=[0, -37], top=[1, -61], head=[4, -71], tw=0.7, hf=[13, -70], hb=[9, -70],
            shoef="flat", toef=[17, -1], shoeb="ball", toeb=[-3, -1], far_glove_front=True)
EL_PASSO = P(GUARDA, dx=16.0, hip=[1, -37], top=[2, -61], head=[5, -71], tw=1.0, hf=[9, -71], hb=[9, -69],
             ef=[16, -63], shoef="flat", toef=[15, -1], shoeb="ball", toeb=[-6, -1], far_glove_front=True)
# contato: o cotovelo (ef) com a ponta a 2,5 px do centro da junta encosta na face do aparador do meio
EL_CONTATO = P(GUARDA, dx=EL_DX, hip=[1, -37], top=[5, -61], head=[8, -71], tw=1.4, hrot=4.0,
               ef=[M[0] - FACE - 2.5 - EL_DX, M[1]], hf=[9, -65], hb=[8, -68], pf=[1, -0.2],
               shoef="flat", toef=[15, -1], shoeb="ball", toeb=[-7, -1], far_glove_front=True,
               hc=[M[0] - FACE - EL_DX, M[1]])
EL_SEGURA = P(EL_CONTATO, ef=[M[0] - FACE - 3.5 - EL_DX, M[1] + 0.5], hf=[8, -65])
EL_RECUA = P(GUARDA, dx=10.0, hip=[0, -37], top=[1, -61], head=[4, -71], tw=0.8, hf=[12, -69], hb=[9, -70],
             shoeb="ball", toeb=[-4, -1])

# ---- JOELHADA NO PEITO (aparador grande): passo curto, as mãos vão ao ombro dele, joelho de trás na horizontal
KN_DX = 0.0
KN_ARMA = P(GUARDA, hip=[-2, -37], top=[1, -61], head=[4, -71], tw=0.6, hf=[20, -66], hb=[17, -67], far_glove_front=False,
            shoeb="ball", toeb=[-3, -1], pf=[-0.2, 1], pb=[-0.2, 1])
KN_SOBE = P(KN_ARMA, dx=0.0, hip=[3, -38], top=[3, -62], head=[6, -72], toeb=[10, -18], shoeb="flat", angb=60.0,
            kb=[1, -0.5], hf=[22, -65], hb=[19, -65], shoef="ball", toef=[13, -1], legs_swap=True)
KN_CONTATO = P(KN_SOBE, dx=KN_DX, hip=[6, -39], top=[3, -62], head=[6, -72], tw=0.2, toeb=[18, -17], angb=80.0,
               kb=[1, -0.9], hf=[23, -62], hb=[20, -63], toef=[12, -3], hc=[C[0] - FACE - KN_DX, C[1]])
KN_SEGURA = P(KN_CONTATO, toeb=[18, -16], hf=[23, -61], hb=[20, -62])
KN_DESCE = P(KN_SOBE, dx=1.0, toeb=[6, -6], angb=20.0, toef=[13, -1], hf=[20, -64], hb=[17, -65])
KN_POUSA = P(GUARDA, dx=0.0, hip=[-1, -37], top=[0, -61], head=[3, -71], toeb=[-4, -1], shoeb="ball")

# ---- CANELA NO BAIXO (chute baixo no aparador da coxa): o do 7b1, 5 px mais perto e 3 px mais baixo
LK_DX = 3.0
LK_PASSO = P(GUARDA, hip=[3, -37], top=[3, -61], head=[6, -71], tw=0.2, toef=[20, -1], shoef="flat", shoeb="ball",
             toeb=[-3, -1], hf=[19, -65], hb=[6, -62])
LK_ARMA = P(LK_PASSO, dx=2.0, hip=[8, -38], top=[5, -62], head=[8, -72], tw=-0.4, shoef="ball", toeb=[10, -15], shoeb="flat",
            angb=40.0, kb=[1, -0.4], hf=[23, -64], hb=[2, -52], pb=[0.4, 1], legs_swap=True)
LK_CONTATO = P(LK_ARMA, dx=LK_DX, hip=[13, -36], top=[7, -60], head=[9, -70], tw=-0.8, toeb=[50, -14], angb=-6.0, kb=[1, 0.3],
               hf=[25, -61], hb=[1, -47], hc=[LO[0] - FACE - LK_DX, LO[1]])
LK_PASSA = P(LK_CONTATO, hip=[12, -36], top=[6, -60], head=[8, -70], toeb=[48, -10], angb=0.0, hb=[1, -48])
LK_VOLTA = P(LK_ARMA, dx=3.0, hip=[6, -38], top=[4, -62], head=[7, -72], toeb=[8, -14], angb=50.0, hb=[4, -58], hf=[16, -66])
LK_POUSA = P(GUARDA, dx=1.0, hip=[1, -37], top=[1, -61], head=[4, -71], toef=[17, -1], shoef="flat", toeb=[-4, -1])

# ---- CHUTE RODADO no aparador baixo (3ª canela sem errar): o rodado de verdade, com passo e o corpo inteiro girando.
# Contato no MESMO alvo da canela (o clique foi no aparador baixo); passa do alvo e o corpo termina o giro.
SP_DX = 6.0
SP_PASSO = P(GUARDA, hip=[3, -37], top=[4, -61], head=[7, -71], tw=0.3, toef=[25, -1], shoef="flat", shoeb="ball",
             toeb=[-2, -1], hf=[17, -66], hb=[10, -66])
SP_ARMA = P(GUARDA, dx=6.0, hip=[4, -39], top=[1, -62], head=[4, -72], tw=-0.6, toef=[17, -1], shoef="ball",
            toeb=[8, -22], shoeb="flat", angb=30.0, kb=[1, -0.8], hf=[13, -67], hb=[-3, -50], pb=[0.5, 1],
            far_glove_front=False, legs_swap=True)
SP_SOBE = P(SP_ARMA, dx=8.0, hip=[9, -38], top=[3, -61], head=[5, -71], tw=-1.0, toef=[14, -1], toeb=[24, -34],
            angb=10.0, kb=[1, -0.8], hb=[-9, -46], hf=[16, -64])
SP_CONTATO = P(SP_SOBE, dx=SP_DX, hip=[13, -36], top=[4, -60], head=[6, -70], hrot=-4.0, tw=-1.4, toef=[13, -1],
               toeb=[50, -13], angb=-6.0, kb=[1, 0.3], hf=[18, -62], hb=[-12, -44], hc=[LO[0] - FACE - SP_DX, LO[1]],
               face="normal")
SP_PASSA = P(SP_CONTATO, hip=[13, -37], top=[2, -61], head=[4, -71], hrot=-2.0, tw=-1.8, toeb=[47, -4], angb=10.0,
             kb=[1, 0.6], hb=[-10, -48])
SP_GIRA = P(SP_PASSA, dx=9.0, hip=[8, -38], top=[5, -61], head=[8, -71], hrot=0.0, tw=-1.4, toeb=[24, -6],
            angb=30.0, kb=[1, 0.3], hf=[13, -67], hb=[4, -60])
SP_POUSA = P(GUARDA, dx=8.0, hip=[4, -37], top=[5, -61], head=[8, -71], tw=-0.6, toef=[15, -1], shoef="flat",
             toeb=[12, -1], shoeb="ball", hf=[13, -67], hb=[10, -68])
SP_RECUA = P(GUARDA, dx=4.0, toeb=[-2, -1], shoeb="ball")


def raspao(contato, **mudar):
    """DE RASPÃO: o aparador já baixou, o golpe passa um pouco do ponto, sem segurar, e o corpo vai junto."""
    q = P(contato, **mudar)
    q["hc"] = [0, 0]
    return q


moves = {
    "pads_jab": anim(5, 16.0, [
        KP(0, GUARDA),
        KP(1, JB_ARMA, "out"),
        KP(2, JB_CONTATO, "in", hold=1),
        KP(3, JB_VOLTA, "out"),
        KP(4, GUARDA, "inout"),
    ], 2, "Aparador, SOCO no alto: 0 guarda, 1 o ombro recua um nada, 2 CONTATO (jab de baixo para cima na face do aparador "
          "alto; segura 1 quadro), 4 guarda.", hit_key="hc", lag={"hf": 0.3}),
    "pads_elbow": anim(7, 18.0, [
        KP(0, GUARDA),
        KP(1, EL_ARMA, "out"),
        KP(2, EL_PASSO, "inout"),
        KP(3, EL_CONTATO, "in", hold=1),
        KP(4, EL_SEGURA, "out"),
        KP(5, EL_RECUA, "inout"),
        KP(6, GUARDA, "inout"),
    ], 3, "Aparador, COTOVELO no meio (pose nova, só do minigame; não entra no moves.json): 1 passo para dentro, 2 o braço da "
          "frente dobra fechado (luva na têmpora), 3 CONTATO da ponta do cotovelo na horizontal, na altura do ombro (segura), "
          "5 recua o passo, 6 guarda.", hit_key="hc", lag={"ef": 0.25, "hf": 0.2}),
    "pads_knee": anim(7, 16.0, [
        KP(0, GUARDA),
        KP(1, KN_ARMA, "out"),
        KP(2, KN_SOBE, "inout"),
        KP(3, KN_CONTATO, "in", hold=1),
        KP(4, KN_SEGURA, "out"),
        KP(5, KN_DESCE, "inout"),
        KP(6, KN_POUSA, "inout"),
    ], 3, "Aparador, JOELHADA no peito (aparador grande): 1 as mãos vão ao ombro dele, 2 o joelho de trás sobe, 3 CONTATO "
          "(joelho na horizontal, quadril para a frente; segura), 5 desce, 6 guarda.", hit_key="hc", lag={"toeb": 0.2, "angb": 0.2}),
    "pads_low": anim(8, 18.0, [
        KP(0, GUARDA),
        KP(1, LK_PASSO, "out"),
        KP(2, LK_ARMA, "inout"),
        KP(3, LK_CONTATO, "in", hold=1),
        KP(4, LK_PASSA, "out"),
        KP(5, LK_VOLTA, "inout"),
        KP(6, LK_POUSA, "inout"),
        KP(7, GUARDA, "inout"),
    ], 3, "Aparador, CANELA no baixo: 1 passo do pé da frente para fora, 2 gira o quadril e o joelho de trás sobe, 3 CONTATO "
          "da canela no aparador da coxa (segura), 5 o joelho volta, 6 pousa, 7 guarda.", hit_key="hc",
         lag={"toeb": 0.25, "angb": 0.25, "hb": 0.15, "top": 0.05}),
    "pads_spin": anim(11, 16.0, [
        KP(0, GUARDA),
        KP(1, SP_PASSO, "out"),
        KP(2, SP_ARMA, "inout"),
        KP(3, SP_SOBE, "in"),
        KP(4, SP_CONTATO, "in", hold=2),
        KP(5, SP_PASSA, "out"),
        KP(6, SP_GIRA, "inout"),
        KP(7, SP_POUSA, "inout"),
        KP(9, SP_RECUA, "inout"),
        KP(10, GUARDA, "inout"),
    ], 4, "Aparador, CHUTE RODADO (3ª canela sem errar): o rodado de verdade no aparador BAIXO (é ali que o jogador clicou): "
          "1 passo do pé da frente, 2 o pé de apoio planta e gira, o braço de trás varre para baixo, 3 a perna vem armada, "
          "4 CONTATO da canela com o corpo todo (segura 2 quadros), 5 passa do alvo, 6 termina o giro, 7 pousa na frente, "
          "9 recua o passo, 10 guarda.", hit_key="hc", lag={"toeb": 0.2, "angb": 0.2, "hb": 0.1}),
    # ---- DE RASPÃO (clique fora do aparador): o mesmo golpe, sem segurar o contato e passando um pouco do ponto
    "pads_jab_graze": anim(5, 16.0, [
        KP(0, GUARDA),
        KP(1, JB_ARMA, "out"),
        KP(2, raspao(JB_CONTATO, hf=[H[0] - 4, H[1] + 2], top=[5, -62], head=[8, -71], tw=1.3), "in"),
        KP(3, P(JB_VOLTA, hf=[16, -66], head=[4, -71]), "out"),
        KP(4, GUARDA, "inout"),
    ], 2, "Aparador, SOCO de raspão: o aparador já baixou; o jab passa do ponto (sem segurar) e volta.", hit_key="hc",
         lag={"hf": 0.3}),
    "pads_elbow_graze": anim(6, 18.0, [
        KP(0, GUARDA),
        KP(1, EL_ARMA, "out"),
        KP(2, EL_PASSO, "inout"),
        KP(3, raspao(EL_CONTATO, ef=[M[0] - FACE - EL_DX + 1.0, M[1] + 1.0], top=[6, -61], head=[9, -70], hrot=6.0), "in"),
        KP(4, EL_RECUA, "out"),
        KP(5, GUARDA, "inout"),
    ], 3, "Aparador, COTOVELO de raspão: o cotovelo corta o ar onde estava o aparador (sem segurar) e o corpo recua.",
         hit_key="hc", lag={"ef": 0.25, "hf": 0.2}),
    "pads_knee_graze": anim(6, 16.0, [
        KP(0, GUARDA),
        KP(1, KN_ARMA, "out"),
        KP(2, KN_SOBE, "inout"),
        KP(3, raspao(KN_CONTATO, toeb=[20, -18], hip=[7, -39], top=[4, -62], head=[7, -72]), "in"),
        KP(4, KN_DESCE, "out"),
        KP(5, KN_POUSA, "inout"),
    ], 3, "Aparador, JOELHADA de raspão: o joelho sobe no vazio (sem segurar) e desce.", hit_key="hc",
         lag={"toeb": 0.2, "angb": 0.2}),
    "pads_low_graze": anim(7, 18.0, [
        KP(0, GUARDA),
        KP(1, LK_PASSO, "out"),
        KP(2, LK_ARMA, "inout"),
        KP(3, raspao(LK_CONTATO, toeb=[51, -9], angb=4.0, tw=-1.1), "in"),
        KP(4, P(LK_PASSA, toeb=[44, -6], tw=-1.2), "out"),
        KP(5, LK_POUSA, "inout"),
        KP(6, GUARDA, "inout"),
    ], 3, "Aparador, CANELA de raspão: a perna varre o ar baixo (sem segurar), o giro passa um pouco e ela pousa.",
         hit_key="hc", lag={"toeb": 0.25, "angb": 0.25, "hb": 0.15}),
}

# ================================================================== OSMAR (espaço LOCAL dele, virado à direita; o gerador espelha)
# Alvos no espaço do Osmar
OH, OM, OC, OL = (local_osmar(ALVOS[k]) for k in ("high", "mid", "chest", "low"))
OB = {"hip": [-1, -36], "top": [1, -59], "head": [4, -69], "hrot": 0.0, "tw": 0.4,
      "hf": [9, -41], "hb": [7, -42], "pf": [-0.3, 1], "pb": [-0.3, 1], "far_glove_front": False,
      "shoef": "flat", "shoeb": "flat", "toef": [12, -1], "toeb": [-6, -1], "kf": [1, 0.2], "kb": [1, 0.2],
      "angf": 0.0, "angb": 0.0, "dx": 0.0, "face": "normal",
      # aparadores: centro (espaço local, sem o dx), "near" = braço da frente (perto da câmera), "far" = de trás
      "pad_near": [13, -37], "pad_far": [11, -39], "pad_near_kind": "v", "pad_far_kind": "v",
      "pad_far_layer": "front", "active": ""}


def O(base=None, **o):
    d = copy.deepcopy(base if base is not None else OB)
    d.update(o)
    return d


def resp(q, dy=1):
    """respiração: ombros, cabeça, mãos e aparadores 1 px acima."""
    d = copy.deepcopy(q)
    for k in ("top", "head", "hf", "hb", "pad_near", "pad_far"):
        d[k] = [d[k][0], d[k][1] - dy]
    return d


def desloca(q, dxp, keys=("hf", "pad_near")):
    d = copy.deepcopy(q)
    for k in keys:
        d[k] = [d[k][0] + dxp[0], d[k][1] + dxp[1]]
    return d


# GUARDA com os aparadores baixos (na frente da barriga, de pé, faces para o lutador)
OS_G = O()
# o aparador que NÃO está levantado fica atrás do quadril (braço de trás caído): não disputa com o alvo
ATRAS = {"hb": [-3, -35], "pb": [-0.6, 1], "pad_far": [-5, -30], "pad_far_layer": "back"}
# ALTO: braço da frente esticado para a frente e para cima, aparador na altura da cabeça do lutador
OS_H = O(OB, hip=[0, -37], top=[3, -60], head=[6, -70], tw=0.5, hf=[OH[0] - 4, OH[1] - 2], pf=[0.2, 1],
         pad_near=OH, toef=[14, -1], face="focus", active="near", **ATRAS)
OS_H0 = O(OS_H, hf=[12, -52], pad_near=[16, -50], top=[2, -60], head=[5, -70])
OS_H1 = O(OS_H, hf=[OH[0] - 7, OH[1] + 4], pad_near=[OH[0] - 3, OH[1] + 3])
# MEIO: antebraço da frente em pé, o aparador na frente do ombro (como se segura para o cotovelo)
OS_M = O(OB, hip=[0, -37], top=[2, -60], head=[5, -70], tw=0.4, hf=[OM[0] - 3, OM[1] - 5], pf=[0.5, 1],
         pad_near=OM, face="focus", active="near", **ATRAS)
OS_M0 = O(OS_M, hf=[9, -46], pad_near=[12, -44])
OS_M1 = O(OS_M, hf=[OM[0] - 2, OM[1] - 2], pad_near=[OM[0] + 1, OM[1] + 2])
# PEITO: os dois aparadores juntos (o "aparador grande"), braços para a frente, quadril para trás, joelhos dobrados
OS_C = O(OB, hip=[-3, -35], top=[3, -57], head=[7, -67], tw=0.5, hf=[OC[0] - 5, OC[1] - 2], hb=[OC[0] - 6, OC[1] - 4],
         pf=[0.2, 1], pb=[0.2, 1], pad_near=OC, pad_far=OC, pad_near_kind="double", pad_far_kind="none",
         toef=[13, -1], toeb=[-8, -1], kf=[1, 0.4], kb=[1, 0.4], face="focus", active="both")
OS_C0 = O(OS_C, hf=[12, -42], hb=[11, -44], pad_near=[17, -39], pad_far=[17, -39], hip=[-2, -36], top=[2, -58], head=[5, -68])
OS_C1 = O(OS_C, hf=[OC[0] - 7, OC[1] - 2], hb=[OC[0] - 8, OC[1] - 4], pad_near=[OC[0] - 2, OC[1]], pad_far=[OC[0] - 2, OC[1]])
# BAIXO: agacha e leva o aparador da frente para a coxa da frente
OS_L = O(OB, hip=[0, -33], top=[4, -55], head=[7, -65], tw=0.4, hf=[OL[0] - 3, OL[1] - 7], pf=[0.3, -1],
         pad_near=OL, toef=[12, -1], kf=[1, 0.5], kb=[1, 0.3], face="focus", active="near", **ATRAS)
OS_L0 = O(OS_L, hf=[10, -36], pad_near=[13, -32], hip=[-1, -35], top=[2, -58], head=[5, -68])
OS_L1 = O(OS_L, hf=[OL[0] - 3, OL[1] - 10], pad_near=[OL[0], OL[1] - 3], hip=[0, -34], top=[3, -56], head=[6, -66])

LEVANTA = {"high": [OS_H0, OS_H1, OS_H], "mid": [OS_M0, OS_M1, OS_M], "chest": [OS_C0, OS_C1, OS_C], "low": [OS_L0, OS_L1, OS_L]}
RECUO = 3   # o aparador recua 3 px no impacto


def recebe(q, k=RECUO, corpo=1):
    """o golpe empurra o aparador (e a mão) para trás; o corpo absorve 1 px."""
    d = copy.deepcopy(q)
    for key in ("hf", "pad_near") + (("hb", "pad_far") if q["active"] == "both" else ()):
        d[key] = [d[key][0] - k, d[key][1]]
    for key in ("top", "head"):
        d[key] = [d[key][0] - corpo, d[key][1]]
    d["face"] = "effort"
    return d


osmar = {"pads_osmar_guard": {"fps": 4.0, "loop": True, "frames": [OS_G, resp(OS_G), resp(OS_G), OS_G],
                              "_ideia": "GUARDA: os dois aparadores baixos na frente da barriga, respira (loop)."}}
for pos, (f0, f1, f2) in LEVANTA.items():
    osmar["pads_osmar_up_%s" % pos] = {
        "fps": 14.0, "loop": True, "loop_from": 2, "frames": [f0, f1, f2, copy.deepcopy(f2)], "shine": [2, 3],
        "_ideia": "LEVANTA o aparador (%s): 0-1 sobe, 2-3 parado lá (loop 2-3; no de ouro o brilho troca entre 2 e 3). "
                  "BAIXAR = tocar 2, 1, 0 e voltar à guarda (passou, ou depois do acerto)." % pos}
    osmar["pads_osmar_hit_%s" % pos] = {
        "fps": 16.0, "loop": False, "frames": [recebe(f2), recebe(f2, 1, 0), copy.deepcopy(f2)], "shine": [2],
        "_ideia": "RECEBE o golpe (%s): 0 o aparador recua 3 px e o corpo absorve (começa no hit_frame do golpe), 1 volta, "
                  "2 parado lá." % pos}
    isso = copy.deepcopy(f2)
    isso.update({"face": "shout", "hrot": -6.0, "head": [f2["head"][0] - 1, f2["head"][1] - 1]})
    isso2 = copy.deepcopy(isso)
    isso2["face"] = "shout2"
    osmar["pads_osmar_isso_%s" % pos] = {
        "fps": 12.0, "loop": False, "frames": [recebe(f2), recebe(f2, 1, 0), isso, isso2, isso, copy.deepcopy(f2)],
        "gold": True, "shine": [2, 3, 4],
        "_ideia": "OURO, \"ISSO!\" (%s): 0 recebe, 1 volta, 2-4 levanta o queixo e grita (boca aberta; o balão ISSO! sai "
                  "da cabeça), 5 parado lá." % pos}
    # fora: baixa o aparador antes do golpe e balança a cabeça (cômico, sem dor)
    g1 = O(OS_G, face="tsk")
    sh_a = O(g1, head=[3, -69], hrot=-7.0)
    sh_b = O(g1, head=[5, -69], hrot=7.0)
    meio = copy.deepcopy(f1)
    meio["face"] = "tsk"
    osmar["pads_osmar_miss_%s" % pos] = {
        "fps": 12.0, "loop": False, "frames": [meio, g1, sh_a, sh_b, sh_a, sh_b, O(OS_G)],
        "_ideia": "FORA (%s): 0 o aparador baixa antes do golpe chegar, 1 guarda, 2-5 balança a cabeça (\"tsc, tsc\"), "
                  "6 guarda." % pos}

# recebe o CHUTE RODADO no aparador baixo: recua um passo, quase cai, ri
SR0 = recebe(OS_L, 4, 2)
SR0["face"] = "whoa"
SR1 = O(OS_L, dx=-5.0, hip=[0, -34], top=[-3, -56], head=[-1, -66], hf=[OL[0] - 7, OL[1] - 9], pad_near=[OL[0] - 4, OL[1] - 2],
        toef=[10, -3], shoef="ball", toeb=[-8, -1], kf=[1, 0.3], face="whoa", hb=[-10, -46], pad_far=[-12, -41])
SR2 = O(SR1, dx=-9.0, hip=[-1, -35], top=[-7, -57], head=[-6, -67], hrot=-10.0, hf=[6, -50], pad_near=[10, -48],
        pf=[0.2, 1], hb=[-14, -63], pb=[-0.3, -1], pad_far=[-16, -58], toef=[12, -8], shoef="flat", angf=-20.0, kf=[1, -0.4])
SR3 = O(OS_G, dx=-9.0, hip=[-1, -36], top=[0, -59], head=[3, -69], toeb=[-7, -1], face="laugh", **ATRAS)
SR4 = resp(O(SR3, face="laugh2"))
SR5 = O(OS_G, dx=-4.0, face="laugh")
osmar["pads_osmar_spin"] = {
    "fps": 10.0, "loop": False, "frames": [SR0, SR1, SR2, SR3, SR4, SR3, SR4, SR5, O(OS_G)],
    "_ideia": "Recebe o CHUTE RODADO no aparador baixo (começa no hit_frame do pads_spin): 0 o aparador afunda e o corpo "
              "chacoalha, 1 recua um passo, 2 quase cai (tronco para trás, braço de trás abre), 3-6 se apruma e RI, 7 volta o "
              "passo, 8 guarda."}

# ================================================================== conferência dos contatos (IK) e das distâncias
def confere():
    ok = True
    ids = list(ALVOS)
    for i in range(len(ids)):
        for j in range(i + 1, len(ids)):
            a, b = ALVOS[ids[i]], ALVOS[ids[j]]
            d = math.hypot(a[0] - b[0], a[1] - b[1])
            flag = "" if d * ESCALA >= 64 else "  <-- MENOS DE 64 px NA TELA"
            ok = ok and d * ESCALA >= 64
            print("  %s-%s: %.1f px nativo = %.0f px na tela%s" % (ids[i], ids[j], d, d * ESCALA, flag))
    contatos = {"pads_jab": ("hf", JB_CONTATO, H), "pads_elbow": ("ef", EL_CONTATO, M), "pads_knee": ("knee", KN_CONTATO, C),
                "pads_low": ("shin", LK_CONTATO, LO), "pads_spin": ("shin", SP_CONTATO, LO)}
    for nm, (parte, q, alvo) in contatos.items():
        c = corpo(q)
        face = [alvo[0] - FACE, alvo[1]]
        if parte == "hf":
            pt = [c["hf"][0] + 5, c["hf"][1]]
            extra = "braço %.1f (máx 25)" % math.hypot(*sub(c["hf"], c["sf"]))
        elif parte == "ef":
            pt = [c["ef"][0] + 2.5, c["ef"][1]]
            extra = "ombro->cotovelo %.1f (12), cotovelo->luva %.1f (13)" % (math.hypot(*sub(c["ef"], c["sf"])),
                                                                            math.hypot(*sub(c["hf"], c["ef"])))
        elif parte == "knee":
            pt = [c["knee"][0] + 3, c["knee"][1]]
            extra = "joelho em (%.1f, %.1f)" % tuple(c["knee"])
        else:
            k, a = c["knee"], c["ankle"]
            # ponto da canela mais perto da face do aparador
            d = sub(a, k)
            t = max(0.0, min(1.0, ((face[0] - k[0]) * d[0] + (face[1] - k[1]) * d[1]) / (d[0] ** 2 + d[1] ** 2)))
            pt = add(k, mul(d, t))
            pt = [pt[0] + 2, pt[1]]
            extra = "joelho (%.1f, %.1f) tornozelo (%.1f, %.1f)" % (k[0], k[1], a[0], a[1])
        err = math.hypot(pt[0] - face[0], pt[1] - face[1])
        print("  %-11s contato (%.1f, %.1f) x face (%.1f, %.1f): erro %.1f px  [%s]" % (nm, pt[0], pt[1], face[0], face[1], err, extra))
    return ok


print("alvos e contatos:")
confere()
dados = {
    "_sobre": "Polimento 2d (Aparador): poses em dados. moves = discípulo (make_golpes_jogador.gd, FC_LUTADOR=disc FC_CAMADAS=1 "
              "FC_GOLPES=este arquivo); osmar = make_arte_polimento2d.gd (espaço local do Osmar, virado à direita; o gerador "
              "espelha). Autoria: tools/art/poses_p2d.py. Pivô do lutador (0,0), do Osmar (%d,0); a tela desenha tudo x%d. "
              "pad_near/pad_far = centro dos aparadores (local, sem o dx); pad_*_kind v|double|none; pad_far_layer front|back; "
              "active = qual aparador é o levantado (near|both|'')." % (PADS_GAP, ESCALA),
    "geometria": {"gap": PADS_GAP, "scale": ESCALA, "targets": ALVOS, "face_offset": FACE},
    "moves": moves, "osmar": osmar,
}
with open(os.path.join(AQUI, "golpes_p2d.json"), "w", encoding="utf-8") as f:
    json.dump(dados, f, ensure_ascii=False, indent=1)
print("ok golpes_p2d.json: %d golpes do lutador, %d folhas do Osmar" % (len(moves), len(osmar)))
