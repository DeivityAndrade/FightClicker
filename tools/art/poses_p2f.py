# Polimento 2f (Diretor de Arte, skill padrao-personagem): poses da PEGADA (Jiu-jitsu) -> tools/art/golpes_p2f.json.
# As poses são DADOS; este script só evita repetir dicionários, converte as poses do P1a (escala da sala) para a escala
# da luta e espelha o parceiro. Rodar: python tools/art/poses_p2f.py  (grava tools/art/golpes_p2f.json; nada mais).
#
# PARES: cada quadro tem o LUTADOR ("f", virado à direita, espaço do quadro: pivô do par (0,0) no chão) e o PARCEIRO
# ("p", escrito no MESMO espaço do quadro, virado à ESQUERDA; o script espelha para o espaço local dele, que o gerador
# desenha virado à direita e espelha de volta). "front" = peças do parceiro que passam NA FRENTE do lutador e em que
# estágio: M (só na frente do braço/perna de trás do lutador), T (+ tronco e cabeça), L (+ perna da frente), F (tudo).
# Base: posições e passagens do fighter_jj_ground do P1a (make_sprites_jj_chao.gd), escala x1,23 (coxa 14,2 -> 17,5),
# com o parceiro do Choque (humano de quimono) no lugar do boneco.
import json, os, copy

AQUI = os.path.dirname(os.path.abspath(__file__))
S = 1.23


def cv(v):
    """P1a (sala, chão do tatame em y -3) -> luta (chão em y 0)."""
    return [round(v[0] * S, 1), round(min((v[1] + 3) * S, -1.0), 1)]


def F(**o):
    """pose do lutador; vetores com sufixo _ vêm do P1a e são convertidos."""
    d = {"pf": [0, 1], "pb": [0, 1], "face": "normal"}
    for k, v in o.items():
        if k.endswith("_"):
            d[k[:-1]] = cv(v)
        else:
            d[k] = v
    return d


def R(p, **o):
    d = copy.deepcopy(p)
    d.update(o)
    return d


def respira(p, n=1.0):
    d = copy.deepcopy(p)
    hip, top = d["hip"], d["top"]
    dx, dy = top[0] - hip[0], top[1] - hip[1]
    ln = (dx * dx + dy * dy) ** 0.5
    ux, uy = dx / ln * n, dy / ln * n
    d["top"] = [round(top[0] + ux, 1), round(top[1] + uy, 1)]
    if "head" in d:
        d["head"] = [round(d["head"][0] + ux, 1), round(d["head"][1] + uy, 1)]
    return d


VEC = ["hip", "top", "head", "hf", "hb", "toef", "toeb", "kf", "kb", "pf", "pb", "sf", "sb", "ef", "eb"]


def espelha(p):
    d = copy.deepcopy(p)
    for k in VEC:
        if k in d:
            d[k] = [-d[k][0], d[k][1]]
    for k in ("hrot", "angf", "angb", "dx"):
        if k in d:
            d[k] = -d[k]
    return d


def Q(f, p, front=None):
    return {"f": f, "p": espelha(p), "front": front or {}}


# ================================================================== LUTADOR (P1a convertido + poses novas)
L_GUARD = F(hip_=[-4, -15], top_=[-1, -34], toef_=[-15, -4], shoef="kneel", kf=[1, 0], toeb_=[-17, -4], shoeb="kneel",
            kb=[1, 0], hf_=[8, -15], hb_=[6, -17])
L_PASS0 = F(hip_=[-5, -16], top_=[-1, -34], toef_=[-16, -4], shoef="kneel", kf=[1, 0], toeb_=[-18, -4], shoeb="kneel",
            kb=[1, 0], hf_=[5, -25], hb_=[3, -27])
L_PASS1 = F(hip_=[-2, -17], top_=[13, -27], hrot=30.0, toef_=[-13, -4], shoef="kneel", kf=[1, 0.3], toeb_=[-15, -4],
            shoeb="kneel", kb=[1, 0.3], hf_=[3, -11], hb_=[0, -12])
