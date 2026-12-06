# Polimento 2e (Diretor de Arte, skill padrao-personagem): poses do NA MEDIDA (Boxe) -> tools/art/golpes_p2e.json.
# As poses são DADOS (quadros-chave no formato do golpes.json / golpes_7a2.json); este script só evita digitar o mesmo
# dicionário muitas vezes e confere o alcance do tapinha (IK igual ao do personagem_lib.gd).
# Rodar: python tools/art/poses_p2e.py   (grava tools/art/golpes_p2e.json; não mexe em mais nada)
# Seções do JSON:
#   moves/reactions -> discípulo (make_golpes_jogador.gd com FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=este arquivo):
#                      só o "medida_puff" (BUFANDO). A guarda, jab, hook, body_shot e heavy já existem (fight_player_*).
#   parceiro        -> o sparring do Choque (corpo e capacete do make_sprites_fase7a2.gd), make_arte_polimento2e.gd.
#                      Espaço LOCAL dele, virado à DIREITA (para o lutador); o gerador espelha (a folha sai virada à esquerda).
#   osmar           -> o Osmar fora das cordas (roupa de treino da P2d, sem aparadores), make_arte_polimento2e.gd. Local, virado
#                      à direita; o gerador espelha (ele olha para a esquerda, para a dupla).
# Geometria (px NATIVOS; a tela desenha tudo x2): pivô do lutador (0,0), do parceiro (GAP,0) — o mesmo GAP 50 da luta.
import json, os, copy, math

AQUI = os.path.dirname(os.path.abspath(__file__))
GAP = 50                 # distância entre os pivôs do lutador e do parceiro (igual à luta: fight_layout 296/346)
ESCALA = 2


# ================================================================== base (perfil, virado à direita; = golpes_7a2 BASE)
BASE = {"hip": [0, -37], "top": [2, -61], "head": [5, -71], "hrot": 0.0, "tw": 0.3,
        "hf": [14, -58], "hb": [5, -61], "pf": [-0.4, 1], "pb": [-0.3, 1], "far_glove_front": False,
        "shoef": "flat", "shoeb": "flat", "toef": [15, -1], "toeb": [-3, -1], "kf": [1, 0.15], "kb": [1, 0.15],
        "angf": 0.0, "angb": 0.0, "dx": 0.0, "face": "normal"}


def P(base=None, **o):
    d = copy.deepcopy(base if base is not None else BASE)
    d.update(o)
    return d


def KP(at, pose, ease="inout"):
    k = copy.deepcopy(pose)
    k["at"] = at
    k["ease"] = ease
    return k


def anim(n, fps, keys, hit=0, ideia="", **extra):
    g = {"_ideia": ideia, "n": n, "fps": fps, "hit_frame": hit, "keys": keys}
    g.update(extra)
    return g


def quadros(fps, frames, ideia="", **extra):
    g = {"_ideia": ideia, "fps": fps, "hit_frame": 0, "frames": frames}
    g.update(extra)
    return g


# ================================================================== LUTADOR: BUFANDO (vermelho / caiu na finta)
# Guarda do Boxe = fight_player_idle (hip 0,-37 / top 2,-61 / head 5,-71 / luvas 14,-58 e 5,-61).
# Bufando: os ombros caem 2 px e vão um pouco para a frente, a cabeça desce e avança (queixo para fora, irritado),
# as luvas descem para a altura do peito (guarda frouxa, sem abrir), bochecha cheia (rosto "puff"). Quadro B: solta
# o ar (rosto "puff2", a bochecha murcha 1 px, ombros sobem 1 px). Pés não mexem (pivô fixo).
BUFA_A = P(hip=[0, -36], top=[3, -59], head=[7, -68], tw=0.2, hf=[13, -51], hb=[6, -53], pf=[-0.6, 0.6], pb=[-0.5, 0.6],
           face="puff", kf=[1, 0.25], kb=[1, 0.25])
BUFA_B = P(BUFA_A, top=[3, -60], head=[7, -69], hf=[13, -52], hb=[6, -54], face="puff2")
reactions = {
    "medida_puff": quadros(5.0, [BUFA_A, BUFA_B], loop=True,
                           ideia="NA MEDIDA, vermelho (bloqueou e devolveu): BUFANDO. Ombros caídos, guarda frouxa no peito, "
                                 "cabeça baixa e para a frente, bochecha cheia (A) e soltando o ar (B). Loop A-B durante a pausa."),
}

# ================================================================== PARCEIRO (o sparring do Choque, capacete azul)
GUARDA = P()
GUARDA_ALTA = P(hip=[-1, -37], top=[0, -61], head=[3, -69], hf=[12, -65], hb=[10, -66], far_glove_front=True,
                pf=[-0.2, 1], pb=[-0.2, 1], tw=0.2)
