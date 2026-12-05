# Polimento 2c (Diretor de Arte, skill padrao-personagem): poses da Demonstração na praça -> tools/art/golpes_p2c.json.
# As poses são DADOS (mesmo formato do golpes_7a2.json); este script só evita digitar o mesmo dicionário 100 vezes.
# Rodar: python tools/art/poses_p2c.py   (grava tools/art/golpes_p2c.json; não mexe em mais nada)
# Seções:
#   garage  -> discípulo quebrando a pilha (make_golpes_jogador.gd com FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=este json).
#              3/4 da sala, mãos NUAS (as 5 luvas dão o mesmo corpo, como na Panfletagem). Quadro 72x88, pivô (24,83).
#   publico -> o público em semicírculo (make_arte_polimento2c.gd). 3/4, escala da sala, quadro 48x76, pivô (24,71).
# Contrato com a pilha (make_arte_polimento2c.gd): pivô da pilha = pivô do lutador + (16, 3); topo da pilha de n unidades
# = 13 + 5n px acima do chão da pilha (18, 23, 28), igual para tábua, telha e tijolo.
import json, os, copy, math

AQUI = os.path.dirname(os.path.abspath(__file__))
PILE_DX, PILE_DY = 19, 3


def topo(n):
    return 13 + 5 * n


def mao_no_topo(n):
    """y (relativo ao pivô do lutador) do centro do punho apoiado em cima da pilha de n unidades."""
    return PILE_DY - topo(n) - 3


# ------------------------------------------------------------------ LUTADOR (3/4, virado para a câmera/direita)
GB = {"hip": [0, -31], "top": [1, -50], "head": [1, -57], "sl": [-7, -47], "sr": [8, -47], "toel": [-3, 0], "toer": [10, 0],
      "hl": [-8, -28], "hr": [9, -28], "stl": "open", "str": "open", "pl": [-0.6, 1], "pr": [0.4, 1], "face": "normal"}


def GF(**o):
    d = copy.deepcopy(GB)
    d.update(o)
    return d


def sobe(q, dy=1):
    """respiração: ombros, cabeça e mãos 1 px acima (nunca o corpo todo)."""
    d = copy.deepcopy(q)
    for k in ("top", "head", "sl", "sr", "hl", "hr"):
        d[k] = [d[k][0], d[k][1] - dy]
    return d


PARADO = GF()
# carregando: o punho sobe; a mão esquerda mira o meio da pilha (medida), os joelhos dobram
C0 = GF(hip=[1, -30], top=[2, -49], head=[2, -56], sl=[-6, -46], sr=[9, -46], toel=[-4, 0], toer=[11, 0],
        hl=[5, -35], hr=[14, -45], str="fist", pr=[1, 0.6], kl=[-0.6, 0], kr=[0.8, 0], face="focus")
C1 = GF(hip=[1, -30], top=[1, -50], head=[1, -57], sl=[-6, -47], sr=[8, -48], toel=[-4, 0], toer=[11, 0],
        hl=[6, -35], hr=[13, -58], str="fist", pr=[1, 0.2], kl=[-0.6, 0], kr=[0.8, 0], face="focus")
C2 = GF(hip=[0, -31], top=[0, -51], head=[0, -58], sl=[-7, -48], sr=[7, -49], toel=[-4, 0], toer=[11, 0],
        hl=[6, -36], hr=[9, -67], str="fist", pr=[1, 0], kl=[-0.6, 0], kr=[0.8, 0], face="focus")
# meio do golpe: o braço estendido faz o arco por fora; a mão de trás recolhe para o quadril (força)
MEIO = GF(hip=[2, -28], top=[5, -46], head=[6, -53], sl=[-3, -44], sr=[11, -43], toel=[-5, 0], toer=[12, 0],
          hl=[-6, -34], hr=[26, -50], str="fist", pr=[0.2, -1], kl=[-0.7, 0], kr=[0.9, 0], face="effort")