L_SIDE = F(hip_=[5, -16], top_=[21, -21], head_=[27, -25], hrot=40.0, toef_=[-7, -4], shoef="kneel", kf=[1, 0.6],
           toeb_=[-9, -4], shoeb="kneel", kb=[1, 0.6], hf_=[37, -14], hb_=[33, -11])
L_MNT0 = F(hip_=[8, -21], top_=[19, -36], hrot=15.0, toef_=[16, -14], shoef="kneel", angf=-30.0, kf=[1, -0.4],
           toeb_=[-6, -4], shoeb="kneel", kb=[1, 0.3], hf_=[29, -15], hb_=[26, -14])
L_MNT1 = F(hip_=[14, -18], top_=[17, -37], toef_=[10, -4], shoef="kneel", kf=[1, 0], toeb_=[6, -4], shoeb="kneel",
           kb=[1, 0], hf_=[28, -17], hb_=[25, -16])
L_MOUNT = F(hip_=[16, -15], top_=[17, -34], toef_=[10, -4], shoef="kneel", kf=[1, 0], toeb_=[8, -4], shoeb="kneel",
            kb=[1, 0], hf_=[27, -16], hb_=[25, -17])
L_FIN0 = F(hip_=[17, -15], top_=[16, -34], toef_=[10, -4], shoef="kneel", kf=[1, 0], toeb_=[8, -4], shoeb="kneel",
           kb=[1, 0], hf_=[23, -27], hb_=[21, -26])
L_FIN1 = F(hip_=[22, -11], top_=[15, -29], hrot=-12.0, toef_=[42, -22], shoef="flat", angf=40.0, kf=[0.3, -1],
           toeb_=[36, -12], shoeb="flat", angb=30.0, kb=[0.3, -1], hf_=[24, -28], hb_=[22, -27])
L_LOCK = F(hip_=[27, -8], top_=[15, -23], hrot=-25.0, toef_=[53, -1], shoef="flat", angf=20.0, kf=[0.2, -1],
           toeb_=[50, -4], shoeb="flat", angb=20.0, kb=[0.2, -1], hf_=[24, -29], hb_=[22, -28], pf=[-0.3, 1], pb=[-0.3, 1])
L_LOCK2 = R(L_LOCK, top=[L_LOCK["top"][0] - 1, L_LOCK["top"][1] + 0.5], face="tired")      # aperta: puxa 1 px para trás
# RASPADO (novo): 0 rolando por cima dele (quadril no alto, pernas indo), 1 de costas, pernas para o alto, cara de "ué"
L_SWEPT0 = F(hip=[-8, -17], top=[-26, -11], head=[-35, -12], hrot=-60.0, toef=[6, -37], shoef="flat", angf=-80.0,
             kf=[1, -0.4], toeb=[10, -33], shoeb="flat", angb=-70.0, kb=[1, -0.4], hf=[-14, -27], hb=[-20, -27],
             pf=[0, -1], pb=[0, -1], face="pain")
L_SWEPT1 = F(hip=[-14, -7], top=[-37, -8], head=[-46, -10], hrot=-80.0, toef=[-6, -40], shoef="flat", angf=-95.0,
             kf=[1, -0.6], toeb=[0, -36], shoeb="flat", angb=-80.0, kb=[1, -0.6], hf=[-24, -26], hb=[-30, -24],
             pf=[0, -1], pb=[0, -1], face="ue")
# TEMPO (novo): sentado, pernas dobradas à frente, a mão de trás na nuca, a da frente no joelho, cansado
L_TIME = F(hip=[-12, -7], top=[-15, -30], head=[-13, -40], hrot=-6.0, tw=0.2, toef=[12, -1], shoef="flat", kf=[0.3, -1],
           toeb=[9, -1], shoeb="flat", kb=[0.3, -1], hf=[1, -21], hb=[-18, -44], pf=[0.3, 1], pb=[-0.5, -1], face="tired")

# ================================================================== PARCEIRO (espaço do QUADRO, virado à esquerda)
# Deitado de costas, cabeça à direita: tronco ~24 px a 6-8 px do chão (as costas encostam), cabeça a 9 px.
P_GUARD = {"hip": [9, -9], "top": [35, -8], "head": [45, -9], "hrot": 75.0, "tw": 0.0,
           "toef": [-15, -14], "shoef": "flat", "angf": 60.0, "kf": [0.3, -1],
           "toeb": [-13, -18], "shoeb": "flat", "angb": 60.0, "kb": [0.3, -1],
           "hf": [12, -18], "hb": [9, -21], "pf": [0.2, 1], "pb": [0.2, 1], "face": "normal"}