BLOQ = P(GUARDA_ALTA, hip=[-2, -37], top=[-2, -61], head=[1, -69], hf=[10, -65], hb=[8, -66], toeb=[-4, -1])   # empurrado 2 px

# abre a guarda: CORPO (c < 0,5) = as luvas sobem para cobrir a cabeça, cotovelos abrem, a barriga fica de fora
AB_CORPO_0 = P(GUARDA, hip=[0, -37], top=[1, -61], head=[4, -70], hf=[13, -64], hb=[8, -65], tw=0.3)
AB_CORPO = P(GUARDA, hip=[-1, -37], top=[0, -62], head=[3, -71], hf=[11, -70], hb=[7, -72], far_glove_front=True,
             pf=[-0.6, 0.3], pb=[-0.6, 0.3], tw=0.2)
# abre a guarda: ROSTO (c >= 0,5) = as luvas descem para a barriga, o queixo vai à frente (cara de "vem")
AB_ROSTO_0 = P(GUARDA, hip=[0, -37], top=[2, -61], head=[5, -70], hf=[14, -53], hb=[6, -55])
AB_ROSTO = P(GUARDA, hip=[0, -37], top=[3, -61], head=[7, -70], hf=[13, -45], hb=[5, -47], pf=[-0.6, 0.4], pb=[-0.6, 0.4],
             face="joy")

# bloqueia e devolve o TAPINHA (cômico): bloqueia alto, dá meio passo e encosta a luva da frente na testa do lutador
TAP_ARMA = P(GUARDA_ALTA, dx=3.0, hip=[0, -37], top=[2, -61], head=[5, -70], hf=[17, -63], hb=[10, -66], face="joy",
             shoeb="ball", toeb=[-2, -1])
TAP = P(GUARDA_ALTA, dx=6.0, hip=[1, -37], top=[5, -61], head=[7, -70], tw=0.8, hf=[29, -67], hb=[11, -65], pf=[-0.2, 1],
        face="joy", shoeb="ball", toeb=[-1, -1])
TAP2 = P(TAP, hf=[28, -66])

# ri (caiu na finta): guarda solta na barriga, tronco para trás, cabeça jogada para trás, olho fechado, boca aberta
RI_A = P(GUARDA, hip=[-1, -37], top=[-1, -61], head=[2, -71], hrot=-9.0, hf=[11, -50], hb=[4, -52], pf=[-0.6, 0.5],
         pb=[-0.6, 0.5], face="laugh", tw=0.2)
RI_B = P(RI_A, top=[-1, -60], head=[2, -70], hrot=-5.0, hf=[11, -49], hb=[4, -51], face="laugh2")

# KNOCKDOWN SENTADO (DIRETO): os joelhos cedem primeiro, depois o tronco; senta de bunda na lona, as pernas para a
# frente (joelhos para cima), a luva de trás apoia no chão atrás, a da frente no joelho. Escorrega 4 px para trás.
KD_0 = P(GUARDA, dx=-2.0, hip=[-2, -31], top=[-6, -54], head=[-5, -64], hrot=-14.0, hf=[9, -50], hb=[-2, -54], face="ko",
         toef=[14, -1], toeb=[-4, -1], kf=[1, 0.3], kb=[1, 0.3], pf=[-0.8, 0.4], pb=[-0.8, 0.4])
KD_1 = P(GUARDA, dx=-4.0, hip=[-4, -17], top=[-8, -40], head=[-6, -50], hrot=-8.0, hf=[8, -30], hb=[-10, -22], face="ko",
         toef=[15, -1], toeb=[2, -1], shoeb="ball", kf=[0.5, -1], kb=[0.6, -1], pf=[0.3, 1], pb=[0.3, 1])
SENTA = P(GUARDA, dx=-4.0, hip=[-3, -6], top=[-7, -29], head=[-5, -39], hrot=-4.0, hf=[8, -20], hb=[-14, -4],
          face="ko", toef=[25, -1], shoef="flat", toeb=[20, -1], shoeb="flat", kf=[0.2, -1], kb=[0.2, -1], pf=[-0.4, 1],
          pb=[0.2, 1], tw=0.0)
TONTO_A = P(SENTA, top=[-6, -30], head=[-4, -40], hrot=-2.0, face="dizzy", stars=0)
TONTO_B = P(SENTA, top=[-7, -30], head=[-5, -40], hrot=4.0, face="dizzy2", stars=1)
# LEVANTA RINDO (2 quadros): apoia a luva no joelho da frente e sobe (o joelho de trás ainda no chão), depois de pé,
# guarda solta, rindo; a tela volta para a guarda (spar_partner_box_idle) depois do 2º.
LEV_A = P(GUARDA, dx=-3.0, hip=[-3, -21], top=[1, -43], head=[4, -53], hrot=-4.0, hf=[13, -28], hb=[2, -36],
          toef=[12, -1], toeb=[-10, -1], shoeb="ball", kf=[1, -0.6], kb=[0.2, 1], pf=[-0.2, 1], pb=[-0.5, 0.5], face="laugh")
