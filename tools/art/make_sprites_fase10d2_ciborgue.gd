extends SceneTree
## Fase 10d2 (Artista de Personagens): FOLHA do CIBORGUE "A PRENSA" (opp_sec_ciborgue). Proposta A aprovada pelo dono.
## Corpo, peças, cores e guarda canhota = amostra aprovada (make_conceito_fase10d2_ciborgue.gd). Aqui: as POSES como dados
## (no espaço da amostra 144x136, chão 130; a lib desloca para o quadro 176x144) e as pranchas.
## Etapa 1 (este arquivo, modo "amostra"): entrada caindo do alto + aterrissagem e o K.O., para o dono ver antes da folha.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10d2_ciborgue.gd -- <repo> [<saida>]
## Grava em <saida>/docs/arte/mockups/: fase10d2_ciborgue_entrada_ko.png (1x, 640x360), fase10d2_ciborgue_entrada_ko_x3.png
## e fase10d2_ciborgue_acabamento.png (guarda aprovada x guarda com o acabamento, 3x, e rostos 8x).
## Só cores da paleta do jogo, sem modulate. Nada no manifest.

const PIVO := Vector2i(90, 138)   # depois de espelhar (desenho: x 85)

var L
var C
var R := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ poses (espaço da amostra)
func GUARDA(tique := false) -> Dictionary:
	return {
		"hip": V(66, 82), "hipN": V(70, 83), "hipF": V(62, 82),
		"fN": V(88, 123), "fF": V(50, 123), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(69, 56), V(15, 12.5), -8.0], "barriga": [V(66, 70), V(12, 10)],
		"shN": V(72, 48), "shF": V(60, 46),
		"hN": V(101, 45), "hF": V(94, 61), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(69, 22), "head": "guarda", "pescoco": [V(73, 44), V(76, 39)],
		"tk": V(51, 44), "tique": tique, "jam": false, "golpe": false,
	}

## entrada 1: caindo do alto (em pé, pernas soltas, bico da bota para baixo, braço de metal para cima, vapor subindo)
func QUEDA() -> Dictionary:
	return {
		"hip": V(67, 78), "hipN": V(70, 79), "hipF": V(63, 78),
		"fN": V(73, 120), "fF": V(61, 118), "calcN": 0.0, "calcF": 0.0, "botaN": 55.0, "botaF": 55.0,
		"peito": [V(68, 53), V(15, 12.5), -3.0], "barriga": [V(67, 67), V(12, 10)],
		"shN": V(73, 45), "shF": V(60, 44),
		"hN": V(90, 12), "hF": V(40, 34), "sN": -1.0, "sF": 1.0,
		"cab": Vector2i(67, 20), "head": "guarda", "pescoco": [V(72, 42), V(75, 37)],
		"tk": V(51, 41), "tique": false, "jam": false, "golpe": false,
		"fx_queda": V(66, 24), "vapores": [[V(47, 20), 3.0, 1], [V(43, 11), 2.2, 2]],
	}

## entrada 2: aterrissagem (agachado fundo, punho de prensa no chão, poeira e o chão estala)
func IMPACTO() -> Dictionary:
	return {
		"hip": V(64, 104), "hipN": V(68, 105), "hipF": V(60, 104),
		"fN": V(94, 123), "fF": V(40, 123), "calcN": 0.0, "calcF": 0.0, "kF": -1.0,
		"giro": 35.0, "peito": [V(79, 84), V(15, 12.5), 27.0], "barriga": [V(71, 95), V(12, 10)],
		"shN": V(88, 77), "shF": V(76, 73),
		"hN": V(106, 121), "hF": V(43, 94), "sN": -1.0, "sF": 1.0,
		"extra_tronco": [[V(80, 70), V(9, 6), 35.0], [V(70, 80), V(8, 9), 35.0]],
		"cab": Vector2i(82, 46), "head": "golpe", "pescoco": [V(87, 70), V(91, 65)],
		"tk": V(70, 66), "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(64, 55), 3.6, 1], [V(56, 50), 2.6, 2]],
		"poeira": V(74, 130), "poeira_l": 46.0, "estalo": V(108, 130),
	}

## entrada 3: levanta do agachado (o braço de metal ainda pendurado, vapor saindo)
func LEVANTA() -> Dictionary:
	return {
		"hip": V(66, 94), "hipN": V(70, 95), "hipF": V(62, 94),
		"fN": V(90, 123), "fF": V(45, 123), "calcN": 0.0, "calcF": 0.0, "kF": -1.0,
		"giro": 18.0, "peito": [V(73, 68), V(15, 12.5), 10.0], "barriga": [V(69, 82), V(12, 10)],
		"shN": V(79, 60), "shF": V(66, 57),
		"hN": V(96, 100), "hF": V(84, 80), "sN": 1.0, "sF": -1.0,
		"extra_tronco": [[V(70, 56), V(8, 5), 18.0]],
		"cab": Vector2i(72, 32), "head": "guarda", "pescoco": [V(77, 56), V(80, 51)],
		"tk": V(57, 52), "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(55, 40), 3.0, 4]],
	}

## K.O. 1: tomou o golpe (cabeça para trás, braço de metal solto, luz pisca)
func KO_ATINGIDO() -> Dictionary:
	return {
		"hip": V(63, 82), "hipN": V(67, 83), "hipF": V(59, 82),
		"fN": V(88, 123), "fF": V(50, 123), "calcN": 0.0, "calcF": 0.0,
		"giro": -12.0, "peito": [V(62, 57), V(15, 12.5), -20.0], "barriga": [V(62, 70), V(12, 10)],
		"shN": V(66, 49), "shF": V(53, 48),
		"hN": V(78, 90), "hF": V(36, 36), "sN": 1.0, "sF": 1.0,
		"cab": Vector2i(53, 20), "head": "ko", "pescoco": [V(63, 44), V(62, 39)],
		"tk": V(44, 43), "lamp": "r1", "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(40, 32), 2.6, 5]],
	}

## K.O. 2: os joelhos cedem primeiro (de joelhos, o tronco cai para a frente, o braço de metal arrasta no chão)
func KO_JOELHOS() -> Dictionary:
	return {
		"hip": V(62, 104), "hipN": V(66, 105), "hipF": V(58, 104),
		"fN": V(50, 127), "fF": V(44, 127), "calcN": 0.0, "calcF": 0.0, "botaN": 180.0, "botaF": 180.0,
		"giro": 8.0, "peito": [V(66, 80), V(15, 12.5), 0.0], "barriga": [V(63, 93), V(12, 10)],
		"shN": V(70, 72), "shF": V(57, 71),
		"hN": V(86, 126), "hF": V(52, 112), "sN": 1.0, "sF": 1.0,
		"cab": Vector2i(64, 45), "head": "ko", "pescoco": [V(67, 67), V(70, 63)],
		"tk": V(51, 64), "lamp": "d2", "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(47, 52), 2.4, 6]],
	}