FR_GUARD = {"leg_near": "L", "arm_near": "F"}
# passagem: as pernas abrem e vão para o lado (empurradas), braços defendem
P_PASS0 = R(P_GUARD, toef=[-6, -32], kf=[0, -1], toeb=[-4, -30], kb=[0, -1], angf=90.0, angb=90.0, hf=[8, -26], hb=[6, -28])
P_PASS1 = R(P_GUARD, hip=[12, -8], toef=[-10, -8], kf=[-0.4, -1], toeb=[-8, -11], kb=[-0.4, -1], angf=20.0, angb=20.0,
            hf=[18, -22], hb=[16, -25], face="pain")
# cem quilos: de costas, as pernas caídas para o lado, um braço empurra o quadril do lutador
P_SIDE = R(P_GUARD, hip=[12, -7], top=[36, -7], head=[46, -9], toef=[-12, -3], kf=[-0.3, -1], toeb=[-10, -5],
           kb=[-0.3, -1], angf=10.0, angb=10.0, hf=[12, -16], hb=[22, -22], face="pain")
# montado por baixo: pernas esticadas, braços na frente (empurrando o peito do lutador)
P_MNT0 = R(P_SIDE, toef=[-15, -2], kf=[0, -1], toeb=[-12, -4], hf=[24, -22], hb=[22, -24])
P_MOUNT = R(P_GUARD, hip=[12, -7], top=[36, -7], head=[46, -9], toef=[-16, -2], kf=[0, -1], toeb=[-13, -4], kb=[0, -1],
            angf=20.0, angb=20.0, hf=[24, -27], hb=[22, -29], pf=[0.3, 1], pb=[0.3, 1], face="pain")
P_FIN0 = R(P_MOUNT, hf=[28, -30], hb=[22, -26])
P_FIN1 = R(P_MOUNT, hf=[29, -34], hb=[44, -16], pb=[1, 0.3], face="strain")
P_LOCK = R(P_MOUNT, hf=[30, -36], hb=[55, -20], pb=[0.3, 1], face="strain", toef=[-14, -2])
P_TAP0 = R(P_LOCK, hb=[56, -24])
P_TAP1 = R(P_LOCK, hb=[59, -13])
P_TAP2 = R(P_LOCK, hb=[61, -3])
# por cima, rindo (raspou): ajoelhado na guarda do lutador, mãos nos joelhos dele
P_SWEPT0 = {"hip": [4, -18], "top": [-12, -31], "head": [-20, -37], "hrot": -30.0, "tw": 0.0,
            "toef": [20, -8], "shoef": "flat", "angf": 60.0, "kf": [0, -1], "toeb": [24, -4], "shoeb": "flat", "angb": 40.0,
            "kb": [0, -1], "hf": [-16, -20], "hb": [-12, -18], "pf": [0, 1], "pb": [0, 1], "face": "normal"}
P_SWEPT1 = {"hip": [0, -17], "top": [-3, -41], "head": [-6, -51], "hrot": -8.0, "tw": 0.3,
            "toef": [17, -1], "shoef": "kneel", "kf": [-1, 0], "toeb": [20, -1], "shoeb": "kneel", "kb": [-1, 0],
            "hf": [-8, -28], "hb": [-4, -26], "pf": [0.3, 1], "pb": [0.3, 1], "face": "laugh"}
# TEMPO: sentado, olhando o lutador, o braço da frente lá em cima ("ganhei!", de brincadeira)
P_TIME = {"hip": [34, -7], "top": [37, -30], "head": [35, -40], "hrot": 6.0, "tw": 0.2,
          "toef": [12, -1], "shoef": "flat", "kf": [-0.3, -1], "toeb": [15, -1], "shoeb": "flat", "kb": [-0.3, -1],
          "hf": [40, -55], "hb": [48, -9], "pf": [-0.5, -1], "pb": [1, 0.3], "face": "laugh"}