LEV_B = P(GUARDA, dx=-1.0, hip=[-1, -36], top=[0, -60], head=[3, -70], hrot=-7.0, hf=[12, -52], hb=[5, -54],
          pf=[-0.6, 0.5], pb=[-0.6, 0.5], face="laugh2")

parceiro = {
    "box_guard": quadros(12.0, [BLOQ, GUARDA_ALTA, GUARDA],
                         ideia="AMARELO (jab na guarda): 0 a luva bate na guarda fechada e ele recua 2 px, 1 guarda fechada, "
                               "2 volta à guarda. Nem pisca."),
    "box_open_body": quadros(12.0, [AB_CORPO_0, AB_CORPO],
                             ideia="ABRE A GUARDA no CORPO (brecha com c < 0,5): as luvas sobem para cobrir a cabeça e os "
                                   "cotovelos abrem; a barriga fica de fora. Segurar o quadro 1 enquanto a brecha estiver aberta."),
    "box_open_head": quadros(12.0, [AB_ROSTO_0, AB_ROSTO],
                             ideia="ABRE A GUARDA no ROSTO (c >= 0,5): as luvas descem para a barriga e o queixo vai à frente "
                                   "(cara de 'vem'). Segurar o quadro 1."),
    "box_block_tap": quadros(12.0, [BLOQ, GUARDA_ALTA, TAP_ARMA, TAP, TAP2, GUARDA], hit=3, hit_point=[-35, -67],
                             ideia="VERMELHO (e caiu na finta): BLOQUEIA e devolve um TAPINHA. 0 bloqueia (recua 2 px), 1 guarda "
                                   "fechada, 2 meio passo e arma, 3 encosta a luva da frente na testa do lutador (contato, "
                                   "segura), 4 ainda lá, 5 guarda. Cômico, sem dor; o lutador bufa a partir do 3."),
    "box_laugh": quadros(8.0, [RI_A, RI_B, RI_A, RI_B], loop=True,
                         ideia="RI (caiu na finta): guarda solta na barriga, tronco e cabeça para trás, olho fechado e boca "
                               "aberta; balança 1 px (loop)."),
    "box_knockdown": quadros(10.0, [KD_0, KD_1, SENTA, TONTO_A, TONTO_B, TONTO_A, TONTO_B], loop=True, loop_from=3,
                             ideia="KNOCKDOWN SENTADO (DIRETO, 1,5 s): 0 os joelhos cedem e a cabeça vai para trás, 1 desce "
                                   "(luva de trás procura o chão), 2 senta de bunda na lona, pernas para a frente, 3-6 tonto: "
                                   "os olhos giram e duas estrelinhas rodam em volta do capacete (loop 3-6). Sem sangue."),
    "box_getup": quadros(6.0, [LEV_A, LEV_B],
                         ideia="LEVANTA RINDO (2 quadros): 0 apoia a luva no joelho da frente e sobe, o joelho de trás ainda "
                               "na lona, rindo; 1 de pé, guarda solta, cabeça para trás, rindo. Depois: spar_partner_box_idle."),
}
# recebe no corpo / no rosto: as reações hit_body / hit_head do golpes.json (as mesmas do lutador e dos adversários) com o
# corpo do parceiro (o gerador lê do golpes.json; aqui só o nome final).
parceiro_de_golpes = {"box_hit_body": "hit_body", "box_hit_head": "hit_head"}

# ================================================================== OSMAR (fora das cordas; local, virado à direita)
OB = {"hip": [-1, -36], "top": [1, -59], "head": [4, -69], "hrot": 0.0, "tw": 0.4,
      "hf": [10, -47], "hb": [11, -50], "pf": [-0.4, 1], "pb": [-0.4, 1], "far_glove_front": False,
      "shoef": "flat", "shoeb": "flat", "toef": [9, -1], "toeb": [-6, -1], "kf": [1, 0.1], "kb": [1, 0.1],
      "angf": 0.0, "angb": 0.0, "dx": 0.0, "face": "normal"}


def O(base=None, **o):
    d = copy.deepcopy(base if base is not None else OB)
    d.update(o)
    return d


def resp(q, dy=1):
    d = copy.deepcopy(q)
    for k in ("top", "head", "hf", "hb"):
        d[k] = [d[k][0], d[k][1] - dy]
    return d


# BRAÇOS CRUZADOS (mãos escondidas: "hands" none): os dois antebraços na horizontal na frente do peito, cotovelos baixos
CRUZ = O(hip=[-1, -37], toef=[6, -1], toeb=[-5, -1], kf=[1, 0.05], kb=[1, 0.05], hf=[9, -48], hb=[11, -51],
         pf=[-0.5, 1], pb=[-0.5, 1], hands="none")