## K.O. 3: senta e o tronco vai para trás (o braço de metal cai no chão com o peso)
func KO_SENTA() -> Dictionary:
	return {
		"hip": V(60, 122), "hipN": V(64, 123), "hipF": V(57, 122),
		"fN": V(100, 123), "fF": V(94, 123), "calcN": 0.0, "calcF": 0.0,
		"giro": -22.0, "peito": [V(51, 100), V(15, 12.5), -30.0], "barriga": [V(56, 111), V(12, 10)],
		"shN": V(52, 90), "shF": V(41, 88),
		"hN": V(84, 126), "hF": V(28, 124), "sN": 1.0, "sF": 1.0,
		"cab": Vector2i(32, 60), "head": "ko", "pescoco": [V(46, 84), V(43, 79)],
		"tk": V(37, 86), "lamp": "d2", "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(32, 74), 2.6, 7]],
	}

## K.O. 4: deitado de costas, os ombros levantados pelo compressor (que aparece embaixo, com as cintas e a placa), barriga
## de homem grande debaixo do avental, joelho de cá dobrado, bota de lá com o bico para cima, cabeça desenhada deitada
func KO_DEITADO(wisp := 0) -> Dictionary:
	return {
		"hip": V(80, 121), "hipN": V(84, 121), "hipF": V(78, 123),
		"fN": V(110, 123), "fF": V(121, 124), "calcN": 0.0, "calcF": 0.0, "botaF": -90.0,
		"giro": -72.0, "peito": [V(54, 109), V(15, 13.0), -80.0], "barriga": [V(68, 114), V(12, 10)],
		"extra_tronco": [[V(46, 112), V(9, 8), -72.0]], "extra_avental": [[V(68, 107), V(12, 7), -6.0]],
		"shN": V(45, 106), "shF": V(43, 110),
		"hN": V(84, 125), "elN": V(60, 123), "wrN": V(82, 125), "sN": 1.0, "hF": V(14, 126), "sF": 1.0,
		"cab": Vector2i(6, 112), "head": "deitado", "pescoco": [V(38, 109), V(24, 121)],
		"tk": V(25, 121), "tank_front": true, "lamp": "d2", "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(22 - wisp, 110 - wisp * 4), 1.8, 8], [V(18 - wisp, 102 - wisp * 4), 1.3, 9]],
	}

# ------------------------------------------------------------------------------------------------ ajudantes de pose
func com(P: Dictionary, over: Dictionary) -> Dictionary:
	var q := P.duplicate(true)
	for k in over:
		q[k] = over[k]
	return q

const CIMA := ["shN", "shF", "hN", "hF", "elN", "wrN", "tk"]
## desloca o corpo de cima (respiração, tranco): ombros, mãos, cabeça, pescoço, peito, compressor
func sobe(P0: Dictionary, d: Vector2) -> Dictionary:
	var P := P0.duplicate(true)
	for k in CIMA:
		if P.has(k):
			P[k] = (P[k] as Vector2) + d
	var pe: Array = P.peito
	pe[0] = (pe[0] as Vector2) + d
	var pc: Array = P.pescoco
	P.pescoco = [(pc[0] as Vector2) + d, (pc[1] as Vector2) + d]
	P.cab = (P.cab as Vector2i) + Vector2i(int(d.x), int(d.y))
	return P

# ------------------------------------------------------------------------------------------------ golpes
## direto da prensa (contato) = o golpe da amostra aprovada
func GOLPE() -> Dictionary:
	return {
		"hip": V(70, 84), "hipN": V(75, 85), "hipF": V(65, 84),
		"fN": V(93, 123), "fF": V(47, 119), "calcN": 0.0, "calcF": 1.0,
		"peito": [V(75, 57), V(15, 12.5), -14.0], "barriga": [V(71, 71), V(12, 10)],
		"shN": V(79, 49), "shF": V(66, 46),
		"hN": V(126, 47), "hF": V(93, 59), "sN": -1.0, "sF": -1.0, "far": "mid",
		"cab": Vector2i(74, 24), "head": "golpe", "pescoco": [V(78, 45), V(81, 41)],
		"tk": V(56, 44), "tique": true, "jam": false, "golpe": true,
	}

## antecipação: a prensa recua até o peito, o tronco torce para trás
func ARMA_PRENSA() -> Dictionary:
	return com(GUARDA(), {"hip": V(65, 82), "peito": [V(67, 56), V(15, 12.5), -10.0], "shN": V(69, 49),
		"hN": V(84, 58), "cab": Vector2i(67, 23), "pescoco": [V(71, 45), V(74, 40)], "tk": V(49, 44), "head": "golpe"})

## depois do contato: o corpo ainda vai 2 px, o vapor do "tss" sobe
func PASSOU() -> Dictionary:
	var P := sobe(GOLPE(), V(2, 0))
	P.golpe = false
	P.tique = false
	P.vapores = [[V(52, 26), 3.4, 4], [V(45, 31), 2.4, 5]]
	return P

func RECUPERA() -> Dictionary:
	return com(GUARDA(), {"hip": V(68, 83), "hipN": V(72, 84), "hipF": V(63, 83), "fF": V(49, 123),
		"peito": [V(72, 56), V(15, 12.5), -11.0], "barriga": [V(68, 70), V(12, 10)], "shN": V(75, 49), "shF": V(63, 46),
		"hN": V(110, 46), "hF": V(92, 57), "cab": Vector2i(71, 23), "pescoco": [V(75, 45), V(78, 40)], "tk": V(53, 44),
		"vapores": [[V(48, 22), 2.2, 6]]})

## golpe da mão de gente (luva de raspa): arma no queixo, estica na altura do rosto, a prensa fica no peito
func ARMA_MAO() -> Dictionary:
	return com(GUARDA(), {"hF": V(86, 47), "head": "golpe"})

func MAO() -> Dictionary:
	return com(GUARDA(), {"hip": V(68, 82), "hipN": V(72, 83), "hipF": V(63, 82), "fN": V(90, 123), "fF": V(51, 120),
		"calcF": 1.0, "peito": [V(71, 55), V(15, 12.5), -4.0], "barriga": [V(67, 69), V(12, 10)],
		"shN": V(73, 48), "shF": V(66, 45), "hN": V(90, 56), "hF": V(112, 40), "far": "mid",
		"cab": Vector2i(71, 22), "head": "golpe", "pescoco": [V(75, 44), V(78, 39)], "tk": V(53, 43)})