P_TIME2 = R(P_TIME, hf=[39, -56], head=[35, -41], top=[37, -31], face="laugh2")
# LEVANTA (depois da finalização): solta o braço, senta, e os dois voltam para a guarda
P_UP0 = R(P_MOUNT, hf=[28, -24], hb=[44, -4], face="normal")
P_UP1 = R(P_GUARD, hip=[12, -9], toef=[-12, -12], toeb=[-10, -14], hf=[16, -12], hb=[20, -14])
L_UP0 = R(L_LOCK, hf=[26, -18], hb=[23, -17], top=[16, -26], face="normal")
L_UP1 = R(L_PASS0, hf=L_GUARD["hf"], hb=L_GUARD["hb"])

pares = {
    "guard": {"fps": 2.5, "loop": True, "frames": [Q(L_GUARD, P_GUARD, FR_GUARD), Q(respira(L_GUARD), respira(P_GUARD, 0.0), FR_GUARD)],
              "lutador": "GUARDA (posição 0): por cima, na guarda fechada dele, as luvas no quadril dele; respira (loop lento).",
              "parceiro": "GUARDA FECHADA por baixo: as pernas cruzadas nas costas do lutador, segura os punhos dele; loop."},
    "pass": {"fps": 6.0, "loop": False, "contact_frames": [2], "contact_point": [30, -20], "timing": "3 quadros a 6 fps = 0,5 s = pass_s",
             "frames": [Q(L_PASS0, P_PASS0, {"leg_near": "L"}), Q(L_PASS1, P_PASS1, {}), Q(L_SIDE, P_SIDE, {"head": "L"})],
             "lutador": "PASSOU A GUARDA (guarda -> passagem): 0 levanta as luvas e abre as pernas dele, 1 passa por cima, 2 CONTATO: cem quilos (peito no peito).",
             "parceiro": "É PASSADO: 0 as pernas abrem para cima, 1 caem de lado, 2 de costas com o lutador em cem quilos (contato)."},
    "side": {"fps": 2.5, "loop": True, "frames": [Q(L_SIDE, P_SIDE, {"head": "L"}), Q(respira(L_SIDE), P_SIDE, {"head": "L"})],
             "lutador": "PASSAGEM (posição 1): cem quilos, peito no peito, o braço da frente abraça a cabeça dele; respira.",
             "parceiro": "De lado/de costas embaixo dos cem quilos, empurrando o quadril do lutador."},
    "mount": {"fps": 6.0, "loop": False, "contact_frames": [2], "contact_point": [20, -14], "timing": "3 quadros a 6 fps = 0,5 s = pass_s",
              "frames": [Q(L_MNT0, P_MNT0, {"torso": "M"}), Q(L_MNT1, P_MOUNT, {"torso": "M"}), Q(L_MOUNT, P_MOUNT, {"torso": "M"})],
              "lutador": "MONTOU (passagem -> montada): 0 passa o joelho por cima da barriga, 1 senta, 2 CONTATO: montada.",
              "parceiro": "É MONTADO: as pernas esticam, os braços vêm para a frente (contato no 2)."},
    "mounted": {"fps": 2.5, "loop": True, "frames": [Q(L_MOUNT, P_MOUNT, {"torso": "M"}), Q(respira(L_MOUNT), P_MOUNT, {"torso": "M"})],
                "lutador": "MONTADA (posição 2): sentado na barriga dele, um joelho de cada lado; respira.",
                "parceiro": "Montado por baixo, os braços na frente empurrando o peito do lutador."},
    "finish": {"fps": 6.0, "loop": False, "contact_frames": [2], "contact_point": [35, -34], "timing": "3 quadros a 6 fps = 0,5 s; depois tap x3 (1,0 s) = break_s 1,5",
               "frames": [Q(L_FIN0, P_FIN0, {"torso": "M", "arm_near": "L"}), Q(L_FIN1, P_FIN1, {"arm_near": "L"}),
                          Q(L_LOCK, P_LOCK, {"arm_near": "F"})],
               "lutador": "FINALIZOU (montada -> chave de braço): 0 pega o braço dele, 1 joga as pernas por cima, 2 CONTATO: chave de braço.",
               "parceiro": "Pego na chave: o braço da frente estica para cima entre as luvas do lutador (contato no 2)."},
    "tap": {"fps": 9.0, "loop": True, "loop_count": 3, "contact_frames": [2], "contact_point": [61, -2], "timing": "3 quadros a 9 fps = 1/3 s por tapinha; 3 voltas = 1,0 s",
            "frames": [Q(L_LOCK, P_TAP0, {"arm_near": "F"}), Q(L_LOCK, P_TAP1, {"arm_near": "F"}), Q(L_LOCK2, P_TAP2, {"arm_near": "F"})],
            "lutador": "CHAVE DE BRAÇO segurando (aperta 1 px no quadro 2, junto com o tapinha).",
            "parceiro": "BATE 3 VEZES no chão com a mão livre: 0 mão no alto, 1 descendo, 2 CONTATO no tatame (tocar 3 voltas; o 3º contato da 3ª volta é a finalização)."},
    "swept": {"fps": 5.0, "loop": False, "contact_frames": [1], "contact_point": [-14, -6], "hold_last": 0.8,
              "timing": "quadro 0 por 0,2 s, depois SEGURAR o quadro 1 até sweep_s 0,8 s",
              "frames": [Q(L_SWEPT0, P_SWEPT0, {"torso": "M"}), Q(L_SWEPT1, P_SWEPT1, {"torso": "M", "head": "M", "arm_far": "M"})],
              "lutador": "RASPADO (de qualquer posição): 0 rola por cima dele, 1 CONTATO: de costas, pernas para o alto, cara de 'ué' (segura).",
              "parceiro": "RASPOU: 0 vira por cima, 1 por cima, ajoelhado na guarda do lutador, rindo (segura)."},
    "time": {"fps": 3.0, "loop": True, "frames": [Q(L_TIME, P_TIME), Q(respira(L_TIME), P_TIME2)],
             "lutador": "TEMPO (rodada dele): sentado, mão na nuca, a outra no joelho, cansado (loop).",
             "parceiro": "Sentado, o braço da frente lá em cima, rindo, de brincadeira (loop)."},
    "getup": {"fps": 6.0, "loop": False, "timing": "3 quadros a 6 fps = 0,5 s; o 2 = a guarda (igual a guard[0])",
              "frames": [Q(L_UP0, P_UP0, {"arm_near": "T"}), Q(L_UP1, P_UP1, {"leg_near": "L"}), Q(L_GUARD, P_GUARD, FR_GUARD)],
              "lutador": "VOLTA À GUARDA (próxima rodada): solta a chave, ajoelha e entra na guarda dele.",
              "parceiro": "LEVANTA o tronco/solta o braço e puxa o lutador para a guarda fechada."},
}

