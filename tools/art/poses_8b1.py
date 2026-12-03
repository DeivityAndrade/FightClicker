# Fase 8b1 (Artista de Personagens): autoria das poses da LIGA NACIONAL -> tools/art/golpes_8b1_adv.json.
# Mesmo formato do poses_8a1.py: as poses são DADOS (quadros-chave), o rig comum (make_sprites_elenco.gd, modo "nacional") desenha.
# Rodar: python tools/art/poses_8b1.py   (grava só o JSON; não mexe em mais nada)
# Cada reação tem "who" = quem usa.
#   read_counter  Teodoro Lince   (Leitura fria: "LEU O CONTRA")  o contragolpe chega, ele rola o ombro e deixa passar, volta
#                                                                  com a mão da frente baixa e um sorriso de canto
#   oak_shin      Orlando Jequitibá (Canela de jequitibá: "PERNA DE PAU") o rodado bate e saltam lascas, como em madeira; os pés e o
#                                                                  tronco NÃO se mexem; ele olha para a perna do jogador e dá de ombros
#   seen_it       Aurélio Soberano (Campeão: qualquer sinal)       absorve, baixa as luvas, balança a cabeça devagar ("já vi"), volta
#   idle/block/tired/victory  Aurélio (folha completa: substituem as do rig)
#   study         James preparado (no lugar do "scorn" do James)   mostra a FITA DE VÍDEO, bate nela com a luva e joga para trás
#   read_tape     James preparado (assinatura: trava estudada)     a guarda fechada aguenta, ele abre e bate a luva na testa ("estudei")
# Geometria: espaço do jogador (pivô entre os pés, virado à DIREITA, y negativo para cima), ANTES da escala do corpo.
# "fx" = efeito por cima do quadro (texto): "lasca:x,y" (madeira), "poeira:x,y", "bolha:x,y,r".
# "prop" = adereço desenhado na ordem certa ("fita" = entre as luvas, por trás da luva da frente; "fita_tras" = atrás do
#   corpo, voando), "pp" = centro do adereço [x, y] (interpola), "pa" = giro em graus (interpola).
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

# ------------------------------------------------------------------ Teodoro Lince: lê o contragolpe e sorri
# Guarda dele (contragolpista, "ombro de leitor"): mão da frente BAIXA na barriga, a de trás colada no queixo, ombro da frente
# erguido. 0 o contragolpe chega: a cabeça já está indo para trás (ele leu); 1-2 rola o ombro por baixo, o tronco desce e vai
# para trás 6 px (os pés ficam); 3 volta; 4-6 de pé, mão da frente baixa, inclina a cabeça e SORRI de canto (2 balanços curtos
# de cabeça: "eu vi"); 7-9 volta para a guarda dele.
GL = P(hip=[-1, -37], top=[0, -61], head=[3, -71], hf=[14, -48], hb=[10, -62], sf=[2, -60], pf=[-0.6, 1])
R["read_counter"] = anim(10, 12.0, [
    KP(0, P(GL, top=[-2, -60], head=[0, -70], hrot=-10.0, hf=[13, -50], hb=[8, -61], face="normal")),
    KP(1, P(GL, hip=[-4, -35], top=[-10, -56], head=[-9, -65], hrot=-20.0, hf=[8, -50], hb=[1, -59], sf=[-7, -57], pb=[-0.6, 1], face="normal"), "out"),
    KP(2, P(GL, hip=[-4, -35], top=[-9, -56], head=[-6, -65], hrot=-8.0, hf=[8, -49], hb=[2, -58], sf=[-6, -57], pb=[-0.6, 1], face="grin")),
    KP(3, P(GL, hip=[-2, -36], top=[-2, -59], head=[1, -69], hrot=0.0, hf=[13, -47], hb=[8, -60], face="grin")),
    KP(4, P(GL, head=[4, -71], hrot=8.0, hf=[15, -45], face="grin", pf=[-0.8, 1])),
    KP(5, P(GL, head=[3, -71], hrot=-5.0, hf=[15, -45], face="grin", pf=[-0.8, 1])),
    KP(6, P(GL, head=[4, -71], hrot=6.0, hf=[15, -45], face="grin", pf=[-0.8, 1]), hold=1),
    KP(8, P(GL, face="grin")),
    KP(9, P(GL)),
], ["opp_nac_1"], "Leitura fria (LEU O CONTRA): o contragolpe chega e ele já está indo: rola o ombro por baixo, o tronco desce e vai 6 px para trás com os pés no lugar, volta de pé com a mão da frente baixa e sorri de canto, balançando a cabeça ('eu vi'). Toca no lugar do K.O. de contragolpe que não entrou.")