def contato(y):
    """corpo descendo até o punho chegar em y (no meio da pilha, x 16): quanto mais baixo, mais agacha."""
    k = max(0.0, min(1.0, (y - mao_no_topo(3)) / float(mao_no_topo(1) - mao_no_topo(3))))   # 0 = pilha alta, 1 = baixa
    hy = -29 + 3 * k
    ty = -46 + 5 * k
    return GF(hip=[round(1 + k, 1), round(hy, 1)], top=[round(6 + 2 * k, 1), round(ty, 1)], head=[round(7 + 2 * k, 1), round(ty - 7, 1)],
              sl=[round(-3 + 2 * k, 1), round(ty + 3, 1)], sr=[round(13 + 2 * k, 1), round(ty + 3, 1)],
              toel=[-5, 0], toer=[12, 0], hl=[-7, -32], hr=[PILE_DX, y], str="fist", pr=[1, 0], kl=[-0.7, 0], kr=[0.9, 0],
              face="effort")


BAIXO = contato(mao_no_topo(1))
garage = {
    "demo_idle": {"_ideia": "Demonstração, parado ao lado da pilha: mãos soltas, respira (loop).",
                  "fps": 5.0, "hit_frame": 0, "hit_hand": "hr", "pivot": [24, 83], "frame_size": [72, 88], "foco_saco": [0, 0],
                  "loop": True, "frames": [PARADO, sobe(PARADO), sobe(PARADO), PARADO]},
    "demo_charge": {"_ideia": "CARREGANDO: o punho sobe (0 começo, 1 meio, 2 lá em cima, tenso); a mão esquerda mira o meio da pilha. "
                              "Quadro pela barra: floor(p * 3), o 2 fica parado até soltar.",
                    "fps": 0.0, "hit_frame": 0, "hit_hand": "hr", "pivot": [24, 83], "frame_size": [72, 88], "foco_saco": [0, 0],
                    "frames": [C0, C1, C2]},
    "demo_strike": {"_ideia": "QUEBROU: martelo de cima para baixo, atravessa a pilha (contato no 2, a pilha troca pela quebrada), "
                              "segura, levanta e fica de pé com cara de satisfeito.",
                    "fps": 14.0, "hit_frame": 2, "hit_hand": "hr", "pivot": [24, 83], "frame_size": [72, 88], "foco_saco": [0, 0],
                    "frames": [C2, MEIO, BAIXO, dict(copy.deepcopy(BAIXO), hr=[PILE_DX, mao_no_topo(1) + 1]),
                               GF(hip=[1, -29], top=[4, -47], head=[4, -54], sl=[-5, -45], sr=[11, -45], toel=[-5, 0], toer=[12, 0],
                                  hl=[-7, -30], hr=[14, -30], str="fist", kl=[-0.7, 0], kr=[0.9, 0], face="joy"),
                               GF(top=[1, -51], head=[1, -58], sl=[-7, -48], sr=[8, -48], hl=[-8, -29], hr=[9, -29], face="joy")]},
    "demo_miss_late": {"_ideia": "TARDE (bateu no ar): passou do ponto, o martelo passa da ponta da pilha, ele dá meio passo, quase "
                                 "perde o equilíbrio (calcanhar sobe, braço de trás abre) e volta sem graça. Sem dor.",
                       "fps": 12.0, "hit_frame": 2, "hit_hand": "hr", "pivot": [24, 83], "frame_size": [72, 88], "foco_saco": [0, 0],
                       "frames": [C2,
                                  GF(hip=[3, -29], top=[7, -46], head=[9, -53], sl=[-1, -44], sr=[14, -43], toel=[-4, 0], toer=[13, 0],
                                     hl=[-8, -38], hr=[30, -45], str="fist", pr=[0.2, -1], kl=[-0.7, 0], kr=[0.9, 0], face="effort"),
                                  GF(hip=[10, -26], top=[18, -40], head=[20, -47], sl=[10, -38], sr=[24, -37], toel=[-3, 0], toer=[23, 0],
                                     shoel="34ball", hl=[-4, -50], hr=[40, -22], str="fist", pl=[-1, 0.3], pr=[1, 0],
                                     kl=[-0.3, 0], kr=[1, 0], face="whoa"),
                                  GF(hip=[7, -27], top=[14, -42], head=[15, -49], sl=[6, -40], sr=[20, -39], toel=[-3, 0], toer=[22, 0],
                                     shoel="34ball", hl=[-8, -46], hr=[32, -30], str="fist", pl=[-1, 0.3], kl=[-0.3, 0], kr=[1, 0],
                                     face="whoa"),
                                  GF(hip=[4, -30], top=[7, -48], head=[7, -55], sl=[0, -45], sr=[14, -45], toel=[-3, 0], toer=[16, 0],
                                     hl=[-6, -36], hr=[18, -33], kr=[1, 0], face="huh"),
                                  GF(hip=[1, -31], top=[2, -50], head=[2, -57], sl=[-6, -47], sr=[9, -47], toer=[11, 0],
                                     hl=[-7, -30], hr=[10, -30], face="huh")]},
}
for n in (1, 2, 3):
    E = contato(mao_no_topo(n))
    E2 = dict(copy.deepcopy(E), face="huh", hl=[-6, -31])
    E3 = dict(copy.deepcopy(E2), head=[E2["head"][0] + 1, E2["head"][1]])
    garage["demo_miss_early_%d" % n] = {
        "_ideia": "CEDO com %d unidade(s) na pilha: o martelo desce fraco, a mão BATE EM CIMA e fica parada; ele olha a mão "
                  "e a pilha com cara de 'ué' (segurar o último quadro até a pausa acabar). Sem dor, sem sacudir a mão." % n,
        "fps": 12.0, "hit_frame": 2, "hit_hand": "hr", "pivot": [24, 83], "frame_size": [72, 88], "foco_saco": [0, 0],
        "frames": [C2, MEIO, E, E, E2, E3]}