# ------------------------------------------------------------------------------------------------ emperrado (a janela)
## 1: o braço para no meio do caminho (a janela começa AQUI, junto com o gesto): luz vermelha, faísca curta
func TRAVANDO() -> Dictionary:
	return com(GOLPE(), {"hN": V(104, 34), "golpe": false, "tique": false, "trava": true, "lamp": "r3", "head": "olha",
		"vapores": [[V(96, 34), 2.4, 3]]})

## 2: travou em L (cotovelo na frente, punho para cima), faísca e vapor; a mão de gente ainda no queixo
func EMPERRADO(bate := true) -> Dictionary:
	var P := {
		"hip": V(66, 82), "hipN": V(70, 83), "hipF": V(62, 82),
		"fN": V(87, 123), "fF": V(49, 123), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(68, 56), V(15, 12.5), -4.0], "barriga": [V(66, 70), V(12, 10)],
		"shN": V(71, 49), "shF": V(59, 47),
		"hN": V(96, 30), "elN": V(92, 57), "wrN": V(95, 35), "sN": 1.0,
		"hF": V(93, 65), "sF": -1.0, "far": "front", "bate": true,
		"cab": Vector2i(66, 25), "head": "olha", "pescoco": [V(70, 46), V(73, 41)],
		"tk": V(50, 45), "tique": false, "jam": true, "golpe": false,
	}
	if not bate:
		P.hF = V(89, 50)
		P.far = "back"
		P.bate = false
	return P

## a mão de gente arma embaixo para bater no cotovelo
func ARMA_TAPA() -> Dictionary:
	return com(EMPERRADO(), {"hF": V(84, 80), "bate": false})

## destrava: o braço dispara para cima de uma vez ("plim"), a luz volta a verde
func DESTRAVA() -> Dictionary:
	return com(GUARDA(), {"shN": V(71, 47), "hN": V(92, 9), "sN": -1.0, "hF": V(88, 52), "head": "olha",
		"cab": Vector2i(67, 23), "vapores": [[V(86, 50), 3.6, 11], [V(95, 44), 2.4, 12], [V(48, 22), 2.6, 13]]})

# ------------------------------------------------------------------------------------------------ dano, esquiva, queda
func TOMOU(forte := false) -> Dictionary:
	var P := com(GUARDA(), {"giro": -6.0, "peito": [V(66, 56), V(15, 12.5), -14.0], "shN": V(69, 48), "shF": V(57, 46),
		"cab": Vector2i(63, 23), "head": "ko", "pescoco": [V(69, 44), V(71, 39)], "hN": V(96, 49), "hF": V(86, 53),
		"tk": V(48, 44), "lamp": "r1"})
	# mais legível na luta: o tronco vai para trás, a prensa cai para a frente e a mão de gente voa para trás
	P = sobe(P, V(-3, 1))
	P.hN = V(98, 64)
	P.sN = 1.0
	P.hF = V(46, 40)
	P.sF = 1.0
	P.vapores = [[V(42, 30), 2.2, 24]]
	if forte:
		P = sobe(P, V(-3, 2))
		P.head = "golpe"
		P.peito = [V(60, 58), V(15, 12.5), -18.0]
	return P

func ESQUIVA(fundo := false) -> Dictionary:
	var P := {
		"hip": V(63, 84), "hipN": V(67, 85), "hipF": V(59, 84),
		"fN": V(88, 123), "fF": V(50, 123), "calcN": 0.0, "calcF": 0.0,
		"giro": -16.0, "peito": [V(60, 60), V(15, 12.5), -22.0], "barriga": [V(62, 73), V(12, 10)],
		"extra_tronco": [[V(56, 52), V(8, 5), -16.0]],
		"shN": V(63, 53), "shF": V(51, 51),
		"hN": V(90, 54), "hF": V(80, 58), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(53, 29), "head": "guarda", "pescoco": [V(61, 49), V(60, 44)],
		"tk": V(42, 49), "tique": false, "jam": false, "golpe": false,
	}
	# mais legível: o corpo de cima desce e recua mais (os pés não saem do lugar)
	P = sobe(P, V(-3, 4))
	P.hip = V(62, 86)
	if fundo:
		P = sobe(P, V(-4, 5))
		P.giro = -20.0
		P.peito = [V(57, 63), V(15, 12.5), -26.0]
		P.hip = V(62, 85)
	return P

## caído (knockdown): senta no chão, apoiado na mão de gente atrás, a prensa no joelho
func SENTADO(cab := "olha", dy := 0) -> Dictionary:
	var P := {
		"hip": V(60, 122), "hipN": V(64, 123), "hipF": V(57, 122),
		"fN": V(98, 123), "fF": V(92, 123), "calcN": 0.0, "calcF": 0.0,
		"giro": -10.0, "peito": [V(55, 98), V(15, 12.5), -18.0], "barriga": [V(58, 110), V(12, 10)],
		"shN": V(58, 88), "shF": V(47, 86),
		"hN": V(88, 108), "hF": V(34, 124), "sN": -1.0, "sF": 1.0,
		"cab": Vector2i(43, 57), "head": cab, "pescoco": [V(54, 82), V(53, 77)],
		"tk": V(42, 84), "lamp": "r1", "tique": false, "jam": false, "golpe": false,
		"vapores": [[V(40, 72), 2.2, 14]],
	}
	if dy != 0:
		P = sobe(P, V(0, dy))
	return P

# ------------------------------------------------------------------------------------------------ chão (de costas) e clinch (preso)
## no chão, de costas: o mesmo corpo do K.O. deitado (ombros no compressor), mas acordado: joelhos para cima, prensa em guarda
func CHAO() -> Dictionary:
	return {
		"hip": V(80, 121), "hipN": V(84, 121), "hipF": V(78, 123),
		"fN": V(106, 123), "fF": V(99, 124), "calcN": 0.0, "calcF": 0.0,
		"giro": -66.0, "peito": [V(54, 107), V(15, 13.0), -76.0], "barriga": [V(68, 113), V(12, 10)],
		"extra_tronco": [[V(46, 110), V(9, 8), -66.0]], "extra_avental": [[V(68, 106), V(12, 7), -6.0]],
		"shN": V(45, 103), "shF": V(43, 107),
		"hN": V(62, 80), "hF": V(32, 98), "sN": -1.0, "sF": 1.0,
		"cab": Vector2i(6, 108), "head": "deitado_olho", "pescoco": [V(38, 106), V(24, 117)],
		"tk": V(25, 119), "tank_front": true, "lamp": "gr3", "tique": false, "jam": false, "golpe": false,
	}