# ------------------------------------------------------------------ Orlando Jequitibá: o rodado na canela e ele nem se mexe
# Guarda tailandesa alta (as duas luvas na altura da testa). Os pés, o quadril e o tronco ficam EXATAMENTE no lugar do 1º ao
# último quadro (só a cabeça e as luvas se mexem). O chute rodado do jogador (fight_player_spin_kick) bate ALTO (hit_point
# y -72, a canela dele no rosto/braço): 0-1 a canela do jogador bate na guarda e saltam lascas, como chutar madeira de lei;
# 2-3 ele baixa os olhos para a perna que caiu; 4 levanta a cabeça, sobrancelha erguida; 5-6 dá de ombros (1 px); 7-8 guarda.
GT = P(hf=[16, -60], hb=[12, -62], pf=[-0.5, 1], pb=[-0.4, 1])
R["oak_shin"] = anim(9, 10.0, [
    KP(0, P(GT, fx="lasca:20,-63;lasca:19,-58;lasca:22,-67")),
    KP(1, P(GT, fx="lasca:25,-66;lasca:23,-72;lasca:26,-58;lasca:21,-76"), "out"),
    KP(2, P(GT, head=[6, -70], hrot=16.0, hf=[17, -52], hb=[13, -55], pf=[-0.7, 1], pb=[-0.6, 1], fx="lasca:30,-68;lasca:27,-80;lasca:31,-56")),
    KP(3, P(GT, head=[6, -70], hrot=18.0, hf=[17, -52], hb=[13, -55], pf=[-0.7, 1], pb=[-0.6, 1])),
    KP(4, P(GT, hrot=0.0, hf=[17, -52], hb=[13, -55], pf=[-0.7, 1], pb=[-0.6, 1], face="brow")),
    KP(5, P(GT, top=[2, -62], head=[5, -72], hf=[17, -53], hb=[13, -56], pf=[-0.7, 1], pb=[-0.6, 1], face="brow")),
    KP(6, P(GT, hf=[17, -52], hb=[13, -55], pf=[-0.7, 1], pb=[-0.6, 1], face="brow")),
    KP(8, P(GT)),
], ["opp_nac_2"], "Canela de jequitibá (PERNA DE PAU): o chute rodado bate alto na guarda (a canela do jogador contra o braço dele) e saltam lascas de madeira; os pés, o quadril e o tronco não se mexem em nenhum quadro. Ele baixa os olhos para a canela, levanta a sobrancelha e dá de ombros. Toca no lugar do hit_spin quando o rodado não derrubou.")

# ------------------------------------------------------------------ Aurélio Soberano: folha completa
# Guarda do campeão: em pé reto, queixo nivelado, luvas na altura do peito/queixo sem tensão, pés na distância certa. Ele nunca
# se apressa: tudo dele é 1-2 px.
GC = P(hip=[0, -37], top=[2, -61], head=[5, -71], hf=[15, -57], hb=[11, -60], pf=[-0.5, 1], pb=[-0.4, 1], face="calm", tw=0.4)
R["champ_idle"] = anim(4, 4.0, [
    KP(0, P(GC)),
    KP(1, P(GC, top=[2, -62], head=[5, -72], hf=[15, -58], hb=[11, -61])),
    KP(2, P(GC)),
    KP(3, P(GC, hip=[0, -36], top=[2, -60], head=[5, -70], hf=[15, -56], hb=[11, -59])),
], ["opp_nac_champ"], "Aurélio (substitui o idle do rig): postura de quem já viu tudo: reto, queixo nivelado, luvas sem tensão na altura do peito, olhar meio fechado. Respira 1 px, devagar (4 fps).", loop=True, rename="idle")

R["champ_block"] = anim(3, 12.0, [
    KP(0, P(GC, hf=[16, -62], face="normal")),
    KP(1, P(GC, hip=[-1, -37], top=[1, -61], head=[4, -71], hrot=-4.0, hf=[20, -64], hb=[10, -63], face="normal"), "out"),
    KP(2, P(GC, hf=[16, -60])),
], ["opp_nac_champ"], "Aurélio (substitui o block do rig): não fecha a guarda, desvia o soco com a luva da frente (aparada curta) e mal recua 1 px.", rename="block")