# CONTANDO: agachado (de cócoras, calcanhar de trás no ar), o tronco para a frente, a mão da frente levantada mostrando os
# dedos para o parceiro sentado (1 dedo, 2 dedos), a outra mão no joelho. Boca: "UM..." / "DOIS...".
AG = O(hip=[-3, -23], top=[3, -45], head=[7, -55], tw=0.5, toef=[10, -1], toeb=[-9, -1], shoeb="ball",
       kf=[1, -0.3], kb=[1, -0.1], hb=[8, -27], pb=[0.3, 1], hf=[19, -52], pf=[0.6, 1], hands="count", fingers=1,
       face="whoa")
AG2 = O(AG, hf=[19, -53], fingers=2, face="count")
# ISSO! (DIRETO): de pé, soco no ar com a mão da frente (punho), a outra fechada no peito, grita
ISSO_A = O(hip=[-1, -37], top=[1, -60], head=[4, -70], hrot=-5.0, hf=[13, -78], pf=[0.6, 0.2], hb=[9, -52], pb=[-0.5, 1],
           hands="fist", face="shout")
ISSO_B = O(ISSO_A, hf=[13, -79], top=[1, -61], head=[4, -71], face="shout2")

osmar = {
    "medida_osmar_idle": {"fps": 4.0, "loop": True, "frames": [CRUZ, resp(CRUZ), resp(CRUZ), CRUZ],
                          "_ideia": "Fora das cordas, de BRAÇOS CRUZADOS, olhando a dupla; respira (loop)."},
    "medida_osmar_count": {"fps": 2.0, "loop": False, "frames": [AG, AG2],
                           "_ideia": "CONTANDO (knockdown): agachado do lado de fora, mão da frente com 1 dedo ('UM...', quadro 0) "
                                     "e 2 dedos ('DOIS...', quadro 1). A tela troca o quadro junto com o balão."},
    "medida_osmar_isso": {"fps": 8.0, "loop": False, "frames": [ISSO_A, ISSO_B, ISSO_A],
                          "_ideia": "ISSO! (DIRETO acertou): soco no ar e grita. Sem os aparadores (o da P2d tem aparador)."},
}


# ================================================================== conferência (o tapinha alcança a testa do lutador?)
def alcance():
    # ombro da frente do parceiro no TAP: top + fr*2 - dn*3 (personagem_lib), com o dx
    hip, top = TAP["hip"], TAP["top"]
    dn = [top[0] - hip[0], top[1] - hip[1]]
    n = math.hypot(*dn)
    dn = [dn[0] / n, dn[1] / n]
    fr = [-dn[1], dn[0]]
    sf = [top[0] + fr[0] * 2 - dn[0] * 3 + TAP["dx"], top[1] + fr[1] * 2 - dn[1] * 3]
    hf = [TAP["hf"][0] + TAP["dx"], TAP["hf"][1]]
    braco = math.hypot(hf[0] - sf[0], hf[1] - sf[1])
    testa = GAP - (BUFA_A["head"][0] + 6)       # frente da cabeça do lutador bufando, no espaço do parceiro
    print("  tapinha: ombro (%.1f, %.1f) -> luva (%.1f, %.1f): %.1f px (braço do parceiro 26,2); frente da luva ~%.0f, "
          "testa do lutador em %.0f" % (sf[0], sf[1], hf[0], hf[1], braco, hf[0] + 5, testa))


alcance()
dados = {
    "_sobre": "Polimento 2e (Na Medida, Boxe): poses em dados. reactions.medida_puff = discípulo (make_golpes_jogador.gd, "
              "FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=este arquivo); parceiro e osmar = make_arte_polimento2e.gd (espaço local, "
              "virado à direita; o gerador espelha). Autoria: tools/art/poses_p2e.py. Pivô do lutador (0,0), do parceiro (%d,0); "
              "a tela desenha tudo x%d. Chaves extras: stars (0/1, estrelinhas do tonto), hands (none|count|fist), fingers (1/2)."
              % (GAP, ESCALA),
    "geometria": {"gap": GAP, "scale": ESCALA},
    "moves": {}, "reactions": reactions, "parceiro": parceiro, "parceiro_de_golpes": parceiro_de_golpes, "osmar": osmar,
}
with open(os.path.join(AQUI, "golpes_p2e.json"), "w", encoding="utf-8") as f:
    json.dump(dados, f, ensure_ascii=False, indent=1)
print("ok golpes_p2e.json: %d do lutador, %d do parceiro (+%d do golpes.json), %d do Osmar"
      % (len(reactions), len(parceiro), len(parceiro_de_golpes), len(osmar)))