# ------------------------------------------------------------------ PÚBLICO (3/4, escala da sala, 48x76, pivô 24,71)
P34 = {"view": "34", "hip": [0, -31], "top": [1, -50], "head": [1, -57], "sl": [-7, -47], "sr": [8, -47], "toel": [-2, 0],
       "toer": [8, 0], "hl": [-8, -28], "hr": [9, -28], "stl": "open", "str": "open", "pl": [-0.2, 1], "pr": [0.2, 1],
       "face": "normal"}
# criança: mesma cabeça, corpo menor (pontos escalados; a cabeça não encolhe)
ESCALA = {"menino": 0.74}
PONTOS = ("hip", "top", "head", "sl", "sr", "toel", "toer", "hl", "hr", "el", "er")


def Q(tipo, **o):
    d = copy.deepcopy(P34)
    d.update(o)
    f = ESCALA.get(tipo, 1.0)
    if f != 1.0:
        for k in PONTOS:
            if k in d:
                d[k] = [round(d[k][0] * f, 1), round(d[k][1] * f, 1)]
        d["head"] = [d["head"][0], d["head"][1] - 1]
    return d


def resp(tipo, base):
    a = Q(tipo, **base)
    b = copy.deepcopy(a)
    for k in ("top", "head", "sl", "sr"):
        b[k] = [b[k][0], b[k][1] - 1]
    for k in ("hl", "hr"):
        b[k] = [b[k][0], b[k][1] - 1]
    return [a, b, copy.deepcopy(b), copy.deepcopy(a)]


# olhando: cada um com o seu jeito (lê de longe como gente diferente)
OLHA = {
    "estudante": {"hl": [-4, -31], "hr": [6, -31], "stl": "none", "str": "none", "pl": [-1, 0.4], "pr": [1, 0.4]},  # mão no bolso
    "senhora": {"hl": [1, -34], "hr": [4, -34], "pl": [-1, 0.6], "pr": [1, 0.6]},                                    # mãos juntas
    "trabalhador": {"hl": [-10, -32], "hr": [11, -32], "stl": "fist", "str": "fist", "pl": [-1, 0], "pr": [1, 0]},   # mão na cintura
    "moca": {"hl": [4, -39], "hr": [-2, -38], "stl": "none", "str": "none", "pl": [-0.6, 1], "pr": [0.6, 1]},        # braço cruzado
    "menino": {},
    "tiozinho": {"hl": [4, -37], "hr": [-2, -36], "stl": "none", "str": "none", "pl": [-0.6, 1], "pr": [0.6, 1]},  # braço cruzado na barriga
    "rapaz": {"hl": [-8, -29], "hr": [9, -29]},
}
TIPOS = list(OLHA.keys())


def palmas(tipo):
    sep = [(-4, 9), (-1, 6), (1, 4), (-1, 6)]
    out = []
    for i, (a, b) in enumerate(sep):
        up = 1 if i == 2 else 0
        out.append(Q(tipo, hl=[a, -42 - up], hr=[b, -42 - up], pl=[-1, 0.6], pr=[1, 0.6], face="joy",
                     top=[1, -50 - up], head=[1, -57 - up], sl=[-7, -47 - up], sr=[8, -47 - up]))
    return out