R["champ_tired"] = anim(4, 4.0, [
    KP(0, P(GC, top=[2, -60], head=[5, -70], hf=[14, -50], hb=[9, -52], face="tired")),
    KP(1, P(GC, hip=[0, -36], top=[2, -59], head=[5, -69], hf=[14, -49], hb=[9, -51], face="tired")),
    KP(2, P(GC, hip=[0, -36], top=[2, -59], head=[5, -69], hf=[14, -49], hb=[9, -51], face="calm")),
    KP(3, P(GC, top=[2, -60], head=[5, -70], hf=[14, -50], hb=[9, -52], face="tired")),
], ["opp_nac_champ"], "Aurélio cansado (substitui o tired do rig): continua reto, queixo nivelado; só as luvas descem para a cintura e o peito arfa 1 px.", loop=True, rename="tired")

R["champ_victory"] = anim(4, 4.5, [
    KP(0, P(GC, hf=[18, -77], hb=[7, -49], pf=[-0.2, 1], face="calm")),
    KP(1, P(GC, top=[2, -62], head=[5, -72], hrot=-4.0, hf=[18, -78], hb=[7, -49], pf=[-0.2, 1], face="joy")),
    KP(2, P(GC, hf=[18, -77], hb=[7, -49], pf=[-0.2, 1], face="calm")),
    KP(3, P(GC, head=[6, -70], hrot=8.0, hf=[18, -76], hb=[7, -49], pf=[-0.2, 1], face="calm")),
], ["opp_nac_champ"], "Aurélio vence (substitui o victory do rig): não pula. Ergue UMA luva, a outra fica na cintura, e acena a cabeça devagar.", loop=True, rename="victory")

# Assinatura do campeão (qualquer trava dele segurou o golpe): 0 absorve (a cabeça vira 1 px, nada mais); 1 volta; 2 baixa as
# duas luvas, sem pressa; 3-5 balança a cabeça devagar ("já vi esse"), olhos meio fechados; 6 acena; 7-9 volta para a guarda.
R["seen_it"] = anim(10, 10.0, [
    KP(0, P(GC, hip=[-1, -37], top=[0, -61], head=[3, -71], hrot=-6.0, hf=[14, -58], hb=[10, -61], face="normal")),
    KP(1, P(GC, face="normal")),
    KP(2, P(GC, hf=[14, -47], hb=[9, -49], pf=[-0.8, 1], pb=[-0.8, 1])),
    KP(3, P(GC, head=[5, -71], hrot=-7.0, hf=[14, -47], hb=[9, -49], pf=[-0.8, 1], pb=[-0.8, 1])),
    KP(4, P(GC, head=[5, -71], hrot=7.0, hf=[14, -47], hb=[9, -49], pf=[-0.8, 1], pb=[-0.8, 1])),
    KP(5, P(GC, head=[5, -71], hrot=-5.0, hf=[14, -47], hb=[9, -49], pf=[-0.8, 1], pb=[-0.8, 1])),
    KP(6, P(GC, head=[6, -70], hrot=10.0, hf=[14, -47], hb=[9, -49], pf=[-0.8, 1], pb=[-0.8, 1])),
    KP(8, P(GC, hf=[15, -55], hb=[11, -58])),
    KP(9, P(GC)),
], ["opp_nac_champ"], "Campeão (sinal de qualquer trava dele: LEU O CONTRA, PERNA DE PAU, SAIU DA CHAVE e os da 8a1): absorve quase sem se mexer, baixa as luvas sem pressa, balança a cabeça devagar ('já vi esse') e volta para a guarda.")

# ------------------------------------------------------------------ James preparado: a fita de vídeo
# Parte do idle do James (peito estufado, mãos baixas). 0 segura a fita no peito, entre as luvas; 1 levanta e MOSTRA a fita para
# a escola, na altura do rosto; 2 PICO: bate a luva da frente na fita (tap_glove); 3 leva a fita por cima do ombro; 4 joga para
# trás (a fita sai girando); 5 a fita cai atrás dele; 6 volta ao idle com o meio sorriso. Nunca joga NA escola.
SOLTA = P(hip=[0, -37], top=[1, -62], head=[3, -73], hrot=-6.0, hf=[12, -44], hb=[6, -46], pf=[-0.2, 1], pb=[-0.2, 1],
          tw=0.2, face="smirk")