# ================================================================== OSMAR de joelhos (virado à direita, sem espelhar)
# Refeito (Artista de Personagens, dono: "que braço é esse"): JOELHO DE JUIZ. A perna de TRÁS (far) com o joelho no
# tatame logo abaixo do quadril e a canela deitada para trás (peito do pé no chão, pé "kneel" com o tornozelo NO chão:
# toe y -5 -> tornozelo y -1; antes o toe em y -1 enterrava o pé 4 px no tatame = a mancha marrom). A perna da FRENTE
# (near) dobrada a 90 graus: pé chato, canela em pé, coxa quase na horizontal. Braço da frente com o tamanho do braço
# (12+13): a mão ABERTA descansa por cima do joelho da frente, cotovelo dobrado para trás; a de trás na coxa.
# A cabeça do quadro 0 não muda (head_anchor do manifest igual).
OB = {"hip": [-3, -21], "top": [3, -45], "head": [6, -55], "hrot": 0.0, "tw": 0.4,
      "toef": [22, -1], "shoef": "flat", "kf": [0.2, -1], "toeb": [-26, -5], "shoeb": "kneel", "kb": [1, 0.4],
      "hf": [14, -24], "hb": [9, -23], "pf": [-1, 0.2], "pb": [-1, 0.2], "hands": "open", "face": "focus"}
