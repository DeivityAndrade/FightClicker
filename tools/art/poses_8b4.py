# Fase 8b4 (Artista de Personagens): poses do CAMPEÃO DO RINGUE DA LUA, Dermeval Nogueira "O Açougueiro"
# (opp_ringue_campeao) -> tools/art/golpes_8b4_adv.json. Mesmo formato do poses_8b3.py: as poses são DADOS
# (quadros-chave), o rig comum (make_sprites_elenco.gd, modo "campeao") desenha com o corpo de tools/art/acougueiro_lib.gd.
# Rodar: python tools/art/poses_8b4.py (grava só o JSON).
#   acoug_idle     (no lugar do idle do rig) guarda baixa e pesada, punhos nus na altura do peito, respira devagar e
#                  solta o bafo frio pela viseira
#   cleaver        (assinatura) puxa o cutelo do cordão com a mão de trás, ergue ao lado da cabeça, INCLINA A CABEÇA
#                  devagar olhando o vulto (pico = quadro 4), guarda o cutelo e volta à guarda. O cutelo é só cena.
#   acoug_victory  (no lugar do victory do rig) "fechei o caixa": limpa as mãos no avental, devagar, cabeça baixa
# Geometria: espaço do jogador (pivô entre os pés, virado à DIREITA, y negativo para cima), ANTES da escala do corpo
# (1,2) e da personalidade (opp_def: inclinação 4, base 3 px mais baixa, cabeça afundada entre os ombros).
# Chaves próprias (acougueiro_lib.gd): cut ("cord"|"back"|"front"|"none"), cang (graus, 0 = lâmina para cima),
# bafo (nuvem fria, 0..3), chain ("" | "drag").
import json, os, copy

AQUI = os.path.dirname(os.path.abspath(__file__))

BASE = {"hip": [0, -37], "top": [2, -61], "head": [5, -71], "hrot": 0.0, "tw": 0.3,
        "hf": [16, -59], "hb": [12, -61], "pf": [-0.4, 1], "pb": [-0.3, 1], "far_glove_front": False,
        "shoef": "flat", "shoeb": "flat", "toef": [15, -1], "toeb": [-3, -1], "kf": [1, 0.15], "kb": [1, 0.15],
        "face": "normal", "fx": "", "prop": "", "pp": [0, 0], "pa": 0.0,
        "cut": "cord", "cang": 220.0, "bafo": 0, "chain": ""}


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
W = ["opp_ringue_campeao"]

# ------------------------------------------------------------------ guarda: punhos nus baixos e à frente, ombro alto
# (x 1,2 = a guarda da amostra aprovada: mão da frente em 29,-61 e a de trás em 22,-66 a partir do pivô)
GW = P(hf=[24, -51], hb=[18, -55], pf=[0.4, 1], pb=[0.0, 1], tw=0.0)
R["acoug_idle"] = anim(4, 4.0, [
    KP(0, GW),
    KP(1, P(GW, top=[2, -62], head=[5, -72], hf=[24, -52], hb=[18, -56])),
    KP(2, P(GW, top=[2, -62], head=[5, -72], hf=[24, -52], hb=[18, -56], bafo=1)),
    KP(3, P(GW, bafo=2)),
], W, "Açougueiro (substitui o idle do rig): guarda baixa e pesada, punhos nus sujos na altura do peito; respira devagar (o peito sobe 1 px) e solta o bafo frio pela viseira.",
    loop=True, rename="idle")

# ------------------------------------------------------------------ assinatura: o cutelo
# 0 guarda; 1 a mão de trás desce ao cordão e pega o cabo; 2 puxa (lâmina para trás); 3 ergue ao lado da cabeça, a lâmina
# inclinada por cima; 4-5 INCLINA A CABEÇA devagar (pico 4) e segura; 6 baixa (lâmina varre para trás); 7 guarda.
GB = P(GW, hb=[-5, -43], pb=[-1, 0.4])
R["cleaver"] = anim(8, 6.0, [
    KP(0, GW),
    KP(1, P(GB, cut="back", cang=220.0, hrot=-4.0)),
    KP(2, P(GW, hb=[-4, -57], pb=[-1, 0.2], cut="back", cang=300.0, hrot=-2.0), "out"),
    KP(3, P(GW, hb=[-1, -66], pb=[-1, -0.2], cut="back", cang=392.0, hrot=6.0, hf=[22, -49])),
    KP(4, P(GW, hb=[-1, -66], pb=[-1, -0.2], cut="back", cang=395.0, hrot=16.0, head=[6, -70], hf=[22, -48], bafo=1)),
    KP(5, P(GW, hb=[-1, -66], pb=[-1, -0.2], cut="back", cang=395.0, hrot=18.0, head=[6, -70], hf=[22, -48], bafo=2)),
    KP(6, P(GW, hb=[-5, -52], pb=[-1, 0.3], cut="back", cang=250.0, hrot=6.0)),
    KP(7, GW),
], W, "Açougueiro (assinatura): puxa o cutelo do cordão com a mão de trás, ergue ao lado da cabeça e INCLINA A CABEÇA devagar olhando o vulto (pico = quadro 4, segura no 5), guarda o cutelo e volta à guarda. O cutelo é só cena: nunca acerta ninguém, nenhum golpe faz sangue.",
    peak_frame=4)

# ------------------------------------------------------------------ vitória: "fechei o caixa"
# Não ergue os braços (sairia do quadro e não é ele): fim de expediente. Apoia o cutelo no ombro com a mão de trás (a
# lâmina deitada por cima do trapézio, para trás) e limpa a mão da frente no avental, de cima para baixo, cabeça baixa;
# no último quadro levanta a viseira para o vulto e solta o bafo.
GV = P(GW, hip=[0, -37], top=[1, -61], head=[4, -71], hf=[12, -37], hb=[-1, -55], pf=[-1, 0.4], pb=[-1, 0.6],
       gkf="side", cut="back", cang=305.0, hrot=10.0)
R["acoug_victory"] = anim(4, 4.0, [
    KP(0, GV),
    KP(1, P(GV, hf=[13, -32], hrot=12.0)),
    KP(2, P(GV, hf=[12, -36], hrot=10.0, bafo=1)),
    KP(3, P(GV, hf=[13, -32], hrot=-2.0, bafo=2)),
], W, "Açougueiro vence (substitui o victory do rig): 'fechei o caixa' - o cutelo apoiado no ombro (mão de trás), limpa a mão da frente no avental de cima para baixo, cabeça baixa; no fim levanta a viseira para o vulto e solta o bafo. Cabe no quadro.",
    loop=True, rename="victory")

dados = {"_sobre": "Fase 8b4: poses do campeão do Ringue da Lua (rig comum; make_golpes_jogador.gd só expande, make_sprites_elenco.gd modo campeao desenha com acougueiro_lib.gd). 'rename' = nome da ação no manifest. Gerado por tools/art/poses_8b4.py.",
         "moves": {}, "reactions": R}
json.dump(dados, open(os.path.join(AQUI, "golpes_8b4_adv.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: golpes_8b4_adv.json (%d reações)" % len(R))