R["study"] = anim(7, 7.0, [
    KP(0, P(SOLTA, hf=[16, -52], hb=[6, -53], pf=[-0.5, 1], pb=[-0.5, 1], prop="fita", pp=[11, -57], pa=90.0)),
    KP(1, P(SOLTA, head=[4, -73], hrot=-2.0, hf=[22, -63], hb=[12, -64], pf=[-0.4, 1], pb=[-0.4, 1], prop="fita", pp=[17, -68], pa=90.0, face="sneer"), "out"),
    KP(2, P(SOLTA, head=[4, -73], hrot=-2.0, hf=[19, -77], hb=[15, -60], pf=[-0.6, 0.6], pb=[-0.4, 1], prop="fita", pp=[17, -68], pa=90.0, face="sneer")),
    KP(3, P(SOLTA, hrot=-8.0, hf=[13, -50], hb=[-4, -73], pf=[-0.5, 1], pb=[-1, 0.2], prop="fita_tras", pp=[-9, -80], pa=60.0)),
    KP(4, P(SOLTA, hrot=-8.0, hf=[12, -46], hb=[-9, -66], pf=[-0.3, 1], pb=[-0.6, 1], prop="fita_tras", pp=[-18, -82], pa=10.0), "out"),
    KP(5, P(SOLTA, prop="fita_tras", pp=[-32, -68], pa=-60.0, hb=[3, -47])),
    KP(6, P(SOLTA, prop="", pp=[-32, -66])),
], ["opp_james"], "James preparado (no lugar do gesto de desprezo, na apresentação): mostra a fita de vídeo com as suas lutas, bate nela com a luva (pico = quadro 2, tap_glove) e joga para trás por cima do ombro, para longe da escola. 7 quadros a 7 fps.", peak_frame=2, rename="study")

# Assinatura do James preparado (a trava estudada segurou o seu jeito): guarda fechada aguenta, ele abre, bate a luva da frente
# na testa ("estudei") com o meio sorriso, e volta para a guarda de sempre.
GF = P(hip=[-1, -37], top=[1, -61], head=[4, -70], hf=[13, -62], hb=[11, -64], far_glove_front=True,
       pf=[-0.1, 1], pb=[-0.1, 1], tw=0.5)
R["read_tape"] = anim(9, 11.0, [
    KP(0, P(GF, hf=[12, -62], hb=[10, -64])),
    KP(1, P(GF, hip=[-3, -37], top=[-2, -61], head=[1, -70], hf=[9, -62], hb=[7, -64], face="pain"), "out"),
    KP(2, P(GF, hip=[-2, -37], top=[0, -61], head=[3, -71], hf=[11, -62], hb=[9, -64])),
    KP(3, P(SOLTA, hf=[14, -76], pf=[-0.9, 0.4], face="smirk"), "out"),
    KP(4, P(SOLTA, hf=[12, -79], pf=[-0.9, 0.4], face="smirk"), hold=1),
    KP(6, P(SOLTA, hf=[15, -60], face="smirk")),
    KP(8, P(SOLTA)),
], ["opp_james"], "James preparado (assinatura: a trava que ele estudou segurou o seu jeito): a guarda fechada aguenta, ele abre as luvas e bate a da frente na testa ('estudei'), com o meio sorriso, e volta ao peito estufado.")

# Guarda do Teodoro no lugar do idle do rig: ombro de leitor (mão da frente baixa), respira e balança o ombro 1 px.
R["lince_idle"] = anim(4, 5.0, [
    KP(0, P(GL)),
    KP(1, P(GL, top=[0, -62], head=[3, -72], hb=[10, -63], sf=[2, -62], hf=[14, -49])),
    KP(2, P(GL)),
    KP(3, P(GL, hip=[-1, -36], top=[0, -60], head=[3, -70], hb=[10, -61], sf=[2, -59], hf=[14, -47])),
], ["opp_nac_1"], "Teodoro (substitui o idle do rig): guarda de contragolpista, mão da frente baixa na barriga, a de trás no queixo, ombro da frente erguido; respira 1 px.", loop=True, rename="idle")

dados = {"_sobre": "Fase 8b1: poses dos adversários da liga nacional e do James preparado (rig comum; make_golpes_jogador.gd só expande, make_sprites_elenco.gd modo nacional desenha). 'rename' = nome da ação no manifest (ex.: champ_idle vira <id>_idle). Gerado por tools/art/poses_8b1.py.",
         "moves": {}, "reactions": R}
json.dump(dados, open(os.path.join(AQUI, "golpes_8b1_adv.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok: golpes_8b1_adv.json (%d reações)" % len(R))