OB2 = R(OB, top=[3, -46], head=[6, -56])
# ISSO!: o mesmo joelho de juiz (pernas iguais), o tronco sobe 1 px e o braço da frente vai para o alto, para a frente
# da cara (cotovelo autoral na frente do queixo, sem tapar o rosto), punho fechado; a de trás continua na coxa (punho).
ISSO_A = R(OB, hip=[-3, -22], top=[1, -47], head=[3, -57], hrot=-4.0, hf=[15, -64], ef=[12, -52], hb=[9, -24],
           hands="fist", face="shout")
ISSO_B = R(ISSO_A, hf=[15, -65], ef=[12, -53], top=[1, -48], head=[3, -58], face="shout2")
osmar = {
    "pegada_osmar_idle": {"fps": 2.0, "loop": True, "frames": [OB, OB2],
                          "_ideia": "Osmar DE JOELHOS, de juiz: o joelho de trás no tatame, a perna da frente dobrada, a mão da frente aberta no joelho, a outra na coxa, olhando a dupla; respira (loop)."},
    "pegada_osmar_isso": {"fps": 8.0, "loop": False, "frames": [ISSO_A, ISSO_B, ISSO_A],
                          "_ideia": "ISSO! (finalização, com o balão 'isso! bateu.'): de joelhos, soco no ar e grito. 0-1-0, depois idle."},
}

sequencia = {
    "countdown": "guard (a aula: parados)",
    "hold": ["guard", "side", "mounted"],
    "up": {"0->1": "pass (depois side)", "1->2": "mount (depois mounted)", "2->fim": "finish -> tap x3 (break) -> getup"},
    "swept": "swept (segura o quadro 1 até 0,8 s) -> corte para o hold da posição de baixo",
    "time": "time (loop durante o intervalo) -> corte para guard na próxima rodada",
}

prancha = [
    # [par, quadro, rótulo, luva, folha do Osmar, quadro, [faixa_y, band_h, manga_y, firme]]
    ["guard", 0, "1. GUARDA (CONTAGEM / AULA): POR CIMA NA GUARDA FECHADA DELE - OSMAR DE JOELHOS", "", "pegada_osmar_idle", 0, [0.30, 0.31, 0.45, False]],
    ["pass", 2, "2. PASSOU! CONTATO DA PASSAGEM: CEM QUILOS", "_glove_l1", "pegada_osmar_idle", 1, [0.50, 0.31, 0.62, True]],
    ["mounted", 0, "3. MONTADA (POSICAO 2)", "_glove_l2", "pegada_osmar_idle", 0, [0.20, 0.31, 0.33, True]],
    ["tap", 2, "4. FINALIZOU: CHAVE DE BRACO, O 3O TAPINHA - OSMAR: ISSO!", "_glove_l3", "pegada_osmar_isso", 1, [0.40, 0.31, 0.55, True]],
    ["swept", 1, "5. RASPOU: VOCE DE PERNAS PARA O ALTO (UE), ELE POR CIMA RINDO", "", "pegada_osmar_idle", 0, [0.05, 0.31, 0.85, False]],
    ["time", 0, "6. TEMPO! RODADA DELE: SENTADO, MAO NA NUCA; ELE DE BRACO NO AR", "_glove_l4", "pegada_osmar_idle", 1, [0.0, 0.30, 0.70, False]],
]

dados = {
    "_sobre": "Polimento 2f (Pegada, JJ): poses em dados (make_arte_polimento2f.gd). pares.<acao>.frames[i] = {f: lutador "
              "(espaço do quadro, virado à direita), p: parceiro (já espelhado para o espaço local dele), front: peças do "
              "parceiro na frente do lutador por estágio}. Autoria: tools/art/poses_p2f.py.",
    "pares": pares, "osmar": osmar, "sequencia": sequencia, "prancha": prancha,
}
with open(os.path.join(AQUI, "golpes_p2f.json"), "w", encoding="utf-8") as f:
    json.dump(dados, f, ensure_ascii=False, indent=1)
print("ok golpes_p2f.json: %d pares, %d quadros; %d folhas do Osmar"
      % (len(pares), sum(len(g["frames"]) for g in pares.values()), len(osmar)))