def uuuh(tipo):
    return [Q(tipo, hl=[-6, -47], hr=[9, -47], pl=[-1, 0.2], pr=[1, 0.2], face="whoa"),
            Q(tipo, top=[0, -50], head=[0, -57], sl=[-8, -47], sr=[7, -47], hl=[-7, -58], hr=[6, -60],
              pl=[-1, 0.2], pr=[1, 0.2], face="whoa"),
            Q(tipo, top=[0, -50], head=[0, -57], sl=[-8, -47], sr=[7, -47], hl=[-7, -58], hr=[6, -60],
              pl=[-1, 0.2], pr=[1, 0.2], face="whoa"),
            Q(tipo, top=[0, -51], head=[0, -58], sl=[-8, -48], sr=[7, -48], hl=[-7, -59], hr=[6, -61],
              pl=[-1, 0.2], pr=[1, 0.2], face="whoa")]


def filma(tipo):
    out = []
    for i in range(4):
        dy = 1 if i == 2 else 0
        out.append(Q(tipo, hl=[2, -53 + dy], hr=[12, -53 + dy], pl=[-1, 0.5], pr=[1, 0.5], prop="phone_rec" if i < 2 else "phone"))
    return out


publico = {}
for t in TIPOS:
    publico["%s_watch" % t] = {"fps": 4.0, "loop": True, "frames": resp(t, OLHA[t]),
                               "_ideia": "OLHANDO: parado, respira; o jeito de cada um (bolso, mãos juntas, cintura, braço cruzado, queixo)."}
    publico["%s_clap" % t] = {"fps": 10.0, "loop": True, "frames": palmas(t), "_ideia": "APLAUDINDO (acerto): palmas na frente do peito."}
    publico["%s_ooh" % t] = {"fps": 8.0, "loop": True, "loop_from": 2, "frames": uuuh(t),
                             "_ideia": "UUUH (erro): mãos na cabeça. Quadros 0-1 uma vez, 2-3 em loop."}
    publico["%s_film" % t] = {"fps": 4.0, "loop": True, "frames": filma(t),
                              "_ideia": "FILMANDO (tijolo): celular deitado na frente do rosto, ponto vermelho piscando."}
publico["vulto_idle"] = {"fps": 3.0, "loop": True,
                         "frames": resp("vulto", {"hl": [-2, -33], "hr": [4, -33], "stl": "none", "str": "none",
                                                  "pl": [-1, 0.5], "pr": [1, 0.5]}),
                         "_ideia": "VULTO DE CAPUZ: parado, mãos no bolso do moletom, rosto na sombra. Não reage a nada."}


# ------------------------------------------------------------------ trava de alcance (braço do discípulo na sala 10+10,5)
def trava(frames, lim):
    for q in frames:
        for m, s in (("hl", "sl"), ("hr", "sr")):
            if m not in q or s not in q:
                continue
            dx, dy = q[m][0] - q[s][0], q[m][1] - q[s][1]
            d = math.hypot(dx, dy)
            if d > lim:
                f = lim / d
                q[m] = [round(q[s][0] + dx * f, 2), round(q[s][1] + dy * f, 2)]
                print("ALCANCE ajustado:", m, round(d, 1))


for g in garage.values():
    trava(g["frames"], 20.4)
for nm, g in publico.items():
    trava(g["frames"], 20.4 * ESCALA.get(nm.split("_")[0], 1.0))

dados = {
    "_sobre": "Polimento 2c (Demonstração na praça): poses em dados. garage = discípulo (make_golpes_jogador.gd, FC_LUTADOR=disc "
              "FC_CAMADAS=1 FC_GOLPES=este arquivo); publico = make_arte_polimento2c.gd. Autoria: tools/art/poses_p2c.py. "
              "Pilha: pivô do lutador + (16,3); topo de n unidades = 13+5n px.",
    "moves": {}, "garage": garage, "publico": publico,
}
with open(os.path.join(AQUI, "golpes_p2c.json"), "w", encoding="utf-8") as f:
    json.dump(dados, f, ensure_ascii=False, indent=1)
print("ok golpes_p2c.json: %d do lutador, %d do público" % (len(garage), len(publico)))