func CHAO_DANO(forte := false) -> Dictionary:
	var P := com(CHAO(), {"head": "deitado", "hN": V(58, 92), "sN": 1.0, "lamp": "r1", "cab": Vector2i(5, 111),
		"pescoco": [V(38, 107), V(23, 120)]})
	P = sobe(P, V(-1, 2))
	if forte:
		P = sobe(P, V(-1, 1))
		P.vapores = [[V(20, 100), 2.0, 25]]
	return P

func CHAO_SOCO() -> Dictionary:
	return com(CHAO(), {"hN": V(76, 58), "sN": -1.0, "tique": true, "vapores": [[V(16, 104), 3.0, 26]]})

## desiste: a prensa sobe e bate na lona (baixo = o tapa, com poeirinha)
func CHAO_TAPA(baixo: bool) -> Dictionary:
	var P := com(CHAO(), {"head": "deitado", "hN": V(70, 90), "sN": -1.0})
	if baixo:
		P.hN = V(84, 126)
		P.sN = 1.0
		P.poeira = V(82, 130)
		P.poeira_l = 14.0
	return P

func CHAO_TRAVANDO() -> Dictionary:
	return com(CHAO(), {"hN": V(72, 66), "trava": true, "lamp": "r3"})

func CHAO_EMPERRADO(bate := true) -> Dictionary:
	var P := com(CHAO(), {"elN": V(66, 96), "wrN": V(68, 74), "hN": V(68, 74), "jam": true, "far": "front",
		"hF": V(70, 100), "sF": -1.0, "bate": true})
	if not bate:
		P.hF = V(32, 98)
		P.sF = 1.0
		P.far = "back"
		P.bate = false
	return P

func CHAO_DESTRAVA() -> Dictionary:
	return com(CHAO(), {"hN": V(52, 56), "sN": -1.0, "vapores": [[V(58, 86), 3.4, 27], [V(66, 80), 2.2, 28]]})

## preso no clinch: curvado para a frente, cabeça baixa (debaixo do braço do lutador), prensa pendurada empurrando
func PRESO(tss := false) -> Dictionary:
	var P := {
		"hip": V(64, 86), "hipN": V(68, 87), "hipF": V(60, 86),
		"fN": V(90, 123), "fF": V(44, 123), "calcN": 0.0, "calcF": 0.0, "kF": 1.0,
		"giro": 32.0, "peito": [V(77, 72), V(15, 12.5), 24.0], "barriga": [V(70, 83), V(12, 10)],
		"extra_tronco": [[V(80, 62), V(9, 6), 32.0]],
		"shN": V(85, 66), "shF": V(74, 62),
		"hN": V(104, 98), "hF": V(102, 82), "sN": 1.0, "sF": -1.0,
		"cab": Vector2i(84, 46), "head": "golpe", "pescoco": [V(86, 62), V(90, 57)],
		"tk": V(64, 56), "lamp": "gr3", "tique": tss, "jam": false, "golpe": false,
	}
	return P

func PRESO_TRAVANDO() -> Dictionary:
	return com(PRESO(), {"hN": V(114, 60), "sN": -1.0, "trava": true, "lamp": "r3", "head": "olha"})

func PRESO_EMPERRADO(bate := true) -> Dictionary:
	var P := com(PRESO(), {"elN": V(106, 72), "wrN": V(108, 50), "hN": V(108, 50), "jam": true, "far": "front",
		"hF": V(110, 80), "sF": -1.0, "bate": true, "head": "olha"})
	if not bate:
		P.hF = V(102, 82)
		P.far = "back"
		P.bate = false
	return P

func PRESO_DESTRAVA() -> Dictionary:
	return com(PRESO(), {"hN": V(102, 24), "sN": -1.0, "head": "olha", "vapores": [[V(104, 62), 3.4, 29], [V(112, 56), 2.2, 30]]})

# ------------------------------------------------------------------------------------------------ entrada e comemoração
func QUEDA2() -> Dictionary:
	return com(QUEDA(), {"fN": V(74, 121), "fF": V(60, 119), "hN": V(91, 13), "hF": V(41, 36),
		"fx_queda": V(64, 22), "vapores": [[V(46, 16), 3.2, 15], [V(41, 6), 2.0, 16]]})

func VITORIA(k: int) -> Dictionary:
	var P := com(GUARDA(), {"hN": V(112, 14), "sN": -1.0, "hF": V(84, 72), "sF": -1.0, "head": "grita",
		"vapores": [[V(49, 30), 3.6, 17], [V(43, 22), 2.4, 18]]})
	if k == 1:
		P.tique = true
		P.vapores = [[V(48, 26), 4.2, 19], [V(41, 16), 3.0, 20], [V(56, 18), 2.0, 21]]
		P = sobe(P, V(0, -1))
	elif k == 2:
		# o braço dobrado (o "muque" da prensa), o punho ao lado do rosto
		P.erase("hN")
		P.elN = V(94, 52)
		P.wrN = V(98, 31)
		P.hN = V(98, 31)
		P.vapores = [[V(50, 30), 2.6, 22]]
	return P

# ================================================================================================ pranchas
func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func blit_r(dst: Image, src: Image, r: Rect2i, x: int, y: int) -> void:
	dst.blend_rect(src, r, Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func cartao(fr: Image, r: Rect2i, k: int) -> Image:
	var card := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	card.fill(L.col("b0"))
	var gy: int = C.GY + 1 - r.position.y
	if gy < r.size.y:
		L.R(card, 0, gy, r.size.x, r.size.y - gy, "d1")
	blit_r(card, fr, r, 0, 0)
	return C.scaled(card, k)

func gerar(P: Dictionary) -> Image:
	C.build(P)
	return C.flipped(C.render())

func conferir(fr: Array, nomes: Array) -> void:
	var pal := {}
	for kk in L.PAL_HEX:
		pal[L.PAL_HEX[kk]] = true
	for k in fr.size():
		var im0: Image = fr[k]
		for y in im0.get_height():
			for x in im0.get_width():
				var c := im0.get_pixel(x, y)
				if c.a > 0.0 and not pal.has(c.to_html(false)):
					print("AVISO cor fora da paleta em ", nomes[k], " ", x, ",", y)
					return

## etapa 1 (amostra já aprovada): entrada + K.O. e o antes/depois do acabamento. Só roda com o argumento "amostra".
func amostra(out: String, mock: String, dbg: bool) -> void:
	var W: int = C.W
	var H: int = C.H
	var GY: int = C.GY

	var ent := [QUEDA(), IMPACTO(), LEVANTA(), GUARDA()]
	var ent_n := ["CAINDO DO ALTO", "ATERRISSA", "LEVANTA", "GUARDA"]
	var ko := [KO_ATINGIDO(), KO_JOELHOS(), KO_SENTA(), KO_DEITADO()]
	var ko_n := ["TOMOU", "JOELHOS CEDEM", "SENTA E CAI", "NO CHÃO"]
	var fe := []
	var fk := []
	for P in ent:
		fe.append(gerar(P))
	for P in ko:
		fk.append(gerar(P))
	conferir(fe + fk, ent_n + ko_n)
	var guarda_nova: Image = fe[3]

	# ------------------------------------------------------------------- 3x: duas fileiras (entrada, K.O.), quadro inteiro
	var cw := W * 3
	var x3 := Image.create_empty(4 * (cw + 6) + 6, 2 * (H * 3 + 20) + 8, false, Image.FORMAT_RGBA8)
	x3.fill(L.col("d1"))
	for row in 2:
		var frs: Array = fe if row == 0 else fk
		var nms: Array = ent_n if row == 0 else ko_n
		var y0 := 4 + row * (H * 3 + 20)
		for k in 4:
			var xx := 6 + k * (cw + 6)
			var c3 := cartao(frs[k], Rect2i(0, 0, W, H), 3)
			# pivô marcado no chão (cruz pequena)
			for d in range(-3, 4):
				c3.set_pixel(PIVO.x * 3 + 1 + d, (GY + 2) * 3 + 1, L.col("y1"))
			blit(x3, c3, xx, y0 + 12)
			txt(x3, "3X %s %d - %s" % ["ENTRADA" if row == 0 else "K.O.", k + 1, nms[k]], xx + 2, y0 + 2, "y1")
	x3.save_png(mock + "fase10d2_ciborgue_entrada_ko_x3.png")

	# ------------------------------------------------------------------- 1x: as duas sequências e no hangar
	var hangar0 := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar0.convert(Image.FORMAT_RGBA8)
	var cx := 360
	var feet_y := 318
	var b := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	b.fill(L.col("d1"))
	L.text(b, "10D2 - A PRENSA: AMOSTRA DA ENTRADA (CAI DO ALTO) E DO K.O. - 1X, VIRADO PARA A ESQUERDA", 6, 4, "y1", 1, "ink")
	for row in 2:
		var frs: Array = fe if row == 0 else fk
		var nms: Array = ent_n if row == 0 else ko_n
		var y0 := 14 + row * 173
		var ph := 169
		if row == 0:
			pass
		L.R(b, 4, y0, 380, ph, "b0")
		var chao := y0 + ph - 12
		L.R(b, 4, chao + 1, 380, ph - (chao + 1 - y0), "d1")
		txt(b, "ENTRADA" if row == 0 else "K.O.", 8, y0 + 3, "y1")
		var larg := 0
		for k in 4:
			larg += C.bbox(frs[k]).size.x
		var gap := (370 - larg) / 5
		var xx := 4 + gap
		for k in 4:
			var fr: Image = frs[k]
			var bb: Rect2i = C.bbox(fr)
			var lift := 10 if (row == 0 and k == 0) else 0
			blit_r(b, fr, bb, xx, chao - (GY - bb.position.y) - lift)
			var s: String = nms[k]
			txt(b, s, xx + bb.size.x / 2 - L.text_w(s) / 2, chao + 2, "cream")
			xx += bb.size.x + gap
		# no hangar: aterrissagem / deitado
		var hg: Image = hangar0.duplicate()
		var fr2: Image = frs[1] if row == 0 else frs[3]
		blit(hg, fr2, cx - PIVO.x, feet_y - GY)
		blit_r(b, hg, Rect2i(cx - 150, feet_y + 12 - ph, 248, ph), 388, y0)
		var et := "NO HANGAR: ATERRISSA" if row == 0 else "NO HANGAR: NO CHÃO"
		L.R(b, 388, y0, L.text_w(et) + 6, 11, "ink")
		txt(b, et, 391, y0 + 2, "y1")
	b.save_png(mock + "fase10d2_ciborgue_entrada_ko.png")

	# ------------------------------------------------------------------- acabamento: guarda aprovada x guarda com acabamento
	var ap := Image.load_from_file(R + "docs/arte/mockups/fase10d2_ciborgue_amostra_x3.png")
	ap.convert(Image.FORMAT_RGBA8)
	var fundo: Color = L.col("d1")
	var xe := 6
	while xe < ap.get_width() and ap.get_pixel(xe, 40) != fundo:
		xe += 1
	var antes := ap.get_region(Rect2i(6, 14, xe - 6, ap.get_height() - 14))
	var bbn: Rect2i = C.bbox(guarda_nova).grow(6)
	bbn.position.y = 0
	bbn.size.y = 136 - 8 + 8
	var depois := cartao(guarda_nova, Rect2i(bbn.position.x, 8, bbn.size.x, H - 8), 3)
	var ac := Image.create_empty(antes.get_width() + depois.get_width() + 18, maxi(antes.get_height(), depois.get_height()) + 20,
		false, Image.FORMAT_RGBA8)
	ac.fill(fundo)
	blit(ac, antes, 6, 16)
	blit(ac, depois, antes.get_width() + 12, 16)
	txt(ac, "ANTES (AMOSTRA APROVADA)", 8, 4, "g3")
	txt(ac, "DEPOIS (SÓ ACABAMENTO)", antes.get_width() + 14, 4, "y1")
	ac.save_png(mock + "fase10d2_ciborgue_acabamento.png")
	if dbg:
		C.scaled(guarda_nova.get_region(Rect2i(40, 20, 90, 80)), 6).save_png(out + "dbg_guarda6.png")
		for k in 4:
			C.scaled((fk[k] as Image), 4).save_png(out + "dbg_ko%d.png" % k)
	print("amostra ok ", mock)

# ================================================================================================ folha completa
const OPP := "opp_sec_ciborgue"

func faixas() -> Array:
	# [ação, quadros, fps, loop, extras]
	return [
		["idle", [GUARDA(), sobe(GUARDA(), V(0, 1)), GUARDA(true), com(sobe(GUARDA(), V(0, 1)), {"vapores": [[V(46, 22), 2.0, 23]]})],
			6.0, true, {"tique_frame": 2, "sb": ["guarda"],
			"note": "A PRENSA em guarda canhota (o braço de metal é o da frente, do lado de cá = o ESQUERDO dele). O TIQUE de máquina é o quadro 2: o pistão do cotovelo encolhe e o compressor solta o 'tss' (som no quadro 2, todo ciclo, ritmo fixo: 4 quadros a 6 fps = 0,67 s)."}],
		["heavy", [ARMA_PRENSA(), GOLPE(), PASSOU(), RECUPERA()], 10.0, false, {"hit_frame": 1, "sb": ["arma_prensa", "direto", "passou", "recupera"],
			"note": "Direto da prensa: a prensa recua ao peito, o quadril gira, o calcanhar de trás sobe e o compressor solta o 'tss' no contato."}],
		["jab", [ARMA_MAO(), MAO(), ARMA_MAO()], 12.0, false, {"hit_frame": 1, "sb": ["arma_mao", "mao", "volta_mao"],
			"note": "Golpe da mão de gente (luva de raspa): estica na altura do rosto; a prensa fica guardando o peito."}],
		["jam_start", [TRAVANDO(), EMPERRADO(false)], 10.0, false, {"sb": ["travando", "travou"],
			"note": "EMPERRADO, início: a JANELA começa no quadro 0 (o braço para no meio do soco, luz vermelha, faísca curta). Quadro 1: travou em L, faísca e vapor no cotovelo, a cabeça olha o braço."}],
		["jam_hold", [ARMA_TAPA(), EMPERRADO()], 6.0, true, {"sb": ["arma_tapa", "tapa"],
			"note": "EMPERRADO, segurando: a mão de gente bate no cotovelo por baixo (quadro 1 = o tapa: som de lata). Loop até completar ~1 s desde o início do jam_start."}],
		["jam_release", [DESTRAVA(), GUARDA()], 10.0, false, {"sb": ["destrava", "volta_guarda"],
			"note": "Destrava: o braço dispara para cima de uma vez ('plim' + vapor), a luz volta a verde, e cai de volta na guarda. Fim da janela no quadro 0."}],
		["hit", [TOMOU(), TOMOU(true), sobe(GUARDA(), V(-1, 0))], 12.0, false, {"sb": ["tomou_a", "tomou_b", "volta"]}],
		["dodge", [ESQUIVA(), ESQUIVA(true), ESQUIVA()], 10.0, false, {"sb": ["esquiva_a", "esquiva_b", "esquiva_c"]}],
		["fall", [KO_ATINGIDO(), SENTADO("ko", 1), CHAO()], 10.0, false, {"ground_frame": 1, "sb": ["cai", "senta", "chao_caiu"],
			"note": "Caído (knockdown): tomba e senta no chão, apoiado na mão de gente; a prensa no joelho, a luz piscando."}],
		["ground_bottom_idle", [CHAO(), sobe(CHAO(), V(0, 1))], 4.0, true, {"sb": ["chao"],
			"note": "No chão, de costas (Por cima / Finalização): os ombros apoiados no compressor, joelhos para cima, a prensa erguida em guarda, a cabeça levantada olhando."}],
		["ground_hit", [CHAO_DANO(), CHAO_DANO(true), CHAO()], 12.0, false, {"sb": ["chao_dano_a", "chao_dano_b", "chao_volta"],
			"note": "Leva golpe no chão: a cabeça bate na lona, a prensa encolhe, a luz pisca; volta."}],
		["ground_punch", [com(CHAO(), {"hN": V(54, 96), "sN": 1.0}), CHAO_SOCO(), CHAO()], 12.0, false, {"hit_frame": 1,
			"sb": ["chao_arma", "chao_soco", "chao_volta2"], "note": "Soco de baixo: a prensa sobe reta contra quem está por cima (1 = contato, com o 'tss')."}],
		["tap_out", [CHAO_TAPA(false), CHAO_TAPA(true), CHAO_TAPA(false), CHAO_TAPA(true), CHAO_TAPA(false), CHAO_TAPA(true)], 10.0, false,
			{"sb": ["desiste"], "note": "Desiste (Finalização): de costas, bate a prensa na lona três vezes (quadros 1, 3 e 5: som de lata no chão)."}],
		["held_clinch", [sobe(PRESO(), V(0, 0)), sobe(PRESO(), V(1, 0)), sobe(PRESO(), V(0, 1)), sobe(PRESO(true), V(-1, 0)),
			sobe(PRESO(), V(0, 0)), sobe(PRESO(), V(1, 1))], 8.0, true, {"sb": ["preso"],
			"note": "Preso no clinch: curvado para a frente, a cabeça baixa presa debaixo do braço do lutador, a prensa pendurada empurrando; se debate 1 px (o quadro 3 tem o 'tss')."}],
		["hit_clinch", [sobe(com(PRESO(), {"head": "ko", "lamp": "r1"}), V(-2, 2)), sobe(com(PRESO(), {"head": "golpe"}), V(-1, 1)), PRESO()],
			12.0, false, {"sb": ["preso_dano_a", "preso_dano_b", "preso_volta"], "note": "Leva golpe preso: o corpo afunda e recua 2 px; volta ao preso."}],
		["jam_ground_start", [CHAO_TRAVANDO(), CHAO_EMPERRADO(false)], 10.0, false, {"sb": ["chao_travando", "chao_travou"],
			"note": "EMPERRADO NO CHÃO (M4): o mesmo gesto do em pé. Quadro 0 = a janela começa (o braço para no meio do soco de baixo, luz vermelha, faísca)."}],
		["jam_ground_hold", [com(CHAO_EMPERRADO(), {"hF": V(52, 114), "bate": false}), CHAO_EMPERRADO()], 6.0, true,
			{"sb": ["chao_arma_tapa", "chao_tapa"], "note": "No chão, segurando: a mão de gente bate no cotovelo (quadro 1 = o tapa)."}],
		["jam_ground_release", [CHAO_DESTRAVA(), CHAO()], 10.0, false, {"sb": ["chao_destrava", "chao_volta3"],
			"note": "No chão, destrava: o braço dispara reto para cima ('plim'), luz verde; volta à guarda de chão."}],
		["jam_clinch_start", [PRESO_TRAVANDO(), PRESO_EMPERRADO(false)], 10.0, false, {"sb": ["preso_travando", "preso_travou"],
			"note": "EMPERRADO PRESO NO CLINCH (M4): quadro 0 = a janela começa (o braço para no meio, luz vermelha, faísca)."}],
		["jam_clinch_hold", [com(PRESO_EMPERRADO(), {"hF": V(96, 94), "bate": false}), PRESO_EMPERRADO()], 6.0, true,
			{"sb": ["preso_arma_tapa", "preso_tapa"], "note": "Preso, segurando: a mão de gente bate no cotovelo (quadro 1 = o tapa)."}],
		["jam_clinch_release", [PRESO_DESTRAVA(), PRESO()], 10.0, false, {"sb": ["preso_destrava", "preso_volta2"],
			"note": "Preso, destrava: o braço dispara para cima ('plim'), luz verde; volta ao preso."}],
		["ko", [KO_ATINGIDO(), KO_JOELHOS(), KO_SENTA(), KO_DEITADO(), KO_DEITADO(1)], 8.0, false,
			{"ground_frame": 3, "hold_last": true, "sb": ["ko_tomou", "ko_joelhos", "ko_senta", "ko_chao", "ko_fim"],
			"note": "K.O.: os joelhos cedem primeiro, depois senta e cai de costas em cima do compressor; luz apagada e um fio de vapor."}],
		["entrance", [QUEDA(), QUEDA2()], 8.0, true, {"sb": ["caindo"],
			"note": "Entrada: cai do alto em pé (a UI desce o sprite); loop de 2 quadros enquanto cai. Depois, 'land'."}],
		["land", [IMPACTO(), LEVANTA(), GUARDA()], 8.0, false, {"ground_frame": 0, "sb": ["aterrissa", "levanta", "guarda_entrada"],
			"note": "Aterrissagem: quadro 0 = o impacto (punho no chão, poeira, o chão estala: tremida de 2 px e o som de queda metálica aqui)."}],
		["victory", [VITORIA(0), VITORIA(1), VITORIA(2), VITORIA(1)], 4.0, true, {"sb": ["vitoria"],
			"note": "Comemoração: a prensa no alto, o grito e o compressor soltando vapor; quadro 2 é o 'muque' da prensa."}],
	]

func rel(p: Vector2) -> Array:
	return [int(round(C.W - 1 - p.x)) - PIVO.x, int(round(p.y)) - PIVO.y]

func folha(out: String, mock: String) -> void:
	var W: int = C.W
	var H: int = C.H
	var GY: int = C.GY
	var dir := out + "assets/sprites/opponents/" + OPP + "/"
	DirAccess.make_dir_recursive_absolute(dir)
	var reg := {"_sobre": "Fase 10d2 (Artista de Personagens): registro das folhas do CIBORGUE 'A PRENSA' (" + OPP + ") para o UI/UX copiar no manifest (sprites.<chave>). Gerado por tools/art/make_sprites_fase10d2_ciborgue.gd + ciborgue10d2_lib.gd. Quadro 176x144, pivô (90,138) = sola entre os pés; virado para a ESQUERDA. hit_point, hands e head_at relativos ao pivô, já virados. hand_front = punho de prensa (braço de metal, o da frente); hand_back = luva de raspa (mão de gente). NÃO foi registrado no manifest.", "sprites": {}}
	var sbm := {}
	var todas := []
	var nomes := []
	var linhas := []
	for f in faixas():
		var act: String = f[0]
		var quadros: Array = f[1]
		var ex: Dictionary = f[4]
		var frs := []
		var hands := []
		var heads := []
		var alts := []
		var hitp := []
		for P in quadros:
			C.build(P)
			var im: Image = C.flipped(C.render())
			frs.append(im)
			var aN: Array = C.aN_ult
			var aF: Array = C.aF_ult
			var dN: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
			var dF: Vector2 = ((aF[1] as Vector2) - (aF[0] as Vector2)).normalized()
			hands.append({"hand_front": rel((aN[1] as Vector2) + dN * 5.0), "hand_back": rel((aF[1] as Vector2) + dF * 2.0)})
			var hr: Rect2i = C.head_rect
			heads.append(rel(Vector2(hr.position) + Vector2(hr.size) * 0.5))
			var sb: Rect2i = C.bbox(C.flipped(C.silhueta(null)))
			alts.append(GY - sb.position.y + 1)
			hitp.append([rel((aN[1] as Vector2) + dN * 11.0), rel((aF[1] as Vector2) + dF * 7.0)])
		var strip := Image.create_empty(W * frs.size(), H, false, Image.FORMAT_RGBA8)
		for k in frs.size():
			blit(strip, frs[k], k * W, 0)
		strip.save_png(dir + "%s_%s.png" % [OPP, act])
		var e := {"action": act, "facing": "esquerda", "file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OPP, OPP, act],
			"frame_size": [W, H], "frames": frs.size(), "fps": f[2], "pivot": [PIVO.x, PIVO.y], "loop": f[3],
			"hands": hands, "head_at": heads, "body_height_px": alts}
		for k in ["hit_frame", "ground_frame", "hold_last", "tique_frame", "note"]:
			if ex.has(k):
				e[k] = ex[k]
		if ex.has("hit_frame"):
			var hf: int = ex.hit_frame
			e["hit_point"] = hitp[hf][0] if act == "heavy" else hitp[hf][1]
			e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
		reg.sprites["%s_%s" % [OPP, act]] = e
		var sbl: Array = ex.get("sb", [])
		for k3 in sbl.size():
			sbm[sbl[k3]] = {"sprite": "%s_%s" % [OPP, act], "frame": (k3 if sbl.size() > 1 else -1)}
		todas.append_array(frs)
		for k in frs.size():
			nomes.append("%s %d" % [act, k])
		linhas.append([act, frs, alts, ex])
	conferir(todas, nomes)
	reg["storyboard_poses"] = sbm
	reg["_tempos"] = "EMPERRADO (E5, critério 17): a janela de ~1 s começa no quadro 0 de jam_start (o braço para no meio do soco: o gesto e a janela começam juntos). jam_start (2 quadros a 10 fps = 0,2 s) + jam_hold em loop (6 fps; o tapa é o quadro 1) até 1,0 s + jam_release quadro 0 ('plim', fim da janela) e quadro 1 (guarda). TIQUE: idle quadro 2 e heavy quadro 1 = som 'tss'. Entrada: entrance em loop enquanto a UI desce o sprite; no toque no chão, land quadro 0 (tremida de 2 px). 'frame': -1 = a folha toda."
	# ---- retrato 32x32 (virado para a DIREITA) e a silhueta com UMA pista: as listras de perigo e a luz do ombro
	C.build(GUARDA())
	var g: Image = C.render()
	var hr2: Rect2i = C.head_rect
	var cxy := Vector2i(hr2.position.x + hr2.size.x / 2 - 16 + 3, hr2.position.y - 3)
	var por: Image = g.get_region(Rect2i(cxy, Vector2i(32, 32)))
	por.save_png(out + "assets/sprites/opponents/portrait_%s.png" % OPP)
	var sil: Image = por.duplicate()
	var pistas := [L.PAL_HEX["ink"], L.PAL_HEX["y0"], L.PAL_HEX["y1"], L.PAL_HEX["y2"], L.PAL_HEX["gr3"], L.PAL_HEX["gr2"]]
	for y in 32:
		for x in 32:
			var c := sil.get_pixel(x, y)
			if c.a == 0.0 or c.to_html(false) in pistas:
				continue
			sil.set_pixel(x, y, L.col("d1"))
	sil.save_png(out + "assets/sprites/opponents/portrait_%s_silhouette.png" % OPP)
	reg.sprites["portrait_" + OPP] = {"file": "res://assets/sprites/opponents/portrait_%s.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0, "facing": "direita",
		"note": "Retrato 32x32 (recorte do próprio sprite de luta: a cabeça da guarda com a chapa no crânio e o alto da ombreira), virado para a DIREITA (no HUD o adversário usa flip_h)."}
	reg.sprites["portrait_%s_silhouette" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s_silhouette.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0,
		"note": "Silhueta do Dossiê/cartão antes de vencer: o retrato pintado de escuro com o contorno e UMA pista: as listras amarelas de perigo e a luz verde do ombro."}
	var fj := FileAccess.open(out + "tools/art/fase10d2_ciborgue_sprites.json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(reg, "\t", false))
	fj.close()
	# ---- prancha 3x: uma fileira por faixa, recorte comum da faixa, pivô marcado
	var cards := []
	var pw := 0
	var ph := 0
	for ln in linhas:
		var frs: Array = ln[1]
		var u := Rect2i()
		for k in frs.size():
			var bb: Rect2i = C.bbox(frs[k])
			u = bb if k == 0 else u.merge(bb)
		u = u.grow(4).intersection(Rect2i(0, 0, W, H))
		u.size.y = mini(GY + 4, H) - u.position.y
		var row := []
		var rw := 0
		for k in frs.size():
			var c3 := cartao(frs[k], u, 3)
			var px0: int = (PIVO.x - u.position.x) * 3
			var py0: int = (GY + 1 - u.position.y) * 3 + 1
			for d in range(-4, 5):
				if px0 + d >= 0 and px0 + d < c3.get_width() and py0 < c3.get_height():
					c3.set_pixel(px0 + d, py0, L.col("y1"))
			row.append(c3)
			rw += c3.get_width() + 4
		cards.append(row)
		pw = maxi(pw, rw)
		ph += (row[0] as Image).get_height() + 16
	var pr := Image.create_empty(pw + 12, ph + 30, false, Image.FORMAT_RGBA8)
	pr.fill(L.col("d1"))
	L.text(pr, "10D2 - A PRENSA (OPP_SEC_CIBORGUE): FOLHA COMPLETA EM 3X. QUADRO 176X144, PIVÔ (90,138) MARCADO EM AMARELO. VIRADO PARA A ESQUERDA.", 6, 4, "y1", 1, "ink")
	var yy := 18
	for i in linhas.size():
		var ln: Array = linhas[i]
		var alts: Array = ln[2]
		var ex: Dictionary = ln[3]
		var lab := "%s_%s - %d QUADROS A %s FPS" % [OPP, ln[0], (ln[1] as Array).size(), str(faixas()[i][2])]
		if ex.has("hit_frame"):
			lab += " - CONTATO NO QUADRO %d" % ex.hit_frame
		if ex.has("ground_frame"):
			lab += " - CHÃO NO QUADRO %d" % ex.ground_frame
		lab += " - ALTURA " + ",".join(alts.map(func(a): return str(a)))
		txt(pr, lab.to_upper(), 8, yy, "y1")
		var xx := 6
		for c3: Image in cards[i]:
			blit(pr, c3, xx, yy + 10)
			xx += c3.get_width() + 4
		yy += (cards[i][0] as Image).get_height() + 16
	pr.save_png(mock + "fase10d2_ciborgue_folha_x3.png")
	# ---- 1x: todas as faixas em tamanho real (linha de base comum por fileira)
	var pos := []
	var ox := 6
	var fil := 0
	for ln in linhas:
		for fr: Image in ln[1]:
			var bb: Rect2i = C.bbox(fr)
			if ox + bb.size.x > 634:
				ox = 6
				fil += 1
			pos.append([fr, bb, ox, fil])
			ox += bb.size.x + 4
	var alt_f := 136
	var im1 := Image.create_empty(640, 16 + (fil + 1) * alt_f, false, Image.FORMAT_RGBA8)
	im1.fill(L.col("b0"))
	L.text(im1, "10D2 - A PRENSA: TODOS OS QUADROS EM 1X (TAMANHO REAL), NA ORDEM DA FOLHA", 6, 4, "y1", 1, "ink")
	for f2 in fil + 1:
		L.R(im1, 0, 16 + (f2 + 1) * alt_f - 6, 640, 6, "d1")
	for q in pos:
		var bb: Rect2i = q[1]
		var base: int = 16 + (int(q[3]) + 1) * alt_f - 6
		blit_r(im1, q[0], bb, q[2], base - (GY + 1 - bb.position.y))
	im1.save_png(mock + "fase10d2_ciborgue_folha_1x.png")
	var hangar := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar.convert(Image.FORMAT_RGBA8)
	var por_nome := {}
	for ln in linhas:
		por_nome[ln[0]] = ln[1]
	var quad := [por_nome["idle"][0], por_nome["jam_hold"][1], por_nome["ko"][4], por_nome["ground_bottom_idle"][0],
		por_nome["held_clinch"][0], por_nome["jam_ground_hold"][1]]
	var hz := Image.create_empty(3 * 260, 2 * 182, false, Image.FORMAT_RGBA8)
	hz.fill(L.col("d1"))
	for k in 6:
		var hg: Image = hangar.duplicate()
		blit(hg, quad[k], 360 - PIVO.x, 318 - GY)
		blit_r(hz, hg, Rect2i(240, 146, 256, 178), (k % 3) * 260, (k / 3) * 182)
	hz.save_png(mock + "fase10d2_ciborgue_folha_hangar.png")
	print("folha ok: ", dir)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1 and args[1] != "amostra":
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	var mock := out + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(mock)
	DirAccess.make_dir_recursive_absolute(out + "tools/art/")
	L = load(R + "tools/art/pixel_lib.gd").new()
	C = load(R + "tools/art/ciborgue10d2_lib.gd").new(L)
	if "amostra" in args:
		amostra(out, mock, out != R)
	folha(out, mock)
	if out != R:
		for nm in ["hit", "dodge", "ground_bottom_idle", "ground_hit", "ground_punch", "tap_out", "held_clinch", "hit_clinch", "jam_ground_hold", "jam_clinch_hold", "jam_ground_start", "jam_clinch_release"]:
			var im := Image.load_from_file(out + "assets/sprites/opponents/%s/%s_%s.png" % [OPP, OPP, nm])
			C.scaled(im, 3).save_png(out + "dbg_%s.png" % nm)
		var ko := Image.load_from_file(out + "assets/sprites/opponents/%s/%s_ko.png" % [OPP, OPP])
		C.scaled(ko.get_region(Rect2i(176 * 3 + 40, 84, 136, 58)), 6).save_png(out + "dbg_deitado6.png")
		C.scaled(Image.load_from_file(out + "assets/sprites/opponents/portrait_%s.png" % OPP), 8).save_png(out + "dbg_por.png")
		C.scaled(Image.load_from_file(out + "assets/sprites/opponents/portrait_%s_silhouette.png" % OPP), 8).save_png(out + "dbg_sil.png")
	quit()
